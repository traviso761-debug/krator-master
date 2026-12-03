extends RefCounted
## Chakipunku materials (settlements/chakipunku/PLAN.md):
## Reuses GuMaterials (carbonate drystone, ashlar, ichu thatch, lime plaster, water) and adds
## crystalline pan-salt blocks, leached nitre brine, sun-bleached oasis ochre, and Dasri striped goat-hair tent cloth.

const GuMaterials := preload("res://guari/gu_materials.gd")
const KTexWire := preload("res://krator/ktex_wire.gd")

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

	_wire_textures(repo_root)
	return mats


## Texture wiring (tests/texture_wiring_audit.gd): the salt crust, brine, oasis limestone, copper trim and Dasri tents were
## flat colours; bind the Dasri / Longsong / Jimjam / tents PBR sets as world-metre triplanar (flat ones stay only as fallback)
func _wire_textures(repo_root: String) -> void:
	KTexWire.put(mats, "ck_salt_crust", repo_root, "kits/dasri/tex", "halite", Vector3(0.95, 0.94, 0.90), true, {"tile": Vector2(2.0, 2.0), "normal": 0.9})
	KTexWire.put(mats, "ck_nitre_brine", repo_root, "kits/dasri/tex", "halite", Vector3(0.76, 0.62, 0.56), true, {"tile": Vector2(2.4, 2.4), "metal": 0.08, "rough_lift": -0.45, "normal": 0.35})
	KTexWire.put(mats, "ck_oasis_limestone", repo_root, "settlements/longsong/tex", "ashlar", Vector3(0.84, 0.78, 0.66), true, {"tile": Vector2(2.2, 2.2), "normal": 0.9, "macro": 0.08})
	KTexWire.put(mats, "ck_copper_trim", repo_root, "settlements/jimjam/tex", "verdigris", Vector3(0.74, 0.44, 0.24), true, {"tile": Vector2(1.4, 1.4), "metal": 0.85})
	KTexWire.put(mats, "ck_dasri_black", repo_root, "kits/tents/tex", "goat", Vector3(0.80, 0.74, 0.70), false, {"tile": Vector2(1.6, 1.6), "double": true, "normal": 1.0})
	KTexWire.put(mats, "ck_dasri_ochre", repo_root, "kits/dasri/tex", "awning", Vector3(0.68, 0.48, 0.24), true, {"tile": Vector2(2.4, 2.4), "double": true, "normal": 0.8})
