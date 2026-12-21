/* ================================================================= QIBLAI: modular houses, the record (kits/qiblai/PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot.
   Spec on core/modhouse (KMODHOUSE.create): Qiblai's Tibetan cubes with crisp flush facades (only the rich house's jharokha
   projects), plumb window columns, one window family per house, party-wall row runs sharing plinth line and storey heights,
   optional spoke colour (o.sp: 0-7 from QSPOKE, else lay white wash), small gilt roof ornament on rich houses only, a shrine
   room in every middle and rich house (shrine niche in every poor house), and some poor ground storeys kept as a stable/byre.
     QMOD.house({id, world, wealth, seed, ends, sp, kind, run, drop})
   A slope form (o.drop, QMOD.DROPS; settlements/theodiga/PLAN-PROVINCE.md 2d, as XSMOD 88s and XATMOD 88ob): the house's back steps
   down the slope in one or two undercroft storeys of coursed stone under its street floor, the undercroft's own door (slot U.0.0)
   in the back wall onto the terrace below; a cellar is a low store under grilles, no door. QMOD.takes(wealth) gives each form's
   drop (how far the back's ground stands under the street) and the range of drops it takes.
     QMOD.validate(H)   QMOD.edit(H, delta)   QMOD.signature(H)   QMOD.interior(H)   QMOD.setFit(fn)
   Slot ids: <face>.<storey>.<bay> (F front, E east/+x, W west/-x), F.roof, step.0, top.<n>, F.awn.<bay>. */
const QMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=KRAND;
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 /* ---------------------------------------------------------------- parts catalogue (house vocabulary only: no cumba, rabsel,
    balcony, iwan, jali, dome or gilt crown; jharokha on rich only; small gilt finial/victory banners on rich roofs only) */
 const ALL=['poor','middle','rich'],MR=['middle','rich'];
 const PARTS={
  tib:          {slot:'window',storeys:'any',minBay:1.8,proj:.35,wealth:ALL,tris:225,name:'Tibetan window'},
  tibVal:       {slot:'window',storeys:'any',minBay:1.8,proj:.4,wealth:MR,tris:260,name:'Tibetan window with valance'},
  tibShut:      {slot:'window',storeys:'any',minBay:1.6,proj:.35,wealth:['poor','middle'],tris:220,name:'Tibetan window, shuttered'},
  slit:         {slot:'window',storeys:'ground',minBay:1.0,proj:.15,wealth:['poor'],tris:50,name:'store slit'},
  blank:        {slot:'window',storeys:'ground',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank store wall'},
  jharokha:     {slot:'window',storeys:'upper',minBay:2.5,proj:1.1,bay:true,wealth:['rich'],tris:900,name:'jharokha'},
  door:         {slot:'door',minBay:1.8,proj:.45,wealth:ALL,tris:180,name:'Tibetan door'},
  doorPlain:    {slot:'door',minBay:1.6,proj:.38,wealth:['poor'],tris:150,name:'plain Tibetan door'},
  double:       {slot:'door',minBay:2.4,proj:.45,wealth:['rich'],tris:260,name:'double door'},
  portico:      {slot:'door',minBay:2.5,proj:1.7,rises:'storey',wealth:['rich'],tris:950,name:'portico'},
  shopWin:      {slot:'door',minBay:2.1,proj:.55,wealth:['poor','middle'],tris:300,name:'Tibetan shop window and door'},
  shop:         {slot:'door',minBay:2.2,proj:.75,wealth:['poor','middle'],tris:340,name:'open shop front'},
  parapet:      {slot:'roof',wealth:ALL,tris:220,walk:true,name:'parapet'},
  flagCorner:   {slot:'roof',wealth:MR,tris:300,walk:true,name:'parapet with corner flags'},
  fodder:       {slot:'roof',wealth:['poor'],tris:280,walk:true,name:'parapet with fodder'},
  hut:          {slot:'step',wealth:['poor'],tris:320,name:'roof stair hut'},
  room:         {slot:'step',wealth:MR,tris:520,name:'roof shrine room'},
  room2:        {slot:'step',wealth:['rich'],tris:840,name:'stepped roof rooms'},
  mast:         {slot:'top',wealth:ALL,tris:160,name:'flag mast'},
  flags:        {slot:'top',wealth:ALL,tris:120,name:'prayer flags'},
  woodpile:     {slot:'top',wealth:['poor'],tris:80,name:'firewood stack'},
  planter:      {slot:'top',wealth:MR,tris:100,name:'roof planter'},
  burner:       {slot:'top',wealth:MR,tris:180,name:'incense burner'},
  giltFinial:   {slot:'top',wealth:['rich'],tris:160,name:'gilt roof finials'},
  victoryBanner:{slot:'top',wealth:['rich'],tris:260,name:'corner victory banners'},
  cloth:        {slot:'awn',proj:1.05,wealth:ALL,tris:60,name:'cloth awning'},
  underDoor:    {slot:'under',wealth:ALL,tris:170,name:'undercroft door onto the terrace below'},
  mat:          {slot:'awn',proj:1.0,wealth:['poor'],tris:60,name:'reed mat awning'}
 };

 /* ---------------------------------------------------------------- menus by wealth: shared plinth & storey heights per wealth
    so party-wall runs align their plinth lines and string courses */
 const WEALTH={
  poor:{lot:[7.2,10],W:7.2,D:8.6,Dhill:7.4,back:.15,plinth:.45,plinthKind:'rubble',bays:[3,3],
   hs:[2.8,2.6,2.5],storeys:[[2,6],[3,4]],frame:[['row',1]],
   family:[['tibShut',5],['tib',4]],groundUse:[['living',4],['stable',4],['store',2]],gstore:[['slit',5],['blank',5]],
   door:[['doorPlain',5],['door',3],['shopWin',2],['shop',2]],feature:[['none',1]],
   roof:[['fodder',5],['parapet',4]],step:[['hut',1]],
   top:[['mast',4],['flags',3],['woodpile',3]],ntop:[1,2],
   awn:[['none',5],['mat',3],['cloth',2]],course:[['brown',6],['black',3],['none',2]],
   valance:[['none',6],['ground',3]],valC:[['white',4],['saffron',3],['red',3]],
   trim:[['blue',3],['red',3],['turquoise',2],['green',2]]},
  middle:{lot:[9,12],W:9.0,Wcorner:7.8,D:10.6,Dhill:8.6,back:.15,plinth:.5,plinthKind:'ashlar',bays:[3,3],
   hs:[3.2,3.0,2.9,2.8],storeys:[[3,7],[4,3]],frame:[['row',7],['corner',3]],
   family:[['tibVal',6],['tib',4],['tibShut',2]],groundUse:[['living',1]],gstore:[['blank',1]],
   door:[['door',5],['shopWin',3],['shop',2]],feature:[['none',1]],
   roof:[['parapet',5],['flagCorner',5]],step:[['room',1]],
   top:[['mast',4],['flags',4],['planter',3],['burner',2]],ntop:[1,2],
   awn:[['none',5],['cloth',4]],course:[['black',6],['none',2]],
   valance:[['all',5],['ground',4],['none',1]],valC:[['saffron',4],['white',3],['red',3]],
   trim:[['blue',3],['red',3],['turquoise',3],['green',2]]},
  rich:{lot:[13,16],W:13.0,Wcorner:11.6,D:12.2,Dhill:10.0,back:.15,plinth:.9,plinthKind:'ashlar',bays:[4,5],
   hs:[3.6,3.3,3.2,3.0],storeys:[[3,6],[4,4]],frame:[['row',8],['corner',2]],
   family:[['tibVal',7],['tib',3]],groundUse:[['living',1]],gstore:[['blank',1]],
   door:[['portico',5],['double',4]],feature:[['jharokha',7],['none',2]],
   roof:[['flagCorner',6],['parapet',4]],step:[['room',5],['room2',5]],
   top:[['mast',4],['flags',3],['burner',3],['planter',2],['giltFinial',4],['victoryBanner',3]],ntop:[1,3],
   awn:[['none',7],['cloth',3]],course:[['black',7],['none',1]],
   valance:[['all',8],['ground',2]],valC:[['saffron',5],['red',3],['white',2]],
   trim:[['blue',3],['red',3],['turquoise',3],['green',2]]}
 };
 const CAP={poor:5000,middle:12000,rich:30000};
 /* a slope form's cap: the house's, and UNDER_CAP for each storey of undercroft or cellar under it (more building, not a richer one) */
 const UNDER_CAP=600;
 const capOf=H=>CAP[H.wealth]+(H.frame.lower?H.frame.lower.length*UNDER_CAP:0);
 const FRAME_TRIS={poor:360,middle:650,rich:1000};

 /* ---------------------------------------------------------------- helpers for ends, batter and storeys */
 function parseEnds(e,kind){
  if(kind==='corner'){const l=e==null||e===true?false:String(e).indexOf('l')>=0;return{l,r:true};}
  if(e==null||e===true)return{l:true,r:true};
  if(typeof e==='object')return{l:!!e.l,r:!!e.r};
  const s=String(e);return{l:s.indexOf('l')>=0,r:s.indexOf('r')>=0};
 }
 /* Qiblai's light batter (89q0 qnBatK): 98 % or 96 % */
 const batK=(w,h,d)=>1-2*h*.025/Math.min(w,d)>.97?.98:.96;

 /* ---------------------------------------------------------------- the hill adaptation (settlements/theodiga/PLAN-PROVINCE.md 2d;
    XSMOD's DROPS, 88s, and XATMOD's, 88ob): a slope house stands on the downhill side of its street, its front and street door at
    the street's level, its back stepping down in undercroft storeys under the main body (never a tall plinth). The undercroft is a
    store or a byre with its own door in the back wall; a cellar is a low store lit by grilles. A slope form is a row house (a
    corner house's street side would hang over the fall) */
 const DROPS={flat:{lower:[]},cellar:{lower:[1.2],cellar:true},one:{lower:[2.8]},'one-tall':{lower:[4.0]},two:{lower:[2.8,2.8]},'two-tall':{lower:[4.0,2.8]}};
 const SILL=.15,UNDER_BACK=.9;
 const dropOf=(wealth,id)=>{const d=DROPS[id];if(!d.lower.length)return 0;return r2(d.lower.reduce((a,b)=>a+b,0)-WEALTH[wealth].plinth+SILL);};
 function takes(wealth){const L=Object.keys(DROPS).map(id=>[id,dropOf(wealth,id)]).sort((a,b)=>a[1]-b[1]),o={};
  L.forEach((e,i)=>{o[e[0]]={drop:e[1],take:[e[1],i+1<L.length?L[i+1][1]:r2(e[1]+1.6)],undercrofts:DROPS[e[0]].cellar?0:DROPS[e[0]].lower.length};});return o;}
 function addDrop(F,wealth,dk){const lower=DROPS[dk].lower;
  F.dropKind=dk;F.lower=lower.slice();F.nd=DROPS[dk].cellar?0:lower.length;F.cellar=!!DROPS[dk].cellar;F.drop=dropOf(wealth,dk);
  F.yU=lower.length?r2(F.plinth-lower.reduce((a,b)=>a+b,0)):F.plinth;}
 /* the undercroft's back door: under the main body's middle, or the bay beside it on an even row */
 function underDoorX(F){return r3(F.cx+(F.bays%2?0:-F.bayW/2));}

 /* ---------------------------------------------------------------- frame: dimensions, party walls, faces and shared run heights */
 function frameOf(seed,wealth,kind,o){o=o||{};const M=WEALTH[wealth];
  const dk=o.drop||'flat';if(!DROPS[dk])throw new Error('QMOD: no drop '+dk);
  if(o.kind&&(o.kind==='row'||(o.kind==='corner'&&wealth!=='poor')))kind=o.kind;
  if(dk!=='flat')kind='row';
  /* an undercroft's back door steps out onto the terrace below: its stoop (0.8 m) stays on the house's lot */
  const backPad=DROPS[dk].lower.length&&!DROPS[dk].cellar?UNDER_BACK:0;
  /* a slope house is shallower (M.Dhill): the steep terrace band leaves about 10 m between a street and the bench below it, and
     its lot shrinks with it (the front's margin kept) */
  const D=dk!=='flat'&&M.Dhill?M.Dhill:M.D;
  const lot={w:M.lot[0],d:r2(M.lot[1]-(M.D-D)+backPad)};
  const ends=parseEnds(o.ends,kind);
  const run=o.run||null;
  const storeys=run&&run.hs?run.hs.length:pickW(seed,'storeys',M.storeys);
  const hs=run&&run.hs?run.hs.slice():M.hs.slice(0,storeys);
  const plinth=run&&run.plinth!=null?r2(run.plinth):M.plinth;
  const endPad=.36;
  let xL=-lot.w/2+(ends.l?endPad:0),xR=lot.w/2-(kind==='corner'?1.2:(ends.r?endPad:0));
  const W=r2(xR-xL),cx=r3((xL+xR)/2);
  const bays=wealth==='poor'&&storeys>=3?2:(kind==='corner'?M.bays[0]:irng(seed,'bays',M.bays[0],M.bays[1]));
  const bayW=r2(W/bays);
  const cz=r2(-lot.d/2+M.back+backPad+D/2);
  const party=[];if(!ends.l)party.push('W');if(!ends.r)party.push('E');
  const sb=wealth==='poor'?1:wealth==='middle'?2:3;
  const faces=[{id:'F',storeys,bays}];
  if(ends.r)faces.push({id:'E',storeys,bays:sb,side:1,street:kind==='corner'});
  if(ends.l)faces.push({id:'W',storeys,bays:sb,side:-1,street:false});
  const stepPart=pickW(seed,'step',M.step);
  const F={kind,W,D,cx,cz,plinth,plinthKind:M.plinthKind,bays,bayW,storeys,hs,ends,party,faces,stepPart};
  addDrop(F,wealth,dk);
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- style: one window family per house, spoke colour, shrine */
 function styleOf(seed,wealth,F,o){o=o||{};const M=WEALTH[wealth],S={};
  S.sp=o.sp!=null?((o.sp|0)%8+8)%8:null;
  S.trim=pickW(seed,'trim',M.trim);
  S.family=pickW(seed,'family',M.family);
  S.valance=S.family==='tibVal'?'all':S.family==='tibShut'?'none':pickW(seed,'valance',M.valance);
  S.valC=pickW(seed,'valC',M.valC);
  S.course=pickW(seed,'course',M.course);
  const doors=M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&(F.kind!=='corner'||e[0]!=='portico'));
  S.door=pickW(seed,'door',doors.length?doors:[M.door[0]]);
  const isShop=S.door==='shop'||S.door==='shopWin';
  S.groundUse=wealth==='poor'&&!isShop?(F.storeys>=3?pickW(seed,'groundUse3',[['stable',6],['store',4]]):pickW(seed,'groundUse',M.groundUse)):isShop?'shop':'living';
  S.gstore=S.groundUse==='stable'||S.groundUse==='store'?pickW(seed,'gstore',M.gstore):null;
  /* door bay: interior bay on rich (for jharokha & portico clearance from party walls), corner-adjacent on corner */
  const n=F.bays;
  if(F.kind==='corner')S.doorBay=1;
  else if(wealth==='rich')S.doorBay=n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?1:n-2);
  else if(isShop)S.doorBay=u(seed,'shopSide',4)<.5?0:n-1;
  else S.doorBay=u(seed,'doorSide',4)<.5?0:Math.min(n-1,Math.floor(n/2));
  /* rich flush-facade exception: jharokha on storey 1 over doorBay, clear of party walls */
  const canJh=wealth==='rich'&&F.storeys>1&&F.bayW>=PARTS.jharokha.minBay&&S.doorBay>0&&S.doorBay<n-1;
  S.feature=canJh?pickW(seed,'feature',M.feature):'none';
  S.roof=pickW(seed,'roof',M.roof);
  S.step=F.stepPart;
  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]);const tops=[];
  for(let i=0;i<nt;i++){const cand=M.top.filter(e=>tops.indexOf(e[0])<0);if(!cand.length)break;tops.push(pickW(seed,'top.'+i,cand));}
  S.top=tops;
  S.awn=pickW(seed,'awn',M.awn);
  S.lit=wealth==='rich';
  S.shrineNiche=wealth==='poor';
  return S;}

 /* ---------------------------------------------------------------- slot filling: plumb columns, flush facade, party walls blank */
 function fill(seed,wealth,F,S){const slots={},n=F.bays;
  const gWin=S.gstore||S.family;
  /* front ground */
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:gWin;
  /* front upper: strict plumb columns, one family per house */
  for(let s=1;s<F.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.family;
  /* rich jharokha on piano nobile (storey 1) over doorBay */
  if(S.feature==='jharokha'&&F.storeys>1)slots['F.1.'+S.doorBay]='jharokha';
  /* open ends (E / W): party faces stay completely blank (no slots) */
  for(const f of F.faces){if(f.id==='F')continue;
   for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++){
    if(f.street&&s===0&&b===f.bays-1&&(S.door==='shop'||S.door==='shopWin'))slots[f.id+'.0.'+b]=S.door;
    else slots[f.id+'.'+s+'.'+b]=s===0?gWin:S.family;}}
  /* roofline, roof step, tops */
  slots['F.roof']=S.roof;
  slots['step.0']=S.step;
  S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  /* the undercroft's back door onto the terrace below (a cellar has grilles, no door) */
  if(F.nd>0)slots['U.0.0']='underDoor';
  /* awnings: over ground doors/windows (not portico, not under jharokha, not on party edge if it would spill) */
  if(S.awn!=='none')for(let b=0;b<n;b++){const g=slots['F.0.'+b];if(g==='portico')continue;
   if(F.storeys>1&&slots['F.1.'+b]==='jharokha')continue;
   if(g==='shop'||g==='shopWin'||g==='door'||g==='doorPlain'||g==='double')slots['F.awn.'+b]=S.awn;}
  return slots;}

 /* ---------------------------------------------------------------- lot need & extra triangles */
 function needOf(H){const F=H.frame,S=H.style;let front=0,right=0;
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||p.proj==null)continue;
   if(k[0]==='F')front=Math.max(front,p.proj);
   else if(k[0]==='E')right=Math.max(right,p.proj);}
  if(H.slots['F.0.'+S.doorBay]==='portico')front=Math.max(front,1.6+Math.max(2,Math.round(F.plinth/.17))*.34+.2);
  else if(F.plinth>=.4)front=Math.max(front,.45);
  return{front:r2(front),right:r2(right),w:r2(F.W),d:r2(F.D)};}
 const extraTris=H=>{const S=H.style,F=H.frame;return(S.course!=='none'?60*(F.storeys-1):0)+(F.lower?F.lower.length*(FRAME_TRIS[H.wealth]+40):0);};

 /* ---------------------------------------------------------------- storeys & interior (Q-M1b / Q-M4)
    One INSET body on the stack's top plan (with Qiblai's batter qnBatK), plus the roof step(s) as upper levels flush with the
    back wall (z0) so the planner's stair/ladder from below lands inside the roof room. E.fits(item) picks the first candidate
    x-position along the back wall that plans clean with no warnings or unreached rooms. */
 const WALL_T={poor:.35,middle:.4,rich:.45},SLAB=.25,IXW={poor:.25,middle:.5,rich:.8};
 const DOOR_W={door:1.05,doorPlain:1.0,double:1.5,portico:1.5,shopWin:1.0,shop:1.1};
 function storeysOf(F){const S=[];let y=F.plinth,w=F.W,d=F.D;
  for(let i=0;i<F.storeys;i++){const h=F.hs[i],k=batK(w,h,d);S.push({cx:F.cx,cz:F.cz,y,h,w,d,k});y+=h;w*=k;d*=k;}
  return S;}
 function bayX(st,n,b){const t=.9+.6,f=1-(1-st.k)*t/st.h,wt=st.w*f,bw=wt/n;return{x:st.cx-wt/2+bw*(b+.5),bw};}

 function programOf(H,ST,shop){const F=H.frame,S=H.style,ix=(name,k)=>u(R.hash(H.world|0,H.seed),'ix.'+name,k||0),pick=(name,L)=>L[Math.min(L.length-1,Math.floor(ix(name)*L.length))];
  const P=[];
  for(let i=0;i<F.storeys;i++){let L;
   if(H.wealth==='poor'){
    if(i===0){
     if(shop)L=['shop','store'];
     else if(S.groundUse==='stable')L=['stable','store'];
     else if(S.groundUse==='store')L=['store','living'];
     else L=pick('g',[['living','kitchen'],['cottage','store']]);
    }else if(i===1)L=(shop||S.groundUse==='stable'||S.groundUse==='store')?['cottage']:pick('u1',[['bedroom','store'],['bedroom']]);
    else L=['bedroom','store'];
   }else if(H.wealth==='middle'){
    if(i===0)L=shop?['shop','kitchen']:pick('g',[['living','kitchen'],['living','kitchen','store']]);
    else if(i===1)L=shop?['cottage','store']:pick('u1',[['bedroom','bedroom'],['bedroom','study']]);
    else L=pick('u'+i,[['bedroom','store'],['study','bedroom']]);
   }else{
    if(i===0)L=pick('g',[['hall','kitchen','store'],['living','kitchen','store']]);
    else if(i===1)L=pick('u1',[['living','bedroom','study'],['audience','bedroom']]);
    else L=pick('u'+i,[['bedroom','study'],['bedroom','bedroom']]);
   }
   P.push(L);}
  return P;}

 /* roof step candidates along the back wall (z-): centre, back-left, back-right, each flush with z0 */
 function stepSpecs(H,g){const w=g.w,d=g.d,S=H.style;
  if(S.step==='hut')return[{w:r2(Math.min(w-.4,4.2)),d:r2(Math.min(d*.42,3.0)),h:2.3,prog:['store']}];
  if(S.step==='room2'&&H.frame.storeys<=3)return[
   {w:r2(Math.min(w-.6,Math.max(4.8,w*.58))),d:r2(Math.min(d*.48,4.8)),h:2.7,prog:['bedroom']},
   {w:r2(Math.min(w-1.0,Math.max(4.4,w*.46))),d:r2(Math.min(d*.42,4.2)),h:2.5,prog:['shrine']}];
  return[{w:r2(Math.min(w-.5,Math.max(4.4,w*.56))),d:r2(Math.min(d*.44,4.4)),h:2.5,prog:['shrine']}];}

 function placeStep(g,sp,mode){const x0=g.cx-g.w/2,x1=g.cx+g.w/2,z0=g.cz-g.d/2;
  const cx=mode==='L'?x0+sp.w/2:mode==='R'?x1-sp.w/2:g.cx;
  const cz=z0+sp.d/2;
  return{cx:r3(cx),cz:r3(cz),w:sp.w,d:sp.d,h:sp.h,door:[r3(cx),r3(cz+sp.d/2)],ry:0,mode,prog:sp.prog};}

 function interior(H,E){const F=H.frame,S=H.style,ST=storeysOf(F),top=ST[ST.length-1],t=WALL_T[H.wealth];
  const g={w:r2(top.w*top.k),d:r2(top.d*top.k),cx:F.cx,cz:F.cz};
  const x0=g.cx-g.w/2+.6,x1=g.cx+g.w/2-.6;
  const dk='F.0.'+S.doorBay,dPart=H.slots[dk]||'door',bx=bayX(ST[0],F.bays,S.doorBay);
  const shop=dPart==='shop'||dPart==='shopWin';
  const dw=DOOR_W[dPart]||1.05,dx=r2(Math.max(x0+dw/2-.2,Math.min(x1-dw/2+.2,bx.x)));
  const doors=[{at:[dx,r3(g.cz+g.d/2)],w:dw}];
  if(F.kind==='corner'&&shop){const ef=F.faces.find(q=>q.id==='E');
   if(ef){const dz=r2(Math.max(g.cz-g.d/2+.8,Math.min(g.cz+g.d/2-.8,g.cz+g.d/2-1.4)));doors.push({at:[r3(g.cx+g.w/2),dz],w:1.0});}}
  const baseLevels=ST.map((s,i)=>({h:r2(i+1<ST.length?ST[i+1].y-s.y-SLAB:s.h)}));
  const baseProg=programOf(H,ST,shop);
  const TS=ST[ST.length-1],roofY=r3(TS.y+TS.h+.3);
  const bodies=[{id:'house',poly:rect(g.w,g.d,g.cx,g.cz),y:F.plinth,levels:baseLevels.slice(),wall:t,slab:SLAB,roof:'flat',inset:true,
   doors,program:baseProg.slice()}];
  /* the undercroft (a slope form): a store under the main body, its door in the back wall onto the terrace below; a cellar is
     solid (no room). Its own body under the house's, which keeps index 0 (the roof step's rule reads it) */
  if(F.nd>0){const z0=F.cz-F.D/2;
   bodies.push({id:'under',poly:rect(F.W,F.D,F.cx,F.cz),y:F.yU,levels:F.lower.map(hh=>({h:r3(hh-SLAB)})),wall:t,slab:SLAB,roof:'flat',inset:false,
    doors:[{at:[underDoorX(F),r3(z0)],w:1.05}],program:F.nd>1?[[H.wealth==='poor'?'stable':'store','store'],['store']]:[[H.wealth==='poor'?'stable':'store','store']]});}
  /* a slope form's key names its form: the hollow pass caches a plan by key (69e VHOLLOW.plans), and a slope house is shallower
     than the flat house of its seed (M.Dhill), so a shared key drew the flat house's stair and floors a metre out of its back wall
     (the owner, 2026-12-17, Theodiga: "these stairs dont go anywhere") */
  const key='qb_mod_'+H.wealth+'@'+H.seed+(F.dropKind&&F.dropKind!=='flat'?'~'+F.dropKind:'');
  const item={key,set:'qiblai-mod',name:'Modular house, '+H.wealth+' ('+F.kind+')',culture:'qiblai',wealth:IXW[H.wealth],
   types:shop?['single-family dwelling','market/shop']:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id,shrineNiche:!!S.shrineNiche,
   steps:[],roofDeck:null,
   note:'made from the record (QMOD.interior): '+F.kind+', '+F.storeys+' storeys, door '+dPart+' at bay '+S.doorBay};
  /* roof step(s): try centre, back-left, back-right along back wall with fit hook */
  const specs=stepSpecs(H,g),B0=bodies[0];
  const modes=['C','L','R'];
  let chosen=null;
  for(const m of modes){
   const placed=[];let curY=roofY;
   for(let i=0;i<specs.length;i++){const st=placeStep(g,specs[i],m);st.y=r3(curY);placed.push(st);curY+=st.h+.3;}
   const lv=baseLevels.slice(0,-1).concat([{h:r2(roofY-TS.y-SLAB)}]);
   const pr=baseProg.slice();
   for(let i=0;i<placed.length;i++){
    const st=placed[i];
    lv.push({h:i+1<placed.length?r2(st.h+.3-SLAB):st.h,poly:rect(st.w,st.d,st.cx,st.cz)});
    pr.push(st.prog);}
   B0.levels=lv;B0.program=pr;
   if(!E||E.fits(item)){chosen=placed;break;}}
  /* fallback if room2 did not fit: try single room step so every middle/rich house keeps its shrine */
  if(!chosen&&specs.length>1){
   const s1=[{w:specs[0].w,d:specs[0].d,h:specs[0].h,prog:['shrine']}];
   for(const m of modes){
    const st=placeStep(g,s1[0],m);st.y=roofY;
    B0.levels=baseLevels.slice(0,-1).concat([{h:r2(roofY-TS.y-SLAB)},{h:st.h,poly:rect(st.w,st.d,st.cx,st.cz)}]);
    B0.program=baseProg.concat([st.prog]);
    if(!E||E.fits(item)){chosen=[st];break;}}}
  if(chosen){
   item.steps=chosen.map(s=>Object.assign({},s,{closed:false}));
   item.roofDeck={y:roofY,rect:[r3(g.cx-g.w/2),r3(g.cx+g.w/2),r3(g.cz-g.d/2),r3(g.cz+g.d/2)]};
  }else{
   B0.levels=baseLevels;
   /* if no roof step fit, put shrine on top storey for middle/rich so every middle/rich house has a shrine */
   const pr=baseProg.slice();
   if(H.wealth!=='poor'&&pr.length>1&&pr[pr.length-1].indexOf('shrine')<0)pr[pr.length-1]=pr[pr.length-1].concat(['shrine']);
   B0.program=pr;
   const fb=placeStep(g,specs[0],'C');fb.y=roofY;fb.closed=true;
   item.steps=[fb];}
  return item;}

 /* ---------------------------------------------------------------- Qiblai rules: plain functions on the record */
 function parse(k){const a=k.split('.');return{face:a[0],storey:+a[1],bay:+a[2]};}
 const BANNED={cumba:1,rabsel:1,balcony:1,iwan:1,jali:1,dome:1,pavilion:1,chhatri:1};
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'house vocabulary only':H=>Object.keys(H.slots).filter(k=>BANNED[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';if(k==='step.0')return p.slot!=='step';if(k==='U.0.0')return p.slot!=='under';if(p.slot==='under')return true;
   if(k.startsWith('top.'))return p.slot!=='top';if(k.indexOf('.awn.')>0)return p.slot!=='awn';
   const s=parse(k);if(p.slot==='door')return!(s.storey===0&&(s.face==='F'||(s.face==='E'&&H.frame.kind==='corner')));
   if(p.slot!=='window')return true;if(p.storeys==='upper'&&s.storey<1)return true;if(p.storeys==='ground'&&s.storey>0)return true;return false;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'bay width':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p||p.minBay==null||k[0]!=='F')return false;return p.minBay>H.frame.bayW+1e-9;}),
  'one front door':H=>{const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');return d.length===1?[]:['front doors: '+d.length];},
  'plumb columns':H=>{const bad=[];for(const f of H.frame.faces){for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++){
   const k=f.id+'.'+s+'.'+b;if(!H.slots[k])bad.push('missing '+k);}
   for(const k in H.slots){if(!k.startsWith(f.id+'.')||k==='F.roof'||k.indexOf('.awn.')>0)continue;
    const p=parse(k);if(p.bay>=f.bays||p.storey>=f.storeys)bad.push('out of grid '+k);}}return bad;},
  'one window family a house':H=>{const bad=[];let fam=null;for(const k in H.slots){if(k.indexOf('.awn.')>0||!/^[FEW]\.\d+\.\d+$/.test(k))continue;
   const id=H.slots[k],p=PARTS[id];if(!p||p.slot!=='window'||p.bay||id==='slit'||id==='blank')continue;
   if(fam==null)fam=id;else if(fam!==id)bad.push(k+' '+id+' beside '+fam);}return bad;},
  'no openings on a party face':H=>{const P=H.frame.party||[],bad=[];for(const k in H.slots){if(/^[EW]\.\d+\.\d+$/.test(k)&&P.indexOf(k[0])>=0)bad.push(k);}return bad;},
  'party line clearance':H=>{const F=H.frame,P=F.party||[],bad=[];if(!P.length)return bad;
   for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||!p.bay||k[0]!=='F')continue;const b=parse(k).bay;
    const xL=F.cx-F.W/2+b*F.bayW,xR=xL+F.bayW;
    if(P.indexOf('W')>=0&&xL-(F.cx-F.W/2)<.4)bad.push(k+' within 0.4 m of W party wall');
    if(P.indexOf('E')>=0&&(F.cx+F.W/2)-xR<.4)bad.push(k+' within 0.4 m of E party wall');}return bad;},
  'no awning under a bay':H=>Object.keys(H.slots).filter(k=>{if(k.indexOf('.awn.')<0)return false;const b=+k.split('.')[2];const up=H.slots['F.1.'+b];return!!(up&&PARTS[up]&&PARTS[up].bay);}),
  'no awning over a portico':H=>Object.keys(H.slots).filter(k=>{if(k.indexOf('.awn.')<0)return false;return H.slots['F.0.'+k.split('.')[2]]==='portico';}),
  'step flush with back wall':H=>{const it=H.interior;if(!it||!it.steps||!it.steps.length)return[];
   const b0=it.bodies[0],z0=Math.min(...b0.poly.map(p=>p[1])),bad=[];
   for(const s of it.steps)if(Math.abs((s.cz-s.d/2)-z0)>.02)bad.push('step back '+r3(s.cz-s.d/2)+' != '+r3(z0));return bad;},
  'walked roof keeps parapet':H=>PARTS[H.slots['F.roof']]&&!PARTS[H.slots['F.roof']].walk?['roof '+H.slots['F.roof']]:[],
  'electric light on rich only':H=>{const S=H.style;return S.lit&&H.wealth!=='rich'?['lit '+H.wealth]:[];},
  'on its lot':H=>{const n=H.need,F=H.frame,bad=[];
   if(F.cx-F.W/2<-H.lot.w/2-1e-9||F.cx+F.W/2>H.lot.w/2+1e-9)bad.push('width past lot');
   const front=H.lot.d/2-(F.cz+F.D/2);if(n.front>front+1e-9)bad.push('front needs '+n.front+', has '+r2(front));
   if(F.kind==='corner'){const right=H.lot.w/2-(F.cx+F.W/2);if(n.right>right+1e-9)bad.push('right needs '+n.right+', has '+r2(right));}
   if(F.cz-F.D/2<-H.lot.d/2-1e-9)bad.push('back past lot');return bad;},
  'under its cap':H=>{const c=capOf(H);return H.tris>c?['tris '+H.tris+' over '+c]:[];},
  /* a slope form: a row house; an undercroft has its door onto the terrace below, a cellar none; the street floor stands where it was */
  'undercroft':H=>{const F=H.frame;if(!F.lower||!F.lower.length)return H.slots['U.0.0']?['a flat house has an undercroft door']:[];const o=[];
   if(F.kind!=='row')o.push('a slope form on a '+F.kind+' frame');
   if(F.nd>0&&H.slots['U.0.0']!=='underDoor')o.push('an undercroft with no door');if(F.cellar&&H.slots['U.0.0'])o.push('a cellar with a door');
   if(Math.abs(F.yU+F.lower.reduce((a,b)=>a+b,0)-F.plinth)>.01)o.push('the undercroft does not reach the street floor');return o;}
 };

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.bays,F.storeys,F.party.join(''),S.sp==null?'lay':'sp'+S.sp,S.family,S.valance,S.valC,S.trim,S.course,S.groundUse].concat(F.dropKind&&F.dropKind!=='flat'?[F.dropKind]:[]).join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'QMOD',idPrefix:'qmod-',defaultWealth:'middle',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{batK,interior,storeysOf,parseEnds,DROPS,takes,dropOf,SILL,UNDER_BACK,underDoorX,UNDER_CAP,capOf});
})();
if(typeof module!=='undefined')module.exports=QMOD;
