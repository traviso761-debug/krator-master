extends SceneTree
## Every thing one can use, read, look at, sit on or take in the citadel, as the builders have put it there: for whoever writes its words (cd_words.gd), and for the
## test that each has some. -- <file.json> [<zone> ...]
const Zone := preload("res://citadel/cd_zone.gd")
const Plan := preload("res://citadel/cd_plan.gd")
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var a := OS.get_cmdline_user_args()
	var ids: Array = a.slice(1)
	if ids.is_empty():
		ids = (load("res://citadel.gd") as GDScript).get_script_constant_map()["ORDER"]
	var out := {}
	for id: String in ids:
		var path := "res://citadel/cd_z_%s.gd" % id
		if not ResourceLoader.exists(path):
			continue
		var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
		var z: Node3D = Zone.new()
		z.call("setup", id, Plan.frame(id), mats, null, 1)
		root.add_child(z)
		(load(path) as GDScript).call("build", z)
		var f: Transform3D = z.transform
		var th: Array = []
		for t: Dictionary in z.get("things"):
			var p: Vector3 = t["p"]
			var w: Vector3 = f * p
			th.append({"id": t["id"], "kind": t.get("kind", ""), "p": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)], "w": [snappedf(w.x, 0.1), snappedf(w.y, 0.1), snappedf(w.z, 0.1)], "reach": t.get("reach", 0.0), "act": t.has("act"), "rides": t.has("rides")})
		var us: Array = []
		for u: Dictionary in z.get("uses"):
			var p: Vector3 = u["p"]
			us.append({"prompt": str(u.get("prompt", "")), "sub": str(u.get("sub", "")), "p": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)], "reach": u.get("reach", 0.0)})
		out[id] = {"things": th, "uses": us}
		print(id, " things ", th.size(), " uses ", us.size())
		root.remove_child(z)
		z.free()
	var fl := FileAccess.open(a[0], FileAccess.WRITE)
	fl.store_string(JSON.stringify(out))
	fl.close()
	return true
