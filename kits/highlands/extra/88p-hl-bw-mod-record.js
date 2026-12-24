/* ================================================================= THE BARGEWRECKERS: the hamlet's houses, the record (88p-bw)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), keyed by
   (seed, name, salt). kits/highlands/PLAN-BARGEWRECKERS.md step D0: PF-08 the Bargewreckers of Jimjam's Lake, Republic
   settlers and Free-Clan veterans of Irongate and Broadknuckle who fish by day and wreck barges by night, led by Brann
   Twice-Turned, the Lake-Speaker; their mid-lake assembly is the Drowned Thing (Drunkna Tinget).
   BWMOD wraps the frontier kit's record (HLFR_MOD, read unedited): every Bargewrecker house is a real fisher's homestead
   (occupant 'fisher': a khata, soddy or burdei), and a hidden layer of slots 'hid.<n>', each with a face it wears while
   the hamlet is masked. Masked, a raid or a passing barge sees a fishing hamlet; unmasked, the same house shows what it is.
     BWMOD.house({id, world, wealth, seed, stage, masked, kin}) -> {id, kit, wealth, stage, masked, kin, seed, base, hid, key}
       stage    foothold | established | surge | unmasked | shattered (core/camp/53); unmasked forces masked false
       masked   default true unless the stage is unmasked
       kin      republic | clan (Irongate's Republic settlers or Broadknuckle's Free-Clan veterans: the dress differs)
     A hidden slot: {part, face, side} side N, E or W of the house: never S, the street and lake face
     BWMOD.validate(X), .signature(X), .keyOf(X), .unmask(X), .PARTS (the hidden parts and their faces), .RULES
   Test: node kits/highlands/tests/test-hl-bargewreckers.js. */
const BWMOD=(function(){
 'use strict';
 const KR=()=>{if(typeof KRAND==='undefined')throw new Error('BWMOD: core/rand (KRAND) is not loaded');return KRAND;};
 const HM=typeof HLFR_MOD!=='undefined'?HLFR_MOD:require('./88p-hl-fr-mod-record.js');
 const u=(seed,name,salt)=>{const K=KR();return K.unit(K.hash(K.child(seed>>>0,name),salt==null?0:salt));};
 /* the hidden parts: what each is, the face it wears masked, who has one (wealth), tris */
 const PARTS={
  bw_armsloft:  {face:'bw_netloft',   wealth:['middle','rich'],tris:120,name:'a loft of boarding axes, grapnels and crossbows; masked, a net loft'},
  bw_cellarvault:{face:'bw_cellarmound',wealth:['middle','rich'],tris:90,name:'a strong cellar of barge goods; masked, a root-cellar mound'},
  bw_ballast:   {face:'bw_netweights',wealth:['poor','middle','rich'],tris:70,name:'wrecking stones for a barge\'s keel; masked, net weights'},
  bw_signalflue:{face:'bw_plainflue', wealth:['poor','middle','rich'],tris:60,name:'a smoke flue with a damper flap for signals; masked, a plain flue'},
  bw_belfry:    {face:'bw_chapelbell',wealth:['rich'],tris:110,name:'a watch bell on a tall post; masked, a chapel bell'},
  bw_wrongbrick:{face:'bw_woodpile',  wealth:['poor','middle','rich'],tris:30,name:'a loose-brick cache behind the woodpile'},
  bw_barred:    {face:'bw_shutters',  wealth:['middle','rich'],tris:80,name:'iron bars inside the shutters; masked, plain shutters'},
  bw_hookboat:  {face:'bw_upturnedboat',wealth:['poor','middle','rich'],tris:120,name:'a boarding skiff with hooks on its gunwale; masked, an upturned boat'}
 };
 const PKEYS=Object.keys(PARTS);
 const FACES={};for(const k in PARTS)FACES[PARTS[k].face]=k;
 const STAGES=['foothold','established','surge','unmasked','shattered'];
 const KINS=['republic','clan'];
 const COUNT={foothold:[1,2],established:[2,3],surge:[2,4],unmasked:[2,3],shattered:[1,2]};
 const SIDES=['N','E','W'];
 const REAL_DOORS=['d_plank','d_barred','d_basalt','d_carved'];
 const REAL_WINDOWS=['win_shutter','win_gut','win_nalichnik','win_glazed','win_blank'];
 const DOOR_FIX={d_felt:'d_plank',d_hide:'d_plank',d_hatch:'d_plank'},WIN_FIX={win_slit:'win_shutter'};
 function baseOf(seed,wealth,kin){
  const K=KR();
  for(let i=0;i<2000;i++){
   const H=HM.house({wealth,seed:K.hash(seed>>>0,0xb3a6,i),occupant:'fisher',ground:kin==='clan'?'basalt':'silt',wet:kin==='clan'?.45:.6,
    lean:kin==='republic'?'jimjam':'none',beds:false});
   if(H.style.guard==='stockade'||cramped(H))continue;   /* a stockade gives a hamlet away */
   return H;}
  throw new Error('BWMOD: no fisher house in 2000 tries');
 }
 /* a sleeping room the furniture placer cannot bed: its long side under 3.3 m with a door on each end (a 3 m soddy
    bedroom between the warm room and the byre); such a house is passed over */
 function cramped(H){for(const R of (H.interior?H.interior.rooms:[])){if(R.kind!=='bedroom'&&R.kind!=='cottage')continue;
  const xs=R.poly.map(p=>p[0]),zs=R.poly.map(p=>p[1]),w=Math.max(...xs)-Math.min(...xs),d=Math.max(...zs)-Math.min(...zs);
  if(Math.max(w,d)<3.3&&R.doors.length>=2)return true;}return false;}
 function redress(H){
  for(const sl of Object.keys(H.slots).sort()){const p=H.slots[sl];
   if(DOOR_FIX[p])H=HM.edit(H,{slot:sl,part:DOOR_FIX[p]});else if(WIN_FIX[p])H=HM.edit(H,{slot:sl,part:WIN_FIX[p]});}
  return H;
 }
 function house(o){
  o=o||{};
  const seed=(o.seed==null?1:o.seed)>>>0,wealth=['poor','middle','rich'].indexOf(o.wealth)>=0?o.wealth:'middle';
  const stage=STAGES.indexOf(o.stage)>=0?o.stage:'established';
  const kin=KINS.indexOf(o.kin)>=0?o.kin:(u(seed,'kin',0)<.6?'republic':'clan');
  const masked=stage==='unmasked'?false:(o.masked==null?true:!!o.masked);
  const base=redress(baseOf(seed,wealth,kin));
  const menu=Object.keys(PARTS).filter(k=>PARTS[k].wealth.indexOf(wealth)>=0).sort();
  const C=COUNT[stage],n=Math.min(menu.length,C[0]+Math.floor(u(seed,'nhid',0)*(C[1]-C[0]+1)));
  /* n distinct parts, ranked by a keyed hash (order-free) */
  const pick=menu.map(k=>({k,h:KR().hash(seed,0x41d,PKEYS.indexOf(k))})).sort((a,b)=>a.h-b.h||(a.k<b.k?-1:1)).slice(0,n).map(e=>e.k).sort();
  const hid={};
  pick.forEach((k,i)=>{hid['hid.'+i]={part:k,face:PARTS[k].face,side:SIDES[Math.floor(u(seed,'side',i)*3)]};});
  const X={id:o.id||('bw-'+wealth+'-'+seed),world:o.world==null?0:o.world,kit:'bargewreckers',wealth,stage,masked,kin,seed,base,hid};
  X.tris=base.tris+pick.reduce((a,k)=>a+PARTS[k].tris,0)+(kin==='clan'?50:40);
  X.key=keyOf(X);
  return X;
 }
 const keyOf=X=>'bw_'+X.wealth+'@'+X.seed+':'+X.kin+','+X.stage+','+(X.masked?'m':'u');
 const CAP={poor:6000,middle:12000,rich:22000};
 const RULES={
  'the frontier house underneath is sound':X=>HM.validate(X.base),
  'a real fisher underneath':X=>X.base.style.occupant==='fisher'?[]:['a '+X.base.style.occupant+'\'s house'],
  'no void openings: real doors and shuttered or paned windows':X=>{const b=[];
   for(const op of HM.openings(X.base)){if(op.kind==='door'&&REAL_DOORS.indexOf(op.part)<0)b.push(op.id+': '+op.part);
    if(op.kind==='window'&&REAL_WINDOWS.indexOf(op.part)<0)b.push(op.id+': '+op.part);}return b;},
  'every hidden part wears its face':X=>Object.keys(X.hid).filter(k=>{const h=X.hid[k];return !PARTS[h.part]||h.face!==PARTS[h.part].face;}).map(k=>k+': '+X.hid[k].part+' / '+X.hid[k].face),
  'nothing hidden on the street face':X=>Object.keys(X.hid).filter(k=>SIDES.indexOf(X.hid[k].side)<0).map(k=>k+' on '+X.hid[k].side),
  'the hidden parts suit the stage and the wealth':X=>{const n=Object.keys(X.hid).length,C=COUNT[X.stage],b=[];
   if(n<C[0]||n>C[1])b.push(n+' hidden parts at '+X.stage);
   for(const k in X.hid){const p=PARTS[X.hid[k].part];if(p&&p.wealth.indexOf(X.wealth)<0)b.push(k+': '+X.hid[k].part+' not for '+X.wealth);}
   const seen={};for(const k in X.hid){if(seen[X.hid[k].part])b.push('two '+X.hid[k].part);seen[X.hid[k].part]=1;}return b;},
  'an unmasked hamlet shows itself':X=>X.stage==='unmasked'&&X.masked?['masked at the unmasked stage']:[],
  'no sleeping room too cramped to bed':X=>cramped(X.base)?['a cramped bedroom']:[],
  'no stockade: it would give the hamlet away':X=>X.base.style.guard==='stockade'?['a stockade']:[],
  'within its triangle cap':X=>X.tris<=CAP[X.wealth]?[]:[X.tris+' > '+CAP[X.wealth]]
 };
 function validate(X){const out=[];for(const n in RULES){let r;try{r=RULES[n](X);}catch(e){r=['threw '+e.message];}for(const x of r)out.push(n+': '+x);}return out;}
 /* the same house found out: faces off (the record is copied; the base house is the same object) */
 function unmask(X){const Y=Object.assign({},X,{masked:false,stage:X.stage==='shattered'?'shattered':'unmasked'});Y.key=keyOf(Y);return Y;}
 /* masked, two houses that differ only in what they hide look alike: the signature is the faces, not the parts */
 const signature=X=>[X.wealth,X.kin,X.masked?'m':'u',Object.keys(X.hid).sort().map(k=>(X.masked?X.hid[k].face:X.hid[k].part)+'@'+X.hid[k].side).join(','),HM.signature(X.base)].join('|');
 return{house,validate,signature,keyOf,unmask,PARTS,FACES,RULES,STAGES,KINS,COUNT,REAL_DOORS,REAL_WINDOWS,CAP};
})();
if(typeof module!=='undefined')module.exports=BWMOD;
