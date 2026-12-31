extends RefCounted
## Phēr's Godot-native town builder (`spher0north1`, seat of Province P7 Nōrth-Shor, pop. ~6,000).
## Shared by the open-world mount (`res://xanadu/xa_pher_mount.gd` in `xanadu_open.tscn --drawn`)
## and the standalone host scene (`res://pher.tscn` / `res://pher.gd`), following rule 8:
## a settlement in the open world runs its own builder on the live ground (`height_fn`).
##
## Coordinates in Phēr's right-handed shore-aligned frame:
##   origin `(0, -520, 0)` at the waterline landing (`open_bearing_deg = 202`),
##   `+x` ESE along shore toward Māuṭh, `-x` WNW toward Qōqō & Thalaba,
##   `+z` SSW out into Lake Erehwon, `-z` NNE inland up the valley & Citadel plateau,
##   vertical heights in world metres (`LAKE_LVL = -520.0 m`).

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")

const DATA_DIR := "res://data/pher"
const LAKE_LVL := -520.0

var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := 0.0
var _z0 := 0.0
var _step := 4.0

var stats := {}
var replace_fairground := not OS.get_cmdline_user_args().has("--no-pher-fairground")


static func is_fairground_overlap_lot(L: Dictionary) -> bool:
	var lx := float(L.get("x", 0.0))
	var lz := float(L.get("z", 0.0))
	return lx >= -79.0 and lx <= 27.0 and lz >= -98.0 and lz <= 6.0

## the systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; the Phēr scope's "North-Shore Bonded Customs
## Harbour" and "Lake-Smuggler Boathouses"), from pieces Phēr already draws (so in whichever pack it loads). Not in
## town-laid.json (export_godot_lake_towns.js writes that): added on load by add_venues, here and in xa_pher_mount.gd, so the
## town, the mount's keep-outs and terrain cut, and the tests all see the same lots. Sites clear every laid lot by 1 m and the
## ways by 2 m (freesite search on town-laid.json, 2026-12-15); y in metres over the lake, as the laid lots':
##   the bonded warehouse (a fondaco stand-in: Xanadu's warehouse) up the harbour slope east of the Customs House and the
##     fair warehouses, its own solo plinth turned to the lake (xs_lake_plinths), footprint ground 5.7..9.6 m
##   the smuggler's boathouse (Xanadu's boatshed, as the headland slips) alone on the east cove's far shore past the Governor's
##     Water-Stair, off every lane, its slip into the lake like the headland sheds (water lot, back 1.5 m, front -0.9 m)
## Phēr has no sim (pher.gd walks a crowd only): the venue kind rides on each lot for a later sim to take.
const VENUE_LOTS := [
	{"id": "pher:venue:bonded", "kit": "xanadu", "key": "xa_warehouse", "v": 0, "x": 126.0, "z": -24.0, "ry": 0.0, "y": 8.2,
		"w": 30.0, "d": 20.0, "h": 11.0, "kind": "work", "quarter": "harbour", "venue": "bonded_warehouse",
		"why": "the North-Shore Bonded Warehouse (goods under the Customs House's seal until duty is paid)"},
	{"id": "pher:venue:smuggler", "kit": "xanadu", "key": "xa_boatshed", "v": 1, "x": 440.0, "z": 9.0, "ry": 0.395, "y": 1.25,
		"w": 18.0, "d": 20.0, "h": 9.0, "kind": "work", "quarter": "pilgrims", "water": true, "venue": "smuggler_cellar",
		"why": "a lake-smuggler's boathouse (fermented drink run round the dry monastic shores)"},
]


## append the venue lots to a parsed town-laid.json (once)
static func add_venues(doc: Dictionary) -> void:
	var lots: Array = doc.get("lots", [])
	var have := {}
	for L_v: Variant in lots:
		have[str((L_v as Dictionary).get("id", ""))] = true
	for A_v: Variant in VENUE_LOTS:
		if not have.has(str((A_v as Dictionary)["id"])):
			lots.append((A_v as Dictionary).duplicate())
	doc["lots"] = lots


func load_data(dir: String = DATA_DIR) -> bool:
	var l_p := dir + "/town-laid.json"
	var gm_p := dir + "/town-ground.json"
	var gb_p := dir + "/town-ground.bin"
	if not FileAccess.file_exists(l_p) or not FileAccess.file_exists(gm_p) or not FileAccess.file_exists(gb_p):
		return false
	var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
	var gd: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
	if not (ld is Dictionary) or not (gd is Dictionary):
		return false
	laid = ld as Dictionary
	add_venues(laid)
	ground_meta = gd as Dictionary
	_h_q = FileAccess.get_file_as_bytes(gb_p)
	_nx = int(ground_meta.get("nx", 0))
	_nz = int(ground_meta.get("nz", 0))
	_x0 = float(ground_meta.get("x0", -1200.0))
	_z0 = float(ground_meta.get("z0", -1400.0))
	_step = float(ground_meta.get("step", 4.0))
	return _nx > 1 and _nz > 1 and _h_q.size() >= _nx * _nz * 2


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	return LAKE_LVL + (0.0 if q == -32768 else float(q) * 0.1)


## World height (`LAKE_LVL + y`) from `town-ground.bin` when running standalone
func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1:
		return LAKE_LVL
	var fx := (x - _x0) / _step
	var fz := (z - _z0) / _step
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	if ix < 0 or iz < 0 or ix >= _nx - 1 or iz >= _nz - 1:
		return _grid_y(ix, iz)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	return lerpf(
		lerpf(_grid_y(ix, iz), _grid_y(ix + 1, iz), tx),
		lerpf(_grid_y(ix, iz + 1), _grid_y(ix + 1, iz + 1), tx),
		tz
	)


func page_lots() -> Array:
	var raw := XsLakeTownBuild.page_lots(laid)
	if not replace_fairground:
		return raw
	var out: Array = []
	for L_v: Variant in raw:
		var L: Dictionary = L_v
		if is_fairground_overlap_lot(L):
			continue
		out.append(L)
	return out


func boat_lots() -> Array:
	var out: Array = []
	var bdict: Dictionary = laid.get("boats", {})
	for group_k: String in ["moored", "out"]:
		for b_v: Variant in (bdict.get(group_k, []) as Array):
			var b: Dictionary = (b_v as Dictionary).duplicate()
			b["y"] = LAKE_LVL + float(b.get("y", 0.0))
			if not b.has("kit"):
				b["kit"] = "xanadu"
			out.append(b)
	return out


func all_proto_lots() -> Array:
	var all := page_lots()
	all.append_array(boat_lots())
	return all


func new_city() -> KratorMultikitCity:
	return XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), all_proto_lots())


## Warm PBR materials on the main thread before any background worker task runs `build()`
static func warm_materials() -> void:
	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)


func build(parent: Node3D, p_city: KratorMultikitCity = null, ext_height: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var city: KratorMultikitCity = p_city if p_city != null else new_city()
	var plots := page_lots()
	var ways: Array = laid.get("ways", [])

	var st := XsLakeTownBuild.build_buildings(parent, plots, city, h_fn, ways)
	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, h_fn, plots)

	# Harbour fleet (moored cargo barges, launches, beached & offshore fishing dugouts)
	var blots := boat_lots()
	if not blots.is_empty():
		var boat_root := city.build_plan({"lots": blots}, {})
		boat_root.name = "HarbourBoats"
		parent.add_child(boat_root)
	st["boats"] = blots.size()

	# Oil-Licence electric streetlamps (15% of T.lit: Lit Climbing Avenue, Both Main Squares, Strand & Caravan Avenues)
	st["lamps"] = _build_street_lamps(parent, laid.get("lamps", []) as Array, h_fn)
	st["build_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


func _build_street_lamps(parent: Node3D, lamps: Array, h_fn: Callable) -> int:
	if lamps.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_post: Material = pal.get("bronze_trim") as Material
	var mat_globe: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material

	var root := Node3D.new()
	root.name = "StreetLamps"

	var post_mesh := _make_lamp_post_mesh(mat_post)
	var globe_mesh := _make_lamp_globe_mesh(mat_globe)

	var mm_post := MultiMesh.new()
	mm_post.transform_format = MultiMesh.TRANSFORM_3D
	mm_post.mesh = post_mesh
	mm_post.instance_count = lamps.size()

	var mm_globe := MultiMesh.new()
	mm_globe.transform_format = MultiMesh.TRANSFORM_3D
	mm_globe.mesh = globe_mesh
	mm_globe.instance_count = lamps.size()

	for i in range(lamps.size()):
		var L: Dictionary = lamps[i]
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var lry := float(L.get("ry", 0.0))
		var ly := float(h_fn.call(lx, lz))
		var xf := Transform3D(Basis(Vector3.UP, lry), Vector3(lx, ly - 0.12, lz))
		mm_post.set_instance_transform(i, xf)
		mm_globe.set_instance_transform(i, xf)

	var mmi_post := MultiMeshInstance3D.new()
	mmi_post.name = "LampPosts"
	mmi_post.multimesh = mm_post
	root.add_child(mmi_post)

	var mmi_globe := MultiMeshInstance3D.new()
	mmi_globe.name = "LampGlobes"
	mmi_globe.multimesh = mm_globe
	mmi_globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi_globe)

	parent.add_child(root)
	return lamps.size()


## Attach warm distance-faded OmniLight3Ds along key plaza & climbing-avenue streetlamps (call on main thread)
static func add_lamp_lights(town_node: Node3D, laid_doc: Dictionary, h_fn: Callable, max_lights: int = 28) -> int:
	var lamps: Array = laid_doc.get("lamps", [])
	if lamps.is_empty():
		return 0
	# every lamp lights the ground, walls and trees round it at night through the town's lamp map (krator/lamp_glow.gd,
	# asset-pack study M3); the OmniLights below are the few real lights
	var heads: Array = []
	for L_v: Variant in lamps:
		var LL: Dictionary = L_v
		var hx := float(LL.get("x", 0.0))
		var hz := float(LL.get("z", 0.0))
		heads.append(Vector3(hx, float(h_fn.call(hx, hz)), hz) + Basis(Vector3.UP, float(LL.get("ry", 0.0))) * Vector3(0.0, 3.68, 0.52))
	KLampGlow.attach(town_node, heads)
	if max_lights <= 0:
		return 0
	var holder := Node3D.new()
	holder.name = "LampLights"
	var step := maxi(1, int(ceil(float(lamps.size()) / float(max_lights))))
	var n := 0
	for i in range(0, lamps.size(), step):
		if n >= max_lights:
			break
		var L: Dictionary = lamps[i]
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var lry := float(L.get("ry", 0.0))
		var ly := float(h_fn.call(lx, lz))
		var b := Basis(Vector3.UP, lry)
		var lt := OmniLight3D.new()
		lt.light_color = Color(1.0, 0.82, 0.52)
		lt.light_energy = 1.15
		lt.omni_range = 16.0
		lt.omni_attenuation = 1.35
		lt.shadow_enabled = false
		lt.distance_fade_enabled = true
		lt.distance_fade_begin = 70.0
		lt.distance_fade_length = 28.0
		lt.position = Vector3(lx, ly, lz) + b * Vector3(0.0, 3.68, 0.52)
		holder.add_child(lt)
		n += 1
	town_node.add_child(holder)
	return n


static func _make_lamp_post_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat != null:
		st.set_material(mat)
	# Octagonal plinth collar + tapered post + curved bracket arm + lantern cap
	_add_prism(st, Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.72, 0.0), 0.17, 0.13, 8)
	_add_prism(st, Vector3(0.0, 0.72, 0.0), Vector3(0.0, 3.85, 0.0), 0.085, 0.055, 8)
	_add_prism(st, Vector3(0.0, 3.72, 0.0), Vector3(0.0, 3.92, 0.52), 0.045, 0.038, 6)
	_add_prism(st, Vector3(0.0, 3.35, 0.0), Vector3(0.0, 3.78, 0.34), 0.030, 0.028, 6)
	_add_prism(st, Vector3(0.0, 3.88, 0.52), Vector3(0.0, 4.02, 0.52), 0.20, 0.04, 8)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


static func _make_lamp_globe_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat != null:
		st.set_material(mat)
	_add_prism(st, Vector3(0.0, 3.50, 0.52), Vector3(0.0, 3.68, 0.52), 0.09, 0.17, 8)
	_add_prism(st, Vector3(0.0, 3.68, 0.52), Vector3(0.0, 3.88, 0.52), 0.17, 0.14, 8)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


static func _add_prism(st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float, sides: int) -> void:
	var axis := (p1 - p0).normalized()
	var ref := Vector3.FORWARD if absf(axis.dot(Vector3.UP)) > 0.92 else Vector3.UP
	var u := axis.cross(ref).normalized()
	var v := axis.cross(u).normalized()
	var h := p0.distance_to(p1)
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var b0 := p0 + d0 * r0
		var b1 := p0 + d1 * r0
		var t1 := p1 + d1 * r1
		var t0 := p1 + d0 * r1
		var u0 := float(i) / float(sides)
		var u1 := float(i + 1) / float(sides)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(b1)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, h)); st.add_vertex(t0)
		# Top cap
		st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(p1)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(t0)
