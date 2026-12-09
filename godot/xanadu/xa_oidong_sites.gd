extends Node3D
## THE OIDONG ESCARPMENT'S STATION FEATURES IN THE OPEN WORLD (2026-12-09; the owner: "we may have lost the steep
## waterfall+cascade"). The Great Cataract, where Keb Riwā (xd.river.17) leaves Oidong's table for the plain below. The scale
## model's fall is 1,166 m (lip 1,318 m, cauldron 152 m); the drawn world's heights (version c, about Lake Erehwon) make it
## about 260 m (the owner, 2026-12-09: "let's see how 260 m looks"). The drawn bake left a 1.1 km slope there (the table at
## about -95 m, its foot near -780 m), too smooth to hold a fall, so the fall is cut into it:
##   THE SCARP     xa_region_ground add_scarp: the table's edge round the fall a cliff FALL_M high along its own contour (the
##                 lip's height), the slope below eased down to the plain, the cliff lowering into the slope 1.0-1.7 km out
##   THE CAULDRON  xa_region_ground add_step: from the lip line the ground held FALL_M under the lip (the face sheer), its plunge
##                 hollow deeper against the face, the walls near sheer (flank_k), the floor flat until the slope falls under it
##   THE FACE      the scarp's cliff laid as rock in front of the heightfield's (_scarp_face: flow-banded basalt in beds)
##   THE WATER     oidong/ov_cataract.gd, the station's own builder (curtain, plunge and mist), on the cut ground, and its pool
##                 a laguna at the cauldron's floor
## The lip is the river's own: walked from its source, the first point where its ground (the lowest across its line) falls more
## than LIP_FALL in LIP_RUN.
## Placed before the rivers' beds are carved (xanadu_open.gd), so Keb Riwā's bed goes over the lip and down the face.

const OvCataract := preload("res://oidong/ov_cataract.gd")
const XaRG := preload("res://krator/eh_region_ground.gd")

const RIVER_ID := "xd.river.17"       # Keb Riwā
const RIVER_NAME := "Keb Riwā"
const FALL_M := 260.0                # the fall, lip to pool (the scale model's 1,166 m in version c)
const HALF := 110.0                  # half the cauldron's width at its floor
const FLANK_K := 0.3                 # its walls' lean (metres out a metre down)
const ROUGH := 16.0                  # the walls' and the face's buttresses and bays, metres in plan
const POOL := 0.0                    # the step's own hollow: none (the pool is a bowl dug in the floor, POOL_*)
const POOL_RUN := 120.0
const POOL_C := 55.0                 # THE PLUNGE POOL: a bowl dug in the cauldron's floor (add_basin), its centre this far out
const POOL_R := 62.0                 # from the face, its radius, its depth; its water just under the floor round it (a laguna
const POOL_DEPTH := 9.0              # over the step's whole floor stood as a pale sheet 0.7 m over it, edged by its box)
const RUN := 700.0                   # the cut's length below the lip (the slope falls under the floor about 455 m out)
const SCARP_CELL := 10.0             # the scarp's flood grid
const SCARP_R0 := 1000.0             # the cliff's full height within SCARP_R0 of the lip, fading out by SCARP_R1
const SCARP_R1 := 1700.0
const SCARP_SEED := 900.0            # the plain: the flood's seeds, this far out from the lip down the fall's way
const SCARP_FOOT := 1100.0           # the plain's level under the scarp: the ground this far out
const FACE_SET := "rock.basalt.flowbanded"   # the table's lava beds (the station's strata: "the rift's flows")
const FACE_TILE := 6.0               # metres a repeat of the set, world-triplanar
const FACE_TINT := Color(0.62, 0.58, 0.55)
const FACE_BATTER := 40.0            # the face's foot this far out from its rim (at full height), in steps of a flow
const FACE_FLOW := 22.0              # a lava flow's height: near sheer, then a ledge (the trap profile)
const FACE_RELIEF := 10.0            # its bays and buttresses
const FACE_COL := 3.2                # the flows' columns: their width, and how far one stands proud of the next
const FACE_COL_A := 1.6
const FACE_SPLIT := 3                # columns of vertices across a strip of the scarp's line (the flood's 10 m grid)
const FACE_ROW := 3.0                # metres a row down the face
const FACE_BED := 11.0               # a bed of the face's strata (the Oidong station's strata_m)
const LIP_RUN := 600.0               # the scarp: the river's ground falls LIP_FALL within LIP_RUN (a rapid on the table falls
const LIP_FALL := 250.0              # 60 m in 200 m where the line runs along a bank, 590 m short of the scarp)
const ACROSS := 40.0                 # the river's ground: the lowest within ACROSS metres either side of its line

var region: RefCounted = null
var records: Array = []              # [G data]: {id, kind, at: [x, y, z] (scene frame), ...}
var placed := {}
var notes: Array = []
var _repo := ""


func report() -> Dictionary:
	return {"records": records, "placed": placed, "notes": notes}


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


## the river's ground at a point: the lowest across its line (its drawn line may run along a bank)
func _hr(p: Vector2, side: Vector2) -> float:
	var lo := INF
	for k in range(-4, 5):
		lo = minf(lo, _h(p + side * (float(k) * ACROSS / 4.0)))
	return lo


func _river() -> Array:
	for S: Dictionary in region.get("region_streams"):
		if str(S["id"]) == RIVER_ID or str(S.get("name", "")) == RIVER_NAME:
			return S["pts"]
	return []


func place(p_region: RefCounted) -> void:
	region = p_region
	_repo = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var t0 := Time.get_ticks_msec()
	var P := _river()
	if P.size() < 10:
		notes.append("no %s in the drawn rivers" % RIVER_ID)
		return
	# the lip: walking down the river, the first point whose ground falls LIP_FALL within LIP_RUN
	var lip := Vector2.INF
	var nxt := Vector2.INF
	for i in range(P.size() - 1):
		var a := Vector2(float(P[i][0]), float(P[i][1]))
		var t := (Vector2(float(P[i + 1][0]), float(P[i + 1][1])) - a).normalized()
		var ha := _hr(a, Vector2(-t.y, t.x))
		var run := 0.0
		for j in range(i + 1, P.size()):
			var b := Vector2(float(P[j][0]), float(P[j][1]))
			run += b.distance_to(Vector2(float(P[j - 1][0]), float(P[j - 1][1])))
			if run > LIP_RUN:
				break
			if ha - _hr(b, Vector2(-t.y, t.x)) > LIP_FALL:
				lip = a
				# the fall's way: the river's own over its next 60 m (the far point's line bends)
				var k := i + 1
				while k < P.size() - 1 and Vector2(float(P[k][0]), float(P[k][1])).distance_to(a) < 60.0:
					k += 1
				nxt = Vector2(float(P[k][0]), float(P[k][1]))
				break
		if lip != Vector2.INF:
			break
	if lip == Vector2.INF:
		notes.append("%s: no lip found (its ground falls nowhere %d m in %d m)" % [RIVER_ID, LIP_FALL, LIP_RUN])
		return
	var lip_h := _hr(lip, Vector2(-(nxt - lip).normalized().y, (nxt - lip).normalized().x))
	var dir := (nxt - lip).normalized()
	# the scarp first (the table's edge a cliff), then the cauldron cut into it
	var SC := _scarp(lip, lip_h, dir)
	region.call("add_scarp", SC)
	region.call("add_step", lip, lip_h, dir, HALF, FALL_M, POOL, POOL_RUN, RUN, FLANK_K, ROUGH)
	var pc := lip + dir * POOL_C
	var floor_h := INF
	for k in 12:
		var ang := TAU * float(k) / 12.0
		floor_h = minf(floor_h, _h(pc + Vector2(cos(ang), sin(ang)) * (POOL_R + 6.0)))
	region.call("add_basin", pc, POOL_R, floor_h - 0.8, POOL_DEPTH, 24.0)
	var lvl := floor_h - 1.1
	var rr := POOL_R + 8.0
	var bx := [pc.x - rr, pc.y - rr, pc.x + rr, pc.y + rr]
	region.call("add_laguna", "xa.oidong.cataract.pool", lvl, bx)
	var lakes: Array = region.get("region_lakes")
	(lakes[lakes.size() - 1] as Dictionary)["colour"] = Vector3(0.05, 0.16, 0.17)
	var out := FALL_M * 0.16
	var foot := lip + dir * out
	var R := {"id": "oidong.great_cataract", "kind": "cataract", "at": [lip.x, lip_h, lip.y], "lip": [lip.x, lip_h + 0.4, lip.y],
		"foot": [foot.x, lvl, foot.y], "dir": [dir.x, dir.y], "drop": lip_h + 0.4 - lvl,
		"tags": {"biome": "oidong", "feature": "the Great Cataract", "river": RIVER_NAME}}
	records.append(R)
	records.append({"id": "oidong.cauldron", "kind": "plunge_pool", "at": [foot.x, lvl, foot.y], "laguna": [lvl, bx],
		"tags": {"biome": "oidong", "feature": "the Great Cataract's cauldron"}})
	var c := OvCataract.new()
	c.name = "GreatCataract"
	add_child(c)
	c.build({"lip": R["lip"], "foot": R["foot"], "dir": R["dir"], "lip_w": 70.0, "foot_w": 115.0, "pool_r": POOL_R, "mist_k": 0.6})
	placed["cataract"] = 1
	if _scarp_face(SC) > 0:
		placed["scarp_face"] = 1
	print("xa_oidong_sites: the Great Cataract at %.0f, %.0f: lip %.1f, pool %.1f (%d m) in %d ms" % [lip.x, lip.y, lip_h, lvl,
		int(FALL_M), Time.get_ticks_msec() - t0])


## THE SCARP: the table's edge round the fall made a cliff (xa_region_ground add_scarp). The ground under the lip's height that
## the plain reaches, flooded over a SCARP_CELL grid from the plain (SCARP_SEED metres out from the lip, down the fall's way),
## so a hollow on the table is left whole; the grid's flooded cells grown one cell, the cliff's own line being the contour
## (scarp_h drops only ground under c0). The plain's level: the ground SCARP_FOOT metres out from the lip
func _scarp(lip: Vector2, lip_h: float, dir: Vector2) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var cell := SCARP_CELL
	var n := int(ceil(2.0 * SCARP_R1 / cell))
	var o := lip - Vector2(SCARP_R1, SCARP_R1)
	var c0 := lip_h - 1.0
	var H := PackedFloat32Array()
	H.resize(n * n)
	for j in n:
		for i in n:
			H[j * n + i] = _h(o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell))
	var wet := PackedByteArray()
	wet.resize(n * n)
	var stack := PackedInt32Array()
	for j in n:
		for i in n:
			var p := o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell)
			if (p - lip).dot(dir) > SCARP_SEED and H[j * n + i] < c0:
				wet[j * n + i] = 1
				stack.append(j * n + i)
	while stack.size() > 0:
		var k := stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var ci := k % n
		var cj := k / n
		for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var ni := ci + dd.x
			var nj := cj + dd.y
			if ni < 0 or nj < 0 or ni >= n or nj >= n:
				continue
			var kk := nj * n + ni
			if wet[kk] == 0 and H[kk] < c0:
				wet[kk] = 1
				stack.append(kk)
	var mask := wet.duplicate()
	var cnt := 0
	for j2 in n:
		for i2 in n:
			if wet[j2 * n + i2] == 0:
				continue
			cnt += 1
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a := i2 + di
					var b := j2 + dj
					if a >= 0 and b >= 0 and a < n and b < n:
						mask[b * n + a] = 1
	var c1 := minf(_h(lip + dir * SCARP_FOOT), c0 - FALL_M - 120.0)
	var S := {"box": Rect2(o, Vector2(n * cell, n * cell)), "cell": cell, "nx": n, "nz": n, "mask": mask, "H": H, "c0": c0, "c1": c1,
		"drop": FALL_M, "ctr": lip, "dir": dir, "r0": SCARP_R0, "r1": SCARP_R1}
	print("xa_oidong_sites: the scarp: %d cells of %d m under %.0f flooded from the plain, the slope eased to %.0f, in %d ms" % [cnt,
		int(cell), c0, c1, Time.get_ticks_msec() - t0])
	return S


## THE SCARP'S FACE: a heightfield draws a 260 m cliff across one cell, as long thin triangles that shade in streaks (the first
## RTX shots, 2026-12-09: the scarp read as a poured wall). The face is laid as rock in front of it: along the scarp's line (the
## contour at c0 over the flood's grid, marching squares, the plain's side only), from the rim down into the slope below,
## battered FACE_BATTER metres out at its foot (a real face leans; the heightfield's own drop stays behind it), its rows wandering
## out up to FACE_RELIEF metres on the ground's value noise (bays and buttresses, none at the rim), its beds shaded per
## FACE_BED metres (the station's strata_m) in the vertex colour, the library's flow-banded basalt over it world-triplanar.
## The walker stands on the ground's collider; the face has none of its own
func _scarp_face(S: Dictionary) -> int:
	var t0 := Time.get_ticks_msec()
	var n: int = S["nx"]
	var cell: float = S["cell"]
	var o: Vector2 = (S["box"] as Rect2).position
	var H: PackedFloat32Array = S["H"]
	var wet: PackedByteArray = S["mask"]
	var c0: float = S["c0"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 0
	var corner := func(i: int, j: int) -> Vector2:
		return o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell)
	for j in range(n - 1):
		for i in range(n - 1):
			var k00 := j * n + i
			if wet[k00] == 0 and wet[k00 + 1] == 0 and wet[k00 + n] == 0 and wet[k00 + n + 1] == 0:
				continue
			# the cell's crossings, each edge's from its lower-index corner (so a shared edge gives the same point)
			var pts: Array = []
			for e: Array in [[i, j, i + 1, j], [i + 1, j, i + 1, j + 1], [i, j + 1, i + 1, j + 1], [i, j, i, j + 1]]:
				var fa := H[int(e[1]) * n + int(e[0])] - c0
				var fb := H[int(e[3]) * n + int(e[2])] - c0
				if (fa < 0.0) == (fb < 0.0):
					continue
				var tt := fa / (fa - fb)
				pts.append((corner.call(int(e[0]), int(e[1])) as Vector2).lerp(corner.call(int(e[2]), int(e[3])), tt))
			for q in range(0, pts.size() - 1, 2):
				if _face_strip(st, S, pts[q], pts[q + 1]):
					segs += 1
	if segs == 0:
		notes.append("the scarp: no face laid")
		return 0
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "ScarpFace"
	mi.mesh = mesh
	mi.material_override = _face_mat()
	add_child(mi)
	print("xa_oidong_sites: the scarp's face: %d strips, %d vertices, in %d ms" % [segs, mesh.surface_get_array_len(0), Time.get_ticks_msec() - t0])
	return segs


## the ground's downhill way on the flood's grid at p (the face's outward way: a field, so two strips meeting at a point agree)
func _down(S: Dictionary, p: Vector2) -> Vector2:
	var n: int = S["nx"]
	var cell: float = S["cell"]
	var o: Vector2 = (S["box"] as Rect2).position
	var H: PackedFloat32Array = S["H"]
	var i := clampi(int(round((p.x - o.x) / cell - 0.5)), 1, n - 2)
	var j := clampi(int(round((p.y - o.y) / cell - 0.5)), 1, n - 2)
	var g := Vector2(H[j * n + i + 1] - H[j * n + i - 1], H[(j + 1) * n + i] - H[(j - 1) * n + i])
	return (-g).normalized() if g.length() > 1e-4 else Vector2.ZERO


func _fade(S: Dictionary, p: Vector2) -> float:
	return 1.0 - smoothstep(float(S["r0"]), float(S["r1"]), p.distance_to(S["ctr"] as Vector2))


## one strip of the face between two points of the scarp's line, rows down to the ground below
func _face_strip(st: SurfaceTool, S: Dictionary, a: Vector2, b: Vector2) -> bool:
	var wa := _fade(S, a)
	var wb := _fade(S, b)
	if wa < 0.01 and wb < 0.01:
		return false
	# the cauldron's mouth is the step's own face, behind the curtain (laid there, the face stood in front of the water)
	var m := (a + b) * 0.5 - (S["ctr"] as Vector2)
	var dd: Vector2 = S["dir"]
	if absf(m.dot(Vector2(-dd.y, dd.x))) < HALF + 25.0 and m.dot(dd) > -40.0:
		return false
	var oa := _down(S, a)
	var ob := _down(S, b)
	if oa == Vector2.ZERO or ob == Vector2.ZERO:
		return false
	# the front face toward the plain: Godot's front winds clockwise, ((v1 - v0) x (v2 - v0)) . N < 0
	var t := b - a
	if Vector3(t.y, 0.0, -t.x).dot(Vector3(oa.x + ob.x, 0.0, oa.y + ob.y)) > 0.0:
		var sw := a
		a = b
		b = sw
		var sx := oa
		oa = ob
		ob = sx
		var sy := wa
		wa = wb
		wb = sy
	var c0: float = S["c0"]
	var top := c0 + 0.6
	# FACE_SPLIT columns across the strip (the basalt's jointing wants ~3 m), each its own foot on the ground
	var cols: Array = []
	for k in range(FACE_SPLIT + 1):
		var u := float(k) / float(FACE_SPLIT)
		var p := a.lerp(b, u)
		var od := oa.lerp(ob, u).normalized()
		var w := lerpf(wa, wb, u)
		var bot := _h(p + od * FACE_BATTER * w) - 4.0
		cols.append([p, od, w, bot])
	var nr := 2
	for C: Array in cols:
		nr = maxi(nr, int(ceil((top - float(C[3])) / FACE_ROW)))
	var grid: Array = []
	for C2: Array in cols:
		var p: Vector2 = C2[0]
		var od: Vector2 = C2[1]
		var w: float = C2[2]
		var bot: float = C2[3]
		var col: Array = []
		var s_out := FACE_BATTER * w * FACE_FLOW / maxf(top - bot, FACE_FLOW)
		for r in range(nr + 1):
			var f := float(r) / float(nr)
			var y := lerpf(top, bot, f)
			# THE TRAP PROFILE: each flow (FACE_FLOW) stands near sheer, then steps out at its foot onto the next one's top, the
			# ledges of uneven width; the steps' sum is the face's batter
			var tf := (c0 - y) / FACE_FLOW
			var fi := floorf(tf)
			var fr := tf - fi
			var ledge := smoothstep(0.80, 1.0, fr) * (0.45 + 1.1 * XaRG.vnoise(fi * 1.7 + p.x / 70.0, p.y / 70.0, 926))
			var stair := (fi + ledge) * s_out
			# the bays and buttresses (none at the rim), and the columns of each flow (FACE_COL across, each flow its own)
			var rel := FACE_RELIEF * w * smoothstep(0.0, 0.06, f) * (XaRG.vnoise((p.x + p.y) / 41.0, y / 27.0, 921) - 0.5 + 0.5 * (XaRG.vnoise((p.x - p.y) / 13.0, y / 9.0, 922) - 0.5))
			var colj := FACE_COL_A * w * smoothstep(0.0, 0.06, f) * (XaRG.vnoise(p.x / FACE_COL, p.y / FACE_COL + fi * 13.0, 927) - 0.5)
			var q := p + od * (stair + rel + colj)
			var bed := floorf((y - c0) / FACE_BED + 0.35 * XaRG.vnoise(p.x / 90.0, p.y / 90.0, 923))
			var sh := 0.74 + 0.38 * XaRG.vnoise(bed * 1.7, 3.3, 924)
			sh *= 0.86 + 0.24 * XaRG.vnoise(floorf(bed / 4.0) * 2.3, 8.1, 925)
			# a ledge's top catches the scree: lighter
			sh *= 1.0 + 0.22 * smoothstep(0.86, 1.0, fr)
			col.append([Vector3(q.x, y, q.y), Color(sh, sh, sh)])
		grid.append(col)
	for k2 in range(FACE_SPLIT):
		for r2 in range(nr):
			var A0: Array = grid[k2][r2]
			var B0: Array = grid[k2 + 1][r2]
			var A1: Array = grid[k2][r2 + 1]
			var B1: Array = grid[k2 + 1][r2 + 1]
			for v: Array in [A0, B0, A1, B0, B1, A1]:
				st.set_color(v[1])
				st.add_vertex(v[0])
	return true


func _face_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_color = FACE_TINT
	var dir := _repo + "/core/materials/library/" + FACE_SET + "/"
	for e: Array in [["albedo.jpg", "albedo"], ["normal.jpg", "normal"], ["roughness.png", "data"]]:
		var path: String = dir + str(e[0])
		if not FileAccess.file_exists(path):
			notes.append("the scarp's face: no %s" % path)
			continue
		var tx := KratorCook.texture_file(path, str(e[1]))
		match str(e[1]):
			"albedo":
				m.albedo_texture = tx
			"normal":
				m.normal_enabled = true
				m.normal_texture = tx
			"data":
				m.roughness_texture = tx
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / FACE_TILE
	return m
