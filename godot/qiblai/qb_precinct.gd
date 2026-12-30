extends RefCounted
## QIBLAI SACRED PRECINCT MASTER ORCHESTRATOR (`godot/qiblai/qb_precinct.gd`).
## Builds Qiblai's entire Citadel-grade Sacred Precinct onto `res://qiblai.tscn`:
##   1. Central Rainbow Temple & Grand Prismatic Council Chamber (`qb_temple.gd`)
##   2. Kora Square & Cardinal/Diagonal Processional Avenues (`qb_kora_avenues.gd`)
##   3. Sacred Precinct Commons: Paved Apron, Enclosure Walls, 8 Clergy Cloisters, 8 Sacred Groves (`qb_commons.gd`)
##   4. All 4 Corner Meditation Gardens (`qb_gardens.gd`)
##   5. All 8 Great Monasteries with programmatic square-footage parity (`qb_monasteries.gd`)
## Manages real-time rotation of hero Great Prayer Wheels & smooth hour-coupled night electrification.

const QbMats := preload("res://qiblai/qb_mats.gd")
const QbTemple := preload("res://qiblai/qb_temple.gd")
const QbKoraAvenues := preload("res://qiblai/qb_kora_avenues.gd")
const QbCommons := preload("res://qiblai/qb_commons.gd")
const QbGardens := preload("res://qiblai/qb_gardens.gd")
const QbMonasteries := preload("res://qiblai/qb_monasteries.gd")

const Y_KORA := -1896.20
const Y_PRECINCT := -1898.40

var mats: QbMats = null
var root: Node3D = null
var lights: Array = []          # [{"node": Light3D, "day": float, "night": float}]
var wheels: Array = []          # [{"node": Node3D, "speed": float}]
var night_factor := 0.0
var metrics := {}


func build(parent: Node3D, body: StaticBody3D) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	mats = QbMats.new()
	mats.setup_qiblai()

	root = Node3D.new()
	root.name = "SacredPrecinct"
	parent.add_child(root)

	lights.clear()
	wheels.clear()

	var m_temple := QbTemple.build(root, mats, body, Y_KORA, lights, wheels)
	var m_kora := QbKoraAvenues.build(root, mats, body, Y_KORA, Y_PRECINCT, lights, wheels)
	var m_commons := QbCommons.build(root, mats, body, Y_PRECINCT, lights)
	var m_gardens := QbGardens.build_all(root, mats, body, Y_PRECINCT, lights)
	var m_mon := QbMonasteries.build_all(root, mats, body, Y_PRECINCT, lights, wheels)

	var all_probes: Array = []
	all_probes.append_array(m_temple.get("walk_probes", []) as Array)
	all_probes.append_array(m_kora.get("walk_probes", []) as Array)
	all_probes.append_array(m_gardens.get("walk_probes", []) as Array)
	all_probes.append_array(m_mon.get("walk_probes", []) as Array)

	var total_tris := int(m_temple["tris"]) + int(m_kora["tris"]) + int(m_commons["tris"]) + int(m_gardens["tris"]) + int(m_mon["tris"])
	var total_pw := int(m_temple["prayer_wheels"]) + int(m_kora["prayer_wheels"]) + int(m_commons.get("prayer_wheels", 0)) + int(m_mon["prayer_wheels"])

	metrics = {
		"build_ms": Time.get_ticks_msec() - t0,
		"tris": total_tris,
		"temple_tris": int(m_temple["tris"]),
		"kora_avenues_tris": int(m_kora["tris"]),
		"commons_tris": int(m_commons["tris"]),
		"gardens_tris": int(m_gardens["tris"]),
		"monasteries_tris": int(m_mon["tris"]),
		"prayer_wheels": total_pw,
		"rotating_wheels": wheels.size(),
		"lights": lights.size(),
		"prismarch_seats": int(m_temple["prismarch_seats"]),
		"sultan_seat": bool(m_temple["sultan_seat"]),
		"gardens": int(m_gardens["count"]),
		"monasteries": int(m_mon["count"]),
		"monastery_areas": m_mon["areas"],
		"compound_mean_m2": float(m_mon["compound_mean_m2"]),
		"roofed_mean_m2": float(m_mon["roofed_mean_m2"]),
		"compound_max_var_pct": float(m_mon["compound_max_var_pct"]),
		"roofed_max_var_pct": float(m_mon["roofed_max_var_pct"]),
		"missing_textures": mats.missing.duplicate(),
		"walk_probes": all_probes,
	}
	update_time(0.0, 28.0, 10.4)
	print("QbPrecinct built in %d ms: %d tris, %d prayer wheels (%d rotating), %d lights, 8 monasteries (compound %.0f m2 ±%.2f%%, roofed %.0f m2 ±%.2f%%), missing=%s" % [
		int(metrics["build_ms"]), total_tris, total_pw, wheels.size(), lights.size(),
		float(metrics["compound_mean_m2"]), float(metrics["compound_max_var_pct"]),
		float(metrics["roofed_mean_m2"]), float(metrics["roofed_max_var_pct"]),
		str(metrics["missing_textures"]),
	])
	return metrics


## Update real-time hero prayer-wheel rotation & smooth hour-coupled night electrification.
func update_time(dt: float, sun_alt_deg: float, _hour: float) -> void:
	# Smooth transition from dusk (+8 deg) to full night (-4 deg), zero-night-glow sky obeyed!
	night_factor = clampf(1.0 - smoothstep(-4.0, 8.0, sun_alt_deg), 0.0, 1.0)
	if mats != null:
		mats.set_time(night_factor)
	for l_v: Variant in lights:
		var rec: Dictionary = l_v
		var L: Light3D = rec["node"]
		if L == null or not is_instance_valid(L):
			continue
		var e := lerpf(float(rec["day"]), float(rec["night"]), night_factor)
		L.light_energy = e
		L.visible = e > 0.015
	if dt > 0.0:
		for w_v: Variant in wheels:
			var w: Dictionary = w_v
			var nd: Node3D = w["node"]
			if nd != null and is_instance_valid(nd):
				nd.rotate_y(float(w["speed"]) * dt)
