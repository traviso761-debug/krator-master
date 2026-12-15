# CULTURAL 2x2 PBR ROOM ATLASES & RAYCAST INTERIOR MAPPING (`godot/krator/kinterior_map.gd`).
# Builds and caches 512x512 2x2 cultural room atlases (`eastern`, `maritime`, `monsoon`, `stone`) for
# `res://shaders/window_interior_map.gdshader`, giving solid-massing and mid/far (> 28 m) settlement windows
# 3D parallax interiors with zero interior geometry and strict C5 opaque depth-prepass compliance (never writes ALPHA).
class_name KratorInteriorMap
extends RefCounted

const SHADER := preload("res://shaders/window_interior_map.gdshader")
const TILE_SZ := 256

const CULTURE_STYLES := {
	"eastern": {
		"wall_tint": Color(0.92, 0.85, 0.74, 1.0),
		"dado_tint": Color(0.32, 0.17, 0.09, 1.0),
		"beam_tint": Color(0.24, 0.13, 0.07, 1.0),
		"rug_primary": Color(0.58, 0.18, 0.14, 1.0),
		"rug_border": Color(0.76, 0.58, 0.28, 1.0),
		"frame_tint": Vector3(0.16, 0.065, 0.026),
		"curtain_a": Vector3(0.52, 0.15, 0.11),
		"curtain_b": Vector3(0.70, 0.54, 0.30),
		"lamp_warmth": 0.54,
	},
	"maritime": {
		"wall_tint": Color(0.86, 0.84, 0.78, 1.0),
		"dado_tint": Color(0.24, 0.14, 0.08, 1.0),
		"beam_tint": Color(0.19, 0.11, 0.06, 1.0),
		"rug_primary": Color(0.56, 0.46, 0.28, 1.0),
		"rug_border": Color(0.18, 0.34, 0.42, 1.0),
		"frame_tint": Vector3(0.13, 0.075, 0.042),
		"curtain_a": Vector3(0.16, 0.30, 0.38),
		"curtain_b": Vector3(0.66, 0.58, 0.42),
		"lamp_warmth": 0.52,
	},
	"monsoon": {
		"wall_tint": Color(0.90, 0.80, 0.68, 1.0),
		"dado_tint": Color(0.68, 0.30, 0.13, 1.0),
		"beam_tint": Color(0.26, 0.16, 0.09, 1.0),
		"rug_primary": Color(0.64, 0.28, 0.14, 1.0),
		"rug_border": Color(0.82, 0.56, 0.22, 1.0),
		"frame_tint": Vector3(0.20, 0.095, 0.040),
		"curtain_a": Vector3(0.72, 0.32, 0.12),
		"curtain_b": Vector3(0.76, 0.68, 0.52),
		"lamp_warmth": 0.56,
	},
	"stone": {
		"wall_tint": Color(0.82, 0.79, 0.73, 1.0),
		"dado_tint": Color(0.28, 0.20, 0.13, 1.0),
		"beam_tint": Color(0.22, 0.15, 0.10, 1.0),
		"rug_primary": Color(0.42, 0.22, 0.16, 1.0),
		"rug_border": Color(0.62, 0.52, 0.34, 1.0),
		"frame_tint": Vector3(0.15, 0.10, 0.06),
		"curtain_a": Vector3(0.38, 0.20, 0.15),
		"curtain_b": Vector3(0.58, 0.54, 0.44),
		"lamp_warmth": 0.50,
	},
}

static var _atlases := {}
static var _frame_alb: ImageTexture = null
static var _frame_nrm: ImageTexture = null
static var _mat_cache := {}


static func clear_cache() -> void:
	_atlases.clear()
	_mat_cache.clear()
	_frame_alb = null
	_frame_nrm = null


static func culture_for_kit(kit_id: String) -> String:
	var k := kit_id.to_lower()
	if k in ["longsong", "xanadu", "xanadu-citadel", "xanadu-scrap", "qiblai", "viridian", "flashing-eye", "azure-dream", "opal-ford", "marches", "tempest", "thalaba"]:
		return "eastern"
	if k in ["ringsea-pirates", "islanders", "marr", "shore-kin", "hykkousoi", "eternian", "yusar", "arcoforte", "noahs-regret", "reedlake"]:
		return "maritime"
	if k in ["dilihan", "dilihan-landmarks", "iziz-vernacular", "iziz-capital", "iziz-ancient", "pylon", "pylon-ancients", "talia", "jimjam", "skywatch", "dalab", "shell"]:
		return "monsoon"
	return "stone"


static func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").trim_suffix("/")


static func _procedural_grain(col: Color, seed_v: int, is_normal := false, sz := TILE_SZ) -> Image:
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.045
	n.fractal_octaves = 3
	var g := n.get_seamless_image(sz, sz, false, false, 0.25, true)
	if is_normal:
		g.convert(Image.FORMAT_RGBA8)
		g.bump_map_to_normal_map(3.5)
		return g
	g.convert(Image.FORMAT_RGBA8)
	for y in sz:
		for x in sz:
			var lum := 0.82 + 0.36 * g.get_pixel(x, y).r
			g.set_pixel(x, y, Color(
				clampf(col.r * lum, 0.0, 1.0),
				clampf(col.g * lum, 0.0, 1.0),
				clampf(col.b * lum, 0.0, 1.0),
				1.0
			))
	return g


static func _load_first_tex(candidates: Array, fallback_col: Color, seed_v: int, is_normal := false, sz := TILE_SZ) -> Image:
	var root := _repo_root()
	for rel_v in candidates:
		var p := root + "/" + str(rel_v)
		if FileAccess.file_exists(p):
			var raw := FileAccess.get_file_as_bytes(p)
			# Guard against unpulled Git LFS pointer files (< 256 bytes starting with "version https://git-lfs")
			if raw.size() > 256:
				var img := KratorCook.decode(raw, p, "normal" if is_normal else "albedo", true)
				if img != null and not img.is_empty():
					if img.is_compressed():
						img.decompress()
					img.convert(Image.FORMAT_RGBA8)
					img.resize(sz, sz, Image.INTERPOLATE_BILINEAR)
					return img
	return _procedural_grain(fallback_col, seed_v, is_normal, sz)


static func _ensure_frame_textures() -> void:
	if _frame_alb != null and _frame_nrm != null:
		return
	var alb := _load_first_tex([
		"settlements/longsong/tex/wood.albedo.webp",
		"settlements/iziz/tex/wood.albedo.webp",
		"kits/marr/tex/wood.albedo.webp",
		"kits/highlands/tex/wood.albedo.webp",
	], Color(0.35, 0.20, 0.10), 401, false, TILE_SZ)
	alb.generate_mipmaps()
	_frame_alb = ImageTexture.create_from_image(alb)

	var nrm := _load_first_tex([
		"settlements/longsong/tex/wood.normal.webp",
		"settlements/iziz/tex/wood.normal.webp",
		"kits/marr/tex/wood.normal.webp",
		"kits/highlands/tex/wood.normal.webp",
	], Color(0.5, 0.5, 1.0), 402, true, TILE_SZ)
	nrm.generate_mipmaps()
	_frame_nrm = ImageTexture.create_from_image(nrm)


## Builds or returns the cached 512x512 2x2 cultural room atlas:
##   Tile 0 (0, 0):     Plaster/stone wall + wainscot dado + cultural hanging chart/tapestry/banner
##   Tile 1 (ts, 0):    Multi-tier bookshelves / ship cargo racks / ceramic hutch
##   Tile 2 (0, ts):    Coffered / timber-raftered ceiling
##   Tile 3 (ts, ts):   Bordered woven rug / palm-mat over stone flags or deck planks
static func atlas_for_culture(culture: String) -> ImageTexture:
	var ckey := culture if CULTURE_STYLES.has(culture) else "stone"
	if _atlases.has(ckey):
		return _atlases[ckey]
	var st: Dictionary = CULTURE_STYLES[ckey]
	var ts := TILE_SZ

	var wall_img := _load_first_tex([
		"settlements/longsong/tex/wall.albedo.webp",
		"settlements/iziz/tex/plaster.albedo.webp",
		"kits/marr/tex/lime.albedo.webp",
	], Color(0.84, 0.78, 0.68), 501, false, ts)
	var wood_img := _load_first_tex([
		"settlements/longsong/tex/wood.albedo.webp",
		"settlements/iziz/tex/wood.albedo.webp",
		"kits/marr/tex/wood.albedo.webp",
	], Color(0.32, 0.18, 0.10), 502, false, ts)
	var floor_img := _load_first_tex([
		"settlements/longsong/tex/paving.albedo.webp",
		"settlements/iziz/tex/stone.albedo.webp",
		"kits/marr/tex/stone.albedo.webp",
	], Color(0.52, 0.48, 0.43), 503, false, ts)
	var books_img := _load_first_tex([
		"settlements/longsong/tex/books.albedo.webp",
	], Color(0.46, 0.25, 0.16), 504, false, ts)
	var rug_img := _load_first_tex([
		"settlements/longsong/tex/rug.albedo.webp",
	], st["rug_primary"], 505, false, ts)

	var wall_t: Color = st["wall_tint"]
	var dado_t: Color = st["dado_tint"]
	var beam_t: Color = st["beam_tint"]
	var rug_p: Color = st["rug_primary"]
	var rug_b: Color = st["rug_border"]

	var atlas := Image.create(ts * 2, ts * 2, false, Image.FORMAT_RGBA8)

	# Tile 0 (0, 0): Wall + dado + cultural hanging panel
	for y in ts:
		var v := float(y) / float(ts)
		for x in ts:
			var u := float(x) / float(ts)
			var c := wall_img.get_pixel(x, y) * wall_t
			if v > 0.72:
				var wc := wood_img.get_pixel(x, y)
				var lum := 0.55 + (wc.r * 0.30 + wc.g * 0.59 + wc.b * 0.11)
				c = Color(dado_t.r * lum, dado_t.g * lum, dado_t.b * lum, 1.0)
			elif u > 0.28 and u < 0.72 and v > 0.18 and v < 0.60:
				var bx := absf(u - 0.5) / 0.22
				var by := absf(v - 0.39) / 0.21
				var border := maxf(bx, by) > 0.84
				var pat := 0.82 + 0.18 * sin(u * 38.0) * cos(v * 34.0)
				var base_p := rug_b if border else rug_p
				c = Color(base_p.r * pat, base_p.g * pat, base_p.b * pat, 1.0)
			atlas.set_pixel(x, y, c)

	# Tile 1 (ts, 0): Multi-tier shelves / racks
	for y in ts:
		var v := float(y) / float(ts)
		var shelf_row := fposmod(v * 4.0, 1.0)
		for x in ts:
			var u := float(x) / float(ts)
			var bay_col := fposmod(u * 3.0, 1.0)
			var is_frame := shelf_row < 0.12 or shelf_row > 0.92 or bay_col < 0.08 or bay_col > 0.92
			var c: Color
			if is_frame:
				var wc := wood_img.get_pixel(x, y)
				var lum := 0.52 + (wc.r * 0.30 + wc.g * 0.59 + wc.b * 0.11)
				c = Color(dado_t.r * lum, dado_t.g * lum, dado_t.b * lum, 1.0)
			else:
				var spine := int(floor(u * 27.0 + floor(v * 4.0) * 7.0))
				var h_sp := fposmod(sin(float(spine) * 12.9898) * 43758.5453, 1.0)
				var bc := books_img.get_pixel((x * 2) % ts, (y * 2) % ts)
				var mix_c := rug_p.lerp(rug_b, h_sp)
				c = Color(
					clampf(bc.r * 0.55 + mix_c.r * 0.45, 0.05, 0.95),
					clampf(bc.g * 0.55 + mix_c.g * 0.45, 0.05, 0.95),
					clampf(bc.b * 0.55 + mix_c.b * 0.45, 0.05, 0.95),
					1.0
				)
			atlas.set_pixel(ts + x, y, c)

	# Tile 2 (0, ts): Coffered / raftered timber ceiling
	for y in ts:
		var gy := fposmod(float(y) / float(ts) * 4.0, 1.0)
		for x in ts:
			var gx := fposmod(float(x) / float(ts) * 4.0, 1.0)
			var on_beam := gx < 0.16 or gx > 0.84 or gy < 0.16 or gy > 0.84
			var c: Color
			if on_beam:
				var wc := wood_img.get_pixel(x, y)
				var lum := 0.50 + (wc.r * 0.30 + wc.g * 0.59 + wc.b * 0.11)
				c = Color(beam_t.r * lum, beam_t.g * lum, beam_t.b * lum, 1.0)
			else:
				c = wall_img.get_pixel(x, y) * Color(wall_t.r * 0.80, wall_t.g * 0.76, wall_t.b * 0.70, 1.0)
			atlas.set_pixel(x, ts + y, c)

	# Tile 3 (ts, ts): Stone/plank perimeter + bordered cultural rug
	for y in ts:
		var v := float(y) / float(ts)
		for x in ts:
			var u := float(x) / float(ts)
			var c: Color
			if u > 0.14 and u < 0.86 and v > 0.14 and v < 0.86:
				var ru := (u - 0.14) / 0.72
				var rv := (v - 0.14) / 0.72
				var edge_r := minf(minf(ru, 1.0 - ru), minf(rv, 1.0 - rv))
				var rc := rug_img.get_pixel(clampi(int(ru * float(ts)), 0, ts - 1), clampi(int(rv * float(ts)), 0, ts - 1))
				var tint_r := rug_b if edge_r < 0.11 else rug_p
				var lum_r := 0.55 + (rc.r * 0.30 + rc.g * 0.59 + rc.b * 0.11) * 0.75
				c = Color(clampf(tint_r.r * lum_r, 0.0, 1.0), clampf(tint_r.g * lum_r, 0.0, 1.0), clampf(tint_r.b * lum_r, 0.0, 1.0), 1.0)
			else:
				var pc := floor_img.get_pixel(x, y)
				c = Color(pc.r * 0.68, pc.g * 0.63, pc.b * 0.56, 1.0)
			atlas.set_pixel(ts + x, ts + y, c)

	atlas.generate_mipmaps()
	var tex := ImageTexture.create_from_image(atlas)
	_atlases[ckey] = tex
	return tex


## Returns a configured `ShaderMaterial` on `window_interior_map.gdshader` for a culture or kit_id.
static func material_for_culture(culture: String, opts := {}) -> ShaderMaterial:
	var ckey := culture if CULTURE_STYLES.has(culture) else culture_for_kit(culture)
	var use_wuv := bool(opts.get("use_world_uv", true))
	var frame_w := float(opts.get("frame_width", 0.0))
	var muntin_w := float(opts.get("muntin_width", 0.016))
	var flat_b := bool(opts.get("flat_baseline", false))
	var grid: Vector2 = opts.get("room_grid", Vector2(3.0, 2.0))
	var bay_m: Vector2 = opts.get("bay_size_m", Vector2(2.0, 2.6))
	var c_hash := "%s|%d|%.3f|%.3f|%d|%.2f_%.2f|%.2f_%.2f" % [
		ckey, 1 if use_wuv else 0, frame_w, muntin_w, 1 if flat_b else 0, grid.x, grid.y, bay_m.x, bay_m.y
	]
	if not opts.has("seed_offset") and _mat_cache.has(c_hash):
		return _mat_cache[c_hash]

	_ensure_frame_textures()
	var st: Dictionary = CULTURE_STYLES[ckey]
	var sm := ShaderMaterial.new()
	sm.shader = SHADER
	sm.set_shader_parameter("room_atlas_tex", atlas_for_culture(ckey))
	sm.set_shader_parameter("frame_albedo_tex", _frame_alb)
	sm.set_shader_parameter("frame_normal_tex", _frame_nrm)
	sm.set_shader_parameter("use_world_uv", use_wuv)
	sm.set_shader_parameter("bay_size_m", bay_m)
	sm.set_shader_parameter("room_grid", grid)
	sm.set_shader_parameter("room_depth", float(opts.get("room_depth", 1.35)))
	sm.set_shader_parameter("frame_width", frame_w)
	sm.set_shader_parameter("muntin_width", muntin_w)
	sm.set_shader_parameter("muntin_subdiv", opts.get("muntin_subdiv", Vector2(2.0, 2.0)))
	sm.set_shader_parameter("frame_tint", st["frame_tint"])
	sm.set_shader_parameter("curtain_a", st["curtain_a"])
	sm.set_shader_parameter("curtain_b", st["curtain_b"])
	sm.set_shader_parameter("lamp_warmth", float(opts.get("lamp_warmth", st["lamp_warmth"])))
	sm.set_shader_parameter("lit_fraction", float(opts.get("lit_fraction", 0.72)))
	sm.set_shader_parameter("glass_reflect", float(opts.get("glass_reflect", 0.38)))
	sm.set_shader_parameter("seed_offset", float(opts.get("seed_offset", float(ckey.hash() % 97))))
	sm.set_shader_parameter("flat_baseline", flat_b)
	if not opts.has("seed_offset"):
		_mat_cache[c_hash] = sm
	return sm


static func material_for_kit(kit_id: String, opts := {}) -> ShaderMaterial:
	return material_for_culture(culture_for_kit(kit_id), opts)
