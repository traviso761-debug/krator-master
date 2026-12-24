# Texture prompts: delivered (archive)

Everything that was on `PROMPTS-NEEDED.md` and has since arrived, with its prompt and delivery notes, kept so no set is generated twice. Verified 2026-10-19 against `origin/main`. Check here before writing a new prompt; the open list is `PROMPTS-NEEDED.md`.

Delivered under other names: `tile.hex.glazed` is `tile.hex.ceramic`, `mosaic.honeycomb` is `mosaic.orange.honeycomb`, `plaster.painted.worn` is `render.orange.worn`, `patterns/talia/rose-window` is `patterns/talia/rose-star`, `patterns/talia/jali` came as `jali-arabesque` and `jali-geometric`. Korona's nineteen (wired in `biomes/korona/materials.json`, with `patterns/korona/hum-carving`) are in "Delivered 2026-10-19, Korona". Redos delivered 2026-10-15 are in the library but several are not wired (the entries below say which build to re-pack before the Godot export).


#### `ground.travertine.white`
- Installed: the geyser `ground.tufa`. Why again: turquoise water was painted in the pools (the shader lays the water).
- **Redo delivered 2026-10-15** (`Downloads/vothtex.zip`, "Dry Travertine Terrace Texture.png"; batch `redos-2026-10-15.json`): in `library/ground.travertine.white`, replacing the first take. **Not wired:** `biomes/geyser/tex/` still holds the first take. Re-pack it (`python3 tools/textures/pack.py biomes/geyser`), rebuild and verify **before the Godot export**.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Travertine terraces seen from directly above, like Pamukkale: bright white calcite (#f2f0ea) laid down by flowing spring water in scalloped rimstone dams, each dam a smooth rounded lip a hand wide curving in lobes, its outer face draped with fine vertical drip ridges and small stalactite fringes; between the dams shallow pools of pale milky turquoise water (#9ad8d8) over a smooth white floor; faint cream (#e8dcc0) and pale orange-brown (#c8905a) stains where the water slows. Full colour. Correction: the pools are empty and dry: bare white and cream crust in the hollows, no water, no turquoise, no reflections.
```

#### `hide.sleek`
- Installed: fauna `sleek`. Why again: came mid-brown (installed muted 0.8); the vertex colour gives the hue.
- **Redo delivered 2026-10-15** ("Seamless Grayscale Fur Texture.png"): in `library/hide.sleek`, neutral grey, processed with no muting (the first take needed 0.8). **Not wired:** re-pack `kits/fauna` (and drop its `sleek` mute if it carries one), rebuild and verify **before the Godot export**.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Short sleek animal coat seen close up, as on a horse or a deer: very short dense glossy hairs all lying in one direction, faint swirls where the hair changes direction, a soft sheen along the hair, no spots, stripes or markings. Light neutral warm grey-tan so it can be tinted. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. Correction: neutral mid-grey (#8a8a8a), fully desaturated: no brown, tan or warm cast; only the light and dark of the hide.
```

#### `patterns/islander/storyboard`
- Installed: Islanders `patStory`. Why again: one frigate bird is cut by the left/right seam.
- **Redo delivered 2026-10-15** ("Polynesian Canoe and Sea Life Mural.png"): in `patterns/islander/storyboard`; the figures sit clear of the seams. **Not wired:** re-pack `kits/islanders`, rebuild and verify **before the Godot export**.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Palauan bai storyboard, a carved and painted gable relief in two registers between black and white toothed bands: in the upper register a red canoe with five black paddlers under a white full moon, in the lower one red and white fish and black frigate birds in flight, outlined black (#1e1a18) on an ochre (#c8922e) ground, the relief shallow and hand-cut. The pattern repeats horizontally. Full colour. Correction: every figure whole inside the frame, none touching or crossing an edge; a strip of plain ground runs along the left and right edges so the seam falls on empty ground.
```

#### `patterns/common/grime-streaks`
- Installed: the breakup hook's `grime` parameter. Why again: came as 20 x 8 cells, dark on white (asked: 16 x 8 on transparent).
- **Redo delivered 2026-10-15** ("Grayscale Drip Texture Grid.png", on magenta): keyed to white and processed into `patterns/common/grime-streaks` (the installed form: dark on white). **It is 20 columns by 8 rows again**, not the 16 by 8 asked: whatever reads it must take 20 x 8. No build on this branch packs it yet; wire it (the break-up hook's `grime`) **before the Godot export**.

```
A sheet of 128 separate grime streak masks in a grid of 16 columns by 8 rows, square, 2048x2048, each cell twice as tall as it is wide, on a solid flat pure white background. Front-on, flat, even, shadowless lighting; no text, no border, no grid lines. Each cell holds one vertical stain as on a wall below a window sill or a cornice: it starts at the top edge of its cell as a soft band and runs down, fading out before the bottom edge, nothing crossing into the next cell. Vary them: soot, damp, rust run-off, narrow drips, wide washes, single, forked and several parallel runs, some short, some long. Greyscale only, from pale grey to near-black where the stain is strongest, no colour at all. Correction: exactly 16 columns by 8 rows of separate streaks, each in its own cell with a margin, on a solid magenta (#ff00ff) ground, no white.
```

#### `patterns/islander/gable-east-b`
- Installed: Islanders `patGableE2` (the great uma). Why again: drifts: no exact period, a soft seam.
- **Redo delivered 2026-10-15** ("Seamless Geometric Bamboo Weave.png"): in `patterns/islander/gable-east-b`, an exact period both ways. **Not wired:** re-pack `kits/islanders` (`patGableE2`), rebuild and verify **before the Godot export**.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a woven split-bamboo house facade as on an Ede or Sumba house: a cream (#e6d8b8) woven field in horizontal bands, alternating rows of large nested diamonds in black (#1e1a18) and ochre (#c8922e) with a small dark red (#6e1a12) heart, and rows of triple zigzag lines, thin black bands between the rows, visible weave in every strip. The pattern repeats horizontally. Full colour. Correction: exactly three diamonds across and two rows down, the repeat lining up exactly at the edges, no drift in spacing or size across the image.
```
## 1. Visibly worse without (open in a KNOWN_ISSUES)

### The geyser basin (`biomes/geyser`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

`biomes/geyser/KNOWN_ISSUES.md`: "Six surfaces are procedural until the owner's textures arrive." The two surfaces' stand-ins
are rows in `biomes/geyser/materials.json` (swap their `lib`); the four cards are the kit's own slots. `PLAN.md`, "The
geyser basin", has each set's reuse.

### The Fauna kit (`kits/fauna`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

### The Islanders kit (`kits/islanders`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

`kits/islanders/KNOWN_ISSUES.md`: "The painted motifs are canvas stand-ins" (`28-is-paint.js`), and "no hinggi sheet yet".
Full colour. Palette `ISP_C`: red earth #9a2a1e, dark red #6e1a12, black #1e1a18, white #efe6d2, ochre #c8922e, sea teal
#2a7a7a, sand #c49a5a, bark #8a5a32, cream #e6d8b8. Each sheet lands at `patterns/islander/<name>`; add its family key
(below) to `kits/islanders/materials.json` and repack: the canvas is then never drawn (`KIT_HAS`), no code change.

### The Scyvoi kit (`kits/scyvoi`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

### Iziz (`settlements/iziz`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

`settlements/iziz/KNOWN_ISSUES.md`, "Two surfaces have no good library texture" (the second material pilot, 2026-10-13).
Both near-colourless, tinted.

### The Resources kit (`kits/resources`)

`kits/resources/KNOWN_ISSUES.md`: "The veins, crusts, seams, pools and grains are vertex colours on simple shapes: the
library has no ore or mineral sets". The nodes are boxes and ellipsoids, so a set is laid on the face that shows the
mineral (a seam band, a crust patch, a pool rim): each lands as a family in `kits/resources/materials.json`, and
`44r-res-nodes.js` draws that face with its key in place of `plain` (a small code change per kind, after delivery). Full
colour: the colour is the point. Sulfur needs no image: `ground.sulphur` is in the library (wired 2026-10-15).

### The Ring Sea isles biome (`biomes/ringisles`)

`biomes/ringisles/KNOWN_ISSUES.md`, "Stand-ins": the lagoon floor, the reef, the coral and seven leaf cards are procedural or near library sets. Each lands as a family in `biomes/ringisles/materials.json` (a card through `BIO.libSwap`). The banana, rice, cane and greens leaves have no prompt yet (see "Gaps with no prompt yet").

## 2. Still owed (no open known issue; the build draws its own today)

### Highlands (`settlements/highlands`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

The two other harlequin colourways in the source (`73b-hl-frame.js:239-240`, `hlHarl(ground, diamond, seam)`); only the
green one (`patterns/highlands/harlequin`, `hHarlG`) was delivered. Glazed roof tile on the tents (`hTentHR`, `hTentHG`)
and the bulb domes (`hBulbHG`), drawn by the canvas painter today. Full colour, repeats both ways.

### Ys (`settlements/ys`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

From `settlements/ys/MATERIAL-PROMPTS.md`, "The ocean's rust" (Travis, 2026-10-05: "the ancient buildings here are quite
rusty"); every other set in that file was delivered. Not tinted. Since 2026-10-06 Ys' ruined concrete takes
`concrete.ancient` (`KMAT.bindMat`), so the drowned Ancients are textured, just not rusty; `MAT.rust` stays procedural.

### The Fauna kit (`kits/fauna`)

*All delivered 2026-10-14 (see "Delivered 2026-10-14" below).*

From `PLAN.md`, "The Fauna kit": "Still needed for fauna". Triplanar detail maps under each animal's vertex colours, so
both are near-colourless.

### The Pylon kit (`kits/pylon`)

The kit draws in the Iziz Vernacular's sets and the library's (`kits/pylon/materials.json`); these three it has no set for
(`kits/pylon/PLAN.md` section 8). Each lands in the library or `patterns/pylon/`; add its family to
`kits/pylon/materials.json` and repack.

#### `tile.hex.glazed`
- Kind: tileable material, near-colourless (tinted amber by the kit); 1 m tile. The honeycomb-tiled walls and street of
  the owner's `refs/1b13731cac223929fb36a94b49c88603.jpg`: rich interiors, the scrap exchange's floors, hex paving.
- Reuse: any glazed hexagonal tile floor or wall (a bath house, a Yuni kitchen, a Hykkousoi hall), tinted to taste.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Glazed ceramic hexagonal tiles about 10 cm across, set flat-side to flat-side in a honeycomb, about twenty tiles across the image: each tile slightly domed with a soft glaze sheen, faint variation of glaze thickness from tile to tile, a few hairline crazing cracks, one or two chipped corners, narrow dark grout lines between them. Pale grey glaze, dark grey grout. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `patterns/pylon/hex-grille`
- Kind: cut-out sheet on magenta, near-colourless; 1 m across. The Ancients' grille in the portholes and lattice
  screens (`refs/ancient office.jpg`, `ancient 2.jpg`, `honeycomb arch.jpg`), drawn now as two crossed iron bars.
- Reuse: any metal hex lattice: vents, gates, window grilles, a dome's skin, catwalk floors.

```
A flat, front-on decorative panel, square, 2048x2048, on a solid flat magenta background (#ff00ff). Orthographic, flat even shadowless lighting, no cast shadows, no perspective, no text, no border. The pattern must repeat: the left edge continues into the right edge and the top into the bottom. The panel: a metal honeycomb grille, a lattice of flat bars about a finger wide forming regular hexagonal openings about a hand across, eight openings across the image, the bars bevelled at their edges with a little wear on the corners and faint machining lines along them; every opening shows only the solid magenta background through it. Dark neutral grey metal. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the metal.
```

#### `plaster.painted.worn`
- Kind: tileable material, full colour; 2 m tile. The salvage tier's and the folk houses' orange paint, flaking to the grey
  render and concrete beneath (the kit tints white stucco orange today, so wear does not show).
- Reuse: any painted render worn back to its base: Talia's poor orange quarter (`talia (6).jpg`), weathered Iziz shops.
- **Check:** `plaster.white_stucco_02` tinted orange may be enough at a distance; judge both on the folk houses first.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: An old rendered wall painted bright orange (#e07a2a), the paint faded and chalky and flaking away in irregular patches to show smooth grey cement render (#8e8b86) beneath, about a third of the surface bare; the paint edges lifted and cracked, a few hairline cracks in the render, faint vertical streaks of grime below the patches. Full colour (do not mute).
```

### Longsong (`settlements/longsong`, 2026-10-19)

All fourteen delivered on 2026-10-19 ("Delivered 2026-10-19, Longsong's exterior" and "Delivered 2026-10-19, Longsong's depths
and interiors"). The register's plaques, boards and the dial stay painted in code: a generated image does not keep the Order's
English legible.


## Delivered 2026-10-20, the Eternian kit's furniture and common walls (pasted into the chat as WebP, 1254 px; batch `eternian-2026-10b-furniture.json`)

The six prompts of `PROMPTS-NEEDED.md` section 8 (written at the kit's P3), ten images: the cast block came in five
takes. Processed by `tools/textures/process.py`, wired in `kits/eternian/materials.json` and packed:

| Set | Family | Where |
|---|---|---|
| `concrete.block.relief`, `.b`, `.c`, `.d`, `.e` | `block`, `blockB`-`blockE` | the cast pattern block, one take per placed instance (`src/38-et-alt.js` `ET_ALTS.block`): the block hut, the canal row's ground floor, the court house's screens, the corner turret's ground floor; 1.6 m to the tile (four 40 cm blocks). Take `.e` is a hexagonal interlace, for the civic buildings with hexagonal symmetry (the owner, 2026-10-20) |
| `roof.tile.celadon` | `celadon` | the rich roofs (`etHip` maps each slope along its eave and up its fall; the drawn tile rolls came off), roughness lifted .45; 2.4 m to the tile |
| `ceramic.celadon.crackle` | `glaze`, `f_ceramic` | the villa's planters (full colour); the furniture's ceramic (tinted: the stove's celadon, the masks' terracotta) |
| `reed.mat.woven` | `f_thatch` (new) | the furniture's `thatch` surfaces: the poor's reed mats |
| `cloth.damask.maze` | `f_cloth` | the furniture's cloth on the Eternian page (coverlets, cushions, linen), tinted |
| `wood.timber.stringing` | `f_lacquer` | the court's lacquered pieces (the canopy bed), tinted |

The prompts as written:

### The Eternian kit (`kits/eternian`, P3, 2026-10-20)

The furniture and the common town's walls (the owner: "don't be afraid to ask for textures to punch up the furniture").
The kit's pieces draw on generic tinted detail maps today (`f_cloth` twill, `f_wood`, `f_lacquer`, `f_ceramic` plain
glaze), and its cast block is plain cut stone, so up close the Eternian pieces read as painted boxes. Each lands as a
family in `kits/eternian/materials.json` (no catalog core change), then `python3 tools/textures/pack.py kits/eternian`
and a rebuild. `kits/eternian/KNOWN_ISSUES.md`, "Surfaces waiting on textures", names what each replaces.

##### `concrete.block.relief`
- Kind: surface, tintable. Replaces `block`'s `stone.cut`: the block hut, the canal row's ground floor, the court
  house's screens and walls, the corner turret's ground floor, the cast-block bench. Reuse: any textile-block wall
  (Highlands' Deco, Pylon's render). The biggest win for the poor and common tiers.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall of cast concrete blocks in the manner of Frank Lloyd Wright's textile blocks: a grid of exactly 4 x 4 square blocks with thin recessed mortar joints, every block cast with the same stepped geometric relief, concentric stepped squares crossed by short raised bars, sharp-edged and deep enough to read; purely geometric, no glyphs, no faces, no lettering. Fine sandy aggregate in the faces, a few small casting pores, the odd chipped arris. Near-colourless: pale grey-beige only. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. One tile covers 1.6 metres (four 40 cm blocks).
```

##### `roof.tile.celadon`
- Kind: surface, full colour. Replaces `celadon`'s `ceramic.glaze` on the roofs (the merchant's house, the villa's hall,
  the ministries in P4); `etHip`'s drawn tile rolls (`o.ribs`) come off when it lands. Reuse: any glazed green roof.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a roof of glazed celadon barrel tiles seen from directly above, eight parallel rows of half-round tiles running top to bottom, laid in courses with each tile lapping the one below; the glaze a pale jade green #8fb8a0, pooling darker #6a9a82 in the channels between the rolls and thinning to #b4d0bc on their crowns, a fine crackle in the glaze, a few tiles a shade greener or greyer than their neighbours. Glossy glaze. One tile covers 2.4 metres.
```

##### `ceramic.celadon.crackle`
- Kind: surface, full colour. Replaces `f_ceramic` (the celadon-tiled stove, the poor's clay pots keep terracotta) and
  the garden's celadon planters. Reuse: any celadon ware.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: celadon-glazed stoneware, a thick smooth glaze in pale jade green #8fb8a0 drifting softly to #9cc4ac and #7fae96, crossed by a fine irregular crackle network of thin darker lines #5e8a76, a few tiny pinholes, the glaze pooling a little darker in faint ripples. Glossy. One tile covers 0.5 metres.
```

##### `reed.mat.woven`
- Kind: surface, tintable. Lands as a new family `f_thatch` (the furniture's `thatch` surfaces: the poor's reed mat and
  its bolster). Reuse: any woven floor mat or reed screen (the Islanders, Reedlake).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a floor mat woven of flat split reed strips about 2 cm wide in a herringbone twill, each strip with fine lengthwise fibres and a slightly glossy skin, a few broken strip ends and a few darker bruised strips. Near-colourless: pale straw only. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. One tile covers 0.8 metres.
```

##### `cloth.damask.maze`
- Kind: surface, tintable. Replaces `f_cloth`'s twill on the Eternian page (coverlets, cushions, the bed's panel, the
  court's linen). Reuse: any brocade or damask; with the costume's circuit-maze brocade (LORE.md 6.19) for the
  character kit.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: heavy silk damask, tone on tone: a satin ground woven with a circuit-maze figure, thin right-angled lines that turn, branch and end in small squares like a printed circuit or a key-fret maze, evenly spaced over the whole cloth, never letters or glyphs; the figure shows only by the change of sheen between satin and twill weave, the fine weave visible throughout. Near-colourless: pale grey-white only. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. One tile covers 0.6 metres.
```

##### `wood.timber.stringing`
- Kind: surface, full colour. Replaces `f_lacquer` (the court's pieces: the canopy bed, and the cabinets P4 adds).
  Reuse: any Deco cabinetwork (Highlands' Republic, Pylon's offices).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: dark stained hardwood veneer #4a3426 with a close straight grain running top to bottom under a thin satin lacquer, inlaid with thin straight brass stringing lines #b89a58 about 3 mm wide that divide the surface into tall rectangular panels, two across and three down, each panel's corners stepped inward in two small Art Deco steps; straight lines only, no curves, no figures. One tile covers 1 metre.
```


## Delivered 2026-10-19, the Iziz palace (pasted into the chat as WebP, 1254 px, 1774 x 887 and 793 x 1983; batch `izpalace-2026-10-19.json`)

The five the palace page had no set for, processed by `tools/textures/process.py` and packed into the palace's own pack
(`settlements/iziz/palace/materials.json`, `python3 tools/textures/pack.py settlements/iziz/palace`), wired in
`targets/palace/78r-palace-draw.js`:

| Set | Family | Where |
|---|---|---|
| `patterns/iziz/coffer` | `palCoffer` | the decor-4 ceilings (world tiles of 2.4 m; the plain gold ribs went) |
| `patterns/iziz/fresco-legions` | `palFresco` | the frieze of the feast rooms and the Hall of the Standards (decor 3 and 4): one 2:1 sheet per panel, 1.1 m high |
| `patterns/iziz/bronze-door` | `palDoorLeaf` | the leaves of the decor-4 doors and the great door into the Aula (one sheet per leaf; its dark margin cropped) |
| `patterns/iziz/crater-map` | `palMap` | inlaid in the floors of the map rooms (the Map of the Empire, the Map Rooms of the Legions and the Staff); the map tables stand at its ends |
| `metal.deck.hangar` | `palDeck` | the Depot's working floors (the mech bays, the concourse, the Hangar Lift, the shops, the stores), grey, tinted; three plates to the tile, so 6 m |

## Delivered 2026-10-19, Longsong's depths and interiors (the owner's `longsong.zip` and one pasted WebP, 1254 px, 2172 x 724, 1024 x 1536)

Nine images, processed by `tools/textures/process.py` (batch `longsong-2026-10-19b.json`): `patterns/order/glyph-band` (the 3:1
banner cropped by hand to its two rows and to nineteen glyph pitches, so it wraps; kept whole), `patterns/order/thangka-register`,
`patterns/order/mandala-floor`, `patterns/order/mural-cataclysm` (3:1, not the 4:1 asked: a single frieze, kept whole) and
`patterns/order/rug` (a whole rug with its border: a picture, not a tile) as pictures; `patterns/order/valance` and
`patterns/order/column-paint` wrapped across; `patterns/order/book-spines` and `metal.lead.sheet` tiled. **Wired** in
`settlements/longsong/materials.json`: `thangka` (the great thangka on the White Palace's face), `glyphband` (the Procrastinator's
burning bands), `mandala` (its hall's floor), `lead` (the sealed doors), `valance` (the rich windows). **Not wired yet**: the column
paint, the mural, the rug and the book spines wait for the interiors (`settlements/longsong/PLAN.md` P4).

## Delivered 2026-10-19, Longsong's exterior (pasted into the chat as WebP, 1254 px and 1774 x 887)

Five images from the owner, processed by `tools/textures/process.py` (batch `longsong-2026-10-19.json`, every prompt recorded in each
set's `meta.json`): `patterns/order/glyph-relief` (pattern-cropped, four rows of four panels: 4.4 m a tile), `patterns/order/mosaic-band`
(a band, wrapped across only, `keep_aspect`), `plaster.limewash.red`, `patterns/order/prayer-wheel` (a band, wrapped across only),
`patterns/order/mani-stone`. All tiled on arrival or after the crop (seams 0.7 to 1.3). **Wired:** `settlements/longsong/materials.json`
(families `glyph`, `mosaic`, `redwash`, `wheel`, `mani`): the Great Gate's pylons, the Chapterhouse Court's wall and the stele carry the
glyph panels; the mosaic course is on every building of the Order and round every drum; the Red Palace is the red limewash; the prayer
wheels turn in the repousse band; the mani wall is the carved stones.

## Delivered 2026-10-19, Korona (the owner's twenty images in `Downloads`, batches `korona-2026-10-19.json` and `korona-2026-10-19-cards.json`)

All nineteen prompts of the Korona list (section 7, now removed: the tepui station's nine, the pitcher hollow's ten) came back the
same day and are in the library: `rock.quartzite.tepui`, `ground.quartzite.black`, `ground.peat.black`, `ground.bladder.bed`,
`organic.pitcher.giant`, `organic.pitcher.throat` (wraps across only: its gradient is mapped once down the throat),
`organic.tendril.banded`, `patterns/korona/hum-carving` (tintable), and the cards `card.pitcher.lace`, `card.sundew.great`,
`card.coin.tree`, `card.fan.rainbow`, `card.lacefan.tree`, `card.stormpod`, `card.pitcher.cobra` and `card.pitcher.cobra.b`
(two takes of the cobra lily, both kept for the meadow's variety), `card.pitcher.trumpet`, `card.trap.star`, `card.lure.flower`,
`card.bulb.blood`. Two came off their prompts and are noted in their `meta.json`: `ground.quartzite.black` is pale quartzite with
black patches rather than a black crust (the kit darkens it by vertex colour), and `ground.peat.black` is a rusty moss-and-stick
bog floor rather than black peat (a darker wet peat may still be wanted for the pools' margins). **Not wired:** `biomes/korona` has
no build yet; its `materials.json` takes them when station 1 is built. The reference images are in
`OneDrive/Pictures/krator/korona/`.

## Delivered 2026-10-18 (`Downloads/tex2.zip`, batches `owner-tex2-2026-10-18*.json`)

- **Surfaces:** `rock.coal`, `ground.tar.seep`, `ground.efflorescence`, `rock.malachite`, `rock.quartz.vein`, `rock.cassiterite`, `rock.galena`, `rock.gossan`, `rock.pegmatite` (Resources kit nodes), `glass.bottle.wall` (Post-Apoc), `ground.lagoon.seagrass`, `ground.reef.flat`, `organic.coral.brain` (Ring Sea isles).
- **Cards (nine cells):** `card.seagrass`, `card.creeper.beach`, `card.naupaka`, `card.seagrape`, `card.breadfruit`, `card.tamarisk`, `card.croptree.glossy`.
- **Came unasked, not installed:** an amber mosaic, a Greek-key band, two magenta lattices (arabesque, geometric), an industrial honeycomb grid, a stained-glass rose, a hexagonal ceramic tile, a peeling terracotta wall, a second naupaka-style sheet.

## Delivered 2026-10-14

The owner delivered thirty-five images in seven batches (WebP, 1254 px; the caihua 1774 x 887). Each was processed as `core/materials/PLAN.md` says (batches `tools/textures/batches/owner-2026-10-14.json` and `-cards.json`) and wired; `PLAN.md`, "Delivered 2026-10-14", has the checks and the details. The entries are kept here with their prompts.

#### `ground.travertine.white`
- **Delivered 2026-10-14:** 6.webp. `library/ground.travertine.white`, full colour. Wired: biomes/geyser `ground.tufa` (the Stair), kept at 0.2 of its colour so its painted pools read as pale crust under the shader's own water.
- Kind: tileable material, full colour. Seen from above.
- Used by: the Stair's terraces. Stands in today: `stone.travertine.tufa`, greyed and whitened (Pamukkale's rims are
  whiter and smoother). Reuse: any travertine spring.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Travertine terraces seen from directly above, like Pamukkale: bright white calcite (#f2f0ea) laid down by flowing spring water in scalloped rimstone dams, each dam a smooth rounded lip a hand wide curving in lobes, its outer face draped with fine vertical drip ridges and small stalactite fringes; between the dams shallow pools of pale milky turquoise water (#9ad8d8) over a smooth white floor; faint cream (#e8dcc0) and pale orange-brown (#c8905a) stains where the water slows. Full colour.
```

#### `stone.geyserite`
- **Delivered 2026-10-14:** 8.webp. `library/stone.geyserite`, tinted. Wired: biomes/geyser `sinter` (the cones and beads), in place of ground.clay.popcorn.
- Kind: tileable material, near-colourless (tinted).
- Used by: the geysers' cones and beads. Stands in today: `ground.clay.popcorn` (a badland clay whose nodules read as
  geyserite). Reuse: spring rims, a silica-crusted snag; the Throne's geyser isle.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Geyserite (siliceous sinter) on a geyser's cone seen close up: grey-white silica built up in knobbly beaded crusts like cauliflower and popcorn, rounded beads from a few millimetres to a few centimetres clustered in ridges, a faint pearly sheen on the beads, small dark pits between them, faint buff and salmon stains in streaks. Near-colourless: keep the stains faint so the image reads as grey-white. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `card.streamer`
- **Delivered 2026-10-14:** 7.webp. `library/card.streamer` (nine cells, keyed by unmixing). Wired: biomes/geyser `streamer` (the straight combed clump, flipped onto the ribbon), full colour.
- Kind: cut-out card sheet, 3 x 3 on magenta, full colour; base at the bottom of each cell.
- Used by: the flame streamers in the run-off. Stands in today: procedural strands. Reuse: any thermophile streamer,
  waterweed in a current.

```
A sheet of nine separate cut-out plant sprites in a 3x3 grid on a solid flat magenta background (#ff00ff), square, 2048x2048, each sprite centred in its cell with magenta all round it and nothing crossing into the next cell. Front-on, orthographic, flat even shadowless lighting, no cast shadows, no ground, no text. Each sprite: a clump of long silky streamers of thermophile filaments, the kind that grow in warm runoff from hot springs, combed out straight and parallel by flowing water, rooted together at the bottom of the cell and streaming up to the top, wet and glossy, bright orange (#e0782a) shading to golden (#f0a040) at the tips, a few strands olive-green (#7a8a34); vary the width and the length of the nine clumps. Full colour: not tinted. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the subject; no grey or white background.
```

#### `card.clubmoss`
- **Delivered 2026-10-14:** 9.webp. `library/card.clubmoss` (nine cells, keyed by unmixing). Wired: biomes/geyser `club`, full colour.
- Kind: cut-out card sheet, 3 x 3 on magenta, full colour; base at the bottom.
- Used by: the nodding clubmoss on the warm crust. Stands in today: procedural sprigs. Reuse: any clubmoss or horsetail
  understorey.

```
A sheet of nine separate cut-out plant sprites in a 3x3 grid on a solid flat magenta background (#ff00ff), square, 2048x2048, each sprite centred in its cell with magenta all round it and nothing crossing into the next cell. Front-on, orthographic, flat even shadowless lighting, no cast shadows, no ground, no text. Each sprite: a small clump of nodding clubmoss (Lycopodiella cernua): three to six upright stems like miniature pine trees, each densely clothed in tiny needle-like leaves, yellow-green (#7aa038) with paler new growth, a small pale yellow cone nodding at each branch tip, rooted at the bottom of the cell; vary the heights and the counts between the nine. Full colour: not tinted. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the subject; no grey or white background.
```

#### `card.steamcomb`
- **Delivered 2026-10-14:** 4.webp. `library/card.steamcomb` (nine cells). Wired: biomes/geyser `comb` (one fan, its hub at the cell's foot), grey under the comb palette.
- Kind: cut-out card sheet, 3 x 3 on magenta, full colour; hub at the bottom middle of each cell.
- Used by: the steam combs' fans (they comb water out of a fumarole's steam). Stands in today: procedural filaments.
  Reuse: sea fans, alien filter feeders.

```
A sheet of nine separate cut-out plant sprites in a 3x3 grid on a solid flat magenta background (#ff00ff), square, 2048x2048, each sprite centred in its cell with magenta all round it and nothing crossing into the next cell. Front-on, orthographic, flat even shadowless lighting, no cast shadows, no ground, no text. Each sprite: a fan of very fine, almost hair-thin pale grey-white filaments (#e4e8e0) radiating in a half circle from a small hub at the bottom middle of the cell, like a sea fan or a fine comb, the filaments a little translucent and beaded all over with tiny clear water droplets that catch the light; vary the width and the fullness of the nine fans. Full colour: not tinted. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the subject; no grey or white background.
```

#### `card.strap.pandan`
- **Delivered 2026-10-14:** 10.webp. `library/card.strap.pandan` (nine leaves). Wired: biomes/geyser `strap` (one leaf, flipped onto the frond), full colour.
- Kind: cut-out card sheet, 3 x 3 on magenta, full colour; one leaf per cell, base at the bottom.
- Used by: the stilt pandans' strap leaves (their crowns seen from above are `card.screwpine`). Stands in today:
  procedural leaves. Reuse: screwpines, yuccas, bromeliad leaves.

```
A sheet of nine separate cut-out plant sprites in a 3x3 grid on a solid flat magenta background (#ff00ff), square, 2048x2048, each sprite centred in its cell with magenta all round it and nothing crossing into the next cell. Front-on, orthographic, flat even shadowless lighting, no cast shadows, no ground, no text. Each sprite: a single long strap leaf of a screwpine (Pandanus), standing upright from its base at the bottom of the cell to its tip near the top, the last third drooping a little to one side, narrow and keeled down the middle, its edges finely toothed, glossy green (#4e7432) shading to yellow-green (#8aa040) toward the base; vary the curve and the width between the nine. Full colour: not tinted. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the subject; no grey or white background.
```

#### `feather.flight`
- **Delivered 2026-10-14:** 15.webp. `library/feather.flight`. Wired: kits/fauna `flight` (every wing part's feathers; the runtime picks it by part), with `feather` (feather.plumage) on the bodies.
- Kind: tileable material, near-colourless (tinted by each bird's vertex colours; a triplanar detail map).
- Used by: every bird's folded and spread wings (`kits/fauna/KNOWN_ISSUES.md`: "smooth white hens and ducks read as
  plastic until the `feather.plumage` and `feather.flight` sets arrive"). `feather.plumage` is delivered (not yet wired as a
  `feather` family in `kits/fauna/materials.json`); this is its partner. Stands in today: nothing (flat vertex colour).
  Reuse: wings on banners and crests, fletching, feather fans.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Folded bird flight feathers seen from above, as on a closed wing: long primary and secondary feathers about 25 cm long lying parallel and overlapping like roof shingles, each with a visible pale central shaft, smooth vanes and a slightly ragged tip, narrow dark gaps between them. Light neutral grey so it can be tinted. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `patterns/islander/gable-west`
- **Delivered 2026-10-14:** 31.webp (and 34.webp, a second board: `patterns/islander/gable-west-b`). Wired: kits/islanders `patGableW`; the variant `patGableW2` on the rumah gadang.
- Kind: pattern sheet, repeats both ways. Family `patGableW`: the West's (Batak) gable boards. Stands in: a canvas.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a painted and lightly carved Batak gable board (gorga): on a red earth (#9a2a1e) ground, pairs of large interlocking spirals drawn as bold black (#1e1a18) lines edged in white (#efe6d2), a white lozenge between each pair with a black diamond at its heart, and toothed borders of black triangles between thin white and black bands. Hand-painted on adzed wood, slightly worn and uneven. The pattern repeats horizontally and vertically. Full colour.
```

#### `patterns/islander/gable-east`
- **Delivered 2026-10-14:** 14.webp (and 35.webp, a second take: `patterns/islander/gable-east-b`; 14 tiles exactly and is the main one). Wired: kits/islanders `patGableE`; the variant `patGableE2` on the great uma.
- Kind: pattern sheet, repeats horizontally. Family `patGableE`: the East's (Kautoa, Sumba) woven facades; also one of the
  ikat stand-ins on the weaver's rail. Stands in: a canvas.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a woven split-bamboo house facade as on an Ede or Sumba house: a cream (#e6d8b8) woven field in horizontal bands, alternating rows of large nested diamonds in black (#1e1a18) and ochre (#c8922e) with a small dark red (#6e1a12) heart, and rows of triple zigzag lines, thin black bands between the rows, visible weave in every strip. The pattern repeats horizontally. Full colour.
```

#### `patterns/islander/kowhaiwhai`
- **Delivered 2026-10-14:** 13.webp. Wired: kits/islanders `patBand` (0.72 m a sheet: one scroll band in 0.36 m).
- Kind: pattern sheet, a band that repeats horizontally. Family `patBand`: rafter and beam bands. Stands in: a canvas.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Maori kowhaiwhai rafter painting: flowing white (#efe6d2) koru scrolls outlined in black (#1e1a18) on red earth (#9a2a1e), each scroll's stem curling into the next in a continuous running pattern, painted on smooth wood. The pattern repeats horizontally. Full colour.
```

#### `patterns/islander/storyboard`
- **Delivered 2026-10-14:** 20.webp. Wired: kits/islanders `patStory`.
- Kind: pattern sheet, two registers, repeats horizontally. Family `patStory`: the Palauan-style gable relief. Stands in:
  a canvas.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Palauan bai storyboard, a carved and painted gable relief in two registers between black and white toothed bands: in the upper register a red canoe with five black paddlers under a white full moon, in the lower one red and white fish and black frigate birds in flight, outlined black (#1e1a18) on an ochre (#c8922e) ground, the relief shallow and hand-cut. The pattern repeats horizontally. Full colour.
```

#### `patterns/islander/weave`
- **Delivered 2026-10-14:** 12.webp. Wired: kits/islanders `patWeave`.
- Kind: pattern sheet, repeats both ways. Family `patWeave`: the East's woven walls; also an ikat stand-in. Stands in: a
  canvas.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on panel of a woven split-bamboo wall: flat strips about four centimetres wide in a twill, pale natural bamboo (#d8c294) and smoked dark strips (#6a5236) stepping into a pattern of nested diamonds, the strips' edges catching a little light. The pattern repeats in both directions. Full colour.
```

#### `patterns/islander/medallion-moon`
- **Delivered 2026-10-14:** 11.webp (the owner delivered it, so `patterns/common/medallion-moonface` was not tried). Wired: kits/islanders `medMoon`.
- Kind: single panel, centred with clear margin (map once). Family `medMoon`: the moon discs on the West's hall and the
  chief's house. Stands in: a canvas. Try first: `patterns/common/medallion-moonface` (in the library, unwired, noted as
  fit for the Islanders' white island moon); if it serves, wire it and drop this entry.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of one round painted emblem, centred, clear margin: the white island moon, a pale full moon (#f6f0e2) with soft grey seas, on a sea-teal (#2a7a7a) disc ringed with white shell discs, inside a black (#1e1a18) ring and an ochre (#c8922e) rim, painted on wood with a little wear. A single motif, not a repeat. Full colour.
```

#### `patterns/islander/hinggi`
- **Delivered 2026-10-14:** 16.webp. Wired: kits/islanders `patHinggi`, the four cloths on the Kautoa weaver's rail (63-ie-trade.js).
- Kind: pattern sheet, repeats horizontally. **New prompt** (none existed): the ikat cloths drying on the Kautoa
  weaver's rail (`ie-weaver`, `63-ie-trade.js`; the weaver's note names indigo and morinda vats). Stands in today:
  `patGableE`, `patWeave` and `tapa`. The kit's palette has no indigo, so #23304a is chosen here.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Sumba hinggi, a hand-woven warp-ikat cloth: the motifs were dyed into the threads before weaving, so every edge is soft and feathered along the vertical threads. Horizontal registers mirrored about the middle of the cloth: wide bands of stylised horses with riders, deer, roosters and crayfish in cream (#e6d8b8) and ochre (#c8922e) on a deep indigo ground (#23304a), separated by narrow bands of small hooked diamonds and stripes in morinda red (#9a2a1e) and dark red (#6e1a12), with thin black (#1e1a18) lines between the bands. Visible plain weave, slightly faded and uneven dye. The pattern repeats horizontally. Full colour.
```

#### `patterns/scyvoi/applique-roof`
- **Delivered 2026-10-14:** 17.webp. Wired: kits/scyvoi `patRoof`, the three Tibetan tents' roofs (patApp stays on walls and bands).
- Kind: pattern sheet, repeats both ways, full colour. **New prompt** (`kits/scyvoi/KNOWN_ISSUES.md`: "not asked for
  yet").
- Used by: the Tibetan tents' roofs. Stands in today: the dense blue appliqué sheet (`patApp`,
  `patterns/scyvoi/applique-blue`); the references show a white roof sewn with a few large blue knots. Colours from
  `SVPAL` (`26k-kit.js`: cream felt, indigo).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Tibetan appliqué tent roof: plain heavy white-cream cotton (#f2ece0) sewn with a few large endless knots cut from indigo cloth (#23345a, a little lighter #2a3c66 where the cloth is worn), each knot about a fifth of the frame across with a thin cream couched outline and visible running stitches, the knots spaced widely in a half-drop grid with plenty of plain white cloth between them; faint fold creases and a little smoke grey along the seams. The pattern repeats in both directions. Full colour.
```

#### `metal.bronze.cast`
- **Delivered 2026-10-14:** 18.webp. Wired: settlements/iziz `cityBronze` (MAT.bronze, bronzeDark: the statues) and `cityBrass` (vpGilt, vpBrass).
- Kind: tileable material, near-colourless (tinted). Isotropic: the statues' kit UVs stretch with each instance's
  scale, so the image must have no direction.
- Used by: the heroic statues (`izBronze`, `izBronzeCyl`, `izBronzeD` on `MAT.bronze`, `bronzeDark`) and the embassy's
  `vpGilt` and `vpBrass`. Stands in today: plain metal (`metal.bronze` is a riveted, seamed panel: wrong on a cast
  figure). Reuse: Ys' Citadel spires (`hkVerd`, now the riveted `metal.bronze.verdigris`; a plain patina suits them
  better), any statue, bell or cast fitting.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Cast bronze surface of a large outdoor statue: smooth cast metal with very fine casting porosity and a soft hammer-dressed undulation, a thin warm brown patina with small mottled patches of pale green verdigris gathered in the hollows; no seams, rivets, panels, letters or edges, isotropic with no direction. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `concrete.rust.streaked`
- **Delivered 2026-10-14:** 19.webp. Wired: settlements/iziz `cityConcRust` (MAT.concRust). Ys took its own sea version (30.webp).
- Kind: tileable material, near-colourless (tinted); vertical streaks run down the image.
- Used by: `MAT.concRust`, the rust-streaked skyscraper skin (112k triangles). Stands in today: the procedural map (no
  library concrete carries the streaks). Ys asks for a salt-sea version of the same surface: `concrete.rust.streaked.sea`
  in section 2.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Weathered poured concrete stained by rust: smooth grey board-formed concrete with faint horizontal formwork lines and small round tie holes, long vertical rust-brown streaks and drips running down from small rusted bolts near the top edge, water stains and a little grime in the board joints. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

---

#### `patterns/highlands/harlequin-red`
- **Delivered 2026-10-14:** 25.webp. Wired: settlements/highlands `hHarlR`.
- Kind: pattern sheet. Used by: `MAT.hHarlR` (`hTentHR`).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of glazed harlequin roof tile: a field of diamond lozenges, each a cream (#d8cfbe) diamond with its points touching the cell edges, set in a deep red (#9a2420) ground, with a thin gold (#c89a30) seam line just inside each diamond's edge and a small soft pale glint on the upper half of each. The pattern repeats in both directions. Full colour, glossy glazed look.
```

#### `patterns/highlands/harlequin-dark`
- **Delivered 2026-10-14:** 24.webp. Wired: settlements/highlands `hHarlGt`.
- Kind: pattern sheet. Used by: `MAT.hHarlGt` (`hTentHG`, `hBulbHG`).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of glazed harlequin roof tile: a field of diamond lozenges, each a mid green (#5f9a50) diamond with its points touching the cell edges, set in a dark bottle-green (#1f5a40) ground, with a thin gold (#c89a30) seam line just inside each diamond's edge and a small soft pale glint on the upper half of each. The pattern repeats in both directions. Full colour, glossy glazed look.
```

#### `metal.rust.heavy`
- **Delivered 2026-10-14:** 23.webp. Wired: settlements/ys `rust` and `pipeRust` (79z gives pipeRust world UVs).
- Kind: tileable material, full colour (not tinted); one tile = 2 m.
- Used by: the struts, legs, pipes and iron of the drowned Ancients (`MAT.pipeRust`, the Conocylinder's strut ring, the
  Capsule Stalks' tubes). Stands in today: the procedural rust.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Heavily corroded steel plate, decades in salt water and spray: flaking layers of orange, red-brown and near-black rust, blistered and scaled, pits and holes eaten through in places showing dark shadow beneath, lines of rusted rivets along a plate seam, a few barnacle clusters and white salt crust at the edges. Keep the rust muted and even in brightness so it reads at a distance as a dark red-brown surface rather than a bright orange one.
```

#### `concrete.rust.streaked.sea`
- **Delivered 2026-10-14:** 30.webp. Wired: settlements/ys `concreteR`.
- Kind: tileable material, full colour (not tinted); one tile = 8 m across and 8 m up; the streaks run strictly down.
  (`MATERIAL-PROMPTS.md` names it `concrete.rust.streaked`; renamed here because Iziz's tintable inland version, section 1,
  holds that id. If one image is to serve both, deliver Iziz's and tint it rusty on Ys.)
- Used by: the ruined concrete of the Monolith, the Warden and the stumps (`MAT.concreteR`) and the Conocylinder stumps'
  rust skin (`MAT.rust`). Stands in today: `concrete.ancient` (clean board marks) and the procedural rust.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Board-formed grey concrete of a tall ruined tower, seen face-on, weathered for centuries beside the sea: long rust streaks running straight down the face from rows of corroded fixings and rebar ends, orange-brown bleeding into dark brown, between them pale salt bloom and grey-green algae staining, small spalls where the concrete has broken off round rusting bars, hairline cracks, the board marks still faintly visible. The streaks run strictly vertical (down the image) so the tile can run up a wall. Keep the base concrete a muted mid grey and the rust a muted orange-brown, with no single streak so distinct that it would repeat visibly on a 300 m tower.
```

#### `hide.sleek`
- **Delivered 2026-10-14:** 22.webp (mid-brown, processed muted 0.8). Wired: kits/fauna `sleek`.
- Kind: tileable material, near-colourless (tinted).
- Used by: the `sleek` family: horse, mule deer, cattle, water buffalo, dromedary, coyote, arena tiger, grazer, stalker,
  strider. Stands in today: `hide.strider` (lighter and streakier than a sleek coat). Reuse: hair-on hide on saddle skirts,
  drum skins, quivers, upholstery.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Short sleek animal coat seen close up, as on a horse or a deer: very short dense glossy hairs all lying in one direction, faint swirls where the hair changes direction, a soft sheen along the hair, no spots, stripes or markings. Light neutral warm grey-tan so it can be tinted. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `skin.smooth`
- **Delivered 2026-10-14:** 21.webp. Wired: kits/fauna `skin`.
- Kind: tileable material, near-colourless (tinted).
- Used by: fire salamander, bay swimmer, sky ray, pig (tinted pink), the frilled and pit lizards' bellies. Stands in
  today: `hide.leather033c` (the `skin` family). Reuse: eels, frogs, cave creatures, scaleless fish, oiled leather.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Smooth moist animal skin as on a salamander, a frog or a whale: fine pores, soft wrinkles and creases in loose bands, a few tiny raised bumps, slightly glossy, no scales and no hair. Neutral mid grey so it can be tinted. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

---

#### `patterns/tribal/formline`
- **Delivered 2026-10-14:** 2.webp. Wired: settlements/highlands `formF`, the frieze boards of every branch (a 0.5 m panel).
- Kind: pattern sheet, full colour, repeats horizontally. Highlands' Tribal (Northwest-coast) branch; the catalog's
  `Painted` formline colours. Listed "prompted earlier and still owed" in `PLAN.md` (catalog audit). **Check:**
  `patterns/republic/folk-formline-a`/`-b` and the friezes `patterns/highlands/frieze-nw-totemic`, `frieze-asian-nw` may
  already serve. A white-ground variant: swap the cedar ground for white (#efe7d6).

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of Northwest-coast formline painting on cedar: bold swelling black (#171311) formlines with ovoids and U-shapes, the inner shapes in red (#b3322a) and teal (#2e9488), on a cedar-wood ground (#b27a4c, shading to #8a5634), hand-painted and slightly worn, the wood grain faintly showing. Abstract: no readable figures. The pattern repeats horizontally. Full colour.
```

#### `patterns/highlands/caihua`
- **Delivered 2026-10-14:** 1.webp (three bands; one installed). Wired: settlements/highlands `hCaihua`, mapped once per bay. The four friezes stay unused.
- Kind: pattern sheet, a long band about 8:1, full colour, repeats horizontally. Highlands' painted beams. **Check:** the
  four wide friezes delivered 2026-10-03 (`frieze-asian-nw`, `frieze-teal-gold`, `frieze-cloud-lotus`,
  `frieze-nw-totemic`) were filed as caihua candidates and are not used yet; if one reads as caihua, wire it instead.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of a Chinese painted beam (caihua), a long horizontal band about eight times wider than tall: ground blue (#3a6aa8) with green (#3f7a4a) stripes along the top and bottom edges. At each end a teal (#2e9488) block holding a large whorl-flower of concentric rings in white (#efe7d6), teal, blue and ochre (#d19a3a), with black (#201a18) petal scrolls and a smaller whorl either side. In the middle a long white-edged panel with pointed ends, red (#b3322a) inside, filled with six ochre cloud scrolls; ochre dots at the joints and a thin black outline. The pattern repeats horizontally. Full colour, painted.
```

#### `wool.fleece`
- **Delivered 2026-10-14:** 33.webp. Wired: kits/fauna `fleece`, the sheep's wool. `surface.fleece` stays the eastern highlands' woolly plants (it was never on the fauna).
- Kind: tileable material, near-colourless. Fauna: sheep, yak undercoat, goat kids; reuse fleece rugs, felt, saddle
  pads. **Check:** `surface.fleece` (delivered for the eastern highlands' woolly plants, reuse "sheepskin, felt, any
  woolly plant or animal coat") may serve.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Sheep's fleece on the living animal seen close up: dense crimped wool staples about 5 cm long packed side by side, each a twisted lock with a slightly darker weathered tip, small dark gaps between the locks, a few bits of dry grass caught in it. Off-white, evenly muted. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

#### `card.grass.panic`
- **Delivered 2026-10-14:** 29.webp (nine base-anchored tufts). Wired: biomes/geyser `grass`, grey under the panic grass palette. The reeds stay procedural.
- Kind: cut-out card sheet, 3 x 3 on magenta, near-grey green (tinted); **base on the bottom edge of each cell**. New
  prompt. `biomes/geyser/KNOWN_ISSUES.md`: "the grass and the reeds are procedural: the library's grass and reed cards are
  centre-anchored, and the kit's tufts stand on the card's bottom edge. A base-anchored panic-grass card would do."
  **Check:** `card.grass.dry` (asked for "standing up from the bottom of each cell") may already be base-anchored. The
  reeds want the same fix (`card.reed`).

```
A sheet of nine separate cut-out plant sprites in a 3x3 grid on a solid flat magenta background (#ff00ff), square, 2048x2048, nothing crossing into the next cell. Front-on, orthographic, flat even shadowless lighting, no cast shadows, no ground, no text. Each sprite: a tuft of panic grass, a loose fountain of narrow soft blades arching outward and a few open airy seed panicles on thin stems, the tuft's base sitting exactly on the bottom edge of its cell (not floating in the middle), its top reaching about nine tenths of the cell's height; vary the height, the spread and the number of panicles between the nine. Plain muted grey-green so the sprites can be tinted. Hard clean edges against the magenta, no anti-aliased fringe of other colours. No magenta, pink or purple anywhere in the subject; no grey or white background.
```

#### `patterns/scyvoi/salamander-ember` and `patterns/scyvoi/salamander-dun`
- **Delivered 2026-10-14:** 28.webp (ember) and 26.webp (`patterns/scyvoi/salamander-dun`). Wired: kits/fauna `salEmber`, `salDun`, a new FULL-colour slot in the runtime, by variant.
- Kind: pattern sheets, full colour, repeat both ways. New prompts. `kits/fauna/KNOWN_ISSUES.md`: the salamander's
  markings are vertex colours on 16-sided rings and read blocky up close; "a painted skin sheet would be finer". Colours
  from `faSalSkin` (`kits/fauna/krator-fauna-mounts.js`). **Check:** the fauna kit maps grey detail sets under vertex
  colours and has no hook for a full-colour skin; the salamander needs UVs and a slot first.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: The back skin of a giant fire salamander seen from above: smooth, moist, slightly glossy skin with fine pores and soft wrinkles, no scales and no hair, fire-black (#161414) with irregular rounded blotches of ember orange (#f07418) and amber (#f4a020) of different sizes, some merging into short broken stripes running along the body, the blotches' edges soft. The pattern repeats in both directions. Full colour.
```

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: The back skin of a giant fire salamander seen from above: smooth, moist, slightly glossy skin with fine pores and soft wrinkles, no scales and no hair, dun red-brown (#5a2414) crossed by regular narrow bands of saffron (#d8a028) and gold (#e8c040) running across the body, the bands slightly broken and uneven at their ends. The bands run left to right across the image. The pattern repeats in both directions. Full colour.
```

#### `patterns/iziz/sun-banner` (a periodic redo)
- **Delivered 2026-10-14:** 27.webp: repeats exactly (two periods each way). Replaced the old sheet; kits/mechs tiles it now (mechs-runtime.js).
- Kind: pattern sheet, full colour, must repeat exactly. `kits/mechs/KNOWN_ISSUES.md`: the delivered sheet "is not
  periodic"; banners show a window from one tile, so one wider than 1.8 m or taller than 1.3 m would clamp. **Check:** no
  banner is that large today. The first prompt was not kept verbatim (`chatgpt-2026-10g-mechs.json` records its gist);
  this one is rebuilt from it.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of hand-woven Iziz banner cloth with a visible plain weave, slightly faded and uneven dye: cream (#f1dba6) sixteen-rayed suns in a half-drop grid on Iziz orange (#e07a2a), each sun outlined in deep red (#9c2d2d), with teal (#2f8f8a) stripes running along the top and bottom of each row of suns. Exactly two suns across and two rows down, so the sheet repeats exactly in both directions. Full colour.
```

#### `patterns/common/grime-streaks`
- **Delivered 2026-10-14:** 32.webp: 20 x 8 cells on white (the prompt asked 16 x 8 on transparent). Installed only: the breakup hook's grime parameter is not built.
- Kind: a mask atlas, greyscale, 16 cells across by 8 down (each cell twice as tall as wide). New prompt (`PLAN.md`,
  "Culture pattern sheets", Shared; `TODO.md`: "One generated image; prompt to write in PLAN.md"). Each opening, sill or
  cornice picks a cell by hash. **Check:** the `grime` parameter on `breakup` that reads it is not built yet.

```
A sheet of 128 separate grime streak masks in a grid of 16 columns by 8 rows, square, 2048x2048, each cell twice as tall as it is wide, on a solid flat pure white background. Front-on, flat, even, shadowless lighting; no text, no border, no grid lines. Each cell holds one vertical stain as on a wall below a window sill or a cornice: it starts at the top edge of its cell as a soft band and runs down, fading out before the bottom edge, nothing crossing into the next cell. Vary them: soot, damp, rust run-off, narrow drips, wide washes, single, forked and several parallel runs, some short, some long. Greyscale only, from pale grey to near-black where the stain is strongest, no colour at all.
```

#### `patterns/reedlake/reed-lattice` (cut-out)
- **Delivered 2026-10-14:** 5.webp. `patterns/reedlake/reed-lattice`, an alpha cut-out. Wired: settlements/reedlake `rlLattice`.
- Kind: cut-out pattern sheet on magenta, full colour, repeats both ways. The mudhif fronts' open diamond lattice
  (`MAT.rlLattice`, `74-rl-mat.js`); `PLAN.md` "Reed Lake" prompted it on a dark key and it never came. **Check:** the
  procedural alpha lattice works and no known issue asks for it; the cut-outs stay procedural because the delivered reed
  sheets are opaque, so this is only worth it on magenta.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of an open diamond lattice, like the front of a reed mudhif: flat reed strips crossing diagonally at 45 degrees in both directions, spaced so the gaps are square diamonds that show a solid flat bright magenta (#ff00ff) background, so the lattice can be cut out. One set of strips is straw gold (#c9b06a), the other slightly darker (#b89c5a). A thin dark brown shadow line (#3c2814) runs along one edge of each strip. No magenta, pink or purple anywhere in the strips. The pattern repeats in both directions. Full colour.
```

#### `patterns/reedlake/fringe` (a cut-out redo)
- **Delivered 2026-10-14:** 3.webp. The cut-out redo replaced `patterns/reedlake/fringe`. Wired: settlements/reedlake `rlFringe`.
- Kind: cut-out pattern sheet on magenta, full colour, repeats horizontally. The delivered `fringe` is on a dark ground
  and opaque, so the eave fringe (`MAT.rlFringe`) stays procedural. **Check:** as the lattice above.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative panel of loose reed ends hanging from an eave: about seventy thin, slightly curved strands, each hanging straight down from the top edge. Lengths are uneven, between half and full height. Each strand leans a little to one side. The strands are pale straw (#cbb36e) or darker straw (#b39c5c), spread randomly on a solid flat bright magenta (#ff00ff) background, so they can be cut out. The strands end ragged and loose. No magenta, pink or purple anywhere in the strands. The pattern repeats horizontally. Full colour.
```

---

## Delivered 2026-10-19, the Oidong Valley and two Northern Highlands cards (pasted into the chat as WebP, 1254 px and 1536 x 1024)

Fifteen images from the owner, processed by `tools/textures/cards.py` and `process.py` (batches `oidong-cards-2026-10.json` and
`oidong-surfaces-2026-10.json`, every prompt recorded in each set's `meta.json`).
- **Cards (magenta keyed, 1024 px):** `card.lily.iridescent`, `card.peyote`, `card.mooncap`, `card.beads.bell`, `card.heartleaf`,
  `card.lace.birch`, `card.blossom.cherry`, `card.giantpad`, `card.sunwheel`, `card.staghorn` (rotated a quarter turn so its base is
  at the top: a frond card's v runs along it).
- **Surfaces:** `bark.marble` (full colour), `bark.bamboo.jade` (`keep_aspect`, 1:2), `bark.cedar.red`, `organic.chalicecap`,
  `organic.mossball`.
- **Wired:** `biomes/oidong/materials.json` (the cards by material slot through `BIO.libSwap`; the surfaces by family) and
  `biomes/nhighlands/materials.json` (`staghorn`, `wheel`); `biomes/oidong/KNOWN_ISSUES.md` and `biomes/nhighlands/KNOWN_ISSUES.md` updated.
- **Kept the kit's own:** the ribbed lotus stalks and the daisies, the iridescent bark canvases, the haze blossom's and the wisteria's cards.

## Delivered 2026-10-18, the Beast Riders kit and two more (pasted into the chat as WebP, 1254 px)

Batches `tools/textures/batches/owner-2026-10-18-beast-riders.json` (surfaces, `process.py`) and
`owner-2026-10-18-beast-riders-cards.json` (the card, `cards.py`); sets in `core/materials/library/`.
- `straw.bedding`, `wood.guano`, `ground.stable.yard`: kits/beast-riders (`materials.json`). `wood.guano`'s drips are
  top-heavy in the source, so a tall surface shows a band of drips each tile.
- `rock.sandstone.bedded.red`: for settlements/pinnacle-rock, not built yet: in the library only until it is wired.
- `card.crop.indigo`: for kits/crops (Jungle indigo): in the library only until the Crops kit wires it.

## Delivered 2026-10-19, necanyons

Five prompts of section 6, pasted into the chat as 1254 px WebPs: `ground.slickrock`, `rock.sandstone.varnish` (batch
`necanyons-2026-10-19.json`) and `card.carnivore.monkeycup`, `organic.trap.lobe`, `card.carnivore.sundew` (batch
`necanyons-2026-10-19-cards.json`, keyed off magenta and kept whole, anchor `none`). The sundew's glandular hairs came hot
pink, close to the key: keyed with `spill: all`, which turns the pink left in them red, as the prompt asked. Wired in
`biomes/necanyons/materials.json`.

## Delivered 2026-10-18, the Throne's new flora

Section 6's six prompts, pasted into the chat as 1254 px WebPs: `ground.moss.crimson`, `organic.cap.medusa`, `organic.coil.ribbed`
(batch `throne-flora-2026-10-18.json`) and `card.blade.pyre`, `card.fan.lace`, `organic.lattice.cage` (batch
`throne-flora-2026-10-18-cards.json`, keyed off magenta and kept whole: `cards.py` anchor `none`, so the sheets' cells stay
equal thirds and the lattice still tiles). Wired in `biomes/throne/materials.json` (`ground.velvet`, `cap.medusa`, `bark.coil`,
`card.pyreblade`, `card.lacefan`, `card.lattice`). Reused, not owed: the chalice stalk, moss domes and geode shells keep
their procedural or existing surfaces; the braid cap stays on the tinted parasol skin.

## Delivered 2026-10-18, crops

Twelve prompts delivered (13 pasted images; the owner's numbering): `card.crop.plume`, `card.crop.clover`, `card.crop.bean`, `card.crop.grainhead`, `card.crop.rosette`, `card.crop.umbrella` (came as a papaya-like spotted trunk with a cut-leaf crown; kept), `card.orchard.broad`, `card.crop.tea`, `card.sunthorn`, `card.orchard.small`, `card.crop.palmate` and `ground.tilled`, all in `core/materials/library/` (batches `crops-2026-10-18-cards.json`, `crops-2026-10-18-ground.json`). **Not wired:** the crops kit is not built yet; no `materials.json` names them. The grain and plume cards carry a faint pink spill (they are tintable, so the tint covers it). One extra image (grey-silver leaf sprays with a pink fringe, image 11) was not used: it duplicates `card.orchard.small`.

Second delivery 2026-10-18 (images 14 to 21; batch `crops-2026-10-18-cards2.json`): `card.crop.flax`, `card.crop.nettle`, `card.crop.cotton`, `card.mushroom.pale`, `card.crop.annatto` (two takes came; the second, image 19, is installed, the first, image 18, is unused), `card.crop.woad`, `card.crop.saffron` (lilac-white as asked; keyed with `spill: edge` to keep the lilac). Not wired, as above.


## Stale notes found in the sweep (already delivered)

- `biomes/ehighlands/KNOWN_ISSUES.md` still says `ground.puna` is not delivered: it is (`library/ground.puna`).
- `biomes/throne/KNOWN_ISSUES.md` (the geyser isle) still points at the sinter and mat gaps: `ground.sinter` and
  `ground.mat.thermal` are in the library.
- `TODO.md`'s Girder "four texture gaps (leafy, web, ghostwood, prism gum)": three have sets in `girder/materials.json`;
  the web stays procedural by choice (`PLAN.md`, Girder hookup).
- `settlements/ys/KNOWN_ISSUES.md` says the Ancient towers' `MAT.white` has "no prompt": it binds to `metal.ancient.white`
  since 2026-10-06; the rust is section 2 above.
- `feather.plumage` is delivered but `kits/fauna/materials.json` has no `feather` family yet (wiring, not an image).

## The Eternian kit and the Sanctum (`kits/eternian`, `kits/ancients` target `sanctum`): delivered 2026-10-20

The True Heirs' court (`LORE.md` §6.19, `kits/eternian/PLAN.md` §2 and §10): translucent stone in bronze tracery, the
talking heads, the sign. The arcology draws all of these procedurally until they arrive. Reuse first, no prompt needed:
`metal.bronze`, `metal.bronze.cast`, `metal.gold`, `metal.pewter` (the heads' metals by rank), `roof.scale.gilt` (the
court's fish-scale roofs, tinted per metal), `metal.ancient.white` (the kept host), `glass.clear` (the surviving plate
glass).

#### `stone.onyx`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in library/stone.onyx; wired in kits/ancients (the Sanctum target, family `snOnyx`: the bays' onyx, glowing). For kits/eternian: its `materials.json` at P1.
- Used by: the bays' and the court's lights behind the bronze tracery (lit from behind by the cyan strips). Reuse: any
  palace, temple or bath that glazes in stone.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a thin polished slab of honey onyx cut across its layers: soft wavy parallel bands running mostly horizontally, cream (#efe4c8) through pale honey (#d9b884) to amber (#b7884a), a few fine milky-white veins (#f6f1e6) crossing the bands at a shallow angle, faint cloudy depth in the paler bands. Polished but shown matte: no reflections, not backlit. One tile covers 1 metre. Full colour: not tinted.
```

#### `stone.alabaster`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in library/stone.alabaster; wired in kits/ancients (`snAlab`: the Withdrawn's bays). For kits/eternian: its `materials.json` at P1.
- Used by: the court's palest lights, the Withdrawn's blind bays, lamp shades. Reuse: any culture's translucent lamps.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a polished slab of white alabaster: a soft waxy near-white (#f1ece2) with large cloudy drifts of cream (#e4dccd) and pale grey (#d6d0c4), a few fine thread-like grey veins (#c2bbae) wandering across it, a faint granular depth. Shown matte: no reflections, not backlit. One tile covers 1 metre. Full colour: not tinted.
```

#### `metal.titanium`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in library/metal.titanium; wired in kits/ancients (`snTitan`: the colossus). For kits/eternian: its `materials.json` at P1.
- Used by: the colossus on the Sanctum's crown and the Heirs' metal figures (the owner's Gagarin reference). Reuse:
  any polished modern metal monument.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: brushed and lightly polished titanium plate: fine straight horizontal brushing in a cool mid grey (#9aa1a8), broad soft clouds of very faint straw and blue heat tint (#a8a08a, #8c9aae) drifting across it, a few flat panel seams (#6d737a) dividing it into large rectangles. No rivets, no rust, no scratches, no dents. One tile covers 4 metres. Full colour: not tinted.
```

#### `patterns/eternian/screen-pierced`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in patterns/eternian/screen-pierced and screen-pierced.b (a second take, an alternate per bay; cards.py, keyed); wired in kits/ancients (`snScreen`, `snScreenB`: the Sealed House). For kits/eternian: its `materials.json` at P1.
- Used by: the pierced bronze screens where a wall must breathe, the sealed bays of the Withdrawn. A cut-out:
  `cards.py` keys the magenta to alpha.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a pierced cast-bronze screen: a continuous geometric lattice of interlocking stepped squares and right-angle maze turns, like a circuit board drawn as Art Deco fretwork, the bars about one fortieth of the tile wide, every opening cut clean through to a solid flat bright magenta (#ff00ff) background. The bronze is a warm polished brown-gold (#9c7a3c) with slightly darker bevelled edges (#6e5428). No curves, no animals, no faces, no letters or glyphs. No magenta, pink or purple in the bronze, no grey or white background. The pattern repeats in both directions. Full colour: not tinted.
```

#### `patterns/eternian/talking-heads`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in patterns/eternian/talking-heads; wired in kits/ancients (`snFaces`: the terminals, one cell each, the deranged in the bottom row's middle). For kits/eternian: its `materials.json` at P1.
- Used by: the Ancient terminal faces the Machine Talkers wake (the petition walls, the gates, the Regent's hall). A
  sheet of nine; the build cuts the cells.

```
A sheet of nine separate screen panels in a 3x3 grid, square, 2048x2048, each panel filling its cell edge to edge, a thin black gap between the cells. Front-on, orthographic, flat even lighting, no reflections, no text, no watermark. Each panel: a dark glass display (#0b1215) showing a calm, serene face drawn in glowing cyan line art (#39d6e8), built from flat faceted planes like an Art Deco cubist sculpture: closed eyes as two downward-curved lids, a straight nose, a small closed mouth, a stepped geometric headdress, faint horizontal scan lines across the glass. Eight of the nine are calm and differ in face (long, broad, aged, young, male, female) and headdress. The ninth is subtly deranged: the same kind of face with one eye open, its lines doubled and slipping sideways, a few horizontal tear bands, still cyan only. No red, no skulls, no snarls, no sun rays, no letters. Full colour: not tinted.
```

#### `patterns/eternian/sign`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in patterns/eternian/sign; wired in kits/ancients (`snBanner`: the banners). For kits/eternian: its `materials.json` at P1.
- Used by: the State's banners on the gates and walls (the sign, `LORE.md` §6.19: a gold face with its eyes closed on
  black, green highlights). Not tiled.

```
A flat, front-on hanging banner, portrait, 1024x2048, filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette. No perspective, no text, no letters, no watermark. A matte black cloth field (#141416). In the upper middle, a large serene face in gold (#d8b24a) with its eyes closed, built from flat faceted planes in the Art Deco cubist manner, a stepped Deco headdress above it; green (#3f8a5a) highlights pick out the planes of the cheeks and brow and draw a thin line under the closed lids. Below the face a narrow vertical band of gold right-angle maze pattern, like a circuit board, runs down to the hem; a thin gold border just inside the edge. Faint woven and embroidered cloth texture. No sun rays or ray halo, no red, no skull, no weapons. Full colour: not tinted.
```

#### `patterns/eternian/circuit-maze`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in patterns/eternian/circuit-maze, .b and .c (two extra takes, alternates per bay); wired in kits/ancients (`snMaze`, `snMazeB`, `snMazeC`: the balconies' fascias, the crown rim). For kits/eternian: its `materials.json` at P1.
- Used by: the circuit-maze brocade (rank by the number of turns), stone bands on the ministries, the banners' edges.
  Tinted per use: gold on black for the court, white on black for the ministers. Reuse: the Ancients' own trim.

```
Seamless tileable texture, 2048x512, the pattern repeating horizontally. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge. Material: a woven brocade band of a right-angle maze pattern like an Ancient circuit board: continuous lines turning at right angles, small square pads and stepped corners, laid out as a running border between a straight rule above and below; the lines light (#e8e6e0) on a near-black ground (#1a1a1c), a faint woven texture. Geometric only: no glyphs, no letters, no faces. Near-colourless: greys only, so it can be tinted.
```

#### `patterns/eternian/face-frieze`
- **Delivered 2026-10-20** (pasted; batches `eternian-2026-10.json`, `eternian-cards-2026-10.json`): in patterns/eternian/face-frieze; wired in kits/ancients (`snFrieze`: the podium's frieze). For kits/eternian: its `materials.json` at P1.
- Used by: the friezes of the podium, the gate pylons and the ministries (the Bayon done in Deco). Tinted pale stone
  for the State, bronze for the court.

```
Seamless tileable texture, 2048x1024, the pattern repeating horizontally. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge. Material: a carved stone relief frieze: a row of three large serene faces with closed eyes, each built from flat faceted planes in the Art Deco cubist manner (a straight nose, flat cheek planes, a stepped geometric headdress), alternating with narrow fluted pilasters and stepped Deco chevrons; crisp shallow carving, pale stone (#ddd6c8) with soft grey in the recesses (#a9a296). Calm and serene: no snarls, no skulls, no weapons, no letters. Near-colourless: pale grey only, so it can be tinted.
```

## Delivered 2026-11-12, generated through Codex (`tools/textures/batches/codex-2026-11-12*.json`, core/materials/PLAN.md "Delivered 2026-11-12")

Sections 37, 40, 41, 43, 44, 45, 48, 49 and 50 whole, as they stood; the delivered rows of sections 51 and 52. Section 38's `ground.coral.rubble` had been in the library since 2026-11-03 (a stale entry). Their wiring notes are kept here for the builds' next turn.

## 38. The Ring Sea isles' lagoon station (`biomes/ringisles --station lagoon`, 2026-11-03)

Numbered 32 until 2026-11-08 (three branches each took 32; a stale second copy of section 32 was dropped then). `ground.coral.rubble` is in the library
(the owner's 2026-11-03 batch, `tools/textures/batches/owner-2026-11-03.json`, which cites it as "section 32 on claude/..."): prune this section once its build wires it.

The motu's storm ridges and the reef flat's back edge are coral rubble thrown up by the swells; the station paints them as the beach's sand
(`ground.coast_sand_01`, the paint's beach weight) until this set comes. Wire it as a `ground.rubble` slot in `biomes/ringisles/materials.json` and a layer in
`src/84-host-ground.js` (the station's storm ridge as its mask) at the next turn; with it the ground reads 17 units, so it must replace `shingle`, not join it.

`ground.coral.rubble`:
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no Subject: a storm ridge of coral rubble on a tropical atoll islet: broken branching-coral sticks, finger and staghorn fragments 2-15 cm long, worn smooth and bleached to bone white, cream and pale grey, with a few rounded brain-coral cobbles and pink-grey pieces of coralline crust, packed loosely so dark gaps show between them, a little coarse white coral sand in the hollows; no shells larger than a thumbnail, no seaweed, no plants, no water. Even scale across the frame (about 1.5 m across the image).
```

## 37. The southern highlands' upper stations (`biomes/shighlands --station conifers` and `--station fellfield`, 2026-11-09)

Stations 2 and 3 (`biomes/shighlands/PLAN-STATIONS.md`, "Built") are wired on library sets that already exist (`bark.twisted.red`, `bark.whorled`,
`bark.juniper`, `card.pine`, `card.spruce`, `card.juniper`, `ground.needles`, `ground.snow.drift`, `ground.lichen.crust`, `rock.rubble.sturzstrom`,
`surface.cushion`, `ice.glacier`; the spiral cones are geometry, not a card). One surface is still the kit's stand-in (the fines and the snail
rosettes' leaf arrived 2026-11-10: `ground.fellfield.fines`, `card.rosette.snail`, in the library and not yet wired: `PLAN.md`, "Delivered 2026-11-10"):

`card.heath.whorl` (station 2's dwarf whorl-heath on the forest floor and the crest, drawn now as the kit's plain shrub lobes: `dwarf` in
`stations/conifers/62-biome-shigh-conifers.js`; a sheet of nine sprigs on the clump, `"sheet": "geometry"`):
```
Square, 2048x2048. Orthographic view looking straight down on nine separate sprigs in a 3x3 grid, each centred in its third of the frame with magenta all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the objects, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Objects: sprigs of a dwarf alpine heath, each a short woody shoot densely clothed in tiny needle-like leaves set in tight whorls of four up the stem so the leaves spiral round it, dark green leaves with paler tips, three of the sprigs carrying a few small nodding pink bell flowers, seen from above. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## 40. The hyperjungle's lands and the savannah rims (`biomes/hyperjungle` stations `savage` and `north`, `biomes/abyssal-savannah` stations `serim`, `erim` and `north`; J2-J6, 2026-11-08)

`biomes/hyperjungle/PLAN-LANDS.md` section 10's list, for the species built on 2026-11-08 with a stand-in each (named in the build's
KNOWN_ISSUES.md, "J2-J6"). The library sets already wired are not listed (bark.strangler, organic.pod.honeycomb, wood.silver,
bark.bamboo.jade, card.bamboo.giant, earth.termite and the rest). Wire each into the named build's `materials.json` when it comes (the rims' sets into `biomes/abyssal-savannah/materials.json`, on the rim stations' families: `build.py` `RIM_PACK`; the rims were built as `biomes/savannarim` and folded in there on 2026-11-08). **2026-11-10:** seven of the fifteen arrived (`bark.palm.spined`, `bark.tualang`,
`card.ghostpipe`, `card.grass.elephant`, `card.grass.themeda`, `ground.ironstone`, `card.leaf.miombo`: `PLAN.md`, "Delivered 2026-11-10"); the two grasses are wired,
the other five are in the library for the builds' next turn.

### The savage land (J2)

`organic.comb.bee` (the giant bees' combs; now organic.pod.honeycomb, a stand-in):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the open face of a wild giant-bee honeycomb seen straight on: hexagonal wax cells 1 to 1.5 cm across in slightly irregular rows, some capped with pale cream wax, many open and filled with glossy amber-gold honey, darker brown old cells in patches, a few dark empty cells; the wall edges thin and pale. Full colour: not tinted.
```

`card.arum.carrion` (the carrion arum's spathe; now a modelled vertex-coloured spathe):
```
Square, 2048x2048. Orthographic view of a single cut-out object centred in the frame, on a solid flat bright magenta (#ff00ff) background that fills everything outside the object, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Object: a giant corpse flower (Amorphophallus titanum) seen from the side: a tall pale yellow-cream spadix spire rising from the centre of a single frilled spathe that wraps round it like a ruffled cup, deep maroon-red with a velvety sheen inside and pale green flecked with maroon outside, the rim frilled and turned back. Full colour: not tinted.
```

### The north, Screamer wood (J3)

`bark.watcher` (the watcher's eye-scarred bark; now a canvas painted in `src/57`):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the pale bark of an aspen (Populus tremuloides) grown huge: smooth chalky grey-white with a faint green-grey cast, covered in dark almond-shaped branch scars like eyes, each a black lens 5 to 15 cm long with a raised grey rim and darker lids, more of them lower down, thin black horizontal lenticel lines, a few rough dark patches. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`bark.bloodwood` (the bloodwood's bark; now a canvas painted in `src/57`):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the bark of a kiaat tree (Pterocarpus angolensis): dark grey-brown, coarsely fissured into rough vertical plates, with thick blood-red sap welling from wounds and running down the fissures in glossy streaks that dry dark red-brown, older runs crusted almost black. Full colour: not tinted.
```

`bark.bamboo.bored` (the howl bamboo's culms; now bark.bamboo.jade and BIO.bamboo's coarse stains):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the surface of a giant bamboo culm, olive-grey to dull jade green, faint vertical fibres, a dark node ring with a pale waxy band across the top of the image, the internode bored through by beetles in a row of round fist-sized holes with frayed edges and dark insides, pale grey-white stains running straight down from each hole. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`card.bamboo.leaf` (the howl bamboo's sprays; now card.bamboo.giant, the Cut's sheet):
```
Square, 2048x2048. Orthographic view of a single cut-out object centred in the frame, on a solid flat bright magenta (#ff00ff) background that fills everything outside the object, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Object: a hanging spray of giant bamboo leaves on fine twigs, seen from the side: long lanceolate leaves 20 to 30 cm, bright to mid green, drooping from thin pale twigs in fans of five to nine, a few yellowing leaf tips, nothing touching the frame. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`card.flower.hand` (the hand-flower; now a modelled vertex-coloured flower):
```
Square, 2048x2048. Orthographic view of a single cut-out object centred in the frame, on a solid flat bright magenta (#ff00ff) background that fills everything outside the object, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Object: one flower of the devil's hand tree (Chiranthodendron pentadactylon) seen from above at an angle: five long curved crimson stamens joined at the base like a clawed hand held palm up, their tips hooked, rising from a cup of five leathery brown-red sepals, a felted grey-green leaf behind it. Full colour: not tinted.
```

`card.pod.skull` (the skull-pod's seed pods; now modelled pods):
```
Square, 2048x2048. Orthographic view of a single cut-out object centred in the frame, on a solid flat bright magenta (#ff00ff) background that fills everything outside the object, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Object: a cluster of dry snapdragon seed pods (Antirrhinum) grown to the size of fists, each a pale bone-coloured papery capsule with two dark round openings and a small dark slit below them, so each looks like a tiny skull, on brittle brown stalks. Full colour: not tinted.
```

### The savannah's base (`biomes/abyssal-savannah` rim stations, `blind` and `grass`, J4)

### The se rim (`biomes/abyssal-savannah` station `serim`, J6)

## 41. Erewhon's citadel: the Pleasure Domes and the Moorish and Mughal palaces (`kits/xanadu`, `settlements/xanadu/citadel`, 2026-11-09)

The owner's references (`settlements/xanadu/citadel/refs/`) and brief: the Pleasure Domes in black and white (the citadel's dome black over white, the Dome of the Bay white over black); the rest of the citadel Moorish and Mughal, psychedelic in its own way. **Reuse, so no prompt:** `metal.gold` (gilt trim, joints, rails), `rock.sandstone.red` (Mughal red sandstone), `plaster.white_stucco_02`, `rock.marble.white` where the marble is plain. The stripes, checkers and chevrons of the domes are geometry, not images. **2026-11-10:** ten of the eleven arrived and are wired in both
`materials.json` (`PLAN.md`, "Delivered 2026-11-10"), and `wood.cedar.moorish` (section 42, now pruned) with them, in the library for the kit to take up; the
jali card below is the one still owed.

`patterns/xanadu/jali` (pierced marble window screens (keyed card)):
```
Square, 2048x2048. Orthographic view of a single cut-out object centred in the frame, on a solid flat bright magenta (#ff00ff) background that fills everything outside the object, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Object: a rectangular pierced white marble jali screen seen straight on, 1:1, filling the frame: a dense geometric lattice of interlaced hexagons and six-pointed stars cut right through the stone, so every opening shows the magenta background; the stone's edges crisp, a thin plain border round the screen.
```

## 43. The gypsum maze under Cube's plateau (`biomes/rift --station maze`, 2026-11-09)

`biomes/rift/PLAN-STATIONS.md` section 11; `biomes/KARST-SITES-5.1.md` site 3. The library has no bedded gypsum, the maze's whole rock (its
walls, roofs and the scarp's face), so the Hearths' pack stands in, read in place: `crystal.selenite` (`stone.alabaster`, massive gypsum: it
reads as veined marble up close) for the gypsum, `ground.gypsum` (`ground.gypsum.crust`) on the floors, `rock.limestone`
(`rock.limestone.karst`) on the stromatolite beds. Wire the new set as a `rock.gypsum` family in `biomes/rift/materials.json`, run
`python3 tools/textures/pack.py biomes/rift`, add `rock.gypsum` to `stations/maze/station.json` `own`, and point the base layer of
`stations/maze/84-host-rock.js` at it in place of `crystal.selenite`. Full colour (the colour is the point). Reuse: any gypsum or evaporite
wall (the Hearth hold's upper storey, Korona's gypsum rims, KARST-SITES site 7).

`rock.gypsum.bedded` (2 m; up is the bedding's up):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a dry cave wall cut in bedded gypsum rock, the
beds running straight across the image from left to right: sugary
fine-grained white to pale grey gypsum (#d8d4cc, #c9c4ba) in beds 10 to 40
cm thick, thin darker grey-green marl partings between some beds (#8f948a),
a few beds of larger interlocking clear-grey gypsum crystals with a faint
glitter, short hairline cracks across the beds, small shallow solution
pockets and smooth scalloped hollows, a light dusting of buff clay in the
lowest hollows; matte, dry.
```

## 44. The Hearth field's warm ground (`biomes/riftrim --station hearths`, 2026-11-09)

`biomes/riftrim/PLAN.md`, "Station 7, the Hearth field". Inside each disc the snow never lies and the library has no warm bare soil, so the
ground there is the kit's paint (black-brown, 4 m texels: soft up close). Wire the set as a `ground.warmsoil` family in
`biomes/riftrim/materials.json`, run `python3 tools/textures/pack.py biomes/riftrim`, add it to `GLW` in `src/45-host-stage.js` on the mask
`smooth(.06,.2,F.geo)*smooth(.6,.45,F.geo)` (the disc, not the sinter apron) and name it in the station's `groundLayers` in place of `lenswort`
(the station has four layers: the bare-snow mask holds the fifth unit). Full colour. Reuse: the Cold Hearths (oidong), Godstep's hearth, any
geothermal ground off the sinter (the Throne's vent country's warm flats).

`ground.warmsoil` (3 m):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: warm geothermal ground on a cold plateau: damp
fine black-brown volcanic soil (#2a2420, #1e1a17) with a low dark fleshy
turf in irregular cushions over a third of it (#23211f, #34302a), scattered
pale grey-white sinter crumbs and flakes (#c8c2b4), a few small rust and
dull sulphur-yellow stains (#8a5a34, #b8a046), fine cracks; no snow, no
grass, no leaves; matte, slightly moist.
```

## 45. Raw clay (`kits/islanders`, the clay pit, 2026-11-09)

`kits/islanders/KNOWN_ISSUES.md`, "The clay pit": the clay diggers' pit (`ie-claypit`, `src/69-ie-hamlet.js`) draws its cut
blocks, its heap and its pit floor with the library's `clay` set, which is fired clay, tinted grey (`IE_RAWCLAY`). Lands as
`earth.clay.raw` in `core/materials/library/`, then the family `rawclay` in `kits/islanders/materials.json`.

#### `earth.clay.raw`

```
Seamless tileable texture, 2048x2048, front orthographic, flat even lighting, no shadows: freshly dug wet potter's clay, a cut face of dense smooth grey-ochre clay #9a9284 and #b0a48e with darker damp patches #7e786c, spade cuts and finger smears across it, a few small grey pebbles and root threads, a faint sheen of moisture; no grass, no stones larger than a fingernail, no text
```
## 48. The NE outer wall (`biomes/neouterwall`, station 1 Vitreous Hollow, 2026-11-10)

The Glass-Skarn Bastion (`biomes/neouterwall/PLAN.md` sections 2 and 8). Station 1 stands on stand-ins until these come: the cauldron's
wall is `rock.megabreccia` (the impact rim's host rock, under KSTRATA's megabreccia blocks) where it should be banded skarn, and the
pseudotachylite mirrors are not drawn (station 4's slump faces need them most). Reused: `ground.sinter`, `ground.mat.thermal`,
`ground.grass.lush`, `ground.moss001`, `ground.gravel019`, `ground.tundra`, `rock.basalt.polygonal` (the dikes), `card.treefern`,
`card.reed`, `bark.mossy`; the contact marble is `rock.marble.white` until a closer set is wanted. Full colour (the bands are the rock's own).

`rock.skarn.banded` (the cauldrons' walls and the Epidote Badlands' ribs: KGROUND's rock layer on the steep, read from the side):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a weathered rock face of contact-metamorphic skarn, seen square-on: irregular lensing bands from a finger to a forearm thick that pinch and swell and bend round each other, never flat beds: apple-to-olive green epidote (#7a8a3a, #5e7030), red-brown grossular garnet in granular sugary masses with a few clear dodecahedral crystals (#7a3a2a, #8e4a32), black metallic magnetite seams with a faint blue-grey sheen (#1e2024), and white to pale grey coarse-crystalline marble (#e8e4dc, #c8c4bc); thin rusty orange iron stains bleeding down from the magnetite, a few hairline fractures filled with white calcite; sharp contacts between the bands; dry rock, no lichen, no moss.
```

`rock.pseudotachylite.mirror` (the slump faults' glassy faces: station 4's mirror scarp, and the rim's inner face at station 1 when it is drawn; a KGROUND rock layer, roughness low):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a natural fault surface of black pseudotachylite friction-melt glass, polished to a dull mirror by the fault's slip: smooth, very dark glassy black-brown (#14110f, #221c18), long straight parallel slickenside grooves and fine striations all running the same way across the whole image, a few thin pale grey host-rock gneiss slivers (#8a8780) and small angular clasts dragged out into streaks along the grooves, thin black glass veins branching into the grey host rock at one or two places, faint iridescent oily blue-green and bronze tints on the smoothest patches, a few small chips where the glass has spalled off showing grey rock under it; no lichen, no dirt.

## 49. The Great Chasm (`biomes/greatchasm`, 2026-11-11)

The Deep's floor (`biomes/greatchasm/PLAN.md` sections 2 and 7: the code's paint is "dark komatiite and obsidian on the floor"). Until it
comes, the Deep's ground draws `ground.sand.black` with `ground.obsidian` in patches (`biomes/greatchasm/materials.json`, `ground.black`
and `ground.obsidian`): a named stand-in. Full colour, 2 m a tile; it replaces `ground.black` in the Deep's four layers (the slot keeps its
name).

`ground.komatiite.pavement`:
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a hot desert pavement on an ancient ultramafic lava floor: closely packed angular to sub-rounded pebbles and small cobbles of dark green-black komatiite (#24261f, #2e3128, #3a3c31) with a few with a faint bladed spinifex texture of crossed needle-like crystals on their faces, a dull desert varnish sheen on the stones' tops (#4a4232, #3e3628), scattered chips of black glassy obsidian (#121214, #1c1a1e), a fine grey-brown dust (#6a6254, #7a7062) in the gaps between the stones, and here and there a pale white salt crust (#d8d2c4) in the lowest gaps. No plants. Full colour.
```

## 50. The Tiers (`biomes/tiers`, planned 2026-11-10)

The Tiers' plan (`biomes/tiers/PLAN.md` sections 4 and 11): the flora's rule is that everything grows in tiers. Until these
come, the kit draws `card.broadleaf.dry`, `bark.smooth` and `rock.lichen.circles`, tinted (its `KNOWN_ISSUES.md` will say so).

`card.shelfoak` (the shelf oak's tier plates: a sheet of nine, one cell a plate, wired as a family with `"cell"`; near-colourless, the
kit's palette tints it):
```
Square, 2048x2048. Orthographic view looking straight down on nine separate flat leaf sprays in a 3x3 grid, each centred in its third of the frame with magenta all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the objects, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Objects: the level, plate-like branch tiers of a "wedding-cake" tree seen from above, each one a roughly oval fan of fine twigs radiating from a short stub at the bottom of its cell, covered in small, leathery, rounded leaves held flat and overlapping like shingles, dense in the middle and breaking into separate sprays toward the rim with magenta showing between them; all nine about the same size, a little different in outline. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`bark.tiered` (the shelf oak's bole; near-colourless, 1.5 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: smooth, thin, pale grey tree bark with fine horizontal lenticels in short dashes, broken every so often by a raised horizontal ring of wrinkled bark where a whorl of branches grew (two or three rings across the tile, running left to right), faint vertical stress cracks between the rings, a few small round branch scars, patches of thin crust lichen. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`rock.lichen.ledges` (the band lichen on a riser; full colour, 2 m a tile, the bands running left to right as the beds do):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a weathered pale buff sandstone cliff face (#c9b48e, #a8946e) in thin horizontal beds running left to right, each bed a slightly different tone, crossed by level bands of crust lichen that follow the bedding: a band of bright orange lichen (#d9822b) along a ledge, a band of grey-green foliose lichen (#8a9a78) above it, thin black streaks of tar lichen (#2a2a26) where water runs over the lip of a bed, the bare rock between the bands; small dark pits and a few hairline vertical joints. Full colour: not tinted.
```
| `ground.sulfide.oxidised` | Oxidising sulfide mud on a dry lake strand, seen from above: dense grey-black mud (#3a3836, #4a4642) glittering faintly with fine brassy pyrite grains, its top centimetre rusted orange-brown (#8a4a26, #a65e2e) in patches, cracked into shallow polygons 10 to 20 cm across whose rims curl, a white efflorescence of zinc salts (#e8e6de) and a few pale blue copper-salt specks (#9ac4d0) along the cracks, a little yellow sulfur (#d8c040) in one corner. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |
| `rock.sphalerite` | A broken face of massive sulfide ore: resinous dark brown-black sphalerite (#2a1e16, #3e2c1e) with honey-yellow translucent grains (#b8862e) where it is thin, brassy chalcopyrite veinlets (#c0a040) and pale pyrite cubes (#c8b878) through it, rust staining (#8a4a26) along the fractures. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |
| `rock.serpentinite` | A slickensided serpentinite outcrop: glossy green-black rock (#1e2a22, #2c3a2e, #3e5040) broken into scaly, lens-shaped shear flakes 2 to 10 cm long with a waxy sheen, pale apple-green patches (#7a9a6a) where the flakes are polished, a few thin white veins of magnesite and calcite (#e8e6dc) crossing at angles, one fine fibrous vein of pale gold chrysotile. Full colour: not tinted. |
| `rock.peridotite.rind` | Weathered peridotite (harzburgite): a rough buff-orange to tan weathering rind (#b8864e, #a07040, #c89a62) with a sandpaper grain, small knobbly crystals of pyroxene standing proud in relief, and two chipped patches where the fresh dark olive-green rock shows through (#4a5a32, #3a4628). Full colour: not tinted. |
| `mineral.travertine.brucite` | A fresh hyperalkaline travertine crust from a serpentinite spring: bright chalk-white and bluish-white carbonate and brucite (#f2f4f2, #dfe8ec, #c8d8e0), finely rippled in shallow rimstone ridges, with thin translucent calcite rafts like ice skins in the low parts and a faint pale-turquoise wet sheen in the hollows. Full colour: not tinted. |
| `rock.basalt.pillow` | Seen from above, a field of basalt pillow lavas: rounded black-grey pillows 40 to 90 cm across (#2a2a2c, #3a3836), each with a glassy darker rind cracked in radial joints and a thin brown palagonite skin (#6a4a2c) in the seams between pillows, small white barnacle and shell crusts in a few seams. Full colour: not tinted. |
| `mineral.curtain` | A thin mineral membrane seen face-on, as from a chemical garden: a glossy black-green film of iron-nickel sulphide and green rust (#141c16, #22302a, #3a5240) with fine vertical ribs and wavy growth lines, small blistered bubbles, and a few rust-orange spots (#9a5a2a) where it has oxidised; the upper edge of the tile pale green (#9ab88a) and fleshy, as a living hem. Full colour: not tinted. |

Section 32, closed 2026-11-12: the owner keeps the library's `rock.megabreccia` (2026-10-26) rather than the new take.

## 32. The northern highlands' bog country and the crater wall (`biomes/nhighlands`, station 5 and station 1's crags, 2026-11-03)

Pair 7's turn (`biomes/nhighlands/PLAN-STATIONS.md`, "Core adoption (pair 7)"). The 2026-11-03 delivery brought the bog's three (`ground.peat.hag`, `card.dwarfbirch`, `card.sedge.fen`: `core/materials/PLAN.md`, "Delivered 2026-11-03"); the crater wall's
rock is still owed. Until it comes the megabreccia is KSTRATA's and KGROUND's procedural blocks (`clast`, no grain map).

`rock.megabreccia` (the crater wall's rock: a grain map for KGROUND's `clast` blocks and KSTRATA's megabreccia on station 1's crag steps and pillars):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a polished-looking but natural weathered rock face of impact megabreccia, angular clasts of many different rocks from fist size to a metre packed together at every angle in a fine grey crushed matrix: black basalt, rusty red basalt, banded pale grey gneiss, cream tuff, brick-red sandstone and pale grey limestone, a few clasts themselves made of smaller clasts, thin black glassy veins (pseudotachylite) cutting across several clasts, scattered tiny bottle-green and black glass flecks in the matrix, light grey-green lichen patches on a few clasts; every rock type clearly different in colour.
```

## Delivered 2026-11-12 for prompts that lived on other branches (moved at the collection for main, 2026-11-17)

The Codex batch of 2026-11-12 (`claude/textures-2026-11-12`) made these sets; their prompts reached PROMPTS-NEEDED.md
with their branches. Each set is in the library; wire it at its build's next turn.

## 39. High Rift (`biomes/highrift`, 2026-11-03)

Numbered 32 until 2026-11-08 (three branches each took 32; a stale second copy of section 32 was dropped then). `rock.hematite.mirror` is in the library
(the owner's 2026-11-03 batch, `tools/textures/batches/owner-2026-11-03.json`, which cites it as "section 32 on claude/..."): prune this section once its build wires it.

The Mirror Graben's fault mirror (`biomes/highrift/PLAN.md` sections 2 and 11): until it comes, station `mirror`'s fault face draws
`rock.basalt.oxidised` at a low roughness. Full colour, 2 m a tile, roughness low (the sheen is the point).

`rock.hematite.mirror`:
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a polished fault plane (slickenside) coated in specular hematite, steel-grey to blue-black (#3a3c42, #23252b) with a faint metallic grain, long straight parallel grooves and fine striations all running top to bottom, a few low steps across the grooves, patches where the coating has worn through to red-brown earthy hematite (#7a3a26) and rust stains (#9a5a32) bleeding down the grooves, hairline cracks across them. Full colour: not tinted.
```

## 53. Opal Valley (`biomes/opalvalley`, 2026-11-11)

Numbered 46 on its branch, renumbered 53 at the merge into main (2026-11-16), as the Cliff Lungs' 44 became 54 and the Siphon Pits' 46 became 55. Three sets the kit's surfaces want (`biomes/opalvalley/PLAN.md` section 11); until each comes the kit draws the
stand-in its `KNOWN_ISSUES.md` names. Full colour: the colour is the point (do not tint them).

`ground.sinter.opaline` (the middle bed's dams and aprons; 2 m a tile; today `ground.sinter` under the kit's procedural sheen):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: freshly precipitated opaline silica sinter on the floor of a terraced hot-spring apron: a hard, finely laminated white-to-pale-grey crust (#e6e2d8, #d8d6d0) in thin overlapping shelves and scalloped micro-rimstone ridges a few centimetres high, beaded geyserite knobs along the ridges, small shallow pools between them dried to a satin film, and here and there flecks and thin veinlets of precious opal showing play-of-colour (small sharp patches of electric blue #3a8ad8, green #3ac88a, violet #8a5ad8 and orange-red #e8602a, each a few millimetres, like broken pinfire opal) set in the white; faint orange and green mat stains in the lowest channels. Full colour: not tinted.
```

`rock.opal.matrix` (the risers' opal seams and the adits' faces; 1 m a tile; today the strata's thin seams and the sheen):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: boulder opal matrix: a broken face of brown ironstone and pale grey-buff rhyolite (#7a4a2a, #8a5634, #b6a490, #c2b19c), cut by thin wavy veins and lenses of precious opal 2-10 mm thick that fill cracks and cavities; the opal shows strong play-of-colour in patches (electric blue #2a6ad8, emerald #2ab878, violet #7a4ad8, flame orange #e8602a and red #d83a2a) against a dark potch backing in places, with milky white common-opal potch (#d0d6de) lining other veins; the rock between is rough and slightly porous. Full colour: not tinted.
```

`card.leaf.photonic` (the opal-bark tree's and the kit's own leaf sprays; a card: cut-out on green, as the library's leaf cards):
```
Leaf spray cut-out on a fully transparent background, PNG with alpha, square, 2048x2048: three short sprays of glossy oval leaves, each 4-7 cm, thick and waxy with a faint fine grain of silica, seen from above in soft even light. The leaves are a deep jade green (#2f8a76, #3a9a84) at their bases, and their surface carries a structural, view-dependent sheen: toward the tips and edges it shifts through peacock teal (#2aa8a8) to violet (#7a4ab8) and rose (#c86a8a), like a beetle's wing or a soap film, never a glow and never a flat pigment. No flowers, no stems longer than the leaves, nothing else on the card.
```

## 55. The Siphon Pits (`biomes/siphon-pits`, 2026-11-11)

Numbered 46 to keep clear of the sections other branches opened the same week (43-45 may be taken at merge). The kit draws library stand-ins until
these come (`biomes/siphon-pits/KNOWN_ISSUES.md`, `materials.json`): `wool.fleece` for the pelt, `cloth.felt` for the felt, `wax.tallow` for the wax.
Deliver each under its id, then point the slot at it in `biomes/siphon-pits/materials.json` (`fleece`, `felt` and `cloth.felt`, `gall`), run
`python3 tools/textures/pack.py biomes/siphon-pits` and delete this section.

`surface.fleece.machinewax` (the woolly siphon's pelt, slot `fleece`; full colour, 0.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the shaggy pelt of an alien chimney tree, seen close up: long matted locks of a waxy hydrocarbon fleece about 15 cm long hanging in overlapping tiers, each lock a twisted rope of fibres glued together with amber machine-wax, darker brown and sooty at the roots, golden amber and translucent at the drip-tips where the wax has run and set in beads, a few locks fused into flat waxy plates, dark gaps between the locks. Colours amber #c8964a, tawny brown #8a5c2a, soot #3a2a18, pale wax beads #e8c078. Full colour, do not mute.
```

`ground.feltturf.siphon` (the siphon felt, the pit floors' groundcover; slot `cloth.felt` on the ground and `felt` on its patches; full colour, 1.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a spongy alien turf seen from above: a dense felt of fine hollow olive-green threads matted into soft cushioned mats a few centimetres thick, the mats split by narrow dark damp cracks into irregular pads, some pads browned and dry at their edges, beads of condensed water on the fibres, a few amber wax flecks fallen on it. Colours olive #6e7e44, moss #5e6e3a, dry tan #9a8a5a, damp dark cracks #2e3420. Full colour.
```

`wax.machine` (machine-wax: the suture galls' wax bulbs and the ropers' rendered ingots, slot `gall`; full colour, 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: translucent amber hydrocarbon wax, seen close up: a smooth, slightly glossy surface of poured and set wax with subsurface glow, faint flow lines and drip ridges, small trapped air bubbles, darker honey-brown where it is thick and pale gold where thin, a few embedded dark fibres from the fleece it was rendered from. Colours amber #d8a050, honey #b07a30, pale gold #ecc078, fibre flecks #3a2a18. Full colour.
```

## 57. The Rift line (`biomes/line`, the owner's go-ahead 2026-11-11)

The Line's four-track gallery, its guideways and the Tungangs' kept trains (`biomes/line/PLAN.md` section 13; the owner
answered "write the prompts" on 2026-11-11). Until they come, `concrete.ancient` stands in for the lining, `concrete.slab`
for the guideway and `metal.rust.plate` for the kept plate. Reuse notes: the lining serves every Ancient bore and the
subway (`kits/ancient-transit`); the riveted painted plate serves any salvaged vehicle or kept Ancient machine.

`concrete.lining.segment` (the gallery's and every bore's precast lining, seen face-on; about 4 m across the image, so a 2 m
ring and its joints repeat twice):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the inside face of a precast concrete tunnel lining, very old: smooth pale warm-grey concrete (#a8a49a to #8f8b82) cast in curved segments 2 m long and about 1.5 m wide, laid in rings so the joints form a regular grid, the ring joints straight across, the long joints staggered from ring to ring like brickwork; each joint a narrow dark groove with a black rubber gasket line; four round bolt pockets 12 cm across near the corners of each segment, filled flush with darker grout; a small grout port in the middle of each segment; faint stencilled ring numbers in faded black at the same spot on every ring; long pale calcite drip stains and darker damp streaks running down from the joints, a few rust blooms from the bolts, a light film of grey dust and soot. Full colour: not tinted.
```

`concrete.guideway` (the guideway beam's running surface, along the beam; about 3 m across the image):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the running surface of a concrete guideway beam for a train, running vertically through the frame: dense smooth trowelled concrete, mid-grey (#8a8984) with a faint warm cast, worn into two broad polished running bands of darker smoother concrete (#6f6e6a) where wheels have rolled for centuries, between them a straight central guide slot 30 cm wide with worn steel lips along both edges, dark rust-brown inside, a dull grey metal power strip at its bottom; fine transverse expansion joints every 1.5 m filled with black sealant; oil and rust streaks along the slot, chips and spalls along the beam's outer edges, grey dust in the hollows. The slot and the bands run exactly vertical and continue off the top and bottom edges. Full colour: not tinted.
```

`metal.plate.riveted.painted` (salvaged plate riveted over the Ancients' white panel: the kept cars and kept stations; about 2 m across the image):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a patchwork of salvaged steel plates riveted over old smooth white metal panel: rectangular plates of different sizes overlapping at their edges, each fixed with neat rows of round domed rivets 2 cm across every 10 cm; the plates painted long ago in faded railway colours, dull bottle green (#3f5a43), cream (#d8cfb0) and red oxide (#8a3e2a), the paint worn through at the edges and around the rivets to brown rust and bare grey steel, chalky and faded, a few brush-painted repairs in slightly different shades; in two or three gaps between plates the original seamed white panel (#e6e5df) shows, scuffed and yellowed; soot and grime darkest at the plate edges. Full colour: not tinted.
```

**Added 2026-11-11 with the stations hotdoor, breach, fault and portal** (the owner: "write prompts for all textures"). The portal's
turf needs no prompt: `ground.turf.native` (in the library) is the wet tableland's grass; wire it as the portal's `turf` family. Reuse notes:
the spalled lining serves every ruined bore and the subway's cracked sections; the blast door serves any Ancient bulkhead, vault or hangar door;
the smoky quartz serves any crystal cleft, geode or druse (KSPELEO's owed smoky-quartz preset takes its colours from it).

`concrete.lining.spalled` (the hot section's vault where rockbursts broke the lining: about 3 m across the image):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an old precast concrete tunnel lining (#a8a49a to #8f8b82) badly spalled by rock pressure and heat: large shallow craters where the face has burst off in slabs 20 to 60 cm across, their broken surfaces rough, coarse and paler (#b8b2a6) with grey aggregate showing; in the deepest craters rusted steel reinforcing bars (#7a4630, flaking orange-brown) crossing in a 15 cm grid; between the craters the original smooth face with its dark joint grooves and a few fine branching cracks; fine grey dust and small fragments in the hollows, a faint heat-darkened tan cast. Full colour: not tinted.
```

`metal.door.blast` (the hot doors' train leaves, the walkway hatches, the breach's bulkhead: about 2.5 m across the image):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the face of a massive Ancient blast door: heavy dark grey steel plate (#5e6264, #4e5254) in large flush panels joined by deep recessed seams, horizontal stiffening ribs every 1.2 m raised 4 cm with rounded edges, rows of countersunk bolts along each seam, a narrow inset band of dull bronze (#8a6a3c) along one horizontal rib; the paint mostly gone to bare blued steel, a few chips of old cream enamel (#d8cfb0) left at the edges, worn bright where hands and tools have touched it, dark grime and dried water streaks below each rib, a little rust in the seams. Full colour: not tinted.
```

`mineral.quartz.smoky` (the crystal cleft shrine's points and any quartz-lined pocket: about 30 cm across the image):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a dense crust of smoky quartz crystals seen from above, a close-packed druse of six-sided pointed crystals 1 to 6 cm across pointing toward the viewer at varied angles, translucent smoky brown to dark grey-brown (#6e665c, #4a443e) with clearer pale tips (#d8d6cc) and bright internal planes, a few milky white quartz crystals (#e6e4dc) among them, fine brown iron-oxide dust and tiny chlorite flecks (#4a5a42) in the gaps between the crystals. Full colour: not tinted.
```

## 58. The Tungang kit (`kits/tungang`, 2026-11-11)

`rock.hewn.drillmarked` (the hand-cut galleries of the Line and the holds):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a hand-hewn tunnel wall in hard grey gneiss with limestone bands: parallel rows of half-barrel drill holes running diagonally across the rock, pick and chisel scars between them, sharp angular facets, fine grey dust in the hollows, faint dark soot staining in patches and a smoother, slightly polished worn area across the middle as if many shoulders had brushed it. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`concrete.lining.segment` (the precast lining of the Line's gallery and bores; the ring house's walls):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the face of a precast concrete tunnel lining segment seen straight on: smooth dense grey concrete with faint formwork marks, two rows of square bolt pockets each holding a rusted steel bolt head and washer, a narrow rubber gasket groove running along the joints at the tile's edges so neighbouring tiles read as segments of a ring, pale calcite streaks and brown water stains running down from the joints, a faded rectangular patch of old paint where a ring number once was. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`organic.fungus.leather` (the Tungangs' pressed and tanned fungus hide: bags, aprons, seat covers):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: leather made from pressed and tanned mushroom mycelium: a felted, suede-like fibrous surface with faint wavy growth layers, soft creases and scuffs, panels joined by rows of coarse hand stitching in pale thread, slightly irregular edges at the seams. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`patterns/fellgang/daub` (a 2 x 2 atlas of the Fellgangs' daubed marks on plate; the slogans' letters are the kit's own decals):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: a 2 by 2 grid of four separate squares, each a sheet of rusty steel plate. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no border, no watermark, no letters or words. Panels: crude marks daubed and sprayed in thick paint on rusted, dented steel plate, with runs and drips: (1) a bold wheel symbol in white, scraped and repainted; (2) a charging aurochs with great horns in red; (3) rows of handprints and tally marks in black and white; (4) a large X and jagged stripes in red over older faded paint; paint flaking where the rust has pushed through. Full colour: rust #7a4a32, white #e8e2d4, red #a8302a, black #1c1a18.
```

`patterns/glazier/cholet-front` (the painted band on the Glaziers' carved fronts; tiles horizontally):
```
Seamless tileable texture, 2048x512 (a horizontal band). Orthographic view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge. Panel: a painted decorative band on whitewashed plaster, in the bright flat colours of Andean cholet facades combined with Tibetan and Persian ornament: a row of stepped lozenges and zigzags, a running band of small eight-spoked wheels, thin gilt lines edging each band, colours rose, teal, saffron and white on the whitewash, the paint slightly worn. Full colour: rose #c8607a, teal #2a8a88, saffron #e0a030, white #f2eee4, gilt #c9a24a.
```

## 59. The Kimr (`biomes/labyrinth/KIMR.md`, planned 2026-11-11)

The Labyrinth's people (`LORE.md` section 6.24): their pueblos, masks, armour and the Hall of Heroes' funerary dressing. No Kimr kit is
built yet; these land with the first one (`kits/kimr`, or the Labyrinth's pueblo station), and the two surfaces marked *fauna* are
wanted by `kits/fauna`'s megafauna too. Everything else the Kimr need is already in the library (`KIMR.md` section 4's table: horn,
ivory, skull, ossuary, adobe, ochre plaster, buckskin, fur, rawhide, terracotta). Palette hexes are `KIMR.md` section 2's.

`hide.pachyderm` (near-colourless; tusker-hide armour, drums and litters; *fauna*: every pachyderm's skin):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: thick elephant or mammoth hide, a deep net of crossing wrinkles and creases dividing the skin into small irregular polygons, each slightly domed with a fine pebbled grain, deeper folds running in long roughly parallel lines, a few sparse coarse bristles, dried mud caught in the deepest creases, one or two old healed scratches. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`shell.glyptodont` (near-colourless; round-room roofs, cisterns, scale armour, shields; *fauna*: the glyptodont's carapace):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the bony carapace of a giant fossil armadillo (glyptodont), a tight mosaic of thick hexagonal and pentagonal bone plates about the size of a palm, fitted edge to edge with narrow dark seams, each plate carrying a raised rosette: a central round boss ringed by six smaller bosses, the bone surface finely pitted and porous, weathered matte, a few plates chipped at the rim. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`earth.dung.stack` (near-colourless; the dung-cake walls at the foot of every pueblo's rock):
```
Seamless tileable texture, square, 2048x2048. Orthographic front view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall of dried dung fuel cakes stacked flat in rough courses, each cake a round flattened disc about 30 cm across seen edge-on and slightly overlapping, with straw and coarse grass fibres showing in the cracked dry surface, hand-pressed finger marks on some, crumbs and dust between the courses. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`patterns/kimr/handprints` (full colour; the Hall's niches and the houses' walls):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a rough wall of white clay wash (#ece5d3) over earth plaster, covered with prehistoric hand-prints in red ochre (#9c3b23): about twenty adult and a few child hand-prints, fingers spread, some solid prints and some stencilled outlines with the ochre sprayed round the hand, at slightly different angles, overlapping in places, the older ones faded to pink, the plaster a little cracked. The pattern repeats in both directions. Full colour.
```

`patterns/kimr/bowl-band` (full colour; black-on-white bowls and ollas):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a painted pottery band in the Mimbres black-on-white style, flat matte kaolin white slip (#ece5d3) with fine hand-painted black (#221c18) lines: two thin framing lines top and bottom, between them a row of stepped terraces alternating with fine zigzag hatching, and a narrow lower band of small walking animals (shaggy cattle, mammoths, elk) all facing right, each a few strokes. The pattern repeats horizontally. Hand-painted, slightly uneven line weight, faint brush marks, no glaze shine.
```

`patterns/kimr/kilt-band` (full colour; woven kilt and sash borders, mantle edges):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a hand-woven border band of coarse undyed wool (#e8dfca) with a visible plain weave, carrying a pattern woven in black (#221c18) and red ochre (#9c3b23): a central row of large black stepped pyramids (terraces) each with a red stepped core, small red diamonds between them, and thin black and red stripes above and below. The pattern repeats horizontally. Slightly uneven dye and weave, a few slubs.
```

`patterns/kimr/shield` (full colour; one centred figure: shields and hide screens):
```
Square, 2048x2048. Orthographic front view of a flat, front-on decorative panel, flat even shadowless lighting, as if scanned: no highlights, no vignette, no perspective, no text, no border, no watermark. A single centred figure with a clear margin of plain ground all round: a round painted rawhide shield face seen flat, filling about 80 % of the frame, the ground natural tan rawhide (#8b6a48) with faint hair follicles and stretch marks; painted in flat red ochre (#9c3b23), yellow ochre (#d0a03c), charcoal black (#221c18) and white (#ece5d3): two concentric rings near the rim, short black rays between them, and in the centre a frontal bull's head with great horns raised into a lyre. Hand-painted with mineral pigments, edges slightly uneven, worn at the rim.
```

`patterns/kimr/mural` (full colour; the round rooms' murals):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall mural on matte clay plaster in the style of Pueblo kiva murals: a procession of four stiff frontal masked dancers on a pale ground (#e7d6b5), each with a tall cylindrical white mask with black eye bars and a different crown (great bull horns, ivory tusks, an elk antler, a big cat's fangs), red ochre (#9c3b23) and yellow ochre (#d0a03c) kilts and sashes, black (#221c18) outlines, one small touch of turquoise (#3a9e94) on the first mask's brow; under them a narrow band of small walking animals in black. Flat colour, no shading, plaster cracks and a few flaked patches. The pattern repeats horizontally.
```

`patterns/kimr/labyrinth` (full colour; one centred figure: the emblem on banners, hatches and rock art):
```
Square, 2048x2048. Orthographic front view of a flat, front-on decorative panel, flat even shadowless lighting, as if scanned: no highlights, no vignette, no perspective, no text, no border, no watermark. A single centred figure with a clear margin of plain ground all round: the classical seven-circuit labyrinth, its paths drawn as thick red ochre (#9c3b23) lines on a flat kaolin white (#ece5d3) ground, square-cornered as in Hopi rock art, with its one entrance at the bottom; above it, touching its top, a frontal bull's head in charcoal black (#221c18) with great horns curving up into a lyre. Painted with mineral pigment, edges slightly uneven, the white ground with a faint plaster grain.
```

## 61. The Labyrinth's flora (`biomes/labyrinth` src/50-70, 2026-11-12)

The mammoth steppe's own kit (`biomes/labyrinth/README.md`, "The flora"). Everything else it draws is already in the library. Two are
owed. **`card.birch.silver`** replaces the stand-in on the silver birch's crowns (the slot `birchleaf` draws the summer row of
`card.birch.dwarf` today: dwarf birch's round leaves on a tree birch); it lands in `biomes/labyrinth/materials.json` `birchleaf` (run
`python3 tools/textures/check_cells.py biomes/labyrinth` for its stems). **`surface.melon.rind`** is the wild melon's skin (the slot
`melon`, today plain colour on `M.solid`): add a `melon` family and give the item a `BIO.solidMat` of its own in `src/50`. Then
`python3 tools/textures/pack.py biomes/labyrinth` and a rebuild of the four stations. **2 prompts**, both near-colourless.

`card.birch.silver` (near-colourless; the silver birch's leaf sprays, Betula pendula):
```
Square, 2048x2048. Orthographic view looking straight down on nine separate sprigs in a 3x3 grid, each centred in its third of the frame with magenta all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the objects, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Objects: hanging twig sprays of silver birch (Betula pendula), each a thin dark brown twig with a fine fork, carrying eight to twelve small triangular-ovate leaves with doubly serrated edges and pointed tips on slender stalks, the leaves alternate along the twig and drooping slightly, two sprays with a small green catkin; all nine the same size, the twig's base at the top of its cell and the spray hanging down from it. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`surface.melon.rind` (near-colourless; the wild melon's skin: a giant gourd to a metre across):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the rind of a giant wild gourd, smooth and slightly waxy, with broad irregular lengthwise stripes of lighter and darker skin running top to bottom across the tile, a fine net of pale corky lines over part of the surface like a cantaloupe's, a few small scars and sun-bleached blotches, faint shallow grooves between the stripes. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## Delivered 2026-11-12 for prompts that lived on other branches (moved at the collection for main, 2026-11-17)

The Codex batch of 2026-11-12 (`claude/textures-2026-11-12`) made these sets; their prompts reached PROMPTS-NEEDED.md
with their branches. Each set is in the library; wire it at its build's next turn.

## 63. The Loom-Chasms (`biomes/loom-chasms`, 2026-11-11)

The living cable's fibre (`biomes/loom-chasms/PLAN.md` section 4: the cable spinner's line "thickens with iron-silica fibre into a cable 15-40 cm
thick"). Until it comes, the cables draw `bark.cord.braided` tinted iron (`biomes/loom-chasms/materials.json`, `cable` and `shoot`): a named
stand-in. Full colour; it wraps a cylinder, so the strands run along the image's vertical axis, 0.5 m a tile.

`organic.cable.ironsilica`:
```
Seamless tileable texture, square, 2048x2048. Orthographic straight-on view of a surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the surface of a living plant cable grown in tension, seen close: long fibrous strands running top to bottom, slightly twisted and braided into one another, a fungoid flesh between them gone hard and mineral; the strands a dark rust-brown iron (#4a2e1e, #5e3a24, #6e4630) with a dull metallic grey sheen on the strands' crowns (#6a6662, #7a7470), thin glassy pale silica threads woven through them (#b8b4a4, #c8c2b0) catching a faint glint, rust-orange stains seeping along the grooves (#8a4a22, #a05a2a), and here and there a pale grey-green lichen crust in small patches (#8a907a). No plants other than the lichen. Full colour.
```
#### Delivered 2026-11-17: Erewhon's hangings, the easter eggs, the sultans' portraits, the Tungang banners

The owner's Codex images of 2026-11-17, matched to their prompts through the Codex session logs; installed by `tools/textures/batches/citadel-hangings-2026-11-17.json` (single panels, kept whole). The prompts as they were asked:

##### 57. Erewhon's citadel: the hangings of Kubla Khan (`kits/catalog` culture `xanadu`, `settlements/xanadu/citadel/FURNISHING.md`, 2026-11-16)

The owner, 2026-11-16: "feel free to ask for textures esp tapestries and wall-hangings inspired by kubla khan". The citadel's
new hangings show the poem: four designs, each as a tall hanging (`xanadu_court_kubla_hanging`, the picture 1.5 x 2.25 m) and
as a wide great tapestry (`xanadu_court_kubla_tapestry`, 3.9 x 2.6 m), and the harem's suzani (`xanadu_court_suzani`, 1.9 m
square, two grounds). Each image keeps its panel's aspect: **portrait 2:3 (1365x2048) for the hangings, landscape 3:2
(2048x1365) for the tapestries, square for the suzanis**; one whole panel each, not tiling, so process them as single panels
(not `"pattern": true`). Until each arrives the piece draws a **painted stand-in** (a canvas decal: `xanKublaPaint` in
`krator-master-furniture-xanadu.js`), whose decal key is the id below. Wiring needs the catalog to paint a delivered image into
a decal (a `core/catalog` addition, owed with these sets). Generic enough to reuse: any Xanadu or Sultanate hall can hang them,
and the suzani is any steppe or oasis people's. **10 prompts**, all full colour. Palette (the Xanadu culture's): gold #d4af37,
maroon #7a1a24, saffron #e89a2a, turquoise #1f9aa8, lapis #26449a, night blue #1a2444, ice #d8eef4, rose #c85a6a, cream
#f2e6c8, peacock green #2a7a4a.

`patterns/xanadu/hanging-pleasure-dome` (the decree):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread showing a stately pleasure-dome: a great white onion dome with a gold band and finial on a terraced palace, set in a walled garden girdled round with walls and towers, cypress and blossoming trees on the terraces; below it a sacred river winds in sinuous loops down the panel into a dark mouth of caverns at the foot; a gold sun disk above; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Stylised like a Mughal miniature, flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, night blue #1a2444 sky, turquoise #1f9aa8 river, cream #f2e6c8 dome, peacock green #2a7a4a trees.
```

`patterns/xanadu/hanging-caves-of-ice` (a sunny pleasure-dome with caves of ice):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread: a white and gold dome blazing in a large gold sun at the top, standing on a mountain of pale blue ice carved into three great arched cave mouths hung with icicles, deep blue shadows inside the caves, a fountain bursting from the central cave in a fan of white spray and falling back in sparkling drops; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Stylised like a Mughal miniature, flat and decorative. Full colour: gold #d4af37, maroon #7a1a24, ice #d8eef4, night blue #1a2444, turquoise #1f9aa8, cream #f2e6c8.
```

`patterns/xanadu/hanging-damsel-dulcimer` (the Abyssinian maid singing of Mount Abora):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread: a young East African woman in flowing rose and saffron robes seated on a cushion in the foreground, playing a hammered dulcimer (a trapezoid santur with fine strings and two slender hammers) on her knees, her face turned up in song; behind her a tall purple mountain under a night sky scattered with gold stars, a gold crescent moon; flowers at her feet; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Stylised like a Mughal miniature, flat and decorative, dignified, fully clothed. Full colour: gold #d4af37, maroon #7a1a24, night blue #1a2444, rose #c85a6a, saffron #e89a2a, mountain violet #5a3a6a, turquoise #1f9aa8.
```

`patterns/xanadu/hanging-sinuous-rills` (gardens bright with sinuous rills):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian garden carpet design woven as a silk hanging: a chahar bagh seen from above, four green garden quarters divided by straight turquoise water channels meeting at a central octagonal pool, each quarter crossed by narrow meandering rills, rows of dark cypresses and blossoming fruit trees, rose and saffron flowers scattered over the beds, small birds; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, symmetrical. Full colour: gold #d4af37, maroon #7a1a24, peacock green #2a7a4a, turquoise #1f9aa8, rose #c85a6a, saffron #e89a2a, cream #f2e6c8.
```

`patterns/xanadu/tapestry-pleasure-dome` (the decree, the great tapestry):
```
Landscape, 2048x1365. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven tapestry, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a wide Persian-Mughal court tapestry in silk and gold thread: a panorama of a stately pleasure-dome on its terraced palace at the centre, a great white onion dome with gold bands, encircled by miles of garden girdled with walls and towers, forests and sunny spots of greenery, blossoming incense-bearing trees; a sacred river runs in loops across the whole width from a fountain on the left, through the gardens and into caverns on the right where it sinks toward a dark sunless sea; mountains on the horizon; a border of gold roundels on maroon around the whole. Stylised like a Mughal miniature, flat and decorative. Full colour: gold #d4af37, maroon #7a1a24, night blue #1a2444, turquoise #1f9aa8, cream #f2e6c8, peacock green #2a7a4a.
```

`patterns/xanadu/tapestry-caves-of-ice` (the great tapestry):
```
Landscape, 2048x1365. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven tapestry, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a wide Persian-Mughal court tapestry in silk and gold thread: a white and gold pleasure-dome in a blazing gold sun, its shadow floating on a stream; beneath it a long range of pale blue ice carved into arched caves hung with icicles; from a deep chasm on the left a mighty fountain bursts in a column of spray with rocks flung up like hail, and the river runs out of it across the panel; courtiers in tiny scale on the terraces; a border of gold roundels on maroon around the whole. Stylised like a Mughal miniature, flat and decorative. Full colour: gold #d4af37, maroon #7a1a24, ice #d8eef4, night blue #1a2444, turquoise #1f9aa8, cream #f2e6c8.
```

`patterns/xanadu/tapestry-damsel-dulcimer` (the great tapestry):
```
Landscape, 2048x1365. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven tapestry, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a wide Persian-Mughal court tapestry in silk and gold thread: a young East African woman in rose and saffron robes seated on a carpet at the centre playing a hammered dulcimer (a trapezoid santur with two slender hammers), a circle of listening musicians with an oud, a frame drum and a reed flute, a white dome on the left and a tall purple mountain on the right under a night sky of gold stars; flowers and cypresses; a border of gold roundels on maroon around the whole. Stylised like a Mughal miniature, flat and decorative, dignified, fully clothed. Full colour: gold #d4af37, maroon #7a1a24, night blue #1a2444, rose #c85a6a, saffron #e89a2a, mountain violet #5a3a6a, turquoise #1f9aa8.
```

`patterns/xanadu/tapestry-sinuous-rills` (the great tapestry):
```
Landscape, 2048x1365. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven tapestry, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a wide Persian garden carpet design woven as a tapestry: two chahar bagh gardens side by side seen from above, green quarters divided by straight turquoise channels with octagonal pools at their crossings, every bed crossed by narrow meandering rills, rows of dark cypresses and blossoming fruit trees, rose and saffron flowers, small birds and a pair of peacocks; a border of gold roundels on maroon around the whole. Flat and decorative, symmetrical. Full colour: gold #d4af37, maroon #7a1a24, peacock green #2a7a4a, turquoise #1f9aa8, rose #c85a6a, saffron #e89a2a, cream #f2e6c8.
```

`patterns/common/suzani-roundels` (an embroidered suzani, ivory ground):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole embroidered hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words. Panel: a Central Asian suzani, hand embroidered in silk chain stitch on an ivory cotton ground: six large blossom roundels in two columns, each a red disc ringed with saffron petals and an indigo centre, curling green vines and smaller flowers between them, a border band of red and saffron rosettes on a green vine; visible stitches, slightly irregular hand work. Full colour: ivory #f2e6c8 ground, madder red #a01a2a, saffron #e89a2a, indigo #26449a, green #2a7a4a.
```

`patterns/common/suzani-roundels.b` (the same, madder ground):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole embroidered hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words. Panel: a Central Asian suzani, hand embroidered in silk chain stitch on a deep madder red cotton ground: six large blossom roundels in two columns, each an ivory disc ringed with saffron petals and an indigo centre, curling green vines and smaller flowers between them, a border band of ivory and saffron rosettes on a green vine; visible stitches, slightly irregular hand work. Full colour: madder red #a01a2a ground, ivory #f2e6c8, saffron #e89a2a, indigo #26449a, green #2a7a4a.
```

##### 58. Easter eggs for Erewhon's walls: the Ancient Mariner, Samuel Butler, Caves of Qud (2026-11-17)

The owner, 2026-11-17: "we can have an easter egg or two as well; give me 3 prompts for tapestries/painting related to the Rime
of the Ancient Mariner, 3 related to the works of Samuel Butler, and 3 related to Caves of Qud", then: "can you put them in the
same mughal/persian/orientalist style". Coleridge's other great poem beside Kubla Khan; Butler's Erewhon, which the city is named
for; a nod to Caves of Qud, told in motifs (salt marsh, a many-armed scholar, the great spindle of the ancients), and three to
Kenshi (the owner, 2026-11-17: "give me 3 more that are kenshi related"; the wanderer among giants' bones, the old machine-men,
the shell-backed caravan), never either game's own characters, names or art. Every panel is drawn as the Kubla Khan hangings of section 57 are: a Persian-Mughal court miniature
woven in silk and gold thread, flat and decorative, inside the same border of gold roundels on maroon and an inner border of
turquoise vines, in the Xanadu palette (gold #d4af37, maroon #7a1a24, saffron #e89a2a, turquoise #1f9aa8, lapis #26449a, night
blue #1a2444, ice #d8eef4, rose #c85a6a, cream #f2e6c8, peacock green #2a7a4a), so the easter eggs hang among them unremarked.
All 2:3 portrait panels (1365x2048), the shape of the citadel's hanging (`xanadu_court_kubla_hanging`, the picture 1.5 x 2.25 m),
so each can become a further design of it once the catalog can paint an image into a decal (section 57). Lands in
`core/materials/patterns/easter/`. **12 prompts**, all full colour.

`patterns/easter/mariner-albatross` (the Mariner: the albatross hung about his neck, the becalmed sea):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature: an old gaunt sailor with a long white beard and a turban stands at the rail of a becalmed wooden sailing ship with limp patterned sails, a dead white albatross hung around his neck on a gold cord, his shipmates lying still on the deck behind him; the sea flat and glassy to a high horizon in rows of stylised ripples, coiling water-snakes of green and gold in decorative loops on the water, a small blood-copper sun in a pale sky; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, peacock green #2a7a4a water-snakes, cream #f2e6c8 sky, copper sun #c4562a, sea #5a8a8a.
```

`patterns/easter/mariner-spectre-ship` (Death and Life-in-Death at dice):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature: a skeletal phantom ship with ribs showing through its hull and sails of gossamer, crossing the face of a huge gold setting sun so the sun shows through its bars like a jali screen; on its deck, on a small carpet, two figures play at dice: a skeleton, and a pale woman with red lips and golden hair in flowing white robes, fully clothed; below, the becalmed ship of the dying sailors in silhouette on a red sea, the first gold stars in a night-blue sky; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, night blue #1a2444, sunset red #b8322a, bone #e6dcc6, cream #f2e6c8.
```

`patterns/easter/mariner-ice` (the ice was here, the ice was there):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature: a small wooden sailing ship caught among towering stylised cliffs of emerald-green and white ice drawn like the rocks of a Persian miniature, curling mist in decorative bands, snowflakes as small rosettes; a great white albatross flies out of the fog toward the ship, the turbaned sailors on deck raising their arms to greet it; a pale gold crescent moon above; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, ice #d8eef4, emerald ice #3a9a7a, night blue #1a2444, cream #f2e6c8.
```

`patterns/easter/erewhon-statues` (Butler's Erewhon: the ring of statues at the pass):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, in the Orientalist manner: a high mountain pass between stylised snowy peaks drawn like the rocks of a Persian miniature, and on the saddle a circle of colossal, grotesque stone statues with hollow mouths, wind shown as curling gold ribbons streaming through them; a small foreign traveller in a long coat and wide hat crouches in the snow below, amazed and afraid; far down, a green valley with a white city of domes and gardens; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, snow #eef0ec, granite #6a6e72, peacock green #2a7a4a valley, lapis #26449a sky, cream #f2e6c8 city.
```

`patterns/easter/erewhon-musical-banks` (Butler's Erewhon: the Musical Banks):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, gently satirical: the interior of a grand Musical Bank drawn as a palace hall in cut-away, a pointed-arched iwan with tiled spandrels and coloured glass, a choir of robed cashiers with tall caps singing behind a long gilded counter, musicians with drums and a harp beside them; a few richly dressed citizens politely receive handfuls of strange coins that nobody spends, while ordinary market coins lie neglected on the patterned floor; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, lapis #26449a, saffron #e89a2a robes, rose #c85a6a, cream #f2e6c8.
```

`patterns/easter/erewhon-machines` (Butler's Erewhon: the Book of the Machines, the museum of forbidden machines):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature: a museum of forbidden machines in a palace hall, broken clocks, watches, small engines and delicate brass mechanisms set out in niches like treasures; above them a great tree of life in the Persian manner whose branches bear machines instead of fruit, simple levers and wheels at the roots and ever more intricate clockwork birds and beings toward the crown, as though the machines were growing like living things; a turbaned curator points warily at a pocket watch; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, brass #b08432, peacock green #2a7a4a tree, cream #f2e6c8 walls, lapis #26449a.
```

`patterns/easter/salt-marsh-village` (a nod to Caves of Qud: the salt-marsh village):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a strange far future: a small village of round mud-brick huts on an island in a glittering salt marsh drawn in decorative bands, farmers in hooded robes tending tall blue-green water-vines in flooded plots, a two-headed goat grazing, a giant dragonfly overhead, the broken towers of a vanished civilisation of chrome and glass rising like distant minarets on the horizon, salt pans shining white; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, salt white #f0ece0, peacock green #2a7a4a water-vines, mud brick #a07a50, chrome #8a9aa8.
```

`patterns/easter/mutant-scholar` (a nod to Caves of Qud: the many-armed scholar in the cave library):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a strange far future: a serene scholar with four arms and a ring of extra eyes across the brow, robed in saffron with a gold halo, seated cross-legged on a carpet in a cave library lit by glowing fungus, holding four inscribed stone tablets at once, niches of scrolls and strange relics carved into the rock, a small tame many-legged creature curled at the scholar's feet; sigils that are only ornament, not letters; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, saffron #e89a2a, cave rock #4a3e36, glowing fungus #7ad8a8, cream #f2e6c8.
```

`patterns/easter/rust-spindle` (a nod to Caves of Qud: the spindle of the ancients over the rust jungle):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a strange far future: an impossibly tall, thin tower of dark metal of the ancients rising out of a rust-red jungle of stylised broad-leaved trees, up through curling Chinese-style clouds until it vanishes at the top of the panel, a line of tiny robed pilgrims winding along a path toward its foot, odd beasts among the trees, a large gold moon and a smaller second moon in a night-blue sky; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, rust jungle #a04a2a, dark metal #2a2e36, night blue #1a2444, cream #f2e6c8 clouds.
```

`patterns/easter/wanderer-bones` (a nod to Kenshi: the lone wanderer among the bones of giants):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a harsh far future: a lone ragged wanderer in a wide straw hat and patched robes, a long heavy curved blade across the shoulders, walking a vast pale desert drawn in decorative bands of dune; around and above the wanderer rise the colossal ribs, vertebrae and skull of some long-dead giant creature, and further off the broken stumps of enormous ancient towers; a pale sun and wheeling vultures; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, desert sand #d8c08a, bone #e6dcc6, straw #c9a24a, cream #f2e6c8 sky.
```

`patterns/easter/skeleton-scholars` (a nod to Kenshi: the old machine-men at their ruined library):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a harsh far future: tall, gaunt, ancient mechanical men with bare skeletal frames of dull grey metal and round lamp-eyes, wearing patched scholars' robes, gathered in the half-ruined hall of a vast old library carved into a cliff, one reading a crumbling book, one mending another's arm at a small forge, one gazing up at a cracked star-chart on the ceiling; drifting dust in decorative curls, a dim red sun through a broken arch; sigils that are only ornament, not letters; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, machine grey #6a6e72, lamp-eyes #e8a83a, robes #5a3a6a, cliff stone #a07a50, cream #f2e6c8.
```

`patterns/easter/shell-caravan` (a nod to Kenshi: the caravan of shell-backed beasts through the dust):
```
Portrait, 1365x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole woven silk hanging, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no words, no logos. Panel: a Persian-Mughal court tapestry in silk and gold thread, stylised like a Mughal miniature, set in a harsh far future: a trading caravan winding down the panel in a long S-curve, huge slow pack-beasts with domed armoured shells and thick legs carrying bales and water-jars, hooded traders and guards with spears walking beside them, through a desert of giant pale fungi under an ochre dust storm drawn as rolling decorative scrolls; on a rock above, a long-necked, long-legged beaked predator watches them; a border of gold roundels on maroon around the whole, an inner border of turquoise vines. Original design, no characters or art from any existing game. Flat and decorative, no perspective, every line woven. Full colour: gold #d4af37, maroon #7a1a24, turquoise #1f9aa8, ochre dust #c4943a, shell #8a6a52, fungi #e6dcc6, saffron #e89a2a bales, cream #f2e6c8.
```
##### 43. The Tungang kit (`kits/tungang`, 2026-11-11)

`kits/tungang/PLAN.md` section 7, agreed by the owner on 2026-11-11 ("agree with your suggestions"). The Line's biome
(`biomes/line`) wants the lining segment and the hewn rock too. Wire them into `kits/tungang/materials.json` (and the
Line's) when they come. Numbered 43 because sections 41 and 42 are owed on `claude/rift-hearths-cavern-b8baf6`.

`patterns/tungang/loj-banner` (a loj's banner, carried at meetings and funerals; a single panel, not tiling):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole banner, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a hand-painted guild banner on heavy crimson silk, made by an underground people in honour of their ancestors, the crews of a vanished high-technology transit line: a gold scroll across the top and another across the bottom with worn lettering-shapes that cannot be read; a large central oval painting of pale, hooded tunnel crews raising their hands together at a meeting, dressed in close-fitting padded work suits with high collars, smooth rounded helmet shells under their hoods, small red lamps built into the helmets and chests, tool harnesses across the body, the suits patched with salvaged panels; behind them the smooth curved wall of a perfectly round, machine-bored tunnel lined with glowing strip lights; beneath the oval an emblem of a wheel and a lamp; gold and cream scrollwork in the four corners, a gold fringe along the bottom edge; a thousand years of mending: patched cloth, faded and flaking paint, darned tears, smoke darkening toward the edges. The people and machines in the painting belong to a far-future technology, not to any historical period: no steam, no smoke from machines, no coal, no picks or oil lamps, no nineteenth-century or Victorian clothing, no coats, waistcoats, caps or top hats. Full colour: crimson #7a1a17, gold #c9a24a, cream #f3dfa6.
```

`patterns/tungang/loj-banner.b` (a second banner):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole banner, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a hand-painted guild banner on heavy deep green silk, made by an underground people in honour of the crews of a vanished high-technology transit line: gold scrolls at top and bottom with worn lettering-shapes that cannot be read; a central oval painting of a long train of sleek white cars gliding out of a perfectly round, machine-bored tunnel mouth ringed with lights: smooth rounded white bodies of seamed panels banded with bronze hoops, a rounded sealed cab at the front, one continuous ribbon of lit blue windows with thin bronze mullions, glowing cyan strips along the sill and the roof, running low on a single raised concrete guideway beam, its wheels hidden under the body; hooded crew figures in close-fitting padded work suits and smooth helmets with built-in lamps standing beside the guideway; cream and gold ornament round the oval, a fringe along the bottom; centuries of mending: patches, faded paint, darns, soot. Far-future technology, not any historical period: no steam locomotive, no chimney, no smoke, no rails on wooden sleepers, no overhead wires, no nineteenth-century or Victorian clothing, no coats, caps or top hats. Full colour: green #2f5a3a, gold #c9a24a, cream #f3dfa6, the train's lamps #e8b24a.
```

`patterns/tungang/enamel-signs` (a 4 x 4 atlas of the Line's enamel signs; read as holy marks):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: a 4 by 4 grid of sixteen separate enamel signs, each in its own equal cell on a plain dark grey ground. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no border, no watermark, no words. Signs: vitreous enamel signs on steel from a high-technology transit line, rectangular, round and diamond, with clean modern pictogram design in red on cream, cream on red, cream on green and white on blue; each carries only a large numeral, an arrow, a lamp symbol, a bell symbol, a downward chevron, a simple pictogram of a person in a rounded helmet, or a side view of a sleek rounded train car with one ribbon of windows on a single raised guideway beam (no chimney, no smoke, no rails), never words; every sign chipped at its edges and corners down to black iron, with small rust blooms, screw holes at the corners, and the enamel faded unevenly. Full colour: red #a8382c, cream #e2d8bc, green #2f6a4a, blue #2a4a7a, iron #2a2826.
```

## Delivered by the 2026-11-16 and 2026-11-17 batches, found at step 4's merge (2026-11-22)

Sets the Codex batches made whose prompts were still listed on the integration line.

## 46. The Ancient Transit kit (`kits/ancient-transit`, 2026-11-08)

| `ground.asphalt.lanes` | Worn dark asphalt road surface with faded lane paint: fine aggregate showing through the bitumen (#4a4846, #585450), a patched crack running across, and one broken white lane dash (#d8d4c8, worn to 60%) along one edge of the tile and a faded yellow edge line (#c8a040) along the other, so the tile repeats as a lane. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |

| `ground.ballast.rail` | Railway track ballast: angular grey granite stones 3 to 6 cm (#7e7a74, #8a8680, #6a6660), packed, dusty with rust-brown fines between them (#6a4a36), two faint darker bands across the tile where sleepers lay. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |

| `metal.rail.rusted` | The head and web of a steel rail a thousand years idle: flaking orange-brown rust (#8a4a2c, #a65a36) over pitted dark steel (#4a4644), the running surface a dull grey band along the tile's middle with rust creeping over it, scale lifting at the edges. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |

## 51. The Rift battery (`biomes/galvanic`, 2026-11-11)

| `organic.reef.galvanic` | The skin of a mineral reef grown by microbes in acid water: knobbly black iron-oxide crust (#1e1c1c, #2e2826) studded with small brassy pyrite knobs (#b89a4a), a thin-film peacock tarnish over the knobs (iridescent blue, violet and gold, #3a4a8a, #6a3a7a, #c8a040, kept faint), wet sheen in the hollows, orange ochre (#a65a2a) caught in the crevices. Macro, even light. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |

## 52. The Arch (`biomes/arch`, 2026-11-11)

| `rock.hyaloclastite` | Hyaloclastite breccia: angular shards of black volcanic glass 1 to 6 cm (#1c1c1e, #2a2826) cemented in an ochre-yellow to brown palagonite matrix (#a07a3a, #8a6430, #b88e48), a few vesicular grey clasts, granular and crumbly. Full colour: not tinted. |

## 58. The Qiblai kit (`kits/qiblai`, 2026-11-11)

| `metal.gold.sheet.beaten` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Tibetan temple's gilt roof sheet: hand-beaten copper sheets fire-gilded with gold, laid in overlapping rectangular panels about 60 by 40 cm with narrow raised seams between them, every panel covered in small overlapping hammer facets, the gold rich and warm (#d8a838, #c8902a, #e8c060) and worn thin on the facets' edges so the coppery red beneath shows through (#a8583a), a little dark grime in the seams (#5a4024). Full colour: keep the gold and copper as they are, do not tint. |

| `metal.copper.mantra` | Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no letters, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the hammered copper skin of a great prayer wheel's drum: six plain horizontal bands of smooth beaten copper, each between two raised beaded ridges, the copper reddish-brown (#a8603a, #8a4a2c) with fine hammer facets, the beads rubbed bright by hands (#d89058), green-blue verdigris (#4a8a78) and dark tarnish (#3a2a20) gathered along the ridges. The bands stay blank: the script is drawn over them in the game. Full colour: keep the copper and verdigris as they are, do not tint. |

| `wall.mural.temple` | Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on painted wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no text, no letters, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Himalayan temple's mural in mineral pigments on smooth lime plaster: a repeating frieze of seated robed figures with gold haloes in rows, each on a lotus seat, between them eight-spoked golden wheels and pairs of kneeling deer, the ground a deep malachite green and azurite blue (#2f6a52, #2a4a8a) with cinnabar red robes (#a8302a), saffron (#d8862a), white (#eee8dc) and gold outlines (#d4b040), fine black ink linework, the paint worn and faintly crazed, soot-darkened at the top. Full colour: keep the pigments as they are, do not tint. |

| `ceiling.coffer.mandala` | Seamless tileable texture, square, 2048x2048. Orthographic view looking straight up at a flat painted ceiling filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no text, no letters, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a temple's painted wooden ceiling of square coffers about 60 cm across, four by four in the tile, each coffer a lotus mandala: an eight-petalled lotus in red and gold (#a8302a, #d4b040) on a deep blue ground (#1e3a6e), ringed in green and white (#2f7a4a, #eee8dc), the coffers framed by narrow beams painted with a running red-and-gold scroll, the colours slightly faded and smoke-darkened. Full colour: keep the colours as they are, do not tint. |

| `cloth.rug.temple` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a hand-knotted wool temple rug, the field a deep madder red (#8a1e24) worked with a repeating lattice of small golden eight-spoked wheels and lotus rosettes (#d4a03a), outlined in indigo (#1e2a5a) and ivory (#e8dcc4), the pile short and slightly worn in paths, the knots just visible. Full colour: keep the colours as they are, do not tint. |

## 60. The mined goods' resource nodes (`kits/resources`, 2026-11-16)

`rock.magnetite` (the lodestone node's boulders; the Arch's lodestones and the Compass Hills' ore):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a weathered face of massive magnetite iron ore: dense iron-black rock (#1a1a1c, #242426, #2e2c2a) with a dull metallic sub-lustre, granular texture of small octahedral crystal faces 1-4 mm catching the light faintly, a thin brown-red rust bloom (#5a3424, #6e3e26) along a few hairline cracks, and short bristly tufts of black iron filings clinging in two or three small patches. Full colour: not tinted.
```

`stone.nephrite` (the jade node's boulders and their sawn face; any jade carving or inlay):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a sawn and lightly polished face of nephrite jade: deep spinach-green to leaf-green stone (#2e5a36, #3a6a3e, #4e7e4a) with a waxy, slightly translucent depth, soft cloudy mottling and fine fibrous streaks running one way, a few small black chromite specks (#1a1e1a) and one pale apple-green band (#7aa86a). Full colour: not tinted.
```

`rock.amber.blueearth` (the amber node's cut bank: amber in its bed):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a freshly cut face of "blue earth", the glauconitic clay sand that amber is dug from: damp blue-grey to green-grey clay (#5e6a6e, #6a7a80, #586468) with fine dark green glauconite grains, a few flakes of black lignite and wood (#2a2420), and rounded nodules of raw amber 1-4 cm embedded in it, their crusts dull ochre (#a8681e) and, where a nodule is broken, clear honey to cognac amber (#d88a1e, #e8a83a, #b8601a). Full colour: not tinted.
```

## 62. Grēṭ-Āil, the Azure Dream's Hall of Dreaming (`settlements/azure-dream`, 2026-11-16)

| `ceiling.night.stars` | Seamless tileable texture, square, 2048x2048. Orthographic view looking straight up at a flat painted ceiling filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no text, no letters, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Himalayan monastery's painted wooden ceiling of planks about 25 cm wide, painted as the night sky: a deep lapis and azurite blue ground (#142a5e, #1a3570, #20407e) laid on unevenly so faint brush sweeps show, scattered with small eight-pointed gold-leaf stars of three sizes (#d8b040, #c89a30), the largest about 4 cm, and fine silver-white dots between them (#d8dce6), and, sparse and evenly spaced, four small eight-spoked golden wheels about 12 cm across; the gold slightly rubbed, the blue darkened with lamp smoke along the plank joints. Full colour: keep the blue and gold as they are, do not tint. |

| `wall.mural.dream` | Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on painted wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no text, no letters, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Himalayan temple mural in mineral pigments on smooth lime plaster, a repeating frieze in two registers: below, rows of robed sleepers lying on low cots under blue blankets, their eyes closed, seen from the side; above them, in curling white clouds on a deep azurite night (#1e3a7a, #2a4a8a) with gold stars, a woman in a flowing robe playing a hammered dulcimer on her lap, a golden halo behind her, beside her a large eight-spoked golden wheel; robes in white, saffron and pale blue (#eee8dc, #d8862a, #8aa8d8), gold outlines (#d4b040), fine black ink linework, the paint faintly crazed and soot-darkened toward the top. Full colour: keep the pigments as they are, do not tint. |

| `cloth.blanket.azure` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a hand-woven wool blanket, plain weave with a slightly felted, soft surface and the yarn's twist just visible: broad bands of deep indigo (#1e2e6a) alternating with narrower bands of undyed cream wool (#e8e0cc), each cream band edged on both sides by a thin saffron line (#d8902a), and in the indigo bands a row of small woven cream diamonds every 10 cm; the bands run across the image, about 18 cm repeat, a little uneven as hand weaving is. Full colour: keep the colours as they are, do not tint. |

## 56. The Firebliss Range's and Korona's pancake domes (`biomes/firebliss`, `biomes/korona`, 2026-11-12)

| `rock.rhyolite.flowbanded` | A cliff face of flow-banded rhyolite lava: thin wavy bands of black glassy obsidian (#141416, #22222a) alternating with dull pink-grey and ash-grey devitrified rhyolite (#8a7a78, #a09490, #6e6a6c), the bands folded and stretched as a stiff lava flowed, with small white spherulites (#d8d4cc) strung along a few grey bands and conchoidal fracture surfaces catching a faint sheen on the black ones. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |

## Delivered sets still listed at step 4's merge, found by the second prune (2026-11-23)

## 47. The Firebliss Range (`biomes/firebliss`, 2026-11-10)

`ground.snow.ash` (station 4, Firebliss Mons, and the plume's track on the range's south-east snow: the snow under the plume, drawn now as
`ground.snow` greyed by the plume's ash-fall mask in the paint, `aAshfall` in `84-host-ground.js`; a family under the snow layer where the deposit is high):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: old wind-packed snow on a volcano's flank dusted and streaked with fine dark basaltic-andesite ash: grey-white snow with a sugary grain, the ash lying in soft dark grey wind streaks and patches, thicker in the small hollows of the snow's surface, a few scattered black lapilli grains, thin grey-brown sun-cupped edges where the ash has warmed the snow, no footprints, no plants. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## 61. The Xanadui fort (`kits/xanadu`, the fort asset of `settlements/strongwall/PLAN.md` section 5, 2026-11-16)

`wall.rubble.limewash` (the curtains, towers and keep of every dress but `earth` and `scrap`; family `xFortWall`, 3 m a tile;
today `rock.old_stone_wall` bare, or `plaster.white_stucco_02` smooth, neither of them a dzong's wall). Near-colourless, so the
kit's wash palette tints it:
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Himalayan fortress wall of rough rubble masonry, irregular split field stones 15 to 50 cm across laid in mud mortar with small flat chinking stones packed in the gaps, the whole face under many coats of thick lime wash that has been poured from above, so the wash runs down in soft vertical drips and ridges and gathers thicker in the hollows between stones, the stones' lumps still reading through it; in scattered patches the wash has flaked away to show grey stone and brown mud mortar beneath, with fine rain streaks and a faint grey grime. Near-colourless: white, pale grey and grey-beige only, so it can be tinted.
```

`wood.gate.studded` (the gate leaves of every fort; family `xGate`, one leaf 2.4 m wide a tile; today `wood.wooden_gate` with no
iron). Full colour:
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the face of a heavy fortress gate leaf in the Indian manner: vertical planks of dark weathered hardwood 25 to 30 cm wide, sun-checked and split along the grain (#5a4632, #6e5a44, #3e3024), crossed every 60 cm by broad hand-forged iron straps fixed with rows of large domed nail heads, and between the straps a regular grid of pointed iron spikes about 10 cm long, seen point-on as round iron studs; the iron black-brown (#2e2a26, #3a3430) with rust bleeding down the wood below each stud and strap (#6a3a20, #8a4a26). Full colour: keep the wood and iron as they are, do not tint.
```

`wall.limewash.scorched` (the `damaged` and `ruined` states: the burnt gate's towers, the barracks after a fire; family
`xScorch`, 3 m a tile; today the wash darkened by the material's colour, which reads as grey paint, not soot). Near-colourless:
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a lime-washed plaster wall over rubble after a fire: broad soft blotches of black soot and smoke-staining scattered over the white wash, densest in irregular patches across the tile and fading through greys to clean white between them; in the worst places the lime is calcined to a crumbly grey and has spalled off in flakes, showing heat-cracked stone and burnt mud mortar; soot washed down by rain in thin vertical streaks. Near-colourless: white, greys and black only, so it can be tinted.
```

## 59. The Tungang kit (`kits/tungang`, 2026-11-11)

`patterns/tungang/loj-banner.c` (a third banner):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole banner, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no watermark, no readable words. Panel: a hand-painted guild banner on heavy dark blue silk, made by an underground people in honour of the crews of a vanished high-technology transit line: gold scrolls at top and bottom with worn lettering-shapes that cannot be read; a central oval painting of a column of hooded crew figures in close-fitting padded work suits and smooth helmets with built-in lamps, carrying long slender cutting tools and cable reels, walking down into a perfectly round, light-ringed tunnel mouth, while a red sky burns above the mountains behind them and the tall slender white towers of a gleaming city break and fall on the horizon; two clasped gloved hands in a gold medallion beneath the oval, cream and gold corner scrolls, a fringe along the bottom; centuries of mending: patches, faded paint, darns, soot. Far-future technology, not any historical period: no steam, no smoke from machines, no picks or oil lamps, no nineteenth-century or Victorian clothing, no coats, caps or top hats. Full colour: blue #1f2a4a, gold #c9a24a, cream #f3dfa6, red sky #a8382c.
```

`patterns/tungang/crew-mosaic` (the platform's landmark wall; a single panel):
```
Square, 2048x2048. A flat, front-on decorative panel filling the whole frame edge to edge: one whole mural, not tiling. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no border, no watermark, no words. Panel: a worn monumental mosaic mural in a heroic civic style with bold, simplified shapes, showing the crews of a vanished high-technology transit line: three tall stylised figures in close-fitting sealed work suits with high collars, smooth rounded helmets with glowing lamp visors and tool harnesses, holding light-wands and long slender cutting tools; behind them a sleek white train with a rounded sealed cab, bronze hoops and one continuous ribbon of lit windows glides out of a perfectly round, light-ringed tunnel mouth on a single raised guideway beam, its wheels hidden under the body; rays fanning out from a great lamp above; far-future technology, not any historical period: no steam locomotive, no chimney, no smoke, no rails, no coats, caps, overalls or nineteenth-century clothing; small tesserae of ceramic, coloured glass and bits of scrap metal; many tiles missing in patches showing grey mortar beneath, cracks running through, grime and soot darkening the upper part. Full colour, muted by age: brick red #8a3a2c, ochre #b8893a, deep green #3a5a44, gold glass #c9a24a, grey mortar #8a867c.
```

`glass.moonglass` (the Glaziers' window panes: potch, the common opal with no fire, sliced thin; `kits/tungang` key `potch` and
the panes, now `glass.frosted` through KGLASS; seen lit from behind at dusk):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Surface: thin translucent slices of common opal (potch) with no play of colour, laid edge to edge like small panes, each slice 8 to 12 cm across: milky white to pale grey-blue, soft cloudy silica banding and faint growth lines, a few tiny inclusions, the edges of each slice slightly ground and frosted. Colour: milk white #e2e4dc, cloud grey #cfd6d2, a faint blue cast #c4d4dc.
```

## 54. The Cliff Lungs (`biomes/clivobredos`, 2026-11-11)

**`organic.lung.ring`**: the ring's sun-side skin, ribbed in a shallow helix; tintable (the pressure band is the tint). Stand-in: `organic.pleat.skin`.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: the living skin of a huge fleshy tube, taut and
slightly glossy, crossed by broad shallow ribs running diagonally at about
twenty degrees from vertical, each rib a smooth rounded ridge a hand wide
with a fine crease along its crest, the skin between the ribs finely
pebbled with small pores and faint branching veins just under the surface.
Keep colours natural but slightly muted and even, so the texture can be
tinted to different palettes without looking stained.
```

**`organic.comb.throat`**: the throat comb, wet black; full colour. Stand-in: `organic.tendril.banded`.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a wet black organic comb, thousands of short
soft black filaments (#141210) packed in dense parallel rows like a baleen
plate or a gill, beaded with clear water droplets, the rows wavering
slightly, with a few pale grey-green specks of trapped dust and pollen
(#9aa58a) caught between the filaments. Full colour: not tinted.
```

**`organic.husk.dry`**: a dead ring's papery split skin; tintable. Stand-in: `organic.lichen.plates`.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: the dried dead skin of a huge fleshy tube, thin,
papery and brittle, split along shallow diagonal ribs into curling flakes,
the surface crazed with fine cracks, dusty, with darker fibrous layers
showing where the outer skin has flaked off. Keep colours natural but
slightly muted and even, so the texture can be tinted to different
palettes without looking stained.
```

**`card.fallout.lawn`**: the fall-out lawn's jungle seedlings, a cut-out on magenta. Stand-in: a canvas card drawn in `src/72-biome-lung.js` (KNOWN_ISSUES.md says so).

```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta
background (#ff00ff); no magenta, pink or purple anywhere in the subject; no
grey or white background. Flat, even, shadowless lighting. Subject: ten
separate clumps of young tropical seedlings as a lawn, each clump a crowd of
big soft cotyledons and first leaves in several shapes (round, heart-shaped,
palmate, strap-like), bright fresh green (#5fae3c to #8fd05a), a few clumps
yellowing and browning at the edges, no flowers, no soil. No text, no border,
no watermark.
```

## Delivered sets still listed at step 4's merge, found by the second prune (2026-11-23)

## 63. Copper Glacier's azurite tarn (`biomes/copperglacier`, station 11, 2026-11-17)

`rock.azurite` (azurite seams and nodules in contact marble over the Copper Tarn; full colour, 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on rock face filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a weathered copper skarn: pale grey-white contact marble (#d8d4cc) cut by irregular seams and veinlets of deep azure-blue azurite (#1f3f8f, #2a55b0) a few centimetres wide, with small botryoidal azurite nodules and radiating crystal sprays in the thicker seams, patches of green malachite (#2f7a52) where the azurite has altered, thin rusty limonite rims along the seam edges (#8a5a2a), and fine sugary marble grain between. Full colour: keep the minerals as they are, do not tint.
```

## 57. The Coyote kit (`kits/coyote`, planned 2026-11-16)

`brick.mud.coursed` (the Valley's and the Tierhounds' walls, unplastered; near-colourless, the kit tints it by place; 2 m a tile;
the courses run left to right):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall of hand-moulded sun-dried mud bricks laid in level courses running left to right, about fourteen courses from top to bottom, each brick roughly 40 cm long and 12 cm tall, slightly irregular and soft-cornered as if pressed in a wooden mould and dried in the sun, laid in a running bond with thick joints of the same mud as mortar, the joints a little recessed and smeared; chopped straw showing in the bricks' faces as short pale streaks, small pebbles and pits, fine shrinkage cracks, a few bricks eroded rounder than their neighbours and a few with finger marks; the brick and the mortar almost the same earth colour, the mortar a shade lighter. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`patterns/coyote/kilim` (the rugs, blankets and saddle cloths; full colour; a pattern sheet, cropped to its period):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a flat-woven wool kilim seen straight on, the weave's fine horizontal weft ribs visible all over, in hand-spun wool dyed with saffron yellow (#d9a521), lichen purple (#6a2e5c), pomegranate-rind brown (#7a4a26) and the undyed cream (#e6dcc6) and dark brown-grey (#4a4038) of goat and sheep wool; in horizontal bands running left to right: a broad band of nested stepped lozenges in purple and cream, a narrow band of a single continuous line that rises and falls in steps like a melody written as a line (a stepped meander, cream on brown), a band of small paired triangles like pricked ears in yellow on purple, and the bands repeating; small slit gaps where two colours meet on a vertical, slight irregularity in each motif as in hand weaving, the dyes a little uneven (abrash) along the rows.
```

`patterns/coyote/frieze` (the painted band on a limewashed shrine front and in the painted rooms; full colour; a pattern sheet,
tiling left to right, about 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Bronze Age wall painting in earth pigments on a slightly uneven white limewash plaster (#ece6d8) with brush marks and a few fine cracks: across the middle of the panel a procession of three long-legged running birds in profile, each a slim crested ground bird with a long straight tail held level, legs stretched mid-stride and a small speed-flick of lines behind its feet, painted in red ochre (#9a3a22) with black (#2a2622) outlines and a yellow ochre (#c89a3a) eye and crest; above and below them a border band of a continuous stepped line that rises and falls like a melody drawn as a line, in black, and a row of small red ochre dots; flat colour fields, hand-painted, the edges of the colour a little soft, the ochre slightly faded and rubbed in places so the plaster shows through.
```

`patterns/coyote/turquoise-mosaic` (inlay on the rich and royal goods, the king's bench and boxes; full colour; a pattern sheet,
about 20 cm a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a mosaic of small hand-cut turquoise tesserae, each 4 to 9 mm and irregular, set close in a dark resin bed (#1e1a16), the turquoise in many tones from sky blue (#5cb8b0) to deep green-blue (#2e8a7e) and pale chalky blue (#9acfc4), some with fine dark matrix veins (#4a3e30); through it a pattern of a continuous stepped line that rises and falls, laid in tiny pieces of red spiny-oyster shell (#b04a32), and a row of small black jet (#141210) triangles along its edge; the stones polished, with a faint soft sheen and slight unevenness in their surfaces, the resin showing as thin dark lines between them.
```

`card.feather.ostrich` (the plumes: fans, riders' tassels, the feather stores' bundles; a sheet of four, one cell a plume, wired
as a family with `"cell"`; near-colourless, the kit tints the white and black plumes):
```
Square, 2048x2048. Orthographic view of four separate ostrich plumes in a 2x2 grid, each centred in its quarter of the frame with magenta all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the objects, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Objects: ostrich feathers, each a long soft drooping plume about three times as long as it is wide, its thin quill running from the bottom of its cell up the middle and curving over at the top, the barbs long, loose and fluffy, not zipped into a vane, hanging in soft wavy strands that thin to wisps at the edges and tip so the magenta shows between them; one plume broad and full, one narrow and young, one curled over at the tip, one a little ragged; all four in a pale neutral grey-white with faint darker shading in the depth of the barbs. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## 65. The Marr kit (`kits/marr`, 2026-11-18)

`library/stone.coral.colonial` (near-colourless, tintable; replaces `stone.sandstone.ashlar` on `maCantera` for San Juan / Cartagena coquina and coral-stone walls, bastions, garitas, and portals):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a colonial sea-fort and portal wall of dressed coquina and porous coral-limestone ashlar (piedra ostionera), rectangular blocks about 60 by 30 cm in level courses with staggered joints, wide pale lime-and-sand mortar joints, the stone faces pitted with tiny fossil shell cavities and sea-salt weathering, a faint trace of dark tidal damp in a few mortar lines. Keep colours natural but slightly muted and even, a warm mid grey, so the texture can be tinted to different palettes without looking stained.
```

`patterns/marr/azulejo-maritime` (full colour; replaces `patterns/common/zellige-blue` on `maZellige` for courtyard fountain dadoes, the Navigators' Guild, Customs House, and Governor's Palace wainscoting):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall dado of hand-painted Spanish colonial glazed ceramic azulejo tiles, a four-by-four grid of 20 cm square tin-glazed white tiles (#f2ede2) with fine crazing and narrow mortar joints, painted in deep cobalt blue (#1e4e7a), sea turquoise (#246e68), warm ochre (#dfa848) and burnt orange (#d86228) with an interlocking compass-star rosette at the four-tile crossings and scrolled ocean wave and rope strapwork framing each square. Full colour, do not mute.
```

`patterns/marr/iron-scrollwork` (cut-out alpha card on magenta; wrought-iron gallery balustrade panel for New Orleans / French Quarter balconies):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background. Flat, even, shadowless lighting. Subject: a seamless horizontal wrought-iron balcony railing panel filling the frame from left edge to right edge (so it tiles horizontally), top rail at the top edge and bottom rail at the bottom edge, forged in matte carriage-black and dark Charleston green-black iron (#1c2220) with slender vertical bars, delicate S- and C-scrolls, a central maritime compass-rose medallion, and small forged brass collar rings (#c8983c) where the scrolls meet. No text, no border, no watermark.

```

## 66. Kirstabal's slate town wall (`settlements/kirstabal`, the Xanadu kit's opt-in wall `kits/xanadu/src/87k2-xa-slate-wall.js`, 2026-11-17)

`wall.slate.coursed` (the curtain, the gate pillars, the bastions and buttresses; 2 m a tile; near-colourless so the families'
colour can tint it lighter or darker):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an old town wall built of thin split slate laid flat in long narrow courses like Chiang Mai's thin bricks, each slab 3 to 6 cm thick and 20 to 60 cm long, the courses straight but each slab's edge slightly ragged and chipped, laid with thin grey lime mortar joints set back a little so every course casts a fine dark line; a few slabs a shade darker or lighter, faint rust-brown iron staining in streaks, pale lime bloom in the joints, a little dark weathering grime and specks of grey-green lichen. Blue-grey and charcoal slate only, low saturation, so it can be tinted.
```

## 67. The Xanadu kit's works pieces (`kits/xanadu/extra/88g-xa-works.js`, the build-out's wave 0.1, 2026-11-17)

`ground.dyeworks` (the yard under the dye works' vats and drying lines, Ḍāiyar and Wībhar; 4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the packed earth and worn flagstone yard of an old dye works, pale dusty earth with a few broken flat stones set in it, soaked over years with spilled dye: broad irregular stains and drip trails of deep indigo blue, madder red and saffron yellow, the colours bled into the earth and faded at their edges, darker where wet, a few puddle rings and splash marks, fine grit and scattered straw. Muted, earthy, not bright.
```

`ground.sulfur.crust` (the crust beds and the spring's edge at the sulfur works, Hoṭ-Bāṭh; 4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the crusted ground round a volcanic hot spring where native sulfur is scraped: a brittle lemon-yellow sulfur crust in thin cracked plates and needle crystals over pale grey-white mineral mud, patches scraped back to the grey mud with rake marks, small orange and ochre stains, a few white salt efflorescences, hairline cracks and tiny vent holes. Natural, slightly dusty, not glossy.
```

## 64. The eastern highlands' combed beech (`biomes/ehighlands`, stations 5 and 6, 2026-11-15)

`card.beech.southern`:
```
Square, 2048x2048. Orthographic view looking straight down on nine separate leafy sprays in a 3x3 grid, each centred in its third of the frame with magenta all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the objects, with no shadow cast on the background. Flat, even, shadowless lighting: no highlights, no vignette. No perspective, no text, no border, no watermark. Objects: flat sprays of a southern beech (Nothofagus) of a cold cloud forest, each a thin dark twig branching in one plane like a fishbone, densely set with small, stiff, oval leaves a centimetre or two long with finely toothed edges, overlapping in neat rows along the twigs, the twig's cut end at the top of each cell and the spray fanning down and out from it. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## 72. Utari-Kuran totem triad, Painted Men & Dzagh-Vardzi (`kits/hayrant`, `kits/timpar-kuran`, `kits/hueru-kuran`, `kits/painted-men`, `kits/dzagh-vardzi`, delivered 2026-11-28)

`wood.totem.adzed` (also `.b`; shared carved totem-pole shaft timber for `kits/timpar-kuran`, `kits/hueru-kuran`, and `kits/hayrant`; tintable, 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: hand-carved monumental conifer totem-pole timber worked with curved elbow-adzes and u-gouges, vertical wood grain covered with crisp rhythmic scalloped adze facets, deep bevelled relief channels carving abstract interlocking Pacific-Northwest ovoids, feather-scales and Jomon spiral cord-ribs ~18 mm deep, occasional tight wooden peg dowels and hairline seasoning checks, zero paint. Keep colours natural pale-to-mid warm grey-brown wood and slightly muted and even, so the texture can be tinted to red-cypress, silver driftwood or birch-tarred larch without looking stained.
```

`patterns/hayrant/cyber-formline` (also `.b`, `.c`; Cyber-Hayrant totem wing-boards and *yaodong* gable friezes in `kits/hayrant`; full colour pattern sheet, 1.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a syncretic cyber-totem relief panel of birch-tarred black larch wood (#221e1c) carved with Pacific-Northwest swelling formline ovoids, split-U ribs and Ainu thorn-spirals whose recessed channels are inlaid with gleaming etched gold and copper printed-circuit-board traces (#d8b24a and #b27a3c), cave-madder crimson lacquer pockets (#8e2f28), small glazed celadon porcelain pin-insulator bosses (#8fb8a0), horizontal closed sleeping-eye slits, and thin glowing cyan phosphor telemetry bars (#52dfe6). Full colour: not tinted.
```

`metal.totem.cyber` (also `.b`; Cyber-Hayrant dorsal totem conduit spines and terminal housings in `kits/hayrant`; full colour, 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: salvaged arcology cyber-totem chassis plating arranged in vertical modular bands: brushed dark titanium-gunmetal plates (#363b42) and weathered off-white ceramic armour panels (#dad4c8) bolted with bronze hex-studs (#9c7a3c) over recessed channels of braided copper wire, ribbed celadon-glazed ceramic insulator collars (#88b29a), fine pierced brass cooling grilles, and narrow recessed cyan glass indicator slits (#4ad8e2). Full colour: not tinted.
```

`patterns/timpar/formline-crest` (also `.b`; true periodic Tlingit + Jomon/Ainu plank-house and totem-wing screen for `kits/timpar-kuran`; full colour pattern sheet, 2.0 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom as a true translation repeat without mirror seams. Material: hand-adzed split red-cypress planks (#9a5838) painted in matte waterproof salmon-egg tempera with bold Pacific-Northwest Tlingit formline and Ainu moreu thorn-spiral ornament: continuous swelling lignite-black primary formlines (#16181b) enclosing wide-open fierce ovoid eyes, cinnabar-red secondary U-forms and tongue-scrolls (#b63124), and celadonite-verdigris teal tertiary trigons and eye-sockets (#267a72), paint slightly worn along adze ridges to show wood grain beneath. Full colour: not tinted.
```

`patterns/hueru/nautical-totem` (also `.b`; maritime whale, pelican & sea-beast totem relief panel for `kits/hueru-kuran`; full colour pattern sheet, 1.8 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a salt-weathered coastal totem relief carved from silvered driftwood (#968c7c) and inlaid with bleached whalebone (#e8e1cf) and dark fibrous baleen (#28262a): interlocking nautical crests of breaching whale tail-flukes, long-billed diving pelicans with distended throat pouches, coiling octopus tentacles with bone suckers, and Jomon wave-scrolls, every creature set with wide-open round inlaid emerald-nephrite (#288656) and iridescent sea-shell (#bfe0d8) eyes, accented in soot-terracotta (#b25432) and verdigris (#468876). Full colour: not tinted.
```

`patterns/painted/rarrk-bark` (Arnhem Land *rarrk* cross-hatched bark and *Pukamani*/*Lorrkon* pole wrap for `kits/painted-men`; full colour pattern sheet, 1.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: flattened cured rough canyon-oak inner bark (#7a563c) painted edge to edge in traditional Australian Aboriginal Arnhem Land rarrk style: crisp geometric clan compartments filled with fine hand-brushed parallel cross-hatching, X-ray animal spine-and-rib lattices, and dotted songline bands in five matte earth pigments: iron red-ochre (#a83824), yellow-ochre (#d49b35), pipeclay white (#ede6d6), charcoal black (#1c1a18), and celadonite green-teal (#3b8478). Full colour: not tinted.
```

`rock.danxia.handstencils` (also `.b`; *Yanta-Rringka* blown-ochre hand-stencil & track-ring cliff face for `kits/painted-men`; full colour, 2.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on stone wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a smooth desert-varnished crimson-orange and buff danxia sandstone cliff wall (#b65238 to #cf8a5a) covered in ancient indigenous rock art: clusters of negative open-hand stencils created by blowing wet pipeclay white (#f0eadc), yellow ochre (#d8a23c), charcoal (#22201e) and deep orchil mulberry-red (#7e2854) pigment over spread hands, interwoven with painted concentric waterhole circles and animal track lines, weathered into the sandstone grain. Full colour: not tinted.
```

`patterns/dzagh-vardzi/tuff-panduri-frieze` (carved *Akhtamar* apricot-tuff, *panduri* lute, *qvevri* & nephrite frieze for `kits/dzagh-vardzi`; full colour pattern sheet, 2.0 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative stone panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Caucasian Akhtamar-style architectural stone relief band built of warm apricot-rose volcanic tuff (#d6896b) framed top and bottom by dressed charcoal basalt mouldings (#34363c): deep crisp stone carving (~20 mm relief) of interlaced apricot and pomegranate vines enclosing roundels of seven-string panduri lutes, buried qvevri wine-amphorae, and inlaid polished emerald-nephrite cross medallions (#28865a) with golden skarn bosses (#d8a85a). Full colour: not tinted.
```

---

## 86. Delivered 2026-12-01 by Meshy (gpt-image-2, the owner's credits; `tools/textures/gen_meshy.py`'s first run)

Sent in Meshy's 600-character form (`tools/textures/meshy-short.json` or the shortened boilerplate; the form sent is each set's `meta.json` `prompt_sent`); processed by `tools/textures/batches/meshy-2026-12-01.json` and `-cards.json`. In the library, **not wired**: each build takes its set at its next pack. The chasm-web card (card.web.chasmcable) came back off-prompt (orb webs on rope) and stays owed.

`rock.ironstone.banded` (the jet-black banded-ironstone tors, the `lodestonespire` crags, the station 2 scarp and the gorge's
river palisades: the `rock.ironstone` and `rock.banded` families, under the `banded-ironstone` KSTRATA recipe; the stand-ins now are
`rock.hematite.mirror` and `rock.gneiss.banded`; full colour; 2.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on rock face filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a weathered outcrop of banded iron formation, the bands running roughly horizontally across the whole frame: dense iron-black magnetite and steel-grey specular hematite bands (#1c1d21, #2e3036, #44474e) with a faint metallic grain, alternating with blood-red to brick-red jasper and chert bands (#8a2a22, #a8402e) and thinner pale grey chert seams (#9a8e86), the bands from a few millimetres to several centimetres thick, gently wavy, pinching and swelling, with one or two small tight crumpled folds; a few hairline joints crossing the bands at right angles, rust-brown and ochre staining (#8a4a26, #a8742e) bleeding down from them, the surface rough-weathered rather than polished. Full colour: not tinted.
```
- Delivered 2026-12-01: `rock.ironstone.banded`.

`ground.cloudforest.litter` (band B's floor, 1.5-1.9 km in the cloud core: wet litter and moss under the comb frills and the old
stock; the stand-in now is the `ground.moss` family (`ground.moss002`); full colour (the Rift's ground families keep 1.0); 3 m a
tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects standing up, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the sodden floor of a high cloud forest, a thick layer of wet fallen leaves, small twigs and fine hanging-lichen threads matted together with low cushions of grey-green and moss-green moss (#4e6a3e, #7c8a70), the leaves dark brown and grey-brown and half rotted (#5a4a36, #6a5a40), scattered among them small fallen fins, long narrow translucent pale glass-green blades (#a8e0c0) with fringed edges, some fresh and some wilted brown, tiny clear water droplets beaded on the moss and the fins, dark wet soil (#2e2a22) showing in a few gaps. Damp, cool, matte. Full colour: not tinted.
```
- Delivered 2026-12-01: `ground.cloudforest.litter`.

`bark.mangrove.tealsap` (the prop-root and trunk bark of the teal-sap nickel mangroves, `verdigrismangrove`, on the shoal and
skerry stations, weeping latex from storm scars; the stand-in now is `bark.prismgum` tinted #24b8b0; full colour; about 1 m a
tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the bark of a mangrove prop-root, dark grey-brown (#3a3430, #4a423a) and fairly smooth with fine lengthwise fissures and small raised corky lenticels, dusted in patches with dry white salt crust (#d8d6cc); crossing it on the diagonal, several narrow storm-checks and chafe scars where the bark has split open, and from each one a bright opaque turquoise-teal latex (#1fb3a8, #2fc8b8, darker #137a72 where it has dried) has wept and run down in thick beads and drips, pooling and drying into glossy crusts in the fissures below the scar. Full colour: not tinted.
```
- Delivered 2026-12-01: `bark.mangrove.tealsap`.

`tile.dome.bannai` (the domes' and drums' glazed brick, laid in banna'i pattern: the Pleasure Dome, the temples' drums; 2 m a
tile; full colour; the glazed class, so its normals are packed at 8 bits on the web):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a Persian banna'i wall of small fired bricks laid in running bond with thin pale mortar joints, about a third of the bricks glazed in deep turquoise and cobalt blue and the rest left plain warm buff, the glazed bricks set to form a repeating angular geometric pattern of interlocking squares and stepped diamonds; the glaze slightly uneven with fine crazing and a few chipped corners showing the buff body beneath, the plain bricks a little rough and sandy. Full colour: turquoise #2aa3a0, cobalt #1f3f8a, buff brick #c9a77a, mortar #d8cdb8.
```
- Delivered 2026-12-01: `tile.dome.bannai (processed as a pattern sheet: cropped to its period)`.

#### `patterns/jimjam/astral-silk-brocade`
- Used by: `jimjam.py` (`raja_concordance`, *Wanderer* astronomical schools). Full colour.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative Indian-astral woven silk brocade panel: deep vermilion-crimson (#9a1e22) and saffron-gold (#d89c28) silk ground woven with repeating geometric astrolabe medallions, eight-pointed lotus stars, and delicate golden orbital arcs in metallic gold thread (#e2be58) and alabaster cream (#ece6d4), fine silk weft sheen throughout. Full colour.
```
- Delivered 2026-12-01: `patterns/jimjam/astral-silk-brocade`.

`cyber.plate.bronze` (the bronze pair's machined armour plate, `mod_arms_cyber`'s plate; the stand-in now is the synthesized bronze over
`metal.steel.hammered`; full colour, metal; 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of machined bronze armour plate (#b08d57), the whole image about 25 cm across, a satin finish with fine circular machining marks, thin engraved panel lines in a loose grid about 6 to 8 cm apart, a few small countersunk screw heads about 4 mm across, dark brown oxidation (#4a3318) settled in the panel lines, and edge wear along the panel lines showing brighter polished bronze (#d2ad72). Metal. Full colour: not tinted.
```
- Delivered 2026-12-01: `cyber.plate.bronze`.

`plaster.voth.ochre` (thick lime plaster walls of the common cantons and the Foreign canton, replacing `int_ashlar` and `int_stucco`; the
stand-ins now are `stone.sandstone.ashlar` and `plaster.white_stucco_02`; tintable; 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an interior wall of thick hand-trowelled lime plaster over stone, broad soft trowel sweeps, faint hairline cracks, a few shallow chips showing coarse plaster beneath, a light bloom of grey volcanic ash settled in the hollows; a pale warm grey with no strong hue. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01: `plaster.voth.ochre`.

`ground.glass.trinitite` (the vitrified floors of the seven blast basins, the `ground.glass` family; the stand-in now is `ground.obsidian`;
full colour; 4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no reflections of sky or objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: ground fused into glass by an enormous heat, like trinitite: a continuous glassy crust of dark green-black melt glass (#1e2a22) with deeper bottle-green (#2f4a34) and olive (#4c5a3a) swirls where it flowed, its glossy surface pocked with small round gas bubbles and burst blisters from 2 mm to 2 cm across, fine crazing over the whole surface, and the crust cracked into irregular flat plates 20 to 60 cm across by thin dark fissures, the plate edges a little paler and frostier grey-green (#7e8f7a) where the glass has spalled, a few half-melted pale sand grains and dark slag inclusions. No plants. Full colour: not tinted.
```
- Delivered 2026-12-01: `ground.glass.trinitite`.

`card.rosette.night` (the night rosette: 1-2 m furred rosettes on the crest's ledges, open by day and closed into a ball at
night by the host clock; not built yet, so nothing stands in; full colour (black-violet with red veins); a sheet of nine
cut-outs, six open and three closed):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject: the leaves are so dark a violet they read as black, never bright purple or pink; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: the top two rows, six open alpine rosettes seen straight down from above, each a flat radial rosette of twenty to thirty broad lance-shaped fleshy leaves, the leaves black-violet (#1e1622, #2a1a2e, #3a2240) with a network of dark blood-red veins (#8a1e2a), their edges and undersides thickly furred with silver-white hair (#c8c6cc) that shows as a pale rim round every leaf, a tight silver-haired bud at the centre; the bottom row, three of the same rosettes closed for the night, every leaf folded up and inward into a tight round ball so only the silver-furred leaf backs show, a hint of black-violet between them. Full colour: not tinted. No text, no border, no watermark.
```
- Delivered 2026-12-01: `card.rosette.night (cards.py, a 3 x 3 sheet, anchor none)`.

---

## 87. Delivered 2026-12-01 by Meshy (gpt-image-2, the owner's credits; `tools/textures/gen_meshy.py`'s second run, 67 sets)

Every prompt then owed but the chasm-web card. Sent in Meshy's 600-character form (each set's `meta.json` `prompt_sent`); processed by `tools/textures/batches/meshy-2026-12-01b.json`, `-b-cards.json`, and the three redos' `meshy-2026-12-01c.json`, `-c-cards.json`. In the library, **not wired**: each build takes its sets at its next pack.

| `rock.sulfide.chimney` | The weathered wall of a dead hydrothermal chimney, seen close: porous black sulfide (#1e1a18, #2c2622) in rough vertical layers and small flanges, a rust and ochre skin (#7a3a1c, #a8622a) over most of it, broken where black glittering pyrite shows through, white anhydrite (#d0c8b8) in the pores, a brassy chalcopyrite lining (#9a8240) in one cut channel. Macro, even light. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |
- Delivered 2026-12-01.

| `ground.brine.mud` | Banded metalliferous mud on the drying edge of a hot brine pool, seen from above: thin parallel bands of red-brown iron oxide (#7a3a22), black sulfide (#2a2622), olive-green iron silicate (#4e5236) and a pale anhydrite crust (#cfc6b4), cracked where it has dried, glossy-wet at one edge. Macro, even light. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained. |
- Delivered 2026-12-01.

`metal.gilt.leaf` (gilt roofs, domes, finials and the gilt palace walls; 1 m a tile; warm gold, its own colour kept):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: gold leaf laid over beaten copper sheet on a temple roof, in overlapping square leaves about 8 cm across with faint straight seams where leaf overlaps leaf, a few leaves slightly wrinkled or burnished brighter, here and there a small worn patch where the warm red-brown copper shows through, a faint trace of old lacquer in the seams, no dirt. Rich warm gold, evenly lit, the metal's sheen shown only as slight tone variation between leaves.
```
- Delivered 2026-12-01.

`inlay.opal` (the opal inlay of the temple's bands, friezes and panels; 0.5 m a tile; its colours kept, not tinted):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on wall panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a dense inlay of polished precious opal set in dark grey-black slate, the opal pieces cut as small irregular flat tesserae 1 to 4 cm across fitted closely in a loose geometric lattice of interlocking stars and hexagons, each piece showing opal's play of colour as patches of vivid green, blue, violet and flame orange within a milky white or deep blue-black body, the colours different from piece to piece, thin dark mortar lines between pieces, a few pieces of pale common opal (potch) among them, no gold, no glare.
```
- Delivered 2026-12-01.

`stone.ghat.wet` (the landing stairs into the lake at every lake town, and the quays' lower courses; 2 m a tile; the stand-in
is `stone.cut` darkened):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on stone surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the worn grey-brown volcanic stone blocks of an old lake-shore landing stair, the blocks laid in rough courses with wide weathered joints, their edges rounded by centuries of feet and water; the stone dark and damp, with a band of slick green-black algae and pale lime scale in the joints, a few tiny snail shells and grit, small chips and pits in the surfaces. Muted dark greys, olive green and black, not glossy.
```
- Delivered 2026-12-01.

`ground.sherds` (Pāṭari's kiln yards and the potters' lanes, paved and strewn with broken pots; 4 m a tile; the stand-in is
`ceramic.terracotta` on `ground.ash.soil`):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects standing up, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the trodden yard of an old potters' kiln works, packed reddish-brown earth thickly strewn and half buried with broken pottery sherds of every size, unglazed red and buff terracotta, a few pieces of dark smoked pot and pale cream slip, flat curved fragments and broken rims lying every which way, grey wood ash in patches near where the kilns would be, fine red clay dust. Earthy, warm, matte.
```
- Delivered 2026-12-01.

`ground.tailings.ore` (the spoil and tailings heaps of Kōlḍ-Lōḍ's gold mines and the opal diggings; 4 m a tile; the stand-in
is `ground.fellfield.fines` tinted):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: mine tailings and crushed waste rock dumped from a hard-rock mine, angular grey and blue-grey broken rock from fist-sized lumps down to coarse sand and fine grey powder, streaked with rusty orange and ochre iron staining and a few pale quartz fragments, small patches of fine wet grey silt where water has run, no plants. Neutral greys with rust streaks, matte, dusty.
```
- Delivered 2026-12-01.

`ground.paddy.wet` (S4 layer 3: the Vale's rice paddies and the lake's flooded margins; 4 m a tile; the stand-in is
`ground.brown_mud_02`):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no reflections of sky or objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the soft wet grey-brown mud of a flooded rice paddy after the harvest, a few centimetres of muddy water standing in shallow puddles between low smooth mud ridges, rows of short cut rice stubble poking up in loose lines, scattered straw, faint footprints and the pocked marks of rain, small patches of green algae scum. Muted earthy browns and olive greys, damp but not glossy.
```
- Delivered 2026-12-01.

`stone.dome.mamluk` (carved stone Mamluk dome relief, `refs/01-mamluk-carved-dome-ablaq.png`; tintable, 1.8 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: dressed pale highland limestone and volcanic tuff carved in deep crisp Mamluk Cairo dome relief: an interlocking geometric star-and-polygon strapwork lattice (eight- and twelve-pointed stars) filled with tight chiselled split-palmette and arabesque scrollwork, recessed background pockets ~15 mm deep with fine tooth-chisel marks, weathered mortar hairlines following the ashlar blocks underneath. Keep colours natural warm stone grey-buff (#c8beaa to #9e9482, recesses #6e6658) and even, so the texture can be tinted without looking stained.
```
- Delivered 2026-12-01.

`masonry.ablaq.basalt` (highland *ablaq* banded ashlar, `refs/01` and `refs/03`; full colour, 2.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: monumental Mamluk ablaq ashlar masonry built of highland stone in strict horizontal courses (six courses per tile): alternating courses of finely dressed charcoal-black vesicular basalt (#2c2e34 to #3d4048) and warm cream highland travertine limestone (#d8cdb6 to #c4b79e), separated every third course by a narrow dressed band of deep oxide-crimson ironstone (#7c2b28), tight lime mortar joints (#aba292), subtle chisel tooling and slight frost-spalled arrises. Full colour, do not mute.
```
- Delivered 2026-12-01.

`stone.jali.blade` (pierced Mamluk/Shumari stone window grille, `refs/02`; cut-out on magenta, 1.2 m a tile):
```
Flat cut-out pattern sheet, square, 2048x2048, on a solid flat bright magenta background (#ff00ff) filling every pierced opening cleanly with crisp hard edges and zero anti-aliased pink halo; no magenta, pink or purple anywhere on the stone. Flat, even, shadowless lighting. The left edge must continue into the right edge and the top into the bottom. Material: a pierced carved dark-grey basalt stone window screen (mashrabiya / jali) in angular Mamluk geometric lattice: interlocking octagons, sharp notched-blade chevrons and six-pointed stars with bevelled chiselled stone bars (#46484e to #5c5e66), framing clean geometric apertures (#ff00ff). No text, no border, no watermark.
```
- Delivered 2026-12-01: redone without the frame the first take drew.

`card.apricot.whorl` (optional, for `biomes/shighlands` `--station shumar`'s `whorlapricot`; 3x3 sprig sheet on magenta):
```
Flat sheet of nine separate botanical twig cut-outs arranged in a clean 3x3 grid with generous margin between cells, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple in the subject (blossoms warm ivory-white #f6efe4 with golden-amber stamens #c88a28 and deep rust-red sepals #8e2e24, never pink). Flat, even, shadowless lighting. Subject: nine sprigs of a highland wild apricot tree whose leaves and blossoms grow in tight five-ranked spiral whorls around dark reddish-brown woody twigs: six sprigs with crisp ovate serrated green-bronze leaves (#587038 to #7c8840) and small ivory five-petalled stone-fruit blossoms, three sprigs bearing small ripe golden-ochre apricots (#d88c32) nestled in leaf whorls. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`rock.basalt.frostshatter` (the kit's commonest surface: the angular frost-wedged talus of every defile floor and chute):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a bed of freshly frost-shattered basalt talus, angular blocky fragments from fist to head sized packed edge to edge at every orientation, every face a sharp flat fracture plane with crisp unworn edges and no rounding whatsoever, the rock blue-black to charcoal (#2b2d31) with paler grey-green weathered faces (#6c7068) where a fragment has lain exposed, fine grey rock flour and splinters filling the gaps between blocks, a few faces showing thin pale frost-rime in their shadows. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`ground.rime.crust` (the condensate line round Lake Vapora, where the steam meets the freezing air):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a mineral crust furred over with rime ice, a damp pale grey-buff sinter base (#b9b2a4) showing in patches between a growth of fine white feathery frost crystals that stand up off the surface in soft needle clusters, thicker and more matted in the hollows and thinning to bare wet crust on the high points, a faint warm ochre mineral staining (#8a7450) under the ice where the water has run. Full colour: not tinted.
```
- Delivered 2026-12-01.

`card.krummholz` (the wind-trained scrub of every lee pocket; a sheet of cut-outs, all growth to one side):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background. Flat, even, shadowless lighting. Subject: six separate clumps of wind-flagged alpine krummholz scrub, each a low gnarled woody mat whose every branch and needle-spray is swept hard to the RIGHT as if under a permanent gale, the windward side bare and abraded to grey stripped wood, the leeward side carrying short dense dark blue-green needle foliage in flattened streaming tufts, trunks thick and contorted close to the ground, no upright leader on any of them. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.slotgrass` (the venturi grass of the pinches: stiff triangular blades that hum in the gale):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background. Flat, even, shadowless lighting. Subject: eight separate tussocks of stiff alpine bunchgrass, each a tight basal clump throwing up straight rigid blades that are visibly thick and triangular in cross-section rather than flat, held upright and only slightly bent, the blades a dull grey-green (#7f8a6a) drying to straw (#b9a877) at the tips, a few dead blades from last season pale and bleached at the clump's outside. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

#### `metal.brass.burnished`
- Used by: `cyber_liches`, `ring_sea_mariners`, `bandits`, `fellgangs`, `hazmat_and_trades` (`fabric='metal.brass'`). Full colour.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Burnished hammered naval and clockwork brass plate: warm golden-yellow brass (#c8a048) with fine spun-metal brushing, subtle hand-hammered micro-facets, and light tarnished olive-brown (#6e5828) patina settled in tiny pores and micro-scratches, no green verdigris blobs. Full colour.
```
- Delivered 2026-12-01.

#### `metal.chrome.porcelain`
- Used by: `eternian`, `cyber_liches`, `iziz` (`fabric='metal.chrome'`). Near-colourless, tintable.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Smooth pale chrome-porcelain cybernetic armor shell: ultra-fine brushed satin pale silver-white alloy (#d4d8dc) divided by crisp razor-thin rectilinear panel seams and microscopic recessed fasteners, subtle directional machine-milled sheen, zero rust or dirt. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

#### `armor.plate.fluted`
- Used by: `armor.py` (`cuirass_plate(style='gothic'|'cyber_plate')`, `sculpted_greaves`, `eternian`, `iron_republic_full`, `vothic`). Near-colourless, tintable.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Fluted Gothic plate armor surface seen straight on: crisp parallel vertical raised ridges and shallow concave channels spaced two centimetres apart in satin-polished neutral grey steel (#94989e), subtle dark crease lining inside each flute valley and micro-scratches along the ridge crests, repeating cleanly both horizontally and vertically. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

#### `patterns/painted-men/chilkat-totem-weave`
- Used by: `painted_men.py` (`pc_raven_reiver`, `totem_warden`, clan cloaks & tunics). Full colour.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative Pacific Northwest Chilkat twined wool-and-cedar-bark blanket weave: bold symmetrical ovoids, U-forms, and stylized raven-eye totem motifs outlined in charcoal black (#1a1818) and filled with mountain-goat wool ivory (#e6dfd0), mineral ochre-yellow (#c89a2e), and copper-turquoise (#2a7c7a), dense twined yarn texture visible across every band. Full colour.
```
- Delivered 2026-12-01.

#### `patterns/islanders/kautoa-hinggi-ikat`
- Used by: `islanders.py` (`king_of_kautoa`, `Kautoa`, `Rumah`, `Hetanini` royal wraps & mantles). Full colour.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative Sumba hinggi warp-ikat woven cotton cloth: horizontal ceremonial bands in deep sea-indigo (#1e324a) and rust-madder red (#8a2c22) alternating with narrow ochre (#c69232) and bone-cream (#e4dac4) geometric diamond-and-hook borders, characteristic softly feathered ikat-dyed warp threads throughout. Full colour.
```
- Delivered 2026-12-01.

#### `patterns/free-clans/ardent-tartan-plaid`
- Used by: `free_clans.py` (`bronze_gunner`, `nine_clan_jarl`, `ardent_axeman` Highland plaids & trews). Full colour.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Flat, front-on decorative heavy fulled Highland wool tartan twill: bold intersecting sett of deep madder-crimson (#882420), highland bog-moss green (#2c4430), dark peat charcoal (#202224), and thin overcheck stripes of gorse-ochre (#cfa034), crisp diagonal 2/2 wool twill weave texture throughout. Full colour.
```
- Delivered 2026-12-01.

#### `cloth.linen.stained_apron`
- Used by: `hazmat_and_trades.py` (universal `44`-trade civic aprons: blacksmith, butcher, baker, innkeeper, stevedore). Near-colourless, tintable.

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Heavy unbleached coarse workshop canvas and linen apron cloth seen close up: sturdy plain-weave slubbed threads in neutral warm pale grey (#b4b0a6) with subtle soft weathered mottling, faint worn crease lines, and light workshop dusting, no bright colours or harsh stains. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`mineral.quartz.milky.stepped` (gleaming dressed snow-white milky-quartz spire masonry for `kits/hush-kin`; full colour, 1.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on stone surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: finely dressed courses of pure snow-white milky vein-quartz and semi-translucent rock-crystal ashlar blocks (#f5f4ef to #e4e8ec) laid with razor-thin silver-grey mortar hairlines (#b8c0c8); each block shows subtle natural crystalline cleavage facets, faint internal cool ice-grey quartz phantoms (#ccd6de), and crisp bevelled arrises that catch light cleanly without dirt or moss. Full colour: not tinted.
```
- Delivered 2026-12-01.

`patterns/hush-kin/open-palm-granite` (*Handspeak* raised open-palm & `440 Hz` harmonic sanctuary frieze for `kits/hush-kin`; full colour pattern sheet, `"pattern": true`, 1.8 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on decorative stone panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a serene architectural frieze of pale silver-grey pegmatite granite (#c6cacf) bordered by dark blue-grey slate bands (#485460), carved and inlaid with repeating snow-white milky-quartz (#f6f5f0) raised open-palm hand emblems set inside concentric bronze (#a88244) and polished emerald-nephrite (#2c8a5e) harmonic rings linked by smooth sinusoidal acoustic wave-bands. Full colour: not tinted.
```
- Delivered 2026-12-01.

`organic.sponge.chimney` (the walls of the Great Chimney-Sponge bioherms, the 2-6 m fluted chimneys and buttressed domes of
the braid and the bar; the stand-in now is `organic.sponge`; tintable, the build tints it ochre, verdigris or plum per
bioherm; about 1 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the outer wall of a giant colonial sponge, a firm fibrous felt of spongin and fine glassy silica spicules: a dense close-set field of small round inhalant pores 2 to 5 mm across, each a clean dark pit with a slightly raised rim, scattered between them a few larger exhalant openings 1 to 2 cm across; the felt between the pores ridged in soft shallow vertical flutes and fine branching grooves, its surface faintly fuzzy with hair-thin spicule tips that catch a little light, a few patches of fine grey silt lodged in the grooves. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`card.seapen.feather` (the sea-pen meadows of the mudflats: feather sea-pens, the outer bar's wire-whip pens and the snapping
plume-hydroids, on `BIO.leafMat` cards that lie flat in a bore; the stand-ins now are `card.flora.coral`, `card.fan.rainbow`
and `card.seaweed`; tintable, the build tints them crimson, saffron and violet per stand; 3 x 3 sheet, each cell one plant
0.6 to 3.5 m tall):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate soft-coral sea creatures arranged in a 3 x 3 grid, each whole and upright in its own cell with a clear margin all round, its base at the bottom of the cell. Top row: three feather sea-pens, each a stiff central stalk rising from a short bare fleshy foot, the upper two-thirds carrying two rows of crowded leaf-like side branches like a quill feather, every side branch fringed with tiny polyps. Middle row: three wire-whip sea-pens, each a single very long slender whip a finger thick, gently curved, with small polyps set in a loose spiral along its length. Bottom row: three plume hydroid colonies, each a short stem branching into flat fern-like fans of fine feathery side twigs. All of them pale and near-colourless, ivory to light grey-beige with darker grey-brown stalks, so the form reads by light and shade. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01: redone in ivory (the first take came out pink).

`card.byssus.penshell` (the giant fan-mussel beds of the outer bar, upright triangular shells buried two-thirds in the cobble
lag with the golden byssus beard at the base; the stand-in now is `shell.ribbed` on a wedge mesh with `fibre.rope.twist`
threads; tintable, the build tints them amber-gold; 3 x 3 sheet, each shell 0.6 to 1.35 m tall):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate giant fan-mussel (pen shell) shells arranged in a 3 x 3 grid, each whole and upright in its own cell with a clear margin all round, seen side-on: a long narrow triangular shell standing on its point, the broad rounded-off end at the top, its thin horn-like valves marked with fine radiating ribs, rows of small scale-like fluted spines along the ribs near the top edge, faint growth lines across, the upper edge slightly translucent; from the narrow buried point at the bottom of each shell a tuft of fine silky byssus threads spreads downward and outward like a combed beard of glossy hair. Shells and threads in one family of pale warm horn and straw tones, the threads a little lighter and silkier than the shell. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`organic.sponge.shoal` (the crustose sponge-coral pavements of the intertidal flats and boulder bars, sealed shut at low tide,
on the bar and drowned stations; the stand-in now is `organic.sponge`; full colour, as the `ground.sponge` layer draws it; about
2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an intertidal pavement grown over completely by low encrusting sponges and coral, flat lumpy cushions 10 to 40 cm across fitted against each other like crazy paving, mottled ochre-gold (#c8962e, #a8781e) and turquoise (#3aa8a0, #5cbcb0) with a few smaller patches of dull violet-grey (#6e6478); each cushion dotted with small closed oscula, round puckered pores 5 to 15 mm across pinched shut, narrow cracks of pale carbonate sand and broken shell (#d8ccb0) between the cushions, the whole surface damp and matte. Full colour: not tinted.
```
- Delivered 2026-12-01.

`bark.snag.oyster` (the lower trunks of the drowned ghost-forest snags, `snaggrove`, on the drowned station, sleeved up to the
high-tide mark in cemented oysters and sponges; the stand-ins now are `wood.gnarled` and `organic.barnacle`; full colour; about
2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the trunk of a long-dead drowned hardwood tree, bark gone, the bare wood bleached silver-grey (#a8a8a0, #8c8c86) and hardened by minerals, with deep lengthwise grain cracks; over most of it a crust of oysters cemented to the wood and to each other, flat rough white and pale grey shells (#e4e0d4, #c8c4b8) 3 to 8 cm long with frilled overlapping edges, some open and empty showing a pearly inside, among them small cone barnacles and soft patches of rust-orange encrusting sponge (#b85a28, #9a4a22); a few gaps where bare silver wood shows through. Full colour: not tinted.
```
- Delivered 2026-12-01.

`organic.sponge.basalt` (the lithistid chimney- and cushion-sponges crusting the wet basalt of the shore's spray bench, below
the +65 m trimline; the stand-ins now are `organic.cap.porous` and `organic.sponge`; tintable, the build tints them slate-blue,
ochre-rust and iron-orange per colony; about 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a rock-hard stony sponge crust grown over wet black basalt, thick lumpy knobbed lobes with a rough gritty surface like coarse sandpaper, built of fused glassy spicules; scattered over it raised volcano-like oscular rims 2 to 6 cm across, each a stubby collar around a dark open hole, and between them a fine pitting of small inhalant pores; narrow gaps between the lobes show the bare dark basalt beneath, wet and smooth. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`card.sponge.canopycup` (the celadon and amber canopy cup-sponges perched on the lower boughs of the fog-belt rainforest, and the
lacy fog-skeins hanging beside them, on the shore and crater stations; the stand-in now is `organic.chalicecap`; tintable, the
build tints them celadon or honey-amber per colony; 3 x 3 sheet, each 0.2 to 0.75 m):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate soft tree-dwelling sponges arranged in a 3 x 3 grid, each whole in its own cell with a clear margin all round. Top two rows: six goblet sponges seen side-on, each a fluted thin-walled chalice cup on a short stalk, the cup wall a fine soft spongy network that is slightly translucent and lighter at the wavy rim, shallow vertical flutes down the outside, some cups single and some in clusters of two or three. Bottom row: three hanging fog-skeins, each a long loose net of soft spongy strands hanging straight down, a lacy open mesh with irregular windows, narrowing to ragged tips. All of them pale and near-colourless, soft ivory to light grey-green, so the form reads by light and shade. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.fern.porcelain` (the porcelain-margin skarn ferns carpeting the shaded seep walls of the gorge and skarn stations; the
stand-in now is `card.fern`; tintable, as the build tints every fern card; 3 x 3 sheet, each frond 0.45 to 1.3 m):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate fern fronds arranged in a 3 x 3 grid, each whole in its own cell with a clear margin all round, seen flat from above: arching once-pinnate fronds on a dark stalk, the pinnae long, narrow and finely toothed, set in pairs along the midrib and shortening toward the tip; every pinna edged all round with a crisp even band about a tenth of its width that is pale, milky and glassy like thin porcelain, slightly translucent and sharply set off against the darker leaf blade inside it. Leaf blades in deep muted green-grey, the margins near white, so the band reads by its lightness. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`bark.cedar.rustscale` (the bark of the burnished skarn-cedars, `rustcedar`, on the gorge and skarn stations' seep walls; the
stand-in now is `bark.armored`; full colour; about 2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the trunk bark of an old cedar running vertically, long fibrous strips peeling away in loose shreds between plates, and over the strips a crust of hard mineral scales 2 to 8 cm across like overlapping armour, some burnished copper-rust and bronze (#9a5428, #b8703a, #7a4a2a) with a dull metallic lustre, others dark gunmetal and magnetite grey (#3a3c40, #50545a), their edges curling and flaking, the fibrous bark showing between them in dark red-brown (#5a3424); a few scales freshly shed leaving paler patches. Full colour: not tinted.
```
- Delivered 2026-12-01.

`ground.travertine.jadeiron` (the stepped calc-iron rimstone pools and their moss-armoured dams down the gorge's seep alcoves;
the stand-ins now are `ground.travertine.acid` and `ground.rust.terrace`; full colour; about 2.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: wet micro-terraced spring sinter from a cold iron-rich seep, small crescent rimstone dams and shallow pools 5 to 30 cm across stepping down across the surface, the deposit banded in terracotta red (#a24a2a), raw ochre (#c08a32) and pale celadon green (#9ab89a), the rims of the dams furred with short velvety moss cushions (#5a7a3a, #7a8a44) cemented into the stone, a thin film of clear water in the pools showing the banded floor, soft orange iron floc in the low corners. Full colour: not tinted.
```
- Delivered 2026-12-01.

`card.rosette.hearthring` (the thermogenic hearth-ring rosettes sitting in their melted snow-wells on the tarn station's
snowfields; the stand-in now is `card.crop.rosette`; full colour; 3 x 3 sheet, each 0.35 to 0.85 m across):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate alpine rosette plants arranged in a 3 x 3 grid, each whole in its own cell with a clear margin all round, seen from straight above: a low ring of broad fleshy cabbage-like bracts, the outer bracts deep wine-brown and bronze (#5e2a20, #7a3e24, a brownish red, never purple or pink) and the inner bracts jade green (#4a7a52, #6a9a6a), cupped and overlapping, framing at the centre a thick warm cream-amber cone-shaped flower spike (#e0c48a, #c89a4a) with a finely knobbled surface. Full colour: not tinted. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.silk.bridgecurtain` (the 15-40 m tall golden dragline bridge-curtains strung across the spillway and the narrows,
`bridgecurtain`, drawn on wind-pinned catenary sheets; the stand-in now is `cloth.silk`; tintable, the build tints it gold;
a cut-out sheet that tiles, about 1.4 m a tile):
```
Flat cut-out pattern sheet, square, 2048x2048, on a solid flat bright magenta background (#ff00ff) showing cleanly through every opening with crisp hard edges and no pink halo; no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. The left edge must continue into the right edge and the top into the bottom. Subject: an open net woven by spiders from thick braided silk cables: main cables 1 to 2 cm thick hanging vertically and slightly irregular, linked by thinner cross-threads in a loose uneven mesh with openings 3 to 10 cm across, here and there a denser patch where the threads are laid close into a near-solid sheet; every cable a visibly braided rope of many fine strands with a soft satin lustre, strung with tiny clear water droplets of lake mist like beads. The silk pale ivory and opaque, so the cut-out keys cleanly. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`organic.silk.broodpavilion` (the wall felt of the 2-6 m brood-pavilion domes slung between the canopy trees of the pavilion
station, and the fen's air-bells, `broodpavilion`; the stand-in now is `cloth.felt`; tintable, the build tints it ivory-gold;
about 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a thick dense nonwoven felt of spider silk, not woven: countless fine silk fibres laid down in overlapping swirls and loops and matted together into a tough weatherproof sheet, the surface showing faint layered whorls where each layer was spun over the last, a few thicker reinforcing strands running across in loose arcs, small tufts and fuzz standing up off the felt, a soft silky sheen on the fibres, a few flecks of bark dust and seed husk caught in the outer layer. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`bark.willow.spindle` (the trunk and limb bark of the spindle-willows that carry the brood-pavilions, `spindlewillow`, on the
narrows and pavilion stations, wrapped where the spiders anchor their guy-lines; the stand-in now is `bark.bark_willow_02`;
tintable, the build tints it silver-celadon; about 2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the smooth thin bark of a young willow running vertically, fine and satiny with shallow lengthwise striations, small dark diamond-shaped lenticels and faint horizontal scars, no resin; crossing it horizontally, two narrow collars of wrapped spider silk where guy-lines are anchored, each a band 4 to 8 cm wide of many fine pale threads wound tightly round and round, a few loose threads trailing off at an angle from the band. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`ground.travertine.degum` (the warm alkaline carbonate pools where silk is degummed, on the fen and haugel stations' spring
terraces; the stand-in now is `ground.travertine.white`; full colour; about 2.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: creamy white warm-spring carbonate sinter (#ece4d0, #ddd2b8), smooth and finely layered, built into low rounded rims around shallow pools 10 to 50 cm across; along the wet edges of every rim and on the floors of the pools a thin slick film of golden-yellow diatom growth (#c8a030, #d8b44a, darker #9a7a28 in the thickest patches), feathering out into faint streaks where the water overflows, the dry tops of the rims staying pale and chalky. Full colour: not tinted.
```
- Delivered 2026-12-01.

`ground.gravel.vitrophyre` (the chilled-glass dike talus and scree: the `ground.vitrophyre` KGROUND layer on all four
stations, under the radial basalt dikes and on the frost-rim's black hogbacks; the stand-in now is `ground.obsidian`; full
colour (the family keeps 0.85); 2.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects standing up, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: loose talus of broken volcanic glass and basalt from the chilled margin of a dyke, packed edge to edge: angular shards and flat flakes of jet-black obsidian-like glass from fingernail to palm size, every piece bounded by sharp curved conchoidal fracture faces and thin translucent edges, mixed with duller blue-black fine-grained basalt chips (#2c3038, #343840) and a few rusty brick-red baked fragments (#7a3a2a) from the contact zone; fine dark grit and glass splinters filling the gaps, a faint grey dust in the hollows, no plants. The glass a deep black (#121316, #1c1e22) with a faint grey sheen on the fracture faces, not glossy white highlights. Full colour: not tinted.
```
- Delivered 2026-12-01.

`card.lithophyte.dikeclaw` (the hex-joint cliff lithophyte's rosettes, `ar_dikeclaw_rosette`, tapestrying the basalt colonnade
faces on station 3 and the upper nexus; its carmine nectar spike stays on `card.bromeliad`; the stand-in now is
`card.crop.rosette`; tintable (the card keeps 0, the species tints it silver); a sheet of nine cut-outs):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine spiky cliff-dwelling rosette plants seen from a low three-quarter angle, each a stiff open rosette 40 cm to 1 m across of thick channelled sword-shaped leaves with small hooked teeth along their margins, the leaves arching outward and up from a tight base, coated in a dense chalky silvery-white bloom like a pruinose agave, a few outer leaves dried and brown at the tips, a short knot of grey wiry anchor roots at each base; vary the rosettes from young and tight to old and wide-splayed. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`ground.sand.magnetite` KGROUND layer on every station, its ripples turned along the field lines by the shader, so the tile's
crests must run straight; the stand-in now is `ground.sand.black`; full colour (the family keeps 0.95); 2.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects standing up, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a sheet of heavy black iron sand winnowed into small, regular wind ripples, the ripple crests straight and parallel, running from the left edge to the right edge, about 5 cm apart and evenly spaced, each crest sharp and slightly darker; the sand fine, dense magnetite grains, blue-black to iron-black (#141518, #1e2024, #2a2c30) with a dull metallic sub-lustre, thin lines of paler quartz grains and tiny dark-red garnet grains (#b8aa98, #6e2a24) collected in the troughs between the crests, a few small bristly clumps where the black grains stand up in spiky tufts. Full colour: not tinted.
```
- Delivered 2026-12-01.

`card.shrub.compassleaf` (the `compassbush` understory shrub, whose stiff leaf blades all stand vertical and parallel to the
local field, combed along curved flux lines across every station; the stand-in now is `card.sage`; tintable (the card keeps 0,
the species tints it silver-olive); a sheet of nine cut-outs):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine sprigs of a Mediterranean sclerophyll shrub seen from the side, each a short woody grey twig carrying stiff, leathery, narrow lance-shaped leaves 4 to 9 cm long that all stand upright and all lie in one flat plane, edge-on to each other, like the teeth of a comb or the vanes of a fan, every leaf on the sprig turned to the same direction; the leaves felted with a fine silvery down, matte, with a single pale midrib, a few small dry leaves at the base of each twig. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`organic.lichen.isogauss` (the isogauss stripe-lichen `fluxlichen`, 3.5 cm proud concentric crustose rings on the magnetite
crags of the tors and the gorge, and the station 2 ground's lichen crust; the stand-in now is `rock.lichen.circles`; full colour:
the two colours are the plant, so raise the `organic.isogauss` family's keep from 0.35 when it is wired; 1.4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: dark iron-black rock (#1e1f22) almost covered by crustose lichen colonies, each colony a set of tight concentric rings like a contour map or a cut agate, the rings alternating between gunmetal grey-black (#3a3d42, #4e5258) and rust-gold to ochre (#b07a2e, #c8963a), each ring 2 to 6 mm wide, the colonies 5 to 30 cm across, some round and some stretched into long ovals, neighbouring colonies meeting and their rings bending to run side by side in parallel stripes; the lichen surface finely cracked into tiny areoles, slightly raised, matte. Full colour: not tinted.
```
- Delivered 2026-12-01.

`rock.granite.shell` (the curved onion-skin exfoliation shell of the whole dome, every station's bald-rock aprons, step risers
and A-tent spall slabs: the `ground.granite` KGROUND layer and the `rock.shell` family; the stand-in now is `rock.granite.tor`;
full colour (the ground layer keeps 0.72); 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the smooth weathered surface of a great bare granite dome, a pale rose-and-silver quartz-monzonite porphyry: a fine-grained pale rose-grey groundmass (#c8aca2, #d4bcb2) scattered with coarse rectangular pink potassium-feldspar crystals 1 to 4 cm long (#c08a7c, #b07466), small glassy grey quartz grains and fine black biotite flecks (#2e2a2a); two or three thin straight white aplite veins 1 to 3 cm wide (#e6e0d8) crossing the frame; the surface worn smooth and slightly polished by weather, with a few shallow pits, a faint hairline sheet-joint crack and a light grey weathering film in places. Full colour: not tinted.
```
- Delivered 2026-12-01.

`organic.scour.cyanomat` (the dark cyanobacteria "ink stripes" lining the radial rainwater sheetwash flutes on the bare
granite of stations 1 and 2, drawn by `KSCOUR`'s flute mask: the `ground.scour` KGROUND layer; the stand-in now is
`rock.wet.dark`; full colour (the layer keeps 0.84); 2.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: pale rose-grey granite (#c8aca2) streaked with the dark crust of cyanobacteria that grow where rainwater runs down bare rock: long parallel streaks and shallow runnels running from the top edge to the bottom edge, 3 to 20 cm wide, covering most of the frame, a dense velvety slate-black to olive-black crust (#1e2024, #2c2e30, #3a3a30) that is darkest along each runnel's centre and feathers out into speckles at its edges, finely blistered and cracked where it has dried, a few curled flakes lifting, narrow strips of clean pale granite showing between the streaks. Full colour: not tinted.
```
- Delivered 2026-12-01.

`organic.moss.gnamma` (the resurrection spike-moss carpet in and round the gnamma solution pans on stations 1 and 3; the pans'
rings come from `gnammaAt`'s mask and the 3D mat's hydroperiod tint, so the tile mixes the dry and wet states in patches: the
`ground.moss` KGROUND layer; the stand-in now is `ground.moss.crimson`; full colour (the layer keeps 0.86); 1.8 m a tile):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no reflections, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a low dense carpet of resurrection spike-moss (Selaginella) on granite, thousands of tiny scale-leaved branching sprays a few centimetres long, some patches dried and curled tight into copper-russet and crimson-brown balls (#9c422c, #ac5034, #883826), others open, flat and rehydrated in fresh emerald green (#2e7e46, #388c50), the two grading into each other through olive and bronze; coarse pink-white feldspar and quartz grit 2 to 8 mm (#d6c2b4) showing in the gaps, a few bare patches of pale granite. Full colour: not tinted.
```
- Delivered 2026-12-01.

`card.rosette.crownsilver` (the leaves of the Silver Crown-Chalice `crownrosette`, the 0.75-1.85 m parabolic summit rosettes
under the cap-cloud on station 3, built leaf by leaf by `growRosette`; the stand-in now is `card.fogcomber`; tintable (the card
keeps 0, the species tints it silver); a sheet of nine cut-out leaves):
```
Square, 2048x2048. Orthographic view looking straight down on nine separate single leaves in a 3 x 3 grid, each whole and centred in its cell with a clear margin of background all round it, on a solid flat bright magenta (#ff00ff) background that fills everything outside the leaves; no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine long narrow sword-shaped leaves of a silversword-like alpine rosette, each 30 to 60 cm long, thick and slightly channelled, tapering to a sharp point, every leaf covered in a dense coat of fine flattened silky hairs that make it look silvery and almost metallic, a few small clear dew droplets caught in the hairs near the tip; vary the leaves a little in length and curve. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.fin.comb` (the comb frill's long level fins, held in whorls like a stack of combs, band B, the cloud core; a new fin
material lit through by back-light; the stand-in now is the cloud frill's own fin card; tintable; a sheet of nine cut-outs):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject, and no magenta showing through the fins: paint them opaque; no grey or white background; no shadow on the background. Flat, even, shadowless lighting, as if on a light table, so the fins read as translucent. Subject: nine long narrow fin-shaped leaves, each six to eight times as long as it is wide, lying straight from the top of its cell to the bottom, thick and swollen as if filled with water, glassy and translucent-looking with fine parallel ribs running their length and a slightly darker central rib, both edges fringed with a dense row of fine white hairs a few millimetres long, each hair holding a tiny clear droplet; vary the fins slightly in width and taper. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.hood.pleat` (the mantle palm's hooded fans, 12-22 m palms on band A, and the hoodlet's single hood in the gullies: each
tip a hood of overlapping furred pleats that sheds the drip outward; the stand-in now is the cloud bell palm's own fan card;
tintable; a sheet of nine cut-outs):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine hooded fans of a cloud-forest palm seen from the side, each a fan of broad, deeply pleated, overlapping leaves rising from a short stalk and curling over at the top into a closed hood like a half-shut umbrella or a monk's cowl, the pleats sharp-folded and covered in fine soft fur, a row of clear drip beads hanging from the lower edge of the pleats, the hood's open underside a little darker; vary them from tightly closed hoods to half-open ones. Soft sage and grey-green. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`card.fogthread` (fog thread, band B's signature: grey-green filaments 1-4 m hung from every frill and bough, combing the cloud;
the stand-in now is `card.beard`; tintable; a sheet of nine cut-outs):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate hanks of very long, very fine hanging filaments, like old man's beard lichen but finer and longer, each hank gathered at a short knot at the top of its cell and falling straight down nearly to the bottom of the cell, the threads loosely tangled and twisted together in places and spreading apart at the ends, beaded all along with tiny clear fog droplets like dew on a spider's thread; vary the hanks from thin wisps to thick bunches. Grey-green. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```
- Delivered 2026-12-01.

`organic.cushion.fur` (the crown barrel's fused cushion: 0.6-1.6 m domes of short furred fin-tips in colonies on the crest,
band C; the stand-in now is the barrel frill's own fins; full colour (dark with silver hair, which a tint would flatten); 0.5 m
a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: the close-packed surface of a hard alpine cushion plant made of thousands of short, thick, blunt fin-tips 1 to 2 cm across, each a stubby rounded lobe with a faint central rib, packed edge to edge and overlapping like scales or fish fins, no gaps between them; the fin-tips a deep violet-black (#2e2236, #3a2a40, #4a2450), slightly paler wine-violet on their upper faces (#5a2a5a), each tip edged with a fringe of fine stiff silver-white hairs (#c8c8d0) that catch together into a frosty sheen, darker in the narrow creases. Full colour: not tinted.
```
- Delivered 2026-12-01.

`rock.island.wet` (the central island's wet west faces and its ravine walls, where the island's own rock is still to be chosen;
the `rift` KSTRATA recipe colours the bands; the stand-in now is `rock.rock035`; tintable; 4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic view of a flat, front-on cliff face filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a permanently wet mountain cliff of two rocks in horizontal layers: dark, fine-grained basalt broken into rough blocky columns and angular joints, and between its beds thinner bands of fine bedded sandstone with thin parallel laminations; thin films of running water darkening long vertical streaks down the face, a faint pale mineral crust where the water has dried at the streaks' edges, and small cushions of moss and tiny ferns packed into every horizontal joint and ledge. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`stone.ashlar.tuff` (bare coursed tuff walls of the Granary, the Arsenal and the Port, replacing `int_ashlar` there; the stand-in now is
`stone.sandstone.ashlar`; tintable; 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a wall of coursed ashlar in porous volcanic tuff, rectangular blocks about 60 by 30 cm in level courses with staggered joints, thin pale lime mortar joints, fine diagonal chisel tooling on each face, small dark pores and pumice inclusions, soot darkening a few blocks; mid grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`stone.flag.basalt` (basalt flagstone floors of the common cantons' work rooms and halls, replacing `int_flag` and `int_paving`; the
stand-ins now are `paving.flagstone` and `paving.pavement_01`; tintable; 2.5 to 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an indoor floor of large irregular basalt flagstones, each 50 to 90 cm across, fitted closely with narrow joints packed with grey ash dust, the stones worn smooth and slightly polished by feet, a few fine cracks and small vesicle pits; dark to mid grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`wood.plank.smoked` (smoke-darkened plank floors in the rooms where people live and write, and the Foreign canton's rooms, replacing
`int_wood`; the stand-in now is `wood.old_wooden_floor_02`; tintable; 2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a floor of wide old hardwood planks, each about 25 cm wide, running vertically in the frame with staggered butt joints, darkened by years of lamp smoke, the grain worn into soft ridges along a walking path, square iron nail heads, a few dark knots; a mid grey-brown. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`stucco.voth.fret` (the Temple's carved stucco walls, a stepped-fret relief, replacing `int_stucco` there; the stand-in now is
`plaster.white_stucco_02`; tintable; 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a temple wall of fine smooth stucco carved in a shallow all-over relief of interlocking stepped-fret spirals (Mesoamerican greca), the relief about 1 cm deep, the motif repeating four times across and four times down, crisp carved edges a little softened by age, smoke grime gathered in the recesses; a pale bone grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`stone.fortress.block` (the Fortress's massive basalt block walls and floors, replacing `int_blocks` and `int_basalt`; the stand-ins now
are `rock.large_sandstone_blocks` and `stone.basalt.polished`; tintable; 4 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a fortress wall of massive rough-dressed black basalt blocks about 1.2 by 0.6 m, laid in heavy courses with deep dark joints, pitted faces with coarse punch-tool marks, an occasional iron cramp set into a joint with a rust stain below it; dark grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`stone.ancestor.niches` (the Ancestry canton's old fitted-stone walls with a grid of urn niches, replacing `int_oldwall`; the stand-in now
is `rock.old_stone_wall`; tintable; 3 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an old wall of fitted grey stone with a regular grid of small shallow arched niches cut into it, four across and four down, each niche about the size of a hand and holding a smooth rounded stone urn shape, worn ash-dust in the niche floors, wax drips below a few of them; mid grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`patterns/voth/tile-ash-terracotta` (terracotta hex tile with black ash-glazed insets: the Temple's floors and the Foreign canton's halls,
replacing `int_tuff` and `int_mosaic`; the stand-ins now are `stone.tuff.polished` and `paving.marble_mosaic_tiles`; full colour; 2 m a
tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a floor of unglazed terracotta tiles, elongated hexagons about 30 cm long in warm red-ochre, set with small square insets of black ash-glazed tile where four hexagons meet, thin dark grout lines, the terracotta worn paler along a walking line and slightly mottled from the kiln. Full colour: not tinted.
```
- Delivered 2026-12-01.

`cyber.plate.loader` (the loader pair's heavy painted steel plate, `mod_arms_loader`'s plate; the stand-in now is the synthesized gunmetal
over `metal.paktong.brushed`; tintable, painted metal; 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of heavy industrial steel plate painted mid grey, the whole image about 25 cm across, the paint chipped and scuffed to bare darker steel along the plate edges, faint stencil-like panel seams about 8 cm apart, rows of small round bolt heads about 6 mm across along the seams, grease smudges and fine dust. Painted metal. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`cyber.stripe.hazard` (the loader pair's caution bands, `mod_arms_loader`'s trim; the stand-in now is synthesized yellow-and-black stripes
over `armor.republic.cuirass_steel`; full colour; 0.25 m a tile, repeating along the band):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of a painted steel hazard band, the whole image about 25 cm across, even diagonal stripes about 3 cm wide at exactly 45 degrees alternating worn safety yellow (#d9a521) and near-black (#25272a), the stripes running continuously off every edge so the pattern repeats, the paint chipped and finely scratched, small chips showing bare grey steel (#9ea3a8). Full colour: not tinted.
```
- Delivered 2026-12-01: redone with an exact stripe count; cropped to its period.

`cyber.ceramic.surgical` (the surgical pair's white medical ceramic shell, `mod_arms_surgical`'s plate; the stand-in now is synthesized
porcelain-white over `armor.republic.cuirass_steel`; full colour, not metal, low roughness; 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of smooth white medical ceramic composite (#e6e4de), the whole image about 25 cm across, a very fine even matte surface, hairline seams forming long rounded-cornered panels about 10 cm long, a few tiny inset sensor dots about 2 mm across in pale teal (#3fc6c0), barely visible fingerprint smudges. Not metal; smooth. Full colour: not tinted.
```
- Delivered 2026-12-01.

`cyber.joint.rubber` (the flexible joint sleeves, a joint slot: the surgical's ribbed bellows and the bronze pair's joints; the stand-in
now is synthesized carbon weave and bellows over `armor.ancient.hex_weave`; tintable; 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of a dark graphite flexible joint sleeve, the whole image about 25 cm across, fine ribbed rubber bellows in straight parallel rings about 8 mm apart running horizontally across the whole frame, a slight soft sheen on the ridges, fine dust caught in the grooves. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

`cyber.cable.bundle` (the surgical pair's cable bundle from the rib mount into the shoulder, drawn with `mod_arms_surgical`'s joint;
the stand-in now is that synthesized joint over `armor.ancient.hex_weave`; full colour; 0.25 m a tile, repeating along the cable):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of close-packed braided cable sheathing, the whole image about 25 cm across, woven black (#1c1d20) and dark grey (#3a3d42) nylon braid in a fine diagonal herringbone weave about 3 mm per strand, the weave continuous across the frame, a few single strands of teal tracer thread (#3fc6c0) running through it. Full colour: not tinted.
```
- Delivered 2026-12-01.

`cyber.hydraulic` (the loader pair's hydraulic rams along each segment: cylinder drawn with `mod_arms_loader`'s joint, rod with its trim;
the stand-in now is synthesized dark iron with chrome ring bands; tintable, metal; 0.25 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: fine close-up of a hydraulic ram's surfaces, the whole image about 25 cm across, in two horizontal bands each running off the left and right edges: a polished chrome piston rod surface with a thin oil film and a few fine lengthwise scratches, and a dark steel cylinder with fine machining rings running across it every 2 to 3 mm; the chrome much smoother than the cylinder. Metal, neutral greys only. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```
- Delivered 2026-12-01.

## 88. Delivered 2026-12-05 by Meshy (gpt-image-2, the owner's credits; `tools/textures/gen_meshy.py`'s third run, 8 sets)

Every prompt then owed: PROMPTS-NEEDED sections 88-92 and section 78's chasm-web card. Sent in Meshy's 600-character form (each set's `meta.json` `prompt_sent`; four hand short forms added to `tools/textures/meshy-short.json`); processed by `tools/textures/batches/meshy-2026-12-05.json` and `meshy-cards-2026-12-05.json`. In the library; only the wool bale is wired, each other build takes its set at its next pack.

| `card.web.chasmcable` | Flat cut-out pattern sheet, square, 2048x2048, on a solid flat bright magenta background (#ff00ff) showing through every open gap of the web with crisp hard edges and no anti-aliased pink halo; no magenta, pink or purple anywhere in the silk; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. The left edge must continue into the right edge and the top into the bottom. Material: a section of a giant colonial spider's bridge-web seen straight on, filling the whole frame as an open net: four thick rope-like primary cables running straight from left to right across the frame, each twisted from many glossy strands and a finger thick, tied to one another every hand-span by shorter cross-cables at slight angles, and between them a dense mesh of finer capture threads in an irregular hexagonal and radial lattice, some threads doubled or sagging, small beads of condensed mist strung along the finer threads, a few torn and frayed threads hanging loose; about half the frame is open gaps. The silk pale silvery-grey with a faint pearly lustre. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark. |
- Delivered 2026-12-05. For `biomes/arachnoids` (`silk.sheet`; the cables run top to bottom: turn the UVs 90 degrees on the deck).

| `cloth.goathair.saha` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Coarse hand-woven desert nomad black-tent cloth (bayt sha'ar saha strips) seen close up: broad lengthwise warp-faced bands of rough, matte charcoal-black (#1c1a18) and dark roasted-brown (#3b291d) hand-spun goat-and-camel hair yarn sewn edge to edge with visible whip-stitched seams, punctuated by narrow natural undyed ecru-cream (#e2d6be) and sandy-drab (#9c8b70) warp selvedge stripes; bristly irregular hair fibres, slight sun-bleached dust weathering, thick tactile plain-weave ridges throughout. Full colour: not tinted. |
- Delivered 2026-12-05. For `kits/desert-nomads` tents and rolled tent loads.

| `weave.matting.palm` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: Tightly plaited split date-palm frond matting (khus / barasti weave) seen close up: flat ribbons of sun-cured desert palm leaf in warm sun-bleached straw-ochre (#cbb074), pale buff (#e0d1a8), and toasted golden-tan (#a6864c) interlaced in crisp 2/2 diagonal twilled chevron bands, showing fine parallel leaf-vein striations, crisp fibrous leaf edges, and natural tiny weave-crevice overlaps without directional shading. Full colour: not tinted. |
- Delivered 2026-12-05. For `kits/catalog` Solta's salt baskets, bale wraps, rick covers.

| `ground.loam.savanna` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: warm red-brown tropical loam soil, slightly crumbly and fine-grained, about half covered by short dry-green savanna grass in low tufts no taller than a hand, with scattered small fallen leaves, twigs and a few pale pebbles; the grass tufts evenly but irregularly distributed with bare loam between them, no bare patch or clump larger than a tenth of the frame; no flowers, no large stones, no footprints or tracks. Colour: soil a muted reddish brown, grass an olive green fading to straw at the tips, low contrast overall so it tiles without visible repeats. |
- Delivered 2026-12-05. For `settlements/mantis` (`savanna_loam`, replaces the `verdure` tint).

| `ground.geothermal.sinter_warm` | Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects standing up, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: damp geothermal valley turf on dark basaltic soil, short lush clover-and-moss greens (#3a5c34, #4e6e3e) interrupted by branching pale cream and ochre-stained hot-spring travertine sinter crusts (#cfc4ae, #b89862) along shallow seepage seams, fine dark volcanic grit in the hollows, even low contrast so large valley meadows tile without repeats. Full colour: not tinted. |
- Delivered 2026-12-05. For `openworld/labyrinth` the Eastern Firebliss valleys (a strong diagonal grain: break it with a second layer).

| `wall.barricade.earth_timber` | Seamless tileable texture, square, 2048x2048. Orthographic front-on elevation of a flat vertical wall surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no sky, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: improvised frontier fortification breastwork wall built of horizontal rough-barked pine and spruce logs (#5c4836) pinned between packed grey-brown volcanic earth and angular dark basalt cobbles (#3d3e42), bound with twisted rawhide lashings and stained with damp rust-ochre clay mortar in the crevices, matte weathered exterior throughout. Full colour: not tinted. |
- Delivered 2026-12-05. For `settlements/dalab`, Barricade.

| `organic.flower.marigold_cluster` | Seamless tileable texture, square, 2048x2048. Orthographic close-up view, a dense mat of fresh marigold flower heads packed tightly together filling the whole frame edge to edge, as on a strung temple garland: ruffled, frilly petals in layered rosettes, each head about 4 cm across, some petals slightly curled and creased, tiny dark centres just visible in a few heads. Colour: warm marigold orange, even across the image, with natural petal-tip variation from deep orange to golden yellow; no green leaves, no stems, no string. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no background showing through, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. |
- Delivered 2026-12-05. For `godot/krator/xa_longtail_ferry.gd` garlands (`MATS` marigold, marigold2, jasmine).

| `wool.fleece.soft` | Seamless tileable texture, square, 2048x2048. Orthographic close-up view of raw unwashed sheep's fleece pressed flat into a bale, filling the whole frame edge to edge: soft crimped staples of wool lying in loose overlapping locks, each lock about 4 to 6 cm long, fine wavy crimp visible along the fibres, fluffy tips catching the light softly. Colour: one even soft cream, hex #E6DDC6, with only gentle variation between locks from warm cream to pale oatmeal; the gaps between locks only slightly darker than the wool, never grey or brown, no dark creases, no veins, no marbled pattern, no dirt patches, no straw. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no background showing through, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. |
- Delivered 2026-12-05. For `godot/tools/trade_goods_t2.py` the wool bale: wired 2026-12-05.

---

## 93. Delivered 2026-12-05 by Meshy (gpt-image-2, the owner's credits): the Warden Tribe's cliff towns (`kits/warden-cliff`)

The three sets `openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` 3.3 names for the Warden kit. Generated 2026-12-05 on Meshy (gpt-image-2, tasks
01a247e0-980c, 01a247e0-99b3, 01a247e0-9adf; the short prompts sent are in each set's `meta.json`), processed with
`tools/textures/process.py` and wired in `kits/warden-cliff/materials.json`. The cedar came back with more knots than asked: usable.

`roof.warden.ochre_glazed_tile` (the civic platforms' low-fire tiles: iron-ochre terracotta under a thin wood-ash glaze, laid in
overlapping ribbed rows; full colour, 1.6 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view of a flat roof surface filling the whole frame edge to edge, the tile rows running horizontally across the image. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no sky, no ridge, no eave edge, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: hand-made low-fire clay roof tiles, each about 20 cm wide, laid in overlapping courses with a rounded rib along every joint, iron-ochre and saffron-yellow body (#d89a30, #c7862a) under a thin, uneven wood-ash glaze that pools glossy honey-gold in the hollows and runs thin and matte on the ribs, occasional kiln-flashed darker tiles (#a8662a), small chips at the tile ends, faint pale lime-mortar at a few laps; matte to satin, not mirror-glossy. Full colour: not tinted.
```

`wall.warden.carved_chaitya_sandstone` (the rock-cut facades: warm pale sandstone dressed smooth with a toothed chisel, the bedding
just visible; full colour, 2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic front-on elevation of a flat vertical rock-cut wall filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no sky, no openings, no carved figures, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a facade cut directly into a living cliff of fine warm sandstone, dressed smooth with a toothed chisel so fine parallel tool marks run diagonally across the surface, the natural horizontal bedding faintly visible as soft bands of pale buff and honey (#dcbc94, #cfa97f) with a few thin rust-ochre laminae (#b07a4e), a few hairline joints of the bedrock, light weathering and a dusty patina in the low places; matte. Full colour: not tinted.
```

`wood.warden.lacquer_cedar_eave` (the platforms' columns, corbels and eave boards: split mountain cedar stained with iron-oxide red
earth and cave-madder in pine-resin oil; full colour, 1.2 m a tile):
```
Seamless tileable texture, square, 2048x2048. Orthographic front-on view of flat planed wooden boards filling the whole frame edge to edge, the grain running vertically. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no knots larger than 3 cm, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: straight-grained mountain cedar boards about 18 cm wide, stained deep terracotta red with an iron-oxide earth and madder pigment in resin oil (#a8442c, #8e3624), the open grain darker where the stain soaked in, the stain worn thin to warm brown wood (#7a4a2e) along the board edges and a few rubbed places, fine checking in the end grain of one or two boards, a soft satin oil sheen kept low; not glossy lacquer, not plastic. Full colour: not tinted.
```

## 95. Delivered 2026-12-07 by Meshy (gpt-image-2, the owner's credits): the Catch's dune shrub (`biomes/catch`)

Generated 2026-12-07 on Meshy (gpt-image-2, task 01a24f99-8681, 9 credits; the short prompt sent is in the set's `meta.json`), keyed
with `tools/textures/cards.py` (`tools/textures/batches/meshy-cards-2026-12-07.json`: spill `vlahos`, no choke, since the switches
are one or two pixels wide and `all` with a choke ate them) and wired as the `broom` family in `biomes/catch/materials.json`
(four cells as tufts, `src/50-biome-catch-species.js`). The switches came back olive-brown more than green: usable.

The Catch's dune shrub (*Calligonum*, the eastern desert's jointed-twig shrub on the dunes and the caravans' fuel) is drawn as procedural
twigs with no card (`biomes/catch/KNOWN_ISSUES.md`, "The dune shrub has no library card"); a card reads finer at the hero range, and the
oasis station's caravan halts now bring the camera close to it. **1 prompt.** Wire it as the shrub's crown card in `biomes/catch/materials.json`.

`card.calligonum` (a card sheet of the shrub's switches, keyed by `tools/textures/cards.py`):
```
Flat sheet of nine separate cut-outs arranged in a clean 3 x 3 grid, each whole with a clear margin of background all round it, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine sprigs of Calligonum comosum, the leafless desert shrub of the dunes, seen front-on: each a short woody grey-brown twig (#6e5c48) branching into a loose broom of thin jointed green switches (#7a8a48), segmented at their nodes, bending outward; six bare, three carrying small round fruits covered in soft brick-red bristles (#a04428, never pink). Full colour: not tinted. No text, no border, no watermark.
```

## 109. Delivered 2026-12-23 by Meshy (gpt-image-2, the owner's credits): the last 21 owed prompts, and the tea hedge

192 credits: 20 images at 9 and one image-to-image pass (the sprig sheet's back light) at 12. The short prompts sent are in
`tools/textures/meshy-short.json` and each set's `meta.json`; batches `tools/textures/batches/meshy-2026-12-23.json` and
`meshy-2026-12-23-cards.json`. `foliage.tea.clipped` (section 107) was already in the library. Where each is drawn, and the
three that no Godot scene has a place for yet: `core/materials/WIRING-2026-12-23.md`. The sections as they stood:

### 94. Lacquer sumac card (`kits/crops`, 2026-12-05)

`vale-lacquer` and `lacquer-tree` (*Toxicodendron vernicifluum*, `kits/crops/src/22-crop-material.js`) have no botanical card in `core/materials/library/` yet, so they render without an image on `kits/crops/dist/crops.html`. **1 prompt.**

`card.tree.lacquer` (botanical silhouette card for the lacquer sumac tree tapped for Xanadui and Eternian lacquerware; full colour, transparent or clean white background for card packing):
```
Botanical specimen illustration on a pure flat white background, square, 1024x1024. Front-on orthographic view of a single mature lacquer sumac tree (Toxicodendron vernicifluum) in full leaf, centered with clear white margin on all sides: slender grey-brown trunk with shallow horizontal tapping scores near the lower bark and dark amber-brown sap beads, spreading crown of pinnate compound leaves with glossy deep-green ovate leaflets and small hanging clusters of pale greenish-white drupes. Flat, even, shadowless lighting, no ground, no cast shadow, no perspective distortion, no text, no border, no watermark. Full colour.
```

---

### 96. The modular temples' halls (`kits/xanadu`, 2026-12-07)

The halls of the modular temples (`kits/xanadu/PLAN-MODULAR-TEMPLES.md`; drawn on `kits/xanadu/dist/xanadu-temples.html`) take the kit's own tiles for the wall behind the throne (the mosaics, and the citadel's zellige, haft-rangi, pietra dura and gilt) and plain cloth for their carpets and seats. The owner asked for more tile kinds for that backing and offered new textures (2026-12-07). Seven surfaces are owed; until they come the halls draw the nearest kit material, and say so in the plan. Each entry names the gloss it should be wired with (`materials.json` roughness), since a glazed tile, a wool carpet and a lacquered column must not shine alike. **7 prompts.**

`patterns/xanadu/temple-tile-prismatic` (the wall behind a throne and a nave's mural band, one sheet for all eight Orders: light and neutral so it tints to crimson, saffron, gold, green, turquoise, blue, violet and white; glazed, roughness about 0.3):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: glazed ceramic wall tiles in a Persian-Tibetan temple pattern: 20 cm square tiles laid in a grid with thin pale grout, each tile an eight-pointed star inside an eight-spoked wheel, small lotus buds in the corners where four tiles meet. Painted in two tones of one light neutral colour only: pale warm grey (#d8d4cc) ground with the motifs in a slightly darker grey (#a8a49c) and fine white outlines. Glossy glaze with very slight unevenness and pooling of glaze in the recesses, a few hairline craze lines. Keep colours neutral and even, so the texture can be tinted to any colour.
```

`patterns/xanadu/wave-mosaic` (the Order of the Azure Dream: its walls' skin outside and its backing inside; reference: a blue and white wave mosaic pavilion; matte tesserae, roughness about 0.6):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: stone and glass mosaic of small square tesserae about 1.5 cm across, laid in flowing parallel wave bands: broad undulating stripes alternating deep cobalt blue (#1f3f8a) and warm white (#f0ebe0), each band four to five tesserae wide, the waves running horizontally with a wavelength of about 60 cm. Thin pale grey grout between tesserae, slight variation in tone from tessera to tessera, a few chipped corners. Full colour.
```

`patterns/xanadu/column-diaper` (the wrap of a hall's great columns; tiles round a cylinder, so it must repeat cleanly in both directions; satin lacquer and gilt, roughness about 0.45):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: painted and gilded lacquer surface in a diaper pattern: a diagonal lattice of gold lines (#d4a030) forming lozenges about 18 cm across on a deep cinnabar red ground (#8a1f1a), a small four-petalled flower in gold and dark green at the centre of every lozenge and a tiny gold dot at every crossing. Hand-painted, slightly irregular line weight, fine crackle in the lacquer, gold a little worn on the high spots.
```

`cloth.rug.saf` (the nave's seats where the record chooses a carpet of row niches: one niche a singer; light and muted so it tints to an Order's colour; wool pile, roughness about 0.95):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: hand-knotted wool carpet with a repeating row of prayer niches seen from above: a field of pointed-arch niches side by side, each niche 70 cm wide and 110 cm long, outlined by a narrow border band of small rosettes, the niche's field plain with a single small lamp motif under the arch point. Dense short wool pile with visible knot rows and slight abrash banding. Colours muted and light: pale stone-beige field (#cfc6b4), borders in soft grey-blue (#8f9aa6) and ivory, so the carpet can be tinted.
```

`patterns/xanadu/damsel-mural` (the painted wall behind a throne, the `mural` backing; a panel, not a repeat: the left and right edges need not meet; matte mineral paint, roughness about 0.85):
```
Flat, front-on painted wall panel, portrait, 1536x2048, filling the frame edge to edge with no perspective and even shadowless lighting, as if scanned; no text, no border, no watermark. A temple mural in mineral pigments on plaster in a Tibetan-Persian style: a seated woman in flowing robes playing a hammered dulcimer on her lap, shown small in the lower centre inside a lotus-petal aureole, with a great eight-spoked golden wheel filling the upper half of the panel behind her, stylised clouds and a river winding down both sides, rows of small flowering trees along the bottom. Palette: deep lapis blue ground (#1e3f8a), cinnabar red, malachite green, ochre and gold leaf outlines, slightly faded with fine cracks in the plaster.
```

`glass.stained.prismatic` (the Iridescent Order's coloured windows and any temple's `glass` window part; a panel that repeats left to right; glossy, roughness about 0.1, drawn with transparency):
```
Flat, front-on stained glass panel, square, 2048x2048, filling the frame edge to edge with no perspective, lit evenly from behind; no text, no border, no watermark. The left edge must continue into the right edge. A geometric Persian window lattice (orsi) of small glass pieces held in thin dark lead cames: interlocking eight-pointed stars and hexagons about 12 cm across, the pieces in saturated crimson, saffron, gold, emerald green, turquoise, cobalt blue, violet and clear white in an even scatter, each piece slightly uneven in tone with small bubbles and streaks in the glass.
```

`patterns/xanadu/coffer-ceiling` (a hall's coffered ceiling between its beams; one coffer a tile; matte paint and gilt, roughness about 0.7):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: painted timber ceiling coffer seen from directly below: one square recessed panel 110 cm across framed by a moulded dark red timber border with a thin gold fillet, the panel painted with a large lotus roundel in gold, turquoise and white on a deep blue ground (#1e3f8a), small cloud scrolls in the four corners. Hand-painted, slightly worn, fine cracks along the timber joints.
```

### 97. Black lacquer, the neutral lacquer set (Lizardmen, Xanadu, the Violet Storm; 2026-12-08)

The library's only lacquers, `wood.lacquer` (#8a2f2a) and `wood.lacquer.crimson`, are red. Every other lacquer is drawn
on their grain with the colour taken from a palette or a tint: the Lizardmen's black lacquer (#1c1817, LORE 6.20, kept
apart from their oxblood #7a1e1c), Xanadu's and Qiblai's black, the Violet Storm's violet (#64387a), the Abyssal
lacquer. Where a builder kept part of the red set's colour (the catalog's `lacquer` family at keep 0.25, the guild
stations' `lacquer_violet` at keep 0.50), black read oxblood and violet magenta: both now keep none of it (2026-12-08),
so the colour is right but the surface is the red set's grain, crazing and wear, greyed. A black set gives the real
look: a near-black ground whose wear shows a red undercoat and bare wood, and which tints to violet or teal without a
red cast. **1 prompt.**

`wood.lacquer.black` (tintable; `record.tint: true`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a wooden panel finished in thick, hand-polished
black lacquer (urushi), a deep neutral near-black (#1a1816) with no red or
brown cast in the black itself; fine crazing in the lacquer, a few soft
polishing swirls, and at a few worn edges and scuffs the black rubbed through
to a thin dull oxblood undercoat (#5a1a16) and, at the deepest wear, pale
bare wood. The wear covers less than a tenth of the surface. Keep colours
natural but slightly muted and even, so the texture can be tinted to
different palettes without looking stained.
```

When it is delivered: point the catalog's `lacquer` row (`kits/catalog/materials.json`), `kits/lizardmen`'s `lacq` and
`f_lacquer`, and the station builders' black and violet lacquers (`godot/tools/build_xanadu_guild_stations.py`
`lacquer_violet`, `godot/tools/build_rift_war_carts.py` `RiftCart_BlackLacquer`) at it, and delete this section.


---

### 98. Diatomite blocks: the north-basin frontier (`kits/north-basin`, 2026-12-09)

The drained dam beds of the north basin (`biomes/nsemiarid/PLAN.md` section 3: "pale diatomite" among the bed sediments)
give a light, chalky stone that the frontier settlers cut into blocks for walls and dugout fronts (`kits/dilihan/PLAN-FRONTIER.md`
section 4; the highlander frontier kit reads the same family). No library set shows it. The owner asked for it to be
generated on Meshy (2026-12-09): `python3 tools/textures/gen_meshy.py plan --ids rock.diatomite`. **1 prompt.**

`rock.diatomite` (tintable; the shared family `diatomite` in `kits/north-basin/materials.json`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a wall of rough-sawn diatomite blocks about 40 by
25 cm in irregular courses with thin mud mortar; the stone is very pale,
chalky, porous and light, off-white to pale cream (#e8e2d2), soft and
powdery, with faint fine horizontal laminations, saw and chisel marks,
crumbled edges and corners, a few darker fossil-reed streaks. Keep colours
natural but slightly muted and even, so the texture can be tinted to
different palettes without looking stained.
```

When it is delivered: add `diatomite` to `kits/north-basin/materials.json`, pack it, and delete this section.

---

### 99. Sod-block walls: the north-basin frontier (`kits/north-basin`, 2026-12-09)

The highlander frontier kit's soddies (`kits/highlands`, its frontier plan) lay walls of cut sod; `roof.turf` covers roofs
but no set shows a sod-block wall. Shared through `kits/north-basin/materials.json` (family `turf`, walls). Asked by the
highlander frontier thread with the diatomite set (section 98); same Meshy run. **1 prompt.**

`wall.sod.blocks` (tintable; family `turf` for walls, `roof.turf` stays for roofs):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a wall laid of cut prairie sod blocks in staggered
courses, each block about 60 cm long and 25 cm high, grass side down; dark
brown loam faces matted with pale dry grass roots, the joints packed with
loose soil, a few dry grass tufts sprouting from the joints, edges slightly
slumped and rounded by weather. Keep colours natural but slightly muted and
even, so the texture can be tinted to different palettes without looking
stained.
```

When it is delivered: add it to the `turf` family in `kits/north-basin/materials.json`, pack it, and delete this section.

---

### 100. Cardon ribs, the desert tier's cactus timber (`kits/iziz-vernacular`, desert tier, 2026-12-10)

The Iziz Vernacular's desert tier (`kits/iziz-vernacular/PLAN-DESERT.md`) roofs its poorest rooms and lattices its shade screens
with the dried woody ribs of a columnar cactus (the cardon), the one roofing timber the Bowl and the eastern desert grow. The library
has no such set: `dzCane` (`kits/iziz-vernacular/desert/materials.json`) stands in with `fibre.cane`. **1 prompt.**

`wood.cactus.rib` (tintable; `record.tint: true`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: dried cardon cactus ribs laid side by side and
tied, the long straight woody rods (each about two fingers wide) running
vertically across the whole frame; each rib a pale silver-grey to straw
weathered wood (#b9ad94) with the cactus wood's open, net-like lattice of
elongated holes and slits along its length, dark gaps between the ribs, a
few lashings of dull twine every so often. Keep colours natural but slightly
muted and even, so the texture can be tinted to different palettes without
looking stained.
```

When it is delivered: point `dzCane` in `kits/iziz-vernacular/desert/materials.json` at it, run
`python3 tools/textures/pack.py kits/iziz-vernacular/desert`, rebuild `build.py --desert`, and delete this section.

---

### 101. The modular kits' material gaps (core/modhouse P9, 2026-12-13)

`node kits/<kit>/tests/test-mod-p.js` (core/modhouse/kit-p.js, P9) maps every modular house part to its material roles and each
role of each palette to a `materials.json` family with a library set. A gap is owed here, or answered by a set the library
already holds (the kit's `mod-p.js` `wire`: a family to add and bind, no texture to make). **1 prompt.**

P9 gap `dalab:default.cloth`: Dalab's hide awnings and sun-bench pads (`MAT.dHide`, `kits/dalab/src/69d-dalab-mat.js`, drawn by
`DMOD_DRAW.hide_awning` and `dHideBox` in `kits/dalab/extra/88q-dalab-mod-parts.js`) are a plain tinted material:
`settlements/dalab/materials.json` has no `dHide` family. Try the library's `cloth.hide.canopy` first; if it reads as stretched
cultured hide, wire it and drop this prompt.

`cloth.hide.cultured` (tintable; `record.tint: true`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a stretched awning of cultured animal hide,
scraped thin and cured pale cream-tan, the fine wrinkled grain of tanned
skin with faint darker veining, a few stitched seams where panels were
joined with thick sinew thread, slightly translucent thinner patches and
soft weathered staining near the seams, no hair. Keep colours natural but
slightly muted and even, so the texture can be tinted to different palettes
without looking stained.
```

When it is delivered (or `cloth.hide.canopy` is chosen): add a `dHide` family to `settlements/dalab/materials.json` with that
lib, point `MAT.dHide` at it, pack the kit, and delete this entry.

### 102. Stalker plate, the Tin-Skulls' scavenged armour (`kits/tin-skulls`, 2026-12-14)

The Tin-Skulls rivet scrap plates off the Stalkers (Hub 01's hunting machines, `kits/mechs`) over their walls, doors and
heads (`kits/tin-skulls/src/40-ts-kit.js` `tsPlates`, `tsHelm`). Stalker plate is whiter and smoother than the Ancients'
hull, curved, with the machine's own seams and sockets, often glossed with machine-wax. No library set shows it; the kit
draws it as `metal.enamel.scoured` meanwhile (`kits/tin-skulls/KNOWN_ISSUES.md`). **1 prompt.**

`metal.stalker.plate` (tintable; the family `plate` in `kits/tin-skulls/materials.json`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: the armour skin of a sleek machine, a smooth
off-white ceramic-composite (#ecebe4) in large panels about 40 cm across
with fine hairline seams, a few small round sockets and flush fastener
heads, light sand scouring and fine scratches, faint grey grime along the
seams, a few amber smears of old wax. Keep colours natural but slightly
muted and even, so the texture can be tinted to different palettes without
looking stained.
```

When it is delivered: point `plate` in `kits/tin-skulls/materials.json` at it, repack, and delete this section.

---

### 103. Bear-grass thatch, the Dust-Devils' wickiups (`kits/dust-devils`, 2026-12-14)

The Free Dasri raiders (BF-12) cover their wickiups and brush shelters with bundled bear grass and yucca leaves over a pole frame,
tied in overlapping courses. The library's thatches are reed or straw; `grass` in `kits/dust-devils/materials.json` stands in with
`roof.thatch.neutral`. **1 prompt.**

`roof.thatch.beargrass` (tintable; `record.tint: true`):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a desert brush-hut covering of bundled bear grass
and narrow yucca leaves, laid in overlapping horizontal courses (each course
about a hand deep), the long thin wiry blades running mostly downward with
loose frayed ends, pale straw to dry olive-tan (#b8a777) with a few
grey-green fresher blades and darker sun-bleached grey tips, each course tied
along its top with a thin bark-fibre cord, small dark gaps between bundles.
Keep colours natural but slightly muted and even, so the texture can be
tinted to different palettes without looking stained.
```

When it is delivered: point `grass` in `kits/dust-devils/materials.json` at it, run `python3 tools/textures/pack.py kits/dust-devils`,
rebuild, and delete this section.
### 104. Dry-stone walling, laid without mortar (`kits/highlands`, the lake pirates and the Red-Chalk Reivers, 2026-12-14)

The Lake Reavers' nausts, the oar-tenth shed, the ward booth, the landing and the skiff posts' lookouts
(`kits/highlands/extra/88s-hl-lp-pieces.js`, `dry()`), and the Red-Chalk Reivers' bastles and arrears wall
(`kits/highlands/PLAN-REIVERS.md`), are walls of fieldstone stacked dry. No set shows unmortared stone: `basalt`
(`kits/north-basin`) stands in, tinted `#8c877e`, and reads as rubble set in nothing. **1 prompt.**

`wall.stone.dry` (tintable; `record.tint: true`):

```
Seamless tileable texture, square, 2048x2048. Orthographic front view of a
wall face, perfectly flat, filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a dry-stone wall laid without any mortar: flat
grey-brown fieldstones and split basalt slabs of mixed sizes (10 to 50 cm
across) stacked in rough horizontal courses, long stones laid lengthwise
through the wall, small wedge stones (pinnings) packed into the gaps, the
joints open and dark between the stones with no mortar at all, a little
yellow-green lichen on a few faces. Keep colours natural but slightly muted
and even, so the texture can be tinted to different palettes without
looking stained.
```

When it is delivered: add a `drystone` family to `kits/highlands/lake-pirates/materials.json` (and to the Reivers' pack when
it is built), point `dry()` in `88s-hl-lp-pieces.js` at it, pack it, rebuild `build.py --lake-pirates`, and delete this section.

---

### 105. Dry-stone walling and red raddle marks: the Red-Chalk Reivers (`kits/highlands`, BF-04, 2026-12-14)

The Reivers' bastles, half-peels, barmkin and cairns (`kits/highlands/PLAN-REIVERS.md`) are laid of unmortared gorge stone;
the library's walls (`wall.rubble.limewash`, `wall.slate.coursed`) are mortared. Their chalk tallies, handprints and
lookout marks are red raddle on grey stone, drawn today as flat plaster boxes. Until both are delivered the page draws
the north-basin `basalt` set for the walls (`MAT.rvBasalt`). **2 prompts.** Section 103 (the lake pirates, the same day)
asks for a near-identical unmortared wall: one generated set can serve both, if it reads right on the basalt gorges.

`wall.drystone.gorge` (tintable; family `basalt` for the Reivers' walls):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: a dry-stone wall laid without mortar, rough
split blocks of dark grey basalt and a few brown sandstone pieces, roughly
coursed, each stone 20 to 50 cm across, the gaps between them tight-packed
with small flat pinning stones and shadowed voids (no mortar anywhere),
faint lichen on some faces. Keep colours natural but slightly muted and
even, so the texture can be tinted to different palettes without looking
stained.
```

`decal.raddle.marks` (a decal with alpha, not tileable; on the wall sets above):

```
A single decal on a fully transparent background, PNG with alpha, square,
1024x1024, front view, flat even lighting, no shadow, no text, no border.
Content: marks daubed in red raddle (powdered red ochre in grease) as on
grey stone: a block of tally strokes in groups of five with a stroke across,
one open-handed handprint, and a rough downward arrow; the paint dry and
chalky, brick red (#9a3a28), thin and patchy where the brush ran out, edges
soft. Only the marks are opaque; everything else is transparent.
```

When they are delivered: add `wall.drystone.gorge` to the `basalt` family the Reivers bind (or a new `drystone` family in
`kits/north-basin/materials.json`, aliased by `targets/reivers/88y`), pack it, rebuild `build.py --reivers`, and delete this
section; the raddle decal replaces the plaster boxes of `rv_x_tally` and `rv_x_hand` (88q) and the arrears wall (88s).

---

### 106. Small-leaved sprigs with their back light: KLPLANT's bush (`godot/krator/lplant`, 2026-12-15)

The L-system bush and the twig sprays grafted on the kits' trees (`godot/krator/lplant/README.md`) draw their leaves on the
CC0 Realistic Tree shader, which wants three maps of one leaf card: the colour with alpha, a normal map and a back-scattering
(translucency) map. The library's nearest card, `card.orchard.small` (pale tintable sprigs, nine to a sheet, stem at the
bottom of each cell), stands in for the colour and, unlit, for the back light; there is no leaf normal map at all, so the
cards light flat. **2 prompts**, one sheet each, the same nine sprigs in the same cells.

`card.sprig.boxleaf` (tintable; family `leaf`; a 3 x 3 sheet, the stem of each sprig at the bottom centre of its cell):

```
Leaf card sheet on a fully transparent background, PNG with alpha, square,
2048x2048, nine cells in a 3 x 3 grid, one sprig centred in each cell with a
little margin. Viewed straight from above, flat even shadowless lighting, as
if scanned. Each sprig: a short woody twig rising from the bottom centre of
its cell, carrying 10 to 16 small oval evergreen leaves (boxwood, privet,
myrtle: 1.5 to 3 cm long), some overlapping, a few turned to show the paler
underside, alternate along the twig, the tip leaves smaller. Leaves a pale,
slightly desaturated green-grey (#b8c2a8), so the card can be tinted; twigs
grey-brown. No flowers, no berries, no shadow, no text, no border. Only the
sprigs are opaque; everything else is transparent.
```

`card.sprig.boxleaf` back-lit pass (save as `translucency.png` in the same set):

```
The same nine sprigs, in exactly the same cells, positions and shapes as the
leaf card sheet above, photographed lit only from behind (a light table): the
leaves glow a warm yellow-green (#c8d860 at their thinnest, #6a8a30 at their
midribs and overlaps), the veins showing darker, the twigs nearly black.
Fully transparent background, PNG with alpha, square, 2048x2048, the same
3 x 3 grid. No text, no border.
```

When they are delivered: run `tools/textures/cards.py` on the sheet (and the back-lit pass with the same cut), bake a normal
map from a 3D sprig or derive one with the library's normal tool and say which, set `leaf` in
`godot/krator/lplant/lplant_presets.gd` to `card.sprig.boxleaf`, point `leaf_scattering_texture` and `leaf_normal` at the new
maps in `lplant_lib.gd`, and delete this section.

### 107. Clipped tea hedges, Misṭ-Gārḍan's gardens (`godot/xanadu/xa_viridian_estate.gd`, 2026-12-15)
The estate's 234,784 tea hedges are drawn as clipped blocks (0.95 x 0.85 x 1.7 m). Until this set lands they wear the tea crop
card (`card.crop.tea`, an alpha-cut card, albedo only) laid triplanar over the block. A tileable surface of the bush's clipped
top and sides, with normal and roughness, replaces it. Generate it as an albedo; the normal and roughness come from
`tools/textures` as usual. Any clipped evergreen hedge can reuse it: box, privet, camellia. **1 prompt.**

`foliage.tea.clipped` (tintable):

```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view,
perfectly flat surface filling the whole frame edge to edge. Flat, even,
shadowless lighting, as if scanned: no highlights, no vignette, no shading
gradient across the image. No perspective, no objects, no text, no border,
no watermark. The left edge must continue into the right edge and the top
into the bottom. Material: the clipped top of a dense tea hedge, a close
mat of small glossy elliptic leaves 3 to 6 cm long with finely toothed
edges, overlapping at every angle, mid green with a few lighter yellow-green
new flushes of two leaves and a bud, small dark gaps between the leaves,
no flowers, no stems showing, no soil. Keep colours natural but slightly
muted and even, so the texture can be tinted to different palettes without
looking stained.
```

When it is delivered: point `_tea_mat()` in `godot/xanadu/xa_viridian_estate.gd` at `lib_mat("foliage.tea.clipped", ...)`, and
delete this entry.

### 108. A white blossom card: KLPLANT's haze blossom and braided cloud tree (`godot/krator/lplant`, 2026-12-15)

The L-system Xanadu trees (`godot/krator/lplant/lplant_xanadu.gd`) draw the haze blossom's white blossom and the braided
cloud tree's pastel blossom on `card.blossom`, the only blossom sheet with nine cells. Two faults in it: the sprigs are cream
on brown twigs (their solid pixels average 0.50 / 0.41 / 0.29 linear), so reaching the species' near-white
(`#f4f6f0`, `#eee2f8`) takes a tint of nearly x3 on blue that shows as grey; and the keying left stepped grey halos round
every sprig (a tenth of the pixels shown at alpha 0.4 to 0.85), cut off now only by raising the alpha test to 0.82, which
also thins the petals' soft edges. Its bottom row is racemes (wisteria's cells, kept). **1 prompt**, a 3 x 3 sheet.

`card.blossom.white` (tintable; family `leaf`; a 3 x 3 sheet, each sprig's stem at the bottom centre of its cell):

```
Blossom card sheet on a fully transparent background, PNG with alpha, square,
2048x2048, nine cells in a 3 x 3 grid, one spreading sprig of blossom centred
in each cell with a little margin. Viewed straight from above, flat even
shadowless lighting, as if scanned. Each sprig: a thin dark twig rising from
the bottom centre of its cell and forking two or three times, crowded along
its length with five-petalled blossoms 2 to 3 cm across, open flowers and a
few buds, so dense the twig shows only in gaps, a few tiny pale green leaves
at the bases. Petals a clean neutral white (#f4f4f2), the faintest violet
blush at a few petal bases (#ece4f4), stamens pale yellow; twigs a dark
plum-grey (#4a3a3e). Clean hard alpha edges with no halo, no grey or coloured
fringe, no stepped or blocky edge. No shadow, no text, no border. Only the
sprigs are opaque; everything else is transparent.
```

When it is delivered: run `tools/textures/cards.py` on the sheet, measure its mean (the cardmean step named in
`lplant_xanadu.gd`'s header) into `MEAN`, set the haze blossom's and the braided cloud tree's `card` to
`card.blossom.white`, drop their alpha test back to the default, and delete this section.
