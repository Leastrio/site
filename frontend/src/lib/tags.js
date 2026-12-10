const KNOWN = {
  nix: { bg: "#b8d4e8", text: "#2d5a7b", stroke: "#4a7c9b" },
  linux: { bg: "#ffe8b8", text: "#6b4e18", stroke: "#8b6914" },
  keyboard: { bg: "#e8d4f0", text: "#4a3066", stroke: "#6b4e8d" },
  elixir: { bg: "#d9c6f5", text: "#3c2a66", stroke: "#6b4e8d" },
  car: { bg: "#ffd8b8", text: "#7a3d12", stroke: "#c46a2b" },
  rust: { bg: "#ffc9c9", text: "#6b2c2c", stroke: "#b94a4a" },
};

const PALETTE = [
  { bg: "#b8e6b8", text: "#1a5c1a", stroke: "#2d8a2d" },
  { bg: "#e0a3ba", text: "#6b2c45", stroke: "#C24B78" },
  { bg: "#bfe8ec", text: "#1d5a62", stroke: "#2a7f8a" },
  { bg: "#fdeec8", text: "#6b4e18", stroke: "#b8862a" },
];

export function tag_style(tag) {
  if (KNOWN[tag]) return KNOWN[tag];
  let h = 0;
  for (const c of tag) h = (h * 31 + c.charCodeAt(0)) >>> 0;
  return PALETTE[h % PALETTE.length];
}
