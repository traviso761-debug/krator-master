// TARGET: keepwell — Keepwell's page (kits/talia/build.py --target keepwell: dist/keepwell.html; core/region/KEEPWELL-SCOPE.md).
// The house as its plan stands (KW_PLAN, 87kw): the precinct wall and its gates, the Gate Court on the street, the Order's core
// on the axis, the School of Operatives west, the lay ward east, the Command on its terrace behind the core's tower. Then the same
// house again behind it with the ground storey opened, and again with the upper storey opened. [G data]: plain records.
const TITLE='Keepwell — the Order of Historians at Talia';
window.TALIA_WALK=false;
VERN.interiors=false;
const KW_ROWS=[['Keepwell',null],['Keepwell, the ground storey opened','ground'],['Keepwell, the upper storey opened','upper']];
const ROWZ=[],ROWNAME=[],SITES=[];
{const P=KW_PLAN,depth=P.precinct.z1-P.precinct.z0+40;let z0=0;
 for(const [name,cut] of KW_ROWS){ROWZ.push(z0);ROWNAME.push(name);const o=cut?{cut}:{};
  if(!cut)SITES.push({key:'tal_kw_wall',x:0,z:z0,ry:0,o:{},row:name,label:'Keepwell precinct'});
  for(const id of['core','gate','school','ward','command']){const p=P.parts[id];
   SITES.push({key:'tal_kw_'+id,x:p.x,z:z0+p.z,ry:0,o:Object.assign({y:p.y==null?0:p.y},o),row:name,part:id,cut,label:'Keepwell '+id+(cut?' '+cut+' cut':'')});}
  z0-=depth;}}
const GROUND_C=ROWZ[ROWZ.length-1]/2;
