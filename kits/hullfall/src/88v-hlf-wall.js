// prefix: hlf
// ================================================================= THE WALL SHEET: a stretch of Hullfall's crater wall as HLFIX.village lays it (H3)
/* [draw]. Three neighbouring overhangs of HLFIX.OVERHANGS (the run with the most shade under it), each at its place on the crater's
   floor edge, with the homes and forges HLFIX.village put under it. The sheet's frame is the middle overhang's: x along the wall,
   +z toward the crater's middle. Each plate is watched by core/ruins apart. */
const HLF_WALL=(function(){const O=HLFIX.OVERHANGS;let top=null,bi=0;
 /* the tightest run of three (the least bearing from the first to the last), its shade breaking a tie */
 const span=(a,c)=>((c.bearing-a.bearing)%360+360)%360;
 for(let i=0;i<O.length;i++){const a=O[i],c=O[(i+2)%O.length],sc=-span(a,c)*1e4+a.shade+O[(i+1)%O.length].shade+c.shade;if(top==null||sc>top){top=sc;bi=i;}}
 const best=O[bi].shade+O[(bi+1)%O.length].shade+O[(bi+2)%O.length].shade;
 const run=[O[bi],O[(bi+1)%O.length],O[(bi+2)%O.length]],mid=run[1],c=Math.cos(mid.ry),s=Math.sin(mid.ry);
 /* world -> the middle overhang's frame (the inverse of W's: local z maps to (sin ry, cos ry)) */
 const loc=(x,z)=>{const dx=x-mid.x,dz=z-mid.z;return{x:dx*c-dz*s,z:dx*s+dz*c};};
 const V=HLFIX.village(),parts=run.map(ov=>{const p=loc(ov.x,ov.z);return{ov,x:p.x,z:p.z,ry:ov.ry-mid.ry,homes:V.records.filter(r=>r.under===ov.id)};});
 let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;for(const q of parts){const r=Math.hypot(q.ov.chord/2+6,q.ov.depth+22);x0=Math.min(x0,q.x-r);x1=Math.max(x1,q.x+r);z0=Math.min(z0,q.z-r);z1=Math.max(z1,q.z+r);}
 return{parts,w:Math.ceil(x1-x0),d:Math.ceil(z1-z0),cx:(x0+x1)/2,cz:(z0+z1)/2,shade:best};})();
function hlfWall(o){const S=HLF_WALL;
 W(-S.cx,0,-S.cz,0,()=>{for(const q of S.parts)W(q.x,0,q.z,q.ry,()=>W(0,0,q.ov.depth/2,0,()=>{hlfOverhang(Object.assign({back:14},q.ov));
   for(const h of q.homes)hlfMini(h.piece,h.lx,h.lz,0);}));});
 for(const q of S.parts){const c=Math.cos(q.ry),s=Math.sin(q.ry),dz=q.ov.depth/2;
  hlfRuin({w:q.ov.chord+8,d:q.ov.depth+14,part:q.ov.id,dx:q.x-S.cx+dz*s,dz:q.z-S.cz+dz*c,dry:q.ry});}
 return{rooms:0,homes:S.parts.reduce((a,q)=>a+q.homes.length,0)};}
let HLF_WALL_LAST=null;
if(typeof defBuilding==='function')defBuilding({key:'hlf-wall',name:'Hullfall, a stretch of the crater wall',seed:9661,cut:false,w:HLF_WALL.w,d:HLF_WALL.d,h:46,budget:1500000,
 tags:{types:['dwelling-multi','industry'],wealth:'poor',style:'hullfall',role:'quarter'},front:{x:0,yaw:0},
 note:'Three of the crater wall\'s overhangs as HLFIX.village lays them, the homes and forges in their shade (kits/hullfall/PLAN.md)',
 build(o){if(typeof CURREC!=='undefined'&&CURREC){CURREC.hlf='wall';CURREC.ix={skip:'a quarter: its houses are drawn bodies'};}
  const out=hlfWall(o||{});HLF_WALL_LAST={homes:out.homes,parts:HLF_WALL.parts.map(q=>q.ov.id)};HLK.drawn.push({id:'wall',key:'hlf-wall',rooms:0,homes:out.homes});}});
