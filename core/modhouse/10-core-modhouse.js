/* ================================================================= CORE: modular houses, the record engine (KMODHOUSE)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free: every draw
   is keyed by (seed, name, salt), so a slot's choice never depends on another slot's or on how many draws came before it.
   Lifted from kits/xanadu/extra/88p (2026-12-05, the owner's ruling: one engine before a second kit starts). A kit's record
   is a SPEC on this engine: its parts, its menus, its frame, its style, its slots, its rules and (optionally) its interior;
   the engine gives every kit the same house / validate / edit / signature / fit, so the city, the census and the tests read
   every kit's houses one way. The kit's drawer (three.js, its own fragments) turns a record into a house.

     const E = KMODHOUSE.create(spec)         a kit's engine; spec (every function gets the house's seed or the record):
       name          'XMOD'                   for errors
       idPrefix      'xmod-'                  a house's id when none is given: idPrefix + seed
       defaultWealth 'middle'
       parts         {id: {slot, wealth, tris, ...}}   the catalogue's metadata (the kit's own fields kept as they are)
       wealth        {poor: {frame: [[kind, weight]], ...}, ...}   the menus by wealth: frame is required, the rest the kit's
       cap           {poor: tris, ...}        the triangle caps; frameTris {poor: tris a storey, ...}
       frameOf(seed, wealth, kind, o) -> {lot, frame}    the frame (frame.storeys is read by trisOf; o holds kit options)
       styleOf(seed, wealth, frame, o) -> style
       fill(seed, wealth, frame, style, o) -> slots      {slot id: part id}
       needOf(H) -> need                       what the house needs of its lot
       extraTris(H) -> tris                    triangles beyond frame and parts (optional)
       interior(H, E) -> item                  a kits/interiors set item from the record (optional; E.fits(item) asks the hook)
       rules         {name: H -> [broken, ...]}  plain functions on the record
       signature(H) -> string                  the discrete choices (optional; default: wealth, frame kind, the sorted slots)
     E.house({id, world, wealth, seed})        {id, world, wealth, seed, lot, frame, style, slots, need, tris[, interior]}
     E.validate(H)                             [] when sound, else 'rule: what broke' for each broken rule (a rule that throws is broken)
     E.edit(H, {slot, part} | {style, value})  a delta by id: a copy with that one choice changed, need, tris, interior redone
     E.signature(H)                            two houses with one signature look alike
     E.setFit(fn) / E.fits(item)               a page with a planner sets fn(item) -> true when the item plans clean; the record
                                               keeps the first candidate that fits (with no hook every candidate fits)
     E.trisOf(H), E.PARTS, E.WEALTH, E.CAP, E.RULES, E.u
   The draws, for a kit's own spec (the same functions the engine uses):
     KMODHOUSE.u(seed, name, salt)            a unit draw; pickW(seed, name, [[v, w]...]) a weighted pick;
     rng(seed, name, a, b), irng(seed, name, a, b), r2, r3 (rounding), rect(w, d, cx, cz) (an axis-aligned outline)
   Test: node core/modhouse/test-modhouse.js. Read README.md. (File: core/modhouse/10-core-modhouse.js) */
const KMODHOUSE=(function(){
 'use strict';
 const K=()=>{if(typeof KRAND==='undefined')throw new Error('KMODHOUSE: core/rand (KRAND) is not loaded');return KRAND;};
 /* a unit draw for (seed, name, salt): order-free */
 const u=(seed,name,salt)=>{const R=K();return R.unit(R.hash(R.child(seed>>>0,name),salt==null?0:salt));};
 /* a weighted pick: list of [value, weight] */
 function pickW(seed,name,list){let t=0;for(const e of list)t+=e[1];if(t<=0)return list[0][0];let x=u(seed,name,1)*t;
  for(const e of list){x-=e[1];if(x<0)return e[0];}return list[list.length-1][0];}
 const rng=(seed,name,a,b)=>a+(b-a)*u(seed,name,2);
 const irng=(seed,name,a,b)=>a+Math.min(b-a,Math.floor(u(seed,name,3)*(b-a+1)));
 const r2=x=>Math.round(x*100)/100;
 const r3=x=>Math.round(x*1000)/1000;
 const rect=(w,d,cx,cz)=>[[r3(cx-w/2),r3(cz-d/2)],[r3(cx+w/2),r3(cz-d/2)],[r3(cx+w/2),r3(cz+d/2)],[r3(cx-w/2),r3(cz+d/2)]];
 const clone=H=>JSON.parse(JSON.stringify(H));
 const BATCH_INIT=0;
 let BATCH_SEED=BATCH_INIT,SEED_COUNT=0;
 const SEEDS=Object.create(null);
 const DONORS=Object.create(null); /* {kitId: {category: [{id, kitId, category, wealth, tris, tags, name}...]}} */
 function setBatchSeed(s){BATCH_SEED=(s==null?0:s)>>>0;return BATCH_SEED;}
 function batchSeed(){return BATCH_SEED;}
 function seedFor(base,a,b){const R=K();return BATCH_SEED?R.hash((base^BATCH_SEED)>>>0,a|0,(b|0)^BATCH_SEED):R.hash(base,a|0,b|0);}
 function seeds(){return SEEDS;}

 /* register accent-safe donor parts for opt-in cross-kit detail grafting (Axis 2: detailMix) */
 function registerDonor(kitId,cats){
  if(!kitId||!cats)throw new Error('KMODHOUSE.registerDonor: kitId and categories required');
  const D=DONORS[kitId]||(DONORS[kitId]=Object.create(null));
  for(const cat in cats){
   const arr=cats[cat]||[],dst=[];
   for(const raw of arr){
    const pid=raw.id.indexOf(':')>0?raw.id:(kitId+':'+raw.id);
    dst.push({id:pid,kitId,category:cat,wealth:raw.wealth?raw.wealth.slice():null,tris:raw.tris|0,
     tags:raw.tags?raw.tags.slice():[],name:raw.name||pid,weight:raw.weight==null?1:+raw.weight});
   }
   D[cat]=dst;
  }
  return D;
 }
 function donors(){return DONORS;}
 function donorPart(id){
  if(!id)return null;const i=String(id).indexOf(':');if(i<=0)return null;
  const kid=id.slice(0,i),D=DONORS[kid];if(!D)return null;
  for(const cat in D)for(const p of D[cat])if(p.id===id)return p;
  return null;
 }

 /* Two-axis opt-in cross-kit mixing policy:
      buildingMix: {kitId: weight}  (Axis 1: whole-building placement %, defaults to 100% foundingKit)
      detailMix:   {rate, donors}   (Axis 2: slot-level accent grafting %, defaults to rate: 0 / OFF) */
 function mixPolicy(o){
  o=o||{};const fk=String(o.foundingKit||'default');
  const bmRaw=o.buildingMix,bm=Object.create(null);let bt=0;
  if(bmRaw&&typeof bmRaw==='object'){
   for(const k of Object.keys(bmRaw).sort()){const w=+bmRaw[k];if(w>0){bm[k]=w;bt+=w;}}
  }
  const buildingMix=Object.create(null);
  if(bt>0){for(const k in bm)buildingMix[k]=r3(bm[k]/bt);}else buildingMix[fk]=1;
  const dmRaw=o.detailMix||{};
  const rate=dmRaw.rate>0?Math.min(1,+dmRaw.rate):0;
  const dmDonors=Object.create(null);let dt=0;
  if(rate>0&&dmRaw.donors&&typeof dmRaw.donors==='object'){
   for(const k of Object.keys(dmRaw.donors).sort()){const w=+dmRaw.donors[k];if(w>0){dmDonors[k]=w;dt+=w;}}
  }
  const donorsNorm=Object.create(null);
  if(dt>0){for(const k in dmDonors)donorsNorm[k]=r3(dmDonors[k]/dt);}
  return{foundingKit:fk,buildingMix,detailMix:{rate:dt>0?rate:0,donors:donorsNorm}};
 }
 /* order-free whole-building kit picker for a lot under a mixPolicy */
 function pickBuildingKit(seed,lotId,policy){
  const P=policy&&policy.buildingMix?policy:mixPolicy(policy);
  const ks=Object.keys(P.buildingMix).sort();if(ks.length<=1)return ks[0]||P.foundingKit;
  return pickW(K().child(seed>>>0,'bldgKit:'+String(lotId)),'kit',ks.map(k=>[k,P.buildingMix[k]]));
 }

 function slotLocked(slot,locked){
  if(!locked)return false;
  for(const p of locked){if(p===slot||(p.endsWith('.*')&&slot.startsWith(p.slice(0,-1))))return true;}
  return false;
 }
 function eligibleDonorParts(hostKit,wealth,gSpec,donorWeights){
  const allow=gSpec.allowDonors||null,forbid=gSpec.forbidTags||[],cat=gSpec.category;
  const out=[];
  for(const kid of Object.keys(donorWeights).sort()){
   const kw=+donorWeights[kid];if(!(kw>0)||kid===hostKit)continue;
   if(allow&&allow.indexOf(kid)<0)continue;
   const D=DONORS[kid];if(!D||!D[cat])continue;
   for(const p of D[cat]){
    if(p.wealth&&p.wealth.indexOf(wealth)<0)continue;
    if(forbid.length&&p.tags.some(t=>forbid.indexOf(t)>=0))continue;
    out.push([p.id,kw*(p.weight>0?p.weight:1)]);
   }
  }
  return out;
 }

 function create(spec){
  const need=['frameOf','styleOf','fill','needOf'];for(const k of need)if(typeof spec[k]!=='function')throw new Error('KMODHOUSE.create: spec.'+k+' is required');
  if(!spec.wealth||!spec.parts)throw new Error('KMODHOUSE.create: spec.wealth and spec.parts are required');
  const NAME=spec.name||'KMODHOUSE',KIT_ID=spec.kitId||null,PARTS=spec.parts,WEALTH=spec.wealth,FT=spec.frameTris||{};
  const LOCKED=spec.lockedSlots?spec.lockedSlots.slice():null,GRAFT_SLOTS=spec.graftSlots||null;
  const RULES=Object.assign({},spec.rules||{});
  if(LOCKED||GRAFT_SLOTS){
   RULES['grafts respect locked & accent slots']=function(H){
    const bad=[],G=H.grafts;if(!G)return bad;
    for(const sl of Object.keys(G)){
     if(slotLocked(sl,LOCKED))bad.push('locked slot grafted: '+sl);
     else if(!GRAFT_SLOTS||!GRAFT_SLOTS[sl])bad.push('non-graftable slot: '+sl);
    }
    return bad;};
   RULES['grafts respect donor allowlist & tags']=function(H){
    const bad=[],G=H.grafts;if(!G||!GRAFT_SLOTS)return bad;
    for(const sl of Object.keys(G)){
     const gs=GRAFT_SLOTS[sl];if(!gs)continue;
     const dp=donorPart(G[sl]);
     if(!dp){bad.push(sl+': unknown donor part '+G[sl]);continue;}
     if(KIT_ID&&dp.kitId===KIT_ID)bad.push(sl+': self-graft '+dp.id);
     if(dp.category!==gs.category)bad.push(sl+': wrong category '+dp.category+' != '+gs.category);
     if(gs.allowDonors&&gs.allowDonors.indexOf(dp.kitId)<0)bad.push(sl+': disallowed donor '+dp.kitId);
     if(dp.wealth&&dp.wealth.indexOf(H.wealth)<0)bad.push(sl+': wealth '+H.wealth+' disallowed on '+dp.id);
     if(gs.forbidTags&&dp.tags.some(t=>gs.forbidTags.indexOf(t)>=0))bad.push(sl+': forbidden tag on '+dp.id);
    }
    return bad;};
  }
  let FIT=null;
  const E={version:1,name:NAME,kitId:KIT_ID,PARTS,WEALTH,CAP:spec.cap||{},RULES,LOCKED,GRAFT_SLOTS,u};
  E.setFit=fn=>{FIT=typeof fn==='function'?fn:null;};
  E.fits=item=>!FIT||!!FIT(item);
  E.trisOf=H=>{let t=(FT[H.wealth]||0)*H.frame.storeys;for(const k in H.slots){const p=PARTS[H.slots[k]];if(p)t+=p.tris;}
   if(H.grafts){for(const gk in H.grafts){const dp=donorPart(H.grafts[gk]);if(dp)t+=dp.tris;}}
   if(spec.extraTris)t+=spec.extraTris(H);return t;};
  function rollGrafts(seed,wealth,frame,style,slots,dm){
   const out={};if(!GRAFT_SLOTS||!dm||!(dm.rate>0)||!dm.donors)return out;
   const rate=Math.min(1,+dm.rate);
   for(const sl of Object.keys(GRAFT_SLOTS).sort()){
    if(slotLocked(sl,LOCKED))continue;
    const gs=GRAFT_SLOTS[sl];
    if(typeof gs.when==='function'&&!gs.when(wealth,frame,style,slots))continue;
    const cs=K().child(seed,'graft:'+sl);
    if(u(cs,'roll',71)>=rate)continue;
    const cands=eligibleDonorParts(KIT_ID,wealth,gs,dm.donors);
    if(!cands.length)continue;
    out[sl]=pickW(cs,'pick',cands);
   }
   return out;
  }
  function finish(H){H.need=spec.needOf(H);H.tris=E.trisOf(H);if(spec.interior)H.interior=spec.interior(H,E);return H;}
  E.house=function(o){o=o||{};const wealth=o.wealth||spec.defaultWealth||'middle',seed=o.seed>>>0,M=WEALTH[wealth];
   if(!M)throw new Error(NAME+'.house: no wealth '+wealth);
   const kind=pickW(seed,'frame',M.frame);const{lot,frame}=spec.frameOf(seed,wealth,kind,o);const style=spec.styleOf(seed,wealth,frame,o);
   const slots=spec.fill(seed,wealth,frame,style,o);
   const H={id:o.id==null?(spec.idPrefix==null?'house-':spec.idPrefix)+seed:String(o.id),world:o.world==null?0:o.world,wealth,seed,lot,frame,style,slots};
   if(GRAFT_SLOTS||o.detailMix)H.grafts=rollGrafts(seed,wealth,frame,style,slots,o.detailMix);
   if(H.id&&(H.id in SEEDS||SEED_COUNT<2048)){if(!(H.id in SEEDS))SEED_COUNT++;SEEDS[H.id]={id:H.id,wealth,seed};}
   return finish(H);};
  E.validate=function(H){const out=[];for(const name in RULES){let r;try{r=RULES[name](H);}catch(e){r=['threw '+e.message];}for(const x of r)out.push(name+': '+x);}return out;};
  E.edit=function(H,d){const N=clone(H);
   if(d.slot!=null){if(d.part==null)delete N.slots[d.slot];else N.slots[d.slot]=d.part;}
   else if(d.style!=null){N.style[d.style]=d.value;}
   else if(d.graft!=null){N.grafts=N.grafts||{};if(d.part==null)delete N.grafts[d.graft];else N.grafts[d.graft]=d.part;}
   else throw new Error(NAME+'.edit: {slot, part}, {style, value} or {graft, part}');
   return finish(N);};
  E.signature=spec.signature||function(H){const ks=Object.keys(H.slots).sort();
   const gk=H.grafts?Object.keys(H.grafts).sort():[];
   const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[H.wealth,H.frame.kind].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',')+gStr;};
  return E;}

 /* the seating rule (core/engine/30-geo.js, PART_SEAT; tools/check_coplanar.py): a slot's part never shares a plane with
    its neighbour or its ground. A wall slot runs PART_SEAT into its floor and ceiling, a layer stands PART_SEAT off its face. */
 const PART_SEAT=0.012;
 const partSpan=(y0,y1)=>[y0-PART_SEAT,y1+PART_SEAT];
 const partLift=d=>d+PART_SEAT;
 return{version:1,create,u,pickW,rng,irng,r2,r3,rect,clone,setBatchSeed,batchSeed,seedFor,seeds,
  registerDonor,donors,donorPart,mixPolicy,pickBuildingKit,PART_SEAT,partSpan,partLift};
})();
if(typeof module!=='undefined')module.exports=KMODHOUSE;
