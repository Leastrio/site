<script>
  import rough from 'roughjs';

  let { color = "#2d8a2d" } = $props();
  let svg;

  $effect(() => {
    while (svg.firstChild) {
      svg.removeChild(svg.firstChild);
    }

    const rc = rough.svg(svg);
    svg.appendChild(rc.line(0, 4, 100, 4, {
      stroke: color,
      strokeWidth: 2,
      roughness: 1.5,
      bowing: 2,
    }));
  });
</script>

<svg
  bind:this={svg}
  class="absolute top-full left-0 -mt-0.5 h-2 w-full pointer-events-none overflow-visible"
  viewBox="0 0 100 8"
  preserveAspectRatio="none"
  aria-hidden="true"
/>
