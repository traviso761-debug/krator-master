# Riding's cars in Godot (core/simulation/PLAN-RIDING.md section 7): each car an AnimatableBody3D (sync_to_physics) posed
# every physics frame by KRide.car_pose, the page's own function, its collision the car's walk records in its own frame
# (KWALKFRAME.export: floors as thin boxes, blocks as boxes; a door's block switched off and its step plate on inside the
# door window), each door a NavigationLink3D on the car enabled by the window (KRide.door_open). A CharacterBody3D standing
# on a car floor rides it by the platform velocity Godot applies; an NPC rides by KRide.pose.
# Also binds all 7 cultural Krator watercraft `.glb` hulls (`WATERCRAFT_SPECS` + `attach_watercraft_hull`), converting
# runtime `*-convcolonly` hull meshes into `AnimatableBody3D` convex deck colliders and driving `Pivot_*` / `AnimationPlayer`
# oars, poles, rudders, and lateen sails in lockstep with `set_time(t)`.
#   var R := RideCars.build(M)       M: SIM.rideExportMotion's data with `walk` (the frames) and `ride` (the sources)
#   R.set_time(t)                    motion seconds: poses every car, switches its doors, and animates watercraft hulls
class_name RideCars
extends Node3D

const WATERCRAFT_PACK_FRONTIER := "res://data/vehicles/frontier_barges_wagons_artillery.glb"
const WATERCRAFT_PACK_RIFT := "res://data/vehicles/rift_and_labyrinth_watercraft.glb"
const WATERCRAFT_PACK_KULANEWA := "res://data/vehicles/kulanewa_watercraft.glb"
const WATERCRAFT_PACK_VOTH := "res://data/vehicles/voth_fleet_and_barges.glb"
const WATERCRAFT_PACK_ETERNIA_VALLEY := "res://data/vehicles/eternia_valley_fleet.glb"

const WATERCRAFT_SPECS: Dictionary = {
	# --- Frontier Canals, Tanks & Rivers (`frontier_barges_wagons_artillery.glb`, 3) ---
	"jj_trough_lateen_barge_25t": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "jj_trough_lateen_barge_25t",
		"culture": "jimjam",
		"slots": ["Slot_Cargo_Alabaster"],
		"default_slots": ["Slot_Cargo_Alabaster"],
		"pivots": ["Pivot_Rudder", "Pivot_LateenYard"],
	},
	"jj_kulam_lotus_punt": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "jj_kulam_lotus_punt",
		"culture": "jimjam",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_PuntPole"],
	},
	"fc_koppardal_timber_raft": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "fc_koppardal_timber_raft",
		"culture": "ardent",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_SweepOar_F", "Pivot_SweepOar_R"],
	},

	# --- Rift & Labyrinth Waterways (`rift_and_labyrinth_watercraft.glb`, 4) ---
	"liz_eleven_rib_reed_barge": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "liz_eleven_rib_reed_barge",
		"culture": "lizardmen",
		"slots": ["Slot_Cargo_SaltIngots", "Slot_Cargo_RelicCrate"],
		"default_slots": ["Slot_Cargo_SaltIngots"],
		"pivots": ["Pivot_SteeringSweep"],
	},
	"liz_fen_harpoon_skiff": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "liz_fen_harpoon_skiff",
		"culture": "lizardmen",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_PolePaddle"],
	},
	"dalab_ledge_sail_barge": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "dalab_ledge_sail_barge",
		"culture": "dalab",
		"slots": ["Slot_Cargo_TollCrates"],
		"default_slots": ["Slot_Cargo_TollCrates"],
		"pivots": ["Pivot_YardSail", "Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3", "Pivot_Oar_4", "Pivot_Oar_5"],
	},
	"kimr_tusker_hide_bull_boat": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "kimr_tusker_hide_bull_boat",
		"culture": "kimr",
		"slots": ["Slot_Load_HirwBundle"],
		"default_slots": ["Slot_Load_HirwBundle"],
		"pivots": ["Pivot_Paddle"],
	},

	# --- Kulanewa Delta, Suudme Clearing & Karum Riverine Trade (`kulanewa_watercraft.glb`, 2) ---
	"kl_karum_river_cog": {
		"glb_path": WATERCRAFT_PACK_KULANEWA,
		"node_name": "kl_karum_river_cog",
		"culture": "kulanewa",
		"slots": ["Slot_Cargo_AmberBales"],
		"default_slots": ["Slot_Cargo_AmberBales"],
		"pivots": ["Pivot_Rudder", "Pivot_YardSail"],
	},
	"kl_suudme_treaty_barge": {
		"glb_path": WATERCRAFT_PACK_KULANEWA,
		"node_name": "kl_suudme_treaty_barge",
		"culture": "kulanewa",
		"slots": ["Slot_Cargo_TreatyCoffers"],
		"default_slots": ["Slot_Cargo_TreatyCoffers"],
		"pivots": ["Pivot_SteeringSweep", "Pivot_Oar_0", "Pivot_Oar_1"],
	},

	# --- Voth Bay, Lake of Shim, Ring Sea Fleet & Court Litter (`voth_fleet_and_barges.glb`, 7) ---
	"voth_flagship": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_flagship",
		"culture": "chichani",
		"slots": ["Slot_Cargo_ImperialTithe"],
		"default_slots": ["Slot_Cargo_ImperialTithe"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_Rudder"],
	},
	"voth_chitin_bireme": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_chitin_bireme",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": [
			"Pivot_LateenYard",
			"Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3",
			"Pivot_Oar_4", "Pivot_Oar_5", "Pivot_Oar_6", "Pivot_Oar_7",
		],
	},
	"voth_shim_barge": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_shim_barge",
		"culture": "chichani",
		"slots": ["Slot_Cargo_BlitritDyeVats", "Slot_Cargo_ShimGrainSacks"],
		"default_slots": ["Slot_Cargo_BlitritDyeVats"],
		"pivots": ["Pivot_SteeringSweep"],
	},
	"voth_bay_dhow": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_bay_dhow",
		"culture": "chichani",
		"slots": ["Slot_Cargo_SpiceBales"],
		"default_slots": ["Slot_Cargo_SpiceBales"],
		"pivots": ["Pivot_LateenYard", "Pivot_Rudder"],
	},
	"voth_narrows_ferry": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_narrows_ferry",
		"culture": "chichani",
		"slots": ["Slot_Cargo_FerryLoad"],
		"default_slots": ["Slot_Cargo_FerryLoad"],
		"pivots": ["Pivot_YardSail", "Pivot_SweepOar_R"],
	},
	"voth_canton_gondola": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_canton_gondola",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_SweepOar_R"],
	},
	"voth_court_palanquin": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_court_palanquin",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Eternia Canals, Farport Anchorage, Battered Isle & Yusar Salvage (`eternia_valley_fleet.glb`, 5) ---
	"et_canal_barge": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "et_canal_barge",
		"culture": "eternian",
		"slots": ["Slot_Cargo_CeladonCrates", "Slot_Cargo_RiceBales"],
		"default_slots": ["Slot_Cargo_CeladonCrates"],
		"pivots": ["Pivot_YardSail", "Pivot_SteeringSweep"],
	},
	"farport_overseas_trader_hull": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "farport_overseas_trader_hull",
		"culture": "farport_overseas",
		"slots": ["Slot_Cargo_PelagicNacre"],
		"default_slots": ["Slot_Cargo_PelagicNacre"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_SteeringSweep"],
	},
	"bp_blockade_lugger": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "bp_blockade_lugger",
		"culture": "battered_isle",
		"slots": ["Slot_Cargo_SmuggledContraband"],
		"default_slots": ["Slot_Cargo_SmuggledContraband"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_Rudder"],
	},
	"bp_delta_skiff": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "bp_delta_skiff",
		"culture": "battered_isle",
		"slots": ["Slot_Cargo_SealPelts"],
		"default_slots": ["Slot_Cargo_SealPelts"],
		"pivots": ["Pivot_Oar_0", "Pivot_Oar_1", "Pivot_SteeringSweep"],
	},
	"yusar_sixwheel_salvage_crawler": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "yusar_sixwheel_salvage_crawler",
		"culture": "yusar",
		"slots": ["Slot_Cargo_AncientCores"],
		"default_slots": ["Slot_Cargo_AncientCores"],
		"pivots": [
			"Pivot_WinchBoom",
			"Pivot_Wheel_FL", "Pivot_Wheel_FR",
			"Pivot_Wheel_ML", "Pivot_Wheel_MR",
			"Pivot_Wheel_BL", "Pivot_Wheel_BR",
		],
	},
}

static var _pack_cache: Dictionary = {}   # glb_path -> raw full Node3D
static var _hull_cache: Dictionary = {}   # vessel_key -> { "proto": Node3D, "shapes": Array[{shape, xf}] }

var M: Dictionary
var cars := []   # [{body, si, k, doors: {id: {block: CollisionShape3D, plate: CollisionShape3D, link: NavigationLink3D}}, hull: Node3D}]
var _last_t: float = NAN


static func _box(parent: Node, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> CollisionShape3D:
	var s := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(absf(x1 - x0), maxf(absf(y1 - y0), 0.02), absf(z1 - z0))
	s.shape = b
	s.position = Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0)
	parent.add_child(s)
	return s


static func clear_watercraft_cache() -> void:
	for k_v: Variant in _hull_cache.keys():
		var e: Dictionary = _hull_cache[k_v] as Dictionary
		var p: Variant = e.get("proto")
		if p is Node and is_instance_valid(p):
			(p as Node).free()
	_hull_cache.clear()
	for g_v: Variant in _pack_cache.keys():
		var gn: Variant = _pack_cache[g_v]
		if gn is Node and is_instance_valid(gn):
			(gn as Node).free()
	_pack_cache.clear()


static func _accum_local_transform(ancestor: Node3D, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _is_collider_name(nm: String) -> bool:
	var low := nm.to_lower()
	return low.ends_with("-convcolonly") or low.contains("collider")


static func _ensure_hull_entry(vessel_key: String) -> Dictionary:
	if not WATERCRAFT_SPECS.has(vessel_key):
		return {}
	if _hull_cache.has(vessel_key):
		var existing := _hull_cache[vessel_key] as Dictionary
		if existing.get("proto") is Node and is_instance_valid(existing["proto"]):
			return existing

	var wspec := WATERCRAFT_SPECS[vessel_key] as Dictionary
	var glb_path := str(wspec["glb_path"])
	if glb_path == "" or not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return {}

	if not _pack_cache.has(glb_path) or not is_instance_valid(_pack_cache[glb_path]):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(glb_path), state) != OK:
			return {}
		var sc := doc.generate_scene(state) as Node3D
		if sc == null:
			return {}
		_pack_cache[glb_path] = sc

	var dup_scene := (_pack_cache[glb_path] as Node3D).duplicate() as Node3D
	var node_name := str(wspec["node_name"])
	var target := dup_scene.find_child(node_name, false, false) as Node3D
	if target == null:
		target = dup_scene.find_child(node_name.validate_node_name(), false, false) as Node3D
	if target == null:
		target = dup_scene.find_child(node_name, true, false) as Node3D
	if target == null:
		dup_scene.free()
		return {}
	var keep_name := target.name

	# Prune sibling vessels from the shared `.glb` scene
	var to_prune: Array[Node] = []
	for ch: Node in dup_scene.get_children():
		if ch != target and not (ch is AnimationPlayer):
			to_prune.append(ch)
	for pr: Node in to_prune:
		dup_scene.remove_child(pr)
		pr.free()

	# Slice `AnimationPlayer` tracks (e.g. `row_and_sail_loop`, `idle_swell_loop` in `rift_and_labyrinth_watercraft.glb`)
	var aps := dup_scene.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		var ap := aps[0] as AnimationPlayer
		var pref_s := keep_name + "/"
		var pref_c := keep_name + ":"
		for lib_nm: StringName in ap.get_animation_library_list():
			var src_lib := ap.get_animation_library(lib_nm)
			var dst_lib := AnimationLibrary.new()
			for anim_nm: StringName in src_lib.get_animation_list():
				var src_anim := src_lib.get_animation(anim_nm)
				if src_anim == null:
					continue
				var new_anim := Animation.new()
				new_anim.length = src_anim.length
				new_anim.step = src_anim.step
				new_anim.loop_mode = Animation.LOOP_LINEAR
				var kept := 0
				for ti: int in range(src_anim.get_track_count()):
					var p_str := str(src_anim.track_get_path(ti))
					if p_str == keep_name or p_str.begins_with(pref_s) or p_str.begins_with(pref_c):
						src_anim.copy_track(ti, new_anim)
						kept += 1
				if kept > 0:
					dst_lib.add_animation(anim_nm, new_anim)
			ap.remove_animation_library(lib_nm)
			if dst_lib.get_animation_list().size() > 0:
				ap.add_animation_library(lib_nm, dst_lib)

	# Extract convex shapes from `*-convcolonly` / `*Collider*` meshes and strip the raw collider MeshInstance3Ds
	var shapes: Array = []
	var col_meshes: Array[MeshInstance3D] = []
	for n: Node in dup_scene.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and _is_collider_name(mi.name):
			col_meshes.append(mi)
	for mi: MeshInstance3D in col_meshes:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var sh := mi.mesh.create_convex_shape()
			if sh != null:
				shapes.append({
					"shape": sh,
					"transform": _accum_local_transform(dup_scene, mi),
				})
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()

	dup_scene.name = ("WatercraftProto_" + vessel_key).validate_node_name()
	var entry := {
		"proto": dup_scene,
		"shapes": shapes,
	}
	_hull_cache[vessel_key] = entry
	return entry


static func set_watercraft_slots(hull: Node3D, active_slots: Array) -> void:
	if hull == null:
		return
	var wanted := {}
	for s_v: Variant in active_slots:
		var s := str(s_v).strip_edges()
		if s != "":
			wanted[s] = true
	for n: Node in hull.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 != null and n3.name.begins_with("Slot_"):
			n3.visible = wanted.has(n3.name)


static func attach_watercraft_hull(body: AnimatableBody3D, vessel_key: String, add_deck_collider: bool = true) -> Node3D:
	if body == null or vessel_key == "" or not WATERCRAFT_SPECS.has(vessel_key):
		return null
	var entry := _ensure_hull_entry(vessel_key)
	if entry.is_empty():
		return null
	var wspec := WATERCRAFT_SPECS[vessel_key] as Dictionary
	var hull := (entry["proto"] as Node3D).duplicate() as Node3D
	if hull == null:
		return null
	hull.name = ("Hull_" + vessel_key).validate_node_name()

	var piece_rec := {
		"id": vessel_key,
		"name": vessel_key,
		"key": vessel_key,
		"family": "Cultural Watercraft",
		"culture": str(wspec.get("culture", "")),
	}
	body.set_meta("krator_piece_record", piece_rec)
	hull.set_meta("krator_piece_record", piece_rec)
	hull.set_meta("vessel_key", vessel_key)
	for n: Node in hull.find_children("*", "Node3D", true, false):
		n.set_meta("krator_piece_record", piece_rec)

	set_watercraft_slots(hull, wspec.get("default_slots", []) as Array)
	body.add_child(hull)

	# Attach converted convex deck colliders directly onto the `AnimatableBody3D` so walkers inherit boat velocity!
	if add_deck_collider:
		var shapes: Array = entry.get("shapes", []) as Array
		var s_idx := 0
		for sd_v: Variant in shapes:
			var sd := sd_v as Dictionary
			var sh := sd.get("shape") as Shape3D
			if sh == null:
				continue
			var cs := CollisionShape3D.new()
			cs.name = "HullDeckCollider_%d" % s_idx
			cs.shape = sh
			cs.transform = sd.get("transform", Transform3D.IDENTITY) as Transform3D
			body.add_child(cs)
			s_idx += 1

	# Index `AnimationPlayer` and procedural `Pivot_*` nodes for `set_time(t)`
	var aps := hull.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		var ap := aps[0] as AnimationPlayer
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if ap.has_animation("idle_swell_loop"):
			ap.play("idle_swell_loop")
			ap.advance(0.0)
		hull.set_meta("_wc_anim_player", ap)
	else:
		var piv_list: Array = []
		for p_nm_v: Variant in (wspec.get("pivots", []) as Array):
			var p_nm := str(p_nm_v)
			var pn := hull.find_child(p_nm, true, false) as Node3D
			if pn != null:
				piv_list.append({
					"node": pn,
					"name": p_nm,
					"base_rot": pn.rotation,
				})
		hull.set_meta("_wc_pivots", piv_list)

	return hull


static func _resolve_vessel_key(frame_dict: Dictionary, car_dict: Dictionary, src_dict: Dictionary) -> String:
	for d: Dictionary in [frame_dict, car_dict, src_dict]:
		for k: String in ["vessel", "model", "watercraft"]:
			var v := str(d.get(k, "")).strip_edges()
			if v != "" and WATERCRAFT_SPECS.has(v):
				return v
	return ""


static func build(data: Dictionary) -> RideCars:
	var R := RideCars.new()
	R.name = "RideCars"
	R.M = data
	var idx := {}
	var srcs: Array = data["ride"]["sources"]
	for i in srcs.size():
		idx[srcs[i]["id"]] = i
	for F in data["walk"]["frames"]:
		var src = F.get("source")
		if not (src is Dictionary) or not idx.has(src["ride"]):
			continue
		var si: int = idx[src["ride"]]
		var k := int(src["k"])
		var src_dict: Dictionary = srcs[si]
		var car_dict: Dictionary = src_dict["cars"][k]
		var body := AnimatableBody3D.new()
		body.name = String(F["id"]).replace(".", "_")
		body.sync_to_physics = true
		R.add_child(body)
		var doors := {}
		for f in F["floors"]:
			if f["kind"] != "rect":
				continue
			var r: Array = f["rect"]
			var sh := _box(body, r[0], r[1], float(f["y"]) - 0.1, float(f["y"]), r[2], r[3])
			if f.get("off", false):
				sh.disabled = true
			var nm := String(f.get("name", ""))
			if nm.begins_with("plate "):
				doors[nm.substr(6)] = {"plate": sh}
		for b in F["blocks"]:
			var bx: Array = b["box"]
			var sh := _box(body, bx[0], bx[1], bx[4], bx[5], bx[2], bx[3])
			var tg := String(b["tag"])
			if tg.begins_with("door:"):   # a door's block, tagged with its door's id
				var e: Dictionary = doors.get(tg.substr(5), {})
				e["block"] = sh
				doors[tg.substr(5)] = e
		for D in car_dict["doors"]:
			var side := float(D["side"])
			var at: Array = D["at"]
			var link := NavigationLink3D.new()
			link.bidirectional = true
			link.start_position = Vector3(float(at[0]) + side * 0.6, float(at[1]), float(at[2]))
			link.end_position = Vector3(float(at[0]) - side * 0.45, float(at[1]), float(at[2]))
			link.enabled = false
			body.add_child(link)
			var e2: Dictionary = doors.get(String(D["id"]), {})
			e2["link"] = link
			doors[String(D["id"])] = e2

		var hull: Node3D = null
		var v_key := _resolve_vessel_key(F, car_dict, src_dict)
		if v_key != "":
			var add_deck_col := bool(F.get("add_deck_collider", true))
			hull = attach_watercraft_hull(body, v_key, add_deck_col)
			if hull != null and (F.has("slots") or car_dict.has("slots")):
				var custom_slots: Array = (F.get("slots") if F.has("slots") else car_dict.get("slots")) as Array
				set_watercraft_slots(hull, custom_slots)

		R.cars.append({"body": body, "si": si, "k": k, "doors": doors, "hull": hull})
	return R


func car_transform(si: int, k: int, t: float) -> Transform3D:
	var P := KRide.car_pose(M["ride"]["sources"][si], k, t)
	var basis := Basis(Vector3.UP, float(P["yaw"])) * Basis(Vector3.RIGHT, -float(P["pitch"]))
	return Transform3D(basis, Vector3(P["x"], P["y"], P["z"]))


static func _step_watercraft_hull(hull: Node3D, t: float, dt: float, is_moving: bool) -> void:
	if hull == null or not is_instance_valid(hull):
		return
	if hull.has_meta("_wc_anim_player"):
		var ap := hull.get_meta("_wc_anim_player") as AnimationPlayer
		if ap != null and is_instance_valid(ap):
			var want := "row_and_sail_loop" if (is_moving and ap.has_animation("row_and_sail_loop")) else "idle_swell_loop"
			if ap.has_animation(want) and ap.current_animation != want:
				ap.play(want, 0.25)
			if dt > 0.0 and ap.is_playing():
				ap.advance(dt)
		return
	if hull.has_meta("_wc_pivots"):
		var pivs: Array = hull.get_meta("_wc_pivots") as Array
		var amp := 1.0 if is_moving else 0.12
		for pv_v: Variant in pivs:
			var pv := pv_v as Dictionary
			var pn := pv.get("node") as Node3D
			if pn == null or not is_instance_valid(pn):
				continue
			var brot := pv.get("base_rot", Vector3.ZERO) as Vector3
			var nm := str(pv.get("name", "")).to_lower()
			if nm.contains("lateenyard") or nm.contains("yardsail"):
				pn.rotation = Vector3(brot.x, brot.y + sin(t * 0.55) * 0.16 * maxf(amp, 0.35), brot.z)
			elif nm.contains("rudder") or nm.contains("steeringsweep"):
				pn.rotation = Vector3(brot.x, brot.y + sin(t * 0.85) * 0.18 * amp, brot.z)
			elif nm.contains("puntpole") or nm.contains("sweepoar") or nm.contains("oar") or nm.contains("paddle"):
				var ph := t * 2.1 + (PI if nm.ends_with("_r") else 0.0)
				pn.rotation = Vector3(brot.x + sin(ph) * 0.36 * amp, brot.y + cos(ph) * 0.18 * amp, brot.z)
			elif nm.contains("winchboom"):
				pn.rotation = Vector3(brot.x + sin(t * 0.65) * 0.08 * maxf(amp, 0.25), brot.y, brot.z)
			elif nm.contains("wheel_"):
				if is_moving:
					pn.rotation = Vector3(wrapf(t * 2.4, -PI, PI), brot.y, brot.z)


func set_time(t: float) -> void:
	var dt := clampf(t - _last_t, 0.0, 0.25) if not is_nan(_last_t) and t >= _last_t else 0.016
	_last_t = t
	for c in cars:
		var body: AnimatableBody3D = c["body"]
		var prev_orig := body.global_transform.origin if body.is_inside_tree() else body.transform.origin
		var T := car_transform(c["si"], c["k"], t)
		if body.is_inside_tree():
			body.global_transform = T
		else:
			body.transform = T   # before the tree is live (a test's _initialize): RideCars sits at the origin
		var S: Dictionary = M["ride"]["sources"][c["si"]]
		var any_open := false
		for id in c["doors"]:
			var e: Dictionary = c["doors"][id]
			var open := KRide.door_open(S, c["k"], id, t)
			if open:
				any_open = true
			if e.has("block"):
				(e["block"] as CollisionShape3D).disabled = open
			if e.has("plate"):
				(e["plate"] as CollisionShape3D).disabled = not open
			if e.has("link"):
				(e["link"] as NavigationLink3D).enabled = open
		var hull := c.get("hull") as Node3D
		if hull != null:
			var moved := prev_orig.distance_to(T.origin) > 0.0005 and not any_open
			_step_watercraft_hull(hull, t, dt, moved)
