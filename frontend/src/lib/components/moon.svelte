<script>
  import { onMount } from "svelte";
  import rough from "roughjs";

  let svg;

  onMount(() => {
    const rc = rough.svg(svg);
    svg.appendChild(rc.circle(50, 50, 70, { fill: "#fff3c4", fillStyle: "solid", stroke: "#e8d48a", strokeWidth: 2, roughness: 1.5 }));
    svg.appendChild(rc.circle(68, 40, 62, { fill: "#1f1b2e", fillStyle: "solid", stroke: "none", roughness: 1.2 }));
  });
</script>

<svg bind:this={svg} viewBox="0 0 100 100" class="fixed top-2.5 right-1.5 w-8 h-8 sm:top-4 sm:right-4 sm:w-16 sm:h-16 pointer-events-none z-0 opacity-90"></svg>
