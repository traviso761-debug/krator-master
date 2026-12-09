// tools/asbuilt/adapters/xanadu-atitlan.js: the Atitlan stone houses' sheet (kits/xanadu build.py --atitlan,
// dist/xanadu-atitlan.html; kits/xanadu/ATITLAN.md). Two kinds of rooms are read back, one unit a house:
//   the interiors (2026-12-09): each house's planned, furnished rooms (88ob XATMOD.interior, drawn hollow round them by 88od,
//   furnished by targets/atitlan/94a, which keeps them in window._atlRooms with their doors and pieces and the houses in
//   window._interiors.units with their inside stairs): rooms with doors (a street door is a way out), furnished, the inside
//   stairs linking the rooms they join;
//   the roof stair (2026-12-08): each walked roof's open stair in the light well, its rooms in its group's frame (88od xatStair:
//   G.userData.xatwalks[].rooms): the foot (entry: the yard or the uphill street), each storey's two flights (stair rooms: their
//   floor a slope, the probe leaves their floors to the walk audit, verify.py atitlan-stair-walk), the half landing between them
//   and the landing at the next floor, the roof landing and the roof deck; linked foot to deck. The landings and the deck are
//   open to the sky (noCeil): their drawn floors are checked against the record, their ceilings not.
// A cellar (1.2 m, a store lit by grilles) is not planned and stays solid stone: the run counts it as unclaimed volume.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null,PIECES=null;
const bbox=P=>{const xs=P.map(p=>p[0]),zs=P.map(p=>p[1]);return{x0:Math.min(...xs),x1:Math.max(...xs),z0:Math.min(...zs),z1:Math.max(...zs)};};
const lvAdd=(L,y,name)=>{if(!L.some(q=>Math.abs(q.y-y)<.5))L.push({y:R3(y),name});};
function build(){if(ROOMS)return;ROOMS=[];UNITS=[];PIECES={};scene.updateMatrixWorld(true);
 /* the interiors: a unit a house, its rooms, the inside stairs as links */
 const I=window._interiors||{},AR=window._atlRooms||[],byHouse={};
 for(const r of AR)(byHouse[r.house]=byHouse[r.house]||[]).push(r);
 for(const U of I.units||[]){const rs=byHouse[U.id]||[];if(!rs.length)continue;const ids=new Set(rs.map(r=>r.id));
  const find=id=>id==null?null:ids.has(id)?id:(rs.find(r=>r.id.endsWith('.'+String(id).split('.').pop()))||{}).id||null;
  const links={};for(const s of U.stairs||[]){const a=find(s.rooms&&s.rooms[0]),b=find(s.rooms&&s.rooms[1]);if(a&&b){(links[a]=links[a]||[]).push(b);(links[b]=links[b]||[]).push(a);}}
  let B={x0:Infinity,x1:-Infinity,z0:Infinity,z1:-Infinity};const L=[];
  for(const r of rs){const b=bbox(r.poly);B={x0:Math.min(B.x0,b.x0),x1:Math.max(B.x1,b.x1),z0:Math.min(B.z0,b.z0),z1:Math.max(B.z1,b.z1)};lvAdd(L,r.y,'storey '+(L.length+1));
   PIECES[r.id]=r.placed;
   ROOMS.push({id:r.id,name:r.kind,use:r.kind,building:U.name,unit:U.id,drawn:true,y:R3(r.y),h:R3(r.h),poly:r.poly,circle:null,box:null,
    doors:(r.doors||[]).map((d,k)=>{const to=d.to==='street'?null:find(d.to);return{id:d.id||r.id+'.d'+k,x:d.at[0],z:d.at[1],w:d.w,to,out:d.to==='street'};}),
    area:R3(r.area||0),furnish:true,outdoor:false,roof:false,stair:false,noCeil:false,sheet:'',storey:r.level|0,tier:null,links:links[r.id]||[],entry:false});}
  UNITS.push({id:U.id,name:U.name,rect:{x0:B.x0-.6,x1:B.x1+.6,z0:B.z0-.6,z1:B.z1+.6},levels:L.sort((a,b)=>a.y-b.y),cell:1,_stairs:U.stairs||[]});}
 /* the roof stairs, each into the house it serves (the unit its lot overlaps most), else a unit of its own */
 let n=0;
 scene.traverse(o=>{const ws=o.userData&&o.userData.xatwalks;if(!ws||!ws.length)return;const m=o.matrixWorld;
  const W=(x,y,z)=>{const v=new THREE.Vector3(x,y,z).applyMatrix4(m);return [R3(v.x),R3(v.y),R3(v.z)];};
  for(const w of ws){if(!w.rooms)continue;const hs=w.house;
   const c=[[hs.x0,hs.z0],[hs.x1,hs.z0],[hs.x1,hs.z1],[hs.x0,hs.z1]].map(([x,z])=>W(x,0,z)),xs=c.map(q=>q[0]),zs=c.map(q=>q[2]),oy=W(0,0,0)[1];
   const rc={x0:Math.min(...xs)-.5,x1:Math.max(...xs)+.5,z0:Math.min(...zs)-.5,z1:Math.max(...zs)+.5};
   const ov=U=>Math.max(0,Math.min(rc.x1,U.rect.x1)-Math.max(rc.x0,U.rect.x0))*Math.max(0,Math.min(rc.z1,U.rect.z1)-Math.max(rc.z0,U.rect.z0));
   let U=null,best=0;for(const q of UNITS){const a=ov(q);if(a>best){best=a;U=q;}}
   if(!U||best<4){U={id:'stair'+(++n),name:w.name,rect:rc,levels:[],cell:1,_stairs:[]};UNITS.push(U);}
   else U.rect={x0:Math.min(U.rect.x0,rc.x0),x1:Math.max(U.rect.x1,rc.x1),z0:Math.min(U.rect.z0,rc.z0),z1:Math.max(U.rect.z1,rc.z1)};
   hs.ys.forEach((y,j)=>lvAdd(U.levels,y+oy,j===hs.ys.length-1?'roof deck':'storey '+(j+1)));U.levels.sort((a,b)=>a.y-b.y);
   const u=U.id+':stair';
   for(const r of w.rooms){const b=r.box,P=[[b[0],b[1]],[b[2],b[1]],[b[2],b[3]],[b[0],b[3]]].map(([x,z])=>{const q=W(x,r.y,z);return [q[0],q[2]];});
    const y=W(b[0],r.y,b[1])[1],slope=r.slope?{a:W(...r.slope.a),b:W(...r.slope.b)}:null;
    ROOMS.push({id:u+':'+r.id,name:r.name,use:r.stair?'stair':r.roof?'roof deck':'landing',building:w.name,unit:U.id,drawn:true,y,h:r.stair?2.2:2.4,
     poly:P,circle:null,box:null,doors:[],area:R3(Math.abs((b[2]-b[0])*(b[3]-b[1]))),furnish:false,outdoor:false,roof:!!r.roof,stair:!!r.stair,
     noCeil:true,sheet:'',storey:0,tier:null,links:(r.links||[]).map(l=>u+':'+l),entry:!!r.entry,_slope:slope});}}});}
/* a flight's floor: its slope from a to b, projected */
function slopeY(r,x,z){const s=r._slope;if(!s)return null;const dx=s.b[0]-s.a[0],dz=s.b[2]-s.a[2],l=dx*dx+dz*dz||1,t=Math.max(0,Math.min(1,((x-s.a[0])*dx+(z-s.a[2])*dz)/l));return s.a[1]+(s.b[1]-s.a[1])*t;}
window.ASBUILT_ADAPTER={name:'Xanadu - Atitlan stone houses (the interiors and the roof stairs)',
 units(){build();return UNITS.map(U=>{const q=Object.assign({},U);delete q._stairs;return q;});},
 rooms(){build();return ROOMS.map(r=>{const q=Object.assign({},r);delete q._slope;return q;});},
 pieces(id){build();const P=PIECES[id];return P?P.map(p=>({key:p.key,x:p.x,y:p.y,z:p.z,ry:p.ry})):null;},
 shouldFurnish(r){return !!r.furnish;},showFloor(){},prepare(){return null;},
 floorAt(r,x,z){build();const R=ROOMS.find(q=>q.id===r.id);return R?slopeY(R,x,z):null;},
 /* the roof stairs' flights, and the inside stairs' runs (foot to top, their width) */
 stairs(){build();const out=ROOMS.filter(r=>r.stair).map(r=>{const s=r._slope;return {poly:r.poly,y0:Math.min(s.a[1],s.b[1]),y1:Math.max(s.a[1],s.b[1])};});
  for(const U of UNITS)for(const s of U._stairs){if(!s.foot||!s.top)continue;const dx=s.top[0]-s.foot[0],dz=s.top[1]-s.foot[1],l=Math.hypot(dx,dz)||1,nx=-dz/l*s.w/2,nz=dx/l*s.w/2;
   out.push({poly:[[s.foot[0]+nx,s.foot[1]+nz],[s.top[0]+nx,s.top[1]+nz],[s.top[0]-nx,s.top[1]-nz],[s.foot[0]-nx,s.foot[1]-nz]],y0:s.y0,y1:s.y1});}
  return out;},
 label(o){const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||(o.isInstancedMesh?'kit items':'merged stone'));},
 classify(o,f){if(f.probeSkip||f.furniture||f.interiors||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain||f.ground)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;
  if(m&&m.transparent&&m.opacity<.95)return null;return 'arch';},
 snapKeep(o,f){return !(f.people||f.biome||f.lodCopy);}};
})();
