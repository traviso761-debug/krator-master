extends SceneTree
## the Sanctum's plan as JSON for tools/draw_plan.py: rooms, links, outlines, the Throat's stair, and every zone's frame ([origin], [xx, xz, zx, zz])
##   godot --headless --path godot --script res://sanctum/tools/dump_plan.gd -- --out=<abs>.json


func _process(_d: float) -> bool:
	var out := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var plan: GDScript = load("res://sanctum/sn_plan.gd")
	var d: Dictionary = plan.call("dump")
	var fr := {}
	var frames: Dictionary = plan.call("frames")
	for id: String in frames:
		var t: Transform3D = frames[id]
		fr[id] = [[t.origin.x, t.origin.y, t.origin.z], [t.basis.x.x, t.basis.x.z, t.basis.z.x, t.basis.z.z]]
	d["frames"] = fr
	d["climb"] = (load("res://sanctum/sn_z_throat.gd") as GDScript).call("climb")      # (floor_maps.py cuts the Throat along its stair)
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	print("plan written: %d rooms, %d zones" % [(d["rooms"] as Array).size(), fr.size()])
	return true
