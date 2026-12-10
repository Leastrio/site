<script>
  import RoughBox from "$lib/components/rough_box.svelte";
  import { tag_style } from "$lib/tags.js";

  let { tag, onclick = undefined, dim = false } = $props();
  const s = $derived(tag_style(tag));
</script>

<RoughBox
  strokeColor={s.stroke}
  strokeWidth={1.5}
  roughness={1.3}
  className={`inline-block transition-[transform,opacity] duration-150 hover:-rotate-2 ${dim ? "opacity-40" : ""}`}
>
  {#if onclick}
    <button
      type="button"
      {onclick}
      aria-pressed={!dim}
      class="block px-2 py-0.5 text-xs font-bold cursor-pointer"
      style={`background:${s.bg};color:${s.text}`}
    >#{tag}</button>
  {:else}
    <a
      href={`/blog?tag=${encodeURIComponent(tag)}`}
      class="block px-2 py-0.5 text-xs font-bold"
      style={`background:${s.bg};color:${s.text}`}
    >#{tag}</a>
  {/if}
</RoughBox>
