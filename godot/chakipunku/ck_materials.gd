extends RefCounted
## Chakipunku materials (settlements/chakipunku/PLAN.md):
## Reuses GuMaterials (carbonate drystone, ashlar, ichu thatch, lime plaster, water) and adds
## crystalline pan-salt blocks, leached nitre brine, sun-bleached oasis ochre, and Dasri striped goat-hair tent cloth.

const GuMaterials := preload("res://guari/gu_materials.gd")

var mats: Dictionary = {}


func build(repo_root: String) -> Dictionary:
	var gm := GuMaterials.new()
	mats = gm.build(repo_root)

	var salt := StandardMaterial3D.new()
	salt.albedo_color = Color(0.95, 0.94, 0.90)
	salt.roughness = 0.62
	mats["ck_salt_crust"] = salt

	var brine := StandardMaterial3D.new()
	brine.albedo_color = Color(0.76, 0.62, 0.56)
	brine.roughness = 0.16
	brine.metallic = 0.08
	mats["ck_nitre_brine"] = brine

	var limestone := StandardMaterial3D.new()
	limestone.albedo_color = Color(0.84, 0.78, 0.66)
	limestone.roughness = 0.84
	mats["ck_oasis_limestone"] = limestone

	var copper := StandardMaterial3D.new()
	copper.albedo_color = Color(0.74, 0.44, 0.24)
	copper.metallic = 0.85
	copper.roughness = 0.30
	mats["ck_copper_trim"] = copper

	var tent_dark := StandardMaterial3D.new()
	tent_dark.albedo_color = Color(0.14, 0.12, 0.11)
	tent_dark.roughness = 0.92
	tent_dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["ck_dasri_black"] = tent_dark

	var tent_stripe := StandardMaterial3D.new()
	tent_stripe.albedo_color = Color(0.68, 0.48, 0.24)
	tent_stripe.roughness = 0.90
	tent_stripe.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["ck_dasri_ochre"] = tent_stripe

	return mats
