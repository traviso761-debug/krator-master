# The shader library's hook table (godot/README.md, "The shader library"; GODOT-PLAN.md Phase 3). A material record's
# `hook` (core/materials/record KMAT, core/export's materials: 'world-uv', 'world-uv+cloth-sway', the biome kinds 'leaf',
# 'irid', ...) names library shaders; this resolves it to the includes in shaders/lib/, each the twin of one three.js
# hook. A hook nothing here knows is reported, never guessed.
class_name KHooks
extends RefCounted

const LIB := "res://shaders/lib/"

# id -> the include, the three.js hook it answers (the one in core/ first), the record fields it reads, and the spike
# shader that draws it today
const TABLE := {
	"world-uv": {"three": "core/materials/opt/69a-world-uv.js vWorldUV; settlements/girder/src/45-kit.js applyWorldUV; the biome hosts' ground layers (45-host-stage.js, via core/export EXPORT.groundLayers)",
		"fields": ["scale", "layers", "weights"], "drawn_by": ["library.gdshader", "ground.gdshader"]},
	"breakup": {"three": "core/materials/record/25-matlib-host.js KMAT.breakupHook", "fields": ["breakup"], "drawn_by": ["library.gdshader"]},
	"foliage": {"three": "core/biome/30-core-foliage.js BIO.foliageHook", "fields": ["sway", "options", "alphaTest"], "drawn_by": ["foliage.gdshader"]},
	"bark": {"three": "the biome kits' bark kinds (BIO.iridBarkMat, barkMat2, RIFT.farMat, SWLOW.farMat, the nhighlands bulbs); core/biome/42-core-export.js names them",
		"fields": ["kind", "options"], "drawn_by": ["bark.gdshader"]},
	"cloth-sway": {"three": "settlements/girder/src/45-kit.js applyClothSway (Voth's 45-kit.js the same; no core/ copy)", "fields": [], "drawn_by": []},
	"flag": {"three": "kits/ringsea/src/40-rs-core.js RS_AUX_GLSL, rsAuxVS (no core/ copy)", "fields": [], "drawn_by": []},
	"triplanar": {"three": "settlements/iziz/src/95i-iziz-interiors.js courtFinish (COURT_TRI: the court finishes on the catalog batch, which has no UVs)",
		"fields": ["triplanar"], "drawn_by": ["library.gdshader"]},
	"glass": {"three": "core/materials/22-materials.js MAT.glass onBeforeCompile (GLASS FRESNEL)", "fields": [], "drawn_by": ["glass_rim.gdshader (a next pass over transparent kit and KDoor glass: KDoor.glass_rim)"]},
	"coursing": {"three": "none yet: the TEX kind 'coursing' (core/materials/PLAN.md, From spiderbench) waits for its pilot", "fields": ["coursing"], "drawn_by": []},
	"water": {"three": "core/water/50-core-water-draw.js WATER.glsl, WATER.draw", "fields": ["(core/export's water section)"], "drawn_by": ["water.gdshader"]},
	"anim": {"three": "core/biome/35-core-anim.js BIO.animHook (the biome kits' fauna: orbit, flit, walk; flap, legs, billboard)",
		"fields": ["options", "(per instance: aP0.w, aP1)"], "drawn_by": ["anim.gdshader", "anim_add.gdshader"]},
	"anim-phase": {"three": "swbay's and nwbay's animMat (75-biome-*-fauna.js: a wing-beat, a swim bob, a grazer's legs on a per-instance phase)",
		"fields": ["options.mode", "(per instance: aPh)"], "drawn_by": ["anim_phase.gdshader"]},
	# the KHOOK layers (core/shader/06-core-khook.js) Stage 8 put on the core's materials, named by core/biome/42-core-export.js
	# since 2026-11-24 (a layer's parameter dropped: 'atmos-cloudshade-0.4' is 'atmos-cloudshade'; the record's hookLayers
	# keeps it), and the biome core's own grounding hook. "owed" says what Godot does not draw yet (GODOT-PLAN.md Phase 3).
	"atmos-cloudshade": {"three": "core/atmos/host/89-atmos-h-skyhost.js ATMOS.cloudShade (KHOOK 'atmos-cloudshade-<porosity>'; BIO.cloudShade on the biome core's lit materials, V8)",
		"fields": ["hookLayers (the porosity)"], "drawn_by": ["terrain.gdshader", "grass_sward.gdshader", "es_ground.gdshader, foliage.gdshader, bark.gdshader, library_body.gdshaderinc (lib/klight.gdshaderinc klight_sun: the sun's light under the clouds, SHADER-PARITY.md)"],
		"owed": "the rain's darkening by porosity"},
	"atmos-heightfog": {"three": "core/atmos/host/89-atmos-j-heightfog.js ATMOS.heightFog (KHOOK 'atmos-heightfog')", "fields": [],
		"drawn_by": ["(the Environment's fog and KAir's mist: no per-material code)"],
		"owed": "the page's fog settings carried to KAir by number"},
	"khorizon": {"three": "core/terrain/host/45-core-horizon-shade.js KHORIZON.shade (KHOOK 'khorizon': horizon shadows, sky visibility)",
		"fields": [], "drawn_by": ["terrain.gdshader", "grass_sward.gdshader", "es_ground.gdshader, foliage.gdshader, bark.gdshader, library_body.gdshaderinc (lib/klight.gdshaderinc klight_horizon: a march of the region's height layer, krator/khorizon_march.gd)"],
		"owed": "the sky-visibility cut of the ambient light"},
	"lodfade": {"three": "core/biome/20-core-kit.js BIO.lodFade (KHOOK 'lodfade', BIO.LODFADE_GLSL: the rows' dithered fade and cull)",
		"fields": ["(the item's lod: ranges, fade, loose)"], "drawn_by": ["foliage.gdshader", "bark.gdshader (lib/lod.gdshaderinc klod)", "visibility_range_fade_mode"],
		"owed": "the library surface takes no klod: its records draw to the node's visibility range, undithered"},
	"ground-ao": {"three": "core/biome/30-core-foliage.js BIO._groundHook (M4: an instance darkened over its first .35 m above the ground; the material's own slot, named by userData.grHook)",
		"fields": ["(per instance: aGrY, not exported yet)"], "drawn_by": ["bark.gdshader (the height above the instance origin, which is the foot: no aGrY needed)"],
		"owed": "rocks and boulders (their shaders take no foot shade); lib/ground-ao's aGrY form waits for the export"},
}

# names the exports use for a library hook: the biome export's material kinds (core/biome/42-core-export.js HOOK_KINDS)
# and the islanders' flutter
const ALIASES := {"leaf": "foliage", "irid": "bark", "gloss": "bark", "far": "bark", "hang": "bark", "cloth-flutter": "cloth-sway"}


static func include(id: String) -> String:
	return LIB + id + ".gdshaderinc"


# a record's hook ('a+b', an alias, null) -> {ids: [library ids], unknown: [names no library shader answers]}
static func resolve(hook) -> Dictionary:
	var out := {"ids": [], "unknown": []}
	if hook == null or str(hook) == "":
		return out
	for part in str(hook).split("+", false):
		var p := part.strip_edges()
		var id: String = ALIASES.get(p, p)
		if TABLE.has(id):
			if not (id in out["ids"]):
				out["ids"].append(id)
		elif not (p in out["unknown"]):
			out["unknown"].append(p)
	return out


# every hook in a list of material records -> {hook: ids}, and the names nothing answers (for an importer's report)
static func survey(materials: Array) -> Dictionary:
	var by := {}
	var unknown := []
	for m in materials:
		var h = m.get("hook")
		if h == null or by.has(str(h)):
			continue
		var r := resolve(h)
		by[str(h)] = r["ids"]
		for u in r["unknown"]:
			if not (u in unknown):
				unknown.append(u)
	return {"hooks": by, "unknown": unknown}
