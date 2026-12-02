<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"
  import StickerWall from "$lib/components/sticker_wall.svelte"
  import linux from '$lib/assets/penquin_flips.gif';

  let { data } = $props();

  const links = [
    { name: "Github", href: "https://github.com/Leastrio/" },
    { name: "Web Ring Info", href: "/ring" },
  ];

  const projects = [
    { name: "Encore", href: "https://encoreapp.fm" },
    { name: "Anti Ghost Ping", href: "https://discord.com/api/oauth2/authorize?client_id=699522828147490826&permissions=274878187648&scope=bot" },
    { name: "Shaco", href: "https://github.com/Leastrio/Shaco" },
    { name: "Dolos", href: "https://github.com/Leastrio/Dolos" },
    { name: "Beabadooble", href: "https://beabadooble.com/" },
  ];
</script>

<main class="relative max-w-lg mx-auto py-8 px-4">
  <RoughBox className="mb-6" strokeColor="#5d4e37" strokeWidth={3} roughness={2}>
    <div class="bg-[#2d2d2d] py-4 px-6">
      <h1 class="text-center text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#ff6cb3,6px_6px_0_#2d2d2d]">
        LEASTRIO
      </h1>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#7c6b96" roughness={1.5}>
    <div class="bg-[#f4eef8] p-4">
      <div class="flex flex-col md:flex-row justify-center gap-2 md:gap-6 text-sm">
          <a href="mailto:jacob@leastr.io" class="text-[#5d4a78] hover:text-[#3d2c57] transition-colors">
            📫 jacob@leastr.io
          </a>

          <span class="hidden md:block text-[#9b8ab5]">✦</span>

          <span class="text-[#6b5b84]">
            💬 discord: @leastrio
          </span>
        </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8e6b8]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#b8e6b8]">:: Links ::</h3>
      </div>

      <div class="p-5 space-y-3">
        {#each links as link}
          <div class="flex items-center gap-2">
            <span class="text-[#2d8a2d]">&#9733;</span>
            <a class="relative text-[#1a5c1a] hover:text-[#0d2d0d] font-bold" href={link.href}>
              {link.name}
              <RoughUnderline color="#2d8a2d" />
            </a>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>
  
  <RoughBox className="mb-6" strokeColor="#4a7c9b" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8d4e8]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#b8d4e8]">:: Projects ::</h3>
      </div>

      <div class="p-5 space-y-3">
        {#each projects as project}
          <div class="flex items-center gap-2">
            <span class="text-[#4a7c9b]">&#9670;</span>
            <a class="relative text-[#2d5a7b] hover:text-[#1a3d5c] font-bold" href={project.href}>
              {project.name}
              <RoughUnderline color="#4a7c9b" />
            </a>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[repeating-linear-gradient(45deg,#e8d4f0,#e8d4f0_10px,#d4b8e8_10px,#d4b8e8_20px)]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#d4b8e8]">:: Blog Posts ::</h3>
      </div>

      <div class="p-5 space-y-4">
        {#each data.posts.sort((a, b) => new Date(b.date) - new Date(a.date)) as post}
          <RoughBox strokeColor="#8b7ba8" roughness={1.2} className="transition-transform duration-200 hover:-translate-y-1 hover:-rotate-1 hover:scale-[1.02]">
            <a class="block bg-white p-4 hover:bg-[#f8f0ff] transition-colors" href={`/post/${post.slug}`}>
              <p class="text-lg font-bold text-[#2d2d2d]">
                {post.title}
              </p>
              <p class="text-sm text-[#6b5b7b]">
                {post.date}
              </p>
            </a>
          </RoughBox>
        {/each}
      </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#C24B78" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#e0a3ba]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#e0a3ba]">:: Sticker Wall ::</h3>
      </div>

      <div class="pt-4 p-5">
        <StickerWall />
      </div>
    </div>
  </RoughBox>


  <RoughBox strokeColor="#8b6914" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#ffe8b8]">
      <div class="bg-[#2d2d2d] py-2 px-4">
        <h3 class="text-xl font-bold text-[#ffe8b8]">:: Web Ring ::</h3>
      </div>

      <div class="p-5 flex items-center gap-4">
        <RoughBox strokeColor="#8b6914" roughness={1.5} className="transition-transform duration-200 hover:-rotate-5 hover:scale-[1.02]">
          <a class="block bg-[$ffcc66] hover:bg-[#ffbb33] px-4 py-2 font-bold text-xl text-[#2d2d2d] transition-colors" href="/ring/leastr.io/prev">
            {"<"}
          </a>
        </RoughBox>
        <a class="relative text-[#8b6914] hover:text-[#5c4a0f] font-bold text-lg" href="/ring/leastr.io/rand">
          rand
        </a>
        <RoughBox strokeColor="#8b6914" roughness={1.5} className="transition-transform duration-200 hover:rotate-5 hover:scale-[1.02]">
          <a class="block bg-[$ffcc66] hover:bg-[#ffbb33] px-4 py-2 font-bold text-xl text-[#2d2d2d] transition-colors" href="/ring/leastr.io/next">
            {">"}
          </a>
        </RoughBox>
      </div>
    </div>
  </RoughBox>

  <img id="image" class="h-auto w-3xs mx-auto" src={linux} alt="linux gif">
</main>

