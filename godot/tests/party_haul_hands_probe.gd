extends SceneTree
## A probe: how far a hauler's wrists are from their handholds while she walks with a crate, frame by frame. Prints.
##   <godot> --headless --path godot --script res://tests/party_haul_hands_probe.gd
var yard: Node3D = null
var party: Node3D = null
var f := 0


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func wrist(fig: KCharFigure, side: String) -> Vector3:
	var hand := int((fig.skel["hands"][side]["arm"] as Array)[2])
	return fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(hand).origin


func measure(m: Node3D, label: String, seconds: float, dt: float = 0.05) -> void:
	var fig := m.get("fig") as KCharFigure
	var worst := {"R": 0.0, "L": 0.0}
	var worst_dy := {"R": 0.0, "L": 0.0}
	var sum := {"R": 0.0, "L": 0.0}
	var short_worst := {"R": 0.0, "L": 0.0}
	var n := int(ceil(seconds / dt))
	var sh_y := 0.0
	var sh_f := 0.0
	var need := 0.0
	var arm_len := 0.0
	var goal_y := 0.0
	var goal_f := 0.0
	for i in range(n):
		party.call("step", dt, Vector3.ZERO)
		for side: String in ["R", "L"]:
			if not fig.hands_on.has(side):
				continue
			var goal: Vector3 = fig.hands_on[side]
			var w := wrist(fig, side)
			var d := w.distance_to(goal)
			sum[side] = float(sum[side]) + d
			if d > float(worst[side]):
				worst[side] = d
				worst_dy[side] = w.y - goal.y
			short_worst[side] = maxf(float(short_worst[side]), float(fig.hands_short[side]))
			if side == "R":
				var arm: Array = fig.skel["hands"][side]["arm"]
				var S: Vector3 = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(int(arm[0])).origin
				var E: Vector3 = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(int(arm[1])).origin
				var fwd := Vector3(sin(float(m.get("yaw"))), 0.0, cos(float(m.get("yaw"))))
				sh_y += (S.y - m.position.y) / n
				sh_f += (S - m.position).dot(fwd) / n
				need = maxf(need, S.distance_to(goal))
				arm_len = S.distance_to(E) + E.distance_to(w)
				goal_y += (goal.y - m.position.y) / n
				goal_f += (goal - m.position).dot(fwd) / n
	print("%s (dt %.3f): wrist from handhold, mean R %.0f mm L %.0f mm; worst R %.0f mm (%.0f mm up) L %.0f mm (%.0f mm up); the figure's own measure of the worst R %.0f L %.0f mm; clip %s moving %s" % [label, dt,
		float(sum["R"]) / n * 1000.0, float(sum["L"]) / n * 1000.0, float(worst["R"]) * 1000.0, float(worst_dy["R"]) * 1000.0, float(worst["L"]) * 1000.0, float(worst_dy["L"]) * 1000.0,
		float(short_worst["R"]) * 1000.0, float(short_worst["L"]) * 1000.0, str(fig._clip), str(m.get("moving"))])
	print("      right shoulder %.3f m up, %.3f m ahead of her feet; handhold %.3f up, %.3f ahead; the arm is %.3f m long, the farthest the handhold got from the shoulder %.3f m" % [sh_y, sh_f, goal_y, goal_f, arm_len, need])


func _process(_dt: float) -> bool:
	f += 1
	if f != 4:
		return false
	party = yard.get("party")
	var ids: Dictionary = yard.get("ids")
	var kira: Node3D = (party.get("members") as Array)[0]
	var kiri: Node3D = (party.get("members") as Array)[1]
	party.call("select", kira)
	party.call("order_interact", str(ids["crate"]), [], true)
	for i in range(280):
		party.call("step", 0.05, Vector3.ZERO)
	measure(kira, "one with a crate, standing", 2.0)
	party.call("order_move", Vector3(-12.0, 0.0, 3.0))
	measure(kira, "one with a crate, walking", 4.0)
	measure(kira, "one with a crate, walking, at a real frame's step", 3.0, 1.0 / 60.0)
	for i in range(300):
		party.call("step", 0.05, Vector3.ZERO)
	measure(kira, "one with a crate, come to rest", 2.0)
	party.call("order_interact", str(ids["crate"]), [], true)
	party.call("select", kira)
	party.call("select", kiri, true)
	party.call("order_interact", str(ids["coffer"]), [], true)
	for i in range(320):
		party.call("step", 0.05, Vector3.ZERO)
	measure(kira, "two with a coffer, standing: the one before", 1.0)
	party.call("order_move", Vector3(0.0, 0.0, 0.0))
	measure(kira, "two with a coffer, walking: the one before", 3.0)
	measure(kiri, "two with a coffer, walking: the one behind", 3.0)
	quit(0)
	return true
