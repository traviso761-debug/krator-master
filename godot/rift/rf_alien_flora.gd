extends RefCounted
## RIFT ALIEN HYPERJUNGLE FLOOR & TEMPERATE CLOUD-ISLAND 5-STAGE FLORA (`godot/rift/rf_alien_flora.gd`).
## Synthesises two sharply contrasting, barometrically isolated Rift botanical guilds (`biomes/rift/PLAN-STATIONS.md`
## §3–§4, `biomes/rift/NOTES.md`, `kits/fauna/krator-fauna-wild.js` L976) onto 1K PBR Material Library textures:
##
## GUILD A — STEAMY ABYSSAL HYPERJUNGLE & GRABEN FLOOR (1.9–2.3 atm, +28..+35 °C; `jungle`, `floor`, `savannah`):
##   1. `lacecap_pagoda`       (Colossal Bioluminescent Lace-Cap Spore-Pagoda Megafungus — buttressed fluted mycelial
##                              stipe, 1–4 tiered `organic.fungus.bracket` parasols, glowing cyan-emerald radial gill
##                              lattices, and trailing bioluminescent `card.vine.hanging.8` spore-veils up to 24 m)
##   2. `abyssal_frill_column` (Iridescent 12-Ribbed Frill-Column & Fractal-Fin Xeno-Tree — `bark.lepido` +
##                              `organic.pleat.skin` teal-to-violet iridescent column, spiral whorls of 1024px
##                              `card.frond.fractal` fin-sails, fizzing magenta frillpods, and glowing summit bud)
##   3. `maw_trumpet_colony`   (Feral Carnivorous Maw-Trumpet Pitcher Tree — `B[34]`, muscular oxblood-violet ribbed
##                              funnel-jaws ringed by 3D inward-hooked ivory saw-teeth, claw-spurs & glowing lure throat)
##   4. `reef_chimney_coral`   (Abyssal Reef-Tube, Barbed Thornwhip & Anemone Brine-Chimney — `organic.tube.waxy`
##                              organ-pipes, writhing black-crimson `B[35]` thornwhip stalks & `card.reef` anemone crowns)
##   + Multi-phase floor & savanna clusters:
##     - `rf_thornwhip_aroid`  (Barbed black-crimson Thornwhips + magenta-veined `card.leaf.redvein` xeno-aroids)
##     - `rf_slime_spore_mat`  (Bioluminescent cyan/chartreuse spore-puffs, `card.leaf.wave` rosettes & coral fans)
##     - `rf_blade_pear`       (Feral armored `B[36]` Blade-Pear pads bristling with hooked spines on dry savanna tors)
##
## GUILD B — TEMPERATE CLOUD-FOREST SKY-ISLAND & HORST PLATEAU (1.21–1.65 atm, +12..+22 °C; `highland`, `plateau`):
##   5. `mantle_hood_palm`     (Sky-Island Hooded Mantle-Palm — Family 1 `mantlepalm`, silver-ringed dichotomous
##                              `bark.palm` trunk with mossy bolsters, downward-drooping sage-green furred pleated hoods
##                              sheltering teal undersides & golden bell-dates, streaming fine fog-threads)
##   6. `glass_comb_frill`     (Translucent Fog-Combing Glass-Frill — Family 2 `combfrill`, leaning grey-teal column
##                              with horizontal whorls of backlit celadon-glass fog-comb fins & `card.beard` fog-thread)
##   7. `cloud_beard_lantern`  (Gnarled Horst Cloud-Beard & Glowing Lantern-Pod Elder — twisted `bark.juniper` /
##                              `wood.silver` boughs cushioned in `surface.cushion` moss & `card.epiphyte.garden`,
##                              `card.broadleaf.cloud` mist canopy, 3D `card.beard` curtains & warm glowing lantern pods)
##   8. `horst_table_pine`     (Wind-Flagged Silver/Copper Table-Pine — Family 4 `tablepine` / `copper_pine`, leaning
##                              horst-rim trunk with flat silver-waxed `card.pine` / `card.spruce` cloud-table tiers)
##   + Multi-phase sky-island clusters:
##     - `rf_crown_barrel`     (Family 3 `crownbarrel` violet-black silver-furred cushion domes with pink rim blooms +
##                              `nightrosette` red-veined frost rosettes on windswept sky-island crests & scarp rims)
##     - `rf_cloud_mist_fern`  (Cool dew-silvered `card.treefern` / `card.fern`, mossy nurse-logs & highland blooms)
##
## Every architectural species (`TREE_SPECIES`) is built across all 5 growth stages (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) with true stage-dependent branching, cap/fin tiering, moss/veil drapery, and bioluminescence.

const KRand := preload("res://tests/rand/krand.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const FLOOR_TREE_SPECIES := [
	"lacecap_pagoda",
	"abyssal_frill_column",
	"maw_trumpet_colony",
	"reef_chimney_coral",
]
const CLOUD_TREE_SPECIES := [
	"mantle_hood_palm",
	"glass_comb_frill",
	"cloud_beard_lantern",
	"horst_table_pine",
]
const TREE_SPECIES := [
	"lacecap_pagoda",
	"abyssal_frill_column",
	"maw_trumpet_colony",
	"reef_chimney_coral",
	"mantle_hood_palm",
	"glass_comb_frill",
	"cloud_beard_lantern",
	"horst_table_pine",
]
const UG_SPECIES := [
	"rf_thornwhip_aroid",
	"rf_slime_spore_mat",
	"rf_blade_pear",
	"rf_crown_barrel",
	"rf_cloud_mist_fern",
]

# Exact atlas cell rects from `biomes/rift/materials.json`
const FRILL_CELL := Rect2(0.34, 0.18, 0.32, 0.64)
const ANEMONE_CELL := Rect2(0.3333, 0.0, 0.3334, 0.3333)
const CANDLE_CELL := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const BEARD_CELL := Rect2(0.34, 0.34, 0.32, 0.32)
const HANG8_CELL := Rect2(0.22, 0.003, 0.558, 0.955)
const PALM_FAN_CELL := Rect2(0.34, 0.34, 0.32, 0.32)
const TREEFERN_CELL := Rect2(0.024, 0.112, 0.954, 0.881)
const FERN_CELL := Rect2(0.089, 0.046, 0.822, 0.949)
const FULL_SHEET := Rect2(0.02, 0.02, 0.96, 0.96)
const HIGHLAND_CELLS := [
	Rect2(0.01, 0.01, 0.31, 0.31),
	Rect2(0.34, 0.01, 0.31, 0.31),
	Rect2(0.68, 0.68, 0.31, 0.31),
]


# ==============================================================================
# 1. LOW-LEVEL 3D GEOMETRY & ORGANIC SURFACE BUILDERS
# ==============================================================================

static var _as_was := OS.get_cmdline_user_args().has("--no-rift-glow")      # the caps and the coarse lantern tree as before 2026-12-25 too


static func _new_buf() -> Dictionary:
	return {
		"v": PackedVector3Array(),
		"n": PackedVector3Array(),
		"uv": PackedVector2Array(),
		"uv2": PackedVector2Array(),
		"c": PackedColorArray(),
		"idx": PackedInt32Array(),
		"caps": [],            # the parasol caps' grids in it: [their first index, past their last, first vertex, columns, rows] (_thin_caps)
	}


static func _tri(B: Dictionary, i0: int, i1: int, i2: int, n_out: Vector3) -> void:
	var V: PackedVector3Array = B["v"]
	var idx: PackedInt32Array = B["idx"]
	if (V[i2] - V[i0]).cross(V[i1] - V[i0]).dot(n_out) >= 0.0:
		idx.append(i0); idx.append(i1); idx.append(i2)
	else:
		idx.append(i0); idx.append(i2); idx.append(i1)


static func _commit_mesh(B: Dictionary, use_uv2: bool) -> ArrayMesh:
	var V: PackedVector3Array = B["v"]
	if V.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	if use_uv2:
		arr[Mesh.ARRAY_TEX_UV2] = B["uv2"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var out := KratorCook.cook_mesh(m)
	if _as_was or (B.get("caps", []) as Array).is_empty():
		return out
	var capped := ArrayMesh.new()
	capped.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _thin_caps(B))
	capped.shadow_mesh = out.shadow_mesh
	return capped


## A CAP AND ITS LINING THIN OUT ALIKE (2026-12-25). The cook thins every mesh by itself, and from some 300 m off a glowing lining came out on
## top of its cap: seen from above at 575 m, a hood palm showed 37 times the light its full mesh does. The two are grids of the same rows and
## columns, so both keep every second one of them, and the lining stays under the cap from any distance. Returns the mesh's one coarse level,
## by how far the points left out stand off it (m)
static func _thin_caps(B: Dictionary) -> Dictionary:
	var V: PackedVector3Array = B["v"]
	var idx: PackedInt32Array = B["idx"]
	var thin := {"v": V, "idx": PackedInt32Array()}
	var kept: PackedInt32Array = thin["idx"]         # (the same array, not a copy: a cast would make one)
	var off := 0.0
	var at := 0
	for c_v: Variant in (B["caps"] as Array):
		var c: Array = c_v
		kept.append_array(idx.slice(at, int(c[0])))
		at = int(c[1])
		var nu := int(c[3])
		var rows: Array[int] = [0]                       # the top, and from the rim up every second row
		for j in range(int(c[4]) % 2, int(c[4]) + 1, 2):
			if j > 0:
				rows.append(j)
		var n_of := func(i: int) -> Vector3: return (B["n"] as PackedVector3Array)[i]
		for r in range(rows.size() - 1):
			var a := int(c[2]) + rows[r] * (nu + 1)
			var b := int(c[2]) + rows[r + 1] * (nu + 1)
			for i in range(0, nu, 2):
				var w := mini(2, nu - i)                 # (one column at the end of an odd count)
				var n: Vector3 = ((n_of.call(a + i) as Vector3) + (n_of.call(b + i + w) as Vector3)).normalized()
				_tri(thin, a + i, a + i + w, b + i + w, n)
				_tri(thin, a + i, b + i + w, b + i, n)
				if w == 2:
					off = maxf(off, V[b + i + 1].distance_to((V[b + i] + V[b + i + 2]) * 0.5))
				if rows[r + 1] - rows[r] == 2:
					off = maxf(off, V[a + i + nu + 1].distance_to((V[a + i] + V[b + i]) * 0.5))
	kept.append_array(idx.slice(at))
	return {off: kept}


static func _pack_parts(pairs: Array) -> Array:
	var out: Array = []
	for p_v: Variant in pairs:
		var p: Array = p_v
		var m := p[0] as ArrayMesh
		if m != null:
			out.append({"mesh": m, "rf_mat": str(p[1]), "use_colors": false})
	return out


static func _ortho_frame(dir: Vector3) -> Array:
	var d := dir.normalized()
	var ref := Vector3.RIGHT if absf(d.x) < 0.82 else Vector3.BACK
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	return [e1, e2, d]


static func _add_tube(B: Dictionary, pts: Array, rads: Array, cols: Array, segs: int,
		uv_u_rep: float, uv_v_per_m: float, stiff0: float, stiff1: float, phase: float,
		flute_n := 0, flute_amp := 0.0, cap_tip := true) -> void:
	var n_rings := pts.size()
	if n_rings < 2:
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var e1 := Vector3.RIGHT
	var e2 := Vector3.BACK
	var arc := 0.0
	for r in n_rings:
		var p: Vector3 = pts[r]
		if r > 0:
			arc += p.distance_to(pts[r - 1] as Vector3)
		var tan_v: Vector3
		if r == 0:
			tan_v = ((pts[1] as Vector3) - p).normalized()
		elif r == n_rings - 1:
			tan_v = (p - (pts[r - 1] as Vector3)).normalized()
		else:
			tan_v = ((pts[r + 1] as Vector3) - (pts[r - 1] as Vector3)).normalized()
		if tan_v.length_squared() < 1e-6:
			tan_v = Vector3.UP
		if r == 0:
			var fr := _ortho_frame(tan_v)
			e1 = fr[0]
			e2 = fr[1]
		else:
			e1 = (e1 - tan_v * tan_v.dot(e1))
			e1 = (_ortho_frame(tan_v)[0] as Vector3) if e1.length_squared() < 1e-6 else e1.normalized()
			e2 = tan_v.cross(e1).normalized()
		var t := float(r) / float(maxi(1, n_rings - 1))
		var rad := float(rads[r])
		var col: Color = cols[r]
		var stiff := lerpf(stiff0, stiff1, t * t)
		for s in (segs + 1):
			var u := float(s) / float(segs)
			var a := u * TAU
			var ca := cos(a)
			var sa := sin(a)
			var fl := 1.0 + (flute_amp * cos(a * float(flute_n)) if flute_n > 0 else 0.0)
			var dir := (e1 * ca + e2 * sa).normalized()
			V.append(p + dir * (rad * fl))
			N.append(dir)
			UV0.append(Vector2(u * uv_u_rep, arc * uv_v_per_m))
			UV2.append(Vector2(stiff, phase))
			C.append(col)
	var stride := segs + 1
	for r in (n_rings - 1):
		var r0 := base + r * stride
		var r1 := base + (r + 1) * stride
		for s in segs:
			var i00 := r0 + s
			var i10 := r0 + s + 1
			var i01 := r1 + s
			var i11 := r1 + s + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			_tri(B, i00, i10, i11, n_avg)
			_tri(B, i00, i11, i01, n_avg)
	if cap_tip and float(rads[n_rings - 1]) > 0.006:
		var tip_p: Vector3 = pts[n_rings - 1]
		var tip_dir := (tip_p - (pts[n_rings - 2] as Vector3)).normalized()
		var c_idx := V.size()
		V.append(tip_p + tip_dir * (float(rads[n_rings - 1]) * 0.35))
		N.append(tip_dir)
		UV0.append(Vector2(0.5, arc * uv_v_per_m))
		UV2.append(Vector2(stiff1, phase))
		C.append(cols[n_rings - 1])
		var rl := base + (n_rings - 1) * stride
		for s in segs:
			_tri(B, c_idx, rl + s, rl + s + 1, tip_dir)


static func _add_ellipsoid(B: Dictionary, ctr: Vector3, rad: Vector3, col_top: Color, col_bot: Color,
		nu := 12, nv := 8, stiff := 0.85, phase := 0.0, scallop_n := 0, scallop_amp := 0.0) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for j in range(nv + 1):
		var v := float(j) / float(nv)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var th := u * TAU
			var sc := 1.0 + (scallop_amp * cos(th * float(scallop_n)) * sp if scallop_n > 0 else 0.0)
			var dir := Vector3(sin(th) * sp, cp, cos(th) * sp)
			var p := ctr + Vector3(dir.x * rad.x * sc, dir.y * rad.y, dir.z * rad.z * sc)
			var nrm := Vector3(dir.x / maxf(0.01, rad.x), dir.y / maxf(0.01, rad.y), dir.z / maxf(0.01, rad.z)).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(u * 2.0, v * 1.5))
			UV2.append(Vector2(stiff, phase))
			C.append(col_bot.lerp(col_top, clampf(0.5 + 0.5 * cp, 0.0, 1.0)))
	var st := nu + 1
	for j in nv:
		for i in nu:
			var a := base + j * st + i
			var b := a + 1
			var c := a + st
			var d := c + 1
			var n_avg := (N[a] + N[b] + N[d] + N[c]).normalized()
			if n_avg.length_squared() < 1e-5:
				n_avg = Vector3.UP
			_tri(B, a, b, d, n_avg)
			_tri(B, a, d, c, n_avg)


## Sculpted 3D domed parasol / lace-cap / hood bell with scalloped margin AND separate glowing underside gill dome!
static func _add_parasol_cap(B_top: Dictionary, B_gill: Dictionary, ctr: Vector3, tilt_up: Vector3,
		rad_xz: float, dome_h: float, droop_rim: float, col_apex: Color, col_rim: Color,
		gill_inner: Color, gill_outer: Color, nu := 24, nr := 6, scallop_n := 12, scallop_amp := 0.08,
		stiff := 0.55, phase := 0.0) -> void:
	var fr := _ortho_frame(tilt_up)
	var ex: Vector3 = fr[0]
	var ez: Vector3 = fr[1]
	var ey: Vector3 = fr[2]

	# 1. Upper cap shell
	var V: PackedVector3Array = B_top["v"]
	var N: PackedVector3Array = B_top["n"]
	var UV0: PackedVector2Array = B_top["uv"]
	var UV2: PackedVector2Array = B_top["uv2"]
	var C: PackedColorArray = B_top["c"]
	var base := V.size()
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		var r_cur := rad_xz * sin(t * PI * 0.5)
		var y_cur := dome_h * cos(t * PI * 0.5) - droop_rim * pow(t, 2.2)
		var st_cur := lerpf(stiff, maxf(0.12, stiff - 0.34), t * t)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var a := u * TAU
			var sc := 1.0 + scallop_amp * sin(a * float(scallop_n)) * smoothstep(0.35, 1.0, t)
			var y_w := -scallop_amp * 0.25 * rad_xz * cos(a * float(scallop_n)) * smoothstep(0.55, 1.0, t)
			var radial := ex * cos(a) + ez * sin(a)
			var p := ctr + radial * (r_cur * sc) + ey * (y_cur + y_w)
			var nrm := (ey * (1.0 - 0.45 * t) + radial * (0.65 * t)).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(0.5 + 0.48 * cos(a) * t, 0.5 + 0.48 * sin(a) * t))
			UV2.append(Vector2(st_cur, phase))
			C.append(col_apex.lerp(col_rim, pow(t, 0.85)))
	var stride := nu + 1
	for j in nr:
		for i in nu:
			var i00 := base + j * stride + i
			var i10 := i00 + 1
			var i01 := i00 + stride
			var i11 := i01 + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			_tri(B_top, i00, i10, i11, n_avg)
			_tri(B_top, i00, i11, i01, n_avg)
	(B_top["caps"] as Array).append([(B_top["idx"] as PackedInt32Array).size() - nu * nr * 6, (B_top["idx"] as PackedInt32Array).size(), base, nu, nr])

	# 2. Underside bioluminescent / sheltered radial gill lattice
	var Vg: PackedVector3Array = B_gill["v"]
	var Ng: PackedVector3Array = B_gill["n"]
	var UVg: PackedVector2Array = B_gill["uv"]
	var UV2g: PackedVector2Array = B_gill["uv2"]
	var Cg: PackedColorArray = B_gill["c"]
	var gbase := Vg.size()
	var n_gill_ribs := maxi(10, scallop_n * 2)
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		var r_cur := rad_xz * (0.10 + 0.87 * sin(t * PI * 0.5))
		var y_cur := dome_h * 0.68 * cos(t * PI * 0.5) - droop_rim * pow(t, 2.2) - 0.04
		var st_cur := lerpf(stiff, maxf(0.12, stiff - 0.34), t * t)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var a := u * TAU
			var rib := 0.5 + 0.5 * cos(a * float(n_gill_ribs))
			var sc := 1.0 + scallop_amp * 0.85 * sin(a * float(scallop_n)) * smoothstep(0.35, 1.0, t)
			var radial := ex * cos(a) + ez * sin(a)
			var p := ctr + radial * (r_cur * sc) + ey * (y_cur - 0.055 * rib * sin(t * PI))
			var nrm := (-ey * 0.85 + radial * (0.32 * t)).normalized()
			Vg.append(p)
			Ng.append(nrm)
			UVg.append(Vector2(u * 4.0, t * 2.0))
			UV2g.append(Vector2(st_cur, phase))
			var gc := gill_inner.lerp(gill_outer, pow(t, 0.9))
			Cg.append(gc * lerpf(0.76, 1.18, rib))
	for j in nr:
		for i in nu:
			var i00 := gbase + j * stride + i
			var i10 := i00 + 1
			var i01 := i00 + stride
			var i11 := i01 + 1
			var n_avg := (Ng[i00] + Ng[i10] + Ng[i11] + Ng[i01]).normalized()
			_tri(B_gill, i00, i10, i11, n_avg)
			_tri(B_gill, i00, i11, i01, n_avg)
	(B_gill["caps"] as Array).append([(B_gill["idx"] as PackedInt32Array).size() - nu * nr * 6, (B_gill["idx"] as PackedInt32Array).size(), gbase, nu, nr])


## Curved 2-segment arched card for fronds, fractal fins, hanging fog-threads, spore veils, and aroid blades.
static func _add_curved_card(B: Dictionary, origin: Vector3, dir_out: Vector3, up_vec: Vector3,
		length: float, width: float, arch_drop: float, cell: Rect2, col_base: Color, col_tip: Color,
		anchor_bottom := true) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var fwd := dir_out.normalized()
	var side := up_vec.cross(fwd)
	if side.length_squared() < 1e-5:
		side = Vector3.RIGHT.cross(fwd)
	side = side.normalized()
	var nrm := fwd.cross(side).normalized()
	if nrm.dot(up_vec) < 0.0:
		nrm = -nrm

	var segs := 3
	var base := V.size()
	for s in range(segs + 1):
		var t := float(s) / float(segs)
		var p_c := origin + fwd * (length * t) - up_vec.normalized() * (arch_drop * t * t)
		var w_cur := width * (0.45 + 0.55 * sin(clampf(t * 0.85 + 0.15, 0.0, 1.0) * PI))
		var v_uv := (cell.position.y + cell.size.y * (1.0 - t)) if anchor_bottom else (cell.position.y + cell.size.y * t)
		var c_cur := col_base.lerp(col_tip, t)
		V.append(p_c - side * (w_cur * 0.5))
		V.append(p_c + side * (w_cur * 0.5))
		N.append((nrm - side * 0.16).normalized())
		N.append((nrm + side * 0.16).normalized())
		UV0.append(Vector2(cell.position.x, v_uv))
		UV0.append(Vector2(cell.position.x + cell.size.x, v_uv))
		C.append(c_cur)
		C.append(c_cur)
	for s in segs:
		var i0 := base + s * 2
		_tri(B, i0, i0 + 1, i0 + 3, nrm)
		_tri(B, i0, i0 + 3, i0 + 2, nrm)


## Crossed vertical hanging curtain (for cloud-forest `card.beard` fog-thread & hyperjungle `card.vine.hanging.8` spore-veils).
static func _add_hanging_veil(B: Dictionary, top_pt: Vector3, drop_len: float, width: float,
		yaw: float, cell: Rect2, col_top: Color, col_bot: Color, crossed := true) -> void:
	var n_planes := 2 if crossed else 1
	for k in n_planes:
		var a := yaw + float(k) * (PI * 0.5)
		var side := Vector3(cos(a), 0.0, sin(a)) * (width * 0.5)
		var nrm := Vector3(-sin(a), 0.15, cos(a)).normalized()
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV0: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var base := V.size()
		for j in 3:
			var t := float(j) / 2.0
			var sway_x := sin(yaw * 2.3 + t * 2.1) * 0.08 * drop_len * t * t
			var p := top_pt + Vector3(sway_x, -drop_len * t, 0.0)
			var v_uv := cell.position.y + cell.size.y * t
			var cc := col_top.lerp(col_bot, t)
			var w_t := lerpf(1.0, 0.78, t)
			V.append(p - side * w_t)
			V.append(p + side * w_t)
			N.append(nrm); N.append(nrm)
			UV0.append(Vector2(cell.position.x, v_uv))
			UV0.append(Vector2(cell.position.x + cell.size.x, v_uv))
			C.append(cc); C.append(cc)
		for s in 2:
			var i0 := base + s * 2
			_tri(B, i0, i0 + 1, i0 + 3, nrm)
			_tri(B, i0, i0 + 3, i0 + 2, nrm)


## Dense 3D cloud-canopy / conifer foliar cluster of multi-angled cards so crowns look lush & volumetric from every angle.
static func _add_crown_cluster(B: Dictionary, ctr: Vector3, rxz: float, ry: float, n_cards: int,
		rng: RefCounted, cell: Rect2, col_inner: Color, col_outer: Color) -> void:
	for k in n_cards:
		var a := float(k) / float(maxi(1, n_cards)) * TAU + float(rng.call("range_f", -0.35, 0.35))
		var u_r := sqrt(float(rng.call("range_f", 0.08, 1.0)))
		var y_t := float(rng.call("range_f", -0.55, 0.85))
		var pos := ctr + Vector3(cos(a) * rxz * u_r * 0.68, y_t * ry * 0.65, sin(a) * rxz * u_r * 0.68)
		var out_dir := Vector3(cos(a), 0.25 + 0.35 * y_t, sin(a)).normalized()
		var card_l := rxz * float(rng.call("range_f", 0.58, 0.92))
		var card_w := card_l * float(rng.call("range_f", 0.78, 1.08))
		var sh := clampf(0.45 + 0.35 * u_r + 0.28 * y_t, 0.0, 1.0)
		var c0 := col_inner.lerp(col_outer, sh * 0.7)
		var c1 := col_inner.lerp(col_outer, clampf(sh + 0.25, 0.0, 1.0))
		_add_curved_card(B, pos - out_dir * (card_l * 0.32), out_dir, Vector3.UP, card_l, card_w, card_l * 0.14, cell, c0, c1, false)


# ==============================================================================
# 2. GUILD A — STEAMY ABYSSAL HYPERJUNGLE FLOOR SPECIES (5 STAGES EACH)
# ==============================================================================

## Species 1: Colossal Bioluminescent Lace-Cap Spore-Pagoda Megafungus (`lacecap_pagoda`).
static func _build_lacecap_pagoda(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(710100 + stage_idx * 977 + variant * 131)
	var B_stipe := _new_buf()
	var B_cap := _new_buf()
	var B_gill := _new_buf()
	var B_veil := _new_buf()

	var h_bands := [[0.65, 1.15], [2.1, 3.6], [5.8, 9.2], [13.0, 18.0], [18.5, 24.5]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.15, 0.082, float(stage_idx) / 4.0)
	var segs := (14 if stage_idx >= 3 else 10) if is_hero else 8

	var col_foot := Color(0.11, 0.16, 0.19)
	var col_mid := Color(0.22, 0.34, 0.42) if variant == 0 else Color(0.28, 0.22, 0.42)
	var col_top := Color(0.48, 0.68, 0.72) if variant == 0 else Color(0.58, 0.46, 0.76)
	var cap_apex := Color(0.26, 0.16, 0.44) if variant == 0 else Color(0.14, 0.34, 0.42)
	var cap_rim := Color(0.44, 0.84, 0.78) if variant == 0 else Color(0.72, 0.42, 0.88)
	var gill_in := Color(0.22, 0.96, 0.86) if variant == 0 else Color(0.46, 0.98, 0.62)
	var gill_out := Color(0.52, 0.36, 0.96) if variant == 0 else Color(0.18, 0.84, 0.96)

	# Buttressed mycelial root ribs on juvenile..veteran
	if stage_idx >= 2 and is_hero:
		var n_butt := 4 + stage_idx
		for bi in n_butt:
			var ba := float(bi) / float(n_butt) * TAU + float(rng.call("range_f", -0.2, 0.2))
			var b_reach := r_base * float(rng.call("range_f", 1.7, 2.5))
			var b_h := H * float(rng.call("range_f", 0.14, 0.24))
			_add_tube(B_stipe,
				[Vector3(cos(ba) * b_reach, -0.18, sin(ba) * b_reach),
				 Vector3(cos(ba) * r_base * 1.15, b_h * 0.42, sin(ba) * r_base * 1.15),
				 Vector3(cos(ba) * r_base * 0.45, b_h, sin(ba) * r_base * 0.45)],
				[r_base * 0.28, r_base * 0.34, r_base * 0.16],
				[col_foot, col_mid, col_mid], 6, 1.0, 0.5, 1.0, 0.92, float(bi))

	# Main sinuous fluted stipe (+ secondary sister stipes on veteran/mature)
	var n_stems := 1 if stage_idx <= 2 else (2 if stage_idx == 3 else 3)
	for si in n_stems:
		var h_s := H * (1.0 if si == 0 else float(rng.call("range_f", 0.52, 0.78)))
		var rb_s := r_base * (1.0 if si == 0 else 0.64)
		var lean_a := float(si) * 2.15 + float(rng.call("range_f", 0.0, TAU))
		var lean_r := (0.04 if si == 0 else 0.19) * h_s
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		var nr := 8 if is_hero else 5
		for r in range(nr + 1):
			var t := float(r) / float(nr)
			var wob := sin(t * PI * 1.3 + float(si)) * lean_r * t
			pts.append(Vector3(cos(lean_a) * wob, -0.15 + (h_s + 0.15) * t, sin(lean_a) * wob))
			var taper := lerpf(1.22, 0.42, pow(t, 0.68)) + 0.10 * exp(-pow((t - 0.08) * 9.0, 2.0))
			rads.append(rb_s * taper)
			cols.append(col_foot.lerp(col_mid, clampf(t * 1.6, 0.0, 1.0)).lerp(col_top, smoothstep(0.5, 1.0, t)))
		_add_tube(B_stipe, pts, rads, cols, segs, 2.0, 0.35, 1.0, 0.65, float(si) * 1.3, 10, 0.11, false)

		var tip_p: Vector3 = pts[pts.size() - 1]
		var tip_up := (tip_p - (pts[pts.size() - 2] as Vector3)).normalized()

		# Pagoda tiers along the upper stipe
		var n_tiers := 1 if (stage_idx <= 1 or si > 0) else (2 if stage_idx == 2 else (3 if stage_idx == 3 else 4))
		for ti in n_tiers:
			var u_t := 1.0 if n_tiers == 1 else lerpf(0.60, 1.0, float(ti) / float(n_tiers - 1))
			var idx_ring := clampi(int(round(u_t * float(nr))), 1, nr)
			var c_pt: Vector3 = pts[idx_ring] if ti < n_tiers - 1 else tip_p
			var tier_scale := lerpf(0.68, 1.0, sin(u_t * PI * 0.5)) * (0.72 if ti == n_tiers - 1 and n_tiers >= 3 else 1.0)
			var cap_r := h_s * lerpf(0.32, 0.38, float(stage_idx) / 4.0) * tier_scale
			if stage_idx == 0:
				cap_r = h_s * 0.42 # button dome
			var dome_h := cap_r * (0.68 if stage_idx <= 1 else 0.34)
			var droop := cap_r * (0.28 if stage_idx <= 1 else 0.14)
			_add_parasol_cap(B_cap, B_gill, c_pt + Vector3(0.0, dome_h * 0.25, 0.0), tip_up,
				cap_r, dome_h, droop, cap_apex, cap_rim, gill_in, gill_out,
				(24 if is_hero else 14), (5 if is_hero else 3), 12, 0.08, 0.52, float(si + ti))

			# Trailing bioluminescent spore-veil curtains from mature/juvenile lace-cap margins
			if stage_idx >= 2 and is_hero and (ti == 0 or ti == n_tiers - 1):
				var n_veils := 5 + stage_idx * 2
				for vi in n_veils:
					var va := float(vi) / float(n_veils) * TAU + float(ti) * 0.5
					var vp := c_pt + Vector3(cos(va) * cap_r * 0.84, -droop * 0.8, sin(va) * cap_r * 0.84)
					var v_drop := clampf(h_s * float(rng.call("range_f", 0.16, 0.28)), 0.7, 4.8)
					_add_hanging_veil(B_veil, vp, v_drop, v_drop * 0.42, va, HANG8_CELL,
						gill_in * 0.95, gill_out * 0.82, false)

		# Shelf bracket colonies on veteran/mature trunks
		if stage_idx >= 3 and si == 0 and is_hero:
			for sh_i in (4 + stage_idx):
				var t_sh := float(rng.call("range_f", 0.18, 0.52))
				var r_idx := clampi(int(t_sh * float(nr)), 1, nr - 1)
				var sp_p: Vector3 = pts[r_idx]
				var sa := float(sh_i) * 1.9 + float(rng.call("range_f", -0.3, 0.3))
				var sr := rb_s * float(rng.call("range_f", 1.1, 1.9))
				var sh_pos := sp_p + Vector3(cos(sa), 0.0, sin(sa)) * (float(rads[r_idx]) * 0.88)
				_add_parasol_cap(B_cap, B_gill, sh_pos, Vector3(cos(sa) * 0.22, 1.0, sin(sa) * 0.22).normalized(),
					sr, sr * 0.28, sr * 0.08, cap_apex, cap_rim, gill_in, gill_out, 12, 3, 7, 0.06, 0.75, float(sh_i))

	return {
		"species": "lacecap_pagoda",
		"guild": "floor",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_stipe, true), "lepido_irid_bark"],
			[_commit_mesh(B_cap, true), "lacecap_top"],
			[_commit_mesh(B_gill, true), "biolum_gill"],
			[_commit_mesh(B_veil, false), "card_spore_veil"],
		]),
	}


## Species 2: Iridescent 12-Ribbed Frill-Column & Fractal-Fin Xeno-Tree (`abyssal_frill_column`).
static func _build_abyssal_frill_column(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(720300 + stage_idx * 911 + variant * 157)
	var B_col := _new_buf()
	var B_bud := _new_buf()
	var B_fin := _new_buf()

	var h_bands := [[0.75, 1.35], [2.4, 4.4], [7.2, 12.5], [17.0, 24.5], [26.0, 34.5]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.16, 0.068, float(stage_idx) / 4.0)
	var segs := (24 if is_hero else 12) if stage_idx >= 2 else 12

	var c_base := Color(0.10, 0.22, 0.24)
	var c_mid := Color(0.16, 0.36, 0.38) if variant == 0 else Color(0.22, 0.30, 0.44)
	var c_top := Color(0.32, 0.56, 0.52) if variant == 0 else Color(0.42, 0.36, 0.64)

	var nr := 10 if is_hero else 6
	var pts: Array = []
	var rads: Array = []
	var cols: Array = []
	var sway_a := float(rng.call("range_f", 0.0, TAU))
	var sway_r := H * 0.035
	for r in range(nr + 1):
		var t := float(r) / float(nr)
		pts.append(Vector3(cos(sway_a) * sway_r * t * t, -0.18 + (H + 0.18) * t, sin(sway_a) * sway_r * t * t))
		var butt := 1.0 + 0.34 * exp(-t * 8.5)
		rads.append(r_base * lerpf(1.0, 0.24, pow(t, 0.82)) * butt)
		cols.append(c_base.lerp(c_mid, clampf(t * 1.5, 0.0, 1.0)).lerp(c_top, smoothstep(0.55, 1.0, t)))
	_add_tube(B_col, pts, rads, cols, segs, 3.0, 0.32, 1.0, 0.55, 0.4, 12, 0.14, true)

	# Glowing chartreuse-magenta summit bud + fizzing hot-pink frillpods (`carrotfrill` / `frilltree` canon!)
	var tip_p: Vector3 = pts[nr]
	var bud_col0 := Color(0.96, 0.28, 0.68) if variant == 1 else Color(0.64, 0.98, 0.48)
	var bud_col1 := Color(0.98, 0.52, 0.86)
	_add_ellipsoid(B_bud, tip_p + Vector3(0.0, r_base * 0.42, 0.0),
		Vector3(r_base * 0.36, r_base * 0.85, r_base * 0.36), bud_col1, bud_col0, 10, 7, 0.50, 0.4, 6, 0.12)
	if stage_idx >= 2 and is_hero:
		for pi in 7:
			var pa := float(pi) / 7.0 * TAU
			var pod_p := tip_p + Vector3(cos(pa) * r_base * 0.46, -r_base * 0.32, sin(pa) * r_base * 0.46)
			_add_ellipsoid(B_bud, pod_p, Vector3(r_base * 0.16, r_base * 0.28, r_base * 0.16),
				Color(1.0, 0.34, 0.72), Color(0.76, 0.16, 0.52), 8, 6, 0.48, float(pi))

	# Radial spiral rows of 1024px `card.frond.fractal` iridescent fin-sails up the 12 ribs + summit crown splay!
	var n_rows := 3 + stage_idx * (4 if is_hero else 2)
	var fin_c0 := Color(0.16, 0.62, 0.56) if variant == 0 else Color(0.24, 0.56, 0.68)
	var fin_c1 := Color(0.46, 0.88, 0.74) if variant == 0 else Color(0.64, 0.44, 0.92)
	var fins_per_row := 6 if (not is_hero or stage_idx <= 1) else 9
	for row_i in n_rows:
		var u_row := lerpf(0.14, 0.97, float(row_i) / float(maxi(1, n_rows - 1)))
		var p_row := Vector3(cos(sway_a) * sway_r * u_row * u_row, H * u_row, sin(sway_a) * sway_r * u_row * u_row)
		var r_col := r_base * lerpf(1.0, 0.24, pow(u_row, 0.82))
		# Carrot-frill variant (variant 1) flares wide lower/mid fins; classic frill-tree flares grand summit crown splay
		var env := sin(pow(u_row, 0.75) * PI * 0.92) if variant == 1 else (0.52 + 0.65 * smoothstep(0.55, 0.98, u_row))
		var fin_len := clampf(H * 0.17 * env, 0.38, 5.2)
		var pitch_up := lerpf(-0.12, 0.58, smoothstep(0.35, 1.0, u_row))
		for fi in fins_per_row:
			var a := float(fi) / float(fins_per_row) * TAU + float(row_i) * 0.26
			var radial := Vector3(cos(a), 0.0, sin(a))
			var dir_out := (radial + Vector3(0.0, pitch_up, 0.0)).normalized()
			_add_curved_card(B_fin, p_row + radial * (r_col * 0.86), dir_out, Vector3.UP,
				fin_len, fin_len * 0.54, fin_len * 0.16, FRILL_CELL, fin_c0, fin_c1, true)

	return {
		"species": "abyssal_frill_column",
		"guild": "floor",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_col, true), "pleat_irid_column"],
			[_commit_mesh(B_bud, true), "biolum_gill"],
			[_commit_mesh(B_fin, false), "card_fractal_fin"],
		]),
	}


## Species 3: Feral Carnivorous Maw-Trumpet Pitcher Tree (`maw_trumpet_colony`, `B[34]`).
static func _build_maw_trumpet_colony(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(730500 + stage_idx * 839 + variant * 193)
	var B_body := _new_buf()
	var B_teeth := _new_buf()
	var B_lure := _new_buf()
	var B_vine := _new_buf()

	var h_bands := [[0.55, 0.95], [1.6, 2.9], [4.2, 6.8], [8.5, 12.5], [12.5, 16.5]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var n_cups := 1 if stage_idx <= 1 else (2 if stage_idx == 2 else (3 if stage_idx == 3 else 5))
	var segs := 16 if is_hero else 10

	var c_foot := Color(0.16, 0.07, 0.11)
	var c_neck := Color(0.38, 0.11, 0.18) if variant == 0 else Color(0.30, 0.10, 0.28)
	var c_lip := Color(0.74, 0.16, 0.28) if variant == 0 else Color(0.66, 0.18, 0.48)

	for ci in n_cups:
		var hc := H * (1.0 if ci == 0 else float(rng.call("range_f", 0.54, 0.86)))
		var ca := float(ci) / float(maxi(1, n_cups)) * TAU + float(rng.call("range_f", -0.25, 0.25))
		var spread := (0.04 if ci == 0 else float(rng.call("range_f", 0.18, 0.30))) * hc
		var r_stem := hc * 0.075
		var r_mouth := hc * lerpf(0.22, 0.30, float(stage_idx) / 4.0)
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		var nr := 9 if is_hero else 6
		for r in range(nr + 1):
			var t := float(r) / float(nr)
			var flare := smoothstep(0.58, 1.0, t)
			var roll_in := smoothstep(0.90, 1.0, t)
			var rad := lerpf(r_stem * (1.28 - 0.35 * t), r_mouth, flare * flare) * (1.0 - 0.14 * roll_in)
			var bow := sin(t * PI * 0.65) * spread
			pts.append(Vector3(cos(ca) * bow, -0.14 + (hc + 0.14) * t, sin(ca) * bow))
			rads.append(rad)
			cols.append(c_foot.lerp(c_neck, clampf(t * 1.4, 0.0, 1.0)).lerp(c_lip, flare))
		_add_tube(B_body, pts, rads, cols, segs, 2.0, 0.4, 1.0, 0.48, float(ci), 14, 0.12, false)

		var rim_p: Vector3 = pts[nr]
		var throat_p: Vector3 = pts[nr - 2]
		# Glowing bioluminescent digestive nectar pool / lure inside the pitcher throat!
		_add_ellipsoid(B_lure, throat_p, Vector3(r_mouth * 0.56, r_mouth * 0.14, r_mouth * 0.56),
			Color(0.52, 0.98, 0.68), Color(0.18, 0.78, 0.84), 10, 5, 0.55, float(ci))

		# Saw-toothed inward-curled jaw peristome teeth + exterior hooked claw-spurs!
		var n_teeth := (14 if stage_idx >= 2 else 8) if is_hero else 6
		for ti in n_teeth:
			var ta := float(ti) / float(n_teeth) * TAU
			var r_dir := Vector3(cos(ta), 0.0, sin(ta))
			var t_base := rim_p + r_dir * (r_mouth * 0.86)
			var t_len := r_mouth * 0.28
			_add_tube(B_teeth,
				[t_base,
				 t_base + Vector3(0.0, t_len * 0.42, 0.0) - r_dir * (t_len * 0.35),
				 t_base - Vector3(0.0, t_len * 0.18, 0.0) - r_dir * (t_len * 0.82)],
				[r_mouth * 0.065, r_mouth * 0.036, 0.005],
				[c_lip, Color(0.94, 0.86, 0.78), Color(0.98, 0.94, 0.88)],
				5, 1.0, 1.0, 0.55, 0.42, float(ci + ti))
			# Exterior hooked claw every 3rd tooth + barbed hanging tendril
			if stage_idx >= 2 and is_hero and (ti % 3 == 0):
				var cl_p := rim_p + r_dir * (r_mouth * 0.92) - Vector3(0.0, r_mouth * 0.22, 0.0)
				_add_tube(B_teeth,
					[cl_p, cl_p + r_dir * (t_len * 0.7) + Vector3(0.0, t_len * 0.2, 0.0), cl_p + r_dir * (t_len * 0.45) - Vector3(0.0, t_len * 0.55, 0.0)],
					[r_mouth * 0.055, r_mouth * 0.032, 0.005],
					[c_neck, Color(0.88, 0.26, 0.32), Color(0.96, 0.88, 0.82)], 5, 1.0, 1.0, 0.55, 0.38, float(ti))
				_add_hanging_veil(B_vine, cl_p, clampf(hc * 0.26, 0.6, 3.4), r_mouth * 0.38, ta,
					HANG8_CELL, Color(0.76, 0.18, 0.30), Color(0.32, 0.92, 0.68), false)

	return {
		"species": "maw_trumpet_colony",
		"guild": "floor",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_body, true), "maw_flesh"],
			[_commit_mesh(B_teeth, true), "waxy_tooth"],
			[_commit_mesh(B_lure, true), "biolum_gill"],
			[_commit_mesh(B_vine, false), "card_spore_veil"],
		]),
	}


## Species 4: Abyssal Reef-Tube, Barbed Thornwhip & Anemone Brine-Chimney (`reef_chimney_coral`).
static func _build_reef_chimney_coral(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(740700 + stage_idx * 761 + variant * 211)
	var B_tube := _new_buf()
	var B_whip := _new_buf()
	var B_glow := _new_buf()
	var B_anem := _new_buf()

	var h_bands := [[0.48, 0.85], [1.3, 2.3], [3.0, 4.9], [5.5, 8.2], [8.0, 11.2]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var n_pipes := 2 + stage_idx * 2
	var segs := 10 if is_hero else 7

	# Basal bioluminescent sulfur-cyan stromatolite/slime collar
	_add_ellipsoid(B_glow, Vector3(0.0, 0.08, 0.0), Vector3(H * 0.24, H * 0.08, H * 0.24),
		Color(0.36, 0.96, 0.72), Color(0.14, 0.42, 0.36), 12, 6, 1.0, 0.0, 7, 0.14)

	for pi in n_pipes:
		var hp := H * (1.0 if pi == 0 else float(rng.call("range_f", 0.38, 0.88)))
		var pa := float(pi) / float(n_pipes) * TAU + float(rng.call("range_f", -0.25, 0.25))
		var r0 := hp * 0.082
		var lean := (0.06 if pi == 0 else float(rng.call("range_f", 0.16, 0.34))) * hp
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		for r in 6:
			var t := float(r) / 5.0
			pts.append(Vector3(cos(pa) * lean * pow(t, 1.3), -0.10 + (hp + 0.10) * t, sin(pa) * lean * pow(t, 1.3)))
			var lip := 1.0 + 0.36 * smoothstep(0.76, 1.0, t)
			rads.append(r0 * lerpf(1.18, 0.68, t) * lip)
			var c_pipe := Color(0.18, 0.28, 0.30).lerp(Color(0.86, 0.64, 0.26) if variant == 0 else Color(0.58, 0.26, 0.68), t)
			cols.append(c_pipe)
		_add_tube(B_tube, pts, rads, cols, segs, 1.5, 0.6, 1.0, 0.55, float(pi), 8, 0.09, false)

		var tip: Vector3 = pts[5]
		var up_d := (tip - (pts[4] as Vector3)).normalized()
		# Pulsing `card.reef` crimson/magenta anemone tentacle spray at every chimney mouth!
		var c_an0 := Color(0.92, 0.18, 0.30) if variant == 0 else Color(0.86, 0.22, 0.74)
		var c_an1 := Color(1.0, 0.64, 0.28) if variant == 0 else Color(0.38, 0.96, 0.88)
		var n_spr := 5 if is_hero else 3
		var spr_l := clampf(hp * 0.26, 0.30, 1.9)
		for si in n_spr:
			var sa := float(si) / float(n_spr) * TAU + float(pi)
			var sdir := (up_d * 0.68 + Vector3(cos(sa), 0.0, sin(sa)) * 0.72).normalized()
			_add_curved_card(B_anem, tip, sdir, up_d, spr_l, spr_l * 0.92, spr_l * 0.12, ANEMONE_CELL, c_an0, c_an1, true)

	# Writhing black-and-crimson barbed `thornwhip` (`B[35]`) serpent stalks around mature/juvenile colonies
	if stage_idx >= 1 and is_hero:
		var n_whips := 1 + stage_idx
		for wi in n_whips:
			var wa := float(wi) / float(n_whips) * TAU + 0.6
			var wh := H * float(rng.call("range_f", 0.55, 0.92))
			var wpts: Array = []
			var wrads: Array = []
			var wcols: Array = []
			for r in 8:
				var t := float(r) / 7.0
				var hel := wh * 0.14 * sin(t * TAU * 1.35 + float(wi))
				wpts.append(Vector3(cos(wa) * (wh * 0.22 * t + hel), -0.08 + wh * t, sin(wa) * (wh * 0.22 * t - hel)))
				wrads.append(wh * 0.028 * lerpf(1.3, 0.45, t))
				wcols.append(Color(0.08, 0.06, 0.09).lerp(Color(0.76, 0.10, 0.18), smoothstep(0.6, 1.0, t)))
			_add_tube(B_whip, wpts, wrads, wcols, 6, 1.0, 1.0, 0.95, 0.25, float(wi))
			var wtip: Vector3 = wpts[7]
			_add_ellipsoid(B_glow, wtip, Vector3(wh * 0.055, wh * 0.085, wh * 0.055),
				Color(1.0, 0.22, 0.28), Color(0.68, 0.08, 0.18), 8, 6, 0.25, float(wi))

	return {
		"species": "reef_chimney_coral",
		"guild": "floor",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_tube, true), "waxy_tooth"],
			[_commit_mesh(B_whip, true), "maw_flesh"],
			[_commit_mesh(B_glow, true), "biolum_gill"],
			[_commit_mesh(B_anem, false), "card_reef_anemone"],
		]),
	}


# ==============================================================================
# 3. GUILD B — TEMPERATE CLOUD-FOREST SKY-ISLAND SPECIES (5 STAGES EACH)
# ==============================================================================

## Species 5: Sky-Island Hooded Mantle-Palm (`mantle_hood_palm`, Family 1 `PLAN-STATIONS.md` §4).
static func _build_mantle_hood_palm(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(750900 + stage_idx * 877 + variant * 149)
	var B_trunk := _new_buf()
	var B_moss := _new_buf()
	var B_hood := _new_buf()
	var B_under := _new_buf()
	var B_fan := _new_buf()
	var B_thread := _new_buf()

	var h_bands := [[0.65, 1.15], [1.9, 3.4], [4.8, 7.8], [10.5, 15.0], [14.5, 19.5]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.11, 0.052, float(stage_idx) / 4.0)
	var segs := 10 if is_hero else 7

	var c_bark0 := Color(0.46, 0.48, 0.44)
	var c_bark1 := Color(0.66, 0.68, 0.62)
	var hood_top := Color(0.52, 0.66, 0.50) if variant == 0 else Color(0.58, 0.68, 0.46)
	var hood_rim := Color(0.68, 0.78, 0.64)
	var hood_teal := Color(0.18, 0.58, 0.54)

	# Dichotomous branching tips (`forks = 0` on seedling/sapling `hoodlet`, `1` on juvenile, `2` levels = 4 hoods on mature/veteran!)
	var tips: Array = []
	var fork_y := H * 0.56
	if stage_idx <= 1:
		var p_top := Vector3(0.0, H, 0.0)
		_add_tube(B_trunk, [Vector3(0.0, -0.14, 0.0), Vector3(0.04 * H, H * 0.5, 0.0), p_top],
			[r_base * 1.2, r_base * 0.85, r_base * 0.62], [c_bark0, c_bark1, c_bark1], segs, 2.0, 0.55, 1.0, 0.55, 0.0)
		tips.append(p_top)
	else:
		var p_fork := Vector3(float(rng.call("range_f", -0.05, 0.05)) * H, fork_y, float(rng.call("range_f", -0.05, 0.05)) * H)
		_add_tube(B_trunk,
			[Vector3(0.0, -0.16, 0.0), Vector3(p_fork.x * 0.4, fork_y * 0.5, p_fork.z * 0.4), p_fork],
			[r_base * 1.28, r_base * 0.94, r_base * 0.80], [c_bark0, c_bark1, c_bark1], segs, 2.0, 0.45, 1.0, 0.78, 0.0)
		# Epiphytic emerald moss bolster at the fork crotch!
		_add_ellipsoid(B_moss, p_fork, Vector3(r_base * 1.35, r_base * 0.75, r_base * 1.35),
			Color(0.36, 0.56, 0.28), Color(0.20, 0.34, 0.18), 10, 6, 0.80, 0.2, 5, 0.12)

		var n_b1 := 2
		var yaw0 := float(rng.call("range_f", 0.0, TAU))
		for b1 in n_b1:
			var a1 := yaw0 + float(b1) * PI + float(rng.call("range_f", -0.25, 0.25))
			var sp1 := H * 0.16
			var y1 := H * (0.96 if stage_idx == 2 else 0.78)
			var p1 := p_fork + Vector3(cos(a1) * sp1, y1 - fork_y, sin(a1) * sp1)
			_add_tube(B_trunk, [p_fork, p_fork.lerp(p1, 0.5) + Vector3(0.0, 0.2, 0.0), p1],
				[r_base * 0.68, r_base * 0.54, r_base * 0.44], [c_bark1, c_bark1, c_bark1], maxi(6, segs - 2), 1.5, 0.5, 0.78, 0.52, float(b1))
			if stage_idx == 2:
				tips.append(p1)
			else:
				for b2 in 2:
					var a2 := a1 + (-0.65 if b2 == 0 else 0.65)
					var sp2 := H * 0.14
					var p2 := p1 + Vector3(cos(a2) * sp2, H * float(rng.call("range_f", 0.94, 1.04)) - y1, sin(a2) * sp2)
					_add_tube(B_trunk, [p1, p1.lerp(p2, 0.5), p2],
						[r_base * 0.42, r_base * 0.33, r_base * 0.26], [c_bark1, c_bark1, c_bark1], 6, 1.2, 0.5, 0.52, 0.34, float(b1 * 2 + b2))
					tips.append(p2)

	# Basal moss bolster on cloud-island soil
	_add_ellipsoid(B_moss, Vector3(0.0, 0.08, 0.0), Vector3(r_base * 1.9, r_base * 0.65, r_base * 1.9),
		Color(0.34, 0.52, 0.26), Color(0.18, 0.30, 0.16), 10, 5, 1.0, 0.0, 6, 0.12)

	# Build each tip's furred pleated sage-green Hood (closed over top to shed fog-drip, deep teal inside, golden bell-dates!)
	for ti in tips.size():
		var tp: Vector3 = tips[ti]
		var hood_r := clampf(H * lerpf(0.28, 0.16, float(stage_idx) / 4.0), 0.36, 2.75)
		_add_parasol_cap(B_hood, B_under, tp + Vector3(0.0, hood_r * 0.18, 0.0), Vector3.UP,
			hood_r, hood_r * 0.62, hood_r * 0.52, hood_top, hood_rim, hood_teal, Color(0.26, 0.72, 0.62),
			(18 if is_hero else 12), 4, 14, 0.09, 0.36, float(ti))
		# Drooping pleated fan-skirts around the hood rim + sheltered golden bell-date cluster
		var n_fans := 7 if is_hero else 4
		for fi in n_fans:
			var fa := float(fi) / float(n_fans) * TAU
			var fdir := Vector3(cos(fa) * 0.72, -0.68, sin(fa) * 0.72).normalized()
			_add_curved_card(B_fan, tp + Vector3(cos(fa) * hood_r * 0.55, 0.0, sin(fa) * hood_r * 0.55),
				fdir, Vector3.UP, hood_r * 0.95, hood_r * 0.85, hood_r * 0.22, PALM_FAN_CELL, hood_top, hood_teal, true)
		if stage_idx >= 2 and is_hero:
			_add_ellipsoid(B_under, tp - Vector3(0.0, hood_r * 0.28, 0.0),
				Vector3(hood_r * 0.20, hood_r * 0.32, hood_r * 0.20),
				Color(0.92, 0.76, 0.26), Color(0.68, 0.50, 0.16), 8, 6, 0.32, float(ti))
			_add_hanging_veil(B_thread, tp - Vector3(0.0, hood_r * 0.35, 0.0),
				clampf(H * 0.16, 0.7, 2.6), hood_r * 0.75, float(ti) * 1.1,
				BEARD_CELL, Color(0.68, 0.78, 0.66), Color(0.50, 0.64, 0.54), true)

	return {
		"species": "mantle_hood_palm",
		"guild": "cloud",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_trunk, true), "silver_cloud_bark"],
			[_commit_mesh(B_moss, true), "cloud_moss_cushion"],
			[_commit_mesh(B_hood, true), "hood_pleat_shell"],
			[_commit_mesh(B_under, true), "lantern_warm_pod"],
			[_commit_mesh(B_fan, false), "card_hood_fan"],
			[_commit_mesh(B_thread, false), "card_fog_thread"],
		]),
	}


## Species 6: Translucent Fog-Combing Glass-Frill (`glass_comb_frill`, Family 2 `PLAN-STATIONS.md` §4).
static func _build_glass_comb_frill(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(761100 + stage_idx * 797 + variant * 173)
	var B_col := _new_buf()
	var B_disc := _new_buf()
	var B_comb := _new_buf()
	var B_thread := _new_buf()

	var h_bands := [[0.55, 1.0], [1.7, 3.0], [4.2, 6.8], [8.5, 12.5], [12.0, 16.2]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.13, 0.062, float(stage_idx) / 4.0)
	var segs := 14 if is_hero else 9

	# Leaning wind-sculpted grey-teal ribbed column (`PLAN-STATIONS.md` L193: "a short leaning ribbed column")
	var lean_a := float(rng.call("range_f", 0.0, TAU))
	var lean_d := H * float(rng.call("range_f", 0.12, 0.22))
	var nr := 8 if is_hero else 5
	var pts: Array = []
	var rads: Array = []
	var cols: Array = []
	for r in range(nr + 1):
		var t := float(r) / float(nr)
		pts.append(Vector3(cos(lean_a) * lean_d * pow(t, 1.35), -0.14 + (H + 0.14) * t, sin(lean_a) * lean_d * pow(t, 1.35)))
		rads.append(r_base * lerpf(1.22, 0.30, pow(t, 0.78)))
		cols.append(Color(0.24, 0.32, 0.30).lerp(Color(0.50, 0.66, 0.62), t))
	_add_tube(B_col, pts, rads, cols, segs, 2.0, 0.42, 1.0, 0.46, 0.2, 10, 0.11, true)

	# Translucent jade stem-nodes + sweeping horizontal whorls of backlit celadon-green fog-comb fins & `card.beard` fog-thread!
	var n_whorls := 3 + stage_idx * 2
	var c_glass0 := Color(0.36, 0.78, 0.58) if variant == 0 else Color(0.38, 0.78, 0.68)
	var c_glass1 := Color(0.72, 0.96, 0.82)
	for wi in n_whorls:
		var u := lerpf(0.20, 0.97, float(wi) / float(maxi(1, n_whorls - 1)))
		var idx_r := clampi(int(round(u * float(nr))), 1, nr)
		var wp: Vector3 = pts[idx_r]
		var r_here := r_base * lerpf(1.22, 0.30, pow(u, 0.78))
		var env := sin(pow(u, 0.75) * PI * 0.88) * 0.85 + 0.38
		var disc_r := r_here * 1.32
		_add_ellipsoid(B_disc, wp, Vector3(disc_r, r_base * 0.16, disc_r),
			c_glass0, Color(0.24, 0.52, 0.44), 10, 5, lerpf(0.85, 0.45, u), float(wi), 8, 0.08)

		var n_fins := 9 if is_hero else 5
		var fin_l := clampf(H * 0.32 * env, 0.55, 4.4)
		for fi in n_fins:
			var fa := float(fi) / float(n_fins) * TAU + float(wi) * 0.36
			var fdir := Vector3(cos(fa), 0.10, sin(fa)).normalized() # held level in whorls like a stack of fog-combs!
			_add_curved_card(B_comb, wp + Vector3(cos(fa), 0.0, sin(fa)) * (r_here * 0.82),
				fdir, Vector3.UP, fin_l, fin_l * 0.68, fin_l * 0.12, FRILL_CELL, c_glass0, c_glass1, true)
			if stage_idx >= 2 and is_hero and (fi % 3 == 0) and (wi % 2 == 1):
				_add_hanging_veil(B_thread, wp + fdir * (fin_l * 0.58),
					clampf(H * 0.22, 0.9, 3.2), fin_l * 0.38, fa,
					BEARD_CELL, Color(0.66, 0.80, 0.68), Color(0.46, 0.64, 0.54), true)

	return {
		"species": "glass_comb_frill",
		"guild": "cloud",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_col, true), "silver_cloud_bark"],
			[_commit_mesh(B_disc, true), "glass_saucer_waxy"],
			[_commit_mesh(B_comb, false), "card_glass_comb"],
			[_commit_mesh(B_thread, false), "card_fog_thread"],
		]),
	}


## Species 7: Gnarled Horst Cloud-Beard & Glowing Lantern-Pod Elder (`cloud_beard_lantern`).
static func _build_cloud_beard_lantern(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(771300 + stage_idx * 929 + variant * 181)
	var B_wood := _new_buf()
	var B_moss := _new_buf()
	var B_pods := _new_buf()
	var B_leaf := _new_buf()
	var B_beard := _new_buf()

	var h_bands := [[0.65, 1.15], [1.9, 3.3], [4.8, 7.6], [10.0, 14.5], [14.0, 18.8]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.14, 0.076, float(stage_idx) / 4.0)
	var segs := 10 if is_hero else 7

	var c_wood0 := Color(0.24, 0.22, 0.19)
	var c_wood1 := Color(0.42, 0.40, 0.36)
	var c_leaf0 := Color(0.32, 0.54, 0.36) if variant == 0 else Color(0.28, 0.56, 0.46)
	var c_leaf1 := Color(0.60, 0.80, 0.56) if variant == 0 else Color(0.52, 0.82, 0.68)

	# Gnarled moss-booted bole
	var trunk_top_y := H * (0.72 if stage_idx <= 1 else 0.48)
	var lean_x := float(rng.call("range_f", -0.08, 0.08)) * H
	var lean_z := float(rng.call("range_f", -0.08, 0.08)) * H
	var p_bole_top := Vector3(lean_x, trunk_top_y, lean_z)
	_add_tube(B_wood,
		[Vector3(0.0, -0.16, 0.0),
		 Vector3(lean_x * 0.4, trunk_top_y * 0.38, -lean_z * 0.3),
		 Vector3(lean_x * 0.85, trunk_top_y * 0.74, lean_z * 0.65),
		 p_bole_top],
		[r_base * 1.45, r_base * 1.05, r_base * 0.86, r_base * 0.74],
		[c_wood0, c_wood0.lerp(c_wood1, 0.4), c_wood1, c_wood1], segs, 2.0, 0.45, 1.0, 0.80, 0.0, 7, 0.09, false)
	_add_ellipsoid(B_moss, Vector3(0.0, r_base * 0.25, 0.0), Vector3(r_base * 2.1, r_base * 0.8, r_base * 2.1),
		Color(0.32, 0.52, 0.24), Color(0.16, 0.28, 0.14), 10, 5, 1.0, 0.0, 6, 0.14)

	if stage_idx <= 1:
		_add_crown_cluster(B_leaf, p_bole_top + Vector3(0.0, H * 0.20, 0.0), H * 0.38, H * 0.30,
			(8 if is_hero else 5), rng, FULL_SHEET, c_leaf0, c_leaf1)
	else:
		var n_boughs := 3 + stage_idx
		for bi in n_boughs:
			var ba := float(bi) / float(n_boughs) * TAU + float(rng.call("range_f", -0.28, 0.28))
			var reach := H * float(rng.call("range_f", 0.28, 0.46))
			var by := H * float(rng.call("range_f", 0.72, 0.98))
			var p_mid := p_bole_top + Vector3(cos(ba) * reach * 0.52, (by - trunk_top_y) * 0.66, sin(ba) * reach * 0.52)
			var p_end := p_bole_top + Vector3(cos(ba) * reach, by - trunk_top_y, sin(ba) * reach)
			_add_tube(B_wood, [p_bole_top, p_mid, p_end],
				[r_base * 0.52, r_base * 0.34, r_base * 0.16],
				[c_wood1, c_wood1, c_wood1], maxi(6, segs - 3), 1.5, 0.5, 0.80, 0.35, float(bi))

			# Thick emerald epiphytic moss cushion along the horizontal cloud-bough!
			if is_hero:
				_add_ellipsoid(B_moss, p_mid + Vector3(0.0, r_base * 0.22, 0.0),
					Vector3(r_base * 0.95, r_base * 0.42, r_base * 0.75),
					Color(0.38, 0.58, 0.28), Color(0.20, 0.34, 0.16), 8, 5, 0.55, float(bi), 5, 0.10)

			# Volumetric `card.broadleaf.cloud` terraced crown pad
			var pad_r := H * float(rng.call("range_f", 0.22, 0.32))
			_add_crown_cluster(B_leaf, p_end + Vector3(0.0, pad_r * 0.25, 0.0), pad_r, pad_r * 0.65,
				(10 if is_hero else 5), rng, FULL_SHEET, c_leaf0, c_leaf1)

			# Cascading 3D curtains of silver-sage `card.beard` fog-thread!
			var beard_drop := clampf(H * float(rng.call("range_f", 0.18, 0.30)), 0.9, 4.2)
			_add_hanging_veil(B_beard, p_mid - Vector3(0.0, r_base * 0.1, 0.0),
				beard_drop, beard_drop * 0.48, ba, BEARD_CELL,
				Color(0.68, 0.78, 0.66), Color(0.48, 0.62, 0.52), is_hero)
			if is_hero:
				_add_hanging_veil(B_beard, p_end - Vector3(0.0, r_base * 0.1, 0.0),
					beard_drop * 0.82, beard_drop * 0.42, ba + 0.8, BEARD_CELL,
					Color(0.72, 0.82, 0.70), Color(0.52, 0.66, 0.56), true)

			# Warm papery golden-amber & rose-ember lantern fruit pods (`PLAN-STATIONS.md` L244 `gold lantern` / `ember lantern`)
			if is_hero and (bi % 2 == 0 or variant == 1):
				var pod_col0 := Color(0.98, 0.76, 0.24) if variant == 0 else Color(0.96, 0.42, 0.28)
				var pod_col1 := Color(1.0, 0.90, 0.52) if variant == 0 else Color(1.0, 0.68, 0.36)
				var pod_r := clampf(H * 0.026, 0.12, 0.34)
				for pk in 2:
					var pp := p_mid.lerp(p_end, 0.45 + 0.4 * float(pk)) - Vector3(0.0, pod_r * 1.8, 0.0)
					_add_ellipsoid(B_pods, pp, Vector3(pod_r, pod_r * 1.45, pod_r),
						pod_col1, pod_col0, 8, 6, 0.35, float(bi + pk), 6, 0.14)
			elif not _as_was and (bi % 2 == 0 or variant == 1):
				# the same pods in the mid mesh, coarse: they are the tree's light, and it stood dark past the hero mesh's reach
				var pod_r1 := clampf(H * 0.026, 0.12, 0.34)
				for pk1 in 2:
					_add_ellipsoid(B_pods, p_mid.lerp(p_end, 0.45 + 0.4 * float(pk1)) - Vector3(0.0, pod_r1 * 1.8, 0.0), Vector3(pod_r1, pod_r1 * 1.45, pod_r1),
						Color(1.0, 0.90, 0.52) if variant == 0 else Color(1.0, 0.68, 0.36), Color(0.98, 0.76, 0.24) if variant == 0 else Color(0.96, 0.42, 0.28),
						5, 3, 0.35, float(bi + pk1), 0, 0.0)

	return {
		"species": "cloud_beard_lantern",
		"guild": "cloud",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_wood, true), "gnarled_juniper_bark"],
			[_commit_mesh(B_moss, true), "cloud_moss_cushion"],
			[_commit_mesh(B_pods, true), "lantern_warm_pod"],
			[_commit_mesh(B_leaf, false), "card_cloud_broadleaf"],
			[_commit_mesh(B_beard, false), "card_fog_thread"],
		]),
	}


## Species 8: Wind-Flagged Silver/Copper Horst Table-Pine (`horst_table_pine`, Family 4 `PLAN-STATIONS.md` §4).
static func _build_horst_table_pine(variant: int, is_hero: bool, stage_idx: int) -> Dictionary:
	var rng := KRand.Stream.new(781500 + stage_idx * 853 + variant * 199)
	var B_wood := _new_buf()
	var B_moss := _new_buf()
	var B_needle := _new_buf()
	var B_beard := _new_buf()

	var h_bands := [[0.50, 0.92], [1.6, 2.8], [3.8, 6.4], [7.8, 11.8], [11.2, 15.2]]
	var hb: Array = h_bands[stage_idx]
	var H := float(rng.call("range_f", float(hb[0]), float(hb[1])))
	var r_base := H * lerpf(0.12, 0.064, float(stage_idx) / 4.0)
	var segs := 10 if is_hero else 7

	# Variant 0: Central Island silver-grey `tablepine`; Variant 1: Cube's Plateau warm `copper_pine`!
	var c_bark0 := Color(0.36, 0.36, 0.34) if variant == 0 else Color(0.46, 0.24, 0.16)
	var c_bark1 := Color(0.58, 0.60, 0.56) if variant == 0 else Color(0.72, 0.40, 0.24)
	var c_nd0 := Color(0.28, 0.42, 0.36) if variant == 0 else Color(0.22, 0.40, 0.28)
	var c_nd1 := Color(0.58, 0.72, 0.66) if variant == 0 else Color(0.44, 0.64, 0.46)

	var wind_a := float(rng.call("range_f", 0.0, TAU))
	var flag := H * (0.18 if variant == 0 else 0.08)
	var p_top := Vector3(cos(wind_a) * flag, H * 0.86, sin(wind_a) * flag)
	_add_tube(B_wood,
		[Vector3(0.0, -0.15, 0.0),
		 Vector3(cos(wind_a) * flag * 0.35, H * 0.42, sin(wind_a) * flag * 0.35),
		 p_top],
		[r_base * 1.35, r_base * 0.88, r_base * 0.48],
		[c_bark0, c_bark0.lerp(c_bark1, 0.6), c_bark1], segs, 2.0, 0.48, 1.0, 0.60, 0.0)

	_add_ellipsoid(B_moss, Vector3(0.0, 0.08, 0.0), Vector3(r_base * 1.8, r_base * 0.6, r_base * 1.8),
		Color(0.36, 0.50, 0.28), Color(0.20, 0.30, 0.18), 8, 5, 1.0, 0.0)

	# Broad flat wind-sheared horizontal cloud-table needle platforms!
	var n_tables := 1 if stage_idx <= 1 else (3 if stage_idx == 2 else (4 if stage_idx == 3 else 5))
	for ti in n_tables:
		var u := 1.0 if n_tables == 1 else lerpf(0.56, 1.0, float(ti) / float(n_tables - 1))
		var b_orig := Vector3(cos(wind_a) * flag * u, H * (0.86 * u), sin(wind_a) * flag * u)
		var ta := wind_a + float(ti) * 1.65 + float(rng.call("range_f", -0.3, 0.3))
		var reach := (0.06 if ti == n_tables - 1 else float(rng.call("range_f", 0.22, 0.38))) * H
		var p_pad := b_orig + Vector3(cos(ta) * reach, H * 0.08, sin(ta) * reach)
		if stage_idx >= 2:
			_add_tube(B_wood, [b_orig, b_orig.lerp(p_pad, 0.55), p_pad],
				[r_base * 0.40, r_base * 0.26, r_base * 0.12],
				[c_bark1, c_bark1, c_bark1], 6, 1.2, 0.5, 0.65, 0.35, float(ti))
		var tbl_r := H * lerpf(0.28, 0.36, u) * (1.15 if ti == n_tables - 1 else 0.85)
		_add_crown_cluster(B_needle, p_pad + Vector3(0.0, tbl_r * 0.10, 0.0), tbl_r, tbl_r * 0.34,
			(11 if is_hero else 6), rng, FULL_SHEET, c_nd0, c_nd1)
		if stage_idx >= 3 and is_hero and ti < 2:
			_add_hanging_veil(B_beard, p_pad - Vector3(0.0, 0.1, 0.0), clampf(H * 0.14, 0.6, 1.9), tbl_r * 0.35, ta,
				BEARD_CELL, Color(0.68, 0.76, 0.68), Color(0.50, 0.60, 0.54), false)

	return {
		"species": "horst_table_pine",
		"guild": "cloud",
		"stage": STAGES[stage_idx],
		"height": H,
		"parts": _pack_parts([
			[_commit_mesh(B_wood, true), "gnarled_juniper_bark"],
			[_commit_mesh(B_moss, true), "cloud_moss_cushion"],
			[_commit_mesh(B_needle, false), "card_table_pine"],
			[_commit_mesh(B_beard, false), "card_fog_thread"],
		]),
	}


# ==============================================================================
# 4. UNDERSTORY & MICRO-HABITAT CLUSTERS (FLOOR, SAVANNA & CLOUD SKY-ISLAND)
# ==============================================================================

## Floor Cluster A: Barbed black-crimson Thornwhip & magenta-veined `card.leaf.redvein` xeno-aroid clump.
static func _build_ug_thornwhip_aroid(variant: int) -> Dictionary:
	var rng := KRand.Stream.new(791000 + variant * 233)
	var B_whip := _new_buf()
	var B_glow := _new_buf()
	var B_leaf := _new_buf()

	var n_leaves := 7 + variant * 2
	for li in n_leaves:
		var a := float(li) / float(n_leaves) * TAU + float(rng.call("range_f", -0.22, 0.22))
		var L := float(rng.call("range_f", 0.75, 1.35))
		var dir := Vector3(cos(a) * 0.82, float(rng.call("range_f", 0.42, 0.76)), sin(a) * 0.82).normalized()
		_add_curved_card(B_leaf, Vector3(0.0, 0.04, 0.0), dir, Vector3.UP, L, L * 0.72, L * 0.24, FULL_SHEET,
			Color(0.24, 0.56, 0.26), Color(0.76, 0.24, 0.64) if (li % 2 == 0) else Color(0.36, 0.78, 0.42), true)

	for wi in 3:
		var wa := float(wi) / 3.0 * TAU + 0.4
		var wh := float(rng.call("range_f", 1.1, 1.9))
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		for r in 7:
			var t := float(r) / 6.0
			var sw := 0.18 * sin(t * TAU * 1.2 + float(wi))
			pts.append(Vector3(cos(wa) * (0.34 * t + sw), -0.05 + wh * t, sin(wa) * (0.34 * t - sw)))
			rads.append(0.036 * lerpf(1.2, 0.42, t))
			cols.append(Color(0.09, 0.06, 0.10).lerp(Color(0.82, 0.12, 0.22), smoothstep(0.55, 1.0, t)))
		_add_tube(B_whip, pts, rads, cols, 6, 1.0, 1.0, 0.95, 0.22, float(wi))
		_add_ellipsoid(B_glow, pts[6], Vector3(0.07, 0.11, 0.07),
			Color(1.0, 0.26, 0.34), Color(0.68, 0.08, 0.20), 8, 5, 0.22, float(wi))

	return {
		"species": "rf_thornwhip_aroid",
		"guild": "floor",
		"parts": _pack_parts([
			[_commit_mesh(B_whip, true), "maw_flesh"],
			[_commit_mesh(B_glow, true), "biolum_gill"],
			[_commit_mesh(B_leaf, false), "card_redvein_aroid"],
		]),
	}


## Floor Cluster B: Bioluminescent cyan-chartreuse spore-puff domes, iridescent `card.leaf.wave` rosettes & coral tubes.
static func _build_ug_slime_spore_mat(variant: int) -> Dictionary:
	var rng := KRand.Stream.new(792000 + variant * 271)
	var B_glow := _new_buf()
	var B_wave := _new_buf()
	var B_reef := _new_buf()

	var c_glow0 := Color(0.24, 0.96, 0.82) if variant != 2 else Color(0.66, 0.98, 0.42)
	var c_glow1 := Color(0.46, 0.38, 0.94) if variant == 1 else Color(0.14, 0.68, 0.62)
	for di in (4 + variant):
		var da := float(di) * 1.7 + float(rng.call("range_f", -0.3, 0.3))
		var dr := float(rng.call("range_f", 0.0, 0.55))
		var rad := float(rng.call("range_f", 0.16, 0.34))
		_add_ellipsoid(B_glow, Vector3(cos(da) * dr, rad * 0.45, sin(da) * dr),
			Vector3(rad, rad * 0.72, rad), c_glow0, c_glow1, 10, 6, 0.85, float(di), 7, 0.12)

	for li in 7:
		var a := float(li) / 7.0 * TAU
		var L := float(rng.call("range_f", 0.62, 1.05))
		_add_curved_card(B_wave, Vector3(0.0, 0.05, 0.0),
			Vector3(cos(a) * 0.88, 0.45, sin(a) * 0.88).normalized(), Vector3.UP,
			L, L * 0.68, L * 0.18, FULL_SHEET, Color(0.18, 0.64, 0.56), Color(0.54, 0.36, 0.88), true)

	for ri in 4:
		var ra := float(ri) * 1.57 + 0.3
		var rl := float(rng.call("range_f", 0.45, 0.78))
		_add_curved_card(B_reef, Vector3(cos(ra) * 0.22, 0.06, sin(ra) * 0.22),
			Vector3(cos(ra) * 0.42, 0.90, sin(ra) * 0.42).normalized(), Vector3.UP,
			rl, rl * 0.76, rl * 0.08, CANDLE_CELL, Color(0.62, 0.48, 0.92), Color(0.38, 0.94, 0.86), true)

	return {
		"species": "rf_slime_spore_mat",
		"guild": "floor",
		"parts": _pack_parts([
			[_commit_mesh(B_glow, true), "biolum_gill"],
			[_commit_mesh(B_wave, false), "card_wave_irid"],
			[_commit_mesh(B_reef, false), "card_reef_anemone"],
		]),
	}


## Savanna Cluster: Feral Armored Blade-Pear (`B[36] bladepear` — stacked succulent pads bristling with hooked spines!).
static func _build_ug_blade_pear(variant: int) -> Dictionary:
	var rng := KRand.Stream.new(793000 + variant * 307)
	var B_pad := _new_buf()
	var B_spine := _new_buf()

	var c_pad0 := Color(0.32, 0.46, 0.24)
	var c_pad1 := Color(0.52, 0.64, 0.32) if variant != 2 else Color(0.54, 0.44, 0.58)
	var n_arms := 3 + variant
	for ai in n_arms:
		var aa := float(ai) / float(n_arms) * TAU + float(rng.call("range_f", -0.25, 0.25))
		var dir2 := Vector2(cos(aa), sin(aa))
		var cur := Vector3(dir2.x * 0.12, 0.26, dir2.y * 0.12)
		for tier in 3:
			var pw := lerpf(0.34, 0.22, float(tier) / 2.0)
			var ph := lerpf(0.42, 0.28, float(tier) / 2.0)
			_add_ellipsoid(B_pad, cur, Vector3(pw, ph, pw * 0.38), c_pad1, c_pad0, 10, 6, 0.80, float(ai + tier))
			# Hooked rim spines & glowing crimson-orange crown fruit on top tier
			for si in 5:
				var sa := lerpf(-0.9, 0.9, float(si) / 4.0)
				var sp_base := cur + Vector3(dir2.x * sin(sa) * pw * 0.85, cos(sa) * ph * 0.88, dir2.y * sin(sa) * pw * 0.85)
				var s_out := Vector3(dir2.x * 0.65, 0.75, dir2.y * 0.65).normalized()
				_add_tube(B_spine,
					[sp_base, sp_base + s_out * 0.14, sp_base + s_out * 0.21 - Vector3(0.0, 0.07, 0.0)],
					[0.018, 0.010, 0.003],
					[Color(0.84, 0.28, 0.22), Color(0.96, 0.88, 0.72), Color(0.98, 0.94, 0.86)],
					4, 1.0, 1.0, 0.75, 0.65, float(si))
			cur += Vector3(dir2.x * pw * 0.82, ph * 1.42, dir2.y * pw * 0.82)

	return {
		"species": "rf_blade_pear",
		"guild": "savannah",
		"parts": _pack_parts([
			[_commit_mesh(B_pad, true), "hood_pleat_shell"],
			[_commit_mesh(B_spine, true), "waxy_tooth"],
		]),
	}


## Sky-Island Crest & Rim Cluster A: Fused Violet-Black Silver-Furred Crown-Barrel (`crownbarrel`) + Night Rosette (`nightrosette`).
static func _build_ug_crown_barrel(variant: int) -> Dictionary:
	var rng := KRand.Stream.new(794000 + variant * 331)
	var B_dome := _new_buf()
	var B_bloom := _new_buf()
	var B_ros := _new_buf()

	# Fused violet-black silver-furred cushion dome (`0.65–1.35 m`)
	var r_main := float(rng.call("range_f", 0.44, 0.68))
	_add_ellipsoid(B_dome, Vector3(0.0, r_main * 0.34, 0.0), Vector3(r_main, r_main * 0.56, r_main),
		Color(0.36, 0.28, 0.46), Color(0.16, 0.12, 0.22), 14, 8, 0.92, 0.0, 11, 0.08)
	if variant >= 1:
		var r2 := r_main * 0.62
		_add_ellipsoid(B_dome, Vector3(r_main * 0.82, r2 * 0.30, r_main * 0.35), Vector3(r2, r2 * 0.54, r2),
			Color(0.42, 0.32, 0.50), Color(0.18, 0.14, 0.24), 12, 7, 0.92, 1.0, 9, 0.08)

	# Ring of pink crest blooms around the Crown-Barrel margin (`PLAN-STATIONS.md` L204)
	var n_bl := 9
	for bi in n_bl:
		var ba := float(bi) / float(n_bl) * TAU
		var bp := Vector3(cos(ba) * r_main * 0.82, r_main * 0.42, sin(ba) * r_main * 0.82)
		var cell: Rect2 = HIGHLAND_CELLS[bi % HIGHLAND_CELLS.size()]
		_add_curved_card(B_bloom, bp, Vector3(cos(ba) * 0.6, 0.8, sin(ba) * 0.6).normalized(), Vector3.UP,
			0.26, 0.26, 0.03, cell, Color(0.98, 0.46, 0.76), Color(1.0, 0.78, 0.90), false)

	# Sister Night Rosette (`nightrosette` — black-violet red-veined furred rosette) beside the cushion
	var ros_ctr := Vector3(-r_main * 0.85, 0.06, -r_main * 0.45)
	for ri in 8:
		var ra := float(ri) / 8.0 * TAU
		_add_curved_card(B_ros, ros_ctr, Vector3(cos(ra) * 0.78, 0.62, sin(ra) * 0.78).normalized(), Vector3.UP,
			0.52, 0.36, 0.10, FULL_SHEET, Color(0.18, 0.10, 0.26), Color(0.66, 0.18, 0.36), true)

	return {
		"species": "rf_crown_barrel",
		"guild": "cloud",
		"parts": _pack_parts([
			[_commit_mesh(B_dome, true), "crown_barrel_fur"],
			[_commit_mesh(B_bloom, false), "card_highland_bloom"],
			[_commit_mesh(B_ros, false), "card_redvein_aroid"],
		]),
	}


## Sky-Island Cloud-Core Cluster B: Cool Dew-Silvered Mist-Ferns, Mossy Nurse-Hummock & Cloud Blooms (`rf_cloud_mist_fern`).
static func _build_ug_cloud_mist_fern(variant: int) -> Dictionary:
	var rng := KRand.Stream.new(795000 + variant * 359)
	var B_moss := _new_buf()
	var B_fern := _new_buf()
	var B_bloom := _new_buf()

	_add_ellipsoid(B_moss, Vector3(0.0, 0.10, 0.0), Vector3(0.55, 0.22, 0.46),
		Color(0.36, 0.56, 0.32), Color(0.18, 0.32, 0.18), 10, 5, 1.0, 0.0, 6, 0.10)

	var n_fr := 8 + variant * 2
	for fi in n_fr:
		var fa := float(fi) / float(n_fr) * TAU + float(rng.call("range_f", -0.2, 0.2))
		var fl := float(rng.call("range_f", 0.78, 1.35))
		var cell := TREEFERN_CELL if (fi % 2 == 0) else FERN_CELL
		_add_curved_card(B_fern, Vector3(0.0, 0.14, 0.0),
			Vector3(cos(fa) * 0.80, float(rng.call("range_f", 0.48, 0.78)), sin(fa) * 0.80).normalized(),
			Vector3.UP, fl, fl * 0.58, fl * 0.24, cell,
			Color(0.26, 0.50, 0.36), Color(0.54, 0.80, 0.64), true)

	for bi in 4:
		var ba := float(bi) * 1.57 + 0.35
		var cell_b: Rect2 = HIGHLAND_CELLS[(bi + variant) % HIGHLAND_CELLS.size()]
		_add_curved_card(B_bloom, Vector3(cos(ba) * 0.32, 0.18, sin(ba) * 0.32),
			Vector3(cos(ba) * 0.35, 0.92, sin(ba) * 0.35).normalized(), Vector3.UP,
			0.38, 0.36, 0.04, cell_b, Color(0.72, 0.88, 1.0), Color(0.98, 0.86, 0.54), false)

	return {
		"species": "rf_cloud_mist_fern",
		"guild": "cloud",
		"parts": _pack_parts([
			[_commit_mesh(B_moss, true), "cloud_moss_cushion"],
			[_commit_mesh(B_fern, false), "card_cloud_fern"],
			[_commit_mesh(B_bloom, false), "card_highland_bloom"],
		]),
	}


# ==============================================================================
# 5. PROTOTYPE REGISTRY & 1K PBR / IRIDESCENT / BIOLUMINESCENT MATERIAL DRESSING
# ==============================================================================

static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	protos.clear()
	by_species.clear()

	var builders := {
		"lacecap_pagoda": _build_lacecap_pagoda,
		"abyssal_frill_column": _build_abyssal_frill_column,
		"maw_trumpet_colony": _build_maw_trumpet_colony,
		"reef_chimney_coral": _build_reef_chimney_coral,
		"mantle_hood_palm": _build_mantle_hood_palm,
		"glass_comb_frill": _build_glass_comb_frill,
		"cloud_beard_lantern": _build_cloud_beard_lantern,
		"horst_table_pine": _build_horst_table_pine,
	}
	var ug_builders := {
		"rf_thornwhip_aroid": _build_ug_thornwhip_aroid,
		"rf_slime_spore_mat": _build_ug_slime_spore_mat,
		"rf_blade_pear": _build_ug_blade_pear,
		"rf_crown_barrel": _build_ug_crown_barrel,
		"rf_cloud_mist_fern": _build_ug_cloud_mist_fern,
	}

	var n_protos := 0
	for sp_name: String in TREE_SPECIES:
		var fn: Callable = builders[sp_name]
		var stg_map := {}
		var hero_all: Array = []
		var mid_all: Array = []
		for si in STAGES.size():
			var sname: String = STAGES[si]
			var h_list: Array = []
			var m_list: Array = []
			for vi in 2:
				var hk := "0|%s|s%d|v%d|h" % [sp_name, si, vi]
				protos[hk] = fn.call(vi, true, si)
				h_list.append(hk)
				n_protos += 1
				if si >= 2:
					var mk := "0|%s|s%d|v%d|m" % [sp_name, si, vi]
					protos[mk] = fn.call(vi, false, si)
					m_list.append(mk)
					n_protos += 1
			stg_map[sname] = h_list
			if not m_list.is_empty():
				stg_map[sname + "_mid"] = m_list
			if si >= 3:
				hero_all.append_array(h_list)
				mid_all.append_array(m_list)
		by_species[sp_name] = {"stages": stg_map, "hero": hero_all, "mid": mid_all}

	for ug_name: String in UG_SPECIES:
		var ufn: Callable = ug_builders[ug_name]
		var u_list: Array = []
		for vi in 3:
			var uk := "1|%s|v%d" % [ug_name, vi]
			protos[uk] = ufn.call(vi)
			u_list.append(uk)
			n_protos += 1
		by_species[ug_name] = {"ug": u_list}

	return {
		"protos": n_protos,
		"species": builders.size() + ug_builders.size(),
		"stages": STAGES.size(),
		"ms": Time.get_ticks_msec() - t0,
	}


static func pick_stage_key(by_species: Dictionary, sp_name: String, stage_name: String, use_hero: bool, unit_r: float) -> String:
	if not by_species.has(sp_name):
		return ""
	var rec: Dictionary = by_species[sp_name]
	var stg_map: Dictionary = rec.get("stages", {})
	if stg_map.is_empty():
		var ug_l: Array = rec.get("ug", [])
		return str(ug_l[int(unit_r * ug_l.size()) % ug_l.size()]) if not ug_l.is_empty() else ""
	var list_key := stage_name
	if not use_hero and stage_name in ["juvenile", "mature", "veteran"]:
		list_key = stage_name + "_mid"
	var keys: Array = stg_map.get(list_key, [])
	if keys.is_empty():
		keys = stg_map.get(stage_name, [])
	return str(keys[int(unit_r * keys.size()) % keys.size()]) if not keys.is_empty() else ""


static func _tex(path: String, role: String, cache: Dictionary) -> Texture2D:
	var key := path + "|" + role
	if cache.has(key):
		return cache[key]
	if not FileAccess.file_exists(path):
		cache[key] = null
		return null
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> Dictionary:
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(albedo_p: String, norm_p: String, rough_p: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.12, r_lift := 0.08) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.BARK
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("wind_uv2", true)
		sm.set_shader_parameter("wind_a", wind_a)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("mode", mode_i)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("silk_back_k", silk_back)
		sm.set_shader_parameter("flip_v", false)
		var at := _tex(albedo_p, "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		var nt := _tex(norm_p, "normal", tex_cache)
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt)
			sm.set_shader_parameter("has_normal", true)
			sm.set_shader_parameter("normal_scale", n_scale)
		var rt := _tex(rough_p, "data", tex_cache)
		if rt != null:
			sm.set_shader_parameter("rough_tex", rt)
			sm.set_shader_parameter("has_rough", true)
			sm.set_shader_parameter("rough_lift", r_lift)
		return sm

	var make_fol := func(albedo_p: String, desat: float, at_thr: float, back_l: float, p_irid: Vector4, sway: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("alpha_test", at_thr)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("back_light", back_l)
		sm.set_shader_parameter("petal_irid", p_irid)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("sway_a", sway)
		sm.set_shader_parameter("sway_c", 0.0)
		sm.set_shader_parameter("sway_w", Vector3(0.0, 0.10, 0.0))
		var at := _tex(albedo_p, "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		return sm

	# --- GUILD A (STEAMY HYPERJUNGLE FLOOR) 1K PBR + IRIDESCENT + BIOLUMINESCENT MATERIALS ---
	mats["lepido_irid_bark"] = make_bark.call(
		lib_dir + "bark.lepido/albedo.jpg", lib_dir + "bark.lepido/normal.jpg", lib_dir + "bark.lepido/roughness.png",
		1.25, 1, Vector3(0.84, 1.14, 1.12), Vector3(1.26, 0.82, 1.38), 0.18, 0.026, 1.24, 0.08)
	mats["pleat_irid_column"] = make_bark.call(
		lib_dir + "organic.pleat.skin/albedo.jpg", lib_dir + "organic.pleat.skin/normal.jpg", lib_dir + "organic.pleat.skin/roughness.png",
		1.45, 1, Vector3(0.76, 1.18, 1.14), Vector3(1.28, 0.78, 1.42), 0.24, 0.030, 1.22, 0.06)
	mats["lacecap_top"] = make_bark.call(
		lib_dir + "organic.fungus.bracket/albedo.jpg", lib_dir + "organic.fungus.bracket/normal.jpg", lib_dir + "organic.fungus.bracket/roughness.png",
		1.35, 1, Vector3(0.86, 1.12, 1.18), Vector3(1.32, 0.78, 1.26), 0.76, 0.036, 1.15, 0.05)
	mats["maw_flesh"] = make_bark.call(
		lib_dir + "organic.chalicecap/albedo.jpg", lib_dir + "organic.chalicecap/normal.jpg", lib_dir + "organic.chalicecap/roughness.png",
		1.15, 1, Vector3(1.16, 0.88, 0.96), Vector3(0.88, 0.74, 1.28), 0.48, 0.034, 1.20, 0.05)
	mats["waxy_tooth"] = make_bark.call(
		lib_dir + "organic.tube.waxy/albedo.jpg", lib_dir + "organic.tube.waxy/normal.jpg", lib_dir + "organic.tube.waxy/roughness.png",
		1.25, 0, Vector3.ONE, Vector3.ONE, 0.65, 0.024, 1.02, 0.04)

	# Bioluminescent gill / spore-lure material (couples live to `sky.hour` in `rf_station_look.gd`!)
	var biolum := StandardMaterial3D.new()
	biolum.cull_mode = BaseMaterial3D.CULL_DISABLED
	biolum.vertex_color_use_as_albedo = true
	biolum.albedo_color = Color(0.88, 1.0, 0.96)
	var pleat_alb := _tex(lib_dir + "organic.pleat.skin/albedo.jpg", "albedo", tex_cache)
	var pleat_nrm := _tex(lib_dir + "organic.pleat.skin/normal.jpg", "normal", tex_cache)
	if pleat_alb != null:
		biolum.albedo_texture = pleat_alb
	if pleat_nrm != null:
		biolum.normal_enabled = true
		biolum.normal_texture = pleat_nrm
		biolum.normal_scale = 0.95
	biolum.roughness = 0.28
	biolum.emission_enabled = true
	biolum.emission = Color(0.28, 0.96, 0.82)
	biolum.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	if pleat_alb != null:
		biolum.emission_texture = pleat_alb
	biolum.emission_energy_multiplier = 1.45
	mats["biolum_gill"] = biolum

	mats["card_fractal_fin"] = make_fol.call(lib_dir + "card.frond.fractal/albedo.png", 1.35, 0.34, 0.68, Vector4(0.86, 0.56, 1.36, 0.52), 0.048)
	mats["card_spore_veil"] = make_fol.call(lib_dir + "card.vine.hanging.8/albedo.png", 1.40, 0.30, 0.82, Vector4(0.46, 1.25, 1.18, 0.58), 0.068)
	mats["card_reef_anemone"] = make_fol.call(lib_dir + "card.reef/albedo.png", 1.25, 0.34, 0.64, Vector4(1.28, 0.52, 0.88, 0.46), 0.044)
	mats["card_redvein_aroid"] = make_fol.call(lib_dir + "card.leaf.redvein/albedo.png", 1.25, 0.34, 0.58, Vector4(1.28, 0.44, 1.16, 0.50), 0.040)
	mats["card_wave_irid"] = make_fol.call(lib_dir + "card.leaf.wave/albedo.png", 1.30, 0.34, 0.56, Vector4(0.68, 0.52, 1.38, 0.54), 0.038)

	# --- GUILD B (TEMPERATE CLOUD-FOREST SKY-ISLAND) 1K PBR + MIST-TRANSLUCENT MATERIALS ---
	mats["silver_cloud_bark"] = make_bark.call(
		lib_dir + "bark.palm/albedo.jpg", lib_dir + "bark.palm/normal.jpg", lib_dir + "bark.palm/roughness.png",
		1.15, 0, Vector3.ONE, Vector3.ONE, 0.10, 0.032, 1.18, 0.14)
	mats["gnarled_juniper_bark"] = make_bark.call(
		lib_dir + "bark.juniper/albedo.jpg", lib_dir + "bark.juniper/normal.png", lib_dir + "bark.juniper/roughness.png",
		1.05, 0, Vector3.ONE, Vector3.ONE, 0.08, 0.028, 1.24, 0.16)
	mats["cloud_moss_cushion"] = make_bark.call(
		lib_dir + "surface.cushion/albedo.jpg", lib_dir + "surface.cushion/normal.jpg", lib_dir + "surface.cushion/roughness.png",
		1.10, 0, Vector3.ONE, Vector3.ONE, 0.16, 0.015, 1.16, 0.22)
	mats["hood_pleat_shell"] = make_bark.call(
		lib_dir + "organic.pleat.skin/albedo.jpg", lib_dir + "organic.pleat.skin/normal.jpg", lib_dir + "organic.pleat.skin/roughness.png",
		1.35, 1, Vector3(0.96, 1.06, 0.98), Vector3(0.84, 1.08, 1.06), 0.54, 0.040, 1.12, 0.10)
	mats["glass_saucer_waxy"] = make_bark.call(
		lib_dir + "organic.tube.waxy/albedo.jpg", lib_dir + "organic.tube.waxy/normal.jpg", lib_dir + "organic.tube.waxy/roughness.png",
		1.40, 1, Vector3(0.92, 1.12, 1.04), Vector3(1.06, 1.16, 1.12), 0.88, 0.036, 0.92, 0.03)
	mats["crown_barrel_fur"] = make_bark.call(
		lib_dir + "ground.lichen.crust/albedo.jpg", lib_dir + "ground.lichen.crust/normal.jpg", lib_dir + "ground.lichen.crust/roughness.png",
		1.25, 1, Vector3(1.04, 0.94, 1.12), Vector3(1.16, 1.08, 1.22), 0.20, 0.010, 1.22, 0.24)

	var lantern_pod := StandardMaterial3D.new()
	lantern_pod.cull_mode = BaseMaterial3D.CULL_DISABLED
	lantern_pod.vertex_color_use_as_albedo = true
	lantern_pod.albedo_color = Color(1.0, 0.92, 0.78)
	var waxy_alb := _tex(lib_dir + "organic.tube.waxy/albedo.jpg", "albedo", tex_cache)
	if waxy_alb != null:
		lantern_pod.albedo_texture = waxy_alb
	lantern_pod.roughness = 0.36
	lantern_pod.emission_enabled = true
	lantern_pod.emission = Color(0.96, 0.62, 0.18)
	lantern_pod.emission_energy_multiplier = 0.55
	mats["lantern_warm_pod"] = lantern_pod

	mats["card_hood_fan"] = make_fol.call(lib_dir + "card.palm/albedo.png", 1.25, 0.34, 0.58, Vector4(0.76, 1.08, 1.04, 0.36), 0.046)
	mats["card_glass_comb"] = make_fol.call(lib_dir + "card.frond.fractal/albedo.png", 1.45, 0.30, 0.92, Vector4(0.92, 1.22, 1.14, 0.48), 0.044)
	mats["card_fog_thread"] = make_fol.call(lib_dir + "card.beard/albedo.png", 1.20, 0.28, 0.74, Vector4(0.94, 1.06, 1.02, 0.32), 0.072)
	mats["card_cloud_broadleaf"] = make_fol.call(lib_dir + "card.broadleaf.cloud/albedo.png", 0.45, 0.36, 0.56, Vector4(0.84, 1.10, 1.06, 0.34), 0.046)
	mats["card_table_pine"] = make_fol.call(lib_dir + "card.pine/albedo.png", 1.20, 0.36, 0.44, Vector4(0.96, 1.06, 1.08, 0.30), 0.036)
	mats["card_cloud_fern"] = make_fol.call(lib_dir + "card.treefern/albedo.png", 1.15, 0.34, 0.58, Vector4(0.82, 1.12, 1.04, 0.36), 0.045)
	mats["card_highland_bloom"] = make_fol.call(lib_dir + "card.flower.bloom.highland/albedo.png", 0.0, 0.36, 0.54, Vector4(1.06, 0.94, 1.16, 0.38), 0.042)

	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if not pt.has("rf_mat"):
				continue
			var mname := str(pt["rf_mat"])
			if mats.has(mname):
				pt["material"] = mats[mname]
				pt["rf_dressed"] = true
	return mats
