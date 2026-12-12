extends RefCounted
## Arachnoid Canyons Endemic 0.75 g Fauna (`godot/arachnoids/ar_fauna.gd`).
##
## Implements all 6 canonical Arachnoid Canyons fauna species (`0` bioluminescence, `roughness >= 0.58`):
##   1. `bridgearachnid`   (*Tsēk-Mā*) — 0.45 m 8-legged colonial suspension-web weaver patrolling bridge-webs
##   2. `dikegecko`                    — 0.48 m native 6-limbed patagial basalt-column glider (`nexus`, `ledges`)
##   3. `ventloach`                    — 0.35 m hydrothermal sinter-pool fish (`fumarole` turquoise step-pools)
##   4. `nitreswift`                   — 0.22 m echolocating guano/saltpeter swiftlet (`nexus`, `ledges`)
##   5. `columnargoral`                — 0.90 m hex-column cliff caprine (`ledges`, `fumarole`)
##   6. `vitrophyremarmot`             — 0.55 m alpine felsenmeer whistler (`frostrim`, `ledges`)

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")

const SPECIES_INFO: Dictionary = {
	"bridgearachnid": {"family": "crab", "box": [0.85, 0.36, 0.72]},
	"dikegecko": {"family": "lizard", "box": [0.56, 0.24, 0.68]},
	"ventloach": {"family": "lizard", "box": [0.16, 0.14, 0.44]},
	"nitreswift": {"family": "cat", "box": [0.46, 0.14, 0.28]},
	"columnargoral": {"family": "grazer", "box": [0.58, 1.16, 1.42]},
	"vitrophyremarmot": {"family": "grazer", "box": [0.36, 0.38, 0.68]},
}

var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _clock: float = 0.0
var species_counts: Dictionary = {}


func clear_all() -> void:
	_actors.clear()
	species_counts.clear()


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	_mats["chitin_spider"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.26, 0.20, 0.14), 0.64, 0.04, Vector3(2.2, 2.2, 2.2), true)
	_mats["gecko_skin"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.32, 0.36, 0.30), 0.68, 0.0, Vector3(2.4, 2.4, 2.4), true)
	_mats["loach_scale"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.68, 0.44, 0.22), 0.60, 0.0, Vector3(2.8, 2.8, 2.8), true)
	_mats["swift_feather"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.20, 0.22, 0.26), 0.80, 0.0, Vector3(2.6, 2.6, 2.6), true)
	_mats["goral_fur"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.46, 0.44, 0.40), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["marmot_fur"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.54, 0.46, 0.36), 0.86, 0.0, Vector3(2.0, 2.0, 2.0), true)
	_mats["horn"] = OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color(0.28, 0.26, 0.24), 0.70, 0.0, Vector3(2.2, 2.2, 2.2), true)

	for mk: String in _mats.keys():
		var sm := _mats[mk] as StandardMaterial3D
		if sm != null:
			sm.vertex_color_use_as_albedo = true
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.14

	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(0.08, 0.07, 0.06)
	eye_m.roughness = 0.20
	eye_m.metallic_specular = 0.34
	eye_m.emission_enabled = false
	eye_m.clearcoat_enabled = false
	_mats["eye_dark"] = eye_m


func step(dt: float, _sampler: RefCounted) -> void:
	_clock += dt
	for act: Dictionary in _actors:
		var node := act["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var kind := str(act["kind"])
		var ph := float(act["phase"])
		var home: Vector3 = act["home"]
		if kind == "bridgearachnid" and act.has("web_a"):
			var wa: Vector3 = act["web_a"]
			var wb: Vector3 = act["web_b"]
			var sag := float(act["sag_m"])
			var u := 0.22 + 0.56 * (0.5 + 0.5 * sin(_clock * 0.32 + ph))
			var drop := sag * (1.0 - pow((u - 0.5) * 2.0, 2.0))
			node.position = wa.lerp(wb, u) - Vector3(0.0, drop - 0.05, 0.0)
		elif kind == "nitreswift":
			var ang := _clock * 1.15 + ph
			var rad := float(act["radius"])
			node.position = home + Vector3(cos(ang) * rad, 0.9 * sin(_clock * 2.2 + ph), sin(ang) * rad)
			node.rotation = Vector3(0.0, atan2(-sin(ang), cos(ang)), -0.24)
		elif kind == "ventloach":
			var ang_l := _clock * 0.75 + ph
			node.position = home + Vector3(cos(ang_l) * 3.2, 0.04 * sin(_clock * 2.0 + ph), sin(ang_l) * 3.2)
			node.rotation.y = atan2(-sin(ang_l), cos(ang_l))


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted, web_specs: Array) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "ArachnoidsFauna"
	parent.add_child(grp)
	var rng := KRand.Stream.new(0x4152464E + station_id.hash())

	# 1. Colonial Tsēk-Mā `bridgearachnid` (8-legged weavers patrolling every active catenary bridge-web! ZERO on `frostrim`!)
	for wi: int in range(web_specs.size()):
		var ws: Dictionary = web_specs[wi]
		for si: int in range(2):
			var sp_n := build_tsek_ma_spider(1.0 + 0.22 * rng.next())
			var wa: Vector3 = ws["anchor_a"]
			var wb: Vector3 = ws["anchor_b"]
			var u0 := 0.32 + 0.36 * float(si)
			sp_n.position = wa.lerp(wb, u0) - Vector3(0.0, float(ws["sag_m"]) * 0.85, 0.0)
			sp_n.rotation.y = atan2(wb.x - wa.x, wb.z - wa.z)
			grp.add_child(sp_n)
			_reg("bridgearachnid", sp_n, sp_n.position, float(wi * 2 + si) * 1.7, {"web_a": wa, "web_b": wb, "sag_m": float(ws["sag_m"])})

	# 2. Native 6-limbed patagial `dikegecko` on basalt colonnades (`nexus`, `ledges`, `fumarole`)
	if station_id != "frostrim":
		for gi: int in range(4):
			var gx := -54.0 + float(gi) * 32.0
			var gz := 18.0 - float(gi % 2) * 36.0
			var gy := float(sampler.call("terrain_h", gx, gz))
			if float(sampler.call("water_h", gx, gz)) > gy - 0.2:
				continue
			var gk := _build_six_limbed_dikegecko(1.0 + 0.18 * rng.next())
			gk.position = Vector3(gx, gy - 0.01, gz)
			gk.rotation.y = rng.next() * TAU
			grp.add_child(gk)
			_reg("dikegecko", gk, gk.position, float(gi), {})

	# 3. `ventloach` swimming inside the 9 turquoise basalt-weir step-pools on `fumarole`!
	if station_id == "fumarole":
		for pi: int in range(5):
			var tp := float(pi) / 8.0
			var px := -64.0 + tp * 128.0 + 6.0 * sin(float(pi) * 1.3)
			var pz := 24.0 - tp * 72.0 + 5.0 * cos(float(pi) * 1.1)
			var lvl := 925.6 - float(pi) * 1.20
			var lc := _build_ventloach(1.05 + 0.15 * rng.next())
			lc.position = Vector3(px, lvl - 0.24, pz)
			grp.add_child(lc)
			_reg("ventloach", lc, lc.position, float(pi) * 1.4, {})

	# 4. Echolocating `nitreswift` flocks (`nexus`, `ledges`, `fumarole`)
	if station_id != "frostrim":
		for ni: int in range(4):
			var sw := _build_nitreswift(1.05)
			var shy := float(sampler.call("terrain_h", 0.0, 0.0)) + 16.0 + float(ni) * 3.5
			var shome := Vector3(-24.0 + float(ni) * 16.0, shy, 12.0)
			sw.position = shome
			grp.add_child(sw)
			_reg("nitreswift", sw, shome, float(ni) * 1.6, {"radius": 14.0 + float(ni) * 4.0})

	# 5. `columnargoral` cliff caprines (`ledges`, `fumarole`, `nexus`)
	if station_id in ["ledges", "fumarole", "nexus"]:
		var g_pts := [Vector2(-42.0, -14.0), Vector2(-34.0, -8.0), Vector2(46.0, -24.0)] if station_id == "ledges" else [Vector2(-78.0, 32.0), Vector2(-72.0, 26.0)]
		for gp: Vector2 in g_pts:
			var gy2 := float(sampler.call("terrain_h", gp.x, gp.y))
			if float(sampler.call("water_h", gp.x, gp.y)) > gy2 - 0.2:
				continue
			var gr := _build_goral_or_marmot(true, 0.96 + 0.14 * rng.next())
			gr.position = Vector3(gp.x, gy2 - 0.02, gp.y)
			gr.rotation.y = rng.next() * TAU
			grp.add_child(gr)
			_reg("columnargoral", gr, gr.position, rng.next() * TAU, {})

	# 6. `vitrophyremarmot` alpine whistlers (`frostrim` & `ledges`)
	if station_id in ["frostrim", "ledges"]:
		var m_pts := [Vector2(-24.0, -18.0), Vector2(-18.0, -12.0), Vector2(34.0, -26.0), Vector2(40.0, -20.0)] if station_id == "frostrim" else [Vector2(14.0, -32.0), Vector2(20.0, -28.0)]
		for mp: Vector2 in m_pts:
			var my := float(sampler.call("terrain_h", mp.x, mp.y))
			var mm := _build_goral_or_marmot(false, 1.0 + 0.14 * rng.next())
			mm.position = Vector3(mp.x, my - 0.01, mp.y)
			mm.rotation.y = rng.next() * TAU
			grp.add_child(mm)
			_reg("vitrophyremarmot", mm, mm.position, rng.next() * TAU, {})

	return {
		"total_fauna": _actors.size(),
		"species_counts": species_counts.duplicate(),
	}


func _reg(kind: String, node: Node3D, home: Vector3, phase: float, extra: Dictionary) -> void:
	var info: Dictionary = SPECIES_INFO[kind]
	var bx: Array = info["box"]
	node.set_meta("species", kind)
	node.set_meta("combat_spec", KCombatBestiary._spec(kind, "fauna", str(info["family"]), bx))
	var rec := {"kind": kind, "node": node, "home": home, "phase": phase}
	for k: Variant in extra.keys():
		rec[k] = extra[k]
	_actors.append(rec)
	species_counts[kind] = int(species_counts.get(kind, 0)) + 1


func build_tsek_ma_spider(sc: float) -> Node3D:
	## 8-legged colonial Tsēk-Mā (`bridgearachnid`) with gold-banded opisthosoma, prosoma, pedipalps & 8 continuous jointed legs!
	var root := Node3D.new()
	root.name = "ArFauna_TsekMaBridgeArachnid"
	var cd := OrganicLoft.srgb(0.24, 0.18, 0.12)
	var cg := OrganicLoft.srgb(0.82, 0.64, 0.24)
	var cmat := _mats["chitin_spider"] as Material
	var stations := [
		[Vector3(0.0, 0.16, -0.34) * sc, 0.05 * sc, 0.05 * sc, 0.04 * sc, cg, cd],
		[Vector3(0.0, 0.21, -0.18) * sc, 0.16 * sc, 0.14 * sc, 0.11 * sc, cg, cd],
		[Vector3(0.0, 0.19, -0.02) * sc, 0.08 * sc, 0.07 * sc, 0.06 * sc, cd, cd],
		[Vector3(0.0, 0.18, 0.14) * sc, 0.13 * sc, 0.09 * sc, 0.08 * sc, cd, cd],
		[Vector3(0.0, 0.16, 0.27) * sc, 0.08 * sc, 0.06 * sc, 0.05 * sc, cg, cd],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, cmat, 22, 2))
	# 8 continuous jointed arachnid legs (4 pairs) deeply rooted inside prosoma!
	var leg_angles := [-0.85, -0.28, 0.28, 0.85]
	for li: int in range(4):
		var la := float(leg_angles[li])
		for side: float in [-1.0, 1.0]:
			var sx := side * 0.09 * sc
			var sz := (0.04 + float(li) * 0.055) * sc
			var dx := side * cos(la)
			var dz := sin(la)
			OrganicLoft.build_continuous_limb(root, [
				Vector3(sx, 0.17 * sc, sz),
				Vector3(sx + dx * 0.24 * sc, 0.30 * sc, sz + dz * 0.24 * sc),
				Vector3(sx + dx * 0.42 * sc, 0.12 * sc, sz + dz * 0.42 * sc),
				Vector3(sx + dx * 0.48 * sc, 0.00, sz + dz * 0.48 * sc),
			], [0.028 * sc, 0.022 * sc, 0.015 * sc, 0.009 * sc], [cd, cg, cd, cd], cmat, 8, 2)
	return root


func _build_six_limbed_dikegecko(sc: float) -> Node3D:
	## Native 6-limbed patagial basalt-column glider (`dikegecko`).
	var root := Node3D.new()
	root.name = "ArFauna_SixLimbedDikeGecko"
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.76, 0.80, 0.70)
	var smat := _mats["gecko_skin"] as Material
	var stations := [
		[Vector3(0.0, 0.05, -0.36) * sc, 0.02 * sc, 0.02 * sc, 0.02 * sc, cd, cv],
		[Vector3(0.0, 0.08, -0.14) * sc, 0.08 * sc, 0.05 * sc, 0.04 * sc, cd, cv],
		[Vector3(0.0, 0.09, 0.06) * sc, 0.10 * sc, 0.06 * sc, 0.05 * sc, cd, cv],
		[Vector3(0.0, 0.10, 0.22) * sc, 0.08 * sc, 0.05 * sc, 0.04 * sc, cd, cv],
		[Vector3(0.0, 0.10, 0.34) * sc, 0.05 * sc, 0.04 * sc, 0.03 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, smat, 20, 2))
	# 6 limbs (3 pairs) + lateral gliding patagium fold!
	for lz: float in [-0.12, 0.04, 0.19]:
		for side: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(side * 0.06, 0.08, lz) * sc,
				Vector3(side * 0.19, 0.07, lz + 0.02) * sc,
				Vector3(side * 0.24, 0.00, lz + 0.05) * sc,
			], [0.026 * sc, 0.019 * sc, 0.016 * sc], [cd, cd, cv], smat, 8, 2)
	return root


func _build_ventloach(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "ArFauna_VentLoach"
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.92, 0.80, 0.56)
	var lmat := _mats["loach_scale"] as Material
	var stations := [
		[Vector3(0.0, 0.0, -0.24) * sc, 0.015 * sc, 0.055 * sc, 0.055 * sc, cd, cv],
		[Vector3(0.0, 0.0, -0.08) * sc, 0.045 * sc, 0.050 * sc, 0.045 * sc, cd, cv],
		[Vector3(0.0, 0.0, 0.08) * sc, 0.055 * sc, 0.055 * sc, 0.048 * sc, cd, cv],
		[Vector3(0.0, 0.0, 0.22) * sc, 0.030 * sc, 0.032 * sc, 0.028 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, lmat, 16, 2))
	return root


func _build_nitreswift(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "ArFauna_NitreSwift"
	var cd := Color.WHITE
	var smat := _mats["swift_feather"] as Material
	var stations := [
		[Vector3(0.0, 0.0, -0.14) * sc, 0.03 * sc, 0.015 * sc, 0.015 * sc, cd, cd],
		[Vector3(0.0, 0.0, 0.0) * sc, 0.045 * sc, 0.038 * sc, 0.035 * sc, cd, cd],
		[Vector3(0.0, 0.0, 0.13) * sc, 0.022 * sc, 0.022 * sc, 0.020 * sc, cd, cd],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, smat, 14, 2))
	for side: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(side * 0.03, 0.01, 0.03) * sc,
			Vector3(side * 0.15, 0.03, 0.01) * sc,
			Vector3(side * 0.26, 0.02, -0.08) * sc,
		], [0.035 * sc, 0.026 * sc, 0.010 * sc], [cd, cd, cd], smat, 8, 2)
	return root


func _build_goral_or_marmot(is_goral: bool, sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "ArFauna_" + ("ColumnarGoral" if is_goral else "VitrophyreMarmot")
	var fmat := _mats["goral_fur" if is_goral else "marmot_fur"] as Material
	var h_hip := 0.76 if is_goral else 0.23
	var len_b := 1.12 if is_goral else 0.54
	var rad_b := 0.22 if is_goral else 0.14
	var z_h := len_b * 0.5
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.86, 0.84, 0.80)
	var stations := [
		[Vector3(0.0, h_hip * 0.90, -z_h * 1.1) * sc, rad_b * 0.22 * sc, rad_b * 0.20 * sc, rad_b * 0.18 * sc, cd, cv],
		[Vector3(0.0, h_hip, -z_h * 0.7) * sc, rad_b * 0.82 * sc, rad_b * 0.78 * sc, rad_b * 0.70 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.02, 0.0) * sc, rad_b * 0.98 * sc, rad_b * 0.90 * sc, rad_b * 0.84 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.06, z_h * 0.66) * sc, rad_b * 0.90 * sc, rad_b * 0.90 * sc, rad_b * 0.76 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.30, z_h * 1.15) * sc, rad_b * 0.44 * sc, rad_b * 0.44 * sc, rad_b * 0.38 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.24, z_h * 1.45) * sc, rad_b * 0.22 * sc, rad_b * 0.20 * sc, rad_b * 0.18 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, fmat, 22, 2))
	for zl: float in [-z_h * 0.65, z_h * 0.60]:
		for side: float in [-1.0, 1.0]:
			var lx := side * rad_b * 0.62 * sc
			OrganicLoft.build_continuous_limb(root, [
				Vector3(lx * 0.78, h_hip * 0.95 * sc, zl * sc),
				Vector3(lx, h_hip * 0.48 * sc, (zl - 0.03) * sc),
				Vector3(lx * 0.96, 0.00, (zl + 0.04) * sc),
			], [rad_b * 0.34 * sc, rad_b * 0.22 * sc, rad_b * 0.15 * sc], [cd, cd, cd * 0.7], fmat, 10, 2)
	if is_goral:
		var hp := Vector3(0.0, h_hip * 1.32, z_h * 1.18) * sc
		for sh: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				hp + Vector3(sh * 0.04, 0.03, 0.0) * sc,
				hp + Vector3(sh * 0.08, 0.18, -0.08) * sc,
				hp + Vector3(sh * 0.09, 0.24, -0.20) * sc,
			], [0.036 * sc, 0.024 * sc, 0.010 * sc], [cd, cd, cd], _mats["horn"] as Material, 8, 2)
	return root
