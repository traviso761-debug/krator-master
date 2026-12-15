// tools/asbuilt/adapters/xanadu.base.js: the shared part of the adapters for pages built on Xanadu's (settlements/xanadu
// build.py and its --kit targets). An adapter names it with `// asbuilt-base: xanadu` (asbuilt.py puts this file before it)
// and sets window.ASBUILT_XA = {name, trigger(), lots(), unitName(building, rooms), keepBuilding(id)} before it.
// The rooms come from what xanadu.init.js kept while the page built, and from the page's own lots:
//   __ASB_SETS   the interiors sets' buildings (89y: Erewhon's citadel, the Tempest's wards): world metres
//   O.lots()     the Qiblai kit's building types (89q5s qnIxType: planBuilding in the type's own frame) as each page placed them:
//                [{unit, key, plan, G}], G's world matrix turning the type's rooms into the world
//   __ASB_ROOMS  every furnishRoom call (its pieces; a room no set and no lot holds is a world room: a sheet's QB_ROOMS)
// The walls are the kit's items in the chunk groups ('chunk:<i,j>', 'chunk:landmark', 'chunk:world') and the types' groups,
// never their LOD copies; glow cards, decals and the doorway portals (MeshBasicMaterial) are not walls.
(function(){'use strict';
const O=window.ASBUILT_XA||{},R3=v=>Math.round(v*1000)/1000;
/* a stair's planner id against the rooms' ids (N7's fixture, kits/interiors/tests/test-asbuilt-probe.js): planBuilding names a type's
   rooms 'local.<type>.<building>.<room>' and an instance prefixes them ('iziz.<key>.<n>.'), so the id is matched exactly, else by
   its end after a dot (never mid-word: '.hall.b1' is not the end of 'xhall.b1') */
const idEnd=(ids,x)=>{if(ids.includes(x))return x;const t='.'+String(x).replace(/^local\./,'');return ids.find(s=>s.endsWith(t))||null;};
window.ASBUILT_IDEND=idEnd;
let ROOMS=null,UNITS=null;const PIECES={},STAIRS=[];
// a planned stair's footprint in the world (K5: the probe leaves a room's own stair out of "shell inside"): centre +- run/2
// along dir, +- w/2 across, through xf (the lot's pose)
function addStair(S,xf){if(!S||!S.centre)return;const d=S.dir||[1,0],l=Math.hypot(d[0],d[1])||1,u=[d[0]/l,d[1]/l],v=[-u[1],u[0]],hr=(S.run||0)/2,hw=(S.w||1)/2;
 const poly=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>{const q=xf(S.centre[0]+u[0]*hr*a+v[0]*hw*b,S.y0,S.centre[1]+u[1]*hr*a+v[1]*hw*b);return [R3(q[0]),R3(q[2])];});
 const y0=xf(S.centre[0],S.y0,S.centre[1])[1],y1=xf(S.centre[0],S.y1==null?S.y0+3:S.y1,S.centre[1])[1];STAIRS.push({poly,y0:R3(Math.min(y0,y1)),y1:R3(Math.max(y0,y1))});}
const OUT=/court|garden|yard|terrace|roof|pool|precinct|parterre|orchard|cloister|kora|bench|balcony|loggia_open/i,STAIR=/stair|ramp|ladder/i;
let LEAFG=null;
function leafGeos(){if(LEAFG)return LEAFG;LEAFG=new Set();const K=typeof KIT!=='undefined'?KIT:null,other=new Set();
 if(K&&K.defs)for(const k in K.defs){const g=K.defs[k]&&K.defs[k].geo;if(!g)continue;if(/^vDoor(Leaf|Glass|Hw)/.test(k))LEAFG.add(g);else other.add(g);}
 other.forEach(g=>LEAFG.delete(g));return LEAFG;}   /* a geometry other items share (the kit's unit box) is no leaf's */
// the wall between two rooms: a door's distance to its target room's outline (rooms on their inner wall faces: the Pleasure
// Dome's 0.64 m walls; rooms sharing a wall line read 0). probe.js steps d.gap past the door before it asks who claims it
function edgeDist(P,x,z){let b=1e9;for(let i=0;i<P.length;i++){const a=P[i],c=P[(i+1)%P.length],ex=c[0]-a[0],ez=c[1]-a[1],l=ex*ex+ez*ez||1;
 const s=Math.max(0,Math.min(1,((x-a[0])*ex+(z-a[1])*ez)/l));b=Math.min(b,Math.hypot(a[0]+ex*s-x,a[1]+ez*s-z));}return b;}
function poseOf(o){let p=o;while(p){if(/^(chunk:|interior)/.test(p.name||''))return p.name;p=p.parent;}return null;}
// a room's id: its unit and the planner id's last two parts; a set whose wards repeat a building (Tempest's mirrored
// wards: e.stable north and south) gives the same id twice, so a repeat is numbered (~2, ~3), the sheets and pieces kept apart
const IDS={};
function add(list,unit,building,r,xf,pieces,label){let id=(unit+':'+String(r.id).split('.').slice(-2).join('.')).replace(/^:/,'');
 if(IDS[id]){IDS[id]++;id+='~'+IDS[id];}else IDS[id]=1;
 const P=r.poly.map(([x,z])=>xf(x,r.y,z)),y=P.length?P[0][1]:r.y;
 const room={id,name:(r.name||r.kind||'').replace(/^xc_|^qb_/,'').replace(/_/g,' '),use:r.kind,building,unit,drawn:true,y:R3(y),h:r.h,
  poly:P.map(p=>[R3(p[0]),R3(p[2])]),circle:null,box:null,doors:[],area:null,furnish:true,outdoor:OUT.test(r.kind||''),roof:false,
  stair:STAIR.test(r.kind||'')||STAIR.test(r.id||''),sheet:'',storey:r.level||0,tier:null,_src:r.id};
 let a=0;for(let i=0,j=room.poly.length-1;i<room.poly.length;j=i++)a+=(room.poly[j][0]+room.poly[i][0])*(room.poly[j][1]-room.poly[i][1]);room.area=R3(Math.abs(a)/2);
 room._doors=r.doors.map(d=>{const q=xf(d.at[0],r.y,d.at[1]);return {x:R3(q[0]),z:R3(q[2]),w:d.w,to:d.to};});
 PIECES[id]=pieces?pieces.map(p=>{const q=xf(p.x,p.y,p.z);return {key:p.key,x:R3(q[0]),y:R3(q[1]),z:R3(q[2]),ry:p.ry};}):null;
 list.push(room);return room;}
function build(){if(ROOMS)return;if(O.trigger&&!O._t){O._t=1;O.trigger();}ROOMS=[];const byBuilding={},rooms=window.__ASB_ROOMS||[],pz={};rooms.forEach(e=>{pz[e.room.id]=e.pieces;});
 const used=new Set(),keep=O.keepBuilding||(()=>true),ident=(x,y,z)=>[x,y,z];
 const push=(b,list)=>{(byBuilding[b]=byBuilding[b]||[]).push(...list);};
 // the sets' buildings (world)
 const nth={};(window.__ASB_SETS||[]).forEach(S=>{if(!keep(S.key))return;const i=nth[S.key]=(nth[S.key]==null?0:nth[S.key]+1),b=S.key+(i?'.'+i:'');const u=b.replace(/^xa_(cit_)?/,'');const L=[];
  S.rooms.forEach(r=>{used.add(r.id);add(L,u,S.key,r,ident,S.plans[r.id]||pz[r.id]||null);});(S.stairs||[]).forEach(st=>addStair(st,ident));push(u,L);});
 // the Qiblai kit's building types on their lots (89q5s qnIxType): O.lots() gives each placed one as {unit, key, plan (its
 // planBuilding result, in the type's frame), G (the group the page placed: its world matrix is the lot's pose)}
 scene.updateMatrixWorld(true);
 (O.lots?O.lots():[]).forEach(Lt=>{if(!Lt||!Lt.plan||!Lt.G||!keep(Lt.key))return;Lt.G.updateMatrixWorld(true);
  const M=Lt.G.matrixWorld.clone(),v=new THREE.Vector3(),xf=(x,y,z)=>{v.set(x,y,z).applyMatrix4(M);return [v.x,v.y,v.z];},L=[];
  Lt.plan.rooms.forEach(r=>{used.add(r.id);add(L,Lt.unit,Lt.key,{id:r.id,kind:r.kind,name:r.name,y:r.y,h:r.h,level:r.level,poly:r.poly,
   doors:(r.doors||[]).map(d=>({at:d.at,w:d.w,to:d.to}))},xf,pz[r.id]||null);});(Lt.plan.stairs||[]).forEach(st=>addStair(st,xf));push(Lt.unit,L);});
 // the world rooms no set and no type holds (a sheet's recorded rooms)
 rooms.forEach(e=>{const r=e.room;if(used.has(r.id)||/^qiblai\.type\./.test(r.id)||!keep(r.building))return;used.add(r.id);
  const u=String(r.building||'rooms').replace(/^qiblai\.|^xa\.\d+\./,'').replace(/^qb_|^xa_/,'');push(u,[]);add(byBuilding[u],u,r.building,r,ident,e.pieces);});
 // doors: a door to another room of the same building by its planner id, a street door out
 Object.keys(byBuilding).forEach(u=>{const L=byBuilding[u],bySrc={};L.forEach(r=>{bySrc[r._src]=r;});
  L.forEach(r=>{r.doors=r._doors.map((d,i)=>{const t=bySrc[d.to],out=!t,e={id:r.id+'>'+(out?'out':t.id.split(':').pop())+(i?'#'+i:''),x:d.x,z:d.z,w:d.w,to:out?'outside':t.id,out};
   if(t){const g=edgeDist(t.poly,d.x,d.z);if(g>.05&&g<1.5)e.gap=R3(g);}return e;});delete r._doors;});
  // the plan's stairs (xanadu.init.js __ASB_STAIRS: [lower, upper] planner ids) as links, both rooms of this building
  // planBuilding names a type's rooms 'local.<type>.<building>.<room>'; an instance prefixes them ('iziz.<key>.<n>.'): matched by the id's end
  const srcs=Object.keys(bySrc),find=x=>{const k=idEnd(srcs,x);return k?bySrc[k]:null;};
  (window.__ASB_STAIRS||[]).forEach(([a,b])=>{const A=find(a),B=find(b);if(!A||!B)return;(A.links=A.links||[]).includes(B.id)||A.links.push(B.id);(B.links=B.links||[]).includes(A.id)||B.links.push(A.id);});
  ROOMS.push(...L);});
 UNITS=Object.keys(byBuilding).filter(u=>byBuilding[u].length).map(u=>{const L=byBuilding[u];let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const ys=[];
  L.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});ys.push(r.y);});
  ys.sort((a,b)=>a-b);const lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
  return {id:u,name:(O.unitName&&O.unitName(u,L))||u,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:lv.map((y,j)=>({y,name:j?'storey '+(j+1):'ground'})),...(O.onlyLevels?{onlyLevels:true}:{})};});
 // O.extraRooms(): room records a page keeps outside the interiors sets (Torus's arcology decks), {rooms, pieces by room id};
 // their units come from O.extraUnits
 if(O.extraRooms){const X=O.extraRooms();X.rooms.forEach(r=>ROOMS.push(r));Object.assign(PIECES,X.pieces||{});}
 walkStairs();}
/* the stairs a page registers in core/walk (KWALK.strip with 'stair' in its tag or name: a = [x, z, y] its foot, b its top) join
   the room its foot stands in to the room its top lands in: Jimjam's storeys (90-jj-interiors) are joined only so. A room is
   one whose floor is within 0.6 m of the end's height and whose outline holds the end, or comes within 1 m of it (the
   smallest such room). O.walkStairs === false turns it off. */
function walkStairs(){if(O.walkStairs===false||typeof KWALK==='undefined'||!KWALK||!KWALK.floors)return;
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const near=(P,x,z)=>{let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;P.forEach(([a,b])=>{x0=Math.min(x0,a);x1=Math.max(x1,a);z0=Math.min(z0,b);z1=Math.max(z1,b);});return Math.hypot(Math.max(0,x0-x,x-x1),Math.max(0,z0-z,z-z1));};
 const at=(x,z,y)=>{let best=null,ba=1e18;ROOMS.forEach(r=>{if(!r.poly||!r.poly.length||Math.abs(r.y-y)>.6)return;const d=inPoly(r.poly,x,z)?0:near(r.poly,x,z);if(d>1)return;const a=(r.area||0)+d*1e6;if(a<ba){ba=a;best=r;}});return best;};
 let n=0;KWALK.floors.forEach(f=>{if(f.kind!=='strip'||!/stair/i.test((f.tag||'')+' '+(f.name||'')))return;const A=at(f.a[0],f.a[1],f.a[2]),B=at(f.b[0],f.b[1],f.b[2]);
  if(!A||!B||A===B)return;(A.links=A.links||[]).includes(B.id)||A.links.push(B.id);(B.links=B.links||[]).includes(A.id)||B.links.push(A.id);n++;});
 window.__ASB_WALKSTAIRS=n;}
/* O.classify === 'generic': a page whose walls are not in Xanadu's chunk groups (Jimjam, the Dalab set, the Highlands kit):
   every mesh is a wall but furniture (a name or userData saying so, up the parents), door leaves (core/door), glow cards,
   sprites and points, the ground, people, flora and LOD copies (vassal-palace.js's rule without its kit lookup) */
const furnUp=o=>{let p=o;while(p){const u=p.userData||{};if(/furnit|ixf|^qiblai-interiors/i.test(p.name||'')||u.furniture||u.kind==='furniture'||u['class']==='furniture'||/^Furniture/.test(u.inspectLabel||''))return true;p=p.parent;}return false;};
const GENERIC={classify(o,f){if(f.furniture||f.probeSkip||f.biome||f.people||f.lodCopy||furnUp(o))return null;if(f.isGround)return 'ground';
  if(/^door leaves|doorleaf|door_leaf/i.test(o.name||''))return null;
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};
if(O.classify==='generic'){O.classify=GENERIC.classify;if(!O.snapKeep)O.snapKeep=GENERIC.snapKeep;}
window.ASBUILT_ADAPTER={name:O.name||'a page on Xanadu\'s',
 // O.extraUnits(): units with no room records of their own (a page's hand-planned landmarks: their storeys read for the drawn
 // volume alone); O.classify / O.snapKeep: a page whose walls are not in the chunk and interior groups
 units(){if(O.trigger&&!O._t){O._t=1;O.trigger();}build();if(O.extraUnits&&!O._x){O._x=1;UNITS.push(...O.extraUnits());}return UNITS;},
 rooms(){build();return ROOMS;},
 pieces(id){build();return PIECES[id]||null;},
 stairs(){build();return STAIRS.concat(O.extraStairs?O.extraStairs():[]);},
 shouldFurnish(r){return r.furnish!==false&&!r.outdoor&&!r.stair;},
 showFloor(){},   // these pages have no cutaway: the picture's camera stands at the storey and sees what is under it
 prepare(){return null;},
 // O.indexHidden: index meshes hidden at the time (Opal Ford's town chunks are shown only near the camera; probe.js flags)
 indexHidden:!!O.indexHidden,
 // a label for the findings: the mesh's own name, else its material's, with the group it stands in
 // an unnamed mesh (the generic pages' merged buildings) says what it can: its nearest named parent, its material's colour and
 // its drawn size (w x h x d m), so a review can tell a step, an eave or a leaf from a wall
 label(o){const m=Array.isArray(o.material)?o.material[0]:o.material,n=o.name||(m&&m.name)||(m&&m.userData&&m.userData.kmat)||'';
  if(n)return n+' in '+(poseOf(o)||'?');
  // a kit's one InstancedMesh per item (kbake: KIT.meshes[name]) is named by its item
  try{if(typeof KIT!=='undefined'&&KIT&&KIT.meshes){if(!window.__ASB_KITNAME){window.__ASB_KITNAME=new Map();for(const k in KIT.meshes)window.__ASB_KITNAME.set(KIT.meshes[k],k);}
   const k=window.__ASB_KITNAME.get(o);if(k)return 'kit '+k+' in '+(poseOf(o)||'?');}}catch(e){}
  let p=o.parent;while(p&&!p.name)p=p.parent;const g=o.geometry;let sz='';
  try{if(!g.boundingBox)g.computeBoundingBox();const s=g.boundingBox.getSize(new THREE.Vector3()),w=new THREE.Vector3();o.getWorldScale(w);
   sz=' '+[s.x*w.x,s.y*w.y,s.z*w.z].map(v=>Math.abs(v).toFixed(1)).join('x');}catch(e){}
  return 'mesh'+(m&&m.color?' #'+m.color.getHexString():'')+sz+' under '+(p?p.name:'?')+' in '+(poseOf(o)||'?');},
 // core/door's leaves ('door leaves <style>', 30-core-door-leaf.js) are unlocked doors: shut in the picture, open to a walker
 classify(o,f){if(O.classify)return O.classify(o,f);if(f.furniture||f.biome||f.lodCopy||f.people)return null;if(f.isGround)return 'ground';if(f.probeSkip)return null;
  if(/^door leaves/.test(o.name||''))return null;
  // the kit's own leaves (69e5 IZDOOR: the items vDoorLeaf, vDoorGlass, vDoorHw and their styles), drawn shut in their
  // doorways and unlocked: unnamed InstancedMeshes, known by their item's geometry (the Tempest's 90 back doors, K5)
  if(leafGeos().has(o.geometry))return null;
  const g=poseOf(o);if(!g)return null;let p=o;while(p){if(/^furniture|qiblai-interiors/.test(p.name||'')||/^Furniture/.test((p.userData&&p.userData.inspectLabel)||''))return null;p=p.parent;}
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&m.type==='MeshBasicMaterial')return null;return 'arch';},
 snapKeep(o,f){if(O.snapKeep)return O.snapKeep(o,f);if(f.lodCopy||f.biome||f.people)return false;if(f.isGround||f.furniture)return true;let p=o;while(p){if(/^(chunk:|interior|furniture|qiblai-interiors)/.test(p.name||''))return true;p=p.parent;}return false;}};
})();
