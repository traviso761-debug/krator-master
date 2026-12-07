// ================================================================= THE CATCH, STAIR'S OASIS: STAIR ITSELF, THE HILL ARCOLOGY  [web]
// The Ancients kit's Hill (kits/ancients targets/hill, src/89e-hill.js: 111 garden terraces climbing 560 m round a whaleback
// 3.76 km across, its forecourt cut into the foot and a 655 m approach ramp) drawn ruined (decay 1), sealed as ANCHILL
// (kits/ancients/kit_bundle.py, station.json "bundles"), so none of the kit's globals meet this page's.
// The kit builds round its own axis at y 0; this fragment stands that axis at HILLSITE (45b-host-stage.js: the plain the stage
// flattens for it) and turns the kit's frame by HILLSITE.yaw, so the foot (kit bearing HILLC.TH0) faces due west over the
// campground. Every volume the kit registered (in its own frame) is registered here in the page's frame, with core/tags, and
// the ruin is watched by core/ruins (KRUINS.watch) with the kit's own ground: the natural hill and the excavated corridor.
// The owner, 2026-12-07: "we do need to implement the actual stair (Hill) arcology and integrate it into the scene".
const STAIR=(function(){
 const S=HILLSITE,c=Math.cos(S.yaw),s=Math.sin(S.yaw);
 /* the kit's frame <-> the page's (three's rotation.y: x' = x c + z s, z' = -x s + z c) */
 const toPage=(kx,kz)=>[S.x+kx*c+kz*s,S.z-kx*s+kz*c];
 const toKit=(px,pz)=>{const dx=px-S.x,dz=pz-S.z;return[dx*c-dz*s,dx*s+dz*c];};
 const root=new THREE.Group();root.name='Stair (the Hill arcology, ruined)';
 const t0=performance.now(),B=ANCHILL.build(root,1,'hill'),ms=Math.round(performance.now()-t0);
 if(!B){ANCHILL.errors.forEach(e=>reportErr('Stair (the Hill): '+e));return{root:null,B:null,ms,recs:[]};}
 root.position.set(S.x,S.y,S.z);root.rotation.y=S.yaw;
 root.traverse(o=>{if(o.isMesh){o.userData.host=true;if(!o.userData.inspectLabel)o.userData.inspectLabel='Stair (the Hill arcology, ruined): '+(o.name||'the Ancients kit');}});
 /* its volumes, in the page's frame: the kit's records are plain {name,x,y,z,r,h} at its axis */
 const recs=B.reg.map((R,i)=>{const p=toPage(R.x,R.z);
  return{name:'Stair: '+R.name,key:'stair.'+i,x:p[0],z:p[1],y:S.y+(R.y||0),r:R.r,h:R.h,tags:['ancient','arcology','stair','ruin']};});
 recs.forEach(R=>REGISTER(R));
 REGISTER({name:'Stair, the Hill arcology (the Ancients\' terraced city, ruined since the Cataclysm)',key:'site.stair',x:S.x,z:S.z,y:S.y,r:S.rtoe,h:600,tags:['ancient','arcology','stair','ruin','site']});
 scene.add(root);root.updateMatrixWorld(true);
 /* the kit's ground in the page's frame: the natural hill, the forecourt's floor and the ramp where they are cut lower */
 const F=ANCHILL.fn,C=F.HILLC;
 const kitGround=(px,pz)=>{const k=toKit(px,pz),r=Math.hypot(k[0],k[1]);if(r>C.RAMPR)return terrainH(px,pz);
  if(r<=C.RSUM+25)return S.y+F.hillPaveY(Math.min(r,C.RSUM));   /* the summit's paving (the kit's hillPaveY), out under the rim parapet (its blocks reach past RSUM) */
  const th=Math.atan2(k[1],k[0]),nat=r<C.RTOE?F.hillNat(r,th):0;return S.y+Math.min(nat,F.hillFloorR(r));};
 /* core/ruins leaves out decoration (moss, vines, leaf cards, figures: KRUINS.DECOR) by the kit piece's name, which it reads from a
    global KIT; the kit is sealed in ANCHILL here, so its names are handed over through skip */
 const defOf=new Map();{const D=ANCHILL.KIT&&ANCHILL.KIT.defs;if(D)for(const n in D)defOf.set(D[n].geo,n);}
 root.traverse(o=>{if(o.isInstancedMesh&&!o.name)o.name=defOf.get(o.geometry)||'';});   /* the kit piece's name on its bank (the probe and core/ruins report it) */
 /* watched: the Hill itself (its terraces, ramp, forecourt and the summit's rim), not the summit's roof city inside RSUM-30. The
    twelve roof buildings are the kit's shared builders (offices, apartments, government, cultural, hospital...), whose decay leaves
    dead windows, strips and slabs where it took their walls: 56 pieces float there (2026-12-07), a kit-wide fault of those
    builders on every page that draws them ruined, recorded in kits/ancients KNOWN_ISSUES.md for a ruins pass of its own */
 const inHill=(px,pz)=>{const k=toKit(px,pz),r=Math.hypot(k[0],k[1]);return r>C.RSUM-30;};
 if(typeof KRUINS!=='undefined')KRUINS.watch(root,{name:'Stair, the Hill arcology (ruined)',ground:kitGround,inside:inHill,
  /* the rooms' contents and walls (targets/hill/8ay1) are left out: 64 000 pieces inside the Hill's deck pieces overflow core/ruins'
     neighbour pairs, and each is laid on its floor by construction (the room checks below and the probe's volumes hold them) */
  skip:m=>{const n=defOf.get(m.geometry);return !!n&&(KRUINS.DECOR.test(n)||/^hr[A-Z]/.test(n))||!!(m.userData&&m.userData.hillRooms);}});
 /* the probe's occupancy test reads a plain mesh by its box's centre: a merged terrace band 3 km across has its centre in the
    air over the axis, inside none of the volumes it fills. Each big mesh gives the probe its own vertices instead (core/host 95,
    userData.probePoints: up to 600 of them, in the mesh's frame) */
 {const bb=new THREE.Box3();root.traverse(o=>{if(!o.isMesh||o.isInstancedMesh||!o.geometry)return;bb.setFromObject(o);const sz=Math.max(bb.max.x-bb.min.x,bb.max.z-bb.min.z);
  if(!(sz>120)||o.userData.probePoints)return;const P=o.geometry.attributes.position,st=Math.max(1,Math.floor(P.count/600)),pts=[];
  for(let i=0;i<P.count;i+=st)pts.push(P.getX(i),P.getY(i),P.getZ(i));o.userData.probePoints=pts;});}
 ANCHILL.errors.forEach(e=>reportErr('Stair (the Hill): '+e));
 /* its rooms (kits/ancients targets/hill/8ay0, 8ay1): the plan the kit drew behind the dwelling fronts, at this decay */
 const rooms=F.HILL_ROOMS&&F.HILL_ROOMS[1]||null;
 return{root,B,ms,recs,toPage,toKit,kitGround,tris:B.tris,rooms};})();

// ---------------------------------------------------------------- its checks (99-host-take.js STATION_CHECKS), each with a negative
const STCHK={
 // the kit built the Hill without an error and drew it in the page's budget
 built(B,errs){return{ok:!!B&&!errs.length&&B.tris>1e5&&B.tris<2.5e6,detail:!B?'not built: '+(errs[0]||'?'):errs.length?errs[0].slice(0,300):B.tris+' triangles, '+B.reg.length+' volumes, '+STAIR.ms+' ms'};},
 // its foot faces the campground: the kit's foot bearing turned into the page lands west of the axis
 faces(toPage){const p=toPage(Math.cos(ANCHILL.fn.HILLC.TH0)*ANCHILL.fn.HILLC.RTOE,Math.sin(ANCHILL.fn.HILLC.TH0)*ANCHILL.fn.HILLC.RTOE),
  ok=p[0]<HILLSITE.x-HILLSITE.rtoe*.95&&Math.abs(p[1]-HILLSITE.z)<HILLSITE.rtoe*.05;return{ok,detail:'the foot at x '+p[0].toFixed(0)+', z '+p[1].toFixed(0)};},
 // every volume it registered stands inside the Hill's reach in the page's frame (a wrong turn or a lost offset throws them out)
 placed(recs){const bad=recs.filter(R=>Math.hypot(R.x-HILLSITE.x,R.z-HILLSITE.z)>HILLSITE.rramp+80);return{ok:recs.length>0&&!bad.length,detail:bad.length?bad.length+' volumes outside the Hill (first '+bad[0].name+')':recs.length+' volumes on the Hill'};},
 // nothing grows on the Hill (it is the kit's landform, gardened by the kit) nor on its ramp
 clear(T){const bad=T.filter(t=>hillK(t.x,t.z)>.5);return{ok:!bad.length,detail:bad.length?bad.length+' trees on the Hill or its ramp':'no tree on the Hill or its ramp'};},
 // the rooms behind the dwelling fronts: a floorplan on every level, drawn
 rooms(P){const n=P?P.stats.rooms:0,dr=P&&P.drawn?P.drawn.rooms:0;return{ok:n>1500&&dr>n*.8&&P.stats.levels>100,detail:P?n+' rooms on '+P.stats.levels+' levels, '+dr+' drawn, '+(P.drawn?P.drawn.walls:0)+' wall runs':'no rooms'};},
 // Soleri's mix: homes, crops, trade and the Ancients' work on the same floor
 mix(P){if(!P)return{ok:false,detail:'no rooms'};let lv=0,good=0;const L=new Set(P.rooms.map(r=>r.l));L.forEach(l=>{lv++;if(ANCHILL.fn.HILLROOMS.mix(P,l)>=3)good++;});
  return{ok:lv>0&&good>=lv*.85,detail:good+' of '+lv+' levels hold three or four of the uses ('+Object.entries(P.stats.uses).map(e=>e[0]+' '+e[1]).join(', ')+')'};},
 // the fates: a share fallen in, and the rest reclaimed, looted or untouched, every standing room with a way in
 fates(P){if(!P)return{ok:false,detail:'no rooms'};const S=P.stats,f=S.destroyed/S.rooms,live=P.rooms.filter(r=>r.fate!=='destroyed'),shut=live.filter(r=>!r.access||r.access.cost==null);
  const g=fa=>{const a=live.filter(r=>r.fate===fa);return a.length?a.reduce((s,r)=>s+r.grade,0)/a.length:0;};
  const ok=f>.18&&f<.32&&S.reclaimed>0&&S.looted>0&&S.unlooted>0&&!shut.length&&g('unlooted')>g('looted');
  return{ok,detail:(f*100).toFixed(0)+'% destroyed, '+S.reclaimed+' reclaimed, '+S.looted+' looted, '+S.unlooted+' unlooted (grade '+g('unlooted').toFixed(1)+' against '+g('looted').toFixed(1)+' looted)'+(shut.length?', '+shut.length+' with no way in':'')};}};
{const _c=STATION_CHECKS,_n=STATION_NEGATIVES;
 STATION_CHECKS=function(){return _c().concat([
  Object.assign({name:'Stair drawn from the Ancients kit in budget'},STCHK.built(STAIR.B,ANCHILL.errors)),
  Object.assign({name:'the Hill foot faces the campground'},STCHK.faces(STAIR.toPage)),
  Object.assign({name:'every Stair volume on the Hill'},STCHK.placed(STAIR.recs)),
  Object.assign({name:'no tree on the Hill'},STCHK.clear(_treesAll())),
  Object.assign({name:'Stair has rooms behind its dwelling fronts'},STCHK.rooms(STAIR.rooms)),
  Object.assign({name:'every floor mixes homes, crops, trade and Ancient work'},STCHK.mix(STAIR.rooms)),
  Object.assign({name:'the rooms destroyed, reclaimed, looted or unlooted, each with a way in'},STCHK.fates(STAIR.rooms))]);};
 STATION_NEGATIVES=function(){const R=_n(),add=(name,r)=>R.push({name,failed:!r.ok,detail:r.detail});
  add('a Hill the kit failed to build',STCHK.built(null,['neg']));
  add('a Hill turned the wrong way',STCHK.faces((x,z)=>[HILLSITE.x-x,HILLSITE.z-z]));
  add('a Stair volume left at the kit origin',STCHK.placed([{name:'neg',x:0,z:0}]));
  add('a tree on the Hill',STCHK.clear([{x:HILLSITE.x,z:HILLSITE.z}]));
  add('a Hill with no rooms',STCHK.rooms(null));
  if(STAIR.rooms){const P=STAIR.rooms;
   add('a city of homes only',STCHK.mix(Object.assign({},P,{rooms:P.rooms.map(r=>Object.assign({},r,{use:'res'}))})));
   add('a room walled in with no way to it',STCHK.fates(Object.assign({},P,{rooms:P.rooms.map((r,i)=>i?r:Object.assign({},r,{fate:'looted',access:{cost:null,grade:5}}))})));}
  return R;};}

// ---------------------------------------------------------------- inside Stair: two rooms the plan chose, by their records
function stairRoomView(R){if(!R)return null;const HR=ANCHILL.fn.HILLROOMS,S=HILLSITE,
  a=R.s0+.9,b=R.s1-Math.min(4,(R.s1-R.s0)*.3),ra=R.r1-.8,rb=R.r0+Math.min(3,(R.r1-R.r0)*.4),ta=HR.thOf(R.l,a),tb=HR.thOf(R.l,b),
  pa=STAIR.toPage(ra*Math.cos(ta),ra*Math.sin(ta)),pb=STAIR.toPage(rb*Math.cos(tb),rb*Math.sin(tb));
 return[pa[0],S.y+HR.floorY(R.l,a,ra)+Math.min(2.1,R.h-.4),pa[1],pb[0],S.y+HR.floorY(R.l,b,rb)+.5,pb[1]];}
/* A camera stands in a front corner of the room, under the ceiling, and looks across it to the far back corner. */
{const _v=STAGE.views;STAGE.views=function(gh,nt){const V=_v(gh,nt),P=STAIR.rooms;if(!P)return V;
 const big=r=>(r.s1-r.s0)*(r.r1-r.r0);
 const home=P.rooms.filter(r=>r.fate==='reclaimed'&&r.use==='res'&&r.s1-r.s0>12).sort((x,y)=>big(y)-big(x))[0];
 const works=P.rooms.filter(r=>r.fate==='unlooted'&&r.use==='work'&&r.loot.length&&r.s1-r.s0>12).sort((x,y)=>x.l-y.l||big(y)-big(x))[0];
 const looted=P.rooms.filter(r=>r.fate==='looted'&&r.use==='comm'&&r.s1-r.s0>12&&r.h>3&&Math.max(Math.abs(r.s0),Math.abs(r.s1))<110).sort((x,y)=>x.l-y.l)[0];
 const add=(n,R)=>{const v=stairRoomView(R);if(v)V[n]=v;};
 add('Inside Stair, a reclaimed home in the lower city',home);
 add('Inside Stair, an unlooted works behind its seal',works);
 add('Inside Stair, a looted shop on the lower floors',looted);
 const recshop=P.rooms.filter(r=>r.fate==='reclaimed'&&r.kind==='shop'&&r.s1-r.s0>12).sort((x,y)=>big(y)-big(x))[0];
 add('Inside Stair, a shop its people keep',recshop);
 const g=stairGalleryView(recshop,5,-14);if(g)V['Stair gallery, the shopfronts under the terrace above']=g;
 return V;};}
/* the gallery: standing out on the deck in front of a room's facade, looking along it under the plate above */
function stairGalleryView(R,back,side){if(!R)return null;const HR=ANCHILL.fn.HILLROOMS,S=HILLSITE,sm=(R.s0+R.s1)/2+side,
  th=HR.thOf(R.l,sm),rc=R.r1+back,th2=HR.thOf(R.l,sm-side*1.5),a=STAIR.toPage(rc*Math.cos(th),rc*Math.sin(th)),
  b=STAIR.toPage(R.r1*Math.cos(th2),R.r1*Math.sin(th2)),y=S.y+HR.floorY(R.l,sm,R.r1);
 return[a[0],y+1.7,a[1],b[0],y+1.5,b[1]];}
