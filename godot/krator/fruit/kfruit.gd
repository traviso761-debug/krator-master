extends RefCounted
## KFRUIT: Godot-native parametric tree fruit and hanging pods (godot/krator/fruit/kfruit.gd, 2026-12-19).
##
## Seven parametric botanical forms, each with a tapered curved peduncle stalk, abscission swelling at the twig/bole
## weld, a sepaled calyx or cupule cap, gravity droop, hero LOD geometry (150..400 triangles with 3D ribs, scales,
## papery lantern valves + inner berry, branched pedicels, samara wings, or angled fingers), mid LOD hull + baked
## tangent-space normal map, and far tier (no mesh: folded into crown / octahedral impostor):
##   "pod"      ribbed pod and gourd (cacao cauliflory, baobab gatepod, rattlepod, mesquite)
##   "lantern"  5-ribbed papery shell with a dark glossy berry suspended inside (lantern tree)
##   "bunch"    many small bumpy/smooth berries on a branched panicle stalk (arbutus, rowan, canyon grapes, dates)
##   "drupe"    plump grooved/banded drupes with epicuticular wax bloom on forked pedicels (whorl olive, plum, cherry, fig)
##   "catkin"   long pendulous chain of paired winged nutlets (Caucasian wingnut, bell-pod bead strings)
##   "hand"     crescent cushion and curved 5-angled fingers (violet plantain, banana)
##   "cone"     overlapping Fibonacci parastichy umbo scales on a woody spindle (pine, cycad, cauliflorous scalefruit)
##
## Worker-safe: mesh construction (`build_form`, `build_tree_fruit`) touches only Packed*Arrays and ArrayMesh.
## Normal-map ImageTextures and ShaderMaterials (`material`, `normal_tex`) are built lazily on the main thread.

const KRand := preload("res://tests/rand/krand.gd")
const KProcMesh := preload("res://krator/kproc_mesh.gd")
const SHADER := preload("res://krator/fruit/kfruit.gdshader")
const PAPERY_MEAN := Vector3(0.6784, 0.6589, 0.6165)

const FORMS := ["pod", "lantern", "bunch", "drupe", "catkin", "hand", "cone"]
const HERO_TRI_MIN := 150
const HERO_TRI_MAX := 400
const MID_TRI_MIN := 20
const MID_TRI_MAX := 96
const GOLDEN_ANGLE := 2.39996323

static var _norm_cache := {}
static var _norm_img_cache := {}


## Every catalog fruit piece in biomes/FRUIT.md mapped to its parametric KFruit form and default look, ready for both
## KLPLANT presets and biome_import.gd per-kit item upgrades.
const CATALOG_FRUITS := {
	# Crater Drylands
	"generic_fruit_fireseed": {"form": "pod", "length": 0.14, "radius": 0.042, "ribs": 6, "colours": [0x3a2820, 0x4c3226]},
	"generic_fruit_parasol_pine": {"form": "cone", "length": 0.18, "radius": 0.075, "colours": [0x6e482a, 0x5c3a22]},
	"generic_fruit_yucca": {"form": "pod", "length": 0.16, "radius": 0.045, "ribs": 6, "colours": [0x88a448, 0x9cb458]},
	# Eastern Abyss
	"generic_fruit_scalefruit": {"form": "cone", "cauliflory": true, "length": 0.24, "radius": 0.078, "stalk_len": 0.14, "colours": [0xb82828, 0xd03830, 0x9c2024]},
	"generic_fruit_fern_egg": {"form": "drupe", "drupes": 2, "length": 0.11, "radius": 0.046, "colours": [0x6a5e32, 0x7c6e3a]},
	"generic_fruit_tideheart": {"form": "cone", "length": 0.26, "radius": 0.11, "colours": [0x7a1e24, 0x8e262c]},
	"generic_fruit_salt_cone": {"form": "cone", "length": 0.28, "radius": 0.095, "colours": [0xb83224, 0x9e3e28]},
	# Eastern Badlands
	"generic_fruit_pinyon": {"form": "cone", "length": 0.12, "radius": 0.052, "colours": [0x7a5230, 0x684428]},
	"generic_fruit_juniper": {"form": "bunch", "length": 0.10, "berry_r": 0.016, "bloom": 0.65, "colours": [0x465c7e, 0x546c90]},
	"generic_fruit_canyon_grape": {"form": "bunch", "length": 0.18, "berry_r": 0.020, "bloom": 0.60, "thin_skin": 0.55, "colours": [0x381e4a, 0x4a265e]},
	"generic_fruit_stiltpod": {"form": "cone", "length": 0.22, "radius": 0.085, "colours": [0x7a6838, 0x8c7842]},
	"generic_fruit_umbel_seed": {"form": "bunch", "length": 0.12, "berry_r": 0.014, "colours": [0xb89a5c, 0xa4884c]},
	"generic_fruit_mast": {"form": "drupe", "drupes": 2, "length": 0.07, "radius": 0.028, "colours": [0x7c542c, 0x6a4622]},
	"generic_fruit_tuna": {"form": "drupe", "drupes": 1, "length": 0.09, "radius": 0.038, "colours": [0xe86a20, 0xd8402a, 0xf08028]},
	"generic_fruit_pitaya": {"form": "cone", "flames": 18, "length": 0.18, "radius": 0.068, "colours": [0xe0206a, 0xf03080, 0xd81858]},
	# Hyperjungle
	"generic_fruit_gatepod": {"form": "pod", "length": 0.44, "radius": 0.095, "stalk_len": 0.26, "ribs": 8, "gloss": 0.12, "colours": [0xd87a24, 0xe48c2c, 0xc4681e]},
	"generic_fruit_mahogany_nut": {"form": "pod", "length": 0.18, "radius": 0.052, "ribs": 5, "gloss": 0.20, "colours": [0x6a462c, 0x583822]},
	"generic_fruit_silkpod": {"form": "pod", "length": 0.24, "radius": 0.062, "ribs": 5, "colours": [0x6e7c3e, 0x8a7850]},
	# North-eastern Canyons
	"generic_fruit_stack_fig": {"form": "drupe", "drupes": 3, "length": 0.075, "radius": 0.036, "bloom": 0.45, "colours": [0x6e2444, 0x882e4e, 0x581c38]},
	"generic_fruit_ember_plum": {"form": "drupe", "drupes": 2, "length": 0.085, "radius": 0.038, "bloom": 0.50, "colours": [0x9cb038, 0xc4a830]},
	# North-west Bay & Lowlands
	"generic_fruit_cliff_fig": {"form": "drupe", "drupes": 3, "length": 0.075, "radius": 0.036, "bloom": 0.40, "colours": [0xd84e28, 0x6e2246]},
	"generic_fruit_avenue_baobab": {"form": "pod", "length": 0.34, "radius": 0.092, "stalk_len": 0.22, "ribs": 8, "gloss": 0.12, "colours": [0xb88838, 0xa6782e]},
	"generic_fruit_traveller_aril": {"form": "bunch", "length": 0.20, "berry_r": 0.024, "gloss": 0.65, "colours": [0x1e68d8, 0x2880f0]},
	"generic_fruit_pandan_keys": {"form": "cone", "length": 0.28, "radius": 0.115, "colours": [0xe86e1c, 0xf08224]},
	"generic_fruit_candle_nectar": {"form": "cone", "length": 0.24, "radius": 0.062, "colours": [0xd89a24, 0xe8b030]},
	# Northern Highlands
	"generic_fruit_yew_lantern": {"form": "bunch", "length": 0.12, "berry_r": 0.022, "thin_skin": 0.62, "gloss": 0.65, "colours": [0xd82228, 0xe83034]},
	"generic_fruit_rowan": {"form": "bunch", "length": 0.16, "berry_r": 0.020, "thin_skin": 0.48, "gloss": 0.58, "colours": [0xd8321e, 0xe84822]},
	"generic_fruit_bilberry": {"form": "drupe", "drupes": 2, "length": 0.05, "radius": 0.024, "bloom": 0.70, "colours": [0x2c3868, 0x38467c]},
	"generic_fruit_lantern_pod": {"form": "lantern", "length": 0.24, "radius": 0.088, "thin_skin": 0.88, "colours": [0x7c38d8, 0x9248f0]},
	# Rift
	"generic_fruit_ballmelon": {"form": "pod", "length": 0.28, "radius": 0.13, "ribs": 10, "colours": [0x4e8a38, 0x5e9c42]},
	"generic_fruit_frillpod": {"form": "pod", "length": 0.20, "radius": 0.055, "ribs": 7, "thin_skin": 0.45, "colours": [0xf02882, 0xff3c94]},
	"generic_fruit_lantern_fruit": {"form": "lantern", "length": 0.28, "radius": 0.108, "stalk_len": 0.15, "thin_skin": 0.92, "colours": [0xff3fa4, 0xffb020, 0xff5a2a, 0x20d0e0, 0x8a3cff, 0xf8d838]},
	"generic_fruit_bell_date": {"form": "bunch", "length": 0.28, "berry_r": 0.028, "gloss": 0.55, "colours": [0xa89228, 0xc0a632]},
	# South-eastern Desert
	"generic_fruit_mesquite": {"form": "pod", "length": 0.22, "radius": 0.024, "ribs": 4, "colours": [0xd4b042, 0xc49e36]},
	"generic_fruit_wadi_date": {"form": "bunch", "length": 0.34, "berry_r": 0.028, "gloss": 0.55, "colours": [0xb86820, 0xd07c28, 0x8e4418]},
	# South-west Bay & Lowlands
	"generic_fruit_bay_fungi": {"form": "bunch", "length": 0.16, "berry_r": 0.028, "colours": [0xe86828, 0xe04888, 0x8a48d0]},
	"generic_fruit_madrone": {"form": "bunch", "length": 0.16, "berry_r": 0.024, "gloss": 0.52, "colours": [0xd82820, 0xe84a20]},
	"generic_fruit_rattlepod": {"form": "pod", "length": 0.18, "radius": 0.038, "ribs": 4, "colours": [0x8a3824, 0x742c1c]},
	"generic_fruit_ember_tamarind": {"form": "pod", "length": 0.20, "radius": 0.036, "ribs": 5, "colours": [0x4a2c1e, 0x5c3624]},
	"generic_fruit_pillar_fig": {"form": "drupe", "drupes": 3, "length": 0.08, "radius": 0.038, "bloom": 0.45, "colours": [0x5e2458, 0x742c6a]},
	# The Throne
	"generic_fruit_coconut": {"form": "pod", "length": 0.28, "radius": 0.11, "ribs": 3, "gloss": 0.38, "colours": [0x6e8a2e, 0x7c5a2e]},
	# Xanadu
	"generic_fruit_cacao": {"form": "pod", "length": 0.28, "radius": 0.068, "stalk_len": 0.13, "ribs": 10, "gloss": 0.44, "colours": [0x8a2a3a, 0xd8a030, 0xe07a28, 0x9a3a2a, 0xc8b040]},
	"generic_fruit_plantain": {"form": "hand", "finger_len": 0.20, "finger_r": 0.026, "fingers": 6, "gloss": 0.42, "colours": [0xf0d040, 0xe4c032]},
	"generic_fruit_wingnut": {"form": "catkin", "length": 1.15, "wing_span": 0.115, "stalk_len": 0.10, "thin_skin": 0.48, "colours": [0x9ac060, 0xa8cc68, 0x88b450]},
	"generic_fruit_arbutus": {"form": "bunch", "length": 0.20, "berry_r": 0.030, "stalk_len": 0.075, "thin_skin": 0.52, "gloss": 0.52, "colours": [0xe02a20, 0xf05a20, 0xf08a20, 0xd01a28]},
	"generic_fruit_whorl_olive": {"form": "drupe", "drupes": 2, "band": true, "length": 0.095, "radius": 0.040, "stalk_len": 0.065, "bloom": 0.52, "gloss": 0.48, "colours": [0x6a6a3a, 0x5c6032]},
	"generic_fruit_lotus_seed": {"form": "cone", "length": 0.16, "radius": 0.075, "colours": [0x8a9a5a, 0x7a8a4e]},
	# Oidong Valley
	"generic_fruit_cherry": {"form": "drupe", "drupes": 2, "length": 0.055, "radius": 0.026, "stalk_len": 0.075, "thin_skin": 0.52, "gloss": 0.72, "colours": [0x9e1422, 0xb81c2c]},
	"generic_fruit_bodhi_fig": {"form": "drupe", "drupes": 2, "length": 0.065, "radius": 0.032, "bloom": 0.50, "colours": [0x582452, 0x6e2e64]},
	"generic_fruit_bell_pod": {"form": "catkin", "length": 0.85, "wing_span": 0.065, "thin_skin": 0.45, "colours": [0x9ec878, 0xe06858]},
}


class Buf:
	extends RefCounted
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedFloat32Array()       # 4 floats/vert: tangent.xyz, binormal_sign
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()     # (ripeness_or_part, thin_skin)
	var c := PackedColorArray()         # linear RGB + AO in alpha
	var cust := PackedFloat32Array()    # 4 floats/vert: attach_point.xyz, fruit_phase
	var idx := PackedInt32Array()

	func add_vert(pos: Vector3, nrm: Vector3, tan_dir: Vector3, p_uv: Vector2, p_uv2: Vector2, col: Color, pivot: Vector3, phase: float) -> int:
		var i := v.size()
		var nn := nrm.normalized() if nrm.length_squared() > 1e-10 else Vector3.UP
		var td := tan_dir - nn * tan_dir.dot(nn)
		if td.length_squared() < 1e-8:
			td = nn.cross(Vector3.RIGHT if absf(nn.x) < 0.9 else Vector3.FORWARD)
		td = td.normalized()
		v.append(pos)
		n.append(nn)
		t.append_array([td.x, td.y, td.z, 1.0])
		uv.append(p_uv)
		uv2.append(p_uv2)
		c.append(col)
		cust.append_array([pivot.x, pivot.y, pivot.z, phase])
		return i

	## Enforces strict Vulkan clockwise front-face winding: ((b - a) x (c - a)) . (na + nb + nc) < 0
	func tri(a: int, b: int, cc: int) -> void:
		var pa := v[a]
		var pb := v[b]
		var pc := v[cc]
		var cr := (pb - pa).cross(pc - pa)
		if cr.length_squared() < 1e-14:
			return
		var nsum := n[a] + n[b] + n[cc]
		if cr.dot(nsum) > 0.0:
			idx.append(a)
			idx.append(cc)
			idx.append(b)
		else:
			idx.append(a)
			idx.append(b)
			idx.append(cc)

	func quad(a: int, b: int, cc: int, d: int) -> void:
		tri(a, b, cc)
		tri(a, cc, d)

	func append_transformed(o: Buf, xf: Transform3D, pivot: Vector3, phase: float, ripe_shift: float = 0.0, col_override: Variant = null) -> void:
		var base := v.size()
		var bs := xf.basis
		var use_ov := col_override is Color
		var ov_c: Color = col_override if use_ov else Color.WHITE
		for i in o.v.size():
			var p := xf * o.v[i]
			var nn := (bs * o.n[i]).normalized()
			var ot := Vector3(o.t[i * 4], o.t[i * 4 + 1], o.t[i * 4 + 2])
			var td := (bs * ot).normalized()
			v.append(p)
			n.append(nn)
			t.append_array([td.x, td.y, td.z, o.t[i * 4 + 3]])
			uv.append(o.uv[i])
			var u2 := o.uv2[i]
			if u2.x >= 0.0:
				u2.x = clampf(u2.x + ripe_shift, 0.0, 1.0)
			uv2.append(u2)
			var vc := o.c[i]
			if use_ov and u2.x >= 0.0:
				# Preserve brightness/band modulation encoded relative to white while applying per-fruit linear tint
				vc = Color(vc.r * ov_c.r, vc.g * ov_c.g, vc.b * ov_c.b, vc.a)
			c.append(vc)
			cust.append_array([pivot.x, pivot.y, pivot.z, phase])
		for i in o.idx.size():
			idx.append(o.idx[i] + base)

	func tris() -> int:
		return idx.size() / 3

	func to_mesh() -> ArrayMesh:
		var am := ArrayMesh.new()
		if idx.is_empty():
			return am
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TANGENT] = t
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_CUSTOM0] = cust
		arr[Mesh.ARRAY_INDEX] = idx
		var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
		return am


static func hex_to_linear(hex: int) -> Color:
	return Color.hex((hex << 8) | 0xff).srgb_to_linear()


static func _stalk_col() -> Color:
	return Color(0.11, 0.085, 0.045, 0.92)


static func _calyx_col() -> Color:
	return Color(0.10, 0.17, 0.048, 0.88)


## Sweeps a curved tube along `pts` with radii `rads`, optional radial modulation `rad_fn(ang, u) -> float`,
## returning `{end_pos, end_dir}`. Always starts at `pts[0]` (attach point `(0, 0, 0)` for primary stalks).
static func _add_tube(buf: Buf, pts: PackedVector3Array, rads: PackedFloat32Array, sides: int, col0: Color, col1: Color,
		uv2_val: Vector2, pivot: Vector3, phase: float, close_start: bool = false, close_end: bool = false,
		flutes: int = 0, flute_a: float = 0.0) -> Dictionary:
	var np := pts.size()
	if np < 2 or sides < 3:
		return {"end_pos": Vector3.ZERO, "end_dir": Vector3.DOWN}
	var tan_prev := (pts[1] - pts[0]).normalized()
	if tan_prev.length_squared() < 1e-8:
		tan_prev = Vector3.DOWN
	var nrm := tan_prev.cross(Vector3.RIGHT if absf(tan_prev.x) < 0.9 else Vector3.FORWARD).normalized()
	var rings: Array = []
	for j in np:
		var tg: Vector3
		if j == 0:
			tg = (pts[1] - pts[0]).normalized()
		elif j == np - 1:
			tg = (pts[np - 1] - pts[np - 2]).normalized()
		else:
			tg = ((pts[j] - pts[j - 1]).normalized() + (pts[j + 1] - pts[j]).normalized()).normalized()
		if tg.length_squared() < 1e-8:
			tg = tan_prev
		var ax := tan_prev.cross(tg)
		if ax.length_squared() > 1e-10:
			nrm = (Basis(ax.normalized(), tan_prev.angle_to(tg)) * nrm).normalized()
		nrm = (nrm - tg * nrm.dot(tg)).normalized()
		tan_prev = tg
		var bn := tg.cross(nrm).normalized()
		var u := float(j) / float(maxi(1, np - 1))
		var rc := col0.lerp(col1, u)
		var ring_idx := PackedInt32Array()
		for k in range(sides + 1):
			var fu := float(k) / float(sides)
			var ang := fu * TAU
			var d := nrm * cos(ang) + bn * sin(ang)
			var td := -nrm * sin(ang) + bn * cos(ang)
			var rf := 1.0 + (flute_a * cos(ang * float(flutes)) if flutes > 0 else 0.0)
			var pos := pts[j] + d * (rads[j] * rf)
			ring_idx.append(buf.add_vert(pos, d, td, Vector2(fu, u), uv2_val, rc, pivot, phase))
		rings.append(ring_idx)
	for j in range(np - 1):
		var r0: PackedInt32Array = rings[j]
		var r1: PackedInt32Array = rings[j + 1]
		for k in sides:
			buf.quad(r0[k], r1[k], r1[k + 1], r0[k + 1])
	if close_start and rads[0] > 1e-5:
		var c0 := buf.add_vert(pts[0], -(pts[1] - pts[0]).normalized(), nrm, Vector2(0.5, 0.0), uv2_val, col0, pivot, phase)
		var r0: PackedInt32Array = rings[0]
		for k in sides:
			buf.tri(c0, r0[k + 1], r0[k])
	if close_end and rads[np - 1] > 1e-5:
		var c1 := buf.add_vert(pts[np - 1], tan_prev, nrm, Vector2(0.5, 1.0), uv2_val, col1, pivot, phase)
		var rl: PackedInt32Array = rings[np - 1]
		for k in sides:
			buf.tri(c1, rl[k], rl[k + 1])
	return {"end_pos": pts[np - 1], "end_dir": tan_prev}


## Builds a tapered curved peduncle stalk starting at `(0, 0, 0)` with an abscission swelling at `t = 0`,
## curving smoothly from `start_dir` down into `Vector3.DOWN` under gravity, plus a sepaled calyx cap at its end.
static func _build_peduncle_and_calyx(buf: Buf, stalk_len: float, r_base: float, start_dir: Vector3, calyx_r: float,
		calyx_len: float, sepals: int, stalk_segs: int, stalk_sides: int, pivot: Vector3, phase: float,
		with_calyx: bool = true, droop_k: float = 1.0) -> Dictionary:
	var d0 := start_dir.normalized() if start_dir.length_squared() > 1e-6 else Vector3(0.28, -0.96, 0.0).normalized()
	var pts := PackedVector3Array()
	var rads := PackedFloat32Array()
	var pos := Vector3.ZERO
	pts.append(pos)
	# Abscission knot swelling right at the twig/bole junction
	rads.append(r_base * 1.52)
	for i in range(1, stalk_segs + 1):
		var u := float(i) / float(stalk_segs)
		# Gravity bends the stalk progressively toward -Y (cauliflory keeps more outward reach to clear the trunk bark)
		var dir_i := d0.lerp(Vector3.DOWN, pow(u, 0.82) * droop_k).normalized()
		pos += dir_i * (stalk_len / float(stalk_segs))
		pts.append(pos)
		var r_u := r_base * lerpf(1.05, 0.72, u)
		if i == stalk_segs:
			r_u = r_base * 1.12
		rads.append(r_u)
	var sc0 := _stalk_col()
	var sc1 := sc0.lerp(_calyx_col(), 0.45)
	var st_end := _add_tube(buf, pts, rads, stalk_sides, sc0, sc1, Vector2(-1.0, 0.0), pivot, phase, true, false)
	var end_p: Vector3 = st_end["end_pos"]
	var end_d: Vector3 = st_end["end_dir"]
	if not with_calyx or calyx_r <= 1e-4:
		return {"pos": end_p, "dir": end_d}

	# Sepaled calyx cap / cupule flaring over the fruit's shoulder
	var c_pts := PackedVector3Array([
		end_p - end_d * (calyx_len * 0.15),
		end_p + end_d * (calyx_len * 0.48),
		end_p + end_d * calyx_len,
	])
	var c_rads := PackedFloat32Array([r_base * 1.05, calyx_r * 0.82, calyx_r])
	var c_sides := maxi(stalk_sides, sepals * 2)
	var cc0 := _calyx_col()
	var cc1 := Color(cc0.r * 1.15, cc0.g * 1.18, cc0.b * 1.05, 0.78)
	_add_tube(buf, c_pts, c_rads, c_sides, sc1, cc1, Vector2(-0.5, 0.0), pivot, phase, false, false, sepals, 0.22)
	return {"pos": end_p + end_d * (calyx_len * 0.55), "dir": end_d}


## Builds a lathe body from `origin` along `axis_dir` (`0..length`), with profile callback `prof_fn(v, ang) -> [radius, ao, col_mul]`.
## Closes top and bottom poles cleanly without degenerate triangles.
static func _add_lathe_body(buf: Buf, origin: Vector3, axis_dir: Vector3, length: float, rings: int, segs: int,
		base_col: Color, ripe_base: float, ripe_tip: float, thin_skin: float, pivot: Vector3, phase: float,
		prof_fn: Callable) -> void:
	var ax := axis_dir.normalized()
	var nrm := ax.cross(Vector3.RIGHT if absf(ax.x) < 0.9 else Vector3.FORWARD).normalized()
	var bn := ax.cross(nrm).normalized()

	var grid_p: Array = []
	var grid_col: Array = []
	for ri in range(rings + 1):
		var v := float(ri) / float(rings)
		var row_p := PackedVector3Array()
		var row_c := PackedColorArray()
		var center := origin + ax * (v * length)
		for si in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var d := nrm * cos(ang) + bn * sin(ang)
			var pr: Array = prof_fn.call(v, ang)
			var r := float(pr[0])
			if ri == 0 or ri == rings:
				r = 0.0
			var ao := float(pr[1])
			var cm: Color = pr[2] if pr.size() > 2 and pr[2] is Color else Color.WHITE
			row_p.append(center + d * r)
			row_c.append(Color(base_col.r * cm.r, base_col.g * cm.g, base_col.b * cm.b, ao))
		grid_p.append(row_p)
		grid_col.append(row_c)

	# Compute smooth surface normals from finite differences on the sculpted 3D grid (captures 3D ribs & lobes!)
	var idx_grid: Array = []
	for ri in range(rings + 1):
		var v := float(ri) / float(rings)
		var ripe := lerpf(ripe_base, ripe_tip, v)
		var row_idx := PackedInt32Array()
		var rp_prev: PackedVector3Array = grid_p[maxi(0, ri - 1)]
		var rp_cur: PackedVector3Array = grid_p[ri]
		var rp_next: PackedVector3Array = grid_p[mini(rings, ri + 1)]
		var rc_cur: PackedColorArray = grid_col[ri]
		for si in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var d_rad := nrm * cos(ang) + bn * sin(ang)
			var td := -nrm * sin(ang) + bn * cos(ang)
			var vn: Vector3
			if ri == 0:
				vn = (-ax * 0.85 + d_rad * 0.52).normalized()
			elif ri == rings:
				vn = (ax * 0.85 + d_rad * 0.52).normalized()
			else:
				var s_prev := (si - 1 + segs) % segs
				var s_next := (si + 1) % segs
				var du := rp_cur[s_next] - rp_cur[s_prev]
				var dv := rp_next[si % segs] - rp_prev[si % segs]
				vn = dv.cross(du)
				if vn.length_squared() < 1e-12:
					vn = d_rad
				else:
					vn = vn.normalized()
					if vn.dot(d_rad) < 0.0:
						vn = -vn
			row_idx.append(buf.add_vert(rp_cur[si], vn, td, Vector2(u, v), Vector2(ripe, thin_skin), rc_cur[si], pivot, phase))
		idx_grid.append(row_idx)

	for ri in rings:
		var r0: PackedInt32Array = idx_grid[ri]
		var r1: PackedInt32Array = idx_grid[ri + 1]
		for si in segs:
			if ri == 0:
				buf.tri(r0[si], r1[si], r1[si + 1])
			elif ri == rings - 1:
				buf.tri(r0[si], r1[si], r0[si + 1])
			else:
				buf.quad(r0[si], r1[si], r1[si + 1], r0[si + 1])


## Builds one fruit of `form` at `lod` (`0` = Hero 150..400 tris, `1` = Mid hull ~40..72 tris, `2` = Far 0 tris),
## stalk attach point at `(0, 0, 0)`. Base fruit colour is linear WHITE unless `p["colour"]` is given, so callers can
## stamp a template buffer across many hues without re-running profile math.
static func build_form_buf(form: String, p: Dictionary = {}, lod: int = 0, seed: int = 1) -> Buf:
	var buf := Buf.new()
	if lod >= 2:
		return buf
	var pivot := Vector3.ZERO
	var phase := KRand.unit(KRand.hash_ints(seed, [17]))
	var col: Color = p.get("colour", Color.WHITE)
	var cauliflory := bool(p.get("cauliflory", false))
	var start_dir: Vector3 = p.get("start_dir", Vector3(0.98, -0.18, 0.0) if cauliflory else Vector3(0.32, -0.94, 0.0))
	var hero := lod == 0

	match form:
		"pod":
			var L := float(p.get("length", 0.28))
			var R := float(p.get("radius", 0.068))
			var sl := float(p.get("stalk_len", 0.14 if cauliflory else 0.14))
			var ribs := int(p.get("ribs", 10))
			var rib_d := float(p.get("rib_depth", 0.14))
			var head := _build_peduncle_and_calyx(buf, sl, R * 0.16, start_dir, R * 0.42, R * 0.24, 5,
				3 if hero else 2, 6 if hero else 4, pivot, phase, hero, 0.42 if cauliflory else 1.0)
			var b_rings := 10 if hero else 5
			var b_segs := 14 if hero else 6
			var pod_ax := (head["dir"] as Vector3).lerp(Vector3.DOWN, 0.52 if cauliflory else 0.75).normalized()
			_add_lathe_body(buf, head["pos"], pod_ax, L, b_rings, b_segs,
				col, 0.72, 0.96, float(p.get("thin_skin", 0.08)), pivot, phase,
				func(v: float, ang: float) -> Array:
					# Asymmetric cacao/baobab gourd profile: full upper belly tapering to a pointed furrowed apex
					var env := sin(PI * pow(clampf(v, 0.0, 1.0), 0.74))
					var tip_pull := 1.0 - 0.24 * smoothstep(0.68, 1.0, v)
					var rib_w := cos(ang * float(ribs))
					var wart := 0.035 * sin(v * PI * 7.0 + cos(ang * 3.0)) if hero else 0.0
					var rf := 1.0 + (rib_d * rib_w * sin(v * PI) + wart if hero else 0.0)
					var ao := clampf(0.84 + 0.16 * rib_w - 0.12 * (1.0 - v), 0.48, 1.0)
					return [R * env * tip_pull * rf, ao])

		"lantern":
			var L := float(p.get("length", 0.28))
			var R := float(p.get("radius", 0.108))
			var sl := float(p.get("stalk_len", 0.15))
			var thin := float(p.get("thin_skin", 0.92))
			var head := _build_peduncle_and_calyx(buf, sl, R * 0.085, start_dir, R * 0.34, R * 0.16, 5,
				3 if hero else 2, 6 if hero else 4, pivot, phase, hero)
			var orig: Vector3 = head["pos"]
			var ax := ((head["dir"] as Vector3).lerp(Vector3.DOWN, 0.85)).normalized()
			if not hero:
				_add_lathe_body(buf, orig, ax, L, 5, 6, col, 0.80, 1.0, thin, pivot, phase,
					func(v: float, ang: float) -> Array:
						var env := sin(PI * pow(clampf(v, 0.0, 1.0), 0.62))
						var rf := 1.0 + 0.10 * cos(ang * 5.0)
						return [R * env * rf, 0.90])
			else:
				# 1. Upper fused 5-ribbed inflated papery bladder dome (v = 0.0 .. 0.44)
				var nrm := ax.cross(Vector3.RIGHT if absf(ax.x) < 0.9 else Vector3.FORWARD).normalized()
				var bn := ax.cross(nrm).normalized()
				var u_rings := 3
				var u_segs := 15
				var dome_idx: Array = []
				for ri in range(u_rings + 1):
					var v := 0.44 * float(ri) / float(u_rings)
					var env := sin(PI * pow(maxf(v, 0.001), 0.60))
					var row := PackedInt32Array()
					for si in range(u_segs + 1):
						var fu := float(si) / float(u_segs)
						var ang := fu * TAU
						var d := nrm * cos(ang) + bn * sin(ang)
						var td := -nrm * sin(ang) + bn * cos(ang)
						var rib := cos(ang * 5.0)
						var r := 0.0 if ri == 0 else R * env * (1.0 + 0.14 * rib)
						var vn := (-ax * 0.8 + d * 0.6).normalized() if ri == 0 else (d + ax * (v - 0.32) * 0.65).normalized()
						var ao := clampf(0.86 + 0.14 * rib, 0.62, 1.0)
						row.append(buf.add_vert(orig + ax * (v * L) + d * r, vn, td, Vector2(fu, v), Vector2(0.88 + 0.12 * v, thin),
							Color(col.r, col.g, col.b, ao), pivot, phase))
					dome_idx.append(row)
				for ri in u_rings:
					var r0: PackedInt32Array = dome_idx[ri]
					var r1: PackedInt32Array = dome_idx[ri + 1]
					for si in u_segs:
						if ri == 0:
							buf.tri(r0[si], r1[si], r1[si + 1])
						else:
							buf.quad(r0[si], r1[si], r1[si + 1], r0[si + 1])
				# 2. Five parted papery lower boat-valves (v = 0.44 .. 1.0) framing narrow slits that reveal the berry inside!
				var v_bands := 3
				var v_cols := 3
				for vi in 5:
					var a_mid := (float(vi) + 0.5) / 5.0 * TAU
					var valve_rows: Array = []
					for bi in range(v_bands + 1):
						var t_b := float(bi) / float(v_bands)
						var v := lerpf(0.44, 1.0, t_b)
						var env := sin(PI * pow(minf(v, 0.998), 0.60))
						# Half-angular span narrows slightly in the middle to open graceful viewing slits, meeting near tip
						var slit_open := sin(t_b * PI) * 0.24
						var half_span := (TAU / 10.0) * (1.0 - slit_open)
						var prow := PackedInt32Array()
						for ci in range(v_cols + 1):
							var fc := float(ci) / float(v_cols)
							var ang := a_mid + lerpf(-half_span, half_span, fc)
							var d := nrm * cos(ang) + bn * sin(ang)
							var td := -nrm * sin(ang) + bn * cos(ang)
							var cup := sin(fc * PI)
							var r := 0.004 if bi == v_bands else R * env * (0.94 + 0.18 * cup)
							var vn := (d + ax * 0.42).normalized()
							var fu := (float(vi) + fc) / 5.0
							prow.append(buf.add_vert(orig + ax * (v * L) + d * r, vn, td, Vector2(fu, v), Vector2(0.95, thin),
								Color(col.r * (0.94 + 0.08 * cup), col.g * (0.94 + 0.08 * cup), col.b * (0.94 + 0.08 * cup), 0.88 + 0.12 * cup), pivot, phase))
						valve_rows.append(prow)
					for bi in v_bands:
						var r0v: PackedInt32Array = valve_rows[bi]
						var r1v: PackedInt32Array = valve_rows[bi + 1]
						for ci in v_cols:
							if bi == v_bands - 1:
								buf.tri(r0v[ci], r1v[ci], r0v[ci + 1])
							else:
								buf.quad(r0v[ci], r1v[ci], r1v[ci + 1], r0v[ci + 1])
				# 3. Suspended innercolumella thread + plump glossy inner berry at the lantern's heart (v ~ 0.48)
				var berry_c := orig + ax * (L * 0.46)
				var berry_r := R * 0.38
				_add_tube(buf, PackedVector3Array([orig, orig + ax * (L * 0.34)]), PackedFloat32Array([R * 0.04, R * 0.03]),
					4, _stalk_col(), _stalk_col(), Vector2(-1.0, 0.0), pivot, phase, false, false)
				var inner_col := Color(col.r * 0.42 + 0.08, col.g * 0.16 + 0.02, col.b * 0.24 + 0.04, 0.95)
				_add_lathe_body(buf, berry_c - ax * berry_r, ax, berry_r * 2.0, 5, 9,
					inner_col, 1.0, 1.0, -0.5, pivot, phase,
					func(v: float, _ang: float) -> Array:
						return [berry_r * sin(v * PI), 0.92])

		"bunch":
			var L := float(p.get("length", 0.20))
			var br := float(p.get("berry_r", 0.030))
			var sl := float(p.get("stalk_len", 0.075))
			var thin := float(p.get("thin_skin", 0.52))
			if not hero:
				var head_m := _build_peduncle_and_calyx(buf, sl, br * 0.22, start_dir, br * 0.5, br * 0.25, 4,
					2, 4, pivot, phase, false)
				# Low-hull sculpted berry cluster (5 bands x 6 sides = 48 tris + 16 stalk = 64 tris)
				_add_lathe_body(buf, head_m["pos"], Vector3.DOWN, L, 5, 6, col, 0.30, 1.0, thin, pivot, phase,
					func(v: float, ang: float) -> Array:
						var env := sin(PI * pow(clampf(v, 0.0, 1.0), 0.58)) * (1.0 - 0.28 * v)
						var lump := 1.0 + 0.16 * cos(ang * 3.0 + v * 7.0)
						return [br * 2.05 * env * lump, 0.85])
			else:
				# Branched panicle rachis + 7 individual bumpy berries ripening from green-gold at apex to ripe crimson!
				var d0 := start_dir.normalized() if start_dir.length_squared() > 1e-6 else Vector3(0.3, -0.95, 0.0).normalized()
				var spine := PackedVector3Array()
				var srads := PackedFloat32Array()
				var sp := Vector3.ZERO
				spine.append(sp)
				srads.append(br * 0.34)
				for i in range(1, 4):
					var u := float(i) / 3.0
					sp += d0.lerp(Vector3.DOWN, pow(u, 0.75)).normalized() * ((sl + L * 0.62) / 3.0)
					spine.append(sp)
					srads.append(br * lerpf(0.24, 0.11, u))
				_add_tube(buf, spine, srads, 5, _stalk_col(), _calyx_col(), Vector2(-1.0, 0.0), pivot, phase, true, true)
				var n_berries := 7
				for bi in n_berries:
					var fb := float(bi) / float(n_berries - 1)
					var spine_t := lerpf(0.38, 0.98, fb)
					var s_idx := clampf(spine_t * 3.0, 0.0, 2.999)
					var si0 := int(floorf(s_idx))
					var root_p := spine[si0].lerp(spine[si0 + 1], s_idx - float(si0))
					var az := float(bi) * GOLDEN_ANGLE + phase * TAU
					var reach := br * lerpf(1.75, 0.65, fb * fb)
					var ped_dir := (Vector3(cos(az) * 0.78, -0.62 - 0.35 * fb, sin(az) * 0.78)).normalized()
					var b_top := root_p + ped_dir * reach
					_add_tube(buf, PackedVector3Array([root_p, b_top]), PackedFloat32Array([br * 0.12, br * 0.16]),
						3, _stalk_col(), _calyx_col(), Vector2(-0.5, 0.0), pivot, phase, false, false)
					var r_here := br * lerpf(1.06, 0.84, fb)
					# Outer/upper berries ripen first (ripe ~ 1.0), lower tip berries still turning (ripe ~ 0.18)!
					var ripe_b := clampf(1.02 - fb * 0.78, 0.15, 1.0)
					_add_lathe_body(buf, b_top - ped_dir * (r_here * 0.12), ped_dir.lerp(Vector3.DOWN, 0.65),
						r_here * 2.05, 4, 7, col, ripe_b * 0.92, minf(1.0, ripe_b * 1.08), thin, pivot, phase,
						func(v: float, ang: float) -> Array:
							var bump := 1.0 + 0.055 * sin(ang * 5.0 + v * 9.0)
							var ao := clampf(0.76 + 0.24 * sin(v * PI), 0.55, 1.0)
							return [r_here * sin(v * PI) * bump, ao])

		"drupe":
			var L := float(p.get("length", 0.095))
			var R := float(p.get("radius", 0.040))
			var sl := float(p.get("stalk_len", 0.068))
			var cnt := clampi(int(p.get("drupes", 2)), 1, 3)
			var banded := bool(p.get("band", false))
			var thin := float(p.get("thin_skin", 0.22))
			var d0 := start_dir.normalized() if start_dir.length_squared() > 1e-6 else Vector3(0.3, -0.95, 0.0).normalized()
			var fork_p := d0.lerp(Vector3.DOWN, 0.45).normalized() * (sl * 0.48)
			_add_tube(buf, PackedVector3Array([Vector3.ZERO, fork_p]), PackedFloat32Array([R * 0.28, R * 0.18]),
				5 if hero else 4, _stalk_col(), _stalk_col(), Vector2(-1.0, 0.0), pivot, phase, true, false)
			var use_cnt := cnt if hero else mini(cnt, 2)
			for di in use_cnt:
				var az := float(di) / float(maxi(1, use_cnt)) * TAU + phase * TAU + 0.4
				var splay := 0.0 if use_cnt == 1 else 0.52
				var br_dir := (Vector3(cos(az) * splay, -1.0, sin(az) * splay)).normalized()
				var tip_p := fork_p + br_dir * (sl * (0.55 + 0.14 * float(di)))
				_add_tube(buf, PackedVector3Array([fork_p, (fork_p + tip_p) * 0.5 + Vector3(0, 0.004, 0), tip_p]),
					PackedFloat32Array([R * 0.16, R * 0.12, R * 0.20]), 5 if hero else 3,
					_stalk_col(), _calyx_col(), Vector2(-0.5, 0.0), pivot, phase, false, false)
				if hero:
					_add_tube(buf, PackedVector3Array([tip_p - br_dir * 0.003, tip_p + br_dir * (R * 0.22)]),
						PackedFloat32Array([R * 0.18, R * 0.44]), 8, _calyx_col(), _calyx_col(),
						Vector2(-0.5, 0.0), pivot, phase, false, false, 4, 0.18)
				var d_ax := br_dir.lerp(Vector3.DOWN, 0.65).normalized()
				var ripe_d := clampf(0.95 - 0.28 * float(di), 0.30, 1.0)
				var cream_lin := hex_to_linear(0xd8c8a0)
				var d_rings := (7 if cnt == 1 else 6) if hero else 3
				var d_segs := (11 if cnt == 1 else 9) if hero else 5
				_add_lathe_body(buf, tip_p + d_ax * (R * 0.06), d_ax, L * (1.0 - 0.07 * float(di)),
					d_rings, d_segs, col, ripe_d * 0.9, ripe_d, thin, pivot, phase,
					func(v: float, ang: float) -> Array:
						var env := sin(PI * pow(clampf(v, 0.0, 1.0), 0.86))
						# Subtle longitudinal plum/olive suture crease
						var suture := 1.0 - (0.06 * exp(-pow((ang - PI) * 2.2, 2.0)) if hero else 0.0)
						var cm := Color.WHITE
						if banded:
							# Whorl olive's signature twisted pale spiral band round the olive body
							var helix := sin(ang + v * TAU * 1.15)
							var bk := smoothstep(0.32, 0.72, helix) * sin(v * PI)
							if col.r > 0.85 and col.g > 0.85 and col.b > 0.85:
								cm = Color.WHITE.lerp(Color(1.48, 1.42, 1.28), bk * 0.88)
							else:
								cm = Color.WHITE.lerp(Color(cream_lin.r / maxf(col.r, 0.06), cream_lin.g / maxf(col.g, 0.06), cream_lin.b / maxf(col.b, 0.04)), bk * 0.88)
						return [R * env * suture, clampf(0.80 + 0.20 * sin(v * PI), 0.55, 1.0), cm])

		"catkin":
			var L := float(p.get("length", 1.10))
			var ws := float(p.get("wing_span", 0.115))
			var sl := float(p.get("stalk_len", 0.10))
			var thin := float(p.get("thin_skin", 0.48))
			var d0 := start_dir.normalized() if start_dir.length_squared() > 1e-6 else Vector3(0.35, -0.93, 0.0).normalized()
			var r_segs := 7 if hero else 3
			var r_pts := PackedVector3Array()
			var r_rads := PackedFloat32Array()
			var rp := Vector3.ZERO
			r_pts.append(rp)
			r_rads.append(ws * 0.13)
			var total_l := sl + L
			for i in range(1, r_segs + 1):
				var u := float(i) / float(r_segs)
				var dir_i := d0.lerp(Vector3.DOWN, pow(u, 0.55)).normalized()
				# Gentle natural sinuous hang down the catkin chain
				dir_i += Vector3(sin(u * PI * 1.6 + phase * TAU) * 0.06, 0.0, cos(u * PI * 1.4 + phase * TAU) * 0.06)
				rp += dir_i.normalized() * (total_l / float(r_segs))
				r_pts.append(rp)
				r_rads.append(ws * lerpf(0.085, 0.032, u))
			_add_tube(buf, r_pts, r_rads, 5 if hero else 4, _stalk_col(), _calyx_col(), Vector2(-1.0, 0.0), pivot, phase, true, true)
			if not hero:
				# Mid LOD: 3 crossed undulating fluted wing-ribbons down the rachis (36 tris + 24 rachis = 60 tris)
				for wi in 3:
					var az := float(wi) / 3.0 * PI + phase * TAU
					var side := Vector3(cos(az), 0.0, sin(az))
					var fn := Vector3(-sin(az), 0.15, cos(az)).normalized()
					var rows_idx: Array = []
					for ri in range(1, r_pts.size()):
						var fu := float(ri - 1) / float(maxi(1, r_pts.size() - 2))
						var w_here := ws * 0.52 * sin(PI * clampf(fu * 0.88 + 0.08, 0.05, 0.96))
						var cp := r_pts[ri]
						var ripe_w := lerpf(0.95, 0.30, fu)
						var r_i := PackedInt32Array()
						for ci in 3:
							var sx := float(ci - 1)
							var vp := cp + side * (sx * w_here) + fn * (0.14 * w_here * (1.0 - absf(sx)))
							r_i.append(buf.add_vert(vp, fn, side, Vector2(float(ci) * 0.5, fu * 4.0), Vector2(ripe_w, thin),
								Color(col.r, col.g, col.b, 0.86 + 0.14 * absf(sx)), pivot, phase))
						rows_idx.append(r_i)
					for ri in range(rows_idx.size() - 1):
						var a0: PackedInt32Array = rows_idx[ri]
						var a1: PackedInt32Array = rows_idx[ri + 1]
						buf.quad(a0[0], a1[0], a1[1], a0[1])
						buf.quad(a0[1], a1[1], a1[2], a0[2])
			else:
				# Hero LOD: 15 spiralling winged samara nutlets along the pendulous rachis (15 * 14 = 210 tris + 70 rachis = 280 tris)
				var whorls := 15
				for wi in whorls:
					var fw := float(wi) / float(whorls - 1)
					var rt := lerpf(sl / total_l + 0.04, 0.97, fw) * float(r_segs)
					var ri0 := mini(r_segs - 1, int(floorf(rt)))
					var cp := r_pts[ri0].lerp(r_pts[ri0 + 1], rt - float(ri0))
					var az := float(wi) * GOLDEN_ANGLE + phase * TAU
					var scale_w := sin(PI * clampf(fw * 0.86 + 0.10, 0.12, 0.94))
					var span := ws * (0.62 + 0.42 * scale_w)
					var nut_r := span * 0.16
					var ripe_n := clampf(0.98 - fw * 0.62, 0.25, 1.0)
					var rad := Vector3(cos(az), 0.0, sin(az))
					var lat := Vector3(-sin(az), 0.0, cos(az))
					# Central plump nutlet diamond (6 tris: top apex + 3 equatorial verts + bottom apex)
					var nt_top := buf.add_vert(cp + Vector3(0, nut_r * 1.15, 0), Vector3.UP, lat, Vector2(0.5, 0.2),
						Vector2(ripe_n, 0.15), Color(col.r * 0.78, col.g * 0.76, col.b * 0.55, 0.82), pivot, phase)
					var nt_bot := buf.add_vert(cp - Vector3(0, nut_r * 1.25, 0), Vector3.DOWN, lat, Vector2(0.5, 0.8),
						Vector2(ripe_n, 0.15), Color(col.r * 0.72, col.g * 0.70, col.b * 0.50, 0.75), pivot, phase)
					var eq := PackedInt32Array()
					for ei in 3:
						var ea := az + float(ei) * TAU / 3.0
						var ed := Vector3(cos(ea), 0.0, sin(ea))
						eq.append(buf.add_vert(cp + ed * nut_r, ed, Vector3(-sin(ea), 0.0, cos(ea)), Vector2(float(ei) / 3.0, 0.5),
							Vector2(ripe_n, 0.15), Color(col.r * 0.82, col.g * 0.80, col.b * 0.58, 0.85), pivot, phase))
					for ei in 3:
						var en := (ei + 1) % 3
						buf.tri(nt_top, eq[ei], eq[en])
						buf.tri(nt_bot, eq[en], eq[ei])
					# Paired cupped papery samara wings sweeping outward and slightly upward (4 tris per wing x 2 = 8 tris)
					for sgn: float in [-1.0, 1.0]:
						var w_out := (lat * sgn * 0.86 + rad * 0.32 + Vector3.UP * 0.34).normalized()
						var w_chord := (rad * 0.78 - lat * sgn * 0.22 + Vector3.DOWN * 0.42).normalized()
						var w_nrm := w_out.cross(w_chord).normalized() * sgn
						if w_nrm.y < 0.0:
							w_nrm = -w_nrm
						var p_root := cp + lat * (sgn * nut_r * 0.55)
						var p_mid_a := p_root + w_out * (span * 0.48) + w_chord * (span * 0.24) + w_nrm * (span * 0.08)
						var p_mid_b := p_root + w_out * (span * 0.48) - w_chord * (span * 0.24) + w_nrm * (span * 0.08)
						var p_tip_a := p_root + w_out * (span * 0.96) + w_chord * (span * 0.15)
						var p_tip_b := p_root + w_out * (span * 0.96) - w_chord * (span * 0.15)
						var wc := Color(col.r * 1.05, col.g * 1.05, col.b * 0.96, 0.94)
						var ir := buf.add_vert(p_root, w_nrm, w_out, Vector2(0.5, 0.0), Vector2(ripe_n, thin), wc, pivot, phase)
						var ima := buf.add_vert(p_mid_a, w_nrm, w_out, Vector2(0.15, 0.5), Vector2(ripe_n, thin), wc, pivot, phase)
						var imb := buf.add_vert(p_mid_b, w_nrm, w_out, Vector2(0.85, 0.5), Vector2(ripe_n, thin), wc, pivot, phase)
						var ita := buf.add_vert(p_tip_a, w_nrm, w_out, Vector2(0.25, 1.0), Vector2(ripe_n, thin), wc, pivot, phase)
						var itb := buf.add_vert(p_tip_b, w_nrm, w_out, Vector2(0.75, 1.0), Vector2(ripe_n, thin), wc, pivot, phase)
						buf.tri(ir, ima, imb)
						buf.quad(ima, ita, itb, imb)

		"hand":
			var fl := float(p.get("finger_len", 0.20))
			var fr := float(p.get("finger_r", 0.026))
			var sl := float(p.get("stalk_len", 0.085))
			var nf := clampi(int(p.get("fingers", 6)), 4, 8)
			var head_h := _build_peduncle_and_calyx(buf, sl, fr * 0.62, start_dir, fr * 1.85, fr * 0.95, 6,
				3 if hero else 2, 6 if hero else 4, pivot, phase, hero)
			var cush_p: Vector3 = head_h["pos"]
			var fwd := Vector3(start_dir.x, 0.0, start_dir.z)
			fwd = fwd.normalized() if fwd.length_squared() > 1e-5 else Vector3.RIGHT
			var lat_h := Vector3(-fwd.z, 0.0, fwd.x)
			var use_nf := nf if hero else 3
			var f_segs := 4 if hero else 2
			var f_sides := 5 if hero else 3
			for fi in use_nf:
				var u_f := (float(fi) / float(maxi(1, use_nf - 1))) * 2.0 - 1.0
				var rank := fi % 2
				var splay_ang := u_f * 0.68
				var f_out := (fwd * cos(splay_ang) + lat_h * sin(splay_ang)).normalized()
				var f_root := cush_p + lat_h * (u_f * fr * 1.45) - Vector3.UP * (float(rank) * fr * 0.65)
				var f_pts := PackedVector3Array()
				var f_rads := PackedFloat32Array()
				var fp := f_root
				f_pts.append(fp)
				f_rads.append(fr * (0.58 if hero else 0.95))
				for si in range(1, f_segs + 1):
					var t_s := float(si) / float(f_segs)
					# Plantain fingers hang out from the cushion and curve upward toward their dark floral tips
					var f_dir := (f_out * lerpf(0.75, 0.88, t_s) + Vector3.DOWN * lerpf(0.66, -0.48, t_s)).normalized()
					fp += f_dir * (fl / float(f_segs))
					f_pts.append(fp)
					var env_r := sin(PI * clampf(t_s * 0.82 + 0.14, 0.08, 0.95))
					f_rads.append(fr * (1.05 if hero else 1.55) * env_r)
				var ripe_f := clampf(0.95 - 0.12 * absf(u_f) - 0.14 * float(rank), 0.35, 1.0)
				var fc0 := Color(col.r * 0.82, col.g * 0.88, col.b * 0.62, 0.82)
				var fc1 := Color(col.r, col.g, col.b, 0.96)
				_add_tube(buf, f_pts, f_rads, f_sides, fc0, fc1, Vector2(ripe_f, 0.14), pivot, phase, false, true, 5 if hero else 0, 0.10)

		"cone":
			var L := float(p.get("length", 0.22))
			var R := float(p.get("radius", 0.078))
			var sl := float(p.get("stalk_len", 0.14 if cauliflory else 0.095))
			var head_c := _build_peduncle_and_calyx(buf, sl, R * 0.22, start_dir, R * 0.52, R * 0.24, 6,
				3 if hero else 2, 6 if hero else 4, pivot, phase, hero, 0.42 if cauliflory else 1.0)
			var orig_c: Vector3 = head_c["pos"]
			var ax_c := ((head_c["dir"] as Vector3).lerp(Vector3.DOWN, 0.52 if cauliflory else 0.72)).normalized()
			if int(p.get("flames", 0)) > 0:
				# a dragon fruit: a smooth berry in fleshy scales that stand off it like flames and turn green toward their tips, the longest round its end
				_add_lathe_body(buf, orig_c, ax_c, L * 0.86, 7 if hero else 4, 10 if hero else 6, col, 0.92, 1.0, 0.0, pivot, phase,
					func(v: float, _ang: float) -> Array:
						return [R * pow(maxf(0.0, sin(PI * pow(clampf(v, 0.0, 1.0), 0.84))), 0.72), 0.72 + 0.28 * sin(v * PI)])
				var nf := ax_c.cross(Vector3.RIGHT if absf(ax_c.x) < 0.9 else Vector3.FORWARD).normalized()
				var bf := ax_c.cross(nf).normalized()
				var n_fl := int(p["flames"]) if hero else int(p["flames"]) / 2
				var tip_c := Color(0.30, 0.46, 0.10, 0.96)
				for si in n_fl:
					var fv := pow((float(si) + 0.6) / float(n_fl), 0.82)
					var az := float(si) * GOLDEN_ANGLE + phase * TAU
					var d := nf * cos(az) + bf * sin(az)
					var lat := -nf * sin(az) + bf * cos(az)
					var bv := minf(fv * 0.90, 0.93)
					var rb := R * pow(maxf(0.0, sin(PI * pow(bv, 0.84))), 0.72)
					var fl_w := R * lerpf(0.46, 0.27, fv)
					var fl_l := L * lerpf(0.22, 0.44, fv)
					var base_f := orig_c + ax_c * (bv * L * 0.86) + d * (rb * 0.93)
					# up the berry's side first, then standing off it
					var go := (ax_c * 0.95 + d * lerpf(0.42, 0.16, fv)).normalized()
					var mid_f := base_f + go * (fl_l * 0.52) + d * (R * 0.05)
					var end_f := mid_f + (ax_c * 0.72 + d * lerpf(0.72, 0.42, fv)).normalized() * (fl_l * 0.52)
					var fn := (d - ax_c * 0.30).normalized()
					# (its colours as they are, linear, whatever the berry's own and its ripeness: pink at the foot, paler up its length, green at the tip)
					var c_b := Color(0.78, 0.055, 0.21, 0.80)
					var c_m := Color(0.80, 0.20, 0.27, 0.96)
					var i0 := buf.add_vert(base_f - lat * fl_w * 0.5, fn, lat, Vector2(0.0, 0.0), Vector2(-0.5, 0.0), c_b, pivot, phase)
					var i1 := buf.add_vert(base_f + lat * fl_w * 0.5, fn, lat, Vector2(1.0, 0.0), Vector2(-0.5, 0.0), c_b, pivot, phase)
					if hero:
						var i2 := buf.add_vert(mid_f - lat * fl_w * 0.40, fn, lat, Vector2(0.0, 0.5), Vector2(-0.5, 0.0), c_m, pivot, phase)
						var i3 := buf.add_vert(mid_f + lat * fl_w * 0.40, fn, lat, Vector2(1.0, 0.5), Vector2(-0.5, 0.0), c_m, pivot, phase)
						var i4 := buf.add_vert(end_f, (fn - ax_c * 0.3).normalized(), lat, Vector2(0.5, 1.0), Vector2(-0.5, 0.0), tip_c, pivot, phase)
						buf.tri(i0, i2, i1)
						buf.tri(i1, i2, i3)
						buf.tri(i2, i4, i3)
					else:
						var i5 := buf.add_vert(end_f, fn, lat, Vector2(0.5, 1.0), Vector2(-0.5, 0.0), tip_c, pivot, phase)
						buf.tri(i0, i5, i1)
			elif not hero:
				_add_lathe_body(buf, orig_c, ax_c, L, 5, 6, col, 0.75, 1.0, 0.0, pivot, phase,
					func(v: float, _ang: float) -> Array:
						var env := sin(PI * pow(clampf(v, 0.0, 1.0), 0.68))
						return [R * env, 0.86])
			else:
				# Dark inner cone core spindle (4 bands x 7 sides) + 34 overlapping 3D diamond umbo scales!
				var core_c := Color(col.r * 0.45, col.g * 0.36, col.b * 0.28, 0.52)
				_add_lathe_body(buf, orig_c, ax_c, L, 4, 7, core_c, 0.70, 0.85, 0.0, pivot, phase,
					func(v: float, _ang: float) -> Array:
						return [R * 0.74 * sin(PI * pow(clampf(v, 0.0, 1.0), 0.68)), 0.52])
				var nrm_c := ax_c.cross(Vector3.RIGHT if absf(ax_c.x) < 0.9 else Vector3.FORWARD).normalized()
				var bn_c := ax_c.cross(nrm_c).normalized()
				var n_scales := 34
				for si in n_scales:
					var fv := (float(si) + 0.5) / float(n_scales)
					var env := sin(PI * pow(fv, 0.66))
					var az := float(si) * GOLDEN_ANGLE + phase * TAU
					var d := nrm_c * cos(az) + bn_c * sin(az)
					var lat := -nrm_c * sin(az) + bn_c * cos(az)
					var r_core := R * 0.70 * env
					var sc_w := R * (0.28 + 0.28 * env)
					var sc_h := L * (0.14 + 0.10 * env)
					var base_p := orig_c + ax_c * (fv * L - sc_h * 0.35) + d * (r_core * 0.88)
					var left_p := orig_c + ax_c * (fv * L + sc_h * 0.15) + d * (r_core + sc_w * 0.34) - lat * sc_w
					var right_p := orig_c + ax_c * (fv * L + sc_h * 0.15) + d * (r_core + sc_w * 0.34) + lat * sc_w
					var tip_p := orig_c + ax_c * (fv * L + sc_h * 0.68) + d * (r_core + sc_w * 0.58)
					var umbo_p := orig_c + ax_c * (fv * L + sc_h * 0.28) + d * (r_core + sc_w * 0.68)
					var sn := (d * 0.86 + ax_c * 0.32).normalized()
					var ripe_s := clampf(0.65 + 0.35 * fv, 0.4, 1.0)
					var c_base := Color(col.r * 0.68, col.g * 0.62, col.b * 0.56, 0.62)
					var c_tip := Color(col.r * 1.08, col.g * 1.04, col.b * 0.96, 0.98)
					var ib := buf.add_vert(base_p, sn, lat, Vector2(0.5, 0.0), Vector2(ripe_s, 0.0), c_base, pivot, phase)
					var il := buf.add_vert(left_p, (sn - lat * 0.28).normalized(), lat, Vector2(0.0, 0.5), Vector2(ripe_s, 0.0), col, pivot, phase)
					var ir2 := buf.add_vert(right_p, (sn + lat * 0.28).normalized(), lat, Vector2(1.0, 0.5), Vector2(ripe_s, 0.0), col, pivot, phase)
					var it := buf.add_vert(tip_p, (sn + ax_c * 0.35).normalized(), lat, Vector2(0.5, 1.0), Vector2(ripe_s, 0.0), c_tip, pivot, phase)
					var iu := buf.add_vert(umbo_p, d, lat, Vector2(0.5, 0.55), Vector2(ripe_s, 0.0), c_tip, pivot, phase)
					buf.tri(ib, il, iu)
					buf.tri(ib, iu, ir2)
					buf.tri(il, it, iu)
					buf.tri(iu, it, ir2)

	return buf


static func build_form(form: String, p: Dictionary = {}, lod: int = 0, seed: int = 1) -> ArrayMesh:
	return build_form_buf(form, p, lod, seed).to_mesh()


## Places a species' `fruit` spec onto the attach points emitted by KLPLANT (`[{pos, dir, radius, bole_r, where}]`),
## returning `{meshes: [hero_mesh, mid_mesh], tris: [hero_tris, mid_tris], count: int, placed: Array}`.
## Every fruit's stalk top sits at `attach["pos"]`, oriented so its curved stalk emerges along `attach["dir"]` and
## hangs downward under gravity, with trunk & ground clearance verified.
static func build_tree_fruit(fruit_spec: Dictionary, attach_points: Array, bole_profile: Array, seed: int) -> Dictionary:
	if fruit_spec.is_empty() or attach_points.is_empty():
		return {"meshes": [ArrayMesh.new(), ArrayMesh.new()], "tris": [0, 0], "count": 0, "placed": []}

	var form := str(fruit_spec.get("form", "pod"))
	var where := str(fruit_spec.get("where", "under_crown"))
	var cauliflory := where == "bole" or bool(fruit_spec.get("cauliflory", false))
	var want_lo := int((fruit_spec.get("count", [12, 18]) as Array)[0]) if fruit_spec.get("count") is Array else int(fruit_spec.get("count", 14))
	var want_hi := int((fruit_spec.get("count", [12, 18]) as Array)[1]) if fruit_spec.get("count") is Array else want_lo
	var target_n := int(roundf(lerpf(float(want_lo), float(want_hi), KRand.unit(KRand.hash_ints(seed, [301])))))
	var min_sep := float(fruit_spec.get("min_sep", 0.24 if cauliflory else 0.42))
	var hex_cols: Array = fruit_spec.get("colours", [0xd85a28])
	var stands := bool(fruit_spec.get("stand", false))

	# Build 2 seeded unit templates per LOD (colour WHITE so per-fruit linear palette colours tint cleanly)
	var tpl_p := fruit_spec.duplicate()
	tpl_p["cauliflory"] = cauliflory
	tpl_p["colour"] = Color.WHITE
	tpl_p["start_dir"] = Vector3(0.98, -0.18, 0.0) if cauliflory else (Vector3.DOWN if stands else Vector3(0.38, -0.92, 0.0))
	var tpls_hero := [build_form_buf(form, tpl_p, 0, seed ^ 0x1357), build_form_buf(form, tpl_p, 0, seed ^ 0x2468)]
	var tpls_mid := [build_form_buf(form, tpl_p, 1, seed ^ 0x1357), build_form_buf(form, tpl_p, 1, seed ^ 0x2468)]

	# Deterministically shuffle candidate indices by integer hash and pick well-spaced, trunk- and ground-clear points
	var order: Array = []
	for i in attach_points.size():
		order.append([KRand.unit(KRand.hash_ints(seed, [401, i])), i])
	order.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

	var hero_out := Buf.new()
	var mid_out := Buf.new()
	var placed: Array = []
	for pair_v: Variant in order:
		if placed.size() >= target_n:
			break
		var idx_ap := int((pair_v as Array)[1])
		var ap: Dictionary = attach_points[idx_ap]
		var pos: Vector3 = ap["pos"]
		var too_close := false
		for prev_v: Variant in placed:
			if pos.distance_to((prev_v as Dictionary)["pos"]) < min_sep:
				too_close = true
				break
		if too_close:
			continue

		var out_d: Vector3 = ap["dir"]
		var horiz := Vector3(out_d.x, 0.0, out_d.z)
		if horiz.length_squared() < 1e-6:
			var yaw_fb := KRand.unit(KRand.hash_ints(seed, [419, idx_ap])) * TAU
			horiz = Vector3(cos(yaw_fb), 0.0, sin(yaw_fb))
		else:
			horiz = horiz.normalized()
		# Yaw jitter (+-22 deg on twigs, +-10 deg on cauliflorous bole so the pod always emerges outward from the bark!)
		var yaw_j := (KRand.unit(KRand.hash_ints(seed, [421, idx_ap])) - 0.5) * (0.34 if cauliflory else 0.78)
		horiz = (Basis(Vector3.UP, yaw_j) * horiz).normalized()
		var sc := lerpf(0.84, 1.18, KRand.unit(KRand.hash_ints(seed, [433, idx_ap]))) * float(fruit_spec.get("scale", 1.0))
		# Template's start_dir has +X outward, +Y up, +Z lateral: align +X -> horiz, +Y -> UP, +Z -> horiz.cross(UP)
		var bz := Vector3.UP.cross(horiz).normalized()
		var xf := Transform3D(Basis(horiz * sc, Vector3.UP * sc, bz * sc), pos)
		if stands:
			# a fruit that stands on its place (a prickly pear's, on the pad's edge): the template hangs by its stalk, so what hung points out along the place's own way
			var away := (out_d as Vector3).normalized()
			var ax_x := away.cross(bz)
			ax_x = ax_x.normalized() if ax_x.length() > 1e-3 else away.cross(Vector3.RIGHT).normalized()
			xf = Transform3D(Basis(ax_x * sc, -away * sc, ax_x.cross(-away) * sc), pos)

		var t_idx := int(KRand.unit(KRand.hash_ints(seed, [439, idx_ap])) * 2.0) % 2
		var th: Buf = tpls_hero[t_idx]
		# Check ground clearance and trunk clearance before accepting this fruit!
		if not _clears_trunk_and_ground(th, xf, [] if stands else bole_profile, cauliflory):
			continue

		var c_hex := int(hex_cols[int(KRand.unit(KRand.hash_ints(seed, [443, idx_ap])) * float(hex_cols.size())) % hex_cols.size()])
		var f_col := hex_to_linear(c_hex)
		var phase := KRand.unit(KRand.hash_ints(seed, [449, idx_ap]))
		var ripe_shift := (KRand.unit(KRand.hash_ints(seed, [457, idx_ap])) - 0.45) * 0.42
		hero_out.append_transformed(th, xf, pos, phase, ripe_shift, f_col)
		mid_out.append_transformed(tpls_mid[t_idx], xf, pos, phase, ripe_shift, f_col)
		placed.append({
			"pos": pos,
			"dir": horiz,
			"scale": sc,
			"where": where,
			"bole_r": float(ap.get("bole_r", 0.0)),
			"weld_m": float(ap.get("weld_m", 0.0)),
			"stem_r": float(ap.get("radius", 0.0)),
		})

	return {
		"meshes": [hero_out.to_mesh(), mid_out.to_mesh()],
		"tris": [hero_out.tris(), mid_out.tris()],
		"count": placed.size(),
		"placed": placed,
	}


## Interpolates `[y, r, axis_x, axis_z]` bole profile at height `y`.
static func bole_at(bole_profile: Array, y: float) -> Dictionary:
	if bole_profile.is_empty():
		return {"axis": Vector2.ZERO, "r": 0.0}
	if y <= float((bole_profile[0] as Array)[0]):
		var b0: Array = bole_profile[0]
		return {"axis": Vector2(float(b0[2]), float(b0[3])), "r": float(b0[1]), "above_top": false}
	var last_idx := bole_profile.size() - 1
	var bl: Array = bole_profile[last_idx]
	if y >= float(bl[0]):
		return {"axis": Vector2(float(bl[2]), float(bl[3])), "r": float(bl[1]), "above_top": true}
	for i in last_idx:
		var a: Array = bole_profile[i]
		var b: Array = bole_profile[i + 1]
		var y0 := float(a[0])
		var y1 := float(b[0])
		if y >= y0 and y <= y1:
			var t := (y - y0) / maxf(1e-5, y1 - y0)
			return {
				"axis": Vector2(lerpf(float(a[2]), float(b[2]), t), lerpf(float(a[3]), float(b[3]), t)),
				"r": lerpf(float(a[1]), float(b[1]), t),
				"above_top": false,
			}
	return {"axis": Vector2.ZERO, "r": 0.0, "above_top": true}


static func _clears_trunk_and_ground(tpl: Buf, xf: Transform3D, bole_profile: Array, cauliflory: bool) -> bool:
	for i in tpl.v.size():
		var wp := xf * tpl.v[i]
		if wp.y < 0.14:
			return false
		# On cauliflory, the woody stalk (`uv2.x < 0`) is intentionally welded 6..10 cm inside the bole;
		# the fruit body (`uv2.x >= 0`) must hang outside the bole core. On crown fruit, every vertex clears the bole.
		var is_body := tpl.uv2[i].x >= 0.0
		if cauliflory and not is_body:
			continue
		if not bole_profile.is_empty():
			var bd := bole_at(bole_profile, wp.y)
			if not bool(bd.get("above_top", true)):
				var d_axis := Vector2(wp.x, wp.z).distance_to(bd["axis"])
				var min_r := float(bd["r"]) * (0.82 if cauliflory else 1.02)
				if d_axis < min_r:
					return false
	return true


## Audits a baked fruit mesh against its attach points and bole profile (used by tests/fruit/fruit_test.gd, with negatives):
##   - every fruit's stalk top (`uv2.x < -0.75`) has vertices within `<= 0.02 m` (2 cm) of its attach point `CUSTOM0.xyz`;
##   - zero vertices lie below ground (`y < 0.05 m`);
##   - zero fruit-body vertices lie trapped inside the trunk;
##   - for cauliflory (`cauliflory = true`), every pod's attach point sits welded `0.06..0.10 m` inside the bole radius.
static func audit_mesh(mesh: ArrayMesh, bole_profile: Array = [], cauliflory: bool = false) -> Dictionary:
	if mesh == null or mesh.get_surface_count() == 0:
		return {"ok": false, "reason": "empty mesh", "fruits": 0}
	var arr := mesh.surface_get_arrays(0)
	var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var u2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var cu: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
	if vx.is_empty() or cu.size() != vx.size() * 4:
		return {"ok": false, "reason": "missing CUSTOM0 attach pivots", "fruits": 0}

	var min_stalk_d := {}       # pivot_key -> float
	var pivot_pos := {}         # pivot_key -> Vector3
	var below_ground := 0
	var inside_trunk := 0
	var min_y := INF
	for i in vx.size():
		var p := vx[i]
		min_y = minf(min_y, p.y)
		if p.y < 0.05:
			below_ground += 1
		var pv := Vector3(cu[i * 4], cu[i * 4 + 1], cu[i * 4 + 2])
		var pk := "%.4f,%.4f,%.4f" % [pv.x, pv.y, pv.z]
		if not pivot_pos.has(pk):
			pivot_pos[pk] = pv
			min_stalk_d[pk] = INF
		if u2[i].x < -0.75:
			var d := p.distance_to(pv)
			if d < float(min_stalk_d[pk]):
				min_stalk_d[pk] = d
		if u2[i].x >= 0.0 and not bole_profile.is_empty():
			var bd := bole_at(bole_profile, p.y)
			if not bool(bd.get("above_top", true)):
				var d_ax := Vector2(p.x, p.z).distance_to(bd["axis"])
				var lim := float(bd["r"]) * (0.80 if cauliflory else 1.0)
				if d_ax < lim:
					inside_trunk += 1

	var worst_stalk_gap := 0.0
	var weld_min := INF
	var weld_max := -INF
	var bad_welds := 0
	for pk: String in pivot_pos.keys():
		var gap := float(min_stalk_d[pk])
		worst_stalk_gap = maxf(worst_stalk_gap, gap)
		if cauliflory and not bole_profile.is_empty():
			var pv2: Vector3 = pivot_pos[pk]
			var bd2 := bole_at(bole_profile, pv2.y)
			var weld := float(bd2["r"]) - Vector2(pv2.x, pv2.z).distance_to(bd2["axis"])
			weld_min = minf(weld_min, weld)
			weld_max = maxf(weld_max, weld)
			if weld < 0.06 - 1e-3 or weld > 0.10 + 1e-3:
				bad_welds += 1

	var ok_all := (
		pivot_pos.size() > 0
		and worst_stalk_gap <= 0.02
		and below_ground == 0
		and inside_trunk == 0
		and (not cauliflory or bole_profile.is_empty() or bad_welds == 0)
	)
	return {
		"ok": ok_all,
		"fruits": pivot_pos.size(),
		"worst_stalk_gap_m": worst_stalk_gap,
		"below_ground": below_ground,
		"inside_trunk": inside_trunk,
		"min_y": min_y,
		"weld_min_m": weld_min if weld_min < INF else 0.0,
		"weld_max_m": weld_max if weld_max > -INF else 0.0,
		"bad_welds": bad_welds,
	}


# ---------------------------------------------------------------------------------------------------------------------
# PROCEDURAL TANGENT-SPACE NORMAL MAPS & SHADER MATERIALS (main thread)


static func _c2_noise(x: float, y: float, period_x: int, period_y: int, salt: int) -> float:
	var ix := int(floorf(x))
	var iy := int(floorf(y))
	var fx := x - float(ix)
	var fy := y - float(iy)
	var ux := fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0)
	var uy := fy * fy * fy * (fy * (fy * 6.0 - 15.0) + 10.0)
	var x0 := ((ix % period_x) + period_x) % period_x
	var x1 := (x0 + 1) % period_x
	var y0 := ((iy % period_y) + period_y) % period_y
	var y1 := (y0 + 1) % period_y
	var h00 := KRand.unit(KRand.hash_ints(salt, [x0, y0]))
	var h10 := KRand.unit(KRand.hash_ints(salt, [x1, y0]))
	var h01 := KRand.unit(KRand.hash_ints(salt, [x0, y1]))
	var h11 := KRand.unit(KRand.hash_ints(salt, [x1, y1]))
	return lerpf(lerpf(h00, h10, ux), lerpf(h01, h11, ux), uy)


static func _form_height(form: String, p_u: float, p_v: float) -> float:
	var u := fposmod(p_u, 1.0)
	var v := fposmod(p_v, 1.0)
	var pores := 0.06 * _c2_noise(u * 24.0, v * 24.0, 24, 24, 901) + 0.03 * _c2_noise(u * 48.0, v * 48.0, 48, 48, 902)
	match form:
		"pod":
			return 0.55 * cos(u * TAU * 10.0) * sin(clampf(v, 0.0, 1.0) * PI) + 0.14 * _c2_noise(u * 10.0, v * 16.0, 10, 16, 911) + pores * 1.6
		"lantern":
			var rib := pow(absf(cos(u * PI * 5.0)), 6.0) * 0.48
			var vein1 := absf(sin((u * 15.0 + v * 6.0) * PI))
			var vein2 := absf(sin((u * 15.0 - v * 7.0) * PI))
			var net := (1.0 - smoothstep(0.0, 0.18, minf(vein1, vein2))) * 0.22
			return rib + net + pores * 0.8
		"bunch":
			# Spherical berry dome grid + strawberry-tree warty tubercles
			var gx := u * 4.0
			var gy := v * 5.0 + 0.5 * floorf(gx)
			var dx := (gx - floorf(gx)) - 0.5
			var dy := (gy - floorf(gy)) - 0.5
			var dome := sqrt(maxf(0.0, 0.30 - (dx * dx + dy * dy))) * 1.15
			var warts := 0.14 * _c2_noise(u * 32.0, v * 32.0, 32, 32, 923)
			return dome + warts
		"drupe":
			var suture := -0.22 * exp(-pow((u - 0.5) * 10.0, 2.0))
			return suture + pores * 1.2
		"catkin":
			var gx2 := u * 3.0
			var gy2 := v * 9.0 + 0.5 * floorf(gx2)
			var dx2 := (gx2 - floorf(gx2)) - 0.5
			var dy2 := (gy2 - floorf(gy2)) - 0.5
			var bract := (1.0 - clampf(absf(dx2) * 1.6 + absf(dy2) * 1.4, 0.0, 1.0)) * 0.55
			var striae := 0.08 * sin((dx2 * 18.0 + dy2 * 8.0) * PI)
			return bract + striae
		"hand":
			return 0.42 * absf(cos(u * PI * 5.0)) + pores * 0.7
		"cone":
			# Overlapping diamond parastichy scales with raised central umbos
			var su := u * 7.0
			var sv := v * 7.0
			var d1 := fposmod(su + sv, 1.0) - 0.5
			var d2 := fposmod(su - sv, 1.0) - 0.5
			var scale_h := (0.5 - maxf(absf(d1), absf(d2))) * 1.25
			var umbo := exp(-(d1 * d1 + d2 * d2) * 28.0) * 0.26
			return scale_h + umbo + pores * 0.6
	return pores


static func normal_image(form: String) -> Image:
	var fk := form if FORMS.has(form) else "pod"
	if _norm_img_cache.has(fk):
		return _norm_img_cache[fk]
	var sz := 128
	var data := PackedByteArray()
	data.resize(sz * sz * 3)
	var du := 1.0 / float(sz)
	var strength := 2.4
	for y in sz:
		var v := (float(y) + 0.5) / float(sz)
		for x in sz:
			var u := (float(x) + 0.5) / float(sz)
			var hx0 := _form_height(fk, u - du, v)
			var hx1 := _form_height(fk, u + du, v)
			var hy0 := _form_height(fk, u, v - du)
			var hy1 := _form_height(fk, u, v + du)
			var n := Vector3(-(hx1 - hx0) * strength, -(hy1 - hy0) * strength, 1.0).normalized()
			var o := (y * sz + x) * 3
			data[o] = clampi(int(roundf((n.x * 0.5 + 0.5) * 255.0)), 0, 255)
			data[o + 1] = clampi(int(roundf((n.y * 0.5 + 0.5) * 255.0)), 0, 255)
			data[o + 2] = clampi(int(roundf((n.z * 0.5 + 0.5) * 255.0)), 0, 255)
	var img := Image.create_from_data(sz, sz, false, Image.FORMAT_RGB8, data)
	img.generate_mipmaps()
	_norm_img_cache[fk] = img
	return img


static func normal_tex(form: String) -> Texture2D:
	var fk := form if FORMS.has(form) else "pod"
	if _norm_cache.has(fk):
		return _norm_cache[fk]
	var tex := ImageTexture.create_from_image(normal_image(fk))
	_norm_cache[fk] = tex
	return tex


## Creates a `kfruit.gdshader` ShaderMaterial configured for `spec` (`form`, `gloss`, `bloom`, `ripen_amount`,
## `thin_skin`, `where`, etc.) and optional overrides (`dist_range`, `normal_depth`, `follow_tree`, `tree_wind_power`).
static func material(spec: Dictionary, over: Dictionary = {}) -> ShaderMaterial:
	var form := str(spec.get("form", "pod"))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var is_mid := bool(over.get("mid_lod", false))
	var tex_set := str(spec.get("tex_set", "fruit.husk.papery" if form == "lantern" else ""))
	var lib_alb: Texture2D = KProcMesh.tex(tex_set, "albedo") if tex_set != "" else null
	var lib_nrm: Texture2D = KProcMesh.tex(tex_set, "normal") if tex_set != "" else null
	if lib_alb != null:
		m.set_shader_parameter("albedo_tex", lib_alb)
		m.set_shader_parameter("has_albedo", true)
		m.set_shader_parameter("has_tex", true)
		m.set_shader_parameter("albedo_mean", PAPERY_MEAN)
		m.set_shader_parameter("albedo_tile", Vector2(2.0, 1.5))
	var nt := normal_tex(form)
	if form == "lantern" and lib_nrm != null:
		if is_mid:
			# Mid LOD lantern blends macro 5-rib procedural normal map with fine papery vascular venation
			m.set_shader_parameter("normal_tex", nt)
			m.set_shader_parameter("has_normal", nt != null)
			m.set_shader_parameter("normal_depth", 1.15)
			m.set_shader_parameter("detail_normal_tex", lib_nrm)
			m.set_shader_parameter("has_detail_normal", true)
			m.set_shader_parameter("detail_normal_depth", 0.55)
			m.set_shader_parameter("detail_normal_tile", Vector2(2.0, 1.5))
		else:
			# Hero LOD lantern already has 3D 5-ribbed parted geometry; use papery venation normal map directly
			m.set_shader_parameter("normal_tex", lib_nrm)
			m.set_shader_parameter("has_normal", true)
			m.set_shader_parameter("normal_tile", Vector2(2.0, 1.5))
			m.set_shader_parameter("normal_depth", 0.88)
	else:
		if nt != null:
			m.set_shader_parameter("normal_tex", nt)
			m.set_shader_parameter("has_normal", true)
		m.set_shader_parameter("normal_depth", 1.25 if is_mid else 0.42)
	m.set_shader_parameter("skin_gloss", float(spec.get("gloss", 0.16 if form == "lantern" else (0.55 if form in ["bunch", "drupe"] else 0.38))))
	m.set_shader_parameter("bloom_strength", float(spec.get("bloom", 0.48 if form == "drupe" else 0.0)))
	m.set_shader_parameter("ripen_amount", float(spec.get("ripen_amount", 0.20 if form == "lantern" else (0.82 if form == "bunch" else 0.42))))
	m.set_shader_parameter("ripen_tree_spread", float(spec.get("ripen_tree_spread", 0.12 if form == "lantern" else 0.26)))
	m.set_shader_parameter("backlight_exposure", float(spec.get("backlight", 1.85 if form == "lantern" else 1.25)))
	m.set_shader_parameter("lantern_core_k", 0.72 if form == "lantern" else 0.0)
	var cauli := str(spec.get("where", "")) == "bole" or bool(spec.get("cauliflory", false))
	# Cauliflorous pods on stiff short trunk cushions barely tremble; long catkins and lanterns swing freely!
	var p_amp := 0.022 if cauli else (0.115 if form in ["lantern", "catkin"] else 0.075)
	var p_freq := 3.1 if cauli else (1.55 if form == "catkin" else 2.15)
	m.set_shader_parameter("pendulum_amp", float(spec.get("pendulum_amp", p_amp)))
	m.set_shader_parameter("pendulum_freq", float(spec.get("pendulum_freq", p_freq)))
	if spec.has("unripe_hex"):
		var uc := Color.hex((int(spec["unripe_hex"]) << 8) | 0xff)
		m.set_shader_parameter("unripe_color", Vector3(uc.r, uc.g, uc.b))
	for k: String in over.keys():
		if k == "mid_lod":
			continue
		m.set_shader_parameter(k, over[k])
	return m


# ---------------------------------------------------------------------------------------------------------------------
# BIOME KIT ITEM UPGRADE ON IMPORT (biome_import.gd & world_import.gd, Stage 2, 2026-12-20)
# Maps untextured solid/vertex-coloured fruit & hanging-pod items across all biome kits to their biomes/FRUIT.md catalog
# pieces and parametric KFruit forms, preserving each kit's per-instance colours, exact attachment pivots, and AABB sizes.

const KIT_FRUIT_ITEMS := {
	# Crater Drylands (biomes/crater-drylands)
	"craterdry:seed": {"catalog": "generic_fruit_fireseed"},
	"craterdry:pinecone": {"catalog": "generic_fruit_parasol_pine"},
	"craterdry:fruit": {"catalog": "generic_fruit_yucca"},
	"crater-drylands:seed": {"catalog": "generic_fruit_fireseed"},
	"crater-drylands:pinecone": {"catalog": "generic_fruit_parasol_pine"},
	"crater-drylands:fruit": {"catalog": "generic_fruit_yucca"},
	# Eastern Abyss (biomes/eastabyss)
	"eastabyss:pod": {"catalog": "generic_fruit_scalefruit", "pendulum_amp": 0.03},
	# Eastern Badlands (biomes/ebadlands)
	"ebadlands:grapes": {"catalog": "generic_fruit_canyon_grape"},
	"ebadlands:podhead": {"catalog": "generic_fruit_stiltpod", "pendulum_amp": 0.02},
	"ebadlands:fruit": {"catalog": "generic_fruit_mast", "drupes": 1, "pendulum_amp": 0.015},
	# Hyperjungle (biomes/hyperjungle)
	"hyperjungle:pod": {"catalog": "generic_fruit_gatepod"},
	"hyperjungle:capsule": {"catalog": "generic_fruit_mahogany_nut"},
	"hyperjungle:pandankeys": {"catalog": "generic_fruit_pandan_keys"},
	"hyperjungle:figs": {"catalog": "generic_fruit_stack_fig"},
	"hyperjungle:palmfruit": {"catalog": "generic_fruit_salt_cone"},
	# North-eastern Canyons (biomes/necanyons)
	"necanyons:fig": {"catalog": "generic_fruit_stack_fig", "drupes": 1},
	"necanyons:plum": {"catalog": "generic_fruit_ember_plum", "drupes": 1},
	# North-west Bay & Lowlands (biomes/nwbay, biomes/nwlowlands)
	"nwbay:pod": {"catalog": "generic_fruit_avenue_baobab"},
	"nwbay:fig": {"catalog": "generic_fruit_cliff_fig", "drupes": 1},
	"nwlowlands:lantern": {"catalog": "generic_fruit_lantern_pod"},
	# Northern Highlands (biomes/nhighlands)
	"nhighlands:lantern": {"catalog": "generic_fruit_lantern_pod"},
	"nhighlands:bulb": {"catalog": "generic_fruit_lantern_pod"},
	"nhighlands:berry": {"catalog": "generic_fruit_rowan"},
	"nhighlands:mast": {"catalog": "generic_fruit_mast", "drupes": 1},
	# Rift (biomes/rift)
	"rift:pod": {"catalog": "generic_fruit_lantern_fruit"},
	"rift:ball": {"catalog": "generic_fruit_ballmelon", "pendulum_amp": 0.01},
	# South-eastern Desert (biomes/sedesert)
	"sedesert:fruit": {"catalog": "generic_fruit_tuna", "drupes": 1, "pendulum_amp": 0.01},
	"sedesert:lantern": {"catalog": "generic_fruit_lantern_fruit"},
	# South-west Bay & Lowlands (biomes/swbay, biomes/swlowlands)
	"swbay:pod": {"catalog": "generic_fruit_gatepod"},
	"swlowlands:pod": {"catalog": "generic_fruit_rattlepod"},
	"swlowlands:fig": {"catalog": "generic_fruit_pillar_fig", "drupes": 1},
	# The Throne (biomes/throne)
	"throne:coconut": {"catalog": "generic_fruit_coconut", "pendulum_amp": 0.015},
	"throne:scalecone": {"catalog": "generic_fruit_salt_cone"},
	# Xanadu (biomes/xanadu)
	"xanadu:pod": {"catalog": "generic_fruit_cacao"},
	"xanadu:ball": {"catalog": "generic_fruit_arbutus", "form": "drupe", "drupes": 1},
	"xanadu:whorlolive": {"catalog": "generic_fruit_whorl_olive", "drupes": 1},
	"xanadu:pitayafruit": {"catalog": "generic_fruit_pitaya", "pendulum_amp": 0.01},
	"xanadu:lotuspod": {"catalog": "generic_fruit_lotus_seed", "pendulum_amp": 0.015},
	# Oidong Valley (biomes/oidong)
	"oidong:ball": {"catalog": "generic_fruit_cherry", "drupes": 1},
	"oidong:lotuspod": {"catalog": "generic_fruit_lotus_seed", "pendulum_amp": 0.015},
	"oidong:giantpod": {"catalog": "generic_fruit_lotus_seed", "pendulum_amp": 0.015},
	# Sibling biome-testbed kits with untextured solid fruit/pods
	"geyser:fruit": {"catalog": "generic_fruit_pandan_keys"},
	"kguilin:pomelo": {"catalog": "generic_fruit_avenue_baobab", "form": "drupe", "drupes": 1},
	"kguilin:lotuspod": {"catalog": "generic_fruit_lotus_seed", "pendulum_amp": 0.015},
	"labyrinth:melon": {"catalog": "generic_fruit_ballmelon", "pendulum_amp": 0.01},
	"nsemiarid:fruit": {"catalog": "generic_fruit_ember_plum", "drupes": 1},
	"nwouterwall:berry": {"catalog": "generic_fruit_rowan"},
	"riftrim:fruit": {"catalog": "generic_fruit_arbutus", "drupes": 1},
	"ringisles:fruit": {"catalog": "generic_fruit_coconut", "form": "drupe", "drupes": 1},
	"savannarim:borassusfruit": {"catalog": "generic_fruit_coconut", "form": "drupe", "drupes": 1},
	"shigh:fruit": {"catalog": "generic_fruit_rowan", "form": "drupe", "drupes": 1},
	"shigh:scone": {"catalog": "generic_fruit_parasol_pine"},
	"swhighlands:parasol": {"catalog": "generic_fruit_parasol_pine"},
}


static func kit_fruit_enabled() -> bool:
	return OS.get_environment("KRATOR_KIT_FRUIT").strip_edges() != "0"


## Resolves `(kit, name, label, mat_rec)` to a `KFruit` upgrade spec, or `{}` if the item is not a 3D kit fruit
## (2D alpha-cutout leaf/ribbon cards with `alphaTest > 0` or `alphaToCoverage` are never touched).
static func resolve_kit_item(kit: String, name: String, label: String, mat_rec: Dictionary = {}) -> Dictionary:
	if not kit_fruit_enabled():
		return {}
	var at_v = mat_rec.get("alphaTest", 0.0)
	if ((at_v is float or at_v is int) and float(at_v) > 0.001) or bool(mat_rec.get("alphaToCoverage", false)):
		return {}
	var kind := str(mat_rec.get("kind", "plain"))
	if kind in ["anim", "anim-phase", "far", "irid", "gloss"]:
		return {}
	var kt := kit.strip_edges().to_lower()
	var nm := name.strip_edges()
	var lb := label.strip_edges().to_lower()
	var entry: Dictionary = {}
	var full_k := "%s:%s" % [kt, nm]
	if KIT_FRUIT_ITEMS.has(full_k):
		entry = KIT_FRUIT_ITEMS[full_k]
	elif kt == "nwouterwall" and nm == "cone" and lb.begins_with("fruit:"):
		entry = {"catalog": "generic_fruit_pinyon"}
	elif kt == "":
		# Older exports before `kit` was populated on item records (e.g. biome-testbed/nwbay/*)
		if nm == "pod" and lb.contains("baobab"):
			entry = {"catalog": "generic_fruit_avenue_baobab"}
		elif nm == "fig" and lb.contains("fig"):
			entry = {"catalog": "generic_fruit_cliff_fig", "drupes": 1}
	if entry.is_empty():
		return {}
	var cat_key := str(entry.get("catalog", ""))
	var base: Dictionary = (CATALOG_FRUITS.get(cat_key, {}) as Dictionary).duplicate(true)
	for k: String in entry.keys():
		base[k] = entry[k]
	base["catalog"] = cat_key
	base["kit_key"] = full_k if kt != "" else (":" + nm)
	return base


## Fits a `Buf` (built hanging from `(0, 0, 0)` downwards) into `target_aabb`, setting `CUSTOM0.xyz = attach_pivot`
## and integer-packing per-vertex AO into `floor(CUSTOM0.w) = floor(ao * 250.0)` so MultiMesh `INSTANCE_COLOR.a` (`c2.r`)
## cannot overwrite crevice AO.
static func _fit_buf_to_aabb(src: Buf, target_aabb: AABB, attach_pivot: Vector3, top_hung: bool) -> Buf:
	var out := Buf.new()
	if src.v.is_empty():
		return out
	var bmin := src.v[0]
	var bmax := src.v[0]
	for p: Vector3 in src.v:
		bmin = bmin.min(p)
		bmax = bmax.max(p)
	var src_h := maxf(1e-4, bmax.y - bmin.y)
	var src_rxz := 1e-4
	for p2: Vector3 in src.v:
		src_rxz = maxf(src_rxz, Vector2(p2.x, p2.z).length())
	var dst_h := maxf(1e-3, target_aabb.size.y)
	var dst_rxz := maxf(1e-3, 0.5 * maxf(target_aabb.size.x, target_aabb.size.z))
	var sy := dst_h / src_h
	var sxz := dst_rxz / src_rxz
	var dst_cx := target_aabb.position.x + target_aabb.size.x * 0.5
	var dst_cz := target_aabb.position.z + target_aabb.size.z * 0.5
	# Top-hung items keep `y = 0` (`bmax.y`) pinned to `attach_pivot.y`; centered items match `target_aabb` vertically.
	var top_y := attach_pivot.y if top_hung else target_aabb.end.y
	var n_sc := Vector3(1.0 / maxf(sxz, 1e-4), 1.0 / maxf(sy, 1e-4), 1.0 / maxf(sxz, 1e-4))
	var t_sc := Vector3(sxz, sy, sxz)
	for i in src.v.size():
		var p := src.v[i]
		var np := Vector3(dst_cx + p.x * sxz, top_y - (bmax.y - p.y) * sy, dst_cz + p.z * sxz)
		var nn := (src.n[i] * n_sc).normalized()
		var ot := Vector3(src.t[i * 4], src.t[i * 4 + 1], src.t[i * 4 + 2])
		var td := (ot * t_sc).normalized()
		out.v.append(np)
		out.n.append(nn)
		out.t.append_array([td.x, td.y, td.z, src.t[i * 4 + 3]])
		out.uv.append(src.uv[i])
		out.uv2.append(src.uv2[i])
		var vc := src.c[i]
		out.c.append(Color(vc.r, vc.g, vc.b, 1.0))
		var phase := fposmod(src.cust[i * 4 + 3], 1.0) * 0.98
		var packed_w := floorf(clampf(vc.a, 0.15, 1.0) * 250.0) + phase
		out.cust.append_array([attach_pivot.x, attach_pivot.y, attach_pivot.z, packed_w])
	out.idx = src.idx.duplicate()
	return out


## Builds an upgraded `ArrayMesh` for a biome kit fruit item fitted to `src_mesh`'s local AABB & attachment convention,
## packing Hero (`150..400` tris) as the base surface and Mid (`20..96` tris) into Godot 4's hardware `lods` index table!
static func build_kit_item_mesh(spec: Dictionary, src_mesh: Mesh, seed: int = 1) -> ArrayMesh:
	var aabb := src_mesh.get_aabb() if (src_mesh != null and src_mesh.get_surface_count() > 0) else AABB(Vector3(-0.15, -1.0, -0.15), Vector3(0.30, 1.0, 0.30))
	if aabb.size.length_squared() < 1e-8:
		aabb = AABB(Vector3(-0.15, -1.0, -0.15), Vector3(0.30, 1.0, 0.30))
	var top_hung := (aabb.end.y <= 0.18 * aabb.size.y) and (aabb.position.y < -0.25 * aabb.size.y)
	var pivot := Vector3(0.0, 0.0 if absf(aabb.end.y) < 0.08 * aabb.size.y else aabb.end.y, 0.0) if top_hung else Vector3(
		aabb.position.x + aabb.size.x * 0.5, aabb.end.y, aabb.position.z + aabb.size.z * 0.5)

	var form := str(spec.get("form", "pod"))
	var fp := spec.duplicate()
	fp["colour"] = Color.WHITE
	fp["cauliflory"] = false
	fp["start_dir"] = Vector3(0.06, -0.998, 0.0)
	if not top_hung:
		# Centered balls/drupes/cones fit a compact calyx + short pedicel inside the upper cap of `src_mesh`'s AABB
		fp["stalk_len"] = float(fp.get("length", 0.10)) * 0.18

	var hero_raw := build_form_buf(form, fp, 0, seed)
	var mid_raw := build_form_buf(form, fp, 1, seed)
	var hero_b := _fit_buf_to_aabb(hero_raw, aabb, pivot, top_hung)
	var mid_b := _fit_buf_to_aabb(mid_raw, aabb, pivot, top_hung)

	var hero_nv := hero_b.v.size()
	var hero_tris := hero_b.tris()
	var mid_tris := mid_b.tris()

	# Combine Hero and Mid vertex streams into one surface with hardware index-buffer LOD switching (`lods` dict)
	var comb_v := hero_b.v.duplicate()
	comb_v.append_array(mid_b.v)
	var comb_n := hero_b.n.duplicate()
	comb_n.append_array(mid_b.n)
	var comb_t := hero_b.t.duplicate()
	comb_t.append_array(mid_b.t)
	var comb_uv := hero_b.uv.duplicate()
	comb_uv.append_array(mid_b.uv)
	var comb_uv2 := hero_b.uv2.duplicate()
	comb_uv2.append_array(mid_b.uv2)
	var comb_c := hero_b.c.duplicate()
	comb_c.append_array(mid_b.c)
	var comb_cu := hero_b.cust.duplicate()
	comb_cu.append_array(mid_b.cust)

	var mid_idx := PackedInt32Array()
	mid_idx.resize(mid_b.idx.size())
	for i in mid_b.idx.size():
		mid_idx[i] = mid_b.idx[i] + hero_nv

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = comb_v
	arr[Mesh.ARRAY_NORMAL] = comb_n
	arr[Mesh.ARRAY_TANGENT] = comb_t
	arr[Mesh.ARRAY_TEX_UV] = comb_uv
	arr[Mesh.ARRAY_TEX_UV2] = comb_uv2
	arr[Mesh.ARRAY_COLOR] = comb_c
	arr[Mesh.ARRAY_CUSTOM0] = comb_cu
	arr[Mesh.ARRAY_INDEX] = hero_b.idx

	var lod_edge := maxf(0.02, 0.12 * aabb.get_longest_axis_size())
	var lods := {lod_edge: mid_idx} if not mid_idx.is_empty() else {}
	var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], lods, flags)
	am.set_meta("kfruit", {
		"form": form,
		"catalog": str(spec.get("catalog", "")),
		"kit_key": str(spec.get("kit_key", "")),
		"top_hung": top_hung,
		"hero_tris": hero_tris,
		"mid_tris": mid_tris,
		"pivot": pivot,
	})
	return am


## Creates a `kfruit.gdshader` ShaderMaterial for an imported biome-kit `MultiMeshInstance3D` item, preserving the
## kit's material colour, per-instance linear colours, and `nhighlands` bioluminescent night glow (`kind == "hang"`).
static func kit_item_material(spec: Dictionary, mat_rec: Dictionary = {}) -> ShaderMaterial:
	var over := {
		"instanced_item": true,
		"follow_tree": false,
		# Subtle ripening spread around each instance's authored colour so non-green kit hues stay faithful
		"ripen_amount": float(spec.get("kit_ripen", 0.14)),
		"ripen_tree_spread": 0.18,
	}
	if mat_rec.get("colour") != null:
		var mc := KData.colour(mat_rec["colour"], false)
		over["material_colour"] = Vector3(mc.r, mc.g, mc.b)
	if str(mat_rec.get("kind", "")) == "hang":
		var opts: Dictionary = mat_rec["options"] if mat_rec.get("options") is Dictionary else {}
		var nk: Array = opts.get("night", [0.0, 1.0])
		over["night_k"] = Vector2(float(nk[0]), float(nk[1]))
		if mat_rec.get("emissive") != null:
			var em := KData.colour(mat_rec["emissive"], false)
			over["emissive"] = Vector3(em.r, em.g, em.b)
		if opts.get("swayA") != null:
			over["pendulum_amp"] = clampf(float(opts["swayA"]) * 1.4, 0.02, 0.18)
	var sm := material(spec, over)
	sm.set_meta("kfruit", {"form": str(spec.get("form", "")), "catalog": str(spec.get("catalog", ""))})
	return sm
