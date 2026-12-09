// TARGET: kit — Preset views & arcology budget class for the Shell Province kit sheet (dist/shell.html).
// [G data]: plain records; no three.js, no DOM, no || numeric defaults.
const SHL_EYE=function(S,dist,dx){return[S.x+(dx==null?0:dx),1.7,S.z+dist,S.x,3.2,S.z];};
const VIEWS={};
{
 const zs=ROWZ.slice();
 VIEWS['Opening']=[-38,24,zs[0]+48,0,6,zs[0]];
 VIEWS['Overview']=[-210,145,SHL_ARCO.z+175,0,22,(zs[0]+SHL_ARCO.z)/2];
 ROWNAME.forEach(function(n,i){
  const row=SITES.filter(function(s){return s.row===n;});
  const half=Math.max.apply(null,row.map(function(s){return Math.abs(s.x)+VERN.defs[s.key].w/2;}));
  const tall=Math.max.apply(null,row.map(function(s){return VERN.defs[s.key].h;}));
  VIEWS[n]=[0,Math.max(24,half*.82,tall*.9),zs[i]+half*.95+16,0,Math.min(tall*.32,12),zs[i]-3];
  if(n.indexOf('Mixed')===0)VIEWS[n+' — eye level']=[-half*.32,1.7,zs[i]+24,0,4,zs[i]];
 });
 for(const S of SITES){
  if(S.row==='The Shell Arcology'||S.row.indexOf('Mixed')===0)continue;
  const D=VERN.defs[S.key],vi=S.o&&S.o.v!=null?S.o.v:0;
  const lbl=vi>0?(D.name+' #'+(vi+1)+' — eye level'):(D.name+' — eye level');
  VIEWS[lbl]=SHL_EYE(S,Math.max(D.w,D.d)*.85+6,D.w*.20);
 }
 const A=SHL_ARCO;
 VIEWS['The Shell Arcology']=[A.x-95,64,A.z+155,A.x,44,A.z-6];
 VIEWS['The Shell Arcology — cleared lower tiers']=[A.x+32,14,A.z+96,A.x,22,A.z+12];
}
BUDGET.type.shl_clamshell_arcology='mega';
