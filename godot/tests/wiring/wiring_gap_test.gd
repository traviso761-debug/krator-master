# The wiring package (docs/FEATURE-GAP-2026-12-21.md: grass interaction, ripples, leaf seasons, fauna foot IK): four
# finished systems that only tests called, each now with a caller. Headless; every part has a negative.
#   1. the trample feeder (krator/ktrample_feed.gd): the group `k_trampler` gathered and written into the 64x64 field,
#      on the lawn builders' path (KratorFlora.attach_trample) and the streamed sward's (KratorWorldGrass)
#   2. rain rings (krator/water.gd): dry, no rain_ripple call; rain, the surfaces' normals ring
#   3. leaf seasons (tests/clock/kseason.gd, krator/kseason_driver.gd): neutral with no calendar, moving with a date
#   4. fauna slope foot IK (krator/kfauna_lod.gd): only the near animals, no more than the cap, off on the low tier
#   godot --headless --path godot -s res://tests/wiring/wiring_gap_test.gd      exits 0 when every check passes
extends SceneTree

const TrampleFeed := preload("res://krator/ktrample_feed.gd")
const KSeason := preload("res://tests/clock/kseason.gd")
const KSeasonDriver := preload("res://krator/kseason_driver.gd")

var _pass := 0
var _fail := 0
var _frame := 0
var _holder: Node3D
var _ik_animals: Array = []
var _ik_rigs := {}
var _slope_fn: Callable


class Crowd extends Node:
	var list: Array = []
	func k_tramplers() -> Array:
		return list


class FakeAtmos extends RefCounted:
	var rain := 0.0


class FakeSky extends RefCounted:
	var day := 0.0
	var hour := 0.0


class SkyHost extends Node:
	var sky: Variant = null


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if c:
		_pass += 1
	else:
		_fail += 1


# (the work starts in the first frame, not _initialize: the root is not in the tree until the loop runs, and a node
# added before that gets no _ready and has no global transform)
func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_holder = Node3D.new()
		_holder.name = "WiringHolder"
		root.add_child(_holder)
		_trample()
		_rain()
		_season()
		_foot_ik_select()
		_foot_ik_begin()
		return false
	if _frame < 4:
		return false
	_foot_ik_end()
	print("RESULT pass=%d fail=%d" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)
	return true


func _px(field: RefCounted, world_xz: Vector2) -> float:
	var res: int = field.get("res")
	var uv: Vector2 = (world_xz - (field.get("center_xz") as Vector2)) / float(field.get("world_size_m")) + Vector2(0.5, 0.5)
	var img: Image = field.get("image")
	return img.get_pixel(clampi(int(round(uv.x * float(res - 1))), 0, res - 1), clampi(int(round(uv.y * float(res - 1))), 0, res - 1)).r


# ---- 1. the trample feeder ---------------------------------------------------------------------------------------------
func _trample() -> void:
	var was := KratorWorldGrass.trample_enabled
	# the look's switch off: no field, no feeder
	KratorWorldGrass.trample_enabled = false
	var off_host := Node3D.new()
	_holder.add_child(off_host)
	ok(KratorFlora.attach_trample(off_host, [ShaderMaterial.new()]) == null and off_host.get_child_count() == 0,
		"negative: with the look's trample off a lawn gets no field and no feeder")
	KratorWorldGrass.trample_enabled = true

	var lawn := Node3D.new()
	_holder.add_child(lawn)
	var mat := ShaderMaterial.new()
	var field := KratorFlora.attach_trample(lawn, [mat])
	var feed := lawn.get_node_or_null("KTrampleFeed")
	ok(field != null and feed != null and (field.bound_materials as Array).has(mat), "a lawn's one line makes a field bound to its material and a feeder under it")
	if field == null or feed == null:
		KratorWorldGrass.trample_enabled = was
		return
	feed.set_process(false)
	feed.set("centre_fn", func() -> Vector3: return Vector3.ZERO)

	# a trampler 100 m off: found, but outside the 24 m field
	var far := Node3D.new()
	_holder.add_child(far)
	far.global_position = Vector3(100.0, 0.0, 0.0)
	far.add_to_group("k_trampler")
	var r0: Dictionary = feed.call("tick", 0.1)
	ok(int(r0["tramplers"]) == 1 and int(r0["written"]) == 0 and int(r0["steps"]) == 0 and field.max_depression() == 0.0,
		"negative: a trampler outside the field is gathered but writes nothing (%s)" % JSON.stringify(r0))

	# one inside it
	var near := Node3D.new()
	_holder.add_child(near)
	near.global_position = Vector3(2.0, 0.0, 3.0)
	near.set_meta("k_trample_r", 0.9)
	near.add_to_group("k_trampler")
	var r1: Dictionary = feed.call("tick", 0.1)
	var at := _px(field, Vector2(2.0, 3.0))
	var away := _px(field, Vector2(-8.0, -8.0))
	ok(int(r1["tramplers"]) == 2 and int(r1["written"]) == 1 and int(r1["steps"]) == 1, "the group's members are gathered and the one in the field handed on (%s)" % JSON.stringify(r1))
	ok(at > 0.5 and away == 0.0 and field.max_depression() > 0.5, "the field's texture is dented where it stands (%.2f) and nowhere else (%.2f)" % [at, away])
	var box: Variant = mat.get_shader_parameter("trample_box")
	ok(box is Vector4 and (box as Vector4).w > 0.4 and mat.get_shader_parameter("trample_tex") == field.texture, "the material carries the field's texture and an open box")

	# hidden: skipped. A crowd's k_tramplers and an explicit record: taken
	near.visible = false
	var crowd := Crowd.new()
	crowd.list = [{"pos": Vector3(-4.0, 0.0, 1.0), "radius": 0.6}, {"pos": Vector3(300.0, 0.0, 0.0)}]
	_holder.add_child(crowd)
	crowd.add_to_group("k_trampler")
	feed.set("extra", [{"pos": Vector3(5.0, 0.0, -5.0), "radius": 0.5}])
	var r2: Dictionary = feed.call("tick", 0.1)
	ok(int(r2["tramplers"]) == 4 and int(r2["written"]) == 2 and _px(field, Vector2(-4.0, 1.0)) > 0.5 and _px(field, Vector2(5.0, -5.0)) > 0.5,
		"a hidden node is skipped; a crowd's k_tramplers and an explicit record are written (%s)" % JSON.stringify(r2))

	# nothing left in the field: the dents spring back, then the feeder stops stepping
	crowd.list = []
	feed.set("extra", [])
	var steps := 0
	for _i in 40:
		steps += int((feed.call("tick", 1.0) as Dictionary)["steps"])
	ok(field.max_depression() == 0.0 and steps > 0 and steps < 40, "with the field empty the dents recover and the feeder goes idle (%d steps of 40)" % steps)

	# the streamed sward makes its own feeder, in the stream's region metres
	near.visible = true
	var grass := KratorWorldGrass.new()
	_holder.add_child(grass)
	var gfeed := grass.get_node_or_null("TrampleFeed")
	ok(gfeed != null, "KratorWorldGrass attaches its own feeder on entering the tree")
	if gfeed != null:
		gfeed.set_process(false)
		gfeed.set("centre_fn", func() -> Vector3: return Vector3.ZERO)
		grass.sync_origin([1000.0, 0.0, 2000.0])
		var g0: Dictionary = gfeed.call("tick", 0.1)
		ok(int(g0["steps"]) == 0 and grass.trample_field == null, "negative: no blades drawn near the camera, no field made")
		grass.near_mmi.visible = true
		var g1: Dictionary = gfeed.call("tick", 0.1)
		var gf: RefCounted = grass.trample_field
		ok(int(g1["written"]) == 1 and gf != null and _px(gf, Vector2(1002.0, 2003.0)) > 0.5 and _px(gf, Vector2(2.0, 3.0)) == 0.0,
			"blades drawn: the sward's field is dented at the trampler's region point (world + the stream's origin)")
		KratorWorldGrass.trample_enabled = false
		gfeed.call("tick", 0.1)
		var gb: Variant = grass._near_mat.get_shader_parameter("trample_box")
		ok(gb is Vector4 and (gb as Vector4).w == 0.0, "negative: the look's switch off closes the sward's box")
	KratorWorldGrass.trample_enabled = was
	for n in [far, near, crowd]:
		n.remove_from_group("k_trampler")


# ---- 2. rain rings -----------------------------------------------------------------------------------------------------
func _rain() -> void:
	var w := KWater.new()
	w.kind = "still"
	w.presets = {"still": {"ripple": [[0.02, 1.5, 30.0, 40.0]], "fountain": {"ring": 0.6, "cycles": 400.0, "r": 3.0}}}
	var pts := []
	for i in 12:
		pts.append(Vector2(1.3 + 0.21 * i, 2.1 + 0.13 * i))
	KWater.rain_override = 0.0
	var c0 := KWater.rain_calls
	var dry := []
	for p in pts:
		dry.append(w.still_normal(p.x, p.y, 5.0))
	var g0 := w.rain_rings(1.3, 2.1, 5.0)
	ok(KWater.rain_calls == c0 and g0[0] == 0.0 and g0[1] == 0.0, "negative: rain 0, the rings are never asked for (%d calls)" % (KWater.rain_calls - c0))
	KWater.rain_override = 0.8
	var moved := 0
	var unit := true
	for i in pts.size():
		var n := w.still_normal(pts[i].x, pts[i].y, 5.0)
		if absf(n[0] - dry[i][0]) > 1e-4 or absf(n[2] - dry[i][2]) > 1e-4:
			moved += 1
		unit = unit and absf(n[0] * n[0] + n[1] * n[1] + n[2] * n[2] - 1.0) < 1e-9
	ok(KWater.rain_calls >= c0 + pts.size() and moved >= 3 and unit, "rain 0.8: every normal asks for the rings (%d calls) and %d of %d are bent, all unit" % [KWater.rain_calls - c0, moved, pts.size()])
	# the weather's own number: the surface's atmos, then the Atmos autoload
	KWater.rain_override = -1.0
	var fa := FakeAtmos.new()
	w.atmos = fa
	var c1 := KWater.rain_calls
	w.still_normal(1.3, 2.1, 5.0)
	var none := KWater.rain_calls == c1 and w.rain_now() == 0.0
	fa.rain = 0.7
	w.still_normal(1.3, 2.1, 5.0)
	ok(none and KWater.rain_calls > c1 and is_equal_approx(w.rain_now(), 0.7), "the rain is the surface's atmos: 0 no call, 0.7 a call")
	w.atmos = null
	var atm := root.get_node_or_null("Atmos")
	if atm != null:
		var keep: float = atm.get("rain")
		atm.set("rain", 0.0)
		var a0 := w.rain_now()
		atm.set("rain", 0.55)
		var a1 := w.rain_now()
		atm.set("rain", keep)
		ok(a0 == 0.0 and is_equal_approx(a1, 0.55), "with no atmos of its own a surface reads the Atmos autoload's rain (%.2f, %.2f)" % [a0, a1])
	else:
		ok(w.rain_now() == 0.0, "no Atmos autoload in this run: a surface with no atmos is dry")
	KWater.rain_override = -1.0


# ---- 3. leaf seasons ---------------------------------------------------------------------------------------------------
func _season() -> void:
	var v0: Dictionary = KSeason.values(null)
	ok(not bool(v0["calendar"]) and float(v0["dry"]) == 0.0 and float(v0["flush"]) == 0.0, "no calendar: the season is neutral (dry 0, flush 0)")
	var host := SkyHost.new()
	_holder.add_child(host)
	var drv: Node = KSeasonDriver.attach(host)
	drv.set_process(false)
	var n0: Dictionary = drv.call("step")
	ok(not bool(n0["calendar"]) and float(n0["dry"]) == 0.0 and float(n0["flush"]) == 0.0 and KSeasonDriver.attach(host) == drv,
		"a host with no sky: the driver holds neutral, and a second attach is the same node")
	var sky := FakeSky.new()
	host.sky = sky
	sky.day = 91.0      # the wet's height on the default year (yearDay 350, the solstice)
	var a: Dictionary = drv.call("step")
	sky.day = 273.5     # half a year on
	var b: Dictionary = drv.call("step")
	var want_b := float(KSeason.season(273.5, 0.0)["dry"])
	ok(bool(a["calendar"]) and float(a["dry"]) < 0.05 and float(b["dry"]) > 0.95 and is_equal_approx(float(b["dry"]), want_b),
		"a fake date moves the season: dry %.3f at day 91, %.3f at day 273.5 (KSeason.season's own)" % [float(a["dry"]), float(b["dry"])])
	var wr: int = drv.get("writes")
	drv.call("step")
	ok(int(drv.get("writes")) == wr, "the same date again writes nothing")
	# ten days after the wet rises through one half (yearDay 258.75 on the default year: game day 364.75, so 9.75 is day ten)
	var fl_on := float(KSeason.values({"day": 9.0, "hour": 18.0})["flush"])
	var day_fn := func() -> float: return 9.75
	var fl_by_fn := float(KSeason.values(day_fn)["flush"])
	var fl_off := float(KSeason.values({"day": 200.0, "hour": 0.0})["flush"])
	ok(fl_on > 0.9 and absf(fl_on - fl_by_fn) < 1e-6 and fl_off == 0.0, "the flush follows the date too, from a {day, hour} or a Callable (%.3f in the rains' first days, %.3f half a year on)" % [fl_on, fl_off])
	host.sky = null
	var n1: Dictionary = drv.call("step")
	ok(not bool(n1["calendar"]) and float(n1["dry"]) == 0.0, "negative: the calendar gone, the season goes back to neutral")
	ok(KSeason.calendar_of("tomorrow").is_empty() and KSeason.calendar_of({"hour": 3.0}).is_empty(), "negative: what is not a calendar gives none")


# ---- 4. fauna slope foot IK ----------------------------------------------------------------------------------------------
func _foot_ik_select() -> void:
	var animals := []
	for i in 10:
		animals.append({"pos": Vector3(4.0 + 6.0 * i, 0.0, 0.0)})   # 4, 10, 16, 22, 28, 34 ... m
	animals.append({"pos": Vector3(1.0, 0.0, 0.0), "no_slope_ik": true})
	var cam := Vector3.ZERO
	var s := KratorFaunaLod.select_slope_ik(animals, cam, 28.0, 3)
	ok(s.size() == 3 and s[0] == 0 and s[1] == 1 and s[2] == 2, "the tier takes the nearest, no more than the cap (%s of 5 within 28 m)" % str(s))
	var all := KratorFaunaLod.select_slope_ik(animals, cam, 28.0, 99)
	ok(all.size() == 5 and not (10 in all) and not (5 in all), "only animals within the distance are taken, and never one marked no_slope_ik (%s)" % str(all))
	ok(KratorFaunaLod.select_slope_ik(animals, Vector3(0.0, 0.0, 500.0), 28.0, 3).is_empty() and KratorFaunaLod.select_slope_ik(animals, cam, 28.0, 0).is_empty(),
		"negative: a far camera, or a cap of 0, takes none")


func _foot_ik_begin() -> void:
	var rigd := KratorFaunaAutorig.rig(_proto(), _spec())
	_ik_rigs = {"quad": rigd}
	_slope_fn = func(wx: float, wz: float) -> float: return wx * 0.18 + wz * 0.12 + 1.5
	var tmpl := KratorFaunaAutorig.instance(rigd)
	for i in 5:
		var n: Node3D = tmpl.duplicate()
		var p := Vector3(3.0 + 8.0 * i, 0.0, 2.0)   # 3.6, 11.2, 19.1, 27.1, 35.1 m from the camera
		p.y = _slope_fn.call(p.x, p.z)
		_holder.add_child(n)
		n.global_position = p
		_ik_animals.append({"node": n, "pos": p, "yaw": 0.3 * i, "scale": 1.0, "kind": "quad", "state": "graze"})
	tmpl.free()
	_ik_animals[1]["state"] = "walk"
	var cam := Vector3.ZERO
	# the low tier: the near ones are known (they bend the grass) but nothing is planted
	KratorFaunaLod.slope_ik_enabled = true
	KratorFaunaLod.set_slope_tier("low")
	var lo := KratorFaunaLod.update_slope_ik_near(_ik_animals, _ik_rigs, cam, _slope_fn, 28.0, 3)
	ok(int(lo["near"]) == 3 and int(lo["planted"]) == 0 and not (_ik_animals[0] as Dictionary).has("slope_ik"), "negative: on the low tier no animal is put on the IK (%s)" % JSON.stringify(lo))
	ok((_ik_animals[0]["node"] as Node).is_in_group("k_trampler") and not (_ik_animals[4]["node"] as Node).is_in_group("k_trampler"), "the near animals join the group k_trampler, the far do not")
	KratorFaunaLod.set_slope_tier("high")
	var hi := KratorFaunaLod.update_slope_ik_near(_ik_animals, _ik_rigs, cam, _slope_fn, 28.0, 3)
	ok(int(hi["near"]) == 3 and int(hi["planted"]) == 2 and int(hi["solved"]) == 2, "on the high tier the near, standing ones are planted: 3 taken (the cap), the walking one left to its clip (%s)" % JSON.stringify(hi))
	ok(not (_ik_animals[3] as Dictionary).has("slope_ik") and not (_ik_animals[4] as Dictionary).has("slope_ik"), "negative: an animal past the cap or past the distance gets no IK")
	var again := KratorFaunaLod.update_slope_ik_near(_ik_animals, _ik_rigs, cam, _slope_fn, 28.0, 3)
	ok(int(again["planted"]) == 2 and int(again["solved"]) == 0, "an animal that has not moved is not solved again")


func _foot_ik_end() -> void:
	if _ik_animals.is_empty():
		return
	var st: Dictionary = (_ik_animals[0] as Dictionary).get("slope_ik", {})
	var err := KratorFaunaAutorig.measure_slope_foot_error(st) if not st.is_empty() else -1.0
	ok(err >= 0.0 and err <= 0.03, "the nearest animal's feet are on the slope (worst %.4f m)" % err)
	# the camera leaves: the animals are let go, upright where the herd put them
	var gone := KratorFaunaLod.update_slope_ik_near(_ik_animals, _ik_rigs, Vector3(0.0, 0.0, 900.0), _slope_fn, 28.0, 3)
	var n0: Node3D = _ik_animals[0]["node"]
	var up := n0.global_transform.basis.y.normalized()
	ok(int(gone["near"]) == 0 and int(gone["released"]) == 2 and up.is_equal_approx(Vector3.UP) and n0.global_position.is_equal_approx(_ik_animals[0]["pos"]) and not n0.is_in_group("k_trampler"),
		"the camera gone, the animals are released: upright at the herd's own point, out of the group (%s)" % JSON.stringify(gone))
	KratorFaunaLod.set_slope_tier("")


func _proto() -> Dictionary:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, Vector3(0.0, 0.95, 0.0), Vector3(0.42, 0.36, 1.10), Color(0.62, 0.48, 0.34))
	_box(st, Vector3(0.0, 1.28, 0.62), Vector3(0.22, 0.42, 0.28), Color(0.58, 0.44, 0.30))
	for sx in [-0.18, 0.18]:
		for sz in [0.42, -0.42]:
			_box(st, Vector3(sx, 0.62, sz), Vector3(0.11, 0.36, 0.11), Color(0.52, 0.38, 0.26))
			_box(st, Vector3(sx, 0.26, sz), Vector3(0.09, 0.36, 0.09), Color(0.45, 0.32, 0.22))
			_box(st, Vector3(sx, 0.04, sz), Vector3(0.10, 0.08, 0.12), Color(0.22, 0.18, 0.15))
	var m := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	return {"surfaces": [{"arrays": m.surface_get_arrays(0), "material": mat, "fam": "coat"}]}


func _box(st: SurfaceTool, c: Vector3, sz: Vector3, col: Color) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var arr := bm.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for ii in idx:
		st.set_normal(n[ii])
		st.set_color(col)
		st.set_uv(uv[ii])
		st.add_vertex(v[ii] + c)


func _spec() -> Dictionary:
	var bones := [
		["Root", "", Vector3(0.0, 0.95, 0.0), Vector3(0.0, 0.95, 0.45)],
		["Neck", "Root", Vector3(0.0, 1.08, 0.48), Vector3(0.0, 1.32, 0.64)],
		["Head", "Neck", Vector3(0.0, 1.32, 0.64), Vector3(0.0, 1.30, 0.88)]]
	for leg in [["FL", 0.18, 0.42, 0.48], ["FR", -0.18, 0.42, 0.48], ["BL", 0.18, -0.42, -0.36], ["BR", -0.18, -0.42, -0.36]]:
		var t: String = leg[0]
		var x: float = leg[1]
		var z: float = leg[2]
		bones.append([t + "_Up", "Root", Vector3(x, 0.80, z), Vector3(x, 0.44, z)])
		bones.append([t + "_Lo", t + "_Up", Vector3(x, 0.44, z), Vector3(x, 0.08, z)])
		bones.append([t + "_Ft", t + "_Lo", Vector3(x, 0.08, z), Vector3(x, 0.0, float(leg[3]))])
	return {"kind": "quad", "gait": "walk", "cycle": 1.1, "swing": 0.34, "flex": 0.45, "leg_len": 0.80, "graze_y": 0.18,
		"neck": ["Neck"], "share": [1.0], "head": "Head", "muzzle": Vector3(0.0, 1.32, 0.88), "bones": bones}
