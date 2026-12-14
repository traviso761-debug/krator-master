extends RefCounted
## NE Outer Wall ("Glass-Skarn Bastion") Terrestrial & Native 6-Limbed Hexapod Fauna
## (`godot/neouterwall/nw_fauna.gd`).
##
## Implements all 9 canonical NE Outer Wall species (`0` bioluminescence, `roughness >= 0.58`, `0` disconnected limbs):
##   Terrestrial (6):
##     1. `ridge_ibex`        — Banded-skarn & fault-mirror crag caprine (`vitreous`, `garnet`, `shoulder`, `steam`)
##     2. `ostrich`           — Coyote riding & plume ratite (`shoulder`, `vitreous`)
##     3. `runnerbird`        — Coyote Trickster road-cuckoo (`vitreous`, `shoulder`, `garnet`)
##     4. `goldbird`          — Sacred golden Phoenix raptor soaring overhead (`vitreous`, `steam`, `shoulder`)
##     5. `plateau_viscacha`  — High-skarn boulder chinchillid (`badlands`, `garnet`, `shoulder`)
##     6. `steam_newt`        — Hydrothermal warm-margin amphibian (`vitreous`, `garnet`, `steam`)
##   Native 6-Limbed Hexapods (3):
##     7. `cavern_leaper`     — Pale 6-limbed troglophile hexapod in `cave` Marble Hall + `steam` & `portal` mouths!
##     8. `cinder_crawler`    — 6-limbed armoured sinter-margin grazer (`vitreous`, `garnet`, `steam`)
##     9. `frost_trunker`     — Shaggy 6-limbed alpine snow/tundra browser (`badlands`, `portal`)

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")

const SPECIES_INFO: Dictionary = {
	"ridge_ibex": {"family": "grazer", "box": [0.64, 1.32, 1.56]},
	"ostrich": {"family": "grazer", "box": [0.85, 2.25, 1.48]},
	"runnerbird": {"family": "cat", "box": [0.36, 0.52, 0.86]},
	"goldbird": {"family": "cat", "box": [2.35, 0.48, 1.28]},
	"plateau_viscacha": {"family": "grazer", "box": [0.34, 0.36, 0.64]},
	"steam_newt": {"family": "lizard", "box": [0.28, 0.16, 0.62]},
	"cavern_leaper": {"family": "crab", "box": [0.76, 0.58, 0.92]},
	"cinder_crawler": {"family": "crab", "box": [0.74, 0.44, 0.98]},
	"frost_trunker": {"family": "grazer", "box": [1.18, 1.48, 1.92]},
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
	_mats["ibex_fur"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.48, 0.42, 0.35), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["frost_fur"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.76, 0.75, 0.72), 0.88, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["plumage_dark"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.24, 0.22, 0.20), 0.82, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["plumage_gold"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tex_fn, Color(0.86, 0.62, 0.18), 0.66, 0.06, Vector3(2.2, 2.2, 2.2), true)
	_mats["newt_skin"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.20, 0.34, 0.26), 0.62, 0.0, Vector3(2.6, 2.6, 2.6), true)
	_mats["troglophile_chitin"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.76, 0.73, 0.68), 0.68, 0.02, Vector3(2.2, 2.2, 2.2), true)
	_mats["cinder_chitin"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.32, 0.22, 0.17), 0.66, 0.04, Vector3(2.2, 2.2, 2.2), true)
	_mats["horn"] = OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color(0.26, 0.24, 0.21), 0.72, 0.0, Vector3(2.2, 2.2, 2.2), true)

	for mk: String in _mats.keys():
		var sm := _mats[mk] as StandardMaterial3D
		if sm != null:
			sm.vertex_color_use_as_albedo = true
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.14


func _reg(kind: String, node: Node3D, home: Vector3, phase: float, extra: Dictionary = {}) -> void:
	var info: Dictionary = SPECIES_INFO[kind]
	var spec: Dictionary = KCombatBestiary._spec(kind, "fauna", str(info["family"]), info["box"] as Array)
	node.set_meta("combat_spec", spec)
	node.set_meta("species", kind)
	var rec := {"kind": kind, "node": node, "home": home, "phase": phase}
	for k: String in extra.keys():
		rec[k] = extra[k]
	_actors.append(rec)
	species_counts[kind] = int(species_counts.get(kind, 0)) + 1


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for act: Dictionary in _actors:
		var node := act["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var kind := str(act["kind"])
		var ph := float(act["phase"])
		var home: Vector3 = act["home"]
		if kind == "goldbird":
			var ang := _clock * 0.28 + ph
			var rad := float(act.get("radius", 46.0))
			node.position = home + Vector3(cos(ang) * rad, 2.2 * sin(_clock * 0.7 + ph), sin(ang) * rad)
			node.rotation = Vector3(0.0, atan2(-sin(ang), cos(ang)), -0.18)
		elif kind in ["runnerbird", "cavern_leaper", "cinder_crawler"] and sampler != null:
			var ang2 := _clock * 0.35 + ph
			var r2 := 4.5 if kind != "cavern_leaper" else 3.2
			var nx := home.x + cos(ang2) * r2
			var nz := home.z + sin(ang2) * r2
			var ny := float(sampler.call("terrain_h", nx, nz))
			if float(sampler.call("water_h", nx, nz)) <= ny - 0.1:
				node.position = Vector3(nx, ny, nz)
				node.rotation.y = atan2(-sin(ang2), cos(ang2))


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "NeOuterWallFauna"
	parent.add_child(grp)
	var rng := KRand.Stream.new(0x4E57464E + station_id.hash())

	if station_id == "cave":
		# Subterranean Marble Hall: exclusively pale 6-limbed troglophile `cavern_leaper`s (`0` surface birds/grazers!)
		var pts := [
			Vector2(-42.0, 14.0), Vector2(-18.0, -12.0), Vector2(8.0, 18.0),
			Vector2(22.0, -16.0), Vector2(-28.0, 32.0), Vector2(14.0, -34.0),
			Vector2(-52.0, -18.0), Vector2(4.0, -4.0),
		]
		for i: int in range(pts.size()):
			var p: Vector2 = pts[i]
			var py := float(sampler.call("terrain_h", p.x, p.y))
			var lp := _build_hexapod("cavern_leaper", 0.92 + 0.25 * rng.next())
			lp.position = Vector3(p.x, py, p.y)
			lp.rotation.y = rng.next() * TAU
			grp.add_child(lp)
			_reg("cavern_leaper", lp, lp.position, float(i) * 1.3)
		return {"total_fauna": _actors.size(), "species_counts": species_counts.duplicate()}

	# Surface stations: ecologically zoned terrestrial + native 6-limbed hexapod guilds
	var roster: Array = []
	if station_id in ["vitreous", "garnet"]:
		roster = [
			["ridge_ibex", 4], ["runnerbird", 3], ["ostrich", 2],
			["steam_newt", 4], ["cinder_crawler", 4], ["goldbird", 2],
		]
	elif station_id == "steam":
		roster = [
			["ridge_ibex", 3], ["steam_newt", 4], ["cinder_crawler", 4],
			["cavern_leaper", 3], ["goldbird", 2],
		]
	elif station_id == "shoulder":
		roster = [
			["ostrich", 4], ["runnerbird", 3], ["ridge_ibex", 4],
			["plateau_viscacha", 4], ["goldbird", 2],
		]
	elif station_id == "badlands":
		roster = [
			["frost_trunker", 4], ["plateau_viscacha", 5], ["ridge_ibex", 3],
		]
	elif station_id == "portal":
		roster = [
			["frost_trunker", 4], ["cavern_leaper", 3],
		]

	for rec: Array in roster:
		var sp := str(rec[0])
		var cnt := int(rec[1])
		for ci: int in range(cnt):
			var sc := 0.90 + 0.22 * rng.next()
			if sp == "goldbird":
				var gb := _build_bird("goldbird", sc)
				var gy0 := float(sampler.call("terrain_h", 0.0, 0.0)) + 34.0 + float(ci) * 8.0
				gb.position = Vector3(-18.0 + float(ci) * 32.0, gy0, -12.0)
				grp.add_child(gb)
				_reg("goldbird", gb, Vector3(0.0, gy0, 0.0), float(ci) * 2.4, {"radius": 44.0 + float(ci) * 14.0})
				continue

			var px := 0.0
			var pz := 0.0
			var found := false
			for att: int in range(18):
				if sp == "cavern_leaper":
					# Hug the `steam` or `portal` cave mouth threshold!
					var base_z := -72.0 if station_id == "steam" else -54.0
					px = (rng.next() * 2.0 - 1.0) * 24.0
					pz = base_z + rng.next() * 16.0
				elif sp in ["steam_newt", "cinder_crawler"]:
					px = -20.0 + (rng.next() * 2.0 - 1.0) * 75.0
					pz = 12.0 + (rng.next() * 2.0 - 1.0) * 65.0
				else:
					px = (rng.next() * 2.0 - 1.0) * 170.0
					pz = (rng.next() * 2.0 - 1.0) * 170.0
				var py2 := float(sampler.call("terrain_h", px, pz))
				var wy2 := float(sampler.call("water_h", px, pz))
				if wy2 <= py2 - 0.15:
					found = true
					break
			if not found:
				continue

			var py_f := float(sampler.call("terrain_h", px, pz))
			var actor: Node3D = null
			if sp in ["cavern_leaper", "cinder_crawler", "frost_trunker"]:
				actor = _build_hexapod(sp, sc)
			elif sp in ["ostrich", "runnerbird"]:
				actor = _build_bird(sp, sc)
			elif sp == "steam_newt":
				actor = _build_steam_newt(sc)
			else:
				actor = _build_quadruped(sp, sc)
			actor.position = Vector3(px, py_f, pz)
			actor.rotation.y = rng.next() * TAU
			grp.add_child(actor)
			_reg(sp, actor, actor.position, rng.next() * TAU)

	return {"total_fauna": _actors.size(), "species_counts": species_counts.duplicate()}


func _build_hexapod(kind: String, sc: float) -> Node3D:
	## Continuous 24-seg Catmull-Rom torso + 6 rooted 3-joint limbs (3 pairs -> genuine Krator native hexapod clade!).
	var root := Node3D.new()
	root.name = "NwHexapod_" + kind
	var is_trunker := (kind == "frost_trunker")
	var is_leaper := (kind == "cavern_leaper")
	var mat := _mats["frost_fur" if is_trunker else ("troglophile_chitin" if is_leaper else "cinder_chitin")] as Material
	var h_hip := (0.98 if is_trunker else (0.38 if is_leaper else 0.28))
	var len_b := (1.58 if is_trunker else (0.76 if is_leaper else 0.84))
	var rad_b := (0.38 if is_trunker else (0.16 if is_leaper else 0.22))
	var zh := len_b * 0.5
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.84, 0.82, 0.78)
	var stations := [
		[Vector3(0.0, h_hip * 0.86, -zh * 1.12) * sc, rad_b * 0.24 * sc, rad_b * 0.22 * sc, rad_b * 0.20 * sc, cd, cv],
		[Vector3(0.0, h_hip, -zh * 0.65) * sc, rad_b * 0.88 * sc, rad_b * 0.82 * sc, rad_b * 0.72 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.04, 0.0) * sc, rad_b * 1.02 * sc, rad_b * 0.94 * sc, rad_b * 0.84 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.02, zh * 0.65) * sc, rad_b * 0.86 * sc, rad_b * 0.84 * sc, rad_b * 0.74 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.16, zh * 1.15) * sc, rad_b * 0.48 * sc, rad_b * 0.44 * sc, rad_b * 0.40 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 22, 2))

	# 6 continuous limbs (3 pairs) deeply rooted inside the body spline!
	for pair_i: int in range(3):
		var zl := lerpf(-zh * 0.62, zh * 0.58, float(pair_i) / 2.0)
		var knee_lift := 0.24 if (is_leaper and pair_i == 0) else 0.04
		for side: float in [-1.0, 1.0]:
			var hip_x := side * rad_b * 0.58 * sc
			var knee_x := side * (rad_b * 1.25 + (0.20 if not is_trunker else 0.08)) * sc
			var foot_x := side * (rad_b * 1.15 + (0.26 if not is_trunker else 0.06)) * sc
			OrganicLoft.build_continuous_limb(root, [
				Vector3(hip_x, h_hip * 0.92 * sc, zl * sc),
				Vector3(knee_x, (h_hip * 0.55 + knee_lift) * sc, (zl - 0.04) * sc),
				Vector3(foot_x, 0.0, (zl + 0.03) * sc),
			], [rad_b * 0.28 * sc, rad_b * 0.19 * sc, rad_b * 0.12 * sc], [cd, cd, cv], mat, 10, 2)

	if is_leaper:
		# Pair of long sensory cave antennae rooted in head capsule
		var head_p := Vector3(0.0, h_hip * 1.16, zh * 1.12) * sc
		for sa: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				head_p + Vector3(sa * 0.03, 0.02, 0.0) * sc,
				head_p + Vector3(sa * 0.16, 0.18, 0.24) * sc,
				head_p + Vector3(sa * 0.28, 0.12, 0.52) * sc,
			], [0.022 * sc, 0.014 * sc, 0.006 * sc], [cd, cd, cd], mat, 7, 2)
	elif is_trunker:
		# Prehensile warm-air-warming alpine trunk
		var hp := Vector3(0.0, h_hip * 1.14, zh * 1.12) * sc
		OrganicLoft.build_continuous_limb(root, [
			hp, hp + Vector3(0.0, -0.22, 0.28) * sc, hp + Vector3(0.0, -0.52, 0.34) * sc,
		], [0.14 * sc, 0.10 * sc, 0.065 * sc], [cd, cd, cv], mat, 10, 2)
	return root


func _build_quadruped(kind: String, sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "NwQuad_" + kind
	var is_ibex := (kind == "ridge_ibex")
	var mat := _mats["ibex_fur"] as Material
	var h_hip := 0.86 if is_ibex else 0.22
	var len_b := 1.24 if is_ibex else 0.48
	var rad_b := 0.24 if is_ibex else 0.13
	var zh := len_b * 0.5
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.85, 0.82, 0.78)
	var stations := [
		[Vector3(0.0, h_hip * 0.90, -zh * 1.15) * sc, rad_b * 0.22 * sc, rad_b * 0.20 * sc, rad_b * 0.18 * sc, cd, cv],
		[Vector3(0.0, h_hip, -zh * 0.68) * sc, rad_b * 0.84 * sc, rad_b * 0.80 * sc, rad_b * 0.72 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.03, 0.0) * sc, rad_b * 0.98 * sc, rad_b * 0.92 * sc, rad_b * 0.84 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.06, zh * 0.66) * sc, rad_b * 0.90 * sc, rad_b * 0.88 * sc, rad_b * 0.76 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.34, zh * 1.16) * sc, rad_b * 0.44 * sc, rad_b * 0.42 * sc, rad_b * 0.38 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.28, zh * 1.44) * sc, rad_b * 0.22 * sc, rad_b * 0.20 * sc, rad_b * 0.18 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 22, 2))
	for zl: float in [-zh * 0.65, zh * 0.60]:
		for side: float in [-1.0, 1.0]:
			var lx := side * rad_b * 0.60 * sc
			OrganicLoft.build_continuous_limb(root, [
				Vector3(lx * 0.8, h_hip * 0.94 * sc, zl * sc),
				Vector3(lx, h_hip * 0.48 * sc, (zl - 0.03) * sc),
				Vector3(lx * 0.96, 0.0, (zl + 0.04) * sc),
			], [rad_b * 0.32 * sc, rad_b * 0.20 * sc, rad_b * 0.14 * sc], [cd, cd, cv], mat, 10, 2)
	if is_ibex:
		var hp := Vector3(0.0, h_hip * 1.36, zh * 1.18) * sc
		for sh: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				hp + Vector3(sh * 0.04, 0.03, 0.0) * sc,
				hp + Vector3(sh * 0.11, 0.34, -0.14) * sc,
				hp + Vector3(sh * 0.14, 0.22, -0.44) * sc,
			], [0.052 * sc, 0.036 * sc, 0.014 * sc], [cd, cd, cd], _mats["horn"] as Material, 8, 2)
	return root


func _build_bird(kind: String, sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "NwBird_" + kind
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.90, 0.86, 0.78)
	if kind == "goldbird":
		var gmat := _mats["plumage_gold"] as Material
		var stations := [
			[Vector3(0.0, 0.0, -0.78) * sc, 0.12 * sc, 0.04 * sc, 0.04 * sc, cd, cv],
			[Vector3(0.0, 0.0, -0.15) * sc, 0.18 * sc, 0.14 * sc, 0.12 * sc, cd, cv],
			[Vector3(0.0, 0.02, 0.26) * sc, 0.16 * sc, 0.14 * sc, 0.12 * sc, cd, cv],
			[Vector3(0.0, 0.05, 0.56) * sc, 0.07 * sc, 0.07 * sc, 0.06 * sc, cd, cv],
		]
		root.add_child(OrganicLoft.loft_organic_body(stations, gmat, 18, 2))
		for sw: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(sw * 0.10, 0.02, 0.12) * sc,
				Vector3(sw * 0.68, 0.12, 0.06) * sc,
				Vector3(sw * 1.24, 0.04, -0.16) * sc,
			], [0.14 * sc, 0.10 * sc, 0.03 * sc], [cd, cd, cv], gmat, 8, 2)
		return root

	var is_ost := (kind == "ostrich")
	var bmat := _mats["plumage_dark"] as Material
	var hip_y := 1.18 if is_ost else 0.26
	var r_b := 0.34 if is_ost else 0.10
	var l_b := 0.92 if is_ost else 0.44
	var stations2 := [
		[Vector3(0.0, hip_y * 1.02, -l_b * 0.62) * sc, r_b * 0.35 * sc, r_b * 0.28 * sc, r_b * 0.24 * sc, cd, cv],
		[Vector3(0.0, hip_y, 0.0) * sc, r_b * sc, r_b * 0.90 * sc, r_b * 0.85 * sc, cd, cv],
		[Vector3(0.0, hip_y * 1.12, l_b * 0.48) * sc, r_b * 0.52 * sc, r_b * 0.50 * sc, r_b * 0.46 * sc, cd, cv],
		[Vector3(0.0, hip_y * (1.82 if is_ost else 1.52), l_b * 0.66) * sc, r_b * 0.22 * sc, r_b * 0.22 * sc, r_b * 0.20 * sc, cd, cv],
		[Vector3(0.0, hip_y * (1.80 if is_ost else 1.50), l_b * 0.86) * sc, r_b * 0.10 * sc, r_b * 0.09 * sc, r_b * 0.08 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations2, bmat, 20, 2))
	for sl: float in [-1.0, 1.0]:
		var lx2 := sl * r_b * 0.48 * sc
		OrganicLoft.build_continuous_limb(root, [
			Vector3(lx2, hip_y * 0.92 * sc, 0.0),
			Vector3(lx2 * 1.05, hip_y * 0.48 * sc, -0.05 * sc),
			Vector3(lx2, 0.0, 0.04 * sc),
		], [r_b * 0.22 * sc, r_b * 0.12 * sc, r_b * 0.08 * sc], [cd, cv, cv], _mats["horn"] as Material, 8, 2)
	return root


func _build_steam_newt(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "NwSteamNewt"
	var nmat := _mats["newt_skin"] as Material
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.86, 0.62, 0.24)
	var stations := [
		[Vector3(0.0, 0.05, -0.34) * sc, 0.016 * sc, 0.028 * sc, 0.022 * sc, cd, cv],
		[Vector3(0.0, 0.07, -0.10) * sc, 0.068 * sc, 0.056 * sc, 0.048 * sc, cd, cv],
		[Vector3(0.0, 0.07, 0.12) * sc, 0.074 * sc, 0.058 * sc, 0.050 * sc, cd, cv],
		[Vector3(0.0, 0.08, 0.28) * sc, 0.052 * sc, 0.042 * sc, 0.036 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, nmat, 16, 2))
	for zl: float in [-0.08, 0.12]:
		for side: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(side * 0.05, 0.06, zl) * sc,
				Vector3(side * 0.14, 0.04, zl + 0.02) * sc,
				Vector3(side * 0.17, 0.0, zl + 0.04) * sc,
			], [0.022 * sc, 0.016 * sc, 0.012 * sc], [cd, cd, cv], nmat, 8, 2)
	return root
