extends "res://esper/es_town.gd"
## THEODIGA TODAY'S TOWN ON THE EAST BENCH (the owner, 2026-12-08: A+): settlements/theodiga/world/lay_town.js's records
## (godot/data/theodiga/town-laid.json: src/40-th-town.js's town, the page's design unchanged, set down on the bench in the world
## dam frame) drawn by the laid-town drawer Esper and Erehwon share (esper/es_town.gd): the scrap Xanadu set and the Qiblai kit
## through KratorMultikitCity, a volumetric box a building, the streets as ground strips. Its ground is the bake's own
## (town-ground.bin: the region's height_at sampled in the dam frame with the dam's cut made), so every lot sits where the
## bake seated it. Built under a node in the dam frame (the dam's foot and turn, scale 1): xa_theodiga_mount.gd places it.

const GROUND := "res://data/theodiga/town-ground"
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const XaFields := preload("res://xanadu/xa_fields.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")


static func _resolve_kit_dir() -> String:
	for d: String in ["res://data/theodiga/kits", "res://data/xanadu-lake/kits", "res://data/kits"]:
		if FileAccess.file_exists("%s/xanadu-scrap.glb.json" % d):
			return d
	return "res://data/kits"


## the town's ground: town-ground.bin, bilinear (the dam frame, y over the foot); `meta` for es_town's tracks (none here)
class TownGround:
	extends RefCounted
	var meta := {}
	var x0 := 0.0
	var z0 := 0.0
	var step := 4.0
	var nx := 0
	var nz := 0
	var h := PackedInt32Array()

	func load_from(base: String) -> bool:
		var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
		if not (J is Dictionary) or not FileAccess.file_exists(base + ".bin"):
			return false
		x0 = float(J["x0"])
		z0 = float(J["z0"])
		step = float(J["step"])
		nx = int(J["nx"])
		nz = int(J["nz"])
		var b := FileAccess.get_file_as_bytes(base + ".bin")
		h.resize(nx * nz)
		for i in range(nx * nz):
			h[i] = b.decode_s16(i * 2)
		return true

	func _at(ix: int, iz: int) -> float:
		return float(h[clampi(iz, 0, nz - 1) * nx + clampi(ix, 0, nx - 1)]) * 0.1

	## the terrace streets' benches cut into the ground (lay_town.js town-cut.bin: the bake's ground with every bench cut in, float32
	## on a square grid about the benches whose nodes are the bake's, so read bilinearly it is the bake's own ground wherever no bench
	## is). The town is drawn on it and the region's ground cut with it (xa_theodiga_mount.gd), so the two agree
	var cut := PackedFloat32Array()
	var cut_meta := {}
	var cx0 := 0.0
	var cz0 := 0.0
	var cn := 0
	var ccell := 1.0

	func load_cut(dir: String, meta: Variant) -> bool:
		if not (meta is Dictionary):
			return false
		var M: Dictionary = meta
		var path := dir.path_join(str(M.get("file", "town-cut.bin")))
		if not FileAccess.file_exists(path):
			return false
		var a := FileAccess.get_file_as_bytes(path).to_float32_array()
		var n := int(M["n"])
		if a.size() != n * n:
			return false
		cut = a
		cut_meta = M
		cn = n
		ccell = float(M["cell"])
		cx0 = float(M["cx"]) - float(M["ghalf"])
		cz0 = float(M["cz"]) - float(M["ghalf"])
		# the walker's ground at the walls (lay_town.js town-cut-col.bin): the town's ground body's heights, then the 4 m cells' ceiling
		var C: Variant = M.get("col", null)
		if C is Dictionary and FileAccess.file_exists(dir.path_join(str((C as Dictionary)["file"]))):
			var b := FileAccess.get_file_as_bytes(dir.path_join(str((C as Dictionary)["file"]))).to_float32_array()
			if b.size() == 2 * n * n:
				col_body = b.slice(0, n * n)
				col_low = b.slice(n * n)
				col_nolow = float((C as Dictionary)["nolow"]) * 0.5
		return true

	## THE WALKER'S GROUND AT THE WALLS (the owner, 2026-12-21: the stairs between the terraces "are unwalkable"): the open world's
	## walker stands on 4 m cells (krator/eh_region_ground.gd COL_CELL), so the cell spanning a wall's foot and its top stood as a
	## slope up to 4 m out over the street and over the flights' feet. The town carries its own body on the cut grid (col_body:
	## the cut ground near the benches, sunk elsewhere; build_ground_body) and the 4 m cells are held under it (col_low_at, the
	## ceiling a 4 m node takes: the least of the town's ground about it, less 0.3; INF where the town's body does not cover it)
	var col_body := PackedFloat32Array()
	var col_low := PackedFloat32Array()
	var col_nolow := 5.0e8

	## the ceiling at (x, z) (the dam frame, y over the foot) for a 4 m node of the open world's walker ground; INF where none.
	## Pure (the region's collision worker calls it)
	func col_low_at(x: float, z: float) -> float:
		if col_low.is_empty():
			return INF
		var fx := (x - cx0) / ccell
		var fz := (z - cz0) / ccell
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		if ix < 0 or iz < 0 or ix >= cn - 1 or iz >= cn - 1:
			return INF
		var k := iz * cn + ix
		var a := col_low[k]
		var b := col_low[k + 1]
		var c := col_low[k + cn]
		var d := col_low[k + cn + 1]
		if a > col_nolow or b > col_nolow or c > col_nolow or d > col_nolow:
			return INF
		var tx := fx - ix
		var tz := fz - iz
		return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)

	## the town's ground body's height at (x, z) (the dam frame, y over the foot); NAN off its grid or where it is sunk
	func col_body_at(x: float, z: float) -> float:
		if col_body.is_empty():
			return NAN
		var fx := (x - cx0) / ccell
		var fz := (z - cz0) / ccell
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		if ix < 0 or iz < 0 or ix >= cn - 1 or iz >= cn - 1:
			return NAN
		var k := iz * cn + ix
		var tx := fx - ix
		var tz := fz - iz
		return lerpf(lerpf(col_body[k], col_body[k + 1], tx), lerpf(col_body[k + cn], col_body[k + cn + 1], tx), tz)

	## a wider bake read past this one's edge (the villages': the province's ground at 8 m, godot/tools/theodiga_town_ground.gd
	## --out province-ground; settlements/theodiga/world/lay_villages.js reads the two the same way)
	var outer: TownGround = null

	func inside(x: float, z: float) -> bool:
		return x >= x0 and z >= z0 and x <= x0 + (nx - 2) * step and z <= z0 + (nz - 2) * step

	## the bake's ground, without the benches (a wall's top, the cut's depth)
	func raw_height_at(x: float, z: float) -> float:
		if outer != null and not inside(x, z):
			return outer.raw_height_at(x, z)
		var fx := (x - x0) / step
		var fz := (z - z0) / step
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		var tx := fx - ix
		var tz := fz - iz
		return lerpf(lerpf(_at(ix, iz), _at(ix + 1, iz), tx), lerpf(_at(ix, iz + 1), _at(ix + 1, iz + 1), tx), tz)

	func height_at(x: float, z: float) -> float:
		if cn > 0:
			var fx := (x - cx0) / ccell
			var fz := (z - cz0) / ccell
			var ix := int(floor(fx))
			var iz := int(floor(fz))
			if ix >= 0 and iz >= 0 and ix < cn - 1 and iz < cn - 1:
				var tx := fx - ix
				var tz := fz - iz
				var k := iz * cn + ix
				return lerpf(lerpf(cut[k], cut[k + 1], tx), lerpf(cut[k + cn], cut[k + cn + 1], tx), tz)
		return raw_height_at(x, z)


## the bake this drawer stands its lots on (another province's villages name their own: xa_viridian_mount.gd, the estate's)
var ground_base := GROUND


func _init() -> void:
	data_dir = "res://data/theodiga/"
	laid_file = "town-laid.json"
	default_kit = "xanadu-scrap"
	preload_camel_protos = false
	kit_order = ["xanadu-scrap", "qiblai", "xanadu-atitlan", "xanadu"]
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func load_data() -> bool:
	if not super.load_data():
		return false
	var g := TownGround.new()
	if not g.load_from(ground_base):
		push_error("xa_theodiga_town: no %s.bin (godot/tools/theodiga_town_ground.gd)" % ground_base)
		return false
	if not (laid.get("benches", []) as Array).is_empty() and not g.load_cut(data_dir, laid.get("bench_cut", null)):
		push_warning("xa_theodiga_town: the benches' cut ground (town-cut.bin, lay_town.js) did not load: the terrace streets follow the slope")
	# the villages' records name the wider ground they stand on past the town's bake (lay_villages.js `ground_outer`)
	if laid.has("ground_outer"):
		var o := TownGround.new()
		if o.load_from(data_dir.path_join(str(laid["ground_outer"]))):
			g.outer = o
		else:
			push_error("xa_theodiga_town: no %s (godot/tools/theodiga_town_ground.gd --out)" % str(laid["ground_outer"]))
			return false
	ground = g
	# the kit a lot is drawn from (its key's prefix), and the ways' points as es_town draws them ([x, z]; the bake keeps y too)
	# a variant the pack lacks is drawn as the key's #0 (multikit_city's fallback); named so here, because es_town loads only the
	# prototypes the lots name, and a key no lot asks at #0 would not load its #0 (its lots fell to massing boxes)
	var kdir := _resolve_kit_dir()
	var packs := {}
	for kid: String in kit_order:
		var mpath := "%s/%s.glb.json" % [kdir, kid]
		var M: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath)) if FileAccess.file_exists(mpath) else null
		packs[kid] = (M as Dictionary).get("prototypes", {}) if M is Dictionary else {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		# the hill town names its kit (hill_town.js: the Atitlan stone houses are xanadu-atitlan's); else by the key's prefix
		if not L.has("kit"):
			L["kit"] = "qiblai" if str(L["key"]).begins_with("qb_") else "xanadu-scrap"
		if not packs.has(L["kit"]):
			packs[L["kit"]] = {}
		if not (packs[L["kit"]] as Dictionary).is_empty() and not (packs[L["kit"]] as Dictionary).has(str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			L["v"] = 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var p2: Array = []
		for p_v: Variant in (w["pts"] as Array):
			p2.append([float(p_v[0]), float(p_v[2])])
		w["pts"] = p2
	return true


func build_buildings(town_root: Node3D) -> void:
	var saved_dir := data_dir
	var kdir := _resolve_kit_dir()
	if kdir.ends_with("/kits"):
		data_dir = kdir.trim_suffix("kits")
	super.build_buildings(town_root)
	data_dir = saved_dir


## THE FAR HOUSES (2026-12-24): facing the terraces the buildings were 15 of the frame's 35 ms and 11.7 M of its 23.2 M
## primitives, every surface at full detail and casting at any distance. As the open world's shared city has them
## (xsphere/xs_lake_town_build.gd set_shared_city): mesh LODs, and past 150 m boxes for the sun's shadow (_fit_boxes). The
## chunks are es_town's own cells, so its split (_cull_ready) leaves them, and the stand-ins' lists of casters, whole.
## --no-mesh-lods, --no-shadow-stand-ins: as before (A/B)
func _tune_city(c: KratorMultikitCity) -> void:
	c.mesh_lods = true
	if not OS.get_cmdline_user_args().has("--no-shadow-stand-ins"):
		c.chunk_m = CHUNK_M
		c.shadow_near_m = 150.0


## the stand-ins are kept out of es_town's pass (a box stands at its house's middle, so by its cells they would be split and the
## boxes the switch holds freed). The surfaces es_town makes shadowless (under SHADOW_MIN_M) are off the stand-ins' lists: a
## chunk come near again would have set them casting
func _cull_ready(inst_parent: Node) -> void:
	if city_root == null or not city_root.has_meta("shadow_chunks"):
		super._cull_ready(inst_parent)
		return
	var boxes: Array = ((city_root.get_meta("shadow_chunks") as Dictionary)["chunks"] as Array).map(func(r: Dictionary) -> Node: return r["proxy"])
	for b: Node in boxes:
		inst_parent.remove_child(b)
	super._cull_ready(inst_parent)
	_fit_boxes()
	for b: Node in boxes:
		inst_parent.add_child(b)
	var n := 0
	var lost := 0
	for rec_v: Variant in ((city_root.get_meta("shadow_chunks") as Dictionary)["chunks"] as Array):
		var rec: Dictionary = rec_v
		for m_v: GeometryInstance3D in (rec["casters"] as Array):
			lost += 1 if m_v.is_queued_for_deletion() else 0
		rec["casters"] = (rec["casters"] as Array).filter(func(m: GeometryInstance3D) -> bool:
			return not m.is_queued_for_deletion() and m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		n += (rec["casters"] as Array).size()
	stats["shadow_chunks"] = ((city_root.get_meta("shadow_chunks") as Dictionary)["chunks"] as Array).size()
	stats["shadow_casters"] = n
	stats["shadow_casters_split"] = lost   # (0: the chunks are the pass's own cells)
	if not OS.get_cmdline_user_args().has("--no-far-merge"):
		_merge_far(inst_parent)


## THE FAR HOUSES MERGED (2026-12-24): 420 houses of 97 designs were some 6,500 opaque batches, a surface a chunk, and the
## calls were most of what the buildings still cost facing the terraces. Each design's opaque surfaces that es_town draws at
## any distance (the ones under 6 m have gone by 260 m) are joined into one mesh, each surface's colour (its map's mean x its
## tint) in the vertices, on the library's own shader so sun, snow and weather fall on it as on the pieces. A chunk past
## FAR_M draws its designs by these. Its glass and lit panes are joined too, a mesh a chunk for each of the packs' own
## kinds of pane (_far_glass), so the windows are as they were, night and day. A mural keeps its own.
## The pieces es_town ends at 90 and 260 m are hidden with a chunk wholly past that, so the engine need not range each
## (some 300 draws of 2,800 fewer facing the terraces, the same pictures, and no frame time that could be measured, 2026-12-26:
## the frame waits on the GPU, not on its calls)
## The rooms' side of a cut surface (THE INDOOR LAYERS) stays in: it holds parts of the fronts, and leaving it out tore holes in
## them for no speed that could be measured (2026-12-25).
## --no-far-merge: every surface at any distance, as before; --no-far-glass: the panes and small pieces so (A/B)
const FAR_M := 260.0
const FAR_HYST_M := 16.0
const FAR_SIZE_M := 6.0   # es_town's _cull_ready: a surface under this ends at 260 m
const SMALL_END_M := 280.0   # its longest range (260) and margin (20)
var far_chunks: Array = []   # [{c: the chunk's middle, near, fine: the nodes the far ones stand for, far: [node], small: the ranged nodes, small_m: hidden past this, small_on}]
var far_meshes := {}   # proto id -> its joined ArrayMesh


static func _far_joins(surf: Dictionary) -> bool:
	if bool(surf.get("glass", false)) or bool(surf.get("emissive", false)) or str(surf.get("fam", "")).contains("xatM_"):
		return false
	var m: Material = surf.get("material")
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		return (sh == KratorKmat.LIB or sh == KratorKmat.LIB_TWOSIDED) and (m as ShaderMaterial).get_shader_parameter("unlit") != true
	return m is BaseMaterial3D and (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not (m as BaseMaterial3D).emission_enabled


static var _means := {}   # texture -> its mean colour, linear


static func _tex_mean(t: Texture2D) -> Color:
	if t == null:
		return Color.WHITE
	if _means.has(t):
		return _means[t]
	var out := Color.WHITE
	var im := t.get_image()
	if im != null and not im.is_empty():
		im = im.duplicate()
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		im.clear_mipmaps()
		var s := Vector3.ZERO
		var n := 0
		for y in range(0, im.get_height(), maxi(1, im.get_height() / 48)):
			for x in range(0, im.get_width(), maxi(1, im.get_width() / 48)):
				var c := im.get_pixel(x, y).srgb_to_linear()
				s += Vector3(c.r, c.g, c.b)
				n += 1
		out = Color(s.x / n, s.y / n, s.z / n)
	_means[t] = out
	return out


## a surface's colour (linear) and whether its vertices tint it
static func _far_colour(m: Material) -> Array:
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		var c := Color.WHITE
		if sm.get_shader_parameter("has_albedo") != false:
			c = _tex_mean(sm.get_shader_parameter("albedo_tex") as Texture2D)
		var k: Variant = sm.get_shader_parameter("colour")
		if k is Vector3:
			c = Color(c.r * (k as Vector3).x, c.g * (k as Vector3).y, c.b * (k as Vector3).z)
		elif k is Color:
			c = Color(c.r * (k as Color).r, c.g * (k as Color).g, c.b * (k as Color).b)
		return [c, sm.get_shader_parameter("tint") != false]
	var st := m as BaseMaterial3D
	var a := st.albedo_color.srgb_to_linear()
	return [a * _tex_mean(st.albedo_texture), st.vertex_color_use_as_albedo]


static func _far_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = KratorKmat.LIB_TWOSIDED
	m.set_shader_parameter("has_albedo", false)
	m.set_shader_parameter("has_normal", false)
	m.set_shader_parameter("has_rough", false)
	m.set_shader_parameter("tint", true)
	m.set_shader_parameter("roughness_k", 0.85)
	m.set_shader_parameter("specular_k", 0.35)
	m.set_shader_parameter("weather_k", Vector4(0.9, 0.8, 0.3, 0.5))
	return m


## THE FAR HOUSES' LODS, A COLOUR AT A TIME (2026-12-27): many a front is white boards over a black backing, each board a piece
## of its own, and the engine's simplifier over the whole joined mesh dropped every board narrower than its error: upper storeys
## turned black or brown at the first coarser step. That step also came late (some 0.9 m of error, for the whole house has to
## give up a third of itself at once). Here the triangles of each colour are simplified by themselves and may not lose the
## area they show (KEEP of it, each way they mostly face); boards that cannot be simplified so lose their thin edges alone. A
## step of the house is every colour at its coarsest within that error. --no-colour-lods: the whole at once, as before (A/B)
const FAR_LOD_M: Array[float] = [0.12, 0.25, 0.5, 1.0, 2.0, 4.0]   # the steps' errors
const FAR_KEEP := 0.8
# timed 3 runs each against --no-colour-lods (noon, theodiga / theodiga-walls): 14% / 12% fewer triangles, GPU 25.1 against 25.7 ms and
# 27.2 against 27.9 ms on average, inside the 4-7 ms the runs drift: no gain shown
const FAR_LOD_BIAS := 0.5   # a step is taken at 2 px of error for the screen's 1 (the stills agree; at 3 px the window trim goes)


## the area some triangles show from each of the six ways
static func _shown(V: PackedVector3Array, ix: PackedInt32Array) -> PackedFloat32Array:
	var p := Vector3.ZERO
	var m := Vector3.ZERO
	for t in range(0, ix.size() - 2, 3):
		var a := V[ix[t]]
		var c := (V[ix[t + 1]] - a).cross(V[ix[t + 2]] - a)
		p += c.max(Vector3.ZERO)
		m -= c.min(Vector3.ZERO)
	return PackedFloat32Array([p.x * 0.5, p.y * 0.5, p.z * 0.5, m.x * 0.5, m.y * 0.5, m.z * 0.5])


## has a colour kept the area it had, each way it mostly faces, at a step of error e (drawn where e is a pixel or so: what
## showed under nine of those may go)
static func _kept(was: PackedFloat32Array, now: PackedFloat32Array, e: float) -> bool:
	var most := 0.0
	for w: float in was:
		most = maxf(most, w)
	for d in 6:
		if was[d] >= maxf(maxf(1.0, 9.0 * e * e), most * 0.25) and now[d] < was[d] * FAR_KEEP:
			return false
	return true


## the triangles less those thinner than `thin`
static func _no_slivers(V: PackedVector3Array, ix: PackedInt32Array, thin: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	for t in range(0, ix.size() - 2, 3):
		var a := V[ix[t]]
		var b := V[ix[t + 1]]
		var c := V[ix[t + 2]]
		var side := sqrt(maxf(a.distance_squared_to(b), maxf(b.distance_squared_to(c), c.distance_squared_to(a))))
		if (b - a).cross(c - a).length() >= thin * side:
			out.append(ix[t])
			out.append(ix[t + 1])
			out.append(ix[t + 2])
	return out


## a joined mesh's triangles by their colour (to a sixteenth, as the eye has it)
static func _by_colour(C: PackedColorArray, I: PackedInt32Array) -> Dictionary:
	var lists := {}
	var key := {}   # a colour -> its key: the colours are few, the triangles many
	for t in range(0, I.size() - 2, 3):
		var c0 := C[I[t]]
		if not key.has(c0):
			var c := c0.linear_to_srgb()
			key[c0] = (clampi(int(c.r * 15.99), 0, 15) << 8) | (clampi(int(c.g * 15.99), 0, 15) << 4) | clampi(int(c.b * 15.99), 0, 15)
		var k: int = key[c0]
		if not lists.has(k):
			lists[k] = []
		var l: Array = lists[k]
		l.append(I[t])
		l.append(I[t + 1])
		l.append(I[t + 2])
	for k: int in lists:
		lists[k] = PackedInt32Array(lists[k])
	return lists


static func _colour_lods(V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, I: PackedInt32Array) -> Dictionary:
	var parts := _by_colour(C, I)
	var steps: Array = []   # a colour's triangles at each error of FAR_LOD_M
	for k: int in parts:
		var ix: PackedInt32Array = parts[k]
		var was := _shown(V, ix)
		var to := {}
		var back := PackedInt32Array()
		var pv := PackedVector3Array()
		var pn := PackedVector3Array()
		var pi := PackedInt32Array()
		for i: int in ix:
			if not to.has(i):
				to[i] = pv.size()
				back.append(i)
				pv.append(V[i])
				pn.append(N[i])
			pi.append(to[i])
		var arrs := []
		arrs.resize(Mesh.ARRAY_MAX)
		arrs[Mesh.ARRAY_VERTEX] = pv
		arrs[Mesh.ARRAY_NORMAL] = pn
		arrs[Mesh.ARRAY_INDEX] = pi
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrs)
		im.generate_lods(25.0, 60.0, [])
		var lods: Array = []   # [error, indices, the area shown]
		for l in im.get_surface_lod_count(0):
			var li := im.get_surface_lod_indices(0, l)
			for i in li.size():
				li[i] = back[li[i]]
			lods.append([im.get_surface_lod_size(0, l), li, _shown(V, li)])
		var mine: Array = []
		var pick := ix
		for e: float in FAR_LOD_M:
			for lo: Array in lods:
				if float(lo[0]) <= e and (lo[1] as PackedInt32Array).size() < pick.size() and _kept(was, lo[2], e):
					pick = lo[1]
			var thin := _no_slivers(V, pick, e * 0.5)
			if thin.size() < pick.size() and _kept(was, _shown(V, thin), e):
				pick = thin
			if _kept(was, PackedFloat32Array([0, 0, 0, 0, 0, 0]), e):
				pick = PackedInt32Array()
			mine.append(pick)
		steps.append(mine)
	var out := {}
	var last := I.size()
	for q in FAR_LOD_M.size():
		var all := PackedInt32Array()
		for mine: Array in steps:
			all.append_array(mine[q])
		if all.size() >= 3 and all.size() <= int(last * 0.85):
			out[FAR_LOD_M[q]] = all
			last = all.size()
	return out


## the surfaces given (a design's), joined: null where none has arrays
static func _join(surfs: Array, mat: Material) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	for s_v: Variant in surfs:
		var s: Dictionary = s_v
		var a: Array = s.get("arrays", [])
		var base := V.size()
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		V.append_array(vs)
		N.append_array(a[Mesh.ARRAY_NORMAL])
		var kc := _far_colour(s["material"])
		var k: Color = kc[0]
		k.a = 1.0
		var cs := PackedColorArray()
		cs.resize(vs.size())
		cs.fill(k)
		if bool(kc[1]) and a[Mesh.ARRAY_COLOR] is PackedColorArray:
			var src: PackedColorArray = a[Mesh.ARRAY_COLOR]
			for i in vs.size():
				cs[i] = k * src[i]
		C.append_array(cs)
		if a[Mesh.ARRAY_INDEX] is PackedInt32Array and not (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			var ix: PackedInt32Array = (a[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
			for i in ix.size():
				ix[i] += base
			I.append_array(ix)
		else:
			I.append_array(PackedInt32Array(range(base, V.size())))
	if I.is_empty():
		return null
	var arrs := []
	arrs.resize(Mesh.ARRAY_MAX)
	arrs[Mesh.ARRAY_VERTEX] = V
	arrs[Mesh.ARRAY_NORMAL] = N
	arrs[Mesh.ARRAY_COLOR] = C
	arrs[Mesh.ARRAY_INDEX] = I
	var out := ArrayMesh.new()
	if OS.get_cmdline_user_args().has("--no-colour-lods"):
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrs, [], {}, mat)
		im.generate_lods(25.0, 60.0, [])
		out = im.get_mesh()
	else:
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs, [], _colour_lods(V, N, C, I))
		out.surface_set_material(0, mat)
	KratorCook.upload_throttle(KratorCook.mesh_bytes(arrs) * 2)
	return out


## what a pane's material draws, as a key: the packs carry copies of one glass
static func _pane_key(m: Material) -> String:
	var out := PackedStringArray([m.get_class()])
	for p: Dictionary in m.get_property_list():
		if (int(p["usage"]) & PROPERTY_USAGE_STORAGE) != 0 and not (str(p["name"]) in ["resource_name", "resource_path", "resource_scene_unique_id", "resource_local_to_scene", "script"]) \
				and not str(p["name"]).begins_with("metadata/"):
			out.append("%s=%s" % [p["name"], var_to_str(m.get(p["name"])) if not (m.get(p["name"]) is Object) else str(m.get(p["name"]))])
	return "|".join(out)


## a chunk's panes of one material, each house's laid where it stands, round the chunk's middle. items: [[arrays, Transform3D]]
static func _far_glass(items: Array, mid: Vector3, mat: Material) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	for it: Array in items:
		var a: Array = it[0]
		var xf: Transform3D = it[1]
		var base := V.size()
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		V.append_array(Transform3D(xf.basis, xf.origin - mid) * vs)
		var nb := xf.basis.inverse().transposed()
		for n: Vector3 in (a[Mesh.ARRAY_NORMAL] as PackedVector3Array):
			N.append((nb * n).normalized())
		if a[Mesh.ARRAY_COLOR] is PackedColorArray and (a[Mesh.ARRAY_COLOR] as PackedColorArray).size() == vs.size():
			C.append_array(a[Mesh.ARRAY_COLOR])
		else:
			var white := PackedColorArray()
			white.resize(vs.size())
			white.fill(Color.WHITE)
			C.append_array(white)
		if a[Mesh.ARRAY_INDEX] is PackedInt32Array and not (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			for i: int in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
				I.append(i + base)
		else:
			I.append_array(PackedInt32Array(range(base, V.size())))
	var arrs := []
	arrs.resize(Mesh.ARRAY_MAX)
	arrs[Mesh.ARRAY_VERTEX] = V
	arrs[Mesh.ARRAY_NORMAL] = N
	arrs[Mesh.ARRAY_COLOR] = C
	arrs[Mesh.ARRAY_INDEX] = I
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs)
	out.surface_set_material(0, mat)
	KratorCook.upload_throttle(KratorCook.mesh_bytes(arrs))
	return out


func _merge_far(inst_parent: Node) -> void:
	var t0 := Time.get_ticks_msec()
	var glass_on := not OS.get_cmdline_user_args().has("--no-far-glass")
	var panes := {}   # proto id -> [{arrays, material}]: its glass and lit panes drawn at any distance
	var pane_as := {}   # a pane's material -> the one drawn for all its like
	var pane_like := {}   # _pane_key -> that one
	var pane_mesh := {}   # their meshes -> true
	var mat := _far_material()
	var joined := {}   # a surface's mesh -> true: the far meshes stand for it
	var tris := 0
	for pid: String in roof_boxes:   # (every design the lots lay)
		var take: Array = []
		for s_v: Variant in ((city.protos[pid] as Dictionary)["surfaces"] as Array):
			var s: Dictionary = s_v
			if not _far_joins(s):
				continue
			for mk: String in ["_sm_", "_sm_in", "_sm_ex"]:
				var sm: ArrayMesh = s.get(mk, null)
				if sm == null:
					continue
				# (measured as es_town's pass measures it: a cut surface's two parts each by its own size)
				var sz := sm.get_aabb().get_longest_axis_size()
				if sz < FAR_SIZE_M:
					continue
				var part: Array = s.get("arrays", []) if mk == "_sm_" else ((s.get("indoor", {}) as Dictionary).get(mk.substr(4), []) as Array)
				if part.is_empty() or not (part[Mesh.ARRAY_NORMAL] is PackedVector3Array):
					continue   # (cannot be joined: it stays drawn)
				joined[sm] = true
				take.append({"arrays": part, "material": s["material"]})
		var jm := _join(take, mat)
		if jm != null:
			far_meshes[pid] = jm
			for s_v: Variant in ((city.protos[pid] as Dictionary)["surfaces"] as Array) if glass_on else []:
				var s: Dictionary = s_v
				var gm: ArrayMesh = s.get("_sm_", null)
				var ga: Variant = s.get("arrays", null)
				if gm == null or not (bool(s.get("glass", false)) or bool(s.get("emissive", false))) or not (s.get("material") is BaseMaterial3D) \
						or (s["material"] as BaseMaterial3D).albedo_texture != null or gm.get_aabb().get_longest_axis_size() < FAR_SIZE_M \
						or not (ga is Array) or (ga as Array).is_empty() or not ((ga as Array)[Mesh.ARRAY_NORMAL] is PackedVector3Array):
					continue
				pane_mesh[gm] = true
				if not pane_as.has(s["material"]):
					var pk := _pane_key(s["material"])
					if not pane_like.has(pk):
						pane_like[pk] = s["material"]
					pane_as[s["material"]] = pane_like[pk]
				if not panes.has(pid):
					panes[pid] = []
				(panes[pid] as Array).append(s)
			for t_v: Variant in take:
				var ta: Array = (t_v as Dictionary)["arrays"]
				tris += (ta[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 if ta[Mesh.ARRAY_INDEX] is PackedInt32Array else 0
	# the chunks: the nodes the far meshes stand for, and the far ones
	var by := {}   # cell -> {fine, lots: {pid: [Transform3D]}, sum, n}
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var pid := str(L.get("kit", default_kit)) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))
		if not far_meshes.has(pid):
			continue
		var xf := KratorMultikitCity._lot_transform(L)
		var ck := Vector2i(floori(xf.origin.x / CHUNK_M), floori(xf.origin.z / CHUNK_M))
		if not by.has(ck):
			by[ck] = {"fine": [], "small": [], "lots": {}, "sum": Vector3.ZERO, "n": 0}
		var B: Dictionary = by[ck]
		if not (B["lots"] as Dictionary).has(pid):
			B["lots"][pid] = []
		(B["lots"][pid] as Array).append(xf)
		B["sum"] = (B["sum"] as Vector3) + xf.origin
		B["n"] = int(B["n"]) + 1
	var n_fine := 0
	var n_panes := 0
	var n_small := 0
	for ch: Node in inst_parent.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or mmi.is_queued_for_deletion() or mmi.multimesh == null or mmi.multimesh.instance_count == 0:
			continue
		var small := glass_on and mmi.visibility_range_end > 0.0 and mmi.visibility_range_end + mmi.visibility_range_end_margin <= SMALL_END_M
		var pane := pane_mesh.has(mmi.multimesh.mesh)
		if not small and (mmi.material_override != null or not (pane or joined.has(mmi.multimesh.mesh))):
			continue
		# its chunk is in its name (build_plan's "_c<i>_<j>"): headless a MultiMesh gives no transforms back
		var nc := str(mmi.name).rsplit("_c", true, 1)
		var ij := nc[1].split("_") if nc.size() == 2 else PackedStringArray()
		if ij.size() != 2 or not ij[0].is_valid_int() or not ij[1].is_valid_int():
			continue
		var ck := Vector2i(ij[0].to_int(), ij[1].to_int())
		if not by.has(ck):
			continue
		(by[ck]["small" if small else "fine"] as Array).append(mmi)
		if small:
			n_small += 1
		elif pane:
			n_panes += 1
		else:
			n_fine += 1
	var n_far := 0
	var n_glass := 0
	for ck: Vector2i in by:
		var B: Dictionary = by[ck]
		var far: Array = []
		var mid := (B["sum"] as Vector3) / float(B["n"])
		var reach := 0.0   # the chunk's houses out from its middle
		var by_mat := {}   # a pane material -> [[arrays, Transform3D]]
		for pid: String in (B["lots"] as Dictionary):
			var xfs: Array = B["lots"][pid]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = far_meshes[pid]
			mm.instance_count = xfs.size()
			for i in xfs.size():
				mm.set_instance_transform(i, xfs[i])
				reach = maxf(reach, (xfs[i] as Transform3D).origin.distance_to(mid) + (far_meshes[pid] as ArrayMesh).get_aabb().size.length())
				for s: Dictionary in (panes.get(pid, []) as Array):
					var one: Material = pane_as[s["material"]]
					if not by_mat.has(one):
						by_mat[one] = []
					(by_mat[one] as Array).append([s["arrays"], xfs[i]])
			var fn := MultiMeshInstance3D.new()
			fn.name = ("Far_%s_c%d_%d" % [pid, ck.x, ck.y]).validate_node_name()
			fn.multimesh = mm
			fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # (the boxes cast: _fit_boxes)
			fn.lod_bias = 1.0 if OS.get_cmdline_user_args().has("--no-colour-lods") else FAR_LOD_BIAS
			fn.visible = false
			inst_parent.add_child(fn)
			far.append(fn)
			n_far += 1
		for gmat: Material in by_mat:
			var gn := MeshInstance3D.new()
			gn.name = "Far_glass%d_c%d_%d" % [n_glass, ck.x, ck.y]
			gn.mesh = _far_glass(by_mat[gmat], mid, gmat)
			gn.position = mid
			gn.layers = KratorMultikitCity.KitLighting.BOTH_LAYERS   # (as the panes: the rooms' lamps light them)
			gn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gn.visible = false
			inst_parent.add_child(gn)
			far.append(gn)
			n_glass += 1
		far_chunks.append({"c": mid, "near": true, "fine": B["fine"], "far": far, "small": B["small"], "small_m": SMALL_END_M + reach, "small_on": true})
	stats["far_batches"] = n_far
	stats["far_for"] = n_fine
	stats["far_glass"] = n_glass
	stats["far_glass_mats"] = [pane_like.size(), pane_as.size()]
	stats["far_glass_for"] = n_panes
	stats["far_small"] = n_small
	stats["far_tris"] = tris
	stats["ms_far_merge"] = Time.get_ticks_msec() - t0


## each chunk by its pieces near the eye and by its joined houses past FAR_M (xa_theodiga_mount.gd, four times a second).
## Returns the chunks now drawn joined
func update_far(cam_global: Vector3) -> int:
	var n := 0
	if city_root == null or not city_root.is_inside_tree():
		return n
	for F_v: Variant in far_chunks:
		var F: Dictionary = F_v
		var near := bool(F["near"])
		var d := (city_root.global_transform * (F["c"] as Vector3)).distance_to(cam_global)
		var want := d < FAR_M + (FAR_HYST_M if near else -FAR_HYST_M)
		if want != near:
			F["near"] = want
			for m: Node3D in (F["fine"] as Array):
				m.visible = want
			for m: Node3D in (F["far"] as Array):
				m.visible = not want
		var son := bool(F["small_on"])
		var swant := d < float(F["small_m"]) + (FAR_HYST_M if son else 0.0)
		if swant != son:
			F["small_on"] = swant
			for m: Node3D in (F["small"] as Array):
				m.visible = swant
		n += 0 if want else 1
	return n


## THE BOXES UNDER THE ROOFS: the kit city's stand-in is one box a building, 0.72 of its bounds' height, and a rooftop room or
## a porch puts that box through the main roof, which then lies in its own stand-in's shadow (the white blocks' roofs went
## blue-grey, 2026-12-24). Here each piece has the boxes of its own roofs: its top seen from above on BOX_GRID x BOX_GRID
## cells, each cell brought down to its lowest neighbour (so no box stands past a wall), BOX_UNDER below the roof, cells of
## one height joined into rectangles. All of a chunk's boxes are still one draw
const BOX_GRID := 16
const BOX_STEP := 0.5
const BOX_UNDER := 0.3
var roof_boxes := {}   # proto id -> [Transform3D of the unit box, in the piece's frame]


func _fit_boxes() -> void:
	var t0 := Time.get_ticks_msec()
	var per := {}
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var pid := str(L.get("kit", default_kit)) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))
		if not city.protos.has(pid):
			continue
		if not roof_boxes.has(pid):
			roof_boxes[pid] = _boxes_of(city.protos[pid])
		var nm := "ShadowStandIn_c%d_%d" % [floori(float(L.get("x", 0.0)) / CHUNK_M), floori(float(L.get("z", 0.0)) / CHUNK_M)]
		if not per.has(nm):
			per[nm] = []
		var lx := KratorMultikitCity._lot_transform(L)
		for b: Transform3D in roof_boxes[pid]:
			(per[nm] as Array).append(lx * b)
	var n := 0
	for rec_v: Variant in ((city_root.get_meta("shadow_chunks") as Dictionary)["chunks"] as Array):
		var px: MultiMeshInstance3D = (rec_v as Dictionary)["proxy"]
		var xfs: Array = per.get(str(px.name), [])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = px.multimesh.mesh
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		px.multimesh = mm
		n += xfs.size()
	stats["shadow_boxes"] = n
	stats["ms_shadow_boxes"] = Time.get_ticks_msec() - t0


## a piece's top seen from above: {x0, z0, y0, cx, cz, h: the highest up-facing surface over each cell's middle (-INF: none)}
static func roof_grid(P: Dictionary) -> Dictionary:
	var sets: Array = []   # [vertices, indices] a structural surface
	var bb := AABB()
	for s_v: Variant in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		if bool(s.get("non_structural", false)) or bool(s.get("glass", false)):
			continue
		var arrs: Array = [s.get("arrays", [])]
		if (arrs[0] as Array).is_empty() and s.has("indoor"):
			arrs = [(s["indoor"] as Dictionary).get("in", []), (s["indoor"] as Dictionary).get("ex", [])]
		for a_v: Variant in arrs:
			var a: Array = a_v
			if a.is_empty() or (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
				continue
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array(range(vs.size()))
			for v: Vector3 in vs:
				bb = AABB(v, Vector3.ZERO) if sets.is_empty() and bb == AABB() else bb.expand(v)
			sets.append([vs, ix])
	var h := PackedFloat32Array()
	h.resize(BOX_GRID * BOX_GRID)
	h.fill(-INF)
	var G := {"x0": bb.position.x, "z0": bb.position.z, "y0": bb.position.y, "cx": bb.size.x / BOX_GRID, "cz": bb.size.z / BOX_GRID, "h": h}
	if bb.size.x < 0.5 or bb.size.y < 0.5 or bb.size.z < 0.5:
		return G
	var cx: float = G["cx"]
	var cz: float = G["cz"]
	for st: Array in sets:
		var vs: PackedVector3Array = st[0]
		var ix: PackedInt32Array = st[1]
		for t in range(0, ix.size() - 2, 3):
			var a := vs[ix[t]]
			var b := vs[ix[t + 1]]
			var c := vs[ix[t + 2]]
			var ax := (a.x - bb.position.x) / cx - 0.5   # in cells, a cell's middle at a whole number
			var az := (a.z - bb.position.z) / cz - 0.5
			var bx := (b.x - bb.position.x) / cx - 0.5
			var bz := (b.z - bb.position.z) / cz - 0.5
			var ex := (c.x - bb.position.x) / cx - 0.5
			var ez := (c.z - bb.position.z) / cz - 0.5
			var i0 := ceili(minf(ax, minf(bx, ex)))
			var i1 := floori(maxf(ax, maxf(bx, ex)))
			var j0 := ceili(minf(az, minf(bz, ez)))
			var j1 := floori(maxf(az, maxf(bz, ez)))
			if i1 < i0 or j1 < j0:
				continue
			var den := (bz - ez) * (ax - ex) + (ex - bx) * (az - ez)
			if absf(den) < 1e-6:
				continue   # on edge: a wall
			for j in range(maxi(j0, 0), mini(j1, BOX_GRID - 1) + 1):
				for i in range(maxi(i0, 0), mini(i1, BOX_GRID - 1) + 1):
					var u := ((bz - ez) * (i - ex) + (ex - bx) * (j - ez)) / den
					var v := ((ez - az) * (i - ex) + (ax - ex) * (j - ez)) / den
					if u >= -1e-4 and v >= -1e-4 and u + v <= 1.0001:
						var k := j * BOX_GRID + i
						h[k] = maxf(h[k], u * a.y + v * b.y + (1.0 - u - v) * c.y)
	G["h"] = h
	return G


static func _boxes_of(P: Dictionary) -> Array:
	var G := roof_grid(P)
	var h: PackedFloat32Array = G["h"]
	var y0: float = G["y0"]
	var lv := PackedInt32Array()   # each cell's box height in BOX_STEPs, 0: none
	lv.resize(h.size())
	for j in range(1, BOX_GRID - 1):
		for i in range(1, BOX_GRID - 1):
			var k := j * BOX_GRID + i
			var lo := minf(h[k], minf(minf(h[k - 1], h[k + 1]), minf(h[k - BOX_GRID], h[k + BOX_GRID])))
			if lo > -INF:
				lv[k] = maxi(0, floori((lo - BOX_UNDER - y0) / BOX_STEP))
	var out: Array = []
	for j in range(1, BOX_GRID - 1):
		for i in range(1, BOX_GRID - 1):
			var l := lv[j * BOX_GRID + i]
			if l < 2:   # (under 1 m: paving, steps)
				continue
			var i1 := i
			while lv[j * BOX_GRID + i1 + 1] == l:
				i1 += 1
			var j1 := j
			var whole := true
			while whole:
				for q in range(i, i1 + 1):
					if lv[(j1 + 1) * BOX_GRID + q] != l:
						whole = false
						break
				if whole:
					j1 += 1
			for r in range(j, j1 + 1):
				for q in range(i, i1 + 1):
					lv[r * BOX_GRID + q] = 0
			var sz := Vector3((i1 - i + 1) * float(G["cx"]), l * BOX_STEP, (j1 - j + 1) * float(G["cz"]))
			out.append(Transform3D(Basis.from_scale(sz), Vector3(float(G["x0"]) + i * float(G["cx"]) + sz.x * 0.5, y0 + sz.y * 0.5, float(G["z0"]) + j * float(G["cz"]) + sz.z * 0.5)))
	return out


func build_colliders(parent: Node3D) -> void:
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "TownCollision"
	parent.add_child(body)
	var n := 0
	var hollow_n := 0
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		if XaShore.is_quay(L):
			n += XaShore.add_quay_colliders(L, body)
			continue
		var nr := XaRooms.add_colliders(L, body)
		if nr > 0:
			n += nr
			hollow_n += 1
			continue
		var w := maxf(1.2, float(L.get("w", 8.0)) * 0.9)
		var d := maxf(1.2, float(L.get("d", 8.0)) * 0.9)
		var h := maxf(1.5, float(L.get("h", 6.0)))
		var bs := BoxShape3D.new()
		bs.size = Vector3(w, h, d)
		body.call("queue_shape", bs, Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"]))))
		n += 1
	stats["colliders"] = n
	stats["hollow_lots"] = hollow_n
	stats["quay_landings"] = XaShore.build_landings(parent, _plan_lots(), Callable(ground, "height_at"))


func build_furniture(parent: Node3D) -> void:
	var recs: Array = []
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		recs.append_array(XaFurnish.plan_lot(L)["records"])
	if recs.is_empty():
		return
	var fz := XaFurnish.new()
	fz.draw(parent, recs, "TownFurniture", false, 58.0)
	stats["furniture_pieces"] = int(fz.stats.get("pieces", 0))


## the hill town's plinths (settlements/theodiga/PLAN-PROVINCE.md 2d): the lake towns' builder (xsphere/xs_lake_plinths.gd, xs02's,
## by preload) under every lot on the slope, given its footprint box (hill_town.js `box`: a modular house's origin is its lot's
## centre, not its walls'). A slope house (`base`: its undercroft's floor) takes a flush stone skirt below its back wall; a fixed
## building (`podium`) a battered terrace with its coping and a stair. Lots of the bench town (no box) are left as they were
func build_plinths(parent: Node3D) -> void:
	var recs: Array = []
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var b: Variant = L.get("box", null)
		if not (b is Dictionary):
			continue
		var B: Dictionary = b
		var r := {"id": L.get("id", ""), "key": L.get("key", ""), "kind": L.get("kind", "house"), "x": float(B["x"]), "z": float(B["z"]),
			"w": float(B["w"]), "d": float(B["d"]), "ry": float(B["ry"]), "y": float(L["y"])}
		if L.has("base") and str(L.get("form", "flat")) != "flat":
			r["base"] = float(L["base"])
			r["form"] = L.get("form", "flat")
		recs.append(r)
	if recs.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var h := Callable(ground, "height_at")
	var pl: Dictionary = XsLakePlinths.build(recs, h, pal["terrace_stone"] as Material, pal["flagstone"] as Material, laid.get("ways", []) as Array)
	if pl["mesh"] != null:
		parent.add_child(pl["mesh"] as Node)
		parent.add_child(pl["body"] as Node)
	stats["plinths"] = int(pl["n"])
	stats["plinth_stairs"] = int(pl.get("stairs", 0))
	stats["plinth_max_drop"] = snappedf(float(pl["max_drop"]), 0.1)


## the terrace streets' retaining walls (hill_town.js `benches`, PLAN-PROVINCE.md 2c: "a battered retaining wall a row, stairs
## between bays"): up each bench's uphill cut a dry-laid wall in the town's terrace stone, its face battered back (WALL_BATTER run a
## rise) from its foot (the point's verge past the street, pts [6]) to its coping WALL_T wide, its foot 0.3 m under its base. A wall
## over hill_town.js STEP_MIN is two courses (the owner, 2026-12-20, "break up the walls"): the lower to the ledge's level (pts [7]),
## a level ledge behind its coping (the open world's ground, grassed; a narrow SETBACK paved here as a shelf) and the upper course
## from its foot (pts [8]) to the ground. Limewashed counterforts stand against every course's face every BUTTRESS_EVERY m, the
## copings and shelves are flagstone. Where a stair lane crosses the street a flight runs along each course's face (rise 0.18, tread
## 0.28, 1.3 m wide), the upper one turning back over the ledge, so the lane goes on up the slope from the wall's top. One mesh a
## material, one body: a convex hull a wall segment, a counterfort, a ramp a flight
const FLIGHT_W := 1.3
const FLIGHT_RISE := 0.18
const FLIGHT_TREAD := 0.28
const BUTTRESS_EVERY := 9.0     # metres of wall between counterforts
const BUTTRESS_W := 1.1          # along the wall
const BUTTRESS_OUT := 0.8        # out from the face at its foot (a house's back stands BACK_GAP 1.6 m from it)
const SHELF_W := 3.5             # a ledge narrower than this is paved (the region's 4 m cells cannot draw it as ground)
const FLIGHT_LAND := 1.8         # a landing's length along the wall at each flight's head
const RAMP_PIECE := 4           # steps a piece of a flight's ramp body (it follows the bench's curve piece by piece)
const TOP_WALK := 1.8           # the walk behind a flight window's top coping (lay_town.js TOP_WALK cuts the ground level there)
const LAND_PROUD := 0.1         # a landing's slab over its flight's top step (the flight's ramp runs on to meet it flush)
const FLIGHT_IN := 0.6           # the lower flight's foot this far back into the lane, so the lane walks straight onto it


## where each stair lane crosses a bench, and how its flights run (the owner, 2026-12-21: "the streets and staircases that go
## between terrace levels ... are unwalkable"): the lower flight's foot is in the lane at the wall's foot, not half a flight
## away behind a house; it climbs along the face in one direction (dir: +1 along the bench's points, -1 back, whichever the
## bench has room for), a landing at its head reaching back over the coping onto the ledge, and the upper course's flight runs
## on from the landing the same way, a landing at its head too. [{i: the bench point, s: its arc length, dir, lo, hi: the arc
## span the flights and landings take, way}] for bench B; ways: the town's ways
static func flight_plan(B: Dictionary, ways: Array) -> Array:
	var P: Array = B["pts"]
	var hw0 := float(B["w"]) * 0.5
	var ap0 := float(B.get("apron", 0.0))
	var S: Array = [0.0]
	for i in range(1, P.size()):
		S.append(float(S[i - 1]) + Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1])).distance_to(Vector2(float((P[i - 1] as Array)[0]), float((P[i - 1] as Array)[1]))))
	var total := float(S[S.size() - 1])
	var out: Array = []
	for w_v: Variant in ways:
		if str((w_v as Dictionary).get("cls", "")) != "stair":
			continue
		var best := -1
		var bd := 3.0
		for i in range(P.size()):
			var qq := Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1]))
			for s_v: Variant in ((w_v as Dictionary)["pts"] as Array):
				var d := qq.distance_to(Vector2(float((s_v as Array)[0]), float((s_v as Array)[1])))
				if d < bd:
					bd = d
					best = i
		# the bake's crossing for this lane (hill_town.js `flights`: the point whose wall foot is in the lane) over the nearest
		var baked := {}
		for f_v: Variant in (B.get("flights", []) as Array):
			if str((f_v as Dictionary).get("way", "")) == str((w_v as Dictionary).get("name", "")):
				baked = f_v
		if not baked.is_empty():
			best = int(baked.get("i", best))
		if best <= 0 or best >= P.size() - 1:
			continue
		var CQ := _courses(P[best], hw0, ap0)
		var run := 0.0
		for K_v: Variant in CQ:
			var rise := float((K_v as Array)[2]) - float((K_v as Array)[1])
			if rise >= 0.6:
				run += ceilf(rise / FLIGHT_RISE) * FLIGHT_TREAD + FLIGHT_LAND
		var s0 := float(S[best])
		var dir := 1.0 if s0 + run + 3.0 < total else -1.0
		# the bake's own (hill_town.js `flights`: it held the wall straight behind the houses over this run in this direction)
		if not baked.is_empty():
			dir = float(baked.get("dir", dir))
		var a := s0 - FLIGHT_IN * dir
		var b := s0 + run * dir
		out.append({"i": best, "s": s0, "dir": dir, "lo": minf(a, b), "hi": maxf(a, b), "way": str((w_v as Dictionary).get("name", ""))})
	return out


## the walk along a top, paved (lay_town.js TOP_WALK): over the flights' window (the points held to the crossing's top) from the
## coping back WALK_PAVE m, on the town's 1 m ground a walker stands on. The open world draws its ground on coarser cells, which
## slope from a wall's foot to its top and lie under the walk there: unpaved, a ditch ran between the coping and the next
## street with the walker in the air over it (the owner's shots, 2026-12-23). Returns the quads laid
const WALK_PAVE := 4.2
const WALK_LIFT := 0.06

static func _top_walk(st: SurfaceTool, P: Array, SA: Array, i0: int, hw0: float, ap0: float, bat: float, wt: float, G: RefCounted) -> int:
	var top := float((P[i0] as Array)[5])
	var span := _top_span(P, i0)
	var lo := span.x
	var hi := span.y
	var L := float(SA[hi]) - float(SA[lo])
	var ns := maxi(1, ceili(L))
	var nd := ceili(WALK_PAVE)
	var prev: Array = []
	var n := 0
	for i in range(ns + 1):
		var s := float(SA[lo]) + L * i / ns
		var F := _bench_at(P, SA, s, 1.0)
		var cop := _cop_at(P, SA, s, hw0, ap0, bat, wt) - 0.1
		var row: Array = []
		for j in range(nd + 1):
			var v: Vector2 = (F[0] as Vector2) - (F[1] as Vector2) * (cop + WALK_PAVE * j / nd)
			var y := float(G.call("col_body_at", v.x, v.y))
			row.append(Vector3(v.x, (top if is_nan(y) else maxf(y, top)) + WALK_LIFT, v.y))
		if not prev.is_empty():
			for j in range(nd):
				for t: Array in [[prev[j], row[j], row[j + 1]], [prev[j], row[j + 1], prev[j + 1]]]:
					var c: Vector3 = ((t[1] as Vector3) - (t[0] as Vector3)).cross((t[2] as Vector3) - (t[0] as Vector3))
					if c.y > 0.0:   # (front faces wind clockwise)
						t = [t[0], t[2], t[1]]
						c = -c
					for v3: Vector3 in t:
						st.set_normal(-c.normalized())
						st.set_uv(Vector2(v3.x, v3.z))
						st.add_vertex(v3)
				n += 1
		prev = row
	return n


## THE GROUND AS THE OPEN WORLD DRAWS IT AT THE WALLS (krator/kground_fine.gd, set by xa_theodiga_mount.gd): the cut grid, NAN where
## the town's body does not stand (there the region's ground is not surely the town's), and
##   - no node within FACE_R of a course's foot over that foot: the grid's step from foot to top then falls inside the wall, not
##     out through its face, whichever way the region's vertices fall on it (they are turned to the dam's frame);
##   - sunk WALK_SINK under the paved walks along the tops (_top_walk), so no grass comes up between the flags
const FACE_R := 1.3
const WALK_SINK := 0.3

static func draw_ground(G: TownGround, L: Dictionary) -> PackedFloat32Array:
	var A := G.cut.duplicate()
	var n := G.cn
	for k in range(A.size()):
		if G.col_body[k] < G.cut[k] - 1.0:   # (sunk: not the town's)
			A[k] = NAN
	for b_v: Variant in (L.get("benches", []) as Array):
		var B: Dictionary = b_v
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var wt := float(B["wall_t"])
		var bat := float(B["batter"])
		var SA: Array = [0.0]
		for i in range(1, P.size()):
			var a := Vector2(float(P[i - 1][0]), float(P[i - 1][1]))
			var c := Vector2(float(P[i][0]), float(P[i][1]))
			SA.append(float(SA[i - 1]) + a.distance_to(c))
			var na := Vector2(float(P[i - 1][3]), float(P[i - 1][4]))
			var nc := Vector2(float(P[i][3]), float(P[i][4]))
			var CA := _courses(P[i - 1], hw0, ap0)
			var CC := _courses(P[i], hw0, ap0)
			var m := maxi(1, ceili(a.distance_to(c) / 0.5))
			for k in range(mini(CA.size(), CC.size())):
				for t in range(m + 1):
					var u := float(t) / m
					var foot := lerpf(float(CA[k][1]), float(CC[k][1]), u)
					if lerpf(float(CA[k][2]), float(CC[k][2]), u) - foot < 0.35:
						continue
					var p := a.lerp(c, u) - na.lerp(nc, u) * lerpf(float(CA[k][0]), float(CC[k][0]), u) - Vector2(G.cx0, G.cz0)
					for j in range(maxi(0, ceili((p.y - FACE_R) / G.ccell)), mini(n - 1, floori((p.y + FACE_R) / G.ccell)) + 1):
						for ii in range(maxi(0, ceili((p.x - FACE_R) / G.ccell)), mini(n - 1, floori((p.x + FACE_R) / G.ccell)) + 1):
							if A[j * n + ii] > foot and Vector2(ii, j).distance_to(p / G.ccell) * G.ccell <= FACE_R:
								A[j * n + ii] = foot
		for f_v: Variant in flight_plan(B, L.get("ways", []) as Array):
			var win := _top_span(P, int((f_v as Dictionary)["i"]))
			var s := float(SA[win.x]) + 1.0
			while s < float(SA[win.y]) - 1.0:
				var Fr := _bench_at(P, SA, s, 1.0)
				var cop := _cop_at(P, SA, s, hw0, ap0, bat, wt)
				var d := 0.0
				while d <= WALK_PAVE - 1.0:
					var q := ((Fr[0] as Vector2) - (Fr[1] as Vector2) * (cop + d) - Vector2(G.cx0, G.cz0)) / G.ccell
					var k := roundi(q.y) * n + roundi(q.x)
					if q.x > 0.0 and q.y > 0.0 and q.x < n - 1 and q.y < n - 1:
						A[k] = minf(A[k], G.cut[k] - WALK_SINK) if not is_nan(A[k]) else NAN
					d += 0.5
				s += 0.5
	return A


## the paved walks along the tops as ways ({w, pts [[x, z]]}, the town's frame): what xa_theodiga_mount.gd paving keeps the
## open world's grass and plants off
static func top_walk_ways(L: Dictionary) -> Array:
	var out: Array = []
	for b_v: Variant in (L.get("benches", []) as Array):
		var B: Dictionary = b_v
		var P: Array = B["pts"]
		var SA: Array = [0.0]
		for i in range(1, P.size()):
			SA.append(float(SA[i - 1]) + Vector2(float(P[i][0]), float(P[i][1])).distance_to(Vector2(float(P[i - 1][0]), float(P[i - 1][1]))))
		var seen := {}
		for f_v: Variant in flight_plan(B, L.get("ways", []) as Array):
			var span := _top_span(P, int((f_v as Dictionary)["i"]))
			if seen.has(span):
				continue
			seen[span] = true
			var pts: Array = []
			var s := float(SA[span.x])
			while s <= float(SA[span.y]):
				var F := _bench_at(P, SA, s, 1.0)
				var cop := _cop_at(P, SA, s, float(B["w"]) * 0.5, float(B.get("apron", 0.0)), float(B["batter"]), float(B["wall_t"]))
				var v: Vector2 = (F[0] as Vector2) - (F[1] as Vector2) * (cop + WALK_PAVE * 0.5)
				pts.append([v.x, v.y])
				s += 2.0
			out.append({"w": WALK_PAVE, "pts": pts})
	return out


## the points about i0 held to its top (lay_town.js: a flight's window), first and last
static func _top_span(P: Array, i0: int) -> Vector2i:
	var top := float((P[i0] as Array)[5])
	var lo := i0
	var hi := i0
	while lo > 0 and absf(float((P[lo - 1] as Array)[5]) - top) < 1e-6:
		lo -= 1
	while hi < P.size() - 1 and absf(float((P[hi + 1] as Array)[5]) - top) < 1e-6:
		hi += 1
	return Vector2i(lo, hi)


## a point's courses: [foot (m from the street's line), base, top] for each, lower first (one where the wall is not stepped)
## the top coping's back from the bench's line s m along it (lerped between its points)
static func _cop_at(P: Array, SA: Array, s: float, hw0: float, ap0: float, bat: float, wt: float) -> float:
	var cop := func(q: Array) -> float:
		var K: Array = _courses(q, hw0, ap0).back()
		return float(K[0]) + (float(K[2]) - float(K[1])) * bat + wt
	var i := 1
	while i < SA.size() - 1 and float(SA[i]) < s:
		i += 1
	var u := clampf((s - float(SA[i - 1])) / maxf(0.001, float(SA[i]) - float(SA[i - 1])), 0.0, 1.0)
	return lerpf(float(cop.call(P[i - 1])), float(cop.call(P[i])), u)


static func _courses(q: Array, hw0: float, ap0: float) -> Array:
	var deck := float(q[2])
	var top := float(q[5])
	var f1 := hw0 + (float(q[6]) if q.size() > 6 else ap0)
	var y1 := float(q[7]) if q.size() > 7 else top
	var out := [[f1, deck, y1]]
	if q.size() > 8 and float(q[8]) > 0.0:
		out.append([float(q[8]), y1, top])
	return out


func build_walls(parent: Node3D) -> void:
	var benches: Array = laid.get("benches", [])
	if benches.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_cap := SurfaceTool.new()
	st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_pier := SurfaceTool.new()
	st_pier.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_walk := SurfaceTool.new()
	st_walk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var walk_quads := 0
	var walked := {}   # the current bench's spans already paved
	var body := StaticBody3D.new()
	body.name = "BenchWallsBody"
	var n_seg := 0
	var wall_m := 0.0
	var tallest := 0.0
	var course_max := 0.0
	var stepped := 0
	var piers := 0
	var shelves := 0
	var flights := 0
	var ramp_pieces := 0
	var landings := 0
	flight_routes.clear()
	var lane_pts := {}
	for w_v: Variant in (laid.get("ways", []) as Array):
		if str((w_v as Dictionary).get("cls", "")) == "stair":
			lane_pts[str((w_v as Dictionary).get("name", ""))] = (w_v as Dictionary)["pts"]
	for b_v: Variant in benches:
		var B: Dictionary = b_v
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var wt := float(B["wall_t"])
		var bat := float(B["batter"])
		# the flights' crossings first: no counterfort on a flight's or a landing's span
		var plan := flight_plan(B, laid.get("ways", []) as Array)
		walked.clear()
		var arc := 0.0
		var next_pier := BUTTRESS_EVERY * 0.5
		for i in range(1, P.size()):
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			var a := Vector2(float(qa[0]), float(qa[1]))
			var c := Vector2(float(qb[0]), float(qb[1]))
			var na := Vector2(float(qa[3]), float(qa[4]))
			var nc := Vector2(float(qb[3]), float(qb[4]))
			var CA := _courses(qa, hw0, ap0)
			var CC := _courses(qb, hw0, ap0)
			if CA.size() > 1 or CC.size() > 1:
				stepped += 1
			# a point with one course meets a stepped one: its upper course is nil (its foot at its coping's back, base and top its top)
			for C_v: Variant in [CA, CC]:
				var C: Array = C_v
				if C.size() == 1:
					var c0: Array = C[0]
					C.append([float(c0[0]) + (float(c0[2]) - float(c0[1])) * bat + wt, float(c0[2]), float(c0[2])])
			var ncourse := 2 if (_courses(qa, hw0, ap0).size() > 1 or _courses(qb, hw0, ap0).size() > 1) else 1
			var seg_len := a.distance_to(c)
			var out := Vector3((na.x + nc.x) * 0.5, 0.0, (na.y + nc.y) * 0.5)
			for k in range(ncourse):
				var ka_: Array = CA[k]
				var kc_: Array = CC[k]
				var hwa := float(ka_[0])
				var hwc := float(kc_[0])
				var da := float(ka_[1])
				var dc := float(kc_[1])
				var ta := float(ka_[2])
				var tc := float(kc_[2])
				if ta - da < 0.35 and tc - dc < 0.35:
					continue
				if k == 0:
					ta = maxf(ta, da + 0.35)
					tc = maxf(tc, dc + 0.35)
				# the face's foot, its top battered back, the coping WALL_T behind
				var fa := a - na * hwa
				var fc := c - nc * hwc
				var ua := a - na * (hwa + (ta - da) * bat)
				var uc := c - nc * (hwc + (tc - dc) * bat)
				var kka := ua - na * wt
				var kkc := uc - nc * wt
				var ga := fa - na * (wt + (ta - da) * bat)
				var gc := fc - nc * (wt + (tc - dc) * bat)
				var A_f := Vector3(fa.x, da - 0.3, fa.y)
				var C_f := Vector3(fc.x, dc - 0.3, fc.y)
				var A_u := Vector3(ua.x, ta, ua.y)
				var C_u := Vector3(uc.x, tc, uc.y)
				var A_k := Vector3(kka.x, ta, kka.y)
				var C_k := Vector3(kkc.x, tc, kkc.y)
				var A_g := Vector3(ga.x, da - 0.3, ga.y)
				var C_g := Vector3(gc.x, dc - 0.3, gc.y)
				XsLakePlinths._quad(st, A_f, C_f, C_u, A_u, out + Vector3(0.0, bat, 0.0))
				# the coping: flagstone, a hand's breadth proud of the face
				var lip_a := Vector3(ua.x + na.x * 0.12, ta + 0.12, ua.y + na.y * 0.12)
				var lip_c := Vector3(uc.x + nc.x * 0.12, tc + 0.12, uc.y + nc.y * 0.12)
				var bk_a := Vector3(kka.x, ta + 0.12, kka.y)
				var bk_c := Vector3(kkc.x, tc + 0.12, kkc.y)
				XsLakePlinths._quad(st_cap, lip_a, lip_c, bk_c, bk_a, Vector3.UP)
				XsLakePlinths._quad(st_cap, Vector3(lip_a.x, ta - 0.1, lip_a.z), Vector3(lip_c.x, tc - 0.1, lip_c.z), lip_c, lip_a, out)
				XsLakePlinths._quad(st, A_k, C_k, C_g, A_g, -out)
				# the ends: a run's first and last segment closed
				if i == 1:
					XsLakePlinths._quad(st, A_f, A_u, A_k, A_g, Vector3(a.x - c.x, 0.0, a.y - c.y))
				if i == P.size() - 1:
					XsLakePlinths._quad(st, C_f, C_g, C_k, C_u, Vector3(c.x - a.x, 0.0, c.y - a.y))
				# its body's top follows the wall's from end to end (one level top at the ends' mean stood over a landing's slab where
				# the wall rises along the bench: a lip at the coping a walker could not pass)
				var wsh := ConvexPolygonShape3D.new()
				var wb := minf(da, dc) - 0.3
				wsh.points = PackedVector3Array([Vector3(kka.x, ta, kka.y), Vector3(ua.x, ta, ua.y), Vector3(kkc.x, tc, kkc.y), Vector3(uc.x, tc, uc.y),
					Vector3(ga.x, wb, ga.y), Vector3(fa.x, wb, fa.y), Vector3(gc.x, wb, gc.y), Vector3(fc.x, wb, fc.y)])
				var wcs := CollisionShape3D.new()
				wcs.shape = wsh
				body.add_child(wcs)
				n_seg += 1
				tallest = maxf(tallest, maxf(ta - da, tc - dc))
				course_max = maxf(course_max, maxf(ta - da, tc - dc))
				# a narrow ledge (a SETBACK) paved as a shelf from this course's coping back to the next one's foot
				if k == 0 and ncourse == 2:
					var la := float((CA[1] as Array)[0]) - (hwa + (ta - da) * bat + wt)
					var lc := float((CC[1] as Array)[0]) - (hwc + (tc - dc) * bat + wt)
					if la > 0.05 and lc > 0.05 and minf(la, lc) < SHELF_W:
						var s0 := kka
						var s1 := kkc
						var s2 := a - na * float((CA[1] as Array)[0])
						var s3 := c - nc * float((CC[1] as Array)[0])
						XsLakePlinths._quad(st_cap, Vector3(s0.x, ta + 0.08, s0.y), Vector3(s1.x, tc + 0.08, s1.y), Vector3(s3.x, tc + 0.08, s3.y), Vector3(s2.x, ta + 0.08, s2.y), Vector3.UP)
						# its body: the open world's 4 m cells cannot hold a ledge this narrow, so a walker stands on the shelf
						var shs := ConvexPolygonShape3D.new()
						shs.points = PackedVector3Array([Vector3(s0.x, ta + 0.08, s0.y), Vector3(s1.x, tc + 0.08, s1.y), Vector3(s3.x, tc + 0.08, s3.y), Vector3(s2.x, ta + 0.08, s2.y),
							Vector3(s0.x, ta - 0.4, s0.y), Vector3(s1.x, tc - 0.4, s1.y), Vector3(s3.x, tc - 0.4, s3.y), Vector3(s2.x, ta - 0.4, s2.y)])
						var shc := CollisionShape3D.new()
						shc.shape = shs
						body.add_child(shc)
						shelves += 1
			# the counterforts: one every BUTTRESS_EVERY m along the bench, on each course's face, none on a flight's run
			while next_pier <= arc + seg_len:
				var u := (next_pier - arc) / maxf(seg_len, 0.01)
				var on_flight := false
				for fp_v: Variant in plan:
					if next_pier > float((fp_v as Dictionary)["lo"]) - 2.5 and next_pier < float((fp_v as Dictionary)["hi"]) + 2.5:
						on_flight = true
				next_pier += BUTTRESS_EVERY
				if on_flight:
					continue
				var p := a.lerp(c, u)
				var nd := na.lerp(nc, u).normalized()
				var tg := (c - a).normalized()
				for k in range(ncourse):
					var foot := lerpf(float((CA[k] as Array)[0]), float((CC[k] as Array)[0]), u)
					var base := lerpf(float((CA[k] as Array)[1]), float((CC[k] as Array)[1]), u)
					var top := lerpf(float((CA[k] as Array)[2]), float((CC[k] as Array)[2]), u) - 0.5
					if top - base < 2.5:
						continue
					piers += _pier(st_pier, body, p, nd, tg, foot, base, top, bat)
			arc += seg_len
			wall_m += seg_len
		# the flights (flight_plan): from the lane at the wall's foot along each course's face in one direction, a landing at each
		# head reaching back over the coping (onto the ledge, or past the top onto the ground), the next flight on from the landing
		# the bench's line by arc length (the wall is drawn along it, its points' normals lerped): the flights follow it, so where
		# the bench curves the face never stands in a flight's way
		var SA: Array = [0.0]
		for ii in range(1, P.size()):
			SA.append(float(SA[ii - 1]) + Vector2(float((P[ii] as Array)[0]), float((P[ii] as Array)[1])).distance_to(Vector2(float((P[ii - 1] as Array)[0]), float((P[ii - 1] as Array)[1]))))
		for fp_v: Variant in plan:
			var fp: Dictionary = fp_v
			var best := int(fp["i"])
			var q: Array = P[best]
			var p := Vector2(float(q[0]), float(q[1]))
			var nd := Vector2(float(q[3]), float(q[4]))
			var dirf := float(fp["dir"])
			var s0 := float(SA[best])
			# fr(u): [the bench's point, its downhill normal, the way the flights climb] u m along the bench from the crossing
			var fr := func(u: float) -> Array: return _bench_at(P, SA, s0 + u * dirf, dirf)
			var at := func(u: float, d: float, y: float) -> Vector3:
				var F: Array = fr.call(u)
				var v: Vector2 = (F[0] as Vector2) - (F[1] as Vector2) * d
				return Vector3(v.x, y, v.y)
			var tg: Vector2 = (fr.call(0.0) as Array)[2]
			var CQ := _courses(q, hw0, ap0)
			var start := -FLIGHT_IN
			# the walk a body takes up it (tests/xa_theodiga_town_test.gd walks it): from the street in the lane, down the lane
			# between the houses to the wall's foot, then each flight's foot and head and its landing
			var route: Array = []
			var lane: Array = lane_pts.get(str(fp["way"]), [])
			var lane_on: Array = []
			var f0 := float((CQ[0] as Array)[0])
			for l_v: Variant in lane:
				var lp := Vector2(float((l_v as Array)[0]), float((l_v as Array)[1]))
				var t := (lp - p).dot(-nd)
				if t > -1.0 and t < f0 - 1.5 and absf((lp - p).dot(tg)) < f0 + 4.0:
					lane_on.append(Vector3(lp.x, t, lp.y))
			lane_on.sort_custom(func(u: Vector3, v: Vector3) -> bool: return u.y < v.y)
			for l_v: Variant in lane_on:
				route.append(Vector3((l_v as Vector3).x, float(q[2]), (l_v as Vector3).z))
			if route.is_empty():
				route.append(Vector3(p.x, float(q[2]), p.y))
			var foot_i := -1
			var top_cop := NAN
			var top_y := 0.0
			for k in range(CQ.size()):
				var K: Array = CQ[k]
				var rise := float(K[2]) - float(K[1])
				if rise < 0.6:
					continue
				var run := ceilf(rise / FLIGHT_RISE) * FLIGHT_TREAD
				var foot := float(K[0])
				top_cop = foot + rise * bat + wt
				top_y = float(K[2])
				ramp_pieces += _flight(st, body, fr, foot, float(K[1]), rise, bat, start)
				flights += 1
				var dm := foot - FLIGHT_W * 0.5
				if k == 0:   # onto the lower flight from the lane, along the wall (not over its side)
					foot_i = route.size()
					route.append(at.call(start - 1.2, dm, float(K[1])))
				route.append(at.call(start + 0.3, dm, float(K[1])))
				route.append(at.call(start + run - 0.3, dm, float(K[2])))
				# straight on off the flight's head onto the landing before turning in over the coping (turned at the head, a body
				# still a step under the top walks into the wall's face)
				route.append(at.call(start + run + 0.6, dm, float(K[2])))
				# the landing: from the flight's outer edge back over the coping, onto the ledge to the next course's foot (or 1.5 m
				# onto the ground past the top), FLIGHT_LAND along the wall from the flight's head
				var back := foot + rise * bat + wt + (maxf(0.3, float((CQ[k + 1] as Array)[0]) - (foot + rise * bat + wt)) if k + 1 < CQ.size() else 1.5)
				var l0 := start + run - 0.2
				var l1 := start + run + FLIGHT_LAND
				_landing(st_cap, body, fr, foot - FLIGHT_W, back, l0, l1, float(K[2]), start + run + _head_run(rise))
				landings += 1
				route.append(at.call(l1 - 0.6, (foot + back) * 0.5 if k + 1 < CQ.size() else back - 0.6, float(K[2])))
				start = l1
			# off the top landing back along the walk behind the top coping (lay_town.js TOP_WALK: the ground cut level there over
			# the flights' window) to the crossing, where the stair lane goes on up the hill
			# (waypoints every 3 m along the bench: one straight leg back cut the curve's chord over the coping onto the ledge)
			if not is_nan(top_cop):
				var u_back := start - 0.6
				# (each waypoint behind the coping where it stands there: the verge, so the coping, varies along the window)
				while u_back > 0.0:
					route.append(at.call(u_back, _cop_at(P, SA, s0 + u_back * dirf, hw0, ap0, bat, wt) + TOP_WALK * 0.5, top_y))
					u_back -= 3.0
				route.append(at.call(0.0, _cop_at(P, SA, s0, hw0, ap0, bat, wt) + TOP_WALK * 0.5, top_y))
				# (one walk a stretch of the top: the flights share it since the tops run on between them)
				var span := _top_span(P, best)
				if not walked.has(span):
					walked[span] = true
					walk_quads += _top_walk(st_walk, P, SA, best, hw0, ap0, bat, wt, ground)
			flight_routes.append({"route": route, "foot": foot_i, "way": fp["way"], "bench": str(B.get("row", ""))})
	if n_seg == 0:
		body.free()
		return
	for m_v: Variant in [[st, "terrace_stone", "BenchWalls"], [st_cap, "flagstone", "BenchWallCopings"], [st_pier, "rubble_limewash", "BenchWallPiers"],
			[st_walk, "flagstone", "BenchTopWalks"]]:
		var m: Array = m_v
		var mi := MeshInstance3D.new()
		mi.name = str(m[2])
		mi.mesh = (m[0] as SurfaceTool).commit()
		mi.material_override = pal[str(m[1])] as Material
		parent.add_child(mi)
	parent.add_child(body)
	stats["bench_walls"] = n_seg
	stats["bench_wall_m"] = int(wall_m)
	stats["bench_wall_tallest"] = snappedf(tallest, 0.1)
	stats["bench_wall_course_max"] = snappedf(course_max, 0.1)
	stats["bench_wall_stepped"] = stepped
	stats["bench_wall_piers"] = piers
	stats["bench_wall_shelves"] = shelves
	stats["bench_flights"] = flights
	stats["bench_flight_pieces"] = ramp_pieces
	stats["bench_landings"] = landings
	stats["bench_walk_quads"] = walk_quads


## a counterfort against a course's face at p (the bench's line), its foot `foot` m back along -nd: BUTTRESS_W along the wall,
## BUTTRESS_OUT out at its foot and battered twice the wall's batter to its head, a sloped weathering on top; returns 1
static func _pier(st: SurfaceTool, body: StaticBody3D, p: Vector2, nd: Vector2, tg: Vector2, foot: float, base: float, top: float, bat: float) -> int:
	var h := top - base
	var face0 := p - nd * foot                       # the wall's face at the foot
	var face1 := p - nd * (foot + h * bat)            # and at the head
	var out0 := face0 + nd * BUTTRESS_OUT
	var out1 := face1 + nd * maxf(0.2, BUTTRESS_OUT - h * bat * 2.0 + h * bat)
	var hw := tg * (BUTTRESS_W * 0.5)
	var yb := base - 0.3
	var o0l := Vector3(out0.x - hw.x, yb, out0.y - hw.y)
	var o0r := Vector3(out0.x + hw.x, yb, out0.y + hw.y)
	var o1l := Vector3(out1.x - hw.x, top, out1.y - hw.y)
	var o1r := Vector3(out1.x + hw.x, top, out1.y + hw.y)
	var w0l := Vector3(face0.x - hw.x - nd.x * 0.3, yb, face0.y - hw.y - nd.y * 0.3)
	var w0r := Vector3(face0.x + hw.x - nd.x * 0.3, yb, face0.y + hw.y - nd.y * 0.3)
	var w1l := Vector3(face1.x - hw.x - nd.x * 0.3, top + 0.45, face1.y - hw.y - nd.y * 0.3)
	var w1r := Vector3(face1.x + hw.x - nd.x * 0.3, top + 0.45, face1.y + hw.y - nd.y * 0.3)
	var n3 := Vector3(nd.x, 0.0, nd.y)
	var t3 := Vector3(tg.x, 0.0, tg.y)
	XsLakePlinths._quad(st, o0l, o0r, o1r, o1l, n3 + Vector3(0.0, 0.3, 0.0))
	XsLakePlinths._quad(st, o0r, w0r, w1r, o1r, t3)
	XsLakePlinths._quad(st, w0l, o0l, o1l, w1l, -t3)
	XsLakePlinths._quad(st, o1l, o1r, w1r, w1l, Vector3.UP + n3)
	var sh := ConvexPolygonShape3D.new()
	sh.points = PackedVector3Array([o0l, o0r, o1l, o1r, w0l, w0r, w1l, w1r])
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	return 1


## a flight against a course's face: its inner edge at the face's foot `foot` m back from p along -nd, from `start` m along tg,
## rising `rise` from `base` (rise 0.18, tread 0.28, FLIGHT_W wide), its steps reaching back to the battered face; a ramp its body
static func _flight(st: SurfaceTool, body: StaticBody3D, fr: Callable, foot: float, base: float, rise: float, bat: float, start: float) -> int:
	var nstep := int(ceilf(rise / FLIGHT_RISE))
	var run := nstep * FLIGHT_TREAD
	var d_out := foot - FLIGHT_W   # the flight's outer edge, m from the street's line
	var P := func(u: float, d: float, y: float) -> Vector3:
		var F: Array = fr.call(u)
		var v: Vector2 = (F[0] as Vector2) - (F[1] as Vector2) * d
		return Vector3(v.x, y, v.y)
	var yb := base - 0.2
	for k in range(nstep):
		var y1 := base + (k + 1) * rise / nstep
		var u0 := start + k * FLIGHT_TREAD
		var u1 := u0 + FLIGHT_TREAD
		var F0: Array = fr.call(u0)
		var t3 := Vector3((F0[2] as Vector2).x, 0.0, (F0[2] as Vector2).y)
		var n3 := Vector3((F0[1] as Vector2).x, 0.0, (F0[1] as Vector2).y)
		var d_in := foot + (y1 - base) * bat   # to the battered face at the step's height
		var c0: Vector3 = P.call(u0, d_in, y1)
		var c1: Vector3 = P.call(u1, d_in, y1)
		var c2: Vector3 = P.call(u1, d_out, y1)
		var c3: Vector3 = P.call(u0, d_out, y1)
		XsLakePlinths._quad(st, c0, c1, c2, c3, Vector3.UP)
		XsLakePlinths._quad(st, Vector3(c0.x, yb, c0.z), Vector3(c3.x, yb, c3.z), c3, c0, -t3)
		XsLakePlinths._quad(st, Vector3(c3.x, yb, c3.z), Vector3(c2.x, yb, c2.z), c2, c3, n3)
		if k == nstep - 1:
			XsLakePlinths._quad(st, Vector3(c1.x, yb, c1.z), Vector3(c2.x, yb, c2.z), c2, c1, t3)
	# the flight's body: a ramp over its nosings (a walker climbs it at 33 degrees) in pieces of RAMP_PIECE steps along the bench's
	# curve, each a convex hull, their tops meeting edge to edge; its inner edge following the battered face back as it rises, as
	# the steps do, so its head meets the coping with no gap to fall into
	var k0 := 0
	var pieces := 0
	while k0 < nstep:
		var k1 := mini(k0 + RAMP_PIECE, nstep)
		var ua := start + k0 * FLIGHT_TREAD
		var ub := start + k1 * FLIGHT_TREAD
		var ya := base + rise * float(k0) / nstep
		var yt := base + rise * float(k1) / nstep
		if k1 == nstep:   # the head runs on at the flight's pitch up to the landing's slab (LAND_PROUD over the top), flush with it
			ub += _head_run(rise)
			yt += LAND_PROUD
		var pts := PackedVector3Array([P.call(ua, foot + (ya - base) * bat, ya), P.call(ua, d_out, ya), P.call(ub, foot + (yt - base) * bat, yt), P.call(ub, d_out, yt),
			P.call(ua, foot + (ya - base) * bat, yb), P.call(ua, d_out, yb), P.call(ub, foot + (yt - base) * bat, yb), P.call(ub, d_out, yb)])
		var sh := ConvexPolygonShape3D.new()
		sh.points = pts
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
		k0 = k1
		pieces += 1
	return pieces


## how far past its top step a flight's ramp runs on, at its pitch, to rise LAND_PROUD onto the landing's slab: flush there, so a
## walker's foot meets no lip (a 4 cm one, met by the capsule's round on a 33 degree ramp, touches at 58 degrees: a wall, and
## move_and_slide's floor_block_on_wall stopped every walker at the first flight's head)
static func _head_run(rise: float) -> float:
	var nstep := ceilf(rise / FLIGHT_RISE)
	return LAND_PROUD * FLIGHT_TREAD * nstep / rise


## the bench's line at arc length s (clamped to its ends): [point, its downhill normal (the points' lerped, as the wall draws them),
## the bench's direction times dir]
static func _bench_at(P: Array, S: Array, s: float, dir: float) -> Array:
	var n := P.size()
	var i := 0
	while i < n - 2 and float(S[i + 1]) < s:
		i += 1
	var qa: Array = P[i]
	var qc: Array = P[i + 1]
	var u := clampf((s - float(S[i])) / maxf(float(S[i + 1]) - float(S[i]), 0.001), -0.5, 1.5)
	var a := Vector2(float(qa[0]), float(qa[1]))
	var c := Vector2(float(qc[0]), float(qc[1]))
	var na := Vector2(float(qa[3]), float(qa[4]))
	var nc := Vector2(float(qc[3]), float(qc[4]))
	return [a.lerp(c, u), na.lerp(nc, clampf(u, 0.0, 1.0)).normalized(), (c - a).normalized() * dir]


## a landing at a flight's head: flagstone at y from `near` to `far` m back from p along -nd (the flight's outer edge to the ledge
## or the ground past the coping), from a to b m along tg; a slab its body (from body_a along tg, when given)
static func _landing(st: SurfaceTool, body: StaticBody3D, fr: Callable, near: float, far: float, a: float, b: float, y: float, body_a: float = NAN) -> void:
	var P := func(u: float, d: float) -> Vector2:
		var F: Array = fr.call(u)
		return (F[0] as Vector2) - (F[1] as Vector2) * d
	var c0: Vector2 = P.call(a, near)
	var c1: Vector2 = P.call(b, near)
	var c2: Vector2 = P.call(b, far)
	var c3: Vector2 = P.call(a, far)
	var nm: Vector2 = (fr.call((a + b) * 0.5) as Array)[1]
	var t := y + LAND_PROUD
	XsLakePlinths._quad(st, Vector3(c0.x, t, c0.y), Vector3(c1.x, t, c1.y), Vector3(c2.x, t, c2.y), Vector3(c3.x, t, c3.y), Vector3.UP)
	XsLakePlinths._quad(st, Vector3(c0.x, y - 0.4, c0.y), Vector3(c1.x, y - 0.4, c1.y), Vector3(c1.x, t, c1.y), Vector3(c0.x, t, c0.y), Vector3(nm.x, 0.0, nm.y))
	# its body from body_a (where the flight's ramp, run on, reaches the slab's top) at the slab's top, flush with the ramp: no lip
	# to stop a walker (the slab drawn from a over the top steps' nosings, LAND_PROUD proud)
	var ba := a if is_nan(body_a) else body_a
	var d0: Vector2 = P.call(ba, near)
	var d3: Vector2 = P.call(ba, far)
	XsLakePlinths._add_convex_collider(body, d3, c2, c1, d0, d3, c2, c1, d0, t, y - 0.4)


## the walls' planting (the owner, 2026-12-20: "plant the ledges"): shrubs along every ledge between two courses (the sward's own
## near bushes, xa_bushes.gd: its shapes, leaf cards and three families of colour) and creepers hanging over the copings down
## each course's face, a ragged curtain of the same leaf cards following the batter. Placed by a hash of (bench, step along it),
## kept off the flights' runs and the counterforts. Shrubs a MultiMesh a shape, the creepers one mesh; no bodies (a walker on a
## ledge walks through a shrub as through the sward's)
const SHRUB_STEP := 2.4          # metres along a ledge a shrub's chance
const SHRUB_P := 0.62
const VINE_STEP := 1.5           # metres along a coping a creeper's chance
const VINE_P := 0.6
const PLANT_RANGE := 900.0       # from a chunk's middle
## The plants lie in CHUNK_M chunks (one batch a shape and one creeper mesh for the whole town were drawn from everywhere, and
## again into every shadow cascade: 5.1 M of the terraces view's 14 M triangles, 2026-12-25), and a chunk casts shadows only
## with the eye within PLANT_SHADOW_M of it (update_plants). --plant-shadows: always (A/B)
const PLANT_SHADOW_M := 100.0
const PLANT_SHADOW_HYST_M := 10.0
var plant_chunks: Array = []     # [{ck: the cell, y: a plant's height in it, nodes, cast}]
var ledge_shrubs: Array[Transform3D] = []
var flight_routes: Array = []    # build_walls: [{route: [Vector3], foot: the route's index onto the lower flight, way, bench}] the walk up each crossing's flights


func build_planting(parent: Node3D) -> void:
	var benches: Array = laid.get("benches", [])
	if benches.is_empty():
		return
	var cells := {}   # Vector2i -> {per: a shape's [transforms, colours], sv: the creepers' SurfaceTool, vines, y}
	var cell_at := func(p: Vector2, y: float) -> Dictionary:
		var ck := Vector2i(floori(p.x / CHUNK_M), floori(p.y / CHUNK_M))
		if not cells.has(ck):
			var per: Array = []
			for q in range(XaBushes.SHAPES.size()):
				per.append([[], []])
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			cells[ck] = {"per": per, "sv": st, "vines": 0, "y": y}
		return cells[ck]
	var vines := 0
	ledge_shrubs.clear()
	plant_chunks.clear()
	for bi in range(benches.size()):
		var B: Dictionary = benches[bi]
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var wt := float(B["wall_t"])
		var bat := float(B["batter"])
		# arc length a point, and the flights' runs along it (as build_walls finds them)
		var S: Array = [0.0]
		for i in range(1, P.size()):
			S.append(float(S[i - 1]) + Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1])).distance_to(Vector2(float((P[i - 1] as Array)[0]), float((P[i - 1] as Array)[1]))))
		var keep_off: Array = []
		for fp_v: Variant in flight_plan(B, laid.get("ways", []) as Array):
			var fp: Dictionary = fp_v
			keep_off.append([(float(fp["lo"]) + float(fp["hi"])) * 0.5, (float(fp["hi"]) - float(fp["lo"])) * 0.5 + 3.0])
		var total := float(S[S.size() - 1])
		# a point at arc length s: [position, outward normal, its courses]
		var at := func(s: float) -> Array:
			var i := 1
			while i < P.size() - 1 and float(S[i]) < s:
				i += 1
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			var u := clampf((s - float(S[i - 1])) / maxf(float(S[i]) - float(S[i - 1]), 0.01), 0.0, 1.0)
			var CA := _courses(qa, hw0, ap0)
			var CB := _courses(qb, hw0, ap0)
			var C: Array = []
			if CA.size() == CB.size():
				for k in range(CA.size()):
					var c3: Array = []
					for m in range(3):
						c3.append(lerpf(float((CA[k] as Array)[m]), float((CB[k] as Array)[m]), u))
					C.append(c3)
			return [Vector2(float(qa[0]), float(qa[1])).lerp(Vector2(float(qb[0]), float(qb[1])), u),
				Vector2(float(qa[3]), float(qa[4])).lerp(Vector2(float(qb[3]), float(qb[4])), u).normalized(), C]
		var clear_at := func(s: float, pad: float) -> bool:
			for ko_v: Variant in keep_off:
				if absf(s - float((ko_v as Array)[0])) < float((ko_v as Array)[1]) + pad:
					return false
			# the counterforts (build_walls: every BUTTRESS_EVERY from half of it)
			var r := fposmod(s - BUTTRESS_EVERY * 0.5, BUTTRESS_EVERY)
			return minf(r, BUTTRESS_EVERY - r) > BUTTRESS_W * 0.5 + pad
		# the ledges' shrubs
		var s := SHRUB_STEP * 0.5
		var k := 0
		while s < total - 1.0:
			k += 1
			var s0 := s
			s += SHRUB_STEP
			var hk := XaBushes.hsh(float(bi * 4099 + k), 11.0)
			if hk >= SHRUB_P or not bool(clear_at.call(s0, 0.6)):
				continue
			var A: Array = at.call(s0 + (XaBushes.hsh(float(bi * 4099 + k), 23.0) - 0.5) * SHRUB_STEP * 0.6)
			var C: Array = A[2]
			if C.size() < 2:
				continue
			var lo: Array = C[0]
			var hi: Array = C[1]
			var back := float(lo[0]) + (float(lo[2]) - float(lo[1])) * bat + wt + 0.35   # behind the lower coping
			var front := float(hi[0]) - 0.45                                             # before the upper course's foot
			if front - back < 0.9:
				continue
			var r := minf(0.55 + 0.6 * XaBushes.hsh(float(bi * 4099 + k), 37.0), (front - back) * 0.5)
			var off := lerpf(back + r * 0.8, front - r * 0.8, XaBushes.hsh(float(bi * 4099 + k), 41.0))
			var pos2: Vector2 = (A[0] as Vector2) - (A[1] as Vector2) * off
			var shape := int(XaBushes.hsh(float(bi * 4099 + k), 53.0) * XaBushes.SHAPES.size()) % XaBushes.SHAPES.size()
			var sh: Vector2 = XaBushes.SHAPES[shape]
			var hgt := (0.9 + 0.8 * XaBushes.hsh(float(bi * 4099 + k), 59.0)) * sh.y
			var basis := Basis(Vector3.UP, XaBushes.hsh(float(bi * 4099 + k), 61.0) * TAU).scaled(Vector3(r * sh.x, hgt, r * sh.x * 0.9))
			var tf := Transform3D(basis, Vector3(pos2.x, float(lo[2]) - 0.15, pos2.y))
			var per: Array = (cell_at.call(pos2, float(lo[2])) as Dictionary)["per"]
			(per[shape][0] as Array).append(tf)
			(per[shape][1] as Array).append(XaBushes.bush_colour(XaBushes.hsh(float(bi * 4099 + k), 67.0), XaBushes.hsh(float(bi * 4099 + k), 71.0)) * XaBushes.LIFT)
			ledge_shrubs.append(tf)
		# the creepers over each course's coping
		s = VINE_STEP * 0.5
		k = 0
		while s < total - 0.8:
			k += 1
			var s0 := s
			s += VINE_STEP
			var A: Array = at.call(s0)
			var C: Array = A[2]
			for ci in range(C.size()):
				var K: Array = C[ci]
				var h := float(K[2]) - float(K[1])
				if h < 2.0:
					continue
				var hv := XaBushes.hsh(float(bi * 4099 + k), 101.0 + ci * 7.0)
				if hv >= VINE_P or not bool(clear_at.call(s0, 0.9)):
					continue
				var tg := ((at.call(minf(s0 + 0.5, total)) as Array)[0] as Vector2 - (at.call(maxf(s0 - 0.5, 0.0)) as Array)[0] as Vector2).normalized()
				var vlen := minf(h - 0.4, (2.5 + 6.0 * pow(XaBushes.hsh(float(bi * 4099 + k), 103.0 + ci * 7.0), 1.4)) * minf(1.0, h / 6.0))
				var wid := 1.3 + 1.5 * XaBushes.hsh(float(bi * 4099 + k), 107.0 + ci * 7.0)
				var col := XaBushes.bush_colour(XaBushes.hsh(float(bi * 4099 + k), 109.0 + ci * 7.0), XaBushes.hsh(float(bi * 4099 + k), 113.0 + ci * 7.0)) * XaBushes.LIFT * 1.35
				var cel: Dictionary = cell_at.call(A[0] as Vector2, float(K[2]))
				cel["vines"] = int(cel["vines"]) + _creeper(cel["sv"], A[0] as Vector2, A[1] as Vector2, tg, float(K[0]), float(K[1]), float(K[2]), bat, vlen, wid, col, bi * 4099 + k + ci * 31)
	for ck: Vector2i in cells:
		var cel: Dictionary = cells[ck]
		var nodes: Array = []
		for q in range(XaBushes.SHAPES.size()):
			var tl: Array = cel["per"][q][0]
			if tl.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = XaBushes.near_mesh(q)
			mm.instance_count = tl.size()
			for m in range(tl.size()):
				mm.set_instance_transform(m, tl[m])
				mm.set_instance_color(m, (cel["per"][q][1] as Array)[m])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "LedgeShrubs%d_c%d_%d" % [q, ck.x, ck.y]
			mmi.multimesh = mm
			nodes.append(mmi)
		if int(cel["vines"]) > 0:
			var mi := MeshInstance3D.new()
			mi.name = "WallCreepers_c%d_%d" % [ck.x, ck.y]
			mi.mesh = (cel["sv"] as SurfaceTool).commit()
			mi.material_override = XaBushes._leaf_mat()
			nodes.append(mi)
			vines += int(cel["vines"])
		for n: GeometryInstance3D in nodes:
			n.visibility_range_end = PLANT_RANGE
			parent.add_child(n)
		if not nodes.is_empty():
			plant_chunks.append({"ck": ck, "y": float(cel["y"]), "nodes": nodes, "cast": true})
	stats["plant_chunks"] = plant_chunks.size()
	stats["ledge_shrubs"] = ledge_shrubs.size()
	stats["wall_creepers"] = vines


## the plants' shadows near the eye alone (xa_theodiga_mount.gd, four times a second). Returns the chunks casting
func update_plants(cam_global: Vector3) -> int:
	var n := 0
	var always := OS.get_cmdline_user_args().has("--plant-shadows")
	for F_v: Variant in plant_chunks:
		var F: Dictionary = F_v
		var g0: GeometryInstance3D = (F["nodes"] as Array)[0]
		if not is_instance_valid(g0) or not g0.is_inside_tree():
			continue
		var c := (g0.get_parent() as Node3D).to_local(cam_global)
		var ck: Vector2i = F["ck"]
		var d := Vector3(maxf(absf(c.x - (ck.x + 0.5) * CHUNK_M) - CHUNK_M * 0.5, 0.0), c.y - float(F["y"]), maxf(absf(c.z - (ck.y + 0.5) * CHUNK_M) - CHUNK_M * 0.5, 0.0)).length()
		var cast := bool(F["cast"])
		var want := always or d < PLANT_SHADOW_M + (PLANT_SHADOW_HYST_M if cast else -PLANT_SHADOW_HYST_M)
		if want != cast:
			F["cast"] = want
			for m: GeometryInstance3D in (F["nodes"] as Array):
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if want else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n += 1 if want else 0
	return n


## a creeper over a course's coping at p (the bench's line): a curtain wid m wide hanging vlen m down the face from the coping, its
## leaf cards (one each 0.24 m across a row, rows 0.32 m apart, ragged at the sides and thinning to a few strands at the foot) 0.1 m proud of the
## battered face; returns 1
static func _creeper(st: SurfaceTool, p: Vector2, nd: Vector2, tg: Vector2, foot: float, base: float, top: float, bat: float, vlen: float, wid: float, col: Color, vseed: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = vseed * 2654435761 + 7
	var rows := int(ceilf(vlen / 0.32))
	for r in range(rows + 2):
		var y := top + 0.15 - r * 0.32
		var thin := float(r) / float(maxi(rows, 1))
		var width := wid * (1.0 - 0.75 * thin * thin)
		var n := maxi(1, int(ceilf(width / 0.24)))
		if r == 0:
			n += 2                                   # the coping's own fringe, spilling over its lip
		for c in range(n):
			var along := rng.randf_range(-0.5, 0.5) * width
			var yy := y + rng.randf_range(-0.1, 0.1)
			var out := 0.1 + rng.randf_range(0.0, 0.12) + (0.18 if r == 0 else 0.0)
			var face := foot + (minf(yy, top) - base) * bat           # the face's setback at that height
			var ctr2 := p - nd * (face - out) + tg * along
			var ctr := Vector3(ctr2.x, yy, ctr2.y)
			var sz := rng.randf_range(0.32, 0.48) * (1.0 - 0.3 * thin)
			var ax := Vector3(tg.x, 0.0, tg.y).rotated(Vector3(nd.x, 0.0, nd.y), rng.randf_range(-0.6, 0.6)) * sz
			var ay := Vector3(0.0, 1.0, 0.0).rotated(Vector3(tg.x, 0.0, tg.y), rng.randf_range(-0.35, 0.35) - 0.25) * sz
			var nn := Vector3(nd.x, 0.45, nd.y).normalized()
			var shade := col * lerpf(0.72, 1.08, 1.0 - thin) * rng.randf_range(0.9, 1.1)
			var cs := [ctr - ax - ay, ctr + ax - ay, ctr + ax + ay, ctr - ax + ay]
			var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
			for tri in [[0, 1, 2], [0, 2, 3]]:
				for m: int in tri:
					XaBushes.st_add(st, cs[m], nn, uv[m], shade)
	return 1


## the town's water (settlements/theodiga/world/leat.js, PLAN-PROVINCE.md 2b): the leat off the Āis Drāi along the contour and
## its head cistern on the shelf, drawn by Guari's stone canal and basin (guari/gu_arch.gd, by preload: the same records, a
## channel at its segment's level, a rimmed pool) into one builder, so the whole leat is one mesh a material and one body. The
## water is core/water's still surface (shaders/water_still.gdshader), the stone the town's terrace stone
func build_water(parent: Node3D) -> void:
	var W: Variant = laid.get("water", null)
	if not (W is Dictionary):
		return
	var pal := XaPbrMaterials.get_palette()
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.03, 0.08, 0.09))
	var mats := {"ashlar": pal["terrace_stone"], "water": water}
	var h := Callable(ground, "height_at")
	var B := KBuild.new()
	var n := 0
	for r_v: Variant in ((W as Dictionary).get("leat", []) as Array):
		GuArch.canal(r_v as Dictionary, mats, parent, h, B, Vector3.ZERO)
		n += 1
	var nb := 0
	for r_v: Variant in ((W as Dictionary).get("works", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("kind", "")) == "basin":
			GuArch.basin(r, mats, parent, h, B, Vector3.ZERO)
			nb += 1
	if n + nb == 0:
		return
	var root := B.commit(parent, mats, "TheodigaWater")
	root.set_meta("leat_segments", n)
	root.set_meta("cisterns", nb)
	stats["leat_segments"] = n
	stats["cisterns"] = nb


## the fields (xanadu/xa_fields.gd): the town's (lay_town.js) or the villages' farmland (village_kit.js layFarmland), on the
## ground the lots stand on
func build_fields(parent: Node3D) -> void:
	var F: Array = laid.get("fields", [])
	if F.is_empty():
		return
	var st: Dictionary = XaFields.build(parent, F, Callable(ground, "height_at"), self)
	for k: String in st.keys():
		stats["field_" + k] = st[k]


## the villages' timber bridges over the streams (xanadu/xa_bridges.gd, village_kit.js bridges()), and their ways' strips stopped
## at the decks' ends (the streets step draws the split ways)
func build_bridges(parent: Node3D) -> void:
	var B: Array = laid.get("bridges", [])
	if B.is_empty():
		return
	var st: Dictionary = XaBridges.build(parent, B, Callable(ground, "height_at"), self)
	for k: String in st.keys():
		stats["bridge_" + k] = st[k]


## the open world's own heights beside its streams (XaBridges.bank_heights: the mount samples them before the worker); the strips
## take the higher of the bake's and these, so a bank the region keeps never stands through a way
var ground_over := {}
var _over_on := false


func _gy(x: float, z: float) -> float:
	var g: float = ground.height_at(x, z)
	return XaBridges.over_h(ground_over, x, z, g) if _over_on and not ground_over.is_empty() else g


func build_streets_bridged(parent: Node3D) -> void:
	_over_on = true
	var whole: Array = laid["ways"]
	var cut := stair_pieces(whole)
	laid["ways"] = cut if (laid.get("bridges", []) as Array).is_empty() else XaBridges.split_ways(cut)
	build_streets(parent)
	laid["ways"] = whole
	_over_on = false


## a lane's strip, its round cap in, ends this far short of a wall's foot, under the flight's first steps: the town's 1 m ground climbs to the wall's
## top in the cell at the foot, and a strip reaching into it turned its end up the face
const STAIR_SHORT := 1.5

## the ways as drawn: a stair lane is cut where it crosses a bench's wall (from STAIR_SHORT before the wall's foot to the back of its top course),
## so its strip stops at the wall's foot and goes on from the flights' head, not up the face (build_walls draws the
## flights there). Other ways as they are
func stair_pieces(ways: Array) -> Array:
	# each segment of a bench's line: [its ends, their outward normals, from, to (m back along -nd)] (by its points alone, 4 to 4.5 m
	# apart, a lane's point between two of them passed, and a scrap of the lane stood up the wall's face: the shots, 2026-12-23)
	var bands: Array = []
	for b_v: Variant in (laid.get("benches", []) as Array):
		var B: Dictionary = b_v
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var bat := float(B["batter"])
		var wt := float(B["wall_t"])
		var ends: Array = []
		for q_v: Variant in P:
			var CQ := _courses(q_v, hw0, ap0)
			var K: Array = CQ[CQ.size() - 1]
			ends.append(Vector2(float((CQ[0] as Array)[0]) - STAIR_SHORT, float(K[0]) + (float(K[2]) - float(K[1])) * bat + wt + 0.6))
		for i in range(1, P.size()):
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			bands.append([Vector2(float(qa[0]), float(qa[1])), Vector2(float(qb[0]), float(qb[1])), Vector2(float(qa[3]), float(qa[4])), Vector2(float(qb[3]), float(qb[4])),
				minf((ends[i - 1] as Vector2).x, (ends[i] as Vector2).x), maxf((ends[i - 1] as Vector2).y, (ends[i] as Vector2).y)])
	var g := {}
	for i in range(bands.size()):
		var c: Vector2 = bands[i][0]
		var key := Vector2i(floori(c.x / 8.0), floori(c.y / 8.0))
		if not g.has(key):
			g[key] = []
		(g[key] as Array).append(i)
	var out: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		if str(w.get("cls", "")) != "stair":
			out.append(w)
			continue
		var cap := float(w.get("w", 5.0)) * 0.5   # (a free end's round cap reaches this far on: es_town.gd _strip)
		var piece: Array = []
		var n := 0
		for p_v: Variant in (w["pts"] as Array):
			var pp := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			var inside := false
			var key := Vector2i(floori(pp.x / 8.0), floori(pp.y / 8.0))
			for dx in range(-5, 6):
				for dz in range(-5, 6):
					for i_v: Variant in (g.get(key + Vector2i(dx, dz), []) as Array):
						var bd: Array = bands[int(i_v)]
						var ab := (bd[1] as Vector2) - (bd[0] as Vector2)
						var u := (pp - (bd[0] as Vector2)).dot(ab) / maxf(ab.length_squared(), 0.001)
						if u < -0.25 or u > 1.25:   # (a little past its ends: a bend opens a wedge behind it)
							continue
						var back := -(pp - (bd[0] as Vector2) - ab * u).dot((bd[2] as Vector2).lerp(bd[3], clampf(u, 0.0, 1.0)))
						if back > float(bd[4]) - cap and back < float(bd[5]) + cap:
							inside = true
			if inside:
				if piece.size() >= 2:
					var w2 := w.duplicate()
					w2["pts"] = piece
					w2["name"] = "%s (%d)" % [str(w.get("name", "")), n]
					out.append(w2)
					n += 1
				piece = []
			else:
				piece.append(p_v)
		if piece.size() >= 2:
			var w3 := w.duplicate()
			w3["pts"] = piece
			w3["name"] = "%s (%d)" % [str(w.get("name", "")), n]
			out.append(w3)
	return out


## the town's own ground body (TownGround.col_body, lay_town.js town-cut-col.bin): the cut ground at 1 m where the benches are, so
## a walker stands on the streets to the walls' feet and on the ledges (the open world's 4 m cells are held under it there:
## xa_theodiga_mount.gd, TownGround.col_low_at); sunk out of the way elsewhere. One HeightMapShape3D
func build_ground_body(parent: Node3D) -> void:
	var G := ground as TownGround
	if G == null or G.col_body.is_empty():
		return
	var hm := HeightMapShape3D.new()
	hm.map_width = G.cn
	hm.map_depth = G.cn
	hm.map_data = G.col_body
	var cs := CollisionShape3D.new()
	cs.shape = hm
	cs.position = Vector3(G.cx0 + (G.cn - 1) * G.ccell * 0.5, 0.0, G.cz0 + (G.cn - 1) * G.ccell * 0.5)
	if not is_equal_approx(G.ccell, 1.0):
		cs.scale = Vector3(G.ccell, 1.0, G.ccell)
	var b := StaticBody3D.new()
	b.name = "TownGroundBody"
	b.add_child(cs)
	parent.add_child(b)
	stats["ground_body_nodes"] = G.cn * G.cn


## the town under `parent` (a node in the dam frame): its buildings, their colliders, its interiors, its fields, its streets
func build(parent: Node3D) -> void:
	for s_v: Variant in [["buildings", func(): build_buildings(parent)], ["colliders", func(): build_colliders(parent)],
			["furniture", func(): build_furniture(parent)], ["plinths", func(): build_plinths(parent)],
			["walls", func(): build_walls(parent)], ["planting", func(): build_planting(parent)], ["water", func(): build_water(parent)], ["fields", func(): build_fields(parent)],
			["bridges", func(): build_bridges(parent)], ["streets", func(): build_streets_bridged(parent)], ["ground_body", func(): build_ground_body(parent)]]:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0


## the lots as es_town plans them (each seated on its footprint's lowest ground), but a lot laid with `fixed_y` keeps its y: a
## village's landing (lay_villages.js) stands out over the lake at the water's level, not on the lake bed
func _plan_lots() -> Array:
	var fresh := _lots_cache.is_empty()
	var out := super._plan_lots()
	if fresh:
		var by_id := {}
		for L_v: Variant in (laid.get("lots", []) as Array):
			if (L_v as Dictionary).get("fixed_y", false):
				by_id[str((L_v as Dictionary)["id"])] = float((L_v as Dictionary)["y"])
		for L_v: Variant in out:
			var L: Dictionary = L_v
			if by_id.has(str(L.get("id", ""))):
				L["y"] = by_id[str(L["id"])]
		XaShore.seat_quays(out, Callable(ground, "height_at"))
	return out


## the census the bake wrote (the page's: people by quarter), for the sim and the tests
func census() -> Dictionary:
	return laid.get("census", {})
