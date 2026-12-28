class_name GirderInteriors
extends RefCounted
## Catalog Furniture Batcher (`res://data/vehicles/catalog-props.glb` with UV2 procedural bevels),
## `KSeats` Seat/Table/Hearth Registry, `CARGO.md` Physical Hold Anchors, Workstation Slots,
## and Bed Slots for Godot-Native Girder (`Gördar` — `600` Town Refuge + `2,000` Rural Hamlets/Ranches).

const CATALOG_GLB := "res://data/vehicles/catalog-props.glb"
const CATALOG_JSON := "res://data/vehicles/catalog-props.glb.json"
const KSeatsScript := preload("res://krator/kseats.gd")
const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")

const WANTED_PROTOS: Array[String] = [
	"br_common_bed#0",
	"br_common_bench#0",
	"br_common_chair#0",
	"br_common_stool#0",
	"br_common_table#0",
	"br_common_low_table#0",
	"br_common_hearth#0",
	"br_common_lamp#0",
	"br_common_glow_fungus_cresset#0",
	"br_common_counter#0",
	"br_common_store#0",
	"br_common_workbench#0",
	"br_common_wall_shelves#0",
	"br_common_weapon_rack#0",
	"br_common_armour_stand#0",
	"br_common_loom#0",
	"br_common_girder_scrap_cold_anvil#0",
	"br_common_combtree_honey_press#0",
	"br_common_prism_resin_caulk_vat#0",
	"br_common_rug#0",
	"br_common_bookcase#0",
	"br_court_quetzal_council_throne#0",
	"br_court_carpet#0",
	"br_court_trophy_skull_reliquary#0",
	"br_court_candelabra#0",
]

var _loaded_protos: Dictionary = {}
var _proto_dims: Dictionary = {}
var _seat_tops: Dictionary = {}            # pkey -> how high one sits on it (KSeats.seat_height)
var _placements_indoor: Dictionary = {}
var _placements_outdoor: Dictionary = {}

var seats_reg: RefCounted = null
var places: KTownStanding = null             # where somebody can stand: clear of every piece placed here
var bed_slots: Array[Dictionary] = []
var workstation_slots: Array[Dictionary] = []
var hold_anchors: Array[Dictionary] = []
var market_stalls: Array[Dictionary] = []
var council_seats: Array[Dictionary] = []

var stats: Dictionary = {
	"catalog_protos_loaded": 0,
	"props_placed": 0,
}


func load_catalog(repo_root: String = "") -> void:
	_loaded_protos.clear()
	_proto_dims.clear()
	_seat_tops.clear()
	_placements_indoor.clear()
	_placements_outdoor.clear()
	bed_slots.clear()
	workstation_slots.clear()
	hold_anchors.clear()
	market_stalls.clear()
	council_seats.clear()
	seats_reg = KSeatsScript.new()
	places = KTownStanding.new()

	if not FileAccess.file_exists(CATALOG_JSON) or not FileAccess.file_exists(CATALOG_GLB):
		return
	var meta_v: Variant = KData.read_json(CATALOG_JSON)
	if not (meta_v is Dictionary):
		return
	var proto_table: Dictionary = (meta_v as Dictionary).get("prototypes", {})
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(CATALOG_GLB, state) != OK:
		return
	var scene: Node = doc.generate_scene(state)
	var rroot: String = repo_root if repo_root != "" else ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var tex_dirs: Array = [
		rroot + "/kits/catalog/tex",
		rroot + "/kits/beast-riders/tex",
		rroot + "/settlements/mavs-refuge/tex",
	]
	KratorMultikitCity._upgrade_kit_scene_materials(scene, state, tex_dirs)
	var wanted: Dictionary = {}
	for k: String in WANTED_PROTOS:
		wanted[k] = true

	for pkey_v: Variant in proto_table.keys():
		var pkey: String = str(pkey_v)
		if not wanted.has(pkey):
			continue
		var pmeta: Dictionary = proto_table[pkey]
		var node_name: String = str(pmeta.get("node", ""))
		var pnode: Node = scene.find_child(node_name.validate_node_name(), true, false)
		if pnode == null:
			pnode = scene.find_child(node_name, true, false)
		if pnode == null:
			continue
		var surfs: Array = []
		var bmin := Vector3(1e9, 1e9, 1e9)
		var bmax := Vector3(-1e9, -1e9, -1e9)
		for ch: Node in pnode.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null:
				var mi := ch as MeshInstance3D
				var msh: Mesh = mi.mesh
				for si: int in range(msh.get_surface_count()):
					var mat: Material = mi.material_override if mi.material_override != null else msh.surface_get_material(si)
					var arr: Array = msh.surface_get_arrays(si)
					if mat is ShaderMaterial and (mat as ShaderMaterial).has_meta("srgb_vcol") and arr[Mesh.ARRAY_COLOR] is PackedColorArray:
						var cols: PackedColorArray = (arr[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
						for ci: int in range(cols.size()):
							cols[ci] = cols[ci].srgb_to_linear()
						arr[Mesh.ARRAY_COLOR] = cols
					if mat is ShaderMaterial and KratorKmat.is_lib((mat as ShaderMaterial).shader):
						if KratorKmat.bake_crease_uv2(arr):
							mat = KratorKmat.beveled(mat, 0.028)
					var va: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					for vp: Vector3 in va:
						bmin = bmin.min(vp)
						bmax = bmax.max(vp)
					surfs.append({"arrays": arr, "material": mat})
		if not surfs.is_empty():
			_loaded_protos[pkey] = surfs
			_proto_dims[pkey] = (bmax - bmin).max(Vector3(0.55, 0.48, 0.55))
			if KSeatsScript.kind_of(pkey.split("#")[0]) == "seat":
				_seat_tops[pkey] = KSeatsScript.seat_height(surfs.map(func(sf: Dictionary) -> Array: return sf["arrays"]))

	scene.free()
	stats["catalog_protos_loaded"] = _loaded_protos.size()


func place_prop(pkey: String, pos: Vector3, yaw: float = 0.0, scale_f: float = 1.0, indoor: bool = true, room_id: String = "") -> void:
	var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale_f), pos)
	var dict_ref: Dictionary = _placements_indoor if indoor else _placements_outdoor
	if not dict_ref.has(pkey):
		dict_ref[pkey] = []
	(dict_ref[pkey] as Array).append(xf)
	stats["props_placed"] = int(stats["props_placed"]) + 1
	if seats_reg != null:
		var clean_k: String = pkey.split("#")[0]
		var d3: Vector3 = (_proto_dims.get(pkey, Vector3(1.4, 0.75, 0.6)) as Vector3) * scale_f
		if not (clean_k.contains("carpet") or clean_k.contains("rug")):
			places.block(pos, yaw, d3)
		if KSeatsScript.kind_of(clean_k) != "":
			seats_reg.call("add_piece", clean_k, pos, yaw, d3, room_id, float(_seat_tops.get(pkey, NAN)) * scale_f)


func register_hold_anchor(hid: String, hkind: String, pos: Vector3, goods: Array, parent_root: Node3D, zone_id: String = "town") -> void:
	var hnode := Node3D.new()
	hnode.name = "Hold_" + hid
	hnode.position = pos
	parent_root.add_child(hnode)
	hold_anchors.append({
		"id": hid,
		"kind": hkind,
		"zone": zone_id,
		"pos": pos,
		"goods": goods,
		"node": hnode,
	})


func furnish_assembly_hall(hall_d: Dictionary, interiors_root: Node3D) -> void:
	var hx: float = float(hall_d["x"])
	var hz: float = float(hall_d["z"])
	var fy: float = float(hall_d["y"]) + 0.56
	var room_id: String = "girder_assembly_hall"

	place_prop("br_common_hearth#0", Vector3(hx, fy, hz), 0.0, 1.25, true, room_id)
	place_prop("br_court_carpet#0", Vector3(hx, fy + 0.01, hz - 4.8), 0.0, 1.35, true, room_id)
	place_prop("br_court_quetzal_council_throne#0", Vector3(hx, fy, hz - 6.2), 0.0, 1.15, true, room_id)
	place_prop("br_court_trophy_skull_reliquary#0", Vector3(hx - 3.6, fy, hz - 6.4), 0.3, 1.0, true, room_id)
	place_prop("br_court_trophy_skull_reliquary#0", Vector3(hx + 3.6, fy, hz - 6.4), -0.3, 1.0, true, room_id)

	council_seats.append({"pos": Vector3(hx, fy, hz - 5.2), "yaw": 0.0, "tribe": "quetzal", "role": "warden"})

	var tribes_l: Array[String] = ["quetzal", "longcrawler", "wingclaw", "threehorn", "mammoth", "raptor", "spider", "nightwing", "staghorn", "tiger"]
	var s_i: int = 0
	for rq: int in range(4):
		for rk: int in [-1, 0, 1]:
			var ra: float = PI * 0.25 + float(rq) * PI * 0.5 + float(rk) * 0.42
			var rad_b: float = 8.8
			var bp := Vector3(hx + cos(ra) * rad_b, fy, hz + sin(ra) * rad_b)
			var byaw: float = atan2(hx - bp.x, hz - bp.z)
			place_prop("br_common_bench#0", bp, byaw, 1.15, true, room_id)
			council_seats.append({"pos": bp, "yaw": byaw, "tribe": tribes_l[s_i % tribes_l.size()], "role": "elder"})
			s_i += 1
	var _unused_root := interiors_root


func furnish_tower_slot(slot_d: Dictionary, interiors_root: Node3D) -> void:
	var sx: float = float(slot_d["x"])
	var sy: float = float(slot_d["y"]) + 0.04
	var sz: float = float(slot_d["z"])
	var ox: float = float(slot_d["ox"])
	var oz: float = float(slot_d["oz"])
	var yaw: float = atan2(ox, oz)
	var fwd := Vector3(ox, 0.0, oz).normalized()
	var right := Vector3(-fwd.z, 0.0, fwd.x)
	var skind: String = str(slot_d["kind"])
	var sid: String = str(slot_d["id"])
	var tribe_s: String = str(slot_d.get("tribe", "quetzal"))

	if skind == "home":
		var b1: Vector3 = Vector3(sx, sy, sz) - fwd * 1.4 - right * 1.5
		var b2: Vector3 = Vector3(sx, sy, sz) - fwd * 1.4 + right * 1.5
		place_prop("br_common_bed#0", b1, yaw, 1.0, true, sid)
		place_prop("br_common_bed#0", b2, yaw, 1.0, true, sid)
		place_prop("br_common_low_table#0", Vector3(sx, sy, sz) + fwd * 0.6, yaw, 1.0, true, sid)
		place_prop("br_common_stool#0", Vector3(sx, sy, sz) + fwd * 0.6 + right * 0.95, yaw - PI * 0.5, 1.0, true, sid)
		place_prop("br_common_lamp#0", Vector3(sx, sy, sz) + fwd * 1.2 - right * 1.6, yaw, 1.0, true, sid)
		bed_slots.append({"pos": b1, "yaw": yaw, "zone": "town", "tribe": tribe_s, "indoor": true})
		bed_slots.append({"pos": b2, "yaw": yaw, "zone": "town", "tribe": tribe_s, "indoor": true})
	elif skind == "store":
		var hpos: Vector3 = Vector3(sx, sy, sz) - fwd * 0.8
		place_prop("br_common_store#0", hpos + right * 1.5, yaw, 1.05, true, sid)
		place_prop("br_common_wall_shelves#0", Vector3(sx, sy, sz) - fwd * 2.1, yaw, 1.0, true, sid)
		register_hold_anchor("hold_" + sid, "storehouse", hpos, ["grain", "roasted_meat", "scrap_iron", "cured_hides"], interiors_root, "town")
	elif skind == "workshop":
		var wpos: Vector3 = Vector3(sx, sy, sz)
		var is_forge: bool = (int(slot_d.get("k", 0)) + sid.hash()) % 2 == 0
		if is_forge:
			place_prop("br_common_girder_scrap_cold_anvil#0", wpos - right * 1.1, yaw, 1.08, true, sid)
			place_prop("br_common_weapon_rack#0", wpos - fwd * 1.8 + right * 1.2, yaw, 1.0, true, sid)
			workstation_slots.append({"id": "ws_" + sid, "trade": "scrap_smith", "pos": wpos, "zone": "town"})
			register_hold_anchor("hold_" + sid, "workshop", wpos + right * 1.3, ["scrap_iron", "bone_spears", "cordage"], interiors_root, "town")
		else:
			place_prop("br_common_loom#0", wpos - right * 1.1, yaw, 1.05, true, sid)
			place_prop("br_common_workbench#0", wpos + right * 1.1, yaw, 1.0, true, sid)
			workstation_slots.append({"id": "ws_" + sid, "trade": "weaver", "pos": wpos, "zone": "town"})
			register_hold_anchor("hold_" + sid, "workshop", wpos - fwd * 1.5, ["silk_cloth", "cured_hides", "leather_tack"], interiors_root, "town")
	elif skind == "common":
		place_prop("br_common_hearth#0", Vector3(sx, sy, sz), yaw, 1.05, true, sid)
		place_prop("br_common_table#0", Vector3(sx, sy, sz) - right * 1.6, yaw, 1.0, true, sid)
		place_prop("br_common_bench#0", Vector3(sx, sy, sz) - right * 2.4, yaw + PI * 0.5, 1.0, true, sid)
		place_prop("br_common_rug#0", Vector3(sx, sy + 0.01, sz) + fwd * 0.8, yaw, 1.1, true, sid)
	else: # shrine
		place_prop("br_common_glow_fungus_cresset#0", Vector3(sx, sy, sz) - right * 1.1, yaw, 1.1, true, sid)
		place_prop("br_common_glow_fungus_cresset#0", Vector3(sx, sy, sz) + right * 1.1, yaw, 1.1, true, sid)
		place_prop("br_court_trophy_skull_reliquary#0", Vector3(sx, sy, sz) - fwd * 1.2, yaw, 1.05, true, sid)


func register_civic_lot_sim_anchors(cv: Dictionary, interiors_root: Node3D) -> void:
	var cid: String = str(cv["id"])
	var trade_s: String = str(cv["trade"])
	var cpos: Vector3 = cv["pos"]
	var yaw: float = float(cv["yaw"])
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))

	# Outdoor porch bench for `KSeats` social & tavern life
	place_prop("br_common_bench#0", cpos + fwd * 5.2 + right * 2.6, yaw, 1.05, false, cid)

	var goods_map := {
		"scrap_smith":   ["scrap_iron", "bone_spears", "lamp_oil"],
		"granary":       ["grain", "glow_fungus"],
		"miller":        ["grain", "roasted_meat"],
		"baker":         ["grain", "roasted_meat", "lamp_oil"],
		"butcher":       ["roasted_meat", "cured_hides", "dried_fish"],
		"brewer":        ["grain", "glow_fungus", "fungus_ale"],
		"innkeeper":     ["roasted_meat", "fungus_ale", "grain"],
		"saddler":       ["cured_hides", "cordage", "leather_tack"],
		"weaver":        ["silk_cloth", "cordage"],
		"fletcher":      ["cordage", "scrap_iron", "bone_spears"],
		"fungus_grower": ["glow_fungus", "fungus_ale"],
		"storehouse":    ["grain", "roasted_meat", "cured_hides", "scrap_iron"],
		"transship":     ["cordage", "cured_hides", "leather_tack", "grain"], # Longcrawler freight between the beasts' strings
	}
	if goods_map.has(trade_s):
		var hkind: String = "storehouse" if trade_s in ["granary", "storehouse", "transship"] else ("tavern" if trade_s in ["brewer", "innkeeper"] else "workshop")
		register_hold_anchor("hold_" + cid, hkind, cpos + right * 3.8 + Vector3(0.0, 0.08, 0.0), goods_map[trade_s] as Array, interiors_root, "town")
	if trade_s in ["scrap_smith", "miller", "baker", "butcher", "brewer", "saddler", "weaver", "fletcher", "fungus_grower"]:
		workstation_slots.append({"id": "ws_" + cid, "trade": trade_s, "pos": cpos + fwd * 2.2, "zone": "town"})
	if trade_s in ["innkeeper", "guard", "envoy"]: # the treaty envoy post lodges its factors
		for bi: int in range(6):
			bed_slots.append({
				"pos": cpos + right * float(bi - 3) * 1.4 + Vector3(0.0, 0.25, 0.0),
				"yaw": yaw,
				"zone": "town",
				"tribe": "quetzal",
				"indoor": true,
			})


func commit_batches(interiors_root: Node3D) -> void:
	if seats_reg != null:
		seats_reg.call("link")
	_emit_dict_multimeshes(_placements_indoor, interiors_root, "IndoorProps", 2)
	_emit_dict_multimeshes(_placements_outdoor, interiors_root, "OutdoorPlazaProps", 1)


func _emit_dict_multimeshes(placements: Dictionary, root_p: Node3D, grp_name: String, layer_mask: int) -> void:
	var grp := Node3D.new()
	grp.name = grp_name
	root_p.add_child(grp)

	var sector_m: float = 480.0
	var vis_end: float = 380.0 if layer_mask == 2 else 620.0
	var keys: Array = placements.keys()
	keys.sort()

	for pkey_v: Variant in keys:
		var pkey: String = str(pkey_v)
		if not _loaded_protos.has(pkey):
			continue
		var xfs_all: Array = placements[pkey]
		if xfs_all.is_empty():
			continue
		var buckets: Dictionary = {}
		for xf_v: Variant in xfs_all:
			var xf: Transform3D = xf_v
			var bkey := Vector2i(int(floorf(xf.origin.x / sector_m)), int(floorf(xf.origin.z / sector_m)))
			if not buckets.has(bkey):
				buckets[bkey] = []
			(buckets[bkey] as Array).append(xf)

		var surfs: Array = _loaded_protos[pkey]
		for bk_v: Variant in buckets.keys():
			var bk: Vector2i = bk_v
			var xfs_sec: Array = buckets[bk]
			for si: int in range(surfs.size()):
				var sf: Dictionary = surfs[si]
				var msh := ArrayMesh.new()
				msh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sf["arrays"] as Array)
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = msh
				mm.instance_count = xfs_sec.size()
				for i: int in range(xfs_sec.size()):
					mm.set_instance_transform(i, xfs_sec[i] as Transform3D)
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "%s_%d_%d_s%d" % [pkey.validate_node_name(), bk.x, bk.y, si]
				mmi.multimesh = mm
				mmi.layers = layer_mask
				if sf["material"] != null:
					mmi.material_override = sf["material"]
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if layer_mask == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mmi.visibility_range_end = vis_end
				mmi.visibility_range_end_margin = 24.0
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
				grp.add_child(mmi)
