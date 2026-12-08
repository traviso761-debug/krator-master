// tools/asbuilt/adapters/hill.js: the Hill Arcology (Stair) on kits/ancients' target `hill` (dist/hill.html): the rooms behind its
// dwelling fronts, as targets/hill/8ay0-hill-rooms-plan.js lays them (HILLROOMS.plan: HILL_ROOMS[d], one plan a decay; the
// intact site at d 0, the ruin at d 1, each at HILL_SITE[d].x, .z, not turned) and 8ay1-hill-rooms-draw.js draws them.
// A room is a sector of the level's slot: s0..s1 along the contour (the angle thOf(l, s)), r0..r1 out from the axis, floor y
// (the deck as drawn) and clearance h (to the soffit). Each bay's inner street (P.streets) is a room too, unfurnished; the
// streets of neighbouring bays on a level are linked (the cross walls are cut for the street). The doors are where the drawing
// cuts them (8ay1 door()): the front room and the first deep band onto the street, each deeper band into the band in front,
// and the front room's door in its facade onto the gallery (the middle opening; a shop's whole front is open, its middle
// opening taken), which is the way out. The plan's own access graph (terraces, stairs, climbs, cores) is not used: the
// gallery is the outside here. Destroyed rooms are left out (fallen in, their walls broken by design).
// The pieces are the drawing's probe points (the centre of every kit box laid, WM.userData.probePoints), each given to the
// standing room whose outline holds it between its floor and soffit. The rooms' banks (hrBox, hrEye, hrWater, hrGlow,
// hrEmber) are pieces, never walls: a sealed door's slab and an unlooted front's shutter are not read as wall.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;const PIECES={};
const BANKS=['hrBox','hrEye','hrWater','hrGlow','hrEmber'];
const GROUP=10;                                         /* levels a unit: keeps each unit's index and unclaimed grid small */
function sector(l,s0,s1,r0,r1,ox,oz){const th=s=>HILLROOMS.thOf(l,s),n=Math.max(1,Math.ceil((s1-s0)/2)),P=[];
 for(let i=0;i<=n;i++){const t=th(s0+(s1-s0)*i/n);P.push([R3(ox+r1*Math.cos(t)),R3(oz+r1*Math.sin(t))]);}
 for(let i=n;i>=0;i--){const t=th(s0+(s1-s0)*i/n);P.push([R3(ox+r0*Math.cos(t)),R3(oz+r0*Math.sin(t))]);}return P;}
function area(P){let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);return R3(Math.abs(a)/2);}
function inPoly(x,z,P){let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];
 if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;}
function at(l,s,r,ox,oz){const t=HILLROOMS.thOf(l,s);return[R3(ox+r*Math.cos(t)),R3(oz+r*Math.sin(t))];}
/* the walls mesh of site d: the one standing at the site's axis, else the d-th drawn (the decays are drawn in order). Its probe
   points are in the site's frame (8ay1 put(): pol() before the kit's offset), so a point's world position is the site's axis plus it */
function wallsMesh(d,ox){const L=[];scene.traverse(o=>{if(o.userData&&o.userData.hillRooms&&o.userData.probePoints){o.updateMatrixWorld(true);L.push(o);}});
 return L.find(o=>Math.abs(o.matrixWorld.elements[12]-ox)<1&&Math.abs(ox)>1)||L[d]||null;}
function build(){if(ROOMS)return;ROOMS=[];UNITS=[];
 if(typeof HILL_ROOMS==='undefined'||typeof HILL_SITE==='undefined')return;
 HILL_ROOMS.forEach((P,d)=>{if(!P)return;const site=HILL_SITE[d];if(!site)return;const ox=site.x||0,oz=site.z||0;
  const tag=d?'ruin':'intact',mine=[],byId={},cy=(l,s,r,y)=>{const c=HILLROOMS.ceilY(l,s,r);return c==null?y+3:c;};
  const bays=P.bays.filter(b=>b.ok&&!b.coreBay&&b.street&&b.rooms&&b.rooms.length);
  bays.forEach(bay=>{const l=bay.l,st=bay.street,sm=(bay.s0+bay.s1)/2,W=bay.s1-bay.s0;
   if(st.gone)return;
   const door=r=>sm+(r.zone==='front'||r.band%2?-1:1)*Math.min(3,W*.25);
   const sid=tag+':'+bay.id+'.st';
   const S={id:sid,name:'inner street',use:'street',building:'level '+l,unit:tag+'.L'+Math.floor(l/GROUP)*GROUP,drawn:true,
    y:R3(st.y),h:R3(Math.max(2,cy(l,sm,(st.r0+st.r1)/2,st.y)-st.y)),poly:sector(l,bay.s0,bay.s1,st.r0,st.r1,ox,oz),circle:null,box:null,
    doors:[],furnish:false,outdoor:false,roof:false,stair:false,storey:l,tier:null,links:[],_l:l,_b:bay.b};
   S.area=area(S.poly);mine.push(S);byId[sid]=S;
   bay.rooms.forEach(r=>{if(r.fate==='destroyed')return;const id=tag+':'+r.id;
    const R={id,name:r.name||r.kind,use:r.kind,building:'level '+l,unit:S.unit,drawn:true,y:R3(r.y),h:R3(r.h),
     poly:sector(l,r.s0,r.s1,r.r0,r.r1,ox,oz),circle:null,box:null,doors:[],furnish:true,outdoor:false,roof:false,stair:false,
     storey:l,tier:null,fate:r.fate,_r:r};
    R.area=area(R.poly);
    const a=door(r);
    if(r.zone==='front'){const p=at(l,a,st.r1,ox,oz);R.doors.push({id:id+'>st',x:p[0],z:p[1],w:1.5,to:sid,out:false});
     /* the facade's door (8ay1 facade(): the openings in a row, the door the middle one; a shop's front open) */
     const shop=r.use==='comm',pitch=shop?4.4:3.3,n=Math.max(1,Math.round((W-.8)/pitch)),step=(W-.8)/n,ow=step-(shop?.6:1),
      i=Math.floor(n/2),c=bay.s0+.4+(i+.5)*step,q=at(l,c,r.r1+.4,ox,oz);
     R.doors.push({id:id+'>out',x:q[0],z:q[1],w:R3(Math.max(.8,ow)),to:'outside',out:true});}
    else{const fr=r.band>0?bay.rooms.find(q=>q.zone==='deep'&&q.band===r.band-1):null;
     if(fr){if(fr.fate==='destroyed')return;const p=at(l,a,r.r1,ox,oz);R.doors.push({id:id+'>'+fr.id.split('.').pop(),x:p[0],z:p[1],w:1.5,to:tag+':'+fr.id,out:false});}
     else{const p=at(l,a,st.r0,ox,oz);R.doors.push({id:id+'>st',x:p[0],z:p[1],w:1.5,to:sid,out:false});}}
    mine.push(R);byId[id]=R;});});
  /* neighbouring bays' streets on a level: the cross wall is cut for the street (8ay1 radWall's gap) */
  const byLB=new Map(mine.filter(m=>m.use==='street').map(m=>[m._l+':'+m._b,m]));
  byLB.forEach((m,k)=>{const nb=byLB.get(m._l+':'+(m._b+1));if(nb){m.links.push(nb.id);nb.links.push(m.id);}});
  /* the pieces: the drawing's probe points, each to the room whose outline holds it between its floor and its soffit */
  const WM=wallsMesh(d,ox),pts=WM?WM.userData.probePoints:[],e=WM?[0,0,0,0,0,0,0,0,0,0,0,0,ox,0,oz]:null;
  const rooms=mine.filter(m=>m.furnish),cell=8,grid=new Map(),key=(i,j)=>i+','+j;
  rooms.forEach(m=>{PIECES[m.id]=[];let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;m.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});
   for(let i=Math.floor(x0/cell);i<=Math.floor(x1/cell);i++)for(let j=Math.floor(z0/cell);j<=Math.floor(z1/cell);j++){const k=key(i,j);(grid.get(k)||grid.set(k,[]).get(k)).push(m);}});
  for(let i=0;e&&i+2<pts.length;i+=3){const x=pts[i]+e[12],y=pts[i+1]+e[13],z=pts[i+2]+e[14];
   const L=grid.get(key(Math.floor(x/cell),Math.floor(z/cell)));if(!L)continue;
   const m=L.find(q=>y>q.y-.3&&y<q.y+q.h+.3&&inPoly(x,z,q.poly));if(m){const l=m.storey,rr=Math.hypot(x-ox,z-oz);let th=Math.atan2(z-oz,x-ox)-hillAng(l);th-=2*Math.PI*Math.round(th/(2*Math.PI));
    const fy=HILLROOMS.floorY(l,th*hillRad(l),rr);PIECES[m.id].push({key:'hrBox',x:R3(x),y:R3(isFinite(fy)?fy:m.y),z:R3(z),ry:0});}}
   /* a probe point is a box's centre, not its foot: the piece is given at the deck's height under it, as the plan computes it
      (HILLROOMS.floorY at the point's s and r: a deep room's deck falls a metre and more from front to back), so "over a void"
      asks whether that deck is drawn there (the first run, at the centres, read 3,368 pieces over a void; the second, at the
      room's floor + 0.4, 3,908) */
  mine.forEach(m=>{delete m._r;delete m._l;delete m._b;});ROOMS.push(...mine);
  /* units: ten levels each, a site at a time */
  const by={};mine.forEach(m=>(by[m.unit]=by[m.unit]||[]).push(m));
  Object.keys(by).sort((a,b)=>+a.split('.L')[1]-+b.split('.L')[1]).forEach(u=>{const L=by[u];let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const lv={};
   L.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});(lv[r.storey]=lv[r.storey]||[]).push(r.y);});
   const levels=Object.keys(lv).map(Number).sort((a,b)=>a-b).map(l=>{const ys=lv[l].sort((a,b)=>a-b);return{y:R3(ys[ys.length>>1]),name:'level '+l};});
   const l0=+u.split('.L')[1];
   UNITS.push({id:u,name:(d?'the ruined Hill':'the intact Hill')+', levels '+l0+'-'+(l0+GROUP-1),rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels,cell:2,onlyLevels:true});});});}
/* the terraces' planting (leaf cards, vines, moss, planters' greens) is not architecture: the gallery's ways out read "under kit:leafCard" */
const PLANTS=['leafCard','vine','moss'];
function isBank(o){try{const K=KIT.meshes||{};return BANKS.some(n=>K[n]===o)||PLANTS.some(n=>K[n]===o);}catch(e){return false;}}
window.ASBUILT_ADAPTER={name:'The Hill Arcology (Stair)',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&r.use!=='street';},showFloor(){},prepare(){return null;},
 label(o){let p=o;while(p&&!p.name)p=p.parent;const m=Array.isArray(o.material)?o.material[0]:o.material;
  try{const K=KIT.meshes||{};for(const n in K)if(K[n]===o)return 'kit:'+n;}catch(e){}
  return (o.name||(m&&m.name)||'mesh')+(p&&p!==o?' in '+p.name:'');},
 classify(o,f){if(isBank(o))return null;if(f.furniture||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain)return 'ground';
  if(f.probeSkip&&!f.hillRooms)return null;
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.people||f.biome||f.lodCopy);}};
})();
