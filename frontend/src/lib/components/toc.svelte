<script>
  let { target, html } = $props();

  let heads = $state([]);
  let active = $state(-1);
  let pct = $state(0);
  let left = $state(0);
  let open = $state(false);
  let sentinel = $state();
  let stuck = $state(false);

  $effect(() => {
    if (!sentinel) return;
    const io = new IntersectionObserver(([entry]) => (stuck = !entry.isIntersecting), { threshold: 0 });
    io.observe(sentinel);
    return () => io.disconnect();
  });

  $effect(() => {
    void html;
    if (!target) return;

    const els = [...target.querySelectorAll("h2[id], h3[id]")];
    heads = els.map((h) => ({ id: h.id, text: h.textContent, sub: h.tagName === "H3" }));

    const update = () => {
      let current = -1;
      els.forEach((el, i) => {
        if (el.getBoundingClientRect().top < innerHeight * 0.3) current = i;
      });
      active = current;
      const max = document.documentElement.scrollHeight - innerHeight;
      pct = Math.round((scrollY / Math.max(1, max)) * 100);
      left = Math.max(12, target.getBoundingClientRect().left - 260);
    };

    update();
    addEventListener("scroll", update, { passive: true });
    addEventListener("resize", update);
    return () => {
      removeEventListener("scroll", update);
      removeEventListener("resize", update);
    };
  });

  function go(id) {
    open = false;
    document.getElementById(id)?.scrollIntoView({ behavior: "smooth", block: "start" });
    history.replaceState(history.state, "", `#${id}`);
  }
</script>

{#if heads.length >= 3}
  <nav
    aria-label="contents"
    style="left: {left}px"
    class="hidden xl:block fixed top-24 w-52 text-sm transition-opacity duration-300 {active < 0 ? 'opacity-40' : 'opacity-100'}"
  >
    <div class="mb-2.5 flex justify-between font-mono text-[11px] font-bold tracking-wide text-[#7a6a55] night:text-[#a898c8]">
      <span>CONTENTS</span><span>{pct}%</span>
    </div>
    <ol class="border-l-2 border-[#e4d8c8] night:border-[#3a3048]">
      {#each heads as h, i (h.id)}
        <li>
          <button
            type="button"
            onclick={() => go(h.id)}
            class="-ml-[2px] block w-full border-l-2 py-1.5 {h.sub ? 'pl-7 text-[13px]' : 'pl-3.5'} text-left leading-snug transition-colors {i === active
              ? 'border-[#e8609a] font-bold text-[#2d2d2d] night:text-[#fff0f6]'
              : 'border-transparent text-[#8a7a66] hover:text-[#2d2d2d] night:text-[#8a7f9e] night:hover:text-white'}"
          >
            {h.text}
          </button>
        </li>
      {/each}
    </ol>
    <div class="mt-3.5 h-[3px] overflow-hidden rounded bg-[#e4d8c8] night:bg-[#3a3048]">
      <div class="h-full bg-[#e8609a]" style="width: {pct}%"></div>
    </div>
    <button
      type="button"
      onclick={() => scrollTo({ top: 0, behavior: "smooth" })}
      class="mt-2.5 font-mono text-xs font-semibold text-[#8a7a66] hover:text-[#2d2d2d] night:text-[#8a7f9e] night:hover:text-white"
    >
      ↑ back to top
    </button>
  </nav>

  <div bind:this={sentinel} class="xl:hidden h-px -mb-px"></div>
  <div
    class="xl:hidden sticky top-0 z-30 -mx-4 mb-6 px-4 py-2 border-b-2 border-dashed transition-colors duration-300 {stuck
      ? 'bg-[#fff5eb]/85 night:bg-[#1f1b2e]/85 backdrop-blur-sm border-[#e4d8c8] night:border-[#3a3048]'
      : 'bg-transparent border-transparent'}"
  >
    <button type="button" onclick={() => (open = !open)} class="w-full text-left font-mono text-[13px] font-bold text-[#2d2d2d] night:text-[#f0e6ff]">
      ☰ {active >= 0 ? heads[active].text : "contents"}
    </button>
    {#if open}
      <ol class="mt-1.5 mb-1">
        {#each heads as h, i (h.id)}
          <li>
            <button type="button" onclick={() => go(h.id)} class="block w-full py-1.5 text-left {h.sub ? 'pl-4 text-sm' : ''} {i === active ? 'font-bold text-[#2d2d2d] night:text-[#fff0f6]' : 'text-[#7a6a55] night:text-[#a898c8]'}">
              {h.text}
            </button>
          </li>
        {/each}
      </ol>
    {/if}
  </div>
{/if}
