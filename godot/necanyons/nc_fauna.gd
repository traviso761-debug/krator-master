extends RefCounted
## NE Canyons ("ne rim") Dense-Air Flyer, Beast-Rider & Native 6-Limbed Hexapod Fauna
## (`godot/necanyons/nc_fauna.gd`).
##
## Implements all 9 canonical NE Canyons fauna species (`roughness >= 0.58`, `0` disconnected limbs):
##   Dense-Air Flyers, Beast-Rider Mounts & Nocturnal Pollinators (5):
##     1. `sky_ray`                  — 14 m-span dense-air aerial manta flyer (`canyons`, `benches`, `fort-kreia` 1.40 atm ceiling!)
##     2. `wingclaw_archaeopteryx`   — Feathered red-cliff glider (`canyons`, `benches`, `fort-kreia`)
##     3. `draught_millipede`        — *Longcrawler* multi-segment armoured Beast-Rider haul-beast (`canyons`, `savanna`, `fort-kreia`)
##     4. `threehorn`                — Ceratopsian-horned spinifex grazer (`savanna`, `fort-kreia`)
##     5. `atlas_moth`               — Giant nocturnal silk-moth drawn to glowing `monkeycup` lures (`canyons`, `benches`, `savanna`)
##   Native 6-Limbed `centaur` / Glider Hexapods (4):
##     6. `fang_glider`              — 6-limbed arboreal patagial canyon glider (`canyons`, `benches`)
##     7. `rim_glider`               — 6-limbed orthoquartzite/sandstone cliff glider (`benches`, `fort-kreia`)
##     8. `bough_panther`            — 6-limbed gallery-canopy & sandstone-ledge ambusher (`canyons`, `savanna`)
##     9. `hookstalker`              — 6-limbed canyon-floor predator (`canyons`, `benches`, `savanna`)

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")

const SPECIES_INFO: Dictionary = {
	"sky_ray": {"family": "cat", "box": [11.5, 1.15, 7.2]},
	"wingclaw_archaeopteryx": {"family": "cat", "box": [1.35, 0.42, 0.96]},
	"draught_millipede": {"family": "crab", "box": [1.28, 0.92, 4.45]},
	"threehorn": {"family": "grazer", "box": [1.45, 1.85, 3.35]},
	"atlas_moth": {"family": "crab", "box": [0.46, 0.14, 0.34]},
	"fang_glider": {"family": "lizard", "box": [0.78, 0.32, 0.92]},
	"rim_glider": {"family": "lizard", "box": [0.74, 0.30, 0.88]},
	"bough_panther": {"family": "cat", "box": [0.76, 1.05, 1.92]},
	"hookstalker": {"family": "crab", "box": [0.92, 1.18, 1.86]},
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
	_mats["ray_hide"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.28, 0.34, 0.40), 0.64, 0.0, Vector3(1.6, 1.6, 1.6), true)
	_mats["feather_red"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.58, 0.26, 0.16), 0.80, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["milli_chitin"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.24, 0.18, 0.14), 0.62, 0.05, Vector3(2.0, 2.0, 2.0), true)
	_mats["threehorn_hide"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.46, 0.38, 0.28), 0.78, 0.0, Vector3(1.6, 1.6, 1.6), true)
	_mats["moth_wing"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tex_fn, Color(0.68, 0.42, 0.22), 0.74, 0.02, Vector3(2.4, 2.4, 2.4), true)
	_mats["hex_panther"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.32, 0.24, 0.18), 0.82, 0.0, Vector3(1.9, 1.9, 1.9), true)
	_mats["hex_glider"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.26, 0.44, 0.28), 0.66, 0.0, Vector3(2.4, 2.4, 2.4), true)
	_mats["horn"] = OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color(0.72, 0.68, 0.58), 0.70, 0.0, Vector3(2.2, 2.2, 2.2), true)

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


func step(dt: float, _sampler: RefCounted) -> void:
	_clock += dt
	for act: Dictionary in _actors:
		var node := act["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var kind := str(act["kind"])
		var ph := float(act["phase"])
		var home: Vector3 = act["home"]
		if kind == "sky_ray" and bool(act.get("flying", true)):
			var ang := _clock * 0.18 + ph
			var rad := float(act.get("radius", 68.0))
			node.position = home + Vector3(cos(ang) * rad, 3.5 * sin(_clock * 0.5 + ph), sin(ang) * rad)
			node.rotation = Vector3(0.0, atan2(-sin(ang), cos(ang)), -0.16)
		elif kind in ["wingclaw_archaeopteryx", "atlas_moth"]:
			var spd := 0.85 if kind == "wingclaw_archaeopteryx" else 1.45
			var rad2 := float(act.get("radius", 12.0))
			var ang2 := _clock * spd + ph
			node.position = home + Vector3(cos(ang2) * rad2, 0.7 * sin(_clock * 2.4 + ph), sin(ang2) * rad2)
			node.rotation.y = atan2(-sin(ang2), cos(ang2))


func spawn_station_fauna(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	monkeycup_positions: Array
) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "NeCanyonsFauna"
	parent.add_child(grp)
	var rng := KRand.Stream.new(0x4E43464E + station_id.hash())

	# 1. Soaring (and Fort Kreia perch-resting!) 14 m-span `sky_ray` dense-air manta flyers
	var n_rays := 3 if station_id in ["canyons", "fort-kreia"] else 2
	var y_center := float(sampler.call("terrain_h", 0.0, 0.0))
	for ri: int in range(n_rays):
		var sr := _build_sky_ray(0.92 + 0.18 * rng.next())
		if station_id == "fort-kreia" and ri == 0:
			# Saddled Beast-Rider `sky_ray` resting beside the perch frame at `(28, 34)`!
			var py_p := float(sampler.call("terrain_h", 18.0, 36.0))
			sr.position = Vector3(18.0, py_p + 0.55, 36.0)
			sr.rotation.y = 0.25
			grp.add_child(sr)
			_reg("sky_ray", sr, sr.position, 0.0, {"flying": false})
		else:
			var fy := y_center + (46.0 if station_id != "fort-kreia" else 30.0) + float(ri) * 12.0
			sr.position = Vector3(-24.0 + float(ri) * 28.0, fy, 12.0)
			grp.add_child(sr)
			_reg("sky_ray", sr, Vector3(0.0, fy, 0.0), float(ri) * 2.1, {"flying": true, "radius": 58.0 + float(ri) * 16.0})

	# 2. Nocturnal `atlas_moth` pollinators orbiting `monkeycup` stands
	var n_moths := mini(5, monkeycup_positions.size())
	for mi: int in range(n_moths):
		var mp: Vector3 = monkeycup_positions[mi * maxi(1, monkeycup_positions.size() / n_moths)]
		var moth := _build_wingclaw_or_moth(true, 1.0 + 0.2 * rng.next())
		moth.position = mp + Vector3(0.0, 0.6, 0.0)
		grp.add_child(moth)
		_reg("atlas_moth", moth, mp + Vector3(0.0, 0.6, 0.0), float(mi) * 1.4, {"radius": 2.4})

	# 3. Ground & cliff roster
	var roster: Array = []
	if station_id == "canyons":
		roster = [
			["draught_millipede", 2], ["wingclaw_archaeopteryx", 3],
			["fang_glider", 4], ["bough_panther", 3], ["hookstalker", 3],
		]
	elif station_id == "benches":
		roster = [
			["wingclaw_archaeopteryx", 3], ["fang_glider", 3],
			["rim_glider", 4], ["hookstalker", 3],
		]
	elif station_id == "savanna":
		roster = [
			["threehorn", 5], ["draught_millipede", 2],
			["bough_panther", 3], ["hookstalker", 3],
		]
	else:
		# `fort-kreia`
		roster = [
			["draught_millipede", 2], ["threehorn", 3],
			["wingclaw_archaeopteryx", 3], ["rim_glider", 4],
		]

	for rec: Array in roster:
		var sp := str(rec[0])
		var cnt := int(rec[1])
		for ci: int in range(cnt):
			var sc := 0.90 + 0.22 * rng.next()
			if sp == "wingclaw_archaeopteryx":
				var wc := _build_wingclaw_or_moth(false, sc)
				var wy0 := y_center + 14.0 + float(ci) * 4.5
				wc.position = Vector3(-30.0 + float(ci) * 26.0, wy0, -24.0)
				grp.add_child(wc)
				_reg(sp, wc, wc.position, float(ci) * 1.8, {"radius": 16.0})
				continue

			var px := 0.0
			var pz := 0.0
			var ok_pos := false
			for _att: int in range(20):
				if station_id == "fort-kreia":
					px = (rng.next() * 2.0 - 1.0) * 110.0
					pz = -85.0 + rng.next() * 125.0
				else:
					px = (rng.next() * 2.0 - 1.0) * 165.0
					pz = (rng.next() * 2.0 - 1.0) * 165.0
				var ty := float(sampler.call("terrain_h", px, pz))
				var wy := float(sampler.call("water_h", px, pz))
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.6)
				if wy <= ty - 0.15 and nrm.y > 0.72:
					ok_pos = true
					break
			if not ok_pos:
				continue

			var py := float(sampler.call("terrain_h", px, pz))
			var actor: Node3D = null
			if sp == "draught_millipede":
				actor = _build_draught_millipede(sc)
			elif sp == "threehorn":
				actor = _build_threehorn(sc)
			else:
				actor = _build_native_hexapod(sp, sc)
			actor.position = Vector3(px, py, pz)
			actor.rotation.y = rng.next() * TAU
			grp.add_child(actor)
			_reg(sp, actor, actor.position, rng.next() * TAU)

	return {"total_fauna": _actors.size(), "species_counts": species_counts.duplicate()}


func _build_sky_ray(sc: float) -> Node3D:
	## 14 m-span dense-air aerial manta-ray flyer (`sky_ray`): continuous diamond-foil Catmull-Rom body + swept pectoral wings & whip tail.
	var root := Node3D.new()
	root.name = "NcSkyRay"
	var mat := _mats["ray_hide"] as Material
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.86, 0.88, 0.90)
	var stations := [
		[Vector3(0.0, 0.0, -3.4) * sc, 0.05 * sc, 0.05 * sc, 0.04 * sc, cd, cv],
		[Vector3(0.0, 0.05, -1.2) * sc, 0.65 * sc, 0.28 * sc, 0.22 * sc, cd, cv],
		[Vector3(0.0, 0.08, 0.3) * sc, 1.35 * sc, 0.44 * sc, 0.34 * sc, cd, cv],
		[Vector3(0.0, 0.06, 1.7) * sc, 0.92 * sc, 0.32 * sc, 0.24 * sc, cd, cv],
		[Vector3(0.0, 0.04, 2.5) * sc, 0.42 * sc, 0.18 * sc, 0.14 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 22, 2))
	for side: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(side * 0.85, 0.08, 0.35) * sc,
			Vector3(side * 3.20, 0.26, 0.10) * sc,
			Vector3(side * 5.65, 0.05, -0.85) * sc,
		], [0.58 * sc, 0.34 * sc, 0.08 * sc], [cd, cd, cv], mat, 10, 3)
	return root


func _build_draught_millipede(sc: float) -> Node3D:
	## Multi-segment armoured Beast-Rider *Longcrawler* (`draught_millipede`): continuous 4.2 m segmented carapace + 10 pairs of rooted legs.
	var root := Node3D.new()
	root.name = "NcDraughtMillipede"
	var mat := _mats["milli_chitin"] as Material
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.76, 0.68, 0.56)
	var stations: Array = []
	for si: int in range(9):
		var u := float(si) / 8.0
		var pz := lerpf(-2.05, 2.05, u)
		var tap := sin(clampf(u * 0.88 + 0.06, 0.08, 0.94) * PI)
		var rx := (0.48 * tap + 0.14) * (1.0 + 0.08 * sin(float(si) * PI))
		stations.append([Vector3(0.0, 0.44, pz) * sc, rx * sc, rx * 0.78 * sc, rx * 0.52 * sc, cd, cv])
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 20, 2))
	for li: int in range(9):
		var zl := lerpf(-1.75, 1.75, float(li) / 8.0)
		for side: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(side * 0.34, 0.36, zl) * sc,
				Vector3(side * 0.58, 0.22, zl) * sc,
				Vector3(side * 0.54, 0.0, zl + 0.04) * sc,
			], [0.075 * sc, 0.052 * sc, 0.032 * sc], [cd, cd, cv], mat, 7, 1)
	return root


func _build_threehorn(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "NcThreehorn"
	var mat := _mats["threehorn_hide"] as Material
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.84, 0.80, 0.72)
	var stations := [
		[Vector3(0.0, 0.72, -1.65) * sc, 0.12 * sc, 0.12 * sc, 0.10 * sc, cd, cv],
		[Vector3(0.0, 0.98, -0.85) * sc, 0.48 * sc, 0.52 * sc, 0.44 * sc, cd, cv],
		[Vector3(0.0, 1.06, 0.0) * sc, 0.62 * sc, 0.64 * sc, 0.54 * sc, cd, cv],
		[Vector3(0.0, 1.04, 0.82) * sc, 0.56 * sc, 0.60 * sc, 0.48 * sc, cd, cv],
		[Vector3(0.0, 0.96, 1.32) * sc, 0.64 * sc, 0.68 * sc, 0.36 * sc, cd, cv],
		[Vector3(0.0, 0.78, 1.72) * sc, 0.26 * sc, 0.28 * sc, 0.22 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 22, 2))
	for zl: float in [-0.75, 0.72]:
		for side: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(side * 0.38, 0.92, zl) * sc,
				Vector3(side * 0.44, 0.46, zl - 0.04) * sc,
				Vector3(side * 0.42, 0.0, zl + 0.04) * sc,
			], [0.22 * sc, 0.16 * sc, 0.13 * sc], [cd, cd, cv], mat, 10, 2)
	# 2 brow horns + 1 nasal horn rooted inside skull/frill
	var hmat := _mats["horn"] as Material
	for sh: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(sh * 0.20, 1.24, 1.32) * sc,
			Vector3(sh * 0.28, 1.44, 1.66) * sc,
			Vector3(sh * 0.30, 1.52, 1.98) * sc,
		], [0.075 * sc, 0.048 * sc, 0.016 * sc], [cd, cd, cd], hmat, 8, 2)
	OrganicLoft.build_continuous_limb(root, [
		Vector3(0.0, 0.92, 1.64) * sc, Vector3(0.0, 1.14, 1.82) * sc,
	], [0.055 * sc, 0.016 * sc], [cd, cd], hmat, 7, 1)
	return root


func _build_wingclaw_or_moth(is_moth: bool, sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "NcAtlasMoth" if is_moth else "NcWingclawArchaeopteryx"
	var mat := _mats["moth_wing" if is_moth else "feather_red"] as Material
	var cd := Color.WHITE
	var span := 0.24 if is_moth else 0.68
	var bl := 0.16 if is_moth else 0.52
	var stations := [
		[Vector3(0.0, 0.0, -bl) * sc, 0.04 * sc, 0.02 * sc, 0.02 * sc, cd, cd],
		[Vector3(0.0, 0.0, 0.0) * sc, 0.07 * sc, 0.06 * sc, 0.05 * sc, cd, cd],
		[Vector3(0.0, 0.02, bl * 0.65) * sc, 0.04 * sc, 0.04 * sc, 0.03 * sc, cd, cd],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 14, 2))
	for side: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(side * 0.04, 0.01, 0.04) * sc,
			Vector3(side * span * 0.55, 0.06, 0.02) * sc,
			Vector3(side * span, 0.02, -0.10) * sc,
		], [0.08 * sc, 0.06 * sc, 0.02 * sc], [cd, cd, cd], mat, 8, 2)
	return root


func _build_native_hexapod(kind: String, sc: float) -> Node3D:
	## Native 6-limbed `centaur`/glider hexapods (`fang_glider`, `rim_glider`, `bough_panther`, `hookstalker`):
	## continuous Catmull-Rom body + 6 rooted limbs (3 pairs).
	var root := Node3D.new()
	root.name = "NcHexapod_" + kind
	var is_glider := kind in ["fang_glider", "rim_glider"]
	var mat := _mats["hex_glider" if is_glider else "hex_panther"] as Material
	var h_hip := 0.24 if is_glider else 0.72
	var len_b := 0.72 if is_glider else 1.46
	var rad_b := 0.14 if is_glider else 0.26
	var zh := len_b * 0.5
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.84, 0.82, 0.76)
	var stations := [
		[Vector3(0.0, h_hip * 0.85, -zh * 1.25) * sc, rad_b * 0.20 * sc, rad_b * 0.18 * sc, rad_b * 0.16 * sc, cd, cv],
		[Vector3(0.0, h_hip, -zh * 0.65) * sc, rad_b * 0.86 * sc, rad_b * 0.80 * sc, rad_b * 0.72 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.04, 0.0) * sc, rad_b * 1.00 * sc, rad_b * 0.92 * sc, rad_b * 0.82 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.08, zh * 0.66) * sc, rad_b * 0.88 * sc, rad_b * 0.86 * sc, rad_b * 0.76 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.32, zh * 1.15) * sc, rad_b * 0.48 * sc, rad_b * 0.44 * sc, rad_b * 0.40 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, mat, 20, 2))
	for pair_i: int in range(3):
		var zl := lerpf(-zh * 0.62, zh * 0.60, float(pair_i) / 2.0)
		for side: float in [-1.0, 1.0]:
			var hip_x := side * rad_b * 0.58 * sc
			var knee_x := side * (rad_b * 1.35 + (0.14 if is_glider else 0.06)) * sc
			OrganicLoft.build_continuous_limb(root, [
				Vector3(hip_x, h_hip * 0.92 * sc, zl * sc),
				Vector3(knee_x, h_hip * 0.52 * sc, (zl - 0.03) * sc),
				Vector3(knee_x * 0.94, 0.0, (zl + 0.04) * sc),
			], [rad_b * 0.28 * sc, rad_b * 0.18 * sc, rad_b * 0.11 * sc], [cd, cd, cv], mat, 9, 2)
	return root
