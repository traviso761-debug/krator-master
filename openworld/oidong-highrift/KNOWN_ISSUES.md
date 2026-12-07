# The Oidong Valley and the High Rift: known issues

## The Godot-native valley (`godot/oidong.gd`, `tools/valley_land.py`, `tools/bake_valley.py`; 2026-12-01)

- [ ] **The valley's land is past the scale model's cells by design, and the model has taken half of it.** The owner
  asked for "a combination of a high walled rift valley and a himalayan valley ... walled off from the world by the tall
  mountains on each side". The model's walls climbed 2 km in their first 16 km, so from the floor they stood 5 degrees
  over the horizon. `valley_land.py` spends the same rise early (`WALL_P` 2: a point at a fraction f of its rim's height
  stands at 1 - (1 - f)^2 of it), raises the floor's edges as foothills (to 420-680 m at the wall's foot) and redraws
  the first 2.3 km of each wall as two fault scarps and their benches. **Scale model edit 44** (2026-12-01, the owner:
  "yes, edit"; `tools/scale-model/edit_544_oidong_valley.py`, on this branch, for the scale-model queue to re-run on the
  integration line) wrote that into the model INSIDE THE OIDONG VALLEY'S POLYGON, drawn to the local rim: the foothills,
  the benches and the lower walls are the same; the walls 6-10 km from the river stand 1,879 m over the floor in the
  model now (530 m before). **What still differs:** the Godot valley measures its walls against rims 40-70 km back, in
  the Ricochet Peaks and on the north rim, so beyond the polygon its far land stands 1-5 km over the model's, and
  lifts the Ricochet craters west of px 1306 with it (seen only as the far wall from the valley; a Godot Ricochet build
  must not take this land). Taking that into the model would lift the craters edit 37 tuned. **The owner, 2026-12-01:
  "Leave the craters"**: the model's land beyond the polygon stays as it is, and this difference stands by decision. The
  valley's tools read the model as it stood before the edit (`godot/data/oidong-valley/region/model_base.npz`), so the
  stations' bakes do not change with it. The High Rift (east of px 1286-1326) is left to the model.
- [ ] **The scarp under the Cataract is new land too.** The model lets the valley's mouth down to Xanadu's floor on a
  15 % ramp; the valley's land has it in three cliffs and their ledges (the first the Cataract's fall, about 1,150 m), and
  the Cataract station cuts a cauldron 560 m in radius and a canyon out to the first ledge. The web region's cut
  (`src/48-world-site.js` OHR_CUT, a 1,166 m fall into a 232 m pool) and this one agree on the fall's place (region x
  -609,955, z -71,585) and nearly on its height (1,137 m), not on the canyon's shape. Strongbow's face (its 900 m step, 4 km
  north) is not cut in the Godot valley yet.
- [x] **The valley's rain is its own, and the model has it now.** The model had 330-960 mm on the floor and less above
  (a median 188 mm over the polygon). `bake_valley.py` writes a walled valley's rain into each station's climate bytes
  (700-1,200 mm on the floor, a cloud belt of up to +900 mm centred 1,300 m over it, drying above 3.5 km), so the floor
  is meadow and the lower walls forest. Scale model edit 44 wrote the same rain into the model inside the polygon
  (median 1,004 mm), and the classes after it.
- [ ] **The water's work shows the lattice in places.** The erosion routes water to one of eight neighbours on a 500 m
  lattice (a fixed jitter on the choice); on long even slopes it draws parallel gullies a cell apart and some dead-straight
  reaches. A station's becks are Guari's swales on the 32 m ring and are straight too where the ground is flat (the
  Cataract's table). Wants a finer pass at the stations (the same `erode()` on the 160 m and 32 m rings).
- [ ] **Three stations.** `longsong`, `cataract` and `mirror` (the High Rift by Lake Verdigris). Owed: the High Rift's
  head (the pass), the Opaline staircase where the High Rift opens into the valley, a lake-shore station on the 2,000 m
  lake, a bench village's.
- [ ] **Longsong's fifteen villages: the sites are ACCEPTED (the owner, 2026-12-01: "sites are fine"), and the region's
  plan has not followed yet.** `tools/valley_places.py` picks a site for each on the Longsong station's own baked ground
  (`godot/data/oidong-valley/longsong/hamlets.json`: within 9 km, of the kind its name is read to mean: the river's
  terrace, a tarn's shore, a spring, the hills' foot, a bench's lip, a knoll), and `godot/oidong/ov_village.gd` draws
  them with their fields. The model's land edit is made (edit 44, the first entry here: the floor, the foothills and the
  lower walls the sites stand on are in the model now). Owed, in this order, each its own piece of work: the edit's
  re-run on the integration line (the scale-model queue); the region's re-cut on the edited model; the region's ring
  (`src/48-world-site.js`, `LS.RING`) at the accepted sites, re-fitted to the web region's own relief (a knoll of the
  Godot station's 32 m bake is not in the web region's land: the kind of site and the place hold, the metre does not);
  the sim's books and its year test; the web page's re-bake. The hamlets are placement only: no people and no roads
  between them (their houses have furnished rooms: the Godot valley's `ov_village.gd` and the page's 88t, 2026-12-07,
  core/hamlet/rooms; the Singing Gjar's chapel and chapter house are the Xanadu interior set's rooms on every storey, up
  their stairs, the set form, drawn on the kit's first variant, the page's furniture bundle taking the Qiblai culture for
  their orrery and seat). The set rooms' furniture lacks a chair in the chapel's study and shelves in the chapter house's
  library: Godot's catalog pack has neither (core/hamlet/rooms/README.md, "Known limits"). The two kit packs are git-ignored, so a checkout without them draws the valley's own kit's
  pieces and the fields, and plans the rest.
- [ ] **The villages' kits are a mix by count, not a designed village set.** The owner, 2026-12-01: "villages should
  [be] drawn 66% qiblai 33% xanadu and Order bldgs get saffron trim". Two buildings in three of every hamlet are the
  Qiblai kit's (its cube houses, trades, shrines, the gate temple, the wheel house), one in three the Xanadu kit's (the
  farmhouses, dairies, mills, boat sheds, the white monastery); the yards (farmyard, pens, corral, orchard, ponds,
  racks, the ghat, the dugouts) are Xanadu's and stand outside the count. Qiblai's is a city kit: its houses are row
  houses standing free here, their party walls blank. The Order's buildings take saffron on their frieze bands,
  valances and awnings (a material copy at draw time, `ov_village.gd` `saffron_of`; the packs are unchanged), and the
  native chortens' bands are saffron.
- [ ] **The kits' stand-in plants are swapped for the valley's own; their crops and their people are not** (the owner,
  2026-12-01: "swap out all stand-in flora from kits with real flora"). The two kit packs carry the plants the kits draw
  when no biome is loaded: a tree is a post and five leaf balls, a cypress two cones, a flower bed or a window box small
  balls, the orchard plot a grid of posts and balls. In the valley none of those surfaces is drawn
  (`ov_village.gd` `swap_standins`: 9 surfaces over the pieces in use), and where each stood one of the valley's species
  stands at its height (`ov_flora.gd` `planted`): 98 orchard trees (cherry or haze blossom, one species a plot), 70 of
  the orchards' shade trees (maple or camphor), the yards' trees, 37 flower beds and boxes. Each plant's place is read
  from the pack's own geometry (a ball or a cone is a connected piece; pieces within 1.6 m are one plant). **Left:**
  a yard tree's post still stands inside the real trunk (it shares its surface with the house's timber); the farm
  piece's barley (`xa_farm`: slabs in the thatch family, with its stooks and stack) is not swapped, because the valley's
  flora library has no crop plant: the fields the scene lays itself are the field shader's rows; and the kits' standing
  figures (the family `fig`) are people, not plants, and are still drawn.
- [ ] **The Oidong village kit is a first set** (the owner, 2026-12-01: "make a unique oidong village kit to supplement
  the other kits"; `godot/oidong/kit/`, its README). Godot-native, twelve pieces: three farmhouses, a cottage, a byre,
  a haystack and a hay rack, prayer-flag poles, and the Order's mani wall, village temple, gate chorten and water
  prayer wheel; and the hill hamlets' fields cut into terraces. Its pieces stand in every hamlet beside the two kits'
  (107 in the fifteen), outside their two-to-one count. Not in it yet: interiors, doors that open, people, lamps, a
  cantilever bridge, a watch tower, a dzong; its windows are dark panels, not openings; its flags do not move. It is
  not a three.js kit: the web region cannot draw it.
- [ ] **The shrines are stand-ins.** `ov_shrine.gd`'s whitewashed chorten and prayer flags stand by each seat, on the
  cauldron's rim, at the head of each hill hamlet's lane and on the shrine sites of `hamlets.json`; the Order's own
  architecture is not a kit. The passes are found and recorded (`tools/valley_passes.py`,
  `godot/data/oidong-valley/passes.json`) but not cut as tracks. Strongbow's elevator is a record only.
- [ ] **A cliff on a heightfield stripes.** The cauldron's and the canyon's walls stand at 67-84 degrees on 4 m and 32 m
  cells: seen along the wall, the columns of long triangles shade in vertical bands. Wants the wall as its own mesh.
- [ ] **Esper's and Guari's fog lines do nothing.** `esper.gd` and `guari.gd` set `sky.preset["air"]["fogDensity"]`;
  `krator/sky_model.gd` reads the preset's top-level `fogDensity` (0.00011), so both scenes run at the standard preset's
  fog, five to seven times what their comments intend. The valley sets the key that is read. Theirs to change (their
  looks were judged at the thick fog).
- [ ] **The plants are the kit's species standing in for a Himalayan valley's.** The Oidong kit has no rhododendron, no
  jacaranda and no rice (its brief was "no paddies"): the owner's references show all three. Haze blossom and cherry
  stand where jacaranda and rhododendron would; the terraced fields are not built. New species go in `biomes/oidong`.
- [ ] **The second fall is not drawn.** Below the cauldron the river runs over the first ledge and stops at the next
  cliff's edge (about 900 m more to fall).

- [x] **The roads are laid** (2026-11-11), bridged over the rivers (core/world 42b, 88b), so their fill buries none:
  the Order's road up the valley and the staircase (`guide`; the straight line had taken it over 6,000 m), and the
  Sultanate's road down the valley to Strongbow.
- [ ] **Three sites are not on the scale model's list.** The Singing Gjár, the Mirror Grange and the Caldron House are
  `"model": false` rows in `openworld/SITES.json` (their own pixel). Add them to
  `tools/scale-model/model/src/60-settlements.js` once the open-world sites session's Qiblai move has landed.
- [ ] **The places' village rooms are not exported yet** (2026-12-07). The page furnishes and lights every village's
  houses (88t; `verify.py --assert`), and Godot's streamed villages draw theirs from core/hamlet/rooms
  (`stream_villages.gd`; `tests/export/oidong_village_rooms_test.gd`), but the villages inside a place's 1:1 box (Longsong's
  fifteen, the Gjar's) get their rooms only from the place's export, and that export was not re-made: run from the
  textured page, `godot_case.py --only places` came out at 3.5M triangles for Longsong (1.5M the run before, the
  difference mostly flora and unlabelled ground, not the rooms) and wrote a 0-byte `world.glb`, and the Gjar's grew
  from 47 to 278 MB. The places stay at the last committed export. Find why the place capture doubled, then re-export
  and put the places check back in the rooms test (count the `village rooms ` group labels in Longsong's world.json).
- [ ] **Longsong is in two regions.** `openworld/xanadu-oidong-highrift` still plans its first three villages. Drop it
  from that region when it is recut.
- [ ] **The High Rift kit grows only its floor.** It has no trees (the Mirror's larch is a station kin, off by default),
  and the bladed quartz on the fissures' walls (`HRIFT.combs`) needs walls the world does not model. The vents' heat is
  a profile picked by distance (`src/49`), not KTHERM's bake.
- [ ] **The Order's buildings are the Xanadu kit's pieces.** Its chapter house is `xa_monastery`, its scriptorium
  `xa_guild_gold`, its relic works `xa_guild_alch`; the Vein Camp's adits (`xa_adit`) are pending boxes. The Order's
  own architecture (Longsong's `62-ls-arch`, battered stone halls) is not a kit yet.
- [x] **The Singing Gjár's purpose and the two accessory houses**: confirmed by the owner (2026-11-11: "keep as
  proposed").
- [ ] **Longsong Monastery in the Godot-native valley (`godot/oidong/ov_monastery*.gd`, 2026-12-01):** M1–M5 built and verified (`tests/oidong_monastery_nav_test.gd`, `tests/oidong_monastery_full_test.gd`): 20-tile navmesh baked (201,811 polygons, 104 stair/portal `NavigationLink3D` bridges, 606/700 rooms reached from the Great Gate, Deep Stair collar trimmed), 16-light live `OmniLight3D` lamp pool, meadow sward restored on unpaved monastery lawns/gardens/orchards, 1,494-person embodied sim layer (`ov_monastery_sim.gd`, 32-slot `KratorSimCrowd` LOD pool, 0 box NPCs, 651 beds assigned), 3 hero stations (`WORLD_STATION_PLACEMENTS["longsong"]`) + 5 trailside setpieces (`ov_monastery_props.gd`), turning Procrastinator wheel, and 7 hostile rigged `extraplanar` charactermodel NPCs (`ocular_umbra`, `clockwork_aeon`, `ashen_calamity`, `ophanim_seraph`, `neutrino_phantom`, `singularity_archon`, `vox_solus`) held under faded, red-shifted `temporal_frozen` status (`ov_temporal_freeze.gdshader`) as long as `procrastinator_intact` holds. **Owed:** ~520 additional dormitory beds upstream in `settlements/longsong/src/87-ls-interiors.js` (remaining 599 residents sleep on mats in their rooms until then); 94 narrow-door/isolated cells not yet bridged on the 0.2 m navmesh; `godot/data/characters/pieces` and `sq80bzd7ep-monastery` are git-ignored and must be linked in fresh worktrees.
- [ ] **Strongbow**, the Ancients' cliff arcology, hangs in the scarp between the Oidong Valley and Xanadu, 3 km north of
  the cataract by which the valley's river leaves (px 1001,1596, its top on the lip at about 1,400 m; the owner,
  2026-11-11: "right on the xanadu-oidong border - the same cliff the cataract is on - so that it offers a real advantage
  to anyone using its elevator", after moves to the east end and to the north-west wall the same day). The scarp falls
  about 3,100 m to the Xanadu floor over some 20 km (5.1 px 1001 to 991), steepest (1,300 m in 4 km) at px 994-996. It
  is a site and a road's end only: the arcology is the Strongbow session's. The cut was widened west for it (box from
  px 976, origin px 1306,1634), so every world coordinate moved 10 km from the earlier frame.
