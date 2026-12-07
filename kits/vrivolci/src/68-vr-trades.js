/* prefix: vr */
// ================================================================= VRIVOLCI VOTH CENSUS TRADES COVERAGE (44 ROWS -> 0 GAPS)
// Maps every row of tools/trades_census.json (44 trades) to its Free Giants / Vrivolci defBuilding keys or a documented na reason.

const VR_TRADES=[
 {trade:'bakers',defs:['vr_bakery'],note:'Battered-basalt communal terrace bread and paddy-cake ovens'},
 {trade:'butchers',defs:['vr_butcher_smokehouse'],note:'Giant cedar butcher blocks and conical flood-basalt curing smokehouses'},
 {trade:'weavers and dyers',defs:['vr_madder_weld_dyeworks'],note:'Oversized warp-weighted breacan looms and madder, weld, and woad basalt dye vats'},
 {trade:'brewers',defs:['vr_brewhouse_still','vr_runaway_sanctuary_inn'],note:'Terrace millet-and-rice ale drums and copper grain-spirit stills'},
 {trade:'tanners',defs:['vr_tannery'],note:'Sprawl-oak bark tanning pits and giant-millipede chitin harness curriers'},
 {trade:'shipwrights and boatbuilders',defs:['vr_rille_barge_quay','vr_cork_timber_mill'],note:'Clodosriba wide-rille barge slipways and tier-cedar sawmills'},
 {trade:'innkeepers and grooms',defs:['vr_runaway_sanctuary_inn','vr_tube_millipede_barn'],note:'Hollow-Way runaway sanctuary inns and lava-tube giant-millipede pack-barns'},
 {trade:'town guard',defs:['vr_citadel_trilithon_gate','vr_tallwalls_gate','vr_gorge_catapult_bastion','vr_murus_ishigaki_wall'],note:'Tallwalls megalithic trilithon & twin-drum basalt-murus gatehouses, ramparts, and gorge catapult bastions'},
 {trade:'coast guard',defs:[],na:'Inland Greenstep flood-basalt staircase; Gate-Step escarpments and Clodosriba rille crossings are guarded by vr_gatestep_toll_fort and vr_gorge_catapult_bastion'},
 {trade:'temple priests and servants',defs:['vr_unchained_hall','vr_captured_biogel_sanctuary','vr_spiral_trilithon_shrine'],note:'Keepers of the Hall of the Unchained Torc-hearth, sanctuary Genepriests brewing Giant hormone in captured Dalab biogel vats, and spiral-recarved trilithon shrines'},
 {trade:'shrine keepers',defs:['vr_spiral_trilithon_shrine','vr_defaced_eye_monument'],note:'Wardens of Chiselled-Eye oath monoliths and Unchained Spiral shrines'},
 {trade:'shopkeepers and assistants',defs:['vr_hollow_way_shop_house','vr_truce_bazaar_hall','vr_wingman_aerie_loft'],note:'Hollow-Way dual-scale shop-houses, Wingman fine-smith lofts, and breacan-awning truce bazaar stalls'},
 {trade:'smiths and craftsmen',defs:['vr_cavern_wheel_forge','vr_rille_water_forge','vr_unchained_hall','vr_wingman_aerie_loft','vr_cork_timber_mill'],note:'Undergate 12.4 m waterfall smithies, rille-forges, Torc collar-recasting smiths, Wingman fine-smiths, and cork/cedarwrights'},
 {trade:'innkeepers and servers',defs:['vr_runaway_sanctuary_inn','vr_brewhouse_still'],note:'Sanctuary taproom servers and communal feast-hall stewards'},
 {trade:'porters and warehousemen',defs:['vr_gatestep_toll_fort','vr_caravan_truce_court','vr_paddy_watermill_granary'],note:'Gate-Step escarpment capstans, truce-court warehousemen, and ablaq granary keepers'},
 {trade:'industrial workers',defs:['vr_guano_saltpeter_works','vr_cavern_wheel_forge','vr_rille_water_forge','vr_salt_seep_pans','vr_charcoal_terrace_hut','vr_cork_timber_mill'],note:'Da-Holwey guano saltpeter leachers, Undergate trip-hammer crews, brine boilers, sprawl-oak colliers, and cork strippers'},
 {trade:'power-house stokers and engineers',defs:['vr_cavern_wheel_forge','vr_rille_water_forge','vr_rille_plunge_bath','vr_charcoal_terrace_hut'],note:'Undergate 12.4 m waterfall wheel engineers, overshot rille-wheel crews, and bath furnace stokers'},
 {trade:'household service',defs:['vr_great_clan_roundhall','vr_torc_captain_hall','vr_chieftain_trilithon_dun','vr_dual_terrace_house','vr_freedman_court'],note:'Great clan feast round-halls, shared Giant and freedman sanctuary households, and Torc-captain compounds'},
 {trade:'soldiers',defs:['vr_four_arm_barracks','vr_tallwalls_gate','vr_gorge_catapult_bastion'],note:'Four-armed Free Giant shock-champions, freedman Wingman/Nazarite scouts, and gorge artillery crews'},
 {trade:'teachers and scholars',defs:['vr_lore_stave_school','vr_council_of_torcs'],note:'Teachers of Talovolci Ogham stave-notches and Dalabi/Vothic freedman literacy'},
 {trade:'guild officers and clerks',defs:['vr_council_of_torcs','vr_caravan_truce_court'],note:'Council of Torcs dual-scale speakers and neutral truce-court tally clerks'},
 {trade:'customs officers and clerks',defs:['vr_caravan_truce_court','vr_gatestep_toll_fort'],note:'Gate-Step neutral caravan-truce assessors and escarpment toll-keepers'},
 {trade:'healers and nurses',defs:['vr_captured_biogel_sanctuary','vr_unchained_hall','vr_rille_plunge_bath'],note:'Sanctuary Genepriest Giant-hormone brewers, subdermal-marker excision surgeons, and warm rille-bath healers'},
 {trade:'priests and undertakers',defs:['vr_barrow_cairn','vr_unchained_hall'],note:'Custodians of Unchained basalt-and-turf ancestor barrows and broken-shackle rites'},
 {trade:'lighthouse keepers',defs:[],na:'Inland volcanic mare terraces; gorge-rim fire-beacons are tended in vr_gorge_catapult_bastion'},
 {trade:'dockers and stevedores',defs:[],na:'No ocean port; wide-rille barges and escarpment capstans are worked at vr_rille_barge_quay and vr_gatestep_toll_fort'},
 {trade:'river bargemen and quay hands',defs:['vr_rille_barge_quay'],note:'Clodosriba wide-rille flat-barge crews and terrace quay hands'},
 {trade:'fishers',defs:['vr_rille_barge_quay'],note:'Clodosriba rille eel-weir and crayfish trap-fishers'},
 {trade:'market traders',defs:['vr_truce_bazaar_hall','vr_hollow_way_shop_house'],note:'Neutral caravan-truce bazaar traders in rille-steel, cork, breacan wool, and rice'},
 {trade:'farmhands and ploughmen',defs:['vr_terrace_orchard_press','vr_paddy_watermill_granary','vr_runaway_freedman_cot'],note:'Loamstep flood-basalt paddy rice, millet, and madder terrace cultivators'},
 {trade:'chinampa growers',defs:[],na:'Stepped flood-basalt mare benches use stone-retained paddy terraces (vr_terrace_orchard_press, vr_paddy_watermill_granary) rather than floating lake chinampas'},
 {trade:'orchardmen',defs:['vr_terrace_orchard_press','vr_cork_timber_mill'],note:'Mare-step sprawl-oak cork harvesters and sheltered rille-shelf fruit growers'},
 {trade:'miners',defs:['vr_lava_tube_mine'],note:'Lava-tube bog-iron, native copper, and headvent sulfur miners'},
 {trade:'quarrymen and masons',defs:['vr_basalt_quarry_yard','vr_tungang_mason_cell'],note:'Columnar flood-basalt, highland travertine, Tungang tunnel-masons, and spiral-lintel carvers'},
 {trade:'granary keepers and millers',defs:['vr_paddy_watermill_granary'],note:'Rille-driven paddy hulling millers and raised ablaq granary wardens'},
 {trade:'beetle herders',defs:['vr_tube_millipede_barn'],note:'Handlers of domesticated lava-tube giant millipedes bred as heavy terrace and tunnel pack-beasts'},
 {trade:'dairymen',defs:['vr_boar_fern_fold','vr_herder_ishigaki_cot'],note:'Mare-terrace goat-and-sheep cheese dairymen'},
 {trade:'swineherds and duck keepers',defs:['vr_boar_fern_fold'],note:'Spiral-fern and acorn-mast boar keepers and paddy-terrace duck tenders'},
 {trade:'mushroom growers',defs:['vr_lava_mushroom_vault'],note:'Half-buried flood-basalt lava-tube fungus cultivators'},
 {trade:'envoys and embassy staff',defs:['vr_envoy_truce_lodge'],note:'Talovolci highland kin-envoys and Shumari/Voth caravan-truce emissaries'},
 {trade:'ferrymen',defs:['vr_rille_barge_quay','vr_gatestep_toll_fort'],note:'Rille-gorge ferrymen and Gate-Step cliff-hoist operators'},
 {trade:'elephant bug handlers and station hands',defs:['vr_tube_millipede_barn','vr_caravan_truce_court'],note:'Lava-tube giant-millipede and caravan pack-beast station hands'},
 {trade:'monks and lay brothers',defs:['vr_unchained_hall','vr_lore_stave_school'],note:'Sworn sanctuary wardens of the Unchained hearth and runaway refuge brothers'},
 {trade:'palace and canton staffs',defs:['vr_council_of_torcs','vr_chieftain_trilithon_dun','vr_torc_captain_hall'],note:'Council of Torcs stewards, trilithon dun-hall heralds, and truce-wardens'}
];
globalThis.VR_TRADES=VR_TRADES;

function vrDims(){
 const out={};
 if(typeof DEFS==='undefined')return out;
 const fams=(typeof FAMILIES!=='undefined'&&Array.isArray(FAMILIES))?FAMILIES:[];
 for(const k in DEFS){
  const d=DEFS[k];
  if(!d||(d.cls!=='building'&&d.kind!=='res-node'))continue;
  const tags=d.tags||{};
  out[k]={
   cls:d.cls,
   kind:d.kind||null,
   name:d.name||k,
   w:d.w,
   d:d.d,
   h:d.h,
   fw:d.fw==null?+(d.w*.92).toFixed(2):d.fw,
   fd:d.fd==null?+(d.d*.92).toFixed(2):d.fd,
   giant:!!d.giant,
   dualScale:!!d.dualScale,
   vaultH:d.vaultH==null?0:d.vaultH,
   style:tags.style||null,
   wealth:tags.wealth||null,
   types:tags.types||[],
   role:tags.role||null,
   job:tags.job||null,
   cut:!!d.cut,
   variants:d.variants==null?1:d.variants,
   shore:!!d.shore||fams.some(f=>f.shore&&f.keys.some(x=>(typeof x==='string'?x:x.key)===k))
  };
 }
 return out;
}
globalThis.vrDims=vrDims;
