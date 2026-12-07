// ================================================================= LONGSONG — the village houses' rooms (furnished)
// [draw] Every house of the valley's villages with a room (85h seats it: LSHAMLETS.rooms) is furnished as Godot furnishes
// it: core/hamlet/rooms (KHROOMS, its data inlined by build.py as KHAMLET_ROOMS_DATA from rooms.json, which bake_rooms.js
// makes with kits/interiors' placer over the catalog) gives, in the world, the room's LINER (its floor, its walls facing in
// with the street door's gap, its ceiling, the passage through the kit's wall to the door the kit draws), drawn through
// ARCH ('wall' lime render, 'wood' the floor); the FURNITURE, the catalog's pieces through one KratorFurniture batch
// (52: the page's furniture bundle holds every piece a Xanadu house's layouts use); THE WALK (core/walk): the room's
// floor and its passage as KWALK polygons, the walls and every floor piece as blocks (cells along each turned face), and
// the entry flight as a strip from the door's sill down to the ground; the flight's treads in dressed granite. The house
// keeps no whole-footprint block any more (85h), so the walker comes in by the door. ?hamletrooms=0 turns it off.
const LSHROOMS=(function(){const O={on:!/[?&]hamletrooms=0\b/.test(location.search),rooms:0,pieces:0,blocks:0,steps:0,floors:0,errors:[],lots:[]};
 window._hamletRooms=O;
 if(!O.on||typeof KHROOMS==='undefined'||!KHROOMS.doc()||typeof LSHAMLETS==='undefined')return O;
 const WALL=0xf2ece0,FLOOR=0xa88c68,STONE=0xb8b0a0;
 let bt=null;try{bt=KratorFurniture.batch({indexed:true});}catch(e){O.errors.push('the furniture batch: '+e.message);}
 for(const E of LSHAMLETS.rooms){const lot=E.lot,R=KHROOMS.room(lot.key);if(!R)continue;
  try{
   // the liner
   const Ln=KHROOMS.liner(lot);
   for(const q of Ln.walls)ARCH.face('wall',q[0],q[1],q[2],q[3],q[4],WALL);
   for(const q of Ln.floors)ARCH.face('wood',q[0],q[1],q[2],q[3],q[4],FLOOR);
   // the furniture
   const P=KHROOMS.pieces(lot);
   // (a Qiblai piece in the Singing Gjar's chapel, its orrery: this page's bundle has no Qiblai culture, which would reach
   // the monastery's own furnishing too (57a: any culture last), so it is left out here and named: KNOWN_ISSUES.md)
   if(bt)for(const p of P){if(!KratorFurniture.has(p.key)){if(/^qiblai_/.test(p.key)&&KHROOMS.isSet(lot.key))(O.absent=O.absent||[]).push(lot.id+': '+p.key);else O.errors.push(lot.id+': no piece '+p.key);continue;}
    bt.place(p.key,p.x,p.y+.012,p.z,p.ry,{variant:p.variant,seed:p.seed,wealth:R.wealth,building:lot.id,room:lot.id,setting:'indoor'});O.pieces++;}
   // the walk: the floor, the walls and the pieces, the flight
   KHROOMS.floorPoly(lot).forEach((pts,i)=>{KWALK.poly({pts,name:'A village house\'s '+(i?'door':'room')+' ('+lot.id+')',tag:'hamlet-room'});O.floors++;});
   for(const b of KHROOMS.walkBoxes(lot,{foot:Math.max(1,lot.y-E.low+.3)})){KWALK.block(b,'hamlet-room');O.blocks++;}
   // a set's stairs and decks (the Singing Gjar's chapel: KHROOMS's set form), its stairs and the kit's own flight as strips
   for(const t of KHROOMS.treads(lot)){ARCH.box('ashlar',t.x,t.y-t.h,t.z,t.w,t.h,t.d,{ry:t.ry,col:STONE});O.steps++;}
   for(const s of KHROOMS.strips(lot))KWALK.strip(Object.assign({name:'A village house\'s stair ('+lot.id+')',tag:'hamlet-steps'},s));
   const S=KHROOMS.steps(lot,E.doorGround);
   for(const t of S){ARCH.box('ashlar',t.x,t.y-t.h,t.z,t.w,t.h,t.d,{ry:t.ry,col:STONE});O.steps++;}
   if(S.length){const a=S[0],b=S[S.length-1],sn=Math.sin(a.ry),c=Math.cos(a.ry);
    KWALK.strip({a:[a.x-sn*.15,a.z-c*.15,a.y],b:[b.x+sn*.15,b.z+c*.15,b.y-(a.y-b.y)/Math.max(1,S.length-1)],w:a.w,name:'A village house\'s steps ('+lot.id+')',tag:'hamlet-steps'});}
   O.rooms++;O.lots.push(lot);
  }catch(e){O.errors.push(lot.id+': '+e.message);}}
 // the lamp each walled room hangs (Godot's: its box's centre, 0.45 m under the ceiling), drawn lit; 89x lights the room
 // from it while the eye is inside (O.at), as it lights the monastery's rooms from theirs
 {const L=[].concat(...O.lots.filter(l=>!KHROOMS.room(l.key).open).map(l=>KHROOMS.lamps(l)));
  if(L.length){const im=new THREE.InstancedMesh(new THREE.CylinderGeometry(.13,.17,.32,8),new THREE.MeshBasicMaterial({color:0xffd9a0,toneMapped:false}),L.length),m=new THREE.Matrix4();
   L.forEach((p,i)=>im.setMatrixAt(i,m.makeTranslation(p[0],p[1]+.12,p[2])));im.name='longsong:hamlet-lamps';im.userData.hamlet=true;im.userData.inspectLabel='A village house\'s lamp';scene.add(im);}}
 O.at=function(x,y,z){for(const l of O.lots){if(Math.abs(x-l.x)>30||Math.abs(z-l.z)>30)continue;if(KHROOMS.inside(l,x,y,z))return l;}return null;};
 if(bt){const grp=new THREE.Group();grp.name='longsong:hamlet-rooms';grp.userData.hamlet=true;
  try{const fg=bt.flush(grp);if(fg)fg.traverse(o=>{if(o.isMesh){o.userData.hamlet=true;o.userData.inspectLabel=o.userData.inspectLabel||'A village house\'s furniture (kits/catalog)';}});}
  catch(e){O.errors.push('the furniture flush: '+e.message);}
  scene.add(grp);}
 // ---------------------------------------------------------------- the checks (verify.py --assert: window._hamletRooms.checks())
 // THE FLOOR: no ground as drawn comes up through a room's floor (on a half-metre grid over its box); seated on its lowest
 // ground (the old seat) some would be. THE WALK on core/walk: every baked route's point has the room's floor under it and
 // no block round it; from the flight's landing through the door into the room the same; a side wall's middle is blocked.
 const Hd=(x,z)=>Math.max(GROUND.drawnH(x,z),terrainH(x,z));
 function buried(lot){const R=KHROOMS.room(lot.key),[x0,z0,x1,z1]=R.box;let top=-Infinity;
  for(let u=x0;u<=x1+1e-6;u+=.5)for(let v=z0;v<=z1+1e-6;v+=.5){const p=KHROOMS.toWorld(lot,Math.min(u,x1),0,Math.min(v,z1));top=Math.max(top,Hd(p[0],p[2]));}
  return top>lot.y+R.floor+.005;}
 function stands(p,r){const f=KWALK.floorBelow(p[0],p[2],p[1]+.3,.6);return !!f&&Math.abs(f[0]-p[1])<.06&&!KWALK.blocked(p[0],p[1]+.05,p[2],r,1.5);}
 O.checks=function(){const out=[],N=LSHAMLETS.rooms.length;
  out.push({name:'hamlet-rooms-furnished',ok:O.rooms===N&&N>=20&&O.pieces>=N*3&&!O.errors.length,
   detail:O.rooms+' of '+N+' houses with a room: '+O.pieces+' pieces, '+O.blocks+' walk blocks, '+O.steps+' treads'+(O.absent?'; '+O.absent.length+' Qiblai pieces left out ('+O.absent[0]+')':'')+(O.errors.length?'; '+O.errors.slice(0,3).join('; '):'')});
  let bur=0,old=0;for(const E of LSHAMLETS.rooms){if(buried(E.lot))bur++;if(buried(Object.assign({},E.lot,{y:E.low})))old++;}
  out.push({name:'hamlet-rooms-floor',ok:bur===0&&old>=3,detail:bur+' rooms with the ground through the floor; seated on their lowest ground '+old+' would be (the negative)'});
  let pts=0,bad=[];for(const lot of O.lots)for(const rt of KHROOMS.routes(lot))for(const p of rt.pts){pts++;if(!stands(p,.2)){bad.push(lot.id+'>'+rt.to);break;}}
  out.push({name:'hamlet-rooms-walk',ok:pts>=O.rooms*5&&!bad.length,detail:pts+' route points on the room\'s floor, clear of every block'+(bad.length?'; off: '+bad.slice(0,4).join(', '):'')});
  let door=[],wall=0,walled=0;for(const lot of O.lots){const R=KHROOMS.room(lot.key);if(R.open)continue;walled++;const d=R.door,o=d.out,n={'+z':[0,1],'-z':[0,-1],'+x':[1,0],'-x':[-1,0]}[d.side];
   for(let t=0;t<=1.0001;t+=.1){const u=o[0]+(d.x-n[0]*.35-o[0])*t,v=o[1]+(d.z-n[1]*.35-o[1])*t;if(!stands(KHROOMS.toWorld(lot,u,R.floor,v),.2)){door.push(lot.id);break;}}
   const S=d.side==='+z'||d.side==='-z'?[(R.box[0]+R.outer[0])/2,(R.box[1]+R.box[3])/2]:[(R.box[0]+R.box[2])/2,(R.box[1]+R.outer[1])/2];
   if(KWALK.blocked.apply(null,[].concat(KHROOMS.toWorld(lot,S[0],R.floor+.05,S[1])).concat([.2,1.5])))wall++;}
  out.push({name:'hamlet-rooms-door',ok:!door.length,detail:walled+' walled rooms entered from their flight\'s landing by the door'+(door.length?'; shut: '+door.slice(0,4).join(', '):'')});
  out.push({name:'negative: hamlet-rooms-wall',ok:wall===walled,detail:wall+' of '+walled+' side walls stop a walker (each must)'});
  return out;};
 return O;})();
_mark('hamlet-rooms');
