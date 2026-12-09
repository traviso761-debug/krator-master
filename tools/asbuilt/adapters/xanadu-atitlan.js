// tools/asbuilt/adapters/xanadu-atitlan.js: the Atitlan stone houses' sheet (kits/xanadu build.py --atitlan,
// dist/xanadu-atitlan.html; kits/xanadu/ATITLAN.md). The houses have no interiors yet: each storey is drawn as a solid block
// of stone, so what this reads back is the way up outside them, the roof stair and the deck it serves (2026-12-08). Each stair
// records its rooms in its group's frame (88od-xat-houses.js xatStair: G.userData.xatwalks[].rooms):
//   the foot (entry: the yard or the uphill street), each storey's two flights (stair rooms: their floor a slope, the probe
//   leaves their floors to the walk audit, verify.py atitlan-stair-walk), the half landing between them and the landing at
//   the next floor, the roof landing and the roof deck; linked foot to deck.
// The landings and the deck are open to the sky (noCeil): their drawn floors are checked against the record, their ceilings
// not. A unit is a house's lot and light well; its levels the storeys' floors and the deck. The storeys' blocks are unclaimed
// volume until the houses have interiors (ATITLAN.md, Follow-ups): the run counts them, it does not hide them.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;
function build(){if(ROOMS)return;ROOMS=[];UNITS=[];scene.updateMatrixWorld(true);let n=0;
 scene.traverse(o=>{const ws=o.userData&&o.userData.xatwalks;if(!ws||!ws.length)return;const m=o.matrixWorld;
  const W=(x,y,z)=>{const v=new THREE.Vector3(x,y,z).applyMatrix4(m);return [R3(v.x),R3(v.y),R3(v.z)];};
  for(const w of ws){if(!w.rooms)continue;const u='h'+(++n),hs=w.house,mine=[];
   for(const r of w.rooms){const b=r.box,P=[[b[0],b[1]],[b[2],b[1]],[b[2],b[3]],[b[0],b[3]]].map(([x,z])=>{const q=W(x,r.y,z);return [q[0],q[2]];});
    const y=W(b[0],r.y,b[1])[1],slope=r.slope?{a:W(...r.slope.a),b:W(...r.slope.b)}:null;
    mine.push({id:u+':'+r.id,name:r.name,use:r.stair?'stair':r.roof?'roof deck':'landing',building:w.name,unit:u,drawn:true,y,h:r.stair?2.2:2.4,
     poly:P,circle:null,box:null,doors:[],area:R3(Math.abs((b[2]-b[0])*(b[3]-b[1]))),furnish:false,outdoor:false,roof:!!r.roof,stair:!!r.stair,
     noCeil:true,sheet:'',storey:0,tier:null,links:(r.links||[]).map(l=>u+':'+l),entry:!!r.entry,_slope:slope});}
   ROOMS.push(...mine);
   const c=[[hs.x0,hs.z0],[hs.x1,hs.z0],[hs.x1,hs.z1],[hs.x0,hs.z1]].map(([x,z])=>W(x,0,z));
   const xs=c.map(q=>q[0]),zs=c.map(q=>q[2]),oy=W(0,0,0)[1];
   UNITS.push({id:u,name:w.name,rect:{x0:Math.min(...xs)-.5,x1:Math.max(...xs)+.5,z0:Math.min(...zs)-.5,z1:Math.max(...zs)+.5},
    levels:hs.ys.map((y,j)=>({y:R3(y+oy),name:j===hs.ys.length-1?'roof deck':'storey '+(j+1)})),cell:1});}});}
/* a flight's floor: its slope from a to b, projected */
function slopeY(r,x,z){const s=r._slope;if(!s)return null;const dx=s.b[0]-s.a[0],dz=s.b[2]-s.a[2],l=dx*dx+dz*dz||1,t=Math.max(0,Math.min(1,((x-s.a[0])*dx+(z-s.a[2])*dz)/l));return s.a[1]+(s.b[1]-s.a[1])*t;}
window.ASBUILT_ADAPTER={name:'Xanadu - Atitlan stone houses (the roof stairs)',
 units(){build();return UNITS;},rooms(){build();return ROOMS.map(r=>{const q=Object.assign({},r);delete q._slope;return q;});},pieces(){return null;},
 shouldFurnish(){return false;},showFloor(){},prepare(){return null;},
 floorAt(r,x,z){build();const R=ROOMS.find(q=>q.id===r.id);return R?slopeY(R,x,z):null;},
 stairs(){build();return ROOMS.filter(r=>r.stair).map(r=>{const s=r._slope;return {poly:r.poly,y0:Math.min(s.a[1],s.b[1]),y1:Math.max(s.a[1],s.b[1])};});},
 label(o){const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||(o.isInstancedMesh?'kit items':'merged stone'));},
 classify(o,f){if(f.probeSkip||f.furniture||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain||f.ground)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;
  if(m&&m.transparent&&m.opacity<.95)return null;return 'arch';},
 snapKeep(o,f){return !(f.people||f.biome||f.lodCopy);}};
})();
