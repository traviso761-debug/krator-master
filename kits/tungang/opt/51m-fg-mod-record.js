// prefix: fg
/* ================================================================= FELLGANGS: modular houses, the record (kits/tungang/PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot.
   Spec on core/modhouse (KMODHOUSE.create): Fellgang range houses (hut, cell, house, long, double, burst, porched) and Wildcat
   pueblo line houses (pueblo, delegating room layout to KPUEBLO.house).
   Owner's canon rulings (2026-12-05):
     1. Axis is household size/standing: small, common, welloff, hero (welloff: glass panes, painted gables, bigger byres).
     2. Wildcat top tier is 'hero' (horned crest, mammoth ivory T-door frames earned by deeds).
     3. Kradz have wagons & halts only (not a fixed-house place here).
     4. Western Fellgangs: drovers (byre-heavy/felt), passkeepers (low roped roofs, slate weights), coppersmiths (copper roofs).
     5. One storey + loft outside Wildcat, except welloff Blakhed houses may have a full upper storey.
     6. Blakhed trade end in front with the home behind it on one floor.
     7. Trophies (skulls, Labber's helmet) on Wildcat & raiders only, never village houses.
     8. Village head room is fg_hearing (bands keep fg_bigun_hall).
     9. Chimes-Gorge attached settlement uses a scrap-heavier Fellgang style (place: 'chimes'). */
const FGMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=KRAND;
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['small','common','welloff','hero'],CH=['common','welloff'],WH=['welloff','hero'];
 const PLACES=['fowlers','icecutters','blakhed','wildcat','raider','drovers','passkeepers','coppersmiths','chimes'];
 const PUEBLO_TOWNS=['wildcat','skalphorn','kraghoul'];
 const BOXES={
  'fg-hut':{w:6,d:5,h:4.2},'fg-house':{w:9,d:6,h:4.8},'fg-longhouse':{w:15,d:6.5,h:5.2},
  'fg-headhouse':{w:13,d:8,h:5.8},'fg-wc-block':{w:26.4,d:20.2,h:10.2},
  'fg-mod-pueblo-ell':{w:22.8,d:24.8,h:8.9},'fg-mod-pueblo-court':{w:33.2,d:29.8,h:11.2}
 };
 const PARTS={
  /* doors */
  hideCurtain:  {slot:'door',wealth:['small'],tris:90,name:'hide curtain door'},
  rustPlate:    {slot:'door',wealth:['small','common'],tris:140,name:'rusted plate door'},
  whitePlate:   {slot:'door',wealth:ALL,tris:160,name:'white Ancient plate door'},
  plankDoor:    {slot:'door',wealth:CH,tris:150,name:'plank door'},
  doublePlate:  {slot:'door',wealth:CH,tris:220,name:'double plate byre door'},
  /* windows */
  winNone:      {slot:'window',wealth:ALL,tris:0,name:'no window'},
  parchment:    {slot:'window',wealth:['small','common'],tris:70,name:'sailwort parchment window'},
  visorSlit:    {slot:'window',wealth:ALL,tris:90,name:'visor-glass slit'},
  plateShutter: {slot:'window',wealth:CH,tris:120,name:'plate shutter window'},
  salvageGlass: {slot:'window',wealth:['welloff','hero'],tris:140,name:'salvage glass pane'},
  /* roofs */
  gable:        {slot:'roof',wealth:ALL,tris:420,name:'gabled turf roof'},
  halfhip:      {slot:'roof',wealth:ALL,tris:440,name:'half-hip turf roof'},
  hip:          {slot:'roof',wealth:['small','common'],tris:420,name:'hipped turf roof'},
  black:        {slot:'roof',wealth:['small','common'],tris:460,name:'roped blackhouse roof'},
  bow:          {slot:'roof',wealth:CH,tris:500,name:'bow-sided turf roof'},
  twin:         {slot:'roof',wealth:CH,tris:580,name:'twin-ridge turf roof'},
  copper:       {slot:'roof',wealth:ALL,tris:480,place:['coppersmiths'],name:'cold-hammered copper roof'},
  flatPueblo:   {slot:'roof',wealth:ALL,tris:260,pueblo:true,name:'pueblo terrace roof'},
  /* ridge tops */
  hood:         {slot:'top',wealth:ALL,tris:120,name:'smoke hood'},
  louvre:       {slot:'top',wealth:CH,tris:110,name:'ridge louvre'},
  stack:        {slot:'top',wealth:CH,tris:180,name:'gable chimney stack'},
  spiked:       {slot:'top',wealth:ALL,tris:140,name:'spiked ridge'},
  fanBlade:     {slot:'top',wealth:ALL,tris:150,name:'fan-blade ridge sheet'},
  skull:        {slot:'top',wealth:ALL,tris:180,raider:true,name:'aurochs skull crest'},
  /* gables */
  drystone:     {slot:'gable',wealth:ALL,tris:160,name:'drystone gable'},
  paintedTimber:{slot:'gable',wealth:['welloff','common'],tris:220,name:'painted timber gable'},
  plateFaced:   {slot:'gable',wealth:ALL,tris:190,name:'plate-faced gable'},
  spikedGable:  {slot:'gable',wealth:ALL,tris:200,name:'spiked gable'},
  /* end additions */
  addNone:      {slot:'add',wealth:ALL,tris:0,name:'no addition'},
  outshot:      {slot:'add',wealth:ALL,tris:340,name:'croft outshot'},
  beehive:      {slot:'add',wealth:ALL,tris:380,name:'beehive stone cell'},
  lean:         {slot:'add',wealth:CH,tris:300,name:'plate lean-to'},
  container:    {slot:'add',wealth:CH,tris:360,name:'half-buried container store'},
  peat:         {slot:'add',wealth:['small','common'],tris:140,name:'stacked peat bank'},
  /* front */
  frontNone:    {slot:'front',wealth:ALL,tris:0,name:'flush front'},
  cab:          {slot:'front',wealth:CH,tris:380,name:'wreck cab porch'},
  porch:        {slot:'front',wealth:['welloff'],tris:420,name:'fir-post turf porch'},
  hideAwn:      {slot:'front',wealth:['small','common'],tris:120,name:'hide awning on poles'},
  plateHood:    {slot:'front',wealth:ALL,tris:140,name:'salvage plate door hood'},
  /* dress (non-literate: painted clan marks, tally bars, rope badges — no English text) */
  slogan:       {slot:'dress',wealth:ALL,tris:80,name:'painted tally & clan board'},
  mark:         {slot:'dress',wealth:ALL,tris:70,name:'family mark plate'},
  ropeCoil:     {slot:'dress',wealth:ALL,tris:60,name:'rope coil badge'},
  lobeliaCan:   {slot:'dress',wealth:ALL,tris:75,name:'lantern-lobelia can'},
  rustPatch:    {slot:'dress',wealth:ALL,tris:60,name:'rusted salvage patches'},
  copperPatch:  {slot:'dress',wealth:ALL,tris:70,name:'verdigris copper patches'},
  trophy:       {slot:'dress',wealth:ALL,tris:130,raider:true,name:'raider skull/helmet trophy'},
  /* pueblo slots (Wildcat, Skalphorn & Kraghoul Fellgang-Kimr raider pueblos) */
  faceStone:    {slot:'pfacing',wealth:ALL,tris:200,pueblo:true,name:'drystone pueblo facing'},
  faceEarth:    {slot:'pfacing',wealth:ALL,tris:180,pueblo:true,name:'rammed-earth pueblo facing'},
  faceBasalt:   {slot:'pfacing',wealth:ALL,tris:210,pueblo:true,name:'Kraghoul dark basalt-and-scrap facing'},
  faceTin:      {slot:'pfacing',wealth:ALL,tris:210,pueblo:true,name:'corrugated tin facing'},
  facePlate:    {slot:'pfacing',wealth:ALL,tris:220,pueblo:true,name:'white Ancient plate facing'},
  faceCar:      {slot:'pfacing',wealth:ALL,tris:240,pueblo:true,name:'cut-open car shell & container facing'},
  vigaFir:      {slot:'pviga',wealth:ALL,tris:90,pueblo:true,name:'bell-fir vigas'},
  vigaRail:     {slot:'pviga',wealth:ALL,tris:100,pueblo:true,name:'scrap rail vigas'},
  vigaBone:     {slot:'pviga',wealth:ALL,tris:130,pueblo:true,name:'Kimr-kin mammoth bone vigas'},
  paraPlain:    {slot:'ppara',wealth:ALL,tris:120,pueblo:true,name:'plain stone parapet'},
  paraSheet:    {slot:'ppara',wealth:ALL,tris:140,pueblo:true,name:'sheet-capped parapet'},
  paraRibs:     {slot:'ppara',wealth:ALL,tris:190,pueblo:true,raider:true,name:'upright mammoth-rib parapet'},
  paraSkull:    {slot:'ppara',wealth:['hero'],tris:220,pueblo:true,raider:true,name:'horned skull parapet crest'},
  tdoorPlank:   {slot:'ptdoor',wealth:ALL,tris:110,pueblo:true,name:'plank T-door'},
  tdoorPlate:   {slot:'ptdoor',wealth:ALL,tris:130,pueblo:true,name:'plate T-door'},
  tdoorIvory:   {slot:'ptdoor',wealth:['hero'],tris:220,pueblo:true,name:'mammoth ivory T-door frame'}
 };

 const WEALTH={
  small:{box:'fg-hut',frame:[['hut',6],['cell',4]],
   door:[['hideCurtain',4],['rustPlate',4],['whitePlate',2]],
   win:[['parchment',4],['visorSlit',4],['winNone',2]],
   roof:[['gable',4],['black',3],['halfhip',2],['hip',2]],
   top:[['hood',5],['spiked',3],['fanBlade',2]],
   gable:[['drystone',6],['plateFaced',3],['spikedGable',2]],
   add:[['addNone',4],['peat',3],['beehive',2],['outshot',2]],
   front:[['frontNone',5],['hideAwn',3],['plateHood',2]],
   dress:[['slogan',4],['mark',3],['rustPatch',3],['lobeliaCan',2],['ropeCoil',2]]},
  common:{box:'fg-longhouse',frame:[['house',4],['long',4],['double',2],['burst',2]],
   door:[['whitePlate',4],['plankDoor',3],['rustPlate',3]],
   win:[['visorSlit',4],['plateShutter',3],['parchment',3]],
   roof:[['gable',4],['halfhip',3],['bow',2],['black',2],['twin',2]],
   top:[['hood',4],['louvre',3],['stack',3],['fanBlade',2],['spiked',2]],
   gable:[['drystone',4],['plateFaced',3],['paintedTimber',2],['spikedGable',2]],
   add:[['addNone',3],['outshot',3],['lean',2],['container',2],['beehive',2],['peat',2]],
   front:[['frontNone',4],['cab',2],['hideAwn',2],['plateHood',3]],
   dress:[['slogan',4],['mark',3],['lobeliaCan',3],['ropeCoil',2],['rustPatch',2],['copperPatch',1]]},
  welloff:{box:'fg-headhouse',frame:[['porched',4],['burst',3],['double',2],['long',3]],
   door:[['whitePlate',5],['plankDoor',4]],
   win:[['salvageGlass',6],['plateShutter',2],['visorSlit',2]],
   roof:[['gable',4],['halfhip',3],['bow',2],['twin',2]],
   top:[['stack',4],['louvre',3],['hood',3],['fanBlade',2]],
   gable:[['paintedTimber',5],['plateFaced',3],['drystone',2]],
   add:[['addNone',3],['outshot',3],['beehive',2],['container',2],['lean',2]],
   front:[['porch',4],['cab',2],['plateHood',3],['frontNone',2]],
   dress:[['slogan',4],['mark',4],['lobeliaCan',3],['copperPatch',2],['ropeCoil',2]]},
  hero:{box:'fg-wc-block',frame:[['pueblo',1]],
   door:[['whitePlate',1]],win:[['salvageGlass',5],['visorSlit',5]],roof:[['flatPueblo',1]],
   top:[['skull',6],['spiked',4]],gable:[['plateFaced',1]],add:[['addNone',1]],front:[['frontNone',1]],
   dress:[['trophy',5],['slogan',4],['mark',3]]}
 };
 const CAP={small:5000,common:11000,welloff:13000,hero:9500};
 const FRAME_TRIS={small:1200,common:2600,welloff:3400,hero:2100};

 /* ---------------------------------------------------------------- frame */
 function frameOf(seed,standing,kind,o){o=o||{};const M=WEALTH[standing];
  const rawPlace=o.place;
  const town=o.town&&PUEBLO_TOWNS.indexOf(o.town)>=0?o.town:(rawPlace==='skalphorn'||rawPlace==='kraghoul'?rawPlace:'wildcat');
  const place=(rawPlace==='skalphorn'||rawPlace==='kraghoul')?'wildcat':(rawPlace&&PLACES.indexOf(rawPlace)>=0?rawPlace:(standing==='hero'?'wildcat':'fowlers'));
  if(place==='wildcat')kind='pueblo';
  else if(kind==='pueblo')kind=standing==='small'?'hut':'house';
  const boxKey=o.box&&BOXES[o.box]?o.box:(kind==='pueblo'?'fg-wc-block':kind==='long'?'fg-longhouse':kind==='house'?'fg-house':M.box);
  const box=BOXES[boxKey];
  const fall=o.fall==null?(u(seed,'fall',1)<.5?-1:1):(o.fall<0?-1:1);
  if(kind==='pueblo'){
   const pShape=o.pShape||(boxKey==='fg-mod-pueblo-ell'?'L':boxKey==='fg-mod-pueblo-court'?(u(seed,'pshape',1)<.55?'U':'rect'):
    (standing==='small'?'line':standing==='common'?pickW(seed,'pshape',[['line',6],['L',4]]):standing==='welloff'?pickW(seed,'pshape',[['L',5],['U',5]]):pickW(seed,'pshape',[['line',5],['U',3],['rect',2]])));
   const storeys=boxKey==='fg-mod-pueblo-court'?(standing==='hero'?4:irng(seed,'pst',3,4)):boxKey==='fg-mod-pueblo-ell'?3:(standing==='small'?2:standing==='hero'?3:irng(seed,'pst',2,3));
   const cols=pShape==='line'?(boxKey==='fg-wc-block'?irng(seed,'pcols',5,6):standing==='small'?2:irng(seed,'pcols',3,5)):irng(seed,'pcols',2,3);
   const world=((seed^0x3a91c5)>>>0)||1,pid='fgp-'+town+'-'+standing+'-'+(seed>>>0);
   const sp={id:pid,world,shape:pShape,maxStoreys:storeys,ragged:.12,people:2.4,popMax:600,hero:standing==='hero',kivas:{great:[],small:0}};
   if(pShape==='line'){sp.segs=cols;sp.rows=standing==='small'?2:3;sp.yard=5;}
   else if(pShape==='L'){sp.pw=irng(seed,'ppw',10,12);sp.pd=irng(seed,'ppd',9,11);sp.rows=3;sp.sideRows=2;if(u(seed,'pkv',2)<.45)sp.kivas={great:[],small:1,smallR:2.5};}
   else if(pShape==='U'){sp.pw=irng(seed,'ppw',12,14);sp.pd=irng(seed,'ppd',10,12);sp.rows=3;sp.sideRows=2;sp.kivas={great:[],small:1,smallR:2.6};}
   else{sp.pw=irng(seed,'ppw',12,14);sp.pd=irng(seed,'ppd',10,12);sp.rows=3;sp.sideRows=2;sp.frontRows=1;sp.kivas={great:[],small:1,smallR:2.6};}
   const giantGate=(town==='kraghoul'||town==='skalphorn')&&(standing==='welloff'||standing==='hero')&&u(seed,'giant',3)<.6;
   return{lot:{w:box.w,d:box.d},frame:{kind:'pueblo',place,town,pShape,puebloSpec:sp,giantGate,boxKey,box,
    w:r2(box.w*.88),d:r2(box.d*.88),H:r2(storeys*2.3+1.4),
    wh:2.6,th:.5,storeys,cols,fall,rooms:['pueblo'],xwalls:[],loft:null,byre:null,trade:false}};}
  const wf=rng(seed,'wf',.74,.96),df=rng(seed,'df',.76,.96),hf=rng(seed,'hf',.8,.96);
  const w=r2(box.w*wf),d=r2(box.d*df),H=r2(box.h*hf),th=kind==='hut'?.6:.7;
  /* welloff Blakhed houses may have a full upper storey (owner Q5) */
  const upper=standing==='welloff'&&place==='blakhed'&&kind!=='long'&&u(seed,'upper',2)<.45;
  const storeys=upper?2:1,wh=upper?4.4:r2(Math.min(2.3,H*.5));
  const byreEnd=fall<0?'W':'E';
  const isTrade=place==='blakhed'&&kind!=='hut'&&kind!=='cell'&&!upper&&u(seed,'trade',3)<.4;
  let rooms,xwalls=[],loft=null,byre=null;
  if(kind==='hut'){rooms=['fg_hut'];}
  else if(kind==='cell'){rooms=['fg_hut','store'];xwalls=[r2(w*.22)];}
  else if(kind==='long'){
   byre=byreEnd;const bFrac=standing==='welloff'?.44:.36; /* welloff: bigger byre (owner Q1) */
   const bs=byre==='W'?-1:1,xwByre=r2(bs*(w/2-w*bFrac));
   const xwMid=r2(-bs*(w*.12));
   rooms=byre==='W'?['fg_byre','fg_hearth','fg_inner']:['fg_inner','fg_hearth','fg_byre'];
   xwalls=[Math.min(xwByre,xwMid),Math.max(xwByre,xwMid)];
   loft={over:'fg_inner',end:byre==='W'?'E':'W'};
  }else if(isTrade){
   rooms=['fg_trade','fg_hearth','fg_inner'];xwalls=[r2(-w*.18),r2(w*.18)];loft={over:'fg_inner',end:'E'};
  }else if(standing==='welloff'){
   rooms=upper?['fg_hearing','fg_hearth']:['fg_hearing','fg_hearth','fg_inner'];
   xwalls=upper?[0]:[r2(-w*.16),r2(w*.2)];
   loft=upper?null:{over:'fg_inner',end:'E'};
  }else{
   rooms=['fg_hearth','fg_inner'];xwalls=[r2(w*.08)];loft={over:'fg_inner',end:'E'};
  }
  return{lot:{w:box.w,d:box.d},frame:{kind,place,boxKey,box,w,d,H,wh,th,storeys,upper,fall,byre,trade:isTrade,rooms,xwalls,loft}};}

 /* ---------------------------------------------------------------- style */
 function styleOf(seed,standing,F,o){o=o||{};const M=WEALTH[standing],S={};
  const pl=F.place,raider=pl==='wildcat'||pl==='raider';
  S.place=pl;S.raider=raider;
  S.turf=pl==='coppersmiths'?'copper':pl==='chimes'?'scrap':pickW(seed,'turf',[['mossy',4],['patchy',4],['lush',2]]);
  const okW=list=>{const f=list.filter(e=>PARTS[e[0]]&&PARTS[e[0]].wealth.indexOf(standing)>=0);return f.length?f:null;};
  /* door, window, roof adjusted by place character, filtered by standing */
  const doors=(pl==='chimes'&&okW([['whitePlate',5],['rustPlate',5]]))||M.door;
  S.door=pickW(seed,'door',doors);
  S.win=pickW(seed,'win',M.win);
  if(F.kind==='pueblo'){S.roof='flatPueblo';}
  else if(pl==='coppersmiths'){S.roof=u(seed,'copRoof',1)<.75?'copper':pickW(seed,'roof',M.roof);}
  else if(pl==='passkeepers'){S.roof=pickW(seed,'roofPK',okW([['black',6],['halfhip',4]])||M.roof);}
  else if(F.kind==='double'){S.roof='twin';}
  else{S.roof=pickW(seed,'roof',M.roof);}
  const tops=raider?M.top.concat([['skull',4]]):M.top;
  S.top=pickW(seed,'top',tops);
  S.gable=pl==='chimes'?pickW(seed,'gabC',okW([['plateFaced',6],['spikedGable',4]])||M.gable):pickW(seed,'gable',M.gable);
  S.add=F.kind==='pueblo'?'addNone':pl==='chimes'?pickW(seed,'addC',okW([['container',4],['lean',4],['addNone',2]])||M.add):pickW(seed,'add',M.add);
  S.front=F.kind==='porched'?'porch':F.kind==='pueblo'?'frontNone':pickW(seed,'front',M.front);
  const dpool=raider?M.dress.concat([['trophy',4]]):pl==='coppersmiths'?M.dress.concat([['copperPatch',5]]):M.dress;
  S.dress=[pickW(seed,'dress.0',dpool)];
  if(standing!=='small'){const d2=pickW(seed,'dress.1',dpool.filter(e=>e[0]!==S.dress[0]));if(d2)S.dress.push(d2);}
  /* pueblo slots (Wildcat, Skalphorn, Kraghoul) */
  if(F.kind==='pueblo'){
   const tw=F.town||'wildcat';
   const fMenu=tw==='kraghoul'?[['faceBasalt',5],['faceStone',2],['faceTin',1],['facePlate',2]]:
    tw==='skalphorn'?[['faceStone',4],['facePlate',3],['faceBasalt',2],['faceTin',1]]:
    [['faceStone',2],['faceEarth',2],['faceTin',2],['facePlate',2],['faceCar',2]];
   const vMenu=tw==='kraghoul'?[['vigaBone',6],['vigaFir',2],['vigaRail',2]]:
    tw==='skalphorn'?[['vigaFir',4],['vigaRail',3],['vigaBone',3]]:
    [['vigaFir',4],['vigaRail',4],['vigaBone',2]];
   const pMenu=tw==='kraghoul'?[['paraRibs',6],['paraPlain',2],['paraSheet',2]]:
    [['paraPlain',4],['paraSheet',4],['paraRibs',2]];
   S.town=tw;
   S.pfacing=pickW(seed,'pfacing',fMenu);
   S.pviga=pickW(seed,'pviga',vMenu);
   S.ppara=standing==='hero'?'paraSkull':pickW(seed,'ppara',pMenu);
   S.ptdoor=standing==='hero'?'tdoorIvory':pickW(seed,'ptdoor',[['tdoorPlank',5],['tdoorPlate',5]]);}
  return S;}

 /* ---------------------------------------------------------------- fill */
 function fill(seed,standing,F,S){const slots={};
  if(F.kind==='pueblo'){
   slots['F.door']=S.door;slots['F.win.0']=S.win;slots['R0.roof']='flatPueblo';slots['R0.top']=S.top;
   slots['P.facing']=S.pfacing;slots['P.viga']=S.pviga;slots['P.parapet']=S.ppara;slots['P.tdoor']=S.ptdoor;
   S.dress.forEach((d,i)=>{slots['D.'+i]=d;});return slots;}
  slots['F.door']=S.door;
  if(F.kind==='long'){slots['B.door']=S.door;slots['F.byreDoor']='doublePlate';}
  const nWin=F.kind==='hut'?1:F.kind==='long'?3:2;
  for(let i=0;i<nWin;i++)slots['F.win.'+i]=S.win;
  slots['R0.roof']=S.roof;slots['R0.top']=S.top;
  slots['G.W']=S.gable;slots['G.E']=S.gable;
  if(S.add!=='addNone')slots['A.'+(F.byre==='E'?'W':'E')]=S.add;
  slots['F.front']=S.front;
  S.dress.forEach((d,i)=>{slots['D.'+i]=d;});
  return slots;}

 /* ---------------------------------------------------------------- need, tris, interior (F-M1b) */
 const needOf=H=>({w:H.frame.w,d:H.frame.d,h:H.frame.H});
 const extraTris=H=>(H.frame.xwalls.length*180)+(H.frame.loft?240:0)+(H.frame.upper?420:0);

 /* explicit-room interior (sets/fellgang.js kinds: fg_hut, fg_hearth, fg_inner, fg_byre, fg_loft, fg_trade, fg_hearing) */
 const IXW={small:.2,common:.5,welloff:.8,hero:.85};
 function interior(H){const F=H.frame,S=H.style,key='fg-mod-'+H.wealth+'@'+H.seed;
  if(F.kind==='pueblo'){
   return{key,set:'fellgang-mod',name:'Raider pueblo ('+(F.town||'wildcat')+', '+H.wealth+')',culture:'fellgang',wealth:IXW[H.wealth],
    types:['dwelling-multi'],lot:[H.lot.w,H.lot.d],bodies:[],rooms:[],
    pueblo:{town:F.town||'wildcat',shape:F.pShape||'line',cols:F.cols,storeys:F.storeys,giantGate:!!F.giantGate},
    units:1,residence:true,house:H.id,note:'Fellgang-Kimr raider pueblo ('+(F.town||'wildcat')+'): furnished by KPUEBLO.furnish'};}
  const iw=r2(F.w-2*F.th),id=r2(F.d-2*F.th),x0=r3(-iw/2),x1=r3(iw/2),z0=r3(-id/2),z1=r3(id/2);
  const xs=[x0].concat(F.xwalls.map(x=>r3(Math.max(x0+1.4,Math.min(x1-1.4,x))))).concat([x1]);
  const rooms=[],rh=r2(Math.min(2.4,F.upper?2.2:F.wh));
  const doorAt=[];
  for(let i=0;i<F.rooms.length;i++){
   const xa=xs[i],xb=xs[i+1],cx=r3((xa+xb)/2),rw=r3(xb-xa);
   const r={id:'r'+i,kind:F.rooms[i],level:0,y:0,h:rh,poly:rect(rw,id,cx,0),doors:[]};
   /* street door on the hearth / hut / trade / hearing room */
   if(i===0||(F.rooms[i]==='fg_hearth'&&F.rooms[0]==='fg_byre')){
    const d={at:[cx,z1],w:1.0,to:'street'};r.doors.push(d);doorAt.push(d);}
   if(F.rooms[i]==='fg_byre'){const d={at:[cx,z1],w:1.3,to:'street'};r.doors.push(d);doorAt.push(d);}
   if(i>0){const zd=r3(z1-.65);r.doors.push({at:[xa,zd],w:.9,to:'r'+(i-1)});rooms[i-1].doors.push({at:[xa,zd],w:.9,to:'r'+i});}
   rooms.push(r);}
  /* loft room over its end room, ladder inside that room */
  let ladder=null;
  if(F.loft){const endR=rooms[F.loft.end==='W'?0:rooms.length-1];
   const ex=endR.poly.map(p=>p[0]),lx0=Math.min(...ex),lx1=Math.max(...ex),lcx=r3((lx0+lx1)/2),lw=r3(lx1-lx0),ld=r3(Math.min(id,2.2));
   const ly=r2(Math.min(2.1,rh-.1));
   rooms.push({id:'loft',kind:'fg_loft',level:1,y:ly,h:1.7,poly:rect(lw,ld,lcx,r3(z0+ld/2)),doors:[{at:[lcx,r3(z0+ld)],w:.8,to:endR.id}]});
   ladder={from:endR.id,to:'loft',at:[lcx,r3(z0+ld+.3)],y0:0,y1:ly};}
  /* welloff Blakhed upper storey (owner Q5) */
  if(F.upper){const uy=r2(rh+.25);
   rooms.push({id:'upper0',kind:'fg_inner',level:1,y:uy,h:2.2,poly:rect(iw,id,0,0),doors:[{at:[0,z0],w:.9,to:'r0'}]});
   ladder={from:'r0',to:'upper0',at:[0,r3(z0+.3)],y0:0,y1:uy};}
  return{key,set:'fellgang-mod',name:'Modular Fellgang '+F.kind+' ('+H.wealth+', '+F.place+')',culture:'fellgang',wealth:IXW[H.wealth],
   types:F.trade?['single-family dwelling','market/shop']:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies:[],rooms,ladder,units:1,residence:true,house:H.id,
   note:'explicit rooms from FGMOD: '+F.kind+', '+F.place+', '+F.rooms.join('+')};}

 /* ---------------------------------------------------------------- rules */
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.door'||k==='B.door'||k==='F.byreDoor')return p.slot!=='door';
   if(k.startsWith('F.win.'))return p.slot!=='window';
   if(k.endsWith('.roof'))return p.slot!=='roof';if(k.endsWith('.top'))return p.slot!=='top';
   if(k.startsWith('G.'))return p.slot!=='gable';if(k.startsWith('A.'))return p.slot!=='add';
   if(k==='F.front')return p.slot!=='front';if(k.startsWith('D.'))return p.slot!=='dress';
   if(k==='P.facing')return p.slot!=='pfacing';if(k==='P.viga')return p.slot!=='pviga';
   if(k==='P.parapet')return p.slot!=='ppara';if(k==='P.tdoor')return p.slot!=='ptdoor';return true;}),
  'standing':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'byre at low end':H=>{const F=H.frame;if(!F.byre)return[];const want=F.fall<0?'W':'E';return F.byre===want?[]:['byre at '+F.byre+', fall wants '+want];},
  'trophies on raiders only':H=>{const S=H.style;return Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.raider&&!S.raider;});},
  'copper roof on coppersmiths only':H=>H.slots['R0.roof']==='copper'&&H.frame.place!=='coppersmiths'?['copper roof in '+H.frame.place]:[],
  'no porch or cab on small':H=>H.wealth==='small'&&(H.slots['F.front']==='porch'||H.slots['F.front']==='cab')?[H.slots['F.front']+' on small']:[],
  'trade keeps hearth behind':H=>H.frame.trade&&H.frame.rooms.indexOf('fg_hearth')<0?['trade without hearth room']:[],
  'pueblo on wildcat only':H=>H.frame.kind==='pueblo'&&H.frame.place!=='wildcat'?['pueblo in '+H.frame.place]:[],
  'inside box contract':H=>{const F=H.frame,B=F.box,bad=[];if(F.kind==='pueblo')return bad;
   if(F.w<B.w*.65-1e-6||F.w>B.w+1e-6)bad.push('w '+F.w);
   if(F.d<B.d*.65-1e-6||F.d>B.d+1e-6)bad.push('d '+F.d);
   if(F.H<B.h*.75-1e-6||F.H>B.h+1e-6)bad.push('H '+F.H);return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };

 function signature(H){const F=H.frame,S=H['style'],ks=Object.keys(H.slots).sort();
  return[H.wealth,F.town||F.place,F.kind,F.pShape||'',F.storeys,F.byre||'',F.trade?'T':'',F.giantGate?'G':'',S.turf].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'FGMOD',idPrefix:'fgmod-',defaultWealth:'common',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{PLACES,PUEBLO_TOWNS,BOXES,interior});
})();
if(typeof module!=='undefined')module.exports=FGMOD;
