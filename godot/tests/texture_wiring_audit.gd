extends SceneTree
## Texture-wiring audit for the Eastern Highlands towns (GODOT-LOOK-PLAN "zero untextured surfaces").
##   & <godot> --headless --path godot -s res://tests/texture_wiring_audit.gd '--' [--towns=guari,umapampa] [--out=<abs.json>]
##     [--frames=4] [--strict]   (strict: exit 1 when any opaque architecture material is untextured)
## For each town scene: instantiate, let it build, walk every visible MeshInstance3D / MultiMeshInstance3D surface and
## classify each material:
##   textured     StandardMaterial3D/ORM with an albedo_texture, or a ShaderMaterial whose albedo sampler is bound
##   untextured   StandardMaterial3D with no albedo_texture (opaque, non-metal, lit, non-emissive), or a ShaderMaterial
##                whose albedo/texture sampler uniforms are all unset (or `has_albedo` false)
##   exempt       metal (>= 0.5), unshaded, emissive, transparent/alpha FX, procedural shaders with no samplers at all
## Materials are keyed by their dictionary key in the town's material libraries (any Dictionary of Materials reachable
## from the scene's script variables, two levels deep), else resource_name, else an anonymous colour key.

const ALL_TOWNS := ["guari", "qoripata", "kallpamarca", "umapampa", "chakipunku", "tiguantin_viejo",
	"airuna", "furtxa", "samarfera", "nurzkeita", "uintarfera"]
const DEFAULT_OUT := "C:/Users/travi/.gemini/antigravity/brain/2b55afd3-1cfc-419e-9931-6347c4fbe690/scratch/texture_audit.json"

var towns: Array = []
var out_path := DEFAULT_OUT
var wait_frames := 4
var strict := false
var town_i := -1
var scene: Node = null
var frame := 0
var report := {}
var t0 := 0


func _initialize() -> void:
	towns = ALL_TOWNS.duplicate()
	for a: String in OS.get_cmdline_user_args():
		a = a.trim_prefix("\"").trim_suffix("\"")
		if a.begins_with("--towns="):
			towns = Array(a.substr(8).split(",", false))
		elif a.begins_with("--out="):
			out_path = a.substr(6).trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--frames="):
			wait_frames = int(a.substr(9))
		elif a == "--strict":
			strict = true
	_next_town()


func _next_town() -> void:
	if scene != null:
		root.remove_child(scene)
		scene.free()
		scene = null
	town_i += 1
	frame = 0
	if town_i >= towns.size():
		_finish()
		return
	var t: String = towns[town_i]
	var p := "res://%s.tscn" % t
	if not ResourceLoader.exists(p):
		print("AUDIT  %-16s MISSING SCENE %s" % [t, p])
		report[t] = {"error": "missing scene"}
		_next_town()
		return
	t0 = Time.get_ticks_msec()
	scene = (load(p) as PackedScene).instantiate()
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	if scene == null:
		return false
	frame += 1
	if frame == wait_frames:
		var t: String = towns[town_i]
		report[t] = _audit(scene)
		report[t]["build_ms"] = Time.get_ticks_msec() - t0
		_print_town(t, report[t])
		_next_town.call_deferred()
	return false


# --------------------------------------------------------------------------------------------- material key lookup
func _collect_keys(obj: Object, keys: Dictionary, depth: int, seen: Dictionary) -> void:
	if obj == null or depth > 3 or seen.has(obj.get_instance_id()):
		return
	seen[obj.get_instance_id()] = true
	for pr: Dictionary in obj.get_property_list():
		if not (int(pr["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var v: Variant = obj.get(pr["name"])
		_scan_value(v, str(pr["name"]), keys, depth, seen)


func _scan_value(v: Variant, prefix: String, keys: Dictionary, depth: int, seen: Dictionary) -> void:
	if v is Dictionary:
		for k: Variant in (v as Dictionary).keys():
			var e: Variant = (v as Dictionary)[k]
			if e is Material:
				var id := (e as Material).get_instance_id()
				if not keys.has(id):
					keys[id] = str(k)
			elif e is Dictionary and depth < 3:
				_scan_value(e, str(k), keys, depth + 1, seen)
			elif e is RefCounted and depth < 3:
				_collect_keys(e as Object, keys, depth + 1, seen)
	elif v is Array:
		for e: Variant in v as Array:
			if e is RefCounted and not (e is Resource):
				_collect_keys(e as Object, keys, depth + 1, seen)
	elif v is RefCounted and not (v is Resource):
		_collect_keys(v as Object, keys, depth + 1, seen)


# ------------------------------------------------------------------------------------------------ classification
## [status, reason]: status in textured / untextured / exempt
static func classify(m: Material) -> Array:
	if m == null:
		return ["untextured", "null material (default grey)"]
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		if b.albedo_texture != null:
			return ["textured", "albedo_texture"]
		if b.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			return ["exempt", "unshaded"]
		if b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or b.albedo_color.a < 0.99:
			return ["exempt", "transparent"]
		if b.emission_enabled and b.emission_energy_multiplier > 0.0 and (b.emission.r + b.emission.g + b.emission.b) > 0.05:
			return ["exempt", "emissive"]
		if b.metallic >= 0.5:
			return ["exempt", "metal"]
		if b.vertex_color_use_as_albedo:
			return ["untextured", "vertex colour only"]
		return ["untextured", "flat albedo_color"]
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		if sm.shader == null:
			return ["untextured", "shader null"]
		var samplers: Array = []
		var has_albedo_flag := ""
		var metal := 0.0
		for u: Dictionary in sm.shader.get_shader_uniform_list(true):
			var nm := str(u.get("name", ""))
			var ty := int(u.get("type", 0))
			if ty == TYPE_OBJECT or str(u.get("hint_string", "")).contains("Texture"):
				samplers.append(nm)
			elif nm == "has_albedo":
				has_albedo_flag = "t" if bool(sm.get_shader_parameter(nm)) else "f"
			elif nm == "metal" or nm == "metallic":
				var mv: Variant = sm.get_shader_parameter(nm)
				if mv is float:
					metal = mv
		var code := sm.shader.code
		var is_alpha := code.contains("ALPHA") and not code.contains("// opaque")
		var emissive := code.contains("EMISSION")
		if samplers.is_empty():
			if is_alpha:
				return ["exempt", "procedural transparent FX shader"]
			return ["exempt", "procedural shader (no samplers)"]
		var albedo_like: Array = []
		for s: String in samplers:
			var ls := s.to_lower()
			if ls.contains("normal") or ls.contains("rough") or ls.contains("screen") or ls.contains("depth") \
					or ls.contains("noise") or ls.contains("orm") or ls.contains("height") or ls.contains("mask") \
					or ls.contains("flow") or ls.contains("lut") or ls.contains("_nrm") or ls.contains("_n_"):
				continue
			albedo_like.append(s)
		if albedo_like.is_empty():
			albedo_like = samplers
		var bound := 0
		for s: String in albedo_like:
			if sm.get_shader_parameter(s) != null:
				bound += 1
		if has_albedo_flag == "f" or bound == 0:
			if metal >= 0.5:
				return ["exempt", "metal (shader)"]
			if is_alpha:
				return ["exempt", "transparent shader, sampler unset"]
			if emissive and not code.contains("albedo_tex"):
				return ["exempt", "emissive shader"]
			return ["untextured", "shader samplers unset: " + ",".join(albedo_like)]
		return ["textured", "shader sampler"]
	return ["exempt", m.get_class()]


static func _tris(mesh: Mesh, s: int) -> int:
	if mesh is ArrayMesh:
		var am := mesh as ArrayMesh
		var il: int = am.surface_get_array_index_len(s)
		if il > 0:
			return il / 3
		return am.surface_get_array_len(s) / 3
	var arr: Array = mesh.surface_get_arrays(s)
	if arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] != null and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
		return (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3 if arr.size() > 0 and arr[0] != null else 0


func _audit(sc: Node) -> Dictionary:
	var keys := {}
	_collect_keys(sc, keys, 0, {})
	# also the scene's direct children with scripts (town builders, hosts)
	for n: Node in [sc] + sc.find_children("*", "", true, false):
		if n.get_script() != null:
			_collect_keys(n, keys, 1, {})
		for mk: StringName in n.get_meta_list():
			_scan_value(n.get_meta(mk), str(mk), keys, 1, {})
	var groups := {}
	var totals := {"textured": [0, 0], "untextured": [0, 0], "exempt": [0, 0], "flat_metal": [0, 0]}
	var hidden_untex := 0
	var nodes := sc.find_children("*", "GeometryInstance3D", true, false)
	for gi: Node in nodes:
		var mesh: Mesh = null
		var inst := 1
		if gi is MeshInstance3D:
			mesh = (gi as MeshInstance3D).mesh
		elif gi is MultiMeshInstance3D:
			var mm := (gi as MultiMeshInstance3D).multimesh
			if mm == null:
				continue
			mesh = mm.mesh
			inst = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		else:
			continue
		if mesh == null or inst <= 0:
			continue
		var g := gi as GeometryInstance3D
		var vis := g.is_visible_in_tree()
		for s in range(mesh.get_surface_count()):
			var m: Material = g.material_override
			if m == null and gi is MeshInstance3D:
				m = (gi as MeshInstance3D).get_surface_override_material(s)
			if m == null:
				m = mesh.surface_get_material(s)
			var c := classify(m)
			var st: String = c[0]
			if not vis:
				if st == "untextured":
					hidden_untex += 1
				continue
			var tr := _tris(mesh, s) * inst
			totals[st][0] += 1
			totals[st][1] += tr
			if st == "exempt" and str(c[1]).begins_with("metal"):
				totals["flat_metal"][0] += 1
				totals["flat_metal"][1] += tr
			if st == "textured":
				continue
			var key := _mat_key(m, keys)
			if key.begins_with("anon:") or key == "<null>":
				key += "@" + RegEx.create_from_string("[0-9]+").sub(str(gi.name), "#", true)
			var gk := st + "|" + key
			if not groups.has(gk):
				groups[gk] = {"status": st, "key": key, "reason": c[1], "class": (m.get_class() if m != null else "null"),
					"colour": _mat_colour(m), "surfaces": 0, "tris": 0, "nodes": {}}
			var gd: Dictionary = groups[gk]
			gd["surfaces"] = int(gd["surfaces"]) + 1
			gd["tris"] = int(gd["tris"]) + tr
			var where := _where(sc, gi)
			var nd: Dictionary = gd["nodes"]
			nd[where] = int(nd.get(where, 0)) + 1
	var rows: Array = []
	for gk: String in groups.keys():
		var gd: Dictionary = groups[gk]
		var nd: Dictionary = gd["nodes"]
		var top: Array = nd.keys()
		top.sort_custom(func(a, b): return int(nd[a]) > int(nd[b]))
		gd["nodes"] = top.slice(0, 6)
		gd["node_kinds"] = nd.size()
		rows.append(gd)
	rows.sort_custom(func(a, b): return int(a["tris"]) > int(b["tris"]))
	return {"totals": totals, "groups": rows, "hidden_untextured_surfaces": hidden_untex, "keyed_materials": keys.size()}


func _mat_key(m: Material, keys: Dictionary) -> String:
	if m == null:
		return "<null>"
	if keys.has(m.get_instance_id()):
		return "lib:" + str(keys[m.get_instance_id()])
	if m.resource_name != "":
		return "name:" + m.resource_name
	if m.has_meta("key"):
		return "meta:" + str(m.get_meta("key"))
	if m.resource_path != "":
		return "path:" + m.resource_path
	return "anon:" + m.get_class() + ":" + _mat_colour(m)


func _mat_colour(m: Material) -> String:
	if m is BaseMaterial3D:
		return (m as BaseMaterial3D).albedo_color.to_html(false)
	if m is ShaderMaterial:
		var c: Variant = (m as ShaderMaterial).get_shader_parameter("colour")
		if c is Vector3:
			return Color(c.x, c.y, c.z).to_html(false)
		if c is Color:
			return (c as Color).to_html(false)
		var sh := (m as ShaderMaterial).shader
		return sh.resource_path.get_file() if sh != null and sh.resource_path != "" else "inline-shader"
	return ""


## a stable "building kind" label: the node path relative to the scene with digits collapsed
func _where(sc: Node, n: Node) -> String:
	var p := str(sc.get_path_to(n))
	var parts := p.split("/")
	var keep: Array = []
	for i in range(mini(parts.size(), 4)):
		var s: String = parts[i]
		var r := RegEx.create_from_string("[0-9]+")
		s = r.sub(s, "#", true)
		s = s.replace("@", "")
		keep.append(s)
	return "/".join(keep)


func _print_town(t: String, r: Dictionary) -> void:
	var tt: Dictionary = r["totals"]
	print("")
	print("AUDIT  %-16s textured %5d surf %9d tri | UNTEXTURED %4d surf %9d tri | exempt %4d surf %8d tri  (%d ms, %d keyed mats)" % [
		t, tt["textured"][0], tt["textured"][1], tt["untextured"][0], tt["untextured"][1], tt["exempt"][0], tt["exempt"][1],
		int(r.get("build_ms", 0)), int(r["keyed_materials"])])
	print("  %-10s %-44s %-28s %6s %9s  %s" % ["status", "material", "reason", "surf", "tris", "where (top)"])
	for g: Dictionary in r["groups"]:
		var nodes: Array = g["nodes"]
		print("  %-10s %-44s %-28s %6d %9d  %s" % [g["status"], str(g["key"]).left(44), str(g["reason"]).left(28),
			int(g["surfaces"]), int(g["tris"]), ", ".join(nodes.slice(0, 3)).left(110)])


func _finish() -> void:
	var sum_u := 0
	var sum_ut := 0
	var sum_m := 0
	print("")
	print("SUMMARY  town             untex_surf  untex_tris  textured_surf  exempt_surf  flat_metal_surf")
	for t: String in report.keys():
		var r: Dictionary = report[t]
		if not r.has("totals"):
			continue
		var tt: Dictionary = r["totals"]
		sum_u += int(tt["untextured"][0])
		sum_ut += int(tt["untextured"][1])
		sum_m += int(tt["flat_metal"][0])
		print("SUMMARY  %-16s %10d %11d %14d %12d %16d" % [t, tt["untextured"][0], tt["untextured"][1], tt["textured"][0], tt["exempt"][0], tt["flat_metal"][0]])
	print("SUMMARY  TOTAL            %10d %11d %14s %12s %16d" % [sum_u, sum_ut, "", "", sum_m])
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
		print("wrote ", out_path)
	quit(1 if (strict and sum_u > 0) else 0)
