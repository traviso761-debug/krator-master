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

## 3. The village (`core/city`, small: Esper's shape)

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
| Layout | `src/40-us-village.js` on `KCITY.create` (`rand: 'krand'`, `core/space`), `bake_upsprings.js` -> `upsprings-laid.json`; `test-us-village.js` |
| Kits | the `yuni` subset pack |
| Scene | `godot/upsprings.tscn`, `godot/upsprings.gd` (extends `esper.gd`): the spring's water, the gate gun |
| Test | `godot/tests/upsprings_test.gd`: data present; every lot a Yuni kit piece; census 330-430; the spring within 200 m of the yard; every lane end on a way; a walker from the valley road into the yard; no Label3D |
| Shots | one batch: the village on its fan, the muster yard and the gate gun, the spring, the road out toward the range |
