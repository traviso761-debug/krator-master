extends SceneTree
# The vault's seven creatures go by the vault's clock and by no other (oidong/ov_monastery_vault.gd): its update(), called once a frame. The
# engine calls every _process that is on as well, so what moves itself down there is moved again. With the Procrastinator broken each
# creature's brain ran at three times that clock and its clip at four, while the tests that call update() by hand saw nothing of it.
#   python3 tools/harness.py lock --lane auto --stall 60 --desc "vault clock" -- godot --headless --fixed-fps 60 --path godot --script res://tests/oidong_vault_clock_test.gd
# Needs the man's and the woman's pieces (data/characters/pieces/mpfb_male, mpfb_female), the creatures' garments and the glaive with them.
const Vault := preload("res://oidong/ov_monastery_vault.gd")
var bad := 0


# the monastery: it steps its vault once a frame, as oidong.gd does by way of ov_monastery.gd
class Monastery extends Node3D:
	var vault := Vault.new()
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		vault.update(dt)


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run()


# all that shows of a creature: where it stands, its clip, every bone, every part of its dress
func _stand(e: Dictionary) -> Array:
	var fig := e["fig"] as KCharFigure
	var at := [(e["node"] as Node3D).transform, fig.player.assigned_animation, fig.player.current_animation_position]
	for b in fig.skeleton.get_bone_count():
		at.append(fig.skeleton.get_bone_pose(b))
	for n: Node3D in fig.find_children("*", "Node3D", true, false):
		at.append(n.transform)
	return at


# its clocks: its brain's, its clip's, and what is left of the hold that keeps both stopped while it is sealed
func _clocks(e: Dictionary) -> Array:
	var br := e["combat_brain"] as KCombatBrain
	return [br.state_time, (e["fig"] as KCharFigure).player.current_animation_position, br.hitstop_remaining]


# how fast each creature's clocks go over `frames` of the engine's, in seconds of their own to one of the monastery's
func _rates(m: Monastery, frames: int) -> Array:
	var ents := m.vault.entities
	var began := m.t
	var was := ents.map(_clocks)
	var went := ents.map(func(_e: Dictionary) -> Array: return [0.0, 0.0, 0.0])
	for f in frames:
		await process_frame
		for i in ents.size():
			var fig := ents[i]["fig"] as KCharFigure
			var now := _clocks(ents[i])
			went[i][0] += now[0] - was[i][0]
			went[i][1] += fposmod(now[1] - was[i][1], fig.player.current_animation_length) / fig.cadence
			went[i][2] += was[i][2] - now[2]
			was[i] = now
	return went.map(func(g: Array) -> Array: return g.map(func(x: float) -> float: return x / (m.t - began)))


func _all(rates: Array, clock: int, want: float) -> bool:
	return rates.all(func(r: Array) -> bool: return absf(r[clock] - want) < 0.01)


func _said(rates: Array, clock: int) -> String:
	return "/".join(PackedStringArray(rates.map(func(r: Array) -> String: return "%.2f" % r[clock])))


func _run() -> void:
	await process_frame
	for way: Array in [["built in the tree", true], ["built before it is put in the tree", false]]:
		var m := Monastery.new()
		if way[1]:
			root.add_child(m)
		m.vault.build(m)
		if not way[1]:
			root.add_child(m)
		await process_frame
		var ents := m.vault.entities
		ok("a vault %s: the seven stand in their niches" % way[0], ents.size() == 7, "%d" % ents.size())
		if ents.size() != 7:
			break
		for turn: String in ["", " again"]:
			m.vault.set_procrastinator_intact(true)
			var was := ents.map(_stand)
			var r: Array = await _rates(m, 60)
			ok("  sealed%s: nothing of them moves" % turn, ents.map(_stand) == was and _all(r, 0, 0.0) and _all(r, 1, 0.0),
				"brain %s, clip %s" % [_said(r, 0), _said(r, 1)])
			ok("  sealed%s: the hold on them does not run down" % turn, _all(r, 2, 0.0), _said(r, 2))
			m.vault.set_procrastinator_intact(false)
			r = await _rates(m, 20)
			ok("  the seal broken%s: each is moved once a frame" % turn, _all(r, 0, 1.0) and _all(r, 1, 1.0),
				"brain %s, clip %s" % [_said(r, 0), _said(r, 1)])
			# the monastery stops (a pause: nobody steps the vault), and the engine's frames go on
			m.set_process(false)
			was = ents.map(_stand)
			for f in 5:
				await process_frame
			ok("  not stepped%s: they stand as they were" % turn, ents.map(_stand) == was)
			m.set_process(true)
		m.free()
	print("oidong_vault_clock_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
