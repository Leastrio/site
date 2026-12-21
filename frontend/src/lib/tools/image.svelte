<script>
  import { box, btn, bad } from "./style.js";

  let { onupload } = $props();

  let source = $state(null);
  let max_width = $state(1280);
  let format = $state("image/webp");
  let quality = $state(0.82);
  let auto = $state(true);
  let score = $state(null);
  let result = $state(null);
  let error = $state("");
  let working = $state(false);

  const EXT = { "image/webp": "webp", "image/jpeg": "jpg", "image/png": "png" };
  const human = (n) => (n > 1048576 ? `${(n / 1048576).toFixed(1)} MB` : `${Math.round(n / 1024)} KB`);

  const TARGET = 0.98;
  let run_id = 0;

  function take(file) {
    if (!file?.type.startsWith("image/")) return (error = "that isn't an image");
    error = "";
    source = file;
    run();
  }

  function luma(canvas) {
    const { width: w, height: h } = canvas;
    const d = canvas.getContext("2d").getImageData(0, 0, w, h).data;
    const y = new Float32Array(w * h);
    for (let i = 0, j = 0; j < y.length; i += 4, j++) y[j] = 0.299 * d[i] + 0.587 * d[i + 1] + 0.114 * d[i + 2];
    return y;
  }

  function ssim(a, b, w, h) {
    const C1 = (0.01 * 255) ** 2;
    const C2 = (0.03 * 255) ** 2;
    let sum = 0;
    let n = 0;
    for (let y = 0; y + 8 <= h; y += 4) {
      for (let x = 0; x + 8 <= w; x += 4) {
        let ma = 0, mb = 0;
        for (let r = y; r < y + 8; r++) {
          for (let k = r * w + x, end = k + 8; k < end; k++) {
            ma += a[k];
            mb += b[k];
          }
        }
        ma /= 64;
        mb /= 64;
        let va = 0, vb = 0, cov = 0;
        for (let r = y; r < y + 8; r++) {
          for (let k = r * w + x, end = k + 8; k < end; k++) {
            const da = a[k] - ma;
            const db = b[k] - mb;
            va += da * da;
            vb += db * db;
            cov += da * db;
          }
        }
        va /= 63;
        vb /= 63;
        cov /= 63;
        sum += ((2 * ma * mb + C1) * (2 * cov + C2)) / ((ma * ma + mb * mb + C1) * (va + vb + C2));
        n++;
      }
    }
    return n ? sum / n : 1;
  }

  const encode = (canvas, q) => new Promise((resolve) => canvas.toBlob(resolve, format, q));

  async function decode(blob, w, h) {
    const canvas = document.createElement("canvas");
    canvas.width = w;
    canvas.height = h;
    canvas.getContext("2d").drawImage(await createImageBitmap(blob), 0, 0);
    return luma(canvas);
  }

  async function pick(canvas) {
    const { width: w, height: h } = canvas;
    const original = luma(canvas);
    const tries = new Map();
    const attempt = async (q) => {
      if (!tries.has(q)) {
        const blob = await encode(canvas, q / 100);
        if (!blob) throw new Error("your browser can't save that format");
        tries.set(q, { blob, score: ssim(original, await decode(blob, w, h), w, h) });
      }
      return tries.get(q);
    };
    let lo = 40;
    let hi = 95;
    if ((await attempt(hi)).score >= TARGET) {
      while (lo < hi) {
        const mid = Math.floor((lo + hi) / 2);
        if ((await attempt(mid)).score >= TARGET) hi = mid;
        else lo = mid + 1;
      }
    }
    return { q: hi, ...(await attempt(hi)) };
  }

  async function run() {
    if (!source) return;
    const id = ++run_id;
    working = true;
    try {
      const bitmap = await createImageBitmap(source);
      const scale = Math.min(1, max_width / bitmap.width);
      const canvas = document.createElement("canvas");
      canvas.width = Math.round(bitmap.width * scale);
      canvas.height = Math.round(bitmap.height * scale);
      canvas.getContext("2d").drawImage(bitmap, 0, 0, canvas.width, canvas.height);
      let blob;
      let picked = null;
      if (auto && format !== "image/png") {
        const best = await pick(canvas);
        blob = best.blob;
        picked = best;
      } else {
        blob = await encode(canvas, quality);
      }
      if (id !== run_id) return;
      if (!blob) throw new Error("your browser can't save that format");
      if (picked) quality = picked.q / 100;
      score = picked ? picked.score : null;
      if (result) URL.revokeObjectURL(result.url);
      const name = source.name.replace(/\.[^.]+$/, "") + "." + EXT[format];
      result = { file: new File([blob], name, { type: format }), url: URL.createObjectURL(blob), w: canvas.width, h: canvas.height };
    } catch (err) {
      if (id === run_id) error = err.message || "couldn't read that image";
    } finally {
      if (id === run_id) working = false;
    }
  }

  function on_paste(event) {
    if (event.target.closest?.("input, textarea")) return;
    const file = [...(event.clipboardData?.files ?? [])].find((f) => f.type.startsWith("image/"));
    if (file) take(file);
  }
</script>

<svelte:window onpaste={on_paste} />

<label class="block p-6 text-center font-mono text-sm border-2 border-dashed border-[#6b4e8d] night:border-[#b89ad6] cursor-pointer"
  ondragover={(e) => e.preventDefault()}
  ondrop={(e) => { e.preventDefault(); take(e.dataTransfer.files[0]); }}>
  {source ? source.name : "drop, pick or paste an image"}
  <input type="file" accept="image/*" class="hidden" onchange={(e) => take(e.currentTarget.files[0])} />
</label>

<div class="mt-3 flex flex-wrap items-center gap-3 font-mono text-sm">
  <label class="flex items-center gap-2">max width <input type="number" min="16" bind:value={max_width} onchange={run} class={`${box} w-24`} /></label>
  <select bind:value={format} onchange={run} class={`${box} w-auto`}>
    <option value="image/webp">webp</option>
    <option value="image/jpeg">jpeg</option>
    <option value="image/png">png</option>
  </select>
  {#if format !== "image/png"}
    <label class="flex items-center gap-2"><input type="checkbox" bind:checked={auto} onchange={run} /> auto</label>
    <label class="flex items-center gap-2">quality {Math.round(quality * 100)}
      <input type="range" min="0.3" max="1" step="0.01" bind:value={quality} onchange={run} disabled={auto} /></label>
  {/if}
</div>

{#if error}<p class={`mt-2 ${bad}`}>{error}</p>{/if}
{#if working}<p class="mt-2 font-mono text-sm">working</p>{/if}
{#if result && source}
  <img src={result.url} alt="" class="mt-3 max-h-64 border-2 border-[#6b4e8d] night:border-[#b89ad6]" />
  <p class="mt-2 font-mono text-sm">
    {human(source.size)} → {human(result.file.size)} · {result.w}×{result.h} · location data removed
    {#if score !== null}<br />auto picked quality {Math.round(quality * 100)}, {(score * 100).toFixed(1)}% alike{/if}
  </p>
  <div class="mt-2 flex gap-2">
    <a class={btn} href={result.url} download={result.file.name}>download</a>
    {#if onupload}<button class={btn} onclick={() => onupload(result.file)}>upload it</button>{/if}
  </div>
{/if}


