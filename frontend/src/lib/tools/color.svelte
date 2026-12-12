<script>
  import { box, btn, bad, copy_text } from "./style.js";

  let text = $state("#6b4e8d");
  let against = $state("#e8d4f0");

  function parse(input) {
    const s = input.trim().toLowerCase();
    let m = s.match(/^#?([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/);
    if (m) {
      let h = m[1];
      if (h.length <= 4) h = [...h].map((c) => c + c).join("");
      return [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16));
    }
    m = s.match(/^rgba?\(\s*([\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)/);
    if (m) return m.slice(1, 4).map((n) => Math.min(255, Math.round(Number(n))));
    m = s.match(/^hsla?\(\s*([\d.]+)(?:deg)?[\s,]+([\d.]+)%[\s,]+([\d.]+)%/);
    if (m) return hsl_to_rgb(Number(m[1]), Number(m[2]) / 100, Number(m[3]) / 100);
    return null;
  }

  function hsl_to_rgb(h, s, l) {
    const k = (n) => (n + h / 30) % 12;
    const a = s * Math.min(l, 1 - l);
    return [0, 8, 4].map((n) => Math.round(255 * (l - a * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)))));
  }

  function rgb_to_hsl([r, g, b]) {
    [r, g, b] = [r, g, b].map((v) => v / 255);
    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    const l = (max + min) / 2;
    const d = max - min;
    if (!d) return [0, 0, Math.round(l * 100)];
    const s = d / (1 - Math.abs(2 * l - 1));
    const h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
    return [Math.round((h * 60 + 360) % 360), Math.round(s * 100), Math.round(l * 100)];
  }

  const linear = (v) => ((v /= 255) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);

  function rgb_to_oklch(rgb) {
    const [r, g, b] = rgb.map(linear);
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
    const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
    const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
    const C = Math.hypot(A, B);
    const H = C < 0.0001 ? 0 : (Math.atan2(B, A) * 180) / Math.PI;
    return [(L * 100).toFixed(1), C.toFixed(3), ((H + 360) % 360).toFixed(1)];
  }

  const hex = (rgb) => "#" + rgb.map((v) => v.toString(16).padStart(2, "0")).join("");
  const luminance = (rgb) => {
    const [r, g, b] = rgb.map(linear);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  };

  let rgb = $derived(parse(text));
  let other = $derived(parse(against));

  let formats = $derived.by(() => {
    if (!rgb) return [];
    const [h, s, l] = rgb_to_hsl(rgb);
    const [L, C, H] = rgb_to_oklch(rgb);
    return [
      ["hex", hex(rgb)],
      ["rgb", `rgb(${rgb.join(" ")})`],
      ["hsl", `hsl(${h} ${s}% ${l}%)`],
      ["oklch", `oklch(${L}% ${C} ${H})`],
    ];
  });

  let contrast = $derived.by(() => {
    if (!rgb || !other) return null;
    const [a, b] = [luminance(rgb), luminance(other)].sort((x, y) => y - x);
    const ratio = (a + 0.05) / (b + 0.05);
    return {
      ratio: ratio.toFixed(2),
      verdict: ratio >= 7 ? "great for any text" : ratio >= 4.5 ? "fine for text" : ratio >= 3 ? "big text only" : "too low for text",
    };
  });

  const can_pick = typeof window !== "undefined" && "EyeDropper" in window;
  async function pick(set) {
    try {
      set((await new window.EyeDropper().open()).sRGBHex);
    } catch {}
  }

  const SITE = [["light bg", "#e8d4f0"], ["night bg", "#2e2440"], ["text", "#4a3066"], ["night text", "#e8d4f0"]];
</script>

<div class="flex items-center gap-2">
  <input type="color" value={rgb ? hex(rgb) : "#000000"} oninput={(e) => (text = e.currentTarget.value)} class="h-10 w-14 shrink-0 cursor-pointer" />
  <input bind:value={text} class={box} placeholder="#6b4e8d, rgb(...) or hsl(...)" />
  {#if can_pick}<button class={btn} onclick={() => pick((v) => (text = v))}>pick from screen</button>{/if}
</div>

{#if !rgb}
  <p class={`mt-2 ${bad}`}>couldn't read that color</p>
{:else}
  {#each formats as [label, value]}
    <div class="mt-2 flex items-center gap-3 font-mono text-sm">
      <span class="w-14 shrink-0 opacity-75">{label}</span>
      <span class="flex-1 truncate">{value}</span>
      <button class="underline text-xs" onclick={() => copy_text(value)}>copy</button>
    </div>
  {/each}
{/if}

<p class="mt-6 font-mono text-sm">contrast against</p>
<div class="mt-2 flex items-center gap-2">
  <input type="color" value={other ? hex(other) : "#000000"} oninput={(e) => (against = e.currentTarget.value)} class="h-10 w-14 shrink-0 cursor-pointer" />
  <input bind:value={against} class={box} />
  {#if can_pick}<button class={btn} onclick={() => pick((v) => (against = v))}>pick</button>{/if}
</div>
<div class="mt-2 flex flex-wrap gap-2 font-mono text-xs">
  {#each SITE as [label, value]}
    <button class="underline" onclick={() => (against = value)}>{label}</button>
  {/each}
</div>

{#if contrast}
  <div class="mt-3 p-4 font-mono border-2 border-[#6b4e8d] night:border-[#b89ad6]" style:background={hex(other)} style:color={hex(rgb)}>
    <span class="text-lg font-bold">Sample text</span> <span class="text-sm">and smaller text</span>
  </div>
  <p class={`mt-2 font-mono text-sm ${Number(contrast.ratio) < 3 ? bad : ""}`}>{contrast.ratio}:1, {contrast.verdict}</p>
{/if}

