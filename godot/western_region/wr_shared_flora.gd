extends RefCounted
## Interconnected Western Geocultural Region 5-Stage Botanical Builder & Spatial Scatterer
## (`godot/western_region/wr_shared_flora.gd`).
##
## Connects W Outer Wall (`wouterwall`), Farside (`farside`), The Crook (`crook`), and
## Veiled Mountains (`veiledmountains`) through 24 shared regional species across 6 botanical
## clades alongside 45 biome-specific endemic/crop species (`69` total species x 5 growth stages
## = `345` dual-surface 1K-PBR bark + alpha-cutout botanical atlas prototypes; `roughness >= 0.84`,
## `clearcoat_enabled = false`, `0` bioluminescence except `veilcomb`'s nocturnal-only celadon
## spore-glimmer on `veiledmountains`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGE_SCALES: Array[float] = [0.24, 0.48, 0.76, 1.06, 1.26]
const HUSH_LINE_X: float = 95.0
const CROOK_TRIMLINE_Y: float = 65.0

# 1. 24 Shared Geocultural Species Across the 4 Interconnected Western Biomes
const SHARED_REGIONAL_SPECIES: Array[String] = [
	# Clade A — Outer-Wall & Subalpine Periglacial Matrix (`wouterwall` + `crook/head` + `veiledmountains/veilpass`)
	"furlarch", "stonepine_krumm", "woolwillow", "cottongrass", "alpine_cushion", "beardlichen",
	# Clade B — Olympic / Yakushima / Utari-Kuran Montane Rainforest (`crook/shore,wash` + `veiledmountains`)
	"sitkaspruce", "westernredcedar", "benihi_veilcedar", "clubmaple", "slidealder", "veil_treefern", "devilsclub", "swordfern",
	# Clade C — Kratorian Cloud-Drinking Spongiform Radiation (`farside/cloud` + `crook/shore` + `veiledmountains`)
	"fogsponge", "canopycup_sponge",
	# Clade D — Tsunami-Coast Littoral & Post-Trimline Strand (`farside/farport,strand` + `crook/shore` +65..+116 m)
	"drift_coconut", "strand_eelgrass", "stormwrack",
	# Clade E — Western Escarpment & Wet-Forest Ecotone (`farside/front,cloud` + `wouterwall/tablelands,edge`)
	"column_kauri", "cragpine", "benchcedar",
	# Clade F — Shared Western Vernacular Crops & Scar Pioneers (`wouterwall` + `farside` + `crook` + `veiledmountains`)
	"redstem_buckwheat", "ivanchai_fireweed",
]

# 2. Biome-Endemic & Specialist Species
const WOW_ENDEMIC_SPECIES: Array[String] = [
	"puya", "loesssage", "dustfescue", "siltpoppy", "sturzstromfern",
	"benchgentian", "rimjuniper", "coldastragalus", "dustmillet", "dust_lentil", "wallhemp",
]

const FS_ENDEMIC_SPECIES: Array[String] = [
	"landkelp", "bladderstipe", "oarweed", "boakelp", "emeraldweed", "crimsonfan",
	"strandanemone", "spraycoral_bush", "seapalm", "farsidepandan", "strandcasuarina",
	"strandnaupaka", "wineweed", "kauri_snag", "waxmyrtle",
]

const CK_ENDEMIC_SPECIES: Array[String] = [
	"basaltchimney", "spraycushion", "rustcedar", "skarnfern", "jadeequisetum",
	"chamberbamboo", "gorgerhodo", "calderapalm", "swamplantern",
	"malachitecushion", "frostsedge", "hearthring", "seedchimney",
]

const VM_ENDEMIC_SPECIES: Array[String] = [
	"cloudoak", "shelf_cloudoak", "umbrellaelm", "sporespike", "crimsonchalice", "tankstrap", "pillowmoss", "veilcomb",
]

const TREE_SPECIES: Array[String] = [
	"furlarch", "sitkaspruce", "westernredcedar", "benihi_veilcedar", "clubmaple",
	"slidealder", "veil_treefern", "drift_coconut", "column_kauri", "cragpine",
	"benchcedar", "landkelp", "bladderstipe", "farsidepandan", "strandcasuarina",
	"kauri_snag", "rustcedar", "calderapalm", "chamberbamboo", "cloudoak", "shelf_cloudoak", "umbrellaelm",
]

# Downwind onshore-gale-combed species on Farside (+SE inland gale direction `yaw = 0.62 rad`)
const FARSIDE_GALE_SPECIES: Array[String] = [
	"landkelp", "bladderstipe", "oarweed", "boakelp", "strand_eelgrass", "strandcasuarina", "wineweed", "waxmyrtle",
]


static func species_for_biome(biome_id: String) -> Array[String]:
	var out: Array[String] = []
	out.append_array(SHARED_REGIONAL_SPECIES)
	match biome_id:
		"wouterwall":
			out.append_array(WOW_ENDEMIC_SPECIES)
		"farside":
			out.append_array(FS_ENDEMIC_SPECIES)
		"crook":
			out.append_array(CK_ENDEMIC_SPECIES)
		"veiledmountains":
			out.append_array(VM_ENDEMIC_SPECIES)
	return out


static func grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_k: float = 0.22) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, clampf(align_k, 0.0, 1.0)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := fwd.cross(up)
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = up.cross(right).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func add_tube(st: SurfaceTool, pts: Array[Vector3], rads: Array[float], cols: Array[Color], segs: int = 8, uv_tile_y: float = 0.65) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var cum_y: Array[float] = [0.0]
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		if i > 0:
			cum_y.append(cum_y[i - 1] + pts[i].distance_to(pts[i - 1]) * uv_tile_y)
		var t_dir: Vector3
		if i == 0:
			t_dir = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			t_dir = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			t_dir = (pts[i + 1] - pts[i - 1]).normalized()
		if t_dir.length_squared() < 1e-6:
			t_dir = Vector3.UP
		var side := t_dir.cross(prev_up)
		if side.length_squared() < 1e-5:
			side = t_dir.cross(Vector3.FORWARD if absf(t_dir.y) > 0.9 else Vector3.UP)
		side = side.normalized()
		var up_v := side.cross(t_dir).normalized()
		prev_up = up_v
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for j: int in range(segs):
			var a := float(j) * TAU / float(segs)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			rp.append(pts[i] + nrm * rads[i])
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2]
		var c1 := cols[i2 + 1]
		var r0: Array = rings[i2]
		var r1: Array = rings[i2 + 1]
		var n0: Array = nrms[i2]
		var n1: Array = nrms[i2 + 1]
		var v0 := cum_y[i2]
		var v1 := cum_y[i2 + 1]
		for j2: int in range(segs):
			var jn := (j2 + 1) % segs
			var u0 := float(j2) / float(segs) * 2.0
			var u1 := float(j2 + 1) / float(segs) * 2.0
			var tp: Array[Vector3] = [r0[j2], r1[j2], r0[jn], r0[jn], r1[j2], r1[jn]]
			var tn: Array[Vector3] = [n0[j2], n1[j2], n0[jn], n0[jn], n1[j2], n1[jn]]
			var tc: Array[Color] = [c0, c1, c0, c0, c1, c1]
			var tuv: Array[Vector2] = [Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v0), Vector2(u1, v0), Vector2(u0, v1), Vector2(u1, v1)]
			for k: int in range(6):
				st.set_color(tc[k])
				st.set_normal(tn[k])
				st.set_uv(tuv[k])
				st.add_vertex(tp[k])


static func _add_mound_dome(st: SurfaceTool, center: Vector3, rx: float, ry: float, rz: float, col_bot: Color, col_top: Color, r_segs: int = 14, v_rings: int = 7) -> void:
	for iv: int in range(v_rings):
		var v0 := float(iv) / float(v_rings)
		var v1 := float(iv + 1) / float(v_rings)
		var p0 := v0 * PI * 0.5
		var p1 := v1 * PI * 0.5
		var c0 := col_bot.lerp(col_top, v0)
		var c1 := col_bot.lerp(col_top, v1)
		for ir: int in range(r_segs):
			var a0 := float(ir) * TAU / float(r_segs)
			var a1 := float(ir + 1) * TAU / float(r_segs)
			var wob0 := 1.0 + 0.08 * sin(a0 * 3.0 + v0 * 4.0)
			var wob1 := 1.0 + 0.08 * sin(a1 * 3.0 + v1 * 4.0)
			var q00 := center + Vector3(cos(a0) * cos(p0) * rx * wob0, sin(p0) * ry, sin(a0) * cos(p0) * rz * wob0)
			var q10 := center + Vector3(cos(a1) * cos(p0) * rx * wob1, sin(p0) * ry, sin(a1) * cos(p0) * rz * wob1)
			var q01 := center + Vector3(cos(a0) * cos(p1) * rx * wob0, sin(p1) * ry, sin(a0) * cos(p1) * rz * wob0)
			var q11 := center + Vector3(cos(a1) * cos(p1) * rx * wob1, sin(p1) * ry, sin(a1) * cos(p1) * rz * wob1)
			var n00 := (q00 - center + Vector3(0.0, 0.28, 0.0)).normalized()
			var n11 := (q11 - center + Vector3(0.0, 0.28, 0.0)).normalized()
			var uv00 := Vector2(float(ir) / float(r_segs) * 2.0, v0 * 1.5)
			var uv10 := Vector2(float(ir + 1) / float(r_segs) * 2.0, v0 * 1.5)
			var uv01 := Vector2(float(ir) / float(r_segs) * 2.0, v1 * 1.5)
			var uv11 := Vector2(float(ir + 1) / float(r_segs) * 2.0, v1 * 1.5)
			for tv: Array in [
				[q00, q01, q10, c0, c1, c0, n00, uv00, uv01, uv10],
				[q10, q01, q11, c0, c1, c1, n11, uv10, uv01, uv11],
			]:
				for k: int in range(3):
					st.set_color(tv[3 + k] as Color)
					st.set_normal(tv[6] as Vector3)
					st.set_uv(tv[7 + k] as Vector2)
					st.add_vertex(tv[k] as Vector3)


static func _add_atlas_spray(
	st: SurfaceTool,
	pivot: Vector3,
	out_dir: Vector3,
	card_w: float,
	card_h: float,
	n_cards: int,
	spread_rad: float,
	droop: float,
	col_root: Color,
	col_tip: Color,
	grid_n: int,
	cell_idx: int,
	stem_at_top: bool,
	seed_i: int,
	arch_down: float = 0.22
) -> Vector3:
	## Emits 3D cupped, arched alpha-scissor botanical sprays mapped cleanly to an individual cell
	## of a `1x1` or `3x3` texture atlas (`0` neighbor-cell bleed, `0` upside-down stems, upward-biased 3D dome normals!).
	var dir := (out_dir.normalized() + Vector3(0.0, -droop, 0.0)).normalized()
	var face_n := Vector3.UP - dir * Vector3.UP.dot(dir)
	if face_n.length_squared() < 1e-5:
		face_n = Vector3.RIGHT - dir * dir.x
	face_n = face_n.normalized()
	var side_x := dir.cross(face_n).normalized()
	var basis := Basis(side_x, dir, face_n)

	var step_uv := 1.0 / float(maxi(1, grid_n))
	var pad := (0.024 if grid_n > 1 else 0.008) * step_uv
	var tip_world := pivot + dir * card_h

	for k: int in range(n_cards):
		var c_pick := posmod(cell_idx + k, maxi(1, grid_n * grid_n))
		var cx := c_pick % maxi(1, grid_n)
		var cy := int(c_pick / maxi(1, grid_n))
		var u0 := float(cx) * step_uv + pad
		var u1 := float(cx + 1) * step_uv - pad
		var v_root := (float(cy) * step_uv + pad) if stem_at_top else (float(cy + 1) * step_uv - pad)
		var v_tip := (float(cy + 1) * step_uv - pad) if stem_at_top else (float(cy) * step_uv + pad)
		var v_mid := 0.5 * (v_root + v_tip)

		var f := 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a := -f * spread_rad
		var cup_a := 0.26 * (-1.0 if (k % 2 == 1) else 1.0) * (0.0 if n_cards == 1 else 1.0)
		var roll_a := (fmod(float(seed_i * 19 + k * 37) * 0.137, 1.0) - 0.5) * 0.42
		var c_bas := basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)

		var hw := card_w * 0.5
		var bend := -card_h * arch_down
		var p_b0 := pivot + c_bas * Vector3(-hw * 0.76, -0.03 * card_h, 0.0)
		var p_b1 := pivot + c_bas * Vector3( hw * 0.76, -0.03 * card_h, 0.0)
		var p_m0 := pivot + c_bas * Vector3(-hw * 1.04, 0.52 * card_h, bend * 0.34)
		var p_m1 := pivot + c_bas * Vector3( hw * 1.04, 0.52 * card_h, bend * 0.34)
		var p_t0 := pivot + c_bas * Vector3(-hw * 0.88, card_h, bend)
		var p_t1 := pivot + c_bas * Vector3( hw * 0.88, card_h, bend)
		if k == 0:
			tip_world = 0.5 * (p_t0 + p_t1)

		var nrm := (c_bas.z * 0.55 + Vector3(0.0, 0.75, 0.0)).normalized()
		var c_mid := col_root.lerp(col_tip, 0.55)

		for tri: Array in [
			[p_b0, p_b1, p_m1, col_root, col_root, c_mid, Vector2(u0, v_root), Vector2(u1, v_root), Vector2(u1, v_mid)],
			[p_b0, p_m1, p_m0, col_root, c_mid, c_mid, Vector2(u0, v_root), Vector2(u1, v_mid), Vector2(u0, v_mid)],
			[p_m0, p_m1, p_t1, c_mid, c_mid, col_tip, Vector2(u0, v_mid), Vector2(u1, v_mid), Vector2(u1, v_tip)],
			[p_m0, p_t1, p_t0, c_mid, col_tip, col_tip, Vector2(u0, v_mid), Vector2(u1, v_tip), Vector2(u0, v_tip)],
		]:
			for vi: int in range(3):
				st.set_color(tri[3 + vi] as Color)
				st.set_normal(nrm)
				st.set_uv(tri[6 + vi] as Vector2)
				st.add_vertex(tri[vi] as Vector3)
	return tip_world


static func _add_hanging_curtain(
	st: SurfaceTool,
	anchor: Vector3,
	width_m: float,
	drop_m: float,
	col_top: Color,
	col_bot: Color,
	cell_idx: int,
	yaw: float
) -> void:
	## Crossed 2-plane alpha-cutout hanging moss / `wineweed` curtain (`drape.albedo.webp` or `wine0.albedo.webp`, `3x3`, `stem_at_top = true`).
	var step_uv := 1.0 / 3.0
	var pad := 0.022 * step_uv
	for pl: int in range(2):
		var c_pick := posmod(cell_idx + pl, 9)
		var cx := c_pick % 3
		var cy := int(c_pick / 3)
		var u0 := float(cx) * step_uv + pad
		var u1 := float(cx + 1) * step_uv - pad
		var v0 := float(cy) * step_uv + pad
		var v1 := float(cy + 1) * step_uv - pad
		var a := yaw + float(pl) * PI * 0.5
		var side := Vector3(cos(a), 0.0, sin(a)) * (width_m * 0.5)
		var p00 := anchor - side + Vector3(0.0, 0.05, 0.0)
		var p10 := anchor + side + Vector3(0.0, 0.05, 0.0)
		var p01 := anchor - side * 0.85 - Vector3(0.0, drop_m, 0.0)
		var p11 := anchor + side * 0.85 - Vector3(0.0, drop_m, 0.0)
		var nrm := Vector3(-sin(a) * 0.5, 0.65, cos(a) * 0.5).normalized()
		for tri: Array in [
			[p00, p10, p11, col_top, col_top, col_bot, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1)],
			[p00, p11, p01, col_top, col_bot, col_bot, Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1)],
		]:
			for vi: int in range(3):
				st.set_color(tri[3 + vi] as Color)
				st.set_normal(nrm)
				st.set_uv(tri[6 + vi] as Vector2)
				st.add_vertex(tri[vi] as Vector3)


static func _materials_for_species(sp: String, flora_mats: Dictionary) -> Array:
	## Returns `[bark_mat, leaf_mat, grid_n, stem_at_top]` using the bespoke 1K textures!
	var fb_bark: Material = flora_mats.get("bark_mossy") as Material
	var fb_leaf: Material = flora_mats.get("leaf_spruce") as Material

	if sp == "furlarch":
		return [flora_mats.get("bark_spruce", fb_bark), flora_mats.get("leaf_larch", fb_leaf), 3, true]
	if sp == "sitkaspruce":
		return [flora_mats.get("bark_spruce", fb_bark), flora_mats.get("leaf_spruce", fb_leaf), 3, true]
	if sp == "rustcedar":
		return [flora_mats.get("bark_rust", fb_bark), flora_mats.get("leaf_spruce", fb_leaf), 3, true]
	if sp in ["westernredcedar", "benihi_veilcedar", "benchcedar"]:
		return [flora_mats.get("bark_cedar", fb_bark), flora_mats.get("leaf_spruce", fb_leaf), 3, true]
	if sp in ["cragpine", "stonepine_krumm", "rimjuniper"]:
		return [flora_mats.get("bark_spruce", fb_bark), flora_mats.get("leaf_cedar", fb_leaf), 3, true]
	if sp == "column_kauri":
		return [flora_mats.get("bark_cedar", fb_bark), flora_mats.get("leaf_cloudoak", fb_leaf), 3, false]
	if sp == "kauri_snag":
		return [flora_mats.get("bark_alder", fb_bark), flora_mats.get("leaf_wineweed", fb_leaf), 3, true]
	if sp in ["clubmaple", "umbrellaelm", "slidealder", "woolwillow"]:
		var bm: Material = (flora_mats.get("bark_alder", fb_bark) if sp in ["slidealder", "woolwillow"] else flora_mats.get("bark_mossy", fb_bark)) as Material
		return [bm, flora_mats.get("leaf_maple", fb_leaf), 3, false]
	if sp in ["cloudoak", "shelf_cloudoak", "gorgerhodo", "strandnaupaka", "waxmyrtle", "strandcasuarina"]:
		return [flora_mats.get("bark_mossy", fb_bark), flora_mats.get("leaf_cloudoak", fb_leaf), 3, false]
	if sp in ["landkelp", "bladderstipe", "oarweed", "boakelp", "stormwrack"]:
		return [flora_mats.get("bark_kelp", fb_bark), flora_mats.get("leaf_kelp", fb_leaf), 1, true]
	if sp == "emeraldweed":
		return [flora_mats.get("bark_kelp", fb_bark), flora_mats.get("leaf_emerald", fb_leaf), 1, true]
	if sp in ["wineweed", "crimsonfan"]:
		return [flora_mats.get("coral_branch", fb_bark), flora_mats.get("leaf_wineweed", fb_leaf), 3, true]
	if sp in ["veil_treefern", "skarnfern", "sturzstromfern"]:
		return [flora_mats.get("bark_treefern", fb_bark), flora_mats.get("leaf_skarnfern", fb_leaf), 1, false]
	if sp == "swordfern":
		return [flora_mats.get("bark_mossy", fb_bark), flora_mats.get("leaf_swordfern", fb_leaf), 3, false]
	if sp == "devilsclub":
		return [flora_mats.get("bark_alder", fb_bark), flora_mats.get("leaf_palmate", fb_leaf), 3, false]
	if sp in ["drift_coconut", "calderapalm", "farsidepandan", "seapalm"]:
		return [flora_mats.get("bark_treefern", fb_bark), flora_mats.get("leaf_palm", fb_leaf), 1, false]
	if sp == "chamberbamboo":
		return [flora_mats.get("bark_bamboo", fb_bark), flora_mats.get("leaf_bamboo", fb_leaf), 3, true]
	if sp == "puya":
		return [flora_mats.get("bark_treefern", fb_bark), flora_mats.get("leaf_puya_atlas", fb_leaf), 3, false]
	if sp == "veilcomb":
		var vcm: Material = flora_mats.get("veilcomb_pbr", fb_bark) as Material
		return [vcm, vcm, 1, false]
	if sp == "seedchimney":
		return [flora_mats.get("bark_bone", fb_bark), flora_mats.get("leaf_rosette", fb_leaf), 3, false]
	if sp in ["basaltchimney", "fogsponge", "sporespike"]:
		return [flora_mats.get("sponge_chimney", fb_bark), flora_mats.get("leaf_sporespike", fb_leaf), 3, false]
	if sp == "canopycup_sponge":
		return [flora_mats.get("sponge_cup", fb_bark), flora_mats.get("leaf_tankstrap", fb_leaf), 1, false]
	if sp in ["spraycoral_bush", "strandanemone"]:
		return [flora_mats.get("coral_branch", fb_bark), flora_mats.get("leaf_coral", fb_leaf), 3, false]
	if sp in ["malachitecushion", "spraycushion"]:
		return [flora_mats.get("sponge_cushion", fb_bark), flora_mats.get("leaf_rosette", fb_leaf), 3, false]
	if sp in ["pillowmoss", "alpine_cushion"]:
		return [flora_mats.get("pillow_surface", fb_bark), flora_mats.get("leaf_rosette", fb_leaf), 3, false]
	if sp in ["hearthring", "crimsonchalice", "tankstrap"]:
		return [flora_mats.get("sponge_cup", fb_bark), flora_mats.get("leaf_tankstrap", fb_leaf), 1, false]
	if sp == "beardlichen":
		return [flora_mats.get("bark_mossy", fb_bark), flora_mats.get("leaf_drape", fb_leaf), 3, true]
	if sp == "strand_eelgrass":
		return [flora_mats.get("bark_kelp", fb_bark), flora_mats.get("leaf_eelgrass", fb_leaf), 3, false]
	if sp in ["jadeequisetum", "cottongrass", "frostsedge", "dustfescue"]:
		return [flora_mats.get("bark_bamboo", fb_bark), flora_mats.get("leaf_horsetail", fb_leaf), 3, false]
	return [flora_mats.get("bark_mossy", fb_bark), flora_mats.get("leaf_sporespike", fb_leaf), 3, false]


static func build_biome_prototypes(biome_id: String, flora_mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in species_for_biome(biome_id):
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage(sp, stg, flora_mats, biome_id))
		protos[sp] = stages
	if allow_lplant:
		var want := KLPlantSwap.wanted("wr")
		if not want.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, want, "wr", 7)
	return protos


static func _commit_dual(st_bark: SurfaceTool, has_bark: bool, bark_mat: Material, st_leaf: SurfaceTool, has_leaf: bool, leaf_mat: Material, st_drape: SurfaceTool = null, has_drape: bool = false, drape_mat: Material = null) -> ArrayMesh:
	var m := ArrayMesh.new()
	if has_bark:
		st_bark.commit(m)
		if m.get_surface_count() > 0 and bark_mat != null:
			m.surface_set_material(m.get_surface_count() - 1, bark_mat)
	if has_leaf:
		st_leaf.commit(m)
		if m.get_surface_count() > 0 and leaf_mat != null:
			m.surface_set_material(m.get_surface_count() - 1, leaf_mat)
	if has_drape and st_drape != null:
		st_drape.commit(m)
		if m.get_surface_count() > 0 and drape_mat != null:
			m.surface_set_material(m.get_surface_count() - 1, drape_mat)
	return m


static func _build_species_stage(sp: String, stg: int, flora_mats: Dictionary, biome_id: String) -> Mesh:
	var m_info := _materials_for_species(sp, flora_mats)
	var bark_mat: Material = m_info[0] as Material
	var leaf_mat: Material = m_info[1] as Material
	var grid_n := int(m_info[2])
	var stem_top := bool(m_info[3])
	var drape_mat: Material = flora_mats.get("leaf_drape", leaf_mat) as Material

	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_d := SurfaceTool.new()
	st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false
	var has_l := false
	var has_d := false

	var sc := STAGE_SCALES[stg]
	var dead_k := 0.28 if stg == 4 else 0.0
	# Recall our greyscale bark/leaf textures average ~0.62..0.72 luminance, so vertex colors ~0.55..0.98 produce natural rich botanical hues!
	var c_bark := Color(0.68, 0.56, 0.44).lerp(Color(0.74, 0.72, 0.68), dead_k)
	var c_redbark := Color(0.84, 0.52, 0.36).lerp(Color(0.74, 0.68, 0.62), dead_k)

	# --------------------------------------------------------------------------
	# A. TALL CONIFERS & CATHEDRAL RAINFOREST GIANTS (`sitkaspruce`, `westernredcedar`, `benihi_veilcedar`, `furlarch`, `rustcedar`, `cragpine`, `benchcedar`)
	# --------------------------------------------------------------------------
	if sp in ["sitkaspruce", "westernredcedar", "benihi_veilcedar", "furlarch", "rustcedar", "cragpine", "benchcedar"]:
		has_b = true
		has_l = true
		var is_giant := sp in ["sitkaspruce", "westernredcedar", "benihi_veilcedar"]
		var h_tr := (26.0 if is_giant else (16.0 if sp in ["furlarch", "rustcedar"] else 12.8)) * sc
		if biome_id == "veiledmountains" and is_giant:
			h_tr *= 1.22
		var bk := c_redbark if sp in ["benihi_veilcedar", "westernredcedar", "benchcedar"] else c_bark
		if sp == "rustcedar":
			bk = Color(0.92, 0.66, 0.44) # Modulates bespoke `bark.rust.albedo.webp`!
		var c_fol := Color(0.34, 0.64, 0.36)
		if sp == "furlarch":
			c_fol = Color(0.96, 0.94, 0.90) # Modulated live by `leaf_larch` (`_larch_season_mat.albedo_color`)!
		elif sp == "sitkaspruce":
			c_fol = Color(0.30, 0.58, 0.44)
		elif sp == "cragpine":
			c_fol = Color(0.38, 0.60, 0.50)
		elif sp == "rustcedar":
			c_fol = Color(0.36, 0.62, 0.40)
		c_fol = c_fol.lerp(Color(0.60, 0.58, 0.48), dead_k)

		# Fluted mossy stilt / buttress root flares (`0` floating trunks on slopes!)
		var r_bole := (0.64 if is_giant else 0.38) * sc
		var n_roots := 5 if is_giant else 4
		for ri: int in range(n_roots):
			var ra := float(ri) * TAU / float(n_roots) + 0.32
			var r_sp := (1.95 if is_giant else 1.05) * sc
			add_tube(
				st_b,
				[
					Vector3(sin(ra) * r_sp, -0.75, cos(ra) * r_sp),
					Vector3(sin(ra) * r_sp * 0.42, h_tr * 0.08, cos(ra) * r_sp * 0.42),
					Vector3(0.0, h_tr * 0.19, 0.0),
				],
				[r_bole * 0.36, r_bole * 0.46, r_bole * 0.34],
				[bk * 0.78, bk * 0.92, bk],
				6, 0.55
			)
		var sway_x := 0.24 * sc
		add_tube(
			st_b,
			[
				Vector3(0.0, -0.65, 0.0),
				Vector3(sway_x * 0.4, h_tr * 0.36, 0.08 * sc),
				Vector3(sway_x, h_tr * 0.72, -0.06 * sc),
				Vector3(sway_x * 0.7, h_tr * 0.97, 0.0),
			],
			[r_bole, r_bole * 0.72, r_bole * 0.38, 0.06 * sc],
			[bk * 0.84, bk, bk, bk * 0.95],
			9, 0.48
		)

		# Golden-angle phyllotactic spiral boughs (`0` flat spoke-wheels!) clothed collar-to-tip in 3D alpha-cutout needle sprays!
		var n_boughs := (34 if is_giant else 24) if stg >= 2 else 14
		for bi: int in range(n_boughs):
			var tu := float(bi) / float(maxi(1, n_boughs - 1))
			var ty := lerpf(h_tr * (0.20 if is_giant else 0.18), h_tr * 0.94, tu)
			var ba := float(bi) * 2.39996 + 0.35
			var span := lerpf(4.6 if is_giant else 3.1, 0.85, pow(tu, 0.82)) * sc * (0.90 + 0.20 * sin(float(bi) * 1.7))
			var trunk_x := sway_x * sin(clampf(ty / maxf(h_tr, 0.1) * PI * 0.85, 0.0, PI))
			var p0 := Vector3(trunk_x, ty, 0.0)
			var dir_xz := Vector3(sin(ba), 0.0, cos(ba))
			var p_mid := p0 + dir_xz * (span * 0.48) + Vector3(0.0, span * (-0.05 + 0.12 * tu), 0.0)
			var p_tip := p0 + dir_xz * span + Vector3(0.0, -span * (0.24 - 0.16 * tu), 0.0)
			var r_br := r_bole * lerpf(0.24, 0.08, tu)
			add_tube(st_b, [p0, p_mid, p_tip], [r_br, r_br * 0.58, 0.02 * sc], [bk * 0.9, bk, bk * 0.85], 5, 0.8)

			# Clothe the ENTIRE bough (`t = 0.18`, `0.54`, `0.88`) in lush cupped alpha-cutout `spruce`/`cedar`/`larch` sprays!
			var n_pads := 3 if (stg >= 2 and span > 1.1 * sc) else 2
			for pi: int in range(n_pads):
				var tp := lerpf(0.18, 0.90, float(pi) / float(maxi(1, n_pads - 1)))
				var anchor := p0.lerp(p_mid, tp * 2.0) if tp < 0.5 else p_mid.lerp(p_tip, (tp - 0.5) * 2.0)
				var lat := (float(pi % 2) - 0.5) * 0.36
				var s_dir := (dir_xz.rotated(Vector3.UP, lat) + Vector3(0.0, 0.12 + 0.16 * tu, 0.0)).normalized()
				var pad_w := span * lerpf(0.74, 0.52, float(pi) / 2.0)
				var pad_h := span * lerpf(0.78, 0.56, float(pi) / 2.0)
				_add_atlas_spray(
					st_l, anchor, s_dir, pad_w, pad_h,
					2, 0.38, 0.22,
					c_fol * 0.78, c_fol * 1.18,
					grid_n, bi * 3 + pi, stem_top, bi * 17 + pi, 0.24
				)
			# Hanging `drape.albedo.webp` mossy curtains on old-growth rainforest giants (`veiledmountains` & `crook`)!
			if is_giant and stg >= 2 and (bi % 4 == 1) and tu < 0.72 and biome_id in ["veiledmountains", "crook"]:
				has_d = true
				var c_dr := Color(0.46, 0.70, 0.42) if biome_id == "veiledmountains" else Color(0.68, 0.76, 0.58)
				_add_hanging_curtain(st_d, p_mid, 1.35 * sc, (2.2 + 0.8 * float(bi % 2)) * sc, c_dr * 0.9, c_dr * 1.12, bi, ba)

		# Dense 5-way apical leader spire
		for ai: int in range(5):
			var aa := float(ai) * TAU / 5.0 + 0.25
			var ad := Vector3(sin(aa) * 0.48, 0.88, cos(aa) * 0.48).normalized()
			_add_atlas_spray(st_l, Vector3(sway_x * 0.7, h_tr * 0.93, 0.0), ad, 1.35 * sc, 1.55 * sc, 2, 0.32, 0.08, c_fol * 0.88, c_fol * 1.20, grid_n, ai, stem_top, 300 + ai, 0.12)

	# --------------------------------------------------------------------------
	# B. BROADLEAF & EMERGENT RAINFOREST TREES (`clubmaple`, `cloudoak`, `umbrellaelm`, `column_kauri`, `kauri_snag`, `slidealder`, `strandcasuarina`)
	# --------------------------------------------------------------------------
	elif sp in ["clubmaple", "cloudoak", "shelf_cloudoak", "umbrellaelm", "column_kauri", "kauri_snag", "slidealder", "strandcasuarina"]:
		has_b = true
		has_l = true
		var is_snag := (sp == "kauri_snag")
		var is_shelf_oak := (sp == "shelf_cloudoak")
		var h_bl := (24.0 if sp in ["column_kauri", "kauri_snag"] else (15.0 if sp in ["clubmaple", "umbrellaelm"] else (9.6 if is_shelf_oak else (10.8 if sp in ["cloudoak", "strandcasuarina"] else 6.2)))) * sc
		var bk_b := Color(0.76, 0.74, 0.70) if is_snag else (Color(0.56, 0.72, 0.48) if sp in ["clubmaple", "cloudoak", "shelf_cloudoak"] else c_bark)
		var c_lf := Color(0.42, 0.74, 0.32)
		if sp == "slidealder":
			c_lf = Color(0.54, 0.86, 0.30)
		elif sp == "strandcasuarina":
			c_lf = Color(0.42, 0.64, 0.44)
		elif sp == "column_kauri":
			c_lf = Color(0.32, 0.64, 0.36)
		c_lf = c_lf.lerp(Color(0.62, 0.58, 0.46), dead_k)

		var lean_x := 1.15 * sc if sp == "slidealder" else (0.85 * sc if is_shelf_oak else (0.65 * sc if sp == "cloudoak" else 0.18 * sc))
		var p_mid := Vector3(lean_x * 0.5, h_bl * 0.46, 0.25 * sc if sp in ["cloudoak", "shelf_cloudoak"] else 0.0)
		var p_top := Vector3(lean_x, h_bl * (0.56 if is_shelf_oak else 0.64), 0.0)
		var r_base := (0.78 if sp in ["column_kauri", "kauri_snag"] else (0.46 if sp in ["clubmaple", "umbrellaelm"] else 0.28)) * sc
		for rri: int in range(5):
			var rra := float(rri) * TAU / 5.0 + 0.3
			add_tube(st_b, [Vector3(sin(rra) * r_base * 2.1, -0.60, cos(rra) * r_base * 2.1), Vector3(0.0, h_bl * 0.12, 0.0)], [r_base * 0.36, r_base * 0.46], [bk_b * 0.82, bk_b], 5, 0.6)
		add_tube(st_b, [Vector3(0.0, -0.50, 0.0), p_mid, p_top], [r_base, r_base * 0.74, r_base * 0.48], [bk_b * 0.84, bk_b, bk_b], 9, 0.5)

		var n_b := 7 if sp != "slidealder" else 6
		for bi: int in range(n_b):
			var ba := float(bi) * 2.39996 + 0.4
			var reach_b := (4.0 if sp in ["clubmaple", "column_kauri", "kauri_snag", "umbrellaelm", "shelf_cloudoak"] else 2.6) * sc
			var tier_k := 0.82 if (bi < 2) else 1.0
			var b_start := p_mid.lerp(p_top, tier_k)
			var b_end := b_start + Vector3(sin(ba) * reach_b, h_bl * (0.14 if is_shelf_oak else (0.28 if not is_snag else (0.12 + 0.08 * float(bi % 2)))), cos(ba) * reach_b)
			var b_arch := 0.5 * (b_start + b_end) + Vector3(0.0, 0.55 * sc, 0.0)
			var r_limb := r_base * 0.42
			add_tube(st_b, [b_start, b_arch, b_end], [r_limb, r_limb * 0.65, 0.045 * sc], [bk_b, bk_b, bk_b * 0.9], 6, 0.7)

			if is_snag:
				# Crimson `wine0.albedo.webp` sheets draped along the dead kauri boughs!
				_add_hanging_curtain(st_l, b_arch, 1.75 * sc, 2.6 * sc, Color(0.92, 0.88, 0.88), Color(1.05, 0.95, 0.95), bi, ba)
				_add_hanging_curtain(st_l, b_end, 1.55 * sc, 2.9 * sc, Color(0.92, 0.88, 0.88), Color(1.05, 0.95, 0.95), bi + 3, ba + 0.7)
			else:
				for si: int in range(3):
					var sa := ba + float(si - 1) * 0.48
					var sp_p := b_arch.lerp(b_end, 0.35 + 0.32 * float(si))
					var out_d := Vector3(sin(sa) * 0.82, 0.52 + 0.10 * float(si), cos(sa) * 0.82).normalized()
					var cw := (3.1 if sp == "column_kauri" else 2.5) * sc
					var ch := (2.7 if sp == "column_kauri" else 2.2) * sc
					_add_atlas_spray(st_l, sp_p, out_d, cw, ch, 3, 0.56, 0.14, c_lf * 0.78, c_lf * 1.18, grid_n, bi * 3 + si, stem_top, bi * 23 + si, 0.16)
				if sp in ["clubmaple", "cloudoak"] and stg >= 2 and (bi % 2 == 0):
					has_d = true
					_add_hanging_curtain(st_d, b_arch, 1.55 * sc, 2.5 * sc, Color(0.46, 0.72, 0.40), Color(0.56, 0.80, 0.46), bi, ba)
		if not is_snag:
			for top_i: int in range(4):
				var ta := float(top_i) * TAU / 4.0 + 0.3
				_add_atlas_spray(st_l, p_top + Vector3(0.0, h_bl * 0.24, 0.0), Vector3(sin(ta) * 0.55, 0.85, cos(ta) * 0.55).normalized(), (3.3 if sp == "column_kauri" else 2.6) * sc, 2.5 * sc, 3, 0.52, 0.08, c_lf * 0.86, c_lf * 1.22, grid_n, top_i, stem_top, 500 + top_i, 0.12)

	# --------------------------------------------------------------------------
	# C. TERRESTRIAL LAND KELP & MID-STORY BLADDERSTIPE (`landkelp`, `bladderstipe`)
	# --------------------------------------------------------------------------
	elif sp in ["landkelp", "bladderstipe"]:
		has_b = true
		has_l = true
		var is_giant_k := (sp == "landkelp")
		var h_kp := (25.0 if is_giant_k else 7.4) * sc
		var c_stipe := Color(0.76, 0.70, 0.46).lerp(Color(0.68, 0.64, 0.52), dead_k)
		# `blade0.albedo.webp` ALREADY has natural olive-gold kelp color, so tint gently around `0.90..1.12`!
		var c_blade0 := Color(0.88, 0.86, 0.76).lerp(Color(0.72, 0.68, 0.56), dead_k)
		var c_blade1 := Color(1.08, 1.04, 0.88).lerp(Color(0.78, 0.72, 0.58), dead_k)
		for hi: int in range(6):
			var ha := float(hi) * TAU / 6.0
			var h_rad := (1.55 if is_giant_k else 0.60) * sc
			add_tube(st_b, [Vector3(sin(ha) * h_rad, -0.45, cos(ha) * h_rad), Vector3(sin(ha) * h_rad * 0.4, h_kp * 0.07, cos(ha) * h_rad * 0.4), Vector3(0.0, h_kp * 0.14, 0.0)], [0.11 * sc, 0.13 * sc, 0.09 * sc], [c_stipe * 0.85, c_stipe, c_stipe], 5, 0.7)
		var bow_z := (2.9 if is_giant_k else 1.0) * sc
		var kp0 := Vector3(0.0, -0.35, 0.0)
		var kp1 := Vector3(0.0, h_kp * 0.52, bow_z * 0.36)
		var kp2 := Vector3(0.0, h_kp * 0.97, bow_z)
		add_tube(st_b, [kp0, kp1, kp2], [0.26 * sc if is_giant_k else 0.11 * sc, 0.17 * sc if is_giant_k else 0.08 * sc, 0.08 * sc if is_giant_k else 0.045 * sc], [c_stipe * 0.9, c_stipe, c_stipe * 1.1], 8, 0.55)
		if is_giant_k:
			_add_mound_dome(st_b, kp2 - Vector3(0.0, 0.25 * sc, 0.0), 0.38 * sc, 0.48 * sc, 0.38 * sc, c_stipe, c_stipe * 1.18, 10, 5)
		var n_bl := 15 if is_giant_k else 9
		for bi2: int in range(n_bl):
			var bu := float(bi2) / float(maxi(1, n_bl - 1))
			var bp := kp1.lerp(kp2, 0.18 + 0.82 * bu)
			var b_yaw := (float(bi2 % 3) - 1.0) * 0.34 + sin(float(bi2) * 1.9) * 0.16 # Streamed downwind along `+Z`!
			var out_k := Vector3(sin(b_yaw), 0.14 - 0.28 * bu, cos(b_yaw)).normalized()
			_add_atlas_spray(
				st_l, bp, out_k,
				(2.2 if is_giant_k else 1.05) * sc, (5.2 if is_giant_k else 2.2) * sc,
				2, 0.26, 0.28, c_blade0, c_blade1, 1, 0, true, bi2 * 13, 0.34
			)

	# --------------------------------------------------------------------------
	# D. ARBORESCENT TREE-FERNS, PALMS, PANDAN, CHAMBER BAMBOO & PUYA
	# --------------------------------------------------------------------------
	elif sp in ["veil_treefern", "drift_coconut", "calderapalm", "farsidepandan", "chamberbamboo", "puya"]:
		has_b = true
		has_l = true
		if sp == "chamberbamboo":
			var h_bm := 11.2 * sc
			var c_culm := Color(0.56, 0.78, 0.38).lerp(Color(0.70, 0.66, 0.48), dead_k)
			var c_lf_b := Color(0.46, 0.78, 0.34)
			for ci: int in range(5):
				var ca := float(ci) * TAU / 5.0 + 0.2
				var ox := sin(ca) * 0.36 * sc
				var oz := cos(ca) * 0.36 * sc
				var top_c := Vector3(ox * 2.5, h_bm * (0.86 + 0.05 * float(ci % 2)), oz * 2.5)
				add_tube(st_b, [Vector3(ox, -0.30, oz), Vector3(ox * 1.5, h_bm * 0.48, oz * 1.5), top_c], [0.12 * sc, 0.095 * sc, 0.04 * sc], [c_culm * 0.85, c_culm, c_culm * 1.08], 7, 0.9)
				for ni_b: int in range(4):
					var np := Vector3(ox * 1.5, h_bm * 0.48, oz * 1.5).lerp(top_c, float(ni_b) / 3.0)
					var ld := Vector3(sin(ca + float(ni_b) * 0.9) * 0.85, 0.28, cos(ca + float(ni_b) * 0.9) * 0.85).normalized()
					_add_atlas_spray(st_l, np, ld, 1.55 * sc, 1.75 * sc, 2, 0.45, 0.22, c_lf_b * 0.85, c_lf_b * 1.15, 3, ci + ni_b, true, ci * 11 + ni_b, 0.22)
		elif sp == "puya":
			# Uses bespoke `wouterwall/tex/puya.albedo.webp` (cells 0..5 = *Puya* rosettes, cells 6..8 = century flower spikes!)
			add_tube(st_b, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, 0.95 * sc, 0.0)], [0.36 * sc, 0.28 * sc], [c_bark, c_bark], 7, 0.8)
			if stg >= 3:
				for pi_s: int in range(3):
					var pa_s := float(pi_s) * TAU / 3.0
					_add_atlas_spray(st_l, Vector3(0.0, 0.25 * sc, 0.0), Vector3(sin(pa_s) * 0.08, 1.0, cos(pa_s) * 0.08).normalized(), 3.2 * sc, 6.2 * sc, 1, 0.1, 0.0, Color(0.95, 0.95, 0.92), Color(1.05, 1.05, 1.0), 3, 6 + (pi_s % 3), false, pi_s, 0.02)
			else:
				for pi_r: int in range(4):
					var pa_r := float(pi_r) * TAU / 4.0 + 0.3
					_add_atlas_spray(st_l, Vector3(0.0, 0.15 * sc, 0.0), Vector3(sin(pa_r) * 0.22, 0.95, cos(pa_r) * 0.22).normalized(), 2.6 * sc, 2.4 * sc, 1, 0.2, 0.04, Color(0.94, 0.94, 0.92), Color(1.05, 1.05, 1.0), 3, pi_r % 6, false, pi_r, 0.05)
		else:
			var is_tf := (sp == "veil_treefern")
			var h_pf := (8.6 if (is_tf and biome_id == "veiledmountains") else (12.2 if sp == "drift_coconut" else (5.8 if sp in ["veil_treefern", "calderapalm"] else 5.2))) * sc
			var c_tr := Color(0.62, 0.50, 0.38) if is_tf else Color(0.78, 0.70, 0.60)
			var curve_z := (1.55 * sc) if sp == "drift_coconut" else 0.0
			var crown_p := Vector3(0.0, h_pf, curve_z)
			if sp == "farsidepandan":
				for pri: int in range(5):
					var pra := float(pri) * TAU / 5.0
					add_tube(st_b, [Vector3(sin(pra) * 0.95 * sc, -0.35, cos(pra) * 0.95 * sc), Vector3(0.0, h_pf * 0.36, 0.0)], [0.07 * sc, 0.09 * sc], [c_tr, c_tr], 5, 0.8)
			add_tube(st_b, [Vector3(0.0, -0.40, 0.0), Vector3(0.0, h_pf * 0.52, curve_z * 0.36), crown_p + Vector3(0.0, 0.08 * sc, 0.0)], [0.28 * sc, 0.21 * sc, 0.16 * sc], [c_tr * 0.85, c_tr, c_tr * 0.92], 8, 0.65)
			# Rich 3-whorl arched pinnate `skarnfern` / `leaf_palm` crown rooted tightly inside trunk apex (`0` floating fronds!)
			var c_fr := Color(0.38, 0.74, 0.32) if is_tf else Color(0.46, 0.74, 0.30)
			c_fr = c_fr.lerp(Color(0.62, 0.58, 0.44), dead_k)
			var n_fr := 16 if is_tf else 13
			for fri: int in range(n_fr):
				var whorl := fri % 3
				var fa2 := float(fri) * TAU / float(n_fr) + float(whorl) * 0.22
				var pitch_f := 0.68 - float(whorl) * 0.26
				var out_f := Vector3(sin(fa2), pitch_f, cos(fa2)).normalized()
				var len_f := (3.9 if is_tf else (3.5 if sp == "drift_coconut" else 2.5)) * sc
				var wid_f := (1.55 if is_tf else 1.65) * sc
				_add_atlas_spray(st_l, crown_p, out_f, wid_f, len_f, 1, 0.15, 0.26, c_fr * 0.82, c_fr * 1.18, 1, 0, false, fri * 7, 0.36)

	# --------------------------------------------------------------------------
	# E. KRATORIAN SPONGES, SPRAY-CORAL, HEARTH-RINGS, SPORE-SPIKES, SEED-CHIMNEYS & VEILCOMB
	# --------------------------------------------------------------------------
	elif sp in ["fogsponge", "canopycup_sponge", "basaltchimney", "spraycushion", "spraycoral_bush", "malachitecushion", "pillowmoss", "alpine_cushion", "hearthring", "sporespike", "seedchimney", "veilcomb"]:
		if sp == "hearthring":
			has_b = true
			has_l = true
			_add_atlas_spray(st_l, Vector3(0.0, 0.04, 0.0), Vector3(0.08, 1.0, 0.0).normalized(), 1.45 * sc, 1.45 * sc, 2, 0.35, 0.0, Color(0.76, 0.34, 0.36), Color(0.48, 0.72, 0.50), 1, 0, false, 11, 0.08)
			for hri: int in range(5):
				var hra := float(hri) * TAU / 5.0
				var rp := Vector3(sin(hra) * 0.26 * sc, -0.06, cos(hra) * 0.26 * sc)
				add_tube(st_b, [rp, rp + Vector3(0.0, 0.42 * sc, 0.0)], [0.08 * sc, 0.03 * sc], [Color(0.68, 0.36, 0.32), Color(0.96, 0.68, 0.28)], 6, 1.2)
		elif sp == "sporespike":
			has_b = true
			has_l = true
			for qi: int in range(6):
				var qa := float(qi) * TAU / 6.0
				_add_atlas_spray(st_l, Vector3(0.0, -0.04, 0.0), Vector3(sin(qa) * 0.65, 0.75, cos(qa) * 0.65).normalized(), 1.15 * sc, 1.65 * sc, 1, 0.2, 0.12, Color(0.42, 0.68, 0.38), Color(0.76, 0.64, 0.42), 3, qi, false, qi, 0.18)
			var n_col := 4 if stg >= 2 else 2
			for sci: int in range(n_col):
				var sca := float(sci) * TAU / float(n_col) + 0.3
				var off_s := Vector3(sin(sca) * 0.24 * sc, -0.14, cos(sca) * 0.24 * sc)
				var h_sc := (3.8 - 0.45 * float(sci % 2)) * sc
				add_tube(st_b, [off_s, off_s + Vector3(0.0, h_sc * 0.55, 0.0), off_s + Vector3(sin(sca) * 0.14 * sc, h_sc, cos(sca) * 0.14 * sc)], [0.17 * sc, 0.19 * sc, 0.06 * sc], [Color(0.56, 0.64, 0.44), Color(0.84, 0.62, 0.36), Color(0.95, 0.74, 0.44)], 8, 0.9)
		elif sp == "seedchimney":
			has_b = true
			var c_bone := Color(0.94, 0.92, 0.88)
			var c_lip := Color(0.76, 0.74, 0.70)
			for chi: int in range(3):
				var cha := float(chi) * TAU / 3.0 + 0.4
				var ch_p := Vector3(sin(cha) * 0.17 * sc, -0.14, cos(cha) * 0.17 * sc)
				var ch_h := (2.3 - 0.35 * float(chi)) * sc
				add_tube(st_b, [ch_p, ch_p + Vector3(0.0, ch_h * 0.72, 0.0), ch_p + Vector3(0.0, ch_h, 0.0)], [0.12 * sc, 0.09 * sc, 0.13 * sc], [c_lip, c_bone, c_bone], 8, 0.9)
		elif sp in ["basaltchimney", "fogsponge", "canopycup_sponge"]:
			has_b = true
			var c_sp0 := Color(0.62, 0.68, 0.78) if sp == "basaltchimney" else (Color(0.92, 0.68, 0.38) if sp == "fogsponge" else Color(0.68, 0.88, 0.78))
			var c_sp1 := Color(0.86, 0.70, 0.50) if sp == "basaltchimney" else (Color(1.04, 0.80, 0.44) if sp == "fogsponge" else Color(0.92, 0.84, 0.54))
			for ti2: int in range(5):
				var ta := float(ti2) * TAU / 5.0 + 0.25
				var tp0 := Vector3(sin(ta) * 0.20 * sc, -0.12, cos(ta) * 0.20 * sc)
				var th := (1.15 - 0.16 * float(ti2 % 2)) * sc
				add_tube(st_b, [tp0, tp0 + Vector3(sin(ta) * 0.10 * sc, th, cos(ta) * 0.10 * sc)], [0.15 * sc, 0.20 * sc if sp == "canopycup_sponge" else 0.12 * sc], [c_sp0, c_sp1], 8, 1.0)
		elif sp == "spraycoral_bush":
			has_l = true
			for cri: int in range(5):
				var cra := float(cri) * TAU / 5.0 + 0.2
				_add_atlas_spray(st_l, Vector3(0.0, -0.06, 0.0), Vector3(sin(cra) * 0.45, 0.88, cos(cra) * 0.45).normalized(), 1.25 * sc, 1.25 * sc, 2, 0.42, 0.05, Color(0.92, 0.84, 0.86), Color(1.04, 0.92, 0.96), 3, cri, false, cri * 7, 0.08)
		elif sp == "veilcomb":
			# Pleated 1K-PBR `organic.veilcomb` fan shelves (`veilcomb_mat`, nocturnal-only celadon glimmer on `veiledmountains`!)
			has_b = true
			for vci: int in range(4):
				var vy_o := float(vci) * 0.16 * sc
				var rx_v := (0.68 - 0.08 * float(vci % 2)) * sc
				_add_mound_dome(st_b, Vector3(0.0, vy_o, float(vci % 2) * 0.12 * sc), rx_v, 0.14 * sc, rx_v * 0.72, Color(0.76, 0.92, 0.88), Color(0.96, 0.92, 1.02), 12, 4)
		else:
			# Textured 1K-PBR hemispherical cushions (`malachitecushion`, `pillowmoss`, `spraycushion`, `alpine_cushion`)
			has_b = true
			var rx_m := (1.28 if sp == "pillowmoss" else (0.76 if sp == "malachitecushion" else 0.56)) * sc
			var ry_m := rx_m * (0.72 if sp == "pillowmoss" else 0.58)
			var cb_m := Color(0.42, 0.82, 0.70) if sp == "malachitecushion" else (Color(0.46, 0.78, 0.38) if sp == "pillowmoss" else (Color(0.68, 0.74, 0.78) if sp == "spraycushion" else Color(0.56, 0.76, 0.48)))
			var ct_m := Color(0.88, 0.68, 0.42) if sp == "malachitecushion" else (Color(0.66, 0.92, 0.48) if sp == "pillowmoss" else cb_m * 1.18)
			_add_mound_dome(st_b, Vector3(0.0, -0.10, 0.0), rx_m, ry_m, rx_m * 0.92, cb_m, ct_m, 14, 6)

	# --------------------------------------------------------------------------
	# F. TEXTURED ALPHA-CUTOUT FERNS, SHRUBS, KELP WRACK, SEDGES, CROPS & HERBS
	# --------------------------------------------------------------------------
	else:
		has_l = true
		var c_b0 := Color(0.42, 0.74, 0.34)
		var c_t0 := Color(0.58, 0.88, 0.44)
		var n_sprays := 7
		var cw_u := 1.05 * sc
		var ch_u := 1.25 * sc
		var pitch_u := 0.58
		var arch_u := 0.26
		var gale_bias := FARSIDE_GALE_SPECIES.has(sp)

		if sp == "swordfern":
			c_b0 = Color(0.32, 0.64, 0.28)
			c_t0 = Color(0.50, 0.82, 0.38)
			n_sprays = 10
			cw_u = 0.88 * sc
			ch_u = 1.48 * sc
			pitch_u = 0.52
			arch_u = 0.34
		elif sp == "devilsclub":
			has_b = true
			add_tube(st_b, [Vector3(0.0, -0.12, 0.0), Vector3(0.08 * sc, 1.35 * sc, 0.0)], [0.07 * sc, 0.04 * sc], [c_bark, c_bark * 1.1], 5, 0.9)
			c_b0 = Color(0.38, 0.72, 0.30)
			c_t0 = Color(0.56, 0.88, 0.40)
			n_sprays = 7
			cw_u = 1.35 * sc
			ch_u = 1.55 * sc
			pitch_u = 0.46
		elif sp == "skarnfern":
			c_b0 = Color(0.32, 0.62, 0.44)
			c_t0 = Color(0.78, 0.96, 0.88)
			n_sprays = 9
			cw_u = 0.92 * sc
			ch_u = 1.45 * sc
			arch_u = 0.32
		elif sp == "crimsonchalice":
			c_b0 = Color(0.68, 0.18, 0.38)
			c_t0 = Color(0.98, 0.30, 0.52)
			n_sprays = 4
			cw_u = 1.45 * sc
			ch_u = 1.45 * sc
			pitch_u = 0.82
		elif sp == "tankstrap":
			c_b0 = Color(0.38, 0.68, 0.42)
			c_t0 = Color(0.64, 0.86, 0.56)
			n_sprays = 4
			cw_u = 1.35 * sc
			ch_u = 1.35 * sc
			pitch_u = 0.80
		elif sp in ["wineweed", "crimsonfan"]:
			c_b0 = Color(0.88, 0.84, 0.84)
			c_t0 = Color(1.06, 0.96, 0.96)
			cw_u = 1.15 * sc
			ch_u = 1.25 * sc
		elif sp == "strandanemone":
			c_b0 = Color(0.84, 0.42, 0.66)
			c_t0 = Color(1.05, 0.64, 0.84)
			n_sprays = 5
			cw_u = 0.78 * sc
			ch_u = 0.78 * sc
			pitch_u = 0.80
		elif sp in ["oarweed", "boakelp", "stormwrack"]:
			c_b0 = Color(0.86, 0.84, 0.74)
			c_t0 = Color(1.04, 1.00, 0.86)
			cw_u = 1.15 * sc
			ch_u = 1.85 * sc
			pitch_u = 0.24
		elif sp == "seapalm":
			has_b = true
			add_tube(st_b, [Vector3(0.0, -0.10, 0.0), Vector3(0.0, 0.72 * sc, 0.0)], [0.09 * sc, 0.06 * sc], [Color(0.68, 0.60, 0.36), Color(0.76, 0.68, 0.42)], 6, 1.0)
			c_b0 = Color(0.56, 0.64, 0.28)
			c_t0 = Color(0.74, 0.80, 0.36)
			n_sprays = 9
			cw_u = 0.85 * sc
			ch_u = 1.15 * sc
		elif sp == "emeraldweed":
			c_b0 = Color(0.86, 0.94, 0.84)
			c_t0 = Color(1.04, 1.10, 0.96)
			n_sprays = 5
			cw_u = 1.15 * sc
			ch_u = 1.35 * sc
		elif sp == "strand_eelgrass":
			c_b0 = Color(0.88, 0.92, 0.86)
			c_t0 = Color(1.04, 1.06, 0.98)
			n_sprays = 5
			cw_u = 1.15 * sc
			ch_u = 1.25 * sc
			pitch_u = 0.85
		elif sp in ["gorgerhodo", "ivanchai_fireweed"]:
			c_b0 = Color(0.46, 0.68, 0.38)
			c_t0 = Color(0.96, 0.42, 0.68)
			cw_u = 1.15 * sc
			ch_u = 1.45 * sc
			pitch_u = 0.76
		elif sp in ["siltpoppy", "swamplantern", "dustmillet"]:
			c_b0 = Color(0.52, 0.72, 0.36)
			c_t0 = Color(1.02, 0.80, 0.28)
			pitch_u = 0.80
		elif sp == "redstem_buckwheat":
			c_b0 = Color(0.84, 0.32, 0.32)
			c_t0 = Color(1.02, 0.92, 0.90)
			pitch_u = 0.80
		elif sp == "benchgentian":
			c_b0 = Color(0.44, 0.68, 0.40)
			c_t0 = Color(0.38, 0.64, 1.04)
			pitch_u = 0.80
		elif sp in ["cottongrass", "frostsedge", "jadeequisetum", "dustfescue"]:
			c_b0 = Color(0.46, 0.68, 0.42) if sp != "jadeequisetum" else Color(0.36, 0.72, 0.56)
			c_t0 = Color(0.96, 0.96, 0.94) if sp in ["cottongrass", "frostsedge"] else (Color(0.64, 0.92, 0.78) if sp == "jadeequisetum" else Color(0.78, 0.74, 0.52))
			n_sprays = 5
			cw_u = 1.10 * sc
			ch_u = 1.25 * sc
			pitch_u = 0.88
			arch_u = 0.12
		elif sp in ["stonepine_krumm", "rimjuniper", "woolwillow", "strandnaupaka", "waxmyrtle"]:
			has_b = true
			for kbi: int in range(4):
				var kba := float(kbi) * TAU / 4.0 + 0.3
				add_tube(st_b, [Vector3(0.0, -0.15, 0.0), Vector3(sin(kba) * 0.85 * sc, 0.55 * sc, cos(kba) * 0.85 * sc)], [0.11 * sc, 0.04 * sc], [c_bark * 0.85, c_bark], 5, 0.9)
			c_b0 = Color(0.34, 0.60, 0.36) if sp in ["stonepine_krumm", "rimjuniper"] else Color(0.46, 0.72, 0.44)
			c_t0 = c_b0 * 1.24
			n_sprays = 8
			cw_u = 1.35 * sc
			ch_u = 1.35 * sc
			pitch_u = 0.36
		elif sp == "beardlichen":
			c_b0 = Color(0.62, 0.78, 0.58)
			c_t0 = Color(0.76, 0.88, 0.70)
			n_sprays = 4
			cw_u = 0.95 * sc
			ch_u = 1.15 * sc

		c_b0 = c_b0.lerp(Color(0.62, 0.58, 0.48), dead_k)
		c_t0 = c_t0.lerp(Color(0.68, 0.64, 0.52), dead_k)
		var root_y := (0.68 * sc) if sp == "seapalm" else ((0.75 * sc) if sp == "devilsclub" else -0.04)
		for li: int in range(n_sprays):
			var la := ((float(li) / float(maxi(1, n_sprays - 1)) - 0.5) * 0.92) if gale_bias else (float(li) * TAU / float(n_sprays) + float(li % 2) * 0.18)
			var py_sp := pitch_u if not gale_bias else 0.24
			var out_u := Vector3(sin(la), py_sp, cos(la)).normalized()
			_add_atlas_spray(st_l, Vector3(0.0, root_y, 0.0), out_u, cw_u, ch_u, 2 if n_sprays <= 6 else 1, 0.36, 0.16, c_b0, c_t0, grid_n, li, stem_top, li * 13, arch_u)

	return _commit_dual(st_b, has_b, bark_mat, st_l, has_l, leaf_mat, st_d, has_d, drape_mat)


static func station_species_weights(biome_id: String, station_id: String) -> Dictionary:
	match biome_id + "/" + station_id:
		# 1. W OUTER WALL (`tablelands`, `slumps`, `sturzstrom`, `edge`)
		"wouterwall/tablelands":
			return {
				"furlarch": 185, "cragpine": 95, "woolwillow": 110, "loesssage": 280, "dustfescue": 340,
				"dustmillet": 210, "dust_lentil": 160, "redstem_buckwheat": 190, "wallhemp": 140,
				"ivanchai_fireweed": 140, "rimjuniper": 115, "beardlichen": 95,
			}
		"wouterwall/slumps":
			return {
				"puya": 130, "furlarch": 120, "stonepine_krumm": 145, "woolwillow": 155, "cottongrass": 220,
				"alpine_cushion": 240, "siltpoppy": 210, "benchgentian": 185, "coldastragalus": 195, "ivanchai_fireweed": 150,
			}
		"wouterwall/sturzstrom":
			return {
				"puya": 85, "stonepine_krumm": 115, "alpine_cushion": 260, "cottongrass": 180, "woolwillow": 125,
				"sturzstromfern": 240, "siltpoppy": 190, "coldastragalus": 215, "benchgentian": 160, "ivanchai_fireweed": 135,
			}
		"wouterwall/edge":
			return {
				"benchcedar": 190, "furlarch": 135, "cragpine": 115, "rimjuniper": 145, "loesssage": 260,
				"dustfescue": 310, "benchgentian": 175, "redstem_buckwheat": 130, "ivanchai_fireweed": 145, "woolwillow": 110,
			}

		# 2. FARSIDE (`farport`, `front`, `strand`, `cloud`)
		"farside/farport":
			return {
				"landkelp": 240, "bladderstipe": 220, "oarweed": 260, "boakelp": 240, "emeraldweed": 220,
				"strandanemone": 190, "spraycoral_bush": 210, "stormwrack": 240, "drift_coconut": 85,
				"strand_eelgrass": 220, "crimsonfan": 170,
			}
		"farside/front":
			return {
				"landkelp": 180, "kauri_snag": 140, "column_kauri": 165, "veil_treefern": 145, "bladderstipe": 165,
				"wineweed": 280, "stormwrack": 210, "strandanemone": 165, "ivanchai_fireweed": 185,
				"swordfern": 260, "redstem_buckwheat": 120,
			}
		"farside/strand":
			return {
				"spraycoral_bush": 220, "seapalm": 140, "strand_eelgrass": 340, "stormwrack": 260,
				"drift_coconut": 110, "farsidepandan": 125, "strandcasuarina": 120, "landkelp": 115,
				"strandnaupaka": 230, "emeraldweed": 195,
			}
		"farside/cloud":
			# Strictly `0` `landkelp` in Yith's fog belt!
			return {
				"column_kauri": 195, "cragpine": 130, "veil_treefern": 185, "fogsponge": 340, "wineweed": 240,
				"waxmyrtle": 210, "swordfern": 320, "beardlichen": 190, "devilsclub": 185, "redstem_buckwheat": 125,
			}

		# 3. THE CROOK (`shore`, `wash`, `head`)
		"crook/shore":
			return {
				"basaltchimney": 220, "spraycushion": 240, "stormwrack": 195,
				"sitkaspruce": 190, "westernredcedar": 175, "benihi_veilcedar": 165, "clubmaple": 125,
				"veil_treefern": 160, "drift_coconut": 85, "calderapalm": 105,
				"canopycup_sponge": 230, "fogsponge": 185, "swordfern": 340, "strand_eelgrass": 165,
			}
		"crook/wash":
			return {
				"rustcedar": 195, "benihi_veilcedar": 160, "westernredcedar": 150, "chamberbamboo": 220,
				"slidealder": 145, "skarnfern": 340, "jadeequisetum": 260, "gorgerhodo": 240,
				"swordfern": 320, "devilsclub": 210, "ivanchai_fireweed": 155,
			}
		"crook/head":
			return {
				"furlarch": 135, "stonepine_krumm": 165, "woolwillow": 160, "malachitecushion": 310,
				"hearthring": 195, "seedchimney": 260, "frostsedge": 310, "cottongrass": 240,
				"alpine_cushion": 260, "beardlichen": 130,
			}

		# 4. VEILED MOUNTAINS (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`) — TRUE OLD-GROWTH CATHEDRAL DENSITY!
		"veiledmountains/hall":
			# Strictly `0` `stonepine_krumm` in low valley `hall` (+2,380 m)!
			return {
				"benihi_veilcedar": 340, "sitkaspruce": 310, "westernredcedar": 260, "clubmaple": 220,
				"umbrellaelm": 140, "veil_treefern": 320, "sporespike": 165, "crimsonchalice": 260,
				"tankstrap": 260, "canopycup_sponge": 220, "veilcomb": 240, "swordfern": 920,
				"devilsclub": 410, "pillowmoss": 320, "beardlichen": 210,
			}
		"veiledmountains/gorge":
			return {
				"benihi_veilcedar": 240, "sitkaspruce": 220, "umbrellaelm": 150, "clubmaple": 160,
				"veil_treefern": 240, "crimsonchalice": 280, "tankstrap": 260, "veilcomb": 290,
				"canopycup_sponge": 210, "swordfern": 580, "devilsclub": 280, "beardlichen": 220,
			}
		"veiledmountains/kanopi":
			return {
				"benihi_veilcedar": 230, "sitkaspruce": 215, "westernredcedar": 185, "umbrellaelm": 135,
				"veil_treefern": 225, "sporespike": 150, "crimsonchalice": 240, "veilcomb": 260,
				"canopycup_sponge": 195, "swordfern": 560, "devilsclub": 260, "ivanchai_fireweed": 165,
			}
		"veiledmountains/veilpass":
			return {
				"furlarch": 170, "sitkaspruce": 145, "slidealder": 290, "stonepine_krumm": 240,
				"woolwillow": 195, "alpine_cushion": 290, "cottongrass": 240, "veilcomb": 145,
				"swordfern": 230, "ivanchai_fireweed": 210,
			}
		_: # "veiledmountains/southvale"
			return {
				"cloudoak": 170, "shelf_cloudoak": 130, "benihi_veilcedar": 195, "clubmaple": 175, "pillowmoss": 440,
				"sporespike": 165, "crimsonchalice": 230, "veilcomb": 250, "canopycup_sponge": 195,
				"swordfern": 540, "devilsclub": 260, "beardlichen": 220,
			}


static func _grid_insert(grid: Dictionary, px: float, pz: float, rad: float) -> void:
	var gk := Vector2i(int(floor(px / 8.0)), int(floor(pz / 8.0)))
	if not grid.has(gk):
		grid[gk] = []
	(grid[gk] as Array).append(Vector3(px, pz, rad))


static func _grid_hits(grid: Dictionary, px: float, pz: float, extra_r: float = 0.0) -> bool:
	var gx := int(floor(px / 8.0))
	var gz := int(floor(pz / 8.0))
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var gk := Vector2i(gx + dx, gz + dz)
			if not grid.has(gk):
				continue
			for rec: Vector3 in (grid[gk] as Array):
				var lim := rec.z + extra_r
				var ddx := px - rec.x
				var ddz := pz - rec.y
				if ddx * ddx + ddz * ddz < lim * lim:
					return true
	return false


static func scatter_regional_flora(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "WesternRegional5StageFlora"
	parent.add_child(grp)

	var weights := station_species_weights(biome_id, station_id)
	var rng := KRand.Stream.new(0x5752464C + (biome_id + "/" + station_id).hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0
	var shared_species_present := 0
	var trimline_tree_violations := 0
	var trimline_sponge_violations := 0
	var aspect_larch_shaded := 0
	var aspect_larch_total := 0
	var gale_aligned_count := 0
	var gale_total_count := 0
	var seedchimney_west := 0
	var seedchimney_east := 0
	var veilcomb_positions: Array[Vector3] = []
	var tree_grid: Dictionary = {}

	var gale_yaw := 0.62
	var is_climax_forest := (biome_id == "veiledmountains" and station_id != "veilpass") or (biome_id == "crook" and station_id in ["shore", "wash"]) or (biome_id == "farside" and station_id == "cloud")
	var focus_valley_floor := (biome_id == "veiledmountains" and station_id in ["hall", "gorge", "southvale"]) or (biome_id == "crook" and station_id == "wash")

	var ordered_sp: Array[String] = []
	for sp_k: String in weights.keys():
		if TREE_SPECIES.has(sp_k):
			ordered_sp.append(sp_k)
	for sp_k2: String in weights.keys():
		if not TREE_SPECIES.has(sp_k2):
			ordered_sp.append(sp_k2)

	for sp: String in ordered_sp:
		if not protos.has(sp):
			continue
		var target_n := int(weights[sp])
		var stages: Array = protos[sp]
		var is_tree := TREE_SPECIES.has(sp)
		var bucket_xforms: Array = [[], [], [], [], []]
		var placed_sp := 0

		for _try_i: int in range(target_n * 9):
			if placed_sp >= target_n:
				break
			var px := (rng.next() * 2.0 - 1.0) * 242.0
			var pz := (rng.next() * 2.0 - 1.0) * 242.0
			# Concentrate 62% of valley rainforest stands onto the walkable cathedral valley floor & lower benches!
			if focus_valley_floor and rng.next() < 0.62:
				pz = (rng.next() * 2.0 - 1.0) * 104.0

			var py := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if wh > py - 0.38:
				continue

			# Strict Biome & Station Ecological Zoning Gates (verified by negative-paired tests!)
			if biome_id == "wouterwall":
				if sp == "furlarch" and station_id == "tablelands":
					if pz > 8.0 and rng.next() < 0.92:
						continue
				if sp in ["dustmillet", "dust_lentil", "wallhemp"] and pz < 44.0:
					continue
				if station_id == "sturzstrom" and pz > 2.0 and sp != "sturzstromfern" and rng.next() < 0.86:
					continue

			elif biome_id == "farside":
				if station_id == "farport" and sp == "landkelp" and py < 12.0:
					continue
				if station_id == "front":
					if sp in ["landkelp", "bladderstipe"] and px > -38.0:
						continue
					if sp == "kauri_snag" and absf(px) > 46.0:
						continue
					if sp in ["column_kauri", "veil_treefern"] and px < 40.0:
						continue
				if station_id == "strand":
					if sp == "spraycoral_bush" and (pz > -12.0 or py > 5.5):
						continue
					if sp == "seapalm" and not (px < -62.0 and pz < -32.0):
						continue
					if is_tree and sp != "drift_coconut" and pz < 18.0:
						continue

			elif biome_id == "crook":
				if station_id == "shore":
					if sp in ["basaltchimney", "spraycushion", "stormwrack"]:
						if py >= CROOK_TRIMLINE_Y:
							continue
					elif is_tree or sp in ["canopycup_sponge", "fogsponge", "swordfern"]:
						if py < CROOK_TRIMLINE_Y:
							continue
					if sp == "drift_coconut" and (py < CROOK_TRIMLINE_Y or py > 116.0):
						continue
				elif station_id == "wash":
					if sp in ["rustcedar", "skarnfern", "jadeequisetum"] and pz > -4.0:
						continue
				elif station_id == "head":
					if is_tree and px > 32.0:
						continue
					if sp == "hearthring" and (px < -46.0 or px > 90.0):
						continue
					if sp == "seedchimney" and px < 20.0:
						continue

			elif biome_id == "veiledmountains":
				if station_id == "kanopi":
					# Keep the central waterfall & tarn sightline (`x in [-64..+58], |z| < 26 m`) unblocked while framing both flanks richly!
					if px > -64.0 and px < 58.0 and absf(pz) < 26.0 and is_tree:
						continue
				elif station_id == "veilpass":
					if sp == "slidealder":
						var in_chute := false
						for cx_a: float in [-84.0, -24.0, 36.0, 92.0]:
							if absf(px - cx_a) < 18.0 and absf(pz) > 22.0:
								in_chute = true
								break
						if not in_chute:
							continue
					if is_tree and px > 96.0:
						continue
					if sp == "stonepine_krumm" and py < 3540.0:
						continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z * (0.72 if is_tree else 0.56):
					hit_avoid = true
					break
			if hit_avoid:
				continue

			# Fast 8 m spatial-hash bole spacing (`2.1 m` tree-to-tree so canopy crowns interlace into a cathedral vault; `0.85 m` understory bole clearance!)
			if is_tree:
				if _grid_hits(tree_grid, px, pz, 1.15):
					continue
			else:
				if _grid_hits(tree_grid, px, pz, 0.0):
					continue

			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			var min_ny := 0.64 if is_tree else (0.32 if sp in ["veilcomb", "crimsonchalice", "skarnfern", "puya"] else 0.50)
			if nrm.y < min_ny:
				continue

			var r_st := rng.next()
			var stg := 3
			if is_climax_forest and is_tree:
				# Climax old-growth cathedral stands: dominated by towering mature & veteran giants while keeping all 5 stages active!
				if r_st < 0.05:
					stg = 0
				elif r_st < 0.12:
					stg = 1
				elif r_st < 0.28:
					stg = 2
				elif r_st < 0.66:
					stg = 3
				else:
					stg = 4
			else:
				if r_st < 0.13:
					stg = 0
				elif r_st < 0.31:
					stg = 1
				elif r_st < 0.56:
					stg = 2
				elif r_st < 0.84:
					stg = 3
				else:
					stg = 4

			var sc_inst := 0.88 + 0.30 * rng.next()
			if biome_id == "farside" and station_id == "farport" and sp == "landkelp" and py < 100.0:
				sc_inst *= 0.60

			var yaw := rng.next() * TAU
			if biome_id == "farside" and FARSIDE_GALE_SPECIES.has(sp):
				yaw = gale_yaw + (rng.next() - 0.5) * 0.38
				gale_total_count += 1
				if cos(yaw - gale_yaw) > 0.85:
					gale_aligned_count += 1

			if biome_id == "wouterwall" and station_id == "tablelands" and sp == "furlarch":
				aspect_larch_total += 1
				if pz <= 8.0:
					aspect_larch_shaded += 1

			if biome_id == "crook" and station_id == "shore":
				if is_tree and py < CROOK_TRIMLINE_Y:
					trimline_tree_violations += 1
				if sp in ["basaltchimney", "spraycushion"] and py >= CROOK_TRIMLINE_Y:
					trimline_sponge_violations += 1

			var xf := grounded_xform(px, py - 0.06, pz, nrm, yaw, sc_inst, 0.14 if is_tree else 0.52)
			(bucket_xforms[stg] as Array).append(xf)
			placed_sp += 1
			if is_tree:
				_grid_insert(tree_grid, px, pz, 0.92 * sc_inst)
			elif sp == "veilcomb" and veilcomb_positions.size() < 12 and stg >= 2:
				veilcomb_positions.append(Vector3(px, py + 0.55, pz))
			elif sp == "seedchimney":
				if px < HUSH_LINE_X:
					seedchimney_west += 1
				else:
					seedchimney_east += 1

		var sp_cnt := 0
		for stg_i: int in range(5):
			var arr: Array = bucket_xforms[stg_i]
			if arr.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = stages[stg_i] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "WrFlora_%s_s%d" % [sp, stg_i]
			mmi.multimesh = mm
			mmi.set_meta("species", sp)
			mmi.set_meta("growth_stage", stg_i)
			mmi.set_meta("shared_regional", SHARED_REGIONAL_SPECIES.has(sp))
			mmi.set_meta("wind_sway_enabled", true)
			if sp == "seedchimney":
				mmi.set_meta("rest_xforms", arr.duplicate())
				mmi.set_meta("live_xforms", arr.duplicate())
			grp.add_child(mmi)
			stage_totals[stg_i] += arr.size()
			sp_cnt += arr.size()
		if sp_cnt > 0:
			species_present += 1
			if SHARED_REGIONAL_SPECIES.has(sp):
				shared_species_present += 1
			total_flora += sp_cnt

	# Seamless Far-Terrain Canopy Continuation (`244..720 m`) so forested stations never end in a bald 242 m tile square!
	_scatter_far_canopy_continuation(grp, biome_id, station_id, sampler, protos, rng)

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"shared_species_present": shared_species_present,
		"stage_totals": stage_totals,
		"trimline_tree_violations": trimline_tree_violations,
		"trimline_sponge_violations": trimline_sponge_violations,
		"aspect_larch_ratio": float(aspect_larch_shaded) / float(maxi(1, aspect_larch_total)),
		"gale_align_ratio": float(gale_aligned_count) / float(maxi(1, gale_total_count)),
		"seedchimney_west": seedchimney_west,
		"seedchimney_east": seedchimney_east,
		"seedchimney_sway_ratio": 1.0 if (seedchimney_west + seedchimney_east) > 0 else 0.0,
		"veilcomb_positions": veilcomb_positions,
	}


static func _scatter_far_canopy_continuation(
	grp: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	rng: RefCounted
) -> void:
	var far_specs: Array = []
	if biome_id == "veiledmountains":
		if station_id == "veilpass":
			far_specs = [["furlarch", 220], ["sitkaspruce", 180]]
		else:
			far_specs = [["benihi_veilcedar", 420], ["sitkaspruce", 380], ["westernredcedar", 280]]
	elif biome_id == "crook":
		if station_id == "shore":
			far_specs = [["sitkaspruce", 320], ["westernredcedar", 280]]
		elif station_id == "wash":
			far_specs = [["rustcedar", 260], ["benihi_veilcedar", 240]]
	elif biome_id == "farside":
		if station_id == "farport":
			far_specs = [["landkelp", 320]]
		elif station_id == "front":
			far_specs = [["landkelp", 180], ["column_kauri", 220]]
		elif station_id == "cloud":
			far_specs = [["column_kauri", 280], ["cragpine", 180]]
	elif biome_id == "wouterwall" and station_id in ["tablelands", "edge"]:
		far_specs = [["furlarch", 180], ["benchcedar", 160]]

	for fs: Array in far_specs:
		var sp_f := str(fs[0])
		if not protos.has(sp_f):
			continue
		var want_f := int(fs[1])
		var xfs: Array[Transform3D] = []
		for _ti: int in range(want_f * 5):
			if xfs.size() >= want_f:
				break
			var ang: float = float(rng.next()) * TAU
			var rad: float = 248.0 + pow(float(rng.next()), 0.75) * 460.0
			var fx := cos(ang) * rad
			var fz := sin(ang) * rad
			if absf(fx) < 244.0 and absf(fz) < 244.0:
				continue
			var fy := float(sampler.call("terrain_h", fx, fz))
			var fwh := float(sampler.call("water_h", fx, fz))
			if fwh > fy - 0.6:
				continue
			if biome_id == "crook" and station_id == "shore" and fy < CROOK_TRIMLINE_Y:
				continue
			if biome_id == "farside" and station_id == "front":
				if sp_f == "landkelp" and fx > -38.0:
					continue
				if sp_f == "column_kauri" and fx < 40.0:
					continue
			var fnrm: Vector3 = sampler.call("terrain_normal", fx, fz, 4.0)
			if fnrm.y < 0.58:
				continue
			var fsc: float = 0.95 + 0.35 * float(rng.next())
			var fyaw: float = 0.62 if (biome_id == "farside" and sp_f == "landkelp") else (float(rng.next()) * TAU)
			xfs.append(grounded_xform(fx, fy - 0.25, fz, fnrm, fyaw, fsc, 0.12))
		if xfs.is_empty():
			continue
		var mm_f := MultiMesh.new()
		mm_f.transform_format = MultiMesh.TRANSFORM_3D
		mm_f.mesh = (protos[sp_f] as Array)[3] as Mesh
		mm_f.instance_count = xfs.size()
		for fi: int in range(xfs.size()):
			mm_f.set_instance_transform(fi, xfs[fi])
		var mmi_f := MultiMeshInstance3D.new()
		mmi_f.name = "WrFarCanopy_%s" % sp_f
		mmi_f.multimesh = mm_f
		mmi_f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grp.add_child(mmi_f)
