# core/hamlet/rooms — the village houses' furnished rooms

The village houses (core/hamlet's Xanadu row, the Oidong valley's Qiblai-and-Xanadu mix, the open world's villages) are the
Xanadu and Qiblai building kits' pieces. Their bodies are drawn whole by the kits (the web's `XAK`, Godot's packs
`godot/data/kits/<kit>.glb`); this module gives each house kind its **ground storey's room, furnished**, and the walk in
it, once, for every host, so the web pages and Godot furnish the same room.

| File | What |
|---|---|
| `kit_rooms.py` | each house kind's ground storey from the Godot kit packs' manifests (`lighting`: interior box, floor, ceiling fixtures, doors) → `kit-rooms.json` (committed; the packs are git-ignored). Run after a repack. The Singing Gjar's chapel and chapter house are in the **set form** (below), from the Xanadu interior set |
| `bake_rooms.js` | furnishes every room with kits/interiors' placer (`ROOM()`, `furnishRoom`) over the master catalog (the runtime adapter, offered only pieces Godot's catalog pack draws), three seeded layouts a kind, and routes the placer's own nav (`IX.life`) from the street door to every usable piece → `rooms.json` here and `godot/data/hamlet-rooms/rooms.json`. `--check` exits 1 when either is stale |
| `test-rooms.js` | the bake is current; every kind furnished (its programme's required pieces, a home's bed, hearth and container); THE FLOOR (every piece on the floor, in the room, under the ceiling, none in another or in the doorway); THE WALK (every route from the door, in the room, clear of every floor piece, every target reached). Each with a negative. `tools/test_all.py` runs it |
| `50-hamlet-rooms.js` | `KHROOMS` (`[G data]`: no THREE, no DOM): a lot `{id, key, x, y, z, ry}` in the world: `seat`, `liner`, `walkBoxes`, `floorPoly`, `steps`, `pieces`, `routes`, `lamp`, `inside`; for a set also `treads`, `strips`, `lamps`, `lampAt`, `roomAt`. A page inlines rooms.json as `KHAMLET_ROOMS_DATA` before it |
| `godot/krator/hamlet_rooms.gd` | `KratorHamletRooms`, the Godot twin: the same seat, liner, collision (the walls cut at the door, the floor slab, a box a floor piece), entry flight, footing, a lamp a room, the furniture from `catalog-props.glb`, and `open_doors` (the kit's leaf stands open and is no obstacle) |

## The frame

A room is in its house's own frame: origin at the plot centre on the ground, +z the front; a lot turned by `ry` as
`Basis(UP, ry)` (local (u, v) → (x + u cos + v sin, z − u sin + v cos)), the kit packs' and `XAK`'s frame. A house picks
its layout by **FNV-1a of its id** (both engines), so a house has the same room on the page and in Godot.

**A home's hearth.** The placer takes any stove or brazier for a `cottage`'s hearth, so `bake_rooms.js` keeps from homes the ones
that neither warm nor cook for a family or that belong to a trade (`NOT_HOME`: censers, the smokehouse rack, a bakery's oven,
forges, kilns, furnaces, beacons). `bake_rooms.js --out FILE` is a trial bake; an argument it does not know is refused.
Re-bake after a change to the furniture or the placer: `test-rooms.js` fails until it is done.

## The set form: the Singing Gjar's chapel and chapter house

`xa_temple` (the Order's chapel) and `xa_monastery` (its chapter house) are many rooms on several storeys, not one ground
storey. Their rooms are the **Xanadu interior set's** (`kits/interiors/sets/xanadu.js`, the plans main's hollow packs are cut
from): `kit_rooms.py` instantiates the set's item as the packs do (seed 0, in the lot's frame) and adds what the set does not
know, the kit's own body round it (`SET_KIT`: its masses, where its doors come out, its plinth or terrace, its great stair,
the chapel's portico deck the kit leaves open), from the kit's builders (`kits/xanadu/src/77-xa-sacred.js`) and rays on the
drawn page. The record carries, in the lot frame, every room with its doors; the **liner** as quads (the walls gapped at
every door, the passages, floors and ceilings less the stairwells, the wells' sides); the **solids** (the masses less every
room, passage and well, by height bands) and the voids they were cut by; the walk's floors and strips (the set's stairs, the
kit's flights); the stairs' **treads**; a **lamp a room**; and its main room's one-room fields (`box`, `floor`, `door`, `outer`),
so a host's one-room checks read it unchanged. `bake_rooms.js` furnishes every room by its own programme and routes the
set's nav, up its stairs, from the street doors the kit draws. The hosts draw a set from the kit's first variant (the
chapter house's others lose a wing or add a storey). The chapel: 5 rooms on 3 storeys; the chapter house: 13 (the hall on
its terrace, 3 storeys; two wings of cells, 2).

## What a host does

1. **Seat the house** with `seat(lot, H)`: its floor over the highest ground under its room and its door, so the ground
   never comes up through the floor (the valley seated houses on their lowest ground, burying the uphill side up to 2.6 m;
   the Longsong page sampled five points of `terrainH`, under the drawn ground). Draw a footing down to the lowest ground.
2. **Draw the liner** inside the kit's body (`liner`): the room's floor, its walls facing in with the street door's gap,
   its ceiling, and the passage through the body's wall to the door the kit draws.
3. **Draw the furniture** (`pieces`): the catalog's pieces (the web: `KratorFurniture.batch`; Godot: `catalog-props.glb`).
4. **Wall it for the walker**: the room's walls and every floor piece solid, the door's gap and passage open, the floor
   walkable, the entry flight from the door down to the ground (`walkBoxes`, `floorPoly`, `steps`; Godot: `colliders`,
   `steps`). Do not block the whole house: that was why no walker came in.
5. **Light it** (`lamp`, `inside`): a walled room hangs one lamp (its box's centre, 0.45 m under the ceiling; `lamp`
   gives `[x, y, z, range]`), drawn lit. While the eye is `inside` a walled room, the host eases in the lamp and a cool
   daylight at the door (by day), and shuts most of the sun and the sky's light out, as a room's walls would; out of
   it, all of it eases back. The textures are the library's (the open world: `KMAT` sets plaster, wood, stone; Longsong:
   ARCH's lime render and wood). Longsong: 89x (`LS_INDOOR.h`) and 89z; the open world: 88t (`_hamletRooms.indoor`);
   each `verify.py --assert` checks the light inside a room and, the negative, outside its door.

Hosts: `settlements/longsong` (85h seats, 85i draws; `verify.py --assert` checks the floor, the walk and the door, with a
negative), the Oidong valley (`godot/oidong/ov_village.gd`; `oidong_test`), the open world's stream villages
(`godot/krator/stream_villages.gd`; `tests/export/oidong_village_rooms_test.gd`), and the open world's page
(`openworld/oidong-highrift` 88t: its villages seated and furnished; its place export is to carry them to Godot's places: owed, its `KNOWN_ISSUES.md`),
and `openworld/xanadu-oidong-highrift`, which reads that 88t in place over the same `KHAMLET_ROOMS_DATA` (the Xanadu kit's rooms) and
runs the same `_hamletRooms` checks in its `verify.py --assert` (the owner, 2026-12-08).

## Known limits

- 35 of the 37 kinds get the same room from all three seeds, so two houses of a kind are furnished alike.
- Ground storeys only, but for the set form; an upper storey is not furnished. Kinds with no room in the packs (the granaries, the wayside
  shrine, the sorting shed, the Qiblai shrine: a niche or no ground-storey door; main's hollow packs, 2026-12-07) are drawn solid as before.
- The taverns (`xa_teahouse`, `qb_brewhouse`) get their table and counter but not their seats: the placer finds none it
  can put round the table in the room the packs give (`test-rooms.js` allows it).
- The kits' bodies are solid in places inside (the poor houses most): the liner is drawn just inside the interior box,
  which hides what is behind it from within, but a body piece that crosses the box shows through.
- The set rooms the Godot catalog pack cannot furnish whole: the chapel's study has no chair (the pack has none) and the
  chapter house's library no shelves (neither of the pack's two fits); the full catalog furnishes both (`test-rooms.js`
  allows these two by name). Owed: a chair and a narrow shelf in `catalog-props.glb`.
- No people in the rooms yet: the routes are what the sim will walk them on.
- The passage runs straight out from the room's door. Where the pack's door stands to one side of it (`qb_butcher`: past
  the room's end) `kit_rooms.py` takes the door where the passage meets the body's face, so the walker leaves through the
  body a little beside the kit's leaf. Where the pack's only ground-storey door is deep inside the box (`xa_mid_b`: a
  court's door) the room's own door, on its face, is the street door: the body has no opening drawn there.
- core/walk's blocks are axis-aligned: a turned house's walls are cells, fine (0.1 m) in a band next to the room and
  coarse (1 m) behind it, each tier set back by how far its turned cells reach (`walkBoxes`), so no box comes into the
  room. `test-rooms.js` check 5 walks every kind at four turns.
