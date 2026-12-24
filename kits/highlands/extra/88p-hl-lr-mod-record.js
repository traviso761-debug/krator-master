/* ================================================================= LAKE REAVERS: the cove's houses, the record (88p-lr)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), keyed by
   (seed, name, salt). kits/highlands/PLAN-LAKE-REAVERS.md step L0: PF-07 the Lake Reavers (Sjo-Rajvrar, "the Lye-Hands")
   of Lake Serai, Free-Clan youths who say a season rowed counts as a season ridden.
   LRMOD wraps the frontier kit's record (HLFR_MOD, 88p-hl-fr-mod-record.js, read unedited): a Reaver house is a highlander
   homestead of the right frame (its cells, walls, rooms and doors: the interiors, door cuts and as-built read come with it)
   re-dressed for the lake, plus a Reaver layer of its own parts. The frames:
     bothy      poor    a rowers' one-cell dugout (HLFR burdei) with a net loft
     sodahouse  middle  a soddy over the soda pans, a stone flue beside it
     stubtower  middle  a crownless koshki: the tower's roof taken off for a lookout deck (the Clans' towers are crowned;
                        a Reaver's is not until the Clanthing rules on the claim)
     oarhall    middle  the Oar-King's longhouse: a three-cell khata with an upturned lye-boat for its roof
   (the naust, the boat shed with a boat in it, is a fixed piece: 88s-hl-lr-pieces.js.)
     LRMOD.house({id, world, frame, seed, rank, seasons, stage}) -> {id, kit, frame, rank, seasons, stage, seed, base, lr, key}
       rank     rower | steersman | oarking (the oar-hall's is always the Oar-King)
       seasons  0..11 seasons rowed: a ward-disc string for every two, a notch on the season post for each
       stage    foothold | established | surge | unmasked | shattered (core/camp/53: shattered draws the house burned)
     LRMOD.validate(X), .signature(X), .keyOf(X), .FRAMES, .PARTS, .RULES, .REAL_DOORS, .REAL_WINDOWS
   Every opening is a real door or a shuttered or paned window (no black voids: the owner, 2026-12-10): felt, hide and hatch
   doors become plank doors under bronze sheathing, high slits become shutters.
   Test: node kits/highlands/tests/test-hl-lake-reavers.js. */
const LRMOD=(function(){
 'use strict';
 const KR=()=>{if(typeof KRAND==='undefined')throw new Error('LRMOD: core/rand (KRAND) is not loaded');return KRAND;};
 const HM=typeof HLFR_MOD!=='undefined'?HLFR_MOD:require('./88p-hl-fr-mod-record.js');
 const u=(seed,name,salt)=>{const K=KR();return K.unit(K.hash(K.child(seed>>>0,name),salt==null?0:salt));};
 const FRAMES={
  bothy:    {wealth:'poor',  kind:'burdei',occupant:'fisher', cells:[1,2], rank:['rower']},
  sodahouse:{wealth:'middle',kind:'soddy', occupant:'fisher', cells:[2,3], rank:['rower','steersman']},
  stubtower:{wealth:'middle',kind:'koshki',occupant:'veteran',cells:[2,3], rank:['steersman']},
  oarhall:  {wealth:'middle',kind:'khata', occupant:'fisher', cells:[3,3], rank:['oarking']}
 };
 const STAGES=['foothold','established','surge','unmasked','shattered'];
 const RANKS=['rower','steersman','oarking'];
 const REAL_DOORS=['d_plank','d_barred','d_basalt','d_carved'];
 const REAL_WINDOWS=['win_shutter','win_gut','win_nalichnik','win_glazed','win_blank'];
 const DOOR_FIX={d_felt:'d_plank',d_hide:'d_plank',d_hatch:'d_plank'},WIN_FIX={win_slit:'win_shutter'};
 /* the Reaver layer's parts: tris for the cap, what each is */
 const PARTS={
  lr_sheath:    {tris:40, name:'bronze sheathing on a door and its sill (Lake Serai eats iron, not Ardent bronze)'},
  lr_wardstring:{tris:60, name:'a string of cast-bronze ward-discs under the eaves, one disc a season'},
  lr_notchpost: {tris:50, name:'the season post: a notch for every season rowed'},
  lr_oarrack:   {tris:80, name:'an oar rack against the wall, the oars bleached'},
  lr_netloft:   {tris:70, name:'nets drying on a pole frame'},
  lr_lyeplank:  {tris:20, name:'a lye-bleached plank patch'},
  lr_sodastain: {tris:20, name:'soda bloom up the foot of the walls'},
  lr_hullroof:  {tris:420,name:'an upturned lye-boat for a roof, keel up, tarred'},
  lr_lookdeck:  {tris:160,name:'a lookout deck on the crownless tower, a hurdle breastwork'},
  lr_stoneflue: {tris:60, name:'a dry-stone flue for the soda fire'},
  lr_flag:      {tris:30, name:'the Oar-King\'s flag: a white fir over a bronze oar on lye-grey'},
  lr_bladedoor: {tris:30, name:'the Oar-King\'s bronze oar-blade nailed to the hall door'}
 };
 /* the frontier house of the frame's kind, the first in the seed's own order that fits */
 function baseOf(seed,F){
  const K=KR();
  for(let i=0;i<4000;i++){
   const H=HM.house({wealth:F.wealth,seed:K.hash(seed>>>0,0x1a7e,i),occupant:F.occupant,ground:'basalt',wet:.25,lean:'none',beds:false});
   if(H.frame.kind!==F.kind)continue;const n=H.frame.cells.length;
   if(n<F.cells[0]||n>F.cells[1])continue;
   if(H.style.guard==='stockade'||cramped(H))continue;   /* a Reaver house has no stockade: the cove is the fence */
   return H;}
  throw new Error('LRMOD: no '+F.kind+' house in 4000 tries');
 }
 /* the lake's re-dress: every door a plank door, every slit a shutter (the edits are deltas by slot id, HLFR_MOD.edit) */
 /* a sleeping room the furniture placer cannot bed: its long side under 3.3 m with a door on each end (a 3 m soddy
    bedroom between the warm room and the byre); such a house is passed over */
 function cramped(H){for(const R of (H.interior?H.interior.rooms:[])){if(R.kind!=='bedroom'&&R.kind!=='cottage')continue;
  const xs=R.poly.map(p=>p[0]),zs=R.poly.map(p=>p[1]),w=Math.max(...xs)-Math.min(...xs),d=Math.max(...zs)-Math.min(...zs);
  if(Math.max(w,d)<3.3&&R.doors.length>=2)return true;}return false;}
 function redress(H){
  for(const sl of Object.keys(H.slots).sort()){const p=H.slots[sl];
   if(DOOR_FIX[p])H=HM.edit(H,{slot:sl,part:DOOR_FIX[p]});
   else if(WIN_FIX[p])H=HM.edit(H,{slot:sl,part:WIN_FIX[p]});}
  return H;
 }
 function house(o){
  o=o||{};
  const frame=FRAMES[o.frame]?o.frame:'bothy',F=FRAMES[frame],seed=(o.seed==null?1:o.seed)>>>0;
  const rank=frame==='oarhall'?'oarking':(F.rank.indexOf(o.rank)>=0?o.rank:F.rank[Math.floor(u(seed,'rank',0)*F.rank.length)]);
  const sMax=rank==='oarking'?11:rank==='steersman'?8:4,sMin=rank==='oarking'?6:rank==='steersman'?3:0;
  const seasons=o.seasons!=null?Math.max(0,Math.min(11,o.seasons|0)):sMin+Math.floor(u(seed,'seasons',0)*(sMax-sMin+1));
  const stage=STAGES.indexOf(o.stage)>=0?o.stage:'established';
  const base=redress(baseOf(seed,F));
  const slots={};
  for(const op of HM.openings(base))if(op.kind==='door')slots['sheath.'+op.id]='lr_sheath';
  for(let i=0;i<Math.ceil(seasons/2);i++)slots['ward.'+i]='lr_wardstring';
  slots.notch='lr_notchpost';slots.stain='lr_sodastain';
  if(frame==='oarhall'){slots.roof='lr_hullroof';slots.flag='lr_flag';slots.blade='lr_bladedoor';slots.oars='lr_oarrack';}
  if(frame==='stubtower'){slots.deck='lr_lookdeck';slots.oars='lr_oarrack';}
  if(frame==='sodahouse'){slots.flue='lr_stoneflue';slots.nets='lr_netloft';}
  if(frame==='bothy')slots.nets='lr_netloft';
  const np=stage==='shattered'?3:(u(seed,'patch',0)<.5?1:0);
  for(let i=0;i<np;i++)slots['patch.'+i]='lr_lyeplank';
  const X={id:o.id||('lr-'+frame+'-'+seed),world:o.world==null?0:o.world,kit:'lake-reavers',frame,rank,seasons,stage,seed,base,
   lr:{slots,notches:seasons,discs:seasons}};
  X.tris=base.tris+Object.keys(slots).reduce((a,k)=>a+PARTS[slots[k]].tris,0);
  X.key=keyOf(X);
  return X;
 }
 const keyOf=X=>'lr_'+X.frame+'@'+X.seed+':'+X.rank+','+X.seasons+','+X.stage;
 const CAP={bothy:6000,sodahouse:11000,stubtower:12000,oarhall:13000};
 const RULES={
  'the frontier house underneath is sound':X=>HM.validate(X.base),
  'the frame is its kind':X=>{const F=FRAMES[X.frame];if(!F)return['unknown frame '+X.frame];const b=[];
   if(X.base.frame.kind!==F.kind)b.push(X.frame+' on a '+X.base.frame.kind);
   const n=X.base.frame.cells.length;if(n<F.cells[0]||n>F.cells[1])b.push(X.frame+' with '+n+' cells');return b;},
  'no void openings: real doors and shuttered or paned windows':X=>{const b=[];
   for(const op of HM.openings(X.base)){if(op.kind==='door'&&REAL_DOORS.indexOf(op.part)<0)b.push(op.id+': '+op.part);
    if(op.kind==='window'&&REAL_WINDOWS.indexOf(op.part)<0)b.push(op.id+': '+op.part);}return b;},
  'bronze on every door':X=>HM.openings(X.base).filter(op=>op.kind==='door'&&X.lr.slots['sheath.'+op.id]!=='lr_sheath').map(op=>op.id+' unsheathed'),
  'a ward-disc string for every two seasons, a notch for each':X=>{const n=Object.keys(X.lr.slots).filter(k=>/^ward\./.test(k)).length,b=[];
   if(n!==Math.ceil(X.seasons/2))b.push(n+' strings for '+X.seasons+' seasons');if(X.lr.notches!==X.seasons)b.push(X.lr.notches+' notches');
   if(!(X.seasons>=0&&X.seasons<=11))b.push('seasons '+X.seasons);return b;},
  'the rank fits the frame':X=>FRAMES[X.frame]&&FRAMES[X.frame].rank.indexOf(X.rank)>=0?[]:[X.rank+' in a '+X.frame],
  'the hull roof on the oar-hall, the deck on the stub tower, nowhere else':X=>{const b=[],s=X.lr.slots;
   if((s.roof==='lr_hullroof')!==(X.frame==='oarhall'))b.push('hull roof on a '+X.frame);
   if((s.deck==='lr_lookdeck')!==(X.frame==='stubtower'))b.push('lookout deck on a '+X.frame);
   if(X.frame==='stubtower'&&!X.base.frame.tower)b.push('a stub tower with no tower');return b;},
  'no sleeping room too cramped to bed':X=>cramped(X.base)?['a cramped bedroom']:[],
  'no stockade: the cove is the fence':X=>X.base.style.guard==='stockade'?['a stockade']:[],
  'within its triangle cap':X=>X.tris<=CAP[X.frame]?[]:[X.tris+' > '+CAP[X.frame]],
  'every Reaver part is known':X=>Object.keys(X.lr.slots).filter(k=>!PARTS[X.lr.slots[k]]).map(k=>k+': '+X.lr.slots[k])
 };
 function validate(X){const out=[];for(const n in RULES){let r;try{r=RULES[n](X);}catch(e){r=['threw '+e.message];}for(const x of r)out.push(n+': '+x);}return out;}
 const signature=X=>[X.frame,X.rank,X.seasons,X.stage,HM.signature(X.base)].join('|');
 return{house,validate,signature,keyOf,FRAMES,PARTS,RULES,STAGES,RANKS,REAL_DOORS,REAL_WINDOWS,CAP};
})();
if(typeof module!=='undefined')module.exports=LRMOD;
