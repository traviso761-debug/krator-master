/* ================================================================= THEODIGA TODAY: the arcology's inhabited levels, as storeys of rooms
   [G data] T-arc-1 (BLUEPRINT.md; the owner, 2026-11-16: "bring in theodiga arcology interiors"): every unit the sheets give a
   program (TH_ARC_PROGRAM, src/43-th-arc-program.js, GENERATED from theodiga_blueprint.py) becomes storeys of rooms through
   kits/ancients-interiors' floor plates (AI.barPlate, AI.hallPlate), in the dam group's frame:
     the Dome's rooms on the deck (420 m, one storey), the crest's blocks (400-418 m, four storeys), the gallery's segments inside
     the dam along its arc (382-400 m, four), the six standing fin heads (370-410 m, eleven).
   A unit whose program is one room (a shrine, a hall, a kitchen, a library, a workshop, a stair hall) is one hall a storey; one
   of many rooms (cells, lodgings, dormitories, studies, stores) is a bar: a corridor down its long axis, rooms either side, a
   stair core across one end. A unit with no program (a cistern, the empty block, the Long Gallery's passage) is one room left
   unfurnished.
   TH_ARC.buildings(AI) -> [{id, name, storeys, floors, inside}]   the Ancients kit's plan shape (AI.KIT[type].buildings)
   TH_ARC.entry(AI)     -> the AI.KIT entry for the dam (culture xanadu: the clergy furnish it as Xanadu does)
   TH_ARC.levels()      -> the distinct storey heights, low to high (the cut-away's storeys; a view opens one by index)
   TH_ARC.PROG          the sheets' programs onto kits/interiors' (IX.PROGRAMS) */
var TH_ARC=(function(){
 const PROG={cells:'cell',dormitory:'dormitory',lodging:'bedroom',chamber:'bedroom',guest_bed:'bedroom',guest_hall:'hall',office:'study',
  infirmary:'dormitory',store:'store',school:'study',lecture:'hall',reading_room:'library',scriptorium:'study',assembly:'hall',workshop:'workshop',
  servants_hall:'hall',chapel:'shrine',wardrobe:'store',kitchen:'kitchen',bakehouse:'kitchen',rising_main:'workshop',larder:'store',treasury:'store',
  archive:'library',archive_stacks:'library',gatehouse_deep:'antechamber',guard:'dormitory',entrance:'antechamber',music:'hall',sanctum:'shrine',
  wheel_house:'shrine',altar:'shrine',ancestors_hall:'shrine',damsel_shrine:'shrine',offering_hall:'hall',lamp_hall:'shrine',stair:'antechamber',
  empty:null,cistern:null,passage:null,void:null};
 const HALL={hall:1,shrine:1,kitchen:1,library:1,workshop:1,antechamber:1};
 /* THE DOME'S DECK (2026-11-16, the owner: "Yes, the Dome next"): its rooms are PAVILIONS, walled round with a door on the
    crest's side (downstream: the pilgrims come up from the crest), and the big halls are laid out by kits/ancients-interiors'
    hall recipes in the Xanadu dress (DRESS below): the Relic Hall and the Lamp Hall and the Choir as galleries (relic cases
    down the middle, the name wall at the back, cushions between), the Offering Hall as a reception (the honey and milk
    altars as its counters), the Treasury and the Vestry as store halls. Left open: the Hall of the Song (the old fluted
    dome is its wall), the Threshold of the Fall (open at the Tear), the Damsel's Shrine (a canopy) */
 const OPEN={sanctum:1,altar:1,damsel_shrine:1};
 const RECIPE={ancestors_hall:'gallery',lamp_hall:'gallery',music:'gallery',offering_hall:'reception',treasury:'store-hall',wardrobe:'store-hall'};
 /* the Xanadu dress for the recipes: the Ancients' (whose pieces the page carries), with Xanadu's own where it has them, and
    the roles whose pieces are not on the page left out */
 const DRESS={statue:'xanadu_common_relic_case',banner:'xanadu_court_name_wall',hanging:null,lampStd:'xanadu_common_butter_lamp_rack',
  lampStem:'xanadu_common_butter_lamp_rack',bench:'xanadu_common_meditation_cushion',counter:'xanadu_court_altar',servery:'xanadu_court_altar',
  bookcase:'xanadu_common_scroll_rack',books:null,crate:'xanadu_common_relic_crate',drum:'xanadu_court_strongbox',pallet:'xanadu_court_strongbox',
  sacks:null,rug:null,scarecrow:null,stall:null,marketTable:null};   /* the divans and low tables stay the Ancients' (a reception needs two) */
 /* the dam's frame: the page's (bow 140, half-span 320), or the world's when the program carries one (TH_ARC_FRAME: the
    program at a scale, theodiga_blueprint.py --export --scale; settlements/theodiga/world) */
 const FR=()=>typeof TH_ARC_FRAME!=='undefined'?TH_ARC_FRAME:{s:1,bow:140,half:320};
 const zc=x=>{const F=FR();return -F.bow*(1-Math.pow(x/F.half,2));};
 const prog=u=>PROG[u.kind]===undefined?'store':PROG[u.kind];
 const rnd=v=>Math.round(v*1000)/1000;
 /* THE ONE PLAN (2026-12-08; theodiga_blueprint.py, "THE DAM'S ONE PLAN"): a unit's h is its storey pitch and clear its rooms'
    height (the pitch less the floor slab the pass draws under each storey), so a room's top is the next floor's underside;
    door is the side its way out is on ('z0' / 'z1' a box's, 'za' / 'zb' an arc's) on the storeys in doorLevels; the dam's
    shell (src/8zz0-th-arc-shell.js) is drawn round these same storeys and opened at these same doors */
 const clearOf=u=>u.clear==null?u.h:u.clear;
 /* every arc outline is sampled at the same x: 4 m steps and every arc unit's ends, so bands that share an edge (a gallery
    room and the Long Gallery) share its chords, and never cross */
 let BREAKS=null;
 const breaks=()=>{if(BREAKS)return BREAKS;const s=new Set();for(const u of (typeof TH_ARC_PROGRAM!=='undefined'?TH_ARC_PROGRAM:[]))if(u.shape==='arc'){s.add(u.x0);s.add(u.x1);}
  {const hs=FR().half;for(let x=-hs;x<=hs;x+=4)s.add(x);}return BREAKS=[...s].sort((a,b)=>a-b);};
 const zbOf=(u,i)=>u.zbs?(i==null?Math.max(...u.zbs):u.zbs[i]):u.zb;
 /* a unit's outline (x, z), counter-clockwise from above; an arc's at storey i (its downstream edge leans in with the face),
    or with no i its widest */
 const outline=(u,i)=>{if(u.shape==='circle'){const o=[];for(let i=0;i<24;i++){const a=-i/24*2*Math.PI;o.push([u.cx+u.r*Math.cos(a),u.cz+u.r*Math.sin(a)]);}return o;}
  /* inset: the rooms stand that far inside the band on every side, the shell's wall in the margin (a neighbour's edge left open) */
  if(u.shape==='arc'){const e=u.inset==null?0:u.inset,lo=Math.min(u.x0,u.x1)+e,hi=Math.max(u.x0,u.x1)-e,xs=[lo].concat(breaks().filter(x=>x>lo+1e-6&&x<hi-1e-6),[hi]),za=u.za+e,zb=zbOf(u,i)-e,a=[],b=[];
   for(const x of xs){a.push([x,zc(x)+za]);b.push([x,zc(x)+zb]);}
   return a.concat(b.reverse());}
  return [[u.x0,u.z0],[u.x1,u.z0],[u.x1,u.z1],[u.x0,u.z1]];};
 /* a hall's door edge: the dome's downstream side (a box's edge 2, a circle's edge 18 of 24); otherwise the unit's door side,
    at the edge nearest the middle of that side */
 function doorEdge(u,O){if(u.area==='dome')return u.shape==='circle'?18:2;
  if(u.shape==='box')return u.door==='z1'?2:0;
  const n=O.length/2-1,cand=[];if(u.door==='zb')for(let e=n+1;e<=2*n;e++)cand.push(e);else for(let e=0;e<n;e++)cand.push(e);
  const xm=(u.x0+u.x1)/2;let best=cand[0],bd=1e9;for(const e of cand){const d=Math.abs((O[e][0]+O[(e+1)%O.length][0])/2-xm);if(d<bd){bd=d;best=e;}}return best;}
 const hasDoor=(u,i)=>u.area==='dome'||(!!u.door&&(u.doorLevels||[]).indexOf(i)>=0);
 /* one storey of a unit: a hall, or a bar along its long axis (a box's longer side, an arc's run) */
 function storey(AI,u,i){const y=rnd(u.y0+i*u.h),h=rnd(clearOf(u)),id=u.id+'.s'+i,p=prog(u);
  if(!p||HALL[p]||u.shape==='circle'||(u.area==='dome'&&RECIPE[u.kind])){
   /* a crest block's hall is a hall a storey over a stair core across its far end (4 m): the door out on the first storey
      (the promenade), the core's door on every storey, so the storeys above are reached by it and not by a door in the air */
   const core=u.area==='crest'&&u.shape==='box'&&u.n>1,CD=4;
   let O=outline(u,i),C=null;
   if(core){const far0=u.door!=='z0';C=far0?[[u.x0,u.z0],[u.x1,u.z0],[u.x1,u.z0+CD],[u.x0,u.z0+CD]]:[[u.x0,u.z1-CD],[u.x1,u.z1-CD],[u.x1,u.z1],[u.x0,u.z1]];
    O=far0?[[u.x0,u.z0+CD],[u.x1,u.z0+CD],[u.x1,u.z1],[u.x0,u.z1]]:[[u.x0,u.z0],[u.x1,u.z0],[u.x1,u.z1-CD],[u.x0,u.z1-CD]];}
   const de=doorEdge(u,O),rec=u.area==='dome'?RECIPE[u.kind]||null:null;
   const st=AI.hallPlate({id,level:i,y,h,poly:O,kind:p||'corridor',doorEdge:de,doorW:2,furnish:!!p,recipe:rec,door:hasDoor(u,i)?undefined:false});
   if(!p)st.rooms.forEach(R=>{R.furnish=false;R.empty=true;});
   if(core){const R=st.rooms[0],far0=u.door!=='z0',zs=far0?u.z0+CD:u.z1-CD,a=[u.x0,zs],b=[u.x1,zs],at=[rnd((u.x0+u.x1)/2),rnd(zs)];
    st.outline=[[u.x0,u.z0],[u.x1,u.z0],[u.x1,zs],[u.x1,u.z1],[u.x0,u.z1],[u.x0,zs]];   /* the box, with the core's wall ends on it */
    st.rooms.push({id:id+'.core',kind:'core',poly:C,y,h,level:i,doors:[{at,w:1.2,to:R.id}],windows:[],furnish:false});
    R.doors.push({at,w:1.2,to:id+'.core'});
    st.walls.push({id:id+'.core.w',pts:[a,b],y,h,rooms:[R.id,id+'.core'],door:{at,w:1.2},broken:false});}
   /* a pavilion's wall round the room, its door the room's */
   if(u.area==='dome'&&!OPEN[u.kind]){const R=st.rooms[0];st.walls.push({id:id+'.pav',pts:O.concat([O[0]]),y,h,rooms:[R.id,null],door:R.doors[0]?{at:R.doors[0].at,w:R.doors[0].w}:null,broken:false,pavilion:true});}
   return st;}
  let path,len,depth;
  /* an arc's band is cut in z (the dam's faces are z offsets of its line), but a bar is cut across its path: so the bar's
     depth is the band's at the steepest of the arc it crosses (cos of that slope), and its run is trimmed at each end by
     how far its corners swing out there (half the depth times the sine of the slope), so every room stays in the band */
  if(u.shape==='arc'){const e=u.inset==null?0:u.inset,x0=u.x0+e,x1=u.x1-e,za=u.za+e,zb=zbOf(u,i)-e,zm=(za+zb)/2,sl=x=>Math.atan(Math.abs(2*FR().bow*x/(FR().half*FR().half))),th=Math.max(sl(x0),sl(x1));
   depth=(zb-za)*Math.cos(th)-.4;const t0=depth/2*Math.sin(sl(x0))+.2,t1=depth/2*Math.sin(sl(x1))+.2,a=x0+t0,b=x1-t1;
   path=t=>{const x=a+(b-a)*t;return [x,zc(x)+zm];};}
  else{const w=u.x1-u.x0,d=u.z1-u.z0;
   /* a box bar runs toward its door side: the stair core at the far end, the entrance lobby at the door's */
   if(d>=w){path=u.door==='z0'?t=>[(u.x0+u.x1)/2,u.z1-d*t]:t=>[(u.x0+u.x1)/2,u.z0+d*t];depth=w;}else{path=t=>[u.x0+w*t,(u.z0+u.z1)/2];depth=d;}}
  const roomW=p==='cell'?3.4:p==='bedroom'?4.2:p==='dormitory'?7:5;
  /* an end room at both ends (a bar with one stopped 6 m short of its far end, an empty strip the plan claimed): the stair
     core, and a lobby (fins: a second stair) */
  const st=AI.barPlate({id,level:i,y,h,path,depth,side:depth>=9?'both':'left',cw:2,roomW,kinds:()=>p,ends:['core',u.area==='fin'?'core':'antechamber'],door:1});
  /* the way out, through the lobby: a box bar's at its far end (the door side), an arc bar's on its side to the Long Gallery */
  if(hasDoor(u,i)){const L=st.rooms.find(R=>R.id===id+'.end1');
   if(L){const q=L.poly,e=u.shape==='arc'?(u.door==='zb'?[q[2],q[3]]:[q[0],q[1]]):[q[1],q[2]];
    L.doors.push({at:[rnd((e[0][0]+e[1][0])/2),rnd((e[0][1]+e[1][1])/2)],w:1.4,to:'street'});}}
  return st;}
 function buildings(AI){const out=[];
  for(const u of TH_ARC_PROGRAM){const storeys=[];for(let i=0;i<u.n;i++)storeys.push(storey(AI,u,i));
   const O=outline(u),xs=O.map(q=>q[0]),zs=O.map(q=>q[1]),bx=[Math.min(...xs),Math.max(...xs),Math.min(...zs),Math.max(...zs)];
   out.push({id:u.id,name:u.name,area:u.area,kind:u.kind,storeys,floors:true,hollow:null,
    /* 5 cm of slack: the plates round their corners to the millimetre, so a corner on the outline lands a hair outside it */
    inside:(x,z,y)=>x>=bx[0]-.05&&x<=bx[1]+.05&&z>=bx[2]-.05&&z<=bx[3]+.05&&y>=u.y0-.5&&y<=u.y0+u.n*u.h+.5});}
  return out;}
 function entry(AI){return {name:'Theodiga, the inhabited levels',frag:'43-th-arc.js',culture:'xanadu',wealth:.6,
  types:['religious','dwelling-multi','civic'],furnish:true,buildings:()=>buildings(AI)};}
 function levels(){const ys=new Set();for(const u of TH_ARC_PROGRAM)for(let i=0;i<u.n;i++)ys.add(rnd(u.y0+i*u.h));return [...ys].sort((a,b)=>a-b);}
 return {buildings,entry,levels,PROG,HALL,OPEN,RECIPE,DRESS,outline,zc,frame:FR};
})();
