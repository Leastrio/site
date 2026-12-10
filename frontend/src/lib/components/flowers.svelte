<script>
  import { onMount } from "svelte";
  import rough from "roughjs";
  import { current_season } from "$lib/season.js";
  import { palettes, shapes } from "$lib/season_shapes.js";

  let { dim = false } = $props();

  const season = current_season();

  const palette = palettes[season];
  const rain = season === "rain";
  const opacity = $derived((season === "snow" ? 0.8 : rain ? 0.5 : 0.45) * (dim ? 0.5 : 1));

  let svgs = [];
  const flowers = Array.from({ length: season === "snow" ? 36 : rain ? 70 : 24 }, () => ({
    left: Math.random() * (rain ? 115 : 100),
    size: rain ? 14 + Math.random() * 8 : 18 + Math.random() * 24,
    duration: rain ? 0.7 + Math.random() * 0.5 : 12 + Math.random() * 12,
    delay: rain ? -Math.random() * 1.2 : -Math.random() * 20,
    drift: 30 + Math.random() * 70,
    rotation: 360 + Math.random() * 540,
    color: palette[Math.floor(Math.random() * palette.length)],
  }));

  onMount(() => {
    for (let i = 0; i < flowers.length; i++) {
      shapes[season](svgs[i], rough.svg(svgs[i]), flowers[i].color);
    }
  });
</script>

<div class="background" style={`--opacity:${opacity}`}>
  {#each flowers as flower, i}
    <div
      class="flower"
      class:rain
      style={`
        left:${flower.left}%;
        animation-duration:${flower.duration}s;
        animation-delay:${flower.delay}s;
        --drift:${flower.drift}px;
        --rotation:${flower.rotation}deg;
        width:${flower.size}px;
        height:${flower.size}px;
      `}
    >
      <svg
        bind:this={svgs[i]}
        width={flower.size}
        height={flower.size}
        viewBox="0 0 100 100"
      />
    </div>
  {/each}
</div>

<style>
  .background {
    position: fixed;
    inset: 0;
    pointer-events: none;
    overflow: hidden;
    z-index: 0;
  }

  .flower {
    position: absolute;
    top: -60px;
    opacity: var(--opacity);
    animation: fall linear infinite;
    will-change: transform;
  }

  .flower.rain {
    animation-name: rainfall;
  }

  @keyframes rainfall {
    from { transform: translate(0, -80px); }
    to   { transform: translate(-140px, 110vh); }
  }

  @keyframes fall {
    from {
      transform:
        translateY(-80px)
        translateX(0)
        rotate(0deg);
    }

    25% {
      transform:
        translateY(25vh)
        translateX(calc(var(--drift) * .5))
        rotate(calc(var(--rotation) * .25));
    }

    50% {
      transform:
        translateY(50vh)
        translateX(calc(var(--drift) * -.5))
        rotate(calc(var(--rotation) * .5));
    }

    75% {
      transform:
        translateY(75vh)
        translateX(var(--drift))
        rotate(calc(var(--rotation) * .75));
    }

    to {
      transform:
        translateY(110vh)
        translateX(calc(var(--drift) * -.25))
        rotate(var(--rotation));
    }
  }
</style>
