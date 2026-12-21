class_name KVines
extends RefCounted
## Jungle vines: strands that hug a surface and strands that hang with a droop, drawn as tapered bark tubes with leaf
## cards along them. Engine-neutral in the sense the builders need: plain points in, SurfaceTool meshes out, no scene
## lookups; a caller hands it the surface to hug (a trunk, a limb, a wall, a ruin) and the anchors to hang from.
##
## The technique is ported from 3D Tudor's "Jungle Vines" (a Blender Geometry Nodes generator; the owner's pack,
## 2026-12-17; `godot/assets/third-party/INTAKE.md` section 8):
##   - MeshVine   -> grow_hug(): a strand grown from a start point over a target surface, each step moved forward, then
##                   snapped back onto the surface (SampleNearest + SetPosition) and lifted by a mesh offset, its radius
##                   falling off along the strand, its length random.
##   - VineCurves -> hang_between() / hang_drop(): strands hung from edges or limbs, drooped by bezier handles pulled down.
##   - Curve to Vine -> leaves_along(): leaves instanced along the curve, aligned to its tangent (AlignEulerToVector), with
##                   random scale and rotation, from a four-leaf atlas.
## Only the pack's textures are used (its painted leaf atlas and bark strips), from the private submodule
## `assets/third-party/licensed/tudor-jungle-vines/` (no redistribution: never in a public repo or an asset pack). Without
## the submodule available() is false and a caller keeps its old vines.
##
##   var B := KVines.Batch.new(seed)
##   var trunk := KVines.TubeSurface.new(trunk_pts)            # or MeshSurface.new(mesh, xform), or any Callable(p) -> [pos, nrm]
##   var s := KVines.grow_hug(B, trunk, start, Vector3.UP, {"length": 40.0, "r0": 0.12})
##   KVines.hang_drop(B, limb_point, 30.0, {"r0": 0.18})
##   parent.add_child(B.commit("Vines"))

const KTP := preload("res://krator/kthirdparty.gd")
const TEX_DIR := "res://assets/third-party/licensed/tudor-jungle-vines/textures"

## The four leaves of the atlas (grape, heart philodendron, ivy, fatsia): the opaque box in atlas UVs (v down) and the
## stem's foot, where the card hinges on the strand. Measured from the pack's opacity map (threshold 96 of 255).
const LEAVES := [
	{"name": "grape", "box": Rect2(0.0, 0.008, 0.5, 0.458), "foot": Vector2(0.257, 0.462)},
	{"name": "heart", "box": Rect2(0.5, 0.022, 0.42, 0.457), "foot": Vector2(0.775, 0.474)},
	{"name": "ivy", "box": Rect2(0.076, 0.558, 0.424, 0.412), "foot": Vector2(0.269, 0.966)},
	{"name": "fatsia", "box": Rect2(0.5, 0.583, 0.437, 0.39), "foot": Vector2(0.775, 0.968)},
]

## The bark strips are 512 x 2048: one width wraps the stem once, so a length of 4 circumferences shows the whole strip.
const STRIP_ASPECT := 4.0

const DEFAULTS := {
	"length": 20.0,       # metres of strand (hug: the most it grows; it stops early if it stalls)
	"length_jitter": 0.3, # +- fraction, random per strand (MeshVine's random length)
	"step": 0.5,          # metres per growth step / sample
	"r0": 0.08,           # radius at the root
	"r1": 0.015,          # radius at the tip
	"falloff": 0.8,       # radius = lerp(r0, r1, t^falloff)
	"offset": 0.04,       # gap between the surface and the strand's skin (MeshVine's Mesh Offset)
	"wander": 0.35,       # radians of turn per metre about the surface normal
	"climb": 0.55,        # pull toward up along the surface (0: none)
	"sides": 6,           # tube sides
	"bark": "bark",       # "bark" or "mossy"
	"leaf_every": 0.45,   # metres between leaves (0: none)
	"leaf_size": 0.32,    # metres, card height
	"leaf_size_jitter": 0.35,
	"leaf_weights": [1.0, 1.0, 1.0, 1.0],
	"leaf_start": 0.08,   # no leaves on the first fraction of a strand
	"leaf_lift": 0.35,    # how far a hugging leaf's petiole lifts it off the surface
	"leaf_end_every": 0.0,  # > 0: bunched ends, leaves this far apart over the first leaf_end_top and last leaf_end_tip
	"leaf_end_top": 0.2,    #   fractions of the strand (a liana leafs out where the light is and at its growing tip)
	"leaf_end_tip": 0.15,
	"leaf_end_count": 2,    #   leaves to a node there
	"leaf_end_size": 1.2,   #   and their size factor
	"droop": 0.35,        # hang: handle pull down, fraction of span (between) or sway (drop)
	"sway": 0.12,         # hang_drop: sideways wander, fraction of length
	"tip_curl": 0.0,      # hang_drop: the tip turns up by this fraction of length
}


static func available() -> bool:
	return FileAccess.file_exists(TEX_DIR + "/leaf_albedo.png") and KTP.licensed_present()


static func _p(P: Dictionary, k: String) -> Variant:
	return P[k] if P.has(k) else DEFAULTS[k]


# ---------------------------------------------------------------------------------------------------------------------
# Batch: one bark mesh per bark kind and one leaf mesh, indexed, committed into a node
# ---------------------------------------------------------------------------------------------------------------------
class Batch:
	extends RefCounted
	var rng := RandomNumberGenerator.new()
	var st := {}        # bark kind -> SurfaceTool
	var nv := {}        # bark kind -> vertex count
	var leaf: SurfaceTool
	var nl := 0
	var strands := 0
	var leaves := 0
	var tris := 0

	func _init(seed_i: int) -> void:
		rng.seed = seed_i
		leaf = SurfaceTool.new()
		leaf.begin(Mesh.PRIMITIVE_TRIANGLES)

	func bark_st(kind: String) -> SurfaceTool:
		if not st.has(kind):
			var s := SurfaceTool.new()
			s.begin(Mesh.PRIMITIVE_TRIANGLES)
			st[kind] = s
			nv[kind] = 0
		return st[kind]

	## a Node3D with one MeshInstance3D per bark kind and one for the leaves; empty batches give an empty node
	func commit(node_name := "Vines", shadows := true) -> Node3D:
		var root := Node3D.new()
		root.name = node_name
		var M := KVines.materials()
		for kind: String in st.keys():
			if int(nv[kind]) == 0:
				continue
			var s: SurfaceTool = st[kind]
			s.generate_tangents()
			var mi := MeshInstance3D.new()
			mi.name = "VineStems_" + kind
			mi.mesh = s.commit()
			mi.material_override = M.get(kind)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mi)
		if nl > 0:
			leaf.generate_tangents()
			var ml := MeshInstance3D.new()
			ml.name = "VineLeaves"
			ml.mesh = leaf.commit()
			ml.material_override = M.get("leaf")
			ml.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(ml)
		return root

	func stats() -> Dictionary:
		return {"strands": strands, "leaves": leaves, "tris": tris}


# ---------------------------------------------------------------------------------------------------------------------
# Surfaces to hug: anything with nearest(p) -> [point, normal] (or a Callable doing the same)
# ---------------------------------------------------------------------------------------------------------------------

## a tube along a polyline of Vector4(x, y, z, radius): a limb, a root, a pipe, a column (radius may vary)
class TubeSurface:
	extends RefCounted
	var pts: Array = []

	func _init(points: Array) -> void:
		pts = points

	func nearest(p: Vector3) -> Array:
		var best_d := INF
		var best_c := Vector3.ZERO
		var best_r := 0.0
		for i: int in range(pts.size() - 1):
			var a4: Vector4 = pts[i]
			var b4: Vector4 = pts[i + 1]
			var a := Vector3(a4.x, a4.y, a4.z)
			var b := Vector3(b4.x, b4.y, b4.z)
			var ab := b - a
			var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-8), 0.0, 1.0)
			var c := a + ab * t
			var r := lerpf(a4.w, b4.w, t)
			var d := p.distance_to(c) - r
			if d < best_d:
				best_d = d
				best_c = c
				best_r = r
		var n := p - best_c
		if n.length_squared() < 1e-8:
			n = Vector3.RIGHT
		n = n.normalized()
		return [best_c + n * best_r, n]


## a triangle mesh (a wall, a ruin, a rock), in world space by xform; nearest point found on a uniform grid of triangles
class MeshSurface:
	extends RefCounted
	var tri_a := PackedVector3Array()
	var tri_b := PackedVector3Array()
	var tri_c := PackedVector3Array()
	var cell := 1.0
	var grid := {}
	var lo := Vector3.ZERO
	var two_sided := false

	func _init(mesh: Mesh, xform := Transform3D.IDENTITY, cell_m := 2.0, both_sides := false) -> void:
		cell = cell_m
		two_sided = both_sides
		var faces := mesh.get_faces()
		var aabb := AABB()
		for i: int in range(0, faces.size(), 3):
			var a := xform * faces[i]
			var b := xform * faces[i + 1]
			var c := xform * faces[i + 2]
			tri_a.append(a)
			tri_b.append(b)
			tri_c.append(c)
			if i == 0:
				aabb = AABB(a, Vector3.ZERO)
			aabb = aabb.expand(a).expand(b).expand(c)
		lo = aabb.position
		for t: int in range(tri_a.size()):
			var tb := AABB(tri_a[t], Vector3.ZERO).expand(tri_b[t]).expand(tri_c[t])
			var k0 := _key(tb.position)
			var k1 := _key(tb.end)
			for x: int in range(k0.x, k1.x + 1):
				for y: int in range(k0.y, k1.y + 1):
					for z: int in range(k0.z, k1.z + 1):
						var k := Vector3i(x, y, z)
						# a PackedInt32Array is a value: append to it, then store it back
						var ids: PackedInt32Array = grid.get(k, PackedInt32Array())
						ids.append(t)
						grid[k] = ids

	func _key(p: Vector3) -> Vector3i:
		var q := (p - lo) / cell
		return Vector3i(floori(q.x), floori(q.y), floori(q.z))

	func nearest(p: Vector3) -> Array:
		var k := _key(p)
		if tri_a.is_empty():
			return [p, Vector3.UP]
		var best_d := INF
		var best_p := p
		var best_n := Vector3.UP
		var seen := {}
		for ring: int in range(0, 8):
			for x: int in range(k.x - ring, k.x + ring + 1):
				for y: int in range(k.y - ring, k.y + ring + 1):
					for z: int in range(k.z - ring, k.z + ring + 1):
						if maxi(absi(x - k.x), maxi(absi(y - k.y), absi(z - k.z))) != ring:
							continue
						var ids: Variant = grid.get(Vector3i(x, y, z))
						if ids == null:
							continue
						for t: int in (ids as PackedInt32Array):
							if seen.has(t):
								continue
							seen[t] = true
							var c := KVines.closest_on_triangle(p, tri_a[t], tri_b[t], tri_c[t])
							var d := p.distance_squared_to(c)
							if d < best_d:
								best_d = d
								best_p = c
								best_n = (tri_b[t] - tri_a[t]).cross(tri_c[t] - tri_a[t])
			# a hit inside this ring is final once the next ring cannot be nearer
			if best_d < INF and sqrt(best_d) <= float(ring) * cell:
				break
		# Godot's front faces wind clockwise, so the cross product above points inward: the outside is its negative. The
		# face's own side is used, not the query's: a step that cut a corner into the solid is put back outside, not deeper.
		# two_sided (a card, a leaf wall with no inside): the side the query is on.
		if best_n.length_squared() < 1e-12:
			best_n = Vector3.UP
		best_n = -best_n.normalized()
		if two_sided and (p - best_p).dot(best_n) < 0.0:
			best_n = -best_n
		return [best_p, best_n]


## Ericson, Real-Time Collision Detection 5.1.5
static func closest_on_triangle(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var den := 1.0 / (va + vb + vc)
	return a + ab * (vb * den) + ac * (vc * den)


static func _near(surf: Variant, p: Vector3) -> Array:
	if surf is Callable:
		return (surf as Callable).call(p)
	return (surf as Object).call("nearest", p)


# ---------------------------------------------------------------------------------------------------------------------
# Growth (MeshVine)
# ---------------------------------------------------------------------------------------------------------------------

## grows a strand over `surf` from `start` heading `dir0`; draws it (tube + leaves) into B. Returns
## {"pts": Array[Vector4] (centre, radius), "nrm": Array[Vector3] (surface normal at each point), "length": metres}.
## filter (optional Callable(p: Vector3) -> bool): a step whose point it refuses ends the strand there.
static func grow_hug(B: Batch, surf: Variant, start: Vector3, dir0: Vector3, P := {}, filter := Callable()) -> Dictionary:
	var rng := B.rng
	var step: float = _p(P, "step")
	var L: float = float(_p(P, "length")) * (1.0 + (rng.randf() * 2.0 - 1.0) * float(_p(P, "length_jitter")))
	var n_steps: int = maxi(2, int(L / step))
	var r0: float = _p(P, "r0")
	var r1: float = _p(P, "r1")
	var fo: float = _p(P, "falloff")
	var off: float = _p(P, "offset")
	var wander: float = float(_p(P, "wander")) * step
	var climb: float = _p(P, "climb")
	var hit := _near(surf, start)
	var nrm: Vector3 = hit[1]
	var p: Vector3 = (hit[0] as Vector3) + nrm * (off + r0)
	var d := _on_plane(dir0, nrm)
	var phase := rng.randf() * TAU
	var pts: Array = [Vector4(p.x, p.y, p.z, r0)]
	var nrms: Array = [nrm]
	var walked := 0.0
	for i: int in range(n_steps):
		var t := float(i + 1) / float(n_steps)
		var r := lerpf(r0, r1, pow(t, fo))
		# wander about the normal: noise plus a slow sine, so strands meander rather than jitter
		var ang := (rng.randf() * 2.0 - 1.0) * wander + sin(phase + float(i) * 0.37) * wander * 0.8
		d = d.rotated(nrm, ang)
		if climb > 0.0:
			d = (d + _on_plane(Vector3.UP, nrm) * climb * step).normalized()
		var q := p + d * step
		var h2 := _near(surf, q)
		var n2: Vector3 = h2[1]
		var p2: Vector3 = (h2[0] as Vector3) + n2 * (off + r)
		var mv := p2 - p
		if mv.length() < step * 0.25:
			break   # stalled in a concave corner
		if filter.is_valid() and not bool(filter.call(p2)):
			break
		walked += mv.length()
		d = _on_plane(mv, n2)
		p = p2
		nrm = n2
		pts.append(Vector4(p.x, p.y, p.z, r))
		nrms.append(nrm)
	if pts.size() < 3:
		return {"pts": [], "nrm": [], "length": 0.0}
	tube(B, pts, P)
	leaves_along(B, pts, nrms, P)
	return {"pts": pts, "nrm": nrms, "length": walked}


static func _on_plane(v: Vector3, n: Vector3) -> Vector3:
	var w := v - n * v.dot(n)
	if w.length_squared() < 1e-8:
		w = n.cross(Vector3.RIGHT if absf(n.x) < 0.9 else Vector3.FORWARD)
	return w.normalized()


# ---------------------------------------------------------------------------------------------------------------------
# Hanging (VineCurves)
# ---------------------------------------------------------------------------------------------------------------------

## a festoon between two anchors (an edge's two ends, two limbs): a cubic bezier whose handles are pulled down by
## droop x span. Returns the points drawn.
static func hang_between(B: Batch, a: Vector3, b: Vector3, P := {}) -> Array:
	var span := a.distance_to(b)
	var drp: float = float(_p(P, "droop")) * span * lerpf(0.75, 1.25, B.rng.randf())
	var c1 := a.lerp(b, 0.25) + Vector3.DOWN * drp * 1.33
	var c2 := a.lerp(b, 0.75) + Vector3.DOWN * drp * 1.33
	var r0: float = _p(P, "r0")
	var r1: float = maxf(float(_p(P, "r1")), r0 * 0.55)   # a festoon is rooted at both ends: it thins to the middle only
	var n := maxi(4, int(ceil(span * 1.3 / float(_p(P, "step")))))
	var pts: Array = []
	for i: int in range(n + 1):
		var t := float(i) / float(n)
		var q := _bez(a, c1, c2, b, t)
		var mid := 1.0 - absf(t * 2.0 - 1.0)
		pts.append(Vector4(q.x, q.y, q.z, lerpf(r0, r1, pow(mid, float(_p(P, "falloff"))))))
	tube(B, pts, P)
	leaves_along(B, pts, [], P)
	return pts


## a strand dropping from `top`: bezier handles swing it sideways (sway) and the tip may curl up. Returns the points.
static func hang_drop(B: Batch, top: Vector3, length: float, P := {}) -> Array:
	var rng := B.rng
	var Lr := length * (1.0 + (rng.randf() * 2.0 - 1.0) * float(_p(P, "length_jitter")))
	var sway: float = float(_p(P, "sway")) * Lr
	var ang := rng.randf() * TAU
	var side := Vector3(cos(ang), 0.0, sin(ang))
	var side2 := Vector3(-side.z, 0.0, side.x)
	var curl: float = float(_p(P, "tip_curl")) * Lr
	var drp: float = float(_p(P, "droop"))
	var c1 := top + Vector3.DOWN * Lr * 0.33 + side * sway * (0.6 + drp)
	var c2 := top + Vector3.DOWN * Lr * 0.70 - side * sway * 0.5 + side2 * sway * 0.4
	var e := top + Vector3.DOWN * (Lr - curl) + side * sway * 0.3 + side2 * curl * 0.5
	var r0: float = _p(P, "r0")
	var r1: float = _p(P, "r1")
	var n := maxi(4, int(ceil(Lr / float(_p(P, "step")))))
	var pts: Array = []
	for i: int in range(n + 1):
		var t := float(i) / float(n)
		var q := _bez(top, c1, c2, e, t)
		pts.append(Vector4(q.x, q.y, q.z, lerpf(r0, r1, pow(t, float(_p(P, "falloff"))))))
	tube(B, pts, P)
	leaves_along(B, pts, [], P)
	return pts


static func _bez(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
	var u := 1.0 - t
	return a * (u * u * u) + b * (3.0 * u * u * t) + c * (3.0 * u * t * t) + d * (t * t * t)


# ---------------------------------------------------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------------------------------------------------

## a tapered tube along Vector4(x, y, z, r) points, parallel-transport frames, the bark strip wrapped once round
static func tube(B: Batch, pts: Array, P := {}) -> void:
	var n := pts.size()
	if n < 2:
		return
	var sides: int = _p(P, "sides")
	var kind: String = _p(P, "bark")
	var st := B.bark_st(kind)
	var base: int = B.nv[kind]
	var r_ref := maxf((pts[0] as Vector4).w * 0.75, 0.004)
	var v_per_m := 1.0 / (STRIP_ASPECT * TAU * r_ref)
	var u_off := B.rng.randf()
	var prev_t := Vector3.ZERO
	var side := Vector3.ZERO
	var arc := 0.0
	for i: int in range(n):
		var p4: Vector4 = pts[i]
		var c := Vector3(p4.x, p4.y, p4.z)
		var a4: Vector4 = pts[maxi(i - 1, 0)]
		var b4: Vector4 = pts[mini(i + 1, n - 1)]
		var tg := (Vector3(b4.x, b4.y, b4.z) - Vector3(a4.x, a4.y, a4.z)).normalized()
		if i == 0:
			side = tg.cross(Vector3.UP if absf(tg.y) < 0.95 else Vector3.RIGHT).normalized()
		else:
			arc += c.distance_to(Vector3((pts[i - 1] as Vector4).x, (pts[i - 1] as Vector4).y, (pts[i - 1] as Vector4).z))
			# parallel transport: rotate the frame by the turn from the previous tangent
			var ax := prev_t.cross(tg)
			if ax.length_squared() > 1e-10:
				side = side.rotated(ax.normalized(), prev_t.angle_to(tg))
			side = (side - tg * side.dot(tg)).normalized()
		prev_t = tg
		var up := side.cross(tg)
		for s: int in range(sides + 1):
			var th := float(s) / float(sides) * TAU
			var dn := side * cos(th) + up * sin(th)
			st.set_normal(dn)
			st.set_uv(Vector2(u_off + float(s) / float(sides), arc * v_per_m))
			st.add_vertex(c + dn * p4.w)
	# winding: Godot's front faces are clockwise seen from outside; check the first quad and keep its order
	var flip := false
	if n >= 2:
		var p00 := Vector3((pts[0] as Vector4).x, (pts[0] as Vector4).y, (pts[0] as Vector4).z)
		var p10 := Vector3((pts[1] as Vector4).x, (pts[1] as Vector4).y, (pts[1] as Vector4).z)
		var t0 := (p10 - p00).normalized()
		var s0 := t0.cross(Vector3.UP if absf(t0.y) < 0.95 else Vector3.RIGHT).normalized()
		var u0 := s0.cross(t0)
		var r0 := (pts[0] as Vector4).w
		var a := p00 + s0 * r0
		var b := p00 + (s0 * cos(TAU / sides) + u0 * sin(TAU / sides)) * r0
		var c2 := p10 + s0 * (pts[1] as Vector4).w
		flip = (b - a).cross(c2 - a).dot(s0) > 0.0
	var ring := sides + 1
	for i: int in range(n - 1):
		for s: int in range(sides):
			var i00 := base + i * ring + s
			var i01 := i00 + 1
			var i10 := i00 + ring
			var i11 := i10 + 1
			if flip:
				st.add_index(i00); st.add_index(i10); st.add_index(i01)
				st.add_index(i01); st.add_index(i10); st.add_index(i11)
			else:
				st.add_index(i00); st.add_index(i01); st.add_index(i10)
				st.add_index(i01); st.add_index(i11); st.add_index(i10)
	B.nv[kind] = base + n * ring
	B.tris += (n - 1) * sides * 2
	B.strands += 1


## leaf cards along a drawn strand. nrms: the surface normal at each point for a hugging strand (leaves lie out from the
## surface), or empty for a hanging one (leaves spread round it, faces to the sky).
static func leaves_along(B: Batch, pts: Array, nrms: Array, P := {}) -> void:
	var every: float = _p(P, "leaf_every")
	if every <= 0.0 or pts.size() < 2:
		return
	var rng := B.rng
	var w: Array = _p(P, "leaf_weights")
	var w_sum := 0.0
	for x: Variant in w:
		w_sum += float(x)
	var size0: float = _p(P, "leaf_size")
	var sj: float = _p(P, "leaf_size_jitter")
	var lift: float = _p(P, "leaf_lift")
	var start: float = _p(P, "leaf_start")
	var end_every: float = _p(P, "leaf_end_every")
	var end_top: float = _p(P, "leaf_end_top")
	var end_tip: float = _p(P, "leaf_end_tip")
	var end_count: int = _p(P, "leaf_end_count")
	var end_size: float = _p(P, "leaf_end_size")
	# arc lengths
	var cum: Array[float] = [0.0]
	for i: int in range(1, pts.size()):
		var a: Vector4 = pts[i - 1]
		var b: Vector4 = pts[i]
		cum.append(cum[i - 1] + Vector3(a.x, a.y, a.z).distance_to(Vector3(b.x, b.y, b.z)))
	var total: float = cum[cum.size() - 1]
	var s := total * start + rng.randf() * every
	var seg := 0
	var alt := 1.0
	while s < total:
		while seg < pts.size() - 2 and cum[seg + 1] < s:
			seg += 1
		var f := clampf((s - cum[seg]) / maxf(cum[seg + 1] - cum[seg], 1e-6), 0.0, 1.0)
		var a4: Vector4 = pts[seg]
		var b4: Vector4 = pts[seg + 1]
		var c := Vector3(a4.x, a4.y, a4.z).lerp(Vector3(b4.x, b4.y, b4.z), f)
		var r := lerpf(a4.w, b4.w, f)
		var tg := (Vector3(b4.x, b4.y, b4.z) - Vector3(a4.x, a4.y, a4.z)).normalized()
		var t_frac := s / total
		# the bunched ends: near the root and the tip, leaves closer together, several to a node, and larger
		var at_end := end_every > 0.0 and (t_frac < end_top or t_frac > 1.0 - end_tip)
		var count := end_count if at_end else 1
		var base_ang := rng.randf() * TAU
		for ln: int in range(count):
			alt = -alt
			# which leaf
			var pick := rng.randf() * w_sum
			var li := 0
			for k: int in range(w.size()):
				pick -= float(w[k])
				if pick <= 0.0:
					li = k
					break
			var sz := size0 * (1.0 + (rng.randf() * 2.0 - 1.0) * sj) * lerpf(1.0, 0.7, t_frac) * (end_size if at_end else 1.0)
			var out: Vector3
			var leaf_up: Vector3
			var face: Vector3
			if not nrms.is_empty():
				var na: Vector3 = nrms[seg]
				var nb: Vector3 = nrms[mini(seg + 1, nrms.size() - 1)]
				out = na.lerp(nb, f).normalized()
				# along the surface, to one side of the strand and a little upward, the petiole lifting it off the surface
				var sideways := tg.cross(out) * alt
				var along := (sideways * 0.8 + tg * (rng.randf() - 0.3) + _on_plane(Vector3.UP, out) * 0.5).normalized()
				leaf_up = (along + out * lift).normalized()
				face = (out - leaf_up * out.dot(leaf_up)).normalized()
			else:
				# a node's leaves spread evenly round the strand, each a little off its share
				var ang := base_ang + float(ln) * TAU / float(count) + (rng.randf() - 0.5) * 0.8
				var perp := tg.cross(Vector3.UP if absf(tg.y) < 0.95 else Vector3.RIGHT).normalized()
				out = perp.rotated(tg, ang)
				leaf_up = (out + Vector3.DOWN * 0.25 + tg * 0.15).normalized()
				face = Vector3.UP - leaf_up * leaf_up.y
				if face.length_squared() < 1e-4:
					face = tg - leaf_up * leaf_up.dot(tg)
				face = face.normalized()
			# random roll about the leaf's own axis (Curve to Vine's random rotation)
			face = face.rotated(leaf_up, (rng.randf() * 2.0 - 1.0) * 0.6)
			_leaf_card(B, c + out * r * 0.8, leaf_up, face, sz, li, rng.randf())
		s += (end_every if at_end else every) * lerpf(0.6, 1.4, rng.randf())


## one leaf card: 3 x 3 vertices, folded at the midrib and drooping at the tip, hinged at the stem's foot
static func _leaf_card(B: Batch, foot: Vector3, up: Vector3, face: Vector3, size: float, li: int, h: float) -> void:
	var D: Dictionary = LEAVES[li]
	var box: Rect2 = D["box"]
	var ft: Vector2 = D["foot"]
	var k := size / box.size.y   # metres per atlas unit, so the leaf's opaque height is `size`
	var right := up.cross(face).normalized()
	var fold := lerpf(0.10, 0.28, h)
	var droop := lerpf(0.05, 0.25, fposmod(h * 7.31, 1.0))
	var st := B.leaf
	var base := B.nl
	var us := [box.position.x, ft.x, box.end.x]
	var vs := [box.end.y, lerpf(box.end.y, box.position.y, 0.5), box.position.y]
	for j: int in range(3):
		for i: int in range(3):
			var u: float = us[i]
			var v: float = vs[j]
			var x := (u - ft.x) * k
			var y := (ft.y - v) * k
			var edge := absf(x) / maxf(box.size.x * k * 0.5, 1e-4)
			var z := -fold * absf(x) - droop * size * pow(maxf(y, 0.0) / size, 2.0)
			var p := foot + right * x + up * y + face * z
			var nn := (face + right * signf(x) * fold * 0.8 + up * droop * 0.6 * (y / size)).normalized()
			if edge < 0.01:
				nn = (face + up * droop * 0.6 * (y / size)).normalized()
			st.set_normal(nn)
			st.set_uv(Vector2(u, v))
			st.add_vertex(p)
	# clockwise seen from the face side
	var flip := right.cross(up).dot(face) > 0.0
	for j: int in range(2):
		for i: int in range(2):
			var a := base + j * 3 + i
			var b := a + 1
			var c := a + 3
			var d := c + 1
			if flip:
				st.add_index(a); st.add_index(c); st.add_index(b)
				st.add_index(b); st.add_index(c); st.add_index(d)
			else:
				st.add_index(a); st.add_index(b); st.add_index(c)
				st.add_index(b); st.add_index(d); st.add_index(c)
	B.nl = base + 9
	B.leaves += 1
	B.tris += 8


# ---------------------------------------------------------------------------------------------------------------------
# Materials (the pack's maps; cached for the session)
# ---------------------------------------------------------------------------------------------------------------------
static var _mats := {}
static var _mx := Mutex.new()


static func materials() -> Dictionary:
	_mx.lock()
	if _mats.is_empty() and available():
		for kind: String in ["bark", "mossy"]:
			var pre := "bark" if kind == "bark" else "mossy_bark"
			var m := StandardMaterial3D.new()
			m.albedo_texture = KratorKmat._tex(TEX_DIR + "/%s_albedo.jpg" % pre, {}, "albedo")
			m.normal_enabled = true
			m.normal_texture = KratorKmat._tex(TEX_DIR + "/%s_normal.png" % pre, {}, "normal")
			m.normal_scale = 1.0
			m.roughness_texture = KratorKmat._tex(TEX_DIR + "/%s_roughness.jpg" % pre, {}, "data")
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			m.roughness = 1.0
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			_mats[kind] = m
		var lm := StandardMaterial3D.new()
		lm.albedo_texture = KratorKmat._tex(TEX_DIR + "/leaf_albedo.png", {}, "albedo")
		lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		lm.alpha_scissor_threshold = 0.5
		lm.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
		lm.cull_mode = BaseMaterial3D.CULL_DISABLED
		lm.normal_enabled = true
		lm.normal_texture = KratorKmat._tex(TEX_DIR + "/leaf_normal.png", {}, "normal")
		lm.roughness_texture = KratorKmat._tex(TEX_DIR + "/leaf_roughness.jpg", {}, "data")
		lm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		lm.roughness = 1.0
		# light through the leaf from behind, as the canopy's own leaves do
		lm.backlight_enabled = true
		lm.backlight = Color(0.16, 0.24, 0.06)
		lm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_mats["leaf"] = lm
	var out := _mats
	_mx.unlock()
	return out
