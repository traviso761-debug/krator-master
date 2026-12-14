// prefix: fdy
/* ================================================================= BF-16 THE FOURTH DYNASTY: the Court of Torque (X1, X2)
   core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md section 2; the record is core/camp/outlaws/59a-camp-fourth-dynasty.js
   (KCAMP.fourthDynasty). Aurel Stele, the Struck Heir ("Lord Verdigris"), struck from the Heirs' roll for a human marriage,
   holds Torque, the graveyard of dynasties on the White Pass trade, as if it were a fourth dynasty's seat: he does not rob, he
   tithes. A caravan pays a tenth in coin at the tollhouse, takes a stamped receipt, and is not stopped again that season.
   The look: the Eternian State's own forms gone shabby and proud. Pale brick and dark stone (src/40 etWall, src/64 etTrade)
   under tile glazed verdigris green where the State would lay grey tile or celadon (the green of the Heir's byname); his chancery
   copies the Registry's desks and tube racks; the court wall is the graveyard's three dynasties laid in courses (dark stone,
   pale brick, lime block, a band each), the fourth course his own verdigris coping; the sealed room is an Ancient vault the
   court was built against, its one cyan window never opened. No skulls, no grime: the Eternians' rule (PLAN.md section 2).
   Every opening is a door or glazed and shuttered (no void openings, the owner's rule 2026-12-10).

   The pieces are the record's fills (KCAMP.fourthDynasty.FILLS and KIT); fdy_torque draws the HQ whole from the record,
   KCAMP.fourthDynasty.hq(), each slot's piece where the record lays it: the citadel's rooms in the court
   (KCAMP.fourthDynasty.CITADEL), the rest round the road 36 m before the gate. On the bandits page only (build.py --bandits:
   dist/eternian-bandits.html); the kit's sheet is dist/eternian.html, unchanged. */

const FDY_VG=0x5f9a86;                       /* verdigris, the Heir's colour (the palette's verdigris is the State's, a little bluer) */
const FDY_SEAL={look:'heir'};
/* his roofs are tile glazed in his green, not copper: the library's verdigris is a metal (0.25), and a slope or a coping of it
   facing the sun mirrors the sky white. etTrade colours its roof by etKeyCol (src/44), so fdyGreen draws a piece with 'tile'
   taking FDY_VG for the length of the call, and puts etKeyCol back */
function fdyGreen(fn){const keep=etKeyCol;etKeyCol=mk=>mk==='tile'?new THREE.Color(FDY_VG):keep(mk);try{return fn();}finally{etKeyCol=keep;}}                /* his boards are an Heir's: gold on black lacquer, as if he still were one */
/* a hip of his green-glazed tile over a w x d range */
function fdyRoof(w,d,y,h){etHip(w,d,y,h,{mk:'tile',col:FDY_VG,ov:.45});}
/* the courses wall: L long, h high, t thick, the graveyard's three dynasties a band each (dark stone, pale brick, lime block) and
   his own verdigris coping on top; a gate gap of g in its middle when g is given */
function fdyCourses(L,h,t,g){const bands=[['stone',P('stoneD'),.38],['brick',P('brick'),.34],['block',P('block'),.28]];
 const run=(x0,x1)=>{if(x1-x0<.05)return;let y=0;for(const [mk,col,f] of bands){box(mk,(x0+x1)/2,y,0,x1-x0,h*f,t,col);y+=h*f;}
  box('tile',(x0+x1)/2,h,0,x1-x0+.1,.22,t+.24,FDY_VG);};   /* glazed green tile, not copper: a flat metal top mirrors the sky white */
 if(g){run(-L/2,-g/2);run(g/2,L/2);}else run(-L/2,L/2);}

/* ---------------------------------------------------------------- the tollhouse (tribute): where the tithe is paid */
defBuilding({key:'fdy_tollhouse',name:'Tollhouse of the Fourth Dynasty',seed:7801,cut:true,w:12,d:12,h:7.5,budget:70000,
 tags:{types:['civic'],wealth:'middle',style:'ministry',job:'customs'},
 note:'the tithe paid in coin at a register desk and a stamped receipt given (KCAMP.fourthDynasty.tithe); a toll bar across the road on two brick posts, his lacquered board over the door; green-glazed roof',
 build(o){fdyGreen(()=>etTrade({w:7,d:5.4,mk:'brick',roof:'hip',roofMk:'tile',mask:'lead',
   furn:[['eternian_common_register_desk',-1.6,-1.6,0],['eternian_common_weighing_scale',1.8,-1.8,0],['generic_strongbox',2.6,.6,-PI/2],['eternian_common_bench',-2.4,1.4,PI],['eternian_common_archive_shelf',0,-2.2,0]]}));
  etPlaque(0,2.95,2.86,1.6,.5,Object.assign({items:['~tithe']},FDY_SEAL));
  /* the bar across the road: two brick posts, the pole painted in bands and lowered */
  for(const x of [-5.2,5.2]){box('brick',x,0,4.6,.6,1.4,.6,P('brick'));box('tile',x,1.4,4.6,.7,.12,.7,FDY_VG);}
  for(let i=0;i<7;i++)box(i%2?'lime':'timber',-4.6+i*1.38+.69,1.15,4.6,1.36,.14,.14,i%2?P('lime'):new THREE.Color(0x8a2a22));}});

/* ---------------------------------------------------------------- the chancery: the receipts and the passes are written here */
defBuilding({key:'fdy_chancery',name:'Chancery of the Fourth Dynasty',seed:7802,cut:true,w:13,d:10,h:11,budget:110000,
 tags:{types:['civic'],wealth:'middle',style:'ministry',job:'scribing'},
 note:'two storeys of pale brick under verdigris: the Registry\'s desks copied by a court in exile, archive shelves of receipts, a tube rack with no tube to send by; his banner from the eaves',
 build(o){const F=fdyGreen(()=>etTrade({w:10,d:7,storeys:2,mk:'brick',upMk:'brick',roof:'hip',roofMk:'tile',mask:'lead',steel:true,
   furn:[['eternian_common_register_desk',-2.6,-1.9,0],['eternian_common_exam_desk',1.2,-1.9,0],['eternian_common_archive_shelf',-4.1,.4,PI/2],['eternian_common_tube_rack',4.1,.6,-PI/2],
    ['eternian_common_archive_shelf',-3.2,-2.7,0,1],['eternian_common_archive_shelf',-1,-2.7,0,1],['eternian_common_chest',3.6,-2.2,0,1],['eternian_common_table',1.6,0,0,1]]}));
  etBanner(-3.6,F.top-.3,3.62,.9,2.6,Object.assign({items:['~court']},FDY_SEAL));etBanner(3.6,F.top-.3,3.62,.9,2.6,Object.assign({items:['~torq']},FDY_SEAL));}});

/* ---------------------------------------------------------------- the sealed room (vault): an Ancient vault the court leans on */
defBuilding({key:'fdy_sealed_room',name:'The sealed room (an Ancient vault)',seed:7803,w:8,d:7,h:5.2,budget:40000,front:{x:0,z:3.5,yaw:0},
 tags:{types:['military'],wealth:'rich',style:'ministry'},
 note:'an Ancient vault of dark, seamless stuff the citadel was built against; one cyan window never opened; his silver goes in through a bronze hatch the court cut beside it; not cut away (it is sealed)',
 build(o){const ank=new THREE.Color(0x2f3438),cy=new THREE.Color(0x56d8e6);
  boxBevel('stone',0,0,0,7,4.2,6,.35,ank);boxBevel('stone',0,4.2,0,6.2,.6,5.2,.25,new THREE.Color(0x3a4046));
  box('glow',0,1.8,3.01,1.8,.9,.04,cy);haloAt(0,2.25,3.2,0x56d8e6,false);           /* the window: lit from within, not a hole */
  box('stone',0,1.7,3.03,2.1,.1,.06,new THREE.Color(0x1d2226));box('stone',0,2.7,3.03,2.1,.1,.06,new THREE.Color(0x1d2226));
  /* the court's hatch beside it: a bronze door in a brick frame, and its lock */
  box('brick',2.4,0,3.08,1.5,2.4,.16,P('brick'));svDoorway(2.4,0,3.12,0,.9,1.9,{hollow:false,mk:'bronze',col:P('bronze'),t:.06,style:'plank',name:'vault hatch'});
  box('iron',2.4,1.0,3.24,.24,.24,.08,P('iron'));}});

/* ---------------------------------------------------------------- the hall of audience (boss) */
defBuilding({key:'fdy_audience_hall',name:'Hall of audience of the Struck Heir',seed:7804,cut:true,w:16,d:12,h:12,budget:140000,
 tags:{types:['civic'],wealth:'rich',style:'court'},
 note:'Lord Verdigris holds court as an Heir: a hall of pale brick on a stone plinth, a pier-bundle front, lancets glazed, a verdigris hip; within, the petition stand, his canopy bed behind a screen, an ancestor niche with no ancestors he may name',
 build(o){const F=fdyGreen(()=>etTrade({w:13,d:9,storeys:1,sh:5.2,G:.9,mk:'brick',roof:'hip',roofMk:'tile',mask:'lead',roofH:3,
   furn:[['eternian_court_petition_stand',0,-1.2,0],['eternian_court_canopy_bed',-4.4,-2.6,0],['eternian_court_ancestor_niche',4.8,-3.4,0],['eternian_court_alabaster_lamp',-1.8,-3.4,0],
    ['eternian_court_alabaster_lamp',1.8,-3.4,0],['eternian_court_gallery_bench',-4.6,1.6,PI/2],['eternian_court_gallery_bench',4.6,1.6,-PI/2],['eternian_court_visor_case',5.6,-1,-PI/2]]}));
  for(const x of [-5.6,5.6]){pushM(TF(x,F.G,4.55));etPierBundle({n:3,w:1.6,d:.8,h0:5.4,step:.8,mk:'brick',col:P('brick'),niches:false});popM();}
  etHead(0,F.top+.4,4.6,1.4,{metal:'gunmetal'});                                    /* his own head, cast in gunmetal: the Heirs' gold denied him */
  etPlaque(0,F.G+2.55,4.56,1.4,.42,Object.assign({items:['~stele']},FDY_SEAL));}});

/* ---------------------------------------------------------------- the gate tower (gate) */
defBuilding({key:'fdy_gate_tower',name:'Gate tower of Torque',seed:7805,w:12,d:9,h:14,budget:60000,front:{x:0,z:4.5,yaw:0},
 tags:{types:['military'],wealth:'middle',style:'ministry'},
 note:'the court\'s gate in a tower of the graveyard\'s courses: a timber gate leaf, a lancet over it glazed, the verdigris pavilion roof; his banner hangs over the arch',
 build(o){const sd=P('stoneD'),br=P('brick');
  box('stone',0,0,0,11,1.2,8,sd);
  for(const s of [-1,1]){box('brick',s*3.6,1.2,0,3.6,8.4,7,br);box('stone',s*3.6,9.6,0,3.8,.3,7.2,sd);}
  box('brick',0,6.2,0,3.6,3.4,7,br);box('stone',0,9.6,0,3.8,.3,7.2,sd);
  pushM(TF(0,1.2,3.5));etWall(3.6,0,5,'brick',br,[{x:0,w:2.8,h:4.4,door:true,maskMetal:'lead'}],{t:.04,solid:true});popM();
  pushM(TF(0,1.2,-3.5,PI));etWall(3.6,0,5,'brick',br,[{x:0,w:2.8,h:4.4,door:true,mask:false}],{t:.04,solid:true});popM();
  box('paving',0,1.2,0,2.8,.04,6.9,P('paving'));svFloor([[-1.4,-3.5],[1.4,-3.5],[1.4,3.5],[-1.4,3.5]],1.24);
  etLancet(0,7.2,3.52,.7,1.8,{light:'glass',tracery:false});
  fdyRoof(11,7.6,9.9,2.6);
  etBanner(-3.6,8.8,3.52,1.2,3.4,Object.assign({items:['~fourth']},FDY_SEAL));etBanner(3.6,8.8,3.52,1.2,3.4,Object.assign({items:['~torq']},FDY_SEAL));}});

/* ---------------------------------------------------------------- the granary (store): hexagonal, as the State's */
defBuilding({key:'fdy_granary',name:'Granary and cistern of Torque',seed:7806,cut:true,w:13,d:13,h:13,budget:80000,
 tags:{types:['farm'],wealth:'middle',style:'common',job:'milling'},
 note:'the court\'s store: a hexagonal brick granary on a raised floor (src/66\'s, under verdigris), the grain sacks and the paper, ink and tea chests the record bounds (59a CONTAINERS); the cistern under the court is the record\'s',
 build(o){fdyGreen(()=>etTrade({plan:'hex',R:4.6,storeys:2,sh:3.4,G:1.2,mk:'brick',upMk:'brick',roof:'pyramid',roofMk:'tile',mask:'lead',
  furn:[['generic_sack',2,.5],['generic_sack',3,.5],['generic_storage_jar',4,.5],['generic_floor_basket',5,.5],['generic_chest',0,.6],['generic_sack',2,.5,1],['generic_chest',3,.5,1],['generic_basket',5,.5,1]],
  extra:F=>svStair(0,F.ap+.26+1.62,0,F.G,PI,{style:'solid',w:1.6,run:1.62,col:P('stoneD')})}));}});

/* ---------------------------------------------------------------- the cells (cages): the court's prisoners for ransom */
defBuilding({key:'fdy_cells',name:'The court\'s cells',seed:7807,cut:true,w:12,d:7,h:6,budget:60000,
 tags:{types:['military'],wealth:'poor',style:'ministry'},
 note:'a low range of dark stone, each cell a barred door on the court; the ransomed wait under a stamped notice of their price',
 build(o){const sd=P('stoneD');box('stone',0,0,0,11.2,.3,5.4,sd);
  etWalls(10.8,5,.3,3,'stone',sd,{front:[{x:-3.6,w:1,h:2.1,door:true,mask:false},{x:0,w:1,h:2.1,door:true,mask:false},{x:3.6,w:1,h:2.1,door:true,mask:false}],
   back:[{x:-3.6,w:.6,h:.5,y:1.7,steel:true,shut:false},{x:0,w:.6,h:.5,y:1.7,steel:true,shut:false},{x:3.6,w:.6,h:.5,y:1.7,steel:true,shut:false}]});
  for(const x of [-1.8,1.8])box('stone',x,.3,0,.2,3,4.6,sd);
  box('stone',0,3.3,0,11,.24,5.4,sd);etParapet(11,5.4,3.54,.5,{col:sd,cope:FDY_VG});
  FURNISH('eternian_poor_reed_mat',-3.6,.3,-1.2,0);FURNISH('eternian_poor_reed_mat',0,.3,-1.2,0);FURNISH('eternian_poor_reed_mat',3.6,.3,-1.2,0);
  FURNISH('eternian_poor_block_bench',-3.6,.3,1,PI);FURNISH('eternian_poor_block_bench',3.6,.3,1,PI);
  etPlaque(-1.8,2.6,2.66,.8,.5,{look:'warn',items:['no:in']});}});

/* ---------------------------------------------------------------- the range (beds): the riders' barracks */
defBuilding({key:'fdy_range',name:'Riders\' range',seed:7808,cut:true,w:20,d:8,h:7,budget:90000,
 tags:{types:['military'],wealth:'middle',style:'common'},
 note:'a lean range of cast block under a verdigris pent against the court wall: bunks in rows, arms racks, a stove; the record splits the beds between two ranges',
 build(o){fdyGreen(()=>etTrade({w:18,d:6.2,mk:'block',upMk:'block',roof:'pent',roofMk:'tile',roofH:1,mask:'lead',chimney:[7.6,-2.4],
  furn:[['eternian_common_bunk',-6.6,-1.85,0],['eternian_common_bunk',-3.6,-1.85,0],['eternian_common_bunk',-.6,-1.85,0],['eternian_common_bunk',2.4,-1.85,0],
   ['eternian_common_arms_rack',-7.6,1.6,PI/2],['eternian_common_chest',-4.6,2.1,PI],['eternian_common_stove',7.4,-2.3,0],['eternian_common_table',5,0,0],['eternian_common_armour_stand',6.8,2,PI]]}));}});

/* ---------------------------------------------------------------- the fence stall (fence): where taken goods turn to coin */
defBuilding({key:'fdy_fence_stall',name:'The receiver\'s stall',seed:7809,cut:true,w:8,d:6,h:5,budget:40000,
 tags:{types:['shop'],wealth:'middle',style:'common',job:'trading'},
 note:'a block stall on the road before the gate where the court\'s receiver buys what the tithe took in kind and sells passes; scale, chests, a lacquered board',
 build(o){fdyGreen(()=>etTrade({w:6,d:4.4,mk:'block',roof:'pent',roofMk:'tile',roofH:.9,mask:'lead',
  furn:[['eternian_common_weighing_scale',-1.6,-1.4,0],['generic_chest',1.8,-1.5,0],['generic_crate',2,.6,-PI/2],['eternian_common_table',-.6,.4,0],['generic_tea_set',-.6,.4,0]]}));
  etPlaque(0,2.55,2.36,1.2,.4,Object.assign({items:['~pass']},FDY_SEAL));}});

/* ---------------------------------------------------------------- the farrier (forge): downwind on the road's east */
defBuilding({key:'fdy_farrier',name:'Farrier of the court',seed:7810,cut:true,w:10,d:9,h:9,budget:60000,
 tags:{types:['industry'],wealth:'middle',style:'common',job:'smithing'},
 note:'a brick forge under a tall flue, shoes and nails for the riders\' horses; kept 20 m and more downwind of the beds (the record\'s hazard rule)',
 build(o){fdyGreen(()=>etTrade({w:8,d:7,mk:'brick',roof:'gable',roofMk:'tile',chimney:[2.6,-2.4],mask:'lead',
  furn:[['generic_crate',-3.2,-2.6,0],['eternian_common_chest',.2,-2.9,0],['eternian_common_bench',-3.4,1.2,PI/2],['job_pole_rack',3.3,1,-PI/2]],
  extra:F=>{box('brick',2.2,F.G,-1.5,1.6,.9,1.2,P('brick'));box('glow',2.2,F.G+.9,-1.5,.9,.06,.6,new THREE.Color(0xd9762c));box('iron',3.8,F.G,-.3,.5,.7,.3,P('iron'));smokeAt(2.6,F.top+2.4,-2.4,{kind:'fire'});}}));}});

/* ---------------------------------------------------------------- the horse yard (mounts) */
defBuilding({key:'fdy_horse_yard',name:'Horse yard',seed:7811,w:20,d:16,h:5,budget:40000,front:{x:0,z:8,yaw:0},
 tags:{types:['farm'],wealth:'middle',style:'common'},
 note:'a rail fence on brick posts round a beaten yard, a timber shelter under a verdigris pent at the back, a stone trough and the hay; the riders\' remounts',
 build(o){const tm=P('timber'),br=P('brick');box('earth',0,0,0,19,.04,15,P('earth'));
  const rail=(x0,z0,x1,z1)=>{const L=Math.hypot(x1-x0,z1-z0),ry=Math.atan2(x1-x0,z1-z0),n=Math.ceil(L/3);
   for(let i=0;i<=n;i++){const t=i/n;box('brick',x0+(x1-x0)*t,0,z0+(z1-z0)*t,.3,1.4,.3,br);}
   for(const y of [.55,1.05])box('timber',(x0+x1)/2,y,(z0+z1)/2,.08,.12,L,tm,ry);};
  rail(-9.5,-7.5,-9.5,7.5);rail(9.5,-7.5,9.5,7.5);rail(-9.5,-7.5,9.5,-7.5);rail(-9.5,7.5,-2,7.5);rail(2,7.5,9.5,7.5);
  for(const x of [-7.5,-2.5,2.5,7.5])box('timber',x,0,-5.6,.25,3,.25,tm);box('timber',0,0,-7.2,15.5,2.2,.12,tm);
  box('tile',0,3,-6.2,16.4,.12,3.4,FDY_VG,0,.12);
  box('stone',4,0,1,2.6,.7,.8,P('stoneD'));box('water',4,.62,1,2.3,.04,.55,new THREE.Color(ET_WATER));
  for(const x of [-6,-4.4])box('reed',x,0,-5.2,1.2,1,1.6,P('reed'));
  svFaunaSocket('horse',-3,0,-1,0,{n:4});svFaunaSocket('horse',5,0,-3,PI/3,{n:3});}});

/* ---------------------------------------------------------------- the watch (lookouts): a post on the road */
defBuilding({key:'fdy_watch',name:'Watch post on the road',seed:7812,w:5,d:5,h:10,budget:20000,front:{x:0,z:2.5,yaw:0},
 tags:{types:['military'],wealth:'poor',style:'common'},
 note:'a timber post on a brick foot with a verdigris cap and a bell; the road is watched for caravans that have not paid this season',
 build(o){const tm=P('timber');box('brick',0,0,0,3.6,1,3.6,P('brick'));
  for(const [x,z] of [[-1.4,-1.4],[1.4,-1.4],[-1.4,1.4],[1.4,1.4]])box('timber',x,1,z,.24,6,.24,tm);
  box('planks',0,6.4,0,3.6,.14,3.6,tm);for(const s of [-1,1]){box('timber',s*1.75,6.54,0,.08,1,3.6,tm);box('timber',0,6.54,s*1.75,3.6,1,.08,tm);}
  etHip(3.8,3.8,7.9,1.2,{mk:'tile',col:FDY_VG,ov:.3});
  cyl('bronze',0,7.1,0,.26,.5,P('bronze'),10,.12);
  pushM(TF(0,1,-1.3));svStair(0,1.6,0,5.4,0,{w:.7,run:3.0,col:P('timberL'),scol:tm});popM();}});

/* ---------------------------------------------------------------- the gift cairn (kit): where caravans leave a gift as well */
defBuilding({key:'fdy_gift_cairn',name:'Gift cairn of the Fourth Dynasty',seed:7813,cls:'feature',kind:'cairn',w:5,d:5,h:3.4,budget:12000,front:{x:0,z:2.5,yaw:0},
 tags:{types:['religious'],wealth:'poor',style:'common'},
 note:'a cairn of stones from the graveyard\'s three dynasties, a verdigris cap on top; a caravan that has paid leaves a gift beside its receipt (the gifts are counted, never demanded)',
 build(o){const sd=P('stoneD'),cols=[sd,P('brick'),P('block')];
  for(let i=0;i<5;i++){const r=2-i*.34;cyl(i%3===0?'stone':i%3===1?'brick':'block',0,i*.55,0,r,.55,cols[i%3],8,r*.94);}
  cone('verdigris',0,2.75,0,.42,.6,FDY_VG,8);
  for(const [x,z,k] of [[1.6,1.2,'generic_storage_jar'],[-1.4,1.5,'generic_basket'],[.2,1.9,'generic_tea_set']])FURNISH(k,x,0,z,0);}});

/* ---------------------------------------------------------------- the banner mast: his colours over the court */
defBuilding({key:'fdy_banner_mast',name:'Banner mast of the Struck Heir',seed:7814,cls:'feature',kind:'mast',w:3,d:3,h:14,budget:8000,front:{x:0,z:1.5,yaw:0},
 tags:{types:['civic'],wealth:'middle',style:'court'},
 note:'a bronze-shod mast on a stepped plinth of the three courses; his black and gold banner, a verdigris finial',
 build(o){const sd=P('stoneD');box('stone',0,0,0,2.4,.4,2.4,sd);box('brick',0,.4,0,1.8,.4,1.8,P('brick'));box('block',0,.8,0,1.2,.4,1.2,P('block'));
  cyl('timber',0,1.2,0,.12,11.4,P('timber'),8);cyl('bronze',0,1.2,0,.16,.8,P('bronze'),8);cone('verdigris',0,12.6,0,.22,.9,FDY_VG,6);
  withCloth(clothFlag(2.6,.22),()=>{pushM(TF(.12,11.9,0,-PI/2));etBanner(1.3,0,0,2.6,1.6,Object.assign({items:['~fourth']},FDY_SEAL));popM();});}});

/* ---------------------------------------------------------------- the courses wall: one bay of the court wall */
defBuilding({key:'fdy_courses_wall',name:'Courses wall of Torque',seed:7815,cls:'feature',kind:'wall',w:16,d:2,h:5.4,budget:12000,front:{x:0,z:1,yaw:0},
 tags:{types:['military'],wealth:'middle',style:'ministry'},
 note:'the court wall: the graveyard\'s three dynasties a band each (dark stone, pale brick, lime block) and the fourth, his, a verdigris coping',
 build(o){fdyCourses(16,5,1.2);}});

/* ---------------------------------------------------------------- the HQ whole, drawn from the record */
const FDY_HQ_STAGE=['established','foothold','surge','enrolled','shattered'];
defBuilding({key:'fdy_torque',name:'Torque: the Court of the Fourth Dynasty (BF-16 HQ)',seed:7816,cls:'feature',kind:'hq',w:160,d:122,h:16,budget:2600000,front:{x:0,z:61,yaw:0},
 tags:{types:['military'],wealth:'middle',style:'ministry'},
 note:'the HQ as KCAMP.fourthDynasty.hq() lays it: the court of courses walls with the gate tower, hall of audience, sealed room, chancery, granary, cells and the ranges in their rooms (CITADEL); the toll, the receiver, the horse yard, the gift cairn and the watch round the road before the gate, the farrier downwind; v picks the stage (0 established, 1 foothold, 2 surge, 3 enrolled)',
 build(o){const st=FDY_HQ_STAGE[(o.v|0)%FDY_HQ_STAGE.length],R=KCAMP.fourthDynasty.hq({id:'fdy-hq',world:0,stage:st}),C=R.citadel;
  if(R.error)reportErr('fdy_torque: '+R.error);
  /* the record's frame: the road's point 36 m before the gate at z -36, the court inward (+z). Turned half round so the gate
     faces the camera (+z), and centred on the HQ's extent (x -33 to 118 with the farrier, z -58 to 62) */
  pushM(TF(42,0,-2,PI));
  /* the court: paving, its four courses walls, the gate tower filling the front wall's gap */
  const cw=C.court.w,cd=C.court.d+12;
  box('paving',0,0,cd/2,cw-1.2,.04,cd-1.2,P('paving'));
  fdyCourses(cw,5,1.2,11);
  pushM(TF(0,0,cd,PI));fdyCourses(cw,5,1.2);popM();
  for(const s of [-1,1]){pushM(TF(s*cw/2,0,cd/2,PI/2));fdyCourses(cd-1.2,5,1.2);popM();}
  box('earth',0,0,-28,cw+20,.03,58,P('earth'));                                     /* the beaten apron before the gate */
  /* each slot's piece where the record lays it: a room's slot at its room, its front on the court (the gate's on the road); the
     rest round the road's point, facing it. The beds go to the two ranges the record shares them between */
  const FACE={gate:PI,boss:PI,vault:PI,fdy_chancery:PI/2,store:-PI/2,cages:PI/2},done={};
  for(const s of R.slots){if(!s.at||!s.fill||s.fill.fill!=='piece')continue;const k=s.fill.key;
   if(s.kind==='lookouts'){place(k,s.at.x-6,s.at.z,0,{});place(k,0,cd+6,PI,{});continue;}
   if(s.kind==='beds'){for(const r of ['westrange','eastrange']){const q=C.rooms[r].at;place(k,q[0]+(q[0]<0?1.7:-1.7),q[1],q[0]<0?PI/2:-PI/2,{});}continue;}
   const key=s.at.bay||s.kind;if(done[key])continue;done[key]=1;
   const ry=FACE[s.kind]!=null?FACE[s.kind]:Math.abs(s.at.x)<3?PI:Math.atan2(-s.at.x,0);
   place(k,s.at.x,s.at.z,ry,{});}
  place('fdy_banner_mast',8,28,0,{});
  popM();}});
