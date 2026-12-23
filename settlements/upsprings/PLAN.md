# Upsprings: the Yuni Emirate's muster ground where the valley meets the Stalker Range, native Godot (plan, 2026-12-21)

Session 3 of the owner's Greater Xanadu wave (`openworld/xanadu-sphere/PLAN-GX-SETTLEMENTS.md`); the owner chose to build it
on 2026-12-21. The pin is `supspring1`, px **1280,1106**: "Yuni Emirate spring village where Yuni Valley meets Stalker
Range and caravans assemble and depart" (the owner, 2026-11-25), **380 people**. The scope is
`openworld/PLAN-YUNI-SITES.md` section 3.2, which this plan builds. No sim layer in this pass.

## 1. What it is

The last water before the Stalker Range: a spring head where trains bound for the Stalker Gate muster and wait for a
Ranger escort (the Ranger HQ on Lake Vapora, 140 km SE). Yuni people (`kits/yuni`), under the Emirate and the Order.

## 2. The site

1,185 m, 65 m/km (`PLAN-YUNI-SITES.md` inventory): a fan below a spring line, so the flat ground is searched (the bake picks
the fan's gentlest bench within 3 km of the pin). **The frame**: metres east and south of the muster yard's gate; the pin's
offset in `ground.json`.

**As built (2026-12-21).** The fan is uniformly steep for 3 km round the pin (about 48 m of relief over 440 m everywhere),
so the bake keeps the pin: 20 m of relief a km of distance is the search's penalty. One bench of r 240 m (feathered 160 m)
is graded at 40 % of the fan's 11 % fall, so the cut and fill are about 9 m. A dead-level bench would cut about 15 m.
The spring's pool sits 260 m up the fan from the yard's gate, at 1,196 m, set from the ground the bench's feather leaves. Its runnel falls every point down past the
bench's side.

## 3. The village (`core/hamlet`, as built)

**As built.** The layout is core/hamlet's `KHAMLET.village`, not core/city. `PLAN-YUNI-SITES.md` section 1 names core/hamlet
for the valley's small towns, and 380 people is under the hamlet's 500. It runs on the Yuni row
(`core/hamlet/ext/21-hamlet-yuni.js`). The row's `ranch` works are swapped for the muster ground's trades, and its
pending keys for Yuni kit pieces. `share` gives the exact 380.
- The village is set 200 m down the fan from the yard's gate. Its main lane runs up the valley road to the gate.
- The yard, the well-house, the basin and the two wells are set by hand on ground the village is kept off.
- The gate gun is drawn native (`godot/upsprings/us_works.gd`).
- The caravanserai is turned so its one gate faces down the fan to the valley road. It collides by its four ranges, with a 10 m gap at the gate (`us_town.gd`).

The plan as first written:

- **The spring and the Order's well-house** (the one civic Gaudi piece, `park_fountain_roundel` or `prop_fountain_kiosk`
  with `prop_well`s), a stone basin and runnels down the fan;
- **the muster yard**: `trade_caravanserai` straddling the Stalker Gate road, `prop_animal_pen`s and stalls round a yard
  the halt is pitched in, `prop_granary` for fodder, **a gate gun on a post** at the yard (LORE 6.11);
- **the trades**: farrier and harness (`trade_smithy`, `trade_craft_shed`), cask and water-skin makers (`trade_potter_yard`,
  `trade_dyer_yard` as the tannery), a chandler (`trade_shop_house`), a tavern;
- **houses**: middling near the spring (`mid_courtyard_house`, `mid_djenne_house`, `mid_stacked_cubes`), poor down the fan
  (`poor_compound`, `poor_mud_house`, `poor_egg_hut`).
- The outbound road leaves past the last house toward the Stalker Gate; the valley road comes up from Yuni.

## 4. The Godot build

| Layer | Where |
|---|---|
| Ground | `settlements/upsprings/tools/bake_ground.py` -> `godot/data/upsprings/`: the fan bicubic, the benches levelled for the yard and the village, the spring's runnels, the roads |
| Layout | `src/40-us-village.js` on `KHAMLET.village` (the Yuni row, `core/space`), `bake_upsprings.js` -> `upsprings-laid.json`; `test-us-village.js` |
| Kits | the `yuni` subset pack |
| Scene | `godot/upsprings.tscn`, `godot/upsprings.gd` (extends `esper.gd`): the spring's water, the gate gun |
| Test | `godot/tests/upsprings_test.gd`: data present; every lot a Yuni kit piece; census 330-430; the spring within 200 m of the yard; every lane end on a way; a walker from the valley road into the yard; no Label3D |
| Shots | one batch: the village on its fan, the muster yard and the gate gun, the spring, the road out toward the range |
