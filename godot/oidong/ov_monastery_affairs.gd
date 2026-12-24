extends Node3D
## Longsong Order Internal Affairs, Worship, Study, Training & Diplomacy (Sim + World Space):
##   1. Worship:    5 daily canonical bells, Assembly Hall congregation, Kora circumambulation,
##                  world-space bronze incense braziers & flickering butter-lamp altar clusters.
##   2. Study:      Scriptorium folio copying, Printing House sutra runs, Hall of Hours chronometer
##                  drift calibration, world-space study benches & stacked sutra crates.
##   3. Training:   Debate Court saffron debate carpets + brass bell stand (paired philosophical debates),
##                  Drill Ground wooden sparring posts & polearm racks (warden martial drills).
##   4. Diplomacy:  Xanadu Sultanate, Oidong Valley & High Rift envoys, Chapterhouse audiences,
##                  sealed dispatches, world-space Diplomatic Reception Pavilion + xanadu_court_palanquin.
##   5. Affairs:    Abbot's Council decrees, 4-hour Vault Keeper watch rotations checking Procrastinator
##                  integrity & seals LS-001..LS-008, Steward treasury audits, penance kora, Chronicle log.
## Zero English text in 3D world space (canonical Order geometry & saffron/crimson/bronze finishes only).

const KTexWire := preload("res://krator/ktex_wire.gd")
const VehiclesLoader := preload("res://krator/vehicles_loader.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const AFFAIRS_GLB := "res://data/oidong/longsong_affairs_kit.glb"
const ECON_GLB := "res://data/oidong/longsong_econ_kit.glb"

const BELL_HOURS := {5: "Dawn Matins", 12: "Midday Offering", 16: "Afternoon Chanting", 19: "Vespers", 23: "Night Watch"}
const DECREES := ["archive_expansion", "granary_reserve", "vault_vigil", "festival_prep", "envoy_hospitality"]
const ENVOYS := [
	{"id": "qiblai_prismarchy", "title": "Qiblai Prismarchy Delegate (Order of Viridian Thought)", "topic": "eighth_order_revenue_and_tea_flush"},
	{"id": "flashing_eye", "title": "Order of the Flashing Eye Liaison", "topic": "rift_lizardmen_scout_reports"},
	{"id": "yuni_geomancers", "title": "Yuni Geomancers (via Shingkha Lodge)", "topic": "vault_inspection_and_ear_telemetry"},
	{"id": "xanadu_sultanate", "title": "Xanadu Sultanate Chancery Envoy", "topic": "singing_gjar_pilgrimage_safe_conduct"},
	{"id": "oidong_headmen", "title": "Oidong Valley Headmen (Shingkha & Serpo)", "topic": "harvest_tithe_and_irrigation"},
]
const PILGRIM_ORIGINS := ["Qiblai Rainbow Temple", "Theodiga", "Erehwon (Azure Dream)", "Viridian Tea Scarp", "Gihon Portage"]
const DEBATE_TOPICS := [
	"On the Unidirectional Flow of the Register",
	"Whether a Slowed Second Holds Weight",
	"On the Preservation of Lost Dynasties",
	"The Ethics of the Sealed Library",
]

var monastery: RefCounted = null
var econ: Node3D = null
var root: Node3D = null
var _lamp_mats: Array = []
var _palanquin_node: Node3D = null
var _last_hour := -1
var _last_watch := -1
var _t := 0.0

var state := {
	"active_bell": "Midday Offering",
	"bells_rung": 0,
	"worship_active": false,
	"study_active": true,
	"debate_active": false,
	"drill_active": false,
	"diplomacy_active": false,
	"council_in_session": false,
	"active_decree": "archive_expansion",
	"active_envoy": ENVOYS[0],
	"active_debate_topic": DEBATE_TOPICS[0],
	"chronometer_drift_ms": 0.4,
	"vault_watch_shift": 0,
	"vault_status": "INTACT",
	"audiences_held": 0,
	"dispatches_sealed": 0,
	"debates_held": 0,
	"drills_held": 0,
	"council_sessions": 0,
	"vault_inspections": 0,
	"xanadu_pilgrims_arrived": 0,
	"xanadu_pilgrim_parties": 0,
	"hostel_pilgrims_current": 6,
	"gjar_bound_pilgrims": 0,
}

var affairs_log: Array = []
var metrics := {
	"loaded": false,
	"world_fixtures": 0,
	"bells_rung": 0,
	"audiences_held": 0,
	"debates_held": 0,
	"drills_held": 0,
	"council_sessions": 0,
	"vault_inspections": 0,
	"xanadu_pilgrims_arrived": 0,
	"xanadu_pilgrim_parties": 0,
	"log_entries": 0,
}


func setup(p_monastery: RefCounted, p_econ: Node3D = null, start_day: int = 0, start_hour: float = 13.0) -> bool:
	monastery = p_monastery
	econ = p_econ
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryAffairs"
	(monastery.get("node") as Node3D).add_child(root)

	var fixtures := 0
	var kit_n := _build_kit_fixtures()
	if kit_n > 0:
		fixtures += kit_n
	else:
		fixtures += _build_worship_fixtures()
		fixtures += _build_study_fixtures()
		fixtures += _build_training_fixtures()
	fixtures += _build_diplomacy_pavilion()

	metrics["loaded"] = true
	metrics["world_fixtures"] = fixtures
	step(0.0, start_day, start_hour)
	return true


func step(dt: float, day: int, hour: float) -> void:
	if not bool(metrics["loaded"]):
		return
	_t += dt
	var hi := int(floor(fposmod(hour, 24.0)))
	var watch := int(hi / 4)

	# Animate butter-lamp & incense brazier glow (stronger during worship bells)
	var boost := 2.8 if bool(state["worship_active"]) else 1.4
	var flicker := boost * (0.9 + 0.14 * sin(_t * 4.3) + 0.06 * cos(_t * 9.1))
	for m_v: Variant in _lamp_mats:
		var sm := m_v as StandardMaterial3D
		if sm != null:
			sm.emission_energy_multiplier = flicker

	if hi == _last_hour and watch == _last_watch:
		return
	_last_hour = hi

	# 1. Worship bells
	state["worship_active"] = BELL_HOURS.has(hi)
	if BELL_HOURS.has(hi):
		var bname := str(BELL_HOURS[hi])
		state["active_bell"] = bname
		state["bells_rung"] = int(state["bells_rung"]) + 1
		metrics["bells_rung"] = int(state["bells_rung"])
		_log(day, hi, "worship", "Bell rung: %s (Assembly Hall & Kora)" % bname)

	# 2. Study & Hall of Hours chronometer calibration
	state["study_active"] = hi >= 7 and hi <= 18
	if hi == 12:
		state["chronometer_drift_ms"] = 0.0
		_log(day, hi, "study", "Hall of Hours chronometer calibrated to solar noon (drift 0.0 ms)")
	else:
		state["chronometer_drift_ms"] = float(state["chronometer_drift_ms"]) + 0.12

	# 3. Training: Debate Court & Drill Ground
	var debate_on := (hi >= 9 and hi <= 11) or (hi >= 14 and hi <= 15)
	state["debate_active"] = debate_on
	if hi == 9 or hi == 14:
		var topic := str(DEBATE_TOPICS[(day + hi) % DEBATE_TOPICS.size()])
		state["active_debate_topic"] = topic
		state["debates_held"] = int(state["debates_held"]) + 1
		metrics["debates_held"] = int(state["debates_held"])
		_log(day, hi, "training", "Debate Court convened: %s" % topic)

	var drill_on := (hi >= 6 and hi <= 7) or (hi >= 15 and hi <= 16)
	state["drill_active"] = drill_on
	if hi == 6 or hi == 15:
		state["drills_held"] = int(state["drills_held"]) + 1
		metrics["drills_held"] = int(state["drills_held"])
		_log(day, hi, "training", "Warden martial & polearm drill on the Drill Ground")

	# 4. Diplomacy: Envoys & Chapterhouse Audiences
	var dip_on := (hi >= 10 and hi <= 13) or (hi >= 15 and hi <= 17)
	state["diplomacy_active"] = dip_on
	var envoy: Dictionary = ENVOYS[posmod(day, ENVOYS.size())]
	state["active_envoy"] = envoy
	if _palanquin_node != null:
		_palanquin_node.visible = dip_on or (hi >= 8 and hi <= 19)
	if hi == 10 or hi == 15:
		state["audiences_held"] = int(state["audiences_held"]) + 1
		state["dispatches_sealed"] = int(state["dispatches_sealed"]) + 1
		metrics["audiences_held"] = int(state["audiences_held"])
		_log(day, hi, "diplomacy", "Audience with %s (%s)" % [str(envoy["title"]), str(envoy["topic"])])

	# 4b. Year-round Xanadu Pilgrims (washing at Mirror of Longsong, walking outer kora, lodging in hostel, continuing to Singing Gjar)
	if hi in [9, 14, 18]:
		var party_sz := 3 + ((day * 5 + hi) % 5)
		var orig := str(PILGRIM_ORIGINS[(day + hi) % PILGRIM_ORIGINS.size()])
		state["xanadu_pilgrims_arrived"] = int(state["xanadu_pilgrims_arrived"]) + party_sz
		state["xanadu_pilgrim_parties"] = int(state["xanadu_pilgrim_parties"]) + 1
		state["hostel_pilgrims_current"] = clampi(int(state["hostel_pilgrims_current"]) + party_sz - 2, 4, 48)
		if hi == 9:
			state["gjar_bound_pilgrims"] = int(state["gjar_bound_pilgrims"]) + maxi(1, party_sz / 2)
		metrics["xanadu_pilgrims_arrived"] = int(state["xanadu_pilgrims_arrived"])
		metrics["xanadu_pilgrim_parties"] = int(state["xanadu_pilgrim_parties"])
		_log(day, hi, "pilgrimage", "%d Xanadu pilgrims from %s washed at the Mirror, walked the outer kora & lodged at the hostel." % [party_sz, orig])

	# 5. Internal Affairs: Abbot's Council & Vault Keeper Watch
	var council_on := (hi == 8 or hi == 17)
	state["council_in_session"] = council_on
	if council_on:
		var dec := str(DECREES[posmod(day + (0 if hi == 8 else 1), DECREES.size())])
		state["active_decree"] = dec
		state["council_sessions"] = int(state["council_sessions"]) + 1
		metrics["council_sessions"] = int(state["council_sessions"])
		var tres := 0.0
		if econ != null and econ.has_method("get_ledger_report"):
			var rep: Dictionary = econ.call("get_ledger_report")
			tres = float(rep.get("treasury", 0.0))
		_log(day, hi, "council", "Abbot's Council decree: %s (treasury %.1f)" % [dec, tres])

	if watch != _last_watch:
		_last_watch = watch
		state["vault_watch_shift"] = watch
		state["vault_inspections"] = int(state["vault_inspections"]) + 1
		metrics["vault_inspections"] = int(state["vault_inspections"])
		var intact := true
		var vault_obj: RefCounted = monastery.get("vault") if monastery != null else null
		if vault_obj != null:
			intact = bool(vault_obj.get("procrastinator_intact"))
		state["vault_status"] = "INTACT" if intact else "BREACH_ALERT"
		_log(day, hi, "vault_watch", "Vault watch %d: Procrastinator %s (seals LS-001..LS-008 inspected)" % [watch, str(state["vault_status"])])


func _log(day: int, hour_i: int, cat: String, text: String) -> void:
	affairs_log.append({"day": day, "hour": hour_i, "category": cat, "text": text})
	if affairs_log.size() > 120:
		affairs_log.pop_front()
	metrics["log_entries"] = affairs_log.size()


func get_affairs_report() -> Dictionary:
	return {"state": state.duplicate(true), "metrics": metrics.duplicate(true), "recent_log": affairs_log.slice(maxi(0, affairs_log.size() - 10))}


# ---------------------------------------------------------------------------
# World-Space Fixtures (canonical Order finishes; 0 English text in 3D)
# ---------------------------------------------------------------------------

## the Order's fixtures from the delivered kits (longsong_affairs_kit.glb, longsong_econ_kit.glb), at the old fixtures' spots:
## braziers and tiered butter lamps at the Assembly Hall porch and the Great Gate shrine, the canonical bell by the porch,
## folio benches outside the Printing House and on the White Palace study terrace, saffron debate carpets and the debate
## bell in the Debate Court, sparring posts and a polearm rack on the Drill Ground. 0 if the kits are not in the checkout.
func _build_kit_fixtures() -> int:
	if not KitPiece.has_root(AFFAIRS_GLB, "BronzeIncenseBrazier"):
		return 0
	var n := 0
	var P := [
		# worship: porch (y 40) faces the court to the south (-z); the Gate shrine faces the approach (-z)
		[AFFAIRS_GLB, "BronzeIncenseBrazier", Vector3(-5.5, 40.0, 62.5), 0.0],
		[AFFAIRS_GLB, "BronzeIncenseBrazier", Vector3(5.5, 40.0, 62.5), 0.0],
		[AFFAIRS_GLB, "TieredButterLampStand", Vector3(-8.5, 40.0, 63.5), PI],
		[AFFAIRS_GLB, "TieredButterLampStand", Vector3(8.5, 40.0, 63.5), PI],
		[AFFAIRS_GLB, "BronzeIncenseBrazier", Vector3(-8.5, -7.5, -182.0), 0.0],
		[AFFAIRS_GLB, "BronzeIncenseBrazier", Vector3(8.5, -7.5, -182.0), 0.0],
		[AFFAIRS_GLB, "TieredButterLampStand", Vector3(-11.5, -7.5, -181.0), PI],
		[AFFAIRS_GLB, "TieredButterLampStand", Vector3(11.5, -7.5, -181.0), PI],
		[AFFAIRS_GLB, "CanonicalBellRoot", Vector3(14.0, 40.0, 60.0), PI],
		# study
		[ECON_GLB, "ScriptoriumFolioBench", Vector3(-148.0, -7.5, -126.0), 0.0],
		[ECON_GLB, "ScriptoriumFolioBench", Vector3(-143.0, -7.5, -126.0), 0.0],
		[ECON_GLB, "ScriptoriumFolioBench", Vector3(-56.0, 62.5, 58.0), 0.4],
		[ECON_GLB, "ScriptoriumFolioBench", Vector3(-52.0, 62.5, 62.0), 0.4],
		# training: Debate Court cobbles at y 40.35
		[AFFAIRS_GLB, "DebateSaffronCarpet", Vector3(-9.0, 40.35, 46.0), 0.0],
		[AFFAIRS_GLB, "DebateSaffronCarpet", Vector3(0.0, 40.35, 46.0), 0.0],
		[AFFAIRS_GLB, "DebateSaffronCarpet", Vector3(9.0, 40.35, 46.0), 0.0],
		[AFFAIRS_GLB, "DebateBellStand", Vector3(13.5, 40.35, 46.0), -PI * 0.5],
		[AFFAIRS_GLB, "WardenSparringPost", Vector3(-48.0, -7.5, -135.0), 0.0],
		[AFFAIRS_GLB, "WardenSparringPost", Vector3(-43.8, -7.5, -135.0), 0.6],
		[AFFAIRS_GLB, "WardenSparringPost", Vector3(-39.6, -7.5, -135.0), 1.2],
		[AFFAIRS_GLB, "WardenSparringPost", Vector3(-35.4, -7.5, -135.0), 1.8],
		[AFFAIRS_GLB, "WardenPolearmRack", Vector3(-53.5, -7.5, -135.0), PI * 0.5],
	]
	for p_v: Variant in P:
		var p: Array = p_v
		# the White Palace roof's study terrace (y 62.5 is under it): its benches are dropped onto the roof from above
		var from_up := 24.0 if (p[2] as Vector3).y > 60.0 else 0.0
		var nd := KitPiece.place(root, str(p[0]), str(p[1]), p[2] as Vector3, float(p[3]), false, true, from_up)
		if nd != null:
			n += 1
	metrics["kit_fixtures"] = n
	return n


func _build_worship_fixtures() -> int:
	var n := 0
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.42, 0.31, 0.16)
	bronze.metallic = 0.78
	bronze.roughness = 0.34
	KTexWire.dress(bronze, "metal.bronze.cast", 0.8)
	var flame := StandardMaterial3D.new()
	flame.albedo_color = Color(1.0, 0.78, 0.36)
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.65, 0.20)
	flame.emission_energy_multiplier = 2.0
	_lamp_mats.append(flame)

	# Bronze incense braziers & butter-lamp stands flanking the Assembly Hall porch and Great Gate shrine
	var spots := [
		Vector3(-5.5, 40.0, 62.5), Vector3(5.5, 40.0, 62.5),
		Vector3(-8.5, -7.5, -182.0), Vector3(8.5, -7.5, -182.0),
	]
	for sp: Vector3 in spots:
		var g := Node3D.new()
		g.position = sp
		var base := MeshInstance3D.new()
		var c1 := CylinderMesh.new()
		c1.top_radius = 0.72; c1.bottom_radius = 0.45; c1.height = 1.15; c1.radial_segments = 16
		base.mesh = c1; base.material_override = bronze; base.position.y = 0.575
		g.add_child(base)
		var ember := MeshInstance3D.new()
		var s1 := SphereMesh.new()
		s1.radius = 0.48; s1.height = 0.35
		ember.mesh = s1; ember.material_override = flame; ember.position.y = 1.18
		g.add_child(ember)
		root.add_child(g)
		n += 1
	return n


func _build_study_fixtures() -> int:
	var n := 0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.32, 0.16, 0.10); wood.roughness = 0.65
	KTexWire.dress(wood, "wood.timber", 1.4)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.88, 0.82, 0.68); paper.roughness = 0.82
	KTexWire.dress(paper, "paper.parchment", 0.5)
	# Sutra folio benches outside the Printing House & on the White Palace roof study terrace
	var spots := [
		Vector3(-148.0, -7.5, -126.0), Vector3(-143.0, -7.5, -126.0),
		Vector3(-56.0, 62.5, 58.0), Vector3(-52.0, 62.5, 62.0),
	]
	for sp: Vector3 in spots:
		var g := Node3D.new()
		g.position = sp
		var tbl := MeshInstance3D.new()
		var b1 := BoxMesh.new(); b1.size = Vector3(2.2, 0.82, 1.0)
		tbl.mesh = b1; tbl.material_override = wood; tbl.position.y = 0.41
		g.add_child(tbl)
		var stack := MeshInstance3D.new()
		var b2 := BoxMesh.new(); b2.size = Vector3(0.65, 0.24, 0.45)
		stack.mesh = b2; stack.material_override = paper; stack.position = Vector3(0.3, 0.94, 0.0)
		g.add_child(stack)
		root.add_child(g)
		n += 1
	return n


func _build_training_fixtures() -> int:
	var n := 0
	# Debate Court saffron carpets + brass debate-bell stand (cobblestone floor sits at y=40.35)
	var carpet_mat := StandardMaterial3D.new()
	carpet_mat.albedo_color = Color(0.76, 0.44, 0.10); carpet_mat.roughness = 0.90
	KTexWire.dress(carpet_mat, "cloth.wool", 1.0)
	for ox in [-9.0, 0.0, 9.0]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(4.2, 0.08, 6.4)
		mi.mesh = bm; mi.material_override = carpet_mat
		mi.position = Vector3(ox, 40.40, 46.0)
		root.add_child(mi)
		n += 1

	# Drill Ground wooden sparring posts & polearm racks (-42, -7.5, -135)
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.38, 0.24, 0.14); post_mat.roughness = 0.78
	KTexWire.dress(post_mat, "wood.beam", 1.2)
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = Color(0.68, 0.58, 0.42); pad_mat.roughness = 0.92
	KTexWire.dress(pad_mat, "cloth.canvas", 0.8)
	for i in range(4):
		var g := Node3D.new()
		g.position = Vector3(-48.0 + float(i) * 4.2, -7.5, -135.0)
		var post := MeshInstance3D.new()
		var c := CylinderMesh.new(); c.top_radius = 0.16; c.bottom_radius = 0.18; c.height = 1.95
		post.mesh = c; post.material_override = post_mat; post.position.y = 0.975
		g.add_child(post)
		var wrap := MeshInstance3D.new()
		var w := CylinderMesh.new(); w.top_radius = 0.21; w.bottom_radius = 0.21; w.height = 0.75
		wrap.mesh = w; wrap.material_override = pad_mat; wrap.position.y = 1.25
		g.add_child(wrap)
		root.add_child(g)
		n += 1
	return n


func _build_diplomacy_pavilion() -> int:
	var n := 0
	# Saffron & crimson Diplomatic Reception Canopy in open ground east of Pilgrims' Square (clear of curved arc walls)
	var kit_pav := KitPiece.place(root, AFFAIRS_GLB, "DiplomaticPavilion", Vector3(36.0, -7.5, -162.0), 0.0, false)
	if kit_pav != null:
		kit_pav.name = "DiplomaticPavilion"
		n += 1
	else:
		n += _build_pavilion_fallback()
	return n + _park_palanquin()


func _build_pavilion_fallback() -> int:
	var n := 0
	var pav := Node3D.new()
	pav.name = "DiplomaticPavilion"
	pav.position = Vector3(36.0, -7.5, -162.0)
	var pillar_mat := StandardMaterial3D.new()
	pillar_mat.albedo_color = Color(0.48, 0.12, 0.10); pillar_mat.roughness = 0.55
	KTexWire.dress(pillar_mat, "wood.timber", 1.2)
	var canopy_mat := StandardMaterial3D.new()
	canopy_mat.albedo_color = Color(0.82, 0.56, 0.14); canopy_mat.roughness = 0.72
	KTexWire.dress(canopy_mat, "cloth.silk", 1.0)
	for sx in [-2.6, 2.6]:
		for sz in [-2.6, 2.6]:
			var p := MeshInstance3D.new()
			var c := CylinderMesh.new(); c.top_radius = 0.12; c.bottom_radius = 0.14; c.height = 3.6
			p.mesh = c; p.material_override = pillar_mat; p.position = Vector3(sx, 1.8, sz)
			pav.add_child(p)
	var roof := MeshInstance3D.new()
	var rb := BoxMesh.new(); rb.size = Vector3(6.2, 0.28, 6.2)
	roof.mesh = rb; roof.material_override = canopy_mat; roof.position = Vector3(0.0, 3.65, 0.0)
	pav.add_child(roof)
	root.add_child(pav)
	n += 1
	return n


func _park_palanquin() -> int:
	var n := 0

	# Real 3D xanadu_court_palanquin parked beside the Diplomatic Pavilion for visiting envoys
	var vl := VehiclesLoader.new()
	vl.bevel = false
	vl.only_protos = {"carts-sleds:xanadu_court_palanquin#0": true}
	if vl.ensure_collection("carts-sleds"):
		var proto: Dictionary = vl.get_proto("carts-sleds", "xanadu_court_palanquin", 0)
		if not proto.is_empty():
			var pal := Node3D.new()
			pal.name = "EnvoyPalanquin"
			pal.position = Vector3(43.5, -7.5, -162.0)
			pal.rotation.y = -PI * 0.5
			for s_v: Variant in (proto.get("surfaces", []) as Array):
				var s: Dictionary = s_v
				var mesh: Mesh = s.get("mesh") as Mesh
				if mesh == null:
					continue
				var mi := MeshInstance3D.new()
				mi.mesh = mesh
				if s.get("material") is Material:
					mi.material_override = s["material"] as Material
				pal.add_child(mi)
			root.add_child(pal)
			_palanquin_node = pal
			n += 1
	return n
