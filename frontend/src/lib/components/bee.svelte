<script>
  import { onMount, tick } from "svelte";
  import rough from "roughjs";

  let { size = 32, speed = 70, color = "#ffd23f", outfit = null, firefly = false, id = "" } = $props();

  let svg = $state();
  let wings = $state();
  let enabled = $state(false);
  let x = $state(-100);
  let y = $state(-100);
  let facing = $state(1);
  let tilt = $state(0);

  function draw() {
    const rc = rough.svg(svg);
    const ink = "#3a2f12";

    if (firefly) return draw_firefly(rc);

    for (const [cx, cy] of [[17, 9], [24, 8]]) {
      wings.appendChild(rc.ellipse(cx, cy, 12, 9, {
        fill: "rgba(255,255,255,0.75)", fillStyle: "solid",
        stroke: "#8fb3cc", strokeWidth: 1.2, roughness: 1.2,
      }));
    }

    svg.appendChild(rc.line(9, 18, 4, 18, { stroke: ink, strokeWidth: 1.5, roughness: 0.8 }));
    svg.appendChild(rc.ellipse(20, 18, 24, 16, {
      fill: color, fillStyle: "solid", stroke: ink, strokeWidth: 1.5, roughness: 1.3,
    }));
    for (const sx of [16, 22]) {
      svg.appendChild(rc.line(sx, 11.5, sx, 24.5, { stroke: "#2d2d2d", strokeWidth: 2.6, roughness: 0.9 }));
    }
    svg.appendChild(rc.circle(32, 17, 10, {
      fill: "#2d2d2d", fillStyle: "solid", stroke: ink, strokeWidth: 1.2, roughness: 1,
    }));
    svg.appendChild(rc.circle(34, 15.5, 2.5, { fill: "#ffffff", fillStyle: "solid", stroke: "none" }));
    svg.appendChild(rc.line(33, 12.5, 36, 7, { stroke: ink, strokeWidth: 1.2, roughness: 1 }));

    draw_outfit(rc);
    svg.appendChild(wings);
  }

  const SCARF = (c) => ["p", "M26 13.4 Q28.2 18 26.6 22.6 L28.7 22.6 Q30.3 18 28.1 13.4 Z M27.1 21 L25.2 27 L27.6 26.4 L28.4 21 Z", c];
  const HEART = (x, y) =>
    `M${x} ${y + 2.6} C${x - 1.6} ${y + 1.6} ${x - 1.8} ${y + 0.3} ${x - 0.9} ${y - 0.2} ` +
    `C${x - 0.4} ${y - 0.4} ${x} ${y} ${x} ${y + 0.4} C${x} ${y} ${x + 0.4} ${y - 0.4} ${x + 0.9} ${y - 0.2} ` +
    `C${x + 1.8} ${y + 0.3} ${x + 1.6} ${y + 1.6} ${x} ${y + 2.6} Z`;

  const HATS = {
    snow: {
      beanie: (c) => [
        ["p", "M27 14 Q27 8.4 32 8.4 Q37 8.4 37 14 Z", c],
        ["p", "M26.5 12.8 H37.5 V15 H26.5 Z", "#ffffff"],
        ["c", 32, 7.6, 3.4, "#ffffff"],
        SCARF("#d6336c"),
      ],
      earmuffs: () => [
        ["p", "M28 14.5 Q31.5 6.8 36.6 13.4", "none", "#2d2d2d", 0.9],
        ["c", 28, 14.6, 4.2, "#ffb3c6"],
        ["c", 36.6, 13.4, 3.6, "#ffb3c6"],
        SCARF("#4a7c9b"),
      ],
      santa: () => [
        ["p", "M27 13.6 Q28 7 34 6.5 Q39 6.8 40 10.5 Q36.5 9 35.5 12.8 Z", "#d62828"],
        ["p", "M26.6 12.6 Q32 11 37.6 12.9 L37.4 14.6 Q32 13 26.8 14.4 Z", "#ffffff"],
        ["c", 40, 10.8, 3, "#ffffff"],
      ],
    },
    flowers: {
      daisy: () => {
        const parts = [["p", "M29.5 12.4 Q27.5 13.5 26.8 12.4 Q28 11.4 29.5 12.4 Z", "#c9f2c7", "#4c9654"]];
        for (let i = 0; i < 6; i++) {
          const a = (i / 6) * Math.PI * 2;
          parts.push(["c", 29 + Math.cos(a) * 2.1, 10.6 + Math.sin(a) * 2.1, 2.6, "#ffffff", "#7b5fbf"]);
        }
        parts.push(["c", 29, 10.6, 2.4, "#ffe36e", "#9c7c00"]);
        return parts;
      },
      crown: () => [
        ["p", "M27.4 13.4 Q32 10.8 36.6 13.2", "none", "#4c9654", 1],
        ["c", 28.2, 12.4, 2.6, "#f8b6d2", "#d85d95"],
        ["c", 30.6, 11.3, 2.6, "#ffe6a8", "#cfa63b"],
        ["c", 33.2, 11.2, 2.6, "#d7c2ff", "#7b5fbf"],
        ["c", 35.7, 12.2, 2.6, "#ffffff", "#7b5fbf"],
      ],
      sunhat: () => [
        ["p", "M28.6 12.6 Q29 8.6 32 8.4 Q35 8.6 35.4 12.4 Z", "#f2d48b", "#a0802a"],
        ["p", "M28.7 11.4 Q32 10.6 35.3 11.3 L35.4 12.4 Q32 11.7 28.6 12.6 Z", "#d85d95"],
        ["p", "M24.6 13.6 Q32 10.4 39.4 13.2 Q32 15.4 24.6 13.6 Z", "#f2d48b", "#a0802a"],
      ],
    },
    rain: {
      umbrella: () => [
        ["p", "M20 1.5 Q30 -6 38 2.5 Q34 0.5 31 2.5 Q28 0 25 2.5 Q22.5 0.5 20 1.5 Z", "#4a7c9b", "#2d2d2d", 0.8],
        ["p", "M29 1 L29.5 9 Q29.6 10.5 28.3 10.3", "none", "#2d2d2d", 0.9],
      ],
      rainhat: () => [
        ["p", "M28 13.4 Q28 8.6 32 8.4 Q36 8.6 36.2 13 Z", "#ffd23f", "#8b6914"],
        ["p", "M25.6 13.8 Q32 11.8 37.6 12.8 Q40.6 13.4 41.2 15.4 Q37 13.8 32 14 Q28 14 25.6 13.8 Z", "#ffd23f", "#8b6914"],
      ],
      boat: () => [
        ["p", "M26.4 13.6 L37.6 13.6 L35.4 10.4 L32 6.2 L28.6 10.4 Z", "#ffffff", "#5b8fc4"],
        ["p", "M28.6 10.4 L35.4 10.4 M32 6.2 L32 10.4", "none", "#5b8fc4", 0.5],
      ],
    },
    leaves: {
      acorn: () => [
        ["p", "M27.6 13.6 Q27.4 9.5 32 9.2 Q36.6 9.5 36.4 13.6 Q32 12.2 27.6 13.6 Z", "#a0672e"],
        ["p", "M29 11.6 L35 11.6 M28.4 12.8 L35.6 12.6", "none", "#6b4218", 0.5],
        ["p", "M31.6 9.4 L31.9 7.2 L32.7 9.4 Z", "#6b4218"],
        SCARF("#e9a03a"),
      ],
      pumpkin: () => [
        ["p", "M27.4 13.6 Q27 8.6 32 8.4 Q37 8.6 36.6 13.6 Q32 12.4 27.4 13.6 Z", "#f08a24", "#a8551f"],
        ["p", "M30 9 Q29.2 11 29.7 13 M34 9 Q34.8 11 34.3 13", "none", "#a8551f", 0.5],
        ["p", "M31.6 8.6 Q31.2 6.6 32.8 6 L33.1 6.8 Q32.3 7.3 32.6 8.6 Z", "#4c9654"],
      ],
      witch: () => [
        ["p", "M28.6 12.6 L32.6 3 Q34 4.2 37 4.8 Q34.4 5.6 35.4 12.4 Z", "#3a3550", "#15121f"],
        ["p", "M28.8 11.4 L35.3 11.2 L35.4 12.4 L28.6 12.6 Z", "#f08a24"],
        ["p", "M25.4 13.4 Q32 11.4 38.6 13.2 Q32 14.8 25.4 13.4 Z", "#3a3550", "#15121f"],
      ],
      mushroom: () => [
        ["p", "M26 13.8 Q26.4 7.6 32 7.4 Q37.6 7.6 38 13.8 Q32 12.4 26 13.8 Z", "#e63946", "#9c3b22"],
        ["c", 29.8, 10.4, 1.8, "#ffffff", "#ffffff"],
        ["c", 33.4, 9.4, 1.6, "#ffffff", "#ffffff"],
        ["c", 35.8, 11.8, 1.4, "#ffffff", "#ffffff"],
      ],
    },
    hearts: {
      boppers: () => [
        ["p", "M27.6 13.6 Q32 10.4 36.4 13.6", "none", "#2d2d2d", 0.9],
        ["p", "M30 12 L29.2 7.2 M34 12 L35.2 7", "none", "#2d2d2d", 0.7],
        ["p", HEART(29.1, 4.4), "#ff4d6d", "#a4133c", 0.5],
        ["p", HEART(35.3, 4.2), "#ff4d6d", "#a4133c", 0.5],
      ],
      bow: () => [
        ["p", "M32 10.6 Q28.4 6.8 27.8 10 Q28.2 12.8 32 10.6 Z", "#ff8fab", "#c9184a"],
        ["p", "M32 10.6 Q35.6 6.8 36.2 10 Q35.8 12.8 32 10.6 Z", "#ff8fab", "#c9184a"],
        ["c", 32, 10.6, 2, "#ff4d6d", "#c9184a"],
      ],
      heartcrown: () => [
        ["p", "M27.6 13 L28 8.8 L30 10.8 L32 8 L34 10.8 L36 8.8 L36.4 13 Q32 11.8 27.6 13 Z", "#ffd23f", "#a0802a"],
        ["p", HEART(32, 9.6), "#ff4d6d", "#a4133c", 0.4],
      ],
    },
  };

  const RARE = {
    tophat: () => [
      ["p", "M29 12.4 L29.4 5.6 L35 5.6 L35.2 12.2 Z", "#2d2d2d"],
      ["p", "M29.1 10.8 L35.1 10.8 L35.1 12 L29.1 12.2 Z", "#d6336c"],
      ["p", "M26.6 12.8 Q32 11.6 37.4 12.8 L37.2 13.8 Q32 12.8 26.8 13.8 Z", "#2d2d2d"],
      ["c", 34, 15.5, 3.4, "none", "#ffd23f"],
      ["p", "M35.6 16.6 Q36.2 20 34.2 22.4", "none", "#ffd23f", 0.4],
    ],
    party: () => [
      ["p", "M28.5 13 L32.5 4.6 L36 12.6 Z", "#8fd3ff", "#2d2d2d"],
      ["p", "M29.6 10.6 L35 10.4 M30.8 8 L34 7.9", "none", "#ff9ec7", 0.9],
      ["c", 32.5, 4.4, 2.4, "#ffd23f"],
    ],
    crown: () => [
      ["p", "M27.6 13 L28 8.6 L30.2 10.6 L32 7.6 L33.8 10.6 L36 8.6 L36.4 13 Q32 11.8 27.6 13 Z", "#ffd23f", "#a0802a"],
      ["c", 32, 7.6, 1.4, "#ff4d6d", "#a4133c"],
      ["c", 28, 8.6, 1.2, "#8fd3ff", "#4a7c9b"],
      ["c", 36, 8.6, 1.2, "#8fd3ff", "#4a7c9b"],
    ],
    cowboy: () => [
      ["p", "M28.4 12.6 Q28 8.4 30.4 8.2 Q32 9.4 33.6 8.2 Q36 8.4 35.6 12.4 Z", "#b07a43", "#6b4218"],
      ["p", "M28.4 11.4 L35.7 11.2 L35.6 12.4 L28.4 12.6 Z", "#6b4218"],
      ["p", "M24.4 11.8 Q26 14 32 13.4 Q38 14 39.6 11.4 Q38 12.8 32 12.2 Q26 12.8 24.4 11.8 Z", "#b07a43", "#6b4218"],
    ],
    chef: () => [
      ["p", "M28.6 11.6 Q26.4 9 29 7.4 Q29.8 5 32 6.2 Q34.4 5 35.2 7.4 Q37.8 8.6 35.4 11.4 Z", "#ffffff"],
      ["p", "M28.6 11.4 L35.4 11.2 L35.6 13.4 Q32 12.6 28.4 13.6 Z", "#ffffff"],
    ],
    propeller: () => [
      ["p", "M27.4 13.6 Q27.4 8.8 32 8.6 Q36.6 8.8 36.6 13.6 Z", "#ffd23f"],
      ["p", "M27.4 13.6 Q27.4 8.8 32 8.6 L32 13.6 Z", "#e63946"],
      ["p", "M32 8.6 L32 6.6", "none", "#2d2d2d", 0.8],
      ["p", "M28.4 6.4 Q32 5.2 35.6 6.4 Q32 7.6 28.4 6.4 Z", "#8fd3ff", "#2d2d2d", 0.5, "spin"],
    ],
  };

  const NIGHT = {
    nightcap: () => [
      ["p", "M27.8 14.6 Q28.6 9.4 32.8 8.8 Q36.4 8.5 38.6 11.4 Q35.4 10.9 34.6 13.6 Q31.2 13 27.8 14.6 Z", "#6b4e8d", "#15121f", 0.7],
      ["p", "M27.6 14.2 Q31.2 12.4 34.9 13.4", "none", "#ffffff", 1.4],
      ["c", 38.8, 11.6, 2.6, "#ffffff", "#15121f"],
    ],
    wizard: () => [
      ["p", "M28.4 13.2 L31.4 3.6 L34 13 Z", "#2b3a67", "#15121f"],
      ["c", 30.8, 9.4, 1.2, "#ffe36e", "#ffe36e"],
      ["c", 32.1, 7, 1, "#ffe36e", "#ffe36e"],
      ["c", 32, 11.2, 0.9, "#ffe36e", "#ffe36e"],
      ["p", "M26.6 13.6 Q31 12 35.6 13.6 Q31 14.8 26.6 13.6 Z", "#2b3a67", "#15121f"],
    ],
    sleepmask: () => [
      ["p", "M27.8 15.6 Q31 13.8 34.4 15.2", "none", "#c9a0f0", 0.9],
      ["p", "M30 14.4 Q32.4 13.4 34.6 14.6 Q34.4 16.8 32.2 16.6 Q30.2 16.8 30 14.4 Z", "#c9a0f0", "#15121f", 0.5],
      ["p", "M35.6 10.4 L37 10.4 L35.6 12 L37 12 M37.8 7.6 L39.6 7.6 L37.8 9.6 L39.6 9.6", "none", "#c8bedc", 0.5],
    ],
    moon: () => [
      ["p", "M28 14.2 Q31 11.8 34.2 13.8", "none", "#c8bedc", 0.8],
      ["p", "M31 12.4 L31.6 10.2", "none", "#c8bedc", 0.6],
      ["p", "M30.6 6.4 A2.8 2.8 0 1 0 33.6 10.6 A2.2 2.2 0 1 1 30.6 6.4 Z", "#fff3c4", "#c9b37a", 0.5],
    ],
  };

  function hash(s) {
    let h = 0;
    for (const ch of String(s)) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
    return h;
  }

  function pick(table, h) {
    const keys = Object.keys(table);
    return table[keys[Math.floor(h / 8) % keys.length]];
  }

  function draw_parts(rc, parts) {
    for (const p of parts) {
      let el;
      if (p[0] === "c") {
        const [, x, y, d, fill, stroke = "#2d2d2d"] = p;
        el = rc.circle(x, y, d, {
          fill: fill === "none" ? undefined : fill, fillStyle: "solid",
          stroke, strokeWidth: 0.5, roughness: 0.4,
        });
      } else {
        const [, d, fill, stroke = "#2d2d2d", strokeWidth = 0.6] = p;
        el = rc.path(d, {
          fill: fill === "none" ? undefined : fill, fillStyle: "solid",
          stroke, strokeWidth, roughness: 0.5,
        });
      }
      if (p[p.length - 1] === "spin") el.classList.add("spin");
      svg.appendChild(el);
    }
  }

  function draw_outfit(rc) {
    const h = hash(`${id}:hat`);
    if (h % 8 === 0) return draw_parts(rc, pick(RARE, h)());
    const set = HATS[outfit];
    if (set) draw_parts(rc, pick(set, h)(color));
  }

  function draw_firefly(rc) {
    for (const d of ["M22 13 Q16 4 10 9 Q15 13 22 13 Z", "M25 13 Q24 4 18 6 Q20 12 25 13 Z"]) {
      wings.appendChild(rc.path(d, {
        fill: "rgba(220,215,255,0.35)", fillStyle: "solid", stroke: "#c8bedc", strokeWidth: 0.8, roughness: 0.6,
      }));
    }
    svg.appendChild(rc.ellipse(13, 19, 16, 11, {
      fill: color, fillStyle: "solid", stroke: "#fff6c8", strokeWidth: 1.2, roughness: 1,
    }));
    svg.appendChild(rc.ellipse(24, 17, 12, 9, {
      fill: "#3a3550", fillStyle: "solid", stroke: "#15121f", strokeWidth: 1, roughness: 0.8,
    }));
    svg.appendChild(rc.circle(31, 16, 6.8, { fill: "#15121f", fillStyle: "solid", stroke: "none" }));
    draw_parts(rc, [["p", "M32 13.5 Q34 8 37 7 M31 13.5 Q31 9 33 6", "none", "#c8bedc", 0.9]]);
    draw_parts(rc, pick(NIGHT, hash(`${id}:night`))());
    svg.appendChild(wings);
  }

  onMount(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    enabled = true;
    tick().then(draw);

    x = 60 + Math.random() * (innerWidth - 120);
    y = 60 + Math.random() * (innerHeight - 120);
    let angle = Math.random() * Math.PI * 2;
    let turn = 0;
    let last = performance.now();
    let raf;

    function frame(now) {
      const dt = Math.min((now - last) / 1000, 0.05);
      last = now;

      turn += (Math.random() - 0.5) * 8 * dt;
      turn = Math.max(-2.5, Math.min(2.5, turn));
      angle += turn * dt;

      const margin = 50, w = innerWidth, h = innerHeight;
      if (x < margin || x > w - margin || y < margin || y > h - margin) {
        const home = Math.atan2(h / 2 - y, w / 2 - x);
        angle += Math.atan2(Math.sin(home - angle), Math.cos(home - angle)) * 3 * dt;
      }

      const vx = Math.cos(angle) * speed;
      const vy = Math.sin(angle) * speed;
      x = Math.max(0, Math.min(w, x + vx * dt));
      y = Math.max(0, Math.min(h, y + vy * dt));

      if (Math.abs(vx) > 8) facing = vx > 0 ? 1 : -1;
      tilt = facing * (vy / speed) * 25;

      raf = requestAnimationFrame(frame);
    }

    raf = requestAnimationFrame(frame);
    return () => cancelAnimationFrame(raf);
  });
</script>

{#if enabled}
  <div
    class="bee"
    style={`transform: translate(${x}px, ${y}px) translate(-50%, -50%) rotate(${tilt}deg) scaleX(${facing}); width:${size}px; z-index:0;`}
  >
    <div class="bob">
      {#if firefly}
        <span class="glow" style={`background: radial-gradient(circle, ${color}ee, ${color}66 35%, ${color}00 70%);`}></span>
      {/if}
      <svg bind:this={svg} viewBox="0 0 40 30" width={size} height={size * 0.75} overflow="visible">
        <g bind:this={wings} class="wings"></g>
      </svg>
    </div>
  </div>
{/if}

<style>
  .bee {
    position: fixed;
    top: 0;
    left: 0;
    pointer-events: none;
    will-change: transform;
  }

  .bob {
    position: relative;
    animation: bob 0.9s ease-in-out infinite alternate;
  }

  .glow {
    position: absolute;
    left: 32.5%;
    top: 63%;
    width: 80%;
    aspect-ratio: 1;
    transform: translate(-50%, -50%);
    border-radius: 50%;
    animation: glow 2.8s ease-in-out infinite;
  }

  @keyframes glow {
    0%, 100% { opacity: 0.25; }
    45%, 60% { opacity: 1; }
  }

  .wings {
    transform-box: view-box;
    transform-origin: 21px 13px;
    animation: flap 0.07s linear infinite alternate;
  }

  @keyframes bob {
    from { transform: translateY(-2px); }
    to   { transform: translateY(2px); }
  }

  @keyframes flap {
    from { transform: scaleY(1); }
    to   { transform: scaleY(0.35); }
  }

  :global(.spin) {
    transform-box: fill-box;
    transform-origin: center;
    animation: bee-spin 0.35s linear infinite;
  }

  @keyframes -global-bee-spin {
    0%, 100% { transform: scaleX(1); }
    50%      { transform: scaleX(0.1); }
  }

  @media (prefers-reduced-motion: reduce) {
    :global(.spin) { animation: none; }
  }
</style>
