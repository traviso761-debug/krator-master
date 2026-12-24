extends RefCounted
## Springhollows (*Sikwingi-Khaloyi*) 25-Species x 5-Stage 1K-PBR Botanical Builder &
## Walk-In Karst Resurgence / Shut-In / Skylight Celestine Cathedral / Natural Bridge Landforms
## (`godot/springhollows/sp_flora_and_karst.gd`).
##
## Enforces every biological, edaphic, and optical contract from `biomes/springhollows/PLAN.md`:
##   1. 25 canonical species x 5 growth stages = 125 dual-surface 1K-PBR bark/tufa/chitin +
##      3D cupped alpha-scissored botanical leaf-card prototypes (`0` solid polygon-ball crowns!).
##   2. Strict edaphic separation:
##      - `porphyrypine` spawns 100% on `in_dike == true` (`0` on dolomite).
##      - Calciphiles (`chinkapinoak`, `dolomitehornbeam`, `whorlolive`) spawn 100% on `in_dike == false`
##        and `in_bleach_belt == false`.
##      - Carnelian *Erythrophyll* clades (`carnelian_organpipe`, `erythra_veil`, `agate_window`,
##        `blood_strangler`) crown `porphyryrelict` (`py > 15.5 m`) and sunny porphyry knobs / Bleach-Scar seams.
##   3. Strict audience-gated `495 nm` cyan-jade bioluminescence:
##      - ONLY `tufabryum` (`0.04 <= sky_openness_01 <= 0.42` cave arches & skylight throats on
##        `spring`, `fenestre`, `glade`, strictly `0.0` in daylight -> active at dusk/night!) and
##        `fenestreglowmush` (`sky_openness_01 < 0.03` dark subterranean halls) emit light.
##      - `shutin` and `porphyryrelict` and all sunlit glades/knobs have STRICTLY `0` biological glow at all hours!

const KRand := preload("res://tests/rand/krand.gd")
const HollowPhys := preload("res://krator/biome/hollow_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGE_SCALES: Array[float] = [0.26, 0.48, 0.75, 1.04, 1.26]

const ALL_SPECIES: Array[String] = [
	"springcypress", "chinkapinoak", "porphyrypine", "redbudkarst",
	"tufabryum", "calaminefern", "springsponge", "stranglervine",
	"whorlolive", "karstsaffron", "fenestreglowmush", "karstalecap",
	"carnelian_organpipe", "erythra_veil", "agate_window", "blood_strangler",
	"weepingamberstorax", "dolomitehornbeam", "springtupelo", "fenestrespicebush",
	"artesianwatercress", "travertinemaidenhair", "zincviolet", "karstwildtea", "bleachfireweed",
]

const TREE_SPECIES: Array[String] = [
	"springcypress", "chinkapinoak", "porphyrypine", "redbudkarst",
	"whorlolive", "weepingamberstorax", "dolomitehornbeam", "springtupelo",
	"carnelian_organpipe", "erythra_veil",
]

const CAM_CLEAR: Dictionary = {
	"spring": [Vector2(28.0, -34.0), Vector2(54.0, -48.0), Vector2(-16.0, -36.0), Vector2(-68.0, 0.0)],
	"shutin": [Vector2(-52.0, -42.0), Vector2(-26.0, -68.0), Vector2(12.0, 2.0), Vector2(46.0, -38.0)],
	"fenestre": [Vector2(-26.0, -24.0), Vector2(-82.0, -64.0), Vector2(0.0, 0.0), Vector2(14.0, 12.0)],
	"glade": [Vector2(-16.0, -54.0), Vector2(-88.0, 62.0), Vector2(-38.0, -36.0), Vector2(36.0, -24.0)],
	"porphyryrelict": [Vector2(-48.0, -36.0), Vector2(-36.0, -8.0), Vector2(12.0, 8.0), Vector2(-72.0, -18.0)],
}


static func _mat(mats: Dictionary, key: String) -> Material:
	if mats.has(key) and mats[key] != null:
		return mats[key] as Material
	return mats.get("bark_oak", null) as Material


static func _commit_dual(st_b: SurfaceTool, mat_b: Material, has_b: bool, st_l: SurfaceTool, mat_l: Material, has_l: bool) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if has_b:
		st_b.index()
		st_b.commit(mesh)
		if mat_b != null and mesh.get_surface_count() > 0:
			mesh.surface_set_material(mesh.get_surface_count() - 1, mat_b)
	if has_l:
		st_l.index()
		st_l.commit(mesh)
		if mat_l != null and mesh.get_surface_count() > 0:
			mesh.surface_set_material(mesh.get_surface_count() - 1, mat_l)
	return mesh


static func _add_forked_broadleaf(
	st_b: SurfaceTool,
	st_l: SurfaceTool,
	h_tot: float,
	r_base: float,
	sc: float,
	stage_idx: int,
	bark_c0: Color,
	bark_c1: Color,
	leaf_c0: Color,
	leaf_c1: Color,
	cols_n: int,
	rows_n: int,
	card_w: float,
	card_h: float,
	n_boughs: int,
	spread_k: float,
	buttress_n: int,
	seed_salt: int
) -> void:
	# Grounded trunk (`y = -0.32` root embed so steep slopes never show gaps!)
	var p_top := Vector3(0.06 * sc, h_tot * 0.56, -0.04 * sc)
	NaSharedFlora.add_tube(
		st_b,
		[Vector3(0.0, -0.32, 0.0), Vector3(0.03 * sc, h_tot * 0.26, 0.0), p_top],
		[r_base * 1.42, r_base * 0.96, r_base * 0.64],
		[bark_c0.darkened(0.14), bark_c0, bark_c1],
		8
	)
	for bi: int in range(buttress_n):
		var ba := float(bi) * TAU / float(maxi(1, buttress_n)) + 0.25
		var br := r_base * (2.35 if buttress_n >= 5 else 1.75)
		NaSharedFlora.add_tube(
			st_b,
			[Vector3(cos(ba) * br, -0.36, sin(ba) * br), Vector3(cos(ba) * r_base * 0.85, h_tot * 0.16, sin(ba) * r_base * 0.85), Vector3(0.0, h_tot * 0.30, 0.0)],
			[r_base * 0.42, r_base * 0.32, r_base * 0.14],
			[bark_c0.darkened(0.18), bark_c0, bark_c1],
			5
		)
	var b_cnt := maxi(3, n_boughs + mini(stage_idx, 3))
	for i: int in range(b_cnt):
		var a := float(i) * TAU / float(b_cnt) + float(i % 2) * 0.34
		var y0 := h_tot * lerpf(0.42, 0.66, float(i % 3) / 2.0)
		var len_b := h_tot * spread_k * (0.78 + 0.24 * float((i + seed_salt) % 3) * 0.5)
		var p0 := Vector3(0.0, y0, 0.0)
		var p_mid := p0 + Vector3(cos(a) * len_b * 0.55, len_b * 0.34, sin(a) * len_b * 0.55)
		var p_end := p0 + Vector3(cos(a) * len_b, len_b * 0.52, sin(a) * len_b)
		NaSharedFlora.add_tube(
			st_b,
			[p0, p_mid, p_end],
			[r_base * 0.44, r_base * 0.24, r_base * 0.08],
			[bark_c0, bark_c1, bark_c1.lightened(0.06)],
			6
		)
		# Sub-twig fork + 3D cupped leaf-card sprays anchored directly at branch nodes!
		for sub: int in [-1, 1]:
			var sa := a + float(sub) * 0.52
			var st_end := p_mid + Vector3(cos(sa) * len_b * 0.42, len_b * 0.26, sin(sa) * len_b * 0.42)
			NaSharedFlora.add_tube(st_b, [p_mid, st_end], [r_base * 0.18, r_base * 0.05], [bark_c1, bark_c1], 4)
			NaSharedFlora._add_atlas_spray(
				st_l, p_mid.lerp(st_end, 0.45), (st_end - p_mid).normalized() + Vector3(0.0, 0.22, 0.0),
				card_w * sc, card_h * sc, 3, 0.56, 0.14,
				leaf_c0, leaf_c1, cols_n, rows_n, i * 2 + (0 if sub < 0 else 1), false, seed_salt + i * 17 + sub, 0.20
			)
		NaSharedFlora._add_atlas_spray(
			st_l, p_mid.lerp(p_end, 0.52), (p_end - p_mid).normalized() + Vector3(0.0, 0.26, 0.0),
			card_w * 1.08 * sc, card_h * 1.08 * sc, 3, 0.62, 0.12,
			leaf_c0, leaf_c1, cols_n, rows_n, i, false, seed_salt + i * 29, 0.18
		)
	# Apical crown sprays closing the top silhouette organically
	NaSharedFlora._add_atlas_spray(
		st_l, Vector3(0.0, h_tot * 0.72, 0.0), Vector3(0.12, 0.96, 0.08),
		card_w * 1.15 * sc, card_h * 1.10 * sc, 4, 0.72, 0.10,
		leaf_c0, leaf_c1.lightened(0.06), cols_n, rows_n, stage_idx, false, seed_salt + 91, 0.18
	)


static func build_species_stage_mesh(species: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat_b: Material = _mat(mats, "bark_oak")
	var mat_l: Material = _mat(mats, "leaf_oak")
	var has_b := false
	var has_l := false

	match species:
		"springcypress":
			# Towering fluted bald-cypress (`22..34 m` at veteran) with 6 flared buttresses, 5 pneumatophore knees & feathery tiers!
			mat_b = _mat(mats, "bark_cypress")
			mat_l = _mat(mats, "leaf_cypress")
			has_b = true
			has_l = true
			var hc := 23.5 * sc
			var rc := 0.56 * sc
			NaSharedFlora.add_tube(
				st_b,
				[Vector3(0.0, -0.42, 0.0), Vector3(0.0, hc * 0.18, 0.0), Vector3(0.04 * sc, hc * 0.58, 0.0), Vector3(0.0, hc * 0.94, 0.0)],
				[rc * 2.15, rc * 1.05, rc * 0.56, rc * 0.12],
				[Color(0.42, 0.34, 0.28), Color(0.54, 0.45, 0.38), Color(0.60, 0.50, 0.42), Color(0.64, 0.54, 0.46)],
				10
			)
			for bi: int in range(6):
				var ba := float(bi) * TAU / 6.0 + 0.18
				var br := rc * 2.55
				NaSharedFlora.add_tube(
					st_b,
					[Vector3(cos(ba) * br, -0.45, sin(ba) * br), Vector3(cos(ba) * rc * 1.08, hc * 0.14, sin(ba) * rc * 1.08), Vector3(0.0, hc * 0.26, 0.0)],
					[rc * 0.48, rc * 0.34, rc * 0.12],
					[Color(0.38, 0.30, 0.24), Color(0.50, 0.42, 0.35), Color(0.56, 0.46, 0.39)],
					5
				)
			# Conical pneumatophore cypress knees (`stage >= 1`)
			if stage_idx >= 1:
				var n_kn := 3 + stage_idx
				for ki: int in range(n_kn):
					var ka := float(ki) * TAU / float(n_kn) + 0.52
					var kd := rc * (2.8 + 0.75 * float(ki % 3))
					var kh := (0.65 + 0.32 * float(ki % 2)) * sc
					var kx := cos(ka) * kd
					var kz := sin(ka) * kd
					NaSharedFlora.add_tube(
						st_b,
						[Vector3(kx, -0.35, kz), Vector3(kx, kh * 0.62, kz), Vector3(kx, kh, kz)],
						[0.20 * sc, 0.12 * sc, 0.04 * sc],
						[Color(0.40, 0.32, 0.26), Color(0.54, 0.44, 0.36), Color(0.62, 0.52, 0.42)],
						6
					)
			var c_root := Color(0.20, 0.40, 0.26) if stage_idx < 4 else Color(0.44, 0.38, 0.20)
			var c_tip := Color(0.34, 0.54, 0.34) if stage_idx < 4 else Color(0.68, 0.48, 0.24)
			var n_tiers := 6 + stage_idx * 2
			for ti: int in range(n_tiers):
				var uf := float(ti) / float(maxi(1, n_tiers - 1))
				var ty := hc * lerpf(0.36, 0.93, uf)
				var ta := float(ti) * 2.39996 + float(stage_idx) * 0.4
				var tl := hc * lerpf(0.24, 0.08, uf)
				var p0 := Vector3(0.0, ty, 0.0)
				var p1 := p0 + Vector3(cos(ta) * tl, tl * 0.12, sin(ta) * tl)
				NaSharedFlora.add_tube(st_b, [p0, p1], [rc * 0.22 * (1.0 - 0.5 * uf), rc * 0.05], [Color(0.52, 0.43, 0.36), Color(0.58, 0.48, 0.40)], 5)
				NaSharedFlora._add_atlas_spray(
					st_l, p0.lerp(p1, 0.38), Vector3(cos(ta), 0.14, sin(ta)),
					2.85 * sc * (1.05 - 0.45 * uf), 2.55 * sc * (1.05 - 0.42 * uf),
					3, 0.58, 0.08, c_root, c_tip, 3, 3, ti, false, ti * 19 + stage_idx, 0.14
				)
			NaSharedFlora._add_atlas_spray(
				st_l, Vector3(0.0, hc * 0.90, 0.0), Vector3(0.08, 0.95, 0.05),
				2.4 * sc, 2.1 * sc, 4, 0.72, 0.08, c_root, c_tip, 3, 3, 1, false, 701 + stage_idx, 0.14
			)

		"springtupelo":
			mat_b = _mat(mats, "bark_plane")
			mat_l = _mat(mats, "leaf_broad")
			has_b = true
			has_l = true
			_add_forked_broadleaf(
				st_b, st_l, 17.5 * sc, 0.48 * sc, sc, stage_idx,
				Color(0.46, 0.43, 0.39), Color(0.60, 0.57, 0.52),
				Color(0.18, 0.40, 0.25), Color(0.32, 0.54, 0.35),
				1, 1, 2.8, 3.0, 5, 0.30, 5, 110 + stage_idx
			)

		"chinkapinoak":
			mat_b = _mat(mats, "bark_oak")
			mat_l = _mat(mats, "leaf_oak")
			has_b = true
			has_l = true
			_add_forked_broadleaf(
				st_b, st_l, 16.8 * sc, 0.46 * sc, sc, stage_idx,
				Color(0.56, 0.54, 0.50), Color(0.68, 0.66, 0.61),
				Color(0.22, 0.42, 0.19), Color(0.36, 0.56, 0.28),
				3, 3, 3.1, 3.2, 6, 0.36, 3, 210 + stage_idx
			)

		"dolomitehornbeam":
			mat_b = _mat(mats, "bark_mossy")
			mat_l = _mat(mats, "leaf_broad")
			has_b = true
			has_l = true
			_add_forked_broadleaf(
				st_b, st_l, 12.6 * sc, 0.34 * sc, sc, stage_idx,
				Color(0.42, 0.46, 0.38), Color(0.54, 0.57, 0.48),
				Color(0.21, 0.41, 0.20), Color(0.33, 0.52, 0.28),
				1, 1, 2.5, 2.7, 5, 0.33, 4, 310 + stage_idx
			)

		"weepingamberstorax":
			# Amber-barked broadleaf with non-emissive golden `ria-amber` resin tears welded along lower trunk + palmate leaves!
			mat_b = _mat(mats, "bark_amber")
			mat_l = _mat(mats, "leaf_maple")
			has_b = true
			has_l = true
			var hs := 16.2 * sc
			var rs := 0.42 * sc
			_add_forked_broadleaf(
				st_b, st_l, hs, rs, sc, stage_idx,
				Color(0.52, 0.38, 0.26), Color(0.66, 0.50, 0.34),
				Color(0.38, 0.48, 0.19), Color(0.72, 0.50, 0.18),
				1, 1, 2.9, 3.0, 5, 0.34, 3, 410 + stage_idx
			)
			for ai: int in range(4 + stage_idx):
				var aa := float(ai) * TAU / float(4 + stage_idx) + 0.4
				var ay := hs * (0.12 + 0.08 * float(ai % 4))
				NaSharedFlora._add_mound_dome(
					st_b, Vector3(cos(aa) * rs * 0.92, ay, sin(aa) * rs * 0.92),
					0.11 * sc, 0.18 * sc, 0.11 * sc, Color(0.84, 0.48, 0.08), Color(0.98, 0.72, 0.18), 6, 3
				)

		"porphyrypine":
			# Wind-twisted St. Francois red-porphyry pitch pine (`card.pine.b` 3x3 sprays, dark plated bark)!
			mat_b = _mat(mats, "bark_pine")
			mat_l = _mat(mats, "leaf_pine")
			has_b = true
			has_l = true
			var hp := 13.8 * sc
			var rp := 0.38 * sc
			NaSharedFlora.add_tube(
				st_b,
				[
					Vector3(0.0, -0.34, 0.0),
					Vector3(0.28 * sc, hp * 0.30, -0.14 * sc),
					Vector3(-0.18 * sc, hp * 0.64, 0.22 * sc),
					Vector3(0.24 * sc, hp * 0.92, 0.08 * sc),
				],
				[rp * 1.45, rp * 0.92, rp * 0.56, rp * 0.16],
				[Color(0.34, 0.22, 0.20), Color(0.46, 0.30, 0.26), Color(0.56, 0.36, 0.30), Color(0.62, 0.42, 0.34)],
				8
			)
			var n_pads := 5 + stage_idx * 2
			for pi: int in range(n_pads):
				var uf2 := float(pi) / float(maxi(1, n_pads - 1))
				var py2 := hp * lerpf(0.38, 0.94, uf2)
				var pa := float(pi) * 2.25 + 0.3
				var pl := hp * lerpf(0.28, 0.12, uf2)
				var p0 := Vector3(lerpf(0.18, -0.10, uf2) * sc, py2, 0.08 * sc)
				var p1 := p0 + Vector3(cos(pa) * pl, pl * 0.10, sin(pa) * pl)
				NaSharedFlora.add_tube(st_b, [p0, p1], [rp * 0.28, rp * 0.07], [Color(0.46, 0.30, 0.26), Color(0.56, 0.38, 0.32)], 5)
				NaSharedFlora._add_atlas_spray(
					st_l, p0.lerp(p1, 0.48), Vector3(cos(pa), 0.18, sin(pa)),
					2.65 * sc, 2.45 * sc, 3, 0.58, 0.06,
					Color(0.15, 0.32, 0.21), Color(0.25, 0.44, 0.29),
					3, 3, pi, false, 510 + pi * 13 + stage_idx, 0.12
				)
			NaSharedFlora._add_atlas_spray(
				st_l, Vector3(0.20 * sc, hp * 0.90, 0.08 * sc), Vector3(0.10, 0.95, 0.04),
				2.5 * sc, 2.2 * sc, 4, 0.70, 0.06,
				Color(0.16, 0.34, 0.22), Color(0.27, 0.46, 0.30), 3, 3, 2, false, 590 + stage_idx, 0.12
			)

		"redbudkarst":
			# Spreading multi-stemmed rose-lilac cauliflorous understory cercis!
			mat_b = _mat(mats, "bark_redbud")
			mat_l = _mat(mats, "leaf_orchard")
			has_b = true
			has_l = true
			_add_forked_broadleaf(
				st_b, st_l, 6.8 * sc, 0.22 * sc, sc, stage_idx,
				Color(0.44, 0.34, 0.36), Color(0.56, 0.44, 0.46),
				Color(0.68, 0.34, 0.52), Color(0.84, 0.48, 0.66),
				3, 3, 2.05, 2.15, 5, 0.44, 2, 610 + stage_idx
			)

		"whorlolive":
			mat_b = _mat(mats, "bark_oak")
			mat_l = _mat(mats, "leaf_orchard")
			has_b = true
			has_l = true
			_add_forked_broadleaf(
				st_b, st_l, 5.8 * sc, 0.26 * sc, sc, stage_idx,
				Color(0.48, 0.45, 0.40), Color(0.60, 0.57, 0.50),
				Color(0.32, 0.45, 0.30), Color(0.48, 0.60, 0.44),
				3, 3, 1.95, 2.05, 5, 0.42, 3, 660 + stage_idx
			)

		"fenestrespicebush", "karstwildtea":
			var is_tea := (species == "karstwildtea")
			mat_b = _mat(mats, "bark_mossy")
			mat_l = _mat(mats, "leaf_tea" if is_tea else "leaf_orchard")
			has_b = true
			has_l = true
			var h_sh := (2.1 if is_tea else 3.6) * sc
			var n_st := 4 + mini(stage_idx, 3)
			for si: int in range(n_st):
				var sa2 := float(si) * TAU / float(n_st) + 0.35
				var p_end2 := Vector3(cos(sa2) * h_sh * 0.46, h_sh * (0.78 + 0.14 * float(si % 2)), sin(sa2) * h_sh * 0.46)
				NaSharedFlora.add_tube(
					st_b,
					[Vector3(0.0, -0.18, 0.0), p_end2 * 0.52 + Vector3(0.0, h_sh * 0.15, 0.0), p_end2],
					[0.08 * sc, 0.05 * sc, 0.02 * sc],
					[Color(0.38, 0.36, 0.30), Color(0.48, 0.46, 0.38), Color(0.54, 0.50, 0.42)],
					5
				)
				NaSharedFlora._add_atlas_spray(
					st_l, p_end2 * 0.58, p_end2.normalized() + Vector3(0.0, 0.35, 0.0),
					(1.15 if is_tea else 1.55) * sc, (1.20 if is_tea else 1.65) * sc,
					3, 0.55, 0.12,
					Color(0.19, 0.40, 0.21) if is_tea else Color(0.26, 0.46, 0.22),
					Color(0.30, 0.54, 0.28) if is_tea else Color(0.40, 0.60, 0.30),
					3, 3, si, false, 710 + si * 17 + stage_idx, 0.18
				)

		"karstsaffron":
			mat_l = _mat(mats, "leaf_saffron")
			has_l = true
			for ci: int in range(4 + mini(stage_idx, 3)):
				var ca2 := float(ci) * TAU / float(4 + mini(stage_idx, 3)) + 0.22
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(cos(ca2) * 0.08 * sc, -0.04, sin(ca2) * 0.08 * sc),
					Vector3(cos(ca2) * 0.38, 0.92, sin(ca2) * 0.38),
					0.46 * sc, 0.54 * sc, 2, 0.42, 0.06,
					Color(0.76, 0.68, 0.88), Color(0.96, 0.82, 0.98),
					3, 3, ci, false, 760 + ci * 11, 0.12
				)

		"artesianwatercress":
			mat_l = _mat(mats, "leaf_watercress")
			has_l = true
			for wi: int in range(5):
				var wa := float(wi) * TAU / 5.0 + 0.15
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(cos(wa) * 0.10 * sc, -0.05, sin(wa) * 0.10 * sc),
					Vector3(cos(wa) * 0.55, 0.84, sin(wa) * 0.55),
					0.58 * sc, 0.62 * sc, 2, 0.48, 0.08,
					Color(0.16, 0.50, 0.30), Color(0.26, 0.66, 0.40),
					3, 3, wi, false, 810 + wi * 13, 0.16
				)

		"travertinemaidenhair":
			mat_l = _mat(mats, "leaf_maidenhair")
			has_l = true
			for mi: int in range(5 + mini(stage_idx, 2)):
				var ma := float(mi) * TAU / float(5 + mini(stage_idx, 2)) + 0.3
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(0.0, -0.04, 0.0),
					Vector3(cos(ma) * 0.72, 0.68, sin(ma) * 0.72),
					0.64 * sc, 0.72 * sc, 2, 0.46, 0.16,
					Color(0.20, 0.46, 0.27), Color(0.32, 0.60, 0.38),
					3, 3, mi, false, 840 + mi * 17, 0.24
				)

		"calaminefern":
			# Leathery metallophyte fern rosette (`1x1` `card.fern`) + sky-blue Sr/Zn sori bead clusters (non-emissive)!
			mat_b = _mat(mats, "stone_onyx")
			mat_l = _mat(mats, "leaf_calaminefern")
			has_b = true
			has_l = true
			var n_fr := 5 + mini(stage_idx, 3)
			for fi: int in range(n_fr):
				var fa := float(fi) * TAU / float(n_fr) + 0.24
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(0.0, -0.04, 0.0),
					Vector3(cos(fa) * 0.74, 0.66, sin(fa) * 0.74),
					0.56 * sc, 0.88 * sc, 1, 0.22, 0.14,
					Color(0.15, 0.40, 0.27), Color(0.24, 0.54, 0.36),
					1, 1, 0, false, 870 + fi * 19, 0.26
				)
				NaSharedFlora._add_mound_dome(
					st_b, Vector3(cos(fa) * 0.38 * sc, 0.22 * sc, sin(fa) * 0.38 * sc),
					0.06 * sc, 0.05 * sc, 0.06 * sc, Color(0.42, 0.78, 0.96), Color(0.62, 0.88, 1.0), 6, 3
				)

		"zincviolet":
			mat_b = _mat(mats, "organic_sponge")
			mat_l = _mat(mats, "leaf_zincviolet")
			has_b = true
			has_l = true
			NaSharedFlora._add_mound_dome(
				st_b, Vector3(0.0, -0.06, 0.0), 0.34 * sc, 0.18 * sc, 0.32 * sc,
				Color(0.22, 0.36, 0.24), Color(0.32, 0.48, 0.30), 10, 4
			)
			for vi: int in range(4):
				var va := float(vi) * TAU / 4.0 + 0.4
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(cos(va) * 0.12 * sc, 0.06 * sc, sin(va) * 0.12 * sc),
					Vector3(cos(va) * 0.42, 0.88, sin(va) * 0.42),
					0.38 * sc, 0.42 * sc, 2, 0.44, 0.06,
					Color(0.54, 0.42, 0.86), Color(0.88, 0.76, 0.34),
					3, 3, vi, false, 900 + vi * 11, 0.12
				)

		"bleachfireweed":
			mat_l = _mat(mats, "leaf_fireweed")
			has_l = true
			var n_fw := 3 + mini(stage_idx, 3)
			for fwi: int in range(n_fw):
				var fwa := float(fwi) * TAU / float(n_fw) + 0.31
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(cos(fwa) * 0.12 * sc, -0.05, sin(fwa) * 0.12 * sc),
					Vector3(cos(fwa) * 0.22, 0.96, sin(fwa) * 0.22),
					0.56 * sc, 1.32 * sc, 2, 0.34, 0.04,
					Color(0.34, 0.44, 0.24), Color(0.92, 0.36, 0.64),
					3, 3, fwi, false, 930 + fwi * 17, 0.10
				)

		"springsponge":
			# Lobate emerald-turquoise freshwater sponge colonies (non-emissive!)
			mat_b = _mat(mats, "organic_sponge")
			has_b = true
			var n_sp := 4 + mini(stage_idx, 3)
			for spi: int in range(n_sp):
				var spa := float(spi) * TAU / float(n_sp) + 0.2
				var spr := (0.16 + 0.08 * float(spi % 2)) * sc
				var sp_pos := Vector3(cos(spa) * 0.22 * sc, -0.05, sin(spa) * 0.22 * sc)
				NaSharedFlora._add_mound_dome(
					st_b, sp_pos, spr * 1.25, spr * 0.85, spr * 1.15,
					Color(0.11, 0.48, 0.42), Color(0.20, 0.72, 0.62), 10, 5
				)
				NaSharedFlora.add_tube(
					st_b,
					[sp_pos + Vector3(0.0, spr * 0.5, 0.0), sp_pos + Vector3(0.0, spr * 1.18, 0.0)],
					[spr * 0.42, spr * 0.28],
					[Color(0.14, 0.58, 0.50), Color(0.08, 0.34, 0.30)],
					7
				)

		"stranglervine":
			# Tangled plum-violet pioneer liana arches, retinol-plum pods & dark ivy sprays invading Bleach-Scar margins!
			mat_b = _mat(mats, "organic_strangler")
			mat_l = _mat(mats, "leaf_broad")
			has_b = true
			has_l = true
			var n_ar := 3 + mini(stage_idx, 3)
			for ari: int in range(n_ar):
				var ara := float(ari) * TAU / float(n_ar) + 0.28
				var span := (1.4 + 0.45 * float(ari % 2)) * sc
				var h_ar := (1.5 + 0.55 * float(ari % 3)) * sc
				var p_a := Vector3(cos(ara) * 0.22 * sc, -0.22, sin(ara) * 0.22 * sc)
				var p_m := Vector3(cos(ara) * span * 0.55, h_ar, sin(ara) * span * 0.55)
				var p_b := Vector3(cos(ara + 0.65) * span, -0.22, sin(ara + 0.65) * span)
				NaSharedFlora.add_tube(
					st_b, [p_a, p_m, p_b], [0.13 * sc, 0.09 * sc, 0.11 * sc],
					[Color(0.36, 0.14, 0.28), Color(0.54, 0.20, 0.40), Color(0.38, 0.15, 0.30)], 6
				)
				NaSharedFlora._add_mound_dome(
					st_b, p_m + Vector3(0.0, -0.12 * sc, 0.0), 0.16 * sc, 0.22 * sc, 0.16 * sc,
					Color(0.44, 0.12, 0.32), Color(0.72, 0.22, 0.52), 7, 4
				)
				NaSharedFlora._add_atlas_spray(
					st_l, p_m, Vector3(cos(ara), 0.42, sin(ara)),
					1.35 * sc, 1.45 * sc, 2, 0.48, 0.18,
					Color(0.20, 0.32, 0.20), Color(0.42, 0.24, 0.36),
					1, 1, 0, false, 960 + ari * 19, 0.22
				)

		"tufabryum":
			# Inverted fluted cream-travertine tufa stalactite cones (`y = 0` ceiling anchor -> `y = -2.4 m` tip)
			# wrapped in pendulous 495 nm dusk-bioluminescent cyan-jade moss curtains (`mat_tufabryum`)!
			mat_b = _mat(mats, "stone_onyx")
			mat_l = _mat(mats, "tufabryum_glow")
			has_b = true
			has_l = true
			var len_t := 2.35 * sc
			NaSharedFlora.add_tube(
				st_b,
				[Vector3(0.0, 0.24, 0.0), Vector3(0.0, -len_t * 0.42, 0.0), Vector3(0.0, -len_t * 0.86, 0.0)],
				[0.44 * sc, 0.24 * sc, 0.05 * sc],
				[Color(0.84, 0.80, 0.72), Color(0.88, 0.84, 0.76), Color(0.78, 0.76, 0.68)],
				8
			)
			var n_curt := 4 + mini(stage_idx, 2)
			for ci2: int in range(n_curt):
				var ca3 := float(ci2) * TAU / float(n_curt) + 0.35
				var cr := 0.22 * sc
				NaSharedFlora.add_tube(
					st_l,
					[
						Vector3(cos(ca3) * cr, 0.10, sin(ca3) * cr),
						Vector3(cos(ca3) * cr * 1.15, -len_t * 0.52, sin(ca3) * cr * 1.15),
						Vector3(cos(ca3) * cr * 0.35, -len_t * 1.05, sin(ca3) * cr * 0.35),
					],
					[0.18 * sc, 0.13 * sc, 0.03 * sc],
					[Color(0.18, 0.52, 0.44), Color(0.14, 0.76, 0.66), Color(0.24, 0.94, 0.82)],
					6
				)

		"fenestreglowmush", "karstalecap":
			var is_glow := (species == "fenestreglowmush")
			mat_b = _mat(mats, "glowmush_cap" if is_glow else "bark_amber")
			has_b = true
			var n_m := 3 + mini(stage_idx, 3)
			for m_i: int in range(n_m):
				var ma2 := float(m_i) * TAU / float(n_m) + 0.4
				var md := (0.14 if m_i > 0 else 0.0) * sc * (1.0 + 0.35 * float(m_i % 2))
				var mh := (0.42 + 0.16 * float((m_i + 1) % 3)) * sc
				var mr := (0.18 if is_glow else 0.26) * sc * (0.8 + 0.2 * float(m_i % 2))
				var mp := Vector3(cos(ma2) * md, 0.0, sin(ma2) * md)
				NaSharedFlora.add_tube(
					st_b,
					[mp + Vector3(0.0, -0.10, 0.0), mp + Vector3(0.02 * sc, mh * 0.55, 0.0), mp + Vector3(0.0, mh, 0.0)],
					[mr * (0.34 if is_glow else 0.52), mr * (0.24 if is_glow else 0.44), mr * 0.28],
					[
						Color(0.24, 0.72, 0.64) if is_glow else Color(0.76, 0.68, 0.54),
						Color(0.32, 0.88, 0.78) if is_glow else Color(0.82, 0.74, 0.60),
						Color(0.42, 0.96, 0.86) if is_glow else Color(0.86, 0.78, 0.64),
					],
					7
				)
				NaSharedFlora._add_mound_dome(
					st_b, mp + Vector3(0.0, mh - 0.03 * sc, 0.0),
					mr * 1.25, mr * (0.68 if is_glow else 0.82), mr * 1.25,
					Color(0.22, 0.82, 0.72) if is_glow else Color(0.62, 0.44, 0.26),
					Color(0.44, 0.98, 0.88) if is_glow else Color(0.82, 0.62, 0.38),
					10, 5
				)

		"carnelian_organpipe":
			# Fluted crimson-and-ivory silica-chitin chimneys (`0.0` emission!)
			mat_b = _mat(mats, "bark_carnelian_chitin")
			mat_l = _mat(mats, "leaf_carnelian_fan")
			has_b = true
			has_l = true
			var n_pipes := 3 + mini(stage_idx, 3)
			for p_i: int in range(n_pipes):
				var pa2 := float(p_i) * TAU / float(n_pipes) + 0.32
				var pd := (0.0 if p_i == 0 else (0.38 + 0.18 * float(p_i % 2))) * sc
				var ph := (6.4 if p_i == 0 else (4.2 + 1.2 * float(p_i % 2))) * sc
				var pr := (0.28 if p_i == 0 else 0.21) * sc
				var px2 := cos(pa2) * pd
				var pz2 := sin(pa2) * pd
				NaSharedFlora.add_tube(
					st_b,
					[Vector3(px2, -0.30, pz2), Vector3(px2 * 1.08, ph * 0.48, pz2 * 1.08), Vector3(px2 * 1.14, ph, pz2 * 1.14)],
					[pr * 1.28, pr * 0.94, pr * 1.08],
					[Color(0.46, 0.14, 0.19), Color(0.76, 0.18, 0.25), Color(0.92, 0.68, 0.66)],
					9
				)
				for fv: int in range(2):
					var fva := pa2 + float(fv) * PI
					NaSharedFlora._add_atlas_spray(
						st_l, Vector3(px2 * 1.12, ph * 0.82, pz2 * 1.12),
						Vector3(cos(fva), 0.38, sin(fva)),
						1.25 * sc, 1.35 * sc, 2, 0.42, 0.10,
						Color(0.72, 0.14, 0.22), Color(0.96, 0.28, 0.34),
						3, 3, p_i + fv, false, p_i * 19 + fv, 0.14
					)

		"erythra_veil", "agate_window", "blood_strangler":
			return NaSharedFlora.build_species_stage_mesh(species, stage_idx, mats)

	return _commit_dual(st_b, mat_b, has_b, st_l, mat_l, has_l)


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(build_species_stage_mesh(sp, st_i, mats))
		out[sp] = stages
	if allow_lplant:
		var want := KLPlantSwap.wanted("sp")
		if not want.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(out, want, "sp", 7)
	return out


static func _near_cam(station_id: String, x: float, z: float, rad: float) -> bool:
	var pts: Array = CAM_CLEAR.get(station_id, [])
	var p := Vector2(x, z)
	for c_v: Variant in pts:
		if p.distance_to(c_v as Vector2) < rad:
			return true
	return false


static func _in_reserve(site: Dictionary, x: float, z: float, scale_r: float = 0.84) -> bool:
	var p := Vector2(x, z)
	for rv_v: Variant in site.get("reserves", []):
		var rv: Dictionary = rv_v
		if p.distance_to(Vector2(float(rv["x"]), float(rv["z"]))) < float(rv["r"]) * scale_r:
			return true
	return false


static func _in_cavern_footprint(station_id: String, x: float, z: float) -> bool:
	match station_id:
		"spring":
			return x < -84.0 and absf(z) < 30.0
		"fenestre":
			return Vector2((x - 18.0) / 56.0, (z - 16.0) / 44.0).length() < 1.06 or Vector2(x, z).length() < 14.0
		"glade":
			return Vector2((x + 38.0) / 36.0, (z + 12.0) / 32.0).length() < 1.06 or Vector2(x + 38.0, z + 36.0).length() < 15.0
	return false


static func _eval_fenestre_roof_y(x: float, z: float, site: Dictionary) -> float:
	var dk := HollowPhys.porphyry_dike_at(x, z, site)
	var dike_rib := HollowPhys.sm01(20.0, -14.0, float(dk["signed_dist_m"]))
	var n_med := KRand.fbm(x * 0.0085, 0.5, z * 0.0085, 2, 7419) - 0.5
	var d_rad := Vector2(x, z).length()
	var h := 6.2 + 9.5 * HollowPhys.sm01(45.0, 260.0, d_rad) + 11.0 * dike_rib + 3.6 * n_med
	if d_rad < 46.0:
		var sk := HollowPhys.sm01(46.0, 16.0, d_rad)
		h = lerpf(h, 2.6, sk)
	return h


static func _eval_glade_roof_y(x: float, z: float, site: Dictionary) -> float:
	var dk := HollowPhys.porphyry_dike_at(x, z, site)
	var dike_dome := HollowPhys.sm01(28.0, -24.0, float(dk["signed_dist_m"])) * HollowPhys.sm01(260.0, 60.0, Vector2(x - 68.0, z + 42.0).length())
	var n_med := KRand.fbm(x * 0.0085, 0.5, z * 0.0085, 2, 7419) - 0.5
	var h := 7.0 + 18.5 * dike_dome + 14.0 * HollowPhys.sm01(90.0, 340.0, Vector2(x, z).length()) + 3.4 * n_med
	var r_kip := Vector2(x + 38.0, z + 36.0).length()
	if r_kip < 38.0:
		h = lerpf(h, 3.4, HollowPhys.sm01(38.0, 15.0, r_kip))
	return h


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	placed_out: Array[Dictionary]
) -> Dictionary:
	var sid := HollowPhys.resolve_station_id(station_id)
	var site := HollowPhys.site_for(sid)
	var flora_root := Node3D.new()
	flora_root.name = "Springhollows5StageFlora"
	parent.add_child(flora_root)

	var buckets: Dictionary = {} # "species|stage" -> Array[Transform3D]
	var sp_counts: Dictionary = {}
	var stage_counts: Array[int] = [0, 0, 0, 0, 0]
	var counts_acc := {"trees": 0, "understory": 0}

	var add_inst := func(sp: String, st_i: int, xf: Transform3D, zone: String, meta: Dictionary) -> void:
		var st_c := clampi(st_i, 0, 4)
		var bkey := sp + "|" + str(st_c)
		if not buckets.has(bkey):
			buckets[bkey] = []
		(buckets[bkey] as Array).append(xf)
		sp_counts[sp] = int(sp_counts.get(sp, 0)) + 1
		stage_counts[st_c] += 1
		if TREE_SPECIES.has(sp):
			counts_acc["trees"] = int(counts_acc["trees"]) + 1
		else:
			counts_acc["understory"] = int(counts_acc["understory"]) + 1
		var rec := {
			"species": sp,
			"stage": st_c,
			"pos": xf.origin,
			"zone": zone,
		}
		for mk: Variant in meta.keys():
			rec[mk] = meta[mk]
		placed_out.append(rec)

	var seed_base := KRand.cell(7417, sid.hash(), 19)

	# 1. TWILIGHT CAVE-MOUTH `tufabryum`, `travertinemaidenhair` & DARK-ZONE `fenestreglowmush` / `karstalecap`
	#    STRICTLY confined to stations with caverns (`spring`, `fenestre`, `glade`); ZERO on `shutin` & `porphyryrelict`!
	var cv: Dictionary = site.get("cavern", {})
	if not cv.is_empty():
		var portal: Vector2 = cv["portal"]
		var cv_kind := str(cv["kind"])
		var n_curt := 46 if cv_kind == "resurgence" else 40
		var ring_r := 12.2 if cv_kind == "resurgence" else (float(cv.get("skylight_diam_m", 18.0)) * 0.52)
		for i: int in range(n_curt):
			var h0 := KRand.cell(seed_base + 110, i, 1)
			var u0 := KRand.unit(h0)
			var u1 := KRand.unit(KRand.cell(h0, i, 2))
			var u2 := KRand.unit(KRand.cell(h0, i, 3))
			var ang := lerpf(-1.26, 1.26, float(i) / float(maxi(1, n_curt - 1))) if cv_kind == "resurgence" else (float(i) / float(n_curt)) * TAU
			ang += (u0 - 0.5) * 0.14
			var rad := ring_r * lerpf(0.86, 1.12, u1)
			var tx := (portal.x + cos(ang) * rad * 0.48) if cv_kind == "resurgence" else (portal.x + cos(ang) * rad)
			var tz := portal.y + sin(ang) * rad
			var sky_open := lerpf(0.08, 0.36, u2)
			var glow_chk := HollowPhys.cave_mouth_glow_at(sky_open, 0.88, true)
			if float(glow_chk["bryo_cover_01"]) <= 0.0:
				continue
			var arch_y: float
			if cv_kind == "resurgence":
				arch_y = 10.8 + 5.6 * cos(ang * 0.92) + (u1 - 0.5) * 1.4
			elif sid == "fenestre":
				arch_y = _eval_fenestre_roof_y(tx, tz, site) - lerpf(1.4, 3.8, u1)
			else:
				arch_y = _eval_glade_roof_y(tx, tz, site) - lerpf(1.2, 3.2, u1)
			var st_t := clampi(int(u0 * 5.0), 1, 4)
			var xf_t := Transform3D(Basis(Vector3.UP, u2 * TAU), Vector3(tx, arch_y, tz))
			add_inst.call("tufabryum", st_t, xf_t, "fenestrecavern", {"sky_openness_01": sky_open, "biolum_01": float(glow_chk["biolum_radiance_01"])})

		# Damp skylight/arch rim `travertinemaidenhair`
		for i2: int in range(24):
			var hm := KRand.cell(seed_base + 125, i2, 7)
			var ang2 := (float(i2) / 24.0) * TAU + (KRand.unit(hm) - 0.5) * 0.18
			var rad2 := ring_r + lerpf(3.2, 8.8, KRand.unit(KRand.cell(hm, 2, 3)))
			var mx := portal.x + cos(ang2) * rad2
			var mz := portal.y + sin(ang2) * rad2
			if _near_cam(sid, mx, mz, 3.8):
				continue
			var my: float
			if sid == "fenestre" and _in_cavern_footprint(sid, mx, mz):
				my = _eval_fenestre_roof_y(mx, mz, site)
			elif sid == "glade" and _in_cavern_footprint(sid, mx, mz):
				my = _eval_glade_roof_y(mx, mz, site)
			else:
				my = float(sampler.call("terrain_h", mx, mz))
			var wy_m := float(sampler.call("water_h", mx, mz))
			if wy_m > -1e5 and my <= wy_m + 0.22:
				continue
			var xf_m := NaSharedFlora.grounded_xform(mx, my, mz, Vector3.UP, KRand.unit(hm) * TAU, lerpf(0.85, 1.18, KRand.unit(KRand.cell(hm, 5, 9))), 0.15)
			add_inst.call("travertinemaidenhair", i2 % 5, xf_m, "fenestrecavern", {"sky_openness_01": 0.48})

		# Dark cavern floor `fenestreglowmush` & `karstalecap` (`sky_openness_01 < 0.03`)
		var hall: Vector2 = cv["hall"]
		var hrx := float(cv["hall_rx"])
		var hrz := float(cv["hall_rz"])
		for i3: int in range(34):
			var hf := KRand.cell(seed_base + 140, i3, 11)
			var a3 := KRand.unit(hf) * TAU
			var r3 := lerpf(5.0, minf(hrx, hrz) * 0.72, KRand.unit(KRand.cell(hf, 3, 5)))
			var fx := hall.x + cos(a3) * r3
			var fz := hall.y + sin(a3) * r3
			var fy := float(sampler.call("terrain_h", fx, fz))
			var fwy := float(sampler.call("water_h", fx, fz))
			if fwy > -1e5 and fy < fwy + 0.24:
				continue
			if fy > 1.5 and cv_kind != "resurgence":
				continue
			var sp_f := "fenestreglowmush" if (i3 % 2 == 0) else "karstalecap"
			var xf_f := NaSharedFlora.grounded_xform(fx, fy, fz, Vector3.UP, KRand.unit(hf) * TAU, lerpf(0.85, 1.25, KRand.unit(KRand.cell(hf, 7, 13))), 0.12)
			add_inst.call(sp_f, i3 % 5, xf_f, "fenestrecavern", {"sky_openness_01": 0.01})

	# 2. HIGH-RIA DRY-STONE TERRACES (`whorlolive`, `karstwildtea`, `karstsaffron`)
	var terr_list: Array = site.get("terraces", [])
	if terr_list.is_empty():
		terr_list = [{"x": -136.0, "z": 94.0, "r": 36.0}]
	for t_i: int in range(terr_list.size()):
		var tr: Dictionary = terr_list[t_i]
		var tcx := float(tr["x"])
		var tcz := float(tr["z"])
		var trr := float(tr["r"])
		var step_t := 10.5
		var nr := int(ceil((trr * 1.5) / step_t))
		for j: int in range(-nr, nr + 1):
			for i: int in range(-nr, nr + 1):
				var px := tcx + float(i) * step_t + 0.8 * float(posmod(i, 2))
				var pz := tcz + float(j) * step_t
				if Vector2(px - tcx, pz - tcz).length() > trr * 0.90:
					continue
				if absf(px) > 346.0 or absf(pz) > 346.0:
					continue
				if _in_reserve(site, px, pz) or _in_cavern_footprint(sid, px, pz) or _near_cam(sid, px, pz, 6.0):
					continue
				var py := float(sampler.call("terrain_h", px, pz))
				var wy := float(sampler.call("water_h", px, pz))
				if wy > -1e5 and py <= wy + 0.48:
					continue
				var dk := HollowPhys.porphyry_dike_at(px, pz, site)
				var scar := HollowPhys.ecocide_scar_at(px, pz, site)
				if bool(dk["in_dike"]) or bool(scar["in_bleach_belt"]):
					continue
				var ht := KRand.cell(seed_base + 310 + t_i * 31, i + 64, j + 64)
				var nrm_t: Vector3 = sampler.call("terrain_normal", px, pz)
				var st_pick := posmod(int(ht), 5)
				if posmod(i + j, 2) == 0:
					add_inst.call("whorlolive", maxi(1, st_pick), NaSharedFlora.grounded_xform(px, py, pz, nrm_t, KRand.unit(ht) * TAU, lerpf(0.88, 1.14, KRand.unit(ht)), 0.14), "dolomitebench", {"in_dike": false, "in_bleach_belt": false})
				else:
					add_inst.call("karstwildtea", st_pick, NaSharedFlora.grounded_xform(px, py, pz, nrm_t, KRand.unit(ht) * TAU, lerpf(0.86, 1.16, KRand.unit(ht)), 0.16), "dolomitebench", {"in_dike": false, "in_bleach_belt": false})
				for s_k: int in range(2):
					var hs := KRand.cell(ht, s_k + 1, 91)
					var sx := px + (KRand.unit(hs) - 0.5) * 5.2
					var sz := pz + (KRand.unit(KRand.cell(hs, 3, 7)) - 0.5) * 5.2
					if bool(HollowPhys.porphyry_dike_at(sx, sz, site)["in_dike"]) or bool(HollowPhys.ecocide_scar_at(sx, sz, site)["in_bleach_belt"]):
						continue
					var sy := float(sampler.call("terrain_h", sx, sz))
					var swy := float(sampler.call("water_h", sx, sz))
					if swy > -1e5 and sy <= swy + 0.45:
						continue
					add_inst.call("karstsaffron", (s_k + st_pick) % 5, NaSharedFlora.grounded_xform(sx, sy, sz, Vector3.UP, KRand.unit(hs) * TAU, lerpf(0.85, 1.20, KRand.unit(hs)), 0.18), "dolomitebench", {"in_dike": false, "in_bleach_belt": false})

	# 3. SAPPHIRE SPRING-RUN BALD-CYPRESS, BUTTRESS-TUPELO, ARTESIAN WATERCRESS & SUBMERGED SPRING-SPONGES
	if sid in ["spring", "shutin", "porphyryrelict"]:
		var cell_r := 13.5
		var nr2 := int(ceil(680.0 / cell_r))
		for iz: int in range(nr2):
			for ix: int in range(nr2):
				var cx := -340.0 + (float(ix) + 0.5) * cell_r
				var cz := -340.0 + (float(iz) + 0.5) * cell_r
				var hc2 := KRand.cell(seed_base + 210, ix, iz)
				var px := cx + (KRand.unit(hc2) - 0.5) * cell_r * 0.80
				var pz := cz + (KRand.unit(KRand.cell(hc2, 2, 5)) - 0.5) * cell_r * 0.80
				if absf(px) > 346.0 or absf(pz) > 346.0:
					continue
				if _in_reserve(site, px, pz) or _in_cavern_footprint(sid, px, pz) or _near_cam(sid, px, pz, 7.5):
					continue
				var py := float(sampler.call("terrain_h", px, pz))
				var wy0 := float(sampler.call("water_h", px, pz))
				var wy := wy0
				if wy < -1e5:
					wy = maxf(
						maxf(float(sampler.call("water_h", px + 9.0, pz)), float(sampler.call("water_h", px - 9.0, pz))),
						maxf(float(sampler.call("water_h", px, pz + 9.0)), float(sampler.call("water_h", px, pz - 9.0)))
					)
				if wy < -1e5:
					continue
				var dk2 := HollowPhys.porphyry_dike_at(px, pz, site)
				if sid in ["shutin", "porphyryrelict"] and bool(dk2["in_dike"]):
					continue
				var rel_y := py - wy
				var in_chan := wy0 > -1e5
				var u_pick := KRand.unit(KRand.cell(hc2, 9, 13))
				var st_i2 := posmod(int(hc2), 5)
				var nrm2: Vector3 = sampler.call("terrain_normal", px, pz)
				if sid != "porphyryrelict" and (not in_chan or py > wy0 + 0.42) and rel_y >= 0.42 and rel_y <= 2.95 and nrm2.y > 0.76:
					var sp_rip := "springtupelo" if (rel_y > 0.85 and u_pick < 0.40) else "springcypress"
					add_inst.call(sp_rip, maxi(1, st_i2), NaSharedFlora.grounded_xform(px, py, pz, nrm2, u_pick * TAU, lerpf(0.86, 1.14, u_pick), 0.10), "springrun", {"in_dike": bool(dk2["in_dike"]), "in_bleach_belt": false})
				elif in_chan and rel_y >= -0.42 and rel_y <= 0.36:
					add_inst.call("artesianwatercress", st_i2, NaSharedFlora.grounded_xform(px, py, pz, Vector3.UP, u_pick * TAU, lerpf(0.85, 1.25, u_pick), 0.10), "springrun", {})
				elif in_chan and rel_y >= -1.45 and rel_y < -0.10 and u_pick < 0.68:
					add_inst.call("springsponge", st_i2, NaSharedFlora.grounded_xform(px, py + 0.03, pz, Vector3.UP, u_pick * TAU, lerpf(0.85, 1.30, u_pick), 0.15), "springrun", {"submerged": true})

	# Ensure `springsponge` & `artesianwatercress` also populate karst sump rims on `fenestre` & `glade`
	if int(sp_counts.get("springsponge", 0)) == 0 and not cv.is_empty():
		var sump_c := Vector2(30.0, 22.0) if sid == "fenestre" else Vector2(-38.0, -6.0)
		for si2: int in range(14):
			var hs2 := KRand.cell(seed_base + 245, si2, 3)
			var sa3 := (float(si2) / 14.0) * TAU
			var sr3 := lerpf(6.5, 14.0, KRand.unit(hs2))
			var sx2 := sump_c.x + cos(sa3) * sr3
			var sz2 := sump_c.y + sin(sa3) * sr3
			var sy2 := float(sampler.call("terrain_h", sx2, sz2))
			add_inst.call("springsponge", si2 % 5, NaSharedFlora.grounded_xform(sx2, sy2 + 0.03, sz2, Vector3.UP, sa3, 1.05, 0.12), "springrun", {"submerged": true})

	# 4. UPLAND CHERTY-DOLOMITE WOODLAND, PURPLE-RED PORPHYRY CRAZY-QUILT, MVT GOSSAN & BLEACH-SCAR PIONEERS
	var cell_u := 14.5
	var nu := int(ceil(690.0 / cell_u))
	for iz2: int in range(nu):
		for ix2: int in range(nu):
			var cx2 := -345.0 + (float(ix2) + 0.5) * cell_u
			var cz2 := -345.0 + (float(iz2) + 0.5) * cell_u
			var hu := KRand.cell(seed_base + 410, ix2, iz2)
			var px2 := cx2 + (KRand.unit(hu) - 0.5) * cell_u * 0.84
			var pz2 := cz2 + (KRand.unit(KRand.cell(hu, 4, 7)) - 0.5) * cell_u * 0.84
			if absf(px2) > 346.0 or absf(pz2) > 346.0:
				continue
			if _in_reserve(site, px2, pz2) or _in_cavern_footprint(sid, px2, pz2) or _near_cam(sid, px2, pz2, 7.2):
				continue
			var py2 := float(sampler.call("terrain_h", px2, pz2))
			var wy2 := float(sampler.call("water_h", px2, pz2))
			if wy2 > -1e5 and py2 <= wy2 + 0.48:
				continue
			var nrm_u: Vector3 = sampler.call("terrain_normal", px2, pz2)
			if nrm_u.y < 0.62:
				continue
			var dk3 := HollowPhys.porphyry_dike_at(px2, pz2, site)
			var in_dike := bool(dk3["in_dike"])
			var sd_m := float(dk3["signed_dist_m"])
			var scar2 := HollowPhys.ecocide_scar_at(px2, pz2, site)
			var in_bleach := bool(scar2["in_bleach_belt"])
			var front_k := float(scar2["strangler_front_01"])
			var r_u := KRand.unit(KRand.cell(hu, 11, 19))
			var st_u := posmod(int(hu >> 3), 5)

			# A. Geometric 412-year Bleach-Scar core & active pioneer strangler front (`glade`)
			if in_bleach:
				if front_k > 0.45 and r_u < 0.42:
					var sp_bl := "blood_strangler" if r_u < 0.20 else "bleachfireweed"
					add_inst.call(sp_bl, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.85, 1.18, r_u), 0.20), "bleachscar", {"in_dike": in_dike, "in_bleach_belt": true})
				continue
			if front_k > 0.34:
				var sp_fr := "stranglervine" if r_u < 0.44 else ("blood_strangler" if r_u < 0.72 else "bleachfireweed")
				add_inst.call(sp_fr, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.90, 1.22, r_u), 0.18), "bleachscar", {"in_dike": in_dike, "in_bleach_belt": false})
				continue

			# B. MVT Porphyry-Dolomite Gossan Contact Band (`|signed_dist_m| < 11.5 m`): `calaminefern` + `zincviolet`!
			if absf(sd_m) < 11.5 and r_u < 0.48:
				var sp_gos := "calaminefern" if r_u < 0.28 else "zincviolet"
				add_inst.call(sp_gos, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.90, 1.24, r_u), 0.22), "shutingorge", {"in_dike": in_dike, "in_bleach_belt": false})
				if not in_dike:
					continue

			# C. Insoluble Purple-Red Rhyolite Porphyry Dikes & Sky-Island Knobs (`in_dike == true`)
			if in_dike:
				var quilt := HollowPhys.porphyry_relict_quilt_at(px2, pz2, py2, site)
				var carn_crown := (sid == "porphyryrelict" and py2 > 15.5) or (sid in ["shutin", "glade"] and float(quilt["red_dominance_01"]) > 0.52 and r_u > 0.56)
				if carn_crown:
					var sp_c: String
					if r_u < 0.34:
						sp_c = "carnelian_organpipe"
					elif r_u < 0.64:
						sp_c = "erythra_veil"
					elif r_u < 0.86:
						sp_c = "agate_window"
					else:
						sp_c = "blood_strangler"
					add_inst.call(sp_c, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.88, 1.18, r_u), 0.16), "porphyryglade", {"in_dike": true, "in_bleach_belt": false, "biosphere": "carnelian"})
				else:
					# STRICTLY `porphyrypine` (`100%` `in_dike == true`) + metallophyte/pioneer herbs!
					if r_u < 0.72:
						add_inst.call("porphyrypine", st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.86, 1.16, r_u), 0.14), "shutingorge", {"in_dike": true, "in_bleach_belt": false})
					elif r_u < 0.88:
						add_inst.call("calaminefern", st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, 1.05, 0.22), "shutingorge", {"in_dike": true, "in_bleach_belt": false})
					else:
						add_inst.call("agate_window", st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, 1.0, 0.20), "porphyryglade", {"in_dike": true, "in_bleach_belt": false})
				continue

			# D. Inert Mist-Pylon hollow edge on `porphyryrelict` (`(-62, 24)`)
			if sid == "porphyryrelict" and Vector2(px2 + 62.0, pz2 - 24.0).length() < 24.0:
				if Vector2(px2 + 62.0, pz2 - 24.0).length() > 9.5 and r_u < 0.65:
					var sp_mp := "bleachfireweed" if r_u < 0.42 else "stranglervine"
					add_inst.call(sp_mp, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, 1.05, 0.18), "bleachscar", {"in_dike": false, "in_bleach_belt": false})
				continue

			# E. Cherty-Dolomite Calciphile Canopy & Understory (`in_dike == false`, `in_bleach_belt == false`)
			var sp_dol: String
			if r_u < 0.34:
				sp_dol = "chinkapinoak"
			elif r_u < 0.54:
				sp_dol = "dolomitehornbeam"
			elif r_u < 0.72:
				sp_dol = "weepingamberstorax"
			elif r_u < 0.86:
				sp_dol = "redbudkarst"
			else:
				sp_dol = "fenestrespicebush"
			add_inst.call(sp_dol, st_u, NaSharedFlora.grounded_xform(px2, py2, pz2, nrm_u, r_u * TAU, lerpf(0.86, 1.16, r_u), 0.12), "dolomitebench", {"in_dike": false, "in_bleach_belt": false})

	# Materialize MultiMeshInstance3D batches
	for bkey: String in buckets.keys():
		var parts := bkey.split("|")
		var sp_k := parts[0]
		var st_k := int(parts[1])
		var xforms: Array = buckets[bkey]
		if xforms.is_empty() or not protos.has(sp_k):
			continue
		var stages_arr: Array = protos[sp_k]
		var mesh: ArrayMesh = stages_arr[st_k]
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xforms.size()
		for idx: int in range(xforms.size()):
			mm.set_instance_transform(idx, xforms[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_" + sp_k + "_s" + str(st_k)
		mmi.multimesh = mm
		mmi.set_meta("species", sp_k)
		mmi.set_meta("stage", st_k)
		flora_root.add_child(mmi)

	return {
		"species_counts": sp_counts,
		"stage_counts": stage_counts,
		"trees": int(counts_acc["trees"]),
		"understory": int(counts_acc["understory"]),
	}


static func _build_skylight_roof_cap(
	_x0: float,
	_x1: float,
	_z0: float,
	_z1: float,
	_step_m: float,
	hole_center: Vector2,
	hole_r: float,
	ramp_notch: Array,
	eval_y_fn: Callable,
	roof_thick: float
) -> ArrayMesh:
	## Builds a smooth 360-degree unbroken concentric-polar 3D Cherty-Dolomite Plateau Roof Cap
	## (top turf deck + overhanging cavern vault ceiling + rolled 3D dolomite skylight brow lip,
	## `0` cut sectors and `0` sawtooth teeth anywhere!). Where a walk-in ramp approaches (`ramp_notch`),
	## `r_outer(ang)` smoothly curves inward to `22 m` so the open-air ramp passes cleanly underneath a
	## `12 m`-high natural dolomite arch bridge into the cathedral!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var has_ramp := (ramp_notch.size() == 2)
	var ramp_ang := -2.42
	if has_ramp:
		var ra_dir := ((ramp_notch[0] as Vector2) - hole_center).normalized()
		ramp_ang = atan2(ra_dir.y, ra_dir.x)

	var r_lip_at := func(ang: float) -> float:
		return hole_r * (1.0 + 0.07 * sin(ang * 3.0 + 0.7) + 0.04 * cos(ang * 5.0 - 0.4))

	var r_outer_at := func(ang: float) -> float:
		if not has_ramp:
			return 74.0
		var da := absf(wrapf(ang - ramp_ang, -PI, PI))
		var arch_pinch := 1.0 - HollowPhys.sm01(0.18, 0.58, da)
		return lerpf(76.0, 21.5, arch_pinch)

	var emit_quad := func(p00: Vector3, p10: Vector3, p01: Vector3, p11: Vector3, flip: bool, col: Color) -> void:
		var n := (p01 - p00).cross(p10 - p00).normalized()
		if n.length_squared() < 0.01:
			return
		if flip:
			n = -n
		var tris: Array = [[p00, p01, p10], [p10, p01, p11]] if not flip else [[p00, p10, p01], [p10, p11, p01]]
		for tri: Array in tris:
			for v_i: int in range(3):
				var vp: Vector3 = tri[v_i]
				st.set_color(col)
				st.set_normal(n)
				st.set_uv(Vector2(vp.x * 0.12, vp.z * 0.12))
				st.add_vertex(vp)

	var c_top := Color(0.24, 0.40, 0.21)
	var c_brow := Color(0.74, 0.71, 0.62)
	var c_bot := Color(0.68, 0.64, 0.56)

	var n_az := 60
	var n_rad := 15

	var cell_pos := func(ia: int, ir: int) -> Vector2:
		var ang := (float(ia) / float(n_az)) * TAU
		var rl := float(r_lip_at.call(ang))
		var ro := float(r_outer_at.call(ang))
		var ur := pow(float(ir) / float(n_rad), 1.22)
		var rr := lerpf(rl, ro, ur)
		return hole_center + Vector2(cos(ang) * rr, sin(ang) * rr)

	for ia: int in range(n_az):
		for ir: int in range(n_rad):
			var q00: Vector2 = cell_pos.call(ia, ir)
			var q10: Vector2 = cell_pos.call(ia + 1, ir)
			var q01: Vector2 = cell_pos.call(ia, ir + 1)
			var q11: Vector2 = cell_pos.call(ia + 1, ir + 1)

			var y00 := float(eval_y_fn.call(q00.x, q00.y))
			var y10 := float(eval_y_fn.call(q10.x, q10.y))
			var y01 := float(eval_y_fn.call(q01.x, q01.y))
			var y11 := float(eval_y_fn.call(q11.x, q11.y))

			var tuck0 := 0.85 if ir == n_rad - 1 else 0.0
			var t00 := Vector3(q00.x, y00, q00.y)
			var t10 := Vector3(q10.x, y10, q10.y)
			var t01 := Vector3(q01.x, y01 - tuck0, q01.y)
			var t11 := Vector3(q11.x, y11 - tuck0, q11.y)

			var b00 := Vector3(q00.x, y00 - roof_thick, q00.y)
			var b10 := Vector3(q10.x, y10 - roof_thick, q10.y)
			var b01 := Vector3(q01.x, y01 - roof_thick - tuck0, q01.y)
			var b11 := Vector3(q11.x, y11 - roof_thick - tuck0, q11.y)

			emit_quad.call(t00, t01, t10, t11, false, c_top)
			emit_quad.call(b00, b01, b10, b11, true, c_bot)

			if ir == 0:
				var in0 := (hole_center - q00).normalized()
				var in1 := (hole_center - q10).normalized()
				var m00 := Vector3(q00.x + in0.x * 0.55, y00 - roof_thick * 0.42, q00.y + in0.y * 0.55)
				var m10 := Vector3(q10.x + in1.x * 0.55, y10 - roof_thick * 0.42, q10.y + in1.y * 0.55)
				emit_quad.call(t00, t10, m00, m10, false, c_brow)
				emit_quad.call(m00, m10, b00, b10, false, c_bot)
			elif ir == n_rad - 1 and has_ramp:
				# Seal outer arch brow smoothly over the SW walk-in ramp!
				emit_quad.call(t01, b01, t11, b11, false, c_brow)

	st.index()
	return st.commit()


static func _build_resurgence_arch_vault() -> ArrayMesh:
	## Walk-in 24 m Cherty-Dolomite Resurgence Cave Arch & Palisade Bluff Face (`x in [-192..-85], z in [-36..+36]`),
	## arching 15.2 m clear over `(-92, 0)` while continuing the flat-crested `+26.2..+68 m` horizontal palisade wall flush (`0` dome bump or scoop!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 27
	var na := 24
	for ix: int in range(nx):
		var u0 := float(ix) / float(nx)
		var u1 := float(ix + 1) / float(nx)
		var x0 := lerpf(-85.5, -192.0, u0)
		var x1 := lerpf(-85.5, -192.0, u1)
		var top_y0 := lerpf(26.4, 72.0, pow(u0, 0.84))
		var top_y1 := lerpf(26.4, 72.0, pow(u1, 0.84))
		var span_z0 := lerpf(13.2, 28.5, HollowPhys.sm01(0.0, 0.35, u0)) * (1.0 - 0.55 * HollowPhys.sm01(0.78, 1.0, u0))
		var span_z1 := lerpf(13.2, 28.5, HollowPhys.sm01(0.0, 0.35, u1)) * (1.0 - 0.55 * HollowPhys.sm01(0.78, 1.0, u1))
		var arch_h0 := lerpf(14.8, 20.5, HollowPhys.sm01(0.0, 0.42, u0)) * (1.0 - 0.65 * HollowPhys.sm01(0.80, 1.0, u0))
		var arch_h1 := lerpf(14.8, 20.5, HollowPhys.sm01(0.0, 0.42, u1)) * (1.0 - 0.65 * HollowPhys.sm01(0.80, 1.0, u1))
		for ia: int in range(na):
			var a0 := -PI * 0.5 + (float(ia) / float(na)) * PI
			var a1 := -PI * 0.5 + (float(ia + 1) / float(na)) * PI
			var crag0 := 0.55 * sin(a0 * 7.0 + u0 * 9.0)
			var crag1 := 0.55 * sin(a1 * 7.0 + u1 * 9.0)
			var i00 := Vector3(x0, -1.5 + cos(a0) * arch_h0 + crag0 * 0.3, sin(a0) * span_z0)
			var i10 := Vector3(x1, -1.5 + cos(a0) * arch_h1 + crag0 * 0.3, sin(a0) * span_z1)
			var i01 := Vector3(x0, -1.5 + cos(a1) * arch_h0 + crag1 * 0.3, sin(a1) * span_z0)
			var i11 := Vector3(x1, -1.5 + cos(a1) * arch_h1 + crag1 * 0.3, sin(a1) * span_z1)
			# Flat-crested palisade bluff deck spanning full `z = -38..+38 m` flush with `CoreTerrain` bluff crest!
			var z_out0 := lerpf(-38.0, 38.0, float(ia) / float(na))
			var z_out1 := lerpf(-38.0, 38.0, float(ia + 1) / float(na))
			var o00 := Vector3(x0, top_y0 + crag0 * 0.4, z_out0)
			var o10 := Vector3(x1, top_y1 + crag0 * 0.4, z_out0)
			var o01 := Vector3(x0, top_y0 + crag1 * 0.4, z_out1)
			var o11 := Vector3(x1, top_y1 + crag1 * 0.4, z_out1)
			var n_in := (i10 - i00).cross(i01 - i00).normalized()
			var n_out := (o01 - o00).cross(o10 - o00).normalized()
			for tri_in: Array in [[i00, i10, i01], [i10, i11, i01]]:
				for vp: Vector3 in tri_in:
					st.set_color(Color(0.76, 0.72, 0.62))
					st.set_normal(n_in)
					st.set_uv(Vector2(vp.x * 0.1, vp.z * 0.1))
					st.add_vertex(vp)
			for tri_out: Array in [[o00, o01, o10], [o10, o01, o11]]:
				for vp2: Vector3 in tri_out:
					st.set_color(Color(0.24, 0.40, 0.21))
					st.set_normal(n_out)
					st.set_uv(Vector2(vp2.x * 0.1, vp2.z * 0.1))
					st.add_vertex(vp2)
			if ix == 0:
				var n_brow := Vector3.RIGHT
				for tri_b: Array in [[i00, i01, o00], [o00, i01, o01]]:
					for vp3: Vector3 in tri_b:
						st.set_color(Color(0.80, 0.77, 0.68))
						st.set_normal(n_brow)
						st.set_uv(Vector2(vp3.z * 0.12, vp3.y * 0.12))
						st.add_vertex(vp3)
	st.index()
	return st.commit()


static func _build_hex_prism_mesh(radius: float, length_m: float, tip_frac: float = 0.10) -> ArrayMesh:
	## 6-sided orthorhombic/hexagonal celestine megacrystal prism (`UV.y` along crystal growth axis for striations!).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_l := length_m * 0.5
	var body_l := half_l * (1.0 - tip_frac)
	var rings_y: Array[float] = [-half_l, -body_l, body_l, half_l]
	var rings_r: Array[float] = [radius * 0.12, radius, radius * 0.96, radius * 0.08]
	for ir: int in range(3):
		var y0 := rings_y[ir]
		var y1 := rings_y[ir + 1]
		var r0 := rings_r[ir]
		var r1 := rings_r[ir + 1]
		var v0 := (y0 + half_l) / maxf(0.1, length_m) * 3.0
		var v1 := (y1 + half_l) / maxf(0.1, length_m) * 3.0
		for s: int in range(6):
			var a0 := float(s) * TAU / 6.0
			var a1 := float(s + 1) * TAU / 6.0
			var p00 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p10 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p01 := Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var p11 := Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var fn := (p01 - p00).cross(p10 - p00).normalized()
			var u0 := float(s) / 6.0
			var u1 := float(s + 1) / 6.0
			for tri: Array in [
				[p00, p01, p10, Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v0)],
				[p10, p01, p11, Vector2(u1, v0), Vector2(u0, v1), Vector2(u1, v1)],
			]:
				for k: int in range(3):
					st.set_normal(fn)
					st.set_uv(tri[3 + k] as Vector2)
					st.add_vertex(tri[k] as Vector3)
	st.index()
	return st.commit()


static func _build_fluted_onyx_column_mesh(radius: float, height_m: float, seed_i: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 14
	var segs := 16
	for ir: int in range(rings):
		var v0 := float(ir) / float(rings)
		var v1 := float(ir + 1) / float(rings)
		var y0 := -0.6 + v0 * (height_m + 1.2)
		var y1 := -0.6 + v1 * (height_m + 1.2)
		var waist0 := 1.0 - 0.42 * sin(v0 * PI) + 0.10 * sin(v0 * TAU * 3.0 + float(seed_i))
		var waist1 := 1.0 - 0.42 * sin(v1 * PI) + 0.10 * sin(v1 * TAU * 3.0 + float(seed_i))
		var c0 := Color(0.84, 0.72, 0.54).lerp(Color(0.95, 0.88, 0.74), 0.5 + 0.5 * sin(v0 * 18.0))
		var c1 := Color(0.84, 0.72, 0.54).lerp(Color(0.95, 0.88, 0.74), 0.5 + 0.5 * sin(v1 * 18.0))
		for js: int in range(segs):
			var a0 := float(js) * TAU / float(segs)
			var a1 := float(js + 1) * TAU / float(segs)
			var fl0 := 1.0 + 0.16 * cos(a0 * 7.0 + float(seed_i))
			var fl1 := 1.0 + 0.16 * cos(a1 * 7.0 + float(seed_i))
			var p00 := Vector3(cos(a0) * radius * waist0 * fl0, y0, sin(a0) * radius * waist0 * fl0)
			var p10 := Vector3(cos(a1) * radius * waist0 * fl1, y0, sin(a1) * radius * waist0 * fl1)
			var p01 := Vector3(cos(a0) * radius * waist1 * fl0, y1, sin(a0) * radius * waist1 * fl0)
			var p11 := Vector3(cos(a1) * radius * waist1 * fl1, y1, sin(a1) * radius * waist1 * fl1)
			var fn := (p01 - p00).cross(p10 - p00).normalized()
			for tri: Array in [[p00, p01, p10, c0, c1, c0], [p10, p01, p11, c0, c1, c1]]:
				for k: int in range(3):
					st.set_color(tri[3 + k] as Color)
					st.set_normal(fn)
					st.set_uv(Vector2(float(js + (1 if k == 2 else 0)) / float(segs) * 2.0, (v0 if k != 1 else v1) * 4.0))
					st.add_vertex(tri[k] as Vector3)
	st.index()
	return st.commit()


static func _build_arched_natural_bridge_mesh(span_m: float, width_m: float, arch_rise_m: float, deck_thick_m: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 20
	var hw := width_m * 0.5
	for i: int in range(nx):
		var u0 := float(i) / float(nx)
		var u1 := float(i + 1) / float(nx)
		var x0 := lerpf(-span_m * 0.5, span_m * 0.5, u0)
		var x1 := lerpf(-span_m * 0.5, span_m * 0.5, u1)
		var s0 := sin(u0 * PI)
		var s1 := sin(u1 * PI)
		var top0 := arch_rise_m * pow(s0, 0.65) + 0.18 * sin(u0 * 17.0)
		var top1 := arch_rise_m * pow(s1, 0.65) + 0.18 * sin(u1 * 17.0)
		var bot0 := -3.2 + (arch_rise_m + 3.2 - deck_thick_m) * pow(s0, 0.92)
		var bot1 := -3.2 + (arch_rise_m + 3.2 - deck_thick_m) * pow(s1, 0.92)
		var w0 := hw * (1.35 - 0.38 * s0)
		var w1 := hw * (1.35 - 0.38 * s1)
		var tl0 := Vector3(x0, top0, -w0)
		var tr0 := Vector3(x0, top0, w0)
		var tl1 := Vector3(x1, top1, -w1)
		var tr1 := Vector3(x1, top1, w1)
		var bl0 := Vector3(x0, bot0, -w0 * 0.92)
		var br0 := Vector3(x0, bot0, w0 * 0.92)
		var bl1 := Vector3(x1, bot1, -w1 * 0.92)
		var br1 := Vector3(x1, bot1, w1 * 0.92)
		for q: Array in [
			[tl0, tl1, tr0, tr1, Color(0.80, 0.76, 0.67)],
			[bl0, br0, bl1, br1, Color(0.70, 0.65, 0.56)],
			[bl0, bl1, tl0, tl1, Color(0.76, 0.72, 0.63)],
			[tr0, tr1, br0, br1, Color(0.76, 0.72, 0.63)],
		]:
			var p00: Vector3 = q[0]
			var p10: Vector3 = q[1]
			var p01: Vector3 = q[2]
			var p11: Vector3 = q[3]
			var qc: Color = q[4]
			var qn := (p01 - p00).cross(p10 - p00).normalized()
			for tri: Array in [[p00, p01, p10], [p10, p01, p11]]:
				for vp: Vector3 in tri:
					st.set_color(qc)
					st.set_normal(qn)
					st.set_uv(Vector2(vp.x * 0.16, (vp.y + vp.z) * 0.16))
					st.add_vertex(vp)
	st.index()
	return st.commit()


static func _attach_static_body(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, xf: Transform3D) -> MeshInstance3D:
	var sb := StaticBody3D.new()
	sb.name = node_name + "_Body"
	sb.transform = xf
	parent.add_child(sb)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	if mat != null:
		mi.material_override = mat
	sb.add_child(mi)
	if mesh != null and mesh.get_surface_count() > 0:
		var cs := CollisionShape3D.new()
		cs.shape = mesh.create_trimesh_shape()
		sb.add_child(cs)
	return mi


static func build_station_karst_and_landforms(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	roof_ground_mat: ShaderMaterial
) -> Dictionary:
	var sid := HollowPhys.resolve_station_id(station_id)
	var site := HollowPhys.site_for(sid)
	var root := Node3D.new()
	root.name = "SpringhollowsKarstAndLandforms"
	parent.add_child(root)

	var landform_count := 0
	var sunbeam_mi: MeshInstance3D = null
	var skylight_light: OmniLight3D = null
	var celestine_mats: Array[ShaderMaterial] = []

	var mat_dol := _mat(mats, "rock_dolomite")
	var mat_por := _mat(mats, "rock_porphyry")
	var mat_onyx := _mat(mats, "stone_onyx")
	var mat_cal := _mat(mats, "crystal_calcite")
	var mat_gal := _mat(mats, "rock_galena")

	# Shared 4-variant bevelled rock meshes (0 boxy cubes!)
	var rock_meshes: Array[ArrayMesh] = []
	for ri: int in range(4):
		rock_meshes.append(OrganicLoft.build_bevelled_rock_mesh(Vector3(1.15, 0.82, 1.0), 0.22, null, 7481 + ri * 37, 18, 12))

	if sid == "spring":
		# 1. Walk-in 24 m Cherty-Dolomite Resurgence Cave Arch & Palisade Vault over `(-92, 0)` -> `(-148, 0)` + 9 Brow Crag Ledges!
		var arch_mesh := _build_resurgence_arch_vault()
		_attach_static_body(root, "CavOzarksResurgenceArchVault", arch_mesh, roof_ground_mat if roof_ground_mat != null else mat_dol, Transform3D.IDENTITY)
		landform_count += 1
		for cr_i: int in range(9):
			var u_cr := float(cr_i) / 8.0
			var a_cr := lerpf(-1.22, 1.22, u_cr)
			var cx_cr := -85.5 - 2.2 * absf(u_cr - 0.5)
			var cy_cr := 2.5 + cos(a_cr * 0.78) * 18.8
			var cz_cr := sin(a_cr) * 26.5
			var sc_cr := Vector3(5.6, 3.2, 6.4)
			var mi_cr := MeshInstance3D.new()
			mi_cr.mesh = rock_meshes[cr_i % 4]
			mi_cr.material_override = roof_ground_mat if roof_ground_mat != null else mat_dol
			mi_cr.transform = Transform3D(Basis(Vector3.UP, a_cr * 0.35).scaled(sc_cr), Vector3(cx_cr, cy_cr, cz_cr))
			root.add_child(mi_cr)
			landform_count += 1

		# 2. Subterranean fluted cave-onyx columns flanking the resurgence hall ledges (`|z| ~ 18..23 m`)
		for ci: int in range(6):
			var cx := -108.0 - float(ci) * 12.5
			var cz := (-19.5 if (ci % 2 == 0) else 19.5) + float((ci % 3) - 1) * 1.6
			var cy := float(sampler.call("terrain_h", cx, cz))
			var col_m := _build_fluted_onyx_column_mesh(1.15 + 0.22 * float(ci % 3), 18.5, 100 + ci)
			_attach_static_body(root, "ResurgenceOnyxColumn_" + str(ci), col_m, mat_onyx, Transform3D(Basis.IDENTITY, Vector3(cx, cy - 0.5, cz)))
			landform_count += 1

		# 3. Travertine tufa step-weir cobbles at `x = +14 m` (`+0.14 m -> +0.04 m` boil lip) & porphyry riffle tors (`x ~ 195`)
		for bi: int in range(14):
			var hb := KRand.cell(7501, bi, 3)
			var is_dike_b := bi >= 8
			var bx := lerpf(174.0, 216.0, KRand.unit(hb)) if is_dike_b else lerpf(-76.0, 68.0, KRand.unit(hb))
			var bz := lerpf(-48.0, 56.0, KRand.unit(KRand.cell(hb, 2, 7))) if is_dike_b else ((-24.0 if (bi % 2 == 0) else 24.0) + (KRand.unit(KRand.cell(hb, 5, 9)) - 0.5) * 9.0)
			var by := float(sampler.call("terrain_h", bx, bz))
			var sc_b := Vector3(lerpf(1.6, 3.2, KRand.unit(hb)), lerpf(1.1, 2.2, KRand.unit(KRand.cell(hb, 3, 11))), lerpf(1.5, 2.9, KRand.unit(hb)))
			var mi_b := MeshInstance3D.new()
			mi_b.mesh = rock_meshes[bi % 4]
			mi_b.material_override = mat_por if is_dike_b else mat_dol
			mi_b.transform = Transform3D(Basis(Vector3.UP, KRand.unit(hb) * TAU).scaled(sc_b), Vector3(bx, by - 0.35 * sc_b.y, bz))
			root.add_child(mi_b)
			landform_count += 1

	elif sid == "shutin":
		# 1. 22 Spheroidally Weathered St. Francois Purple-Red Rhyolite Porphyry Tors & Gorge Monoliths!
		for ti: int in range(22):
			var ht := KRand.cell(7601, ti, 5)
			var u0 := KRand.unit(ht)
			var u1 := KRand.unit(KRand.cell(ht, 3, 7))
			var tx := lerpf(-58.0, 58.0, u0)
			var side_s := -1.0 if (ti % 2 == 0) else 1.0
			var tz := side_s * lerpf(12.5, 68.0, u1)
			if _in_reserve(site, tx, tz, 0.92) or _near_cam(sid, tx, tz, 7.0):
				continue
			var ty := float(sampler.call("terrain_h", tx, tz))
			var sx := lerpf(2.8, 6.4, u0)
			var sy := lerpf(2.2, 5.6, u1)
			var sz := lerpf(2.6, 5.8, KRand.unit(KRand.cell(ht, 9, 13)))
			var bas := Basis(Vector3.UP, u0 * TAU).scaled(Vector3(sx, sy, sz))
			_attach_static_body(root, "StFrancoisPorphyryTor_" + str(ti), rock_meshes[ti % 4], mat_por, Transform3D(bas, Vector3(tx, ty - 0.38 * sy, tz)))
			landform_count += 1

		# 2. Shaded non-emissive whitewater chute mist spray (`billboard_keep_scale = true`, `0.0` night glow!)
		if mats.has("whitewater_mist"):
			for mi_s: int in range(3):
				var gp := GPUParticles3D.new()
				gp.name = "ShutInWhitewaterMist_" + str(mi_s)
				gp.position = Vector3(-28.0 + float(mi_s) * 32.0, 4.6 - float(mi_s) * 1.8, 0.0)
				gp.amount = 26
				gp.lifetime = 2.8
				var pm := ParticleProcessMaterial.new()
				pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
				pm.emission_box_extents = Vector3(11.0, 0.7, 5.5)
				pm.direction = Vector3(0.6, 1.0, 0.0)
				pm.spread = 32.0
				pm.initial_velocity_min = 0.8
				pm.initial_velocity_max = 2.1
				pm.gravity = Vector3(0.0, 0.25, 0.0)
				pm.scale_min = 2.6
				pm.scale_max = 5.4
				gp.process_material = pm
				var qm := QuadMesh.new()
				qm.size = Vector2(1.0, 1.0)
				qm.material = mats["whitewater_mist"] as Material
				gp.draw_pass_1 = qm
				root.add_child(gp)

	elif sid == "fenestre":
		# 1. Walkable 3D Cherty-Dolomite Plateau Skylight Roof Cap (`18 m` circular aperture at `(0, 0)` + SW breccia stair notch)!
		var eval_f := func(px: float, pz: float) -> float:
			return _eval_fenestre_roof_y(px, pz, site)
		var roof_m := _build_skylight_roof_cap(
			-52.0, 84.0, -46.0, 72.0, 3.0,
			Vector2(0.0, 0.0), 9.2, [Vector2(-42.0, -35.0), Vector2(-6.0, -5.0)],
			eval_f, 3.2
		)
		_attach_static_body(root, "FenestrePlateauSkylightRoofCap", roof_m, roof_ground_mat if roof_ground_mat != null else mat_dol, Transform3D.IDENTITY)
		landform_count += 1

		# 2. 12 Crisscrossing 10.8-14.3 m Sky-Blue Celestine Megacrystal Beams (`selenite_crystal.gdshader`) inside the `-26 m` Cathedral!
		var cel_sm: ShaderMaterial = mats.get("celestine_shader", null) as ShaderMaterial
		if cel_sm != null:
			celestine_mats.append(cel_sm)
		var beam_specs: Array = [
			[Vector3(-6.0, -25.2, 6.0), Vector3(14.0, -14.8, 12.0), 0.78],
			[Vector3(16.0, -25.4, -4.0), Vector3(6.0, -13.6, 18.0), 0.86],
			[Vector3(28.0, -25.8, 4.0), Vector3(12.0, -14.2, 24.0), 0.92],
			[Vector3(42.0, -25.0, 10.0), Vector3(22.0, -13.2, 18.0), 0.84],
			[Vector3(38.0, -24.8, 28.0), Vector3(16.0, -14.5, 20.0), 0.76],
			[Vector3(8.0, -25.2, 32.0), Vector3(24.0, -15.0, 12.0), 0.80],
			[Vector3(-12.0, -24.6, 18.0), Vector3(8.0, -15.4, 24.0), 0.72],
			[Vector3(22.0, -25.5, 36.0), Vector3(36.0, -14.6, 16.0), 0.88],
			[Vector3(48.0, -24.2, 20.0), Vector3(30.0, -13.8, 8.0), 0.74],
			[Vector3(4.0, -25.0, -10.0), Vector3(20.0, -15.6, 6.0), 0.70],
			[Vector3(32.0, -25.6, -8.0), Vector3(18.0, -14.0, 10.0), 0.82],
			[Vector3(12.0, -21.5, 14.0), Vector3(30.0, -18.2, 26.0), 0.68],
		]
		for bi2: int in range(beam_specs.size()):
			var b_row: Array = beam_specs[bi2]
			var pa_b: Vector3 = b_row[0]
			var pb_b: Vector3 = b_row[1]
			var rad_b := float(b_row[2])
			var span_v := pb_b - pa_b
			var len_b := span_v.length() # 11.2 .. 14.3 m (0.75 g MVT crystal span!)
			var prism_m := _build_hex_prism_mesh(rad_b, len_b + 1.4, 0.09)
			var y_ax := span_v.normalized()
			var x_ax := y_ax.cross(Vector3.UP if absf(y_ax.y) < 0.92 else Vector3.RIGHT).normalized()
			var z_ax := x_ax.cross(y_ax).normalized()
			var xf_beam := Transform3D(Basis(x_ax, y_ax, z_ax), 0.5 * (pa_b + pb_b))
			var mi_beam := _attach_static_body(root, "CelestineMegabeam_" + str(bi2), prism_m, cel_sm if cel_sm != null else mat_cal, xf_beam)
			mi_beam.set_instance_shader_parameter("INSTANCE_CUSTOM", Color(0.85, 0.0, float(bi2) * 0.13, 1.0))
			# Anchor floor base `pa_b` into a bevelled MVT galena/calcite matrix pedestal (`0` unanchored crystal feet!)
			var ped_mi := MeshInstance3D.new()
			ped_mi.mesh = rock_meshes[bi2 % 4]
			ped_mi.material_override = mat_gal if (bi2 % 2 == 0) else mat_cal
			var ped_y := float(sampler.call("terrain_h", pa_b.x, pa_b.z))
			ped_mi.transform = Transform3D(Basis(Vector3.UP, float(bi2) * 0.9).scaled(Vector3(rad_b * 2.4, 1.8, rad_b * 2.2)), Vector3(pa_b.x, minf(pa_b.y, ped_y) - 0.35, pa_b.z))
			root.add_child(ped_mi)
			landform_count += 2

		# 3. 9 Fluted 21-23.5 m Banded Cave-Onyx Cathedral Columns
		var col_pts: Array[Vector2] = [
			Vector2(-16.0, 6.0), Vector2(-8.0, 28.0), Vector2(10.0, -16.0),
			Vector2(26.0, -14.0), Vector2(46.0, 4.0), Vector2(50.0, 26.0),
			Vector2(24.0, 42.0), Vector2(2.0, 38.0), Vector2(-18.0, 20.0),
		]
		for oci: int in range(col_pts.size()):
			var cp := col_pts[oci]
			var floor_y := float(sampler.call("terrain_h", cp.x, cp.y))
			var roof_y := _eval_fenestre_roof_y(cp.x, cp.y, site)
			var col_h := maxf(18.0, roof_y - floor_y - 1.2)
			var onyx_m := _build_fluted_onyx_column_mesh(1.35 + 0.25 * float(oci % 3), col_h, 300 + oci)
			_attach_static_body(root, "FenestreOnyxColumn_" + str(oci), onyx_m, mat_onyx, Transform3D(Basis.IDENTITY, Vector3(cp.x, floor_y, cp.y)))
			landform_count += 1

		# 4. 16 Honey Dogtooth Calcite Druse Clusters & 18 Metallic `zinc=90` Galena Ore Seams along the Porphyry Vein!
		var druse_prism := _build_hex_prism_mesh(0.28, 1.45, 0.28)
		for di: int in range(16):
			var hd := KRand.cell(7711, di, 3)
			var da := (float(di) / 16.0) * TAU
			var dr := lerpf(12.0, 36.0, KRand.unit(hd))
			var dx := 18.0 + cos(da) * dr
			var dz := 16.0 + sin(da) * dr * 0.82
			var dy := float(sampler.call("terrain_h", dx, dz))
			if dy > -8.0 or dy < -25.1:
				continue
			for sp_k: int in range(3):
				var mi_d := MeshInstance3D.new()
				mi_d.mesh = druse_prism
				mi_d.material_override = mat_cal
				var tilt := Basis(Vector3.UP, da + float(sp_k) * 2.1) * Basis(Vector3.RIGHT, 0.35 + 0.15 * float(sp_k))
				mi_d.transform = Transform3D(tilt, Vector3(dx, dy + 0.35, dz))
				root.add_child(mi_d)
			landform_count += 1

		var gal_cube := BoxMesh.new()
		gal_cube.size = Vector3(0.75, 0.75, 0.75)
		for gi: int in range(18):
			var hg := KRand.cell(7741, gi, 9)
			var gx := lerpf(24.0, 56.0, KRand.unit(hg))
			var gz := lerpf(-12.0, 38.0, KRand.unit(KRand.cell(hg, 2, 5)))
			var gy := float(sampler.call("terrain_h", gx, gz))
			if gy > -6.0:
				continue
			var mi_g := MeshInstance3D.new()
			mi_g.mesh = gal_cube
			mi_g.material_override = mat_gal
			var gs := lerpf(0.7, 1.5, KRand.unit(hg))
			mi_g.transform = Transform3D((Basis(Vector3.UP, KRand.unit(hg) * TAU) * Basis(Vector3(1.0, 0.0, 1.0).normalized(), 0.42)).scaled(Vector3.ONE * gs), Vector3(gx, gy + 0.22 * gs, gz))
			root.add_child(mi_g)
			landform_count += 1

		# 5. Soft Daylight Skylight Sunbeam Cone piercing `(0, 0)` -> `(10, -25, 8)` (strictly daytime-only!)
		if mats.has("sunbeam_cone"):
			var cone := CylinderMesh.new()
			cone.top_radius = 7.8
			cone.bottom_radius = 13.5
			cone.height = 30.0
			cone.radial_segments = 24
			cone.cap_top = false
			cone.cap_bottom = false
			sunbeam_mi = MeshInstance3D.new()
			sunbeam_mi.name = "FenestreSkylightSunbeam"
			sunbeam_mi.mesh = cone
			sunbeam_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sunbeam_mi.material_override = mats["sunbeam_cone"] as Material
			sunbeam_mi.transform = Transform3D(Basis(Vector3(0.24, 0.0, -0.32).normalized(), 0.26), Vector3(5.5, -11.5, 4.5))
			root.add_child(sunbeam_mi)

		skylight_light = OmniLight3D.new()
		skylight_light.name = "FenestreSkylightBounceLight"
		skylight_light.position = Vector3(12.0, -13.5, 12.0)
		skylight_light.omni_range = 48.0
		skylight_light.omni_attenuation = 1.15
		skylight_light.light_color = Color(0.76, 0.88, 1.0)
		skylight_light.light_energy = 0.86
		skylight_light.light_volumetric_fog_energy = 0.0
		skylight_light.shadow_enabled = false
		root.add_child(skylight_light)

	elif sid == "glade":
		# 1. Walkable 3D Onyx Kipuka Roof Cap over `(-38, -8)` with `14 m` skylight at `(-38, -36)`!
		var eval_g := func(px: float, pz: float) -> float:
			return _eval_glade_roof_y(px, pz, site)
		var roof_g := _build_skylight_roof_cap(
			-78.0, 4.0, -72.0, 26.0, 2.8,
			Vector2(-38.0, -36.0), 7.2, [],
			eval_g, 2.6
		)
		_attach_static_body(root, "GladeOnyxKipukaRoofCap", roof_g, roof_ground_mat if roof_ground_mat != null else mat_dol, Transform3D.IDENTITY)
		landform_count += 1

		# 2. Arched `15.5 x 2.6 x 5.2 m` Chert-Breccia Natural Bridge spanning the `(-38, -36)` kipuka skylight!
		var bridge_m := _build_arched_natural_bridge_mesh(16.8, 5.0, 2.4, 1.65)
		var by_rim := _eval_glade_roof_y(-38.0, -36.0, site)
		_attach_static_body(
			root, "ChertBrecciaNaturalBridge", bridge_m, mat_dol,
			Transform3D(Basis(Vector3.UP, 0.38), Vector3(-38.0, by_rim + 0.35, -36.0))
		)
		landform_count += 1

		# 3. 7 Banded Cave-Onyx Columns inside the `-14.5 m` Onyx Hall + Porphyry Glade Tors around `(68, -42)`
		for gci: int in range(7):
			var ga := (float(gci) / 7.0) * TAU + 0.4
			var gx2 := -38.0 + cos(ga) * 20.0
			var gz2 := -10.0 + sin(ga) * 18.0
			var gy2 := float(sampler.call("terrain_h", gx2, gz2))
			var ry2 := _eval_glade_roof_y(gx2, gz2, site)
			var gm := _build_fluted_onyx_column_mesh(1.10, maxf(12.0, ry2 - gy2 - 1.0), 400 + gci)
			_attach_static_body(root, "GladeOnyxColumn_" + str(gci), gm, mat_onyx, Transform3D(Basis.IDENTITY, Vector3(gx2, gy2, gz2)))
			landform_count += 1

		for pti: int in range(12):
			var hp2 := KRand.cell(7811, pti, 5)
			var pa3 := (float(pti) / 12.0) * TAU
			var pr3 := lerpf(14.0, 58.0, KRand.unit(hp2))
			var ptx := 68.0 + cos(pa3) * pr3
			var ptz := -42.0 + sin(pa3) * pr3
			var pty := float(sampler.call("terrain_h", ptx, ptz))
			var psc := Vector3(lerpf(2.2, 4.4, KRand.unit(hp2)), lerpf(1.6, 3.4, KRand.unit(KRand.cell(hp2, 3, 7))), lerpf(2.0, 4.2, KRand.unit(hp2)))
			_attach_static_body(root, "GladePorphyryTor_" + str(pti), rock_meshes[pti % 4], mat_por, Transform3D(Basis(Vector3.UP, pa3).scaled(psc), Vector3(ptx, pty - 0.36 * psc.y, ptz)))
			landform_count += 1

	elif sid == "porphyryrelict":
		# 1. 18 Spheroidal Purple-Red Porphyry Sky-Island Tors crowning `(12, 8)`!
		for rti: int in range(18):
			var hr := KRand.cell(7901, rti, 7)
			var ra := (float(rti) / 18.0) * TAU + (KRand.unit(hr) - 0.5) * 0.25
			var rr := lerpf(8.0, 66.0, KRand.unit(KRand.cell(hr, 2, 9)))
			var rx := 12.0 + cos(ra) * rr
			var rz := 8.0 + sin(ra) * rr
			if _near_cam(sid, rx, rz, 6.5):
				continue
			var ry := float(sampler.call("terrain_h", rx, rz))
			var rsc := Vector3(lerpf(2.5, 5.4, KRand.unit(hr)), lerpf(2.0, 4.6, KRand.unit(KRand.cell(hr, 4, 11))), lerpf(2.4, 5.0, KRand.unit(hr)))
			_attach_static_body(root, "RelictPorphyryTor_" + str(rti), rock_meshes[rti % 4], mat_por, Transform3D(Basis(Vector3.UP, ra).scaled(rsc), Vector3(rx, ry - 0.38 * rsc.y, rz)))
			landform_count += 1

		# 2. Inert, Zero-Glow, Zero-Hazard Ancient Defoliant Mist-Pylon (`ecof_mist_pylon`) at `(-62, 24, ry=0.62)`!
		var pylon_root := Node3D.new()
		pylon_root.name = "InertAncientEcofMistPylon"
		var py_m := float(sampler.call("terrain_h", -62.0, 24.0))
		pylon_root.transform = Transform3D(Basis(Vector3.UP, 0.62), Vector3(-62.0, py_m, 24.0))
		root.add_child(pylon_root)
		var mat_ash := _mat(mats, "stone_ashlar")
		var mat_brz := _mat(mats, "works_brass")
		# Hexagonal weathered porphyry & ceramic plinth + 3 tripod legs + silent nozzle mast (0 glow, 0 mist!)
		var plinth := CylinderMesh.new()
		plinth.top_radius = 2.8
		plinth.bottom_radius = 3.4
		plinth.height = 1.4
		plinth.radial_segments = 6
		_attach_static_body(pylon_root, "MistPylonPlinth", plinth, mat_por, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.45, 0.0)))
		var mast := CylinderMesh.new()
		mast.top_radius = 0.42
		mast.bottom_radius = 0.78
		mast.height = 11.5
		mast.radial_segments = 12
		_attach_static_body(pylon_root, "MistPylonMast", mast, mat_ash, Transform3D(Basis.IDENTITY, Vector3(0.0, 6.2, 0.0)))
		for ring_i: int in range(3):
			var torus := TorusMesh.new()
			torus.inner_radius = 0.68 - float(ring_i) * 0.08
			torus.outer_radius = 1.15 - float(ring_i) * 0.12
			var mi_r := MeshInstance3D.new()
			mi_r.mesh = torus
			mi_r.material_override = mat_brz
			mi_r.position = Vector3(0.0, 4.8 + float(ring_i) * 2.4, 0.0)
			pylon_root.add_child(mi_r)
		for leg_i: int in range(3):
			var la := float(leg_i) * TAU / 3.0 + 0.4
			var leg_st := SurfaceTool.new()
			leg_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			NaSharedFlora.add_tube(
				leg_st,
				[Vector3(cos(la) * 3.1, -0.35, sin(la) * 3.1), Vector3(cos(la) * 1.6, 2.8, sin(la) * 1.6), Vector3(0.0, 5.2, 0.0)],
				[0.26, 0.20, 0.14],
				[Color(0.54, 0.34, 0.36), Color(0.64, 0.42, 0.44), Color(0.72, 0.56, 0.44)],
				6
			)
			leg_st.index()
			_attach_static_body(pylon_root, "MistPylonStrut_" + str(leg_i), leg_st.commit(), mat_por, Transform3D.IDENTITY)
		landform_count += 1

	return {
		"landforms": landform_count,
		"sunbeam": sunbeam_mi,
		"skylight_light": skylight_light,
		"celestine_mats": celestine_mats,
	}
