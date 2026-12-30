extends SceneTree
## Open-World East Coil Lizardman Towns Mount Test (`tuatara` `szv27b2reu` & `komodo` `spnqhezhiw`
## on `res://xanadu_open.tscn --drawn`):
##   godot --headless --path godot --script res://tests/xanadu_lizard_towns_mount_test.gd -- --drawn --no-grass --no-flora
## Verifies paired positive & negative open-world mounting, `0` massing / `0` trimesh volumetric colliders,
## Komodo's northern Eastern Terminal Sea cove (`xd.komodo.eastern_sea`) & paddled reed-barge fleet vs
## Tuatara's dry volcanic savanna (`0` vessels), flora keep-out, and full embodied `LzTownSim` (`KTown*`,
## `KMoney` `coil_tally`, `KBeast` `rift-pack-hexapod` trains, non-ferrous `metal: 1`).

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  %s%s" % [label, ("  (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("FAIL  %s%s" % [label, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var region: RefCounted = scene.get("region")
	var anchor: Node3D = scene.get("anchor")
	var tm: RefCounted = scene.get("tuatara_mount")
	var km: RefCounted = scene.get("komodo_mount")

	ok("xanadu_open mounts both tuatara_mount and komodo_mount on --drawn",
		region != null and tm != null and km != null)
	if region == null or tm == null or km == null:
		quit(1)
		return true

	# Verify canonical East Coil separation (> 8 km apart on drawn sphere)
	var t_sc: Vector2 = tm.get("seat_sc")
	var k_sc: Vector2 = km.get("seat_sc")
	var sep_m := t_sc.distance_to(k_sc)
	ok("Tuatara and Komodo sit > 8 km apart at their canonical East Coil drawn pins",
		sep_m > 8000.0 and sep_m < 14000.0, "sep=%.1f m" % sep_m)

	# Verify Komodo's northern Eastern Terminal Sea cove exists while Tuatara's savanna has no sea cove
	var komodo_lake: Dictionary = region.call("lake_at", k_sc.x, k_sc.y - 360.0)
	var tuatara_lake: Dictionary = region.call("lake_at", t_sc.x, t_sc.y - 360.0)
	ok("Komodo northern shore sits on Eastern Terminal Sea water while Tuatara is dry savanna (paired negative)",
		not komodo_lake.is_empty() and tuatara_lake.is_empty(),
		"komodo_lake=%s tuatara_lake=%s" % [str(komodo_lake.get("id", "")), str(tuatara_lake)])

	for pair: Array in [["tuatara", tm, 0], ["komodo", km, 3]]:
		var key: String = pair[0]
		var m: RefCounted = pair[1]
		var want_vessels: int = pair[2]
		var sc: Vector2 = m.get("seat_sc")
		scene.call("jump_to", sc.x, sc.y + 40.0, 40.0)
		m.call("mount_now")
		var nd: Node3D = m.get("node")
		var st: Dictionary = m.get("stats")
		ok("%s built all spiral lots with 0 massing and 0 trimesh colliders" % key,
			nd != null and int(st.get("lots_placed", 0)) >= 130 and int(st.get("massing_lots", -1)) == 0 and int(st.get("trimesh", -1)) == 0,
			str(st))
		ok("%s vessels count matches geography (%d expected)" % [key, want_vessels],
			int(st.get("vessels", -1)) == want_vessels, "vessels=%s" % str(st.get("vessels", -1)))

		var fake_obj := RefCounted.new()
		var gds := GDScript.new()
		gds.source_code = "extends RefCounted\nvar trail_bins := {}\n"
		gds.reload()
		fake_obj.set_script(gds)
		m.call("keep_plants", fake_obj)
		var tb: Dictionary = fake_obj.get("trail_bins")
		var bin_in := tb.has(Vector2i(floori(sc.x / 4.0), floori(sc.y / 4.0)))
		var bin_out := tb.has(Vector2i(floori((sc.x + 1200.0) / 4.0), floori((sc.y + 1200.0) / 4.0)))
		ok("%s keep_plants blocks inside spiral & negative allows 1.7 km outside" % key,
			tb.size() > 30000 and bin_in and not bin_out, "bins=%d" % tb.size())

		var s: Node3D = m.get("sim")
		m.call("tick", 0.25, 30.0, 10.5, anchor.global_transform * (m.get("xf") as Transform3D) * Vector3(0.0, float(m.get("seat_y")) + 5.0, 40.0))
		var kmoney: RefCounted = s.get("kmoney") if s != null else null
		var lr: Dictionary = s.call("get_ledger_report") if s != null else {}
		var ma: Array = (kmoney.call("check") as Array) if kmoney != null else ["no_kmoney"]
		var ar: Dictionary = s.call("get_autarky_report") if s != null else {}
		ok("%s LzTownSim mounted with >= 300 lizardmen citizens, coil_tally KMoney & balanced non-ferrous ledger" % key,
			s != null and (s.get("citizens") as Array).size() >= 300 and bool(lr.get("ok", false)) and ma.is_empty() and int(ar.get("ferrous_outside_plunder", 1)) == 0,
			"cits=%d ledger_ok=%s money_bad=%s" % [(s.get("citizens") as Array).size() if s != null else 0, str(lr.get("ok", false)), str(ma)])

		# Verify drop_r puts people to sleep without freeing sim books
		var c_g: Vector3 = anchor.global_transform * (m.get("xf") as Transform3D) * (m.get("centre_local") as Vector3)
		var drop_r := float(m.get("drop_r"))
		m.call("update", c_g + Vector3(drop_r + 1200.0, 0.0, 0.0))
		var ppl: Node3D = m.get("people")
		ok("%s drops geometry past drop_r (%.0f m) while preserving sleeping sim state" % [key, drop_r],
			m.get("node") == null and ppl != null and not ppl.visible, str(m.get("stats")))

	scene.free()
	print("xanadu_lizard_towns_mount_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
