/* ================================================================= DUST-DEVILS: the sub-camps (PLAN.md, step DD2)
   [G data]: plain records and pure functions; no three.js, no DOM. Runs only where core/camp is loaded (KCAMP): a page or a node
   test that takes core/camp gets the row; anything else skips it.
     KCAMP.CULTURES.dust_devils  the sub-camp row on KCAMP.outlawCamp (core/camp/50-camp-outlaw.js): band 12-30, keys ddv_*; the
                                 tents are the kit's wickiups (a lieutenant's a ramada beside his), the mounts 1.5 a rider
     DDVCAMP.subCamp(o)          KCAMP.outlawCamp with the dust_devils row; then the horse herd's water: the camp's remuda by the
                                 nearest water given (o.water), or a dry camp that waters at night ({..., herd:{x, z, water}})
     DDVCAMP.SUBS                the sub-camps the plan names (PLAN.md section 2): the Bani Qaht by Esper, the Blaca crossing,
                                 the Loña reach, the trunk (in a surge)
   The row is registered from the kit, as kits/tin-skulls does, so kits/tents is untouched; a `free-dasri` tent dress is owed.
   Test: node kits/dust-devils/tests/test-ddv.js. */
const DDVCAMP=(function(){
 'use strict';
 const K=typeof KCAMP!=='undefined'?KCAMP:null;
 const TENT_PIECE={ddv_tent_chief:'ddv-wickiup',ddv_tent_family:'ddv-wickiup',ddv_tent:'ddv-wickiup',ddv_leanto:'ddv-ramada',ddv_cache:'ddv-lodge',
  ddv_forge:'ddv-forge',ddv_mount_line:'ddv-remuda'};
 const ROW={
  kind:function(k){
   if(/^ddv_tent_chief/.test(k))return'chief';
   if(/^ddv_tent_family/.test(k))return'dwelling';
   if(/^ddv_(tent|leanto)$/.test(k))return'sleep';
   if(/^ddv_cache/.test(k))return'council';
   if(/^ddv_forge/.test(k))return'trade';
   if(/^ddv_mount_line/.test(k))return'pen';
   return null;},
  households:{ddv_tent_chief:1,ddv_tent_family:1},
  household:[3,5],chiefHousehold:[4,6],sleepers:[3,5],
  work:{ddv_cache:{role:'quartermaster',n:1},ddv_forge:{role:'arrowsmith',n:1},ddv_mount_line:{role:'horse-herder',n:2}},
  elderShare:.06,mountsPer:1.5,wind:[0,1],formation:'scatter',
  band:[12,30],idle:[['raider',.75],['scout',.25]],
  program:{tents:[{key:'ddv_tent_chief',n:1},{key:'ddv_tent_family',n:2},{key:'ddv_tent',n:3},{key:'ddv_leanto',n:2},{key:'ddv_cache',n:1},{key:'ddv_forge',n:1}],
   pens:[{key:'ddv_mount_line',n:1}]},
  pending:{
   ddv_tent_chief:{w:6.4,d:6.4,h:3.0,what:'the lieutenant\'s wickiup'},ddv_tent_family:{w:6.4,d:6.4,h:3.0,what:'a family wickiup'},
   ddv_tent:{w:6.4,d:6.4,h:3.0,what:'a wickiup'},ddv_leanto:{w:7,d:5,h:3.0,what:'a ramada'},
   ddv_cache:{w:7,d:4.4,h:2.8,what:'the loot and a captive behind a pole lattice'},ddv_forge:{w:7,d:6,h:3.0,what:'a field forge under brush'},
   ddv_mount_line:{w:26,d:26,h:2.0,what:'a brush remuda'}}
 };
 if(K&&K.CULTURES&&!K.CULTURES.dust_devils)K.CULTURES.dust_devils=ROW;
 const SUBS=[{id:'bani-qaht',where:'12 km north-east of Esper, the baked hills (the Bani Qaht, 48, a client band over the 30 cap: they keep their own row)',client:true},
  {id:'blaca',where:'near W4 Riceford (1184,935), Rrivar Blaca\'s desert reach: the Talia-Upper Verge highway'},
  {id:'lona',where:'the lower Bruk Loña, from W6 Wagonhold (1240,960) to Upper Verge: the last leg into Verge'},
  {id:'trunk',where:'the Eidolon-Yuni trunk near W5 Windrock (about 1154,1064)',stage:'surge'}];
 function subCamp(o){if(!K||!K.outlawCamp)return{id:o.id,error:'core/camp is not loaded'};
  const C=K.outlawCamp(Object.assign({},o,{culture:'dust_devils'}));if(C.error)return C;
  const pen=(C.camp&&C.camp.records||[]).find(t=>/^ddv_mount_line/.test(t.key))||null,W=o.water||[];
  let best=null,bd=1e18;if(pen)for(const w of W){const d=Math.hypot(w.x-pen.x,w.z-pen.z);if(d<bd){bd=d;best=w;}}
  C.herd={x:pen?pen.x:null,z:pen?pen.z:null,water:best?{x:best.x,z:best.z,m:Math.round(bd)}:'a dry camp: the herd is watered at night'};
  return C;}
 const API={ROW,TENT_PIECE,SUBS,subCamp};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
