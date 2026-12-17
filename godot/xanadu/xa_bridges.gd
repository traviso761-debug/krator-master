extends RefCounted
## THE PROVINCES' TIMBER BRIDGES (the owner, 2026-12-16: "here the road runs thru an orchard and over a stream with no bridge"):
## every village lane, road and farm track that crosses a stream (settlements/theodiga/world/village_kit.js bridges(): a record
## {id, x, z, ry (along the way), half (the span's half: the stream's half width and its banks), w, y0, y1 (the ground at the
## deck's two ends)}, in the drawer's frame) is carried over it on a plank deck: two log stringers bank to bank, cross planks
## (wood.weathered_brown_planks), a trestle of two posts and a cap every PIER_GAP metres down past the bed, a rail each side on
## posts (wood.timber), the deck a straight ramp from one bank's ground to the other's with DECK_UP of camber at mid-span. The
## way's strip stops at the deck's ends (split_ways: its points within the span left out, an end point laid at each abutment), so
## no road is drawn down through the bed under the bridge. Each deck has a box collider in three pieces (walkers cross it).
## Drawn by the province's drawer (xanadu/xa_theodiga_town.gd build_bridges) for Theodiga's and Viridian's villages.

const PIER_GAP := 4.0
const DECK_T := 0.12        # plank thickness
const STRINGER := 0.28      # log stringer section
const DECK_UP := 0.35       # camber at mid-span
const RAIL_H := 1.0
const OVERLAP := 1.2        # the deck runs this far onto each bank past the span's end
const POST := 0.2


## the deck's top at s (-half-OVERLAP .. half+OVERLAP along the way) for a bridge record
static func deck_y(b: Dictionary, s: float) -> float:
	var half := float(b["half"]) + OVERLAP
	var t := clampf((s + half) / (2.0 * half), 0.0, 1.0)
	return lerpf(float(b["y0"]), float(b["y1"]), t) + 0.06 + DECK_UP * sin(PI * t)


## the ways with their strips stopped at their bridges' ends: a way with `bridges` [{x, z, half}] is cut into pieces, its points
## within a bridge's span (projected on the way, half + OVERLAP * 0.5 of the crossing) left out and an end point laid at the
## abutment. Ways with no bridges pass unchanged
static func split_ways(ways: Array) -> Array:
	var out: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var B: Array = w.get("bridges", [])
		if B.is_empty():
			out.append(w)
			continue
		var pts: Array = w["pts"]
		var piece: Array = []
		var prev_in := -1
		for i in range(pts.size()):
			var p: Array = pts[i]
			var inside := -1
			for k in range(B.size()):
				var b: Dictionary = B[k]
				if Vector2(float(p[0]) - float(b["x"]), _pz(p) - float(b["z"])).length() < float(b["half"]) + OVERLAP * 0.5:
					inside = k
					break
			if inside >= 0:
				if prev_in < 0 and not piece.is_empty():
					piece.append(_abut(piece[piece.size() - 1], B[inside]))
					if piece.size() >= 2:
						var w2 := w.duplicate()
						w2["pts"] = piece
						out.append(w2)
					piece = []
			else:
				if prev_in >= 0:
					piece.append(_abut(p, B[prev_in]))
				piece.append(p)
			prev_in = inside
		if piece.size() >= 2:
			var w3 := w.duplicate()
			w3["pts"] = piece
			out.append(w3)
	return out


## a way's point's z: [x, y, z] as laid, or [x, z] (the drawer's own ways)
static func _pz(p: Array) -> float:
	return float(p[2]) if p.size() > 2 else float(p[1])


## the abutment on the side of `p` (in p's own form): the bridge's centre plus its half span toward p
static func _abut(p: Array, b: Dictionary) -> Array:
	var c := Vector2(float(b["x"]), float(b["z"]))
	var d := Vector2(float(p[0]), _pz(p)) - c
	var e := c + d.normalized() * (float(b["half"]) + OVERLAP * 0.5) if d.length() > 0.01 else c
	return [e.x, float(p[1]), e.y] if p.size() > 2 else [e.x, e.y]


static func _box(st: SurfaceTool, size: Vector3, xf: Transform3D) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	st.append_from(bm, 0, xf)


static func build(parent: Node3D, bridges: Array, h: Callable, town: Object, name := "Bridges") -> Dictionary:
	var st := {"bridges": 0, "piers": 0}
	if bridges.is_empty():
		return st
	var root := Node3D.new()
	root.name = name
	parent.add_child(root)
	var deck := SurfaceTool.new()
	var frame := SurfaceTool.new()
	deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "BridgeDecks"
	root.add_child(body)
	for b_v: Variant in bridges:
		var b: Dictionary = b_v
		var c := Vector3(float(b["x"]), 0.0, float(b["z"]))
		var ry := float(b["ry"])
		var basis := Basis(Vector3.UP, ry)
		var u := basis * Vector3(0, 0, 1)      # along the way
		var side := basis * Vector3(1, 0, 0)
		var half := float(b["half"]) + OVERLAP
		var W := float(b["w"])
		var at := func(s: float, x: float, y: float) -> Vector3:
			return c + u * s + side * x + Vector3(0, y, 0)
		# the planks: one every 0.5 m across, each laid on the deck's line at its s
		var n_pl := int(ceil(2.0 * half / 0.5))
		for k in range(n_pl):
			var s0 := -half + k * (2.0 * half / n_pl)
			var s1 := s0 + 2.0 * half / n_pl
			var sm := 0.5 * (s0 + s1)
			var y := deck_y(b, sm) - DECK_T * 0.5
			var pitch := atan2(deck_y(b, s1) - deck_y(b, s0), s1 - s0)
			var xf := Transform3D(basis * Basis(Vector3.RIGHT, -pitch), at.call(sm, 0.0, y))
			_box(deck, Vector3(W, DECK_T, (s1 - s0) * 0.94), xf)
		# the stringers under the planks, in segments following the camber, and the rails
		var n_seg := 8
		for k in range(n_seg):
			var s0 := -half + k * (2.0 * half / n_seg)
			var s1 := s0 + 2.0 * half / n_seg
			var sm := 0.5 * (s0 + s1)
			var pitch := atan2(deck_y(b, s1) - deck_y(b, s0), s1 - s0)
			var L := (s1 - s0) / cos(pitch) + 0.05
			for sx: float in [-W * 0.35, W * 0.35]:
				_box(frame, Vector3(STRINGER, STRINGER, L), Transform3D(basis * Basis(Vector3.RIGHT, -pitch), at.call(sm, sx, deck_y(b, sm) - DECK_T - STRINGER * 0.5)))
			for sx: float in [-W * 0.5 + 0.08, W * 0.5 - 0.08]:
				_box(frame, Vector3(0.1, 0.12, L), Transform3D(basis * Basis(Vector3.RIGHT, -pitch), at.call(sm, sx, deck_y(b, sm) + RAIL_H)))
		# the rail posts, and a trestle (two posts and a cap) at each pier down past the ground under it
		var n_post := int(round(2.0 * half / 2.0))
		for k in range(n_post + 1):
			var s := -half + k * (2.0 * half / n_post)
			for sx: float in [-W * 0.5 + 0.08, W * 0.5 - 0.08]:
				var y := deck_y(b, s)
				_box(frame, Vector3(0.12, RAIL_H, 0.12), Transform3D(basis, at.call(s, sx, y + RAIL_H * 0.5)))
		var n_pier := maxi(1, int(round(2.0 * float(b["half"]) / PIER_GAP)))
		for k in range(n_pier + 1):
			var s := -float(b["half"]) + k * (2.0 * float(b["half"]) / n_pier)
			var top := deck_y(b, s) - DECK_T - STRINGER
			for sx: float in [-W * 0.35, W * 0.35]:
				var g := float(h.call(c.x + u.x * s + side.x * sx, c.z + u.z * s + side.z * sx))
				var bot := minf(g, top - 0.4) - 0.8
				_box(frame, Vector3(POST, top - bot, POST), Transform3D(basis, at.call(s, sx, 0.5 * (top + bot))))
			_box(frame, Vector3(W * 0.85, 0.18, 0.22), Transform3D(basis, at.call(s, 0.0, top - 0.09)))
			st["piers"] += 1
		# the walkers' deck: three boxes along the camber
		for k in range(3):
			var s0 := -half + k * (2.0 * half / 3.0)
			var s1 := s0 + 2.0 * half / 3.0
			var sm := 0.5 * (s0 + s1)
			var pitch := atan2(deck_y(b, s1) - deck_y(b, s0), s1 - s0)
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3(W, 0.3, (s1 - s0) / cos(pitch) + 0.1)
			cs.shape = sh
			cs.transform = Transform3D(basis * Basis(Vector3.RIGHT, -pitch), at.call(sm, 0.0, deck_y(b, sm) - 0.15))
			body.add_child(cs)
		st["bridges"] += 1
	var add := func(n: String, s: SurfaceTool, m: Material) -> void:
		var mi := MeshInstance3D.new()
		mi.name = n
		mi.mesh = s.commit()
		mi.material_override = m
		root.add_child(mi)
	add.call("Decks", deck, town.call("lib_mat", "wood.weathered_brown_planks", 2.0) as Material)
	add.call("Frames", frame, town.call("lib_mat", "wood.timber", 2.0) as Material)
	root.set_meta("stats", st)
	return st


## AUDITS (the villages' tests): a way's crossings of the streams with no bridge within its span; the strip points left within a
## bridge's span after split_ways; a field's quad within a way's tread (half its width and `pad`); a track's point in a building
## (a lot's box, turned)
static func _seg_x(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Variant:
	return Geometry2D.segment_intersects_segment(a, b, c, d)


static func unbridged(ways: Array, rivers: Array, bridges: Array) -> int:
	var n := 0
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var P: Array = w["pts"]
		for r_v: Variant in rivers:
			var R: Array = (r_v as Dictionary)["pts"]
			for i in range(1, P.size()):
				var a := Vector2(float(P[i - 1][0]), _pz(P[i - 1]))
				var b := Vector2(float(P[i][0]), _pz(P[i]))
				for j in range(1, R.size()):
					var q: Variant = _seg_x(a, b, Vector2(float(R[j - 1][0]), float(R[j - 1][1])), Vector2(float(R[j][0]), float(R[j][1])))
					if q == null:
						continue
					var hit := false
					for B_v: Variant in bridges:
						var B: Dictionary = B_v
						if (q as Vector2).distance_to(Vector2(float(B["x"]), float(B["z"]))) <= float(B["half"]):
							hit = true
							break
					if not hit:
						n += 1
	return n


static func strip_in_span(ways: Array, bridges: Array) -> int:
	var n := 0
	for w_v: Variant in ways:
		for p_v: Variant in ((w_v as Dictionary)["pts"] as Array):
			var p: Array = p_v
			for B_v: Variant in bridges:
				var B: Dictionary = B_v
				if Vector2(float(p[0]) - float(B["x"]), _pz(p) - float(B["z"])).length() < float(B["half"]):
					n += 1
					break
	return n


static func fields_on_ways(fields: Array, ways: Array, pad: float) -> int:
	var n := 0
	for f_v: Variant in fields:
		var c: Array = (f_v as Dictionary)["corners"]
		var r := Rect2(Vector2(float(c[0][0]), float(c[0][1])), Vector2.ZERO)
		for q: Variant in c:
			r = r.expand(Vector2(float((q as Array)[0]), float((q as Array)[1])))
		var hit := false
		for w_v: Variant in ways:
			var w: Dictionary = w_v
			var R := float(w.get("w", 4.0)) * 0.5 + pad
			var big := r.grow(R)
			var P: Array = w["pts"]
			for i in range(1, P.size()):
				var a := Vector2(float(P[i - 1][0]), _pz(P[i - 1]))
				var b := Vector2(float(P[i][0]), _pz(P[i]))
				var m := maxi(1, int(a.distance_to(b) * 2.0))
				for k in range(m + 1):
					var p := a.lerp(b, float(k) / m)
					if not big.has_point(p):
						continue
					var dx := maxf(0.0, maxf(r.position.x - p.x, p.x - r.end.x))
					var dz := maxf(0.0, maxf(r.position.y - p.y, p.y - r.end.y))
					if dx * dx + dz * dz < R * R:
						hit = true
						break
				if hit:
					break
			if hit:
				break
		if hit:
			n += 1
	return n


static func tracks_in_buildings(ways: Array, lots: Array) -> int:
	var n := 0
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		if str(w.get("cls", "")) != "track":
			continue
		for p_v: Variant in (w["pts"] as Array):
			var p: Array = p_v
			for L_v: Variant in lots:
				var L: Dictionary = L_v
				var B: Dictionary = L.get("box", L)
				var ry := float(B.get("ry", 0.0))
				var dx := float(p[0]) - float(B["x"])
				var dz := _pz(p) - float(B["z"])
				var u := dx * cos(ry) - dz * sin(ry)
				var v := dx * sin(ry) + dz * cos(ry)
				if absf(u) < float(B["w"]) * 0.5 + 0.5 and absf(v) < float(B["d"]) * 0.5 + 0.5:
					n += 1
					break
	return n
