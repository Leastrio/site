<script module>
  let cached = null;
</script>
<script>
  import { onMount } from "svelte";
  import RoughBox from "$lib/components/rough_box.svelte";
  import { get_socket } from "$lib/socket.js";
  import { untrack } from "svelte";

  let { initial = null } = $props();
  let track = $state(cached ?? untrack(() => initial));
  let now = $state(Date.now());

  function ago(unix) {
    const s = Math.floor(now / 1000 - unix);
    if (s < 60) return "just now";
    const m = Math.floor(s / 60);
    if (m < 60) return `${m}m ago`;
    const h = Math.floor(m / 60);
    if (h < 24) return `${h}h ago`;
    return `${Math.floor(h / 24)}d ago`;
  }

  onMount(() => {
    const channel = get_socket().channel("music:now");
    channel.on("track", (payload) => (track = cached = payload.track));
    channel.join().receive("ok", (reply) => (track = cached = reply.track));

    const clock = setInterval(() => (now = Date.now()), 30_000);

    return () => {
      channel.leave();
      clearInterval(clock);
    };
  });
</script>

{#if track}
  <RoughBox className="mb-6" strokeColor="#b94a4a" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#ffc9c9] night:bg-[#3a2024]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4 flex items-center justify-between">
        <h3 class="text-xl font-bold text-[#ffc9c9]">
          :: {track.now_playing ? "Now Playing" : "Last Played"} ::
        </h3>
        {#if track.now_playing}
          <span class="eq" aria-hidden="true"><i></i><i></i><i></i></span>
        {/if}
      </div>

      <a href={track.url} target="_blank" rel="noreferrer" class="group flex items-center gap-4 p-4">
        <RoughBox strokeColor="#2d2d2d" roughness={1.2} className="shrink-0">
          {#if track.cover}
            <img src={track.cover} alt="" width="64" height="64" class="block w-16 h-16 object-cover" />
          {:else}
            <div class="w-16 h-16 bg-[repeating-linear-gradient(135deg,#e7a0a0,#e7a0a0_6px,#f3b8b8_6px,#f3b8b8_12px)]"></div>
          {/if}
        </RoughBox>

        <div class="min-w-0">
          <p class="font-bold truncate text-[#2d2d2d] night:text-[#ffe6e6] group-hover:underline">{track.title}</p>
          <p class="text-sm truncate text-[#6b2c2c] night:text-[#f0c4c4]">
            {track.artist}{track.album ? ` · ${track.album}` : ""}
          </p>
          <p class="mt-1 font-mono text-xs text-[#8a3a3a] night:text-[#d89a9a]">
            {#if track.now_playing}
              ▶ listening right now
            {:else if track.played_at}
              last played {ago(track.played_at)}
            {:else}
              ⏸ paused
            {/if}
          </p>
        </div>
      </a>
    </div>
  </RoughBox>
{/if}

<style>
  .eq {
    display: inline-flex;
    gap: 2px;
    align-items: flex-end;
    height: 14px;
  }
  .eq i {
    width: 3px;
    background: #ffc9c9;
    animation: eq 0.9s ease-in-out infinite alternate;
  }
  .eq i:nth-child(2) { animation-delay: -0.3s; }
  .eq i:nth-child(3) { animation-delay: -0.6s; }
  @keyframes eq {
    from { height: 3px; }
    to { height: 14px; }
  }
  @media (prefers-reduced-motion: reduce) {
    .eq i { animation: none; height: 10px; }
  }
</style>
