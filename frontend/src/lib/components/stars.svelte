<script>
  const stars = Array.from({ length: 28 }, () => ({
    left: Math.random() * 100,
    top: Math.random() * 60,
    size: 1 + Math.random() * 1.5,
    duration: 2 + Math.random() * 3,
    delay: -Math.random() * 5,
  }));
</script>

<div class="sky">
  {#each stars as s}
    <span
      class="star"
      style={`left:${s.left}%; top:${s.top}%; width:${s.size}px; height:${s.size}px; animation-duration:${s.duration}s; animation-delay:${s.delay}s;`}
    ></span>
  {/each}
</div>

<style>
  .sky {
    position: fixed;
    inset: 0;
    pointer-events: none;
    z-index: 0;
  }

  .star {
    position: absolute;
    border-radius: 50%;
    background: #ffffff;
    animation: twinkle ease-in-out infinite alternate;
  }

  @keyframes twinkle {
    from { opacity: 0.2; }
    to { opacity: 0.9; }
  }

  @media (prefers-reduced-motion: reduce) {
    .star { animation: none; opacity: 0.6; }
  }
</style>
