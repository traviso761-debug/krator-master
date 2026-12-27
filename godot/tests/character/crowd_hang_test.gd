extends SceneTree
## The cloth of a crowd figure that stands or walks, where none is solved (krator/character/kchar_figure.gd, the crowd's light
## step), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "crowd hang test" -- \
##     godot --headless --path godot --script res://tests/character/crowd_hang_test.gd
## Both bodies, grown and nine years old, at the near pose and past it. A coat, a shirt or a skirt hangs from the hips as it was
## cut, whatever way the spine leans; standing, it covers the thighs; a top hangs outside the skirt or the kilt under it; the
## legs the shader draws trousers in to are the figure's own, at every step of a walk; one who gets up from a seat has the
## cloth hanging again; and no hem springs as one sits down, gets up, lunges with an axe, falls or rolls. PASS or FAIL per
## check; a garment whose git-ignored piece is not in the checkout is skipped.
const Lap := preload("res://tests/character/crowd_lap_test.gd")
const STANDS := ["idle", "idle_4"]
const WALKS := ["walk", "walk_carry"]
const MOVES := {"idle": ["sit_down", "axe_chop", "knock_down", "dead", "dodge_roll"], "sit": ["stand_up"]}  # after what
# body, years (0: grown), top, legs
const ROW := [
	["mpfb_male", 0, "brn_m_noble_deel", "brn_m_trade_trousers"],
	["mpfb_male", 0, "tng_m_bookman_coat", "brn_m_trade_trousers"],
	["mpfb_male", 0, "beast_m_peasant_shirt", "voth_m_trade_kilt"],
	["mpfb_male", 9, "beast_m_peasant_shirt", "voth_m_trade_kilt"],
	["mpfb_female", 0, "brn_f_noble_deel", "brn_f_trade_trousers"],
	["mpfb_female", 0, "beast_f_peasant_shirt", "voth_f_trade_skirt"],
	["mpfb_female", 9, "beast_f_peasant_shirt", "voth_f_trade_skirt"],
]
const HANGS := 0.08              # metres a hem may be from where it was cut, seen from the hips (a child's: as much less as it is)
const COVER := 0.9               # of a stander's thighs, front and outside, under cloth
const INSIDE := 0.005            # metres a top's chain may lie inside the layer under it
const LEGS := 0.015              # metres the trousers' legs may be from the figure's
const SPRING := 0.45             # metres a hem may go in a thirtieth of a second (a child's: as HANGS; a roll's go 0.4)

var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	KratorSimCrowd._ensure_peoples()
	var seen := 0
	for row: Array in ROW:
		seen += 1 if _one(row) else 0
	if seen == 0:
		print("SKIP  no garment of the row is in this checkout")
	print("crowd_hang_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _one(row: Array) -> bool:
	var who := "%s, %s, %s over %s" % [row[0], "grown" if row[1] == 0 else "%d years" % row[1], row[2], row[3]]
	var fig: KCharFigure = Lap.dressed(root, row)
	if fig == null:
		print("SKIP  ", who, ": a piece of it is not in this checkout")
		return false
	var cloth: Array[MeshInstance3D] = []
	for mi: MeshInstance3D in fig._live.values():
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if part.get("role") == "armour" and not String(part.get("id", "")).contains("trousers"):
			cloth.append(mi)
	var legs := []                   # the materials the legs draw in: trousers
	for m: ShaderMaterial in fig._push_mats:
		var s: Variant = m.get_shader_parameter(&"kcS")
		var l: Variant = m.get_shader_parameter(&"kcL")
		if s != null and float(s) > 0.0 and (l == null or float(l) < 0.1):
			legs.append(m)
	var tall: float = fig.stature()
	for near: bool in [true, false]:
		var where := who + (", at the near pose: " if near else ", past the near pose: ")
		var off := [0.0, ""]
		var least := [1.0, ""]
		var under := [-INF, ""]
		var astray := [0.0, ""]
		for clip: String in STANDS + WALKS:
			fig.play(clip)
			fig.step_crowd_lod(0.4, true)
			for k in 12:
				fig.step_crowd_lod(0.05, near)
				_most(off, _hem_off(fig), clip)
				_most(under, _inside(fig), clip)
				for m: ShaderMaterial in legs:
					_most(astray, _astray(fig, m), clip)
			if clip in STANDS:
				var c: float = Lap.covered(fig, Lap.drawn(fig, cloth))
				if c < least[0]:
					least = [c, clip]
		ok(where + "the cloth hangs from the hips as it was cut", off[0] <= HANGS * tall, "off by at most %.1f cm (%s)" % [off[0] * 100.0, off[1]])
		ok(where + "standing, it covers the thighs", least[0] >= COVER, "at least %d %% (%s)" % [roundi(least[0] * 100.0), least[1]])
		if under[0] > -INF:
			ok(where + "the top hangs outside what is under it", under[0] <= INSIDE, "inside by at most %.1f cm (%s)" % [under[0] * 100.0, under[1]])
		if not legs.is_empty():
			ok(where + "the trousers are drawn in to the legs as they go", astray[0] <= LEGS, "off by at most %.1f cm (%s)" % [astray[0] * 100.0, astray[1]])
	# down on a seat and up again, a lunge, a fall and a roll
	var leap := [0.0, ""]
	for before: String in MOVES:
		for clip: String in MOVES[before]:
			fig.play(before)
			for k in 12:
				fig.step_crowd_lod(1.0 / 30.0, true)
			fig.play(clip)
			var was := []
			for k in ceili(fig.player.get_animation(clip).length * 30.0):
				fig.step_crowd_lod(1.0 / 30.0, true)
				var now := _hems(fig)
				for i in was.size():
					_most(leap, (now[i] as Vector3).distance_to(was[i]), clip)
				was = now
	ok(who + ": as it sits down, gets up, lunges, falls and rolls, no hem springs", leap[0] <= SPRING * tall, "at most %.0f cm in a step (%s)" % [leap[0] * 100.0, leap[1]])
	var off := [0.0, ""]
	for clip: String in ["idle", "walk"]:
		fig.play("sit")
		for k in 12:
			fig.step_crowd_lod(0.05, true)
		fig.play(clip)
		for k in 12:
			fig.step_crowd_lod(0.05, false)
		_most(off, _hem_off(fig), clip)
	ok(who + ": up from a seat, the cloth hangs as if it had never sat", off[0] <= HANGS * tall, "off by at most %.1f cm (%s)" % [off[0] * 100.0, off[1]])
	fig.free()
	return true


func _most(at: Array, x: float, clip: String) -> void:
	if x > at[0]:
		at[0] = x
		at[1] = clip


## the chains that end under the hips, with where each garment was cut
func _chains(fig: KCharFigure) -> Array:
	var out := []
	for key in fig._cloth:
		var c: Dictionary = fig._cloth[key]
		if c["on"]:
			for ch: Dictionary in c["chains"]:
				var P: Array = ch["p"]
				if (P[-1] as Vector3).y < float(c["hip_y"]):
					out.append(ch)
	return out


## the way the hips face, level, and where they are
func _heading(fig: KCharFigure) -> Transform3D:
	var sk := fig.skeleton
	var fwd := (sk.get_bone_global_pose(sk.find_bone("LeftUpLeg")).origin - sk.get_bone_global_pose(sk.find_bone("RightUpLeg")).origin).cross(Vector3.UP)
	return Transform3D(Basis(Vector3.UP, atan2(fwd.x, fwd.z)), sk.get_bone_global_pose(fig._hips).origin)


## where a chain's kth place is now, seen from the hips
func _place(fig: KCharFigure, ch: Dictionary, k: int) -> Vector3:
	var bones: Array = ch["bones"]
	var P: Array = ch["p"]
	var G := fig.skeleton.get_bone_global_pose(bones[mini(k, bones.size() - 1)])
	var p := G.origin if k < bones.size() else G * ((P[k] as Vector3) - (P[k - 1] as Vector3))
	return _heading(fig).affine_inverse() * p


func _hems(fig: KCharFigure) -> Array:
	return _chains(fig).map(func(ch: Dictionary) -> Vector3: return _place(fig, ch, (ch["bones"] as Array).size()))


## how far the hems are from where they were cut (a top's moved out clear of what is under it), seen from the hips
func _hem_off(fig: KCharFigure) -> float:
	var most := 0.0
	for ch: Dictionary in _chains(fig):
		var P: Array = ch.get("cut", ch["p"])
		var hip: Vector3 = (ch["binds"][fig._hips] as Transform3D).affine_inverse().origin
		most = maxf(most, _place(fig, ch, P.size() - 1).distance_to((P[-1] as Vector3) - hip))
	return most


## how far a top's chains lie inside those of the layer under it, about the hips: each of its places against the nearest of
## theirs (-INF with one layer only)
func _inside(fig: KCharFigure) -> float:
	var most := -INF
	var all := _chains(fig)
	var at := all.map(func(ch: Dictionary) -> Array:
		var out := []
		for k in (ch["p"] as Array).size():
			out.append(_place(fig, ch, k))
		return out)
	for i in all.size():
		var layer := int(all[i].get("layer", 0))
		for k in range(1, at[i].size()):
			var p: Vector3 = at[i][k]
			if p.y > 0.0:
				continue                              # over the hips it lies on the body
			var near := 0.08
			var by := -INF
			for j in all.size():
				if int(all[j].get("layer", 0)) >= layer:
					continue
				for q in at[j].size() - 1:
					var s := Geometry3D.get_closest_point_to_segment(p, at[j][q], at[j][q + 1])
					if s.distance_to(p) < near:
						near = s.distance_to(p)
						by = Vector2(s.x, s.z).length() - Vector2(p.x, p.z).length()
			most = maxf(most, by)
	return most


## how far the thighs and the shins a material draws in to are from the figure's
func _astray(fig: KCharFigure, m: ShaderMaterial) -> float:
	var sk := fig.skeleton
	var a: Variant = m.get_shader_parameter(&"kcA")
	var b: Variant = m.get_shader_parameter(&"kcB")
	if a == null or b == null:
		return INF
	var most := 0.0
	for e in 2:
		var side: String = ["Left", "Right"][e]
		var hip := sk.get_bone_global_pose(sk.find_bone(side + "UpLeg")).origin
		var knee := sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin
		var ankle := sk.get_bone_global_pose(sk.find_bone(side + "Foot")).origin
		for at: Array in [[a[e], hip], [b[e], knee], [a[2 + e], knee], [b[2 + e], ankle]]:
			var v: Vector4 = at[0]
			most = maxf(most, Vector3(v.x, v.y, v.z).distance_to(at[1]))
	return most
