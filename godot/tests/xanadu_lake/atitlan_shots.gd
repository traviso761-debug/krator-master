extends SceneTree
## The Atitlan stone houses' Godot pack (kits/xanadu/ATITLAN.md; tools/kit_pack.py --export-glb xanadu-atitlan --out
## godot/data/xanadu-lake/kits) stood as a lake town's plan stands it, on a 35 degree hillside (grade 0.7): rows of lots wall to
## wall along the contour, each house the slope form its lot's drop takes (kits/xanadu/atitlan-lots.json DROPS: the form whose
## take holds the drop across the lot's depth), its origin the street floor at the uphill street behind it; retaining walls at a
## row's open end. Shots need a renderer (not --headless):
##   python tools/harness.py lock --lane rtx -- godot --path godot --script res://tests/xanadu_lake/atitlan_shots.gd -- --out=<dir>
## It checks the lot table loads, every lot found its proto in the pack (a missing one would be drawn as massing), and writes
## five PNGs. When the Xanadu kit's pack is here too (res://data/erewhon/kits/xanadu.glb, git-ignored: tools/kit_pack.py
## --export-glb xanadu), a line of the kit's own houses stands on the shore flat before the hill, the two sets as a lake town
## mixes them (the owner, 2026-12-09: the Atitlan palette is the kit's), and a sixth shot looks at them together.
const SkyScript := preload("res://krator/sky.gd")
const KIT_DIR := "res://data/xanadu-lake/kits"
const KIT := "xanadu-atitlan"
const XKIT_DIR := "res://data/erewhon/kits"
## the shore line of the Xanadu kit's buildings: modular houses of every wealth, its fixed houses, a shop row, a temple
const SHORE := [["xa_mod_poor#3", "xa_shops#0", "xa_mod_middle#5", "xa_mid_a#0"], ["xa_mod_rich#2", "xa_mod_poor#8", "xa_mod_middle#11", "xa_poor_b#0"]]
const SHORE_Z := 58.0   # the line's backs, beyond the first shot's camera; a 16 m gap in its middle shows the hill from the lake
const GRADE := 0.7       # 35 degrees
const STREET := 4.0      # a contour street's width
const ROWS := [["poor", "middle", "poor", "middle", "poor", "rich"], ["middle", "poor", "poor", "rich", "poor"], ["rich", "middle", "poor", "middle"]]
var fails := 0
var out_dir := ""
var frames := 0
var shot := 0
var cams: Array = []
var cam: Camera3D
var lots_doc: Dictionary = {}
var bands: Array = []   # [z_front, y_front, depth, width] a row's slope under its lots


func ok(name: String, good: bool, detail: String = "") -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://atitlan_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var lp := ProjectSettings.globalize_path("res://").path_join("../kits/xanadu/atitlan-lots.json")
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(lp))
	ok("the lot table loads (kits/xanadu/atitlan-lots.json)", doc is Dictionary and (doc as Dictionary).has("DROPS"), lp)
	if not (doc is Dictionary):
		quit(1)
		return
	lots_doc = doc
	var world := Node3D.new()
	root.add_child(world)
	var sky = SkyScript.new()
	sky.site_px = Vector2(852.0, 1494.0)
	sky.pressure = 1.48
	sky.cover = 0.2
	sky.hour = 12.0
	sky.day = 10.0
	sky.running = false
	world.add_child(sky)
	sky._constants()
	sky._update()
	if sky.env != null:
		(sky.env as Environment).tonemap_mode = Environment.TONE_MAPPER_AGX
	if sky.sun != null:
		sky.sun.directional_shadow_max_distance = 200.0
	var lots := _plan()
	var city := KratorMultikitCity.new(KIT_DIR, "xanadu")
	ok("the pack loads from " + KIT_DIR, city.ensure_kit(KIT))
	var miss := []
	var forms := {}
	for L: Dictionary in lots:
		var pid := "%s:%s#%d" % [KIT, str(L["key"]), int(L["v"])]
		if not city.protos.has(pid):
			miss.append(pid)
		forms[str(L["key"]).get_slice("+", 1)] = true
	ok("every lot's piece is in the pack", miss.is_empty(), "missing: " + str(miss.slice(0, 6)))
	ok("the hillside takes slope forms", forms.size() >= 2, str(forms.keys()))
	var croot := city.build_plan({"lots": lots}, {})
	world.add_child(croot)
	var rep: Dictionary = croot.get_meta("report", {})
	ok("no lot drawn as massing", int(rep.get("massing_lots", 0)) == 0, str(rep))
	_ground(world)
	var mixed := _shore(world)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.far = 1200.0
	world.add_child(cam)
	cams = [
		["00-hill-from-the-lake", Vector3(-8.0, 6.0, 52.0), Vector3(2.0, 12.0, -10.0)],
		["01-lane-eye-height", Vector3(-20.0, 1.7, 22.0), Vector3(6.0, 6.0, 12.0)],
		["02-from-above", Vector3(34.0, 48.0, 40.0), Vector3(0.0, 10.0, -12.0)],
		["03-the-slope-side", Vector3(46.0, 14.0, 6.0), Vector3(6.0, 10.0, -6.0)],
		["04-contour-street", Vector3(-14.0, 7.8, 2.0), Vector3(10.0, 9.0, 0.0)],
	]
	if mixed:
		cams.append(["05-mixed-lake-town", Vector3(-6.0, 20.0, 128.0), Vector3(0.0, 12.0, 0.0)])
		cams.append(["06-mixed-shore-street", Vector3(30.0, 12.0, 54.0), Vector3(-4.0, 8.0, 14.0)])
	_aim()


func _aim() -> void:
	var c: Array = cams[shot]
	cam.position = c[1]
	cam.look_at(c[2], Vector3.UP)
	cam.make_current()
	frames = 0


func _process(_dt: float) -> bool:
	frames += 1
	if frames < 30:
		return false
	var img := root.get_texture().get_image()
	var p := out_dir.path_join(str(cams[shot][0]) + ".png")
	img.save_png(p)
	print("shot ", p)
	shot += 1
	if shot < cams.size():
		_aim()
		return false
	print("%d failed" % fails)
	quit(1 if fails > 0 else 0)
	return true


## the Xanadu kit's own buildings in a line on the shore flat, facing the lake as the hill's houses do; false when its pack is not here
func _shore(world: Node3D) -> bool:
	var jp := ProjectSettings.globalize_path(XKIT_DIR).path_join("xanadu.glb.json")
	if not FileAccess.file_exists(jp):
		print("SKIP  the mixed shore line: no Xanadu kit pack at ", jp)
		return false
	var jd: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
	var P: Dictionary = (jd as Dictionary)["prototypes"]
	var lots: Array = []
	for side in 2:
		var grp: Array = SHORE[side]
		var x := 8.0 if side == 1 else -8.0
		for i in grp.size():
			var k: String = grp[i]
			var w := float((P[k] as Dictionary)["w"])
			var d := float((P[k] as Dictionary)["d"])
			var cx := x + w / 2.0 if side == 1 else x - w / 2.0
			lots.append({"id": "xa.%d.%d" % [side, i], "kit": "xanadu", "key": k.get_slice("#", 0), "v": int(k.get_slice("#", 1)),
				"x": cx, "y": 0.0, "z": SHORE_Z + d / 2.0, "ry": 0.0})
			x += (w + 1.5) * (1.0 if side == 1 else -1.0)
	var xc := KratorMultikitCity.new(XKIT_DIR, "xanadu")
	ok("the Xanadu kit's pack loads from " + XKIT_DIR, xc.ensure_kit("xanadu"))
	var xr := xc.build_plan({"lots": lots}, {})
	world.add_child(xr)
	var rep: Dictionary = xr.get_meta("report", {})
	ok("no shore lot drawn as massing", int(rep.get("massing_lots", 0)) == 0, str(rep))
	return true


## the form a lot's drop takes: the one whose take [lo, hi) holds it (the table's DROPS by wealth)
func _form(wealth: String, drop: float) -> String:
	var T: Dictionary = (lots_doc["DROPS"] as Dictionary)[wealth]
	for k: String in T.keys():
		var tk: Array = (T[k] as Dictionary)["take"]
		if drop >= float(tk[0]) - 1e-6 and drop < float(tk[1]):
			return k
	return "flat"


## the rows up the hill: a row's fronts on its lane (the contour street below), its backs on the next street up; a lot's y is
## its street floor, the uphill street's level at its back
func _plan() -> Array:
	var lots: Array = []
	var zf := 20.0
	var y0 := 0.0
	var LOTS: Dictionary = lots_doc["LOTS"]
	for ri in ROWS.size():
		var row: Array = ROWS[ri]
		var wsum := 0.0
		var dmax := 0.0
		for w: String in row:
			wsum += float((LOTS[w] as Dictionary)["w"])
			dmax = maxf(dmax, float((LOTS[w] as Dictionary)["d"]))
		var x := -wsum / 2.0
		for i in row.size():
			var w: String = row[i]
			var lw := float((LOTS[w] as Dictionary)["w"])
			var ld := float((LOTS[w] as Dictionary)["d"])
			var drop := GRADE * ld
			var form := _form(w, drop)
			var frame := "end" if i == row.size() - 1 else "row"
			var key := "xa_atl_%s~%s" % [w, frame] + ("" if form == "flat" else "+" + form)
			lots.append({"id": "atl.%d.%d" % [ri, i], "kit": KIT, "key": key, "v": (i * 3 + ri * 5) % 4,
				"x": x + lw / 2.0, "y": y0 + drop, "z": zf - ld / 2.0, "ry": 0.0})
			x += lw
		# retaining walls up the open east end, a garden terrace stepping beside the end house
		var k := 0
		while 2.0 * k < GRADE * dmax - 0.3:
			var h := minf(2.0, GRADE * dmax - 2.0 * k)
			lots.append({"id": "atl.%d.wall%d" % [ri, k], "kit": KIT, "key": "xa_atl_wall~4m+%dm+%s" % [int(roundf(maxf(1.0, h))), "rubble" if ri % 2 == 0 else "render"], "v": 0,
				"x": x + 2.2, "y": y0 + 2.0 * k, "z": zf - 0.6 - k * 2.4, "ry": 0.0})
			k += 1
		bands.append([zf, y0, dmax, wsum + 14.0])
		y0 += GRADE * dmax
		zf -= dmax + STREET
	return lots


## the hillside: each row's slope (grade 0.7) under its lots, a flat street strip in front of it, the shore below, the hill above
func _ground(world: Node3D) -> void:
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color(0.36, 0.30, 0.22)
	earth.roughness = 1.0
	var flags := StandardMaterial3D.new()
	flags.albedo_color = Color(0.46, 0.44, 0.40)
	flags.roughness = 0.95
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := 60.0
	for b: Array in bands:
		var zf: float = b[0]
		var y0: float = b[1]
		var d: float = b[2]
		# the slope from the row's front up to its back
		_quad(st, Vector3(-hw, y0, zf), Vector3(hw, y0, zf), Vector3(hw, y0 + GRADE * d, zf - d), Vector3(-hw, y0 + GRADE * d, zf - d))
	var last: Array = bands[bands.size() - 1]
	var ytop: float = last[1] + GRADE * last[2]
	var ztop: float = last[0] - last[2]
	_quad(st, Vector3(-hw, ytop, ztop), Vector3(hw, ytop, ztop), Vector3(hw, ytop + GRADE * 60.0, ztop - 60.0), Vector3(-hw, ytop + GRADE * 60.0, ztop - 60.0))
	_quad(st, Vector3(-hw, -0.05, 140.0), Vector3(hw, -0.05, 140.0), Vector3(hw, -0.05, 24.0), Vector3(-hw, -0.05, 24.0))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = earth
	world.add_child(mi)
	for b: Array in bands:
		var strip := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(hw * 2.0, 0.3, STREET)
		strip.mesh = bm
		strip.material_override = flags
		strip.position = Vector3(0.0, float(b[1]) - 0.15, float(b[0]) + STREET / 2.0)
		world.add_child(strip)


## a quad wound clockwise seen from above (Godot's front faces), its normal up
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p in [a, c, b, a, d, c]:
		st.add_vertex(p)
