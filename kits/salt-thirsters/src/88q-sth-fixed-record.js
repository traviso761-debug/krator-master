/* ================================================================= SALT-THIRSTERS: the HQ's fixed pieces, the record (PLAN.md, step S3)
   [G data]: plain records and pure functions; no three.js, no DOM. The HQ in its fallen Ancient culvert and the pieces its
   slots are filled with (core/camp/outlaws/54-camp-salt-thirsters.js FILLS), drawn by 88s-sth-fixed.js from these numbers:
     culvert   the triple-barrel culvert itself (three barrels 5 m by 4 m, 120 m long, walls 0.6 m): the north barrel dammed at its
               west end into the cistern, two roof breaks (the court's light shaft, the forge's smoke hole), the breaches through
               the inner walls (the sluice by the court, two hide-curtained), the chambers' partitions, the west mouth's door to
               the dry market, the east mouth's gate, the wing walls and the embankment
     court     Dry-Tongue's court under the light shaft (middle barrel, 18 m): the slab dais, his seat of a cart bench on salt
               sacks, the cracked waterskin, the sluice's grille door with its wheel-and-chain lock beside the seat
     vault     the strongbox under the dais: a slab-lined pit under a grille, iron-bound chests of silver and Train seals
     stores    the dry store (north barrel, 24 m east of the dam): grain jars in rows, the stolen salt in sacks on slabs
     cistern   the dammed barrel (30 m by 5 m, 2 m deep: 300 m3), the dam, the sluice, the dipping steps
     cages     the captives' cells (south barrel, 16 m): trash-rack grilles across the barrel, a hide over each
     forge     the forge under the south barrel's break (12 m): a slab hearth, hide bellows, a rail-iron anvil, the quench jar
     market    the dry market outside the west mouth (the fence): striped awnings, slab tables, the steelyard, the take
     pen       the donkey and camel pen outside the west mouth: a ring of wrecked wagons and rubble, the trough, fodder
     gate      the east mouth's gate: a sack-and-slab wall across the middle barrel, the plank door with its grille wicket
     hide      a lookout's hide on the scarp: a rubble sangar roofed with sacking
     cairn     the drop cairn where a caravan leaves its water ransom, Dry-Tongue's cracked waterskin on its pole
     barricade a highway camp's barricade of wrecked wagons across the way in
   Each piece's lot (w, d), its height, its containers (what it holds, by good: never more than they hold; godot/krator/CARGO.md)
   and, where it has rooms, its kits/interiors item. Front is +z; the lot is centred on 0. A barrel piece runs along x. */
const STHFIX=(function(){
 'use strict';
 const r3=v=>Math.round(v*1000)/1000;
 const M=(typeof STHMOD!=='undefined')?STHMOD:(typeof require==='function'?require('./88p-sth-mod-record.js'):null);
 const B=M.BARREL,WALL_T=M.WALL_T,DOOR_H=1.9,DOOR_W=1.0;
 /* the culvert as the HQ module lays it (core/camp/outlaws/54 CULVERT; check() holds the two together when both are loaded) */
 const CULVERT={L:120,x0:-60,x1:60,z:{north:-(B.w+B.wall),middle:0,south:B.w+B.wall},
  breaks:[{id:'court-break',barrel:'middle',x0:-37,x1:-27},{id:'forge-break',barrel:'south',x0:43,x1:55}],
  dam:{barrel:'north',x:-58,x1:-28,depth:2},
  breaches:[{id:'sluice',between:['north','middle'],x:-32,w:1.2,h:2,door:'grille'},{id:'n-m',between:['north','middle'],x:12,w:1.1,h:1.9,door:'hide'},
   {id:'m-s',between:['middle','south'],x:8,w:1.1,h:1.9,door:'hide'}],
  /* the partitions across a barrel (x, barrel): each with a doorway and a hide in it */
  partitions:[{barrel:'north',x:-26},{barrel:'north',x:-2},{barrel:'middle',x:-40},{barrel:'middle',x:-22},{barrel:'south',x:-22},{barrel:'south',x:-6},
   {barrel:'south',x:42},{barrel:'middle',x:56}]};
 const PIECES={
  culvert:{name:'the culvert, the HQ shell',w:132,d:32,h:7,types:['infrastructure'],role:'outlaw-hq'},
  court:{name:'the court of Dry-Tongue under the light shaft',L:18,w:19.4,d:8,h:5.4,breakX:[-6,4],dais:{x:-1,w:6.2,d:2.0},types:['civic'],role:'boss',room:'hall',
   door:{w:DOOR_W,h:DOOR_H}},
  vault:{name:'the strongbox under the dais',w:2.6,d:1.8,h:1.4,chest:{cap_kg:60,cap_m3:.12},n:5,types:['industry'],role:'vault',holds:'silver'},
  stores:{name:'the dry store',L:24,w:25.4,d:8,h:5.4,jar:{cap_kg:50,cap_m3:.07},sack:{cap_kg:50,cap_m3:.045},types:['industry'],role:'store'},
  cistern:{name:'the cistern behind the dam',L:30,w:31.4,d:8,h:5.4,depth:2,types:['infrastructure'],role:'cistern',holds:'water'},
  cages:{name:'the cells of the captives',L:16,w:17.4,d:8,h:5.4,cells:4,types:['infrastructure'],role:'cages',door:{w:.9,h:1.86}},
  forge:{name:'the forge under the smoke hole',L:12,w:13.4,d:8,h:5.4,breakX:[-6,5],types:['industry'],role:'forge',job:'smithing'},
  market:{name:'the dry market (the fence)',w:14,d:10,h:3.4,types:['market'],role:'fence',job:'trading'},
  pen:{name:'the donkey and camel pen',w:18,d:13,h:2.4,types:['farm'],role:'pen'},
  gate:{name:'the gate in the east mouth',w:6.4,d:3,h:5.4,door:{w:1.5,h:2.2},wicket:{w:.6,h:.8},types:['infrastructure'],role:'gate'},
  hide:{name:'a lookout hide on the scarp',w:4.4,d:4.4,h:2.2,types:['infrastructure'],role:'lookout'},
  cairn:{name:'the drop cairn',w:3,d:3,h:2.9,types:['infrastructure'],role:'tribute'},
  barricade:{name:'a barricade of wrecked wagons',w:10,d:4,h:2.4,types:['infrastructure'],role:'barricade'}
 };
 /* the store's stock for a census (KCAMP.outlawHQ's numbers: water 10 kg and grain 0.6 kg a head a day for 120 days, the
    salt 3,000 kg) and the containers drawn for it: the cistern, grain jars, salt sacks; the vault's silver (1.5 kg a head) */
 const STORE_DAYS=120,SALT_KG=3000,VAULT_KG=1.5;
 function stock(total){const P=PIECES;total=total==null?150:total;
  const water=total*10*STORE_DAYS,grain=total*.6*STORE_DAYS,silver=VAULT_KG*total;
  const cisternM3=(CULVERT.dam.x1-CULVERT.dam.x)*B.w*CULVERT.dam.depth;
  return{total,water,grain,salt:SALT_KG,silver,cisternM3,
   jars:Math.ceil(grain/P.stores.jar.cap_kg),sacks:Math.ceil(SALT_KG/P.stores.sack.cap_kg),chests:Math.ceil(silver/P.vault.chest.cap_kg)};}
 /* the item of a piece with rooms: the court is one room across the barrel between its two partitions, a hide door in each */
 function item(id){const P=PIECES[id];if(!P||!P.room)return null;
  const x0=r3(-P.L/2+WALL_T),x1=r3(P.L/2-WALL_T),z0=-B.w/2,z1=B.w/2;
  /* the room keeps off the dais (6.2 m by 2 m against the back wall, 1 m west of the centre: 88s) */
  const d0=r3(P.dais.x-P.dais.w/2),d1=r3(P.dais.x+P.dais.w/2),dz=r3(z0+P.dais.d);
  const rooms=[{id:'court',kind:P.room,poly:[[x0,z0],[d0,z0],[d0,dz],[d1,dz],[d1,z0],[x1,z0],[x1,z1],[x0,z1]],y:0,h:B.h,level:0,
   doors:[{at:[x0,0],w:P.door.w,swing:'none',to:'street'},{at:[x1,0],w:P.door.w,swing:'none',to:'street'}]}];
  return{key:'sth-fix-'+id,name:'Salt-Thirsters '+P.name,set:'salt-thirsters',culture:'saltthirster',wealth:.7,
   types:P.types.slice(),residence:true,house:true,units:1,lot:[P.w,P.d],bodies:[],rooms};}
 /* the rules a piece keeps */
 function check(id,o){const P=PIECES[id],f=[];if(!P)return['unknown piece '+id];o=o||{};
  if(P.door&&(P.door.h<M.DOOR_H_MIN||P.door.w<M.DOOR_W_MIN))f.push(id+': door '+P.door.w+' x '+P.door.h+' too small');
  const S=stock(o.total);
  if(id==='cistern'&&S.water>S.cisternM3*1000)f.push('the cistern holds '+S.cisternM3+' m3, the store needs '+(S.water/1000).toFixed(0)+' m3');
  if(id==='stores'){const aisle=M.PASSAGE,floor=(P.L-4.2-.6)*(B.w-aisle),per=.5*.5;if(S.jars*per>floor)f.push('the dry store\'s floor holds fewer jars and sacks than the stock needs');}
  if(id==='vault'&&S.chests>P.n)f.push('the vault draws '+P.n+' chests, the silver needs '+S.chests);
  if(id==='gate'&&(P.w>B.w+2*B.wall+.21||P.door.w+.5>B.w))f.push('the gate does not fit the barrel\'s mouth');
  if(P.L&&P.L+2*B.wall-.01>P.w)f.push(id+': the lot is shorter than the section');
  if(id==='culvert'&&typeof KCAMP!=='undefined'&&KCAMP.saltThirsters){const K=KCAMP.saltThirsters.CULVERT;
   if(K.barrel.L!==CULVERT.L||K.dam.x!==CULVERT.dam.x||K.dam.x1!==CULVERT.dam.x1)f.push('the culvert differs from core/camp\'s (54 CULVERT)');
   K.breaks.forEach((b,i)=>{const c=CULVERT.breaks[i];if(!c||c.x0!==b.x0||c.x1!==b.x1||c.barrel!==b.barrel)f.push('break '+b.id+' differs from core/camp\'s');});}
  const it=item(id);if(it)for(const r of it.rooms)if(!r.doors.length)f.push(id+': room '+r.id+' has no door');
  return f;}
 const API={PIECES,ids:Object.keys(PIECES),CULVERT,item,check,stock,STORE_DAYS,SALT_KG,VAULT_KG,DOOR_H,DOOR_W};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
