// ================================================================= CORE/REGION DATA — the Lizardmen's tune (Z0-Z2)
// [G data] core/simulation/PROPOSAL-LIZARDMEN.md (the owner, 2026-11-16: "the lizardmen will be autarkic but trade among their
// own villages ... exchange goods through customs that make sense only to them ... a command economy directly moving goods
// and agents with little concern for 'profit'"; 2026-11-17: "implement the lizardmen settlements and tune"). The Lizardmen's
// country as data for core/region's valley host (core/region/50-region-valley.js, H.simValley), in Xanadu's frame
// (XAN_TUNE.px: metres from px 1191,1569, 2 km a pixel), so it can join the East Rift at Z5. Read in place by the tests
// (core/region/tests/test-lizardmen.js) and by the settlement pages (settlements/gila and the towns after it).
//   LZ_TUNE.px(px, py)     metres in Xanadu's frame
//   LZ_TUNE.goods          every good and its unit (kg)
//   LZ_TUNE.diet           a person's year by the kind of place (town, cavern, warren), kg
//   LZ_TUNE.places         the towns, the eight warren sub-districts (in bulk: core/simulation/LIZARDMEN-CENSUS.md section 2,
//                          agreed 2026-11-17) and the two reliquaries, with the owner's people (Basilisk 30,000 — raised from
//                          15,000 by the owner, 2026-11-17: "turn up the pop numbers (30k?) and pack the buildings more
//                          closely"; Tuatara, Komodo, Gila, Iguana ~3,000; Skink, the salt village, 1,500; the Tubes ~1,000;
//                          the warrens 20,000-40,000: 30,000 here, 18,000 across warrens-e1..e4 and 12,000 across
//                          warrens-w1..w4) and what each makes a year. GILA IS GL_REC (settlements/gila/src/88-gl-records.js):
//                          its people, works and needs are read from the village's own records when they are loaded, so the two
//                          cannot drift (the test holds them)
//   LZ_TUNE.coil           the Coil (section 3): two loops that meet at the capital, the west (Iguana, warrens-w1, Skink,
//                          warrens-w2, Gila, the west reliquary, the Tubes, warrens-w3, warrens-w4) and the east (warrens-e4,
//                          the east reliquary, Tuatara, warrens-e2, warrens-e3, Komodo, warrens-e1). Outward is forward round a
//                          loop, away from the capital; inward is back
//   LZ_TUNE.allot          the Allotment (core/region/51-region-allot.js): the Interpreters plan at each quarter-day
//   LZ_TUNE.valley(o)      the valley spec; o {allot (true: the Allotment on), scale, bulk, days (the stocked start)}
// Everything here is proposed unless the comment quotes the owner. No money: nothing is priced, nothing bought or sold.
var LZ_TUNE=(function(){'use strict';
const T={},D=1/365,yr=365;
T.px=(px,py)=>({x:(px-1191)*2000,z:(py-1569)*2000});
T.faction={id:'lizardmen',name:'The Lizardmen of the Rift floor'};
T.goods={grain:{unit:'kg'},produce:{unit:'kg'},fish:{unit:'kg'},lakecake:{unit:'kg'},meat_hide:{unit:'kg'},salt:{unit:'kg'},
 evaporites:{unit:'kg'},copper:{unit:'kg'},tin:{unit:'kg'},zinc:{unit:'kg'},bronze:{unit:'kg'},bronze_ware:{unit:'kg'},bone:{unit:'kg'},
 reed_lacquer:{unit:'kg'},relics:{unit:'kg'},
 /* Z4: what the raids carry home, in Xanadu's units (the joint run merges the two lists): the Vale's tools and arms (steel, kept
    in the plunder warehouse and never used: DESIGN.md), its goldwork and the Golden Tears' ore (valuables) */
 tools:{unit:'kg'},arms:{unit:'piece'},goldwork:{unit:'piece'},goldore:{unit:'kg'}};
/* Reconciliation (PROPOSAL-SOUTH-INTEGRATION.md §2): Rift-floor metallurgy uses calamine zinc-brass (zero primary tin deposit;
   Cu 5,169.5 + Zn 4,651.5 => 80-85% Cu / 15-20% Zn brass + trace placer cassiterite & Ancient salvage). Kept as metadata beside
   the bronze-denominated SIM cast recipe so Gila GL_REC & test-lizardmen.js stay intact. */
T.metallurgy={alloy:'calamine_zinc_brass',tin_goodY:0,copper_goodY:5169.5,zinc_goodY:4651.5,
 composition:'80-85% Cu / 15-20% Zn calamine brass + trace placer cassiterite & Ancient salvage',
 cast_chain_note:'SIM cast recipe remains bronze-denominated for Gila ledger continuity (GL_REC)'};
/* a person's year (kg). The town's is Gila's (GL_REC's needs over its 3,000: grain 700 t, produce 250, lakecake or fish 120,
   meat and hide 90, salt 25, bronze ware 6, bone 12, reed and lacquer 36); the warrens' a countryside's (less salt and
   bronze, more meat); the Tubes' a cavern's (its fungus beds count as produce: kits/crops pale-fungi, grown in the dark) */
T.diet={town:{grain:233.33,produce:83.33,fish:40,meat_hide:30,salt:8.333,bronze_ware:2},
 cavern:{grain:242,produce:120,fish:40,meat_hide:20,salt:8.333,bronze_ware:2},
 warren:{grain:220,produce:80,meat_hide:40,salt:6,bronze_ware:.5}};   /* cavern grain 150 to 242 (the Sim master, 2026-12-04): its castes' need (Gila's mix, 0.755 kg grain-eq a head a day) less its produce, fish and meat; every other row within band of its castes' need */
/* the bronze hall's batch (Basilisk: Tuatara's copper and Komodo and Iguana's tin, nine to one); every town's smiths rework the
   allotted bronze into tools, lamellae and clapperless bells, a kilo for a kilo */
T.chain={cast:{in:{copper:9,tin:1},out:{bronze:10},hours:30},rework:{in:{bronze:1},out:{bronze_ware:1},hours:10}};
/* THE PLACES. id (the map's pin where it has one), name, px, py, people, diet (a kind, or its own), make: {good: kg a year
   from the place's own works}, smiths (true: a rework batch for its bronze ware), cast (the bronze hall), sink (the
   reliquary its relics go to), loop (its Coil loop). make is what the place's ground and works give (PROPOSAL-LIZARDMEN
   section 2; LIZARDMEN-SURVEY section 4): */
T.places=[
 {id:'slrodrkrls',key:'basilisk',name:'Basilisk, the stone capital at the eastern sea',px:766.6,py:1597.25,people:30000,diet:'town',
  make:{grain:2800000,produce:2550000,fish:1200000,meat_hide:900000,salt:85000,bone:96000},extra:{evaporites:16000/30000,bone:108000/30000},
  smiths:true,cast:true,why:'the owner, 2026-11-17: raised to 30,000 ("turn up the pop numbers (30k?) and pack the buildings more closely") at agreed sabkha pin 766.6,1597.25; southern/western alluvial paddies make 2,800 t of its 7,000 t grain need (4,200 t imported from Iguana and the warrens); 85 t wet-season salt (2.8 kg/head vs 7.7 kg/head originally: Skink and Gila supply two-thirds of the capital\'s salt); the bronze hall casts what Tuatara, Komodo and Iguana dig'},
 {id:'szv27b2reu',key:'tuatara',name:'Tuatara, on the volcanic savanna above the eastern sea',px:818,py:1554,people:3000,diet:{grain:233.33,produce:83.33,meat_hide:70,salt:8.333,bronze_ware:2},
  make:{grain:1000000,produce:250000,meat_hide:210000,copper:98000},smiths:true,raider:true,why:'the richest ground: copper 102 nodes (98 t/yr feeding Basilisk\'s 30k bronze hall), the savanna\'s grain; no perennial water, so no fish'},
 {id:'spnqhezhiw',key:'komodo',name:'Komodo, at the eastern sea\'s far end',px:865,py:1617,people:3000,diet:'town',
  make:{grain:600000,produce:250000,fish:240000,meat_hide:90000,tin:8000},smiths:true,raider:true,why:'tin from the placers on its rivers; bamboo rice; little farmland'},
 {id:'sze26pgivd',key:'gila',name:'Gila, the salt village on its lake',px:653,py:1485,people:3000,gila:true,smiths:true,
  why:'GL_REC (settlements/gila/src/88-gl-records.js): the evaporites, the crest\'s fields, the lake\'s alga'},
 {id:'iguana',key:'iguana',name:'Iguana, the granary town on the Pile\'s plateau',px:713,py:1569,people:3000,diet:{grain:233.33,produce:83.33,meat_hide:70,salt:8.333,bronze_ware:2},
  make:{grain:3500000,produce:250000,meat_hide:210000,tin:8000,relics:1500},smiths:true,sink:'reliquary-east',
  why:'the owner, 2026-11-16: "on some prime farmland nearby" the Pile (proposed px 713,1569, -373 m, 0.6 % slope); 2026-11-17: 8 t tin on Muckle Weyt Beck r202; the 30k capital\'s granary (3,500 t grain); keeps the watch on Loj Nahn and gleans the Pile\'s lower levels'},
 {id:'skink',key:'skink',name:'Skink, the salt village under the Pile',px:691,py:1521,people:1500,diet:{grain:233.33,produce:83.33,meat_hide:50,salt:8.333,bronze_ware:2},
  make:{grain:300000,produce:125000,meat_hide:75000,salt:300000},smiths:true,
  why:'the owner, 2026-11-17: "yes add it, this will be the village of Skink": the country\'s salt was its thinnest margin (settlements/skink/PLAN.md section 1); the richest halite in the country (254) beside a salt lake, pans that dry in 1,051 mm, on the west loop between Iguana and Gila (proposed px 691,1521, no pin yet)'},
 {id:'sa8xk6pimb',key:'tubes',name:'The Tubes, the Rift line\'s ruined cavern',px:608,py:1547,people:1000,diet:'cavern',
  make:{produce:120000,fish:40000,meat_hide:20000,relics:3000},smiths:true,sink:'reliquary-west',
  why:'the owner, 2026-11-16: "both a ruin and a lizardman town of about 1000": fungus beds in the dark, the western sea\'s fish, relics from the ruined station'},
 {id:'warrens-e1',key:'warrens-e1',name:'The Basilisk sabkha and south-strand warrens',px:774,py:1605,people:6500,diet:'warren',bulk:true,
  make:{grain:1880000,produce:520000,meat_hide:260000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2 (agreed 2026-11-17): XA alluvial apron south and east of Basilisk (r762, r066, r191)'},
 {id:'warrens-e2',key:'warrens-e2',name:'The Tuatara volcanic-savanna warrens',px:812,py:1564,people:4500,diet:'warren',bulk:true,
  make:{grain:1280000,produce:360000,meat_hide:180000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: XV volcanic bench below Tuatara'},
 {id:'warrens-e3',key:'warrens-e3',name:'The Komodo and cataract-shore warrens',px:858,py:1608,people:3500,diet:'warren',bulk:true,
  make:{grain:980000,produce:280000,meat_hide:140000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: hyper-wet eastern shore and cataract delta'},
 {id:'warrens-e4',key:'warrens-e4',name:'The north-strand and battery-coast warrens',px:778,py:1579,people:3500,diet:'warren',bulk:true,
  make:{grain:990000,produce:280000,meat_hide:140000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: perennial mouths of Blek Beck and Stuan Warra and the galvanic strand'},
 {id:'warrens-w1',key:'warrens-w1',name:'The Pile-plateau and beck-rim warrens',px:718,py:1578,people:3500,diet:'warren',bulk:true,
  make:{grain:1150000,produce:280000,meat_hide:140000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: Af/Cfa tableland round Iguana and Muckle Weyt Beck'},
 {id:'warrens-w2',key:'warrens-w2',name:'The Gila salt-basin and Skink-corridor warrens',px:664,py:1492,people:4000,diet:'warren',bulk:true,
  make:{grain:1160000,produce:320000,meat_hide:160000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: lake deltas and Pimp Beck corridor between Skink and Gila'},
 {id:'warrens-w3',key:'warrens-w3',name:'The Tkyoob-bench and Tubes-mouth warrens',px:618,py:1554,people:2500,diet:'warren',bulk:true,
  make:{grain:700000,produce:200000,meat_hide:100000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: Tkyoob Warra and Kopa Warra benches below the Tubes'},
 {id:'warrens-w4',key:'warrens-w4',name:'The south-sea return-apron warrens',px:661,py:1572,people:2000,diet:'warren',bulk:true,
  make:{grain:580000,produce:160000,meat_hide:80000},smiths:true,why:'LIZARDMEN-CENSUS.md section 2: dry southern return corridor south of the Western Terminal Sea'},
 {id:'reliquary-west',key:'reliquary-west',name:'The west reliquary, on the south shore of Gila\'s spit',px:651.9,py:1486.7,people:0,store:true,
  why:'the owner, 2026-11-16: "one reliquary per cluster for now"; GL_REC.site.reliquary (2,160 m west and 3,380 m south of Gila\'s pin)'},
 {id:'reliquary-east',key:'reliquary-east',name:'The east reliquary, on the eastern sea\'s strand',px:790,py:1578,people:0,store:true,
  why:'"on the sea\'s strand between Basilisk and Tuatara" (PROPOSAL-LIZARDMEN section 1)'}];
T.byKey=k=>T.places.find(p=>p.key===k);
/* each place's people by caste (shares, castes 1-6: Tenders, Makers, Drovers, Line warriors, Interpreters, Bulwarks), from
   its records (settlements/<town>/src/80-<p>-records.js: checkTown holds them equal); a place with no records of its own
   takes Gila's, the village's. Their bodies set the place's food need (needs.diet_energy.body lz1-lz6: the owner,
   2026-12-04, "by caste size"; mass by height cubed, need by mass to the 0.75) */
T.casteShares={village:[.25,.22,.25,.15,.03,.10],basilisk:[.25,.25,.20,.15,.05,.10],iguana:[.22,.15,.40,.10,.03,.10],
 skink:[.22,.26,.26,.14,.02,.10],tuatara:[.22,.20,.28,.17,.03,.10],komodo:[.25,.22,.25,.15,.03,.10]};
T.bodiesOf=(key,n,castes)=>{const sh=castes?castes.map(c=>c.share):(T.casteShares[key]||T.casteShares.village),o={};
 sh.forEach((x,i)=>{if(x>0)o['lz'+(i+1)]=Math.round(n*x);});return o;};
/* a town's own records (settlements/<town>/src/80-<p>-records.js) held to the tune: its people by caste are the place's people,
   the caste shares sum to one, and every good the tune says it makes has works in the records making exactly that much */
T.checkTown=function(R){const out={ok:true,problems:[]},bad=m=>{out.ok=false;out.problems.push(m);},P=R&&T.byKey(R.key);
 if(!P){bad('no place '+(R&&R.key)+' in LZ_TUNE');return out;}
 const n=R.castes.reduce((a,c)=>a+c.people,0),sh=R.castes.reduce((a,c)=>a+c.share,0);
 if(n!==P.people)bad(R.key+': '+n+' by caste, the tune '+P.people);if(Math.abs(sh-1)>1e-9)bad(R.key+': caste shares sum to '+sh);
 Object.keys(P.make||{}).forEach(g=>{const w=R.works.filter(x=>x.good===g).reduce((a,x)=>a+x.yearT*1000,0);if(Math.abs(w-P.make[g])>1)bad(R.key+' '+g+': works make '+w+' kg, the tune '+P.make[g]);});
 R.works.forEach(x=>{if(!(P.make||{})[x.good])bad(R.key+' '+x.good+': works the tune does not know');});
 const want=T.casteShares[R.key]||T.casteShares.village;R.castes.forEach(c=>{if(Math.abs(c.share-want[c.caste-1])>1e-9)bad(R.key+' caste '+c.caste+': share '+c.share+', the tune '+want[c.caste-1]);});
 return out;};
/* THE COIL (section 3, endorsed by the owner): two loops meeting at the capital. Every load rides its season's way round
   (outward in wet1 and dry1, inward in wet2 and dry2: GL_REC's seasons) and never goes straight; a load for the other loop
   rides in to the capital first, then out round the other loop */
T.coil={hub:'basilisk',loops:{
 west:['basilisk','iguana','warrens-w1','skink','warrens-w2','gila','reliquary-west','tubes','warrens-w3','warrens-w4'],
 east:['basilisk','warrens-e4','reliquary-east','tuatara','warrens-e2','warrens-e3','komodo','warrens-e1']},seasons:['wet1','wet2','dry1','dry2'],
 dir:{wet1:'outward',wet2:'inward',dry1:'outward',dry2:'inward'}};
/* THE ALLOTMENT (core/region/51-region-allot.js): the Interpreters, "one mind remembering what all the others will do", plan
   at each quarter-day. A place keeps `reserve` days of what it uses; what it holds over that and its season's need is the
   plan's to move; a place under it is sent to, the heaviest need first. A place whose need weighs less is told to send
   from below its reserve (down to `deep` of its stock) when a heavier one would still go short: no profit, no keep */
T.allot={every:91.25,reserve:72,horizon:91.25,deep:.5,kmDay:20,hold:.5,
 weight:{basilisk:3,iguana:2,skink:2,gila:2,tuatara:2,komodo:2,tubes:2,
  'warrens-e1':1,'warrens-e2':1,'warrens-e3':1,'warrens-e4':1,'warrens-w1':1,'warrens-w2':1,'warrens-w3':1,'warrens-w4':1},
 goods:['grain','produce','fish','meat_hide','salt','evaporites','copper','tin','bronze','bone'],
 sinks:{relics:true},
 /* Z2: the gifts that go round the Coil, bronze outward and bone inward, each held a while at every stop (the Kula ring as a
    model); a place that holds bronze owes bone the next coil (the memory debt, kept across lives) */
 gifts:[{id:'gift.bell.1',kind:'bronze',holder:'basilisk',dir:'outward'},{id:'gift.bell.2',kind:'bronze',holder:'gila',dir:'outward'},
  {id:'gift.crest.1',kind:'bone',holder:'tubes',dir:'inward'},{id:'gift.crest.2',kind:'bone',holder:'komodo',dir:'inward'}]};
/* GILA FROM ITS RECORDS: the village's GL_REC (people by caste; each work's good and year; each good's year of need), as a
   place. Works that make the same good add up; bronze is what the smiths rework, so it is not eaten */
T.fromGila=function(R){if(!R)return null;const people=R.castes.reduce((n,c)=>n+c.people,0),make={},eat={};
 R.works.forEach(w=>{if(w.good==='bronze_ware')return;make[w.good]=(make[w.good]||0)+w.yearT*1000;});
 Object.keys(R.goods).forEach(g=>{if(g==='bronze')return;const need=R.seasons.reduce((n,s)=>n+(R.goods[g].need[s]||0),0)*1000;if(need)eat[g]=need/people;});
 return{people,make,eat};};
const gilaRec=()=>typeof GL_REC!=='undefined'?GL_REC:(typeof require==='function'?(()=>{try{return require('../../../settlements/gila/src/88-gl-records.js');}catch(e){return null;}})():null);
/* Planned discrete Lizardman settlements (docs/west-rift-godot/01-LIZARDMAN-SETTLEMENTS-GODOT.md, west_rift_sites.json &
   LIZARDMEN-CENSUS.md §4): carved cleanly from warrens-w2/w3/e1/e3 without double-counting when o.plannedSites === true,
   alongside The Tubes' 6,500-pop subterranean tube_rift_08 cavern-city upgrade. */
T.plannedPlaces=[
 {id:'lz.caiman',key:'lz.caiman',name:'Caiman, the western sea-head bastion and Third Reliquary (mg_caiman_reliquary on LEY-5)',
  px:506,py:1431,people:450,carveFrom:'warrens-w3',diet:'warren',
  make:{grain:105000,produce:40000,fish:24000,meat_hide:20000,relics:600},smiths:true,raider:true,sink:'reliquary-west',
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.1 & west_rift_sites.json: Western Terminal Sea head bastion beside mg_caiman_reliquary (LEY-5 amber; senses Chimes Station-6 surges)'},
 {id:'lz.draco',key:'lz.draco',name:'Draco, the south-shore Western Sea muster warren below Draco-Wall Bench',
  px:584,py:1523,people:400,carveFrom:'warrens-w3',diet:'warren',
  make:{grain:96000,produce:35000,fish:20000,meat_hide:18000},smiths:true,raider:true,
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.1 & SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md: South-shore Western Sea muster warren probing Draco-Wall Bench toes below Warden High-Eave'},
 {id:'lz.narrows-ne',key:'lz.narrows-ne',name:'Narrows NE Slip, the north-east paddled lz-barge ferry landing',
  px:645,py:1518,people:160,carveFrom:'warrens-w2',diet:'warren',
  make:{grain:42000,produce:14000,fish:18000,meat_hide:7000},smiths:true,
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.1 & LIZARDMEN-CENSUS.md §4d: NE paddled lz-barge (class: vessel) ferry slip for the 66 km Western Sea crossing'},
 {id:'lz.narrows-sw',key:'lz.narrows-sw',name:'Narrows SW Slip, the south-west paddled lz-barge ferry landing and sea-weir',
  px:615,py:1536,people:160,carveFrom:'warrens-w3',diet:'warren',
  make:{grain:38000,produce:14000,fish:28000,meat_hide:7000},smiths:true,
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.1 & LIZARDMEN-CENSUS.md §4d: SW paddled lz-barge ferry landing linking Gila/Skink to The Tubes'},
 {id:'lz.cataract-foot',key:'lz.cataract-foot',name:'Cataract-Foot, the drift-timber booms and giant river-weirs below Nahr ash-Shalalat',
  px:864,py:1594,people:520,carveFrom:'warrens-e3',diet:'warren',
  make:{grain:140000,produce:44000,fish:48000,meat_hide:22000},smiths:true,
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.2 & LIZARDMEN-CENSUS.md §4a (agreed 2026-11-17): drift-timber catch booms below Xanadu\'s 1,180 m3/s cataract'},
 {id:'lz.garth-placer',key:'lz.garth-placer',name:'Garth-Placer, the Garth Warra south-shore delta and cassiterite tin reserve',
  px:791,py:1603,people:450,carveFrom:'warrens-e1',diet:'warren',
  make:{grain:135000,produce:38000,fish:22000,meat_hide:18000,tin:1200},smiths:true,
  why:'01-LIZARDMAN-SETTLEMENTS-GODOT.md §2.2 & LIZARDMEN-CENSUS.md §4a: largest south-shore river (r066, 63.8 m3/s) & high-grade tin placer'}];

T.valley=function(o){o=o||{};const K=o.scale==null?10:o.scale,KB=o.bulk==null?200:o.bulk,days=o.days==null?120:o.days;
 const planned=!!o.plannedSites;
 const rate=(perYr,crew,k)=>perYr/(Math.max(1,Math.round(crew/k))*k*yr*12);
 const G=T.fromGila(gilaRec());
 let placesList=T.places;
 if(planned){
  const carvePop={},carveMake={};
  T.plannedPlaces.forEach(pp=>{
   carvePop[pp.carveFrom]=(carvePop[pp.carveFrom]||0)+pp.people;
   const cm=carveMake[pp.carveFrom]=(carveMake[pp.carveFrom]||{});
   ['grain','produce','meat_hide'].forEach(g=>{cm[g]=(cm[g]||0)+Math.round((pp.make[g]||0)*0.85);});
  });
  placesList=T.places.map(P=>{
   if(P.key==='tubes'){
    return Object.assign({},P,{
     people:6500,
     name:'The Tubes, the 6,500-pop subterranean tube_rift_08 cavern city and ruined Station 8',
     make:{produce:780000,fish:260000,meat_hide:130000,relics:6000}
    });
   }
   if(P.key==='iguana'){
    return Object.assign({},P,{make:Object.assign({},P.make,{grain:4250000})});
   }
   if(P.key==='warrens-e2'){
    return Object.assign({},P,{make:Object.assign({},P.make,{copper:16000})});
   }
   if(P.key==='warrens-w1'){
    return Object.assign({},P,{make:Object.assign({},P.make,{grain:1750000})});
   }
   if(carvePop[P.key]){
    const nm=Object.assign({},P.make);
    Object.keys(carveMake[P.key]||{}).forEach(g=>{if(nm[g]!=null)nm[g]=Math.max(20000,nm[g]-carveMake[P.key][g]);});
    return Object.assign({},P,{people:Math.max(200,P.people-carvePop[P.key]),make:nm});
   }
   return P;
  }).concat(T.plannedPlaces);
 }
 const S=placesList.map(P=>{const k=P.bulk?KB:K,p=T.px(P.px,P.py),works=[];let n=P.people,diet,make;
  if(P.gila){if(!G)throw new Error('LZ_TUNE: Gila\'s records (settlements/gila/src/88-gl-records.js) are not loaded');n=G.people;make=G.make;diet=Object.assign({},G.eat);}
  else{make=P.make||{};diet=Object.assign({},typeof P.diet==='string'?T.diet[P.diet]:(P.diet||{}));
   Object.keys(P.extra||{}).forEach(g=>{diet[g]=(diet[g]||0)+P.extra[g];});}
  const eats={};Object.keys(diet).forEach(g=>{eats[g]=diet[g]*D;});
  /* the store (a load lands in a settlement's first work), then a work for each good it makes, then the smiths and the hall */
  works.push({id:P.key+'.store',kind:P.store?'reliquary':'stores',name:P.store?'the antechamber':'the halls\' stores',crew:P.store?0:Math.min(40,Math.round(n*.01)),out:[],rate:0});
  Object.keys(make).sort().forEach(g=>{const crew=Math.max(k,Math.round(n*(P.bulk?.04:.06)));
   works.push({id:P.key+'.'+g,kind:g,name:P.key+'\'s '+g,crew,out:[g],rate:rate(make[g],crew,k)});});
  if(P.smiths){const need=(diet.bronze_ware||0)*n,crew=Math.max(k,Math.round(need/1000*6));   /* a smith reworks about 170 kg a year */
   works.push({id:P.key+'.smiths',kind:'smithy',name:'the smiths',crew,batch:T.chain.rework,cap:Math.ceil(need*60/yr)});}   /* they rework to sixty days of ware ahead, no more: the rest of the bronze is the plan's */
  if(P.cast)works.push({id:P.key+'.hall',kind:'bronze-hall',name:'the bronze and stone hall',crew:Math.max(90,k),batch:T.chain.cast});
  if(P.raider)works.push({id:P.key+'.plunder',kind:'warehouse',name:'the plunder warehouse (the steel of the Vale, kept and never used) and the yard of the bone hall',crew:Math.min(10,k),out:[],rate:0});
  const start={};Object.keys(diet).forEach(g=>{start[g]=Math.ceil(n*diet[g]*D*days);});
  if((make.salt||0)>n*20)start.salt=(start.salt||0)+Math.round(make.salt*45/yr);
  if(P.smiths)start.bronze=Math.ceil((diet.bronze_ware||0)*n*D*days);
  if(P.cast){start.copper=9*1400*days/30;start.tin=1400*days/30;}
  /* what the planners know it makes and uses in a year (the Allotment's plan): its works' make, its people's diet, its smiths'
     bronze; the hall's casting is set below from everyone's bronze */
  const plan={make:Object.assign({},make),use:{}};Object.keys(diet).forEach(g=>{plan.use[g]=diet[g]*n;});
  if(P.smiths)plan.use.bronze=(diet.bronze_ware||0)*n;
  return{id:P.key,name:P.name,pin:P.id,faction:T.faction.id,people:n,bodies:n>0?T.bodiesOf(P.key,n,P.gila?gilaRec().castes:null):undefined,x:p.x,z:p.z,scale:k,eats,keepDays:30,start,works,plan,sink:P.sink,cast:!!P.cast};});
  const bronze=S.reduce((m,s)=>m+(s.plan.use.bronze||0),0);
  S.filter(s=>s.cast).forEach(s=>{s.plan.make.bronze=bronze;s.plan.use.copper=bronze*.9;s.plan.use.tin=bronze*.1;delete s.cast;});
 const V={seed:20261117,scale:K,start:0,goods:T.goods,factions:[T.faction],relations:[],settlements:S,roads:[],transfers:[]};
 if(o.allot!==false&&o.allot!=null){
  const coilUse=planned?{
   hub:T.coil.hub,
   loops:{
    west:['basilisk','iguana','warrens-w1','skink','warrens-w2','gila','reliquary-west','lz.narrows-ne','lz.caiman','lz.draco','lz.narrows-sw','tubes','warrens-w3','warrens-w4'],
    east:['basilisk','warrens-e4','reliquary-east','tuatara','warrens-e2','lz.cataract-foot','warrens-e3','komodo','lz.garth-placer','warrens-e1']
   },
   seasons:T.coil.seasons.slice(),
   dir:Object.assign({},T.coil.dir)
  }:T.coil;
  const weightUse=Object.assign({},T.allot.weight);
  if(planned)T.plannedPlaces.forEach(pp=>{weightUse[pp.key]=1;});
  V.allot=Object.assign({coil:coilUse},T.allot,{weight:weightUse},o.allot===true?{}:o.allot);
 }
 if(o.raids)V.raids=T.raidSpec(o.raids===true?{}:o.raids);
 return V;};
/* Z4, THE RAIDS (core/camp/PLAN.md section 6.1; core/region/52-region-raid.js). The lore: "raids reach as far as the Vale, for
   livestock, tools and valuables" (LORE 6.20); Tuatara and Komodo are the raiding towns (PROPOSAL-LIZARDMEN section 1). A war
   band of the Line warriors and the Bulwarks (castes 4 and 6, 2.4 and 3.8 m tall: `arms` 3, each the match of three men), on
   foot. The targets and their numbers are XAN_TUNE's (core/region/data/xan-tune.js): the Marches' three watch forts (150 each,
   their stores; walls 2.5), the Marches' countryside (prov.p8: the Vale's southern villages, their harvest), the Golden Tears'
   armed camp on the Rift floor (exp.rift-gold: 120, a palisade). In the Lizardmen's run alone they are off-map records with
   those stocks; in the joint run (core/region/data/lz-join.js, Z5) they are the Sultanate's own settlements, raided in their
   own books. Each raid's take is capped (15 % of the movable stock, never the staples below fourteen days) and its dead (2 %
   of the people); the dead of both sides go home to the bone hall (bone and hide: LORE 6.20, "butchered like animals") */
T.raids={faction:'lizardmen',season:91.25,budget:2,kmDay:25,supplyDays:20,cooldown:120,fatigue:45,floorDays:14,
 want:['tools','arms','goldwork','goldore','grain'],dead:{bone:20,meat_hide:35},
 aid:{after:2,garrison:30,days:180},
 /* the punitive expeditions (core/camp/PLAN.md 6.3; the owner, 2026-11-17: "add punitive expeditions"): a polity raided four
    times in a year sends a force, once a year at most, from its Gold March fort town Strongwall (912,1640) against the raiding
    town that set it off. The Sultan's: 1,200 men (the ex-Izani legionaries and the hired Yuni riflemen of LORE 6.20: arms 1.6,
    a horse troop); the Golden Tears': their 150 escort. The raiding towns stand behind their garrison of Line warriors and
    Bulwarks at home (300 beyond the war band) and the spiral's maze (walls 1.3), and the war band if it is home. A won
    expedition takes back within the same caps and costs the town's war band morale (to 0.82 of it; 0.93 on a skirmish) and
    a season at home; the morale comes back 2 % a day. The dead of both sides go to the town's bone hall. `wait` (days) would
    hold it at its muster until the war band is out; it is 0, since a raid two days from home is back before an army that marches
    13 days from Strongwall arrives */
 punitive:{after:4,window:365,cooldown:365,wait:0,moraleFloor:.7,moraleBack:.02,want:['tools','arms','goldwork','goldore','grain','bronze_ware'],
  forces:{xanadu:{from:'sxan7r1sln',px:912,py:1640,warriors:1200,arms:1.6,mounts:1.1,morale:1,kmDay:20},
   tears:{from:'tears.strongwall',px:912,py:1640,warriors:150,arms:1.6,mounts:1,morale:1.1,kmDay:20}},
  home:{tuatara:{militia:.05,garrison:300,walls:1.3},komodo:{militia:.05,garrison:300,walls:1.3}}},
 /* the owner, 2026-11-17: "soup up the lizardmen's power just a tad": the war bands a little bigger (150 to 170, 120 to 140), better
    armed (3 to 3.4: their bronze ge and ji, lamellar) and fiercer (1.1 to 1.2). A fort still holds, but no longer every time:
    a strong roll now and then makes it a skirmish */
 parties:[{id:'tuatara.warband',from:'tuatara',warriors:170,arms:3.4,mounts:1,morale:1.2,store:'tuatara.plunder'},
  {id:'komodo.warband',from:'komodo',warriors:140,arms:3.4,mounts:1,morale:1.2,store:'komodo.plunder'}],
 /* the livestock and what goes home (2026-12-07, settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.5; LORE 6.20: they raid for
    livestock, tools and valuables): a raid drives off up to a fifth of a target's herd (core/camp raidDrive; each target's
    `herd` below), and carries home only what its warriors' backs (25 kg each) and the driven yaks', horses' and mules' packs
    hold, the valuables first and the grain last (raidCarry); the rest of the take stays. The Violet Storm (LORE 6.5: it
    rides out only to chase a raid) answers a raid on the Sultan's or the Tears' ground from the House of the Tempest
    (886,1619): the mirror line carries the alarm (200 km an hour), sixty riders mount in two hours and ride with remounts at
    80 km a day for at most four days, to cut the column off on its road home; the column leaves six hours after the assault
    and walks home at its slowest driven kind's pace (sheep and goats 15 km a day, yaks 18: core/camp raidPace), its war
    band's 25 when it drives nothing. The chase is recorded (whether it catches the column before it is home), the raid's
    outcome unchanged: a raid on the Tears' camp, whose road home runs past the Tempest, is caught; one on the Marches'
    villages, 30 km from Tuatara and 200 from the Tempest, gets home first */
 drive:.2,carry:{back:25,order:['goldwork','goldore','arms','tools','grain'],unitKg:{arms:2.5},
  /* what a back frame and a pack saddle's bed take of a good where that is less than the carrier's strength: the cargo props'
     own (godot/krator/raid_party.gd's beds, KratorItemCatalog.cargo_bed_kg; godot/tests/raid_party_test.gd checks them) */
  bedKg:{back:{goldwork:15},pack:{tools:75,arms:55,goldwork:30}}},
 lingerH:6,
 chase:{order:'violet_storm',house:'xan.tempest',px:886,py:1619,factions:['xanadu','tears'],riders:60,reachKm:240,alarmKmH:200,musterH:2,kmDay:80,days:4},
 targets:[
  {id:'march.w',name:'The west watch fort',faction:'xanadu',px:818,py:1531,people:150,garrison:120,militia:.2,walls:2.5,state:'kept',stock:{grain:10800,tools:40,arms:20},herd:{horse:12,yak:20,goat:40}},
  {id:'march.s',name:'The south watch fort',faction:'xanadu',px:843,py:1546,people:150,garrison:120,militia:.2,walls:2.5,state:'kept',stock:{grain:10800,tools:40,arms:20},herd:{horse:12,yak:20,goat:40}},
  {id:'march.e',name:'The beacon fort over the Rift',faction:'xanadu',px:853,py:1540,people:150,garrison:120,militia:.2,walls:2.5,state:'kept',stock:{grain:10800,tools:40,arms:20},herd:{horse:12,yak:20,goat:40}},
  {id:'prov.p8',name:'The Marches\' villages (the Vale\'s southern countryside)',faction:'xanadu',px:825,py:1541,people:3600,garrison:0,militia:.06,walls:1,stock:{grain:420000,tools:540},herd:{yak:900,sheep:2400,goat:1600,horse:120}},
  {id:'exp.rift-gold',name:'The Golden Tears\' armed prospecting camp',faction:'tears',px:850,py:1628,people:120,garrison:30,militia:.3,walls:1.6,stock:{grain:12000,tools:60,arms:40,goldore:900},herd:{mule:30,horse:20}}]};
/* the spec the valley host takes: o.offMap (true unless the targets are settlements of the same valley), o.caps (false: the
   negative), any field of T.raids to override */
T.raidSpec=function(o){o=o||{};const R=JSON.parse(JSON.stringify(T.raids));Object.keys(o).forEach(k=>{if(k!=='offMap')R[k]=o[k];});
 if(R.chase&&R.chase.px!=null){const p=T.px(R.chase.px,R.chase.py);R.chase.from={x:p.x,z:p.z};delete R.chase.px;delete R.chase.py;}
 if(R.punitive&&R.punitive.forces)Object.keys(R.punitive.forces).forEach(f=>{const F=R.punitive.forces[f],p=T.px(F.px,F.py);F.x=p.x;F.z=p.z;delete F.px;delete F.py;});
 R.targets=R.targets.map(t=>{const p=T.px(t.px,t.py),q=Object.assign({},t,{x:p.x,z:p.z});delete q.px;delete q.py;if(o.offMap===false){delete q.stock;delete q.people;}return q;});
 return R;};
if(typeof module!=='undefined'&&module.exports)module.exports=T;
return T;})();
