extends RefCounted
## Qoripata materials (settlements/qoripata/PLAN.md):
## Extends GuMaterials (carbonate drystone, ashlar, ichu thatch, painted lime, khipu friezes, water) and adds
## burnished Apu-sweat silver inlay, dark galena/charcoal slag, glowing blowpipe furnace embers, and camp canvas.

const GuMaterials := preload("res://guari/gu_materials.gd")

var mats: Dictionary = {}


func build(repo_root: String) -> Dictionary:
	var gm := GuMaterials.new()
	mats = gm.build(repo_root)

	var silver := StandardMaterial3D.new()
	silver.albedo_color = Color(0.84, 0.86, 0.90)
	silver.metallic = 0.92
	silver.roughness = 0.22
	mats["qp_silver_inlay"] = silver

	var slag := StandardMaterial3D.new()
	slag.albedo_color = Color(0.11, 0.11, 0.13)
	slag.metallic = 0.18
	slag.roughness = 0.85
	mats["qp_slag_dark"] = slag

	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.95, 0.44, 0.10)
	ember.emission_enabled = true
	ember.emission = Color(0.96, 0.42, 0.08)
	ember.emission_energy_multiplier = 2.6
	mats["qp_ember_glow"] = ember

	var t_char := StandardMaterial3D.new()
	t_char.albedo_color = Color(0.14, 0.13, 0.12)
	t_char.roughness = 0.92
	t_char.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["qp_tent_charcoal"] = t_char

	var t_ochre := StandardMaterial3D.new()
	t_ochre.albedo_color = Color(0.66, 0.46, 0.18)
	t_ochre.roughness = 0.88
	t_ochre.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["qp_tent_ochre"] = t_ochre

	return mats
