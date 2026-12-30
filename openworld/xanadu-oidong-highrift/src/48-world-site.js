// ================================================================= XANADU, OIDONG AND THE HIGH RIFT — the sites' spec
// [G data] openworld/PLAN-SITES.md, the second region (the owner, 2026-11-10). Three sites of the scale model (openworld/
// SITES.json): Erehwon and Qiblai, the Sultanate's cities in the Vale of Xanadu, and Longsong, the History Monks'
// monastery in the Oidong Valley. Their towns stay their own pages' (settlements/xanadu's Erehwon, settlements/longsong;
// Qiblai has none yet); each site plans its countryside on the world's ground with core/hamlet's `xanadu` row (the Xanadu
// kit's buildings): farming villages ringed round the town, a ranching village farther out, a road from each village's
// lane end to its town, and roads between the towns. KSITES (core/world/48s-world-sites.js) plans it;
// core/world/bake_sites.py bakes it to plan/sites.json.
//   hamlets   {id, focus, near: [dx, dz] from the site | px: [x, y] on the 5.1 canvas | bearing (degrees from north,
//             clockwise) and km, look (m, the search round that spot), pop (the village's ceiling), name}; or a village its
//             own page laid, put here as it is: {id, name, laid, px, shift, turn} (core/world 48s laidVillage)
//   links     the roads between the towns: [site a, site b, {hw, r (where the town's own streets take over)}]
// Longsong's three villages stand where its page lays them (settlements/longsong/src/40h-ls-hamlets.js: east and west
// farmers and the herders, in its frame round the monastery).
/* Salphar's row (settlements/thalaba/PLAN.md section 4, the owner 2026-11-16: "its own small sulfur node", 30 t a year, a steady
   works): the diggers' hamlet on the town's deposit at the cataract's foot, the Xanadu row with a `sulfur` focus of its own:
   the adits into the beds, the calcaroni (sulfur kilns: the ore banked under earth and burnt so the sulfur melts out and runs
   to the foot) and the sorting shed. Its people are mostly the shift crews (the town's diggers), so 80 % at work. The kit has
   no calcarone (Thalaba's own pieces are in settlements/thalaba/src): a pending box here, drawn as a stand-in. The row lives
   here, as Oidong's vein camp's does, so core/hamlet (56 pages) is not touched */
KHAMLET.CULTURES['xanadu-sulfur']=Object.assign({},KHAMLET.CULTURES.xanadu,{workShare:0.8,household:4.5,
 services:{religious:0,civic:1,general:1,food:2,warehouse:1},
 houses:{poor:[['xa_poor_b',3,2],['xa_poor_a',2,2]],middling:[['xa_mid_c',4,1]],head:[['xa_rich_c',1,1]],middlingShare:0.15},
 works:Object.assign({},KHAMLET.CULTURES.xanadu.works,{sulfur:[{key:'xa_adit',jobs:8,share:0.45},{key:'tb_calcarone',jobs:6,share:0.4},{key:'xa_workshop',jobs:8,share:0.15}]}),
 focusJobs:Object.assign({},KHAMLET.CULTURES.xanadu.focusJobs,{sulfur:70}),reach:Object.assign({},KHAMLET.CULTURES.xanadu.reach,{sulfur:380}),
 pending:Object.assign({},KHAMLET.CULTURES.xanadu.pending,{tb_calcarone:{w:12,d:12,h:4,what:'a calcarone: a sulfur kiln, the ore banked under earth and burnt so the sulfur melts out to its foot'}})});
if(typeof KTAGS!=='undefined')KTAGS.VOCAB.cultureAlias['xanadu-sulfur']={culture:'xanadu'};
/* the lake's fishers' row (settlements/kirstabal/PLAN.md K4 and K6; its page's KS_RING.fishingRow): the Xanadu row with the fishing
   works it lacks, the dugouts' boat sheds and the fish racks with their smokehouse: a pending box under a key no kit defines
   (xh_fish_racks), drawn as a stand-in. Not kits/xanadu 87k's xa_fish_racks: that piece is opt-in and not in XAK, while
   core/world/bake_sites.py reads every kits/xanadu/src file, so the bake gave it a size the page did not and the baked plan
   and the page's differed. Here, as Salphar's row is, so core/hamlet is not touched */
KHAMLET.CULTURES['xanadu-fishing']=Object.assign({},KHAMLET.CULTURES.xanadu,{
 works:Object.assign({},KHAMLET.CULTURES.xanadu.works,{fishing:[{key:'xa_boatshed',jobs:8,share:0.55},{key:'xh_fish_racks',jobs:4,share:0.45}]}),
 focusJobs:Object.assign({},KHAMLET.CULTURES.xanadu.focusJobs,{fishing:90}),reach:Object.assign({},KHAMLET.CULTURES.xanadu.reach,{fishing:260}),
 pending:Object.assign({},KHAMLET.CULTURES.xanadu.pending,{xh_fish_racks:{w:16,d:11,h:3.6,what:'fish racks and a smokehouse'}})});
if(typeof KTAGS!=='undefined')KTAGS.VOCAB.cultureAlias['xanadu-fishing']={culture:'xanadu'};
/* the Xanadu row by name (core/hamlet/20's KHAMLET.xanaduRow since Stage 8 B8, D11: the shared row with the orchard and tea foci
   and a wayside shrine in each village), as Gihon's page lays its ring and the Alph's hamlets (settlements/gihon/src/42-gh-ring.js).
   88d, 88f and 88g are in the kit's src since Stage 8 B9; a works key the bake's kit dims lack is still a pending box */
if(!KHAMLET.xanaduRow)throw new Error('the region\'s sites: core/hamlet/20-hamlet-cultures.js (KHAMLET.xanaduRow) is not loaded');
KHAMLET.CULTURES['xanadu-row']=KHAMLET.xanaduRow({});
if(typeof KTAGS!=='undefined')KTAGS.VOCAB.cultureAlias['xanadu-row']={culture:'xanadu'};
// bridges (core/world/42b-world-bridges.js; 2026-11-16, for Thalaba's Briḍj): every road and link this region lays is bridged
// where it crosses a named river, in the Xanadu kit's stone, so the roads are laid over the rivers and the rivers run on under them
/* the Qiblai temple estates' row (settlements/qiblai, Q7f): the Xanadu row with the Orders' foci. The estate's shrine is its
   temple, the Order's steward keeps the Farmers' Guild hall; the dairy keeps the water buffalo (pens and the dairy), the
   apiary rows of log and clay hives on stands (the kit has none: a pending box, drawn as a stand-in) */
KHAMLET.CULTURES['qiblai-estate']=Object.assign({},KHAMLET.CULTURES.xanadu,{workShare:0.55,
 services:{religious:1,civic:1,general:1,food:2,warehouse:2},
 works:Object.assign({},KHAMLET.CULTURES.xanadu.works,{
  dairy:[{key:'xa_farmhouse',jobs:8,share:0.35},{key:'xa_pens',jobs:3,share:0.25},{key:'xa_dairy',jobs:4,share:0.4}],
  apiary:[{key:'xa_farmhouse',jobs:8,share:0.35},{key:'xa_apiary',jobs:3,share:0.65}]}),
 focusJobs:Object.assign({},KHAMLET.CULTURES.xanadu.focusJobs,{farming:150,dairy:80,apiary:50}),   /* the estates' wet-rice and two crops a year: more hands than a valley village */
 reach:Object.assign({},KHAMLET.CULTURES.xanadu.reach,{dairy:480,apiary:520}),
 pending:Object.assign({},KHAMLET.CULTURES.xanadu.pending,{xa_apiary:{w:12,d:8,h:1.6,what:'an apiary: rows of log and clay hives on stands under a lean-to'}})});
if(typeof KTAGS!=='undefined')KTAGS.VOCAB.cultureAlias['qiblai-estate']={culture:'xanadu'};
var QIBLAI_ESTATES=(function(){
 /* the owner, 2026-11-16 ("Grow the estates"): the ring out to the site's 30 km, about 30,000 people, so the estates feed the
    city (kits/qiblai/PLAN.md section 8). Each Order holds the 45-degree sector round its spoke: seven rings of villages, one
    near the city to four at the edge, sixteen a sector, 128 in all; the rice farms inside, the buffalo dairies and the hives
    toward the forest's edge. farm-1 keeps the old first village's spot (north, 7 km), where the world's checks stand */
 const ORD=['the Flashing Eye','the History Monks','the Beacon','Viridian Thought','the Turquoise monastery','the Azure Dream','the Violet Storm','the White Lily'],
  COL=['Crimson','Saffron','Gold','Green','Turquoise','Blue','Violet','White'],
  RINGS=[[7,['farming']],[10.5,['farming']],[14,['farming','farming']],[17.5,['farming','farming']],[21,['farming','dairy','farming']],
   [24.5,['dairy','farming','apiary']],[27.5,['apiary','farming','apiary','dairy']]],
  /* a village moved off its ring where its road would not lie on the land (the highways check: white-farming-9's lane
     stood 0.8 m off the ground at 24.5 km, 2026-11-16; blue-farming-1's road stood 0.61 m off where it joins its neighbour's
     at 7 km, -538253,59174, 2026-12-01) */
  NUDGE={'white-farming-9':{km:23.5},'blue-farming-1':{km:7.5}},
  POP={farming:300,dairy:240,apiary:180},WHAT={farming:'rice farm',dairy:'dairy',apiary:'hives'},out=[];
 for(let i=0;i<8;i++){const n={};RINGS.forEach((R,k)=>{const c=R[1].length;R[1].forEach((f,j)=>{n[f]=(n[f]||0)+1;
  const off=c===1?(k%2?10:0):((j+.5)/c-.5)*38,id=i===0&&k===0?'farm-1':COL[i].toLowerCase()+'-'+f+'-'+n[f];
  out.push(Object.assign({id,focus:f,bearing:i*45+off,km:R[0],look:k>=5?5000:3000,pop:POP[f],name:'the '+COL[i]+' estates, '+WHAT[f]+' '+n[f]+' ('+ORD[i]+')'},NUDGE[id]));});});}
 return out;})();
var SITE_SPEC={region:'xanadu-oidong-highrift',world:1191569,bridges:{culture:'xanadu'},
 sites:{
  s57bkv9741:{culture:'xanadu',road:{r:1500,hw:3,join:true},hamlets:[
   /* the caldera lake is north of the town (edit 5.1-512): the farms along the south shore east and west and up the
      slopes toward the volcanoes, the ranch on the uplands between them */
   {id:'farm-1',focus:'farming',bearing:90,km:7,pop:300},{id:'farm-2',focus:'farming',bearing:110,km:9,pop:300},   /* farm-1 at 70 degrees, 8 km stood in the lake once the cut smoothed its shore (relief P8, 2026-11-16) */
   {id:'farm-3',focus:'farming',bearing:165,km:7,pop:300},{id:'farm-4',focus:'farming',bearing:215,km:7.5,pop:300},
   {id:'farm-5',focus:'farming',bearing:265,km:8.5,pop:300},{id:'ranch-1',focus:'ranch',bearing:190,km:14,pop:200}]},
  /* Qiblai's temple estates (settlements/qiblai/PLAN.md Q7f, kits/qiblai/PLAN.md section 8; 2026-11-16): the ring re-planned as the
     great Orders' estates, three along each monastery's spoke (bearing i*45, the city's QSPOKE order: crimson, saffron,
     gold, green, turquoise, blue, violet, white): the rice and grain farms nearest, the buffalo dairies next, the apiaries
     farthest, at the forest's edge (the sacraments are milk and honey). Each owes its Order; farm-1 keeps its old spot
     (north, 7 km), where the world's checks stand */
  skm4jjo2vl:{culture:'qiblai-estate',road:{r:1500,hw:3,join:true},hamlets:QIBLAI_ESTATES},
  /* Lāitwāl, the Light Wall (settlements/lightwall/PLAN.md, step L5; its own page is the town, the wall and the bench): the
     north boundary fault's wall straight behind it, the great lake at its feet, so its villages stand east and west along
     the shore's bench terraces, the herders on the bench's western end. Its roads join a ring of 1300 m, not 900 (the owner,
     2026-12-01: "Widen the ring where Lāitwāl's roads join it"): at 900 m every road from the east met the ring on the bench's
     edge at 1611 m and climbed the last 85 m in a hairpin whose legs, 10 m apart and 40 m apart in height, clashed (the
     highways check, 17.6 m off the ground at -324888,168142) */
  slaitwal0001:{culture:'xanadu',road:{r:1300,hw:3,join:true},hamlets:[
   {id:'farm-1',focus:'farming',bearing:85,km:6,look:2500,pop:260},{id:'farm-2',focus:'farming',bearing:275,km:6,look:2500,pop:260},
   {id:'farm-3',focus:'farming',bearing:110,km:11,look:2500,pop:220},{id:'ranch-1',focus:'ranch',bearing:255,km:12,look:3000,pop:180}]},
  sq80bzd7ep:{culture:'xanadu',road:{r:400,hw:2,join:true},hamlets:[
   {id:'east',name:'Shar, the east village',focus:'farming',near:[760,60],look:1200,pop:220},
   {id:'west',name:'Nub, the west village',focus:'farming',near:[-880,60],look:1200,pop:220},
   {id:'herders',name:"Dzo-ling, the herders' village",focus:'ranch',near:[480,650],look:1200,pop:160}]},
  /* Thalaba (the owner, 2026-11-16; settlements/thalaba/PLAN.md, the names agreed): the town on the spring line at the
     riser's foot is its own page's; its ring here is the plan's outworks. Briḍj, the bridge ward at the gorge's mouth
     (the road warden's watch, the expeditions' muster corrals: a ranch village), 10 km north where the expedition road
     crosses the Solṭ Siṭrīm; Salphar, the diggers' hamlet on the town's small sulfur deposit at the cataract's foot
     (Gāḍz-Phōl), 20 km north; two farm villages on the Bēnch east of the town */
  shvo49k0y2:{culture:'xanadu',road:{r:900,hw:2.5,join:true},hamlets:[
   {id:'bridj',name:'Bridj, the bridge ward',focus:'ranch',bearing:0,km:10,look:2500,pop:120},
   {id:'salphar',name:'Salphar, the diggers\' hamlet',culture:'xanadu-sulfur',focus:'sulfur',bearing:4,km:20,look:2500,pop:160},
   {id:'bench-1',name:'the near Bēnch farms',focus:'farming',bearing:95,km:11,pop:220},
   {id:'bench-2',name:'the far Bēnch farms',focus:'farming',bearing:100,km:22,pop:220}]},
  /* Kirstabal (settlements/kirstabal/PLAN.md, step K6; the owner, 2026-11-16): the barge port at the head of the Lower Xanadu Lake
     is its own page's (a target on Xanadu's page). Its ring stands at the tune's places (core/region/data/xan-tune.js T.ksRing,
     offsets from the pin in metres): Mil, Kanāl and Grēnz, the farming villages on the apron south of the town, and Bāiyar, the
     ranch beyond them; the lake's eight (T.lowerLake): seven fishing villages round the shore on the fishers' row and the Landing at
     the portage, the barges' stop at the lake's west end. A lake village's spot is the model's lake cell nearest the tune's
     place (2 km cells: the tune's places stand 2 to 3 km back from the water), so the search finds the shore. Each lake
     village is laid at the row's own size (about 240: its census fills the focus's jobs), under its ceiling of 500
     (KHAMLET.POP_MAX); the tune keeps their whole numbers (Phisharī 1,400 ...). Ōpal-Māuṭh is now the town Gihon (settlements/
     gihon, G1 2026-11-22: its own site below).
     THE LANDING (settlements/gihon G3; the owner, 2026-11-17: "a village of 2.5k, built along monumental stone piers on either
     side of the river mouth"; 2026-11-22: "Keep at the outlet") is laid by Gihon's page on core/city (src/47g-site-gihon-landing.js,
     settlements/gihon/bake_landing.js) and put here as it is (core/world 48s laidVillage): its two banks and their piers at the
     outlet's model cell (px 933.4,1598.2), turned 25 degrees and moved 274 m north-west onto the world's shore (re-fit 2026-11-23 on the 11-23 re-run's model, where
     the old fit, 27 degrees and 360 m, left the north pier's light over 0.8 m of water). The world's shore
     runs north-south there and the Landing's own frame meets the lake on the river's line, 22 degrees off: the turn and the shift
     are the fit that puts 409 of its lots on dry ground (six records dropped) and both piers out into the lake, each light over
     1.5 m of water or more (KNOWN_ISSUES.md: the world's
     Nahr ash-Shalālāt starts 2.8 km inland, so the river between the banks is dry ground here, and the barges' berths and the
     ferry, which want it, are left out). THE ALPH'S FIVE (T.alph; settlements/gihon PLAN.md section 7) at the tune's places on
     the Xanadu row by name: the lower three tithe to the Landing, the upper two to Theodiga, which is no site of this region, so
     all five are this site's, the lower two's roads joined to the lake's (the upper three's wait: below) */
  sl758m2396:{culture:'xanadu',road:{r:1500,hw:3,join:true},hamlets:[
   {id:'mil',name:'Mil (the mill)',focus:'farming',near:[-3000,3600],look:2000,pop:240},
   {id:'kanal',name:'Kanāl (the canal)',focus:'farming',near:[-5000,6000],look:2000,pop:240},
   {id:'grenz',name:'Grēnz (the grain)',focus:'farming',near:[-400,5200],look:2000,pop:240},
   {id:'baiyar',name:'Bāiyar (the byre)',focus:'ranch',near:[-7000,9000],look:2500,pop:145},
   {id:'sekrid',name:'Sekrid',culture:'xanadu-fishing',focus:'fishing',near:[-8000,-22000],look:4000,pop:500},
   {id:'phishari',name:'Phisharī',culture:'xanadu-fishing',focus:'fishing',near:[-30000,-24000],look:4000,pop:500},
   {id:'kako-bagh',name:'Kāko-Bāgh',culture:'xanadu-fishing',focus:'fishing',near:[-54000,-26000],look:4000,pop:500},
   {id:'rid',name:'Rīd',culture:'xanadu-fishing',focus:'fishing',near:[-80000,-20000],look:4000,pop:500},
   {id:'shel-hirw',name:'Shel-Hīru',culture:'xanadu-fishing',focus:'fishing',near:[-102000,-14000],look:4000,pop:500},
   {id:'landing',name:'The Landing',focus:'landing',laid:GH_LANDING_LAID,px:GH_LANDING_LAID.px,shift:[-206,-180],turn:-25},
   {id:'timbar',name:'Krimsan-Grōbh',culture:'xanadu-fishing',focus:'fishing',near:[-100000,10000],look:4000,pop:500},
   {id:'shahi-istabal',name:'Shāh-Isṭabal',culture:'xanadu-fishing',focus:'fishing',near:[-90000,16000],look:4000,pop:500},
   {id:'rais-teras',name:'Rāis-Teras',culture:'xanadu-fishing',focus:'fishing',near:[-44000,10000],look:4000,pop:500},
   {id:'kattal',name:'Katal',culture:'xanadu-fishing',focus:'fishing',near:[-20000,8000],look:4000,pop:500},
   {id:'alph.weyar',name:'Wēyar (the weir)',culture:'xanadu-row',focus:'farming',px:[936.5,1585.5],look:3000,pop:240},
   {id:'alph.medo',name:'Mēdō (the meadow)',culture:'xanadu-row',focus:'ranch',px:[929.5,1573.5],look:3000,pop:145},
   /* the upper three lay no road yet: the Alph's last 45 km on the world are a trench (its bed flat at -2,051 m from px
      916.5,1544.5 to the lake, 366 m under the lake's surface: the carve floors settlements/gihon PLAN.md section 1 queued
      for the scale model), and their roads out of it hairpin, the legs 30-60 m apart, so one leg's cut and fill lifts the
      ground under the next (up to 17 m off: the highways check). Their roads come with the trench's fix (KNOWN_ISSUES.md) */
   {id:'alph.gorj',name:'Gōrj-Phut (the gorge\'s foot)',culture:'xanadu-row',focus:'orchard',px:[919,1565],look:3000,pop:240,road:false},
   {id:'alph.hil-ti',name:'Hil-Tī (the hill tea)',culture:'xanadu-row',focus:'tea',px:[916,1552],look:3000,pop:240,road:false},
   {id:'alph.pheri',name:'Phērī (the ferry)',culture:'xanadu-row',focus:'farming',px:[911.5,1541],look:3000,pop:240,road:false}]},
  /* Gihon (settlements/gihon, G0-G3; the owner, 2026-11-17 and 2026-11-22): the Lower Lake's garrison town at the Opal River's
     mouth, its own page's (a target on Xanadu's page). The pin is the tune's place (T.gihon, 955.7,1607.9: a lake cell; the
     town's square stands about 1.5 km south-west of it), so the roads end 2.2 km out, at the town's edge. Its ring (the owner:
     "A ring of its own"; T.ghRing) at the tune's places on the Xanadu row by name, as the page lays it: Paḍī, Bārlī, Bīnz and
     Ōṭs, farming villages on the apron west and south of the town, and Bulak, the ranch east of the river */
  sgihon000001:{culture:'xanadu',road:{r:2200,hw:3,join:true},hamlets:[
   {id:'gh.ring.padi',name:'Padī (the paddies)',culture:'xanadu-row',focus:'farming',px:[952.6,1608.2],look:2000,pop:240},
   {id:'gh.ring.barli',name:'Bārlī (the barley)',culture:'xanadu-row',focus:'farming',px:[953.6,1609.3],look:2000,pop:240},
   {id:'gh.ring.binz',name:'Bīnz (the beans)',culture:'xanadu-row',focus:'farming',px:[955.4,1610.3],look:2000,pop:240},
   {id:'gh.ring.ots',name:'Ōts (the oats)',culture:'xanadu-row',focus:'farming',px:[950.4,1609.1],look:2000,pop:240},
   {id:'gh.ring.bulak',name:'Bulak (the bullocks)',culture:'xanadu-row',focus:'ranch',px:[958.2,1609.7],look:2500,pop:145}]},
  /* Strongbow's foot (PROPOSED by settlements/kirstabal K6, openworld/SITES.json sstrongbowft): the bottom of the lift on the Xanadu
     floor, where Kirstabal's page ends its Strongbow road. Strongbow's own session places its foot town; nothing is planned here
     but the road's end */
  sstrongbowft:{culture:'xanadu'}},
 /* the roads to a point (core/world 48s `ways`, 2026-11-16, the owner: "Grow the cut up the gorge"): Thalaba's expedition road
    goes on from Salphar up Godshearth's gorge, past the Spillway (the gorge's station 4, xanaduspill, px 845,1422), to the Rare
    Devisers' camp at the hot lake's outlet (px 839,1398: the owner, 2026-11-16, "Yes, the outlet"; settlements/devisers-camp);
    the guide keeps it in the gorge past the Spillway. It ends at the cut's edge until the region's recut takes the corridor */
 ways:[{id:'expedition',name:"the expedition road (to the Devisers' camp)",from:'shvo49k0y2',start:'salphar',to:{px:[839,1398]},guide:[[845,1422]],hw:2.5,via:4000}],
 /* the links: Erehwon-Qiblai, Qiblai-Longsong; Kirstabal to Strongbow's foot (over Keb Riwā's mouth, PLAN.md: 12-16 km), and
    Kirstabal along the lake to Qiblai (the owner, 2026-11-16: "road follows lake and gorge"; the barges carry the bulk) */
 links:[['s57bkv9741','skm4jjo2vl',{hw:4,r:2000}],['skm4jjo2vl','sq80bzd7ep',{hw:4,r:1500}],
  ['sl758m2396','sstrongbowft',{hw:3.5,r:1200}],['sl758m2396','skm4jjo2vl',{hw:3,r:1500}]]};
// THE PITCHED CAMPS (core/world 48w KWCAMPS lays them, 88s draws them; settlements/xanadu/WORKS-PLAN.md section 3, step W2):
// the Golden Tears' armed prospecting camp on the Rift floor (XAN_TUNE.tears.camp, exp.rift-gold: 120 people, worked in the
// rift season, year days 300-60). PROPOSED in the plan, the owner's word "a bit more militaristic" (2026-11-16): a fortified
// ring of the Xanadu silk's bell tents inside a thorn zariba and its ditch, one gate on the track up to the Gold March (toward
// Strongwall, px 912,1640), the captain's pavilion, the gold room (the supply tent nearest it, under guard), the smith's forge
// tent, the cook fires, the mule lines; the placer sluices down the wadi's bed (the strongest flow within 2.5 km: the Tyan Gill
// of the model, r773, is not one of the cut's named rivers), the prospect pits and the tailings. Struck out of season: the
// zariba's low ring and the pits stay. NOT ON THE GROUND YET: the camp's point (px 850,1628) is 60 km outside this region's cut
// (the High Rift polygon does not reach the Rift floor there), so openworld/SITES.json lists the site (stearscamp01) and the
// region's next recut (tools/scale-model/cut_site.py, the one that takes the Spillway's and the Devisers' squares and the gorge
// corridor already listed) gives it its square; until then the plan lists it as awaiting the recut (`uncut`). (2026-11-24: the
// cut's meta now holds stearscamp01 and core/world/bake_sites.py lays the ring there: 28 tents, 4 sluices.) Its ring is proven
// on synthetic ground by tests/test-world-camps.js. The Sultanate's parts are registered by src/48c-camps-xanadu.js: the people
// ('xan-tears': XAN_TUNE.tears.camp) and the window ('rift-season': XAN_TUNE.calendar). The camps are the plan's region-level
// list (SITE_SPEC.camps: core/world/bake_sites.py bakes them into plan/sites.json, format version 2).
var WORLD_CAMPS={world:1191569,camps:[
 {id:'stearscamp01/camp/tears',kind:'ring',name:'The Golden Tears\' armed prospecting camp',site:'stearscamp01',near:[0,0],look:3000,way:[62,12],
  culture:'xanadu',people:{provider:'xan-tears'},program:{trades:['smith'],supply:2,guard:4,mess:2,stable:2,latrine:1},hedge:{key:'zariba',v:0},
  marks:[{as:'goldRoom',role:'supply',near:'chief'}],
  works:[{rule:'bed',kind:'sluice',key:'xa_placer_sluice',n:4,look:2500,w:12,d:32,h:3},{rule:'scatter',kind:'pit',key:'pit',n:6,w:4,d:3,h:1.2},
   {rule:'beside',of:'sluice',kind:'heap',key:'tailings',n:3,off:12,w:9,d:7,h:1.6}],
  when:{window:'rift-season'},struck:{hedge:true,works:['pit']}}]};
if(typeof SITE_SPEC!=='undefined')SITE_SPEC.camps=WORLD_CAMPS.camps;
