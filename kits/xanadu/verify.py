#!/usr/bin/env python3
"""Headless check for the Xanadu kit's own sheet (build.py; the checks are kits/iziz-vernacular/sheet_verify.py's, on
tools/harness.py):

    python3 verify.py dist/xanadu.html --assert [--views "Opening|Overview"] [--all-views] [--only key1,key2] [--out shots]

The trades table (src/89-xa-trades.js, XA_TRADES) is checked against the Voth census by tools/check_trades.py, as Xanadu's
verify.py did. The kit's own invariants (FORT_JS, settlements/strongwall/PLAN.md section 5, 2026-11-16):
  fort-plans   every size of the Xanadui fort plans to XFORT's rules (src/80f-xa-fort-data.js; tests/test-fort.js is its
               node test with the negatives)
  fort-walks   every standing fort's wall walks and stairs (core/walk) reached from its stairs' feet (xfReach), with a
               negative: a walk no stair meets, on a walk of its own, is caught
The damaged and ruined forts are watched by core/ruins (targets/sheet/91u-xasheet-ruins.js): the harness's ruins asserts.

The modular temples' page (build.py --temples; PLAN-MODULAR-TEMPLES.md) has its own invariants in place of the fort's:

    python3 verify.py dist/xanadu-temples.html --assert [--views "Crimson Order temples"] [--out shots]
    python3 verify.py dist/xanadu-halls.html --assert [--views "Masons hall portrait"] [--out shots]

  temple-records  every temple on the page carries its record (G.userData.xtemple) and the record keeps every rule
                  (XTEMPLE.validate); the nine rows are there (no Order and the eight); with a negative: a crown's part in
                  the nave's slot is caught
  temple-plans    every plan (axial, tower, domed, stacked) and every crown part is drawn somewhere on the page
  temple-halls    every hall's catalog pieces were built (none missing from the bundle, none failed), the seats drawn are the
                  seats its record counts, and no piece stands in a nave's aisle"""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
import sheet_verify   # noqa: E402

FORT_JS = r"""()=>{const R=[];if(typeof XFORT==='undefined')return [{name:'fort-plans',ok:false,detail:'XFORT missing (src/80f-xa-fort-data.js)'}];
 {const bad=[];for(const s of['watch','march','gate'])XFORT.check(XFORT.plan({size:s})).forEach(f=>bad.push(s+': '+f));
  R.push({name:'fort-plans',ok:!bad.length,detail:bad.length?bad.slice(0,4).join(' | '):'watch, march and gate keep every rule'});}
 {const Q=xfReach()||[],bad=Q.filter(q=>!q.floors||q.unreached.length||q.capped);
  /* the negative: a walk with a stair, and a second walk no stair meets, on a walk of its own */
  const W=KWALK.create(),tag='fort:neg';W.strip({a:[0,0,0],b:[8,0,6],w:1.3,name:'stair',tag});W.strip({a:[8,0,6],b:[30,0,6],w:2,name:'wall walk',tag});
  W.strip({a:[0,20,6],b:[30,20,6],w:2,name:'wall walk',tag});
  const N=xfReach(W,[{key:'neg',v:0,state:'kept',tag,feet:[[.3,.1,0]],box:[-6,36,-6,26]}])[0],negOk=N.unreached.length===1&&N.reached===2;
  R.push({name:'fort-walks',ok:Q.length>0&&!bad.length&&negOk,detail:(bad.length?'unreached: '+bad.map(q=>q.key+' v'+q.v+' '+q.unreached.slice(0,3).join(',')).join(' | ')
   :Q.map(q=>q.key.replace('xa_fort_','')+' '+q.state+' '+q.reached+'/'+q.floors).join(', '))+'; the negative '+(negOk?'catches a walk no stair meets':'FAILED: '+JSON.stringify(N))});}
 return R;}"""

TEMPLE_JS = r"""()=>{const R=[],Ts=[];if(typeof XTEMPLE==='undefined')return [{name:'temple-records',ok:false,detail:'XTEMPLE missing (extra/88w-xt-temple-record.js)'}];
 scene.traverse(o=>{if(o.userData&&o.userData.xtemple)Ts.push(o.userData.xtemple);});
 {const bad=[];for(const T of Ts){const v=XTEMPLE.validate(T);if(v.length)bad.push(T.id+': '+v[0]);}
  const orders=new Set(Ts.map(T=>T.style.order||'none'));
  const neg=Ts.length?XTEMPLE.validate(XTEMPLE.edit(Ts[0],{slot:'crown.nave',part:'gyaphib3'})).length>0:false;
  R.push({name:'temple-records',ok:Ts.length>0&&!bad.length&&orders.size===9&&neg,detail:bad.length?bad.slice(0,4).join(' | ')
   :Ts.length+' temples, '+orders.size+' of 9 rows, every rule kept; the negative '+(neg?'catches a crown in the nave\'s slot':'FAILED')});}
 {const plans={},crowns={};for(const T of Ts){plans[T.frame.kind]=(plans[T.frame.kind]||0)+1;crowns[T.slots.crown]=(crowns[T.slots.crown]||0)+1;}
  const noPlan=XTEMPLE.PLANS.filter(p=>!plans[p]),noCrown=Object.keys(XTEMPLE.PARTS).filter(p=>XTEMPLE.PARTS[p].slot==='crown'&&!crowns[p]);
  /* the halls: every catalog piece the layouts place was built (none missing from the bundle, none failed), each hall's seats
     drawn are the seats its record counts, and no hall's layout puts a piece on the axis (a negative: one set down there is caught) */
  {const F=window._templeFurn||{},Hs=(typeof XT_HALLS!=='undefined')?XT_HALLS:[],off=[];let want=0;
   for(const h of Hs){const T=Ts.find(t=>t.id===h.id);if(!T){off.push(h.id+': no record');continue;}if(h.seats!==XTEMPLE.seats(T))off.push(h.id+': '+h.seats+' seats drawn, '+XTEMPLE.seats(T)+' counted');
    want+=h.hall.items.filter(i=>i.kind==='piece').length;
    for(const i of h.hall.items)if(i.kind==='piece'&&i.room==='nave'&&i.layer!=='gallery'&&Math.abs(i.x)<.7)off.push(h.id+': '+i.key+' in the aisle');}
   const ok=Hs.length>0&&F.on&&!(F.missing||[]).length&&!(F.errors||[]).length&&F.pieces===want&&!off.length;
   R.push({name:'temple-halls',ok,detail:off.length?off.slice(0,4).join(' | '):Hs.length+' halls, '+F.pieces+' of '+want+' catalog pieces built'+((F.missing||[]).length?'; not in the bundle: '+F.missing.join(', '):'')+((F.errors||[]).length?'; failed: '+F.errors.slice(0,3).join(' | '):'')});}
  R.push({name:'temple-plans',ok:!noPlan.length&&!noCrown.length,detail:'plans '+JSON.stringify(plans)+'; crowns '+JSON.stringify(crowns)+(noCrown.length?'; not drawn on this page: '+noCrown.join(', '):'')});}
 return R;}"""

HALL_JS = r"""()=>{const R=[];if(typeof XHALL==='undefined'||typeof XH_SITES==='undefined')return [{name:'hall-records',ok:false,detail:'XHALL missing (extra/88za-xh-hall-record.js)'}];
 const S=XH_SITES,kinds={},frames={},owners=new Set();
 {const bad=[];for(const q of S){const v=XHALL.validate(q.H);if(v.length)bad.push(q.id+': '+v[0]);kinds[q.H.style.kind]=(kinds[q.H.style.kind]||0)+1;frames[q.H.frame.kind]=(frames[q.H.frame.kind]||0)+1;owners.add(q.H.style.owner);}
  const neg=(()=>{const H=JSON.parse(JSON.stringify(S[0].H));H.frame.gate.w=1;return XHALL.validate(H).length>0;})();
  R.push({name:'hall-records',ok:S.length>0&&!bad.length&&kinds.guild>0&&kinds.company>0&&kinds.bourse>0&&frames.hallyard>0&&frames.court>0&&neg,detail:bad.length?bad.slice(0,4).join(' | ')
   :S.length+' halls of '+owners.size+' owners ('+JSON.stringify(kinds)+', '+JSON.stringify(frames)+'), every rule kept; the negative '+(neg?'catches a gate too narrow':'FAILED')});}
 /* the layouts: every room of every hall takes what it is counted to hold, and has a lamp; every catalog piece a cut hands over was built */
 {const bad=[];let things=0,want=0;for(const q of S){const f=XHALL.layoutFaults(q.H,q.layout).concat(XHALL.lightFaults(q.H,null,q.layout));if(f.length)bad.push(q.id+': '+f[0]);things+=q.layout.items.length;want+=q.pieces;}
  const F=window._templeFurn||{},ok=!bad.length&&F.on&&!(F.missing||[]).length&&!(F.errors||[]).length&&F.pieces===want&&want>0;
  R.push({name:'hall-layouts',ok,detail:bad.length?bad.slice(0,4).join(' | '):things+' things set down in '+S.length+' halls; '+F.pieces+' of '+want+' catalog pieces built in the cuts'+((F.missing||[]).length?'; not in the bundle: '+F.missing.join(', '):'')+((F.errors||[]).length?'; failed: '+F.errors.slice(0,3).join(' | '):'')});}
 return R;}"""

# the Atitlan block houses' page (build.py --atitlan; ATITLAN.md):
#   atitlan-records  every house on the page carries its record (G.userData.xatmod) and keeps every rule (XATMOD.validate); with
#                    a negative: a window cut into a party wall is caught
#   atitlan-drawn    every frame (row, end, step, free), every roof, every finish and every mural kind is drawn somewhere
#   atitlan-murals   every mural set the records name has its material bound to its library set (the page's pack), none a flat stand-in
#   atitlan-plant-sockets  every plant is a biome plant's socket (FLORA_SOCKETS, the owner 2026-12-09): no leaf stand-in drawn, each
#                    socket held by a pot or a bed and sized (h, r), every kind (potted, shrub, flower, tree) on the page
# atitlan-stair-walk  the walk audit of every roof stair (the owner, 2026-12-08: a used roof is walked to, no walkway over a window).
#   A walker follows each stair's recorded path (G.userData.xatwalks: the foot, each storey's two flights and landings, out through
#   the parapet's gap) every 0.1 m on the drawn mesh: a floor under the foot within 0.3 m of the path, each rise 0.22 m at most,
#   2.2 m of headroom (godot/CLAUDE.md), 0.25 m of shoulder room each side at 0.3, 1.0 and 1.6 m. From the arrival it floods the
#   roof deck on a 0.2 m grid and reaches each walked top (pavilion, pergola, garden beds, laundry line, stairbox door). Every pane
#   in the stair's light well (to the back wall's depth: a hollow wall's pane sits mid-wall), facing out, sees nothing within 1.2 m. The negatives: a post put on a landing, a window put behind a
#   flight, each caught.
ATITLAN_JS = r"""()=>{const R=[],Hs=[];if(typeof XATMOD==='undefined')return [{name:'atitlan-records',ok:false,detail:'XATMOD missing (extra/88ob-xat-record.js)'}];
 scene.traverse(o=>{const x=o.userData&&o.userData.xatmod;if(!x)return;(Array.isArray(x)?x:[x]).forEach(h=>Hs.push(h));});
 {const bad=[];for(const H of Hs){const v=XATMOD.validate(H);if(v.length)bad.push(H.id+': '+v[0]);}
  const row=Hs.find(H=>H.frame.party==='both');const neg=row?XATMOD.validate(Object.assign({},row,{slots:Object.assign({},row.slots,{'W.0.0':'glass'})})).length>0:false;
  R.push({name:'atitlan-records',ok:Hs.length>0&&!bad.length&&neg,detail:bad.length?bad.slice(0,4).join(' | '):Hs.length+' houses, every rule kept; the negative '+(neg?'catches a window in a party wall':'FAILED')});}
 {const seen={frame:{},roof:{},finish:{},mural:{}};for(const H of Hs){seen.frame[H.frame.kind]=1;seen.roof[H.slots['F.roof']]=1;seen.finish[H.style.finish]=1;seen.mural[H.style.mural]=1;}
  const want={frame:XATMOD.KINDS,roof:['flat','terrace','sheet','half'],finish:['bare','part','render'],mural:['none','wall','frieze','panel']},miss=[];
  for(const k in want)for(const v of want[k])if(!seen[k][v])miss.push(k+' '+v);
  R.push({name:'atitlan-drawn',ok:!miss.length,detail:miss.length?'not drawn: '+miss.join(', '):'every frame, roof, finish and mural kind drawn'});}
 {const sets=new Set();for(const H of Hs){if(H.style.muralSet)sets.add(H.style.muralSet);if(H.style.frieze)sets.add(H.style.frieze);if(H.style.sideMuralSet)sets.add(H.style.sideMuralSet);}
  const bad=[...sets].filter(id=>{const m=MAT['xatM_'+id.replace(/-/g,'_')];return !(m&&m.userData&&m.userData.lib);});
  R.push({name:'atitlan-murals',ok:sets.size>0&&!bad.length,detail:bad.length?'unbound: '+bad.join(', '):sets.size+' mural sets drawn, each bound to its library set'});}
 /* the plants are biome plants' sockets (88oc xatPlant): no leaf stand-in drawn, every socket held by a pot or a bed and sized */
 {const S=(typeof FLORA_SOCKETS!=='undefined'?FLORA_SOCKETS:[]).filter(s=>s.culture==='xanadu'),by={};for(const s of S)by[s.kind+'/'+s.holder]=(by[s.kind+'/'+s.holder]||0)+1;
  const leaf=(KIT.items.xLeaf||[]).length,bad=S.filter(s=>!(s.holder==='pot'||s.holder==='bed')||!(s.h>0&&s.r>0)||!s.pos.every(isFinite));
  const kinds=['potted/pot','shrub/bed','flower/bed','tree/bed'].filter(k=>!by[k]);
  R.push({name:'atitlan-plant-sockets',ok:S.length>0&&!leaf&&!bad.length&&!kinds.length,detail:(leaf?leaf+' leaf stand-ins drawn; ':'')+(bad.length?bad.length+' sockets unheld or unsized; ':'')+(kinds.length?'no '+kinds.join(', ')+'; ':'')+S.length+' plant sockets ('+Object.entries(by).map(e=>e[0]+' '+e[1]).join(', ')+')'});}
 return R;}"""

WALK_JS = r"""()=>{const R=[],W=[],V=THREE.Vector3;scene.updateMatrixWorld(true);
const bx=(m,a)=>{const b=new THREE.Box3();for(const c of[[0,1,2],[3,1,2],[0,4,2],[3,4,2],[0,1,5],[3,1,5],[0,4,5],[3,4,5]])b.expandByPoint(new V(a[c[0]],a[c[1]],a[c[2]]).applyMatrix4(m));return b;};
scene.traverse(o=>{const ws=o.userData&&o.userData.xatwalks;if(!ws||!ws.length)return;const m=o.matrixWorld.clone(),nm=new THREE.Matrix3().getNormalMatrix(m);
 for(const w of ws)W.push({name:w.name,m,w,P:w.pts.map(p=>new V(p[0],p[1],p[2]).applyMatrix4(m)),b:bx(m,w.box),well:bx(m,w.well),out:new V(w.out[0],w.out[1],w.out[2]).applyMatrix3(nm).normalize()});});
if(!W.length)return[{name:'atitlan-stair-walk',ok:false,detail:'no stair walks recorded (G.userData.xatwalks)'}];
/* the drawn triangles near the walks, in world space, in a 1 m grid */
const t0=performance.now(),boxes=W.map(w=>w.b.clone().expandByScalar(1)),all=new THREE.Box3();boxes.forEach(b=>all.union(b));
const SRC=[],grid=new Map(),T=[],tb=new THREE.Box3(),tb2=new THREE.Box3(),M=new THREE.Matrix4(),IM=new THREE.Matrix4(),A=new V(),B=new V(),C=new V(),K=(i,j,k)=>(i*4099+j)*4099+k;
const insert=(id,x)=>{const i0=Math.floor(Math.max(tb2.min.x,x.min.x)),i1=Math.floor(Math.min(tb2.max.x,x.max.x)),j0=Math.floor(Math.max(tb2.min.y,x.min.y)),j1=Math.floor(Math.min(tb2.max.y,x.max.y)),k0=Math.floor(Math.max(tb2.min.z,x.min.z)),k1=Math.floor(Math.min(tb2.max.z,x.max.z));
 for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++)for(let k=k0;k<=k1;k++){const kk=K(i,j,k);let L=grid.get(kk);if(!L)grid.set(kk,L=[]);if(L[L.length-1]!==id)L.push(id);}};
const addTri=(a,b,c,win,src)=>{tb2.makeEmpty();tb2.expandByPoint(a);tb2.expandByPoint(b);tb2.expandByPoint(c);if(!all.intersectsBox(tb2))return;let id=-1;
 for(const x of boxes){if(!x.intersectsBox(tb2))continue;if(id<0){id=T.length;T.push([a.x,a.y,a.z,b.x,b.y,b.z,c.x,c.y,c.z,win,src]);}insert(id,x);}return id;};
/* the furnishing pass's meshes (targets/atitlan/94a: inside the rooms, never on a stair; their glass is no window) are left out */
const inFurn=o=>{for(let p=o;p;p=p.parent)if(p.userData&&(p.userData.interiors||p.name==='interiors-furniture'))return true;return false;};
scene.traverse(o=>{if(!(o.isMesh||o.isInstancedMesh)||!o.visible||inFurn(o))return;const g=o.geometry;if(!g||!g.attributes||!g.attributes.position)return;
 const mt=Array.isArray(o.material)?o.material[0]:o.material,win=mt&&mt.transparent&&mt.opacity<.95?1:0,src=SRC.length;SRC.push((o.isInstancedMesh?'instanced ':'merged ')+(mt&&mt.color?'#'+mt.color.getHexString():''));if(!g.boundingBox)g.computeBoundingBox();
 const ms=[];if(o.isInstancedMesh){for(let j=0;j<o.count;j++){o.getMatrixAt(j,IM);M.multiplyMatrices(o.matrixWorld,IM);tb.copy(g.boundingBox).applyMatrix4(M);if(all.intersectsBox(tb)&&boxes.some(x=>x.intersectsBox(tb)))ms.push(M.clone());}}
 else{tb.copy(g.boundingBox).applyMatrix4(o.matrixWorld);if(all.intersectsBox(tb))ms.push(o.matrixWorld);}
 const pos=g.attributes.position,ix=g.index,nt=(ix?ix.count:pos.count)/3;
 for(const m of ms)for(let t=0;t<nt;t++){const a=ix?ix.getX(3*t):3*t,b=ix?ix.getX(3*t+1):3*t+1,c=ix?ix.getX(3*t+2):3*t+2;
  addTri(A.fromBufferAttribute(pos,a).applyMatrix4(m),B.fromBufferAttribute(pos,b).applyMatrix4(m),C.fromBufferAttribute(pos,c).applyMatrix4(m),win,src);}});
/* the nearest hit along a ray (Moller-Trumbore, both faces) within maxT; skipWin passes over glass; LAST the triangle hit */
let LAST=null,MUTE=-1;
const hit=(o,d,maxT,skipWin)=>{const e=o.clone().addScaledVector(d,maxT),seen=new Set();let best=Infinity;
 for(let i=Math.floor(Math.min(o.x,e.x));i<=Math.floor(Math.max(o.x,e.x));i++)for(let j=Math.floor(Math.min(o.y,e.y));j<=Math.floor(Math.max(o.y,e.y));j++)for(let k=Math.floor(Math.min(o.z,e.z));k<=Math.floor(Math.max(o.z,e.z));k++){const L=grid.get(K(i,j,k));if(!L)continue;
  for(const id of L){if(seen.has(id)||id===MUTE)continue;seen.add(id);const q=T[id];if(!q||(skipWin&&q[9]))continue;
   const e1x=q[3]-q[0],e1y=q[4]-q[1],e1z=q[5]-q[2],e2x=q[6]-q[0],e2y=q[7]-q[1],e2z=q[8]-q[2];
   const px=d.y*e2z-d.z*e2y,py=d.z*e2x-d.x*e2z,pz=d.x*e2y-d.y*e2x,det=e1x*px+e1y*py+e1z*pz;if(Math.abs(det)<1e-12)continue;const inv=1/det;
   const sx=o.x-q[0],sy=o.y-q[1],sz=o.z-q[2],u=(sx*px+sy*py+sz*pz)*inv;if(u<0||u>1)continue;
   const qx=sy*e1z-sz*e1y,qy=sz*e1x-sx*e1z,qz=sx*e1y-sy*e1x,v=(d.x*qx+d.y*qy+d.z*qz)*inv;if(v<0||u+v>1)continue;
   const t=(e2x*qx+e2y*qy+e2z*qz)*inv;if(t>1e-4&&t<maxT&&t<best){best=t;LAST=q;}}}
 return best;};
const at=(p)=>'('+[p.x,p.y,p.z].map(v=>v.toFixed(2)).join(', ')+')',by=()=>LAST?' by '+SRC[LAST[10]]+' ['+LAST.slice(0,9).map(v=>v.toFixed(2)).join(' ')+']':'';
/* the walker: a body 0.5 m across, 2.1 m of headroom, a rise of 0.22 m at most between samples 0.1 m apart */
const HEAD=2.2,RISE=.22,SIDE=.25,down=new V(0,-1,0),up=new V(0,1,0);let ns=0,nc=0,minHead=99,maxRise=0,minSide=99;
const floorAt=(x,y,z)=>{const t=hit(new V(x,y+.9,z),down,1.4,true);return t===Infinity?null:y+.9-t;};
const clearAt=(x,y,z,dirs,f)=>{const h=hit(new V(x,y+.05,z),up,HEAD+.5,false)+.05;if(f)minHead=Math.min(minHead,h);if(h<HEAD){f&&f.push('headroom '+h.toFixed(2)+' m at '+at(new V(x,y,z))+by());return false;}
 for(const hh of[.3,1.0,1.6])for(const d of dirs){const c=hit(new V(x,y+hh,z),d,SIDE+.3,false);if(f)minSide=Math.min(minSide,c);if(c<SIDE){f&&f.push('blocked '+c.toFixed(2)+' m to the side at '+at(new V(x,y+hh,z))+by());return false;}}return true;};
/* one stair's walk: the path, each sample's floor, rise, headroom and shoulders; the deck flooded from the arrival to each walked
   top's reach; every pane in the light well facing out sees nothing within 1.2 m (past 0.15 m: its own grille) */
function walkOne(w){const P=w.P,f=[];let prev=null;
 for(let i=0;i+1<P.length;i++){const a=P[i],b=P[i+1],dx=b.x-a.x,dz=b.z-a.z,L=Math.hypot(dx,dz);if(L<1e-3)continue;const n=Math.ceil(L/.1),sd=new V(-dz/L,0,dx/L),sn=sd.clone().negate();
  for(let j=(i?1:0);j<=n;j++){const p=a.clone().lerp(b,j/n);ns++;const y=floorAt(p.x,p.y,p.z);
   if(y==null||Math.abs(y-p.y)>.3){f.push((y==null?'no floor':'floor '+(y-p.y).toFixed(2)+' m off')+' at '+at(p));prev=null;continue;}
   if(prev!=null){const r=Math.abs(y-prev);maxRise=Math.max(maxRise,r);if(r>RISE)f.push('a '+r.toFixed(2)+' m rise at '+at(p));}prev=y;clearAt(p.x,y,p.z,[sd,sn],f);}}
 /* the deck: a 0.2 m grid over the roof (in the group's frame), flooded from the end of the path */
 const dk=w.w.deck,S=.2,nx=Math.round((dk[2]-dk[0])/S),nz=Math.round((dk[3]-dk[1])/S),D4=[new V(1,0,0),new V(-1,0,0),new V(0,0,1),new V(0,0,-1)].map(v=>v.transformDirection(w.m));
 const cell=(i,k)=>new V(dk[0]+(i+.5)*S,dk[4],dk[1]+(k+.5)*S).applyMatrix4(w.m),st=new Map(),q=[];
 const ok=(i,k)=>{const key=i*1000+k;if(st.has(key))return st.get(key);const c=cell(i,k),y=floorAt(c.x,c.y,c.z);nc++;
  const good=y!=null&&Math.abs(y-c.y)<.25&&clearAt(c.x,y,c.z,D4,null);st.set(key,good?y:false);return good?y:false;};
 const end=P[P.length-1],le=end.clone().applyMatrix4(w.m.clone().invert());const i0=Math.max(0,Math.min(nx-1,Math.floor((le.x-dk[0])/S))),k0=Math.max(0,Math.min(nz-1,Math.floor((le.z-dk[1])/S)));
 const reached=new Set();let s0=null;for(const[a,b]of[[0,0],[1,0],[-1,0],[0,1],[0,-1],[1,1],[-1,1],[1,-1],[-1,-1]]){const i=i0+a,k=k0+b;if(i>=0&&k>=0&&i<nx&&k<nz&&ok(i,k)!==false){s0=[i,k];break;}}
 if(s0){reached.add(s0[0]*1000+s0[1]);q.push(s0);}else f.push('no room to stand where the stair comes onto the roof at '+at(end));
 while(q.length){const[i,k]=q.pop(),y0=st.get(i*1000+k);for(const[di,dk2]of[[1,0],[-1,0],[0,1],[0,-1]]){const a=i+di,b=k+dk2,key=a*1000+b;if(a<0||b<0||a>=nx||b>=nz||reached.has(key))continue;const y=ok(a,b);if(y===false||Math.abs(y-y0)>RISE)continue;reached.add(key);q.push([a,b]);}}
 const tops=[],byK={};for(const tp of w.w.tops)(byK[tp.k]=byK[tp.k]||[]).push(tp);for(const kk in byK){let got=false;for(const tp of byK[kk]){for(const key of reached){const i=Math.floor(key/1000),k=key%1000,x=dk[0]+(i+.5)*S,z=dk[1]+(k+.5)*S;if(Math.hypot(x-tp.at[0],z-tp.at[2])<=tp.r){got=true;break;}}if(got)break;}
  tops.push(kk);if(!got)f.push('the '+kk+' is out of reach on the roof ('+reached.size+' cells reached)');}
 w.tops=tops;w.cells=reached.size;
 /* windows */
 const wb=w.well;let nw=0;
 for(let id=0;id<T.length;id++){const q2=T[id];if(!q2||!q2[9])continue;const cx=(q2[0]+q2[3]+q2[6])/3,cy=(q2[1]+q2[4]+q2[7])/3,cz=(q2[2]+q2[5]+q2[8])/3;if(!wb.containsPoint(new V(cx,cy,cz)))continue;
  const ax=q2[3]-q2[0],ay=q2[4]-q2[1],az=q2[5]-q2[2],bx2=q2[6]-q2[0],by2=q2[7]-q2[1],bz=q2[8]-q2[2],nx2=ay*bz-az*by2,ny=az*bx2-ax*bz,nz2=ax*by2-ay*bx2,nl=Math.hypot(nx2,ny,nz2)||1;
  if(Math.abs((nx2*w.out.x+ny*w.out.y+nz2*w.out.z)/nl)<.9)continue;nw++;const o=new V(cx,cy,cz).addScaledVector(w.out,.15),t=hit(o,w.out,1.05,true);
  if(t<Infinity)f.push('a window behind the stair at '+at(new V(cx,cy,cz))+' ('+(t+.15).toFixed(2)+' m to it'+by()+')');}
 w.nw=nw;return f;}
const bad=[];for(const w of W){const f=walkOne(w);if(f.length)bad.push(w.name+': '+f.slice(0,3).join('; ')+(f.length>3?' (+'+(f.length-3)+')':''));}
/* the negatives: a post on a landing, and a window behind a flight, put into the first stair's mesh, are each caught */
const sum={minHead,maxRise,minSide,ns};const w0=W[0],box=(lx,ly,lz,sx,sy,sz,win)=>{const ids=[],c=[];for(const X of[-1,1])for(const Y of[-1,1])for(const Z of[-1,1])c.push(new V(lx+X*sx/2,ly+Y*sy/2,lz+Z*sz/2).applyMatrix4(w0.m));
 const F=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]];for(const t of F){const id=addTri(c[t[0]].clone(),c[t[1]].clone(),c[t[2]].clone(),win,-1);if(id>=0)ids.push(id);}return ids;};
const unbox=ids=>{for(const id of ids)T[id]=null;},lp=w0.w.pts,zb=w0.w.well[5]-.5;SRC[-1]='the negative';
const fi=lp.findIndex((p,i)=>i+1<lp.length&&lp[i+1][1]-p[1]>.5&&Math.abs(lp[i+1][2]-p[2])<1e-6&&lp[i+1][0]>p[0]),e2=lp[fi+2];
let ids=box(e2[0],e2[1]+1,e2[2],.12,2,.12,0);const negPost=walkOne(w0).some(s=>/blocked|headroom|floor/.test(s));unbox(ids);
ids=box((lp[fi][0]+lp[fi+1][0])/2,(lp[fi][1]+lp[fi+1][1])/2+1.2,zb-.01,.8,1.0,.005,1);const negWin=walkOne(w0).some(s=>/window behind/.test(s));unbox(ids);
const ok=!bad.length&&negPost&&negWin,nt=W.reduce((s,w)=>s+w.tops.length,0);
R.push({name:'atitlan-stair-walk',ok,detail:(bad.length?bad.length+' of ':'')+W.length+' roof stairs walked from the foot onto the roof ('+sum.ns+' steps of 0.1 m), '+nt+' roof tops reached across the deck ('+nc+' cells), '+W.reduce((s,w)=>s+w.nw,0)+' window faces clear of the stair; on the stairs headroom '+sum.minHead.toFixed(2)+' m at least, a rise of '+sum.maxRise.toFixed(2)+' m at most, shoulder room '+Math.min(sum.minSide,.6).toFixed(2)+' m at least; the negatives catch '+(negPost?'a post on a landing':'NOT a post on a landing')+' and '+(negWin?'a window behind a flight':'NOT a window behind a flight')+' ('+T.length+' triangles, '+Math.round(performance.now()-t0)+' ms)'+(bad.length?' | '+bad.slice(0,4).join(' | '):'')});
return R;}"""

# the Black Ninth camp kit's page (build.py --bandits; PLAN-BANDITS.md):
#   bandits-records  every house carries its record (G.userData.xbmod) and keeps every rule (XBMOD.validate), the opening rule among
#                    them (Travis, 2026-12-10: no black void doors or windows); the negative: a doorway left bare is caught
#   bandits-drawn    every frame (windbreak, hut, house, caves, hold), every standing and every stage is drawn somewhere
#   bandits-tower    the Tower of the Ninth Spoke stands on the tower plan, of the ninth Order (XB_ORDER), keeps the temples' rules,
#                    and XORDER.list still holds the eight
#   bandits-matlib   every kit-local family (xb*) is bound to its library set on this page
BANDITS_JS = r"""()=>{const R=[],Hs=[],Ts=[];if(typeof XBMOD==='undefined')return [{name:'bandits-records',ok:false,detail:'XBMOD missing (extra/88ze-xb-mod-record.js)'}];
 scene.traverse(o=>{const u=o.userData||{};if(u.xbmod)Hs.push(u.xbmod);if(u.xbtower&&u.xtemple)Ts.push(u.xtemple);});
 {const bad=[];for(const H of Hs){const v=XBMOD.validate(H);if(v.length)bad.push(H.id+': '+v[0]);}
  const h=Hs.find(H=>H.slots['F.0.0']);const neg=h?XBMOD.validate(Object.assign({},h,{slots:Object.assign({},h.slots,{'F.0.0':'bare_hole'})})).length>0:false;
  R.push({name:'bandits-records',ok:Hs.length>0&&!bad.length&&neg,detail:bad.length?bad.slice(0,4).join(' | '):Hs.length+' houses, every rule kept; the negative '+(neg?'catches a bare doorway':'FAILED')});}
 {const seen={};for(const H of Hs){seen['frame '+H.frame.kind]=1;seen['standing '+H.wealth]=1;seen['stage '+H.style.stage]=1;}
  const miss=['windbreak','hut','house','caves','hold'].map(k=>'frame '+k).concat(['raider','sworn','ninth'].map(k=>'standing '+k),XBMOD.STAGES.map(k=>'stage '+k)).filter(k=>!seen[k]);
  R.push({name:'bandits-drawn',ok:!miss.length,detail:miss.length?'not drawn: '+miss.join(', '):'every frame, standing and stage drawn'});}
 {const bad=[];for(const T of Ts){if(T.style.skin!=='basalt')bad.push(T.id+' skin '+T.style.skin);if(T.frame.kind!=='tower')bad.push(T.id+' plan '+T.frame.kind);if(T.frame.storeys!==9)bad.push(T.id+' storeys '+T.frame.storeys);{const M=id=>T.frame.masses.find(m=>m.id===id),sa=M('sanctum'),st=M('stair'),nv=M('nave');if(!(sa&&sa.w>=18))bad.push(T.id+' shaft '+(sa&&sa.w)+' m wide');if(st&&nv&&st.h>nv.h+.01)bad.push(T.id+' stair rises over the nave');}if(T.style.order!=='black')bad.push(T.id+' order '+T.style.order);
   const v=XTEMPLE.validate(T);if(v.length)bad.push(T.id+': '+v[0]);}
  if(XORDER.list.length!==8)bad.push('XORDER.list holds '+XORDER.list.length);
  R.push({name:'bandits-tower',ok:Ts.length>0&&!bad.length,detail:bad.length?bad.slice(0,4).join(' | '):Ts.length+' nine-storey towers of the ninth Order (shafts 18 m and more, no stair tower), every temple rule kept, '+Ts.map(T=>XTEMPLE.heights(T).crownTip.toFixed(1)).join(', ')+' m to the crown'});}
 {/* XB4: the interiors on, every standing house, the dojo and the range furnished, every residence rule kept, nothing dropped */
  const I=window._interiors||{},R0=window._xbRooms||[],keys=new Set(R0.map(r=>r.item.replace(/_(foothold|established|surge)(@.*)?$/,'').replace(/^(xt_hollow_.*)@.*$/,'$1'))),bad=[];
  if(!I.on)bad.push('the interiors are off');if((I.residenceFails||[]).length)bad.push(I.residenceFails.length+' residence fails: '+I.residenceFails[0]);
  if((I.dropped||[]).length)bad.push(I.dropped.length+' pieces dropped: '+I.dropped[0]);
  for(const k of['xb_dojo','xb_range_8','xt_hollow_xa_xb_tower#0','xb_works_stores','xb_works_forge','xb_works_kitchen','xb_works_stables'])if(!keys.has(k))bad.push(k+' not furnished');
  /* the tower hollow (88xd, the temples' opt-in): rooms on all nine storeys of the shaft, the nave and the gate hall */
  {const tw=R0.filter(r=>/^xt_hollow_xa_xb_tower#0@/.test(r.item)),lv=new Set(tw.filter(r=>/\.shaft\./.test(r.id)).map(r=>Math.round(r.y||0)));
   if(lv.size<9)bad.push('the tower shaft furnished on '+lv.size+' storeys (9)');if(!tw.some(r=>/\.nave$/.test(r.id))||!tw.some(r=>/\.gate$/.test(r.id)))bad.push('the tower nave or gate hall not furnished');}
  const empty=R0.filter(r=>!r.pieces);if(empty.length)bad.push(empty.length+' rooms empty: '+empty[0].id);
  R.push({name:'bandits-interiors',ok:!bad.length,detail:bad.length?bad.slice(0,4).join(' | '):I.houses+' hollow pieces, '+I.rooms+' rooms, '+I.pieces+' pieces, every residence kept'});}
 {const fam=Object.keys(MAT).filter(k=>/^xb[A-Z]/.test(k)),bad=fam.filter(k=>!MATLIB_BOUND[k]);
  R.push({name:'bandits-matlib',ok:fam.length===11&&!bad.length,detail:bad.length?'unbound: '+bad.join(', '):fam.length+' kit-local families bound'});}
return R;}"""

if __name__ == '__main__':
    if any(os.path.basename(a).startswith('xanadu-atitlan') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra='()=>[...(' + ATITLAN_JS + ')(),...(' + WALK_JS + ')()]')
    elif any(os.path.basename(a).startswith('xanadu-bandits') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra=BANDITS_JS)
    elif any(os.path.basename(a).startswith('xanadu-halls') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra=HALL_JS)
    elif any(os.path.basename(a).startswith('xanadu-temples') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra=TEMPLE_JS)
    else:
        sheet_verify.run('xanadu', census=True, extra=FORT_JS)
