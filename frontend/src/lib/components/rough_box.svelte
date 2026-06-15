<script>
  import rough from 'roughjs';

  let { 
    children,
    className = "",
    strokeColor = "#2d2d2d",
    fillColor = undefined,
    roughness = 1.5,
    strokeWidth = 2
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
      const rectangle = rc.rectangle(
        2, 
        2, 
        width - 2 * 2, 
        height - 2 * 2, 
        {
          stroke: strokeColor,
          strokeWidth,
          roughness,
          fill: fillColor,
          fillStyle: fillColor ? 'solid' : undefined,
          bowing: 1
        }
      );

      svg.appendChild(rectangle);
    })

</script>

<div bind:this={container} bind:clientWidth={width} bind:clientHeight={height} class={`relative ${className}`}>
  <svg bind:this={svg} class="absolute inset-0 z-20 w-full h-full pointer-events-none overflow-visible"/>
  {@render children()}
</div>
