<script>
  import rough from "roughjs";

  let { values = [], color = "#6b4e8d", points = 60 } = $props();

  const W = 300, H = 56;
  let svg = $state();

  $effect(() => {
    const data = values;
    if (!svg) return;
    svg.replaceChildren();
    if (data.length < 2) return;

    const lo = Math.min(...data);
    const hi = Math.max(...data);
    const span = hi - lo || 1;
    const step = W / (points - 1);
    const start = (points - data.length) * step;

    const line = data.map((v, i) => [start + i * step, H - 6 - ((v - lo) / span) * (H - 12)]);
    svg.appendChild(rough.svg(svg).linearPath(line, { stroke: color, strokeWidth: 2, roughness: 0.9 }));
  });
</script>

<svg bind:this={svg} viewBox={`0 0 ${W} ${H}`} class="w-full h-auto block"></svg>
