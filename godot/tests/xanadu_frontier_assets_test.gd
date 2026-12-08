extends SceneTree
## ASSETS-NEEDED A+B (2026-12-07): every new station builds from its .glb with its pivots and colliders, the props kit
## holds both roots, and the pack-glyptodont gets its own m2m walk / idle_graze from fauna_clips.
##   godot --headless --path godot -s res://tests/xanadu_frontier_assets_test.gd

const STATIONS := {
	"strongbow_nock_balloon_rig": 2, "qiblai_oilfield_pump_and_still": 2, "lightwall_moonglass_kiln": 2,
	"frontier_barricade_toll_gate": 3, "gihon_opal_barge_wharf_crane": 2, "lightwall_lapidary_wheel": 3,
}

var fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)
	else:
		print("ok   ", msg)


func _initialize() -> void:
	for sid_v: Variant in STATIONS.keys():
		var sid := str(sid_v)
		var rig: Node3D = KratorHeroStationRig.make(sid)
		root.add_child(rig)
		var n_piv := 0
		for c: Node in rig.find_children("Pivot_*", "Node3D", true, false):
			n_piv += 1
		_check(n_piv >= int(STATIONS[sid]), "%s: %d pivots (want %d)" % [sid, n_piv, int(STATIONS[sid])])
		var shapes := rig.find_children("*", "CollisionShape3D", true, false).size()
		_check(shapes >= 1, "%s: %d collision shapes" % [sid, shapes])
		var pivs: Array = rig.get("_pivots") as Array
		_check(pivs.size() == n_piv, "%s: rig drives %d of %d pivots" % [sid, pivs.size(), n_piv])
		rig.queue_free()
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	_check(doc.append_from_file("res://data/props/world/xanadu_frontier_props_kit.glb", st) == OK, "props kit loads")
	var kit := doc.generate_scene(st)
	for nm: String in ["Gihon_MintQudCountingTrays", "Marches_MatchlockArmoryRack"]:
		_check(kit.find_child(nm, true, false) != null, "kit root " + nm)
	kit.free()
	var sp := KratorCaravanSpawner.new()
	root.add_child(sp)
	var f: Dictionary = sp.spawn_fauna("pack-glyptodont")
	_check(not f.is_empty(), "pack-glyptodont spawns")
	if not f.is_empty():
		var ap := f["anim_player"] as AnimationPlayer
		for clip: String in ["m2m/walk", "m2m/trot", "m2m/idle", "m2m/idle_graze", "m2m/halt_kneel"]:
			_check(ap != null and ap.has_animation(clip), "glyptodont has " + clip)
		_check(str(f["move_clip"]) == "m2m/walk" and str(f["idle_clip"]) == "m2m/idle_graze", "glyptodont moves on its own gait (%s / %s)" % [f["move_clip"], f["idle_clip"]])
		(f["root"] as Node).free()
	sp.queue_free()
	for p: String in ["res://strongbow/sb_arcology.gd", "res://qiblai/qb_city.gd", "res://lightwall/lw_town.gd", "res://gihon/gh_city.gd", "res://xanadu_march_post.gd"]:
		_check(load(p) != null, "parses " + p)
	print("XANADU_FRONTIER_ASSETS ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(1 if fails > 0 else 0)
