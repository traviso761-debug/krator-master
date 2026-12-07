# core/hall: guild halls and mercenary halls as programmes (`KHALL`)

`[G data]`: plain records and pure functions; no three.js, no DOM. Step **H0** of
`core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md` (the owner, 2026-12-07: one engine for both, Xanadu the first kit, rank
by census, the Watch and the Reliquary a reuse of an Ancient shell, the boards where the player takes work).

A hall is a **programme**: the rooms and yards its owner needs, each sized by a number. This module decides what a hall
must hold and counts it; it knows nothing of walls. A kit's spec draws a programme in its own forms (H1, Xanadu first).

```
node core/hall/test-hall.js                                         # the rules, over every trade, tradition and bourse
node core/hall/tools/hall.js --trade goldsmiths --rank great        # one hall as a text plan (--json for the record)
node core/hall/tools/hall.js --tradition MC-06 --kind hall --host jimjam
node core/hall/tools/hall.js --bourse iziz-watch
node core/hall/tools/hall.js --twenty                               # PLANS-SAMPLE.md: twenty plans to read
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

Next (H1): the Xanadu spec that draws a programme, on `core/modhouse` as the temples are.
