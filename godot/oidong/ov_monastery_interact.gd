extends RefCounted
## Longsong Monastery World-Space Proximity Interactions ([E] key)
## Lets the player walk up to key monastery & valley stations and interact directly
## with live simulation state (Procrastinator Vault, Radio Room, Diplomatic Pavilion,
## Debate Court Cham Dance, and Shingkha Geomancers' Lodge).
## On the interaction contract (krator/interact/kinteract.gd, 2026-12-17): the stations are one provider of a KInteract
## Picker (the nearest within its radius, by its distance), beside any KInteractable node in the scene; the key shown is
## the action map's (KInput: E, or X on a pad).

const KI := preload("res://krator/interact/kinteract.gd")
const KInput := preload("res://krator/interact/kinput.gd")

var host_scene: Node = null
var hud: Node = null
var stations: Array = [] # Array[Dictionary] {id, label, pos, radius}
var active_station: Dictionary = {}
var interactions_count := 0
var picker: RefCounted = null


func setup(scene: Node, hud_node: Node) -> void:
	host_scene = scene
	hud = hud_node
	stations.clear()
	var mo: Variant = scene.get("monastery")
	if mo != null:
		stations.append({
			"id": "procrastinator_wheel",
			"label": "[E] Inspect / Toggle Procrastinator Wheel",
			"pos": mo.call("to_world", Vector3(0.0, -61.5, 118.0)),
			"radius": 11.0,
		})
		stations.append({
			"id": "world_map_table",
			"label": "[E] Read Krator World-Map & Global Expeditions",
			"pos": mo.call("to_world", Vector3(72.0, 49.0, 124.5)),
			"radius": 6.5,
		})
		stations.append({
			"id": "shortwave_consoles",
			"label": "[E] Tune Salvaged Shortwave Radio Consoles",
			"pos": mo.call("to_world", Vector3(81.2, 49.0, 124.5)),
			"radius": 5.5,
		})
		stations.append({
			"id": "diplomatic_pavilion",
			"label": "[E] Trade Information with Visiting Delegate",
			"pos": mo.call("to_world", Vector3(36.0, -7.5, -162.0)),
			"radius": 9.0,
		})
		stations.append({
			"id": "longsong_market",
			"label": "[E] Trade at the Market & Tea Houses",
			"pos": mo.call("to_world", Vector3(84.0, -7.5, -88.0)),
			"radius": 10.0,
		})
		stations.append({
			"id": "debate_court_mandala",
			"label": "[E] Witness Debate Court / Cataclysm Cham Dance",
			"pos": mo.call("to_world", Vector3(0.0, 40.38, 51.0)),
			"radius": 12.0,
		})
	var sh_h: float = float(scene.call("height_at", 96.0, 896.0))
	stations.append({
		"id": "shingkha_lodge",
		"label": "[E] Consult Shingkha Yuni Geomancers",
		"pos": Vector3(96.0, sh_h + 1.0, 896.0),
		"radius": 10.0,
	})


func nearest_station(player_pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d := INF
	for s_v: Variant in stations:
		var s: Dictionary = s_v
		var d: float = player_pos.distance_to(s["pos"] as Vector3)
		if d <= float(s["radius"]) and d < best_d:
			best_d = d
			best = s
	return best


## the stations as candidates: the nearest within its radius, scored by its distance
func candidates(c: Dictionary) -> Dictionary:
	var st := nearest_station(c["viewer"])
	if st.is_empty():
		return {}
	var label := str(st["label"]).replace("[E]", "[%s]" % KInput.glyph("k_interact"))
	return KI.cand("station", (c["viewer"] as Vector3).distance_to(st["pos"] as Vector3), label, "",
		func(_c2: Dictionary) -> bool: return bool(_run(st)["ok"]), {"station": st})


func _picker() -> RefCounted:
	if picker == null:
		picker = KI.Picker.new()
		picker.add("stations", candidates)
		if host_scene != null and host_scene.is_inside_tree():
			picker.add("nodes", KI.nodes_provider(host_scene.get_tree()))
	return picker


func update(player_pos: Vector3) -> void:
	var p: Dictionary = _picker().pick(KI.ctx(player_pos, Vector3.ZERO, {}, {"hud": hud}))
	active_station = p.get("station", {})
	if hud != null:
		hud.call("set_prompt", str(p.get("prompt", "")))


func interact(player_pos: Vector3) -> Dictionary:
	var p: Dictionary = _picker().pick(KI.ctx(player_pos, Vector3.ZERO, {}, {"hud": hud}))
	if p.has("station"):
		return _run(p["station"])
	if not p.is_empty():
		return {"ok": bool((p["act"] as Callable).call(KI.ctx(player_pos, Vector3.ZERO, {}, {"hud": hud}))), "id": str(p.get("kind", "")), "message": ""}
	return {"ok": false, "id": "", "message": ""}


func _run(st: Dictionary) -> Dictionary:
	if st.is_empty() or host_scene == null:
		return {"ok": false, "id": "", "message": ""}
	interactions_count += 1
	var sid := str(st["id"])
	var msg := ""
	match sid:
		"procrastinator_wheel":
			var mo: Variant = host_scene.get("monastery")
			if mo != null and mo.get("vault") != null:
				var v: RefCounted = mo.get("vault")
				var next_state := not bool(v.get("procrastinator_intact"))
				v.call("set_procrastinator_intact", next_state)
				msg = (
					"Procrastinator Wheel RE-ENGAGED — Temporal Freeze holds all 7 extraplanar seals."
					if next_state else
					"ALARM: Procrastinator Wheel JAMMED — Temporal Freeze failing, 7 hostile entities waking!"
				)
		"world_map_table":
			var ops: Variant = host_scene.get("monastery_ops")
			var os: Dictionary = ops.get("metrics") if ops != null and ops.get("metrics") is Dictionary else {}
			msg = "World-Map Briefing: %d SEEN / %d SAID / %d INFERRED records | %d active global expeditions." % [
				int(os.get("evidence_seen", 0)),
				int(os.get("evidence_said", 0)),
				int(os.get("evidence_inferred", 0)),
				int(os.get("expeditions_planned", 0)),
			]
		"shortwave_consoles":
			var ops2: Variant = host_scene.get("monastery_ops")
			if ops2 != null:
				ops2.call("step", 7200.0, 0, 12.0)
				var os2: Dictionary = ops2.get("metrics") if ops2.get("metrics") is Dictionary else {}
				msg = "Shortwave Sweep Complete: %d SEEN / %d SAID bulletins logged from chapterhouses." % [
					int(os2.get("evidence_seen", 0)),
					int(os2.get("evidence_said", 0)),
				]
		"diplomatic_pavilion":
			var ops3: Variant = host_scene.get("monastery_ops")
			if ops3 != null:
				ops3.call("step", 21600.0, 0, 13.0)
				var os3: Dictionary = ops3.get("metrics") if ops3.get("metrics") is Dictionary else {}
				msg = "Diplomatic Exchange: Curated intelligence traded with Prismatic / Qiblai delegates (%d trades total)." % int(os3.get("info_trades_brokered", 0))
		"debate_court_mandala":
			var cham: Variant = host_scene.get("monastery_cham")
			if cham != null:
				var cs: Dictionary = cham.get("metrics") if cham.get("metrics") is Dictionary else {}
				if bool(cs.get("festival_active", false)):
					msg = "Annual Cham Dance of the Cataclysm — %s (8 masked dancers, %d pilgrims)." % [
						str(cs.get("current_act", "Act I")),
						int(cs.get("festival_pilgrims", 0)),
					]
				else:
					cham.call("set_festival_active", true)
					msg = "Debate Court: Annual Masked Cham Dance of the Cataclysm summoned!"
		"longsong_market":
			var lsim: Variant = host_scene.get("monastery_sim")
			if lsim != null and bool(lsim.call("trader_at_market")):
				host_scene.call("open_longsong_trade")
				msg = ""
			else:
				msg = "The market's traders are not at their stalls: come back in the trading hours."
		"shingkha_lodge":
			var ops4: Variant = host_scene.get("monastery_ops")
			var os4: Dictionary = ops4.get("metrics") if ops4 != null and ops4.get("metrics") is Dictionary else {}
			msg = "Shingkha Yuni Geomancers: Valley ley-lines steady; Lizardmen anomaly reading %.2f." % float(os4.get("anomaly_level", 0.0))
	if hud != null and msg != "":
		hud.call("show_toast", msg, 5.5)
	return {"ok": true, "id": sid, "message": msg}
