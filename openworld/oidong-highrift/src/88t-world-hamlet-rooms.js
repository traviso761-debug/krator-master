// ================================================================= OIDONG-HIGHRIFT — the village houses' rooms (furnished)
// [draw] The villages core/world draws (88s: VIL, each a merged group built when the eye comes near) have their houses
// furnished as Longsong's page and Godot furnish them (core/hamlet/rooms: KHROOMS over rooms.json, inlined by build.py as
// KHAMLET_ROOMS_DATA; the catalog's pieces through KratorFurniture, also inlined, without detail maps). At load, before any
// village is built, every house with a room is SEATED anew (88s stands a house on the highest of five samples of its
// footprint; the ground can still come up through the room's floor between them): its floor over the highest ground under
// its room and its door (KHROOMS.seat over 88s's H), its footing as deep as it then falls. When 88s builds a village's
// group, its houses' LINERS (the room's floor, its walls facing in with the door's gap, its ceiling, the passage to the
// kit's door), FURNITURE and ENTRY FLIGHTS are added to it; they go with it when the eye leaves. This page has no walker
// (core/walk): the rooms' walk is Godot's (krator/stream_villages.gd). ?hamletrooms=0 turns it off.
// It runs in LATE after 88s (which draws inside LATE and exposes its villages as window._sites.vil), before the first tick.
var WHROOMS={on:!/[?&]hamletrooms=0\b/.test(location.search),seated:0,raised:0,built:0,rooms:0,pieces:0,errors:[],
 checks:()=>[{name:'hamlet-rooms',ok:false,detail:'not started: '+(WHROOMS.why||'LATE never ran')}]};
window._hamletRooms=WHROOMS;
/* THE NOTABLE ROOMS' VIEWS (2026-12-07, the owner: "camera views for all landmarks and notable rooms"): a Go to entry
   (WORLD_CONFIG.goViews, which 90 reads after this) for each set's rooms (the Order's chapels and chapter houses: KHROOMS's
   set form) and one of each trade's house in each village, in from its door. Where a room stands is known only once 88s
   has seated it (LATE), so each entry's eye is worked out when it is picked: the room's seated lot if its village is drawn,
   else the record's own ground; 88s draws the village as the eye comes near. No apostrophe or colon in a label (a view name
   is spliced into single-quoted JS). */
(function(){const P=typeof WORLD_DATA!=='undefined'?WORLD_DATA.sites:null;
 if(!WHROOMS.on||!P||typeof WORLD_CONFIG==='undefined'||!WORLD_CONFIG.goViews||typeof KHROOMS==='undefined'||!KHROOMS.doc())return;
 const safe=s=>String(s).split(' (')[0].replace(/[’':]/g,'').replace(/[\\/*?"<>|]/g,' ').replace(/\s+/g,' ').trim(),
  nice=k=>String(k).replace(/^(xa|qb)_/,'').replace(/_/g,' '),homes=/^xa_(poor|mid|rich)_|^xa_farmhouse$|^qb_row_/,dull=/^(store|antechamber|bedroom\d*|kitchen|dormitory|study)$/,
  SIDE={'+z':[0,1],'-z':[0,-1],'+x':[1,0],'-x':[-1,0]};
 function lotOf(r){const VIL=window._sites&&window._sites.vil;
  if(VIL)for(const W of VIL)for(const b of W.B)if(b.room&&b.room.lot.id===r.id)return b.room.lot;
  const H=(x,z)=>WORLD.H(x,z),S=KHROOMS.seat({id:r.id,key:r.key,x:r.x,y:H(r.x,r.z),z:r.z,ry:r.ry},H);return {id:r.id,key:r.key,x:r.x,y:S.y,z:r.z,ry:r.ry};}
 function add(label,r,f){const E={label};let c=null;
  Object.defineProperty(E,'pos',{get(){c=f(lotOf(r));return c[0];}});Object.defineProperty(E,'look',{get(){return (c||f(lotOf(r)))[1];}});
  WORLD_CONFIG.goViews.push(E);WHROOMS.views=(WHROOMS.views||0)+1;}
 const seen=new Set();
 for(const St of P.sites||[])for(const V of St.hamlets||[]){const vn=safe(V.name||V.id);
  for(const r of V.records||[]){const R=KHROOMS.room(r.key);if(!R||R.open||homes.test(r.key))continue;
   if(KHROOMS.isSet(r.key)){for(const rm of R.rooms){const k=rm.kind||rm.id.split('.').pop(),key=V.id+'|'+r.key+'|'+k;if(dull.test(k)||seen.has(key))continue;seen.add(key);
     add(vn+' - the '+nice(R.kind||r.key)+', its '+nice(k)+' ('+safe(St.name)+')',r,lot=>{const b=rm.box,cu=(b[0]+b[2])/2,cv=(b[1]+b[3])/2;
      return [KHROOMS.toWorld(lot,b[0]+.6,rm.floor+1.6,b[1]+.6),KHROOMS.toWorld(lot,cu+(cu-b[0])*.4,rm.floor+1,cv+(cv-b[1])*.4)];});}
    continue;}
   const key=V.id+'|'+r.key;if(seen.has(key))continue;seen.add(key);
   add(vn+' - the '+nice(R.kind||r.key)+' (inside, '+safe(St.name)+')',r,lot=>{const D=R.door,n=SIDE[D.side],bx=R.box,c=[(bx[0]+bx[2])/2,(bx[1]+bx[3])/2];
    return [KHROOMS.toWorld(lot,D.x-n[0]*.5,R.floor+1.55,D.z-n[1]*.5),KHROOMS.toWorld(lot,c[0]-n[0]*2,R.floor+.6,c[1]-n[1]*2)];});}}})();
LATE.push(()=>{(function(O){
 const VIL=window._sites&&window._sites.vil,H=(x,z)=>WORLD.H(x,z);
 if(!O.on){O.why='off (?hamletrooms=0)';return;}
 if(typeof KHROOMS==='undefined'||!KHROOMS.doc()){O.why='no KHROOMS or its data';return;}
 if(!VIL){O.why='no window._sites.vil (core/world 88s)';return;}
 /* the liner in the Xanadu kit's own library sets (the page packs them for the kit's bodies, 88s binds them): lime plaster
    walls, plank floors, a timber ceiling, dressed stone treads; UVs in metres over a set's tile. A set the page lacks falls
    back to its colour alone (O.untextured names it). */
 O.untextured=[];
 function libMat(fam,col,tile){const E=typeof KMAT!=='undefined'&&KMAT.packed?KMAT.packed('xanadu',fam):null;
  const m=new THREE.MeshStandardMaterial({color:new THREE.Color(E?0xffffff:col).convertSRGBToLinear(),roughness:.92,metalness:0});
  if(E&&KMAT.textures){const T=KMAT.textures(E,{aniso:4});if(T.map)m.map=T.map;if(T.normalMap)m.normalMap=T.normalMap;if(T.roughnessMap)m.roughnessMap=T.roughnessMap;}
  else O.untextured.push(fam);
  m.userData.tile=tile;m.name='village room '+fam;return m;}
 const wallM=libMat('plaster',0xf2ece0,2.4),floorM=libMat('wood',0xa88c68,1.6),ceilM=libMat('woodV',0x8a6a48,1.6),stepM=libMat('stone',0xb8b0a0,1.2);
 const stepG=new THREE.BoxGeometry(1,1,1);
 /* the lamp each room hangs (Godot's: its box's centre, 0.45 m under the ceiling): a lantern drawn lit, and the light it gives
    while the eye is in its room */
 const lampG=new THREE.CylinderGeometry(.13,.17,.32,8),lampM=new THREE.MeshBasicMaterial({color:0xffd9a0,toneMapped:false});
 const ROOMS=[];   /* every built walled room: {lot, lamp, W} */
 /* INDOOR LIGHT, as Longsong's rooms (settlements/longsong 89x): while the eye is in a room its lamp lights it and the day
    comes in at its door, and the sun's and the sky's light are mostly shut out (O.indoor.k, eased), the walls no longer
    letting them through. Two point lights, made at load (so no shader is rebuilt when the eye walks in), dark outdoors. */
 const LAMP=new THREE.PointLight(0xffc98a,0,9,2),DOOR=new THREE.PointLight(0xe4ecff,0,7,2);LAMP.name='village room lamp';DOOR.name='village room daylight';
 HOST.scene.add(LAMP);HOST.scene.add(DOOR);
 O.indoor={k:0,want:0,room:'',lamp:0,door:0};
 const DIM={sun:.12,hemi:.35,fill:.35},wrote={},base={};
 function dimLights(k){for(const n of ['sun','hemi','fill']){const L=HOST[n];if(!L)continue;
   /* the clock and the weather set these now and then: what they last wrote is the base, what this wrote is scaled from it */
   if(wrote[n]===undefined||Math.abs(L.intensity-wrote[n])>1e-6)base[n]=L.intensity;
   L.intensity=base[n]*(1-(1-DIM[n])*k);wrote[n]=L.intensity;}}
 let lastScan=-1,inRoom=null;
 HOST.TICKS.push(()=>{const c=HOST.camera.position,t=performance.now();
  if(t-lastScan>250){lastScan=t;inRoom=null;for(const E of ROOMS){if(!E.W.group||!E.W.group.visible)continue;const l=E.lot;
    if(Math.abs(c.x-l.x)>30||Math.abs(c.z-l.z)>30)continue;if(KHROOMS.inside(l,c.x,c.y,c.z)){inRoom=E;break;}}
   O.indoor.want=inRoom?1:0;O.indoor.room=inRoom?inRoom.lot.id:'';
   if(inRoom){const L=KHROOMS.lampAt(inRoom.lot,c.x,c.y,c.z)||inRoom.lamp,Rm=KHROOMS.room(inRoom.lot.key),d=Rm.door,n={'+z':[0,1],'-z':[0,-1],'+x':[1,0],'-x':[-1,0]}[d.side];
    LAMP.position.set(L[0],L[1],L[2]);LAMP.distance=L[3]*1.4;
    const dp=KHROOMS.toWorld(inRoom.lot,d.x-n[0]*1.1,Rm.floor+d.h*.7,d.z-n[1]*1.1);DOOR.position.set(dp[0],dp[1],dp[2]);DOOR.distance=Math.max(5,L[3]);}}
  const ik=O.indoor;ik.k+=(ik.want-ik.k)*.12;if(Math.abs(ik.want-ik.k)<.002)ik.k=ik.want;
  const day=HOST.sun?Math.min(1,base.sun!==undefined&&ik.k>0?base.sun/1.55:HOST.sun.intensity/1.55):1;
  LAMP.intensity=ik.k*(1.1+.7*(1-day));DOOR.intensity=ik.k*.9*day;ik.lamp=+LAMP.intensity.toFixed(3);ik.door=+DOOR.intensity.toFixed(3);
  if(ik.k>0||wrote.sun!==undefined)dimLights(ik.k);});
 // the seat: before any group is built (88s builds them in its tick)
 /* (the inlined rooms are the Xanadu kit's only: KHROOMS.room is null for any other kit's key) */
 for(const W of VIL){
  for(const b of W.B){if(!b.kit||b.r.on==='water'||!KHROOMS.room(b.r.key))continue;const r=b.r;
   const S=KHROOMS.seat({id:r.id,key:r.key,x:r.x,y:b.y,z:r.z,ry:r.ry},H);
   if(S.y>b.y+.005){b.y=S.y;b.drop=Math.max(1,Math.ceil(b.y-b.low+.4));O.raised++;}
   /* a set's rooms (the Singing Gjar's chapel and chapter house: KHROOMS's set form) are cut to the kit's first variant */
   if(KHROOMS.isSet(r.key))b.v=0;
   b.room={lot:{id:r.id,key:r.key,x:r.x,y:b.y,z:r.z,ry:r.ry},doorGround:S.doorGround};O.seated++;}}
 // a village's rooms, in its group's frame (88s places a group at (site.x, 0, site.z))
 function quads(list,ox,oz,tile){const P=[],N=[],B=[];
  for(const q of list){const n=q[4],A=q[0],e1=[q[1][0]-A[0],q[1][1]-A[1],q[1][2]-A[2]],e2=[q[3][0]-A[0],q[3][1]-A[1],q[3][2]-A[2]];
   const l1=Math.hypot(...e1)||1,l2=Math.hypot(...e2)||1;
   for(const i of [0,1,2,0,2,3]){P.push(q[i][0]-ox,q[i][1],q[i][2]-oz);N.push(n[0],n[1],n[2]);B.push([A[0]-ox,A[1],A[2]-oz,e1[0]/l1,e1[1]/l1,e1[2]/l1,e2[0]/l2,e2[1]/l2,e2[2]/l2]);}}
  if(!P.length)return null;const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(N,3));
  // ARCH's rule: a quad is wound so its normal faces out of the side it shows
  const p=g.attributes.position.array;for(let t=0;t<p.length;t+=9){const ux=p[t+3]-p[t],uy=p[t+4]-p[t+1],uz=p[t+5]-p[t+2],vx=p[t+6]-p[t],vy=p[t+7]-p[t+1],vz=p[t+8]-p[t+2];
   const k=t/3,d=(uy*vz-uz*vy)*N[k*3]+(uz*vx-ux*vz)*N[k*3+1]+(ux*vy-uy*vx)*N[k*3+2];if(d<0)for(let j=0;j<3;j++){const a=p[t+3+j];p[t+3+j]=p[t+6+j];p[t+6+j]=a;}}
  // UVs from each vertex's final place on its quad's own axes, in metres over the set's tile
  const U=new Float32Array(P.length/3*2);for(let v=0;v<P.length/3;v++){const b=B[v],dx=p[v*3]-b[0],dy=p[v*3+1]-b[1],dz=p[v*3+2]-b[2];
   U[v*2]=(dx*b[3]+dy*b[4]+dz*b[5])/tile;U[v*2+1]=(dx*b[6]+dy*b[7]+dz*b[8])/tile;}
  g.setAttribute('uv',new THREE.BufferAttribute(U,2));
  g.computeBoundingSphere();return g;}
 function build(W){const G=W.group,ox=W.V.site.x,oz=W.V.site.z,walls=[],floors=[],treads=[];let bt=null;
  try{bt=typeof KratorFurniture!=='undefined'?KratorFurniture.batch({indexed:true}):null;}catch(e){O.errors.push('the furniture batch: '+e.message);}
  const R=new THREE.Group();R.name='village rooms '+W.V.id;const ceils=[],lamps=[];
  for(const b of W.B){if(!b.room)continue;const lot=b.room.lot,Ln=KHROOMS.liner(lot);floors.push(...Ln.floors);
   for(const q of Ln.walls)(q[4][1]<-.5?ceils:walls).push(q);
   if(!KHROOMS.room(lot.key).open){const L=KHROOMS.lamp(lot);lamps.push(...KHROOMS.lamps(lot));ROOMS.push({lot,lamp:L,W});}
   treads.push(...KHROOMS.steps(lot,b.room.doorGround),...KHROOMS.treads(lot));
   if(bt)for(const p of KHROOMS.pieces(lot)){if(!KratorFurniture.has(p.key)){O.errors.push(lot.id+': no piece '+p.key);continue;}
    bt.place(p.key,p.x-ox,p.y+.012,p.z-oz,p.ry,{variant:p.variant,seed:p.seed,building:lot.id,room:lot.id,setting:'indoor'});O.pieces++;}
   O.rooms++;}
  const gw=quads(walls,ox,oz,wallM.userData.tile),gf=quads(floors,ox,oz,floorM.userData.tile),gc=quads(ceils,ox,oz,ceilM.userData.tile);
  if(gw)R.add(new THREE.Mesh(gw,wallM));if(gf)R.add(new THREE.Mesh(gf,floorM));if(gc)R.add(new THREE.Mesh(gc,ceilM));
  if(lamps.length){const im=new THREE.InstancedMesh(lampG,lampM,lamps.length),m=new THREE.Matrix4();
   lamps.forEach((L,i)=>im.setMatrixAt(i,m.makeTranslation(L[0]-ox,L[1]+.12,L[2]-oz)));im.userData.inspectLabel='A village house\'s lamp';R.add(im);}
  if(treads.length){const im=new THREE.InstancedMesh(stepG,stepM,treads.length),m=new THREE.Matrix4(),q=new THREE.Quaternion(),Y=new THREE.Vector3(0,1,0);
   treads.forEach((t,i)=>im.setMatrixAt(i,m.compose(new THREE.Vector3(t.x-ox,t.y-t.h/2,t.z-oz),q.setFromAxisAngle(Y,t.ry),new THREE.Vector3(t.w,t.h,t.d))));R.add(im);}
  if(bt){try{bt.flush(R);}catch(e){O.errors.push('the furniture flush: '+e.message);}}
  R.traverse(o=>{if(o.isMesh)o.userData.inspectLabel=o.userData.inspectLabel||'A village house\'s room (core/hamlet/rooms)';});
  G.add(R);W.rooms=R;O.built++;}
 HOST.TICKS.push(()=>{for(const W of VIL)if(W.group&&W.rooms!==undefined&&W.rooms&&W.rooms.parent!==W.group)W.rooms=undefined;
  for(const W of VIL)if(W.group&&W.group.parent&&W.rooms===undefined&&W.B.some(b=>b.room)){try{build(W);}catch(e){O.errors.push(W.V.id+': '+e.message);W.rooms=null;}}});
 // the checks (verify.py --assert): every room house seated over its ground (and on the old seat some were not: the negative)
 O.checks=function(){const out=[];let bur=0,old=0,n=0;
  const buried=(lot)=>{const Rm=KHROOMS.room(lot.key),[x0,z0,x1,z1]=Rm.box;let top=-Infinity;
   for(let u=x0;u<=x1+1e-6;u+=.5)for(let v=z0;v<=z1+1e-6;v+=.5){const p=KHROOMS.toWorld(lot,Math.min(u,x1),0,Math.min(v,z1));top=Math.max(top,H(p[0],p[2]));}return top>lot.y+Rm.floor+.005;};
  for(const W of VIL)for(const b of W.B){if(!b.room)continue;n++;if(buried(b.room.lot))bur++;if(buried(Object.assign({},b.room.lot,{y:b.low})))old++;}
  out.push({name:'hamlet-rooms-seated',ok:n>=20&&bur===0&&old>=3,detail:n+' houses with a room ('+O.raised+' raised); '+bur+' with the ground through the floor; on their lowest ground '+old+' would be (the negative)'});
  out.push({name:'hamlet-rooms-drawn',ok:O.built>=1&&O.pieces>=O.rooms*3&&!O.errors.length,detail:O.built+' villages furnished so far, '+O.rooms+' rooms, '+O.pieces+' pieces'+(O.errors.length?'; '+O.errors.slice(0,3).join('; '):'')});
  return out;};
 /* a view of the i-th drawn walled room (verify.py's shots): inside, in from its door, or outside at its flight */
 O.view=function(i,outside){const L=[];for(const W of VIL)if(W.rooms)for(const b of W.B)if(b.room&&!KHROOMS.room(b.room.lot.key).open)L.push(b.room.lot);
  const lot=L[(i||0)%Math.max(1,L.length)];if(!lot)return null;const Rm=KHROOMS.room(lot.key),D=Rm.door,fy=Rm.floor,bx=Rm.box;
  const n={'+z':[0,1],'-z':[0,-1],'+x':[1,0],'-x':[-1,0]}[D.side],c=[(bx[0]+bx[2])/2,(bx[1]+bx[3])/2];
  const eye=outside?KHROOMS.toWorld(lot,D.out[0]+n[0]*9+n[1]*4,fy+3,D.out[1]+n[1]*9-n[0]*4):KHROOMS.toWorld(lot,D.x-n[0]*.5,fy+1.55,D.z-n[1]*.5);
  const at=outside?KHROOMS.toWorld(lot,D.out[0],fy+.5,D.out[1]):KHROOMS.toWorld(lot,c[0]-n[0]*2,fy+.6,c[1]-n[1]*2);
  HOST.camera.position.set(eye[0],eye[1],eye[2]);CAM.lookAt(at[0],at[1],at[2]);return {id:lot.id,key:lot.key,eye,at};};
 })(WHROOMS);});
