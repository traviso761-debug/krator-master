extends SceneTree
## Skywatch's citizens on the item mechanics, for the eye. Windowed, on the GPU lane (from the repo root):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/skywatch_items_shots.gd -- --out=<folder>
## The sim is stepped to each moment (the clock held there), the camera set, and the view pictured:
##   dock        mid-morning at the cliff-foot dock: porters waiting together in the shade of the stair by it, or at a cart
##   porter      one of them selected: the status window with its picture, load and the inventory screens
##   talk        the talk window open with that porter: the player's hand on the town's temper as buttons
##   crate       two porters with a crate between them, staged at the dock
##   stall       a bazaar stall from the street and from behind: what holds its counter and awning up
##   evening     a caravan standing for the night at its depot, its people about the town
##   trade       a caravan selected: the news it carries and what that news is doing to its trade
##   unrest      the forecourt at strike (staged: a grievance pushed on): hands down at midday, the town's temper
##   visitor     one of a caravan's people in the town, as near as the camera can be put
const Sim := preload("res://skywatch/sw_sim_layer.gd")
var sw: Node3D = null
var sim: Node3D = null
var out_dir := ""
var pf := 0
var stage := -1
var wait := 0
var shots: Array = ["dock", "porter", "talk", "crate", "stall", "evening", "trade", "visitor", "unrest"]
var views: Array = []        # the pictures still to take of this stage: [suffix, eye, at]
var suffix := ""
var track: Dictionary = {}   # a citizen the camera keeps with while its pictures are taken (the sim goes on at walking pace)
var track_off := Vector3.ZERO  # the eye from it: x to its left, y up, z ahead of it


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _hold_clock() -> void:
	# the sky at the sim's own minute, and held: the host's clock does not then jump the sim back
	var sm := float(sim.get("sim_minute"))
	var sky: Object = sw.get("sky")
	sky.set("day", floorf(sm / 1440.0))
	sky.set("hour", fposmod(sm, 1440.0) / 60.0)
	sw.set("clock_rate", 0.0)
	# (the sim takes a sky that has moved more than twelve minutes since its last frame for a clock set by hand, and
	# starts the day again from a snapshot: tell it this is where the sky was)
	sim.set("_last_sky_abs_min", sm)


func _look(eye: Vector3, at: Vector3) -> void:
	sw.call("_pose_camera_look", eye, at)


## the porters who have nothing in hand are sent to wait by the dock, as they do of themselves when the dock's
## stock is carried up (which hour that is depends on the day): staged, so that the picture has them
func _stage_rest() -> int:
	var cits: Array = sim.get("citizens")
	var now := float(sim.get("sim_minute"))
	var n := 0
	for pi_v: Variant in (sim.call("_porters") as Array):
		var pc: Dictionary = cits[int(pi_v)]
		if bool(pc["hidden"]) or str(pc["act"]) == "SLEEP" or str(pc.get("porter_cargo_good", "")) != "" or str(pc.get("team_role", "")) != "":
			continue
		pc["place_id"] = "sw_mesa_cliff_vault"
		pc["pos"] = Sim.PORTER_REST_AT + Vector3(cos(float(n) * 1.3), 0.0, sin(float(n) * 1.3)) * 2.6
		pc["moving"] = false
		pc["travel_end_min"] = now - 1.0
		sim.call("_assign_task", pc, sim.call("_porter_rest_task", pc), now, false)
		n += 1
	sim.set("sim_minute", now + 1.2)
	sim.call("_evaluate_all_poses", now + 1.2)
	return n


func _next_view(frames: int) -> bool:
	if views.is_empty():
		return false
	var v: Array = views.pop_front()
	suffix = str(v[0])
	if track.is_empty():
		_look(v[1] as Vector3, v[2] as Vector3)
	else:
		track_off = v[1] as Vector3
		_follow()
	wait = frames
	return true


func _follow() -> void:
	var lp: Vector3 = track["pos"]
	var yw := float(track["yaw"])
	var fwd := Vector3(sin(yw), 0.0, cos(yw))
	var left := Vector3(cos(yw), 0.0, -sin(yw))
	var mid: Vector3 = lp - fwd * 0.9 + Vector3(0.0, 0.9, 0.0)
	_look(mid + left * track_off.x + Vector3(0.0, track_off.y, 0.0) + fwd * track_off.z, mid)


func _physics_process(_dt: float) -> bool:
	pf += 1
	if pf < 8:
		return false
	if sim == null:
		sim = sw.get("sim_layer") as Node3D
		sw.call("clear_selected_target")
		var ui: Object = sw.get("host_ui")
		if ui != null:
			ui.call("set_chrome_visible", false)
	if wait > 0:
		if not track.is_empty():
			_follow()
		wait -= 1
		if wait == 0:
			var path := "%s/skywatch-%s%s.png" % [out_dir, str(shots[stage]), suffix]
			root.get_texture().get_image().save_png(path)
			print("shot ", path)
		return false
	if _next_view(45 if not track.is_empty() else 70):
		return false
	track = {}
	stage += 1
	if stage >= shots.size():
		sw.queue_free()
		quit(0)
		return true
	var cits: Array = sim.get("citizens")
	var rest_at: Vector3 = Sim.PORTER_REST_AT
	match str(shots[stage]):
		"dock":
			# eleven in the morning: the carts are out and the porters wait together by the dock
			# (from six, a quarter of an hour at a time: by eleven the dock's morning stock is carried up and they wait)
			sim.call("jump_to_clock", 45.0, 6.0)
			for i in range(20):
				sim.call("step_minutes", 15.0)
			var waiting := 0
			for pi_w: Variant in (sim.call("_porters") as Array):
				var pw: Dictionary = cits[int(pi_w)]
				waiting += 1 if (str(pw.get("porter_state", "")) == "rest" and str(pw["act"]) == "WORK" and not bool(pw["moving"])) else 0
			print("dock: ", waiting, " porters waiting of themselves")
			if waiting < 4:
				print("dock: ", _stage_rest(), " porters sent to wait")
			_hold_clock()
			views = [["", Vector3(-2.6, 9.0, 98.5), Vector3(-8.5, 5.0, 84.0)],
				["-ring", rest_at + Vector3(1.2, 1.8, 4.0), rest_at + Vector3(-0.1, 0.2, -0.2)],
				["-ring2", rest_at + Vector3(-2.6, 1.9, -2.7), rest_at + Vector3(0.5, 0.3, 0.8)]]
			_next_view(150)
		"porter":
			for pi_v: Variant in (sim.call("_porters") as Array):
				var pc: Dictionary = cits[int(pi_v)]
				if str(pc.get("porter_state", "")) == "rest" and str(pc["act"]) == "WORK" and not bool(pc["moving"]) and not bool(pc["hidden"]):
					sw.call("select_citizen", int(pi_v))
					sw.call("toggle_citizen_screens", true, true)
					var pp: Vector3 = pc["pos"]
					var away: Vector3 = (pp - rest_at)
					away.y = 0.0
					away = away.normalized() if away.length() > 0.1 else Vector3(0, 0, 1)
					# (from inside the ring: there are walls round it)
					views = [["", pp - away * 2.4 + Vector3(0.0, 1.7, 0.0), pp + Vector3(0.0, 0.8, 0.0)]]
					# the status window (its picture corner and load) is what this one is of: the host's chrome back
					# on for it, its big panels put away
					var ui2: Object = sw.get("host_ui")
					if ui2 != null:
						ui2.call("set_chrome_visible", true)
						for pn: String in ["left_panel", "right_panel", "minimap_panel"]:
							if ui2.get(pn) is Control:
								(ui2.get(pn) as Control).visible = false
					print("porter ", pc["name"], " at ", pp)
					break
			if not _next_view(110):
				print("porter: none waiting")
		"talk":
			sw.call("clear_selected_target")
			var talk_n: Object = sw.get("_npc_talk")
			var drawn: Array = (sw.get("sim_crowd") as Object).get("npcs")
			var opened := false
			for pi_t: Variant in (sim.call("_porters") as Array):
				var pt: Dictionary = cits[int(pi_t)]
				if talk_n != null and str(pt.get("porter_state", "")) == "rest" and str(pt["act"]) == "WORK" and not bool(pt["moving"]) and not bool(pt["hidden"]):
					var tp_t: Vector3 = pt["pos"]
					var away_t: Vector3 = tp_t - rest_at
					away_t.y = 0.0
					away_t = away_t.normalized() if away_t.length() > 0.1 else Vector3(0, 0, 1)
					var eye_t: Vector3 = tp_t - away_t * 2.4 + Vector3(0.0, 1.6, 0.0)
					_look(eye_t, tp_t + Vector3(0.0, 1.2, 0.0))
					# (the player stands there too: a talk ends once they are nine metres off)
					(sw.get("walker") as Node3D).global_position = Vector3(eye_t.x, tp_t.y, eye_t.z)
					# (the talk window knows a townsperson by the figure of the pool that stands for them)
					var slot_t := int((sim.get("_citizen_to_slot") as Dictionary).get(int(pi_t), -1))
					opened = slot_t >= 0 and bool(talk_n.call("talk_to_id", str((drawn[slot_t] as Dictionary)["id"]), eye_t, true))
					if opened:
						print("talk: with ", pt["name"], " actions ", sim.call("get_talk_actions", int(pi_t)))
						views = [["", eye_t, tp_t + Vector3(0.0, 1.2, 0.0)]]
						break
			if not _next_view(110):
				print("talk: nobody to talk to (", opened, ")")
		"crate":
			sw.call("clear_selected_target")
			if sw.get("_npc_talk") != null:
				(sw.get("_npc_talk") as Object).call("close_talk")
			(sw.get("host_ui") as Object).call("set_chrome_visible", false)
			var pa: Dictionary = {}
			var pb: Dictionary = {}
			for pi_v2: Variant in (sim.call("_porters") as Array):
				var pc2: Dictionary = cits[int(pi_v2)]
				if str(pc2.get("porter_cargo_good", "")) == "" and str(pc2.get("team_role", "")) == "" and str(pc2.get("porter_state", "")) == "rest" and str(pc2["act"]) == "WORK" and not bool(pc2["moving"]):
					if pa.is_empty():
						pa = pc2
					elif pb.is_empty():
						pb = pc2
			if pb.is_empty():
				print("crate: no two porters waiting")
			else:
				var t0 := float(sim.get("sim_minute"))
				var waited: float = sim.call("_start_team", pa, int(pb["idx"]), "bronze_ingots", 5.0, "sw_town_granary")
				pa["porter_cargo_good"] = "bronze_ingots"
				pa["porter_cargo_qty"] = 5.0
				pa["porter_dst_id"] = "sw_town_granary"
				sim.call("_assign_task", pa, {"act": "WORK", "place_id": "sw_town_granary", "dur": 12.0, "errand_kind": "", "errand_good": "", "depart_delay": waited}, t0, false)
				sim.set("sim_minute", t0 + waited + 0.07)
				sim.call("_evaluate_all_poses", t0 + waited + 0.07)
				_hold_clock()
				print("crate lead at ", pa["pos"], " waited ", waited)
				track = pa
				views = [["", Vector3(3.6, 1.2, 0.6), Vector3.ZERO], ["-b", Vector3(-3.4, 1.0, -1.6), Vector3.ZERO], ["-c", Vector3(1.6, 3.4, 3.2), Vector3.ZERO]]
				_next_view(45)
		"stall":
			sw.call("clear_selected_target")
			sw.call("toggle_citizen_screens", false, false)
			var sp := Vector3(-8.8, 2.8, 192.0)            # the second stall on the west side of the bazaar street
			views = [["", sp + Vector3(6.4, 2.0, 3.4), sp + Vector3(0.0, 1.4, 0.0)],
				["-back", sp + Vector3(-5.6, 2.4, -3.6), sp + Vector3(0.0, 1.4, 0.0)],
				["-street", Vector3(0.0, 6.5, 172.0), Vector3(0.0, 2.6, 215.0)]]
			_next_view(120)
		"evening":
			# a quarter past six: the caravans that came in the afternoon stand for the night
			sim.call("jump_to_clock", 45.0, 12.0)
			for i in range(25):
				sim.call("step_minutes", 15.0)
			_hold_clock()
			var wag: Array = sim.get("_caravan_wagon_nodes")
			var cvs: Array = sim.get("caravans")
			for vi in range(cvs.size()):
				if str((cvs[vi] as Dictionary)["state"]) != "trading" or vi >= wag.size():
					continue
				var mid2 := Vector3.ZERO
				var n := 0
				for w_v: Variant in (wag[vi] as Array):
					if w_v is Node3D and (w_v as Node3D).visible:
						mid2 += (w_v as Node3D).global_position
						n += 1
				if n == 0:
					continue
				mid2 /= float(n)
				print("evening caravan ", (cvs[vi] as Dictionary)["id"], " wagons ", n, " at ", mid2)
				views = [["", mid2 + Vector3(9.0, 5.5, 11.0), mid2 + Vector3(0.0, 1.0, 0.0)],
					["-b", mid2 + Vector3(-10.0, 5.0, -8.0), mid2 + Vector3(0.0, 1.0, 0.0)]]
				break
			if not _next_view(150):
				print("evening: no caravan standing")
		"trade":
			# the caravan whose trade the news is moving, if there is one this evening; else the first that stands
			var rep_t: Dictionary = sim.call("get_trade_report")
			var want_id := str(((rep_t["rows"] as Array)[0] as Dictionary)["caravan"]) if not (rep_t["rows"] as Array).is_empty() else ""
			var cvs_t: Array = sim.get("caravans")
			var wag_t: Array = sim.get("_caravan_wagon_nodes")
			var pick := -1
			for vi_t in range(cvs_t.size()):
				if str((cvs_t[vi_t] as Dictionary)["state"]) != "trading":
					continue
				if pick < 0 or str((cvs_t[vi_t] as Dictionary)["id"]) == want_id:
					pick = vi_t
			print("trade: rows ", (rep_t["rows"] as Array).size(), " prices off ", (rep_t["prices"] as Dictionary).size(), " caravan ", pick)
			if pick >= 0:
				sw.call("select_caravan", pick)
				var ui_t: Object = sw.get("host_ui")
				ui_t.call("set_chrome_visible", true)
				for pn_t: String in ["left_panel", "right_panel", "minimap_panel"]:
					if ui_t.get(pn_t) is Control:
						(ui_t.get(pn_t) as Control).visible = false
				var mid_t := Vector3.ZERO
				var n_t := 0
				for w_t: Variant in ((wag_t[pick] as Array) if pick < wag_t.size() else []):
					if w_t is Node3D and (w_t as Node3D).visible:
						mid_t += (w_t as Node3D).global_position
						n_t += 1
				if n_t > 0:
					mid_t /= float(n_t)
					views = [["", mid_t + Vector3(8.0, 4.5, 9.0), mid_t + Vector3(0.0, 1.0, 0.0)]]
			if not _next_view(120):
				print("trade: no caravan standing")
		"unrest":
			# the next midday, with a grievance pushed on the town till it is at strike: who is at the forecourt
			sw.call("clear_selected_target")
			sim.call("jump_to_clock", 46.0, 10.5)
			sim.call("step_minutes", 5.0)
			sim.call("_tick_unrest", 0.0, int(floorf(float(sim.get("sim_minute")) / 60.0)))
			var un: Object = sim.get("unrest")
			if un != null:
				un.call("press", "shot:rice", 6.0, "no rice to be had", "relief", "world", "skywatch")
				un.call("push", 0.72, "no rice to be had", "world", "relief", "skywatch", "shot:rice")
				sim.set("_unrest_stage_i", 3)
				for i_u in range(10):
					sim.call("step_minutes", 15.0)          # to one in the afternoon: tasks end, and some do not go back to work
				_hold_clock()
				var plz: Dictionary = (sim.get("places") as Dictionary).get("sw_forecourt_plaza", {})
				var n_u := 0
				for c_u: Dictionary in (sim.get("citizens") as Array):
					n_u += 1 if (str(c_u["place_id"]) == "sw_forecourt_plaza" and not bool(c_u["moving"])) else 0
				print("unrest: stage ", un.call("stage"), " level ", un.call("level"), " at the forecourt ", n_u)
				if not plz.is_empty():
					sw.call("select_place", "sw_forecourt_plaza")
					var ui_u: Object = sw.get("host_ui")
					ui_u.call("set_chrome_visible", true)
					for pn_u: String in ["left_panel", "right_panel", "minimap_panel"]:
						if ui_u.get(pn_u) is Control:
							(ui_u.get(pn_u) as Control).visible = false
					var pp_u: Vector3 = plz.get("pos", plz.get("door", Vector3.ZERO))
					views = [["", pp_u + Vector3(13.0, 8.0, 15.0), pp_u + Vector3(0.0, 1.0, 0.0)], ["-b", pp_u + Vector3(-14.0, 7.0, 10.0), pp_u + Vector3(0.0, 1.0, 0.0)]]
			if not _next_view(150):
				print("unrest: nothing to picture")
		"visitor":
			sw.call("clear_selected_target")
			(sw.get("host_ui") as Object).call("set_chrome_visible", false)
			var k := 0
			for v_v: Variant in (sim.get("visitors") as Array):
				var v: Dictionary = v_v
				if bool(v["in_town"]) and not bool(v["hidden"]) and str(v["task"]) != "wagon" and k < 3:
					var vp: Vector3 = v["pos"]
					views.append(["" if k == 0 else "-%d" % k, vp + Vector3(3.6, 2.4, 4.4), vp + Vector3(0.0, 1.1, 0.0)])
					print("visitor ", v["task"], " at ", v["place_id"], " bought ", v["bought"], " talking ", v["has_look"])
					k += 1
			if not _next_view(120):
				print("visitor: none about")
	return false
