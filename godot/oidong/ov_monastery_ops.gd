extends Node3D
## Longsong Monastery Radio Room & Global Operations Wing (seated in rw.k2.map-room + lr.watch rooftop aerial):
##   - World Space (page frame, layers=3 indoor, zero English text in 3D):
##       * Illuminated Krator World-Map Table (72.0, 49.0, 124.5) with 8 live glowing region pins
##         reflecting active expedition status across the game world
##       * 4 Brass & Bakelite Shortwave Radio / Spark-Gap Transceiver Consoles with copper induction coils
##         and pulsing vacuum-tube signal lamps along the east wall of rw.k2.map-room
##       * 3 Operative Cipher & News-Triage Desks along the west wall
##       * Rooftop Copper Cage Radio Aerial Mast rising above lr.watch (96.0, 73.2, 118.0)
##   - Sim Behavior:
##       * Actively seeks out news & intelligence across Krator from 3 channels:
##           1. Caravan News (pushed by ov_monastery_econ.gd on trade, Gifts of Fealty & Gifts of Esteem)
##           2. Shortwave Radio Transmissions from Order chapterhouses across Krator
##           3. Field Operative Intel Reports from deployed Historians operatives
##       * Plans, outfits, dispatches, tracks, and debriefs expeditions across the whole game world
##         (planning -> outfitting -> deployed -> returning -> completed), updating the map-table pins live.

const ROOM_ID := "rw.k2.map-room"
const ROOM_FLOOR_Y := 49.0
const MAP_TABLE_POS := Vector3(72.0, 49.0, 124.5)
const MAST_POS := Vector3(96.0, 73.2, 118.0)

const WORLD_REGIONS := [
	{"id": "skywatch", "name": "Skywatch Observatory & Jimjam", "pin": Vector2(-1.4, -0.7), "chapterhouse": "Skywatch Priory"},
	{"id": "xanadu", "name": "Xanadu Sultanate", "pin": Vector2(-0.5, -0.8), "chapterhouse": "Xanadu Scriptorium"},
	{"id": "esper", "name": "Esper & the Catch-Bowl", "pin": Vector2(0.8, 0.7), "chapterhouse": "Esper Listening Post"},
	{"id": "strongbow", "name": "Strongbow Cliff Arcology", "pin": Vector2(-0.2, -0.2), "chapterhouse": "Strongbow Scarp Watch"},
	{"id": "highrift", "name": "High Rift & Lake Verdigris", "pin": Vector2(0.2, -0.4), "chapterhouse": "Mirror Grange Relay"},
	{"id": "ringsea", "name": "Ring Sea & Port Visas", "pin": Vector2(-1.6, 0.5), "chapterhouse": "Port Visas Chapterhouse"},
	{"id": "dilihan", "name": "Dilihan & Iziz Corridor", "pin": Vector2(1.5, -0.3), "chapterhouse": "Dalab Relay"},
	{"id": "fellgangs", "name": "Fellgangs & Kimr Frontier", "pin": Vector2(1.3, 0.8), "chapterhouse": "Fellgangs Margin Post"},
]

const RADIO_BULLETINS := [
	{"region": "skywatch", "source": "chapterhouse", "text": "Skywatch Priory reports clear meridian transit; almanac press running at full cadence."},
	{"region": "esper", "source": "chapterhouse", "text": "Esper Listening Post logs heightened dune-raider movement along the north track."},
	{"region": "strongbow", "source": "operative", "text": "Operative dispatch from Strongbow: elevator counterweight inspected; lower scarp fog heavy."},
	{"region": "ringsea", "source": "chapterhouse", "text": "Port Visas Chapterhouse reports Ring Sea merchant fleet delayed by seasonal squalls."},
	{"region": "dilihan", "source": "operative", "text": "Field operative near Iziz reports pre-Cataclysm brass casing recovered from dry cut."},
	{"region": "fellgangs", "source": "operative", "text": "Fellgangs Margin Post warns of early pass snow and Screamer skirmish near Vaktberg."},
	{"region": "highrift", "source": "chapterhouse", "text": "Mirror Grange Relay confirms salt-train departure and stable Lake Verdigris waterline."},
	{"region": "xanadu", "source": "chapterhouse", "text": "Xanadu Scriptorium requests fresh Chronicle folios and reports Sultanate envoy en route."},
]

const EXPEDITION_OBJECTIVES := [
	"Survey pre-Cataclysm archive vault & verify register entries",
	"Escort chronometer calibration team & establish relay cipher",
	"Investigate temporal anomaly report & collect sealed specimens",
	"Deliver sealed Chronicle volumes & audit chapterhouse holdings",
]

var monastery: RefCounted = null
var econ: Node3D = null
var root: Node3D = null
var _pin_mats := {}          # region_id -> StandardMaterial3D
var _signal_mats: Array = [] # pulsing vacuum-tube / beacon materials
var _last_hour := -1
var _t := 0.0
var _exp_seq := 0

var news_inbox: Array = []   # {day, hour, source, sender, region, priority, text}
var by_source := {"caravan": 0, "chapterhouse": 0, "operative": 0, "radio_query": 0}
var seeking_targets: Array = ["skywatch", "esper", "strongbow", "ringsea", "dilihan", "fellgangs"]
var expeditions: Array = []  # {id, region, region_name, chapterhouse, objective, status, phase_h, operatives}

var metrics := {
	"loaded": false,
	"room_id": ROOM_ID,
	"world_fixtures": 0,
	"news_total": 0,
	"caravan_news": 0,
	"chapterhouse_news": 0,
	"operative_news": 0,
	"radio_queries_sent": 0,
	"expeditions_planned": 0,
	"expeditions_active": 0,
	"expeditions_completed": 0,
}


func setup(p_monastery: RefCounted, p_econ: Node3D = null, start_day: int = 0, start_hour: float = 13.0) -> bool:
	monastery = p_monastery
	econ = p_econ
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryOperationsWing"
	(monastery.get("node") as Node3D).add_child(root)

	var fixtures := _build_radio_room()
	metrics["loaded"] = true
	metrics["world_fixtures"] = fixtures

	# Seed 2 initial world expeditions already in progress so the map table is alive on frame 1
	_plan_expedition("strongbow", start_day, int(start_hour), "deployed")
	_plan_expedition("skywatch", start_day, int(start_hour), "planning")
	_refresh_map_pins()
	step(0.0, start_day, start_hour)
	return true


## Called by ov_monastery_econ.gd whenever a trade caravan, Gifts of Fealty, or Gifts of Esteem docks
func ingest_caravan_news(sender: String, text: String, region: String = "oidong", priority: String = "normal") -> void:
	_record_news(0, maxi(0, _last_hour), "caravan", sender, region, priority, text)


func _record_news(day: int, hour_i: int, source: String, sender: String, region: String, priority: String, text: String) -> void:
	news_inbox.append({
		"day": day, "hour": hour_i, "source": source, "sender": sender,
		"region": region, "priority": priority, "text": text,
	})
	if news_inbox.size() > 160:
		news_inbox.pop_front()
	by_source[source] = int(by_source.get(source, 0)) + 1
	metrics["news_total"] = int(metrics["news_total"]) + 1
	metrics["caravan_news"] = int(by_source["caravan"])
	metrics["chapterhouse_news"] = int(by_source["chapterhouse"])
	metrics["operative_news"] = int(by_source["operative"])


func _plan_expedition(region_id: String, day: int, hour_i: int, init_status: String = "planning") -> Dictionary:
	var reg: Dictionary = WORLD_REGIONS[0]
	for r_v: Variant in WORLD_REGIONS:
		if str((r_v as Dictionary)["id"]) == region_id:
			reg = r_v
			break
	_exp_seq += 1
	var obj := str(EXPEDITION_OBJECTIVES[_exp_seq % EXPEDITION_OBJECTIVES.size()])
	var exp := {
		"id": "EXP-%03d" % _exp_seq,
		"region": str(reg["id"]),
		"region_name": str(reg["name"]),
		"chapterhouse": str(reg["chapterhouse"]),
		"objective": obj,
		"status": init_status,
		"phase_h": 0,
		"operatives": 3 + (_exp_seq % 4),
		"started_day": day,
		"started_hour": hour_i,
	}
	expeditions.append(exp)
	metrics["expeditions_planned"] = int(metrics["expeditions_planned"]) + 1
	return exp


func step(dt: float, day: int, hour: float) -> void:
	if not bool(metrics["loaded"]):
		return
	_t += dt

	# Pulse radio console vacuum tubes & rooftop aerial beacon
	for i in range(_signal_mats.size()):
		var sm := _signal_mats[i] as StandardMaterial3D
		if sm != null:
			var wave := 0.55 + 0.45 * sin(_t * (2.6 + float(i) * 0.7) + float(i) * 1.4)
			sm.emission_energy_multiplier = 1.2 + 2.4 * wave

	var hi := int(floor(fposmod(hour, 24.0)))
	if hi == _last_hour:
		return
	_last_hour = hi

	# 1. Seek out news via scheduled shortwave radio polling every 2 hours
	if hi % 2 == 0:
		var target_reg := str(seeking_targets[(day * 12 + hi / 2) % seeking_targets.size()])
		by_source["radio_query"] = int(by_source["radio_query"]) + 1
		metrics["radio_queries_sent"] = int(by_source["radio_query"])
		# Receive matching chapterhouse or field operative bulletin
		var bul: Dictionary = RADIO_BULLETINS[(day * 7 + hi) % RADIO_BULLETINS.size()]
		for b_v: Variant in RADIO_BULLETINS:
			if str((b_v as Dictionary)["region"]) == target_reg:
				bul = b_v
				break
		_record_news(day, hi, str(bul["source"]), str(bul["region"]), str(bul["region"]), "normal", str(bul["text"]))

	# 2. Advance global expedition lifecycle & emit operative field reports
	var active_n := 0
	var completed_n := 0
	for exp_v: Variant in expeditions:
		var exp: Dictionary = exp_v
		var st := str(exp["status"])
		if st == "completed":
			completed_n += 1
			continue
		exp["phase_h"] = int(exp["phase_h"]) + 1
		var ph := int(exp["phase_h"])
		if st == "planning" and ph >= 2:
			exp["status"] = "outfitting"
			exp["phase_h"] = 0
		elif st == "outfitting" and ph >= 2:
			exp["status"] = "deployed"
			exp["phase_h"] = 0
			_record_news(day, hi, "operative", str(exp["id"]), str(exp["region"]), "high",
				"Expedition %s deployed to %s (%s)." % [str(exp["id"]), str(exp["region_name"]), str(exp["objective"])])
		elif st == "deployed" and ph >= 4:
			exp["status"] = "returning"
			exp["phase_h"] = 0
			_record_news(day, hi, "operative", str(exp["id"]), str(exp["region"]), "high",
				"Field report from %s in %s: survey complete, returning with sealed records." % [str(exp["id"]), str(exp["region_name"])])
		elif st == "returning" and ph >= 2:
			exp["status"] = "completed"
			exp["phase_h"] = 0
			completed_n += 1
			continue
		active_n += 1

	# Always keep 2-3 expeditions planned/deployed across Krator
	if active_n < 3:
		var next_reg := str(WORLD_REGIONS[(_exp_seq) % WORLD_REGIONS.size()]["id"])
		_plan_expedition(next_reg, day, hi, "planning")
		active_n += 1

	metrics["expeditions_active"] = active_n
	metrics["expeditions_completed"] = completed_n
	_refresh_map_pins()


func _refresh_map_pins() -> void:
	var status_by_reg := {}
	for exp_v: Variant in expeditions:
		var exp: Dictionary = exp_v
		if str(exp["status"]) != "completed":
			status_by_reg[str(exp["region"])] = str(exp["status"])
	for reg_id: String in _pin_mats.keys():
		var sm := _pin_mats[reg_id] as StandardMaterial3D
		if sm == null:
			continue
		var st := str(status_by_reg.get(reg_id, "idle"))
		if st == "deployed":
			sm.albedo_color = Color(0.25, 0.90, 1.0)
			sm.emission = Color(0.18, 0.85, 1.0)
			sm.emission_energy_multiplier = 3.2
		elif st == "planning" or st == "outfitting":
			sm.albedo_color = Color(1.0, 0.78, 0.25)
			sm.emission = Color(1.0, 0.72, 0.18)
			sm.emission_energy_multiplier = 2.6
		elif st == "returning":
			sm.albedo_color = Color(0.30, 0.95, 0.45)
			sm.emission = Color(0.22, 0.90, 0.38)
			sm.emission_energy_multiplier = 2.8
		else:
			sm.albedo_color = Color(0.75, 0.45, 0.20)
			sm.emission = Color(0.65, 0.32, 0.12)
			sm.emission_energy_multiplier = 0.8


func get_ops_report() -> Dictionary:
	return {
		"metrics": metrics.duplicate(true),
		"by_source": by_source.duplicate(true),
		"expeditions": expeditions.slice(maxi(0, expeditions.size() - 8)),
		"recent_news": news_inbox.slice(maxi(0, news_inbox.size() - 10)),
	}


# ---------------------------------------------------------------------------
# World-Space Radio Room (rw.k2.map-room) & Rooftop Copper Aerial (lr.watch)
# ---------------------------------------------------------------------------

func _build_radio_room() -> int:
	var n := 0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.28, 0.14, 0.09); wood.roughness = 0.55
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.76, 0.58, 0.24); brass.metallic = 0.85; brass.roughness = 0.26
	var copper := StandardMaterial3D.new()
	copper.albedo_color = Color(0.72, 0.36, 0.18); copper.metallic = 0.88; copper.roughness = 0.28
	var bakelite := StandardMaterial3D.new()
	bakelite.albedo_color = Color(0.12, 0.11, 0.10); bakelite.roughness = 0.38
	var map_mat := StandardMaterial3D.new()
	map_mat.albedo_color = Color(0.74, 0.66, 0.50); map_mat.roughness = 0.78
	map_mat.emission_enabled = true; map_mat.emission = Color(0.28, 0.22, 0.14); map_mat.emission_energy_multiplier = 0.45

	# 1. Grand Illuminated Krator World-Map Table in center of rw.k2.map-room
	var tbl := Node3D.new()
	tbl.name = "KratorWorldMapTable"
	tbl.position = MAP_TABLE_POS
	var base := MeshInstance3D.new()
	var bmesh := BoxMesh.new(); bmesh.size = Vector3(4.8, 0.92, 2.8)
	base.mesh = bmesh; base.material_override = wood; base.position.y = 0.46; base.layers = 3
	tbl.add_child(base)
	var slab := MeshInstance3D.new()
	var smesh := BoxMesh.new(); smesh.size = Vector3(4.5, 0.08, 2.5)
	slab.mesh = smesh; slab.material_override = map_mat; slab.position.y = 0.96; slab.layers = 3
	tbl.add_child(slab)
	# Brass compass ring & 8 live expedition pins on the map table
	var ring := MeshInstance3D.new()
	var rmesh := TorusMesh.new(); rmesh.inner_radius = 0.95; rmesh.outer_radius = 1.02
	ring.mesh = rmesh; ring.material_override = brass; ring.position.y = 1.02; ring.layers = 3
	tbl.add_child(ring)
	for reg_v: Variant in WORLD_REGIONS:
		var reg: Dictionary = reg_v
		var p2: Vector2 = reg["pin"]
		var pmat := StandardMaterial3D.new()
		pmat.emission_enabled = true
		_pin_mats[str(reg["id"])] = pmat
		var pin := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = 0.06; cm.bottom_radius = 0.02; cm.height = 0.24; cm.radial_segments = 10
		pin.mesh = cm; pin.material_override = pmat; pin.position = Vector3(p2.x, 1.12, p2.y); pin.layers = 3
		tbl.add_child(pin)
	root.add_child(tbl)
	n += 1

	# 2. 4 Shortwave Radio / Spark-Gap Transceiver Consoles along the east wall (x = 81.2)
	for i in range(4):
		var zc := 115.0 + float(i) * 6.0
		var con := Node3D.new()
		con.name = "RadioConsole_%d" % i
		con.position = Vector3(81.2, ROOM_FLOOR_Y, zc)
		var desk := MeshInstance3D.new()
		var dmesh := BoxMesh.new(); dmesh.size = Vector3(1.2, 0.85, 2.4)
		desk.mesh = dmesh; desk.material_override = wood; desk.position.y = 0.425; desk.layers = 3
		con.add_child(desk)
		var cab := MeshInstance3D.new()
		var cmesh := BoxMesh.new(); cmesh.size = Vector3(0.65, 0.95, 2.0)
		cab.mesh = cmesh; cab.material_override = bakelite; cab.position = Vector3(0.22, 1.32, 0.0); cab.layers = 3
		con.add_child(cab)
		# Copper induction coil & brass tuning dials
		var coil := MeshInstance3D.new()
		var coil_m := CylinderMesh.new(); coil_m.top_radius = 0.14; coil_m.bottom_radius = 0.14; coil_m.height = 0.42
		coil.mesh = coil_m; coil.material_override = copper; coil.position = Vector3(0.18, 1.98, -0.55); coil.layers = 3
		con.add_child(coil)
		var tube_mat := StandardMaterial3D.new()
		tube_mat.albedo_color = Color(0.35, 0.92, 1.0) if i % 2 == 0 else Color(1.0, 0.72, 0.22)
		tube_mat.emission_enabled = true
		tube_mat.emission = tube_mat.albedo_color
		tube_mat.emission_energy_multiplier = 2.4
		_signal_mats.append(tube_mat)
		var tube := MeshInstance3D.new()
		var tmesh := SphereMesh.new(); tmesh.radius = 0.09; tmesh.height = 0.18
		tube.mesh = tmesh; tube.material_override = tube_mat; tube.position = Vector3(-0.12, 1.48, 0.35); tube.layers = 3
		con.add_child(tube)
		root.add_child(con)
		n += 1

	# 3. 3 Operative Cipher & News-Triage Desks along the west wall (x = 63.4)
	for i in range(3):
		var zc := 117.5 + float(i) * 7.0
		var cdesk := Node3D.new()
		cdesk.name = "CipherDesk_%d" % i
		cdesk.position = Vector3(63.4, ROOM_FLOOR_Y, zc)
		var body := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(1.1, 0.82, 2.2)
		body.mesh = bm; body.material_override = wood; body.position.y = 0.41; body.layers = 3
		cdesk.add_child(body)
		var tube_b := MeshInstance3D.new()
		var tm := CylinderMesh.new(); tm.top_radius = 0.07; tm.bottom_radius = 0.07; tm.height = 0.48
		tube_b.mesh = tm; tube_b.material_override = brass; tube_b.position = Vector3(0.25, 1.06, -0.5); tube_b.layers = 3
		cdesk.add_child(tube_b)
		root.add_child(cdesk)
		n += 1

	# 4. Rooftop Copper Cage Radio Aerial Mast rising above lr.watch
	var mast := Node3D.new()
	mast.name = "RadioAerialMast"
	mast.position = MAST_POS
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new(); pm.top_radius = 0.08; pm.bottom_radius = 0.18; pm.height = 11.5
	pole.mesh = pm; pole.material_override = copper; pole.position.y = 5.75; pole.layers = 3
	mast.add_child(pole)
	for yh in [6.5, 9.5]:
		var arm := MeshInstance3D.new()
		var am := CylinderMesh.new(); am.top_radius = 0.05; am.bottom_radius = 0.05; am.height = 4.6
		arm.mesh = am; arm.material_override = brass; arm.position.y = yh; arm.rotation.z = PI * 0.5; arm.layers = 3
		mast.add_child(arm)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.55, 0.15); bmat.emission_enabled = true; bmat.emission = Color(1.0, 0.48, 0.12); bmat.emission_energy_multiplier = 3.5
	_signal_mats.append(bmat)
	var beacon := MeshInstance3D.new()
	var bsp := SphereMesh.new(); bsp.radius = 0.22; bsp.height = 0.44
	beacon.mesh = bsp; beacon.material_override = bmat; beacon.position.y = 11.65; beacon.layers = 3
	mast.add_child(beacon)
	root.add_child(mast)
	n += 1

	return n
