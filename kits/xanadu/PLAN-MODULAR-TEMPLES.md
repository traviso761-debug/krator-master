# Xanadu modular temples: a proposal (2026-12-07)

The owner asked (2026-12-07), with twenty reference pictures: "can we explore a modular temple generator for xanadu based
on the modular houses. make me a proposal for a script that will generate a building with variable massing, influenced by
the pictures here, designate a main shrine room with a lavish, procedurally furnished interior, and add a nave and one or
two rooms intended for temple affairs, meditation, etc. we can develop a version of these for each of the 8 prismatic
orders".

This says what the script is, what it draws on, how the eight Orders ride on it, and the steps (T0-T6). What is the owner's
and what is this plan's guess is marked: **[owner]** is on record in `LORE.md` 6.13 or ruled below, **[proposed]** is mine.

**The owner's rulings (2026-12-07), and what they changed.**

1. *Whose temples:* "ordinary temples in the towns and estate villages. we can maybe do a bigger version to make fancy temples
   later." Two tiers are built, `chapel` and `temple`. The `great` tier and the `court` plan that needed it wait for that
   bigger version; Qiblai's eight great monasteries stay as they are.
2. *Domes:* "qiblai will not have domes but other settlements can" (2026-12-07, settling the earlier "domes only on small
   one-story shrines"). With `site: 'qiblai'` no temple of any tier is domed (`DOMES.qiblai` is empty); elsewhere a chapel or
   a town temple may be. The domed plan is one storey in every mass.
3. *What is on the throne:* "each venerates something appropriate and thematic to their name and role." Section 6 proposes
   the eight; with no Order the throne carries the Damsel's image, the Wheel or the dulcimer shrine.
4. *How far an Order bends the massing:* "strong but not absolute predisposition." An Order's first choice takes 70% of a
   menu (`XORDER.LEAN`); every Order can still draw every plan.

**Status: T0, T1 and T2 are done, and T3's halls** (the record, the Orders as data, the tests, the text tool; the drawer and
every part; a page of their own, `dist/xanadu-temples.html`; each temple's nave and sanctum laid out as data and drawn
furnished as a hall on its own). The temples' own walls are still solid: marrying the furnished hall into them is what is
left of T3. Section 10. **Opt-in hollow masses (2026-12-14):** `extra/88xd-xt-temple-hollow.js` (`xtDrawHollow(T, o)`,
`XT_HOLLOW.item`) draws the tower plan's shaft, nave and gate hall as 69e hollow bodies round rooms the interiors kit plans; a page takes it
only by listing it (the Black Ninth's `--bandits` page alone so far) and a builder only by calling it, so no other page moves. The other
plans, the three room kinds and `auditTemple` are still T3's.

## 1. The script in one line

```js
const T = XTEMPLE.temple({ id, world, seed, tier: 'chapel'|'temple', order: 'crimson'|...|'white'|null, site: 'town'|'qiblai' });
// -> { id, world, wealth (the tier), seed, lot, frame, style, slots, need, tris }
XTEMPLE.validate(T); XTEMPLE.edit(T, { slot, part }); XTEMPLE.edit(T, { style: 'order', value: 'blue' }); XTEMPLE.signature(T);
XTEMPLE.program(T);   // the rooms, resolved to kits/interiors kinds
XTEMPLE.shrine(T);    // the sanctum's layers, resolved: what is on the throne, the catalog pieces
XTEMPLE.heights(T); XTEMPLE.seats(T);
```

`XTEMPLE` is a spec on `core/modhouse` (`KMODHOUSE.create`), as `XMOD` is for the houses: a `[G data]` record, order-free
draws through `core/rand`, rules as plain functions, an edit as a delta by slot id, and the interior made from the same
record so the walls are hollow by construction. The engine needs no change: `E.house(o)` already hands `o` to `frameOf`,
`styleOf` and `fill` (`core/modhouse/10-core-modhouse.js:181`), so `order` and `site` reach the spec, and the engine's
`wealth` axis carries the temple's **tier**.

A temple differs from a house in three ways, and they are the new work:

1. **The frame is a composition of masses, not one block.** A house picks a frame kind and cuts its faces into bays. A temple
   picks a **plan** (how the rooms sit on the axis) and gets a list of masses, one per room or group of rooms, each with its
   own height.
2. **The rooms are named before the walls are.** The plan fixes a sanctum, a nave and one or two side rooms; the masses are
   wrapped round them. A house's program is filled into whatever the frame left.
3. **The sanctum's furniture is a composed record,** not a program handed to the placer (section 5).

**The invariant that makes it read as a temple: the crown stands over the sanctum.** The tallest mass and the richest roof
are always above the main image, so the outside says where the shrine is, and the crown's lantern lights the image from
above. Every plan below keeps it; `validate` checks it.

## 2. What the pictures give

Read as a parts list, not as buildings to copy. Numbered in the order they were sent.

| Pictures | What is taken | Where it lands |
|---|---|---|
| 4, 5, 6, 9, 12 (the white fortress with gilt band roofs, the Potala sketch, the dzongs, the cliff towers) | stepped battered tiers, a red upper block inside white, the tall central tower, gilt roofs on the highest mass only | plans `stacked`, `tower`; crown `gyaphib`; the red band |
| 11, 13 (the Bhutanese tower, the white tower with round flankers) | a tall shaft with one stacked window column, a wide eave gallery at the top, round drum towers with conical roofs, the keyhole door | plan `tower`; crown `lantern`; flanker `drum`; front `keyhole` |
| 1, 2 (crimson onion domes and minarets; the turquoise tiled domes) | a dome on a drum over a square room, four lesser domes at the corners, banded minarets, the whole skin in tile | plan `domed`; crowns `onion`, `tiledome`; flanker `minaret`; skin `tile` |
| 10 (the Hawa Mahal) | a facade that is all bays, stepping up to a crest of small domes | window family `jharokha` on every bay; crown `chhatri` |
| 3, 7, 14 (the tiled arcade, the blue and white kiosk over its pool, the garden city) | an arcaded walk, a small domed kiosk over water, mosaic paving in two colours | plan `court`; the court's `kiosk` and `pool` slots; skin `wave` |
| 8 (the prayer wheels) | a wheel row as a wall's whole dress | nave wall slot `wheels`; the porch |
| 15, 16, 17 (gilt halls: giant patterned columns, tiered throne, chandeliers) | the image on a stepped gilt throne against a painted wall, attendants flanking, two rows of great columns wrapped in pattern, a coffered or roundel ceiling, cushions in rows | the sanctum's layers (section 5) |
| 18, 19, 20 (the teal carpet of niches under a ring chandelier; the pink tile vaults and stained glass; the tiered ring lamps) | a carpet field that seats people in rows, a ring of lamps hung low under a dome, coloured light across a floor | nave `seats`, `light`, `glass` slots |

**The iconography is the Decree's, not the pictures'.** The reference halls centre on a Buddha. The Sultanate's faith has
none: its prophet is the Damsel with her dulcimer, its picture is the eight-spoked wheel, its sacraments are honey and milk,
its scripture is kept by sound alone and sung by the prayer wheels (`LORE.md` 6.13). So the composition comes from the
pictures (a gilt image on a stepped throne, a painted backdrop, flanking attendants, low rings of light, seated rows) and
the content from the faith: the Damsel's image or the Wheel on the throne, a honey altar and a milk altar before it, wheels
down the walls, inscription bands in the grammarians' sound-grid syllabary (`kits/qiblai/xanadui_script.py`) where picture
2 has calligraphy. The catalog already has most of this (section 5).

## 3. Massing: plans, masses, crowns

**Tiers** (the engine's `wealth` axis). Sizes are the outer walls; people 1.75 m, doors 2.2-3.2 m.

| Tier | Stands in | Footprint | Rooms | Triangle cap **[proposed]** |
|---|---|---|---|---|
| `chapel` | an estate village, a town ward | 9-12 x 14-18 m | sanctum, nave, 1 side room | 14k |
| `temple` | a town | 14-18 x 22-30 m | sanctum, nave, porch, 2 side rooms | 40k |
| `great` (later: the owner's "bigger version") | a city, an Order's daughter house | 24-32 x 36-52 m | sanctum with ambulatory, nave, gate hall, 2 side rooms, a court where the plan has one | 95k |

The sizes above were the proposal's. As built, the footprints the record draws are 10-17 x 11-22 m for a chapel and 14-25 x
20-40 m for a town temple; the caps are 20k and 40k until the drawer measures them (the parts' triangles are estimates).

**Plans** (drawn by tier and Order; `court` waits for the `great` tier). The entrance is on +z, the sanctum at the back.

```
 axial          tower           domed            stacked               court (great only)
 [ S ]r         [S^]            r[ S ]r          upper:  [ N ][ S ]    [ S ]
 [ N ]r         [ N ]           [  N  ]          lower:  [r][r][stair] [ N ]
 [ p ]          [ p ]            [ iwan ]        flight up the front   r[court + kiosk]r
                rooms stacked                                          [gate hall]
                above S
```

- `axial`: porch, nave, sanctum in a line; the side rooms flank the sanctum or the nave. The village temple; today's
  `xa_temple` and `xa_lhakhang` are hand-built cases of it.
- `tower`: the sanctum is the ground floor of a tall battered shaft, the nave a lower hall before it, the side rooms stacked
  in the shaft above the sanctum and reached by its stair (pictures 5, 11, 13).
- `domed`: a square sanctum under a dome on a drum, the nave an iwan hall before it, the side rooms in the back corners. At
  `great` the four corners carry lesser domes (picture 1).
- `stacked`: a white lower tier holds the side rooms at ground level; a red upper block holds nave and sanctum, reached by a
  flight up the front (pictures 4, 6, 9). This is the plan for a slope: the lower tier is `XA.def`'s footing for `o.drop`
  made habitable.
- `court`: gate hall, an arcaded court with a kiosk over a pool, then nave and sanctum; the side rooms are the court's
  ranges (pictures 3, 7).

Each plan yields **masses** with stable ids (`plinth`, `porch`, `nave`, `sanctum`, `side.a`, `side.b`, `lower`, `gate`,
`court`), each `{cx, cz, w, d, y, h, storeys, batter}`. Dimensions are drawn per mass id from ranges set by the tier, and the
nave's width, the sanctum's height and the plinth's height are separate draws, so two temples of one plan differ in
proportion before any part is chosen.

**Slots on the masses.**

| Slot | Parts | New drawing |
|---|---|---|
| `crown` (over the sanctum) | `gyaphib` (the gilt roof, 1-3 tiers), `onion` (ribbed, a gilt collar), `tiledome` (on a windowed drum), `lantern` (a rabsel gallery under a wide eave), `chhatri` (a crest of small domes), `conical` (picture 13), `toron` (the History Monks' spire), `beacon` (a lamp room) | onion ribs, the tiered gyaphib, conical, beacon |
| `crown.nave` | flat with parapet, twig band and parapet, a lesser gilt roof, corner chhatris | none |
| `flank.<corner>` | none, `minaret` (banded), `drum` (a round tower, conical roof), `chhatri`, `pavilion` (a small gilt roof) | minaret, drum |
| `front` | `portico`, `pishtaq` (the iwan frame rising above the wall), `keyhole`, `gatehall` (wheels in the passage), `flight` (with `stacked`) | keyhole |
| `<mass>.<face>.<storey>.<bay>` | the houses' window parts (`tib`, `win`, `jali`, `niche`, `jharokha`, `rabsel`, `blank`), plus `glass` (stained) and `stack` (one window column the shaft's whole height, picture 11) | glass, stack |
| `<mass>.band` | the red band (kemar) with gilt roundels, a tile inscription band, a painted band, none | the inscription band |
| `skin` | `wash` (white, red upper), `earth`, `tile` (the whole wall in mosaic), `wave` (two-colour mosaic), `sandstone`, `marble` | tile and wave as wall dress |
| `court.kiosk`, `court.pool`, `court.walk` | the kiosk (picture 7), a pool or lotus tank, the arcade | the kiosk as a part |
| `approach` | drum-wheel rows at the base (`xnXDDrums`), flanking wayside shrines, pennant lines from the crown, banner poles | none |

As built, the slot ids are in the record's header (`extra/88w-xt-temple-record.js`): the flankers are a pair (`flank.L`,
`flank.R`) at the nave's front corners, or the lower tier's in the `stacked` plan; the skin is a style, not a slot.

Almost every part wraps a helper the kit has (`xnStack`, `xnWall`, `xnDome` with its drum, `xnGiltRoof`, `xnPavilion`,
`xnChhatri`, `xnIwan`, `xnPortico`, `xnArcade`, `xnJharokha`, `xnTibWin`, `xnBand`, `xnXDDrums`, `xnShrine`, `xnFlight`,
`xnPool`). The new drawing is short: the minaret, the drum tower, the onion's ribs, the keyhole door, the kiosk, the
stained-glass pane, the beacon's lamp room.

**The style sheet** (why the combinations read as designed). Drawn first, as the houses' is:

1. **The mass is always the kit's**: battered walls, flat roofs, the crown on the sanctum. This is Xanadu's identity (Tibetan
   massing, Indian, Turkish and Persian detail) and goes in `lockedSlots`: a dome sits on a battered cube, never on a
   Persian box.
2. **A detail family** for the openings and the crown (`tibetan`, `persian`, `indian`, `turkish`), with a small chance of
   one borrowed part. Crown, flankers and front agree with it: a `tiledome` goes with minarets and a `pishtaq`, a `gyaphib`
   with drum towers and a portico.
3. **One window family a mass**, a rhythm symmetric about the axis.
4. **The palette and skin** from the Order (section 6), or the kit's `XPAL` when `order` is null.

**Rules** (`validate`): the crown is the highest point and stands on the sanctum; every door is reached from the ground or
a stair; a dome's radius fits its mass with the drum's wall on the room's wall; flankers stand clear of the crown's eave by
0.4 m; a minaret is taller than the nave and shorter than the crown's tip; nothing projects past the lot; the triangle cap.

**How many.** Five plans, eight crowns, five flankers, five fronts, six skins and four families before any window slot:
24,000 unconstrained; the style sheet leaves a few hundred coherent skeletons, each with its own proportions and window
choices. The node test counts distinct signatures over 10,000 seeds a tier, as the houses' does, so the number is measured.

## 4. The rooms

Every temple has, by construction:

| Room | Kind | What it is | Size |
|---|---|---|---|
| **Sanctum** | `xt_sanctum` (new) | the main shrine room, under the crown; the tallest room | 6 x 6 m (`chapel`) to 14 x 14 m (`great`); 5-12 m high |
| **Nave** | `xt_nave` (new) | where the Song is sung: columns in two rows, seats, wheels down the walls, the axis kept clear | 1.3-2.2 times the sanctum's depth |
| **Side room a** | by the Order, else drawn | temple affairs: the sacristy and stores (honey, milk, lamp butter, vestments), the keeper's office, a scripture room | 12-40 m2 |
| **Side room b** (`temple`, `great`) | `xt_meditation` (new), or the Order's room | cushions, a small image, a lamp; cells at `great` | 12-60 m2 |
| Porch or gate hall (`temple`, `great`) | `qb_ix_gatehall`'s program, lifted | wheels either side of the way in | 3-5 m deep |
| Ambulatory (`great`) | walk floor | the inner kora round the sanctum, 1.6 m wide, wheels on the outer wall | - |

`XTEMPLE.interior(T)` gives the `kits/interiors` set item as `XMOD.interior(H)` does: a body per mass, levels from the
mass's storeys, a door between nave and sanctum on the axis, the side rooms' doors off the nave (never off the street: the
sacristy is not a shop), the street door at `front`. Keyed `xa_temple_<tier>@<seed>`. The rooms are named in the item, so
the planner partitions nothing: it places furniture.

The side rooms' kinds reuse what exists (`study`, `library`, `store`, `kitchen`, `dormitory`, `qb_hospital`) wherever the
Order's room is one of them. Three kinds are new. Room kinds are registered in `kits/interiors` (`src/30-programs.js`, as
`qb_dukhang` and `qb_hospital` are), a shared file: `python3 tools/reach.py` first, and the rebuild of what it reaches rides
with the next all-builds rebuild if it is wide.

A temple is not a residence, so `IX.sets.auditResidence` does not apply. `auditTemple` **[proposed]**, a plain function
on the instance: exactly one sanctum and it has a focus; the nave seats at least the tier's number; the sanctum is entered
from the nave; each side room meets its kind's requirements; every room is reached from the street door.

## 5. The sanctum: lavish, and a record

Handing a rich room to the placer with a long shopping list gives a furnished room, not a shrine. The halls in pictures 15
to 20 are lavish because they are **layered on one axis**. So the sanctum is a second small record, `T.shrine`, with its
own slots, drawn by the same engine rules (seeded by slot id, edited by delta):

| Layer | Slot | Menu | Catalog pieces that exist |
|---|---|---|---|
| 1. Focus | `sh.focus` | the Damsel's image, the Wheel, the dulcimer shrine, the Order's relic | `xanadu_court_damsel_image`, `xanadu_court_great_wheel`, `xanadu_court_master_wheel`, `xanadu_court_dulcimer_shrine`, `qiblai_court_broken_wheel_orrery` |
| 2. Throne | `sh.throne` | a stepped dais of 2-5 tiers (by tier), lotus, lion or wave risers | the tiers are drawn; `xanadu_court_altar` on top |
| 3. Backdrop | `sh.back` | a painted wall (picture 16), a gilt aedicule (17), a muqarnas niche (19), a tiled iwan niche | `xMuqT`, `xMosC`/`xMosD`, `wall.mural.temple` |
| 4. Offerings | `sh.offer` | the honey altar and the milk altar either side of the axis, the seven bowls, lamp racks, censers | `xanadu_court_honey_altar`, `xanadu_court_milk_altar`, `qiblai_common_seven_offering_bowls`, `xanadu_common_butter_lamp_rack`, `xanadu_court_censer`, `xanadu_court_incense_burner` |
| 5. Flank | `sh.flank` | the Order's banners in pairs, lamp trees, the hour drum and the gong, attendant figures | the Orders' banners (four of eight exist), `xanadu_court_lamp_tree`, `xanadu_common_hour_drum`, `qiblai_court_spoke_banner` |
| 6. Columns | `sh.cols` | 0 or 4 great columns (8 with the great tier); the wrap: red lacquer with gilt bands, diaper pattern (15), spiral-cut stone (19), tile | the columns are the frame's; the wrap is dress |
| 7. Canopy | `sh.ceil` | coffers (17), painted roundels (15), the dome's underside with a ring of windows (18), a muqarnas vault (3) | by the crown: a `tiledome` or `onion` gives the dome ceiling |
| 8. Light | `sh.light` | a wheel of butter lamps hung low (an eight-spoked ring: the faith's own picture), tiered rings (20), a crystal chandelier (15), the crown's lantern alone | `xanadu_court_great_chandelier`, `xanadu_court_relic_lamp` |
| 9. Floor | `sh.floor` | the axis runner, a carpet field, a ring of floor cushions before the throne | `cloth.rug.temple`, `xanadu_court_floor_cushions` |

The nave has three slots of the same sort: `nv.seats` (cushion rows with a folded robe, or a carpet of row niches as in
picture 18: one niche a singer), `nv.walls` (wheel rows, hangings, a mural band), `nv.light`.

**A dial, `lavish` 0..1**, set by the tier and nudged by the Order, decides how many layers are filled and how many tiers
the throne has. A village chapel at 0.3 is an image on two steps, two altars, a lamp rack and a runner; a great temple at
0.9 fills all nine.

**Rules:** the axis is clear 1.4 m wide from the nave door to the offerings; the focus is seen from the nave door (the
column rows never close the axis); the throne's top is at most 0.6 of the room's height; a hung light clears 2.4 m; every
cushion is reached; with an ambulatory, 1.2 m clear all round the throne. **Seats are counted, not scattered:** the nave's
cushions are the temple's congregation, a number the settlement's census can read, as a store's containers are its capacity.

**Electric light** is kept to where it is on record: the History Monks' and the Beacon's town temples may hang an electric
chandelier; every other temple burns butter, in standing lamps, an eight-spoked wheel of lamps or tiered rings.

## 6. The eight Orders

One generator, eight tables (`XORDER`, `extra/88v-xt-orders.js`). An Order supplies: its colours (the wall and band of
`QSPOKE`, `kits/qiblai/src/89q0-qb-helpers.js:43`), its **predisposition** on the plan, crown, flanker, skin, family and
window menus, its side room, what it venerates, its banner, and its touches outside. Changing the Order by edit re-dresses
a temple and moves no mass; drawing a temple for an Order from the start lets its predisposition shape the massing.

A predisposition is what an Order's temples usually look like: the Flashing Eye's are usually towers. It is a weight, not
a rule: the Order's first choice takes 70% of the menu and the rest keep their own weights between them, so about three in
ten of an Order's temples are some other shape in the Order's dress (measured: 62-72% over 2,000 seeds an Order).

The Order and the "On record" column are the owner's. **The other three columns are proposed**, for the owner to strike or
change; each is one line in the table.

| Spoke, colour | Order | On record **[owner]** | Predisposition | Its room | It venerates |
|---|---|---|---|---|---|
| 0 crimson | the Flashing Eye | the Sultanate's scouts on the Rift, watching the Lizardmen from the east volcano | `tower`, a lantern gallery (a lookout) on top | the watch room: a map table of the Rift, the signal lectern, a spyglass | **the Eye**: a lens of rock crystal the size of a shield in a gilt eye, set where the lantern's light strikes it, so it flashes as the sun moves |
| 1 saffron | the History Monks (Longsong) | the Order's blue trim, the parabolic gate, the toron spire, drum halls with electric lanterns | `axial`, the toron spire, the parabolic gate, drum towers; electric light | the archive: scripture boxes, lecterns, a reading desk | **the Record**: a sealed casket of the Ancients' own record, never opened in the hall |
| 2 gold | the Beacon (the Yellow Monastery) | head house the refurbished Ancient beacon fort over the Rift | `tower`, a lamp room on top, lit at night; electric light | the lamp room: the keeper's lamp, the engine and dynamo, the switchboard | **the Lamp**: a flame never let go out; every other lamp in the hall is lit from it (`xanadu_court_relic_lamp`) |
| 3 green | Viridian Thought | the tea Order; its court grows tea | `axial`, low; an arcade across the front, a tea garden in the forecourt | the tea hall: a hearth and kettles, low tables; meditation is tea taken in silence | **the Mother Bush**: a living tea bush in a gilt tub under the crown's daylight; the first leaves of each flush are laid before it |
| 4 turquoise | the Iridescent Order | Laitwal, the Light Wall; Opal Valley and the opal road | `domed`, a tiled dome, minarets, the whole wall in tile, coloured glass | the lens room: the lens-grinding wheel, glass and opal on the bench | **the Prism**: a great opal in a crystal case; the coloured windows are set so the light crosses it and breaks over the floor |
| 5 blue | the Azure Dream | the Hall of Dreaming: cots, honey, milk and blue lotus; its wheels stop at night; the fishermonks | `domed`, an onion dome, two-colour wave mosaic, a pool before the door | the dreaming room: cots in place of cushions, the dream-cup table, an azure lamp turned low | **the Sleeper**: an image lying asleep on a couch, a lotus tank at the throne's foot: the Song was dreamed |
| 6 violet | the Violet Storm | a martial Order of sword and bow; the House of the Tempest; it keeps the Vale and makes no war | `stacked`, fortress-like: drum towers at the lower tier's corners, a crenel for a parapet | the practice hall: racked bows and swords, a straw butt, a bare floor | **the Unstrung Bow**: a great bow hung unstrung above a sword in its scabbard: the storm withheld |
| 7 white | the White Lily | medicine and healing; its house in Qiblai is a hospital | `axial`, marble or plain wash, a lily pool, an herb bed; little gilt | the dispensary and a ward (`qb_hospital`, which exists) | **the Lily**: a white lily growing in a basin of clear water, the healer's bowl before it |

In every sanctum the Decree stays one faith: the honey altar and the milk altar stand before the throne whatever is on it.
In Qiblai the two domed Orders fall to their second choice (an `axial` temple under a gilt roof or a crest of chhatris), and
their chapels keep the dome.

With `order: null` the same script gives a temple of the Decree that belongs to no Order, on the kit's palette.

**The Orders' table lives in the Xanadu kit.** Qiblai is Xanadu's vassal kit and cannot be depended on from here. The colours
are copied from `QSPOKE` and `tests/test-temple.js` holds the two equal; `QSPOKE` is not re-pointed in this work (that would
rebuild Qiblai's pages for no visible change).

**What the catalog lacks** (step T4, pieces in `kits/catalog` on the `SPEC` shape):

- Seven of the eight things venerated: the Eye, the Record, the Mother Bush, the Prism, the Sleeper, the Unstrung Bow, the
  Lily. Only the Lamp exists. Until then the text tool marks them `[piece owed]`.
- Four banners. The catalog has the Flashing Eye's (`xanadu_crimson_banner`), the Beacon's (`xanadu_court_gold_banner`),
  the Violet Storm's (`xanadu_court_storm_banner`) and the Iridescent Order's (`xanadu_court_bow_banner`). Viridian
  Thought's, the Azure Dream's and the White Lily's are missing, and the History Monks' is the Order's own (culture `order`,
  to check). `qiblai_court_spoke_banner` hangs in any spoke's colour meanwhile.

## 7. Where it lives

| File (names provisional; checked against `check_assembly` at T0) | Tag | What |
|---|---|---|
| `kits/xanadu/extra/88v-xt-orders.js` (**written**) | `[G data]` | `XORDER`: the eight tables |
| `kits/xanadu/extra/88w-xt-temple-record.js` (**written**) | `[G data]` | `XTEMPLE`: the spec (tiers, plans, masses, parts' metadata, style, fill, rules, the rooms, the shrine's layers, signature); the interiors item is T3 |
| `kits/xanadu/extra/88x-xt-temple-parts.js` | builder | `XTEMPLE_DRAW[id]`: the parts on the `xn` helpers, the new ones |
| `kits/xanadu/extra/88xb-xt-temples.js` | builder | the mass drawer (hollow through `vnBody` when the interiors are on) and the defs `xa_temple_chapel`, `xa_temple_town`, `xa_temple_great` (`o.seed`, `o.order`, `o.v` mapped to a seed) |
| `kits/interiors/src/30-programs.js`, `sets/xanadu.js` | shared | the three room kinds; `auditTemple` |
| `kits/xanadu/tests/test-temple.js` (**written**), `test-temple-interiors.js` (T3) | node, `tools/ktest.js` | section 9 |
| `kits/xanadu/tools/temple.js` (**written**) | node | `--seed --tier --order --site --plan`, `--orders` (one seed across the eight), `--brief`, `--json`: a temple as text (a side elevation, a plan, its rooms, its parts, its sanctum), so it can be read with no GPU |

On the sheet: a "Modular temples" block, **eight columns (the Orders) by N rows (seeds)** per tier, plus one unaffiliated
row. A row with the Orders' weights off shows one massing in eight dresses; with them on, eight siblings.

**Kit or core.** Start in the kit, as the houses did. What is culture-neutral here is the plan-to-masses grammar and the
layered shrine record; once a second faith wants temples (Voth's Temple, the God at Dalab, the Republic's Pantheon), lift
those two into core beside `core/modhouse` and leave each kit its parts and its faith. That is a later decision.

**Existing temples stay.** `xa_temple`, `xa_lhakhang`, the Grand Temple and Qiblai's `qb_monastery` are hand-composed set
pieces. As with the houses, the modular temples fill the ordinary need and the fixed ones stay as landmarks.

**Godot.** The record is plain data. First a fixed menu of seeds exported as protos with their rooms in the meta, as the
houses' M5; the shrine record is a list of catalog keys and transforms, which the furniture exporter already understands.

## 8. Textures

Most of the dress is in the kit's pack (`xZel`, `xHaft`, `xMuqT`, `xMosC`, `xMosD`, `xPietra`, `xJaliC`, `xGiltC`, the
marbles) and the library (`wall.mural.temple`, `cloth.rug.temple`). To check at T2, and to go to
`core/materials/PROMPTS-NEEDED.md` with prompts if missing, not papered over: a two-colour wave mosaic (picture 7), a
diaper wrap for the great columns (picture 15), a carpet of row niches (picture 18), a stained-glass set (picture 19). The
eight colours are tints on shared sets, not eight packs.

## 9. Verification

- `node kits/xanadu/tests/test-temple.js`: over 10,000 seeds a tier and each Order, every rule holds; the record is plain
  data; a one-slot edit moves only that slot; changing the Order by edit moves no mass; the crown is on the sanctum; the
  distinct-signature count is reported. `T.neg` with a fault and a fix: a crown forced onto the nave must fail.
- `node kits/xanadu/tests/test-temple-interiors.js` (2,000 seeds a tier): the item plans clean, the sanctum is entered from
  the nave, every room is reached, `auditTemple` passes, the axis is clear, the seats are counted.
- `verify.py --assert` on the sheet's block: no overlaps between parts, doors registered and reached, no NaN geometry, the
  triangle caps, the furnished audit with `?interiors=1`.
- One screenshot a step: the eight-by-N block from outside, then eight sanctums.

## 10. Steps

| Step | What | Done when |
|---|---|---|
| T0 | the record: tiers, plans `axial` and `tower`, masses, slots, style, rules; `XORDER` as data; the text plan tool | the node test passes over 10,000 seeds; the owner reads a page of text plans |
| T1 (done) | the drawer and the parts that wrap existing helpers | a row of unaffiliated temples draws and verifies; the tri caps are set from measurement (owed: a GPU run) |
| T2 | the new parts (minaret, drum tower, onion, keyhole, kiosk, glass) and plans `domed`, `stacked`, `court`; the textures checked | each part and plan in the block; gaps listed in `PROMPTS-NEEDED.md` |
| T3 (half done) | the hall laid out and drawn furnished (done); then the hall inside the temple's hollow walls, the three room kinds, `auditTemple` | every temple hollow and furnished; the audit passes over 2,000 seeds |
| T4 | the eight Orders: weights, rooms, sanctums, touches; the missing banners and focus pieces in the catalog | the eight-by-N block; the owner looks at eight sanctums |
| T5 | `XAK` bundles the defs; `core/city` and `core/hamlet` pick a tier by the settlement's size and an Order by its estate sector | a town lot and an estate village each draw their temple |
| T6 | Godot protos | the same seeds draw in Godot |

T1 onward rebuilds the Xanadu sheet and what bundles it.

**Status (2026-12-07). T0 done**, with all four ordinary plans rather than two. `node kits/xanadu/tests/test-temple.js`:
over 10,000 seeds a tier with no Order and 2,500 for each Order, every temple keeps every rule (the crown on the sanctum
and highest, the rooms, a wall for every door, the dome ruling, the flankers, the sanctum's layers, the seats, the lot, the
cap); 9,959 of 10,000 chapels and all 10,000 town temples are distinct; an edit by slot id moves that slot alone; changing
the Order by edit moves no mass and no slot; thirteen negatives, each a fault and its fix. No page is built from it and
`build.py` does not list the two fragments yet (T1 does). Measured: a chapel seats 8-81 and stands up to 23 m to the tip of
its crown (a tower); a town temple seats 31-271 and stands up to 34 m.

**T1 and T2 done (2026-12-07).** `extra/88x-xt-temple-parts.js` (`XT_DRAW`: ten crowns, five fronts, four flankers, eight
windows) and `extra/88xb-xt-temples.js` (`xtDraw`: the platform and the way up, the masses, their roofs, the approach; the
defs `xa_temple_chapel` and `xa_temple_town`). A lower mass is run into its taller neighbour by what the two batters open,
so no gap shows between battered blocks. The stacked plan's flight stands out in front, from the ground to the terrace (the
record moved it out of the lower tier: a notch cannot be cut in a battered block). The page: `python3 build.py --temples`
(`targets/temples/`: a row an Order and one for none, two chapels and three town temples a row, a column one seed; a last
row forces the plans and crowns the others do not draw). `python3 verify.py dist/xanadu-temples.html --assert` passes on
software GL: 50 temples, every record keeping every rule, every plan and every crown drawn, 0.37 M triangles (the record's
estimates run two to three times high; the caps stay until a GPU run measures them). The kit's own sheet is unchanged.

Where the drawing departs from the proposal: a tiled or wave skin draws plumb walls (the kit's mosaic boxes), not battered
ones; marble and red sandstone are the citadel's materials (`xMarW`, `xSandR`) on the kit's battered blocks, and fall back
to tinted dressed stone on a page without the citadel's files; the White Lily keeps to marble and wash outright
(`XORDER` `only`), since an orange White temple read wrong. Not yet drawn: the onion's ribs, a wave mosaic of its own
(the kit's chevron tile stands in), roof life on the naves' flat roofs.

**The halls (T3, the first half; 2026-12-07).** `extra/88wb-xt-temple-hall.js` (`XTEMPLE.hall(T)`, `[G data]`): the nave
and the sanctum laid out from the record, every piece placed: the dais's steps, what stands on it, the wall behind it and the
Wheel over it, the honey and milk altars (before the dais, or beside it in a narrow room), bowls, lamp racks, censers,
banners, the columns, carpets, the lamp wheels, and **exactly the seats the record counts**. The count is no longer an area
divided by a pitch: `XTEMPLE.seatSpots` lists the places a singer can sit (rows 1.1 m apart either side of a 1.4 m aisle,
clear of walls, columns and the door) and the hall draws the first `seats(T)` of them. Measured that way a chapel seats 7-89
and a town temple 28-245. `extra/88xc-xt-temple-hall-draw.js` draws it (the def `xa_temple_hall`: the same `o.v` and
`o.order` as a temple on the page gives that temple's hall) and hands the catalog's pieces to the page's furnishing pass
(`targets/temples/94t`), which builds them with `KratorFurniture` and its library detail maps. `tests/test-temple-hall.js`:
every hall sound over 3,000 seeds a tier and 750 an Order (seats drawn are seats counted, every item inside its room, the
aisle clear, nothing standing in a column), four negatives. It caught three real faults on the way: cushions, drums and
altars standing in the sanctum's columns, a nave whose columns stood in its seats, and two halls sharing one id.
`verify.py` adds `temple-halls`. On the page: 22 halls, 336 catalog pieces.

What changed in the record for it: the throne is at most a quarter of the room's height and what stands on it must clear
the ceiling by 0.3 m (the proposal's 0.6 rule assumed a 1.5 m image; the catalog's are 2.9 m, and the Wheel 5.4 m, so it
goes only in a tall sanctum); the sanctum's columns stand only where the floor before the dais is 4.95 m deep, and eight
columns wait for the great tier; a nave narrower than 8.4 m has no columns; `style.tile` chooses the glazed tile of the wall
behind the throne (the kit's mosaics and the citadel's zellige, haft-rangi, pietra dura and gilt; each Order has its own
first choice), after the owner asked for more tile kinds there (2026-12-07).

**Gloss** (the owner, 2026-12-07: "some tables may be too shiny"). The catalog draws lacquer at roughness 0.22, which flashes
like plastic on an altar's flat top. The halls' furnishing pass sets lacquer to a satin 0.5 and gold to 0.32 on this page
only, and takes the catalog's library detail maps (`furniture_bundle.bundle(..., tex=True)`). The catalog's own table
(`core/catalog/krator-furniture-core.js` `MAT_FAMILY_LOOK`) is unchanged: changing it there moves every furnished page, which
is the owner's call.

**Still to do in T3:** the hall inside the temple's own walls (hollow bodies through the Vernacular's `vnBody`, the street
door opening onto the nave), the side rooms furnished by `kits/interiors` (the three room kinds), `auditTemple`.

**Owed for the halls.** Seven textures, each with its prompt and the gloss it should be wired with:
`core/materials/PROMPTS-NEEDED.md` section 96 (a tintable temple tile for all eight Orders, the wave mosaic, the column
diaper, a carpet of row niches, the Damsel's mural, stained glass, a painted coffer). And the seven things venerated that
the catalog lacks, which the halls draw as plain stand-ins. They are models, not textures; prompts for a text-to-3D
generator (Meshy), one piece each, all on a plain ground, no base plate, real-world scale noted:

| Piece | Prompt |
|---|---|
| the Eye (crimson), 1.1 m wide | A temple relic on a short gilt stem: a large almond-shaped eye of gilded bronze holding a polished rock-crystal lens as its iris, a ring of small rubies round the lens, engraved lashes of fine gold wire, a stepped lotus foot. Ornate Tibetan-Persian metalwork, gold and clear crystal. |
| the Record (saffron), 1.2 m wide | A sealed archive casket on a low stand: a long lacquered chest in saffron orange bound with three riveted bronze straps and wax seals, corner mounts of dark bronze, a round blue enamelled medallion on its lid, no keyhole. Plain, heavy, old. |
| the Mother Bush (green), 1.4 m tall | A living tea bush in a wide gilded bronze tub: a gnarled old trunk and a dense rounded crown of small glossy dark-green leaves with pale new shoots at the tips, the tub chased with leaf scrolls, a ring of moss at the soil. |
| the Prism (turquoise), 1.6 m tall | A reliquary case: a large rough-cut precious opal the size of a melon held on a turquoise enamelled claw mount inside an open frame of four slender gilt posts under a small pierced canopy, the opal showing flashes of green, blue and orange. |
| the Sleeper (blue), 2.0 m long | A gilt bronze figure of a robed person lying asleep on their side on a low couch, head on a bolster, one hand under the cheek, long robes in soft folds, serene face, eyes closed; the couch draped in deep blue cloth with a gold fringe. Calm, simple, stylised like a reclining temple image. |
| the Unstrung Bow (violet), 1.6 m wide | A ceremonial weapon rack of gilt wood: a great recurve war bow hung unstrung across the top between two posts, its limbs lacquered violet with gold tips, and below it a long straight sword resting horizontal in a violet lacquer scabbard with gold fittings, tied shut with a silk cord. |
| the Lily (white), 1.5 m tall | A wide shallow basin of white marble on a lotus foot, filled with clear water, with a single tall white lily growing from its centre in full bloom, two long green leaves, and a small plain gold bowl standing on the rim. |

Not in T0, and where it goes: the windows are one family a temple and placed by bay but not yet sized (T1); the interiors
item, the stair's run in the tower and the door positions are T3, where the planner judges them; the `great` tier, the
`court` plan and the ambulatory wait for the owner's bigger version.

## 10b. The great tier and Qiblai's grammar (2026-12-07, for the grand chapels)

Built for `kits/qiblai/PLAN-GRAND-CHAPELS.md`, and the generator's for any seed:

- **A third tier, `great`** (`o.tier`): a front of 7 bays, a sanctum 13.5 to 15.5 m wide and 11 to 13.5 m high, a nave of
  at least 90 counted seats, two side rooms, a porch, towers of 4 or 5 levels, a cap of 110 000 triangles. Its hall adds
  eight sanctum columns, a throne of five steps, a gallery over the door with the Prismarch's seat, and one **showpiece**
  slot (`show`), each part an Order's own and counted (`style.showN`).
- **A fifth plan, `court`**: gate hall, an open court with arcades, then the nave (`frame.court`).
- **Qiblai's grammar** (`site:'qiblai'`): the family is forced Tibetan, the skin a wash, the wrap lacquer; no dome, pishtaq,
  minaret or chhatri is offered (a rule, "Qiblai's grammar", and `DOMES.qiblai=[]`: the owner's "qiblai will not have domes
  but other settlements can"). The drawer takes the Qiblai kit's helpers read in place (`kits/qiblai/src/89q0-qb-helpers.js`:
  the battered cube, the wheel and deer, the banner, the chorten).
- **Matt** (the owner: "those look a bit too shiny"): the painted walls are `XT_MATTE`, a flat roof is an open earth deck
  behind its parapet (`xtFlatRoof`) and not the kit's painted lid, an Order's colour is pulled toward earth.
- **Seats are counted from real spots** (`seatSpots`): a seat's footprint clear of the columns and a 1 m band at the walls;
  each tier's least number is measured, not guessed (chapel 4, temple 18, great 90; cots 32, desks 24).
- **The Order's grammar** (`site:'order'`, the History Monks' own houses: `88we`, `XTEMPLE.orderHouse`): the same crisp cubes
  whitewashed, the Order's forms only (a rule); a library may be galleried (`style.stacks 2`); the showpiece `horns`.
- `XTEMPLE.grand(order)` and `XGRAND` (`88wc`): the eight chapels as a seed and a few edits each. `XLORE` (`88wab`): the
  Library's books.

## 11. Still the owner's to say

Settled 2026-12-07: no domes in Qiblai, domes elsewhere; "i like your choices so far" for the things venerated, the
predispositions, the rooms and the tiles. Next: the eight grand chapels of Qiblai, `kits/qiblai/PLAN-GRAND-CHAPELS.md`.

## 10c. The Orders' cult images (2026-12-07)

The owner: "incorporate some statue work that's on main too". The Prismatic Orders' statues (`settlements/xanadu/statues/STATUES.md`:
one cult image for each Order, on the Eternian statue pipeline) are the images the great sanctums were owed. `XTEMPLE.imageOf(T)`:
a great sanctum of an Order whose focus is what it venerates seats its Order's statue (`88v` `image`). The throne takes 1 m of the
2.4 m kora behind it (`IMAGE_D`; the kora is 1.4 m there), so its top step is 3.2 m deep and nothing before the throne moves; the
image (hall item kind `image`: `{id, s, w, d, h, plinth}`) stands at the back of the top step on a pedestal (1.1 m seated, 0.6 m
standing), at the shrines' scale (1.7 standing, 2.0 seated) where the step and the ceiling allow (1.5 to 1.7 in the ten great
sanctums), and what is venerated stands before it on the step's front metre, kept to 1.6 m so it does not hide the image. The
lights still fall on what is venerated (`88wd`). Towns' temples and chapels have no image.

Not done: the statues are not registered piece by piece in core/tags (the image is one volume); the stand-ins before them are still
the owed pieces of section 6.
