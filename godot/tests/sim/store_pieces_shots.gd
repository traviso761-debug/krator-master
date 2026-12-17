extends SceneTree
## Shot jobs for a look at a town's drawn store pieces (RECONCILE step 2, I4): from inside a store, a shop, a works and an
## open market, looking at the containers the sim counts their room on. Writes the jobs for the town's own --shot-batch.
##   godot --headless --path godot --script res://tests/sim/store_pieces_shots.gd -- --town=erewhon --out=<jobs.json> --png=<dir>
## Then (with the GPU, not headless): godot --path godot res://erewhon.tscn -- --shot-batch=<jobs.json>

var town := "erewhon"
var out := ""
var png_dir := ""
var scene: Node = null
var frames := 0
const SCENES := {"erewhon": "res://erewhon.tscn", "battered_port": "res://battered_port.tscn"}
const KINDS := ["store", "shop", "works", "serai", "market", "harbour", "harbor", "tavern"]


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.trim_prefix("--town=")
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--png="):
			png_dir = a.trim_prefix("--png=")
	scene = (load(str(SCENES[town])) as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frames += 1
	var sim: Variant = scene.get("sim")
	if sim == null or not (sim as Node).get("places") is Dictionary or ((sim as Node).get("places") as Dictionary).is_empty():
		return frames > 20000
	var places: Dictionary = (sim as Node).get("places")
	var jobs: Array = []
	var seen := {}
	for id: String in places:
		var p: Dictionary = places[id]
		var kind := str(p.get("kind", ""))
		if not kind in KINDS or seen.get(kind, 0) >= 2:
			continue
		var laid: Array = []
		for c_v: Variant in (p.get("containers", []) as Array):
			if bool((c_v as Dictionary).get("laid", (c_v as Dictionary).get("draw", false))):
				laid.append(c_v)
		if laid.size() < 2:
			continue
		seen[kind] = int(seen.get(kind, 0)) + 1
		# the pieces' middle, and an eye 4.5 m off it toward the door, at standing height above the pieces' floor
		var mid := Vector3.ZERO
		for c2_v: Variant in laid:
			var c2: Dictionary = c2_v
			mid += Vector3(float(c2["x"]), float(c2["y"]), float(c2["z"]))
		mid /= float(laid.size())
		var door: Vector2 = p["door"]
		var away := (door - Vector2(mid.x, mid.z))
		away = away.normalized() if away.length() > 0.1 else Vector2(0, 1)
		var eye := Vector3(mid.x + away.x * 4.5, mid.y + 2.2, mid.z + away.y * 4.5)
		jobs.append({"out": "%s/%s_%s_%s.png" % [png_dir, town, kind, id.replace(":", "_").replace(".", "_")], "wait": 40, "hour": 11.0,
			"eye": [eye.x, eye.y, eye.z], "at": [mid.x, mid.y + 0.4, mid.z], "hide_ui": true})
		print("%s %s (%s): %d pieces laid, eye %s" % [kind, id, str(p.get("key", "")), laid.size(), str(eye)])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(jobs, "  "))
	f.close()
	print("wrote %d jobs to %s" % [jobs.size(), out])
	return true
