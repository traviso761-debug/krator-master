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
