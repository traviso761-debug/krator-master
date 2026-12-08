/* ================================================================= ETERNIAN: modular showcase rows (89m, --modular)
   [G data]: plain data and pure lookup; no three.js, no DOM, no || numeric defaults, no ':' or "'" in row names.
   Replaces src/89-rows.js when --modular is active: places five curated 6-house modular showcase rows at the front of the
   sheet (Eternal State poor/common 85-15 hex + canal infill, Eternal State ministry/court compounds, Upper & Lower Farport,
   Yusar quarantine frontier with HV insulator & Faraday grafts, and Unpainted Eternian Exiles), followed by the kit's 19
   canonical families so kitCoverage() and sheet invariants stay 100% covered. */
const TITLE=KIT.title+' - Modular';

const FAMILIES=(function(){
 const pol=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES)?KMODHOUSE.PRESET_POLICIES:null;
 const frontierMix=(pol&&pol.veil_quarantine_frontier)?pol.veil_quarantine_frontier.detailMix:null;
 const frontierHeavy=frontierMix?{rate:.85,donors:frontierMix.donors}:null;
 const farportMix=(pol&&pol.farport_upper)?pol.farport_upper.detailMix:null;
 const exileMix=(pol&&pol.eternian_exiles)?pol.eternian_exiles.detailMix:null;

 return[
  {
   name:'Modular Eternal State - poor and common',
   keys:[
    {key:'et_mod_poor',o:{v:0,frame:'hex_silt_cell'}},
    {key:'et_mod_poor',o:{v:1,frame:'elongated_hex_row'}},
    {key:'et_mod_poor',o:{v:2,frame:'canal_infill_shophouse'}},
    {key:'et_mod_common',o:{v:0,frame:'hex_lantern_house'}},
    {key:'et_mod_common',o:{v:1,frame:'twin_hex_siheyuan'}},
    {key:'et_mod_common',o:{v:2,frame:'canal_arcade_infill'}}
   ]
  },
  {
   name:'Modular Eternal State - ministry and court',
   keys:[
    {key:'et_mod_ministry',o:{v:0,frame:'double_eave_hex_palace'}},
    {key:'et_mod_ministry',o:{v:1,frame:'gothic_organ_hex_tower'}},
    {key:'et_mod_ministry',o:{v:2,frame:'tri_hex_mandarin_villa'}},
    {key:'et_mod_ministry',o:{v:3,frame:'ogee_scale_sanctuary'}},
    {key:'et_mod_ministry',o:{v:4,frame:'canal_guild_infill_hall'}},
    {key:'et_mod_common',o:{v:3,frame:'deco_buttress_hex'}}
   ]
  },
  {
   name:'Modular Farport - upper plateau and low knockdown mole',
   keys:[
    {key:'et_mod_farport_upper',o:{v:0,frame:'farport_qilou_hex',detailMix:farportMix}},
    {key:'et_mod_farport_upper',o:{v:1,frame:'deco_buttress_hex',detailMix:farportMix}},
    {key:'et_mod_farport_upper',o:{v:2,frame:'canal_arcade_infill',detailMix:farportMix}},
    {key:'et_mod_farport_low',o:{v:0,frame:'knockdown_hex_crib'}},
    {key:'et_mod_farport_low',o:{v:1,frame:'knockdown_hex_crib'}},
    {key:'et_mod_farport_low',o:{v:2,frame:'knockdown_canal_shed'}}
   ]
  },
  {
   name:'Modular Yusar quarantine frontier',
   keys:[
    {key:'et_mod_frontier',o:{v:0,frame:'quarantine_bastion_hex',detailMix:frontierHeavy}},
    {key:'et_mod_frontier',o:{v:1,frame:'quarantine_bastion_hex',detailMix:frontierHeavy}},
    {key:'et_mod_frontier',o:{v:2,frame:'deco_buttress_hex',detailMix:frontierHeavy}},
    {key:'et_mod_frontier',o:{v:3,frame:'hex_lantern_house',detailMix:frontierMix}},
    {key:'et_mod_frontier',o:{v:4,frame:'canal_arcade_infill',detailMix:frontierHeavy}},
    {key:'et_mod_frontier',o:{v:5,frame:'quarantine_bastion_hex',detailMix:frontierMix}}
   ]
  },
  {
   name:'Modular Unpainted Eternian Exiles',
   keys:[
    {key:'et_mod_exile_poor',o:{v:0,frame:'hex_silt_cell'}},
    {key:'et_mod_exile_poor',o:{v:1,frame:'canal_infill_shophouse'}},
    {key:'et_mod_exile_common',o:{v:0,frame:'farport_qilou_hex',detailMix:exileMix}},
    {key:'et_mod_exile_common',o:{v:1,frame:'twin_hex_siheyuan',detailMix:exileMix}},
    {key:'et_mod_exile_rich',o:{v:0,frame:'double_eave_hex_palace',detailMix:exileMix}},
    {key:'et_mod_exile_rich',o:{v:1,frame:'ogee_scale_sanctuary',detailMix:exileMix}}
   ]
  },
  {
   name:'The towers of Fulcrum',
   keys:[
    {key:'et_tower_suite',o:{v:0}},
    {key:'et_tower_suite',o:{v:1}},
    {key:'et_tower_suite',o:{v:2}},
    {key:'et_tower_bureau',o:{v:0}},
    {key:'et_tower_bureau',o:{v:1}},
    {key:'et_tower_stack',o:{v:0}},
    {key:'et_tower_stack',o:{v:1}}
   ]
  },
  {
   name:'The comb houses of Fulcrum',
   keys:[
    {key:'et_mod_comb',o:{v:0}},
    {key:'et_mod_comb',o:{v:1}},
    {key:'et_mod_comb',o:{v:2}},
    {key:'et_mod_comb',o:{v:3}}
   ]
  },
  {
   name:'The comb granary of Fulcrum',
   keys:[
    {key:'et_mod_granary',o:{v:0}},
    {key:'et_mod_granary',o:{v:1}},
    {key:'et_mod_granary',o:{v:2}}
   ]
  },
  /* Canonical Eternal State kit rows (kept intact so kitCoverage() and sheet checks remain 100% green) */
  {name:'Dwellings - poor (P3)',keys:['et_reed_house','et_block_hut','et_canal_row']},
  {name:'Dwellings - middle',keys:['et_canal_house',{key:'et_canal_house',o:{v:1}},'et_court_house','et_corner_turret']},
  {name:'Dwellings - rich (P3)',keys:['et_merchant_house','et_official_villa']},
  {name:'The court over water (P3)',keys:[{key:'et_heir_pavilion',o:{v:0}},{key:'et_heir_pavilion',o:{v:1}},{key:'et_heir_pavilion',o:{v:2}},'et_heir_gallery']},
  {name:'The canal street (P3)',keys:['et_canal_street']},
  {name:'The State (P4)',keys:['et_ministry','et_registry','et_examination_hall','et_customs_house']},
  {name:'The wall and its gates (P4)',keys:['et_gate','et_wall',{key:'et_wall_tower',o:{v:0}},{key:'et_wall_tower',o:{v:1}},'et_barracks','et_fort']},
  {name:'The machine layer (P4)',keys:['et_clock','et_tube_station','et_tube_pipe','et_talking_head','et_relic_hall']},
  {name:'The ancestors (P4)',keys:['et_ancestor_gallery','et_shrine_niche','et_withdrawal_house','et_mask_house','et_historians_house']},
  {name:'Dwellings - hexagonal (P6)',keys:['et_hex_hut','et_hex_house','et_hex_villa']},
  {name:'The works (P6)',keys:['et_kiln','et_tile_works','et_porcelain','et_paper_mill','et_printer','et_lacquer_works']},
  {name:'The shop trades (P6), street and hexagonal',keys:[{key:'et_bakehouse',o:{v:0}},{key:'et_bakehouse',o:{v:1}},{key:'et_weaver',o:{v:0}},{key:'et_weaver',o:{v:1}},{key:'et_brewhouse',o:{v:0}},{key:'et_brewhouse',o:{v:1}},{key:'et_smithy',o:{v:0}},{key:'et_smithy',o:{v:1}},{key:'et_shophouse',o:{v:0}},{key:'et_shophouse',o:{v:1}}]},
  {name:'Hospitality and stores (P6)',keys:['et_tea_house',{key:'et_inn',o:{v:0}},{key:'et_inn',o:{v:1}},'et_healer','et_market_hall','et_granary','et_warehouse','et_mushroom_cellar','et_tannery','et_butcher']},
  {name:'The land (P6)',keys:['et_farmstead','et_paddy','et_tea_garden','et_mine','et_quarry','et_stock_pens']},
  {name:'The coast works (Farside backport)',keys:['et_kelp_kiln','et_lime_kiln','et_wrack_heap','et_wrack_cart','et_terraces','et_goat_fold','et_kelp_rack']},
  {name:'Hydraulics and harbour (P6)',keys:['et_lock','et_reservoir_wall','et_spillway','et_canal_landing','et_ferry_landing','et_fish_landing','et_quay','et_dock','et_lighthouse','et_factory_quarter']},
  {name:'Disposable wooden harbour (tsunami moles and Farport)',keys:['et_wood_transit_shed','et_wood_hex_warehouse','et_wood_coaling_bunker','et_wood_boat_shed','et_wood_net_loft',{key:'et_wood_chandlery',o:{v:0}},{key:'et_wood_chandlery',o:{v:1}},'et_wood_tally_kiosk','et_wood_crane_stage']},
  {name:'Profile helpers (P1)',keys:['et_sample_piers','et_sample_lancets',{key:'et_sample_screens',o:{v:0}},{key:'et_sample_screens',o:{v:1}},{key:'et_sample_screens',o:{v:2}},'et_sample_block']},
  {name:'Statuary (P2) - the head generator',keys:['et_sample_heads','et_sample_figures','et_sample_statue_poses','et_sample_masks']}
 ];
})();
