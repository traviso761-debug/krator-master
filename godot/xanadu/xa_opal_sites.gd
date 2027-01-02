extends Node3D
## OPAL VALLEY'S STATION FEATURES IN THE OPEN WORLD (2026-12-08; biomes/opalvalley PLAN.md section 6, the station pages'
## landmarks). Each station's features are sited on the drawn ground near its station's point (xanadu/xa_opal.gd's mask and
## stations), as records first ([G data]: plan), then drawn:
##   glacier    PRISM GLACIER'S TONGUE up the valley's head from its snout (shaders/ov_glacier_ice.gdshader, the library's clear
##              and glacier ice), the meltwater cave in the snout's face (a portal recess and its scalloped vault), the seracs of
##              its icefall (the glacier page's own serac item) and calved blocks tumbled before the snout
##   upperbed   the milk-opal tarns: bowls dug into the bed (xa_region_ground add_basin), still water at the rim's lowest ground
##   middlebed  the sinter dams: flights of rimstone pools stepping down a gentle slope (ground.sinter.opaline), and the
##              black-opal adits in the steep ground, a timber portal, the dark drive and its spoil
##   lowerbed   the fire-opal canyon pools: dug bowls, clear teal water
##   riftmouth  THE OPAL CATARACT where the bed drops toward the rift (oidong/ov_cataract.gd's curtain, plunge and mist), its
##              plunge pool dug at the foot
## A feature whose site the ground does not offer (no drop for the cataract, no gentle bench for a tarn) is left out with a note
## (report()["notes"]); the test (tests/xanadu_opal_test.gd) fails on any left out.

const KRand := preload("res://tests/rand/krand.gd")
const OvCataract := preload("res://oidong/ov_cataract.gd")
const ICE := preload("res://shaders/ov_glacier_ice.gdshader")
const STILL := preload("res://shaders/water_still.gdshader")
const SEED := 52817

const WANT := ["glacier_tongue", "ice_cave", "seracs", "calved_blocks", "tarns", "sinter_terraces", "adits", "canyon_pools", "cataract"]
const TONGUE_L := 2200.0             # metres up the valley from the snout
const TONGUE_W0 := 120.0              # half width at the snout
const TONGUE_W1 := 210.0             # half width at its head
const TONGUE_T := 34.0               # its thickness, metres
const NOTCH_A := 36.0                # the portal's recess into the snout's face
const NOTCH_W := 24.0
const CAT_DEPTH := 30.0              # the cataract's cut: its fall below the lip
const CAT_HALF := 48.0               # half the gorge's width
const CAT_RUN := 420.0               # the gorge's length below the fall
const CAT_POOL := 6.0                # the plunge hollow under the fall, deeper than the gorge's floor
const CAT_POOL_RUN := 46.0           # its length down the gorge

var region: RefCounted = null
var records: Array = []              # the sites ([G data]): {id, kind, station, at: [x, y, z] (scene frame), ...}
var placed := {}                     # feature kind -> how many drawn
var outside := 0                     # records whose point the valley's weight does not hold
var notes: Array = []
var defer := false                   # defer 3D mesh builders (glacier/seracs/cave/terraces/adits/cataract) until camera nears Opal Valley
var _deferred_jobs: Array = []       # [{box: Vector4, rec: Dictionary}] when defer == true
const OPAL_BUILD_R := 4500.0
var _tex_cache := {}
var _repo := ""


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "outside": outside, "records": records, "notes": notes}


func place(p_region: RefCounted) -> void:
	region = p_region
	_repo = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	if not XaOpal.load_mask():
		notes.append("no Opal Valley mask")
		return
	_ground_strata()
	var t0 := Time.get_ticks_msec()
	var S := _stations()
	region.call("laying_out", true)          # (the places are looked for on the bake's own land: eh_region_ground.gd)
	_plan_glacier(S)
	_plan_basins(S, "upperbed", "tarn", 3, Vector2(38.0, 58.0), 0.12, 4.5, Vector3(0.16, 0.34, 0.36))
	_plan_basins(S, "lowerbed", "canyon_pool", 3, Vector2(22.0, 34.0), 0.2, 3.5, Vector3(0.05, 0.19, 0.17))
	_plan_terraces(S)
	_plan_adits(S)
	_plan_cataract(S)
	# the cataract's step first, then its plunge pool on the cut ground; then the bowls, so everything drawn after stands on them
	for R: Dictionary in records:
		if R.has("cut"):
			var St: Array = R["cut"]
			region.call("add_step", Vector2(float(St[0]), float(St[1])), float(St[2]), Vector2(float(St[3]), float(St[4])),
				float(St[5]), float(St[6]), float(St[7]), float(St[8]), float(St[9]))
			# the plunge pool: still water at the gorge's floor in the hollow under the fall (the face, the walls and the floor
			# down the gorge hold it)
			var lip := Vector2(float(St[0]), float(St[1]))
			var dir := Vector2(float(St[3]), float(St[4]))
			var lvl := float(St[2]) - CAT_DEPTH - 0.3
			var bx := [INF, INF, -INF, -INF]
			for q: Vector2 in [Vector2(-1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0)]:
				var pq := lip + dir * lerpf(0.0, CAT_POOL_RUN + 4.0, 0.5 + 0.5 * q.x) + Vector2(-dir.y, dir.x) * q.y * CAT_HALF * 0.75
				bx = [minf(bx[0], pq.x), minf(bx[1], pq.y), maxf(bx[2], pq.x), maxf(bx[3], pq.y)]
			var lid := "xa.opal.riftmouth.plunge"
			region.call("add_laguna", lid, lvl, bx)
			var lakes0: Array = region.get("region_lakes")
			(lakes0[lakes0.size() - 1] as Dictionary)["colour"] = Vector3(0.06, 0.17, 0.18)
			var foot := lip + dir * 5.0
			R["foot"] = [foot.x, lvl, foot.y]
			R["drop"] = float(St[2]) + 0.4 - lvl
			records.append({"id": "riftmouth.plunge", "kind": "plunge_pool", "station": "riftmouth", "at": [foot.x, lvl, foot.y],
				"laguna": [lvl, bx], "tags": {"biome": "opal valley", "feature": "the cataract's plunge pool"}})
			break
	for R: Dictionary in records:
		if R.has("basin"):
			var B: Array = R["basin"]
			region.call("add_basin", Vector2(float(B[0]), float(B[1])), float(B[2]), float(B[3]), float(B[4]), float(B[5]))
			var rr := float(B[2]) + 6.0
			var L := {"id": "xa.opal.%s" % R["id"], "level": float(B[3]), "box": [float(B[0]) - rr, float(B[1]) - rr, float(B[0]) + rr, float(B[1]) + rr]}
			region.call("add_laguna", L["id"], L["level"], L["box"])
			var lakes: Array = region.get("region_lakes")
			(lakes[lakes.size() - 1] as Dictionary)["colour"] = R["colour"]
	region.call("laying_out", false)
	for R: Dictionary in records:
		var at: Array = R["at"]
		var sp: Vector2 = region.call("scene_to_sphere", float(at[0]), float(at[2]))
		if XaOpal.weight(sp.x, sp.y) <= 0.0:
			outside += 1
	for R: Dictionary in records:
		var kd := str(R["kind"])
		if kd == "tarn" or kd == "canyon_pool":
			_count("tarns" if kd == "tarn" else "canyon_pools")
		elif defer:
			var at_r: Array = R["at"]
			var pad_r := 2500.0 if kd == "glacier_tongue" else 500.0
			_deferred_jobs.append({
				"box": Vector4(float(at_r[0]) - pad_r, float(at_r[2]) - pad_r, float(at_r[0]) + pad_r, float(at_r[2]) + pad_r),
				"rec": R,
			})
		else:
			_draw_record(R)
	for R2: Dictionary in records:
		var at2: Array = R2["at"]
		print("  opal site %s (%s) at %.0f, %.0f, %.0f" % [R2["id"], R2["kind"], float(at2[0]), float(at2[1]), float(at2[2])])
	print("xa_opal_sites: %d sites (%s, deferred %d) in %d ms%s" % [records.size(), str(placed), _deferred_jobs.size(), Time.get_ticks_msec() - t0,
		("; " + "; ".join(notes)) if not notes.is_empty() else ""])


func _draw_record(R: Dictionary) -> void:
	match str(R["kind"]):
		"glacier_tongue":
			_draw_glacier(R)
		"sinter_terraces":
			_draw_terraces(R)
		"adit":
			_draw_adit(R)
		"cataract":
			_draw_cataract(R)


## Build any deferred Opal Valley 3D site meshes once the camera approaches within OPAL_BUILD_R (scene/anchor coordinates).
func update_deferred(p_scene: Vector3) -> int:
	if _deferred_jobs.is_empty():
		return 0
	var keep: Array = []
	var built := 0
	for j_v: Variant in _deferred_jobs:
		var j: Dictionary = j_v
		var b: Vector4 = j["box"]
		var dx := maxf(maxf(b.x - p_scene.x, p_scene.x - b.z), 0.0)
		var dz := maxf(maxf(b.y - p_scene.z, p_scene.z - b.w), 0.0)
		if Vector2(dx, dz).length() <= OPAL_BUILD_R:
			var t0 := Time.get_ticks_msec()
			var R: Dictionary = j["rec"]
			_draw_record(R)
			built += 1
			print("[stations] opal/%s built in %d ms" % [str(R["id"]), Time.get_ticks_msec() - t0])
		else:
			keep.append(j)
	_deferred_jobs = keep
	return built


func _count(k: String, n: int = 1) -> void:
	placed[k] = int(placed.get(k, 0)) + n


# ------------------------------------------------------------------------------------------------ the plan ([G data])
func _stations() -> Dictionary:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(XaOpal.MASK_JSON))
	var S := {}
	for s: String in XaOpal.STATIONS:
		var dr: Array = (((doc as Dictionary)["stations"] as Dictionary)[s] as Dictionary)["drawn"]
		S[s] = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
	return S


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


func _w(p: Vector2) -> float:
	var sp: Vector2 = region.call("scene_to_sphere", p.x, p.y)
	return XaOpal.weight(sp.x, sp.y)


func _d(p: Vector2) -> float:
	var sp: Vector2 = region.call("scene_to_sphere", p.x, p.y)
	return XaOpal.d_at(sp.x, sp.y)


## the ground's gradient (rise a metre, uphill) at a point
func _grad(p: Vector2, e: float = 8.0) -> Vector2:
	return Vector2(_h(p + Vector2(e, 0.0)) - _h(p - Vector2(e, 0.0)), _h(p + Vector2(0.0, e)) - _h(p - Vector2(0.0, e))) / (2.0 * e)


## candidates round a point (deterministic: a jittered spiral), those `ok` accepts, at least `gap` apart, best score first
func _find(c: Vector2, r_max: float, n_try: int, salt: int, ok: Callable, want_n: int, gap: float) -> Array:
	var found: Array = []
	for k in n_try:
		var h := KRand.cell(SEED + salt, k, 0)
		var a := TAU * KRand.unit(h)
		var r := r_max * sqrt((float(k) + KRand.unit(KRand.mix32(h + 1))) / float(n_try))
		var p := c + Vector2(cos(a), sin(a)) * r
		var sc: float = ok.call(p)
		if sc < 0.0:
			continue
		found.append([sc, p])
	found.sort_custom(func(A: Array, B: Array) -> bool: return float(A[0]) > float(B[0]))
	var out: Array = []
	for f: Array in found:
		var p2: Vector2 = f[1]
		var far := true
		for q: Vector2 in out:
			if q.distance_to(p2) < gap:
				far = false
				break
		if far:
			out.append(p2)
			if out.size() >= want_n:
				break
	return out


func _plan_glacier(S: Dictionary) -> void:
	var g: Vector2 = S["glacier"]
	var up := (g - (S["upperbed"] as Vector2)).normalized()
	records.append({"id": "glacier.tongue", "kind": "glacier_tongue", "station": "glacier", "at": [g.x, _h(g), g.y],
		"snout": [g.x, g.y], "up": [up.x, up.y], "length": TONGUE_L, "w0": TONGUE_W0, "w1": TONGUE_W1, "t": TONGUE_T,
		"tags": {"biome": "opal valley", "feature": "the Prism Glacier's tongue, its meltwater cave, seracs and calved blocks"}})


## dug bowls on gentle ground near a station: [x, z, r, level, depth, reach] each
func _plan_basins(S: Dictionary, st: String, kind: String, n: int, r_rng: Vector2, max_sl: float, depth: float, colour: Vector3) -> void:
	var c: Vector2 = S[st]
	var ok := func(p: Vector2) -> float:
		if _w(p) < 0.98 or _d(p) > -120.0:
			return -1.0
		if not (region.call("lake_at", p.x, p.y) as Dictionary).is_empty():
			return -1.0
		var sl := _grad(p, 20.0).length()
		if sl > max_sl:
			return -1.0
		return 1.0 - sl / max_sl - 0.0002 * p.distance_to(c)
	var sites := _find(c, 1100.0, 900, kind.length() * 31 + n, ok, n, 260.0)
	if sites.size() < n:
		notes.append("%s: %d of %d %s sites (no gentler ground near the station)" % [st, sites.size(), n, kind])
	for i in sites.size():
		var p: Vector2 = sites[i]
		var r := lerpf(r_rng.x, r_rng.y, KRand.unit(KRand.cell(SEED + 7, i, kind.length())))
		var reach := 46.0
		# the level: the lowest ground round the rim and out over the bank (the box's corners too)
		var lo := INF
		for k in 48:
			var a := TAU * float(k) / 48.0
			for rr: float in [r, r + reach * 0.5, r + reach]:
				lo = minf(lo, _h(p + Vector2(cos(a), sin(a)) * rr))
		var level := lo - 0.25
		records.append({"id": "%s.%s.%d" % [st, kind, i], "kind": kind, "station": st, "at": [p.x, level, p.y], "r": r,
			"basin": [p.x, p.y, r, level, depth, reach], "colour": colour,
			"tags": {"biome": "opal valley", "feature": "milk-opal tarn" if kind == "tarn" else "fire-opal canyon pool"}})


func _plan_terraces(S: Dictionary) -> void:
	var c: Vector2 = S["middlebed"]
	var ok := func(p: Vector2) -> float:
		if _w(p) < 0.98 or not (region.call("lake_at", p.x, p.y) as Dictionary).is_empty():
			return -1.0
		var sl := _grad(p, 16.0).length()
		if sl < 0.07 or sl > 0.3:
			return -1.0
		return 1.0 - absf(sl - 0.15) * 4.0 - 0.0002 * p.distance_to(c)
	var sites := _find(c, 1000.0, 700, 401, ok, 2, 300.0)
	if sites.size() < 2:
		notes.append("middlebed: %d of 2 sinter terrace sites" % sites.size())
	for i in sites.size():
		var p: Vector2 = sites[i]
		var down := -_grad(p, 16.0).normalized()
		records.append({"id": "middlebed.sinter.%d" % i, "kind": "sinter_terraces", "station": "middlebed", "at": [p.x, _h(p), p.y],
			"down": [down.x, down.y], "pools": 7, "step": 8.5,
			"tags": {"biome": "opal valley", "feature": "sinter dams: rimstone pools of opaline sinter"}})


func _plan_adits(S: Dictionary) -> void:
	var c: Vector2 = S["middlebed"]
	var ok := func(p: Vector2) -> float:
		if _w(p) < 0.5:
			return -1.0
		var sl := _grad(p, 6.0).length()
		if sl < 0.45 or sl > 2.5:
			return -1.0
		# the portal's yard: gentler ground 8 m out from the face
		var out := -_grad(p, 6.0).normalized()
		if _grad(p + out * 9.0, 4.0).length() > 0.7:
			return -1.0
		return 1.0 - 0.0003 * p.distance_to(c)
	var sites := _find(c, 2600.0, 3000, 409, ok, 2, 200.0)
	if sites.size() < 2:
		notes.append("middlebed: %d of 2 adit sites (no steep face with a yard)" % sites.size())
	for i in sites.size():
		var p: Vector2 = sites[i]
		var out := -_grad(p, 6.0).normalized()
		records.append({"id": "middlebed.adit.%d" % i, "kind": "adit", "station": "middlebed", "at": [p.x, _h(p), p.y], "out": [out.x, out.y],
			"resource": {"kind": "opal", "grade": "black"}, "tags": {"biome": "opal valley", "feature": "a black-opal adit"}})


## the cataract: down the valley's line from the lower bed past the rift mouth, the steepest drop of its floor (the lowest ground
## across the valley at each step)
func _plan_cataract(S: Dictionary) -> void:
	var a: Vector2 = S["lowerbed"]
	var b: Vector2 = S["riftmouth"]
	var dv := (b - a).normalized()
	var side := Vector2(-dv.y, dv.x)
	var pts: Array = []
	var n := int((a.distance_to(b) + 2200.0) / 20.0)
	for k in n:
		var q := a + dv * (float(k) * 20.0)
		var best := q
		var bh := INF
		for j in range(-12, 13):
			var p := q + side * (float(j) * 15.0)
			if _w(p) < 0.5:
				continue
			var hp := _h(p)
			if hp < bh:
				bh = hp
				best = p
		pts.append([best, bh])
	var best_k := -1
	var best_drop := -INF
	for k in range(0, pts.size() - 4):
		if float(pts[k][1]) == INF or float(pts[k + 4][1]) == INF:
			continue
		var drop := float(pts[k][1]) - float(pts[k + 4][1])
		if drop > best_drop:
			best_drop = drop
			best_k = k
	if best_k < 0:
		notes.append("riftmouth: no floor found for the cataract")
		return
	# the bed's own fall there is a rapid at most (the drawn ground is too smooth to hold a fall), so the fall is cut into it:
	# its lip at the steepest stretch's head, the floor below lowered CAT_DEPTH (xa_region_ground add_step)
	var lip: Vector2 = pts[best_k][0]
	var lip_h := float(pts[best_k][1])
	var nxt: Vector2 = pts[best_k + 4][0]
	var dir := (nxt - lip).normalized() if nxt.distance_to(lip) > 1.0 else dv
	var foot := lip + dir * 7.0
	records.append({"id": "riftmouth.cataract", "kind": "cataract", "station": "riftmouth", "at": [lip.x, lip_h, lip.y],
		"lip": [lip.x, lip_h + 0.4, lip.y], "foot_xz": [foot.x, foot.y], "dir": [dir.x, dir.y], "bed_drop": best_drop,
		"cut": [lip.x, lip.y, lip_h, dir.x, dir.y, CAT_HALF, CAT_DEPTH, CAT_POOL, CAT_POOL_RUN, CAT_RUN],
		"tags": {"biome": "opal valley", "feature": "the Opal Cataract"}})


# ------------------------------------------------------------------------------------------------ the drawing
func _tex(set_name: String, file: String, role: String) -> Texture2D:
	var path := _repo + "/core/materials/library/" + set_name + "/" + file
	var key := path + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	var t: Texture2D = null
	if FileAccess.file_exists(path):
		t = KratorCook.texture_file(path, role)
	_tex_cache[key] = t
	return t


func _ice_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = ICE
	var a := _tex("ice.clear", "albedo.jpg", "albedo")
	if a != null:
		m.set_shader_parameter("ice_albedo_tex", a)
		m.set_shader_parameter("has_ice_tex", true)
	var nn := _tex("ice.clear", "normal.jpg", "normal")
	if nn != null:
		m.set_shader_parameter("ice_normal_tex", nn)
	var r := _tex("ice.clear", "roughness.png", "data")
	if r != null:
		m.set_shader_parameter("ice_rough_tex", r)
	var sa := _tex("ice.glacier", "albedo.jpg", "albedo")
	if sa != null:
		m.set_shader_parameter("snow_albedo_tex", sa)
		m.set_shader_parameter("has_snow_tex", true)
	var sn := _tex("ice.glacier", "normal.jpg", "normal")
	if sn != null:
		m.set_shader_parameter("snow_normal_tex", sn)
	m.set_shader_parameter("snow_tint", Vector3(0.80, 0.84, 0.89))
	m.set_shader_parameter("scallop_strength", 1.14)
	m.set_shader_parameter("transmission_gain", 1.18)
	return m


func _pbr(set_name: String, uv_scale: float, tint: Color = Color(1, 1, 1)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var a := _tex(set_name, "albedo.jpg", "albedo")
	if a != null:
		m.albedo_texture = a
	var nn := _tex(set_name, "normal.jpg", "normal")
	if nn != null:
		m.normal_enabled = true
		m.normal_texture = nn
	var r := _tex(set_name, "roughness.png", "data")
	if r != null:
		m.roughness_texture = r
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / uv_scale
	return m


## an indexed mesh from its arrays, normals from its faces (Godot's front face: (v2 - v0) x (v1 - v0))
static func _mesh(V: PackedVector3Array, UV: PackedVector2Array, UV2: PackedVector2Array, IDX: PackedInt32Array, C := PackedColorArray()) -> ArrayMesh:
	var N := PackedVector3Array()
	N.resize(V.size())
	for t in int(IDX.size() / 3):
		var i0 := IDX[t * 3]
		var i1 := IDX[t * 3 + 1]
		var i2 := IDX[t * 3 + 2]
		var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
		N[i0] += fn
		N[i1] += fn
		N[i2] += fn
	for i in N.size():
		N[i] = N[i].normalized() if N[i].length_squared() > 1e-12 else Vector3.UP
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	arr[Mesh.ARRAY_INDEX] = IDX
	if C.size() == V.size():
		arr[Mesh.ARRAY_COLOR] = C
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _mi(nm: String, mesh: Mesh, mat: Material, at: Vector3, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


var _cl := PackedVector2Array()     # the tongue's centre line, a point every TONGUE_DA metres from the snout
var _cn := PackedVector2Array()     # its across-direction there
const TONGUE_DA := 10.0


## the tongue's centre line: up the valley from the snout, held straight over the snout's first 90 m (the cave's), then
## steering toward the valley's deepest interior (the mask's distance 70 m ahead), at most 0.05 rad every 10 m
func _centre_line(s: Vector2, up: Vector2) -> void:
	_cl = PackedVector2Array()
	_cn = PackedVector2Array()
	var p := s
	var hd := up.angle()
	var n := int(TONGUE_L / TONGUE_DA) + 1
	for k in n:
		var dir := Vector2.from_angle(hd)
		_cl.append(p)
		_cn.append(Vector2(-dir.y, dir.x))
		if float(k) * TONGUE_DA > 90.0:
			var best := hd
			var bd := INF
			for t in range(-4, 5):
				var hh := hd + float(t) * 0.0125
				var dd := _d(p + Vector2.from_angle(hh) * 70.0) + absf(float(t)) * 3.0
				if dd < bd:
					bd = dd
					best = hh
			hd = best
		p += Vector2.from_angle(hd) * TONGUE_DA


## a point of the tongue's frame: a metres up its line, c across
func _tp(a: float, c: float) -> Vector2:
	var f := clampf(a / TONGUE_DA, 0.0, float(_cl.size() - 1))
	var i := mini(int(f), _cl.size() - 2)
	var t := f - float(i)
	var base := _cl[i].lerp(_cl[i + 1], t)
	if a < 0.0:
		base = _cl[0] + (_cl[1] - _cl[0]).normalized() * a
	return base + _cn[i].lerp(_cn[i + 1], t).normalized() * c


## the tongue's thickness at (a up the valley from the snout, c across it), the valley's edge fading it
func _tongue_th(R: Dictionary, a: float, c: float, p: Vector2) -> float:
	if a < 0.0 or a > TONGUE_L:
		return 0.0
	# the margins wander (each side its own, 0.72-1.0 of the grid's width: the grid stays the hull) and the snout is a rounded
	# lobe, the cave's middle foremost and its sides drawn back up to 70 m
	var sd := 1.0 if c >= 0.0 else -1.0
	var wob := 0.86 + 0.08 * sin(a * 0.011 + sd * 1.7) + 0.06 * sin(a * 0.029 + sd * 4.1)
	var W := lerpf(TONGUE_W0, TONGUE_W1, a / TONGUE_L) * wob
	var q := absf(c) / W
	if q >= 1.0:
		return 0.0
	var face := pow(smoothstep(0.0, 34.0, a - 70.0 * q * q), 0.6)
	# the head thins into the firn basin's snow (no cliff at the grid's end)
	var head := 1.0 - smoothstep(TONGUE_L - 600.0, TONGUE_L, a) * 0.85
	var edge := pow(1.0 - q * q, 0.7)
	return float(R["t"]) * face * edge * head * smoothstep(0.0, 90.0, -_d(p))


func _draw_glacier(R: Dictionary) -> void:
	var s := Vector2(float((R["snout"] as Array)[0]), float((R["snout"] as Array)[1]))
	var up := Vector2(float((R["up"] as Array)[0]), float((R["up"] as Array)[1]))
	var side := Vector2(-up.y, up.x)
	var s_y := _h(s)
	var origin := Vector3(s.x, s_y, s.y)
	var ice := _ice_mat()
	_centre_line(s, up)
	# 1. THE TONGUE: a grid up the valley, its surface the ground plus the ice's thickness (its margins sunk under the ground)
	const DA := 10.0
	const NC := 44
	var na := int(TONGUE_L / DA) + 1
	var V := PackedVector3Array()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var IDX := PackedInt32Array()
	var CC := PackedColorArray()
	for ia in na:
		var a := float(ia) * DA
		var W := lerpf(TONGUE_W0, TONGUE_W1, a / TONGUE_L) + 6.0
		for ic in NC + 1:
			var c := lerpf(-W, W, float(ic) / float(NC))
			var p := _tp(a, c)
			var th := _tongue_th(R, a, c, p)
			var y := _h(p) + th - 1.2
			V.append(Vector3(p.x - origin.x, y - origin.y, p.y - origin.z))
			UV.append(Vector2(c / 24.0, a / 24.0))
			UV2.append(Vector2(0.0, 0.0))
			# the shader's masks (ov_glacier_ice.gdshader): r the firn's snow (the upper tongue), g the ice's depth, b the
			# moraine's debris on its margins and its snout
			var qe := absf(c) / W
			var snow := smoothstep(700.0, 1700.0, a) * (1.0 - smoothstep(0.55, 0.95, qe)) * 0.85
			# round the station's portal (its shell, _station_cave) the face is the shell's: bare ice, snow from the brow up, hardly any grit
			# (snow all the way down, as it was, ended at the shell's ice along a ruled line from the brow to the ground)
			var by_portal := (1.0 - smoothstep(26.0, 70.0, absf(c))) * (1.0 - smoothstep(50.0, 130.0, a))
			var brow := 0.0 if by_portal <= 0.0 else smoothstep(0.80, 0.97, th / maxf(_tongue_th(R, a + 34.0 + 70.0 * qe * qe, c, p), 0.1))
			snow = maxf(snow, 0.8 * by_portal * brow)
			var debris := maxf(smoothstep(0.6, 1.0, qe), (1.0 - smoothstep(0.0, 90.0, a)) * 0.55) * (1.0 - snow) * (1.0 - 0.7 * by_portal)
			CC.append(Color(snow, clampf(th / float(R["t"]), 0.0, 1.0), debris, 1.0))
	for ia in na - 1:
		for ic in NC:
			var a0 := float(ia) * DA
			var cmid := lerpf(-1.0, 1.0, (float(ic) + 0.5) / float(NC)) * (lerpf(TONGUE_W0, TONGUE_W1, a0 / TONGUE_L) + 6.0)
			# the portal's recess cut from the snout's face
			if a0 < NOTCH_A and absf(cmid) < NOTCH_W:
				continue
			var i00 := ia * (NC + 1) + ic
			var i10 := i00 + NC + 1
			IDX.append_array([i00, i10, i00 + 1, i00 + 1, i10, i10 + 1])
	_mi("PrismGlacierTongue", _mesh(V, UV, UV2, IDX, CC), ice, origin)
	_count("glacier_tongue")
	# 2. THE CAVE: the station's own (opalvalley/ov_station_look.gd _build_glacier_ice_portal: the snow-corniced cleft, the
	# scalloped sapphire vault, its skylight chamber, the wet cobble bed, the meltwater stream, the calved blocks), built on
	# a ground that is this one's: the drawn ground and the tongue's ice, read through the station's frame turned and moved so
	# its cave site stands in this snout
	_station_cave(R, s, up)
	# 3. THE SERACS of the icefall (the glacier page's serac item), on the tongue's back between 650 and 1,100 m up
	var serac := _station_item("glacier", "serac")
	if serac.is_empty():
		notes.append("glacier: the serac item did not load")
	else:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = serac["mesh"]
		var xf: Array = []
		for k in 160:
			var h := KRand.cell(SEED + 61, k, 1)
			var a := lerpf(650.0, 1100.0, KRand.unit(h))
			var W := lerpf(TONGUE_W0, TONGUE_W1, a / TONGUE_L)
			var c := (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 1.3 * W
			var p := _tp(a, c)
			var th := _tongue_th(R, a, c, p)
			if th < 8.0:
				continue
			var sc := float(serac["scale"]) * lerpf(0.75, 1.35, KRand.unit(KRand.mix32(h + 2)))
			var b := Basis(Vector3.UP, TAU * KRand.unit(KRand.mix32(h + 3))).scaled(Vector3(sc, sc * lerpf(0.8, 1.3, KRand.unit(KRand.mix32(h + 4))), sc))
			xf.append(Transform3D(b, Vector3(p.x, _h(p) + th - 2.5, p.y) - origin))
		mm.instance_count = xf.size()
		for k in xf.size():
			mm.set_instance_transform(k, xf[k])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "PrismGlacierSeracs"
		mmi.multimesh = mm
		mmi.material_override = serac["material"]
		mmi.position = origin
		add_child(mmi)
		_count("seracs", xf.size())


const OvLook := preload("res://opalvalley/ov_station_look.gd")
const CAVE_IN := 16.0                 # the station's cave site stands this far into the ice behind the snout's toe


## the station's glacier cave in this snout (see _draw_glacier); its secondary portal (the station's southern one, on a
## margin this tongue does not have) is left out
func _station_cave(R: Dictionary, s: Vector2, up: Vector2) -> void:
	var site0: Dictionary = OvLook._glacier_cave_site(null, 0)
	var F: Vector2 = site0["fwd"]
	var th := (-up).angle() - F.angle()
	var c := cos(th)
	var sn := sin(th)
	var pw := s + up * CAVE_IN
	var cx := float(site0["cx"])
	var cz := float(site0["cz"])
	var tx := pw.x - (cx * c - cz * sn)
	var tz := pw.y - (cx * sn + cz * c)
	var look: Node3D = OvLook.new()
	look.name = "OpalStationGlacierCave"
	add_child(look)
	look.transform = Transform3D(Basis(Vector3(c, 0.0, sn), Vector3.UP, Vector3(-sn, 0.0, c)), Vector3(tx, 0.0, tz))
	var sg := StationGround.new(self, R, s, up, c, sn, tx, tz)
	look.call("_build_glacier_ice_portal", sg, _repo + "/core/materials/library/")
	# the cave's site as the builder read it (its mouth, floor and axis in the look's frame: tests/xanadu_opal_test.gd walks it)
	look.set_meta("cave_site", OvLook._glacier_cave_site(sg, 0))
	var sec := look.find_child("PrismGlacierSnoutCave_1", true, false)
	if sec != null:
		sec.get_parent().remove_child(sec)
		sec.queue_free()
	_convex_colliders(look)
	var cave := look.find_child("PrismGlacierSnoutCave_0", true, false)
	_count("ice_cave", 1 if cave != null else 0)
	_count("calved_blocks", 1 if look.find_child("CalvedBlueIceBlocks", true, false) != null else 0)
	notes.append("the glacier cave: the station's, %s" % ("built" if cave != null else "MISSING"))


## the station's builder gives its snout's face and its vault trimesh colliders (create_trimesh_collision: one-sided
## ConcavePolygonShape3D); the open world takes volumetric ones only (godot/CLAUDE.md rule 3, xanadu_open_test "no trimesh
## colliders"). A convex decomposition (MeshInstance3D.create_multiple_convex_collisions) of the face, a sheet with the cave's
## notch cut in it, filled the notch: the mouth was closed (tests/xanadu_opal_test.gd "the glacier cave can be walked into",
## 2026-12-09). So each mesh's triangles are binned in HULL_CELL cubes and each bin is one hull of its triangles' corners
## thickened HULL_THICK along their normals: a hull spans only the surface it holds and cannot bridge an opening wider than
## a cell. Returns the hulls made
const HULL_CELL := 2.5
const HULL_THICK := 0.6
func _convex_colliders(root: Node) -> int:
	var n := 0
	for body_v: Node in root.find_children("*", "StaticBody3D", true, false):
		var concave := false
		for ch: Node in body_v.get_children():
			if ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
				concave = true
		if not concave:
			continue
		var mi := body_v.get_parent() as MeshInstance3D
		var bname := body_v.name
		body_v.get_parent().remove_child(body_v)
		body_v.free()
		if mi == null or mi.mesh == null:
			continue
		var F: PackedVector3Array = mi.mesh.get_faces()
		var bins := {}
		for t in range(0, F.size() - 2, 3):
			var a := F[t]
			var b := F[t + 1]
			var c := F[t + 2]
			var nn := (b - a).cross(c - a)
			if nn.length_squared() < 1e-10:
				continue
			nn = nn.normalized() * (0.5 * HULL_THICK)
			var m := (a + b + c) / 3.0
			var key := Vector3i(floori(m.x / HULL_CELL), floori(m.y / HULL_CELL), floori(m.z / HULL_CELL))
			if not bins.has(key):
				bins[key] = PackedVector3Array()
			var pts: PackedVector3Array = bins[key]
			for v: Vector3 in [a, b, c]:
				pts.append(v + nn)
				pts.append(v - nn)
			bins[key] = pts
		var body := StaticBody3D.new()
		body.name = bname
		mi.add_child(body)
		for key: Vector3i in bins:
			var sh := ConvexPolygonShape3D.new()
			sh.points = bins[key]
			var cs := CollisionShape3D.new()
			cs.shape = sh
			body.add_child(cs)
			n += 1
	notes.append("the glacier cave's colliders: %d hulls of %.1f m cells in place of the station's trimesh" % [n, HULL_CELL])
	return n


## the open world's ground as the station's sampler reads it (terrain_h, water_h in the station's frame): the drawn ground
## and, over the tongue, its ice
class StationGround extends RefCounted:
	var o: Node = null
	var R: Dictionary
	var s: Vector2
	var up: Vector2
	var side: Vector2
	var c := 1.0
	var sn := 0.0
	var tx := 0.0
	var tz := 0.0

	func _init(p_o: Node, p_R: Dictionary, p_s: Vector2, p_up: Vector2, p_c: float, p_sn: float, p_tx: float, p_tz: float) -> void:
		o = p_o
		R = p_R
		s = p_s
		up = p_up
		side = Vector2(-p_up.y, p_up.x)
		c = p_c
		sn = p_sn
		tx = p_tx
		tz = p_tz

	func terrain_h(x: float, z: float) -> float:
		var w := Vector2(x * c - z * sn + tx, x * sn + z * c + tz)
		var d := w - s
		var g: float = o.call("_h", w)
		var t: float = o.call("_tongue_th", R, d.dot(up), d.dot(side), w)
		return g + maxf(t - 1.2, 0.0)

	func water_h(_x: float, _z: float) -> float:
		return -1e9


## THE VALLEY'S CLIFFS: the ground's shader (esper/es_ground.gdshader, opal_*) given the valley's mask in the scene frame, so
## its faces take the station's strata, ironstone and opal lenses inside the valley and fade out across its band
func _ground_strata() -> void:
	var m: ShaderMaterial = region.get("mat_ground")
	if m == null:
		return
	var M: Dictionary = XaOpal._mask
	var bx: Vector4 = M["box"]
	var off: Vector2 = region.get("off")
	# the mask's cells' edges (cell i spans lo + i cell): its texture's 0..1 over lo .. lo + n cell, so linear filtering
	# reads each cell's value at its centre
	var x1 := bx.x + float(M["nx"]) * float(M["cell"])
	var z1 := bx.y + float(M["nz"]) * float(M["cell"])
	m.set_shader_parameter("opal_mask", ImageTexture.create_from_image(M["img"] as Image))
	m.set_shader_parameter("opal_box", Vector4(bx.x - off.x, bx.y - off.y, x1 - off.x, z1 - off.y))
	m.set_shader_parameter("opal_band", XaOpal.band)
	m.set_shader_parameter("opal_on", 1.0)
	if OS.get_cmdline_user_args().has("--no-opal-far"):      # (the seams as they were to 2026-12-24: from kilometres off, ruled rows of dots)
		m.set_shader_parameter("opal_far", 0.0)
	notes.append("the valley's cliffs: the ground's strata on, box %s" % str(Vector4(bx.x - off.x, bx.y - off.y, x1 - off.x, z1 - off.y)))


## a station page's item (one of its MultiMeshes): its mesh, material and instances' median scale
func _station_item(st: String, name_k: String) -> Dictionary:
	var wj := XaOpal.ST_DIR + st + "/world.json"
	if not FileAccess.file_exists(wj):
		return {}
	var w := KratorWorld.build(wj)
	if w == null:
		return {}
	var out := {}
	var items := w.get_node_or_null("Items")
	if items != null:
		for child in items.get_children():
			var mmi := child as MultiMeshInstance3D
			if mmi == null or str((mmi.get_meta("krator", {}) as Dictionary).get("name", "")) != name_k:
				continue
			var mm := mmi.multimesh
			var sc := PackedFloat32Array()
			for k in mm.instance_count:
				sc.append(mm.get_instance_transform(k).basis.get_scale().y)
			sc.sort()
			out = {"mesh": mm.mesh, "material": mmi.material_override if mmi.material_override != null else mm.mesh.surface_get_material(0),
				"scale": sc[sc.size() / 2] if sc.size() > 0 else 1.0}
			break
	w.free()
	return out


func _still(level_col: Vector3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = STILL
	m.set_shader_parameter("colour", level_col)
	m.set_shader_parameter("roughness", 0.05)
	return m


func _draw_terraces(R: Dictionary) -> void:
	var p0 := Vector2(float((R["at"] as Array)[0]), float((R["at"] as Array)[2]))
	var down := Vector2(float((R["down"] as Array)[0]), float((R["down"] as Array)[1]))
	var side := Vector2(-down.y, down.x)
	var origin := Vector3(p0.x, _h(p0), p0.y)
	# Warm ivory opaline travertine tint blends naturally into slope grass/rock instead of stark floating white
	var sinter := _pbr("ground.sinter.opaline", 3.0, Color(0.90, 0.88, 0.83))
	var water := _still(Vector3(0.10, 0.36, 0.40))
	var V := PackedVector3Array()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var I := PackedInt32Array()
	var WV := PackedVector3Array()
	var WI := PackedInt32Array()
	const NS := 28
	var n_pool := int(R["pools"])
	var step_m := float(R["step"])

	# 1. Grounded continuous travertine mineral apron sheet hugging the hillside beneath the entire cascade,
	# feathered deeply into the slope (-1.35 m at outer rim) so zero pool rim ever looks like it hovers on grass.
	var ap_na := 26
	var ap_nc := 14
	var ap_len := float(n_pool - 1) * step_m + 14.0
	var ap_b := V.size()
	for ia in ap_na + 1:
		var t_a := float(ia) / float(ap_na)
		var along := lerpf(-6.5, ap_len - 6.5, t_a)
		var w_half := 9.8 + 2.4 * sin(t_a * PI) + 1.2 * sin(along * 0.22)
		for ic in ap_nc + 1:
			var t_c := lerpf(-1.0, 1.0, float(ic) / float(ap_nc))
			var pa := p0 + down * along + side * (t_c * w_half)
			var edge_a := clampf(minf(t_a, 1.0 - t_a) * 5.0, 0.0, 1.0)
			var edge_c := 1.0 - smoothstep(0.45, 1.0, absf(t_c))
			var deposit := edge_a * edge_c
			var hy := _h(pa) + lerpf(-1.35, 0.16, deposit)
			V.append(Vector3(pa.x, hy, pa.y) - origin)
			UV.append(Vector2(t_c * 3.0, along * 0.25))
			UV2.append(Vector2.ZERO)
	for ia in ap_na:
		for ic in ap_nc:
			var i00 := ap_b + ia * (ap_nc + 1) + ic
			var i10 := i00 + ap_nc + 1
			# CCW from below -> outward normal +Y (matches Godot front face in _mesh: (v2-v0) x (v1-v0))
			I.append_array([i00, i10, i00 + 1, i00 + 1, i10, i10 + 1])

	# 2. Stepped rimstone pools with wide flared flowstone skirts sunk deep into the terrain (-1.5 m)
	for k in n_pool:
		var h := KRand.cell(SEED + 83, k, int(p0.x) & 1023)
		var c := p0 + down * (float(k) * step_m) + side * (KRand.unit(h) - 0.5) * 4.4
		var rp := lerpf(3.4, 5.4, KRand.unit(KRand.mix32(h + 1)))
		var lv := _h(c)
		for m in 12:
			var a := TAU * float(m) / 12.0
			lv = maxf(lv, _h(c + Vector2(cos(a), sin(a)) * rp))
		lv += 0.26
		var b := V.size()
		for m in NS + 1:
			var a := TAU * float(m) / float(NS)
			var wob := 1.0 + 0.12 * sin(a * 3.0 + float(k))
			var dir := Vector2(cos(a), sin(a))
			var pi := c + dir * rp * wob
			var po := c + dir * (rp * wob + 0.72)
			var p_mid := po + dir * 0.95
			var p_foot := po + dir * 2.1
			var hy_mid := lerpf(lv, _h(p_mid), 0.52)
			var hy_foot := _h(p_foot) - 1.5
			var hy_in := _h(pi) - 0.8
			# inner top, outer top, mid flowstone shoulder, deep flared foot, inner wall foot
			V.append(Vector3(pi.x, lv + 0.12, pi.y) - origin)
			V.append(Vector3(po.x, lv + 0.04, po.y) - origin)
			V.append(Vector3(p_mid.x, hy_mid, p_mid.y) - origin)
			V.append(Vector3(p_foot.x, hy_foot, p_foot.y) - origin)
			V.append(Vector3(pi.x, hy_in, pi.y) - origin)
			for q in 5:
				UV.append(Vector2(float(m) / 4.0, float(q) * 0.28))
				UV2.append(Vector2.ZERO)
		for m in NS:
			var r0 := b + m * 5
			var r1 := r0 + 5
			I.append_array([r0, r0 + 1, r1, r1, r0 + 1, r1 + 1])
			I.append_array([r0 + 1, r0 + 2, r1 + 1, r1 + 1, r0 + 2, r1 + 2])
			I.append_array([r0 + 2, r0 + 3, r1 + 2, r1 + 2, r0 + 3, r1 + 3])
			I.append_array([r0 + 4, r0, r1 + 4, r1 + 4, r0, r1])
		# pool water fan
		var wb := WV.size()
		WV.append(Vector3(c.x, lv, c.y) - origin)
		for m in NS:
			var a := TAU * float(m) / float(NS)
			var wob := 1.0 + 0.12 * sin(a * 3.0 + float(k))
			var pw := c + Vector2(cos(a), sin(a)) * (rp * wob + 0.06)
			WV.append(Vector3(pw.x, lv, pw.y) - origin)
		for m in NS:
			WI.append_array([wb, wb + 1 + ((m + 1) % NS), wb + 1 + m])
	_mi("SinterTerraces_%s" % R["id"], _mesh(V, UV, UV2, I), sinter, origin)
	var WUV := PackedVector2Array()
	WUV.resize(WV.size())
	_mi("SinterTerracePools_%s" % R["id"], _mesh(WV, WUV, WUV, WI), water, origin, false)
	_count("sinter_terraces")


func _draw_adit(R: Dictionary) -> void:
	var p := Vector2(float((R["at"] as Array)[0]), float((R["at"] as Array)[2]))
	var out := Vector2(float((R["out"] as Array)[0]), float((R["out"] as Array)[1]))
	# the portal's sill: the ground a few metres out from the face
	var sill := p + out * 2.0
	var gy := _h(sill)
	var yaw := atan2(out.x, out.y)
	var root := Node3D.new()
	root.name = "Adit_%s" % R["id"]
	root.position = Vector3(sill.x, gy, sill.y)
	root.rotation = Vector3(0.0, yaw, 0.0)
	add_child(root)
	var timber := _pbr("wood.beam", 1.2, Color(0.76, 0.66, 0.56))
	var collar := _pbr("rock.limestone.karst", 2.0, Color(0.38, 0.36, 0.34))
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.012, 0.012, 0.014)
	dark.roughness = 1.0
	var box := func(nm: String, size: Vector3, at: Vector3, mat: Material) -> void:
		var bm := BoxMesh.new()
		bm.size = size
		var mi := MeshInstance3D.new()
		mi.name = nm
		mi.mesh = bm
		mi.material_override = mat
		mi.position = at
		root.add_child(mi)
	# Heavy stone headwall & side wing walls sunk into the hillside behind the timber portal (0 seam gaps)
	box.call("CollarL", Vector3(2.2, 5.4, 3.8), Vector3(-3.0, 1.5, -1.6), collar)
	box.call("CollarR", Vector3(2.2, 5.4, 3.8), Vector3(3.0, 1.5, -1.6), collar)
	box.call("CollarTop", Vector3(8.2, 1.9, 3.8), Vector3(0.0, 4.6, -1.6), collar)
	# local +z is out of the face: the drive runs 12 m into -z, its floor at the sill's ground
	box.call("Drive", Vector3(3.8, 3.6, 12.0), Vector3(0.0, 1.8, -6.1), dark)
	box.call("PostL", Vector3(0.42, 4.1, 0.42), Vector3(-2.0, 1.95, 0.2), timber)
	box.call("PostR", Vector3(0.42, 4.1, 0.42), Vector3(2.0, 1.95, 0.2), timber)
	box.call("Lintel", Vector3(4.9, 0.48, 0.56), Vector3(0.0, 3.9, 0.2), timber)
	box.call("Cap", Vector3(5.6, 0.28, 2.0), Vector3(0.0, 4.25, -0.25), timber)
	# Ore-cart timber rail spur supported on a grounded stone/timber embankment pier reaching deep into the slope
	for si in 6:
		var lz_t := 1.0 + float(si) * 1.5
		var wpt := sill + out * lz_t
		var drop := maxf(0.4, gy - _h(wpt) + 1.2)
		box.call("Pier_%d" % si, Vector3(2.8, drop, 1.55), Vector3(0.0, -drop * 0.5 + 0.02, lz_t), collar)
		box.call("Tie_%d" % si, Vector3(2.2, 0.14, 0.24), Vector3(0.0, 0.08, lz_t), timber)
	box.call("RailL", Vector3(0.14, 0.16, 9.2), Vector3(-0.68, 0.20, 4.8), collar)
	box.call("RailR", Vector3(0.14, 0.16, 9.2), Vector3(0.68, 0.20, 4.8), collar)
	# Broad grounded spoil fan spilling down the slope (base buried cleanly inside terrain)
	var cm := CylinderMesh.new()
	cm.top_radius = 1.4
	cm.bottom_radius = 9.0
	cm.height = 3.6
	var sp := sill + out * 10.5
	var mi := MeshInstance3D.new()
	mi.name = "Spoil_%s" % R["id"]
	mi.mesh = cm
	mi.material_override = _pbr("ground.sinter.opaline", 2.0, Color(0.66, 0.62, 0.58))
	mi.position = Vector3(sp.x, _h(sp) - 0.1, sp.y)
	add_child(mi)
	_count("adits")


func _draw_cataract(R: Dictionary) -> void:
	var c := OvCataract.new()
	c.name = "OpalCataract"
	add_child(c)
	var drop := float(R["drop"])
	c.build({"lip": R["lip"], "foot": R["foot"], "dir": R["dir"], "lip_w": clampf(drop * 0.6, 22.0, 46.0), "foot_w": clampf(drop * 0.9, 30.0, 64.0), "pool_r": 26.0})
	_count("cataract")
