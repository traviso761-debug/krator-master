# Headless check of the ten Ancient sites (`res://ancient_sites.tscn`; openworld/PLAN-ANCIENT-SITES-10.md), drawn from their
# core/delve records (`res://data/delve/world_sites.json`) by `krator/delve/kdelve_site.gd` and its set pieces.
# Run headless (in a lane):
#   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/ancient_sites_test.gd
# Every site in the export is drawn; every inside cell is a room; every link that is not open air has its opening drawn on each
# room it reaches; an open opening can be walked through (nothing solid at its middle, a metre up) and a shut one cannot; the
# middle of every passage is clear; every guardian resolves to its Mechs-kit walker and stands on what is drawn under it; every
# find is laid as crates. Negative pairs: a shut door blocks where an open one passes; a guardian whose key the Mechs kit lacks
# is reported missing; a room with no links has no gap in its walls; an unknown scanned rock gives nothing. The scanned rocks
# (Poly Haven, krator/rocks/kph_rocks.gd) stand on the ground and none is strewn in a room.
extends SceneTree

const KDelveSite := preload("res://krator/delve/kdelve_site.gd")
const KDelveSpecials := preload("res://krator/delve/kdelve_world_specials.gd")
const KPH := preload("res://krator/rocks/kph_rocks.gd")
const Scene := preload("res://ancient_sites.gd")

var fails := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _solid_at(space: PhysicsDirectSpaceState3D, p: Vector3) -> bool:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = p
	q.collide_with_bodies = true
	return not space.intersect_point(q, 4).is_empty()


func _down_hit(space: PhysicsDirectSpaceState3D, p: Vector3, depth: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.6, 0), p - Vector3(0, depth, 0))
	var h := space.intersect_ray(q)
	return INF if h.is_empty() else (p.y - float((h["position"] as Vector3).y))


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var doc: Variant = KData.read_json("res://data/delve/world_sites.json")
	var sites: Array = (doc as Dictionary).get("sites", []) if doc is Dictionary else []
	ok("export carries ten sites", sites.size() == 10, str(sites.size()))
	ok("export format", doc is Dictionary and str((doc as Dictionary).get("format", "")) == "krator-delve-set")
	var stage := Node3D.new()
	root.add_child(stage)
	var ground := StaticBody3D.new()
	var gs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(4000, 1, 4000)
	gs.shape = gb
	gs.position = Vector3(0, -0.5, 0)
	ground.add_child(gs)
	stage.add_child(ground)
	var loader := KratorVehiclesLoader.new()
	loader.load_textures = false
	loader.bevel = false
	var only := {}
	for r_v: Variant in sites:
		for g_v: Variant in ((r_v as Dictionary).get("guardians", []) as Array):
			only["mechs:%s#%d" % [str((g_v as Dictionary)["key"]), int((g_v as Dictionary).get("variant", 0))]] = true
			only["mechs:%s#0" % str((g_v as Dictionary)["key"])] = true
	loader.only_protos = only
	var drawn := {}
	var i := 0
	for id: String in Scene.ORDER:
		var rec: Dictionary = {}
		for r_v: Variant in sites:
			if str((r_v as Dictionary)["id"]) == id:
				rec = r_v
		if rec.is_empty():
			ok("site %s in the export" % id, false)
			i += 1
			continue
		var S := KDelveSite.new(rec, Scene.site_origin(i))
		S.build(stage, {}, loader, KDelveSpecials.new())
		drawn[id] = S
		i += 1
	ok("ten sites drawn", drawn.size() == 10, str(drawn.size()))
	# the negative site: one room, no links; and a guardian the kit does not have
	var neg := {"id": "neg", "danger": 0.0, "cells": [{"id": "box", "kind": "room", "at": [0, 0, 0], "size": [10, 4, 10], "inside": true, "light": "dark"}],
		"links": [], "hazards": [], "finds": [], "guardians": [{"id": "ng", "key": "an_nonesuch", "cell": "box"}]}
	var N := KDelveSite.new(neg, Vector3(0, 0, 3000))
	N.build(stage, {}, loader, null)
	await physics_frame
	await physics_frame
	var space := root.world_3d.direct_space_state

	var tot := {"rooms": 0, "open_ok": 0, "open": 0, "shut_ok": 0, "shut": 0, "pass_ok": 0, "pass": 0, "g": 0, "g_ok": 0, "g_float": 0, "finds": 0, "crates": 0}
	for id: String in drawn.keys():
		var S: KDelveSite = drawn[id]
		var rec: Dictionary = S.site
		# rooms: every inside cell the specials did not take
		var inside := 0
		for c_v: Variant in (rec["cells"] as Array):
			if bool((c_v as Dictionary).get("inside", false)) and not S.skip_cells.has(str((c_v as Dictionary)["id"])):
				inside += 1
		ok("%s every inside cell is a room" % id, S.rooms.size() == inside, "%d of %d" % [S.rooms.size(), inside])
		tot["rooms"] = int(tot["rooms"]) + S.rooms.size()
		# openings: each non-open-air link has one on each room it reaches (or one on the edge, outside to outside)
		var li := 0
		var missing: Array = []
		for l_v: Variant in (rec["links"] as Array):
			li += 1
			var L: Dictionary = l_v
			var kind := str((L["opening"] as Dictionary).get("kind", "")) if L.get("opening") is Dictionary else ""
			if kind == "open-air":
				continue
			var want := (1 if S.rooms.has(str(L["a"])) else 0) + (1 if S.rooms.has(str(L["b"])) else 0)
			want = maxi(want, 1)
			var got := 0
			for o_v: Variant in S.openings:
				if int((o_v as Dictionary)["link"]) == li:
					got += 1
			if got != want:
				missing.append("%s-%s" % [L["a"], L["b"]])
		ok("%s every link has its openings" % id, missing.is_empty(), ", ".join(missing))
		# walk-through: open openings clear at their middle a metre up, shut doors solid
		for o_v: Variant in S.openings:
			var o: Dictionary = o_v
			if bool(o.get("outside", false)):
				continue
			var n: Vector2 = o["n"]
			var p: Vector3 = (o["p"] as Vector3) + Vector3(0, 1.0, 0)
			var kind2 := str(o["kind"])
			var st := str(o["state"])
			if kind2 in ["breach", "ladder"] or (st == "open" and kind2 in ["door", "hatch", "shutter", "grille", "gate", "blast-door", "pressure-door"]):
				tot["open"] = int(tot["open"]) + 1
				# the breach's rubble lies on the sill: test above it
				var pp := p + Vector3(0, 0.6 if kind2 == "breach" else 0.0, 0) + Vector3(n.x, 0, n.y) * (0.9 if kind2 == "door" or kind2 == "hatch" else 0.0) * 0.0
				if kind2 == "door" or kind2 == "hatch":
					# an open leaf swings out into the opening's half on the far side: test a hand in from it
					pp += Vector3(n.y, 0, -n.x) * 0.25
				if not _solid_at(space, pp):
					tot["open_ok"] = int(tot["open_ok"]) + 1
				else:
					print("  blocked: %s %s %s at %s" % [id, o["cell"], kind2, pp])
			elif st == "shut" and kind2 in ["door", "blast-door", "pressure-door", "hatch"]:
				tot["shut"] = int(tot["shut"]) + 1
				if _solid_at(space, p):
					tot["shut_ok"] = int(tot["shut_ok"]) + 1
		# passages: clear in the middle of each leg, a metre over its floor
		for P_v: Variant in S.passages:
			var pts: Array = (P_v as Dictionary)["pts"]
			for k in range(pts.size() - 1):
				var m: Vector3 = ((pts[k] as Vector3) + (pts[k + 1] as Vector3)) * 0.5 + Vector3(0, 1.1, 0)
				if ((pts[k] as Vector3) - (pts[k + 1] as Vector3)).length() < 1.0:
					continue
				tot["pass"] = int(tot["pass"]) + 1
				if not _solid_at(space, m):
					tot["pass_ok"] = int(tot["pass_ok"]) + 1
				else:
					print("  passage blocked: %s %s-%s leg %d at %s" % [id, (P_v as Dictionary)["a"], (P_v as Dictionary)["b"], k, m])
		# guardians: resolved, and on something drawn
		for g_v: Variant in S.guardians:
			var g: Dictionary = g_v
			tot["g"] = int(tot["g"]) + 1
			if bool(g["ok"]):
				tot["g_ok"] = int(tot["g_ok"]) + 1
			var pos: Vector3 = (g["node"] as Node3D).global_position
			var d := _down_hit(space, pos, 3.0)
			if d > 0.5 or d < -0.7:
				tot["g_float"] = int(tot["g_float"]) + 1
				print("  floats: %s %s %s gap %.2f" % [id, g["id"], g["key"], d])
		ok("%s every find laid" % id, S.finds.size() == (rec["finds"] as Array).size(), "%d of %d" % [S.finds.size(), (rec["finds"] as Array).size()])
		tot["finds"] = int(tot["finds"]) + S.finds.size()
		tot["crates"] = int(tot["crates"]) + int(S.stats["crates"])
		# the scanned rocks: each one's lowest point at or under the ground; none strewn inside a room
		for rn: Node in S.root.get_children():
			if not (rn is MeshInstance3D) or not (rn.name.begins_with("Massif_") or rn.name.begins_with("Boulder_") or rn.name.begins_with("Strewn_")):
				continue
			tot["rocks"] = int(tot.get("rocks", 0)) + 1
			tot["rocks_" + id] = int(tot.get("rocks_" + id, 0)) + 1
			var mi: MeshInstance3D = rn
			var ab: AABB = mi.global_transform * mi.mesh.get_aabb()
			var gy := KDelveSpecials.ground(id, ab.get_center().x - S.origin.x, ab.get_center().z - S.origin.z)
			# a massif's peaks stand on its core over the buried rooms; every other rock on the ground
			if not rn.name.begins_with("Massif_") and ab.position.y > gy + 0.05:
				tot["rock_float"] = int(tot.get("rock_float", 0)) + 1
				print("  rock floats: %s %s by %.2f" % [id, rn.name, ab.position.y - gy])
			# no rock reaches into a room (it would show inside it); the massif's peaks stand over the roofs
			var over := rn.name.begins_with("Massif_") and ab.position.y > 5.5
			if not over:
				for R_v: Variant in S.rooms.values():
					var R: Dictionary = R_v
					var hx := float(R["w"]) * 0.5 - 0.3
					var hz := float(R["d"]) * 0.5 - 0.3
					if ab.position.x < float(R["x"]) + hx and ab.end.x > float(R["x"]) - hx and ab.position.z < float(R["z"]) + hz and ab.end.z > float(R["z"]) - hz:
						tot["rock_in_room"] = int(tot.get("rock_in_room", 0)) + 1
						print("  rock in a room: %s %s" % [id, rn.name])
		# the dressing: every record drawn from the ruins' kit, each standing on what is drawn under it
		var want_d := (rec.get("dress", []) as Array).size()
		ok("%s every dress record drawn" % id, S.dress.size() == want_d and int(S.stats.get("dress_missing", 0)) == 0, "%d of %d" % [S.dress.size(), want_d])
		for dd_v: Variant in S.dress:
			var dn: Node3D = (dd_v as Dictionary)["node"]
			tot["dress"] = int(tot.get("dress", 0)) + 1
			var gap := _down_hit(space, dn.global_position + Vector3(0, 0.05, 0), 2.0)
			if gap > 0.4:
				tot["dress_float"] = int(tot.get("dress_float", 0)) + 1
				print("  dress floats: %s %s gap %.2f" % [id, (dd_v as Dictionary)["id"], gap])
	var per := []
	for k2: String in tot.keys():
		if k2.begins_with("rocks_"):
			per.append("%s %d" % [k2.trim_prefix("rocks_"), tot[k2]])
	ok("scanned rocks drawn (massifs, strewn)", int(tot.get("rocks", 0)) > 150, "%d: %s" % [tot.get("rocks", 0), ", ".join(per)])
	ok("no scanned rock floats", int(tot.get("rock_float", 0)) == 0, str(tot.get("rock_float", 0)))
	ok("no scanned rock reaches into a room", int(tot.get("rock_in_room", 0)) == 0, str(tot.get("rock_in_room", 0)))
	ok("NEG an unknown scan gives nothing", KPH.parts("no_such_rock").is_empty() and KPH.place(Node3D.new(), "no_such_rock", 0, Transform3D.IDENTITY) == null)
	ok("open openings can be walked through", int(tot["open_ok"]) == int(tot["open"]) and int(tot["open"]) > 0, "%d of %d" % [tot["open_ok"], tot["open"]])
	ok("NEG shut doors block", int(tot["shut_ok"]) == int(tot["shut"]) and int(tot["shut"]) > 0, "%d of %d" % [tot["shut_ok"], tot["shut"]])
	ok("every passage clear", int(tot["pass_ok"]) == int(tot["pass"]) and int(tot["pass"]) > 0, "%d of %d" % [tot["pass_ok"], tot["pass"]])
	ok("every guardian resolves to its walker", int(tot["g_ok"]) == int(tot["g"]) and int(tot["g"]) > 0, "%d of %d" % [tot["g_ok"], tot["g"]])
	ok("no guardian floats", int(tot["g_float"]) == 0, str(tot["g_float"]))
	ok("finds laid as crates", int(tot["crates"]) >= int(tot["finds"]) and int(tot["finds"]) > 0, "%d finds, %d crates" % [tot["finds"], tot["crates"]])
	ok("the rooms are furnished", int(tot.get("dress", 0)) > 150, str(tot.get("dress", 0)))
	ok("no dress piece floats", int(tot.get("dress_float", 0)) == 0, str(tot.get("dress_float", 0)))
	ok("NEG unknown guardian key reported missing", int(N.stats["guardians_missing"]) == 1)
	var nr: Dictionary = N.rooms["box"]
	var solid_all := true
	for e: Vector3 in [Vector3(5, 1, 0), Vector3(-5, 1, 0), Vector3(0, 1, 5), Vector3(0, 1, -5)]:
		solid_all = solid_all and _solid_at(space, Vector3(float(nr["x"]), 0, float(nr["z"])) + e)
	ok("NEG a room with no links has no gap", solid_all)
	print("ANCIENT SITES: %d rooms, %d passages counted, %d guardians" % [tot["rooms"], tot["pass"], tot["g"]])
	print("ANCIENT SITES TEST %s (%d failed)" % ["PASSED" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
