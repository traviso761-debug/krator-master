extends RefCounted
## Longsong Monastery props integration (PLAN-MONASTERY.md M4):
##   - Hero stations (KratorHeroStationRig.WORLD_STATION_PLACEMENTS["longsong"]):
##       * Hall of Hours Vernier Water-Chronometer (longsong_hall_of_hours_clocks.glb)
##       * Printing House Scriptorium Woodblock Press (longsong_woodblock_press.glb)
##       * Chapterhouse Court Great Prayer Wheel (theodiga_great_prayer_wheel)
##   - Trailside set pieces (KratorTrailsideSetpieces, xanadu_oidong_trailside_kit.glb):
##       * Longsong_QuietVaultStele at the Warden's Gate & Deep Stair head
##       * Oidong_ZenGraniteTriadAndManiWall on the Great Gate approach
##       * Oidong_CourierRelayStele on the valley approach road
##       * Darling_PaperDryingBoards outside the Printing House
##   - Still hand-prop vignettes (KratorVehiclesLoader / catalog or hand_props GLBs if present)
## All placed as children of the monastery's case node (page frame: metres, origin at rock's north foot).

const HeroStationRig := preload("res://krator/hero_station_rig.gd")
const TrailsideSetpieces := preload("res://krator/trailside_setpieces.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const Econ := preload("res://oidong/ov_monastery_econ.gd")
const ECON_GLB := "res://data/oidong/longsong_econ_kit.glb"
const AFFAIRS_KIT := "res://data/oidong/longsong_affairs_kit.glb"
## [root, page position, yaw]: the econ kit at the sites ov_monastery_econ.gd books (its DEPOTS table)
const ECON_DRESSING := [
	# Restoration Halls & Artisans' Bench (-118, -112): the chrono-artisans' benches on the ward's ground at the depot, clear
	# of the barracks court's west wall (x -112: standing on it they found no floor and drew in a void); the valley's ground there
	# lies 1.6 m over the ward's -7.5, above the 1.4 m snap ray's start, so they drop from 4 m (an optional 4th field: snap_from)
	["ChronoArtisanWorkbench", Vector3(-120.0, -7.5, -110.0), PI * 0.5, 4.0],
	["ChronoArtisanWorkbench", Vector3(-120.0, -7.5, -114.0), PI * 0.5, 4.0],
	# Caravanserai dock (bay 140, -162): the customs tally desk; the cart yard's shelter bay beyond it
	["CartYard_CustomsTallyDesk", Vector3(144.0, -7.5, -160.0), -PI * 0.5],
	["CartYard_Bay", Vector3(132.0, -7.5, -194.0), 0.0],
	# Diplomatic Pavilion (36, -162): banners of fealty and esteem at its front corners, the tribute chests under it
	["Banner_GiftsOfFealty", Vector3(31.6, -7.5, -157.6), PI],
	["Banner_GiftsOfEsteem", Vector3(40.4, -7.5, -157.6), PI],
	["Chest_FealtyTribute", Vector3(34.6, -7.5, -160.2), PI],
	["Chest_EsteemTribute", Vector3(37.4, -7.5, -160.2), PI],
]

var root: Node3D = null
var hero_stations: Array = []
var trailside: KratorTrailsideSetpieces = null
var trailside_entries: Array = []
var stats := {"hero_stations": 0, "trailside": 0, "colliders": 0}


func build(monastery_node: Node3D, height_fn: Callable = Callable()) -> Dictionary:
	if monastery_node == null:
		return stats
	root = Node3D.new()
	root.name = "MonasteryProps"
	monastery_node.add_child(root)
	KitPiece.clear()

	# 1. Hero stations from WORLD_STATION_PLACEMENTS["longsong"] (already in page frame!)
	var hero_holder := Node3D.new()
	hero_holder.name = "HeroStations"
	root.add_child(hero_holder)
	hero_stations = HeroStationRig.place_world_stations(hero_holder, "longsong", height_fn)
	var col_cnt := 0
	for st_v: Variant in hero_stations:
		var st: Node3D = st_v
		if st != null and st.has_method("get_collider_count"):
			col_cnt += int(st.call("get_collider_count"))
	stats["hero_stations"] = hero_stations.size()
	stats["colliders"] = col_cnt
	# the stations are seated at fixed heights; they drop onto the floor under them once the colliders are live
	for st_v: Variant in hero_stations:
		var st2 := st_v as Node3D
		if st2 != null:
			KitPiece.placed.append({"node": st2, "seat": st2.position, "snap": true})

	# 1b. Economy dressing from longsong_econ_kit.glb at the Order's workshops, customs and tribute pavilion
	var econ_holder := Node3D.new()
	econ_holder.name = "EconKitDressing"
	root.add_child(econ_holder)
	var kit_n := 0
	for d_v: Variant in ECON_DRESSING:
		var d: Array = d_v
		if KitPiece.place(econ_holder, ECON_GLB, str(d[0]), d[1] as Vector3, float(d[2]), false, true, float(d[3]) if d.size() > 3 else 0.0) != null:
			kit_n += 1
	stats["econ_kit"] = kit_n
	var pack := KitPiece.catalog_preload([Econ.TEA_VAT, Econ.MEAL_ARK, "jimjam_court_armillary", "yuni_order_globe_stand",
		"yuni_court_arc_globe_chandelier"])
	stats["hall_of_hours"] = _dress_hall_of_hours(pack)
	stats["serving"] = _place_serving() if pack else 0

	# 2. Trailside setpieces from xanadu_oidong_trailside_kit.glb (in page frame)
	trailside = TrailsideSetpieces.new()
	trailside.name = "TrailsideSetpieces"
	root.add_child(trailside)
	var placements := [
		# Quiet Vault acoustic prohibition stele inside Warden's Gate (facing the Deep Stair entry)
		{"root": "Longsong_QuietVaultStele", "pos": Vector3(36.0, -14.0, 92.2), "yaw": 0.0, "indoor": true},
		# Second prohibition stele at the Deep Stair head on the rock (y=40)
		{"root": "Longsong_QuietVaultStele", "pos": Vector3(37.5, 40.0, 102.5), "yaw": PI * 0.5, "indoor": true},
		# Granite triad & mani wall flanking the Great Gate approach
		{"root": "Oidong_ZenGraniteTriadAndManiWall", "pos": Vector3(19.5, -7.5, -214.0), "yaw": -0.22, "indoor": false},
		# Courier relay milestone beside the approach road
		{"root": "Oidong_CourierRelayStele", "pos": Vector3(-16.5, -7.5, -218.0), "yaw": 0.18, "indoor": false},
		# Daphne-bark paper drying boards outside the Printing House
		{"root": "Darling_PaperDryingBoards", "pos": Vector3(-144.0, -7.5, -134.0), "yaw": PI * 0.5, "indoor": false},
	]
	for p_v: Variant in placements:
		var p: Dictionary = p_v
		var rname := str(p["root"])
		if not TrailsideSetpieces.has_root(rname):
			continue
		var pos: Vector3 = p["pos"]
		var entry: Dictionary = trailside.place_setpiece(rname, pos, float(p["yaw"]), Vector3.UP, 0.0)
		if not entry.is_empty():
			trailside_entries.append(entry)
			var inst: Node3D = entry.get("node") as Node3D
			if inst != null and bool(p.get("indoor", false)):
				_set_visual_layers(inst, 3) # visible to both outdoor and indoor/vault lights
	stats["trailside"] = trailside_entries.size()
	return stats


static func _set_visual_layers(n: Node, mask: int) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = mask
	for ch in n.get_children():
		_set_visual_layers(ch, mask)


## The halls' serving stands (Econ.SERVING): the butter-tea vat and the tsampa arks a monk is fed from, each row laid along
## its wall from its middle, the arks' backs in line with the vat's
func _place_serving() -> int:
	var h := Node3D.new()
	h.name = "ServingStands"
	root.add_child(h)
	var n := 0
	for id: String in Econ.SERVING:
		for r_v: Variant in (Econ.SERVING[id] as Array):
			var r: Array = r_v
			var B := Basis(Vector3.UP, float(r[1]))
			var run := -0.1
			for k: String in (r[2] as Array):
				run += (1.16 if k == Econ.TEA_VAT else 0.8) + 0.1
			var x := -run * 0.5
			for k2: String in (r[2] as Array):
				var vat := k2 == Econ.TEA_VAT
				var w := 1.16 if vat else 0.8
				var pc := KitPiece.place_catalog(h, k2, (r[0] as Vector3) + B * Vector3(x + w * 0.5, 0.0, 0.0 if vat else -0.33), float(r[1]), true, true)
				x += w + 0.1
				if pc != null:
					pc.set_meta("serving", id)
					n += 1
	return n


## The Hall of Hours (lr.hours: a drum 7.2 m round, 8.6 m tall, centre (-71, 118), its door on the north) held only the
## clock station and the case's few pieces: the keepers' hour bell, a chrono-artisan's bench, an armillary and a globe
## stand round the north half, and a globe chandelier with its own light over the clocks so the drum's upper half is
## not a black void (an owner's note, 2026-12-03).
func _dress_hall_of_hours(pack: bool) -> int:
	var h := Node3D.new()
	h.name = "HallOfHoursDressing"
	root.add_child(h)
	var n := 0
	var c := Vector3(-71.0, 67.0, 118.0)
	var face := func(p: Vector3) -> float:
		return atan2(c.x - p.x, c.z - p.z)   # a piece's +z toward the clocks
	var bell_p := Vector3(-66.3, 67.0, 114.6)
	if KitPiece.place(h, AFFAIRS_KIT, "CanonicalBellRoot", bell_p, face.call(bell_p), true) != null:
		n += 1
	var bench_p := Vector3(-65.0, 67.0, 118.0)
	if KitPiece.place(h, ECON_GLB, "ChronoArtisanWorkbench", bench_p, face.call(bench_p), true) != null:
		n += 1
	if pack:
		var arm_p := Vector3(-75.6, 67.0, 114.6)
		if KitPiece.place_catalog(h, "jimjam_court_armillary", arm_p, face.call(arm_p), true) != null:
			n += 1
		var glb_p := Vector3(-77.0, 67.0, 118.2)
		if KitPiece.place_catalog(h, "yuni_order_globe_stand", glb_p, face.call(glb_p), true) != null:
			n += 1
		var ch := KitPiece.catalog_piece("yuni_court_arc_globe_chandelier")
		if ch != null:
			ch.position = Vector3(-71.0, 72.2, 118.0)
			KitPiece.set_layers(ch, 3)
			for sb in ch.find_children("*", "StaticBody3D", true, false):
				sb.get_parent().remove_child(sb)
				sb.free()
			h.add_child(ch)
			n += 1
	var lt := OmniLight3D.new()
	lt.name = "HallOfHoursDrumLight"
	lt.position = Vector3(-71.0, 72.6, 118.0)
	lt.light_color = Color(1.0, 0.84, 0.6)
	lt.light_energy = 1.4
	lt.omni_range = 11.0
	lt.omni_attenuation = 0.9
	lt.shadow_enabled = false
	lt.layers = 3
	lt.light_cull_mask = 3
	h.add_child(lt)
	return n
