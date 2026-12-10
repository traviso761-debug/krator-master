// tools/asbuilt/adapters/ancients.js: the Ancients kit's pages with interiors (kits/ancients build.py INTERIOR_TARGETS: Arckibuz,
// Theodiga today, Stonebow, Arcodiga, the interiors row). The interiors pass (src/8zz-interiors.js: AIK.sites) plans each site
// once on kits/ancients-interiors' plates and keeps it: site.plan.buildings[].storeys[].rooms, each {id, kind, poly | ring
// {cx, cz, r0(theta), r1(theta)}, y, h, level, doors [{at, w, to}], furnish, building}, in the row's frame (world = gx + x,
// y, gz + z; the rows are not turned); a door's `to` is a corridor's id or 'street'. The pieces are KFURN's records (site.recs,
// world). The partitions are kit instances baked at load (KIT.meshes.aiPartW / aiPartR); the furniture is drawn when a site
// is opened (aikDraw, probeSkip), and the probe reads the records. A town site (Theodiga today's quarters, type 'town') is
// drawn one quarter at a time and disposed on the next (8zz2): it is left out here (its walls are not in the scene at once).
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;const PIECES={};
const OUT=/court|deck|terrace|roof|yard|garden|plaza|balcony|street/i,STAIR=/stair|lift|shaft|ramp|ladder|flight/i;
const val=(f,a)=>typeof f==='function'?f(a):f;
function ringPoly(R,ox,oz){const n=48,P=[];for(let i=0;i<=n;i++){const a=i/n*Math.PI*2,r=val(R.r1,a);P.push([ox+R.cx+r*Math.cos(a),oz+R.cz+r*Math.sin(a)]);}
 for(let i=n;i>=0;i--){const a=i/n*Math.PI*2,r=val(R.r0,a);if(r>.05)P.push([ox+R.cx+r*Math.cos(a),oz+R.cz+r*Math.sin(a)]);}return P;}
// Theodiga today's town (8zz2): aikDraw keeps one quarter at a time, letting the last one go (its geometry disposed, its group
// taken out of the scene). Each quarter is drawn in turn, its furniture batch dropped (the pieces are read from the records),
// its walls and floors kept; then every quarter's group goes back into the scene (a disposed geometry keeps its arrays: the
// probe reads them, and three.js uploads them again to draw the pictures).
let TOWN=false;
function drawTown(){if(TOWN)return;TOWN=true;if(typeof aikDraw!=='function')return;const keep=[];
 AIK.sites.forEach(S=>{if(!S.town)return;try{const g=aikDraw(S);if(!g)return;
  g.children.slice(1).forEach(c=>g.remove(c));   /* children[0] is the walls' and floors' group; the rest the furniture batch */
  g.userData.asbuiltTown=S.id;keep.push(g);}catch(e){console.warn('asbuilt town',S.id,e);}});
 keep.forEach(g=>{if(!g.parent)scene.add(g);g.visible=true;g.traverse(o=>{o.visible=true;});});
 scene.updateMatrixWorld(true);}
function townRooms(S,ox,oz){const L=[];(S.town.buildings||[]).forEach(B=>(B.storeys||[]).forEach(St=>(St.rooms||[]).forEach(r=>{
  if(!r.poly||r.poly.length<3)return;L.push({B,St,r});})));return L;}
function dSeg(px,pz,a,b){const dx=b[0]-a[0],dz=b[1]-a[1],l=dx*dx+dz*dz;let t=l?((px-a[0])*dx+(pz-a[1])*dz)/l:0;t=Math.max(0,Math.min(1,t));return Math.hypot(px-a[0]-t*dx,pz-a[1]-t*dz);}
function dPoly(px,pz,P){let d=1e9;for(let i=0,j=P.length-1;i<P.length;j=i++)d=Math.min(d,dSeg(px,pz,P[j],P[i]));return d;}
function build(){if(ROOMS)return;drawTown();ROOMS=[];UNITS=[];
 // the town's quarters: rooms from the plan (row frame), doors to the room beside them on the same storey or out
 AIK.sites.forEach(S=>{if(!S.town)return;const ox=S.gx||0,oz=S.gz||0,u=S.id.replace(/\//g,'.'),mine=[];
  townRooms(S,ox,oz).forEach(({B,St,r})=>{const P=r.poly.map(q=>[R3(ox+q[0]),R3(oz+q[1])]);let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);
   mine.push({id:u+':'+r.id,name:(r.planned||r.kind||'room'),use:r.kind,building:B.name||B.id,unit:u,drawn:true,y:R3(r.y!=null?r.y:St.y),h:R3(r.h||St.h||3),
    poly:P,circle:null,box:null,doors:[],area:R3(Math.abs(a)/2),furnish:!/corridor|hall_way|stair|landing/.test(r.kind||''),outdoor:OUT.test(r.kind||''),roof:false,
    stair:STAIR.test(r.kind||''),sheet:'',storey:St.level!=null?St.level:0,tier:null,_r:r,_src:r.id});});
  mine.forEach(room=>{room.doors=(room._r.doors||[]).map((d,j)=>{const x=ox+d.at[0],z=oz+d.at[1];
   const t=mine.find(q=>q!==room&&Math.abs(q.y-room.y)<.6&&dPoly(x,z,q.poly)<.8);
   return {id:room.id+'>'+(t?t._src.split('.').pop():'out')+(j?'#'+j:''),x:R3(x),z:R3(z),w:d.w,to:t?t.id:'outside',out:!t};});});
  const by={};(S.recs||[]).forEach(p=>{(by[p.room]=by[p.room]||[]).push({key:p.key,x:R3(p.x),y:R3(p.y),z:R3(p.z),ry:p.ry||0});});
  mine.forEach(room=>{PIECES[room.id]=room.furnish?(by[room._src]||[]):null;delete room._r;delete room._src;});
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const ys=[];mine.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});ys.push(r.y);});
  ys.sort((a,b)=>a-b);const lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
  UNITS.push({id:u,name:S.name||u,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:lv.map((y,j)=>({y,name:j?'storey '+(j+1):'ground'}))});});
 AIK.sites.forEach(S=>{if(S.type==='town'||!S.plan||!S.plan.buildings)return;const ox=S.gx||0,oz=S.gz||0,u=S.id.replace(/\//g,'.'),mine=[],byId={};
  S.plan.buildings.forEach(B=>(B.storeys||[]).forEach(St=>(St.rooms||[]).forEach(r=>{
   const P=r.poly?r.poly.map(q=>[ox+q[0],oz+q[1]]):r.ring?ringPoly(r.ring,ox,oz):null;if(!P||P.length<3)return;
   let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);
   const room={id:u+':'+r.id,name:r.kind||'room',use:r.kind,building:B.name||B.id,unit:u,drawn:true,y:R3(r.y!=null?r.y:St.y),h:R3(r.h||St.h||3),
    poly:P.map(p=>[R3(p[0]),R3(p[1])]),circle:null,box:null,doors:[],area:R3(Math.abs(a)/2),furnish:r.furnish!==false&&!/corr|aisle/.test(r.id),
    outdoor:OUT.test(r.kind||'')||!!r.open,roof:false,stair:STAIR.test(r.kind||''),sheet:'',storey:r.level!=null?r.level:(St.level||0),tier:null,_r:r};
   mine.push(room);byId[r.id]=room;})));
  mine.forEach(room=>{const r=room._r;room.doors=(r.doors||[]).map((d,j)=>{const t=d.to&&d.to!=='street'?byId[d.to]:null;
   return {id:room.id+'>'+(t?String(d.to).split('.').pop():'out')+(j?'#'+j:''),x:R3(ox+d.at[0]),z:R3(oz+d.at[1]),w:d.w,to:t?t.id:'outside',out:!t};});
   delete room._r;});
  coreLinks(mine);
  // the pieces: KFURN's records, by room
  const by={};(S.recs||[]).forEach(p=>{(by[p.room]=by[p.room]||[]).push({key:p.key,x:R3(p.x),y:R3(p.y),z:R3(p.z),ry:p.ry||0});});
  mine.forEach(room=>{const id=room.id.slice(u.length+1);PIECES[room.id]=room.furnish?(by[id]||by[room.id]||[]):null;});
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const ys=[];mine.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});ys.push(r.y);});
  ys.sort((a,b)=>a-b);const lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
  UNITS.push({id:u,name:S.name||u,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:lv.map((y,j)=>({y,name:j?'storey '+(j+1):'ground'}))});});}
/* kits/ancients-interiors' plates join their storeys through a core (35-ai-plates.js: a room of kind 'core', `<storey>.core`
   or a bar's end, holding the stair or lift), each storey's core standing over the one below. The plans keep no stairs between
   them, so each core (and each stair, lift or shaft room) is linked to the nearest such room above it, up to 15 m higher, whose
   outline overlaps its own by 1 m² or more (bounding boxes): Arcodiga's first run, without them, had 3,280 of 3,319 rooms cut off. */
function coreLinks(L){const C=L.filter(r=>/^core$/.test(r.use||'')||r.stair),bb=r=>{let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});return [x0,x1,z0,z1];};
 const B=new Map(C.map(r=>[r,bb(r)]));
 C.forEach(a=>{const A=B.get(a);let best=null,bd=1e9;C.forEach(b=>{if(b===a)return;const dy=b.y-a.y;if(dy<1||dy>15||dy>=bd)return;const Q=B.get(b);
   const ov=Math.max(0,Math.min(A[1],Q[1])-Math.max(A[0],Q[0]))*Math.max(0,Math.min(A[3],Q[3])-Math.max(A[2],Q[2]));if(ov<1)return;best=b;bd=dy;});
  if(!best)return;(a.links=a.links||[]).includes(best.id)||a.links.push(best.id);(best.links=best.links||[]).includes(a.id)||best.links.push(a.id);});}
function isLeaf(o){try{const K=KIT.meshes||{};if(o===K.anLeaf||o===K.anLeafG)return true;}catch(e){}
 try{if(ANC_LG&&(o.geometry===ANC_LG.frame||o.geometry===ANC_LG.glass))return true;}catch(e){}return false;}
window.ASBUILT_ADAPTER={name:(typeof document!=='undefined'&&document.title)||'an Ancients page',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&!r.outdoor&&!r.stair;},showFloor(){},prepare(){return null;},
 label(o){let p=o;while(p&&!p.name)p=p.parent;const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||'mesh')+(p&&p!==o?' in '+p.name:'');},
 // an intact building's partition doorways hold a shut leaf on core/door (8zo-anc-open.js anLeaf: the kit's items 'anLeaf',
 // the frame, and 'anLeafG', its smoked light): a door, not a wall
 classify(o,f){if(f.asbuiltTown)return 'shell';if(isLeaf(o))return null;if(f.probeSkip||f.furniture||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){if(f.asbuiltTown)return true;return !(f.people||f.biome||f.lodCopy)&&(!f.probeSkip||!!f.furniture);}};
})();
