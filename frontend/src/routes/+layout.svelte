<script>
  import './layout.css';
  import { onMount } from "svelte";
  import { onNavigate } from "$app/navigation";
  import Flowers from "$lib/components/flowers.svelte";
  import Bee from "$lib/components/bee.svelte";
  import Moon from "$lib/components/moon.svelte";
  import Stars from "$lib/components/stars.svelte";
  import SiteNav from "$lib/components/site_nav.svelte";
  import CommandPalette from "$lib/components/command_palette.svelte";
  import { is_night, current_season } from "$lib/season.js";
  import { page } from "$app/state";
  import { presence, join_presence, set_path } from "$lib/presence.svelte.js";
  import { bee_color } from "$lib/bee_color.js";
  import { focus } from "$lib/focus.svelte.js";

  let { children } = $props();
  const night = is_night();
  const season = current_season();
  
  const here = $derived(page.url.pathname);
  const show_nav = $derived(!["/seraiah", "/help"].some((p) => here.startsWith(p)));
  const calm = $derived(here.startsWith("/post/") && focus.on);

  $effect(() => set_path(here));

  const bees = $derived.by(() => {
    const me = presence.me ?? "me";
    const on_page = presence.visitors.filter((v) => v.paths.includes(here)).map((v) => v.id);
    return on_page.includes(me) ? on_page : [me, ...on_page];
  });

  onNavigate((navigation) => {
    if (navigation.from?.url.pathname === navigation.to?.url.pathname) return;
    if (!document.startViewTransition) return;
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;

    return new Promise((resolve) => {
      document.startViewTransition(async () => {
        resolve();
        await navigation.complete;
      });
    });
  });

  onMount(join_presence);
</script>

<div class={`min-h-screen ${night ? "night bg-[#1f1b2e]" : "bg-[#fff5eb]"}`}>
  <div class={`transition-opacity duration-700 ${calm ? "opacity-0 pointer-events-none" : "opacity-100"}`} aria-hidden={calm}>
    <Flowers dim={night} />
    {#if night}
      <Moon />
      <Stars />
    {/if}
    {#each bees as id (id)}
      <Bee
        {id}
        color={bee_color(id)}
        size={id === (presence.me ?? "me") ? 38 : 32}
        outfit={season}
        firefly={night}
      />
    {/each}
    {#if show_nav}
      <SiteNav />
    {/if}
  </div>
  {@render children()}
  <CommandPalette />
</div>
