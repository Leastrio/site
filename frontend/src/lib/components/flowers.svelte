<script>
  import { onMount } from "svelte";
  import rough from "roughjs";

  let svgs = [];
  const flowers = Array.from({ length: 24}, () => ({
    left: Math.random() * 100,
    size: 18 + Math.random() * 24,
    duration: 12 + Math.random() * 12,
    delay: -Math.random() * 20,
    drift: 30 + Math.random() * 70,
    rotation: 360 + Math.random() * 540,
    color: [
      ["#f8b6d2", "#d85d95"],
      ["#ffe6a8", "#cfa63b"],
      ["#d7c2ff", "#7b5fbf"],
      ["#c9f2c7", "#4c9654"],
    ][Math.floor(Math.random() * 4)]
  }));

  onMount(() => {
    for (let i = 0; i < flowers.length; i++) {
      const svg = svgs[i];
      const rc = rough.svg(svg);

      const [fill, stroke] = flowers[i].color;
      const petals = [
          [50,25],
          [75,50],
          [50,75],
          [25,50],
          [33,33],
          [67,33],
          [67,67],
          [33,67],
      ];

      for (const [x, y] of petals) {
        svg.appendChild(rc.ellipse(x, y, 22, 22, {
          fill,
          stroke,
          fillStyle: "solid",
          roughness: 2,
          strokeWidth: 1.8
        }));
      }

      svg.appendChild(rc.circle(50, 50, 18, {
        fill: "#ffe36e",
        stroke: "#9c7c00",
        fillStyle: "solid",
        roughness: 1.5
      }));
    }
  })
</script>

<div class="background">
  {#each flowers as flower, i}
    <div
      class="flower"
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
    opacity: .45;
    animation: fall linear infinite;
    will-change: transform;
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
