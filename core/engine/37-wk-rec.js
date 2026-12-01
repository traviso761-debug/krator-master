// prefix: wk
// ================================================================= WALK RECORDS: what a building draws, as core/walk floors and blocks (core/engine)
// Nothing in this kit declares a floor, a stair or a wall to a walker: a house is boxes. So every box a BUILDING draws is read
// by core/walk/box (KWALKBOX) as what it is to a walker: a flat box a floor (a deck, a slab, a stair tread, so a flight of
// treads is a flight), a tall one a block (a wall segment, a post), a tilted one nothing; a door is a gap between wall boxes.
// emit() is wrapped here, not edited, so 30-geo.js draws the same. Placed things that are not buildings (props, flora,
// creatures) and dry placements record nothing; a page without core/walk records nothing (every engine kit takes core/walk and
// core/walk/box since 2026-11-09: engine.py CORE_DIRS; moved here from the identical copies in Islanders, Lizardmen and Eternian). Ladders are poles and rungs: isLadder / isLogLadder call wkLadder.
const _wkM=new THREE.Matrix4(),_wkV=new THREE.Vector3(),_wkF=new THREE.Vector3();
let WKOFF=0;   /* set while a helper draws solid masses it registers itself (ieSteps: a step is a block from the ground, but a walker stands on it) */
/* a hero-bevelled box (30-geo.js bevelBox, BEVEL_KEYS: Tungang's stone, Islanders' coral, Yeti's slab and flag) is drawn as its own
   sized geometry, not the unit BoxGeometry, so it was no wall to a walker from 2026-11-23 (Blakhed's ix-fellgang "wall stops false",
   Stage 8, 2026-12-01): its size is noted while it is drawn and recorded as the box it is */
let _wkBox=null;const _wkS=new THREE.Matrix4();
if(typeof bevelBox==='function'){const _wkBevel0=bevelBox;
 bevelBox=function(mk,x,y,z,w,h,d){_wkBox=[w,h,d];try{return _wkBevel0.apply(this,arguments);}finally{_wkBox=null;}};}
const _wkEmit0=emit;
emit=function(mk,geo,lm,col,uvm){_wkEmit0(mk,geo,lm,col,uvm);
 if(WKOFF||PLACE_DRY||!lm||(geo.type!=='BoxGeometry'&&!_wkBox)||typeof KWALK==='undefined'||!CURREC||CURREC.cls!=='building')return;
 _wkM.copy(CM).multiply(lm);if(geo.type!=='BoxGeometry')_wkM.multiply(_wkS.makeScale(_wkBox[0],_wkBox[1],_wkBox[2]));
 KWALKBOX.add(KWALK,_wkM.elements,{tag:'box:'+CURKEY});};
/* a rectangle cx,cz (w across, d deep) at local height y, as a floor in the current frame */
function wkPad(cx,cz,w,d,y){
 if(PLACE_DRY||typeof KWALK==='undefined'||!CURREC||CURREC.cls!=='building')return;
 const P=[[-1,-1],[1,-1],[1,1],[-1,1]].map(function(s){_wkV.set(cx+s[0]*w/2,y,cz+s[1]*d/2).applyMatrix4(CM);return [_wkV.x,_wkV.z,_wkV.y];});
 KWALK.poly({pts:P,name:'step',tag:'step:'+CURKEY});}
/* a climb from (fx,fy,fz) up to (tx,ty,tz), local to the current frame */
function wkLadder(fx,fy,fz,tx,ty,tz){
 if(PLACE_DRY||typeof KWALK==='undefined'||!CURREC||CURREC.cls!=='building')return;
 _wkV.set(fx,fy,fz).applyMatrix4(CM);_wkF.set(tx,ty,tz).applyMatrix4(CM);
 KWALKBOX.ladder(KWALK,[_wkV.x,_wkV.z],[_wkF.x,_wkF.z,_wkF.y],{footY:_wkV.y,tag:'ladder:'+CURKEY});}
