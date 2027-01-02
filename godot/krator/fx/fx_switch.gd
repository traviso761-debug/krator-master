class_name KFxSwitch
extends RefCounted
## The switches for the effects of krator/fx/ where they are wired into the game (README.md, "Wired in"). Each is on
## unless the command line or a host turns it off:
##   godot ... '--' --fx-off=town_fire,aurora       these off (names below; "all" for every one)
##   KFxSwitch.set_on("lightning", false)           from code, before the thing that reads it is built
## A switch is read where the effect is made (a fire placed, a splash emitter built, a strike), so turning one off later
## changes what is made from then on, not what already stands.

const NAMES := {
	"town_fire": "the fire picks in kit buildings' hearths and braziers (krator/kit_lighting.gd)",
	"bonfire": "the fire picks, with heat haze, for Skywatch's bonfires (skywatch/sw_citadel_builder.gd)",
	"rain_splash": "crowns and droplets for the rain's splashes (krator/weather_volumes.gd)",
	"weather_cover": "what the weather leaves on the ground round the eye (krator/weather_volumes.gd)",
	"lightning": "the storm's strike drawn by KLightning (krator/weather_volumes.gd)",
	"aurora": "the aurora on the shared sky at night in cold and frozen climates (krator/weather_control.gd)",
	"playa_cracks": "the cracked-ground overlay on Esper's salt crust (esper/es_ground.gd)",
	"parallax_ice": "parallax ice on the exported frozen water (krator/water_import.gd)",
	"status_fx": "KStatusFx on the statuses of tracked fighters (krator/combat/kcombat_fx.gd)",
	"ability_fx": "KStatusFx on uses (krator/party/kparty_combat.gd use_tool)",
	"impact_crack": "a ground crack under a blast (krator/combat/kcombat_fx.gd blast)",
	"slash": "KSlashFx on melee swings and hits (krator/combat/kcombat_director.gd; the licensed pack, when present)",
	"burn": "KBurnFx: burnt-out huts and building chunks go to ash, embers dying in the char (krator/fire/kburnable.gd, krator/destruct/kdestructible.gd)",
	"dissolve": "KDissolve: a teleporter's user forms out of the air where it lands (krator/party/kparty_combat.gd blink)",
	"shield": "KShield: the shield arm's bubble, rippling where it is struck (krator/combat/kcombat_fx.gd shield)",
	"khighlight": "what one can use, read, open or take outlined while Alt or Ctrl is held (krator/interact/khighlight.gd)",
	"steam": "KSteamPlume over the cauldron and steam-kiln hero stations (krator/hero_station_rig.gd)",
	"sn_sound": "the Sanctum's own sound: its rooms' echoes, beds, doors, steps (sanctum/sn_audio.gd)",
	"sn_grade": "the Sanctum's colour table: no red, some blue left in the darks (sanctum/sn_grade.gd)",
	"sn_calm": "the Sanctum: a polished stone grows rougher where its grain is finer than a pixel (sanctum.gd _deep)",
	"sn_round": "the Sanctum's statues finished round, not left in the 1,900 flat planes they were roughed out in (sanctum/sn_smooth.gd)",
	"sn_soft": "the Sanctum's soft shadows asked for at twenty-four points, not eight (sanctum.gd _deep)",
	"sn_full": "the Sanctum's reflections and bounced light at the screen's full size, not half (sanctum.gd _deep)",
	"sn_atlas": "the Sanctum's shadow maps twice as fine, and room for 148 lamps' of them, not 88 (sanctum.gd _deep)",
	"sn_depth32": "the Sanctum's lamps: 32 bits of depth in their shadows, not 16 (sanctum.gd _deep)",
	"sn_own": "the Sanctum: the visitor throws a shadow like anybody else (sanctum.gd _tick_own)",
	"sn_sorted": "the Sanctum's bounced light: each zone names the lamps that bounce, no more than the engine takes (sn_light.gd choose)",
	"sn_folds": "the Sanctum: what stands before an area lamp laid in pieces, so that its light does not go through it (sanctum/sn_kit.gd fit)",
	"sn_noon": "the Sanctum's Forum: dim storeys behind the noon light, and no sky in a closed well's bounced light (sanctum/sn_z_well.gd _light)",
	"sn_edges": "the Sanctum: leaves and openwork blended along their edges, not cut (sanctum/shaders/sn_leaf.gdshader, sn_grille.gdshader)",
	"sn_sunbias": "the Sanctum's far and narrow lamps: their two shadow biases in metres, so that a shadow begins at the foot of what throws it (sn_zone.gd spot)",
	"sn_sunedge": "the Sanctum's sunlight through windows: the edge of its shadows a hand wide, as the sun's is, not half a metre (sn_zone.gd spot)",
	"sn_shafts": "the Sanctum's sunlit rooms: the light one sees in the air between a window and the floor (sn_zone.gd shafts, sn_shaft.gdshader)",
	"sn_grille": "the Sanctum's well: its parapets openwork near by, not plates of bronze (sanctum/shaders/sn_grille.gdshader)",
	"sn_glim": "the Sanctum: a breath of light in a drawer that stands open, as much as the room's exposure lets one see (sanctum/sn_touch.gd _look_in)",
	"sn_airs": "the Sanctum's air room by room: how thick it is and how far the eye opens (sanctum.gd _room_air)",
	"muzzle": "a gun's flash at its mouth, Binbun's pack (krator/combat/kcombat_fx.gd muzzle; kparty_combat, the launchers)",
	"sea_fft": "the FFT open sea, the licensed pack, when present (krator/water_fx/ksea_fft.gd)",
	"fall_dress": "the Stylized Waterfall dressing on hero falls, the licensed pack, when present (krator/water_fx/kfall_dress.gd)",
	"stalker_ambush_fx": "KStalkerSandFx: buried sand mound, seismic cracks, eruption geyser, sand clods, chassis shedding, and foot-plant dust puffs on Stalker ambushes (krator/fx/stalker_sand_fx.gd)",
}

static var _off = null   # name -> true, read from the command line once


static func _load() -> void:
	if _off != null:
		return
	_off = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fx-off="):
			for n in a.trim_prefix("--fx-off=").split(",", false):
				if n == "all":
					for k in NAMES:
						_off[k] = true
				else:
					_off[n] = true


static func on(name: String) -> bool:
	_load()
	return not _off.has(name)


static func set_on(name: String, v: bool) -> void:
	_load()
	if v:
		_off.erase(name)
	else:
		_off[name] = true
