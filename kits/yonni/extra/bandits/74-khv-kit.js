// prefix: khv
/* ================================================================= BF-17 THE HALVED (Khālvtæ): Monomer's lowest gallery (X1, X2)
   core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md section 3; the record is core/camp/outlaws/59b-camp-halved.js (KCAMP.halved).
   Yonni twins fight and rule as sister-pairs. A twin whose sister died by her failure is halved: refused the smudge-myrtle, the
   Shroud-Ants drive her from the hills, and she walks the old tunnel from Dimer to Monomer with one spear. There the halved swear
   themselves chosen sisters and fight as a Dyad again, under Ashkara the One-Queen; they boil nitre from the dam bed's strandlines
   into the north basin's only black powder.
   The look: the Spear-Queens' drums, cobble below and sea-lime above (src/40 ynDrumWall, src/54 yndTower), built by exiles in
   an Ancient gallery: the rain-canopies turned shade canopies (the dam basin is dry), every twin-spear finial with one spear
   broken off (khvHalfFinial), the gallery's own grey Ancient stuff behind. Every door has its leaf and every window its pane
   (no void openings, the owner's rule 2026-12-10).

   The pieces are the record's fills (KCAMP.halved.FILLS and KIT); khv_monomer draws the HQ whole from KCAMP.halved.hq(), each
   slot's piece where the record lays it: the gallery's chambers (KCAMP.halved.GALLERY) from the rim gate (x 3) to the tunnel
   mouth (x 90), the rest in a yard 40 m before the gate, the nitre works and the magazine out on the flats downwind. On the
   bandits page only (build.py --bandits: dist/yonni-bandits.html); the kit's sheet is dist/yonni.html, unchanged. */

const KHV_ANC=0x5d6166;                       /* the gallery's Ancient grey (granite, tinted) */
/* the half finial: a twin-spear finial with one spear snapped off at the binding ring (src/41 ynTwinSpearFinial's parts) */
function khvHalfFinial(cx,y,cz,s){const sc=s==null?1:s,bz=P('bronze');
 W(cx,y,cz,0,()=>{cyl('bronze',0,0,0,.18*sc,.14*sc,bz,12);sph('verdigris',0,.24*sc,0,.13*sc,P('verdigris'),1,10);
  cyl('bronze',-.11*sc,.22*sc,0,.024*sc,.78*sc,bz,8);cone('bronze',-.11*sc,1.0*sc,0,.058*sc,.34*sc,P('brass'),8);
  cyl('bronze',.11*sc,.22*sc,0,.024*sc,.36*sc,bz,8);                         /* the stump */
  ring('bronze',0,.62*sc,0,.16*sc,.022*sc,bz,0,PI/2,12);});}
/* a drum under a shade canopy with the half finial (yndTower with its finial off, then the half one on the cone's apex: a canopy
   drawn without its finial returns its apex + 0.16, the cliff collar's height) */
function khvDrum(o){const T=yndTower(Object.assign({finial:false},o));khvHalfFinial(o.cx||0,T.peak-.18,o.cz||0,Math.max(.65,Math.min(1.2,T.rEave/3.4)));return T;}

/* ---------------------------------------------------------------- the queen's drum (boss): Ashkara holds court alone */
defBuilding({key:'khv_queen_drum',name:'Vōn-Kandē Drum of the One-Queen',seed:7901,cls:'building',w:11,d:11,h:14,cut:true,
 tags:{types:['civic'],wealth:'rich',style:'freestanding',role:'queen\'s drum'},
 note:'a cobble drum and sea-lime shaft with an arcaded upper hall on corbel fins, a verdigris shade canopy and the half finial; within, one throne of the twin pair, the other seat draped',
 build(){khvDrum({r:3.7,baseH:2.2,shaftH:2.4,baseMk:'cobble',shaftMk:'sealime',roofMk:'verdigris',roofOver:1.1,roofRise:2.6,ribs:10,tier:'rich',
   upperH:2.6,upperR:4.3,arcade:true,stair:{a0:PI*.7,sweep:PI*.9},furn:false,
   opens1:[{a:PI*.2,w:.72,y:.85,h:1.15},{a:PI*.8,w:.72,y:.85,h:1.15},{a:-PI/2,w:.72,y:.85,h:1.15}]});
  ynFurn([['yonni_court_twin_throne',0,.16,-1.6,0],['yonni_common_dual_spear_rack',-2.4,.16,-.6,PI/2],['yonni_common_storm_lamp',2.3,.16,-1,-PI/2],['yonni_common_chest',1.8,.16,1.2,-PI/2]]);}});

/* ---------------------------------------------------------------- the paired alcoves (beds): the chosen sisters sleep in pairs */
defBuilding({key:'khv_pair_alcoves',name:'Kōsn-Sisītæ Paired Alcoves',seed:7902,cls:'building',w:15,d:8.4,h:9,cut:true,
 tags:{types:['dwelling-multi'],wealth:'poor',style:'freestanding',role:'barracks'},
 note:'two low drums joined by a gangplank, each ringed with twin alcove beds: a chosen pair to an alcove; shade canopies with the half finial',
 build(){for(const x of [-3.6,3.6])khvDrum({cx:x,r:2.9,baseH:1.8,shaftH:1.4,baseMk:'rivercobble',shaftMk:'sealimeWarm',roofMk:'turf',roofOver:.7,roofRise:1.9,ribs:0,tier:'poor',rootD:4.2,furn:false,
   opens0:[{a:PI/2,w:1.0,h:1.95,door:true,visor:true}],opens1:[{a:x<0?PI:0,w:.6,y:.5,h:.8},{a:-PI/2,w:.6,y:.5,h:.8}]});
  ynFurn([['yonni_common_twin_alcove',-3.6,.16,-1.3,0],['yonni_poor_twin_pallet',-3.6,.16,1.0,0],
   ['yonni_common_twin_alcove',3.6,.16,-1.3,0],['yonni_poor_twin_pallet',3.6,.16,1.0,0],['yonni_common_dual_spear_rack',0,.0,2.6,0]]);}});

/* ---------------------------------------------------------------- the cistern gallery (store) */
defBuilding({key:'khv_cistern_gallery',name:'Cistern Gallery Store',seed:7903,cls:'building',w:10,d:10,h:9,cut:true,
 tags:{types:['farm'],wealth:'middle',style:'freestanding',role:'store',job:'warehousing'},
 note:'a broad low drum over the gallery\'s Ancient cistern: grain bins and baskets, saltpeter, sulfur and charcoal sacks as the record bounds them (59b CONTAINERS), a bronze draw-well head in the middle',
 build(){khvDrum({r:3.9,baseH:2.4,shaftH:1.2,baseMk:'ironstone',shaftMk:'sealimeWarm',roofMk:'slate',roofOver:.8,roofRise:2.1,ribs:8,tier:'middle',furn:false,
   opens1:[{a:0,w:.66,y:.3,h:.7},{a:PI,w:.66,y:.3,h:.7}]});
  cyl('bronze',0,.16,0,.62,.62,P('bronze'),16);cyl('ironwood',0,.78,0,.66,.08,P('ironwood'),16);
  ynFurn([['yonni_trade_bin',-2.4,.16,-1.4,PI/3],['yonni_trade_bin',2.4,.16,-1.4,-PI/3],['yonni_trade_barrels',-2.6,.16,1.2,PI/2],['yonni_trade_barrels',2.6,.16,1.2,-PI/2],['generic_sack',0,.16,-2.6,0],['generic_basket',-1.2,.16,-2.6,0]]);}});

/* ---------------------------------------------------------------- the pit cell (cages): the ransomed in a dry pit */
defBuilding({key:'khv_pit_cell',name:'Pit Cell',seed:7904,cls:'feature',kind:'pit',w:7.4,d:7.4,h:5.4,budget:30000,front:{x:0,z:3.7,yaw:0},
 tags:{types:['military'],wealth:'poor',style:'freestanding'},
 note:'a ring of cobble round a dry pit, an ironwood grate over it and a drawn-up ladder; the ransomed wait below',
 build(){const r=2.6;ynDrumWall(0,0,r,r+.42,.004,.72,'cobble',P('cobble'),[]);
  sector('ironstone',0,0,.001,r-.07,0,TAU,-2.396,-2.36,P('ironstone'),24);sector('ironstone',0,0,r-.05,r-.01,0,TAU,-2.4,.0,P('ironstone'),24);
  for(let i=-3;i<=3;i++){box('ironwood',i*.72,.73,0,.12,.1,2*r+.5,P('ironwood'));box('ironwood',0,.84,i*.72,2*r+.5,.1,.12,P('ironwood'));}
  beam('ironwood',[r+.7,0,1],[r+.2,2.6,1.4],.08,P('ironwood'),false,4);beam('ironwood',[r+.7,0,1.5],[r+.2,2.6,1.9],.08,P('ironwood'),false,4);}});

/* ---------------------------------------------------------------- the forge */
defBuilding({key:'khv_forge',name:'Spear Forge of the Halved',seed:7905,cls:'building',w:11.6,d:11.6,h:12,cut:true,
 tags:{types:['industry'],wealth:'middle',style:'freestanding',role:'smithy',job:'smithing'},
 note:'an ironstone forge drum, its leafed doors and glazed slits, the chimney cone on the flank; anvil, forge, quench trough; single spears now, not pairs',
 build(){const r=3.4,y0=.2;ynRootSkirt(0,0,r,4.6,{mk:'ironstone',plinthH:y0+.26});ynFloorDisc(0,0,r-.05,y0,'flagstone',P('flagstone'));
  ynDrumWall(0,0,r-.36,r,y0,3.6,'ironstone',P('ironstone'),[{a:PI/2,w:1.6,h:2.3,door:true,visor:true},{a:PI*.85,w:.6,y:1.1,h:1},{a:PI*.15,w:.6,y:1.1,h:1}]);
  const T=ynCanopy(0,0,r,r+.9,y0+3.6,2.4,{mk:'slate',ribs:8,finial:false});khvHalfFinial(0,T-.18,0,.9);
  cyl('ironstone',-2.9,.006,-2.9,.5,7.4,P('ironstone'),10,.32);   /* the chimney outside the wall, through the canopy */
  ynFurn([['yonni_trade_forge',-1.6,y0,-1.6,PI/4],['yonni_trade_anvil',.2,y0,-.6,0],['yonni_trade_trough',1.8,y0,-1.4,-PI/4],['yonni_trade_workbench',1.9,y0,.9,-PI/2],['yonni_trade_armour_stand',-2.2,y0,.8,PI/2]]);}});

/* ---------------------------------------------------------------- the rim gate (gate): two drums and a leaf */
defBuilding({key:'khv_rim_gate',name:'Rim Gate of Monomer',seed:7906,cls:'building',w:14,d:8,h:12,
 tags:{types:['military'],wealth:'middle',style:'freestanding',role:'gate'},
 note:'two cobble drums with lookout slits under shade canopies and half finials, an ironwood gate leaf on a slate-hooded lintel between them',
 build(){for(const x of [-4.2,4.2])khvDrum({cx:x,r:2.4,baseH:2.4,shaftH:2.6,baseMk:'cobble',shaftMk:'sealime',roofMk:'slate',roofOver:.7,roofRise:2.0,ribs:6,tier:'poor',furn:false,
   opens0:[{a:-PI/2,w:.95,h:2.0,door:true,visor:true}],opens1:[{a:PI/2,w:.5,y:1,h:.9},{a:x<0?PI:0,w:.5,y:1,h:.9}]});
  box('cobble',0,0,0,3.6,.3,2.2,P('cobble'));
  for(const s of [-1,1])box('ashlar',s*1.65,.3,0,.42,3.2,1.2,P('ashlar'));
  box('ashlar',0,3.5,0,3.9,.5,1.26,P('ashlar'));
  ynCrescentVisor(0,-.4,1.2,PI/2,1.1,4.05,.7,'slate',P('slate'));
  svLeaf(0,.31,0,0,2.86,3.16,{mk:'ironwood',col:P('ironwood'),t:.08,style:'plank',hwCol:0xb88e48,name:'rim gate'});
  door(0,.31,.6,0,2.9,3.2);}});

/* ---------------------------------------------------------------- the sealed chamber (vault): the tunnel's first chamber */
defBuilding({key:'khv_sealed_chamber',name:'The Sealed First Chamber',seed:7907,cls:'building',w:9,d:7,h:6,
 tags:{types:['military'],wealth:'rich',style:'cliff',role:'vault'},
 note:'the tunnel\'s first chamber, an Ancient bulkhead of seamless grey with one cyan port never opened; the halved cut an ironwood hatch beside it and keep their silver within',
 build(){const g=KHV_ANC;box('granite',0,0,0,8,4.6,5.6,g);box('granite',0,4.6,0,7.4,.62,5.1,0x4c5055);
  box('glow',0,1.6,2.805,1.6,.8,.04,0x56d8e6);haloAt(0,2,3,0x56d8e6,false);
  box('iron',0,1.5,2.84,1.84,.08,.05,P('iron'));box('iron',0,2.42,2.84,1.84,.08,.05,P('iron'));
  box('ironstone',2.8,.004,2.86,1.4,2.3,.14,P('ironstone'));
  svLeaf(2.8,.02,2.96,0,.86,1.9,{mk:'ironwood',col:P('ironwood'),t:.06,style:'plank',hwCol:0xb88e48,name:'vault hatch'});door(2.8,.02,3.0,0,.9,1.9);}});

/* ---------------------------------------------------------------- the pairing ring (kit): where chosen sisters swear */
defBuilding({key:'khv_pairing_ring',name:'Pairing Ring of the Chosen Sisters',seed:7908,cls:'feature',kind:'ring',w:10,d:10,h:4,budget:30000,front:{x:0,z:5,yaw:0},
 tags:{types:['religious'],wealth:'poor',style:'freestanding'},
 note:'a sand ring in a low cobble kerb, two ironwood posts bound by one rope where two halved women swear themselves twins; a seer\'s basin at the head',
 build(){ynDrumWall(0,0,4.2,4.6,.004,.42,'cobble',P('cobble'),[],{a0:PI/2+.18,a1:PI/2-.18+TAU});   /* the kerb, open at the front */
  sector('sand',0,0,0,4.18,0,TAU,.004,.05,P('sandG'),32);
  for(const x of [-.7,.7]){cyl('ironwood',x,.05,-1.4,.09,2.4,P('ironwood'),8);cone('bronze',x,2.45,-1.4,.12,.3,P('bronze'),8);}
  sagRope('rope',[-.7,1.6,-1.4],[.7,1.6,-1.4],.12,.025,P('rope'),6);
  FURNISH('yonni_common_seer_basin',0,.05,-3.2,0);FURNISH('yonni_common_bench',-2.6,.05,1.6,PI/3);FURNISH('yonni_common_bench',2.6,.05,1.6,-PI/3);}});

/* ---------------------------------------------------------------- the tunnel mouth (kit): the road back to Dimer */
defBuilding({key:'khv_tunnel_mouth',name:'Mouth of the Dimer Tunnel',seed:7909,cls:'feature',kind:'tunnel',w:10,d:6,h:7,budget:30000,front:{x:0,z:3,yaw:0},
 tags:{types:['infrastructure'],wealth:'poor',style:'cliff'},
 note:'the Ancient tunnel\'s portal in grey, its throat dark stone, an ironwood half-gate the exiles hung across it with a myrtle sprig they may not burn',
 build(){const g=KHV_ANC;for(const s of [-1,1])box('granite',s*3.6,0,0,2.2,5.6,4.6,g);box('granite',0,5.6,0,9.6,1.2,4.8,0x4c5055);
  box('ironstone',0,.006,-2.1,5.0,5.58,.2,0x1c1816);box('stone',0,.004,0,4.98,.04,4.5,P('stone'));
  for(const x of [-2.2,-.8,.8,2.2])box('ironwood',x,0,1.6,.18,2.2,.18,P('ironwood'));box('ironwood',0,1.9,1.6,5,.16,.14,P('ironwood'));box('ironwood',0,.9,1.6,5,.16,.14,P('ironwood'));
  sph('turf',2.2,2.18,1.62,.16,P('leaf'),1,8);}});

/* ---------------------------------------------------------------- the powder stall (fence): powder and salvage sold */
defBuilding({key:'khv_powder_stall',name:'Powder Stall',seed:7910,cls:'building',w:9,d:9,h:7,cut:true,
 tags:{types:['shop'],wealth:'middle',style:'freestanding',role:'fence',job:'trading'},
 note:'a small sea-lime drum under a verdigris umbrella where Mother Nitre\'s powder and the salvage are sold to whoever will buy; kegs, scale, chest',
 build(){khvDrum({r:2.6,baseH:2.4,shaftH:.6,opens1:[],baseMk:'cobble',shaftMk:'sealime',roofMk:'verdigris',roofOver:1.4,roofRise:1.8,ribs:8,tier:'poor',furn:false,
   opens0:[{a:PI/2,w:1.0,h:2.0,door:true,visor:true},{a:PI*.15,w:.6,y:.9,h:.9},{a:PI*.85,w:.6,y:.9,h:.9}]});
  ynFurn([['yonni_works_weigh_scale',-1,.16,-.9,0],['yonni_trade_barrels',1.1,.16,-.9,0],['yonni_common_chest',-1.2,.16,.6,PI/2],['yonni_trade_stall',.8,.16,.7,-PI/2]]);}});

/* ---------------------------------------------------------------- the pack pen (mounts): pack stock only, they go on foot */
defBuilding({key:'khv_pack_pen',name:'Pack-Stock Pen',seed:7911,cls:'feature',kind:'pen',w:12,d:12,h:5,budget:30000,front:{x:0,z:6,yaw:0},
 tags:{types:['farm'],wealth:'poor',style:'freestanding'},
 note:'a cobble ring pen with an ironwood gate leaf, a shade canopy on one post and a trough: the pack goats and mules (the halved go on foot)',
 build(){ynDrumWall(0,0,5.2,5.6,.004,1.1,'cobble',P('cobble'),[{a:PI/2,w:1.6,h:1.1,door:true,quoins:false}]);
  sector('earth',0,0,0,5.18,0,TAU,.004,.03,P('earth'),32);
  ynUmbrellaCanopy(-1.6,-1.8,.16,2.6,.03,2.6,1.1,{finial:false,struts:8});
  FURNISH('yonni_trade_trough',2,.03,-1.6,-PI/4);
  svFaunaSocket('goat',1,0,1,0,{n:4});}});

/* ---------------------------------------------------------------- the watch (lookouts) */
defBuilding({key:'khv_watch',name:'Rim Watch Drum',seed:7912,cls:'building',w:9,d:9,h:15,
 tags:{types:['military'],wealth:'poor',style:'freestanding',role:'watchtower'},
 note:'a slender cobble watch drum with a corbelled lookout and a shade canopy, the half finial; it watches the salt trains on the bed',
 build(){khvDrum({r:2.2,baseH:3.4,shaftH:3.2,baseMk:'ironstone',shaftMk:'sealime',roofMk:'slate',roofOver:.9,roofRise:1.6,ribs:6,tier:'poor',furn:false,
   upperH:1.6,upperR:2.9,arcade:true,bays:8,stair:{a0:PI*.62,sweep:PI*1.1,y1:6.8},furnUpper:false,
   opens1:[{a:PI/2,w:.5,y:1.2,h:.9},{a:-PI/2,w:.5,y:1.2,h:.9}]});}});

/* ---------------------------------------------------------------- the tribute stone: where the toll is laid down */
defBuilding({key:'khv_tribute_stone',name:'Tribute Stone',seed:7913,cls:'feature',kind:'stone',w:4,d:4,h:3.6,budget:8000,front:{x:0,z:2,yaw:0},
 tags:{types:['religious'],wealth:'poor',style:'freestanding'},
 note:'a standing stone on a flagstone apron with one spear driven in beside it: a caravan lays its toll here and passes',
 build(){sector('flagstone',0,0,0,1.8,0,TAU,.004,.12,P('flagstone'),16);
  box('granite',0,.12,0,.9,2.8,.5,P('granite'));box('granite',0,2.92,0,.7,.4,.42,P('granite'));
  cyl('ironwood',.9,.12,.4,.035,2.4,P('ironwood'),8);cone('bronze',.9,2.52,.4,.06,.3,P('brass'),8);
  FURNISH('generic_basket',-.9,.12,.7,0);FURNISH('generic_sack',.2,.12,1.1,0);}});

/* ---------------------------------------------------------------- the nitre works (kit, hazard): out on the flats */
defBuilding({key:'khv_nitre_works',name:'Nitre Works',seed:7914,cls:'feature',kind:'works',w:16,d:12,h:6,budget:60000,front:{x:0,z:6,yaw:0},
 tags:{types:['industry'],wealth:'poor',style:'freestanding'},
 note:'the strandline scrapings leached in a row of vats, the lye boiled in bronze pans over fire, the crystals dried on racks; downwind of the gallery (the record\'s hazard rule)',
 build(){for(let i=0;i<4;i++){const x=-5.4+i*2.4;cyl('ironwood',x,0,-3,.85,1.2,P('ironwood'),12);sph('earth',x,1.18,-3,.78,P('earth'),.12,12);}
  for(const x of [-3,3]){ynDrumWall(x,1,.7,1.1,.004,.7,'ironstone',P('ironstone'),[]);cyl('bronze',x,.72,1,1.2,.16,P('bronze'),16);haloAt(x,.4,1,0xd9762c,false);smokeAt(x,1.2,1,{kind:'fire'});}
  for(const x of [-6,6]){for(const z of [3.4,4.8])cyl('ironwood',x,0,z,.06,1.6,P('ironwood'),6);box('planks',x,1.6,4.1,1.6,.06,1.8,P('planks'));}
  ynUmbrellaCanopy(0,4.2,.16,2.8,0,3,1.1,{finial:false,struts:8});
  FURNISH('yonni_trade_vat',-5,.0,.6,0);FURNISH('generic_sack',4.8,0,-.6,0);}});

/* ---------------------------------------------------------------- the magazine (kit, hazard): the powder kept apart */
defBuilding({key:'khv_magazine',name:'Powder Magazine',seed:7915,cls:'building',w:8,d:8,h:6,
 tags:{types:['military'],wealth:'poor',style:'freestanding',role:'magazine'},
 note:'a half-sunk ironstone drum under a heavy turf canopy, one ironwood door on bronze hinges, no window; the record keeps it 60 m and more from every bed',
 build(){const r=2.6,y0=.16;ynRootSkirt(0,0,r,3.6,{mk:'ironstone',plinthH:y0+.2});ynFloorDisc(0,0,r-.05,y0,'flagstone',P('flagstone'));
  ynDrumWall(0,0,r-.5,r,y0,2.1,'ironstone',P('ironstone'),[{a:PI/2,w:1.0,h:1.85,door:true,visor:true}]);
  ynCanopy(0,0,r,r+.5,y0+2.1,1.4,{mk:'turf',ribs:0,finial:false});}});

/* ---------------------------------------------------------------- the shade drum: a rain-canopy turned to shade */
defBuilding({key:'khv_shade_drum',name:'Shade Canopy of the Halved',seed:7916,cls:'feature',kind:'canopy',w:8,d:8,h:6,budget:20000,front:{x:0,z:4,yaw:0},
 tags:{types:['civic'],wealth:'poor',style:'freestanding'},
 note:'a Yonni umbrella canopy raised in the dry yard for shade, not rain; the half finial on top; a bench and a brazier under it',
 build(){const T=ynUmbrellaCanopy(0,0,.2,3.4,0,3.2,1.4,{finial:false});khvHalfFinial(0,T-.18,0,.8);
  FURNISH('yonni_common_bench',-1.6,0,1.2,PI/3);FURNISH('yonni_common_brazier',1.2,0,-1.2,0);}});

/* ---------------------------------------------------------------- the HQ whole, drawn from the record */
const KHV_HQ_STAGE=['established','foothold','surge','queened','anointed','shattered'];
defBuilding({key:'khv_monomer',name:'Monomer: the gallery of the Halved (BF-17 HQ)',seed:7917,cls:'feature',kind:'hq',w:350,d:70,h:16,budget:2400000,front:{x:0,z:35,yaw:0},
 tags:{types:['military'],wealth:'poor',style:'cliff'},
 note:'the HQ as KCAMP.halved.hq() lays it: Monomer\'s lowest gallery (an Ancient floor, back wall and broken roof beams) with the rim gate, cistern store, pit cell, paired alcoves, forge, queen\'s drum, pairing ring, sealed chamber and tunnel mouth in their chambers (GALLERY); the powder stall, pack pen, tribute stone and watch in the yard before the gate; the nitre works and the magazine on the flats downwind',
 build(o){const st=KHV_HQ_STAGE[(o.v|0)%KHV_HQ_STAGE.length],R=KCAMP.halved.hq({id:'khv-hq',world:0,stage:st}),g=KHV_ANC;
  if(R.error)reportErr('khv_monomer: '+R.error);
  /* the record's frame: x from the rim gate (0) to the tunnel (94), the yard and the flats at -x; centred on the extent
     (x -250 to 96) */
  pushM(TF(77,0,0));
  /* the gallery: an Ancient floor, the back wall and the two end walls, roof beams over the back half (the front fell) */
  box('granite',47,.011,0,93.4,.06,51.6,g);   /* its underside clear of the pieces' own footings (0, .004, .006) */
  box('granite',47,0,-27,96,9,2,g);
  box('granite',95,0,0,2,9.4,56,g);
  for(const s of [-1,1])box('granite',0,0,s*15.5,1.6,9,21,g);
  for(let x=8;x<92;x+=12)box('granite',x,8.4,-14,1.2,1.2,26,0x4c5055);
  /* each slot's piece where the record lays it */
  const FACE={gate:-PI/2,boss:-PI/2,vault:-PI/2,khv_tunnel_mouth:-PI/2,store:0,forge:0,cages:PI,beds:PI,khv_pairing_ring:PI},done={};
  for(const s of R.slots){if(!s.at||!s.fill||s.fill.fill!=='piece')continue;const k=s.fill.key,key=s.at.bay||s.kind;if(done[key])continue;done[key]=1;
   const ry=FACE[s.kind]!=null?FACE[s.kind]:s.kind==='lookouts'?-PI/2:Math.atan2(-40-s.at.x,-s.at.z);
   place(k,s.kind==='lookouts'?s.at.x-6:s.at.x,s.kind==='lookouts'?-8:s.at.z,ry,{});}
  place('khv_shade_drum',-30,-12,0,{});
  popM();}});
