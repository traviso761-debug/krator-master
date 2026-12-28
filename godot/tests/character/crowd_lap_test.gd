extends SceneTree
## A seated crowd figure's skirt, kilt or long coat where no cloth is solved (krator/character/kchar_figure.gd, "the lap",
## on the crowd's light step; kchar_far.gd _cloth_rides, in the far mesh), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "crowd lap test" -- \
##     godot --headless --path godot --script res://tests/character/crowd_lap_test.gd
## Both bodies, grown and nine years old, in the clips a town's people sit, ride and row in. On the light step, at its near
## pose and past it: the cloth covers the thighs, and falls from the knees (it does not stand out past them like a tent; that of
## one who sits on the ground lies out along it). In
## the far mesh it covers the thighs of a sitter and of a walker, what it hangs over does not show through it, and it hangs on
## the body's own joints alone, so that a far figure can still share its pose. PASS or FAIL per check; a garment whose
## git-ignored piece is not in the checkout, or has not got its shape for a child, is skipped. (crowd_hang_test.gd: one that
## stands, walks or gets up again.)
const KCharFar := preload("res://krator/character/kchar_far.gd")
const SEATS := ["sit", "sit_floor", "sit_drink", "sit_crosslegged", "camel_ride", "row"]
# body, years (0: grown), top, legs, the garment looked at: its slot
const ROW := [
	["mpfb_male", 0, "brn_m_noble_deel", "brn_m_trade_trousers", "torso"],
	["mpfb_male", 0, "beast_m_peasant_shirt", "voth_m_trade_kilt", "legs"],
	["mpfb_male", 9, "beast_m_peasant_shirt", "voth_m_trade_kilt", "legs"],
	["mpfb_female", 0, "brn_f_noble_deel", "brn_f_trade_trousers", "torso"],
	["mpfb_female", 0, "beast_f_peasant_shirt", "voth_f_trade_skirt", "legs"],
	["mpfb_female", 9, "beast_f_peasant_shirt", "voth_f_trade_skirt", "legs"],
]
const COVER := 0.8               # of the thighs, front and outside, under cloth
const KILT := 0.6                # ... under a kilt: it ends at the knee, and what goes round the seat is missing there. (The rows under its belt, which sink
                                 # between a sitter's thighs before the shader spans them, kcLp, are measured as they sink)
const GROUND := 0.05             # metres over the ground: what is lower lies on it
const TENT := 1.0                # thighs' lengths the cloth may stand out past the farther knee
const SHOWN := 0.05              # of the trousers and the skin under a garment, seen through its far mesh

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
	print("crowd_lap_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a crowd figure of a row's body and years in its top and its legs, or null: one of the two is not in this checkout, or not worn
static func dressed(root: Node, row: Array) -> KCharFigure:
	var fig := KratorSimCrowd.create_cached_figure(row[0])
	root.add_child(fig)
	fig.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(6400, fig.kit, "beast_riders", "peasant", null)
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	rec["armour"]["torso"] = row[2]
	rec["armour"]["legs"] = row[3]
	rec["hair"] = null
	if row[1] > 0:
		rec["age"] = float(row[1])
	fig.apply(rec)
	fig.cloth = false
	for slot: String in ["torso", "legs"]:
		var it: Variant = KChar.item(fig.record, fig.kit, slot)
		if it == null or not FileAccess.file_exists("%s/%s" % [fig.dir, it["glb"]]) or (row[1] > 0
				and not KCharFigure.has_shape("%s/%s" % [fig.dir, it["glb"]], int((fig.kit["morph"]["child"] as Array)[0][1]))):
			fig.free()
			return null
	return fig


## how much of the thighs this garment has to cover
static func cover_of(garment: String) -> float:
	return KILT if garment.contains("kilt") else COVER


func _one(row: Array) -> bool:
	var who := "%s, %s, %s" % [row[0], "grown" if row[1] == 0 else "%d years" % row[1], row[2] if row[4] == "torso" else row[3]]
	var fig := dressed(root, row)
	if fig == null:
		print("SKIP  ", who, ": a piece of it is not in this checkout")
		return false
	var worn: Array[MeshInstance3D] = []
	for mi: MeshInstance3D in fig._live.values():
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if part.get("role") == "armour" and String(part.get("slot", "")) == row[4]:
			worn.append(mi)
	ok(who + ": is worn", not worn.is_empty())
	for near: bool in [true, false]:
		var least := 1.0
		var most := 0.0
		var at := ["", ""]
		for clip: String in SEATS:
			fig.play(clip)
			fig.step_crowd_lod(0.4, true)
			for k in 8:
				fig.step_crowd_lod(0.05, near)
			var tri := drawn(fig, worn)
			var c := covered(fig, tri)
			var t := _past_knee(fig, tri)
			if c < least:
				least = c
				at[0] = clip
			if t > most:
				most = t
				at[1] = clip
		var where := who + (": seated, at the near pose" if near else ": seated, past the near pose")
		ok(where + ", the thighs are covered", least >= cover_of(row[3] if row[4] == "legs" else row[2]), "at least %d %% (%s)" % [roundi(least * 100.0), at[0]])
		ok(where + ", the cloth falls from the knees", most <= TENT, "out past them by at most %.2f of a thigh (%s)" % [most, at[1]])
	# the far mesh, of this garment alone
	for mi: MeshInstance3D in fig._live.values():
		mi.visible = worn.has(mi)
	var far := KCharFar.build(fig)
	var binds := 0
	for k in far.skin.get_bind_count():
		binds = maxi(binds, far.skin.get_bind_bone(k))
	ok(who + ": the far mesh hangs on the body's own joints alone", binds < (fig.skel["joints"] as Array).size())
	for clips: Array in [SEATS, ["walk"]]:
		var least := 1.0
		var at := ""
		for clip: String in clips:
			fig.play(clip)
			for k in 8:
				fig.step_crowd_lod(0.05 if clip != "walk" else 0.13, false)
				if clip == "walk" or k == 7:
					var c := covered(fig, drawn(fig, [far]))
					if c < least:
						least = c
						at = clip
		ok("%s: in the far mesh %s thighs are covered" % [who, "a sitter's" if clips == SEATS else "a walker's"], least >= cover_of(row[3] if row[4] == "legs" else row[2]), "at least %d %% (%s)" % [roundi(least * 100.0), at])
	# and what it hangs over, of the same far mesh: the trousers under a coat, the skin under both
	for mi: MeshInstance3D in fig._live.values():
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		mi.visible = part.get("role") == "base" or (row[4] == "torso" and part.get("slot") == "legs")
	var under := KCharFar.build(fig)
	var most := 0.0
	var at := ""
	for clip: String in ["idle", "walk", "sit"]:
		fig.play(clip)
		for k in 4:
			fig.step_crowd_lod(0.13, false)
		var c := _shows(fig, far, under)
		if c > most:
			most = c
			at = clip
	ok(who + ": in the far mesh what it hangs over does not show through it", most <= SHOWN, "at most %d %% (%s)" % [roundi(most * 100.0), at])
	fig.free()
	return true


## the triangles of some of a figure's meshes, three corners each, where its skeleton has them
static func drawn(fig: KCharFigure, meshes: Array) -> PackedVector3Array:
	var sk := fig.skeleton
	var tri := PackedVector3Array()
	for mi: MeshInstance3D in meshes:
		var M := []
		for k in mi.skin.get_bind_count():
			M.append(sk.get_bone_global_pose(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var wts: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / v.size()
			var at := PackedVector3Array()
			for i in v.size():
				var p := Vector3.ZERO
				for q in per:
					p += wts[i * per + q] * (M[bones[i * per + q]] * v[i])
				at.append(p)
			for i: int in a[Mesh.ARRAY_INDEX]:
				tri.append(at[i])
	return tri


## ... as the shader leaves them over the floor one sits on (kchar_push.gdshaderinc, kcLf)
static func held(fig: KCharFigure, meshes: Array) -> PackedVector3Array:
	var tri := PackedVector3Array()
	for mi: MeshInstance3D in meshes:
		var c: Dictionary = fig._cloth.get(String((mi.get_meta("part") as Dictionary).get("key", "")), {}) if mi.has_meta("part") else {}
		var lap := float(c.get("lap", 0.0))
		var least := float(c.get("floor", -1e9))
		for p in drawn(fig, [mi]):
			tri.append(Vector3(p.x, lerpf(p.y, maxf(p.y, least), lap), p.z))
	return tri


## the share of a figure's thighs, from the front round to the outside (as it stands), that has one of the triangles before it. Of a thigh
## that lies level: from its top round to the side away from the other one (that of a crossed leg is rolled out: its own outside is on the ground).
## within: only what is no farther than that from the middle of the thigh, metres (cloth that lies on it)
static func covered(fig: KCharFigure, tri: PackedVector3Array, within := INF) -> float:
	var sk := fig.skeleton
	var hit := 0
	var n := 0
	for side: String in ["Left", "Right"]:
		var out := 1.0 if side == "Left" else -1.0
		var ul := sk.find_bone(side + "UpLeg")
		var hip := sk.get_bone_global_pose(ul)
		var knee := sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin
		var turn := hip.basis.orthonormalized() * sk.get_bone_global_rest(ul).basis.orthonormalized().inverse()
		var fore := turn * Vector3(0, 0, 1)
		var beside := turn * Vector3(out, 0, 0)
		var goes := (knee - hip.origin).normalized()
		if absf(goes.y) < 0.7:
			var other := sk.get_bone_global_pose(sk.find_bone(("Right" if side == "Left" else "Left") + "UpLeg")).origin
			fore = Vector3.UP.slide(goes).normalized()
			beside = (hip.origin - other).slide(goes).slide(fore).normalized()
		for k in 6:
			var from := hip.origin.lerp(knee, 0.12 + 0.12 * k)
			for d: Vector3 in [fore, 0.7 * (beside + fore), beside]:
				n += 1
				for t in range(0, tri.size(), 3):
					var h: Variant = Geometry3D.ray_intersects_triangle(from, d, tri[t], tri[t + 1], tri[t + 2])
					if h != null and from.distance_to(h) <= within:
						hit += 1
						break
	return float(hit) / n


## the share, by area, of one far mesh that shows through another that hangs over it, as the figure stands: of its faces between
## the hips and the hem, or the knee, those with no cloth before them and some that faces their way close behind them
func _shows(fig: KCharFigure, over: MeshInstance3D, under: MeshInstance3D) -> float:
	var y := []
	for j: String in ["LeftUpLeg", "LeftLeg"]:
		var b := fig.skeleton.find_bone(j)
		y.append(fig.skeleton.get_bone_global_rest(b).origin.y + ((fig.morph["d"][b] as Vector3).y if fig.crowd_year > 0 else 0.0))
	var thigh: float = y[0] - y[1]
	var hem := INF
	for p: Vector3 in over.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		hem = minf(hem, p.y)
	var low := maxf(y[1], hem) + 0.1 * thigh
	var cloth := drawn(fig, [over])
	var a := under.mesh.surface_get_arrays(0)
	var rest: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var tri := drawn(fig, [under])
	var shown := 0.0
	var all := 0.0
	for t in range(0, tri.size(), 3):
		var r := (rest[ix[t]] + rest[ix[t + 1]] + rest[ix[t + 2]]) / 3.0
		if r.y < low or r.y > y[0] + 0.2 * thigh or absf(r.x) > 0.65 * thigh:        # past that, the hands
			continue
		var m := (tri[t] + tri[t + 1] + tri[t + 2]) / 3.0
		var out := (tri[t + 2] - tri[t]).cross(tri[t + 1] - tri[t])          # the way it faces: a face is wound clockwise
		var area := out.length()
		out = out.normalized()
		var before := false
		var behind := false
		for u in range(0, cloth.size(), 3):
			if m.distance_squared_to(cloth[u]) > 0.16:
				continue
			var h: Variant = Geometry3D.ray_intersects_triangle(m, out, cloth[u], cloth[u + 1], cloth[u + 2])
			if h != null and m.distance_to(h) < 0.25:
				before = true
				break
			h = Geometry3D.ray_intersects_triangle(m, -out, cloth[u], cloth[u + 1], cloth[u + 2])
			if h != null and m.distance_to(h) < 0.1 and out.dot((cloth[u + 2] - cloth[u]).cross(cloth[u + 1] - cloth[u])) > 0.0:
				behind = true
		if before or behind:
			all += area
			shown += 0.0 if before else area
	return shown / maxf(all, 1e-9)


## how far the triangles stand out in front of the farther knee, in lengths of the thigh; not what lies on the ground
func _past_knee(fig: KCharFigure, tri: PackedVector3Array) -> float:
	var sk := fig.skeleton
	var hl := sk.get_bone_global_pose(sk.find_bone("LeftUpLeg")).origin
	var hr := sk.get_bone_global_pose(sk.find_bone("RightUpLeg")).origin
	var kl := sk.get_bone_global_pose(sk.find_bone("LeftLeg")).origin
	var kr := sk.get_bone_global_pose(sk.find_bone("RightLeg")).origin
	var ahead := (hl - hr).cross(Vector3.UP).normalized()
	var most := -INF
	for p in tri:
		if (sk.global_transform * p).y > GROUND:
			most = maxf(most, p.dot(ahead))
	return (most - maxf(kl.dot(ahead), kr.dot(ahead))) / hl.distance_to(kl)
