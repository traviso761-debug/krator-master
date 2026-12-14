/* ================================================================= TIN-SKULLS: the sub-camps (PLAN.md, step T5)
   [G data]: plain records and pure functions; no three.js, no DOM. Runs only where core/camp is loaded (KCAMP): a page or a node
   test that takes core/camp gets the row; anything else skips it.
     KCAMP.CULTURES.tinskull    the sub-camp row on KCAMP.outlawCamp (core/camp/50-camp-outlaw.js): band 12-30, keys ts_*; the
                                tents are TSMOD shanties (88p) on the 'rim' or 'basin' site, the chief's a prime's
     TSCAMP.subCamp(o)          KCAMP.outlawCamp with the tinskull row, then the sand beds: two to four ambush pits along the road
                                a stage out from the best lookout, the way a Stalker triad lies (the farthest holds the band's
                                one harpooner, the nearer ones the blades): {..., sandbeds:[{id, x, z, ry, role}]}
     TSCAMP.TENT_FRAME          the TSMOD frame and rank each tent key is drawn as
   Test: node kits/tin-skulls/tests/test-tsfix.js. */
const TSCAMP=(function(){
 'use strict';
 const K=typeof KCAMP!=='undefined'?KCAMP:null;
 const TENT_FRAME={ts_tent_chief:{frame:'panel',rank:'prime'},ts_tent_family:{frame:'dugout',rank:'senior'},ts_tent:{frame:'ribtent',rank:'unit'},
  ts_leanto:{frame:'ribtent',rank:'unit'},ts_cache:{piece:'tsf-cages',what:'the loot under plates'},ts_forge:{piece:'tsf-plateshop'},ts_mount_line:{piece:'tsf-picket'}};
 const ROW={
  kind:function(k){
   if(/^ts_tent_chief/.test(k))return'chief';
   if(/^ts_tent_family/.test(k))return'dwelling';
   if(/^ts_(tent|leanto)$/.test(k))return'sleep';
   if(/^ts_cache/.test(k))return'council';
   if(/^ts_forge/.test(k))return'trade';
   if(/^ts_mount_line/.test(k))return'pen';
   return null;},
  households:{ts_tent_chief:1,ts_tent_family:1},
  household:[2,4],chiefHousehold:[3,5],sleepers:[2,3],
  work:{ts_cache:{role:'quartermaster',n:1},ts_forge:{role:'plate-smith',n:1},ts_mount_line:{role:'horseboy',n:1}},
  elderShare:.04,mountsPer:.5,wind:[.7071,.7071],formation:'ring',
  band:[12,30],idle:[['raider',.7],['scout',.3]],
  program:{tents:[{key:'ts_tent_chief',n:1},{key:'ts_tent_family',n:2},{key:'ts_tent',n:4},{key:'ts_leanto',n:4},{key:'ts_cache',n:1},{key:'ts_forge',n:1}],
   pens:[{key:'ts_mount_line',n:1}]},
  pending:{
   ts_tent_chief:{w:9.6,d:8.4,h:3.2,what:'the lieutenant\'s plated panel shack'},
   ts_tent_family:{w:6.6,d:7.2,h:3.0,what:'a senior unit\'s dugout'},
   ts_tent:{w:6.0,d:7.2,h:2.8,what:'a rib tent'},
   ts_leanto:{w:6.0,d:7.2,h:2.8,what:'a rib tent'},
   ts_cache:{w:8,d:4.4,h:2.8,what:'the loot under plates, beside the yard cages'},
   ts_forge:{w:12,d:9,h:5.2,what:'a field plate shop'},
   ts_mount_line:{w:16,d:5,h:2.6,what:'a picket line with a wind screen'}
  }
 };
 if(K&&K.CULTURES&&!K.CULTURES.tinskull)K.CULTURES.tinskull=ROW;
 function along(road){const out=[];let s=0;for(let i=0;i<road.length;i++){if(i)s+=Math.hypot(road[i][0]-road[i-1][0],road[i][1]-road[i-1][1]);out.push(s);}return out;}
 function at(road,S,s){for(let i=1;i<road.length;i++)if(S[i]>=s||i===road.length-1){const t=Math.min(1,Math.max(0,(s-S[i-1])/((S[i]-S[i-1])||1)));
   const a=road[i-1],b=road[i];return{x:a[0]+(b[0]-a[0])*t,z:a[1]+(b[1]-a[1])*t,dx:(b[0]-a[0])/((S[i]-S[i-1])||1),dz:(b[1]-a[1])/((S[i]-S[i-1])||1)};}
  return{x:road[0][0],z:road[0][1],dx:1,dz:0};}
 function subCamp(o){if(!K||!K.outlawCamp)return{id:o.id,error:'core/camp is not loaded'};
  const C=K.outlawCamp(Object.assign({},o,{culture:'tinskull'}));if(C.error)return C;
  /* the sand beds: along the road from the point nearest the best lookout, 2-4 pits 25 m apart, 7 m off the road on its far side */
  const R=o.road,S=along(R),L0=C.lookouts[0],seed=K.seedOf(o.world,'sandbeds:'+o.id);
  let best=0,bd=1e18;for(let s=0;s<=S[S.length-1];s+=5){const p=at(R,S,s),d=Math.hypot(p.x-L0.x,p.z-L0.z);if(d<bd){bd=d;best=s;}}
  const n=2+Math.floor(KRAND.hash(seed,1)/4294967296*3),beds=[];
  for(let i=0;i<n;i++){const s=Math.min(S[S.length-1],best+i*25),p=at(R,S,s),nx=-p.dz,nz=p.dx,side=((L0.x-p.x)*nx+(L0.z-p.z)*nz)>0?-1:1;
   beds.push({id:o.id+':sandbed'+i,key:'tsf-sandbed',x:+(p.x+side*nx*7).toFixed(2),z:+(p.z+side*nz*7).toFixed(2),ry:+Math.atan2(p.dx,p.dz).toFixed(4),
    role:i===n-1?'harpooner':'blade'});}
  C.sandbeds=beds;return C;}
 const API={ROW,TENT_FRAME,subCamp};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
