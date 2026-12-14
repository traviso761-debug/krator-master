extends RefCounted
## THE MODULAR ISLANDERS HOUSES IN THE TOWN (the owner's proposal doc "Kautoa redesign", step K3). The ward plan
## (isles/is_wards.gd) lays its compounds' houses as lots of kit "ismod", key the ISMOD def (is-mod-east-poor ...), v the
## captured variant (godot/data/modhouse/islanders.json.gz, PR 34's capture of kits/islanders/extra/88p-88r). Each variant
## used is drawn once by the shared native drawer (krator/modhouse/kmod_draw.gd: every primitive through KBuild, a mesh a
## look) and handed to the town's instancer (krator/multikit_city.gd) as one more prototype, "ismod:<def>#<v>", so the
## houses batch as MultiMeshes like every kit piece. A look's family takes the Islanders kit's own library set (the same
## sets its packed pieces wear, islanders.glb.json), tinted towards the captured colour.
##   IsModHouses.inject(town)          # after the kits load, before build_plan; returns how many prototypes

## a family of the capture -> [library set, tile metres, tint strength]
const LIB := {
	"thatch": ["roof.thatch.reed", 2.0, 0.35],
	"timber": ["wood.beam", 1.6, 0.45],
	"plank": ["wood.weathered_brown_planks", 1.6, 0.4],
	"stone": ["stone.coral", 1.8, 0.3],
	"plaster": ["plaster", 2.0, 0.6],
	"tile": ["roof.clay_roof_tiles", 1.4, 0.35],
	"cloth": ["cloth.bark.tapa", 1.2, 0.5],
	"adobe": ["earth.adobe", 2.0, 0.45],
	"iron": ["metal.iron.pitted", 1.0, 0.3],
}


static func inject(town: Object) -> Dictionary:
	var city: Object = town.get("city")
	var protos: Dictionary = city.get("protos")
	var want := {}
	for L_v: Variant in (town.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if str(L.get("kit", "")) == "ismod":
			want["%s#%d" % [str(L["key"]), int(L.get("v", 0))]] = true
	if want.is_empty():
		return {"protos": 0}
	var packs := KModDraw.load_kit("islanders")
	var made := 0
	var tris := 0
	var missing: Array = []
	var holder := Node3D.new()
	var keys: Array = want.keys()
	keys.sort()
	for id: String in keys:
		var P: Dictionary = KModDraw.house(packs, id)
		if P.is_empty():
			missing.append(id)
			continue
		var node: Node3D = KModDraw.new().draw(holder, P, [], {"lights": false, "interior": false})
		var surfaces: Array = []
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for c in node.get_children():
			var mi := c as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for v: Vector3 in V:
				lo = lo.min(v)
				hi = hi.max(v)
			var key := str(mi.name)
			var fam := key.get_slice("_", 0)
			var col := Color.hex(("%sff" % key.get_slice("_", 1)).hex_to_int()) if key.get_slice("_", 1).is_valid_hex_number() else Color(0.7, 0.65, 0.55)
			surfaces.append({"arrays": arrays, "material": _mat(town, fam, col), "tris": V.size() / 3, "fam": "ismod." + fam, "lib": null,
				"glass": fam == "glass", "emissive": false, "non_structural": fam in ["glass", "cloth", "iron"], "quantiles": []})
			tris += V.size() / 3
		node.queue_free()
		if surfaces.is_empty():
			missing.append(id)
			continue
		protos["ismod:" + id] = {"surfaces": surfaces, "meta": {"key": id.get_slice("#", 0), "v": int(id.get_slice("#", 1)),
			"w": hi.x - lo.x, "d": hi.z - lo.z, "h": hi.y, "lighting": {}}}
		made += 1
	holder.free()
	return {"protos": made, "tris": tris, "missing": missing}


static func _mat(town: Object, fam: String, col: Color) -> Material:
	if fam == "glass":
		var g := StandardMaterial3D.new()
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.albedo_color = Color(col.r, col.g, col.b, 0.45)
		g.roughness = 0.1
		return g
	var row: Array = LIB.get(fam, ["wood.timber", 1.6, 0.4])
	# the capture's colours are sRGB; the shader's tint is linear
	var lin := col.srgb_to_linear()
	return town.call("lib_mat", str(row[0]), float(row[1]), Vector3(lin.r, lin.g, lin.b), float(row[2]))
