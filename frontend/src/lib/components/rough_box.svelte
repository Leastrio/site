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
  let svg;
  let width = $state(0);
  let height = $state(0);

  $effect(() => {
    while (svg.firstChild) {
      svg.removeChild(svg.firstChild);
    }

    const rc = rough.svg(svg);
    const x0 = 2, y0 = 2, x1 = width - 2, y1 = height - 2;

    if (fillColor) {
      svg.appendChild(rc.rectangle(x0, y0, x1 - x0, y1 - y0, {
        fill: fillColor,
        fillStyle: "solid",
        stroke: "none",
        roughness,
      }));
    }

    const edges = [
      [x0, y0, x1, y0],
      [x1, y0, x1, y1],
      [x1, y1, x0, y1],
      [x0, y1, x0, y0],
    ];

    for (const [ax, ay, bx, by] of edges) {
      const length = Math.hypot(bx - ax, by - ay) || 1;
      svg.appendChild(rc.line(ax, ay, bx, by, {
        stroke: strokeColor,
        strokeWidth,
        roughness,
        bowing: Math.min(1, 600 / length),
      }));
    }
  });

</script>

<div bind:clientWidth={width} bind:clientHeight={height} class={`relative ${className}`}>
  <svg bind:this={svg} class="absolute inset-0 z-20 w-full h-full pointer-events-none overflow-visible"/>
  {@render children()}
</div>
