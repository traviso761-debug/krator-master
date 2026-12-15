extends SceneTree
## W4 outlaw band props (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 3.1): every id of both parts is in the builder's
## manifest and registered in godot_native_props.json; its GLB loads through GLTFDocument with a textured mesh; each
## Bite_/Sip_ prop has its three stage nodes and Bite_Pos. The Goldclaws' bronze-and-bone law is asserted at build time in
## outlaw_bands_props_b.py (slot data does not survive into the GLB); here we only check their props were built.
## Registration fails until `outlaw_bands_props_native.py --register` runs once both parts are built.
##   godot --headless --path godot -s res://tests/outlaw_bands_props_test.gd

const MANIFEST := "res://tools/godot_native_garments/out/outlaw_bands_props_manifest.json"
const REGISTRY := "res://data/characters/godot_native_props.json"
const PARTS := ["res://tools/godot_native_garments/outlaw_bands_props_a.py", "res://tools/godot_native_garments/outlaw_bands_props_b.py"]
const WANT_TOTAL := 49

var fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)


## The ids from a part's `PROP_IDS: List[str] = [...]` block, in order.
func _part_ids(path: String) -> Array[String]:
	var out: Array[String] = []
	var txt := FileAccess.get_file_as_string(path)
	var at := txt.find("PROP_IDS")
	if at < 0:
		return out
	var close := txt.find("]", txt.find("[", txt.find("=", at)))
	var block := txt.substr(at, close - at)
	var re := RegEx.new()
	re.compile("\"([A-Za-z0-9_]+)\"")
	for mt: RegExMatch in re.search_all(block):
		out.append(mt.get_string(1))
	return out


func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _textured(root: Node) -> int:
	var n := 0
	for mi_n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_n as MeshInstance3D
		if mi.mesh == null:
			continue
		for si in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(si) as BaseMaterial3D
			if mat != null and mat.albedo_texture != null:
				n += 1
	return n


func _initialize() -> void:
	var ids: Array[String] = []
	for p: String in PARTS:
		var part := _part_ids(p)
		_check(part.size() > 0, "%s lists its PROP_IDS" % p)
		ids.append_array(part)
	_check(ids.size() == WANT_TOTAL, "%d ids in both parts (want %d)" % [ids.size(), WANT_TOTAL])

	var man: Variant = _json(MANIFEST)
	_check(man is Dictionary, "manifest reads: " + MANIFEST)
	var built := {}
	if man is Dictionary:
		for r: Variant in (man as Dictionary).get("props", []):
			built[str((r as Dictionary).get("id", ""))] = r
	var reg: Variant = _json(REGISTRY)
	var registered := {}
	if reg is Dictionary:
		for r: Variant in (reg as Dictionary).get("props", []):
			registered[str((r as Dictionary).get("id", ""))] = r

	var n_ok := 0
	var n_loaded := 0
	for pid: String in ids:
		var before := fails
		_check(built.has(pid), "%s: in the manifest" % pid)
		_check(registered.has(pid), "%s: registered in godot_native_props.json" % pid)
		var rec: Dictionary = registered.get(pid, built.get(pid, {}))
		var glb := "res://data/characters/" + str(rec.get("glb", "pieces/props/%s.glb" % pid))
		if not FileAccess.file_exists(glb):
			_check(false, "%s: no GLB at %s" % [pid, glb])
			continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		var err := doc.append_from_file(ProjectSettings.globalize_path(glb), st)
		_check(err == OK, "%s: GLTFDocument loads (%d)" % [pid, err])
		if err != OK:
			continue
		var scene := doc.generate_scene(st)
		n_loaded += 1
		_check(_textured(scene) > 0, "%s: a MeshInstance3D with an albedo texture" % pid)
		if pid.begins_with("Bite_") or pid.begins_with("Sip_"):
			var pre := "Bite_" if pid.begins_with("Bite_") else "Sip_"
			for i in 3:
				_check(scene.find_child("%s%d" % [pre, i], true, false) != null, "%s: stage node %s%d" % [pid, pre, i])
			_check(scene.find_child("Bite_Pos", true, false) != null, "%s: Bite_Pos marker" % pid)
			var ed: Variant = rec.get("edible", null)
			_check(ed is Dictionary and ((ed as Dictionary).get("stages", []) as Array).size() == 3, "%s: record lists 3 edible stages" % pid)
		if pid.begins_with("bdt_lf_"):
			_check(str(rec.get("band", "")) == "BF-13", "%s: a Goldclaws piece (built under the bronze-and-bone assert)" % pid)
		scene.free()
		if fails == before:
			n_ok += 1
			print("ok   ", pid)
	print("OUTLAW_BANDS_PROPS %d/%d ids whole, %d GLBs loaded; " % [n_ok, ids.size(), n_loaded], "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(1 if fails > 0 else 0)
