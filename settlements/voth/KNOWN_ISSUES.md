# settlements/voth: known issues

The source library's own known issues are in `README.md`, "The source library (`src/`) and the first Voth". Started by the
2026-12-07 sweep (`SWEEP-2026-12-07.md`).

- [ ] **The foreign bundle (`foreign.py`) hit FileNotFoundError** when Dalab's own fragments moved to `kits/dalab/src` (3dfc6d2bf).
  Fixed in 68e0c3da3 (`foreign.py` `up`). The rebuilt page then fails verify: the Dalab and Yuni embassies are not drawn, and
  the Arena walk stops at a ledge. The 12-05 pages are still committed, and Voth is left stale on purpose. Any build that reads
  another build's `src/` by path can break the same way (`foreign.py`'s three bundles; Ys's `INPLACE` list).
  **2026-12-08: the city page is rebuilt and committed** by the as-built fixes (`asbuilt/REVIEW.md`, "The rerun"), which
  could not be checked on a stale page. The Arena walk was `verify.py`'s own route (it walked from the last flight's head
  straight at the stair house's door, back down the flight: fixed there). The embassies are still 4 of 6 and `verify.py
  --assert` still fails on that alone: Dalab and Yuni do not fit on the Foreign deck (`HANDOFF.md`, "Still failing": a
  design call in `15-vc-tune.js`, the city-layout work's file), as they did not on the 12-05 page's sources.
- [ ] **The city page grew 47 KB on a rebuild with no Voth change** (2026-12-07): `main`'s committed page was already behind its
  sources. Check the page against its sources before reading a diff as your change.
- [ ] **The canton furniture batches are plain meshes with no name**: the as-built probe indexed them as walls and ran out of
  memory until its Voth adapter read `userData.kind` (338f400b1, `claude/longsong-asbuilt`). Name or mark furniture batches.

## The cantons' interiors, after the as-built fixes (2026-12-08; `asbuilt/REVIEW.md`, "The rerun")

What the rerun still finds, all in the Palace's plan and all older than the fixes. Each is a gap in the plan (the
blueprint's sheets or the suites), not a drawing fault, and each wants a design call before code:

- [x] **Eight terrace exits ran on through raised garden bands** (the Palace's `exit_Palace_0`, `1`, `2`, `7`, `8` and `9`,
  the Temple's `exit_Temple_0` and `1`): 40 m and more out across the terrace, the bands' stone 1.52 m deep in the
  tunnels (the review's "upper rooms drawn 1.5 m over the record"). **Shortened to the tier's face** (owner, 2026-12-08;
  `VC.faceOut`): the portals stand in the tier's wall. The Temple's north entrance (`exit_Temple_2`), which had stopped
  20 m inside the stone, comes out at the face the same way, under the mass on that face (3.3 m over the terrace).
- [ ] **A door at a tier's face opens onto a closed walk.** Each garden band is a platform 1.52 m high and 30 to 37 m
  wide that rings its tier a step out from the face; the walk between face and band is 1.2 to 1.4 m wide and the band
  closes it all the way round. A walker takes a step of 0.7 m and a drop of 1.4 m, so
  from these nine doors there is no way up onto the band, and none from the band down to the promenade beyond it. The
  old tunnels were barred at the same line. Wanted: steps from the walk up onto the band at each door, and steps or a
  ramp from the band down to the promenade (the garden's paths): a look the owner should choose.
- [ ] **Islands with no way in** (28 records the as-built walk cannot reach):
  - the "Loggia of the Ruler" ([-380..-332] x [680..720]) and the gallery of the "Hall of the Ancestors" beside it on
    storeys 12, 13, 15 and 17 (14 records): nothing adjoins them and no stair reaches them;
  - the throne room's two long balconies on storeys 9 and 10 (`hall.9.335.0`/`.1`, `hall.10.350.0`/`.1`): the gallery's
    strips do not meet at the corners, and no stair rises to them. Four rooms (`Palace.bp9.15`, `bp9.16`, `bp10.15`,
    `bp10.16`) have their only door onto one of them;
  - the judgment hall's far gallery strip on storey 9 (`hall.9.336.1`), and `Palace.bp9.44`, whose only door (at -414, 798)
    opens off the gallery's line into the hall's void, 9 m over its floor;
  - three slivers of the "Ministry of the Fleet and Harbours: corridor" on storeys 5 to 7 (`hall.5.210`, `6.251`, `7.292`:
    3 m by 60 m, what is left of the corridor after the rooms were laid) and the "Secret Stair foot" on storey 0 (`hall.0.3`).
- [ ] **Five doors onto a tall room's gallery are not cut in its wall** (`Palace.bp9.15` and `bp10.15` onto the throne
  room's balcony; `bp10.5`, `bp10.6` and `bp10.8` onto the foyer's gallery on storey 10): a tall suite hall's wall is one
  full-height box, cut only at its base storey's doors (`VC.intWalls`, the halls' pass). The blueprint's tall rooms are
  walled storey by storey, each storey cut at its own doors; the suite's tall halls want the same, and then the
  decoration's wall test (`VC.intWallCover`, which wants one box behind a piece from its foot to its top) has to read a
  wall standing in stacked pieces, or the tall rooms lose their banners.
- [ ] **No lintels**: a door cuts its wall to the wall's full height (`VC.intWalls` `line()`), in every canton.
- [ ] **A gallery strip of the foyer lies under the second grand flight** (`hall.9.333.7`: the flight's underside stands
  at 68.1 m there, the storey's ceiling at 72.27 m): true to the plan, and low at the flight's foot.
