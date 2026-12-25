extends "res://xanadu/xa_sampler.gd"
## THE SE BASINS' SWARD, WHERE IT GROWS (openworld/se-basins/PLAN.md issues 1 and 8). Greater Xanadu's sampler (its height
## lattices, lakes, drawn streams and paving bins) for the shared grass module (se_basins/sb_grass.gd), with this region's
## cover: one number a point, read by the module as moisture, whose arid rule (grass_density under 0.42) turns it into how
## closely the tussocks stand. Under 0 nothing grows.
##   a maar's floor (se_basins_open.gd _set_pits)   the damp microclimate: closed, yellow-green, thinning up the walls
##   Ricochet                                      its boreal belt green, straw in the cold above it, none past its own plants' 5,600 m real
##   the open basins and the skirt                 straw tussocks in the plants' own drifts (sb_flora.gd _patch), by the rain
## A station's box takes the sward too: its builder sets plants and pieces tens of metres apart on a bare floor (issue 1);
## each piece's footprint is kept clear. Bare: the towns and Kyrene's pieces.
## The boundaries are eased, so no sward ends in a straight line. Read from the grass module's workers: written in setup only
## Where the ground is drawn by the biomes' rules (--soils; `lie`, krator/biome_lie.gd) the sward goes by them as Greater Xanadu's does,
## the pits' floors by a row of their own; the towns and the pieces stay bare

const SbFlora := preload("res://se_basins/sb_flora.gd")
const NONE := -0.6
const TOWN_EASE := 40.0                # metres outside a town's or a piece's rectangle over which it comes in
const FOOT_MAX := 60.0                 # a wider mesh is ground, water or a landform, not a footprint

const PIT_A := Vector3(0.135, 0.185, 0.028)       # the ground shader's own floor colours (es_ground.gdshader sbv_pits)
const PIT_B := Vector3(0.045, 0.100, 0.022)
const RIM_GREEN := Vector3(0.085, 0.125, 0.040)
const COLD_STRAW := Vector3(0.200, 0.165, 0.075)
const DRY_STRAW := Vector3(0.290, 0.205, 0.090)

var pits: Array = []                   # se_basins_open.gd _set_pits' records
var town_rects: Array = []             # Rect2, scene frame
var stats := {"footprints": 0}


func _init(p_ground: RefCounted) -> void:
	super._init(p_ground)
	grass_density = 0.24                # under 0.42: the module's arid rule; over 0.22: seed plumes
	grass_tint = Vector3(0.36, 0.36, 0.11)
	grass_slope_max = 0.30


func setup(p_pits: Array, p_towns: Array, looks: Array) -> void:
	pits = p_pits
	town_rects = p_towns
	if lie != null:
		grass_density = 0.85             # (the rules thin it)
		grass_tint = Vector3(0.34, 0.56, 0.18)
		grass_slope_max = 0.42
	ground.call("region_of", 1.0e9, 1.0e9)   # its polygons cached here, before the workers read them
	for l_v: Variant in looks:
		_stamp_footprints(l_v as Node3D)


## the builders' pieces (camps, homesteads, cargo) keep the blades off their floors
func _stamp_footprints(look: Node3D) -> void:
	if look == null or not look.is_inside_tree():
		return
	for n_v: Variant in look.find_children("*", "MeshInstance3D", true, false):
		var mi := n_v as MeshInstance3D
		if mi.mesh == null:
			continue
		var bb := mi.global_transform * mi.get_aabb()
		if bb.size.y < 0.35 or maxf(bb.size.x, bb.size.z) > FOOT_MAX or maxf(bb.size.x, bb.size.z) < 0.8:
			continue
		var c0: Vector3 = ground.call("local_to_scene", bb.get_center())
		if c0.y - 0.5 * bb.size.y > float(ground.call("height_at", c0.x, c0.z)) + 2.0:
			continue                    # it hangs over the ground (a cable, a flyer)
		var x := c0.x - 0.5 * bb.size.x
		while x <= c0.x + 0.5 * bb.size.x + PAVE_BIN * 0.5:
			var z := c0.z - 0.5 * bb.size.z
			while z <= c0.z + 0.5 * bb.size.z + PAVE_BIN * 0.5:
				_stamp_pave(Vector2(x, z))
				z += PAVE_BIN
			x += PAVE_BIN
		stats["footprints"] = int(stats["footprints"]) + 1


## how far inside a rectangle a point lies, metres (under 0: outside, by how far)
static func _inside(r: Rect2, x: float, z: float) -> float:
	var dx := absf(x - (r.position.x + 0.5 * r.size.x)) - 0.5 * r.size.x
	var dz := absf(z - (r.position.y + 0.5 * r.size.y)) - 0.5 * r.size.y
	if dx > 0.0 and dz > 0.0:
		return -sqrt(dx * dx + dz * dz)
	return -maxf(dx, dz)


## [cover, r, g, b] at a point; tw: the towns' rectangles near it
func _cover(x: float, z: float, tw: Array) -> Array:
	var h := terrain_h_quick(x, z)
	for P_v: Variant in pits:
		var P: Dictionary = P_v
		var d := Vector2(x, z).distance_to(P["at"])
		var fr := float(P["floor_r"])
		if d > fr * 1.3:
			continue
		var wall := maxf(float(P["plain_y"]) - float(P["floor_y"]), 1.0)
		var n := SbFlora._patch(x * 6.0, z * 6.0)              # 43 m drifts
		var k := (1.0 - smoothstep(fr * 0.95, fr * 1.2, d + (n - 0.5) * fr * 0.25)) \
			* (1.0 - smoothstep(0.14, 0.32, (h - float(P["floor_y"])) / wall))
		if k > 0.02:
			var c := PIT_A.lerp(PIT_B, smoothstep(0.40, 0.70, SbFlora._patch(x * 3.0 + 91.0, z * 3.0)))
			return [lerpf(-0.45, 0.50 + 0.35 * n, k), c.x, c.y, c.z]
	var cut := 1.0
	var wob := 40.0 * (SbFlora._patch(x * 5.0, z * 5.0) - 0.5)
	for r_v: Variant in tw:
		cut = minf(cut, smoothstep(0.0, TOWN_EASE, -_inside(r_v, x, z) + minf(wob, 0.0)))
	if cut <= 0.0:
		return [NONE, DRY_STRAW.x, DRY_STRAW.y, DRY_STRAW.z]
	var real := float(ground.call("real_of_drawn", h))
	# the region's line wanders by a drift, or two swards would meet along the model's polygon
	var w1 := 240.0 * (SbFlora._patch(x, z) - 0.5)
	var rid: String = ground.call("region_of", x + w1, z - w1)
	var cov := 0.0
	var col := DRY_STRAW
	if rid == "ricochetpeaks":
		var warm := 1.0 - smoothstep(4100.0, 4900.0, real)
		col = COLD_STRAW.lerp(RIM_GREEN, warm)
		cov = lerpf(0.24, 0.52, warm) * smoothstep(1500.0, 2200.0, real) + 0.25 * (SbFlora._patch(x * 2.0, z * 2.0) - 0.5)
		cov = lerpf(cov, NONE, smoothstep(5200.0, 5600.0, real))
	else:
		var c: Vector3 = _clim(x, z)
		var rain := c.x if c.x >= 0.0 else 400.0
		cov = -0.30 + 0.45 * smoothstep(0.30, 0.68, SbFlora._patch(x, z)) + 0.30 * smoothstep(300.0, 900.0, rain)
		cov = lerpf(cov, NONE, smoothstep(4400.0, 4900.0, real))
	var wet := wet_smooth(x, z)
	if wet > 0.2:
		cov = maxf(cov, 0.65 * smoothstep(0.2, 0.8, wet))
		col = col.lerp(RIM_GREEN, smoothstep(0.3, 0.8, wet))
	return [lerpf(NONE, cov, cut), col.x, col.y, col.z]


func _near(lst: Array, r: Rect2, pad: float) -> Array:
	var out: Array = []
	for q_v: Variant in lst:
		if (q_v as Rect2).grow(pad).intersects(r, true):
			out.append(q_v)
	return out


func grass_fields(x0: float, z0: float, m: int, g: float) -> PackedFloat32Array:
	if lie != null:
		return super.grass_fields(x0, z0, m, g)
	var F := PackedFloat32Array()
	F.resize(m * m * 4)
	var sq := Rect2(x0, z0, float(m) * g, float(m) * g)
	var tw := _near(town_rects, sq, TOWN_EASE + 30.0)
	var k := 0
	for j in m:
		for i in m:
			var c := _cover(x0 + float(i) * g, z0 + float(j) * g, tw)
			F[k] = c[0]
			F[k + 1] = c[1]
			F[k + 2] = c[2]
			F[k + 3] = c[3]
			k += 4
	return F


## the same a point at a time (the module's slow path, tests)
func shore_moisture(x: float, z: float) -> float:
	return super.shore_moisture(x, z) if lie != null else float(_cover(x, z, town_rects)[0])


## by the rules a town and a piece of Kyrene are kept out as paving is, their edge torn by a drift
func grass_cell(x0: float, z0: float, x1: float, z1: float) -> bool:
	return (lie == null or _near(town_rects, Rect2(x0, z0, x1 - x0, z1 - z0), 0.0).is_empty()) and super.grass_cell(x0, z0, x1, z1)


func kept_out(x: float, z: float) -> bool:
	if lie != null:
		for r: Rect2 in town_rects:
			if r.has_point(Vector2(x, z)) and _inside(r, x, z) > TOWN_EASE * SbFlora._patch(x * 5.0, z * 5.0):
				return true
	return super.kept_out(x, z)


func ground_color_linear(x: float, z: float) -> Color:
	if lie != null:
		return super.ground_color_linear(x, z)
	var c := _cover(x, z, town_rects)
	return Color(c[1], c[2], c[3])
