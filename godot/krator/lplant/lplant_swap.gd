extends RefCounted
## KLPLANT's trees in place of the kit's (the owner, 2026-12-16: "yes, behind a switch"; 2026-12-17: "yes, do that", on by
## default once baked off the main thread): every prototype of a species KLPLANT grows (lplant_xanadu.gd's keys, less
## KEEP_KIT: the dawn redwood stays the kit's) has its parts replaced by one of KLPLANT's baked variants, scaled to the
## prototype's own height so the kit's placement (its sizes, its spacing, its zones) stands unchanged. A hero prototype
## (its key ends "|2", drawn near) takes LOD 1, a mid one LOD 2 (LOD 0 drew 11 times the kit's triangles).
## In two halves, so the open world never waits on it (the bake was 12 to 21 s on the main thread):
##   var job := KLPlantSwap.plan(protos, by_species, keys)        # main thread: what to bake (plain data, copied)
##   var baked := KLPlantSwap.bake(job, 7)                          # a worker: the meshes, scaled (no texture is made)
##   var st := KLPlantSwap.adopt(protos, baked)                      # main thread: the materials, and the parts replaced
## swap_protos() does all three at once (the tests, a scene with no worker).
## The realistic tree shader reads its crown's centre and reach in the mesh's frame: a scaled variant gets its own copy
## of the material with both scaled.

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLX := preload("res://krator/lplant/lplant_xanadu.gd")
const KFruit := preload("res://krator/fruit/kfruit.gd")

const NS_SCRIPTS := {
	"xa.": "res://krator/lplant/lplant_xanadu.gd",
	"oi.": "res://krator/lplant/lplant_oidong.gd",
	"op.": "res://krator/lplant/lplant_opal.gd",
	"lb.": "res://krator/lplant/lplant_labyrinth.gd",
	"ctb.": "res://krator/lplant/lplant_ctb.gd",
	"ae.": "res://krator/lplant/lplant_arideast.gd",
	"rf.": "res://krator/lplant/lplant_rift.gd",
	"rr.": "res://krator/lplant/lplant_riftrim.gd",
	"tb.": "res://krator/lplant/lplant_tectonic.gd",
	"fb.": "res://krator/lplant/lplant_firebliss.gd",
	"rs.": "res://krator/lplant/lplant_ringsea.gd",
	"cd.": "res://krator/lplant/lplant_crater.gd",
	"eh.": "res://krator/lplant/lplant_ehighlands.gd",
	"gp.": "res://krator/lplant/lplant_godstep.gd",
	"sr.": "res://krator/lplant/lplant_savannah.gd",
	"nc.": "res://krator/lplant/lplant_necanyons.gd",
	"hl.": "res://krator/lplant/lplant_hl.gd",
	"wr.": "res://krator/lplant/lplant_wr.gd",
	"na.": "res://krator/lplant/lplant_na.gd",
	"sp.": "res://krator/lplant/lplant_sp.gd",
	"dd.": "res://krator/lplant/lplant_dd.gd",
	"bi.": "res://krator/lplant/lplant_bi.gd",
	"mc.": "res://krator/lplant/lplant_mc.gd",
	"sh.": "res://krator/lplant/lplant_sh.gd",
	"av.": "res://krator/lplant/lplant_av.gd",
	"tr.": "res://krator/lplant/lplant_tr.gd",
	"gs.": "res://krator/lplant/lplant_gs.gd",
	"ns.": "res://krator/lplant/lplant_ns.gd",
	"ar.": "res://krator/lplant/lplant_ar.gd",
	"ct.": "res://krator/lplant/lplant_ct.gd",
	"rp.": "res://krator/lplant/lplant_rp.gd",
	"nw.": "res://krator/lplant/lplant_nw.gd",
	"ph.": "res://krator/lplant/lplant_ph.gd",
	"db.": "res://krator/lplant/lplant_db.gd",
	"no.": "res://krator/lplant/lplant_no.gd",
	"sc.": "res://krator/lplant/lplant_sc.gd",
	"kr.": "res://krator/lplant/lplant_kr.gd",
	"ol.": "res://krator/lplant/lplant_ol.gd",
	"cb.": "res://krator/lplant/lplant_cb.gd",
	"lx.": "res://krator/lplant/lplant_lx.gd",
}
const SURVEY_NS_ENV := {
	"lb": "KRATOR_LPLANT_LABYRINTH",
	"ctb": "KRATOR_LPLANT_CTB",
	"ae": "KRATOR_LPLANT_ARIDEAST",
	"rf": "KRATOR_LPLANT_RIFT",
	"rr": "KRATOR_LPLANT_RIFTRIM",
	"tb": "KRATOR_LPLANT_TB",
	"fb": "KRATOR_LPLANT_FIREBLISS",
	"rs": "KRATOR_LPLANT_RINGSEA",
	"cd": "KRATOR_LPLANT_CRATER",
	"eh": "KRATOR_LPLANT_EHIGHLANDS",
	"gp": "KRATOR_LPLANT_GODSTEP",
	"sr": "KRATOR_LPLANT_SAVANNAH",
	"nc": "KRATOR_LPLANT_NECANYONS",
	"hl": "KRATOR_LPLANT_HL",
	"wr": "KRATOR_LPLANT_WR",
	"na": "KRATOR_LPLANT_NA",
	"sp": "KRATOR_LPLANT_SP",
	"dd": "KRATOR_LPLANT_DD",
	"bi": "KRATOR_LPLANT_BI",
	"mc": "KRATOR_LPLANT_MC",
	"sh": "KRATOR_LPLANT_SH",
	"av": "KRATOR_LPLANT_AV",
	"tr": "KRATOR_LPLANT_TR",
	"gs": "KRATOR_LPLANT_GS",
	"ns": "KRATOR_LPLANT_NS",
	"ar": "KRATOR_LPLANT_AR",
	"ct": "KRATOR_LPLANT_CT",
	"rp": "KRATOR_LPLANT_RP",
	"nw": "KRATOR_LPLANT_NW",
	"ph": "KRATOR_LPLANT_PH",
	"db": "KRATOR_LPLANT_DB",
	"no": "KRATOR_LPLANT_NO",
	"sc": "KRATOR_LPLANT_SC",
	"kr": "KRATOR_LPLANT_KR",
	"ol": "KRATOR_LPLANT_OL",
	"cb": "KRATOR_LPLANT_CB",
	"lx": "KRATOR_LPLANT_LX",
}
const DEFAULT_TIERS := ["hero", "mid"]
const STAGE_TIERS := ["seedling", "sapling", "juvenile", "juvenile_mid", "mature", "mature_mid", "veteran", "veteran_mid", "hero", "mid"]
const STAGE_NAMES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const VARIANTS := 3
const KImpostor := preload("res://krator/kimpostor.gd")
const KratorCook := preload("res://krator/cook.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const FRUIT_HERO_R := 25.0
const FRUIT_MID_R := 95.0
## THE FAR TIER (the owner, 2026-12-17, from CosmoTreeGen's impostors): a mid tree past IMP_R draws as an octahedral
## impostor of its variant, two triangles (krator/kimpostor.gd's software baker: a worker can run it), baked once a variant
## from its coarsest LOD and kept in the disk cache beside the meshes. KRATOR_LPLANT_IMPOSTORS=0 turns it off
const IMP_R := 320.0
const IMP_R_EXT := 440.0
const IMP_LOD := 2
const IMP_GRID := 8
const IMP_TILE := 48
## THE CARD TAKES THE TREE'S OWN LIGHT (the owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with
## the darker foreground green"): shaders/tree_card.gdshader, by lib/crown_light, with the near tree's settings copied from its material
## (IMP_COPY). Until then a card was lit as one smooth surface and its leaves painted darker by a guess (IMP_LEAF_K); and a card painted
## while its pictures were still LFS pointers (a fresh checkout) came out white and was kept for good: a card's file is now named by the
## pictures it was painted from, and one with a picture missing is not kept. IMP_VER_TREE is in the name too: raise it when the bake changes.
## --old-crown-light draws (and bakes) the cards as they were: IMP_LEAF_K, IMP_VER
## 4 (2026-12-27): painted so far under its colours that nothing is cut off (a pink cherry's red ran past one: its card was a paler pink than the tree),
## the shader told by how much (gain), and what colour its leaves are on the whole (leaf_c), which it had guessed from the picture less a brown bark (a
## jade bamboo's culms are as light as its leaves)
const IMP_VER_TREE := 6
const IMP_COPY := ["light_gradient", "random_gradient", "random_scale_power", "leaf_roughness", "leaf_specular", "trunk_specular",
	"distance_from_center_factor", "distance_from_center_factor_offset", "distance_from_center_factor_scale", "directional_shadows_power",
	"edge_scattering_power", "edge_scattering_minimum_power", "distance_from_center_power", "back_scattering_minimum_power",
	"back_scattering_power", "back_scattering_curve", "scattering_exposure", "ambient_k", "crown_thick", "leaf_far"]
const IMP_LEAF_K := Color(0.5, 0.6, 0.55)
const IMP_VER := 2
static var _mats := {}
static var _nacre_mat: Material = null
static var _old_tiers := -1
static var _old_tree_lod := -1


static func old_tree_lod() -> bool:
	if _old_tree_lod < 0:
		_old_tree_lod = 1 if OS.get_cmdline_user_args().has("--old-tree-lod") else 0
	return _old_tree_lod == 1


static func imp_r() -> float:
	return IMP_R if old_tree_lod() else IMP_R_EXT


## --old-tree-tiers: every tree of a kind the same one, another from 90 m on (and its shadow that other's), and Oidong's own trees in their near mesh
## to the horizon and without a shadow: as all of it was until 2026-12-27 (variant_of; XaOH.give_tiers)
static func old_tiers() -> bool:
	if _old_tiers < 0:
		_old_tiers = 1 if OS.get_cmdline_user_args().has("--old-tree-tiers") else 0
	return _old_tiers == 1


## which of its species' variants a prototype is, by its key "<set>|<species>|<number>|<tier>". A TREE STAYS ITSELF, AND A WOOD IS NOT ONE TREE
## (2026-12-27): its middle prototype (tier 1), which also casts the near one's shadow, is the same variant as the near one (tier 2), and the prototypes
## of a species go through its variants by their number. Until then it was hash(key) % 3, and Godot's string hash times 33 a letter: three goes into 33, so
## only the last letter counted. All four prototypes of a species were the same variant, and the middle one always another than the near one: every
## ginkgo was the same ginkgo, and at 90 m it turned into a different one
static func variant_of(pk: String, n: int, old := false) -> int:
	if old or old_tiers():
		return absi(hash(pk)) % n
	var f := pk.split("|")
	var tier := f.size() > 1 and f[f.size() - 1].length() == 1
	var number := f[0].to_int() + (f[f.size() - 2].to_int() if f.size() > 3 else 0)
	var of := f[1] if f.size() > 2 else (f[0] if tier else pk)
	return (absi(hash(of)) / 7 + number) % n


static func _ns_norm(ns: String) -> String:
	var p := ns.strip_edges()
	if p == "":
		return "xa."
	return p if p.ends_with(".") else (p + ".")


static func _ns_script(ns: String) -> Script:
	var pfx := _ns_norm(ns)
	if pfx == "xa.":
		return KLX
	if not NS_SCRIPTS.has(pfx):
		return null
	return load(str(NS_SCRIPTS[pfx])) as Script


static func _split_ns_key(raw_k: String) -> Array:
	for pfx: String in NS_SCRIPTS.keys():
		if raw_k.begins_with(pfx):
			return [pfx, raw_k.substr(pfx.length()).get_slice("@", 0)]
	return ["", raw_k]


## Surveyed-biome switch lookup (OFF by default until owner ruling).
## Checks the per-namespace env var first (e.g. KRATOR_LPLANT_LABYRINTH; "0"/"off"/"none" overrides umbrella OFF),
## then falls back to KRATOR_LPLANT_SURVEY ("*"/"all"/"1", or comma-separated ns / ns.key tokens).
static func wanted(ns: String) -> PackedStringArray:
	var key := ns.strip_edges().trim_suffix(".").to_lower()
	if not SURVEY_NS_ENV.has(key):
		return PackedStringArray()
	var own := OS.get_environment(str(SURVEY_NS_ENV[key])).strip_edges()
	if own != "":
		var ol := own.to_lower()
		if ol == "0" or ol == "off" or ol == "none":
			return PackedStringArray()
		if ol == "*" or ol == "all" or ol == "1":
			return PackedStringArray(["*"])
		return own.split(",", false)
	var umb := OS.get_environment("KRATOR_LPLANT_SURVEY").strip_edges()
	if umb == "" or umb.to_lower() == "0" or umb.to_lower() == "off" or umb.to_lower() == "none":
		return PackedStringArray()
	var ul := umb.to_lower()
	if ul == "*" or ul == "all" or ul == "1":
		return PackedStringArray(["*"])
	var out := PackedStringArray()
	var pfx := key + "."
	for tok_raw: String in umb.split(",", false):
		var tok := tok_raw.strip_edges()
		var tl := tok.to_lower()
		if tl == key:
			return PackedStringArray(["*"])
		if tl.begins_with(pfx):
			out.append(tok.substr(pfx.length()))
	return out


## whether KRATOR_LPLANT_FRUIT asks for fruit on `key` (on by default, 2026-12-20; "0": off; "<key>,...": those only)
static func fruit_on_for(key: String) -> bool:
	var f_env := OS.get_environment("KRATOR_LPLANT_FRUIT").strip_edges()
	if f_env == "0":
		return false
	if f_env == "" or f_env == "*" or f_env == "1":
		return true
	return f_env.split(",", false).has(key)


## the species keys the switch names: "*" (every key KLPLANT grows in `ns`, less the kit's keepers) or a list
static func keys_for(spec: PackedStringArray, ns: String = "xa.") -> PackedStringArray:
	var out := PackedStringArray()
	var S := _ns_script(ns)
	if S == null:
		return out
	var all: Array = S.call("keys")
	for k_v: Variant in all:
		var k := str(k_v)
		if bool(S.call("keeps_kit", k)):
			continue
		if spec == PackedStringArray(["*"]) or spec.has(k):
			out.append(k)
	return out


## Register KLPLANT-native species (no legacy kit mesh) as stub hero/mid prototypes so plan()/bake()/adopt() build them normally.
## Skips any key already present in `by_species`, unknown to `ns`, or marked `keeps_kit`. Returns count registered.
static func register_native(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray, ns: String = "xa.") -> int:
	var pfx := _ns_norm(ns)
	var S := _ns_script(pfx)
	if S == null:
		return 0
	var valid_keys: Array = S.call("keys")
	var added := 0
	var mults := [0.84, 1.00, 1.16]
	for key in keys:
		if by_species.has(key) or not valid_keys.has(key) or bool(S.call("keeps_kit", key)):
			continue
		var pr: Dictionary = S.call("preset", key)
		if pr.is_empty():
			continue
		var hb: Array = pr.get("fit_h", [8.0, 12.0])
		var rb: Array = pr.get("fit_r", [3.0, 5.0])
		var Hm := 0.5 * (float(hb[0]) + float(hb[1]))
		var Rm := 0.5 * (float(rb[0]) + float(rb[1]))
		var hero_keys: Array = []
		var mid_keys: Array = []
		for i in range(mults.size()):
			var mv := float(mults[i])
			var hk := "xa_lp|%s|%d|2" % [key, i]
			var mk := "xa_lp|%s|%d|1" % [key, i]
			protos[hk] = {"H": Hm * mv, "crown_r": Rm * mv, "parts": []}
			protos[mk] = {"H": Hm * mv, "crown_r": Rm * mv, "parts": []}
			hero_keys.append(hk)
			mid_keys.append(mk)
		by_species[key] = {"hero": hero_keys, "mid": mid_keys, "lplant_native": true}
		added += 1
	return added


## what to bake: [[job_key, pkey, lod, height, kit_tris], ...] for every prototype not yet swapped (read from protos on the
## main thread; the worker never touches protos)
static func plan(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray, ns: String = "xa.", tiers: Array = DEFAULT_TIERS) -> Array:
	var job: Array = []
	var pfx := _ns_norm(ns)
	var S := _ns_script(pfx)
	if S == null:
		return job
	var valid_keys: Array = S.call("keys")
	var seen_pk := {}
	for key in keys:
		if not valid_keys.has(key) or bool(S.call("keeps_kit", key)):
			continue
		var d: Dictionary = by_species.get(key, {})
		if d.is_empty():
			continue
		if bool(d.get("opal", false)) and pfx != "op.":
			continue
		if bool(d.get("oh", false)) and pfx != "oi.":
			continue
		if pfx == "op." and d.has("oh"):
			continue
		var stg_map: Dictionary = d.get("stages", {})
		for tier_v: Variant in tiers:
			var tier := str(tier_v)
			var list: Array = []
			if d.has(tier):
				list = d[tier] as Array
			elif stg_map.has(tier):
				list = stg_map[tier] as Array
			if list.is_empty():
				continue
			var base_stg := tier.trim_suffix("_mid")
			var is_stage := STAGE_NAMES.has(base_stg)
			var job_key := key if (pfx == "xa." and (not is_stage or base_stg == "mature")) else (pfx + key + ("" if (not is_stage or base_stg == "mature") else ("@" + base_stg)))
			for k_v: Variant in list:
				var pk := str(k_v)
				if seen_pk.has(pk) or not protos.has(pk):
					continue
				var pr: Dictionary = protos[pk]
				var parts: Array = pr.get("parts", [])
				# once only: xa_flora adopts its library more than once
				if not parts.is_empty() and bool((parts[0] as Dictionary).get("lplant_tree", false)):
					continue
				seen_pk[pk] = true
				var tris := 0
				for pt_v: Variant in parts:
					var m: Variant = (pt_v as Dictionary).get("mesh")
					if m is Mesh:
						tris += _tri_count(m as Mesh)
				# LOD 0 for tiny seedlings/saplings (LOD 2's 14 mm wood cut erases their stems);
				# LOD 1 near (|2 / hero / |h), LOD 2 mid (|1 / *_mid)
				var lod := 1
				if base_stg in ["seedling", "sapling"]:
					lod = 0
				elif tier.ends_with("_mid") or tier == "mid" or pk.ends_with("|1"):
					lod = 2
				job.append([job_key, pk, lod, float(pr.get("H", 0.0)), tris])
	return job


## the meshes, on a worker: {pkey: {mesh, key, pname, seed, lod, s, centre, radius, tris, kit_tris, imp, extra_meshes, ...}}
static func bake(job: Array, seed: int) -> Dictionary:
	var out := {}
	var scaled := {}
	var cards: Array = []
	for j_v: Variant in job:
		var j: Array = j_v
		var raw_k := str(j[0])
		var sk_pair := _split_ns_key(raw_k)
		var has_ns := str(sk_pair[0]) != ""
		var pname := raw_k if has_ns else ("xa." + raw_k)
		var sp_key := str(sk_pair[1]) if has_ns else raw_k
		var vs: Array = KLPlantLib.variants(pname, seed, VARIANTS, 3, false)
		if vs.is_empty():
			continue
		var pk := str(j[1])
		# the variant by the prototype's key (stable whatever order the job lists them in)
		var vi := variant_of(pk, vs.size())
		var v: Dictionary = vs[vi]
		var meshes: Array = v["meshes"]
		var lod := mini(int(j[2]), meshes.size() - 1)
		var bh := maxf(0.5, (meshes[0] as Mesh).get_aabb().end.y)
		var H := float(j[3])
		var s := (H if H > 0.0 else bh) / bh
		var sk := "%s|%d|%d|%.2f" % [pname, int(v["seed"]), lod, s]
		if not scaled.has(sk):
			scaled[sk] = _scale_mesh(meshes[lod], s)
		var pr := KLPlantLib.preset(pname)
		var extra_meshes: Array = []
		if bool(pr.get("nacre_caps", false)):
			var ek := "ncap|%s|%d|%d|%.2f" % [pname, int(v["seed"]), lod, s]
			if not scaled.has(ek):
				var op_s := load("res://krator/lplant/lplant_opal.gd") as Script
				scaled[ek] = op_s.call("build_nacre_caps", pr, int(v["seed"]), s, lod <= 1) if op_s != null else null
			var cm := scaled[ek] as ArrayMesh
			if cm != null:
				extra_meshes.append({"mesh": cm, "kind": "nacre_shell", "opal_mat": "silk_nacre"})
		var f_on := fruit_on_for(sp_key) and int(v.get("fruit_count", 0)) > 0
		var f_hero: ArrayMesh = null
		var f_mid: ArrayMesh = null
		var f_tris := [0, 0]
		if f_on and int(j[2]) == 1:
			var fms: Array = v.get("fruit_meshes", [])
			var fts: Array = v.get("fruit_tris", [0, 0])
			if fms.size() >= 2:
				var fhk := "fh|%s|%d|%.2f" % [pname, int(v["seed"]), s]
				var fmk := "fm|%s|%d|%.2f" % [pname, int(v["seed"]), s]
				if not scaled.has(fhk):
					scaled[fhk] = _scale_mesh(fms[0], s)
				if not scaled.has(fmk):
					scaled[fmk] = _scale_mesh(fms[1], s)
				f_hero = scaled[fhk]
				f_mid = scaled[fmk]
				f_tris = [int(fts[0]), int(fts[1])]
		var imp := {}
		# (only for the prototype adopt() hangs it on: the middle one, and of a species in stages the grown one, all that stands past 90 m)
		if pk.ends_with("|1") and not raw_k.contains("@") and OS.get_environment("KRATOR_LPLANT_IMPOSTORS") != "0":
			var ik := "%s|%d%s" % [pname, int(v["seed"]), "|f" if f_on else ""]
			if not scaled.has(ik):
				scaled[ik] = {}
				cards.append([scaled[ik], raw_k, vi, v, f_on])
			imp = scaled[ik]          # (filled below)
		var tr: Variant = v["tris"]
		out[pk] = {"mesh": scaled[sk], "key": sp_key, "pname": pname, "seed": int(v["seed"]), "lod": lod, "s": s, "centre": v["centre"],
			"radius": float(v["radius"]), "tris": int((tr as Array)[lod]) if tr is Array else int(tr), "kit_tris": int(j[4]), "imp": imp,
			"extra_meshes": extra_meshes,
			"fruit_on": f_on, "fruit_hero": f_hero, "fruit_mid": f_mid, "fruit_tris": f_tris, "fruit_count": int(v.get("fruit_count", 0)) if f_on else 0}
	_bake_cards(cards, seed)
	return out


## standalone fallback PBR material for grafted nacre parasol caps (upgraded to KratorBiome.BARK by OvOpalFlora.dress_materials)
static func _fallback_nacre_mat() -> Material:
	if _nacre_mat != null:
		return _nacre_mat
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.92, 0.94, 0.98)
	m.roughness = 0.78
	m.metallic = 0.0
	m.metallic_specular = 0.14
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	var t := KLPlantLib._leaf_tex("core/materials/library/shell.nacre/albedo.jpg")
	if t != null:
		m.albedo_texture = t
	_nacre_mat = m
	return _nacre_mat


## on the main thread: each baked prototype's material, and its parts replaced. Returns {protos, species, tris, kit_tris, ...}
static func adopt(protos: Dictionary, baked: Dictionary, part_flags: Dictionary = {}) -> Dictionary:
	var st := {"protos": 0, "species": 0, "tris": 0, "kit_tris": 0, "far": {},
		"fruit_protos": 0, "fruit_count": 0, "fruit_tris_hero": 0, "fruit_tris_mid": 0}
	var sp := {}
	for pk: String in baked.keys():
		if not protos.has(pk):
			continue
		var b: Dictionary = baked[pk]
		var f_on := bool(b.get("fruit_on", false))
		var is_far_tree := int(b["lod"]) >= 2
		var pname := str(b.get("pname", "xa." + str(b["key"])))
		var pr := KLPlantLib.far_preset(pname) if is_far_tree else KLPlantLib.preset(pname)
		var fold_k := float((pr.get("fruit", {}) as Dictionary).get("crown_fold", 0.0)) if (f_on and is_far_tree and pr.has("fruit")) else 0.0
		var mk := "%s|%d|%.2f%s%s" % [pname, b["seed"], b["s"], "|cf" if fold_k > 0.0 else "", "|far" if is_far_tree and KLPlantLib.far_differs(pname) else ""]
		if not _mats.has(mk):
			var c: Vector3 = b["centre"]
			var s := float(b["s"])
			var over := {}
			if fold_k > 0.0:
				var fcols: Array = (pr["fruit"] as Dictionary).get("colours", [])
				if not fcols.is_empty():
					var base_lt: Color = (pr.get("shader", {}) as Dictionary).get("leaf_tint", Color.WHITE)
					var f_acc := Color(0, 0, 0, 1)
					for hx_v: Variant in fcols:
						var fc := Color.hex((int(hx_v) << 8) | 0xff)
						f_acc.r += fc.r; f_acc.g += fc.g; f_acc.b += fc.b
					f_acc.r /= float(fcols.size()); f_acc.g /= float(fcols.size()); f_acc.b /= float(fcols.size())
					over["leaf_tint"] = base_lt.lerp(base_lt * 0.65 + f_acc * 0.75, fold_k)
			_mats[mk] = KLPlantLib.material(pr, c * s, float(b["radius"]) * s, over, KLPlantLib.crown_half(b["mesh"], c * s))
		var main_pt := {"mesh": b["mesh"], "material": _mats[mk], "use_colors": false, "lplant_tree": true}
		for fk: String in part_flags.keys():
			main_pt[fk] = part_flags[fk]
		var new_parts: Array = [main_pt]
		for em_v: Variant in (b.get("extra_meshes", []) as Array):
			var em: Dictionary = em_v
			var ept := {"mesh": em["mesh"], "use_colors": false, "lplant_extra": true}
			if em.has("opal_mat"):
				ept["opal_mat"] = em["opal_mat"]
				ept["material"] = _fallback_nacre_mat()
			for fk2: String in part_flags.keys():
				if fk2 == "opal_dressed" and em.has("opal_mat"):
					continue
				ept[fk2] = part_flags[fk2]
			new_parts.append(ept)
		if f_on and b.get("fruit_hero") != null and pr.has("fruit"):
			var fs: Dictionary = pr["fruit"]
			var wp := float(pr.get("wind_power", 0.12))
			var fmk0 := "f0|%s" % pname
			var fmk1 := "f1|%s" % pname
			if not _mats.has(fmk0):
				_mats[fmk0] = KFruit.material(fs, {"tree_wind_power": wp, "dist_range": Vector2(0.0, FRUIT_HERO_R)})
			if not _mats.has(fmk1):
				_mats[fmk1] = KFruit.material(fs, {"tree_wind_power": wp, "mid_lod": true, "dist_range": Vector2(FRUIT_HERO_R, FRUIT_MID_R)})
			new_parts.append({"mesh": b["fruit_hero"], "material": _mats[fmk0], "use_colors": false, "lplant_fruit": true, "fruit_lod": 0, "fruit_count": int(b.get("fruit_count", 0))})
			new_parts.append({"mesh": b["fruit_mid"], "material": _mats[fmk1], "use_colors": false, "lplant_fruit": true, "fruit_lod": 1, "fruit_count": int(b.get("fruit_count", 0))})
			var ftr: Array = b.get("fruit_tris", [0, 0])
			st["fruit_protos"] += 1
			st["fruit_count"] += int(b.get("fruit_count", 0))
			st["fruit_tris_hero"] += int(ftr[0])
			st["fruit_tris_mid"] += int(ftr[1])
		var pr0: Dictionary = protos[pk]
		pr0["parts"] = new_parts
		if float(pr0.get("H", 0.0)) <= 0.0:
			pr0["H"] = (b["mesh"] as Mesh).get_aabb().end.y
		st["protos"] += 1
		var imp: Dictionary = b.get("imp", {})
		if not imp.is_empty() and pk.ends_with("|1"):
			var ipk := pk.left(pk.length() - 1) + "3"
			var im := _imp_material(imp, float(b["s"]), _mats[mk])
			var ipt := {"mesh": im[0], "material": im[1], "use_colors": false, "lplant_tree": true, "impostor": true}
			for fk3: String in part_flags.keys():
				ipt[fk3] = part_flags[fk3]
			protos[ipk] = {"H": pr0.get("H", 0.0), "crown_r": pr0.get("crown_r", 0.0), "parts": [ipt]}
			(st["far"] as Dictionary)[pk] = ipk
		st["tris"] += int(b["tris"])
		st["kit_tris"] += int(b["kit_tris"])
		sp[b["key"]] = true
	st["species"] = sp.size()
	return st


## Format-B swap helper for flat `"<species>:<stage>" -> ArrayMesh` flora tables (`ctb_flora.gd`, `ae_flora.gd`, `tb_flora.gd`, Firebliss).
## `keep_extra_surfaces` maps `<species> -> {"surface": idx, "y_lift": float}` to retain a host surface (e.g. `nebkha_sand` dune mound).
static func swap_stage_meshes(flat_protos: Dictionary, spec: PackedStringArray, ns: String, seed: int = 7, keep_extra_surfaces: Dictionary = {}) -> Dictionary:
	var pfx := _ns_norm(ns)
	var keys := keys_for(spec, pfx)
	var st := {"species": 0, "protos": 0}
	if keys.is_empty():
		return st
	var touched := {}
	for sp: String in keys:
		var keep_cfg: Dictionary = keep_extra_surfaces.get(sp, {})
		var keep_surf := int(keep_cfg.get("surface", -1))
		var y_lift := float(keep_cfg.get("y_lift", 0.0))
		for stg: String in STAGE_NAMES:
			var pname := "%s%s%s" % [pfx, sp, "" if stg == "mature" else ("@" + stg)]
			var vs: Array = KLPlantLib.variants(pname, seed, 1, 3, true)
			if vs.is_empty():
				continue
			var v: Dictionary = vs[0]
			var meshes: Array = v["meshes"]
			var lod_i := 0 if (stg == "seedling" or stg == "sapling") else mini(1, meshes.size() - 1)
			var src_m := meshes[lod_i] as ArrayMesh
			if src_m == null or src_m.get_surface_count() == 0:
				continue
			var pkey := sp + ":" + stg
			var old_m := flat_protos.get(pkey, null) as ArrayMesh
			var am := ArrayMesh.new()
			var arr := src_m.surface_get_arrays(0)
			if absf(y_lift) > 0.0001:
				var vx: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
				for vi in vx.size():
					vx[vi].y += y_lift
				arr[Mesh.ARRAY_VERTEX] = vx
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			if v.get("material") is Material:
				am.surface_set_material(0, v["material"] as Material)
			var pr := KLPlantLib.preset(pname)
			if fruit_on_for(sp) and int(v.get("fruit_count", 0)) > 0 and pr.has("fruit"):
				var fms: Array = v.get("fruit_meshes", [])
				var fm := (fms[0] as ArrayMesh) if not fms.is_empty() else null
				if fm != null and fm.get_surface_count() > 0:
					var farr := fm.surface_get_arrays(0)
					if absf(y_lift) > 0.0001:
						var fvx: PackedVector3Array = (farr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
						for fvi in fvx.size():
							fvx[fvi].y += y_lift
						farr[Mesh.ARRAY_VERTEX] = fvx
					var f_flags := 0
					if farr[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array and not (farr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).is_empty():
						f_flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
					am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, farr, [], {}, f_flags)
					var fmk := "f0|%s" % pname
					if not _mats.has(fmk):
						_mats[fmk] = KFruit.material(pr["fruit"] as Dictionary, {"tree_wind_power": float(pr.get("wind_power", 0.12)), "dist_range": Vector2(0.0, FRUIT_HERO_R)})
					am.surface_set_material(am.get_surface_count() - 1, _mats[fmk] as Material)
			if keep_surf >= 0 and old_m != null and keep_surf < old_m.get_surface_count():
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, old_m.surface_get_arrays(keep_surf))
				var km := old_m.surface_get_material(keep_surf)
				if km != null:
					am.surface_set_material(am.get_surface_count() - 1, km)
			flat_protos[pkey] = am
			touched[sp] = true
			st["protos"] = int(st["protos"]) + 1
	st["species"] = touched.size()
	return st


## Format-C swap helper for nested flora tables (`rs_flora`, `cd_flora_and_landforms`, `sr_flora_and_landforms`
## storing `nested_protos[sp][stage_name] = ArrayMesh`, AND `eh_flora_and_landforms`, `gp_flora_and_landforms`,
## `nc_flora_and_traps` storing `nested_protos[sp] = Array[ArrayMesh]` of length 5).
## `keep_extra_surfaces` maps `<species> -> {"surface": idx, "y_lift": float, "min_stage": int}`.
static func swap_nested_stage_meshes(nested_protos: Dictionary, spec: PackedStringArray, ns: String, seed: int = 7, keep_extra_surfaces: Dictionary = {}) -> Dictionary:
	var pfx := _ns_norm(ns)
	var keys := keys_for(spec, pfx)
	var st := {"species": 0, "protos": 0}
	if keys.is_empty():
		return st
	var touched := {}
	for sp: String in keys:
		if not nested_protos.has(sp):
			continue
		var entry: Variant = nested_protos[sp]
		var is_dict := entry is Dictionary
		var is_arr := entry is Array
		if not is_dict and not is_arr:
			continue
		var keep_cfg: Dictionary = keep_extra_surfaces.get(sp, {})
		var keep_surf := int(keep_cfg.get("surface", -1))
		var y_lift := float(keep_cfg.get("y_lift", 0.0))
		var min_stage := int(keep_cfg.get("min_stage", 0))
		for si: int in STAGE_NAMES.size():
			var stg: String = STAGE_NAMES[si]
			var old_m: ArrayMesh = null
			if is_dict:
				var d := entry as Dictionary
				if not d.has(stg):
					continue
				old_m = d[stg] as ArrayMesh
			else:
				var a := entry as Array
				if si >= a.size():
					continue
				old_m = a[si] as ArrayMesh
			var pname := "%s%s%s" % [pfx, sp, "" if stg == "mature" else ("@" + stg)]
			var vs: Array = KLPlantLib.variants(pname, seed, 1, 3, true)
			if vs.is_empty():
				continue
			var v: Dictionary = vs[0]
			var meshes: Array = v["meshes"]
			var lod_i := 0 if (stg == "seedling" or stg == "sapling") else mini(1, meshes.size() - 1)
			var src_m := meshes[lod_i] as ArrayMesh
			if src_m == null or src_m.get_surface_count() == 0:
				continue
			var am := ArrayMesh.new()
			var arr := src_m.surface_get_arrays(0)
			if absf(y_lift) > 0.0001:
				var vx: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
				for vi in vx.size():
					vx[vi].y += y_lift
				arr[Mesh.ARRAY_VERTEX] = vx
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			if v.get("material") is Material:
				am.surface_set_material(0, v["material"] as Material)
			var pr := KLPlantLib.preset(pname)
			if fruit_on_for(sp) and int(v.get("fruit_count", 0)) > 0 and pr.has("fruit"):
				var fms: Array = v.get("fruit_meshes", [])
				var fm := (fms[0] as ArrayMesh) if not fms.is_empty() else null
				if fm != null and fm.get_surface_count() > 0:
					var farr := fm.surface_get_arrays(0)
					if absf(y_lift) > 0.0001:
						var fvx: PackedVector3Array = (farr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
						for fvi in fvx.size():
							fvx[fvi].y += y_lift
						farr[Mesh.ARRAY_VERTEX] = fvx
					var f_flags := 0
					if farr[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array and not (farr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).is_empty():
						f_flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
					am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, farr, [], {}, f_flags)
					var fmk := "f0|%s" % pname
					if not _mats.has(fmk):
						_mats[fmk] = KFruit.material(pr["fruit"] as Dictionary, {"tree_wind_power": float(pr.get("wind_power", 0.12)), "dist_range": Vector2(0.0, FRUIT_HERO_R)})
					am.surface_set_material(am.get_surface_count() - 1, _mats[fmk] as Material)
			if keep_surf >= 0 and si >= min_stage and old_m != null and keep_surf < old_m.get_surface_count():
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, old_m.surface_get_arrays(keep_surf))
				var km := old_m.surface_get_material(keep_surf)
				if km != null:
					am.surface_set_material(am.get_surface_count() - 1, km)
			if is_dict:
				(entry as Dictionary)[stg] = am
			else:
				(entry as Array)[si] = am
			touched[sp] = true
			st["protos"] = int(st["protos"]) + 1
	st["species"] = touched.size()
	return st


## all three at once (the tests; a scene with no worker)
static func swap_protos(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray, seed: int, ns: String = "xa.", tiers: Array = DEFAULT_TIERS, part_flags: Dictionary = {}) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var st := adopt(protos, bake(plan(protos, by_species, keys, ns, tiers), seed), part_flags)
	st["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return st


## how many cards are painted at once at the most (and never on the last two processors)
const PAINTERS := 6


## the variants' far cards, cards: [[the dictionary to fill, the species' key, the variant's number, the variant, with its fruit], ...]. Each gets
## {albedo_image, normal_depth_image, base material, bound_center, bound_radius, grid_n, tile_px}, read from the disk cache or painted from the variant's
## coarsest LOD split into wood and leaves (the baker reads one image a part through the part's own UVs, and multiplies vertex colours in: KLPLANT's
## colours are flags, so both parts are white). SEVERAL AT ONCE (2026-12-27): one takes a second or two of a processor, and since a wood is not one tree
## (variant_of) a first start has well over a hundred. Reading, the parts and keeping, which share tables with all else, stay on the thread that asks
static func _bake_cards(cards: Array, seed: int) -> void:
	var trees := not KLPlantLib.old_light()
	var todo: Array = []
	for c: Array in cards:
		var key := str(c[1])
		var v: Dictionary = c[3]
		var pname := key if str(_split_ns_key(key)[0]) != "" else ("xa." + key)
		var pr := KLPlantLib.far_preset(pname)
		var dk := KLPlantLib._disk_key(pname, pr, seed, 3)
		var f_suf := "_f1" if (bool(c[4]) and int(v.get("fruit_count", 0)) > 0) else ""
		var cp := "%s%s_v%d_imp%d_%d_c%d%s" % [KLPlantLib.DISK_DIR, dk, int(c[2]), IMP_GRID, IMP_TILE, IMP_VER, f_suf] if dk != "" else ""
		if trees and cp != "":
			var from := _painted_from(pr)
			cp = "" if from == "" else "%s%s_v%d_card%d_%d_c%d_%s%s" % [KLPlantLib.DISK_DIR, dk, int(c[2]), IMP_GRID, IMP_TILE, IMP_VER_TREE, from, f_suf]
		if _card_read(cp, trees, c[0]):
			continue
		var meshes: Array = v["meshes"]
		var fms: Array = v.get("fruit_meshes", [])
		var parts := _impostor_parts(meshes[mini(IMP_LOD, meshes.size() - 1)], pr, (fms[1] as Mesh) if (bool(c[4]) and fms.size() >= 2) else null, trees)
		if not parts.is_empty():
			todo.append([c[0], cp, parts])
	var next := [0]
	var mx := Mutex.new()
	var paint := func() -> void:
		while true:
			mx.lock()
			var i := int(next[0])
			next[0] = i + 1
			mx.unlock()
			if i >= todo.size() or KWorkers.cancelled():      # (cancelled: the game is closing; what is left has no card and is not kept)
				return
			(todo[i][0] as Dictionary).merge(KImpostor.bake_octahedral(todo[i][2], IMP_GRID, IMP_TILE, trees))
	var others: Array[Thread] = []
	for i in clampi(mini(OS.get_processor_count() - 3, todo.size() - 1), 0, PAINTERS - 1):
		var th := Thread.new()
		if th.start(paint) == OK:
			others.append(th)
	paint.call()
	for th: Thread in others:
		th.wait_to_finish()
	for t: Array in todo:
		_card_keep(t[0], t[1], (t[2] as Array)[0], trees)


## one variant's card (the tests)
static func _bake_impostor(key: String, seed: int, vi: int, v: Dictionary, with_fruit: bool = false) -> Dictionary:
	var out := {}
	_bake_cards([[out, key, vi, v, with_fruit]], seed)
	return out


## a card from the disk cache into `out`; false: not there
static func _card_read(cp: String, trees: bool, out: Dictionary) -> bool:
	if cp == "" or not FileAccess.file_exists(cp + ".json"):
		return false
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp + ".json"))
	var want_cook := OS.get_environment("KRATOR_IMPOSTOR_PACK") != "0" and KratorKmat.vram_mode() != "none"
	var alb_p := ProjectSettings.globalize_path(cp + ".alb.png")
	var nd_p := ProjectSettings.globalize_path(cp + ".nd.png")
	var ai := KratorCook.image_file(alb_p, "data" if trees else "albedo") if want_cook else Image.load_from_file(alb_p)
	var ni := KratorCook.image_file(nd_p, "data") if want_cook else Image.load_from_file(nd_p)
	if not (meta is Dictionary) or ai == null or ni == null:
		return false
	var m: Dictionary = meta
	var bc: Array = m["c"]
	out.merge(KImpostor._assemble_impostor_resources(ai, ni, IMP_GRID, IMP_TILE, Vector3(bc[0], bc[1], bc[2]), float(m["r"]), int(m["occ"]), trees))
	if trees:
		_paint_told(out, float(m["k"]), Vector3(m["l"][0], m["l"][1], m["l"][2]))
	out.erase("albedo_image")
	out.erase("normal_depth_image")
	out["cached"] = true
	return true


## a card just painted: its shader told what the picture does not say (told: the first of its parts), and into the disk cache
static func _card_keep(out: Dictionary, cp: String, told: Dictionary, trees: bool) -> void:
	if out.is_empty():
		return
	var gain := float(told.get("gain", 1.0))
	var leaf_c: Vector3 = told.get("leaf_c", Vector3.ONE * 0.2)
	if trees:
		_paint_told(out, gain, leaf_c)
	if cp == "":
		out.erase("albedo_image")
		out.erase("normal_depth_image")
		return
	var ai: Image = (out["albedo_image"] as Image).duplicate()
	var ni: Image = (out["normal_depth_image"] as Image).duplicate()
	ai.clear_mipmaps()
	ni.clear_mipmaps()
	DirAccess.make_dir_recursive_absolute(KLPlantLib.DISK_DIR)
	ai.save_png(cp + ".alb.png")
	ni.save_png(cp + ".nd.png")
	var c: Vector3 = out["bound_center"]
	var f := FileAccess.open(cp + ".json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"c": [c.x, c.y, c.z], "r": out["bound_radius"], "occ": out["occupied_views"], "k": gain, "l": [leaf_c.x, leaf_c.y, leaf_c.z]}))
	out.erase("albedo_image")
	out.erase("normal_depth_image")


static func _paint_told(imp: Dictionary, gain: float, leaf_c: Vector3) -> void:
	(imp["material"] as ShaderMaterial).set_shader_parameter("gain", gain)
	(imp["material"] as ShaderMaterial).set_shader_parameter("leaf_c", leaf_c)


## the colour of a crown's leaves on the whole (linear, in their tint), by which the shaders hold them to the land's (lib/land_green). As the near tree
## reads it (realistic_tree.gdshader): the picture at four texels a cell, of the texels that are drawn there (cover over cut), at ten points of each of
## the tree's leaves (uv: three to a triangle)
static func _leaves_mean(tex: Texture2D, cells: float, uv: PackedVector2Array, tint: Color, cut: float) -> Vector3:
	var t := tint.srgb_to_linear()
	var img := tex.get_image() if tex != null else null
	if img == null or img.is_empty() or uv.is_empty():
		return Vector3(t.r, t.g, t.b) * 0.2
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if not img.has_mipmaps():
		img.generate_mipmaps()
	var lod := clampi(roundi(log(float(mini(img.get_width(), img.get_height())) / maxf(1.0, cells)) / log(2.0)) - 2, 0, img.get_mipmap_count())
	var w := maxi(1, img.get_width() >> lod)
	var h := maxi(1, img.get_height() >> lod)
	var d := img.get_data().slice(img.get_mipmap_offset(lod), img.get_mipmap_offset(lod) + w * h * 4)
	var lin := PackedFloat32Array()
	lin.resize(256)
	for i in 256:
		lin[i] = Color(i / 255.0, 0.0, 0.0).srgb_to_linear().r
	var shown := Vector4.ZERO
	var any := Vector4.ZERO
	for i in uv.size() / 3:
		var o := uv[i * 3]
		var e1 := (uv[i * 3 + 1] - o) * 0.25
		var e2 := (uv[i * 3 + 2] - o) * 0.25
		for a in 4:
			for b in 4 - a:
				var q := o + e1 * (a + 0.33) + e2 * (b + 0.33)
				var at := (clampi(int(q.y * h), 0, h - 1) * w + clampi(int(q.x * w), 0, w - 1)) * 4
				var c := Vector4(lin[d[at]], lin[d[at + 1]], lin[d[at + 2]], 1.0)
				any += c
				if d[at + 3] >= cut * 255.0:
					shown += c
	var m := shown if shown.w > 0.0 else any
	return Vector3(m.x * t.r, m.y * t.g, m.z * t.b) / m.w


## what a preset's card is painted from: eight letters of its two pictures' own content ("" while one is missing or still an LFS pointer)
static var _pic_md5 := {}
static func _painted_from(pr: Dictionary) -> String:
	var sum := ""
	for id: String in [str(pr.get("bark", "bark.smooth")), str(pr.get("leaf", "card.orchard.small"))]:
		if not _pic_md5.has(id):
			var root := ProjectSettings.globalize_path("res://").path_join("..")
			var found := ""
			for p: String in ([KratorCook.resolve_lfs_path(root.path_join(id))] if id.contains("/")
					else [root.path_join("core/materials/library/%s/albedo.jpg" % id), root.path_join("core/materials/library/%s/albedo.png" % id)]):
				if FileAccess.file_exists(p) and FileAccess.get_size(p) > 2048:
					found = KratorCook.file_md5(p)
					break
			_pic_md5[id] = found
		if str(_pic_md5[id]) == "":
			return ""
		sum += str(_pic_md5[id])
	return sum.md5_text().left(8)


## a tint as the shader ends up with it (linear), written back as a picture's colour: a Color given to a source_color uniform is taken as
## sRGB, a Vector3 as it is
static func _tint_painted(v: Variant) -> Color:
	if v is Color:
		return v
	var t: Vector3 = v
	return Color(t.x, t.y, t.z).linear_to_srgb()


## the baker's parts from one KLPLANT mesh: the wood (COLOR (1, 0, 0)) with the bark's albedo through its own UVs, the
## leaves with their UVs moved into their atlas cell (realistic_tree.gdshader's KRATOR 3 / KRATOR 12), each in its preset's tint.
## trees: for shaders/tree_card.gdshader: both in the tints the tree's own shader has them in
static func _impostor_parts(mesh: Mesh, pr: Dictionary, fruit_mesh: Mesh = null, trees := false) -> Array:
	var cells := 3.0 if int(pr.get("leaf_cells", 9)) == 9 else 1.0
	var psh: Dictionary = pr.get("shader", {})
	var uv_mode := int(psh.get("leaf_uv_mode", 0))
	var flip_v := bool(psh.get("leaf_flip_v", true))
	var wv := PackedVector3Array(); var wn := PackedVector3Array(); var wu := PackedVector2Array()
	var lv := PackedVector3Array(); var ln := PackedVector3Array(); var lu := PackedVector2Array()
	for si in mesh.get_surface_count():
		var arr: Array = mesh.surface_get_arrays(si)
		var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nx: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var ux: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var cx: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var nt := ix.size() / 3 if not ix.is_empty() else vx.size() / 3
		for ti in nt:
			var i0 := ix[ti * 3] if not ix.is_empty() else ti * 3
			var c0: Color = cx[i0] if i0 < cx.size() else Color(0, 0, 0)
			var wood := c0.r > 0.99 and c0.g < 0.01 and c0.b < 0.01
			for q in 3:
				var ii := ix[ti * 3 + q] if not ix.is_empty() else ti * 3 + q
				var n: Vector3 = nx[ii] if ii < nx.size() else Vector3.UP
				var uv: Vector2 = ux[ii] if ii < ux.size() else Vector2.ZERO
				if wood:
					wv.append(vx[ii]); wn.append(n); wu.append(uv)
				else:
					var ci := floorf(c0.b * 8.0 + 0.5)
					var auv: Vector2
					if uv_mode == 1:
						auv = Vector2(clampf(uv.y, 0.003, 0.997), clampf(uv.x, 0.003, 0.997))
					elif uv_mode == 2:
						var ri := int(fmod(ci, 3.0))
						var r0 := Rect2(0.185, 0.030, 0.620, 0.490) if ri == 0 else (Rect2(0.015, 0.440, 0.473, 0.528) if ri == 1 else Rect2(0.496, 0.440, 0.486, 0.510))
						auv = r0.position + Vector2(clampf(uv.x, 0.004, 0.996), clampf(1.0 - uv.y, 0.004, 0.996)) * r0.size
					else:
						var cell := Vector2(fmod(ci, cells), floorf(ci / cells))
						var cuv := Vector2(clampf(uv.x, 0.002, 0.998), clampf(1.0 - uv.y if flip_v else uv.y, 0.002, 0.998))
						auv = (cell + cuv) / cells
					lv.append(vx[ii]); ln.append(n); lu.append(auv)
	var out: Array = []
	var bark := str(pr.get("bark", "bark.smooth"))
	var bt: Color
	var lt: Color
	if trees:
		var pbt: Color = pr.get("bark_tint", Color.WHITE)
		var plt: Color = pr.get("tint", Color.WHITE)
		bt = _tint_painted(psh.get("trunk_tint", Vector3(pbt.r, pbt.g, pbt.b)))
		lt = _tint_painted(psh.get("leaf_tint", Vector3(plt.r, plt.g, plt.b)))
	var leaf_tex := KLPlantLib._leaf_tex(str(pr.get("leaf", "card.orchard.small")))
	var leaf_cells := 1.0 if uv_mode == 1 else (2.0 if uv_mode == 2 else cells)
	var leaf_c := Vector3.ZERO
	var gain := 1.0
	if trees:
		leaf_c = _leaves_mean(leaf_tex, leaf_cells, lu, lt, KImpostor.cut_at(float(psh.get("leaf_alpha_scissors_threshold", 0.4)), KLPlantLib.preset_cut_far(pr), 0.0))
		var ll := lt.srgb_to_linear()
		var bl := bt.srgb_to_linear()
		gain = maxf(1.0, maxf(maxf(maxf(ll.r, ll.g), ll.b), maxf(maxf(bl.r, bl.g), bl.b)))
		lt = Color(ll.r / gain, ll.g / gain, ll.b / gain).linear_to_srgb()
		bt = Color(bl.r / gain, bl.g / gain, bl.b / gain).linear_to_srgb()
	else:
		bt = psh.get("trunk_tint", pr.get("bark_tint", Color.WHITE))
		lt = (psh.get("leaf_tint", pr.get("tint", Color.WHITE)) as Color) * IMP_LEAF_K
	for part: Array in [[wv, wn, wu, KLPlantLib._leaf_tex(bark, float(pr.get("bark_con", 1.0)), float(pr.get("bark_sat", 1.0))), bt, 0.0, 0.0, 1.0],
			[lv, ln, lu, leaf_tex, lt, float(psh.get("leaf_alpha_scissors_threshold", 0.4)) if trees else 0.4, 1.0, leaf_cells]]:
		if (part[0] as PackedVector3Array).is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = part[0]
		a[Mesh.ARRAY_NORMAL] = part[1]
		a[Mesh.ARRAY_TEX_UV] = part[2]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var tex: Texture2D = part[3]
		out.append({"mesh": am, "image": tex.get_image() if tex != null else null, "tint": part[4], "alpha_cut": part[5],
			"leaf": part[6], "cells": part[7], "cut_far": KLPlantLib.preset_cut_far(pr), "dome_center": Vector3.ZERO, "dome_k": 0.0})
	if fruit_mesh != null and fruit_mesh.get_surface_count() > 0:
		var farr := fruit_mesh.surface_get_arrays(0)
		var fcol: PackedColorArray = farr[Mesh.ARRAY_COLOR]
		var fsrgb := PackedColorArray()
		fsrgb.resize(fcol.size())
		for ci in fcol.size():
			fsrgb[ci] = Color(fcol[ci].r / gain, fcol[ci].g / gain, fcol[ci].b / gain).linear_to_srgb()
		var fa := []
		fa.resize(Mesh.ARRAY_MAX)
		fa[Mesh.ARRAY_VERTEX] = farr[Mesh.ARRAY_VERTEX]
		fa[Mesh.ARRAY_NORMAL] = farr[Mesh.ARRAY_NORMAL]
		fa[Mesh.ARRAY_TEX_UV] = farr[Mesh.ARRAY_TEX_UV]
		fa[Mesh.ARRAY_COLOR] = fsrgb
		fa[Mesh.ARRAY_INDEX] = farr[Mesh.ARRAY_INDEX]
		var fam := ArrayMesh.new()
		fam.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fa)
		out.append({"mesh": fam, "image": null, "tint": Color.WHITE, "alpha_cut": 0.0,
			"dome_center": Vector3.ZERO, "dome_k": 0.0})
	if not out.is_empty():
		out[0]["gain"] = gain
		out[0]["leaf_c"] = leaf_c
	return out


## an impostor at a prototype's scale: its quad and a copy of its material with the bounds scaled (the textures shared), the leaf's
## light as the near tree's own material (tree_mat, at the same scale) has it
static func _imp_material(imp: Dictionary, s: float, tree_mat: ShaderMaterial = null) -> Array:
	var ck := "imp|%d|%.3f|%d" % [(imp["albedo_tex"] as Object).get_instance_id(), s, tree_mat.get_instance_id() if tree_mat != null else 0]
	if _mats.has(ck):
		return _mats[ck]
	var m := (imp["material"] as ShaderMaterial).duplicate() as ShaderMaterial
	var c: Vector3 = imp["bound_center"]
	var r := float(imp["bound_radius"])
	m.set_shader_parameter("bound_center", c * s)
	m.set_shader_parameter("bound_radius", r * s)
	if tree_mat != null and m.shader == KImpostor.TREE_SHADER:
		for k: String in IMP_COPY:
			var pv: Variant = tree_mat.get_shader_parameter(k)
			if pv != null:
				m.set_shader_parameter(k, pv)
	var q := KImpostor._build_impostor_quad_mesh(m, c * s, r * s)
	_mats[ck] = [q, m]
	return _mats[ck]


## the far tier's split, on the lattice's worker: each swapped mid prototype's trees past imp_r() move to its impostor
static func far_key(far: Dictionary, pkey: String, d: float) -> String:
	return str(far[pkey]) if d > imp_r() and far.has(pkey) else pkey


static func _tri_count(m: Mesh) -> int:
	var n := 0
	for si in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(si)
		var ix: Variant = arr[Mesh.ARRAY_INDEX]
		if ix is PackedInt32Array and (ix as PackedInt32Array).size() > 0:
			n += (ix as PackedInt32Array).size() / 3
		else:
			n += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n


## a copy of a mesh with every vertex (and any CUSTOM0.xyz attach pivot) scaled about the root
static func _scale_mesh(m: Mesh, s: float) -> ArrayMesh:
	var out := ArrayMesh.new()
	for si in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(si)
		var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in vx.size():
			vx[i] *= s
		arr[Mesh.ARRAY_VERTEX] = vx
		var flags := 0
		if arr[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array and not (arr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).is_empty():
			var cu := (arr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).duplicate()
			var nc := cu.size() / 4
			for i in nc:
				cu[i * 4] *= s
				cu[i * 4 + 1] *= s
				cu[i * 4 + 2] *= s
			arr[Mesh.ARRAY_CUSTOM0] = cu
			flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
	return out
