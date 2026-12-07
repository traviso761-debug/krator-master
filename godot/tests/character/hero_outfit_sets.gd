extends SceneTree
## Every hero preset's outfit as the figure resolves it (PlayerAvatar.build_kchar_record, KChar.parts): its body and
## the parts drawn, each with the base-skin triangles it hides, written as JSON for the outfit geometry audit
## (core/charactermodels/tools/outfit_audit.py --sets). The built-in presets (the three Wayfarers and every
## Recruitable PC), the yard's Bus Wizard among them; --store adds the saved store's copies (user://character_presets.json).
##   <godot> --headless --path godot -s res://tests/character/hero_outfit_sets.gd -- --out=<file.json> [--store]
## then
##   python core/charactermodels/tools/outfit_audit.py --sets <file.json> --out <dir>

const PlayerAvatar := preload("res://krator/player_avatar.gd")


func _initialize() -> void:
	var out := ""
	var store := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a == "--store":
			store = true
	if out == "":
		out = ProjectSettings.globalize_path("user://hero_outfit_sets.json")
	var presets: Array = []
	presets.append_array(PlayerAvatar.make_default_presets())
	if store:
		for p_v: Variant in PlayerAvatar.get_presets():
			var p: Dictionary = (p_v as Dictionary).duplicate(true)
			p["id"] = "store:" + str(p.get("id", ""))
			presets.append(p)
	var sets: Array = []
	for p_v: Variant in presets:
		var p: Dictionary = p_v
		var body := "mpfb_female" if str(p.get("gender", "male")) == "female" else "mpfb_male"
		var kit := PlayerAvatar.get_kit_dict(body)
		var rec := PlayerAvatar.build_kchar_record(p, kit)
		var parts: Array = []
		for pt_v: Variant in KChar.parts(rec, kit):
			var pt: Dictionary = pt_v
			var it: Dictionary = {}
			for x_v: Variant in kit.get("items", []):
				if "pieces/%s.glb" % str(pt["key"]) == str((x_v as Dictionary).get("glb", "")):
					it = x_v
					break
			parts.append({"key": str(pt["key"]), "role": str(pt["role"]), "slot": str(pt["slot"]), "item": str(it.get("id", "")),
				"hide": it.get("hide"), "hide_parts": it.get("hide_parts", [])})
		sets.append({"name": "%s (%s)" % [str(p.get("id", "")), str(p.get("name", ""))], "body": body, "culture": str(p.get("culture", "")),
			"mods": rec.get("mods", []), "parts": parts})
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({"sets": sets}, "\t"))
	f.close()
	print("HERO_SETS %d -> %s" % [sets.size(), out])
	quit(0)
