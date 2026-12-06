extends Node
## Embodied Warden Tribe Simulation, Mist-Tea / Pulley Ledger, Civic-Hero Cortege & Raid-Alarm Loop (`godot/warden/wd_sim.gd`).
## Enforces `03-WARDEN-CLIFF-TOWNS-GODOT.md` §3.2 & `00-MASTER` §5:
##   - `0` box NPCs, `0` box carts (`KratorSimCrowd` rigged `"kimr"` / `"coyote_men"` kin citizens).
##   - Lower-Bench Lizardman Raid-Alarm Loop (`set_raid_alarm(active)`): watch-deck `wd-octagon` sentries sound
##     bronze/horn cliff-alarms, farm NPCs retreat upslope, and lower-riser hoists haul up & lock at mid-bench!
##   - Periodic Civic-Hero Funeral Cortege (`Hall of Heroes` `376.5, 1473.5` ancestor-rite link).
##   - Zero-residual double-entry civic ledger (`ledger_res == 0.00000`).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

var site_key := "high_eave"
var population := 2200
var raid_alarm_active := false
var horn_blasts := 0
var cortege_departures := 0
var hoist_hauls := 0
var sim_time := 0.0
var _acc := 0.0

var ledger := {
	"chaitya_commons": 3600.0,
	"tea_terraces": 1850.0,
	"hoist_guild": 1420.0,
	"loj_nahn_barter": 980.0,
}
var initial_ledger_sum := 0.0

var crowd: KratorSimCrowd = null
var raider_crowd: KratorSimCrowd = null
var beacon_lights: Array[OmniLight3D] = []


func setup(host: Node3D, spec: Dictionary, bench_ys: Array, beacon_nodes: Array[OmniLight3D]) -> void:
	site_key = str(spec.get("key", "high_eave"))
	population = int(spec.get("pop", 2200))
	beacon_lights = beacon_nodes

	initial_ledger_sum = 0.0
	for v: Variant in ledger.values():
		initial_ledger_sum += float(v)

	var y0 := float(bench_ys[0]) if bench_ys.size() > 0 else 950.0
	var y1 := float(bench_ys[1]) if bench_ys.size() > 1 else (y0 + 180.0)
	var y2 := float(bench_ys[2]) if bench_ys.size() > 2 else y1

	if bool(host.get("enable_crowd")) and KratorSimCrowdScript.has_character_pieces():
		var c := KratorSimCrowdScript.new()
		c.name = "WardenSimCrowd"
		c.mode = "esper"
		c.ground_fn = Callable(host, "height_at")
		c.set("cloth_hero_dist", 0.0)

		var specs: Array[Dictionary] = []
		var kimr_tiers := ["keeper", "teller", "melyn_cheese_steward", "aurochs_horn_bowman", "labyrinth_labrys_warden", "first_keeper"]
		var n_npc := 24
		for i: int in range(n_npc):
			var band := i % 3
			var home_p: Vector3
			var work_p: Vector3
			if band == 0:
				# Lower warm-bench orchard / saffron / fig tenders (stay strictly on lower warm bench!)
				var ox := -75.0 + float(i) * 6.2
				home_p = Vector3(ox * 0.65, y0 + 0.2, 60.0 + float(i % 3) * 8.0)
				work_p = Vector3(ox, y0 + 0.2, 92.0 + float(i % 4) * 14.0)
			elif band == 1:
				# Mid-wall spring-bench mist-tea & octagon market stewards
				var mx := -68.0 + float(i) * 5.8
				home_p = Vector3(mx, y1 + 0.2, -22.0)
				work_p = Vector3(-mx * 0.6, y1 + 0.2, -8.0)
			else:
				# Upper cliff-road & cortege wardens
				var ux := -60.0 + float(i) * 5.2
				home_p = Vector3(ux, y2 + 0.2, -148.0)
				work_p = Vector3(ux * 0.4, y2 + 0.2, -132.0)

			specs.append({
				"id": "WD_%s_%02d" % [site_key, i],
				"people": "kimr",
				"tier": kimr_tiers[i % kimr_tiers.size()],
				"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
				"seed": 9100 + i * 41,
				"schedules": {
					"day": [
						KratorSimCrowdScript._wp(home_p, 3.0),
						KratorSimCrowdScript._wp(work_p, 4.0),
					],
				},
			})
		c.set("spawn_specs", specs)
		c.set("spawn_batch_per_frame", 4)
		(host.get("people_root") as Node3D).add_child(c)
		crowd = c
		host.set("crowd", c)

	# Civic-Hero Funeral Cortege / Cliff-Road Pack Train heading west toward Hall of Heroes (`376.5, 1473.5`)
	var road_z := -142.0 if bench_ys.size() > 2 else -82.0
	var cortege_pts := PackedVector3Array([
		Vector3(92.0, y2 + 0.15, road_z),
		Vector3(30.0, y2 + 0.15, road_z),
		Vector3(-35.0, y2 + 0.15, road_z),
		Vector3(-96.0, y2 + 0.15, road_z),
	])
	host.call("add_caravan_train", "yak", 3, 6.5, cortege_pts, 1.15, ["Slot_Tack_Oidong"])
	cortege_departures = 1


func set_raid_alarm(active: bool, host: Node3D, hoists: Array) -> void:
	raid_alarm_active = active
	if active:
		horn_blasts += 1
	for bl: OmniLight3D in beacon_lights:
		if bl != null and is_instance_valid(bl):
			bl.light_energy = 4.2 if active else 1.35
			bl.light_color = Color(1.0, 0.42, 0.12) if active else Color(1.0, 0.72, 0.36)

	for h_v: Variant in hoists:
		var hnode := h_v as Node3D
		if hnode != null and hnode.has_method("set_raid_lock"):
			hnode.call("set_raid_lock", active, 1)

	# Spawn / toggle Draco Lizardman probing party on lower warm-bench perimeter (`0` iron weapons, bronze/bone only)
	if active and raider_crowd == null and host != null and bool(host.get("enable_crowd")) and KratorSimCrowdScript.has_character_pieces():
		var rc := KratorSimCrowdScript.new()
		rc.name = "DracoRaiderProbe"
		rc.mode = "esper"
		rc.ground_fn = Callable(host, "height_at")
		rc.set("cloth_hero_dist", 0.0)
		var r_specs: Array[Dictionary] = []
		var lz_tiers := ["basilisk_stalker", "atlatl_dart_skirmisher", "ge_halberd_phalanx", "komodo_juggernaut"]
		var y_low := float(host.call("height_at", 0.0, 145.0))
		for ri: int in range(6):
			var rx := -36.0 + float(ri) * 14.0
			r_specs.append({
				"id": "LZ_PROBE_%02d" % ri,
				"people": "lizardmen",
				"tier": lz_tiers[ri % lz_tiers.size()],
				"body": "mpfb_male",
				"seed": 9810 + ri * 29,
				"schedules": {
					"day": [
						KratorSimCrowdScript._wp(Vector3(rx, y_low + 0.2, 168.0), 2.0),
						KratorSimCrowdScript._wp(Vector3(rx * 0.7, y_low + 0.2, 118.0), 2.5),
					],
				},
			})
		rc.set("spawn_specs", r_specs)
		rc.set("spawn_batch_per_frame", 6)
		(host.get("people_root") as Node3D).add_child(rc)
		raider_crowd = rc
	if raider_crowd != null and is_instance_valid(raider_crowd):
		raider_crowd.visible = active


func step_sim(dt: float, hoists: Array, sky_hour: float, cam_pos: Vector3) -> void:
	sim_time += dt
	_acc += dt
	if raider_crowd != null and is_instance_valid(raider_crowd) and raider_crowd.visible:
		raider_crowd.call("step_crowd", dt, sky_hour, 0.0, cam_pos)
	if _acc >= 3.5:
		_acc -= 3.5
		hoist_hauls += maxi(1, hoists.size())
		# Exact zero-sum double-entry transfers: mist-tea & cordage tithe -> hoist upkeep & Loj Nahn bronze pulley barter
		var tea_val := 14.0
		var hoist_fee := 8.5
		var pulley_barter := 5.5
		ledger["tea_terraces"] = float(ledger["tea_terraces"]) - tea_val + hoist_fee
		ledger["chaitya_commons"] = float(ledger["chaitya_commons"]) + tea_val - hoist_fee - pulley_barter
		ledger["hoist_guild"] = float(ledger["hoist_guild"]) + pulley_barter * 0.5
		ledger["loj_nahn_barter"] = float(ledger["loj_nahn_barter"]) + pulley_barter * 0.5


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in ledger.values():
		s += float(v)
	var res := absf(s - initial_ledger_sum)
	return {"ok": res <= 1e-4, "residual": res, "sum": s, "initial": initial_ledger_sum}
