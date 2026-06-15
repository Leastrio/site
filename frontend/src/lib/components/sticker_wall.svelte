<script>
  import RoughBox from "$lib/components/rough_box.svelte";
  import EmojiPicker from "$lib/components/emoji_picker.svelte";
  import { onMount } from "svelte";
  import { Picker } from "emoji-mart";

  let wall;
  let stickers = $state([]);

  let show_picker = $state(false);
  let picker_x = $state(0);
  let picker_y = $state(0);

  let pending_sticker;
  let placed_sticker = $state(null);

  onMount(async () => {
    placed_sticker = localStorage.getItem("sticker_placed");
    const res = await fetch("/api/stickers")
    stickers = await res.json()
  })

  function handle_wall_click(e) {
    if (placed_sticker) {
      return;
    }

    const rect = wall.getBoundingClientRect();
    const x = ((e.clientX - rect.left) / rect.width) * 100;
    const y = ((e.clientY - rect.top) / rect.height) * 100;
    
    pending_sticker = { x, y };
    picker_x = Math.min(e.clientX, window.innerWidth - 352);
    picker_y = Math.min(e.clientY, window.innerHeight - 435);
    show_picker = true;
  }

  async function select_emoji(e) {
    const emoji = e.detail.native

    const sticker = {
      sticker: emoji,
      x: Number(pending_sticker.x.toFixed(1)),
      y: Number(pending_sticker.y.toFixed(1)),
      rot: Number((Math.random() * 30 - 15).toFixed(1)),
      scale: Number((0.9 + Math.random() * 0.3).toFixed(2))
    };

    show_picker = false;

    try {
      const res = await fetch("/api/stickers", {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify(sticker)
      })

      if (!res.ok) {
        throw new Error("failed to place sticker")
      }

      stickers = [...stickers, sticker];
      placed_sticker = emoji;
      localStorage.setItem("sticker_placed", emoji);
    } catch (err) {
      console.error(err);
    }

  }
</script>

<p class="text-xs text-center font-mono text-[#6b4e5e] mb-4">
  {#if placed_sticker} 
    you placed your sticker! {placed_sticker}
  {:else}
    click anywhere on the wall to place a sticker!
  {/if}
</p>

<RoughBox strokeColor="#9C5A78" roughness={1.2} className="z-20">
  <div
    bind:this={wall}
    onclick={handle_wall_click}
    class="h-52 rounded-sm overflow-hidden wall-bg shadow-[inset_0_2px_8px_rgba(255,255,255,0.35)]"
    role="button"
    tabindex="0"
  >
    <div class="relative h-full w-full overflow-hidden">
      {#each stickers as sticker}
        <span class="absolute text-2xl select-none transition-transform duration-200 pointer-events-none" style={`left: ${sticker.x}%; top: ${sticker.y}%; transform: translate(-50%, -50%) rotate(${sticker.rot}deg) scale(${sticker.scale});`}>{sticker.sticker}</span>
      {/each}

      <div class="absolute bottom-1 right-2 text-xs text-[#8B4513]/65 font-mono">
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
</style>
