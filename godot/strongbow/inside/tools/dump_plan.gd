extends SceneTree
## Dumps Strongbow's pure-data plan (rooms, local & world polygons, frames, links, delve hazards) to JSON
## for the as-built bird's-eye per-level map & overlay pipeline (`asbuilt_overlays.py`).
##   godot --headless --path godot --script res://strongbow/inside/tools/dump_plan.gd -- --out=<abs>.json

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")


func _process(_d: float) -> bool:
	var out := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	if out == "":
		push_error("dump_plan: pass --out=<abs>.json")
		quit(1)
		return true
	var fr: Dictionary = SbiPlan.frames()
	var fr_out := {}
	for id: String in fr:
		var t: Transform3D = fr[id]
		fr_out[id] = [
			[t.origin.x, t.origin.y, t.origin.z],
			[t.basis.x.x, t.basis.x.z, t.basis.z.x, t.basis.z.z],
		]
	var rs_out: Array = []
	for r: Dictionary in SbiPlan.rooms():
		var lp: Array = []
		for p: Vector2 in (r["poly"] as PackedVector2Array):
			lp.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
		var wp: Array = []
		for p: Vector2 in SbiPlan.world_poly(r, fr):
			wp.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
		var ring_l: Array = []
		if r.has("ring"):
			for p: Vector2 in (r["ring"] as PackedVector2Array):
				ring_l.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
		var f: Transform3D = fr[r["zone"]]
		rs_out.append({
			"id": r["id"],
			"zone": r["zone"],
			"name": r["name"],
			"state": r.get("state", "lived"),
			"open": bool(r.get("open", false)),
			"y_local": snappedf(float(r["y"]), 0.001),
			"y": snappedf(f.origin.y + float(r["y"]), 0.001),
			"h": snappedf(float(r["h"]), 0.001),
			"area": snappedf(SbiPlan.area(r["poly"]), 0.1),
			"poly_local": lp,
			"poly": wp,
			"ring_local": ring_l,
		})
	var zones_out := {}
	for z: String in SbiPlan.ZONES:
		var sp: Dictionary = SbiPlan.ZONES[z]
		zones_out[z] = {"title": sp.get("title", z), "sub": sp.get("sub", ""), "grammar": sp.get("grammar", "")}
	var payload := {
		"name": "Strongbow Arcology Interiors",
		"scale_k": SbiPlan.K_DEFAULT,
		"frames": fr_out,
		"zones": zones_out,
		"rooms": rs_out,
		"links": SbiPlan.LINKS,
		"audit": SbiPlan.audit(),
	}
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(payload, "  "))
	f.close()
	print("SBI_PLAN written: %d rooms, %d links, %d zones -> %s" % [rs_out.size(), SbiPlan.LINKS.size(), fr_out.size(), out])
	quit(0)
	return true
