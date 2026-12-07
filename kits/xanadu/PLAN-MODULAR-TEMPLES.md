# Xanadu modular temples: a proposal (2026-12-07)

The owner asked (2026-12-07), with twenty reference pictures: "can we explore a modular temple generator for xanadu based
on the modular houses. make me a proposal for a script that will generate a building with variable massing, influenced by
the pictures here, designate a main shrine room with a lavish, procedurally furnished interior, and add a nave and one or
two rooms intended for temple affairs, meditation, etc. we can develop a version of these for each of the 8 prismatic
orders".

Nothing is built. This says what the script is, what it draws on, how the eight Orders ride on it, and the steps (T0-T6).
Section 11 has the questions whose answers change the design. What is the owner's and what is this plan's guess is marked:
**[owner]** is on record in `LORE.md` 6.13, **[proposed]** is mine.

## 1. The script in one line

```js
const T = XTEMPLE.temple({ id, world, seed, tier: 'chapel'|'temple'|'great', order: 'crimson'|...|'white'|null, site: 'town'|'qiblai' });
// -> { id, world, tier, seed, lot, frame, style, slots, need, tris, interior, shrine }
XTEMPLE.validate(T); XTEMPLE.edit(T, { slot, part }); XTEMPLE.edit(T, { style: 'order', value: 'blue' }); XTEMPLE.signature(T);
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
| `great` | a city, an Order's daughter house | 24-32 x 36-52 m | sanctum with ambulatory, nave, gate hall, 2 side rooms, a court where the plan has one | 95k |

**Plans** (the engine's `frame` pick, weighted by tier and Order). The entrance is on +z, the sanctum at the back or centre.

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
| 6. Columns | `sh.cols` | 0, 4 or 8 great columns; the wrap: red lacquer with gilt bands, diaper pattern (15), spiral-cut stone (19), tile | the columns are the frame's; the wrap is dress |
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

**Electric light** keeps the kit's rule: the `great` tier may have it (`xLit()`); the others burn butter.

## 6. The eight Orders

One generator, eight tables. An Order supplies: its colours (the wall, trim and band of `QSPOKE`, `kits/qiblai/src/
89q0-qb-helpers.js:43`), **weights** on the plan, crown, flanker, skin and family menus, one side room's kind, the sanctum's
focus and flank, and its touches outside. Changing the Order by edit re-dresses a temple; drawing a temple for an Order
from the start also lets its weights shape the massing.

The Order column and the "On record" column are the owner's. **Every leaning in the last three columns is proposed**, for
the owner to strike or change.

| Spoke, colour | Order | On record **[owner]** | Massing leaning | Its room | Its sanctum |
|---|---|---|---|---|---|
| 0 crimson | the Flashing Eye | the Sultanate's scouts on the Rift, watching the Lizardmen from the east volcano | `tower`; crown `lantern` (a lookout gallery); few windows low, a ring of them high | the watch room: a map table, the signal lectern (`xanadu_signal_lectern`), a spyglass at the gallery | an eye roundel over the image; `xanadu_crimson_banner` |
| 1 saffron | the History Monks (Longsong) | the Order's blue trim, the parabolic gate, the toron spire, drum halls with electric lanterns | `axial` or `stacked`; crown `toron`; front the parabolic gate (`qnOrderTouches`' pieces, lifted to Xanadu) | the archive: scripture boxes, lecterns, a reading desk (`library`) | the Order's device; furniture culture `order` |
| 2 gold | the Beacon (the Yellow Monastery) | head house the refurbished Ancient beacon fort over the Rift | `tower`; crown `beacon` (a lamp room, lit at night) | the lamp room's works: `xanadu_common_keeper_lamp`, the engine and dynamo, `xanadu_lamp_switchboard` | `xanadu_court_relic_lamp` as the focus's light; gold on gold |
| 3 green | Viridian Thought | the tea Order; its court grows tea | `court`; low and wide, the arcade (picture 3), a tea garden in the court (`qnTeaTouches`) | the tea hall: meditation is tea taken in silence | a plain image, green hangings, tea among the offerings |
| 4 turquoise | the Iridescent Order | Laitwal, the Light Wall; Opal Valley and the opal road | `domed`; crown `tiledome`; skin `tile` whole (picture 2); `glass` windows (picture 19) | the lens room: `xanadu_common_lens_grinding_wheel`, glass and opal on the bench | coloured light across the floor by day; opal in the throne's risers |
| 5 blue | the Azure Dream | the Hall of Dreaming: cots, honey, milk and blue lotus; its wheels stop at night; the fishermonks | `domed`, low; crown `onion` or a plain blue dome ("the dome in air"); skin `wave` (picture 7); a pool before the door | the dreaming room: cots in place of cushions, the dream-cup table, `xanadu_common_azure_lamp` | no wheels in the sanctum; a lotus tank at the throne's foot |
| 6 violet | the Violet Storm | a martial Order of sword and bow; the House of the Tempest; it keeps the Vale and makes no war | `stacked`, fortress-like (picture 4); flankers `drum`; a crenel in place of the parapet | the practice hall: a racked armoury, a butt for the bow | `xanadu_court_bow_banner`, `xanadu_court_storm_banner` |
| 7 white | the White Lily | medicine and healing; its house in Qiblai is a hospital | `axial` with long side ranges; skin `marble` or plain wash; a lily pool and an herb bed | the dispensary and a ward (`qb_hospital`, which exists) | white hangings, a gold lily on green; little gilt |

With `order: null` the same script gives a temple of the Decree that belongs to no Order, on the kit's palette: the village
and town temple.

**The Orders' table lives in the Xanadu kit** as data (`XORDER`). Qiblai is Xanadu's vassal kit and cannot be depended on
from here. The colours are copied from `QSPOKE` and a node test holds the two equal; `QSPOKE` is not re-pointed in this
work (that would rebuild Qiblai's pages for no visible change).

**Two things the catalog lacks.** Banners: the Xanadu catalog has the Flashing Eye's, the Beacon's, the Iridescent Order's
and the Violet Storm's; Viridian Thought's, the Azure Dream's and the White Lily's are missing, and the History Monks' is
the Order's own (culture `order`, to check at T4). `qiblai_court_spoke_banner` hangs in any spoke's colour meanwhile. And
the order-specific focus pieces that are not there (the eye roundel, the opal throne risers). They are furniture pieces in
`kits/catalog` on the `SPEC` shape, a step of their own (T4).

## 7. Where it lives

| File (names provisional; checked against `check_assembly` at T0) | Tag | What |
|---|---|---|
| `kits/xanadu/extra/88v-xt-orders.js` | `[G data]` | `XORDER`: the eight tables |
| `kits/xanadu/extra/88w-xt-temple-record.js` | `[G data]` | `XTEMPLE`: the spec (tiers, plans, masses, parts' metadata, style, fill, rules, interior, shrine, signature) |
| `kits/xanadu/extra/88x-xt-temple-parts.js` | builder | `XTEMPLE_DRAW[id]`: the parts on the `xn` helpers, the new ones |
| `kits/xanadu/extra/88xb-xt-temples.js` | builder | the mass drawer (hollow through `vnBody` when the interiors are on) and the defs `xa_temple_chapel`, `xa_temple_town`, `xa_temple_great` (`o.seed`, `o.order`, `o.v` mapped to a seed) |
| `kits/interiors/src/30-programs.js`, `sets/xanadu.js` | shared | the three room kinds; `auditTemple` |
| `kits/xanadu/tests/test-temple*.js` | node, `tools/ktest.js` | section 9 |
| `kits/xanadu/tools/temple.js` | node | `--seed --tier --order`: prints the record, its signature and a plan in text, so a temple can be looked at with no GPU |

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
| T1 | the drawer and the parts that wrap existing helpers; `order: null` only | a row of 12 unaffiliated temples draws and verifies; the tri caps are set from measurement |
| T2 | the new parts (minaret, drum tower, onion, keyhole, kiosk, glass) and plans `domed`, `stacked`, `court`; the textures checked | each part and plan in the block; gaps listed in `PROMPTS-NEEDED.md` |
| T3 | the interior item, the three room kinds, `auditTemple`, and the shrine record with its nine layers | every temple hollow and furnished; the audit passes over 2,000 seeds |
| T4 | the eight Orders: weights, rooms, sanctums, touches; the missing banners and focus pieces in the catalog | the eight-by-N block; the owner looks at eight sanctums |
| T5 | `XAK` bundles the defs; `core/city` and `core/hamlet` pick a tier by the settlement's size and an Order by its estate sector | a town lot and an estate village each draw their temple |
| T6 | Godot protos | the same seeds draw in Godot |

T0 is a day's work and touches no built page. T1 onward rebuilds the Xanadu sheet and what bundles it.

## 11. Questions for the owner

1. **Whose temples are these?** I have assumed they are the Decree's ordinary temples in the Sultanate's towns and the
   Orders' estate villages (128 villages, sixteen a sector), each sector's in its Order's dress, with Qiblai's eight great
   monasteries left as they are. If they should instead replace or extend `qb_monastery`, the `great` tier grows cell ranges.
2. **Domes in Qiblai.** The Qiblai kit's rule is "domes only on the Temple Mountain". I would keep it: `site: 'qiblai'`
   strikes `onion` and `tiledome` from the crown menu, so the Azure Dream's and the Iridescent Order's temples are domed in
   the towns and gilt-roofed inside the holy city. Or is an Order's dome the exception?
3. **What is on the throne?** I have put the Damsel's image or the Wheel there, never a Buddha, and given each Order a
   leaning rather than a doctrine. If an Order venerates something of its own (the Beacon its lamp, the Azure Dream the
   sleeper), say so and it becomes that Order's focus.
4. **The leanings in section 6** are guesses from each Order's lore. Which are wrong?
5. **How far may an Order bend the massing?** Weights only (any Order can still draw any plan, less often), or hard
   signatures (the Flashing Eye is always a tower)?
