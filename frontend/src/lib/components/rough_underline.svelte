<script>
  import rough from 'roughjs';

  let { 
    color = "#2d8a2d",
  } = $props();
  let container;
  let svg;
  let width = $state(0);
  let height = $state(0);

  $effect(() => {
      while (svg.firstChild) {
        svg.removeChild(svg.firstChild)
      }

      const rc = rough.svg(svg)
      const line = rc.line(0, 4, 100, 4, {
        stroke: color,
        strokeWidth: 2,
        roughness: 1.5,
        bowing: 2
      })

      svg.appendChild(line);
    })

</script>

<svg bind:this={svg} class="absolute bottom-0 left-0 h-2 pointer-events-none overflow-visible w-full" viewBox="0 0 100 8" preserveAspectRatio="none"/>
