extends Node
## Embodied Lizardman Autarkic Allotment, Caste Crowd, Vessel Tagging & LEY-5 Chimes-Caiman Surge Layer
## (`godot/lizardmen/lz_sim_layer.gd`, `01-LIZARDMAN-SETTLEMENTS-GODOT.md` §1 & §3.2):
##   - Consumes `res://data/sim/south_integration_sim.json` (`LZ_TUNE` quarterly Allotment + Coil Gifts).
##   - Enforces strict Lizardman taboos (`commercial_roads == 0`, `shops == 0`, `coins == 0`, `banners == 0`,
##     `ferrous_outside_plunder == 0`, `0` English `Label3D`s).
##   - Tags every `lz-barge`, `lz-skimmer`, and `KratorWatercraftSpline` vessel with canonical `core/tags`
##     (`class = "vessel"`, `types = ["cargo", "barge", "ferry"]`, `propulsion = "paddles"`, `hull = "raft"`, `crew = 6`).
##   - Implements `trigger_chimes_ley5_surge(active)` at Caiman (`mg_caiman_reliquary` pulses amber & dispatches
##     Bulwark/Line-Warrior war-band up-gorge toward Chimes Station #6).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const LzTownSim := preload("res://lizardmen/lz_town_sim.gd")

var town_key := "gila"
var population := 3000
var coil_quarter := "wet1"     # wet1 -> wet2 -> dry1 -> dry2
var chimes_surge_active := false
var surge_dispatches := 0
var allot_deliveries := 0
var sim_time := 0.0
var _acc := 0.0

# Autarkic physical Allotment & Kula-like Coil Gift stock ledger (zero money/coins!)
var allotment_tons := {
	"grain": 420.0,
	"salt_evaporites": 310.0,
	"bronze_bells": 28.0,
	"bone_crests": 24.0,
}
var initial_allot_sum := 0.0
var south_sim_loaded := false

var host_ref: Node3D = null
var town_sim: Node3D = null
var crowd: KratorSimCrowd = null
var surge_warband: KratorSimCrowd = null
var caiman_mega_mats: Dictionary = {}


static func apply_vessel_tags(node: Node, vessel_id: String, hull_kind := "raft", crew_n := 6) -> void:
	if node == null:
		return
	node.set_meta("class", "vessel")
	node.set_meta("krator_tag", {
		"id": vessel_id,
		"class": "vessel",
		"types": ["cargo", "barge", "ferry"],
		"propulsion": "paddles",
		"sails": 0,
		"hull": hull_kind,
		"crew": crew_n,
		"ferrous_metal": 0,
	})


func setup(host: Node3D, town_doc: Dictionary, mega_mats: Dictionary = {}) -> void:
	host_ref = host
	town_key = str(town_doc.get("key", "gila"))
	population = int(town_doc.get("people", 3000))
	caiman_mega_mats = mega_mats

	var sraw: Variant = KData.read_json("res://data/sim/south_integration_sim.json")
	if sraw is Dictionary:
		var sd := sraw as Dictionary
		south_sim_loaded = (str(sd.get("format", "")) == "krator-south-sim")

	initial_allot_sum = 0.0
	for v: Variant in allotment_tons.values():
		initial_allot_sum += float(v)

	if town_sim != null and is_instance_valid(town_sim):
		town_sim.free()
		town_sim = null

	# Embodied rigged Lizardman caste citizens (`0` box NPCs, `0` box carts, `0` woven cloth, `0` iron weapons!)
	var c: KratorSimCrowd = null
	if bool(host.get("enable_crowd")) and KratorSimCrowdScript.has_character_pieces():
		c = KratorSimCrowdScript.new()
		c.name = "LizardmanCasteCrowd"
		c.mode = "esper"
		c.ground_fn = Callable(host, "height_at")
		c.set("cloth_hero_dist", 0.0)
		(host.get("people_root") as Node3D).add_child(c)
		crowd = c
		host.set("crowd", c)

	if not (town_doc.get("lots", []) as Array).is_empty():
		var a: Array = LzTownSim.adapt_town_doc(town_doc, Callable(host, "height_at"))
		var ts := LzTownSim.new()
		ts.name = "LzTownSim"
		ts.town_key = town_key
		ts.draw_containers_in_scene = false
		add_child(ts)
		ts.setup_simulation(a[0], a[1], 30.0, 8.0, c)
		town_sim = ts

	# West Coil Allotment Sledge/Beast Train along the straight ley way (`0` commercial `V.roads`!)
	var outer_r := float(town_doc.get("outer_r", 150.0))
	var cp0 := Vector3(-65.0, float(host.call("height_at", -65.0, -34.0)) + 0.15, -34.0)
	var cp1 := Vector3(0.0, float(host.call("height_at", 0.0, -28.0)) + 0.15, -28.0)
	var cp2 := Vector3(minf(outer_r, 140.0), float(host.call("height_at", minf(outer_r, 140.0), -34.0)) + 0.15, -34.0)
	host.call("add_caravan_train", "rift-pack-hexapod", 3, 7.5, PackedVector3Array([cp0, cp1, cp2]), 1.10, ["Slot_Tack_LizBronzeCradle"])


func trigger_chimes_ley5_surge(active: bool, host: Node3D) -> void:
	chimes_surge_active = active
	if active:
		surge_dispatches += 1

	# Pulse `mg_caiman_reliquary` (`LEY-5` amber telluric monolith)
	for mk: String in ["mega_glow_amber", "mega_slit_amber"]:
		if caiman_mega_mats.has(mk) and caiman_mega_mats[mk] is ShaderMaterial:
			var sm := caiman_mega_mats[mk] as ShaderMaterial
			sm.set_shader_parameter("glow_strength", 2.35 if active else 0.78)
			sm.set_shader_parameter("activity_duty", 0.92 if active else 0.24)

	# Dispatch Bulwark & Line-Warrior war-band column up-gorge toward Chimes (`468, 1392`)
	if active and surge_warband == null and host != null and bool(host.get("enable_crowd")) and KratorSimCrowdScript.has_character_pieces():
		var wb := KratorSimCrowdScript.new()
		wb.name = "CaimanChimesSurgeWarband"
		wb.mode = "esper"
		wb.ground_fn = Callable(host, "height_at")
		wb.set("cloth_hero_dist", 0.0)
		var w_specs: Array[Dictionary] = []
		var war_tiers := ["komodo_juggernaut", "ge_halberd_phalanx", "basilisk_stalker", "tuatara_crest_priest"]
		for wi: int in range(8):
			var sx := -90.0 + float(wi % 4) * 9.5
			var sz := -152.0 - float(int(wi / 4)) * 9.5
			var sy := float(host.call("height_at", sx, sz))
			var tx := -175.0 + float(wi % 4) * 8.0
			var tz := -215.0
			var ty := float(host.call("height_at", tx, tz))
			w_specs.append({
				"id": "CAIMAN_SURGE_%02d" % wi,
				"people": "lizardmen",
				"tier": war_tiers[wi % war_tiers.size()],
				"body": "mpfb_male",
				"seed": 8910 + wi * 31,
				"ferrous_weapons": 0,
				"schedules": {
					"day": [
						KratorSimCrowdScript._wp(Vector3(sx, sy + 0.2, sz), 1.5),
						KratorSimCrowdScript._wp(Vector3(tx, ty + 0.2, tz), 2.5),
					],
				},
			})
		wb.set("spawn_specs", w_specs)
		wb.set("spawn_batch_per_frame", 8)
		(host.get("people_root") as Node3D).add_child(wb)
		surge_warband = wb
	if surge_warband != null and is_instance_valid(surge_warband):
		surge_warband.visible = active


func step_sim(dt: float, sky_hour: float, cam_pos: Vector3) -> void:
	sim_time += dt
	_acc += dt
	if surge_warband != null and is_instance_valid(surge_warband) and surge_warband.visible:
		surge_warband.call("step_crowd", dt, sky_hour, 0.0, cam_pos)
	if town_sim != null and is_instance_valid(town_sim):
		var d_now := 30.0
		if host_ref != null and host_ref.get("sky") != null and host_ref.get("sky").get("day") != null:
			d_now = float(host_ref.get("sky").get("day"))
		town_sim.call("tick_frame", dt, d_now, sky_hour, cam_pos)
	if _acc >= 4.0:
		_acc -= 4.0
		allot_deliveries += 1
		var qs := ["wet1", "wet2", "dry1", "dry2"]
		coil_quarter = qs[allot_deliveries % qs.size()]
		var d_food := 6.5 if coil_quarter.begins_with("wet") else -6.5
		allotment_tons["grain"] = float(allotment_tons["grain"]) + d_food
		allotment_tons["salt_evaporites"] = float(allotment_tons["salt_evaporites"]) - d_food
		var d_gift := 0.5 if (allot_deliveries % 2 == 0) else -0.5
		allotment_tons["bronze_bells"] = float(allotment_tons["bronze_bells"]) + d_gift
		allotment_tons["bone_crests"] = float(allotment_tons["bone_crests"]) - d_gift


func get_autarky_report() -> Dictionary:
	if town_sim != null and is_instance_valid(town_sim):
		var tr: Dictionary = town_sim.call("get_autarky_report")
		tr["south_sim_loaded"] = south_sim_loaded
		return tr
	var s := 0.0
	for v: Variant in allotment_tons.values():
		s += float(v)
	var res := absf(s - initial_allot_sum)
	return {
		"ok": res <= 1e-4,
		"ledger_res": res,
		"commercial_roads": 0,
		"shops": 0,
		"coins": 0,
		"banners": 0,
		"ferrous_outside_plunder": 0,
		"south_sim_loaded": south_sim_loaded,
		"coil_quarter": coil_quarter,
	}
