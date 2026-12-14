/* ================================================================= CORE: modular houses on a town's lots (KMODHOUSE.lotPick; PROPOSALS.md P1)
   [G data], opt-in: no build lists this file until a town's code calls it. What every town shares when it turns its lots into
   houses, lifted from Xanadu's town glue (kits/xanadu/extra/88rc XMODCITY, which stays as it is and is held equal to this in
   core/modhouse/test-modhouse-p.js). core/city is not changed (the owner, 2026-12-07): the town's own code keeps its lots' seeds
   and writes the pick into its lot.

     KMODHOUSE.idHash(id)                       FNV-1a over a string id's UTF-16 units (a number is itself)
     KMODHOUSE.lotSeed(world, lotId)            KRAND.hash(world, idHash(lotId), 'mod'): the lot's seed, the same build after build
     KMODHOUSE.houseId(simId, lotId)            '<town sim_id>/<lot id>' (P2: room ids hang off it)
     KMODHOUSE.mixed(list, factors)             a menu [[v, w]] under a district's factors {v: k}; the menu itself when none apply
     KMODHOUSE.mixFrame(seed, menu, mix)        the frame kind under mix.frame (a spec's frameOf re-picks with it; null: no mix)
     KMODHOUSE.lotPick(lot, o)                  {modular, key, v, seed, kit, opts, lot} for a house lot, null for any other lot
       lot  {id, cls}: cls a wealth the kit has ('poor' | 'middle' | 'rich' by default); any other class gets null
       o    world, simId, fixedShare (0.25), fixed ({wealth: [[key, weight]]}: the fixed defs, weighted by distinct weights),
            factors ({key: k} over those weights), avail (the keys the page has: a list or a map), kit (the modular def's
            naming: {key: wealth -> def key, wealths: ['poor', 'middle', 'rich'], base: the menu's seed base, seedOf(wealth, v):
            the entry's seed when the drawer does not seed seedFor(base, wealth index, v); KMODHOUSE.menuKit(rec) makes the
            naming from a kit's mod-record.json}), menu (N: the lot takes entry v in 0..N-1, seed KMODHOUSE.seedFor(base,
            wealth index, v) or kit.seedOf(wealth, v), the proto Godot draws), mix (a district's
            {frame, part}), policy (a KMODHOUSE.mixPolicy: the lot's kit by buildingMix, kits: {kitId: kit naming})
     KMODHOUSE.menuEntry(rec, key, v)          a seed menu's entry <key>#v as E.house options (rec: a kit's mod-record.json, P3)
     KMODHOUSE.menuSeed(def, v)                its seed; KMODHOUSE.menuKit(rec): lotPick's kit naming over the menu's defs
     KMODHOUSE.distinctWeights(E, fixed, o)    {wealth: [[key, weight]]}: how unlike every modular house each fixed def is.
       fixed {wealth: [{key, kind, storeys, roof, w, d}]}; o: n (seeds a wealth, 400), tol (footprint, 0.15), roofOf(H), kindOf(H)
       (how a modular house reads in the fixed defs' terms; default H.frame.kind and H.frame.roof), hi 3, plain 1, lo 0.5, twin
       (the share of modular houses a fixed def must match to count as imitated, 0.05)
   Every draw is order-free (keyed by the lot's seed and a name). */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const K=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 const WEALTHS=['poor','middle','rich'];
 function idHash(id){if(typeof id==='number')return id>>>0;let h=0x811C9DC5;const s=String(id);for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,0x01000193);}return h>>>0;}
 function lotSeed(world,lotId){return K().hash(world|0,idHash(lotId),0x6D6F64)>>>0;}
 function houseId(simId,lotId){return String(simId)+'/'+String(lotId);}
 function mixed(L,f){if(!f)return L;const o=L.map(e=>[e[0],e[1]*(f[e[0]]!=null?f[e[0]]:1)]).filter(e=>e[1]>0);return o.length?o:L;}
 function mixFrame(seed,menu,mix){if(!mix||!mix.frame)return null;const L=mixed(menu,mix.frame);return KMH.pickW(seed,'frame',L);}
 const has=(avail,k)=>!avail?true:Array.isArray(avail)?avail.indexOf(k)>=0:!!avail[k];
 function lotPick(lot,o){o=o||{};
  const world=o.world|0,seed=lotSeed(world,lot.id);
  /* the lot's kit: buildingMix when the district mixes kits, its naming from o.kits */
  let kitId=null,kit=o.kit||{};
  if(o.policy){kitId=KMH.pickBuildingKit(seed,lot.id,o.policy);if(o.kits&&o.kits[kitId])kit=o.kits[kitId];}
  const wealths=kit.wealths||WEALTHS,wealth=lot.cls;if(wealths.indexOf(wealth)<0)return null;
  const share=o.fixedShare==null?.25:o.fixedShare;
  if(KMH.u(seed,'fixed',0)<share){const f=o.factors||{};
   const L=((o.fixed||{})[wealth]||[]).filter(e=>has(o.avail,e[0])).map(e=>[e[0],e[1]*(f[e[0]]!=null?f[e[0]]:1)]).filter(e=>e[1]>0);
   if(L.length){const key=KMH.pickW(seed,'fixedKey',L);return{modular:false,key,v:Math.floor(KMH.u(seed,'fixedV',0)*8),seed,kit:kitId,opts:null,lot};}}
  const key=kit.key?kit.key(wealth):'mod_'+wealth,wi=wealths.indexOf(wealth);
  const opts={v:0,id:o.simId!=null?houseId(o.simId,lot.id):String(lot.id),world};
  if(o.mix!=null)opts.mix=o.mix;
  let v=null,s=seed;
  if(o.menu){const n=typeof o.menu==='number'?o.menu:o.menu.n;v=Math.floor(KMH.u(seed,'menu',0)*n);s=kit.seedOf?kit.seedOf(wealth,v)>>>0:KMH.seedFor(kit.base==null?0:kit.base,wi,v);
   /* a menu entry is the plain house: Godot packs no district's mix, so the page draws the plain one too (approx) */
   if(opts.mix){delete opts.mix;opts.approx=true;}}
  opts.v=v==null?0:v;if(v==null)opts.seed=s;
  return{modular:true,key,v,seed:s,kit:kitId,opts,lot};}
 /* a modular house in the fixed defs' terms; two match when kind, storeys and roof agree and the footprint is within tol */
 function twin(a,b,tol){if(a.kind!==b.kind||a.storeys!==b.storeys||(a.roof||null)!==(b.roof||null))return false;
  const near=(x,y)=>Math.abs(x-y)<=tol*Math.max(x,y);return near(a.w,b.w)&&near(a.d,b.d);}
 function distinctWeights(E,fixed,o){o=o||{};const n=nz(o.n,400),tol=o.tol==null?.15:o.tol,hi=o.hi==null?3:o.hi,plain=o.plain==null?1:o.plain,lo=o.lo==null?.5:o.lo;
  const share=o.twin==null?.05:o.twin;
  const kindOf=o.kindOf||(H=>H.frame.kind),roofOf=o.roofOf||(H=>H.frame.roof==null?null:H.frame.roof);
  const out={};
  for(const w of Object.keys(fixed)){if(!E.WEALTH[w]){out[w]=fixed[w].map(f=>[f.key,hi]);continue;}
   const M=[];for(let i=0;i<n;i++){const H=E.house({wealth:w,seed:K().hash(0x64697374,i,WEALTHS.indexOf(w)+1)});
    M.push({kind:kindOf(H),storeys:H.frame.storeys,roof:roofOf(H),w:H.lot.w==null?H.need.w:H.lot.w,d:H.lot.d==null?H.need.d:H.lot.d});}
   const kinds=new Set(M.map(m=>m.kind));
   out[w]=fixed[w].map(f=>{const t=M.filter(m=>twin(m,f,tol)).length/n;
    /* imitated: enough modular houses are its twin; plain: the modular set has its frame kind; distinct: neither */
    return[f.key,t>=share?lo:kinds.has(f.kind)?plain:hi];});}
  return out;}
 /* a kit's seed menu (PROPOSALS.md P3; kits/<kit>/mod-record.json, the json tools/kit_rooms.py --mod-record reads): entry <key>#v
    is the house E.house(menuEntry(rec, key, v)), the one the kit's drawer draws for (key, v). A def's seed [base, a, b] names
    seedFor's arguments, 'v' standing for the entry (default [base, a, 'v']); cycle {opt: [values]} an option the drawer cycles
    with v (values[v % n]), and a seed argument {cycle: [values]} the same; at {v: {opts}} one entry's own options; opts the def's
    fixed ones. */
 function menuSeed(d,v){const s=d.seed||[d.base,d.a==null?0:d.a,'v'];const a=s.map(x=>x==='v'?v:x&&x.cycle?x.cycle[v%x.cycle.length]:x);return KMH.seedFor(a[0],a[1],a[2]);}
 function menuEntry(rec,key,v){const d=rec.defs[key];if(!d)throw new Error('KMODHOUSE.menuEntry: no def '+key);const o=Object.assign({},d.opts||{});
  if(d.cycle)for(const k of Object.keys(d.cycle)){const L=d.cycle[k];o[k]=L[v%L.length];}
  if(d.at&&d.at[v])Object.assign(o,d.at[v]);
  return Object.assign(o,{wealth:o.wealth!=null?o.wealth:d.wealth,seed:menuSeed(d,v),id:key+'#'+v});}
 /* lotPick's kit naming from a menu: each wealth's def (the first by key; a def that cycles its wealth with v, or says lot: false
    (a regional variant a town names itself), names none) */
 function menuKit(rec){const by={},wealths=[];
  for(const k of Object.keys(rec.defs).sort()){const d=rec.defs[k];if((d.cycle&&d.cycle.wealth)||d.lot===false)continue;if(!(d.wealth in by)){by[d.wealth]=k;wealths.push(d.wealth);}}
  return{key:w=>by[w],wealths,n:rec.n,seedOf:(w,v)=>menuSeed(rec.defs[by[w]],v),entry:(w,v)=>menuEntry(rec,by[w],v)};}
 Object.assign(KMH,{idHash,lotSeed,houseId,mixed,mixFrame,lotPick,distinctWeights,menuSeed,menuEntry,menuKit});
 if(typeof module!=='undefined')module.exports=KMH;
})();
