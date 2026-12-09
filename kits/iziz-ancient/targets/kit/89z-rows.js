// TARGET: kit — the Ancient Iziz Modular Kit sheet (kits/iziz-ancient/README.md):
//   1. anc_mod_low     (2-3 st,  8-14 m) across 6 rehab seeds covering all 5 low-rise massings
//   2. anc_mod_midrise (4-8 st, 16-32 m) across 6 rehab seeds covering all 4 mid-rise massings
//   3. anc_mod_sky_sm  (9-18 st, 34-68 m) across 6 rehab seeds covering all 5 small-skyscraper massings
//   4. Lifecycle comparison row across 'intact', 'ruined', 'reclaimed', 'rehab'
//   5. Mixed Iziz Metropolitan Street (anc_mod_midrise + anc_mod_sky_sm alongside vern_* houses with detailMix)
const TITLE='Ancient Iziz Modular Kit';
VERN.interiors=typeof KratorInteriors!=='undefined'&&!/[?&]interiors=0\b/.test(location.search);
const GROUND_C=175;

const ANCM_WARD_MIX=KMODHOUSE.PRESET_POLICIES.iziz_ancient_ward.detailMix;

const ANCM_ROWS=[
 ['Low-Rise (anc_mod_low, 2-3 st, 8-14 m — rehab, 6 seeds) — Fluted drum, parabolic vault, piloti bridge, undulant villa, saffron pod',[
  ['anc_mod_low',{v:0,seed:10202,mode:'rehab'}],
  ['anc_mod_low',{v:1,seed:10203,mode:'rehab'}],
  ['anc_mod_low',{v:2,seed:10207,mode:'rehab'}],
  ['anc_mod_low',{v:3,seed:10201,mode:'rehab'}],
  ['anc_mod_low',{v:4,seed:10208,mode:'rehab'}],
  ['anc_mod_low',{v:5,seed:10204,mode:'rehab'}]
 ]],
 ['Mid-Rise (anc_mod_midrise, 4-8 st, 16-32 m — rehab, 6 seeds) — Lobed shaft, shark-fin arc, battered brut frustum, stepped garden trays',[
  ['anc_mod_midrise',{v:0,seed:10202,mode:'rehab'}],
  ['anc_mod_midrise',{v:1,seed:10203,mode:'rehab'}],
  ['anc_mod_midrise',{v:2,seed:10209,mode:'rehab'}],
  ['anc_mod_midrise',{v:3,seed:10201,mode:'rehab'}],
  ['anc_mod_midrise',{v:4,seed:10206,mode:'rehab'}],
  ['anc_mod_midrise',{v:5,seed:10208,mode:'rehab'}]
 ]],
 ['Small Skyscrapers (anc_mod_sky_sm, 9-18 st, 34-68 m — rehab, 6 seeds) — Telescoping setback, ribbed canopy spire, undulant flatiron, column cluster, mini tripod tower',[
  ['anc_mod_sky_sm',{v:0,seed:10202,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:1,seed:10203,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:2,seed:10207,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:3,seed:10209,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:4,seed:10201,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:5,seed:10208,mode:'rehab'}]
 ]],
 ['Lifecycle Modes Comparison — Intact · Ruined · Reclaimed · Rehab (Shark-Fin Arc Mid-Rise & Mini Tripod Tower)',[
  ['anc_mod_midrise',{v:6,seed:10203,mode:'intact'}],
  ['anc_mod_midrise',{v:7,seed:10203,mode:'ruined'}],
  ['anc_mod_midrise',{v:8,seed:10203,mode:'reclaimed'}],
  ['anc_mod_midrise',{v:9,seed:10203,mode:'rehab'}],
  ['anc_mod_sky_sm',{v:6,seed:10201,mode:'intact'}],
  ['anc_mod_sky_sm',{v:7,seed:10201,mode:'ruined'}],
  ['anc_mod_sky_sm',{v:8,seed:10201,mode:'reclaimed'}],
  ['anc_mod_sky_sm',{v:9,seed:10201,mode:'rehab'}]
 ]]
];

const ANCM_MIXED=[
 ['Mixed Iziz Metropolitan Street — Reclaimed/Rehab Ancient Mid-Rises & Small Skyscrapers alongside Iziz Vernacular houses',[
  'vern_house_mid_a',
  ['anc_mod_low',{v:10,seed:10208,mode:'rehab',detailMix:ANCM_WARD_MIX}],
  'vern_shops',
  ['anc_mod_midrise',{v:10,seed:10202,mode:'rehab',detailMix:ANCM_WARD_MIX}],
  'vern_house_rich_a',
  ['anc_mod_sky_sm',{v:10,seed:10202,mode:'rehab',detailMix:ANCM_WARD_MIX}],
  'vern_tavern',
  ['anc_mod_midrise',{v:11,seed:10201,mode:'reclaimed',detailMix:ANCM_WARD_MIX}],
  'vern_house_mid_b',
  ['anc_mod_sky_sm',{v:11,seed:10208,mode:'reclaimed',detailMix:ANCM_WARD_MIX}],
  'vern_house_poor_b'
 ]]
];

const ROWZ=[];const ROWNAME=[];const SITES=[];const ANCM_OPT={};
{let z=0;
 const lay=(name,row,gap)=>{ROWZ.push(z);ROWNAME.push(name);const ws=row.map(k=>VERN.defs[k].w+gap);let x=-ws.reduce((a,b)=>a+b,0)/2;
  row.forEach((k,i)=>{SITES.push({key:k,x:x+ws[i]/2,z,ry:0,o:Object.assign({v:0},ANCM_OPT[name+'#'+i]||{}),row:name});x+=ws[i];});
  z+=Math.max(...row.map(k=>VERN.defs[k].d))+34;};
 const norm=rows=>rows.map(([n,row])=>[n,row.map((k,i)=>{if(typeof k==='string')return k;ANCM_OPT[n+'#'+i]=k[1];return k[0];})]);
 ANCM_ROWS.splice(0,ANCM_ROWS.length,...norm(ANCM_ROWS));
 for(const[n,row]of ANCM_ROWS)lay(n,row,12);
 ANCM_MIXED.splice(0,ANCM_MIXED.length,...norm(ANCM_MIXED));
 for(const[n,row]of ANCM_MIXED)lay(n,row,5);}
