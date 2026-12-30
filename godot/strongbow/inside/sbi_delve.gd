extends RefCounted
## STRONGBOW DELVE ENGINE & KDELVE RECORDS (2026-12-30).
## Implements HANDOFF §7 & core/delve/README.md using the real KHazard / KHazardSet / KHazardEnv / KHazardExposure
## engine modules for:
##   - Delve #6: THE BURNED RUN (drums 4.0 & 4.1 directly beneath T3 & Rare Devisers Guildhouse)
##   - Delve #1: THE CRUSHED END (beyond the Last Lamp of the Terminus Hall)
##
## Core gameplay loop in the Burned Run:
##   1. Real weight-breaking floor crust: KHazardSet.step_on(feet, 70.0 + inv.gross_kg())!
##      - Light walk in (~82 kg total) crosses the 95 kg Charred Crust Span safely.
##      - Picking up the deep Gihon Refuge Hoard (42 kg bullion + 14.5 kg ewer + 22 kg standard + 12 kg cold-cell)
##        pushes gross mass to 116..160 kg — walking back over the charred crust SNAPS IT!
##      - Smart exit: unbar the Stone Rib Return door from inside the Refuge Vault (240 kg rated concrete rib).
##   2. Bad-air CO2 pocket (Stale Gallery):
##      - Provided via KHazardSet.provide("co2_sat", ...) -> KHazard.AMBIENT["limnic-co2"] ("choke").
##      - Flame oil lantern visibly dims low 3 m before the pocket (honest tell!).
##      - Hired Devisers' Felt Hat & Mask sets exposure.guard["limnic-co2"] = 0.95 so wearer crosses cleanly,
##        while Devisers' cold moonglass lamp does NOT dim (two contrasting tools!).
##   3. Persistent world state (to_dict / from_dict) via KHazardEnv.broken_state() / KHazardEnv.restore().

const KHazard := preload("res://krator/hazard/khazard.gd")
const KHazardSet := preload("res://krator/hazard/khazard_set.gd")
const KHazardEnv := preload("res://krator/hazard/states/env.gd")
const KHazardExposure := preload("res://krator/hazard/khazard_exposure.gd")

const PLAYER_BODY_KG := 70.0
const CRUST_SPAN_LIMIT_KG := 95.0      # safe empty/light (82 kg), breaks loaded with Gihon hoard (116..160 kg)
const RIB_BYPASS_LIMIT_KG := 240.0     # intact concrete rib return once unlatched from inside
const STALE_CENTER := Vector3(-13.2, -37.2, 14.3)


static func records() -> Array:
	return [
		{
			"id": "sb_burned_run",
			"name": "The Burned Run (Drums 4.0 & 4.1)",
			"entry": "t3.cellar",
			"border_lamp": true,
			"depth": 6,
			"hazards": [
				{
					"id": "brn_charred_span",
					"kind": "crust",
					"limit_kg": CRUST_SPAN_LIMIT_KG,
					"tell": "Hollow charred boards over a 4 m drop; chalk rhyme mark I on the jamb.",
					"bypass": "Unlatch the Stone Rib Return from inside the Refuge Vault (rated 240 kg) or ferry light loads.",
				},
				{
					"id": "brn_stale_gallery",
					"kind": "bad_air",
					"tell": "Flame oil lantern dims to a low blue-amber bead 3 m before the CO2 pocket.",
					"bypass": "Wear the Devisers' Felt Hat & Mask (pledged at Licence Gate) or sprint holding breath.",
				},
			],
			"routes": ["direct_crust", "rib_bypass_return"],
			"loot": [
				{"id": "sb_silver_ewer", "kg": 14.5, "tier": "high", "room": "brn.hoard"},
				{"id": "sb_gihon_bullion", "kg": 42.0, "tier": "flagship", "room": "brn.hoard"},
				{"id": "sb_bronze_standard", "kg": 22.0, "tier": "high", "room": "brn.hoard"},
				{"id": "sb_cold_cell", "kg": 12.0, "tier": "ancient", "room": "brn.hoard"},
				{"id": "sb_glaze_cup", "kg": 0.18, "tier": "story", "room": "brn.stack_top"},
			],
		},
		{
			"id": "sb_crushed_end",
			"name": "The Crushed End (Terminus Wreck)",
			"entry": "trm.hall",
			"border_lamp": true,
			"depth": 1,
			"hazards": [
				{
					"id": "trm_shifting_ribs",
					"kind": "crust",
					"limit_kg": 130.0,
					"tell": "Trickle of white plaster dust from the buckled hull joint overhead; solid stone skirt along the north wall.",
					"bypass": "Walk along the north sleeper skirt or keep pack weight below 60 kg.",
				},
			],
			"routes": ["hull_crawl", "sleeper_skirt"],
			"loot": [
				{"id": "sb_carter_ledger", "kg": 0.3, "tier": "story", "room": "trm.locker"},
				{"id": "sb_brass_seal", "kg": 4.5, "tier": "medium", "room": "trm.locker"},
			],
		},
	]


static func _make_crust_rec(id: String, at: Vector3, w: float, d: float, limit_kg: float) -> Dictionary:
	return KHazard.record(id, at, {
		"kind": "collapse",
		"stateFn": "KHAZ.crust",
		"crust": {"mass": limit_kg, "heal": null},
		"trigger": {"by": "weight", "mass": limit_kg},
		"shape": {"type": "box", "w": w, "d": d, "y0": -0.8, "y1": 2.4},
		"look": false,
	})


static func _co2_at(p: Vector3, _t: float) -> float:
	var dist := p.distance_to(STALE_CENTER)
	return clampf((9.2 - dist) / 4.2, 0.0, 0.92)


## Headless KDELVE + live negative-paired KHazard physics audit (Step 3 gate).
static func audit_delves() -> Dictionary:
	KHazard.load_states()
	var prev_broken := KHazardEnv.broken_state()
	KHazardEnv.broken.clear()
	var recs := records()
	var faults: Array = []
	for d: Dictionary in recs:
		if not bool(d.get("border_lamp", false)):
			faults.append("%s: missing tended Last Lamp at ruin border" % d["id"])
		if (d.get("routes", []) as Array).size() < 2:
			faults.append("%s: fewer than 2 routes/bypasses" % d["id"])
		for h: Dictionary in (d.get("hazards", []) as Array):
			if str(h.get("tell", "")).strip_edges() == "":
				faults.append("%s/%s: hazard missing visible tell" % [d["id"], h["id"]])
			if str(h.get("bypass", "")).strip_edges() == "":
				faults.append("%s/%s: hazard missing honest bypass" % [d["id"], h["id"]])

	# 1. Negative-paired weight crust physics test using real KHazardSet + KHazardEnv!
	var hz := KHazardSet.new()
	hz.looks = false
	hz.add(_make_crust_rec("audit_span", Vector3(0.0, -38.47, 13.15), 4.4, 9.3, CRUST_SPAN_LIMIT_KG))
	var broke := [false]
	hz.crust_broke.connect(func(_r: Dictionary, _p: Vector3) -> void: broke[0] = true)
	hz.step(0.1)
	# Light walk in: 70 + 12 = 82 kg -> MUST NOT BREAK
	hz.step_on(Vector3(0.0, -38.47, 13.15), PLAYER_BODY_KG + 12.0)
	if broke[0] or KHazardEnv.broken.has("audit_span"):
		faults.append("Burned Run crust broke at 82 kg (limit %.1f kg)" % CRUST_SPAN_LIMIT_KG)
	# Heavy walk out: 70 + 56.5 = 126.5 kg -> MUST BREAK
	hz.step(0.1)
	hz.step_on(Vector3(0.0, -38.47, 13.15), PLAYER_BODY_KG + 56.5)
	if not broke[0] or not KHazardEnv.broken.has("audit_span"):
		faults.append("Burned Run crust failed to break at 126.5 kg (limit %.1f kg)" % CRUST_SPAN_LIMIT_KG)
	# Save / restore roundtrip
	var saved := KHazardEnv.broken_state()
	KHazardEnv.broken.clear()
	var restored_ok := KHazardEnv.restore(saved)
	if not restored_ok or not KHazardEnv.broken.has("audit_span"):
		faults.append("Burned Run broken crust did not persist across KHazardEnv.broken_state/restore")
	hz.free()

	# 2. Bad-air pocket exposure & Devisers' mask guard check
	var hz_air := KHazardSet.new()
	hz_air.looks = false
	hz_air.provide("co2_sat", _co2_at)
	var exp_bare := KHazardExposure.new()
	var exp_mask := KHazardExposure.new()
	exp_mask.guard["limnic-co2"] = 0.95
	var f_bare: Dictionary = exp_bare.step(hz_air, STALE_CENTER - Vector3(0, 1.6, 0), 1.0, null)
	var f_mask: Dictionary = exp_mask.step(hz_air, STALE_CENTER - Vector3(0, 1.6, 0), 1.0, null)
	var c_bare := float(f_bare.get("choke", 0.0))
	var c_mask := float(f_mask.get("choke", 0.0))
	if c_bare <= 0.1 or c_bare <= c_mask * 5.0:
		faults.append("Bad-air mask guard check failed (bare=%.3f mask=%.3f)" % [c_bare, c_mask])
	hz_air.free()

	KHazardEnv.restore(prev_broken)
	return {"delves": recs.size(), "faults": faults}


# ================================================================== LIVE RUNTIME CONTROLLER
var host: Node = null
var burned_hz: KHazardSet = null
var term_hz: KHazardSet = null
var exposure: KHazardExposure = null
var crust_nodes := {}          # crust id -> {node: Node3D, drop: Vector3, zone: String}
var lamp_flame_k := 1.0        # 1.0 bright oil flame -> 0.14 guttering warning bead near bad air
var _air_warn_cd := 0.0
var _cough_cd := 0.0


func setup(p_host: Node) -> void:
	host = p_host
	KHazard.load_states()
	exposure = KHazardExposure.new()

	burned_hz = KHazardSet.new()
	burned_hz.name = "BurnedHazards"
	burned_hz.looks = false
	burned_hz.add(_make_crust_rec("brn_charred_span", Vector3(0.0, -38.47, 13.15), 4.4, 9.3, CRUST_SPAN_LIMIT_KG))
	burned_hz.provide("co2_sat", _co2_at)
	burned_hz.crust_broke.connect(_on_crust_broke)
	if host != null and host is Node:
		host.add_child(burned_hz)

	term_hz = KHazardSet.new()
	term_hz.name = "TerminusHazards"
	term_hz.looks = false
	term_hz.add(_make_crust_rec("trm_shifting_ribs", Vector3(-107.0, 0.0, 0.0), 17.0, 6.0, 130.0))
	term_hz.crust_broke.connect(_on_crust_broke)
	if host != null and host is Node:
		host.add_child(term_hz)


func register_crust_visual(id: String, mesh_node: Node3D, drop_to: Vector3, zone_id: String) -> void:
	crust_nodes[id] = {"node": mesh_node, "drop": drop_to, "zone": zone_id}
	if KHazardEnv.broken.has(id):
		_hide_crust(mesh_node)


func player_mass_kg() -> float:
	var inv: Variant = host.get("touch").get("inv") if host != null and host.get("touch") != null else null
	var pack := float(inv.call("gross_kg")) if inv != null and inv.has_method("gross_kg") else 0.0
	return PLAYER_BODY_KG + pack


func wearing_mask() -> bool:
	return host != null and bool(host.call("has", "mask.deviser"))


func using_cold_lamp() -> bool:
	return host != null and bool(host.call("has", "lamp.cold"))


func step(dt: float, active_zone: String, walker_world: Vector3) -> void:
	if host == null or active_zone == "":
		return
	var zones: Dictionary = host.get("zones")
	if not zones.has(active_zone):
		return
	var znode: Node3D = zones[active_zone]
	var local_feet: Vector3 = znode.global_transform.affine_inverse() * walker_world
	var mass := player_mass_kg()

	if active_zone == "burned":
		burned_hz.step(dt)
		burned_hz.step_on(local_feet, mass)
		var pocket_d := local_feet.distance_to(STALE_CENTER)
		var warn_k := clampf((11.5 - pocket_d) / 4.2, 0.0, 1.0)
		if using_cold_lamp():
			lamp_flame_k = 1.0       # Devisers' cold moonglass lamp NEVER dims — gives no bad-air warning!
		else:
			lamp_flame_k = lerpf(1.0, 0.14, warn_k)
			if warn_k > 0.25 and _air_warn_cd <= 0.0:
				_air_warn_cd = 12.0
				host.call("toast", "The Flame Drops Low", "Your oil wick gutters down to a pale blue bead. The air ahead is stale; nobody crosses it bare-faced.", 5.5)
		exposure.guard["limnic-co2"] = 0.95 if wearing_mask() else 0.0
		var dose: Dictionary = exposure.step(burned_hz, local_feet, dt, null)
		if float(dose.get("choke", 0.0)) > 0.25 and _cough_cd <= 0.0:
			_cough_cd = 6.0
			if not wearing_mask():
				host.call("toast", "Dead Air", "Sweet ash and nothing behind it. Turn back to the hearth, or hire a Devisers' felt mask at the Licence Gate.", 5.5)
	elif active_zone == "terminus":
		term_hz.step(dt)
		term_hz.step_on(local_feet, mass)
		lamp_flame_k = 1.0
	else:
		lamp_flame_k = 1.0
	_air_warn_cd = maxf(0.0, _air_warn_cd - dt)
	_cough_cd = maxf(0.0, _cough_cd - dt)


static func _hide_crust(n: Node3D) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.visible = false
	for c: Node in n.find_children("*", "CollisionShape3D", true, false):
		(c as CollisionShape3D).disabled = true


func _on_crust_broke(rec: Dictionary, _p: Vector3) -> void:
	var id := str(rec.get("id", ""))
	if host != null:
		host.call("set_flag", "crust.broken." + id)
	var info: Dictionary = crust_nodes.get(id, {})
	if info.has("node"):
		_hide_crust(info["node"] as Node3D)
	if host != null and host.has_method("sound") and host.get("walker") != null:
		host.call("sound", "slab", (host.get("walker") as Node3D).global_position, 1.0)
	if host != null and host.has_method("toast"):
		var m := player_mass_kg()
		host.call("toast", "The Charred Span Gives Way", "At %.0f kg the burnt joists snap beneath your boots and drop into the ash pit. Unlatch the Stone Rib Return from the vault, or ferry your haul light." % m, 7.0)
	if info.has("drop") and host != null and host.has_method("haul_in") and host.get("walker") != null:
		var drop: Vector3 = info["drop"]
		var z: Node3D = (host.get("zones") as Dictionary).get(str(info["zone"]))
		if z != null:
			var cur := z.global_transform.affine_inverse() * (host.get("walker") as Node3D).global_position
			host.call("haul_in", str(info["zone"]), [cur, Vector3(cur.x, cur.y - 3.6, cur.z), drop], 1.15, {"fall": true, "dark": 0.65})


func to_dict() -> Dictionary:
	return {"crusts": KHazardEnv.broken_state()}


func from_dict(d: Dictionary) -> void:
	if d.has("crusts") and d["crusts"] is Dictionary:
		KHazardEnv.restore(d["crusts"] as Dictionary)
	for id: String in crust_nodes:
		if KHazardEnv.broken.has(id):
			_hide_crust(crust_nodes[id]["node"] as Node3D)
