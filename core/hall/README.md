# core/hall: guild halls and mercenary halls (`KHALL`)

`[G data]`: plain records and pure functions; no three.js, no DOM. Steps **H0 to H3** of
`core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md`, and the groundwork for H4 (the owner, 2026-12-07: one engine for both,
Xanadu the first kit, rank by census, the Watch and the Reliquary a reuse of an Ancient shell, the boards where the player
takes work).

A hall is a **programme**: the rooms and yards its owner needs, each sized by a number. The module is five files, each
standing on the one before; a kit adds only how its halls look.

| File | What |
|---|---|
| `10-core-hall.js` | the programme: what a hall must hold, counted (`KHALL.guild`, `company`, `bourse`, `validate`, `text`) |
| `20-core-hall-plan.js` | the set-out (`KHALL.setOut`): a programme as ranges round a yard, a room a rectangle on a storey, or fitted into an Ancient shell (`KHALL.SHELLS`); `PLAN_RULES`, `planText` |
| `30-core-hall-layout.js` | the layout and the lights (`KHALL.layout`, `lights` and their rules): every counted thing set down in its room, a lamp in every room |
| `40-core-hall-spec.js` | a kit's spec (`KHALL.spec(def)`): the engine a kit's halls are, on `core/modhouse` |
| `50-core-hall-town.js` | halls in a town (the groundwork for H4; nothing runs in a page yet): a town's halls from its census, halls as a city's kit pieces, a band lodging at its hall, a board of notices |
| `index.js` | the node loader (core/rand, core/modhouse, 10 to 50) |

```
node core/hall/test-hall.js                                         # the programmes: the rules, over every trade, tradition and bourse
node core/hall/test-hall-plan.js                                    # the set-out, the layout, the lights, the two shells, the three kits' specs
node core/hall/test-hall-town.js                                    # the town groundwork: census, city kit, lodging, boards
node core/hall/tools/hall.js --trade goldsmiths --rank great        # one hall as a text plan (--json for the record)
node core/hall/tools/hall.js --tradition MC-06 --kind hall --host jimjam
node core/hall/tools/hall.js --bourse iziz-watch
node core/hall/tools/hall.js --twenty                               # PLANS-SAMPLE.md: twenty plans to read
python3 core/hall/tools/godot_halls.py --packs                    # H5: the halls for Godot (godot/guild_halls.tscn; --check)
```

| Call | What |
|---|---|
| `KHALL.guild({trade, rank, masters, seed, culture})` | a guild's hall. `rank` `lodge`, `hall` or `great`, or from `masters`, the town's census of the trade's masters (`KHALL.rankFor`: 25 a hall, 100 a great hall) |
| `KHALL.company({tradition, kind, seed, host, atm})` | a mercenary band's house: `kind` `lodge` or `hall`; `tradition` a code of `core/region/MERCENARIES-SCOPE.md` (`MC-01` to `MC-12`); `host` the culture of the town it stands in; `atm` the air there |
| `KHALL.bourse(id)` | one of the scope's ten hiring bourses, a fixed record |
| `KHALL.validate(P)` | the rules, as a list of faults |
| `KHALL.text(P)` | the programme as a text plan |

A programme: `{id, kind, rank, trade | tradition, culture, counts, rooms: [{id, name, use, area, holds, own, apart}], yard,
show, board, frame, reuse, area}`. A room's `holds` is what is counted in it (seats, beds and sleepers, racks, kilograms,
days of pay, mounts); `apart` the metres it must stand clear of every other room; `own` marks the owner's own room.

## What is counted, and the rules

| | Guild hall | Mercenary hall |
|---|---|---|
| Sized by | the trade's masters: 8 to 20 a lodge, 30 to 80 a hall, 120 to 300 a great hall | the tradition's unit, the scope's: its low end a lodge, its high end a hall |
| Seats | a seat a member in the members' hall; a seat a warden | a seat an officer and six for a hirer's party |
| Beds | a bed a bound apprentice | a bed a soldier; a Giant's at a Giant's scale (1.42, 2.0), with the door and the ceiling |
| Stores | the strongroom holds what its strongboxes hold (40 kg each) | the pay chest fourteen days for the unit (the scope's default term); the ration store thirty days at the tradition's draw (1.85 and 2.2 for Giants) |
| Its own | the trade's own rooms: the assay office, the still house, the tracing floor, the lamp room... | the tradition's: the gun park, the long gallery, the flyers' roost, the diving pool... |
| Apart | a still house and a filling house 12 m clear | a powder magazine 12 m clear |
| Never | a lodge with a great hall's rooms | what the tradition's taboos forbid (a slave pen, a spirits store); a walker bay but in a chartered company's hall, one walker; a roost where the air is under 1.35 atm |
| The yard | the trade's yard; its gate takes the trade's cart | 4 m2 a soldier drawn up, 8 mounted, times the scale squared; its gate takes the tradition's widest thing |
| The board | every hall has one: where the game's work is posted | |

`src` on a trade or tradition says where it stands: `owner` (on record in `LORE.md` or the mercenary scope), `kit` (a
fixed hall some kit already draws), `proposed`. The square metres and kilograms a head (`KHALL.STD`) are proposed, in one
table. A great guild hall's patron shrine is an empty slot until a patron is named (the proposal's question 4, open).

## The set-out, the layout, a kit's spec

`KHALL.setOut(P, {shell})` gives `{lot, frame}`. Three frames: **hallyard** (a lodge, a town guild's hall, a band's lodge:
the hall on the street, a range down one side of the yard, the cart gate beside the hall), **court** (a great hall, a
company's hall, a bourse: ranges round a court, the gate through the front range) and **reuse** (below). In every frame:
sheds behind for what is too big for a range, then whatever must stand apart, its distance clear; an upper room is reached
by a gallery and a flight. `KHALL.layout(H, pieces)` sets down every counted thing (a seat a member, a bunk two sleepers,
a rack six loadouts, a stall a mount, a shelf 400 kg) and hangs the lamps; `KHALL.lights` gives them as light records in
the temples' shape. A room that cannot take what it is counted to hold is a fault of the plan.

A kit's halls are `KHALL.spec({name, kitId, idHead, culture, emblem, pieces, reuse, parts, ids})`: an owner's colour, the
catalog pieces that stand in the rooms (a role the catalog lacks is the drawer's stand-in), whether the kit can draw an
Ancient shell. Three kits have one:

| Kit | Spec | Drawn by | Page |
|---|---|---|---|
| Xanadu | `kits/xanadu/extra/88za` (`XHALL`) | its own drawer, `88zc` | `kits/xanadu/dist/xanadu-halls.html` |
| the Iziz Vernacular | `kits/iziz-vernacular/extra/87hr` (`IZHALL`, reuse on) | `vnhDraw` (`extra/87ha`), dress `87hs` | `kits/iziz-vernacular/dist/iziz-vernacular-halls.html` |
| the Iron Republic | `kits/highlands/extra/87hr` (`RHALL`) | `vnhDraw`, read in place; dress `87hs` | `kits/highlands/dist/highlands-halls.html` |

`vnhDraw(G, E, H, dress, o)` is one drawer for every kit on the Vernacular's helper layer: a new kit on that layer writes
a spec and a dress (colours, wall items, a roof, a window, a door, a band) and nothing else.

## The reuse frame: the Watch and the Reliquary

`KHALL.SHELLS` holds the two Ancient shells the lore names, at the measures Iziz's city draws them
(`settlements/iziz/src/77-anc-guilds.js`) and `kits/interiors/sets/iziz-ancient.js` plans their floors (the test holds the
two together): the **police station** (a battered hexagon, two floors of 2.5 and 2.33 m, its own yard wall, vehicle wing
and watch tower) and the **laboratory** (a waved drum, three floors of 4.1 m). A shell is its floors, its skin as a test
(`inside(level, x, z)`) and an outline, and its door. A passage one bay (3 m) wide runs from the door to the shell's stair
at the back; a room is a block of whole bays off it, inside the skin: public rooms on the ground floor from the door back,
the rest above, nothing under a ceiling too low for it (a company's barracks wants 2.6 m, so in the station it is built
on). Sheds go in the shell's own wing where it has one. What the floors cannot hold is the settlers' range behind the
yard, in the host's kit. `frame.shell` carries the shell as plain data, so a drawer or Godot needs no function.

A kit that cannot reuse (`reuse: false`) sets the same programme out new-built, and `frame.reuseOwed` says so.

## Halls in a town (the groundwork for H4)

`50-core-hall-town.js` is three joins, each a pure function, none called by a built page yet:

| Call | What | Joins to |
|---|---|---|
| `KHALL.townHalls(byJob, {culture, trades, fixed})` | a town's guild halls from its census: masters are the census's workers by the guild's share (`KHALL.CENSUS`, on the 44 trades of `tools/trades_census.json`), one in six; a hall where a guild of the culture has a lodge's eight masters; `fixed` a seat on record | a census (`PLAN.census.byJob` on Voth today) |
| `KHALL.cityKit(spec, requests, {seed})` | the halls as a city's kit pieces: records under stable keys (`hall:<trade>`, `company:<code>`, `bourse:<id>`), `dims(key, v)` (the record's lot), `civic` requests (a guild near the market, a company and a bourse near the gate), `wrap(kitDims)` | `core/city`: `KCITY.create`'s `kit.dims` and `TUNE.civic` |
| `KHALL.lodging(P, bands)`, `seatsOf(code)` | a band lodges at a hall of its tradition, a bed a soldier, whole or not at all | `core/camp`'s bands (`{id, tribe, people, warriors}`) |
| `KHALL.board(P)`, `post`, `take`, `noticeFromWarrant(w)` | a hall's board as a record: notices of the kinds the hall carries, up to its capacity; a bounty warrant of the simulation as a notice | `core/simulation` (`SIM.bountyPost`'s warrants; `SIM.contract` is not written yet) |

The Order of Historians' chapterhouses are the `chapter` kind of this module (`PLAN-CHAPTERHOUSES.md`; `60-core-hall-chapter.js`, the
programme and `KHALL.CHAPTERS`; `70-core-hall-chapter-plan.js`, the frame). A chapter, and every hall of a spec marked `order: true`
(Keepwell), is laid with the Order's own furniture whatever its host (`KHALL.ORDER_PIECES`: the Oidong copying bench, two scribes to a
bench, and the whisper cell's salvaged radio console, from `kits/catalog/krator-master-furniture-oidong.js`); a spec's `orderPieces`
overrides one. A page that shows a chapter bundles the catalog's `oidong` culture.
Two drawers draw a chapter. On the Ancients core with the Vernacular helpers, `kits/iziz-vernacular/extra/87hc` (`vncDraw`). On any
other engine, `80-core-hall-chapter-draw.js` (`KHALL.drawChapter(H, L, P, D, o)`, `[G data]`: no three.js, only calls on an adapter
`P`, so Godot can take it too), with `KHALL.chapterFoot(H)`; the adapters are `host/90-hall-engine-chapter.js` (core/engine: `hceDraw`)
and `kits/yuni/extra/59w-yu-chapter-adapter.js` (the Yuni engine and Locus's fork: `ychDraw`). Test: `node core/hall/test-hall-chapter-draw.js`
(every chapter to be built, whole and cut, through a recording adapter).

What H4 itself still has to do is in the plan (`core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md`, section 10).
