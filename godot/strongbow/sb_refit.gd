extends "res://xanadu/xa_scene_base.gd"
## THE WORKING PIECES ON STRONGBOW'S FULL DESIGN (the owner, 2026-12-22: "refit the lifts, rooms, caravan and rail line onto the
## full design"): what the stand-in (strongbow/sb_arcology.gd) had running, fitted to the real shell in Greater Xanadu.
## PLACES are the design's own, in the PAGE's metres (floor y 0, face foot z 0: data/strongbow/lifts.json, walk.json), carried
## through the host's design_xf(). SIZES are people's: cars, rooms, furniture, yaks and the train stand at full size whatever
## the shell's scale (the owner: not "awkwardly sized for people").
##   - lifts: L1 (the lobby's core to T1), L2a+L2b (T1, T2, T3), W1 (the wall landings at 230 and 380), each in the shaft or the
##     girder frame the design draws for it, to the landings it draws, a sill across the gap;
##   - rooms: the grand lobby hall in the lobby rotunda, open to the core and its lift; the lip's customs hall, its back wall the
##     toll post's own north wall, open to the caravan yard;
##   - the caravan: the valley road, then the streets that are clear of the fallen hull, to the plaza's steps;
##   - the line: rails on the design's own bed, the derelict train on its clear stretch between the outer ring and the hall.
## The host (xanadu/xa_strongbow_mount.gd) gives the frame and the ground: height_at(x, z), design_xf(), design_k.

const CliffLiftScript := preload("res://krator/cliff_lift.gd")
const LineTrainScript := preload("res://krator/line_train_spline.gd")
const SbSeat := preload("res://strongbow/sb_seat.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const SbRooms := preload("res://strongbow/sb_rooms.gd")
const LIFTS := "res://data/strongbow/lifts.json"
const PAGE := Vector3(0.0, -900.0, 31.876)
const CLEAR_UNDER := 4.4              # the lowest ceiling over a car at its top stop, page metres (L1 under the first drum, 109.6 to 114)

## each lift's car: its middle (page x, z), half its deck (page metres, what its frame clears), the turn of its open side (0 = +z)
## and how far its landings start from the car's middle
const CARS := {
	"L1": {"at": Vector2(0.0, 127.872), "half": 2.95, "ry": 0.0, "edge": 3.35},
	"L2a+L2b": {"at": Vector2(46.2, 84.8), "half": 2.3, "ry": -PI * 0.5, "edge": 3.4},
	"W1": {"at": Vector2(-101.0, -3.754), "half": 2.8, "ry": -PI * 0.5, "edge": 3.7},
}
## the drums it passes: their lowest storeys (strongbow/sb_rooms.gd), page metres over the floor
const DRUM_STOPS := {"L1": [[42.0, "Drum 6.1"], [75.0, "Drum 6.0"], [114.0, "Drum 5.1"]]}
## what of the shell a car would run through: T1's ring eave over L2 (page boxes)
const SHAFT_CUTS := [AABB(Vector3(43.6, 115.6, 82.2), Vector3(5.2, 1.6, 5.2))]
## the doors a person passes on the way from the plaza to T1, opened to DOOR_H (page x, floor y, z; half width, half depth)
const DOORS := {
	"sb.door.lobby": [Vector3(-5.28, 1.5, 188.24), 1.5, 1.2],
	"sb.door.core": [Vector3(0.0, 0.25, 141.87), 1.25, 0.8],
	"sb.door.neck": [Vector3(17.53, 109.6, 112.37), 1.9, 1.9],
	"sb.door.T1ring": [Vector3(41.02, 109.6, 86.87), 1.3, 1.3],
}
const DOOR_H := 2.6                   # metres, whatever the scale
const LOBBY_HALL := Vector3(43.0, 0.25, 127.872)     # its middle, on the rotunda's floor
const LOBBY_HALL_SIZE := Vector3(16.0, 4.05, 24.0)   # metres: under the first gallery's edge (9 page metres up)
const LIP_HALL_SIZE := Vector3(16.0, 5.0, 12.0)
const LIP_HALL_X := -135.0
const POST_WALL_Z := -68.8            # the toll post's north wall, its outer side
## the caravan's way (page x, z): the road spoke, off it at the inner side street, past the fallen hull, the inner ring, the plaza
const ROUTE := [Vector2(-874.5, 330.0), Vector2(-518.5, 329.8), Vector2(-284.1, 302.8), Vector2(-278.9, 304.3), Vector2(-250.4, 342.8),
	Vector2(-229.8, 364.7), Vector2(-222.5, 370.2), Vector2(-217.1, 369.3), Vector2(-199.2, 353.4), Vector2(-149.0, 301.8),
	Vector2(-133.9, 283.2), Vector2(-128.5, 281.1), Vector2(-99.0, 301.6), Vector2(-66.3, 316.5), Vector2(-31.5, 325.4),
	Vector2(2.5, 327.8), Vector2(2.5, 276.0)]
const STREET_UP := 0.13               # the streets' top over the ground (metres)
## the line's bed (page x, z), its top, its half width; the train's head along it
const LINE := [Vector2(-1100, 250), Vector2(-600, 250), Vector2(-440, 75), Vector2(-330, 75)]
const LINE_TOP := 1.6
const LINE_HW := 6.0
const LINE_CUTS := 32                 # the bed's own pieces a leg (its mesh bends only there: 8 a leg, cut to the foot's cell)
const LINE_END := 0.75                # the rails stop here on the diagonal: the hall's wreck lies on the rest
const TRAIN_HEAD := 0.62              # the head's place on the diagonal

var host: Node3D = null
var lifts: Array = []
var train: Node3D = null
var metrics := {"lifts": 0, "interiors": 0, "props": 0, "caravan_beasts": 0, "train_cars": 0}
var route := PackedVector3Array()
var line := PackedVector3Array()


func height_at(x: float, z: float) -> float:
	return float(host.call("height_at", x, z)) if host != null else 0.0


## a point of the page in this frame
func at(x: float, y: float, z: float) -> Vector3:
	return (host.call("design_xf") as Transform3D) * (Vector3(x, y, z) + PAGE)


## the boxes to cut from the shell before it is seated (design metres)
static func cuts(k: float) -> Array:
	var out := []
	for c: AABB in SHAFT_CUTS:
		out.append(AABB(c.position + PAGE, c.size))
	for id: String in DOORS:
		var d: Array = DOORS[id]
		var p: Vector3 = d[0]
		var hw := maxf(float(d[1]), 0.95 / k)
		var hd := float(d[2]) if absf(p.x) < 12.0 else maxf(float(d[2]), 0.95 / k)
		out.append(AABB(p + PAGE + Vector3(-hw, 0.06, -hd), Vector3(hw * 2.0, DOOR_H / k, hd * 2.0)))
	return out


## the lobby hall's floor on the page (x, z), for the stalls it takes the place of
static func lobby_rect(k: float) -> Rect2:
	var s := Vector2(LOBBY_HALL_SIZE.x + 4.6, LOBBY_HALL_SIZE.z + 4.6) / k
	return Rect2(Vector2(LOBBY_HALL.x, LOBBY_HALL.z) - s * 0.5, s)


func fit(p_host: Node3D) -> void:
	host = p_host
	town_root = _root("TownRoot")
	interiors_root = _root("InteriorsRoot")
	people_root = _root("PeopleRoot")
	static_body = StaticBody3D.new()
	static_body.name = "RefitColliders"
	add_child(static_body)
	_lifts()
	_rooms()
	_caravan()
	_line()
	_footings()


func _root(nm: String) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	return n


# ---------------------------------------------------------------- the lifts

func _lifts() -> void:
	var k := float(host.get("design_k"))
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIFTS))
	if not (J is Dictionary):
		push_warning("sb_refit: no %s" % LIFTS)
		return
	var mats := XaPbrMaterials.get_palette()
	for l: Dictionary in (J as Dictionary)["lifts"]:
		if not CARS.has(l["id"]):
			continue
		var C: Dictionary = CARS[l["id"]]
		var p: Vector2 = C["at"]
		var y0 := float((l["stops"][0] as Dictionary)["y"])
		var foot_at := at(p.x, y0, p.y)
		var stops := []
		for s: Dictionary in l["stops"]:
			stops.append({"y": (float(s["y"]) - y0) * k, "label": str(s.get("label", ""))})
		for s: Array in DRUM_STOPS.get(l["id"], []):
			stops.append({"y": (float(s[0]) - y0) * k + SbRooms.UP_FLOOR, "label": s[1]})
		stops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))
		var deck := float(C["half"]) * 2.0 * k
		var n := CliffLiftScript.new()
		n.name = "Lift_" + str(l["id"]).replace("+", "_")
		n.position = foot_at
		n.rotation.y = float(C["ry"])
		add_child(n)
		n.setup({"id": l["id"], "stops": stops, "deck_size": Vector3(deck - 0.3, 0.36, deck - 0.3), "speed_mps": 16.0, "dwell_s": 3.0,
			"initial_dwell_s": 0.4, "gate_side": 1, "shaft": false, "cage_h": minf(3.7, CLEAR_UNDER * k - 0.5)}, mats)
		# the sills: from each landing's edge to the car's, level with both
		var from := (deck - 0.3) * 0.5 + 0.03
		var to := float(C["edge"]) * k + 0.25
		for i in stops.size():
			var c := n.transform * Vector3(0.0, float(stops[i]["y"]) - 0.05, (from + to) * 0.5)
			var sill: MeshInstance3D = XaInteriorBuilder._add_box_mesh(town_root, "%s_Sill_%d" % [n.name, i], c, Vector3(1.8, 0.12, to - from), mats.get("bronze_trim") as Material)
			sill.rotation.y = n.rotation.y
			add_box_collider(c, Vector3(1.8, 0.12, to - from), n.rotation.y)
		# the open world moves its origin under the walker: a body synced to physics keeps its old place then, so it is set, not synced
		(n.car as AnimatableBody3D).sync_to_physics = false
		lifts.append(n)
	metrics["lifts"] = lifts.size()


# ---------------------------------------------------------------- the rooms

func _rooms() -> void:
	var mats := XaPbrMaterials.get_palette()
	var k := float(host.get("design_k"))
	var ibody := StaticBody3D.new()
	ibody.name = "StrongbowInteriorColliders"
	interiors_root.add_child(ibody)
	# the grand lobby hall: on the rotunda's own floor, its back to the glass, open to the core, the great stair and lift L1
	var a := at(LOBBY_HALL.x, LOBBY_HALL.y, LOBBY_HALL.z) + Vector3(0.0, 0.02, 0.0)
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ArcologyGrandLobby", "origin": a, "w": LOBBY_HALL_SIZE.x, "d": LOBBY_HALL_SIZE.z, "h": LOBBY_HALL_SIZE.y, "plinth_depth": 3.0,
		"cols_x": 4, "cols_z": 4, "back_wall": "east", "step_sides": ["west"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "ancient_white",
		"wall_mat": "marble_wall", "mural_mat": "temple_mural", "beam_mat": "bronze_trim",
		"soffit_mat": "ganch_plaster", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "teal_tile", "carpet_mat": "crimson_carpet",
	}, mats)
	# the lip's customs hall: against the toll post's north wall, on the yard's floor, its steps down to the yard
	var hz := LIP_HALL_SIZE.z * 0.5 + 0.95
	var b := at(LIP_HALL_X, 900.0, POST_WALL_Z) + Vector3(0.0, 0.42, -hz)
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ScarpLipCustomsHall", "origin": b, "w": LIP_HALL_SIZE.x, "d": LIP_HALL_SIZE.z, "h": LIP_HALL_SIZE.y, "plinth_depth": 5.2,
		"cols_x": 4, "cols_z": 3, "back_wall": "south", "step_sides": ["north"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "flagstone", "plinth_mat": "slate_wall", "pillar_mat": "sandstone_ashlar",
		"wall_mat": "slate_wall", "mural_mat": "yeseria_trim", "beam_mat": "raw_beam",
		"soffit_mat": "timber_beam", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "sandstone_ashlar",
	}, mats)
	metrics["interiors"] = 2
	metrics["hall_floors"] = [a, b]
	metrics["scale"] = k
	# their furniture, as the stand-in had it (turned with the rooms)
	var recs := []
	var put := func(key: String, o: Vector3, x: float, z: float, ry: float) -> void:
		recs.append({"key": key, "x": o.x + x, "y": o.y + 0.03, "z": o.z + z, "ry": ry})
	put.call("xanadu_court_council_table", a, 1.0, -3.2, PI * 0.5)
	put.call("xanadu_court_great_wheel", a, 4.2, -7.8, 0.4)
	put.call("dasri_qishr_brazier_hearth", a, 4.2, 6.5, 0.0)
	put.call("generic_trade_display", a, -3.4, 8.2, 0.0)
	put.call("generic_trade_barrel", b, -4.6, 1.0, 0.3)
	put.call("generic_trade_bin", b, 4.2, 2.0, 0.0)
	put.call("xanadu_court_council_table", b, 0.0, 0.5, 0.0)
	var keys := []
	for r: Dictionary in recs:
		if not keys.has(r["key"]):
			keys.append(r["key"])
	metrics["props"] = place_catalog_props(interiors_root, recs, keys, ibody)
	place_runtime_glb(interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb", "LipTollScale", b + Vector3(4.5, 0.03, -2.5), 0.0, 1.0, Vector3(2.0, 2.0, 1.6), ibody)
	place_runtime_glb_node(town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "Oidong_CourierRelayStele", "LipCourierRelayStele",
		at(-116.0, 900.0, -92.0), 0.25, 1.0, Vector3(1.8, 2.8, 1.8), static_body)
	place_runtime_glb(interiors_root, "res://data/props/trade/ancient_salvage_crate.glb", "LobbySalvageCrate", a + Vector3(-3.2, 0.03, -8.6), 0.3, 1.0, Vector3(1.1, 0.9, 1.0), ibody)
	place_runtime_glb(interiors_root, "res://data/props/trade/container_slatted_crate.glb", "LobbySlattedCrate", a + Vector3(-1.8, 0.03, -9.0), -0.2, 1.0, Vector3(1.0, 0.9, 1.0), ibody)
	place_runtime_glb(interiors_root, "res://data/props/trade/spiced_arrack_keg.glb", "LipArrackKeg", b + Vector3(-4.6, 0.03, -2.5), 0.4, 1.0, Vector3(0.8, 0.9, 0.8), ibody)
	place_runtime_glb(interiors_root, "res://data/props/trade/birch_tar_cask.glb", "LipTarCask", b + Vector3(-3.4, 0.03, -2.5), -0.2, 1.0, Vector3(0.8, 0.9, 0.8), ibody)


# ---------------------------------------------------------------- the caravan

func _caravan() -> void:
	var L := PackedVector2Array()
	for q: Vector2 in ROUTE:
		var p := at(q.x, 0.0, q.y)
		L.append(Vector2(p.x, p.z))
	route = PackedVector3Array()
	for i in L.size() - 1:
		var n := maxi(1, int(ceil(L[i].distance_to(L[i + 1]) / 6.0)))
		for j in n + (1 if i == L.size() - 2 else 0):
			var p := L[i].lerp(L[i + 1], float(j) / float(n))
			route.append(Vector3(p.x, height_at(p.x, p.y) + STREET_UP, p.y))
	add_caravan_train("yak", 3, 5.2, route, 1.15, ["Slot_Tack_Oidong"])
	metrics["caravan_beasts"] = int(stats["caravan_beasts"])


## the spawner poses its beasts in the world's own frame, and the open world moves and turns this one: the road is given it as it
## lies in the world now
var _road_at := Transform3D.IDENTITY

func step_caravan_trains(dt: float) -> void:
	if is_inside_tree() and global_transform != _road_at:
		_road_at = global_transform
		for tr: Dictionary in _caravan_trains:
			tr["pts"] = _road_at * route
	super.step_caravan_trains(dt)


# ---------------------------------------------------------------- the line

## the bed's top along its middle, this frame, bent only where the bed's own mesh bends (its two edges' drape, halved)
func bed() -> PackedVector3Array:
	var k := float(host.get("design_k"))
	var X := host.call("design_xf") as Transform3D
	var ground := func(x: float, z: float) -> float:
		var w := X * Vector3(x, 0.0, z)
		return (height_at(w.x, w.z) - X.origin.y) / k
	var out := PackedVector3Array()
	for i in LINE.size() - 1:
		var a: Vector2 = LINE[i]
		var b: Vector2 = LINE[i + 1]
		var side := (b - a).normalized().orthogonal() * LINE_HW
		for j in LINE_CUTS + (1 if i == LINE.size() - 2 else 0):
			var q := a.lerp(b, float(j) / float(LINE_CUTS))
			var y := 0.0
			for s: float in [-1.0, 1.0]:
				var e := Vector3(q.x + side.x * s, LINE_TOP, q.y + side.y * s) + PAGE
				y += (e.y + SbSeat.drape_dy(e, ground, SbSeat.HILL_FOOT)) * 0.5
			out.append(X * Vector3(q.x, y, q.y + PAGE.z))
	return out


func _line() -> void:
	var B := bed()
	line = PackedVector3Array()
	var n_end := LINE_CUTS + int(floorf(LINE_END * LINE_CUTS))
	for i in n_end + 1:
		line.append(B[i] + Vector3(0.0, 0.03, 0.0))
	var head := 0.0
	for i in LINE_CUTS:
		head += line[i].distance_to(line[i + 1])
	var leg := line[LINE_CUTS].distance_to(B[LINE_CUTS * 2])
	train = LineTrainScript.new()
	train.name = "DerelictLineTrain"
	train.set("auto_step", false)
	# set up before it is in the tree: in it, its cars are posed in the world's own frame, not the town's
	train.call("setup", {"state": "derelict", "closed": false, "build_track": true, "track_offsets": [0.0], "track_deck": false,
		"car_count": 2, "start_dist_m": head + leg * TRAIN_HEAD, "waypoints": line, "stations": []})
	for c: Dictionary in train.get("cars"):          # (as the lifts' cars)
		(c["body"] as AnimatableBody3D).sync_to_physics = false
	add_child(train)
	metrics["train_cars"] = (train.get("cars") as Array).size()


# ---------------------------------------------------------------- the houses' footings

## on the hillside each house stands level (sb_human.gd level()): the stone it stands on where the ground falls away under it
func _footings() -> void:
	var k := float(host.get("design_k"))
	var X := host.call("design_xf") as Transform3D
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for h: Dictionary in host.get("houses"):
		var top := float(h["level"]) + 0.05
		var bot := float(h["low"]) - 1.0
		if top - float(h["low"]) < 0.4 and (float(h["high"]) - float(h["level"])) * k <= SbHomes.IN_HILL:
			continue
		var p: Dictionary = h["plot"]
		var t: Vector2 = p["t"]
		var o: Vector2 = p["o"]
		var T := Transform3D(Basis(Vector3.UP, atan2(-t.y, t.x)), X * Vector3(o.x + PAGE.x, (top + bot) * 0.5, o.y + PAGE.z))
		var box := BoxMesh.new()
		box.size = Vector3(float(p["a"]) * 2.0 * k + 0.16, (top - bot) * k, float(p["b"]) * 2.0 * k + 0.16)
		st.append_from(box, 0, T)
		add_box_collider(T.origin, box.size, T.basis.get_euler().y)
		n += 1
	metrics["footings"] = n
	if n == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Footings"
	mi.mesh = st.commit()
	mi.material_override = XaPbrMaterials.get_palette().get("slate_wall") as Material
	town_root.add_child(mi)


## the design's own pieces the refit replaces or moves (on the seated design, before it is scaled): the line's centre beam (the rails
## take its place) and the bridge to the wall that ran through W1's shaft, swung along the wall clear of it
static func clear(design: Node3D) -> Dictionary:
	var rep := {"beams": 0, "bridge": 0, "rail": 0}
	for n: MultiMeshInstance3D in SbSeat.SbHuman.multis(design):
		var mm := n.multimesh
		if not SbSeat.SbHuman.unit_box(mm):
			continue
		var st: int = SbSeat.SbHuman.stride(mm)
		var B := mm.buffer
		var hit := false
		for r in mm.instance_count:
			var T: Transform3D = SbSeat.SbHuman.get_xf(B, r * st)
			var p := T.origin - PAGE
			if SbSeat.long_axis(T) != Vector3.ZERO and p.x < -300.0 and T.origin.y > SbSeat.FLOOR - 20.0:
				T = SbSeat.SbHuman.hide_xf(T)
				rep["beams"] = int(rep["beams"]) + 1
			elif is_wall_bridge(T):
				var s := Vector3(-24.0, 0.0, 42.0) + PAGE
				s.y = T.origin.y
				var turn := Basis(Vector3.UP, deg_to_rad(BRIDGE_SWING))
				T = Transform3D(turn * T.basis, s + turn * (T.origin - s))
				rep["bridge"] = int(rep["bridge"]) + 1
			elif is_landing_rail(T):          # it ran on over W1's lower landing, across the way out of the car: cut short of it
				var ax := long_side(T)
				ax = ax if ax.z > 0.0 else -ax
				var l := ax.length()
				T = Transform3D(T.basis * Basis.from_scale(_along(T, (l - RAIL_CUT) / l)), T.origin + ax / l * RAIL_CUT * 0.5)
				rep["rail"] = int(rep["rail"]) + 1
			else:
				continue
			SbSeat.SbHuman.put_xf(B, r * st, T)
			hit = true
		if hit:
			mm.buffer = B
	return rep


const BRIDGE_SWING := -5.6
const RAIL_CUT := 5.0


static func long_side(T: Transform3D) -> Vector3:
	var b := T.basis
	return b.x if b.x.length() > maxf(b.y.length(), b.z.length()) else (b.y if b.y.length() > b.z.length() else b.z)


## a scale of f on a box's longest side alone
static func _along(T: Transform3D, f: float) -> Vector3:
	var c := long_side(T)
	return Vector3(f if c == T.basis.x else 1.0, f if c == T.basis.y else 1.0, f if c == T.basis.z else 1.0)


## the outer handrail of the way from T3 along the wall to W1's lower landing (page -105, 231, -5 to -99, 232, 84)
static func is_landing_rail(T: Transform3D) -> bool:
	var p := T.origin - PAGE
	return p.distance_to(Vector3(-102.25, 231.6, 39.33)) < 1.5 and long_side(T).length() > 80.0


## the pieces of the bridge from T5 (page -24, 350, 42) down to the wall (-110, 326, -12): deck, rails and girders
static func is_wall_bridge(T: Transform3D) -> bool:
	var p := T.origin - PAGE
	var s := T.basis.get_scale()
	return absf(p.x + 67.0) < 3.0 and absf(p.y - 338.0) < 5.0 and absf(p.z - 14.5) < 4.0 and maxf(s.x, maxf(s.y, s.z)) > 80.0


func _physics_process(dt: float) -> void:
	if host != null:
		step_caravan_trains(dt)
