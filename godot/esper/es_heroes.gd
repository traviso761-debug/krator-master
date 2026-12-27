extends Node3D
## Esper's heroes: the recruitable characters made for the game (krator/player_avatar.gd RECRUITABLE_PC_SPECS), each on
## his own figure and portrait, standing where his day puts him and talked to through the shared talk window (its
## extra_npcs: they are not in the crowd's pool).
##   Rigo   (pc_rigo)   captain of the lancers: at his post by day (his citizen's place, es_sim_layer). Asks the player
##                      to stand with the town; yes: he joins the party and the raiders come for the fields
##   Kamal  (pc_kamal)  chief of the Bani Qaht's riders: by the fire at the band's raiding camp, 1.1 km out toward their
##                      hills. Offers the player a ride on the gardens for a cut of the take; yes: he joins the party, the
##                      band rides at once from the camp, and the party fights on the raiders' side (es_fight
##                      party_side "raiders"); the cut is paid into the player's pack when the raid is struck
## When the raid is over (the riders gone home) the hero leaves the party and walks back to his post.

const Member := preload("res://krator/party/kparty_member.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const HEROES := {
	"rigo": {"preset": "pc_rigo", "role": "Captain of the Lancers"},
	"kamal": {"preset": "pc_kamal", "role": "Chief of the Bani Qaht's riders"},
}

var host: Node3D = null         # esper.gd (height_at, the party)
var sim: Node3D = null
var talk: CanvasLayer = null
var members := {}               # hero -> Member (the same node while he is in the party, adopted by it)
var entries := {}               # hero -> his talk entry (crowd-entry shape: id, actor, talk_lines, talk_name, ...)
var joined := ""                # the hero with the player now ("" none)
var _lod_dt := {}               # hero -> the time not yet stepped (one far or out of view is stepped every LOD_EVERY frames)
var _lod_frame := 0
const LOD_NEAR := 30.0          # m: nearer than this, or in view and nearer than LOD_SEEN, a hero is stepped every frame
const LOD_SEEN := 70.0
const LOD_EVERY := 4


func setup(p_host: Node3D, p_sim: Node3D, p_talk: CanvasLayer) -> void:
	host = p_host
	sim = p_sim
	talk = p_talk
	name = "Heroes"
	var specs := {}
	for p_v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		specs[str((p_v as Dictionary)["id"])] = p_v
	for hero: String in HEROES:
		var pid := str((HEROES[hero] as Dictionary)["preset"])
		if not specs.has(pid):
			continue
		# (a town on this host without a band, or without the lancers' captain, has no such hero)
		if (hero == "kamal" and (sim.get("band") as Dictionary).is_empty()) or (hero == "rigo" and int(sim.call("hero_index", "rigo")) < 0):
			continue
		var m := Member.new()
		add_child(m)
		m.setup(specs[pid], ground_y)
		var at := post(hero)
		var p2: Vector2 = at["pos"]
		m.place(Vector3(p2.x, ground_y(p2.x, p2.y), p2.y), float(at["yaw"]))
		members[hero] = m
		var e := {"id": "hero.%s" % hero, "actor": m, "fig": m.get("fig"), "talk_name": str(m.get("who")), "talk_role": str((HEROES[hero] as Dictionary)["role"]),
			"priority": true, "talk_lines": sim.call("hero_lines", hero), "sim_citizen_idx": int(sim.call("hero_index", hero)), "yaw": float(at["yaw"])}
		entries[hero] = e
		if talk != null:
			(talk.get("extra_npcs") as Array).append(e)


## the height they stand at (a town that knows its decks and floors gives those: battered_port/bp_heroes.gd)
func ground_y(x: float, z: float) -> float:
	return float(host.call("height_at", x, z))


## where the hero's day has him now: {pos, yaw, shown}
func post(hero: String) -> Dictionary:
	if hero == "kamal":
		var rc: Vector2 = sim.get("raid_camp")
		var band: Dictionary = sim.get("band")
		var cen := Vector2(0.0, -20.0)
		var to_town := (cen - rc).normalized()
		if not band.is_empty():
			to_town = (cen - rc).normalized()
		# by the fire, on the side toward the town, looking over it at whoever comes up from the walls
		var at: Vector2 = rc + to_town * 2.2
		return {"pos": at, "yaw": atan2(to_town.x, to_town.y), "shown": true}
	var ci := int(sim.call("hero_index", hero))
	if ci < 0:
		return {"pos": Vector2.ZERO, "yaw": 0.0, "shown": false}
	var c: Dictionary = (sim.get("citizens") as Array)[ci]
	var cp: Dictionary = sim.call("citizen_pos", c)
	return {"pos": cp["pos"], "yaw": float(cp["yaw"]), "shown": bool(cp["outdoor"])}


## each drawn frame: the heroes not in the party go about their day (walked to where it has them), their talk entries
## kept current
func frame(dt: float) -> void:
	for hero: String in members:
		var m: Node3D = members[hero]
		var e: Dictionary = entries[hero]
		e["talk_lines"] = sim.call("hero_lines", hero)
		if hero == joined:
			continue                                # (the party steps him)
		var at := post(hero)
		m.visible = bool(at["shown"])
		var p2: Vector2 = at["pos"]
		var goal := Vector3(p2.x, ground_y(p2.x, p2.y), p2.y)
		var feet: Vector3 = m.call("feet")
		var d := Vector2(feet.x - goal.x, feet.z - goal.z).length()
		var talking: bool = talk != null and bool(talk.call("is_open")) and (talk.get("_open_npc") as Dictionary).get("actor") == m
		if talking:
			m.call("stop")
			var face := float(e.get("talk_face_yaw", m.get("yaw")))
			m.set("yaw", lerp_angle(float(m.get("yaw")), face, clampf(dt * 6.0, 0.0, 1.0)))
		elif d > 40.0 or not bool(at["shown"]):
			m.call("place", goal, float(at["yaw"]))      # (a jump of the clock, or indoors: put there)
		elif d > 0.7:
			var path: Array = m.get("path")
			if path.is_empty() or (path[path.size() - 1] as Vector3).distance_to(goal) > 1.5:
				m.call("go_to", [goal], {"yaw": float(at["yaw"])})
		else:
			var path2: Array = m.get("path")
			if path2.is_empty():
				m.set("yaw", lerp_angle(float(m.get("yaw")), float(at["yaw"]), clampf(dt * 3.0, 0.0, 1.0)))
		# a figure's step (its clip, IK and cloth) is ~3 ms: one far off or out of view is stepped every LOD_EVERY frames
		# with the time gathered since (each hero on his own frame, so two never fall on the same one)
		# (and its cloth hangs still: a step with the time gathered would run the cloth's 1/60 s substeps all at once)
		var step_dt: float = float(_lod_dt.get(hero, 0.0)) + dt
		_lod_dt[hero] = 0.0
		var near: bool = talking or _near(m, feet)
		var fig: Node = m.get("fig")
		if fig != null and bool(fig.get("cloth")) != near:
			fig.set("cloth", near)
		if not near:
			var slot: int = members.keys().find(hero)
			if (_lod_frame + slot) % LOD_EVERY != 0 and step_dt < 0.25:
				_lod_dt[hero] = step_dt
				continue
		m.call("step", step_dt)
		e["yaw"] = float(m.get("yaw"))
	_lod_frame += 1


func _near(m: Node3D, feet: Vector3) -> bool:
	if not m.visible:
		return false
	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	if cam == null:
		return true
	var d: float = cam.global_position.distance_to(feet)
	return d < LOD_NEAR or (d < LOD_SEEN and cam.is_position_in_frustum(feet + Vector3(0.0, 1.0, 0.0)))


## the hero goes with the player: out of the world's hands, into the party
func join(hero: String, party: Node3D) -> Node3D:
	var m: Node3D = members.get(hero)
	if m == null or party == null:
		return null
	joined = hero
	m.visible = true
	party.call("adopt", m)
	return m


## the venture is over: he leaves the party and walks back to his post
func release(party: Node3D) -> void:
	if joined == "":
		return
	var m: Node3D = members.get(joined)
	var hero := joined
	joined = ""
	if m != null and party != null and is_instance_valid(party):
		party.call("release", m)
		m.call("set_selected", false)
		if m.get_parent() != self:
			m.reparent(self)
	sim.call("hero_released", hero)
