extends RefCounted
## Jabal's native works (settlements/jabal/PLAN.md section 7; the owner, 2026-12-21: "native Godot, Dasri dress"): what the
## Dasri kit has no piece for, drawn from the laid extras (jabal-laid.json, src/40-jb-city.js) and the ground bake
## (ground.json bridge). The kit buildings, the wall and its gates are the town module's (jabal/jb_town.gd).
##   THE MOSQUE     the Friday mosque by the souq: a walled court (sahn) open to the sky with its fountain basin, a riwaq of
##                  piers on three sides, the prayer hall (haram) across the qibla side under a flat roof on its own piers,
##                  the mihrab's bay standing out of the qibla wall, the gate in the court's front. Its minaret is the kit's
##                  call tower laid beside it. Mud brick coursed, banco-rendered roofs; walkable inside (box colliders)
##   THE BIRKAS     the two rain tanks at the rise's foot: a stepped masonry rim round still water (water_still.gdshader)
##   THE BARRACKS   the citadel guard's long range: a two-storey block, its parapet, its stair to the roof
##   THE BRIDGE     the Hmm bridge on the causeway (ground.json bridge): piers in the bed, a deck at the higher bank's height,
##                  its parapets
##   THE STALLS     the souq's market stalls (laid as kind 'stall' in its open square): a timber frame, a counter at the front,
##                  a canvas awning sloping to it, and its good on the stall's floor behind the counter as real cargo
##                  (KratorItemCatalog.instantiate_cargo, filled to 60 % of what that floor holds: CARGO.md)
## Records in, nodes out: nothing here decides where a thing goes.
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const EsperTown := preload("res://esper/es_town.gd")

var town: RefCounted = null
var ground: RefCounted = null
var laid: Dictionary = {}
var meta: Dictionary = {}
var stats := {"mosque": 0, "mosque_piers": 0, "birkas": 0, "barracks": 0, "bridge": 0, "bridge_piers": 0, "colliders": 0,
	"stalls": 0, "stall_goods": 0, "stall_cargo_errors": 0}
var stall_nodes: Array = []      # [{id, node, good, kg}] for the test
var body: StaticBody3D = null


func _gy(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


## the lowest ground under a footprint
func _foot(x: float, z: float, ry: float, w: float, d: float) -> float:
	var lo := _gy(x, z)
	var c := cos(ry)
	var s := sin(ry)
	for u: float in [-0.5, 0.0, 0.5]:
		for v: float in [-0.5, 0.0, 0.5]:
			lo = minf(lo, _gy(x + u * w * c + v * d * s, z - u * w * s + v * d * c))
	return lo


func _col(c: Vector3, size: Vector3, ry: float) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, ry), c)
	body.add_child(cs)
	stats["colliders"] += 1


## a box in a lot's frame (local u east, v south, y up from the lot's floor), drawn and collided
func _lbox(mb, o: Vector3, ry: float, u: float, v: float, y0: float, w: float, d: float, h: float, collide := true) -> void:
	var c := cos(ry)
	var s := sin(ry)
	var p := Vector3(o.x + u * c + v * s, o.y + y0 + h * 0.5, o.z - u * s + v * c)
	mb.box(p, Vector3(w * 0.5, h * 0.5, d * 0.5), Basis(Vector3.UP, ry))
	if collide:
		_col(p, Vector3(w, h, d), ry)


func build(p_town: RefCounted, p_ground: RefCounted, root: Node3D, water_root: Node3D) -> void:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	meta = ground.get("meta")
	body = StaticBody3D.new()
	body.name = "WorksCollision"
	root.add_child(body)
	var brick: Material = town.call("lib_mat", "brick.mud.coursed", 1.92)
	var banco: Material = town.call("lib_mat", "earth.banco.eroded", 2.4)
	var mb_b = EsperTown.MeshBuild.new()   # brick
	var mb_r = EsperTown.MeshBuild.new()   # banco render (roofs, floors, copings)
	var mb_w = EsperTown.MeshBuild.new()   # timber (the stalls' frames and counters)
	var mb_c: Array = [EsperTown.MeshBuild.new(), EsperTown.MeshBuild.new(), EsperTown.MeshBuild.new()]   # the awnings' three dyes
	var goods_root := Node3D.new()
	goods_root.name = "SouqGoods"
	root.add_child(goods_root)
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		match str(e.get("kind", "")):
			"mosque":
				_mosque(e, mb_b, mb_r, water_root)
			"birka":
				_birka(e, mb_b, mb_r, water_root)
			"barracks":
				_barracks(e, mb_b, mb_r)
			"bridge":
				_bridge(e, mb_b, mb_r)
			"stall":
				_stall(e, mb_w, mb_c, goods_root)
	town.call("_mi", root, "JabalWorksBrick", mb_b.mesh(brick))
	town.call("_mi", root, "JabalWorksRender", mb_r.mesh(banco))
	if stats["stalls"] > 0:
		town.call("_mi", root, "JabalStallTimber", mb_w.mesh(town.call("lib_mat", "wood.timber", 1.6)))
		var dyes := [Vector3(0.62, 0.16, 0.10), Vector3(0.16, 0.24, 0.52), Vector3(0.86, 0.78, 0.60)]   # madder, indigo, undyed
		for k in 3:
			town.call("_mi", root, "JabalStallAwning%d" % k, mb_c[k].mesh(town.call("lib_mat", "cloth.canvas", 1.2, dyes[k], 0.7)))


func _water(water_root: Node3D, name: String, c: Vector3, w: float, d: float, ry: float) -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, d)
	var wm := ShaderMaterial.new()
	wm.shader = STILL_SHADER
	pm.material = wm
	var mi: MeshInstance3D = town.call("_mi", water_root, name, pm, false)
	mi.transform = Transform3D(Basis(Vector3.UP, ry), c)


# ------------------------------------------------------------------------------------------------------------ the mosque
## local frame: +v (south, the lot's front) the court's gate, -v the qibla wall. The court is the front 18 m, the hall the
## back 14 m, the walls 1.2 m thick and 7 m high, the hall's roof at 6.4 m on two rows of piers
func _mosque(e: Dictionary, mb_b, mb_r, water_root: Node3D) -> void:
	var w: float = float(e.get("w", 40.0))
	var d: float = float(e.get("d", 34.0))
	var ry: float = float(e.get("ry", 0.0))
	var floor_y := _foot(float(e["x"]), float(e["z"]), ry, w, d)
	var o := Vector3(float(e["x"]), floor_y, float(e["z"]))
	var t := 1.2
	var H := 7.0
	var hd := d * 0.5
	var hw := w * 0.5
	var hall_d := 14.0
	var v_hall := -hd + hall_d    # the hall's front line (onto the court)
	# the plinth floor, 0.25 m over the lowest ground (one step), its foot run down 1.5 m
	var f := 0.25
	_lbox(mb_r, o, ry, 0, 0, -1.5, w, d, 1.5 + f)
	# the enclosure: the qibla wall, the two side walls, the front wall either side of a 4 m gate
	_lbox(mb_b, o, ry, 0, -hd + t * 0.5, f, w, t, H)
	_lbox(mb_b, o, ry, -hw + t * 0.5, 0, f, t, d - 2.0 * t, H)
	_lbox(mb_b, o, ry, hw - t * 0.5, 0, f, t, d - 2.0 * t, H)
	var side := (w - 4.0) * 0.5
	_lbox(mb_b, o, ry, -hw + side * 0.5, hd - t * 0.5, f, side, t, H)
	_lbox(mb_b, o, ry, hw - side * 0.5, hd - t * 0.5, f, side, t, H)
	# the gate's lintel and its raised frame (pishtaq) over the passage: 2.6 m headroom clear
	_lbox(mb_b, o, ry, 0, hd - t * 0.5, f + 3.4, 4.0, t, H - 3.4 + 1.6, false)
	_lbox(mb_b, o, ry, -2.6, hd - t * 0.2, f, 1.2, t * 1.6, H + 1.6)
	_lbox(mb_b, o, ry, 2.6, hd - t * 0.2, f, 1.2, t * 1.6, H + 1.6)
	# the mihrab's bay standing out of the qibla wall, its own low roof
	_lbox(mb_b, o, ry, 0, -hd - 1.4, f, 4.2, 2.8, H - 0.8)
	_lbox(mb_r, o, ry, 0, -hd - 1.4, f + H - 0.8, 4.6, 3.2, 0.3, false)
	# the hall's roof on two rows of piers (and the front row onto the court), 6.4 m over the floor
	var piers := 0
	for row: float in [-hd + hall_d * 0.36, -hd + hall_d * 0.70, v_hall]:
		for k in range(7):
			var u := -hw + t + (w - 2.0 * t) * (k + 0.5) / 7.0
			_lbox(mb_b, o, ry, u, row, f, 0.9, 0.9, 6.4)
			piers += 1
	_lbox(mb_r, o, ry, 0, -hd + (hall_d + t) * 0.5, f + 6.4, w - 0.2, hall_d + t, 0.45, false)
	_col(o + Vector3(0, f + 6.6, 0) + Vector3(0, 0, -hd + hall_d * 0.5).rotated(Vector3.UP, ry), Vector3(w, 0.45, hall_d), ry)
	# the parapet round the hall's roof (the crenellated Dasri crest: a tooth every 1.2 m)
	for k in range(int(w / 1.2)):
		var u2 := -hw + 0.6 + k * 1.2
		_lbox(mb_b, o, ry, u2, v_hall - 0.2, f + 6.85, 0.6, 0.4, 0.7, false)
	# the riwaq: piers 3 m in from the side walls along the court, their flat roof
	var court_d := d - hall_d - t
	for sx: float in [-1.0, 1.0]:
		for k in range(4):
			var v := v_hall + court_d * (k + 0.75) / 4.4
			_lbox(mb_b, o, ry, sx * (hw - t - 3.0), v, f, 0.8, 0.8, 4.6)
			piers += 1
		_lbox(mb_r, o, ry, sx * (hw - t - 1.6), v_hall + court_d * 0.5, f + 4.6, 3.6, court_d, 0.35, false)
	# the court's ablution basin and its water
	var bv := v_hall + court_d * 0.55
	_lbox(mb_r, o, ry, 0, bv - 1.9, f, 4.6, 0.4, 0.7)
	_lbox(mb_r, o, ry, 0, bv + 1.9, f, 4.6, 0.4, 0.7)
	_lbox(mb_r, o, ry, -2.1, bv, f, 0.4, 3.4, 0.7)
	_lbox(mb_r, o, ry, 2.1, bv, f, 0.4, 3.4, 0.7)
	_water(water_root, "MosqueBasin", o + Vector3(0, f + 0.55, 0) + Vector3(0, 0, bv).rotated(Vector3.UP, ry), 3.8, 3.4, ry)
	stats["mosque"] += 1
	stats["mosque_piers"] += piers


# ------------------------------------------------------------------------------------------------------------ the birkas
func _birka(e: Dictionary, mb_b, mb_r, water_root: Node3D) -> void:
	var w: float = float(e.get("w", 28.0))
	var d: float = float(e.get("d", 20.0))
	var ry: float = float(e.get("ry", 0.0))
	var lo := _foot(float(e["x"]), float(e["z"]), ry, w, d)
	var o := Vector3(float(e["x"]), lo, float(e["z"]))
	var t := 0.9
	var rim := 1.3
	# the rim walls, run down 1.2 m into the ground, stepped once outside
	for side: Array in [[0.0, -d * 0.5 + t * 0.5, w, t], [0.0, d * 0.5 - t * 0.5, w, t], [-w * 0.5 + t * 0.5, 0.0, t, d - 2.0 * t], [w * 0.5 - t * 0.5, 0.0, t, d - 2.0 * t]]:
		_lbox(mb_b, o, ry, side[0], side[1], -1.2, side[2], side[3], rim + 1.2)
		_lbox(mb_r, o, ry, side[0], side[1], rim, float(side[2]) + 0.12, float(side[3]) + 0.12, 0.14, false)
	# the steps down the inside of the south wall
	for k in range(4):
		_lbox(mb_b, o, ry, 0.0, d * 0.5 - t - 0.35 - k * 0.5, -1.2, 3.0, 0.5, rim + 1.0 - k * 0.35, false)
	_water(water_root, "BirkaWater", o + Vector3(0, rim - 0.45, 0), w - 2.0 * t, d - 2.0 * t, ry)
	stats["birkas"] += 1


# ------------------------------------------------------------------------------------------------------------ the barracks
func _barracks(e: Dictionary, mb_b, mb_r) -> void:
	var w: float = float(e.get("w", 30.0))
	var d: float = float(e.get("d", 14.0))
	var ry: float = float(e.get("ry", 0.0))
	var lo := _foot(float(e["x"]), float(e["z"]), ry, w, d)
	var o := Vector3(float(e["x"]), lo, float(e["z"]))
	_lbox(mb_b, o, ry, 0, 0, -1.2, w, d - 2.6, 8.2)
	_lbox(mb_r, o, ry, 0, 0, 7.0, w + 0.3, d - 2.3, 0.3, false)
	for k in range(int(w / 1.3)):
		_lbox(mb_b, o, ry, -w * 0.5 + 0.65 + k * 1.3, (d - 2.6) * 0.5 - 0.2, 7.3, 0.65, 0.4, 0.8, false)
	# the stair up the front to the roof: twelve risers of 0.58 m, each tread 2 m deep, 2 m wide, against the wall
	for k in range(12):
		_lbox(mb_b, o, ry, -w * 0.5 + 1.0 + k * 0.85, (d - 2.6) * 0.5 + 1.0, -1.2, 0.85, 2.0, 1.2 + 0.58 * (k + 1))
	stats["barracks"] += 1


# ------------------------------------------------------------------------------------------------------------ the bridge
func _bridge(e: Dictionary, mb_b, mb_r) -> void:
	var span: float = float(e.get("span_m", 84.0))
	var ry: float = float(e.get("ry", 0.0))   # the causeway's bearing: the deck runs along local z
	var cx: float = float(e["x"])
	var cz: float = float(e["z"])
	var dir := Vector3(sin(ry), 0, cos(ry))
	var ya := _gy(cx - dir.x * span * 0.5, cz - dir.z * span * 0.5)
	var yb := _gy(cx + dir.x * span * 0.5, cz + dir.z * span * 0.5)
	# the deck at the bake's bridge level (the Hmm's bed + its channel + 4 m: ground.json bridge.y) or the higher bank's, whichever
	# is higher: the bridge stands in the mid grid's 32 m cells, which hold the channel's banks only coarsely
	var deck := maxf(maxf(ya, yb) + 0.4, float(e.get("y", -INF)))
	var o := Vector3(cx, deck, cz)
	var wd := 6.4
	_lbox(mb_r, o, ry, 0, 0, -0.9, wd, span + 4.0, 0.9)
	for sx: float in [-1.0, 1.0]:
		_lbox(mb_b, o, ry, sx * (wd * 0.5 - 0.25), 0, 0.0, 0.5, span + 4.0, 1.05)
	var n := int(span / 12.0)
	for k in range(1, n):
		var v := -span * 0.5 + span * k / n
		var p := o + dir * v
		var bed := _gy(p.x, p.z) - 1.5
		_lbox(mb_b, Vector3(o.x, bed, o.z), ry, 0, v, 0.0, wd + 0.8, 2.2, deck - 0.9 - bed)
		stats["bridge_piers"] += 1
	stats["bridge"] += 1


# ------------------------------------------------------------------------------------------------------------ the stalls
## local frame: +v the stall's front (toward the aisle), the counter across it; the awning from 2.6 m at the back to 2.2 m
## over the counter; the good on the floor behind the counter. The counter and the back collide (the walker cannot walk
## through a stall); the posts and the awning do not
func _stall(e: Dictionary, mb_w, mb_c: Array, goods_root: Node3D) -> void:
	var x := float(e["x"])
	var z := float(e["z"])
	var ry := float(e["ry"])
	var w := float(e.get("w", 3.4))
	var d := float(e.get("d", 2.4))
	var o := Vector3(x, _foot(x, z, ry, w, d), z)
	for u: float in [-0.5, 0.5]:
		_lbox(mb_w, o, ry, u * (w - 0.12), -d * 0.5 + 0.06, 0.0, 0.12, 0.12, 2.6, false)
		_lbox(mb_w, o, ry, u * (w - 0.12), d * 0.5 - 0.06, 0.0, 0.12, 0.12, 2.2, false)
	_lbox(mb_w, o, ry, 0.0, d * 0.5 - 0.3, 0.0, w, 0.6, 0.95)                # the counter
	_lbox(mb_w, o, ry, 0.0, -d * 0.5 + 0.04, 0.0, w, 0.08, 1.4)              # the back board
	var tilt := atan2(0.4, d)
	var c := cos(ry)
	var s := sin(ry)
	var ap := Vector3(o.x, o.y + 2.4 + 0.06, o.z)
	var bas := Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, tilt)
	var dye := int(hash(str(e.get("id", ""))) % 3)
	(mb_c[dye]).box(ap, Vector3(w * 0.5 + 0.15, 0.03, sqrt(d * d + 0.16) * 0.5 + 0.2), bas)
	stats["stalls"] += 1
	var good := str(e.get("good", ""))
	if good == "":
		return
	var cat := KratorItemCatalog.shared()
	var bed := Vector2(w - 0.4, d - 1.0)
	var cap := float(cat.cargo_bed_kg(good, bed, 1, 0.9))
	if cap <= 0.0:
		stats["stall_cargo_errors"] += 1
		return
	var kg := cap * 0.6
	var node: Node3D = cat.instantiate_cargo(good, kg, "dasri", {"bed": bed, "height": 0.9})
	if node == null or node.has_meta("cargo_error"):
		stats["stall_cargo_errors"] += 1
		return
	var bv := -d * 0.5 + 0.1 + bed.y * 0.5
	node.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(o.x + bv * s, o.y, o.z + bv * c))
	goods_root.add_child(node)
	stats["stall_goods"] += 1
	stall_nodes.append({"id": str(e.get("id", "")), "node": node, "good": good, "kg": kg})
