// ================================================================= TARGET guarded — the ruins dressed: props, the traps' and keepers' dress, setpieces
// The owner, 2026-12-15: "build the props and setpieces we need for the ancient ruins". The rooms 8gr0 draws were bare shells; this
// draws what core/delve's dressing records lay in them (core/delve/22-core-delve-dress.js, KDELVE.dress: the record decides every
// point and turn, this decides nothing). The pieces are catalog furniture: the catalog's Ancient set (ancients_*), the Order's
// (yuni_order_*), and the ruins' own forty, staged in kits/ancients/furniture/krator-master-furniture-ancient-ruins.js until the
// next all-builds rebuild (build.py RUIN_FURN_TARGETS bundles them into this page and xpsites only). Read in place by
// targets/xpsites, which draws through 8gr0's grBuild.
//  - every piece is registered in core/tags (KDELVE.registerDress) before the batch is built;
//  - a piece on a roof cell stands on the roof's top (8gr0's drawn[cell].top); a hung piece (a placard) at its anchor height;
//  - a find a piece holds (the rockets in their racks, the opal in its tanks, the plate on its table) is not drawn again as a crate
//    (8gr0's finds loop asks grDressHeld);
//  - the batch is decor to core/ruins (furniture, not the wreck it watches); its lit braziers get a light.
const GRD={res:{},stat:{pieces:0,sets:0,held:0,fails:0,lights:0}};
function grDims(k,v){const KF=KratorFurniture,A=KF.FURN_BY_KEY[k];if(!A)return null;const m=KF.entryDims(A,v);return {w:m.w,d:m.d,h:m.h,cap:A.holds?A.holds.n:0};}
function grDressHeld(sid,f){const r=GRD.res[sid];return !!(r&&(r.held[f.id]||0)>=(f.count==null?1:f.count));}
function grDress(G,S,O,drawn){if(typeof KratorFurniture==='undefined'||!KDELVE.dress)return null;
 const KF=KratorFurniture,res=KDELVE.dress(S,{dims:grDims});GRD.res[S.id]=res;
 for(const f of res.fails){GRD.stat.fails++;console.warn('guarded dress: '+f.id+': '+f.msg);}
 KDELVE.registerDress(GR.T,S,res,{origin:O});
 GRD.stat.sets+=(KDELVE.SETPIECES[S.id]||[]).length;for(const k in res.held)GRD.stat.held+=res.held[k];
 const cells={};S.cells.forEach(c=>{cells[c.id]=c;});
 const B=KF.batch({indexed:true});
 for(const p of res.pieces){const c=cells[p.cell],A=KF.FURN_BY_KEY[p.key],dr=drawn[p.cell]||{};
  const y0=p.on==='roof'?(dr.top||0):0,H=c.inside?(dr.H||Math.max(3,c.size[1])):6;
  const y=KF.furnAnchorY(A,p.v,{floorY:y0,ceilingY:y0+H});
  const r=B.place(p.key,O[0]+p.at[0],y,O[2]+p.at[2],p.ry,{variant:p.v,seed:grHashStr(p.id)>>>0,wealth:.5,building:S.id,room:p.cell,setting:c.inside?'indoor':'outdoor'});
  if(r&&r.error)console.warn('guarded dress: '+p.id+': '+r.error);
  if(r&&r.lights)for(const L of r.lights){const l=new THREE.PointLight(L.color,L.intensity,L.distance);l.position.set(L.x,L.y,L.z);G.add(l);GRD.stat.lights++;}
  GRD.stat.pieces++;}
 const g=B.flush(G);g.name=S.name+': the dressing';
 g.traverse(o=>{o.userData.decor=true;if(o.isMesh){if(typeof KFURN!=='undefined'&&KFURN.linearColours)KFURN.linearColours(o.geometry);o.userData.inspectLabel=S.name+': the dressing';}});
 return res.held;}
