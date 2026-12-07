// tools/asbuilt/adapters/strongbow.js: Strongbow today (settlements/strongbow, built as kits/ancients target strongbow-today:
// dist/strongbow-today.html). Its interiors are records (src/33-sb-rooms.js: SB_ROOMS.plan -> {storeys, rooms, floors, walls, doors,
// stairs, ...}, cached as sbRoomsPlan(): world y, x and z in the layout's frame, the page's ROWS shift 0): a drum storey's ring
// plate gives each room a polygon or a ring {cx, cz, r0, r1} (a ring is read as an annulus: one polygon with a slit); another
// room is its floors (f.room === its id: rect, poly or disc). The rooms hold no furniture (README: kinds only), so nothing is
// called unfurnished. A plate room's doors are its own; every other door (R.doors, which names no room) goes to the rooms whose
// outline it stands within 0.8 m of, at its floor. The rooms are drawn lazily near the eye (8ax4: groups 'strongbow:rooms <k>',
// probeSkip); the trigger builds every bucket (window._sbRooms.buildAll()) and shows them.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;
const OUT=/terrace|deck|roof|court|yard|garden|balcony|plaza/i,STAIR=/stair|flight|shaft|lift|ramp/i;
// the page's tick (8ax4 level()) sets each bucket's visible to its nearness every 200 ms: pin the groups shown (a property that
// ignores the tick's false), so the index and the sheets see every room's walls
function trigger(){if(window._sbRooms&&window._sbRooms.buildAll)window._sbRooms.buildAll();
 scene.traverse(o=>{if(/^strongbow:rooms/.test(o.name||'')&&o.isGroup)Object.defineProperty(o,'visible',{get(){return true;},set(){},configurable:true});});}
const val=v=>typeof v==='function'?v(0):v;
function annulus(c,r0,r1,n){n=n||48;const P=[];for(let i=0;i<=n;i++){const a=i/n*Math.PI*2;P.push([c[0]+r1*Math.cos(a),c[1]+r1*Math.sin(a)]);}
 if(r0>.05)for(let i=n;i>=0;i--){const a=i/n*Math.PI*2;P.push([c[0]+r0*Math.cos(a),c[1]+r0*Math.sin(a)]);}return P;}
function dSeg(px,pz,a,b){const dx=b[0]-a[0],dz=b[1]-a[1],l=dx*dx+dz*dz;let t=l?((px-a[0])*dx+(pz-a[1])*dz)/l:0;t=Math.max(0,Math.min(1,t));return Math.hypot(px-a[0]-t*dx,pz-a[1]-t*dz);}
function dPoly(px,pz,P){let d=1e9;for(let i=0,j=P.length-1;i<P.length;j=i++)d=Math.min(d,dSeg(px,pz,P[j],P[i]));return d;}
function build(){if(ROOMS)return;trigger();ROOMS=[];UNITS=[];const R=(typeof sbRoomsPlan==='function'?sbRoomsPlan():null)||(typeof SB_ROOMS_R!=='undefined'?SB_ROOMS_R:null);if(!R)return;
 const parts={};try{(sbLayout().parts||[]).forEach(p=>{parts[p.id]=p;});}catch(e){}
 const fl={};R.floors.forEach(f=>{if(f.room)(fl[f.room]=fl[f.room]||[]).push(f);});
 const byPart={};const own=new Set();
 R.rooms.forEach(rm=>{const shapes=[];
  if(rm.poly)shapes.push(rm.poly.map(q=>[q[0],q[1]]));
  else if(rm.ring)shapes.push(annulus([rm.ring.cx,rm.ring.cz],val(rm.ring.r0),val(rm.ring.r1)));
  else(fl[rm.id]||[]).forEach(f=>{if(f.rect)shapes.push([[f.rect[0],f.rect[2]],[f.rect[1],f.rect[2]],[f.rect[1],f.rect[3]],[f.rect[0],f.rect[3]]]);
   else if(f.poly)shapes.push(f.poly.map(q=>[q[0],q[1]]));else if(f.disc)shapes.push(annulus([f.disc[0],f.disc[1]],0,f.disc[2],32));});
  const u=String(rm.part||'arcology');
  shapes.forEach((P,i)=>{const id=u+':'+rm.id+(shapes.length>1?'#'+i:'');let a=0;for(let k=0,j=P.length-1;k<P.length;j=k++)a+=(P[j][0]+P[k][0])*(P[j][1]-P[k][1]);
   const room={id,name:rm.kind||'room',use:rm.kind,building:u,unit:u,drawn:true,y:R3(rm.y),h:R3(rm.h||3),poly:P.map(p=>[R3(p[0]),R3(p[1])]),circle:null,box:null,
    doors:[],area:R3(Math.abs(a)/2),furnish:false,outdoor:OUT.test(rm.kind||''),roof:false,stair:STAIR.test(rm.kind||''),sheet:'',storey:rm.level||0,tier:null,_src:rm.id,_own:rm.doors||null};
   (byPart[u]=byPart[u]||[]).push(room);});});
 const all=[].concat(...Object.values(byPart));
 const inside=(r,x,z)=>{let c=false;const P=r.poly;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 // a plate room's own doors
 all.forEach(r=>{(r._own||[]).forEach((d,j)=>{const x=d.at[0],z=d.at[1];
  const t=all.find(q=>q!==r&&Math.abs(q.y-r.y)<.6&&dPoly(x,z,q.poly)<.8);
  r.doors.push({id:r.id+'>'+(t?t.id.split(':').pop():'out')+(j?'#'+j:''),x:R3(x),z:R3(z),w:d.w,to:t?t.id:'outside',out:!t});own.add(R3(x)+','+R3(z));});});
 // the other doors: to every room they stand on the outline of
 R.doors.forEach(d=>{const x=d.at[0],z=d.at[1];if(own.has(R3(x)+','+R3(z)))return;
  const C=all.filter(q=>Math.abs(q.y-d.y)<.6&&(dPoly(x,z,q.poly)<.8||inside(q,x,z)));
  C.forEach(r=>{const t=C.find(q=>q!==r&&q.building===r.building)||C.find(q=>q!==r);
   r.doors.push({id:r.id+'>'+(t?t.id.split(':').pop():'out')+'@'+d.id,x:R3(x),z:R3(z),w:d.w,to:t?t.id:'outside',out:!t});});});
 Object.keys(byPart).forEach(u=>{const L=byPart[u];L.forEach(r=>{delete r._own;delete r._src;});ROOMS.push(...L);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const ys=[];L.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});ys.push(r.y);});
  ys.sort((a,b)=>a-b);const lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
  const p=parts[u];UNITS.push({id:u,name:(p&&(p.name||p.use||p.kind))?(p.name||((p.use||p.kind)+' '+u)):u,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:lv.map((y,j)=>({y,name:j?'storey '+(j+1):'ground'}))});});}
// the kit's shut door leaves (8zo-anc-open.js anLeaf, items 'anLeaf' and 'anLeafG') are doors, not walls (adapters/ancients.js)
function isLeaf(o){try{const K=KIT.meshes||{};if(o===K.anLeaf||o===K.anLeafG)return true;}catch(e){}
 try{if(ANC_LG&&(o.geometry===ANC_LG.frame||o.geometry===ANC_LG.glass))return true;}catch(e){}return false;}
const roomsMesh=o=>{let p=o;while(p){if(/^strongbow:rooms/.test(p.name||''))return true;p=p.parent;}return false;};
window.ASBUILT_ADAPTER={name:'Strongbow today: the arcology\'s interiors',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(){return null;},
 shouldFurnish(){return false;},showFloor(){},prepare(){return null;},indexHidden:false,
 label(o){let p=o;while(p&&!p.name)p=p.parent;return (p&&p.name)||'mesh';},
 classify(o,f){if(/^strongbow:cutaway/.test(o.name||''))return null;if(isLeaf(o))return null;if(roomsMesh(o))return 'shell';
  if(f.probeSkip||f.people||f.biome||f.furniture||f.lodCopy)return null;if(f.isGround||f.terrain)return 'ground';
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
 snapKeep(o,f){if(/^strongbow:cutaway/.test(o.name||''))return false;return roomsMesh(o)||!f.probeSkip;}};
})();
