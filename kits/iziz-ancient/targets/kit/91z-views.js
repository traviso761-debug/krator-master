// TARGET: kit — Ancient Iziz Modular Kit preset views & probe budgets (settlements/iziz/src/91-probe.js).
const ANCM_EYE=(S,dist,dx)=>[S.x+(dx===undefined?0:dx),1.7,S.z+dist,S.x,4.5,S.z];
const VIEWS={};
{const zs=ROWZ.slice();
 VIEWS['Opening']=[-48,26,zs[0]+52,0,7,zs[0]];
 VIEWS['Overview']=[-220,165,zs[zs.length-1]+140,0,12,(zs[0]+zs[zs.length-1])/2];
 ROWNAME.forEach((n,i)=>{
  const row=SITES.filter(s=>s.row===n);
  const half=Math.max(...row.map(s=>Math.abs(s.x)+VERN.defs[s.key].w/2));
  const tall=Math.max(...row.map(s=>VERN.defs[s.key].h));
  VIEWS[n]=[0,Math.max(28,half*.78,tall*.85),zs[i]+Math.max(half*.92,tall*1.05)+18,0,Math.min(tall*.34,20),zs[i]-2];
  if(n.startsWith('Mixed'))VIEWS[n+' — eye level']=[-half*.32,1.7,zs[i]+32,0,8,zs[i]];
 });
 for(const S of SITES){
  if(S.row.startsWith('Mixed')||(S.o&&S.o.v>=6))continue;
  const D=VERN.defs[S.key];
  VIEWS[D.name+' #'+(S.o.v|0)+' — eye level']=ANCM_EYE(S,Math.max(D.w,D.d)*.95+10,D.w*.22);
 }
}
// Hand the walk registry to the host's camera so hollow lower-storey rooms & stairs are walkable (99-start.js)
if(typeof KWALK!=='undefined'&&typeof KHOST!=='undefined'&&KHOST.take){
 const _ancmTake=KHOST.take;
 KHOST.take=function(o){if(o&&!o.walk)o.walk=KWALK;return _ancmTake.apply(this,arguments);};
}
// Probe budgets per scale tier (settlements/iziz/src/91-probe.js: 'sky' for anc_mod_sky_sm, 'mid' for anc_mod_midrise)
BUDGET.cls.mid=250000;
BUDGET.type.anc_mod_low='small';
BUDGET.type.anc_mod_midrise='mid';
BUDGET.type.anc_mod_sky_sm='sky';
