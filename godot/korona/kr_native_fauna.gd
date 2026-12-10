extends RefCounted
## Endemic 1K-PBR Articulated Vertebrate & Arthropod Fauna of Korona (`godot/korona/kr_native_fauna.gd`):
##   1. `tepui_riding_toad`    — Giant amphibious Inner-Lake Toad-Men riding/pack batrachian (`K4/K5`)
##   2. `tepui_pebble_toad`    — Jet-black orthoquartzite summit rock-pool pebble-toad (`Oreophrynella` guild)
##   3. `colonial_silk_spider` — *Arachneapolita sericifera* golden-banded colonial gorge silk weaver
##   4. `scarp_pronghorn`      — Dry rain-shadow lee-gorge & southern-scarp cliff browser
##   5. `chasm_swiftlet`       — Mist-riding tepui cataract & Sima sinkhole swiftlet
## All species carry 1K-PBR materials, skull-proud 3D glossy corneal gaze eyes (`roughness = 0.032, clearcoat = 1.0`),
## `0` daytime emissives, and `krator` inspector metadata.

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

const SPECIES_INFO: Dictionary = {
	"tepui_riding_toad": {
		"name": "Giant Tepui Riding & Pack Toad",
		"role": "mount",
		"habitat": "amphibious",
		"notes": "Parotoid-mottled amphibious batrachian steed bred by Inner-Lake Toad-Men pathfinders to cross acid peat bogs safely.",
	},
	"tepui_pebble_toad": {
		"name": "Black-Quartzite Tepui Pebble-Toad",
		"role": "grazer",
		"habitat": "land",
		"notes": "Warty obsidian-black summit toadlet camouflaged against cyanobacteria-crusted orthoquartzite rock-pools.",
	},
	"colonial_silk_spider": {
		"name": "Colonial Golden-Cable Silk Spider",
		"role": "weaver",
		"habitat": "web",
		"notes": "Eusocial chasm web-weaver pacified with herbal smudge smoke and milked live for 1.3 GPa Golden-Cable structural silk.",
	},
	"scarp_pronghorn": {
		"name": "Korona Lee-Scarp Pronghorn",
		"role": "grazer",
		"habitat": "land",
		"notes": "Fleet russet-and-cream cliff browser of Korona's dry rain-shadow corridors and outer sandstone benches.",
	},
	"chasm_swiftlet": {
		"name": "Tepui Cataract Mist-Swiftlet",
		"role": "flyer",
		"habitat": "sky",
		"notes": "Sickle-winged cliff nester wheeling through blackwater waterfall spray and Sima collapse shafts.",
	},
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
	var skin_toad := OhSereneFauna.make_pbr(lib + "bark.scales.hooked", tex_fn, Color(0.26, 0.34, 0.18), 0.36, 0.02, Vector3(2.2, 2.2, 2.2), false)
	skin_toad.clearcoat_enabled = true
	skin_toad.clearcoat_roughness = 0.18
	_mats["toad_olive"] = skin_toad
	_mats["toad_belly"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.66, 0.62, 0.44), 0.48, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["toad_pebble"] = OhSereneFauna.make_pbr(lib + "rock.wet.dark", tex_fn, Color(0.11, 0.11, 0.13), 0.38, 0.04, Vector3(2.8, 2.8, 2.8), false)
	_mats["rattan_pack"] = OhSereneFauna.make_pbr(lib + "bark.cord.braided", tex_fn, Color(0.62, 0.48, 0.26), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)

	var sp_chitin := OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.14, 0.13, 0.16), 0.28, 0.08, Vector3(2.4, 2.4, 2.4), false)
	sp_chitin.clearcoat_enabled = true
	sp_chitin.clearcoat_roughness = 0.12
	_mats["spider_obsidian"] = sp_chitin
	_mats["spider_gold"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tex_fn, Color(0.92, 0.70, 0.16), 0.36, 0.12, Vector3(2.6, 2.6, 2.6), false)

	_mats["prong_tan"] = OhSereneFauna.make_pbr(lib + "bark.smooth", tex_fn, Color(0.68, 0.44, 0.24), 0.76, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["prong_cream"] = OhSereneFauna.make_pbr(lib + "bark.smooth", tex_fn, Color(0.92, 0.90, 0.84), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["horn_dark"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.16, 0.14, 0.13), 0.38, 0.04, Vector3(2.2, 2.2, 2.2), false)
	_mats["swift_slate"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tex_fn, Color(0.20, 0.24, 0.30), 0.56, 0.04, Vector3(2.8, 2.8, 2.8), false)

	for pair: Array in [
		["eye_gold", Color(0.88, 0.64, 0.14)],
		["eye_ruby", Color(0.72, 0.12, 0.16)],
		["eye_dark", Color(0.12, 0.09, 0.07)],
	]:
		var em := StandardMaterial3D.new()
		em.albedo_color = pair[1] as Color
		em.roughness = 0.032
		em.clearcoat_enabled = true
		em.clearcoat_roughness = 0.02
		_mats[str(pair[0])] = em
	var ep := StandardMaterial3D.new()
	ep.albedo_color = Color(0.02, 0.02, 0.03)
	ep.roughness = 0.02
	ep.clearcoat_enabled = true
	ep.clearcoat_roughness = 0.015
	_mats["eye_pupil"] = ep


static func _el(parent: Node3D, radii: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	return OhSereneFauna._add_ellipsoid(parent, radii, pos, mat, rot_deg, segs)


static func _tp(parent: Node3D, r_bot: float, r_top: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 9) -> MeshInstance3D:
	return OhSereneFauna._add_taper(parent, r_bot, r_top, h, pos, mat, rot_deg, segs)


func _eyes(head: Node3D, x_off: float, y_off: float, z_fwd: float, radius: float, iris_key: String) -> void:
	var imat: Material = _mats[iris_key]
	var pmat: Material = _mats["eye_pupil"]
	for sgn: float in [-1.0, 1.0]:
		var ep := Vector3(sgn * x_off, y_off, z_fwd)
		_el(head, Vector3.ONE * radius, ep, imat, Vector3.ZERO, 10)
		var gdir := Vector3(sgn * 0.55, 0.12, 0.82).normalized()
		_el(head, Vector3.ONE * (radius * 0.56), ep + gdir * (radius * 0.52), pmat, Vector3.ZERO, 8)


func build_rig(species: String, saddled: bool = false) -> Dictionary:
	var root := Node3D.new()
	root.name = ("KoronaFauna_" + species).validate_node_name()
	var info: Dictionary = SPECIES_INFO.get(species, {})

	match species:
		"tepui_riding_toad", "tepui_pebble_toad":
			var is_giant := (species == "tepui_riding_toad")
			var sc := 1.0 if is_giant else 0.18
			var bmat: Material = _mats["toad_olive"] if is_giant else _mats["toad_pebble"]
			_el(root, Vector3(0.54, 0.38, 0.66) * sc, Vector3(0.0, 0.44 * sc, -0.06 * sc), bmat, Vector3(-8.0, 0.0, 0.0), 14)
			_el(root, Vector3(0.46, 0.24, 0.54) * sc, Vector3(0.0, 0.32 * sc, 0.02 * sc), _mats["toad_belly"], Vector3.ZERO, 12)
			# Parotoid poison glands behind skull
			for sgn_g: float in [-1.0, 1.0]:
				_el(root, Vector3(0.12, 0.08, 0.20) * sc, Vector3(sgn_g * 0.34 * sc, 0.66 * sc, 0.24 * sc), bmat, Vector3.ZERO, 10)
			var head := Node3D.new()
			head.position = Vector3(0.0, 0.54 * sc, 0.46 * sc)
			root.add_child(head)
			_el(head, Vector3(0.40, 0.24, 0.34) * sc, Vector3.ZERO, bmat, Vector3.ZERO, 14)
			var throat := _el(head, Vector3(0.28, 0.16, 0.24) * sc, Vector3(0.0, -0.12 * sc, 0.06 * sc), _mats["toad_belly"], Vector3.ZERO, 12)
			_eyes(head, 0.26 * sc, 0.18 * sc, 0.10 * sc, 0.075 * sc, "eye_gold")
			if is_giant and saddled:
				_el(root, Vector3(0.42, 0.14, 0.40), Vector3(0.0, 0.80, -0.06), _mats["rattan_pack"], Vector3.ZERO, 12)
			var legs: Array[Node3D] = []
			for sgn_l: float in [-1.0, 1.0]:
				# Foreleg
				var fl := Node3D.new()
				fl.position = Vector3(sgn_l * 0.42 * sc, 0.34 * sc, 0.32 * sc)
				root.add_child(fl)
				_tp(fl, 0.065 * sc, 0.095 * sc, 0.34 * sc, Vector3(sgn_l * 0.04 * sc, -0.17 * sc, 0.04 * sc), bmat)
				_el(fl, Vector3(0.11, 0.03, 0.14) * sc, Vector3(sgn_l * 0.06 * sc, -0.33 * sc, 0.10 * sc), bmat)
				legs.append(fl)
				# Folded muscular jumping hindleg
				var hl := Node3D.new()
				hl.position = Vector3(sgn_l * 0.48 * sc, 0.36 * sc, -0.34 * sc)
				root.add_child(hl)
				_el(hl, Vector3(0.14, 0.18, 0.28) * sc, Vector3(sgn_l * 0.08 * sc, -0.06 * sc, 0.06 * sc), bmat, Vector3(18.0, 0.0, 0.0))
				_el(hl, Vector3(0.15, 0.035, 0.24) * sc, Vector3(sgn_l * 0.10 * sc, -0.34 * sc, 0.12 * sc), bmat)
				legs.append(hl)
			_tag_fauna(root, species, info)
			return {"root": root, "head": head, "throat": throat, "legs": legs, "kind": "toad"}

		"colonial_silk_spider":
			# Golden-and-obsidian 8-legged colonial gorge weaver w/ 4 glossy corneal eyes & golden silk abdomen!
			_el(root, Vector3(0.22, 0.16, 0.26), Vector3(0.0, 0.28, 0.16), _mats["spider_obsidian"], Vector3.ZERO, 12)
			var abd := Node3D.new()
			abd.position = Vector3(0.0, 0.34, -0.26)
			root.add_child(abd)
			_el(abd, Vector3(0.32, 0.28, 0.44), Vector3(0.0, 0.04, -0.14), _mats["spider_gold"], Vector3(10.0, 0.0, 0.0), 14)
			_el(abd, Vector3(0.33, 0.14, 0.18), Vector3(0.0, 0.10, -0.12), _mats["spider_obsidian"], Vector3.ZERO, 12)
			var head_s := Node3D.new()
			head_s.position = Vector3(0.0, 0.28, 0.38)
			root.add_child(head_s)
			_eyes(head_s, 0.075, 0.04, 0.04, 0.034, "eye_ruby")
			_eyes(head_s, 0.135, 0.02, 0.01, 0.022, "eye_ruby")
			var s_legs: Array[Node3D] = []
			for li: int in range(4):
				var z_off := 0.26 - float(li) * 0.11
				var yaw_off := (1.5 - float(li)) * 0.34
				for sgn_s: float in [-1.0, 1.0]:
					var lp := Node3D.new()
					lp.position = Vector3(sgn_s * 0.18, 0.28, z_off)
					lp.rotation.y = sgn_s * yaw_off
					root.add_child(lp)
					_tp(lp, 0.026, 0.036, 0.46, Vector3(sgn_s * 0.20, 0.14, 0.0), _mats["spider_obsidian"], Vector3(0.0, 0.0, -sgn_s * 52.0), 7)
					_tp(lp, 0.012, 0.026, 0.56, Vector3(sgn_s * 0.48, -0.06, 0.0), _mats["spider_gold"], Vector3(0.0, 0.0, -sgn_s * 18.0), 7)
					s_legs.append(lp)
			_tag_fauna(root, species, info)
			return {"root": root, "abd": abd, "legs": s_legs, "kind": "spider"}

		"scarp_pronghorn":
			_el(root, Vector3(0.20, 0.23, 0.52), Vector3(0.0, 0.84, 0.0), _mats["prong_tan"], Vector3.ZERO, 14)
			_el(root, Vector3(0.18, 0.13, 0.46), Vector3(0.0, 0.72, 0.02), _mats["prong_cream"], Vector3.ZERO, 12)
			var p_legs: Array[Node3D] = []
			for lc: Vector3 in [Vector3(-0.13, 0.68, 0.34), Vector3(0.13, 0.68, 0.34), Vector3(-0.13, 0.68, -0.36), Vector3(0.13, 0.68, -0.36)]:
				var pl := Node3D.new()
				pl.position = lc
				root.add_child(pl)
				_tp(pl, 0.028, 0.052, 0.66, Vector3(0.0, -0.33, 0.0), _mats["prong_tan"])
				p_legs.append(pl)
			var neck := Node3D.new()
			neck.position = Vector3(0.0, 0.94, 0.40)
			root.add_child(neck)
			_tp(neck, 0.08, 0.11, 0.34, Vector3(0.0, 0.15, 0.06), _mats["prong_tan"], Vector3(-20.0, 0.0, 0.0))
			var head_p := Node3D.new()
			head_p.position = Vector3(0.0, 0.30, 0.12)
			neck.add_child(head_p)
			_el(head_p, Vector3(0.08, 0.085, 0.14), Vector3.ZERO, _mats["prong_tan"])
			_eyes(head_p, 0.072, 0.02, 0.03, 0.018, "eye_dark")
			for sgn_h: float in [-1.0, 1.0]:
				_tp(head_p, 0.022, 0.008, 0.24, Vector3(sgn_h * 0.045, 0.16, -0.02), _mats["horn_dark"], Vector3(-12.0, 0.0, -sgn_h * 12.0))
				_tp(head_p, 0.014, 0.004, 0.09, Vector3(sgn_h * 0.055, 0.16, 0.04), _mats["horn_dark"], Vector3(42.0, 0.0, 0.0))
			_tag_fauna(root, species, info)
			return {"root": root, "neck": neck, "head": head_p, "legs": p_legs, "kind": "quad"}

		_: # "chasm_swiftlet"
			_el(root, Vector3(0.07, 0.065, 0.20), Vector3.ZERO, _mats["swift_slate"], Vector3.ZERO, 10)
			var head_sw := Node3D.new()
			head_sw.position = Vector3(0.0, 0.02, 0.18)
			root.add_child(head_sw)
			_el(head_sw, Vector3(0.055, 0.05, 0.065), Vector3.ZERO, _mats["swift_slate"])
			_eyes(head_sw, 0.045, 0.01, 0.02, 0.012, "eye_dark")
			var wings: Array[Node3D] = []
			for sgn_w: float in [-1.0, 1.0]:
				var wp := Node3D.new()
				wp.position = Vector3(sgn_w * 0.05, 0.02, 0.04)
				root.add_child(wp)
				_el(wp, Vector3(0.36, 0.012, 0.085), Vector3(sgn_w * 0.34, 0.0, -0.06), _mats["swift_slate"], Vector3(0.0, -sgn_w * 18.0, 0.0), 10)
				wings.append(wp)
			_tag_fauna(root, species, info)
			return {"root": root, "wings": wings, "kind": "flyer"}


static func _tag_fauna(root: Node, species: String, info: Dictionary) -> void:
	var meta := {
		"id": "korona_fauna_" + species,
		"kit": "korona",
		"class": "fauna",
		"kind": species,
		"name": str(info.get("name", species)),
		"biome": "korona",
		"role": str(info.get("role", "grazer")),
		"notes": str(info.get("notes", "")),
	}
	root.set_meta("krator", meta)
	for ch: Node in root.get_children():
		if ch is MeshInstance3D:
			ch.set_meta("krator", meta)
		_tag_fauna(ch, species, info)


func spawn_at(
	parent: Node3D,
	species: String,
	pos: Vector3,
	yaw: float = 0.0,
	roam_r: float = 0.0,
	scale_k: float = 1.0,
	saddled: bool = false
) -> Node3D:
	if not SPECIES_INFO.has(species):
		return null
	var rig := build_rig(species, saddled)
	var root := rig["root"] as Node3D
	root.position = pos
	root.rotation.y = yaw
	root.scale = Vector3.ONE * scale_k
	parent.add_child(root)
	rig["species"] = species
	rig["anchor"] = pos
	rig["roam_r"] = roam_r
	rig["scale_k"] = scale_k
	rig["phase"] = float(_actors.size()) * 1.61
	_actors.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for rig: Dictionary in _actors:
		var root := rig.get("root") as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var ph := float(rig["phase"])
		var t := _clock + ph
		var kind := str(rig["kind"])
		var rr := float(rig["roam_r"])
		var anc: Vector3 = rig["anchor"] as Vector3

		if kind == "flyer" and rr > 1.0:
			var ang := ph + _clock * 0.42
			var nx := anc.x + cos(ang) * rr
			var nz := anc.z + sin(ang) * (rr * 0.72)
			root.position = Vector3(nx, anc.y + sin(t * 1.4) * 1.6, nz)
			root.rotation.y = atan2(-sin(ang) * rr, cos(ang) * rr * 0.72)
			var wings: Array = rig.get("wings", [])
			if wings.size() == 2:
				var flap := sin(t * 11.0) * 26.0
				(wings[0] as Node3D).rotation_degrees.z = flap
				(wings[1] as Node3D).rotation_degrees.z = -flap
		elif kind == "toad":
			var throat := rig.get("throat") as Node3D
			if throat != null:
				var pulse := 1.0 + 0.28 * maxf(0.0, sin(t * 2.8))
				throat.scale = Vector3(pulse, pulse, pulse)
		elif kind == "spider":
			var abd := rig.get("abd") as Node3D
			if abd != null:
				abd.rotation_degrees.x = sin(t * 1.9) * 4.5
			var s_legs: Array = rig.get("legs", [])
			for li: int in range(s_legs.size()):
				(s_legs[li] as Node3D).rotation_degrees.x = sin(t * 2.4 + float(li) * 0.9) * 4.0
		elif kind == "quad" and rr > 0.5 and sampler != null:
			var ang_q := ph + _clock * 0.18
			var qx := anc.x + cos(ang_q) * rr
			var qz := anc.z + sin(ang_q) * (rr * 0.75)
			var th_q := float(sampler.call("terrain_h", qx, qz))
			var wh_q := float(sampler.call("water_h", qx, qz))
			if is_finite(th_q) and (not is_finite(wh_q) or wh_q < th_q - 0.1):
				root.position = Vector3(qx, th_q, qz)
				root.rotation.y = atan2(-sin(ang_q), cos(ang_q))
			var p_legs: Array = rig.get("legs", [])
			for pi: int in range(p_legs.size()):
				(p_legs[pi] as Node3D).rotation_degrees.x = sin(t * 4.0 + float(pi) * PI * 0.5) * 14.0
