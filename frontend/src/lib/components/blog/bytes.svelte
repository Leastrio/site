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

<div class="not-prose p-4 font-mono text-[#2d2d2d] night:text-[#e8e0f0]">
  <div class="flex flex-wrap gap-2.5">
    {#each values as value, i}
      <div class="flex flex-col items-center gap-1">
        <span class="min-w-[2.6em] rounded-[6px_7px_5px_8px] border-2 border-[#2d2d2d] bg-[#fff5eb] px-[0.4em] py-[0.25em] text-center text-[24px] leading-normal font-bold night:border-[#e8e0f0] night:bg-[#2a2238]">{hex(value)}</span>
        <span class="text-[11px] opacity-70">{labels[i] ?? ""}</span>
      </div>
    {/each}
  </div>

  {#if formula}
    <p class="mt-[1em] mb-[0.6em] text-sm leading-[1.6]">
      {name} = {formula}<br />
      <strong>= {worked} = <mark class="bg-[#ffe8b8] px-1 text-inherit night:bg-[#4a3a20]">{result ?? "?"}{unit ? ` ${unit}` : ""}</mark></strong>
    </p>
  {/if}

  <div class="flex flex-wrap gap-x-6 gap-y-2">
    {#each inputs as { label, i }}
      <label class="flex flex-[1_1_180px] flex-col text-xs">
        <span>{label} = {values[i]} (0x{hex(values[i])})</span>
        <input type="range" min="0" max="255" bind:value={values[i]} class="accent-[#6b4e8d] night:accent-[#d4b8e8]" />
      </label>
    {/each}
  </div>
</div>

