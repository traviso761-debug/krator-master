# Qiblai's eight grand chapels (proposed and begun 2026-12-07)

**Status (2026-12-07): G0, G1 and G2 are built, on the temples page.** The owner answered section 8 the same day ("1. clergy
ring 2. all good 4. yes 5. yes, build them"), then changed one: "make the History Monks Order's into a library of the Open
Record", and "players will be able to read a book of lore at each shelf"; and of the first shots, "those look a bit too
shiny".

| | |
|---|---|
| Built | the `great` tier and the `court` plan in the record (`kits/xanadu/extra/88w`); the eight as fixed records, `XGRAND` and `XTEMPLE.grand(order)` (`88wc`, ids `qb_grand_<order>`); the tier's hall layers and the eight showpieces, counted (`88wb`); the Library's shelves and their books (`88wab`, `XLORE`); the Qiblai grammar in the drawer (`88xb` through the Qiblai kit's helpers, read in place); the def `xa_temple_grand` and three rows on `kits/xanadu/dist/xanadu-temples.html` (the chapels, their halls closed, their halls open). Tests: `kits/xanadu/tests/test-temple.js`, `test-temple-hall.js`; the page's `verify.py --assert` |
| Where they are drawn | on Xanadu's temples page, not the Qiblai kit's sheet: the generator lives in the Xanadu kit and the temples page is its page. Step G2's "on the Qiblai kit's sheet" is dropped |
| Lit, and in Godot | the owner, 2026-12-07: "now give me fully operational godot lighting on all of these". Section 10: every lamp, wheel, wall of lamps, shaft and beacon as a record (`88wd`, `XTEMPLE.lights`), and the eight standing lit in Godot (`godot/grand_chapels.tscn`), run from the sky's clock |
| Not built | G3: the chapels' own walls are still solid, and each hall is drawn beside its chapel, not inside it (in Godot too: the halls stand 120 m behind their chapels). G4: the eight lots in the clergy ring of `settlements/qiblai`. The gate hall with the four kings, the inner kora's wheels on the sanctum wall and the sacristy are in section 4's list and not yet in the layout |
| Stand-ins | every venerated piece and the five showpiece props are simple shapes until the fifteen models are made (section 6) |
| The matte ruling | Qiblai's walls are a matt wash (`XT_MATTE`), its flat roofs an open earth deck behind the parapet (`xtFlatRoof`), the Orders' colours pulled a little toward earth, the columns lacquer in the Order's colour banded in gilt; lacquer furniture is a satin (roughness .5), gilt .32 |

The proposal follows as written, with the owner's answers marked.

The owner asked (2026-12-07), after the modular temples' first halls: "give me a proposal for a grand chapel for each order
furnished along these lines, to be featured in Qiblai", and ruled the same day: "qiblai will not have domes but other
settlements can", and of the Orders' temples so far (what each venerates, its usual shape, its room, its tile): "i like
your choices so far".

Nothing here is built. It says what a grand chapel is, where the eight could stand, what each one is, what has to be made
for them, and the steps (G0-G5). Section 8 has the questions whose answers change the design. **[owner]** is on record
(`LORE.md` 6.13, the rulings above); everything else is proposed.

## 1. What a grand chapel is

The generator (`kits/xanadu/PLAN-MODULAR-TEMPLES.md`, `XTEMPLE`) makes the ordinary temples of the Sultanate's towns and
estate villages in two tiers. The owner left a third for later: "a bigger version to make fancy temples". The grand
chapels are that tier, used eight times.

- **One a great Order, in the holy city.** Where a pilgrim who is not of the Order comes before what the Order venerates.
  The monastery beside it is cloistered; its assembly hall (the `dukhang`, `qb_ix_assembly`) is the monks' own, benches
  facing an aisle. The grand chapel faces the street.
- **A landmark, and still a record.** Each is the generator's own record, fixed: a seed, a plan, and a short list of edits
  by slot id (`XGRAND[order]`), kept as data. So it is checked by the same rules as every temple, drawn by the same drawer,
  laid out by the same hall, and it never changes when a menu's weights do. The edits are what make it grand and its own.
- **Furnished along the lines of the halls drawn so far**, with the dial at its top: every layer of the sanctum filled, a
  throne of five steps, the Wheel over it, the honey and milk altars, and one thing the visitor remembers (section 4).

## 2. What Qiblai asks of them

Qiblai is drawn in the Xanadu kit's vassal kit (`kits/qiblai/README.md`, "The style"), and a grand chapel keeps its rules:

- **No domes** [owner]. The two Orders whose town temples are domed (the Iridescent, the Azure Dream) need a Qiblai form of
  their own: section 4 gives each one.
- **The crisp cube**: every volume a box with a light batter (the top 98 % of the base), a string course at each floor,
  flat parapet roofs stacked in terraces. No plumb tiled boxes, no minarets: **prayer wheels instead of minarets**.
- **The window grid**: black trapezoid windows in strict rows and columns.
- **The gilt crown**: a gilt pavilion roof with the eight-spoked wheel and the two deer, victory banners at the corners.
  Every grand chapel carries one over its sanctum: the generator's invariant (the crown on the sanctum) is Qiblai's own.
- **The colour is the Order's** [owner, 2026-11-15: the clergy ring "in eight sectors", "clearly defined areas of each
  color"]: the walls in the Order's colour, its trim and band, as its monastery.
- **The script**: the Song's lines in the real Xanadui syllabary (`QSCRIPT`) where the town temples have a tile inscription.

So the drawer needs a second grammar: the same record drawn through the Qiblai kit's helpers (`qnCube`, `qnStack`,
`qnWins`, `qnRoof`, `qnCrown`, `qnDrums`) in place of Xanadu's. That is step G2, and it also gives Qiblai its own ordinary
chapels for nothing.

**Height.** Each stands lower than the Rainbow Temple and is the tallest thing in its own sector. Proposed: the crown's tip
between 24 and 32 m, the two towers (crimson, gold) at the top of that; the figure is checked against the Temple Mountain's
at G0.

## 3. Where they stand

Three places would do. I recommend the first.

1. **In the clergy ring, each in its Order's sector, on the block beside its monastery, its door on the kora.** The ring
   is already cut into eight sectors by colour, and the blocks beside each monastery hold colleges, granaries and gardens
   in that colour. One of them gives up a lot of about 30 x 60 m. A pilgrim walking the kora three times passes eight
   chapels in the wheel's order, each door open onto the circuit: the rainbow walked. The four axial spokes' gate markets
   and avenues (ring 2) are untouched.
2. **Inside each monastery's court**, in place of "the spoke's own thing". It keeps the city plan as it is, but the court
   is about 38 m square with a 24 m hall in it already: a chapel there is a town temple's size, not a grand one, and it is
   behind the gate.
3. **On the kora's outer side** (ring 2), among the hostels and guild halls. The lots are there, but the chapel then stands
   outside its Order's own colour, and the axial four must stand beside a gate market.

Whichever is chosen, the site step adds eight lots to the city's plan (`KCITY.squares`' site records, by spoke) and
`settlements/qiblai/verify.py` gains what it has for the monasteries: each chapel's bearing from the great temple within
10 degrees of its spoke's, no lot overlapping, its door on a street.

## 4. The eight

Common to all eight: a gate hall with the four guardian kings and prayer wheels in the passage (the kit's
`qb_ix_gatehall`), a nave of 150 to 300 counted seats under two rows of great columns, a sanctum with an **inner kora**
(an ambulatory 1.8 m wide round the throne, wheels on its outer wall), the Order's room at its grand size, a sacristy, and
a gallery over the nave's door with **the Prismarch's seat** (the catalog's lotus-carved spoke-throne) for the days the
abbot attends. The names are proposed.

| Spoke | Chapel (proposed name) | The Order's own form in Qiblai | What the visitor remembers |
|---|---|---|---|
| 0 crimson, the Flashing Eye | **the Chapel of the Open Eye** | a watchtower: the sanctum under a shaft of six storeys, a lookout gallery under the gilt crown, the tallest of the eight | a shaft of daylight down the tower from a slot in the gallery: at noon it strikes the Eye's crystal and the lens flashes across the nave. The watch room above holds the great map table of the Rift, every Lizardman camp pinned |
| 1 saffron, the History Monks | **the Library of the Open Record** [owner, 2026-12-07] | the Order's Longsong touches [owner]: the parabolic gate between blue-banded pylons, the toron spire over the crown, two drum halls flanking the nave | a library, not a chapel: the Open Record lies open on the throne's lectern, the nave's seats are reading desks, and both walls of the nave and of the sanctum are shelves of scripture boxes, floor to ceiling. **A player reads a book of lore at each shelf** [owner]: every shelf bay is a record with a stable id (`qb_grand_saffron/shelf/<room>.<E or W>.<n>`), a place to stand and one book (`XLORE`: a title in the world's voice and the `LORE.md` section it opens, 38 books, the Sultanate's first); electric lanterns [owner], the only steady light in the eight. In the towns the History Monks still keep the sealed Record |
| 2 gold, the Beacon | **the Chapel of the Unfailing Lamp** | a tower with a lamp room for its crown, lit at night: the city's own beacon | **the wall of lamps**: every butter lamp in the nave stands in tiers up both walls and is lit from the one flame on the throne. Proposed count: 365, one a day of the year; on the Double Dark all but the Lamp are put out |
| 3 green, Viridian Thought | **the Chapel of the First Leaf** | low and wide round a court: the gate hall, then a cloister of tea terraces open to the sky, then the nave (the generator's `court` plan, which waited for this tier) | the Mother Bush under a light well, a thread of water running from its tub down the nave's axis to the court; tea is poured for whoever sits: a hearth and kettles in the nave itself |
| 4 turquoise, the Iridescent Order | **the Chapel of Broken Light** | no dome, so **the Light Wall** (its house's name [owner]): the nave's whole south wall a grid of coloured glass in the kit's strict window rows, storey over storey | the Prism on the throne where the wall's light crosses: bands of colour lie across the floor and move through the day. The lens room opens off the nave, its wheel turning |
| 5 blue, the Azure Dream | **the Chapel of the Sleeper** | no dome, so long and low: one tall storey, a lotus tank the length of the forecourt, the sanctum's crown the only height | the Hall of Dreaming in little [owner: the cots, the honey, milk and blue lotus]: the nave's seats are cots, 64 in eight turnings, and the wheels along its walls are bound in blue cloth, stilled [owner: "its prayer wheels stop at night"]. The Sleeper lies on the throne in a ring of water |
| 6 violet, the Violet Storm | **the Chapel of the Unstrung Bow** | a fortress: the hall on a lower tier, a flight up its front, square bastions at the corners, a crenel for a parapet | **the wall of bows**: a rack down each wall of the nave, one unstrung bow hung for every sworn member of the Order (about 600 [owner], counted), the great Bow over the throne. The practice hall under the terrace, its floor bare |
| 7 white, the White Lily | **the Chapel of the Lily** | white on white, a court with a spring: the Order's monastery beside it is the city's hospital [owner] | the Lily in its basin fed by running water, and seven smaller basins down the nave, for the seven nights the Order sends its sick to sleep at Grēṭ-Āil (`LORE.md` 6.13); the side aisles are a ward, beds in place of the outer seats, the dispensary's cabinets at the door |

In the wall behind each throne: the Order's tile, as chosen (crimson the roundel mosaic, saffron and white pietra dura, gold
the gilt brocade, green the leaf tile, turquoise zellige, blue the blue tile, violet haft-rangi), until the tintable temple
tile and the Damsel's mural arrive (`core/materials/PROMPTS-NEEDED.md` section 96).

## 5. Furnishing: what the grand tier adds to the halls

The hall's layout (`XTEMPLE.hall`) carries over. The grand tier adds layers, each a slot with its rules, and each counted
where it holds people or things:

| Layer | What | Rule |
|---|---|---|
| the inner kora | the ambulatory round the throne, prayer wheels on its outer wall | 1.8 m clear all the way round; a walk floor |
| the throne | five steps | at most a quarter of the room's height (the sanctums are 11-14 m) |
| eight great columns | in the sanctum, in the Order's wrap | the sanctum 7 m deep before the dais (the town tier's rule, which kept eight out) |
| the gallery | over the nave's door: the Prismarch's seat, a rail, a stair | reached from the gate hall |
| the gate hall | the four guardian kings, wheels | the kit's own room |
| the showpiece | one of the eight in section 4 | counted: lamps, bows, cots, boxes, basins |
| the seats | cushions in the nave, as now | exactly `seats(T)`; cots and ward beds are seats and are counted the same way |

Gloss, as the owner asked of the halls: lacquer a satin, gilt soft, glazed tile glossy, wool and plaster matt; each new
texture is wired with the roughness its prompt names.

## 6. What has to be made

- **Models (Meshy), fifteen.** The seven things venerated that the catalog lacks (prompts in
  `kits/xanadu/PLAN-MODULAR-TEMPLES.md`): they are the eye of every one of these halls, and the stand-ins will not do here.
  Three banners (Viridian Thought, the Azure Dream, the White Lily). Five showpiece pieces: a tiered lamp stand, a scripture
  box, a bow rack with an unstrung bow, a reading stand (the cot it replaces is in the catalog: `xanadu_common_dream_cot`),
  a lily basin. The eight prompts not in the temples' plan are in section 9. **Approved [owner: "yes, build them"]; not yet
  generated:** the session that built the chapels had no Meshy connection.
- **Textures.** Section 95's seven, and proposed: eight thangka murals, one an Order, of what it venerates (the wall beside
  the throne), and the Light Wall's glass in a strict grid. Prompts on approval.
- **In the catalog already:** the Prismarch's spoke-throne, the spoke banners, the kora wheel rows, the seven offering
  bowls, the altars, lamps and prayer wheels the halls use now.

## 7. Steps

| Step | What | Done when |
|---|---|---|
| G0 | the `great` tier in the record (its sizes, the ambulatory, eight columns, five steps, the gallery, the `court` plan); the eight fixed records (`XGRAND`) as seeds and edits; the height checked against the Temple Mountain | the node test passes; each of the eight keeps every rule; the owner reads eight text plans |
| G1 | the hall's layout for the tier, and the eight showpieces as counted layers | the hall test passes; counts are the lore's |
| G2 | the Qiblai grammar: the record drawn through the Qiblai kit's helpers; `qb_grand_chapel` (`o.v` the spoke) on the Qiblai kit's sheet | eight chapels on the sheet, the kit's overlap and coverage checks pass; the owner looks at eight shots |
| G3 | hollow: the hall inside the chapel's own walls, the doors open, the side rooms furnished (the rest of the temples' T3, done here first because these are entered) | a walk from the street door to the throne in each |
| G4 | the eight lots in `settlements/qiblai`, the chapels placed, the life (pilgrims on the kora, monks at each door) | the city verifies with them; the bearing and overlap checks pass |
| G5 | Godot protos | the same eight in Godot |

G0 and G1 are data and touch no built page. G2 rebuilds the Qiblai kit's page; G4 rebuilds the city.

## 8. Questions for the owner

1. **Where** (section 3): the clergy ring beside each monastery with the door on the kora, as recommended, or one of the
   other two? **[owner: "clergy ring"]**
2. **The eight showpieces** (section 4): which are wrong? And the counts: 365 lamps, 600 bows, 64 cots, seven basins.
   **[owner: "all good"; then the History Monks' became the Library of the Open Record]**
3. **The names** of the eight chapels: keep, change, or leave them unnamed? **[not answered: the proposed names stand,
   the saffron one is the owner's]**
4. **Are they open to pilgrims?** I have assumed so, which is what sets them apart from each monastery's own assembly hall.
   If they are the Orders' private halls, the gate halls close and the seats are monks' benches. **[owner: "yes"]**
5. **The models**: fifteen through Meshy is the proposal's cost. Fewer, with stand-ins for the showpieces, is possible; the
   seven things venerated are the ones that matter. **[owner: "yes, build them"]**

## 9. The eight model prompts the temples' plan does not hold

For Meshy (or Tripo), each one object on a plain ground, game-ready, PBR, about 1K textures; the size is the bounding box
the layout gives it. The seven things venerated are in `kits/xanadu/PLAN-MODULAR-TEMPLES.md`.

| Piece | Size (w x d x h, m) | Prompt |
|---|---|---|
| Viridian Thought's banner | 0.9 x 0.1 x 3.2 | A tall narrow Tibetan temple banner hanging from a short carved wooden bar, deep green silk brocade with a gilt tea-leaf sprig embroidered at the centre, three valances of yellow, red and blue silk at the top, a fringe of green tassels, matt silk, no text |
| the Azure Dream's banner | 0.9 x 0.1 x 3.2 | The same banner in deep azure blue silk, a closed blue lotus bud embroidered in silver at the centre, a border of small silver stars, blue tassels, matt silk, no text |
| the White Lily's banner | 0.9 x 0.1 x 3.2 | The same banner in white silk with a thin crimson border, a white lily with six petals embroidered in pale gold at the centre, white tassels, matt silk, no text |
| the tiered lamp stand | 2.4 x 0.5 x 2.2 | A stepped wooden stand of five tiers against a wall, red lacquer worn at the edges, each tier a row of small brass butter lamps with a pooled yellow fat and a wick, drips of butter down the steps, satin lacquer, soft brass |
| the scripture box | 0.7 x 0.3 x 0.25 | A Tibetan scripture box: a long flat bundle of loose leaves between two carved wooden boards, wrapped in saffron cloth and tied with a blue cord, a small brocade label flap at one end, matt cloth, dark oiled wood |
| the bow rack | 2.4 x 0.35 x 2.2 | A wall rack of dark timber holding ten unstrung recurve composite bows hung vertically side by side, horn and sinew limbs, violet silk wrapped at each grip, a small wooden name tag under each, no arrows, no strings |
| the reading stand | 0.9 x 0.5 x 0.45 | A low Tibetan reading desk for a monk seated on the floor, painted wood in saffron and red with gilt lotus panels on its front, a sloped top holding an open loose-leaf book and its cloth cover, a small electric lamp with a brass shade at one corner |
| the lily basin | 1.1 x 1.1 x 0.8 | A round white marble basin on a short fluted foot, water to the rim, three white water lilies with their pads floating, a thin band of crimson inlay round the rim, polished stone, still water |

## 10. Lighting, and the eight in Godot (2026-12-07)

**The lights are records** (`kits/xanadu/extra/88wd-xt-temple-lights.js`, `[G data]`): `XTEMPLE.lights(T)` gives every light of a
temple's hall and of its outside from the hall's own layout, so the page and Godot light the same hall. A light says what
it burns in (a catalog piece or a layout item: nothing shines without one), what burns (butter, oil, azure, a hearth,
electric; the sun, the sky), its power in lamps, its reach, how it flickers, and when: always (a lamp), by day (daylight
let in), at noon, or by night (the outside). `XTEMPLE.lightFaults` are the rules, and they changed the layout:

| Rule | What it made |
|---|---|
| every seat is within reach of a lamp that always burns | a third of ordinary temples failed: two lamp trees at the sanctum's end left the far seats dark. Now a great nave has a lamp on a bracket on every column (`collamp`), a small nave lamps hung from its beams, in two rows where it is wide (`hanglamp`) |
| the throne has light on it | every throne has two lamps on its first step (`altarlamp`); a sanctum lit by daylight alone has lamp trees by the dais |
| electric light only where the record wires it | the History Monks' and the Beacon's alone |
| a room's caps | at most 96 lights a hall and four casting shadows |
| the wall of lamps shows its count | 365 flames, and a pool of light every 3 m of wall standing for them |

| Chapel | Its own light |
|---|---|
| the Flashing Eye | the shaft of daylight down the tower onto the Eye, by day; at noon the lens throws it down the nave (the flash, an hour either side of noon) |
| the Library of the Open Record | an electric lamp at every reading stand, one a shelf (28); an electric wheel and chandelier |
| the Beacon | the 365 lamps; the first lamp on the throne; by night the lamp room's beacon and its beam turning over the city (16 s a turn) |
| Viridian Thought | the light well over the Mother Bush, by day; the tea hearth |
| the Iridescent Order | the Light Wall: seven bands of colour across the floor by day, lying further the lower the sun and creeping along through the day; by night the hall's lamps through the glass, outside |
| the Azure Dream | the sleepers' lamps: azure, and low |
| the Violet Storm, the White Lily | butter lamps: rings, column lamps, racks |

Outside, by night: a lantern on a bracket either side of every street door (drawn by the chapel's drawer where the
record's porch lights burn, `XTEMPLE.porchLamps`), a lantern crown's glow, the windows.

**In Godot** (`godot/grand_chapels.tscn`): the eight in a row, their halls 120 m behind them, from three exports:

    python3 kits/xanadu/tools/godot_chapels.py --packs

| File | What |
|---|---|
| `godot/data/qiblai/chapels/kits/xanadu-temples.glb` | the kit pack `xanadu-temples` (`tools/kit_pack.py`; `kits/xanadu/kit_bundle.py` `temples=True`): `xa_temple_grand` and `xa_temple_grand_hall`, a variant a spoke |
| `godot/data/qiblai/chapels/props/catalog-props.glb` | the 18 catalog pieces the halls take (`tools/vehicles_pack.py --only`) |
| `godot/data/qiblai/chapels/chapels.json` | each chapel's rooms, pieces (at the catalog's own mounting heights), lights, flames and shelves |
| `godot/krator/temple_lights.gd` | `KratorTempleLights`: a record's lights as OmniLight3D and SpotLight3D, its flames as glowing points, run by the sun's height and the hour; a building's lights fade as one with distance |
| `godot/qiblai/qb_grand_chapels.gd` | the scene's builder: a hall's inside faces and furniture on the indoor layer under the interior shader (no sun, no sky), its walls, columns and furniture as colliders; the Library's shelf under the reader (`shelf_near`) |
| `godot/tests/qiblai/grand_chapels_lighting_test.gd` | headless: every light a node; day, noon and night; the beacon turns; a walker in by the door and stopped by a wall and a column |

The sun and the sky's ambient light reach layer 1 only; indoor lights shine on the indoor layer only, so a lamp without a
shadow does not light the street through a wall. A record's `bounce` (a room's light off its own walls) is not drawn in
Godot: the interior shader's room ambience stands for it.

Not done: the shots here were rendered on a software Vulkan driver (llvmpipe), not on the owner's GPU; a piece's spoke
variant (the spoke banner's colour, the Prismarch's seat) is not in the props pack, which holds variant 0 of each; the
page (`dist/xanadu-temples.html`) does not yet light its halls from the records.

## 11. The Order's own houses: the Grand Library of Longsong and the Singing Gjár's chapterhouse (2026-12-07)

The owner, 2026-12-07: "build 1. a new Grand Library building for the order at Longsong and 2 a combination temple and
field chapterhouse for singing gjar". Both are the same record in **the Order's own grammar** (`site: 'order'`), fixed as the
eight chapels are (`kits/xanadu/extra/88we-xt-order-houses.js`: `XHOUSE`, `XTEMPLE.orderHouse(key)`).

**The grammar** [owner, `LORE.md` 6.15: Longsong is "in the Xanadu style with the chapterhouses' own forms (drum halls under
tile cones, the parabolic gate, the toron spire, the Order's blue)"; "stone and lime only"]: the Qiblai kit's crisp battered
cubes, whitewashed, on a granite plinth; the Order's saffron kept for the inside and the top storey, its blue for the bands
and the cones; the parabolic gate between banded pylons; drum halls at the corners. It never takes a dome, a pishtaq, a
minaret, a chhatri, a bastion or a beacon (a rule, "the Order's grammar"), and the wheel and deer is Qiblai's alone.

| | The Grand Library of Longsong (`library`, id `ls_grand_library`) | The Singing Gjár's temple and field chapterhouse (`gjar`, id `gj_chapterhouse`) |
|---|---|---|
| Massing | a tower: five storeys of stacks over the room of the Open Record, under a blue tile cone, 35.6 m to its tip; the reading hall before it; two drum halls; the parabolic gate | a court house: the gate hall, a court between two ranges, the temple at its head, a lookout lantern over the sanctum, 19 m; two drum halls |
| The hall | a **galleried reading hall**: shelves down both walls on two levels, a walk 1.3 m wide on brackets at 3.65 m, a flight up to it at each wall, joined at the door gallery; 81 reading desks; shelves down the sanctum's walls round the Open Record | 231 seats before the Record, sealed on its throne; in the east wall **eight listening horns**, one trained on each of the gjár's eight fissures [owner's biome: `biomes/highrift/PLAN.md` station 5], a watch desk and its log before each |
| Lore | **36 shelves, each a book of lore** (`XLORE`), 12 of them on the gallery, read standing on the walk; 960 boxes | none: a field house |
| Light | electric [owner: the Order has it]: a lamp at every shelf on both levels, the chandelier, the wheel | butter lamps, and a lamp at each watch desk; the lookout lit by night |
| Rooms (`XTEMPLE.orderRooms`) | the reading hall, the room of the Open Record, the stacks, the binders' room, the porter | the temple, the watch, the lookout, the chapter room and field archive (west range), the watch's cells and refectory (east range), the gate hall (porter, stores, field office) |

Proposed, not on record: the horns and their count as the form the Order's watch takes [owner: "monks keep watch on its
singing crystal fissures"], the ranges' uses, the gallery, and that the Grand Library holds the Open Record (a library's
Record lies open; the chapterhouse keeps it sealed, as the towns do).

Built: the records and their rules (`tests/test-temple.js`), the halls' layouts with the gallery and the horns
(`tests/test-temple-hall.js`), their lights (`tests/test-temple-lights.js`), the row "Houses of the Order" on
`dist/xanadu-temples.html` (the defs `xa_order_house`, `xa_order_house_hall`, a variant a house), and both in Godot beside
the eight (`godot/grand_chapels.tscn`: the gallery is walked, its upper shelves read).

Not built, and the owner's to say:

1. **Where the Grand Library stands at Longsong.** `settlements/longsong`'s plan (30 buildings, `src/40-ls-plan.js`) does
   not hold it, and its page is not rebuilt. **[owner, 2026-12-07: it "replaces white palace's"]**: the White Palace's
   library moves into it (the plan's `library` place, STUDY_IN, 700; the White Palace's record names the library among its
   rooms); the Red Palace keeps the Great Archive and the depths the Sealed Library. **[owner, 2026-12-07: it stands in the
   "lower ward", and the White Palace's emptied room becomes "the Order's own archives"]**.

   **The plot** (searched against every rectangle of the plan: the ward's buildings, the avenue and its wheel rows, the
   pilgrims' square, the raked court, the drill ground, the gardens, the terraces' steps): one place in the lower ward
   takes it whole, **x -81.5, z -175 on the lowest terrace (y -7.5), 57 x 36 m, its door east onto the avenue**, 5 m clear
   all round, west of the pilgrims' square and beside the paper mill and the printing house. The Order's paper, press and
   library then stand together.

   **What placing it touches in `settlements/longsong`** (not done; the page is one of the published ones):

   | File | Change |
   |---|---|
   | `build.py` | the Xanadu kit bundle with `temples=True` (the page already carries `XAK` for its villages) |
   | `src/40-ls-plan.js` | a building record `grand-library` on the plot; the `library` place (STUDY_IN) moved to it |
   | a new draw fragment | `XAK.proto('xa_order_house', 0)` flattened and set on the plot, as `85h` sets the villages' houses; its hall drawn inside or beside it |
   | `src/40c-ls-rooms.js` | the White Palace's reading rooms and closed stacks renamed and re-roled as the Order's own archives (`ls-library` to `ls-stacks`) |
   | `src/40d-ls-sim.js` | the `library` place reads the White Palace's and the Red Palace's `ls-library` rooms: it must read the new building |
   | `interiors-bake.json`, the page, its checks, `ROOMS.md`, `BLUEPRINT.md` | re-baked, rebuilt and verified |

   **A number that does not fit, and is the owner's to settle:** Longsong's plan sends up to **700** to study in its
   library (the `library` place's cap); the Grand Library as built seats **81** at its reading desks. Either the building
   grows (a longer reading hall, a second floor of desks on the gallery, reading rooms in the stack tower), or the 700
   stays split and only the public reading moves here while the Order's scholars keep rooms in the palaces.

   **[owner, 2026-12-07: "split the 700"]**. Longsong's people are 600 monks whose work is study and 50 lay scholars
   (`src/40-ls-plan.js`, the people's roles): the `library` place and its cap of 700 stay in the White and Red Palaces,
   renamed the Order's own archives and scriptorium, for the monks; the lay scholars' study (`scholar`: STUDY_IN) moves to
   a new place in the Grand Library, cap 81, its reading desks, which also takes pilgrims and caravan clerks who come to
   read. (An earlier note of mine to the owner said "400 lay scholars": the plan counts 50.) Recorded as stage P7 in
   `settlements/longsong/PLAN.md`.
2. **The Gjár's house** is 350 monks [owner's site list]; this building is its temple and chapter, not its dormitories.
   It is not yet placed on `openworld/oidong-highrift`'s site, and its ranges and gate hall are solid, as every temple's
   side rooms are.
3. The Order's sigil (a wheel of eight spokes round an hourglass) over the gate is not drawn.

## 12. The Orders' cult images (2026-12-07)

Each grand chapel seats its Order's statue (`settlements/xanadu/statues/STATUES.md`) on the throne, behind what the Order
venerates (`kits/xanadu/PLAN-MODULAR-TEMPLES.md` section 10c), on the temples page and in Godot (`godot/data/qiblai/chapels/kits/`,
the hall's GLB: the statue painted stone with its gilt). The Grand Library and the Gjar chapterhouse seat the History Monks'.
