# Megalith look sheet (2026-12-07)

The generator is [kmegalith.gd](kmegalith.gd), with [kmegalith.gdshader](kmegalith.gdshader) (stone and inlay) and
[kmegalith_slit.gdshader](kmegalith_slit.gdshader) (the glowing cleft). Its faults are fixed, it has new metals and two
carved stones, and the 21 kinds have bolder shapes (all below). The sheets are in [look/sheets](look/sheets); say "more
like #12, less like #31".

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

**Rolled by the seed** (cannot be set in the record): height 13 to 23 m, width 3.2 to 6.2 m, depth 2.0 to 4.4 m, each
then multiplied by the kind's own proportions (`SHAPE` in the generator: height 0.62 to 1.45, width 0.8 to 2.2, depth
0.7 to 1.9); taper, asymmetry, lean (twins and circles), pipe count, body stone (glyph about 3 in 10, relief about 2 in
10; else dark, pale or cast, dark twice as likely), metal (bronze, iron, gold; half the bronze rolls are copper; the
glyph and relief stones never take gold), base (saucer, flared roots, stepped, twin feet, plinth), and five switches:
comb teeth, flange ring, gold inlay plate, crown spurs, base portal. Flange and spurs now go only on the kinds whose
outline can carry them, and a few kinds refuse the plate or the portal. A saucer base under a long thin footprint is
drawn as a plinth. Cell captions list the seed's switches, whether or not the kind takes them.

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
| 140-160 | `12-outlines` | every kind in black, seed 3779, one camera, in the order below |

[12-outlines-before](look/sheets/12-outlines-before.jpg) is the same 21 cells with the old shapes.

Kinds, three cells each from #1: spomenik_fin 1, organ_pipes 4, flared_beacon 7, winged_totem 10, louvred_cutout 13,
oculus_dish 16, stacked_core 19, cast_pillar 22, crown_halo 25, wafer_caged 28, tuning_fork 31, circuit_spire 34,
gouged_chevron 37, helical_shell 40, cycladic_idol 43, star_spindle 46, helical_flute 49, poem_stack 52,
reliquary_lantern 55, labyrinth_cubes 58, kerf_grid 61.

**How the sheet differs from the game.** The ground, light and sky are the harness's own, with no bloom. The red figure
is 1.8 m. Only the generator's materials are loaded, so the buried state's spoil mound and props (#72, #76) wear
megalith material instead of the Hill Talei drystone and timber. On 89-108 the pulsing is switched off so the glow shows.

## Shapes (2026-12-07)

Each kind now has its own outline ([before](look/sheets/12-outlines-before.jpg), [after](look/sheets/12-outlines.jpg)):

| cell | kind | now |
|---|---|---|
| 140 | spomenik_fin | two great wedges fanning apart |
| 141 | organ_pipes | broad palisade of round pipes |
| 142 | flared_beacon | hourglass with four prongs |
| 143 | winged_totem | two pairs of broad swept wings |
| 144 | louvred_cutout | wide grate with one taller pier |
| 145 | oculus_dish | standing wheel |
| 146 | stacked_core | cluster of blocks with one tall shaft |
| 147 | cast_pillar | tall ringed column with a disc capital |
| 148 | crown_halo | twin piers under a big ring |
| 149 | wafer_caged | stack of broad and narrow plates |
| 150 | tuning_fork | lyre |
| 151 | circuit_spire | needle with a ring and offset vanes |
| 152 | gouged_chevron | squat pyramid |
| 153 | helical_shell | open corkscrew ribbon |
| 154 | cycladic_idol | standing figure |
| 155 | star_spindle | diamond held on struts |
| 156 | helical_flute | twisted tapering tower |
| 157 | poem_stack | leaning stair |
| 158 | reliquary_lantern | stacked deep roofs and a finial |
| 159 | labyrinth_cubes | gate you can walk through |
| 160 | kerf_grid | broad solid slab |

Twins, triplets, circles and keeper precincts widen to clear the broader kinds.

**Worlds that already place megaliths will look different**: the Pile's twin circuit_spires, the Lizardman town's
helical_flute and labyrinth_cubes (the one at the Caiman reliquary is about 17 m wide), and the Tiguantin vault's
wafer_caged circle. Their scenes have not been run or looked at since the change.

## Look problems

### Faults, fixed 2026-12-07

1. **Floating pieces.** Crown horns, comb teeth and the gold plate are now seated on the surface each kind actually has.
2. **Wreckage in the air on slopes.** Fallen blocks and toppled shafts now lie on the ground under them.
3. **Heights passed as tops.** Parts of four kinds were drawn at the wrong height.
4. **Hidden or missing glow.** Every glowing kind now shows its cleft: strips on the faces where stone closes over it.
5. **Gold plate.** On `oculus_dish` it lies across the top (beside the ring it made a Latin "d"); on other kinds it is
   only as tall as the stone behind it.
6. **State "standing"**, which worlds use, was drawn as a 68% stump. It is now the whole megalith.

**The check** is [kmegalith_check.gd](kmegalith_check.gd): `floating(rec, ground)` returns the pieces that no chain of
touching solids ties to the ground. [megalith_connected_test.gd](../tests/megalith_connected_test.gd) runs it over every
kind, seed, state, formation and Eye-Stone:

```
godot --headless --path godot --script res://tests/megalith_connected_test.gd
```

Before the first fixes 917 of 1,260 intact megaliths failed; with the new shapes none of 3,792 cases does. Nothing is
excluded from generation, since nothing fails.

### Judgement calls

- **Outlines.** The kinds now read apart, in ruin and at night too. The weakest: `winged_totem` still looks something
  like a leafless tree, and `spomenik_fin` and `tuning_fork` are the closest pair.
- **Repetition.** One spiral-and-grid inlay, at one size, on every face of every stone, base and fallen block. It reads
  as printed wallpaper and is the strongest thing on the sheet (#85-88).
- **Surface.** The rock texture barely shows. No chips, cracks, rounded edges, streaks or growth on the sides, so
  nothing looks ancient. Every part is a crisp box.
- **Body stone.** Dark and cast look the same (#116-119 against #124-127) and pale is only slightly
  lighter; the glyph and relief stones (#128-139) stand apart.
- **New surfaces.** The black bronze's channels barely read and look a little like brickwork; the electrum is a bit
  mottled. The glyph carving is crisp close to (#131) but very pale and busy at a distance, and smears slightly on round
  shafts. The relief reads well close to (#135); at a distance its grooves fade and the tint is what shows (#132-139).
- **Trim.** The plate is the same flat block wherever it goes, and looks added on.
- **Ground.** Nothing floats. On a slope the footing becomes a tall block the full drop high, bigger now under the wide
  kinds (#81-83).
- **Ruin.** The stump left standing is still a plain box (#71, #75), though the fallen part keeps the kind's shape.
- **Scale.** Scale only magnifies: no steps, openings or detail that make a 30 m stone read bigger than a 5 m one.
- **Night.** The stones go nearly black and only the cleft and spirals show. Lunar at 0.1 is close to off (#109).

## Directions left

- **Surface:** quieter, varied inlay; real stone, wear and growth.
- **Ruin and footing:** stumps that keep their kind's shape; footings that step down a slope.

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
