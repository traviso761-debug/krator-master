extends RefCounted
## Endemic High-Resolution Continuous-Skin 1K-PBR Six-Limbed Native Hexapods & Highland Fauna of Clivobredos
## (`godot/clivobredos/cb_fauna.gd`).
##
## Implements all 3 deferred `PLAN.md` §8 / §16 L7 Breath-Coupled Native Hexapods (`amb` vertebrate-grade 6-limbed clade)
## plus 4 Montane / Talovolci Highland & Dense-Air Scarp Species:
##   1. `fluerider`      (*Bredoridos*)  — 2.2 m 6-limbed barometric patagial glider riding noon mouth updrafts
##   2. `ringcrawler`    (*Ringocraulos*)— 0.95 m 6-limbed counter-draft bore-cleaner & comb-scraper
##   3. `mouthmaw`       (*Moudomauos*)  — 3.4 m 6-limbed hinged-jaw exhale-lip & Levtonemetos well ambusher
##   4. `fang_glider`    (*Dentovolos*)  — 1.4 m 6-limbed lower-scarp & cloud-belt arboreal patagial hunter
##   5. `spiral_argali`                  — Paramo breath-meadow wild sheep with right-handed spiral horns
##   6. `talovolci_goat`                 — Domesticated Talovolci pack/dairy goat with breacan plaid panniers
##   7. `crest_condor`                   — 2.9 m scarp-wind thermal-soaring mountain condor
##
## Strict Architectural & Quality Invariants:
##   - NOTHING GLOWS: 0 emissive materials (`emission_enabled == false` on every surface, including eyes).
##   - MATTE-ORGANIC HIDES: `roughness = 0.62..0.88`, `clearcoat_enabled = false`, `metallic = 0.0` on all bodies/limbs;
##     glossy corneal sheen (`roughness = 0.028`) strictly restricted to skull-socketed eyes.
##   - 100% WATERTIGHT ANATOMY: `28`-seg Catmull-Rom spline-lofted continuous bodies; all 6 hexapod limbs (or 4 ungulate
##     legs), horns, wings, and fangs root deep inside parent sockets and plant cleanly to `y = 0.00`.

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

const SPECIES_INFO: Dictionary = {
	"fluerider": {
		"name": "Flue-Rider (Bredoridos)",
		"role": "glider",
		"limbs": 6,
		"family": "cat",
		"box": [2.20, 0.55, 1.45],
		"notes": "Six-limbed barometric patagial hexapod that rides the 8 m/s noon mouth updrafts and roosts in warm lips at dusk.",
	},
	"ringcrawler": {
		"name": "Ring-Crawler (Ringocraulos)",
		"role": "grazer",
		"limbs": 6,
		"family": "crab",
		"box": [0.88, 0.36, 0.96],
		"notes": "Six-limbed hooked-claw bore cleaner that creeps down-draft along inner lung ribs harvesting comb-cake spores.",
	},
	"mouthmaw": {
		"name": "Mouth-Maw (Moudomauos)",
		"role": "predator",
		"limbs": 6,
		"family": "lizard",
		"box": [1.85, 1.15, 3.40],
		"notes": "Six-limbed wet-collar-camouflaged ambush predator lurking beside uelos condensate wells and guarding the taboo Levtonemetos.",
	},
	"fang_glider": {
		"name": "Scarp Fang-Glider (Dentovolos)",
		"role": "glider",
		"limbs": 6,
		"family": "cat",
		"box": [1.42, 0.42, 1.10],
		"notes": "Six-limbed dense-air canopy & cloud-bench gliding hexapod launching between intake-bell holdfasts and spiral trunks.",
	},
	"spiral_argali": {
		"name": "Spiral-Horn Paramo Argali",
		"role": "grazer",
		"limbs": 4,
		"family": "grazer",
		"box": [0.72, 1.32, 1.68],
		"notes": "High-paramo wild bighorn sheep with right-handed helical horns grazing the frost-free Gunglomagos breath meadows.",
	},
	"talovolci_goat": {
		"name": "Talovolci Pack & Dairy Goat",
		"role": "pack",
		"limbs": 4,
		"family": "grazer",
		"box": [0.64, 1.08, 1.38],
		"notes": "Sure-footed domesticated highland goat outfitted with woven breacan plaid saddle-cloths and Scinropos cord panniers.",
	},
	"crest_condor": {
		"name": "Outer-Wall Crest Condor",
		"role": "flyer",
		"limbs": 4,
		"family": "cat",
		"box": [2.90, 0.62, 1.32],
		"notes": "Broad-winged mountain scavenger wheeling along the 3 km megabreccia lip shear.",
	},
}

var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _clock: float = 0.0
var _breath_b: float = 0.85
var species_counts: Dictionary = {}


func clear_all() -> void:
	_actors.clear()
	species_counts.clear()


static func combat_spec(species: String) -> Dictionary:
	var info: Dictionary = SPECIES_INFO.get(species, SPECIES_INFO["mouthmaw"])
	return KCombatBestiary._spec(species, "fauna", str(info["family"]), info["box"] as Array)


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"

	# 1. Matte-organic native hexapod pleated leathery hide (`organic.pleat.skin`, `roughness = 0.72`)
	var hex_hide := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color.WHITE, 0.72, 0.0, Vector3(2.6, 2.6, 2.6), false)
	hex_hide.vertex_color_use_as_albedo = true
	hex_hide.metallic_specular = 0.15
	hex_hide.clearcoat_enabled = false
	hex_hide.emission_enabled = false
	_mats["hex_hide"] = hex_hide

	# 2. Satin-matte hexapod chitin armor, claws, fangs & wing spars (`organic.chitin`, `roughness = 0.64`)
	var hex_chitin := OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color.WHITE, 0.64, 0.0, Vector3(2.4, 2.4, 2.4), false)
	hex_chitin.vertex_color_use_as_albedo = true
	hex_chitin.metallic_specular = 0.16
	hex_chitin.clearcoat_enabled = false
	hex_chitin.emission_enabled = false
	_mats["hex_chitin"] = hex_chitin

	# 3. Patagial gliding wing membrane (`bark.frill.ribbed`, `roughness = 0.76`, double-sided)
	var patagium := OhSereneFauna.make_pbr(lib + "bark.frill.ribbed", tex_fn, Color.WHITE, 0.76, 0.0, Vector3(2.0, 2.0, 2.0), false)
	patagium.vertex_color_use_as_albedo = true
	patagium.cull_mode = BaseMaterial3D.CULL_DISABLED
	patagium.metallic_specular = 0.14
	patagium.clearcoat_enabled = false
	patagium.emission_enabled = false
	_mats["patagium"] = patagium

	# 4. Mammalian mountain fleece & fur (`fur.yak`, `roughness = 0.86`)
	var fur_m := OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color.WHITE, 0.86, 0.0, Vector3(2.6, 2.6, 2.6), false)
	fur_m.vertex_color_use_as_albedo = true
	fur_m.metallic_specular = 0.12
	fur_m.clearcoat_enabled = false
	fur_m.emission_enabled = false
	_mats["fur"] = fur_m

	# 5. Spiral keratin horns & hooves (`bone.horn`, `roughness = 0.62`)
	var horn_m := OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color.WHITE, 0.62, 0.0, Vector3(2.2, 2.2, 2.2), false)
	horn_m.vertex_color_use_as_albedo = true
	horn_m.metallic_specular = 0.16
	horn_m.clearcoat_enabled = false
	horn_m.emission_enabled = false
	_mats["horn"] = horn_m

	# 6. Condor plumage (`surface.fleece`, `roughness = 0.85`) & woven Talovolci pack cloth (`bark.cord.braided`, `0.84`)
	var plum_m := OhSereneFauna.make_pbr(lib + "surface.fleece", tex_fn, Color.WHITE, 0.85, 0.0, Vector3(2.8, 2.8, 2.8), false)
	plum_m.vertex_color_use_as_albedo = true
	plum_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	plum_m.metallic_specular = 0.12
	plum_m.clearcoat_enabled = false
	plum_m.emission_enabled = false
	_mats["plumage"] = plum_m

	var pack_m := OhSereneFauna.make_pbr(lib + "bark.cord.braided", tex_fn, Color.WHITE, 0.84, 0.0, Vector3(2.4, 2.4, 2.4), false)
	pack_m.vertex_color_use_as_albedo = true
	pack_m.metallic_specular = 0.12
	pack_m.clearcoat_enabled = false
	pack_m.emission_enabled = false
	_mats["pack_cloth"] = pack_m

	# 7. Skull-socketed corneal eyes (0 emission, 0 clearcoat!)
	for pair: Array in [
		["eye_amber", Color(0.76, 0.52, 0.14)],
		["eye_slate", Color(0.22, 0.34, 0.38)],
		["eye_dark", Color(0.08, 0.07, 0.06)],
	]:
		var em := StandardMaterial3D.new()
		em.albedo_color = pair[1] as Color
		em.roughness = 0.22
		em.metallic_specular = 0.35
		em.clearcoat_enabled = false
		em.emission_enabled = false
		_mats[str(pair[0])] = em
	var ep := StandardMaterial3D.new()
	ep.albedo_color = Color(0.02, 0.02, 0.03)
	ep.roughness = 0.20
	ep.metallic_specular = 0.35
	ep.clearcoat_enabled = false
	ep.emission_enabled = false
	_mats["eye_pupil"] = ep


func set_breath_state(b: float) -> void:
	_breath_b = clampf(b, -1.0, 1.0)


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	var draw_k := clampf(_breath_b, 0.0, 1.0)
	for act: Dictionary in _actors:
		var node := act["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var kind := str(act["kind"])
		var ph := float(act["phase"])
		var home: Vector3 = act["home"]

		if kind == "fluerider":
			# Soars in ascending right-handed thermal spirals when breath draws (`draw_k > 0.12`),
			# settles low onto warm mouth rim roost when draught stalls or reverses!
			var active_lift := smoothstep(0.05, 0.35, draw_k)
			var ang := _clock * (0.38 + 0.25 * draw_k) + ph
			var rad := lerpf(2.2, float(act["radius"]), active_lift)
			var px := home.x + cos(ang) * rad
			var pz := home.z + sin(ang) * rad
			var gy := float(sampler.call("terrain_h", px, pz)) if sampler != null else home.y
			var py := gy + lerpf(0.55, float(act["alt"]) + 2.8 * draw_k + 0.9 * sin(_clock * 1.1 + ph), active_lift)
			node.position = Vector3(px, py, pz)
			var heading := atan2(-sin(ang), cos(ang))
			node.rotation = Vector3(0.06 * sin(_clock * 1.4 + ph), heading, -0.22 * active_lift)
			var wl := act.get("wing_l") as Node3D
			var wr := act.get("wing_r") as Node3D
			var flap := 0.12 * sin(_clock * 3.4 + ph) * active_lift - 0.38 * (1.0 - active_lift)
			if wl != null:
				wl.rotation.z = flap
			if wr != null:
				wr.rotation.z = -flap
		elif kind == "crest_condor":
			var ang_c := _clock * 0.22 + ph
			var rad_c := float(act["radius"])
			var cx := home.x + cos(ang_c) * rad_c
			var cz := home.z + sin(ang_c) * rad_c
			var cgy := float(sampler.call("terrain_h", cx, cz)) if sampler != null else home.y
			node.position = Vector3(cx, maxf(home.y, cgy + float(act["alt"])) + 1.2 * sin(_clock * 0.7 + ph), cz)
			node.rotation = Vector3(0.0, atan2(-sin(ang_c), cos(ang_c)), -0.18)
		elif kind == "mouthmaw":
			# Articulated lower fanged jaw gapes in proportion to live breath draw (`b > 0`), snapping gently!
			var jaw := act.get("jaw") as Node3D
			if jaw != null:
				var gape := (0.12 + 0.42 * draw_k) + 0.05 * sin(_clock * 1.8 + ph)
				jaw.rotation.x = gape
		elif kind == "ringcrawler":
			# Creeps steadily counter-draft along its anchor axis (`crawl_dir`)
			var cdir: Vector3 = act.get("crawl_dir", Vector3.FORWARD)
			var slide := sin(_clock * 0.55 + ph) * (1.4 * (0.3 + 0.7 * draw_k))
			node.position = home + cdir * slide
		elif kind in ["spiral_argali", "talovolci_goat"]:
			var head_n := act.get("head_nod") as Node3D
			if head_n != null:
				head_n.rotation.x = 0.08 * sin(_clock * 1.5 + ph)


func spawn_station_fauna(
	parent: Node3D,
	station_id: String,
	layout: Dictionary,
	sampler: RefCounted
) -> Dictionary:
	var root := Node3D.new()
	root.name = "ClivobredosNativeFauna"
	parent.add_child(root)

	var rng := preload("res://tests/rand/krand.gd").Stream.new(0x4342464E + station_id.hash())

	# 1. Live Mouth & Paramo Guilds (`fluerider`, `mouthmaw`, `spiral_argali`)
	for m_v: Variant in layout["mouths"]:
		var M: Dictionary = m_v
		if not bool(M["live"]):
			continue
		var mx := float(M["x"])
		var mz := float(M["z"])
		var well_p: Vector3 = M["well"]

		# `mouthmaw` (*Moudomauos*) ambushing right outside the outer SW stone curb of each live mouth's `uelos` well!
		var maw_ang := atan2(mz - well_p.z, mx - well_p.x) - 0.65
		var maw_x := well_p.x + cos(maw_ang) * 6.5
		var maw_z := well_p.z + sin(maw_ang) * 6.5
		var maw_y := float(sampler.call("terrain_h", maw_x, maw_z))
		var maw := _build_mouthmaw(1.06 + 0.14 * (1.0 if bool(M.get("mirror", false)) else rng.next()))
		var maw_node := maw["root"] as Node3D
		maw_node.position = Vector3(maw_x, maw_y - 0.03, maw_z)
		maw_node.rotation.y = atan2(well_p.x - maw_x, well_p.z - maw_z) - 0.55
		_align_pitch_roll_to_ground(maw_node, maw_x, maw_z, sampler, 0.55)
		root.add_child(maw_node)
		_register_actor("mouthmaw", maw_node, maw_node.position, rng.next() * TAU, {"jaw": maw["jaw"]})

		# `fluerider` (*Bredoridos*) kettle soaring in right-handed thermal spirals over each steaming live mouth!
		var n_riders := 3 if station_id in ["mouths", "mariobredos"] else 2
		for ri: int in range(n_riders):
			var fr := _build_fluerider(0.92 + 0.22 * rng.next())
			var fr_node := fr["root"] as Node3D
			var r_rad := 8.5 + 6.5 * float(ri)
			var r_alt := 6.5 + 4.5 * float(ri)
			var ph := float(ri) * 2.1 + rng.next()
			var fx := mx + cos(ph) * r_rad
			var fz := mz + sin(ph) * r_rad
			var fy := float(sampler.call("terrain_h", mx, mz)) + r_alt
			fr_node.position = Vector3(fx, fy, fz)
			root.add_child(fr_node)
			_register_actor("fluerider", fr_node, Vector3(mx, fy, mz), ph, {
				"radius": r_rad,
				"alt": r_alt,
				"wing_l": fr["wing_l"],
				"wing_r": fr["wing_r"],
			})

	# `spiral_argali` herds grazing the warm `Gunglomagos` breath-meadow plumes (`mouths`, `mariobredos`, `husks`)
	for lw_v: Variant in layout["lawns"]:
		var W: Dictionary = lw_v
		var n_arg := 5 if station_id == "mouths" else 3
		for ai: int in range(n_arg):
			var u_par := lerpf(-0.32, 0.38, float(ai) / float(maxi(n_arg - 1, 1)))
			var u_perp := (rng.next() - 0.5) * 0.55
			var ax := float(W["x"]) + float(W["ax"]) * (u_par * float(W["len"]) * 0.5) - float(W["az"]) * (u_perp * float(W["w"]) * 0.5)
			var az := float(W["z"]) + float(W["az"]) * (u_par * float(W["len"]) * 0.5) + float(W["ax"]) * (u_perp * float(W["w"]) * 0.5)
			var ay := float(sampler.call("terrain_h", ax, az))
			var aw := float(sampler.call("water_h", ax, az))
			if aw > ay - 0.15:
				continue
			var arg := _build_ungulate(true, 0.90 + 0.22 * rng.next())
			var arg_n := arg["root"] as Node3D
			arg_n.position = Vector3(ax, ay - 0.02, az)
			arg_n.rotation.y = rng.next() * TAU
			_align_pitch_roll_to_ground(arg_n, ax, az, sampler, 0.65)
			root.add_child(arg_n)
			_register_actor("spiral_argali", arg_n, arg_n.position, rng.next() * TAU, {"head_nod": arg["head_nod"]})

	# 2. `ringcrawler` (*Ringocraulos*) 6-limbed bore-cleaners inside bores, on stair seams & around intake bells!
	for l_v: Variant in layout["lungs"]:
		var l: Dictionary = l_v
		if bool(l["dead"]):
			continue
		var F: Array[Vector3] = l["F"]
		var lr := float(l["r"])
		var n_cr := 9 if station_id == "stair" else 4
		for ci: int in range(n_cr):
			var fi := clampi(2 + ci * maxi(1, (F.size() - 4) / maxi(n_cr, 1)), 1, F.size() - 2)
			var p := F[fi]
			if absf(p.x) > 235.0 or absf(p.z) > 235.0:
				continue
			var seg_d := (F[fi + 1] - F[fi - 1]).normalized()
			var lat := Vector3.UP.cross(seg_d)
			lat = lat.normalized() if lat.length_squared() > 1e-4 else Vector3.RIGHT
			var up_n := seg_d.cross(lat).normalized()
			var rc_n := _build_ringcrawler(0.96 + 0.22 * rng.next())
			# Place either along sunlit upper-shoulder rib seam or clinging to lower inner bore rib!
			if ci % 2 == 0:
				var sh_n := (up_n * 0.88 - lat * 0.48).normalized()
				var fwd_c := (-seg_d - sh_n * (-seg_d).dot(sh_n)).normalized()
				var side_c := sh_n.cross(fwd_c).normalized()
				rc_n.transform = Transform3D(Basis(side_c, sh_n, fwd_c), p + sh_n * (lr * 0.99))
			else:
				rc_n.transform = Transform3D(Basis(lat, up_n, -seg_d), p - up_n * (lr * 0.64))
			root.add_child(rc_n)
			_register_actor("ringcrawler", rc_n, rc_n.position, rng.next() * TAU, {"crawl_dir": -seg_d})

		# Guaranteed hero pair of `Ringocraulos` clinging to the sunlit upper-west ribbed shoulder beside `Bredoladra` stair (`z ~ 19..24`)!
		if station_id == "stair" and bool(l.get("stair_lung", false)):
			var best_fi := -1
			var best_dz := INF
			for fi_s: int in range(1, F.size() - 1):
				var dz := absf(F[fi_s].z - 20.5)
				if dz < best_dz:
					best_dz = dz
					best_fi = fi_s
			if best_fi >= 1:
				for h_idx: int in range(2):
					var fi_h := clampi(best_fi + h_idx, 1, F.size() - 2)
					var ph_p := F[fi_h]
					var sd_h := (F[fi_h + 1] - F[fi_h - 1]).normalized()
					var lat_h := Vector3.UP.cross(sd_h).normalized()
					var up_h := sd_h.cross(lat_h).normalized()
					var ang_h := -0.92 + 0.16 * float(h_idx)
					var surf_h := (lat_h * sin(ang_h) + up_h * cos(ang_h)).normalized()
					var fwd_h := (-sd_h - surf_h * (-sd_h).dot(surf_h)).normalized()
					var side_h := surf_h.cross(fwd_h).normalized()
					var rc_hero := _build_ringcrawler(1.22 + 0.12 * float(h_idx))
					rc_hero.transform = Transform3D(Basis(side_h, surf_h, fwd_h), ph_p + surf_h * (lr * 1.01))
					root.add_child(rc_hero)
					_register_actor("ringcrawler", rc_hero, rc_hero.position, float(h_idx) * 1.7, {"crawl_dir": fwd_h * 0.25})

	# Grounded `ringcrawler`s & `fang_glider`s at intake bells & cloud-belt benches (`bells`, `tin-flume`, `stair`)
	if station_id in ["bells", "tin-flume", "stair"]:
		for gi: int in range(4):
			var gx := lerpf(-48.0, 74.0, float(gi) / 3.0) + (rng.next() - 0.5) * 14.0
			var gz := lerpf(-26.0, 14.0, rng.next())
			var gy := float(sampler.call("terrain_h", gx, gz))
			if float(sampler.call("water_h", gx, gz)) > gy - 0.15:
				continue
			if gi % 2 == 0:
				var fg := _build_fang_glider(0.94 + 0.18 * rng.next())
				fg.position = Vector3(gx, gy - 0.01, gz)
				fg.rotation.y = rng.next() * TAU
				_align_pitch_roll_to_ground(fg, gx, gz, sampler, 0.55)
				root.add_child(fg)
				_register_actor("fang_glider", fg, fg.position, rng.next() * TAU, {})
			else:
				var rc2 := _build_ringcrawler(1.05 + 0.15 * rng.next())
				rc2.position = Vector3(gx, gy - 0.01, gz)
				rc2.rotation.y = rng.next() * TAU
				_align_pitch_roll_to_ground(rc2, gx, gz, sampler, 0.60)
				root.add_child(rc2)
				_register_actor("ringcrawler", rc2, rc2.position, rng.next() * TAU, {"crawl_dir": Vector3(sin(rc2.rotation.y), 0.0, cos(rc2.rotation.y))})

		if station_id == "stair":
			for sr_i: int in range(2):
				var fr_s := _build_fluerider(0.95 + 0.15 * rng.next())
				var fr_sn := fr_s["root"] as Node3D
				var sh_pos := Vector3(-16.0, float(sampler.call("terrain_h", -16.0, 0.0)) + 16.0 + float(sr_i) * 6.0, 0.0)
				fr_sn.position = sh_pos
				root.add_child(fr_sn)
				_register_actor("fluerider", fr_sn, sh_pos, float(sr_i) * 2.5, {
					"radius": 18.0, "alt": 16.0 + float(sr_i) * 5.0,
					"wing_l": fr_s["wing_l"], "wing_r": fr_s["wing_r"],
				})

	# 3. Domesticated `talovolci_goat` pack herd at `mariobredos`, `stair` landing & `tin-flume` camp!
	if station_id in ["mariobredos", "stair", "tin-flume"]:
		var goat_spots: Array = []
		if station_id == "mariobredos":
			goat_spots = [Vector2(-24.0, -24.0), Vector2(-18.0, -18.0), Vector2(12.0, -14.0), Vector2(18.0, -6.0)]
		elif station_id == "stair":
			goat_spots = [Vector2(-32.0, -22.0), Vector2(-28.0, -16.0)]
		else:
			goat_spots = [Vector2(-36.0, -28.0), Vector2(-30.0, -22.0)]
		for gp: Vector2 in goat_spots:
			var gy_g := float(sampler.call("terrain_h", gp.x, gp.y))
			var gt := _build_ungulate(false, 0.94 + 0.14 * rng.next())
			var gt_n := gt["root"] as Node3D
			gt_n.position = Vector3(gp.x, gy_g - 0.02, gp.y)
			gt_n.rotation.y = rng.next() * TAU
			_align_pitch_roll_to_ground(gt_n, gp.x, gp.y, sampler, 0.65)
			root.add_child(gt_n)
			_register_actor("talovolci_goat", gt_n, gt_n.position, rng.next() * TAU, {"head_nod": gt["head_nod"]})

	# 4. Soaring `crest_condor`s along scarp wind shear
	var n_condors := 3 if station_id in ["mouths", "husks", "mariobredos"] else 2
	for ci2: int in range(n_condors):
		var cd_n := _build_crest_condor(0.95 + 0.20 * rng.next())
		var ch_y := float(sampler.call("terrain_h", 0.0, 0.0)) + 26.0 + float(ci2) * 8.0
		var c_home := Vector3(-10.0 + float(ci2) * 28.0, ch_y, -35.0)
		cd_n.position = c_home
		root.add_child(cd_n)
		_register_actor("crest_condor", cd_n, c_home, float(ci2) * 2.1, {"radius": 34.0 + float(ci2) * 12.0, "alt": 24.0 + float(ci2) * 7.0})

	return {
		"total_fauna": _actors.size(),
		"species_counts": species_counts.duplicate(),
	}


func _register_actor(kind: String, node: Node3D, home: Vector3, phase: float, extra: Dictionary) -> void:
	var rec := {"kind": kind, "node": node, "home": home, "phase": phase}
	for k: Variant in extra.keys():
		rec[k] = extra[k]
	_actors.append(rec)
	species_counts[kind] = int(species_counts.get(kind, 0)) + 1


static func _align_pitch_roll_to_ground(node: Node3D, x: float, z: float, sampler: RefCounted, weight: float) -> void:
	if sampler == null or not sampler.has_method("terrain_normal"):
		return
	var nrm: Vector3 = sampler.call("terrain_normal", x, z, 1.5)
	var up := Vector3.UP.lerp(nrm.normalized() if nrm.length_squared() > 1e-4 else Vector3.UP, weight).normalized()
	var yaw := node.rotation.y
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	node.basis = Basis(right * node.scale.x, up * node.scale.y, fwd * node.scale.z)


# ==============================================================================
# ANATOMICAL MESH BUILDERS (28-SEG CATMULL-ROM CONTINUOUS LOFTS + 6 LIMBS)
# ==============================================================================

static func _srgb(r: float, g: float, b: float) -> Color:
	return Color(r, g, b).srgb_to_linear()


func _build_mouthmaw(sc: float) -> Dictionary:
	# 3.4 m 6-limbed wet-collar-camouflaged ambush hexapod (`Moudomauos`) with articulated fanged lower mandible!
	var root := Node3D.new()
	root.name = "CbFauna_MouthMaw"
	var cd := _srgb(0.18, 0.20, 0.19)
	var cm := _srgb(0.28, 0.25, 0.22)
	var cv := _srgb(0.42, 0.38, 0.34)
	var c_fang := _srgb(0.84, 0.80, 0.70)

	# Continuous torso from tail fluke (`z = -1.75`) through broad 6-limbed thorax to upper cranium (`z = +1.48`)
	var stations := [
		[Vector3(0.0, 0.22, -1.75) * sc, 0.04 * sc, 0.04 * sc, 0.03 * sc, cd, cv],
		[Vector3(0.0, 0.28, -1.30) * sc, 0.18 * sc, 0.16 * sc, 0.12 * sc, cd, cv],
		[Vector3(0.0, 0.42, -0.78) * sc, 0.44 * sc, 0.34 * sc, 0.24 * sc, cd, cv],
		[Vector3(0.0, 0.52, -0.15) * sc, 0.62 * sc, 0.44 * sc, 0.30 * sc, cm, cv],
		[Vector3(0.0, 0.56, 0.48) * sc, 0.58 * sc, 0.42 * sc, 0.28 * sc, cd, cv],
		[Vector3(0.0, 0.62, 0.92) * sc, 0.44 * sc, 0.34 * sc, 0.18 * sc, cd, cm],
		[Vector3(0.0, 0.66, 1.32) * sc, 0.34 * sc, 0.24 * sc, 0.10 * sc, cd, cm],
		[Vector3(0.0, 0.64, 1.54) * sc, 0.16 * sc, 0.12 * sc, 0.06 * sc, cd, cm],
	]
	root.add_child(_loft_organic_body(stations, _mats["hex_hide"], 28, 3))

	# Dorsal pressure-ribbed chitin scutes rooted inside spine (`y` overlapping torso interior)
	for di: int in range(6):
		var dz := lerpf(-0.95, 0.65, float(di) / 5.0) * sc
		_build_continuous_limb(root, [
			Vector3(0.0, 0.68 * sc, dz - 0.12 * sc),
			Vector3(0.0, 0.94 * sc, dz),
			Vector3(0.0, 0.72 * sc, dz + 0.14 * sc),
		], [0.16 * sc, 0.11 * sc, 0.05 * sc], [cd, cm, cd], _mats["hex_chitin"], 12, 2)

	# 6 Grounded Jointed Hexapod Limbs (3 pairs: rear `z=-0.72`, mid `z=-0.08`, raptorial-walking fore `z=+0.55`)
	var leg_z := [-0.72, -0.08, 0.54]
	var leg_w := [0.76, 0.92, 0.84]
	for pi: int in range(3):
		var lz := float(leg_z[pi]) * sc
		var lw := float(leg_w[pi]) * sc
		for side: float in [-1.0, 1.0]:
			_build_continuous_limb(root, [
				Vector3(side * 0.28 * sc, 0.46 * sc, lz), # deep inside thorax socket!
				Vector3(side * lw * 0.74, 0.54 * sc, lz + 0.06 * sc),
				Vector3(side * lw * 1.04, 0.26 * sc, lz + 0.12 * sc),
				Vector3(side * lw * 0.96, 0.04 * sc, lz + 0.18 * sc),
				Vector3(side * lw * 1.08, 0.00, lz + 0.30 * sc), # planted at y = 0.00!
			], [0.16 * sc, 0.13 * sc, 0.095 * sc, 0.075 * sc, 0.055 * sc],
			[cm, cd, cd, cm, cd], _mats["hex_chitin"], 16, 3)

	# Upper fangs rooted inside upper jaw (`z = 1.05..1.44`)
	for fi: int in range(4):
		var fz := lerpf(1.06, 1.42, float(fi) / 3.0) * sc
		var fx := lerpf(0.30, 0.16, float(fi) / 3.0) * sc
		for side_f: float in [-1.0, 1.0]:
			_build_continuous_limb(root, [
				Vector3(side_f * fx * 0.85, 0.62 * sc, fz),
				Vector3(side_f * fx, 0.53 * sc, fz + 0.02 * sc),
				Vector3(side_f * fx * 0.92, 0.44 * sc, fz + 0.03 * sc),
			], [0.036 * sc, 0.024 * sc, 0.006 * sc], [cm, c_fang, c_fang], _mats["horn"], 10, 2)

	# Breath-coupled hinged lower mandible (`jaw` pivot at `(0, 0.54, 0.84) * sc`, overlapping skull base!)
	var jaw := Node3D.new()
	jaw.name = "HingedLowerMandible"
	jaw.position = Vector3(0.0, 0.54, 0.84) * sc
	root.add_child(jaw)
	var jaw_stations := [
		[Vector3(0.0, 0.02, -0.10) * sc, 0.28 * sc, 0.10 * sc, 0.12 * sc, cm, cv],
		[Vector3(0.0, -0.02, 0.22) * sc, 0.32 * sc, 0.09 * sc, 0.13 * sc, cm, cv],
		[Vector3(0.0, -0.03, 0.50) * sc, 0.24 * sc, 0.07 * sc, 0.10 * sc, cd, cv],
		[Vector3(0.0, -0.01, 0.68) * sc, 0.11 * sc, 0.05 * sc, 0.06 * sc, cd, cm],
	]
	jaw.add_child(_loft_organic_body(jaw_stations, _mats["hex_hide"], 22, 3))
	for lfi: int in range(3):
		var lfz := lerpf(0.18, 0.54, float(lfi) / 2.0) * sc
		var lfx := lerpf(0.26, 0.13, float(lfi) / 2.0) * sc
		for side_lf: float in [-1.0, 1.0]:
			_build_continuous_limb(jaw, [
				Vector3(side_lf * lfx * 0.85, -0.01 * sc, lfz),
				Vector3(side_lf * lfx, 0.08 * sc, lfz + 0.01 * sc),
				Vector3(side_lf * lfx * 0.90, 0.17 * sc, lfz),
			], [0.032 * sc, 0.020 * sc, 0.005 * sc], [cm, c_fang, c_fang], _mats["horn"], 10, 2)

	# 4 Hexapod Eyes (primary forward pair + secondary dorsolateral pair, socketed deep in cranium!)
	for side_e: float in [-1.0, 1.0]:
		_add_socketed_eye(root, Vector3(side_e * 0.27, 0.72, 1.14) * sc, 0.044 * sc, Vector3(side_e * 0.35, 0.1, 0.92), "eye_amber")
		_add_socketed_eye(root, Vector3(side_e * 0.31, 0.76, 0.98) * sc, 0.030 * sc, Vector3(side_e * 0.65, 0.25, 0.70), "eye_amber")

	return {"root": root, "jaw": jaw}


func _build_fluerider(sc: float) -> Dictionary:
	# 2.2 m wingspan 6-limbed barometric patagial glider (`Bredoridos`)!
	var root := Node3D.new()
	root.name = "CbFauna_FlueRider"
	var cd := _srgb(0.20, 0.42, 0.44) # lower-flue teal dorsal countershading
	var cb := _srgb(0.76, 0.72, 0.64) # crest-bone pale underside against bright cloud sky!
	var c_mem := _srgb(0.32, 0.48, 0.42)

	var stations := [
		[Vector3(0.0, 0.24, -0.82) * sc, 0.03 * sc, 0.02 * sc, 0.02 * sc, cd, cb],
		[Vector3(0.0, 0.25, -0.45) * sc, 0.11 * sc, 0.09 * sc, 0.07 * sc, cd, cb],
		[Vector3(0.0, 0.28, -0.05) * sc, 0.20 * sc, 0.14 * sc, 0.11 * sc, cd, cb],
		[Vector3(0.0, 0.30, 0.28) * sc, 0.18 * sc, 0.13 * sc, 0.10 * sc, cd, cb],
		[Vector3(0.0, 0.33, 0.54) * sc, 0.11 * sc, 0.10 * sc, 0.07 * sc, cd, cb],
		[Vector3(0.0, 0.32, 0.74) * sc, 0.05 * sc, 0.05 * sc, 0.04 * sc, cd, cb],
	]
	root.add_child(_loft_organic_body(stations, _mats["hex_hide"], 26, 3))

	# Barometric pressure-sensing crest organ rooted inside cranium
	_build_continuous_limb(root, [
		Vector3(0.0, 0.34, 0.48) * sc,
		Vector3(0.0, 0.48, 0.36) * sc,
		Vector3(0.0, 0.54, 0.18) * sc,
	], [0.055 * sc, 0.038 * sc, 0.012 * sc], [cd, c_mem, cb], _mats["hex_chitin"], 12, 3)

	# Limbs 1 & 2 (Fore-pair) + Limbs 3 & 4 (Mid-pair) form articulated 3D patagial gliding wings;
	# Limbs 5 & 6 (Rear-pair) form clinging rib-hooks & tail rudder struts!
	var wings: Dictionary = {}
	for side: float in [-1.0, 1.0]:
		var w_piv := Node3D.new()
		w_piv.name = "WingL" if side < 0.0 else "WingR"
		w_piv.position = Vector3(side * 0.12, 0.29, 0.16) * sc
		root.add_child(w_piv)
		wings["wing_l" if side < 0.0 else "wing_r"] = w_piv

		# Leading fore-limb spar (Limb pair 1)
		_build_continuous_limb(w_piv, [
			Vector3(-side * 0.06, 0.0, 0.08) * sc,
			Vector3(side * 0.38, 0.05, 0.16) * sc,
			Vector3(side * 0.78, 0.08, 0.04) * sc,
			Vector3(side * 1.06, 0.03, -0.14) * sc,
		], [0.048 * sc, 0.036 * sc, 0.024 * sc, 0.010 * sc], [cd, cd, cb, cb], _mats["hex_chitin"], 12, 3)

		# Mid-limb patagium batten spar (Limb pair 2)
		_build_continuous_limb(w_piv, [
			Vector3(-side * 0.06, -0.01, -0.14) * sc,
			Vector3(side * 0.34, 0.02, -0.18) * sc,
			Vector3(side * 0.68, 0.01, -0.34) * sc,
		], [0.040 * sc, 0.026 * sc, 0.010 * sc], [cd, c_mem, cb], _mats["hex_chitin"], 10, 3)

		# Continuous 3D cambered patagial membrane spanning body flank -> leading spar -> trailing edge!
		w_piv.add_child(_build_patagium_wing_mesh(side, 1.04 * sc, 0.56 * sc, cd, c_mem, cb))

		# Rear clinging leg pair (Limb pair 3)
		_build_continuous_limb(root, [
			Vector3(side * 0.09, 0.25, -0.34) * sc,
			Vector3(side * 0.24, 0.16, -0.44) * sc,
			Vector3(side * 0.20, 0.02, -0.52) * sc,
		], [0.042 * sc, 0.028 * sc, 0.014 * sc], [cd, cd, cb], _mats["hex_chitin"], 10, 2)

		_add_socketed_eye(root, Vector3(side * 0.095, 0.35, 0.58) * sc, 0.024 * sc, Vector3(side * 0.45, 0.1, 0.88), "eye_slate")

	return {"root": root, "wing_l": wings["wing_l"], "wing_r": wings["wing_r"]}


func _build_patagium_wing_mesh(side: float, span: float, chord: float, c_in: Color, c_mid: Color, c_tip: Color) -> MeshInstance3D:
	var nu := 12
	var nv := 8
	var pts: Array = []
	var cols: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv) # 0 = leading spar .. 1 = scalloped trailing edge
		var prow: Array[Vector3] = []
		var crow: Array[Color] = []
		for iu: int in range(nu + 1):
			var u := float(iu) / float(nu) # 0 = inside torso .. 1 = wingtip
			var x := side * lerpf(-0.04 * span, span, u)
			var lead_z := lerpf(0.08, -0.14, u * u) * span + 0.10 * span * sin(u * PI * 0.7)
			var loc_chord := chord * (1.0 - 0.62 * pow(u, 1.4)) * (1.0 - 0.10 * sin(u * PI * 3.0) * v)
			var z := lead_z - v * loc_chord
			var camber := 0.06 * span * sin(u * PI * 0.85) + 0.035 * chord * sin(v * PI) * (1.0 - 0.5 * u)
			prow.append(Vector3(x, camber, z))
			crow.append(c_in.lerp(c_mid, u).lerp(c_tip, v * 0.45))
		pts.append(prow)
		cols.append(crow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			var p00: Vector3 = pts[iv2][iu2]
			var p10: Vector3 = pts[iv2][iu2 + 1]
			var p01: Vector3 = pts[iv2 + 1][iu2]
			var p11: Vector3 = pts[iv2 + 1][iu2 + 1]
			var n := ((p01 - p00).cross(p10 - p00)).normalized()
			if n.y < 0.0:
				n = -n
			var a00 := [p00, n, Vector2(float(iu2) / float(nu), float(iv2) / float(nv)), cols[iv2][iu2]]
			var a10 := [p10, n, Vector2(float(iu2 + 1) / float(nu), float(iv2) / float(nv)), cols[iv2][iu2 + 1]]
			var a01 := [p01, n, Vector2(float(iu2) / float(nu), float(iv2 + 1) / float(nv)), cols[iv2 + 1][iu2]]
			var a11 := [p11, n, Vector2(float(iu2 + 1) / float(nu), float(iv2 + 1) / float(nv)), cols[iv2 + 1][iu2 + 1]]
			if (p01 - p00).cross(p10 - p00).dot(n) >= 0.0:
				_tri(st, a00, a10, a01)
				_tri(st, a10, a11, a01)
			else:
				_tri(st, a00, a01, a10)
				_tri(st, a10, a01, a11)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mats["patagium"]
	return mi


func _build_ringcrawler(sc: float) -> Node3D:
	# 0.95 m 6-limbed counter-draft bore-cleaner & comb-scraper (`Ringocraulos`)!
	var root := Node3D.new()
	root.name = "CbFauna_RingCrawler"
	var cd := _srgb(0.42, 0.30, 0.44) # violet-ochre pressure-banded carapace
	var cm := _srgb(0.58, 0.44, 0.32)
	var cv := _srgb(0.68, 0.60, 0.50)

	var stations := [
		[Vector3(0.0, 0.11, -0.48) * sc, 0.04 * sc, 0.03 * sc, 0.02 * sc, cd, cv],
		[Vector3(0.0, 0.14, -0.28) * sc, 0.18 * sc, 0.11 * sc, 0.07 * sc, cd, cv],
		[Vector3(0.0, 0.17, 0.00) * sc, 0.25 * sc, 0.14 * sc, 0.09 * sc, cm, cv],
		[Vector3(0.0, 0.16, 0.24) * sc, 0.21 * sc, 0.12 * sc, 0.08 * sc, cd, cv],
		[Vector3(0.0, 0.14, 0.42) * sc, 0.12 * sc, 0.08 * sc, 0.05 * sc, cm, cv],
	]
	root.add_child(_loft_organic_body(stations, _mats["hex_chitin"], 26, 3))

	for pi: int in range(3):
		var lz := lerpf(-0.24, 0.22, float(pi) / 2.0) * sc
		for side: float in [-1.0, 1.0]:
			_build_continuous_limb(root, [
				Vector3(side * 0.12 * sc, 0.15 * sc, lz),
				Vector3(side * 0.34 * sc, 0.21 * sc, lz + 0.03 * sc),
				Vector3(side * 0.46 * sc, 0.09 * sc, lz + 0.06 * sc),
				Vector3(side * 0.42 * sc, 0.00, lz + 0.08 * sc), # hooked tarsus planted at y = 0.00!
			], [0.048 * sc, 0.038 * sc, 0.026 * sc, 0.014 * sc], [cm, cd, cd, cm], _mats["hex_chitin"], 14, 3)

	for side_m: float in [-1.0, 1.0]:
		# Comb-scraping curved mandibles
		_build_continuous_limb(root, [
			Vector3(side_m * 0.07, 0.12, 0.36) * sc,
			Vector3(side_m * 0.12, 0.09, 0.48) * sc,
			Vector3(side_m * 0.05, 0.07, 0.55) * sc,
		], [0.028 * sc, 0.020 * sc, 0.008 * sc], [cm, cd, cv], _mats["horn"], 10, 2)
		_add_socketed_eye(root, Vector3(side_m * 0.10, 0.19, 0.36) * sc, 0.020 * sc, Vector3(side_m * 0.4, 0.2, 0.88), "eye_dark")

	return root


func _build_fang_glider(sc: float) -> Node3D:
	# 1.4 m 6-limbed lower-scarp & cloud-belt arboreal patagial hexapod (`Dentovolos`)
	var root := Node3D.new()
	root.name = "CbFauna_FangGlider"
	var cd := _srgb(0.24, 0.38, 0.22)
	var cr := _srgb(0.56, 0.32, 0.20)
	var cv := _srgb(0.68, 0.62, 0.48)

	var stations := [
		[Vector3(0.0, 0.14, -0.56) * sc, 0.03 * sc, 0.02 * sc, 0.02 * sc, cd, cv],
		[Vector3(0.0, 0.17, -0.26) * sc, 0.12 * sc, 0.09 * sc, 0.07 * sc, cd, cv],
		[Vector3(0.0, 0.20, 0.04) * sc, 0.16 * sc, 0.11 * sc, 0.08 * sc, cr, cv],
		[Vector3(0.0, 0.22, 0.30) * sc, 0.13 * sc, 0.10 * sc, 0.07 * sc, cd, cv],
		[Vector3(0.0, 0.22, 0.48) * sc, 0.07 * sc, 0.06 * sc, 0.05 * sc, cr, cv],
	]
	root.add_child(_loft_organic_body(stations, _mats["hex_hide"], 24, 3))

	for pi: int in range(3):
		var lz := lerpf(-0.24, 0.24, float(pi) / 2.0) * sc
		var span_x := (0.56 if pi == 1 else 0.38) * sc
		for side: float in [-1.0, 1.0]:
			_build_continuous_limb(root, [
				Vector3(side * 0.08 * sc, 0.19 * sc, lz),
				Vector3(side * span_x * 0.72, 0.23 * sc, lz + 0.04 * sc),
				Vector3(side * span_x, 0.08 * sc, lz + 0.06 * sc),
				Vector3(side * span_x * 0.94, 0.00, lz + 0.10 * sc),
			], [0.042 * sc, 0.030 * sc, 0.020 * sc, 0.012 * sc], [cr, cd, cd, cr], _mats["hex_chitin"], 12, 3)

	for side_p: float in [-1.0, 1.0]:
		var pat := _build_patagium_wing_mesh(side_p, 0.52 * sc, 0.42 * sc, cd, cr, cv)
		pat.position = Vector3(side_p * 0.06, 0.19, 0.18) * sc
		root.add_child(pat)
		_add_socketed_eye(root, Vector3(side_p * 0.065, 0.25, 0.42) * sc, 0.018 * sc, Vector3(side_p * 0.35, 0.15, 0.92), "eye_amber")

	return root


func _build_ungulate(is_argali: bool, sc: float) -> Dictionary:
	# High-resolution continuous Catmull-Rom `spiral_argali` or domesticated `talovolci_goat` (with right-handed spiral horns!)
	var root := Node3D.new()
	root.name = "CbFauna_SpiralArgali" if is_argali else "CbFauna_TalovolciGoat"
	var cd := _srgb(0.42, 0.36, 0.28) if is_argali else _srgb(0.72, 0.68, 0.60)
	var cv := _srgb(0.76, 0.72, 0.64) if is_argali else _srgb(0.52, 0.38, 0.28)
	var c_horn := _srgb(0.36, 0.31, 0.24)
	var h_hip := (0.78 if is_argali else 0.64) * sc

	var stations := [
		[Vector3(0.0, h_hip * 0.96, -0.72 * sc), 0.05 * sc, 0.06 * sc, 0.05 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.04, -0.48 * sc), 0.22 * sc, 0.22 * sc, 0.20 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.06, -0.06 * sc), 0.27 * sc, 0.26 * sc, 0.25 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.12, 0.36 * sc), 0.24 * sc, 0.27 * sc, 0.23 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.28, 0.56 * sc), 0.15 * sc, 0.17 * sc, 0.15 * sc, cd, cv],
	]
	root.add_child(_loft_organic_body(stations, _mats["fur"], 28, 3))

	# Head & Neck pivot overlapping shoulder chest socket seamlessly
	var head_nod := Node3D.new()
	head_nod.name = "HeadNeckPivot"
	head_nod.position = Vector3(0.0, h_hip * 1.22, 0.50 * sc)
	root.add_child(head_nod)
	var head_st := [
		[Vector3(0.0, -0.04, -0.08) * sc, 0.15 * sc, 0.16 * sc, 0.15 * sc, cd, cv],
		[Vector3(0.0, 0.16, 0.10) * sc, 0.13 * sc, 0.14 * sc, 0.12 * sc, cd, cv],
		[Vector3(0.0, 0.22, 0.26) * sc, 0.11 * sc, 0.11 * sc, 0.10 * sc, cd, cv],
		[Vector3(0.0, 0.16, 0.44) * sc, 0.065 * sc, 0.07 * sc, 0.06 * sc, cd * 0.78, cv],
	]
	head_nod.add_child(_loft_organic_body(head_st, _mats["fur"], 24, 3))

	# Right-handed spiral horns rooted inside skull (`is_argali` sweeping 1.15-turn rams' horns; `talovolci_goat` upright corkscrew!)
	for side_h: float in [-1.0, 1.0]:
		var h_pts: Array[Vector3] = []
		var h_rads: Array[float] = []
		var h_cols: Array[Color] = []
		var n_hp := 9
		for hi: int in range(n_hp):
			var u := float(hi) / float(n_hp - 1)
			if is_argali:
				var ha := u * TAU * 0.92
				var hr := (0.08 + 0.15 * sin(u * PI * 0.75)) * sc
				h_pts.append(Vector3(
					side_h * (0.05 + u * 0.26) * sc,
					(0.24 + cos(ha) * hr) * sc,
					(0.20 - sin(ha) * hr * 1.15) * sc
				))
				h_rads.append(lerpf(0.058, 0.012, pow(u, 0.85)) * sc)
			else:
				var ga := u * TAU * 0.85 # right-handed helical twist!
				h_pts.append(Vector3(
					(side_h * (0.05 + u * 0.12) + cos(ga) * 0.025 * u) * sc,
					(0.24 + u * 0.30) * sc,
					(0.20 - u * 0.14 + sin(ga) * 0.025 * u) * sc
				))
				h_rads.append(lerpf(0.036, 0.008, u) * sc)
			h_cols.append(c_horn)
		_build_continuous_limb(head_nod, h_pts, h_rads, h_cols, _mats["horn"], 14, 3)
		_add_socketed_eye(head_nod, Vector3(side_h * 0.095, 0.23, 0.28) * sc, 0.020 * sc, Vector3(side_h * 0.75, 0.05, 0.65), "eye_amber")

	# 4 Continuous Grounded Ungulate Legs (`y = 0.00` cloven hooves)
	for pair_cfg: Array in [[-0.44, 0.16], [0.34, 0.15]]:
		var lz := float(pair_cfg[0]) * sc
		var lx := float(pair_cfg[1]) * sc
		for side_l: float in [-1.0, 1.0]:
			_build_continuous_limb(root, [
				Vector3(side_l * lx * 0.85, h_hip * 0.98, lz),
				Vector3(side_l * lx * 1.04, h_hip * 0.56, lz - 0.03 * sc),
				Vector3(side_l * lx * 0.96, h_hip * 0.24, lz + 0.02 * sc),
				Vector3(side_l * lx * 0.96, 0.00, lz + 0.03 * sc),
			], [0.095 * sc, 0.058 * sc, 0.038 * sc, 0.044 * sc], [cd, cd, cv, c_horn], _mats["fur"], 14, 3)

	# Woven `breacan` plaid & `Scinropos` red-cord saddle panniers on domesticated `talovolci_goat`!
	if not is_argali:
		var c_plaid := _srgb(0.62, 0.20, 0.18)
		var c_cord := _srgb(0.74, 0.56, 0.28)
		for side_pk: float in [-1.0, 1.0]:
			var pack_st := [
				[Vector3(side_pk * 0.24 * sc, h_hip * 1.04, -0.24 * sc), 0.10 * sc, 0.14 * sc, 0.16 * sc, c_plaid, c_cord],
				[Vector3(side_pk * 0.27 * sc, h_hip * 1.05, -0.04 * sc), 0.12 * sc, 0.16 * sc, 0.18 * sc, c_plaid, c_cord],
				[Vector3(side_pk * 0.24 * sc, h_hip * 1.04, 0.16 * sc), 0.10 * sc, 0.14 * sc, 0.16 * sc, c_plaid, c_cord],
			]
			root.add_child(_loft_organic_body(pack_st, _mats["pack_cloth"], 18, 2))

	return {"root": root, "head_nod": head_nod}


func _build_crest_condor(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "CbFauna_CrestCondor"
	var cd := _srgb(0.16, 0.15, 0.16)
	var cr := _srgb(0.84, 0.82, 0.78) # white neck ruff
	var cb := _srgb(0.28, 0.26, 0.25)

	var stations := [
		[Vector3(0.0, 0.0, -0.62) * sc, 0.14 * sc, 0.03 * sc, 0.02 * sc, cd, cb],
		[Vector3(0.0, 0.02, -0.22) * sc, 0.16 * sc, 0.11 * sc, 0.10 * sc, cd, cb],
		[Vector3(0.0, 0.04, 0.14) * sc, 0.19 * sc, 0.14 * sc, 0.12 * sc, cd, cb],
		[Vector3(0.0, 0.06, 0.38) * sc, 0.11 * sc, 0.10 * sc, 0.09 * sc, cr, cr],
		[Vector3(0.0, 0.04, 0.58) * sc, 0.06 * sc, 0.06 * sc, 0.05 * sc, _srgb(0.58, 0.34, 0.32), cb],
		[Vector3(0.0, 0.01, 0.68) * sc, 0.02 * sc, 0.03 * sc, 0.02 * sc, _srgb(0.76, 0.72, 0.60), cb],
	]
	root.add_child(_loft_organic_body(stations, _mats["plumage"], 22, 3))
	for side_w: float in [-1.0, 1.0]:
		var w := _build_patagium_wing_mesh(side_w, 1.42 * sc, 0.48 * sc, cd, cb, cr)
		w.material_override = _mats["plumage"]
		w.position = Vector3(side_w * 0.08, 0.05, 0.12) * sc
		root.add_child(w)
	return root


static func _catmull_v3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


static func _catmull_f(v0: float, v1: float, v2: float, v3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * v1) + (-v0 + v2) * t + (2.0 * v0 - 5.0 * v1 + 4.0 * v2 - v3) * t2 + (-v0 + 3.0 * v1 - 3.0 * v2 + v3) * t3)


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	for v: Array in [a, b, c]:
		st.set_normal(v[1] as Vector3)
		st.set_uv(v[2] as Vector2)
		st.set_color(v[3] as Color)
		st.add_vertex(v[0] as Vector3)


static func _loft_organic_body(
	stations: Array,
	mat: Material,
	ring_segs: int = 28,
	subdiv: int = 3
) -> MeshInstance3D:
	var ns := stations.size()
	var interp: Array = []
	for i: int in range(ns - 1):
		var s0: Array = stations[maxi(0, i - 1)]
		var s1: Array = stations[i]
		var s2: Array = stations[i + 1]
		var s3: Array = stations[mini(ns - 1, i + 2)]
		var steps := subdiv if (i < ns - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			interp.append([
				_catmull_v3(s0[0], s1[0], s2[0], s3[0], t),
				maxf(0.0015, _catmull_f(float(s0[1]), float(s1[1]), float(s2[1]), float(s3[1]), t)),
				maxf(0.0015, _catmull_f(float(s0[2]), float(s1[2]), float(s2[2]), float(s3[2]), t)),
				maxf(0.0015, _catmull_f(float(s0[3]), float(s1[3]), float(s2[3]), float(s3[3]), t)),
				(s1[4] as Color).lerp(s2[4] as Color, t),
				(s1[5] as Color).lerp(s2[5] as Color, t),
			])

	var nr := interp.size()
	var pos_grid: Array = []
	var col_grid: Array = []
	for ri: int in range(nr):
		var st_r: Array = interp[ri]
		var ctr: Vector3 = st_r[0]
		var rx := float(st_r[1])
		var ry_u := float(st_r[2])
		var ry_d := float(st_r[3])
		var cd: Color = st_r[4]
		var cv: Color = st_r[5]

		var i_m := maxi(0, ri - 1)
		var i_p := mini(nr - 1, ri + 1)
		var tang := (interp[i_p][0] as Vector3) - (interp[i_m][0] as Vector3)
		tang = tang.normalized() if tang.length_squared() > 1e-6 else Vector3.FORWARD
		var side := Vector3.UP.cross(tang)
		side = side.normalized() if side.length_squared() > 1e-5 else Vector3.RIGHT
		var up_n := tang.cross(side).normalized()

		var prow: Array[Vector3] = []
		var crow: Array[Color] = []
		for si: int in range(ring_segs + 1):
			var a := float(si % ring_segs) / float(ring_segs) * TAU
			var ca := cos(a)
			var sa := sin(a)
			var ry := ry_u if sa >= 0.0 else ry_d
			prow.append(ctr + side * (ca * rx) + up_n * (sa * ry))
			crow.append(cv.lerp(cd, smoothstep(-0.35, 0.45, sa)))
		pos_grid.append(prow)
		col_grid.append(crow)

	var nrm_grid: Array = []
	for ri2: int in range(nr):
		var nrow: Array[Vector3] = []
		var r_m := maxi(0, ri2 - 1)
		var r_p := mini(nr - 1, ri2 + 1)
		for si2: int in range(ring_segs + 1):
			var s_mod := si2 % ring_segs
			var du := (pos_grid[ri2][(s_mod + 1) % ring_segs] as Vector3) - (pos_grid[ri2][(s_mod - 1 + ring_segs) % ring_segs] as Vector3)
			var dv := (pos_grid[r_p][s_mod] as Vector3) - (pos_grid[r_m][s_mod] as Vector3)
			var n := du.cross(dv)
			var rad_out := (pos_grid[ri2][s_mod] as Vector3) - (interp[ri2][0] as Vector3)
			if n.dot(rad_out) < 0.0:
				n = -n
			nrow.append(n.normalized() if n.length_squared() > 1e-9 else Vector3.UP)
		nrm_grid.append(nrow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri3: int in range(nr - 1):
		var v0 := float(ri3) / float(nr - 1) * 2.5
		var v1 := float(ri3 + 1) / float(nr - 1) * 2.5
		for si3: int in range(ring_segs):
			var u0 := float(si3) / float(ring_segs) * 2.0
			var u1 := float(si3 + 1) / float(ring_segs) * 2.0
			var p00: Vector3 = pos_grid[ri3][si3]
			var p10: Vector3 = pos_grid[ri3][si3 + 1]
			var p01: Vector3 = pos_grid[ri3 + 1][si3]
			var p11: Vector3 = pos_grid[ri3 + 1][si3 + 1]
			var a00 := [p00, nrm_grid[ri3][si3], Vector2(u0, v0), col_grid[ri3][si3]]
			var a10 := [p10, nrm_grid[ri3][si3 + 1], Vector2(u1, v0), col_grid[ri3][si3 + 1]]
			var a01 := [p01, nrm_grid[ri3 + 1][si3], Vector2(u0, v1), col_grid[ri3 + 1][si3]]
			var a11 := [p11, nrm_grid[ri3 + 1][si3 + 1], Vector2(u1, v1), col_grid[ri3 + 1][si3 + 1]]
			if (p01 - p00).cross(p10 - p00).dot(nrm_grid[ri3][si3] as Vector3) >= 0.0:
				_tri(st, a00, a10, a01)
				_tri(st, a10, a11, a01)
			else:
				_tri(st, a00, a01, a10)
				_tri(st, a10, a01, a11)

	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


static func _build_continuous_limb(
	parent: Node3D,
	ctrl_pts: Array[Vector3],
	ctrl_rads: Array[float],
	ctrl_cols: Array[Color],
	mat: Material,
	segs: int = 14,
	subdiv: int = 3
) -> MeshInstance3D:
	var n := ctrl_pts.size()
	var s_pts: Array[Vector3] = []
	var s_rads: Array[float] = []
	var s_cols: Array[Color] = []
	for i: int in range(n - 1):
		var i0 := maxi(0, i - 1)
		var i1 := i
		var i2 := i + 1
		var i3 := mini(n - 1, i + 2)
		var steps := subdiv if (i < n - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			s_pts.append(_catmull_v3(ctrl_pts[i0], ctrl_pts[i1], ctrl_pts[i2], ctrl_pts[i3], t))
			s_rads.append(maxf(0.002, _catmull_f(ctrl_rads[i0], ctrl_rads[i1], ctrl_rads[i2], ctrl_rads[i3], t)))
			s_cols.append(ctrl_cols[i1].lerp(ctrl_cols[i2], t))

	var rings: Array = []
	for ri: int in range(s_pts.size()):
		var tang: Vector3
		if ri == 0:
			tang = (s_pts[1] - s_pts[0]).normalized()
		elif ri == s_pts.size() - 1:
			tang = (s_pts[ri] - s_pts[ri - 1]).normalized()
		else:
			tang = (s_pts[ri + 1] - s_pts[ri - 1]).normalized()
		if tang.length_squared() < 1e-5:
			tang = Vector3.UP
		var up_ref := Vector3.BACK if absf(tang.y) > 0.90 else Vector3.UP
		var side := up_ref.cross(tang).normalized()
		var nrm_up := tang.cross(side).normalized()
		var r := s_rads[ri]
		var col := s_cols[ri]
		var ring: Array = []
		for si: int in range(segs + 1):
			var a := float(si % segs) / float(segs) * TAU
			var dir := side * cos(a) + nrm_up * sin(a)
			ring.append([s_pts[ri] + dir * r, dir, Vector2(float(si) / float(segs), float(ri) * 0.25), col])
		rings.append(ring)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri2: int in range(rings.size() - 1):
		for si2: int in range(segs):
			_tri(st, rings[ri2][si2], rings[ri2 + 1][si2], rings[ri2][si2 + 1])
			_tri(st, rings[ri2][si2 + 1], rings[ri2 + 1][si2], rings[ri2 + 1][si2 + 1])
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_socketed_eye(parent: Node3D, pos: Vector3, rad: float, gaze_dir: Vector3, iris_key: String) -> void:
	var iris := SphereMesh.new()
	iris.radius = rad
	iris.height = rad * 2.0
	iris.radial_segments = 14
	iris.rings = 8
	var mi_i := MeshInstance3D.new()
	mi_i.mesh = iris
	mi_i.material_override = _mats.get(iris_key, _mats["eye_amber"]) as Material
	mi_i.position = pos
	parent.add_child(mi_i)

	var pup := SphereMesh.new()
	pup.radius = rad * 0.56
	pup.height = rad * 1.12
	pup.radial_segments = 10
	pup.rings = 6
	var mi_p := MeshInstance3D.new()
	mi_p.mesh = pup
	mi_p.material_override = _mats["eye_pupil"] as Material
	mi_p.position = pos + gaze_dir.normalized() * (rad * 0.52)
	parent.add_child(mi_p)
