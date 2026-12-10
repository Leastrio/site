<script>
  import { page } from "$app/state";
  import RoughUnderline from "$lib/components/rough_underline.svelte";

  const links = [
    ["home", "/"],
    ["blog", "/blog"],
    ["tech", "/tech"],
    ["internals", "/internals"],
    ["ring", "/ring"],
  ];

  function active(href, path) {
    if (href === "/") return path === "/";
    if (href === "/blog") return path === "/blog" || path.startsWith("/post/") || path.startsWith("/tags/");
    return path === href || path.startsWith(href + "/");
  }
</script>

<nav aria-label="site" class="relative z-10 max-w-2xl mx-auto px-4 pt-3 sm:pt-6 flex flex-wrap justify-center gap-x-4 text-[15px] sm:gap-x-7 sm:text-base gap-y-1 font-bold [view-transition-name:site-nav]">
  {#each links as [name, href]}
    {@const on = active(href, page.url.pathname)}
    <a
      {href}
      aria-current={on ? "page" : undefined}
      class={`relative py-1 transition-colors ${on
        ? "text-[#2d2d2d] night:text-white"
        : "text-[#7c6b96] hover:text-[#4a3066] night:text-[#b8a8d0] night:hover:text-white"}`}
    >
      {name}
      {#if on}<RoughUnderline color="#ff6cb3" />{/if}
    </a>
  {/each}
</nav>
