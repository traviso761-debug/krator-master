# Procedural guild halls and mercenary halls: two proposals (2026-12-07)

The owner asked (2026-12-07), after the modular temples and Qiblai's grand chapels: "give me proposals for procedural guild
and mercenary halls", and answered section 7's questions the same day ("1. one 2. xanadu 3. yes 5. reuse 6. yes": marked
there; question 4 is open). **H5 is built** (2026-12-14, the owner: "do h5"): section 11, the halls in Godot. **H0 is built** (2026-12-07): `core/hall` (`KHALL`), the programme as data with its rules, a
test and twenty text plans (`core/hall/README.md`, `core/hall/PLANS-SAMPLE.md`). **H1 and H2 are built** (2026-12-07, the owner:
"do h1", "and h2"): section 8. **[owner]** marks what is on record (`LORE.md`, `core/region/MERCENARIES-SCOPE.md`);
everything else is proposed. Section 6 has the questions whose answers change the design.

## 1. What both are, in one line

    KHALL.hall({kind, rank, culture, seed})  ->  a record: a programme of rooms and yards, each with a counted capacity,
                                                 wrapped in masses, with slots a kit fills with its own parts

A temple is one hall and a throne. A guild hall or a mercenary hall is a **programme**: several rooms and a yard, each there
because the body that owns the building does something in it, and each sized by a number (members, apprentices, soldiers,
tons, coin). So the generator is two layers, where the temples have one:

| Layer | What | Where |
|---|---|---|
| the programme | what the building must hold, by its owner's kind and rank: rooms, yards, the one thing a visitor remembers, and the counts. Culture-neutral, `[G data]` | proposed `core/hall` (`KHALL`), on `core/modhouse` |
| the kit's spec | frames, slots, parts and rules in one culture's own forms, drawn through that kit's helpers | each kit, as `kits/xanadu/extra/88w` is for the temples |

The programme does not know what a wall looks like; the kit's spec does not decide how many bunks a company needs. A kit
that has no spec yet keeps its fixed halls (section 2), and a town mixes both, as the modular houses mix with the fixed.

What carries over from the temples as built: the record on `core/modhouse` (frame, style, slots, rules, edits by slot id),
tiers on the `wealth` axis, rooms as records with stable ids, the layout as data (`XTEMPLE.hall`), seats counted from real
spots, **the lights as records with the rule that nobody works in the dark** (`XTEMPLE.lights`: proposed to move the rules
and the Godot rig's contract into core as `core/lights` when the second user arrives, which this is), and the Godot export
(`kits/xanadu/tools/godot_chapels.py`, `godot/krator/temple_lights.gd`).

## 2. What stands today

Fixed halls, one def each, drawn by hand (found by key across the kits):

| Culture (kit) | Guild halls | Mercenary, muster, barracks |
|---|---|---|
| Xanadu | `xa_guild_farm`, `_mine`, `_gold`, `_alch`, `_mason`, `_spicer` [owner: "Farmers, Miners, Goldsmiths (the richest house in the valley), Alchemists, Masons, Spicers"]; Qiblai `qb_guild_spice`, `_mason`, `_gold`, `_lodge`; scrap `xa_scrap_guild_hall`, `_salvage` | `xa_muster`, `xa_barracks` |
| the Iron Republic (Highlands) | `hl_rep_guild_smith`, `_scav`, `_rocket`, `_mech`, `_farm`, `_astro`, `_alch`, `hl_rep_kontor` | `hl_rep_guild_merc` [owner: the Mercenaries' Guild], `hl_rep_muster`, `hl_rep_barracks` |
| the Free Clans (Highlands rustic) | `hl_rus_guild_lodge` | `hl_rus_mercenary_bourse` (the Free-Company Tolbooth [owner]), `hl_rus_muster`, `hl_rus_barracks` |
| Iziz (Vernacular) | `vern_farmers_guild`, `vern_beast_hunters_guild` [owner: "trophy hall with a great skull"]; Pylon `pyl_salvagers_guild` | `vern_barracks`, `vern_mustering_ground`; "the Watch", an Ancient police station [owner]: drawn in Iziz's city as `anc_mercenary_guild`, with the Reliquary as `anc_salvagers_guild` (`settlements/iziz/src/77-anc-guilds.js`), their floors planned by hand in `kits/interiors/sets/iziz-ancient.js` (corrected 2026-12-07: this cell said "not drawn") |
| others | Dilihan `dil_guildhall_peristyle`, Jimjam `jj_guild_hall`, Tabisti `tb_syndic_guildhall`, Marr `mar_navigators_guild`, Hykkousoi `hyk_navigators_guild`, `hyk_pearlmongers_guild`, Silkhead `sl_guild_square`, `sl_silk_bourse`, Kulanewa `kl_karum_guild_thermae` | `kl_karum_mercenary_keep`, `tv_legion_muster_hall`, `zj_muster`, `sl_watch_barracks` and a barracks in most kits |

So a guild hall today is one building a guild a culture, the same in every town. Two towns of Xanadu have the same
Goldsmiths' house; a village's is as large as the capital's.

## 3. Proposal A: guild halls

### 3.1 The programme

A guild is known by **its trade** and its hall by **its rank**. The trade gives the rooms nobody else has; the rank gives the
size.

| Rank | Where | Members seated | Has |
|---|---|---|---|
| lodge | a village, a works | 8 to 20 | one hall that is also the counting room, a store, a yard |
| hall | a town | 30 to 80 | the members' hall, the wardens' room, a counting room and strongroom, the trade's own room, a yard and gate, the porter's lodge |
| great hall | a capital, the guild's seat | 120 to 300 | all of it, and a court, a chapel or shrine to the trade's patron, a banquet hall over the members' hall, guest chambers, the archive of marks |

Common to every guild (the counts are rules, as the temples' seats are):

| Room | What is in it | Counted |
|---|---|---|
| the members' hall | benches down both walls facing each other, the wardens' table across the head, the guild's banner and its chest of three locks | a seat a member: the town's census of that trade's masters (`tools/trades_census.json`, the kit's trades table) |
| the wardens' room | the table, the seal press, the books of marks | a warden's seat for each office the guild has |
| the counting room and strongroom | the counter with its grille, the scales; behind it the strongroom | **real storage** (`godot/krator/CARGO.md`): the coin and the bonded goods it can hold are what its chests and shelves hold |
| the apprentices' loft | bunks, one a bound apprentice | drawn beds, no sleeper off one |
| the board | at the gate: work offered, masters wanted, fines and marks struck off | a place a notice: the game's contracts are posted here |
| the yard | the trade's yard, with a cart gate wide enough for the trade's cart | sized by the trade's cart and its loads |

Each trade's own room, and what a visitor remembers. On record trades first; the rest proposed from the kits' fixed halls:

| Trade | Its room | The showpiece |
|---|---|---|
| Goldsmiths [owner: "the richest house in the valley"] | the assay office, a workshop of benches at the north light | the assay window on the street, where a mark is struck in public; the strongroom door |
| Alchemists [owner; the Republic's make high explosives] | the still house, apart across a blast yard, its roof light and its wall toward the hall blank and thick | the yard itself: an earth traverse between the still house and everything else |
| Masons | the tracing floor (a plaster floor the size of the largest arch they will set out) | the yard of worked stone: every moulding the lodge cuts, one of each, in a row |
| Farmers | the weigh house and the seed store | the public scale under a canopy on the market side |
| Miners | the lamp room and the ore assay; the pay table | the wall of tallies: a brass check a man below ground |
| Spicers | the sample hall (drawers floor to ceiling) and the bonded store | the drawers: one a spice the kit's crops can grow or the town imports (`kits/crops`) |
| Smiths, Forgemasters [owner: Iziz's make the mechs] | the forge court; for Forgemasters a walker bay with a gantry | the masterpiece stand: this year's masterpieces on plinths in the court |
| Salvagers [owner: "in an Ancient lab, 'the Reliquary'"] | the sorting floor and the sealed store | an adaptive reuse: the hall is fitted into an Ancient shell (section 5) |
| Beast Hunters [owner: "trophy hall with a great skull"] | the trophy hall, the flensing yard | the great skull over the high table |
| Astronomers [owner: the Republic's found the Wanderer] | the observatory on the roof, the orrery room | the orrery, turning |
| Rocketeers, Mechanics, Scavengers (the Republic's) | the proving butt; the engine shop; the yard of sorted scrap | one each |
| Navigators, Pearlmongers (the coasts') | the chart room and signal mast; the sorting tables and the diver's bell | one each |

A trade is data: `{id, rooms: [...], yard: {...}, show: {...}, hazards: [...]}`. A hazard is a rule the frame must keep (the
Alchemists' still house 12 m from any other mass; the Smiths' forge under no timber floor).

### 3.2 The frames

Four, any culture: **hall and yard** (the hall on the street, the yard behind through a cart gate), **court** (ranges round
a court, the gate in the front range: the great halls), **tower house** (the rooms stacked, the hall on the first floor
over a store: tight burghs such as Ardent), **row front** (a narrow lot between neighbours, the hall above a shop arcade).
The trade's own room hangs off the frame where its rule lets it.

### 3.3 The first three kits

| Kit | Why first | Its forms |
|---|---|---|
| Xanadu | the modular houses and temples are there; six guilds on record | the Tibetan and Persian parts the temples use, the guild's emblem tile over the gate |
| the Iron Republic (Highlands) | eight guild halls and the Kontor, the richest guild life on record | brick and timber, stepped gables, the guild's iron sign |
| Iziz Vernacular | the capital; the Reliquary and the Watch are reuse cases | plaster and orange ashlar, verdigris copper |

## 4. Proposal B: mercenary halls

`core/region/MERCENARIES-SCOPE.md` [owner's scope, 2026-11-22] has twelve traditions (`MC-01` to `MC-12`), each with a unit
size, a loadout and its taboos, and ten hiring bourses. A mercenary hall is where one of them lives between contracts, or
where several are hired.

### 4.1 Three kinds of building

| Kind | What | Sized by |
|---|---|---|
| band lodge | one band's house in a small town or on a road: a hall, a yard, bunks, a store | the tradition's unit size at its low end |
| company hall | a company's seat: the muster yard, the contract hall, the armoury, barracks, the mess, the paymaster's cage, what the tradition rides or hauls | the unit size at its high end, and its train |
| bourse | a hiring hall where several bands pitch: a hiring floor with a booth a band, the notary's and the bonder's desks, a bond vault, a muster court outside for showing a band off | the bands the scope pitches at that bourse |

The ten bourses on record are ten fixed records, as Qiblai's grand chapels are eight (`XGRAND`): Iziz's Watch, Roketstad's
Kontor, Port Mira's Exchange, Talia's caravanserai, Verge and Mungo's yards, the Two Horns muster courts (Strongbow and
Qiblai), Under-Drum, Blakhed's rim bourse, Dilihan and Shell's muster halls, and the Silkhead caravanserai with Ardent's
Tolbooth.

### 4.2 The programme, counted

| Room | What | The rule |
|---|---|---|
| the muster yard | a drill square, the standard's socket, the mounting blocks | 4 m² a soldier drawn up in close order, twice that mounted; the gate takes the tradition's widest thing (a field gun and its mules, a light walker) |
| the contract hall | the long table, the board of contracts, the company's standards hung: one a campaign | a seat an officer and one for each hirer's party; the board is where the game's contracts are read |
| the paymaster's cage | a grille, the pay chest, the muster roll | real storage: the chest holds the company's pay for the days the scope says it will wait unpaid (14 [owner: "an employer leaving a band >14 days unpaid"]) |
| the armoury | racks: one loadout a soldier, by the tradition's arms (pikes and rifled muskets, long rifles, halberds for Giants, broadswords) | racks counted against the unit; a powder magazine apart behind a traverse where the tradition carries powder |
| the barracks | bunks by section, the sergeants' rooms at the stair | a drawn bed a soldier; a Giant's is a Giant's (`1.42x`, `2.0x` [owner]) and so are the door and the ceiling |
| the mess and the stores | tables, the kitchen, the ration store | rations for the unit for thirty days at the tradition's draw (`1.85x`, `2.2x` for Giants [owner]): real storage again |
| the tradition's own | see below | |
| the infirmary, the shrine or oath place, the farrier or armourer | by rank | |

Each tradition's own, which is what makes its hall its own:

| Tradition [owner's scope] | Its own room or yard | The showpiece |
|---|---|---|
| `MC-01` the Republic's Frikompanier | the rocket wain shed and the clockwork shop; the Guild bond office | the bond: a brass plate a contract kept, none broken |
| `MC-02` the Watch and the Crater companies | a walker bay with its gantry; the sappers' store | the Ancient police station itself: cells kept as the company's lock-up (reuse, section 5) |
| `MC-03` the Yuni rifle-banners | the long gallery (a covered range the length of the lot); the water train's yard | the range, and tea, not spirits [owner: dry-law companies] |
| `MC-04`, `MC-05` the Giants | everything at their scale; the pioneers' timber yard | a doorway a human reads as a gate |
| `MC-06` the Free-Clan silk-guards | the gun park of cast-bronze field guns; stables; the cooperage | the Tolbooth's muster bell; the inverted disc kept in a locked case [owner: "turning the disc"] |
| `MC-07` the Beast Riders | raptor stables, the flyers' roost on the roof where the air is dense enough [owner: `flyPressure >= 1.35 atm`], the crab pool | the roost |
| `MC-08` the Scyvoi and Dasri outriders | a camp court, tents inside walls (`kits/tents`), salamander or camel lines | a hall that is mostly yard |
| `MC-09` the Matok wreck-riders | horse lines under a long roof; the bow shop | the ruin-breakers' tools |
| `MC-10` the corsair marines | a quay, a boat shed, the sail loft; the prize store | the hall opens on the water |
| `MC-11` the shaft pioneers and sump divers | the rope walk and the winch tower; the diving pool | the pool, deep |
| `MC-12` the Yusar hazard riggers | the wash-down lock, the drone-mule bay | the lock: nothing comes in unwashed |

A tradition is data, as a trade is. Its taboos [owner] become what the hall will not have: no slave pens in an `MC-01` or
`MC-05` hall, no spirits store in a dry-law `MC-03` one.

### 4.3 The frames

**Fort court** (ranges round the muster yard, one gate, corner towers by rank), **street hall** (the contract hall on the
street, the yard behind: a lodge), **caravanserai** (a bourse: the hiring floor in the middle, bands' booths round it, the
muster court outside the gate), **reuse** (section 5), and for `MC-10` **quay hall**.

A hall is in the kit of the town it stands in, not of the band: a Free-Clan company's lodge in Jimjam is Jimjam's
masonry with the Clans' bronze and fir over the gate. So the record takes two cultures: the host's kit for the walls and
the tradition for the dress and the programme.

## 5. Reuse: a hall fitted into what is already there

Two on record are not new buildings: the Salvagers' Reliquary "in an Ancient lab" and the Mercenaries' Watch "in an Ancient
police station" [owner]. Proposed as a frame of its own: the record takes a shell from the Ancients kit (its floors and
bays) and the programme is fitted into the bays, with the settlers' additions drawn in the host kit (a timber gallery, a
forge in the car bay, cells kept as cells). It is the harder half and can follow the new-built frames.

## 6. Steps

| Step | What | Done when |
|---|---|---|
| H0 | `core/hall`: the programme as data (ranks, the common rooms, the trades, the traditions from the mercenary scope), the counts as functions, the rules; a text plan of any hall | a node test over the trades and traditions by rank; the owner reads twenty text plans |
| H1 | the Xanadu spec: frames, slots and parts for the six Xanadu guilds at three ranks; the layout of each room; the lights from the first day | the kit's page of halls; each keeps the rules |
| H2 | the mercenary programme on the same spec: `xa_muster` and `xa_barracks` as the fixed halls it mixes with; a Two Horns muster court as the first bourse record | a company hall and the bourse on the page |
| H3 | the Republic's spec and the Iziz Vernacular's; the reuse frame, with the Watch and the Reliquary | each kit's page; the two reuse halls |
| H4 | in the towns: `core/city` lots take a hall by the town's census of the trade; `core/camp`'s bands lodge at their halls; the boards carry the sim's contracts | a town verifies with them; a band's count equals its hall's beds |
| H5 | Godot: packs, the lighting rig, a scene of halls | as the grand chapels |

H0 is data and touches no built page.

## 7. Questions for the owner

1. **One engine or two?** I propose one (`core/hall`), since a mercenary hall is a guild hall whose trade is war and whose
   yard is a drill square. Two would let the mercenary halls lean harder on `core/camp`. **[owner: "one"]**
2. **Which kit first?** I propose Xanadu, because the temple generator's parts and Godot export are there. The Republic has
   the richer guild life on record. **[owner: "xanadu"]**
3. **Rank by census, or by the owner's list?** A town's guild rank from its count of masters, with the seats on record
   (the Goldsmiths at Erewhon, the Kontor at Roketstad, the Watch at Iziz) fixed as great halls: is that right? **[owner: "yes"]**
4. **The patron shrine** in a great guild hall: the Republic's Temple of the Pantheon has "animal totems of gods and
   guilds" [owner, a placeholder]. Do guilds elsewhere keep a patron, or is the shrine the town's faith in little?
   **[not answered: a great hall's shrine stays a slot the programme may leave empty]**
5. **The Watch and the Reliquary**: reuse of a real Ancients kit shell, as proposed, or new-built halls that only look it?
   **[owner: "reuse"]**
6. **The boards**: are the guild's board and the company's contract board where the player takes work? If so they want a
   place in the quest design before H4. **[owner: "yes"]**

## 8. H1 and H2 as built (2026-12-07)

One Xanadu spec draws any programme, so the guilds (H1) and the mercenaries (H2) are one piece of work.

| File | What |
|---|---|
| `kits/xanadu/extra/88za-xh-hall-record.js` | `XHALL`, a spec on `core/modhouse` (`[G data]`): a programme set out as ranges round a yard, a room a rectangle on a storey. Two frames: `hallyard` (a lodge, a town guild's hall, a band's lodge) and `court` (a great hall, a company's hall, a bourse), with sheds behind for what is too big for a range and whatever must stand apart behind those. Rules: every room set out once and as big as asked, none overlapping, apart rooms clear by their distance, the gate, the yard, a flight and gallery to the rooms upstairs, a Giant's storey |
| `kits/xanadu/extra/88zb-xh-hall-layout.js` | `XHALL.layout` (every counted thing set down in its room: a seat a member, a bunk two sleepers, a rack six loadouts, a stall a mount, a shelf 400 kg), `XHALL.lights` (a lamp in every room, a forge's hearth, two lanterns at the gate, in the temples' light-record shape) and their rules |
| `kits/xanadu/extra/88zc-xh-hall-draw.js` | the drawer and the defs `xa_hall_lodge`, `xa_hall_town`, `xa_hall_great`, `xa_hall_company`, `xa_hall_bourse`: solid as the temples are, or cut at the ground or the upper storey to show the rooms (`o.cut`) |
| `kits/xanadu/dist/xanadu-halls.html` | the page (`python3 build.py --halls`; `python3 verify.py dist/xanadu-halls.html --assert`): the six Xanadu guilds at three ranks with three cuts each, the rifle-banners' lodge and hall and the Watch's hall (the two traditions that pitch at the Two Horns), and the Two Horns muster court, the first bourse |
| `kits/xanadu/tests/test-xhall.js` | every Xanadu guild at every rank, every tradition as a lodge and a hall, the ten bourses: set out, laid out and lit; seven negatives |

**The layout corrected H0.** Setting the counted things down showed which of H0's proposed room sizes were too small: a
workbench wants 3.6 m2 (was 2.4), a sleeper in a double bunk 2.4 (was 1.9), a mount's stall 13 (was 9), and the seed,
bonded and sealed stores, the dispensary, the lock-up, the gun park and the wain shed grew to hold what they are counted
to hold. `core/hall`'s numbers are those now, and `PLANS-SAMPLE.md` is regenerated.

Not done, said plainly:

- **The look is plain.** Whitewashed blocks, a band, windows, a gate with the owner's emblem, a gallery and a flight. No
  kit ornament yet (the temples' fronts, crowns and tile), and the six guilds differ outside only by emblem colour and by
  what stands in the yard. The trade's showpiece is drawn for the Masons, Farmers, Goldsmiths, Alchemists and Miners only.
- **Two frames of four.** The tower house and the row front are not written. (The reuse of an Ancient shell came with
  H3, section 9; Xanadu still sets such a programme out new-built and its record says the reuse is owed.)
- **Solid.** A hall is walked only in its cuts. A stand-in is drawn for whatever the catalog lacks (seats, stalls,
  shelves, guns, wains, a walker).
- **H2's mix with the fixed halls** (`xa_muster`, `xa_barracks`, the six `xa_guild_*`) is the town's to make (H4): both
  sets are on the kit; nothing places them together yet.
- The page does not light its rooms from the light records (Godot does: H5, section 11).

## 9. H3 as built (2026-12-07)

**The engine is core/hall's now.** The set-out, the layout and the lights were Xanadu's (`88za`, `88zb`); they are
`core/hall/20-core-hall-plan.js` and `30-core-hall-layout.js`, and a kit's halls are `KHALL.spec(def)` (`40`): emblems,
catalog pieces, whether it can reuse. Xanadu's `88za` is that spec and `88zb` is gone; every Xanadu record is what it was
(298 halls compared field by field with the committed code: identical but for a `role` on each catalog piece).

| Kit | Files | Page |
|---|---|---|
| the Iziz Vernacular | `kits/iziz-vernacular/extra/87hr-iz-hall-record.js` (`IZHALL`), `87hs-iz-halls.js` (the dress; `vern_hall_lodge`, `_town`, `_great`, `_company`, `_watch`, `_reliquary`) | `dist/iziz-vernacular-halls.html` (`build.py --halls`): Farmers, Forgemasters and Beast Hunters at three ranks, the sky-lances and the Gaesatai, the Watch and the Reliquary |
| the Iron Republic | `kits/highlands/extra/87hr-rep-hall-record.js` (`RHALL`), `87hs-rep-halls.js` (the dress; `hl_rep_hall_lodge`, `_town`, `_great`, `_company`, `_bourse`) | `dist/highlands-halls.html` (`build.py --halls`): Smiths, Alchemists, Mechanics, Astronomers, Rocketeers and Farmers at three ranks, the Frikompanier and a free-giant oath-band, the Roketstad kontor |
| both | `kits/iziz-vernacular/extra/87ha-vnh-hall-draw.js` (`vnhDraw`: one drawer for every kit on the Vernacular's helpers), `91v` (views), `94h` (the furnishing pass), `hall_verify.py` (the pages' checks) | |

**The reuse frame** is section 5 made exact, against the real shells rather than a generic frame of bays: `KHALL.SHELLS`
is the police station and the laboratory at the measures Iziz stands them at, and `core/hall/test-hall-plan.js` holds
those numbers to `kits/interiors/sets/iziz-ancient.js`. The Watch (the bourse `iziz-watch`, and the Watch's own company
hall) and the Reliquary (the Salvagers' hall) are on Iziz's page, solid and cut a floor at a time. What the fitting showed:

- The station's floors are 2.5 and 2.33 m at Iziz's scale. A company's barracks wants 2.6 m, so the Watch's own soldiers
  sleep in a range the settlers built behind the Ancients' yard wall; the hiring floor, the common room, the cells and the
  officers fit inside.
- The station's vehicle wing holds a company's walker bay. The bourse's stabling for 24 mounts (381 m2) does not fit it and
  stands behind; the wing is empty in the bourse's record.
- The laboratory takes the Salvagers' hall (30 to 80 members) on its three floors with room to spare. A great hall's 200
  members do not fit: four of its rooms are built on behind.

Not done, said plainly:

- **The shells are drawn to their measure, not with the Ancients kit's pieces.** The kit pages draw each shell's skin and
  floors with the Ancients core's own surfaces and concrete (the hexagon, the waved drum), the yard wall, the wing and a
  post for the tower. The decay, the glass, the arcade and the lattice tower are `kits/ancients`' builders, which the kit
  sheets do not carry; Iziz's city does. Putting these records' rooms into the city's real shells is H4.
- **Two plans of the same floors now exist**: the hand-planned rooms of `anc_mercenary_ix` and `anc_salvagers_ix`
  (nine rooms a floor, by guess) and these records (rooms from the programme). The city still furnishes the hand plan.
- **The catalog is thin for both kits.** Iziz has a strongbox and a console that serves as a desk; the Republic a counter,
  a weighing beam and a weapon rack (its forges stand taller than a storey). Bunks, racks, counters, scales, desks, forges,
  stills and pay chests are otherwise the drawer's stand-ins. Owed to the catalog.
- **The look is plain**, as Xanadu's: the dress is walls, a band, windows, doors, a gable roof, a gate with the owner's
  emblem and a standard in the yard. The trade's showpiece is not drawn in these two kits.
- Xanadu keeps its own drawer (`88zc`, written first); it is not on `vnhDraw`.
- The Republic does not reuse: its Salvagers build in brick. Pylon (a culture of the Salvagers) has no spec.

## 10. H4: the groundwork laid, and what the step still needs (2026-12-07)

The owner: "lay groundwork for 4, but don't rebuild any city pages yet". `core/hall/50-core-hall-town.js` is three joins as
pure functions, tested (`core/hall/test-hall-town.js`), called by no built page:

| Join | Laid | H4 still needs |
|---|---|---|
| a town's halls by its census | `KHALL.CENSUS` (a guild's share of the 44 census trades; proposed), `mastersOf`, `townHalls(byJob, {culture, fixed})` | a census on the town: only Voth has one (`PLAN.census.byJob`), and Voth's kit has no hall spec. Xanadu's cities (Erewhon, Qiblai) need a census, or the hall count comes from population by a rule to be agreed |
| halls as lots | `KHALL.cityKit(spec, requests)`: records under stable keys, `dims`, `civic` requests, `wrap` | `core/city` draws a lot by `kit.dims(key, v)` and a kit def of that key. A hall's footprint is its record's, so the city must take `wrap(kit.dims)` and the host must draw `hall:<trade>` through the kit's hall def with the record (`o.hall`). That is a change in `core/city`'s host fragments, which the city-layout work owns: to be asked |
| a band lodges at its hall | `KHALL.lodging(P, bands)`, `seatsOf(code)` | `core/camp`'s band has `home` but no hall: a `seat: {hall}` on the band record, and the world tick moving a band between its camp and its seat |
| the boards carry work | `KHALL.board`, `post`, `take`, `noticeFromWarrant` | `SIM.contract` does not exist (`core/region/MERCENARIES-SCOPE.md` section 1 plans it). Bounty warrants (`SIM.bountyPost`) can post today; taking a notice must pay through `SIM.pay`; the quest design must say what the player sees at a board (question 6) |

The done-when stands: a town verifies with its halls placed, and a band's count equals its hall's beds.

## 11. H5 as built: the halls in Godot (2026-12-14)

The owner: "do h5". H4 is not a prerequisite: the scene stands the halls on three streets of their own, as the grand chapels
stand in a row of theirs, and question 4 (the patron shrine) changes nothing here (the shrine stays an empty slot). The halls
are what each kit's halls page draws, so no native Godot drawer is written: the kit packs carry the kits' own drawings, as the
owner chose for Qiblai's and Xanadu's houses.

    python3 core/hall/tools/godot_halls.py --packs          # the records, the three kit packs, the props pack
    python3 core/hall/tools/godot_halls.py --check          # exit 1 when the records moved
    godot --path godot res://guild_halls.tscn -- --at=goldsmiths-upper --hour=21
    godot --headless --path godot --script res://tests/halls/guild_halls_test.gd

| File | What |
|---|---|
| `core/hall/tools/godot_halls.py` | the set (thirteen halls: Xanadu's Goldsmiths' great hall, Alchemists' hall, Masons' lodge, the rifle-banners' company hall and the Two Horns court; Iziz's Forgemasters' hall, Farmers' great hall, the Watch and the Reliquary in their Ancient shells; the Republic's Smiths' hall, Alchemists' great hall, a Frikompani's hall and the Roketstad kontor), each at the page's seed; writes `godot/data/halls/menu.json` (a pack entry a view) and `halls.json` (each hall's rooms, ranges and gate; each view's catalog pieces at their mounting heights and its lights, `KHALL.lights` unchanged) |
| `tools/kit_pack.py` | three packs, `xanadu-halls`, `iziz-halls`, `republic-halls` (`halls`, `menu_only`: the menu's entries alone); a menu entry may name its own tag; a halls pack's entry hands its kind, trade or tradition, rank, cut, seed and v to the def; `KHALL` bound in a sealed bundle. `kits/xanadu/kit_bundle.py` takes `halls=True` |
| `godot/data/halls/kits/*.glb`, `props/catalog-props.glb` | 36 protos (each hall solid, and cut at the ground storey and, for most, the upper); the twelve catalog pieces the cuts hold |
| `godot/halls/guild_halls_builder.gd` | the scene's builder: a street a kit, each hall's body then its cuts, every front on the street; the pieces; a rig of `KratorTempleLights` a view (a cut's lamps and forge hearths on layer 1, open to the sky; a body's gate lanterns by night); colliders (a body's ranges with the gate's way left open, an upper cut's floor) |
| `godot/guild_halls.tscn`, `guild_halls.gd` | the scene: `--at=<owner>`, `<owner>-ground`, `-upper`, `-gate` |
| `godot/tests/halls/guild_halls_test.gd` | headless, fifteen checks: every view a proto, every piece and light placed, the masks, the hours, the fade with distance, no overlap, a walker through the Goldsmiths' gate, stopped by a range, standing on an upper cut's floor |

Checked: every one of the 36 protos draws the record its view carries (the record's id read back from the built proto); the
headless test passes. The shots were rendered on lavapipe (Vulkan Forward+ on the CPU), not on the owner's GPU.

Not done, said plainly:

- **Solid, as on the pages.** A body is closed; its rooms are seen and walked in its cuts, whose walls are a metre high. A
  hollow hall (rooms entered through the court's doors, lit inside under the interior shader, as the grand chapels' halls)
  wants each kit's drawer to draw full walls round the rooms with their doors open: the halls' G3, not written.
- **No flight in the cuts.** An upper cut is stood on (its ground storey's boxes are the floor), not climbed to.
- **The pieces and the look are the pages'**: the drawer's stand-ins for what the catalog lacks, and the plain dress (section
  8 and 9). A hall's patron shrine is empty (question 4).
- **Not in a town** (H4): the scene is a showcase, not `core/city` lots.
