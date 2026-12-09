extends Control
## THE AIR GAUGES of the open Xanadu (the owner, 2026-12-08: "enable atmos pressure gauge and temperature overlay that changes
## with day and season"). A small panel on the host's canvas (bottom left): a barometer dial, the air's pressure where the eye
## is, and the air's temperature there and on the ground under it; and a button (or T) that lays the TEMPERATURE OVERLAY on the
## ground: every ground fragment tinted by its own air temperature now (esper/es_ground.gdshader temp_overlay), banded every
## 5 degC, so the cold heights and the warm basins read at a glance and move with the hour and the year.
##
## THE AIR, one law for the gauge and the overlay (plain arithmetic, `air_c` and `pressure_atm` are static for the tests):
##   pressure   the sphere's barometric law (krator/catch_bowl_network.gd pressure_at_elev: 1.60 atm at sea level, 8 km scale;
##              Lake Erehwon at -520 m reads 1.71, as xanadu_open.gd _site_pressure's 1.70)
##   mean       the site's mean (the bake's climate tm at its datum, as the ground's shader takes it: site_temp, site_h) carried
##              by the lapse rate (6.5 degC a km) to the height
##   season     SEASON_AMP on the shared calendar's year (KratorCatchBowlNetwork.year_day, the Bowl tune's: one year for the
##              world), warmest at its SEASON_PEAK_YD. Erehwon's coldest month is 19 degC on a mean of 26.9 (the scale
##              model's, xanadu_open.gd tree_line_m): 7.9 degC
##   day        KratorCatchBowlNetwork.diurnal_c: coldest at 03:00, warmest at 15:00, 6.5 degC either way
## --temp-overlay starts with the overlay on.

const SEASON_AMP := 7.9
const LAPSE := 0.0065
const P_LO := 0.4                  # the dial's range, atm
const P_HI := 2.2
const DIAL_R := 34.0

var scene: Node = null
var mat: ShaderMaterial = null
var site_temp := 20.0
var site_h := -512.0
var overlay := false
var now := {}                      # the last reading: {p_atm, air_c, ground_c, shift_c, year_day, hour}
var _lbl: Label
var _btn: Button
var _acc := 1.0


static func pressure_atm(h: float) -> float:
	return KratorCatchBowlNetwork.pressure_at_elev(h)


## the warmth the hour and the season add to the site's mean, degC
static func shift_c(day: float, hour: float) -> float:
	var yd := KratorCatchBowlNetwork.year_day(day)
	return SEASON_AMP * cos(TAU * (yd - KratorCatchBowlNetwork.SEASON_PEAK_YD) / 365.0) + KratorCatchBowlNetwork.diurnal_c(hour)


static func air_c(mean_c: float, datum_h: float, h: float, day: float, hour: float) -> float:
	return mean_c - LAPSE * (h - datum_h) + shift_c(day, hour)


func setup(sc: Node, ui: CanvasLayer) -> void:
	scene = sc
	var region: RefCounted = sc.get("region")
	mat = region.get("mat_ground") if region != null else null
	var meta: Dictionary = region.get("meta") if region != null else {}
	var clim: Dictionary = meta.get("climate", {})
	site_temp = float(clim.get("tm", 20.0))
	site_h = float(meta.get("datum_m", -512.0))
	name = "AirGauges"
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	position = Vector2(12, -150)
	size = Vector2(250, 138)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_lbl = Label.new()
	_lbl.position = Vector2(DIAL_R * 2.0 + 22.0, 8)
	_lbl.add_theme_font_size_override("font_size", 11)
	_lbl.add_theme_color_override("font_color", Color(0.93, 0.86, 0.68))
	add_child(_lbl)
	_btn = Button.new()
	_btn.text = "Heat map (T)"
	_btn.toggle_mode = true
	_btn.position = Vector2(8, 104)
	_btn.add_theme_font_size_override("font_size", 11)
	_btn.toggled.connect(set_overlay)
	add_child(_btn)
	ui.add_child(self)
	if mat != null:
		mat.set_shader_parameter("site_temp", site_temp)
		mat.set_shader_parameter("site_h", site_h)
	set_overlay(OS.get_cmdline_user_args().has("--temp-overlay"))


func set_overlay(on: bool) -> void:
	overlay = on
	if _btn != null and _btn.button_pressed != on:
		_btn.set_pressed_no_signal(on)
	if mat != null:
		mat.set_shader_parameter("temp_overlay", 1.0 if on else 0.0)
	_acc = 1.0


func handle_input(ev: InputEvent) -> bool:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo and (ev as InputEventKey).keycode == KEY_T:
		set_overlay(not overlay)
		return true
	return false


## the reading now (the eye's height, the ground under it, the sky's day and hour); the overlay's shift set every frame
func read() -> Dictionary:
	var sky: Node = scene.get("sky")
	var cam: Camera3D = scene.get("cam")
	var day := float(sky.get("day")) if sky != null else 0.0
	var hour := float(sky.get("hour")) if sky != null else 12.0
	var p := cam.global_position if cam != null else Vector3.ZERO
	var gh := float(scene.call("height_at", p.x, p.z))
	var sh := shift_c(day, hour)
	now = {"p_atm": pressure_atm(p.y), "air_c": air_c(site_temp, site_h, p.y, day, hour), "ground_c": air_c(site_temp, site_h, gh, day, hour),
		"shift_c": sh, "year_day": int(KratorCatchBowlNetwork.year_day(day)), "hour": hour, "eye_h": p.y, "ground_h": gh}
	return now


func _process(dt: float) -> void:
	if scene == null:
		return
	var hui: Variant = scene.get("host").get("ui") if scene.get("host") != null else null
	if hui != null:
		visible = bool((hui as Object).get("chrome_visible"))
	read()
	if mat != null:
		mat.set_shader_parameter("temp_shift", float(now["shift_c"]))
	_acc += dt
	if _acc < 0.25:
		return
	_acc = 0.0
	_lbl.text = "Barometer  %.2f atm\nAir        %+.1f °C\nGround     %+.1f °C\nYear day %d · %02d:%02d" % [float(now["p_atm"]),
		float(now["air_c"]), float(now["ground_c"]), int(now["year_day"]), int(now["hour"]), int(fmod(float(now["hour"]) * 60.0, 60.0))]
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.094, 0.082, 0.059, 0.88))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.44, 0.31, 0.21, 0.85), false, 1.0)
	var c := Vector2(DIAL_R + 12.0, DIAL_R + 14.0)
	# the dial: 240 degrees, P_LO at the left, P_HI at the right; the thin-air zone (under 0.6 atm) red, the sphere's floor amber
	var a0 := deg_to_rad(150.0)
	var a1 := deg_to_rad(390.0)
	draw_arc(c, DIAL_R, a0, a1, 48, Color(0.55, 0.47, 0.33), 3.0)
	var at := func(pv: float) -> float: return lerpf(a0, a1, clampf((pv - P_LO) / (P_HI - P_LO), 0.0, 1.0))
	draw_arc(c, DIAL_R, a0, at.call(0.6), 12, Color(0.75, 0.22, 0.15), 3.0)
	draw_arc(c, DIAL_R, at.call(1.6), a1, 16, Color(0.80, 0.60, 0.22), 3.0)
	for k in range(5, 23):
		var pv := float(k) / 10.0
		var an: float = at.call(pv)
		var r0 := DIAL_R - (7.0 if k % 5 == 0 else 4.0)
		draw_line(c + Vector2(cos(an), sin(an)) * r0, c + Vector2(cos(an), sin(an)) * DIAL_R, Color(0.85, 0.78, 0.60), 1.0)
	if not now.is_empty():
		var an2: float = at.call(float(now["p_atm"]))
		draw_line(c, c + Vector2(cos(an2), sin(an2)) * (DIAL_R - 3.0), Color(0.95, 0.90, 0.75), 2.0)
	draw_circle(c, 3.0, Color(0.95, 0.90, 0.75))
	# the temperature strip under the text: the overlay's own ramp, the eye's air marked
	var x0 := DIAL_R * 2.0 + 22.0
	var w := size.x - x0 - 10.0
	for i in 40:
		var tc := lerpf(-20.0, 45.0, float(i) / 39.0)
		draw_rect(Rect2(x0 + w * float(i) / 40.0, 84.0, w / 40.0 + 0.5, 8.0), temp_colour(tc))
	if not now.is_empty():
		var tx := x0 + w * clampf((float(now["ground_c"]) + 20.0) / 65.0, 0.0, 1.0)
		draw_line(Vector2(tx, 81.0), Vector2(tx, 95.0), Color(1, 1, 1), 2.0)


## the overlay's ramp (es_ground.gdshader temp_ramp, the same stops): -20 violet, -5 blue, 5 cyan, 15 green, 25 yellow, 35 red
static func temp_colour(t: float) -> Color:
	var stops := [[-20.0, Color(0.35, 0.15, 0.55)], [-5.0, Color(0.15, 0.30, 0.85)], [5.0, Color(0.20, 0.75, 0.85)],
		[15.0, Color(0.30, 0.75, 0.25)], [25.0, Color(0.95, 0.85, 0.20)], [35.0, Color(0.90, 0.25, 0.10)], [45.0, Color(0.55, 0.05, 0.10)]]
	if t <= float(stops[0][0]):
		return stops[0][1]
	for i in range(stops.size() - 1):
		var ta := float(stops[i][0])
		var tb := float(stops[i + 1][0])
		if t <= tb:
			return (stops[i][1] as Color).lerp(stops[i + 1][1] as Color, (t - ta) / (tb - ta))
	return stops[-1][1]
