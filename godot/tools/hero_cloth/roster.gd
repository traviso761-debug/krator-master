extends SceneTree
# The builds of the recruitable player characters (krator/player_avatar.gd RECRUITABLE_PC_SPECS), as the game draws them, for regrade.py:
#   python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tools/hero_cloth/roster.gd -- --out=<list.json> [--missing]
# and then  regrade.py ... <list.json> --jobs 4.  --missing: only those with no folds of their own yet.

const PA := preload("res://krator/player_avatar.gd")
const Fit := preload("res://krator/hero/hero_fit.gd")


# one character's record as the game keeps it; {} when there is none by that id
static func record(id: String) -> Dictionary:
	for p: Dictionary in PA.make_recruitable_pc_presets():
		if p["id"] == id:
			return PA.build_kchar_record(p, PA.get_kit_dict("mpfb_female" if String(p["gender"]) == "female" else "mpfb_male"))
	return {}


static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for p: Dictionary in PA.make_recruitable_pc_presets():
		out.append(p["id"])
	return out


func _initialize() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	var recs: Array = []
	for id in ids():
		var r := record(id)
		var f: String = Fit.file_of(Fit.name_of(r))
		var has := FileAccess.file_exists(f)
		print("%-30s %s %s" % [id, f.get_file(), "" if has else "none yet"])
		if not (has and OS.get_cmdline_user_args().has("--missing")):
			recs.append({"body": r["body"], "morph": r["morph"], "ancestry": r["ancestry"]})
	if out != "":
		var w := FileAccess.open(out, FileAccess.WRITE)
		w.store_string(JSON.stringify(recs, " "))
		w.close()
		print("%d builds written to %s" % [recs.size(), out])
	quit(0)
