<script>
  import RoughBox from "$lib/components/rough_box.svelte";
  import EmojiPicker from "$lib/components/emoji_picker.svelte";
  import { onMount } from "svelte";
  import { get_socket } from "$lib/socket.js";

  let wall;
  let stickers = $state([]);

  let show_picker = $state(false);
  let picker_x = $state(0);
  let picker_y = $state(0);

  let pending_sticker;
  let placed_sticker = $state(null);

  function add_sticker(sticker, fresh = true) {
    if (stickers.some((s) => s.id === sticker.id)) return;
    stickers = [...stickers, { ...sticker, fresh }];
  }

  onMount(() => {
    placed_sticker = localStorage.getItem("sticker_placed");

    fetch("/api/stickers")
      .then((res) => res.json())
      .then((list) => list.forEach((s) => add_sticker(s, false)));

    const channel = get_socket().channel("stickers:wall");
    channel.on("new_sticker", (s) => add_sticker(s));
    channel.join();

    return () => channel.leave();
  });

  function handle_wall_click(e) {
    if (placed_sticker) return;

    const rect = wall.getBoundingClientRect();
    const x = ((e.clientX - rect.left) / rect.width) * 100;
    const y = ((e.clientY - rect.top) / rect.height) * 100;

    pending_sticker = { x, y };
    picker_x = Math.min(e.clientX, window.innerWidth - 352);
    picker_y = Math.min(e.clientY, window.innerHeight - 435);
    show_picker = true;
  }

  async function select_emoji(e) {
    const sticker = {
      sticker: e.detail.native,
      x: Number(pending_sticker.x.toFixed(1)),
      y: Number(pending_sticker.y.toFixed(1)),
      rot: Number((Math.random() * 30 - 15).toFixed(1)),
      scale: Number((0.9 + Math.random() * 0.3).toFixed(2)),
    };

    show_picker = false;

    try {
      const res = await fetch("/api/stickers", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(sticker),
      });
      if (!res.ok) throw new Error("failed to place sticker");

      add_sticker(await res.json());
      placed_sticker = sticker.sticker;
      localStorage.setItem("sticker_placed", sticker.sticker);
    } catch (err) {
      console.error(err);
    }
  }
</script>

<p class="text-xs text-center font-mono text-[#6b4e5e] night:text-[#e0a3ba] mb-4">
  {#if placed_sticker} 
    you placed your sticker! {placed_sticker}
  {:else}
    click anywhere on the wall to place a sticker!
  {/if}
</p>

<RoughBox strokeColor="#9C5A78" roughness={1.2} className="z-20">
  <!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
  <div
    bind:this={wall}
    onclick={handle_wall_click}
    class="h-52 rounded-sm overflow-hidden wall-bg shadow-[inset_0_2px_8px_rgba(255,255,255,0.35)]"
    role="button"
    tabindex="0"
  >
    <div class="relative h-full w-full overflow-hidden">
      {#each stickers as sticker (sticker.id)}
        <span
          class="absolute text-2xl select-none pointer-events-none"
          style={`left: ${sticker.x}%; top: ${sticker.y}%; transform: translate(-50%, -50%) rotate(${sticker.rot}deg) scale(${sticker.scale});`}
        >
          <span class="inline-block" class:pop={sticker.fresh}>{sticker.sticker}</span>
        </span>
      {/each}

      <div class="absolute bottom-1 right-2 text-xs text-[#8B4513]/65 night:text-[#e0a3ba]/70 font-mono">
        {stickers.length} visitors left stickers
      </div>
    </div>
  </div>
</RoughBox>

{#if show_picker}
  <div class="fixed z-50" style={`left: ${picker_x}px; top: ${picker_y}px;`}>
    <EmojiPicker on:select={select_emoji} on:close={() => show_picker = false} />
  </div>
{/if}


<style>
  .wall-bg {
    background:
      radial-gradient(circle at 15% 20%, rgba(255,255,255,0.28) 0%, transparent 22%),
      radial-gradient(circle at 80% 70%, rgba(255,192,203,0.18) 0%, transparent 25%),
      radial-gradient(circle at 60% 25%, rgba(212,184,232,0.16) 0%, transparent 20%),

      repeating-linear-gradient(
        0deg,
        transparent,
        transparent 27px,
        rgba(156, 90, 120, 0.06) 27px,
        rgba(156, 90, 120, 0.06) 28px
      ),
      repeating-linear-gradient(
        90deg,
        transparent,
        transparent 27px,
        rgba(156, 90, 120, 0.06) 27px,
        rgba(156, 90, 120, 0.06) 28px
      ),

      linear-gradient(
        135deg,
        #fff4f8 0%,
        #ffe6ef 50%,
        #f4d6e4 100%
      );
  }

  :global(.night) .wall-bg {
    background:
      repeating-linear-gradient(0deg, transparent, transparent 27px, rgba(224,163,186,0.08) 27px, rgba(224,163,186,0.08) 28px),
      repeating-linear-gradient(90deg, transparent, transparent 27px, rgba(224,163,186,0.08) 27px, rgba(224,163,186,0.08) 28px),
      linear-gradient(135deg, #2e1f2a 0%, #3a2533 50%, #432a3a 100%);
  }

  .pop {
    animation: pop 0.45s cubic-bezier(0.34, 1.56, 0.64, 1);
  }

  @keyframes pop {
    from { transform: scale(0) rotate(-30deg); }
    to   { transform: scale(1) rotate(0); }
  }
</style>
