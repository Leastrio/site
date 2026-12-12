<script>
  import { untrack } from "svelte";

  let { source } = $props();

  const POS = [
    [0,.42],[1,.42],[2,.17],[3,0],[4,.17],[5,.25],              [9,.25],[10,.17],[11,0],[12,.17],[13,.42],[14,.42],
    [0,1.42],[1,1.42],[2,1.17],[3,1],[4,1.17],[5,1.25],         [9,1.25],[10,1.17],[11,1],[12,1.17],[13,1.42],[14,1.42],
    [0,2.42],[1,2.42],[2,2.17],[3,2],[4,2.17],[5,2.25],         [9,2.25],[10,2.17],[11,2],[12,2.17],[13,2.42],[14,2.42],
    [0,3.42],[1,3.42],[2,3.17],[3,3],[4,3.17],[5,3.33],[6,2.75,"knob"],[8,2.75,"knob"],[9,3.33],[10,3.17],[11,3],[12,3.17],[13,3.42],[14,3.42],
    [2,4.17],[3,4],[4,4.17,9.5],[5,4.33,9.5],[6,4.75,22.6],     [8,4.75,-22.6],[9,4.33,-9.5],[10,4.17,-9.5],[11,4],[12,4.17],
  ];

  const LABELS = {
    KC_ESC: "Esc", KC_GRAVE: "`", KC_TAB: "Tab", KC_BSPC: "Bksp", KC_LSFT: "Shift", KC_RSFT: "Shift",
    KC_LCTL: "Ctrl", KC_RCTL: "Ctrl", KC_LALT: "Alt", KC_RALT: "Alt", KC_LGUI: "GUI", KC_SCLN: ";",
    KC_QUOT: "'", KC_COMM: ",", KC_DOT: ".", KC_SLSH: "/", KC_SPC: "Space", KC_ENT: "Enter",
    KC_MPLY: "Play", CW_TOGG: "Caps word", TL_LOWR: "Lower", TL_UPPR: "Raise",
    KC_EXLM: "!", KC_AT: "@", KC_HASH: "#", KC_DLR: "$", KC_PERC: "%", KC_CIRC: "^", KC_AMPR: "&",
    KC_ASTR: "*", KC_LPRN: "(", KC_RPRN: ")", KC_PIPE: "|", KC_EQL: "=", KC_MINS: "-", KC_PLUS: "+",
    KC_LCBR: "{", KC_RCBR: "}", KC_LBRC: "[", KC_RBRC: "]", KC_UNDS: "_", KC_COLN: ":", KC_BSLS: "\\",
    DM_REC1: "Rec macro", DM_RSTP: "Stop macro", DM_PLY1: "Play macro", KC_INS: "Ins", KC_PSCR: "PrtSc",
    KC_APP: "Menu", KC_PGUP: "PgUp", KC_PGDN: "PgDn", KC_UP: "↑", KC_DOWN: "↓", KC_LEFT: "←",
    KC_RGHT: "→", KC_DEL: "Del", KC_CAPS: "Caps", QK_BOOT: "Boot", KC_QWERTY: "QWERTY",
    KC_COLEMAK: "Colemak", RM_TOGG: "RGB", RM_HUEU: "Hue +", RM_HUED: "Hue −", RM_SATU: "Sat +",
    RM_SATD: "Sat −", RM_VALU: "Bri +", RM_VALD: "Bri −", RM_NEXT: "Effect +", RM_PREV: "Effect −",
    EE_CLR: "Clear EEPROM", AUTOCLK: "Autoclick", "C(KC_Z)": "Undo", "C(KC_X)": "Cut",
    "C(KC_C)": "Copy", "C(KC_V)": "Paste", "C(KC_BSPC)": "Del word", "LCS(KC_NO)": "Ctrl Shift",
  };
  const BASES = { KC_QWERTY: "qwerty", KC_COLEMAK: "colemak" };

  function label(kc) {
    if (LABELS[kc]) return LABELS[kc];
    const ctrl = /^C\((.+)\)$/.exec(kc);
    if (ctrl) return "Ctrl " + label(ctrl[1]);
    const name = /^KC_(.+)$/.exec(kc)?.[1];
    if (name) return name.length === 1 ? name : name[0] + name.slice(1).toLowerCase();
    return kc;
  }

  const layers = {};
  for (const [, name, body] of untrack(() => source).matchAll(/\[_(\w+)\]\s*=\s*LAYOUT\(([\s\S]*?)\n\s*\)/g)) {
    layers[name.toLowerCase()] = body.split(/,(?![^()]*\))/).map((s) => s.trim()).filter(Boolean);
  }
  const names = Object.keys(layers);

  let base = $state(names[0]);
  let lower = $state(false);
  let raise = $state(false);
  let peek = $state(null);

  const active = $derived(peek ?? (lower && raise ? "adjust" : lower ? "lower" : raise ? "raise" : base));

  const keys = $derived(
    POS.map(([x, y, extra], i) => {
      const kc = layers[active]?.[i] ?? "XXXXXXX";
      const eff = kc === "_______" ? layers[base][i] : kc;
      return {
        i, x, y, kc, eff,
        knob: extra === "knob",
        rot: typeof extra === "number" ? extra : 0,
        kind: kc === "_______" ? "fall" : kc === "XXXXXXX" ? "none" : "",
        text: kc === "XXXXXXX" ? "" : label(eff),
      };
    })
  );

  function pick(name) {
    lower = name === "lower" || name === "adjust";
    raise = name === "raise" || name === "adjust";
    peek = Object.values(BASES).includes(name) && name !== base ? name : null;
  }

  function press(k) {
    if (k.eff === "TL_LOWR") (lower = !lower), (peek = null);
    else if (k.eff === "TL_UPPR") (raise = !raise), (peek = null);
    else if (BASES[k.eff]) base = BASES[k.eff];
  }
</script>

<div class="keymap not-prose">
  <div class="tabs" role="tablist">
    {#each names as name}
      <button type="button" role="tab" aria-selected={name === active} onclick={() => pick(name)}>
        {name}{name === base ? " · base" : ""}
      </button>
    {/each}
  </div>

  <div class="scroll">
    <div class="board">
      {#each keys as k (k.i)}
        <button
          type="button"
          class="key {k.kind}"
          class:knob={k.knob}
          class:held={(k.eff === "TL_LOWR" && lower) || (k.eff === "TL_UPPR" && raise)}
          style:left="{(k.x / 15) * 100}%"
          style:top="{(k.y / 6.35) * 100}%"
          style:transform={k.rot ? `rotate(${k.rot}deg)` : null}
          onclick={() => press(k)}
        >{k.text}</button>
      {/each}
    </div>
  </div>
</div>

<style>
  .keymap { --ink: #2d2d2d; --cap: #fff5eb; --acc: #6b4e8d; --soft: #f0e8f5; padding: 1em; color: var(--ink); }
  :global(.night) .keymap { --ink: #e8e0f0; --cap: #2a2238; --acc: #d4b8e8; --soft: #3a2e4a; }

  .tabs { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 14px; }
  .tabs button, .key {
    font: 600 12px ui-monospace, monospace;
    color: var(--ink);
    background: var(--cap);
    border: 2px solid var(--ink);
    border-radius: 6px 7px 5px 8px;
    cursor: pointer;
  }
  .tabs button { padding: 2px 10px; }
  .tabs button[aria-selected="true"], .key.held { background: var(--acc); border-color: var(--acc); color: var(--cap); }

  .scroll { overflow-x: auto; padding: 4px 2px 8px; }
  .board { position: relative; min-width: 520px; aspect-ratio: 15 / 6.35; container-type: inline-size; }
  .key {
    position: absolute;
    width: calc(100cqw / 15 * 0.92);
    height: calc(100cqw / 15 * 0.92);
    padding: 1px;
    font-size: clamp(8px, 1.45cqw, 12.5px);
    line-height: 1.1;
    overflow-wrap: anywhere;
    box-shadow: 2px 2px 0 var(--soft);
  }
  .key.knob { border-radius: 50%; }
  .key.fall { opacity: 0.45; }
  .key.none { background: transparent; border-style: dashed; box-shadow: none; opacity: 0.5; }
</style>

