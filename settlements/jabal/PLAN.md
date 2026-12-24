# Jabal: the Sheikhdom's seat on the Hmm delta, native Godot (plan, 2026-12-21)

Session 3 of the owner's Greater Xanadu wave (`openworld/xanadu-sphere/PLAN-GX-SETTLEMENTS.md`). The blueprint is
`openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 2 (`blueprints/fig-jabal.png`); the site plan `PLAN-SITES.md` section 3;
the census, works and trade `core/region/data/bowl-tune.js` (`sa5o6dvjdv`, **15,000** people, `kind: 'city'`, a ring of
9,500 kept by the four Dasri bands). The same pipeline as Esper, Solta and Mantis: the ground baked in Python, the city on
`core/city` in node, Godot building everything from the records. **No sim layer** in this pass (the owner, 2026-12-21).

## 1. What Jabal is

The capital of the **Jabal Sheikhdom**, independent of Iziz and of Yuni, and the home of **the Train of Jabal**, the Dasri's
salt-caravan company that works Solta's pans and Salt al-Ban and sells the Bowl's salt to all comers. Its people are the
**Bowl Dasri**, the Arab-leaning branch of the Dasri (`LORE.md`; `lore/PLAN-DASRI-SPLIT.md`, approved 2026-12-14): Yemeni
tower-house builders (Sana'a, Shibam, Dar al-Hajar). Its works are brick (delta clay), cloth (indigo and saffron dyers),
tools (copper and brass smiths) and coffee (the *samsarah*); its trade is the salt road (`trade.solta.jabal` in,
`trade.jabal.mantis` out) and the bands' beasts, meat, hides and wool at the market pitch.

## 2. The site (the blueprint's survey; rerun by the ground bake)

| | |
|---|---|
| Pin | px **1225,1149**, -1,206 m, 1.86 atm, BSh 533 mm; mean 29 C, warm month 39 C, record 47 C |
| Water | the Brk Gbl (perennial, 20.9 m3/s, bed -1,217 m) 4.4 km E, joining the Rvr Hmm (120 m3/s) 5.7 km ENE, which runs NW to the salt lake (-1,158 m) 17 km off. The pin is 48 m under the lake's level, in a closed delta hollow |
| Lie | 9 m/km falling NE; the rise to the SSW the only high ground (+61 m in 4.5 km) |
| Floods | 3,388 km2 drains through the pin's cell: the worst flood exposure in the Bowl |
| Roads | none within 12 km; Yuni's highway passes 28 km NW |

**The frame.** Metres east (`x`) and south (`z`) of **the city's centre, on the rise's north face about 3 km SSW of the
pin** (the blueprint: the city stands on the rise, not on the pin); `y` up, metres above sea level. The bake measures the
rise and fixes the exact origin (the citadel's crown on the flank, the souq terrace at its foot) and writes the pin's
offset into `ground.json`, which the open-world mount reads.

## 3. The layout (`settlements/jabal/src/40-jb-city.js` on `core/city`)

As the blueprint: the city faces the rise, stands off the flood, and gates onto its roads.

- **The citadel** on the rise's flank: `ds_jabal_rock_palace` (the Sheikh's Rock-Palace and council belvedere) in its own
  enclosure with `ds_jabal_corner_tower`s and a `ds_jabal_call_tower` as its watch.
- **The upper quarter** down the rise's north face: rich tower-houses (`ds_jabal_house_rich`, `ds_jabal_mansion_stepped`
  on the steeper lots, `ds_mod_jabal_rich`), the *samsarah* (`ds_jabal_spice_khan`).
- **The souq, the two funduqs and the wakala** on the terrace at the rise's foot, inside Bab al-Jabal: `ds_jabal_souq_row`
  lining the souq streets, `ds_jabal_caravanserai` x2, `ds_jabal_salt_warehouse` (the Train's *wakala*), the
  `ds_jabal_hammam_cistern`, the mosque (section 6), bakers and smiths along the streets (`ds_jabal_bakery`,
  `ds_jabal_brazier`).
- **The tower-house quarters** downhill toward the levee: poor and middling tower-houses (`ds_jabal_house_poor`,
  `ds_jabal_house_mid`, `ds_jabal_corner_tower` at the corners, `ds_mod_jabal_poor/mid`), weaver-dyers
  (`ds_jabal_weaver_dyer`) in their own lanes; lowest lots on raised plinths. Nothing below -1,215 m.
- **The river quarter** behind the levee by the Brk Gbl: the intakes, tanners and dyers, the *birka* cisterns at the
  foot of the rise's catchment.
- **The Train's yards** outside Bab al-Jabal (NW): `ds_vil_compound` pens, `ds_jabal_salt_warehouse`s, a caravanserai.
- **Outside the walls**: the brick-fields and kilns (`ds_vil_potter_kiln`) on the delta clay outside Bab al-Nahr; the
  date gardens on the levee's dry side; the bands' market pitch ~7 km WSW (a `core/camp` halt line, drawn from the
  `tents` and `desert-nomads` packs); the causeway over the delta to the Hmm bridge. No building on the sabkha.
- **Walls and gates**: a curtain round the upper city and the souq (about 1.4 x 1 km), the citadel its own enclosure.
  **Bab al-Jabal** faces NW (the salt road and the 28 km spur to Yuni's highway), **Bab al-Nahr** NE (the causeway), a
  postern S (the fan fields and the bands' summer track).

**Streets** on `core/city` steps 0-12: two avenues from the gates to the souq, main streets down the slope, side streets
and alleys (the tower-house quarters are dense: narrow alleys, no front courts); `core/space` for every overlap and
frontage query.

## 4. Census (15,000, the tune's; the blueprint's districts)

| District | People | Fabric |
|---|---:|---|
| The citadel and the Rock-Palace | 800 | rock palace, corner towers, guard barracks (`ds_jabal_house_mid` as quarters) |
| The upper quarter | 2,000 | rich tower-houses and stepped mansions, the *samsarah* |
| The souq, the funduqs, the wakala | 1,500 | souq rows (shops below, 2-3 households above), funduqs, wakala, hammam, mosque |
| The Train's yards | 1,700 | yards, pens, salt stores, the drivers' houses (`ds_vil_*` and `ds_mod_vil_*`) |
| The tower-house quarters | 8,500 | poor and middling tower-houses, weaver-dyers, bakers, smiths |
| The river quarter | 500 | `ds_vil_*` houses, tanners and dyers |
| **Total** | **15,000** | test band 14,000-16,000 |

A tower-house's people from its storeys and footprint (a household of 6 a floor-pair in a poor house; the census is
counted from the laid records, never set). The ring (9,500) and its thirty canal villages are not drawn in this pass:
they are the sim's and the hinterland's (`core/hamlet` `dasri`), later.

## 5. The Godot build

| Layer | Where |
|---|---|
| Ground | `settlements/jabal/tools/bake_ground.py` -> `godot/data/jabal/ground.json`, `near.bin` (4 m, +-2,400 m), `mid.bin` (32 m, +-9,600 m): the model's heights bicubic, the rise's pad terraces, **the levee** (an earth bank along the Brk Gbl's west bank with its spillway) and **the causeway** baked as earthworks, the rivers as ribbons (Esper's river), the sabkha's crust grid (Solta's) |
| Layout | `src/40-jb-city.js` (`JB_CITY.make`), `jb-load.js`, `bake_jabal.js` -> `godot/data/jabal/jabal-laid.json`; `test-jb-city.js` |
| Kits | the `dasri` subset pack (`godot/data/jabal/kits/dasri.glb`), and `tents` / `desert-nomads` for the market pitch |
| Scene | `godot/jabal.tscn`, `godot/jabal.gd` (extends `esper.gd`), `godot/jabal/jb_*.gd`: the walls and gates (section 6), the mosque, the birkas' water, the delta's date gardens, **the souq's stalls** (44 laid as `stall` extras in the open square, two rings clear of the avenues; each a timber frame, counter and canvas awning, its good on its floor as real cargo, `KratorItemCatalog.instantiate_cargo` at 60 % of what the floor holds) |
| Test | `godot/tests/jabal_test.gd` (headless): data present; ground sane; every laid lot a Dasri kit piece; census 14,000-16,000; no lot below -1,215 m; every lot clear of the levee and the rivers; the wall closed with its three gates; a walker through Bab al-Jabal to the souq; no Label3D |
| Shots | one batch: the city from the delta, the souq at eye level, Bab al-Jabal and the Train's yards, the citadel, the levee and the river quarter, dusk |

## 6. Owed by the kit, and the owner's call (asked 2026-12-21)

`kits/dasri` has **no wall, no mosque and no levee or causeway piece**. Default (section 7 records the answer): **native
Godot pieces in the Dasri dress**, built by GDScript in `godot/jabal/`: the curtain on Esper's wall module (`es_town.gd`
`build_wall`, dressed in the kit's mudbrick-over-basalt materials), `ds_jabal_bazaar_gate` as each gate and
`ds_jabal_call_tower` / `ds_jabal_corner_tower` as the towers; the mosque a native court and prayer hall with the call
tower as its minaret; the levee and causeway ground (section 5).

## 7. The owner's answers

**The owner, 2026-12-21: "Native Godot, Dasri dress"** (section 6's default): the curtain, gates and towers, the mosque
and the levee and causeway are built natively in Godot in the kit's materials, with the kit's `ds_jabal_bazaar_gate`,
`ds_jabal_call_tower` and `ds_jabal_corner_tower` where a piece exists.
