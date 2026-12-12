const GRAVITY = 700;
const BOUNCE = 0.25;
const GRIP = 0.9;
const STEPS = 4;

export function make_world({ width, ground, solids, top = -Infinity }) {
  const bits = [];
  const pointer = { x: -999, y: -999, vx: 0, vy: 0, r: 12 };

  function add(x, y, vx, vy, r) {
    const bit = { x, y, vx, vy, r, a: Math.random() * 360, av: (Math.random() - 0.5) * 600 };
    bits.push(bit);
    return bit;
  }

  function hit(b, nx, ny, depth) {
    b.x += nx * depth;
    b.y += ny * depth;
    const vn = b.vx * nx + b.vy * ny;
    if (vn < 0) {
      b.vx -= (1 + BOUNCE) * vn * nx;
      b.vy -= (1 + BOUNCE) * vn * ny;
    }
    const vt = b.vx * -ny + b.vy * nx;
    b.vx -= vt * (1 - GRIP) * -ny;
    b.vy -= vt * (1 - GRIP) * nx;
    if (ny < -0.5) b.av = (vt / b.r) * (180 / Math.PI);
  }

  function polygon(b, pts) {
    let best = null;
    let inside = true;
    for (let i = 0; i < pts.length; i++) {
      const [ax, ay] = pts[i];
      const [bx, by] = pts[(i + 1) % pts.length];
      const ex = bx - ax;
      const ey = by - ay;
      const len = Math.hypot(ex, ey);
      const nx = ey / len;
      const ny = -ex / len;
      const side = (b.x - ax) * nx + (b.y - ay) * ny;
      if (side > 0) inside = false;
      const t = Math.max(0, Math.min(1, ((b.x - ax) * ex + (b.y - ay) * ey) / (len * len)));
      const px = ax + ex * t;
      const py = ay + ey * t;
      const d = Math.hypot(b.x - px, b.y - py);
      if (!best || d < best.d) best = { d, px, py, nx, ny, side };
    }
    if (inside) {
      hit(b, best.nx, best.ny, b.r - best.side);
    } else if (best.d < b.r && best.d > 0) {
      hit(b, (b.x - best.px) / best.d, (b.y - best.py) / best.d, b.r - best.d);
    }
  }

  function substep(dt) {
    for (const b of bits) {
      b.vy += GRAVITY * dt;
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      b.a += b.av * dt;
      b.av *= 0.995;
    }
    for (let i = 0; i < bits.length; i++) {
      for (let j = i + 1; j < bits.length; j++) {
        const a = bits[i];
        const b = bits[j];
        const dx = b.x - a.x;
        const dy = b.y - a.y;
        const d = Math.hypot(dx, dy);
        const gap = a.r + b.r - d;
        if (gap <= 0 || d === 0) continue;
        const nx = dx / d;
        const ny = dy / d;
        a.x -= (nx * gap) / 2;
        a.y -= (ny * gap) / 2;
        b.x += (nx * gap) / 2;
        b.y += (ny * gap) / 2;
        const rv = (b.vx - a.vx) * nx + (b.vy - a.vy) * ny;
        if (rv < 0) {
          const j_ = (-(1 + BOUNCE) * rv) / 2;
          a.vx -= j_ * nx;
          a.vy -= j_ * ny;
          b.vx += j_ * nx;
          b.vy += j_ * ny;
        }
        const tvx = (b.vx - a.vx) * 0.04;
        const tvy = (b.vy - a.vy) * 0.04;
        a.vx += tvx; a.vy += tvy;
        b.vx -= tvx; b.vy -= tvy;
      }
    }
    for (const b of bits) {
      for (const pts of solids) polygon(b, pts);
      if (b.y > ground - b.r) hit(b, 0, -1, b.y - (ground - b.r));
      if (b.y < top + b.r) hit(b, 0, 1, top + b.r - b.y);
      if (b.x < b.r) hit(b, 1, 0, b.r - b.x);
      if (b.x > width - b.r) hit(b, -1, 0, b.x - (width - b.r));
      const dx = b.x - pointer.x;
      const dy = b.y - pointer.y;
      const d = Math.hypot(dx, dy);
      if (d < b.r + pointer.r && d > 0) {
        const nx = dx / d;
        const ny = dy / d;
        b.x += nx * (b.r + pointer.r - d);
        b.y += ny * (b.r + pointer.r - d);
        const shove = Math.min(400, Math.max(0, pointer.vx * nx + pointer.vy * ny));
        b.vx += nx * (40 + shove * 0.6);
        b.vy += ny * (40 + shove * 0.6) - 30;
      }
    }
  }

  let moved = Infinity;

  function step(dt) {
    const h = Math.max(0, Math.min(dt, 1 / 30)) / STEPS;
    if (!h) return;
    const before = bits.map((b) => [b.x, b.y]);
    for (let i = 0; i < STEPS; i++) substep(h);
    moved = 0;
    bits.forEach((b, i) => {
      const speed = Math.hypot(b.x - before[i][0], b.y - before[i][1]) / (h * STEPS);
      moved = Math.max(moved, speed);
      if (speed < 4) {
        b.vx *= 0.6;
        b.av *= 0.6;
      }
    });
  }

  function settled() {
    return moved < 3;
  }

  return { bits, pointer, add, step, settled };
}

