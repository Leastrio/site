<script>
  import { untrack } from "svelte";

  let { source } = $props();

  const lines = untrack(() => source).split("\n").map((l) => l.trim()).filter(Boolean);
  const field = (key) => lines.find((l) => l.startsWith(key + ":"))?.slice(key.length + 1).trim() ?? "";

  const labels = field("labels").split(/\s+/);
  const unit = field("unit");
  const [name, formula] = (lines.find((l) => l.includes("=") && !/^\w+:/.test(l)) ?? "=").split("=").map((s) => s.trim());

  let values = $state(lines[0].split(/\s+/).map((b) => parseInt(b, 16)));

  const inputs = labels
    .map((label, i) => ({ label, i }))
    .filter(({ label }) => new RegExp(`\\b${label}\\b`).test(formula));

  const hex = (n) => n.toString(16).toUpperCase().padStart(2, "0");

  function swap(text, show) {
    return inputs.reduce((out, { label, i }) => out.replace(new RegExp(`\\b${label}\\b`, "g"), show(values[i])), text);
  }

  const worked = $derived(swap(formula, (v) => v));
  const result = $derived.by(() => {
    if (!/^[\d\s+\-*/().]+$/.test(worked)) return null;
    const n = Function(`return (${worked})`)();
    return Number.isInteger(n) ? n.toLocaleString() : n.toFixed(1);
  });
</script>

<div class="bytes not-prose">
  <div class="tiles">
    {#each values as value, i}
      <div class="tile">
        <span class="byte">{hex(value)}</span>
        <span class="label">{labels[i] ?? ""}</span>
      </div>
    {/each}
  </div>

  {#if formula}
    <p class="math">
      {name} = {formula}<br />
      <strong>= {worked} = <mark>{result ?? "?"}{unit ? ` ${unit}` : ""}</mark></strong>
    </p>
  {/if}

  <div class="sliders">
    {#each inputs as { label, i }}
      <label>
        <span>{label} = {values[i]} (0x{hex(values[i])})</span>
        <input type="range" min="0" max="255" bind:value={values[i]} />
      </label>
    {/each}
  </div>
</div>

<style>
  .bytes { --ink: #2d2d2d; --cap: #fff5eb; --acc: #6b4e8d; --mark: #ffe8b8; padding: 1em; color: var(--ink); font-family: ui-monospace, monospace; }
  :global(.night) .bytes { --ink: #e8e0f0; --cap: #2a2238; --acc: #d4b8e8; --mark: #4a3a20; }

  .tiles { display: flex; flex-wrap: wrap; gap: 10px; }
  .tile { display: flex; flex-direction: column; align-items: center; gap: 4px; }
  .byte {
    min-width: 2.6em;
    padding: 0.25em 0.4em;
    text-align: center;
    font: 700 24px ui-monospace, monospace;
    background: var(--cap);
    border: 2px solid var(--ink);
    border-radius: 6px 7px 5px 8px;
  }
  .label { font-size: 11px; opacity: 0.7; }

  .math { margin: 1em 0 0.6em; font-size: 14px; line-height: 1.6; }
  .math mark { background: var(--mark); color: inherit; padding: 0 4px; }

  .sliders { display: flex; flex-wrap: wrap; gap: 8px 24px; }
  .sliders label { display: flex; flex-direction: column; flex: 1 1 180px; font-size: 12px; }
  .sliders input { accent-color: var(--acc); }
</style>

