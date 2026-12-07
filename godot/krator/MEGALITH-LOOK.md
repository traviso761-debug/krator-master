# Megalith look sheet (2026-12-07)

The generator is [kmegalith.gd](kmegalith.gd), with [kmegalith.gdshader](kmegalith.gdshader) (stone and inlay) and
[kmegalith_slit.gdshader](kmegalith_slit.gdshader) (the glowing cleft). Its faults are fixed and it has new metals and two carved stones (below); the
shapes are unchanged. The sheets are in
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
| `tint` | the relief stone's colour: `bone`, `slate`, `oxblood`, `jade`. Left out, the seed picks one that stands off the metal |

**Rolled by the seed** (cannot be set in the record): height 13 to 23 m, width 3.2 to 6.2 m, depth 2.0 to 4.4 m, taper,
asymmetry, lean (twins and circles), pipe count, body stone (glyph about 3 in 10, relief about 2 in 10; else dark, pale or cast, dark twice as likely), metal (bronze, iron,
gold; half the bronze rolls are copper; the glyph and relief stones never take gold), base (saucer, flared roots, stepped, twin feet, plinth), and five switches: comb teeth, flange ring, gold inlay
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
| 116-127 | `9` | dark, pale, cast stone x bronze, copper, iron, gold |
| 128-131 | `9` | glyph stone x bronze, copper, iron; close to |
| 132-135 | `9` | relief stone x bronze, copper, iron; close to |
| 136-139 | `9` | relief tinted bone, slate, oxblood, jade |

Kinds, three cells each from #1: spomenik_fin 1, organ_pipes 4, flared_beacon 7, winged_totem 10, louvred_cutout 13,
oculus_dish 16, stacked_core 19, cast_pillar 22, crown_halo 25, wafer_caged 28, tuning_fork 31, circuit_spire 34,
gouged_chevron 37, helical_shell 40, cycladic_idol 43, star_spindle 46, helical_flute 49, poem_stack 52,
reliquary_lantern 55, labyrinth_cubes 58, kerf_grid 61.

**How the sheet differs from the game.** The ground, light and sky are the harness's own, with no bloom. The red figure
is 1.8 m. Only the generator's materials are loaded, so the buried state's spoil mound and props (#72, #76) wear
megalith material instead of the Hill Talei drystone and timber. On 89-108 the pulsing is switched off so the glow shows.

## Look problems

### Faults, fixed 2026-12-07

1. **Floating pieces.** Crown horns, comb teeth and the gold plate are now seated on the surface each kind actually has;
   `poem_stack`'s blocks, `winged_totem`'s caps and `crown_halo`'s ring now touch what holds them.
2. **Wreckage in the air on slopes.** Fallen blocks and toppled shafts now lie on the ground under them.
3. **Heights passed as tops.** `reliquary_lantern`'s eave and needle, `star_spindle`'s upper cone, `cycladic_idol`'s
   head and `tuning_fork`'s blades are now drawn at their intended heights.
4. **Hidden or missing glow.** Every glowing kind now shows its cleft: strips on the faces where stone closes over it.
5. **Gold plate.** On `oculus_dish` it lies across the lintel (beside the ring it made a Latin "d"); on other kinds it is
   only as tall as the stone behind it.

**The check** is [kmegalith_check.gd](kmegalith_check.gd): `floating(rec, ground)` returns the pieces that no chain of
touching solids ties to the ground. [megalith_connected_test.gd](../tests/megalith_connected_test.gd) runs it over every
kind, seed, state, formation and Eye-Stone:

```
godot --headless --path godot --script res://tests/megalith_connected_test.gd
```

Before the fixes 917 of 1,260 intact megaliths failed; after them none of 3,792 cases does. Nothing is excluded from
generation, since nothing fails.

### Judgement calls

- **Silhouette.** Nearly all read as the same tall thin post. Fins, wings, halo and helix are too slight to tell apart at
  distance, and nothing is squat, leaning, massive or wider than tall.
- **Repetition.** One spiral-and-grid inlay, at one size, on every face of every stone, base and fallen block. It reads
  as printed wallpaper and is the strongest thing on the sheet (#85-88).
- **Surface.** The rock texture barely shows. No chips, cracks, rounded edges, streaks or growth on the sides, so
  nothing looks ancient. Every part is a crisp box.
- **Body stone.** Dark and cast look the same (#116-119 against #124-127) and pale is only slightly
  lighter; the glyph and relief stones (#128-139) stand apart.
- **New surfaces.** The black bronze's channels barely read and look a little like brickwork; the electrum is a bit
  mottled. The glyph carving is crisp close to (#131) but very pale and busy at a distance, and smears slightly on round
  shafts. The relief reads well close to (#135); at a distance its grooves fade and the tint is what shows (#132-139).
- **Trim.** Flange, plate, portal and spurs are the same blocks on every kind, and look added on.
- **Ground.** Nothing floats. On a slope the footing becomes a tall block the full drop high (#81-83).
- **Ruin.** Every ruined stump is the same plain box whatever the kind (#71, #75), and the fallen part keeps its base
  plate. Semi just shortens the shaft.
- **Scale.** Scale only magnifies: no steps, openings or detail that make a 30 m stone read bigger than a 5 m one.
- **Night.** The stones go nearly black and only the cleft and spirals show. Lunar at 0.1 is close to off (#109).

## Directions to choose from

1. **Silhouette:** fewer kinds, bolder and more different from each other.
2. **Surface:** quieter, varied inlay; real stone, wear and growth.

## Metals (replaced 2026-12-07)

The fish-scale gilt is gone. Four sets generated with Meshy, [seen tiled](look/sheets/11-meshy-metals.jpg):
`metal.electrum.tarnished` (gold), `metal.bronze.black.inlaid` (bronze), `metal.iron.meteoric` (iron) and
`metal.copper.weathered.streaked` (half the bronze designs). The bronze's channels read a little like brickwork.
[10-metal-candidates](look/sheets/10-metal-candidates.jpg) shows other library sets if one of these is not wanted.

**Carved stones** (the owner's two images), neither with the spiral inlay:

- `stone.carved.glyph.sandstone`: angular glyph bands.
- `stone.carved.spiral.circuit`: spirals and circuit traces, tinted bone, slate, oxblood or jade.

**Surface rule:** gold, the glyph stone and the relief are never side by side. A glyph or relief stone takes bronze,
copper or iron and no gold plate; the test above also checks this. It holds per megalith: two separate records placed
close together are the placer's call (`tint` is there for that). A glowing, lunar or ruined-flicker megalith still wears
the spiral material, as pale and cast designs already do.
