<script>
  import { onMount } from "svelte";
  import { forceSimulation, forceLink, forceManyBody, forceRadial, select, drag, zoom, zoomIdentity } from "d3";
  import rough from "roughjs";
  import RoughBox from "$lib/components/rough_box.svelte";

  let { data } = $props();

  const NS = "http://www.w3.org/2000/svg";
  const W = 640;
  const H = 360;
  const CX = W / 2;
  const CY = H / 2;
  const R = 125;
  const HOME = "leastr.io";
  const COLORS = ["#ffd23f", "#ff9ec7", "#8fd3ff", "#b8e6b8", "#c9a0f0", "#ffb3a7", "#f4e2b0", "#a8d4f0"];

  let svg, world, edge_layer, node_layer;
  let zoomer;
  let center = { x: CX, y: CY };

  const hash = (s) => {
    let h = 2166136261;
    for (const c of s) h = Math.imul(h ^ c.charCodeAt(0), 16777619);
    return h >>> 0;
  };

  function bow(a, b) {
    const mx = (a.x + b.x) / 2;
    const my = (a.y + b.y) / 2;
    const ox = mx - center.x;
    const oy = my - center.y;
    const len = Math.hypot(ox, oy) || 1;
    const k = Math.hypot(b.x - a.x, b.y - a.y) * 0.12;
    return [mx + (ox / len) * k, my + (oy / len) * k];
  }

  function zoom_by(factor) {
    select(svg).transition().duration(250).call(zoomer.scaleBy, factor);
  }

  function reset() {
    select(svg).transition().duration(500).call(zoomer.transform, zoomIdentity);
  }

  onMount(() => {
    const n = data.domains.length;

    const nodes = data.domains.map((domain, i) => {
      const a = (2 * Math.PI * i) / n - Math.PI / 2;
      return { id: domain, x: CX + R * Math.cos(a), y: CY + R * Math.sin(a), r: domain === HOME ? 13 : 10 };
    });
    const links = n > 1 ? nodes.map((node, i) => ({ source: node.id, target: nodes[(i + 1) % n].id })) : [];

    for (const l of links) {
      l.el = document.createElementNS(NS, "path");
      l.el.setAttribute("class", "ring-line stroke-[#7aa87a] night:stroke-[#7fb88f]");
      edge_layer.appendChild(l.el);
    }

    const rc = rough.svg(svg);
    for (const d of nodes) {
      const g = document.createElementNS(NS, "g");
      const dot = document.createElementNS(NS, "g");
      g.setAttribute("class", "ring-node");
      dot.setAttribute("class", "ring-dot");

      if (d.id === HOME) {
        dot.appendChild(rc.circle(0, 0, d.r * 2 + 12, { seed: hash(d.id) + 1, stroke: "#d6336c", strokeWidth: 1.4, roughness: 1.8 }));
      }
      dot.appendChild(
        rc.circle(0, 0, d.r * 2, {
          seed: hash(d.id),
          fill: COLORS[hash(d.id) % COLORS.length],
          fillStyle: "solid",
          stroke: "#2d2d2d",
          strokeWidth: 1.6,
          roughness: 1.3,
        }),
      );
      g.appendChild(dot);

      const label = document.createElementNS(NS, "text");
      label.setAttribute("class", "ring-label fill-[#5d4e37] night:fill-[#e0f0e0]");
      label.textContent = d.id;
      g.appendChild(label);

      if (d.id === HOME) {
        const here = document.createElementNS(NS, "tspan");
        here.setAttribute("class", "ring-here fill-[#d6336c] night:fill-[#ff9ec7]");
        here.setAttribute("dx", "6");
        here.textContent = "you are here";
        label.appendChild(here);
      }

      const title = document.createElementNS(NS, "title");
      title.textContent = `visit ${d.id}`;
      g.appendChild(title);

      let grab = null;
      select(g).call(
        drag()
          .clickDistance(4)
          .on("start", (e) => {
            grab = { x: e.x, y: e.y, moving: false };
          })
          .on("drag", (e) => {
            if (!grab.moving) {
              if (Math.hypot(e.x - grab.x, e.y - grab.y) < 4) return;
              grab.moving = true;
              sim.alphaTarget(0.3).restart();
              svg.classList.add("grabbing");
            }
            d.fx = e.x;
            d.fy = e.y;
          })
          .on("end", () => {
            if (grab?.moving) {
              sim.alphaTarget(0);
              svg.classList.remove("grabbing");
            }
            d.fx = null;
            d.fy = null;
            grab = null;
          }),
      );
      g.addEventListener("click", () => window.open(`https://${d.id}`, "_blank", "noopener"));

      d.el = g;
      d.label = label;
      node_layer.appendChild(g);
    }

    function draw() {
      for (const d of nodes) {
        d.el.setAttribute("transform", `translate(${d.x.toFixed(1)},${d.y.toFixed(1)})`);
        const a = Math.atan2(d.y - center.y, d.x - center.x);
        const c = Math.cos(a);
        const s = Math.sin(a);
        const off = d.r + (d.id === HOME ? 16 : 10);
        d.label.setAttribute("x", (c * off).toFixed(1));
        d.label.setAttribute("y", (s * off + 4 + (s > 0.5 ? 8 : s < -0.5 ? -4 : 0)).toFixed(1));
        d.label.setAttribute("text-anchor", c > 0.35 ? "start" : c < -0.35 ? "end" : "middle");
      }
      for (const l of links) {
        const a = l.source;
        const b = l.target;
        const [cx, cy] = bow(a, b);
        l.el.setAttribute("d", `M${a.x.toFixed(1)} ${a.y.toFixed(1)}Q${cx.toFixed(1)} ${cy.toFixed(1)} ${b.x.toFixed(1)} ${b.y.toFixed(1)}`);
      }
    }

    const sim = forceSimulation(nodes)
      .force("charge", forceManyBody().strength(-200))
      .force("link", forceLink(links).id((d) => d.id).distance(2 * R * Math.sin(Math.PI / Math.max(n, 2))).strength(0.3))
      .force("radial", forceRadial(R, CX, CY).strength(0.6))
      .velocityDecay(0.5)
      .on("tick", draw)
      .stop();

    sim.tick(200);

    let top = Infinity;
    let bottom = -Infinity;
    for (const d of nodes) {
      const s = Math.sin(Math.atan2(d.y - CY, d.x - CX));
      top = Math.min(top, d.y - d.r - (s < -0.5 ? 22 : 6));
      bottom = Math.max(bottom, d.y + d.r + (s > 0.5 ? 22 : 6));
    }
    const shift = H / 2 - (top + bottom) / 2;
    for (const d of nodes) d.y += shift;
    center = { x: CX, y: CY + shift };
    sim.force("radial").y(center.y);

    draw();

    zoomer = zoom()
      .scaleExtent([0.4, 4])
      .on("zoom", (e) => world.setAttribute("transform", e.transform));
    select(svg).call(zoomer).on("dblclick.zoom", null);

    return () => sim.stop();
  });
</script>

<main class="relative max-w-2xl mx-auto py-8 px-4">
  <div class="[view-transition-name:page-hero]">
    <RoughBox className="mb-6" strokeColor="#c8a468" strokeWidth={3} roughness={2}>
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-4 px-6 text-center">
        <h1 class="text-4xl md:text-5xl font-black tracking-tight text-[#fff0f6] text-shadow-[3px_3px_0_#c8a468,6px_6px_0_#2d2d2d]">
          WEBRING
        </h1>
      </div>
    </RoughBox>
  </div>

  <RoughBox className="mb-8" strokeColor="#4a7c9b" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8d4e8] night:bg-[#1c2c3a]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h2 class="text-xl font-bold text-[#b8d4e8]">:: Domains Currently Joined ::</h2>
      </div>
      <div class="p-5">
        <ol class="space-y-2 list-decimal list-inside text-[#5d4e37] night:text-[#c8dcea]">
          {#each data.domains as domain}
            <li class="font-bold">
              <a href={`https://${domain}`} target="_blank" rel="noopener" class="text-[#2c5878] night:text-[#b8d4e8] hover:underline">{domain}</a>
            </li>
          {/each}
        </ol>
      </div>
    </div>
  </RoughBox>

  <RoughBox strokeColor="#2d8a2d" strokeWidth={2.5} roughness={1.8}>
    <div class="bg-[#b8e6b8] night:bg-[#1e3324]">
      <div class="bg-[#2d2d2d] night:bg-[#15121e] py-2 px-4">
        <h3 class="text-xl font-bold text-[#b8e6b8]">:: Interactive Ring ::</h3>
      </div>
      <div class="p-4">
        <RoughBox strokeColor="#2d8a2d" roughness={1.2}>
          <div class="relative overflow-hidden bg-white night:bg-[#162119]">
            <svg bind:this={svg} viewBox="0 0 {W} {H}" class="ring block h-auto w-full select-none">
              <g bind:this={world}>
                <g bind:this={edge_layer}></g>
                <g bind:this={node_layer}></g>
              </g>
            </svg>

            <div class="absolute right-2 top-2 flex gap-1 font-mono text-sm">
              <button onclick={() => zoom_by(1.4)} aria-label="zoom in" class="zoom-btn">+</button>
              <button onclick={() => zoom_by(1 / 1.4)} aria-label="zoom out" class="zoom-btn">−</button>
              <button onclick={reset} class="zoom-btn px-2 text-xs">reset</button>
            </div>
          </div>
        </RoughBox>
        <p class="text-sm text-[#2d6a2d] night:text-[#a8d8a8] mt-3 text-center italic">
          drag sites around, click one to visit · scroll to zoom
        </p>
      </div>
    </div>
  </RoughBox>
</main>

<style>
  .ring {
    cursor: grab;
    touch-action: none;
  }
  .ring:active {
    cursor: grabbing;
  }
  .zoom-btn {
    min-width: 1.75rem;
    height: 1.75rem;
    background: #fff;
    color: #2d2d2d;
    border: 2px solid #2d2d2d;
    border-radius: 6px 3px 7px 4px / 4px 7px 3px 6px;
    line-height: 1;
  }
  .zoom-btn:hover {
    background: #e8f6e8;
  }
  .ring :global(.ring-line) {
    fill: none;
    stroke-width: 1.8;
    stroke-linecap: round;
  }
  .ring :global(.ring-node) {
    cursor: pointer;
    touch-action: none;
  }
  .ring :global(.ring-dot) {
    transition: transform 0.15s;
    transform-box: fill-box;
    transform-origin: center;
  }
  .ring :global(.ring-node:hover .ring-dot) {
    transform: scale(1.15);
  }
  .ring :global(.ring-label) {
    font-size: 14px;
    font-weight: 700;
    pointer-events: none;
  }
  .ring :global(.ring-here) {
    font-size: 11px;
    font-weight: 400;
    font-style: italic;
  }
  .ring:global(.grabbing),
  .ring:global(.grabbing) :global(.ring-node) {
    cursor: grabbing;
  }
</style>
