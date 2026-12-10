const KEY = "focus_mode";

export const focus = $state({ on: false });

try {
  focus.on = localStorage.getItem(KEY) === "1";
} catch {}

export function toggle_focus() {
  focus.on = !focus.on;
  try {
    localStorage.setItem(KEY, focus.on ? "1" : "0");
  } catch {}
}
