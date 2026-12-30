extends RefCounted
## SKY-COUPLED ELECTRIFIED NIGHT LIGHTING RIG FOR THE PLEASURE DOME OF THE BAY
## Strict discipline:
##   - <= 8 shadow-casting lights across the entire island (keeps RTX 5060 fast & crisp!)
##   - Non-shadow bounce fills + ReflectionProbes for luminous warm marble & cool turquoise pools
##   - Zero volumetric_fog_emission_energy at all hours (zero night fog wash!)
##   - Smoothly driven by `night_w` (0.0 in bright day, 1.0 at night) so the Bay Islet blazes like
##     an electrified cut gemstone across dark Lake Erehwon (LORE.md:193)!

const Plan := preload("res://bay_dome/bd_plan.gd")

const COL_CHANDELIER := Color(1.0, 0.82, 0.50)   # warm 2900K Sultan's incandescent gold
const COL_COVE_GOLD := Color(1.0, 0.74, 0.34)    # dome & peristyle amber uplight
const COL_POOL_TURQ := Color(0.14, 0.86, 0.94)   # underwater turquoise mirror-pool & grotto caustics
const COL_DYNAMO_ARC := Color(0.32, 0.78, 1.0)   # electric dynamo blue-amber arc glow
const COL_WARM_HEARTH := Color(1.0, 0.68, 0.32)  # pavilion hearth & servery warmth

var _lights: Array = []   # [{node, day_e, night_e}]
var _shadow_count := 0


func build(parent: Node3D) -> Dictionary:
	var root := Node3D.new()
	root.name = "BayDomeLights"
	parent.add_child(root)

	var yd := Plan.Y_PODIUM
	var yu := Plan.Y_UNDERCROFT
	var y_gal := Plan.Y_GALLERY

	# ---- 1. GRAND ROTUNDA HERO ELECTRIFICATION (3 shadow casters + strategic fills) ----
	# Shadow #1: Monumental Chandelier Key radiating warm incandescent gold across the rotunda & mirror-pool
	_add_omni(root, "L_ChandelierMain", Vector3(0.0, 19.6, 0.0), COL_CHANDELIER, 0.4, 14.0, 34.0, true)
	# Dome Sky-Glow Uplight (non-shadow, huge radius inside upper drum so all 32 gores & ribs glow richly at night!)
	_add_omni(root, "L_DomeUplight", Vector3(0.0, 29.5, 0.0), COL_COVE_GOLD, 0.0, 16.0, 32.0, false)
	# Central Turquoise Mirror-Pool Underwater Caustic Uplight (paints cool cyan water-bounce on the 8 black columns!)
	_add_omni(root, "L_PoolCaustic", Vector3(0.0, yd + 1.15, 0.0), COL_POOL_TURQ, 0.2, 6.2, 16.5, false)
	# Shadow #2: Checkered Portal & Greek-Key Runner Dramatic Entrance Accent
	_add_omni(root, "L_CheckeredPortal", Vector3(0.0, yd + 4.8, 17.6), COL_CHANDELIER, 0.2, 7.5, 18.0, true)

	# 4 Peristyle Architectural Column-Grazing Uplights (cardinal/quadrant, non-shadow, warm amber gold!)
	for a_deg: float in [45.0, 135.0, 225.0, 315.0]:
		var a := deg_to_rad(a_deg)
		_add_omni(root, "L_Peri_%d" % int(a_deg), Vector3(cos(a) * 19.8, yd + 3.2, sin(a) * 19.8), COL_COVE_GOLD, 0.0, 6.8, 22.0, false)
	# Exterior Dome Flood Accent from North/South eaves so glazed turquoise gores & gold ribs gleam from 180 m out!
	_add_omni(root, "L_ExteriorDomeS", Vector3(0.0, 24.5, 22.0), COL_COVE_GOLD, 0.0, 9.0, 32.0, false)
	_add_omni(root, "L_ExteriorDomeN", Vector3(0.0, 24.5, -22.0), COL_COVE_GOLD, 0.0, 7.5, 30.0, false)

	# ---- 2. ROYAL LANDING GHAT, BARGE & GRAND WATER-STAIR (1 shadow caster + fills) ----
	# Shadow #3: Grand Water-Stair & Mid-Landing Illumination
	_add_omni(root, "L_WaterStairMid", Vector3(0.0, Plan.Y_MID_LANDING + 4.2, 53.5), COL_COVE_GOLD, 0.0, 8.5, 26.0, true)
	# Ghat Beacons & Sultan's Royal Barge harbour glow
	_add_omni(root, "L_GhatBeaconW", Vector3(-13.8, Plan.Y_GHAT + 6.4, 87.5), COL_COVE_GOLD, 0.0, 7.2, 24.0, false)
	_add_omni(root, "L_GhatBeaconE", Vector3(13.8, Plan.Y_GHAT + 6.4, 87.5), COL_COVE_GOLD, 0.0, 7.2, 24.0, false)
	_add_omni(root, "L_RoyalBarge", Vector3(0.0, 3.6, Plan.POS_BARGE.y), COL_CHANDELIER, 0.0, 4.8, 16.0, false)
	_add_omni(root, "L_Forecourt", Vector3(0.0, Plan.Y_PLAZA + 4.6, 34.0), COL_COVE_GOLD, 0.0, 6.2, 22.0, false)

	# ---- 3. COMPANION PAVILIONS & WATER-BRIDGE (2 shadow casters + fills) ----
	# Shadow #4: West Tea & Perfume Pavilion warm hearth & cupola glow
	_add_omni(root, "L_TeaPavilion", Vector3(Plan.POS_TEAHOUSE.x, Plan.Y_PAVILION + 3.4, Plan.POS_TEAHOUSE.y), COL_WARM_HEARTH, 0.2, 7.4, 19.0, true)
	# Shadow #5: East Musicians' & Stargazers' Baradari celestial core glow
	_add_omni(root, "L_EastBaradari", Vector3(Plan.POS_BARADARI.x, Plan.Y_PAVILION + 3.4, Plan.POS_BARADARI.y), COL_CHANDELIER, 0.2, 7.6, 19.0, true)
	# East Lily Canal & Water-Bridge reflection glow
	_add_omni(root, "L_WaterBridge", Vector3(Plan.POS_BRIDGE_C.x, Plan.Y_PLAZA + 3.2, Plan.POS_BRIDGE_C.y), COL_COVE_GOLD, 0.0, 4.5, 16.0, false)

	# ---- 4. SUBMERGED WATER-GROTTO, OIL-DYNAMO ROOM & FEAST SERVERY (3 shadow casters + fills) ----
	# Shadow #6: Submerged Grotto underwater turquoise caustic bounce (always gently active inside cave, amplified at night!)
	_add_omni(root, "L_GrottoCaustic", Vector3(0.0, 2.35, -6.5), COL_POOL_TURQ, 2.8, 8.2, 22.0, true)
	_add_omni(root, "L_GrottoSouth", Vector3(0.0, 3.65, 6.5), COL_WARM_HEARTH, 1.8, 4.8, 16.0, false)
	_add_omni(root, "L_SeaGateGlow", Vector3(0.0, 2.2, -28.0), COL_POOL_TURQ, 1.0, 5.2, 18.0, false)

	# Shadow #7: Sultan's Oil-Dynamo Electric Room (blazing electric cyan + warm copper glow!)
	_add_omni(root, "L_DynamoArc", Vector3(-15.8, yu + 3.4, 0.0), COL_DYNAMO_ARC, 2.6, 7.2, 18.5, true)
	_add_omni(root, "L_DynamoWarm", Vector3(-12.2, yu + 3.6, -2.5), COL_WARM_HEARTH, 2.0, 5.4, 15.0, false)

	# Shadow #8: Royal Feast Servery & Ice Vault (warm golden copper lamps)
	_add_omni(root, "L_ServeryMain", Vector3(15.2, yu + 3.6, 0.5), COL_WARM_HEARTH, 3.2, 6.8, 18.5, true)
	_add_omni(root, "L_ServantStair", Vector3(Plan.POS_SERVANT_STAIR.x, yd + 2.5, Plan.POS_SERVANT_STAIR.y), COL_WARM_HEARTH, 1.5, 3.6, 12.0, false)

	# ---- 5. STRATEGIC REFLECTION PROBES (gives polished marble, gold & pools realistic reflections!) ----
	_add_probe(root, "Probe_Rotunda", Vector3(0.0, 20.0, 0.0), Vector3(34.0, 26.0, 34.0), true, 0.85)
	_add_probe(root, "Probe_Grotto", Vector3(0.0, 3.2, -5.0), Vector3(22.0, 7.5, 38.0), true, 0.70)
	_add_probe(root, "Probe_Dynamo", Vector3(-16.0, 3.4, 0.0), Vector3(15.0, 6.5, 26.0), true, 0.70)
	_add_probe(root, "Probe_Servery", Vector3(16.0, 3.4, 0.0), Vector3(15.0, 6.5, 26.0), true, 0.70)

	return {"total_lights": _lights.size(), "shadow_lights": _shadow_count}


func _add_omni(parent: Node3D, nm: String, pos: Vector3, col: Color, day_e: float, night_e: float, rng: float, shadow: bool) -> void:
	var l := OmniLight3D.new()
	l.name = nm
	l.position = pos
	l.light_color = col
	l.light_energy = day_e
	l.omni_range = rng
	l.omni_attenuation = 1.35
	l.shadow_enabled = shadow
	if shadow:
		l.shadow_bias = 0.08
		l.shadow_normal_bias = 1.2
		l.omni_shadow_mode = OmniLight3D.SHADOW_CUBE
		_shadow_count += 1
	parent.add_child(l)
	_lights.append({"node": l, "day_e": day_e, "night_e": night_e})


func _add_probe(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, interior: bool, intensity: float) -> void:
	var rp := ReflectionProbe.new()
	rp.name = nm
	rp.position = pos
	rp.size = sz
	rp.interior = interior
	rp.intensity = intensity
	rp.box_projection = true
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	parent.add_child(rp)


## Smoothly updates all island lighting according to sky-coupled night weight (0 = bright day, 1 = full night).
func update_night(night_w: float) -> void:
	var nw := clampf(night_w, 0.0, 1.0)
	for rec: Dictionary in _lights:
		var l: OmniLight3D = rec["node"]
		var e := lerpf(float(rec["day_e"]), float(rec["night_e"]), nw)
		l.light_energy = e
		l.visible = e > 0.02
