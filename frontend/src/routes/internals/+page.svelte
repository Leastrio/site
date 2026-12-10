<script>
  import { onMount } from "svelte";
  import RoughBox from "$lib/components/rough_box.svelte";
  import RoughSparkline from "$lib/components/rough_sparkline.svelte";
  import ProcessWeb from "$lib/components/process_web.svelte";
  import { get_socket } from "$lib/socket.js";

  const HISTORY = 60;

  let about = $state(null);
  let stats = $state(null);
  let history = $state({ processes: [], memory: [], work: [] });

  const add = (list, value) => [...list, value].slice(-HISTORY);

  onMount(() => {
    const channel = get_socket().channel("internals:live");

    channel.on("stats", (s) => {
      stats = s;
      history = {
        processes: add(history.processes, s.vm.processes),
        memory: add(history.memory, s.vm.memory.total),
        work: add(history.work, s.vm.reductions_per_sec),
      };
    });

    channel.join().receive("ok", (reply) => {
      about = reply;
      history = reply.history;
    });
    return () => channel.leave();
  });

  const num = (n) => (n == null ? "…" : n.toLocaleString());
  const mb = (bytes) => `${(bytes / 1024 / 1024).toFixed(1)} MB`;
  const kb = (bytes) => `${Math.round(bytes / 1024).toLocaleString()} KB`;

  function uptime(ms) {
    const s = Math.floor(ms / 1000);
    const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60);
    if (d) return `${d}d ${h}h ${m}m`;
    if (h) return `${h}h ${m}m ${s % 60}s`;
    return `${m}m ${s % 60}s`;
  }

  const PARTS = [
    ["processes", "#ff9ec7"],
    ["binary", "#8fd3ff"],
    ["code", "#c9a0f0"],
    ["ets", "#ffd23f"],
    ["atom", "#b8e6b8"],
  ];

  const memory_parts = $derived.by(() => {
    if (!stats) return [];
    const m = stats.vm.memory;
    const known = PARTS.reduce((sum, [key]) => sum + m[key], 0);
    return [
      ...PARTS.map(([key, color]) => ({ name: key, bytes: m[key], color })),
      { name: "other", bytes: Math.max(m.total - known, 0), color: "#d4d4d4" },
    ].map((part) => ({ ...part, pct: (part.bytes / m.total) * 100 }));
  });
</script>

{#snippet tile(label, value, note)}
  <div class="bg-white night:bg-[#2a2238] p-3 border-2 border-[#6b4e8d] night:border-[#8a6fb0] rounded-[4px_14px_6px_12px/12px_5px_14px_4px]">
    <p class="font-mono text-xs text-[#6b5b7b] night:text-[#b8a8d0]">{label}</p>
    <p class="text-2xl font-black text-[#2d2d2d] night:text-[#f0e6ff] tabular-nums">{value}</p>
    {#if note}
      <p class="font-mono text-[11px] text-[#8b7ba8] night:text-[#a89cc0]">{note}</p>
    {/if}
  </div>
{/snippet}

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="[view-transition-name:page-hero]">
    <RoughBox className="mb-6" strokeColor="#5b8fd8" strokeWidth={3} roughness={2}>
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-4 px-6 text-center">
        <h1 class="text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#5b8fd8,6px_6px_0_#2d2d2d]">
          SITE INTERNALS
        </h1>
      </div>
    </RoughBox>
  </div>

  {#if stats}
    <RoughBox className="mb-6" strokeColor="#6b4e8d" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#e8d4f0] night:bg-[#2e2440]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4 flex flex-wrap items-baseline justify-between gap-x-4">
          <h2 class="text-xl font-bold text-[#e8d4f0]">:: the BEAM ::</h2>
          {#if about}
            <span class="font-mono text-xs text-[#c4b4dc]">
              elixir {about.elixir} · otp {about.otp} · phoenix {about.phoenix} · {about.region}
            </span>
          {/if}
        </div>
        <div class="p-4 space-y-4">
          <div class="grid grid-cols-2 sm:grid-cols-4 gap-3">
            {@render tile("uptime", uptime(stats.vm.uptime_ms))}
            {@render tile("processes", num(stats.vm.processes), `of ${num(stats.vm.process_limit)} possible`)}
            {@render tile("memory", mb(stats.vm.memory.total))}
            {@render tile("work / sec", num(stats.vm.reductions_per_sec), "reductions")}
            {@render tile("run queue", num(stats.vm.run_queue), "waiting to run")}
            {@render tile("schedulers", num(stats.vm.schedulers), "one per cpu core")}
            {@render tile("atoms", num(stats.vm.atoms))}
            {@render tile("ports", num(stats.vm.ports), "sockets, files")}
          </div>

          <div class="space-y-3">
            {#each [["processes", history.processes, "#9a5fd8", num(stats.vm.processes)], ["memory", history.memory, "#d6336c", mb(stats.vm.memory.total)], ["work / sec", history.work, "#2d8a2d", num(stats.vm.reductions_per_sec)]] as [label, values, color, current]}
              <div class="bg-white night:bg-[#2a2238] px-3 pt-2 pb-1 rounded-[14px_4px_12px_6px/6px_12px_4px_14px] border-2 border-[#6b4e8d] night:border-[#8a6fb0]">
                <div class="flex justify-between font-mono text-xs text-[#6b5b7b] night:text-[#b8a8d0]">
                  <span>{label} · last minute</span>
                  <span class="font-bold">{current}</span>
                </div>
                <RoughSparkline {values} {color} points={HISTORY} />
              </div>
            {/each}
          </div>
        </div>
      </div>
    </RoughBox>

    <RoughBox className="mb-6" strokeColor="#4a7c9b" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#b8d4e8] night:bg-[#1c2c3a]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h2 class="text-xl font-bold text-[#b8d4e8]">:: memory ::</h2>
        </div>
        <div class="p-4">
          <div class="flex h-6 overflow-hidden border-2 border-[#2d2d2d] rounded-[8px_3px_7px_4px/4px_7px_3px_8px]">
            {#each memory_parts as part}
              <div style={`width:${part.pct}%; background:${part.color}`} title={`${part.name}: ${mb(part.bytes)}`}></div>
            {/each}
          </div>
          <div class="mt-3 flex flex-wrap gap-x-4 gap-y-1 font-mono text-xs text-[#2d5a7b] night:text-[#b8d4e8]">
            {#each memory_parts as part}
              <span class="inline-flex items-center gap-1.5">
                <span class="inline-block w-3 h-3 border border-[#2d2d2d]" style={`background:${part.color}`}></span>
                {part.name} {mb(part.bytes)}
              </span>
            {/each}
          </div>
        </div>
      </div>
    </RoughBox>

    <RoughBox className="mb-6" strokeColor="#8b6914" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#ffe8b8] night:bg-[#3a3020]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h2 class="text-xl font-bold text-[#ffe8b8]">:: biggest processes ::</h2>
        </div>
        <div class="p-4 space-y-1.5 font-mono text-xs text-[#6b4e18] night:text-[#ffe8b8]">
          {#each stats.top as proc}
            <div class="flex justify-between gap-3">
              <span class="truncate">{proc.name}</span>
              <span class="shrink-0 tabular-nums">{kb(proc.memory)}{proc.queue ? ` · ${proc.queue} queued` : ""}</span>
            </div>
          {/each}
        </div>
      </div>
    </RoughBox>

    <RoughBox className="mb-6" strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#b8e6b8] night:bg-[#1e3324]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h2 class="text-xl font-bold text-[#b8e6b8]">:: the site ::</h2>
        </div>
        <div class="p-4 grid grid-cols-2 sm:grid-cols-3 gap-3">
          {@render tile("here now", num(stats.site.online))}
          {@render tile("total visitors", num(stats.site.visitors))}
          {@render tile("stickers", num(stats.site.stickers))}
        </div>
      </div>
    </RoughBox>

    <RoughBox className="mb-6" strokeColor="#9C5A78" strokeWidth={2.5} roughness={1.8}>
      <div class="bg-[#ffe4ec] night:bg-[#3a2230]">
        <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
          <h2 class="text-xl font-bold text-[#ffd6e3]">:: process web ::</h2>
        </div>
        <div class="p-4">
          <ProcessWeb />
        </div>
      </div>
    </RoughBox>
  {/if}
</main>
