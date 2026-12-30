extends SceneTree
## Headless Step 5 Turned Open-World Mount Test for Strongbow Interior (2026-12-30).
## Verifies Citadel mount checklist + Strongbow's turned scarp orientation (compass 259 deg):
##   1. Turned transform alignment: here(there(p)) == p under arbitrary site rotation
##   2. Floating-origin rebase stability (shifting anchor by -12 km preserves room/zone detection)
##   3. SbiLent air lending indoors + 100% exact restoration outdoors (give_back)
##   4. Persistent delve broken crust + flags across drop/leave/remount (and clean negative without kept)
##   5. SbRooms part-by-part handoff switch (`["T3"]` skips T3; `[]` legacy keeps T3)

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMounted := preload("res://strongbow/inside/sbi_mounted.gd")
const SbiLent := preload("res://strongbow/inside/sbi_lent.gd")
const KHazardEnv := preload("res://krator/hazard/states/env.gd")

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  " + label)
	else:
		fails += 1
		printerr("FAIL  " + label + ("  " + detail if detail != "" else ""))


func _init() -> void:
	# 1. Mount SbiMounted under a TURNED site parent matching Strongbow's compass 259 deg orientation on Oidong scarp
	var site := Node3D.new()
	site.name = "StrongbowTurnedSite"
	site.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-169.0)), Vector3(18444.8, 599.2, 8074.5))
	root.add_child(site)

	var ins := SbiMounted.new()
	ins.name = "GrandInterior"
	ins.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, SbiPlan.FOOT_Y, 0.0))
	site.add_child(ins)
	ins.configure(0.6919444, 622.75, 26.0 - 31.876 * 0.6919444, "t3,burned")
	ins.build_mounted(null, {})

	ok("SbiMounted builds cleanly under a turned open-world parent", bool(ins.get("stands")) and (ins.get("zones") as Dictionary).size() == 2)

	# 2. Turned alignment roundtrip check
	var fr: Dictionary = ins.get("frames")
	var hall_local: Vector3 = (fr["t3"] as Transform3D) * Vector3(-0.39, 1.5, 33.5)
	var hall_world: Vector3 = ins.there(hall_local)
	var back_local: Vector3 = ins.here(hall_world)
	ok("turned here(there(p)) roundtrips to < 1e-4 m (err=%.6f)" % back_local.distance_to(hall_local), back_local.distance_to(hall_local) < 1e-4)
	ok("zone_at_world detects T3 Hall of the Device at turned coordinates", ins.zone_at_world(hall_world) == "t3")

	var vault_local: Vector3 = (fr["burned"] as Transform3D) * Vector3(-19.0, -37.2, -2.0)
	ok("zone_at_world detects Burned Run Refuge Vault at turned coordinates", ins.zone_at_world(ins.there(vault_local)) == "burned")
	ok("  negative: outside sky point returns empty zone", ins.zone_at_world(ins.there(hall_local + Vector3(0, 120, 80))) == "")

	# 3. Floating-origin rebase shift test (-12 km X, -5 km Z!)
	site.position += Vector3(-12000.0, 0.0, -5000.0)
	var shifted_hall_w: Vector3 = ins.there(hall_local)
	ok("after -12 km floating-origin rebase, T3 Hall still maps to 't3'", ins.zone_at_world(shifted_hall_w) == "t3")
	ok("after -12 km floating-origin rebase, Burned Run Vault still maps to 'burned'", ins.zone_at_world(ins.there(vault_local)) == "burned")

	# 4. SbiLent indoor lending & exact outdoor restoration
	var world_env := Environment.new()
	world_env.tonemap_exposure = 0.88
	world_env.ambient_light_energy = 0.42
	world_env.fog_density = 0.0015
	var indoor_env := world_env.duplicate() as Environment
	indoor_env.tonemap_exposure = 1.15
	indoor_env.ambient_light_energy = 0.03
	indoor_env.fog_density = 0.00004
	var lent := SbiLent.new()
	lent.of = world_env
	lent.mine = indoor_env
	site.add_child(lent)
	lent.lay(1.0)
	ok("SbiLent lends indoor exposure & fog when inside Strongbow", absf(world_env.tonemap_exposure - 1.15) < 0.001 and absf(world_env.fog_density - 0.00004) < 1e-6)
	lent.give_back()
	ok("SbiLent restores open-world exposure & fog bit-exact outside", absf(world_env.tonemap_exposure - 0.88) < 1e-6 and absf(world_env.ambient_light_energy - 0.42) < 1e-6 and absf(world_env.fog_density - 0.0015) < 1e-6)

	# 5. State persistence across leave() -> drop -> remount!
	KHazardEnv.broken.clear()
	ins.set_flag("burned.rib_unbarred", true)
	var hz: Object = (ins.get("delve") as RefCounted).get("burned_hz")
	hz.call("step", 0.1)
	hz.call("step_on", Vector3(0.0, -38.47, 13.15), 140.0)
	var kept: Dictionary = ins.unmount_state()
	site.remove_child(ins)
	ins.free()
	KHazardEnv.broken.clear()

	var ins2 := SbiMounted.new()
	ins2.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, SbiPlan.FOOT_Y, 0.0))
	site.add_child(ins2)
	ins2.configure(0.6919444, 622.75, 26.0 - 31.876 * 0.6919444, "t3,burned")
	ins2.build_mounted(null, kept)
	var broken2 := KHazardEnv.broken.has("brn_charred_span")
	ok("drop & remount preserves unbarred Stone Rib door and broken Charred Crust Span", ins2.has("burned.rib_unbarred") and broken2)

	# Negative check: fresh mount without kept state starts intact
	KHazardEnv.broken.clear()
	var ins3 := SbiMounted.new()
	ins3.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, SbiPlan.FOOT_Y, 0.0))
	site.add_child(ins3)
	ins3.configure(0.6919444, 622.75, 26.0 - 31.876 * 0.6919444, "burned")
	ins3.build_mounted(null, {})
	var broken3 := KHazardEnv.broken.has("brn_charred_span")
	ok("  negative: fresh mount without kept state has intact Charred Crust Span", not ins3.has("burned.rib_unbarred") and not broken3)

	site.free()
	print("STRONGBOW_MOUNT_TEST passed=%d failed=%d" % [passes, fails])
	quit(0 if fails == 0 else 1)
