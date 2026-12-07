# Megalith look sheet (2026-12-07)

The generator is [kmegalith.gd](kmegalith.gd), with [kmegalith.gdshader](kmegalith.gdshader) (stone and inlay) and
[kmegalith_slit.gdshader](kmegalith_slit.gdshader) (the glowing cleft). Nothing in it was changed. The sheets are in
[look/sheets](look/sheets); say "more like #12, less like #31".

## Parameters

**The record** (`KMega.build(rec, mats, parent, ground)`):

| field | values |
|---|---|
| `sil` (or `arch`) | one of 21 kinds. Left out, the seed picks one of only the first 8 |
| `design_seed` | rolls the shape and trim (below) |
| `scale` | clamped 0.35 to 2.2 |
| `formation` | `solo`, `twins`, `triplets`, `circle` (`count`, `radius`, `spacing`) |
| `state` | `intact`, `semi`, `ruined`, `buried` |
| `glow` | `none`, `cyan`, `amber` |
| `cycle` | `random`, `lunar` (brightness follows a moon's lit fraction) |
| `revered` | adds the keeper precinct (not on the sheet) |

**Rolled by the seed** (cannot be set in the record): height 13 to 23 m, width 3.2 to 6.2 m, depth 2.0 to 4.4 m, taper,
asymmetry, lean (twins and circles), pipe count, body stone (dark, pale, cast; dark twice as likely), metal (bronze, iron,
gold), base (saucer, flared roots, stepped, twin feet, plinth), and five switches: comb teeth, flange ring, gold inlay
plate, crown spurs, base portal. These do not depend on the kind: one seed gives every kind the same trim.

## What the numbers are

| cells | sheet | what |
|---|---|---|
| 1-63 | `1`, `2`, `3` | 21 kinds x seeds 11, 204, 3779, in the order below |
| 64-68 | `4` | scale 0.35, 0.7, 1, 1.5, 2.2, one camera |
| 69-76 | `4` | intact, semi, ruined, buried: spomenik_fin (69-72), cast_pillar (73-76) |
| 77-84 | `5` | solo, twins, triplets, circle: flat (77-80), on a slope (81-84) |
| 85-88 | `6` | surface close-ups |
| 89-108 | `7` | night: inert, cyan, amber, ruined material, lunar, for flared_beacon, stacked_core, wafer_caged, kerf_grid |
| 109-115 | `8` | night: lunar phase 0.1, 0.5, 1.0 (109-111), the shipped flicker at 12 s steps (112-115) |
| 116-124 | `9` | dark, pale, cast stone x bronze, iron, gold |

Kinds, three cells each from #1: spomenik_fin 1, organ_pipes 4, flared_beacon 7, winged_totem 10, louvred_cutout 13,
oculus_dish 16, stacked_core 19, cast_pillar 22, crown_halo 25, wafer_caged 28, tuning_fork 31, circuit_spire 34,
gouged_chevron 37, helical_shell 40, cycladic_idol 43, star_spindle 46, helical_flute 49, poem_stack 52,
reliquary_lantern 55, labyrinth_cubes 58, kerf_grid 61.

**How the sheet differs from the game.** The ground, light and sky are the harness's own, with no bloom. The red figure
is 1.8 m. Only the generator's materials are loaded, so the buried state's spoil mound and props (#72, #76) wear
megalith material instead of the Hill Talei drystone and timber. On 89-108 the pulsing is switched off so the glow shows.

## Look problems

### Faults (the code does not draw what its comments describe)

1. **Floating crown spurs.** The two horns sit at the nominal height, so on kinds that stop short of it they hang in the
   air: #25, #31, #43, #46, #52, #55, #58.
2. **Floating comb teeth.** Small cubes in mid-air beside narrow shafts: #24, #45, #48, #51. The gold plate likewise
   stands off the body on several kinds (#4, #17).
3. **reliquary_lantern (#55-57).** The eave and the roof needle are drawn upside down and see-through: `B.cone` takes a
   top height, and these two calls pass a length.
4. **star_spindle (#46-48).** The same mistake: the upper cone is a flat stub, so there is no spindle.
5. **Buried glow.** The cleft is thinner than the body round it. It does not show on stacked_core or kerf_grid
   (#95, #105); by the code, labyrinth_cubes, reliquary_lantern and star_spindle too.
6. **Glow does nothing for the cleft on 8 kinds** (spomenik_fin, organ_pipes, winged_totem, louvred_cutout, oculus_dish,
   cast_pillar, gouged_chevron, cycladic_idol): only the fine inlay lines light.

### Judgement calls

- **Silhouette.** Nearly all read as the same tall thin post. Fins, wings, halo and helix are too slight to tell apart at
  distance, and nothing is squat, leaning, massive or wider than tall.
- **Repetition.** One spiral-and-grid inlay, at one size, on every face of every stone, base and fallen block. It reads
  as printed wallpaper and is the strongest thing on the sheet (#85-88).
- **Surface.** The rock texture barely shows. No chips, cracks, rounded edges, streaks or growth on the sides, so
  nothing looks ancient. Every part is a crisp box.
- **Body stone.** Dark and cast look the same (#116-118 against #122-124); pale is only slightly lighter.
- **Metal.** The gold set reads as orange fish-scale roof tile and swamps the form (#23, #47, #53). The iron looks like
  blue-grey concrete.
- **Trim.** Flange, plate, portal and spurs are the same blocks on every kind, and look added on.
- **Ground.** Nothing floats. On a slope the footing becomes a tall block the full drop high (#81-83).
- **Ruin.** Every ruined stump is the same plain box whatever the kind (#71, #75), and the fallen part keeps its base
  plate. Semi just shortens the shaft.
- **Scale.** Scale only magnifies: no steps, openings or detail that make a 30 m stone read bigger than a 5 m one.
- **Night.** The stones go nearly black and only the cleft and spirals show. Lunar at 0.1 is close to off (#109).

## Directions to choose from

1. **Fix the faults** (1 to 6): small, and changes no design.
2. **Silhouette:** fewer kinds, bolder and more different from each other.
3. **Surface:** quieter, varied inlay; real stone, wear and growth; calmer metals.
