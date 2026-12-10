<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte";
  import TagChip from "$lib/components/tag_chip.svelte"
  import { page } from "$app/state";
  import { goto } from "$app/navigation";

  let { data } = $props();

  const active = $derived(page.url.searchParams.get("tag"));

  const posts = $derived(data.posts.toSorted((a, b) => new Date(b.date) - new Date(a.date)));
  const tags = $derived([...new Set(posts.flatMap((p) => p.tags))].sort());
  const shown = $derived(active ? posts.filter((p) => p.tags.includes(active)) : posts);

  function toggle(tag) {
    const next = active === tag ? null : tag;
    goto(next ? `/blog?tag=${encodeURIComponent(next)}` : "/blog", {
      replaceState: true,
      noScroll: true,
      keepFocus: true,
    });
  }
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="[view-transition-name:page-hero]">
    <RoughBox className="mb-6" strokeColor="#ff8c69" strokeWidth={3} roughness={2}>
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-4 px-6 text-center">
        <h1 class="text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#ff8c69,6px_6px_0_#2d2d2d]">
          BLOG
        </h1>
      </div>
    </RoughBox>
  </div>

  <RoughBox strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[repeating-linear-gradient(45deg,#e8d4f0,#e8d4f0_10px,#d4b8e8_10px,#d4b8e8_20px)] night:bg-[repeating-linear-gradient(45deg,#2e2440,#2e2440_10px,#382c4e_10px,#382c4e_20px)]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#d4b8e8]">
          :: {active ? `#${active}` : "All Posts"} ::
        </h2>
      </div>

      <div class="p-5">
        <div class="mb-5 flex flex-wrap gap-2">
          {#each tags as tag}
            <TagChip {tag} onclick={() => toggle(tag)} dim={active !== null && active !== tag} />
          {/each}
        </div>

        <div class="space-y-4">
          {#each shown as post (post.slug)}
            <div style:view-transition-name={`post-${post.slug}`}>
              <RoughBox strokeColor="#8b7ba8" roughness={1.2} className="transition-transform duration-200 hover:-translate-y-1 hover:-rotate-1 hover:scale-[1.02]">
                <div class="relative bg-white night:bg-[#2a2238] p-4">
                  <a class="block after:absolute after:inset-0" href={`/post/${post.slug}`}>
                    <p class="text-lg font-bold text-[#2d2d2d] night:text-[#f0e6ff]" style:view-transition-name={`post-title-${post.slug}`}>{post.title}</p>
                    <p class="text-sm text-[#6b5b7b] night:text-[#b8a8d0]">{post.date}</p>
                  </a>
                  <div class="relative z-10 mt-2 flex flex-wrap gap-2 pointer-events-none">
                    {#each post.tags as tag}
                      <span class="pointer-events-auto">
                        <TagChip {tag} onclick={() => toggle(tag)} dim={active && active !== tag} />
                      </span>
                    {/each}
                  </div>
                </div>
              </RoughBox>
            </div>
          {/each}
        </div>
      </div>
    </div>
  </RoughBox>
  <p class="mt-8 text-center font-mono text-sm">
    <a
      href="/feed.xml"
      data-sveltekit-reload
      class="relative font-bold text-[#6b4e8d] hover:text-[#4a3066] night:text-[#d4b8e8] night:hover:text-white"
    >
      rss feed
      <RoughUnderline color="#ff6cb3" />
    </a>
  </p>
</main>
