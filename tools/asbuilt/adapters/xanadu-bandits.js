// tools/asbuilt/adapters/xanadu-bandits.js: the Black Ninth camp kit's sheet (kits/xanadu build.py --bandits,
// dist/xanadu-bandits.html; kits/xanadu/PLAN-BANDITS.md, XB4). One unit a house: its planned, furnished rooms (88ze
// XBMOD.interior, drawn hollow round them by 88zg, furnished by targets/bandits/94b, which keeps them in window._xbRooms with their
// doors and pieces and the houses in window._interiors.units with their inside ladders): rooms with doors (an outside door is a way
// out), furnished, the inside ladders linking the rooms they join. The tents' and the cells' rooms are explicit (no ladders); a
// shattered house is drawn solid and not read. The Atitlan adapter's interiors half (xanadu-atitlan.js), without the roof stairs.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null,PIECES=null;
const bbox=P=>{const xs=P.map(p=>p[0]),zs=P.map(p=>p[1]);return{x0:Math.min(...xs),x1:Math.max(...xs),z0:Math.min(...zs),z1:Math.max(...zs)};};
const lvAdd=(L,y,name)=>{if(!L.some(q=>Math.abs(q.y-y)<.5))L.push({y:R3(y),name});};
function build(){if(ROOMS)return;ROOMS=[];UNITS=[];PIECES={};scene.updateMatrixWorld(true);
 const I=window._interiors||{},AR=window._xbRooms||[],byHouse={};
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
  UNITS.push({id:U.id,name:U.name,rect:{x0:B.x0-.6,x1:B.x1+.6,z0:B.z0-.6,z1:B.z1+.6},levels:L.sort((a,b)=>a.y-b.y),cell:1,_stairs:U.stairs||[]});}}
window.ASBUILT_ADAPTER={name:'Xanadu - the Black Ninth camp kit (the interiors)',
 units(){build();return UNITS.map(U=>{const q=Object.assign({},U);delete q._stairs;return q;});},
 rooms(){build();return ROOMS.map(r=>Object.assign({},r));},
 pieces(id){build();const P=PIECES[id];return P?P.map(p=>({key:p.key,x:p.x,y:p.y,z:p.z,ry:p.ry})):null;},
 shouldFurnish(r){return !!r.furnish;},showFloor(){},prepare(){return null;},
 floorAt(){return null;},
 /* the inside ladders' runs (foot to top, their width) */
 stairs(){build();const out=[];
  for(const U of UNITS)for(const s of U._stairs){if(!s.foot||!s.top)continue;const dx=s.top[0]-s.foot[0],dz=s.top[1]-s.foot[1],l=Math.hypot(dx,dz)||1,nx=-dz/l*s.w/2,nz=dx/l*s.w/2;
   out.push({poly:[[s.foot[0]+nx,s.foot[1]+nz],[s.top[0]+nx,s.top[1]+nz],[s.top[0]-nx,s.top[1]-nz],[s.foot[0]-nx,s.foot[1]-nz]],y0:s.y0,y1:s.y1});}
  return out;},
 label(o){const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||(o.isInstancedMesh?'kit items':'merged stone'));},
 classify(o,f){if(f.probeSkip||f.furniture||f.interiors||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain||f.ground)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;
  if(m&&m.transparent&&m.opacity<.95)return null;return 'arch';},
 snapKeep(o,f){return !(f.people||f.biome||f.lodCopy);}};
})();
