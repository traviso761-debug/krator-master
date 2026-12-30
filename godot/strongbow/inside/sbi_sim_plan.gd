extends RefCounted
## STRONGBOW RESIDENT SIMULATION PLAN (2026-12-30).
## Pure-data walk graph (KTownWalk), workplaces, kitchens, bounded container stores, and 52 beds
## in exact SbiPlan frames across Terrace Three (Rare Devisers Guildhouse, Sunken Garden, Lower Storey)
## and the Grand Lobby Bazaar. Zero scene nodes touched — runs cleanly headless with `--zones=none`.

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")

const DENSITY := {"beans": 760.0, "grain": 680.0, "tea": 420.0, "oil": 900.0}

var fr: Dictionary = {}
var walk: KTownWalk = null
var places := {}        # id -> {id, zone, node, spots, stock, boxes, cap_kg, cap_m3, kind}
var order: Array = []
var beds: Array = []    # [{id, zone, node, at}]
var _nodes := {}        # key -> node idx


static func make() -> RefCounted:
	var s: RefCounted = (load("res://strongbow/inside/sbi_sim_plan.gd") as Script).new()
	s.call("_make")
	return s


func _at(zone: String, p: Vector3) -> Vector3:
	return (fr[zone] as Transform3D) * p


func _nd(key: String, zone: String, p: Vector3) -> int:
	var idx := walk.add(_at(zone, p), zone, key)
	_nodes[key] = idx
	return idx


func _link(a: String, b: String) -> void:
	walk.link(int(_nodes[a]), int(_nodes[b]))


func _spots_ring(zone: String, c: Vector3, r: float, n: int, start_a := 0.0) -> Array:
	var out: Array = []
	for i in n:
		var a := start_a + TAU * float(i) / float(n)
		out.append(_at(zone, c + Vector3(cos(a) * r, 0.0, sin(a) * r)))
	return out


func _spots_grid(zone: String, c: Vector3, cols: int, rows: int, dx := 1.15, dz := 1.15) -> Array:
	var out: Array = []
	for r in rows:
		for col in cols:
			var x := (float(col) - float(cols - 1) * 0.5) * dx
			var z := (float(r) - float(rows - 1) * 0.5) * dz
			out.append(_at(zone, c + Vector3(x, 0.0, z)))
	return out


func _place(id: String, zone: String, kind: String, node_key: String, spots: Array, boxes: Array = []) -> void:
	var cap_kg := 0.0
	var cap_m3 := 0.0
	for b: Array in boxes:
		cap_kg += float(b[0])
		cap_m3 += float(b[1])
	places[id] = {
		"id": id, "zone": zone, "kind": kind, "node": int(_nodes[node_key]),
		"spots": spots, "stock": {}, "boxes": boxes, "cap_kg": cap_kg, "cap_m3": cap_m3,
	}
	order.append(id)


static func _p3(r: float, w: float, y := 0.0) -> Vector3:
	var deg := SbiPlan.T3_WEDGE_0 + w * SbiPlan.T3_WEDGE_STEP
	var v := SbiPlan.polar(r, deg)
	return Vector3(v.x, y, v.y)


func _make() -> void:
	fr = SbiPlan.frames()
	walk = KTownWalk.new(8.0, true)

	# ================================================================== T3 WALK GRAPH (RING + GARDEN + LOWER STOREY)
	var yg := SbiPlan.T3_Y_COURT
	# Upper ring enfilade nodes (wedges 3..16)
	_nd("t3.gate", "t3", _p3(33.5, 3.0))
	_nd("t3.sort", "t3", _p3(33.5, 4.0))
	_nd("t3.assay", "t3", _p3(33.5, 5.0))
	_nd("t3.reg", "t3", _p3(33.5, 6.0))
	_nd("t3.hall", "t3", _p3(33.5, 7.5))
	_nd("t3.vit", "t3", _p3(33.5, 9.0))
	_nd("t3.work", "t3", _p3(33.5, 10.5))
	_nd("t3.factor", "t3", _p3(33.5, 12.0))
	_nd("t3.tea", "t3", _p3(33.5, 13.5))
	_nd("t3.toll", "t3", _p3(33.5, 15.8))
	# Cloister & Sunken Garden stair + Lower Storey
	_nd("t3.cl_head", "t3", _p3(26.4, 6.5))
	_nd("t3.garden", "t3", _p3(21.2, 7.5, yg))
	_nd("t3.lo_store", "t3", _p3(32.5, 4.8, yg))
	_nd("t3.lo_members", "t3", _p3(32.5, 7.5, yg))
	_nd("t3.lo_dorm", "t3", _p3(32.5, 11.0, yg))

	_link("t3.gate", "t3.sort")
	_link("t3.sort", "t3.assay")
	_link("t3.assay", "t3.reg")
	_link("t3.reg", "t3.hall")
	_link("t3.hall", "t3.vit")
	_link("t3.vit", "t3.work")
	_link("t3.work", "t3.factor")
	_link("t3.factor", "t3.tea")
	_link("t3.tea", "t3.toll")
	_link("t3.reg", "t3.cl_head")
	_link("t3.hall", "t3.cl_head")
	_link("t3.cl_head", "t3.garden")
	_link("t3.garden", "t3.lo_members")
	_link("t3.garden", "t3.lo_store")
	_link("t3.lo_store", "t3.lo_members")
	_link("t3.lo_members", "t3.lo_dorm")

	# T3 Places & Bounded Drawn Containers ([cap_kg, cap_m3] per sack/chest/jar!)
	_place("t3.gate", "t3", "work", "t3.gate", _spots_grid("t3", _p3(33.5, 3.0), 3, 2))
	_place("t3.assay", "t3", "work", "t3.assay", _spots_grid("t3", _p3(33.5, 5.0), 3, 2))
	_place("t3.reg", "t3", "work", "t3.reg", _spots_grid("t3", _p3(33.5, 6.0), 4, 2))
	_place("t3.work", "t3", "work", "t3.work", _spots_grid("t3", _p3(33.5, 10.5), 4, 2))
	_place("t3.tea", "t3", "tea", "t3.tea", _spots_grid("t3", _p3(33.5, 13.5), 6, 6, 0.90, 0.90), [[50.0, 0.14], [50.0, 0.14], [50.0, 0.14]])
	_place("t3.toll", "t3", "work", "t3.toll", _spots_grid("t3", _p3(33.5, 15.8), 4, 3, 0.95, 0.95), [[60.0, 0.15], [60.0, 0.15], [60.0, 0.15], [60.0, 0.15]])
	_place("t3.garden", "t3", "farm", "t3.garden", _spots_grid("t3", _p3(21.2, 7.5, yg), 4, 2), [[50.0, 0.10], [50.0, 0.10], [50.0, 0.10]])
	_place("t3.lo_store", "t3", "store", "t3.lo_store", _spots_grid("t3", _p3(32.5, 4.8, yg), 3, 2), [[90.0, 0.18], [90.0, 0.18], [90.0, 0.18], [90.0, 0.18], [90.0, 0.18]])
	_place("t3.lo_members", "t3", "mess", "t3.lo_members", _spots_grid("t3", _p3(32.5, 7.5, yg), 6, 6), [[60.0, 0.15], [60.0, 0.15], [60.0, 0.15], [60.0, 0.15]])
	_place("t3.lo_dorm", "t3", "dorm", "t3.lo_dorm", _spots_grid("t3", _p3(32.5, 11.0, yg), 6, 6))

	# 36 Beds on T3 (Dormitory & lower quarters, spaced >= 1.15 m!)
	var t3_bed_spots := _spots_grid("t3", _p3(32.5, 11.0, yg), 6, 6, 1.25, 1.25)
	for bi in 36:
		beds.append({"id": "t3.bed.%d" % bi, "zone": "t3", "node": int(_nodes["t3.lo_dorm"]), "at": t3_bed_spots[bi]})

	# ================================================================== LOBBY BAZAAR WALK GRAPH
	_nd("lob.gate", "lobby", Vector3(0.0, 0.0, 36.0))
	_nd("lob.ave", "lobby", Vector3(0.0, 0.0, 22.0))
	_nd("lob.shop", "lobby", Vector3(16.0, 0.0, 24.0))
	_nd("lob.toll", "lobby", Vector3(12.0, 0.0, 15.0))
	_nd("lob.mess", "lobby", Vector3(-16.0, 0.0, 24.0))
	_nd("lob.dorm", "lobby", Vector3(-24.0, 0.0, 16.0))

	_link("lob.gate", "lob.ave")
	_link("lob.ave", "lob.shop")
	_link("lob.ave", "lob.toll")
	_link("lob.ave", "lob.mess")
	_link("lob.mess", "lob.dorm")
	_link("lob.shop", "lob.toll")

	_place("lob.gate", "lobby", "gate", "lob.gate", _spots_grid("lobby", Vector3(0.0, 0.0, 36.0), 3, 2), [[90.0, 0.20], [90.0, 0.20], [90.0, 0.20], [90.0, 0.20]])
	_place("lob.shop", "lobby", "shop", "lob.shop", _spots_grid("lobby", Vector3(16.0, 0.0, 24.0), 4, 3), [[80.0, 0.20], [80.0, 0.20], [80.0, 0.20], [80.0, 0.20]])
	_place("lob.toll", "lobby", "work", "lob.toll", _spots_grid("lobby", Vector3(12.0, 0.0, 15.0), 3, 2))
	_place("lob.mess", "lobby", "mess", "lob.mess", _spots_grid("lobby", Vector3(-16.0, 0.0, 24.0), 5, 4), [[60.0, 0.15], [60.0, 0.15], [60.0, 0.15]])
	_place("lob.dorm", "lobby", "dorm", "lob.dorm", _spots_grid("lobby", Vector3(-24.0, 0.0, 16.0), 4, 4))

	# 16 Beds in Lobby upper bazaar shops (total 52 beds for 48 residents!)
	var lob_bed_spots := _spots_grid("lobby", Vector3(-24.0, 0.0, 16.0), 4, 4, 1.35, 1.35)
	for bi in 16:
		beds.append({"id": "lob.bed.%d" % bi, "zone": "lobby", "node": int(_nodes["lob.dorm"]), "at": lob_bed_spots[bi]})
