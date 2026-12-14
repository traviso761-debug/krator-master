// ================================================================= ISLE DEMO — Tei Lete's cove drawn (PF-02): massing from the record
// [web] Draws what ISLE_ROVERS.make (48q-world-rovers.js) laid; it decides nothing (CLAUDE.md: a builder draws a record).
// At load the cove and its skiff post are made once and every record is registered in core/tags (KTAGS, build
// 'isle-demo:rovers': the cove a landmark, its houses and pieces its children, the post a landmark with its tents), and the
// world keeps its flora and floor off the strand and the post's ground (WORLD.clearHook, chained after the camps'). Drawn as
// massing within FAR of the camera: each house a box on its piles' height with a Kautoan spire, each piece its box, each hull
// a long low box on the water by its berth, the creek a strip of water up the berths. The kit's own pieces
// (kits/islanders/extra/88t, dist/islanders-rovers.html) need the Islanders bundle to carry ISMOD and KRMOD: the next step.
// window._rovers holds the cove's counts, its errors and the checks verify.py reads.
var ROVERS_DRAW;LATE.push(()=>{ROVERS_DRAW=(function(){'use strict';
const scene=HOST.scene,camera=HOST.camera,FAR=12000;
const S={cove:null,posts:0,records:0,errors:[],ms:0,shown:false};
const t0=performance.now();
let M;try{M=ISLE_ROVERS.make();}catch(e){reportErr('rovers: '+(e.stack||e));M={cove:null,posts:[],errors:[String(e&&e.message||e)]};}
S.errors=M.errors.slice();
const H=(x,z)=>WORLD.H(x,z),Wl=(x,z)=>WORLD.water(x,z);
const TAGS=KTAGS.create({build:'isle-demo:rovers'});
const items=[],clear=[];   /* items: {x, y, z, ry, w, d, h, kind}; clear: oriented boxes kept off the flora */
const C=M.cove;
if(C){const R=C.cove,ax=R.spine.axis,sd=[-ax[1],ax[0]],wid=R.spine.width,yaw=Math.atan2(ax[0],ax[1]);
 const along=(s,l)=>[R.spine.from[0]+ax[0]*s+sd[0]*l,R.spine.from[1]+ax[1]*s+sd[1]*l];
 const base=TAGS.add({class:'landmark',kind:'camp',key:ISLE_ROVERS.SPEC.id,name:ISLE_ROVERS.SPEC.name,at:[C.site.x,H(C.site.x,C.site.z),C.site.z],r:R.spine.length/2+30,h:20,
  tags:{culture:'islander',types:['military','dwelling-multi'],role:'pirate cove'},note:'the Red Tails\' cove (PF-02, kits/islanders/PLAN-SEA-ROVERS.md): '+R.census.total+' rovers, '+C.houses.length+' houses, '+R.berths.length+' hulls'});
 const put=(kind,p,ry,w,d,h,key,types)=>{const y=Math.max(H(p[0],p[1]),Wl(p[0],p[1]));items.push({x:p[0],y,z:p[1],ry,w,d,h,kind});
  TAGS.child(base.id,{class:'building',key,at:[p[0],y,p[1]],ry,size:[w,d,h],tags:{culture:'islander',types}});S.records++;};
 /* the pieces beside the walkway, as the sheet lays them (88t krCoveDraw): the sides in turn, the careening spit on the creek's */
 let turn=1;const KT={kr_chart_house:['military'],kr_store:['industry'],kr_cage:['military'],kr_tar_works:['industry'],kr_pass_boom:['military'],kr_offering_raft:['religious'],kr_careen:['industry'],kr_ancestor:['religious']};
 for(const sl of R.slots){if(!sl.at||sl.at.side===2)continue;const f=sl.fill;if(!f||f.fill!=='piece'||!KT[f.key])continue;
  const P0=KRMOD.PIECES[f.key],sm=(sl.at.s0+sl.at.s1)/2;
  if(sl.kind==='gate'||sl.kind==='tribute'){put('afloat',along(sm,-wid/2-3),yaw+Math.PI/2,P0.w,P0.d,P0.h,f.key,KT[f.key]);continue;}
  const sg=f.key==='kr_careen'?-1:(turn=-turn);put('piece',along(sm,sg*(P0.w/2+1.5)),yaw+(sg>0?-Math.PI/2:Math.PI/2),P0.w,P0.d,P0.h,f.key,KT[f.key]);}
 /* the houses: the kapitan's at the boss slot, the rest in two rows along the walkway */
 const hb=H0=>[H0.frame.bx+2,H0.frame.bz+2,H0.frame.fy+H0.frame.wallH+(H0.frame.roof&&H0.frame.roof.h!=null?H0.frame.roof.h:4)];
 const boss=R.slots.find(s=>s.kind==='boss').at,K0=C.houses[0];
 if(K0){const b=hb(K0);put('house',along((boss.s0+boss.s1)/2,0),yaw+Math.PI,b[0],b[1],b[2],'kr-mod-kapitan',['dwelling-single']);}
 const beds=R.slots.find(s=>s.kind==='beds').at,rest=C.houses.slice(1);let s0=beds.s0;
 rest.forEach((Hh,i)=>{const b=hb(Hh),l=(i%2?1:-1)*(Hh.lot.w/2+3);put('house',along(s0+Hh.lot.d/2,l),yaw+(i%2?-Math.PI/2:Math.PI/2),b[0],b[1],b[2],'kr-mod-'+Hh.kr.standing,[Hh.kr.standing==='oar'?'dwelling-multi':'dwelling-single']);
  if(i%2)s0+=Math.max(Hh.lot.d,rest[i-1].lot.d);});
 /* the hulls by their berths, on the creek beside the strand */
 R.berths.forEach((bt,i)=>{const h=C.hulls[i];if(!h)return;const L=(bt.s1-bt.s0)-2;items.push({x:0,y:0,z:0,kind:'hull',at:along((bt.s0+bt.s1)/2,-wid/2-3),ry:yaw,w:L>4?3.2:2,d:Math.max(4,L),h:1.4});});
 const mt=R.slots.find(s=>s.kind==='mounts').at;S.creek={s0:-20,s1:mt.s1,l:-wid/2-3,w:14};
 S.cove={x:C.site.x,z:C.site.z,axis:ax,length:R.spine.length,census:R.census.total,houses:C.houses.length,berths:R.berths.length,faults:C.faults.length};
 clear.push({c:along(R.spine.length/2,-6),ax,hw:wid/2+24,hl:R.spine.length/2+30});}
for(const p of M.posts){if(p.error||!p.camp)continue;S.posts++;
 const b=TAGS.add({class:'landmark',kind:'camp',key:p.id,name:'Tei Lete skiff post',at:[p.site.x,H(p.site.x,p.site.z),p.site.z],r:40,h:6,
  tags:{culture:'islander',types:['military'],role:'skiff post'},note:'a skiff post of the Red Tails: '+p.census.people.length+' people watching the way into the cove'});
 for(const r of p.camp.records||[]){const y=H(r.x,r.z);items.push({x:r.x,y,z:r.z,ry:r.ry||0,w:r.w||3,d:r.d||3,h:r.h||2,kind:'post'});
  TAGS.child(b.id,{class:'building',key:r.key,at:[r.x,y,r.z],ry:r.ry||0,size:[r.w||3,r.d||3,r.h||2],tags:{culture:'islander',types:['military']}});S.records++;}
 clear.push({c:[p.site.x,p.site.z],ax:[0,1],hw:45,hl:45});}
const prevClear=WORLD.clearHook;
WORLD.clearHook=(x,z)=>{if(prevClear&&prevClear(x,z))return true;
 for(const q of clear){const dx=x-q.c[0],dz=z-q.c[1],a=dx*q.ax[0]+dz*q.ax[1],l=-dx*q.ax[1]+dz*q.ax[0];if(Math.abs(a)<=q.hl&&Math.abs(l)<=q.hw)return true;}
 return false;};
/* ---------------------------------------------------------------- the massing */
const boxG=new THREE.BoxGeometry(1,1,1).translate(0,.5,0),coneG=new THREE.ConeGeometry(.5,1,8).translate(0,.5,0);
const wallM=new THREE.MeshLambertMaterial({color:0xb89a6a}),thatchM=new THREE.MeshLambertMaterial({color:0xc8a868}),hullM=new THREE.MeshLambertMaterial({color:0x5a3a24}),
 waterM=new THREE.MeshLambertMaterial({color:0x2a7a7a,transparent:true,opacity:.85}),postM=new THREE.MeshLambertMaterial({color:0xa08860});
let G=null;const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v3=new THREE.Vector3(),sc=new THREE.Vector3();
function build(){G=new THREE.Group();G.name='rovers massing';const o=C?C.site:{x:0,z:0};
 const L=items.filter(i=>i.kind!=='hull'),Hl=items.filter(i=>i.kind==='hull'),Hs=items.filter(i=>i.kind==='house');
 const im=new THREE.InstancedMesh(boxG,wallM,Math.max(1,L.length));L.forEach((r,i)=>{q.setFromEuler(e.set(0,r.ry,0));im.setMatrixAt(i,m4.compose(v3.set(r.x-o.x,r.y,r.z-o.z),q,sc.set(r.w,r.kind==='house'?r.h*.55:r.h,r.d)));});im.count=L.length;
 const sp=new THREE.InstancedMesh(coneG,thatchM,Math.max(1,Hs.length));Hs.forEach((r,i)=>{q.setFromEuler(e.set(0,r.ry,0));sp.setMatrixAt(i,m4.compose(v3.set(r.x-o.x,r.y+r.h*.55,r.z-o.z),q,sc.set(r.w*1.1,r.h*.45,r.d*1.1)));});sp.count=Hs.length;
 const hu=new THREE.InstancedMesh(boxG,hullM,Math.max(1,Hl.length));Hl.forEach((r,i)=>{q.setFromEuler(e.set(0,r.ry,0));hu.setMatrixAt(i,m4.compose(v3.set(r.at[0]-o.x,Math.max(Wl(r.at[0],r.at[1]),H(r.at[0],r.at[1]))-.4,r.at[1]-o.z),q,sc.set(r.w,r.h,r.d)));});hu.count=Hl.length;
 G.add(im,sp,hu);
 if(C&&S.creek){const R=C.cove,ax=R.spine.axis,sd=[-ax[1],ax[0]],len=S.creek.s1-S.creek.s0,sm=(S.creek.s0+S.creek.s1)/2;
  const cx=R.spine.from[0]+ax[0]*sm+sd[0]*S.creek.l,cz=R.spine.from[1]+ax[1]*sm+sd[1]*S.creek.l,wy=Math.max(Wl(C.site.x-ax[0]*40,C.site.z-ax[1]*40),H(cx,cz));   /* the creek's strip over the flat: the land not cut yet (owed) */
  const cm=new THREE.Mesh(new THREE.PlaneGeometry(S.creek.w,len).rotateX(-Math.PI/2),waterM);cm.position.set(cx-o.x,wy+.05,cz-o.z);cm.rotation.y=Math.atan2(ax[0],ax[1]);G.add(cm);}
 G.position.set(o.x,0,o.z);scene.add(G);}
function update(){if(!C)return;const P=camera.position,d=Math.hypot(P.x-C.site.x,P.z-C.site.z),on=d<FAR;
 if(on&&!G)build();if(G)G.visible=on;S.shown=on;}
HOST.TICKS.push(()=>update());
S.ms=Math.round(performance.now()-t0);
/* the checks verify.py reads: the cove laid with no fault, every house and piece on dry ground at the bay's head and kept
   clear of flora, the berths one a hull, the post pitched and its people 8 to 16, every tag known; neg 'clear' reads the
   ground with the cove's clearing off (its places then carry flora: the check must fail) */
function checks(neg){const bad=[];
 if(!C)bad.push('no cove: '+S.errors.join('; '));
 else{if(C.faults.length)bad.push(C.faults.slice(0,3).join('; '));
  const v=KCAMP.pirateCove.validate(C.cove);if(v.length)bad.push('contract: '+v.slice(0,3).join('; '));
  const wet=items.filter(i=>i.kind!=='hull'&&i.kind!=='afloat'&&!ISLE_ROVERS.land(i.x,i.z)).length;if(wet)bad.push(wet+' houses or pieces off dry ground');   /* the boom and the raft lie on the water by the contract */
  if(C.cove.berths.length!==C.hulls.length)bad.push(C.cove.berths.length+' berths for '+C.hulls.length+' hulls');
  const clr=neg==='clear'?prevClear:WORLD.clearHook,kept=items.filter(i=>i.kind!=='hull'&&i.kind!=='afloat'&&!(clr&&clr(i.x,i.z))).length;if(kept)bad.push(kept+' of its places not kept clear of flora');}
 if(!S.posts)bad.push('no skiff post pitched');
 for(const p of M.posts){if(p.error)continue;const n=p.census.people.length;if(n<8||n>16)bad.push(p.id+': '+n+' people');}
 const A=TAGS.audit();if(A.unknown)bad.push(A.unknown+' unknown tag values');
 return [{name:'the Red Tails cove: laid whole on a low shore, on dry ground, cleared, its skiff post pitched, tagged',ok:!bad.length,
  detail:bad.length?bad.join('; '):'cove at '+Math.round(C.site.x)+','+Math.round(C.site.z)+': '+S.cove.census+' rovers, '+S.cove.houses+' houses, '+S.cove.berths+' hulls, strand '+Math.round(S.cove.length)+' m; '+
   S.posts+' skiff post ('+M.posts.filter(p=>!p.error).map(p=>p.id+' '+p.census.people.length+' people').join(', ')+'); '+S.records+' records'}];}
window._rovers={S,M,items,update,tags:TAGS,checks};
return window._rovers;})();});
