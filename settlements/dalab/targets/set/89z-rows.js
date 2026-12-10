// TARGET: set — the Dalab building kit laid out in rows by family, front (+z) toward the camera.
const TITLE='Dalab Building Kit';
const GROUND_C=700;          // z centre of the ground plane
const ROWDEF=[
 ['dalab_hut_a','dalab_hut_b','dalab_hut_c'],
 ['dalab_compound','dalab_granaries','dalab_shrine'],
 ['dalab_noble_a','dalab_noble_b','dalab_noble_c'],
 ['dalab_tavern','dalab_market_small','dalab_shops'],
 ['dalab_warehouse','dalab_smithy','dalab_workshop'],
 ['dalab_potter','dalab_weaver','dalab_dyer','dalab_windmill'],
 ['dalab_rowhouse','dalab_tenement','dalab_well','dalab_watchtower'],
 ['dalab_bathhouse','dalab_scribes','dalab_inn'],
 ['dalab_earthyard','dalab_orchard'],
 ['dalab_market_large'],
 ['dalab_barracks','dalab_priest_house','dalab_temple','dalab_healers'],
 ['dalab_embassy_iziz','dalab_embassy_voth','dalab_embassy_yuni','dalab_embassy_republic'],
 ['dalab_chapterhouse','dalab_priest_compound'],
 ['dalab_ranch'],
 ['dalab_halls'],
 ['dalab_mound'],
 ['dalab_palace_mound'],
 ['dalab_high_mound'],
 ['dalab_gate','dalab_banners','dalab_post'],   // the marks of a hold (2026-10-27, settlements/span): after the last row, so no site moves
];
const ROWZ=[0,40,90,150,210,270,330,390,450,530,610,690,770,890,1070,1250,1430,1670,1850];
const SITES=[];
ROWDEF.forEach((row,ri)=>{const ws=row.map(k=>VERN.defs[k].w+10);const total=ws.reduce((a,b)=>a+b,0);let x=-total/2;
 row.forEach((k,i)=>{SITES.push({key:k,x:x+ws[i]/2,z:ROWZ[ri],ry:0,o:{v:0}});x+=ws[i];});});
// Modular Dalab houses (PLAN-REVAMP.md D-R4): 6 examples per tier placed south of ROWZ[0] so no existing row moves
const MOD_ROWZ={poor:-48,middle:-92,rich:-148};
for(const [tier,z] of[['poor',MOD_ROWZ.poor],['middle',MOD_ROWZ.middle],['rich',MOD_ROWZ.rich]]){
 const key='dalab_mod_'+tier;if(!VERN.defs||!VERN.defs[key])continue;
 const n=6,step=VERN.defs[key].w+6,total=n*step;
 for(let v=0;v<n;v++){
  const o={v,region:v===4?'shumar':v===5?'south':'core'};
  if(v<3)o.quarter=1;
  SITES.push({key,x:-total/2+step*(v+.5),z,ry:0,o});
 }
}
// Revamp rows (PLAN-REVAMP.md D-R5..D-R9): Grown works, Clinics & Giant order, Realm logistics, and all 12 Census trades + Court of Return
const REVAMP_ROWS=[
 {z:-225,keys:['dalab_biogel_vat','dalab_cryo_sanctum','dalab_gene_garden','dalab_seed_bank','dalab_specimen_house']},
 {z:-310,keys:['dalab_reformation_clinic','dalab_giant_hall','dalab_giant_household','dalab_capstan_yard']},
 {z:-400,keys:['dalab_caravan_yard','dalab_road_station','dalab_tithe_barn','dalab_causeway']},
 {z:-485,keys:['dalab_funerary_court','dalab_guildhall','dalab_bakehouse','dalab_butcher','dalab_brewhouse','dalab_tannery']},
 {z:-565,keys:['dalab_boatyard','dalab_fishdock','dalab_minehead','dalab_quarry','dalab_dairy','dalab_fowl_yard']}
];
REVAMP_ROWS.forEach(R=>{
 const ks=R.keys.filter(k=>VERN.defs&&VERN.defs[k]);if(!ks.length)return;
 const ws=ks.map(k=>VERN.defs[k].w+10),total=ws.reduce((a,b)=>a+b,0);let x=-total/2;
 ks.forEach((k,i)=>{SITES.push({key:k,x:x+ws[i]/2,z:R.z,ry:0,o:{v:0}});x+=ws[i];});
});
// The Order's chapterhouse (core/hall PLAN-CHAPTERHOUSES.md, HM-17; 2026-12-07): the regional chapter whole, cut at the ground and
// at the upper storey, south of the revamp rows so no existing row moves
const CHAPTER_Z=-660;
if(VERN.defs&&VERN.defs.dalab_hall_chapter){const w=VERN.defs.dalab_hall_chapter.w+14;
 [null,'ground','upper'].forEach((cut,i)=>{const o={v:0};if(cut)o.cut=cut;SITES.push({key:'dalab_hall_chapter',x:(i-1)*w,z:CHAPTER_Z,ry:0,o});});}
