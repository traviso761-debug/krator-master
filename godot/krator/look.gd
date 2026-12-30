# THE LIGHT RIG, BY TIER (GODOT-LOOK-PLAN.md sections 5, 6 and 12: C2, C10, L1, L2, L5, L6, N1). One owner for what was
# set by hand in walk.gd, the route harness and the shot scripts: the sun's shadow (distance, splits, atlas, filter), the
# ambient terms (SSAO, SSIL, SDFGI), tone and glow, anti-aliasing and scale. A tier is a plain Dictionary; `apply` writes
# it to an Environment, the sun, a Viewport and the RenderingServer's quality switches, and returns what it set.
#   var spec := KratorLook.from_args(OS.get_cmdline_user_args())      # --look=low|high|photo|legacy and the switches below
#   var rep := KratorLook.apply(spec, env, sun, get_viewport())
# Tiers are the two GPU lanes: `low` is the integrated Arc 140T (the one to design for, GRAPHIC-LOAD.md), `high` the
# RTX 5060; `photo` is for stills and has no budget; `legacy` is the rig as walk.gd set it before (four splits spread over
# 2,400 m), kept so a before and after can be shot from one pose. `auto` picks low on an integrated or software adapter.
# What stays elsewhere: the colour script (krator/sky.gd) goes on driving the sun's colour and energy, the fog's colour
# and density and the exposure by the hour; the indoor mask and the lamp pool are krator/kinteriors_light.gd's.
# Every feature has a switch, as VISUAL-BAR.md asks of any fix:
#   --no-ssao --no-ssil --gi --no-gi --no-glow --pcss --no-pcss --vfog --no-vfog --aerial=<0..1> --no-deband
#   --contact-shadows --ao-multibounce                                   (Godot 4.8's, where the engine has them: newer())
#   --no-dress --no-decals                                                                   (the dressing: step 7)
#   --no-air --no-mist --mist=<0..2> --no-fog-volumes --no-particles --ssr --no-ssr          (the air: krator/kair.gd)
#   --shadow=<metres> --atlas=<px> --msaa=0|2|4|8 --aa=none|fxaa|smaa|taa|fsr2 --scale=<0.25..2> --fsr1 --aniso=<1..16>
#   --cells --no-cells --cull-px=<pixels> --lod-px=<pixels> --casters=all --casters=outdoor --sky-half --no-sky-half --occlusion --no-occlusion
#   --no-weather --weather=<0..1.5> --wet=<0..1> --no-detail --detail=<0..1.5> --tangents --no-tangents
#   --room-ambient --no-room-ambient --auto-exposure
# The air (the plan's step 6) is krator/kair.gd's: the tiers carry its settings (aerial, mist, vfog*, fog_volumes,
# emitters, leaves, ssr) and a host hands them to a KratorAir node, which sets the amounts by the hour.
# Values are starting points to tune on the lanes (the plan's section 12 caps are what they are held to).
# The feature-gap round (docs/FEATURE-GAP-2026-12-21.md), none of it judged on a GPU yet:
#   --cloud-shade --no-cloud-shade --moss=<m>[,<lichen>] --no-moss --no-auto-exposure --aa-mode=msaa|taa|fsr2
#   --dyn-res --no-dyn-res --vsync=0|1 --no-settings          (--no-gi also stops the high tier's SDFGI on a discrete GPU)
# cloud_shade: the sky's clouds shade the sun on ground, plants and library surfaces (shaders/lib/klight k_cloud_shade_on;
#   it needs krator/sky.gd's atm_* globals, and is 1 in a scene with no sky). Off in low: three noise fetches a lit pixel.
# moss, lichen: the textured moss layer's strengths (krator/kmoss.gd), skipped where the library's images are not on disk.
# sdfgi_discrete: SDFGI where the adapter is a discrete NVIDIA or AMD GPU (`from_args` then sets sdfgi; --no-gi stops it). No tier
# asks for it (2026-12-25, an RTX 5060): it takes the sky's ambient's place, and Oidong's first view was black, Guari's walls unlit (Greater Xanadu's shore: no change).
# The player's F10 menu and --gi still turn it on.
# ae_min_iso, ae_max_iso: the eye adaptation's limits (ISO 100 is no change). aa_mode: "msaa" (the msaa and aa keys as
#   they were), "taa" or "fsr2" (MSAA off under both). dyn_res, dyn_res_min: krator/dyn_res.gd moves the 3D scale between
#   dyn_res_min and the tier's scale to hold CAPS' frame_ms.
# The player's settings (krator/settings_menu.gd, user://graphics.cfg) are read by `from_args` between the tier and the
# switches, so a switch on the command line still wins; a headless run reads them only from a path it is handed.
class_name KratorLook
extends RefCounted

const KratorDynResS := preload("res://krator/dyn_res.gd")

const TIER_NAMES := ["low", "high", "photo", "legacy"]
const AA_MODES := ["msaa", "taa", "fsr2"]
const SETTINGS_PATH := "user://graphics.cfg"
const SETTINGS_SECTION := "graphics"
# the player's settings and their defaults: "auto" and 0 leave the tier's own value
const SETTINGS_DEFAULT := {"tier": "auto", "aa_mode": "auto", "dyn_res": "auto", "sdfgi": "auto", "auto_exposure": "auto", "scale": 0.0, "vsync": "auto"}
# the 3D LUTs: <region>_<band>.png, <region>.png, default_<band>.png, default.png (a strip, N*N wide and N high)
const LUT_DIR := "res://luts"
const DYN_RES_NODE := "KratorDynRes"

# the tier tables. Keys: shadow_* (the sun), ssao*, ssil*, sdfgi*, glow*, vfog*, aerial, tonemap, agx_*, deband, msaa (samples),
# aa ("none", "fxaa", "smaa", "taa", "fsr2"), scale and upscale ("bilinear", "fsr1"), aniso (taps), lod_px (mesh LOD threshold),
# cells and cull_px (krator/cells.gd: a place's items cut into cells, and the size in pixels an item with no range is culled at).
# weather: the weathering stack's strength on library surfaces, 0 is off (krator/kweather.gd, shaders/lib/weather.gdshaderinc);
# wet: how wet the world is, 0..1.
# detail: the strength of the detail normals under six metres, 0 is off; tangents: a normal map on the mesh's own tangent
# frame where the mesh has one (krator/kdetail.gd, shaders/lib/detail.gdshaderinc).
# room_ambient: indoor surfaces take the room's light as their own ambient, not as emission (L4; kinteriors_light.gd).
# auto_exposure: the engine's eye adaptation on the camera, held to a stop either way of the colour script's exposure
# (L5; off in every tier until it is judged on a GPU: `apply_camera`, --auto-exposure).
# occlusion: Godot's occlusion culling on the viewport, against the occluders the stream then makes under each ground
# (krator/occluders.gd). On in low and high: at Longsong's avenue it takes the frame from 37.0 M primitives to 30.4 M
# and from 5,605 draws to 3,319, the picture equal to the bit (2026-11-23). It starts a few frames after a place opens, when the occluder scene has
# committed, so a count taken at once does not show it. Off for stills, where a late pop would show; --no-occlusion.
# sky_half: the sky's cloud layers in its half-resolution pass (shaders/sky_half.gdshader; `apply_sky`).
# shadow_casters: the layers that cast the sun's shadow: all of them in every tier. --casters=outdoor leaves the indoor
# layer out (an interior's shells and furniture, krator/kinteriors_light.gd), which the sun does not light; it is not a
# default because it changes the picture: the open galleries beside Longsong's avenue are indoor shells, and their
# shadow on the verge went with them (1,509 pixels of a 1280 by 720 frame, 2026-11-23). Furniture alone could be left
# out with a layer of its own
const TIERS := {
	"low": {
		"shadow_max": 250.0, "shadow_splits": [0.06, 0.18, 0.45], "shadow_blend": false, "shadow_fade": 0.8,
		"shadow_atlas": 4096, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_LOW, "shadow_angular": 0.0, "shadow_casters": 0xFFFFFFFF,
		"ssao": true, "ssao_quality": RenderingServer.ENV_SSAO_QUALITY_LOW, "ssao_half": true, "ssao_radius": 1.0, "ssao_intensity": 2.0, "ssao_power": 1.5,
		"ssil": false, "ssil_quality": RenderingServer.ENV_SSIL_QUALITY_LOW,
		"sdfgi": false, "sdfgi_cascades": 4, "sdfgi_min_cell": 0.4, "sdfgi_half": true,
		"glow": false, "glow_intensity": 0.3, "glow_bloom": 0.04, "glow_threshold": 1.1,
		"vfog": false, "vfog_density": 0.0006, "vfog_length": 200.0, "vfog_anisotropy": 0.7, "vfog_sun_energy": 1.0, "vfog_volume": 48, "vfog_sky": 0.0, "aerial": 0.5,
		"mist": 1.0, "fog_volumes": false, "fog_volume_max": 0, "emitters": 2, "emitter_amount": 24, "leaves": 60, "ssr": false, "dress": true, "decals": 8,
		"contact_shadows": false, "ao_multibounce": false, "tonemap": Environment.TONE_MAPPER_AGX, "agx_contrast": 1.25, "agx_white": 16.29, "deband": true, "sky_half": true,
		"msaa": 2, "aa": "none", "scale": 0.77, "upscale": "fsr1", "aniso": 8, "lod_px": 2.0, "weather": 1.0, "wet": 0.0, "aridity": 0.0, "shimmer": 0.0, "detail": 0.5, "tangents": true, "pom": 0.0, "area_portals": true, "interior_probes": false, "voxel_gi": false, "trample": true, "impostors": true, "room_ambient": true, "auto_exposure": false, "occlusion": true, "cells": true, "cull_px": 6.0,
		"cloud_shade": false, "moss": 0.0, "lichen": 0.0, "sdfgi_discrete": false, "ae_min_iso": 50.0, "ae_max_iso": 200.0, "aa_mode": "msaa", "dyn_res": true, "dyn_res_min": 0.6,
	},
	"high": {
		"shadow_max": 400.0, "shadow_splits": [0.05, 0.15, 0.40], "shadow_blend": true, "shadow_fade": 0.85,
		"shadow_atlas": 8192, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, "shadow_angular": 0.25, "shadow_casters": 0xFFFFFFFF,
		"ssao": true, "ssao_quality": RenderingServer.ENV_SSAO_QUALITY_MEDIUM, "ssao_half": true, "ssao_radius": 1.0, "ssao_intensity": 2.0, "ssao_power": 1.5,
		"ssil": true, "ssil_quality": RenderingServer.ENV_SSIL_QUALITY_MEDIUM,
		"sdfgi": false, "sdfgi_cascades": 4, "sdfgi_min_cell": 0.4, "sdfgi_half": true,
		"glow": true, "glow_intensity": 0.35, "glow_bloom": 0.05, "glow_threshold": 1.1,
		"vfog": true, "vfog_density": 0.0006, "vfog_length": 300.0, "vfog_anisotropy": 0.75, "vfog_sun_energy": 1.0, "vfog_volume": 64, "vfog_sky": 0.0, "aerial": 0.5,
		"mist": 1.0, "fog_volumes": true, "fog_volume_max": 16, "emitters": 6, "emitter_amount": 48, "leaves": 160, "ssr": true, "dress": true, "decals": 20,
		"contact_shadows": false, "ao_multibounce": false, "tonemap": Environment.TONE_MAPPER_AGX, "agx_contrast": 1.25, "agx_white": 16.29, "deband": true, "sky_half": false,
		"msaa": 4, "aa": "none", "scale": 1.0, "upscale": "bilinear", "aniso": 16, "lod_px": 1.0, "weather": 1.0, "wet": 0.0, "aridity": 0.0, "shimmer": 0.0, "detail": 0.6, "tangents": true, "pom": 1.0, "area_portals": true, "interior_probes": true, "voxel_gi": false, "trample": true, "impostors": true, "room_ambient": true, "auto_exposure": true, "occlusion": true, "cells": true, "cull_px": 4.0,
		"cloud_shade": true, "moss": 0.7, "lichen": 0.7, "sdfgi_discrete": false, "ae_min_iso": 50.0, "ae_max_iso": 200.0, "aa_mode": "msaa", "dyn_res": true, "dyn_res_min": 0.6,
	},
	"photo": {
		"shadow_max": 500.0, "shadow_splits": [0.04, 0.12, 0.36], "shadow_blend": true, "shadow_fade": 0.9,
		"shadow_atlas": 8192, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_HIGH, "shadow_angular": 0.5, "shadow_casters": 0xFFFFFFFF,
		"ssao": true, "ssao_quality": RenderingServer.ENV_SSAO_QUALITY_HIGH, "ssao_half": false, "ssao_radius": 1.0, "ssao_intensity": 2.0, "ssao_power": 1.5,
		"ssil": true, "ssil_quality": RenderingServer.ENV_SSIL_QUALITY_HIGH,
		"sdfgi": true, "sdfgi_cascades": 6, "sdfgi_min_cell": 0.4, "sdfgi_half": false,
		"glow": true, "glow_intensity": 0.35, "glow_bloom": 0.05, "glow_threshold": 1.1,
		"vfog": true, "vfog_density": 0.0006, "vfog_length": 300.0, "vfog_anisotropy": 0.75, "vfog_sun_energy": 1.0, "vfog_volume": 96, "vfog_sky": 0.0, "aerial": 0.5,
		"mist": 1.0, "fog_volumes": true, "fog_volume_max": 24, "emitters": 8, "emitter_amount": 64, "leaves": 240, "ssr": true, "dress": true, "decals": 32,
		"contact_shadows": false, "ao_multibounce": false, "tonemap": Environment.TONE_MAPPER_AGX, "agx_contrast": 1.25, "agx_white": 16.29, "deband": true, "sky_half": false,
		"msaa": 4, "aa": "smaa", "scale": 1.0, "upscale": "bilinear", "aniso": 16, "lod_px": 0.5, "weather": 1.0, "wet": 0.0, "aridity": 0.0, "shimmer": 0.0, "detail": 0.7, "tangents": true, "pom": 1.0, "area_portals": true, "interior_probes": true, "voxel_gi": true, "trample": true, "impostors": false, "room_ambient": true, "auto_exposure": true, "occlusion": false, "cells": true, "cull_px": 2.0,
		"cloud_shade": true, "moss": 0.7, "lichen": 0.7, "sdfgi_discrete": false, "ae_min_iso": 50.0, "ae_max_iso": 200.0, "aa_mode": "msaa", "dyn_res": false, "dyn_res_min": 0.6,
	},
	# the rig as walk.gd and the route harness set it until 2026-11-23 (GODOT-LOOK-PLAN.md 3.2): the project's 4x MSAA
	"legacy": {
		"shadow_max": 2400.0, "shadow_splits": [0.1, 0.2, 0.5], "shadow_blend": true, "shadow_fade": 0.8,
		"shadow_atlas": 4096, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_LOW, "shadow_angular": 0.0, "shadow_casters": 0xFFFFFFFF,
		"ssao": true, "ssao_quality": RenderingServer.ENV_SSAO_QUALITY_MEDIUM, "ssao_half": true, "ssao_radius": 1.4, "ssao_intensity": 1.55, "ssao_power": 1.5,
		"ssil": false, "ssil_quality": RenderingServer.ENV_SSIL_QUALITY_MEDIUM,
		"sdfgi": false, "sdfgi_cascades": 4, "sdfgi_min_cell": 0.2, "sdfgi_half": false,
		"glow": false, "glow_intensity": 0.3, "glow_bloom": 0.0, "glow_threshold": 1.0,
		"vfog": false, "vfog_density": 0.0, "vfog_length": 64.0, "vfog_anisotropy": 0.2, "vfog_sun_energy": 1.0, "vfog_volume": 64, "vfog_sky": 0.0, "aerial": 0.0,
		"mist": 0.0, "fog_volumes": false, "fog_volume_max": 0, "emitters": 0, "emitter_amount": 0, "leaves": 0, "ssr": false, "dress": false, "decals": 0,
		"contact_shadows": false, "ao_multibounce": false, "tonemap": Environment.TONE_MAPPER_AGX, "agx_contrast": 1.25, "agx_white": 16.29, "deband": false, "sky_half": false,
		"msaa": 4, "aa": "none", "scale": 1.0, "upscale": "bilinear", "aniso": 4, "lod_px": 1.0, "weather": 0.0, "wet": 0.0, "aridity": 0.0, "shimmer": 0.0, "detail": 0.0, "tangents": false, "pom": 0.0, "area_portals": false, "interior_probes": false, "voxel_gi": false, "trample": false, "impostors": false, "room_ambient": false, "auto_exposure": false, "occlusion": false, "cells": false, "cull_px": 4.0,
		"cloud_shade": false, "moss": 0.0, "lichen": 0.0, "sdfgi_discrete": false, "ae_min_iso": 50.0, "ae_max_iso": 200.0, "aa_mode": "msaa", "dyn_res": false, "dyn_res_min": 0.6,
	},
}

# the caps the route is held to (GODOT-LOOK-PLAN.md section 12): primitives a frame over every pass, the frame in ms
const CAPS := {
	"low": {"prims": 10_000_000, "frame_ms": 33.3},
	"high": {"prims": 20_000_000, "frame_ms": 16.7},
	"photo": {"prims": 0, "frame_ms": 0.0},
	"legacy": {"prims": 0, "frame_ms": 0.0},
}


# a tier's spec: its own copy, with "tier" naming it. An unknown name is the high tier, and says so in "warning"
static func tier(name: String) -> Dictionary:
	var n := name if TIERS.has(name) else "high"
	var s: Dictionary = (TIERS[n] as Dictionary).duplicate(true)
	s["tier"] = n
	if n != name:
		s["warning"] = "no tier '%s': took high" % name
	return s


# low on an integrated or software adapter (and wherever the adapter is unknown, the headless dummy among them), high on a discrete one
static func auto_tier() -> String:
	var t := RenderingServer.get_video_adapter_type()
	return "high" if t == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else "low"


# a discrete NVIDIA or AMD adapter: where the high tier can pay for SDFGI (an Arc card, the headless dummy: no)
static func discrete_gi_adapter() -> bool:
	if RenderingServer.get_video_adapter_type() != RenderingDevice.DEVICE_TYPE_DISCRETE_GPU:
		return false
	var v := (RenderingServer.get_video_adapter_vendor() + " " + RenderingServer.get_video_adapter_name()).to_lower()
	return v.contains("nvidia") or v.contains("amd") or v.contains("advanced micro") or v.contains("radeon") or v.contains("geforce")


# THE PLAYER'S SETTINGS (krator/settings_menu.gd writes them). {tier, aa_mode, dyn_res, sdfgi, auto_exposure, scale, vsync};
# a missing file or key is the default
static func load_settings(path := SETTINGS_PATH) -> Dictionary:
	var out := SETTINGS_DEFAULT.duplicate()
	var cf := ConfigFile.new()
	if path == "" or cf.load(path) != OK:
		return out
	for k: String in SETTINGS_DEFAULT:
		if cf.has_section_key(SETTINGS_SECTION, k):
			out[k] = cf.get_value(SETTINGS_SECTION, k)
	return out


static func save_settings(st: Dictionary, path := SETTINGS_PATH) -> int:
	var cf := ConfigFile.new()
	for k: String in SETTINGS_DEFAULT:
		cf.set_value(SETTINGS_SECTION, k, st.get(k, SETTINGS_DEFAULT[k]))
	return cf.save(path)


static func _tri(v: Variant) -> int:   # a setting that may be "auto": -1 auto, 0 off, 1 on
	if v is bool:
		return 1 if v else 0
	var t := str(v).to_lower()
	return 1 if t in ["on", "true", "1"] else (0 if t in ["off", "false", "0"] else -1)


# the settings written into a spec, but for the keys in `locked` (the ones a command-line switch set: `flag_keys`).
# The tier is not changed here (`from_args` reads it before it builds the spec). Returns the spec
static func apply_settings(spec: Dictionary, st: Dictionary, locked: Array = []) -> Dictionary:
	var am := str(st.get("aa_mode", "auto"))
	if am in AA_MODES and not locked.has("aa_mode"):
		spec["aa_mode"] = am
	var dr := _tri(st.get("dyn_res", "auto"))
	if dr >= 0 and not locked.has("dyn_res"):
		spec["dyn_res"] = dr == 1
	var gi := _tri(st.get("sdfgi", "auto"))
	if gi >= 0 and not locked.has("sdfgi"):
		spec["sdfgi"] = gi == 1
		spec["sdfgi_discrete"] = false
	var ae := _tri(st.get("auto_exposure", "auto"))
	if ae >= 0 and not locked.has("auto_exposure"):
		spec["auto_exposure"] = ae == 1
	var sc := float(st.get("scale", 0.0))
	if sc > 0.0 and not locked.has("scale"):
		spec["scale"] = clampf(sc, 0.5, 1.0)
	# the player chose the edges or the scale: a host's own way of drawing (xanadu/xa_look.gd's FSR 2) leaves both alone
	if am in AA_MODES or sc > 0.0:
		spec["player_view"] = true
	else:
		spec.erase("player_view")
	var vs := _tri(st.get("vsync", "auto"))   # "auto" leaves the window's vsync as the project or the launcher set it
	if vs >= 0 and not locked.has("vsync"):
		spec["vsync"] = vs == 1
	return spec


# the settings a command line's switches set, which the settings file and the menu then leave alone
static func flag_keys(args: PackedStringArray) -> Array:
	var out := []
	for a in args:
		var k := ""
		if a.begins_with("--look="):
			k = "tier"
		elif a.begins_with("--aa-mode="):
			k = "aa_mode"
		elif a in ["--dyn-res", "--no-dyn-res"]:
			k = "dyn_res"
		elif a in ["--gi", "--no-gi"]:
			k = "sdfgi"
		elif a in ["--auto-exposure", "--no-auto-exposure"]:
			k = "auto_exposure"
		elif a.begins_with("--scale="):
			k = "scale"
		elif a.begins_with("--vsync="):
			k = "vsync"
		if k != "" and not out.has(k):
			out.append(k)
	return out


# a spec from a command line's user arguments: --look=<tier|auto> first, the player's settings on it, then each switch.
# settings_path: "" is user://graphics.cfg, which a headless run and --no-settings skip (a test's tiers stay the table's)
static func from_args(args: PackedStringArray, default_tier := "auto", settings_path := "") -> Dictionary:
	var st := {}
	if settings_path != "":
		st = load_settings(settings_path)
	elif not args.has("--no-settings") and DisplayServer.get_name() != "headless" and OS.get_environment("KRATOR_NO_SETTINGS") != "1":
		st = load_settings(SETTINGS_PATH)
	var name := default_tier
	if str(st.get("tier", "auto")) in TIER_NAMES:
		name = str(st["tier"])
	for a in args:
		if a.begins_with("--look="):
			name = a.trim_prefix("--look=")
	if name == "auto":
		name = auto_tier()
	var s := tier(name)
	if not st.is_empty():
		apply_settings(s, st)
	if bool(s.get("sdfgi_discrete", false)) and discrete_gi_adapter():
		s["sdfgi"] = true
	for a in args:
		if a == "--no-ssao":
			s["ssao"] = false
		elif a == "--no-ssil":
			s["ssil"] = false
		elif a == "--ssil":
			s["ssil"] = true
		elif a == "--gi":
			s["sdfgi"] = true
		elif a == "--no-gi":
			s["sdfgi"] = false
		elif a == "--glow":
			s["glow"] = true
		elif a == "--no-glow":
			s["glow"] = false
		elif a == "--pcss":
			s["shadow_angular"] = 0.5
		elif a == "--no-pcss":
			s["shadow_angular"] = 0.0
		elif a == "--vfog":
			s["vfog"] = true
		elif a == "--no-vfog":
			s["vfog"] = false
		elif a == "--no-deband":
			s["deband"] = false
		elif a == "--fsr1":
			s["upscale"] = "fsr1"
		elif a.begins_with("--aerial="):
			s["aerial"] = clampf(float(a.trim_prefix("--aerial=")), 0.0, 1.0)
		elif a == "--no-mist":
			s["mist"] = 0.0
		elif a.begins_with("--mist="):   # the valley mist's strength; 1 is the hour's own
			s["mist"] = clampf(float(a.trim_prefix("--mist=")), 0.0, 2.0)
		elif a == "--no-fog-volumes":
			s["fog_volumes"] = false
		elif a == "--no-particles":
			s["emitters"] = 0
			s["leaves"] = 0
		elif a == "--ssr":
			s["ssr"] = true
		elif a == "--no-ssr":
			s["ssr"] = false
		elif a == "--contact-shadows":   # Godot 4.8's (newer()): nothing on 4.7
			s["contact_shadows"] = true
		elif a == "--ao-multibounce":
			s["ao_multibounce"] = true
		elif a == "--no-dress":   # step 7's dressing off: no underfoot ring, the sward as it was, no decals
			s["dress"] = false
			s["decals"] = 0
		elif a == "--no-decals":
			s["decals"] = 0
		elif a == "--no-air":   # every layer of krator/kair.gd off: the one distance fog, as before step 6
			s["aerial"] = 0.0
			s["mist"] = 0.0
			s["vfog"] = false
			s["fog_volumes"] = false
			s["emitters"] = 0
			s["leaves"] = 0
			s["ssr"] = false
		elif a.begins_with("--shadow="):
			s["shadow_max"] = maxf(10.0, float(a.trim_prefix("--shadow=")))
		elif a.begins_with("--atlas="):
			s["shadow_atlas"] = clampi(int(a.trim_prefix("--atlas=")), 1024, 16384)
		elif a.begins_with("--msaa="):
			s["msaa"] = int(a.trim_prefix("--msaa="))
		elif a.begins_with("--aa="):
			s["aa"] = a.trim_prefix("--aa=")
		elif a.begins_with("--scale="):
			s["scale"] = clampf(float(a.trim_prefix("--scale=")), 0.25, 2.0)
		elif a.begins_with("--aniso="):
			s["aniso"] = int(a.trim_prefix("--aniso="))
		elif a == "--no-cells":
			s["cells"] = false
		elif a == "--no-weather":
			s["weather"] = 0.0
		elif a.begins_with("--weather="):
			s["weather"] = clampf(float(a.trim_prefix("--weather=")), 0.0, 1.5)
		elif a.begins_with("--wet="):
			s["wet"] = clampf(float(a.trim_prefix("--wet=")), 0.0, 1.0)
		elif a.begins_with("--aridity="):
			s["aridity"] = clampf(float(a.trim_prefix("--aridity=")), 0.0, 1.0)
		elif a == "--no-shimmer":
			s["shimmer"] = 0.0
		elif a == "--shimmer":
			s["shimmer"] = 1.0
		elif a.begins_with("--shimmer="):
			s["shimmer"] = clampf(float(a.trim_prefix("--shimmer=")), 0.0, 1.5)
		elif a == "--no-detail":
			s["detail"] = 0.0
		elif a.begins_with("--detail="):
			s["detail"] = clampf(float(a.trim_prefix("--detail=")), 0.0, 1.5)
		elif a == "--tangents":
			s["tangents"] = true
		elif a == "--no-tangents":
			s["tangents"] = false
		elif a == "--pom":
			s["pom"] = 1.0
		elif a == "--no-pom":
			s["pom"] = 0.0
		elif a.begins_with("--pom="):
			s["pom"] = clampf(float(a.trim_prefix("--pom=")), 0.0, 1.5)
		elif a == "--area-portals":
			s["area_portals"] = true
		elif a == "--no-area-portals":
			s["area_portals"] = false
		elif a == "--interior-probes":
			s["interior_probes"] = true
		elif a == "--no-interior-probes":
			s["interior_probes"] = false
		elif a == "--voxel-gi":
			s["voxel_gi"] = true
		elif a == "--no-voxel-gi":
			s["voxel_gi"] = false
		elif a == "--trample":
			s["trample"] = true
		elif a == "--no-trample":
			s["trample"] = false
		elif a == "--impostors":
			s["impostors"] = true
		elif a == "--no-impostors":
			s["impostors"] = false
		elif a == "--room-ambient":
			s["room_ambient"] = true
		elif a == "--no-room-ambient":
			s["room_ambient"] = false
		elif a == "--auto-exposure":
			s["auto_exposure"] = true
		elif a == "--no-auto-exposure":
			s["auto_exposure"] = false
		elif a == "--cloud-shade":
			s["cloud_shade"] = true
		elif a == "--no-cloud-shade":
			s["cloud_shade"] = false
		elif a == "--no-moss":
			s["moss"] = 0.0
			s["lichen"] = 0.0
		elif a.begins_with("--moss="):   # <moss>[,<lichen>]; one number is both
			var mv := a.trim_prefix("--moss=").split(",")
			s["moss"] = clampf(float(mv[0]), 0.0, 1.5)
			s["lichen"] = clampf(float(mv[1] if mv.size() > 1 else mv[0]), 0.0, 1.5)
		elif a.begins_with("--aa-mode="):
			var am := a.trim_prefix("--aa-mode=")
			if am in AA_MODES:
				s["aa_mode"] = am
		elif a == "--dyn-res":
			s["dyn_res"] = true
		elif a == "--no-dyn-res":
			s["dyn_res"] = false
		elif a.begins_with("--vsync="):
			s["vsync"] = a.trim_prefix("--vsync=") != "0"
		elif a == "--occlusion":
			s["occlusion"] = true
		elif a == "--no-occlusion":
			s["occlusion"] = false
		elif a == "--sky-half":
			s["sky_half"] = true
		elif a == "--no-sky-half":
			s["sky_half"] = false
		elif a == "--casters=all":
			s["shadow_casters"] = 0xFFFFFFFF
		elif a == "--casters=outdoor":
			s["shadow_casters"] = 1
		elif a == "--cells":
			s["cells"] = true
		elif a.begins_with("--cull-px="):
			s["cull_px"] = clampf(float(a.trim_prefix("--cull-px=")), 0.25, 32.0)
		elif a.begins_with("--lod-px="):   # the mesh levels of detail's threshold; 0 draws every mesh at its full detail
			s["lod_px"] = clampf(float(a.trim_prefix("--lod-px=")), 0.0, 16.0)
	return s


# the stream's side of a spec: whether a place's items are cut into cells, and at what size an item is culled
# the camera's side (L5): eye adaptation, a stop either way of what the colour script set (krator/sky.gd drives
# Environment.tonemap_exposure by the hour; this moves on top of it). Forward+ and Mobile only. Off, the camera is left alone
static func apply_camera(spec: Dictionary, cam: Camera3D) -> void:
	if cam == null:
		return
	var ca := cam.attributes as CameraAttributesPractical
	if not bool(spec.get("auto_exposure", false)):
		if ca != null:   # turned off after it was on (the settings menu): a camera never given attributes is left alone
			ca.auto_exposure_enabled = false
		return
	if ca == null:
		ca = CameraAttributesPractical.new()
		cam.attributes = ca
	ca.auto_exposure_enabled = true
	ca.auto_exposure_scale = 0.4
	ca.auto_exposure_speed = 0.6
	ca.auto_exposure_min_sensitivity = float(spec.get("ae_min_iso", 50.0))     # ISO 100 is no change: 50 is one stop down
	ca.auto_exposure_max_sensitivity = float(spec.get("ae_max_iso", 200.0))    # and 200 one stop up


# DEPTH OF FIELD, for a close-up or a still: never in free play (no tier asks for it). The camera's practical
# attributes blur what is nearer than half the focus distance and farther than one and a half of it; off, the blur
# goes and the eye adaptation `apply_camera` set stays. photo_mode(cam, true, 2.5) on a trade close-up; (cam, false) after
static func photo_mode(cam: Camera3D, on: bool, focus_m := 3.0, amount := 0.08) -> void:
	if cam == null:
		return
	var ca := cam.attributes as CameraAttributesPractical
	if ca == null:
		if not on:
			return
		ca = CameraAttributesPractical.new()
		cam.attributes = ca
	var f := maxf(0.3, focus_m)
	ca.dof_blur_far_enabled = on
	ca.dof_blur_near_enabled = on
	if on:
		ca.dof_blur_far_distance = f * 1.5
		ca.dof_blur_far_transition = maxf(1.0, f * 2.0)
		ca.dof_blur_near_distance = f * 0.5
		ca.dof_blur_near_transition = maxf(0.2, f * 0.35)
		ca.dof_blur_amount = clampf(amount, 0.0, 1.0)


# THE 3D LUT (FEATURE-GAP colour and exposure): one grade a region and an hour band, in Environment.
# adjustment_color_correction. PRECEDENCE: that slot holds one texture, so a region's LUT file, where there is one,
# takes the place of the 1D ramps (krator/atmos_fx.gd's per-weather warmth, xanadu/xa_look.gd's lift and gain); the
# weather's brightness, contrast and saturation go on easing beside it. With no file the ramps stay as they were, and
# a caller with no ramp gets the neutral LUT (the picture unchanged). No LUT file exists yet: the tables are data to come.
static var _lut_neutral: ImageTexture3D = null
static var _lut_cache := {}

static func hour_band(hour: float) -> String:
	var h := fposmod(hour, 24.0)
	if h >= 5.0 and h < 8.0:
		return "dawn"
	if h >= 8.0 and h < 17.0:
		return "day"
	if h >= 17.0 and h < 20.0:
		return "dusk"
	return "night"


# the identity: each texel its own coordinate (x red, y green, z blue)
static func neutral_lut(n := 16) -> ImageTexture3D:
	if _lut_neutral != null and _lut_neutral.get_width() == n:
		return _lut_neutral
	var slices: Array[Image] = []
	var d := float(maxi(1, n - 1))
	for z in n:
		var img := Image.create(n, n, false, Image.FORMAT_RGB8)
		for y in n:
			for x in n:
				img.set_pixel(x, y, Color(float(x) / d, float(y) / d, float(z) / d))
		slices.append(img)
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, n, n, n, false, slices)
	_lut_neutral = t
	return t


# a strip image (N slices of N by N side by side: N*N wide, N high) as a 3D texture; null when it is not that shape
static func lut_from_strip(img: Image) -> ImageTexture3D:
	if img == null or img.is_empty():
		return null
	var n := img.get_height()
	if n < 2 or img.get_width() != n * n:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGB8)
	var slices: Array[Image] = []
	for z in n:
		slices.append(img.get_region(Rect2i(z * n, 0, n, n)))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, n, n, n, false, slices)
	return t


# the file a region and an hour take: the most particular that exists, "" when none does
static func lut_file(region_id: String, hour: float, dir := LUT_DIR) -> String:
	var band := hour_band(hour)
	var names := ["default_%s.png" % band, "default.png"]
	if region_id != "":
		names = ["%s_%s.png" % [region_id, band], "%s.png" % region_id] + names
	for nm: String in names:
		var p := dir.path_join(nm)
		if FileAccess.file_exists(p):
			return p
	return ""


# {tex: Texture3D, path, neutral: bool}: the region's LUT at the hour, or the neutral one (no file, or not a strip)
static func lut_for(region_id: String, hour: float, dir := LUT_DIR) -> Dictionary:
	var p := lut_file(region_id, hour, dir)
	if p != "":
		if _lut_cache.has(p):
			return {"tex": _lut_cache[p], "path": p, "neutral": false}
		var img := Image.new()
		var bytes := FileAccess.get_file_as_bytes(p)   # read raw: the png needs no import
		if bytes.size() > 0 and img.load_png_from_buffer(bytes) == OK:
			var t := lut_from_strip(img)
			if t != null:
				_lut_cache[p] = t
				return {"tex": t, "path": p, "neutral": false}
		push_warning("KratorLook: %s is not a LUT strip (N*N by N png): took the neutral LUT" % p)
	return {"tex": neutral_lut(), "path": "", "neutral": true}


# Write the region's LUT to the environment. Returns true when a file's LUT went in. With no file, a ramp already in
# the slot is kept (`keep_ramp`), else the neutral LUT goes in
static func apply_lut(env: Environment, region_id: String, hour: float, dir := LUT_DIR, keep_ramp := true) -> bool:
	if env == null:
		return false
	var L := lut_for(region_id, hour, dir)
	if bool(L["neutral"]):
		if not keep_ramp or env.adjustment_color_correction == null:
			env.adjustment_color_correction = L["tex"]
		return false
	env.adjustment_enabled = true
	env.adjustment_color_correction = L["tex"]
	return true


# THE INTERIOR RIG'S SIDE (krator/kit_lighting.gd create_rig: its `area_portals` and `interior_probes` entries are what
# its builders read). A host calls this once on the rig it made, before it adds buildings
static func apply_rig(spec: Dictionary, rig: Dictionary) -> void:
	if rig.is_empty():
		return
	rig["area_portals"] = bool(spec.get("area_portals", true))
	rig["interior_probes"] = bool(spec.get("interior_probes", true))


# a fixed, enclosed hero space's VoxelGI (Longsong's vault, the Deep Ward, a guild hall), where the spec asks for it
# (photo, --voxel-gi): bounds [x0, y0, z0, x1, y1, z1] in the holder's frame, baked from bake_root. null when off
static func apply_voxel_gi(spec: Dictionary, holder: Node3D, bounds: Array, bake_root: Node = null) -> VoxelGI:
	if not bool(spec.get("voxel_gi", false)):
		return null
	return KratorKitLighting.attach_landmark_voxel_gi(holder, bounds, bake_root)


# whether the moss library's images are on disk (a Git LFS pointer is a few hundred bytes): kmoss.gd would log an error
# and make blank arrays without them
static func moss_ready() -> bool:
	for id: String in KratorMoss.SETS:
		var p := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/%s/albedo.jpg" % id)
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null or f.get_length() < 4096:
			return false
	return true


# A TIMING RUN HOLDS THE SCALE STILL: a perf harness sets `KratorLook.dyn_res_hold = true` before it makes its scene, so
# every frame it times is drawn at the tier's own scale and two runs compare. --dyn-res on the command line wins (to
# time the controller itself)
static var dyn_res_hold := false


static func dyn_res_held() -> bool:
	return dyn_res_hold and not OS.get_cmdline_user_args().has("--dyn-res")


# the frame-time controller on a viewport (krator/dyn_res.gd): made when the spec asks, switched off (and the scale
# put back) when it does not. Returns the node, or null
static func attach_dyn_res(spec: Dictionary, vp: Viewport) -> Node:
	if vp == null:
		return null
	var node: Node = vp.get_meta(DYN_RES_NODE) if vp.has_meta(DYN_RES_NODE) and is_instance_valid(vp.get_meta(DYN_RES_NODE)) else null
	var budget := float((CAPS.get(str(spec.get("tier", "")), {}) as Dictionary).get("frame_ms", 0.0))
	var want := bool(spec.get("dyn_res", false)) and budget > 0.0 and not dyn_res_held()
	if not want:
		if node != null:
			node.call("configure", 0.0, float(spec["scale"]), float(spec["scale"]))
		return null
	if node == null:
		node = KratorDynResS.new()
		node.name = DYN_RES_NODE
		vp.set_meta(DYN_RES_NODE, node)
		vp.add_child.call_deferred(node)   # deferred: a host calls apply from its _ready, when the root takes no child
	var hi := float(spec["scale"])
	node.call("configure", budget, minf(float(spec.get("dyn_res_min", 0.6)), hi), hi)
	return node


# the sky's side (krator/sky.gd): its cloud layers at half resolution or full
static func apply_sky(spec: Dictionary, sky: Node) -> void:
	if sky != null and "half_res_clouds" in sky:
		sky.half_res_clouds = bool(spec.get("sky_half", false))


static func apply_stream(spec: Dictionary, stream: KratorWorldStream) -> void:
	if stream == null:
		return
	stream.cells = bool(spec.get("cells", true)) and OS.get_environment("KRATOR_CELLS") != "0"
	KratorWorldGrass.dress = bool(spec.get("dress", false))   # P7, P8 (krator/world_grass.gd)
	KratorWorldGrass.trample_enabled = bool(spec.get("trample", true))
	stream.flora_lod_px = float(spec.get("lod_px", 0.0)) if stream.cells else 0.0   # the wild forest's pools by distance band
	stream.flora_impostors = bool(spec.get("impostors", false))
	stream.cells_px = float(spec.get("cull_px", 4.0))
	stream.room_ambient = bool(spec.get("room_ambient", false))
	stream.occluders = bool(spec.get("occlusion", false)) and OS.get_environment("KRATOR_OCCLUDERS") != "0"


static func _msaa(samples: int) -> int:
	if samples >= 8:
		return Viewport.MSAA_8X
	if samples >= 4:
		return Viewport.MSAA_4X
	if samples >= 2:
		return Viewport.MSAA_2X
	return Viewport.MSAA_DISABLED


static func _aniso(taps: int) -> int:
	if taps >= 16:
		return Viewport.ANISOTROPY_16X
	if taps >= 8:
		return Viewport.ANISOTROPY_8X
	if taps >= 4:
		return Viewport.ANISOTROPY_4X
	if taps >= 2:
		return Viewport.ANISOTROPY_2X
	return Viewport.ANISOTROPY_DISABLED


# The sun's shadow texel in each split, metres, for a camera of vertical field `fov_deg` and `aspect`: each split's slice
# of the view is fitted in a square the size of its bounding sphere (the engine keeps shadows stable that way), and four
# splits share the atlas as halves. The bar's near-shadow row reads the first number (3 cm or under within 15 m).
static func shadow_texels(spec: Dictionary, fov_deg := 58.0, aspect := 16.0 / 9.0, near := 0.3) -> Array:
	var D := float(spec["shadow_max"])
	var sp: Array = spec["shadow_splits"]
	var edges := [near, D * float(sp[0]), D * float(sp[1]), D * float(sp[2]), D]
	var th := tan(deg_to_rad(fov_deg) * 0.5)
	var per_split := float(spec["shadow_atlas"]) * 0.5
	var out := []
	for i in 4:
		var n := float(edges[i])
		var f := float(edges[i + 1])
		var h := f * th
		var w := h * aspect
		var half := (f - n) * 0.5
		var radius := sqrt(w * w + h * h + half * half)
		out.append(2.0 * radius / per_split)
	return out


# Write a spec to the scene. env and sun come from krator/sky.gd (or any rig); vp is the viewport that draws the world.
# Returns {tier, set: {property: value}, texels: [m a split], warning?}. Safe headless: the server calls do nothing there.
# What a newer engine offers that this rig can use (the plan's step 9: Godot 4.8 adds screen-space contact shadows, on
# the environment and the directional light, and multi-bounce ambient occlusion). Found by name on the objects
# themselves, so the same script runs on 4.7.2, where the lists come back empty, and on 4.8. The names were not read
# from a 4.8 build (none could be run where this was written): a property counts when it is a bool or a number whose
# name holds one of the words below. {contact_shadows: [[object, name]...], ao_multibounce: [...]}
const NEWER_WORDS := {"contact_shadows": ["contact_shadow", "sscs"], "ao_multibounce": ["multibounce", "multi_bounce"]}

static func newer(env: Environment, sun: DirectionalLight3D) -> Dictionary:
	var out := {"contact_shadows": [], "ao_multibounce": []}
	for obj in [env, sun]:
		if obj == null:
			continue
		for p in (obj as Object).get_property_list():
			if not (int(p["type"]) in [TYPE_BOOL, TYPE_FLOAT, TYPE_INT]) or (int(p["usage"]) & PROPERTY_USAGE_STORAGE) == 0:
				continue
			var nm := str(p["name"]).to_lower()
			for k in NEWER_WORDS:
				for w in NEWER_WORDS[k]:
					if nm.contains(w) and (nm.ends_with("enabled") or int(p["type"]) == TYPE_BOOL):
						(out[k] as Array).append([obj, str(p["name"])])
						break
	return out


static func apply(spec: Dictionary, env: Environment, sun: DirectionalLight3D, vp: Viewport) -> Dictionary:
	var rep := {"tier": str(spec.get("tier", "?")), "set": {}, "texels": shadow_texels(spec)}
	KratorFaunaLod.set_slope_tier(str(spec.get("tier", "high")))
	# every interior rig made from here on takes the tier's portals and probes (kit_lighting.gd create_rig), and a hero
	# interior its VoxelGI (look_voxel_gi)
	KratorKitLighting.rig_look = {"area_portals": bool(spec.get("area_portals", true)), "interior_probes": bool(spec.get("interior_probes", true)), "voxel_gi": bool(spec.get("voxel_gi", false))}
	var nw := newer(env, sun)
	rep["newer"] = {}
	for k in nw:
		var names := []
		for pr in nw[k]:
			(pr[0] as Object).set(str(pr[1]), bool(spec.get(k, false)))
			names.append(str(pr[1]))
		rep["newer"][k] = names
	if spec.has("warning"):
		rep["warning"] = spec["warning"]
	var S: Dictionary = rep["set"]
	if sun != null:
		var sp: Array = spec["shadow_splits"]
		sun.shadow_enabled = true
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = float(spec["shadow_max"])
		sun.directional_shadow_split_1 = float(sp[0])
		sun.directional_shadow_split_2 = float(sp[1])
		sun.directional_shadow_split_3 = float(sp[2])
		sun.directional_shadow_blend_splits = bool(spec["shadow_blend"])
		sun.directional_shadow_fade_start = float(spec["shadow_fade"])
		sun.light_angular_distance = float(spec["shadow_angular"])
		sun.shadow_caster_mask = int(spec["shadow_casters"])
		sun.light_volumetric_fog_energy = float(spec["vfog_sun_energy"])
		S["sun.directional_shadow_max_distance"] = sun.directional_shadow_max_distance
		S["sun.light_angular_distance"] = sun.light_angular_distance
	KratorWeather.apply(spec)
	KratorDetail.apply(spec)
	S["k_weather"] = float(spec.get("weather", 0.0))
	# the clouds' shadow on the lit world (lib/klight): the sky's own globals place it, so a scene with no sky is unchanged
	RenderingServer.global_shader_parameter_set("k_cloud_shade_on", 1.0 if bool(spec.get("cloud_shade", false)) else 0.0)
	S["k_cloud_shade_on"] = bool(spec.get("cloud_shade", false))
	# the textured moss and lichen (krator/kmoss.gd): only where its images are on disk, or once it is bound
	var moss_v := Vector2(float(spec.get("moss", 0.0)), float(spec.get("lichen", 0.0)))
	if moss_v == Vector2.ZERO or KratorMoss._bound or moss_ready():
		KratorMoss.apply(moss_v.x, moss_v.y)
		S["k_moss"] = moss_v
	else:
		S["k_moss"] = "skipped: core/materials/library moss or lichen set not on disk"
	RenderingServer.directional_shadow_atlas_set_size(int(spec["shadow_atlas"]), true)
	RenderingServer.directional_soft_shadow_filter_set_quality(int(spec["shadow_filter"]))
	S["shadow_atlas"] = int(spec["shadow_atlas"])
	if env != null:
		env.tonemap_mode = int(spec["tonemap"])
		env.tonemap_agx_contrast = float(spec["agx_contrast"])
		env.tonemap_agx_white = float(spec["agx_white"])
		env.ssao_enabled = bool(spec["ssao"])
		env.ssao_radius = float(spec["ssao_radius"])
		env.ssao_intensity = float(spec["ssao_intensity"])
		env.ssao_power = float(spec["ssao_power"])
		env.ssil_enabled = bool(spec["ssil"])
		env.sdfgi_enabled = bool(spec["sdfgi"])
		if env.sdfgi_enabled:
			env.sdfgi_cascades = int(spec["sdfgi_cascades"])
			env.sdfgi_min_cell_size = float(spec["sdfgi_min_cell"])
			env.sdfgi_use_occlusion = true
			env.sdfgi_read_sky_light = true
			env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
			env.sdfgi_bounce_feedback = 0.5
		env.glow_enabled = bool(spec["glow"])
		if env.glow_enabled:
			env.glow_intensity = float(spec["glow_intensity"])
			env.glow_bloom = float(spec["glow_bloom"])
			env.glow_hdr_threshold = float(spec["glow_threshold"])
			env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
		env.volumetric_fog_enabled = bool(spec["vfog"])
		if env.volumetric_fog_enabled:
			env.volumetric_fog_density = float(spec["vfog_density"])
			env.volumetric_fog_length = float(spec["vfog_length"])
			env.volumetric_fog_anisotropy = float(spec["vfog_anisotropy"])
			env.volumetric_fog_ambient_inject = 0.3
			# SDFGI lights the fog as well: at the default inject of 1 the air washed the frame out (the plan's appendix A)
			env.volumetric_fog_gi_inject = 0.3 if env.sdfgi_enabled else 1.0
			# the sky draws its own haze (the distance fog leaves it alone too): at 1 the fog whitened a third of the sky
			# toward the sun (the plan's appendix A)
			env.volumetric_fog_sky_affect = float(spec.get("vfog_sky", 0.0))
		env.fog_aerial_perspective = float(spec["aerial"])
		for k in ["ssao_enabled", "ssil_enabled", "sdfgi_enabled", "glow_enabled", "volumetric_fog_enabled", "tonemap_mode", "fog_aerial_perspective"]:
			S["env." + k] = env.get(k)
	RenderingServer.environment_set_ssao_quality(int(spec["ssao_quality"]), bool(spec["ssao_half"]), 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssil_quality(int(spec["ssil_quality"]), true, 0.5, 4, 50.0, 300.0)
	RenderingServer.gi_set_use_half_resolution(bool(spec["sdfgi_half"]))
	RenderingServer.environment_set_sdfgi_frames_to_update_light(RenderingServer.ENV_SDFGI_UPDATE_LIGHT_IN_16_FRAMES)
	var vv := int(spec["vfog_volume"])
	RenderingServer.environment_set_volumetric_fog_volume_size(vv, vv)
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	if vp != null:
		apply_aa(spec, vp)
		vp.use_debanding = bool(spec["deband"])
		vp.anisotropic_filtering_level = _aniso(int(spec["aniso"]))
		vp.mesh_lod_threshold = float(spec["lod_px"])
		vp.use_occlusion_culling = bool(spec["occlusion"])
		S["vp.use_occlusion_culling"] = vp.use_occlusion_culling
		S["vp.msaa_3d"] = vp.msaa_3d
		S["vp.scaling_3d_scale"] = vp.scaling_3d_scale
		S["vp.scaling_3d_mode"] = vp.scaling_3d_mode
		S["vp.screen_space_aa"] = vp.screen_space_aa
		S["vp.use_taa"] = vp.use_taa
		S["dyn_res"] = attach_dyn_res(spec, vp) != null
	if spec.has("vsync") and DisplayServer.get_name() != "headless":   # only where the settings or --vsync= ask
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(spec["vsync"]) else DisplayServer.VSYNC_DISABLED)
		S["vsync"] = bool(spec["vsync"])
	return rep


# the viewport's anti-aliasing and 3D scale. aa_mode "msaa" is the rig as it was (the msaa and aa keys; --aa=taa and
# --aa=fsr2 still work beside MSAA); "taa" and "fsr2" are the temporal modes, MSAA off under both (FSR 2 brings its own
# temporal pass, so use_taa is off under it). Not judged on a GPU: the wind, cape, crowd and water shaders move vertices
# and may ghost under either (FEATURE-GAP: TAA)
static func apply_aa(spec: Dictionary, vp: Viewport) -> void:
	if vp == null:
		return
	var mode := str(spec.get("aa_mode", "msaa"))
	var aa := str(spec["aa"])
	var temporal := mode == "taa" or mode == "fsr2"
	vp.msaa_3d = Viewport.MSAA_DISABLED if temporal else _msaa(int(spec["msaa"]))
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if aa == "smaa" else (Viewport.SCREEN_SPACE_AA_FXAA if aa == "fxaa" else Viewport.SCREEN_SPACE_AA_DISABLED)
	vp.use_taa = mode == "taa" or (mode == "msaa" and aa == "taa")
	if mode == "fsr2" or (mode == "msaa" and aa == "fsr2"):
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
	elif str(spec["upscale"]) == "fsr1":
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	else:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = float(spec["scale"])


# what the settings menu changes, written to a running scene without the rest of `apply` (a host's own changes to the
# environment stay): SDFGI, the anti-aliasing and scale, the frame-time controller, eye adaptation, vsync
static func apply_live(spec: Dictionary, env: Environment, vp: Viewport, cam: Camera3D = null) -> void:
	if env != null:
		env.sdfgi_enabled = bool(spec["sdfgi"])
		if env.sdfgi_enabled:
			env.sdfgi_cascades = int(spec["sdfgi_cascades"])
			env.sdfgi_min_cell_size = float(spec["sdfgi_min_cell"])
			env.sdfgi_use_occlusion = true
			env.sdfgi_read_sky_light = true
			env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
			env.sdfgi_bounce_feedback = 0.5
		if env.volumetric_fog_enabled:
			env.volumetric_fog_gi_inject = 0.3 if env.sdfgi_enabled else 1.0
		RenderingServer.gi_set_use_half_resolution(bool(spec["sdfgi_half"]))
	if vp != null:
		apply_aa(spec, vp)
		attach_dyn_res(spec, vp)
	apply_camera(spec, cam)
	if spec.has("vsync") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(spec["vsync"]) else DisplayServer.VSYNC_DISABLED)


# one line for a log or a HUD
static func describe(spec: Dictionary) -> String:
	var tx := shadow_texels(spec)
	return "look %s: shadow %d m on %d (texel %.1f cm), msaa %dx, aa %s, scale %.2f, ssao %s, ssil %s, gi %s, glow %s; air: aerial %.2f, mist %.1f, vfog %s, volumes %s, emitters %d, leaves %d; cells %s, occlusion %s, lod %.1f px, weather %.1f, detail %.1f, tangents %s" % [
		str(spec.get("tier", "?")), int(spec["shadow_max"]), int(spec["shadow_atlas"]), float(tx[0]) * 100.0, int(spec["msaa"]), str(spec["aa"]),
		float(spec["scale"]), _on(spec["ssao"]), _on(spec["ssil"]), _on(spec["sdfgi"]), _on(spec["glow"]),
		float(spec.get("aerial", 0.0)), float(spec.get("mist", 0.0)), _on(spec["vfog"]), _on(spec.get("fog_volumes", false)), int(spec.get("emitters", 0)), int(spec.get("leaves", 0)),
		_on(spec.get("cells", false)), _on(spec.get("occlusion", false)), float(spec.get("lod_px", 1.0)), float(spec.get("weather", 0.0)), float(spec.get("detail", 0.0)), _on(spec.get("tangents", false))]


static func _on(v) -> String:
	return "on" if bool(v) else "off"
