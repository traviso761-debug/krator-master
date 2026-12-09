// asbuilt-query: ?interiors=1
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/torus.js: Torus (settlements/torus, dist/torus.html), Voth's vassal city in the Ancients' ring. As Drum
// (adapters/drum.js): the Rinkvolk's SW-Arcology and Post-Apoc buildings planned by kits/interiors with ?interiors=1
// (src/8bh-torus-vernacular.js), kept by xanadu.init.js; the stage-4 landmarks (the Board Hall, the emissary's house, the
// ordinators, the Cider Hall, the domes) have no room records and are read through their cutaway units (TORUS_CUTAWAY_UNITS)
// for the drawn volume alone.
//
// The arcology (forest_ring_arcology) is read from its plan, TORUS_STAGE4.arcology (src/34-torus-stage4-arcology.js): every
// walkable slab is a room record (its kind the use, its polygon the outline, 3 m tall, its ceiling not checked: the decks are
// open to the barrel), linked to the slabs it shares an edge or overlaps with at the same height and to the slabs at each end
// of a stair. The way in is the seven open Foot Portals (the foot_portal_avenue slabs). The pieces are the plan's furn items,
// each given to the slab it stands on; a piece's key carries the room the plan names for it (key@room). A unit per level
// (L1..L5), planes at the slabs' heights only, 2 m samples over the large ones: the whole arcology as one unit at 1 m and every
// 4.5 m ran past the harness's 25-minute stall watchdog. window.__ASB_ARC holds what does not fit a finding (stairs whose end
// is on no slab, pieces on no slab) for a peval afterwards.
window.ASBUILT_XA=(function(){
 const R3=v=>Math.round(v*1000)/1000;
 // the land (K5): the stage's terrain (userData.ground, flagged probeSkip for the page's own probe), the city earth, the
 // lot plinths, the terrace benches, roads and lanes: indexed as ground, so a dome on the terrain stands on a floor
 const GROUND_NAME=/lot_plinths|terrace_(loam|pasture|orchard_soil|grain_tilth|built_aprons|roads)|farm_lanes/;
 const isGround=(o,f)=>{if(f.ground||f.isGround)return true;let p=o;while(p){if(GROUND_NAME.test(p.name||''))return true;p=p.parent;}
  const D=typeof DRUM_DRAW!=='undefined'?DRUM_DRAW:typeof TORUS_DRAW!=='undefined'?TORUS_DRAW:null,M=D&&D.MATS,m=Array.isArray(o.material)?o.material[0]:o.material;
  return !!(M&&m&&(m===M.cityEarth||m===M.plazaPave));};
 const ex=o=>{let p=o;while(p){if(/furniture|doors_root|lot_plinths/i.test(p.name||''))return true;p=p.parent;}return false;};
 const unitOf=U=>{let r;if(U.r)r={x0:U.x-U.r,x1:U.x+U.r,z0:U.z-U.r,z1:U.z+U.r};else{const e=Math.hypot(U.w||20,U.d||20)/2+2;r={x0:U.x-e,x1:U.x+e,z0:U.z-e,z1:U.z+e};}
  return {id:U.id,name:U.name||U.id,rect:r,levels:(U.levels||[]).map(L=>({y:L.y!=null?L.y:L.y0,name:L.name||''})).filter(L=>L.y!=null)};};
 // the decks people live and work on (the plan places pieces there); landings, catwalks, bridges, avenues and the y300 ring
 // are ways through
 const LIVED=/^(foot_vault_wedge|barrel_waystation|wheel_main_deck|wheel_cider_tube_cellar|crown_ring_\d)$/;
 const NAMES={foot_vault_wedge:'foot arcade vault & flats',foot_portal_avenue:'foot portal avenue',hoist_landing:'hoist landing',hoist_mid_landing:'hoist switchback landing',
  hoist_tie_gallery:'hoist tie gallery',barrel_waystation:'barrel waystation',barrel_catwalk:'barrel catwalk',y300_barrel_ring:'barrel concourse (y 300)',
  wheel_radial_bridge:'wheel sky-bridge',wheel_main_deck:'wheel town deck',wheel_cider_apron_in:'cider hall apron (in)',wheel_cider_apron_out:'cider hall apron (out)',
  wheel_cider_tube_cellar:'cider tube cellar',crown_ring_0:'crown band-0 terrace',crown_ring_1:'crown mother orchard',crown_ring_2:'crown wild-ring shrine',crown_stair_landing:'crown stair landing'};
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const [xi,zi]=P[i],[xj,zj]=P[j];if((zi>z)!==(zj>z)&&x<(xj-xi)*(z-zi)/(zj-zi)+xi)c=!c;}return c;};
 const segPt=(a,b,p)=>{const ex=b[0]-a[0],ez=b[1]-a[1],L=ex*ex+ez*ez||1,s=Math.max(0,Math.min(1,((p[0]-a[0])*ex+(p[1]-a[1])*ez)/L));return Math.hypot(a[0]+ex*s-p[0],a[1]+ez*s-p[1]);};
 const distTo=(P,p)=>{if(inPoly(P,p[0],p[1]))return 0;let d=1e9;for(let i=0;i<P.length;i++)d=Math.min(d,segPt(P[i],P[(i+1)%P.length],p));return d;};
 const touch=(A,B,tol)=>A.some(p=>distTo(B,p)<=tol)||B.some(p=>distTo(A,p)<=tol)||
  A.some((a,i)=>{const b=A[(i+1)%A.length],m=[(a[0]+b[0])/2,(a[1]+b[1])/2];return distTo(B,m)<=tol;});
 let ARC=null;
 function arc(){if(ARC)return ARC;const A=(typeof TORUS_STAGE4!=='undefined')&&TORUS_STAGE4.arcology;ARC={rooms:[],pieces:{},units:[]};if(!A)return ARC;
  const nth={},rooms=ARC.rooms;
  A.slabs.forEach(s=>{if(!s.pts||s.pts.length<3)return;const n=nth[s.kind]=(nth[s.kind]||0)+1;
   const poly=s.pts.map(p=>[R3(p[0]),R3(p[1])]);let a=0;for(let i=0,j=poly.length-1;i<poly.length;j=i++)a+=(poly[j][0]+poly[i][0])*(poly[j][1]-poly[i][1]);
   rooms.push({id:'arc_L'+s.level+':'+s.kind+'.'+n,name:NAMES[s.kind]||s.kind.replace(/_/g,' '),use:s.kind,building:'forest_ring_arcology',unit:'arc_L'+s.level,drawn:true,
    y:R3(s.y),h:3,poly,circle:null,box:null,doors:[],area:R3(Math.abs(a)/2),furnish:LIVED.test(s.kind),outdoor:false,noCeil:true,roof:false,stair:false,
    sheet:'',storey:s.level,tier:null,links:[],entry:s.kind==='foot_portal_avenue'});});
  // the same height (0.4 m) and touching (0.5 m): one floor a walker crosses
  for(let i=0;i<rooms.length;i++)for(let j=i+1;j<rooms.length;j++){const p=rooms[i],q=rooms[j];if(Math.abs(p.y-q.y)>.4)continue;
   if(touch(p.poly,q.poly,.5)){p.links.push(q.id);q.links.push(p.id);}}
  // stairs: the slabs within 1.5 m of each end, at its height (0.6 m)
  const near=e=>rooms.filter(r=>Math.abs(r.y-e[2])<=.6&&distTo(r.poly,[e[0],e[1]])<=1.5);ARC.dangling=[];
  A.stairs.forEach(st=>{if(!st.level)return;const a=near(st.a),b=near(st.b);
   if(!a.length||!b.length)ARC.dangling.push({id:st.id,level:st.level,a:st.a,b:st.b,aOn:a.map(r=>r.id),bOn:b.map(r=>r.id)});
   a.forEach(p=>b.forEach(q=>{if(p!==q&&!p.links.includes(q.id)){p.links.push(q.id);q.links.push(p.id);}}));});
  // the pieces: on the slab under them (a lived deck first)
  ARC.loose=[];A.furn.forEach(f=>{const on=rooms.filter(r=>Math.abs(r.y-f.y)<=.6&&inPoly(r.poly,f.x,f.z)).sort((p,q)=>(LIVED.test(q.use)?1:0)-(LIVED.test(p.use)?1:0));
   if(!on.length){ARC.loose.push({key:f.key,room:f.room,x:f.x,y:f.y,z:f.z});return;}
   (ARC.pieces[on[0].id]=ARC.pieces[on[0].id]||[]).push({key:f.key+'@'+(f.room||'?'),x:R3(f.x),y:R3(f.y),z:R3(f.z),ry:f.ry||0});});
  rooms.forEach(r=>{if(r.furnish&&!ARC.pieces[r.id])ARC.pieces[r.id]=[];});
  // a unit per level: the planes at its slabs' heights
  (A.levels||[]).forEach(L=>{const mine=rooms.filter(r=>r.storey===L.level);if(!mine.length)return;let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
   mine.forEach(r=>r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);}));
   const ys=[...new Set(mine.map(r=>r.y))].sort((a,b)=>a-b),lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
   const w=Math.max(x1-x0,z1-z0);
   ARC.units.push({id:'arc_L'+L.level,name:'The arcology, '+L.name,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},cell:w>300?2:1,onlyLevels:true,
    levels:lv.map(y=>({y,name:L.name}))});});
  window.__ASB_ARC={rooms:rooms.length,links:rooms.reduce((s,r)=>s+r.links.length,0)/2,dangling:ARC.dangling,loose:ARC.loose,
   pieces:Object.values(ARC.pieces).reduce((s,v)=>s+v.length,0),furn:A.furn.length};
  return ARC;}
 return {name:'Torus (Voth\'s vassal city)',
  extraUnits:()=>(typeof TORUS_CUTAWAY_UNITS!=='undefined'?TORUS_CUTAWAY_UNITS:[]).filter(U=>U.id!=='forest_ring_arcology').map(unitOf).concat(arc().units),
  extraRooms:()=>({rooms:arc().rooms,pieces:arc().pieces}),
  unitName:u=>u,
  classify(o,f){if(f.furniture||f.biome||f.people||f.lodCopy)return null;if(isGround(o,f))return 'ground';if(f.probeSkip||ex(o))return null;
   const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
  snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};})();
