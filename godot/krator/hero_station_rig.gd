# Unified Runtime Driver for all 224 Krator Animated Hero Station `.glb` Rigs (`KratorHeroStationRig`)
# Supports both Family A (16 Rift/Dalab/Fellgangs/Kimr stations with baked `AnimationPlayer` idle + trigger clips)
# and Family B (28 Xanadu/Oidong/Jimjam/Ardent/Dilihan/Catch-Bowl/Stalker stations with procedural `Pivot_*` nodes),
# converts runtime `GLTFDocument` `*-convcolonly` / `*Collider*` meshes into `StaticBody3D` convex shapes,
# upgrades emissive `Socket_*Glow*` / `*Flame*` / `BeamOriginMarker` / `Pivot_*Light*` markers into real-time lights,
# and exposes `[E]` player interaction + `sim_crowd` NPC operator transforms and animation metadata.
class_name KratorHeroStationRig
extends Node3D

const STATION_SPECS: Dictionary = {
	# --- XANADU (6) ---
	"theodiga_great_prayer_wheel": {
		"glb_path": "res://data/xanadu/theodiga_great_prayer_wheel.glb",
		"culture": "xanadu",
		"title": "Great Prayer Wheel of Theodiga",
		"prompt": "Turn Great Prayer Wheel",
		"lore": "Ten thousand gilt-copper mantra leaves revolve on a yak-tallow spindle, striking the lotus bronze chime once each turn.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "bell",
	},
	"azure_dream_shutter_and_cot": {
		"glb_path": "res://data/xanadu/azure_dream_shutter_and_cot.glb",
		"culture": "xanadu",
		"title": "Lotus Dream-Turning Shutter & Cot",
		"prompt": "Winch Lotus Shutter",
		"lore": "Ratcheted cedar louvers meter alpine twilight across the sleeper's cot during the monastic dream-turning vigil.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.05,
		"audio_kind": "winch",
	},
	"beacon_shutter_searchlight": {
		"glb_path": "res://data/xanadu/beacon_shutter_searchlight.glb",
		"culture": "xanadu",
		"title": "Beacon Sound-Grid Shutter Searchlight",
		"prompt": "Key Sound-Grid Searchlight",
		"lore": "Parabolic speculum mirrors and balanced brass louvers flash long-range optical cadence across the cloud sea.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.20,
		"audio_kind": "clock",
	},
	"flashing_eye_heliograph": {
		"glb_path": "res://data/xanadu/flashing_eye_heliograph.glb",
		"culture": "xanadu",
		"title": "Flashing-Eye Rim Heliograph",
		"prompt": "Key Speculum Heliograph",
		"lore": "Mounted on the 1,629 m cone rim, twin silvered speculum plates relay cipher flashes from Peak watchposts to Gihon.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.18,
		"audio_kind": "clock",
	},
	"gihon_fifth_bullion_scale": {
		"glb_path": "res://data/xanadu/gihon_fifth_bullion_scale.glb",
		"culture": "xanadu",
		"title": "Fifth-Bullion Treasury Assay Balance",
		"prompt": "Weigh Golden Tears Bullion",
		"lore": "Agate knife-edges weigh Gihon's crown fifth of alluvial gold tears against sealed jade standard weights.",
		"npc_clip": "craft_bench",
		"npc_prop": "xan_mint_assay_balance",
		"operator_offset": Vector3(0.0, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "bell",
	},
	"gihon_qud_coin_press": {
		"glb_path": "res://data/xanadu/gihon_qud_coin_press.glb",
		"culture": "xanadu",
		"title": "Gihon Royal Silver Qud Screw-Press",
		"prompt": "Strike Silver Qud",
		"lore": "Lead-weighted bronze fly-bars whip down a triple-start screw to stamp annealed silver planchets in a single blow.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "xan_qud_die_hammer",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.0,
		"audio_kind": "press",
	},

	# --- OIDONG (2) ---
	"longsong_hall_of_hours_clocks": {
		"glb_path": "res://data/oidong/longsong_hall_of_hours_clocks.glb",
		"culture": "oidong",
		"title": "Hall of Hours Vernier Water-Chronometer",
		"prompt": "Inspect Vernier Chronometer",
		"lore": "Constant-head clepsydra buckets trip an escapement wheel driving the gilded celestial globe and drift vernier dial.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"longsong_woodblock_press": {
		"glb_path": "res://data/oidong/longsong_woodblock_press.glb",
		"culture": "oidong",
		"title": "Longsong Scriptorium Woodblock Press",
		"prompt": "Pull Sutra Woodblock Proof",
		"lore": "Seasoned pearwood blocks inked with pine-soot lampblack transfer crisp canonical folios onto mulberry bark paper.",
		"npc_clip": "craft_bench",
		"npc_prop": "hist_ink_brayer",
		"operator_offset": Vector3(0.0, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.0,
		"audio_kind": "press",
	},

	# --- JIMJAM (4) ---
	"jj_companion_bell_escapement_rig": {
		"glb_path": "res://data/jimjam/jj_companion_bell_escapement_rig.glb",
		"culture": "jimjam",
		"title": "Companion Bell-Tower Water Escapement",
		"prompt": "Check Water-Clock Escapement",
		"lore": "Sinking copper floats meter the Companion's synodic transit, tripping the bronze tower striker on each quarter-watch.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.28,
		"audio_kind": "bell",
	},
	"jj_kauntavan_block_press_rig": {
		"glb_path": "res://data/jimjam/jj_kauntavan_block_press_rig.glb",
		"culture": "jimjam",
		"title": "Kauntavan Almanac & Kalamkari Press",
		"prompt": "Press Palm-Folio Sheet",
		"lore": "Teak capstan bars drive a polished rosewood platen onto mordant-dyed cloth and ephemeris broadsheets.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.0,
		"audio_kind": "press",
	},
	"jj_kulam_shaduf_screw_rig": {
		"glb_path": "res://data/jimjam/jj_kulam_shaduf_screw_rig.glb",
		"culture": "jimjam",
		"title": "Kulam Bund Shaduf & Archimedes Screw",
		"prompt": "Crank Archimedes Tank Screw",
		"lore": "Paired counterweighted sweeps and a pitched teak helix lift silt-rich tank water into the upper paddy channels.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "winch",
	},
	"jj_updraft_clinker_kiln_rig": {
		"glb_path": "res://data/jimjam/jj_updraft_clinker_kiln_rig.glb",
		"culture": "jimjam",
		"title": "Updraft Clinker & Terracotta Brick Kiln",
		"prompt": "Regulate Kiln Draft",
		"lore": "Rice-husk and tamarind char roar behind iron dampers, vitrifying dense hydraulic clinker for canal locks.",
		"npc_clip": "ual_repair",
		"npc_prop": "baker_peel",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "flame",
	},

	# --- ARDENT (6) ---
	"ard_bronze_bell_gun_casting_pit": {
		"glb_path": "res://data/ardent/ard_bronze_bell_gun_casting_pit.glb",
		"culture": "ardent",
		"title": "Ardent Bell & Ordnance Casting Pit",
		"prompt": "Slew Bronze Pour Ladle",
		"lore": "Geared slewing jibs swing white-hot gunmetal from the reverberatory tap into loam-cored cannon and belfry molds.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "ard_bellfounder_crucible",
		"operator_offset": Vector3(0.0, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.10,
		"audio_kind": "flame",
	},
	"ard_cooperage_charring_cresset_rig": {
		"glb_path": "res://data/ardent/ard_cooperage_charring_cresset_rig.glb",
		"culture": "ardent",
		"title": "Cooperage Oak-Tun Charring Cresset",
		"prompt": "Char Oak Whisky Tun",
		"lore": "Steamed white-oak staves revolve over a blazing shaving cresset to toast caramelized spirit casks.",
		"npc_clip": "crank_windlass",
		"npc_prop": "ard_cooper_croze_and_hoop",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.20,
		"audio_kind": "flame",
	},
	"ard_saltpeter_bronze_stamp_mill": {
		"glb_path": "res://data/ardent/ard_saltpeter_bronze_stamp_mill.glb",
		"culture": "ardent",
		"title": "Non-Sparking Bronze Saltpeter Stamp Mill",
		"prompt": "Engage Bronze Powder Stamps",
		"lore": "Four cam-lifted phosphor-bronze shoes pound refined saltpeter and alder charcoal in wetted hornbeam mortars.",
		"npc_clip": "ual_carry",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "press",
	},
	"ard_swan_neck_pot_still_rig": {
		"glb_path": "res://data/ardent/ard_swan_neck_pot_still_rig.glb",
		"culture": "ardent",
		"title": "Hammered Copper Swan-Neck Pot Still",
		"prompt": "Sample Spirit-Safe Cut",
		"lore": "Peat smoke warms the onion kettle while padlocked brass spirit-safes divide foreshots from the heart of the run.",
		"npc_clip": "pour_high_chai",
		"npc_prop": "ard_excise_valinch_thief",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.12,
		"audio_kind": "flame",
	},
	"ard_tolbooth_muster_bell_rig": {
		"glb_path": "res://data/ardent/ard_tolbooth_muster_bell_rig.glb",
		"culture": "ardent",
		"title": "Tolbooth Free-Company Muster Bell",
		"prompt": "Ring Free-Company Muster Bell",
		"lore": "Hung in heavy oak stocks above the mercenary bourse, its low iron note summons pike companies to contract.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.06,
		"audio_kind": "bell",
	},
	"ard_vaktberg_screamer_cresset_rig": {
		"glb_path": "res://data/ardent/ard_vaktberg_screamer_cresset_rig.glb",
		"culture": "ardent",
		"title": "Vaktberg Screamer Tar-Beacon Cresset",
		"prompt": "Trip Screamer Tar-Beacon",
		"lore": "Pine-pitch cauldrons fitted with slotted venturi flues howl across the pass whenever the border trip-lever drops.",
		"npc_clip": "ual_lantern",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.12,
		"audio_kind": "flame",
	},

	# --- DILIHAN (3) ---
	"dil_aidol_quiet_copy_lathe": {
		"glb_path": "res://data/dilihan/dil_aidol_quiet_copy_lathe.glb",
		"culture": "dilihan",
		"title": "Quiet-Copy Precision Rifling Lathe",
		"prompt": "Bore Rifled Barrel",
		"lore": "A lead-screw follower traces an ancient Aidol master mandrel, cutting mirror-true spiral grooves by treadle power.",
		"npc_clip": "grind_lens_rotary",
		"npc_prop": "dil_aidol_caliper_lockplate",
		"operator_offset": Vector3(0.0, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.22,
		"audio_kind": "clock",
	},
	"dil_kotgeta_tin_stamp_mill": {
		"glb_path": "res://data/dilihan/dil_kotgeta_tin_stamp_mill.glb",
		"culture": "dilihan",
		"title": "Kotgeta Skarn Cassiterite Stamp Mill",
		"prompt": "Sluice Cassiterite Stamps",
		"lore": "Overshot mountain flumes turn the cam barrel, crushing dark tin-stone skarn onto stepped buddle washing tables.",
		"npc_clip": "ual_carry",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.28,
		"audio_kind": "press",
	},
	"iziz_palace_signal_heliograph_rig": {
		"glb_path": "res://data/dilihan/iziz_palace_signal_heliograph_rig.glb",
		"culture": "dilihan",
		"title": "Iziz Lantern-Dome Optical Cipher Rig",
		"prompt": "Transmit Cut Optical Cipher",
		"lore": "Vernier azimuth rings and spring-loaded brass shutters flash encrypted gubernatorial dispatches down the Cut.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.16,
		"audio_kind": "clock",
	},

	# --- CATCH-BOWL (5) ---
	"catch_bab_al_hawa_shaft_winch": {
		"glb_path": "res://data/catch_bowl/catch_bab_al_hawa_shaft_winch.glb",
		"culture": "catch_bowl",
		"title": "Bab al-Hawa Bore-Head Diving Winch",
		"prompt": "Lower Bore-Diver Cage",
		"lore": "Twin braided-iron cable drums lower lamp-bearing bore divers down the warm artesian rising main.",
		"npc_clip": "crank_windlass",
		"npc_prop": "car_bore_diver_lamp_hook",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.18,
		"audio_kind": "winch",
	},
	"dasri_saqiya_salt_rake_rig": {
		"glb_path": "res://data/catch_bowl/dasri_saqiya_salt_rake_rig.glb",
		"culture": "catch_bowl",
		"title": "Dasri Solta Brine-Pan Saqiya",
		"prompt": "Open Halite Brine Sluice",
		"lore": "Wooden crown-gears driven by a salt-crusted sweep lift saturated pink brine across crystallizing halite pans.",
		"npc_clip": "walk_lead",
		"npc_prop": "dasri_halite_adze",
		"operator_offset": Vector3(0.0, 0.0, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "winch",
	},
	"gills_pipe_corer_gashouse_rig": {
		"glb_path": "res://data/catch_bowl/gills_pipe_corer_gashouse_rig.glb",
		"culture": "catch_bowl",
		"title": "White Gills Brucite Pipe-Corer & Gas Bell",
		"prompt": "Vent Brucite Core Bell",
		"lore": "Water-sealed iron bells capture seep hydrogen from hollow brucite chimneys while rotary corers tap fresh vents.",
		"npc_clip": "crank_windlass",
		"npc_prop": "hist_gills_brucite_corer",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.22,
		"audio_kind": "flame",
	},
	"twins_red_cistern_portcullis_rig": {
		"glb_path": "res://data/catch_bowl/twins_red_cistern_portcullis_rig.glb",
		"culture": "catch_bowl",
		"title": "Twins Red Cistern Basalt Portcullis",
		"prompt": "Winch Basalt Portcullis",
		"lore": "Counterweighted sinter blocks balance a monolithic basalt water-gate guarding the Twins caravan cisterns.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.0,
		"audio_kind": "winch",
	},
	"twins_sinter_weighbridge_rig": {
		"glb_path": "res://data/catch_bowl/twins_sinter_weighbridge_rig.glb",
		"culture": "catch_bowl",
		"title": "Sinter-Gate Caravan Toll Weighbridge",
		"prompt": "Tare Caravan Weighbridge",
		"lore": "Compound under-deck levers register every laden camel and salt dray onto notched Two-Horns tally sticks.",
		"npc_clip": "ops_cipher_write",
		"npc_prop": "car_two_horns_split_tally",
		"operator_offset": Vector3(0.0, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.08,
		"audio_kind": "press",
	},

	# --- STALKER RANGE (2) ---
	"siphon_arete_rim_windlass": {
		"glb_path": "res://data/stalker_range/siphon_arete_rim_windlass.glb",
		"culture": "stalker_range",
		"title": "Siphon Arete Rim Cliff-Haul Windlass",
		"prompt": "Haul Machine-Wax Basket",
		"lore": "Anchored into columnar basalt above the maar abyss, its slewing jib hauls salvaged Aidol wax and condensates.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.16,
		"audio_kind": "winch",
	},
	"stalker_pneumatic_gategun_turret": {
		"glb_path": "res://data/stalker_range/stalker_pneumatic_gategun_turret.glb",
		"culture": "stalker_range",
		"title": "Stalker Gate Twin Pneumatic Turret",
		"prompt": "Traverse Pneumatic Gategun",
		"lore": "Flask-charged air reservoirs hurl heavy iron darts from twin recoiling barrels without betraying smoke or flash.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.14,
		"audio_kind": "press",
	},

	# --- LIZARDMEN (4 — Family A Baked AnimationPlayer) ---
	"liz_bianzhong_silent_bell_rack_rig": {
		"glb_path": "res://data/lizardmen/liz_bianzhong_silent_bell_rack_rig.glb",
		"culture": "lizardmen",
		"title": "Tuatara Bianzhong Two-Tone Bell Rack",
		"prompt": "Sound Bianzhong Chord",
		"lore": "Almond-sectioned bronze bells vibrate with sub-audible harmonic beats felt through the temple's flooded stone floor.",
		"npc_clip": "orate",
		"npc_prop": "liz_tuatara_coil_bell_staff",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "bell",
	},
	"liz_nest_fermat_incubation_cradle_rig": {
		"glb_path": "res://data/lizardmen/liz_nest_fermat_incubation_cradle_rig.glb",
		"culture": "lizardmen",
		"title": "Fermat Spiral Spore Incubation Cradle",
		"prompt": "Tend Spore Incubation Cradle",
		"lore": "Bioluminescent spore canopies breathe warm damp air over clutches arranged in golden-angle phyllotaxis.",
		"npc_clip": "kneel_pray",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"liz_panemone_reed_windmill_rig": {
		"glb_path": "res://data/lizardmen/liz_panemone_reed_windmill_rig.glb",
		"culture": "lizardmen",
		"title": "Reedlake Woven-Sedge Panemone Mill",
		"prompt": "Trim Reed Panemone Baffles",
		"lore": "Curved fen-reed baffles funnel marsh gusts into a vertical timber shaft grinding lotus meal and dyestuffs.",
		"npc_clip": "ual_carry",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.60),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"liz_reliquary_coil_armillary_rig": {
		"glb_path": "res://data/lizardmen/liz_reliquary_coil_armillary_rig.glb",
		"culture": "lizardmen",
		"title": "Komodo Recursive Droste Reliquary Coil",
		"prompt": "Consult Droste Reliquary",
		"lore": "Eccentric verdigris rings precess around a suspended relic core where fine dust motes drift slowly skyward.",
		"npc_clip": "kneel_pray",
		"npc_prop": "liz_oracle_bone_stylus_slab",
		"operator_offset": Vector3(0.0, 0.0, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},

	# --- DALAB (4 — Family A Baked AnimationPlayer) ---
	"dalab_god_cabinet_terminal_shrine_rig": {
		"glb_path": "res://data/dalab/dalab_god_cabinet_terminal_shrine_rig.glb",
		"culture": "dalab",
		"title": "Shrine of the Living God-Cabinet",
		"prompt": "Petition the God-Cabinet",
		"lore": "Twin magnetic tape reels whisper behind gilt incense grilles as the teal optical iris dilates in judgment.",
		"npc_clip": "kneel_pray",
		"npc_prop": "dalab_solar_eye_staff",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"dalab_hall_of_reformation_vat_couch_rig": {
		"glb_path": "res://data/dalab/dalab_hall_of_reformation_vat_couch_rig.glb",
		"culture": "dalab",
		"title": "Hall of Reformation Bio-Chirurgy Vat",
		"prompt": "Cycle Reformation Vat",
		"lore": "Articulated chirurgical canopies focus amber God-light through nutrient columns onto the ritual couch below.",
		"npc_clip": "craft_bench",
		"npc_prop": "dalab_gene_splicer_lancet",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"dalab_ledge_cable_lift_winch_rig": {
		"glb_path": "res://data/dalab/dalab_ledge_cable_lift_winch_rig.glb",
		"culture": "dalab",
		"title": "Ledge Scarp Counterweight Cable-Lift",
		"prompt": "Throw Cable-Lift Brake",
		"lore": "Grooved bull-wheels haul freight cages up the 1,562 m sheer scarp under the semaphore's strict work-to-rule.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"dalab_span_pillar_signal_watch_rig": {
		"glb_path": "res://data/dalab/dalab_span_pillar_signal_watch_rig.glb",
		"culture": "dalab",
		"title": "Great Span Pillar Semaphore Watch-Drum",
		"prompt": "Flash Canyon Semaphore",
		"lore": "Perched atop the 2,545 m bridge pier, brass shutter vanes sweep the rift floor and flash toll clearances.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "clock",
	},

	# --- FELLGANGS (4 — Family A Baked AnimationPlayer) ---
	"fg_barricade_rail_portcullis_rig": {
		"glb_path": "res://data/fellgangs/fg_barricade_rail_portcullis_rig.glb",
		"culture": "fellgangs",
		"title": "BlakhedSalvaged-Rail Pass Portcullis",
		"prompt": "Ratchet Rail Portcullis",
		"lore": "Riveted mine-rail grates and a clanging toll bell seal the defile until passage silver is weighed.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"fg_blakhed_ropewalk_twister_jack_rig": {
		"glb_path": "res://data/fellgangs/fg_blakhed_ropewalk_twister_jack_rig.glb",
		"culture": "fellgangs",
		"title": "Blakhed Cliff-Hawser Ropewalk Jack",
		"prompt": "Lay Three-Strand Hawser",
		"lore": "Three geared hooks twist tarred hemp and wire core down the alley as the wooden top slides home.",
		"npc_clip": "crank_windlass",
		"npc_prop": "fg_stairman_rope_gin_hook",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"fg_chimes_gorge_stair_gin_hoist_rig": {
		"glb_path": "res://data/fellgangs/fg_chimes_gorge_stair_gin_hoist_rig.glb",
		"culture": "fellgangs",
		"title": "Singing Gjar Gorge Stair-Gin Hoist",
		"prompt": "Hoist Glacier Ice Sledge",
		"lore": "Cantilevered cliff-head sheaves haul sawn glacier blocks up from the Singing Gjar chasm.",
		"npc_clip": "crank_windlass",
		"npc_prop": "fg_glacier_ice_saw_tongs",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"fg_kradz_vent_shaft_tripod_rig": {
		"glb_path": "res://data/fellgangs/fg_kradz_vent_shaft_tripod_rig.glb",
		"culture": "fellgangs",
		"title": "Kradz Hidden Vent-Shaft Tripod Gin",
		"prompt": "Unseal Kradz Vent Shaft",
		"lore": "Camouflaged shale doors part beneath a three-spar gin to lower fungus-lit bosun cages into the deep adits.",
		"npc_clip": "crank_windlass",
		"npc_prop": "fg_kradz_fungus_lamp_and_map",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},

	# --- KIMR (4 — Family A Baked AnimationPlayer) ---
	"kimr_lwgawd_herd_count_frame_rig": {
		"glb_path": "res://data/kimr/kimr_lwgawd_herd_count_frame_rig.glb",
		"culture": "kimr",
		"title": "Lwgawd Carved-Bone Herd-Count Frame",
		"prompt": "Turn Herd-Count Slats",
		"lore": "Painted cedar clan slats and mammoth-ivory beads click along sinew cords to tally returning aurochs herds.",
		"npc_clip": "ual_pickup_table",
		"npc_prop": "kimr_counter_turquoise_tally_staff",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "clock",
	},
	"kimr_melyn_stone_ferment_vat_rig": {
		"glb_path": "res://data/kimr/kimr_melyn_stone_ferment_vat_rig.glb",
		"culture": "kimr",
		"title": "Melyn Mammoth-Femur Stone Brew Press",
		"prompt": "Lever Mammoth-Femur Press",
		"lore": "A slung mammoth femur bears down on crushed grain mash bubbling inside a red-ochre tufa cauldron.",
		"npc_clip": "ual_push",
		"npc_prop": "kimr_melyn_horn_cup",
		"operator_offset": Vector3(0.0, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	"kimr_pueblo_night_ladder_hatch_rig": {
		"glb_path": "res://data/kimr/kimr_pueblo_night_ladder_hatch_rig.glb",
		"culture": "kimr",
		"title": "Kimr Pueblo Terrace Night-Ladder Hatch",
		"prompt": "Draw Up Pueblo Night-Ladder",
		"lore": "Aurochs-horn ladder poles retract through the cured hide roof-flap to secure the upper pueblo terrace at dusk.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"kimr_rawnd_glyptodont_kiva_drum_rig": {
		"glb_path": "res://data/kimr/kimr_rawnd_glyptodont_kiva_drum_rig.glb",
		"culture": "kimr",
		"title": "Rawnd Kiva Glyptodont-Carapace Foot-Drum",
		"prompt": "Beat Glyptodont Foot-Drum",
		"lore": "Stretched over a sunken kiva resonance trench, the giant osteoderm shell booms beneath dancers' heels.",
		"npc_clip": "dance",
		"npc_prop": "kimr_teller_osteoderm_rattle_dol",
		"operator_offset": Vector3(0.0, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	# --- GUARI OF TIGUANTIN (2) ---
	"guari_blowpipe_furnace_station": {
		"glb_path": "res://data/guari/guari_blowpipe_furnace_station.glb",
		"culture": "guari",
		"title": "Qoripata Huayra Silver-Smelting Furnace",
		"prompt": "Stoke Huayra Blowpipe Draft",
		"lore": "Three smiths blow through copper-nozzled cane pucunas into the perforated clay-and-tuff huayra to smelt the Apu's sweat from high-puna ore.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "guari_smelting_blowpipe",
		"operator_offset": Vector3(0.0, 0.0, 0.88),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "flame",
	},
	"guari_backstrap_loom_station": {
		"glb_path": "res://data/guari/guari_backstrap_loom_station.glb",
		"culture": "guari",
		"title": "Guari Post-Anchored Backstrap Loom",
		"prompt": "Beat Backstrap Weft",
		"lore": "Cairn-nettle warp and cochineal-crimson cushion-wool stretch from a carved owl-finial post to the weaver's leather backstrap.",
		"npc_clip": "weave_backstrap",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 0.66),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	# --- HILL TALEI / AUSARI (2) ---
	"htalei_burdinola_forge_station": {
		"glb_path": "res://data/hill_talei/htalei_burdinola_forge_station.glb",
		"culture": "hill-talei",
		"title": "Burdinola Twin-Bellows Iron Bloomery Forge",
		"prompt": "Pump Concertina Ox-Hide Bellows",
		"lore": "Alternating greased ox-hide bellows drive a steady blast through the iron tuyere into glowing mountain-oak charcoal and spongy Furtxa iron blooms.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(-1.12, 0.0, 0.0),
		"operator_yaw": PI * 0.5,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	"htalei_txalaparta_station": {
		"glb_path": "res://data/hill_talei/htalei_txalaparta_station.glb",
		"culture": "hill-talei",
		"title": "Ausari Tuned-Alder Txalaparta Percussion",
		"prompt": "Strike Txalaparta Planks",
		"lore": "Four seasoned alder and oak planks laid over ox-hide and corn-husk pads on upturned chestnut baskets ring across the valley in interlocking txakun and herrena beats.",
		"npc_clip": "txalaparta_play",
		"npc_prop": "htalei_txalaparta_baton",
		"operator_offset": Vector3(0.0, 0.0, -0.64),
		"operator_yaw": 0.0,
		"ambient_idle": 1.0,
		"audio_kind": "bell",
	},
	# --- LOCUS / GEOMANCERS (3) ---
	"locus_pumpjack_walking_beam_rig": {
		"glb_path": "res://data/locus/locus_pumpjack_walking_beam_rig.glb",
		"culture": "geomancers",
		"title": "Locus Horsehead Walking-Beam Pumpjack",
		"prompt": "Engage Pitman Crank Stroke",
		"lore": "Twin counterweighted Pitman cranks rock the yellow-ochre horsehead beam, drawing warm abyssal crude up the polished rod.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.48, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"locus_starfish_rotary_kelly_rig": {
		"glb_path": "res://data/locus/locus_starfish_rotary_kelly_rig.glb",
		"culture": "geomancers",
		"title": "Starfish-Carbide Rotary Kelly Derrick",
		"prompt": "Advance Kelly & Mud Pump",
		"lore": "Five-winged salvaged Ancient Starfish carbide cutters spin down the square kelly stem while duplex mud pumps flush deep salt-dome cuttings.",
		"npc_clip": "ual_repair",
		"npc_prop": "",
		"operator_offset": Vector3(1.58, 0.0, 2.25),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	"locus_fractional_cracking_retort_rig": {
		"glb_path": "res://data/locus/locus_fractional_cracking_retort_rig.glb",
		"culture": "geomancers",
		"title": "Four-Cut Bubble-Cap Cracking Retort",
		"prompt": "Sample Naphtha Reflux Cut",
		"lore": "Copper bubble-cap trays divide raw abyssal crude into volatile naphtha, lamp kerosene, heavy gas-oil, and black caulking pitch.",
		"npc_clip": "ual_repair",
		"npc_prop": "",
		"operator_offset": Vector3(-0.28, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "flame",
	},
	# --- YUNI, LOWER VERGE & SIPHON PITS (3) ---
	"verge_naphtha_cableway_hoist_rig": {
		"glb_path": "res://data/yuni/verge_naphtha_cableway_hoist_rig.glb",
		"culture": "yuni",
		"title": "Lower Verge 856 m Naphtha Cableway Hoist",
		"prompt": "Clutch Bull-Gear Barrel Hoist",
		"lore": "A naphtha-fired flywheel drives the toothed bull-gear winding drum, hauling twin-drum fuel slings up the 856-metre Outer Wall scarp.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.65, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.28,
		"audio_kind": "winch",
	},
	"yuni_grand_vault_geothermal_governor": {
		"glb_path": "res://data/yuni/yuni_grand_vault_geothermal_governor.glb",
		"culture": "yuni",
		"title": "Grand Vault Ancient Centrifugal Governor",
		"prompt": "Trim Geothermal Arc-Busbars",
		"lore": "Gleaming white Ancient-metal flyballs spin above trencadis-tiled steam chests, metering blue high-voltage arc power to Yuni's campus wards.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "clock",
	},
	"siphon_sulfur_wax_cauldron_rig": {
		"glb_path": "res://data/yuni/siphon_sulfur_wax_cauldron_rig.glb",
		"culture": "yuni",
		"title": "Pit-Head 04 Fumarole Machine-Wax Cauldron",
		"prompt": "Skim Molten Machine-Wax",
		"lore": "Perforated bronze sweeps skim translucent amber machine-wax off live fumarole brimstone froth and tip it into stamped ingot molds.",
		"npc_clip": "cook_stir",
		"npc_prop": "",
		"operator_offset": Vector3(-0.42, 0.0, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "flame",
	},
	# --- QIBLAI (1) ---
	"qiblai_water_great_wheel_rig": {
		"glb_path": "res://data/qiblai/qiblai_water_great_wheel_rig.glb",
		"culture": "qiblai",
		"title": "Great Cataract Wheel of the Decree",
		"prompt": "Sound Eight-Tone Decree Dulcimer",
		"lore": "Sacred River Ālph flumes turn the eight-spoked gilt Tocharian Sound-Grid drum, tripping eight tuned bronze dulcimer hammers on every revolution.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 2.35),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	# --- COMPASS HILLS (1 — STRICT 0.00 IRON!) ---
	"compass_lodestone_flux_theodolite_rig": {
		"glb_path": "res://data/compasshills/compass_lodestone_flux_theodolite_rig.glb",
		"culture": "compass_hills",
		"title": "Zero-Iron Lodestone Flux Theodolite",
		"prompt": "Sight Lodestone Flux & Sound Quench Bell",
		"lore": "Suspended inside tin-bronze, copper, celadon porcelain, and green nephrite gimbals on cork-oak pads — zero ferrous iron may approach within forty paces.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.18),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	# --- CLUSTER 2: DASRI / MANTIS / CATCH-BOWL (3 — Family A Baked AnimationPlayer) ---
	"mantis_resin_steelyard_winnow_rig": {
		"glb_path": "res://data/dasri/mantis_resin_steelyard_winnow_rig.glb",
		"culture": "dasri",
		"title": "Mantis Dragon's-Blood & Frankincense Assay Steelyard",
		"prompt": "Winnow Frankincense Tears & Tare Steelyard",
		"lore": "Carved teak winnowing trays grade translucent Socotran luban tears beside a cast-bronze Assay Steelyard.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(-0.78, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "bell",
	},
	"dasri_copper_mezcal_alembic_rig": {
		"glb_path": "res://data/dasri/dasri_copper_mezcal_alembic_rig.glb",
		"culture": "dasri",
		"title": "Dasri Repoussé Copper Date-Spirit & Qishr Alembic",
		"prompt": "Work Goat-Hide Bellows & Roast Qishr",
		"lore": "Concertina goat-hide bellows fan charcoal beneath a hammered copper onion helmet and revolving date-stone qishr drum.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(-0.48, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "flame",
	},
	"catch_bitta_alkali_ash_leach_mill": {
		"glb_path": "res://data/catch_bowl/catch_bitta_alkali_ash_leach_mill.glb",
		"culture": "catch_bowl",
		"title": "Bitta Alkali-Ash Edge-Runner & Lye Leach Mill",
		"prompt": "Crush Salsola Soda-Ash & Pump Caustic Lye",
		"lore": "A dressed basalt edge-runner grinds halophyte ash in a zabur pan while the coopered tamarisk standpipe pumps clear soapmakers' lye.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.18, 0.0, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	# --- CLUSTER 2: EAST ABYSS & TABISTI (2 — Family A Baked AnimationPlayer) ---
	"abyss_salt_crystal_altar_rig": {
		"glb_path": "res://data/tabisti/abyss_salt_crystal_altar_rig.glb",
		"culture": "tabisti",
		"title": "East Abyss Halite Crystal Crown & Tin-Mirror Altar",
		"prompt": "Spin Tizerzai Tin-Mirror Prayer Vanes",
		"lore": "Counter-rotating tin-mirror tizerzai vanes cast fractured salt-fire reflections across a pulsing cyan halite crystal crown.",
		"npc_clip": "kneel_pray",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 2.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"tabisti_zsolnay_windtower_shadirvan_rig": {
		"glb_path": "res://data/tabisti/tabisti_zsolnay_windtower_shadirvan_rig.glb",
		"culture": "tabisti",
		"title": "Tabisti Trencadís Windtower & Zsolnay Shadirvan",
		"prompt": "Trim Wind-Scoop Louvers & Turn Bronze Yaz Spout",
		"lore": "Iridescent Zsolnay eosin tilework and trencadís mosaics cool desert gusts above an octagonal shadirvan lit by warm Geomancer glass.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.95),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "clock",
	},
	# --- CLUSTER 2: COYOTE OUTLANDS (3 — Family A Baked AnimationPlayer, 0 GOLDEN FEATHERS!) ---
	"coyote_gate_protome_toll_scale_rig": {
		"glb_path": "res://data/coyote/coyote_gate_protome_toll_scale_rig.glb",
		"culture": "coyote",
		"title": "Outland Gate Coyote-Protome Arch & Customs Scale",
		"prompt": "Weigh Outland Toll & Lift Drop-Bar",
		"lore": "Hattusa-cut basalt coyote protomes guard an ear-safe two-metre lintel suspending the cast-bronze customs balance and counterweighted drop-bar.",
		"npc_clip": "ops_cipher_write",
		"npc_prop": "",
		"operator_offset": Vector3(1.10, 0.0, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	"coyote_peak_emerald_sluice_rig": {
		"glb_path": "res://data/coyote/coyote_peak_emerald_sluice_rig.glb",
		"culture": "coyote",
		"title": "Kām-Hau Rocking Schist & Timber Emerald Sluice",
		"prompt": "Rock Kām-Hau Emerald Cradle",
		"lore": "Riffled juniper boxes rock on curved runners while clean flume water washes dark biotite schist off hexagonal green beryl prisms.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.78, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"coyote_hum_contour_resonator_rig": {
		"glb_path": "res://data/coyote/coyote_hum_contour_resonator_rig.glb",
		"culture": "coyote",
		"title": "Hām Tonal-Contour Basalt Lithophone & Plume Post",
		"prompt": "Sound Hām Contour Lithophone Slabs",
		"lore": "Five tuned phonolite basalt slabs incised with Hām pitch-contours ring beside white and charcoal ostrich plumes — never a golden feather.",
		"npc_clip": "txalaparta_play",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "bell",
	},
	# --- CLUSTER 3: BEAST RIDERS, PAINTED MEN & KORONA / SILKHEAD (9 — Family A Baked AnimationPlayer) ---
	"br_mav_baobab_crawler_capstan_rig": {
		"glb_path": "res://data/beast_riders/br_mav_baobab_crawler_capstan_rig.glb",
		"culture": "beast_riders",
		"title": "Mav's Refuge Hollow-Baobab Longcrawler Capstan",
		"prompt": "Drive Longcrawler Capstan Lift",
		"lore": "Yoked draught millipedes pace inside the hollowed baobab collar, winding golden spider-silk hawsers to hoist cargo cages without electricity or engine smoke.",
		"npc_clip": "walk_lead",
		"npc_prop": "",
		"operator_offset": Vector3(1.35, 0.0, 1.75),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"br_silk_loft_giant_reel_rig": {
		"glb_path": "res://data/beast_riders/br_silk_loft_giant_reel_rig.glb",
		"culture": "beast_riders",
		"title": "Arachneapolita Giant Spider-Silk Reeling Frame",
		"prompt": "Reel Golden Spider-Silk Skein",
		"lore": "Six-armed ironwood swifts draw gleaming filaments out of warm degumming stone troughs through polished bone traverse eyes.",
		"npc_clip": "crank_windlass",
		"npc_prop": "br_spider_silk_drop_reel",
		"operator_offset": Vector3(0.0, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"br_pinnacle_cliff_roost_hoist_rig": {
		"glb_path": "res://data/beast_riders/br_pinnacle_cliff_roost_hoist_rig.glb",
		"culture": "beast_riders",
		"title": "Pinnacle Rock Flyer Cliff-Roost Crane Hoist",
		"prompt": "Slew Eyrie Prey & Saddle Hoist",
		"lore": "Counterweighted ironbark jibs swing heavy Wingclaw war-saddles and dressed game clear of the cliff lip below the flyer ceiling.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.26, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"pm_ochre_celadonite_muller_rig": {
		"glb_path": "res://data/painted_men/pm_ochre_celadonite_muller_rig.glb",
		"culture": "painted_men",
		"title": "Danxia Rocking Ochre & Celadonite Muller Stone",
		"prompt": "Grind Five-Earth Body Pigments",
		"lore": "A counterpoised granite crescent rocks across red danxia basins, mulling blood-ochre, pipeclay, and green celadonite into pinyon-pitch willow tus jugs and burl coolamons.",
		"npc_clip": "craft_bench",
		"npc_prop": "pmn_coolamon_pigment_palette",
		"operator_offset": Vector3(-0.28, 0.0, 1.22),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "press",
	},
	"pm_pukamani_bullroarer_wind_rig": {
		"glb_path": "res://data/painted_men/pm_pukamani_bullroarer_wind_rig.glb",
		"culture": "painted_men",
		"title": "Pukamani Truce-Ring Wind-Bullroarer Standard",
		"prompt": "Spin Truce-Ring Bullroarer Crown",
		"lore": "Four carved ironbark bullroarer slats whirl on twisted sinew cords atop a polychrome rarrk truce pole, thrumming low canyon truce-calls.",
		"npc_clip": "orate",
		"npc_prop": "pmn_whirling_bullroarer",
		"operator_offset": Vector3(0.0, 0.0, 1.58),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"pm_alcove_counterweight_ladder_rig": {
		"glb_path": "res://data/painted_men/pm_alcove_counterweight_ladder_rig.glb",
		"culture": "painted_men",
		"title": "Danxia Alcove Counterweight Notched Cliff Ladder",
		"prompt": "Haul Alcove Notched Cliff-Ladder",
		"lore": "Carved from a single forked ironbark trunk under mortised juniper vigas, the notched alcove ladder pivots skyward when its slung sandstone counterweight drops.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.68, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"kor_silkhead_gorge_winch_rig": {
		"glb_path": "res://data/korona/kor_silkhead_gorge_winch_rig.glb",
		"culture": "silkhead",
		"title": "Silkhead Tepui-Lip Wild-Silk Gorge Winch",
		"prompt": "Winch Golden-Cable Gorge Basket",
		"lore": "Cantilevered cointree shears and tin-bronze sheaves haul rattan passenger baskets across wheel-less tepui chasms on gleaming Golden-Cable spider silk.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.25, 0.0, 0.35),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "winch",
	},
	"kor_hum_resonance_pipe_stone_rig": {
		"glb_path": "res://data/korona/kor_hum_resonance_pipe_stone_rig.glb",
		"culture": "korona",
		"title": "Tepui-Lip Six-Tone Hām Resonance Whistle Stone",
		"prompt": "Key Six-Tone Hām Chasm Melody",
		"lore": "Zero smelted metal touches the sacred pink quartzite monolith: obsidian labium sliders meter cliff-edge gusts into six contour-pitched whistle bores.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "kor_hum_six_tone_flute",
		"operator_offset": Vector3(-0.18, 0.0, 1.18),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "oracle",
	},
	"kor_silkhead_lodestone_pendulum_rig": {
		"glb_path": "res://data/korona/kor_silkhead_lodestone_pendulum_rig.glb",
		"culture": "silkhead",
		"title": "Silkhead Non-Ferrous Lodestone Assay Pendulum",
		"prompt": "Assay Lodestone Dip & Deflection",
		"lore": "Swung on pure spider-silk cord inside cast tin-bronze, copper, nephrite, and cork-oak gimbals — zero ferrous iron may approach the Silkhead magnet assay.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "sh_lodestone_assay_compass",
		"operator_offset": Vector3(0.0, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 1.0,
		"audio_kind": "bell",
	},
	# --- ASH NOMADS / ANDARŪ (3 — Family B `Pivot_*`) ---
	"ashnomad_grub_wine_chitin_still_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/ashnomad_grub_wine_chitin_still_rig.glb",
		"culture": "ashnomad",
		"title": "Ash-Plain Chitin-Plated Grub-Wine Alembic",
		"prompt": "Stir Fermented Grub-Wine Mash",
		"lore": "Millipede-chitin plates insulate the hammered copper alembic dome while a rotary worm-wheel condenses fiery grub-brandy across the ash plains.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"andaru_rheolith_fume_condenser_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/andaru_rheolith_fume_condenser_rig.glb",
		"culture": "andaru",
		"title": "Andarū Throne-Basalt & Electrum Fume Condenser",
		"prompt": "Pump Volcanic Sulfur Bellows",
		"lore": "Columnar Throne basalt bound in electrum hoops channels fumarole vapours into a rotating sulfur-crystal sublimator drum.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.64, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"andaru_obsidian_knapping_trip_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/andaru_obsidian_knapping_trip_rig.glb",
		"culture": "andaru",
		"title": "Andarū Tachylite Lapidary & Chitin-Drill Bench",
		"prompt": "Spin Obsidian Lapidary Wheel",
		"lore": "Bow-driven chitin flywheels bore volcanic tachylite and obsidian flake-cores beside a garnet-grit rotary dressing stone.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.18),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	# --- DZAGH-VARDZI (3 — Family B `Pivot_*`, 0 white quartz, 0 gunpowder) ---
	"dv_chasm_wind_pipe_organ_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/dv_chasm_wind_pipe_organ_rig.glb",
		"culture": "dzagh_vardzi",
		"title": "Vardzieti Chasm Wind-Organ & Gondola Prow",
		"prompt": "Crank Chasm Cable-Gondola Windlass",
		"lore": "Nine verdigris-copper pipes voice valley raid-warnings in the canyon updraught beside a red-cypress wicker gondola davit.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.72, 0.0, -1.48),
		"operator_yaw": 0.0,
		"ambient_idle": 0.45,
		"audio_kind": "oracle",
	},
	"dv_nephrite_pendulum_wire_saw_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/dv_nephrite_pendulum_wire_saw_rig.glb",
		"culture": "dzagh_vardzi",
		"title": "Dzedi-Kherkhi Emerald-Nephrite Wire-Saw Mill",
		"prompt": "Feed Garnet-Slurry Nephrite Wire",
		"lore": "An overshot red-cypress flume wheel reciprocates a tensioned bronze wire through garnet-sand slurry to slice blood-price nephrite slabs.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.48, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "winch",
	},
	"dv_golden_fleece_sluice_hammer_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/dv_golden_fleece_sluice_hammer_rig.glb",
		"culture": "dzagh_vardzi",
		"title": "Okros-Satsmisi Golden-Fleece Sluice & Scale Hammer",
		"prompt": "Trip Bronze-Scale Drop Hammer",
		"lore": "Torrent water drives a tin-bronze scale-forging cam-hammer while lanolin-soaked sheepskins trap fine placer gold in the inclined sluice.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.28, 0.0, 1.34),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "press",
	},
	# --- THE KULANEWA FREE-TOWNS (3 — Family B `Pivot_*`, 0 royal crowns) ---
	"kl_ikki_sampo_valgevask_forge_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/kl_ikki_sampo_valgevask_forge_rig.glb",
		"culture": "kulanewa",
		"title": "Ikki-Linna Dual-Wheel Sampo Valge-Vask Forge",
		"prompt": "Engage Uncrowned-Bell Tilt Hammer",
		"lore": "Twin mill-wheels drive great oak bellows and a crownless white-copper valge-vask tilt-hammer under the Free-Towns' zero-usury covenant.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.74, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "press",
	},
	"kl_karum_kiyomizu_wharf_crane_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/kl_karum_kiyomizu_wharf_crane_rig.glb",
		"culture": "kulanewa",
		"title": "Karum-Al-Ma Suurgild Treadwheel Wharf Crane",
		"prompt": "Slew Suurgild Amber-Bale Crane",
		"lore": "A cantilevered bog-oak treadwheel derrick hoists flax-wrapped Baltic amber bales stamped with 64-sign ampala-kiri clay bullae.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.15, 0.0, -0.34),
		"operator_yaw": -PI * 0.5,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"kl_suudme_kellakoda_clearing_bell_rig": {
		"glb_path": "res://data/stations/andaru_dzagh_kulanewa/kl_suudme_kellakoda_clearing_bell_rig.glb",
		"culture": "kulanewa",
		"title": "Suudme-Karum Glazed Kellakoda Clearing-Bell",
		"prompt": "Strike Tooka-Hoov Clearing Hour",
		"lore": "Framed in paktong columns and Babylonian lapis-glazed brick, the Uncrowned Clearing Bell tolls macrotidal slack-water and bourse settlement.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.52),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	# --- VOTH EMPIRE, SHIM, ALMUA & SW ARCOLOGIES: THE DRUM & THE TORUS (8 — Family B `Pivot_*`) ---
	"voth_solstice_sun_brazier_altar_rig": {
		"glb_path": "res://data/stations/voth_arcologies/voth_solstice_sun_brazier_altar_rig.glb",
		"culture": "voth",
		"title": "Imperial Solstice Sun-Brazier & Porphyry Altar",
		"prompt": "Stoke Solstice Sun-Brazier Draft",
		"lore": "Twelve gilded solar rays revolve above crimson-porphyry coals while Vothic litanies rise between battered obsidian sun-pylons.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.52, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"shim_blitrit_screw_vat_rig": {
		"glb_path": "res://data/stations/voth_arcologies/shim_blitrit_screw_vat_rig.glb",
		"culture": "shim",
		"title": "Shim Chinampa Blitrit-Purple Screw Dye Vat",
		"prompt": "Press Steeped Blitrit Dye Cake",
		"lore": "A mortised walnut screw lowers its coopered platen into copper-hooped chinampa vats, expressing royal Blitrit purple reserved for imperial Voth.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	"voth_silt_strider_boarding_gantry_rig": {
		"glb_path": "res://data/stations/voth_arcologies/voth_silt_strider_boarding_gantry_rig.glb",
		"culture": "voth",
		"title": "Canton Silt-Strider Carapace Boarding Gantry",
		"prompt": "Trim Silt-Strider Boarding Brow",
		"lore": "Counterweighted beneath a weathered carapace rain-hood, the chitin-ribbed walnut gangplank pitches to meet high strider howdahs.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.48, 0.0, -1.52),
		"operator_yaw": 0.0,
		"ambient_idle": 0.25,
		"audio_kind": "winch",
	},
	"almua_chitin_bireme_capstan_slip_rig": {
		"glb_path": "res://data/stations/voth_arcologies/almua_chitin_bireme_capstan_slip_rig.glb",
		"culture": "almua",
		"title": "Almua Lagoon Chitin-Bireme Slipway Capstan",
		"prompt": "Heave Bireme Keel-Slip Capstan",
		"lore": "Four walnut capstan bars wind tarred lagoon hawsers through bronze sheaves, hauling bronze-rammed chitin biremes up greased skids.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.62, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "winch",
	},
	"drum_sky_gate_cable_hoist_rig": {
		"glb_path": "res://data/stations/voth_arcologies/drum_sky_gate_cable_hoist_rig.glb",
		"culture": "vinvolk",
		"title": "Drum L01 Sky-Gate Radial-Fin Cable Hoist",
		"prompt": "Clutch L01 Sky-Gate Shaft Hoist",
		"lore": "A twelve-finned forged-steel headframe sheave lowers iron cargo cages down the Drum's vertical arcology shaft under the Vothic diamond seal.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.96, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"drum_cauldron_arena_portcullis_rig": {
		"glb_path": "res://data/stations/voth_arcologies/drum_cauldron_arena_portcullis_rig.glb",
		"culture": "vinvolk",
		"title": "The Cauldron Beast-Pit Portcullis & Bout Gong",
		"prompt": "Crank Beast-Pit Portcullis & Sound Gong",
		"lore": "Riveted boiler-plate piers frame the spiked iron beast-pit grate of The Cauldron while the bronze bout-gong tolls across the lower Drum.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-1.04, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	"torus_forest_ring_waterwheel_lift_rig": {
		"glb_path": "res://data/stations/voth_arcologies/torus_forest_ring_waterwheel_lift_rig.glb",
		"culture": "rinkvolk",
		"title": "Torus Forest-Ring Ceramic Waterwheel & Grain Lift",
		"prompt": "Engage Orchard Flume & Grain Lift",
		"lore": "Reclaimed white Ancient ceramic piers and moss-lined flumes turn an amber-oak bucket wheel, lifting Rinkvolk orchard water and terracotta grain jars.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.15, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "winch",
	},
	"voth_tzintzun_artificer_conduit_rig": {
		"glb_path": "res://data/stations/voth_arcologies/voth_tzintzun_artificer_conduit_rig.glb",
		"culture": "voth",
		"title": "Tzintzun Artificer Vault Life-Transfer Conduit",
		"prompt": "Tune Tzintzun Capacitor Gimbal",
		"lore": "Inside the Artificer Vaults, concentric Ancient white-metal gimbals and gilded Vothic verniers meter luminous bio-aether through obsidian busbars.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(-0.54, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "oracle",
	},

	# --- ETERNAL STATE, HAYRANT, BATTERED ISLE & THE WHEEL (10 — Family B Procedural Pivot_* Rigs) ---
	"eternian_anker_clock_parade_rig": {
		"glb_path": "res://data/stations/eternian_state/eternian_anker_clock_parade_rig.glb",
		"culture": "eternian",
		"title": "Anker Perpetual Horologium & Rank Parade",
		"prompt": "Wind Anker Moon-Train & Rank Carousel",
		"lore": "Concentric bronze rings track only the Sun, the Gas Giant, and its six Moons above a gallery of closed-eyed porcelain and celadon rank figures.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "clock",
	},
	"eternian_pneumatic_tube_dispatch_rig": {
		"glb_path": "res://data/stations/eternian_state/eternian_pneumatic_tube_dispatch_rig.glb",
		"culture": "eternian",
		"title": "Ministry Pneumatic Capsule Dispatch Bank",
		"prompt": "Charge Breech & Dispatch Capsule",
		"lore": "Under the vermilion-framed office:letter seal, compressed air drives celadon-and-brass message cylinders through the Eternal State's overhead tube network.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.18, 0.0, 1.24),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	"eternian_talking_head_terminal_rig": {
		"glb_path": "res://data/stations/eternian_state/eternian_talking_head_terminal_rig.glb",
		"culture": "eternian",
		"title": "Talking-Head Ancestor Decree Terminal",
		"prompt": "Petition Closed-Eyed Ancestor Terminal",
		"lore": "A faceted alabaster-and-bronze ancestor head with sealed horizontal lids, a cyan temple data-strip, and an articulated bronze jaw-shutter pronounces recorded precedent.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "oracle",
	},
	"eternian_canal_miter_lock_winch_rig": {
		"glb_path": "res://data/stations/eternian_state/eternian_canal_miter_lock_winch_rig.glb",
		"culture": "eternian",
		"title": "Eternal State Canal Miter-Lock Sluice Winch",
		"prompt": "Crank Miter-Lock Sluice Rack",
		"lore": "Toothed cast-bronze racks and ashlar lock-standards meter basin water past the closed-eye milestone seal to lift grain barges between canal reaches.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "winch",
	},
	"lux_celadon_dragon_kiln_damper_rig": {
		"glb_path": "res://data/stations/eternian_state/lux_celadon_dragon_kiln_damper_rig.glb",
		"culture": "eternian",
		"title": "Lux Climbing Dragon-Kiln Reduction Damper",
		"prompt": "Trim Celadon Reduction Damper",
		"lore": "Marked by a cobalt house:bowl guild banner, the counterweighted flue beam chokes oxygen across fireclay saggers to turn Lux iron glaze jade-green.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.18, 0.0, 1.34),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"farside_kelp_potash_calciner_rig": {
		"glb_path": "res://data/stations/eternian_state/farside_kelp_potash_calciner_rig.glb",
		"culture": "eternian",
		"title": "Farside Rotary Kelp-Ash & Potash Calciner",
		"prompt": "Turn Rotary Kelp-Ash Drum",
		"lore": "Between coral-lime trunnion piers, dried bull-kelp roasts to grey soda-and-potash clinker for State glassworks under Farside click-sa-ma tallies.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.82, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "flame",
	},
	"hayrant_cyber_totem_resonator_rig": {
		"glb_path": "res://data/stations/eternian_state/hayrant_cyber_totem_resonator_rig.glb",
		"culture": "hayrant",
		"title": "Sutar-Pira Cyber-Totem & Nephrite Chime Resonator",
		"prompt": "Sound Nephrite Chimes & Faraday Crown",
		"lore": "Two stacked closed-eye Sutar-Pira ancestor heads crowned with Mirabilis high-voltage celadon insulators hum beside tuned emerald-nephrite rockfall chimes.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.58, 0.0, 1.24),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"hayrant_sheritu_larch_flume_gate_rig": {
		"glb_path": "res://data/stations/eternian_state/hayrant_sheritu_larch_flume_gate_rig.glb",
		"culture": "hayrant",
		"title": "Sheritu Escarpment Ship-Larch Flume Gate",
		"prompt": "Raise Sheritu Larch Sluice Gate",
		"lore": "Snowmelt roaring down tarred fur-larch V-troughs spins the undershot wheel while the iron-shod gate meters ship-timber runs down the Outer Wall.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.56, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "winch",
	},
	"battered_port_tsunami_cliff_hoist_rig": {
		"glb_path": "res://data/stations/eternian_state/battered_port_tsunami_cliff_hoist_rig.glb",
		"culture": "battered_isle",
		"title": "Battered Port 90-Second Lugger Hoist & Tsunami Gong",
		"prompt": "Haul Twin-Chain Lugger & Strike Drawdown Gong",
		"lore": "Beneath a chiselled-blank basalt lintel and a wide-open-eyed Nine-Hull figurehead, cupronickel chains snatch luggers clear of the sea-cliff before the seamount wave hits.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.36, 0.0, 1.34),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "bell",
	},
	"wheel_cyberlich_phylactery_cradle_rig": {
		"glb_path": "res://data/stations/eternian_state/wheel_cyberlich_phylactery_cradle_rig.glb",
		"culture": "yusar",
		"title": "Wheel Hub Cyberlich Phylactery & 4-Arm Busbar Cradle",
		"prompt": "Cycle Cryo-Biogel Chassis Carousel",
		"lore": "Four laminated copper-brass neural busbars arch over a revolving carousel of porcelain prosthetic shells and the glowing cyan core-memory phylactery.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(-0.72, 0.0, 1.32),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "oracle",
	},
	"fb_trench_hydrophone_tsunami_gong_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_trench_hydrophone_tsunami_gong_rig.glb",
		"culture": "fleet-born",
		"title": "Trench Hydrophone Cable-Drum & Ghost-Tsunami Gong",
		"prompt": "Monitor 260 Hz Trench Line & Strike Tsunami Gong",
		"lore": "Spun paktong acoustic horns catch deep-trench rumble along a 260 Hz braided copper-nickel line while twin whalebone strikers stand ready at the Ghost-Tsunami gong.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(-0.82, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"fb_moonpool_nephrite_dive_winch_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_moonpool_nephrite_dive_winch_rig.glb",
		"culture": "fleet-born",
		"title": "Moon-Pool Paktong Davit & Nephrite Dive-Sled Winch",
		"prompt": "Haul Sawn-Nephrite Dive-Sled & Frost-Coral Basket",
		"lore": "Non-ferrous paktong A-frame davits hoist a heavy green-nephrite ballast sled and frost-coral harvest basket clear of the ark's centre moon-pool.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.62, 0.0, 2.18),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},
	"fb_paktong_bellows_smelt_hearth_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_paktong_bellows_smelt_hearth_rig.glb",
		"culture": "fleet-born",
		"title": "Gimbaled 89d Paktong Crucible & Sharkskin Bellows Hearth",
		"prompt": "Pump Twin Sharkskin Bellows & Pour Silvery Paktong",
		"lore": "Swinging level on heavy paktong gimbals in open swell, twin rocker sharkskin bellows drive the crucible to 89d heat to cast non-corroding copper-nickel-zinc ingots.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.82, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"fb_seven_bar_nephrite_lithophone_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_seven_bar_nephrite_lithophone_rig.glb",
		"culture": "fleet-born",
		"title": "Seven-Bar Nephrite Syzygy Lithophone & Double-Dark Dial",
		"prompt": "Sound Syzygy Tide Chimes & Read Lunar Dial",
		"lore": "Seven sawn-nephrite and phonolite bars hang from sea-byssus cords between whale-rib A-frames, chiming spring-tide syzygy beneath a Double-Dark lunar dial.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.22),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"fb_trench_chain_capstan_mooring_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_trench_chain_capstan_mooring_rig.glb",
		"culture": "fleet-born",
		"title": "Cyclopean Nephrite & Paktong Trench Escape Capstan",
		"prompt": "Heave Paktong Capstan Bars & Slip Trench Hawser",
		"lore": "Bedded in cyclopean sawn-nephrite blocks, the flanged paktong drum hauls heavy non-ferrous mooring chain or slips anchor instantly when deep drawdown hits.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.86, 0.0, 1.88),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"fb_monsoon_rain_still_cistern_rig": {
		"glb_path": "res://data/stations/fleet_born/fb_monsoon_rain_still_cistern_rig.glb",
		"culture": "fleet-born",
		"title": "Butterfly Catechu Rain-Funnel & Paktong Brine Still",
		"prompt": "Trim Catechu Rain-Wings & Meter Sweetwater Spigot",
		"lore": "Tannin-barked catechu canvas wings catch squall rain while a coiled paktong solar-brine condenser feeds the balance-beam rationing spigot.",
		"npc_clip": "pour_high_chai",
		"npc_prop": "",
		"operator_offset": Vector3(1.02, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},
	"dw_sacrificial_nickel_ash_retort_rig": {
		"glb_path": "res://data/stations/fleet_born/dw_sacrificial_nickel_ash_retort_rig.glb",
		"culture": "fleet-born",
		"title": "Deep-Ward Tealcoppice Nickel-Ash Calcining Retort",
		"prompt": "Turn Rotary Calcining Drum & Vent Paktong Hood",
		"lore": "A sacrificial coal-brick hearth under a paktong fume hood roasts hyperaccumulating tealcoppice timber into rich green nickel-ash for ark-fleet smelters.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-1.18, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"sk_golden_byssus_carding_wheel_rig": {
		"glb_path": "res://data/stations/fleet_born/sk_golden_byssus_carding_wheel_rig.glb",
		"culture": "shore-kin",
		"title": "Shore-Kin Twin-Spindle Golden Sea-Byssus Carding Wheel",
		"prompt": "Spin Paktong Carding Combs & Twist Sea-Byssus",
		"lore": "Washed in brucite-limed kauri troughs, raw pen-shell beard threads pass over fine paktong combs onto twin twisting spindles that gleam warm gold in harbour sun.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(-0.48, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "winch",
	},
	# --- Ring Sea, Port Mira, Noah's Regret, Throne Kipuka & Zeijani (14) ---
	"zeijani_rolling_tuff_gate_counterweight_rig": {
		"glb_path": "res://data/stations/ringsea_throne/zeijani_rolling_tuff_gate_counterweight_rig.glb",
		"culture": "zeijani",
		"title": "Zeijani Rolling Tuff Portal & Bronze-Chain Counterweight",
		"prompt": "Haul Bronze Counterweight Basket & Roll Tuff Gate-Disc",
		"lore": "Zero-ferrous carved cream-and-red rheomorphic tuff cavern portal sealed by a balanced circular stone plug on hammered copper-and-bronze sheaves.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.95, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"zeijani_skylight_bronze_heliostat_rig": {
		"glb_path": "res://data/stations/ringsea_throne/zeijani_skylight_bronze_heliostat_rig.glb",
		"culture": "zeijani",
		"title": "Zeijani Skylight Bronze Heliostat & Obsidian Beam-Splitter",
		"prompt": "Trim Silbaru Vernier Wheel & Aim Bronze Skylight Mirror",
		"lore": "A stepped kiva pedestal in non-ferrous cast bronze and Silbaru silver tracks daylight down lava-tube shafts onto an obsidian prism splitter.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.68, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "clock",
	},
	"zeijani_alecap_copper_retort_still_rig": {
		"glb_path": "res://data/stations/ringsea_throne/zeijani_alecap_copper_retort_still_rig.glb",
		"culture": "zeijani",
		"title": "Zeijani Hammered-Copper Alecap Retort Still",
		"prompt": "Turn Bronze Mash Stirrer & Cut Purple Alecap Distillate",
		"lore": "Fired over smokeless cavern embers, a hammered non-ferrous copper onion retort condenses bioluminescent purple alecap spirit into lamp-glass carboys.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.12, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"kautoa_royal_shell_mint_drill_rig": {
		"glb_path": "res://data/stations/ringsea_throne/kautoa_royal_shell_mint_drill_rig.glb",
		"culture": "islanders",
		"title": "Kautoa Royal Shell-Money Pump-Drill & Nacre Lapidary Bench",
		"prompt": "Pump Sennit Bow-Drill & Polish Nacre Shell-Discs",
		"lore": "Ironwood and carved koa minting bench where royal Sikau lapidaries pierce and true iridescent pearl-shell fathoms on coral-grit wheels.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.18),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "clock",
	},
	"valapo_twin_bellows_iron_hearth_rig": {
		"glb_path": "res://data/stations/ringsea_throne/valapo_twin_bellows_iron_hearth_rig.glb",
		"culture": "islanders",
		"title": "Valapo Twin-Piston Bamboo Bellows & Bloomery Hearth",
		"prompt": "Pump Twin Feather-Sealed Bamboo Bellows",
		"lore": "Twin vertical giant-bamboo cylinders sealed with sea-fowl plumes drive an unbroken draft through clay tuyeres into a basalt island forge.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.22, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"hikau_stick_chart_outrigger_loft_rig": {
		"glb_path": "res://data/stations/ringsea_throne/hikau_stick_chart_outrigger_loft_rig.glb",
		"culture": "islanders",
		"title": "Hikau Outrigger Float Trestle & Swell-Pendulum Stick-Chart Loft",
		"prompt": "Sight Nacre Swell-Chart & Tension Sennit Outrigger Lashing",
		"lore": "Beneath a horned Hikau ridge-beam, master navigators fair an oruwa outrigger float while reading wave-refraction nodes on a suspended bamboo stick-chart.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"islander_ceremonial_kava_pounder_rig": {
		"glb_path": "res://data/stations/ringsea_throne/islander_ceremonial_kava_pounder_rig.glb",
		"culture": "islanders",
		"title": "Sumba Four-Legged Kava Tanoa & Rhythmic Basalt Pounder",
		"prompt": "Drop Basalt Root-Pounder & Lower Hibiscus Strainer",
		"lore": "Ceremonial nacre-rimmed Sumba tanoa bowl paired with a counterbalanced basalt kava-root mortar and woven hibiscus-bast straining ring.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "press",
	},
	"port_mira_ranjrum_pot_still_rig": {
		"glb_path": "res://data/stations/ringsea_throne/port_mira_ranjrum_pot_still_rig.glb",
		"culture": "hookfleet",
		"title": "Port Mira Riveted Copper-and-Brass Ranjrum Pot Still",
		"prompt": "Read Brass Boiler Gauge & Crank Teak Worm-Tub Agitator",
		"lore": "Heavy harbour-brass and copper pot still distilling spiced Ring Sea ranjrum inside coopered ship-teak cooling vats under Port Mira's 50-km Truce.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"hookfleet_salvage_tug_careen_winch_rig": {
		"glb_path": "res://data/stations/ringsea_throne/hookfleet_salvage_tug_careen_winch_rig.glb",
		"culture": "hookfleet",
		"title": "Hookfleet Ancient-Steel Salvage Gantry & Careen Winch",
		"prompt": "Heave Geared Cupronickel Capstan & Hoist Cut-Hull Plate",
		"lore": "Welded pre-Cataclysm hull girders frame a geared cupronickel salvage drum lifting a portholed submarine hull section for assay.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.62),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "press",
	},
	"port_mira_truce_semaphore_chain_rig": {
		"glb_path": "res://data/stations/ringsea_throne/port_mira_truce_semaphore_chain_rig.glb",
		"culture": "hookfleet",
		"title": "Port Mira Pharos Harbor-Chain Windlass & Truce Semaphore",
		"prompt": "Crank Brass Boom-Chain Windlass & Set Truce Semaphore Arms",
		"lore": "Harbourmasters wind the cupronickel boom-chain while blue-and-white Pharos semaphore paddles broadcast 50-km Truce clearance across the roadstead.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.62),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "bell",
	},
	"throne_fumarole_ranj_steam_kiln_rig": {
		"glb_path": "res://data/stations/ringsea_throne/throne_fumarole_ranj_steam_kiln_rig.glb",
		"culture": "throne",
		"title": "Throne Kipuka Volcanic Fumarole Ranj-Bark Steam Kiln",
		"prompt": "Rotate Bamboo Curing Trays & Vent Copper Fumarole Baffle",
		"lore": "Channeled geothermal steam from a sulfur-rimmed titanium-basalt fumarole cures stacked bamboo trays of aromatic Ranj bark without kindling a single spark.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.62),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "flame",
	},
	"noahs_regret_lantaka_proofing_battery_rig": {
		"glb_path": "res://data/stations/ringsea_throne/noahs_regret_lantaka_proofing_battery_rig.glb",
		"culture": "noahs-regret",
		"title": "Noah's Regret Sandbagged Bronze Sea-Dragon Lantaka Battery",
		"prompt": "Turn Quoin Elevation Wheel & Proof Bronze Lantaka Swivel",
		"lore": "Behind tarred ship-timber cheeks and canvas sandbags, corsair ordnance-masters proof captured bronze sea-dragon lantakas over the cove.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.18, 0.0, -1.48),
		"operator_yaw": 0.0,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"boiling_bay_false_beacon_brazier_rig": {
		"glb_path": "res://data/stations/ringsea_throne/boiling_bay_false_beacon_brazier_rig.glb",
		"culture": "noahs-regret",
		"title": "Boiling Bay Wrecker's Tripod Crane & Sulfur False-Beacon",
		"prompt": "Swing Decoy Storm-Brazier & Trip Iron Shutter Vane",
		"lore": "Lashed ship-spars swing a flaring sulfur cresset and iron occulting shutter over surf-blind reefs to lure fat merchantmen off the Port Mira sea-lane.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, -1.62),
		"operator_yaw": 0.0,
		"ambient_idle": 0.55,
		"audio_kind": "flame",
	},
	"pirate_gibbet_prize_steelyard_rig": {
		"glb_path": "res://data/stations/ringsea_throne/pirate_gibbet_prize_steelyard_rig.glb",
		"culture": "noahs-regret",
		"title": "Noah's Regret Ship-Timber Gallows-Beam Prize Steelyard",
		"prompt": "Weigh Captured Sea-Chest Against Cannon-Shot Pan",
		"lore": "Under Hooked-Sun articles, every seized bullion chest is weighed in full view of the crew against calibrated round-shot before quartermaster shares are cut.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.36),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "bell",
	},

	# --- VISIONARY ORDER OF THE NEEDLE / SEERS (5 — STRICT 0% FERROUS IRON) & COURT OF THE AMBER SEAL (1) ---
	"seer_nonferrous_alloy_flux_hearth_rig": {
		"glb_path": "res://data/stations/seers_amber/seer_nonferrous_alloy_flux_hearth_rig.glb",
		"culture": "seers",
		"title": "Seer Non-Ferrous Silicon-Bronze & Bismuth Flux-Annealing Hearth",
		"prompt": "Pump Copper Bellows & Quench Diamagnetic Alloy Crucible",
		"lore": "Zero iron touches this hearth: copper bellows and nephrite quench troughs temper silicon-bronze and bismuth wards without magnetizing a single grain.",
		"npc_clip": "seer_alloy_resonance_anneal",
		"npc_prop": "seer_nonferrous_flux_anneal_tongs",
		"operator_offset": Vector3(0.18, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "flame",
	},
	"seer_future_flux_receiver_array_rig": {
		"glb_path": "res://data/stations/seers_amber/seer_future_flux_receiver_array_rig.glb",
		"culture": "seers",
		"title": "Seer Parabolic Copper & Quartz Future-Flux Receiver Array",
		"prompt": "Slew Copper Receiver Dish & Tune Quartz Core",
		"lore": "A non-ferrous copper paraboloid and hexagonal quartz resonator listen for weak retrocausal flux ripples drifting out of high-latitude anomalies.",
		"npc_clip": "seer_flux_staff_divine",
		"npc_prop": "seer_future_flux_hand_receiver",
		"operator_offset": Vector3(0.0, 0.0, 1.52),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "oracle",
	},
	"seer_bismuth_anomaly_pendulum_shrine_rig": {
		"glb_path": "res://data/stations/seers_amber/seer_bismuth_anomaly_pendulum_shrine_rig.glb",
		"culture": "seers",
		"title": "Seer Stepped-Bismuth Anomaly Pendulum Shrine",
		"prompt": "Read Diamagnetic Pendulum Drift Over Vernier Plinth",
		"lore": "Suspended on dielectric indigo silk beneath a nephrite arch, a stepped hopper-crystal bismuth bob traces invisible extraplanar phase shear.",
		"npc_clip": "seer_bismuth_plumb_steady",
		"npc_prop": "seer_bismuth_diamagnetic_plumb",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "bell",
	},
	"seer_harbour_flux_calibration_pillar_rig": {
		"glb_path": "res://data/stations/seers_amber/seer_harbour_flux_calibration_pillar_rig.glb",
		"culture": "seers",
		"title": "Seer Harbour Diamagnetic Flux Calibration Pillar",
		"prompt": "Align Counter-Rotating Bismuth Calibration Rings",
		"lore": "Before any Seer dispatch vessel clears harbour, navigators zero their non-ferrous declination scrolls against these twin spinning bronze-and-bismuth rings.",
		"npc_clip": "seer_flux_staff_divine",
		"npc_prop": "seer_silk_flux_declination_scroll",
		"operator_offset": Vector3(0.0, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.42,
		"audio_kind": "clock",
	},
	"seer_probability_punch_tape_console_rig": {
		"glb_path": "res://data/stations/seers_amber/seer_probability_punch_tape_console_rig.glb",
		"culture": "seers",
		"title": "Seer Superconductor Probability & Punch-Tape Horizon Console",
		"prompt": "Advance Perforated Context Tape & Read p(doom) Dial",
		"lore": "Twin copper busbars and a slow ivory punch-tape reel drive a trembling dial needle that rarely leaves the 80–99% crimson horizon sector.",
		"npc_clip": "seer_punch_tape_read",
		"npc_prop": "seer_context_window_punch_reel",
		"operator_offset": Vector3(0.0, 0.0, 1.28),
		"operator_yaw": PI,
		"ambient_idle": 0.60,
		"audio_kind": "clock",
	},
	"as_amber_seal_tally_vault_rig": {
		"glb_path": "res://data/stations/seers_amber/as_amber_seal_tally_vault_rig.glb",
		"culture": "amber-seal",
		"title": "Court of the Amber Seal Multi-Party Bond Press & Paktong Vault",
		"prompt": "Pull Chancery Bond Press & Verify Paktong Escrow Vault",
		"lore": "A decoupled paktong bond press stamps split nephrite-and-amber tallies beside a double-hasp escrow vault guarded under Court of the Amber Seal lien.",
		"npc_clip": "as_amber_tally_stamp",
		"npc_prop": "as_seal_bank_wax_matrix",
		"operator_offset": Vector3(0.28, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.25,
		"audio_kind": "press",
	},

	# --- WAVE #1: SCREAMERS (5 — 0% SCRIPT), BANDITS (5) & MERCENARIES (4) ---
	"scr_captive_pen_shaduf_cage_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/scr_captive_pen_shaduf_cage_rig.glb",
		"culture": "screamers",
		"title": "Screamer Counterweight Shaduf & Rebar-Bamboo Captive Cage",
		"prompt": "Haul Shaduf Sweep & Raise Bamboo-Rebar Cage",
		"lore": "Stone-weighted hyperbamboo sweeps hoist a Fort Kalor rebar-and-culm cage clear of the jungle floor beneath skull-and-bloodwood warning dots.",
		"npc_clip": "crank_windlass",
		"npc_prop": "scr_liana_lasso",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"scr_howl_culm_wind_organ_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/scr_howl_culm_wind_organ_rig.glb",
		"culture": "screamers",
		"title": "Howl-Culm Seven-Pipe Acoustic Bamboo Wind Organ",
		"prompt": "Yaw Bored Culm Cluster Into Jungle Gust",
		"lore": "Seven bored giant-bamboo resonators crowned with bleached skulls and bright salvaged plastic collars hoot territorial chords across the canopy.",
		"npc_clip": "inspect_device",
		"npc_prop": "scr_skull_pod_rattle",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "oracle",
	},
	"scr_millipede_ranch_feed_gate_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/scr_millipede_ranch_feed_gate_rig.glb",
		"culture": "screamers",
		"title": "Screamer Chitin-Slat Millipede Ranch Gate & Feed Chute",
		"prompt": "Lift Chitin Portcullis & Turn Feed-Hopper Wheel",
		"lore": "Carapace-armoured drop gates and a bamboo mash drum meter fermented shade-manioc pulp into giant millipede breeding pens.",
		"npc_clip": "crank_windlass",
		"npc_prop": "scr_millipede_goad",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	"scr_watcher_bark_mask_bow_lathe_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/scr_watcher_bark_mask_bow_lathe_rig.glb",
		"culture": "screamers",
		"title": "Watcher-Bark Acoustic Mask Bow-Lathe & Pigment Bench",
		"prompt": "Pump Liana Bow-Spindle & Gouge Bloodwood Mask",
		"lore": "A reciprocating liana bow-drill hollows resonant bloodwood and watcher-bark war-masks inlaid with prized bright plastic shards.",
		"npc_clip": "craft_bench",
		"npc_prop": "scr_bloodwood_paint_gourd",
		"operator_offset": Vector3(0.0, 0.0, 1.36),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "clock",
	},
	"scr_raider_barge_net_boom_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/scr_raider_barge_net_boom_rig.glb",
		"culture": "screamers",
		"title": "Screamer Raider Barge Capture-Net Boom & Liana Reel",
		"prompt": "Swing Weighted Liana Net-Boom & Crank Reel",
		"lore": "Lashed river-raid culms swing a stone-and-bolt-weighted capture net out over dugout channels to snag live captives unharmed.",
		"npc_clip": "crank_windlass",
		"npc_prop": "scr_weighted_capture_net",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"bdt_dry_dock_toll_davit_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/bdt_dry_dock_toll_davit_rig.glb",
		"culture": "bandits",
		"title": "Dry-Fleet Barnacled Hull-Spar Toll Davit & Chain Drum",
		"prompt": "Heave Gorge Toll-Chain & Slew Salvage Davit",
		"lore": "A rusted ship-spar davit salvaged from grounded hulls bars the defile until passing muleteers pay for a stamped brass pass-token.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_brass_pass_token",
		"operator_offset": Vector3(0.0, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "winch",
	},
	"bdt_ledger_bonfire_tally_press_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/bdt_ledger_bonfire_tally_press_rig.glb",
		"culture": "bandits",
		"title": "Debt-Burner's Tally-Breaker Press & Ledger Brazier",
		"prompt": "Drop Iron Breaker Platen Onto Seized Debt-Slates",
		"lore": "Captured bailiff tallies and tax-tablets are crushed beneath an iron breaker die before their splinters feed the roaring cresset.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_tally_firebrand_torch",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"bdt_outlaw_hq_cage_winch_and_cache_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/bdt_outlaw_hq_cage_winch_and_cache_rig.glb",
		"culture": "bandits",
		"title": "Outlaw Stronghold Ransom Gibbet Winch & Plunder Cache",
		"prompt": "Crank Iron Gibbet Capstan Above Ransom Coffer",
		"lore": "An iron-barred ransom cage sways from oak gallows timbers beside tarred plunder chests awaiting couriered salt and silver.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_warrant_signet",
		"operator_offset": Vector3(0.0, 0.0, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},
	"bdt_glass_eater_naphtha_retort_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/bdt_glass_eater_naphtha_retort_rig.glb",
		"culture": "bandits",
		"title": "Glass-Eater Outlaw Naphtha Retort & Fire-Pot Still",
		"prompt": "Crack Brass Condenser Valve & Stoke Retort Firebox",
		"lore": "Patched copper alembics crack stolen seep-crude into volatile light naphtha for cord-slung ceramic fire-pots.",
		"npc_clip": "craft_bench",
		"npc_prop": "bdt_naphtha_fire_pot",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "flame",
	},
	"bdt_lookout_mirror_tripwire_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/bdt_lookout_mirror_tripwire_rig.glb",
		"culture": "bandits",
		"title": "Crag Lookout Heliograph Mirror & Tripwire Alarm Bell",
		"prompt": "Flash Brass Signal Mirror & Test Tripwire Bell",
		"lore": "Polished salvage brass flashes caravan counts across three ridges while taut gorge tripwires ring the iron watch-bell.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"merc_bourse_contract_board_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/merc_bourse_contract_board_rig.glb",
		"culture": "mercenaries",
		"title": "Free-Company Hiring Bourse Charter Carousel & Muster Gong",
		"prompt": "Spin Company Charter Carousel & Sound Muster Gong",
		"lore": "Wax-sealed company charters revolve beside a cast-brass muster gong where syndics bid silver talents for seasonal pike and musket contracts.",
		"npc_clip": "inspect_device",
		"npc_prop": "merc_company_charter_scroll",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "bell",
	},
	"merc_paymaster_talent_strongbox_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/merc_paymaster_talent_strongbox_rig.glb",
		"culture": "mercenaries",
		"title": "Company Paymaster Bullion Steelyard & Talent Strongbox",
		"prompt": "Weigh Contract Talent & Unhasp Steel Pay-Coffer",
		"lore": "Every soldier's muster-roll stipend is weighed on a brass balance over a double-locked steel pay-chest before march orders are read.",
		"npc_clip": "craft_bench",
		"npc_prop": "merc_paybook_ledger",
		"operator_offset": Vector3(0.0, 0.0, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"merc_company_forge_wain_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/merc_company_forge_wain_rig.glb",
		"culture": "mercenaries",
		"title": "Free-Company Wheeled Armourer Forge Wain & Grindstone",
		"prompt": "Pump Wain Bellows & Dress Pike Points on Grindstone",
		"lore": "Chocked behind the baggage train, the company armourer's wain re-tempers chipped halberds and lock-springs on the march.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "",
		"operator_offset": Vector3(0.18, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "flame",
	},
	"merc_spin_rocket_battery_rig": {
		"glb_path": "res://data/stations/bandits_screamers_mercs/merc_spin_rocket_battery_rig.glb",
		"culture": "mercenaries",
		"title": "Contract Artillery Six-Tube Spin-Rocket Battery Carriage",
		"prompt": "Traverse Six-Tube Rocket Rack & Set Quadrant Wheel",
		"lore": "Licensed Republic-pattern rifled launcher tubes mounted on a brass turntable hurl spin-stabilized salvos ahead of Jernknekt squares.",
		"npc_clip": "crank_windlass",
		"npc_prop": "rep_artillerist_linstock_quadrant",
		"operator_offset": Vector3(0.0, 0.0, -1.48),
		"operator_yaw": 0.0,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},

	# --- WAVE #5: THE IRON REPUBLIC (8) ---
	"rep_snou_bruk_pelton_dynamo_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_snou_bruk_pelton_dynamo_rig.glb",
		"culture": "iron-republic",
		"title": "Snou-Bruk Bucketed Pelton Turbine & Copper-Busbar DC Dynamo",
		"prompt": "Crack Penstock Needle-Valve & Check Dynamo Commutator",
		"lore": "High-head glacial meltwater jets strike twin bronze Pelton buckets, spinning a copper-wound dynamo that feeds furnace arcs across Roketstad.",
		"npc_clip": "crank_windlass",
		"npc_prop": "rep_hydro_sluice_ratchet_key",
		"operator_offset": Vector3(0.0, 0.0, 1.56),
		"operator_yaw": PI,
		"ambient_idle": 0.65,
		"audio_kind": "clock",
	},
	"rep_hydro_helve_trip_hammer_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_hydro_helve_trip_hammer_rig.glb",
		"culture": "iron-republic",
		"title": "Republic Water-Driven Cam Shaft & Heavy Helve Trip-Hammer",
		"prompt": "Engage Lugged Cam Barrel & Forge White-Hot Steel Bloom",
		"lore": "An iron-lugged cam barrel trips an oak-and-steel helve hammer in steady thunderstrokes, drawing dense canton steel billets under flying scale.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "rep_stahlborn_brass_ingot_tongs",
		"operator_offset": Vector3(0.0, 0.0, 1.58),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "press",
	},
	"rep_roketstad_tube_boring_lathe_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_roketstad_tube_boring_lathe_rig.glb",
		"culture": "iron-republic",
		"title": "Roketstad Horizontal Spin-Rocket Casing Boring & Rifling Lathe",
		"prompt": "Advance Brass Rifling Carriage Along Spinning Steel Tube",
		"lore": "Water-shaft belting turns seamless steel rocket casings against a micrometer-fed Stahlborn brass boring bar to cut precision spin venturis.",
		"npc_clip": "craft_bench",
		"npc_prop": "rep_clockmaker_escapement_caliper",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "clock",
	},
	"rep_urverkstad_lens_grinding_mill_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_urverkstad_lens_grinding_mill_rig.glb",
		"culture": "iron-republic",
		"title": "Urverkstad Eccentric Optical Mill & Footfall Cyan-Glass Lap",
		"prompt": "Lower Eccentric Brass Spindle Onto Footfall Lens Blank",
		"lore": "Salvaged cyan-tinted pre-Cataclysm glass from the Footfall crater is ground under rouge-fed brass laps into survey theodolites and naval spyglasses.",
		"npc_clip": "craft_bench",
		"npc_prop": "rep_footfall_ancient_lens_blank",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "clock",
	},
	"rep_urverkstad_master_escapement_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_urverkstad_master_escapement_rig.glb",
		"culture": "iron-republic",
		"title": "Urverkstad Guild Master Deadbeat Escapement & Mercury Regulator",
		"prompt": "Sight Deadbeat Anchor Beat & Check Mercury Gridiron Bob",
		"lore": "Twin mercury-compensated pendulum jars hold canton railway and canal-lock time within a tenth-second across winter frost and foundry heat.",
		"npc_clip": "inspect_device",
		"npc_prop": "rep_urverkstad_marine_chronometer",
		"operator_offset": Vector3(0.0, 0.0, 1.46),
		"operator_yaw": PI,
		"ambient_idle": 0.65,
		"audio_kind": "clock",
	},
	"rep_kors_slussen_miter_lock_capstan_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_kors_slussen_miter_lock_capstan_rig.glb",
		"culture": "iron-republic",
		"title": "Kors-Slussen Canal Miter-Lock Capstan & Rack-and-Pinion Sluice",
		"prompt": "Heave Four-Bar Canal Capstan & Raise Sluice Paddle",
		"lore": "Geared Stahlborn brass pinions and a four-bar capstan equalize lock chambers carrying heavy ore-nauen barges between Korsvatn levels.",
		"npc_clip": "crank_windlass",
		"npc_prop": "rep_nauen_barge_boathook",
		"operator_offset": Vector3(0.0, 0.0, 1.54),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"rep_lipp_quiet_copy_assay_bench_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_lipp_quiet_copy_assay_bench_rig.glb",
		"culture": "iron-republic",
		"title": "Lipp Customs Quiet-Copy Wafer Assay Balance & Embargo Die-Press",
		"prompt": "Pull Triskelion Embargo Press & Weigh Salvaged Circuit",
		"lore": "Customs assayers weigh every Footfall relic against Quiet-Copy registers before stamping export-permitted tools with the three-sword triskelion.",
		"npc_clip": "craft_bench",
		"npc_prop": "rep_ting_embargo_lead_seal_stamp",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"rep_footfall_starport_cryo_winch_rig": {
		"glb_path": "res://data/stations/iron_republic/rep_footfall_starport_cryo_winch_rig.glb",
		"culture": "iron-republic",
		"title": "Footfall Salvagers' Brotherhood Shear-Leg Cryo-Tank Hoist",
		"prompt": "Wind Geared Salvage Cable Drum & Steady Alloy Tank",
		"lore": "Braced larch-and-steel shear-legs straddle the Launch Pentagon frost-pit, winching frost-rimed white-alloy pressure vessels up for guild assay.",
		"npc_clip": "crank_windlass",
		"npc_prop": "rep_salvager_insulated_busbar_tongs",
		"operator_offset": Vector3(0.0, 0.0, 1.62),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},

	# --- WAVE #6: RUINS & DUNGEON EXPLORATION (5) ---
	"dlv_historian_shaft_winch_rig": {
		"glb_path": "res://data/stations/ruins_delve/dlv_historian_shaft_winch_rig.glb",
		"culture": "oidong",
		"title": "Order of Historians Saffron-Canopied Skylight Shaft Winch",
		"prompt": "Crank Brass Shaft Drum & Lower Lead-Weighted Delver Cage",
		"lore": "Beneath a saffron weather-canopy and sheet-lead collar, Order delvers lower bosun cages down breached skylight shafts into buried vaults.",
		"npc_clip": "crank_windlass",
		"npc_prop": "dlv_brass_carbide_brow_lamp",
		"operator_offset": Vector3(0.0, 0.0, 1.68),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},
	"dlv_wreck_bilge_siphon_pump_rig": {
		"glb_path": "res://data/stations/ruins_delve/dlv_wreck_bilge_siphon_pump_rig.glb",
		"culture": "oidong",
		"title": "Twin-Cylinder Brass Wreck-Hold Dewatering Siphon Pump",
		"prompt": "Rock Two-Man Pump Brake & Check Pressure-Dome Gauge",
		"lore": "Portable phosphor-bronze suction cylinders draw black bilge water out of flooded Tethis and submarine sub-decks so salvage divers can enter.",
		"npc_clip": "crank_windlass",
		"npc_prop": "dlv_tungang_code_shutter_lamp",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "press",
	},
	"dlv_counterweight_shaft_cage_rig": {
		"glb_path": "res://data/stations/ruins_delve/dlv_counterweight_shaft_cage_rig.glb",
		"culture": "oidong",
		"title": "Reclaimed Ancient Guide-Rail Shaft Lift & Lead Counterweight",
		"prompt": "Release Brass Sheave Brake & Balance Lead Ballast Block",
		"lore": "Order engineers refitted this pre-Cataclysm AUX-7 service shaft with bronze sheaves and a cast-lead counterweight to haul heavy RC-4 plates.",
		"npc_clip": "crank_windlass",
		"npc_prop": "dlv_ancient_override_crank_key",
		"operator_offset": Vector3(0.0, 0.0, 1.56),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "winch",
	},
	"dlv_ancient_cell_door_socket_rig": {
		"glb_path": "res://data/stations/ruins_delve/dlv_ancient_cell_door_socket_rig.glb",
		"culture": "oidong",
		"title": "Pre-Cataclysm Bulkhead RC-1 Power-Cell Console & Override Crank",
		"prompt": "Turn Manual Override Handwheel & Seat RC-1 Voltaic Cell",
		"lore": "A seamed white-alloy bulkhead stanchion whose cyan bus wakes when a charged RC-1 cell is locked home beside the geared manual retraction bolt.",
		"npc_clip": "inspect_device",
		"npc_prop": "rel_rc1_voltaic_energy_cell",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "oracle",
	},
	"dlv_expedition_camp_map_brazier_rig": {
		"glb_path": "res://data/stations/ruins_delve/dlv_expedition_camp_map_brazier_rig.glb",
		"culture": "oidong",
		"title": "Delver Base-Camp Ruin-Section Plotting Table & Saffron Brazier",
		"prompt": "Swing Brass Shaft-Plumb Arm & Vent Tripod Brazier",
		"lore": "Pinned with saffron quarantine ribbons and three-dot seen/said/inferred margin studs, delvers log floor depths beside a warm coal cresset.",
		"npc_clip": "inspect_device",
		"npc_prop": "hist_scp_containment_register_board",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "flame",
	},

	# --- WAVE #7: PILGRIMAGES & DIPLOMACY (8) ---
	"dip_audience_petition_throne_dais_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/dip_audience_petition_throne_dais_rig.glb",
		"culture": "xanadu",
		"title": "Legation Audience Dais, Gilded Screen & Protocol Gong",
		"prompt": "Part Gilded Screen Shutter & Strike Protocol Gong",
		"lore": "Accredited envoys present sealed credentials from the lower carpet step only after the bronze protocol gong sounds three measured strokes.",
		"npc_clip": "inspect_device",
		"npc_prop": "dip_envoy_credentials_case",
		"operator_offset": Vector3(0.0, 0.0, 1.56),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	"dip_chancery_seal_press_brazier_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/dip_chancery_seal_press_brazier_rig.glb",
		"culture": "xanadu",
		"title": "Chancery Bull-Matrix Lever Press & Wax-Melting Brazier",
		"prompt": "Pull Chancery Bull Lever & Impress Vermilion Wax Matrix",
		"lore": "Molten vermilion wax ladled from the side brazier receives a decoupled bronze bull impression that grants customs-immune legation passage.",
		"npc_clip": "craft_bench",
		"npc_prop": "dip_chancery_wax_stick_and_matrix",
		"operator_offset": Vector3(0.0, 0.0, 1.42),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "press",
	},
	"dip_witnessed_treaty_table_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/dip_witnessed_treaty_table_rig.glb",
		"culture": "oidong",
		"title": "Three-Party Witnessed Treaty Table & Multi-Seal Carousel",
		"prompt": "Rotate Chancery Seal Carousel & Check Indemnity Balance",
		"lore": "Two signatory seats face across inlaid cedar while an Order or Amber-Seal neutral witness verifies bullion weights and counter-seals both copies.",
		"npc_clip": "inspect_device",
		"npc_prop": "dip_witnessed_treaty_diptych",
		"operator_offset": Vector3(0.0, 0.0, 1.52),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "clock",
	},
	"dip_embassy_protecting_power_mast_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/dip_embassy_protecting_power_mast_rig.glb",
		"culture": "xanadu",
		"title": "Legation Protecting-Power Flagstaff & Sanctuary Bell",
		"prompt": "Haul Split Truce-Pennant Halyard & Ring Sanctuary Bell",
		"lore": "When diplomatic relations rupture, hoisting a neutral protecting power's split saffron-and-white pennant places the compound under inviolable ward.",
		"npc_clip": "crank_windlass",
		"npc_prop": "dip_protecting_power_pennant",
		"operator_offset": Vector3(0.0, 0.0, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "bell",
	},
	"pil_tiered_votive_lamp_rack_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/pil_tiered_votive_lamp_rack_rig.glb",
		"culture": "xanadu",
		"title": "Three-Tiered Gilt-Bronze Temple Butter-Lamp Rack & Prayer Drum",
		"prompt": "Spin Gilt Prayer Cylinder & Trim Votive Wind-Hood",
		"lore": "Hundreds of clarified-butter wicks shimmer beneath a brass draft baffle while pilgrims turn the central mantra drum clockwise on arrival.",
		"npc_clip": "inspect_device",
		"npc_prop": "pil_butter_votive_lamp",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.55,
		"audio_kind": "flame",
	},
	"pil_passport_stamp_kiosk_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/pil_passport_stamp_kiosk_rig.glb",
		"culture": "jimjam",
		"title": "Shrine-Gate Pilgrim Safe-Conduct Passport Stamping Kiosk",
		"prompt": "Press Shrine Wax-Stamp Into Safe-Conduct Diptych",
		"lore": "Shrine wardens stamp each pilgrim's hinged boxwood passport tablet and toll the tally bell to log safe-conduct cohort numbers.",
		"npc_clip": "craft_bench",
		"npc_prop": "pil_passport_stamp_tablet",
		"operator_offset": Vector3(0.0, 0.0, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"pil_reliquary_procession_litter_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/pil_reliquary_procession_litter_rig.glb",
		"culture": "xanadu",
		"title": "Gilded Four-Pole Reliquary Procession Palanquin & Censers",
		"prompt": "Open Reliquary Shrine Doors & Swing Bronze Thuribles",
		"lore": "Resting on carved festival trestles between circuit stages, the gilded four-pole litter breathes juniper smoke from twin swinging thuribles.",
		"npc_clip": "inspect_device",
		"npc_prop": "pil_khata_silk_prayer_scarf",
		"detachable_prop": "pil_reliquary_procession_litter",
		"detachable_nodes": ["Prop_ReliquaryLitter", "Pivot_BellYoke", "Pivot_FireboxDoor", "Socket_WarmUplight"],
		"operator_offset": Vector3(0.0, 0.0, 1.54),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "oracle",
	},
	"pil_ys_amphitriton_truce_altar_rig": {
		"glb_path": "res://data/stations/pilgrimage_diplomacy/pil_ys_amphitriton_truce_altar_rig.glb",
		"culture": "hookfleet",
		"title": "Ys Giant-Tridacna Nacre Amphitriton Quadrennial Truce Altar",
		"prompt": "Turn Nacre Syzygy Ring & Raise Pearl-Shell Libation Basin",
		"lore": "Grown iridescent tridacna nacre and verdigris bronze mark the quadrennial maritime truce when rival Ring Sea fleets lay down arms at Ys.",
		"npc_clip": "inspect_device",
		"npc_prop": "pil_token_hykkousoi_amphitriton_nacre",
		"operator_offset": Vector3(0.0, 0.0, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "oracle",
	},

	# --- WAVE #8: WAR & WAR CAMPS (6) ---
	"war_camp_mobile_forge_wain_rig": {
		"glb_path": "res://data/stations/war_camps/war_camp_mobile_forge_wain_rig.glb",
		"culture": "mercenaries",
		"title": "Marching-Camp Farrier & Armourer Mobile Forge Wain",
		"prompt": "Pump Leather Wain Bellows & Spin Treadle Grindstone",
		"lore": "Chocked beside the baggage lines, farriers and camp smiths draw horseshoe nails and hone notched halberd edges over glowing charcoal.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "war_sapper_fascine_billhook",
		"operator_offset": Vector3(0.24, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "flame",
	},
	"war_siege_ballista_windlass_rig": {
		"glb_path": "res://data/stations/war_camps/war_siege_ballista_windlass_rig.glb",
		"culture": "mercenaries",
		"title": "Bronze-Skein Torsion Siege Ballista & Ratchet Windlass",
		"prompt": "Haul Four-Spoke Windlass Bars & Cock Torsion Slider",
		"lore": "Twin cast-bronze sinew skeins store lethal torsion as iron windlass handspikes haul the brass-shod bolt carriage back to the sear.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.62),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "winch",
	},
	"war_camp_kazan_field_kitchen_rig": {
		"glb_path": "res://data/stations/war_camps/war_camp_kazan_field_kitchen_rig.glb",
		"culture": "mercenaries",
		"title": "Regimental Hammered-Copper Kazan Cauldron & Kettle-Crane",
		"prompt": "Swing Iron Kettle-Crane & Turn Regimental Soup Paddle",
		"lore": "Both mess-hearth and sacred regimental rallying point, the hammered copper kazan simmers mutton, lentils, and crushed bucellatum for the cohort.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.50,
		"audio_kind": "flame",
	},
	"war_chirurgeon_triage_tent_table_rig": {
		"glb_path": "res://data/stations/war_camps/war_chirurgeon_triage_tent_table_rig.glb",
		"culture": "mercenaries",
		"title": "Field-Hospital Chirurgeon Operating Trestle & Sterilizer",
		"prompt": "Swing Brass Lamp-Boom & Vent Instrument Sterilizer",
		"lore": "Clean boiled linen, a pivoting brass reflector lamp, and a vinegar-and-spirits copper sterilizer keep wounded pikemen alive behind the lines.",
		"npc_clip": "craft_bench",
		"npc_prop": "war_chirurgeon_bone_saw_kit",
		"operator_offset": Vector3(0.0, 0.0, 1.38),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"war_principia_command_map_table_rig": {
		"glb_path": "res://data/stations/war_camps/war_principia_command_map_table_rig.glb",
		"culture": "mercenaries",
		"title": "Principia Headquarters Sand-Relief Tactical Table & Alidade",
		"prompt": "Sweep Brass Range-Alidade & Set Watch-Order Dial",
		"lore": "Beneath the cohort vexillum, marshals plot river crossings and siege-parallel saps with painted unit blocks and a brass range-arm.",
		"npc_clip": "inspect_device",
		"npc_prop": "war_cohort_vexillum_standard",
		"operator_offset": Vector3(0.0, 0.0, 1.44),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "clock",
	},
	"war_legion_cornu_muster_post_rig": {
		"glb_path": "res://data/stations/war_camps/war_legion_cornu_muster_post_rig.glb",
		"culture": "mercenaries",
		"title": "Camp Principia Brazen Cornu Rack & Watch-Bell Post",
		"prompt": "Toll Bronze Camp Watch-Bell & Inspect Racked Cornu Horns",
		"lore": "Racked G-curved brazen cornu horns and a heavy bronze watch-bell mark the four night reliefs and sound general assembly across the vallum.",
		"npc_clip": "inspect_device",
		"npc_prop": "war_legion_cornu_horn",
		"operator_offset": Vector3(0.0, 0.0, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "bell",
	},
	# --- Wave #3: Iziz & Vassals (Marr, Pylon, Talia, Dilihan, Shell) (10) ---
	"iziz_forgemaster_mech_gantry_winch_rig": {
		"glb_path": "res://data/stations/iziz_vassals/iziz_forgemaster_mech_gantry_winch_rig.glb",
		"culture": "iziz",
		"title": "Forgemaster's Walker-Bay Gantry Winch",
		"prompt": "Crank Walker-Bay Gantry Winch",
		"lore": "An orange-lacquered iron gantry hoists a Castra walker's armour plate over the forge pit while the Forgemaster's crew bolts the knee greave home.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"iziz_watch_hq_warrant_dispatch_press_rig": {
		"glb_path": "res://data/stations/iziz_vassals/iziz_watch_hq_warrant_dispatch_press_rig.glb",
		"culture": "iziz",
		"title": "Iziz Watch Warrant & Dispatch Press",
		"prompt": "Pull Warrant Press Bar",
		"lore": "The Watch house screw-press stamps the Imperial sun-orb seal onto warrants and courier dispatches before the night relief rides out.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"marr_navigators_greta_charta_orrery_rig": {
		"glb_path": "res://data/stations/iziz_vassals/marr_navigators_greta_charta_orrery_rig.glb",
		"culture": "marr",
		"title": "Navigators' Greta-Charta Orrery",
		"prompt": "Turn Charta Orrery Vernier",
		"lore": "A brass orrery over the Greta Charta sea-chart lets Marr's pilots reckon the moons' tides across the Cistal estuary bar.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.63),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"marr_xedaz_smuggler_watergate_portcullis_rig": {
		"glb_path": "res://data/stations/iziz_vassals/marr_xedaz_smuggler_watergate_portcullis_rig.glb",
		"culture": "marr",
		"title": "Xedaz Smugglers' Watergate Portcullis",
		"prompt": "Wind Watergate Portcullis",
		"lore": "A counterweighted oak-and-iron grille lifts at the Xedaz canal mouth when the right lantern code is shown from the lighter.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.33),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"marr_bodega_copper_rrom_alembic_mill_rig": {
		"glb_path": "res://data/stations/iziz_vassals/marr_bodega_copper_rrom_alembic_mill_rig.glb",
		"culture": "marr",
		"title": "Bodega Copper Rrom Alembic & Cane Mill",
		"prompt": "Turn Cane Mill & Open Lyne Valve",
		"lore": "A mule-sweep cane mill feeds a hammered copper alembic whose swan-neck lyne pipe drips the young rrom into charred puncheons.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"strongbow_nock_balloon_rig": {
		"glb_path": "res://data/stations/xanadu_frontier/strongbow_nock_balloon_rig.glb",
		"culture": "xanadu",
		"title": "Nock Landing Pad Moored Signal Balloon",
		"prompt": "Fire the Brass Oil-Burner & Check the Mooring Lines",
		"lore": "Saffron and azure oiled-silk gores over a wicker basket, tethered to bronze cleats on the Nock pad, signal the lift towns of the scarp below.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 2.35),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "flame",
	},
	"qiblai_oilfield_pump_and_still": {
		"glb_path": "res://data/stations/xanadu_frontier/qiblai_oilfield_pump_and_still.glb",
		"culture": "qiblai",
		"title": "West Gate Walking-Beam Oil Pump & Bitumen Still",
		"prompt": "Set the Walking Beam Nodding & Stoke the Pitch Still",
		"lore": "A timber samson post nods the pump beam over the seep well while the brick firebox boils crude in a copper vat and the coil drips pitch for the Decree's roofs.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.4, 0.0, 1.75),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	"lightwall_moonglass_kiln": {
		"glb_path": "res://data/stations/xanadu_frontier/lightwall_moonglass_kiln.glb",
		"culture": "xanadu",
		"title": "Glazier Moonglass Annealing Kiln",
		"prompt": "Open the Kiln Door & Turn the Annealing Batch",
		"lore": "An alabaster and basalt oven keeps moonglass panes at a slow amber glow so they cool without cracking; the blowpipes rest racked on its flank.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.2, 0.0, 2.15),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"pyl_monolith_breakers_shear_derrick_rig": {
		"glb_path": "res://data/stations/iziz_vassals/pyl_monolith_breakers_shear_derrick_rig.glb",
		"culture": "pylon",
		"title": "Monolith Breakers' Shear-Leg Derrick",
		"prompt": "Slew Shear-Leg Derrick",
		"lore": "White-rendered shear legs swing salvaged Monolith panels down to the tithe sledges under the flywheel brake of the breakers' crew.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"tal_university_observatory_dome_refractor_rig": {
		"glb_path": "res://data/stations/iziz_vassals/tal_university_observatory_dome_refractor_rig.glb",
		"culture": "talia",
		"title": "University Observatory Dome Refractor",
		"prompt": "Sight Great Refractor",
		"lore": "The University's brass refractor rides an elevation trunnion beneath a slotted dome; the vernier logs the giants' moon each clear night.",
		"npc_clip": "hold_astrolabe_sight",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.67),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"tal_east_gate_caravan_weighbridge_rig": {
		"glb_path": "res://data/stations/iziz_vassals/tal_east_gate_caravan_weighbridge_rig.glb",
		"culture": "talia",
		"title": "East Gate Caravan Weighbridge",
		"prompt": "Weigh Caravan Load",
		"lore": "Every bale entering Talia's East Gate is balanced against bronze tithe weights on the twin-pan beam before the gate tax is struck.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"dil_salpan_potash_calciner_rake_rig": {
		"glb_path": "res://data/stations/iziz_vassals/dil_salpan_potash_calciner_rake_rig.glb",
		"culture": "dilihan",
		"title": "Salpan Potash Calciner & Sweep Rake",
		"prompt": "Crank Calciner Sweep Rake",
		"lore": "A windlass drags the long iron rake across the calciner hearth, turning leached salpan ash into white potash for the Aidol glassmen.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"shell_goto_sulfur_convoy_coaling_crane_rig": {
		"glb_path": "res://data/stations/iziz_vassals/shell_goto_sulfur_convoy_coaling_crane_rig.glb",
		"culture": "shell",
		"title": "Goto Sulfur Convoy Coaling Crane",
		"prompt": "Swing Coaling Crane Jib",
		"lore": "A steam-pit jib crane swings sulfur skips onto the Goto convoy wagons while peons below wet the yellow dust down.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	# --- Wave #4: Hykkousoi & Scyvoi (16) ---
	"hyk_ys_pearl_nacre_grading_cradle_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_ys_pearl_nacre_grading_cradle_rig.glb",
		"culture": "hykkousoi",
		"title": "Ys Pearl & Nacre Grading Cradle",
		"prompt": "Rock Pearl Grading Cradle",
		"lore": "Graded sieves rock in a cradle over a seawater trough while a balance beam sorts Ys pearls by weight for the Amphitriton market.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"hyk_ys_gill_mist_aerator_bath_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_ys_gill_mist_aerator_bath_rig.glb",
		"culture": "hykkousoi",
		"title": "Ys Gill-Mist Aerator Bath",
		"prompt": "Pump Gill-Mist Aerator",
		"lore": "A treadle bellows froths brine through bronze roses so gilled Hykkousoi can breathe easy in the dry heat of the agora.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 2.11),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"hyk_kallipolis_murex_aril_dyeworks_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_kallipolis_murex_aril_dyeworks_rig.glb",
		"culture": "hykkousoi",
		"title": "Kallipolis Murex & Aril Dyeworks",
		"prompt": "Turn Dye-Vat Spindle",
		"lore": "Crushed murex and red aril steep in lead-lined vats; a spindle wheel lifts dripping wool skeins to oxidise to royal purple.",
		"npc_clip": "cook_stir",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"hyk_ys_amphitriton_kleroterion_allotment_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_ys_amphitriton_kleroterion_allotment_rig.glb",
		"culture": "hykkousoi",
		"title": "Amphitriton Kleroterion Allotment Machine",
		"prompt": "Release Kleroterion Lots",
		"lore": "Black and white bronze balls drop down the kleroterion's tube to choose which citizens sit the day's tide-court; the yoke bell rings the draw.",
		"npc_clip": "orate",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	"hyk_ys_drowned_genelab_lens_reader_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_ys_drowned_genelab_lens_reader_rig.glb",
		"culture": "hykkousoi",
		"title": "Drowned Gene-Lab Lens Reader",
		"prompt": "Align Lens Reader Mirror",
		"lore": "Salvaged from the drowned Ancient lab, a speculum mirror throws lamp-light through the reader's lens wheel onto etched coral slides.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.81),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"hyk_tethis_arcology_rib_shear_forge_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_tethis_arcology_rib_shear_forge_rig.glb",
		"culture": "hykkousoi",
		"title": "Tethis Arcology Rib-Shear Forge",
		"prompt": "Work Rib-Shear Bellows",
		"lore": "A flywheel shear cuts strips from the drowned arcology's steel ribs; the bellows lever keeps the hearth white for drawing them into nails.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.64),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"hyk_trigon_karst_orchid_cliff_winch_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_trigon_karst_orchid_cliff_winch_rig.glb",
		"culture": "hykkousoi",
		"title": "Trigon Karst Orchid Cliff Winch",
		"prompt": "Crank Orchid Cliff Winch",
		"lore": "Gatherers ride the bucket rope down Trigon's karst faces for vanilla orchids, the flywheel brake checking every metre of descent.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"hyk_pontus_fumarole_sulfur_condenser_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_pontus_fumarole_sulfur_condenser_rig.glb",
		"culture": "hykkousoi",
		"title": "Pontus Fumarole Sulfur Condenser",
		"prompt": "Open Condenser Valve",
		"lore": "Clay pipes draw fumarole steam through a stone condenser; the valve wheel and bellows lever keep yellow sulfur crusting on the baffles.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.56),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"hyk_nephtos_trireme_ram_slipway_capstan_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/hyk_nephtos_trireme_ram_slipway_capstan_rig.glb",
		"culture": "hykkousoi",
		"title": "Nephtos Trireme Ram Slipway Capstan",
		"prompt": "Push Slipway Capstan",
		"lore": "Twenty shipwrights walk the capstan bars to haul a bronze-rammed trireme up the Nephtos slip for careening.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.75),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"scv_baelu_windtower_karez_cistern_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_baelu_windtower_karez_cistern_rig.glb",
		"culture": "scyvoi",
		"title": "Baelu Windtower & Karez Cistern",
		"prompt": "Draw Karez Cistern Bucket",
		"lore": "A badgir windtower cools the domed karez cistern; the bucket rope on its flywheel windlass lifts cold water for the Baelu herds.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 2.13),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"scv_borunsa_salamander_breaking_post_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_borunsa_salamander_breaking_post_rig.glb",
		"culture": "scyvoi",
		"title": "Borunsa Salamander Breaking Post",
		"prompt": "Swing Breaking-Post Boom",
		"lore": "A swivelling boom on an iron-shod post walks a young fire salamander in circles until it accepts the halter and the rider's goad.",
		"npc_clip": "walk_lead",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 2.03),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"scv_kuren_felt_fulling_yurt_press_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_kuren_felt_fulling_yurt_press_rig.glb",
		"culture": "scyvoi",
		"title": "Kuren Felt-Fulling Yurt Press",
		"prompt": "Pull Felt Press Bar",
		"lore": "Wet wool batts rolled in reed mats are pressed and rolled under the weighted platen until they mat into yurt felt.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"scv_steppe_vertical_kilim_loom_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_steppe_vertical_kilim_loom_rig.glb",
		"culture": "scyvoi",
		"title": "Steppe Vertical Kilim Loom",
		"prompt": "Beat Kilim Weft",
		"lore": "A flywheel take-up beam and treadle heddle let a weaver build tamga-patterned kilims on the upright steppe loom.",
		"npc_clip": "weave_backstrap",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"scv_fort_ebon_scrap_bloomery_bellows_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_fort_ebon_scrap_bloomery_bellows_rig.glb",
		"culture": "scyvoi",
		"title": "Fort Ebon Scrap Bloomery & Bellows",
		"prompt": "Pump Bloomery Bellows",
		"lore": "Scrap iron from Fort Ebon's ruin is remelted in a clay bloomery; the lever bellows and flywheel blower keep the bloom glowing.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.60),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"scv_chariot_wheel_steam_bending_jig_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_chariot_wheel_steam_bending_jig_rig.glb",
		"culture": "scyvoi",
		"title": "Chariot-Wheel Steam-Bending Jig",
		"prompt": "Push Felloe Bending Bar",
		"lore": "Steamed ash felloes are levered round the jig's former and pinned to cure into the rims of Scyvoi war-chariot wheels.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.61),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"scv_kiln_fire_watch_horn_brazier_rig": {
		"glb_path": "res://data/stations/hykkousoi_scyvoi/scv_kiln_fire_watch_horn_brazier_rig.glb",
		"culture": "scyvoi",
		"title": "Kiln-Fire Watch Horn & Brazier",
		"prompt": "Sound Fire-Watch Horn",
		"lore": "When grass fires race toward the kilns, the watch pumps the brazier to signal flame and swings the yoked horn to call the herders.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 2.11),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	# --- Giants: Talovolci & Vrivolci (8) ---
	"tlv_clivobredos_lungskin_rope_twister_rig": {
		"glb_path": "res://data/stations/giants/tlv_clivobredos_lungskin_rope_twister_rig.glb",
		"culture": "talovolci",
		"title": "Clivobredos Lung-Skin Rope Twister",
		"prompt": "Crank Rope Twister",
		"lore": "Giant ropewalkers twist scinropos lung-skin strands on the drum and flywheel into hawsers thick enough to moor the Spirladunon hulls.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"tlv_spirladunon_ship_timber_pit_saw_rig": {
		"glb_path": "res://data/stations/giants/tlv_spirladunon_ship_timber_pit_saw_rig.glb",
		"culture": "talovolci",
		"title": "Spirladunon Ship-Timber Pit Saw",
		"prompt": "Work Pit-Saw Rope",
		"lore": "A flywheel-driven frame saw rips giant oak baulks over the pit, the pull rope returning the blade for the next stroke.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.70),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"tlv_godstep_tin_copper_bronze_tilt_rig": {
		"glb_path": "res://data/stations/giants/tlv_godstep_tin_copper_bronze_tilt_rig.glb",
		"culture": "talovolci",
		"title": "Godstep Tin-Copper Bronze Tilting Crucible",
		"prompt": "Tilt Bronze Crucible",
		"lore": "Bellows arms feed the crucible furnace and the tilting cradle pours ten-to-one bronze into the Godstep moulds for spirals and torcs.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.70),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"tlv_high_king_spiral_moot_carnyx_altar_rig": {
		"glb_path": "res://data/stations/giants/tlv_high_king_spiral_moot_carnyx_altar_rig.glb",
		"culture": "talovolci",
		"title": "High King's Spiral Moot & Carnyx Altar",
		"prompt": "Sound Moot Carnyx",
		"lore": "The boar-headed carnyx on its yoke calls the clans to the spiral moot stone where the High King hears suits under the open sky.",
		"npc_clip": "orate",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.80),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	"vrv_rilleforge_chainbreaker_anvil_helve_rig": {
		"glb_path": "res://data/stations/giants/vrv_rilleforge_chainbreaker_anvil_helve_rig.glb",
		"culture": "vrivolci",
		"title": "Rilleforge Chainbreaker Anvil & Helve Hammer",
		"prompt": "Trip Helve Hammer",
		"lore": "A cam-tripped helve hammer forges new tools from the sundered fetters of the First Risers; every Free Giant strikes one blow at their naming.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.75),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"vrv_tallwalls_nitre_saltpeter_leach_vat_rig": {
		"glb_path": "res://data/stations/giants/vrv_tallwalls_nitre_saltpeter_leach_vat_rig.glb",
		"culture": "vrivolci",
		"title": "Tallwalls Nitre & Saltpeter Leach Vats",
		"prompt": "Draw Leach-Vat Bucket",
		"lore": "Nitre earth scraped from the Tallwalls caves is leached in stepped vats; a bucket wheel lifts the liquor to the boiling pans.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.75),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"vrv_gatestep_boulder_deadfall_release_rig": {
		"glb_path": "res://data/stations/giants/vrv_gatestep_boulder_deadfall_release_rig.glb",
		"culture": "vrivolci",
		"title": "Gatestep Boulder Deadfall Release",
		"prompt": "Pull Deadfall Release Lever",
		"lore": "A windlass cocks the chained boulder over the Gatestep defile; one pull of the release lever drops it on any walker column climbing the pass.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, -1.52),
		"operator_yaw": 0.0,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"vrv_cloudstep_madder_weld_fulling_trough_rig": {
		"glb_path": "res://data/stations/giants/vrv_cloudstep_madder_weld_fulling_trough_rig.glb",
		"culture": "vrivolci",
		"title": "Cloudstep Madder & Weld Fulling Trough",
		"prompt": "Work Fulling Stocks",
		"lore": "Flywheel-lifted stocks pound madder-red and weld-yellow wool in the fulling trough until the cloth is thick enough for giant cloaks.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.70),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	# --- Glaziers (Laitwal) (6) ---
	"lw_cullet_glassblowing_gloryhole_rig": {
		"glb_path": "res://data/stations/glaziers/lw_cullet_glassblowing_gloryhole_rig.glb",
		"culture": "glaziers",
		"title": "Cullet Glassblowing Glory-Hole",
		"prompt": "Open Glory-Hole Door",
		"lore": "A cholet-brick glory-hole re-heats moonglass gathers; the bellows arm keeps its throat white while the blower turns the pipe.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.65),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"lw_potch_moonglass_wet_gangsaw_rig": {
		"glb_path": "res://data/stations/glaziers/lw_potch_moonglass_wet_gangsaw_rig.glb",
		"culture": "glaziers",
		"title": "Potch Moonglass Wet Gang-Saw",
		"prompt": "Run Wet Gang-Saw",
		"lore": "A flywheel draws the gang-saw carriage through raw potch blocks under a water drip, slicing moonglass blanks for the lamp-makers.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.60),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"lw_crystal_opal_lens_lapidary_rig": {
		"glb_path": "res://data/stations/glaziers/lw_crystal_opal_lens_lapidary_rig.glb",
		"culture": "glaziers",
		"title": "Crystal & Opal Lens Lapidary",
		"prompt": "Grind Opal Lens",
		"lore": "Treadle-driven laps grind and polish opal and rock-crystal lenses for the Seeing Mirrors and the Order's long-glasses.",
		"npc_clip": "grind_lens_rotary",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"lw_seeing_mirror_silvering_tilt_rig": {
		"glb_path": "res://data/stations/glaziers/lw_seeing_mirror_silvering_tilt_rig.glb",
		"culture": "glaziers",
		"title": "Seeing-Mirror Silvering Tilt Table",
		"prompt": "Tilt Silvering Table",
		"lore": "Tin-mercury amalgam is floated across the tilting table and the speculum blank is lowered into it to make a Laitwal seeing-mirror.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"lw_stair_foot_fifth_assay_balance_rig": {
		"glb_path": "res://data/stations/glaziers/lw_stair_foot_fifth_assay_balance_rig.glb",
		"culture": "glaziers",
		"title": "Stair-Foot Fifth Assay Balance",
		"prompt": "Weigh the Fifth",
		"lore": "Under the treaty at the Stair Foot, every fifth opal is weighed on the gilt knife-edge balance and entered in the Register of the Veins.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"lw_ledge_spicule_click_wheel_row_rig": {
		"glb_path": "res://data/stations/glaziers/lw_ledge_spicule_click_wheel_row_rig.glb",
		"culture": "glaziers",
		"title": "Ledge Spicule Click-Wheel Row",
		"prompt": "Turn Click-Wheels",
		"lore": "A row of spicule-glass click wheels on the ledge shrine is turned by passing miners, each click a prayer for the never-coming train.",
		"npc_clip": "kneel_pray",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	# --- South Rim: Warden & Kraghoul (7) ---
	"wdn_cliff_counterweight_basket_derrick_rig": {
		"glb_path": "res://data/stations/south_rim/wdn_cliff_counterweight_basket_derrick_rig.glb",
		"culture": "warden",
		"title": "Warden Cliff Counterweight Basket Derrick",
		"prompt": "Hoist Cliff Basket",
		"lore": "A cave-madder cedar derrick on the bench lip runs a wallhemp cable over its sheave; a stone counterweight brings loads up the cliff.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.55),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"wdn_octagon_mist_tea_rolling_roaster_rig": {
		"glb_path": "res://data/stations/south_rim/wdn_octagon_mist_tea_rolling_roaster_rig.glb",
		"culture": "warden",
		"title": "Octagon Mist-Tea Rolling Roaster",
		"prompt": "Turn Tea Roasting Drum",
		"lore": "Mist-tea leaves tumble in an octagonal drum over the ember bed, then the sweep beam rakes them onto the cooling tray.",
		"npc_clip": "cook_stir",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.87),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"wdn_wallhemp_cliff_rope_laying_jack_rig": {
		"glb_path": "res://data/stations/south_rim/wdn_wallhemp_cliff_rope_laying_jack_rig.glb",
		"culture": "warden",
		"title": "Wallhemp Cliff Rope-Laying Jack",
		"prompt": "Crank Rope-Laying Jack",
		"lore": "Tarred wallhemp yarns are twisted on the jack's drum and wheel into the cliff cables every Warden life depends on.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"wdn_draco_watch_raid_gong_brazier_rig": {
		"glb_path": "res://data/stations/south_rim/wdn_draco_watch_raid_gong_brazier_rig.glb",
		"culture": "warden",
		"title": "Draco Watch Raid Gong & Brazier",
		"prompt": "Strike Raid Gong",
		"lore": "When Lizardman raiders are sighted below the Draco Wall, the watch strikes the octagonal verdigris gong and lights the signal brazier.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.48),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "bell",
	},
	"krg_melinbru_melon_mash_press_vat_rig": {
		"glb_path": "res://data/stations/south_rim/krg_melinbru_melon_mash_press_vat_rig.glb",
		"culture": "kraghoul",
		"title": "Melinbru Melon-Mash Press Vat",
		"prompt": "Pull Mash Press Bar",
		"lore": "A screw platen presses fermented melon mash in the coopered vat; the run-off is barrelled as melinbru, the Kraghoul's sweet beer.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.50),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "press",
	},
	"krg_giant_refugee_scrap_bellows_forge_rig": {
		"glb_path": "res://data/stations/south_rim/krg_giant_refugee_scrap_bellows_forge_rig.glb",
		"culture": "kraghoul",
		"title": "Giant-Refugee Scrap Bellows Forge",
		"prompt": "Pump Giant Bellows",
		"lore": "Giants who fled the Dalab work salvaged Ancient plate on a bulkhead anvil, the beam bellows and blower wheel sized for their arms.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.60),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"frontier_barricade_toll_gate": {
		"glb_path": "res://data/stations/xanadu_frontier/frontier_barricade_toll_gate.glb",
		"culture": "dalab",
		"title": "Frontier Basalt-and-Log Toll Gate",
		"prompt": "Raise the Customs Boom & Collect the Road Toll",
		"lore": "Twin basalt pillars cribbed in logs carry a split portcullis over the road; a counterweighted boom and a customs table take the toll from every caravan.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(3.0, 0.0, 2.35),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"gihon_opal_barge_wharf_crane": {
		"glb_path": "res://data/stations/xanadu_frontier/gihon_opal_barge_wharf_crane.glb",
		"culture": "xanadu",
		"title": "Lake Gate Treadwheel Wharf Crane",
		"prompt": "Walk the Treadwheel & Swing the Jib over the Barge",
		"lore": "Men walk the oak treadwheel to wind the hoist while the bronze-collared mast slews its jib over the Opal River barges at the Lower Lake quays.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.1, 0.0, 2.05),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"lightwall_lapidary_wheel": {
		"glb_path": "res://data/stations/xanadu_frontier/lightwall_lapidary_wheel.glb",
		"culture": "xanadu",
		"title": "Glazier Treadle Lapidary Wheel",
		"prompt": "Pump the Treadle & Polish Black Opal",
		"lore": "A seated cutter rocks the treadle to spin the flywheel and the horizontal lap while a gourd drips water on the opal.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.1, 0.0, 0.75),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	# Xanadu guild and Order stations (settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md sections 4 and 8, 2026-12-07;
	# godot/tools/build_xanadu_guild_stations.py)
	"xg_goldsmith_bench_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_goldsmith_bench_rig.glb",
		"culture": "xanadu",
		"title": "Goldsmiths' Guild Bench & Pump Drill",
		"prompt": "Pierce the Gold Blank & Work the Hearth Bellows",
		"lore": "A master of the richest house in the valley spins the pump drill over the bench pin while the bellows beam breathes on the crucible's charcoal.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.35, 0.0, 0.95),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "flame",
	},
	"xg_spice_quern_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_spice_quern_rig.glb",
		"culture": "xanadu",
		"title": "Spicers' Rotary Quern & Sifting Table",
		"prompt": "Turn the Quern & Shake the Spice Through Muslin",
		"lore": "Saffron, turmeric, chili and cumin go under the runner stone and through the muslin sieve before the Spicers' Guild weighs them to the bazaar.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.45, 0.12, 0.75),
		"operator_yaw": PI,
		"ambient_idle": 0.45,
		"audio_kind": "press",
	},
	"xg_drawloom_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_drawloom_rig.glb",
		"culture": "xanadu",
		"title": "Weavers' Silk Drawloom",
		"prompt": "Beat the Weft & Draw the Figure Cords",
		"lore": "A weaver beats each silk pick home with the overslung batten while the drawboy pulls the figure harness that lifts the brocade's pattern.",
		"npc_clip": "weave_backstrap",
		"npc_prop": "",
		"operator_offset": Vector3(1.25, 0.04, 0.0),
		"operator_yaw": PI * 0.5,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	"xg_dye_vat_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_dye_vat_rig.glb",
		"culture": "xanadu",
		"title": "Dyers' Indigo Vat & Madder Cauldron",
		"prompt": "Swing the Skein Boom & Dip the Madder Basket",
		"lore": "Silk skeins swing out over the fermenting indigo on the slewing boom while a basket of yarn goes down into the simmering madder.",
		"npc_clip": "cook_stir",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.10, 1.1),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xg_prayer_wheel_lathe_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_prayer_wheel_lathe_rig.glb",
		"culture": "qiblai",
		"title": "Wheel Works Treadle Lathe",
		"prompt": "Pump the Treadle & Turn a Copper Mantra Drum",
		"lore": "In Qiblai's wheel works a turner treads the flywheel and trues the copper drum of a prayer wheel between its stocks before the gilt bands go on.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(-0.15, 0.06, 0.8),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	"xg_cacao_press_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_cacao_press_rig.glb",
		"culture": "xanadu",
		"title": "Phēr Cacao House Screw Press",
		"prompt": "Heave the Capstan Bar & Press the Cacao Paste",
		"lore": "Roasted cacao is ground to paste, bagged in cloth and pressed under a timber screw until the butter runs to the jar and the cakes go to the fair.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.08, 1.1),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"xg_strongwall_assay_furnace_rig": {
		"glb_path": "res://data/stations/xanadu_guilds/xg_strongwall_assay_furnace_rig.glb",
		"culture": "xanadu",
		"title": "Strongwall Assay Muffle Furnace",
		"prompt": "Open the Muffle & Lift the Cupels with the Tong Beam",
		"lore": "The Master of Mines' assayers cupel each ore button in the muffle and weigh the bead on the cased balance before the bullion takes the Fifth.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.3, 0.1, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"krg_notch_gate_tusk_portcullis_winch_rig": {
		"glb_path": "res://data/stations/south_rim/krg_notch_gate_tusk_portcullis_winch_rig.glb",
		"culture": "kraghoul",
		"title": "Notch Gate Tusk Portcullis Winch",
		"prompt": "Wind Tusk Portcullis",
		"lore": "A chain from the cable drum raises the mammoth-tusk portcullis in the fortified notch; a counterweight holds it against raiders.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	# --- Extraplanar & Valley Anomalies (8) ---
	"ext_ophanim_celestial_armillary_shrine_rig": {
		"glb_path": "res://data/stations/extraplanar/ext_ophanim_celestial_armillary_shrine_rig.glb",
		"culture": "extraplanar",
		"title": "Ophanim Celestial Armillary Shrine",
		"prompt": "Turn Armillary Rings",
		"lore": "Brass rings set with unblinking enamel eyes turn around a crystal globe; pilgrims say the Ophanim watch through them.",
		"npc_clip": "kneel_pray",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.87),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"ext_noh_porcelain_seven_mask_chorus_altar_rig": {
		"glb_path": "res://data/stations/extraplanar/ext_noh_porcelain_seven_mask_chorus_altar_rig.glb",
		"culture": "extraplanar",
		"title": "Porcelain Seven-Mask Chorus Altar",
		"prompt": "Turn Mask Crown Gear",
		"lore": "Seven porcelain masks on a crown gear rotate to face the supplicant, each with a different stillness; a yoked bell marks each turn.",
		"npc_clip": "kneel_pray",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.45),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"ext_ley_chord_tuning_fork_resonator_rig": {
		"glb_path": "res://data/stations/extraplanar/ext_ley_chord_tuning_fork_resonator_rig.glb",
		"culture": "extraplanar",
		"title": "Ley-Chord Tuning-Fork Resonator",
		"prompt": "Strike Ley Tuning Fork",
		"lore": "A crown gear sets the striker against tuned bronze forks; their hum is used to find and calibrate the ley chords crossing the valley.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.40),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"ext_phase_anchor_tesseract_pylon_rig": {
		"glb_path": "res://data/stations/extraplanar/ext_phase_anchor_tesseract_pylon_rig.glb",
		"culture": "extraplanar",
		"title": "Phase-Anchor Tesseract Pylon",
		"prompt": "Align Phase-Anchor Vernier",
		"lore": "A nested-cube lattice turns inside the pylon; its vernier must be held true or the ground around it begins to slip out of phase.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.83),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"anom_dorado_portal_iris_lock_gantry_rig": {
		"glb_path": "res://data/stations/extraplanar/anom_dorado_portal_iris_lock_gantry_rig.glb",
		"culture": "extraplanar",
		"title": "Dorado Portal Iris-Lock Gantry",
		"prompt": "Crank Portal Iris Lock",
		"lore": "An escapement wheel steps the iris leaves of the Dorado portal closed one notch at a time while a windlass keeps the gantry braced.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"anom_stilled_ground_chrono_obelisk_rig": {
		"glb_path": "res://data/stations/extraplanar/anom_stilled_ground_chrono_obelisk_rig.glb",
		"culture": "extraplanar",
		"title": "Stilled Ground Chrono-Obelisk",
		"prompt": "Read Chrono-Obelisk",
		"lore": "The obelisk's escapement ticks slower the nearer the Stilled Ground; surveyors read the lag from its yoke bell to map the edge.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.79),
		"operator_yaw": PI,
		"ambient_idle": 0.30,
		"audio_kind": "clock",
	},
	"anom_babel_house_non_euclidean_door_rig": {
		"glb_path": "res://data/stations/extraplanar/anom_babel_house_non_euclidean_door_rig.glb",
		"culture": "extraplanar",
		"title": "Babel House Non-Euclidean Door",
		"prompt": "Turn Babel Door",
		"lore": "A door frame that swings on its azimuth pivot opens onto rooms that do not fit behind it; the drum counter logs who went through.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.40,
		"audio_kind": "oracle",
	},
	"anom_lake_that_falls_inverse_siphon_rig": {
		"glb_path": "res://data/stations/extraplanar/anom_lake_that_falls_inverse_siphon_rig.glb",
		"culture": "extraplanar",
		"title": "Lake-That-Falls Inverse Siphon",
		"prompt": "Draw Inverse Siphon Bucket",
		"lore": "Where the lake falls upward, a water wheel and bucket rope tap the rising sheet; the water arrives cold and tastes of iron.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.00, 0.00, 1.87),
		"operator_yaw": PI,
		"ambient_idle": 0.15,
		"audio_kind": "winch",
	},
	"viridian_tea_brick_screw_press": {
		"glb_path": "res://data/stations/xanadu_guilds/viridian_tea_brick_screw_press.glb",
		"culture": "qiblai",
		"title": "Order of Viridian Thought Tea-Brick Press",
		"prompt": "Spin the Capstan Wheel & Press Steamed Tea into Bricks",
		"lore": "Steamed leaf from the Order's estate is packed in cedar moulds and pressed under the capstan screw into bricks, wrapped in leaf for the road to Qiblai.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.06, 1.0),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"tempest_archery_butts_and_target_wheel": {
		"glb_path": "res://data/stations/xanadu_guilds/tempest_archery_butts_and_target_wheel.glb",
		"culture": "qiblai",
		"title": "House of the Tempest Archery Butts",
		"prompt": "Spin the Target Wheel & Loose at the Swinging Basket",
		"lore": "The Violet Storm's riders shoot at a turning straw wheel and a wicker ball swung from the gallows: practice for chasing a raid, never for making war.",
		"npc_clip": "bow_shot",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.08, 4.5),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "winch",
	},
	"lily_opium_cake_press": {
		"glb_path": "res://data/stations/xanadu_guilds/lily_opium_cake_press.glb",
		"culture": "qiblai",
		"title": "White Lily Latex House Cake Press",
		"prompt": "Pull the Lever & Press the Dried Latex into Cakes",
		"lore": "Sisters of the White Lily press the dried poppy tears into weighed cakes for the hospital's sleep, wrapping each in petals on the white stone table.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.04, 0.75),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	# --- Rift war (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 3.3; godot/tools/build_rift_war_stations.py) ---
	"xw_bronze_field_gun_carriage": {
		"glb_path": "res://data/stations/rift_war/xw_bronze_field_gun_carriage.glb",
		"culture": "xanadu",
		"title": "Bronze Field Gun on its Carriage",
		"prompt": "Lay the Gun: Knock the Quoin Home & Ram the Charge",
		"lore": "Bought in the north and hauled up the gorge road, the fort's bronze guns carry the Sultan's wheel on the reinforce. The gunners lay them down the road with the quoin and keep the powder in the magazine against the rock.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(1.05, 0.0, -0.95),
		"operator_yaw": -PI * 0.5,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	# --- Gold (settlements/xanadu/GOLD-PROPS-SCOPE.md 2.2-7.1; godot/tools/build_xanadu_gold_stations.py) ---
	"xau_stamp_battery_rig": {
		"glb_path": "res://data/stations/xanadu_gold/xau_stamp_battery_rig.glb",
		"culture": "xanadu",
		"title": "Five-Stamp Battery",
		"prompt": "Open the Gate to the Wheel & Feed the Mortar",
		"lore": "The water wheel turns the cam shaft; five iron-shod stamps rise on their cams and drop in turn on the quartz in the iron mortar. What passes the screen goes over the fleeces; the concentrate is sealed for Strongwall.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.3),
		"operator_yaw": PI,
		"ambient_idle": 0.5,
		"audio_kind": "stamp",
	},
	"xau_horse_whim_hoist": {
		"glb_path": "res://data/stations/xanadu_gold/xau_horse_whim_hoist.glb",
		"culture": "xanadu",
		"title": "Yak Whim over the Shaft",
		"prompt": "Drive the Yak Round & Land the Kibble",
		"lore": "A yak walks the ring and the great drum winds the rope over the head-frame sheave; the banksman at the collar lands each kibble of ore and tallies it for the house.",
		"npc_clip": "walk_lead",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 4.3),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xau_adit_ventilation_bellows": {
		"glb_path": "res://data/stations/xanadu_gold/xau_adit_ventilation_bellows.glb",
		"culture": "xanadu",
		"title": "Adit Bellows",
		"prompt": "Work the Beam & Blow Air into the Drift",
		"lore": "Two tall hide bellows on a rocking beam drive fresh air down the plank duct to the face, where the fire-set smoke would otherwise lie till morning.",
		"npc_clip": "forge_pump_bellows",
		"npc_prop": "",
		"operator_offset": Vector3(1.55, 0.0, 0.35),
		"operator_yaw": -PI * 0.5,
		"ambient_idle": 0.4,
		"audio_kind": "winch",
	},
	"xau_rag_and_chain_pump": {
		"glb_path": "res://data/stations/xanadu_gold/xau_rag_and_chain_pump.glb",
		"culture": "xanadu",
		"title": "Rag-and-Chain Pump",
		"prompt": "Turn the Cranks & Draw the Sump Dry",
		"lore": "Rag balls on an endless chain climb the wooden pipe and bring the water up from the sump; two men on the cranks keep the drift dry through the thaw.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(1.05, 0.0, 0.0),
		"operator_yaw": -PI * 0.5,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xau_arrastra": {
		"glb_path": "res://data/stations/xanadu_gold/xau_arrastra.glb",
		"culture": "xanadu",
		"title": "Arrastra",
		"prompt": "Lead the Mule Round & Grind the Ore",
		"lore": "The poor man's mill: a mule walks the sweep and the chained drag stones grind the ore on the paved floor of the pit, the gold settling into the cracks of the paving.",
		"npc_clip": "walk_lead",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 3.3),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"xau_rocker_cradle": {
		"glb_path": "res://data/stations/xanadu_gold/xau_rocker_cradle.glb",
		"culture": "xanadu",
		"title": "Rocker",
		"prompt": "Rock the Cradle & Pour",
		"lore": "The Tears' rocker: gravel in the punched-iron hopper, water poured on, the cradle rocked until the fines run over the apron and the riffles hold the colour.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.85, 0.0, -0.1),
		"operator_yaw": -PI * 0.5,
		"ambient_idle": 0.4,
		"audio_kind": "winch",
	},
	"xau_long_tom": {
		"glb_path": "res://data/stations/xanadu_gold/xau_long_tom.glb",
		"culture": "xanadu",
		"title": "Long Tom",
		"prompt": "Lift the Head Gate & Shake the Riddle",
		"lore": "Water from the wadi ditch runs down the long trough; the crew shovel gravel in at the head and the riddle at the foot drops the fines into the riffle box.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 2.75),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xau_crucible_tilting_furnace": {
		"glb_path": "res://data/stations/xanadu_gold/xau_crucible_tilting_furnace.glb",
		"culture": "xanadu",
		"title": "Tilting Crucible Furnace",
		"prompt": "Tilt the Crucible & Pour the Bars",
		"lore": "The refiners melt the cupelled gold in the wind furnace and pour it from the tilting cradle into the row of iron moulds: one kilo to the bar, weighed and sealed with the wheel.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.55, 0.0, -1.1),
		"operator_yaw": 0.0,
		"ambient_idle": 0.35,
		"audio_kind": "flame",
	},
	"xau_parting_still": {
		"glb_path": "res://data/stations/xanadu_gold/xau_parting_still.glb",
		"culture": "xanadu",
		"title": "Parting Still",
		"prompt": "Bank the Sand Bath & Draw the Damper",
		"lore": "Gold is parted from silver in the acid the powder makers' saltpeter yields: the stoneware still sits in hot sand, the fumes go up the hood and its damper is never left shut.",
		"npc_clip": "inspect_device",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.05),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "flame",
	},
	"xau_cementation_kiln": {
		"glb_path": "res://data/stations/xanadu_gold/xau_cementation_kiln.glb",
		"culture": "xanadu",
		"title": "Cementation Kiln",
		"prompt": "Seal the Kiln Door & Stoke",
		"lore": "The old refinery: gold foil packed in salt and brick dust in earthen pots, kept at a red heat for days until the silver is drawn out into the cement.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.3),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "flame",
	},
	"xau_sultans_assay_balance_case": {
		"glb_path": "res://data/stations/xanadu_gold/xau_sultans_assay_balance_case.glb",
		"culture": "xanadu",
		"title": "The Sultan's Assay Balance",
		"prompt": "Open the Case & Weigh the Button",
		"lore": "The weighing hall's balance in its gilt glass case: the assay button against the Sultan's weights from the velvet tray, every reading written and sealed before the bullion leaves.",
		"npc_clip": "craft_bench",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 0.85),
		"operator_yaw": PI,
		"ambient_idle": 0.2,
		"audio_kind": "bell",
	},
	"xau_mint_rolling_mill": {
		"glb_path": "res://data/stations/xanadu_gold/xau_mint_rolling_mill.glb",
		"culture": "xanadu",
		"title": "Mint Rolling Mill",
		"prompt": "Turn the Crank & Roll the Strip",
		"lore": "Cast gold strips pass the iron rolls again and again until they are the thickness of a qud; the moneyers anneal them between passes.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(-0.7, 0.0, 0.75),
		"operator_yaw": PI * 0.5,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"xau_mint_blank_cutter": {
		"glb_path": "res://data/stations/xanadu_gold/xau_mint_blank_cutter.glb",
		"culture": "xanadu",
		"title": "Mint Blank Cutter",
		"prompt": "Swing the Fly & Cut the Blanks",
		"lore": "The fly lever spins the screw down and the punch cuts a round blank from the strip at every swing: two hundred and fifty to the kilo.",
		"npc_clip": "ual_push",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 0.9),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "press",
	},
	"xau_mint_annealing_furnace": {
		"glb_path": "res://data/stations/xanadu_gold/xau_mint_annealing_furnace.glb",
		"culture": "xanadu",
		"title": "Mint Annealing Furnace",
		"prompt": "Slide the Tray In & Stoke",
		"lore": "Blanks hardened by the rolls and the punch are softened again on an iron tray in the muffle before the die strikes them.",
		"npc_clip": "smelt_blowpipe",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "flame",
	},
	"xau_mint_blanching_vats": {
		"glb_path": "res://data/stations/xanadu_gold/xau_mint_blanching_vats.glb",
		"culture": "xanadu",
		"title": "Mint Blanching Vats",
		"prompt": "Dip the Basket in the Pickle",
		"lore": "The annealed blanks come out dark; a dip in the pickle vat and a rinse in clean water bring up the bright gold before striking.",
		"npc_clip": "cook_stir",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 1.0),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xau_goldbeaters_block": {
		"glb_path": "res://data/stations/xanadu_gold/xau_goldbeaters_block.glb",
		"culture": "xanadu",
		"title": "Goldbeater's Block",
		"prompt": "Beat the Packet",
		"lore": "Two beaters strike in turn on the skin packet laid on the marble block, hours to a packet, until the leaf is thin enough to float on a breath.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, 0.72),
		"operator_yaw": PI,
		"ambient_idle": 0.4,
		"audio_kind": "press",
	},
	"xau_wire_draw_bench": {
		"glb_path": "res://data/stations/xanadu_gold/xau_wire_draw_bench.glb",
		"culture": "xanadu",
		"title": "Wire-Draw Bench",
		"prompt": "Wind the Windlass & Draw the Wire",
		"lore": "Gold rod is drawn through the plate's holes, each smaller than the last, the tongs pulled down the bench by the windlass strap, until it is thread for the brocade.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.0, 0.0, -1.55),
		"operator_yaw": 0.0,
		"ambient_idle": 0.35,
		"audio_kind": "winch",
	},
	"xau_gilders_roof_scaffold": {
		"glb_path": "res://data/stations/xanadu_gold/xau_gilders_roof_scaffold.glb",
		"culture": "xanadu",
		"title": "Gilder's Scaffold",
		"prompt": "Hoist the Size Pot & Lay the Leaf",
		"lore": "A light scaffold of poles against the gilt crown: the size pot and the leaf books go up in the bucket, and the gilder lays the leaf on the size with his tip.",
		"npc_clip": "crank_windlass",
		"npc_prop": "",
		"operator_offset": Vector3(0.05, 0.0, 1.4),
		"operator_yaw": PI * 0.5,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	# ---- Outlaw boss courts (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md section 3.3 item 1, W6 part 1, 2026-12-14) ----
	# One court per band, built by godot/tools/build_outlaw_court_stations.py (Python 16-phase joint + sweep audit), tested by
	# godot/tests/outlaw_court_stations_test.gd. No WORLD_STATION_PLACEMENTS yet: the camps have no Godot placement (W7).
	"bdt_rv_arrears_wall_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_rv_arrears_wall_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-04",
		"title": "The Arrears Wall",
		"prompt": "Chalk the Arrears",
		"lore": "Skein-Cutter's reivers chalk an employer's debt on the dressed stone in red, in rows of ten. Paid, the wall is washed; until then the muster bell rings and the steelyard takes its toll.",
		"npc_clip": "plaster_paint_frieze",
		"npc_prop": "bdt_rv_red_chalk_skein",
		"operator_offset": Vector3(0.0, 0.0, 1.30),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "bell",
	},
	"bdt_sth_sluice_wheel_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_sth_sluice_wheel_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-05",
		"title": "Dry-Tongue's Sluice Wheel",
		"prompt": "Turn the Sluice Wheel",
		"lore": "Under the culvert's broken roof Dry-Tongue keeps the wheel that lifts the cistern gate. Who drinks is decided here, under his cracked waterskin.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_sth_cracked_waterskin",
		"operator_offset": Vector3(-0.55, 0.0, 0.40),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"bdt_ge_cullet_quern_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_ge_cullet_quern_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-06",
		"title": "The Swearing-In Quern",
		"prompt": "Grind the Cullet",
		"lore": "Before Cracked Davo a recruit grinds retort glass on the quern, riddles it and chews it. The name he is sworn by is the one he takes then.",
		"npc_clip": "grind_lens_rotary",
		"npc_prop": "bdt_ge_cracked_lens",
		"operator_offset": Vector3(-0.35, 0.0, 0.95),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"bdt_ts_dead_cell_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_ts_dead_cell_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-07",
		"title": "The Dead-Cell Carousel",
		"prompt": "Turn the Carousel & Declare",
		"lore": "On the Bridge, Unit Zero-Nine hangs dead cells as rank badges. Live ones are weighed at the Declaration Post, and sold.",
		"npc_clip": "inspect_device",
		"npc_prop": "bdt_ts_dead_cell_badge",
		"operator_offset": Vector3(0.20, 0.0, 1.20),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"bdt_fg_boast_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_fg_boast_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-08",
		"title": "The Boast Bell",
		"prompt": "Ring the Bell & Boast",
		"lore": "In the Cat's Bowl a fighter rings the bell and makes the boast. The Deeds wall marks it white when it is made good and red when it is not.",
		"npc_clip": "orate",
		"npc_prop": "fg_wildcat_boast_aurochs_horn",
		"operator_offset": Vector3(0.20, 0.0, 1.35),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "bell",
	},
	"bdt_xb_backward_wheel_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_xb_backward_wheel_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-11",
		"title": "The Wheel Turned Backwards",
		"prompt": "Turn the Black Wheel Widdershins",
		"lore": "In the Monastery of the Ninth the great wheel is blacked, struck with nine violet strokes and turned the wrong way, under the eight-spoked wheel hung upside down.",
		"npc_clip": "ual_push",
		"npc_prop": "bdt_xb_blacked_wheel",
		"operator_offset": Vector3(0.0, 0.0, 1.05),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "bell",
	},
	"bdt_ddv_hand_rock_council_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_ddv_hand_rock_council_rig.glb",
		"culture": "outlaw",
		"band": "BF-12",
		"title": "Council at the Painted Hand Rock",
		"prompt": "Lay Tribute at the Rock",
		"lore": "Old Woman Crow holds council under the red horns over the open hand. Tribute is laid on the ledge; a horse left at the painted rock buys the road.",
		"npc_clip": "kneel_pray",
		"npc_prop": "bdt_ddv_painted_hand",
		"operator_offset": Vector3(0.10, 0.0, 1.20),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "oracle",
	},
	"bdt_lf_tally_bone_weigh_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_lf_tally_bone_weigh_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-13",
		"title": "The Tally-Bone's Weigh-Floor",
		"prompt": "Weigh the Train's Gold",
		"lore": "On the spiral of basalt slabs a train's gold is weighed on bronze, and the Tally-Bone scratches the weight on an oracle bone pegged beside the lot.",
		"npc_clip": "ops_cipher_write",
		"npc_prop": "bdt_lf_oracle_bone",
		"operator_offset": Vector3(0.45, 0.0, 1.25),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "oracle",
	},
	"bdt_ifr_clutch_hatchery_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_ifr_clutch_hatchery_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-14",
		"title": "The Clutch Hatchery",
		"prompt": "Riddle Warm Sand over the Clutch",
		"lore": "In the Clutch yard the pale eggs lie half buried in warm sand, each pit ringed with salt stones and flagged with a crimson rag, the back half under an orange sail.",
		"npc_clip": "ual_push",
		"npc_prop": "bdt_ifr_riding_goad",
		"operator_offset": Vector3(0.95, 0.0, 1.05),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"bdt_fdy_court_of_torque_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_fdy_court_of_torque_rig.glb",
		"culture": "outlaw",
		"band": "BF-16",
		"title": "The Court of Torque",
		"prompt": "Seal the Receipt",
		"lore": "The Struck Heir's chancery seals a receipt for everything taken, and the Register of the Robbed keeps the count against the day the Dynasty pays it back.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_fdy_forged_pass",
		"operator_offset": Vector3(0.0, 0.0, 0.90),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "press",
	},
	"bdt_khv_shade_drum_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_khv_shade_drum_court_rig.glb",
		"culture": "outlaw",
		"band": "BF-17",
		"title": "Ashkara's Shade Drum",
		"prompt": "Beat the Queen's Drum",
		"lore": "Under the shade the One-Queen's drum calls the Halved to the pairing ring. Beside it stands the twin-spear finial with one spear broken, and the nitre vat leaches.",
		"npc_clip": "hammer_anvil",
		"npc_prop": "bdt_khv_halved_finial_charm",
		"operator_offset": Vector3(-0.45, 0.0, 1.10),
		"operator_yaw": PI,
		"ambient_idle": 0.35,
		"audio_kind": "press",
	},
	"bdt_kr_chart_house_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_kr_chart_house_court_rig.glb",
		"culture": "outlaw",
		"band": "PF-02",
		"title": "Manuʻa's Chart House",
		"prompt": "Train the Lantaka",
		"lore": "Kapitan Manuʻa draws the stick charts in split cane and cowries, a black shell for each wreck, under a low thatch with no mast above it to be seen from the sea.",
		"npc_clip": "inspect_device",
		"npc_prop": "bdt_kr_white_moon_shell",
		"operator_offset": Vector3(0.85, 0.0, 1.05),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"bdt_lr_oar_tenth_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_lr_oar_tenth_court_rig.glb",
		"culture": "outlaw",
		"band": "PF-07",
		"title": "The Oar-Tenth Steelyard",
		"prompt": "Weigh the Oar-Tenth",
		"lore": "The Oar-King's tenth of every catch and cargo hangs on the bronze steelyard. Nothing here is iron: the lake eats it.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_lr_oar_badge",
		"operator_offset": Vector3(0.20, 0.0, 1.15),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
	"bdt_bw_thing_ring_court_rig": {
		"glb_path": "res://data/stations/outlaw_courts/bdt_bw_thing_ring_court_rig.glb",
		"culture": "outlaw",
		"band": "PF-08",
		"title": "The Thing on the Sandbar",
		"prompt": "Haul on the Thing's Windlass",
		"lore": "Nine posts round the basalt seat where the Lake-Speaker sits. The Thing's oar lies across the hung net; no flag flies.",
		"npc_clip": "crank_windlass",
		"npc_prop": "bdt_bw_barge_hook",
		"operator_offset": Vector3(0.90, 0.0, 1.20),
		"operator_yaw": PI,
		"ambient_idle": 0.3,
		"audio_kind": "winch",
	},
}

const WORLD_STATION_PLACEMENTS: Dictionary = {
	"oidong-highrift": [
		{
			"station_id": "longsong_hall_of_hours_clocks",
			"landmark": "Longsong Monastery — Hall of Hours (lr.hours)",
			"pos": Vector3(-154359.10, 2139.21, -25470.00),
			"yaw": 2.64195,
			"use_terrain_y": false,
		},
		{
			"station_id": "longsong_woodblock_press",
			"landmark": "Longsong Monastery — Printing House Press Hall",
			"pos": Vector3(-154312.13, 2064.71, -25736.59),
			"yaw": -0.49964,
			"use_terrain_y": false,
		},
		{
			"station_id": "theodiga_great_prayer_wheel",
			"landmark": "Longsong Monastery — Chapterhouse Court",
			"pos": Vector3(-154154.07, 2065.51, -25684.49),
			"yaw": 2.64195,
			"use_terrain_y": false,
		},
		{
			"station_id": "fg_chimes_gorge_stair_gin_hoist_rig",
			"landmark": "The Singing Gjar — Cliff-Head Gin Hoist",
			"pos": Vector3(532018.0, 1000.0, 18014.0),
			"yaw": 0.35,
			"use_terrain_y": true,
		},
	],
	"longsong": [
		{
			"station_id": "longsong_hall_of_hours_clocks",
			"landmark": "Hall of Hours (lr.hours)",
			"pos": Vector3(-71.0, 67.0, 118.5),
			"yaw": PI,
			"use_terrain_y": false,
		},
		{
			"station_id": "longsong_woodblock_press",
			"landmark": "Printing House Press Hall",
			"pos": Vector3(-157.5, -7.5, -138.0),
			"yaw": 0.0,
			"use_terrain_y": false,
		},
		{
			"station_id": "theodiga_great_prayer_wheel",
			"landmark": "Chapterhouse Court",
			"pos": Vector3(6.2, -6.7, -168.0),
			"yaw": PI,
			"use_terrain_y": false,
		},
	],
	"xanadu": [
		{"station_id": "theodiga_great_prayer_wheel", "landmark": "Grand Temple of Theodiga", "pos": Vector3(-42.0, 0.0, -68.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "azure_dream_shutter_and_cot", "landmark": "Monastery of the Azure Dream", "pos": Vector3(64.0, 0.0, -92.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "beacon_shutter_searchlight", "landmark": "Lightwall Beacon Bastion", "pos": Vector3(-118.0, 0.0, 44.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "flashing_eye_heliograph", "landmark": "Flashing-Eye Rim Watchpost", "pos": Vector3(136.0, 0.0, -140.0), "yaw": -0.6, "use_terrain_y": true},
		{"station_id": "gihon_fifth_bullion_scale", "landmark": "Gihon Fifth-Bullion Assay Hall", "pos": Vector3(24.0, 0.0, 38.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "gihon_qud_coin_press", "landmark": "Gihon Royal Mint", "pos": Vector3(32.0, 0.0, 38.0), "yaw": PI, "use_terrain_y": true},
	],
	"jimjam": [
		{"station_id": "jj_companion_bell_escapement_rig", "landmark": "Solstice Sanctuary Bell-Tower", "pos": Vector3(0.0, 0.0, -28.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "jj_kauntavan_block_press_rig", "landmark": "Kauntavan Royal Almanac Press", "pos": Vector3(26.0, 0.0, -12.0), "yaw": -PI * 0.5, "use_terrain_y": true},
		{"station_id": "jj_kulam_shaduf_screw_rig", "landmark": "Kulam Bund Step-Cistern", "pos": Vector3(-34.0, 0.0, 24.0), "yaw": 0.4, "use_terrain_y": true},
		{"station_id": "jj_updraft_clinker_kiln_rig", "landmark": "Potters' & Brickmakers' Ward", "pos": Vector3(44.0, 0.0, 32.0), "yaw": PI, "use_terrain_y": true},
	],
	"skywatch": [
		{"station_id": "jj_companion_bell_escapement_rig", "landmark": "Skywatch Solstice Sanctuary", "pos": Vector3(-8.5, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "jj_kauntavan_block_press_rig", "landmark": "Skywatch Optical & Ephemeris Assay", "pos": Vector3(16.0, 0.0, -6.0), "yaw": -PI * 0.5, "use_terrain_y": true},
	],
	"ardent": [
		{"station_id": "ard_bronze_bell_gun_casting_pit", "landmark": "Ardent Ordnance Foundry", "pos": Vector3(-38.0, 0.0, -22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "ard_cooperage_charring_cresset_rig", "landmark": "Glen Cooperage Yard", "pos": Vector3(22.0, 0.0, 18.0), "yaw": 0.5, "use_terrain_y": true},
		{"station_id": "ard_saltpeter_bronze_stamp_mill", "landmark": "Powder-Burn Stamp Leat", "pos": Vector3(-54.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "ard_swan_neck_pot_still_rig", "landmark": "Excise Malt Stillhouse", "pos": Vector3(30.0, 0.0, 18.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "ard_tolbooth_muster_bell_rig", "landmark": "Tolbooth Mercenary Bourse", "pos": Vector3(0.0, 0.0, 4.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "ard_vaktberg_screamer_cresset_rig", "landmark": "Vaktberg Border Beacon", "pos": Vector3(72.0, 0.0, -64.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"dilihan": [
		{"station_id": "iziz_palace_signal_heliograph_rig", "landmark": "Governor's Lantern-Dome Signal Deck", "pos": Vector3(0.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dil_aidol_quiet_copy_lathe", "landmark": "Quiet-Copy Gunsmith Armory", "pos": Vector3(-24.0, 0.0, 12.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "dil_kotgeta_tin_stamp_mill", "landmark": "Kotgeta Skarn Tin Leat", "pos": Vector3(36.0, 0.0, -28.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dil_salpan_potash_calciner_rake_rig", "landmark": "Salpan Flats — Potash Calciner", "pos": Vector3(-18.0, 0.0, 16.0), "yaw": 0.25, "use_terrain_y": true},
	],
	"catch-bowl": [
		{"station_id": "catch_bab_al_hawa_shaft_winch", "landmark": "Bab al-Hawa Artesian Bore-Head", "pos": Vector3(228018.0, 0.0, 432014.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dasri_saqiya_salt_rake_rig", "landmark": "Dasri Solta Halite Pans", "pos": Vector3(512018.0, 0.0, 216014.0), "yaw": 0.4, "use_terrain_y": true},
		{"station_id": "catch_bitta_alkali_ash_leach_mill", "landmark": "Bitta Alkali-Ash & Soap Works", "pos": Vector3(350016.0, 0.0, 826014.0), "yaw": 0.25, "use_terrain_y": true},
		{"station_id": "gills_pipe_corer_gashouse_rig", "landmark": "White Gills Brucite Chimney", "pos": Vector3(204016.0, 0.0, 776012.0), "yaw": -0.3, "use_terrain_y": true},
		{"station_id": "twins_red_cistern_portcullis_rig", "landmark": "Twins Red Cistern Water-Gate", "pos": Vector3(250018.0, 0.0, 820014.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "twins_sinter_weighbridge_rig", "landmark": "Twins Sinter-Gate Caravan Toll", "pos": Vector3(166018.0, 0.0, 924014.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "mantis_resin_steelyard_winnow_rig", "landmark": "Mantis Resinmonger Estates", "pos": Vector3(400016.0, 0.0, 244014.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "dasri_copper_mezcal_alembic_rig", "landmark": "Jabal Date-Spirit & Qishr Stillhouse", "pos": Vector3(624018.0, 0.0, 214014.0), "yaw": 0.5, "use_terrain_y": true},
		{"station_id": "dasri_copper_mezcal_alembic_rig", "landmark": "Arfwai Oasis Sablah Stillhouse", "pos": Vector3(354016.0, 0.0, 690012.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"stalker-range": [
		{"station_id": "siphon_arete_rim_windlass", "landmark": "Siphon Arete Rim Haul", "pos": Vector3(-22.0, 0.0, -30.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "stalker_pneumatic_gategun_turret", "landmark": "Stalker Gate Bastion", "pos": Vector3(18.0, 0.0, 12.0), "yaw": PI, "use_terrain_y": true},
	],
	"lizardmen": [
		{"station_id": "liz_bianzhong_silent_bell_rack_rig", "landmark": "Tuatara Flooded Bell-Court", "pos": Vector3(-16.0, 0.0, -14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "liz_nest_fermat_incubation_cradle_rig", "landmark": "Spore-Canopy Clutch Sanctuary", "pos": Vector3(18.0, 0.0, -20.0), "yaw": -0.5, "use_terrain_y": true},
		{"station_id": "liz_panemone_reed_windmill_rig", "landmark": "Reedlake Sedge Mill-Bund", "pos": Vector3(-34.0, 0.0, 22.0), "yaw": 0.25, "use_terrain_y": true},
		{"station_id": "liz_reliquary_coil_armillary_rig", "landmark": "Komodo Recursive Reliquary", "pos": Vector3(6.0, 0.0, 10.0), "yaw": PI, "use_terrain_y": true},
	],
	"dalab": [
		{"station_id": "dalab_god_cabinet_terminal_shrine_rig", "landmark": "Shrine of the Living God-Cabinet", "pos": Vector3(0.0, 0.0, -24.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dalab_hall_of_reformation_vat_couch_rig", "landmark": "Hall of Reformation", "pos": Vector3(22.0, 0.0, -18.0), "yaw": -PI * 0.5, "use_terrain_y": true},
		{"station_id": "dalab_ledge_cable_lift_winch_rig", "landmark": "Ledge Scarp Freight Headframe", "pos": Vector3(-32.0, 0.0, 28.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "dalab_span_pillar_signal_watch_rig", "landmark": "Great Span Bridge Semaphore Pier", "pos": Vector3(38.0, 0.0, 30.0), "yaw": 0.3, "use_terrain_y": true},
		{"station_id": "frontier_barricade_toll_gate", "landmark": "Frontier Road Toll Gate & Customs Boom", "pos": Vector3(0.0, 0.0, 44.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"fellgangs": [
		{"station_id": "fg_barricade_rail_portcullis_rig", "landmark": "Barricade Pass Defile Gate", "pos": Vector3(0.0, 0.0, 20.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "fg_blakhed_ropewalk_twister_jack_rig", "landmark": "Blakhed Cliff-Hawser Ropewalk", "pos": Vector3(-28.0, 0.0, -12.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "fg_chimes_gorge_stair_gin_hoist_rig", "landmark": "Chimes-Gorge Ice-Stair Head", "pos": Vector3(26.0, 0.0, -24.0), "yaw": -0.4, "use_terrain_y": true},
		{"station_id": "fg_kradz_vent_shaft_tripod_rig", "landmark": "Kradz Hidden Vent-Shaft", "pos": Vector3(-14.0, 0.0, -34.0), "yaw": 0.2, "use_terrain_y": true},
	],
	"kimr": [
		{"station_id": "kimr_lwgawd_herd_count_frame_rig", "landmark": "Lwgawd Aurochs Tally Gate", "pos": Vector3(-18.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "kimr_melyn_stone_ferment_vat_rig", "landmark": "Melyn Tufa Brew-House", "pos": Vector3(20.0, 0.0, 8.0), "yaw": -PI * 0.5, "use_terrain_y": true},
		{"station_id": "kimr_pueblo_night_ladder_hatch_rig", "landmark": "Kimr Pueblo Upper Terrace", "pos": Vector3(-8.0, 0.0, -18.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "kimr_rawnd_glyptodont_kiva_drum_rig", "landmark": "Rawnd Sunken Kiva", "pos": Vector3(6.0, 0.0, -22.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"guari": [
		{"station_id": "guari_blowpipe_furnace_station", "landmark": "Qoripata Silver-Smelters' Quarter", "pos": Vector3(-18.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "guari_backstrap_loom_station", "landmark": "Guari Four-Benches Weavers' Court", "pos": Vector3(16.0, 0.0, -12.0), "yaw": PI, "use_terrain_y": true},
	],
	"hill-talei": [
		# the forge's seat inside Airuna's smithy on the square's south side (laid "ai.core.smithy"; airuna.gd lifts it onto the
		# smithy's floor from HtTown.station_seats, this is the bare-ground fallback for other hosts)
		{"station_id": "htalei_burdinola_forge_station", "landmark": "Airuna Smithy & Burdinola Forge", "pos": Vector3(-15.5, 0.0, 13.45), "yaw": PI, "use_terrain_y": true},
		{"station_id": "htalei_txalaparta_station", "landmark": "Airuna Sanctuary & Fair Square", "pos": Vector3(14.0, 0.0, -10.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"locus": [
		{"station_id": "locus_pumpjack_walking_beam_rig", "landmark": "Locus North Lease Pumpjack Row", "pos": Vector3(-34.0, 0.0, 22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "locus_starfish_rotary_kelly_rig", "landmark": "Geomancers' Wildcat Derrick Pad", "pos": Vector3(28.0, 0.0, -18.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "locus_fractional_cracking_retort_rig", "landmark": "Locus Naphtha & Pitch Refinery", "pos": Vector3(-16.0, 0.0, -26.0), "yaw": PI, "use_terrain_y": true},
	],
	"yuni": [
		{"station_id": "verge_naphtha_cableway_hoist_rig", "landmark": "Lower Verge 856 m Cliff-Head Hoist", "pos": Vector3(212.0, 0.0, -44.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "yuni_grand_vault_geothermal_governor", "landmark": "Grand Vault Campus Powerhouse", "pos": Vector3(244.0, 0.0, 14.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "siphon_sulfur_wax_cauldron_rig", "landmark": "Siphon Pits — Pit-Head 04 Rendering Yard", "pos": Vector3(178.0, 0.0, 48.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"qiblai": [
		{"station_id": "qiblai_water_great_wheel_rig", "landmark": "Sacred River Ālph Great Wheel House", "pos": Vector3(0.0, 0.0, 612.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"compass-hills": [
		{"station_id": "compass_lodestone_flux_theodolite_rig", "landmark": "Third-Stone Non-Ferrous Flux Observatory", "pos": Vector3(12.0, 0.0, -14.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"tabisti": [
		{"station_id": "abyss_salt_crystal_altar_rig", "landmark": "East Abyss Halite Crystal Crown Sanctuary", "pos": Vector3(-24.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "tabisti_zsolnay_windtower_shadirvan_rig", "landmark": "Tabisti Trencadís Windtower Court", "pos": Vector3(18.0, 0.0, 14.0), "yaw": PI, "use_terrain_y": true},
	],
	"coyote": [
		{"station_id": "coyote_gate_protome_toll_scale_rig", "landmark": "Outland Gate Coyote-Protome Customs Arch", "pos": Vector3(0.0, 0.0, 22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "coyote_peak_emerald_sluice_rig", "landmark": "Kām-Hau Peak Schist Emerald Wash", "pos": Vector3(-28.0, 0.0, -16.0), "yaw": 0.4, "use_terrain_y": true},
		{"station_id": "coyote_hum_contour_resonator_rig", "landmark": "Hām Tonal-Contour Lithophone Court", "pos": Vector3(20.0, 0.0, -12.0), "yaw": -0.35, "use_terrain_y": true},
	],
	"beast-riders": [
		{"station_id": "br_mav_baobab_crawler_capstan_rig", "landmark": "Mav's Refuge Hollow-Baobab Capstan", "pos": Vector3(0.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "br_silk_loft_giant_reel_rig", "landmark": "Spider-Tribe Silk Reeling Loft", "pos": Vector3(-22.0, 0.0, 14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "br_pinnacle_cliff_roost_hoist_rig", "landmark": "Pinnacle Rock Wingclaw Eyrie Lip", "pos": Vector3(24.0, 0.0, -24.0), "yaw": PI, "use_terrain_y": true},
	],
	"painted-men": [
		{"station_id": "pm_ochre_celadonite_muller_rig", "landmark": "Danxia Five-Earth Pigment Basin", "pos": Vector3(-16.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "pm_pukamani_bullroarer_wind_rig", "landmark": "Payntja Pukamani Truce-Ring", "pos": Vector3(0.0, 0.0, -14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "pm_alcove_counterweight_ladder_rig", "landmark": "Danxia Cliff-Alcove Notched Ladder", "pos": Vector3(20.0, 0.0, -22.0), "yaw": PI, "use_terrain_y": true},
	],
	"korona": [
		{"station_id": "kor_hum_resonance_pipe_stone_rig", "landmark": "Tepui-Lip Six-Tone Hām Whistle Stone", "pos": Vector3(-18.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "kor_silkhead_gorge_winch_rig", "landmark": "Silkhead Golden-Cable Gorge Span", "pos": Vector3(22.0, 0.0, -20.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "kor_silkhead_lodestone_pendulum_rig", "landmark": "Silkhead Non-Ferrous Magnet Assay", "pos": Vector3(14.0, 0.0, 16.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"ash-nomads": [
		{"station_id": "ashnomad_grub_wine_chitin_still_rig", "landmark": "Ash-Plain Chieftain Grub-Wine Still", "pos": Vector3(-16.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "andaru_rheolith_fume_condenser_rig", "landmark": "Andarū Throne Fumarole Condenser", "pos": Vector3(20.0, 0.0, -16.0), "yaw": -0.4, "use_terrain_y": true},
		{"station_id": "andaru_obsidian_knapping_trip_rig", "landmark": "Andarū Tachylite Lapidary Yard", "pos": Vector3(12.0, 0.0, 18.0), "yaw": PI, "use_terrain_y": true},
	],
	"dzagh-vardzi": [
		{"station_id": "dv_chasm_wind_pipe_organ_rig", "landmark": "Kari-Tsikhe Chasm Wind-Organ Prow", "pos": Vector3(-22.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dv_nephrite_pendulum_wire_saw_rig", "landmark": "Dzedi-Kherkhi Nephrite Wire-Saw Leat", "pos": Vector3(18.0, 0.0, 14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "dv_golden_fleece_sluice_hammer_rig", "landmark": "Okros-Satsmisi Golden-Fleece Weir", "pos": Vector3(24.0, 0.0, -14.0), "yaw": -0.35, "use_terrain_y": true},
	],
	"kulanewa": [
		{"station_id": "kl_ikki_sampo_valgevask_forge_rig", "landmark": "Ikki-Linna Sampo Valge-Vask Forge", "pos": Vector3(-26.0, 0.0, 16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "kl_karum_kiyomizu_wharf_crane_rig", "landmark": "Karum-Al-Ma Kiyomizu Crane Quay", "pos": Vector3(24.0, 0.0, 20.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "kl_suudme_kellakoda_clearing_bell_rig", "landmark": "Suudme-Karum Kellakoda Clearing Court", "pos": Vector3(0.0, 0.0, -22.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"voth": [
		{"station_id": "voth_solstice_sun_brazier_altar_rig", "landmark": "Imperial Sun-Pyramid Forecourt", "pos": Vector3(0.0, 0.0, -34.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "voth_silt_strider_boarding_gantry_rig", "landmark": "Outer Canton Silt-Strider Causeway", "pos": Vector3(46.0, 0.0, 28.0), "yaw": -PI * 0.5, "use_terrain_y": true},
		{"station_id": "voth_tzintzun_artificer_conduit_rig", "landmark": "Tzintzun Imperial Artificer Vault", "pos": Vector3(-32.0, 0.0, -26.0), "yaw": 0.4, "use_terrain_y": true},
	],
	"shim": [
		{"station_id": "shim_blitrit_screw_vat_rig", "landmark": "Shim Chinampa Royal Blitrit Dyeworks", "pos": Vector3(-18.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "voth_silt_strider_boarding_gantry_rig", "landmark": "Shim Lake-Causeway Strider Quay", "pos": Vector3(24.0, 0.0, -16.0), "yaw": PI, "use_terrain_y": true},
	],
	"almua": [
		{"station_id": "almua_chitin_bireme_capstan_slip_rig", "landmark": "Almua Dip-Lagoon Admiralty Slipway", "pos": Vector3(-22.0, 0.0, 18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "voth_solstice_sun_brazier_altar_rig", "landmark": "Almua Harbour Sun-Sanctuary", "pos": Vector3(16.0, 0.0, -20.0), "yaw": PI, "use_terrain_y": true},
	],
	"drum": [
		{"station_id": "drum_sky_gate_cable_hoist_rig", "landmark": "The Drum — L01 Sky-Gate Rim Headframe", "pos": Vector3(0.0, 0.0, -24.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "drum_cauldron_arena_portcullis_rig", "landmark": "The Drum — The Cauldron Lower Pit Gate", "pos": Vector3(22.0, 0.0, 16.0), "yaw": PI, "use_terrain_y": true},
	],
	"torus": [
		{"station_id": "torus_forest_ring_waterwheel_lift_rig", "landmark": "The Torus — Rinkvolk Forest-Ring Orchard Leat", "pos": Vector3(-18.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"eternia": [
		{"station_id": "eternian_anker_clock_parade_rig", "landmark": "Anker Perpetual Horologium Court", "pos": Vector3(0.0, 0.0, -24.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "eternian_pneumatic_tube_dispatch_rig", "landmark": "Central Ministry Tube Dispatch Hall", "pos": Vector3(26.0, 0.0, -10.0), "yaw": -PI * 0.5, "use_terrain_y": true},
		{"station_id": "eternian_talking_head_terminal_rig", "landmark": "Hall of Ancestors Decree Niche", "pos": Vector3(-24.0, 0.0, -14.0), "yaw": PI * 0.5, "use_terrain_y": true},
		{"station_id": "eternian_canal_miter_lock_winch_rig", "landmark": "Grand Canal Miter-Lock Basin", "pos": Vector3(14.0, 0.0, 32.0), "yaw": PI, "use_terrain_y": true},
	],
	"lux": [
		{"station_id": "lux_celadon_dragon_kiln_damper_rig", "landmark": "Lux Climbing Dragon-Kiln Terrace", "pos": Vector3(-18.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "eternian_canal_miter_lock_winch_rig", "landmark": "Lux Porcelain Barge Lock", "pos": Vector3(22.0, 0.0, 20.0), "yaw": PI, "use_terrain_y": true},
	],
	"farside": [
		{"station_id": "farside_kelp_potash_calciner_rig", "landmark": "Farside Bull-Kelp & Soda-Ash Foreshore", "pos": Vector3(-14.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"hayrant": [
		{"station_id": "hayrant_cyber_totem_resonator_rig", "landmark": "Mirabilis Central Sutar-Pira Totem Plaza", "pos": Vector3(0.0, 0.0, -20.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "hayrant_sheritu_larch_flume_gate_rig", "landmark": "Sheritu Escarpment Ship-Larch Flume Head", "pos": Vector3(32.0, 0.0, 18.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"battered-port": [
		{"station_id": "battered_port_tsunami_cliff_hoist_rig", "landmark": "Battered Port Sea-Cliff Lugger Hoist & Watch Gong", "pos": Vector3(0.0, 0.0, 22.0), "yaw": PI, "use_terrain_y": true},
	],
	"the-wheel": [
		{"station_id": "wheel_cyberlich_phylactery_cradle_rig", "landmark": "The Wheel — Central Hub Cyberlich Sanctum", "pos": Vector3(0.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"deep-ward": [
		{"station_id": "fb_trench_hydrophone_tsunami_gong_rig", "landmark": "Prou-Torre Seaward Watch — 260 Hz Hydrophone & Tsunami Gong", "pos": Vector3(-28.0, 0.0, -24.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "fb_moonpool_nephrite_dive_winch_rig", "landmark": "Deep-Ward Ark Anchorage — Moon-Pool Nephrite Dive Davit", "pos": Vector3(18.0, 0.0, -30.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "fb_paktong_bellows_smelt_hearth_rig", "landmark": "Smelters' Pontoon — Gimbaled 89d Paktong Hearth", "pos": Vector3(-16.0, 0.0, 14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "fb_seven_bar_nephrite_lithophone_rig", "landmark": "Syzygy Deck — Seven-Bar Nephrite Tide Lithophone", "pos": Vector3(0.0, 0.0, -8.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "fb_trench_chain_capstan_mooring_rig", "landmark": "Cyclopean Quay — Sawn-Nephrite Trench Escape Capstan", "pos": Vector3(26.0, 0.0, 18.0), "yaw": -0.45, "use_terrain_y": true},
		{"station_id": "fb_monsoon_rain_still_cistern_rig", "landmark": "Upper Deck — Butterfly Catechu Rain-Funnel & Brine Still", "pos": Vector3(-8.0, 0.0, 26.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "dw_sacrificial_nickel_ash_retort_rig", "landmark": "Drownlands Coppice — Tealcoppice Nickel-Ash Calcining Retort", "pos": Vector3(38.0, 0.0, -12.0), "yaw": -PI * 0.5, "use_terrain_y": true},
	],
	"fleetborn-cove": [
		{"station_id": "sk_golden_byssus_carding_wheel_rig", "landmark": "Arch Harbour — Shore-Kin Golden Sea-Byssus Carding Loft", "pos": Vector3(-18.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "fb_seven_bar_nephrite_lithophone_rig", "landmark": "Fleetborn Cove — Tide-Court Nephrite Lithophone", "pos": Vector3(6.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "fb_monsoon_rain_still_cistern_rig", "landmark": "Fleetborn Cove — Catechu Rain-Catch Cistern", "pos": Vector3(22.0, 0.0, 14.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "fb_paktong_bellows_smelt_hearth_rig", "landmark": "Copper-Tarn Quay — Paktong Assay & Crucible Hearth", "pos": Vector3(-24.0, 0.0, -18.0), "yaw": 0.4, "use_terrain_y": true},
	],
	"zeijani": [
		{"station_id": "zeijani_rolling_tuff_gate_counterweight_rig", "landmark": "Dhelv Outer Cavern — Rolling Tuff Portal & Bronze Counterweight", "pos": Vector3(0.0, 0.0, 22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "zeijani_skylight_bronze_heliostat_rig", "landmark": "Lamp-Mother Kiva Shaft — Skylight Bronze Heliostat", "pos": Vector3(-18.0, 0.0, -14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "zeijani_alecap_copper_retort_still_rig", "landmark": "Glow-Fungus Vault — Hammered Copper Alecap Stillhouse", "pos": Vector3(20.0, 0.0, -16.0), "yaw": -0.4, "use_terrain_y": true},
	],
	"islanders": [
		{"station_id": "kautoa_royal_shell_mint_drill_rig", "landmark": "Kautoa Royal Compound — Shell-Money Mint & Lapidary Bench", "pos": Vector3(-16.0, 0.0, -14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "valapo_twin_bellows_iron_hearth_rig", "landmark": "Valapo Smiths' Ward — Twin-Bellows Bloomery Hearth", "pos": Vector3(22.0, 0.0, 14.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "hikau_stick_chart_outrigger_loft_rig", "landmark": "Hikau Canoe-House — Outrigger Loft & Stick-Chart Frame", "pos": Vector3(-24.0, 0.0, 18.0), "yaw": 0.4, "use_terrain_y": true},
		{"station_id": "islander_ceremonial_kava_pounder_rig", "landmark": "Uma Ancestral Forecourt — Ceremonial Kava Tanoa & Pounder", "pos": Vector3(8.0, 0.0, -20.0), "yaw": PI, "use_terrain_y": true},
	],
	"hookfleet": [
		{"station_id": "port_mira_ranjrum_pot_still_rig", "landmark": "Port Mira Bonded Stillhouse — Copper-and-Brass Ranjrum Still", "pos": Vector3(-18.0, 0.0, 14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "hookfleet_salvage_tug_careen_winch_rig", "landmark": "Salvage Slipway — Ancient-Steel Careen Winch & Gantry", "pos": Vector3(24.0, 0.0, 18.0), "yaw": -0.45, "use_terrain_y": true},
		{"station_id": "port_mira_truce_semaphore_chain_rig", "landmark": "Pharos Mole — 50-km Truce Semaphore & Harbor-Chain Windlass", "pos": Vector3(0.0, 0.0, -24.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"throne": [
		{"station_id": "throne_fumarole_ranj_steam_kiln_rig", "landmark": "Throne Kipuka — Volcanic Fumarole Ranj-Bark Steam Kiln", "pos": Vector3(0.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "andaru_rheolith_fume_condenser_rig", "landmark": "Throne Fumarole Rim — Rheolith Fume Condenser", "pos": Vector3(22.0, 0.0, 14.0), "yaw": -0.4, "use_terrain_y": true},
		{"station_id": "zeijani_rolling_tuff_gate_counterweight_rig", "landmark": "Lava-Tube Refuge Mouth — Rolling Tuff Counterweight Gate", "pos": Vector3(-20.0, 0.0, 16.0), "yaw": 0.35, "use_terrain_y": true},
	],
	"noahs-regret": [
		{"station_id": "noahs_regret_lantaka_proofing_battery_rig", "landmark": "Hooked-Sun Sea-Battery — Sandbagged Bronze Lantaka Proofing Carriage", "pos": Vector3(-18.0, 0.0, -22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "boiling_bay_false_beacon_brazier_rig", "landmark": "Boiling Bay Headland — Wrecker's False-Beacon Tripod Brazier", "pos": Vector3(26.0, 0.0, -24.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "pirate_gibbet_prize_steelyard_rig", "landmark": "Careenage Tavern Quay — Gallows-Beam Prize Steelyard", "pos": Vector3(4.0, 0.0, 16.0), "yaw": PI, "use_terrain_y": true},
	],
	"seers": [
		{"station_id": "seer_nonferrous_alloy_flux_hearth_rig", "landmark": "Needle Foundry — Non-Ferrous Silicon-Bronze Flux Hearth", "pos": Vector3(-16.0, 0.0, 10.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "seer_future_flux_receiver_array_rig", "landmark": "Compass Hills Observatory — Parabolic Copper Future-Flux Array", "pos": Vector3(0.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "seer_bismuth_anomaly_pendulum_shrine_rig", "landmark": "Needle Cloister — Stepped Bismuth Anomaly Pendulum Shrine", "pos": Vector3(16.0, 0.0, 8.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "seer_harbour_flux_calibration_pillar_rig", "landmark": "Seer Quayhead — Harbour Diamagnetic Flux Calibration Pillar", "pos": Vector3(-22.0, 0.0, -14.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "seer_probability_punch_tape_console_rig", "landmark": "Horizon Vault — Superconductor Probability & Punch-Tape Console", "pos": Vector3(8.0, 0.0, -6.0), "yaw": PI, "use_terrain_y": true},
	],
	"amber-seal": [
		{"station_id": "as_amber_seal_tally_vault_rig", "landmark": "Amber Seal Chancery — Multi-Party Bond Press & Paktong Escrow Vault", "pos": Vector3(0.0, 0.0, -12.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"screamers": [
		{"station_id": "scr_captive_pen_shaduf_cage_rig", "landmark": "Hexahedron Terrace — Captive-Pen Shaduf & Rebar Cage", "pos": Vector3(-16.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "scr_howl_culm_wind_organ_rig", "landmark": "Howl-Culm Ridge — Seven-Pipe Acoustic Bamboo Organ", "pos": Vector3(0.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "scr_millipede_ranch_feed_gate_rig", "landmark": "Brood Pen — Chitin Millipede Ranch Gate & Chute", "pos": Vector3(18.0, 0.0, 10.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "scr_watcher_bark_mask_bow_lathe_rig", "landmark": "Mask-Carver Shade — Watcher-Bark Bow-Lathe", "pos": Vector3(-20.0, 0.0, -14.0), "yaw": 0.40, "use_terrain_y": true},
		{"station_id": "scr_raider_barge_net_boom_rig", "landmark": "Kalor Creek Landing — Raider Barge Capture-Net Boom", "pos": Vector3(22.0, 0.0, -16.0), "yaw": PI, "use_terrain_y": true},
	],
	"bandits": [
		{"station_id": "bdt_dry_dock_toll_davit_rig", "landmark": "Dry-Fleet Defile — Hull-Spar Toll Davit", "pos": Vector3(-18.0, 0.0, 12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "bdt_ledger_bonfire_tally_press_rig", "landmark": "Debt-Burners' Court — Tally-Breaker Press & Brazier", "pos": Vector3(0.0, 0.0, -14.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "bdt_outlaw_hq_cage_winch_and_cache_rig", "landmark": "Outlaw Hold — Ransom Gibbet Winch & Plunder Cache", "pos": Vector3(18.0, 0.0, 10.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "bdt_glass_eater_naphtha_retort_rig", "landmark": "Badland Hollow — Naphtha Fire-Pot Retort", "pos": Vector3(-20.0, 0.0, -16.0), "yaw": 0.45, "use_terrain_y": true},
		{"station_id": "bdt_lookout_mirror_tripwire_rig", "landmark": "Crag Overwatch — Heliograph Mirror & Tripwire Bell", "pos": Vector3(22.0, 0.0, -18.0), "yaw": PI, "use_terrain_y": true},
	],
	"mercenaries": [
		{"station_id": "merc_bourse_contract_board_rig", "landmark": "Hiring Bourse — Charter Carousel & Muster Gong", "pos": Vector3(-14.0, 0.0, 10.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "merc_paymaster_talent_strongbox_rig", "landmark": "Paymaster Tent — Bullion Steelyard & Talent Coffer", "pos": Vector3(14.0, 0.0, 10.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "merc_company_forge_wain_rig", "landmark": "Baggage Park — Company Armourer Forge Wain", "pos": Vector3(-18.0, 0.0, -14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "merc_spin_rocket_battery_rig", "landmark": "Ordnance Redoubt — Six-Tube Spin-Rocket Battery", "pos": Vector3(18.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"iron-republic": [
		{"station_id": "rep_snou_bruk_pelton_dynamo_rig", "landmark": "Snou-Bruk Powerhouse — Pelton Turbine & Copper-Busbar Dynamo", "pos": Vector3(-24.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "rep_hydro_helve_trip_hammer_rig", "landmark": "Lower Millrace — Hydro Cam-Driven Helve Trip-Hammer", "pos": Vector3(-12.0, 0.0, 14.0), "yaw": 0.25, "use_terrain_y": true},
		{"station_id": "rep_roketstad_tube_boring_lathe_rig", "landmark": "Roketstad Arsenal — Spin-Rocket Casing Boring Lathe", "pos": Vector3(14.0, 0.0, 14.0), "yaw": -0.25, "use_terrain_y": true},
		{"station_id": "rep_urverkstad_lens_grinding_mill_rig", "landmark": "Urverkstad Optics Loft — Footfall Cyan-Glass Grinding Mill", "pos": Vector3(24.0, 0.0, -16.0), "yaw": -0.40, "use_terrain_y": true},
		{"station_id": "rep_urverkstad_master_escapement_rig", "landmark": "Urverkstad Guildhall — Master Deadbeat Escapement & Mercury Pendulum", "pos": Vector3(0.0, 0.0, -20.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "rep_kors_slussen_miter_lock_capstan_rig", "landmark": "Kors-Slussen Canal Head — Miter-Lock Capstan & Sluice", "pos": Vector3(-28.0, 0.0, 20.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "rep_lipp_quiet_copy_assay_bench_rig", "landmark": "Lipp Customs House — Quiet-Copy Assay & Embargo Die-Press", "pos": Vector3(6.0, 0.0, 22.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "rep_footfall_starport_cryo_winch_rig", "landmark": "Footfall Pentagon Rim — Salvagers' Brotherhood Cryo-Tank Winch", "pos": Vector3(30.0, 0.0, 18.0), "yaw": -0.45, "use_terrain_y": true},
	],
	"ruins-delve": [
		{"station_id": "dlv_historian_shaft_winch_rig", "landmark": "Breached Skylight Collar — Saffron Historian Shaft Winch", "pos": Vector3(0.0, 0.0, -16.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dlv_wreck_bilge_siphon_pump_rig", "landmark": "Flooded Sub-Deck — Twin-Cylinder Brass Bilge Siphon Pump", "pos": Vector3(-16.0, 0.0, 12.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "dlv_counterweight_shaft_cage_rig", "landmark": "AUX-7 Service Shaft — Guide-Rail Lift & Lead Counterweight", "pos": Vector3(18.0, 0.0, 12.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "dlv_ancient_cell_door_socket_rig", "landmark": "Bulkhead SEC-04 — RC-1 Power-Cell Receptacle & Override", "pos": Vector3(-18.0, 0.0, -14.0), "yaw": 0.40, "use_terrain_y": true},
		{"station_id": "dlv_expedition_camp_map_brazier_rig", "landmark": "Delver Base Camp — Ruin-Section Plotting Table & Brazier", "pos": Vector3(16.0, 0.0, -14.0), "yaw": PI, "use_terrain_y": true},
	],
	"pilgrimage": [
		{"station_id": "pil_tiered_votive_lamp_rack_rig", "landmark": "Sanctuary Forecourt — Three-Tiered Butter-Lamp Rack", "pos": Vector3(-14.0, 0.0, -12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "pil_passport_stamp_kiosk_rig", "landmark": "Pilgrim Gate — Safe-Conduct Passport Stamping Kiosk", "pos": Vector3(14.0, 0.0, -12.0), "yaw": -0.25, "use_terrain_y": true},
		{"station_id": "pil_reliquary_procession_litter_rig", "landmark": "Processional Way — Gilded Four-Pole Reliquary Litter", "pos": Vector3(-16.0, 0.0, 14.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "pil_ys_amphitriton_truce_altar_rig", "landmark": "Amphitriton Quay — Giant-Tridacna Nacre Truce Altar", "pos": Vector3(16.0, 0.0, 14.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "dip_audience_petition_throne_dais_rig", "landmark": "Legation Hall — Audience Dais & Protocol Gong", "pos": Vector3(0.0, 0.0, -22.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "dip_chancery_seal_press_brazier_rig", "landmark": "Chancery Vault — Bull-Matrix Seal Press & Wax Brazier", "pos": Vector3(-24.0, 0.0, 0.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "dip_witnessed_treaty_table_rig", "landmark": "Parley Pavilion — Witnessed Three-Party Treaty Table", "pos": Vector3(24.0, 0.0, 0.0), "yaw": -0.50, "use_terrain_y": true},
		{"station_id": "dip_embassy_protecting_power_mast_rig", "landmark": "Embassy Gate — Protecting-Power Flagstaff & Sanctuary Bell", "pos": Vector3(0.0, 0.0, 22.0), "yaw": PI, "use_terrain_y": true},
	],
	"war-camps": [
		{"station_id": "war_principia_command_map_table_rig", "landmark": "Principia Tent — Relief Theater Command Map & Alidade", "pos": Vector3(0.0, 0.0, -12.0), "yaw": 0.0, "use_terrain_y": true},
		{"station_id": "war_legion_cornu_muster_post_rig", "landmark": "Via Principalis — Brazen Cornu Rack & Watch-Bell Post", "pos": Vector3(12.0, 0.0, -12.0), "yaw": -0.25, "use_terrain_y": true},
		{"station_id": "war_camp_kazan_field_kitchen_rig", "landmark": "Contubernium Mess — Regimental Copper Kazan Kitchen", "pos": Vector3(-16.0, 0.0, 10.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "war_chirurgeon_triage_tent_table_rig", "landmark": "Valetudinarium Tent — Chirurgeon Operating Table & Sterilizer", "pos": Vector3(16.0, 0.0, 10.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "war_camp_mobile_forge_wain_rig", "landmark": "Fabrica Park — Farrier & Armourer Mobile Forge Wain", "pos": Vector3(-20.0, 0.0, -18.0), "yaw": 0.40, "use_terrain_y": true},
		{"station_id": "war_siege_ballista_windlass_rig", "landmark": "Vallum Redoubt — Torsion Siege Ballista & Windlass", "pos": Vector3(20.0, 0.0, -18.0), "yaw": 0.0, "use_terrain_y": true},
	],
	"iziz": [
		{"station_id": "iziz_forgemaster_mech_gantry_winch_rig", "landmark": "Forgemaster's Yard — Walker-Bay Gantry", "pos": Vector3(-22.0, 0.0, 14.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "iziz_watch_hq_warrant_dispatch_press_rig", "landmark": "Watch Headquarters — Warrant & Dispatch Press", "pos": Vector3(18.0, 0.0, -16.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "iziz_palace_signal_heliograph_rig", "landmark": "Governor's Lantern-Dome Signal Deck", "pos": Vector3(0.0, 0.0, -16.0), "yaw": 0.00, "use_terrain_y": true},
	],
	"marr": [
		{"station_id": "marr_navigators_greta_charta_orrery_rig", "landmark": "Navigators' Hall — Greta-Charta Orrery", "pos": Vector3(0.0, 0.0, -20.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "marr_xedaz_smuggler_watergate_portcullis_rig", "landmark": "Xedaz Canal Mouth — Smugglers' Watergate", "pos": Vector3(-24.0, 0.0, 18.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "marr_bodega_copper_rrom_alembic_mill_rig", "landmark": "Copper Bodega — Rrom Alembic & Cane Mill", "pos": Vector3(22.0, 0.0, 14.0), "yaw": -0.40, "use_terrain_y": true},
	],
	"pylon": [
		{"station_id": "pyl_monolith_breakers_shear_derrick_rig", "landmark": "Monolith Breakers' Yard — Shear-Leg Derrick", "pos": Vector3(0.0, 0.0, -18.0), "yaw": 0.00, "use_terrain_y": true},
	],
	"talia": [
		{"station_id": "tal_university_observatory_dome_refractor_rig", "landmark": "University Hill — Observatory Dome", "pos": Vector3(-16.0, 0.0, -20.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "tal_east_gate_caravan_weighbridge_rig", "landmark": "East Gate — Caravan Weighbridge", "pos": Vector3(24.0, 0.0, 12.0), "yaw": PI, "use_terrain_y": true},
	],
	"shell": [
		{"station_id": "shell_goto_sulfur_convoy_coaling_crane_rig", "landmark": "Goto Steampits — Sulfur Convoy Coaling Crane", "pos": Vector3(14.0, 0.0, -16.0), "yaw": -0.30, "use_terrain_y": true},
	],
	"hykkousoi": [
		{"station_id": "hyk_ys_pearl_nacre_grading_cradle_rig", "landmark": "Ys Pearl Market — Nacre Grading Cradle", "pos": Vector3(-18.0, 0.0, -14.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "hyk_ys_gill_mist_aerator_bath_rig", "landmark": "Ys Agora — Gill-Mist Aerator Bath", "pos": Vector3(0.0, 0.0, -22.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "hyk_ys_amphitriton_kleroterion_allotment_rig", "landmark": "Amphitriton Tide-Court — Kleroterion", "pos": Vector3(18.0, 0.0, -14.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "hyk_ys_drowned_genelab_lens_reader_rig", "landmark": "Drowned Lab Quay — Lens Reader", "pos": Vector3(-24.0, 0.0, 6.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "hyk_kallipolis_murex_aril_dyeworks_rig", "landmark": "Kallipolis Dyers' Row — Murex Vats", "pos": Vector3(24.0, 0.0, 6.0), "yaw": -0.50, "use_terrain_y": true},
		{"station_id": "hyk_tethis_arcology_rib_shear_forge_rig", "landmark": "Tethis Rib-Yard — Shear Forge", "pos": Vector3(-20.0, 0.0, 20.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "hyk_trigon_karst_orchid_cliff_winch_rig", "landmark": "Trigon Karst Edge — Orchid Cliff Winch", "pos": Vector3(20.0, 0.0, 20.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "hyk_pontus_fumarole_sulfur_condenser_rig", "landmark": "Pontus Strait — Fumarole Condenser", "pos": Vector3(0.0, 0.0, 26.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "hyk_nephtos_trireme_ram_slipway_capstan_rig", "landmark": "Nephtos Slip — Trireme Capstan", "pos": Vector3(-30.0, 0.0, -4.0), "yaw": 0.60, "use_terrain_y": true},
	],
	"scyvoi": [
		{"station_id": "scv_baelu_windtower_karez_cistern_rig", "landmark": "Baelu Oasis — Windtower Karez Cistern", "pos": Vector3(0.0, 0.0, -20.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "scv_borunsa_salamander_breaking_post_rig", "landmark": "Borunsa Kraal — Salamander Breaking Post", "pos": Vector3(-22.0, 0.0, -8.0), "yaw": 0.40, "use_terrain_y": true},
		{"station_id": "scv_kuren_felt_fulling_yurt_press_rig", "landmark": "Kuren Ring — Felt-Fulling Press", "pos": Vector3(22.0, 0.0, -8.0), "yaw": -0.40, "use_terrain_y": true},
		{"station_id": "scv_steppe_vertical_kilim_loom_rig", "landmark": "Kuren Ring — Vertical Kilim Loom", "pos": Vector3(-16.0, 0.0, 16.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "scv_fort_ebon_scrap_bloomery_bellows_rig", "landmark": "Fort Ebon Ruin — Scrap Bloomery", "pos": Vector3(16.0, 0.0, 16.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "scv_chariot_wheel_steam_bending_jig_rig", "landmark": "Chariot Park — Steam-Bending Jig", "pos": Vector3(0.0, 0.0, 24.0), "yaw": PI, "use_terrain_y": true},
		{"station_id": "scv_kiln_fire_watch_horn_brazier_rig", "landmark": "Kiln Ridge — Fire-Watch Horn & Brazier", "pos": Vector3(28.0, 0.0, 4.0), "yaw": -0.60, "use_terrain_y": true},
	],
	"talovolci": [
		{"station_id": "tlv_clivobredos_lungskin_rope_twister_rig", "landmark": "Clivobredos Ropewalk — Lung-Skin Twister", "pos": Vector3(-20.0, 0.0, -16.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "tlv_spirladunon_ship_timber_pit_saw_rig", "landmark": "Spirladunon Yard — Ship-Timber Pit Saw", "pos": Vector3(20.0, 0.0, -16.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "tlv_godstep_tin_copper_bronze_tilt_rig", "landmark": "Godstep Foundry — Bronze Tilting Crucible", "pos": Vector3(-20.0, 0.0, 16.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "tlv_high_king_spiral_moot_carnyx_altar_rig", "landmark": "High King's Moot — Spiral Stone & Carnyx", "pos": Vector3(20.0, 0.0, 16.0), "yaw": -0.35, "use_terrain_y": true},
	],
	"vrivolci": [
		{"station_id": "vrv_rilleforge_chainbreaker_anvil_helve_rig", "landmark": "Rilleforge — Chainbreaker Helve Hammer", "pos": Vector3(-20.0, 0.0, -16.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "vrv_tallwalls_nitre_saltpeter_leach_vat_rig", "landmark": "Tallwalls Caves — Nitre Leach Vats", "pos": Vector3(20.0, 0.0, -16.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "vrv_gatestep_boulder_deadfall_release_rig", "landmark": "Gatestep Defile — Boulder Deadfall", "pos": Vector3(-20.0, 0.0, 16.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "vrv_cloudstep_madder_weld_fulling_trough_rig", "landmark": "Cloudstep — Madder & Weld Fulling Trough", "pos": Vector3(20.0, 0.0, 16.0), "yaw": -0.35, "use_terrain_y": true},
	],
	"laitwal": [
		{"station_id": "lw_cullet_glassblowing_gloryhole_rig", "landmark": "Cullet Row — Glassblowing Glory-Hole", "pos": Vector3(-20.0, 0.0, -14.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "lw_potch_moonglass_wet_gangsaw_rig", "landmark": "Potch Yard — Moonglass Gang-Saw", "pos": Vector3(20.0, 0.0, -14.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "lw_crystal_opal_lens_lapidary_rig", "landmark": "Lens Street — Opal Lapidary", "pos": Vector3(-24.0, 0.0, 6.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "lw_seeing_mirror_silvering_tilt_rig", "landmark": "Mirror House — Silvering Tilt Table", "pos": Vector3(24.0, 0.0, 6.0), "yaw": -0.50, "use_terrain_y": true},
		{"station_id": "lw_stair_foot_fifth_assay_balance_rig", "landmark": "Stair Foot — Fifth Assay Balance", "pos": Vector3(0.0, 0.0, -22.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "lw_ledge_spicule_click_wheel_row_rig", "landmark": "Ledge Shrine — Spicule Click-Wheel Row", "pos": Vector3(0.0, 0.0, 22.0), "yaw": PI, "use_terrain_y": true},
	],
	"warden": [
		{"station_id": "wdn_cliff_counterweight_basket_derrick_rig", "landmark": "Bench Lip — Counterweight Basket Derrick", "pos": Vector3(0.0, 0.0, -20.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "wdn_octagon_mist_tea_rolling_roaster_rig", "landmark": "Octagon Terraces — Mist-Tea Roaster", "pos": Vector3(-20.0, 0.0, 12.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "wdn_wallhemp_cliff_rope_laying_jack_rig", "landmark": "Ropewalk Ledge — Wallhemp Rope Jack", "pos": Vector3(20.0, 0.0, 12.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "wdn_draco_watch_raid_gong_brazier_rig", "landmark": "Draco Wall Watch — Raid Gong & Brazier", "pos": Vector3(0.0, 0.0, 22.0), "yaw": PI, "use_terrain_y": true},
	],
	"kraghoul": [
		{"station_id": "krg_melinbru_melon_mash_press_vat_rig", "landmark": "Sunstep Brewhouse — Melinbru Press Vat", "pos": Vector3(-18.0, 0.0, -14.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "krg_giant_refugee_scrap_bellows_forge_rig", "landmark": "Refugee Quarter — Giant Scrap Forge", "pos": Vector3(18.0, 0.0, -14.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "krg_notch_gate_tusk_portcullis_winch_rig", "landmark": "The Notch — Tusk Portcullis Winch", "pos": Vector3(0.0, 0.0, 20.0), "yaw": PI, "use_terrain_y": true},
	],
	"anomaly": [
		{"station_id": "ext_ophanim_celestial_armillary_shrine_rig", "landmark": "Ophanim Rise — Celestial Armillary", "pos": Vector3(-20.0, 0.0, -18.0), "yaw": 0.30, "use_terrain_y": true},
		{"station_id": "ext_noh_porcelain_seven_mask_chorus_altar_rig", "landmark": "Mask Terrace — Seven-Mask Chorus Altar", "pos": Vector3(20.0, 0.0, -18.0), "yaw": -0.30, "use_terrain_y": true},
		{"station_id": "ext_ley_chord_tuning_fork_resonator_rig", "landmark": "Ley Crossing — Tuning-Fork Resonator", "pos": Vector3(-26.0, 0.0, 2.0), "yaw": 0.50, "use_terrain_y": true},
		{"station_id": "ext_phase_anchor_tesseract_pylon_rig", "landmark": "Phase Anchor Field — Tesseract Pylon", "pos": Vector3(26.0, 0.0, 2.0), "yaw": -0.50, "use_terrain_y": true},
		{"station_id": "anom_dorado_portal_iris_lock_gantry_rig", "landmark": "Dorado Portal — Iris-Lock Gantry", "pos": Vector3(0.0, 0.0, -26.0), "yaw": 0.00, "use_terrain_y": true},
		{"station_id": "anom_stilled_ground_chrono_obelisk_rig", "landmark": "Stilled Ground Edge — Chrono-Obelisk", "pos": Vector3(-18.0, 0.0, 20.0), "yaw": 0.35, "use_terrain_y": true},
		{"station_id": "anom_babel_house_non_euclidean_door_rig", "landmark": "Babel House — Non-Euclidean Door", "pos": Vector3(18.0, 0.0, 20.0), "yaw": -0.35, "use_terrain_y": true},
		{"station_id": "anom_lake_that_falls_inverse_siphon_rig", "landmark": "Lake That Falls — Inverse Siphon", "pos": Vector3(0.0, 0.0, 28.0), "yaw": PI, "use_terrain_y": true},
	],
}

const WORLD_KEY_ALIASES: Dictionary = {
	"oidong": "oidong-highrift",
	"world-oidong-highrift": "oidong-highrift",
	"world-longsong": "longsong",
	"sq80bzd7ep": "longsong",
	"sq80bzd7ep-monastery": "longsong",
	"catch_bowl": "catch-bowl",
	"dasri": "catch-bowl",
	"twins": "catch-bowl",
	"sedesert": "catch-bowl",
	"sedesert-falls": "catch-bowl",
	"sedesert-wind": "catch-bowl",
	"stalker_range": "stalker-range",
	"pinnacle": "stalker-range",
	"cut": "dilihan",
	"nhighlands": "ardent",
	"rift": "lizardmen",
	"reedlake": "lizardmen",
	"fellgang": "fellgangs",
	"labyrinth": "fellgangs",
	"blakhed": "fellgangs",
	"tiguantin": "guari",
	"ehighlands": "guari",
	"rmwelk4p0dng5": "guari",
	"hill_talei": "hill-talei",
	"ausari": "hill-talei",
	"airuna": "hill-talei",
	"world-yuni": "yuni",
	"verge": "yuni",
	"siphon": "yuni",
	"geomancers": "locus",
	"geomancer": "locus",
	"mungo": "locus",
	"compasshills": "compass-hills",
	"compass_hills": "compass-hills",
	"east-abyss": "tabisti",
	"east_abyss": "tabisti",
	"ibisen": "tabisti",
	"coyote-outlands": "coyote",
	"coyote_outlands": "coyote",
	"coyote_men": "coyote",
	"outlands": "coyote",
	"outland-gate": "coyote",
	"beast_riders": "beast-riders",
	"mavs-refuge": "beast-riders",
	"girder": "beast-riders",
	"painted_men": "painted-men",
	"payntja": "painted-men",
	"korona_tribes": "korona",
	"silkhead": "korona",
	"hoar-table": "korona",
	"ashnomad": "ash-nomads",
	"ash_nomads": "ash-nomads",
	"andaru": "ash-nomads",
	"throne-kipuka": "throne",
	"throne_kipuka": "throne",
	"kipuka": "throne",
	"godthrone": "throne",
	"dzagh_vardzi": "dzagh-vardzi",
	"vardzieti": "dzagh-vardzi",
	"crookwash": "dzagh-vardzi",
	"kuruneva": "kulanewa",
	"karum": "kulanewa",
	"ikki-linna": "kulanewa",
	"suudme": "kulanewa",
	"world-voth": "voth",
	"voth-palace": "voth",
	"nazar": "voth",
	"azoth": "voth",
	"zeydanin": "almua",
	"vinvolk": "drum",
	"the-drum": "drum",
	"sw-drum": "drum",
	"rinkvolk": "torus",
	"the-torus": "torus",
	"sw-torus": "torus",
	"eternian": "eternia",
	"eternal-state": "eternia",
	"anker": "eternia",
	"tone": "lux",
	"farport": "farside",
	"mirabilis": "hayrant",
	"sheritu": "hayrant",
	"battered_port": "battered-port",
	"battered_isle": "battered-port",
	"battered-isle": "battered-port",
	"wheel": "the-wheel",
	"yusar": "the-wheel",
	"carcosa": "the-wheel",
	"deep_ward": "deep-ward",
	"sdeepward1": "deep-ward",
	"qdip-cwad": "deep-ward",
	"drownlands": "deep-ward",
	"prou-torre": "deep-ward",
	"fleetborn_cove": "fleetborn-cove",
	"sfleetborn1": "fleetborn-cove",
	"fleet-born": "fleetborn-cove",
	"fleet_born": "fleetborn-cove",
	"cflit-qbon": "fleetborn-cove",
	"arcoforte": "fleetborn-cove",
	"shore-kin": "fleetborn-cove",
	"shore_kin": "fleetborn-cove",
	"copper-tarn": "fleetborn-cove",
	"dhelv": "zeijani",
	"world-dhelv": "zeijani",
	"rheolith": "zeijani",
	"zeijan": "zeijani",
	"islander": "islanders",
	"kautoa": "islanders",
	"sikau": "islanders",
	"hikau": "islanders",
	"valapo": "islanders",
	"ringisles": "islanders",
	"needle": "seers",
	"visionary-order": "seers",
	"amber_seal": "amber-seal",
	"amberseal": "amber-seal",
	"court-of-the-amber-seal": "amber-seal",
	"ring-sea-islanders": "islanders",
	"port-mira": "hookfleet",
	"port_mira": "hookfleet",
	"mira": "hookfleet",
	"hook": "hookfleet",
	"noahs_regret": "noahs-regret",
	"pirates": "noahs-regret",
	"pirate": "noahs-regret",
	"corsair": "noahs-regret",
	"corsairs": "noahs-regret",
	"boiling-bay": "noahs-regret",
	"boiling_bay": "noahs-regret",
	"screamer": "screamers",
	"hexahedron": "screamers",
	"fort-kalor": "screamers",
	"bandit": "bandits",
	"outlaws": "bandits",
	"mercenary": "mercenaries",
	"free-company": "mercenaries",
	"iron_republic": "iron-republic",
	"republican": "iron-republic",
	"roketstad": "iron-republic",
	"urverkstad": "iron-republic",
	"footfall": "iron-republic",
	"highlands": "iron-republic",
	"ruins": "ruins-delve",
	"delve": "ruins-delve",
	"ancientsvalley": "ruins-delve",
	"pilgrim": "pilgrimage",
	"diplomacy": "pilgrimage",
	"embassy": "pilgrimage",
	"legation": "pilgrimage",
	"warcamp": "war-camps",
	"war_camps": "war-camps",
	"castra": "war-camps",
	"izani": "iziz",
	"world-iziz": "iziz",
	"castra-forge": "iziz",
	"cistal": "marr",
	"xedaz": "marr",
	"monolith": "pylon",
	"goto": "shell",
	"steampits": "shell",
	"world-ys": "hykkousoi",
	"ys-amphitriton": "hykkousoi",
	"amphitriton": "hykkousoi",
	"kallipolis": "hykkousoi",
	"tethis": "hykkousoi",
	"trigon": "hykkousoi",
	"pontus": "hykkousoi",
	"nephtos": "hykkousoi",
	"borunsa": "scyvoi",
	"baelu": "scyvoi",
	"kuren": "scyvoi",
	"fort-ebon": "scyvoi",
	"fort_ebon": "scyvoi",
	"clivobredos": "talovolci",
	"spirladunon": "talovolci",
	"godstep": "talovolci",
	"free_giants": "vrivolci",
	"free-giants": "vrivolci",
	"rilleforge": "vrivolci",
	"tallwalls": "vrivolci",
	"gatestep": "vrivolci",
	"cloudstep": "vrivolci",
	"glazier": "laitwal",
	"glaziers": "laitwal",
	"lightwall": "laitwal",
	"opal-valley": "laitwal",
	"opal_valley": "laitwal",
	"south-rim": "warden",
	"south_rim": "warden",
	"southrim": "warden",
	"draco-wall": "warden",
	"sunstep": "kraghoul",
	"melinbru": "kraghoul",
	"notch-gate": "kraghoul",
	"extraplanar": "anomaly",
	"anomalies": "anomaly",
	"dorado": "anomaly",
	"babel-house": "anomaly",
	"stilled-ground": "anomaly",
	"lake-that-falls": "anomaly",
	"ley-line": "anomaly",
	"ley_line": "anomaly",
}

## Seconds the travel takes to grow from nothing to full when work starts, and to die down when it stops.
const AMP_EASE_S := 1.0
const SPIN_X_RATE := 1.85        # rad/s of a "spin_x" wheel that turns on its own

## Parts that do not run on their own clock but follow another part of the machine: [follower, lead, radius].
##   radius > 0    a drum, sheave or crank the lead's rope winds on: it turns by the lead's travel over that radius, both ways. The
##                 radius is the barrel's or the groove's (metres, measured on the GLB), not the flange's or the handle's.
##   COUNTER       a counterweight: it goes as far as its lead, the other way
## A lead stands above its own followers in the list. A new hoist, winch or portcullis gets its row here;
## tests/hero_station_motion_test.gd fails on a drum that shares a station with a load and has none.
const COUNTER := 0.0

## Loads that go down a real shaft: from their rest place at the top, `depth` metres straight down at `speed` (m/s, reached over
## `ease` seconds), `bottom` seconds there while they are filled, up again, and `top` seconds landed. `rope` is the node of the fall,
## its origin at the sheave; it is paid out to the load's eye, `eye` metres over the load's own origin. How busy the station is does not scale it:
## an idle station runs it slowly. The whim: one round of the yak at 1 m/s on its 3.7 m sweep turns the 1.52 m drum once.
const LONG_HOISTS: Dictionary = {
	"xau_horse_whim_hoist": {"load": "Pivot_Kibble", "rope": "Rope_Kibble", "eye": 1.05, "depth": TAU * 1.52, "speed": 0.411, "ease": 2.0, "top": 7.0, "bottom": 5.0},
}
const MOTION_LINKS: Dictionary = {
	"battered_port_tsunami_cliff_hoist_rig": [["Pivot_SheavePulley", "Pivot_BucketRope", 0.32]],
	"bdt_bw_thing_ring_court_rig": [["Pivot_BallastWindlassDrum", "Pivot_BallastCounterweightBlock", 0.18]],
	"bdt_sth_sluice_wheel_court_rig": [["Pivot_SluiceWindlassCrank", "Pivot_SluiceHeadgate", 0.07]],
	"catch_bab_al_hawa_shaft_winch": [["Pivot_CableDrum", "Pivot_DiverCage", 0.24], ["Pivot_SheavePulley", "Pivot_DiverCage", 0.30]],
	"dlv_counterweight_shaft_cage_rig": [["Pivot_CounterweightBlock", "Pivot_DiverCage", COUNTER], ["Pivot_SheavePulley", "Pivot_DiverCage", 0.24]],
	"dlv_historian_shaft_winch_rig": [["Pivot_MainDrum", "Pivot_DiverCage", 0.18]],
	"drum_cauldron_arena_portcullis_rig": [["Pivot_WindlassCrank", "Pivot_BasaltSlab", 0.08]],
	"drum_sky_gate_cable_hoist_rig": [["Pivot_SheavePulley", "Pivot_BosunChair", 0.56]],
	"dv_chasm_wind_pipe_organ_rig": [["Pivot_WindlassCrank", "Pivot_BosunChair", 0.07], ["Pivot_SheavePulley", "Pivot_BosunChair", 0.18]],
	"eternian_canal_miter_lock_winch_rig": [["Pivot_WindlassCrank", "Pivot_CounterweightBlock", 0.10]],
	"fb_moonpool_nephrite_dive_winch_rig": [["Pivot_SheavePulley", "Pivot_PlatenBlock", 0.32]],
	"hyk_trigon_karst_orchid_cliff_winch_rig": [["Pivot_Flywheel", "Pivot_BucketRope", 0.18], ["Pivot_SheavePulley", "Pivot_BucketRope", 0.20]],
	"iziz_forgemaster_mech_gantry_winch_rig": [["Pivot_WinchDrum", "Pivot_PullRope", 0.22]],
	# its DrawbarSweep is the jib, and the bucket hangs under its tip: it gives a few degrees as the load comes on, no more
	"kl_karum_kiyomizu_wharf_crane_rig": [["Pivot_MainDrum", "Pivot_BucketRope", 0.11], ["Pivot_DrawbarSweep", "Pivot_BucketRope", 2.8]],
	"krg_notch_gate_tusk_portcullis_winch_rig": [["Pivot_CableDrum", "Pivot_CounterweightBlock", 0.15]],
	"marr_xedaz_smuggler_watergate_portcullis_rig": [["Pivot_WindlassCrank", "Pivot_CounterweightBlock", 0.06]],
	"rep_footfall_starport_cryo_winch_rig": [["Pivot_MainDrum", "Pivot_DiverCage", 0.24]],
	"siphon_arete_rim_windlass": [["Pivot_MainDrum", "Pivot_RoperBosunChair", 0.17]],
	"twins_red_cistern_portcullis_rig": [["Pivot_CounterweightBlock", "Pivot_BasaltSlab", COUNTER]],
	"valapo_twin_bellows_iron_hearth_rig": [["Pivot_CounterweightBlock", "Pivot_BucketRope", COUNTER]],
	"wdn_cliff_counterweight_basket_derrick_rig": [["Pivot_CounterweightBlock", "Pivot_BucketRope", COUNTER], ["Pivot_SheavePulley", "Pivot_BucketRope", 0.18]],
	"xau_gilders_roof_scaffold": [["Pivot_HoistPulley", "Pivot_Hoist", 0.10]],
	"xau_horse_whim_hoist": [["Pivot_WhimDrum", "Pivot_Kibble", 1.52], ["Pivot_HeadSheave", "Pivot_Kibble", 0.58]],
	"zeijani_rolling_tuff_gate_counterweight_rig": [["Pivot_CounterweightBlock", "Pivot_CounterweightSlide", COUNTER], ["Pivot_SheavePulley", "Pivot_CounterweightBlock", 0.22]],
}

## Endless chains: the chain climbs for as long as its wheel turns, stepping back one pitch at a time where the next ball stands in
## the last one's place. chain -> [wheel, radius the chain rides at, pitch] (metres).
const ENDLESS_CHAINS: Dictionary = {
	"xau_rag_and_chain_pump": {"Pivot_Chain": ["Pivot_CrankWheel", 0.44, 0.15]},
}

const _GlbTexShare := preload("res://krator/glb_tex_share.gd")
static var _proto_cache: Dictionary = {}   # glb_path -> Node3D (with colliders already converted & loop modes set)
static var _wav_cache: Dictionary = {}     # audio_kind -> AudioStreamWAV

var station_id: String = ""
var spec: Dictionary = {}
var occupied: bool = false
var active_pulse_rem: float = 0.0
var clock_sec: float = 0.0
var interaction_radius: float = 3.5

var title: String = ""
var prompt: String = ""
var lore: String = ""
var npc_clip: String = "crank_windlass"
var npc_prop: String = ""
var operator_offset: Vector3 = Vector3(0.0, 0.0, 1.25)
var operator_yaw: float = PI

var _anim_player: AnimationPlayer = null
var _idle_clip: String = ""
var _active_clip: String = ""
var _playing_active: bool = false
var _pivots: Array = []          # [{node, base_pos, base_rot, mode, idx}]
var _links: Array = []           # [{node, lead, base_*, r, axis, sgn}] parts that follow another part (MOTION_LINKS)
var _amp: float = -1.0           # how far the pivots travel, 0..1, eased between idling and working; below 0 before the first step
var _stamp_step: float = PI * 0.5   # phase between stamps on one cam shaft (set when the pivots bind)
var _lights: Array = []          # [{light, base_energy}]
var _water_mats: Array = []      # [StandardMaterial3D] duplicated per-instance for downstream UV flow
var _audio_player: AudioStreamPlayer3D = null
var _collider_count: int = 0


static func resolve_station_id(id_or_path: String) -> String:
	var clean := id_or_path.strip_edges()
	if STATION_SPECS.has(clean):
		return clean
	var stem := clean.get_file().get_basename()
	if STATION_SPECS.has(stem):
		return stem
	for k_v: Variant in STATION_SPECS.keys():
		var k := str(k_v)
		if str((STATION_SPECS[k] as Dictionary).get("glb_path", "")) == clean:
			return k
	return clean


static func make(p_station_id: String, xform: Transform3D = Transform3D.IDENTITY) -> Node3D:
	var rig := new()
	rig.transform = xform
	rig.setup(p_station_id)
	return rig


static func clear_cache() -> void:
	for k_v: Variant in _proto_cache.keys():
		var n: Variant = _proto_cache[k_v]
		if n is Node and is_instance_valid(n):
			(n as Node).free()
	_proto_cache.clear()
	_wav_cache.clear()


func setup(p_station_id: String) -> bool:
	station_id = resolve_station_id(p_station_id)
	if not STATION_SPECS.has(station_id):
		push_warning("KratorHeroStationRig: unknown station_id '%s'" % p_station_id)
		return false
	spec = (STATION_SPECS[station_id] as Dictionary).duplicate(true)
	name = "Station_" + station_id
	title = str(spec.get("title", station_id))
	prompt = str(spec.get("prompt", "Operate Station"))
	lore = str(spec.get("lore", ""))
	npc_clip = str(spec.get("npc_clip", "crank_windlass"))
	npc_prop = str(spec.get("npc_prop", ""))
	operator_offset = spec.get("operator_offset", Vector3(0.0, 0.0, 1.25)) as Vector3
	operator_yaw = float(spec.get("operator_yaw", PI))

	for ch: Node in get_children():
		remove_child(ch)
		ch.free()
	_pivots.clear()
	_lights.clear()
	_water_mats.clear()
	_anim_player = null
	_idle_clip = ""
	_active_clip = ""
	_playing_active = false
	_collider_count = 0

	var piece_rec := {
		"id": station_id,
		"name": title,
		"key": station_id,
		"family": "Hero Station Rig",
		"culture": str(spec.get("culture", "")),
	}
	set_meta("krator_piece_record", piece_rec)
	set_meta("krator_station_rig", self)

	var glb_path := str(spec.get("glb_path", ""))
	var inst := _instantiate_cached_glb(glb_path)
	if inst == null:
		return false
	inst.name = "ModelRoot"
	add_child(inst)

	# Ensure any remaining or freshly cloned collider meshes are converted and tagged with live `self` metadata
	_convert_colliders_and_tag(inst, piece_rec)
	_upgrade_emissive_sockets(inst)
	_bind_flowing_water_materials(inst)
	_bind_animation_or_pivots(inst)
	_add_steam(inst)
	_setup_audio_player(str(spec.get("audio_kind", "winch")))
	return true


static func _instantiate_cached_glb(glb_path: String) -> Node3D:
	if glb_path == "" or not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return null
	if not _proto_cache.has(glb_path) or not is_instance_valid(_proto_cache[glb_path]):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		var abs_p := ProjectSettings.globalize_path(glb_path)
		var tex_h := _GlbTexShare.image_hashes(abs_p)
		preload("res://krator/glb_mips.gd").want(state)
		if doc.append_from_file(abs_p, state) != OK:
			return null
		_GlbTexShare.share(state, tex_h)   # the stations embed the same library textures: one copy each, not one a GLB
		var proto := doc.generate_scene(state) as Node3D
		if proto == null:
			return null
		_preconvert_proto_colliders(proto)
		_configure_proto_anim_loops(proto)
		_proto_cache[glb_path] = proto
	var cached := _proto_cache[glb_path] as Node3D
	return cached.duplicate() as Node3D


static func _accum_local_transform(ancestor: Node3D, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _is_collider_node_name(nm: String) -> bool:
	var low := nm.to_lower()
	return low.ends_with("-convcolonly") or low.contains("collider")


static func _preconvert_proto_colliders(proto: Node3D) -> void:
	var to_convert: Array[MeshInstance3D] = []
	if proto is MeshInstance3D and _is_collider_node_name(proto.name):
		to_convert.append(proto as MeshInstance3D)
	for n: Node in proto.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and _is_collider_node_name(mi.name):
			to_convert.append(mi)
	var idx := 0
	for mi: MeshInstance3D in to_convert:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var shape := mi.mesh.create_convex_shape()
			if shape != null:
				var sb := StaticBody3D.new()
				sb.name = "StationCollider_%d" % idx
				sb.transform = _accum_local_transform(proto, mi)
				var cs := CollisionShape3D.new()
				cs.name = "Shape"
				cs.shape = shape
				sb.add_child(cs)
				proto.add_child(sb)
				idx += 1
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()


static func _pick_idle_and_active_clips(names: PackedStringArray) -> Dictionary:
	if names.is_empty():
		return {"idle": "", "active": ""}
	var idle_c := ""
	# Priority 1: explicit resting state tokens (handles pairs where active clip also ends with `_loop`)
	var pri_tokens := ["idle", "settle", "drop_lock", "seal_hidden", "lower_ladder", "standby", "wind_sway"]
	for nm: String in names:
		var low := nm.to_lower()
		for tok: String in pri_tokens:
			if low.contains(tok):
				idle_c = nm
				break
		if idle_c != "":
			break
	# Priority 2: any `_loop` / `loop` clip
	if idle_c == "":
		for nm: String in names:
			if nm.to_lower().contains("loop"):
				idle_c = nm
				break
	# Fallback: index 0
	if idle_c == "":
		idle_c = names[0]

	var active_c := ""
	for nm: String in names:
		if nm != idle_c:
			active_c = nm
			break
	if active_c == "":
		active_c = idle_c
	return {"idle": idle_c, "active": active_c}


static func _configure_proto_anim_loops(proto: Node3D) -> void:
	var ap := proto.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		for n: Node in proto.find_children("*", "AnimationPlayer", true, false):
			ap = n as AnimationPlayer
			break
	if ap == null:
		return
	var names := ap.get_animation_list()
	var picked := _pick_idle_and_active_clips(names)
	var idle_nm := str(picked["idle"])
	var active_nm := str(picked["active"])
	if idle_nm != "" and ap.has_animation(idle_nm):
		var a_idle := ap.get_animation(idle_nm)
		if a_idle != null:
			a_idle.loop_mode = Animation.LOOP_LINEAR
	if active_nm != "" and active_nm != idle_nm and ap.has_animation(active_nm):
		var a_act := ap.get_animation(active_nm)
		if a_act != null:
			a_act.loop_mode = Animation.LOOP_LINEAR if active_nm.to_lower().ends_with("_loop") else Animation.LOOP_NONE


func _convert_colliders_and_tag(inst: Node3D, piece_rec: Dictionary) -> void:
	# Defensive sweep in case any collider MeshInstance3D survived or was nested dynamically
	var stray: Array[MeshInstance3D] = []
	for n: Node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and _is_collider_node_name(mi.name):
			stray.append(mi)
	for mi: MeshInstance3D in stray:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var shape := mi.mesh.create_convex_shape()
			if shape != null:
				var sb := StaticBody3D.new()
				sb.name = "StationCollider_Dyn"
				sb.transform = inst.transform * _accum_local_transform(inst, mi)
				var cs := CollisionShape3D.new()
				cs.shape = shape
				sb.add_child(cs)
				add_child(sb)
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()

	inst.set_meta("krator_piece_record", piece_rec)
	inst.set_meta("krator_station_rig", self)
	for n: Node in inst.find_children("*", "Node3D", true, false):
		n.set_meta("krator_piece_record", piece_rec)
		if n is StaticBody3D:
			n.set_meta("krator_station_rig", self)
			_collider_count += 1
	for ch: Node in get_children():
		if ch is StaticBody3D:
			ch.set_meta("krator_piece_record", piece_rec)
			ch.set_meta("krator_station_rig", self)
			_collider_count += 1


func _upgrade_emissive_sockets(inst: Node3D) -> void:
	for n: Node in inst.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		var nm := n3.name
		var low := nm.to_lower()
		if nm == "BeamOriginMarker":
			var sp := SpotLight3D.new()
			sp.name = "StationSearchlight"
			sp.light_color = Color(1.0, 0.90, 0.66)
			sp.light_energy = 2.4
			sp.spot_range = 16.0
			sp.spot_angle = 22.0
			sp.shadow_enabled = false
			n3.add_child(sp)
			_lights.append({"light": sp, "base_energy": 2.4})
		elif nm == "Socket_BlueFlame" or low.contains("blueflame"):
			var om := OmniLight3D.new()
			om.name = "StationBlueFlameLight"
			om.light_color = Color(0.30, 0.78, 1.0)
			om.light_energy = 1.65
			om.omni_range = 5.5
			om.shadow_enabled = false
			n3.add_child(om)
			_lights.append({"light": om, "base_energy": 1.65})
		elif nm == "Pivot_TealLightPane":
			var om_t := OmniLight3D.new()
			om_t.name = "StationTealOracleLight"
			om_t.light_color = Color(0.20, 0.94, 0.82)
			om_t.light_energy = 1.75
			om_t.omni_range = 6.5
			om_t.shadow_enabled = false
			n3.add_child(om_t)
			_lights.append({"light": om_t, "base_energy": 1.75})
		elif nm == "Pivot_GodLightLens":
			var om_g := OmniLight3D.new()
			om_g.name = "StationGodLight"
			om_g.light_color = Color(1.0, 0.85, 0.44)
			om_g.light_energy = 1.95
			om_g.omni_range = 7.5
			om_g.shadow_enabled = false
			n3.add_child(om_g)
			_lights.append({"light": om_g, "base_energy": 1.95})
		elif low.begins_with("socket_") and low.contains("cyan") and low.contains("glow"):
			var om_c := OmniLight3D.new()
			om_c.name = "StationCyanHaliteLight"
			om_c.light_color = Color(0.32, 0.92, 1.0)
			om_c.light_energy = 1.70
			om_c.omni_range = 6.5
			om_c.shadow_enabled = false
			n3.add_child(om_c)
			_lights.append({"light": om_c, "base_energy": 1.70})
		elif low.begins_with("socket_") and low.contains("uplight"):
			var om_u := OmniLight3D.new()
			om_u.name = "StationWarmUplight"
			om_u.light_color = Color(1.0, 0.84, 0.52)
			om_u.light_energy = 1.15
			om_u.omni_range = 5.5
			om_u.shadow_enabled = false
			n3.add_child(om_u)
			_lights.append({"light": om_u, "base_energy": 1.15})
		elif nm == "Socket_EmberGlow" or (low.begins_with("socket_") and (low.contains("glow") or low.contains("flame"))):
			var om_e := OmniLight3D.new()
			om_e.name = "StationEmberLight"
			om_e.light_color = Color(1.0, 0.54, 0.20)
			om_e.light_energy = 1.80
			om_e.omni_range = 6.0
			om_e.shadow_enabled = false
			n3.add_child(om_e)
			_lights.append({"light": om_e, "base_energy": 1.80})


func _bind_flowing_water_materials(inst: Node3D) -> void:
	for n: Node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s_idx: int in range(mi.mesh.get_surface_count()):
			var base_mat := mi.get_active_material(s_idx) as StandardMaterial3D
			if base_mat == null:
				continue
			var mname := base_mat.resource_name.to_lower()
			if mname.contains("water"):
				var dup := base_mat.duplicate() as StandardMaterial3D
				mi.set_surface_override_material(s_idx, dup)
				_water_mats.append(dup)


func _bind_animation_or_pivots(inst: Node3D) -> void:
	for n: Node in inst.find_children("*", "AnimationPlayer", true, false):
		var ap := n as AnimationPlayer
		if ap != null and ap.get_animation_list().size() > 0:
			_anim_player = ap
			break

	if _anim_player != null:
		var picked := _pick_idle_and_active_clips(_anim_player.get_animation_list())
		_idle_clip = str(picked["idle"])
		_active_clip = str(picked["active"])
		if _idle_clip != "":
			_anim_player.play(_idle_clip)
			_playing_active = false
		return

	# Family B (`anims == []`): discover all `Pivot_*` / `*Pivot` descendants
	var p_idx := 0
	for n: Node in inst.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == null:
			continue
		var nm := n3.name
		if nm.begins_with("Pivot_") or nm.ends_with("Pivot"):
			var mode := _classify_pivot_mode(nm, station_id)
			var stamp_i := p_idx
			if nm.begins_with("Pivot_Stamp_"):
				stamp_i = int(nm.trim_prefix("Pivot_Stamp_"))
			_pivots.append({
				"node": n3,
				"name": nm,
				"base_pos": n3.position,
				"base_rot": n3.rotation,
				"mode": mode,
				"idx": stamp_i,
			})
			p_idx += 1
	# stamps are spaced round the cam cycle by TAU / max(4, n): a four-stamp battery keeps its quarter phases, five drop out of phase
	var n_st := 0
	for pv_v: Variant in _pivots:
		if str((pv_v as Dictionary)["mode"]) == "cam_stamp":
			n_st += 1
	_stamp_step = TAU / maxf(4.0, float(n_st))
	_bind_motion_links()


func _bind_motion_links() -> void:
	_links.clear()
	var by_name: Dictionary = {}
	for pv_v: Variant in _pivots:
		by_name[str((pv_v as Dictionary)["name"])] = pv_v
	for row_v: Variant in (MOTION_LINKS.get(station_id, []) as Array):
		var row := row_v as Array
		if not by_name.has(row[0]) or not by_name.has(row[1]):
			push_error("MOTION_LINKS %s: no %s or %s" % [station_id, row[0], row[1]])
			continue
		var f := by_name[row[0]] as Dictionary
		var l := by_name[row[1]] as Dictionary
		var axis := str(f["mode"]).substr(5, 1)   # "spin_x" -> "x"
		# the rope runs over the drum's top toward its load, or hangs on that side: the load rising turns that side up with it
		var d := (l["base_pos"] as Vector3) - (f["base_pos"] as Vector3)
		var sgn := 1.0
		if (axis == "x" and d.z > 0.0) or (axis == "z" and d.x < 0.0):
			sgn = -1.0
		_links.append({"node": f["node"], "base_pos": f["base_pos"], "base_rot": f["base_rot"], "lead": l["node"], "lead_pos": l["base_pos"],
			"along_x": str(l["mode"]) == "slide_x", "r": float(row[2]), "axis": axis, "sgn": sgn})
		f["linked"] = true


## Seconds a long hoist takes one way.
static func long_hoist_run_s(h: Dictionary) -> float:
	return float(h["depth"]) / float(h["speed"]) + float(h["ease"])


## Seconds of the station's clock from one landing to the next.
static func long_hoist_period_s(h: Dictionary) -> float:
	return float(h["top"]) + float(h["bottom"]) + 2.0 * long_hoist_run_s(h)


## How far below its rest place the load hangs at time t.
static func long_hoist_drop(h: Dictionary, t: float) -> float:
	var run := long_hoist_run_s(h)
	var u := fposmod(t, long_hoist_period_s(h))   # the wait at the top comes last, so work begins with the load moving
	if u > run:
		u = maxf(0.0, run - maxf(0.0, u - run - float(h["bottom"])))   # filled, then the way down backwards
	var v := float(h["speed"])
	var e := float(h["ease"])
	if u < e:
		return 0.5 * v * u * u / e
	if u > run - e:
		return float(h["depth"]) - 0.5 * v * (run - u) * (run - u) / e
	return v * (u - 0.5 * e)


func _pose_long_hoist(h: Dictionary, load_node: Node3D, rest: Vector3) -> void:
	var drop := long_hoist_drop(h, clock_sec)
	load_node.position = Vector3(rest.x, rest.y - drop, rest.z)
	var rope := load_node.get_parent().get_node_or_null(str(h["rope"])) as Node3D
	if rope != null:
		var len0 := rope.position.y - (rest.y + float(h["eye"]))
		rope.scale = Vector3(1.0, (len0 + drop) / len0, 1.0)


## The followers, posed from where their leads stand now.
func _pose_links() -> void:
	for k_v: Variant in _links:
		var k := k_v as Dictionary
		var n3 := k["node"] as Node3D
		var lead := k["lead"] as Node3D
		if n3 == null or lead == null or not is_instance_valid(n3) or not is_instance_valid(lead):
			continue
		var d := lead.position - (k["lead_pos"] as Vector3)
		var travel := d.x if bool(k["along_x"]) else d.y
		var r := float(k["r"])
		if r <= 0.0:
			var bpos := k["base_pos"] as Vector3
			n3.position = Vector3(bpos.x, bpos.y - travel, bpos.z)
			continue
		var ang := float(k["sgn"]) * travel / r
		var brot := k["base_rot"] as Vector3
		match str(k["axis"]):
			"x":
				n3.rotation = Vector3(wrapf(brot.x + ang, -PI, PI), brot.y, brot.z)
			"y":
				n3.rotation = Vector3(brot.x, wrapf(brot.y + ang, -PI, PI), brot.z)
			_:
				n3.rotation = Vector3(brot.x, brot.y, wrapf(brot.z + ang, -PI, PI))


## a pivot of this one rig given over to its host, who moves it from now on (the Thunderdome's gates: arena/arena_gate.gd);
## the station's own motion leaves it alone. null if the rig has no such pivot
func take_pivot(nm: String) -> Node3D:
	for pv_v: Variant in _pivots:
		if str((pv_v as Dictionary)["name"]) == nm:
			_pivots.erase(pv_v)
			return (pv_v as Dictionary)["node"] as Node3D
	return null


static func _classify_pivot_mode(nm: String, _st_id: String = "") -> String:
	var low := nm.to_lower()
	if low.begins_with("pivot_stamp_"):
		return "cam_stamp"
	if low == "pivot_platenblock":
		return "platen_drop_y"
	# the gold set (godot/tools/build_xanadu_gold_stations.py, 2026-12-07): its own tokens, matched before the generic substrings
	if low == "pivot_rocker" or low == "pivot_hopper":
		return "rock_z"
	if low.contains("whimdrum") or low == "pivot_sweep":
		return "spin_y"
	if low.contains("headsheave") or low.begins_with("pivot_roller_") or low == "pivot_windlass":
		return "spin_x"
	if low.contains("kibble") or low.contains("dipbasket") or low == "pivot_chain" or low == "pivot_hoist":
		return "hoist_y"
	if low.contains("headgate"):
		return "hoist_tiny_y"
	if low.contains("bellowsboard") or low.begins_with("pivot_hammer"):
		return "lever_osc_x_tiny"
	if low == "pivot_punch":
		return "platen_drop_y"
	if low.contains("riddleshaker") or low.contains("drawtongs") or low == "pivot_tray":
		return "slide_z"
	if low.contains("casedoor") or low.contains("furnacedoor"):
		return "door_osc_y"
	if low.contains("flybar"):
		return "whip_bar_y"
	if low.contains("pullbar") or low.contains("capstanbar") or low.contains("presslever"):
		return "press_bar_y"
	if low.contains("wheelshaft") or low.contains("pressscrew") or low.contains("globe") or low.contains("drawbarsweep") or low.contains("crowngear") or low.contains("brakedwheel") or low.contains("caskshell") or low.contains("corebarrel"):
		return "spin_y"
	if low.contains("vernier") or low.contains("targetwheel") or low.contains("escapementwheel") or low.contains("escapementwaterwheel") or low.contains("waterwheel") or low.contains("cabledrum") or low.contains("maindrum") or low.contains("sheavepulley") or low.contains("windlasscrank") or low.contains("bleedvalve") or low.contains("lynevalve"):
		return "spin_z"
	if low.contains("screwbarrel"):
		return "spin_y_local"
	if low.contains("spindle") or low.contains("platenscrew"):
		return "screw_press_y"
	if low.contains("wheel") or low.contains("camshaft") or low.contains("flywheel") or low.contains("drum") or low.contains("pulley") or low.contains("crank") or low.contains("shutterwinch"):
		return "spin_x"
	if low.contains("chimestriker"):
		return "striker_z"
	if low.contains("striker") or low.contains("clapper"):
		return "striker_x"
	if low.contains("bellyoke") or low.contains("basketsway"):
		return "bell_yoke_x"
	if low.contains("pdoomneedle"):
		return "pdoom_needle_z"
	if low.contains("beamtilt") or low.contains("balancebeam"):
		return "lever_osc_z"
	if low.contains("floatbucket") or low.contains("burnerflame"):
		return "hoist_tiny_y"
	if low.contains("decksettle"):
		return "hoist_small_y"
	if low.contains("pressurebell"):
		return "hoist_up_y"
	if low.contains("basaltslab"):
		return "hoist_down_y"
	if low.contains("divercage") or low.contains("bosunchair") or low.contains("bucketrope") or low.contains("counterweightblock") or low.contains("pullrope"):
		return "hoist_y"
	if low.contains("panpivot"):
		return "scale_pan_y"
	if low.contains("riflingcarriage"):
		return "slide_x"
	if low.contains("recoil"):
		return "slide_z"
	if low.contains("counterweightslide") or low.contains("hourjack"):
		return "slide_x"
	if low.contains("fireboxdoor") or low.contains("peatfiredoor"):
		return "door_osc_y"
	if low.contains("draftshutter"):
		return "door_flap_out_x"
	if low.contains("soundgridshutter"):
		return "shutter_gang_y"
	if low.contains("azimuth") or low.contains("turretyaw") or low.contains("jib"):
		return "yaw_osc_y"
	if low.contains("elevationtrunnion") or low.contains("barrelelevation") or low.contains("speculummirror") or low.contains("sweepbeam") or low.contains("cradlepitch"):
		return "lever_osc_x_tiny"
	return "lever_osc_x"


func _setup_audio_player(audio_kind: String) -> void:
	_audio_player = AudioStreamPlayer3D.new()
	_audio_player.name = "StationAudio"
	_audio_player.unit_size = 6.0
	_audio_player.max_distance = 32.0
	_audio_player.stream = _get_or_build_chime_wav(audio_kind)
	add_child(_audio_player)


static func _get_or_build_chime_wav(audio_kind: String) -> AudioStreamWAV:
	if _wav_cache.has(audio_kind):
		return _wav_cache[audio_kind] as AudioStreamWAV
	var mix_rate := 22050
	var dur := 0.42
	var samples := int(float(mix_rate) * dur)
	var pcm := PackedByteArray()
	pcm.resize(samples * 2)
	var base_freq := 320.0
	var overtone := 640.0
	var decay := 7.5
	match audio_kind:
		"bell":
			base_freq = 528.0
			overtone = 792.0
			decay = 5.2
		"oracle":
			base_freq = 396.0
			overtone = 594.0
			decay = 4.6
		"press":
			base_freq = 165.0
			overtone = 330.0
			decay = 11.0
		"flame":
			base_freq = 140.0
			overtone = 210.0
			decay = 8.0
		"clock":
			base_freq = 880.0
			overtone = 1320.0
			decay = 16.0
		_:
			base_freq = 240.0
			overtone = 360.0
			decay = 8.5
	for i: int in range(samples):
		var t := float(i) / float(mix_rate)
		var env := exp(-t * decay) * minf(1.0, t * 120.0)
		var sig := (sin(TAU * base_freq * t) * 0.68 + sin(TAU * overtone * t) * 0.32) * env * 0.35
		var s16 := clampi(int(round(sig * 32767.0)), -32768, 32767)
		pcm.encode_s16(i * 2, s16)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = pcm
	_wav_cache[audio_kind] = wav
	return wav


func _process(dt: float) -> void:
	step_station(dt)


func step_station(dt: float) -> void:
	if dt <= 0.0:
		return
	if active_pulse_rem > 0.0:
		active_pulse_rem = maxf(0.0, active_pulse_rem - dt)
	var is_active := occupied or active_pulse_rem > 0.0

	# Modulate upgraded emissive sockets slightly during active operation
	if not _lights.is_empty():
		var flicker := 1.0 + (0.28 + 0.10 * sin(clock_sec * 9.5)) if is_active else (1.0 + 0.04 * sin(clock_sec * 3.1))
		for le_v: Variant in _lights:
			var le := le_v as Dictionary
			var lgt := le["light"] as Light3D
			if lgt != null and is_instance_valid(lgt):
				lgt.light_energy = float(le["base_energy"]) * flicker

	# Downstream UV scrolling for flowing flume / cascade / tailrace water ribbons
	if not _water_mats.is_empty():
		var flow_rate := 1.45 if is_active else maxf(float(spec.get("ambient_idle", 0.25)) * 2.4, 0.55)
		for wm_v: Variant in _water_mats:
			var wm := wm_v as StandardMaterial3D
			if wm != null:
				wm.uv1_offset.x = wrapf(wm.uv1_offset.x - dt * flow_rate, -10.0, 10.0)

	# Family A: Baked GLTF AnimationPlayer dual-clip state machine
	if _anim_player != null:
		clock_sec += dt
		if is_active and _active_clip != "":
			if not _playing_active:
				_anim_player.play(_active_clip, 0.22)
				_playing_active = true
			elif not _anim_player.is_playing() and occupied:
				# Re-trigger one-shot active cycle if an NPC continues working at the station
				_anim_player.play(_active_clip, 0.22)
		else:
			if _playing_active:
				if not _anim_player.is_playing() or active_pulse_rem <= 0.0:
					if _idle_clip != "":
						_anim_player.play(_idle_clip, 0.22)
					_playing_active = false
			elif _idle_clip != "" and not _anim_player.is_playing():
				_anim_player.play(_idle_clip, 0.22)
		return

	# Family B: Procedural kinematic `Pivot_*` driver
	var idle_rate := float(spec.get("ambient_idle", 0.25))
	var speed_scale := 1.0 if is_active else idle_rate
	clock_sec += dt * speed_scale
	var want_amp := 1.0 if is_active else clampf(idle_rate * 1.6, 0.0, 0.45)
	_amp = want_amp if _amp < 0.0 else move_toward(_amp, want_amp, dt / AMP_EASE_S)
	var activity_amp := _amp
	var chains := ENDLESS_CHAINS.get(station_id, {}) as Dictionary
	var long_h := LONG_HOISTS.get(station_id, {}) as Dictionary

	for pv_v: Variant in _pivots:
		var pv := pv_v as Dictionary
		var n3 := pv["node"] as Node3D
		if n3 == null or not is_instance_valid(n3) or pv.has("linked"):
			continue
		var bpos := pv["base_pos"] as Vector3
		var brot := pv["base_rot"] as Vector3
		var idx := int(pv["idx"])
		var mode := str(pv["mode"])
		var ph := clock_sec * 2.2 + float(idx) * 0.65
		if not long_h.is_empty() and str(pv["name"]) == str(long_h["load"]):
			_pose_long_hoist(long_h, n3, bpos)
			continue
		if chains.has(pv["name"]):
			var ch := chains[pv["name"]] as Array
			n3.position = Vector3(bpos.x, bpos.y + fposmod(clock_sec * SPIN_X_RATE * float(ch[1]), float(ch[2])), bpos.z)
			continue
		match mode:
			"spin_y":
				n3.rotation = Vector3(brot.x, wrapf(brot.y + clock_sec * 1.35, -PI, PI), brot.z)
			"spin_y_local":
				n3.transform.basis = Basis.from_euler(brot) * Basis(Vector3.UP, wrapf(clock_sec * 1.35, -PI, PI))
			"spin_z_local":
				n3.transform.basis = Basis.from_euler(brot) * Basis(Vector3.BACK, wrapf(clock_sec * 1.35, -PI, PI))
			"spin_z":
				n3.rotation = Vector3(brot.x, brot.y, wrapf(brot.z + clock_sec * 1.65, -PI, PI))
			"spin_x":
				var wx := -1.40 if str(pv["name"]).to_lower().contains("camshaft") else SPIN_X_RATE
				n3.rotation = Vector3(wrapf(brot.x + clock_sec * wx, -PI, PI), brot.y, brot.z)
			"cam_stamp":
				var cyc_st := fposmod(clock_sec * 2.8 + float(idx) * _stamp_step, TAU)
				var lift_n := 0.0
				if cyc_st < 3.55:
					lift_n = sin(0.5 * PI * (cyc_st / 3.55))
				elif cyc_st < 4.20:
					lift_n = 0.5 * (1.0 + cos(PI * (cyc_st - 3.55) / 0.65))
				n3.position = Vector3(bpos.x, bpos.y + lift_n * 0.16 * activity_amp, bpos.z)
			"platen_drop_y":
				var p_drop := (0.5 - 0.5 * cos(clock_sec * 2.4)) * 0.08 * activity_amp
				n3.position = Vector3(bpos.x, bpos.y - p_drop, bpos.z)
			"whip_bar_y":
				var s_whip := sin(clock_sec * 2.4) * 1.35 * activity_amp
				n3.rotation = Vector3(brot.x, brot.y + s_whip, brot.z)
			"press_bar_y":
				var s_press := sin(clock_sec * 2.4) * 0.48 * activity_amp
				n3.rotation = Vector3(brot.x, brot.y + s_press, brot.z)
			"screw_press_y":
				var cyc := sin(clock_sec * 2.4) * activity_amp
				n3.rotation = Vector3(brot.x, brot.y + cyc * 1.6, brot.z)
				n3.position = Vector3(bpos.x, bpos.y - maxf(0.0, cyc) * 0.07, bpos.z)
			"striker_x":
				var pulse := pow(maxf(0.0, sin(clock_sec * 1.35)), 8.0) * 0.24 * maxf(activity_amp, 0.35)
				n3.rotation = Vector3(brot.x - pulse, brot.y, brot.z)
			"striker_z":
				var z_pulse := pow(maxf(0.0, sin(clock_sec * 1.35)), 8.0) * 0.18 * maxf(activity_amp, 0.35)
				n3.rotation = Vector3(brot.x, brot.y, brot.z - z_pulse)
			"bell_yoke_x":
				n3.rotation = Vector3(brot.x + sin(clock_sec * 2.6) * 0.14 * activity_amp, brot.y, brot.z)
			"hoist_tiny_y":
				n3.position = Vector3(bpos.x, bpos.y + sin(clock_sec * 1.4 + float(idx) * 0.5) * 0.025 * activity_amp, bpos.z)
			"hoist_up_y":
				n3.position = Vector3(bpos.x, bpos.y + (0.5 - 0.5 * cos(clock_sec * 1.4)) * 0.04 * activity_amp, bpos.z)
			"hoist_down_y":
				n3.position = Vector3(bpos.x, bpos.y - (0.5 - 0.5 * cos(clock_sec * 1.4)) * 0.16 * activity_amp, bpos.z)
			"hoist_small_y":
				var s_travel := sin(clock_sec * 1.4 + float(idx) * 0.5) * 0.055 * activity_amp
				n3.position = Vector3(bpos.x, bpos.y + s_travel, bpos.z)
			"hoist_y":
				var travel := sin(clock_sec * 1.4 + float(idx) * 0.5) * 0.14 * activity_amp
				n3.position = Vector3(bpos.x, bpos.y + travel, bpos.z)
			"scale_pan_y":
				var sgn := 1.0 if (idx % 2) == 0 else -1.0
				n3.position = Vector3(bpos.x, bpos.y + sgn * sin(clock_sec * 1.9) * 0.045 * maxf(activity_amp, 0.35), bpos.z)
			"slide_z":
				var dz := sin(ph * 1.5) * 0.09 * activity_amp
				n3.position = Vector3(bpos.x, bpos.y, bpos.z + dz)
			"slide_x":
				var dx := sin(ph * 1.1) * 0.10 * activity_amp
				n3.position = Vector3(bpos.x + dx, bpos.y, bpos.z)
			"door_osc_y":
				n3.rotation = Vector3(brot.x, brot.y + (0.5 - 0.5 * cos(ph * 0.7)) * 0.42 * activity_amp, brot.z)
			"door_flap_out_x":
				n3.rotation = Vector3(brot.x - (0.5 - 0.5 * cos(ph)) * 0.06 * activity_amp, brot.y, brot.z)
			"shutter_gang_y":
				n3.position = Vector3(bpos.x, bpos.y + sin(ph) * 0.022 * activity_amp, bpos.z)
			"yaw_osc_y":
				n3.rotation = Vector3(brot.x, brot.y + sin(ph * 0.65) * 0.34 * maxf(activity_amp, 0.30), brot.z)
			"lever_osc_z":
				n3.rotation = Vector3(brot.x, brot.y, brot.z + sin(ph) * 0.14 * activity_amp)
			"rock_z":
				# one phase for every node in this mode, so a hopper rides its rocker
				n3.rotation = Vector3(brot.x, brot.y, brot.z + sin(clock_sec * 2.2) * 0.14 * activity_amp)
			"pdoom_needle_z":
				# Hover trembling inside the 80-99% crimson right-hand p(doom) arc (-1.10 .. -1.38 rad)
				var jitter := (sin(clock_sec * 3.7) * 0.09 + sin(clock_sec * 8.3) * 0.035) * maxf(activity_amp, 0.55)
				n3.rotation = Vector3(brot.x, brot.y, brot.z - 1.24 + jitter)
			"lever_osc_x_tiny":
				n3.rotation = Vector3(brot.x + sin(ph) * 0.05 * activity_amp, brot.y, brot.z)
			"lever_osc_x_small":
				n3.rotation = Vector3(brot.x + sin(ph) * 0.14 * activity_amp, brot.y, brot.z)
			_:
				n3.rotation = Vector3(brot.x + sin(ph) * 0.20 * activity_amp, brot.y, brot.z)
	_pose_links()


func trigger_interaction(interact_hud: Node = null) -> Dictionary:
	active_pulse_rem = 3.5
	if _anim_player != null and _active_clip != "":
		_anim_player.play(_active_clip, 0.22)
		_playing_active = true
	if _audio_player != null and is_instance_valid(_audio_player) and is_inside_tree():
		if DisplayServer.get_name() != "headless":
			_audio_player.play()
	if interact_hud != null and interact_hud.has_method("show_toast"):
		interact_hud.call("show_toast", title, lore, 5.0)
	return {
		"station_id": station_id,
		"title": title,
		"lore": lore,
	}


func get_operator_world_transform() -> Transform3D:
	var base_xf := global_transform if is_inside_tree() else transform
	return base_xf * Transform3D(Basis(Vector3.UP, operator_yaw), operator_offset)


func get_collider_count() -> int:
	return _collider_count


static func resolve_world_key(world_id_or_path: String) -> String:
	var s := world_id_or_path.strip_edges().to_lower().replace("\\", "/")
	if s == "":
		return ""
	if WORLD_STATION_PLACEMENTS.has(s):
		return s
	if WORLD_KEY_ALIASES.has(s):
		return str(WORLD_KEY_ALIASES[s])
	if s.ends_with(".json") and s.contains("/"):
		s = s.get_base_dir()
	var leaf := s.get_file().get_basename()
	if leaf.begins_with("world-"):
		var stripped := leaf.trim_prefix("world-")
		if WORLD_STATION_PLACEMENTS.has(stripped):
			return stripped
		if WORLD_KEY_ALIASES.has(stripped):
			return str(WORLD_KEY_ALIASES[stripped])
	if WORLD_STATION_PLACEMENTS.has(leaf):
		return leaf
	if WORLD_KEY_ALIASES.has(leaf):
		return str(WORLD_KEY_ALIASES[leaf])
	for k_v: Variant in WORLD_STATION_PLACEMENTS.keys():
		var k := str(k_v)
		if s.contains(k):
			return k
	for a_v: Variant in WORLD_KEY_ALIASES.keys():
		var ak := str(a_v)
		if s.contains(ak):
			return str(WORLD_KEY_ALIASES[ak])
	return leaf


static func place_world_stations(world_root: Node3D, world_id_or_path: String, height_fn: Callable = Callable()) -> Array:
	var wkey := resolve_world_key(world_id_or_path)
	if not WORLD_STATION_PLACEMENTS.has(wkey):
		return []
	var stream_ref: Object = null
	if world_root != null:
		if world_root.has_method("local"):
			stream_ref = world_root
		elif world_root.get_parent() != null and world_root.get_parent().has_method("local"):
			stream_ref = world_root.get_parent()
	var entries: Array = WORLD_STATION_PLACEMENTS[wkey]
	var spawned: Array = []
	for p_v: Variant in entries:
		if not (p_v is Dictionary):
			continue
		var p := p_v as Dictionary
		var sid := str(p.get("station_id", ""))
		if sid == "" or not STATION_SPECS.has(sid):
			continue
		var reg_pos := p.get("pos", Vector3.ZERO) as Vector3
		var use_ty := bool(p.get("use_terrain_y", true))
		var y_off := float(p.get("y_offset", 0.0))
		if use_ty and height_fn.is_valid():
			var h_val: Variant = height_fn.call(reg_pos.x, reg_pos.z)
			if (h_val is float or h_val is int) and is_finite(float(h_val)):
				reg_pos.y = float(h_val) + y_off
		var yaw := float(p.get("yaw", 0.0))
		var local_pos := (stream_ref.call("local", reg_pos.x, reg_pos.y, reg_pos.z) as Vector3) if stream_ref != null else reg_pos
		var rig := make(sid, Transform3D(Basis(Vector3.UP, yaw), local_pos))
		if rig == null:
			continue
		rig.set_meta("region_pos", reg_pos)
		rig.set_meta("use_terrain_y", use_ty)
		rig.set_meta("y_offset", y_off)
		rig.set_meta("landmark", str(p.get("landmark", "")))
		rig.set_meta("world_key", wkey)
		if world_root != null:
			world_root.add_child(rig)
		spawned.append(rig)
	return spawned


static func sync_world_stations_to_stream(stations: Array, stream: Object, height_fn: Callable = Callable()) -> void:
	if stream == null or not stream.has_method("local"):
		return
	for r_v: Variant in stations:
		var rig := r_v as Node3D
		if rig == null or not is_instance_valid(rig):
			continue
		var rp := rig.get_meta("region_pos", Vector3.ZERO) as Vector3
		if bool(rig.get_meta("use_terrain_y", false)) and height_fn.is_valid():
			var hv: Variant = height_fn.call(rp.x, rp.z)
			if (hv is float or hv is int) and is_finite(float(hv)):
				rp.y = float(hv) + float(rig.get_meta("y_offset", 0.0))
				rig.set_meta("region_pos", rp)
		rig.position = stream.call("local", rp.x, rp.y, rp.z) as Vector3


static func find_nearest_interactable(stations: Array, viewer_pos: Vector3, max_dist: float = 4.2, forward_xz: Vector2 = Vector2.ZERO) -> Node3D:
	var best: Node3D = null
	var best_score := INF
	for r_v: Variant in stations:
		var rig := r_v as Node3D
		if rig == null or not is_instance_valid(rig) or not rig.visible:
			continue
		var rpos := rig.global_position if rig.is_inside_tree() else rig.position
		if absf(rpos.y - viewer_pos.y) > 3.2:
			continue
		var to_r := Vector2(rpos.x - viewer_pos.x, rpos.z - viewer_pos.z)
		var d := to_r.length()
		var cap := maxf(max_dist, float(rig.get("interaction_radius")) if "interaction_radius" in rig else 3.5)
		if d > cap:
			continue
		var dot_f := (to_r / d).dot(forward_xz) if (d > 0.25 and forward_xz != Vector2.ZERO) else 1.0
		if dot_f < -0.15 and d >= 1.85:
			continue
		var sc := d - 1.15 * maxf(0.0, dot_f)
		if sc < best_score:
			best_score = sc
			best = rig
	return best


func set_detachable_prop_lifted(lifted: bool) -> String:
	var prop_id := str(spec.get("detachable_prop", ""))
	if prop_id == "":
		return ""
	var node_names: Variant = spec.get("detachable_nodes", [])
	if node_names is Array:
		for nm_v: Variant in node_names:
			var target := find_child(str(nm_v), true, false) as Node3D
			if target != null:
				target.visible = not lifted
	set_meta("detachable_lifted", lifted)
	return prop_id

## the stations that boil or steam, and their plume: width at the source and height, metres (KSteamPlume; KFxSwitch "steam")
const STEAM_STATIONS := {
	"war_camp_kazan_field_kitchen_rig": [0.7, 2.6],
	"siphon_sulfur_wax_cauldron_rig": [0.8, 2.8],
	"throne_fumarole_ranj_steam_kiln_rig": [1.0, 3.6],
	"scv_chariot_wheel_steam_bending_jig_rig": [0.6, 2.2],
}
## names of the vessel a plume rises from, looked for in the model (lower case); else the plume stands over the model's middle
const STEAM_FROM := ["kazan", "cauldron", "kettle", "pot", "vat", "kiln", "steam", "fumarole", "boiler", "trough"]


## steam over a boiling station: from the top of its vessel (a mesh named for one), else from the top of the model's middle
func _add_steam(inst: Node3D) -> void:
	if not STEAM_STATIONS.has(station_id) or not KFxSwitch.on("steam"):
		return
	var wh: Array = STEAM_STATIONS[station_id]
	var box := AABB()
	var found := false
	for n: Node in inst.find_children("*", "MeshInstance3D", true, false):
		if _is_collider_node_name(n.name):
			continue
		var low := String(n.name).to_lower()
		for key: String in STEAM_FROM:
			if low.contains(key):
				var bb := _local_aabb(n as MeshInstance3D, inst)
				box = bb if not found else box.merge(bb)
				found = true
				break
	if not found:
		var any := false
		for n: Node in inst.find_children("*", "MeshInstance3D", true, false):
			if _is_collider_node_name(n.name):
				continue
			var bb2 := _local_aabb(n as MeshInstance3D, inst)
			box = bb2 if not any else box.merge(bb2)
			any = true
		if not any:
			return
		var c := box.get_center()
		box = AABB(Vector3(c.x - 0.1, box.position.y, c.z - 0.1), Vector3(0.2, box.size.y, 0.2))
	var top := Vector3(box.get_center().x, box.end.y, box.get_center().z)
	var p := KSteamPlume.make(inst, top, float(wh[0]), float(wh[1]), {"seed": float(abs(hash(station_id)) % 50), "glow_color": Color(1.0, 0.75, 0.5, 0.15)})
	p.name = "Steam"
	set_meta("steam_from", "vessel" if found else "middle")


## a mesh's box in `root`'s space
static func _local_aabb(mi: MeshInstance3D, root: Node3D) -> AABB:
	var xf := Transform3D.IDENTITY
	var n: Node = mi
	while n != null and n != root:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf * mi.get_aabb()