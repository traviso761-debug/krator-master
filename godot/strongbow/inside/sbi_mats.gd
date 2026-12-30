extends RefCounted
## STRONGBOW ARCOLOGY INTERIOR MATERIALS (Scrap Xanadu + Ancient Shell + Refuge + 800-Year Burned Run).
## Built over sanctum/sn_mats.gd using ONLY pulled PBR library sets in core/materials/library/ and
## core/materials/patterns/xanadu/ — zero flat kids'-show pastels! Every colour sits on real worn plaster,
## glazed tile, dressed verdigris copper, cast bronze, carved cedar, or scorched masonry.

const S := "res://strongbow/inside/shaders/"
const PAT := "../patterns/xanadu/"
const SbiScript := preload("res://strongbow/inside/sbi_script.gd")

const SPEC := {
	# ---- Ancient shell (seamless, pale, exact, dead strips)
	"sb.anc":       {"lib": "metal.ancient.white.macro", "tile": 3.4, "metal": 0.12, "tint": "e8e5dc", "sat": 0.25, "rough_mul": 0.82, "macro_k": 0.22, "nscale": 0.22},
	"sb.anc.pan":   {"s": "sn_floor", "lib": "metal.ancient.white.macro", "lib2": "concrete.ancient", "tile": 3.2, "slab": Vector2(1.8, 1.2), "tint": "ece9df", "vary": 0.10, "rough_mul": 0.78, "joint": 0.016, "joint_metal": 0.1, "joint_col": Vector3(0.08, 0.08, 0.08)},
	"sb.anc.dark":  {"lib": "metal.ancient", "tile": 2.4, "metal": 0.42, "tint": "767c80", "sat": 0.18, "rough_mul": 0.75, "macro_k": 0.28},
	"sb.anc.conc":  {"lib": "concrete.ancient", "tile": 3.6, "tint": "bebcb5", "sat": 0.15, "macro_k": 0.45, "nscale": 0.45},
	"sb.anc.dead":  {"lib": "stone.obsidian", "tile": 1.6, "tint": "22262a", "rough_mul": 0.42, "nscale": 0.05},    # dead light strip: darker than what it lit!
	"sb.anc.glow":  {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.45, 0.82, 0.92), "energy": 2.2, "tile": 1.0, "rim": 0.75, "lit": 1.0},  # rare surviving strip in deepest vault

	# ---- Scrap Xanadu (PLAN-SCRAP.md: ordered courses, verdigris drums, bronze collars, dressed girders, cholet frames)
	"sb.wash":      {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "ece2cf", "macro_k": 0.36, "nscale": 0.42, "calm": 0.28, "spec": 0.24},
	"sb.wash.warm": {"lib": "plaster.ochre", "tile": 2.8, "tint": "e8d4b0", "macro_k": 0.38, "nscale": 0.38, "spec": 0.26},
	"sb.red":       {"lib": "plaster.limewash.red", "tile": 2.4, "tint": "b03628", "gain": 0.95, "sat": 0.82, "macro_k": 0.45, "nscale": 0.48, "spec": 0.25},
	"sb.maroon":    {"lib": "plaster.limewash.red", "tile": 2.4, "tint": "76221c", "gain": 0.85, "sat": 0.72, "macro_k": 0.42, "nscale": 0.48, "spec": 0.25},
	"sb.ind":       {"lib": "plaster.limewash.red", "tile": 2.6, "tint": "26447c", "gain": 1.05, "sat": 0.78, "macro_k": 0.38, "nscale": 0.42, "spec": 0.26},
	"sb.teal":      {"lib": "tile.kashi.teal_relief", "tile": 1.1, "tint": "c4ece8", "gain": 0.92, "rough_mul": 0.58, "nscale": 0.65, "macro_k": 0.25},
	"sb.turq":      {"lib": "tile.muqarnas.turquoise", "tile": 1.3, "tint": "b8e4e0", "gain": 0.88, "rough_mul": 0.62, "nscale": 0.65, "macro_k": 0.25},
	"sb.ochre":     {"lib": "plaster.ochre", "tile": 2.4, "tint": "d49434", "gain": 0.95, "sat": 0.85, "macro_k": 0.42, "nscale": 0.42, "spec": 0.28},
	"sb.twig":      {"lib": "band.xanadu.twig", "tile": 0.95, "tint": "7c3026", "gain": 0.95, "nscale": 1.15, "macro_k": 0.30, "spec": 0.22},
	"sb.ganch":     {"lib": "plaster.ganch.carved", "tile": 1.5, "tint": "efe6d6", "sat": 0.15, "nscale": 0.85, "macro_k": 0.18},
	"sb.yes":       {"lib": "stone.stucco.yeseria", "tile": 1.8, "tint": "e4d8c4", "sat": 0.22, "nscale": 0.90, "macro_k": 0.24},

	# ---- Reclaimed metals & cable
	"sb.verd":      {"lib": "metal.bronze.verdigris", "tile": 2.0, "metal": 0.38, "tint": "9cd4c4", "gain": 0.92, "macro_k": 0.32, "nscale": 0.28, "calm": 0.55},
	"sb.brz":       {"both": true, "lib": "metal.bronze.cast", "tile": 1.2, "metal": 0.68, "tint": "cca46a", "gain": 0.95, "rough_mul": 0.72, "rough_add": 0.10, "nscale": 0.32, "macro_k": 0.30},
	"sb.brz.l":     {"both": true, "lib": "metal.bronze.cast", "tile": 1.2, "metal": 0.55, "tint": "d4ae72", "gain": 1.05, "rough_mul": 0.75, "rough_add": 0.12, "nscale": 0.25, "cast": false},
	"sb.gilt":      {"lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.78, "tint": "e2be84", "gain": 0.92, "sat": 0.78, "rough_mul": 0.72, "rough_add": 0.14, "nscale": 0.28, "macro_k": 0.35},
	"sb.girder":    {"lib": "metal.iron.pitted", "tile": 1.6, "metal": 0.55, "tint": "46585c", "gain": 0.85, "sat": 0.45, "rough_mul": 0.78, "nscale": 0.45},
	"sb.cable":     {"lib": "metal.pewter", "tile": 0.5, "metal": 0.72, "tint": "8a9096", "rough_mul": 0.62, "nscale": 0.35, "cast": false},
	"sb.iron":      {"both": true, "lib": "metal.iron.pitted", "tile": 1.0, "metal": 0.62, "tint": "928e92", "gain": 1.25, "rough_mul": 0.58, "nscale": 0.62, "macro_k": 0.30},
	"sb.silver":    {"both": true, "lib": "metal.pewter", "tile": 0.8, "metal": 0.85, "tint": "dde2e6", "gain": 1.35, "rough_mul": 0.55, "nscale": 0.18},

	# ---- Xanadu patterns (ceilings, dadoes, carpets, banners)
	"sb.tile":      {"lib": PAT + "zellige-star", "tile": 1.1, "tint": "d8d4cc", "sat": 0.85, "gain": 0.85, "rough_mul": 0.58, "nscale": 0.45},
	"sb.haft":      {"lib": PAT + "haft-rangi", "tile": 1.4, "tint": "dcd8d0", "sat": 0.88, "gain": 0.86, "rough_mul": 0.58, "nscale": 0.42},
	"sb.coff":      {"lib": PAT + "coffer-ceiling", "tile": 1.5, "tint": "d4c4b0", "sat": 0.78, "gain": 0.78, "nscale": 0.75},
	"sb.mgilt":     {"lib": PAT + "mughal-gilt-ceiling", "tile": 1.8, "tint": "e2cca8", "sat": 0.80, "gain": 0.82, "metal": 0.25, "rough_mul": 0.78, "nscale": 0.68},
	"sb.stripe":    {"both": true, "lib": PAT + "cholet-pangden-stripe", "tile": 1.1, "tint": "d8c8be", "sat": 0.85, "gain": 0.80, "nscale": 0.55, "spec": 0.16},
	"sb.broc":      {"both": true, "lib": PAT + "khalat-wheel-brocade", "tile": 1.0, "tint": "cbb8a4", "sat": 0.80, "gain": 0.82, "nscale": 0.50, "spec": 0.20},
	"sb.rug":       {"lib": "cloth.rug.temple", "tile": 2.0, "tint": "c88a76", "sat": 0.75, "gain": 0.82, "nscale": 0.65, "spec": 0.14},
	"sb.rug.b":     {"lib": "cloth.rug.saf", "tile": 1.8, "tint": "96a8b8", "sat": 0.65, "gain": 0.78, "nscale": 0.65, "spec": 0.14},
	"sb.sack":      {"both": true, "lib": "cloth.canvas", "tile": 0.8, "tint": "c0b092", "nscale": 0.90, "spec": 0.12},
	"sb.felt":      {"both": true, "lib": "cloth.felt.boiled", "tile": 1.0, "tint": "6e645c", "nscale": 0.70, "spec": 0.12},
	"sb.linen":     {"both": true, "lib": "cloth.cotton.muslin", "tile": 1.1, "tint": "dfd5c2", "rough_add": 0.18, "spec": 0.14},
	"sb.rope.m":    {"lib": "fibre.rope", "tile": 0.30, "tint": "7e2620", "sat": 0.85, "nscale": 1.1, "spec": 0.18},   # maroon hauling rope
	"sb.rope.y":    {"lib": "fibre.rope", "tile": 0.30, "tint": "342c28", "sat": 0.25, "nscale": 1.1, "spec": 0.18},   # black yak hair (King's Rope)

	# ---- Wood & stone floors (clean oiled timber for benches/tables/handrails; carved moorish only for accent panels!)
	"sb.wood":      {"lib": "wood.timber", "tile": 1.6, "tint": "9e724a", "gain": 0.92, "rough_mul": 0.74, "nscale": 0.45, "macro_k": 0.25},
	"sb.wood.d":    {"lib": "wood.plank.smoked", "tile": 1.5, "tint": "5e4230", "gain": 0.88, "rough_mul": 0.72, "nscale": 0.48, "macro_k": 0.25},
	"sb.wood.carve":{"lib": "wood.cedar.moorish", "tile": 1.5, "tint": "9c6c4a", "gain": 0.92, "rough_mul": 0.75, "nscale": 0.45, "macro_k": 0.25},
	"sb.timber":    {"lib": "wood.timber", "tile": 1.6, "tint": "ccb492", "gain": 1.05, "rough_mul": 0.82, "nscale": 0.55},    # new swept planks
	"sb.beam":      {"lib": "wood.beam", "tile": 1.5, "tint": "785e4c", "gain": 0.78, "rough_mul": 0.85, "nscale": 0.65},
	"sb.trav":      {"lib": "stone.travertine", "tile": 2.4, "tint": "e6dcc8", "macro_k": 0.42, "nscale": 0.48},
	"sb.sand":      {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "d6c2a2", "macro_k": 0.45, "nscale": 0.55},
	"sb.flag":      {"lib": "stone.flag.basalt", "tile": 2.4, "tint": "9e968e", "rough_mul": 0.96, "rough_add": 0.08, "nscale": 0.75, "macro_k": 0.48},
	"sb.f.board":   {"s": "sn_floor", "lib": "wood.timber", "tile": 1.6, "slab": Vector2(0.26, 3.2), "grain": 1.0, "tint": "8a6a50", "gain": 0.90, "rough_mul": 0.74, "rough_add": 0.08, "vary": 0.26, "joint": 0.005, "joint_metal": 0.0, "joint_col": Vector3(0.02, 0.015, 0.012)},
	"sb.f.trav":    {"s": "sn_floor", "lib": "stone.travertine", "lib2": "stone.marble.calacatta", "tile": 2.4, "slab": Vector2(1.6, 1.2), "tint": "e6dcc8", "rough_mul": 0.78, "rough_add": 0.06, "vary": 0.12, "joint": 0.005, "joint_metal": 0.0, "joint_col": Vector3(0.32, 0.28, 0.24)},
	"sb.f.court":   {"lib": "stone.flag.basalt", "tile": 2.6, "tint": "8c867e", "rough_mul": 0.96, "rough_add": 0.08, "nscale": 0.72, "macro_k": 0.52},
	"sb.f.white":   {"s": "sn_floor", "lib": "metal.ancient.white.macro", "tile": 2.4, "slab": Vector2(1.2, 1.2), "tint": "f0ede4", "rough_mul": 0.52, "vary": 0.05, "joint": 0.008, "joint_metal": 0.0, "joint_col": Vector3(0.18, 0.18, 0.18)},
	"sb.soil":      {"lib": "ground.fellfield.fines", "tile": 2.0, "tint": "6a5440", "nscale": 0.90, "macro_k": 0.50},
	"sb.leaf":      {"s": "sn_leaf", "lib": "card.crop.greens", "pin": 1.0, "back": 0.55, "tint": "7ea664"},
	"sb.fern":      {"s": "sn_leaf", "lib": "card.fern.porcelain", "pin": 1.0, "back": 0.60, "tint": "7ea272"},

	# ---- Refuge & 800-year Burned Run (soot, ash, charred timber, hasty mud walls, fragile crust)
	"sb.mud":       {"lib": "wall.barricade.earth_timber", "tile": 2.2, "tint": "9a846c", "nscale": 0.95, "macro_k": 0.55},
	"sb.scorch":    {"lib": "wall.limewash.scorched", "tile": 2.6, "tint": "544e4a", "sat": 0.25, "nscale": 0.85, "macro_k": 0.55, "rough_add": 0.12},
	"sb.char":      {"lib": "wood.tarred", "tile": 1.5, "tint": "3a3432", "sat": 0.22, "nscale": 1.05, "macro_k": 0.45, "rough_add": 0.14},
	"sb.ash":       {"lib": "ground.cinder", "tile": 2.2, "tint": "5c5652", "sat": 0.18, "nscale": 0.95, "macro_k": 0.55, "rough_add": 0.15},
	"sb.crust":     {"lib": "wood.plank.smoked", "tile": 1.4, "tint": "5c4e44", "sat": 0.35, "nscale": 1.05, "macro_k": 0.45, "rough_add": 0.12},
	"sb.f.ash":     {"lib": "ground.cinder", "tile": 2.4, "tint": "524c48", "sat": 0.20, "rough_mul": 0.98, "rough_add": 0.10, "nscale": 0.92, "macro_k": 0.55},
	"sb.rock":      {"lib": "rock.sandstone.red", "tile": 4.0, "tint": "a6684c", "nscale": 0.85, "macro_k": 0.55},
	"sb.mill":      {"lib": "stone.tuff.hewn", "tile": 1.2, "tint": "a49c92", "nscale": 0.85, "macro_k": 0.35},

	# ---- Flame lanterns, opal panes, electric avenue lamp, assay furnace coals
	"sb.flame":     {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.58, 0.22), "energy": 4.2, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"sb.opal":      {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.72, 0.38), "energy": 1.35, "tile": 0.8, "rim": 0.55, "lit": 1.0},
	"sb.coldlamp":  {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.62, 0.90, 1.0), "energy": 2.4, "tile": 0.6, "rim": 0.7, "lit": 1.0},
	"sb.elec":      {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.84, 0.90, 0.96), "energy": 2.8, "tile": 0.8, "rim": 0.6, "lit": 1.0},
	"sb.coals":     {"s": "sn_glow", "lib": "ground.cinder", "glow": Vector3(1.0, 0.34, 0.06), "energy": 4.8, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"sb.mirror":    {"lib": "metal.pewter", "tile": 1.4, "metal": 0.96, "tint": "f4f6f8", "gain": 1.35, "rough_mul": 0.06, "nscale": 0.02},
	"sb.chalk":     {"lib": "plaster.white_stucco_02", "tile": 0.8, "tint": "f4f0e4", "rough_add": 0.28, "nscale": 0.25},
	"sb.cup":       {"both": true, "lib": "ceramic.celadon.glazed", "tile": 0.5, "tint": "e8ece6", "rough_mul": 0.42, "nscale": 0.08},
	"sb.parch":     {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "kind": 1, "size": Vector2(0.46, 0.60), "edge": Vector4(0.045, 0.042, 0.038, 0.048), "pitch": 0.020, "high": 0.014, "ruled": 1.0, "cast": false},
}

static var frost_floor_mat: ShaderMaterial = null
static var stained_lobby_mat: ShaderMaterial = null
static var stained_dome_mat: ShaderMaterial = null


static func materials(m: RefCounted) -> void:
	if (m.get("added") as Dictionary).has("sb.anc"):
		return
	var keys: Array = []
	for k: String in SPEC:
		m.call("add", k, SPEC[k])
		keys.append(k)
	m.call("load_all", keys)

	# 1. Hall of the Device frost-tide floor shader
	var ff := ShaderMaterial.new()
	ff.shader = load(S + "sbi_frost_tide.gdshader")
	ff.set_shader_parameter("alb", m.call("tex", "stone.travertine", "albedo"))
	ff.set_shader_parameter("nrm", m.call("tex", "stone.travertine", "normal"))
	ff.set_shader_parameter("rgh", m.call("tex", "stone.travertine", "roughness"))
	ff.set_shader_parameter("centre", Vector3(0.0, 0.0, 33.5))
	ff.set_shader_parameter("frost_r", 2.05)
	frost_floor_mat = ff
	m.call("add", "sb.frost.floor", {"mat": ff, "gi": Color(0.54, 0.52, 0.48)})

	# 2. Un-thawing frosted Ancient vessel shader
	var fv := ShaderMaterial.new()
	fv.shader = load(S + "sbi_frost_vessel.gdshader")
	fv.set_shader_parameter("alb", m.call("tex", "metal.ancient.white.macro", "albedo"))
	fv.set_shader_parameter("nrm", m.call("tex", "metal.ancient.white.macro", "normal"))
	m.call("add", "sb.frost.vessel", {"mat": fv, "gi": Color(0.68, 0.74, 0.80)})

	# 3. Translucent stained sand & teal glass (Lobby west front)
	var sgl := ShaderMaterial.new()
	sgl.shader = load(S + "sbi_stained_glass.gdshader")
	sgl.set_shader_parameter("tint_a", Color(0.88, 0.72, 0.42))
	sgl.set_shader_parameter("tint_b", Color(0.16, 0.64, 0.62))
	sgl.set_shader_parameter("mix_b", 0.46)
	sgl.set_shader_parameter("alpha_base", 0.36)
	sgl.set_shader_parameter("sun_glow", 0.42)
	sgl.set_shader_parameter("pane_size", Vector2(1.4, 1.8))
	stained_lobby_mat = sgl
	m.call("add", "sb.glass.lobby", {"mat": sgl, "gi": Color(0.45, 0.52, 0.48), "cast": false})

	# 4. Translucent glass dome (Hall of the Device — clear warm skylight with subtle opal/amber tint)
	var sgd := ShaderMaterial.new()
	sgd.shader = load(S + "sbi_stained_glass.gdshader")
	sgd.set_shader_parameter("tint_a", Color(0.92, 0.94, 0.90))
	sgd.set_shader_parameter("tint_b", Color(0.80, 0.90, 0.88))
	sgd.set_shader_parameter("mix_b", 0.35)
	sgd.set_shader_parameter("alpha_base", 0.22)
	sgd.set_shader_parameter("sun_glow", 0.28)
	sgd.set_shader_parameter("pane_size", Vector2(1.1, 1.1))
	stained_dome_mat = sgd
	m.call("add", "sb.glass.dome", {"mat": sgd, "gi": Color(0.65, 0.72, 0.70), "cast": false})

	# 5. Lobby handprint core frieze shader
	var hp := ShaderMaterial.new()
	hp.shader = load(S + "sbi_handprints.gdshader")
	hp.set_shader_parameter("alb", m.call("tex", "metal.ancient.white.macro", "albedo"))
	hp.set_shader_parameter("nrm", m.call("tex", "metal.ancient.white.macro", "normal"))
	m.call("add", "sb.handprints", {"mat": hp, "gi": Color(0.58, 0.52, 0.48)})

	# 6. Canonical Xanadui abugida signs via SbiScript (ZERO English/Latin letters; unique text per door!)
	var sign_defs := {
		"sb.sign.devisers":        ["Rer Ḍiwāijarāl", "Saṭrāṅbo · Ṭīr Ṭhrī", "lacquer"],
		"sb.sign.licence":         ["Lāisens Geṭ", "Sulṭān Phibth", "lacquer"],
		"sb.sign.register":        ["Rejisṭar", "Weṭāl · Mārkāl", "lacquer"],
		"sb.sign.bazaar":          ["Saṭrāṅbo Bajār", "Ṭol · Liphṭ · Āse", "lacquer"],
		"sb.sign.lastlamp":        ["Lāsṭ Lamp", "Na-Lāiṭ Biyānḍ", "bronze"],
		"sb.sign.lastlamp.t3":     ["Ṭīr Ṭhrī Lāsṭ", "Guṭeḍ Riṅ · Na-Oyal", "bronze"],
		"sb.sign.lastlamp.cellar": ["Barnḍ Ran", "Ṭū Ḍram · Bīwer Phlor", "bronze"],
		"sb.sign.lastlamp.term":   ["Krašḍ Enḍ", "Ḍeḍ Lāin · Šiphṭiṅ Rib", "bronze"],
	}
	for k: String in sign_defs:
		var def: Array = sign_defs[k]
		var sm: Material = SbiScript.xanadui_sign_mat(str(def[0]), str(def[1]), str(def[2]))
		m.call("add", k, {"mat": sm, "gi": Color(0.35, 0.28, 0.20), "cast": false})


## Drive hour-dependent shaders: frost tide retreats by noon, creeps back out at night; stained glass darkens cleanly at night!
static func update_hour(hour: float, tenth_mirror := false) -> void:
	if frost_floor_mat != null:
		var warm_day := smoothstep(6.8, 11.8, hour) * (1.0 - smoothstep(17.5, 21.0, hour))
		var r := lerpf(4.55, 1.65, warm_day)
		frost_floor_mat.set_shader_parameter("frost_r", r)
		frost_floor_mat.set_shader_parameter("tenth_ring", 1.0 if tenth_mirror else 0.0)
	var day_k := smoothstep(5.8, 8.2, hour) * (1.0 - smoothstep(17.5, 19.5, hour))
	if stained_lobby_mat != null:
		var west_sun := smoothstep(12.2, 15.5, hour) * (1.0 - smoothstep(18.0, 19.8, hour))
		stained_lobby_mat.set_shader_parameter("sun_glow", lerpf(0.0, 0.58, west_sun))
		stained_lobby_mat.set_shader_parameter("day_lit", lerpf(0.14, 1.0, day_k))
	if stained_dome_mat != null:
		stained_dome_mat.set_shader_parameter("sun_glow", lerpf(0.0, 0.34, day_k))
		stained_dome_mat.set_shader_parameter("day_lit", lerpf(0.18, 1.0, day_k))
