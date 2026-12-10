// tools/asbuilt/adapters/voth.js: Voth's city plan (settlements/voth, dist/voth-city.html): the eleven cantons' interiors
// (targets/voth-city/40-vc-interiors.js: VC.INT.cantons[cn], every canton planned at load; 56-vc-interiors-host.js draws and
// furnishes them lazily, storey by storey). Rooms, halls and tunnels are axis-aligned rects in world metres
// ({x0, x1, z0, z1, y, h, kind, storey}); a room's door is {x, z, w, n} (n its outward normal) and a blueprint or suite room has
// more doors in P.bpDoors / P.suite.doors on its walls (matched within 0.8 m, as 56's furnisher does). A door names no room:
// the room 0.6 m beyond it on the same storey is taken as where it leads. The pieces are the furnisher's placements
// (VC.intFurnish(cn, si)). The trigger furnishes and draws every storey of every canton (VC.showInterior + VC.intDrawStorey).
// The interior meshes carry userData.kind 'interior' (shells: 'shell', drawn 0.05 m up: TUNE.interiors.lift) or 'furniture',
// all probeSkip; the cantons' own masses are the outer architecture.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null,DONE=false;const PIECES={};
const OUT=/court|garden|terrace|yard|roof|sand|arena|deck|plaza|cloister/i,STAIR=/stair|flight|ramp|ladder|shaft/i;
function trigger(){if(DONE)return;DONE=true;
 Object.keys(VC.INT.cantons).forEach(cn=>{try{VC.showInterior(cn,true,null);const P=VC.INT.cantons[cn];
  VC.intStoreysOf(P).forEach(si=>{try{VC.intFurnish(cn,si);VC.intDrawStorey(cn,si);}catch(e){console.warn('asbuilt voth',cn,si,e);}});
  const g=VC.INTD.groups[cn];if(g){g.visible=true;Object.keys(g.userData.storeys||{}).forEach(si=>g.userData.storeys[si].forEach(m=>{m.visible=true;}));}}
  catch(e){console.warn('asbuilt voth',cn,e);}});}
function build(){if(ROOMS)return;trigger();ROOMS=[];UNITS=[];
 Object.keys(VC.INT.cantons).forEach(cn=>{const P=VC.INT.cantons[cn],mine=[];
  const add=(r,i,what)=>{if(r.x0==null||r.x1-r.x0<.3||r.z1-r.z0<.3)return null;const id=cn+':'+(r.id||what+'.'+(r.storey||0)+'.'+i);
   const room={id,name:r.name||r.kind||what,use:r.kind||what,building:cn,unit:cn,drawn:!r.nofloor,y:R3(r.y),h:R3(r.h),
    poly:[[r.x0,r.z0],[r.x1,r.z0],[r.x1,r.z1],[r.x0,r.z1]].map(p=>[R3(p[0]),R3(p[1])]),circle:null,box:null,doors:[],
    area:R3((r.x1-r.x0)*(r.z1-r.z0)),furnish:what==='room',outdoor:OUT.test(r.kind||''),roof:false,stair:STAIR.test(r.kind||''),
    sheet:'',storey:r.storey||0,tier:r.tier==null?null:r.tier,_r:r};mine.push(room);return room;};
  /* one record a space. A great room and a catacomb gallery are in the plan twice, as the hall that is walked and as the room
     that is furnished (r.open, r.gallery: the same rect, door null): the room is kept, as open space, and its hall twin left out
     (the first run read the Ancestry's seven galleries as rooms with no door, and the 46 tombs opening onto them as cut off).
     A gallery storey round a void (kind 'gallery', nofloor) is recorded by its ring (r.ring: the strips of floor), a record a
     strip, not by the whole rect: the void is the tall room's below (the Temple's sanctuary and the storeys round it each
     claimed the same 4,160 m²). */
  const same=(a,b)=>Math.abs(a.x0-b.x0)<.02&&Math.abs(a.x1-b.x1)<.02&&Math.abs(a.z0-b.z0)<.02&&Math.abs(a.z1-b.z1)<.02&&Math.abs(a.y-b.y)<.02;
  const copies=(P.rooms||[]).filter(r=>r.open||r.gallery);
  (P.rooms||[]).forEach((r,i)=>{const q=add(r,i,'room');if(q&&(r.open||r.gallery))q._open=true;});
  (P.halls||[]).forEach((r,i)=>{if(copies.some(c=>same(c,r)))return;
   if(r.ring&&r.ring.length){r.ring.forEach((s,k)=>{const q=add(Object.assign({},r,s,{id:null,nofloor:false,ring:null}),i+'.'+k,'hall');if(q){q._open=true;q._ring=r;}});return;}
   const q=add(r,i,'hall');if(q)q._open=true;});
  (P.tunnels||[]).forEach((r,i)=>{const q=add(r,i,'tunnel');if(q)q._open=true;});
  const inY=(q,y)=>y>=q.y-.3&&y<=q.y+q.h,inR=(R,x,z)=>x>=R.x0-.05&&x<=R.x1+.05&&z>=R.z0-.05&&z<=R.z1+.05;
  /* a door onto a gallery's void (a long gallery has no strip along its short walls) leads to the nearest strip of that gallery */
  const ringAt=(x,y,z,not)=>{let best=null,bd=1e9;mine.forEach(q=>{if(q===not||!q._ring||!inY(q,y)||!inR(q._ring,x,z))return;
   const dx=Math.max(q._r.x0-x,0,x-q._r.x1),dz=Math.max(q._r.z0-z,0,z-q._r.z1),d=dx*dx+dz*dz;if(d<bd){bd=d;best=q;}});return best;};
  const at=(x,y,z,not)=>mine.find(q=>q!==not&&inY(q,y)&&inR(q._r,x,z))||ringAt(x,y,z,not);
  /* the space whose floor is at y there, before the tall room standing up through that level from below (a door on a gallery
     storey leads onto the gallery's strip, not into the great room whose void the strip hangs in) */
  const lvl=(x,y,z,not)=>mine.find(q=>q!==not&&Math.abs(q.y-y)<.6&&inR(q._r,x,z))||ringAt(x,y+1,z,not);
  // the furnished rooms' pieces, per storey
  const C=VC.INTD.furnished[cn],by={};
  if(C)Object.keys(C.st||{}).forEach(si=>((C.st[si].out||{}).placements||[]).forEach(p=>{(by[p.room]=by[p.room]||[]).push(p);}));
  mine.forEach(room=>{const r=room._r;
   const ds=[];if(r.door)ds.push({x:r.door.x,z:r.door.z,w:r.door.w});
   const onWall=d=>d.storey===r.storey&&(((Math.abs(d.x-r.x0)<.8||Math.abs(d.x-r.x1)<.8)&&d.z>r.z0-.5&&d.z<r.z1+.5)||((Math.abs(d.z-r.z0)<.8||Math.abs(d.z-r.z1)<.8)&&d.x>r.x0-.5&&d.x<r.x1+.5));
   if(r.bp)(P.bpDoors||[]).forEach(d=>{if(onWall(d)&&!ds.some(e=>Math.abs(e.x-d.x)<.05&&Math.abs(e.z-d.z)<.05))ds.push(d);});
   if(r.great&&P.suite)(P.suite.doors||[]).forEach(d=>{if(onWall(d))ds.push(d);});
   room.doors=ds.map((d,j)=>{// snap to the nearest wall line; outward is away from the room's centre
    const cx=(r.x0+r.x1)/2,cz=(r.z0+r.z1)/2,e=[[Math.abs(d.x-r.x0),r.x0,d.z,-1,0],[Math.abs(d.x-r.x1),r.x1,d.z,1,0],[Math.abs(d.z-r.z0),d.x,r.z0,0,-1],[Math.abs(d.z-r.z1),d.x,r.z1,0,1]];
    e.sort((a,b)=>a[0]-b[0]);const [,x,z,nx,nz]=e[0].length?e[0]:[0,d.x,d.z,0,0],X=e[0][3]===0?d.x:e[0][1],Z=e[0][3]===0?e[0][2]:d.z;
    const t=lvl(X+nx*.6,r.y,Z+nz*.6,room)||at(X+nx*.6,r.y+1,Z+nz*.6,room),to=t?t.id:'outside';
    return {id:room.id+'>'+(t?t.id.split(':').pop():'out')+(j?'#'+j:''),x:R3(X),z:R3(Z),w:d.w,to,out:!t};});
   PIECES[room.id]=room.furnish?((by[r.id]||[]).map(p=>({key:p.key,x:R3(p.x),y:R3(p.y),z:R3(p.z),ry:p.ry||0}))):null;});
  /* the walk between the open spaces (40-vc-interiors.js intWalls: a hall, a tunnel, a passage and the core's square are open
     wherever another meets them) and up the core: a core record a storey (the core's square, its flights' storey; its floor is
     cut by the well, so neither its floor nor its ceiling is checked), linked to the core of the storey its last flight reaches;
     the core whose flights rise to the top deck is the top entrance (the stair house), each bottom door's tunnel a way in.
     The first run without these counted 5,378 of the 5,547 rooms cut off. Not linked: the blueprint suites' own stairs. */
  const fl={};(P.flights||[]).forEach(f=>{if(f.kind!=='core'||f.storey==null)return;const s=fl[f.storey]=fl[f.storey]||{y:1e9,top:-1e9};s.y=Math.min(s.y,f.y0);s.top=Math.max(s.top,f.y1);});
  const c=P.core,cores=[];if(c&&c.half)Object.keys(fl).forEach(si=>{const s=fl[si],q=add({x0:c.x-c.half,x1:c.x+c.half,z0:c.z-c.half,z1:c.z+c.half,y:s.y,h:s.top-s.y,kind:'core stair',storey:+si,nofloor:true},si,'core');
   if(q){q.noCeil=true;q._open=true;q._top=s.top;q.doors=[];PIECES[q.id]=null;cores.push(q);}});
  const link=(A,B)=>{(A.links=A.links||[]).includes(B.id)||A.links.push(B.id);(B.links=B.links||[]).includes(A.id)||B.links.push(A.id);};
  mine.forEach(q=>{if(q._r.kind==='tunnel')q.entry=true;});
  const open=mine.filter(q=>q._open),meet=(A,B)=>Math.abs(A.y-B.y)<.5&&A._r.x0<=B._r.x1+.3&&B._r.x0<=A._r.x1+.3&&A._r.z0<=B._r.z1+.3&&B._r.z0<=A._r.z1+.3;
  for(let i=0;i<open.length;i++)for(let j=i+1;j<open.length;j++)if(meet(open[i],open[j]))link(open[i],open[j]);
  cores.forEach(q=>{const up=cores.find(o=>o!==q&&Math.abs(o.y-q._top)<.5);if(up)link(q,up);else q.entry=true;});
  /* the other stairs (the blueprint's shafts, the foyer's grand stairs): a flight links the space its foot stands in to the one
     its head reaches (a shaft's own half-landings are inside one record). Without them a shaft no hall touches on its storey,
     and every gallery reached by the grand stairs alone, read as cut off. An end is in the space whose floor it stands on
     (a gallery's strip, not the tall room whose void the strip hangs in), else in the space round it. */
  const onFloor=(x,y,z)=>lvl(x,y,z)||at(x,y+.5,z);
  (P.flights||[]).forEach(f=>{if(f.kind==='core'||!f.a||!f.b||f.y0==null||f.y1==null)return;
   const A=onFloor(f.a[0],f.y0,f.a[1]),B=onFloor(f.b[0],f.y1,f.b[1]);if(A&&B&&A!==B)link(A,B);});
  mine.forEach(room=>{delete room._r;delete room._open;delete room._top;delete room._ring;});   /* after every room's doors: at() reads the others' rects */
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;mine.forEach(r=>r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);}));
  const ys=(P.storeys||[]).map(S=>R3(S.y)).sort((a,b)=>a-b);
  UNITS.push({id:cn,name:'The '+cn+' canton',rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:ys.map((y,j)=>({y,name:'storey '+(j+1)}))});});}
window.ASBUILT_ADAPTER={name:'Voth: the cantons\' interiors',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&!r.outdoor&&!r.stair;},showFloor(){},prepare(){return null;},
 // the probe reads hidden meshes too: the cutaway and the lazy queue may hide storeys
 indexHidden:true,
 label(o){const u=o.userData||{},m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||'mesh')+(u.canton?' ('+u.kind+' '+u.canton+(u.storey!=null?' s'+u.storey:'')+')':'');},
 // hidden meshes are indexed for the interiors only: the city's hidden LOD copies and variants ran the index out of memory
 /* the furniture batches carry kind on their own userData, not in the tag flags: read both (the Palace's batches, 33 M
    triangles indexed as walls, ran the index out of memory) */
 classify(o,f){const uk=(o.userData||{}).kind;if(f.kind==='furniture'||uk==='furniture'||f.kind==='beast'||uk==='beast'||f.people||f.biome)return null;if(f.kind==='interior'||uk==='interior')return 'shell';
  if(f._hidden||f.lodCopy||f.probeSkip)return null;if(f.isGround||f.terrain)return 'ground';const m=Array.isArray(o.material)?o.material[0]:o.material;
  if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
 snapKeep(o,f){if(f.kind==='beast'||f.people)return false;return f.kind==='interior'||f.kind==='furniture'||!f.probeSkip;}};
})();
