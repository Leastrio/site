---
title: My Keyboard Configuration
slug: keyboard-config
date: 2026-05-17
tags: [keyboard]
---

I recently got my Sofle split keyboard working properly, and its already changed a lot in my workflow. The Sofle is a split keyboard with a sort of ortholinear layout. It has 58 keys and 2 rotary encoders, so its not crazy small. I dont have to use layers as often as other keyboards.

![my keyboard](https://cdn.leastr.io/image-wubau.webp)

It also has 2 OLED screens. I use the left one to show my current layer, and the right one has a cat animation that shows my WPM.

There are 2 base layers: one for QWERTY and one for Colemak. I have keys to switch to the lower and raise layers, and holding both lets me access the adjust layer.

The lower layer contains extra keys like F1-F12, numbers, and symbols.

The raise layer has more utilities like copy/paste/undo, as well as one of my favorite features called dynamic macros, which let me record temporary macros on the fly.

The adjust layer is mainly configuration for switching base layers and then changing the RGB lighting effects.

```keymap
[_COLEMAK] = LAYOUT(
  KC_ESC,   KC_1,   KC_2,    KC_3,    KC_4,    KC_5,                      KC_6,    KC_7,    KC_8,    KC_9,    KC_0,  KC_GRAVE,
  KC_TAB,   KC_Q,   KC_W,    KC_F,    KC_P,    KC_B,                      KC_J,    KC_L,    KC_U,    KC_Y, KC_SCLN,  KC_BSPC,
  KC_LSFT,   KC_A,   KC_R,    KC_S,    KC_T,    KC_G,                      KC_M,    KC_N,    KC_E,    KC_I,    KC_O,  KC_QUOT,
  KC_LCTL,  KC_Z,   KC_X,    KC_C,    KC_D,    KC_V, KC_MPLY,      CW_TOGG,KC_K,    KC_H, KC_COMM,  KC_DOT, KC_SLSH,  KC_RSFT,
                 LCS(KC_NO),KC_LALT,KC_LGUI,TL_LOWR, KC_SPC,        KC_ENT,  TL_UPPR, KC_BSPC, KC_RALT, KC_RCTL
)

[_QWERTY] = LAYOUT(
  KC_ESC, KC_1, KC_2, KC_3, KC_4, KC_5,                     KC_6,    KC_7,    KC_8,    KC_9,    KC_0,  KC_GRAVE,
  KC_TAB,  KC_Q, KC_W, KC_E, KC_R, KC_T,                     KC_Y,    KC_U,    KC_I,    KC_O,    KC_P,  KC_BSPC,
  KC_LSFT, KC_A, KC_S, KC_D, KC_F, KC_G,                     KC_H,    KC_J,    KC_K,    KC_L, KC_SCLN,  KC_QUOT,
  KC_LCTL, KC_Z, KC_X, KC_C, KC_V, KC_B, KC_MPLY,    CW_TOGG,KC_N,    KC_M, KC_COMM,  KC_DOT, KC_SLSH,  KC_RSFT,
                 LCS(KC_NO),KC_LALT,KC_LGUI,  TL_LOWR, KC_SPC,      KC_ENT,  TL_UPPR, KC_BSPC, KC_RALT, KC_RCTL
)

[_LOWER] = LAYOUT(
  _______, KC_F1,   KC_F2,   KC_F3,   KC_F4,   KC_F5,                       KC_F6,   KC_F7,   KC_F8,   KC_F9,  KC_F10,  KC_F11,
  _______, KC_1,    KC_2,    KC_3,    KC_4,    KC_5,                       KC_6,    KC_7,    KC_8,    KC_9,    KC_0,  KC_F12,
  _______, KC_EXLM, KC_AT,   KC_HASH, KC_DLR,  KC_PERC,                       KC_CIRC, KC_AMPR, KC_ASTR, KC_LPRN, KC_RPRN, KC_PIPE,
  _______, KC_EQL,  KC_MINS, KC_PLUS, KC_LCBR, KC_RCBR, _______,       _______, KC_LBRC, KC_RBRC, KC_UNDS, KC_COLN, KC_BSLS, _______,
                       _______, _______, _______, _______, _______,       _______, _______, _______, _______, _______
)

[_RAISE] = LAYOUT(
  _______, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,                          DM_REC1, DM_RSTP, DM_PLY1, XXXXXXX,    XXXXXXX, XXXXXXX,
  _______,  KC_INS, KC_PSCR,  KC_APP, XXXXXXX, XXXXXXX,                          KC_PGUP, XXXXXXX,   KC_UP, XXXXXXX, C(KC_BSPC), KC_BSPC,
  _______, KC_LALT, KC_LCTL, KC_LSFT, XXXXXXX, KC_CAPS,                          KC_PGDN, KC_LEFT, KC_DOWN, KC_RGHT,     KC_DEL, XXXXXXX,
  _______, C(KC_Z), C(KC_X), C(KC_C), C(KC_V), XXXXXXX,  _______,       _______, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,    XXXXXXX, _______,
                         _______, _______, _______, _______, _______,       _______, _______, _______, _______, _______
)

[_ADJUST] = LAYOUT(
  XXXXXXX,  XXXXXXX,  XXXXXXX,   XXXXXXX , XXXXXXX, XXXXXXX,                     XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,
  QK_BOOT,  XXXXXXX,  KC_QWERTY, KC_COLEMAK,XXXXXXX,XXXXXXX,                     XXXXXXX, XXXXXXX, RM_TOGG, RM_HUEU, RM_SATU, XXXXXXX,
  EE_CLR,  XXXXXXX,  XXXXXXX,   XXXXXXX,    AUTOCLK,  XXXXXXX,                     XXXXXXX, RM_PREV, RM_NEXT, RM_HUED, RM_SATD, XXXXXXX,
  XXXXXXX,  XXXXXXX,  XXXXXXX,   XXXXXXX,    XXXXXXX,  XXXXXXX, XXXXXXX,     XXXXXXX, XXXXXXX, RM_VALD, RM_VALU, XXXXXXX, XXXXXXX, XXXXXXX,
                   _______, _______, _______, _______, _______,     _______, _______, _______, _______, _______
)
```
