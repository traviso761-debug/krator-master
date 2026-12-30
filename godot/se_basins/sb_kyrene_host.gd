extends "res://kyrene_fall/kf_sites.gd"
## ONE OF KYRENE'S PIECES IN THE OPEN WORLD (openworld/kyrene-fall/PLAN.md K6; se_basins/sb_kyrene.gd mounts them): Kyrene's own builder
## (kyrene_fall/kf_sites.gd), run in place on the SE basins' drawn ground (godot/CLAUDE.md rule 8). The piece keeps its TRUE size (the owner,
## 2026-12-23): the drawn world is 1:20 in its distances, every town and wreck in it 1:1.
##
## What differs from the scene, and why:
##   - no sky, sun, camera or save of its own: the open world's are used (no _ready of the scene's);
##   - the ground is the region's (height_at, scene frame, from `origin`), with none of the site's own shaping: the groove, the banked sand,
##     the craters and the furrows the bigger pieces cut (kf_sites.gd height, _dent) are not in the drawn ground yet (PLAN K5: carve them
##     before the rivers), and a piece seated in a hollow the ground does not have would float. So everything sits on the drawn ground;
##   - the trail runs here as its own host, site "trail-open" (sb_kyrene.gd), with sb_kyrene_trail.gd's drawn map: the landmarks keep only
##     what lies round them (_strew), and Darling's field is the town's own, not the trail's.

const SbTrail := preload("res://se_basins/sb_kyrene_trail.gd")

var region: RefCounted = null               # the SE basins' ground (sb_region_ground.gd)
var origin := Vector2.ZERO                  # this host's (0, 0) in the scene frame
var places: Dictionary = {}                 # godot/se_basins/places.json
var eye_local := Vector2.INF                # the eye in this host's frame, as last told (sb_kyrene.gd)
var shown := false
var built_ms := 0


## the scene's start without the scene: Kyrene's records, its materials, the nodes the builders fill
func _ready() -> void:
	_fall = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/fall.json"))
	_all = _fall.sites
	_trail = SbTrail.new(_fall, places, region)
	_noise.seed = 1974
	_noise.frequency = 1.0 / 900.0
	_noise.fractal_octaves = 4
	_steel.shader = STEEL
	_earth.shader = EARTH
	for q in [[_steel, "plate", "plate"], [_steel, "paint", "paint"], [_steel, "rust", "rust"], [_earth, "sand", "sand"], [_earth, "pave", "pavement"]]:
		q[0].set_shader_parameter(q[1] + "_a", _tex(q[2], "albedo"))
		q[0].set_shader_parameter(q[1] + "_n", _tex(q[2], "nr"))
	for m in [_earth, _steel]:
		m.set_shader_parameter("haze_col", Vector3(HAZE_COL.r, HAZE_COL.g, HAZE_COL.b))
	field.h = self
	for x in [_piece, _litter, field.node, field.litter, field.solid]:
		add_child(x)


## the drawn ground, in this host's frame
func _land(x: float, z: float) -> float:
	return float(region.call("height_at", origin.x + x, origin.y + z))


func height(x: float, z: float) -> float:
	return _land(x, z)


## only the open trail reads the long trail: a landmark keeps what lies round it, Darling its own field
func on_trail() -> bool:
	return site == "trail-open"


## build one piece where it lies (show_site, on the drawn ground)
func build(id: String) -> void:
	var t0 := Time.get_ticks_msec()
	show_site(id)
	shown = true
	built_ms = Time.get_ticks_msec() - t0


## the field round the eye: put up at once (`now`) or kept up with on a worker
func keep_up(e: Vector2, now := false) -> void:
	eye_local = e
	if now or field.at == Vector2.INF:
		field.now(e, false, false)
	else:
		field.follow(e, false, false)


## let go of the field and what was laid for it (the trail host, moving its origin)
func drop_field() -> void:
	field.clear()
	eye_local = Vector2.INF


func _process(_dt: float) -> void:
	if _darling != null and eye_local != Vector2.INF:
		_near_t -= _dt
		if _near_t <= 0.0:
			_near_t = 0.2
			var eye := Vector3(eye_local.x, height(eye_local.x, eye_local.y) + 1.7, eye_local.y)
			_darling.near(eye)


func ensure_sim_ready(eye_global: Vector3 = Vector3.ZERO) -> void:
	if _darling == null:
		return
	_darling.step_sim_setup(true)
	if is_inside_tree() and eye_global != Vector3.ZERO:
		var loc := to_local(eye_global)
		while _darling.near(loc):
			pass


func tick_sim(dt: float, day: float, hour: float, cam_global: Vector3) -> void:
	if _darling == null or not is_inside_tree():
		return
	var loc := to_local(cam_global)
	if _darling.sim == null:
		if Vector2(loc.x, loc.z).length() > 4500.0:
			return
		_darling.step_sim_setup(false)
		if _darling.sim == null:
			return
	_darling.sim.call("tick_frame", dt, day, hour, loc)


func _unhandled_key_input(_e: InputEvent) -> void:
	pass


func _exit_tree() -> void:
	field.wait()
