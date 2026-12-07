extends "res://girder/gi_party_mode.gd"
## Pinnacle Rock Confederacy Governance (`KSimWorldPolities.register_pinnacle_rock` + `KSimGovernance`),
## Word-of-Mouth `KNews`, Canonical `params.json` `KCrime` Law (`35 m` arrest reach), `KUnrest`,
## `KTraining`, `KProgressPanel`, and `KGameMode` (`F9`) Party + Ground & 3D Flying Mount Riding (`KMount`)
## for Godot-Native Pinnacle Rock (`Tsé-Íí'áh`).


func _init_polities_news_and_crime() -> void:
	polities = KSimWorldPolities.build_canonical_world()
	governance = KSimWorldPolities.register_pinnacle_rock(polities)

	news = KNewsScript.new()
	news.call("load_data")

	var n0: String = str(news.call("add", {
		"kind": "council",
		"about": "pinnacle_rock",
		"where": "pinnacle_rock",
		"born": 0.0,
		"weight": 0.90,
		"tone": 0.68,
		"official": true,
		"topic": "pinnacle_monsoon_moot",
		"text": "The Wingclaw Host-Chieftain and Posted Quetzal & Nightwing Wings open the Crown Tajug Hall for all eighteen Confederacy bands.",
	}))
	var n1: String = str(news.call("add", {
		"kind": "trade",
		"about": "dasri_shade_oases",
		"where": "south_caravan_market",
		"born": 10.0,
		"weight": 0.80,
		"tone": 0.54,
		"official": true,
		"topic": "shade_oasis_grain_train",
		"text": "Dasri caravaners from Shade Oasis and reserve trains from Talon & Fort Kreia unload grain and salt at the South Stair Fair Ground.",
	}))
	var n2: String = str(news.call("add", {
		"kind": "frontier",
		"about": "painted_men_bands",
		"where": "north_gorge_march",
		"born": 22.0,
		"weight": 0.74,
		"tone": -0.58,
		"urgent": true,
		"topic": "painted_men_watch",
		"text": "Wingclaw archaeopteryx scouts from the North Rim Fins report Painted-Men war-smoke ten kilometres beyond the Red Stacks.",
	}))

	news.call("learn", "named_wingclaw_host_chief", n0, 30.0)
	news.call("learn", "named_shade_dasri_factor", n1, 30.0)
	news.call("learn", "named_quetzal_wing_commander", n2, 30.0)
	news.call("exchange", "named_wingclaw_host_chief", "named_moot_broker", 35.0, 2)

	crime = KCrimeScript.new(20261207, {})
	unrest_bowl = KUnrestScript.new()
	unrest_bowl.set("pushback", 1.42)
	unrest_bowl.set("goodwill", 0.22)

	if sim_layer != null:
		sim_layer.set("party_mode_ref", self)
		if sim_layer.has_signal("container_theft_attempted") and not sim_layer.is_connected("container_theft_attempted", _on_container_theft):
			sim_layer.connect("container_theft_attempted", _on_container_theft)


func ground_height_at(x: float, z: float) -> float:
	if layout != null:
		var mr: float = float(layout.call("mesa_norm_r", x, z))
		if mr <= 0.99:
			return float(layout.call("mesa_surface_y", x, z))
	if terrain_trees != null and layout != null:
		return float(terrain_trees.call("height_at", layout, x, z))
	if layout != null:
		return float(layout.call("terrain_h", x, z))
	return 28.0


func _init_party_and_mounts() -> void:
	super._init_party_and_mounts()
	# Reposition party & mounts on The Crown Plaza (`(0, 250, -225)`) facing North toward the Crown Tajug Hall & Garden Spires!
	var start_p := Vector3(0.0, 250.05, -225.0)
	if party != null:
		var mems: Array = party.get("members")
		for mi: int in range(mems.size()):
			var m_n: Node3D = mems[mi]
			m_n.position = start_p + Vector3(float(mi - 1) * 1.8, 0.0, float(mi % 2) * 1.2)
	for km_i: int in range(mounts.size()):
		var km: KMount = mounts[km_i]
		if km != null and km.creature != null:
			km.creature.position = start_p + Vector3(4.5 + float(km_i) * 3.8, 0.0, 3.0)
	if training != null and training.get("stations") is Array:
		var sts: Array = training.get("stations")
		for ti_s: int in range(sts.size()):
			if sts[ti_s] is Dictionary and (sts[ti_s] as Dictionary).get("node") is Node3D:
				((sts[ti_s] as Dictionary)["node"] as Node3D).position = Vector3(-28.0 + float(ti_s) * 5.2, 250.02, -382.0)
	_place_party_camera(1.0)
