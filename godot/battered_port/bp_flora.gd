extends Node3D
## Bè-tõ-pò's plants (settlements/battered-port/PLAN-GODOT.md section 2): the Battered Isle's biome kit, as its testbed stations
## export it (godot/data/biome-testbed/batteredisle/<cove|rampart|strait|plug>/world.json + world.glb, core/export's
## krator-world through krator/world_import.gd), tiled over the port's ground. Each station is read once and laid on its
## target tiles (TILES): every plant moved by the tile's offset and re-seated on this ground (its height over the station's
## own ground kept), then
##   dropped   where the town stands (a lot's footprint, a way, the hoists' lines, the vault), in the sea (but the sound kelp
##             under 1.5 m of water and the coralline crust at the tide line), trees on a cliff (over 45 degrees), the
##             station's host rocks and its fauna (the port's animals are the sim's), anything the station stood on
##             a host rock (more than 1.5 m over its ground, not part of a tree), and the trees and rocks on the ways people
##             go by on foot between the streets and the doors (bp_legs.gd; what is soft may grow there)
##   a tree    is its trunk (the bark buckets, cut into their connected pieces) and its crown (an instanced item) seated
##             together: a crown takes the offset of the trunk under it, and goes with it when the trunk is dropped
## The per-row LOD (lib/lod.gdshaderinc) is turned off (mode 0): its chunk box is the station's frame, and the plants are no
## longer there. The plants are gathered into cells by size instead, each with its own visibility range: small (under
## 1.5 m) in 96 m cells to 130 m, middling (under 5 m) in 192 m cells to 380 m, trees and large in 480 m cells to 1,400 m.
##
## WHY THE TESTBED SHOWED BARE STEMS: see tests/battered_port_test.gd's flora check and the report: the export carries a
## crown over every trunk (counted there); what dropped them was the testbed's own sanitizer.

const STATIONS := "res://data/biome-testbed/batteredisle/"
## [station, target centre x, z, yaw quarter-turns]: the cove's shore plants on the Kettle's flanks and the jaws, the
## rampart's on the west shore, the strait's on the low east side, the plug's on the rim's gardens and the plateau
const TILES := [
	["cove", -480.0, 150.0, 0], ["cove", 520.0, 150.0, 2],
	["rampart", -760.0, -420.0, 0], ["rampart", -760.0, -900.0, 1],
	["strait", 760.0, -380.0, 0], ["strait", 760.0, -860.0, 3],
	["plug", -260.0, -900.0, 0], ["plug", 240.0, -900.0, 1], ["plug", -40.0, -520.0, 2],
]
const SMALL_M := 1.5
const MID_M := 5.0
const Legs := preload("res://battered_port/bp_legs.gd")
const SOLID := ["boulder", "slab", "vein", "trunk", "rod_pandan"]   # the items nobody walks through (the bark buckets are trunks all)
const TRUNK_M := 1.2                    # m round a trunk's base that a way keeps clear of
const CELL := [96.0, 192.0, 480.0]
const RANGE := [130.0, 380.0, 1400.0]

var scene: Node3D = null
var ground: RefCounted = null
var town: RefCounted = null
var stats := {"tiles": 0, "items_in": 0, "items_kept": 0, "trunk_pieces_in": 0, "trunk_pieces_kept": 0, "crowns_on_trunks": 0,
	"crowns_orphan": 0, "dropped": {}, "nodes": 0, "station_ms": {}}
var _occ := {}            # Vector2i (4 m cells) -> true: where the town stands
var _walked := {}         # Vector2i (0.5 m cells) -> true: where people go on foot off the streets
var _groups := {}         # "key|class|cx|cz" -> {mesh, mat, colors, custom, buf: PackedFloat32Array, n, shadow}
var _bucket_out: Array = []
var _crowned := {}       # this tile's trunks with a crown seated on them (the bare-stem count)
var _top_hash := {}      # Vector2i (4 m, station frame) -> [piece index], by the piece's top (its highest vertex)


func setup(p_scene: Node3D, p_ground: RefCounted, _cam: Camera3D) -> void:
	scene = p_scene
	ground = p_ground
	town = p_scene.get("town")
	var t0 := Time.get_ticks_msec()
	_build_occupancy()
	_mark_walked()
	stats["occ_ms"] = Time.get_ticks_msec() - t0
	var by_station := {}
	for T_v: Variant in TILES:
		var T: Array = T_v
		if not by_station.has(T[0]):
			by_station[T[0]] = []
		(by_station[T[0]] as Array).append(T)
	var prev := OS.get_environment("KRATOR_ROWPREFIX")
	OS.set_environment("KRATOR_ROWPREFIX", "0")
	for st: String in by_station.keys():
		var ts := Time.get_ticks_msec()
		_lay_station(st, by_station[st])
		(stats["station_ms"] as Dictionary)[st] = Time.get_ticks_msec() - ts
	OS.set_environment("KRATOR_ROWPREFIX", prev)
	_flush()
	stats["ms"] = Time.get_ticks_msec() - t0


# ------------------------------------------------------------------------------------------------------------ the town's ground
func _mark_rect(cx: float, cz: float, ry: float, hw: float, hd: float) -> void:
	var r: float = sqrt(hw * hw + hd * hd)
	var c := cos(ry)
	var s := sin(ry)
	for i in range(int(floor((cx - r) / 4.0)), int(floor((cx + r) / 4.0)) + 1):
		for j in range(int(floor((cz - r) / 4.0)), int(floor((cz + r) / 4.0)) + 1):
			var dx: float = (i + 0.5) * 4.0 - cx
			var dz: float = (j + 0.5) * 4.0 - cz
			var u: float = dx * c - dz * s
			var v: float = dx * s + dz * c
			if absf(u) <= hw + 2.0 and absf(v) <= hd + 2.0:
				_occ[Vector2i(i, j)] = true


func _mark_line(pts: Array, half: float) -> void:
	for i in range(pts.size() - 1):
		var a := Vector2(float(pts[i][0]), float(pts[i][1]))
		var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
		var n: int = maxi(1, int(ceil(a.distance_to(b) / 2.0)))
		for k in range(n + 1):
			var p := a.lerp(b, float(k) / n)
			for di in range(-int(ceil(half / 4.0)) - 1, int(ceil(half / 4.0)) + 2):
				for dj in range(-int(ceil(half / 4.0)) - 1, int(ceil(half / 4.0)) + 2):
					var q := Vector2((floor(p.x / 4.0) + di + 0.5) * 4.0, (floor(p.y / 4.0) + dj + 0.5) * 4.0)
					if q.distance_to(p) <= half + 2.0:
						_occ[Vector2i(int(floor(q.x / 4.0)), int(floor(q.y / 4.0)))] = true


func _build_occupancy() -> void:
	if town == null:
		return
	for L_v: Variant in (town.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		_mark_rect(float(L["x"]), float(L["z"]), float(L.get("ry", 0.0)), float(L.get("fw", L.get("w", 8.0))) * 0.5 + 1.0,
			float(L.get("fd", L.get("d", 8.0))) * 0.5 + 1.0)
	var laid: Dictionary = town.get("laid")
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		_mark_line(w["pts"], float(w.get("w", 5.0)) * 0.5 + 1.0)
	for h_v: Variant in (town.get("hoist_recs") as Array):
		var H: Dictionary = h_v
		_mark_line([[H["x"], H["zb"] + 14.0], [H["x"], H["zt"] - 12.0]], 8.0)
	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	if ex.get("vault") is Dictionary:
		var V: Dictionary = ex["vault"]
		_mark_rect(float(V["cx"]), float(V["cz"]), 0.0, float(V["rx"]) + 6.0, float(V["rz"]) + 6.0)
	for s_v: Variant in (ex.get("springs", []) as Array):
		var c: Dictionary = (s_v as Dictionary).get("cistern", {})
		if not c.is_empty():
			_mark_rect(float(c["x"]), float(c["z"]), 0.0, float(c.get("r", 6.0)) + 1.5, float(c.get("r", 6.0)) + 1.5)
	if ex.get("quay") is Dictionary:
		var q: Array = (ex["quay"] as Dictionary).get("poly", [])
		if q.size() >= 4:
			var mn := Vector2(INF, INF)
			var mx := Vector2(-INF, -INF)
			for p_v: Variant in q:
				mn = Vector2(minf(mn.x, float(p_v[0])), minf(mn.y, float(p_v[1])))
				mx = Vector2(maxf(mx.x, float(p_v[0])), maxf(mx.y, float(p_v[1])))
			_mark_rect((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, 0.0, (mx.x - mn.x) * 0.5, (mx.y - mn.y) * 0.5)


func _occupied(x: float, z: float) -> bool:
	return _occ.has(Vector2i(int(floor(x / 4.0)), int(floor(z / 4.0))))


func _mark_walked() -> void:
	var legs := Legs.new(str(town.get("data_dir")) + str(town.get("laid_file")))
	var lines: Array = legs.doors.values()
	for of: Array in legs.spots.values():
		lines.append_array(of)
	for line: PackedVector2Array in lines:
		for i in range(1, line.size()):
			var n := ceili(line[i].distance_to(line[i - 1]) / 0.4)
			for k in range(n + 1):
				_walked[Vector2i((line[i - 1].lerp(line[i], float(k) / maxi(n, 1)) * 2.0).floor())] = true


## does somebody go through a rectangle of the plan on foot
func _on_foot(box: Rect2) -> bool:
	var a := Vector2i((box.position * 2.0).floor())
	var b := Vector2i((box.end * 2.0).floor())
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			if _walked.has(Vector2i(i, j)):
				return true
	return false


func _h(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


func _slope(x: float, z: float) -> float:
	return Vector2(_h(x + 3.0, z) - _h(x - 3.0, z), _h(x, z + 3.0) - _h(x, z - 3.0)).length() / 6.0


func _drop(why: String) -> void:
	(stats["dropped"] as Dictionary)[why] = int((stats["dropped"] as Dictionary).get(why, 0)) + 1


# ------------------------------------------------------------------------------------------------------------ a station
class StationGround:
	var x0 := 0.0
	var z0 := 0.0
	var step := 4.0
	var nx := 0
	var nz := 0
	var h := PackedFloat32Array()

	func at(x: float, z: float) -> float:
		var fx := clampf((x - x0) / step, 0.0, nx - 1.001)
		var fz := clampf((z - z0) / step, 0.0, nz - 1.001)
		var i := int(fx)
		var j := int(fz)
		var u := fx - i
		var v := fz - j
		var a := h[j * nx + i]
		var b := h[j * nx + i + 1]
		var c := h[(j + 1) * nx + i]
		var d := h[(j + 1) * nx + i + 1]
		return lerpf(lerpf(a, b, u), lerpf(c, d, u), v)


func _station_ground(doc: Dictionary) -> StationGround:
	var g: Dictionary = (doc.get("terrain", {}) as Dictionary).get("grid", {})
	var sg := StationGround.new()
	sg.x0 = float(g.get("x0", 0.0))
	sg.z0 = float(g.get("z0", 0.0))
	sg.step = float(g.get("step", 4.0))
	sg.nx = int(g.get("nx", 0))
	sg.nz = int(g.get("nz", 0))
	var hv: Variant = g.get("heights")
	if hv is Dictionary and (hv as Dictionary).has("b64"):
		sg.h = Marshalls.base64_to_raw(str(hv["b64"])).to_float32_array()
	elif hv is Array:
		sg.h = PackedFloat32Array(hv)
	return sg


## a station's frame onto a tile: (x, z) in the station -> the port's (x, z), turned `q` quarter turns about the station's
## centre then moved onto the tile's centre
func _to_tile(p: Vector2, sc: Vector2, tc: Vector2, q: int) -> Vector2:
	var d := (p - sc).rotated(-PI * 0.5 * q)
	return tc + d


func _lay_station(st: String, tiles: Array) -> void:
	var path := STATIONS + st + "/world.json"
	if not FileAccess.file_exists(path):
		stats["missing_station_" + st] = true
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (doc is Dictionary):
		return
	var sg := _station_ground(doc)
	var box: Array = (doc as Dictionary).get("box", [-240, -240, 240, 240])
	var sc := Vector2((float(box[0]) + float(box[2])) * 0.5, (float(box[1]) + float(box[3])) * 0.5)
	var W: Node3D = KratorWorld.build(path)
	# the trunks: each bark bucket's connected pieces, by its base (its lowest vertex) in the station's frame
	var pieces: Array = []      # [{mi, comp verts, base: Vector3}]
	var trunk_hash := {}        # Vector2i (4 m, station frame) -> [piece index]
	var buckets: Node = W.get_node_or_null("Buckets")
	var bucket_src: Array = []  # [{mi, arr, fmt, mat, comp: PackedInt32Array, bases: Array}]
	_top_hash = {}
	if buckets != null:
		for b in buckets.get_children():
			var mi := b as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var meta: Dictionary = mi.get_meta("krator", {})
			var nm := str(meta.get("name", "")).to_lower()
			if nm.begins_with("host") or nm.contains("host_solid") or mi.visibility_range_begin > 0.5:
				_drop("host_or_standin_bucket")
				continue
			var am := mi.mesh as ArrayMesh
			var arr: Array = am.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in range(V.size()):
				V[i] += mi.position
			arr[Mesh.ARRAY_VERTEX] = V
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			if I.is_empty():
				I.resize(V.size())
				for i in range(V.size()):
					I[i] = i
				arr[Mesh.ARRAY_INDEX] = I
			var comp := _components(V, I)
			var bases := {}
			var tops := {}
			for vi in range(V.size()):
				var c: int = comp[vi]
				if not bases.has(c) or V[vi].y < (bases[c] as Vector3).y:
					bases[c] = V[vi]
				if not tops.has(c) or V[vi].y > (tops[c] as Vector3).y:
					tops[c] = V[vi]
			var rec := {"mi": mi, "arr": arr, "fmt": am.surface_get_format(0), "mat": mi.material_override if mi.material_override != null else am.surface_get_material(0),
				"comp": comp, "bases": bases, "piece_of": {}}
			for c_v: Variant in bases.keys():
				var bp: Vector3 = bases[c_v]
				var pi := pieces.size()
				var grounded: bool = bp.y - sg.at(bp.x, bp.z) <= 1.5
				var tp: Vector3 = tops[c_v]
				pieces.append({"src": bucket_src.size(), "comp": int(c_v), "base": bp, "top": tp, "grounded": grounded, "anchor": -1})
				(rec["piece_of"] as Dictionary)[c_v] = pi
				var kt := Vector2i(int(floor(tp.x / 4.0)), int(floor(tp.z / 4.0)))
				if not _top_hash.has(kt):
					_top_hash[kt] = []
				(_top_hash[kt] as Array).append(pi)
				if grounded:
					var k := Vector2i(int(floor(bp.x / 4.0)), int(floor(bp.z / 4.0)))
					if not trunk_hash.has(k):
						trunk_hash[k] = []
					(trunk_hash[k] as Array).append(pi)
			bucket_src.append(rec)
			stats["trunk_pieces_in"] += bases.size()
	# a piece standing off the ground (a limb the bark bucket keeps apart from its trunk: no shared vertex) goes with the
	# grounded trunk under it; one with none under it stood on a host rock, and is dropped
	for pi in range(pieces.size()):
		var P: Dictionary = pieces[pi]
		if not bool(P["grounded"]):
			P["anchor"] = _trunk_along(P["base"], trunk_hash, pieces)
			if int(P["anchor"]) < 0:
				P["anchor"] = _trunk_under(P["base"], trunk_hash, pieces)
	for T_v: Variant in tiles:
		var T: Array = T_v
		var tc := Vector2(float(T[1]), float(T[2]))
		var q: int = int(T[3])
		var rot := Basis(Vector3.UP, -PI * 0.5 * q)
		var piece_off := {}       # piece index -> its base's new position; absent when dropped
		for pi in range(pieces.size()):
			var P: Dictionary = pieces[pi]
			if not bool(P["grounded"]):
				continue
			var bp: Vector3 = P["base"]
			var t := _to_tile(Vector2(bp.x, bp.z), sc, tc, q)
			var agl: float = bp.y - sg.at(bp.x, bp.z)
			var hm := _h(t.x, t.y)
			if _occupied(t.x, t.y):
				_drop("trunk_on_town")
				continue
			if _on_foot(Rect2(t, Vector2.ZERO).grow(TRUNK_M)):
				_drop("trunk_on_a_way")
				continue
			if hm < 0.8:
				_drop("trunk_in_sea")
				continue
			if _slope(t.x, t.y) > 1.0:
				_drop("trunk_on_cliff")
				continue
			piece_off[pi] = Vector3(t.x, hm + agl, t.y)
			stats["trunk_pieces_kept"] += 1
		for pi in range(pieces.size()):
			var P: Dictionary = pieces[pi]
			if bool(P["grounded"]):
				continue
			var an: int = P["anchor"]
			if an < 0:
				_drop("limb_on_host")
				continue
			if not piece_off.has(an):
				_drop("limb_trunk_dropped")
				continue
			piece_off[pi] = (piece_off[an] as Vector3) + rot * ((P["base"] as Vector3) - ((pieces[an] as Dictionary)["base"] as Vector3))
			stats["trunk_pieces_kept"] += 1
		_lay_buckets(bucket_src, pieces, piece_off, sc, tc, q, T)
		_crowned = {}
		_lay_items(W, sg, sc, tc, q, pieces, trunk_hash, piece_off)
		for pi in piece_off.keys():
			var PP: Dictionary = pieces[int(pi)]
			# a tall trunk (over 4 m) is what reads as a bare stem without its crown; stumps and saplings are not counted
			if bool(PP["grounded"]) and (PP["top"] as Vector3).y - (PP["base"] as Vector3).y > 4.0:
				stats["trunks_grounded_kept"] = int(stats.get("trunks_grounded_kept", 0)) + 1
				if _crowned.has(int(pi)):
					stats["trunks_crowned"] = int(stats.get("trunks_crowned", 0)) + 1
		stats["tiles"] += 1
	W.free()


static func _uf(par: PackedInt32Array, x: int) -> int:
	var r := x
	while par[r] != r:
		r = par[r]
	var cur := x
	while cur != r:
		var nxt := par[cur]
		par[cur] = r
		cur = nxt
	return r


## connected pieces of a mesh: vertices welded on a 2 cm grid (a bark cylinder's seam is split for its UVs), then joined by
## triangles; -> per vertex its piece's root
func _components(V: PackedVector3Array, I: PackedInt32Array) -> PackedInt32Array:
	var par := PackedInt32Array()
	par.resize(V.size())
	for i in range(V.size()):
		par[i] = i

	var weld := {}
	for i in range(V.size()):
		var k := Vector3i(int(round(V[i].x * 50.0)), int(round(V[i].y * 50.0)), int(round(V[i].z * 50.0)))
		if weld.has(k):
			var a: int = _uf(par, i)
			var b: int = _uf(par, int(weld[k]))
			if a != b:
				par[a] = b
		else:
			weld[k] = i
	for t in range(0, I.size(), 3):
		var a: int = _uf(par, I[t])
		var b: int = _uf(par, I[t + 1])
		var c: int = _uf(par, I[t + 2])
		if b != a:
			par[b] = a
		if c != a:
			par[_uf(par, c)] = a
	for i in range(V.size()):
		par[i] = _uf(par, i)
	return par


func _lay_buckets(srcs: Array, pieces: Array, piece_off: Dictionary, sc: Vector2, tc: Vector2, q: int, T: Array) -> void:
	var rot := Basis(Vector3.UP, -PI * 0.5 * q)
	for si in range(srcs.size()):
		var S: Dictionary = srcs[si]
		var arr: Array = S["arr"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var comp: PackedInt32Array = S["comp"]
		var piece_of: Dictionary = S["piece_of"]
		var remap := PackedInt32Array()
		remap.resize(V.size())
		remap.fill(-1)
		var keep_v := PackedInt32Array()
		for vi in range(V.size()):
			var pi: int = piece_of.get(comp[vi], -1)
			if pi >= 0 and piece_off.has(pi):
				remap[vi] = keep_v.size()
				keep_v.append(vi)
		if keep_v.is_empty():
			continue
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		for k in range(Mesh.ARRAY_MAX):
			if k == Mesh.ARRAY_INDEX or arr[k] == null:
				continue
			out[k] = _gather(arr[k], keep_v, V.size())
		var NV := PackedVector3Array()
		NV.resize(keep_v.size())
		var NN: PackedVector3Array = out[Mesh.ARRAY_NORMAL] if out[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var NT: PackedFloat32Array = out[Mesh.ARRAY_TANGENT] if out[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
		for j in range(keep_v.size()):
			var vi: int = keep_v[j]
			var P: Dictionary = pieces[piece_of[comp[vi]]]
			var bp: Vector3 = P["base"]
			var to: Vector3 = piece_off[piece_of[comp[vi]]]
			NV[j] = to + rot * (V[vi] - bp)
			if not NN.is_empty():
				NN[j] = rot * NN[j]
			if not NT.is_empty():
				var tv := rot * Vector3(NT[j * 4], NT[j * 4 + 1], NT[j * 4 + 2])
				NT[j * 4] = tv.x
				NT[j * 4 + 1] = tv.y
				NT[j * 4 + 2] = tv.z
		out[Mesh.ARRAY_VERTEX] = NV
		if not NN.is_empty():
			out[Mesh.ARRAY_NORMAL] = NN
		if not NT.is_empty():
			out[Mesh.ARRAY_TANGENT] = NT
		var NI := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var a: int = remap[I[t]]
			if a < 0:
				continue
			NI.append_array([a, remap[I[t + 1]], remap[I[t + 2]]])
		out[Mesh.ARRAY_INDEX] = NI
		var flags := 0
		var fmt: int = S["fmt"]
		for ci in range(4):
			var sh: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + ci * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, flags)
		var mi := MeshInstance3D.new()
		mi.name = "Trunks_%s_%d_%d" % [str(T[0]), stats["tiles"], si]
		mi.mesh = am
		mi.material_override = S["mat"]
		mi.visibility_range_end = RANGE[2]
		mi.visibility_range_end_margin = 60.0
		mi.set_instance_shader_parameter("lod_y", Vector4.ZERO)
		add_child(mi)
		_bucket_out.append(mi)


func _gather(a: Variant, keep: PackedInt32Array, nv: int) -> Variant:
	if a is PackedVector3Array:
		var o := PackedVector3Array()
		o.resize(keep.size())
		for j in range(keep.size()):
			o[j] = a[keep[j]]
		return o
	if a is PackedVector2Array:
		var o2 := PackedVector2Array()
		o2.resize(keep.size())
		for j in range(keep.size()):
			o2[j] = a[keep[j]]
		return o2
	if a is PackedColorArray:
		var o3 := PackedColorArray()
		o3.resize(keep.size())
		for j in range(keep.size()):
			o3[j] = a[keep[j]]
		return o3
	if a is PackedFloat32Array:
		var stride: int = (a as PackedFloat32Array).size() / maxi(nv, 1)
		var o4 := PackedFloat32Array()
		o4.resize(keep.size() * stride)
		for j in range(keep.size()):
			for s in range(stride):
				o4[j * stride + s] = a[keep[j] * stride + s]
		return o4
	if a is PackedByteArray:
		var strideb: int = (a as PackedByteArray).size() / maxi(nv, 1)
		var o5 := PackedByteArray()
		o5.resize(keep.size() * strideb)
		for j in range(keep.size()):
			for s in range(strideb):
				o5[j * strideb + s] = a[keep[j] * strideb + s]
		return o5
	if a is PackedInt32Array:
		var stridei: int = (a as PackedInt32Array).size() / maxi(nv, 1)
		var o6 := PackedInt32Array()
		o6.resize(keep.size() * stridei)
		for j in range(keep.size()):
			for s in range(stridei):
				o6[j * stridei + s] = a[keep[j] * stridei + s]
		return o6
	return null


## the grounded trunk a limb grows from: its axis (base to top) passing within 2.5 m of the limb's base, -1 if none
func _trunk_along(p: Vector3, trunk_hash: Dictionary, pieces: Array) -> int:
	var best := -1
	var bd := 2.5
	var k0 := Vector2i(int(floor(p.x / 4.0)), int(floor(p.z / 4.0)))
	for di in range(-4, 5):
		for dj in range(-4, 5):
			for pi_v: Variant in trunk_hash.get(k0 + Vector2i(di, dj), []):
				var P: Dictionary = pieces[int(pi_v)]
				var d := Geometry3D.get_closest_point_to_segment(p, P["base"], P["top"]).distance_to(p)
				if d < bd:
					bd = d
					best = int(pi_v)
	return best


## the trunk under a crown (its base within 7 m in plan of the crown's origin, in the station's frame), -1 if none
func _trunk_under(p: Vector3, trunk_hash: Dictionary, pieces: Array) -> int:
	var best := -1
	var bd := 7.0
	var k0 := Vector2i(int(floor(p.x / 4.0)), int(floor(p.z / 4.0)))
	for di in range(-2, 3):
		for dj in range(-2, 3):
			var k := k0 + Vector2i(di, dj)
			if not trunk_hash.has(k):
				continue
			for pi_v: Variant in trunk_hash[k]:
				var bp: Vector3 = (pieces[int(pi_v)] as Dictionary)["base"]
				if bp.y > p.y:
					continue
				var d := Vector2(bp.x - p.x, bp.z - p.z).length()
				if d < bd:
					bd = d
					best = int(pi_v)
	return best


func _lay_items(W: Node3D, sg: StationGround, sc: Vector2, tc: Vector2, q: int, pieces: Array, trunk_hash: Dictionary, piece_off: Dictionary) -> void:
	var items: Node = W.get_node_or_null("Items")
	if items == null:
		return
	var rot := Basis(Vector3.UP, -PI * 0.5 * q)
	# every instance read once: [node, B, p, agl, cls, row]; the grounded tall ones (a palm's trunk, a sapling) anchor what
	# stands on them as the bark buckets' trunks do
	var nodes: Array = []
	var recs: Array = []
	var item_hash := {}
	for n in items.get_children():
		var mmi := n as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null or not mmi.visible:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {})
		var nm := str(meta.get("name", "")).to_lower()
		if bool(meta.get("dynamic", false)) or nm.contains("fauna") or mmi.visibility_range_begin > 0.5:
			_drop("fauna_or_standin_item")
			continue
		var mm := mmi.multimesh
		var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		var ab := mm.mesh.get_aabb()
		var ni := nodes.size()
		nodes.append({"mm": mm, "mat": mmi.material_override, "name": nm, "stride": stride, "buf": mm.buffer,
			"kelp": nm.contains("kelp"), "crust": nm.contains("coralline") or nm.contains("barnacle"),
			"crown": nm.contains("crown") or nm.contains("drape") or (nm.begins_with("bt_palm") and not nm.contains("trunk")),
			"size": maxf(ab.size.x, maxf(ab.size.y, ab.size.z))})
		var buf: PackedFloat32Array = nodes[ni]["buf"]
		for i in range(mm.instance_count):
			var o := i * stride
			if o + 11 >= buf.size():
				break
			stats["items_in"] += 1
			var B := Basis(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]), Vector3(buf[o + 2], buf[o + 6], buf[o + 10]))
			var p := mmi.position + Vector3(buf[o + 3], buf[o + 7], buf[o + 11])
			var sz: float = float(nodes[ni]["size"]) * B.get_scale().y
			var agl: float = p.y - sg.at(p.x, p.z)
			var ri := recs.size()
			# a crown draws as far as the trunk under it (the bark buckets' range, RANGE[2]): by its own size it fell in the
			# middle class and vanished at 380 m, leaving bare stems standing out to 1.4 km
			var cls: int = 2 if bool(nodes[ni]["crown"]) else (0 if sz < SMALL_M else (1 if sz < MID_M else 2))
			recs.append([ni, B, p, agl, cls, o, p + B * Vector3(0.0, ab.end.y, 0.0)])
			if agl <= 1.5 and sz >= 2.5 and not bool(nodes[ni]["kelp"]) and not bool(nodes[ni]["crust"]):
				var k := Vector2i(int(floor(p.x / 4.0)), int(floor(p.z / 4.0)))
				if not item_hash.has(k):
					item_hash[k] = []
				(item_hash[k] as Array).append(ri)
	# the grounded first (each seated on its own ground), then what stands on a trunk (with it)
	var placed := {}
	for pass_i in range(2):
		for ri in range(recs.size()):
			var R: Array = recs[ri]
			var N: Dictionary = nodes[R[0]]
			var p: Vector3 = R[2]
			var agl: float = R[3]
			var elevated: bool = agl > 1.5 or (bool(N["crown"]) and agl > 0.6)
			if elevated != (pass_i == 1):
				continue
			var np := Vector3.ZERO
			if elevated:
				# what carries it: first the nearest top (a bark piece's highest vertex, a grounded tall item's crown end) within
				# 6 m in 3D (a leaning trunk's crown stands far in plan from its base; the station's export seats every crown
				# within 3 m of a top), else the nearest base within 7 m in plan
				var ti := -1
				var ii := -1
				var bd := 6.0
				var k0 := Vector2i(int(floor(p.x / 4.0)), int(floor(p.z / 4.0)))
				for di in range(-2, 3):
					for dj in range(-2, 3):
						var kk := k0 + Vector2i(di, dj)
						for p_v: Variant in _top_hash.get(kk, []):
							var dt: float = ((pieces[int(p_v)] as Dictionary)["top"] as Vector3).distance_to(p)
							if dt < bd:
								bd = dt
								ti = int(p_v)
								ii = -1
						for r_v: Variant in item_hash.get(kk, []):
							if int(r_v) == ri:
								continue
							var di3: float = ((recs[int(r_v)] as Array)[6] as Vector3).distance_to(p)
							if di3 < bd:
								bd = di3
								ii = int(r_v)
								ti = -1
				if ti < 0 and ii < 0:
					ti = _trunk_under(p, trunk_hash, pieces)
					bd = INF
					if ti >= 0:
						var tb: Vector3 = (pieces[ti] as Dictionary)["base"]
						bd = Vector2(tb.x - p.x, tb.z - p.z).length()
					for di in range(-2, 3):
						for dj in range(-2, 3):
							for r_v: Variant in item_hash.get(k0 + Vector2i(di, dj), []):
								var ip: Vector3 = (recs[int(r_v)] as Array)[2]
								var d := Vector2(ip.x - p.x, ip.z - p.z).length()
								if int(r_v) != ri and ip.y <= p.y and d < minf(bd, 7.0):
									bd = d
									ii = int(r_v)
									ti = -1
				if ii >= 0:
					if not placed.has(ii):
						_drop("on_item_trunk_dropped")
						continue
					np = (placed[ii] as Vector3) + rot * (p - ((recs[ii] as Array)[2] as Vector3))
					stats["crowns_on_trunks"] += 1
				elif ti >= 0:
					if not piece_off.has(ti):
						_drop("on_trunk_dropped")
						continue
					np = (piece_off[ti] as Vector3) + rot * (p - ((pieces[ti] as Dictionary)["base"] as Vector3))
					stats["crowns_on_trunks"] += 1
					if bool(N["crown"]):
						var root: int = ti if bool((pieces[ti] as Dictionary)["grounded"]) else int((pieces[ti] as Dictionary)["anchor"])
						if root >= 0:
							_crowned[root] = true
				else:
					_drop("crown_orphan" if bool(N["crown"]) else "item_on_host")
					if bool(N["crown"]):
						stats["crowns_orphan"] += 1
					continue
			else:
				var t := _to_tile(Vector2(p.x, p.z), sc, tc, q)
				var hm := _h(t.x, t.y)
				if _occupied(t.x, t.y):
					_drop("item_on_town")
					continue
				if bool(N["kelp"]):
					if hm > -1.5 or hm < -14.0:
						_drop("kelp_out_of_water")
						continue
					np = Vector3(t.x, hm + maxf(agl, 0.0), t.y)
				elif bool(N["crust"]):
					if hm > 1.0 or hm < -3.0:
						_drop("crust_off_tide")
						continue
					np = Vector3(t.x, hm + agl, t.y)
				else:
					if hm < 0.6:
						_drop("item_in_sea")
						continue
					if int(R[4]) >= 1 and _slope(t.x, t.y) > 1.2:
						_drop("item_on_cliff")
						continue
					np = Vector3(t.x, hm + agl, t.y)
					if SOLID.any(func(k: String) -> bool: return str(N["name"]).contains(k)):
						var box: AABB = Transform3D(rot * (R[1] as Basis), np) * ((N["mm"] as MultiMesh).mesh.get_aabb())
						if _on_foot(Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(0.2)):
							_drop("item_on_a_way")
							continue
			placed[ri] = np
			_add_instance(N, R[1], np, int(R[4]), int(R[5]), rot)


func _add_instance(N: Dictionary, B: Basis, np: Vector3, cls: int, o: int, rot: Basis) -> void:
	var mm: MultiMesh = N["mm"]
	var mat: Material = N["mat"]
	var nb := rot * B
	var c := Vector2i(int(floor(np.x / CELL[cls])), int(floor(np.z / CELL[cls])))
	var key := "%d|%d|%d|%d|%d" % [mm.mesh.get_rid().get_id(), mat.get_instance_id() if mat != null else 0, cls, c.x, c.y]
	if not _groups.has(key):
		_groups[key] = {"mesh": mm.mesh, "mat": mat, "colors": mm.use_colors, "custom": mm.use_custom_data, "buf": PackedFloat32Array(),
			"n": 0, "cls": cls, "cell": c, "name": N["name"]}
	var G: Dictionary = _groups[key]
	var gb: PackedFloat32Array = G["buf"]
	gb.append_array([nb.x.x, nb.y.x, nb.z.x, np.x, nb.x.y, nb.y.y, nb.z.y, np.y, nb.x.z, nb.y.z, nb.z.z, np.z])
	var buf: PackedFloat32Array = N["buf"]
	for e in range(12, int(N["stride"])):
		gb.append(buf[o + e])
	G["buf"] = gb
	G["n"] = int(G["n"]) + 1
	stats["items_kept"] += 1

func _flush() -> void:
	for key: String in _groups.keys():
		var G: Dictionary = _groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = G["colors"]
		mm.use_custom_data = G["custom"]
		mm.mesh = G["mesh"]
		mm.instance_count = int(G["n"])
		mm.buffer = G["buf"]
		var mmi := MultiMeshInstance3D.new()
		var cls: int = G["cls"]
		mmi.name = "%s_%d_%d_%d" % [str(G["name"]).validate_node_name(), cls, (G["cell"] as Vector2i).x, (G["cell"] as Vector2i).y]
		mmi.multimesh = mm
		mmi.material_override = G["mat"]
		mmi.visibility_range_end = RANGE[cls]
		mmi.visibility_range_end_margin = RANGE[cls] * 0.08
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cls == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.set_instance_shader_parameter("lod_y", Vector4.ZERO)
		add_child(mmi)
		stats["nodes"] += 1
	_groups.clear()
	stats["trunk_nodes"] = _bucket_out.size()
