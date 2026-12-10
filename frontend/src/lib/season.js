const SEASONS = ["flowers", "snow", "leaves", "hearts", "rain"];

const RAIN_CHANCE = 0.12;

function param(name) {
  return new URLSearchParams(location.search).get(name);
}

export function current_season(date = new Date()) {
  const override = param("season");
  if (SEASONS.includes(override)) return override;

  const m = date.getMonth() + 1, d = date.getDate();
  if (m === 2 && d >= 7 && d <= 14) return "hearts";
  if (m === 12 || m <= 2) return "snow";
  if ((m === 9 && d >= 22) || m === 10 || m === 11) return "leaves";
  return rain_hour(date) ? "rain" : "flowers";
}

function rain_hour(date = new Date()) {
  const key = `${date.getUTCFullYear()}-${date.getUTCMonth() + 1}-${date.getUTCDate()}-${date.getUTCHours()}`;
  let h = 2166136261;
  for (const ch of key) {
    h ^= ch.charCodeAt(0);
    h = Math.imul(h, 16777619);
  }
  return ((h >>> 0) % 10000) / 10000 < RAIN_CHANCE;
}

export function is_night(date = new Date()) {
  const override = param("night");
  if (override === "1") return true;
  if (override === "0") return false;
  const h = date.getHours();
  return h >= 21 || h < 6;
}
