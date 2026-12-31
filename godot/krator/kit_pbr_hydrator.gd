extends RefCounted
## Universal 1K-PBR Cultural Kit Hydrator & 8-Point Hillside Terrace Seater (`godot/krator/kit_pbr_hydrator.gd`).
##
## Packed `godot/data/kits/<kit>.glb` files store `"fam"` and `"lib"` surface metadata in GLTF `materials[i].extras`
## and `<kit>.glb.json` without embedded textures: the maps are the kit's own pack (`kits/<kit>/tex`, git LFS).
## Since 2026-12-23 a kit's surfaces take THAT pack, through the towns' route (KratorMultikitCity's upgrade: the family's
## maps, scale, tint, tangents and vertex colours). Before, every family was mapped by name to a rough stand-in (silver on
## banded ironstone, plaid on carved bark) and the vertex colours were lost. The table below is what is left for
## glass, glow, leaves and water, and for a kit whose pack is missing. KRATOR_TEXWIRE=0 draws the old way (before shots).
## The table maps every `(fam, lib)` across all Krator cultural kits (`painted-men`, `korona`, `spider-lake`,
## `coyote`, `beast-riders`, `yuni`, `vrivolci`, `talovolci`, `tents`, `locus`, `iziz-vernacular`, `post-apoc`)
## onto verified hydrated 1K-PBR `core/materials/library/*` `StandardMaterial3D` sets (`0` plain-white opaque surfaces,
## `0` emissive glow, `0` clearcoat), and seats instantiated buildings onto uneven terrain with 8-point
## `HillsideTerracePlinth` foundations.

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")


static func repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


static func load_runtime_glb_cached(rel_res: String, cache: Dictionary) -> Node3D:
	if cache.has(rel_res):
		var c := cache[rel_res] as Node3D
		return c.duplicate() if c != null else null
	var abs_p := ProjectSettings.globalize_path(rel_res)
	if not FileAccess.file_exists(abs_p):
		cache[rel_res] = null
		return null
	var eff_p := KratorCook.resolve_lfs_path(abs_p)
	if not FileAccess.file_exists(eff_p) or FileAccess.get_size(eff_p) < 512:
		cache[rel_res] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(eff_p, st) != OK:
		cache[rel_res] = null
		return null
	preload("res://krator/glb_tex_share.gd").share_file(st, eff_p)
	var sc := doc.generate_scene(st) as Node3D
	if sc != null:
		var stk: Array[Node] = [sc]
		while not stk.is_empty():
			var cn: Node = stk.pop_back()
			if cn is MeshInstance3D:
				var mi := cn as MeshInstance3D
				var nl := mi.name.to_lower()
				if nl.ends_with("-convcolonly") or nl.ends_with("-colonly") or nl.contains("_convcolonly"):
					mi.visible = false
				elif mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						var sm := mi.mesh.surface_get_material(si)
						if sm is StandardMaterial3D:
							(sm as StandardMaterial3D).emission_enabled = false
			for ch: Node in cn.get_children():
				stk.append(ch)
	cache[rel_res] = sc
	return sc.duplicate() if sc != null else null


static func load_tex_cached(abs_path: String, cache: Dictionary, role := "") -> Texture2D:
	if cache.has(abs_path):
		return cache[abs_path]
	if not FileAccess.file_exists(abs_path):
		cache[abs_path] = null
		return null
	var eff_path := KratorCook.resolve_lfs_path(abs_path)
	if FileAccess.get_size(eff_path) < 512:
		cache[abs_path] = null
		return null
	var eff_role := role
	if eff_role == "":
		var fn := abs_path.get_file().to_lower()
		if fn.contains("normal") or fn.contains("_nrm") or fn.contains(".nrm") or fn.ends_with("_n.png") or fn.ends_with("_n.jpg") or fn.ends_with("_n.webp"):
			eff_role = "normal"
		elif fn.contains("rough") or fn.contains("orm") or fn.contains("metal") or fn.contains("ao.") or fn.contains("_ao"):
			eff_role = "data"
		else:
			eff_role = "albedo"
	var tex := KratorCook.texture_file(eff_path, eff_role)
	cache[abs_path] = tex
	return tex


static func _resolve_spec(fam_raw: String, lib_raw: String) -> Array:
	# Returns `[hydrated_lib_folder, albedo_tint, roughness, metallic, triplanar_uv_scale]`
	var f := fam_raw.strip_edges()
	var fl := f.to_lower()
	var ll := lib_raw.strip_edges().to_lower()

	# 1. Exact cultural & lithological specialty mappings (Painted Men, Hum, Spider Lake, Coyote, Beast Riders, Yuni, Vrivolci)
	# 0b. Yeti Pycrete, Snow/Ice, Soapstone & Dilihan Brick/Terracotta/Gilt Families (Wave 6)
	# + Western Region Cultural Families (Wave 7: Hayrant, Farside Eternian, Hueru-Kuran, Dzagh-Vardzi, Hush-Kin, Timpar-Kuran, Dalab)
	# + NW Ultramafic-Foredeep Cultural Families (Wave 8: Arcoforte, Shore-Kin, Fleet-Born, Kulaneva)
	if fl in ["serpentinite", "dunite"]:
		var c_sp := Color(0.18, 0.30, 0.24) if fl == "serpentinite" else Color(0.32, 0.38, 0.26)
		return ["rock.serpentinite", c_sp, 0.78, 0.02, 0.48]
	if fl in ["brucite", "limewash", "kura", "afshell", "salt"]:
		return ["rock.marble.white", Color(0.88, 0.89, 0.90), 0.78, 0.0, 0.48]
	if fl in ["pillowbasalt", "pumice", "sootstone", "coal"]:
		var c_cb := Color(0.15, 0.15, 0.17) if fl in ["coal", "sootstone"] else (Color(0.62, 0.60, 0.56) if fl == "pumice" else Color(0.24, 0.25, 0.27))
		return ["rock.basalt.pillow", c_cb, 0.84, 0.0, 0.50]
	if fl in ["laterite", "kilnbrick"]:
		return ["rock.laterite", Color(0.66, 0.30, 0.20), 0.85, 0.0, 0.48]
	if fl in ["paktong", "nickel", "valgevask", "salvage"]:
		return ["rock.ironstone.banded", Color(0.68, 0.71, 0.69), 0.52, 0.44, 0.64]
	if fl in ["copper", "copperore", "afbronze", "brass"]:
		var c_cp := Color(0.68, 0.42, 0.26) if fl in ["copper", "copperore"] else Color(0.64, 0.50, 0.28)
		return ["rock.basalt.oxidised", c_cp, 0.56, 0.38, 0.60]
	if fl in ["amber"]:
		return ["bark.amber", Color(0.84, 0.54, 0.16), 0.52, 0.04, 0.72]
	if fl in ["cobalt", "afglaze", "afaccent"]:
		var c_cb2 := Color(0.20, 0.38, 0.66) if fl == "cobalt" else Color(0.24, 0.56, 0.54)
		return ["rock.marble012", c_cb2, 0.56, 0.04, 0.62]
	if fl in ["afconc", "afpave", "afsoffit"]:
		return ["rock.hewn.drillmarked", Color(0.74, 0.72, 0.68), 0.82, 0.0, 0.46]
	if fl in ["aftimber", "araucaria", "casuarina", "ohia", "mangrove", "darkcedar"]:
		var c_aw := Color(0.42, 0.30, 0.22) if fl in ["darkcedar", "mangrove", "ohia"] else Color(0.54, 0.40, 0.27)
		return ["bark.araucaria", c_aw, 0.85, 0.0, 0.66]
	if fl in ["tarmangrove", "bitumen"]:
		return ["wood.tarred", Color(0.18, 0.16, 0.15), 0.82, 0.02, 0.64]
	if fl in ["byssus", "catechu", "catechutrim"]:
		var c_by := Color(0.76, 0.58, 0.24) if fl == "byssus" else Color(0.56, 0.26, 0.18)
		return ["cloth.silk", c_by, 0.74, 0.04, 0.88]
	if fl in ["pandanus", "netting"]:
		return ["bark.coir", Color(0.74, 0.64, 0.44), 0.88, 0.0, 0.74]
	if fl in ["rayhide", "sharkhide", "gutskin", "pelt"]:
		return ["skin.marine", Color(0.36, 0.40, 0.42), 0.78, 0.0, 0.78]
	if fl in ["shellchime"]:
		return ["bone.horn", Color(0.86, 0.84, 0.80), 0.64, 0.04, 0.84]
	if fl in ["afturf", "foliage"]:
		return ["bark.mossy", Color(0.26, 0.46, 0.24), 0.88, 0.0, 0.60]
	if fl in ["water"]:
		return ["rock.cut.polished", Color(0.20, 0.46, 0.52), 0.42, 0.04, 0.60]
	if fl in ["formblack"]:
		return ["bark.carved", Color(0.14, 0.14, 0.16), 0.78, 0.0, 0.72]
	if fl in ["formred", "plaid", "kilim", "dreliefrd", "dbanner", "vpbanner"]:
		return ["bark.carved", Color(0.66, 0.21, 0.17), 0.80, 0.0, 0.74]
	if fl in ["formteal", "formcrest", "formcrestb", "nauticalcrest", "nauticalcrestb", "cyberform", "cyberformb", "cyberformc", "drelieftq", "dturqglaze"]:
		return ["bark.carved", Color(0.20, 0.52, 0.46), 0.76, 0.0, 0.74]
	if fl in ["inau", "attus", "matting", "puya"]:
		return ["bark.coir", Color(0.82, 0.76, 0.62), 0.88, 0.0, 0.75]
	if fl in ["tuff", "tuffpolished", "dbancoe", "vpbanco", "drammed"]:
		return ["rock.sandstone_blocks_04", Color(0.78, 0.54, 0.39), 0.82, 0.0, 0.46]
	if fl in ["quartz", "alabaster", "crystal", "hushwhite", "kanopiwhite", "white", "shellrender"]:
		return ["rock.marble.white", Color(0.85, 0.85, 0.87), 0.72, 0.04, 0.48]
	if fl in ["nephrite", "chimenephrite", "chime", "malachite", "turq"]:
		return ["rock.marble012", Color(0.22, 0.58, 0.44), 0.68, 0.04, 0.56]
	if fl in ["glaze", "dglaze"]:
		return ["rock.marble012", Color(0.58, 0.74, 0.68), 0.56, 0.04, 0.64]
	if fl in ["cyberchassis", "cyberchassisb", "gunmetal", "titanium", "kanopialloy", "hushalloy", "silver", "lead"]:
		return ["rock.ironstone.banded", Color(0.46, 0.49, 0.53), 0.58, 0.40, 0.62]
	if fl in ["whalebone", "ivory", "baleen", "antler"]:
		return ["bone.horn", Color(0.84, 0.80, 0.71), 0.74, 0.0, 0.82]
	if fl in ["kelp"]:
		return ["bark.mossy", Color(0.32, 0.36, 0.18), 0.86, 0.0, 0.68]
	if fl in ["block", "blockb", "blockc", "blockd", "blocke", "frieze", "faces", "maze", "mazeb", "mazec", "screenb", "sign"]:
		return ["rock.hewn.drillmarked", Color(0.71, 0.68, 0.63), 0.84, 0.0, 0.48]
	if fl in ["loess", "silt", "potash", "soda", "efflor", "sulphur"]:
		var c_ls := Color(0.76, 0.66, 0.48) if fl != "sulphur" else Color(0.78, 0.70, 0.24)
		return ["rock.loess", c_ls, 0.90, 0.0, 0.46]
	if fl in ["cypress", "totemwood", "totem", "totemb", "planks", "driftwood", "timber", "silverwood"]:
		var c_cy := Color(0.56, 0.32, 0.22) if fl in ["cypress", "totemwood", "totem", "totemb"] else (Color(0.64, 0.62, 0.58) if fl == "silverwood" else Color(0.48, 0.36, 0.25))
		return ["bark.whorled", c_cy, 0.85, 0.0, 0.66]
	if fl in ["cassiterite", "onyx", "dobsidian", "kaen", "tarwood"]:
		return ["rock.basalt.polygonal", Color(0.20, 0.19, 0.19), 0.76, 0.06, 0.58]
	if fl in ["colbasalt", "columnar", "megabreccia", "slatewall"]:
		return ["rock.megabreccia", Color(0.42, 0.43, 0.45), 0.85, 0.0, 0.44]
	if fl in ["pycrete", "course", "pycreteold"] or ll.find("pycrete") >= 0:
		return ["rock.gypsum.bedded", Color(0.74, 0.81, 0.86), 0.72, 0.0, 0.52]
	if fl in ["snow", "snowcap"] or ll.find("snow") >= 0:
		return ["rock.gypsum.bedded", Color(0.87, 0.90, 0.94), 0.84, 0.0, 0.48]
	if fl == "ice" or ll.find("ice.lake") >= 0:
		return ["rock.cut.polished", Color(0.64, 0.80, 0.90), 0.36, 0.04, 0.60]
	if fl == "soap" or ll.find("soapstone") >= 0:
		return ["rock.basalt.polygonal", Color(0.38, 0.42, 0.40), 0.74, 0.0, 0.65]
	if fl in ["muskox", "caribou", "hidecap", "felt"] or ll.find("qiviut") >= 0 or ll.find("felt") >= 0:
		return ["fur.yak", Color(0.44, 0.34, 0.25), 0.88, 0.0, 0.80]
	if fl == "turfcap":
		return ["bark.mossy", Color(0.34, 0.44, 0.24), 0.90, 0.0, 0.58]
	if fl == "birch":
		return ["bark.birch.white", Color(0.83, 0.79, 0.73), 0.84, 0.0, 0.70]
	if fl == "larch":
		return ["bark.whorled", Color(0.54, 0.38, 0.24), 0.84, 0.0, 0.65]
	if fl in ["dlbrick", "dlbrickdeep", "dlbrickband", "dllaterite", "bandbrick", "brickdeep", "dometerracotta", "dltile"]:
		return ["rock.laterite", Color(0.70, 0.38, 0.25), 0.84, 0.0, 0.50]
	if fl in ["dlbrickochre", "brickyellow"]:
		return ["rock.sandstone_blocks_04", Color(0.78, 0.62, 0.38), 0.84, 0.0, 0.46]
	if fl == "domeslate":
		return ["bark.wavy.slate", Color(0.32, 0.36, 0.42), 0.76, 0.0, 0.56]
	if fl == "dlmortar":
		return ["rock.loess", Color(0.80, 0.76, 0.68), 0.88, 0.0, 0.50]
	if fl in ["dlgilt", "domegold"]:
		return ["rock.cut.polished", Color(0.80, 0.64, 0.26), 0.54, 0.42, 0.65]

	if fl == "handstencil" or ll.find("handstencils.b") == -1 and ll.find("handstencils") >= 0:
		return ["rock.danxia.handstencils", Color(0.92, 0.86, 0.80), 0.86, 0.0, 0.52]
	if fl == "handstencilb" or ll.find("handstencils.b") >= 0:
		return ["rock.danxia.handstencils.b", Color(0.92, 0.86, 0.80), 0.86, 0.0, 0.52]
	if fl == "celadoniteteal" or fl == "jade" or fl == "celadon" or ll.find("amazonite") >= 0 or ll.find("nephrite") >= 0:
		return ["rock.marble012", Color(0.28, 0.62, 0.54), 0.72, 0.0, 0.58]
	if fl == "obsidian" or ll.find("obsidian") >= 0:
		return ["rock.megabreccia.polished", Color(0.11, 0.12, 0.14), 0.42, 0.08, 0.55]
	if fl in ["danxia", "navajo", "pantile"] or ll.find("bedded.red") >= 0 or ll.find("navajo") >= 0:
		return ["rock.sandstone.bedded.red", Color(0.76, 0.40, 0.26), 0.86, 0.0, 0.42]
	if fl in ["danxiabuff", "danxiacut", "ashlar"] or ll.find("sandstone") >= 0:
		return ["rock.sandstone_blocks_04", Color(0.78, 0.66, 0.50), 0.84, 0.0, 0.40]
	if fl == "badland" or ll.find("badland") >= 0:
		return ["rock.badland.bedded", Color(0.78, 0.56, 0.48), 0.88, 0.0, 0.36]
	if fl in ["bentonite", "adobe", "render", "roof", "f_adobe", "lime", "plaster", "daub", "plain"] or ll.find("adobe") >= 0 or ll.find("banco") >= 0 or ll.find("plaster") >= 0:
		var c_ad := Color(0.78, 0.67, 0.54)
		if fl == "lime" or fl == "plaster":
			c_ad = Color(0.85, 0.81, 0.74)
		elif fl in ["adobe", "f_adobe", "render"]:
			c_ad = Color(0.74, 0.55, 0.40)
		return ["rock.loess", c_ad, 0.90, 0.0, 0.46]
	if fl in ["mosaic", "paintcol", "paintbw", "relief", "dalabfret"] or ll.find("trencadis") >= 0 or ll.find("mosaic") >= 0 or ll.find("yuni/") >= 0:
		var c_mo := Color(0.78, 0.66, 0.48)
		if fl == "paintcol":
			c_mo = Color(0.32, 0.58, 0.76)
		elif fl == "paintbw":
			c_mo = Color(0.76, 0.73, 0.68)
		return ["rock.marble012", c_mo, 0.76, 0.0, 0.62]
	if fl in ["carve", "paint", "ogham", "triskele"] or ll.find("hum-carving") >= 0:
		return ["bark.carved", Color(0.56, 0.52, 0.46), 0.82, 0.0, 0.72]
	if fl in ["basalt", "f_chaosstone"] or ll.find("basalt") >= 0:
		return ["rock.basalt.polygonal", Color(0.35, 0.36, 0.39), 0.84, 0.0, 0.42]
	if fl in ["dolomite", "marble"] or ll.find("marble") >= 0:
		return ["rock.marble.white", Color(0.84, 0.82, 0.78), 0.76, 0.0, 0.44]
	if fl == "schist" or ll.find("schist") >= 0 or ll.find("skarn") >= 0:
		return ["rock.skarn.banded", Color(0.36, 0.52, 0.42), 0.82, 0.0, 0.44]
	if fl in ["ironstone", "brick", "brickband", "clay", "ceramic", "f_ceramic"] or ll.find("terracotta") >= 0 or ll.find("ceramic") >= 0:
		return ["rock.laterite", Color(0.68, 0.38, 0.26), 0.85, 0.0, 0.52]
	if fl in ["concreteb", "concretew"]:
		return ["rock.megabreccia", Color(0.64, 0.63, 0.60), 0.86, 0.0, 0.42]
	if fl in ["cobble", "gravel"] or ll.find("cobble") >= 0 or ll.find("gravel") >= 0:
		return ["rock.rock_wall_11", Color(0.56, 0.53, 0.49), 0.88, 0.0, 0.50]
	if fl in ["paving", "slab", "chiselled", "stone"] or ll.find("chiselled") >= 0 or ll.find("flagstone") >= 0 or ll.find("corbel") >= 0:
		return ["rock.hewn.drillmarked", Color(0.66, 0.62, 0.56), 0.84, 0.0, 0.44]
	if fl in ["rubble", "rubblek", "rock", "granite"]:
		return ["rock.old_stone_wall", Color(0.64, 0.60, 0.55), 0.88, 0.0, 0.40]
	if fl in ["earth", "ash", "f_ash", "guano"] or ll.find("peat") >= 0 or ll.find("ash") >= 0 or ll.find("floor.packed") >= 0:
		var c_ea := Color(0.44, 0.36, 0.28)
		if fl in ["ash", "f_ash"]:
			c_ea = Color(0.26, 0.25, 0.24)
		elif fl == "guano":
			c_ea = Color(0.74, 0.72, 0.64)
		return ["rock.ground111", c_ea, 0.92, 0.0, 0.48]

	# 2. Woods, barks, bamboo, thatch, reed & wicker
	if fl == "lacquer" or fl == "ebony" or ll.find("lacquer") >= 0:
		var c_lq := Color(0.54, 0.15, 0.13) if (fl == "lacquer" or ll.find("crimson") >= 0) else Color(0.18, 0.14, 0.12)
		return ["bark.carved", c_lq, 0.60, 0.04, 0.70]
	if fl == "bamboo" or ll.find("bamboo") >= 0:
		return ["bark.bamboo.green", Color(0.54, 0.62, 0.36), 0.76, 0.0, 0.80]
	if fl == "cork" or ll.find("cork") >= 0:
		return ["bark.cork", Color(0.58, 0.38, 0.25), 0.88, 0.0, 0.68]
	if fl == "curedbark" or ll.find("paperbark") >= 0:
		return ["bark.birch.white", Color(0.78, 0.72, 0.62), 0.86, 0.0, 0.68]
	if fl in ["bunchgrass", "thatch", "shingle", "herbbundle", "reed"] or ll.find("thatch") >= 0 or ll.find("reed") >= 0 or ll.find("shingle") >= 0:
		return ["bark.coir", Color(0.70, 0.58, 0.36), 0.91, 0.0, 0.66]
	if fl in ["wicker", "rope", "lash"] or ll.find("rope") >= 0 or ll.find("braided") >= 0:
		return ["bark.cord.braided", Color(0.66, 0.52, 0.34), 0.86, 0.0, 0.88]
	if fl in ["slate"] or ll.find("slate") >= 0:
		return ["bark.wavy.slate", Color(0.34, 0.37, 0.42), 0.78, 0.0, 0.56]
	if fl in ["tarred", "dark", "glow", "glowmat", "ember", "bulb"] or ll.find("char") >= 0:
		return ["bark.char", Color(0.24, 0.21, 0.19), 0.88, 0.0, 0.65]
	if fl in ["canyonoak", "oak", "plank", "floor", "cedar", "mahogany", "carvedwood", "carved", "endgrain", "bark", "f_bark"] or ll.find("wood") >= 0 or ll.find("plank") >= 0 or ll.find("bark") >= 0 or ll.find("cedar") >= 0:
		var c_wd := Color(0.48, 0.35, 0.23)
		if fl in ["cedar", "mahogany", "endgrain"]:
			c_wd = Color(0.52, 0.31, 0.21)
		return ["bark.whorled", c_wd, 0.85, 0.0, 0.65]

	# 3. Silk, cloth, hide, feathers, bone, chitin & organic foliage
	if fl in ["linen", "cocoon"] or ll.find("golden_cable") >= 0 or ll.find("silk") >= 0:
		var c_sk := Color(0.84, 0.70, 0.34) if ll.find("golden") >= 0 else Color(0.84, 0.80, 0.72)
		return ["cloth.silk", c_sk, 0.64, 0.06, 0.95]
	if fl in ["cloth", "f_cloth", "canvas", "tarp", "brclotha", "brocade", "jacquard", "tartan"] or ll.find("cloth") >= 0 or ll.find("fabric") >= 0 or ll.find("canvas") >= 0:
		var c_cl := Color(0.76, 0.70, 0.58)
		if fl in ["brocade", "tartan", "brclotha"]:
			c_cl = Color(0.66, 0.26, 0.22)
		elif fl == "tarp":
			c_cl = Color(0.36, 0.44, 0.40)
		return ["surface.fleece", c_cl, 0.88, 0.0, 0.90]
	if fl in ["hide"] or ll.find("hide") >= 0 or ll.find("leather") >= 0:
		return ["fur.yak", Color(0.52, 0.38, 0.27), 0.86, 0.0, 0.80]
	if fl in ["feather", "featherwarm"] or ll.find("feather") >= 0:
		var c_fe := Color(0.20, 0.56, 0.48) if fl == "feather" else Color(0.78, 0.44, 0.22)
		return ["wool.fleece.soft", c_fe, 0.82, 0.0, 0.95]
	if fl in ["bone", "f_bone"] or ll.find("bone") >= 0 or ll.find("horn") >= 0 or ll.find("antler") >= 0 or ll.find("skull") >= 0:
		return ["bone.horn", Color(0.85, 0.80, 0.70), 0.72, 0.0, 0.85]
	if fl in ["chitin", "f_carapace"] or ll.find("chitin") >= 0:
		return ["organic.chitin", Color(0.24, 0.20, 0.17), 0.62, 0.06, 0.90]
	if fl in ["leafy", "turf", "fungus"] or ll.find("moss") >= 0 or ll.find("lichen") >= 0:
		return ["bark.mossy", Color(0.30, 0.48, 0.22), 0.90, 0.0, 0.60]

	# 4. Metals (bronze, verdigris, gold, iron, rust, corrugated)
	if fl in ["bronzepatina", "verdigris"] or ll.find("verdigris") >= 0:
		return ["rock.skarn.banded", Color(0.30, 0.56, 0.46), 0.66, 0.26, 0.65]
	if fl in ["bronze", "bronzecast", "f_bronze", "f_brass"] or ll.find("bronze") >= 0 or ll.find("brass") >= 0:
		return ["rock.basalt.oxidised", Color(0.58, 0.44, 0.25), 0.58, 0.34, 0.60]
	if fl == "gold" or ll.find("gold") >= 0:
		return ["rock.cut.polished", Color(0.80, 0.64, 0.26), 0.54, 0.42, 0.65]
	if fl in ["rust"] or ll.find("rust") >= 0:
		return ["rock.laterite", Color(0.54, 0.28, 0.18), 0.80, 0.22, 0.60]
	if fl in ["iron", "metal", "corrugate"] or ll.find("metal") >= 0 or ll.find("iron") >= 0:
		return ["rock.ironstone.banded", Color(0.38, 0.39, 0.42), 0.64, 0.36, 0.60]

	# 5. Deterministic textured stone/earth fallback so ZERO opaque surfaces ever stay plain white!
	return ["rock.old_stone_wall", Color(0.68, 0.62, 0.54), 0.86, 0.0, 0.46]


static func _make_surface_material(fam_raw: String, lib_raw: String, repo: String, tex_fn: Callable, mat_cache: Dictionary) -> Material:
	var fl := fam_raw.strip_edges().to_lower()
	var ll := lib_raw.strip_edges().to_lower()
	if fl in ["paneclear", "panelit", "panesmoked", "panefrosted", "seaglass", "kglass", "warmpane", "glass", "izglass", "darkglass"] or ll.find("glass") >= 0:
		var gk := "__glass__"
		if mat_cache.has(gk):
			return mat_cache[gk]
		var gm := StandardMaterial3D.new()
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.albedo_color = Color(0.20, 0.26, 0.30, 0.62)
		gm.roughness = 0.36
		gm.metallic = 0.08
		gm.metallic_specular = 0.22
		gm.emission_enabled = false
		gm.clearcoat_enabled = false
		mat_cache[gk] = gm
		return gm

	var spec := _resolve_spec(fam_raw, lib_raw)
	var key := "%s|%s|%.2f|%.2f" % [str(spec[0]), (spec[1] as Color).to_html(false), float(spec[2]), float(spec[3])]
	if mat_cache.has(key):
		return mat_cache[key]

	var lib_base := repo + "/core/materials/library/" + str(spec[0])
	var sm := OhSereneFauna.make_pbr(
		lib_base, tex_fn, spec[1] as Color, float(spec[2]), float(spec[3]),
		Vector3.ONE * float(spec[4]), true
	)
	sm.emission_enabled = false
	sm.clearcoat_enabled = false
	if sm.metallic < 0.1:
		sm.metallic_specular = 0.14
	mat_cache[key] = sm
	return sm


## what the last load_hydrated_kit's upgrade did (families, detailed, unmatched, dirs): tests/kit_textures_test.gd
static var last_report := {}


static func load_hydrated_kit(kit_name: String, repo: String, tex_fn: Callable, mat_cache: Dictionary) -> Dictionary:
	## Loads `res://data/kits/<kit_name>.glb` (`GLTFDocument`), binds hydrated 1K-PBR materials onto
	## 100% of surfaces, and returns `{proto_key: Node3D}` (both exact `"foo#0"` and base `"foo"` keys).
	var out_protos: Dictionary = {}
	var kit_res := "res://data/kits/" + kit_name + ".glb"
	var json_res := kit_res + ".json"
	var kit_abs := ProjectSettings.globalize_path(kit_res)
	if not FileAccess.file_exists(kit_abs) or FileAccess.get_file_as_bytes(kit_abs).size() < 1024:
		return out_protos

	var meta_protos: Dictionary = {}
	var tex_rel := ""
	if FileAccess.file_exists(json_res):
		var md = KData.read_json(json_res)
		if md is Dictionary:
			tex_rel = str((md as Dictionary).get("texDir", ""))
		if md is Dictionary and md.get("prototypes") is Dictionary:
			meta_protos = md["prototypes"]

	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(kit_abs, st) != OK:
		return out_protos
	preload("res://krator/glb_tex_share.gd").share_file(st, kit_abs)

	var swap: Dictionary = {}
	var gmats: Array = st.json.get("materials", [])
	var imported: Array = st.get_materials()
	var prefix := kit_name + "."
	for i_m: int in range(mini(gmats.size(), imported.size())):
		var imp = imported[i_m]
		if imp == null:
			continue
		var gmat: Dictionary = gmats[i_m]
		var ex: Dictionary = gmat.get("extras", {}) if gmat.get("extras") is Dictionary else {}
		var fam := str(ex.get("fam", ""))
		var lib := str(ex.get("lib", ""))
		var mname := str(gmat.get("name", ""))
		if fam == "" and mname != "":
			fam = mname.trim_prefix(prefix)
		swap[imp] = _make_surface_material(fam, lib, repo, tex_fn, mat_cache)

	var fallback_mat := _make_surface_material("rubble", "rock.old_stone_wall", repo, tex_fn, mat_cache)
	var scene_root := doc.generate_scene(st)
	if scene_root == null:
		return out_protos
	last_report = {}
	if OS.get_environment("KRATOR_TEXWIRE") != "0":
		var dirs := KratorMultikitCity.tex_dirs_of(repo, kit_name, tex_rel)
		last_report = KratorMultikitCity._upgrade_kit_scene_materials(scene_root, st, dirs, repo, kit_name)
		last_report.erase("_fams")
		last_report["dirs"] = dirs

	var holder: Node = scene_root
	if scene_root.get_child_count() == 1 and scene_root.get_child(0).get_child_count() >= 1:
		holder = scene_root.get_child(0)

	for ch: Node in holder.get_children():
		if not (ch is Node3D) or _is_collision_proxy_name(str(ch.name)):
			continue
		holder.remove_child(ch)
		var raw_nm := str(ch.name)
		var pname := raw_nm.replace("__v", "#")
		var pmeta: Dictionary = meta_protos.get(pname, {}) if meta_protos.get(pname) is Dictionary else {}
		var psurfs: Array = pmeta.get("surfaces", []) if pmeta.get("surfaces") is Array else []
		_rebind_node_materials(ch, swap, psurfs, repo, tex_fn, mat_cache, fallback_mat)
		out_protos[raw_nm] = ch
		out_protos[pname] = ch
		var hash_idx := pname.find("#")
		if hash_idx > 0:
			var base_nm := pname.substr(0, hash_idx)
			if not out_protos.has(base_nm):
				out_protos[base_nm] = ch
	scene_root.free()
	return out_protos


static func _is_collision_proxy_name(nm: String) -> bool:
	var low := nm.strip_edges().to_lower()
	return low.ends_with("-convcolonly") or low.ends_with("-colonly") or low.find("-convcolonly") >= 0 or low.find("-colonly") >= 0


static func _strip_collision_proxy_nodes(n: Node) -> void:
	var to_remove: Array[Node] = []
	for c: Node in n.get_children():
		if _is_collision_proxy_name(str(c.name)):
			to_remove.append(c)
		else:
			_strip_collision_proxy_nodes(c)
	for dead: Node in to_remove:
		n.remove_child(dead)
		dead.free()


static func _sanitize_embedded_node_materials(n: Node, fallback_mat: Material) -> void:
	_strip_collision_proxy_nodes(n)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override is StandardMaterial3D:
			var mo := mi.material_override as StandardMaterial3D
			mo.emission_enabled = false
			mo.clearcoat_enabled = false
			mo.roughness = maxf(mo.roughness, 0.44)
		if mi.mesh != null:
			for s_i: int in range(mi.mesh.get_surface_count()):
				var cur_m := mi.get_surface_override_material(s_i)
				if cur_m == null:
					cur_m = mi.mesh.surface_get_material(s_i)
				if cur_m is StandardMaterial3D:
					var sm := cur_m as StandardMaterial3D
					sm.emission_enabled = false
					sm.clearcoat_enabled = false
					sm.roughness = maxf(sm.roughness, 0.44)
					if sm.metallic < 0.12:
						sm.metallic_specular = 0.14
				elif cur_m == null and fallback_mat != null:
					mi.mesh.surface_set_material(s_i, fallback_mat)
					mi.set_surface_override_material(s_i, fallback_mat)
	for c: Node in n.get_children():
		_sanitize_embedded_node_materials(c, fallback_mat)


static func load_embedded_pbr_glb(res_path: String, repo: String, tex_fn: Callable, mat_cache: Dictionary) -> Dictionary:
	## Loads an embedded-1K-PBR `.glb` pack (`res://data/vehicles/*.glb`, `res://data/props/*.glb`,
	## `res://data/stations/*/*.glb`), keeps all embedded PBR albedo/normal/roughness maps intact while
	## disabling any emission/clearcoat (`0` false biological/prop glow), and returns `{proto_name: Node3D}`.
	var out_protos: Dictionary = {}
	var glb_abs := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(glb_abs) or FileAccess.get_file_as_bytes(glb_abs).size() < 1024:
		return out_protos
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(glb_abs, st) != OK:
		return out_protos
	preload("res://krator/glb_tex_share.gd").share_file(st, glb_abs)
	var scene_root := doc.generate_scene(st)
	if scene_root == null:
		return out_protos
	var fallback_mat := _make_surface_material("rubble", "rock.old_stone_wall", repo, tex_fn, mat_cache)
	var holder: Node = scene_root
	if scene_root.get_child_count() == 1 and scene_root.get_child(0).get_child_count() > 1 and str(scene_root.get_child(0).name).to_lower() in ["root", "scene", "rootnode"]:
		holder = scene_root.get_child(0)
	for ch: Node in holder.get_children():
		if not (ch is Node3D) or _is_collision_proxy_name(str(ch.name)):
			continue
		holder.remove_child(ch)
		_sanitize_embedded_node_materials(ch, fallback_mat)
		var raw_nm := str(ch.name)
		out_protos[raw_nm] = ch
		var pname := raw_nm.replace("__v", "#")
		out_protos[pname] = ch
	scene_root.free()
	return out_protos


static func _rebind_node_materials(
	n: Node,
	swap: Dictionary,
	psurfs: Array,
	repo: String,
	tex_fn: Callable,
	mat_cache: Dictionary,
	fallback_mat: Material
) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override != null and swap.has(mi.material_override):
			mi.material_override = swap[mi.material_override]
		if mi.mesh != null:
			for s_i: int in range(mi.mesh.get_surface_count()):
				var cur_m := mi.get_surface_override_material(s_i)
				if cur_m == null:
					cur_m = mi.mesh.surface_get_material(s_i)
				var bound: Material = null
				if cur_m is ShaderMaterial:
					bound = cur_m   # the kit's own pack, already on (load_hydrated_kit)
				elif cur_m != null and swap.has(cur_m):
					bound = swap[cur_m]
				elif s_i < psurfs.size() and psurfs[s_i] is Dictionary:
					var sd: Dictionary = psurfs[s_i]
					bound = _make_surface_material(str(sd.get("fam", "")), str(sd.get("lib", "")), repo, tex_fn, mat_cache)
				elif cur_m is StandardMaterial3D and (cur_m as StandardMaterial3D).albedo_texture != null:
					bound = cur_m
				else:
					bound = fallback_mat
				mi.mesh.surface_set_material(s_i, bound)
				mi.set_surface_override_material(s_i, bound)
	for c: Node in n.get_children():
		_rebind_node_materials(c, swap, psurfs, repo, tex_fn, mat_cache, fallback_mat)


static func free_kit_dict(kit_protos: Dictionary) -> void:
	var freed: Dictionary = {}
	for k: Variant in kit_protos.keys():
		var raw_v: Variant = kit_protos[k]
		if raw_v != null and is_instance_valid(raw_v):
			var n := raw_v as Node
			if n != null and not freed.has(n.get_instance_id()):
				freed[n.get_instance_id()] = true
				if n.get_parent() == null:
					n.free()
	kit_protos.clear()


static func compute_local_aabb(n: Node3D) -> AABB:
	var box := AABB()
	var has_any := false
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh != null:
				var lb := mi.mesh.get_aabb()
				var xf := Transform3D.IDENTITY
				var walk: Node = mi
				while walk != null and walk != n and walk is Node3D:
					xf = (walk as Node3D).transform * xf
					walk = walk.get_parent()
				var corners := [
					lb.position,
					lb.position + Vector3(lb.size.x, 0, 0),
					lb.position + Vector3(0, lb.size.y, 0),
					lb.position + Vector3(0, 0, lb.size.z),
					lb.position + Vector3(lb.size.x, lb.size.y, 0),
					lb.position + Vector3(lb.size.x, 0, lb.size.z),
					lb.position + Vector3(0, lb.size.y, lb.size.z),
					lb.position + lb.size,
				]
				for pt: Vector3 in corners:
					var tp := xf * pt
					if not has_any:
						box = AABB(tp, Vector3.ZERO)
						has_any = true
					else:
						box = box.expand(tp)
		for ch: Node in cur.get_children():
			stack.append(ch)
	if not has_any:
		return AABB(Vector3(-2.5, 0.0, -2.5), Vector3(5.0, 4.0, 5.0))
	return box


static func spawn_seated_kit_proto(
	parent: Node3D,
	kit_protos: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	plinth_mat: Material,
	sink_m: float = 0.14
) -> Node3D:
	if not kit_protos.has(proto_key):
		return null
	var src := kit_protos[proto_key] as Node3D
	if src == null:
		return null
	var inst := src.duplicate() as Node3D
	inst.name = node_name
	var aabb := compute_local_aabb(inst)
	var foot_r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.42 * scale_f, 1.6, 11.0)

	var pk_low := proto_key.to_lower()
	var is_light_prop := (
		pk_low.begins_with("tn-") or "tent" in pk_low or "tipi" in pk_low
		or "urasa" in pk_low or "dome" in pk_low or "boat" in pk_low
		or "cairn" in pk_low or "milestone" in pk_low or "boundary" in pk_low
		or "shun_stone" in pk_low or "pen" in pk_low or "fold" in pk_low
		or "corral" in pk_low or "stall" in pk_low or "weir" in pk_low
	)

	var cy := float(sampler.call("terrain_h", x, z)) if sampler != null else 0.0
	var min_ty := cy
	var max_ty := cy
	if sampler != null:
		var sample_r := minf(foot_r, 3.5) if is_light_prop else foot_r
		for k_i: int in range(8):
			var ang := float(k_i) * TAU / 8.0
			var ty := float(sampler.call("terrain_h", x + cos(ang) * sample_r, z + sin(ang) * sample_r))
			min_ty = minf(min_ty, ty)
			max_ty = maxf(max_ty, ty)

	# Cap upward cliff-toe hoist so an adjacent cliff face embeds into the back wall rather than hoisting onto a tower cube!
	var seat_ty := cy if is_light_prop else minf(max_ty, cy + 1.15)
	var extra_sink := clampf((cy - min_ty) * 0.35, 0.0, 0.55) if is_light_prop else 0.0
	var base_y := seat_ty - aabb.position.y * scale_f - sink_m - extra_sink
	inst.scale = Vector3.ONE * scale_f
	inst.rotation.y = yaw
	inst.position = Vector3(x, base_y, z)
	parent.add_child(inst)

	# Build battered stone HillsideTerracePlinth for permanent masonry buildings when downslope drop > 0.28 m
	var drop := seat_ty - min_ty
	if (not is_light_prop) and drop > 0.28 and plinth_mat != null:
		var pl_h := clampf(drop + 0.95, 0.8, 6.5)
		var top_hx := maxf(1.6, aabb.size.x * scale_f * 0.5 + 0.45)
		var top_hz := maxf(1.6, aabb.size.z * scale_f * 0.5 + 0.45)
		var bot_hx := top_hx + pl_h * 0.24
		var bot_hz := top_hz + pl_h * 0.24
		var st_p := SurfaceTool.new()
		st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
		var y_t := pl_h * 0.5
		var y_b := -pl_h * 0.5
		var t0 := Vector3(-top_hx, y_t, -top_hz)
		var t1 := Vector3(top_hx, y_t, -top_hz)
		var t2 := Vector3(top_hx, y_t, top_hz)
		var t3 := Vector3(-top_hx, y_t, top_hz)
		var b0 := Vector3(-bot_hx, y_b, -bot_hz)
		var b1 := Vector3(bot_hx, y_b, -bot_hz)
		var b2 := Vector3(bot_hx, y_b, bot_hz)
		var b3 := Vector3(-bot_hx, y_b, bot_hz)
		for quad_p: Array in [
			[t0, t1, t2, t3],
			[t0, b0, b1, t1],
			[t1, b1, b2, t2],
			[t2, b2, b3, t3],
			[t3, b3, b0, t0],
		]:
			var q0 := quad_p[0] as Vector3
			var q1 := quad_p[1] as Vector3
			var q2 := quad_p[2] as Vector3
			var q3 := quad_p[3] as Vector3
			var qn := ((q1 - q0).cross(q2 - q0)).normalized()
			for vp_q: Vector3 in [q0, q1, q2, q0, q2, q3]:
				st_p.set_normal(qn)
				st_p.set_uv(Vector2(vp_q.x + vp_q.z, vp_q.y) * 0.35)
				st_p.add_vertex(vp_q)
		var pmi := MeshInstance3D.new()
		pmi.name = node_name + "_HillsideTerracePlinth"
		pmi.mesh = st_p.commit()
		pmi.material_override = plinth_mat
		var local_cx := (aabb.position.x + aabb.size.x * 0.5) * scale_f
		var local_cz := (aabb.position.z + aabb.size.z * 0.5) * scale_f
		var cyaw := cos(yaw)
		var syaw := sin(yaw)
		var wx := x + local_cx * cyaw + local_cz * syaw
		var wz := z - local_cx * syaw + local_cz * cyaw
		pmi.rotation.y = yaw
		pmi.position = Vector3(wx, seat_ty - pl_h * 0.5 - 0.08, wz)
		parent.add_child(pmi)

	return inst
