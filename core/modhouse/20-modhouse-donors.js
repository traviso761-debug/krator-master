/* ================================================================= CORE MODHOUSE: Cross-Kit Donor Accents & Preset Policies
   [G data]: plain records and pure functions; no three.js, no DOM.
   Registers accent-safe donor parts across the Iziz sphere ('iziz-vernacular', 'marr', 'pylon', 'talia', 'dilihan', 'shell',
   'iziz-ancient'), Shumar/Dalab ('shumari', 'dalab'), Voth/Chichani ('voth', 'voth-scrap', 'chichani'), Zeijani/Dasri
   ('zeijani', 'dasri'), and Ring Sea Maritime & Pirate Enclaves ('ringsea-pirates', 'hykkousoi', 'islanders') onto
   KMODHOUSE.registerDonor, plus canonical opt-in settlement/ward two-axis mixPolicy presets. */
(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];

 /* 1. Iziz Vernacular — settler timber, burnt-orange canvas, Sun-and-Orb medallions, coopered rain-butts */
 KMH.registerDonor('iziz-vernacular',{
  awning:[
   {id:'orange_awning',wealth:ALL,tris:90,tags:['cloth','imperial'],name:'Iziz-orange striped canvas awning'},
   {id:'eave_gourds',wealth:PM,tris:65,tags:['folk','timber'],name:'carved timber eave beam with drying gourds'}
  ],
  door_trim:[
   {id:'sun_medallion',wealth:MR,tris:85,tags:['imperial','wood'],name:'Izani Sun-and-Orb lintel medallion'}
  ],
  fixture_light:[
   {id:'harbour_lantern',wealth:MR,tris:75,tags:['lantern','imperial'],name:'wrought Imperial bracket lantern'}
  ],
  yard_dress:[
   {id:'rain_butt_planter',wealth:ALL,tris:120,tags:['yard','plant','timber'],name:'coopered rain-butt & tropical fern planter'},
   {id:'cargo_crates',wealth:PM,tris:95,tags:['yard','trade'],name:'stenciled settler trade crates'}
  ]
 });

 /* 2. Porta Marr — wrought-iron rejas, volcanic cantera stoops, scrollwork lamps, ceramic parapet urns */
 KMH.registerDonor('marr',{
  window_grill:[
   {id:'reja_belly',wealth:MR,tris:115,tags:['iron','colonial'],name:'charcoal wrought-iron reja belly-grille'}
  ],
  door_trim:[
   {id:'cantera_stoop',wealth:ALL,tris:105,tags:['stone','colonial'],name:'dressed volcanic cantera stoop & jamb quoins'}
  ],
  fixture_light:[
   {id:'scroll_lamp',wealth:MR,tris:85,tags:['iron','colonial','lantern'],name:'scrollwork carriage-iron wall lamp'}
  ],
  parapet_accent:[
   {id:'ceramic_urn',wealth:MR,tris:95,tags:['ceramic','colonial','floral'],name:'glazed azulejo parapet urn'}
  ]
 });

 /* 3. Pylon — cantilevered steel sun-hoods, gunmetal hex bezels, caged bulkhead lights, capsule manifolds */
 KMH.registerDonor('pylon',{
  awning:[
   {id:'cantilever_hood',wealth:ALL,tris:100,tags:['industrial','futuristic','steel'],name:'cantilevered steel & orange-soffit hood'}
  ],
  window_grill:[
   {id:'hex_bezel',wealth:ALL,tris:95,tags:['industrial','futuristic','steel'],name:'gunmetal hexagonal porthole/louvre bezel'}
  ],
  fixture_light:[
   {id:'cage_bulkhead',wealth:MR,tris:75,tags:['industrial','futuristic','lantern'],name:'caged industrial bulkhead lamp'}
  ],
  yard_dress:[
   {id:'capsule_manifold',wealth:ALL,tris:165,tags:['industrial','futuristic','salvage'],name:'pressurized capsule standpipe & conduit manifold'}
  ]
 });

 /* 4. Talia — fluted limestone keystones, lotus jali stone screens, turned marble/gilt finials */
 KMH.registerDonor('talia',{
  window_grill:[
   {id:'lotus_jali',wealth:MR,tris:110,tags:['classical','stone','jali'],name:'pierced limestone lotus jali screen'}
  ],
  door_trim:[
   {id:'keystone_arch_boss',wealth:MR,tris:90,tags:['classical','stone'],name:'fluted classical keystone & impost trim'}
  ],
  parapet_accent:[
   {id:'marble_finial',wealth:['rich'],tris:95,tags:['classical','stone'],name:'turned marble & gilt parapet finial'}
  ]
 });

 /* 5. Dilihan — monsoon shade-sails, honeycomb kiln-brick jali vents, evaporative zeer water jars */
 KMH.registerDonor('dilihan',{
  awning:[
   {id:'monsoon_sail_hood',wealth:ALL,tris:95,tags:['cloth','monsoon'],name:'taut terracotta monsoon shade-sail hood'}
  ],
  window_grill:[
   {id:'brick_jali',wealth:ALL,tris:100,tags:['brick','monsoon','jali'],name:'honeycomb kiln-brick jali vent screen'}
  ],
  yard_dress:[
   {id:'zeer_cooling_jars',wealth:ALL,tris:130,tags:['brick','monsoon','yard'],name:'paired porous zeer cooling jars on brick stand'}
  ]
 });

 /* 6. Shell — brutalist parkerized slab-iron blast-visors, square-rivet bars, Anvil-Sun bosses, coal cressets */
 KMH.registerDonor('shell',{
  awning:[
   {id:'blast_visor',wealth:ALL,tris:115,tags:['brutalist','iron','siege'],name:'square-riveted slab-iron blast visor'}
  ],
  window_grill:[
   {id:'spiked_bars',wealth:ALL,tris:105,tags:['brutalist','iron','siege'],name:'parkerized slab-iron embrasure bars'}
  ],
  door_trim:[
   {id:'anvil_sun_boss',wealth:ALL,tris:95,tags:['brutalist','iron','imperial'],name:'oxblood & lime-stenciled Anvil-Sun lintel plate'}
  ],
  fixture_light:[
   {id:'coal_cresset',wealth:ALL,tris:120,tags:['brutalist','iron','fire'],name:'spiked iron wall cresset burning Goto coal'}
  ],
  yard_dress:[
   {id:'chain_slag_winch',wealth:ALL,tris:150,tags:['brutalist','iron','salvage'],name:'slag-iron bin & geared chain-winch bollard'}
  ]
 });

 /* 7. Ancient Iziz — cyan/amber luminary strips & salvaged ceramic-steel collar trims */
 KMH.registerDonor('iziz-ancient',{
  door_trim:[
   {id:'ancient_collar',wealth:MR,tris:110,tags:['futuristic','salvage'],name:'salvaged fluted ceramic-steel portal collar'}
  ],
  parapet_accent:[
   {id:'petal_fin_crest',wealth:['rich'],tris:120,tags:['futuristic'],name:'reclaimed Ancient white petal-fin crest'}
  ]
 });

 /* 8. Shumari & Dalab — highland basalt/travertine ablaq, crimson-lacquer screens, Dalab root/coldlight accents */
 KMH.registerDonor('shumari',{
  window_grill:[
   {id:'crimson_mashrabiya',wealth:['hearth','sword','middle','rich'],tris:125,tags:['wood','highland'],name:'crimson-lacquer turned mashrabiya screen'}
  ],
  door_trim:[
   {id:'ablaq_voussoir',wealth:['cadet','hearth','sword','poor','middle','rich'],tris:95,tags:['stone','highland'],name:'basalt-and-travertine ablaq lintel band'}
  ],
  parapet_accent:[
   {id:'bronze_shield_boss',wealth:['hearth','sword','middle','rich'],tris:85,tags:['bronze','highland'],name:'forged Shumari bronze clan-shield boss'}
  ]
 });
 KMH.registerDonor('dalab',{
  fixture_light:[
   {id:'biolum_coldlamp',wealth:['cadet','hearth','sword','poor','middle','rich'],tris:80,tags:['biolum','dalab'],name:'caged Dalab biogel coldlight lantern'}
  ],
  yard_dress:[
   {id:'hedgerow_planter',wealth:['cadet','hearth','sword','poor','middle','rich'],tris:110,tags:['plant','dalab'],name:'woven living-hedgerow & luminescent herb trough'}
  ]
 });

 /* 9. Imperial Voth, Scrap Voth & Archaic Shim / Chichani Homelands */
 KMH.registerDonor('voth',{
  awning:[
   {id:'canton_frame_canopy',wealth:ALL,tris:95,tags:['cloth','dunmer','voth'],name:'flat-framed Vothic sailcloth shade canopy'}
  ],
  door_trim:[
   {id:'ash_diamond_crest',wealth:MR,tris:85,tags:['stone','dunmer','voth'],name:'ash-white & porphyry Vothic diamond lintel crest'}
  ],
  parapet_accent:[
   {id:'capped_pylon_finial',wealth:MR,tris:110,tags:['stone','dunmer','voth'],name:'battered Velothi corner pylon with bronze cap'}
  ],
  yard_dress:[
   {id:'velothi_yard_shrine',wealth:ALL,tris:130,tags:['stone','dunmer','voth','sacred'],name:'carved Velothi ancestor & Sun yard-shrine'}
  ]
 });
 KMH.registerDonor('voth-scrap',{
  awning:[
   {id:'hull_plate_hood',wealth:ALL,tris:105,tags:['salvage','dunmer','voth'],name:'propped verdigris hull-plate door hood'}
  ],
  door_trim:[
   {id:'panel_bronze_diamond',wealth:ALL,tris:90,tags:['salvage','dunmer','voth'],name:'bronze-framed Ancient panel diamond'}
  ],
  yard_dress:[
   {id:'tank_cistern_stand',wealth:ALL,tris:145,tags:['salvage','dunmer','voth'],name:'cut Ancient capsule cistern on basalt ring'}
  ]
 });
 KMH.registerDonor('chichani',{
  door_trim:[
   {id:'keyhole_fret_collar',wealth:ALL,tris:135,tags:['archaic','stone','chichani'],name:'battered basalt keyhole collar & Blïtrit crimson key-fret band'},
   {id:'clan_tristrip_banner',wealth:ALL,tris:75,tags:['archaic','cloth','chichani'],name:'three-strip Chichani blood-reed doorway banner'}
  ],
  window_grill:[
   {id:'hoysala_jali_screen',wealth:MR,tris:115,tags:['archaic','stone','chichani','jali'],name:'mossed carved stone rosette jali screen'}
  ],
  parapet_accent:[
   {id:'amalaka_sun_finial',wealth:['rich'],tris:125,tags:['archaic','stone','chichani','sacred'],name:'fluted amalaka stone Sun-wheel & worn brass trident'}
  ],
  yard_dress:[
   {id:'pithoi_bloodreed_urns',wealth:ALL,tris:120,tags:['archaic','ceramic','chichani','yard'],name:'ribbed threshold pithoi urns & drying Blïtrit reed sheaves'}
  ]
 });

 /* 10. Zeijani (Throne Kipuka & Lava-Tube Cthonian / Cappadocian) & Dasri (Jabal & Bowl Yemeni Caravaneers) */
 KMH.registerDonor('zeijani',{
  awning:[
   {id:'alecap_felt_canopy',wealth:ALL,tris:95,tags:['cloth','zeijani'],name:'alecap-purple felt & kipuka pole doorway awning'}
  ],
  door_trim:[
   {id:'stepped_tuff_lintel',wealth:ALL,tris:110,tags:['stone','zeijani'],name:'stepped polished tuff lintel & cinnabar/turquoise band'}
  ],
  fixture_light:[
   {id:'slipper_niche_lamp',wealth:ALL,tris:85,tags:['lamp','zeijani'],name:'carved tuff lamp niche with slipper oil lamp'}
  ],
  yard_dress:[
   {id:'olla_and_drying_tray',wealth:ALL,tris:130,tags:['ceramic','zeijani','yard'],name:'painted Zeijani water olla & fungus drying trays'}
  ]
 });
 KMH.registerDonor('dasri',{
  awning:[
   {id:'souq_striped_awning',wealth:ALL,tris:95,tags:['cloth','dasri','desert'],name:'striped woven camel-wool souq shade awning'}
  ],
  window_grill:[
   {id:'cedar_mashrabiya_box',wealth:MR,tris:145,tags:['wood','dasri','desert'],name:'corbelled latticework cedar mashrabiya cooling box'},
   {id:'qamariya_gypsum_hood',wealth:MR,tris:120,tags:['gypsum','dasri','stained_glass'],name:'white juss arched qamariya stained-glass lunette'}
  ],
  parapet_accent:[
   {id:'shurfat_horn_pinnacle',wealth:ALL,tris:85,tags:['gypsum','dasri','horned'],name:'whitewashed stepped shurfat horned corner pinnacle'}
  ],
  yard_dress:[
   {id:'halite_and_water_jars',wealth:ALL,tris:125,tags:['ceramic','dasri','desert','yard'],name:'shaded qadad water jars & Train of Jabal halite salt blocks'}
  ]
 });

 /* 11. Ring Sea Maritime & Pirate Enclaves ('ringsea-pirates', 'hykkousoi', 'islanders') */
 KMH.registerDonor('ringsea-pirates',{
  awning:[
   {id:'patched_tanja_sail',wealth:ALL,tris:120,tags:['cloth','salvage','pirates','maritime'],name:'shot-patched tanja sailcloth awning with Hooked-Sun & white moon'},
   {id:'bowsprit_lantern_boom',wealth:ALL,tris:135,tags:['wood','lamp','salvage','pirates'],name:'projecting salvaged bowsprit spar with pulley & sulfur storm-lantern'}
  ],
  window_grill:[
   {id:'galleon_gunport_shutter',wealth:ALL,tris:110,tags:['wood','metal','pirates','salvage'],name:'propped red-lined ship gunport shutter & swivel yoke'},
   {id:'ships_wheel_oculus',wealth:MR,tris:165,tags:['wood','bronze','pirates','salvage'],name:'salvaged eight-spoke mahogany & brass ship-helm oculus'}
  ],
  parapet_accent:[
   {id:'lantaka_swivel_rail',wealth:MR,tris:160,tags:['bronze','weapon','pirates','salvage'],name:'rail-mounted bronze sea-dragon lantaka swivel gun & iron shield'},
   {id:'upturned_skiff_cap',wealth:ALL,tris:185,tags:['wood','salvage','pirates'],name:'inverted clinker boat-prow gable hood'}
  ],
  yard_dress:[
   {id:'capstan_and_grog_casks',wealth:ALL,tris:155,tags:['wood','rope','pirates','yard'],name:'salvaged ship capstan, iron kedge anchor & coopered grog puncheons'}
  ]
 });
 KMH.registerDonor('hykkousoi',{
  awning:[
   {id:'hyk_ring_sail_canopy',wealth:ALL,tris:110,tags:['cloth','hykkousoi','maritime'],name:'cream-and-cobalt Hykkousoi ring-emblem sail canopy'}
  ],
  door_trim:[
   {id:'nacre_shell_lip',wealth:MR,tris:145,tags:['shell','nacre','hykkousoi'],name:'grown mother-of-pearl & abalone lipped shell doorway surround'}
  ],
  window_grill:[
   {id:'barnacle_sponge_oculus',wealth:ALL,tris:115,tags:['shell','hykkousoi'],name:'raised-lip coral & barnacle cluster porthole'}
  ],
  parapet_accent:[
   {id:'bone_rib_finial',wealth:MR,tris:130,tags:['bone','shell','hykkousoi'],name:'parabolic sea-beast bone-rib & conch spire crest'}
  ],
  yard_dress:[
   {id:'pearl_sconce_amphorae',wealth:ALL,tris:130,tags:['ceramic','shell','hykkousoi','yard'],name:'barnacled Tethyan amphora rack & bioluminescent shell jar'}
  ]
 });
 KMH.registerDonor('islanders',{
  awning:[
   {id:'pandanus_outrigger_hood',wealth:ALL,tris:115,tags:['thatch','bamboo','islanders','maritime'],name:'lashed bamboo outrigger-boom & pandanus thatch porch hood'}
  ],
  door_trim:[
   {id:'carved_ancestor_jambs',wealth:ALL,tris:130,tags:['wood','carved','islanders'],name:'red-black-white carved Islander spiral & ancestor-figure door posts'}
  ],
  parapet_accent:[
   {id:'gonjong_moon_horn',wealth:ALL,tris:145,tags:['thatch','wood','islanders','horned'],name:'upswept rumah gonjong saddle-horn finial & white island moon disc'}
  ],
  yard_dress:[
   {id:'outrigger_float_rack',wealth:ALL,tris:125,tags:['wood','rope','islanders','yard'],name:'lashed outrigger canoe float bench, coir net-floats & kava bowl'}
  ]
 });

 /* 12. Eternal State ('eternian'), Unpainted Eternian Exiles ('eternian-exiles'), & Cyberpunk Yusar ('yusar') */
 KMH.registerDonor('eternian',{
  awning:[
   {id:'celadon_flare_hood',wealth:MR,tris:130,tags:['ceramic','celadon','eternian','imperial'],name:'swept celadon flared eave-hood on bronze brackets'}
  ],
  door_trim:[
   {id:'closed_eye_mask_lintel',wealth:ALL,tris:115,tags:['stone','bronze','eternian','imperial'],name:'stepped Deco lintel with closed-eye ancestor mask'}
  ],
  window_grill:[
   {id:'wright_pierced_screen',wealth:ALL,tris:120,tags:['stone','eternian','jali'],name:'cast Wright geometric textile-block screen'},
   {id:'bronze_alabaster_tracery',wealth:MR,tris:135,tags:['bronze','alabaster','eternian'],name:'bronze Gothic lancet tracery over glowing alabaster'}
  ],
  fixture_light:[
   {id:'alabaster_hex_lantern',wealth:MR,tris:95,tags:['bronze','alabaster','eternian','lantern'],name:'hexagonal bronze & warm alabaster bracket lantern'}
  ],
  yard_dress:[
   {id:'pneumatic_dispatch_drop',wealth:MR,tris:140,tags:['bronze','eternian','cyber'],name:'municipal brass pneumatic dispatch tube & porcelain insulator riser'}
  ]
 });
 KMH.registerDonor('eternian-exiles',{
  awning:[
   {id:'driftwood_storm_gallery',wealth:ALL,tris:135,tags:['wood','slate','exiles','maritime'],name:'cantilevered driftwood & storm-slate sea-hood'}
  ],
  door_trim:[
   {id:'chiselled_blank_scar',wealth:ALL,tris:95,tags:['stone','exiles'],name:'stepped basalt lintel with chiselled-blank Heir mask scar'},
   {id:'open_eyed_figurehead',wealth:MR,tris:140,tags:['wood','bronze','exiles','maritime'],name:'defiant open-eyed carved sea-prow figurehead over lintel'}
  ],
  parapet_accent:[
   {id:'smuggler_hoist_davit',wealth:ALL,tris:125,tags:['iron','wood','exiles','maritime'],name:'forged iron & tarred timber cliff-hoist davit'}
  ],
  yard_dress:[
   {id:'scoria_cistern_capstan',wealth:ALL,tris:135,tags:['stone','wood','exiles','yard'],name:'palagonite-mortared scoria rain-cistern & tarred rope capstan'}
  ]
 });
 KMH.registerDonor('yusar',{
  awning:[
   {id:'chopped_celadon_hood',wealth:ALL,tris:125,tags:['salvage','celadon','yusar','cyberpunk'],name:'sawed-off asymmetrical celadon eave slice bolted on steel angles'}
  ],
  door_trim:[
   {id:'latin_hv_stencil',wealth:ALL,tris:90,tags:['metal','lumen','yusar','cyberpunk'],name:'anodized gunmetal fascia with amber HV-BUS / ISNESLAY STILSTA stencil'},
   {id:'sensor_drilled_mask',wealth:MR,tris:130,tags:['salvage','copper','yusar','cyberpunk'],name:'Faraday-veiled ancestor mask with amber/teal optical camera lenses'}
  ],
  window_grill:[
   {id:'faraday_copper_cage',wealth:ALL,tris:135,tags:['copper','metal','yusar','cyberpunk'],name:'woven copper Faraday lightning-mesh window cage'}
  ],
  parapet_accent:[
   {id:'steatite_hv_rack',wealth:ALL,tris:145,tags:['ceramic','copper','yusar','cyberpunk'],name:'ribbed steatite high-voltage insulator rack & corona arrestor'}
  ],
  fixture_light:[
   {id:'shibuya_lumen_totem',wealth:ALL,tris:110,tags:['lumen','metal','yusar','cyberpunk'],name:'vertical amber-and-ley-teal cyberpunk light-box & catenary conduit'}
  ],
  yard_dress:[
   {id:'alkali_hydro_vat',wealth:ALL,tris:150,tags:['glass','metal','yusar','cyberpunk','yard'],name:'glowing alkali-green hydroponic spore/carp tank & pH-scrubber sump'}
  ]
 });

 /* 16. Highlands Republican & Highlands Rustic — Slavic/Carpathian + East Highland dougong + Alpine/Norse/Baronial/Caucasus */
 KMH.registerDonor('highlands-republican',{
  awning:[
   {id:'prichelina_lace_eave',wealth:ALL,tris:105,tags:['wood','highlands','slavic'],name:'pierced prichelina lace bargeboard & shingled rain-hood'},
   {id:'dougong_bracket_eave',wealth:MR,tris:130,tags:['wood','highlands','dougong'],name:'East Highland stepped dougong bracket & caihua lintel canopy'}
  ],
  door_trim:[
   {id:'nalichnik_surround',wealth:ALL,tris:110,tags:['wood','highlands','slavic'],name:'painted Slavic nalichnik carved portal surround'}
  ],
  window_grill:[
   {id:'carpathian_iron_grille',wealth:MR,tris:105,tags:['iron','highlands'],name:'wrought Carpathian diamond-scroll window grille'}
  ],
  parapet_accent:[
   {id:'gilded_shatior_finial',wealth:MR,tris:95,tags:['gold','highlands'],name:'gilded iron spire & solar rozetka finial'}
  ],
  fixture_light:[
   {id:'republican_carriage_lamp',wealth:MR,tris:85,tags:['iron','lantern','highlands'],name:'wrought-iron Republican bracket carriage lantern'}
  ],
  yard_dress:[
   {id:'republican_trade_casks',wealth:ALL,tris:115,tags:['wood','yard','highlands'],name:'iron-hooped highland cider casks & timber bench'}
  ]
 });
 KMH.registerDonor('highlands-rustic',{
  awning:[
   {id:'aivani_fret_canopy',wealth:MR,tris:130,tags:['wood','highlands','caucasus'],name:'Tbilisi-carved overhanging aivani fretwork hood'},
   {id:'horn_barge_hood',wealth:ALL,tris:95,tags:['wood','highlands','norse'],name:'crossed-horn carved timber porch hood'}
  ],
  door_trim:[
   {id:'carved_rosette_portal',wealth:ALL,tris:105,tags:['wood','highlands','alpine'],name:'notched timber portal with solar rosette lintel & painted shield'}
  ],
  window_grill:[
   {id:'geranium_flowerbox',wealth:ALL,tris:95,tags:['wood','floral','highlands','alpine'],name:'fretwork alpine window sill & red geranium flowerbox'}
  ],
  parapet_accent:[
   {id:'crow_step_finial',wealth:MR,tris:95,tags:['stone','highlands','baronial'],name:'granite crow-stepped gable finial & slate weathervane'}
  ],
  yard_dress:[
   {id:'stacked_woodpile_butt',wealth:ALL,tris:115,tags:['wood','yard','highlands'],name:'eave-sheltered split birch woodpile & coopered water butt'}
  ]
 });

 /* Canonical opt-in settlement/ward two-axis mixing presets (default anywhere unconfigured is 100% native, 0% detailMix) */
 KMH.PRESET_POLICIES={
  pure:fk=>KMH.mixPolicy({foundingKit:fk}),
  iziz_metro:KMH.mixPolicy({foundingKit:'iziz-vernacular',buildingMix:{'iziz-vernacular':.85,'iziz-ancient':.15},detailMix:{rate:.10,donors:{pylon:.5,talia:.5}}}),
  iziz_ancient_ward:KMH.mixPolicy({foundingKit:'iziz-ancient',buildingMix:{'iziz-ancient':.70,'iziz-vernacular':.30},detailMix:{rate:.18,donors:{'iziz-vernacular':.7,pylon:.3}}}),
  marr_old_quarter:KMH.mixPolicy({foundingKit:'marr',buildingMix:{marr:.80,'iziz-vernacular':.20},detailMix:{rate:.12,donors:{'iziz-vernacular':1.0}}}),
  marr_docks:KMH.mixPolicy({foundingKit:'marr',buildingMix:{'iziz-vernacular':.55,marr:.45},detailMix:{rate:.16,donors:{'iziz-vernacular':.7,marr:.3}}}),
  pylon_core:KMH.mixPolicy({foundingKit:'pylon',buildingMix:{pylon:.75,'iziz-vernacular':.15,'iziz-ancient':.10},detailMix:{rate:.15,donors:{'iziz-vernacular':.6,shell:.4}}}),
  eidolon_garrison:KMH.mixPolicy({foundingKit:'iziz-vernacular',buildingMix:{'iziz-vernacular':.45,talia:.35,pylon:.20},detailMix:{rate:.20,donors:{talia:.5,pylon:.5}}}),
  shell_enclave:KMH.mixPolicy({foundingKit:'shell',buildingMix:{shell:.60,pylon:.18,'iziz-vernacular':.12,dilihan:.05,locus:.05},detailMix:{rate:.18,donors:{pylon:.7,'iziz-vernacular':.3}}}),
  port_goto:KMH.mixPolicy({foundingKit:'iziz-vernacular',buildingMix:{'iziz-vernacular':.45,shell:.35,marr:.20},detailMix:{rate:.22,donors:{shell:.6,marr:.4}}}),
  dilihan_city:KMH.mixPolicy({foundingKit:'dilihan',buildingMix:{dilihan:.55,'iziz-vernacular':.25,jimjam:.20},detailMix:{rate:.18,donors:{'iziz-vernacular':1.0}}}),
  south_dalab_border:KMH.mixPolicy({foundingKit:'shumari',buildingMix:{shumari:.65,dalab:.35},detailMix:{rate:.22,donors:{dalab:1.0}}}),
  shim_old_capital:KMH.mixPolicy({foundingKit:'chichani',buildingMix:{chichani:.82,voth:.10,'iziz-ancient':.08},detailMix:{rate:.18,donors:{voth:1.0}}}),
  voth_ancestry_quarter:KMH.mixPolicy({foundingKit:'voth',buildingMix:{voth:.88,chichani:.12},detailMix:{rate:.14,donors:{chichani:1.0}}}),
  hook_sun_canton:KMH.mixPolicy({foundingKit:'voth-scrap',buildingMix:{'voth-scrap':.55,voth:.25,'iziz-vernacular':.20},detailMix:{rate:.20,donors:{voth:.6,'iziz-vernacular':.4}}}),
  dhelv_outpost_trade:KMH.mixPolicy({foundingKit:'zeijani',buildingMix:{zeijani:.90,dasri:.10},detailMix:{rate:.16,donors:{dasri:1.0}}}),
  catch_caravan_crossing:KMH.mixPolicy({foundingKit:'dasri',buildingMix:{dasri:.82,zeijani:.10,shumari:.08},detailMix:{rate:.18,donors:{zeijani:.5,shumari:.5}}}),
  noahs_regret_beach:KMH.mixPolicy({foundingKit:'ringsea-pirates',buildingMix:{'ringsea-pirates':.68,marr:.12,hykkousoi:.10,islanders:.10},detailMix:{rate:.28,donors:{marr:.36,hykkousoi:.32,islanders:.32}}}),
  corsair_cove_enclave:KMH.mixPolicy({foundingKit:'ringsea-pirates',buildingMix:{'ringsea-pirates':.75,islanders:.15,marr:.10},detailMix:{rate:.24,donors:{islanders:.45,marr:.30,hykkousoi:.25}}}),
  boiling_bay_wreckers:KMH.mixPolicy({foundingKit:'ringsea-pirates',buildingMix:{'ringsea-pirates':.80,hykkousoi:.12,shell:.08},detailMix:{rate:.22,donors:{hykkousoi:.45,'ringsea-pirates':.35,marr:.20}}}),
  eternian_core:KMH.mixPolicy({foundingKit:'eternian',buildingMix:{eternian:1.0}}),
  farport_upper:KMH.mixPolicy({foundingKit:'eternian',buildingMix:{eternian:1.0},detailMix:{rate:.22,donors:{'iziz-vernacular':.6,marr:.4}}}),
  farport_low:KMH.mixPolicy({foundingKit:'eternian',buildingMix:{eternian:1.0}}),
  eternian_exiles:KMH.mixPolicy({foundingKit:'eternian-exiles',buildingMix:{'eternian-exiles':.88,'ringsea-pirates':.12},detailMix:{rate:.20,donors:{'eternian-exiles':.65,marr:.20,islanders:.15}}}),
  veil_quarantine_frontier:KMH.mixPolicy({foundingKit:'eternian',buildingMix:{eternian:.90,yusar:.10},detailMix:{rate:.35,donors:{yusar:1.0}}}),
  stil_wok_cordon:KMH.mixPolicy({foundingKit:'yusar',buildingMix:{yusar:.55,eternian:.45},detailMix:{rate:.50,donors:{eternian:.55,yusar:.45}}}),
  carcosa_core:KMH.mixPolicy({foundingKit:'yusar',buildingMix:{yusar:1.0},detailMix:{rate:.28,donors:{eternian:1.0}}}),
  henge_core:KMH.mixPolicy({foundingKit:'yusar',buildingMix:{yusar:1.0},detailMix:{rate:.24,donors:{eternian:.7,pylon:.3}}}),
  highlands_roketstad:KMH.mixPolicy({foundingKit:'highlands-republican',buildingMix:{'highlands-republican':.82,'highlands-rustic':.18},detailMix:{rate:.22,donors:{'highlands-rustic':.7,'iziz-vernacular':.3}}}),
  highlands_canton_border:KMH.mixPolicy({foundingKit:'highlands-rustic',buildingMix:{'highlands-rustic':.72,'highlands-republican':.28},detailMix:{rate:.24,donors:{'highlands-republican':.75,dalab:.25}}}),
  highlands_ardent_burgh:KMH.mixPolicy({foundingKit:'highlands-rustic',buildingMix:{'highlands-rustic':.90,'highlands-republican':.10},detailMix:{rate:.18,donors:{'highlands-republican':1.0}}})
 };
})();
if(typeof module!=='undefined')module.exports=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
