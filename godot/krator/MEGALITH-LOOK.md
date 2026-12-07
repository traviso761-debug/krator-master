# Megalith look sheet (2026-12-07)

The generator is [kmegalith.gd](kmegalith.gd), with [kmegalith.gdshader](kmegalith.gdshader) (stone and inlay) and
[kmegalith_slit.gdshader](kmegalith_slit.gdshader) (the glowing cleft). Its faults are fixed, it has new metals and two
carved stones, the 21 kinds have bolder shapes, they weather and break, their inlay varies, and their footings
step down slopes (all below). The sheets are in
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
| `revered` | adds the keeper precinct (not on the sheet); the keepers also halve the wear |
| `wear` | 0 (new) to 1. Left out: intact 0.55, semi 0.75, buried 0.8, ruined 0.9; Eye-Stones 0.65 |
| `inlay` | `spirals`, `rings`, `fret`, `traces`, `chevrons`, `tallies`, `lozenges`, `bare`. Left out, the seed picks |
| `inlay_size`, `inlay_layout`, `inlay_tone` | 0.65, 1 or 1.6; `full`, `registers`, `panels`; `bronze`, `copper`, `pewter`. Left out, the seed picks |
| `tint` | the relief stone's colour: `bone`, `slate`, `oxblood`, `jade`. Left out, the seed picks one that stands off the metal |

**Rolled by the seed** (cannot be set in the record): height 13 to 23 m, width 3.2 to 6.2 m, depth 2.0 to 4.4 m, each
then multiplied by the kind's own proportions (`SHAPE` in the generator: height 0.62 to 1.45, width 0.8 to 2.2, depth
0.7 to 1.4); taper, asymmetry, lean (twins and circles), pipe count, body stone (glyph about 3 in 10, relief about 2 in
10; else dark, pale or cast, dark twice as likely), metal (bronze, iron, gold; half the bronze rolls are copper; the
glyph and relief stones never take gold), base (saucer, flared roots, stepped, twin feet, plinth), and four switches:
comb teeth, flange ring, gold inlay plate, crown spurs. Flange and spurs now go only on the kinds whose outline can
carry them, and a few kinds refuse the plate. A saucer base under a long thin footprint is
drawn as a plinth. Cell captions list the seed's switches, whether or not the kind takes them.

## What the numbers are

| cells | sheet | what |
|---|---|---|
| 1-63 | `1`, `2`, `3` | 21 kinds x seeds 11, 204, 3779, in the order below |
| 64-68 | `4` | scale 0.35, 0.7, 1, 1.5, 2.2, one camera ([before footings](look/sheets/4-size-state-before.jpg)) |
| 69-76 | `4` | intact, semi, ruined, buried: spomenik_fin (69-72), cast_pillar (73-76) |
| 77-84 | `5` | solo, twins, triplets, circle: flat (77-80), on a slope (81-84) ([before](look/sheets/5-formation-before.jpg)) |
| 85-88 | `6` | surface close-ups |
| 89-108 | `7` | night: inert, cyan, amber, ruined material, lunar, for flared_beacon, stacked_core, wafer_caged, kerf_grid |
| 109-115 | `8` | night: lunar phase 0.1, 0.5, 1.0 (109-111), the shipped flicker at 12 s steps (112-115) |
| 116-127 | `9` | dark, pale, cast stone x bronze, copper, iron, gold |
| 128-131 | `9` | glyph stone x bronze, copper, iron; close to |
| 132-135 | `9` | relief stone x bronze, copper, iron; close to |
| 136-139 | `9` | relief tinted bone, slate, oxblood, jade |
| 140-160 | `12-outlines` | every kind in black, seed 3779, one camera, in the order below |
| 161-181 | `13-ruined` | every kind ruined, seed 3779 ([before](look/sheets/13-ruined-before.jpg)) |
| 182-202 | `14-semi` | every kind semi-ruined ([before](look/sheets/14-semi-before.jpg)) |
| 203-214 | `15-wear` | close to, wear 0, 0.55 and 1 ([before](look/sheets/15-wear-before.jpg)) |
| 215-222 | `16-inlay` | the eight inlay patterns |
| 223-228 | `16-inlay` | registers, panels, small, large, copper, pewter |
| 229-236 | `17-inlay-night` | the eight patterns lit |
| 237-244 | `18-foot` | close to on flat ground (237-240), footings on a slope (241-244) ([before](look/sheets/18-foot-before.jpg)) |

[12-outlines-before](look/sheets/12-outlines-before.jpg) is the same 21 cells with the old shapes.

Kinds, three cells each from #1: spomenik_fin 1, organ_pipes 4, flared_beacon 7, winged_totem 10, louvred_cutout 13,
oculus_dish 16, stacked_core 19, cast_pillar 22, crown_halo 25, wafer_caged 28, tuning_fork 31, circuit_spire 34,
gouged_chevron 37, helical_shell 40, cycladic_idol 43, star_spindle 46, helical_flute 49, poem_stack 52,
reliquary_lantern 55, labyrinth_cubes 58, kerf_grid 61.

**How the sheet differs from the game.** The ground, light and sky are the harness's own, with no bloom. The red figure
is 1.8 m. Only the generator's materials are loaded, so the buried state's spoil mound and props (#72, #76) wear
megalith material instead of the Hill Talei drystone and timber. On 89-108 the pulsing is switched off so the glow shows.

## Footings and scale (2026-12-07)

**Footings.** On a slope the base now stands on courses that step down and out until they meet the ground, in place of
one tall block ([sheet](look/sheets/18-foot.jpg)). Flat ground gets none. A course is 0.9 m high and 0.8 m deep
whatever the stone's size. Footings keep sharp edges (their surface still weathers), because the rubble of a ruin rests
on them: rubble takes whichever is higher under it, the course or the heap as drawn.

**Scale.** The dark, pale, cast and inlaid stone is now laid in courses of blocks (1.25 m by 2.8 m) that do not grow
with scale. The carved, relief and metal surfaces have none.

**No openings.** Megaliths have no interiors, so they have no doors, windows or stairs to them. The old scaled base
portal is gone too.

## Inlay (2026-12-07)

There was one spiral-and-grid pattern at one size. Now each megalith rolls its own from its seed
([the choices](look/sheets/16-inlay.jpg), [lit](look/sheets/17-inlay-night.jpg); kinds 1-7
[before](look/sheets/1-kinds-a-before.jpg) and [after](look/sheets/1-kinds-a.jpg)):

- **Pattern:** spirals, target rings, key fret, conduit traces, chevrons, knotted tally cords, nested diamonds, or
  nearly bare (one notched channel).
- **Size:** 0.65, 1 or 1.6 of the old tile.
- **Layout:** all over (4 in 10), horizontal registers with a ruled edge (3 in 10), or framed panels with plain stone
  between (3 in 10).
- **Metal of the inlay:** bronze going to verdigris, red copper going to verdigris, or pewter going blue-grey.

Twins, triplets and circles share one design, so their members match. An Eye-Stone rolls a small pattern of its own. The
glyph, relief and metal surfaces take no inlay, as before. The code is [kmega_inlay.gd](kmega_inlay.gd); the eight
textures take under a second to draw when a world loads, and no new materials were added.

## Weathering and ruin (2026-12-07)

**Weathering**, all scaled by `wear`: edges rounded and corners knocked off (joints stay sharp); bleached and dark
patches; rain streaks; crusts of grey-green and ochre lichen; damp earth and growth up from the ground; soil and moss on
shelves; jagged cracks; pitting. The inlay wears away in stretches. The metals now use the same shader, so bronze
and copper go green, iron rusts and the electrum tarnishes. Wear 0 is close to the old, new-built look.

**Ruin.** The megalith itself is cut along a jagged line, column by column across its width: semi at about 0.6 of its
height, ruined at about 0.3. What stands keeps the kind's shape. What fell lies in broken shards round a heap of rubble
(the shape of `core/terrain`'s `KRUBBLE` heap, drawn here in GDScript), and the breaks show pale raw stone. The glow
dies in what has fallen.

The code is [kmega_solids.gd](kmega_solids.gd) (wear, cutting, seating) and the shader. Building one takes about 30 ms
intact and 100 ms broken in GDScript, which is paid once when a world loads.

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
| 152 | gouged_chevron | column folded in a zigzag of chevrons |
| 153 | helical_shell | open corkscrew ribbon |
| 154 | cycladic_idol | standing figure |
| 155 | star_spindle | diamond held on struts |
| 156 | helical_flute | twisted tapering tower |
| 157 | poem_stack | leaning stair |
| 158 | reliquary_lantern | stacked deep roofs and a finial |
| 159 | labyrinth_cubes | gate you can walk through |
| 160 | kerf_grid | sawn meander: four beds joined at alternate ends |

Twins, triplets, circles and keeper precincts widen to clear the broader kinds.

**The slab and the pyramid are gone** ([before and after](look/sheets/19-reshape.jpg)): the owner disliked the big flat
square and pyramidal kinds, so `kerf_grid` and `gouged_chevron` were reshaped. Their names and seeds are unchanged, so a
record that asked for one now gets the new shape. Neither takes the seed's flange bar, and each carries its own gold
plate. The sheets marked "before" still show the old two.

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

Before the first fixes 917 of 1,260 intact megaliths failed; with the wear and breaking none of 3,792 cases does. Nothing is
excluded from generation, since nothing fails.

### Judgement calls

- **Outlines.** The kinds read apart standing and semi-ruined. The weakest: `winged_totem` still looks something like a
  leafless tree, and `spomenik_fin` and `tuning_fork` are the closest pair. The new `kerf_grid` is a third kind built of blocks, nearest to `poem_stack`.
- **Ruined.** Slender and open kinds still read (crown_halo, circuit_spire, tuning_fork, organ_pipes); the wide solid
  ones (louvred, kerf_grid, labyrinth, poem_stack) end as much the same pile of blocks. `reliquary_lantern`'s fallen
  roof is one big slab on its edge (#179).
- **Heap.** It reads as a low mound with some blocks; its own bed is smooth between them.
- **Inlay.** At a distance fret, traces and tallies read alike as fine texture; rings, chevrons and diamonds stay
  clear. Registers and panels show less than the patterns do. The pattern is still projected from the world's axes, so it
  can be cut at a pier or a rib, and round shafts smear it slightly.
- **Up close.** Edges are rounded but faces are flat: no spalled patches or bites out of the middle of a face.
- **Body stone.** Dark and cast look the same (#116-119 against #124-127) and pale is only slightly lighter; the glyph
  and relief stones (#128-139) stand apart.
- **New surfaces.** The black bronze's channels barely read; the electrum is a bit mottled. The glyph carving is crisp
  close to (#131) but pale and busy at a distance, and smears slightly on round shafts.
- **Footings.** Moss on the treads makes a tall footing read striped (#243).
- **Scale.** The footing courses and block joints are the only things that stay one size; the joints are faint at a
  distance.
- **Night.** The stones go nearly black and only the cleft and the inlay's channels show. Lunar at 0.1 is close to off (#109).

## Metals (replaced 2026-12-07)

The fish-scale gilt is gone. Four sets generated with Meshy, [seen tiled](look/sheets/11-meshy-metals.jpg):
`metal.electrum.tarnished` (gold), `metal.bronze.black.inlaid` (bronze), `metal.iron.meteoric` (iron) and
`metal.copper.weathered.streaked` (half the bronze designs). The bronze's channels read a little like brickwork.
[10-metal-candidates](look/sheets/10-metal-candidates.jpg) shows other library sets if one of these is not wanted.

**Carved stones** (the owner's two images), neither with an inlay:

- `stone.carved.glyph.sandstone`: angular glyph bands.
- `stone.carved.spiral.circuit`: spirals and circuit traces, tinted bone, slate, oxblood or jade.

**Surface rule:** gold, the glyph stone and the relief are never side by side. A glyph or relief stone takes bronze,
copper or iron and no gold plate; the test above also checks this. It holds per megalith: two separate records placed
close together are the placer's call (`tint` is there for that). A glowing, lunar or ruined-flicker megalith still wears
the inlaid material, as pale and cast designs already do.
