extends SceneTree
## How the feet meet the floor, for the eye: a figure walks past at the pace a walker keeps (krator/character/kchar_stride.gd), and
## its feet are filmed from the side. walker_feet_test.gd measures the same thing. Windowed, on the GPU, a sheet for each figure:
##   python tools/harness.py lock --priority --lane rtx --desc "feet shots" -- <godot> --path godot --resolution 480x240 --script res://tests/character/walker_feet_shots.gd
## FEET_OUT: the folder the sheets go to (<who>-<clip>-<view>.png). FEET_WHO: whom, with commas (WHO below; "man,woman,giant").
## FEET_VIEW: "step", the camera standing on the ground beside one step of the right foot, "side", going along with the hips, or
## "body", the whole figure going along (one that is dressed); several with commas ("step,side"). FEET_SPEED: metres a second (1.6).
## FEET_CLIP: clips to play in place of the pace's own, each at the speed its feet hold ("walk_formal,crouch_walk"), or standing (idle_4).
## FEET_CAME=1: the upper half of each of those sheets is the clip as it came, before krator/character/kchar_tread.gd put it right.
const Legs := preload("res://krator/character/kchar_stride.gd")
const Feet := preload("res://tests/character/walker_feet_test.gd")
const DIR := "res://data/characters"
const DT := 1.0 / 60.0
const COLS := 4
const ROWS := 4
# who: [body, what goes into its record]
const WHO := {
	"man": ["mpfb_male", {}], "woman": ["mpfb_female", {}], "giant": ["mpfb_giant", {}],
	"tall": ["mpfb_male", {"morph": {"height": 1.0}}], "short": ["mpfb_female", {"morph": {"height": -1.0}}],
	"boots": ["mpfb_male", {"armour": {"feet": "order_m_keeper_boots"}}], "boots_f": ["mpfb_female", {"armour": {"feet": "order_f_tethis_boots"}}],
	"coyote": ["mpfb_male", {"mods": ["mod_legs_coyote"]}], "frog": ["mpfb_female", {"mods": ["mod_legs_frog"]}],
	"town": ["mpfb_male", {"armour": {"torso": "xan_m_town_tunic", "legs": "xan_m_town_trousers", "feet": "xan_m_town_boots"}}],
	"town_f": ["mpfb_female", {"armour": {"torso": "xan_f_town_tunic", "legs": "xan_f_town_trousers", "feet": "xan_f_town_boots"}}],
	"robe": ["mpfb_male", {"armour": {"torso": "order_m_monk_robe", "feet": "order_m_sandals"}}],
}
var cam: Camera3D
var came := _env("FEET_CAME", "") != ""


func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k)
	return v if v != "" else d


func _initialize() -> void:
	_run()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.60, 0.64, 0.70)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.74, 0.74, 0.76)
	e.ambient_light_energy = 0.7
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-62.0, -70.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	root.add_child(sun)
	# a floor banded every 10 cm across the way they go, and some way behind them for one that walks backward: a foot that slides
	# shows against it
	for i in 500:
		var band := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(24.0, 0.1, 0.1)
		band.mesh = bm
		band.position = Vector3(0.0, -0.05, -20.0 + i * 0.1)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.50, 0.45, 0.38) if i % 2 == 0 else Color(0.42, 0.38, 0.32)
		m.roughness = 1.0
		band.material_override = m
		root.add_child(band)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	root.add_child(cam)
	cam.make_current()


# `wide` metres across, its middle `high` over the floor, the way they go to the right of the picture
func _film(z: float, wide: float, high: float, x := 0.0) -> void:
	cam.size = wide
	var at := Vector3(x, high, z)
	cam.look_at_from_position(at + Vector3(-8.0, 0.55, 0.0), at)


func _figure(who: String) -> KCharFigure:
	var spec: Array = WHO[who]
	var f := KCharFigure.new()
	f.load_body(DIR, spec[0])
	f.ready.connect(f.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(f)
	var rec := KChar.blank(f.kit)
	for k: String in spec[1]:
		if spec[1][k] is Dictionary:
			for j: String in spec[1][k]:
				rec[k][j] = spec[1][k][j]
		else:
			rec[k] = spec[1][k]
	f.apply(rec)
	return f


func _run() -> void:
	await process_frame
	_stage()
	var out := _env("FEET_OUT", ".")
	DirAccess.make_dir_recursive_absolute(out)
	var speed := float(_env("FEET_SPEED", "1.6"))
	for who: String in _env("FEET_WHO", "man,woman,giant").split(","):
		var fig := _figure(who)
		fig.play("idle")
		var libs: Array[AnimationLibrary] = [fig.player.get_animation_library("")]
		if came:
			libs.push_front(Feet._raw(fig))
		var legs := Legs.new(fig)
		for clip: String in _env("FEET_CLIP", "").split(","):
			for view: String in _env("FEET_VIEW", "step,side").split(","):
				if view == "body" and not (WHO[who][1] as Dictionary).get("armour", {}).has("torso"):
					continue
				await _sheet(fig, legs, libs, clip, speed, view, "%s/%s-%s-%s.png" % [out, who, clip if clip != "" else "%.1f" % speed, view])
		fig.queue_free()
	quit(0)


# (`libs`: the clips it plays, or as they came and as they are)
func _sheet(fig: KCharFigure, legs: Legs, libs: Array[AnimationLibrary], clip: String, speed: float, view: String, path: String) -> void:
	var v := Vector3(0.0, 0.0, speed)
	var rate := 1.0
	var halves := 1
	if clip == "":
		var p: Array = legs.pace(speed)
		clip = p[0]
		rate = p[1]
	elif fig.player.has_animation(clip):
		v = Feet._pace(fig, clip)
		v = v if v.length() > 0.1 else Vector3.ZERO
		halves = libs.size()
	else:
		print("     no clip %s" % clip)
		return
	fig.position = Vector3.ZERO
	fig.play(clip)
	var k := fig.size
	var ball := fig.skeleton.find_bone("RightToeBase")
	var step := func() -> void:
		fig.position += v * DT
		legs.step(DT, rate)
	for i in 45:
		step.call()
	# once through, for where the right foot stands: from the frame it comes down to the one it leaves by, and where that is
	var own := fig.player.get_animation(clip)
	var turn := own.length / (rate * fig.cadence)
	var n := maxi(COLS * ROWS, int(round(turn / DT)))
	n = mini(n, 240 if own.length < 6.0 else 600)
	var went := []
	var hips := fig.skeleton.find_bone("Hips")
	var seat := INF                            # how low the hips come: "side" is of the legs, and ends under them
	for i in n:
		step.call()
		went.append((fig.skeleton.global_transform * fig._gp(ball)).origin)
		seat = minf(seat, (fig.skeleton.global_transform * fig._gp(hips)).origin.y)
	var low := INF
	for p: Vector3 in went:
		low = minf(low, p.y)
	var down := []
	for i in n:
		down.append((went[i] as Vector3).y < low + 0.02 * k)
	var first := 0
	var most := 0
	for i in n:                                # the longest time it is down, across the clip's seam too
		var m := 0
		while m < n and down[(i + m) % n]:
			m += 1
		if m > most:
			most = m
			first = i
	var from := 0
	var shots := COLS * ROWS / halves
	var every := n / float(shots)
	var stands := 0.0
	if view == "step" and most < n:
		from = first - int(0.10 * n)
		every = (most + 0.20 * n) / float(shots)
		var mid := first + most / 2                    # (that step comes again a stride on, and another where the film begins past the seam)
		stands = (went[mid % n] as Vector3).z + v.z * DT * n * (1 + mid / n + (1 if from < 0 else 0))
	from = posmod(from, n)
	var sheet: Image = null
	for b in halves:
		if halves > 1:                         # (each of the two from the same place, as far into it)
			fig.position = Vector3.ZERO
			Feet._from(fig, libs[b])
			fig.play(clip)
			for i in 45 + n:
				step.call()
		if own.loop_mode == Animation.LOOP_NONE:   # (a kick is over by now: from its start)
			from = 0
			if halves > 1:
				fig.play("")
			fig.play(clip)
		for i in from:
			step.call()
		var done := 0.0
		for s in shots:
			while done < s * every:
				step.call()
				done += 1.0
			var at := (fig.skeleton.global_transform * fig._gp(hips)).origin
			if view == "step" and most < n:
				_film(stands - 0.04 * k, 0.72 * k, 0.13 * k)
			elif view == "body":
				_film(at.z, 4.0 * k, 0.95 * k, at.x)
			else:
				_film(at.z, 1.5 * k, minf(0.32 * k, seat - 0.6 * k), at.x)
			for i in 2:
				await process_frame
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			if sheet == null:
				sheet = Image.create(im.get_width() * COLS, im.get_height() * ROWS, false, Image.FORMAT_RGB8)
			var cell := b * shots + s
			sheet.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(cell % COLS * im.get_width(), cell / COLS * im.get_height()))
	sheet.save_png(path)
	print("shot %s: %s at %.2f m/s, rate %.2f, the right foot down %.0f%% of a stride of %.2f s%s" % [path, clip, v.length(), rate, 100.0 * most / n, turn,
		"; above, as it came" if halves > 1 else ""])
