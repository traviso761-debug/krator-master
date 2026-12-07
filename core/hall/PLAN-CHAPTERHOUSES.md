# The Order of Historians' chapterhouses: one body, local accents (2026-12-07)

The owner, 2026-12-07: "Can we design chapterhouses for Iziz, Yuni, Jimjam, and all other canonical order chapters that have
local architecture accents?" This is the design: what every chapterhouse shares, what each host lends it, how big each is, and
how it is built. Nothing here is built yet. Keepwell, the Order's second house at Talia, is scoped apart
(`core/region/KEEPWELL-SCOPE.md`): it is a monastery of 800, not a chapterhouse.

Sources: `LORE.md` §6.15; `core/region/MONASTERY-NETWORK-SCOPE.md` (the nineteen houses `HM-01` to `HM-19`, their pins,
hosts, headcounts and the hidden radios, Ruling #89); `settlements/longsong/BLUEPRINT.md` ("The Order's own architecture,
carried up from the chapterhouses") and `ROOMS.md` §1; the existing buildings: Yuni's `civic_chapter_house`
(`kits/yuni/src/59-civic.js`), its port `port_order_chapterhouse` (`settlements/iziz/src/76-port-chapterhouse.js`; a drifted copy
in `settlements/dalab`; vendored by Ys), Jimjam's planned sheet CH_G (`settlements/jimjam/landmarks/BLUEPRINT.md`).

## 1. What every chapterhouse is

**One body, the Order's** (Longsong's blueprint: "the chapterhouses at Yuni, Iziz, Dalab, Ys and Verge are one building"). Every
chapterhouse has these, whatever its host, and a traveller who knows one knows them all:

| Part | What it is | Why |
|---|---|---|
| **The gate** | a parabolic arch between two pylons, glyph panels on the forecourt wall, the Order's sign (the eight-spoked wheel round an hourglass) over it | the Order's face to the street |
| **The forecourt** | walled; a blue-tiled reflecting pool, the stele of the vow, a bench under a tree | the Chapterhouse Court of Longsong in little |
| **The drum hall** | a round hall under a terracotta tile cone with an eight-post lantern and a skylight; round windows with relief rings; electric lamps | assembly, reading, the chapter's daily reading of the Record's copy |
| **The galleries** | curved arcaded wings round a round inner court, two storeys where the chapter needs cells | cells, scriptorium, library |
| **The band** | a blue-and-white mosaic string course: the Order's blue, its only saturated colour on the walls | the mark of the Order |
| **The bell** | the Order's bell in a tower or a frame | the hours |
| **The tower** | a spire over the court: its form is the HOST's (section 2), and its finial hides the aerial | the radio (below) |
| **The whisper cell** | a windowless inner room under the tower: the Ancient console (~180 kg), its energy cells, a cipher desk, one door with one key (Ruling #89) | the nightly sync; no visitor is ever shown it |

Colour, settled by Longsong's rooms (`ROOMS.md` §1, the latest ruling): **the Order's blue in mosaic and glass, saffron in
cloth** (robes, banners, cushions, the hangings); cones terracotta, not blue tile. The battered banco, toron rows,
pinnacle-buttresses and the Sankore spire are **Yuni's**, not the Order's: they appear where Yuni's earth is the host's
(Yuni, Locus, Lower Verge, Ostrukh), not everywhere. Questions 1 and 2 ask the owner to confirm.

**The tower is the trick.** Every established chapter hides its radio's aerial (Ruling #89: a lightning rod, a chorten finial,
a copper gutter). So every chapterhouse has a tower, and its form is the host's own, so it reads as a local landmark and not
as a mast: a Sankore spire at Yuni, a malqaf wind-catcher at Dilihan, an urchin spire at Ys, a Sumba spire roof at Kautoa, a
clustered chimney stack at Jimjam. Where the host would notice (Lux), there is no tower and the console is bricked behind a
false cellar wall.

## 2. The chapters and their accents

The accent goes where the host's eye goes: the walls' material and colour, the openings, the roof over the galleries, the
tower, the gate's dressing, the court's planting. It never touches the drum hall's cone and lantern, the parabolic gate's
curve or the blue band. Sizes are the network scope's Order headcounts; a chapter's rank (section 3) follows from them.

| # | Chapter | Host kit (helper layer) | Monks | Rank | The accents | Its own room |
|---|---|---|---|---|---|---|
| HM-08 | **Yuni**, the Ear's chapter | `kits/yuni` (Yuni engine, `ASSET`/`F`) | 25 + 110 lay | chapter | **the original**: battered laterite banco, toron rows, pinnacle-buttresses with gilt balls, the Sankore spire, trencadís mosaic on the pylons, Gaudí iron rails on the galleries | the Ear's desk: the dish's logbooks and the timing clock (the dish itself is on its butte) |
| — | **Locus**, the Yuni desk | Locus's fork of the Yuni engine | (in Yuni's) | cell | Yuni's form in the Abyss's pastel limewash on piles over the delta; the spire clad in tin mirror; canvas shades over the court | a reading room beside the Geomancers' chapterhouse (cordial, shared instruments) |
| HM-09 | **Verge**, Eastern Deserts and East Abyss | `YKIT` (Lower Verge) | 65 | chapter | Yuni earth stepped down the scarp in two terraces; the galleries open over the cataract; the spire on the upper terrace, its aerial on the rim | the field chroniclers' room: camel and boat reports, the Dasri oasis map |
| HM-11 | **Iziz**, the Ring Sea almanac and treaty desk | `kits/iziz-vernacular` (`VERN`, `vn*`) | 120 | regional | orange-sand ashlar ground storey with fluted strips, sand plaster above; Mayan stepped cornices; verdigris copper over the galleries (the Empire's civic copper); eaves 1.2 m deep (it rains); the court on a plinth; the tower a stepped cornice tower with a copper finial | the almanac room: barometers, the storm tables, the treaty copies |
| HM-11b | **Porta Marr** | `kits/marr` | 40 | chapter | Marr's own (to read when built) | the harbour log |
| HM-10 | **Keepwell at Talia** | see `core/region/KEEPWELL-SCOPE.md` | 800 residents | monastery | Talei white and orange, the Order's forms and Oidong's Tibetan massing | the switchboard, the operative command |
| HM-13a | **Jimjam**, the Long Count chapter | `settlements/jimjam` (`JJ.def`, local) | 45 (CH_G says 6: question 6) | chapter | **built**: `jj_order_chapterhouse` (`settlements/jimjam/src/74b-jj-celestial.js`; sheet CH_G, 48 x 42 x 22 m, the Thirteen District); to keep and finish: banded red and yellow brick with Cut-marble sills, a cobalt mosaic string course (the Order's blue is at home here), an arcaded Stele Court, the drum under a slate ribbed cone; the tower a Tudor clustered chimney stack (six reliefs) whose tallest shaft carries the aerial; a jharokha over the gate | the Long Count copy room: the day-keepers' tables copied, the Raja's Eye observation log (if the player brings it), a solstice sightline through the lantern |
| HM-13b | **Dilihan**, the Cut | `kits/dilihan` (`VERN`) | 30 | chapter | oxblood and banded-ochre brick; brick jali screens on the galleries; the reflecting pool a turquoise impluvium; zeer jars; Iziz-orange shade sails over the court; the tower a malqaf wind-catcher (the aerial in its shaft) | the relay room for the Cut (the scope's `dil_library_chapterhouse`, Ruling #83) |
| HM-17a | **Dalab** | `kits/dalab` (`dDef` on `VERN`, `dn*`) | 80 | regional | the existing chapterhouse (drifted copy) re-dressed: a Thracian crepis under the drum, grey andesite pylons with relief, cream render; **no red and no teal**: the red marks what is holy and the God's light is the priests' (the Order is a guest, "colder but cordial"); the tower a plain stone stele-tower | the catalogue study, under the Genepriests' eye; the night signal watch for the lost Voth radio |
| HM-17b | **Ys**, the reef-scriptorium | `settlements/ys` (`HYK.def`, local) | 60 | chapter | the scope's reef-scriptorium, not the vendored port: the drum hall a conch body grown on an Ancient host, a porous skin of lipped round windows, nacre inlay on the pylons, the gate a scallop-fan arch, the reflecting pool a tide pool; the tower an urchin spire | the Voth signal watch, the tide tables |
| HM-12 | **Kautoa**, Beast Rider lands and the Ring Isles | `kits/islanders` (`core/engine` fork; nothing built) | 55 | chapter | Sumba: the drum hall's cone becomes the spire roof over a thatch skirt (the one place the cone gives way: the spire is the mast); on piles; carved ancestor-free posts; woven walls on the galleries | the chroniclers' room for Region 87 (they go radio-free into the Beast Rider lands) |
| HM-15 | **Roketstad**, the Iron Republic | `kits/highlands` republican (`VERN`, `hn*`) | 50 | chapter | cream stucco with ashlar quoins on a fieldstone socle; **slate** over the galleries and on the cone (2,950 m: snow; question 3); carved Slavic rozetka bands; the aerial in the copper gutters and a weather vane on the bell frame | the copper and electrolyte store (discreet) |
| HM-16 | **Lux**, the Eternal State | `kits/eternian` (`et_historians_house`, built: 18 x 13 x 22, a brick chapter hall with lancets under grey tile, an archive tower with a verdigris needle) | 40 | chapter | keep it, and give it the walled court: inward, Censorate-watched: Eternian stone, the Order's forms muted (the gate's curve and the drum only, no band), **no tower**; the console behind a false cellar wall | the bricked cellar |
| HM-14 | **Silkhead**, the large northern HQ | none yet (timber and stone, "fortified") | 140 | regional | owed a kit: timber galleries on a stone drum, palisaded court, a press house | the expedition yard for the Ria Valley; the press |
| HM-18 | **Blakhed**, West Rift, Labyrinth, the Crook | `settlements/blakhed` | 45 | chapter | stone and the ice house: a battered rim priory at 2,180 m, the cone in stone slabs, the court a wind break | the ice house; the Labyrinth reports (Lu-Tze's copies) |
| HM-07 | **Ostrukh**, the backdoor priory | `kits/yuni` / `XAK` | 18 | priory | Yuni earth on Xanadu terraces | the codebook and cell store for the mule trail |
| HM-05 | **White Gills** hermitage | `biomes/gills` | 15-25 | priory | exists (Longsong-style stone hospice) | the cistern |
| HM-03 | **Qiblai**, the saffron spoke | `kits/qiblai` | 300 | (monastery) | exists: the spoke's monastery on the Prismatic Council (the Library of the Open Record). **Not a chapterhouse**: Qiblai has no Order chapterhouse; its only chapterhouse is the Geomancers', at the oilfield (the owner, 2026-12-07) | — |
| HM-04 | **Theodiga** | the arcology | 25 | (crest chapel) | exists (a dome in the arcology) | — |
| HM-06 | **High Rift** priories | `XAK` order row | 1,200 | (priories) | exist (`gj_chapterhouse` etc.) | — |
| HM-02 | Tiguantin Viejo | `biomes/ehighlands` | 15-30 | (ruin) | exists (the entombed first monastery) | — |
| HM-19 | Voth, Shim, Nazar | — | ~12 | (cells) | cellar safe-houses only; the **stormed Voth chapterhouse** could stand as a burnt shell in Voth (question 5) | — |

**Order houses outside the nineteen**, found in the settlements' plans (keep them; the network scope should count them):

| Place | What | Where | Note |
|---|---|---|---|
| Strongbow (1001,1596) | the sealed Order house in the tower's upper storeys, about 100 (60 archivists, 12 balloon and signal crew, 28 keepers) | `settlements/strongbow/PLAN.md` | not a chapterhouse: rooms in the Ancient tower |
| Urundashi (779,1153) | a book-relay factor house (14) and a caravan suburb | `settlements/urundashi/src/41-ur-city.js` | a cell |
| Umapampa (1104,828) | the Historians' watch-cell | `settlements/umapampa/src/40-um-town.js` | a cell |
| the Floating City (649,141) | the Sound Archive pod ZP-N2 | `settlements/floating-city` | proposed |
| the Eternian canal city, Arcodiga, Battered Port | `et_historians_house` (a chronicle house; at Battered Port the exiled archive) | each settlement's plan | Lux's form |
| the Tabisti abyss | `tb_monk_chapterhouse` (24 x 22 x 16.8, ustun cloister, pishtaq gate) | `kits/tabisti/src/60-tb-sacred.js` | tied to no node |

**Not on the list:** Pylon and Strongwall have no Order house in the lore or the scope (Strongwall's orders are the Beacon's and the
Violet Storm's); Mantis, Hook and Port Tobin none either. Question 4.

## 3. The programme: what a chapter holds

A chapterhouse is a programme on `core/hall` (`KHALL`), as the guild halls are: a new kind, `chapter`, its rooms counted from
its headcount and its rank, and the rules the halls keep (every counted thing set down, a lamp in every room, apart rooms
clear). Proposed numbers:

| Rank | Monks | Lay | Footprint | What it adds |
|---|---|---|---|---|
| cell | 2-12 | 0-4 | a house (12 x 16 m) | a reading room, cells, the whisper cell in its cellar, no tower |
| priory | 12-30 | 4-12 | 30 x 30 m | the drum hall (small), one gallery storey, the tower |
| chapter | 30-80 | 10-40 | 40-56 x 34-48 m (the existing two) | the forecourt and pool, the round court, two gallery storeys, a scriptorium, a library, a guest hall |
| regional | 80-160 | 40-120 | 60-80 x 50-70 m | a second court (the lay ward: kitchens, workshop, stable), an infirmary, the chapter's own room larger, a press or a bindery |
| monastery | 300+ | | a precinct | Keepwell, Qiblai's spoke, Longsong: their own plans |

Counted: a seat a monk in the drum hall (and the lay at the back); a cell a monk (novices two to a cell); a desk for every four
monks in the scriptorium; shelves by the chapter's holdings (the copies Longsong sends: proposed 200 volumes a monk); a refectory
seat a resident, two sittings over 60; a bed a guest for one in ten monks; the whisper cell one console, one desk, the cells'
racks; the tower as high as the host's tallest civic roof plus a storey (so the aerial clears the town).

The **chapter's own room** (section 2's last column) is the one room that differs by chapter, sized by its role.

## 4. How it is built

1. **`core/hall` C0: the programme.** `KHALL.chapter({node, monks, lay, rank, own})` and the rules; the nineteen nodes as fixed
   records (`KHALL.CHAPTERS`, from the network scope's table), so a town asks for its chapter by node. A text plan of each.
2. **C1: the frame.** The Order's form as a frame of `KHALL.setOut` (`chapter`): the forecourt, the gate on the street, the drum
   on the axis, the galleries round the round court, the tower over the court's far side, the whisper cell under it; a regional
   chapter's second court beside. Rooms on the galleries' bays, as the reuse frame sets rooms on a shell's.
3. **C2: the Order's parts on the Vernacular layer.** One drawer for every kit on `VERN` (as `vnhDraw` draws every kit's guild
   halls: `kits/iziz-vernacular/extra/87ha`), with the Order's parts drawn the same everywhere and the host's dress for the walls,
   roofs, openings, the tower's form and the court. Iziz first (it has the port to compare), then Dilihan, Dalab (re-dress its
   drifted copy), Roketstad, and Talia's for Keepwell. Each kit's page shows its chapter solid and cut.
4. **C3: the Yuni engine.** The same record drawn on `ASSET`/`F` for Yuni (the original, now generated), Locus and Lower Verge.
5. **C4: the local engines.** Jimjam (`JJ.def`, from sheet CH_G), Ys (`HYK.def`, the reef-scriptorium), Kautoa (the Islanders'
   fork), Lux (`kits/eternian`). Silkhead's kit is owed first.
6. **C5: placing them.** Each in its town on `core/city` with the halls (H4 of `core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md`):
   the town's city page takes the chapter by node. Godot: the packs and the lights, as the grand chapels.

The existing `port_order_chapterhouse` and Dalab's copy stay until C2 replaces them in their towns.

## 5. Questions for the owner

1. **The Order's colour on its buildings**: blue in mosaic and glass, saffron in cloth, terracotta cones (Longsong's rooms), as
   proposed? The lore calls saffron the Order's colour; one README line and the Qiblai grammar still have blue tile cones.
2. **Banco, toron and the Sankore spire**: Yuni's, worn only where Yuni's earth is the host's (proposed), or the Order's
   everywhere (Longsong's blueprint calls the Djenné vocabulary "the Order's")?
3. **The cone where the host cannot have it**: Kautoa's spire roof and Roketstad's slate are proposed exceptions. Any other?
4. **Which chapters are canonical**: the network scope's nineteen (proposed), against `LORE.md`'s three (Dalab, Iziz, Locus)?
   Should Pylon, Hook or Mantis have one?
5. **Voth**: the stormed chapterhouse as a burnt shell in Voth (the place the radio was lost), or nothing above ground?
6. **The sizes that disagree**: Jimjam's CH_G houses 6 monks, the network scope 45; the Singing Gjár is "a small house" in the
   lore and about 350 in `openworld/oidong-highrift`; White Gills was "two or three", then fifteen (the later ruling is kept).
   And `HM-12` is given twice (Kautoa, and an Urverkstad alpine chapterhouse in `settlements/ALL-BUILDS-REBUILD-PLAN.md`).
7. **Which first after Iziz**: Jimjam (you named it) and Yuni are proposed as the next two.

**The owner's answers (2026-12-07): "I agree ... all other decisions, commence build".** So, as proposed: (1) the Order's blue in
mosaic and glass, saffron in cloth, terracotta cones; (2) banco, toron and the Sankore spire are Yuni's, worn where Yuni's earth is
the host's; (3) Kautoa's spire roof and Roketstad's slate are the cone's two exceptions; (4) the network scope's nineteen houses
are the canonical chapters; (5) the stormed Voth chapterhouse stands as a burnt shell; (6) the later and larger rulings stand:
White Gills fifteen, Jimjam forty-five (CH_G's six cells to be enlarged), the Singing Gjár as the High Rift's house; (7) Iziz
first, then Jimjam and Yuni. And: **Qiblai has no Order chapterhouse, only the Geomancers'** (the owner, 2026-12-07: "Don't get
them confused"): the oilfield mission's Order chapter house is removed (`settlements/qiblai/targets/city/89zr-qc-oil-site.js`);
the saffron spoke's monastery is the Order's seat on the Prismatic Council, not a chapterhouse.

## 6. As built (2026-12-07)

- **C0** `core/hall/60-core-hall-chapter.js`: `KHALL.chapter`, `KHALL.CHAPTERS` (the nineteen, plus Porta Marr, Dilihan and the Locus
  desk as their own records); a node that is not a chapterhouse of the common form is refused (Qiblai's spoke among them).
- **C1** `core/hall/70-core-hall-chapter-plan.js`: the frame `chapter`. The court grows until the rooms fit; the rooms are dealt
  round its four ranges; a regional chapter's workshop and mule stable stand in the ward across a lane.
- **C2** `kits/iziz-vernacular/extra/87hc-vnc-chapter-draw.js` (`vncDraw`) and Iziz's chapter on the Iziz Vernacular's halls page
  (`vern_hall_chapter`, solid, ground cut, upper cut; the tower in Iziz's dress). Tests: `node core/hall/test-hall-chapter.js`
  (every node and 477 headcounts set out, laid out and lit); `verify.py dist/iziz-vernacular-halls.html --assert` (`chapterhouses`).

Since: the Order's furniture (2026-12-07, after the Oidong pieces came into the catalog): every chapter is laid with
`KHALL.ORDER_PIECES` (the Oidong copying bench, two scribes a bench; the radio console in the whisper cell) over its host's pieces, and
each page that shows a chapter bundles the `oidong` culture. `vncDraw` also takes `D.drum` (the drum's items in the host's material:
Dilihan's is ochre brick).

Not yet: the round windows' relief rings are flat rings; the galleries' arches are straight-headed piers under a band, not parabolic;
Roketstad's chapter (HM-15) is `hl_rep_hall_chapter` on the Republic's halls page (`vncDraw`'s `cone` option gives it
slate); Dilihan's (HM-13b) is `dil_hall_chapter` on its own halls page (`kits/dilihan` `build.py --halls`), taking `vncDraw`'s two
new hooks, `D.pool` (the turquoise impluvium) and `D.court` (shade sails, zeer jars, the jali parapet); Dalab's (HM-17, the regional chapter) is `dalab_hall_chapter` on Dalab's set page (`kits/dalab/extra/87hr`, `87hs`; `vncDraw`'s
`D.pylon` gives it andesite pylons; no red and no teal; its old `dalab_chapterhouse` stays until C5); the rest of C2 on this layer is done. Nothing is placed in a town (C5).

### C3-C4 as built (2026-12-07, the owner: "do yuni engine chapters and other remaining chapters")

Every chapter the table marks to be built is drawn now, each on a page of its host's (whole, cut at the ground, cut at the upper
storey), each verified with `--assert` and the halls' checks in their chapters mode (`kits/iziz-vernacular/hall_verify.py`).

- **The engine-neutral drawer**: `core/hall/80-core-hall-chapter-draw.js` (`KHALL.drawChapter`, `KHALL.chapterFoot`; `[G data]`)
  draws the Order's chapter through an adapter, so one drawing serves every engine; adapters `core/hall/host/90` (core/engine,
  `hceDraw`), `core/hall/host/91` (the catalog's asset engine, `hccDraw`) and `kits/yuni/extra/59w` (the Yuni engine and Locus's
  fork, `ychDraw`). Its hooks beyond vncDraw's: `drumRoof`, `noTower`, `noBand`, `noGlyphs`, `storey`, `galMat`/`galCol`. Test
  `node core/hall/test-hall-chapter-draw.js`.
- **On the Vernacular layer (vncDraw)**: Verge (HM-09: Yuni earth on a terrace below a laterite scarp, `settlements/verge`
  `build.py --chapter`), Blakhed (HM-18: rubble, slab roofs, a wind-break forecourt, the ice store, `settlements/blakhed
  --chapter`), Jimjam (HM-13: banded brick, a cobalt course, a jharokha, the clustered-chimney tower, on the Jimjam kit page beside
  the older `jj_order_chapterhouse`), Ys (HM-17b: shell vaults with lipped round windows, a conch drum, nacre pylons, a scallop fan,
  the tide pool, the urchin spire, on Ys's kit page) and Porta Marr (HM-11b: ochre lime, barrel tile, cantera, iron galleries, a
  merchant's watch tower with the signal mast, `kits/marr` target halls).
- **On the Yuni engine (C3)**: Yuni (HM-08, the original) and Ostrukh (HM-07) on `kits/yuni` `--chapters`; Locus's cell (HM-08b,
  on piles, tin spire) on `kits/locus` `--chapters`.
- **On core/engine (C4)**: Kautoa (HM-12, on piles, bamboo and thatch, the Sumba spire as the drum's roof and mast, carved posts)
  on `kits/islanders` `--chapters`; Lux (HM-16, muted: no tower, no band, no glyphs, Eternian stone and grey tile, beside the
  unchanged `et_historians_house`) on `kits/eternian` `--chapters`.
- **On the catalog's asset engine**: Silkhead (HM-14, the regional house: stone and cedar framing, a palisaded court, the timber
  watch tower, the press house and the expedition yard) on `kits/korona` `--chapters` (the Korona kit's Silkhead set is the kit
  the table said was owed).
- **The Order's lantern** stood at 0.62 of the cone's height, where the cone is wider than the lantern: it now stands where the
  cone has narrowed inside its posts (both drawers).

Questions for the owner: Blakhed's cone is drawn in grey stone slabs (the table's row) although question 3's answer named only
Kautoa and Roketstad as exceptions; Jimjam's table row asked for a slate ribbed cone and it was kept terracotta for the same answer.
Not done: none is placed in its town (C5); Lux's chapter stands beside its existing house rather than round it (core/hall has no
frame that reuses an existing building); Verge's two terraces and the cataract, Ostrukh's Xanadu terraces, and each host's other
gaps are in its KNOWN_ISSUES.md.
