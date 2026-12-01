# The Oidong Valley and the High Rift: known issues

## The Godot-native valley (`godot/oidong.gd`, `tools/valley_land.py`, `tools/bake_valley.py`; 2026-12-01)

- [ ] **The valley's land has gone past the scale model's cells, by design.** The owner asked for "a combination of a high
  walled rift valley and a himalayan valley ... walled off from the world by the tall mountains on each side". The model's
  walls climb 2 km in their first 16 km, so from the floor they stood 5 degrees over the horizon. `valley_land.py` spends
  the same rise early (`WALL_P` 2: a point at a fraction f of its rim's height stands at 1 - (1 - f)^2 of it), raises the
  floor's edges as foothills (to 420-680 m at the wall's foot) and redraws the first 2.3 km of each wall as two fault scarps
  and their benches. The floor, the lakes and the rims keep the model's heights; between them the land is higher than the
  model's by up to a quarter of the rim's height. **The scale model wants the matching edit** (the scale-model edit queue),
  or the web region and the Godot valley disagree about the walls. The High Rift (east of px 1286-1326) is left to the model.
- [ ] **The scarp under the Cataract is new land too.** The model lets the valley's mouth down to Xanadu's floor on a
  15 % ramp; the valley's land has it in three cliffs and their ledges (the first the Cataract's fall, about 1,150 m), and
  the Cataract station cuts a cauldron 560 m in radius and a canyon out to the first ledge. The web region's cut
  (`src/48-world-site.js` OHR_CUT, a 1,166 m fall into a 232 m pool) and this one agree on the fall's place (region x
  -609,955, z -71,585) and nearly on its height (1,137 m), not on the canyon's shape. Strongbow's face (its 900 m step, 4 km
  north) is not cut in the Godot valley yet.
- [ ] **The valley's rain is its own.** The model has 330-960 mm on the floor and less above. `bake_valley.py` writes a
  walled valley's rain into each station's climate bytes (700-1,200 mm on the floor, a cloud belt of up to +900 mm centred
  1,300 m over it, drying above 6 km), so the floor is meadow and the lower walls forest. The model's rain raster wants the
  same change before the web region can agree.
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
  them with their fields. Owed, each its own piece of work: the region's ring (`src/48-world-site.js`, `LS.RING`), the
  sim's books and its year test, the web page's re-bake; and none of it can be done on the model's land as it stands,
  because the sites were picked on the Godot valley's land (the walls, foothills and benches of `valley_land.py`), which
  the scale model does not have yet (the first entry here). The model's edit comes first. The hamlets are placement
  only: no people, no interiors, no roads between them, and the packs are git-ignored, so a checkout without them plans
  the hamlets and draws only the fields.
- [ ] **The villages' kits are a mix by count, not a designed village set.** The owner, 2026-12-01: "villages should
  [be] drawn 66% qiblai 33% xanadu and Order bldgs get saffron trim". Two buildings in three of every hamlet are the
  Qiblai kit's (its cube houses, trades, shrines, the gate temple, the wheel house), one in three the Xanadu kit's (the
  farmhouses, dairies, mills, boat sheds, the white monastery); the yards (farmyard, pens, corral, orchard, ponds,
  racks, the ghat, the dugouts) are Xanadu's and stand outside the count. Qiblai's is a city kit: its houses are row
  houses standing free here, their party walls blank. The Order's buildings take saffron on their frieze bands,
  valances and awnings (a material copy at draw time, `ov_village.gd` `saffron_of`; the packs are unchanged), and the
  native chortens' bands are saffron. A village set of the Qiblai kit (a farmhouse, a byre, free-standing houses with
  four faces) would be the kit's own work.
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
- [ ] **Strongbow**, the Ancients' cliff arcology, hangs in the scarp between the Oidong Valley and Xanadu, 3 km north of
  the cataract by which the valley's river leaves (px 1001,1596, its top on the lip at about 1,400 m; the owner,
  2026-11-11: "right on the xanadu-oidong border - the same cliff the cataract is on - so that it offers a real advantage
  to anyone using its elevator", after moves to the east end and to the north-west wall the same day). The scarp falls
  about 3,100 m to the Xanadu floor over some 20 km (5.1 px 1001 to 991), steepest (1,300 m in 4 km) at px 994-996. It
  is a site and a road's end only: the arcology is the Strongbow session's. The cut was widened west for it (box from
  px 976, origin px 1306,1634), so every world coordinate moved 10 km from the earlier frame.
