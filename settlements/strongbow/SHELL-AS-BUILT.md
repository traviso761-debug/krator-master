# Strongbow's shell as it stands in the open world (measured 2026-12-30)

The other papers in this folder describe **the page** (`kits/ancients/dist/strongbow-today.html`, retired). The open world has the same design at 69 % of its size, put up by `godot/xanadu/xa_strongbow_mount.gd`, with an inside
of its own (`godot/strongbow/sb_rooms.gd`). The two agree on where things are and disagree on what is in them. **Before you plan a room, read here what the open world's shell leaves you**; what a page's paper says of a floor, a stair or a
court may not be there.

Everything below was measured on the mount's own colliders, without the open world's land, by `godot/strongbow/tools/stand_in_cliff.tscn` (section 8 has the commands). Nothing of it is a plan. The house drawn in
`floors/T3-devisers.svg` is a plan, on this shell.

## 1. Frames

- **Page metres** (`P`): x along the face (north is -x), y over the foot, z out of the face. All papers, `layout_dump.js`, the constants of `sb_rooms.gd`, and every number you give to the stand-in.
- **Scene metres** (`S`): page times 0.6919. What a person walks on. The stand-in prints these.
- The mount's node is turned to the scarp: its +x is south, its +z looks out of the face, to the west (compass 259).
- Angles round a terrace: 0 is south, 90 west (out of the face), 180 north, 270 into the rock. **Drawn from above with north up, west is on the left.** The sheets that `tools/asbuilt` draws for the page carry its default
  north arrow, which is wrong for Strongbow: on them up is into the rock (east) and left is north.

## 2. The foot

| What | Measured (S unless marked P) |
|---|---|
| **The lobby** | 83 m across; floor at 0.1, roof at 25.8, with a round opening 52 m wide in it. The first drum hangs 3.2 m over that roof: a slot of daylight all the way round, 163 m long |
| **The core** | a hollow white tube 19.4 m across, open at the top (24.8); L1 runs in it |
| **The great stair** | **ends in the air.** Its last tread is at 25.0 (P x -25, z 133). Over it, 4.1 m higher, lies the first drum's floor, and that floor is closed: its only hole is L1's, 4.2 m across. The page has a stair from there into drum 6.1; the open world has none |
| **The terminus hall** | of the 185 m, 80 stand (P x -177 to -62): 48 m wide, about 14.5 m high at the crown. The rest lies crushed under the fallen lower hull, whose pieces are hollow |
| **The three foot blocks** | hollow boxes 16.5 m high, the largest 68 m wide |
| **Under the podium** | nothing. No cistern, no vault: the ground is filled to the floor (`bay_h` in the mount). The paper's vaults (P y -12, 12 high, x -330 to 160, z -8 to 262, entered from the Cistern Pavilion at -50, 225) would have to be dug, and that changes the mount's ground |

## 3. The drums

Hollow, each one room high, with no floors of their own: 6.1 and 6.0 are 20.8 m high, 5.1 and 5.0 17.3, those above 16.6; inner radius 24.4 to 24.9. `sb_rooms.gd` puts 22 storeys into the lowest four (6, 6, 5, 5, of 24 equal
rooms each). Above them nothing has a floor: the burned run (4.1, 4.0) and the outcasts' drums (3.1, 3.0) are empty tubes. The two burned drums are closed below and above, and to each other: no hole in any floor or lid of theirs
(`--map=-70,48,2,120,207,6;-70,48,2,120,180,6`). The page's plan has a stair between them and a sealed one from T2 into the lower.

## 4. T1 and T2

- **T1's deck** is one closed disc with drum 5.1 3.0 m above its middle. Under it, unused and unnamed, lies a round hollow 97 m across, 3.2 m high in the middle and 5.9 m round that; L1 goes through it.
- **T2's court** is the roof of drum 5.0, 3.2 m under the deck, and drum 4.1 covers all of it, 3.05 m above the deck. No sky.
- **T2 has a hole.** Between the court and the ring, on the side of the rock (toward 232 degrees), a crescent up to 9.1 m wide, about 450 m² of it, is open for 102 to 107 m down: onto the roof of the foot's back block, 16.5 m over the foot, and the ground beside it. Nothing stops a visitor there today.

## 5. T3

Heights over the ring's floor (P y 231.6). Radii from the terrace's middle (P -34, 84).

| Level | What | Radius | Height |
|---|---|---|---|
| The deck | open, 8.7 m wide before the ring's front | 39.7 to 48.4 | 0 |
| The ring | 30 wedges of 12 degrees; wedge *i* stands at 0.66 + 12 *i* degrees; the way through is wedge 0. One wedge: 87 m², 8.3 m wide at the deck, 5.7 at the court, 12.4 deep | 27.3 to 39.7 | floor 0, ceiling 2.9, roof 4.7: 1.7 m between them are empty |
| The covered walk | a cloister along the court, under the same roof | 25.4 to 27.3 | 0 |
| **The court** | **the roof of the burned drum 4.0**, 3.2 m lower than the ring | to 25.9 | -3.2 |
| **The hollow under the ring** | a saucer, open to the court and otherwise unused: 3.1 m clear at the court's level, 118 m² a wedge; below that a bowl | 25.9 to 42.4 | -3.2; the bowl's floor -5.9 at the drum's wall, rising to -3.3 at 42.4 |
| The burned drum's own wall | stands in that hollow | 24.9 to 25.9 | |
| **The neck** | a closed, leaning tube from the court to the drum above. Its walls lean 23 degrees: a white slope to the north-west, an overhang to the south-east | 16.6 | middle at the court's floor, at the ring's floor (6.6, -4.0) from the terrace's middle, at its head (12.8, -7.6) (south, west) |
| **The outcasts' drum 3.1** | hangs over the court and part of the ring | 25.9 about (12.8, -7.6) | underside 3.0, top 19.7 |

- **The sky.** The drum covers about 60 % of the court. Open are 904 of 2,341 m² inside the ring: a crescent 12.4 m deep due west, 16.3 m at the most toward 149 degrees. Over that there is nothing for 186 m. Wedges 4 to 21 have
  nothing above them either; wedges 0 to 3 and 22 to 29 lie partly under the drum.
- **The court's floor** is 2,026 m²; the neck takes 866 of it.
- **The ways:** L2 stops on the south deck at radius 53, L3's frame stands at 25 degrees, radius 49; the girder bridge to the wall lifts leaves the north edge, the bridge to the empty east gallery the south one.
- **The burned drum 4.0** below: a tube 24.9 m in radius from -3.2 down to -19.8. The page's plan gives it six floors, 2.77 m apart; the uppermost but one lies at -5.95, level with the bowl's floor outside its wall.

**Where the page's plan differs** (`src/33-sb-rooms.js`; load it as `test-sb-rooms.js` does): it has a floor over T3's whole court at the ring's height; its way through the ring is at 110 degrees, not at 0; and it has what the open world
lacks, a door in the neck and two barred stairs. In heights and metres from T3's middle (south, west): the door at 107 degrees (1.8, 11.9 out); `sb.sp.4.0.neck.up` from (-3.3, -1.3) at -5.95 up to (7.6, -1.3) at 0, "barred: sb.sp.4.0 to T3";
`sb.sp.3.1.neck.dn` from (3.7, -3.9) at 0 up to (9.2, -3.9) at 3.0, "barred: T3 to sb.sp.3.1".

## 6. What the page's own as-built says of T3

`tools/asbuilt/asbuilt.py` reads what a built page draws, not the open world. For the retired page and T3 alone it gives 523 findings, 522 of them the same as in the committed `asbuilt/findings.json`: 495 surfaces nobody has claimed, 24 rooms taller
than their record, 2 places with the shell inside a room, 2 doors not opened (`sb.T3.ring.r14`, `r15`). The 24 taller rooms are the empty 1.7 m over the ring's ceilings, so the page's drawing and the open world's shell agree on the roof.

## 7. A mirror at the plateau's edge: which places it reaches

`light_lines.js` reckons this on the plan's records, `--beam` with rays against everything that is built. For a mirror 3 m out and 6 m over the brink, 71 places every 10 m along it (P x 100 to 800):

| Place (P) | Places that reach it, by rays | by the plan |
|---|---|---|
| T3's ring, the middle of its west front, at eye height (-34, 239, 132) | 26, from x 550 to 800 | 25, 560 to 800 |
| T3's deck before it (-34, 232.5, 150) | 51, from 300 | 53, from 280 |
| T3's deck, south-east (24, 232.5, 104) | 27, from 540 | |
| T3's court, its western edge (-34, 227.5, 117) | 17, from 640 | |
| the same court 4 m further in; its other sides; T3's north decks | 3; none; none | |
| T2's deck, its outer edge (-34, 173, 137) | 10, from 710 | 7 |
| T1's deck, its outer edge (0, 110.5, 192) | 61, from 200 | 62 |
| the plaza (0, 3, 230) | 63, from 180 | 64 |
| the lobby's roof (0, 38, 178) | 4 | |

The two ways agree to within three places. Of the 26 that reach the ring, 12 (x 550 to 660) look through the frame of lift L3: when its cage passes, their light goes out for a moment (*reckoned*).

## 8. The commands

From the repo's root, each through a lane, about half a minute each; every one quits by itself. In PowerShell quote the bare dashes: `'--'`.

```bash
LANE='python3 tools/harness.py lock --lane auto --stall 20 --desc'
STAND='godot --headless --path godot res://strongbow/tools/stand_in_cliff.tscn --'
# how much room there is under and over a height, in decimetres: x0,z0,x1,z1,y[,step], several with ;
$LANE "strongbow: T3's levels" -- $STAND "--map=-104,14,36,154,233,5"
# the building cut through as it stands, a drawing a cut: name:x0,z0,x1,z1,y0,y1[,step]; --with adds today's storeys
$LANE "strongbow: a cut" -- $STAND "--section=T3:-34,150,-34,14,200,262" --out=<absolute folder> --with=T3
# which places of the plateau's edge see this point
$LANE "strongbow: a beam" -- $STAND "--beam=-34,239,132"
# the same on the plan's records, without Godot
node settlements/strongbow/light_lines.js -34 239 132
# the page read as it is built: a quarter of an hour for one terrace without a graphics card, and silent for long: --stall 40
git lfs pull --include="kits/ancients/dist/strongbow-today.html"
python3 tools/harness.py lock --lane auto --stall 40 --desc "strongbow: the page as built, T3" -- python3 tools/asbuilt/asbuilt.py kits/ancients/dist/strongbow-today.html --adapter strongbow --units sb.T3 --no-snap --no-png --out <folder>
```
