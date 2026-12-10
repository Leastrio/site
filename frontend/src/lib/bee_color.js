export const BEE_COLORS = [
  "#ffd23f", "#ff9f45", "#ff9ec7", "#b8e6b8", "#8fd3ff",
  "#c9a0f0", "#ffb3a7", "#d4f06b", "#7fe0c8", "#f6c1ff",
];

export function bee_color(id) {
  let hash = 0;
  for (const ch of String(id ?? "")) hash = (hash * 31 + ch.charCodeAt(0)) >>> 0;
  return BEE_COLORS[hash % BEE_COLORS.length];
}
