# Erewhon's citadel and the Pleasure Dome of the Bay, as built: review (2026-12-07, fixes rerun)

A reading of `tools/asbuilt` run on `settlements/xanadu/dist/erewhon.html?interiors=1`, adapter `erewhon`: the nine
citadel buildings on `kits/interiors/sets/xanadu-citadel.js` (`xa_cit_*`, kits/xanadu 78n) and the Pleasure Dome of the
Bay (78c/78d), rooms as 89y planned and furnished them. `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.png` are
the sheets. This file sorts them into what is wrong in the build and what is the tool's reading.

The first run (origin/main 9280ab8dd) found 531 things; the fixes on `claude/citadel-asbuilt-fixes-f037b1`
(`tools/asbuilt/FIX-PLANS.md`, plan 2) were rerun on the rebuilt page with this branch's tool: 318 findings, 163 rooms,
3,771 pieces, 1.66 M triangles. The folders are now named by unit alone (`palace`, not `palace.1`).

| building | rooms | pieces | doors not cut | unclaimed | height | other doors | reach |
|---|---|---|---|---|---|---|---|
| The Pleasure Dome of the Bay | 31 (21) | 868 (755) | 0 | 22 (59) | 28 | 54 onto no room (tool), 1 into a wall, 3 out onto unclaimed | 0 |
| The Sultan's Palace | 46 | 1068 | 0 (74) | 46 | 45 | 7 out onto unclaimed | 0 |
| The Grand Vizier's house | 13 | 405 | 0 (22) | 1 | 13 | 1 out onto unclaimed | 0 |
| The Court Temple | 5 | 131 | 0 (8) | 11 | 5 | 1 out onto unclaimed | 0 |
| The guard's barracks | 13 | 146 | 0 (20) | 0 | 12 | 1 out onto unclaimed | 0 |
| The Master of Mines' house | 13 | 264 | 0 (20) | 0 | 12 | 0 (1 into a wall) | 0 |
| The Treasurer's house | 13 | 312 | 0 (20) | 0 | 12 | 1 out onto unclaimed (1 into a wall) | 0 |
| The Chancellor's house | 13 | 288 | 0 (20) | 7 | 12 | 1 out onto unclaimed (1 into a wall) | 0 |
| The envoys' house | 13 | 262 | 0 (20) | 0 | 12 | 1 out onto unclaimed (1 into a wall) | 0 |
| The palace kitchens | 3 | 27 | 0 (4) | 3 | 3 | 1 out onto unclaimed | 0 |

(First-run counts in brackets where they moved.) No piece stands off its floor or outside its room, no two room records
overlap, and every room the records furnish holds pieces.

## 1. The citadel's inner doorways (208 "not cut"): FIXED, it was the leaves

78n cuts every planned door (`xcPlan`: an opening op on the wall line, the arch head, and `IZDOOR.leaf` where the door
is not an opening). What the tool met 0.04 m short of the door line was the shut leaf: 69e5's leaves are KIT items
(`vDoorLeaf.*`, `vDoorGlass.*`, `vDoorHw.*`) baked by `settlements/xanadu/src/30-kit.js` into instanced meshes with no
name, so the adapter could not tell them from wall. `kbake` now names them as core/door names its leaves (`door leaves
<item>`, `userData.doorLeaves`); the rerun reads 0 doors not cut. The as-built checks session's tool now also skips them
by geometry, so pages built before the change read the same.

78n also counts its doors for `tools/harness.py`'s `doors-cut` assert (`globalThis.KDOORCUT.citadel`: planned, cut,
uncut and the first twelve with why), K1 of plan 3.

## 2. The Dome's rooms: FIXED, on their plan outlines

The Dome's item (`kits/interiors/sets/xanadu.js`, `PD`) now draws every roofed room on its outline (78c's rects at the
inner wall faces, 0.32 m in): the Hall of Feasts inside its piers, its arcade and the gallery over it as U rooms of
their own, the L rooms (music room, kitchen, consorts, hospital, box, stores), the favourites' C round the rotunda, the
bath court and the pool court; 31 rooms, every inter-room door with its target, the piers, planters, basins and water
as fixtures. The 1,134 m² hall and 924 m² bath court that no room claimed are claimed. Of the 22 unclaimed left, the
ground storey holds only pockets of 4 to 12 m² (wall ends, the two porch bays at z -100.8 beside no room); the rest are
the dome's upper levels over the hall (146 m² at y 188.3), which no room should claim.

Three kinds are new: `xc_dome_feast` (the feast without ceiling lamps under a 41 m dome), `xc_dome_pool` (benches,
planters, lamps and braziers round the water) and `xc_dome_pass` (nothing: the stairs' flights fill them, and the
vestibule's alcoves, below).

## 3. The Dome's street doors "into a wall" (28): FIXED, the same leaves

The second face the first run met was the leaf (78d hangs it at the wall's centre). One door still runs into something:
the favourites' arch onto the spiral stair's head upstairs (`favourites>stairR#1`, 0.32 m beyond its wall line). 78c
cuts that wall for both storeys (the rotunda is a double room), so the likely blocker is one of the rotunda's drum panels
or the stair head's balustrade in 78d `xdomeStairs`; **open**, for the Dome's builder.

## 4. Tall pieces in the ceilings: FIXED (81 pieces), and the "shell inside" findings explained

The citadel's banded and tiled rooms are pointed barrels springing up to 4 m under the record's top, and the muq rooms
hang a muqarnas cornice 0.95 m deep round the walls (78n `xcCeiling`). The furnisher knew only the flat top: checked in
node with the real catalog, 81 pieces stood into the vaults (cupboards and screens at the springing, hung lamps from
the crown line). A room may now carry its vault (`kits/interiors` 20-rooms `IX.normVault`/`IX.ceilAt`, turned with the
item in 48b-sets); the placer keeps a standing piece's top under it over its whole footprint and hangs a lamp from the
lowest the vault comes over it (45-placer `vaultLow`). `sets/xanadu-citadel.js` gives the 36 vaulted rooms theirs by
78n's own rule. After: 0 clipping, the required pieces as before (`kits/interiors/tests/test-vault.js`).

The 155 "shell inside" findings stay, and are the vaults and cornices themselves (faces 1.3 to 2.4 m under the
record's top), not a fault; the Dome's at 176.16 are its lit clerestory glass.

## 5. The dars' street doors were sealed: FIXED (found by this rerun)

With the inner doors read open, reach saw the four ornate dars (mines, treasurer, chancellor, envoys) cut off whole:
their street door ran into "mesh 0.29 m beyond its wall line". 78n `xcDar`'s street portal laid its zellige frame as one
4.6 x 4.6 m panel over the doorway. It is now a frame round the opening the plan cuts (jambs and a head over the
door's width and height), the carved yesería panel above it. Reach now finds every room of every building.

## Still open

- **The vestibule's alcoves are sealed (the Dome, builder).** The music room's and the kitchen's doors toward the North
  Door open into alcoves beside 78b `xpTunnel`'s barrel that the barrel closes off; the builder draws no floor there.
  The records keep them as rooms (`alcoveW`, `alcoveE`, kind `xc_dome_pass`, unfurnished) so the doors have somewhere to
  go. A fix opens the barrel's flank at z -50 onto each alcove: it changes the North Door's look, so it is the owner's
  call.
- **The spiral stair's head upstairs** (section 3).
- **The vestibule's ceiling** reads 9.5 m under its record (`H19`): the tunnel's barrel is lower than the funnel's
  14.5 m; harmless (the lobby takes no tall pieces).
- **The palace's forecourt strips and the temple's drum** (46 and 11 unclaimed, as before): look, probably leave.

## What the tool may misread here

- **The Dome's 54 "onto no room" doors** are its 0.64 m walls: the probe steps 0.6 m past a door, so it lands in the wall
  between two rooms on their real outlines. The as-built checks session's adapter now gives each door its gap
  (`claude/asbuilt-checks-d324df`, `xanadu.base.js`): run with it, the page reads 0 onto no room, 0 into a wall and 0 cut
  off (its working copy also read most pieces over a void at the time, reported to it, so this file cites this branch's
  tool).
- **"Out onto unclaimed" (17)**: street doors coming out under the portal's hood, the gate passage or an arcade roof.
  Every one was there before or is a hood over a street door; none is a room anyone is missing.
- **The arcade's and gallery's height findings** (ceiling at 212.76): a U room's centre is in the hall, under the dome.
- **The alcoves' "unfurnished"**: their kind furnishes nothing by design.
- Walls are the kit's instanced items, read per instance; the page draws no interior shell separate from the outer one.
