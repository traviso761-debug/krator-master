# The second draft: The undercroft, the quarters and what lies under the ninth vat (`under`, `quarters`, `deep`)

*Written by the maker of this part for whoever goes on with it. The bold numbers are the first critic's findings (`FIRST-REPORT.md`), the letters A to C their rank there, two-figure numbers in the text the standard views (`../views.json`), D1 to D13 what the drawings showed him.
Not for a critic's eyes before he has written his own report.*

For whoever goes on from here, with a real graphics card and without our memory. Everything named is in the repository, under `godot/` unless it says otherwise. The numbers of the findings are those of the first critic's report.

- **Views:** 77 to 97 of `black_ninth/views.json`. `python godot/black_ninth/tools/shoot.py views <folder> 77,78,83` draws them.
- **Places:** world coordinates in metres. A zone's own axes begin at under (0, −12, 0), quarters (−39, −5, 82), deep (0, −42, 0).
- **Black** = share of a picture under 12 of 255, and the largest black box in it: `python godot/sanctum/tools/dark.py <pictures>`. The rule: under 20 %, no box over 3 %. The cure is an edge of light or something paler behind, never more ambient light.
- **Which lamp lights this spot?** `godot/sanctum/tools/whose_light.py` (its first lines say how).

## 1. The white sun on the Guest: found, cured, proved

**What one saw.** In view 89, and in the game now and then for one frame: a white disc as wide as the Guest's eye, a black dot in its middle, somewhere among its thorns. It has been there since the creature's quality pass (ce2c994ec).

**Cause.** The glow at the root of the thorns, `krator/creature/nu_spine.gdshader`: `exp(-along * 15.0)`. The house draws four samples a pixel (`msaa_3d=2` in `project.godot`). Then a shader is also asked for points beside its triangle, and where a thorn is seen from its end that is far beside. There `along` (0 at the root, 1 at the tip) is under 0, the glow has no bound, and the bloom makes a sun of that one point.

**Cure.** What the corners of a triangle say is clamped in the fragment shader before it goes into `exp`, `pow` or `mix`: `along` in `nu_spine.gdshader` (that is the cure) and in `nu_hair.gdshader`; the four channels of `what`, and `lids`, in `nu_hide.gdshader`; `what` in `nu_tooth.gdshader`. Inside a triangle nothing changes. Three more shaders had a value of the same kind and are bounded too: `bn_cove.gdshader`, `bn_prints.gdshader` and the Sanctum's `sn_scan.gdshader`. Every other `exp` and `pow` in both houses' shaders was read and is bounded or is vertex code.

**Proof.** The Guest alone under its eight lamps, with the house's bloom, four samples a pixel, 640 x 360, from the same 260 places round it: before the cure **16 pictures with a white sun, after it 0**. A sun was counted by the black dot in its white disc, which no gloss has. Twenty of the looks were laid beside each other point by point: the 19 without a sun differ by at most 0.17 of 255 in the mean, so nothing else changed. The zone as a whole has not been drawn since.

**Ruled out**, each on four looks that had the sun: the lamps' gloss (specular 0: still 4 of 4), the lamps' strength (a tenth: still 4 of 4), a direction of no length in the hide (guarded first, and it changed nothing; the guard stays, it does no harm). One sample a pixel: 0 of 4.

**On a real card.** First the test. It puts the old line back, in memory only, and has to find suns; then it takes the file as it is and must find none:

```bash
python tools/harness.py lock --desc "black-ninth: white suns" --lane auto --stall 60 -- godot --path godot --resolution 640x360 --script res://black_ninth/tools/white_sun.gd
```

It is the measurement above, 260 looks twice, six minutes on a processor (`--looks=40` after a `--` is the short form, and finds the fault too). Then with your own eyes: walk once round the rim of the pit (view 88 stands on it) and stand on the platform (view 89) for a minute, eyes on the thorns' roots. If a white disc flashes all the same, set `msaa_3d=0` for a trial: if it is gone then, it is another value of the same family. Look through `krator/creature/*.gdshader` and `black_ninth/shaders/*.gdshader` for a varying that goes into `exp`, `pow` or `mix` without a clamp.

## 2. What was done, finding by finding

| Finding | What stands now | Where |
|---|---|---|
| **5** (A) the ninth vat gave itself away: from five metres one saw into it | From five metres it is full: a skin of black lies level with the floor, opaque beyond 4.7 m, gone at 2.9 m, and only for the eye: one walks through it. At two metres one sees two treads (about 30 of 255), a red carpet that begins at the sill and goes down nine treads, and the light of the stair's own lamps climbing the inside of the staves. The skin loses its gloss where one sees through it (the lamps mirrored in it were pale smears on the first treads). The stair has 131 steps; the residents walk it too (`vt.*` in `bn_sim_plan.gd`) | `bn_z_deep.gd` `_way_in` (lamp `VatsToo`), `shaders/bn_brim.gdshader`, `bn_z_under.gd` `_ninth` |
| **D1** (A) piers with nothing under them | Both eastern piers of the tower go down through the water to the rock as black masonry, battered. The southern (x 7.4 to 12.0, z 7.4 to 12.4) has an arch of 1.2 m for the walk along the wall; the northern (x 9.1 to 13.4, z −12.0 to −7.4) has none, because nobody walks there. A tide mark on both and on three walls | `bn_z_under.gd` `_piers`, `_tide`; `bn_vous.gd` `courses`, `quoins` |
| **2** the ring's empty place | A three-sided hole 32 cm a side with a worn bright rim. The crystal from the ninth storey, 30 cm a side and 1 m long, goes into it. The ring rests 20 s when that hole is at the platform | `bn_ancient.gd` `PRISM`, `HOLE`, `REST`, `socket` |
| **13** the Guest all at once | A carpet on two posts hangs across the mouth of the passage: first the colours and its shadow on the wall, then round the end two red points; the grin only from the platform. From the floor below its mouth is shut | `bn_z_deep.gd` `_screen`, `_live`; `krator/creature/nightmare_urchin.gd` `shut`, `teeth` |
| **14** the ring read as a banister | Platform 50 cm higher (`DECK` 5.67). Bone, with growth lines that close every 31 cm, brown only in a band where hands reach. A lamp on a crane's neck stands out over the ring | `bn_z_deep.gd` `_deck`; `shaders/bn_ancient.gdshader` |
| **22**, **D9** where one fell from | A red square on the water under the temple's trap, broken by the ripples; the shaft over it up to the hole; the hole itself mirrored in the water. Eight broad steps go down into the water before the quay, two of them dry; one sees three or four more under it, each darker than the last | `bn_z_under.gd` `_trap`, `_quay`; `shaders/bn_well.gdshader` |
| **23** arches | Cut stones: 9 to 13 tapered ones with joints of 1 cm, a keystone 7 to 10 cm proud, imposts. In the cistern, at the keeper's, in the store and in the forge | `bn_vous.gd` `ring`, `rib`, `jambs` |
| **26**, **D6** kitchen | A range with two stoke holes that light the floor, wood, water butts within 1.5 m, a churn that turns. A hatch to the chant hall, 1.05 m wide. A yard door barred from inside ("Lift the bar"), the ash hatch and a lantern beside it. A door of 1.2 m from the wash house straight into the chant hall | `bn_quarters_rooms.gd` `kitchen`, `_range`, `_hatch`, `_yard`, `wash` |
| **27**, **D13** forge | Halved by a wall on three arches: before it the fire, behind it the coal and the caltrops. Anvil 1.3 m from the fire, trough and tongs within a metre, nine bays of racks, the ninth empty. The court's grating over the hearth, with a pair of boots on it; a little of the fire climbs out round the pipe at the bell's crown and gives the beams an edge. In the north-west end the ninth bell stands in its clay ("Knock on it"), and on two beams along the wall the eight that cracked | `bn_under_rooms.gd` `forge`, `_hearth` (lamp `BellCrown`), `_casting`, `_cracked`, `_racks` |
| **D13** store | Eight bays between ribs, a paper lantern by the southern door. The powder's bay stays dark on purpose: the label No. 432 says there is no lamp in it, and why | `bn_under_rooms.gd` `store` |
| **29** chant hall | Haze gone (fog 6.0 → 2.4). The great drum at the southern end, two rows of four mats a side, the ninth mat facing them. The northern end is the one pale wall in the hall, lit from behind the ninth cloth, so that the black one is seen for what it hides | `bn_z_quarters.gd` `_chant`, `_drum` |
| **30**, **D13** cells | 2.4 x 3.2 m. In the first one somebody began to scratch a line into the wall, in the house's script, and it breaks off; the lamp on the floor gives every scratch its shadow | `bn_under_rooms.gd` `charity`, `_first`; `shaders/bn_scratch.gdshader` |
| **33** light with no reason | 81: the sheet's glow is gone. 96: the lamp over the dumplings has a soft rim. 97: the stove's lamp a quarter of what it was, and higher | |
| **36** (90) the pool | A true mirror, only while one stands within 12.6 m of the pit's middle (it draws the room a second time) | `bn_z_deep.gd` `_water`; `bn_glass.gd` `hang`; `shaders/bn_pool.gdshader` |
| **40** (79) | A wick every six metres, in a niche at the height of a shin | `bn_under_rooms.gd` `charity` |
| **41** (80) wheels in charcoal | Whole: eight straight spokes to the rim in all six | `tools/make_wheels.py`; `shaders/bn_hand.gdshader` `whole` |
| **49** (92) | Nine wicks in a gutter under the nine coats; the wall takes its light from them. The coats are as they were | `bn_z_deep.gd` `_gutter`, `_wicks`; `shaders/bn_wicks.gdshader` |
| **50** (84) vats | 30 cm of shade at the foot of each vat, no dye brighter than its lamp | `bn_beds.gd` `vat`, `shade`; `shaders/bn_stain.gdshader` |
| **51** plaster, **52** wall carpets | Plaster of 80, 83, 92 hushed. Carpets: a nail every 40 cm, 4 cm of sag, a hem on the tread | `bn_beds.gd` `calm`; `bn_z_deep.gd` `_quiet` |
| **59** two who sit and hum | Hips on the seat at 45 cm, five postures; the two stools stand apart | `bn_sim_bodies.gd` `SITS["hum"]`; `bn_sim_plan.gd` |
| **17** (84, 83) | 1.2 m free from every door to where it leads: the post before the vats' gallery is a cleat in the wall now | `bn_z_under.gd` `_vats`, `_lane` |
| choice **87** | The one ice-white thread ends at a small bell. "Ring it" | `bn_z_deep.gd` `_threads` |

Left alone on purpose: the half wheel in the cistern that its own reflection makes whole (77: that water must stay still), the Comb (94), the nine coats (92).

## 3. Black

"House" = drawn in the whole house in the new bounced light, 800 x 450, on a processor. "Alone" = the zone by itself in the true renderer, without its neighbours.

| View | first draft: black % / largest hole % | now | drawn |
|---|---|---|---|
| 77 where one falls | 23.4 / 1.9 | 17.0 / 1.9 | house |
| 78 cistern | 26.9 / 5.9 | 13.9 / 1.6 | house |
| 79 cells | 19.6 / 3.4 | 2.0 / 0.4 | house |
| 80 a cell | 0.6 / 0.0 | 3.8 / 0.8 | house |
| 81 the keeper | 8.1 / 0.7 | 7.9 / 0.2 | house |
| 82 store | 10.8 / 3.0 | 8.3 / 2.6 | house |
| 83 forge | 18.4 / 4.3 | 14.5 / 2.3 | alone (house, before the lamp at the bell's crown: 19.9 / 3.3) |
| 84 vats | 36.0 / 12.1 | 2.6 / 0.3 | house |
| 85 vats from the gallery | 35.3 / 3.4 | 15.6 / 0.4 | house |
| 86 ninth vat | 24.0 / 4.0 | 8.0 / 1.4 | house, before the last change of its lamp and its skin |
| 87 the carpeted passage | 0.0 / 0.0 | 0.2 / 0.0 | house |
| 88 the Guest from the floor | 6.7 / 0.9 | 17.2 / 1.6 | alone (house, old bounced light: 13.4 / 1.5) |
| 89 the Guest from the platform | 17.5 / 5.7 | 16.9 / **5.0** | alone |
| 90 pit | 6.5 / 1.4 | 8.6 / **3.1** | alone, where the pool has no mirror: judge it in the house |
| 91 the empty hole | 5.9 / 0.5 | 6.0 / 0.5 | alone |
| 92 the nine coats | 20.9 / 4.4 | 5.7 / 0.6 | alone |
| 93 chant hall | 2.6 / 0.5 | 4.7 / 0.6 | house |
| 96 kitchen | 0.4 / 0.0 | 0.1 / 0.0 | house |
| 97 wash house | 3.6 / 0.2 | 3.0 / 0.1 | house |

No room became too bright in the new light. Only `VatsToo` was lowered (7 → 5). In 79 the floor of the first bays is a third darker than before (59 → 38 of 255): the old light had come through the cells' walls, what is there now is the wicks' own.

## 4. Built, but not yet seen in the whole house

Standard views 84b, 86b, 88, 89, 90, 91, 92 and 94b, and the last changes of 83 and 86. What each has to show:

- **83**: beams, chains and boards round the grating over the hood have an edge of firelight; the sky in the grating stays blue; no white spot at the bell's crown.
- **84b**: hands of dye on both walls of the dyers' lane, no two alike.
- **86**: two or three treads and the red carpet. Measure the first three treads: about 28, 41 and 27 of 255 are reckoned. Over 50: `VatsToo` down. Under 20: up. No pale smears on them.
- **86b**: the stair inside the staves, a wick at every turn, the staves lit from inside.
- **88**: the Guest's mouth is **shut** from the floor. (Alone it grins there, because nobody stands in the room.)
- **89**: the empty hole in the ring before one, the Guest behind it, grinning. The cave's roof along the upper rim is still black (see 6.1).
- **90**: the pool mirrors the Guest from below. Without the mirror it is plain black: then `Glass.hang` did not wake.
- **91**: the three-sided hole with its worn bright rim in the crane lamp's light.
- **92**: nine wicks, their light on the white wall, eight black coats and the ninth.
- **94b**: eight black cloaks and a pale one on nine pegs, the bench, the lantern. Seen only in a rough sketch so far.
- **Scenes with people** (`scenes.json`): `two_who_hum`, `two_who_hum_from_afar`, `feast`, `singing`, `comb_asleep`, `dyeing_day_at_the_vats`. Nobody has seen the two watchmen on their stools since they got their robes: hips on the seat, feet on the floor, not the same man twice.

Never drawn at all in the whole house. The lines have the form of `views.json` (append them for one round, then take them out):

```json
{"name": "e01_first_step", "zone": "deep", "eye": [-17.6, -40.3, 8.75], "at": [-8.0, -39.6, 2.6], "fov": 74, "do": ["day=183"]},
{"name": "e02_mouth", "zone": "deep", "eye": [-14.7, -40.35, 6.85], "at": [-9.0, -39.6, 5.4], "fov": 78, "do": ["day=183"]},
{"name": "e03_round_the_end", "zone": "deep", "eye": [-11.3, -40.35, 8.2], "at": [0.0, -38.4, 0.6], "fov": 78, "do": ["day=183"]},
{"name": "e04_screen_from_behind", "zone": "deep", "eye": [-6.4, -40.35, 9.3], "at": [-13.0, -39.8, 5.2], "fov": 74, "do": ["day=183"]},
{"name": "e05_brim_5m", "zone": "under", "eye": [-32.4, -10.35, 20.2], "at": [-37.7, -11.4, 23.3], "fov": 62, "hour": 1.0, "do": ["day=183"]},
{"name": "e07_bell", "zone": "deep", "eye": [-29.6, -34.6, 19.6], "at": [-28.0, -34.7, 17.8], "fov": 60, "do": ["day=183"]},
{"name": "e08_piers_from_the_water", "zone": "under", "eye": [6.6, -10.5, -2.0], "at": [10.2, -9.4, -9.4], "fov": 76, "hour": 20.5},
{"name": "e10_from_the_jettys_end", "zone": "under", "eye": [5.2, -10.34, 9.9], "at": [-0.4, -10.6, 7.8], "fov": 84, "hour": 20.5},
{"name": "z2_through_the_arch", "zone": "under", "eye": [-22.6, -10.36, 76.4], "at": [-26.6, -11.3, 79.4], "fov": 82, "hour": 14.0},
{"name": "z4_the_mould", "zone": "under", "eye": [-26.3, -10.36, 80.7], "at": [-24.7, -11.0, 78.2], "fov": 82, "hour": 14.0},
{"name": "z8_store_south", "zone": "under", "eye": [17, -10.36, 69.4], "at": [16.4, -10.4, 62], "fov": 84, "hour": 14.0}
```

What they are for: e01 to e04 the carpet across the passage (from the first step nothing of the Guest but its shadow on the wall; round the end first two red points); e05 the ninth vat from five metres, full like the eight others; e07 the bell at the end of the ice-white thread; e08 and e10 the piers and the steps under water; z2 and z4 the casting pit; z8 the store's dark end.

## 5. Tried, and not good

- **The ninth vat's skin opaque up to two metres:** nobody finds the way. Clear from five: it gives itself away. 2.9 and 4.7 m are the two numbers.
- **`VatsToo` at 7.0:** treads at 32, 45 and 30 of 255. One sees a stair before one sees a vat.
- **A stronger lamp under the forge's grating:** its paper went white and the sky was gone. The lamp stays weak, and the paper takes no light from below (`skin` in `bn_z_under.gd`, `materials`).
- **A dark foot under the vats by colour alone:** it looked pale, because the gloss and the floor under it still shone. `bn_stain` takes both away.
- **A true mirror for the cistern** (`Glass.hang`): it draws the zone a second time, and the half wheel needs exactly the water it has. `bn_well.gdshader` reckons the hole and the steps instead.
- **A hatch of 1.5 m in the kitchen, as the critic asked:** between the second hanging and the gong no more than 1.05 m fits.
- **Moving a box of the bounced light:** never needed. Every change of a zone's meshes, or of a stuff's `gi` colour, bakes all boxes of that zone anew.

## 6. What I would do next, and with which numbers

1. **89, the cave's roof** (5.0 %, columns 248 to 686, the upper 41 rows of 800 x 450). No lamp at all reaches the rock there. In `bn_z_deep.gd`, at the end of `_light(z)`:
   `z.call("spot", W(0, 8.6, 0), W(-1.0, 17.0, -5.0), Color(0.80, 0.72, 1.0), 1.0, 26.0, 78.0, {"att": 0.6, "edge": 0.6, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "Roof"})`
   In a sketch an energy of 2.0 brought the rim from 51 % black to 6 %, at a mean of 45 of 255: too light for a cave. Begin with 1.0. It is the ring's own spill, upward.
2. **Speed.** Heaviest views: 82 with 2,536 draw calls and 6.3 million triangles, 81 with 2,056 and 5.6, 79 with 2,485 and 5.3, 93 with 2,297 and 4.1. Nothing was ever measured on a card. If 82 is slow: the ribs' stones (`bn_vous.gd`) first, then the goods in the bays.
3. **77, 78:** 17 and 14 % black. Every hole has an edge, so I left it; if a cellar at night is too dark on a good screen, the lamp to raise is the quay's, not the ambient light.
4. **By day:** all standard views of these zones stand at 1.0, 20.4 or 20.5 h. By day only the forge and the store have been looked at, and only alone (14.0 h).

## 7. Accepted, and why

- **82** (2.6 %): the powder's bay has no lamp. No. 432 says so.
- **83** (2.3 %): the trough's shadow at the right rim.
- **81**: the pale rectangle is the passage's lamp through the openwork door.
- **Reach test**: one edge fails when `dojo` is not loaded: (28.2, −5.0, 78.5), the way into it.
- **`coplanar.py`**: under 18 pairs (largest 0.6 m2, tarred posts), quarters 10 (largest 1.0 m2, a lantern's ribs), deep none. **`inside_out.py`**: 21 kinds of open pieces, looked at one by one, on purpose. **`trespass.py`**: the sky's domes, the black skin in the ninth vat (on purpose), pairs of one hand's breadth where wedge and pale, comb and lane meet.
- `core/materials/library/sky.moon.week/albedo.jpg` may be a Git LFS pointer in a lean checkout; Godot then says "Error 16". `git lfs pull` brings it. No fault of the house.

## 8. Tests

All after the last change of geometry or light; after that only shaders changed. Every run goes through a lane:
`python tools/harness.py lock --desc "<what>" --lane auto --stall 60 -- godot --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tests/black_ninth_walk_test.gd -- <these>`

| these | result |
|---|---|
| `--part=reach --in=under,quarters,deep --zones=under,quarters,deep,court,kora,shell,gorge` | 21 passed, 1 failed (above) |
| `--part=things --in=under,quarters,deep --zones=under,quarters,deep` | 14 of 14 |
| `--part=names --in=under,quarters,deep --zones=under,quarters,deep` | 6 of 6 |
| `--part=walk --zones=quarters --from=wash` | passed |
| `--part=walk --zones=under,court --from=charity` | passed |
| `--part=walk --zones=under,deep,gorge --from=deep` | passed, all 131 steps |

`python godot/black_ninth/tools/check.py <folder> reach things names walk` runs the same for the whole house; that I did not do after my last change.

## 9. Places others need

- Yard door of the kitchen: west wall, inner face at x −58.0, wall 0.4 thick, z 79.8 to 81.2, y −4.7 to −2.6. Ash hatch: same wall, z 78.34 to 78.96, y −4.48 to −3.88.
- Door from the wash house to the chant hall: (−46.7, −4.7, 65.2), 1.2 m.
- The crystal: `bn_ancient.gd` `PRISM` (0.173, 0.50), used by `bn_z_s9.gd` too. Change both ends or neither.
- The red square on the water belongs under the temple's trap: one lands at under (4.6, 0.02, 10.4).

## 10. Files

New: `black_ninth/bn_vous.gd`; `black_ninth/tools/white_sun.gd`; `black_ninth/shaders/bn_brim.gdshader`, `bn_wicks.gdshader`, `bn_scratch.gdshader`.
Changed, only these zones: `bn_ancient.gd`, `bn_beds.gd`, `bn_z_under.gd`, `bn_under_rooms.gd`, `bn_z_deep.gd`, `bn_z_quarters.gd`, `bn_quarters_rooms.gd`; `shaders/bn_ancient.gdshader`, `bn_thread.gdshader`, `bn_well.gdshader`, `bn_stain.gdshader`; `tools/make_wheels.py`, `tex/wheels.png`.
Changed, shared: `bn_plan.gd` (one line of `LINKS`), `bn_sim_plan.gd` (nodes of the new door, spots of the stools and of whoever fetches water), `bn_sim_bodies.gd` (`SITS["hum"]`), `bn_glass.gd` (option `when`), `shaders/bn_hand.gdshader` (`whole`), `krator/creature/nightmare_urchin.gd` (`shut`, `teeth`), `krator/creature/nu_spine.gdshader`, `nu_hide.gdshader`, `nu_tooth.gdshader`, `nu_hair.gdshader` (the white sun), `black_ninth.gd` (`do_low`), `views.json` (80, 81, 83, 86, 89, 91, 93, 96), `things.json` (outlines of these zones), `tests/black_ninth_walk_test.gd` (stretch `wash`).
