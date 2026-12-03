# core/script: the tongues' scripts for builds

The scripts of Krator live on one page, `lore/tongues-of-krator.html`. A build that writes them on its buildings takes them from
here, lifted from the page, so the page stays the one copy. So far the **Eternian signs**; Qiblai's kit lifts Xanadui itself
(`kits/qiblai/xanadui_script.py`) and is the model this follows.

| File | What | Written by |
|---|---|---|
| `eternian.py` | lifts the chart's Eternian block (between its `/* Eternian script */` markers) | hand |
| `30-script-eternian.js` | `ETSCRIPT`: 72 signs and 10 numerals (icon, cut form, brush strokes, both readings, group), the four frames, the sound-marks, `board()`  `[G data]` | `python3 core/script/eternian.py --write` |
| `90-script-canvas.js` | `KSCRIPT.draw(g, board, {x, y, k, inks})`, `KSCRIPT.canvas(board, {k, pad, bg, inks})`  `[web]` | hand |
| `eternian-signs.json` | every sign's and frame's brush outline as closed polygons, for Godot | `node core/script/export.js` |
| `test-script.js` | the node test | hand |

## A sign on a street

```js
const B = ETSCRIPT.board({dir: 'v', items: ['house:bread', '~wòke']});      // a bakery's banner, the Wòke family
const tex = KSCRIPT.canvas(B, {k: 6, bg: '#1f3f7a', inks: {ink: '#f4f1e8'}}); // white on cobalt cloth
```

Items: a sign's key (`'anchor'`); a framed sign (`'house:bread'` the house of bread, a bakery; `'office:coin'` the State's office of
money, the Treasury; `'no:fire'`; `'beware:sea'`); a number (`'#12'`); sound-marks for a name or a measure word (`'~wòke'`, `'~mau'`);
`'!gold'` before an item to gild it. `dir: 'v'` reads down (a banner), `'h'` across (a lintel, a plaque, a way stone);
`form: 'cut'` gives the carved forms, for stone. The page's "Signs on the street" says what each kind of place puts up and in what
colours: cobalt cloth for shops, porcelain with a vermilion frame for the State's offices, gold on black lacquer for an Heir's,
vermilion warnings, carved way stones.

## Changing a sign

Edit the chart (its `SIGNS`, `BR`, `FRAMES`), then `python3 core/script/eternian.py --write`, `node core/script/export.js`,
`node core/script/test-script.js`, and rebuild the builds that take `core/script`. A new sign needs its icon (`d`), its brush strokes
(`BR`: `L` pressed at both ends, `S` a tapering sweep, `D` a dot, in a 40 x 40 cell), its two readings (the dialect's worn word by
`tools/names/tongues/mawe.py`, the court reading with every consonant kept and a whispered e after a closing one) and its group.
