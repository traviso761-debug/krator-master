extends "res://guari.gd"
## Tiguantin Viejo, the cloud-forest town over the buried First Monastery (settlements/tiguantin-viejo/PLAN.md; scale model 5.1
## edit 43: px 1093,860, 2,682 m on the plateau's wet western face, Cfa, 4,000 mm). Guari's scene (guari.gd) on Viejo's site:
## Esper's ground module on godot/data/tiguantin-viejo (baked by settlements/tiguantin-viejo/tools/bake_ground.py, which takes
## Guari's bake), the cloud forest (tiguantin/tv_forest.gd) and its sward (tiguantin/tv_sampler.gd) in place of the puna's, the
## cloud deck under the town at the fog belt's top, and the wet air. Stage V1: the ground and the forest; the town (V2), the
## skylight and the monks' dig (V3) and the archive's vault (V4) follow. Same CLI and --shot-pois as Guari's.
const ViejoForest := preload("res://tiguantin/tv_forest.gd")
const ViejoSampler := preload("res://tiguantin/tv_sampler.gd")

## the fog belt's top on the face (biomes/ehighlands PLAN-STATIONS station 7: 2,390-2,570 m): the deck lies just under the town,
## whose lowest terraces stand in its edge
const VIEJO_DECK_M := 2560.0


## the wet face's weather: the cells on warmer, far wetter axes than the puna's (kits/crops: the Cfa face at 4,000 mm)
const VIEJO_AXES := {"warmth": 0.3, "aridity": 0.08, "pressure": 0.75}


func _init() -> void:
	cloud_deck_m = VIEJO_DECK_M
	wx_axes = VIEJO_AXES
	wx_cold = false


## the town is drawn once it is laid (V2): until then the scene stands without it, and asks for no file
func _parse_cli_args() -> void:
	super._parse_cli_args()
	if not FileAccess.file_exists(_site_data_dir() + _site_laid_file()):
		build_town = false


func _site_px() -> Vector2:
	return Vector2(1093.0, 860.0)


## the air at 2,680 m (Guari's scale height of 8.3 km from its 1.04 at 3,500 m)
func _site_pressure() -> float:
	return 1.15


func _site_data_dir() -> String:
	return "res://data/tiguantin-viejo/"


func _site_laid_file() -> String:
	return "viejo-laid.json"


func site_title() -> String:
	return "Tiguantin Viejo — the cloud-forest town over the First Monastery"


func site_subtitle() -> String:
	return "Tiguantin Viejo, on the plateau's wet western face · V1: the ground and the cloud forest"


## the wet face's air: thick with cloud and close fog, the sky greyer than the puna's
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.55
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000038
	sky._constants()
	sky._update()
	if sky.env != null:
		(sky.env as Environment).fog_aerial_perspective = 0.45


## the ground: Guari's, its shader drawn toward the wet face's moss and leaf litter
func _setup_world() -> void:
	super._setup_world()
	if not metrics.get("ground_loaded", false):
		return
	var mat: ShaderMaterial = ground.get("mat_ground")
	mat.set_shader_parameter("ground_tint", Vector3(0.62, 0.78, 0.50))
	mat.set_shader_parameter("desert_variety", 0.0)
	mat.set_shader_parameter("wet_tint", Vector3(0.36, 0.58, 0.28))
	mat.set_shader_parameter("wet_mix", 0.85)
	# the forest's soil holds to the steep ground: the faces turn to rock later than the puna's, their beds faint under the moss
	mat.set_shader_parameter("slope_soft", 3.6)
	mat.set_shader_parameter("strata_k", 0.3)


## the air's veil thicker than the look's: the cloud forest stands in wet air all day (krator/kair.gd: the world's wet, the
## volumetric fog's density). The ground mist is the weather's (the wet axes' fog cells): raised further it fills the face
## below a summit to a flat grey band that hides the cloud sea
func _setup_life() -> void:
	super._setup_life()
	if air != null:
		var sp: Dictionary = (air.get("spec") as Dictionary).duplicate()
		sp["wet"] = maxf(float(sp.get("wet", 0.0)), 0.65)
		sp["vfog_density"] = 0.0011
		air.set("spec", sp)


func _make_flora() -> Node3D:
	var f := ViejoForest.new()
	return f


func _make_sampler() -> RefCounted:
	return ViejoSampler.new(ground)


func _setup_desert() -> void:
	super._setup_desert()
	if desert != null:
		desert.name = "CloudForest"


## the lowest ground within r of a point (a 48 m lattice)
func hollow_near(cx: float, cz: float, r: float) -> Vector3:
	var best := Vector3(cx, height_at(cx, cz), cz)
	var x := cx - r
	while x <= cx + r:
		var z := cz - r
		while z <= cz + r:
			var h := height_at(x, z)
			if h < best.y and Vector2(x - cx, z - cz).length() <= r:
				best = Vector3(x, h, z)
			z += 48.0
		x += 48.0
	return best


## a clearing near a point (the forest's open field under 0.1): on rings 30 m apart
func clearing_near(cx: float, cz: float, max_r: float) -> Vector3:
	var f: Object = desert
	var r := 0.0
	while r < max_r:
		var n := maxi(1, int(TAU * r / 30.0))
		for k in range(n):
			var a := TAU * float(k) / float(n)
			var x := cx + cos(a) * r
			var z := cz + sin(a) * r
			if f != null and float(f.call("open_at", x, z)) < 0.1:
				return Vector3(x, height_at(x, z), z)
		r += 30.0
	return Vector3(cx, height_at(cx, cz), cz)


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var y0: float = y.call(0.0, 0.0)
	# the summits' eyes stand over the canopy (its tallest crowns about 34 m)
	var top := summit_near(0.0, 0.0, 2000.0)
	var low := hollow_near(-1400.0, 0.0, 600.0)
	var cl := clearing_near(300.0, 300.0, 1500.0)
	var out := [
		{"label": "Morning on the wet face", "hour": 7.6, "eye": Vector3(top.x, top.y + 55.0, top.z), "target": Vector3(-3000.0, cloud_deck_m, 600.0)},
		{"label": "The pin's clearing (walk)", "walk": true, "walk_pos": Vector3(0, 0, 0), "yaw_deg": 90.0, "pitch_deg": -6.0},
		{"label": "Under the canopy east of the pin (walk)", "walk": true, "walk_pos": Vector3(260, 0, -120), "yaw_deg": 60.0, "pitch_deg": 2.0},
		{"label": "A herders' clearing (walk)", "walk": true, "walk_pos": Vector3(cl.x, 0, cl.z), "yaw_deg": 135.0, "pitch_deg": -3.0},
		{"label": "The town's ground from above", "eye": Vector3(-520.0, y0 + 260.0, 480.0), "target": Vector3(0.0, y0, 0.0)},
		{"label": "Down the face to the cloud sea", "eye": Vector3(top.x, top.y + 55.0, top.z), "target": Vector3(-6000.0, cloud_deck_m - 200.0, 0.0)},
		{"label": "The face from over the cloud", "eye": Vector3(low.x - 1800.0, cloud_deck_m + 120.0, low.z + 900.0), "target": Vector3(0.0, y0 + 80.0, 0.0)},
		{"label": "East up the face toward the rim", "eye": Vector3(-200.0, y.call(-200.0, 0.0) + 30.0, 0.0), "target": Vector3(6000.0, y.call(6000.0, 0.0) + 200.0, 0.0)},
	]
	return out
