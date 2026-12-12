<script>
  import { onMount } from "svelte";
  import rough from "roughjs";
  import { draw_raccoon } from "$lib/raccoon_art.js";
  import { make_world } from "$lib/trash_physics.js";

  const ink = "#2d2d2d";
  const PILE = 30;
  const CAN = [[60, 90], [140, 90], [132, 165], [68, 165]];
  const LID = [[147, 158], [193, 158], [193, 166], [147, 166]];

  let svg;
  let can;
  let critter;
  let eyes;
  let papers;
  let dip = $state(false);

  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const world = make_world({ width: 200, ground: 166, top: 20, solids: [CAN, LID] });
  const drawn = new Map();
  let tossed = 0;
  let frame = 0;
  let last = 0;

  function draw() {
    const rc = rough.svg(svg);
    const line = { stroke: ink, strokeWidth: 1.5, roughness: 1.2 };

    can.appendChild(rc.line(0, 166, 200, 166, { ...line, strokeWidth: 1.2 }));
    can.appendChild(rc.polygon(CAN, { ...line, fill: "#b8c4cc", fillStyle: "hachure", hachureGap: 5, fillWeight: 1 }));
    for (const x of [80, 100, 120]) can.appendChild(rc.line(x, 98, x - (x - 100) * 0.1, 158, line));
    can.appendChild(rc.ellipse(100, 90, 84, 8, { ...line, fill: "#4a4458", fillStyle: "solid" }));
    can.appendChild(rc.ellipse(170, 162, 46, 10, { ...line, fill: "#b8c4cc", fillStyle: "solid" }));
    can.appendChild(rc.line(162, 155, 178, 155, line));

    draw_raccoon(rc, (shape) => critter.insertBefore(shape, eyes), (shape) => eyes.appendChild(shape));
  }

  function paper(rc, r) {
    const sheet = { stroke: ink, strokeWidth: 1, roughness: 1.4, fill: "#fffdf6", fillStyle: "solid" };
    if (Math.random() < 0.5) return [rc.circle(0, 0, r * 2, { ...sheet, roughness: 2.2 })];
    return [
      rc.rectangle(-r * 0.85, -r, r * 1.7, r * 2, sheet),
      rc.line(-r * 0.5, -r * 0.3, r * 0.5, -r * 0.3, { stroke: "#9aa", strokeWidth: 0.8, roughness: 0.5 }),
      rc.line(-r * 0.5, r * 0.2, r * 0.35, r * 0.2, { stroke: "#9aa", strokeWidth: 0.8, roughness: 0.5 }),
    ];
  }

  function launch() {
    const side = Math.random() < 0.5 ? -1 : 1;
    const bit = world.add(
      100 + side * (10 + Math.random() * 22),
      84,
      side * (50 + Math.random() * 80),
      -(170 + Math.random() * 80),
      5 + Math.random() * 2
    );
    const g = document.createElementNS("http://www.w3.org/2000/svg", "g");
    paper(rough.svg(svg), bit.r).forEach((shape) => g.appendChild(shape));
    papers.appendChild(g);
    drawn.set(bit, g);
  }

  function place() {
    for (const [bit, g] of drawn) {
      g.setAttribute("transform", `translate(${bit.x.toFixed(2)} ${bit.y.toFixed(2)}) rotate(${bit.a.toFixed(1)})`);
    }
  }

  function toss() {
    if (document.hidden || tossed >= PILE) return;
    tossed++;
    launch();
    wake();
    dip = true;
    setTimeout(() => (dip = false), 160);
  }

  function tick(now) {
    world.step(Math.max(0, now - last) / 1000);
    last = now;
    place();
    frame = tossed < PILE || !world.settled() ? requestAnimationFrame(tick) : 0;
  }

  function wake() {
    if (frame) return;
    last = performance.now();
    frame = requestAnimationFrame(tick);
  }

  let seen = null;
  function poke(e) {
    const p = svg.getScreenCTM()?.inverse();
    if (!p) return;
    const at = new DOMPoint(e.clientX, e.clientY).matrixTransform(p);
    const now = performance.now();
    if (seen) {
      const dt = Math.max(0.008, (now - seen.t) / 1000);
      world.pointer.vx = (at.x - seen.x) / dt;
      world.pointer.vy = (at.y - seen.y) / dt;
    }
    seen = { x: at.x, y: at.y, t: now };
    world.pointer.x = at.x;
    world.pointer.y = at.y;
    wake();
  }

  function leave() {
    seen = null;
    world.pointer.x = world.pointer.y = -999;
  }

  onMount(() => {
    draw();
    if (still) {
      for (let i = 0; i < 14; i++) {
        launch();
        for (let k = 0; k < 60; k++) world.step(1 / 60);
      }
      for (let k = 0; k < 120; k++) world.step(1 / 60);
      place();
      return;
    }
    const blink = setInterval(() => {
      eyes.style.opacity = "0";
      setTimeout(() => (eyes.style.opacity = "1"), 140);
    }, 3700);
    const tosser = setInterval(toss, 1100);
    return () => {
      clearInterval(blink);
      clearInterval(tosser);
      cancelAnimationFrame(frame);
    };
  });
</script>

<svg
  bind:this={svg}
  viewBox="0 0 200 170"
  class="block mx-auto w-full max-w-[240px] touch-pan-y"
  aria-hidden="true"
  onpointermove={still ? null : poke}
  onpointerleave={leave}
>
  <g bind:this={can}></g>
  <g bind:this={papers}></g>
  <g transform="translate(55 27) scale(1.4)">
    <g bind:this={critter} class="critter" style:transform={dip ? "translateY(5px)" : "translateY(0)"}>
      <g bind:this={eyes}></g>
    </g>
  </g>
</svg>

<style>
  .critter {
    transition: transform 150ms ease-out;
  }
</style>

