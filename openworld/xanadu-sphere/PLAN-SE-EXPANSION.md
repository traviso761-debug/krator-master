# Greater Xanadu: the SE expansion (the Bowl, the SE outer wall, the Stalker range and gate)

*2026-12-21, session 1 of the owner's Greater Xanadu wave (branch `claude/gx-bowl-se-00be0a`). Godot only (the owner, 2026-12-15).*

Greater Xanadu's drawn open world (`godot/xanadu_open.gd --drawn`, data `godot/data/xanadu-drawn/`) now runs south-east past
the Catch into the Bowl, along the SE outer wall and over the Stalker range to the Stalker Gate. This page says how the ground
is made, what of the old Catch/Bowl pages runs in it, and **where the settlement pins go** for the sessions that place towns.

## 1. The ground

- **Where.** The scale model's regions (`tools/scale-model/model/src/51-region-store.js`): `the bowl`, `SE outer wall`,
  `stalker range`, `Stalker Gate`, `Stalker Peaks`; drawn boxes (km, frame below) bowl x -230.5..-194.9 z -115.7..-100.2,
  SE outer wall -221.4..-184.6, -105.4..-83.4, stalker range -200.4..-172.5, -103.4..-69.3, Stalker Gate -187..-164.4,
  -109.8..-75.6. The Catch was already Greater Xanadu's (`xa_twins_sites.gd`).
- **The bake.** `openworld/xanadu-sphere/tools/bake_se_expansion.py` (from the SE basins session's `bake_se_drawn.py`): the
  same frame and heights as `bake_drawn_ground.py` (drawn metres east and south of 5.1 px 960,1540; height version c), 16 km
  tiles of 16 m cells, the 14 tiles i -15..-11, j -8..-5 that Greater Xanadu's 12-09 bake does not have. The X1 real bake
  ends at real z -350 km, so the real ground here is `XG.Land.raw` (the scale model bicubic with its relief) at 160 m.
  Lithology in Greater Xanadu's five classes (its one `litho_palette`). Output `godot/data/xanadu-drawn-se/` (git-ignored).
- **One level a lake.** A scale-model water with more than one level (15 of 417 here, like the Old Ice-Bowl) takes its
  **lowest** level, as the SE basins session does; a lake row over dry ground is dropped (29 of 1404).
- **Seams.** New tiles meet each other at their mean; a new tile meets Greater Xanadu's tile one-sided (Greater Xanadu's
  ground is never moved), feathered over a width set by the step (4 % grade, 1.5 to 8 km). Stitch passes alternate up to
  four rounds for the corner tiles. Each tile breaches its pits toward its own edge, so two tiles can each cut a cell-wide
  gully along their shared edge (one was 93 m deep): `_relax_seams` blurs the band of 6 cells each side across such a notch
  (held off the tiles' last 8 cells, which the stitch rounds then meet again). Greater Xanadu's seams: worst 0.27 m over its
  own step; the expansion's own: within 1 m plus a quarter of the ground's step (steep slopes).
- **The merge.** `bake_se_expansion.py --merge` copies the tiles into `godot/data/xanadu-drawn/tiles` (temp name and
  replace: the folder can be hard links shared with other checkouts) and adds them, the lakes (`gxse.lake.*`), rivers
  (`gxse.river.*`) and `se_expansion` (tiles, regions, pins, water rule) to its `index.json`. It is idempotent, and
  `bake_drawn_ground.py` runs it after a full re-bake of Greater Xanadu (and its terraces pass skips the expansion's tiles).
  Water on a tile another expansion has taken over (the High Rift has (-11,-5)) stays in this bake's own folder. The natural land
  (`bake_natural_land.py`, PLAN-TERRAIN-ROLLOUT.md T4b) comes off before this bake and is made again after it.
- **Commands.** `python openworld/xanadu-sphere/tools/bake_se_expansion.py` (bake, stitch, index, merge; about 15 min),
  `--tiles=a:b`, `--index-only` (pins or lakes changed: about 30 s), `--merge`, `--check` (48 checks, each with a negative).

## 2. The look

- **Ground.** `es_ground.gdshader` gains `desert_arid` (Greater Xanadu sets 1; `--no-desert-arid` off): the existing desert
  variety (pavement, drift, ruddy) rises as the climate's rain falls from 420 to 160 mm, so the Bowl's floor and the dry
  wall read as desert and the wet Erewhon side does not change. Default 0 keeps every other scene as it was.
- **Rock.** The stations' near felsenmeer and talus (`sw_mountain_relief.gd`), seated by its own rule (lowest corner of the
  footprint, sunk 22 % of the height) and tested (none floating). Between the stations the licensed rock packs
  (`KRockStream`, `krator/rocks`: erratics on cold flats, meadow scatter, talus, tors) draw where the licensed submodule is
  checked out (2026-12-22: 245 round the Gatehouse, 217 erratics and 28 meadow rocks, none floating); without it they stay idle.
- **Wildflowers** (off by default elsewhere, the owner 12-16): masked meadows round the SE outer wall's five tarns, the
  Stalker Gate's Vapora and north col and the Bowl's steppe (`xa_flora.gd` `_se_meadows`, 1.1 km discs;
  `KRATOR_SE_WILDFLOWERS=0` off), where the biome plans put grass and water. Over the rest of the expansion's box (its
  pins, 2 km out) the flowers follow the climate (`se_flower_w`, 2026-12-22): none under 420 mm (where the ground still
  reads as desert: the erg, the dry wall, the Gatehouse's steppe), the full drift from 750 mm (the Bowl's savanna round
  Mantis), thinned on frozen fell-field, under forest and on crags. The rest of Greater Xanadu keeps the owner's off.

## 3. What of the Catch/Bowl pages runs here (CLAUDE.md rule 8: the stations' own builders, in place)

`godot/xanadu/xa_bowl_se_sites.gd` runs the biome testbed's own builder (`catch_twins_bowl/bc_region_look.gd`
`apply_station`) for 17 stations, on the region's ground (a sampler over `height_at` and the lakes):
the Bowl's six (`bowl-sedesert`: bowl, erg-kaluts, jabal-solta, mantis, parabola-apron, steppe), the SE outer wall's seven
(`seouterwall`: babalhawa, crest, gatetarn, ambertarn, mirrorscarp, jadecrest, coppertarn) and the Stalker Gate's four
(`stalker-gate`: vapora, gatehouse, north-col, defiles). Each keeps its set pieces, cargo stages, vernacular compounds,
hero rigs, flora, fauna and near boulders, seated on the drawn ground. One builder sets pieces at a fixed page height
(jadecrest's karst shore terrace, 1.25 m): its terrace is laid into the drawn ground (`SHELVES`, flat within 70 m, eased out
to 170 m, at the drawn ground's mean) and its look stands that much up, as the Twins' page grounds do. Three Bowl stations
shared one page site (and two Parabola ones): their pins are spread onto their own ground (erg-kaluts on the erg NW of the
soda lake, jabal-solta on the dry bench west of Solta, steppe above the apron). `--no-bowl-se-sites` turns them off,
`--bowl-se-only=<kit>:<sid>,...` builds a few.

**Dropped, and why:**
- the stations' **mid and far massifs** (cordilleran ranges, the far peak ring): page skyline stand-ins; the open world's
  own ground is the range (`SwMountainRelief.near_only`). With them went what is draped on them, 2026-12-25 (`HUNG`): the falls of the
  Gate-Bell tarn, jadecrest and the copper tarn, which had stayed and lay 31 to 84 m under the drawn slopes, and the Gate-Bell tarn's own
  pond, a disc standing out of the slope beside the drawn tarn. That tarn is the bake's lake now, and its water has its own shore
  (PLAN-TERRAIN-ROLLOUT.md T4b).
- the Catch page's **Stalkers under the sand** (`biomes/catch/src/80-host-stalkers.js`): the station builders keep the lore
  rule (Catch and the Gate are caravan country, no Stalker in sight). The Stalkers' models are `godot/data/mechs/stalker_rigs.glb`;
  they belong with Hub 01 (pin below), the settlement session's to place.
- `sedesert`'s `oasis` and `abyss-cataract` stations: their site is the High Desert, north of this expansion.
- the old pages' horizons, skies and HUDs: the open world has its own.

The Catch's HTML build is marked superseded (`biomes/catch/README.md`, `INDEX.md`); it is kept and still built.

## 4. The pins (`openworld/xanadu-sphere/se-expansion-pins.json`)

The one file of pins for the expansion, in scale-model 5.1 px; the bake writes each one's drawn point into the index
(`se_expansion.pins`). Scene x, z = drawn minus the Erewhon seat (-238000, -64200). Ground is the drawn height at the pin.
**Sessions add or move pins here, then run `bake_se_expansion.py --index-only`** (about 30 s, no tiles touched); keep the
key form `<kind>:<id>` and the `session` field. The pins from `openworld/north-basin/source/settlements.json` (towns),
`core/region/data/stalker-tune.js` (the trail stations) and the bandit file (camps).


#### settlement 

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Who places it |
|---|---|---|---|---|---|
| `settlement:s0zgu7u6yb` | Solta | 1168, 1124 | 34122, -42800 | -620 | place-existing |
| `settlement:sa5o6dvjdv` | Jabal | 1225, 1149 | 40029, -40096 | -674 | gx-new-settlements |
| `settlement:sbabalhawa01` | Bab al-Hawa | 1027, 1258 | 19909, -29494 | 416 | place-existing |
| `settlement:scyeauyek7` | Parabola | 970, 1186 | 13624, -37035 | -19 | place-existing |
| `settlement:skz25tuq0w` | Eidolon | 1016, 1058 | 18191, -49848 | 69 | gx-new-settlements |
| `settlement:slw9dufqfs` | Mantis | 1113, 1164 | 28555, -38857 | -622 | place-existing |
| `settlement:sodpa02bfv` | Hub 01 | 1344, 1409 | 52549, -12832 | 567 | place-existing |
| `settlement:sq11desertw7` | Esper | 1037, 1085 | 20441, -47083 | -234 | place-existing |
| `settlement:sz85a8i5js` | Ranger HQ | 1420, 1242 | 59971, -30116 | 39 | place-existing |

#### bandit-camp 

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Who places it |
|---|---|---|---|---|---|
| `camp:BF-05.qaht` | the Bani Qaht (BF-05 sub-camp) | 1040.9, 1080.4 | 20839, -47539 | -170 | place-existing |

#### trail-station 

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Who places it |
|---|---|---|---|---|---|
| `trail-station:gate.e1` | The High Wayhouse | 1462, 1231 | 64182, -31192 | 229 | place-existing |
| `trail-station:gate.ne1` | Wayhouse NE1 | 1504, 1225 | 68397, -31756 | 127 | place-existing |
| `trail-station:gate.ne2` | The Loom Wayhouse | 1509, 1185 | 68848, -35866 | 111 | place-existing |
| `trail-station:gate.se1` | Wayhouse SE1 | 1505, 1270 | 68550, -27114 | 81 | place-existing |
| `trail-station:gate.se2` | The Slabfield Wayhouse | 1509, 1313 | 68996, -22667 | 76 | place-existing |
| `trail-station:gate.w1` | Wayhouse 1 | 1402, 1200 | 58092, -34480 | 20 | place-existing |
| `trail-station:gate.w2` | Wayhouse 2 | 1389, 1167 | 56723, -37902 | 20 | place-existing |
| `trail-station:gate.w3` | Wayhouse 3 | 1372, 1129 | 54935, -41838 | 5 | place-existing |
| `trail-station:gate.w4` | Wayhouse 4 | 1344, 1099 | 52039, -44967 | 6 | place-existing |
| `trail-station:gate.w5` | Wayhouse 5 | 1303, 1090 | 47853, -45969 | -3 | place-existing |

#### station 

| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Who places it |
|---|---|---|---|---|---|
| `station:bowl-sedesert:bowl` | bowl-sedesert / bowl | 1138.08, 1156.16 | 31125, -39588 | -641 | built here |
| `station:bowl-sedesert:erg-kaluts` | bowl-sedesert / erg-kaluts | 1098, 1124 | 26890, -42981 | -618 | built here |
| `station:bowl-sedesert:jabal-solta` | bowl-sedesert / jabal-solta | 1161, 1150 | 33470, -40157 | -644 | built here |
| `station:bowl-sedesert:mantis` | bowl-sedesert / mantis | 1109.44, 1160.34 | 28176, -39241 | -658 | built here |
| `station:bowl-sedesert:parabola-apron` | bowl-sedesert / parabola-apron | 1071.72, 1019.9 | 23927, -53586 | 405 | built here |
| `station:bowl-sedesert:steppe` | bowl-sedesert / steppe | 1058, 1004 | 22473, -55214 | 399 | built here |
| `station:seouterwall:ambertarn` | seouterwall / ambertarn | 1064.06, 1271.86 | 23841, -27908 | 477 | built here |
| `station:seouterwall:babalhawa` | seouterwall / babalhawa | 1027.5, 1256 | 19953, -29698 | 410 | built here |
| `station:seouterwall:coppertarn` | seouterwall / coppertarn | 1287.97, 1183.84 | 46524, -36364 | 452 | built here |
| `station:seouterwall:crest` | seouterwall / crest | 1027.38, 1255.55 | 19939, -29745 | 410 | built here |
| `station:seouterwall:gatetarn` | seouterwall / gatetarn | 1014.32, 1234.34 | 18480, -31975 | 422 | built here |
| `station:seouterwall:jadecrest` | seouterwall / jadecrest | 1207.99, 1253.79 | 38563, -29315 | 576 | built here |
| `station:seouterwall:mirrorscarp` | seouterwall / mirrorscarp | 1134.06, 1218.24 | 30894, -33217 | 519 | built here |
| `station:stalker-gate:defiles` | stalker-gate / defiles | 1436, 1324 | 61686, -21602 | 704 | built here |
| `station:stalker-gate:gatehouse` | stalker-gate / gatehouse | 1440, 1226 | 61961, -31739 | 261 | built here |
| `station:stalker-gate:north-col` | stalker-gate / north-col | 1444, 1146 | 62242, -39969 | 145 | built here |
| `station:stalker-gate:vapora` | stalker-gate / vapora | 1424, 1238 | 60368, -30523 | 21 | built here |

### Notes for the sessions

- **Placing existing settlements, camps and trail stations** (Mount Esper, Mantis, Hub 01, the ranger HQ, Solta, Parabola,
  Bab al-Hawa, the Bani Qaht, the Gate's ten wayhouses): use the pins above. Mantis's pin is 0.5 km from the Bowl's `mantis`
  station, which builds four compounds of its own: put the town round them or ask to drop the station's compounds. Bab
  al-Hawa sits on the `babalhawa` and `crest` stations (both the wall's pass): the town is the pass's, the stations its
  approach. Ranger HQ and Vapora are 0.6 km apart. Mount Esper's town (`settlements/esper`) is already its own Godot scene:
  the pin is where it goes in this world. Hub 01 is on the Stalker Peaks' high ground (567 m drawn).
- **`claude/gx-new-settlements-a899ee`** (Jabal, Eidolon, Ruinsgate): Jabal and Eidolon are pinned; **Ruinsgate has no pin
  yet**: add it to the pins file (`settlement:<id>`, `session: gx-new-settlements`) and run `--index-only`.
- **The westward session** (the Rift, the Labyrinth, the Copper Glacier, Firebliss): copy this pattern (a bake of its own
  tiles, `--merge` into the shared index, its own key prefix, its own `<region>_expansion` block); never re-bake or move
  Greater Xanadu's or this expansion's tiles, and let the seam stitch feather into the new tiles only. Two merges are
  independent as long as their tile sets do not overlap: check `index.json` `tiles` first.
- **The SE basins session** (`claude/se-basin-ricochet-9a4e30`) bakes the basins east of here into its own region; this
  bake takes its one-level-a-lake rule and its land function, so the two agree where they meet.

**A page's fixed height is not the drawn world's.** Lake Vapora's builder set its sinter shore, terrace and steam at 1,910 m, its page's lake,
and in the open world they hung 1.8 km over the lake. Where `near_only` is set they lie on the ground (2026-12-25). A builder that names a height
either takes it from the sampler or gets its shelf laid (`SHELVES`, jadecrest).

## 5. Known issues (the RTX shots of 2026-12-21: the Bowl from the wall, Mantis, the erg, the wall from the Bowl, the
## Godsgate, jadecrest, ambertarn, the Gate's gatehouse and Vapora, the north col)

- **The steppe (fixed 2026-12-21).** `xa_flora.gd` `zones` made a cell arid only above 10.5 deg C, so the wall's and the
  Gate's cool dry ground (4-11 deg C, 80-400 mm) was planted as hill woodland with succulents and palms. Now by rain alone
  (`STEPPE_MM`, 540 to 300 mm, Koppen's BS) the vale's, the forest's and the dry pass's trees thin to 12 %; under 18 deg C
  (`cold_steppe`, BSk) the hot-country plants (`HOT_DRY`) go, a quarter of them standing as the agate pine, the hot-arid
  enrichment and the halophyte coral do not grow, and the floor takes cushions and garrigue tufts. The sward thins with the
  rain (`xa_sampler.gd` `grass_cell_dens`, 560 to 280 mm, to 22 %, which `biome_testbed_grass.gd` draws as tussocks round the
  moisture) and cures to straw. **This moves every Greater Xanadu region with less than 540 mm**, not only the SE: the
  Twins/Catch side's dry ground thins too (it stays hot desert over 18 deg C). The Bowl's floor (912 mm) is unchanged.
  `KRATOR_XA_STEPPE=0` turns it off. **The treeline**: where the climate's alpine weight is over 0.35 the country's own trees
  give way (jadecrest at -7 deg C, a treeless station, drew palms by its tarn); the belts and krummholz stand.
- **The rock faces (eased 2026-12-21).** The bake's lithology is on a 1 km climate grid whose slopes never reach its
  dark-face class, so every face took the pale weathered tuff. `es_ground.gdshader` now lays desert varnish on the faces
  (`desert_varnish`, `desert_varnish_k`: dark streaks down the face) by `desert_arid`'s own dryness, so a wet region's faces
  are unchanged. The streaks are laid on the fixed world axes, blended by the normal (a tangent taken from the pixel's own
  normal, with `v_w` kilometres from the origin, drew wood-grain swirls in the first RTX shot). Still no ledges or blocks:
  the licensed rock packs (`KRockStream`) are not checked out on this machine.
- **Ambertarn (eased 2026-12-21).** The "disc" was not the bake's lift: it was the station's own six rimstone terraces
  (`sw_mountain_relief.gd`), 4.2 m cylinders seated on their lowest corner, which on the open world's steeper ground stood
  as sheer-sided discs. On a region sampler (one with `slope_deg`) they now sit on the mean of their rim, 0.6 m down, with
  a 6.5 m batter; the page is unchanged. In the RTX shot the pale upper terrace no longer floats, but the big lower tier
  still reads as a flat pale disc with a steep lip over the tarn: rimstone pools are flat-topped, so what is left is the
  tier's size and its plain top. Each tier now holds a shallow pool of the tarn's water inside a raised sinter lip
  (2026-12-22), so the tiers read as rimstone pools, not discs.
- **Jadecrest's sward** thins with the rain like the rest of the dry country (its tarn meadow keeps its flowers); the
  shot shows the ground's own rock and path texture through it where the blades were dense before.
- The Bowl's floor near the soda lake reads green (Mantis's pocket: PLAN-BOWL.md's savanna, 1,000-1,550 mm, as designed);
  the erg and the floor further out read as steppe, not the BWh of the plan's 74 %.
- **The quality pass (RTX shots of 2026-12-22).** Rocks: the Gatehouse's rise and the Bowl take erratics and meadow rocks;
  the wall's dry slope (13) a scatter of small ones, no tors or talus in view. Still open: the north col's foreground (10) is a
  large blurred green patch of the ground (there before the pass; not the flowers or the rocks); a few hot-coloured bushes
  (purple, orange) remain round the Gatehouse (a town's or a station's own planting, at most 2 % of its trees); the far
  field of the wildflowers (`wildflower_far.gdshader`) draws a dense drift as a solid sheet at range by the owner's
  12-17 ask, which on the open Bowl reads as hard-edged coloured rectangles at 300-600 m (the reshoot with the climate weight
  smoothed is the same, so it is the far shader's square stipple cells, a change for the wildflowers' owner, not this pass).
  **The open issues' round (2026-12-22/23).** The north col's green patch is Gate Tarn (`gxse.lake.-11.-7.*`, `-12.-7.*`),
  shallow clear water over a bed the ground drew as meadow: `es_ground.gdshader`'s `bed_silt` now draws silt and gravel
  where the bake's wet field is full (GX on, `--no-bed-silt` off); shot 10 reads a stony bed, and Lake Erehwon's shore (14)
  is unchanged. The far wildflower field: patches jittered in their cells (`krator/wildflowers/wildflowers.gd`), the far
  shader's thinning on smooth value noise, not square hash cells, and a dense drift's rim lobed at range
  (`shaders/wildflower_far.gdshader`); far drifts now read ragged, still flat streaks by foreshortening. The Gatehouse's
  crowns were the Oriental pass's ornamentals (the amber chrysanthemum tree, the blue peacock fan, the pink silk parasol,
  the prism gum, chroma oak and amethyst giant), traded in for the country's trees on dry ground below the Gatehouse
  (warm steppe, 16-17 C, so not `cold_steppe`): that pass now returns the country's tree wherever the steppe weight is over
  0.3, and its dry-country step gives only the saline chalice there. `VALE_ORNAMENT` (the kit's wisteria, haze blossom,
  anemone stalk, breaker crown and those) keeps off any steppe, HOT_DRY off the cool one, and a cool-steppe town's ring
  plants `COOL_GARDEN` (ginkgo, frost willow, flame cypress, cloud pine, agate pine). Found with the lattice dump
  (`KRATOR_XA_LIB_DUMP`); the 08 reshoot shows the steppe's own trees only. The bowl-se test counts them at the Gatehouse
  and at the warm steppe below it (0 there, with a negative). The licensed packs other than `rocks/` are LFS pointers in
  this worktree (a `Canyon_Arch.glb` load error in the shots' log comes from another pass, not this one).

## 6. The SE basins' tiles

The SE basins session (`claude/se-basin-ricochet-9a4e30`) bakes tiles i -14..-9, j -8..-4 into `godot/data/se-basins-drawn/`
on the same lattice; 16 of them (i -14..-11, j -8..-5) are this expansion's too. Both come from the same land function and
the same one-level rule, but their seams and fills differ: **a merge of both into `xanadu-drawn` takes each shared tile from
one bake** (this one's, already merged and seamed to Greater Xanadu's; the basins' bake should read them as fixed
neighbours, as this one reads Greater Xanadu's). Ricochet Peaks is one ground on both (2026-12-25): the natural-land step here takes the
range the basins' land was worn into (`bake_natural_land.py`, `TAKEN`).

## 7. Tests

- `godot/tests/xanadu_bowl_se_test.gd` (headless, `--drawn --no-grass --start=31125,-39588`): merge and streaming, seams,
  the Bowl a basin, one level a lake, lakes over beds, 17 stations placed with no massif left, every element and boulder
  seated, whatever else they stand up on the ground too, none under water, every pin on baked ground; the steppe (the Gatehouse cool
  steppe, its trees thinned and its hot-country plants gone, the sward tussocks; the Bowl's floor unchanged); the wildflowers' climate
  weight (the Bowl's floor flowers, the Gatehouse's steppe hardly) and the rock packs round the Gatehouse (drawn, every rock seated)
  when the licensed submodule is present; each with a negative.
- `bake_se_expansion.py --check` (48).
- `xanadu_twins_test.gd` still passes (the Catch stations beside the new ones).

## 8. The placed sites (gx-place-built, 2026-12-21)

The places that were built before the expansion was drawn, at their pins in the open world:
`godot/xanadu/xa_placed_sites_mount.gd` (off with `--no-placed-sites`), its data in `godot/data/gx-placed/`.

| Place | How it is built | Where it stands |
|---|---|---|
| Mount Esper | its own builders, **with its sim** | its pin |
| Mantis | its own builders, with its lake, springs and boats | 250 m south of its pin, so the Bowl's `mantis` station lies outside its wall |
| Resinmonger Estates | Mantis's far village and hamlet | a place of their own 2.0 km SE of Mantis (5.5 km out at 1:1) |
| Solta | its own builders, with its pans | its pin, on the north shore of the Bowl's lake (moved 2026-12-23) |
| Jabal | its own builders and works (`godot/jabal/`) | 1.5 km west of its pin |
| Eidolon | its own builders, the Citadel in its pit, the garrison (`godot/eidolon/`) | 340 m NW of its pin, which is inside its walls |
| Ruinsgate | its own builders, the severed arcology, its rain lake and cisterns (`godot/ruinsgate/`) | 1.2 km north of its pin ("Parabola") |
| Wadi Winda | its own builders (`godot/wadi_winda/`) | its pin |
| Upsprings | its own builders, the spring and the gate gun (`godot/upsprings/`) | 1.9 km SE of its pin |
| Ranger HQ | an export of `kits/yuni`'s sites page | its pin |
| Hub 01 | an export of `kits/ancients`' page | its pin; hidden: no name, no label, no road, nothing to enter |
| Bani Qaht | the camp Esper's sim draws | its pin |
| The Gate's ten wayhouses, 39 bothies, the last cairn, the outlaws' 3 camps and 6 lesser ones | the catch-bowl network's layouts, without its markers | their pins, or the nearest dry, clear and (for a bothy) level spot: most within 150 m, BF-05 by 142 m, off a station's box |

- **The ground.** Each town's page ground is stamped into the region as a town cut, eased out at its edge and before every
  station's box. The town's node stands at its own zero, so its builders' coordinates and heights hold.
- **One Mantis.** With the town mounted, the `mantis` station leaves out its four houses and three town set pieces
  (`xa_bowl_se_sites.gd` `town_built`) and keeps its pond, plants, resin rig, cargo and beasts.
- **Roads** (`godot/tools/bake_gx_placed.py`, from `godot/data/catch-bowl/meta.json`): the Rangers' three trails, the Yuni
  highway and the Izani highway, and a spur from a town's track to the nearest road. Mantis's south track is carried on to the
  Estates, and the Estates' two hamlets are joined. None goes to Hub 01.
- **Mantis's lake** is a 1.0 km reach here, held by banks on its west, north and south sides: its page's lake runs on for
  kilometres over ground the region draws dry.
- **The camps** (`layout_of`, `_ring`): each camp, wayhouse and bothy is laid out from its own key, its pieces round a fire by
  their real reach, so none touches another and the layouts differ. The mount reads the tents from `data/kits/tents.glb`
  itself (`_tent`); `catch_bowl_network.gd`'s own reader now looks below the pack's top level too.
- **Sims.** Only Esper's runs. Out of range it sleeps and catches up with the clock on return. Raids there are rolled, not
  fought live. The other towns are buildings and dressing; their sims are a later pass.
- **Exports:** `godot/tools/export_gx_sites_godot.py` (Ranger HQ, Hub 01).
- **Test:** `godot/tests/xanadu_placed_sites_test.gd` (headless, `--drawn --no-grass --start=28465,-38607`).
- **Shots:** a batch job takes `"placed_site": "<key>"`, its eye and target then in that place's frame.
- **Rivers.** The expansions' rivers (`gxse.river.*`, `gxw.river.*`) get a bed, a width and rapids like the first region's
  (`xa_region_ground.gd` `EXPANSION_RIVERS`; `--no-expansion-beds` turns that off). A bed is the drawn world's own height, so it
  must keep off a site's ground **and** the ground eased into it: nearer, its banks cut the site away, or it stands on a wall over
  ground eased down beside it. `bend_rivers` sees to that before `carve_rivers`: Esper's passes 200 m off the town
  (`ESPER_RIVER`), and the wadis over the hidden ruin's floor end where its ground begins (`dry_r`, `_dry_disc`). Solta's brook
  stays: a ford 1 to 2 m deep between the town and its lower ground. No camp is put within 2 m of a stream's edge.
- **Grass and trees** keep off the camps, the ground before each gate, and the treads of the roads and the towns' tracks
  (`keep_plants`, `road_bins`).
- **Street junctions** (`es_town.gd` `_patch_stubs`, `krator/kways.gd`): the patches are draped on the ground and meet every
  arm. Bare or buried paving samples: Solta 24 to 0, Esper 37 to 0, Mantis 344 to 21 of 56,038.
- **Results (2026-12-23):** the test passes 92 of 92. Headless build times over two runs: Mantis 41 to 52 s, Esper 19 to 25 s,
  Solta 5 to 7 s, the Estates 5 to 6 s, Ranger HQ 1 to 2 s, all on a worker. Esper's sim comes up in steps over many frames
  (`setup_steps`, at most `SIM_STEP_MS` a frame, one step at the least). The mount's setup adds 14 to 24 s to the region's load.
  Carving all the rivers takes 37 to 40 s the first time, against 11 to 21 s before the expansions' beds; 1.7 s from
  the build cache after that (any script edit empties it, and the checkouts share one entry).
- **Memory.** The drawn region with Mantis mounted takes 9 to 13 GB. Run one such job at a time: two together, or one beside the
  gallery app, run a 16 GB machine out of memory. A shot batch frees the places its last eye left behind (`mount_now`).
- **Esper's older test failures are fixed**: its day runs at the game's pace, a midday rest is taken at the works and not
  walked home for, and the funeral waits for the walk. `esper` 56, `esper_dead` 10, `esper_sim_audit` 24 (13.8% of the day
  walking), `esper_kamal` 11, `esper_fight` 17, `esper_rigo` 7 and `esper_carry` 13 all pass.
- **The five new settlements** (2026-12-23, mounted on merge-1205):
  - Their own ground is far flatter than the drawn world's, which packs kilometres of slope into a few hundred metres. At the
    pins, the drawn ground differs from their plans by up to 275 m (Ruinsgate), 261 m (Jabal) and 75 m (Upsprings). Where they
    stand it differs by 34, 30 and 16 m. `off_pin` in the site's record is the most it may be off.
  - Jabal's move also clears two drawn rivers (Rvr Hmm and Brk Jbl) that met inside its walls.
  - The Winda Riba runs in the bed Wadi Winda's plan gives it, round the west and south of the gardens (`WINDA_RIBA`,
    `own_river`). The drawn line went through the gardens.
  - Not here: Jabal's bridge over the Hmm and Ruinsgate's overlook, both kilometres outside their cuts. Eidolon keeps its page's
    axes, not the map's 24 degrees. None of the five has a sim.
  - Wadi Winda and Upsprings had no pin: `se-expansion-pins.json` has them now. `bake_se_expansion.py --pins-only` writes new
    pins into the merged index without the tiles.
  - Their kit packs (`godot/data/<site>/kits/`) are gitignored; without them a town does not mount.
- **Not placed:** Parabola (Ruinsgate replaces it); Solta's salt lake, quarry
  and loading yard (they lie past its cut).
- **Look issues (RTX shots, 2026-12-23).**
  - Solta stood in savanna at its old pin (px 1169, 1150: 815 mm over its ground). **Moved with its pin 2026-12-23 (owner: drier,
    near the lake, and in Jabal's land):** px 1168, 1124, 327 mm, its pans 230 m from the lake's north shore. Its salt road runs
    5.7 km round the lake's east end to the highway north of Jabal (`SOLTA_ROAD`). The grass thins fully with the Bowl session's
    300 mm steppe rule. The drawn index is git-ignored: after taking a pin change, a checkout runs `bake_se_expansion.py
    --pins-only`. The master map's own pin (`tools/scale-model`) is the map session's edit; the `jabal-solta` station stays.
  - Leaves near a lit camp show square magenta patches by day: `shaders/realistic_tree.gdshader`'s leaf light assigns where it
    should add, so a lamp replaces the sun. Shared by every world; proposed as its own task.
  - Mantis's wall has a sharp corner on the lake side, and its spring rills run dead straight (the town's own plan).
  - A yurt-like shelter at some wayhouses (`gate.w5`) stands on a square pad with grass through it.
