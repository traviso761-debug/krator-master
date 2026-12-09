/* prefix: tv */
// ================================================================= TALOVOLCI VOTH CENSUS TRADES COVERAGE (44 ROWS -> 0 GAPS)
// Maps every row of tools/trades_census.json (44 trades) to its Talovolci defBuilding keys or a documented highland na reason.

const TV_TRADES=[
 {trade:'bakers',defs:['tv_bakery'],note:'Domed clay-and-granite oat and barley roundhouse bakehouses'},
 {trade:'butchers',defs:['tv_butcher_smokehouse'],note:'Gaulish boar-carving halls and conical peat-smoke curing towers'},
 {trade:'weavers and dyers',defs:['tv_plaid_dyeworks'],note:'Warp-weighted Giant looms and weld-yellow, woad-blue, and madder-red checked tartan dye vats'},
 {trade:'brewers',defs:['tv_mead_brewhouse','tv_hospitium_inn'],note:'Cliff-honey mead and highland barley-ale roundhouse brewhouses'},
 {trade:'tanners',defs:['tv_tannery'],note:'Cloud-oak bark tanning pits and oval-shield rawhide curriers'},
 {trade:'shipwrights and boatbuilders',defs:['tv_lake_pass_jetty','tv_ship_timber_mill'],note:'Highland lake-pass curragh stocks and Spirladunon ship-timber sawmills'},
 {trade:'innkeepers and grooms',defs:['tv_hospitium_inn'],note:'Highland pass hospitium coaching inns and pack-beast courts'},
 {trade:'town guard',defs:['tv_murus_gate','tv_dunon_watchtower','tv_murus_wall'],note:'Dunon murus gallicus twin-bastion gatehouses, ramparts, and beacon watchtowers'},
 {trade:'coast guard',defs:[],na:'Landlocked Southern Cloud Highlands; Clivobredos cliff-lung approaches and lake passes are guarded by tv_lung_stair_guardhouse and tv_dunon_watchtower'},
 {trade:'temple priests and servants',defs:['tv_fanum_temple','tv_nemeton_grove'],note:'Druids and Gallo-Izani priests serving concentric fanum temples and oak-ring nemeta'},
 {trade:'shrine keepers',defs:['tv_nemeton_grove','tv_mirror_omen_shrine','tv_ogham_menhir'],note:'Nemeton wardens, Levtonemetos taboo-spiral watchers, and Ogham charter menhir keepers'},
 {trade:'shopkeepers and assistants',defs:['tv_artisan_shop_house','tv_forum_macellum'],note:'Magos street shop-houses and Gallo-Izani arched macellum market stalls'},
 {trade:'smiths and craftsmen',defs:['tv_bloomery_smithy','tv_lung_ropewalk','tv_ship_timber_mill'],note:'Highland iron bloomery smiths, La Tene bronze-casters, lung-skin ropemakers, and wheelwrights'},
 {trade:'innkeepers and servers',defs:['tv_hospitium_inn','tv_mead_brewhouse'],note:'Hospitium taproom servers and mead-hall cupbearers'},
 {trade:'porters and warehousemen',defs:['tv_lung_stair_guardhouse','tv_forum_macellum','tv_watermill_granary'],note:'Bredoladra cliff-lung capstan freight crews, magos storemen, and clan granary keepers'},
 {trade:'industrial workers',defs:['tv_godstep_salt_pans','tv_charcoal_hut','tv_ship_timber_mill','tv_lung_ropewalk'],note:'Godstep Step-4 brine-pan boilers, cloud-oak colliers, water-sawyers, and ropewalk twisters'},
 {trade:'power-house stokers and engineers',defs:['tv_thermae_bath','tv_charcoal_hut','tv_watermill_granary'],note:'Gallo-Izani thermae hypocaust stokers, charcoal burners, and overshot millwrights'},
 {trade:'household service',defs:['tv_veteran_villa','tv_rix_townhouse','tv_chieftain_dun_hall','tv_clan_roundhouse','tv_godstep_courtyard'],note:'Clan retainers serving chieftain dun-halls, Gallo-Izani rix townhouses, and Legion-veteran villas'},
 {trade:'soldiers',defs:['tv_legion_muster_hall','tv_murus_gate','tv_dunon_watchtower'],note:'Izani Legion-returned auxiliary cohorts, comandaros officers, and dunon spear-champions'},
 {trade:'teachers and scholars',defs:['tv_bardic_college','tv_fanum_temple'],note:'Vates, bards, and Ogham calendar-masters of the Scola Vateoi'},
 {trade:'guild officers and clerks',defs:['tv_moot_basilica','tv_forum_macellum'],note:'Clan moot basilica magistrates and magos market steelyard clerks'},
 {trade:'customs officers and clerks',defs:['tv_lung_stair_guardhouse','tv_murus_gate'],note:'Bredoladra cliff-lung toll-collectors and dunon gate assessors'},
 {trade:'healers and nurses',defs:['tv_healer_apotheca','tv_thermae_bath'],note:'Cloud-herb apotheca healers and Gallo-Izani bath-ward attendants'},
 {trade:'priests and undertakers',defs:['tv_barrow_tholos','tv_fanum_temple'],note:'Custodians of turf-capped chieftain barrow tholoi and ancestor rites'},
 {trade:'lighthouse keepers',defs:[],na:'Inland highland plateau and cloud-forest rim; pass fire-beacons are tended in tv_dunon_watchtower'},
 {trade:'dockers and stevedores',defs:[],na:'No sea port; cliff-edge freight hoists and highland lake skiffs are worked at tv_lung_stair_guardhouse and tv_lake_pass_jetty'},
 {trade:'river bargemen and quay hands',defs:['tv_lake_pass_jetty','tv_ship_timber_mill'],note:'Highland lake-pass curragh crews and timber-flume rafters'},
 {trade:'fishers',defs:['tv_lake_pass_jetty'],note:'Highland tarn and stream trout/salmon spear- and trap-fishers'},
 {trade:'market traders',defs:['tv_forum_macellum','tv_artisan_shop_house'],note:'Gallo-Izani macellum traders in checked plaid, bronze brooches, tin, and lung-rope'},
 {trade:'farmhands and ploughmen',defs:['tv_comb_press_house','tv_paramo_roundhouse','tv_godstep_courtyard'],note:'Highland oat, barley, and flax ploughmen on volcanic loam benches'},
 {trade:'chinampa growers',defs:[],na:'Cool misty Cfb/Cfc Southern Highlands have no tropical chinampa marshes; bench fields work from tv_comb_press_house'},
 {trade:'orchardmen',defs:['tv_comb_press_house'],note:'Cliff-lung combocacos harvesters and highland berry/apple pressmen'},
 {trade:'miners',defs:['tv_mine_adit','tv_placer_tin_sluice'],note:'Daridel stream placer-tin washers and timbered copper/silver/sulfur adit miners'},
 {trade:'quarrymen and masons',defs:['tv_quarry_yard'],note:'Granite murus quarrymen, Gallo-Izani sandstone masons, and Ogham stele carvers'},
 {trade:'granary keepers and millers',defs:['tv_watermill_granary','tv_aqueduct_fountain'],note:'Rotary stream millers, clan granary wardens, and aqueduct spring-keepers'},
 {trade:'beetle herders',defs:[],na:'Highland Talovolci clans herd horned cattle, wool sheep, and cloud-oak swine (tv_cattle_ring_byre, tv_herder_bothy, tv_swine_oak_pen) rather than lowland beetles'},
 {trade:'dairymen',defs:['tv_cattle_ring_byre','tv_herder_bothy'],note:'Clan cattle-ring dairymen and paramo wheel-cheese makers'},
 {trade:'swineherds and duck keepers',defs:['tv_swine_oak_pen'],note:'Cloud-oak mast pannage swineherds raising prized Gaulish salt-boar'},
 {trade:'mushroom growers',defs:['tv_fungus_lava_cellar'],note:'Godostepos turf-banked vesicular-basalt fungus cellar keepers'},
 {trade:'envoys and embassy staff',defs:['tv_envoy_mansio'],note:'Imperial Emparos and Voth auxiliary treaty envoys lodged in Gallo-Izani mansiones'},
 {trade:'ferrymen',defs:['tv_lake_pass_jetty','tv_lung_stair_guardhouse'],note:'Highland lake-pass boatmen and cliff-lung cable-winch crews'},
 {trade:'elephant bug handlers and station hands',defs:[],na:'Highland transport uses Giant porters, pack-horses, and cliff-lung capstans (tv_hospitium_inn, tv_lung_stair_guardhouse) rather than lowland bug stations'},
 {trade:'monks and lay brothers',defs:['tv_bardic_college','tv_nemeton_grove'],note:'Sacred nemeton initiates and Ogham lore-novices of the learned druidic order'},
 {trade:'palace and canton staffs',defs:['tv_chieftain_dun_hall','tv_moot_basilica','tv_veteran_villa'],note:'Rix hall stewards, moot basilica heralds, and spiral-dunon elders'}
];
globalThis.TV_TRADES=TV_TRADES;

function tvDims(){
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
globalThis.tvDims=tvDims;
