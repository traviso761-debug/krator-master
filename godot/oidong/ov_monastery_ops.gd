extends Node3D
## Longsong Monastery Radio Room, Global Operations Wing & Shingkha Geomancers' Lodge
## Grounded in LORE.md §6.15, BLUEPRINT.md, and ROOMS.md:
##   - Radio Room & Operations Hall in rw.k2.map-room (100% navmesh-reachable):
##       * Illuminated Krator World-Map Table with 12 live glowing theater pins
##       * 4 Brass & Bakelite Shortwave Radio / Spark-Gap Transceiver Consoles (generator-powered)
##       * 3 Operative Cipher & Hall-of-Testimony Triage Desks
##   - Rooftop Copper Cage Radio Aerial Mast on Eastern Watch (lr.watch) + Lizardmen spacetime-anomaly meter
##     (the needle, the chime, the slow pendulum from ROOMS.md)
##   - Yuni Geomancers' Lodge placed OUTSIDE the monastery walls in Shingkha (closest hamlet, world (96, y, 896))
##   - Canonical Order Epistemology: every news & intel record tagged SEEN | SAID | INFERRED
##   - Active Contact with Xanadu Prismatic Orders & Qiblai's 8 Orders (governing seat + revenue share)
##   - Curated Information Trading with visiting delegates (booked into ov_monastery_econ.gd closed ledger)
##   - Global Expedition Planning & Outfitting across the whole game world (booked into closed ledger).

const KTexWire := preload("res://krator/ktex_wire.gd")
const ROOM_ID := "rw.k2.map-room"
const ROOM_FLOOR_Y := 49.0
const MAP_TABLE_POS := Vector3(72.0, 49.0, 124.5)
const MAST_POS := Vector3(96.0, 73.2, 118.0)
const SHINGKHA_WORLD_XZ := Vector2(96.0, 896.0) # closest hamlet to Longsong (901 m, outside monastery walls)
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const OPS_GLB := "res://data/oidong/longsong_ops_kit.glb"
const MAP_TABLE_GLB := "res://data/oidong/longsong_krator_map_table.glb"
const LODGE_GLB := "res://data/oidong/shingkha_geomancers_lodge.glb"
const CONSOLE_YAW := 0.0         # consoles on the east wall face west, into the room (the kit's dials are on its -x side)
const CIPHER_YAW := 0.0          # cipher desks on the west wall face east
const KIT_MAST_POS := Vector3(80.0, 49.0, 124.0)   # over the Radio Room: dropped onto its roof from 70 m up (the feed runs straight down)
const METER_POS := Vector3(76.0, 49.0, 136.5)      # the Lizardmen anomaly meter at the room's north end, facing the table

const WORLD_REGIONS := [
	{"id": "keepwell", "name": "Keepwell at Talia (Operational Command)", "pin": Vector2(-0.8, 0.2), "chapterhouse": "Keepwell Command"},
	{"id": "yuni", "name": "Yuni (The Ear & Grand Vault)", "pin": Vector2(0.1, 0.7), "chapterhouse": "Yuni Ear & Geomancers"},
	{"id": "qiblai", "name": "Qiblai (Eight Orders Council)", "pin": Vector2(-0.4, -0.5), "chapterhouse": "Qiblai Eighth-Order Seat"},
	{"id": "xanadu", "name": "Xanadu Sultanate & Prismatic Orders", "pin": Vector2(-0.9, -0.7), "chapterhouse": "Xanadu Prismatic Liaison"},
	{"id": "white_gills", "name": "White Gills Hermitage (Catch Crossing)", "pin": Vector2(0.5, 0.5), "chapterhouse": "White Gills Hermitage"},
	{"id": "singing_gjar", "name": "Singing Gjar Outpost (High Rift)", "pin": Vector2(0.4, -0.3), "chapterhouse": "Singing Gjar Watch"},
	{"id": "skywatch", "name": "Skywatch Observatory & Jimjam", "pin": Vector2(-1.5, -0.6), "chapterhouse": "Skywatch Priory"},
	{"id": "esper", "name": "Esper & the Catch-Bowl", "pin": Vector2(0.9, 0.6), "chapterhouse": "Esper Listening Post"},
	{"id": "strongbow", "name": "Strongbow Cliff Arcology", "pin": Vector2(-0.2, -0.2), "chapterhouse": "Strongbow Scarp Watch"},
	{"id": "ys", "name": "Ys & the Hykkousoi League", "pin": Vector2(-1.6, 0.5), "chapterhouse": "Ys Chapterhouse"},
	{"id": "dalab", "name": "Dalab & Iziz Corridor", "pin": Vector2(1.4, -0.2), "chapterhouse": "Dalab Chapterhouse"},
	{"id": "rift_lizardmen", "name": "Lizardmen Rift & The Pile", "pin": Vector2(1.5, 0.8), "chapterhouse": "Eastern Watch Telemetry"},
]

const RADIO_BULLETINS := [
	{"region": "keepwell", "source": "chapterhouse", "evidence": "SEEN",
		"text": "Keepwell operational command confirms three veteran operatives rotating north to Longsong for School of Forms."},
	{"region": "yuni", "source": "chapterhouse", "evidence": "SEEN",
		"text": "Yuni Ear telemetry logged faint orbital carrier; Grand Vault geothermal output dipped 1.4% this week."},
	{"region": "qiblai", "source": "chapterhouse", "evidence": "SEEN",
		"text": "Qiblai Prismarchy (8 Orders Council) voted on river customs; Saffron Historians' seat secured its eighth share of income."},
	{"region": "xanadu", "source": "chapterhouse", "evidence": "SAID",
		"text": "Order of Viridian Thought & Order of the Flashing Eye relayed Rift scout notes and requested Chronicle folios."},
	{"region": "white_gills", "source": "chapterhouse", "evidence": "SAID",
		"text": "White Gills Hermitage reports caravans sighted pairs of silent white walkers emerging from the Stalker Peaks."},
	{"region": "esper", "source": "operative", "evidence": "INFERRED",
		"text": "Operations analysts infer Stalker raids on the Catch crossing originate from an unmapped Ancient facility in the peaks."},
	{"region": "singing_gjar", "source": "chapterhouse", "evidence": "SEEN",
		"text": "Singing Gjar Outpost recorded harmonic pitch shift in crystal fissures following High Rift katabatic gust."},
	{"region": "dalab", "source": "chapterhouse", "evidence": "SAID",
		"text": "Dalab Chapterhouse reports Genepriests remain cordial but guarded regarding Eternal State border rumours."},
	{"region": "ys", "source": "chapterhouse", "evidence": "SAID",
		"text": "Ys Chapterhouse reports Archon Jathrocles reinforcing Ring Sea triremes against Vothic coastal pressure."},
	{"region": "rift_lizardmen", "source": "operative", "evidence": "INFERRED",
		"text": "Eastern Watch needle and slow pendulum show minor spacetime drag toward the Lizardmen country."},
	{"region": "skywatch", "source": "chapterhouse", "evidence": "SEEN",
		"text": "Skywatch Priory confirms clear meridian transit; Jimjam almanac chronologies synced with Hall of Hours."},
	{"region": "strongbow", "source": "operative", "evidence": "SEEN",
		"text": "Operative dispatch from Strongbow: cliff-scarp elevator counterweight inspected; Xanadu road clear."},
]

const DELEGATES := [
	{"id": "xanadu_prismatic", "name": "Xanadu Prismatic Orders Delegate", "silver": 140.0, "goods": {"pine_ink": 6.0, "incense": 5.0}},
	{"id": "qiblai_council", "name": "Qiblai Eight-Orders Envoy", "silver": 165.0, "goods": {"tea_bricks": 6.0}},
	{"id": "yuni_geomancers", "name": "Yuni Geomancers Delegation (Shingkha Lodge)", "silver": 110.0, "goods": {"lamp_oil": 8.0, "relic_seals": 1.0}},
	{"id": "rare_devisers", "name": "Rare Devisers Artifact & Reagent Liaison (Theodiga)", "silver": 150.0, "goods": {"reagents": 8.0}},
	{"id": "skywatch_priory", "name": "Skywatch & Jimjam Almanac Envoy", "silver": 130.0, "goods": {"bark_paper": 8.0}},
]

const EXPEDITION_OBJECTIVES := [
	"Survey pre-Cataclysm archive vault & classify findings (SEEN/INFERRED)",
	"Escort chronometer calibration team & establish shortwave relay cipher",
	"Investigate spacetime drift & collect sealed specimens for the Vault",
	"Deliver Printing House Chronicle crates & audit chapterhouse registers",
]

var monastery: RefCounted = null
var econ: Node3D = null
var root: Node3D = null
var geomancer_lodge: Node3D = null
var _pin_mats := {}
var _signal_mats: Array = []
var _last_hour := -1
var _t := 0.0
var _exp_seq := 0

var news_inbox: Array = []
var by_source := {"caravan": 0, "chapterhouse": 0, "operative": 0, "radio_query": 0}
var by_evidence := {"SEEN": 0, "SAID": 0, "INFERRED": 0}
var seeking_targets: Array = ["keepwell", "yuni", "qiblai", "xanadu", "white_gills", "esper", "rift_lizardmen", "ys", "dalab", "skywatch"]
var expeditions: Array = []
var qiblai_council_votes: Array = []
var lizardmen_anomaly_index := 0.14
var vault_breach_alert := false

var metrics := {
	"loaded": false,
	"room_id": ROOM_ID,
	"geomancer_hamlet": "shingkha",
	"geomancer_lodge_outside_walls": false,
	"world_fixtures": 0,
	"news_total": 0,
	"caravan_news": 0,
	"chapterhouse_news": 0,
	"operative_news": 0,
	"evidence_seen": 0,
	"evidence_said": 0,
	"evidence_inferred": 0,
	"radio_queries_sent": 0,
	"qiblai_votes_cast": 0,
	"prismatic_contacts": 0,
	"info_trades_brokered": 0,
	"expeditions_planned": 0,
	"expeditions_active": 0,
	"expeditions_completed": 0,
	"lizardmen_anomaly": 0.14,
}


func setup(p_monastery: RefCounted, p_econ: Node3D = null, p_world_root: Node3D = null, p_height_fn: Callable = Callable(), start_day: int = 0, start_hour: float = 13.0) -> bool:
	monastery = p_monastery
	econ = p_econ
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryOperationsWing"
	(monastery.get("node") as Node3D).add_child(root)

	var fixtures := _build_radio_room()
	if p_world_root != null:
		fixtures += _build_shingkha_geomancer_lodge(p_world_root, p_height_fn)

	metrics["loaded"] = true
	metrics["world_fixtures"] = fixtures

	_plan_expedition("keepwell", start_day, int(start_hour), "deployed")
	_plan_expedition("yuni", start_day, int(start_hour), "planning")
	_refresh_map_pins()
	step(0.0, start_day, start_hour)
	return true


func ingest_caravan_news(sender: String, text: String, region: String = "oidong", priority: String = "normal") -> void:
	_record_news(0, maxi(0, _last_hour), "caravan", sender, region, "SAID", priority, text)


func ingest_qiblai_remittance(silver: float) -> void:
	var vote := "Qiblai 8-Orders Council: Historians' seat voted for river-customs stability; received %.0f silver share." % silver
	qiblai_council_votes.append(vote)
	metrics["qiblai_votes_cast"] = qiblai_council_votes.size()
	_record_news(0, maxi(0, _last_hour), "chapterhouse", "qiblai", "qiblai", "SEEN", "normal", vote)


func notify_procrastinator_breach(intact: bool) -> void:
	vault_breach_alert = not intact
	var msg := "BREACH ALERT: Procrastinator halted — temporal freeze failed on seals LS-001..LS-007; alerting Keepwell & Yuni!" if not intact else "ALL CLEAR: Procrastinator restored — temporal freeze re-established on all seals."
	_record_news(0, maxi(0, _last_hour), "operative", "vault_watch", "longsong_vault", "SEEN", "critical" if not intact else "high", msg)
	_refresh_map_pins()


func _record_news(day: int, hour_i: int, source: String, sender: String, region: String, evidence: String, priority: String, text: String) -> void:
	var ev := evidence if evidence in ["SEEN", "SAID", "INFERRED"] else "SAID"
	news_inbox.append({
		"day": day, "hour": hour_i, "source": source, "sender": sender,
		"region": region, "evidence": ev, "priority": priority, "text": text,
	})
	if news_inbox.size() > 160:
		news_inbox.pop_front()
	by_source[source] = int(by_source.get(source, 0)) + 1
	by_evidence[ev] = int(by_evidence.get(ev, 0)) + 1
	metrics["news_total"] = int(metrics["news_total"]) + 1
	metrics["caravan_news"] = int(by_source["caravan"])
	metrics["chapterhouse_news"] = int(by_source["chapterhouse"])
	metrics["operative_news"] = int(by_source["operative"])
	metrics["evidence_seen"] = int(by_evidence["SEEN"])
	metrics["evidence_said"] = int(by_evidence["SAID"])
	metrics["evidence_inferred"] = int(by_evidence["INFERRED"])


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

	# Pulse radio console vacuum tubes & rooftop aerial beacon (faster red pulse on Vault breach!)
	for i in range(_signal_mats.size()):
		var sm := _signal_mats[i] as StandardMaterial3D
		if sm != null:
			var spd := 8.5 if vault_breach_alert else (2.6 + float(i) * 0.7)
			var wave := 0.55 + 0.45 * sin(_t * spd + float(i) * 1.4)
			sm.emission_energy_multiplier = (2.5 if vault_breach_alert else 1.2) + 2.4 * wave

	var hi := int(floor(fposmod(hour, 24.0)))
	if hi == _last_hour:
		return
	_last_hour = hi

	# 1. Eastern Watch (lr.watch) Lizardmen spacetime-anomaly meter
	lizardmen_anomaly_index = clampf(0.12 + 0.10 * sin(float(day * 24 + hi) * 0.35) + (0.65 if vault_breach_alert else 0.0), 0.02, 1.0)
	metrics["lizardmen_anomaly"] = snappedf(lizardmen_anomaly_index, 0.001)

	# 2. Active news-seeking via shortwave radio polling every 2 hours
	if hi % 2 == 0:
		var target_reg := str(seeking_targets[(day * 12 + hi / 2) % seeking_targets.size()])
		by_source["radio_query"] = int(by_source["radio_query"]) + 1
		metrics["radio_queries_sent"] = int(by_source["radio_query"])
		var bul: Dictionary = RADIO_BULLETINS[(day * 7 + hi) % RADIO_BULLETINS.size()]
		for b_v: Variant in RADIO_BULLETINS:
			if str((b_v as Dictionary)["region"]) == target_reg:
				bul = b_v
				break
		if str(bul["region"]) == "xanadu":
			metrics["prismatic_contacts"] = int(metrics["prismatic_contacts"]) + 1
		_record_news(day, hi, str(bul["source"]), str(bul["region"]), str(bul["region"]), str(bul["evidence"]), "normal", str(bul["text"]))

	# 3. Curated Information Trading with visiting delegates (every 6 hours during daytime)
	if hi in [10, 16] and econ != null and econ.has_method("trade_information_with_delegate") and not news_inbox.is_empty():
		var dlg: Dictionary = DELEGATES[(day * 2 + (0 if hi == 10 else 1)) % DELEGATES.size()]
		var latest: Dictionary = news_inbox[news_inbox.size() - 1]
		econ.call("trade_information_with_delegate", str(dlg["id"]), str(latest["text"]), float(dlg["silver"]), dlg["goods"] as Dictionary)
		metrics["info_trades_brokered"] = int(metrics["info_trades_brokered"]) + 1
		if str(dlg["id"]) == "xanadu_prismatic":
			metrics["prismatic_contacts"] = int(metrics["prismatic_contacts"]) + 1

	# 4. Advance global expedition lifecycle & outfit via closed-ledger econ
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
			if econ != null and econ.has_method("outfit_expedition"):
				econ.call("outfit_expedition", str(exp["id"]))
		elif st == "outfitting" and ph >= 2:
			exp["status"] = "deployed"
			exp["phase_h"] = 0
			_record_news(day, hi, "operative", str(exp["id"]), str(exp["region"]), "SEEN", "high",
				"Expedition %s deployed to %s (%s)." % [str(exp["id"]), str(exp["region_name"]), str(exp["objective"])])
		elif st == "deployed" and ph >= 4:
			exp["status"] = "returning"
			exp["phase_h"] = 0
			_record_news(day, hi, "operative", str(exp["id"]), str(exp["region"]), "SEEN", "high",
				"Hall of Testimony debrief queued for %s returning from %s with sealed records." % [str(exp["id"]), str(exp["region_name"])])
		elif st == "returning" and ph >= 2:
			exp["status"] = "completed"
			exp["phase_h"] = 0
			completed_n += 1
			continue
		active_n += 1

	if active_n < 3:
		var next_reg := str(WORLD_REGIONS[_exp_seq % WORLD_REGIONS.size()]["id"])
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
		if vault_breach_alert:
			sm.albedo_color = Color(1.0, 0.18, 0.14)
			sm.emission = Color(1.0, 0.12, 0.10)
			sm.emission_energy_multiplier = 4.0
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
		"by_evidence": by_evidence.duplicate(true),
		"lizardmen_anomaly": lizardmen_anomaly_index,
		"vault_breach_alert": vault_breach_alert,
		"expeditions": expeditions.slice(maxi(0, expeditions.size() - 8)),
		"recent_news": news_inbox.slice(maxi(0, news_inbox.size() - 10)),
	}


# ---------------------------------------------------------------------------
# World-Space Radio Room (rw.k2.map-room), Eastern Watch Mast (lr.watch),
# and Shingkha Hamlet Yuni Geomancers' Lodge (outside monastery walls)
# ---------------------------------------------------------------------------

## the Radio Room furnished from the delivered kits (longsong_krator_map_table.glb, longsong_ops_kit.glb):
## the world-map table with its live region pins, four radio consoles on the east wall, three cipher desks on the west,
## and the copper-cage aerial mast with the Lizardmen anomaly meter on the Eastern Watch roof. 0 if the kits are missing.
func _build_radio_room_kit() -> int:
	if not KitPiece.has_root(MAP_TABLE_GLB, "KratorWorldMapTable") or not KitPiece.has_root(OPS_GLB, "RadioConsole"):
		return 0
	var n := 0
	var tbl := KitPiece.place(root, MAP_TABLE_GLB, "KratorWorldMapTable", MAP_TABLE_POS, 0.0, true)
	if tbl != null:
		n += 1
		# each region's pin glows by its expedition state (_refresh_map_pins): an own emissive copy per pin
		for reg_v: Variant in WORLD_REGIONS:
			var rid := str((reg_v as Dictionary)["id"])
			var pin := tbl.find_child("Pin_" + rid, true, false) as MeshInstance3D
			if pin == null or pin.mesh == null:
				continue
			var base_m := pin.mesh.surface_get_material(0) as StandardMaterial3D
			var pm := (base_m.duplicate() as StandardMaterial3D) if base_m != null else StandardMaterial3D.new()
			pm.emission_enabled = true
			pin.material_override = pm
			_pin_mats[rid] = pm
	for i in range(4):
		var con := KitPiece.place(root, OPS_GLB, "RadioConsole", Vector3(81.2, ROOM_FLOOR_Y, 115.0 + float(i) * 6.0), CONSOLE_YAW, true)
		if con == null:
			continue
		con.name = "RadioConsole_%d" % i
		n += 1
		var tube := con.find_child("SignalVacuumTube", true, false) as MeshInstance3D
		if tube != null and tube.mesh != null:
			var tm := (tube.mesh.surface_get_material(0) as StandardMaterial3D)
			var tc := (tm.duplicate() as StandardMaterial3D) if tm != null else StandardMaterial3D.new()
			tc.emission_enabled = true
			tc.emission = Color(0.35, 0.92, 1.0) if i % 2 == 0 else Color(1.0, 0.72, 0.22)
			tube.material_override = tc
			_signal_mats.append(tc)
	for i in range(3):
		var cd := KitPiece.place(root, OPS_GLB, "CipherTriageDesk", Vector3(63.4, ROOM_FLOOR_Y, 117.5 + float(i) * 7.0), CIPHER_YAW, true)
		if cd != null:
			cd.name = "CipherDesk_%d" % i
			n += 1
	var mast := KitPiece.place(root, OPS_GLB, "RadioAerialMast", KIT_MAST_POS, 0.0, false, true, 70.0)
	if mast != null:
		n += 1
		var bulb := mast.find_child("AerialBeaconBulb", true, false) as MeshInstance3D
		if bulb != null and bulb.mesh != null:
			var bm := bulb.mesh.surface_get_material(0) as StandardMaterial3D
			var bc := (bm.duplicate() as StandardMaterial3D) if bm != null else StandardMaterial3D.new()
			bc.emission_enabled = true
			bc.emission = Color(1.0, 0.48, 0.12)
			bulb.material_override = bc
			_signal_mats.append(bc)
	if KitPiece.place(root, OPS_GLB, "LizardmenAnomalyMeter", METER_POS, PI, true) != null:
		n += 1
	metrics["radio_room_kit"] = true
	return n


func _build_radio_room() -> int:
	var kit_n := _build_radio_room_kit()
	if kit_n > 0:
		return kit_n
	var n := 0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.28, 0.14, 0.09); wood.roughness = 0.55
	KTexWire.dress(wood, "wood.timber", 1.4)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.76, 0.58, 0.24); brass.metallic = 0.85; brass.roughness = 0.26
	KTexWire.dress(brass, "metal.brass.burnished", 0.6)
	var copper := StandardMaterial3D.new()
	copper.albedo_color = Color(0.72, 0.36, 0.18); copper.metallic = 0.88; copper.roughness = 0.28
	KTexWire.dress(copper, "metal.copper.mantra", 0.8)
	var bakelite := StandardMaterial3D.new()
	bakelite.albedo_color = Color(0.12, 0.11, 0.10); bakelite.roughness = 0.38
	var map_mat := StandardMaterial3D.new()
	map_mat.albedo_color = Color(0.74, 0.66, 0.50); map_mat.roughness = 0.78
	map_mat.emission_enabled = true; map_mat.emission = Color(0.28, 0.22, 0.14); map_mat.emission_energy_multiplier = 0.45

	# 1. Illuminated Krator World-Map Table in rw.k2.map-room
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
		var cm := CylinderMesh.new(); cm.top_radius = 0.055; cm.bottom_radius = 0.02; cm.height = 0.24; cm.radial_segments = 10
		pin.mesh = cm; pin.material_override = pmat; pin.position = Vector3(p2.x, 1.12, p2.y); pin.layers = 3
		tbl.add_child(pin)
	root.add_child(tbl)
	n += 1

	# 2. 4 Shortwave Radio / Spark-Gap Transceiver Consoles along east wall (x = 81.2)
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
		var coil := MeshInstance3D.new()
		var coil_m := CylinderMesh.new(); coil_m.top_radius = 0.14; coil_m.bottom_radius = 0.14; coil_m.height = 0.42
		coil.mesh = coil_m; coil.material_override = copper; coil.position = Vector3(0.18, 1.98, -0.55); coil.layers = 3
		con.add_child(coil)
		var tube_mat := StandardMaterial3D.new()
		tube_mat.albedo_color = Color(0.35, 0.92, 1.0) if i % 2 == 0 else Color(1.0, 0.72, 0.22)
		tube_mat.emission_enabled = true; tube_mat.emission = tube_mat.albedo_color; tube_mat.emission_energy_multiplier = 2.4
		_signal_mats.append(tube_mat)
		var tube := MeshInstance3D.new()
		var tmesh := SphereMesh.new(); tmesh.radius = 0.09; tmesh.height = 0.18
		tube.mesh = tmesh; tube.material_override = tube_mat; tube.position = Vector3(-0.12, 1.48, 0.35); tube.layers = 3
		con.add_child(tube)
		root.add_child(con)
		n += 1

	# 3. 3 Operative Cipher & Hall-of-Testimony Triage Desks along west wall (x = 63.4)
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

	# 4. Rooftop Copper Cage Radio Aerial Mast rising above Eastern Watch (lr.watch)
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


## Yuni Geomancers' Lodge placed OUTSIDE the monastery walls in Shingkha (closest hamlet, 901 m away)
func _build_shingkha_geomancer_lodge(world_root: Node3D, height_fn: Callable) -> int:
	var wy := 2092.0
	if height_fn.is_valid():
		wy = float(height_fn.call(SHINGKHA_WORLD_XZ.x, SHINGKHA_WORLD_XZ.y))
	var lodge := Node3D.new()
	lodge.name = "ShingkhaGeomancersLodge"
	lodge.position = Vector3(SHINGKHA_WORLD_XZ.x, wy, SHINGKHA_WORLD_XZ.y)
	lodge.set_meta("faction", "yuni_geomancers")
	lodge.set_meta("hamlet", "shingkha")
	lodge.set_meta("outside_monastery_walls", true)

	# the delivered lodge (shingkha_geomancers_lodge.glb: ochre hall, Yuni-blue frieze, astrolabe finial) where the kit is in
	# the checkout; the boxes below only when it is not
	var kit_lodge := KitPiece.piece(LODGE_GLB, "ShingkhaGeomancersLodge")
	if kit_lodge != null:
		lodge.add_child(kit_lodge)
		world_root.add_child(lodge)
		geomancer_lodge = lodge
		metrics["geomancer_lodge_kit"] = true
		metrics["geomancer_lodge_outside_walls"] = float(monastery.call("inside", SHINGKHA_WORLD_XZ.x, SHINGKHA_WORLD_XZ.y)) < 0.0
		return 1

	# Yuni-style ochre plinth + blue mosaic frieze + brass geomantic astrolabe finial (0 English text)
	var ochre := StandardMaterial3D.new()
	ochre.albedo_color = Color(0.66, 0.48, 0.30); ochre.roughness = 0.85
	KTexWire.dress(ochre, "plaster.ochre", 1.6)
	var yuni_blue := StandardMaterial3D.new()
	yuni_blue.albedo_color = Color(0.14, 0.34, 0.68); yuni_blue.roughness = 0.45
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.78, 0.60, 0.24); brass.metallic = 0.85; brass.roughness = 0.28
	KTexWire.dress(brass, "metal.brass.burnished", 0.6)

	var hall := MeshInstance3D.new()
	var hb := BoxMesh.new(); hb.size = Vector3(11.0, 5.2, 8.5)
	hall.mesh = hb; hall.material_override = ochre; hall.position.y = 2.6
	lodge.add_child(hall)
	var band := MeshInstance3D.new()
	var bb := BoxMesh.new(); bb.size = Vector3(11.2, 0.55, 8.7)
	band.mesh = bb; band.material_override = yuni_blue; band.position.y = 4.95
	lodge.add_child(band)
	var dome := MeshInstance3D.new()
	var ds := SphereMesh.new(); ds.radius = 2.4; ds.height = 2.6
	dome.mesh = ds; dome.material_override = ochre; dome.position.y = 5.4
	lodge.add_child(dome)
	var ring := MeshInstance3D.new()
	var tr := TorusMesh.new(); tr.inner_radius = 0.85; tr.outer_radius = 0.95
	ring.mesh = tr; ring.material_override = brass; ring.position.y = 7.4; ring.rotation.x = 0.4
	lodge.add_child(ring)

	world_root.add_child(lodge)
	geomancer_lodge = lodge
	var inside_mon := float(monastery.call("inside", SHINGKHA_WORLD_XZ.x, SHINGKHA_WORLD_XZ.y))
	metrics["geomancer_lodge_outside_walls"] = inside_mon < 0.0
	return 1
