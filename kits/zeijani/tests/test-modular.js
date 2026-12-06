#!/usr/bin/env node
/* Zeijani modular buildings (ZJMOD) & procedural catacombs (ZJCATA) record test on tools/ktest.js.
   Verifies 30,000 ZJMOD records across wooden, constructed, carved, and Dhelv outpost trade detailMix
   PLUS 10,000 ZJCATA catacomb records across all 4 funerary topologies:
     - 0 validation errors across all 30,000 ZJMOD houses and all 10,000 ZJCATA catacombs;
     - full frame coverage across all 13 ZJMOD frames (wooden kipuka, constructed domes/terraces, carved tuff/red-oxide)
       and all 4 ZJCATA topologies (cross_loculi, herringbone_crypt, guanche_lava_tube, tiered_hypogeum);
     - rock margins (>= 1.4 m), portal & skylight door openings, connected graph, doorway-safe loculiWalls, routes;
     - lockedSlots ['frame', 'style_mode', 'F.roof', 'rock'] and Dasri grafts (G.awning, G.parapet, G.yard) order-free;
     - determinism, one-slot edit isolation, JSON round-trip, and T.neg negative controls. */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const ZJMOD=require(path.join(__dirname,'..','extra','88p-zj-mod-record.js'));
const ZJCATA=require(path.join(__dirname,'..','extra','88s-zj-catacomb-record.js'));

const MOD_TOTAL=+process.argv[2]||30000;
const CATA_TOTAL=+process.argv[3]||10000;
const outpostMix=KMODHOUSE.PRESET_POLICIES.dhelv_outpost_trade.detailMix;

/* ======================== PART A: 30,000 ZJMOD RECORDS ======================== */
const MOD_BUCKETS=[
 {label:'wooden/poor',style:'wooden',wealth:'poor',n:3500},
 {label:'wooden/middle',style:'wooden',wealth:'middle',n:3500},
 {label:'constructed/poor',style:'constructed',wealth:'poor',n:2500},
 {label:'constructed/middle',style:'constructed',wealth:'middle',n:3500},
 {label:'constructed/rich',style:'constructed',wealth:'rich',n:3500},
 {label:'carved/poor',style:'carved',wealth:'poor',n:3000},
 {label:'carved/middle',style:'carved',wealth:'middle',n:3000},
 {label:'carved/rich',style:'carved',wealth:'rich',n:3500},
 {label:'outpost-detailMix',style:null,wealth:null,n:Math.max(1000,MOD_TOTAL-26000),mix:outpostMix}
];

const allFrames={},domeCounts={},carvedRichRocks={};
const graftCounts={'dasri:souq_striped_awning':0,'dasri:shurfat_horn_pinnacle':0,'dasri:halite_and_water_jars':0};
let modChecked=0,graftLeaks=0,orderClean=0;

for(const B of MOD_BUCKETS){
 const broken=[],sigs=new Set();
 for(let i=0;i<B.n;i++){
  const wealth=B.wealth||ZJMOD.WEALTHS[i%3];
  const style=B.style||(wealth==='rich'?(i%2===0?'constructed':'carved'):ZJMOD.STYLES[i%3]);
  const seed=(940007*i+B.label.charCodeAt(0)*53+(modChecked*17))>>>0;
  const H=ZJMOD.house({style,wealth,seed,id:`zj-${B.label}-${i}`,detailMix:B.mix||null});
  modChecked++;
  const v=ZJMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(i<800)sigs.add(ZJMOD.signature(H));
  allFrames[H.frame.kind]=(allFrames[H.frame.kind]||0)+1;
  if(H.frame.kind==='dome_cluster_court'){
   const dc=H.frame.domes.length;
   domeCounts[dc]=(domeCounts[dc]||0)+1;
  }
  if(H.frame.mode==='carved'&&H.wealth==='rich'){
   carvedRichRocks[H.frame.rock]=(carvedRichRocks[H.frame.rock]||0)+1;
  }
  if(!B.mix){
   if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  }else{
   for(const gk of Object.keys(H.grafts||{})){
    const pid=H.grafts[gk];
    graftCounts[pid]=(graftCounts[pid]||0)+1;
   }
   if(i<400){
    const Hpure=ZJMOD.house({style,wealth,seed,id:`zj-${B.label}-${i}`});
    if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
     orderClean++;
    }
   }
  }
 }
 console.log(`  ZJMOD ${B.label}: ${B.n} houses, ${sigs.size}/800 distinct signatures`);
 T.ok(`ZJMOD ${B.label}: all ${B.n} records pass ZJMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok(`ZJMOD ${B.label}: procedural signature variety`,sigs.size>=18,`${sigs.size}/800`);
}

T.ok(`ZJMOD checked >= 30,000 total records (${modChecked})`,modChecked>=30000,modChecked);
T.ok('ZJMOD zero unrequested grafts when detailMix is off',graftLeaks===0,graftLeaks);

const EXPECTED_FRAMES=[
 'stilt_round_hut','oval_plank_thatch','twin_drum_wood_house',
 'single_corbel_dome','dome_cluster_court','ziggurat_terrace_house','jali_sanctuary_manor',
 'cappadocia_cell_spine','mushroom_hood_gallery','plastered_cliff_house','sunken_hearth_house',
 'petra_column_estate','red_oxide_sanctuary'
];
T.ok('ZJMOD covers all 13 wooden, constructed, and carved frames',
 EXPECTED_FRAMES.every(f=>(allFrames[f]||0)>=400),
 JSON.stringify(allFrames));

T.ok('dome_cluster_court covers 2, 3, and 4 corbelled domes around walled yard',
 (domeCounts[2]||0)>=200&&(domeCounts[3]||0)>=500&&(domeCounts[4]||0)>=300,
 JSON.stringify(domeCounts));

T.ok('carved rich estates cover both rose tuff and prized polished red-oxide basalt',
 (carvedRichRocks.tuff||0)>=800&&(carvedRichRocks.basalt||0)>=800,
 JSON.stringify(carvedRichRocks));

T.ok('dhelv_outpost_trade detailMix grafts Dasri awning, shurfat parapet, and halite yard without shifting host slots',
 graftCounts['dasri:souq_striped_awning']>=150&&
 graftCounts['dasri:shurfat_horn_pinnacle']>=150&&
 graftCounts['dasri:halite_and_water_jars']>=150&&
 orderClean===400,
 `order=${orderClean}/400, grafts=${JSON.stringify(graftCounts)}`);

T.ok('ZJMOD locks frame, style_mode, F.roof, and rock',
 ['frame','style_mode','F.roof','rock'].every(s=>ZJMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(ZJMOD.LOCKED));

/* Determinism, edit isolation & JSON round-trip */
const H1=ZJMOD.house({style:'carved',wealth:'rich',rock:'basalt',seed:77421});
const H2=ZJMOD.house({style:'carved',wealth:'rich',rock:'basalt',seed:77421});
T.ok('ZJMOD deterministic in (style, wealth, rock, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hrt=JSON.parse(JSON.stringify(H1));
T.ok('ZJMOD JSON round-trip preserves record & passes validate',
 JSON.stringify(Hrt)===JSON.stringify(H1)&&ZJMOD.validate(Hrt).length===0);

const Hed=ZJMOD.edit(H1,{slot:'yard',part:'bench_and_olla'});
const changedSlots=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('ZJMOD one-slot edit changes only that slot and preserves original',
 changedSlots.length===1&&changedSlots[0]==='yard'&&Hed.slots.yard==='bench_and_olla'&&JSON.stringify(H1)===JSON.stringify(H2),
 changedSlots.join(','));

/* ZJMOD T.neg negative controls */
const badWoodRich=JSON.parse(JSON.stringify(ZJMOD.house({style:'wooden',wealth:'middle',seed:91})));
badWoodRich.wealth='rich';
T.neg('wooden kipuka mode forced onto rich wealth is rejected',
 h=>ZJMOD.validate(h).length===0,badWoodRich,H1);

const badThinHouse=JSON.parse(JSON.stringify(H1));
badThinHouse.frame.carvedRooms[0].bounds[3]=-0.4;
T.neg('carved house with room 0.4 m behind rock face (< 1.4 m margin) is rejected',
 h=>ZJMOD.validate(h).length===0,badThinHouse,H1);

const badNoSkyDoor=JSON.parse(JSON.stringify(H1));
badNoSkyDoor.interior.voids=badNoSkyDoor.interior.voids.filter(v=>v.id!=='sky');
T.neg('carved skylight shaft missing top sky door opening is rejected',
 h=>ZJMOD.validate(h).length===0,badNoSkyDoor,H1);

const HtuffRich=ZJMOD.house({style:'carved',wealth:'rich',rock:'tuff',seed:77421});
const badOxideOnTuff=ZJMOD.edit(HtuffRich,{slot:'wall',part:'polished_oxide_face'});
T.neg('polished_oxide_face on tuff rock is rejected',
 h=>ZJMOD.validate(h).length===0,badOxideOnTuff,H1);

const goodGraft=ZJMOD.edit(H1,{graft:'G.awning',part:'dasri:souq_striped_awning'});
const badLockedRoofGraft=ZJMOD.edit(H1,{graft:'F.roof',part:'dasri:souq_striped_awning'});
const badLockedRockGraft=ZJMOD.edit(H1,{graft:'rock',part:'dasri:souq_striped_awning'});
const badForeignGraft=ZJMOD.edit(H1,{graft:'G.awning',part:'pylon:cantilever_hood'});
T.neg('grafting locked slot F.roof is rejected',h=>ZJMOD.validate(h).length===0,badLockedRoofGraft,goodGraft);
T.neg('grafting locked slot rock is rejected',h=>ZJMOD.validate(h).length===0,badLockedRockGraft,goodGraft);
T.neg('grafting non-Dasri futuristic donor pylon:cantilever_hood is rejected',
 h=>ZJMOD.validate(h).length===0,badForeignGraft,goodGraft);

/* ======================== PART B: 10,000 ZJCATA CATACOMB RECORDS ======================== */
const CATA_BUCKETS=[
 {label:'minor/cross_loculi',tier:'minor',topology:null,n:Math.floor(CATA_TOTAL*.30)},
 {label:'hall/mixed',tier:'hall',topology:null,n:Math.floor(CATA_TOTAL*.40)},
 {label:'hypogeum/tiered',tier:'hypogeum',topology:null,n:CATA_TOTAL-Math.floor(CATA_TOTAL*.30)-Math.floor(CATA_TOTAL*.40)}
];

const cataTopos={},cataRocks={},crossWings={},herrPairs={};
let cataChecked=0;

for(const B of CATA_BUCKETS){
 const broken=[],sigs=new Set();
 for(let i=0;i<B.n;i++){
  const seed=(820013*i+B.label.charCodeAt(0)*71+29)>>>0;
  const C=ZJCATA.catacomb({tier:B.tier,topology:B.topology,seed,id:`cata-${B.tier}-${i}`});
  cataChecked++;
  const v=ZJCATA.validate(C);
  if(v.length&&broken.length<5)broken.push(`${C.id} (${C.topology}): ${v.join('; ')}`);
  if(i<800)sigs.add(ZJCATA.signature(C));
  cataTopos[C.topology]=(cataTopos[C.topology]||0)+1;
  cataRocks[C.rock]=(cataRocks[C.rock]||0)+1;
  if(C.topology==='cross_loculi'){
   const nw=C.interior.rooms.filter(r=>r.kind==='ossuary').length;
   crossWings[nw]=(crossWings[nw]||0)+1;
  }
  if(C.topology==='herringbone_crypt'){
   const np=(C.interior.rooms.filter(r=>r.kind==='ossuary').length-1)/2;
   herrPairs[np]=(herrPairs[np]||0)+1;
  }
 }
 console.log(`  ZJCATA ${B.label}: ${B.n} catacombs, ${sigs.size}/800 distinct signatures`);
 T.ok(`ZJCATA ${B.label}: all ${B.n} catacombs pass ZJCATA.validate`,broken.length===0,broken.join(' | '));
}

T.ok(`ZJCATA checked >= 10,000 catacomb records (${cataChecked})`,cataChecked>=10000,cataChecked);
T.ok('ZJCATA covers all 4 funerary topologies (cross_loculi, herringbone_crypt, guanche_lava_tube, tiered_hypogeum)',
 ZJCATA.TOPOLOGIES.every(tp=>(cataTopos[tp]||0)>=1500),
 JSON.stringify(cataTopos));
T.ok('cross_loculi generates both 2-wing and 3-wing bone-lined corridors',
 (crossWings[2]||0)>=800&&(crossWings[3]||0)>=800,
 JSON.stringify(crossWings));
T.ok('herringbone_crypt generates both 2-pair and 3-pair loculi bone-bays',
 (herrPairs[2]||0)>=600&&(herrPairs[3]||0)>=600,
 JSON.stringify(herrPairs));
T.ok('ZJCATA carves both tuff and basalt host rocks',
 (cataRocks.tuff||0)>=4000&&(cataRocks.basalt||0)>=2000,
 JSON.stringify(cataRocks));

/* ZJCATA determinism & JSON round-trip */
const C1=ZJCATA.catacomb({tier:'hall',topology:'guanche_lava_tube',seed:582201});
const C2=ZJCATA.catacomb({tier:'hall',topology:'guanche_lava_tube',seed:582201});
const Crt=JSON.parse(JSON.stringify(C1));
T.ok('ZJCATA deterministic & JSON round-trip clean',
 JSON.stringify(C1)===JSON.stringify(C2)&&JSON.stringify(Crt)===JSON.stringify(C1)&&ZJCATA.validate(Crt).length===0);

/* ZJCATA T.neg negative controls */
const badTubeRock=ZJCATA.edit(C1,{rock:'tuff'});
T.neg('guanche_lava_tube with tuff host rock is rejected',
 c=>ZJCATA.validate(c).length===0,badTubeRock,C1);

const Chypo=ZJCATA.catacomb({tier:'hypogeum',seed:582301});
const badHypoLevels=ZJCATA.edit(Chypo,{levels:[-4.5]});
T.neg('tiered_hypogeum with only 1 level is rejected',
 c=>ZJCATA.validate(c).length===0,badHypoLevels,Chypo);

const badCataThin=ZJCATA.edit(C1,{});
badCataThin.roomBounds[0].bounds[0]=badCataThin.mass.x0+0.4;
T.neg('catacomb chamber 0.4 m from mass side (< 1.4 m margin) is rejected',
 c=>ZJCATA.validate(c).length===0,badCataThin,C1);

const badCataDisc=ZJCATA.edit(Chypo,{});
badCataDisc.interior.voids=badCataDisc.interior.voids.map(v=>v.id==='vault-pass'?Object.assign({},v,{joins:['lowerHall']}):v);
T.neg('disconnected ossuary chamber in descent graph is rejected',
 c=>ZJCATA.validate(c).length===0,badCataDisc,Chypo);

const Ccross=ZJCATA.catacomb({tier:'minor',seed:582101});
const badLoculiDoor=ZJCATA.edit(Ccross,{});
const kRoom=badLoculiDoor.interior.rooms.find(r=>r.id==='keeper');
const kxDoor=kRoom.doors[0].at[0];
badLoculiDoor.loculiWalls.push({x0:kxDoor-1.2,z0:-12.0,x1:kxDoor+1.2,z1:-12.0,y:kRoom.y,h:1.8,tiers:3});
T.neg('loculi bone wall crossing Keeper doorway is rejected',
 c=>ZJCATA.validate(c).length===0,badLoculiDoor,Ccross);

const badRouteExit=ZJCATA.edit(Ccross,{});
badRouteExit.route[badRouteExit.route.length-1]=['stuck underground',0,-12.0];
T.neg('catacomb route that fails to exit back outside portal is rejected',
 c=>ZJCATA.validate(c).length===0,badRouteExit,Ccross);

T.done();
