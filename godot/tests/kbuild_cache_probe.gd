extends SceneTree
## A PROBE (not a test): reads a build-cache entry and reports where a value is null that names a material, a texture or a
## mesh, so a resource that failed to read back is found by its path. Usage: -s res://tests/kbuild_cache_probe.gd -- <file.res> [mode]

var nulls: Array = []
var seen := {}
var mats := 0
var kinds := {}
var shaders := {}


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var mode := ResourceLoader.CACHE_MODE_IGNORE if a.size() < 2 else int(a[1])
	var r: Resource = ResourceLoader.load(a[0], "", mode)
	if r == null:
		print("PROBE: not read")
		quit(1)
		return
	_walk(r.get_meta("d"), "d", 0)
	print("PROBE: %d shader materials, %d null slots" % [mats, nulls.size()])
	for n: String in nulls.filter(func(s: String) -> bool: return not s.contains("sampler") and not s.contains("surface")).slice(0, 40):
		print("  null: ", n)
	print("PROBE kinds: ", kinds)
	print("PROBE shaders: ", shaders)
	quit(0)


func _walk(v: Variant, path: String, depth: int) -> void:
	if depth > 12:
		return
	match typeof(v):
		TYPE_DICTIONARY:
			for k: Variant in (v as Dictionary).keys():
				var val: Variant = (v as Dictionary)[k]
				if val == null:
					nulls.append(path + "." + str(k))
				_walk(val, path + "." + str(k), depth + 1)
		TYPE_ARRAY:
			var i := 0
			for e: Variant in v:
				if e == null:
					nulls.append("%s[%d] null" % [path, i])
				_walk(e, "%s[%d]" % [path, i], depth + 1)
				i += 1
		TYPE_OBJECT:
			var o: Object = v
			if o == null or seen.has(o.get_instance_id()):
				return
			seen[o.get_instance_id()] = true
			if o is ShaderMaterial:
				mats += 1
				var shp := (o as ShaderMaterial).shader
				var sk := "null" if shp == null else "%s (%s)" % [shp.resource_path if shp.resource_path != "" else "<embedded>",
					"FOLIAGE" if shp == KratorBiome.FOLIAGE else ("BARK" if shp == KratorBiome.BARK else "other")]
				shaders[sk] = int(shaders.get(sk, 0)) + 1
				var sm := o as ShaderMaterial
				if sm.shader == null:
					nulls.append(path + " (shader null)")
				elif sm.shader != null:
					for u: Dictionary in sm.shader.get_shader_uniform_list():
						var hint := int(u.get("hint", 0))
						var t := int(u.get("type", 0))
						if t == TYPE_OBJECT and sm.get_shader_parameter(u["name"]) == null:
							nulls.append("%s.%s (sampler unset, hint %d)" % [path, u["name"], hint])
			if o is Mesh:
				var m := o as Mesh
				for s in m.get_surface_count():
					var sm2: Material = m.surface_get_material(s)
					if sm2 == null:
						nulls.append("%s surface %d material" % [path, s])
					else:
						_walk(sm2, "%s/surf%d" % [path, s], depth + 1)
			if o is Material and (o as Material).next_pass != null:
				_walk((o as Material).next_pass, path + "/next", depth + 1)
			if o is ShaderMaterial and (o as ShaderMaterial).shader != null:
				for u2: Dictionary in (o as ShaderMaterial).shader.get_shader_uniform_list():
					var pv: Variant = (o as ShaderMaterial).get_shader_parameter(u2["name"])
					if pv is Object:
						_walk(pv, path + "/" + str(u2["name"]), depth + 1)
			for pr: Dictionary in o.get_property_list():
				if (int(pr["usage"]) & PROPERTY_USAGE_STORAGE) != 0 and int(pr["type"]) == TYPE_OBJECT:
					var pv2: Variant = o.get(pr["name"])
					if pv2 == null:
						var kk := "%s.%s" % [o.get_class(), pr["name"]]
						kinds[kk] = int(kinds.get(kk, 0)) + 1
					else:
						_walk(pv2, path + ":" + str(pr["name"]), depth + 1)
			for mk: StringName in o.get_meta_list():
				_walk(o.get_meta(mk), path + "@" + str(mk), depth + 1)
