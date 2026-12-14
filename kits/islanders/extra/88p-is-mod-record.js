/* ================================================================= ISLANDERS: modular houses, the record (PLAN-MODULAR-HOUSES.md, I0)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   The Ring Sea Islanders are one people in two traditions (LORE.md 6.17; README.md): the West builds the rumah (long houses
   on piles under horned saddle roofs: gonjong spikes, Batak gables leaning out, Toraja prows), Kautoa in the East builds
   after Sumba (a square room behind a veranda, a skirt of golden thatch, a tower of thatch out of it). ONE spec with a style
   axis (the owner's answer 1, 2026-12-14): a West and an East house share the frame, the slots and the rules.
     style    'west' | 'east' | 'mixed' (a West town with Kautoan houses in it: each house resolves to one of the two)
     wealth   'poor' | 'middle' | 'rich'
     setting  'inland' | 'shore' | 'water' (piles in the shallows: 1.8 m clear over the water, a walkway out)
     scrap    0..1 (corrugated iron, tin, tarps, tyres; high on the poor and in Hook, never on a rich roof)
     state    'new' | 'kept' | 'worn' | 'patched' | 'abandoned' (rare; a ruin watched by core/ruins on the page)
     trade    the under-house workplace (fisher, farmer, weaver, potter, carver, boatwright, trader)
     rank     1..3 (East: the tower's height and the tombs before the steps follow the clan's rank; answer 3)
   Frames: hut, longhut (both); West rumah, batak, tongkonan, gadang, hull (Hook: an old hull turned over as the roof,
   answer 4); East uma, twin, clan, hipped (the owner's isle-demo brief), compound. A West house grows by bays as daughters
   marry (answer 2): ISMOD.grow(H) adds a bay and a household as an edit, a delta by its style key.
   Glass on the rich only, one or two panes (answer 5); every other window a woven blind or a shutter; every door a leaf.
     ISMOD.house({wealth, style, seed, setting, scrap, state, trade, rank, frame, bays, id}) -> H
     ISMOD.validate(H); ISMOD.edit(H, d); ISMOD.grow(H); ISMOD.signature(H)
   Test: node kits/islanders/tests/test-is-mod.js. */
const ISMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;

 const WEALTHS=['poor','middle','rich'];
 const STYLES=['west','east','mixed'];
 const SETTINGS=['inland','shore','water'];
 const STATES=['new','kept','worn','patched','abandoned'];
 const TRADES=['fisher','farmer','weaver','potter','carver','boatwright','trader'];
 const T=.12;                 /* IS_T: the kit's wall and floor thickness */
 const BAY=2.6;               /* a West bay along the ridge */
 const WATER_CLEAR=1.8;       /* clear under a deck over the water */
 const DOOR_H_MIN=1.55,DOOR_W_MIN=.8;
 const FRAMES={
  west:{poor:[['hut',4],['longhut',3],['hull',0]],middle:[['rumah',5],['batak',3],['tongkonan',3]],rich:[['gadang',5],['tongkonan',3]]},
  east:{poor:[['hut',4],['longhut',3]],middle:[['uma',5],['twin',2],['clan',2],['hipped',3]],rich:[['compound',3],['clan',3],['twin',2]]}
 };
 const FRAME_STYLE={hut:'both',longhut:'both',rumah:'west',batak:'west',tongkonan:'west',gadang:'west',hull:'west',
  uma:'east',twin:'east',clan:'east',hipped:'east',compound:'east'};
 const FRAME_WEALTH={hut:['poor'],longhut:['poor'],hull:['poor'],rumah:['middle'],batak:['middle'],tongkonan:['middle','rich'],
  gadang:['rich'],uma:['middle'],twin:['middle','rich'],clan:['middle','rich'],hipped:['middle'],compound:['rich']};
 const GABLE_FRONT={batak:1,tongkonan:1};   /* West frames whose gable faces the front (the door in the gable) */

 const ALL=['poor','middle','rich'],MR=['middle','rich'],R=['rich'],PM=['poor','middle'];
 const PARTS={
  /* piles */
  pilesRough:  {slot:'piles',wealth:PM,tris:240,name:'rough poles and stumps'},
  pilesTarred: {slot:'piles',wealth:ALL,tris:320,name:'tarred piles on tie beams'},
  pilesCarved: {slot:'piles',wealth:MR,tris:520,name:'carved piles on stone footings'},
  pilesDrums:  {slot:'piles',wealth:['poor'],tris:200,scrap:true,name:'piles on oil drums and stumps'},
  /* under the house */
  underNone:   {slot:'under',wealth:ALL,tris:0,name:'swept ground'},
  pigPen:      {slot:'under',wealth:ALL,tris:90,name:'a pig under the floor'},
  firewood:    {slot:'under',wealth:PM,tris:60,name:'firewood stacked between the piles'},
  loomUnder:   {slot:'under',wealth:ALL,tris:120,trade:['weaver'],name:'a back-strap loom in the shade under the deck'},
  canoeRack:   {slot:'under',wealth:ALL,tris:160,trade:['fisher','boatwright'],name:'a canoe on trestles under the deck'},
  netRack:     {slot:'under',wealth:ALL,tris:110,trade:['fisher'],name:'nets drying on a rack'},
  potShelf:    {slot:'under',wealth:ALL,tris:110,trade:['potter'],name:'pots drying on a shelf, a pit kiln beside'},
  carverBench: {slot:'under',wealth:ALL,tris:130,trade:['carver'],name:'a carver\'s bench and a half-carved post'},
  hullOnSlip:  {slot:'under',wealth:ALL,tris:220,trade:['boatwright'],name:'a hull on blocks beside the piles'},
  farmTools:   {slot:'under',wealth:ALL,tris:80,trade:['farmer'],name:'hoes, baskets and a winnowing mat'},
  tradeGoods:  {slot:'under',wealth:MR,tris:120,trade:['trader'],name:'bales and jars under a lean-to'},
  riceBarn:    {slot:'under',wealth:R,tris:260,name:'a carved rice barn beside the house'},
  /* the deck and the veranda */
  landing:     {slot:'deck',wealth:PM,tris:40,name:'a landing at the door'},
  veranda:     {slot:'deck',wealth:ALL,tris:120,name:'a front veranda'},
  verandaWrap: {slot:'deck',wealth:MR,tris:220,name:'a veranda all round with a carved rail'},
  /* the way up */
  logLadder:   {slot:'stair',wealth:PM,tris:40,name:'a notched log'},
  ladder:      {slot:'stair',wealth:PM,tris:60,name:'a ladder'},
  plankStair:  {slot:'stair',wealth:ALL,tris:120,name:'a plank stair'},
  grandStair:  {slot:'stair',wealth:R,tris:220,name:'a carved grand stair'},
  /* the walls */
  wallMat:     {slot:'walls',wealth:PM,tris:0,mk:'mat',name:'woven reed mat'},
  wallBamboo:  {slot:'walls',wealth:ALL,tris:0,mk:'bamboo',name:'woven bamboo'},
  wallPlanks:  {slot:'walls',wealth:MR,tris:0,mk:'planks',name:'planks'},
  wallCarved:  {slot:'walls',wealth:R,tris:0,mk:'carvedR',style:['west'],name:'carved and painted planks'},
  wallWoven:   {slot:'walls',wealth:R,tris:0,mk:'planks',woven:true,style:['east'],name:'pale planks, the front woven in nested diamonds'},
  wallScrap:   {slot:'walls',wealth:['poor'],tris:120,mk:'reclaimed',scrap:true,name:'salvage panels, tin and tarp'},
  /* doors: every one a leaf (no black voids) */
  matLeaf:     {slot:'door',wealth:PM,tris:30,leaf:'mat',name:'a woven mat leaf on a rod'},
  plankLeaf:   {slot:'door',wealth:ALL,tris:40,leaf:'planks',name:'a plank leaf'},
  carvedLeaf:  {slot:'door',wealth:MR,tris:60,leaf:'carved',name:'a carved leaf'},
  openHole:    {slot:'door',wealth:[],tris:0,leaf:null,forbidden:'black void',name:'an open hole (refused: no black voids)'},
  /* windows: every one covered */
  winBlind:    {slot:'win',wealth:ALL,tris:20,cover:'blind',name:'a woven blind'},
  winShutter:  {slot:'win',wealth:ALL,tris:24,cover:'shutter',name:'a plank shutter'},
  winPane:     {slot:'win',wealth:R,tris:30,cover:'pane',glass:true,name:'a glazed pane (a rich house\'s pride)'},
  winOpen:     {slot:'win',wealth:[],tris:0,cover:null,forbidden:'black void',name:'an open hole (refused)'},
  /* roofs, one a frame */
  saddleLow:   {slot:'roof',wealth:['poor'],tris:600,frames:['hut','longhut'],style:['west'],name:'a low horned saddle'},
  saddleHorn:  {slot:'roof',wealth:MR,tris:900,frames:['rumah'],style:['west'],name:'a horned saddle with two gonjong'},
  saddleLean:  {slot:'roof',wealth:MR,tris:900,frames:['batak'],style:['west'],name:'a boat roof, gables leaning out'},
  saddleProw:  {slot:'roof',wealth:MR,tris:1000,frames:['tongkonan'],style:['west'],name:'a prow roof reaching far out'},
  saddleStack: {slot:'roof',wealth:R,tris:1600,frames:['gadang'],style:['west'],name:'stepped wings, a horn to each'},
  hullRoof:    {slot:'roof',wealth:['poor'],tris:500,frames:['hull'],style:['west'],name:'an old hull turned over'},
  skirtHip:    {slot:'roof',wealth:['poor'],tris:500,frames:['hut','longhut'],style:['east'],name:'a hip of grass thatch'},
  skirtTower:  {slot:'roof',wealth:ALL,tris:900,frames:['hut','longhut','uma','clan','compound'],style:['east'],name:'a skirt and a tower of thatch'},
  skirtTwin:   {slot:'roof',wealth:MR,tris:1300,frames:['twin'],style:['east'],name:'one skirt, two towers'},
  hipTall:     {slot:'roof',wealth:['middle'],tris:600,frames:['hipped'],style:['east'],name:'a tall hip of golden thatch'},
  /* gables and paint */
  gablePlain:  {slot:'gable',wealth:PM,tris:0,name:'plain'},
  gableBand:   {slot:'gable',wealth:ALL,tris:40,name:'a painted band'},
  gableFull:   {slot:'gable',wealth:MR,tris:80,name:'a fully painted gable'},
  gableHorns:  {slot:'gable',wealth:MR,tris:200,horns:true,name:'a painted gable hung with buffalo horns'},
  /* finials */
  finNone:     {slot:'finial',wealth:ALL,tris:0,name:'none'},
  finCarved:   {slot:'finial',wealth:MR,tris:120,name:'carved finials'},
  finSpike:    {slot:'finial',wealth:MR,tris:80,style:['west'],name:'iron gonjong spikes'},
  finFigure:   {slot:'finial',wealth:MR,tris:200,name:'carved figures'},
  finHorns:    {slot:'finial',wealth:MR,tris:220,name:'buffalo horns'},
  finMoon:     {slot:'finial',wealth:R,tris:160,name:'the white island moon'},
  /* scrap: the poor in both styles, Hook above all */
  scrapNone:   {slot:'scrap',wealth:ALL,tris:0,level:0,name:'none'},
  scrapPatch:  {slot:'scrap',wealth:PM,tris:60,level:1,name:'tin patches on the roof'},
  scrapHeavy:  {slot:'scrap',wealth:['poor'],tris:160,level:2,name:'a corrugated roof held down by tyres, tarp walls, drums'},
  /* the yard */
  yardHearth:  {slot:'yard',wealth:ALL,tris:80,name:'an outdoor hearth and a drying rack'},
  yardGarden:  {slot:'yard',wealth:ALL,tris:120,name:'a kitchen garden'},
  yardGranary: {slot:'yard',wealth:MR,tris:220,name:'a granary on posts with rat guards'},
  yardTomb:    {slot:'yard',wealth:MR,tris:200,style:['east'],name:'a megalith tomb before the steps'},
  yardTombs:   {slot:'yard',wealth:R,tris:420,style:['east'],name:'a row of tombs with stone figures'},
  yardBarns:   {slot:'yard',wealth:R,tris:520,style:['west'],name:'a row of carved rice barns'},
  yardWater:   {slot:'yard',wealth:ALL,tris:140,name:'a walkway out over the water and a canoe landing'}
 };

 const MENU={
  poor:{frame:[['hut',1]],
   piles:[['pilesRough',4],['pilesTarred',2]],under:[['underNone',2],['pigPen',3],['firewood',3]],deck:[['landing',4],['veranda',1]],
   stair:[['logLadder',3],['ladder',3],['plankStair',1]],walls:[['wallMat',4],['wallBamboo',3]],door:[['matLeaf',3],['plankLeaf',3]],
   win:[['winBlind',4],['winShutter',3]],gable:[['gablePlain',4],['gableBand',1]],finial:[['finNone',1]],
   yard:[['yardHearth',4],['yardGarden',3]],state:[['new',2],['kept',5],['worn',4],['patched',3],['abandoned',.5]]},
  middle:{frame:[['rumah',1]],
   piles:[['pilesTarred',4],['pilesCarved',1]],under:[['underNone',1],['pigPen',4],['firewood',2]],deck:[['veranda',4],['verandaWrap',1],['landing',1]],
   stair:[['plankStair',4],['ladder',1]],walls:[['wallBamboo',3],['wallPlanks',3]],door:[['plankLeaf',4],['carvedLeaf',2],['matLeaf',1]],
   win:[['winShutter',4],['winBlind',3]],gable:[['gableBand',4],['gableFull',3],['gableHorns',1]],
   finial:[['finCarved',3],['finSpike',3],['finFigure',2],['finHorns',2]],
   yard:[['yardGarden',3],['yardGranary',3],['yardTomb',3],['yardHearth',1]],state:[['new',2],['kept',6],['worn',3],['patched',1],['abandoned',.15]]},
  rich:{frame:[['gadang',1]],
   piles:[['pilesCarved',1]],under:[['riceBarn',2],['pigPen',2],['underNone',1]],deck:[['verandaWrap',3],['veranda',1]],
   stair:[['grandStair',3],['plankStair',1]],walls:[['wallCarved',1],['wallWoven',1]],door:[['carvedLeaf',1]],
   win:[['winShutter',3],['winBlind',2]],gable:[['gableFull',3],['gableHorns',2]],
   finial:[['finFigure',2],['finHorns',2],['finMoon',2],['finSpike',1]],
   yard:[['yardBarns',2],['yardTombs',2],['yardGranary',1]],state:[['new',3],['kept',6],['worn',1]]}
 };
 const CAP={poor:42000,middle:72000,rich:120000};
 const FRAME_TRIS={poor:1400,middle:2200,rich:3600};

 /* ---------------------------------------------------------------- the frame */
 function resolveStyle(seed,o){const s=STYLES.indexOf(o.style)>=0?o.style:'west';
  if(s!=='mixed')return{style:s,set:s};
  return{style:u(seed,'mixed',3)<(o.eastShare==null?.3:o.eastShare)?'east':'west',set:'mixed'};}
 function frameOf(seed,wealth,kind0,o){
  o=o||{};
  const st=resolveStyle(seed,o),style=st.style;
  const setting=SETTINGS.indexOf(o.setting)>=0?o.setting:'inland';
  let kind=o.frame&&FRAME_WEALTH[o.frame]&&FRAME_WEALTH[o.frame].indexOf(wealth)>=0&&(FRAME_STYLE[o.frame]==='both'||FRAME_STYLE[o.frame]===style)?o.frame:null;
  if(!kind){const L=FRAMES[style][wealth].slice();
   if(style==='west'&&wealth==='poor'&&(setting==='water'||o.hook))L.push(['hull',o.hook?4:2]);   /* Hook's boats turned to houses */
   kind=pickW(seed,'kind',L.filter(e=>e[1]>0&&!(setting==='water'&&e[0]==='tongkonan')));}   /* a tongkonan, the ancestral house, stands on land */
  const rank=style==='east'?(o.rank>=1&&o.rank<=3?o.rank|0:(wealth==='rich'?irng(seed,'rank',2,3):wealth==='middle'?irng(seed,'rank',1,2):1)):0;
  const F={kind,style,set:st.set,setting,rank,gableFront:!!GABLE_FRONT[kind],bayW:BAY,baseBays:1,maxBays:1,households:1,
   water:0,bx:0,bz:0,fy:0,wallH:2.1,roof:{},verFront:0,ver:0,towers:[],units:false};
  /* the body (bx along x, bz along z), the floor and the roof: each frame's ranges from the sheet's fixed houses */
  const big=wealth==='rich'?1.12:1;
  if(kind==='hut'){F.bx=r2(rng(seed,'bx',style==='east'?3.6:4.4,style==='east'?4.2:5.2));F.bz=r2(rng(seed,'bz',3.3,3.8));F.fy=r2(rng(seed,'fy',.8,1.6));F.wallH=r2(rng(seed,'wh',1.85,2.0));
   F.roof=style==='west'?{ridgeH:r2(rng(seed,'rh',1.9,2.2)),sag:r2(rng(seed,'sag',.35,.5)),hornRise:r2(rng(seed,'hr',1.1,1.4)),hornOut:r2(rng(seed,'ho',.5,.7)),taper:.55,over:.55}
    :{skirtH:r2(rng(seed,'sk',1.0,1.6)),skirtS:.45,towerH:u(seed,'tw',1)<.5?0:r2(rng(seed,'th',3.0,3.8)),towerS:.46,topSx:.3};
   F.ver=.4;F.verFront=1.0;}
  else if(kind==='longhut'){F.baseBays=irng(seed,'bays',3,4);F.maxBays=5;F.bayW=r2(rng(seed,'bw',2.3,2.5));F.bz=r2(rng(seed,'bz',4.2,4.6));F.fy=r2(rng(seed,'fy',1.1,1.4));F.wallH=2.0;
   F.households=2;F.units=true;
   F.roof=style==='west'?{ridgeH:r2(rng(seed,'rh',2.1,2.4)),sag:r2(rng(seed,'sag',.6,.8)),hornRise:r2(rng(seed,'hr',1.4,1.7)),hornOut:.8,taper:.7,over:.6}
    :{skirtH:1.4,skirtS:.48,towerH:r2(rng(seed,'th',2.8,3.4)),towerS:.3,topSx:.22};
   F.ver=.6;F.verFront=1.1;}
  else if(kind==='hull'){F.bx=r2(rng(seed,'bx',5.0,6.4));F.bz=r2(rng(seed,'bz',3.2,3.7));F.fy=r2(rng(seed,'fy',1.4,2.0));F.wallH=r2(rng(seed,'wh',1.6,1.8));
   F.roof={hullH:r2(rng(seed,'hh',1.3,1.6)),keel:r2(rng(seed,'keel',.4,.7))};}
  else if(kind==='rumah'){F.baseBays=irng(seed,'bays',3,4);F.maxBays=6;F.bz=r2(rng(seed,'bz',5.6,6.2));F.fy=r2(rng(seed,'fy',1.5,1.9));F.wallH=r2(rng(seed,'wh',2.3,2.45));
   F.households=irng(seed,'hh',1,2);
   F.roof={ridgeH:r2(rng(seed,'rh',3.2,3.8)),sag:r2(rng(seed,'sag',.9,1.2)),hornRise:r2(rng(seed,'hr',3.0,3.6)),hornOut:r2(rng(seed,'ho',1.4,1.7)),taper:1,over:.9,th:.32};}
  else if(kind==='batak'){F.bx=r2(rng(seed,'bx',5.6,6.4));F.bz=r2(rng(seed,'bz',8.0,10.0));F.fy=r2(rng(seed,'fy',1.8,2.0));F.wallH=r2(rng(seed,'wh',1.7,1.85));
   F.households=irng(seed,'hh',2,3);
   F.roof={ridgeH:r2(rng(seed,'rh',4.6,5.4)),sag:r2(rng(seed,'sag',1.1,1.4)),hornRise:r2(rng(seed,'hr',2.3,2.8)),hornOut:r2(rng(seed,'ho',1.9,2.3)),taper:0,over:1.0,p:3,concave:.5,th:.34};
   F.lean=.18;}
  else if(kind==='tongkonan'){const L=wealth==='rich'?rng(seed,'bz',11,12.6):rng(seed,'bz',8.0,9.6);F.bz=r2(L);F.bx=r2(rng(seed,'bx',4.8,5.4)*(wealth==='rich'?1.2:1));
   F.fy=r2(rng(seed,'fy',2.0,2.2)*(wealth==='rich'?1.1:1));F.wallH=1.95;F.households=wealth==='rich'?2:1;
   F.roof={ridgeH:r2(rng(seed,'rh',4.0,4.6)*big),sag:r2(rng(seed,'sag',.8,1.1)),hornRise:r2(rng(seed,'hr',3.6,4.2)*big),hornOut:r2(rng(seed,'ho',3.2,3.8)*big),taper:.15,over:.75,p:2.6,concave:.4,th:.3};
   F.hornTiers=wealth==='rich'?irng(seed,'tiers',7,9):irng(seed,'tiers',3,5);}
  else if(kind==='gadang'){F.baseBays=irng(seed,'bays',5,7);F.maxBays=9;F.bz=r2(rng(seed,'bz',6.8,7.6));F.fy=r2(rng(seed,'fy',1.8,2.0));F.wallH=r2(rng(seed,'wh',2.5,2.65));
   F.households=F.baseBays-3;
   F.roof={ridgeH:r2(rng(seed,'rh',4.3,4.8)),sag:r2(rng(seed,'sag',1.4,1.7)),hornRise:r2(rng(seed,'hr',4.2,4.8)),hornOut:r2(rng(seed,'ho',2.0,2.3)),taper:1,over:1.0,th:.36,nu:40};
   F.wingL=r2(rng(seed,'wing',3.6,4.2));F.porch={w:r2(rng(seed,'pw',3.0,3.6)),d:r2(rng(seed,'pd',2.4,2.8))};}
  else if(kind==='uma'){F.bx=r2(rng(seed,'bx',6.0,6.8));F.bz=r2(rng(seed,'bz',5.8,6.4));F.fy=r2(rng(seed,'fy',1.5,1.8));F.wallH=2.1;F.households=1;
   F.roof={over:.8,skirtH:1.5,skirtS:.5,towerH:r2(rng(seed,'th',6.4,7.6)*(1+.12*(rank-1))),towerS:.4,topSx:.19,topSz:.05};F.ver=1.0;F.verFront=1.6;}
  else if(kind==='twin'){F.bx=r2(rng(seed,'bx',11,12.4)*big);F.bz=r2(rng(seed,'bz',5.8,6.4));F.fy=r2(rng(seed,'fy',1.5,1.8));F.wallH=2.1;F.households=2;
   F.roof={over:.8,skirtH:1.5,skirtS:.62,towerH:r2(rng(seed,'th',6.2,7.4)*(1+.12*(rank-1))),towerS:.24,topSx:.12,topSz:.04,sq:9};F.ver=1.0;F.verFront=1.6;
   const tx=r2(F.bx*.26);F.towers=[[-tx,0,1],[tx,0,1]];}
  else if(kind==='clan'){F.bx=r2(rng(seed,'bx',8.0,9.0)*big);F.bz=r2(rng(seed,'bz',7.6,8.4)*big);F.fy=r2(rng(seed,'fy',1.7,2.0));F.wallH=2.3;F.households=irng(seed,'hh',2,wealth==='rich'?4:3);
   F.roof={over:.9,skirtH:1.8,skirtS:.5,towerH:r2(rng(seed,'th',8.6,10.4)*(1+.12*(rank-1))),towerS:.36,topSx:.19,topSz:.05};F.ver=1.4;F.verFront=2.0;}
  else if(kind==='hipped'){F.bx=r2(rng(seed,'bx',6.4,7.6));F.bz=r2(rng(seed,'bz',6.0,6.8));F.fy=r2(rng(seed,'fy',1.3,1.7));F.wallH=2.2;F.households=1;
   F.roof={over:.8,skirtH:r2(rng(seed,'sk',2.5,3.1)),skirtS:.5,towerH:0,towerS:.4,topSx:.2};F.ver=1.0;F.verFront=1.6;}
  else if(kind==='compound'){F.bx=r2(rng(seed,'bx',8.0,10.4));F.bz=r2(rng(seed,'bz',7.2,9.6));F.fy=r2(rng(seed,'fy',1.9,2.1));F.wallH=2.4;F.households=irng(seed,'hh',1,2);
   F.roof={over:1.0,skirtH:1.8,skirtS:.48,towerH:r2(rng(seed,'th',9.6,12)*(1+.12*(rank-1))),towerS:.4,topSx:.19,topSz:.05,th:.36};F.ver=1.4;F.verFront=2.0;
   F.wall={hw:r2(F.bx/2+5.2),hd:r2(F.bz/2+5.4),h:1.6,gate:2.2};F.granaries=2;}
  /* the setting: the shore lifts the floor, the shallows put it 1.8 m over the water on piles to the sea bed */
  if(setting==='shore')F.fy=r2(F.fy+.3);
  if(setting==='water'){F.water=r2(rng(seed,'water',.6,1.3));F.fy=r2(Math.max(F.fy,F.water+WATER_CLEAR+.05));}
  F.doorH=r2(Math.max(DOOR_H_MIN,Math.min(F.wallH-.15,rng(seed,'doorH',1.7,1.9))));
  F.doorW=r2(Math.max(DOOR_W_MIN,rng(seed,'doorW',.85,1.0)*(wealth==='rich'?1.25:1)));
  if(kind==='batak')F.doorH=r2(Math.max(DOOR_H_MIN,Math.min(F.wallH-.12,1.62)));
  F.bays=F.baseBays;
  F.state=STATES.indexOf(o.state)>=0?o.state:pickW(seed,'state',MENU[wealth].state);
  sizeBody(F);
  return{lot:lotOf(F),frame:F};
 }
 /* the body's length from its bays (a West row, a longhut): the edit that grows a house moves only this */
 function sizeBody(F){if(F.kind==='rumah'||F.kind==='gadang'||F.kind==='longhut'){F.bx=r2(F.bays*F.bayW);
   if(F.kind==='gadang')F.households=Math.max(2,F.bays-3);else if(F.kind==='rumah')F.households=Math.max(F.households,F.bays>=5?2:1);
   else F.households=Math.max(2,F.bays-1);}}
 function lotOf(F){
  /* the reach of the roof and the stair: West roofs overhang by their horns, East skirts by their over, plus a yard */
  let rx,rz;
  if(F.kind==='compound'){rx=F.wall.hw+1.2;rz=F.wall.hd+1.2;}
  else if(F.style==='west'&&F.kind!=='hull'){const R0=F.roof;const along=(F.gableFront?F.bz:F.bx)/2+(R0.over||.6)+(R0.hornOut||.6)+(F.wingL?.4:0);
   const across=(F.gableFront?F.bx:F.bz)/2+(R0.over||.6)+.4;rx=F.gableFront?across:along;rz=F.gableFront?along:across;
   rz+=F.porch?F.porch.d:0;rz+=F.gableFront?.4:1.4;}
  else if(F.kind==='hull'){rx=F.bx/2+.8;rz=F.bz/2+1.6;}
  else{rx=F.bx/2+(F.ver||.4)+(F.roof.over||.6)+.2;rz=F.bz/2+(F.verFront||1)+(F.roof.over||.6)+1.4;}
  const yard=2.6,walk=F.setting==='water'?3.2:0;
  return{w:r2(2*rx+yard),d:r2(2*rz+yard+walk)};
 }

 /* ---------------------------------------------------------------- the style and the slots */
 function legalFor(id,F,wealth,trade){const P=PARTS[id];if(!P||P.forbidden)return false;if(P.wealth.indexOf(wealth)<0)return false;
  if(P.style&&P.style.indexOf(F.style)<0)return false;if(P.frames&&P.frames.indexOf(F.kind)<0)return false;
  if(P.trade&&P.trade.indexOf(trade)<0)return false;return true;}
 function pickLegal(seed,name,list,F,wealth,trade,fallback){const L=list.filter(e=>legalFor(e[0],F,wealth,trade));return L.length?pickW(seed,name,L):fallback;}
 function styleOf(seed,wealth,F,o){
  o=o||{};const M=MENU[wealth];
  const S={style:F.style,set:F.set,setting:F.setting,state:F.state,rank:F.rank,bays:F.bays};
  let trade=TRADES.indexOf(o.trade)>=0?o.trade:null;
  if(!trade)trade=pickW(seed,'trade',F.setting==='inland'?[['farmer',5],['weaver',2],['potter',1],['carver',1],['trader',wealth==='poor'?0:1]]:
   [['fisher',5],['boatwright',2],['farmer',2],['weaver',1],['trader',wealth==='poor'?0:1]]);
  if(trade==='trader'&&wealth==='poor')trade='farmer';
  S.trade=trade;
  /* scrap: the poor and Hook; the rich never (answer: none on a rich roof) */
  let sc=o.scrap!=null?Math.max(0,Math.min(1,+o.scrap)):(wealth==='poor'?rng(seed,'scrap',.25,.9):wealth==='middle'?rng(seed,'scrap',0,.3):0);
  if(F.state==='patched')sc=Math.max(sc,wealth==='rich'?0:.45);
  if(wealth==='rich')sc=0;
  S.scrap=r2(sc);
  S.thatch=F.style==='west'?(wealth==='poor'?'thatchP':'thatchW'):(wealth==='poor'?'thatchP':'thatchE');
  S.wallCol=pickW(seed,'wallCol',F.style==='west'?[['planks',3],['woodD',3]]:[['bamboo',3],['woodL',2]]);
  S.chirality=u(seed,'chir',2)<.5?-1:1;
  S.glassN=wealth==='rich'?irng(seed,'glassN',1,2):0;
  S.horns=F.kind==='tongkonan'?F.hornTiers:0;
  return S;
 }
 function scrapPart(S,wealth){if(wealth==='rich')return'scrapNone';if(S.scrap>=.6&&wealth==='poor')return'scrapHeavy';return S.scrap>=.25?'scrapPatch':'scrapNone';}
 function fill(seed,wealth,F,S,o){
  o=o||{};const M=MENU[wealth],slots={},tr=S.trade;
  slots.piles=F.setting==='water'?(wealth==='poor'&&S.scrap>.5?'pilesDrums':'pilesTarred'):pickLegal(seed,'piles',M.piles.concat(wealth==='poor'&&S.scrap>.6?[['pilesDrums',3]]:[]),F,wealth,tr,'pilesTarred');
  if(F.setting==='water'&&slots.piles==='pilesDrums'&&wealth!=='poor')slots.piles='pilesTarred';
  const tradeUnder=Object.keys(PARTS).filter(k=>PARTS[k].slot==='under'&&PARTS[k].trade&&legalFor(k,F,wealth,tr));
  slots.under=tradeUnder.length&&u(seed,'useTrade',4)<.7?tradeUnder[irng(seed,'tu',0,tradeUnder.length-1)]:pickLegal(seed,'under',M.under,F,wealth,tr,'underNone');
  if(F.setting==='water'&&(slots.under==='pigPen'||slots.under==='firewood'||slots.under==='riceBarn'||slots.under==='potShelf'||slots.under==='hullOnSlip'||slots.under==='farmTools'))slots.under=wealth==='rich'?'underNone':'netRack';
  if(F.setting==='water'&&!legalFor(slots.under,F,wealth,tr))slots.under='underNone';
  slots.deck=F.kind==='hull'?'landing':pickLegal(seed,'deck',M.deck,F,wealth,tr,'veranda');
  if(F.style==='east'&&slots.deck==='landing'&&F.kind!=='hut'&&F.kind!=='longhut')slots.deck='veranda';
  slots.stair=pickLegal(seed,'stair',M.stair,F,wealth,tr,'plankStair');
  if(F.fy>2.3&&slots.stair==='logLadder')slots.stair='ladder';
  slots.walls=S.scrap>=.6&&wealth==='poor'?'wallScrap':pickLegal(seed,'walls',M.walls,F,wealth,tr,'wallBamboo');
  const door=pickLegal(seed,'door',M.door,F,wealth,tr,'plankLeaf');
  const plan=roomPlan(F);
  for(const d of plan.doors)slots['door.'+d.id]=d.inner?(wealth==='poor'?'matLeaf':'plankLeaf'):door;
  const win=pickLegal(seed,'win',M.win,F,wealth,tr,'winShutter');
  let glass=S.glassN;
  for(const w of plan.windows){if(glass>0&&w.front){slots['win.'+w.id]='winPane';glass--;}else slots['win.'+w.id]=win;}
  slots.roof=roofFor(F,wealth);
  slots.gable=pickLegal(seed,'gable',M.gable,F,wealth,tr,'gablePlain');
  slots.finial=F.kind==='hull'?'finNone':pickLegal(seed,'finial',M.finial,F,wealth,tr,'finNone');
  if(F.style==='east'&&F.rank>=3&&wealth==='rich')slots.finial='finMoon';
  slots.scrap=scrapPart(S,wealth);
  slots.yard=F.setting==='water'?'yardWater':pickLegal(seed,'yard',M.yard,F,wealth,tr,'yardHearth');
  if(F.style==='east'&&F.kind!=='hut'&&F.kind!=='longhut'&&F.setting!=='water'&&wealth!=='poor')slots.yard=F.rank>=2&&wealth==='rich'?'yardTombs':'yardTomb';
  return slots;
 }
 function roofFor(F,wealth){
  if(F.kind==='hull')return'hullRoof';
  if(F.style==='west')return F.kind==='rumah'?'saddleHorn':F.kind==='batak'?'saddleLean':F.kind==='tongkonan'?'saddleProw':F.kind==='gadang'?'saddleStack':'saddleLow';
  if(F.kind==='twin')return'skirtTwin';if(F.kind==='hipped')return'hipTall';
  if((F.kind==='hut'||F.kind==='longhut')&&!(F.roof.towerH>0))return'skirtHip';return'skirtTower';
 }

 /* ---------------------------------------------------------------- the rooms: one plan for the drawer and the interior
    Every room is a rectangle inside the walls (IS_T), in the house's frame (+z the front): the drawer cuts the partitions and
    their doors where this plan puts them, and the interior item is made from the same rectangles. Layouts:
      single  one cottage (a hut, the hull)
      units   side by side along x, each its own street door (the poor's shared longhut)
      row     along x: the hall in the middle with the street door, sleeping bays out to both ends (a West rumah, the gadang)
      fb      front and back: the hall across the front with the street door, the back row cut into a bedroom a household */
 function layoutOf(F){if(F.kind==='hut'||F.kind==='hull')return'single';if(F.kind==='longhut')return'units';
  if(F.kind==='rumah'||F.kind==='gadang')return'row';return'fb';}
 function rect(x0,z0,x1,z1){return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];}
 function roomPlan(F){
  const hx=F.bx/2-T,hz=F.bz/2-T,y=F.fy,lay=layoutOf(F),rooms=[],doors=[],windows=[],parts=[];
  const dw=F.doorW,front=hz;
  const addWin=(id,x,z,side,isFront)=>windows.push({id,x:r3(x),z:r3(z),side,front:!!isFront});
  if(lay==='single'){rooms.push({id:'r0',kind:'cottage',x0:-hx,z0:-hz,x1:hx,z1:hz});
   /* a Kautoan hut's veranda carries three posts, one on the middle line: its door stands off to the side, between them */
   const ex=F.style==='east'&&F.kind==='hut'?r3(F.bx*.26):0;
   doors.push({id:'d0',room:'r0',at:[ex,front],to:'street'});addWin('w0',ex?-hx*.55:hx*.55,front,'front',true);addWin('w1',0,-hz,'back');}
  else if(lay==='units'){const n=F.households,w=(2*hx)/n;
   for(let i=0;i<n;i++){const x0=-hx+i*w,x1=x0+w,cx=(x0+x1)/2;rooms.push({id:'r'+i,kind:'cottage',x0,z0:-hz,x1,z1:hz});
    doors.push({id:'d'+i,room:'r'+i,at:[r3(cx),front],to:'street'});addWin('wb'+i,cx,-hz,'back');
    if(i>0)parts.push({x:x0,z0:-hz,z1:hz,door:null});}}
  else if(lay==='row'){
   /* the hall: at least two bays wide in the middle; the households' bays out to the ends, alternately left and right */
   const n=F.households,bw=Math.min(F.bayW,(2*hx-2.6)/Math.max(1,n));
   const nl=Math.ceil(n/2),nr=Math.floor(n/2),hall0=-hx+nl*bw,hall1=hx-nr*bw;
   rooms.push({id:'hall',kind:'living',x0:hall0,z0:-hz,x1:hall1,z1:hz});
   doors.push({id:'d0',room:'hall',at:[0,front],to:'street'});
   const hc=(hall0+hall1)/2;addWin('wh0',hall0+(hall1-hall0)*.2,front,'front',true);addWin('wh1',hall1-(hall1-hall0)*.2,front,'front',true);addWin('wh2',hc,-hz,'back');
   let k=0;
   for(let i=0;i<nl;i++){const x1=hall0-i*bw,x0=x1-bw,id='b'+(k++);rooms.push({id,kind:'bedroom',x0,z0:-hz,x1,z1:hz});
    const zx=r3(-hz*.15);doors.push({id:'d'+id,room:id,at:[r3(x1),zx],to:i===0?'hall':rooms[rooms.length-2].id,inner:true});
    parts.push({x:x1,z0:-hz,z1:hz,door:zx,id:'d'+id});addWin('w'+id,(x0+x1)/2,-hz,'back');}
   for(let i=0;i<nr;i++){const x0=hall1+i*bw,x1=x0+bw,id='b'+(k++);rooms.push({id,kind:'bedroom',x0,z0:-hz,x1,z1:hz});
    const zx=r3(-hz*.15);doors.push({id:'d'+id,room:id,at:[r3(x0),zx],to:i===0?'hall':rooms[rooms.length-2].id,inner:true});
    parts.push({x:x0,z0:-hz,z1:hz,door:zx,id:'d'+id});addWin('w'+id,(x0+x1)/2,-hz,'back');}}
  else{
   /* fb: the hall across the front (55 to 60 % of the depth), the back row cut along x into a bedroom a household */
   const n=F.households,zb=r3(-hz+Math.max(2.4,2*hz*.42));
   rooms.push({id:'hall',kind:'living',x0:-hx,z0:zb,x1:hx,z1:hz});
   doors.push({id:'d0',room:'hall',at:[0,front],to:'street'});
   addWin('wh0',-hx*.6,front,'front',true);addWin('wh1',hx*.6,front,'front',true);
   const w=(2*hx)/n;
   for(let i=0;i<n;i++){const x0=-hx+i*w,x1=x0+w,cx=r3((x0+x1)/2),id='b'+i;rooms.push({id,kind:'bedroom',x0,z0:-hz,x1,z1:zb});
    doors.push({id:'d'+id,room:id,at:[cx,zb],to:'hall',inner:true});
    if(i>0)parts.push({x:x0,z0:-hz,z1:zb,door:null});addWin('w'+id,cx,-hz,'back');}
   parts.push({z:zb,x0:-hx,x1:hx,doors:rooms.filter(r=>r.id!=='hall').map(r=>r3((r.x0+r.x1)/2))});}
  /* a partition is a T-thick wall on the line between two rooms: each room stops at its face */
  const e=1e-6;for(const r of rooms){if(r.x0>-hx+e)r.x0=r3(r.x0+T/2);if(r.x1<hx-e)r.x1=r3(r.x1-T/2);if(r.z0>-hz+e)r.z0=r3(r.z0+T/2);if(r.z1<hz-e)r.z1=r3(r.z1-T/2);
   r.poly=rect(r.x0,r.z0,r.x1,r.z1);r.y=y;}
  return{layout:lay,rooms,doors,windows,parts};
 }
 function needOf(H){return{front:r2(H.frame.verFront||1.2)};}
 function extraTris(H){const F=H.frame;return 600+F.bays*240+(F.towers.length||1)*300+(F.wall?900:0)+(F.granaries?400:0)+(F.setting==='water'?300:0);}

 /* ---------------------------------------------------------------- the interior (a kits/interiors item from the plan) */
 function interior(H){
  const F=H.frame,plan=H.plan,ab=F.state==='abandoned';
  const wNum=H.wealth==='poor'?.25:H.wealth==='middle'?.5:.82;
  const clear=r3(F.wallH);   /* the room's top at the wall plate: the roof's underside comes down below it toward the walls (tools/asbuilt "shell inside") */
  const rooms=plan.rooms.map(r=>{const ds=plan.doors.filter(d=>d.room===r.id||d.to===r.id).map(d=>{
    const own=d.room===r.id;return{at:d.at,w:r3(Math.min(F.doorW,d.inner?.85:F.doorW)),to:own?d.to:d.room,swing:d.inner?(own?'out':'in'):'none',leaf:own?undefined:false,id:'d.'+d.id};});
   const wins=plan.windows.filter(w=>Math.abs(w.x)<=F.bx/2&&(r.x0-.05<=w.x&&w.x<=r.x1+.05)&&((w.side==='front'&&r.z1>=F.bz/2-T-.05)||(w.side==='back'&&r.z0<=-F.bz/2+T+.05)))
    .map(w=>({at:[w.x,w.z],w:.7,sill:.85,h:.8}));
   /* a gadang's end rooms stand under its wings, whose eaves come down half a metre below the wall plate */
   const underWing=F.wingL&&Math.abs((r.x0+r.x1)/2)>F.bx/2-F.wingL;
   return{id:r.id,kind:r.kind,poly:r.poly,y:r.y,h:underWing?r3(F.wallH-.6):clear,level:0,doors:ds,windows:wins};});
  return{
   key:'is-mod-'+F.kind+'@'+H.wealth+'.'+F.style+'.'+F.setting+'.'+F.state+'.b'+F.bays+'.'+H.seed,
   name:'Islander '+F.kind+' ('+F.style+', '+H.wealth+(ab?', abandoned':'')+')',
   set:'islanders',culture:'islander',wealth:wNum,
   types:ab?['ruin']:[F.households>1?'dwelling-multi':'dwelling-single'],residence:!ab,house:true,units:F.households,
   lot:[H.lot.w,H.lot.d],bodies:[],rooms,
   skip:ab?'abandoned: a ruin, no rooms planned':undefined
  };
 }

 /* ---------------------------------------------------------------- the rules */
 const RULES={
  'wealth-menu':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P)o.push(k+': unknown '+H.slots[k]);else if(P.forbidden)o.push(k+': '+H.slots[k]+' refused ('+P.forbidden+')');
   else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not for '+H.wealth);}return o;},
  'style-and-frame':H=>{const F=H.frame,o=[];const fs=FRAME_STYLE[F.kind];if(fs!=='both'&&fs!==F.style)o.push(F.kind+' is not a '+F.style+' frame');
   if(FRAME_WEALTH[F.kind].indexOf(H.wealth)<0)o.push(F.kind+' is not a '+H.wealth+' frame');
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;if(P.style&&P.style.indexOf(F.style)<0)o.push(k+': '+H.slots[k]+' is not '+F.style);
    if(P.frames&&P.frames.indexOf(F.kind)<0)o.push(k+': '+H.slots[k]+' does not fit a '+F.kind);}
   if(H.slots.roof!==roofFor(F,H.wealth))o.push('roof '+H.slots.roof+' on a '+F.kind);
   if(F.kind==='hull'&&F.style!=='west')o.push('a hull house is the West\'s (Hook\'s)');return o;},
  'no-black-voids':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
   if(k.indexOf('door.')===0&&!P.leaf)o.push(k+' has no leaf');if(k.indexOf('win.')===0&&!P.cover)o.push(k+' is uncovered');}
   for(const d of H.plan.doors)if(!H.slots['door.'+d.id])o.push('door '+d.id+' has no slot');
   for(const w of H.plan.windows)if(!H.slots['win.'+w.id])o.push('window '+w.id+' has no slot');return o;},
  'glass-on-the-rich-only':H=>{const g=Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].glass);
   if(H.wealth!=='rich'&&g.length)return[g.length+' glazed windows on a '+H.wealth+' house'];return g.length>2?[g.length+' panes (one or two)']:[];},
  'no-scrap-on-the-rich':H=>{if(H.wealth!=='rich')return[];const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.scrap)o.push(k+': '+H.slots[k]);}
   if(PARTS[H.slots.scrap]&&PARTS[H.slots.scrap].level>0)o.push('scrap '+H.slots.scrap);if(H.style.scrap>0)o.push('scrap level '+H.style.scrap);return o;},
  'water-clearance':H=>{const F=H.frame;if(F.setting!=='water')return[];return F.fy-F.water<WATER_CLEAR-.001?['deck '+r2(F.fy-F.water)+' m over the water, under '+WATER_CLEAR]:[];},
  'piles-reach-the-ground':H=>{const F=H.frame;return F.fy>.35&&!H.slots.piles?['a raised floor with no piles']:[];},
  'tomb-before-the-steps':H=>{const t=H.slots.yard;if(t!=='yardTomb'&&t!=='yardTombs')return[];const F=H.frame;
   return H.layoutAt&&H.layoutAt.tombZ<F.bz/2+(F.verFront||0)+(F.roof.over||0)-.01?['a tomb under the eaves']:[];},
  'the-way-up':H=>{const F=H.frame;if(F.fy>2.3&&H.slots.stair==='logLadder')return['a notched log to a '+F.fy+' m floor'];return[];},
  'east-rank':H=>{const F=H.frame;if(F.style!=='east')return F.rank?['a West house with a rank']:[];return F.rank>=1&&F.rank<=3?[]:['rank '+F.rank];},
  'bays-within-reason':H=>{const F=H.frame;return F.bays>F.maxBays?[F.kind+' of '+F.bays+' bays (at most '+F.maxBays+')']:[];},
  'rooms-hold-the-households':H=>{const I=H.interior;if(!I||!I.residence)return[];const beds=I.rooms.filter(r=>r.kind==='bedroom'||r.kind==='cottage').length;
   return beds>=H.frame.households?[]:[beds+' sleeping rooms for '+H.frame.households+' households'];},
  'doors-a-body-passes':H=>H.frame.doorH<DOOR_H_MIN-.001||H.frame.doorW<DOOR_W_MIN-.001?['door '+H.frame.doorW+' x '+H.frame.doorH+' under '+DOOR_W_MIN+' x '+DOOR_H_MIN]:[],
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'ISMOD',kitId:'islanders',idPrefix:'ismod-',defaultWealth:'middle',
  parts:PARTS,wealth:MENU,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:null,rules:RULES,
  signature:H=>{const F=H.frame,S=H.style;const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   return[H.wealth,F.style,F.set,F.kind,F.setting,F.state,F.rank,F.bays,F.bx+'x'+F.bz,F.fy,S.trade,S.scrap,S.wallCol,sk].join('|');}
 });
 function enrich(H){const F=H.frame;F.storeys=1;
  if(H.style.bays!=null&&H.style.bays!==F.bays){F.bays=H.style.bays;sizeBody(F);H.lot=lotOf(F);}
  H.plan=roomPlan(F);
  /* the tomb's place: before the steps, clear of the skirt's eave */
  const stepZ=F.bz/2+(F.verFront||0)+(F.roof.over||0);H.layoutAt={tombZ:r2(stepZ+1.2+(F.fy>1?F.fy*.6:0))};
  H.state=F.state;H.setting=F.setting;H.households=F.households;H.interior=interior(H);return H;}
 const house0=BASE.house,edit0=BASE.edit;
 /* a grown house keeps its slots: the new bay's door and window take the house's own parts */
 function refill(H){const plan=roomPlan(H.frame),door=Object.keys(H.slots).filter(k=>k.indexOf('door.')===0).map(k=>H.slots[k]);
  const outer=H.slots['door.d0']||door[0]||'plankLeaf',inner=H.wealth==='poor'?'matLeaf':'plankLeaf',win=Object.keys(H.slots).filter(k=>k.indexOf('win.')===0&&H.slots[k]!=='winPane').map(k=>H.slots[k])[0]||'winShutter';
  for(const d of plan.doors)if(!H.slots['door.'+d.id])H.slots['door.'+d.id]=d.inner?inner:outer;
  for(const w of plan.windows)if(!H.slots['win.'+w.id])H.slots['win.'+w.id]=win;
  const keepD={},keepW={};for(const d of plan.doors)keepD['door.'+d.id]=1;for(const w of plan.windows)keepW['win.'+w.id]=1;
  for(const k of Object.keys(H.slots)){if(k.indexOf('door.')===0&&!keepD[k])delete H.slots[k];if(k.indexOf('win.')===0&&!keepW[k])delete H.slots[k];}
  H.tris=BASE.trisOf(H);}
 BASE.house=function(o){o=o||{};const w=WEALTHS.indexOf(o.wealth)>=0?o.wealth:'middle';
  const H=house0.call(BASE,Object.assign({},o,{wealth:w}));
  if(o.bays!=null&&o.bays!==H.frame.bays){H.style.bays=Math.max(1,o.bays|0);enrich(H);refill(H);}
  return enrich(H);};
 BASE.edit=function(H,d){const N=edit0.call(BASE,H,d);enrich(N);if(d.style==='bays'){refill(N);enrich(N);}return N;};
 /* the West's growth (answer 2): a daughter marries, the house takes a bay and a household; a row house only */
 BASE.grow=function(H){const F=H.frame;if(!(F.kind==='rumah'||F.kind==='gadang'||F.kind==='longhut'))return H;
  return BASE.edit(H,{style:'bays',value:F.bays+1});};
 Object.assign(BASE,{WEALTHS,STYLES,SETTINGS,STATES,TRADES,FRAMES,FRAME_STYLE,FRAME_WEALTH,BAY,WATER_CLEAR,DOOR_H_MIN,DOOR_W_MIN,T,
  roomPlan,layoutOf,roofFor});
 return BASE;
})();
if(typeof module!=='undefined')module.exports=ISMOD;
