extends RefCounted
## GALVANIC RIFT BATTERY NATIVE FAUNA (`godot/galvanic/gv_fauna.gd`).
## Articulated, 1K-PBR-dressed, 60 FPS animated vertebrate-grade hexapods (`biomes/galvanic/PLAN.md` §8:
## "Vertebrate-grade hexapods only, never insects") pickable via BiomeTestbed's Object Inspector (`I`):
##
##   1. `ochre-wader`          (The Ochre Wader — `PLAN.md` §8 canonical endemic: heron-stature 1.55 m six-limbed
##                              acid-stream wader with thick black acid-proof keratin leg-sheaths, rust-ochre &
##                              cream-slate plumage, smooth S-curved neck, and a flat spatulate platypus-like
##                              electroreceptive bill sweeping wine-red pH 2 acid streams to crop Brass Mast frills!)
##   2. `sulfide-skitter`      (Pyrite-Scute Strand Hexapod — 0.65 m low armored six-legged vertebrate hexapod clad
##                              in peacock-tarnished sulfide-resistant dermal scutes patrolling dry sulfur runners)
##   3. `gossan-margin-grazer` (Rift-Margin Iron-Horn Browser — 1.48 m six-limbed russet-hide XV savanna browser
##                              strictly restricted to neutral dry ground above the zinc-toxicity line on `gossan`)
##
## CANONICAL INVARIANT (`PLAN.md` §2 & §16 `noGlow`):
##   STRICTLY ZERO `emission_enabled`, ZERO self-emission, and ZERO bioluminescence anywhere.

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

const SPECIES_LIST := ["ochre-wader", "sulfide-skitter", "gossan-margin-grazer"]

const SPECIES_INFO := {
	"ochre-wader": {
		"name": "Ochre Wader (Electrodromas tinto)",
		"role": "electroreceptive_acid_wader",
		"radius": 1.15,
		"note": "Galvanic Rift Battery (2.21 atm, pH 2 streams) · Six-limbed heron-sized wader with thick black acid-proof keratin leg sheaths and an electroreceptive spatulate bill that locates Brass Mast frills by their 0.4 V electric field. Zero bioluminescence.",
	},
	"sulfide-skitter": {
		"name": "Tarnish-Scute Strand Hexapod (Pyritobates cursor)",
		"role": "strand_forager",
		"radius": 0.78,
		"note": "Galvanic Gossan Strand & Deep Rim (2.21 atm) · Low six-limbed vertebrate hexapod armoured in peacock-tarnished keratin scutes, foraging along dry elemental-sulfur runners above the anoxic brine line. Zero bioluminescence.",
	},
	"gossan-margin-grazer": {
		"name": "Gossan-Edge Iron-Horn Browser (Savannaceros ferreus)",
		"role": "savanna_margin_browser",
		"radius": 1.42,
		"note": "Gossan Hills Neutral Footslope (2.10 atm, XV savanna margin) · Six-limbed russet-hide Rift browser strictly keeping above the pH 5.4 zinc-toxicity boundary among dragon trees and baobabs. Zero bioluminescence.",
	},
}

var _mats := {}
var _meshes := {}
var _built_protos := false

var animals: Array = []
var by_species := {}
var species_anchors := {}
var stats := {}
var _clock := 0.0


func ensure_prototypes(lib_dir: String, tex_fn: Callable) -> void:
	if _built_protos:
		return
	_built_protos = true
	_build_materials(lib_dir, tex_fn)
	_build_all_species_meshes()


func _make_pbr(lib_dir: String, tex_fn: Callable, folder: String, desat: float, n_scale: float,
		r_lift: float, rough_k: float, irid := false,
		ir_a := Vector3(1.24, 1.06, 0.72), ir_b := Vector3(0.54, 0.80, 1.66)) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("rough_k", rough_k)
	sm.set_shader_parameter("dream_k", 0.0)
	var at: Texture2D = tex_fn.call(lib_dir + folder + "/albedo.jpg", "albedo")
	if at == null:
		at = tex_fn.call(lib_dir + folder + "/albedo.png", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", desat)
	var nt: Texture2D = tex_fn.call(lib_dir + folder + "/normal.jpg", "normal")
	if nt == null:
		nt = tex_fn.call(lib_dir + folder + "/normal.png", "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt: Texture2D = tex_fn.call(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
	return sm


func _build_materials(lib_dir: String, tex_fn: Callable) -> void:
	# Strictly ZERO emissive materials anywhere (`PLAN.md` §2 `noGlow`)!
	# Note: `desat_gain = 2.0` normalises luma to ~0.45..0.55 so vertex colours control plumage & keratin boots cleanly;
	# `desat_gain = 0.0` preserves the full native 1K PBR library colour!
	_mats["keratin_boot"] = _make_pbr(lib_dir, tex_fn, "bone.horn", 1.75, 0.90, 0.04, 0.24, false)
	_mats["wader_plume"]  = _make_pbr(lib_dir, tex_fn, "surface.cushion", 2.15, 1.20, 0.18, 0.76, false)
	_mats["tarnish_scute"]= _make_pbr(lib_dir, tex_fn, "organic.reef.galvanic", 0.0, 1.28, 0.12, 0.36, true)
	_mats["russet_hide"]  = _make_pbr(lib_dir, tex_fn, "organic.pleat.skin", 0.0, 1.20, 0.14, 0.62, false)


static func _mi(mesh: ArrayMesh, mat: Material, nm := "Part") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = nm
	n.mesh = mesh
	n.material_override = mat
	return n


func _build_all_species_meshes() -> void:
	# 1. OCHRE WADER (`1.55 m` tall heron-like 6-limbed acid-stream wader with thick black keratin leg boots & electro-bill)
	var ow_body := RfGeo._new_buf()
	# Pale cream-slate breast & underbody
	RfGeo._add_ellipsoid(ow_body, Vector3(0.0, 0.04, 0.0), Vector3(0.24, 0.26, 0.52),
		Color(0.54, 0.44, 0.34), Color(0.68, 0.62, 0.54), 14, 9)
	# Warm schwertmannite rust-ochre wing-fold mantle & tail covert plumes
	RfGeo._add_ellipsoid(ow_body, Vector3(0.0, 0.11, -0.08), Vector3(0.27, 0.18, 0.46),
		Color(0.78, 0.34, 0.10), Color(0.52, 0.24, 0.08), 12, 7)
	RfGeo._add_tube(ow_body, [Vector3(0.0, 0.04, -0.44), Vector3(0.0, -0.02, -0.64), Vector3(0.0, -0.09, -0.84)],
		[0.14, 0.08, 0.028], [Color(0.62, 0.28, 0.09), Color(0.46, 0.22, 0.08), Color(0.32, 0.18, 0.08)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)

	var ow_neck := RfGeo._new_buf()
	var ow_bill := RfGeo._new_buf()
	# Smooth 9-station S-curved heron neck + sculpted head + ochre occipital crest plume
	var neck_pts := [
		Vector3(0.0, 0.0, 0.0),
		Vector3(0.0, 0.10, -0.04),
		Vector3(0.0, 0.21, -0.07),
		Vector3(0.0, 0.33, -0.05),
		Vector3(0.0, 0.45, 0.01),
		Vector3(0.0, 0.56, 0.08),
		Vector3(0.0, 0.64, 0.15),
		Vector3(0.0, 0.69, 0.21),
	]
	var neck_rads := [0.105, 0.086, 0.072, 0.064, 0.060, 0.058, 0.066, 0.082]
	var neck_cols := [
		Color(0.62, 0.54, 0.44),
		Color(0.66, 0.56, 0.44),
		Color(0.70, 0.52, 0.36),
		Color(0.74, 0.46, 0.26),
		Color(0.76, 0.42, 0.20),
		Color(0.72, 0.44, 0.24),
		Color(0.62, 0.50, 0.38),
		Color(0.48, 0.42, 0.36),
	]
	RfGeo._add_tube(ow_neck, neck_pts, neck_rads, neck_cols, 10, 1.0, 1.2, 1.0, 1.0, 0.0)
	# Trailing ochre crest plume behind the head
	RfGeo._add_tube(ow_neck, [Vector3(0.0, 0.71, 0.17), Vector3(0.0, 0.74, 0.02), Vector3(0.0, 0.70, -0.14)],
		[0.036, 0.024, 0.008], [Color(0.82, 0.36, 0.10), Color(0.88, 0.42, 0.12), Color(0.72, 0.30, 0.08)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	# Spatulate platypus-like electroreceptive bill + dark non-emissive obsidian eyes
	RfGeo._add_ellipsoid(ow_bill, Vector3(0.0, 0.67, 0.40), Vector3(0.072, 0.024, 0.21),
		Color(0.14, 0.13, 0.15), Color(0.09, 0.09, 0.10), 12, 6)
	for sd in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(ow_bill, Vector3(sd * 0.068, 0.70, 0.22), Vector3(0.022, 0.022, 0.026),
			Color(0.06, 0.05, 0.05), Color(0.04, 0.04, 0.04), 7, 5)

	# Long thick black acid-proof keratin-sheathed wading leg (3 pairs = 6 limbs!)
	var ow_leg := RfGeo._new_buf()
	RfGeo._add_tube(ow_leg, [
		Vector3(0.0, 0.0, 0.0),
		Vector3(0.03, -0.44, -0.05),
		Vector3(0.02, -0.96, 0.04),
	], [0.064, 0.044, 0.034],
		[Color(0.18, 0.16, 0.16), Color(0.08, 0.08, 0.09), Color(0.06, 0.06, 0.07)],
		8, 1.0, 1.4, 1.0, 1.0, 0.0)
	# Splayed 3-toed acid-mud wading foot
	for ti in [-1, 0, 1]:
		var ta := float(ti) * 0.42
		RfGeo._add_tube(ow_leg, [Vector3(0.02, -0.95, 0.04), Vector3(0.02 + sin(ta) * 0.14, -0.98, 0.04 + cos(ta) * 0.18)],
			[0.024, 0.012], [Color(0.07, 0.07, 0.08), Color(0.07, 0.07, 0.08)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["ochre-wader"] = {
		"body": RfGeo._commit_mesh(ow_body, false),
		"neck": RfGeo._commit_mesh(ow_neck, false),
		"bill": RfGeo._commit_mesh(ow_bill, false),
		"leg": RfGeo._commit_mesh(ow_leg, false),
	}

	# 2. SULFIDE-SKITTER (`0.65 m` low armored peacock-tarnished 6-legged strand hexapod)
	var sk_shell := RfGeo._new_buf()
	var sk_head := RfGeo._new_buf()
	var sk_leg := RfGeo._new_buf()
	for seg_i in 3:
		var zo := (1.0 - float(seg_i)) * 0.24
		var rw := 0.24 - absf(1.0 - float(seg_i)) * 0.04
		RfGeo._add_ellipsoid(sk_shell, Vector3(0.0, 0.06, zo), Vector3(rw, 0.13, 0.20),
			Color(1.04, 0.96, 0.88), Color(0.76, 0.72, 0.80), 10, 6)
	RfGeo._add_tube(sk_shell, [Vector3(0.0, 0.04, -0.34), Vector3(0.0, 0.01, -0.68)],
		[0.10, 0.02], [Color(0.96, 0.90, 0.82), Color(0.72, 0.68, 0.74)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_ellipsoid(sk_head, Vector3(0.0, 0.02, 0.14), Vector3(0.14, 0.09, 0.16),
		Color(1.08, 1.00, 0.90), Color(0.80, 0.76, 0.84), 9, 5)
	RfGeo._add_tube(sk_leg, [Vector3(0.0, 0.0, 0.0), Vector3(0.18, -0.06, 0.0), Vector3(0.26, -0.28, 0.02)],
		[0.042, 0.032, 0.018], [Color(0.18, 0.16, 0.16), Color(0.10, 0.10, 0.11), Color(0.08, 0.08, 0.09)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["sulfide-skitter"] = {
		"shell": RfGeo._commit_mesh(sk_shell, false),
		"head": RfGeo._commit_mesh(sk_head, false),
		"leg": RfGeo._commit_mesh(sk_leg, false),
	}

	# 3. GOSSAN-MARGIN-GRAZER (`1.48 m` six-limbed russet-hide savanna browser above the zinc-toxicity line)
	var gr_body := RfGeo._new_buf()
	var gr_head := RfGeo._new_buf()
	var gr_horn := RfGeo._new_buf()
	var gr_leg := RfGeo._new_buf()
	RfGeo._add_ellipsoid(gr_body, Vector3(0.0, 0.08, 0.0), Vector3(0.38, 0.40, 0.82),
		Color(1.06, 0.86, 0.72), Color(0.78, 0.62, 0.52), 12, 8)
	RfGeo._add_tube(gr_body, [Vector3(0.0, 0.10, -0.74), Vector3(0.0, -0.14, -1.18)],
		[0.11, 0.03], [Color(0.96, 0.78, 0.64), Color(0.68, 0.54, 0.44)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_ellipsoid(gr_head, Vector3(0.0, 0.22, 0.28), Vector3(0.20, 0.19, 0.30),
		Color(1.02, 0.82, 0.68), Color(0.76, 0.60, 0.50), 10, 6)
	for sd in [-1.0, 1.0]:
		RfGeo._add_tube(gr_horn, [
			Vector3(sd * 0.12, 0.34, 0.22),
			Vector3(sd * 0.28, 0.56, 0.06),
			Vector3(sd * 0.22, 0.68, -0.16),
		], [0.055, 0.036, 0.014], [Color(0.22, 0.18, 0.16), Color(0.14, 0.12, 0.12), Color(0.10, 0.09, 0.09)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_tube(gr_leg, [Vector3(0.0, 0.0, 0.0), Vector3(0.04, -0.44, -0.04), Vector3(0.02, -0.88, 0.03)],
		[0.11, 0.075, 0.055], [Color(0.94, 0.76, 0.64), Color(0.70, 0.56, 0.46), Color(0.32, 0.26, 0.24)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["gossan-margin-grazer"] = {
		"body": RfGeo._commit_mesh(gr_body, false),
		"head": RfGeo._commit_mesh(gr_head, false),
		"horn": RfGeo._commit_mesh(gr_horn, false),
		"leg": RfGeo._commit_mesh(gr_leg, false),
	}


func _spawn_one(parent: Node3D, species: String, idx: int, scale_k: float) -> Dictionary:
	var info: Dictionary = SPECIES_INFO[species]
	var root := Node3D.new()
	root.name = "GvFauna_%s_%02d" % [species, idx]
	root.scale = Vector3.ONE * scale_k

	var sb := StaticBody3D.new()
	sb.name = "PickBody"
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = float(info["radius"])
	cs.shape = sph
	cs.position = Vector3(0.0, float(info["radius"]) * 0.75, 0.0)
	sb.add_child(cs)
	sb.set_meta("krator", {
		"id": "fauna:" + species,
		"name": str(info["name"]),
		"label": str(info["name"]),
		"role": "fauna",
		"species": species,
		"note": str(info["note"]),
	})
	root.add_child(sb)

	var rec := {
		"species": species,
		"node": root,
		"head": null,
		"legs": [],
		"phase": float(idx) * 1.618,
		"home": Vector3.ZERO,
		"orbit_r": 6.0,
		"speed": 0.45,
		"in_water": false,
	}

	if species == "ochre-wader":
		var m1: Dictionary = _meshes["ochre-wader"]
		var b1 := Node3D.new(); b1.position = Vector3(0.0, 0.96, 0.0)
		b1.add_child(_mi(m1["body"], _mats["wader_plume"], "Body"))
		var nk1 := Node3D.new(); nk1.position = Vector3(0.0, 0.08, 0.40)
		nk1.add_child(_mi(m1["neck"], _mats["wader_plume"], "Neck"))
		nk1.add_child(_mi(m1["bill"], _mats["keratin_boot"], "ElectroBill"))
		b1.add_child(nk1); rec["head"] = nk1
		for zl: float in [0.22, 0.0, -0.22]:
			for sd in [-1.0, 1.0]:
				var lp := Node3D.new(); lp.position = Vector3(sd * 0.16, -0.02, zl)
				var lm := _mi(m1["leg"], _mats["keratin_boot"], "KeratinLeg")
				if sd < 0.0:
					lm.scale.x = -1.0
				lp.add_child(lm); b1.add_child(lp); (rec["legs"] as Array).append(lp)
		root.add_child(b1)
		rec["in_water"] = true

	elif species == "sulfide-skitter":
		var m2: Dictionary = _meshes["sulfide-skitter"]
		var b2 := Node3D.new(); b2.position = Vector3(0.0, 0.27, 0.0)
		b2.add_child(_mi(m2["shell"], _mats["tarnish_scute"], "TarnishCarapace"))
		var hd2 := Node3D.new(); hd2.position = Vector3(0.0, 0.03, 0.34)
		hd2.add_child(_mi(m2["head"], _mats["tarnish_scute"], "Head"))
		b2.add_child(hd2); rec["head"] = hd2
		for zl2: float in [0.20, 0.0, -0.20]:
			for sd in [-1.0, 1.0]:
				var lp2 := Node3D.new(); lp2.position = Vector3(sd * 0.14, 0.0, zl2)
				var lm2 := _mi(m2["leg"], _mats["keratin_boot"], "Leg")
				if sd < 0.0:
					lm2.scale.x = -1.0
				lp2.add_child(lm2); b2.add_child(lp2); (rec["legs"] as Array).append(lp2)
		root.add_child(b2)

	else: # gossan-margin-grazer
		var m3: Dictionary = _meshes["gossan-margin-grazer"]
		var b3 := Node3D.new(); b3.position = Vector3(0.0, 0.86, 0.0)
		b3.add_child(_mi(m3["body"], _mats["russet_hide"], "HideBody"))
		var hd3 := Node3D.new(); hd3.position = Vector3(0.0, 0.16, 0.72)
		hd3.add_child(_mi(m3["head"], _mats["russet_hide"], "Head"))
		hd3.add_child(_mi(m3["horn"], _mats["keratin_boot"], "IronHorns"))
		b3.add_child(hd3); rec["head"] = hd3
		for zl3: float in [0.46, 0.0, -0.46]:
			for sd in [-1.0, 1.0]:
				var lp3 := Node3D.new(); lp3.position = Vector3(sd * 0.28, 0.0, zl3)
				var lm3 := _mi(m3["leg"], _mats["russet_hide"], "Leg")
				if sd < 0.0:
					lm3.scale.x = -1.0
				lp3.add_child(lm3); b3.add_child(lp3); (rec["legs"] as Array).append(lp3)
		root.add_child(b3)

	parent.add_child(root)
	return rec


func clear_fauna() -> void:
	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec.get("node")
		if n != null and is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	animals.clear()
	by_species.clear()
	species_anchors.clear()
	stats.clear()


func populate_station(station_id: String, parent: Node3D, sampler: RefCounted, hero_eye: Vector3, hero_tgt: Vector3) -> Dictionary:
	clear_fauna()
	var rng := KRand.Stream.new(930500 + station_id.hash() % 7000)
	var bx: Vector4 = sampler.get("core_box")
	var fwd := Vector2(hero_tgt.x - hero_eye.x, hero_tgt.z - hero_eye.z).normalized()
	if fwd.length_squared() < 1e-4:
		fwd = Vector2(0.0, -1.0)
	var rgt := Vector2(-fwd.y, fwd.x)

	# 1. Spawn Ochre Waders wading directly in shallow acid streams & ochre terrace pools (`PLAN.md` §8)!
	var n_waders := 7 if station_id == "strand" else 5
	for wi in n_waders:
		var wx := clampf(hero_eye.x + fwd.x * (16.0 + float(wi) * 11.0) + rgt.x * ((float(wi % 3) - 1.0) * 8.5), bx.x + 22.0, bx.z - 22.0)
		var wz := clampf(hero_eye.z + fwd.y * (16.0 + float(wi) * 11.0) + rgt.y * ((float(wi % 3) - 1.0) * 8.5), bx.y + 22.0, bx.w - 22.0)
		for tr in 22:
			var tx := clampf(wx + float(rng.call("range_f", -26.0, 26.0)), bx.x + 20.0, bx.z - 20.0)
			var tz := clampf(wz + float(rng.call("range_f", -26.0, 26.0)), bx.y + 20.0, bx.w - 20.0)
			var gh := float(sampler.call("terrain_h", tx, tz))
			var wh := float(sampler.call("water_h", tx, tz))
			var moist := float(sampler.call("shore_moisture", tx, tz))
			if (wh > gh + 0.02 and wh - gh < 0.72) or moist > 0.42:
				wx = tx; wz = tz
				break
		var gy := float(sampler.call("terrain_h", wx, wz))
		var rec_w := _spawn_one(parent, "ochre-wader", wi, float(rng.call("range_f", 0.95, 1.14)))
		rec_w["home"] = Vector3(wx, gy, wz)
		rec_w["orbit_r"] = float(rng.call("range_f", 1.8, 4.2))
		rec_w["speed"] = float(rng.call("range_f", 0.24, 0.36))
		animals.append(rec_w)
		by_species["ochre-wader"] = int(by_species.get("ochre-wader", 0)) + 1
		if not species_anchors.has("ochre-wader"):
			species_anchors["ochre-wader"] = Vector3(wx, gy, wz)

	# 2. Spawn Tarnish-Scute Strand Hexapods on dry oxidising sulfide mud & sulfur runners
	var n_skit := 8 if station_id in ["strand", "deep"] else 6
	for si in n_skit:
		var sx := clampf(hero_eye.x + fwd.x * float(rng.call("range_f", 12.0, 82.0)) + rgt.x * float(rng.call("range_f", -42.0, 42.0)), bx.x + 22.0, bx.z - 22.0)
		var sz := clampf(hero_eye.z + fwd.y * float(rng.call("range_f", 12.0, 82.0)) + rgt.y * float(rng.call("range_f", -42.0, 42.0)), bx.y + 22.0, bx.w - 22.0)
		var sgy := float(sampler.call("terrain_h", sx, sz))
		var swh := float(sampler.call("water_h", sx, sz))
		if swh > sgy - 0.10:
			sx = clampf(hero_eye.x + rgt.x * 16.0, bx.x + 22.0, bx.z - 22.0)
			sz = clampf(hero_eye.z + rgt.y * 16.0, bx.y + 22.0, bx.w - 22.0)
			sgy = float(sampler.call("terrain_h", sx, sz))
		var rec_s := _spawn_one(parent, "sulfide-skitter", si, float(rng.call("range_f", 0.92, 1.18)))
		rec_s["home"] = Vector3(sx, sgy, sz)
		rec_s["orbit_r"] = float(rng.call("range_f", 3.0, 6.2))
		rec_s["speed"] = float(rng.call("range_f", 0.42, 0.68))
		animals.append(rec_s)
		by_species["sulfide-skitter"] = int(by_species.get("sulfide-skitter", 0)) + 1
		if not species_anchors.has("sulfide-skitter"):
			species_anchors["sulfide-skitter"] = Vector3(sx, sgy, sz)

	# 3. On `gossan`, spawn Iron-Horn Savanna-Margin Browsers strictly on dry neutral hillside edges (`|x| > 85 m`, away from the central `x ~ 0` ore/acid line!)
	if station_id == "gossan":
		for gi in 5:
			var side_g := -1.0 if gi % 2 == 0 else 1.0
			var gx := clampf(side_g * float(rng.call("range_f", 95.0, 195.0)), bx.x + 24.0, bx.z - 24.0)
			var gz := clampf(float(rng.call("range_f", 110.0, 340.0)), bx.y + 24.0, bx.w - 24.0)
			var ggy := float(sampler.call("terrain_h", gx, gz))
			var rec_g := _spawn_one(parent, "gossan-margin-grazer", gi, float(rng.call("range_f", 0.92, 1.12)))
			rec_g["home"] = Vector3(gx, ggy, gz)
			rec_g["orbit_r"] = float(rng.call("range_f", 4.0, 8.5))
			rec_g["speed"] = float(rng.call("range_f", 0.30, 0.48))
			animals.append(rec_g)
			by_species["gossan-margin-grazer"] = int(by_species.get("gossan-margin-grazer", 0)) + 1
			if not species_anchors.has("gossan-margin-grazer"):
				species_anchors["gossan-margin-grazer"] = Vector3(gx, ggy, gz)

	tick(0.0, sampler)
	stats = {
		"fauna_total": animals.size(),
		"fauna_species": by_species.size(),
		"by_species": by_species.duplicate(),
	}
	return stats


func tick(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	if sampler == null:
		return
	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec.get("node")
		if n == null or not is_instance_valid(n):
			continue
		var sp := str(rec["species"])
		var ph := float(rec["phase"]) + _clock * float(rec["speed"])
		var home: Vector3 = rec["home"]
		var rad := float(rec["orbit_r"])
		var nx := home.x + cos(ph) * rad
		var nz := home.z + sin(ph * 0.85) * rad * 0.72
		var dx := -sin(ph) * rad
		var dz := cos(ph * 0.85) * 0.85 * rad * 0.72
		var gh := float(sampler.call("terrain_h", nx, nz))
		var wh := float(sampler.call("water_h", nx, nz))
		if bool(rec["in_water"]) and wh > gh + 0.55:
			gh = wh - 0.45
		n.position = Vector3(nx, gh, nz)
		if dx * dx + dz * dz > 1e-5:
			n.rotation.y = atan2(dx, dz)

		var legs: Array = rec["legs"]
		var stride_f := _clock * (3.2 if sp == "ochre-wader" else 5.8) + float(rec["phase"])
		for li in legs.size():
			var lp: Node3D = legs[li]
			var sgn := 1.0 if (li % 2 == 0) else -1.0
			var pair_ph := float(int(li / 2)) * 1.05
			lp.rotation.x = sin(stride_f + pair_ph) * 0.32 * sgn

		var hd: Node3D = rec.get("head")
		if hd != null:
			if sp == "ochre-wader":
				# Electroreceptive platypus-like lateral bill sweep + periodic mast-frill dip!
				hd.rotation.y = sin(_clock * 2.4 + float(rec["phase"])) * 0.28
				hd.rotation.x = 0.16 + maxf(0.0, sin(_clock * 1.15 + float(rec["phase"]))) * 0.32
			else:
				hd.rotation.y = sin(_clock * 1.8 + float(rec["phase"])) * 0.16
				hd.rotation.x = 0.08 + sin(_clock * 1.4 + float(rec["phase"])) * 0.12
