extends "res://esper/es_heroes.gd"
## Bè-tõ-pò's heroes on Esper's (esper/es_heroes.gd: post, frame, join, release unchanged). The two are made for this
## town, so their presets live here (sanitized by krator/player_avatar.gd, which is not edited):
##   "rigo"   Captain Dò-wen Salt-Scar of the Ring's quay guard (a citizen: bp_sim_layer.gd gives him the hero tag). Asks
##            the player to hold the quay; yes: he joins the party and the Censorate's cutter comes for the ledgers
##   "kamal"  Mì-sà Hèn, a turncoat censor-lieutenant of the Eternal State, at the vault's wharf with his men. Asks the
##            player to take the ledgers with him; yes: he joins, his men go through the passage at once, the party
##            fights on the boarders' side, and a share and a half of the take is the player's
## (Esper's hero names are kept: esper.gd's party wiring keys on them.)

const BP_HEROES := {
	"rigo": {"role": "Captain of the Ring's quay guard", "preset": {
		"id": "pc_bp_dowen", "name": "Dò-wen Salt-Scar", "subtitle": "Captain of the Ring · Bè-tõ-pò", "preset_kind": "pc",
		"culture": "battered_isle", "tier": "bp_blockade_lugger_corsair", "gender": "male", "show_headgear": true, "idle_clip": "idle_10",
		"skin": "#c99a78", "hair": "short02", "beard": "", "hair_color": "#1c1714", "eye_color": "#3a2a20",
		"ancestry": {"african": 0.08, "asian": 0.56, "caucasian": 0.36}, "morph": {"height": 0.1, "muscle": 0.6, "weight": 0.12, "age": 0.18}, "seed": 2611}},
	"kamal": {"role": "Censor-lieutenant, turned", "preset": {
		"id": "pc_bp_misa", "name": "Mì-sà Hèn", "subtitle": "Turncoat censor-lieutenant · the Eternal State", "preset_kind": "pc",
		"culture": "eternian", "tier": "wandering_censor_blade", "gender": "male", "show_headgear": true, "idle_clip": "idle_11",
		"skin": "#d8b496", "hair": "short02", "beard": "", "hair_color": "#15110e", "eye_color": "#2f241c",
		"ancestry": {"african": 0.04, "asian": 0.66, "caucasian": 0.30}, "morph": {"height": 0.06, "muscle": 0.42, "weight": -0.06, "age": -0.04}, "seed": 2612}},
}


func setup(p_host: Node3D, p_sim: Node3D, p_talk: CanvasLayer) -> void:
	host = p_host
	sim = p_sim
	talk = p_talk
	name = "Heroes"
	for hero: String in BP_HEROES:
		if (hero == "kamal" and (sim.get("band") as Dictionary).is_empty()) or (hero == "rigo" and int(sim.call("hero_index", "rigo")) < 0):
			continue
		var preset: Dictionary = PlayerAvatar.sanitize_preset((BP_HEROES[hero] as Dictionary)["preset"])
		var m := Member.new()
		add_child(m)
		m.setup(preset, ground_y)
		var at := post(hero)
		var p2: Vector2 = at["pos"]
		m.place(Vector3(p2.x, _y_at(p2, at), p2.y), float(at["yaw"]))
		members[hero] = m
		var e := {"id": "hero.%s" % hero, "actor": m, "fig": m.get("fig"), "talk_name": str(m.get("who")), "talk_role": str((BP_HEROES[hero] as Dictionary)["role"]),
			"priority": true, "talk_lines": sim.call("hero_lines", hero), "sim_citizen_idx": int(sim.call("hero_index", hero)), "yaw": float(at["yaw"])}
		entries[hero] = e
		if talk != null:
			(talk.get("extra_npcs") as Array).append(e)


## the turncoat at the vault's wharf, facing the passage to the quay; the captain where his day has him
func post(hero: String) -> Dictionary:
	if hero == "kamal":
		var rc: Vector2 = sim.get("raid_camp")
		var to_quay := (Vector2(-135.0, -125.0) - rc).normalized()
		return {"pos": (sim.get("_camp") as Array)[-1], "yaw": atan2(to_quay.x, to_quay.y), "shown": true, "y": 3.2}
	return super.post(hero)


## on what is drawn there: the quay's deck, the vault's wharf (where the sim runs without its town there is only the host's ground)
func ground_y(x: float, z: float) -> float:
	return float(sim.call("foot_y", x, z)) if sim.get("footing") != null else super.ground_y(x, z)


func _y_at(p2: Vector2, at: Dictionary) -> float:
	return float(at["y"]) if at.has("y") and sim.get("footing") == null else ground_y(p2.x, p2.y)


static func presets() -> Array:
	var out: Array = []
	for hero: String in BP_HEROES:
		out.append(PlayerAvatar.sanitize_preset((BP_HEROES[hero] as Dictionary)["preset"]))
	return out
