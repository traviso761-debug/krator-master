# Fellgang raider bands and Wildcat's Pack (BF-08): the plan (proposal, 2026-12-14)

**Status: FB0-FB5 built 2026-12-14** (the owner: "agree with defaults, commence build"; all fourteen defaults taken); **FB6
(Godot) built 2026-12-21**. See section 0. Not done: the Neck and the Notch drawn on their probed ground; Skalphorn is not a settlement pin on the scale model (its site and both gorges are probed and recorded in the band records instead).

## 0. As built

- `core/camp/fellgang/53-camp-fellband.js`, `54-camp-fellband-sim.js`, `test-fellband.js` (25 checks); `core/camp/52-camp-outlaw-hq.js`
  and its test are PR 38's files, copied unchanged.
- `kits/tungang/opt/51r`, `51s`, `89f`, `91f`, `96f`: pieces, layout, rows, the three fell-fires on the sheet, seven views;
  `verify.py --assert` runs `fellfires-drawn`, `fellfires-seated`, `fellfire-lit`.
- Deviations: beds are `fg-hut` (six sleepers each, every fourth an `FGMOD` small house), not a new bothy; the fence is `fg-booth`;
  in a canyon the yard sits 22 m in from the mouth, the fence outside it, the lookouts on the rim tops. The Hornbairns' Neck and
  the Crag Drove's Notch are drawn on stand-in gorges on the sheet, not yet probed sites.
- Sub-camps (2026-12-14, the owner: "continue"): `KCAMP.fellBand.subCamp(band, leg, o)` pitches a leg with the band's row
  through `KCAMP.outlawCamp` (hidden from its road, two lookouts) and sets the token's post by the road. The sheet draws all
  seven legs on stand-in tiles east of the rows (x 1150 and 1400, a ridge between camp and road, each pitch dug level);
  `subcamps-drawn` checks them.
- Sites probed on scale model 5.1 (2026-12-14): the Neck at 391,1472 (~2,800 m; the gorge climbs from 1,110 m at the Hall
  to 3,390 m under Skalphorn at 403,1472), the Notch at 376,1515 (a 1,970-2,030 m floor, the east wall 4,000-4,800 m).
  Skalphorn's model height is 3,390 m against the scope's 3,520 m. The sheet still draws both gorges as stand-ins. The leader's shelter `fg-halt-chief` has no def yet and is drawn as a bender.
- FB6, Godot (2026-12-21, the owner: "continue"). The page exports what it draws: `window._ffExport()` in `91f`, written by
  `python3 kits/tungang/export_fellfires.py` to `godot/data/fellgangs/fellfires.json` (the three fell-fires and seven legs, each
  lot with its key, variant, seat height, slot and id, each camp with its ground at 2.5 m, the legs' field at 1.25 m). The
  pieces go in the tungang pack (`tungang_bundle.py` lists `51r`: 89 pieces; `python3 tools/kit_pack.py --export-glb tungang
  --variants 4 --out godot/data/kits`). `godot/fell_fires.tscn` (`--camp=<id>`, `--view=overview|fire|gate|road`) draws a
  camp on its ground through `KratorMultikitCity`, digging the same level pads the page digs (`ground_at`);
  `godot/tests/fell_fires_test.gd` (6 checks, each with a negative) proves every camp, key, slot and token post is there and
  every lot seated within 0.3 m. Fixed on the way: `fg-wc-round-room` had no `TG.fg.BOX` row and was seated on NaN (`51s`
  now falls back to the piece's def). Shots: lavapipe, 2026-12-21. The legs' field and the two gorges are still the sheet's
  stand-ins.
- Docs: BF-08 row and new BF-08b/c rows, Wildcat 1,145 in both scopes, `LORE.md` 6.1.

The owner asked (2026-12-14): "let's scope the wildcat's pack and raider
fellgangs more generally, because each pueblo is its own band". The proposal doc with the lore, the worked example and
fourteen open questions with defaults is https://claude.ai/artifact/Xun25tMYwot2hYifx8BrHd . This file keeps the steps
and the facts a builder needs; the doc is where the owner answers.

Read first: `PLAN.md` 1.3 (the Fellgangs) and 1.3.1 (Wildcat, built), `PLAN-MODULAR-HOUSES.md` (`FGMOD`),
`core/camp/fellgang/README.md` (the `fellgang-band` row), `core/camp/PLAN-OUTLAW-HQ.md` (the shared HQ contract; on
branch `claude/project-thread-z373z2`) and `core/camp/52-camp-outlaw-hq.js` (`KCAMP.outlawHQ`; built on PR 38, branch
`claude/project-thread-mycddp`, not yet on `main`), `core/camp/66-camp-raid.js` (raid ventures and their caps).

## 1. The idea (defaults, owner to confirm)

- **One band per raiding pueblo.** A band is the pueblo's war society (the hands raised at a Boast), about 10-16 % of its
  people, not the whole pueblo. Its home is the pueblo; its loot, ransom captives and fence are kept at a **fell-fire**,
  a fastness on the fells, which is what `KCAMP.outlawHQ` builds (census 60-150).
- **The fell-fire is the old picket brazier.** The band's stages are strike words: *lit* (`foothold`), *out*
  (`established`), *all out* (`surge`), *settled* (`bought-back`: a polity paid it to stand down), *put out*
  (`shattered`).
- **The bigun wears the house's name** (*t'Wildcat*), won by Deeds, never by birth.
- **Every band has one signature rule** in its code, plus common rules (no skabs, share by hands, every Boast in the
  Deeds, the token honoured).
- Not bands: the Fowlers, the Ice-cutters, Blakhed (raid no one, canon), Barricade (tolls, does not raid).

## 2. The bands

| Id | Band | Pueblo (px, m) | Bigun | Signature rule | Fell-fire |
|---|---|---|---|---|---|
| `fb-wildcat` | Wildcat's Pack (BF-08) | Wildcat 427,1453, 3,427 | Black Annis Twa-Horn | never cut a gorge-rope | the Cat's Bowl, 432,1428 |
| `fb-skalphorn` | the Hornbairns | Skalphorn 405,1471, 3,520 (not pinned) | Hwyl Bonesinger | never rob the dead's road | on the Hall of Heroes' neck (site to probe) |
| `fb-kraghoul` | the Crag Drove | Kraghoul 372,1514, 2,023 (model) | Ninefingers Hob (a Dalab giant) | never take the last beast | the saddle notch behind the obsidian barricade |

**Wildcat's Pack.** About 137 hands (1,145 x 0.12). Lieutenants: Old Jud Inkfinger (Bookman of the Deeds), Big Dai
Nogo (gate-breaker, a Dalab giant), Mags Feathermonger (fence, married in from the Travellers), Ratchet Tam (war drum).
Token: **Wildcat's Feather**, a red-ochre cliff-flyer tail feather notched with the year's tally, sold at Blakhed's Fair.
Sub-camps: the ice road's fell crossing (441,1422, winter), off the Chimes stair head below Blakhed (441,1400, all
year, Feathers only), Dalab's road near Nulab (443,1359, summer). Mara: Tawn Leig Geid and Skalphorn; ffiwd: Tawn Shwfl
and Kraghoul (the Sunstep Bench dispute).

**The Cat's Bowl** (scale model 5.1, probed 2026-12-14 with `smodel.page.heights`): a hanging hollow, floor ~4,240 m at
432,1428; rim 4,490 m N (432,1421), 4,580 m E (438,1424), 5,200 m W (423,1427). 51 km N of Wildcat, 59 km SSW of
Blakhed, 22 km W of the ice road's crossing of the 4,379 m fell (441,1422). About 0.6 atm.

## 3. Pieces and slots

Files in `opt/` so `dist/tungang.html` and every bundle page stay byte-identical until a build asks.

| Slot (contract) | Fill | Key |
|---|---|---|
| `boss` | the bigun's turf house, horned crest | `FGMOD` house at `hero` standing |
| `vault` | dug cold-cellar under a cairn, plate lid | `fg-ff-cellar` (new) |
| `store` | taken ice sledges, sacks and crates (CARGO rule) | `fg-ff-sledges` (new), catalog containers |
| `cages` | drystone pen house, rail bars, a brazier lit behind | `fg-ff-pen` (new) |
| `fence` | the fence's stall outside the gate | `fg-tinsmith` dressed |
| `forge` | salvage smithy, downwind (hazard fire, 20 m) | `fg-smithy` |
| `beds` | drystone bothies and modular huts | `fg-ff-bothy` (new), `FGMOD` huts |
| `mounts` | pack-beast pens, sledge dogs' line | `fg-pens` |
| `lookouts` | three cairn posts on the rim | `fg-ff-cairnpost` (new) on `KCAMP.lookout` |
| `gate` | scrap gate in the notch | `fg-ff-gate` (new) |
| `tribute` | the token post (Feathers sold, tolls left) | `fg-ff-featherpost` (new) |

Optional slots, prefix `fgb_`: `fgb_fire` (the drum-brazier ring), `fgb_boast` (a small sunk round room,
`fg-wc-round-room` scaled), `fgb_ring` (wrestling ring), `fgb_deeds` (marks and tallies), `fgb_trophies`, `fgb_rope`
(the Chimes leg's oath post).

**No dark voids** (the owner, 2026-12-10): every door a `KDOOR` leaf or hide curtain, every window a parchment pane or
shutter, bars lit from behind; `SV_OPEN.cards == 0` on the row. Textures: all in `materials.json` already; the Feather
from `card.feather.crest`; wire the delivered `daub` pattern for the marks.

## 4. Steps

| Step | What | Done when |
|---|---|---|
| FB0 | `core/camp/fellgang/53-camp-fellband.js` (`KCAMP.fellBand(rec, o)` -> the `outlawHQ` call, a sub-camp `KCAMP.CULTURES` row per band derived from `fellgang-band` with band [12, 30], and the sim faction), the three band records, `[G data]`; `core/camp/fellgang/test-fellband.js` on `tools/ktest.js` | over 10,000 seeds each band's HQ passes the contract's rules, census 60-150, sub-camps carry a `tribute`; `T.neg`: a record with no signature rule, a mara band in its own target list |
| FB1 | the `fg-ff-*` pieces and `fgb_` slots in `opt/` (`51r-fg-ff-pieces.js`, `51s-fg-ff-camp.js`, before `89-rows.js`); a "Fell-fires" row | the row draws headless inside its boxes; every door a leaf; `SV_OPEN.cards` 0 |
| FB2 | Wildcat's Pack drawn: the Cat's Bowl (`open` form) and its three sub-camps on the sheet | `verify.py --assert` on the sheet; one shot to the owner |
| FB3 | the Hornbairns and the Crag Drove; Skalphorn pinned on the scale model | both rows draw; the pin passes the model's checks |
| FB4 | the sim: bands as `KCAMP.raids` ventures, `SIM.stance` per band, feud targets by mara/ffiwd, the autumn Share-out to the pueblo's books, settled and put out | `test-raids.js` style test; Voth's stocks proof and the baseline unchanged |
| FB5 | docs: BF-08's row (HQ site, the band system), Wildcat's population in `WEST-RIFT-SCOPE.md` 3a and `SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` 2 (400 -> 1,145), the band lore into `LORE.md` 6.1 once agreed | the owner reads it |
| FB6 | Godot: the fell-fire set drawn natively, as the modular kits are | the same record draws the same camp |

Any `core/camp` change reaches `kits/tents` (it reads all of `core/camp`): rebuild and verify it and update its baseline
entry in the same change. Run `python3 tools/reach.py` on each shared file before editing it.

## 5. Conflicts found (defaults in the doc)

- Wildcat's population: ~400 in two scopes vs the owner's 1,000-2,000 and the built 1,145 (+142 in hamlets).
- BF-08's HQ "W of Blakhed (441, 1400)" gives Blakhed's own coordinates; the fells west are bare 4.5-4.8 km rock.
- Skalphorn is not pinned on the model; Kraghoul is 2,450 m in its scope, 2,023 m at its pin.
- No English text on the modular houses (`PLAN-MODULAR-HOUSES.md` question 12) vs Wildcat's painted slogans.
- `KCAMP.outlawHQ` is not on `main` yet (PR 38).
- The Great Caravan is under Blakhed's market peace and the Golden Tears' escort: the Pack strikes it on the road east
  of the Fairfell, never in town.
