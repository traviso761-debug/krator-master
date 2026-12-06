// prefix: et
// ================================================================= THE ETERNIAN WORKS (PLAN.md section 4, P6): the trades that are
// the State's own: fired brick and celadon tile, porcelain, paper and print (the paper state). The kiln and the tile
// works are hexagonal (the owner, 2026-10-20), courts of six ranges round their kilns. Together the census's industrial
// workers.

/* the kiln works: a hexagonal court of six brick sheds round three bottle kilns, the clay heaps and the stacks of fired
   brick in the court, a gate through the front shed */
defBuilding({key:'et_kiln',name:'Kiln works',seed:7401,cut:true,w:26,d:26,h:14,budget:120000,front:{x:0,z:12,yaw:0},
 tags:{types:['industry'],wealth:'middle',style:'common',job:'pottery'},
 note:'a hexagonal court of brick sheds round three bottle kilns, clay heaps and stacks of fired brick, a gate through the front shed',
 build(o){const br=P('brick'),brD=new THREE.Color(br).multiplyScalar(.86),RO=12,RI=8,G=.3,H=3.4,api=RI*ET_HEX_AP,apo=RO*ET_HEX_AP,dep=apo-api;
  prism('stone',etHex(RO+.3),0,G,P('stoneD'));prism('earth',etHex(RI),G-.02,G+.03,P('earth'));
  etHexFaces((api+apo)/2,(k)=>{const front=k===1,zi=-dep/2+ET_T/2,zo=dep/2-ET_T/2;
   pushM(TF(0,0,zi,PI));etWall(RI,G,H,'brick',br,front?[{x:0,w:2.4,h:2.8,gap:true}]:[{x:-1.5,w:2.4,h:2.6,gap:true},{x:1.8,w:1.0,h:1.2,y:1.0,dark:true,head:'flat'}],{frame:brD});popM();
   pushM(TF(0,0,zo));etWall(RO,G,H,'brick',br,front?[{x:0,w:2.4,h:2.8,gap:true}]:[{x:-2,w:.8,h:.9,y:1.6,dark:true,head:'flat',shut:false},{x:2,w:.8,h:.9,y:1.6,dark:true,head:'flat',shut:false}],{frame:brD});popM();
   for(const s of [-1,1])beam('brick',[s*RI/2,G+H/2,zi],[s*RO/2,G+H/2,zo],.3,br,false,undefined,H);
   etPent((RI+RO)/2+.6,dep,G+H+.05,G+H+.9,{mk:'tile',ribs:.3,ov:.4});
   if(front){etStepHead(0,G+3.0,dep/2+.05,2.6,{mk:'brick',col:brD});etPlaque(-1.95,G+1.1,dep/2,.55,.55,{items:['office:fire']});}   /* the works are the State's: its plaque, the office of fire */
   if(k===3)FURNISH('job_plank_stack',0,G,0,0);if(k===5)FURNISH('eternian_common_bench',0,G,-dep/2+.5,0);
   if(k===2)FURNISH('generic_crate',1,G,0,0);if(k===4)FURNISH('job_bales',0,G,.2,0);});
  for(const [a,r] of [[PI/2+.2,3.2],[PI/2+2.3,3.4],[PI/2-2.0,3.3]])etBottleKiln(Math.cos(a)*r,Math.sin(a)*r,1.8,11);
  for(const [x,z] of [[-3.4,4.6],[3.2,4.4]])ellip('earth',x,G,z,1.2,.7,1.0,new THREE.Color(0x8a6a4a),0,8);   /* the clay */
  for(let i=0;i<3;i++)box('brick',4.8,G+i*.5,-1.4+i*.1,1.6-i*.3,.5,1.0,br);}});

/* the tile works: the celadon works, a hexagon of drying ranges round a glazing hall, racks of green tile drying, the
   glaze vats, a muffle kiln in the yard behind */
defBuilding({key:'et_tile_works',name:'Tile works',seed:7402,cut:true,w:24,d:28,h:14,budget:110000,
 tags:{types:['industry'],wealth:'middle',style:'common',job:'pottery'},
 note:'the celadon works: a hexagonal glazing hall under celadon, racks of green tile drying round it, the glaze vats, a muffle kiln behind',
 build(o){etTrade({plan:'hex',R:5.2,storeys:1,sh:4,mk:'brick',roof:'ogee',roofMk:'celadon',steel:true,plaque:{items:['office:bowl']},
   furn:[['eternian_common_table',4,.6],['eternian_common_chest',3,.5],['eternian_common_bench',5,.45],['generic_storage_jar',2,.6],['generic_crate',0,.6]],
   extra:F=>{for(let i=0;i<6;i++){const a=i*PI/3+PI/6,r=9.2;pushM(TF(Math.cos(a)*r,0,Math.sin(a)*r,PI/2-a));etDryRack(0,0,3.6,'celadon',etKeyCol('celadon'));popM();}
    for(const s of [-1,1])lathe('stone',s*2.2,7.2,[[.7,0],[.7,.9],[.6,.9],[.6,.3]],12,P('stoneD')),cyl('water',s*2.2,.3,7.2,.58,.5,new THREE.Color(0x6a9a82),12);   /* a hollow vat: the glaze 10 cm under the rim, clear of the inner wall */
    etBottleKiln(0,-9.5,1.6,9);}});}});

/* the porcelain works: a long brick shed with the wheels, a muffle kiln and the finished ware on its shelves */
defBuilding({key:'et_porcelain',name:'Porcelain works',seed:7403,cut:true,w:16,d:10,h:12,budget:80000,
 tags:{types:['industry'],wealth:'middle',style:'common',job:'pottery'},
 note:'a brick shed of wheels and shelves of white ware, a muffle kiln at its end',
 build(o){etTrade({w:11,d:7,storeys:1,sh:3.6,mk:'brick',roof:'gable',roofMk:'tile',steel:true,doorX:-2,plaque:{items:['office:bowl']},
   furn:[['eternian_common_table',-1,-.8,0],['eternian_common_table',2.5,-.8,0],['generic_pantry_shelf',-4.4,-3.05,0],['generic_crate',4.2,2.4,0],['eternian_common_bench',1,2.9,PI]],
   extra:F=>{pushM(TF(-1.5,0,0));etBottleKiln(7.4,0,1.4,8);popM();}});}});

/* the paper mill on a canal: the vat house, the drying loft over it with its louvres, a waterwheel on the race */
defBuilding({key:'et_paper_mill',name:'Paper mill',seed:7404,cut:true,w:16,d:13,h:12,budget:90000,
 tags:{types:['industry'],wealth:'middle',style:'common',job:'milling'},
 note:'the vat house and the louvred drying loft over it, a waterwheel on the race',
 build(o){etTrade({w:12,d:8,storeys:2,mk:'block',upMk:'lime',roof:'gable',roofMk:'tile',plaque:{items:['office:paper']},
   furn:[['generic_storage_jar',-4,-2.6,0],['generic_storage_jar',-3,-2.6,0],['eternian_common_table',1.5,-1,0],['job_bales',3.8,2.2,0],['eternian_common_bench',0,2.9,PI,1],['generic_crate',3.5,-2.6,0,1]],
   extra:F=>{for(let i=0;i<5;i++)box('timber',-4.4+i*2.2,F.G+F.sh+.3,4.06,1.6,F.sh-.6,.08,P('timberL'));   /* the drying loft's louvres */
    box('water',8.2,0,0,2.6,.5,12,new THREE.Color(ET_WATER));box('stone',8.2,0,0,3.2,.3,12.4,P('stoneD'));
    pushM(TF(8.2,1.9,1.0,PI/2));ring('timber',0,0,0,1.8,.12,P('timber'),0,PI/2);for(let i=0;i<10;i++){const a=i*TAU/10;box('timber',Math.sin(a)*1.6,Math.cos(a)*1.6-.3,0,.12,.6,.9,P('timber'),0,0,-a);}popM();}});}});

/* the block printer's shophouse: the shop on the street with its racks of type, the press behind, the printed sheets
   hung to dry over the yard */
defBuilding({key:'et_printer',name:'Printer',seed:7405,cut:true,w:11,d:11,h:10,budget:70000,
 tags:{types:['shop'],wealth:'middle',style:'common',job:'trading'},
 note:'a shophouse with racks of type and a press behind, printed sheets drying over the yard',
 build(o){etTrade({w:8,d:7,storeys:2,shop:true,roof:'flat',crown:true,crownMask:'terracotta',sign:[-1,3.5],board:{items:['house:book','~kla']},   /* the house of books, the Kla (Clarke) family */
   furn:[['eternian_common_archive_shelf',-2.4,-3.05,0],['eternian_common_register_desk',1.8,-3.0,0],['eternian_common_table',.8,0,0],['generic_writing_supplies',.8,0,0],['eternian_common_bed',2,-2.3,0,1],['eternian_common_chest',-1,-3.0,0,1]],
   extra:F=>{for(let i=0;i<3;i++){box('iron',-3+i*3,0,-4.6,.08,2.4,.08,P('iron'));}box('iron',0,2.3,-4.6,6.2,.04,.04,P('iron'));
    for(let i=0;i<9;i++)box('lime',-2.8+i*.7,1.6,-4.6,.5,.7,.01,new THREE.Color(0xf0e8d6));}});}});

/* the lacquer workshop (openworld/TRADE-SCOPE.md 7.6; owner 2026-12-05: Eternian ideogram motifs in gold on black lacquer):
   Eternian hexagonal State lacquer hall under a celadon ogee roof, flanked by monumental slatted damp-curing cabinets over
   water pans, west tapping buckets & raw sap cisterns, an east 0.90 m wet-polishing bench under a stepped celadon canopy,
   gold-on-obsidian ideogram display plaques (core/script), and bounded 3-tier iron-and-timber racks of obsidian, vermilion
   and celadon-inlaid bowls, boxes and trays with gilt brass stringing. */
defBuilding({key:'et_lacquer_works',name:'Lacquer workshop',seed:7406,cut:true,w:22,d:18,h:11,budget:95000,
 tags:{types:['industry'],wealth:'middle',style:'common',job:'pottery'},
 note:'a hexagonal State lacquer hall under celadon with exterior damp-curing cabinets, tapping sap pots, a 0.90 m wet-polishing bench, gold-on-black-lacquer ideogram plaques (core/script), and bounded racks of finished black-and-gilt bowls, boxes and trays',
 build(o){etTrade({plan:'hex',R:4.6,storeys:1,sh:3.8,mk:'brick',roof:'ogee',roofMk:'celadon',steel:true,plaque:{items:['office:bowl']},
   furn:[['eternian_common_table',4,.6],['eternian_common_bench',5,.45],['eternian_common_chest',3,.5],['generic_pantry_shelf',2,.55],['generic_storage_jar',0,.6],['generic_crate',0,1.25]],
   extra:F=>{const stD=P('stoneD'),tm=P('timber'),tmL=P('timberL'),ir=P('iron'),gd=P('gold'),
     sapC=new THREE.Color(0x2a180c),lacB=new THREE.Color(0x161414),lacR=new THREE.Color(0x8c1e1a),lacC=new THREE.Color(0x4a7a68),wat=new THREE.Color(ET_WATER);
    /* 1. Tapping buckets & raw sap pots + settling trough (west yard, bounded count: 8 pots + 2 stone sap cisterns) */
    box('stone',-7.4,0,1.2,3.4,.14,5.6,stD);
    box('timber',-7.4,.82,-.6,2.2,.08,.75,tm);
    for(const s of[-1,1])for(const t of[-1,1])box('timber',-7.4+s*.95,.14,-.6+t*.28,.08,.68,.08,tm);
    box('timber',-7.4,.90,-.6,1.8,.12,.52,tmL);box('water',-7.4,.98,-.6,1.68,.04,.40,sapC);
    for(let i=0;i<4;i++)for(let j=0;j<2;j++){const px=-8.4+i*.66,pz=.8+j*.72;
     cyl('terracotta',px,.14,pz,.15,.36,P('terracotta'),10);cyl('water',px,.46,pz,.12,.04,sapC,10);}
    for(const sx of[-8.1,-6.7]){lathe('stone',sx,3.0,[[.42,.14],[.42,.74],[.36,.74],[.36,.30]],12,stD);cyl('water',sx,.32,3.0,.34,.36,sapC,12);}
    /* 2. Two monumental Eternian damp-curing cabinets (muro) on water pans flanking the north yard */
    for(const cx of[-7.2,7.2]){
     box('stone',cx,0,-5.6,2.4,.18,1.1,stD);box('water',cx,.16,-5.6,2.1,.05,.82,wat);   /* humidity pan */
     box('block',cx,.18,-5.96,2.2,1.92,.14,P('block'));                                 /* cast-block back */
     for(const s of[-1,1])box('timber',cx+s*1.02,.18,-5.6,.12,1.92,.92,tm);
     box('timber',cx,2.10,-5.6,2.36,.12,1.06,tm);box('stone',cx,2.22,-5.6,2.1,.10,.90,stD);   /* stepped Deco cornice */
     for(let l=0;l<4;l++){const sy=.48+l*.40;box('timber',cx,sy,-5.6,1.96,.05,.72,tmL);
      for(let k2=0;k2<3;k2++)cyl('glaze',cx-.6+k2*.6,sy+.05,-5.55,.12,.09,k2%2?lacR:lacB,10);}
     for(const s of[-1,1]){box('timber',cx+s*.52,.22,-5.16,.96,1.82,.06,tmL);box('iron',cx+s*.52,1.1,-5.12,.94,.06,.03,ir);}}
    /* 3. East wet-polishing bench (exact 0.90 m high) under a stepped timber & celadon canopy */
    for(const sx of[5.9,8.9])for(const sz of[1.5,3.3])box('timber',sx,0,sz,.12,2.55,.12,tm);
    box('timber',7.4,2.55,2.4,3.3,.14,2.1,tm);box('celadon',7.4,2.69,2.4,3.5,.16,2.3,P('celadon'));
    box('timber',7.4,.83,2.4,2.8,.07,.86,tm);                                           /* 0.90 m top */
    for(const s of[-1,1])for(const t of[-1,1])box('timber',7.4+s*1.25,0,2.4+t*.34,.09,.83,.09,tm);
    box('stone',6.5,.90,2.4,.62,.06,.46,stD);                                           /* charcoal whetstone */
    lathe('stone',7.35,2.4,[[.20,.90],[.20,1.04],[.16,1.04],[.16,.94]],10,stD);cyl('water',7.35,.95,2.4,.15,.07,wat,10);
    cyl('glaze',8.0,.90,2.34,.13,.10,lacB,10);ring('gold',8.0,1.00,2.34,.12,.012,gd,PI/2,0);
    box('glaze',8.45,.90,2.4,.28,.15,.22,lacR);box('gold',8.45,.97,2.51,.26,.02,.02,gd);
    /* 4. Two bounded 3-tier iron-and-timber display racks of finished bowls, boxes and trays (15 pieces each) */
    const rack=(rx,rz,ry)=>{pushM(TF(rx,0,rz,ry));
     for(const s of[-1,1])for(const t of[-1,1])box('iron',s*1.44,0,t*.28,.06,1.82,.06,ir);
     for(let tier=0;tier<3;tier++){const sy=.45+tier*.50;box('timber',0,sy,0,3.0,.05,.62,tmL);
      for(let i=0;i<5;i++){const u=-1.1+i*.55,col=i%3===0?lacB:i%3===1?lacR:lacC;
       if(tier===0){cyl('glaze',u,sy+.05,0,.12,.09,col,10);ring('gold',u,sy+.14,0,.115,.012,gd,PI/2,0);}
       else if(tier===1){box('glaze',u,sy+.05,0,.28,.15,.22,col);box('gold',u,sy+.12,0.11,.26,.02,.02,gd);}
       else{cyl('glaze',u,sy+.05,0,.21,.025,col,12);ring('gold',u,sy+.075,0,.20,.01,gd,PI/2,0);}}}
     popM();};
    rack(7.4,-1.6,0);
    rack(5.6,6.0,0);
    /* 5. Eternian ideogram lacquer display boards (gold on black lacquer via core/script look:'heir') on bronze-footed stands */
    for(const [px,pz,it] of [[2.8,5.8,'office:bowl'],[-3.4,5.4,'house:bowl']]){
     box('stone',px,0,pz,.95,.18,.42,stD);
     for(const s of[-1,1])box('iron',px+s*.40,.18,pz,.06,1.55,.06,ir);
     etPlaque(px,1.25,pz+.04,.82,.82,{items:[it],look:'heir'});}}});}});
