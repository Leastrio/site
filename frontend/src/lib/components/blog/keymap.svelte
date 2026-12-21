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

  const capColors = "border-[#2d2d2d] bg-[#fff5eb] text-[#2d2d2d] night:border-[#e8e0f0] night:bg-[#2a2238] night:text-[#e8e0f0]";
  const accColors = "border-[#6b4e8d] bg-[#6b4e8d] text-[#fff5eb] night:border-[#d4b8e8] night:bg-[#d4b8e8] night:text-[#2a2238]";

  function keyClass(k) {
    const held = (k.eff === "TL_LOWR" && lower) || (k.eff === "TL_UPPR" && raise);
    const look =
      k.kind === "none"
        ? "border-dashed border-[#2d2d2d] bg-transparent opacity-50 night:border-[#e8e0f0]"
        : `shadow-[2px_2px_0_#f0e8f5] night:shadow-[2px_2px_0_#3a2e4a] ${held ? accColors : capColors} ${k.kind === "fall" ? "opacity-45" : ""}`;
    return `absolute size-[calc(100cqw/15*0.92)] cursor-pointer border-2 p-px font-mono text-[length:clamp(8px,1.45cqw,12.5px)] leading-[1.1] font-semibold [overflow-wrap:anywhere] ${k.knob ? "rounded-full" : "rounded-[6px_7px_5px_8px]"} ${look}`;
  }
</script>

<div class="not-prose p-4 text-[#2d2d2d] night:text-[#e8e0f0]">
  <div class="mb-3.5 flex flex-wrap gap-1.5" role="tablist">
    {#each names as name}
      <button
        type="button"
        role="tab"
        aria-selected={name === active}
        class="cursor-pointer rounded-[6px_7px_5px_8px] border-2 px-2.5 py-0.5 font-mono text-xs font-semibold {name === active ? accColors : capColors}"
        onclick={() => pick(name)}
      >
        {name}{name === base ? " · base" : ""}
      </button>
    {/each}
  </div>

  <div class="overflow-x-auto px-0.5 pt-1 pb-2">
    <div class="@container relative aspect-[15/6.35] min-w-[520px]">
      {#each keys as k (k.i)}
        <button
          type="button"
          class={keyClass(k)}
          style:left="{(k.x / 15) * 100}%"
          style:top="{(k.y / 6.35) * 100}%"
          style:transform={k.rot ? `rotate(${k.rot}deg)` : null}
          onclick={() => press(k)}
        >{k.text}</button>
      {/each}
    </div>
  </div>
</div>

