extends SceneTree
## Darling's plan as Godot reads it: kf_darling.gd's frames agree with the planner's, and every piece is one the kit has.
##   godot --headless --path godot --script res://tests/kyrene_darling_test.gd

const Darling := preload("res://kyrene_fall/kf_darling.gd")


func _init() -> void:
	var bad := 0
	var p: Dictionary = Darling.plan()
	bad += _far(p.probes, 0.0)
	if _far(p.probes, 1.0) == 0:                                                # the check must notice a frame one metre out
		bad += 1
		print("FAIL  the frame check does not catch a metre")
	var kit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/kits-manifest.json")).kits["abyss-salvage"].pieces
	for q: Dictionary in p.pieces:
		if not kit.has(q.key) or int(q.v) >= int(kit[q.key].variants):
			bad += 1
			print("FAIL  %s asks for %s#%d" % [q.id, q.key, q.v])
	var home: Dictionary = p.pieces[p.pieces.size() - 1]
	if not Darling.taken(home.s, home.c, 0.0) or Darling.taken(-900.0, 0.0, 1.0):
		bad += 1
		print("FAIL  taken() is wrong about a house or about open sand")
	print("kyrene_darling_test: %s, %d pieces" % ["PASS" if bad == 0 else "FAIL (%d)" % bad, p.pieces.size()])
	quit(0 if bad == 0 else 1)


func _far(probes: Dictionary, off: float) -> int:
	var n := 0
	for q: Array in probes.tube:
		n += int(Darling.tube_at(q[0], float(q[1]) + off).distance_to(Vector2(q[2], q[3])) > 0.02)
	for q: Array in probes.cap:
		n += int(Darling.cap_at(q[0], float(q[1]) + off).distance_to(Vector2(q[2], q[3])) > 0.02)
	if n > 0 and off == 0.0:
		print("FAIL  %d frame points differ from the planner's" % n)
	return n
