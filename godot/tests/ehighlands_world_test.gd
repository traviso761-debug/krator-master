extends SceneTree
## Headless integration & hygiene test for the Eastern Highlands open-world polygon (`res://ehighlands.tscn`).
##   & <godot> --headless --path godot --script res://tests/ehighlands_world_test.gd

const KratorGalleryNav := preload("res://krator/gallery_nav.gd")

const REQUIRED := [
	"res://ehighlands_map.tscn",
	"res://shaders/ehighlands_ground.gdshader",
	"res://data/ehighlands-world/meta.json",
	"res://data/ehighlands-world/height.png",
	"res://data/ehighlands-world/wlevel.png",
	"res://data/ehighlands-world/water.png",
	"res://data/ehighlands-world/inside.png",
	"res://data/ehighlands-world/temp.png",
	"res://data/ehighlands-world/rain.png",
	"res://data/ehighlands-world/ehighlands_sim.json",
	"res://data/ground_layers/ehighlands/layers.json",
]

const EXPECTED_GALLERY_IDS := [
	"native:ehighlands",
	"native:guari",
	"native:tiguantin-viejo",
	"native:qoripata",
	"native:umapampa",
	"native:kallpamarca",
	"native:chakipunku",
	"native:airuna",
	"native:furtxa",
	"native:samarfera",
	"native:nurzkeita",
	"native:uintarfera",
]

var scene: Node3D
var frame := 0
var passes := 0
var fails := 0


func ok(name: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  %s%s" % [name, ("  (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("FAIL  %s%s" % [name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	var missing: Array = []
	for p: String in REQUIRED:
		if not FileAccess.file_exists(p):
			missing.append(p)
	ok("Eastern Highlands world data, shader & scene present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://ehighlands_map.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _audit_tree(n: Node, counts: Dictionary) -> void:
	if n is Label3D:
		counts["labels"] = int(counts["labels"]) + 1
	if n is CollisionShape3D:
		var cs := n as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			counts["concave"] = int(counts["concave"]) + 1
		elif cs.shape is HeightMapShape3D:
			counts["heightmap"] = int(counts["heightmap"]) + 1
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var check_mat := func(m: Material, where: String):
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and sm.metallic < 0.5 and sm.albedo_texture == null:
					(counts["untex"] as Array).append("%s (%s)" % [mi.name, where])
		if mi.material_override != null:
			check_mat.call(mi.material_override, "override")
		elif mi.mesh != null:
			for si in range(mi.mesh.get_surface_count()):
				check_mat.call(mi.mesh.surface_get_material(si), "surf%d" % si)
	for ch in n.get_children():
		_audit_tree(ch, counts)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame != 4:
		return false

	var net = scene.get("network")
	var terrain = scene.get("terrain")
	ok("Terrain MeshInstance3D built with ground layers shader",
		terrain is MeshInstance3D and (terrain as MeshInstance3D).mesh != null and (terrain as MeshInstance3D).material_override is ShaderMaterial,
		str(scene.get("_nx")) + "x" + str(scene.get("_nz")))

	var counts := {"labels": 0, "concave": 0, "heightmap": 0, "untex": []}
	_audit_tree(scene, counts)
	ok("Zero Label3D nodes in Eastern Highlands open-world tree", int(counts["labels"]) == 0, "found=%d" % int(counts["labels"]))
	ok("HeightMapShape3D terrain collider & 0 ConcavePolygonShape3D",
		int(counts["heightmap"]) >= 1 and int(counts["concave"]) == 0,
		"heightmap=%d concave=%d" % [int(counts["heightmap"]), int(counts["concave"])])
	ok("Zero untextured opaque non-metal StandardMaterial3D surfaces",
		(counts["untex"] as Array).is_empty(),
		", ".join(counts["untex"]))

	ok("All 26 MR-0 Megaliths & 3 MR-0 Eye-Stones instantiated via KMegalith",
		net != null and int(net.megalith_count) == 26 and int(net.eye_stone_count) == 3,
		"megaliths=%s eye_stones=%s" % [str(net.megalith_count if net else -1), str(net.eye_stone_count if net else -1)])
	if net == null:
		ok("Network instantiated", false, "null")
		quit(1)
		return true
	ok("Ancient highways, 17+ trail pieces & 15+ stone apacheta cairns built",
		net != null and int(net.highway_count) > 0 and int(net.trail_piece_count) >= 17 and int(net.apacheta_count) >= 15,
		"highways=%d trail_pieces=%d apachetas=%d" % [int(net.highway_count), int(net.trail_piece_count), int(net.apacheta_count)])
	ok("LEY-1/2/3 chords & 15 MR-0 spurs built & toggleable",
		net != null and int(net.ley_count) == 3 and int(net.spur_count) == 15,
		"leys=%d spurs=%d" % [int(net.ley_count), int(net.spur_count)])

	if net != null:
		net.call("set_ley_visible", true)
		var vis_on: bool = net.leys_root.visible
		net.call("set_ley_visible", false)
		var vis_off: bool = not net.leys_root.visible
		net.call("set_highways_visible", false)
		var hw_off: bool = not net.highways_root.visible
		net.call("set_highways_visible", true)
		net.call("set_trails_visible", false)
		var tr_off: bool = not net.trails_root.visible
		net.call("set_trails_visible", true)
		ok("Layer toggles (highways R, trails T, leys L) switch visibility", vis_on and vis_off and hw_off and tr_off)

	var moved := false
	if net != null and int(net.caravan_count) >= 15 and (net._caravans as Array).size() > 0:
		var p_before: Vector3 = (net._caravans[0] as Dictionary).get("pos", Vector3.ZERO)
		net.call("step_caravans", 1.5)
		var p_after: Vector3 = (net._caravans[0] as Dictionary).get("pos", Vector3.ZERO)
		moved = p_before.distance_to(p_after) > 1.0
	ok("Regional caravans spawned (>= 15) & advance on step_caravans(1.5)",
		net != null and int(net.caravan_count) >= 15 and moved,
		"caravans=%d moved=%s" % [int(net.caravan_count if net else 0), str(moved)])

	scene.call("_set_walk_mode", true)
	var wpos: Vector3 = scene.get("walker_pos")
	var gh: float = float(scene.call("height_at", wpos.x, wpos.z))
	ok("Walker snaps cleanly onto terrain surface", absf(wpos.y - gh) < 0.5, "diff=%.3f m" % absf(wpos.y - gh))

	# Registry & Home Screen checks
	var nav_entries := KratorGalleryNav.discover_entries()
	var missing_nav: Array = []
	for eid in EXPECTED_GALLERY_IDS:
		var e := KratorGalleryNav.find_entry(eid, nav_entries)
		if e.is_empty() or not bool(e.get("exists", false)):
			missing_nav.append(eid)
	ok("KratorGalleryNav registers native:ehighlands & all 11 Eastern Highlands settlements",
		missing_nav.is_empty(), ", ".join(missing_nav))

	var hf := FileAccess.open("res://data/home/home.json", FileAccess.READ)
	var home_txt := hf.get_as_text() if hf != null else ""
	if hf != null:
		hf.close()
	var home_doc = JSON.parse_string(home_txt)
	var missing_home: Array = []
	for eid in EXPECTED_GALLERY_IDS:
		if not home_txt.contains('"' + eid + '"'):
			missing_home.append(eid)
	ok("home.json valid JSON and contains native:ehighlands & all 11 settlements",
		home_doc is Dictionary and missing_home.is_empty(), ", ".join(missing_home))

	print("ehighlands_world_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
