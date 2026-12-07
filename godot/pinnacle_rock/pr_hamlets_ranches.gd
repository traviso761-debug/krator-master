extends "res://girder/gi_hamlets_ranches.gd"
## Builds Pinnacle Rock's Surrounding Rural Network (`4` Clearing Hamlets = `4 × 229 = 916` residents,
## `9` Lower Thorn-Hedged Pasture Kraals w/ live grazing beasts, and the Yuni Geomancer Oil Seep Enclave).


func build_all(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	fauna_stations: RefCounted,
	outskirts_root: Node3D,
	fauna_root: Node3D,
	interiors_root: Node3D
) -> void:
	super.build_all(layout, mat_lib, interiors, fauna_stations, outskirts_root, fauna_root, interiors_root)
	# Also build the fenced Yuni Geomancer Oil Seep Enclave (`yuni.oil.pinnacle`, Lease IV)!
	var ge: Dictionary = layout.get("geomancer_enclave")
	if not ge.is_empty():
		var gp: Vector3 = ge["pos"]
		var he: Vector2 = ge.get("half_extents", Vector2(28.0, 22.0))
		var enc_grp := Node3D.new()
		enc_grp.name = "YuniOilSeepLeaseIV"
		outskirts_root.add_child(enc_grp)
		var enc_sb := StaticBody3D.new()
		enc_sb.name = "YuniOilSeepFenceBody"
		enc_grp.add_child(enc_sb)
		var enc_st := SurfaceTool.new()
		enc_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_emit_kraal_fence(enc_st, enc_sb, gp, he.x * 2.0, he.y * 2.0, true)
		MRArch._commit_st(enc_grp, "YuniOilSeepFence", enc_st, mat_lib.get_mat("timber_dark"), 1)
		MRArch._spawn_tlaai_totem_post(enc_grp, mat_lib, gp + Vector3(0.0, 0.0, he.y + 1.5), "Tsé-K'ah IV", "wingclaw")
		interiors.call("register_hold_anchor", "hold_yuni_oil_pinnacle", "enclave", gp + Vector3(4.0, 0.06, 0.0), ["lamp_oil", "scrap_iron"], interiors_root, "rural")
		interiors.get("workstation_slots").append({"id": "ws_yuni_oil_pinnacle", "trade": "salvager", "pos": gp - Vector3(4.0, 0.0, 0.0), "zone": "rural", "site_id": "yuni_oil_pinnacle"})
		for kb: int in range(6):
			interiors.get("bed_slots").append({"pos": gp + Vector3(float(kb - 3) * 1.2, 0.2, -5.0), "yaw": 0.0, "zone": "rural", "site_id": "yuni_oil_pinnacle", "tribe": "yuni", "indoor": true})
