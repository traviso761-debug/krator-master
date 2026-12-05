extends SceneTree
## Traveling Phil (the owner, 2026-12-04; krator/kphil.gd), headless:
##   <godot> --headless --path godot --script res://tests/phil_test.gd
## The record: he starts in the town nearest the start; a player who stays more than 14 game days in his town sees him
## set off along the nearest highway (away from the town) and despawn past the abstract distance; whenever he despawns,
## a 33% roll brings him back in the next town the player comes to (never the one he left), else he is gone; the switch
## turns him off. The session (krator/kgame_session.gd) on a stand-in host: his figure drawn in the town, his talk by
## his mood, the walk out, his figure gone, the save. A test save folder. PASS or FAIL per check; any FAIL exits 1.

const KPhil := preload("res://krator/kphil.gd")
const KGame := preload("res://krator/kgame.gd")
const KGameSession := preload("res://krator/kgame_session.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const STORE := "user://phil_test_store.json"
const SAVES := "user://phil_test_saves"

var fails := 0
var passes := 0

# town A at the end of highway h1 (the trunk going west), B east, C south-west; h2 far to the south
var ROWS: Array = [
	{"id": "a", "name": "Aye", "pin": Vector2(0.0, 0.0), "mount_r": 900.0},
	{"id": "b", "name": "Bee", "pin": Vector2(5000.0, 0.0), "mount_r": 600.0},
	{"id": "c", "name": "Cee", "pin": Vector2(-8000.0, 3000.0), "mount_r": 600.0},
]
var ROADS: Array = [
	{"id": "h1", "pts": [Vector2(-40000.0, 1000.0), Vector2(-20000.0, 0.0), Vector2(-300.0, 0.0)]},
	{"id": "h2", "pts": [Vector2(0.0, 30000.0), Vector2(10000.0, 30000.0)]},
]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## a seed whose first despawn roll comes back (want true) or not
func _seed(want: bool) -> String:
	for i: int in 200:
		var p: RefCounted = KPhil.new()
		p.set("seed", "t%d" % i)
		if (float(p.call("roll", 1)) < 0.33) == want:
			return "t%d" % i
	return ""


func _fresh(seed: String) -> RefCounted:
	var p: RefCounted = KPhil.new()
	p.call("start", ROWS, Vector2(100.0, -50.0), 0.0, seed)
	return p


class Host extends Node3D:
	var party: Node3D = null
	var party_hud: Node = null
	var yaw := 0.0
	var sky: Variant = null
	var rows: Array = []
	var roads: Array = []

	func height_at(_x: float, _z: float) -> float:
		return 0.0

	func game_towns() -> Array:
		return rows

	func game_highways() -> Array:
		return roads

	func _make_party(_hero: String, who: Dictionary = {}) -> void:
		party = load("res://krator/party/kparty.gd").new()
		add_child(party)
		party.call("add_member", who, Vector3(60.0, 0.0, 40.0), 0.0)


func _initialize() -> void:
	PlayerAvatar.set_store_path_override(STORE)
	KGame.save_dir = SAVES
	_record_checks()


var _frame := 0


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 2:
		return false
	_session_checks()
	var d := DirAccess.open(SAVES)
	if d != null:
		for fn: String in d.get_files():
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVES + "/" + fn))
	if FileAccess.file_exists(STORE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(STORE))
	print("phil_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _record_checks() -> void:
	ok("the numbers: 33%, 14 days, the crowd's draw distance, on", is_equal_approx(float(KPhil.P["respawn_p"]), 0.33) and float(KPhil.P["linger_days"]) == 14.0 and float(KPhil.P["abstract_m"]) > 50.0 and KPhil.enabled())
	var p := _fresh("x")
	ok("he starts in the town nearest the start (Aye), drawn", str(p.get("state")) == "here" and str(p.get("town")) == "a" and bool(p.call("present")))
	var far: RefCounted = KPhil.new()
	far.call("start", ROWS, Vector2(-7000.0, 2500.0), 0.0, "x")
	ok("... from near Cee, in Cee", str(far.get("town")) == "c")
	ok("negative: no towns, no Phil", not bool(KPhil.new().call("start", [], Vector2.ZERO, 0.0, "x")))
	KPhil.P["on"] = false
	var off: RefCounted = KPhil.new()
	ok("negative: the switch off, no Phil (and nothing ticks)", not bool(off.call("start", ROWS, Vector2.ZERO, 0.0, "x")) and str(off.get("state")) == "off" and str(off.call("tick", ROWS, ROADS, Vector2.ZERO, 30.0, 1.0)) == "")
	KPhil.P["on"] = true

	# the linger: 14 days counted from the player's coming into his town
	p = _fresh("x")
	p.call("tick", ROWS, ROADS, Vector2(-7900.0, 3000.0), 0.0, 1.0)
	ok("negative: a player who has not been in his town leaving it does not despawn him", str(p.get("state")) == "here")
	p.call("tick", ROWS, ROADS, Vector2(50.0, 20.0), 5.0, 1.0)
	ok("negative: 13 days in Aye, still here", str(p.call("tick", ROWS, ROADS, Vector2(50.0, 20.0), 18.0, 1.0)) == "" and str(p.get("state")) == "here")
	ok("... restless after 10", str(p.call("mood", 18.0)) == "restless" and str(KPhil.new().call("mood", 0.0)) == "here")
	ok("past 14 days: he sets off", str(p.call("tick", ROWS, ROADS, Vector2(50.0, 20.0), 19.1, 1.0)) == "set_off" and str(p.get("state")) == "leaving" and str(p.call("mood", 19.1)) == "leaving")
	var rt: Array = p.get("route")
	ok("... along the nearest highway (h1), from its nearest point, away from Aye to its far end", str(p.get("highway")) == "h1" and (rt[0] as Vector2).distance_to(Vector2(-300.0, 0.0)) < 1.0 and (rt[rt.size() - 1] as Vector2) == Vector2(-40000.0, 1000.0), str(rt))
	ok("negative: not toward the town (the route's points go farther from Aye)", (rt[1] as Vector2).length() > (rt[0] as Vector2).length())
	p.call("tick", ROWS, ROADS, Vector2(50.0, 20.0), 19.2, 30.0)
	ok("he walks (the record walks him at walk_mps where nothing draws him)", (p.get("pos") as Vector2).distance_to(Vector2.ZERO) > 1.0 and str(p.get("state")) == "leaving")
	var ev := ""
	for i: int in 400:
		ev = str(p.call("tick", ROWS, ROADS, Vector2(50.0, 20.0), 19.3, 1.0))
		if ev != "":
			break
	ok("past the abstract distance from the player: despawned", ev == "despawned" and (p.get("pos") as Vector2).distance_to(Vector2(50.0, 20.0)) > float(KPhil.P["abstract_m"]) and not bool(p.call("present")))
	var last: Dictionary = (p.get("ops") as Array).back()
	ok("... the roll logged, and the state follows it", last["op"] == "despawn" and last["why"] == "past the abstract distance" and (str(p.get("state")) == "away") == bool(last["back"]), str(last))

	# the roll
	var s_back := _seed(true)
	var s_gone := _seed(false)
	var back := 0
	for i: int in 3000:
		var q: RefCounted = KPhil.new()
		q.set("seed", "r%d" % i)
		if float(q.call("roll", 1)) < 0.33:
			back += 1
	ok("the roll comes back a third of the time (%d of 3000)" % back, absf(back / 3000.0 - 0.33) < 0.03)
	var p1: RefCounted = KPhil.new()
	p1.set("seed", "z")
	ok("the roll is seeded (the same again)", float(p1.call("roll", 2)) == float(p1.call("roll", 2)) and float(p1.call("roll", 1)) != float(p1.call("roll", 2)))

	# the player leaves his town: he despawns; back in the next town
	var pb := _fresh(s_back)
	pb.call("tick", ROWS, ROADS, Vector2(10.0, 10.0), 0.1, 1.0)
	ok("the player leaves Aye: he despawns, and (this seed) comes back", str(pb.call("tick", ROWS, ROADS, Vector2(2500.0, 0.0), 0.5, 1.0)) == "despawned" and str(pb.get("state")) == "away")
	ok("negative: not back in Aye, the town he went from", str(pb.call("tick", ROWS, ROADS, Vector2(10.0, 10.0), 0.7, 1.0)) == "" and str(pb.get("state")) == "away")
	ok("negative: not between towns", str(pb.call("tick", ROWS, ROADS, Vector2(2500.0, 0.0), 0.8, 1.0)) == "")
	ok("the next town the player comes to (Bee): he is there", str(pb.call("tick", ROWS, ROADS, Vector2(5100.0, 30.0), 0.9, 1.0)) == "spawned" and str(pb.get("town")) == "b" and bool(pb.call("present")) and bool(pb.get("met")))
	ok("... and a second despawn rolls again (its own roll)", str(pb.call("tick", ROWS, ROADS, Vector2(2500.0, 0.0), 1.0, 1.0)) == "despawned" and int(pb.get("despawns")) == 2)
	var pg := _fresh(s_gone)
	pg.call("tick", ROWS, ROADS, Vector2(10.0, 10.0), 0.1, 1.0)
	pg.call("tick", ROWS, ROADS, Vector2(2500.0, 0.0), 0.5, 1.0)
	ok("negative: a roll over 33%: gone for good, never in another town", str(pg.get("state")) == "gone" and str(pg.call("tick", ROWS, ROADS, Vector2(5100.0, 30.0), 0.9, 1.0)) == "" and not bool(pg.call("present")))

	# no highway: straight out of town
	var lr: Dictionary = KPhil.leave_route(Vector2(10.0, 0.0), Vector2.ZERO, [])
	ok("with no highway he walks straight out from the town", str(lr["id"]) == "" and (lr["route"][0] as Vector2).x > 1000.0)

	# kept
	var q2: RefCounted = KPhil.new()
	q2.call("from_dict", p.call("to_dict"))
	ok("the record saved and read back the same", JSON.stringify(q2.call("to_dict")) == JSON.stringify(p.call("to_dict")))


func _session_checks() -> void:
	var rec := KGame.new_game(PlayerAvatar.sanitize_preset({"id": "t_phil", "name": "Dawa Test", "culture": "jimjam", "gender": "male", "seed": 3}), "history_monk_novice")
	rec["intro_seen"] = true
	var host := Host.new()
	host.rows = ROWS
	host.roads = ROADS
	root.add_child(host)
	var s := KGameSession.new()
	host.add_child(s)
	var day := [0.0]
	s.day_fn = func() -> float: return day[0]
	ok("in a game: Phil in the town nearest the start (Aye), drawn", bool(s.setup(host, rec)) and s.phil != null and str(s.phil.get("town")) == "a" and s.phil_member != null and s.phil_member.visible and (s.phil_member.get("fig") != null))
	ok("... near its pin (a town with no spot of his)", s.phil_member.position.distance_to(Vector3(4.0, 0.0, 6.0)) < 0.01, str(s.phil_member.position))
	ok("... in the talk window, saying what he is after", (s.talk.get("extra_npcs") as Array).has(s.phil_entry) and str(s.phil_entry["talk_name"]) == "Phil")
	s._process(0.1)
	ok("... his 'here' talk", (s.phil_entry["talk_lines"] as Array).size() == 3 and str(s.phil_entry["talk_lines"][0]).begins_with("Phil."))
	ok("negative: E from 60 m opens no talk", not bool(s.talk_nearest(s.member.call("feet"))))
	s.member.call("place", Vector3(4.0, 0.0, 8.5))
	ok("E beside him: his talk opens", bool(s.talk_nearest(s.member.call("feet"))) and bool(s.talk.call("is_open")))
	s.talk.call("close_talk")
	day[0] = 15.0
	s._process(0.1)
	ok("fifteen days on: he sets off, his figure walking the route", str(s.phil.get("state")) == "leaving" and not (s.phil_member.get("path") as Array).is_empty() and (s.phil_entry["talk_lines"] as Array)[0] == "Off I go! The highway never runs out of towns.")
	var p0: Vector3 = s.phil_member.position
	for i: int in 20:
		s._process(0.25)
	ok("... his figure strolls out (walking, not running; the record follows it)", s.phil_member.position.distance_to(p0) > 2.0 and (s.phil.get("pos") as Vector2).distance_to(Vector2(s.phil_member.position.x, s.phil_member.position.z)) < 0.8 and s.phil_member.position.distance_to(p0) < 5.0 * 1.0 * 2.2, "%s -> %s, record %s, path %s" % [p0, s.phil_member.position, s.phil.get("pos"), (s.phil_member.get("path") as Array).slice(0, 2)])
	ok("negative: still drawn within the abstract distance", s.phil_member.visible and str(s.phil.get("state")) == "leaving")
	s.member.call("place", Vector3(600.0, 0.0, 300.0))
	s._process(0.1)
	ok("the player far from him (past the abstract distance): despawned, his figure gone", not s.phil_member.visible and str(s.phil.get("state")) in ["away", "gone"])
	ok("negative: E finds no Phil now", not bool(s.talk_nearest(Vector3(s.phil_member.position))))
	s.save()
	var back := KGame.read(str(rec["slot"]))
	ok("saved with the game (his state, his ops)", back.get("phil") is Dictionary and str(back["phil"]["state"]) == str(s.phil.get("state")) and (back["phil"]["ops"] as Array).size() == 3)
	host.queue_free()
	var host2 := Host.new()
	host2.rows = ROWS
	host2.roads = ROADS
	root.add_child(host2)
	var s2 := KGameSession.new()
	host2.add_child(s2)
	s2.setup(host2, back)
	ok("loaded: the saved Phil, not a new one in Aye (not drawn)", s2.phil != null and str(s2.phil.get("state")) == str(back["phil"]["state"]) and not s2.phil_member.visible)
	host2.queue_free()
	KPhil.P["on"] = false
	var host3 := Host.new()
	host3.rows = ROWS
	root.add_child(host3)
	var s3 := KGameSession.new()
	host3.add_child(s3)
	var rec3 := KGame.new_game(PlayerAvatar.sanitize_preset({"id": "t_phil3", "name": "Nima Test", "culture": "jimjam", "gender": "male", "seed": 4}), "history_monk_novice")
	rec3["intro_seen"] = true
	s3.setup(host3, rec3)
	ok("negative: the switch off, no Phil in a game", s3.phil == null and s3.phil_member == null)
	KPhil.P["on"] = true
	host3.queue_free()
