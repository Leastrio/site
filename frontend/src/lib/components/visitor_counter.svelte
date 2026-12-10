<script>
  import { onMount } from "svelte";
  import { presence } from "$lib/presence.svelte.js";

  const online = $derived(presence.visitors.length);
  const digits = $derived(
    presence.total === null ? "-------" : String(presence.total).padStart(7, "0")
  );

  onMount(() => {
    fetch("/api/visit", { method: "POST" })
      .then((res) => res.json())
      .then((data) => (presence.total = data.total))
      .catch(console.error);
  });
</script>

<div class="text-center">
  <p class="font-mono text-sm text-[#1a5c1a] night:text-[#b8e6b8] mb-2">total visitors</p>

  <div
    class="inline-flex gap-0.5"
    aria-label={presence.total === null ? "loading" : `${presence.total} total visitors`}
  >
    {#each digits as d}
      <span class="w-6 h-8 leading-8 rounded-sm bg-[#2d2d2d] night:bg-[#0f0d16] night:ring-1 night:ring-[#4c9654]/40 text-[#b8e6b8] font-mono text-xl border-b-2 border-[#1a5c1a]">
        {d}
      </span>
    {/each}
  </div>

  <p class="font-mono text-xs text-[#2d8a2d] night:text-[#8fd18f] mt-3">
    ★ {online} {online === 1 ? "person" : "people"} here right now ★
  </p>
</div>
