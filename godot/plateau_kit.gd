extends "res://guari.gd"
## The plateau kits' showcase (biomes/ehighlands/PLAN-PLATEAU.md G2): every Guari and Hill Talei building (guari/gu_arch.gd,
## hill_talei/ht_arch.gd on krator/kbuild.gd, the kits' library packs kits/guari/tex and kits/hill-talei/tex) stood on Guari's
## own ground, in two groups in the basin round the seat: the Guari's huaca with its hall, houses, terraces and canal; the Hill
## Talei's sanctuary with its baserriak, nuraghi, summer hut, forge-house, tombs and stone circle. Guari's scene otherwise
## (guari.gd: the sky, the puna, the sward, the crags, the animals, the weather), the puna and the sward kept off every
## building's ground (the ground's meta "keep_outs": guari/gu_puna.gd's exclusion grid, guari/gu_sampler.gd's water_h).
## This is a kit page, not the town: Guari's laid town is G6, the Hill Talei's Airuna G7.
##   & <godot> --path godot res://plateau_kit.tscn '--' '--shot-pois=<dir>'
## Sites are found on the baked ground (so a re-bake moves them with it), deterministically: rings round each group's anchor,
## the first spot that is dry, off the lagunas, gentle enough under the piece (sloping, for the terraces and the tombs) and
## clear of the pieces already stood.

const GuArch := preload("res://guari/gu_arch.gd")
const HtArch := preload("res://hill_talei/ht_arch.gd")
const HtMaterials := preload("res://hill_talei/ht_materials.gd")
const KBuild := preload("res://krator/kbuild.gd")

## [kit, kind, record extras, radius m, relief (lo, hi) m under the piece, facing: "seat" | "anchor" | "downhill" | "contour"]
const SPECS := [
	["gu", "platform", {"panel": "qori apu"}, 46.0, [0.0, 5.0], "seat"],
	["gu", "hall", {}, 13.0, [0.0, 1.8], "anchor"],
	["gu", "house", {}, 10.0, [0.0, 1.4], "anchor"],
	["gu", "house", {"door_x": 1.1}, 10.0, [0.0, 1.4], "anchor"],
	["gu", "house", {}, 10.0, [0.0, 1.4], "anchor"],
	["gu", "terraces", {}, 24.0, [2.5, 10.0], "downhill"],
	["gu", "canal", {}, 21.0, [0.0, 1.0], "contour"],
	["ht", "sanctuary", {}, 22.0, [0.0, 3.0], "seat"],
	["ht", "baserri", {"name": "uintara"}, 19.0, [0.0, 2.2], "anchor"],
	["ht", "baserri", {"name": "airuna"}, 19.0, [0.0, 2.2], "anchor"],
	["ht", "nuraghe", {}, 10.0, [0.0, 1.8], "anchor"],
	["ht", "nuraghe", {"ruined": true}, 11.0, [0.0, 2.5], "anchor"],
	["ht", "txabola", {}, 11.0, [0.0, 1.6], "anchor"],
	["ht", "forge", {}, 16.0, [0.0, 2.4], "anchor"],
	["ht", "tombs", {}, 18.0, [2.0, 12.0], "downhill"],
	["ht", "circle", {}, 10.0, [0.0, 3.0], "anchor"],
]

var kit_root: Node3D = null
var placed: Array = []          # {kit, kind, root, x, z, r}
var _spin: Array = []


func site_title() -> String:
	return "Plateau kits"


func site_subtitle() -> String:
	return "the Guari's and the Hill Talei's buildings on Guari's ground (G2)"


func _setup_world() -> void:
	build_town = false        # the showcase stands its own pieces where the town would be
	super._setup_world()
	if metrics.get("ground_loaded", false):
		_place_kits()


func _place_kits() -> void:
	var t0 := Time.get_ticks_msec()
	var gm: Dictionary = GuMaterials.new().build(repo_root)
	var hm: Dictionary = HtMaterials.new().build(repo_root)
	metrics["kit_mats_ms"] = Time.get_ticks_msec() - t0
	kit_root = Node3D.new()
	kit_root.name = "PlateauKits"
	town_root.add_child(kit_root)
	var g := func(x: float, z: float) -> float: return height_at(x, z)
	var anchors := {}
	var keep: Array = []
	var t1 := Time.get_ticks_msec()
	for S: Array in SPECS:
		var kit: String = S[0]
		var kind: String = S[1]
		var r: float = S[3]
		var site := _find_site(kit, r, S[4], anchors)
		if site.is_empty():
			push_warning("plateau_kit: no site for %s %s" % [kit, kind])
			continue
		var x: float = site["x"]
		var z: float = site["z"]
		if not anchors.has(kit):
			anchors[kit] = Vector2(x, z)
		var rec: Dictionary = (S[2] as Dictionary).duplicate()
		rec["x"] = x
		rec["z"] = z
		rec["yaw"] = _yaw(S[5], kind, x, z, anchors[kit])
		var root: Node3D = GuArch.build(kind, rec, gm, kit_root, g) if kit == "gu" else HtArch.build(kind, rec, hm, kit_root, g)
		if root == null:
			continue
		placed.append({"kit": kit, "kind": kind, "root": root, "x": x, "z": z, "r": r, "ruined": bool(rec.get("ruined", false))})
		var ko: Array = root.get_meta("keep_out", [])
		if ko.size() == 5:
			keep.append(ko)
		for w: Node in root.find_children("*", "", true, false):
			if w.is_in_group("kspin"):
				_spin.append(w)
	ground.set_meta("keep_outs", keep)
	metrics["kit_place_ms"] = Time.get_ticks_msec() - t1
	metrics["kit_pieces"] = placed.size()
	var where := []
	for P: Dictionary in placed:
		where.append("%s %s (%.0f, %.0f)" % [P["kit"], P["kind"], float(P["x"]), float(P["z"])])
	print("plateau_kit: %d pieces in %d ms (materials %d ms): %s" % [placed.size(), int(metrics["kit_place_ms"]), int(metrics["kit_mats_ms"]), ", ".join(where)])


## the piece's yaw: its front (+z; the baserri's gable front +x) toward the seat or its group's anchor; the terraces' and the
## tombs' fronts downhill (the terraces climb, the tombs are cut into the rise behind); the canal along the contour
func _yaw(mode: String, kind: String, x: float, z: float, anchor: Vector2) -> float:
	var t := Vector2(0.0, 0.0) if mode == "seat" else anchor
	if mode == "downhill" or mode == "contour":
		var e := 6.0
		var up := Vector2(height_at(x + e, z) - height_at(x - e, z), height_at(x, z + e) - height_at(x, z - e))
		if up.length() < 1e-4:
			up = Vector2(1.0, 0.0)
		up = up.normalized()
		# local +z downhill; so local +x lies along the contour (the canal's run)
		return atan2(-up.x, -up.y)
	var d := t - Vector2(x, z)
	if d.length() < 1.0:
		d = Vector2(-x, -z)
	if kind == "baserri":
		return atan2(-d.y, d.x)
	return atan2(d.x, d.y)


## rings round the group's anchor (or out from the seat for a group's first piece), 8 m apart, a candidate every 10 m of arc
func _find_site(kit: String, r: float, relief: Array, anchors: Dictionary) -> Dictionary:
	var first := not anchors.has(kit)
	var c := Vector2.ZERO
	var ring0 := 200.0
	var ring1 := 900.0
	if not first:
		c = anchors[kit]
		ring0 = 30.0
		ring1 = 320.0
	var rr := ring0
	while rr <= ring1:
		var n := maxi(8, int(TAU * rr / 10.0))
		for k in range(n):
			# start each ring at the side away from the other group (the groups stand apart)
			var a := TAU * float(k) / float(n) + (PI if kit == "ht" else 0.0)
			var x := c.x + cos(a) * rr
			var z := c.y + sin(a) * rr
			var dseat := Vector2(x, z).length()
			if dseat < 150.0 or dseat > 1100.0:
				continue
			var clear := true
			for P: Dictionary in placed:
				if Vector2(x - float(P["x"]), z - float(P["z"])).length() < r + float(P["r"]) + 8.0:
					clear = false
					break
			if not clear:
				continue
			if first:
				for a_k: String in anchors.keys():
					if (anchors[a_k] as Vector2).distance_to(Vector2(x, z)) < 340.0:
						clear = false
				if not clear:
					continue
			if not _dry(x, z, r):
				continue
			var sp := KBuild.ground_span(func(px: float, pz: float) -> float: return height_at(px, pz), x, z, 0.0, r, r)
			var rel := sp.y - sp.x
			if rel < float(relief[0]) or rel > float(relief[1]):
				continue
			return {"x": x, "z": z}
		rr += 8.0
	return {}


## no bofedal and no laguna under the piece (its centre and eight points round it)
func _dry(x: float, z: float, r: float) -> bool:
	for i in range(9):
		var px := x
		var pz := z
		if i > 0:
			var a := TAU * float(i) / 8.0
			px += cos(a) * r
			pz += sin(a) * r
		if float(ground.call("wet_at", px, pz)) > 0.4 or not (ground.call("lake_at", px, pz) as Dictionary).is_empty():
			return false
	return true


func _process(dt: float) -> void:
	super._process(dt)
	for w: Node in _spin:
		var n3 := w as Node3D
		n3.rotate_object_local(n3.get_meta("spin_axis", Vector3.RIGHT), float(n3.get_meta("spin", 0.8)) * dt)


func _apply_initial_view() -> void:
	if shot_pois_dir == "" and _cli_walk.x == INF and not placed.is_empty():
		var P: Dictionary = placed[0]
		var rt: Node3D = P["root"]
		var p := rt.global_transform * Vector3(0.0, 0.0, 70.0)
		_cli_walk = Vector2(p.x, p.z)
		var d := Vector2(rt.global_position.x - p.x, rt.global_position.z - p.z)
		_cli_yaw = atan2(-d.x, -d.y)
	super._apply_initial_view()


# ------------------------------------------------------------------------------------------------------------ the views
func _first(kind: String, ruined := false) -> Node3D:
	for P: Dictionary in placed:
		if P["kind"] == kind and bool(P["ruined"]) == ruined:
			return P["root"]
	return null


## a view of a piece in its own frame: the eye and the point looked at, local to its root (its floor at y 0)
func _view(label: String, kind: String, eye: Vector3, at: Vector3, ruined := false, hour := -1.0) -> Dictionary:
	var rt := _first(kind, ruined)
	if rt == null:
		return {}
	var V := {"label": label, "eye": rt.global_transform * eye, "target": rt.global_transform * at}
	# never an eye under the ground
	var e: Vector3 = V["eye"]
	e.y = maxf(e.y, height_at(e.x, e.z) + 1.5)
	V["eye"] = e
	if hour >= 0.0:
		V["hour"] = hour
	return V


## a group seen from above: its pieces' centre, the eye out from the seat's side and up
func _group_view(label: String, kit: String) -> Dictionary:
	var c := Vector3.ZERO
	var n := 0
	var far := 0.0
	for P: Dictionary in placed:
		if P["kit"] == kit:
			c += (P["root"] as Node3D).global_position
			n += 1
	if n == 0:
		return {}
	c /= float(n)
	for P: Dictionary in placed:
		if P["kit"] == kit:
			far = maxf(far, Vector2((P["root"] as Node3D).global_position.x - c.x, (P["root"] as Node3D).global_position.z - c.z).length())
	var out := Vector2(c.x, c.z).normalized() if Vector2(c.x, c.z).length() > 1.0 else Vector2(1.0, 0.0)
	var dist := far + 120.0
	var e := Vector3(c.x - out.x * dist, c.y + dist * 0.45, c.z - out.y * dist)
	return {"label": label, "eye": e, "target": c}


func site_pois() -> Array:
	var out: Array = []
	for V: Dictionary in [
		_group_view("The Guari's huaca and its quarter from above", "gu"),
		_view("The huaca from its processional ramp", "platform", Vector3(-26.0, 9.0, 78.0), Vector3(0.0, 9.0, 0.0)),
		_view("The huaca's painted friezes", "platform", Vector3(-14.0, 3.6, 33.0), Vector3(-8.0, 3.0, 22.0)),
		_view("The shrine on the huaca's top", "platform", Vector3(-8.0, 21.5, 6.0), Vector3(0.0, 19.5, -1.0)),
		_view("A bench's hall and its porch", "hall", Vector3(-9.0, 2.2, 22.0), Vector3(0.0, 2.5, 0.0)),
		_view("A Guari house, its finials and corral", "house", Vector3(9.0, 3.0, 11.0), Vector3(0.0, 1.8, -2.0)),
		_view("The re-cleared terraces", "terraces", Vector3(16.0, 6.0, 18.0), Vector3(0.0, 3.0, -14.0)),
		_view("A stone-lined canal", "canal", Vector3(-24.0, 2.0, 5.0), Vector3(6.0, -0.4, 0.0)),
		_group_view("The Hill Talei's sanctuary and steadings from above", "ht"),
		_view("The sanctuary and its ox-hide altar", "sanctuary", Vector3(-14.0, 4.5, 40.0), Vector3(0.0, 3.5, 4.0)),
		_view("The sanctuary's painted porch", "sanctuary", Vector3(-3.0, 3.4, 13.0), Vector3(0.0, 4.6, 4.0)),
		_view("A baserri's gable front and its lintel", "baserri", Vector3(20.0, 2.4, 6.0), Vector3(7.0, 3.6, 0.0)),
		_view("A nuraghe", "nuraghe", Vector3(-12.0, 3.0, 22.0), Vector3(0.0, 5.5, 0.0)),
		_view("Inside the nuraghe's tholos", "nuraghe", Vector3(0.0, 1.6, 1.6), Vector3(0.0, 7.0, -0.3)),
		_view("A ruined nuraghe", "nuraghe", Vector3(14.0, 4.0, 18.0), Vector3(0.0, 2.5, 0.0), true),
		_view("A herders' summer hut", "txabola", Vector3(4.0, 2.2, 12.0), Vector3(1.5, 1.2, 0.0)),
		_view("The forge-house and its wheel", "forge", Vector3(16.0, 2.8, 10.0), Vector3(4.0, 1.0, 0.0)),
		_view("The bloomery and its charcoal", "forge", Vector3(-9.0, 2.6, 16.0), Vector3(-11.0, 1.4, 4.0)),
		_view("The rock-cut tombs", "tombs", Vector3(-8.0, 3.0, 26.0), Vector3(0.0, 3.5, 4.0)),
		_view("A stone circle", "circle", Vector3(16.0, 3.0, 10.0), Vector3(0.0, 1.0, 0.0)),
	]:
		if not V.is_empty():
			out.append(V)
	out.push_front(_view("Morning on the huaca", "platform", Vector3(60.0, 14.0, 60.0), Vector3(0.0, 10.0, 0.0), false, 7.6))
	return out
