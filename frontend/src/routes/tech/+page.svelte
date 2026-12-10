<script>
  import RoughBox from "$lib/components/rough_box.svelte"
  import RoughUnderline from "$lib/components/rough_underline.svelte"

  const tech = [
    { name: "Elixir", bg: "#d9c6f5", text: "#3c2a66", stroke: "#6b4e8d" },
    { name: "Phoenix", bg: "#ffd2bd", text: "#7a2e0e", stroke: "#e2541f" },
    { name: "Rust", bg: "#ffc9b8", text: "#6b2c1a", stroke: "#b9572e" },
    { name: "Svelte", bg: "#ffd8c4", text: "#7a3012", stroke: "#e0571f" },
    { name: "Nix", bg: "#b8d4e8", text: "#2d5a7b", stroke: "#4a7c9b" },
    { name: "SQLite", bg: "#c6dcea", text: "#123a52", stroke: "#2f6a8f" },
    { name: "Docker", bg: "#c4e2f7", text: "#0f4a73", stroke: "#2496ed" },
  ];

  const specs = [
    ["cpu", "AMD Ryzen 9 5900X"],
    ["gpu", "AMD Radeon RX 7900 XTX"],
    ["ram", "64 GB DDR4"],
    ["storage", "8 TB HDD + 1 TB NVMe + 1 TB SSD"],
    ["case", "Thermaltake The Tower 900"],
  ];
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="[view-transition-name:page-hero]">
    <RoughBox className="mb-6" strokeColor="#5fb88a" strokeWidth={3} roughness={2}>
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-4 px-6 text-center">
        <h1 class="text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#5fb88a,6px_6px_0_#2d2d2d]">
          TECH
        </h1>
      </div>
    </RoughBox>
  </div>

  <RoughBox className="mb-6" strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8e6b8] night:bg-[#1e3324]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#b8e6b8]">:: Favorite Tech ::</h2>
      </div>
      <div class="p-5 flex flex-wrap justify-center gap-4">
        {#each tech as item, i}
          <RoughBox
            strokeColor={item.stroke}
            strokeWidth={2}
            roughness={1.4}
            className={`inline-block transition-transform duration-200 ${i % 2 ? "hover:rotate-2" : "hover:-rotate-2"}`}
          >
            <span class="block px-4 py-2 text-lg font-black" style={`background:${item.bg};color:${item.text}`}>
              {item.name}
            </span>
          </RoughBox>
        {/each}
      </div>
    </div>
  </RoughBox>

  <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#e8d4f0] night:bg-[#2e2440]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#d4b8e8]">:: Daily Drivers ::</h2>
      </div>
      <ul class="p-5 space-y-2 text-[#4a3066] night:text-[#e8d4f0]">
        <li><span class="text-[#6b4e8d]">★</span> <b>OS</b> NixOS</li>
        <li><span class="text-[#6b4e8d]">★</span> <b>Editor</b> Neovim</li>
        <li>
          <span class="text-[#6b4e8d]">★</span> <b>Keyboard</b> Sofle ·
          <a href="/post/keyboard-config" class="relative font-bold">read the post<RoughUnderline color="#6b4e8d" /></a>
        </li>
        <li>
          <span class="text-[#6b4e8d]">★</span> <b>Machines</b> desktop, server, media server, macbook ·
          <a href="https://github.com/Leastrio/nix-config" class="relative font-bold">config<RoughUnderline color="#6b4e8d" /></a>
        </li>
      </ul>
    </div>
  </RoughBox>

  <RoughBox strokeColor="#8b6914" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#ffe8b8] night:bg-[#3a3020]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#ffe8b8]">:: PC Specs ::</h2>
      </div>
      <div class="px-5 py-3 font-mono text-sm">
        {#each specs as [part, value]}
          <div class="flex justify-between gap-6 py-2 border-b border-dotted border-[#8b6914] last:border-0 text-[#6b4e18] night:text-[#ffe8b8]">
            <span>{part}</span>
            <b class="text-right">{value}</b>
          </div>
        {/each}
      </div>
    </div>
  </RoughBox>
</main>
