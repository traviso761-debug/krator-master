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
 let BATCH_SEED=0,SEED_COUNT=0;
 const SEEDS=Object.create(null);
 function setBatchSeed(s){BATCH_SEED=(s==null?0:s)>>>0;return BATCH_SEED;}
 function batchSeed(){return BATCH_SEED;}
 function seedFor(base,a,b){const R=K();return BATCH_SEED?R.hash((base^BATCH_SEED)>>>0,a|0,(b|0)^BATCH_SEED):R.hash(base,a|0,b|0);}
 function seeds(){return SEEDS;}

 function create(spec){
  const need=['frameOf','styleOf','fill','needOf'];for(const k of need)if(typeof spec[k]!=='function')throw new Error('KMODHOUSE.create: spec.'+k+' is required');
  if(!spec.wealth||!spec.parts)throw new Error('KMODHOUSE.create: spec.wealth and spec.parts are required');
  const NAME=spec.name||'KMODHOUSE',PARTS=spec.parts,WEALTH=spec.wealth,RULES=spec.rules||{},FT=spec.frameTris||{};
  let FIT=null;
  const E={version:1,name:NAME,PARTS,WEALTH,CAP:spec.cap||{},RULES,u};
  E.setFit=fn=>{FIT=typeof fn==='function'?fn:null;};
  E.fits=item=>!FIT||!!FIT(item);
  E.trisOf=H=>{let t=(FT[H.wealth]||0)*H.frame.storeys;for(const k in H.slots){const p=PARTS[H.slots[k]];if(p)t+=p.tris;}
   if(spec.extraTris)t+=spec.extraTris(H);return t;};
  function finish(H){H.need=spec.needOf(H);H.tris=E.trisOf(H);if(spec.interior)H.interior=spec.interior(H,E);return H;}
  E.house=function(o){o=o||{};const wealth=o.wealth||spec.defaultWealth||'middle',seed=o.seed>>>0,M=WEALTH[wealth];
   if(!M)throw new Error(NAME+'.house: no wealth '+wealth);
   const kind=pickW(seed,'frame',M.frame);const{lot,frame}=spec.frameOf(seed,wealth,kind,o);const style=spec.styleOf(seed,wealth,frame,o);
   const H={id:o.id==null?(spec.idPrefix==null?'house-':spec.idPrefix)+seed:String(o.id),world:o.world==null?0:o.world,wealth,seed,lot,frame,style,
    slots:spec.fill(seed,wealth,frame,style,o)};
   if(H.id&&(H.id in SEEDS||SEED_COUNT<2048)){if(!(H.id in SEEDS))SEED_COUNT++;SEEDS[H.id]={id:H.id,wealth,seed};}
   return finish(H);};
  E.validate=function(H){const out=[];for(const name in RULES){let r;try{r=RULES[name](H);}catch(e){r=['threw '+e.message];}for(const x of r)out.push(name+': '+x);}return out;};
  E.edit=function(H,d){const N=clone(H);
   if(d.slot!=null){if(d.part==null)delete N.slots[d.slot];else N.slots[d.slot]=d.part;}
   else if(d.style!=null){N.style[d.style]=d.value;}
   else throw new Error(NAME+'.edit: {slot, part} or {style, value}');
   return finish(N);};
  E.signature=spec.signature||function(H){const ks=Object.keys(H.slots).sort();return[H.wealth,H.frame.kind].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');};
  return E;}

 return{version:1,create,u,pickW,rng,irng,r2,r3,rect,clone,setBatchSeed,batchSeed,seedFor,seeds};
})();
if(typeof module!=='undefined')module.exports=KMODHOUSE;
