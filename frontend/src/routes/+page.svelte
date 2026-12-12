<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import StickerWall from "$lib/components/sticker_wall.svelte"
  import VisitorCounter from "$lib/components/visitor_counter.svelte"
  import TagChip from "$lib/components/tag_chip.svelte"
  import NowPlaying from "$lib/components/now_playing.svelte"
  import linux from '$lib/assets/penquin_flips.gif';

  let { data } = $props();

  const latest = $derived(
    data.posts.toSorted((a, b) => new Date(b.date) - new Date(a.date)).slice(0, 4)
  );

  const projects = [
    {
      name: "Encore",
      href: "https://encoreapp.fm",
      description: "log the concerts you go to, rate them, and see where your friends have been",
    },
    {
      name: "Beabadooble",
      href: "https://beabadooble.com/",
      description: "a daily guessing game: guess the beabadoobee song from a short audio clip",
    },
    {
      name: "Anti Ghost Ping",
      href: "https://discord.com/api/oauth2/authorize?client_id=699522828147490826&permissions=274878187648&scope=bot",
      description: "a discord bot that catches ghost pings",
    },
    {
      name: "Dolos",
      href: "https://github.com/Leastrio/Dolos",
      description: "appear offline in league and valorant while you still play",
    },
  ];

  const button_files = import.meta.glob("/src/lib/assets/buttons/*.{gif,png,webp}", {
    eager: true,
    import: "default",
  });

  const buttons = Object.entries(button_files).map(([path, src]) => {
    const name = path.split("/").pop().replace(/\.\w+$/, "");
    return { src, alt: name.replaceAll(/[-_]/g, " ") };
  });
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="[view-transition-name:page-hero]">
    <RoughBox className="mb-6" strokeColor="#d6336c" strokeWidth={3} roughness={2}>
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-4 px-6 text-center">
        <h1 class="text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#e8609a,6px_6px_0_#2d2d2d]">
          LEASTRIO
        </h1>
      </div>
    </RoughBox>
  </div>

  <RoughBox className="mb-6" strokeColor="#7c6b96" roughness={1.5}>
    <div class="bg-[#f4eef8] night:bg-[#2a2340] p-5">
      <div class="text-[#2d2d2d] night:text-[#f0e6ff] leading-relaxed">
        <p class="text-xl font-black">hi, i'm jacob!</p>
        <p class="mt-2">i go by leastrio on the internet. i'm a software developer who mostly writes elixir, and i love music. i go to <a href="https://encoreapp.fm/leastrio" target="_blank" rel="noopener" class="relative font-semibold">a lot of concerts<RoughUnderline color="#7c6b96" /></a>.</p>
        <p class="mt-2">most of my projects are open-source, so check them out on my <a href="https://github.com/Leastrio" target="_blank" rel="noopener" class="relative font-semibold">github<RoughUnderline color="#7c6b96" /></a>!</p>
      </div>
 
      <div class="mt-4 pt-3 border-t-2 border-dashed border-[#d4c4e4] night:border-[#4a3d66] flex flex-wrap items-center justify-center gap-x-4 gap-y-2 text-[15px] text-[#5d4a78] night:text-[#d8cbe8]">
        <a href="mailto:jacob@leastr.io" class="hover:underline">
          📫 <span class="hidden sm:inline">jacob@leastr.io</span><span class="sm:hidden">email</span>
        </a>
        <span class="opacity-50" aria-hidden="true">✦</span>
        <a href="https://discord.com/users/256972966833684480" target="_blank" rel="noopener" class="hover:underline">
          💬 <span class="hidden sm:inline">discord: @leastrio</span><span class="sm:hidden">discord</span>
        </a>
      </div>
    </div>
  </RoughBox>

  <NowPlaying initial={data.track} />

  <RoughBox className="mb-6" strokeColor="#4a7c9b" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8d4e8] night:bg-[#1c2c3a]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h3 class="text-xl font-bold text-[#b8d4e8]">:: Projects ::</h3>
      </div>

      <div class="p-5 grid sm:grid-cols-2 gap-x-6 gap-y-4">
        {#each projects as project}
          <div class="min-w-0">
            <span class="text-[#4a7c9b] night:text-[#8fb8d8]">◆</span>
            <a
              href={project.href}
              target="_blank"
              rel="noreferrer"
              class="relative font-bold text-[#1a3d5c] hover:text-[#0d2236] night:text-[#e6f0f8] night:hover:text-white"
            >
              {project.name}
              <RoughUnderline color="#4a7c9b" />
            </a>
            <p class="mt-1 text-sm leading-snug text-[#416b87] night:text-[#a8c4d8]">{project.description}</p>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[repeating-linear-gradient(45deg,#e8d4f0,#e8d4f0_10px,#d4b8e8_10px,#d4b8e8_20px)] night:bg-[repeating-linear-gradient(45deg,#2e2440,#2e2440_10px,#382c4e_10px,#382c4e_20px)]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4 flex items-baseline justify-between">
        <h3 class="text-xl font-bold text-[#d4b8e8]">:: Blog Posts ::</h3>
        <a href="/blog" class="relative font-mono text-xs font-bold text-[#d4b8e8] hover:text-white">
          all posts →
          <RoughUnderline color="#d4b8e8" />
        </a>
      </div>

      <div class="p-5 grid sm:grid-cols-2 gap-4">
        {#each latest as post (post.slug)}
          <div style:view-transition-name={`post-${post.slug}`}>
            <RoughBox strokeColor="#8b7ba8" roughness={1.2} className="h-full transition-transform duration-200 hover:-translate-y-1 hover:-rotate-1 hover:scale-[1.02]">
              <div class="relative h-full bg-white night:bg-[#2a2238] p-4">
                <a class="block after:absolute after:inset-0" href={`/post/${post.slug}`}>
                  <p class="font-bold text-[#2d2d2d] night:text-[#f0e6ff]" style:view-transition-name={`post-title-${post.slug}`}>{post.title}</p>
                  <p class="text-sm text-[#6b5b7b] night:text-[#b8a8d0]">{post.date}</p>
                </a>
                <div class="relative z-10 mt-2 flex flex-wrap gap-2 pointer-events-none">
                  {#each post.tags as tag}
                    <span class="pointer-events-auto"><TagChip {tag} /></span>
                  {/each}
                </div>
              </div>
            </RoughBox>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#C24B78" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#e0a3ba] night:bg-[#3a2230]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h3 class="text-xl font-bold text-[#e0a3ba]">:: Sticker Wall ::</h3>
      </div>
      <div class="pt-4 p-5">
        <StickerWall />
      </div>
    </div>
  </RoughBox>

  <div class="grid md:grid-cols-2 gap-x-6 items-start">
    <RoughBox className="mb-6" strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#b8e6b8] night:bg-[#1e3324]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h3 class="text-xl font-bold text-[#b8e6b8]">:: Visitors ::</h3>
        </div>
        <div class="p-5">
          <VisitorCounter />
          <div class="mt-4 text-center">
            <a href="/internals" class="relative font-mono text-xs font-bold text-[#1a5c1a] hover:text-[#0d2d0d] night:text-[#b8e6b8] night:hover:text-white">
              check the site stats →
              <RoughUnderline color="#2d8a2d" />
            </a>
          </div>
        </div>
      </div>
    </RoughBox>

    <RoughBox className="mb-6" strokeColor="#8b6914" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#ffe8b8] night:bg-[#3a3020]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h3 class="text-xl font-bold text-[#ffe8b8]">:: Web Ring ::</h3>
        </div>
        <div class="p-5 flex items-center justify-center gap-4">
          <RoughBox strokeColor="#8b6914" roughness={1.5} className="transition-transform duration-200 hover:-rotate-5 hover:scale-[1.02]">
            <a class="block bg-[#ffcc66] hover:bg-[#ffbb33] px-4 py-2 font-bold text-xl text-[#2d2d2d] transition-colors" href="/ring/leastr.io/prev" aria-label="previous site">
              {"<"}
            </a>
          </RoughBox>
          <a class="relative text-[#8b6914] hover:text-[#5c4a0f] night:text-[#ffe8b8] night:hover:text-white font-bold text-lg" href="/ring/leastr.io/rand">
            rand
          </a>
          <RoughBox strokeColor="#8b6914" roughness={1.5} className="transition-transform duration-200 hover:rotate-5 hover:scale-[1.02]">
            <a class="block bg-[#ffcc66] hover:bg-[#ffbb33] px-4 py-2 font-bold text-xl text-[#2d2d2d] transition-colors" href="/ring/leastr.io/next" aria-label="next site">
              {">"}
            </a>
          </RoughBox>
        </div>
      </div>
    </RoughBox>
  </div>

  <footer class="mt-8 flex flex-col items-center gap-4">
    <div class="flex flex-wrap justify-center gap-2">
      {#each buttons as button}
        <img src={button.src} alt={button.alt} width="88" height="31" class="[image-rendering:pixelated]">
      {/each}
    </div>

    <img class="h-auto w-40" src={linux} alt="linux gif">
  </footer>
</main>
