extends SceneTree
## The character creator (character_creator.gd): its sliders move the figure, the Outfit tab dresses a made character
## slot by slot (with the orphaned pieces), the choice is kept in the saved preset and drawn where the character goes,
## the head & face gear switch (G) is on every screen, and a head piece over the eyes leaves them clear.
##   <godot> --headless --path godot --script res://tests/creator_test.gd
const PlayerAvatar := preload("res://krator/player_avatar.gd")
var cc: Node = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	cc = (load("res://character_creator.tscn") as PackedScene).instantiate()
	root.add_child(cc)


func bones_sum() -> float:
	var fig: KCharFigure = cc.get("fig")
	var t := 0.0
	for b in range(fig.skeleton.get_bone_count()):
		t += fig.skeleton.get_bone_pose_position(b).length()
	return t


func shapes_sum() -> float:
	var fig: KCharFigure = cc.get("fig")
	var t := 0.0
	for mi: Node in fig.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for i in range(m.get_blend_shape_count()):
			t += absf(m.get_blend_shape_value(i))
	return t


func step(n: int = 3) -> void:
	for k in range(n):
		cc.call("_process", 0.05)


func worn(slot: String) -> Variant:
	var fig: KCharFigure = cc.get("fig")
	return (fig.record.get("armour", {}) as Dictionary).get(slot)


func _process(_dt: float) -> bool:
	f += 1
	if f != 10:
		return false
	var fig: KCharFigure = cc.get("fig")
	if fig == null:
		print("SKIP  no character pieces in this checkout")
		quit(0)
		return true
	cc.call("_set_culture", "dasri", true)
	step()
	fig = cc.get("fig")
	ok("the creator's figure is a full one (its pieces' blend shapes, the morphs taken)", not fig.crowd_lite and fig.eye_window)

	# the sliders
	var sliders: Dictionary = cc.get("_morph_sliders")
	var moved := []
	for mid: String in ["height", "weight", "muscle"]:
		if not sliders.has(mid):
			continue
		var b0 := bones_sum()
		var s0 := shapes_sum()
		((sliders[mid] as Dictionary)["slider"] as HSlider).value = 0.8
		step()
		if absf(bones_sum() - b0) > 1e-3 or absf(shapes_sum() - s0) > 1e-3:
			moved.append(mid)
	ok("the body sliders move the figure (%s)" % ", ".join(moved), moved.size() == 3)
	var anc: Dictionary = cc.get("_ancestry_sliders")
	var s1 := shapes_sum()
	((anc["african"] as Dictionary)["slider"] as HSlider).value = 0.9
	step()
	ok("an ancestry slider moves it too", absf(shapes_sum() - s1) > 1e-3)

	# the Outfit tab
	var opts: Dictionary = cc.get("_outfit_opts")
	var tabs: Array = cc.get("_tab_btns")
	var torso: OptionButton = opts.get("torso")
	var groups: Dictionary = PlayerAvatar.outfit_choices("mpfb_male", "dasri", "torso")
	var orphan_i := -1
	var other_i := -1
	var labels := []
	for i in range(torso.item_count):
		if torso.is_item_separator(i):
			labels.append(torso.get_item_text(i))
			continue
		var id := str(torso.get_item_metadata(i))
		if orphan_i < 0 and (groups["orphaned"] as Array).any(func(r: Array) -> bool: return str(r[1]) == id):
			orphan_i = i
		if other_i < 0 and (groups["others"] as Array).any(func(r: Array) -> bool: return str(r[1]) == id):
			other_i = i
	ok("an Outfit tab, its torso list in groups %s: %d of the Dasri's, %d other peoples', %d orphans" % [str(labels), (groups["own"] as Array).size(), (groups["others"] as Array).size(), (groups["orphaned"] as Array).size()],
		tabs.size() == 5 and (groups["own"] as Array).size() > 0 and (groups["others"] as Array).size() > 0 and (groups["orphaned"] as Array).size() > 0 and orphan_i >= 0)
	var orphan_id := str(torso.get_item_metadata(orphan_i))
	torso.select(orphan_i)
	torso.item_selected.emit(orphan_i)
	step()
	fig = cc.get("fig")
	ok("an orphaned piece picked for the torso is worn (%s)" % orphan_id, str(worn("torso")) == orphan_id)
	var feet: OptionButton = opts.get("feet")
	feet.select(1)
	feet.item_selected.emit(1)
	step()
	ok("\"Nothing\" for the feet takes them off", worn("feet") == null)
	var saved: Dictionary = PlayerAvatar.sanitize_preset(cc.get("current_preset"))
	var rec := PlayerAvatar.build_kchar_record(saved, fig.kit)
	ok("the choice is kept in the saved preset and drawn from it (%s)" % str(saved.get("outfit", {})),
		str((saved.get("outfit", {}) as Dictionary).get("torso", "")) == orphan_id and str(rec["armour"]["torso"]) == orphan_id and rec["armour"]["feet"] == null)

	# head & face gear, on every screen
	var hb: Button = cc.get("_headgear_btn")
	var head0 = worn("head")
	var ev := InputEventKey.new()
	ev.keycode = KEY_G
	ev.pressed = true
	cc.call("_unhandled_input", ev)
	step()
	ok("G hides the head & face gear (head %s -> %s); the top bar's switch, on every screen, follows" % [str(head0), str(worn("head"))], head0 != null and worn("head") == null and hb != null and not hb.button_pressed and hb.is_visible_in_tree())
	hb.button_pressed = true
	step()
	ok("and the switch puts it back", worn("head") != null and bool((cc.get("current_preset") as Dictionary).get("show_headgear", false)))

	# the eyes clear of the drover's keffiyeh
	var cut := false
	for id: Variant in fig._live:
		var mi := fig._live[id] as MeshInstance3D
		if mi != null and mi.visible and mi.has_meta("eyes_cut") and str((mi.get_meta("part") as Dictionary).get("slot", "")) == "head":
			var e: Array = fig.faces.get("eyes", [])
			var h0 := fig.skeleton.get_bone_global_rest(fig.skeleton.find_bone("Head")).origin
			var eyes: Array = [h0 + Vector3(float(e[0][0]), float(e[0][1]), float(e[0][2])), h0 + Vector3(float(e[1][0]), float(e[1][1]), float(e[1][2]))]
			var left := 0
			var m := mi.mesh as ArrayMesh
			for si in m.get_surface_count():
				var arr: Array = m.surface_get_arrays(si)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				for t in range(0, ix.size() - 2, 3):
					if KCharFigure._in_eye_window((vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0, eyes):
						left += 1
			cut = left == 0
	ok("the drover's keffiyeh leaves the eyes clear: no triangle of it in front of them", cut)
	print("creator_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
