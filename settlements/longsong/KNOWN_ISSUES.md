# Longsong — known issues

- [ ] **The sun's arc is the page's, not the compass's** (2026-11-11). The page's frame is turned 28.6 degrees onto the
      Bīruk al-Ghaym's line (`LS.SITE.rot`), and the sky's landmarks are turned with it (`LS.pageBearing`), but the sun
      (`LS.sunAt`, `SUN_NOON`) is still drawn in the page's frame as it was composed, so its noon is 28.6 degrees west of true
      north. Turning it would move the light on the White Palace's face; it waits for the owner's eye.
- [ ] **The 4.21 site's notes** (PLAN.md section 1, below its new head) describe the old stream and apron; the shapes the
      plan authors (the rock, the terraces, the pond) were kept and fitted to the river site (2026-11-11), not redesigned.
- [ ] **The festival's dance** (`89y`, `68`): the festival changes from week to week (2026-10-20: four programmes in turn,
      `LS.FESTIVAL.programmes`, core/simulation's week the whole four-week cycle: the cham, the procession, the great
      debate, the valley's day; the valley's turnout and the camp pitched to match, `LS.CAMP.pitched`), the cham's masks
      are the dance's three (the black hat, the deer, the skull) and the butter lamps burn in brass bowls. Still: the
      dancers turn on the library's walk clip and a turning pose (no dance clip in core/charactermodels yet), and the camp
      pitches its tents on the same twenty slots (a share of them each week), not a new layout.
- [ ] **The crowd's detail** (`40d`, `68`, `69`): the nearest 24 are figures, everyone else out to 170 m one of the 16
      commonest outfits baked still and drawn instanced (core/charactermodels `KCharCrowd`: standing, four frames of the
      walk, sitting cross-legged), past that the placeholders. The baked looks have no faces of their own and do not
      sway; a walker's frame follows the clock, not the ground it covers, so the feet slide a little. People are kept
      apart where they are drawn (68: a shoulder's width, eased, half a metre at most), not by the sim, so two on one path
      still queue through each other's place in it. Indoors (2026-10-20) they walk the rooms: every room of the palaces and
      the ward is in the walk graph by the doors 40c records (none patched: the loggia's stair, the Hall of Hours' and the
      Observatory's doors on the wings' roofs, the stair house, the Eastern Watch's stair to the keepers' mess are
      records), round the furniture (the bake's walks on the placer's free cells: `LSIX.walkOf`, `LSS.walkOf`), up the
      stair rooms' flights (`r.flight`, drawn the same by 87) and on the ward courts' galleries; a room's people are
      drawn when its floor is. Still: the vault's rooms are one node each, and a room whose bake is stale is crossed by
      its middle until the bake is redone (`bake_interiors.py`). The world day is 72 real minutes, so a walk across the
      ward takes most of a world hour.
- [ ] **The interiors** (PLAN.md P4; 2026-10-20 a third pass): every storey the shells draw has its rooms (653, and the ward
      courts' yards and galleries), the depths' pieces are the placer's, the Cistern of the rock is built, a room's
      windows are cut through its inner walls to the facade, the courts' upper storeys open on a gallery round the court
      (64 draws the decks, rails and the stair down), a stair room's flight rises to the floor over it, and the Unmaking
      Room keeps what waits to be unmade along its walls. Still: a window lets the hour's colour in, not a view (the
      facade's opening is painted dark from outside); the Oath Room's, the Sealed Library's and the Warden's gate's pieces
      are drawn by hand (they are the rooms' architecture: the lectern, the stacks, the gate); a flight is drawn up to its
      floor's ceiling, the floor over it not cut for it.
- [ ] **The ward is not on core/city**: its rows are the blueprint's rectangles drawn by the kit. Porting it (lanes,
      lots, infill) is PLAN.md P6; no occupancy grid of its own was written.
- [ ] **The valley road** is a track drawn on the ground from the page's west edge to the bridge: the open world has
      no road network in the Oidong Valley yet to join.
- [ ] **The stream's western valley**: the page's stream runs west (`LS.STREAM_FLOW`) on a level that only falls; the
      model's 4 km land climbs about 10 m along it west of the pond, so its bed is cut there, its sides at 1 in 6 (a valley
      up to ~10 m deep at the page's edge). The far terrain beyond the page shows the model's own land and water: a step at
      the seam seen from far off. A finer cut of the region (the model's river at its own resolution) would end it.
- [ ] **The strip fields drape the model's land**: the east and west fields lie on the apron's gentle slope (a mesh over
      the ground, lifted 0.14 m with a polygon offset); the south terraces and the tea garden have level treads cut and
      built (45: `TERRACES`) with stone risers. The fields go through the year (2026-10-20: `LS.FARMS.YEAR`, 84 days;
      each annual crop ploughed, sown, grown, ripe, cut and in stubble, drawn from `F.stage`; the clock panel's season
      button), but no one is seen at the work, and the winter has no snow.
- [ ] **The herds** (`85`): the yaks and the dzo walk their pastures on core/biome's walker, their legs in the Fauna
      kit's walk (2026-10-20: each kind baked at six phases of it, a walker drawn from the phase its distance walked puts
      it in). Still: they walk without pausing; none stops to graze on the way.
- [ ] **The valley's villages are drawn, not lived in** (core/hamlet, 40h and 85h): their 585 people are a census, not
      core/simulation actors. Their houses with a room are furnished (2026-12-07, 85i on core/hamlet/rooms: the liner,
      the catalog's pieces, the walk through the door, the room's lamp and the sun shut out while the eye is in, 89x/89z);
      the Singing Gjar's chapel (`xa_temple`) is the interior set's five rooms on three storeys, up its stairs (the set
      form, core/hamlet/rooms/README.md), drawn on the kit's first variant. Its main room's Qiblai orrery is left out
      here (85i names it, `_hamletRooms.absent`): this page's furniture bundle has no Qiblai culture, and adding one would
      reach the monastery's own furnishing (57a falls back to any culture); the open world's page and Godot draw it.
      The rest of the buildings (pens, mills, the temple's court) have no inside. Their buildings are all the Xanadu kit's (2026-10-20: the kit has the pens, the
      corral and the dairy, `xa_pens`, `xa_corral`, `xa_dairy`; core/hamlet's `xanadu` row still declares their boxes for a
      host without the kit), the windmills' rotors turn (the kit builds the mill without them, `XAK.rotors` says where they
      stand) and each house's door is lit after dusk.
- [ ] **The export to Godot** (94-ls-export.js on core/export): the buildings, the depths and the villages go as buckets
      (ARCH's meshes by material, with the volumes they stand in), the flora as items, the ground sampled (no field: 45); the
      depths' own shader (lit by their lamps alone) goes plain, its lamps not yet as lights; the interiors' rooms and the
      walk floors (KWALK) are not sections yet (core/export has no walk section; the rooms want Yuni's interiors contract).
      core/city (the ward) and core/terrain's cavern (the depths) are not needed for it (the owner, 2026-10-20).
      Godot's `tests/export/world_test.gd` is the biome tile's test: on Longsong's case it reports three checks that
      do not fit a city (every bucket dropping vertices, where 42 of 77 lie wholly in the box; `has_tex`, the biome
      shader's flag, where a city's material sets `has_albedo`; the ground's last row and column, where `height_at`
      clamps). On the city's rules all three pass: `godot/tests/export/longsong_test.gd` (2026-10-20) checks Longsong's export
      by them, on `godot/data/world-longsong` (box -120,-60 to 120,200): the registry and flora uids recomputed, every
      bucket triangle's centroid in the box with compacted vertices, the library shader (`has_albedo`) and the biome's
      (`has_tex`), the drawn ground through every sample including the last row and column, the stage, the 196 glows and
      the two still waters, each with a negative; all 46 pass. Godot's glTF import compresses the buckets' vertices to 16
      bits, which moves them by up to 7 mm (every case: `krator/world_import.gd` could turn it off if seams show).
- [x] **Fixed 2026-12-08** (`claude/longsong-pillars-bowls`): the bowls are a closed profile now and verify passes; the
      pages that carry the table are rebuilt. The issue as it was:
      **verify's "no mesh drawn inside out" fails on the village rooms' ceramic** (2026-12-07, after the village rooms
      were merged): the village houses' furniture batch (85i) holds no ceramic but the three celadon bowls of the catalog's
      `xanadu_caravan_folding_tea_table`, each an OPEN lathe (`krator-master-furniture-xanadu.js`, its profile only the
      outside up to the rim), so every face of that mesh faces out and down (2.1 of 3.5 m2) and from above its culled
      inside lets the eye through. In the monastery's batch the same bowls are outweighed by other ceramics, which is why
      it passed there. The fix is in the catalog (a closed profile: the foot, the outside, the inside back down to a
      floor), but 31 builds read that file and several inline interiors bakes that it would make stale (a stale bake is
      left out of the page), so it waits for its own round: the fix, every bake that takes the catalog, the rebuilds, the
      baseline.
- [x] **Fixed 2026-12-08** (`claude/longsong-pillars-bowls`; oidong_test 101/101, the walk 87 links, 475 m): the cause was
      not the planter but the columns. 57a gave each a 0.7 m fixture where 87 draws a 0.84 m plinth 0.3 m high; with the
      placer's 0.25 m agent the baked walk passed 0.28 m from the plinth, and the walker (0.30 m) stepped onto it and caught
      on the shaft. A column's fixture is now the plinth and 0.1 m round it (1.04 m; the ward's posts keep 0.7). The issue as
      it was: **Godot's oidong_test: the walker stops in the Hall of Pillars** (2026-12-07): "a walker walks from the Great
      Gate up the avenue and the Great Stair into the hall of pillars" stops on the link `W:base.k-1.pillars#0#2 -> #0#3`,
      at (2.4, 35.8, 13.2) of the page, short of (2.9, 35.5, 16.7): the sim graph's straight link runs through the
      furnished middle of the hall (the planter at (2.05, 15.25) and its neighbours, 57a's layout round the hour drum).
      The pieces and the graph are the same as on `claude/longsong-asbuilt-fixes-769473` (e68191cea), whose runs did not
      include this test, so it is likely older than the 12-07 merge. The other 100 checks pass; the monastery's own
      navmesh test (oidong_monastery_nav_test) reaches the hall and 684 of 702 rooms.

## The as-built run's open findings (2026-12-07)

`asbuilt/REVIEW.md` is the list after the third run (236 findings, from 363 and 263). Open and known: both gatehouse
pylons, the Eastern Watch's roof storeys and the drum's cone are space no record claims; the caravanserai's and the
Geomancers' stair rooms have their way out to the court under the low half of the flight; 7 rooms are short of a
required piece in the bake (the verify allows 13). The record splits `FURNISH-PLAN.md` proposes are not done (section 8
there).

**Godot's navmesh (2026-12-07).** `oidong_monastery_nav_test` passes: 684 of 702 rooms from the Great Gate, every
route. Out of reach still: the base's lower storey (`base.k-2.*`, 8 rooms) and the two keepers' cells, `rw.k2.map-room`,
`wp.k4.cells-iw.b16` and `-ie.b16`, one room of the Hall of Forms and four of the lay village; not looked at. The nav is
baked on 80 m tiles from x -390 (a 160 m tile over the palaces passes Recast's vertex limit and bakes empty), and the
map takes about five minutes to sync (the test waits for the Deep Stair's head, up to 900 s).

**The palaces' accents are the Order's saffron** (the owner, 2026-12-07): `LSP.order` (#c8601a, core/sockets' field for
the Order of Historians) on every band, coping, stair wall and pavilion rail that was maroon or palace red. The band is
lsBlock's, so the Order's houses in the ward have it too. The Red Palace's red-ochre wall face stays red.
- [ ] **From the 2026-12-07 sweep** (`claude/longsong-drum-fill`; the blueprint fixer e68191cea; the village interiors aef597ca7;
      none on `main` yet):
      - **Verify fails two checks after the 12-06/07 merges**: wood and brick faces wound downward (57 % and 53 %), and
        `colpaint` and `mural` packed but never sampled. Re-check after the Longsong merge (73fd04ab5) and its rebuild.
      - **Seven rooms log "door has no walkable cell"** in the bake, the same on the fixer's branch, so older than the merges.
        (2026-12-08: Longsong's verify passes every check on `claude/longsong-pillars-bowls`.)
      - **The Hall of Pillars' walker stops** and **the inside-out ceramic**: fixed 2026-12-08, see the two entries above.
      - **Still open from the fixer**: the gatehouse pylons, the Eastern Watch's roof storeys and the drum's cone are space no
        room record claims; two stair rooms have their exit under the low end of the flight; the navmesh misses `base.k-2.*` and
        the keepers' cells, and must bake on 80 m tiles (a 160 m tile over the palaces passes Recast's vertex limit and bakes
        empty).
      - **The Qiblai orrery is left out of the village rooms**: Longsong's furniture bundle has no Qiblai culture, and adding one
        would change the monastery's furnishing (57a falls back to any culture).
      - **The Grand Library and the village rooms both took fragment `85i`** in a merge; renamed to `85j` (7f70d9833).
      - **`godot/data/world-longsong/world.glb` keeps showing as modified**: it is a raw file under the LFS pattern. Never commit
        it; `git checkout --` it.
