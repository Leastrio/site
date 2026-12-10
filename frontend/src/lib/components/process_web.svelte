<script>
  import { onMount } from "svelte";
  import { forceSimulation, forceLink, forceManyBody, forceCollide, forceX, forceY, select, zoom, zoomIdentity, drag } from "d3";
  import rough from "roughjs";
  import { presence } from "$lib/presence.svelte.js";
  import { bee_color } from "$lib/bee_color.js";
  import { get_socket } from "$lib/socket.js";

  const NS = "http://www.w3.org/2000/svg";
  const W = 680;
  const H = 460;
  const ROW = 140;
  const KIND = {
    sup: { fill: "#e8dcc8", stroke: "#6b5b4b", r: 11 },
    worker: { fill: "#b8e6b8", stroke: "#2d8a2d", r: 9 },
    phx: { fill: "#d4b8e8", stroke: "#6b4e8d", r: 9 },
    db: { fill: "#a8d4f0", stroke: "#2a6a9a", r: 9 },
    conn: { fill: "#f4e2b0", stroke: "#b8862a", r: 6 },
    visitor: { fill: "#ffd23f", stroke: "#2d2d2d", r: 9 },
    viewer: { fill: "#ffd23f", stroke: "#2d2d2d", r: 6 },
    socket: { fill: "#ffd23f", stroke: "#2d2d2d", r: 7 },
  };

  let svg, world, edge_layer, pulse_layer, node_layer;
  let stats = $state({ processes: 0, visitors: 0, hidden: 0 });
  let picked = $state(null);

  const nodes = new Map();
  const edges = new Map();
  const pulses = [];
  let picked_id = null;
  let sim, zoomer, raf;
  let destroyed = false;
  let touched = false;
  let refit_timer;
  let first = true;
  const calm = typeof matchMedia !== "undefined" && matchMedia("(prefers-reduced-motion: reduce)").matches;

  const hash = (s) => {
    let h = 2166136261;
    for (const c of s) h = Math.imul(h ^ c.charCodeAt(0), 16777619);
    return h >>> 0;
  };
  const kind_of = (d) => KIND[d.kind] ?? KIND.worker;
  const radius = (d) => kind_of(d).r + Math.min(6, Math.max(0, Math.log2(d.memory / 30000)));
  const is_me = (d) => !!d.who && d.who === presence.me;
  const fill_of = (d) => (d.who ? bee_color(d.who) : kind_of(d).fill);
  const kb = (bytes) => `${(bytes / 1024).toFixed(1)} KB`;
  const short = (label) => label.split(".").pop();

  function label_of(d) {
    if (is_me(d)) return "you";
    if (d.count > 1) return `${short(d.label)} ×${d.count}`;
    if (d.label === "Leastrio.Supervisor") return "leastrio";
    if (d.named) return d.label.replace(/^Leastrio(Web)?\./, "");
    return "";
  }

  function minor_label(d) {
    if (d.kind === "visitor") return "visitor";
    if (d.kind === "viewer") return "watching";
    if (d.kind === "socket") return "websocket";
    return short(d.label);
  }

  function add_node(d, near) {
    const r = radius(d);
    const outer = document.createElementNS(NS, "g");
    const inner = document.createElementNS(NS, "g");
    outer.setAttribute("class", "pw-node");
    inner.setAttribute("class", "pw-enter");
    outer.appendChild(inner);

    const rc = rough.svg(svg);
    if (is_me(d)) {
      inner.appendChild(rc.circle(0, 0, r * 2 + 12, { seed: hash(d.id) + 1, stroke: "#d6336c", strokeWidth: 1.5, roughness: 1.8 }));
    }
    inner.appendChild(
      rc.circle(0, 0, r * 2, { seed: hash(d.id), fill: fill_of(d), fillStyle: "solid", stroke: kind_of(d).stroke, strokeWidth: 1.6, roughness: 1.3 }),
    );

    const text = label_of(d);
    const t = document.createElementNS(NS, "text");
    t.setAttribute("y", r + 13);
    t.setAttribute("text-anchor", "middle");
    t.setAttribute("class", `pw-label ${text ? "" : "pw-minor"} fill-[#2d2d2d] night:fill-[#f3e9dc]`);
    t.textContent = text || minor_label(d);
    inner.appendChild(t);
    const title = document.createElementNS(NS, "title");
    title.textContent = is_me(d) ? "you" : d.label;
    outer.appendChild(title);
    node_layer.appendChild(outer);

    const n = {
      id: d.id, d, r, el: outer, me: is_me(d),
      x: (near?.x ?? W / 2) + (Math.random() - 0.5) * 40,
      y: (near?.y ?? H / 2) + (Math.random() - 0.5) * 40,
    };

    let grab = null;
    select(outer).call(
      drag()
        .clickDistance(4)
        .on("start", (e) => {
          grab = { x: e.x, y: e.y, moving: false };
        })
        .on("drag", (e) => {
          if (!grab.moving) {
            if (Math.hypot(e.x - grab.x, e.y - grab.y) < 4) return;
            grab.moving = true;
            sim.alphaTarget(0.2).restart();
          }
          n.fx = e.x;
          n.fy = e.y;
        })
        .on("end", () => {
          if (grab?.moving) sim.alphaTarget(0);
          n.fx = null;
          n.fy = null;
          grab = null;
        }),
    );
    outer.addEventListener("click", () => pick(d.id));

    nodes.set(d.id, n);
    return n;
  }

  function edge_between(a, b) {
    for (const e of edges.values()) if ((e.a === a && e.b === b) || (e.a === b && e.b === a)) return e;
    return null;
  }

  function pulse(from, to, color) {
    if (calm || destroyed || !from || !to) return;
    const dot = document.createElementNS(NS, "circle");
    dot.setAttribute("r", 3);
    if (color) dot.setAttribute("fill", color);
    else dot.setAttribute("class", "fill-[#2d2d2d] night:fill-[#f3e9dc]");
    pulse_layer.appendChild(dot);
    pulses.push({ from, to, dot, edge: edge_between(from.id, to.id), start: performance.now() });
  }

  const control = (a, b, bend) => [(a.x + b.x) / 2 - (b.y - a.y) * bend, (a.y + b.y) / 2 + (b.x - a.x) * bend];
  function point(a, b, bend, t) {
    const [cx, cy] = control(a, b, bend);
    const u = 1 - t;
    return [u * u * a.x + 2 * u * t * cx + t * t * b.x, u * u * a.y + 2 * u * t * cy + t * t * b.y];
  }

  function fit(animate = true) {
    if (!nodes.size || !zoomer) return;
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    for (const n of nodes.values()) {
      x0 = Math.min(x0, n.x - n.r);
      y0 = Math.min(y0, n.y - n.r);
      x1 = Math.max(x1, n.x + n.r);
      y1 = Math.max(y1, n.y + n.r + 16);
    }
    const pad = 30;
    const k = Math.min(1.6, (W - pad * 2) / Math.max(1, x1 - x0), (H - pad * 2) / Math.max(1, y1 - y0));
    const t = zoomIdentity.translate(W / 2, H / 2).scale(k).translate(-(x0 + x1) / 2, -(y0 + y1) / 2);
    if (animate) select(svg).transition().duration(700).call(zoomer.transform, t);
    else select(svg).call(zoomer.transform, t);
  }

  function zoom_by(factor) {
    touched = true;
    select(svg).transition().duration(250).call(zoomer.scaleBy, factor);
  }

  function refit() {
    touched = false;
    fit();
  }

  function update(snap) {
    const incoming = new Map(snap.nodes.map((d) => [d.id, d]));
    let changed = false;

    for (const [id, n] of nodes) {
      if (incoming.has(id)) continue;
      changed = true;
      nodes.delete(id);
      for (const e of edges.values()) {
        const other = e.a === id ? e.b : e.b === id ? e.a : null;
        if (other && nodes.has(other)) pulse(n, nodes.get(other), "#d6336c");
      }
      n.el.classList.add("pw-exit");
      setTimeout(() => n.el.remove(), 700);
      if (picked_id === id) {
        picked_id = null;
        picked = null;
      }
    }

    for (const d of snap.nodes) {
      const n = nodes.get(d.id);
      if (!n) continue;
      n.d = d;
      if (is_me(d) !== n.me) {
        n.el.remove();
        nodes.delete(d.id);
        add_node(d, n);
      }
    }

    for (const d of snap.nodes) {
      if (nodes.has(d.id)) continue;
      changed = true;
      const e = snap.edges.find((e) => (e.a === d.id && nodes.has(e.b)) || (e.b === d.id && nodes.has(e.a)));
      add_node(d, e ? nodes.get(e.a === d.id ? e.b : e.a) : null);
    }

    const keys = new Set();
    for (const e of snap.edges) {
      const key = `${e.a}|${e.b}|${e.type}`;
      keys.add(key);
      if (edges.has(key)) continue;
      const el = document.createElementNS(NS, "path");
      el.setAttribute(
        "class",
        e.type === "link" ? "pw-link stroke-[#6b5b4b] night:stroke-[#c8b8a8]" : "pw-monitor stroke-[#9C5A78] night:stroke-[#e0a3ba]",
      );
      edge_layer.appendChild(el);
      edges.set(key, { key, a: e.a, b: e.b, type: e.type, bend: ((hash(key) % 100) / 100 - 0.5) * 0.35, el });
    }
    for (const [key, e] of edges) {
      if (keys.has(key)) continue;
      e.el.remove();
      edges.delete(key);
    }

    const depth = new Map();
    const root = [...nodes.values()].find((n) => n.d.label === "Leastrio.Supervisor");
    if (root) {
      depth.set(root.id, 0);
      const queue = [root.id];
      while (queue.length) {
        const id = queue.shift();
        for (const e of edges.values()) {
          if (e.type !== "link") continue;
          const other = e.a === id ? e.b : e.b === id ? e.a : null;
          if (other && nodes.has(other) && !depth.has(other)) {
            depth.set(other, depth.get(id) + 1);
            queue.push(other);
          }
        }
      }
    }
    for (const n of nodes.values()) n.depth = depth.get(n.id) ?? 1;

    sim.nodes([...nodes.values()]);
    sim.force("link").links([...edges.values()].map((e) => ({ source: e.a, target: e.b, type: e.type })));

    if (first) {
      first = false;
      sim.alpha(1).tick(300);
      draw();
      fit(false);
      sim.alpha(0.05).restart();
    } else {
      if (changed) sim.alpha(0.5).restart();
      if (changed && !touched) {
        clearTimeout(refit_timer);
        refit_timer = setTimeout(() => !touched && fit(), 1500);
      }
    }

    for (const n of nodes.values()) {
      if (n.d.work < 200) continue;
      const mine = [...edges.values()].filter((e) => e.a === n.id || e.b === n.id);
      if (!mine.length) continue;
      const dots = Math.min(4, Math.floor(Math.log10(n.d.work)) - 1);
      for (let i = 0; i < dots; i++) {
        const e = mine[Math.floor(Math.random() * mine.length)];
        const other = nodes.get(e.a === n.id ? e.b : e.a);
        setTimeout(() => pulse(n, other, n.d.who ? bee_color(n.d.who) : null), Math.random() * 1800);
      }
    }

    stats = {
      processes: snap.nodes.reduce((sum, d) => sum + d.count, 0) + snap.hidden,
      visitors: snap.nodes.filter((d) => d.kind === "visitor").length + snap.hidden,
      hidden: snap.hidden,
    };
    if (picked_id) picked = details(picked_id);
  }

  function details(id) {
    const n = nodes.get(id);
    if (!n) return null;
    let links = 0, monitors = 0;
    for (const e of edges.values()) if (e.a === id || e.b === id) e.type === "link" ? links++ : monitors++;
    return { ...n.d, links, monitors, me: is_me(n.d) };
  }

  function pick(id) {
    picked_id = id;
    picked = details(id);
  }

  function draw() {
    for (const n of nodes.values()) {
      n.el.setAttribute("transform", `translate(${n.x.toFixed(1)},${n.y.toFixed(1)})`);
    }
    for (const e of edges.values()) {
      const a = nodes.get(e.a), b = nodes.get(e.b);
      if (!a || !b) continue;
      const [cx, cy] = control(a, b, e.bend);
      e.el.setAttribute("d", `M${a.x.toFixed(1)} ${a.y.toFixed(1)}Q${cx.toFixed(1)} ${cy.toFixed(1)} ${b.x.toFixed(1)} ${b.y.toFixed(1)}`);
    }
  }

  function frame(now) {
    for (let i = pulses.length - 1; i >= 0; i--) {
      const p = pulses[i];
      const t = Math.min(1, (now - p.start) / 700);
      const forward = !p.edge || p.edge.a === p.from.id;
      const [x, y] = forward ? point(p.from, p.to, p.edge?.bend ?? 0, t) : point(p.to, p.from, p.edge.bend, 1 - t);
      p.dot.setAttribute("cx", x);
      p.dot.setAttribute("cy", y);
      if (t === 1) {
        p.dot.remove();
        pulses.splice(i, 1);
      }
    }
    raf = requestAnimationFrame(frame);
  }

  onMount(() => {
    sim = forceSimulation()
      .force("link", forceLink().id((n) => n.id).distance((l) => (l.type === "link" ? 95 : 160)).strength((l) => (l.type === "link" ? 0.4 : 0.02)))
      .force("charge", forceManyBody().strength(-480).distanceMax(900))
      .force("collide", forceCollide((n) => n.r + 20))
      .force("x", forceX(W / 2).strength(0.01))
      .force("y", forceY((n) => 40 + (n.depth ?? 1) * ROW).strength(0.2))
      .alphaDecay(0.03)
      .velocityDecay(0.55)
      .on("tick", draw);

    zoomer = zoom()
      .scaleExtent([0.15, 4])
      .on("zoom", (e) => {
        world.setAttribute("transform", e.transform);
        svg.classList.toggle("zoomed", e.transform.k >= 1.3);
        if (e.sourceEvent) touched = true;
      });
    select(svg).call(zoomer).on("dblclick.zoom", null);

    raf = requestAnimationFrame(frame);

    const channel = get_socket().channel("internals:web");
    channel.on("snapshot", update);
    channel.join().receive("ok", update);

    return () => {
      destroyed = true;
      channel.leave();
      sim.stop();
      cancelAnimationFrame(raf);
    };
  });
</script>

<div class="web text-[#5a2a40] night:text-[#ffd6e3]">
  <div class="mb-2 flex items-center justify-between gap-2 font-mono text-xs">
    <span>{stats.processes} processes</span>
  </div>

  <div class="relative border-2 border-[#9C5A78] night:border-[#e0a3ba] bg-[#fff5f8] night:bg-[#2a1a24] rounded-[10px_4px_9px_5px/5px_9px_4px_10px] overflow-hidden">
    <svg bind:this={svg} viewBox="0 0 {W} {H}" class="map block h-auto w-full select-none">
      <g bind:this={world}>
        <g bind:this={edge_layer}></g>
        <g bind:this={pulse_layer}></g>
        <g bind:this={node_layer}></g>
      </g>
    </svg>

    <div class="absolute right-2 top-2 flex gap-1 font-mono text-sm">
      <button onclick={() => zoom_by(1.4)} aria-label="zoom in" class="zoom-btn">+</button>
      <button onclick={() => zoom_by(1 / 1.4)} aria-label="zoom out" class="zoom-btn">−</button>
      <button onclick={refit} class="zoom-btn px-2 text-xs">fit</button>
    </div>
  </div>

  <div class="mt-2 flex flex-wrap gap-4 font-mono text-xs opacity-80">
    <span><svg width="26" height="8" class="inline"><line x1="0" y1="4" x2="26" y2="4" class="stroke-[#6b5b4b] night:stroke-[#c8b8a8]" stroke-width="2" /></svg> link</span>
    <span><svg width="26" height="8" class="inline"><line x1="0" y1="4" x2="26" y2="4" class="stroke-[#9C5A78] night:stroke-[#e0a3ba]" stroke-width="1.6" stroke-dasharray="4 3" /></svg> monitor</span>
    <span>dots = work being done</span>
    <span class="ml-auto">drag to move · scroll to zoom</span>
  </div>

  <div class="mt-2 min-h-12 border-t-2 border-dashed border-[#b8a890] night:border-[#6b4e5e] pt-2 font-mono text-xs">
    {#if picked}
      <div>
        <b>{picked.me ? "you" : picked.label}</b>{#if picked.count > 1}&nbsp;×{picked.count}{/if}
        <span class="opacity-60">#PID{picked.id}</span>
      </div>
      <div>
        memory {kb(picked.memory)} · work/s {picked.work.toLocaleString()} · mailbox {picked.queue} · links {picked.links} · monitors {picked.monitors}
      </div>
      {#if picked.kind === "visitor"}
        <div class="opacity-70">{picked.me ? "your connection to the site" : "someone on the site right now"}</div>
      {:else if picked.kind === "viewer"}
        <div class="opacity-70">{picked.me ? "you watching this map" : "someone else watching this map"}</div>
      {:else if picked.kind === "socket"}
        <div class="opacity-70">{picked.me ? "your websocket connection" : "someone's websocket connection"}</div>
      {/if}
    {:else}
      <span class="opacity-60">click a process to look inside it</span>
    {/if}
  </div>
</div>

<style>
  .map { cursor: grab; touch-action: none; }
  .map:active { cursor: grabbing; }
  .zoom-btn {
    min-width: 1.75rem;
    height: 1.75rem;
    background: #fff;
    color: #2d2d2d;
    border: 2px solid #2d2d2d;
    border-radius: 6px 3px 7px 4px / 4px 7px 3px 6px;
    line-height: 1;
  }
  .zoom-btn:hover { background: #ffe4ec; }
  .web :global(.pw-node) { cursor: pointer; }
  .web :global(.pw-label) { font: 10px ui-monospace, monospace; pointer-events: none; }
  .web :global(.pw-link) { fill: none; stroke-width: 1.6; opacity: 0.7; }
  .web :global(.pw-monitor) { fill: none; stroke-width: 1.3; stroke-dasharray: 4 3; opacity: 0.7; }
  .web :global(.pw-enter) {
    animation: pw-pop 0.5s cubic-bezier(0.3, 1.6, 0.5, 1);
    transform-box: fill-box;
    transform-origin: center;
  }
  .web :global(.pw-exit) { transition: opacity 0.6s; opacity: 0; }
  @keyframes -global-pw-pop {
    from { transform: scale(0); }
    to { transform: scale(1); }
  }

  .web :global(.pw-minor) { display: none; opacity: 0.75; }
  .web :global(.zoomed .pw-minor) { display: inline; }
</style>
