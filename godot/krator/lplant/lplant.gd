extends RefCounted
## KLPLANT: a stochastic, parametric L-system grower for plants, Godot-only (2026-12-15; README.md beside this file).
##
## A preset (lplant_presets.gd) is an axiom and rules written as text, in the bracketed L-system notation:
##   "A(l,r)": [{"p": 0.7, "if": "l > 0.05", "then": "F(l) [ &(38) /(rr(0,360,1)) A(l*0.7) ] /(137.5) A(l*0.9)"}, ...]
## A successor's arguments are GDScript expressions (Godot's Expression) on the module's parameters, `g` (the generation)
## and `rnd(k)` / `rr(a, b, k)`: a unit value, and one in [a, b), hashed from (the variant's seed, the generation, the
## module's index in the string, k) with core/rand's integer hash (tests/rand/krand.gd). No draw depends on how many
## came before it, so a variant is the same on every machine and in every order it is built.
##
## THE TURTLE: F(l) draws a branch segment of l metres, f(l) moves without drawing, + - yaw, & ^ pitch, / \ roll
## (degrees, default the preset's angle), [ ] push and pop (a child branch), L(s) a leaf card of s metres, $ rolls the
## turtle so its left axis is level ($(1) also levels its heading), ~(a) turns it a degrees round the world's up (a helix:
## a braid), !(k) widens the branch k times from here on (a bottle bole; a child branch starts at 1), L(s, m) a card of
## mode m (0 out of the crown, 1 hanging, 2 lying flat, 3 any way out of a puff, 4 a ribbon's: hanging flat, facing out,
## unrolled). Other letters are apices: they draw nothing (the preset's `end` rules map them to
## leaves once growth stops). Tropism bends each F toward the preset's `tropism` vector; Q(e) sets its strength for the rest of the branch.
##
## THE MESH: every branch is one swept tube (rings on parallel-transported frames, shared between segments, so a bough
## is round and continuous, not a stack of planks); radii follow the pipe model from the tips down (r^e = sum of the
## children's), so a stem tapers as it forks. A child branch starts sunk in its parent. Leaves are V-folded cards.
##
## WHAT THE SHADER READS (shaders/realistic_tree.gdshader): COLOR exactly (1, 0, 0) on wood; on a leaf R = 0, G = its
## wind and back-scattering weight, B = its atlas cell / 8. UV.y rises up the mesh: along a branch in metres over the
## bark's tile, from 0 at a card's base to 1 at its tip.
##
## BOUNDS: at most `max_gen` rewrites and `max_modules` modules (rewriting stops at the cap), and every variant reports
## its build time; lplant_test.gd holds a budget on both and on the triangles.

const KRand := preload("res://tests/rand/krand.gd")
const KFruit := preload("res://krator/fruit/kfruit.gd")

const TURTLE := "Ff+-&^/\\[]L$!Q~"


## the hashed draws an expression may call (Expression's base instance)
class Draw:
	extends RefCounted
	var seed := 0
	var gen := 0
	var idx := 0

	func rnd(k: int) -> float:
		return KRand.unit(KRand.hash_ints(seed, [gen, idx, k]))

	func rr(a: float, b: float, k: int) -> float:
		return a + (b - a) * rnd(k)


## one compiled successor module: its symbol and its argument expressions
class Succ:
	extends RefCounted
	var sym := ""
	var args: Array = []          # Expression


## a compiled rule: its predecessor's parameter names, a condition, a weight, the successor
class Rule:
	extends RefCounted
	var names: PackedStringArray = []
	var cond: Expression = null
	var p := 1.0
	var succ: Array = []          # Succ


var preset: Dictionary = {}
var rules := {}                     # symbol -> Array of Rule
var end_rules := {}                 # symbol -> Array of Rule (applied once, after the last generation)
var errors: PackedStringArray = []
# every F's length times this: 1, or set by build() to fit a preset's fit_h [lo, hi] (a height drawn per variant)
var _len_scale := 1.0


func _init(p_preset: Dictionary) -> void:
	preset = p_preset
	rules = _compile_table(preset.get("rules", {}))
	end_rules = _compile_table(preset.get("end", {}))


func _compile_table(tbl: Dictionary) -> Dictionary:
	var out := {}
	for head_v: Variant in tbl.keys():
		var head := str(head_v).strip_edges()
		var sym := head.substr(0, 1)
		var names := PackedStringArray()
		var lp := head.find("(")
		if lp >= 0:
			for nm: String in head.substr(lp + 1, head.rfind(")") - lp - 1).split(",", false):
				names.append(nm.strip_edges())
		var inputs := PackedStringArray(names)
		inputs.append("g")
		var alts: Array = []
		var defs: Variant = tbl[head_v]
		if defs is String:
			defs = [{"then": defs}]
		for d_v: Variant in (defs as Array):
			var d: Dictionary = d_v
			var r := Rule.new()
			r.names = names
			r.p = float(d.get("p", 1.0))
			if d.has("if"):
				r.cond = _expr(str(d["if"]), inputs)
			r.succ = _parse_succ(str(d["then"]), inputs)
			alts.append(r)
		out[sym] = alts
	return out


func _expr(text: String, inputs: PackedStringArray) -> Expression:
	var e := Expression.new()
	if e.parse(text, inputs) != OK:
		errors.append("%s: %s" % [text, e.get_error_text()])
		return null
	return e


## "F(l) [ &(30) A(l*0.8, r) ]" -> Succ modules; arguments split at their top-level commas
func _parse_succ(text: String, inputs: PackedStringArray) -> Array:
	var out: Array = []
	var i := 0
	var n := text.length()
	while i < n:
		var c := text[i]
		i += 1
		if c == " " or c == "\t" or c == "\n":
			continue
		var s := Succ.new()
		s.sym = c
		if i < n and text[i] == "(":
			var depth := 0
			var start := i + 1
			var j := i
			while j < n:
				var cj := text[j]
				if cj == "(":
					depth += 1
				elif cj == ")":
					depth -= 1
					if depth == 0:
						break
				elif cj == "," and depth == 1:
					s.args.append(_expr(text.substr(start, j - start), inputs))
					start = j + 1
				j += 1
			s.args.append(_expr(text.substr(start, j - start), inputs))
			i = j + 1
		out.append(s)
	return out


## the axiom and the rules rewritten `max_gen` times (fewer if the string reaches `max_modules`): an Array of
## [symbol, PackedFloat32Array]
func derive(seed: int) -> Array:
	var cur: Array = []
	var dr := Draw.new()
	dr.seed = seed
	dr.gen = -1
	var ax := _parse_succ(str(preset["axiom"]), PackedStringArray(["g"]))
	cur = _expand(ax, PackedFloat32Array(), dr, PackedStringArray())
	var max_gen := int(preset.get("max_gen", 5))
	var cap := int(preset.get("max_modules", 12000))
	for g in range(max_gen):
		dr.gen = g
		var nxt := _rewrite(cur, rules, dr, cap, false)
		if nxt.is_empty():
			break
		cur = nxt
	dr.gen = 1000
	var fin := _rewrite(cur, end_rules, dr, cap * 4, true)
	return fin if not fin.is_empty() else cur


## one parallel rewrite; an empty result means the cap was reached (the caller keeps the last string)
func _rewrite(cur: Array, tbl: Dictionary, dr: Draw, cap: int, keep_same: bool) -> Array:
	var out: Array = []
	var changed := false
	for idx in range(cur.size()):
		var m: Array = cur[idx]
		var sym: String = m[0]
		if not tbl.has(sym):
			out.append(m)
			continue
		dr.idx = idx
		var prm: PackedFloat32Array = m[1]
		var alts: Array = tbl[sym]
		var r := _choose(alts, prm, dr)
		if r == null:
			out.append(m)
			continue
		changed = true
		out.append_array(_expand(r.succ, prm, dr, r.names))
		if out.size() > cap:
			return []
	return out if changed or keep_same else []


func _inputs(prm: PackedFloat32Array, names: PackedStringArray, g: int) -> Array:
	var a: Array = []
	for k in range(names.size()):
		a.append(float(prm[k]) if k < prm.size() else 0.0)
	a.append(float(g))
	return a


func _choose(alts: Array, prm: PackedFloat32Array, dr: Draw) -> Rule:
	var ok: Array = []
	var tot := 0.0
	for r_v: Variant in alts:
		var r: Rule = r_v
		if r.cond != null:
			var v: Variant = r.cond.execute(_inputs(prm, r.names, dr.gen), dr)
			if not bool(v):
				continue
		ok.append(r)
		tot += r.p
	if ok.is_empty():
		return null
	if ok.size() == 1:
		return ok[0]
	var u := dr.rr(0.0, tot, 9001)
	for r_v: Variant in ok:
		var r: Rule = r_v
		u -= r.p
		if u <= 0.0:
			return r
	return ok[ok.size() - 1]


func _expand(succ: Array, prm: PackedFloat32Array, dr: Draw, names: PackedStringArray) -> Array:
	var out: Array = []
	var ins := _inputs(prm, names, dr.gen)
	for s_v: Variant in succ:
		var s: Succ = s_v
		var a := PackedFloat32Array()
		for e_v: Variant in s.args:
			var e: Expression = e_v
			if e == null:
				a.append(0.0)
				continue
			a.append(float(e.execute(ins, dr)))
		out.append([s.sym, a])
	return out


# ---------------------------------------------------------------------------------------------------------------------
# THE TURTLE: the string read into branches (chains of points) and leaves


## {branches: Array of {pts: PackedVector3Array, up0: Vector3, parent: int, at: int}, leaves: Array of {p, h, u, s, o}}
func interpret(str_: Array) -> Dictionary:
	var ang := float(preset.get("angle", 30.0))
	var trop: Vector3 = preset.get("tropism", Vector3.ZERO)
	var trop_e := float(preset.get("tropism_e", 0.0))
	var pos := Vector3.ZERO
	# len_scale: every F's length times this (build() sets it to fit a preset's fit_h)
	var ls := _len_scale
	var H := Vector3.UP
	var L := Vector3.LEFT
	var U := Vector3.BACK
	var order := 0
	# !(k): the radius factor of the points drawn from here (1 again in every child branch)
	var rk := 1.0
	var branches: Array = [{"pts": PackedVector3Array([Vector3.ZERO]), "rk": PackedFloat32Array([1.0]), "up0": U, "parent": -1, "at": 0, "o": 0}]
	var cur := 0
	var stack: Array = []
	var leaves: Array = []
	for m_v: Variant in str_:
		var m: Array = m_v
		var c: String = m[0]
		var a: PackedFloat32Array = m[1]
		var v := float(a[0]) if a.size() > 0 else ang
		match c:
			"F", "f":
				var l := (float(a[0]) if a.size() > 0 else 1.0) * ls
				if trop_e != 0.0 and trop != Vector3.ZERO:
					var ax := H.cross(trop)
					var amt := trop_e * ax.length()
					if ax.length() > 1e-6 and amt != 0.0:
						var q := Basis(ax.normalized(), amt)
						H = (q * H).normalized()
						L = (q * L).normalized()
						U = H.cross(L).normalized()
						L = U.cross(H).normalized()
				pos += H * l
				if c == "F":
					# a packed array is a value: append to it and store it back
					var b: Dictionary = branches[cur]
					var bp: PackedVector3Array = b["pts"]
					bp.append(pos)
					b["pts"] = bp
					var bk: PackedFloat32Array = b["rk"]
					bk.append(rk)
					b["rk"] = bk
				else:
					# a move ends the chain: the branch goes on from a new start
					branches.append({"pts": PackedVector3Array([pos]), "rk": PackedFloat32Array([rk]), "up0": U, "parent": cur, "at": (branches[cur]["pts"] as PackedVector3Array).size() - 1, "o": order})
					cur = branches.size() - 1
			"+", "-":
				var q := Basis(U, deg_to_rad(v if c == "+" else -v))
				H = (q * H).normalized()
				L = (q * L).normalized()
			"&", "^":
				var q := Basis(L, deg_to_rad(v if c == "&" else -v))
				H = (q * H).normalized()
				U = (q * U).normalized()
			"/", "\\":
				var q := Basis(H, deg_to_rad(v if c == "/" else -v))
				L = (q * L).normalized()
				U = (q * U).normalized()
			"$":
				if a.size() > 0 and float(a[0]) >= 1.0:
					var hh := Vector3(H.x, 0.0, H.z)
					if hh.length() > 1e-4:
						H = hh.normalized()
				var nl := Vector3.UP.cross(H)
				if nl.length() > 1e-4:
					L = nl.normalized()
					U = H.cross(L).normalized()
			"~":
				var qw := Basis(Vector3.UP, deg_to_rad(v))
				H = (qw * H).normalized()
				L = (qw * L).normalized()
				U = (qw * U).normalized()
			"!":
				rk = float(a[0]) if a.size() > 0 else 1.0
				var b1: Dictionary = branches[cur]
				if (b1["pts"] as PackedVector3Array).size() == 1:
					b1["rk"] = PackedFloat32Array([rk])
			"Q":
				# the tropism's strength from here to the branch's end (a weeper's twigs: negative bends them down)
				trop_e = float(a[0]) if a.size() > 0 else 0.0
			"[":
				stack.append([pos, H, L, U, cur, order, trop_e, rk])
				order += 1
				rk = 1.0
				branches.append({"pts": PackedVector3Array([pos]), "rk": PackedFloat32Array([1.0]), "up0": U, "parent": cur, "at": (branches[cur]["pts"] as PackedVector3Array).size() - 1, "o": order})
				cur = branches.size() - 1
			"]":
				if stack.is_empty():
					continue
				var s: Array = stack.pop_back()
				pos = s[0]
				H = s[1]
				L = s[2]
				U = s[3]
				cur = s[4]
				order = s[5]
				trop_e = s[6]
				rk = s[7]
			"L":
				leaves.append({"p": pos, "h": H, "u": U, "s": float(a[0]) if a.size() > 0 else 0.2, "o": order, "m": int(a[1]) if a.size() > 1 else 0,
					"b": cur, "at": (branches[cur]["pts"] as PackedVector3Array).size() - 1})
	return {"branches": branches, "leaves": leaves}


## pipe-model radii at every point of every branch: r = r_tip * n^(1/e), n the tips at or beyond the point
func radii(T: Dictionary) -> Array:
	var br: Array = T["branches"]
	var r_tip := float(preset.get("r_tip", 0.004))
	var e := float(preset.get("pipe_e", 2.4))
	var r_max := float(preset.get("r_max", 1.0))
	var kids: Array = []
	kids.resize(br.size())
	for i in range(br.size()):
		kids[i] = []
	for i in range(br.size()):
		var p := int(br[i]["parent"])
		if p >= 0:
			(kids[p] as Array).append(i)
	var tips := PackedFloat32Array()
	tips.resize(br.size())
	# children always come after their parent: tips summed from the last branch back
	for i in range(br.size() - 1, -1, -1):
		var n := 1.0
		for k_v: Variant in (kids[i] as Array):
			n += tips[int(k_v)]
		tips[i] = n
	# r_root: the bole's radius asked for (a species' rb): the exponent solved so the root's tips give it
	var r_root := float(preset.get("r_root", 0.0))
	if r_root > r_tip and br.size() > 0:
		var n0 := 1.0
		for k_v: Variant in (kids[0] as Array):
			n0 += tips[int(k_v)]
		e = clampf(log(maxf(n0, 2.0)) / log(r_root / r_tip), 1.4, 3.4)
	var out: Array = []
	for i in range(br.size()):
		var pts: PackedVector3Array = br[i]["pts"]
		var at_n := PackedFloat32Array()
		at_n.resize(pts.size())
		for j in range(pts.size()):
			at_n[j] = 1.0
		for k_v: Variant in (kids[i] as Array):
			var k := int(k_v)
			var at := int(br[k]["at"])
			# a child forking at point `at` thickens every point up to it
			for j in range(mini(at + 1, pts.size())):
				at_n[j] += tips[k]
		var rr := PackedFloat32Array()
		rr.resize(pts.size())
		for j in range(pts.size()):
			rr[j] = minf(r_max, r_tip * pow(at_n[j], 1.0 / e))
		var bk: PackedFloat32Array = br[i].get("rk", PackedFloat32Array())
		if bk.size() == pts.size():
			for j in range(pts.size()):
				rr[j] *= bk[j]
		# the root flare: the trunk's first ring widened (a tree's buttress, 1.0 for a shrub's root crown)
		if i == 0 and rr.size() > 0:
			rr[0] = rr[0] * float(preset.get("flare", 1.0))
		out.append(rr)
	return out


# ---------------------------------------------------------------------------------------------------------------------
# THE MESH


class Buf:
	extends RefCounted
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()

	## stored as given: callers wind Godot's front faces clockwise, (b - a) x (c - a) pointing away from the normal
	func tri(a: int, b: int, cc: int) -> void:
		idx.append(a)
		idx.append(b)
		idx.append(cc)

	func append_buf(o: Buf, xf: Transform3D) -> void:
		var base := v.size()
		var bs := xf.basis
		for i in range(o.v.size()):
			v.append(xf * o.v[i])
			n.append((bs * o.n[i]).normalized())
		uv.append_array(o.uv)
		c.append_array(o.c)
		for i in range(o.idx.size()):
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
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_INDEX] = idx
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return am


## a LOD level's cut: the thinnest wood drawn, the sides of a ring by radius, and the share of the leaves kept (each
## kept card grows by 1/sqrt(share), so the crown keeps its cover)
const LODS := [
	{"r_min": 0.0, "sides": [[0.05, 7], [0.014, 5], [0.0, 3]], "leaf_keep": 1.0},
	{"r_min": 0.0065, "sides": [[0.08, 5], [0.0, 3]], "leaf_keep": 0.45},
	{"r_min": 0.014, "sides": [[0.0, 3]], "leaf_keep": 0.16},
]


func _sides(r: float, tbl: Array) -> int:
	for e_v: Variant in tbl:
		var e: Array = e_v
		if r >= float(e[0]):
			return int(e[1])
	return 3


## the wood of a tree as one tube per branch (radii from radii()); UV.x round the ring in bark tiles, UV.y up the
## branch in metres over the tile (continuing its parent's at the fork); COLOR (1, 0, 0)
func wood(T: Dictionary, R: Array, lod: Dictionary, buf: Buf) -> void:
	var br: Array = T["branches"]
	var tile := float(preset.get("bark_tile", 1.5))
	var trunk_c := Color(1.0, 0.0, 0.0, 1.0)
	var v_at: Array = []
	v_at.resize(br.size())
	var has_end_child: Array = []
	has_end_child.resize(br.size())
	has_end_child.fill(false)
	var end_child_count: Array = []
	end_child_count.resize(br.size())
	end_child_count.fill(0)
	var adj_end_r := PackedFloat32Array()
	adj_end_r.resize(br.size())
	for bi in range(br.size()):
		var r_bi: PackedFloat32Array = R[bi]
		adj_end_r[bi] = r_bi[r_bi.size() - 1] if r_bi.size() > 0 else 0.0
		var bp_i := int(br[bi]["parent"])
		if bp_i >= 0 and int(br[bi]["at"]) >= (br[bp_i]["pts"] as PackedVector3Array).size() - 1:
			has_end_child[bp_i] = true
			end_child_count[bp_i] = int(end_child_count[bp_i]) + 1
	for i in range(br.size()):
		var b: Dictionary = br[i]
		var pts: PackedVector3Array = b["pts"]
		var rr: PackedFloat32Array = R[i]
		var p_i := int(b["parent"])
		var v0 := 0.0
		if p_i >= 0 and v_at[p_i] != null:
			var pv: PackedFloat32Array = v_at[p_i]
			v0 = pv[mini(int(b["at"]), pv.size() - 1)]
		var vs := PackedFloat32Array()
		vs.resize(pts.size())
		var acc := v0
		for j in range(pts.size()):
			if j > 0:
				acc += pts[j].distance_to(pts[j - 1]) / tile
			vs[j] = acc
		v_at[i] = vs
		if pts.size() < 2 or rr[0] < float(lod["r_min"]) * float(preset.get("lod_r_k", 1.0)):
			continue
		var start := pts.duplicate()
		var rad := rr.duplicate()
		# gentle upward taper for straight multi-segment main boles (non-bottle) so giant trunks never read as untapered cylinders
		if i == 0 and bool(has_end_child[0]) and start.size() >= 3:
			var bk0: PackedFloat32Array = b.get("rk", PackedFloat32Array())
			var plain_bole := true
			for rkv: float in bk0:
				if absf(rkv - 1.0) > 0.02:
					plain_bole = false
					break
			if plain_bole:
				var denom := float(maxi(1, start.size() - 2))
				for jb in range(1, start.size()):
					var tb := float(jb - 1) / denom
					rad[jb] *= lerpf(1.0, 0.82, tb)
		# publish adjusted parent top radius (before crotch ease) so child collars query the exact wall radius
		adj_end_r[i] = rad[rad.size() - 1]
		# smooth the trunk-to-bough shoulder at a crotch where primary boughs fork out; free terminal twigs taper cleanly without vanishing
		var r_end_orig := rad[rad.size() - 1]
		if bool(has_end_child[i]) and int(b["o"]) <= 1 and start.size() >= 2:
			rad[rad.size() - 1] = r_end_orig * 0.86
		elif bool(has_end_child[i]):
			rad[rad.size() - 1] = r_end_orig * 0.94
		else:
			rad[rad.size() - 1] = r_end_orig * (0.82 if preset.has("dome_cap") else 0.48)
		var v_base := v0
		if p_i >= 0:
			var pr: PackedFloat32Array = R[p_i]
			var p_pts: PackedVector3Array = br[p_i]["pts"]
			var pr_r := pr[mini(int(b["at"]), pr.size() - 1)]
			var at_end := int(b["at"]) >= p_pts.size() - 1
			var d0 := (start[1] - start[0])
			var sl := d0.length()
			if at_end and int(br[p_i]["o"]) <= 1:
				var adj_p := adj_end_r[p_i]
				if adj_p > 0.0:
					pr_r = adj_p
				var p_prev := p_pts[maxi(0, p_pts.size() - 2)]
				var p_delta := p_pts[p_pts.size() - 1] - p_prev
				var p_seg := p_delta.length()
				var p_tg := (p_delta / p_seg) if p_seg > 1e-5 else Vector3.UP
				var d_out := d0 - p_tg * d0.dot(p_tg)
				var off_b := minf(pr_r * 0.78, p_seg * 0.48) if p_seg > 1e-5 else 0.0
				var r_col := clampf(rad[0] * 1.48, pr_r * 0.44, pr_r * 0.84)
				var r_sh := clampf(rad[0] * 1.18, pr_r * 0.36, pr_r * 0.72)
				if int(end_child_count[p_i]) >= 2 and d_out.length() > 0.15 * sl and sl > 1e-5:
					var out_dir := d_out.normalized()
					var shift_b := clampf(pr_r * 0.92 - r_col, 0.0, pr_r * 0.44)
					var orig0 := start[0]
					var base_p := orig0 - p_tg * off_b + out_dir * shift_b
					var mid_p := orig0 + out_dir * (shift_b * 0.78) + (d0 / sl) * minf(pr_r * 0.34, sl * 0.24)
					if sl > pr_r * 0.9:
						start[0] = orig0 + (d0 / sl) * minf(pr_r * 0.72, sl * 0.36)
					else:
						start[0] = orig0 + out_dir * (shift_b * 0.35) + (d0 / sl) * minf(pr_r * 0.28, sl * 0.28)
					rad[0] = lerpf(r_sh, rad[0], 0.55)
					start.insert(0, mid_p)
					rad.insert(0, r_sh)
					start.insert(0, base_p)
					rad.insert(0, r_col)
					v_base = v0 - off_b / tile
				else:
					var base_p2 := start[0] - p_tg * off_b
					if sl > 1e-5:
						start[0] = start[0] + (d0 / sl) * minf(pr_r * 0.22, sl * 0.20)
					rad[0] = r_sh
					start.insert(0, base_p2)
					rad.insert(0, r_col)
					v_base = v0 - off_b / tile
			elif sl > 1e-5:
				if at_end:
					rad[0] = minf(pr_r * 0.88, maxf(rad[0] * 1.22, pr_r * 0.52))
				var off_s := minf(pr_r * (0.85 if at_end else 0.72), sl * (0.42 if at_end else 0.35))
				start[0] = start[0] - d0 / sl * off_s
				v_base = v0 - off_s / tile
		if bool(has_end_child[i]) and start.size() >= 2 and int(b["o"]) <= 1:
			var e_pre := start.size() - 1
			var el_pre := start[e_pre].distance_to(start[e_pre - 1])
			if el_pre > r_end_orig * 1.1:
				var pre_p := start[e_pre - 1].lerp(start[e_pre], 0.72)
				var pre_r := lerpf(rad[e_pre - 1], r_end_orig * 0.96, 0.72)
				start.insert(e_pre, pre_p)
				rad.insert(e_pre, pre_r)
			var e_idx := start.size() - 1
			var ed := start[e_idx] - start[e_idx - 1]
			var el := ed.length()
			if el > 1e-5:
				var tg_end := ed / el
				var re := rad[e_idx]
				start.append(start[e_idx] + tg_end * (0.28 * re))
				rad.append(re * 0.48)
				start.append(start[e_idx] + tg_end * (0.54 * re))
				rad.append(re * 0.14)
		# recompute cumulative arc-length UVs on finalized collar/dome points so bark flows continuously across forks
		vs.resize(start.size())
		var vacc := v_base
		for j_uv in range(start.size()):
			if j_uv > 0:
				vacc += start[j_uv].distance_to(start[j_uv - 1]) / tile
			vs[j_uv] = vacc
		var sides := _sides(rad[0], lod["sides"])
		# whole tiles round the ring, so the bark meets itself at the seam
		var circ_tiles := maxf(1.0, roundf(TAU * rad[0] / tile))
		var tan_prev := (start[1] - start[0]).normalized()
		var nrm: Vector3 = (b["up0"] as Vector3)
		nrm = (nrm - tan_prev * nrm.dot(tan_prev))
		if nrm.length() < 1e-4:
			nrm = tan_prev.cross(Vector3.RIGHT if absf(tan_prev.x) < 0.9 else Vector3.FORWARD)
		nrm = nrm.normalized()
		var ring0 := buf.v.size()
		for j in range(start.size()):
			var tg: Vector3
			if j == 0:
				tg = (start[1] - start[0]).normalized()
			elif j == start.size() - 1:
				tg = (start[j] - start[j - 1]).normalized()
			else:
				tg = ((start[j] - start[j - 1]).normalized() + (start[j + 1] - start[j]).normalized()).normalized()
			if tg.length() < 1e-4:
				tg = tan_prev
			# parallel transport: turn the previous frame's normal by the turn of the tangent
			var ax := tan_prev.cross(tg)
			if ax.length() > 1e-6:
				nrm = Basis(ax.normalized(), tan_prev.angle_to(tg)) * nrm
			nrm = (nrm - tg * nrm.dot(tg)).normalized()
			tan_prev = tg
			var bn := tg.cross(nrm).normalized()
			for k in range(sides + 1):
				var t := float(k) / float(sides)
				var an := t * TAU
				var d := nrm * cos(an) + bn * sin(an)
				buf.v.append(start[j] + d * rad[j])
				buf.n.append(d)
				buf.uv.append(Vector2(t * circ_tiles, vs[j]))
				buf.c.append(trunk_c)
		var row := sides + 1
		for j in range(start.size() - 1):
			for k in range(sides):
				var a := ring0 + j * row + k
				var b2 := a + 1
				var c2 := a + row
				var d2 := c2 + 1
				# outward-facing quads, clockwise seen from outside
				buf.tri(a, c2, b2)
				buf.tri(b2, c2, d2)


## the leaf cards: each a V-folded quad (4 triangles), its base at the twig, its axis the twig's heading lifted toward
## the light and out of the crown, rolled at random round it; normals half the card's, half the crown's sphere
func leaves(T: Dictionary, seed: int, lod: Dictionary, centre: Vector3, buf: Buf) -> void:
	var lv: Array = T["leaves"]
	var keep := float(lod["leaf_keep"])
	if keep < 0.3:
		keep = float(preset.get("far_keep", keep))      # (a narrow spire of few sprays: with a sixth of them its bare stem was all one saw)
	var grow := 1.0 / sqrt(keep)
	var lift := float(preset.get("leaf_lift", 0.35))
	var spread := float(preset.get("leaf_out", 0.3))
	var fold := float(preset.get("leaf_fold", 0.12))
	var cells := int(preset.get("leaf_cells", 9))
	var w_k := float(preset.get("leaf_aspect", 0.8))
	var sph_k := float(preset.get("leaf_sphere_n", 0.5))
	# the atlas cells a preset draws from (a sheet whose cells are not all its kind: card.blossom's last row is racemes)
	var cell_list: Array = preset.get("leaf_cell_list", [])
	for i in range(lv.size()):
		if KRand.unit(KRand.hash_ints(seed, [77, i])) >= keep:
			continue
		var f: Dictionary = lv[i]
		var p: Vector3 = f["p"]
		var h: Vector3 = f["h"]
		var out := p - centre
		out.y = 0.0
		out = out.normalized() if out.length() > 1e-4 else Vector3.ZERO
		var mode := int(f.get("m", 0))
		var D := (h + Vector3.UP * lift + out * spread).normalized()
		if mode == 1:
			# hanging: down the strand, whatever the crown
			D = (h * 0.35 + Vector3.DOWN).normalized()
		elif mode == 2:
			# lying flat: along the level heading, tipped a little
			var hl := Vector3(h.x, 0.0, h.z)
			if hl.length() < 1e-3:
				hl = out if out != Vector3.ZERO else Vector3.RIGHT
			D = (hl.normalized() + Vector3.UP * (KRand.unit(KRand.hash_ints(seed, [82, i])) - 0.4) * 0.35).normalized()
		elif mode == 3:
			# a puff: any way out of the point, leaning out of the crown and up
			var u1 := KRand.unit(KRand.hash_ints(seed, [83, i])) * 2.0 - 1.0
			var a1 := KRand.unit(KRand.hash_ints(seed, [84, i])) * TAU
			var sr := sqrt(maxf(0.0, 1.0 - u1 * u1))
			D = (Vector3(sr * cos(a1), u1, sr * sin(a1)) + out * 0.4 + Vector3.UP * 0.25).normalized()
		elif mode == 5:
			# horizontal tuft / cloud-pad shingle: flat within ~4 deg, skyward-facing, wide overlapping shelf
			var hl5 := Vector3(h.x, 0.0, h.z)
			if hl5.length() < 1e-3:
				hl5 = out if out != Vector3.ZERO else Vector3.RIGHT
			D = (hl5.normalized() + Vector3.UP * (KRand.unit(KRand.hash_ints(seed, [82, i])) - 0.5) * 0.14).normalized()
		var side := D.cross(Vector3.UP)
		if side.length() < 1e-3:
			side = D.cross(Vector3.RIGHT)
		side = side.normalized()
		if mode == 4:
			# a ribbon: hanging straight, flat, facing out of the crown with no roll, so a strand's cards join into one sheet
			D = (Vector3.DOWN + h * 0.08).normalized()
			var o2 := out if out != Vector3.ZERO else Vector3.FORWARD
			side = Vector3.UP.cross(o2).normalized()
		var roll_k := 0.12 if mode == 5 else (0.25 if mode == 2 else 1.1)
		var roll := 0.0 if mode == 4 else (KRand.unit(KRand.hash_ints(seed, [78, i])) - 0.5) * PI * roll_k
		side = Basis(D, roll) * side
		var cn := side.cross(D).normalized()
		var face := Vector3.UP if (mode == 2 or mode == 5) else out + Vector3.UP * 0.5
		if cn.dot(face) < 0.0:
			# mirrored, so the wound front face is still the one the normal leaves
			side = -side
			cn = -cn
		var s := float(f["s"]) * grow * (0.8 + 0.4 * KRand.unit(KRand.hash_ints(seed, [79, i])))
		# a hanging card is a strand's: narrow; a horizontal tuft card is wide so shelves shingle cleanly
		var w := s * w_k * (0.55 if mode == 1 else (1.28 if mode == 5 else 1.0))
		if mode == 4:
			# a ribbon: one card stretched down the whole curtain (its cell's art drawn long, as the kit's are), its width
			# the preset's ribbon_w of its length, never reaching the ground
			s = minf(float(f["s"]), maxf(0.5, p.y * 0.92))
			w = s * float(preset.get("ribbon_w", 0.22)) * sqrt(grow)
		var base := p - D * s * 0.06
		var cell := int(KRand.unit(KRand.hash_ints(seed, [80, i])) * float(cells)) % cells
		if not cell_list.is_empty():
			cell = int(cell_list[int(KRand.unit(KRand.hash_ints(seed, [80, i])) * float(cell_list.size())) % cell_list.size()])
		var g := clampf(0.55 + 0.12 * float(int(f["o"])) + 0.2 * KRand.unit(KRand.hash_ints(seed, [81, i])), 0.0, 1.0)
		var col := Color(0.0, g, float(cell) / 8.0, 1.0)
		var i0 := buf.v.size()
		# columns: left, middle (pushed out along the card's normal: the fold), right; rows: base, tip (drooping)
		for row in range(2):
			for col_i in range(3):
				var x := float(col_i) / 2.0
				var y := float(row)
				var q := base + side * (x - 0.5) * w + D * (y * s)
				if col_i == 1:
					q += cn * (fold * (0.45 if mode == 5 else 1.0)) * (w if mode == 4 else s)
				if row == 1 and mode != 1:
					q += Vector3.DOWN * s * (0.025 if mode == 5 else (0.05 if mode == 2 else 0.12))
				var sph := (q - centre).normalized()
				buf.v.append(q)
				if mode == 5:
					var sp5 := sph * (sph_k * 0.45) + Vector3.UP * 0.25
					buf.n.append((cn * (1.0 - sph_k * 0.45) + sp5).normalized())
				else:
					buf.n.append((cn * (1.0 - sph_k) + sph * sph_k).normalized())
				buf.uv.append(Vector2(x, y))
				buf.c.append(col)
		buf.tri(i0, i0 + 3, i0 + 1)
		buf.tri(i0 + 1, i0 + 3, i0 + 4)
		buf.tri(i0 + 1, i0 + 4, i0 + 2)
		buf.tri(i0 + 2, i0 + 4, i0 + 5)


## the crown's centre and reach (the shader's leaf_center_position and distance_from_center_factor)
static func crown_of(T: Dictionary) -> Dictionary:
	var lv: Array = T["leaves"]
	if lv.is_empty():
		return {"centre": Vector3(0.0, 0.5, 0.0), "radius": 1.0}
	var c := Vector3.ZERO
	for f_v: Variant in lv:
		c += (f_v as Dictionary)["p"]
	c /= float(lv.size())
	var ds := PackedFloat32Array()
	for f_v: Variant in lv:
		ds.append(((f_v as Dictionary)["p"] as Vector3).distance_to(c))
	ds.sort()
	return {"centre": c, "radius": maxf(0.05, ds[int(ds.size() * 0.9) - 1 if ds.size() > 1 else 0])}


## the string read at a length scale fitting the preset's fit_h (its height drawn per variant: the species' band), else as written
func _fitted(s: Array, seed: int) -> Dictionary:
	_len_scale = 1.0
	var T := interpret(s)
	var fh: Array = preset.get("fit_h", [])
	if fh.size() == 2:
		var top := 0.0
		for b_v: Variant in (T["branches"] as Array):
			for p in ((b_v as Dictionary)["pts"] as PackedVector3Array):
				top = maxf(top, p.y)
		var want := lerpf(float(fh[0]), float(fh[1]), KRand.unit(KRand.hash_ints(seed, [91])))
		if top > 0.01:
			_len_scale = want / top
			T = interpret(s)
		_len_scale = 1.0
	# fit_r [lo, hi]: the crown's reach drawn per variant, met by scaling the plan (x, z) within [0.55, 1.25]: a habit's
	# grammar sets the shape, this trims a variant to its species' radius without bending its height
	var fr: Array = preset.get("fit_r", [])
	if fr.size() == 2:
		var reach := 0.0
		for b_v: Variant in (T["branches"] as Array):
			for p in ((b_v as Dictionary)["pts"] as PackedVector3Array):
				reach = maxf(reach, Vector2(p.x, p.z).length())
		var want_r := lerpf(float(fr[0]), float(fr[1]), KRand.unit(KRand.hash_ints(seed, [92])))
		if reach > 0.01:
			var k := clampf(want_r / reach, 0.55, 1.25)
			var sc := Vector3(k, 1.0, k)
			for b_v: Variant in (T["branches"] as Array):
				var b: Dictionary = b_v
				var bp: PackedVector3Array = b["pts"]
				for j in range(bp.size()):
					bp[j] = bp[j] * sc
				b["pts"] = bp
			for l_v: Variant in (T["leaves"] as Array):
				var lv: Dictionary = l_v
				lv["p"] = (lv["p"] as Vector3) * sc
	if preset.has("dome_cap"):
		_apply_dome_cap(T, preset["dome_cap"] as Dictionary)
	if bool(preset.get("clamp_roots_y0", false)):
		var br_all: Array = T["branches"]
		for bi_r in range(1, br_all.size()):
			var br_d: Dictionary = br_all[bi_r]
			var bpts: PackedVector3Array = br_d["pts"]
			if bpts.size() < 2:
				continue
			if bpts[0].y <= 0.0:
				bpts = PackedVector3Array([Vector3(bpts[0].x, 0.0, bpts[0].z)])
				br_d["pts"] = bpts
				var brk0: PackedFloat32Array = br_d.get("rk", PackedFloat32Array())
				if brk0.size() > 1:
					brk0.resize(1)
					br_d["rk"] = brk0
				continue
			for j_r in range(1, bpts.size()):
				if bpts[j_r].y < 0.0:
					var p_a := bpts[j_r - 1]
					var p_b := bpts[j_r]
					var denom_y := p_a.y - p_b.y
					var t_hit := (p_a.y / denom_y) if absf(denom_y) > 1e-6 else 1.0
					var hit_p := p_a.lerp(p_b, clampf(t_hit, 0.0, 1.0))
					hit_p.y = 0.0
					bpts[j_r] = hit_p
					bpts.resize(j_r + 1)
					br_d["pts"] = bpts
					var brk: PackedFloat32Array = br_d.get("rk", PackedFloat32Array())
					if brk.size() > j_r + 1:
						brk.resize(j_r + 1)
						br_d["rk"] = brk
					break
		var old_cl: Array = T["leaves"]
		var kept_cl: Array = []
		for l_v_cl: Variant in old_cl:
			var ld_cl: Dictionary = l_v_cl
			var p_cl: Vector3 = ld_cl["p"]
			if p_cl.y >= 0.05:
				kept_cl.append(ld_cl)
		if not kept_cl.is_empty():
			T["leaves"] = kept_cl
	# Deadwood snags (no_leaves) and megafauna browse lines (browse_y): complete no-op when unset
	if bool(preset.get("no_leaves", false)):
		T["leaves"] = []
	else:
		var browse_y := float(preset.get("browse_y", 0.0))
		if browse_y > 0.0:
			var old_lv: Array = T["leaves"]
			var kept_lv: Array = []
			var max_ly := -1e9
			for l_v: Variant in old_lv:
				var ld: Dictionary = l_v
				var p: Vector3 = ld["p"]
				if p.y > max_ly:
					max_ly = p.y
				var m_i := int(ld.get("m", 0))
				var drop_pad := float(ld.get("s", 0.0)) * (0.78 if (m_i == 1 or m_i == 4) else 0.45)
				if p.y >= browse_y + drop_pad:
					kept_lv.append(ld)
			if kept_lv.is_empty() and not old_lv.is_empty():
				for l_v: Variant in old_lv:
					var ld2: Dictionary = l_v
					if (ld2["p"] as Vector3).y >= max_ly - 0.40:
						kept_lv.append(ld2)
			T["leaves"] = kept_lv
	return T


## Optional convex mushroom-cap dome projection (Dracaena cinnabari umbrella basket); no-op when unset.
func _apply_dome_cap(T: Dictionary, dc: Dictionary) -> void:
	var br: Array = T["branches"]
	if br.size() < 4:
		return
	var lv: Array = T["leaves"]
	# Capture each leaf's offset relative to its branch anchor before warping branches
	var leaf_offs: Array = []
	leaf_offs.resize(lv.size())
	for li in range(lv.size()):
		var ld0: Dictionary = lv[li]
		var bi0 := clampi(int(ld0.get("b", 0)), 0, br.size() - 1)
		var bpts0: PackedVector3Array = (br[bi0] as Dictionary)["pts"]
		var at0 := clampi(int(ld0.get("at", 0)), 0, bpts0.size() - 1)
		leaf_offs[li] = (ld0["p"] as Vector3) - bpts0[at0]

	var pts0: PackedVector3Array = (br[0] as Dictionary)["pts"]
	var bole_top := pts0[pts0.size() - 1].y if not pts0.is_empty() else 0.0
	var H_cur := 0.0
	var R_cur := 0.0
	for i in range(br.size()):
		var bpts: PackedVector3Array = (br[i] as Dictionary)["pts"]
		for j in range(bpts.size()):
			var p := bpts[j]
			if p.y > H_cur:
				H_cur = p.y
			var r_p := Vector2(p.x, p.z).length()
			if r_p > R_cur:
				R_cur = r_p
	if H_cur < 0.05 or R_cur < 0.05:
		return

	var kids: Array = []
	kids.resize(br.size())
	var depth := PackedInt32Array()
	depth.resize(br.size())
	var max_desc := PackedInt32Array()
	max_desc.resize(br.size())
	for i in range(br.size()):
		kids[i] = []
		depth[i] = 0
		max_desc[i] = 0
	for i in range(1, br.size()):
		var pi := int((br[i] as Dictionary)["parent"])
		if pi >= 0:
			(kids[pi] as Array).append(i)
			depth[i] = depth[pi] + 1
	for i in range(br.size() - 1, -1, -1):
		var md := depth[i]
		for k_v: Variant in (kids[i] as Array):
			md = maxi(md, max_desc[int(k_v)])
		max_desc[i] = md

	# Step 1: radial relaxation so dichotomous boughs evenly fill the circular umbrella disc
	var rad_pow := float(dc.get("rad_pow", 0.80))
	for i in range(1, br.size()):
		var bd: Dictionary = br[i]
		var pts: PackedVector3Array = bd["pts"]
		var pi := int(bd["parent"])
		if pi < 0 or pts.is_empty():
			continue
		var p_pts: PackedVector3Array = (br[pi] as Dictionary)["pts"]
		var at_p := clampi(int(bd["at"]), 0, p_pts.size() - 1)
		var t_start := 0.0 if pi == 0 else float(depth[pi]) / float(maxi(1, max_desc[pi]))
		var t_end := float(depth[i]) / float(maxi(1, max_desc[i]))
		var denom := float(maxi(1, pts.size() - 1))
		for j in range(pts.size()):
			var u_t := lerpf(t_start, t_end, float(j) / denom)
			var p := pts[j]
			var r := Vector2(p.x, p.z).length()
			if r > 1e-4:
				var r_target := R_cur * pow(clampf(r / R_cur, 0.0, 1.0), rad_pow)
				var r_new := lerpf(r, r_target, u_t)
				var k_r := r_new / r
				p.x *= k_r
				p.z *= k_r
			pts[j] = p
		pts[0].x = p_pts[at_p].x
		pts[0].z = p_pts[at_p].z
		bd["pts"] = pts

	# Step 2: mushroom-cap convex dome target heights (bottom-up)
	var rim_y := float(dc.get("rim_y", 0.72))
	var crown_y := float(dc.get("crown_y", 0.98))
	var curve := float(dc.get("curve", 1.65))
	var tip_dome_y := PackedFloat32Array()
	tip_dome_y.resize(br.size())
	tip_dome_y.fill(H_cur * crown_y)
	for i in range(br.size() - 1, 0, -1):
		var ck: Array = kids[i]
		if ck.is_empty():
			var bpts_t: PackedVector3Array = (br[i] as Dictionary)["pts"]
			var tip_p := bpts_t[bpts_t.size() - 1]
			var u_r := clampf(Vector2(tip_p.x, tip_p.z).length() / R_cur, 0.0, 1.0)
			tip_dome_y[i] = H_cur * lerpf(crown_y, rim_y, pow(u_r, curve))
		else:
			var sum_y := 0.0
			for k_v: Variant in ck:
				sum_y += tip_dome_y[int(k_v)]
			tip_dome_y[i] = sum_y / float(ck.size())

	# Step 3: smooth welded height assignment (top-down)
	for i in range(1, br.size()):
		var bd2: Dictionary = br[i]
		var pts2: PackedVector3Array = bd2["pts"]
		var pi2 := int(bd2["parent"])
		if pi2 < 0 or pts2.is_empty():
			continue
		var p_pts2: PackedVector3Array = (br[pi2] as Dictionary)["pts"]
		var at_p2 := clampi(int(bd2["at"]), 0, p_pts2.size() - 1)
		var y_start := p_pts2[at_p2].y
		var t_end2 := float(depth[i]) / float(maxi(1, max_desc[i]))
		var ck2: Array = kids[i]
		var y_end := tip_dome_y[i] if ck2.is_empty() else lerpf(bole_top, tip_dome_y[i], pow(t_end2, 0.85))
		var denom2 := float(maxi(1, pts2.size() - 1))
		for j in range(pts2.size()):
			var p2 := pts2[j]
			p2.y = lerpf(y_start, y_end, float(j) / denom2)
			pts2[j] = p2
		bd2["pts"] = pts2

	# Step 4: re-anchor every leaf onto its warped terminal tip and orient bristly outward/upward
	for li in range(lv.size()):
		var ld: Dictionary = lv[li]
		var bi := clampi(int(ld.get("b", 0)), 0, br.size() - 1)
		var bpts_l: PackedVector3Array = (br[bi] as Dictionary)["pts"]
		var at_l := clampi(int(ld.get("at", 0)), 0, bpts_l.size() - 1)
		var anchor := bpts_l[at_l]
		ld["p"] = anchor + (leaf_offs[li] as Vector3) + Vector3(0.0, 0.06, 0.0)
		var dome_n := Vector3(anchor.x * 0.25, 1.0, anchor.z * 0.25).normalized()
		ld["h"] = ((ld["h"] as Vector3) * 0.45 + dome_n * 0.55).normalized()


## the main bole's [y, r, x, z] profile from foot to crown fork (for trunk clearance and cauliflory weld checks)
func bole_profile(T: Dictionary, R: Array) -> Array:
	var br: Array = T["branches"]
	if br.is_empty() or R.is_empty():
		return []
	var pts: PackedVector3Array = (br[0] as Dictionary)["pts"]
	var rr: PackedFloat32Array = R[0]
	var out: Array = []
	for j in mini(pts.size(), rr.size()):
		out.append([pts[j].y, rr[j], pts[j].x, pts[j].z])
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out


## candidate fruit attach points [{pos, dir, radius, bole_r, weld_m, where}] on branches guaranteed drawn at LOD 0 & 1
func attach_points(T: Dictionary, R: Array, cr: Dictionary, top: float, seed: int) -> Array:
	if not preset.has("fruit"):
		return []
	var fs: Dictionary = preset["fruit"]
	var where := str(fs.get("where", "under_crown"))
	var br: Array = T["branches"]
	if br.is_empty() or R.is_empty():
		return []
	# Match LOD 1's wood cut (0.0065 * lod_r_k) so a swapped hero tree in xa_flora always draws the twig a fruit hangs from
	var r_cut := float(LODS[1]["r_min"]) * float(preset.get("lod_r_k", 1.0))
	var out: Array = []
	var cr_c: Vector3 = cr["centre"]
	var cr_r := float(cr["radius"])

	if where == "bole":
		var pts0: PackedVector3Array = (br[0] as Dictionary)["pts"]
		var rr0: PackedFloat32Array = R[0]
		var bole_top := pts0[pts0.size() - 1].y if not pts0.is_empty() else 0.0
		for j in range(pts0.size() - 1):
			var p0 := pts0[j]
			var p1 := pts0[j + 1]
			var r0 := rr0[j]
			var r1 := rr0[j + 1]
			for s in 8:
				var ts := (float(s) + 0.5) / 8.0
				var ax_p := p0.lerp(p1, ts)
				var rs := lerpf(r0, r1, ts)
				if ax_p.y < 0.48 or ax_p.y > bole_top - 0.06 or rs < 0.072:
					continue
				var weld := clampf(rs * 0.56, 0.064, minf(0.096, rs - 0.008))
				for az_i in 6:
					var jit := (KRand.unit(KRand.hash_ints(seed, [601, j, s, az_i])) - 0.5) * 0.45
					var ang := (float(az_i) / 6.0) * TAU + float(s) * 0.52 + jit
					var rd := Vector3(cos(ang), 0.0, sin(ang))
					out.append({
						"pos": ax_p + rd * (rs - weld),
						"dir": rd,
						"radius": rs,
						"bole_r": rs,
						"weld_m": weld,
						"where": where,
					})
		return out

	# Build quick lookup of which branches have child branches (to identify terminal twig tips)
	var has_child := {}
	for i in br.size():
		var pi := int((br[i] as Dictionary)["parent"])
		if pi >= 0:
			has_child[pi] = true

	for i in range(1, br.size()):
		var b: Dictionary = br[i]
		var pts: PackedVector3Array = b["pts"]
		var rr: PackedFloat32Array = R[i]
		if pts.size() < 2 or rr[0] < r_cut:
			continue
		var ord := int(b.get("o", 1))
		if where == "twig_tips":
			# Prefer terminal or outer high-order twigs
			if has_child.has(i) and ord < 3:
				continue
			var last := pts.size() - 1
			var p_a := pts[last - 1]
			var p_b := pts[last]
			var seg := p_b - p_a
			if seg.length_squared() < 1e-6:
				continue
			# Anchor 78% along final twig segment (the very tip closes to 0.35 * r_tip)
			var p_tip := p_a.lerp(p_b, 0.78)
			if p_tip.y < maxf(0.95, top * 0.22):
				continue
			if Vector2(p_tip.x - cr_c.x, p_tip.z - cr_c.z).length() < cr_r * 0.36:
				continue
			var r_here := lerpf(rr[last - 1], rr[last] * 0.35, 0.78)
			out.append({
				"pos": p_tip,
				"dir": seg.normalized(),
				"radius": r_here,
				"bole_r": 0.0,
				"weld_m": r_here,
				"where": where,
			})
		elif where == "branches":
			# "branches": hang directly from main structural boughs and secondary limbs (ramiflory, e.g. cacao)
			if ord < 1 or ord > 3:
				continue
			for j in range(pts.size() - 1):
				var pa_b := pts[j]
				var pb_b := pts[j + 1]
				var seg_b := pb_b - pa_b
				var slen_b := seg_b.length()
				if slen_b < 0.06:
					continue
				var sdir_b := seg_b / slen_b
				if absf(sdir_b.y) > 0.80:
					continue
				for ts_b: float in [0.36, 0.72]:
					var pm_b := pa_b.lerp(pb_b, ts_b)
					if pm_b.y < maxf(1.05, top * 0.22):
						continue
					var h_out_b := Vector2(pm_b.x - cr_c.x, pm_b.z - cr_c.z)
					if h_out_b.length() < cr_r * 0.16:
						continue
					var rm_b := lerpf(rr[j], rr[j + 1], ts_b)
					if rm_b < r_cut:
						continue
					var out_xz_b := Vector3(h_out_b.x, 0.0, h_out_b.y).normalized() if h_out_b.length() > 1e-4 else Vector3.RIGHT
					# Weld stalk base inside lower half of the structural branch cylinder
					out.append({
						"pos": pm_b - Vector3.UP * (rm_b * 0.35),
						"dir": (sdir_b * 0.45 + out_xz_b * 0.55).normalized(),
						"radius": rm_b,
						"bole_r": 0.0,
						"weld_m": rm_b * 0.65,
						"where": where,
					})
		else:
			# "under_crown": hang beneath spreading/arching crown limbs clear of the main trunk
			if ord < 2:
				continue
			for j in range(pts.size() - 1):
				var pa := pts[j]
				var pb := pts[j + 1]
				var seg2 := pb - pa
				var slen := seg2.length()
				if slen < 0.04:
					continue
				var sdir := seg2 / slen
				if absf(sdir.y) > 0.82:
					continue
				var pm := pa.lerp(pb, 0.55)
				if pm.y < maxf(1.15, top * 0.26):
					continue
				var h_out := Vector2(pm.x - cr_c.x, pm.z - cr_c.z)
				if h_out.length() < cr_r * 0.26:
					continue
				var rm := lerpf(rr[j], rr[j + 1], 0.55)
				var out_xz := Vector3(h_out.x, 0.0, h_out.y).normalized() if h_out.length() > 1e-4 else Vector3.RIGHT
				# Weld stalk base inside lower half of the branch cylinder
				out.append({
					"pos": pm - Vector3.UP * (rm * 0.30),
					"dir": (sdir * 0.65 + out_xz * 0.35).normalized(),
					"radius": rm,
					"bole_r": 0.0,
					"weld_m": rm * 0.70,
					"where": where,
				})
	return out


## one variant, every LOD: {meshes: [ArrayMesh], tris: [int], fruit_meshes, fruit_tris, fruit_count, centre, radius, height, ms, modules, leaves}
func build(seed: int, lods: int = 3) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var s := derive(seed)
	var T := _fitted(s, seed)
	var R := radii(T)
	var cr := crown_of(T)
	var meshes: Array = []
	var tris: Array = []
	var top := 0.0
	for b_v: Variant in (T["branches"] as Array):
		for p in ((b_v as Dictionary)["pts"] as PackedVector3Array):
			top = maxf(top, p.y)
	for li in range(mini(lods, LODS.size())):
		var buf := Buf.new()
		wood(T, R, LODS[li], buf)
		leaves(T, seed, LODS[li], cr["centre"], buf)
		meshes.append(buf.to_mesh())
		tris.append(buf.tris())
	var bp := bole_profile(T, R)
	var aps := attach_points(T, R, cr, top, seed)
	var fr := KFruit.build_tree_fruit(preset.get("fruit", {}), aps, bp, seed) if preset.has("fruit") else {"meshes": [], "tris": [], "count": 0, "placed": []}
	return {"meshes": meshes, "tris": tris, "fruit_meshes": fr["meshes"], "fruit_tris": fr["tris"],
		"fruit_count": int(fr["count"]), "attach_points": aps, "bole_profile": bp,
		"centre": cr["centre"], "radius": cr["radius"], "height": top,
		"ms": float(Time.get_ticks_usec() - t0) / 1000.0, "modules": s.size(), "leaves": (T["leaves"] as Array).size(),
		"branches": (T["branches"] as Array).size()}


## the raw parts of one variant (for grafting onto a host: lplant_graft.gd), LOD 0 only, as a Buf
func build_buf(seed: int, lod: int = 0) -> Dictionary:
	var s := derive(seed)
	var T := _fitted(s, seed)
	var R := radii(T)
	var cr := crown_of(T)
	var buf := Buf.new()
	wood(T, R, LODS[lod], buf)
	leaves(T, seed, LODS[lod], cr["centre"], buf)
	return {"buf": buf, "centre": cr["centre"], "radius": cr["radius"]}
