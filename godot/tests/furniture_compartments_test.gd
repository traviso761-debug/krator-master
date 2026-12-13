# Headless Godot 4.7.2 Verification Test for Multi-Compartment Articulated Furniture & Chests (`[E]` Key + Inventory Sync)
# Run headless:
#   godot --headless --path godot --script res://tests/furniture_compartments_test.gd
extends SceneTree

const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KFurnComp := preload("res://krator/furniture_compartments.gd")

var fails := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _load_glb(res_path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(res_path)
	var err := doc.append_from_file(abs_p, st)
	if err != OK:
		return null
	return doc.generate_scene(st) as Node3D


func _initialize() -> void:
	var stage := Node3D.new()
	root.add_child(stage)

	var fc := KFurnComp.new()
	stage.add_child(fc)

	# 1. Load multi-compartment Xanadu Rosewood Apothecary Cabinet (2 sliding drawers + 2 jali doors)
	var cab := _load_glb("res://data/furniture/xanadu_rosewood_apothecary_cabinet.glb")
	ok("loaded xanadu_rosewood_apothecary_cabinet.glb", cab != null)
	if cab == null:
		quit(1)
		return
	cab.position = Vector3(0.0, 0.0, 0.0)
	stage.add_child(cab)

	var cab_ids: Array = fc.register_furniture(cab, "Rosewood Apothecary Cabinet")
	ok("discovered 4 independent compartments on Apothecary Cabinet", cab_ids.size() == 4, "count=%d" % cab_ids.size())

	var top_id := ""
	var bot_id := ""
	var dl_id := ""
	var dr_id := ""
	for cid_v: Variant in cab_ids:
		var cid := str(cid_v)
		var c: Dictionary = fc.compartments[cid]
		var k := str(c["kind"])
		var pn := str(c["part_name"]).to_lower()
		if k == "drawer" and pn.contains("top"):
			top_id = cid
		elif k == "drawer" and pn.contains("bottom"):
			bot_id = cid
		elif k == "door_left":
			dl_id = cid
		elif k == "door_right":
			dr_id = cid

	ok("classified Top Drawer, Bottom Drawer, Left Door, Right Door separately",
		top_id != "" and bot_id != "" and dl_id != "" and dr_id != "",
		"top=%s bot=%s dl=%s dr=%s" % [top_id, bot_id, dl_id, dr_id])

	# Stock distinct items into Top vs Bottom drawer to prove independent inventories
	var inv_top: RefCounted = fc.compartments[top_id]["inv"]
	var inv_bot: RefCounted = fc.compartments[bot_id]["inv"]
	inv_top.call("add", "bread", 3)
	inv_bot.call("add", "hammer", 1)
	ok("each compartment owns an independent KInventory",
		inv_top != inv_bot and int(inv_top.call("count_of", "bread")) == 3 and int(inv_bot.call("count_of", "bread")) == 0 and int(inv_bot.call("count_of", "hammer")) == 1)

	# 2. Ray-aim at Top Drawer and press [E] -> ONLY Top Drawer slides out!
	var top_ctr: Vector3 = fc.compartment_world_center(top_id)
	var bot_ctr: Vector3 = fc.compartment_world_center(bot_id)
	var actor_pos := Vector3(0.0, 0.0, 1.35)
	var eye_pos := Vector3(0.0, 1.15, 1.35)
	var res_top: Dictionary = fc.interact_e(actor_pos, null, eye_pos, (top_ctr - eye_pos).normalized())
	ok("[E] aimed at Top Drawer targets & opens Top Drawer specifically",
		bool(res_top.get("handled", false)) and bool(res_top.get("opened", false)) and str((res_top["comp"] as Dictionary)["id"]) == top_id,
		fc.prompt_for(res_top.get("comp", {})))

	for _i in range(30):
		fc.step(0.05)

	var top_node: Node3D = fc.compartments[top_id]["node"]
	var bot_node: Node3D = fc.compartments[bot_id]["node"]
	var dl_node: Node3D = fc.compartments[dl_id]["node"]
	var top_dz := top_node.position.z - (fc.compartments[top_id]["rest_pos"] as Vector3).z
	var bot_dz := bot_node.position.z - (fc.compartments[bot_id]["rest_pos"] as Vector3).z
	ok("Top Drawer slides smoothly out (+Z >= 0.24 m) while Bottom Drawer & Doors stay closed",
		top_dz >= 0.24 and absf(bot_dz) < 0.002 and absf(dl_node.rotation.y) < 0.01,
		"top_dz=%.3fm bot_dz=%.3fm doorL_rot=%.3f" % [top_dz, bot_dz, dl_node.rotation.y])

	# 3. Now aim at Bottom Drawer and press [E] -> Top Drawer smoothly slides shut, Bottom Drawer slides out!
	var res_bot: Dictionary = fc.interact_e(actor_pos, null, eye_pos, (bot_ctr - eye_pos).normalized())
	ok("[E] aimed at Bottom Drawer switches open compartment to Bottom Drawer",
		bool(res_bot.get("opened", false)) and str((res_bot["comp"] as Dictionary)["id"]) == bot_id)
	for _i in range(30):
		fc.step(0.05)
	top_dz = top_node.position.z - (fc.compartments[top_id]["rest_pos"] as Vector3).z
	bot_dz = bot_node.position.z - (fc.compartments[bot_id]["rest_pos"] as Vector3).z
	ok("switching to Bottom Drawer closes Top Drawer & slides Bottom Drawer out",
		absf(top_dz) < 0.005 and bot_dz >= 0.24,
		"top_dz=%.3fm bot_dz=%.3fm" % [top_dz, bot_dz])

	# 4. Aim at Left Jali Door and press [E] -> swings open around -Y!
	var dl_ctr: Vector3 = fc.compartment_world_center(dl_id)
	var res_dl: Dictionary = fc.interact_e(actor_pos, null, eye_pos, (dl_ctr - eye_pos).normalized())
	for _i in range(30):
		fc.step(0.05)
	ok("[E] aimed at Left Door swings Left Door open (rot_y <= -1.5 rad)",
		bool(res_dl.get("opened", false)) and dl_node.rotation.y <= -1.5,
		"doorL_rot=%.3f rad" % dl_node.rotation.y)

	# 5. Load Voth Strongbox Desk (hinged Pivot_Lid + Slide_Drawer) and test chest/lid hinge + close!
	var desk := _load_glb("res://data/furniture/voth_arcology_brass_strongbox_desk.glb")
	ok("loaded voth_arcology_brass_strongbox_desk.glb", desk != null)
	if desk != null:
		desk.position = Vector3(3.0, 0.0, 0.0)
		stage.add_child(desk)
		var desk_ids: Array = fc.register_furniture(desk, "Voth Strongbox Desk")
		var lid_id := ""
		for cid_v: Variant in desk_ids:
			var c: Dictionary = fc.compartments[str(cid_v)]
			if str(c["kind"]) == "lid":
				lid_id = str(cid_v)
		ok("Strongbox Desk exposes separate hinged Lid + sliding Drawer", desk_ids.size() == 2 and lid_id != "")
		if lid_id != "":
			var lid_ctr: Vector3 = fc.compartment_world_center(lid_id)
			var desk_actor := Vector3(3.0, 0.0, 1.3)
			var desk_eye := Vector3(3.0, 1.25, 1.3)
			fc.interact_e(desk_actor, null, desk_eye, (lid_ctr - desk_eye).normalized())
			for _i in range(30):
				fc.step(0.05)
			var lid_node: Node3D = fc.compartments[lid_id]["node"]
			ok("Strongbox Desk hinged Lid swings upward (rot_x <= -1.3 rad)",
				lid_node.rotation.x <= -1.3,
				"lid_rot_x=%.3f rad" % lid_node.rotation.x)
			# Closing inventory closes the lid smoothly
			fc.close_compartment()
			for _i in range(30):
				fc.step(0.05)
			ok("closing inventory smoothly closes hinged Lid back to 0.0 rad",
				absf(lid_node.rotation.x) < 0.01,
				"lid_rot_x=%.3f rad" % lid_node.rotation.x)

	# 6. Test legacy KParty single-mesh chest auto-lid attachment!
	var legacy_chest := Node3D.new()
	legacy_chest.position = Vector3(-3.0, 0.0, 0.0)
	var body_mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.9, 0.55, 0.5)
	body_mi.mesh = bm
	body_mi.position = Vector3(0.0, 0.275, 0.0)
	legacy_chest.add_child(body_mi)
	stage.add_child(legacy_chest)
	var chest_inv := KInventory.new(0.0)
	chest_inv.body.resize(16)
	var chest_thing := {"id": "store_legacy", "label": "Larder chest", "node": legacy_chest, "inv": chest_inv}
	var scid := fc.attach_party_store("store_legacy", chest_thing)
	ok("legacy single-mesh chest receives articulated Pivot_Lid automatically", scid != "")
	fc.sync_party_store(chest_thing, true)
	for _i in range(30):
		fc.step(0.05)
	var sl_node: Node3D = fc.compartments[scid]["node"]
	ok("opening legacy chest inventory lifts its lid open (rot_x <= -1.3 rad)",
		sl_node.rotation.x <= -1.3, "rot_x=%.3f" % sl_node.rotation.x)
	fc.sync_party_store(chest_thing, false)
	for _i in range(30):
		fc.step(0.05)
	ok("closing legacy chest inventory smoothly shuts its lid",
		absf(sl_node.rotation.x) < 0.01, "rot_x=%.3f" % sl_node.rotation.x)

	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
