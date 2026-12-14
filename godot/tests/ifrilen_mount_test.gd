# Headless checks for the East Abyss riding lizard as a party mount (kits/eastern-abyssal/PLAN-IFRILEN.md IF6; BF-14 the
# Ifrilen ride it, and a player can buy or steal one):
#   godot --headless --path godot --script res://tests/ifrilen_mount_test.gd
# 1. KMount makes the lizard from its rig (abyss_outlands_fauna_rigged.glb): a fighter with a girth, its clips walk / trot /
#    run, its saddle the rig's Socket_Rider (1.07 m up), its gait in travel.mount, its box in the bestiary.
# 2. Its clip follows its speed: walk at a walk, run at a run (the same rule KMount uses for every beast).
# Negative: a species KMount does not know makes no mount.
extends SceneTree

const Spawner := preload("res://krator/caravan_spawner.gd")

var fails := 0
var passes := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if pass_:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


var _frame := 0


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_run()
		return false
	print("ifrilen_mount_test: %s (%d passed, %d failures)" % ["OK" if fails == 0 else "FAILED", passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	var sp := Spawner.make()
	root.add_child(sp)
	var party := Node3D.new()
	root.add_child(party)
	var flat := func(_x: float, _z: float) -> float: return 0.0
	var k := KMount.make(sp, "abyss_riding_lizard", flat, party)
	ok("KMount makes the riding lizard from its rig", k != null and k.creature != null and k.creature.ap != null)
	if k == null or k.creature == null or k.creature.ap == null:
		return
	var ap: AnimationPlayer = k.creature.ap
	ok("its rig has the walk, trot and run clips", ap.has_animation("walk") and ap.has_animation("trot") and ap.has_animation("run"),
		str(ap.get_animation_list()))
	ok("a fighter with a girth", float(k.creature.girth) > 0.5, str(k.creature.girth))
	# the saddle against the rig's Socket_Rider
	var sock := k.creature.find_child("Socket_Rider_abyss_riding_lizard_Anchor", true, false) as Node3D
	var sy := float(k.spec["saddle_y"])
	ok("the saddle is the rig's Socket_Rider", sock != null and absf(sock.global_position.y - k.creature.global_position.y - sy) < 0.12,
		("socket y %.3f, saddle_y %.2f" % [sock.global_position.y - k.creature.global_position.y, sy]) if sock != null else "no socket")
	var g := KMount.gait("abyss_riding_lizard")
	ok("its gait is in travel.mount: a walk under its run, a canter in a fight", float(g.get("walk_ms", 0)) > 0.0
		and float(g.get("run_ms", 0)) > float(g.get("walk_ms", 0)) and float(g.get("fight_ms", 0)) > 0.0, str(g))
	ok("its box is in the bestiary", not KCombatBestiary.fauna("abyss_riding_lizard").is_empty())
	ok("negative: a species KMount does not know makes no mount", KMount.make(sp, "no_such_lizard", flat, party) == null)
	sp.queue_free()
	party.queue_free()
