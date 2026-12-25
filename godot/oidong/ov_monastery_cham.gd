extends Node3D
## Longsong's Annual Masked Cham Dance of the Cataclysm (Pilgrimage Festival Event):
##   - Held once a year on Day 180 (YEAR_DAYS = 365, LORE.md §12) — or immediately via `--cham-festival`
##     or `set_festival_active(true)`.
##   - Triggers a major Xanadu & Oidong Valley pilgrimage surge (festival pilgrim tents pitched on the camp
##     ground, offerings strictly booked into ov_monastery_econ.gd's closed double-entry ledger).
##   - Spawns 8 real rigged `KCharFigure` masked Cham dancers (`people="historians"`, `tier="cham"`, 0 box NPCs)
##     orbiting and dancing in a 9.5 m ring in the Debate Court (0, 40.38, 51) around a Cataclysm ritual
##     brazier & saffron/crimson sand-mandala, plus 4 seated musician monks on the north dais.
##   - Performs the 5-Act Tale of the Cataclysm (08:00–16:00):
##       Act I   (08:00–09:30): The Age Before — The Ancients' High Vault & Warning Unheeded
##       Act II  (09:30–11:00): The Shattering Sky — The Orbital Eigenweapon & Column of Air
##       Act III (11:00–12:30): The Eruption of the Lesser Throne — Loss of the Old Eastern Monastery
##       Act IV  (12:30–14:30): The Sealing of the Depths — Raising Longsong & Turning the Procrastinator
##       Act V   (14:30–16:00): The Vow of Remembrance — Seen, Said, Inferred

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const STAGE_GLB := "res://data/oidong/longsong_cham_stage.glb"
const AFFAIRS_GLB := "res://data/oidong/longsong_affairs_kit.glb"
const CHAR_DIR := "res://data/characters"

const YEAR_DAYS := 365
const ANNUAL_CHAM_DAY := 180
const COURT_CENTER := Vector3(0.0, 40.38, 51.0)
const RING_RADIUS := 9.2
const DANCER_COUNT := 8

const ACTS := [
	{"id": 1, "h0": 8.0, "h1": 9.5, "title": "Act I: The Age Before", "clip": "walk", "speed": 0.22,
		"brazier_col": Color(1.0, 0.78, 0.34), "summary": "The Ancients' High Vault and the ancestral warning unheeded."},
	{"id": 2, "h0": 9.5, "h1": 11.0, "title": "Act II: The Shattering Sky", "clip": "attack", "speed": 0.58,
		"brazier_col": Color(1.0, 0.24, 0.14), "summary": "The orbital eigenweapon deletes the sphere and tears the sky."},
	{"id": 3, "h0": 11.0, "h1": 12.5, "title": "Act III: The Eruption of the Lesser Throne", "clip": "idle", "speed": 0.16,
		"brazier_col": Color(0.95, 0.42, 0.12), "summary": "Mourning the old eastern monastery and its lost archives."},
	{"id": 4, "h0": 12.5, "h1": 14.5, "title": "Act IV: The Sealing of the Depths", "clip": "walk", "speed": 0.36,
		"brazier_col": Color(0.35, 0.78, 1.0), "summary": "The founding of Longsong and the turning of the Procrastinator."},
	{"id": 5, "h0": 14.5, "h1": 16.0, "title": "Act V: The Vow of Remembrance", "clip": "idle", "speed": 0.24,
		"brazier_col": Color(1.0, 0.85, 0.40), "summary": "Seen, Said, Inferred — blessing the pilgrims so the past is not repeated."},
]

var monastery: RefCounted = null
var econ: Node3D = null
var affairs: Node3D = null
var root: Node3D = null
var dancers: Array = []       # {node, fig, angle0, clip}
var _brazier_mat: StandardMaterial3D = null
var _brazier_sm: ShaderMaterial = null # the kit stage's ActFlameCore (longsong_ritual_brazier.gdshader), tinted per act
var _festival_active := false
var _forced_active := false
var _offerings_booked_year := -1
var _last_act_id := -1
var _t := 0.0

var metrics := {
	"loaded": false,
	"annual_day": ANNUAL_CHAM_DAY,
	"festival_active": false,
	"dancers_spawned": 0,
	"current_act": 0,
	"current_act_title": "",
	"acts_performed": 0,
	"festival_pilgrims": 0,
	"festival_offerings_silver": 0.0,
}


func setup(p_monastery: RefCounted, p_econ: Node3D = null, p_affairs: Node3D = null, force_active: bool = false) -> bool:
	monastery = p_monastery
	econ = p_econ
	affairs = p_affairs
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryChamFestival"
	(monastery.get("node") as Node3D).add_child(root)

	_build_festival_stage()
	if not defer_dancers:
		_spawn_cham_dancers()

	metrics["loaded"] = true
	metrics["dancers_spawned"] = dancers.size()
	set_festival_active(force_active, 0)
	return true


func set_festival_active(active: bool, year_idx: int = 0) -> void:
	_forced_active = active
	_apply_active_state(active, year_idx)


func _apply_active_state(active: bool, year_idx: int) -> void:
	_festival_active = active
	metrics["festival_active"] = active
	if root != null:
		root.visible = active
	if active and _offerings_booked_year != year_idx:
		_offerings_booked_year = year_idx
		metrics["festival_pilgrims"] = int(metrics["festival_pilgrims"]) + 180
		# Book pilgrimage festival offerings into the closed double-entry economy ledger (0.000000 residual)
		if econ != null and econ.has_method("trade_information_with_delegate"):
			econ.call("trade_information_with_delegate", "annual_cham_pilgrims",
				"Annual Masked Cham Dance of the Cataclysm pilgrimage offerings",
				380.0, {"barley": 45.0, "butter": 20.0, "incense": 24.0, "lamp_oil": 25.0})
			metrics["festival_offerings_silver"] = float(metrics["festival_offerings_silver"]) + 380.0
		if affairs != null and affairs.has_method("_log"):
			affairs.call("_log", ANNUAL_CHAM_DAY, 8, "cham_festival",
				"Annual Masked Cham Dance of the Cataclysm opened in the Debate Court (+180 pilgrims).")


func _act_for_hour(hour: float) -> Dictionary:
	for a_v: Variant in ACTS:
		var a: Dictionary = a_v
		if hour >= float(a["h0"]) and hour < float(a["h1"]):
			return a
	return ACTS[1] if _forced_active else {}


func step(dt: float, day: int, hour: float) -> void:
	if not bool(metrics["loaded"]):
		return
	var day_of_year := posmod(day, YEAR_DAYS)
	var year_idx := int(day / YEAR_DAYS)
	var should_run := _forced_active or (day_of_year == ANNUAL_CHAM_DAY and hour >= 7.5 and hour <= 17.0)
	if should_run != _festival_active:
		_apply_active_state(should_run, year_idx)
	if not _festival_active:
		return

	_t += dt
	var act := _act_for_hour(hour)
	if act.is_empty():
		act = ACTS[0]
	var aid := int(act["id"])
	if aid != _last_act_id:
		_last_act_id = aid
		metrics["current_act"] = aid
		metrics["current_act_title"] = str(act["title"])
		metrics["acts_performed"] = int(metrics["acts_performed"]) + 1
		if _brazier_mat != null:
			var col: Color = act["brazier_col"]
			_brazier_mat.albedo_color = col
			_brazier_mat.emission = col
		if _brazier_sm != null:
			var col2: Color = act["brazier_col"]
			_brazier_sm.set_shader_parameter("act_color", Vector3(col2.r, col2.g, col2.b))
		if affairs != null and affairs.has_method("_log"):
			affairs.call("_log", day, int(hour), "cham_festival", "%s — %s" % [str(act["title"]), str(act["summary"])])

	# Animate the 8 masked Cham dancers orbiting & performing the Cataclysm choreography
	var ang_spd := float(act["speed"])
	var want_clip := str(act["clip"])
	for d_v: Variant in dancers:
		var d: Dictionary = d_v
		var nd: Node3D = d["node"] as Node3D
		var fig: KCharFigure = d["fig"] as KCharFigure
		var a := float(d["angle0"]) + _t * ang_spd
		var r := RING_RADIUS + sin(_t * 1.4 + float(d["angle0"]) * 2.0) * 0.65
		nd.position = COURT_CENTER + Vector3(cos(a) * r, 0.0, sin(a) * r)
		# Face tangent along the clockwise wheel-turning circle (or inward during Act III lament)
		nd.rotation.y = atan2(-sin(a), cos(a)) if aid != 3 else atan2(-cos(a), -sin(a))
		if fig != null and str(d["clip"]) != want_clip:
			if fig.player != null and fig.player.has_animation(want_clip):
				fig.play(want_clip)
			d["clip"] = want_clip


## the delivered stage (longsong_cham_stage.glb: the Cataclysm mandala and its brazier) on the Debate Court, the brazier's
## flame and incense plume on their own shaders, and four festival pilgrim tents (longsong_affairs_kit.glb) on the camp
## ground; false if the kits are not in the checkout
func _build_kit_stage() -> bool:
	if not KitPiece.has_root(STAGE_GLB, "ChamFestivalStage"):
		return false
	var st := KitPiece.place(root, STAGE_GLB, "ChamFestivalStage", COURT_CENTER, 0.0, false, false)
	if st == null:
		return false
	var fl := st.find_child("ActFlameCore*", true, false) as MeshInstance3D
	if fl != null:
		_brazier_sm = ShaderMaterial.new()
		_brazier_sm.shader = load("res://shaders/longsong_ritual_brazier.gdshader")
		fl.material_override = _brazier_sm
	var smk := st.find_child("IncenseSmokePlume*", true, false) as MeshInstance3D
	if smk != null:
		var sm_s := ShaderMaterial.new()
		sm_s.shader = load("res://shaders/longsong_incense_smoke.gdshader")
		smk.material_override = sm_s
	for i in range(4):
		KitPiece.place(root, AFFAIRS_GLB, "FestivalPilgrimTent", Vector3(114.0 + float(i) * 14.0, -7.5, -82.0), PI, false)
	metrics["stage_kit"] = true
	return true


func _build_festival_stage() -> void:
	if _build_kit_stage():
		return
	# Central Cataclysm sand-mandala & ceremonial bronze brazier in the Debate Court
	var mandala_mat := StandardMaterial3D.new()
	mandala_mat.albedo_color = Color(0.78, 0.22, 0.12)
	mandala_mat.roughness = 0.85
	var outer_ring := MeshInstance3D.new()
	var om := CylinderMesh.new(); om.top_radius = 4.6; om.bottom_radius = 4.6; om.height = 0.06; om.radial_segments = 32
	outer_ring.mesh = om; outer_ring.material_override = mandala_mat
	outer_ring.position = COURT_CENTER + Vector3(0.0, 0.03, 0.0)
	root.add_child(outer_ring)

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.88, 0.66, 0.18); gold_mat.metallic = 0.72; gold_mat.roughness = 0.35
	var inner_ring := MeshInstance3D.new()
	var im := TorusMesh.new(); im.inner_radius = 3.6; im.outer_radius = 3.9
	inner_ring.mesh = im; inner_ring.material_override = gold_mat
	inner_ring.position = COURT_CENTER + Vector3(0.0, 0.08, 0.0)
	root.add_child(inner_ring)

	# Central Cataclysm fire-brazier whose flame color shifts per Act I–V
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.42, 0.28, 0.14); bronze.metallic = 0.80; bronze.roughness = 0.32
	var bowl := MeshInstance3D.new()
	var bm := CylinderMesh.new(); bm.top_radius = 1.1; bm.bottom_radius = 0.65; bm.height = 1.25; bm.radial_segments = 18
	bowl.mesh = bm; bowl.material_override = bronze
	bowl.position = COURT_CENTER + Vector3(0.0, 0.625, 0.0)
	root.add_child(bowl)

	_brazier_mat = StandardMaterial3D.new()
	_brazier_mat.albedo_color = Color(1.0, 0.35, 0.14)
	_brazier_mat.emission_enabled = true
	_brazier_mat.emission = Color(1.0, 0.32, 0.12)
	_brazier_mat.emission_energy_multiplier = 3.6
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new(); fm.radius = 0.72; fm.height = 1.1
	flame.mesh = fm; flame.material_override = _brazier_mat
	flame.position = COURT_CENTER + Vector3(0.0, 1.45, 0.0)
	root.add_child(flame)

	# 4 canonical white cotton festival pilgrim tents on the camp ground (40-ls-plan.js P.CAMP: x=110..186, z=-84.5..-79.5)
	var tent_mat := StandardMaterial3D.new()
	tent_mat.albedo_color = Color(0.90, 0.87, 0.80); tent_mat.roughness = 0.85
	for i in range(4):
		var t := MeshInstance3D.new()
		var cone := CylinderMesh.new(); cone.top_radius = 0.15; cone.bottom_radius = 2.6; cone.height = 3.0; cone.radial_segments = 8
		t.mesh = cone; t.material_override = tent_mat
		t.position = Vector3(114.0 + float(i) * 14.0, -7.5 + 1.5, -82.0)
		root.add_child(t)


## set, `setup` leaves the dancers to `spawn_next`, one a call, on the main thread (xanadu/xa_longsong_mount.gd)
var defer_dancers := false


func spawn_next() -> bool:
	if dancers.size() < DANCER_COUNT:
		_spawn_cham_dancers(dancers.size() + 1)
		metrics["dancers_spawned"] = dancers.size()
	return dancers.size() < DANCER_COUNT and KratorSimCrowdScript.has_character_pieces()


func _spawn_cham_dancers(upto := DANCER_COUNT) -> void:
	if not KratorSimCrowdScript.has_character_pieces():
		return
	KratorSimCrowdScript._ensure_peoples()
	for i in range(dancers.size(), upto):
		var a := float(i) / float(DANCER_COUNT) * TAU
		var holder := Node3D.new()
		holder.name = "ChamDancer_%02d" % i
		holder.position = COURT_CENTER + Vector3(cos(a) * RING_RADIUS, 0.0, sin(a) * RING_RADIUS)
		holder.rotation.y = atan2(-sin(a), cos(a))
		root.add_child(holder)

		var kfig := KCharFigure.new()
		kfig.crowd_lite = true
		kfig.load_body(CHAR_DIR, "mpfb_male" if i % 2 == 0 else "mpfb_female")
		holder.add_child(kfig)
		var rec: Dictionary = KratorSimCrowdScript.build_cultural_record(92000 + i * 53, kfig.kit, "historians", "cham")
		kfig.apply(rec)
		if kfig.player != null and kfig.player.has_animation("attack"):
			kfig.play("attack")
			kfig.player.advance(float(i) * 0.17)
		dancers.append({"node": holder, "fig": kfig, "angle0": a, "clip": "attack"})
