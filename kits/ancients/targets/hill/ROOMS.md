# The Hill's rooms (Stair's floorplan)

The owner, 2026-12-07: "Stair's arcology needs to have an actual floorplan and rooms that an enterprising player can raid.
give it hollow interiors on its floors mixing ancient work, agriculture, commercial and residential space, Soleri-style.
we'll knockout a certain percentage of these as destroyed and scope the rest as reclaimed and inhabited, already-looted,
with unlooted areas of varying difficulty to access or survive".

| Fragment | Tag | What |
|---|---|---|
| `8ay0-hill-rooms-plan.js` | [G data] | `HILLROOMS`: the rooms as records, their fates, the access graph, hazards, grades and caches |
| `8ay1-hill-rooms-draw.js` | [draw] | `drawHillRooms`: the walls, fittings, caches, obstacles and hazards; `hillAndRooms`, the target's builder |

`89z-rows.js` builds `hillAndRooms` (the Hill, then its rooms), and `kit_bundle.py` seals the same for a host page
(`ANCHILL`, the Catch's oasis station, which reads `ANCHILL.fn.HILL_ROOMS[1]`). The target reads core/rand
(`TARGET_READS['hill']`); nothing here calls `rng()`, so the Hill's own stream is unmoved.

## Where the rooms are

The Hill's plate on level l is roofed by the plate on l+1, set 9 m back. Behind each dwelling front there is a slot one
storey high: the deck of l under the soffit of l+1. The rooms fill it from the back of the plate (`hillRad(l)`) out to the
nearer of the dwelling front (`hillFace`) and the lip of the plate above. Past that lip, a higher plate roofs a taller space:
this is the gallery, the open double-height street along the facade, and the front rooms open onto it. A room's floor is the deck
as drawn (`hillAwnY`) and its ceiling is the soffit above it, so nothing guesses a height. A room with less than 2.2 m of
clearance is not laid.

## The plan

- **Bays.** Each level's 280 m frontage is cut into bays 9 to 26 m wide.
- **Zones.** A bay 20 m deep or more is split by the inner street (a 3 m corridor along the contour) into:
  - a front room, in the light zone on the gallery, at most 14 m deep;
  - behind the street, deep rooms in bands of about 15 m, each opening through a door into the band in front of it (a plate
    runs to 100 m deep; one deep room was a 60 m hall). A band behind one too low to stand in is shut off and not laid.
  A shallower bay has one room, with the street behind it.
- **Kinds by zone** (Soleri's mix):
  - **Front:** apartments, family courts, glasshouses, shops, market halls and eating houses.
  - **Deep:** sleeping cells, hydroponic and dark-crop halls, fabrication works, laboratories, records vaults, plant rooms and stores.
  - **The lower city's cisterns** are deep rooms below level 24.
  - **Trade:** commerce gathers by the cores, by the hairpins and in the lower 24 levels.
  - **Labs and vaults** grow more common higher up.
- **Ids.** Room ids are stable: `stair.L042.B07f` (level, bay, front), `...d`, `...d2`, `...d3` (the deep bands, from the street in).
  A room's hashes take `hk` (the bay for the front and the first deep band, so those keep their draws).

## The fates (decay > 0), in order

1. **Destroyed.**
   - Every room on a deck the kit's ruin took is destroyed (`HILL_SITE[d].lost`: the court, the landslip and the plates it tore, a core's drum, the rot holes).
   - More rooms are knocked out by a low-frequency field plus a hash until `opt.destroyed` (0.24) of all rooms are gone.
2. **Access.**
   - Every room's access cost is solved (Dijkstra) from the forecourt over a graph of rooms, inner streets, open terraces and the cores.
   - Each edge is an obstacle with a cost (`HILLROOMS.OBST`): open, door, `jammed`, `sealed` (an Ancient seal), `collapse`, `gap` (the floor gone), `drift` (the gallery silted shut), `shaft` (a dead lift), `stair`, `climb` (the 4.5 m lip).
3. **Reclaimed.** Stair's people hold the cheapest-to-reach standing rooms: `opt.reclaimed` (0.16), homes, fields and shops before works. They sit in the lower city, around level 10.
4. **Looted or unlooted.**
   - The cost is solved again, from the forecourt and the reclaimed quarter.
   - A room stays unlooted on a logistic of its cost, centred so about `opt.unlooted` (0.3) of the rest stay whole.
   - The odds are raised by a seal (2.2x), a jammed door, and the hazards looters will not face: machines 3.2x, spores 2.6x, flood 2x, heat, an unstable floor.
   - So some low rooms stay whole: a works on level 13 behind its seal with its guardians awake is access grade 1 but survive grade 4.

## What a room record carries

| Field | Holds |
|---|---|
| `kind`, `use`, `name` | what the room is |
| `zone` | `front` or `deep` |
| `l`, `b`, `s0`, `s1`, `r0`, `r1`, `y`, `h` | level, bay, lateral and radial extent, floor height and clearance (kit frame) |
| `x`, `z`, `th` | position in the kit frame |
| `fate` | `intact`, `destroyed` (with `cause`), `reclaimed`, `looted`, `unlooted` |
| `door` | the way from the street |
| `access` | `{cost, grade 1-5, way: {obstacle: count}}` |
| `survive` | `{grade 1-5, hazards}`, from `HILLROOMS.HAZ`: machines, spores, mould, flooded, unstable, dark, heat |
| `grade` | the larger of access and survive |
| `loot` | `[{good, container, n, kg}]`: whole containers, from `HILLROOMS.CACHE` by use, larger the harder the room; a looted room may keep a scrap heap |
| `folk` | reclaimed rooms only: `{n, trade}` |

The intact Hill (decay 0) takes the same plan, every room `intact`.

## Drawn

- **Walls.** Partition walls, the back wall, the street's walls with a door to each room, a wall with a door between deep bands.
  Each runs from the deck to the soffit; a fallen room breaks some.
- **The facade.** Each front room's face onto the gallery is the Hill's facade: a sill, piers and a lintel round a regular row of
  openings (windows over the sill and a door to the gallery for homes and works, an open shopfront with a counter for trade).
  What fills an opening says the fate from outside: glass (intact, reclaimed), a hung cloth (reclaimed), a shutter down (unlooted),
  a shard (looted), a breach with stubs of pier (destroyed). A kept shop has an awning.
  The kit's own one-storey dwelling front at `hillFace`, its painted panes, awnings and streaks are no longer drawn; their draws stay.
  Between the facade and the face is the gallery, an open covered street under the plates above.
- **Ceilings.** Each standing room has a flat ceiling at the soffit's lowest point over it, with ribs every 3 m: the plain
  soffit read as sky from inside. Fittings stop under it: a stack is cut short, a tall piece is cut down, and only a piece taller
  than it is deep is toppled in a looted room (a tipped partition stood 6 m up through the plate above).
- **Fittings.** Fittings by kind are kit `hiBox` pieces.
- **By fate:**
  - **Unlooted:** the cache, one container a unit.
  - **Looted:** fittings missing and toppled, litter.
  - **Reclaimed:** hangings, bedding and a hearth (`hrEmber`).
  - **Destroyed:** a fallen slab and rubble; nothing where the kit took the floor.
- **Obstacles:** a sealed door is a slab, a jammed one half open, a collapse fills the street, a drift is a bank of sand.
- **Hazards:** water (`hrWater`), spore growth (`hrGlow`), a dormant guardian, a cracked floor.
- **Their own banks:** `hrBox`, `hrEye`, `hrWater`, `hrGlow`, `hrEmber`, and a walls mesh named `Stair rooms (walls)`
  (`userData.hillRooms`).
  - **The probe** reads each room by the points the drawing hands it (`userData.probePoints`: the centre of every piece laid). It
    does not stride through 60,000 instances.
  - **A host's core/ruins watch** leaves them out. 64,000 small pieces inside the Hill's deck pieces overflow its neighbour pairs,
    and each piece is laid on its floor by construction.
  - **Unregistered rooms:** a room whose floor the kit took is neither drawn nor registered.
- **The terrace planting keeps out of the rooms.** The lip's hanging vines are not drawn (4 to 16 m long they were poles through two
  terraces and into these rooms; short, they read as spikes), and the scrub stands within a quarter turn of upright (tumbled, its cards came down through the deck). Same draws.
- **The ruin's dark backdrop is gone.** It was a black wall 5 m behind each dwelling front (`MAT.hillVoid`), faking an interior seen through the
  facade's gaps. It stood inside the front rooms, so it was removed; the gaps now show the rooms. It drew no random numbers, so nothing else moved.
- **Cost:** about 1.3 M triangles and 99 k instances at decay 1 (3,589 rooms, 3,381 drawn) (TSTAT key `hillrooms/<d>`).

## Open

- **Furniture.** Fittings are kit boxes. The catalog's Ancient furniture (`kits/ancients-interiors` recipes on `kits/interiors`) would furnish the rooms properly, through the interiors bundle the arcology targets use.
- **People.** Reclaimed rooms record their folk with no figures. The kit's stand-in figures were removed on 2026-12-06; people come from core/charactermodels.
- **Godot.** No export yet. The records are plain and keyed by stable ids, so a Godot exporter can read `HILLROOMS.plan(site, d)` as it is.
- **The gallery.** The space between the rooms and the dwelling front holds no stalls or fittings.
- **Light.** Deep rooms are dark by design (the `dark` hazard). No interior lights are drawn.
