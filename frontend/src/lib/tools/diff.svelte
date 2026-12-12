<script>
  import { box, bad } from "./style.js";

  let left = $state("");
  let right = $state("");

  const MAX = 3000;

  let lines = $derived.by(() => {
    const a = left.split("\n");
    const b = right.split("\n");
    if (!left && !right) return [];
    if (a.length > MAX || b.length > MAX) return null;

    const w = b.length + 1;
    const len = new Uint16Array((a.length + 1) * w);
    for (let i = a.length - 1; i >= 0; i--)
      for (let j = b.length - 1; j >= 0; j--)
        len[i * w + j] = a[i] === b[j] ? len[(i + 1) * w + j + 1] + 1 : Math.max(len[(i + 1) * w + j], len[i * w + j + 1]);

    const result = [];
    let i = 0;
    let j = 0;
    while (i < a.length || j < b.length) {
      if (i < a.length && j < b.length && a[i] === b[j]) result.push([" ", a[i++], j++]);
      else if (j < b.length && (i === a.length || len[i * w + j + 1] >= len[(i + 1) * w + j])) result.push(["+", b[j++]]);
      else result.push(["-", a[i++]]);
    }
    return result;
  });

  let changes = $derived(lines?.filter(([k]) => k !== " ").length ?? 0);
</script>

<div class="grid gap-2 md:grid-cols-2">
  <textarea bind:value={left} rows="10" class={box} placeholder="before"></textarea>
  <textarea bind:value={right} rows="10" class={box} placeholder="after"></textarea>
</div>
{#if lines === null}
  <p class={`mt-2 ${bad}`}>too long, this handles up to {MAX} lines a side</p>
{:else if lines.length}
  <p class="mt-3 font-mono text-xs">{changes ? `${changes} changed lines` : "no differences"}</p>
  <div class="mt-1 overflow-x-auto font-mono text-sm border-2 border-[#6b4e8d] night:border-[#b89ad6]">
    {#each lines as [kind, text]}
      <div
        class={`px-2 whitespace-pre ${kind === "+" ? "bg-[#d4f0d4] night:bg-[#1f3a2a]" : kind === "-" ? "bg-[#f8d4d4] night:bg-[#4a2028]" : ""}`}
      >{kind} {text}</div>
    {/each}
  </div>
{/if}

