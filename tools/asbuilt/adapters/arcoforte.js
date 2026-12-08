// asbuilt-init: xanadu
// tools/asbuilt/adapters/arcoforte.js: Arcoforte (kits/arcoforte, dist/arcoforte.html). Its twelve cutaway units are planned on
// kits/ancients-interiors' plates (src/31-af-interiors.js AF_INT.buildPlans: units[].storeys[].rooms, each {id, kind, poly,
// y, h, level, doors [{at, w, to}], furnish}, in world metres) and kept by the host (75-af-interiors-host.js) as
// ARCOFORTE_HOST.built. The host draws a unit's storeys only when its cutaway opens (ensureUnitView: the partitions
// 'af:walls:<storey>', gapped at the doors, and the slab, all probeSkip); the trigger opens every unit at its top storey so
// every storey is drawn, and the walls are read though the page marks them probeSkip. The pieces come from
// KratorInteriors.furnishRoom (xanadu.init.js keeps each call): AF_INT.furnishAll runs it through AI.furnishPlan.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;const PIECES={};
const OUT=/court|deck|terrace|roof|yard|garden|plaza|balcony|street|park/i,STAIR=/stair|lift|shaft|ramp|ladder|flight|core/i;
let OPENED=false;
function open(){if(OPENED)return;OPENED=true;const H=window.ARCOFORTE_HOST;if(!H||!H.cutawayUnits)return;
 H.cutawayUnits.forEach(cu=>{try{H.showUnit(cu,cu.levels.length-1);}catch(e){console.warn('asbuilt arcoforte',cu.id,e);}});scene.updateMatrixWorld(true);}
function build(){if(ROOMS)return;open();ROOMS=[];UNITS=[];const H=window.ARCOFORTE_HOST;if(!H||!H.built)return;
 const pz={};(window.__ASB_ROOMS||[]).forEach(e=>{pz[e.room.id]=e.pieces;});   /* the last furnishing of a room wins */
 H.built.units.forEach(U=>{const u=U.id,mine=[],byId={};
  U.storeys.forEach(St=>(St.rooms||[]).forEach(r=>{if(!r.poly||r.poly.length<3)return;const P=r.poly.map(p=>[R3(p[0]),R3(p[1])]);
   let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);
   const kept=St.kept!=null?St.kept:U.kept;
   const room={id:u+':'+r.id,name:r.kind||'room',use:r.kind,building:U.name||u,unit:u,drawn:true,y:R3(r.y!=null?r.y:St.y),h:R3(r.h||St.h||3),
    poly:P,circle:null,box:null,doors:[],area:R3(Math.abs(a)/2),furnish:kept&&r.furnish!==false&&!/corr|aisle/.test(r.id),
    outdoor:OUT.test(r.kind||'')||!!r.open,roof:false,stair:STAIR.test(r.kind||''),sheet:'',storey:r.level!=null?r.level:(St.level||0),tier:null,_r:r};
   mine.push(room);byId[r.id]=room;}));
  mine.forEach(room=>{const r=room._r;room.doors=(r.doors||[]).map((d,j)=>{const t=d.to&&d.to!=='street'?byId[d.to]:null;
    return {id:room.id+'>'+(t?String(d.to).split('.').pop():'out')+(j?'#'+j:''),x:R3(d.at[0]),z:R3(d.at[1]),w:d.w,to:t?t.id:'outside',out:!t};});
   PIECES[room.id]=room.furnish?(pz[r.id]||[]):null;delete room._r;});
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;mine.forEach(r=>r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);}));
  UNITS.push({id:u,name:U.name||u,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:U.storeys.map((St,j)=>({y:St.y,name:St.levelName||(j?'storey '+(j+1):'ground')}))});});}
const up=(o,re)=>{let p=o;while(p){if(re.test(p.name||''))return true;p=p.parent;}return false;};
window.ASBUILT_ADAPTER={name:'Arcoforte',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&!r.outdoor&&!r.stair;},showFloor(){},prepare(){return null;},
 label(o){let p=o;while(p&&!p.name)p=p.parent;const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||'mesh')+(p&&p!==o?' in '+p.name:'');},
 // a door leaf (core/door, userData.door) is a door; the cutaway's furniture batch ('af:furn:') is furniture; the storeys'
 // partitions and slabs ('af:storey:') are walls though probeSkip
 classify(o,f){if((o.userData&&o.userData.door)||/\.leaf\d+$/.test(o.name||''))return null;if(up(o,/^af:furn:/))return null;
  if(up(o,/^af:storey:/))return 'arch';
  if(f.probeSkip||f.furniture||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){if(up(o,/^af:(storey|furn):/))return true;return !(f.people||f.biome||f.lodCopy)&&(!f.probeSkip||!!f.furniture);}};
})();
