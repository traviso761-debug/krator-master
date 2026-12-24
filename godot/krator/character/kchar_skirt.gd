extends RefCounted
## A SKIRT or KILT as a ring of cloth hung from the hips (the owner, 2026-12-01: "that skirt looks god awful too, lumpy
## and stiff like a diaper"). The Godot-native kilts (tools/garments/types/plate_forge.py forged_pteruges_skirt, and any
## legs piece built the same way) are a closed tube of vertices, a grid in UV, skinned half to each thigh; where the
## garment has thigh plates (tassets) the compiler wrapped the tube over them, so its REST shape bulges 4 cm at the
## thighs and tucks in below, and in a stride each half of the tube rides its thigh: bloomers. Two things are done:
##
##  1. THE VARIANT (static, once a built piece: `variant`): the piece's mesh is rebuilt with
##       - the tube's rest shape repaired: down each column the cloth never stands further out than it does anywhere
##         below it (a bulge over a hidden plate is pulled back to the line of the hem), and never closer than CLEAR to
##         what the piece itself wears beneath (its breeches, its seat); it is never moved OUT, so nothing new shows
##       - the plates the tube hid (parts rigid to one thigh, wholly inside the tube at rest) left out: they were
##         never seen, and under cloth that hangs from the hips they would cut through it
##       - a `still` mesh with the piece's own weights (a figure not simulated wears it: the tube rides the thighs as
##         before, smooth), and a `sim` mesh with the tube's leg weights given to the hips (a hanging cone)
##       - each tube vertex's place in the grid in CUSTOM2 (+1; 0 on every other vertex), for the shader
##  2. THE SIMULATION (an instance a figure: `make`, `step`): every STEP-th column and every other row a particle;
##     the cape's solver (kchar_cape.gd, tests/character/CAPES.md) closed into a ring: the waist rows driven to the
##     hips' pose, the length down each column kept exactly, neighbours round the ring and on the diagonals keeping
##     their distance, a weak pull to the hanging cone (the shape), the thighs' and shins' capsules pushing the cloth
##     out, air from the figure's own motion. The displacements go to the shader as the cape's do.
## A figure stepped as a crowd figure (KCharFigure.step_crowd_lod) wears the `still` mesh.
const CLEAR := 0.010             # metres the tube keeps from what the piece wears beneath it
const HIDE_ABOVE := 0.04         # what lies inside the tube this far above its hem and higher is left out (never seen)
const WORLD_INERTIA := 0.30
const H := 1.0 / 120.0
const MAX_STEPS := 4
const GRAVITY := 9.8
const DAMP := 0.03               # a kilt is heavier and closer than a cape: it settles
const DRAG := 0.22
const SKIN_DRAG := 0.5
const DRIVE := [1.0, 0.55, 0.14, 0.05]     # by particle row from the waist; then SHAPE
const SHAPE := 0.022             # the pull to the hanging cone below the driven rows, an iteration
const MAXD_PER_M := 1.7
const CAP_PAD := 0.024            # the legs' capsules for the cloth: the limb's radius and what it wears (breeches, a knee guard)
const OPEN := 0.08               # how far the ring may open at the hem, of its rest girth (none at the waist; at 0.45 the
                                 # columns parted round a raised thigh and it showed between them)
const BEND := 0.12               # how hard a column resists folding, an iteration
const KNEE := 0.04               # how far a fully bent knee's corner stands out of its two capsules
const TELEPORT := 0.9

var ok := false
var cols := 0                    # particles round the ring
var rows := 0                    # particle rows
var nu := 0                      # the tube's columns (the seam's twice)
var nr := 0                      # the tube's rows
var r0 := 0                      # the first particle row's tube row
var step_c := 4
var mi: MeshInstance3D = null
var mat: ShaderMaterial = null
var fig: Node = null
var sk: Skeleton3D = null
var sv: Dictionary = {}
var _rest := PackedVector3Array()
var _bone := PackedInt32Array()
var _bind: Array = []
var _w := PackedFloat32Array()
var _a := PackedVector3Array()
var _an := PackedVector3Array()
var _o := PackedVector3Array()           # per particle: its own way out, level, from the ring's centre (the hips' pose)
var _x := PackedVector3Array()
var _xp := PackedVector3Array()
var _len_v := PackedFloat32Array()
var _len_h := PackedFloat32Array()
var _len_d := PackedFloat32Array()
var _len_e := PackedFloat32Array()
var _maxd := PackedFloat32Array()
var _drive := PackedFloat32Array()
var _inw := PackedFloat32Array()         # per particle row: how far in behind the hanging cone it may go
var _nsign := 1.0
var _acc := 0.0
var _prev_xf := Transform3D()
var _has_prev := false
var _img_d: Image = null
var _img_n: Image = null
var _tex_d: ImageTexture = null
var _tex_n: ImageTexture = null
var _buf_d := PackedFloat32Array()
var _buf_n := PackedFloat32Array()
var _on := false
var wind := Vector3.ZERO
var last_ms := 0.0


# ---------------------------------------------------------------------------------------------- the variant

## the built piece's skirt: {} when it has none; else { still, sim: ArrayMesh, nu, nr, gpos: [the grid's places at rest,
## then each blend shape's], gbones, gw: 4 a grid vertex (the sim mesh's binds and weights), whole, dropped, pulled_m }
static func variant(b: Dictionary) -> Dictionary:
	if b.has("skirt"):
		return b["skirt"]
	var out := _variant(b)
	b["skirt"] = out
	return out


static func _find(par: Array, a: int) -> int:
	while int(par[a]) != a:
		par[a] = par[int(par[a])]
		a = int(par[a])
	return a


static func _variant(b: Dictionary) -> Dictionary:
	var src := b.get("mesh") as ArrayMesh
	var skin := b.get("skin") as Skin
	if src == null or skin == null or src.get_surface_count() != 1:
		return {}
	var arr := src.surface_get_arrays(0)
	if arr[Mesh.ARRAY_TEX_UV] == null or arr[Mesh.ARRAY_BONES] == null or arr[Mesh.ARRAY_INDEX] == null:
		return {}
	var P: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var nv := P.size()
	if nv < 400:
		return {}
	var per := bones.size() / nv
	# the parts: vertices joined by triangles, the same place counted once
	var weld := {}
	var wid := PackedInt32Array()
	wid.resize(nv)
	for i in nv:
		var k := Vector3i((P[i] * 10000.0).round())
		if not weld.has(k):
			weld[k] = weld.size()
		wid[i] = weld[k]
	var par: Array = []
	par.resize(weld.size())
	for i in par.size():
		par[i] = i
	for t in range(0, idx.size(), 3):
		var ra := _find(par, wid[idx[t]])
		par[_find(par, wid[idx[t + 1]])] = ra
		par[_find(par, wid[idx[t + 2]])] = ra
	var comp := {}
	var root_of := PackedInt32Array()
	root_of.resize(nv)
	for i in nv:
		var rt := _find(par, wid[i])
		root_of[i] = rt
		if not comp.has(rt):
			comp[rt] = []
		(comp[rt] as Array).append(i)
	# the hip joints' height at rest (a skirt's hem hangs well below them; a trouser's seat does not)
	var hip_y := -1.0
	for k in skin.get_bind_count():
		if String(skin.get_bind_name(k)).ends_with("LeftUpLeg"):
			hip_y = skin.get_bind_pose(k).affine_inverse().origin.y
	if hip_y < 0.0:
		return {}
	# the tube: the largest part that is a closed grid in UV round the body's axis, long enough to be a skirt
	var tube_root := -1
	var g := PackedInt32Array()
	var t_nu := 0
	var t_nr := 0
	for rt_v: Variant in comp:
		var vs: Array = comp[rt_v]
		if vs.size() < 200 or vs.size() <= g.size():
			continue
		var us := {}
		var vv := {}
		for i: int in vs:
			us[snappedf(uv[i].x, 0.001)] = true
			vv[snappedf(uv[i].y, 0.001)] = true
		if us.size() < 24 or vv.size() < 8 or us.size() * vv.size() != vs.size():
			continue
		var ul: Array = us.keys()
		var vl: Array = vv.keys()
		ul.sort()
		vl.sort()
		var ui := {}
		var vi := {}
		for q in ul.size():
			ui[ul[q]] = q
		for q in vl.size():
			vi[vl[q]] = q
		var gg := PackedInt32Array()
		gg.resize(vs.size())
		gg.fill(-1)
		for i: int in vs:
			gg[int(vi[snappedf(uv[i].y, 0.001)]) * ul.size() + int(ui[snappedf(uv[i].x, 0.001)])] = i
		if gg.has(-1):
			continue
		var cn := ul.size()
		var rn := vl.size()
		# the top row first
		if P[gg[0]].y < P[gg[(rn - 1) * cn]].y:
			var fl := PackedInt32Array()
			for r in range(rn - 1, -1, -1):
				fl.append_array(gg.slice(r * cn, (r + 1) * cn))
			gg = fl
		var closed := true
		for r in rn:
			if P[gg[r * cn]].distance_to(P[gg[r * cn + cn - 1]]) > 0.003:
				closed = false
				break
		if not closed:
			continue
		var top := _row_mean(P, gg, 0, cn)
		var hem := _row_mean(P, gg, rn - 1, cn)
		var hem_r := 0.0
		for c in cn:
			hem_r += Vector2(P[gg[(rn - 1) * cn + c]].x - hem.x, P[gg[(rn - 1) * cn + c]].z - hem.z).length() / float(cn)
		if top.y - hem.y < 0.20 or absf(hem.x) > 0.04 or hem_r < 0.12 or top.y < hip_y - 0.05 or hem.y > hip_y - 0.16:
			continue
		tube_root = int(rt_v)
		g = gg
		t_nu = cn
		t_nr = rn
	if tube_root < 0:
		return {}
	var in_tube := PackedByteArray()
	in_tube.resize(nv)
	for i in g:
		in_tube[i] = 1
	# the bind names (the tube's leg weights go to the hips; a part rigid to one thigh is a plate)
	var names: Array = []
	var hips_bind := -1
	for k in skin.get_bind_count():
		var bn := String(skin.get_bind_name(k))
		names.append(bn)
		if bn == "Hips":
			hips_bind = k
	if hips_bind < 0:
		return {}
	# the plates the tube hides: rigid to one thigh, within the tube at rest
	var top0 := _row_mean(P, g, 0, t_nu)
	var hem0 := _row_mean(P, g, t_nr - 1, t_nu)
	var drop := {}
	var dropped := 0
	for rt_v: Variant in comp:
		if int(rt_v) == tube_root:
			continue
		var vs: Array = comp[rt_v]
		if vs.size() > 400:
			continue
		var one := -1
		var rigid := true
		for i: int in vs:
			var hb := -1
			var hw := 0.0
			for q in per:
				if wts[i * per + q] > hw:
					hw = wts[i * per + q]
					hb = bones[i * per + q]
			if hw < 0.97 or (one >= 0 and hb != one):
				rigid = false
				break
			one = hb
		if not rigid or one < 0 or one >= names.size() or not String(names[one]).contains("UpLeg"):
			continue
		var inside := 0
		for i: int in vs:
			var p := P[i]
			if p.y > top0.y or p.y < hem0.y:
				continue
			var cc := _centre(top0, hem0, p.y)
			var pr := Vector2(p.x - cc.x, p.z - cc.y)
			if pr.length() <= _tube_radius(P, g, t_nu, t_nr, top0, hem0, p.y, pr.angle()) + 0.004:
				inside += 1
		if inside * 100 >= vs.size() * 85:
			drop[int(rt_v)] = true
			dropped += 1
	var under := PackedInt32Array()
	for i in nv:
		if in_tube[i] == 0 and not drop.has(root_of[i]):
			under.append(i)
	# the rest shape repaired, in the base and in each whole blend shape
	var whole: bool = bool(b.get("whole", false))
	var new_arr := arr.duplicate()
	var pulled := [0.0]
	var Pn := _repair(P, g, t_nu, t_nr, under, pulled)
	# what the piece wears under its tube (breeches, a seat band) is kept inside it: the owner, 2026-12-03, Kiri's mail
	# skirt, a band under the tube standing 1-7 cm out through its top (a ragged white-and-silver edge below the belt)
	var tuck := _tuck_parts(Pn, g, t_nu, t_nr, under, root_of)
	var tucked := [0.0]
	Pn = _tuck(Pn, g, t_nu, t_nr, under, root_of, tuck, tucked)
	new_arr[Mesh.ARRAY_VERTEX] = Pn
	if arr[Mesh.ARRAY_NORMAL] != null:
		new_arr[Mesh.ARRAY_NORMAL] = _tube_normals(Pn, arr[Mesh.ARRAY_NORMAL], g, t_nu, t_nr)
	var gpos: Array = [_pick_grid(Pn, g)]
	var bs_src: Array = src.surface_get_blend_shape_arrays(0)
	var bs_new: Array = []
	for sh_v: Variant in bs_src:
		var sh: Array = sh_v
		var out_sh := []
		out_sh.resize(Mesh.ARRAY_MAX)
		var sp: PackedVector3Array = sh[Mesh.ARRAY_VERTEX]
		var sn = sh[Mesh.ARRAY_NORMAL]
		if whole and sp.size() == nv:
			var dummy := [0.0]
			var spn := _repair(sp, g, t_nu, t_nr, under, dummy)
			spn = _tuck(spn, g, t_nu, t_nr, under, root_of, tuck, dummy)
			out_sh[Mesh.ARRAY_VERTEX] = spn
			out_sh[Mesh.ARRAY_NORMAL] = _tube_normals(spn, sn, g, t_nu, t_nr) if sn != null else null
			gpos.append(_pick_grid(spn, g))
		else:
			out_sh[Mesh.ARRAY_VERTEX] = sp
			out_sh[Mesh.ARRAY_NORMAL] = sn
			gpos.append(_pick_grid(sp, g))
		if sh[Mesh.ARRAY_TANGENT] != null:
			out_sh[Mesh.ARRAY_TANGENT] = sh[Mesh.ARRAY_TANGENT]
		bs_new.append(out_sh)
	# each vertex's rest height and distance from the axis (KCharFigure._build), and its place in the grid
	var c1 := PackedFloat32Array()
	c1.resize(nv * 2)
	for i in nv:
		c1[i * 2] = Pn[i].y
		c1[i * 2 + 1] = Vector2(Pn[i].x, Pn[i].z).length()
	new_arr[Mesh.ARRAY_CUSTOM1] = c1
	var c2 := PackedFloat32Array()
	c2.resize(nv * 2)
	c2.fill(0.0)
	for r in t_nr:
		for c in t_nu:
			var v := g[r * t_nu + c]
			c2[v * 2] = float(c) / float(t_nu - 1) + 1.0
			c2[v * 2 + 1] = float(r) / float(t_nr - 1) + 1.0
	new_arr[Mesh.ARRAY_CUSTOM2] = c2
	# what the tube covers is never seen, and moves otherwise than the tube does (the breeches' tops ride the thighs, the
	# tube the hips: on Kiri they came through at the front in a step): a triangle of the piece's other parts lying wholly
	# inside the tube and above its hem by HIDE_ABOVE is left out
	var covered := PackedByteArray()
	covered.resize(nv)
	var TT := _radius_table(Pn, g, t_nu, t_nr)
	var hem_y := float((TT["ys"] as PackedFloat32Array)[t_nr - 1])
	for i in under:
		var p := Pn[i]
		if p.y < hem_y + HIDE_ABOVE:
			continue
		var tr := _tube_r_at(TT, p)
		if tr < 0.0:
			continue
		var cc := _centre(TT["top"], TT["hem"], p.y)
		if Vector2(p.x - cc.x, p.z - cc.y).length() <= tr - 0.002:
			covered[i] = 1
	var hidden := 0
	var ni := PackedInt32Array()
	for t in range(0, idx.size(), 3):
		if drop.has(root_of[idx[t]]):
			continue
		if covered[idx[t]] == 1 and covered[idx[t + 1]] == 1 and covered[idx[t + 2]] == 1:
			hidden += 1
			continue
		ni.append(idx[t])
		ni.append(idx[t + 1])
		ni.append(idx[t + 2])
	if ni.size() != idx.size():
		new_arr[Mesh.ARRAY_INDEX] = ni
	var flags: int = src.surface_get_format(0) & ~((1 << Mesh.ARRAY_MAX) - 1)
	flags &= ~(Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
	flags |= Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	var still := _mesh(src, new_arr, bs_new, flags)
	# the sim mesh: the tube's leg weights to the hips
	var sb := bones.duplicate()
	var sw := wts.duplicate()
	for i in g:
		var legs := 0.0
		var hip_q := -1
		var leg_q := -1
		for q in per:
			var k := i * per + q
			var bn := String(names[sb[k]]) if sb[k] < names.size() else ""
			if bn == "Hips":
				hip_q = q
			elif bn.contains("Leg") and sw[k] > 0.0:
				legs += sw[k]
				sw[k] = 0.0
				if leg_q < 0:
					leg_q = q
		if legs > 0.0:
			if hip_q >= 0:
				sw[i * per + hip_q] += legs
			else:
				sb[i * per + leg_q] = hips_bind
				sw[i * per + leg_q] = legs
	var sim_arr := new_arr.duplicate()
	sim_arr[Mesh.ARRAY_BONES] = sb
	sim_arr[Mesh.ARRAY_WEIGHTS] = sw
	var sim := _mesh(src, sim_arr, bs_new, flags)
	# the grid's four heaviest binds in the sim mesh
	var gbones := PackedInt32Array()
	var gw := PackedFloat32Array()
	for v in g:
		var best: Array = []
		for q in per:
			best.append([sw[v * per + q], sb[v * per + q]])
		best.sort_custom(func(a, b2): return float(a[0]) > float(b2[0]))
		var tot := 0.0
		for q in 4:
			tot += float(best[q][0]) if q < best.size() else 0.0
		for q in 4:
			gw.append((float(best[q][0]) / maxf(tot, 1e-6)) if q < best.size() else 0.0)
			gbones.append(int(best[q][1]) if q < best.size() else 0)
	return {"still": still, "sim": sim, "nu": t_nu, "nr": t_nr, "gpos": gpos, "gbones": gbones, "gw": gw, "whole": whole,
		"dropped": dropped, "pulled_m": float(pulled[0]), "tucked_m": float(tucked[0]), "tucked_parts": tuck.size(), "hidden_tris": hidden}


static func _mesh(src: ArrayMesh, arr: Array, bs: Array, flags: int) -> ArrayMesh:
	var m := ArrayMesh.new()
	m.blend_shape_mode = src.blend_shape_mode
	for k in src.get_blend_shape_count():
		m.add_blend_shape(src.get_blend_shape_name(k))
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, bs, {}, flags)
	m.surface_set_material(0, src.surface_get_material(0))
	m.surface_set_name(0, src.surface_get_name(0))
	return m


static func _pick_grid(P: PackedVector3Array, g: PackedInt32Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(g.size())
	for q in g.size():
		out[q] = P[g[q]]
	return out


static func _row_mean(P: PackedVector3Array, g: PackedInt32Array, r: int, cn: int) -> Vector3:
	var s := Vector3.ZERO
	for c in cn - 1:
		s += P[g[r * cn + c]]
	return s / float(cn - 1)


## the tube's axis at a height: (x, z)
static func _centre(top: Vector3, hem: Vector3, y: float) -> Vector2:
	var t := clampf((top.y - y) / maxf(top.y - hem.y, 1e-4), 0.0, 1.0)
	return Vector2(lerpf(top.x, hem.x, t), lerpf(top.z, hem.z, t))


## the tube's radius at a height and an angle (the nearest row's nearest column)
static func _tube_radius(P: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int, top: Vector3, hem: Vector3, y: float, ang: float) -> float:
	var br := 0
	var bd := INF
	for r in rn:
		var d := absf(P[g[r * cn]].y - y)
		if d < bd:
			bd = d
			br = r
	var best := 0.0
	var ba := INF
	for c in cn - 1:
		var p := P[g[br * cn + c]]
		var cc := _centre(top, hem, p.y)
		var pr := Vector2(p.x - cc.x, p.z - cc.y)
		var da := absf(angle_difference(pr.angle(), ang))
		if da < ba:
			ba = da
			best = pr.length()
	return best


## the tube's rest shape repaired: returns the positions; pulled[0] the furthest any vertex came in
static func _repair(P: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int, under: PackedInt32Array, pulled: Array) -> PackedVector3Array:
	var out := P.duplicate()
	var top := _row_mean(P, g, 0, cn)
	var hem := _row_mean(P, g, rn - 1, cn)
	# what the piece wears beneath: the furthest out in each cell of (height, angle)
	const AB := 48
	const YB := 0.02
	var bins := {}
	for i in under:
		var p := P[i]
		if p.y > top.y + 0.04 or p.y < hem.y - 0.04:
			continue
		var cc := _centre(top, hem, p.y)
		var pr := Vector2(p.x - cc.x, p.z - cc.y)
		var key := Vector2i(int(floor(p.y / YB)), posmod(int(floor(pr.angle() / TAU * float(AB))), AB))
		bins[key] = maxf(float(bins.get(key, 0.0)), pr.length())
	var rho := PackedFloat32Array()
	var want := PackedFloat32Array()
	var inner := PackedFloat32Array()
	rho.resize(cn * rn)
	want.resize(cn * rn)
	inner.resize(cn * rn)
	for c in cn:
		for r in rn:
			var p := P[g[r * cn + c]]
			var cc := _centre(top, hem, p.y)
			var pr := Vector2(p.x - cc.x, p.z - cc.y)
			rho[r * cn + c] = pr.length()
			var yb := int(floor(p.y / YB))
			var ab := int(floor(pr.angle() / TAU * float(AB)))
			var inn := 0.0
			for dy in range(-1, 2):
				for da in range(-1, 2):
					inn = maxf(inn, float(bins.get(Vector2i(yb + dy, posmod(ab + da, AB)), 0.0)))
			inner[r * cn + c] = inn
		# never further out than anywhere below
		var run := INF
		for r in range(rn - 1, -1, -1):
			run = minf(run, rho[r * cn + c])
			want[r * cn + c] = minf(rho[r * cn + c], maxf(run, inner[r * cn + c] + CLEAR))
	# how far each comes in, smoothed round the ring and down the column (a cut edge would show as a crease)
	var pull := PackedFloat32Array()
	pull.resize(cn * rn)
	for q in cn * rn:
		pull[q] = rho[q] - want[q]
	for it in 2:
		var nx := pull.duplicate()
		for r in rn:
			for c in cn:
				var cl := (c - 1) if c > 0 else (cn - 2)
				var cr := (c + 1) if c < cn - 1 else 1
				var ru := maxi(r - 1, 0)
				var rd := mini(r + 1, rn - 1)
				nx[r * cn + c] = 0.4 * pull[r * cn + c] + 0.2 * (pull[r * cn + cl] + pull[r * cn + cr]) + 0.1 * (pull[ru * cn + c] + pull[rd * cn + c])
		pull = nx
	for r in rn:
		for c in cn:
			var q := r * cn + c
			var pl := clampf(pull[q], 0.0, maxf(rho[q] - (inner[q] + CLEAR * 0.6), 0.0))
			if pl <= 1e-5:
				continue
			pulled[0] = maxf(float(pulled[0]), pl)
			var v := g[q]
			var p := P[v]
			var cc := _centre(top, hem, p.y)
			var pr := Vector2(p.x - cc.x, p.z - cc.y)
			var k := (rho[q] - pl) / maxf(rho[q], 1e-5)
			out[v] = Vector3(cc.x + pr.x * k, p.y, cc.y + pr.y * k)
	return out


## the tube's normals from its grid (the rest of the mesh keeps its own)
const TUCK_AB := 48               # the angle bins of the tube's radius table


## the tube's radius by row and angle bin (each empty bin from its nearest filled one round the ring), each row's height,
## and the tube's top and hem
static func _radius_table(P: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int) -> Dictionary:
	var top := _row_mean(P, g, 0, cn)
	var hem := _row_mean(P, g, rn - 1, cn)
	var tab := PackedFloat32Array()
	tab.resize(rn * TUCK_AB)
	tab.fill(-1.0)
	var ys := PackedFloat32Array()
	ys.resize(rn)
	for r in rn:
		ys[r] = _row_mean(P, g, r, cn).y
		for c in cn - 1:
			var p := P[g[r * cn + c]]
			var cc := _centre(top, hem, p.y)
			var pr := Vector2(p.x - cc.x, p.z - cc.y)
			var b := posmod(int(floor(pr.angle() / TAU * float(TUCK_AB))), TUCK_AB)
			tab[r * TUCK_AB + b] = maxf(tab[r * TUCK_AB + b], pr.length())
		for b in TUCK_AB:
			if tab[r * TUCK_AB + b] >= 0.0:
				continue
			for k in range(1, TUCK_AB / 2 + 1):
				var v := maxf(tab[r * TUCK_AB + posmod(b + k, TUCK_AB)], tab[r * TUCK_AB + posmod(b - k, TUCK_AB)])
				if v >= 0.0:
					tab[r * TUCK_AB + b] = v
					break
	return {"tab": tab, "ys": ys, "top": top, "hem": hem, "rn": rn}


## the tube's radius at a point's height and bearing (-1: not within the tube's height)
static func _tube_r_at(T: Dictionary, p: Vector3) -> float:
	var ys: PackedFloat32Array = T["ys"]
	var tab: PackedFloat32Array = T["tab"]
	var rn: int = T["rn"]
	if p.y > ys[0] + 0.01 or p.y < ys[rn - 1]:
		return -1.0
	var cc := _centre(T["top"], T["hem"], p.y)
	var b := posmod(int(floor(Vector2(p.x - cc.x, p.z - cc.y).angle() / TAU * float(TUCK_AB))), TUCK_AB)
	if p.y >= ys[0]:
		return tab[b]
	for r in rn - 1:
		if p.y <= ys[r] and p.y >= ys[r + 1]:
			var f := (ys[r] - p.y) / maxf(ys[r] - ys[r + 1], 1e-5)
			return lerpf(tab[r * TUCK_AB + b], tab[(r + 1) * TUCK_AB + b], f)
	return -1.0


## the parts under the tube that cross it (to be tucked in): every part within the tube's height but one that lies wholly
## outside it with room to spare and is short (a belt drawn over the kilt)
static func _tuck_parts(P: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int, under: PackedInt32Array, root_of: PackedInt32Array) -> Dictionary:
	var T := _radius_table(P, g, cn, rn)
	var lo := {}
	var n := {}
	var bins := {}                                   # the angle bins round the body each part reaches
	for i in under:
		var p := P[i]
		var tr := _tube_r_at(T, p)
		if tr < 0.0:
			continue
		var cc := _centre(T["top"], T["hem"], p.y)
		var pr := Vector2(p.x - cc.x, p.z - cc.y)
		var out := pr.length() - tr
		var rt := root_of[i]
		lo[rt] = minf(float(lo.get(rt, INF)), out)
		n[rt] = int(n.get(rt, 0)) + (1 if out > -CLEAR else 0)
		if not bins.has(rt):
			bins[rt] = {}
		(bins[rt] as Dictionary)[posmod(int(floor(pr.angle() / TAU * float(TUCK_AB))), TUCK_AB)] = true
	var parts := {}
	for rt in n:
		if int(n[rt]) == 0:
			continue                                         # already inside by CLEAR everywhere
		if float(lo[rt]) > 0.004:
			continue                                         # wholly outside: worn over the kilt (a belt, a sash)
		# a ring round the body (a seat band, the breeches' top) is worn under the kilt; a part that reaches only some of the
		# way round (a quiver at the hip, a panel, a rag) is worn over it whatever it crosses: those are left as built
		if (bins[rt] as Dictionary).size() < int(TUCK_AB * 0.7):
			continue
		parts[rt] = true
	return parts


## the tucked parts' vertices brought within CLEAR inside the tube (toward the tube's axis, level); tucked[0] the most moved
static func _tuck(P: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int, under: PackedInt32Array, root_of: PackedInt32Array, parts: Dictionary, tucked: Array) -> PackedVector3Array:
	if parts.is_empty():
		return P
	var T := _radius_table(P, g, cn, rn)
	var out := P.duplicate()
	for i in under:
		if not parts.has(root_of[i]):
			continue
		var p := P[i]
		var tr := _tube_r_at(T, p)
		if tr < 0.0:
			continue
		var cc := _centre(T["top"], T["hem"], p.y)
		var pr := Vector2(p.x - cc.x, p.z - cc.y)
		var l := pr.length()
		var cap := maxf(tr - CLEAR, 0.02)
		if l > cap and l > 1e-5:
			tucked[0] = maxf(float(tucked[0]), l - cap)
			pr *= cap / l
			out[i] = Vector3(cc.x + pr.x, p.y, cc.y + pr.y)
	return out


static func _tube_normals(P: PackedVector3Array, N0: PackedVector3Array, g: PackedInt32Array, cn: int, rn: int) -> PackedVector3Array:
	var out := N0.duplicate()
	var agree := 0
	var nn: Array = []
	nn.resize(cn * rn)
	for r in rn:
		for c in cn:
			var cl := (c - 1) if c > 0 else (cn - 2)
			var cr := (c + 1) if c < cn - 1 else 1
			var ru := maxi(r - 1, 0)
			var rd := mini(r + 1, rn - 1)
			var n := (P[g[r * cn + cr]] - P[g[r * cn + cl]]).cross(P[g[rd * cn + c]] - P[g[ru * cn + c]])
			n = n.normalized() if n.length_squared() > 1e-14 else N0[g[r * cn + c]]
			nn[r * cn + c] = n
			agree += 1 if n.dot(N0[g[r * cn + c]]) >= 0.0 else -1
	var sgn := 1.0 if agree >= 0 else -1.0
	for q in cn * rn:
		out[g[q]] = (nn[q] as Vector3) * sgn
	return out


# ------------------------------------------------------------------------------------------- the simulation

## a worn skirt's simulation, or null (no shader on the piece, a grid the particles do not divide)
static func make(p_fig: Node, p_mi: MeshInstance3D, p_sv: Dictionary) -> RefCounted:
	var c: RefCounted = (load("res://krator/character/kchar_skirt.gd") as GDScript).new()
	c.call("_setup", p_fig, p_mi, p_sv)
	return c if bool(c.get("ok")) else null


## the mesh changed with the blend shapes' weights kept (MeshInstance3D.mesh zeroes them)
static func swap(p_mi: MeshInstance3D, mesh: Mesh) -> void:
	if p_mi.mesh == mesh:
		return
	var vals: Array = []
	for k in p_mi.get_blend_shape_count():
		vals.append(p_mi.get_blend_shape_value(k))
	var ov: Array = []
	for s in p_mi.get_surface_override_material_count():
		ov.append(p_mi.get_surface_override_material(s))
	p_mi.mesh = mesh
	for k in mini(vals.size(), p_mi.get_blend_shape_count()):
		p_mi.set_blend_shape_value(k, float(vals[k]))
	for s in mini(ov.size(), p_mi.get_surface_override_material_count()):
		if p_mi.get_surface_override_material(s) != ov[s]:
			p_mi.set_surface_override_material(s, ov[s])


func _setup(p_fig: Node, p_mi: MeshInstance3D, p_sv: Dictionary) -> void:
	fig = p_fig
	mi = p_mi
	sv = p_sv
	sk = fig.get("skeleton")
	if mi == null or mi.skin == null or sk == null or sv.is_empty():
		return
	mat = mi.get_surface_override_material(0) as ShaderMaterial
	if mat == null:
		return
	nu = int(sv["nu"])
	nr = int(sv["nr"])
	step_c = 0
	for s: int in [4, 3, 5, 2, 6]:
		if (nu - 1) % s == 0 and (nu - 1) / s >= 10 and (nu - 1) / s <= 26:
			step_c = s
			break
	if step_c == 0:
		return
	cols = (nu - 1) / step_c
	r0 = (nr - 1) % 2
	rows = (nr - 1 - r0) / 2 + 1
	if rows < 4:
		return
	# the particles' rest: the grid's places under this figure's blend shapes
	var gpos: Array = sv["gpos"]
	var base: PackedVector3Array = gpos[0]
	var bw: Array = []
	var wsum := 0.0
	for k in mini(gpos.size() - 1, mi.get_blend_shape_count()):
		bw.append(mi.get_blend_shape_value(k))
		wsum += float(bw[k])
	var whole: bool = bool(sv.get("whole", false))
	var gb: PackedInt32Array = sv["gbones"]
	var gwt: PackedFloat32Array = sv["gw"]
	for r in rows:
		for c in cols:
			var q := (r0 + r * 2) * nu + c * step_c
			var p := base[q] * ((1.0 - wsum) if whole else 1.0)
			for k in bw.size():
				if float(bw[k]) != 0.0:
					p += (gpos[k + 1] as PackedVector3Array)[q] * float(bw[k])
			_rest.append(p)
			for w4 in 4:
				var bind := gb[q * 4 + w4]
				var bone := -1
				if bind < mi.skin.get_bind_count():
					var bn := mi.skin.get_bind_name(bind)
					bone = sk.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(bind)
				_bone.append(bone)
				_bind.append(mi.skin.get_bind_pose(bind) if bone >= 0 else Transform3D())
				_w.append(gwt[q * 4 + w4] if bone >= 0 else 0.0)
	var n := cols * rows
	_a.resize(n)
	_an.resize(n)
	_o.resize(n)
	_x.resize(n)
	_xp.resize(n)
	_len_v.resize(n)
	_len_h.resize(n)
	_len_d.resize(n)
	_len_e.resize(n)
	_maxd.resize(rows)
	_drive.resize(rows)
	_inw.resize(rows)
	var down := 0.0
	for r in rows:
		if r > 0:
			var dsum := 0.0
			for c in cols:
				dsum += _rest[r * cols + c].distance_to(_rest[(r - 1) * cols + c])
			down += dsum / float(cols)
		_maxd[r] = down * MAXD_PER_M
		_drive[r] = float(DRIVE[r]) if r < DRIVE.size() else SHAPE
		_inw[r] = lerpf(0.004, 0.6, smoothstep(0.10, 0.30, down))
		for c in cols:
			var i := r * cols + c
			var rt := r * cols + (c + 1) % cols
			_len_v[i] = _rest[i].distance_to(_rest[i - cols]) if r > 0 else 0.0
			_len_h[i] = _rest[i].distance_to(_rest[rt])
			_len_d[i] = _rest[i].distance_to(_rest[rt + cols]) if r < rows - 1 else 0.0
			_len_e[i] = _rest[i].distance_to(_rest[(r + 1) * cols + (c + cols - 1) % cols]) if r < rows - 1 else 0.0
	# which way the grid's normal is "out"
	var mid := (rows / 2) * cols
	var nrm := (_rest[mid + 1] - _rest[mid + cols - 1]).cross(_rest[mid + cols] - _rest[mid - cols]).normalized()
	var ctr := Vector3.ZERO
	for c in cols:
		ctr += _rest[mid + c] / float(cols)
	_nsign = 1.0 if nrm.dot(_rest[mid] - ctr) >= 0.0 else -1.0
	var tn := (cols + 1) * nr
	_buf_d.resize(tn * 3)
	_buf_n.resize(tn * 3)
	_buf_d.fill(0.0)
	_buf_n.fill(0.0)
	_img_d = Image.create_from_data(cols + 1, nr, false, Image.FORMAT_RGBF, _buf_d.to_byte_array())
	_img_n = Image.create_from_data(cols + 1, nr, false, Image.FORMAT_RGBF, _buf_n.to_byte_array())
	_tex_d = ImageTexture.create_from_image(_img_d)
	_tex_n = ImageTexture.create_from_image(_img_n)
	ok = true


## the simulation off: the still mesh, riding the thighs
func off() -> void:
	if not ok or not is_instance_valid(mi):
		return
	if _on:
		_on = false
		swap(mi, sv["still"])
		mat.set_shader_parameter("kcape_wh", Vector3(float(cols + 1), float(nr), 0.0))
	_has_prev = false


func _animated() -> void:
	var cache := {}
	var n := cols * rows
	for i in n:
		var p := Vector3.ZERO
		for q in 4:
			var wq := _w[i * 4 + q]
			if wq <= 0.0:
				continue
			var b := _bone[i * 4 + q]
			var m: Transform3D
			if cache.has(b):
				m = cache[b]
			else:
				m = sk.get_bone_global_pose(b) * (_bind[i * 4 + q] as Transform3D)
				cache[b] = m
			p += (m * _rest[i]) * wq
		_a[i] = p
	for r in rows:
		var ctr := Vector3.ZERO
		for c in cols:
			ctr += _a[r * cols + c]
		ctr /= float(cols)
		for c in cols:
			var i := r * cols + c
			var ow := _a[i] - ctr
			ow.y = 0.0
			_o[i] = ow.normalized() if ow.length_squared() > 1e-10 else Vector3.BACK
			var l := _a[r * cols + (c + cols - 1) % cols]
			var rt := _a[r * cols + (c + 1) % cols]
			var u := _a[i - cols] if r > 0 else _a[i]
			var d := _a[i + cols] if r < rows - 1 else _a[i]
			var nn := (rt - l).cross(d - u)
			_an[i] = (nn.normalized() if nn.length_squared() > 1e-12 else Vector3.BACK) * _nsign


## a frame: dt seconds; caps: [{a, b: Vector3, r: float}] the thighs and shins in the skeleton's space
func step(dt: float, caps: Array) -> void:
	# (a figure posed before it is in a scene, PlayerAvatar.spawn_figure_from_preset's first frame: no world to swing in yet)
	if not ok or not is_instance_valid(mi) or sk == null or not sk.is_inside_tree():
		return
	var t0 := Time.get_ticks_usec()
	if not _on:
		_on = true
		swap(mi, sv["sim"])
		mat.set_shader_parameter("kcape_d", _tex_d)
		mat.set_shader_parameter("kcape_n", _tex_n)
	_animated()
	var n := cols * rows
	var xf := sk.global_transform
	var air := Vector3.ZERO
	if not _has_prev:
		for i in n:
			_x[i] = _a[i]
			_xp[i] = _a[i]
		_has_prev = true
		_acc = 0.0
	else:
		var m := xf.affine_inverse() * _prev_xf
		if m.origin.length() > TELEPORT:
			for i in n:
				_x[i] = _a[i]
				_xp[i] = _a[i]
		else:
			var mk := Transform3D().interpolate_with(m, WORLD_INERTIA)
			for i in n:
				_x[i] = mk * _x[i]
				_xp[i] = mk * _xp[i]
			if dt > 1e-5:
				air = m.origin / dt
	_prev_xf = xf
	air += xf.basis.inverse() * wind
	_acc = minf(_acc + dt, H * float(MAX_STEPS))
	var seated: Dictionary = fig.call("_seated_shelf") if (fig != null and fig.has_method("_seated_shelf")) else {}
	var seat_on: bool = bool(seated.get("on", false))
	while _acc >= H:
		_acc -= H
		for i in range(cols, n):
			var v := (_x[i] - _xp[i]) * (1.0 - DAMP)
			var rel := air - v / H
			var nrm := _an[i]
			var on := rel.dot(nrm)
			var acc := Vector3(0.0, -GRAVITY, 0.0) + nrm * (DRAG * on * absf(on)) + rel * SKIN_DRAG
			_xp[i] = _x[i]
			_x[i] = _x[i] + v + acc * (H * H)
		for it in 2:
			# round the ring and on the diagonals
			for r in range(1, rows):
				for c in cols:
					var i := r * cols + c
					var rt := r * cols + (c + 1) % cols
					# (round the ring the cloth may open a little toward the hem)
					var sl := 1.0 + OPEN * float(r) / float(rows - 1)
					_pair_open(i, rt, _len_h[i], 0.5, sl)
					if r < rows - 1:
						_pair_open(i, rt + cols, _len_d[i], 0.25, sl)
						_pair_open(i, (r + 1) * cols + (c + cols - 1) % cols, _len_e[i], 0.25, sl)
						# a column does not fold on itself: the particle above to the one below (bending)
						_pair(i - cols, i + cols, _len_v[i] + _len_v[i + cols], BEND)
			# the hips' pose at the waist, the hanging cone below it (weakly), the clamps
			for r in rows:
				var dr := _drive[r]
				var md := _maxd[r]
				var iw := _inw[r]
				for c in cols:
					var i := r * cols + c
					if dr >= 1.0:
						_x[i] = _a[i]
						continue
					var p := _x[i].lerp(_a[i], dr)
					var off_a := p - _a[i]
					var ol := off_a.length()
					if ol > md and ol > 1e-6:
						off_a *= md / ol
						p = _a[i] + off_a
					var inw := off_a.dot(_an[i])
					if inw < -iw:
						p -= _an[i] * (inw + iw)
					_x[i] = p
			# the legs: a tapered capsule each, a bent knee's corner standing out of the two (kc_push's KNEE)
			for cp_v: Variant in caps:
				var cp: Dictionary = cp_v
				var ca: Vector3 = cp["a"]
				var ab: Vector3 = (cp["b"] as Vector3) - ca
				var lsq := maxf(ab.length_squared(), 1e-9)
				var abn := ab / sqrt(lsq)
				var cup := Vector3.UP - abn * abn.y
				cup = cup.normalized() if cup.length_squared() > 0.01 else Vector3.ZERO
				var ra := float(cp.get("ra", cp["r"])) + CAP_PAD
				var rb := float(cp.get("rb", cp["r"])) + CAP_PAD
				var kb := KNEE * float(cp.get("bend", 0.0))
				var shin := bool(cp.get("shin", false))
				var rmax := maxf(ra, rb) + kb
				for i in range(cols, n):
					var p := _x[i]
					var t := clampf((p - ca).dot(ab) / lsq, 0.0, 1.0)
					var d := p - (ca + ab * t)
					var dl := d.length_squared()
					if dl >= rmax * rmax or dl < 1e-10:
						continue
					var rr := lerpf(ra, rb, t) + kb * ((1.0 - smoothstep(0.0, 0.3, t)) if shin else smoothstep(0.7, 1.0, t))
					# along its own way out a particle is never BEHIND a leg (the ring holds both legs: cloth that got
					# behind one, in a turn or a kick, comes back to its front, whatever the way there)
					# (the way out is taken square to the limb; as the limb comes to point along it, a thigh raised to level
					# in front, a shin kicked up behind, the limb's own top takes its place: cloth lies ON a raised limb)
					var op := _o[i] - abn * _o[i].dot(abn)
					var e := (op + cup * maxf(0.0, 0.7 - op.length())).normalized()
					var so := d.dot(e)
					if so < 0.0:
						var lat2 := dl - so * so
						if lat2 < rr * rr:
							_x[i] = p + e * (sqrt(rr * rr - lat2) - so)
							_xp[i] = _xp[i].lerp(_x[i], 0.35)
					elif dl < rr * rr:
						_x[i] = p + d * (rr / sqrt(dl) - 1.0)
						_xp[i] = _xp[i].lerp(_x[i], 0.35)
			if seat_on:
				for i in range(cols, n):
					_x[i] = fig.call("_clamp_seated_point", _x[i], seated)
			# the length down each column last, from the waist, exactly: cloth neither stretches nor gathers (as a limit
			# only, the columns gathered on a raised thigh and the hem rode up it). What this leaves inside a leg the
			# shader keeps out, vertex by vertex
			for i in range(cols, n):
				if _drive[i / cols] >= 1.0:
					continue
				var up := _x[i - cols]
				var dv := _x[i] - up
				var dl2 := dv.length()
				if dl2 > 1e-6:
					_x[i] = up + dv * (_len_v[i] / dl2)
				if seat_on:
					_x[i] = fig.call("_clamp_seated_point", _x[i], seated)
	# to the shader: every tube row (the rows between the particles' are their mean), the seam's column twice
	var tw := cols + 1
	for r in rows:
		var gr := r0 + r * 2
		for c in tw:
			var ci := c % cols
			var i := r * cols + ci
			var dsp := _x[i] - _a[i]
			var o := (gr * tw + c) * 3
			_buf_d[o] = dsp.x
			_buf_d[o + 1] = dsp.y
			_buf_d[o + 2] = dsp.z
			var l := _x[r * cols + (ci + cols - 1) % cols]
			var rt := _x[r * cols + (ci + 1) % cols]
			var u := _x[i - cols] if r > 0 else _x[i]
			var d := _x[i + cols] if r < rows - 1 else _x[i]
			var nn := (rt - l).cross(d - u)
			var nd := ((nn.normalized() * _nsign) - _an[i]) if nn.length_squared() > 1e-12 else Vector3.ZERO
			_buf_n[o] = nd.x
			_buf_n[o + 1] = nd.y
			_buf_n[o + 2] = nd.z
	for gr in nr:
		if gr >= r0 and (gr - r0) % 2 == 0:
			continue
		var ra := gr - 1
		var rb := gr + 1
		for c in tw:
			var o := (gr * tw + c) * 3
			for k in 3:
				var va := _buf_d[(ra * tw + c) * 3 + k] if ra >= r0 else 0.0
				var vb := _buf_d[(rb * tw + c) * 3 + k] if rb < nr else va
				_buf_d[o + k] = 0.5 * (va + vb)
				var na := _buf_n[(ra * tw + c) * 3 + k] if ra >= r0 else 0.0
				var nb := _buf_n[(rb * tw + c) * 3 + k] if rb < nr else na
				_buf_n[o + k] = 0.5 * (na + nb)
	_img_d.set_data(tw, nr, false, Image.FORMAT_RGBF, _buf_d.to_byte_array())
	_img_n.set_data(tw, nr, false, Image.FORMAT_RGBF, _buf_n.to_byte_array())
	_tex_d.update(_img_d)
	_tex_n.update(_img_n)
	mat.set_shader_parameter("kcape_wh", Vector3(float(tw), float(nr), 2.0))
	last_ms = float(Time.get_ticks_usec() - t0) / 1000.0


func _pair(i: int, j: int, rest_len: float, k: float) -> void:
	var d := _x[j] - _x[i]
	var l := d.length()
	if l < 1e-7:
		return
	var c := d * (0.5 * k * (l - rest_len) / l)
	_x[i] += c
	_x[j] -= c


## as _pair, but the two may part to `open` times their rest distance before they are drawn together
func _pair_open(i: int, j: int, rest_len: float, k: float, open: float) -> void:
	var d := _x[j] - _x[i]
	var l := d.length()
	if l < 1e-7:
		return
	var want := rest_len if l < rest_len else (rest_len * open if l > rest_len * open else l)
	if want == l:
		return
	var c := d * (0.5 * k * (l - want) / l)
	_x[i] += c
	_x[j] -= c


## the hem's furthest from the hanging cone now, the worst stretch down a column (a ratio), and the deepest any particle
## is inside a leg's padded capsule (metres; 0 when none)
func report(caps: Array = []) -> Dictionary:
	var hem := 0.0
	var n := cols * rows
	for i in range(n - cols, n):
		hem = maxf(hem, (_x[i] - _a[i]).length())
	var stretch := 0.0
	for i in range(cols, n):
		stretch = maxf(stretch, _x[i].distance_to(_x[i - cols]) / maxf(_len_v[i], 1e-5))
	var deep := 0.0
	for cp_v: Variant in caps:
		var cp: Dictionary = cp_v
		var ca: Vector3 = cp["a"]
		var ab: Vector3 = (cp["b"] as Vector3) - ca
		var lsq := maxf(ab.length_squared(), 1e-9)
		for i in range(cols, n):
			var t := clampf((_x[i] - ca).dot(ab) / lsq, 0.0, 1.0)
			deep = maxf(deep, lerpf(float(cp.get("ra", cp["r"])), float(cp.get("rb", cp["r"])), t) - _x[i].distance_to(ca + ab * t))
	return {"hem_m": hem, "stretch": stretch, "in_leg_m": deep, "cols": cols, "rows": rows, "ms": last_ms,
		"dropped": int(sv.get("dropped", 0)), "pulled_m": float(sv.get("pulled_m", 0.0)), "tucked_m": float(sv.get("tucked_m", 0.0)), "tucked_parts": int(sv.get("tucked_parts", 0))}
