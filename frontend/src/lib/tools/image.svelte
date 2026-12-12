<script>
  import { box, btn, bad } from "./style.js";

  let { onupload } = $props();

  let source = $state(null);
  let max_width = $state(1920);
  let format = $state("image/webp");
  let quality = $state(0.82);
  let result = $state(null);
  let error = $state("");
  let working = $state(false);

  const EXT = { "image/webp": "webp", "image/jpeg": "jpg", "image/png": "png" };
  const human = (n) => (n > 1048576 ? `${(n / 1048576).toFixed(1)} MB` : `${Math.round(n / 1024)} KB`);

  function take(file) {
    if (!file?.type.startsWith("image/")) return (error = "that isn't an image");
    error = "";
    source = file;
    run();
  }

  async function run() {
    if (!source) return;
    working = true;
    try {
      const bitmap = await createImageBitmap(source);
      const scale = Math.min(1, max_width / bitmap.width);
      const canvas = document.createElement("canvas");
      canvas.width = Math.round(bitmap.width * scale);
      canvas.height = Math.round(bitmap.height * scale);
      canvas.getContext("2d").drawImage(bitmap, 0, 0, canvas.width, canvas.height);
      const blob = await new Promise((resolve) => canvas.toBlob(resolve, format, quality));
      if (!blob) throw new Error("your browser can't save that format");
      if (result) URL.revokeObjectURL(result.url);
      const name = source.name.replace(/\.[^.]+$/, "") + "." + EXT[format];
      result = { file: new File([blob], name, { type: format }), url: URL.createObjectURL(blob), w: canvas.width, h: canvas.height };
    } catch (err) {
      error = err.message || "couldn't read that image";
    } finally {
      working = false;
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
    <label class="flex items-center gap-2">quality {Math.round(quality * 100)}
      <input type="range" min="0.3" max="1" step="0.01" bind:value={quality} onchange={run} /></label>
  {/if}
</div>

{#if error}<p class={`mt-2 ${bad}`}>{error}</p>{/if}
{#if working}<p class="mt-2 font-mono text-sm">working</p>{/if}
{#if result && source}
  <img src={result.url} alt="" class="mt-3 max-h-64 border-2 border-[#6b4e8d] night:border-[#b89ad6]" />
  <p class="mt-2 font-mono text-sm">
    {human(source.size)} → {human(result.file.size)} · {result.w}×{result.h} · location data removed
  </p>
  <div class="mt-2 flex gap-2">
    <a class={btn} href={result.url} download={result.file.name}>download</a>
    {#if onupload}<button class={btn} onclick={() => onupload(result.file)}>upload it</button>{/if}
  </div>
{/if}

