const ink = "#2d2d2d";
const fur = "#a39db0";
const dark = "#3b3646";
const pale = "#f4f1f7";
const line = { stroke: ink, strokeWidth: 1.3, roughness: 0.6 };
const solid = (fill) => ({ ...line, fill, fillStyle: "solid" });
const flat = (fill, roughness = 0.4) => ({ stroke: "none", fill, fillStyle: "solid", roughness });

export function draw_raccoon(rc, add, add_eye) {
  add(rc.path("M12 22 Q10 10 15 7 Q22 10 27 16 Z", solid(fur)));
  add(rc.path("M52 22 Q54 10 49 7 Q42 10 37 16 Z", solid(fur)));
  add(rc.path("M15 18 Q13 10 16 8 Q20 10 22 14 Z", flat(dark)));
  add(rc.path("M49 18 Q51 10 48 8 Q44 10 42 14 Z", flat(dark)));
  add(rc.path(
    "M14 16 Q32 9 50 16 Q55 20 57 24 L61 26 L57 29 L60.5 33 L54 34 Q48 40 40 43 Q35 46 32 46 Q29 46 24 43 Q16 40 10 34 L3.5 33 L7 29 L3 26 L7 24 Q9 20 14 16 Z",
    solid(fur)
  ));
  add(rc.path("M30 12 Q32 11 34 12 L33 25 L31 25 Z", flat("#7c7689")));
  add(rc.ellipse(22, 18, 13, 5, flat(pale)));
  add(rc.ellipse(42, 18, 13, 5, flat(pale)));
  add(rc.path("M7 27 Q14 20 24 22 Q30 24 32 27 Q34 24 40 22 Q50 20 57 27 Q51 33 42 31 Q36 30 32 31 Q28 30 22 31 Q13 33 7 27 Z", flat(dark)));
  add(rc.path("M23 32 Q32 28 41 32 Q39 40 32 45 Q25 40 23 32 Z", flat(pale)));
  add(rc.ellipse(32, 41.5, 6.5, 4.5, flat(ink, 0.3)));
  for (const x of [23, 41]) {
    add_eye(rc.circle(x, 26, 5.5, flat("#fdfbf5", 0.2)));
    add_eye(rc.circle(x + 0.4, 26.3, 3.3, flat("#1a1a1a", 0.2)));
    add_eye(rc.circle(x + 1.1, 25.4, 1.2, flat("#ffffff", 0)));
  }
  for (const x of [15, 49]) {
    add(rc.ellipse(x, 45.5, 13, 8, solid(fur)));
    for (const dx of [-3.5, 0, 3.5]) add(rc.line(x + dx, 44, x + dx, 47, { stroke: dark, strokeWidth: 1.6, roughness: 0.3 }));
  }
}

function curve(a, b, c, n) {
  return Array.from({ length: n + 1 }, (_, i) => {
    const t = i / n;
    const x = (1 - t) ** 2 * a[0] + 2 * (1 - t) * t * b[0] + t * t * c[0];
    const y = (1 - t) ** 2 * a[1] + 2 * (1 - t) * t * b[1] + t * t * c[1];
    const dx = 2 * (1 - t) * (b[0] - a[0]) + 2 * t * (c[0] - b[0]);
    const dy = 2 * (1 - t) * (b[1] - a[1]) + 2 * t * (c[1] - b[1]);
    const len = Math.hypot(dx, dy) || 1;
    return { x, y, nx: -dy / len, ny: dx / len };
  });
}

export function draw_sleeping(rc, add, add_eye, add_peek = () => {}) {
  add(rc.ellipse(62, 38, 72, 44, solid(fur)));

  const pts = curve([94, 44], [104, 64], [72, 61], 8).concat(curve([72, 61], [34, 66], [12, 54], 9).slice(1));
  const half = (i) => 8 - (i / pts.length) * 2;
  const side = (s) => pts.map((p, i) => [p.x + s * p.nx * half(i), p.y + s * p.ny * half(i)]);
  const left = side(1);
  const right = side(-1);
  add(rc.polygon([...left, ...[...right].reverse()], solid(fur)));
  const n = pts.length - 1;
  for (let i = 2; i < n - 1; i += 3) add(rc.polygon([left[i], left[i + 1], right[i + 1], right[i]], flat(dark, 0.3)));
  add(rc.polygon([left[n - 1], left[n], right[n], right[n - 1]], flat(dark, 0.3)));

  add(rc.path("M26 34 Q24 22 29 20 Q34 23 36 31 Z", solid(fur)));
  add(rc.path("M36 31 Q38 19 43 20 Q47 24 45 33 Z", solid(fur)));
  add(rc.path("M6 47 Q13 40 22 34 Q33 28 44 32 Q52 38 49 48 Q44 56 32 55 Q18 54 6 47 Z", solid(fur)));
  add(rc.path("M12 43 Q18 37 26 39 Q31 40 35 37 Q42 35 47 41 Q42 45 35 44 Q29 44 24 46 Q16 48 12 43 Z", flat(dark)));
  add(rc.path("M8 47.5 Q16 46 24 49 Q26 52 22 53 Q14 52 8 47.5 Z", flat(pale)));
  add(rc.ellipse(7, 46.5, 5, 3.5, flat(ink, 0.3)));
  const shut = { stroke: pale, strokeWidth: 1.4, roughness: 0.2 };
  add_eye(rc.path("M20 42 Q23 44.5 26 42", shut));
  add_eye(rc.path("M34 40 Q37 42.5 40 40", shut));
  add_peek(rc.path("M20 42 Q23 44.5 26 42", shut));
  add_peek(rc.circle(37, 40.5, 5, flat("#fdfbf5", 0.2)));
  add_peek(rc.circle(36.4, 40.8, 3, flat("#1a1a1a", 0.2)));
}


