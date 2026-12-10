<script>
  import { onMount } from "svelte";
  import RoughBox from "$lib/components/rough_box.svelte";

  const SAFE = "https://www.google.com/search?q=weather";

  function leave() {
    document.documentElement.style.visibility = "hidden";
    window.location.replace(SAFE);
  }

  function portal(node) {
    document.body.appendChild(node);
    return { destroy: () => node.remove() };
  }

  onMount(() => {
    let last = 0;
    const on_key = (e) => {
      if (e.repeat || (e.key !== "Escape" && e.code !== "Escape")) return;
      const now = performance.now();
      if (now - last < 1000) {
        e.preventDefault();
        leave();
      }
      last = now;
    };
    document.addEventListener("keydown", on_key, true);
    return () => document.removeEventListener("keydown", on_key, true);
  });
</script>

<button
  use:portal
  type="button"
  onclick={leave}
  class="sm:hidden fixed top-0 inset-x-0 z-50 block bg-[#9b3d5d] px-4 pb-2.5 pt-[max(0.625rem,env(safe-area-inset-top))] text-center font-bold text-[#fff0f6] active:bg-[#7d2948]"
>
  leave this page ✕
</button>
<div class="sm:hidden h-8" aria-hidden="true"></div>

<div class="hidden sm:flex fixed bottom-4 right-4 z-50 flex-col items-end gap-1.5">
  <RoughBox
    strokeColor="#9b3d5d"
    strokeWidth={2.5}
    roughness={1.6}
    className="transition-transform duration-200 hover:-rotate-2 hover:scale-[1.03]"
  >
    <button
      type="button"
      onclick={leave}
      class="block bg-[#ffd6e3] hover:bg-[#ffc2d6] night:bg-[#3a2230] night:hover:bg-[#4a2a3c] px-4 py-2 font-bold text-[#7d2948] night:text-[#ffb3c8] transition-colors"
    >
      leave this page ✕
    </button>
  </RoughBox>
  <span class="font-mono text-[11px] text-[#9b3d5d] night:text-[#e8c4d2]">or press esc twice</span>
</div>
