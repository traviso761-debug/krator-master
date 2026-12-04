extends SceneTree
## Hitching a ride in the Xanadu sphere (D12), pictured on a GPU lane:
##   XS_RIDE_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/xanadu_ride_shot.gd
## In game mode the party, at Erehwon, takes the lake ferry (xsphere/xs_ride.gd, posed by KRide): down to the quay, the
## clock sped up while it waits (krator/game_clock.gd), aboard when the ship stands in, and under way on the lake:
##   <stem>-1-quay.png      at the quay, waiting, the clock at 5x (the HUD's speed row, the world line); none when the ship is in
##   <stem>-2-aboard.png    aboard at the quay (the boarding dropped the clock back to normal)
##   <stem>-3-under-way.png under way on Lake Erehwon, the party on the deck
##   <stem>-4-wide.png      the same, wider: the ship on the lake
##   <stem>-5-bow.png       from the bow, looking aft along the deck: the party, the oarsmen, the oars
## Exits 1 if the party is not aboard in 10 minutes.

const XsTowns := preload("res://xsphere/xs_towns.gd")

var sp: Node3D = null
var xp: Node3D = null
var out := ""
var phase := 0
var t := 0.0


func _initialize() -> void:
	out = OS.get_environment("XS_RIDE_OUT")
	if out == "":
		out = "user://xs_ride"
	sp = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sp)


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	var p := "%s-%s.png" % [out, name]
	img.save_png(p)
	print("xanadu_ride_shot: ", p)


func _clock() -> KGameClock:
	return sp.get("game_clock") as KGameClock


func _phase() -> String:
	return str((xp.get("riding") as Dictionary).get("phase", ""))


## the camera from abeam of the ship, a little astern
func _ship_view(dist: float, pitch: float) -> void:
	var st: Transform3D = xp.get("_ship_t")
	var fwd := st.basis.z
	var side := st.basis.x
	var yaw := atan2(side.x - fwd.x * 0.5, side.z - fwd.z * 0.5)
	xp.call("frame_shot", yaw, pitch, dist)


func _process(dt: float) -> bool:
	t += dt
	match phase:
		0:
			if t < 3.0:
				return false
			xp = sp.get("xs_party")
			(sp.get("game_mode") as KGameMode).set_game(true)
			var r: Dictionary = xp.call("ride_board")
			print("xanadu_ride_shot: board ", r)
			if not bool(r.get("ok", false)):
				quit(1)
				return true
			phase = 1
			t = 0.0
		1:
			if _phase() == "aboard":     # (running by default, the party can reach the quay while the ship stands in: no wait to picture)
				print("xanadu_ride_shot: aboard with no wait at the quay (the ship was in); no 1-quay shot")
				phase = 3
				t = 0.0
			elif _phase() == "waiting" and t > 2.0:
				_clock().set_level(_clock().levels.size() - 1)   # (5x, the player's top step, for the first shot)
				xp.call("frame_shot", 2.6, -0.32, 14.0)
				phase = 2
				t = 0.0
			elif _clock().scale() < float(_clock().levels[-1]) and _phase() == "to_quay":
				_clock().set_level(_clock().levels.size() - 1)
			if int(t / 10.0) != int((t - dt) / 10.0):
				print("xanadu_ride_shot: t %.0f phase %s clock x%s fps %.1f" % [t, _phase(), str(_clock().scale()), Engine.get_frames_per_second()])
			if t > 600.0:
				print("xanadu_ride_shot: not at the quay in 10 minutes (phase %s)" % _phase())
				quit(1)
				return true
		2:
			xp.call("frame_shot", 2.6, -0.32, 14.0)
			if t > 3.0 and t < 3.2:
				_shot("1-quay")
				_clock().levels.append(600.0)   # (SHOT STAGING: a step past the player's top, so the wait is a minute, not hours)
				_clock().max_sub = 3.0          # (... in longer sub-steps, as the travel test waits)
			if _phase() == "aboard":
				_clock().max_sub = 0.25
				phase = 3
				t = 0.0
			elif t > 3.2 and _clock().scale() < float(_clock().levels[-1]):
				_clock().set_level(_clock().levels.size() - 1)
			if t > 600.0:
				print("xanadu_ride_shot: not aboard in 10 minutes")
				quit(1)
				return true
		3:
			_ship_view(16.0, -0.30)
			if t > 4.0:
				_shot("2-aboard")
				_clock().set_level(_clock().levels.size() - 1)
				phase = 4
				t = 0.0
		4:
			_ship_view(16.0, -0.28)
			var R: XsRide = xp.get("ride")
			if R.dwell_at(float(sp.get("world_sim").get("world_s"))).is_empty() and t > 2.0:
				_clock().set_level(2)
				phase = 5
				t = 0.0
		5:
			_ship_view(15.0, -0.26)
			if t > 5.0:
				_shot("3-under-way")
				phase = 6
				t = 0.0
		6:
			_ship_view(60.0, -0.30)
			if t > 4.0:
				_shot("4-wide")
				phase = 7
				t = 0.0
		7:
			# from the bow, looking aft along the deck: the party, the oarsmen and the oars (the coordinator's check)
			var st: Transform3D = xp.get("_ship_t")
			var bow := st.basis.z + st.basis.x * 0.12
			xp.call("frame_shot", atan2(bow.x, bow.z), -0.06, 5.5)   # (low, under the canopy, from the fore deck)
			if t > 3.0:
				_shot("5-bow")
				print("xanadu_ride_shot: aboard %s, bound for %s" % [str((xp.get("ride") as XsRide).S["name"]), str((xp.get("riding") as Dictionary).get("to", ""))])
				quit(0)
				return true
	return false
