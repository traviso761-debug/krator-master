extends RefCounted
## Kallpamarca materials (settlements/kallpamarca/PLAN.md):
## Reuses GuMaterials (carbonate drystone, ashlar, ichu thatch, lime plaster, water) and adds
## ragbark charcoal heaps, carved honey-stone jars, iron-oxide bloomery metal, and Expedition Muster tents.

const GuMaterials := preload("res://guari/gu_materials.gd")

var mats: Dictionary = {}


func build(repo_root: String) -> Dictionary:
	var gm := GuMaterials.new()
	mats = gm.build(repo_root)

	var charcoal := StandardMaterial3D.new()
	charcoal.albedo_color = Color(0.11, 0.10, 0.09)
	charcoal.roughness = 0.94
	mats["km_charcoal"] = charcoal

	var honey_stone := StandardMaterial3D.new()
	honey_stone.albedo_color = Color(0.72, 0.58, 0.42)
	honey_stone.roughness = 0.72
	mats["km_honey_stone"] = honey_stone

	var honey_seal := StandardMaterial3D.new()
	honey_seal.albedo_color = Color(0.84, 0.56, 0.16)
	honey_seal.roughness = 0.36
	honey_seal.metallic = 0.18
	mats["km_honey_seal"] = honey_seal

	var wool := StandardMaterial3D.new()
	wool.albedo_color = Color(0.86, 0.83, 0.77)
	wool.roughness = 0.90
	wool.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["km_tent_wool"] = wool

	var crimson := StandardMaterial3D.new()
	crimson.albedo_color = Color(0.58, 0.16, 0.14)
	crimson.roughness = 0.88
	crimson.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["km_tent_crimson"] = crimson

	return mats
