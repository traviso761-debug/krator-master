class_name GirderMaterials
extends MavsRefugeMaterials
## True 1:1 World-Metre PBR Material Library for Godot-Native Girder (`Gördar` — Scale Model 5.1
## `px = 1039, py = 869`, `-1,386.4 m` ASL, `1.903 atm`).
##
## Inherits all hyperjungle bark/foliage/water/rain-ripple shaders, UV2 procedural chamfer bevels,
## and the canonical `Tł'aai` (`lore/tongues-of-krator.html`) normal-mapped plaque generator from
## `MavsRefugeMaterials`, while binding Girder's cyclopean Ancient steel-and-concrete ruin textures
## and Javanese/Norse/Beast-Rider Tajug Hall & palisade materials from `settlements/girder/tex/`.


func build_all(repo_root: String) -> void:
	super.build_all(repo_root)

	var gi_dir: String = repo_root + "/settlements/girder/tex"
	if not FileAccess.file_exists(gi_dir + "/pack.json"):
		gi_dir = repo_root + "/godot/data/girder/tex"
	var gi_fams: Dictionary = _read_fams(gi_dir)
	var cat_dir: String = repo_root + "/kits/catalog/tex"
	var cat_fams: Dictionary = _read_fams(cat_dir)

	# 1. Cyclopean Ancient Ruin Materials (`30-storey` Weathering Steel Columns, Girders, X-Braces & Board-Formed Concrete)
	mats["rust_steel"]       = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.60, 2.60), Vector3(0.36, 0.16, 0.085), false, 0.42, 0.88, 0.14, 0.048)
	mats["rust_dark"]        = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.40, 2.40), Vector3(0.24, 0.105, 0.058), false, 0.48, 0.90, 0.14, 0.045)
	mats["rust_warm"]        = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(2.80, 2.80), Vector3(0.46, 0.20, 0.095), false, 0.36, 0.86, 0.14, 0.045)
	mats["rust_rebar"]       = _make_world_pbr(gi_dir, gi_fams, "rust",     Vector2(0.80, 0.80), Vector3(0.30, 0.13, 0.065), false, 0.52, 0.84, 0.08, 0.020)

	mats["concrete_slab"]    = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(3.00, 3.00), Vector3(0.46, 0.44, 0.40), false, 0.02, 0.94, 0.14, 0.042)
	mats["concrete_core"]    = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(2.80, 2.80), Vector3(0.35, 0.34, 0.31), false, 0.02, 0.96, 0.14, 0.040)
	mats["concrete_plinth"]  = _make_world_pbr(gi_dir, gi_fams, "concrete", Vector2(2.60, 2.60), Vector3(0.40, 0.38, 0.35), false, 0.02, 0.95, 0.14, 0.045)

	# 2. Fortified Palisade, Tajug Assembly Hall & Laterite Country Roads
	mats["tarred_stake"]     = _make_world_pbr(gi_dir, gi_fams, "timber",   Vector2(1.60, 2.80), Vector3(0.11, 0.085, 0.068), false, 0.03, 0.92, 0.10, 0.032)
	mats["totem_carved"]     = _make_world_pbr(gi_dir, gi_fams, "timber",   Vector2(1.40, 2.20), Vector3(0.44, 0.18, 0.095), false, 0.05, 0.86, 0.10, 0.036)
	mats["bone_inlay"]       = _make_world_pbr(cat_dir, cat_fams, "bone",   Vector2(1.40, 1.40), Vector3(0.76, 0.71, 0.60), false, 0.04, 0.78, 0.08, 0.028)
	mats["road_laterite"]    = _make_world_pbr(gi_dir, gi_fams, "rock",     Vector2(3.20, 3.20), Vector3(0.38, 0.22, 0.14), false, 0.01, 0.96, 0.16, 0.030)
	mats["paddy_mud"]        = _make_world_pbr(gi_dir, gi_fams, "rock",     Vector2(2.40, 2.40), Vector3(0.18, 0.16, 0.12), true,  0.04, 0.42, 0.10, 0.020)
