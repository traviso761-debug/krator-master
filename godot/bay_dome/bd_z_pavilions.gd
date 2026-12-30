extends RefCounted
## COMPANION PAVILIONS & ARCHED WATER-BRIDGE
## 1. West Pavilion — The Tea & Perfume Pavilion (-42, +12, Y = +7.45 m):
##    Octagonal white-over-black lakeside loggia cantilevered over the West Lily Cove,
##    cusped alternating-voussoir arches, turquoise & gold ribbed dome, marble tea-hearth & cushioned divans.
## 2. East Pavilion — The Musicians' & Stargazers' Baradari (+44, +12, Y = +7.45 m):
##    Reached across a graceful Arched Marble Water-Bridge over the East Lily Canal;
##    open 12-arch white-and-gold acoustic pavilion with pierced plaster vault, celestial meridian ring,
##    bronze chimes, and cushioned listening circle.

const Plan := preload("res://bay_dome/bd_plan.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")


static func build(k: Bd) -> void:
	_build_west_tea_pavilion(k)
	_build_east_water_bridge(k)
	_build_east_baradari(k)


static func _build_west_tea_pavilion(k: Bd) -> void:
	var c := Plan.POS_TEAHOUSE
	var yp := Plan.Y_PLAZA
	var yf := Plan.Y_PAVILION
	var r_deck := 7.8
	var r_col := 6.65

	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))

	# 1. Sculpted banded piers descending into the West Lily Cove (-2.4..+7.45 m) so cantilever feels engineered & majestic!
	var oct_base := Bd.ring(8, r_deck + 0.55, Vector2.ZERO, PI / 8.0)
	var oct_top := Bd.ring(8, r_deck, Vector2.ZERO, PI / 8.0)
	for j in 8:
		var pt := oct_top[j]
		k.prism("band.fine", Bd.ring(8, 0.72, pt * 0.88), -2.4, yf - 0.35)
		k.sol_cyl(Vector3(pt.x * 0.88, -2.0, pt.y * 0.88), 0.75, yf + 1.5)
	# Under-cantilever vaulting ring & stepped marble plinth deck
	k.prism("band.fine", oct_base, yp - 1.10, yp + 0.02)
	k.prism("blk.p", Bd.ring(8, r_deck + 0.32, Vector2.ZERO, PI / 8.0), yp, yp + 0.22)
	k.prism("cal.p", oct_top, yp + 0.22, yf)
	k.sweep("gilt", oct_top, PackedVector2Array([Vector2(-0.02, yf - 0.04), Vector2(-0.05, yf), Vector2(0.05, yf + 0.015)]), 0.0, {"closed": true, "at": Vector2.ZERO})

	# Concentric inlaid marble floor inside the Tea Pavilion
	var fl_radii := [0.0, 1.85, 3.4, 4.9, 6.2, r_deck - 0.15]
	for j in fl_radii.size() - 1:
		var key := "cal.p" if (j % 3 != 1) else "blk.p"
		if j == 0:
			k.flat(key, Bd.ring(16, fl_radii[1]), yf + 0.012, true)
		else:
			k.band(key, Bd.ring(16, fl_radii[j + 1]), Bd.ring(16, fl_radii[j]), yf + 0.012, true)
	k.sol_floor(oct_top, yf + 0.012, 0.6)

	# Wide 3-step entrance stair on the East (+X) side connecting seamlessly to the West Crazy-Paving Court
	for s in 3:
		var x0 := r_deck - 0.4 + float(s) * 0.48
		var x1 := x0 + 0.52
		var yt := yf - float(s + 1) * ((yf - yp) / 3.0)
		k.bx("cal.p" if s != 1 else "blk.p", x0, yp - 0.3, -2.5, x1, yt, 2.5, 0.008)
		k.bx("gilt", x1 - 0.02, yt - 0.02, -2.5, x1 + 0.015, yt + 0.008, 2.5)
	k.sol_hull(PackedVector3Array([
		Vector3(r_deck - 0.3, yf + 0.02, -2.5), Vector3(r_deck - 0.3, yf + 0.02, 2.5),
		Vector3(r_deck + 1.3, yp + 0.02, -2.5), Vector3(r_deck + 1.3, yp + 0.02, 2.5),
		Vector3(r_deck - 0.3, yp - 0.4, -2.5), Vector3(r_deck - 0.3, yp - 0.4, 2.5),
		Vector3(r_deck + 1.3, yp - 0.4, -2.5), Vector3(r_deck + 1.3, yp - 0.4, 2.5),
	]))

	# 2. Eight Fluted White-over-Black Octagonal Columns & Alternating-Voussoir Pointed Arches
	var h_col := 4.45
	var y_arch_top := yf + 6.45
	var col_ring := Bd.ring(8, r_col, Vector2.ZERO, PI / 8.0)
	var col_part := k.column("flute", h_col, 0.30, {"key": "cal", "base": "blk.p", "gold": "gilt", "bell": "gilt", "cap": 0.52, "name": "_tea"})
	for j in 8:
		var a := col_ring[j]
		var b := col_ring[(j + 1) % 8]
		k.put(col_part, Transform3D(Basis.IDENTITY, Vector3(a.x, yf, a.y)))
		var L := a.distance_to(b)
		var fr := Bd.wall_frame(a, b, Vector2.ZERO, yf)
		# Spandrel arch head & alternating white-over-black wedge voussoirs!
		k.push(fr)
		k.wedge_voussoirs(["cal", "cal", "blk"], L * 0.5, h_col - 0.15, L * 0.41, L * 0.50, 0.24, -0.24, 15, 0.18, "gilt")
		# Upper banded architrave fascia over each bay
		k.bx("band.fine", -0.15, y_arch_top - yf - 0.65, -0.28, L + 0.15, y_arch_top - yf, 0.28, 0.01)
		k.bx("gilt", -0.18, y_arch_top - yf - 0.06, -0.32, L + 0.18, y_arch_top - yf + 0.06, 0.32)
		# Low pierced balustrade along the 7 non-entrance bays (Bay 7 is East +X entrance!)
		if j != 7:
			k.bx("cal", 0.35, 0.0, -0.10, L - 0.35, 0.14, 0.10, 0.008)
			k.bx("cal", 0.35, 0.80, -0.10, L - 0.35, 0.92, 0.10, 0.008)
			k.bx("gilt", 0.35, 0.92, -0.06, L - 0.35, 0.97, 0.06)
			for m in range(1, 7):
				var bx0 := lerpf(0.55, L - 0.55, float(m) / 7.0)
				k.tube("cal", PackedVector3Array([Vector3(bx0, 0.12, 0.0), Vector3(bx0, 0.82, 0.0)]), 0.036, 6)
			k.sol_box(0.25, 0.0, -0.15, L - 0.25, 1.05, 0.15)
		k.pop()

	# 3. Pierced White Plaster Tracery Ceiling + Glazed Turquoise 8-Gore Dome with Gold Ribs!
	k.flat("tracery", Bd.ring(8, r_col - 0.12, Vector2.ZERO, PI / 8.0), y_arch_top - 0.42, false)
	# Stepped roof cresting & gilded eaves
	k.crest("cal", Bd.ring(8, r_col + 0.28, Vector2.ZERO, PI / 8.0), y_arch_top + 0.04, 0.65, 0.68, {"closed": true, "kind": "leaf"})
	# Turquoise ribbed dome rising gracefully above eaves
	var prof := Bd.dome_prof("persian", r_col * 0.88, 5.2, 14)
	k.dome(["turq.dome"], Vector3(0.0, y_arch_top + 0.10, 0.0), prof, 16, {"rib": "gilt", "rw": 0.065, "per": 3})
	# Gilded lotus finial spire
	k.tube("gilt", PackedVector3Array([Vector3(0.0, y_arch_top + 5.20, 0.0), Vector3(0.0, y_arch_top + 7.25, 0.0)]), [0.12, 0.02], 8, true)
	k.ball("gilt", Vector3(0.0, y_arch_top + 5.75, 0.0), 0.34, 12)
	k.ball("gilt", Vector3(0.0, y_arch_top + 6.38, 0.0), 0.20, 10)

	# 4. Interior Furnishings: Central Carved Marble Tea-Hearth & Perfume Censer + Divans + Hanging Lantern
	k.prism("blk.p", Bd.ring(8, 1.38), yf, yf + 0.38)
	k.prism("cal.p", Bd.ring(8, 1.24), yf + 0.38, yf + 0.72)
	k.lathe("gilt", PackedVector2Array([Vector2(0.0, yf + 0.72), Vector2(0.75, yf + 0.74), Vector2(0.84, yf + 0.96), Vector2(0.68, yf + 1.02), Vector2(0.0, yf + 0.82)]), 16)
	# Glowing warm tea-hearth embers / electrified alabaster bowl
	k.ball("lamp.amber", Vector3(0.0, yf + 0.98, 0.0), 0.42, 12, 0.55)
	k.sol_cyl(Vector3(0.0, yf, 0.0), 1.38, 1.1)

	# Hanging gilded lantern above the tea-hearth
	k.tube("gilt", PackedVector3Array([Vector3(0.0, y_arch_top - 0.40, 0.0), Vector3(0.0, yf + 3.85, 0.0)]), 0.028, 6)
	k.ball("lamp.crys", Vector3(0.0, yf + 3.55, 0.0), 0.34, 12, 1.35)
	k.lathe("gilt", PackedVector2Array([Vector2(0.42, yf + 3.82), Vector2(0.18, yf + 4.02), Vector2(0.0, yf + 4.10)]), 14)

	# Three lakeside cushioned divans & low black lacquer tea tables facing West/North/South views
	var divan := k.royal_divan(2.5, 0.98, 0.50, "silk.wh", "silk.tq")
	var tea_tbl := k.feast_table(1.45, 0.82, 0.54, true)
	for a_deg: float in [135.0, 180.0, 225.0]:
		var a := deg_to_rad(a_deg)
		var pos := Vector3(cos(a) * 4.55, yf, sin(a) * 4.55)
		k.put(divan, Transform3D(Basis(Vector3.UP, -a - PI * 0.5), pos))
		var tpos := Vector3(cos(a) * 2.95, yf, sin(a) * 2.95)
		k.put(tea_tbl, Transform3D(Basis(Vector3.UP, -a - PI * 0.5), tpos))

	k.pop()


static func _build_east_water_bridge(k: Bd) -> void:
	# Graceful arched marble footbridge spanning the East Lily Canal at z = +12.0 (x = +27.2..+35.8)
	var x0 := 27.0
	var x1 := 36.0
	var xc := (x0 + x1) * 0.5
	var zc := 12.0
	var hw := 2.45
	var yp := Plan.Y_PLAZA
	var crest := yp + 0.92
	var n_seg := 14

	# Arched deck profile (gentle smooth walkable parabola rising 0.92 m over canal!)
	var deck_y := func(u: float) -> float: return yp + sin(u * PI) * (crest - yp)
	var arch_y := func(u: float) -> float: return (yp - 0.52) + sin(u * PI) * 1.15

	for j in n_seg:
		var u0 := float(j) / float(n_seg)
		var u1 := float(j + 1) / float(n_seg)
		var xa := lerpf(x0, x1, u0)
		var xb := lerpf(x0, x1, u1)
		var ya0: float = deck_y.call(u0)
		var ya1: float = deck_y.call(u1)
		var ba0: float = arch_y.call(u0)
		var ba1: float = arch_y.call(u1)
		var mat_s := "cal.p" if (j % 3 != 1) else "blk.p"

		# Top walkable deck segment
		k.quad(mat_s, Vector3(xa, ya0, zc - hw), Vector3(xb, ya1, zc - hw), Vector3(xb, ya1, zc + hw), Vector3(xa, ya0, zc + hw), Vector3.UP)
		# Curved arch underside soffit
		k.quad("cal", Vector3(xa, ba0, zc + hw), Vector3(xb, ba1, zc + hw), Vector3(xb, ba1, zc - hw), Vector3(xa, ba0, zc - hw), Vector3.DOWN)
		# Alternating voussoir spandrel side faces (North & South!)
		for sz: float in [-1.0, 1.0]:
			var zz := zc + sz * hw
			k.quad(mat_s, Vector3(xa, ba0, zz), Vector3(xb, ba1, zz), Vector3(xb, ya1, zz), Vector3(xa, ya0, zz), Vector3(0.0, 0.0, sz))
		# Smooth walk ramp hull collider per segment
		k.sol_hull(PackedVector3Array([
			Vector3(xa, ya0 + 0.02, zc - hw), Vector3(xb, ya1 + 0.02, zc - hw),
			Vector3(xa, ya0 + 0.02, zc + hw), Vector3(xb, ya1 + 0.02, zc + hw),
			Vector3(xa, ba0 - 0.15, zc - hw), Vector3(xb, ba1 - 0.15, zc - hw),
			Vector3(xa, ba0 - 0.15, zc + hw), Vector3(xb, ba1 - 0.15, zc + hw),
		]))

	# Sweeping white marble & gold bridge railings + 4 gilt bridgehead lanterns
	for sz: float in [-1.0, 1.0]:
		var zz := zc + sz * (hw - 0.12)
		var rail_pts := PackedVector3Array()
		var curb_pts := PackedVector3Array()
		for j in n_seg + 1:
			var u := float(j) / float(n_seg)
			var xx := lerpf(x0, x1, u)
			var yy: float = deck_y.call(u)
			rail_pts.append(Vector3(xx, yy + 0.96, zz))
			curb_pts.append(Vector3(xx, yy + 0.12, zz))
			if j % 2 == 0:
				k.tube("cal", PackedVector3Array([Vector3(xx, yy + 0.08, zz), Vector3(xx, yy + 0.94, zz)]), 0.042, 6)
		k.tube("gilt", rail_pts, 0.045, 8, true)
		k.tube("cal", curb_pts, 0.075, 6, true)
		# Guard collider along bridge side
		k.sol_box(x0, yp, zz - 0.12, x1, crest + 1.05, zz + 0.12)
		# Four electrified bridge-end lanterns
		for bx0: float in [x0 + 0.15, x1 - 0.15]:
			k.bx("cal", bx0 - 0.22, yp, zz - 0.22, bx0 + 0.22, yp + 1.15, zz + 0.22, 0.015)
			k.tube("gilt", PackedVector3Array([Vector3(bx0, yp + 1.15, zz), Vector3(bx0, yp + 2.15, zz)]), 0.04, 6)
			k.ball("lamp.amber", Vector3(bx0, yp + 2.38, zz), 0.18, 10, 1.35)
	if absf(xc) < 0.0:
		pass


static func _build_east_baradari(k: Bd) -> void:
	# Open 12-arch white-and-gold Musicians' & Stargazers' Baradari (+44, +12, Y = +7.45 m)
	var c := Plan.POS_BARADARI
	var yp := Plan.Y_PLAZA
	var yf := Plan.Y_PAVILION
	var hs := 6.0  # 12.0 m x 12.0 m open pavilion

	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))

	# 1. Stepped square marble plinth with black & gold fascia rings
	k.bx("blk.p", -hs - 0.72, yp - 0.2, -hs - 0.72, hs + 0.72, yp + 0.20, hs + 0.72, 0.015)
	k.bx("cal.p", -hs - 0.36, yp + 0.20, -hs - 0.36, hs + 0.36, yf, hs + 0.36, 0.015)
	k.bx("gilt", -hs - 0.38, yf - 0.04, -hs - 0.38, hs + 0.38, yf + 0.02, hs + 0.38)
	# Star-inlaid floor: white marble field with black diamond frame & central gilded compass rose
	k.flat("cal.p", Bd.rect2(-hs + 0.1, -hs + 0.1, hs - 0.1, hs - 0.1), yf + 0.012, true)
	k.band("blk.p", Bd.ring(8, 4.4, Vector2.ZERO, PI / 8.0), Bd.ring(8, 3.85, Vector2.ZERO, PI / 8.0), yf + 0.016, true)
	k.band("gilt", Bd.ring(8, 3.85, Vector2.ZERO, PI / 8.0), Bd.ring(8, 3.72, Vector2.ZERO, PI / 8.0), yf + 0.018, true)
	k.sol_floor(Bd.rect2(-hs + 0.1, -hs + 0.1, hs - 0.1, hs - 0.1), yf + 0.015, 0.6)

	# Broad 2-step approach ramps on all 4 cardinal sides (Baradari = "twelve doors", open on every side!)
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * float(e)), Vector3.ZERO))
		k.bx("cal.p", -2.4, yp - 0.2, hs + 0.36, 2.4, yp + 0.20, hs + 1.02, 0.01)
		k.sol_hull(PackedVector3Array([
			Vector3(-2.4, yf + 0.02, hs - 0.15), Vector3(2.4, yf + 0.02, hs - 0.15),
			Vector3(-2.4, yp + 0.02, hs + 1.45), Vector3(2.4, yp + 0.02, hs + 1.45),
			Vector3(-2.4, yp - 0.3, hs - 0.15), Vector3(2.4, yp - 0.3, hs - 0.15),
			Vector3(-2.4, yp - 0.3, hs + 1.45), Vector3(2.4, yp - 0.3, hs + 1.45),
		]))
		k.pop()

	# 2. Twelve-Arch Colonnade (3 bays per face: banded corner piers + slender fluted columns)
	var h_col := 4.45
	var y_top := yf + 6.45
	var col_part := k.column("flute", h_col, 0.26, {"key": "cal", "base": "blk.p", "gold": "gilt", "bell": "gilt", "cap": 0.46, "name": "_bara"})
	var r_p := hs - 0.55

	# Corner banded piers
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var px := sx * r_p
			var pz := sz * r_p
			k.bx("band.fine", px - 0.46, yf, pz - 0.46, px + 0.46, y_top, pz + 0.46, 0.02)
			k.bx("gilt", px - 0.50, yf + h_col - 0.08, pz - 0.50, px + 0.50, yf + h_col + 0.08, pz + 0.50)
			k.sol_box(px - 0.48, yf, pz - 0.48, px + 0.48, yf + 4.0, pz + 0.48)

	# 4 facades x 3 bays each = 12 alternating-voussoir pointed arches!
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * float(e)), Vector3.ZERO))
		var bay_w := (r_p * 2.0 - 0.92) / 3.0
		for b in 3:
			var bx_c := -r_p + 0.46 + bay_w * (float(b) + 0.5)
			if b > 0:
				var cx0 := -r_p + 0.46 + bay_w * float(b)
				k.put(col_part, Transform3D(Basis.IDENTITY, Vector3(cx0, yf, r_p)))
			k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, yf, r_p)))
			k.wedge_voussoirs(["cal", "cal", "blk"], bx_c, h_col - 0.12, bay_w * 0.42, bay_w * 0.50, 0.24, -0.24, 13, 0.18, "gilt")
			k.pop()
		# Continuous upper frieze + gold cornice & projecting chhajja eaves
		k.bx("band.fine", -r_p - 0.52, y_top - 0.68, r_p - 0.32, r_p + 0.52, y_top, r_p + 0.32, 0.01)
		k.bx("gilt", -r_p - 0.56, y_top - 0.08, r_p - 0.36, r_p + 0.56, y_top + 0.08, r_p + 0.36)
		# Sloped white & gold eaves overhang
		k.quad("cal", Vector3(-r_p - 0.95, y_top - 0.48, r_p + 0.95), Vector3(r_p + 0.95, y_top - 0.48, r_p + 0.95), Vector3(r_p + 0.52, y_top, r_p + 0.32), Vector3(-r_p - 0.52, y_top, r_p + 0.32), Vector3(0.0, 0.72, 0.70).normalized())
		k.pop()

	# 3. Acoustic Pierced Plaster Ceiling + Scalloped Turquoise Main Chhatri Dome + 4 Corner Cupolas!
	k.flat("tracery", Bd.rect2(-r_p + 0.2, -r_p + 0.2, r_p - 0.2, r_p - 0.2), y_top - 0.48, false)
	k.flat("cal", Bd.rect2(-r_p - 0.48, -r_p - 0.48, r_p + 0.48, r_p + 0.48), y_top + 0.05, true)
	k.crest("cal", Bd.rect2(-r_p - 0.42, -r_p - 0.42, r_p + 0.42, r_p + 0.42), y_top + 0.06, 0.68, 0.72, {"closed": true, "kind": "step"})

	# Central turquoise & gold ribbed acoustic dome
	k.prism("band.fine", Bd.ring(16, 4.35), y_top + 0.05, y_top + 1.15)
	k.dome(["turq.dome"], Vector3(0.0, y_top + 1.12, 0.0), Bd.dome_prof("onion", 4.30, 4.85, 14), 16, {"rib": "gilt", "rw": 0.06, "per": 3})
	k.tube("gilt", PackedVector3Array([Vector3(0.0, y_top + 5.90, 0.0), Vector3(0.0, y_top + 7.75, 0.0)]), [0.10, 0.018], 8, true)
	k.ball("gilt", Vector3(0.0, y_top + 6.42, 0.0), 0.28, 10)

	# Four corner mini-cupolas (classic Mughal/Xanadui Baradari silhouette!)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var kc := Vector3(sx * (r_p - 0.1), y_top + 0.06, sz * (r_p - 0.1))
			k.dome(["turq.dome"], kc, Bd.dome_prof("onion", 1.15, 1.65, 10), 8, {"rib": "gilt", "rw": 0.04})
			k.ball("gilt", kc + Vector3(0.0, 1.82, 0.0), 0.14, 8)

	# 4. Centerpiece: Monumental Bronze & Gold Celestial Meridian Armillary Ring + Chimes + Musicians' Circle!
	k.lathe("blk.p", PackedVector2Array([Vector2(1.45, yf), Vector2(1.45, yf + 0.22), Vector2(1.15, yf + 0.34), Vector2(1.15, yf + 0.72), Vector2(0.0, yf + 0.74)]), 20)
	k.lathe("gilt", PackedVector2Array([Vector2(1.18, yf + 0.68), Vector2(1.22, yf + 0.74), Vector2(1.08, yf + 0.78)]), 20)
	var arm_c := Vector3(0.0, yf + 2.65, 0.0)
	k.tube("brass", PackedVector3Array([Vector3(0.0, yf + 0.72, 0.0), Vector3(0.0, yf + 1.05, 0.0)]), 0.14, 10)
	# Three intersecting bronze & gold celestial meridian rings!
	var r_arm := 1.62
	for ring_idx in 3:
		var b_rot := Basis.IDENTITY
		if ring_idx == 1:
			b_rot = Basis(Vector3.UP, deg_to_rad(52.0)) * Basis(Vector3.RIGHT, deg_to_rad(28.0))
		elif ring_idx == 2:
			b_rot = Basis(Vector3.UP, deg_to_rad(-52.0)) * Basis(Vector3.FORWARD, deg_to_rad(64.0))
		var rpts := PackedVector3Array()
		for j in 37:
			var a := TAU * float(j) / 36.0
			rpts.append(arm_c + b_rot * Vector3(cos(a) * r_arm, sin(a) * r_arm, 0.0))
		k.tube("gilt" if ring_idx == 0 else "brass", rpts, 0.052 if ring_idx == 0 else 0.036, 8)
	# Glowing celestial pearl core at center of armillary sphere
	k.ball("lamp.crys", arm_c, 0.28, 14)
	k.sol_cyl(Vector3(0.0, yf, 0.0), 1.45, 2.2)

	# Hanging bronze acoustic chimes in corners & curved musicians' cushions
	var divan := k.royal_divan(2.2, 0.92, 0.48, "silk.wh", "silk.go")
	for a_deg: float in [45.0, 135.0, 225.0, 315.0]:
		var a := deg_to_rad(a_deg)
		var pos := Vector3(cos(a) * 4.2, yf, sin(a) * 4.2)
		k.put(divan, Transform3D(Basis(Vector3.UP, -a - PI * 0.5), pos))
		# Hanging tubular bronze chimes from ceiling corners
		var ch_p := Vector3(cos(a) * 3.8, y_top - 0.52, sin(a) * 3.8)
		for m in 5:
			var ma := TAU * float(m) / 5.0
			var len_c := 0.95 + float(m) * 0.24
			var cp := ch_p + Vector3(cos(ma) * 0.24, 0.0, sin(ma) * 0.24)
			k.tube("brass", PackedVector3Array([cp, cp - Vector3(0.0, len_c, 0.0)]), 0.022, 6, true)

	k.pop()
