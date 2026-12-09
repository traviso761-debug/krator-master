// TARGET: kit — the Shell Province kit sheet (dist/shell.html): fixed military-foundry landmarks, 6 seeds each of
// shl_mod_poor / shl_mod_middle / shl_mod_rich, Mixed Streets (Shell + Iziz Vernacular & Port Goto Mix with detailMix
// grafts from shell & marr), and the monumental 6-tier Ancient Clamshell Arcology (shl_clamshell_arcology).
// [G data]: plain records; no three.js, no DOM, no || numeric defaults.
const TITLE='Shell Province Kit';
VERN.interiors=typeof KratorInteriors!=='undefined'&&!/[?&]interiors=0\b/.test(location.search);
const GROUND_C=190;

const SHL_ENCLAVE_MIX={rate:.45,donors:{pylon:.7,'iziz-vernacular':.3}};
const SHL_GOTO_MIX={rate:.65,donors:{shell:.6,marr:.4}};

function shlModRow(key,n){
 const out=[];
 for(let i=0;i<n;i++)out.push([key,{v:i,id:key+'#'+i}]);
 return out;
}

const SHL_ROWS=[
 ['Shell Enclave — Garrison, Blast Furnace, Lockup & Anti-Flyer Battery',[
  'shl_clamshell_tier','shl_blast_furnace','shl_peon_lockup','shl_flyer_battery'
 ]],
 ['Modular — Poor (slag bunkers, clamshell hutches & peon barracks)',shlModRow('shl_mod_poor',6)],
 ['Modular — Middle (muster blockhouses, pit-foundries & stockades)',shlModRow('shl_mod_middle',6)],
 ['Modular — Rich (brutalist bastion keeps, ziggurat citadels & iron-baron halls)',shlModRow('shl_mod_rich',6)]
];

const SHL_MIXED=[
 ['Mixed street — Shell + Iziz Vernacular',[
  ['shl_mod_poor',{v:0,id:'mix_shl_poor#0',detailMix:SHL_ENCLAVE_MIX}],
  'vern_house_poor_b',
  ['shl_mod_middle',{v:0,id:'mix_shl_mid#0',detailMix:SHL_ENCLAVE_MIX}],
  'vern_house_mid_a',
  ['shl_mod_rich',{v:0,id:'mix_shl_rich#0',detailMix:SHL_ENCLAVE_MIX}],
  'vern_watch_house'
 ]],
 ['Mixed street — Port Goto Mix (Shell & Marr detail grafts)',[
  ['vern_mod_poor',{v:0,id:'goto_vern_poor#0',detailMix:SHL_GOTO_MIX}],
  ['shl_mod_poor',{v:6,id:'goto_shl_poor#6'}],
  ['vern_mod_middle',{v:1,id:'goto_vern_mid#1',detailMix:SHL_GOTO_MIX}],
  ['shl_mod_middle',{v:6,id:'goto_shl_mid#6'}],
  ['vern_mod_rich',{v:1,id:'goto_vern_rich#1',detailMix:SHL_GOTO_MIX}],
  'vern_sailors_tavern'
 ]]
];

const ROWZ=[];
const ROWNAME=[];
const SITES=[];
{
 let z=0;
 const lay=function(name,row,gap){
  ROWZ.push(z);
  ROWNAME.push(name);
  const items=row.map(function(entry){
   return typeof entry==='string'?{key:entry,o:{v:0}}:{key:entry[0],o:Object.assign({v:0},entry[1])};
  });
  const ws=items.map(function(it){return VERN.defs[it.key].w+gap;});
  let x=-ws.reduce(function(a,b){return a+b;},0)/2;
  items.forEach(function(it,i){
   SITES.push({key:it.key,x:x+ws[i]/2,z,ry:0,o:it.o,row:name});
   x+=ws[i];
  });
  const dmax=Math.max.apply(null,items.map(function(it){return VERN.defs[it.key].d;}));
  z+=dmax+26;
 };
 for(const r of SHL_ROWS)lay(r[0],r[1],10);
 for(const r of SHL_MIXED)lay(r[0],r[1],5);
}

// Monumental 6-tier Ancient Clamshell Arcology centered behind the enclave rows, mouth facing +z toward the camera
const SHL_ARCO={x:0,z:ROWZ[ROWZ.length-1]+118};
SITES.push({key:'shl_clamshell_arcology',x:SHL_ARCO.x,z:SHL_ARCO.z,ry:0,o:{v:0},row:'The Shell Arcology'});
