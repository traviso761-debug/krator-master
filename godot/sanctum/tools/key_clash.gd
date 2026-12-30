extends SceneTree
## TWO ROOMS, ONE NAME. The zones share one table of materials, and each adds its own to it by name. Two faults come of it, and no picture of a few
## zones shows either: two zones give one name to two stuffs (or one gives a name of the common table, `SPEC` in sn_mats.gd, another recipe), and the
## last one loaded wins for the whole building; or a zone draws with a name only another gives, and is bright magenta wherever that one is not loaded.
## sn_mats.gd keeps who gave what and who asked for what; the walk test's --part=reach has both lists empty (it builds the whole house, some
## minutes). This asks for the first alone, from the zones' `materials()`, in seconds:
##
##   godot --headless --path godot --script res://sanctum/tools/key_clash.gd

const Mats := preload("res://sanctum/sn_mats.gd")


## a recipe in words, so that two of them can be compared
static func say(sp: Dictionary) -> String:
	if sp.has("mat"):
		var m: Material = sp["mat"]
		if not m is ShaderMaterial:
			return m.get_class()
		var s := PackedStringArray([(m as ShaderMaterial).shader.resource_path.get_file()])
		for u: Dictionary in (m as ShaderMaterial).shader.get_shader_uniform_list():
			var v: Variant = (m as ShaderMaterial).get_shader_parameter(u["name"])
			if v != null and not v is Texture:
				s.append("%s=%s" % [u["name"], str(v)])
		return ", ".join(s)
	return JSON.stringify(sp, "", true)


## one name, two recipes: who gives which. (`own`: a house that gives the common names stuffs of its own first, for all its zones: that is its common table then)
static func clashes(mats: Object, own := false) -> Array:
	var out: Array = []
	var gave: Dictionary = mats.get("gave")
	for k: String in gave:
		var kinds := {}      # recipe -> who gives it
		for id: String in gave[k]:
			var t := say(gave[k][id])
			kinds[t] = str(kinds.get(t, "")) + " " + (id if id != "" else "(common)")
		if Mats.SPEC.has(k) and not (own and (gave[k] as Dictionary).has("")):
			var t := say(Mats.SPEC[k])
			kinds[t] = str(kinds.get(t, "")) + " (the common table)"
		if kinds.size() > 1:
			out.append("%s:%s" % [k, "".join(kinds.keys().map(func(t: String) -> String: return "\n     %s: %s" % [kinds[t], t.left(220)]))])
	return out


## a zone draws with what only another gives, or nobody
static func borrowed(mats: Object) -> Array:
	var out: Array = []
	var gave: Dictionary = mats.get("gave")
	var asked: Dictionary = mats.get("asked")
	for k: String in asked:
		if Mats.SPEC.has(k):
			continue
		var by: Dictionary = gave.get(k, {})
		for id: String in asked[k]:
			if not by.has(id) and not by.has(""):
				out.append("%s draws with \"%s\", which %s gives" % [id, k, ", ".join(by.keys()) if not by.is_empty() else "nobody"])
	return out


func _initialize() -> void:
	var host: Dictionary = (load("res://sanctum.gd") as Script).get_script_constant_map()
	var mats: Object = Mats.new()
	mats.call("common")
	for id: String in host["ORDER"]:
		mats.set("who", id)
		(load((host["BUILDERS"] as Dictionary)[id]) as Script).call("materials", mats)
	var got := clashes(mats)
	for t: String in got:
		print("CLASH " + t)
	print("%d names given, %d in the common table; %d clashes" % [(mats.get("gave") as Dictionary).size(), Mats.SPEC.size(), got.size()])
	quit()
