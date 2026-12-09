// TARGET: modular — Iziz Vernacular modular dwellings showcase (dist/iziz-vernacular-modular.html).
// [G data]: plain records; no three.js, no DOM, no || numeric defaults.
VERN.interiors=typeof KratorInteriors!=='undefined';
const IZMOD_DMIX={rate:.65,donors:{pylon:.4,talia:.3,shell:.3}};
function izmodRow(key,tag,n,dm){
 const out=[];
 for(let i=0;i<n;i++){
  const o={v:i,id:key+(dm?'-mix':'')+'#'+i};
  if(dm)o.detailMix=dm;
  out.push({key,o,label:tag+' #'+(i+1)});
 }
 return out;
}
const SHEET={
 title:'Iziz Vernacular — Modular Dwellings',
 build:'iziz-vernacular-modular',
 ground:'dirt',
 groundRepeat:150,
 haze:.00055,
 owns:function(k){return /^vern_mod_/.test(k);},
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:4500000,calls:500}},
 rows:[
  {family:'Modular dwellings — poor (6 seeds)',keys:izmodRow('vern_mod_poor','Poor mod',6,null)},
  {family:'Modular dwellings — middle (6 seeds)',keys:izmodRow('vern_mod_middle','Middle mod',6,null)},
  {family:'Modular dwellings — rich (6 seeds)',keys:izmodRow('vern_mod_rich','Rich mod',6,null)},
  {family:'Cross-Kit Detail Mix (Pylon 40%, Talia 30%, Shell 30%)',keys:[
   {key:'vern_mod_poor',o:{v:6,id:'vern_mod_poor-mix#0',detailMix:IZMOD_DMIX},label:'Poor detail-mix #1'},
   {key:'vern_mod_poor',o:{v:7,id:'vern_mod_poor-mix#1',detailMix:IZMOD_DMIX},label:'Poor detail-mix #2'},
   {key:'vern_mod_middle',o:{v:6,id:'vern_mod_middle-mix#0',detailMix:IZMOD_DMIX},label:'Middle detail-mix #1'},
   {key:'vern_mod_middle',o:{v:7,id:'vern_mod_middle-mix#1',detailMix:IZMOD_DMIX},label:'Middle detail-mix #2'},
   {key:'vern_mod_rich',o:{v:6,id:'vern_mod_rich-mix#0',detailMix:IZMOD_DMIX},label:'Rich detail-mix #1'},
   {key:'vern_mod_rich',o:{v:7,id:'vern_mod_rich-mix#1',detailMix:IZMOD_DMIX},label:'Rich detail-mix #2'}
  ]},
  {family:'Mixed vernacular street — fixed & modular side-by-side',keys:[
   'vern_house_poor_a',{key:'vern_mod_poor',o:{v:0,id:'street_poor#0'},label:'Street poor mod'},
   'vern_house_mid_a',{key:'vern_mod_middle',o:{v:1,id:'street_mid#1'},label:'Street middle mod'},
   'vern_house_rich_a',{key:'vern_mod_rich',o:{v:2,id:'street_rich#2'},label:'Street rich mod'}
  ]}
 ]
};
