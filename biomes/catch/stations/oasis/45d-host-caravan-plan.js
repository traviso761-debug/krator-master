// ================================================================= HOST — Stair's oasis: the caravans' set pieces, THE PLAN (records)
// PLAN.md sections 6 and 10 (station 2) and openworld/catch-bowl/PLAN-SETPIECES.md section 4 ("the Theodiga bore's Stair
// mouth"): Stair is a glorified campground of ~750 people, the caravans passing through, a handful of merchants selling
// water, fodder, repairs and news at the prices the Catch allows, and the arcology divers working the ruin. This fragment
// says WHAT stands WHERE, as plain records keyed by stable ids; 80c-host-caravan.js draws them. Nothing here touches the
// browser: the records are what a Godot twin would read.
//   THE HALTS        four caravans camped round the campground's fire rings, one people's dress each (kits/tents): the
//                    loads unloaded into a wall on the upwind side, the tents in its lee with their doors on the fire, the
//                    camels' picket line downwind with a pack saddle laid for each beast, a fodder heap, the cook's tripod
//   THE MERCHANTS    the row at the Hill's foot: water, fodder, a saddler's and a smith's stall under awnings, the salt
//                    buyers' steelyard, and the Brotherhood of the Two Horns' sign
//   THE WATERING     the spring's east bank: a flagged draw stage down to the water, a shaduf, the troughs the beasts
//                    drink from, and the water board with the five oases' states chalked on it
//   THE DIVERS       the Theodiga tunnel's apron: the windlass over the first shaft, the licence board nobody reads, the
//                    tally of who went in and did not come out, the haul under a fly (Ancient alloy that came out of a dry
//                    ruin bright, energy cells in padded cases, scrap) and the divers' tents
//   THE SHRINE       a cairn with a horned skull where the crossing leaves the hollow northward
// GOODS ARE MASSES (godot/krator/CARGO.md, the owner 2026-12-04): each load is kilograms of a good with its bulk density, in
// containers with real holds (min(holds_kg, holds_m3 x density)); it is drawn as that many full-size containers, laid course
// by course on its bed; a load its bed cannot hold is an ERROR (CARAVAN.errors, the kit's check), never a picture.
const CARAVAN=(function(){
 const W=STAGE.seed,u=(cell,i,salt)=>KRAND.unit(KRAND.hash(W,cell,i,salt)),j=(cell,i,salt)=>u(cell,i,salt)-.5;
 // THE GOODS: packed kg per m3 and, for a counted good, a unit's kg (godot/krator/item_catalog.gd CANONICAL_TRADE_GOOD_MAP:
 // the same numbers; energy-cells and fodder are new here and owed to it, KNOWN_ISSUES.md)
 const GOODS={
  incense:{name:'frankincense and myrrh (resin tears)',kg_m3:500},cloth:{name:'cloth in bolts',kg_m3:450},
  potash:{name:'potash (the Catch\'s salts)',kg_m3:1000},alkali:{name:'alkali salt, soda and natron (the Catch\'s salts)',kg_m3:1100},
  tea:{name:'tea, pressed bricks',kg_m3:350},silk:{name:'raw silk',kg_m3:350},food:{name:'dates and dried apricots',kg_m3:750},
  fodder:{name:'fodder (chopped straw and lucerne, baled)',kg_m3:180},water:{name:'water',kg_m3:1000},
  'ancient-alloys':{name:'Ancient alloy stock (bright: out of a dry ruin)',kg_m3:3000},
  'energy-cells':{name:'Ancient energy cells, intact',kg_m3:1400,unit_kg:18},scrap:{name:'Ancient salvage, sorted',kg_m3:900}};
 // THE CONTAINERS: size [w, h, d] in metres, what it holds (holds_m3, holds_kg) and the prop that draws it. The first five
 // are BASE_CONTAINER_SPECS's own (item_catalog.gd); the rest are this page's, measured off their insides.
 const BOX={
  corded_bale:{size:[.96,.68,.74],m3:.44,kg:220,prop:'bale',name:'a corded bale'},
  salt_bale:{size:[.56,.34,.34],m3:.065,kg:75,prop:'matbale',name:'a salt bale in palm matting'},
  keg:{size:[.68,.88,.68],m3:.22,kg:240,prop:'keg',name:'a banded keg'},
  crate:{size:[.92,.72,.76],m3:.36,kg:380,prop:'crate',name:'a slatted crate'},
  strongbox:{size:[.86,.56,.58],m3:.16,kg:260,prop:'strongbox',name:'an iron-cornered strongbox'},
  resin_sack:{size:[.46,.36,.40],m3:.06,kg:28,prop:'sack',name:'a resin sack'},
  grain_sack:{size:[.78,.34,.50],m3:.075,kg:60,prop:'sack',name:'a sack'},
  fodder_bale:{size:[.90,.44,.50],m3:.18,kg:40,prop:'hay',name:'a fodder bale'},
  cell_case:{size:[.62,.42,.46],m3:.07,kg:110,prop:'cellcase',name:'a padded cell case'},
  qirba:{size:[.70,.30,.42],m3:.032,kg:32,prop:'qirba',name:'a water skin (qirba)'},
  jar:{size:[.46,.64,.46],m3:.045,kg:45,prop:'jar',name:'a water jar'}};
 const holds=(box,good)=>{const B=BOX[box],G=GOODS[good];let kg=Math.min(B.kg,B.m3*G.kg_m3);if(G.unit_kg)kg=Math.floor(kg/G.unit_kg)*G.unit_kg;return kg;};
 const P=[],ERR=[],KEEP=[];   /* the pieces; the errors (a load over its bed); the discs no plant takes */
 const put=o=>{P.push(o);return o;};
 const rot=(x,z,a)=>[x*Math.cos(a)-z*Math.sin(a),x*Math.sin(a)+z*Math.cos(a)];
 // A LOAD on its bed: n = ceil(kg / holds) full-size containers, course by course (the bottom course first, then the next
 // set back by half a unit), along a bed `len` long and `rows` deep, `courses` high. The bed is its capacity.
 function load(id,good,kg,box,x,z,ry,len,rows,courses,name){const B=BOX[box],per=holds(box,good),n=Math.ceil(kg/per);
  const along=Math.max(1,Math.floor(len/(B.size[0]+.04))),cap=along*rows*courses,units=[];
  if(n>cap)ERR.push(id+': '+kg+' kg of '+good+' wants '+n+' '+box+' (each holds '+per+' kg), its bed takes '+cap);
  for(let k=0;k<Math.min(n,cap);k++){const c=Math.floor(k/(along*rows)),r=Math.floor(k/along)%rows,a=k%along;
   units.push({k,lx:-along*(B.size[0]+.04)/2+(a+.5)*(B.size[0]+.04),ly:c*B.size[1]*.96,lz:(r-(rows-1)/2)*(B.size[2]+.03),
    ry:j(id.length*31+k,k,3)*.12,kg:Math.min(per,kg-k*per)});}
  const drawn=units.reduce((s,U)=>s+U.kg,0);
  if(drawn+1e-6<kg&&n<=cap)ERR.push(id+': '+kg+' kg laid as '+drawn.toFixed(1)+' kg');
  KEEP.push([x,z,len/2+1.5]);
  return put({id,kind:'load',good,kg,box,per,units,x,z,ry,len,rows,courses,cap,name:name||(GOODS[good].name+': '+kg+' kg in '+units.length+' x '+B.name+' ('+per+' kg each)')});}
 const at=(o,d,a)=>[o[0]+Math.cos(a)*d,o[1]+Math.sin(a)*d];
 const face=(x,z,tx,tz)=>Math.atan2(tx-x,tz-z);   /* ry turning a piece's +z toward (tx, tz) */
 const UP=Math.atan2(-WIND[1],-WIND[0]);           /* the bearing (in the x-z plane) the wind comes FROM */

 // ---------------------------------------------------------------- THE HALTS: four caravans round the campground's fire rings
 // people (the four peoples whose roads meet here, PLAN.md section 6), the tents' dress (kits/tents TN_DRESS), camels,
 // what the loads are, and the tents (a def, a bearing off the fire, a distance)
 const HALTS=[
  {id:'h1',people:'Izani',culture:'iziz',dress:'iziz',fire:[60,-20],camels:18,name:'An Izani caravan from Mantis, resin and cloth for Xanadu',
   loads:[['incense',1100,'resin_sack',2],['cloth',1600,'corded_bale',1]],tents:[['tn-ridge-m',0.9,11],['tn-bell-m',-0.8,10],['tn-ridge-l',2.4,13]]},
  {id:'h2',people:'Dasri',culture:'dasri',dress:'dasri',fire:[150,90],camels:22,name:'A Dasri salt train, the Catch\'s potash and natron going north',
   loads:[['potash',2100,'salt_bale',2],['alkali',1680,'keg',1]],tents:[['tn-marquee-m',1.0,12],['tn-ridge-m',-0.9,10],['tn-screen-s',2.6,8]]},
  {id:'h3',people:'Yuni',culture:'yuni',dress:'yuni',fire:[190,-60],camels:16,name:'A Yuni company, tea and silk out of Xanadu',
   loads:[['tea',1260,'crate',1],['silk',920,'corded_bale',1]],tents:[['tn-wedge-m',0.85,10],['tn-wedge-m',-0.85,10],['tn-fly-l',2.5,12]]},
  {id:'h4',people:'Dasri',culture:'dasri',dress:'dasri',fire:[90,180],camels:14,name:'Dasri drovers hired by a Xanadui factor, dates and fodder for the crossing',
   loads:[['food',1500,'grain_sack',2],['fodder',960,'fodder_bale',2]],tents:[['tn-bell-m',0.95,10],['tn-ridge-m',-0.9,11]]}];
 HALTS.forEach((H,hi)=>{const F=H.fire,down=UP+Math.PI;H.tentsAt=[];
  // the load wall, 7 m upwind of the fire, across the wind; a second load beside it
  const wa=UP+j(hi,0,1)*.25;let off=-((H.loads.length-1)/2)*7.5;
  H.loads.forEach((L,li)=>{const B=BOX[L[2]],len=6.5,c=at(F,7.5+B.size[2]*L[3]/2,wa),side=off+li*7.5,
   x=c[0]+Math.cos(wa+Math.PI/2)*side,z=c[1]+Math.sin(wa+Math.PI/2)*side;
   load(H.id+'.load.'+L[0],L[0],L[1],L[2],x,z,face(x,z,F[0],F[1]),len,L[3],4);});
  // the tents in the wall's lee, their doors on the fire
  H.tents.forEach((T,ti)=>{const a=down+T[1]+j(hi,ti,2)*.15,p=at(F,T[2],a);
   H.tentsAt.push(put({id:H.id+'.tent.'+ti,kind:'tent',def:T[0],dress:H.dress,culture:H.culture,x:p[0],z:p[1],ry:face(p[0],p[1],F[0],F[1]),cell:hi+1,index:ti,
    name:'A tent of '+H.name.charAt(0).toLowerCase()+H.name.slice(1)}));KEEP.push([p[0],p[1],8]);});
  // the picket line downwind: a ground rope on stakes, a pack saddle laid for each camel, the fodder heap at its end
  const pc=at(F,24,down+j(hi,1,4)*.3),pa=down+Math.PI/2,plen=Math.max(12,H.camels*1.2);
  put({id:H.id+'.picket',kind:'picket',x:pc[0],z:pc[1],ry:pa,len:plen,stakes:Math.ceil(plen/3)+1,name:'The camels\' picket line ('+H.camels+' beasts, a ground rope on stakes)'});
  const sd=at(pc,2.6,down);
  put({id:H.id+'.saddles',kind:'saddles',x:sd[0],z:sd[1],ry:pa,len:plen,n:H.camels,name:'Pack saddles (hawiya), one laid for each camel'});
  const fh=at(at(pc,plen/2+2.5,pa),0,0);
  put({id:H.id+'.fodder',kind:'fodderheap',x:fh[0],z:fh[1],ry:pa,r:1.6,h:1.1,name:'The beasts\' fodder heap (chopped straw)'});
  KEEP.push([pc[0],pc[1],plen/2+4]);
  // at the fire: the cook's tripod and pot, two rugs, a stand of water skins
  put({id:H.id+'.tripod',kind:'tripod',x:F[0],z:F[1],ry:j(hi,2,5)*3,name:'The cook\'s tripod and pot over the fire ring'});
  [[2.6,UP+.9],[2.8,UP-1.0]].forEach((r,ri)=>{const p=at(F,r[0],r[1]);put({id:H.id+'.rug.'+ri,kind:'rug',x:p[0],z:p[1],ry:face(p[0],p[1],F[0],F[1])+Math.PI/2,w:2.2,d:1.4,name:'A rug laid by the fire'});});
  {const p=at(F,4.5,down+.35);put({id:H.id+'.skins',kind:'skinstand',x:p[0],z:p[1],ry:j(hi,3,6)*3,n:4,name:'A stand of water skins (qirba), full, hung in the shade'});}
  KEEP.push([F[0],F[1],16]);});

 // ---------------------------------------------------------------- THE MERCHANTS' ROW: the Hill's foot, facing west over the campground
 const ROWX=252,ROW=[
  {id:'m1',z:-6,what:'water',name:'The water seller (jars and skins, at the price the Catch allows)'},
  {id:'m2',z:20,what:'fodder',name:'The fodder seller'},
  {id:'m3',z:46,what:'saddler',name:'The saddler and rope-maker (repairs)'},
  {id:'m4',z:72,what:'smith',name:'The smith (shoes, rings, the caravans\' ironwork)'},
  {id:'m5',z:98,what:'salt',name:'The salt buyers (potash and natron weighed for the north)'}];
 ROW.forEach((M,mi)=>{const x=ROWX+j(9,mi,1)*2,z=M.z,ry=-Math.PI/2+j(9,mi,2)*.1;
  put({id:M.id+'.awning',kind:'tent',def:'tn-awning-m',dress:mi%2?'yuni':'iziz',culture:mi%2?'yuni':'iziz',x,z,ry,cell:9,index:mi,name:M.name+': the awning'});
  put({id:M.id+'.counter',kind:'counter',x:x-1.4,z,ry,w:3.2,name:M.name+': the counter (planks on trestles)'});KEEP.push([x,z,7]);
  const fx=x-3.2;   /* the ground in front of the counter */
  if(M.what==='water'){load(M.id+'.jars','water',540,'jar',fx,z-1.2,ry,3.2,2,1,'Water for sale: 540 kg in jars');load(M.id+'.skins','water',320,'qirba',fx-.6,z+1.9,ry,3.4,3,1,'Water for sale: 320 kg in skins');}
  if(M.what==='fodder')load(M.id+'.bales','fodder',1000,'fodder_bale',fx-.4,z,ry,4.4,2,4);   /* 31 bales of 32.4 kg (a bale fills by volume first): the bed takes 32 */
  if(M.what==='saddler')put({id:M.id+'.saddles',kind:'saddles',x:fx,z,ry:Math.PI/2,len:4.2,n:3,name:'Pack saddles under repair'}),put({id:M.id+'.coils',kind:'coils',x:fx-1.6,z:z+1.2,n:5,name:'Rope coils, goat-hair and palm-fibre'});
  if(M.what==='smith')put({id:M.id+'.anvil',kind:'anvil',x:fx,z,ry,name:'The smith\'s anvil on its stump, the hearth and bellows'});
  if(M.what==='salt'){put({id:M.id+'.steelyard',kind:'steelyard',x:fx-1.5,z,ry,name:'The salt buyers\' steelyard: a weigh beam on a tripod, its pans and stone weights'});
   load(M.id+'.bought','potash',900,'salt_bale',fx+.2,z+2.6,ry,3.4,2,2,'Potash bought and weighed: 900 kg in salt bales');}});
 {const x=ROWX-6,z=-22;put({id:'m.sign',kind:'hornsign',x,z,ry:-Math.PI/2,name:'The Brotherhood of the Two Horns\' sign (the guides\' guild: the passes\' tally falls due to them)'});KEEP.push([x,z,3]);}

 // ---------------------------------------------------------------- THE WATERING: the spring's east bank
 {const cx=POOL.x,cz=POOL.z,a0=Math.atan2(0,1);   /* due east of the pool */
  const st=at([cx,cz],POOL.r-2,a0);put({id:'w.stage',kind:'stage',x:st[0],z:st[1],ry:face(st[0],st[1],cx,cz),w:4,len:9,steps:5,name:'The draw stage: flagstone steps down into the spring'});
  const sh=at([cx,cz],POOL.r+1,a0-.32);put({id:'w.shaduf',kind:'shaduf',x:sh[0],z:sh[1],ry:face(sh[0],sh[1],cx,cz),name:'A shaduf: a sweep on two posts, a stone for its counterweight, a leather bucket'});
  for(let k=0;k<4;k++){const p=at([cx,cz],POOL.r+14,a0+.12-k*.115);put({id:'w.trough.'+k,kind:'trough',x:p[0],z:p[1],ry:face(p[0],p[1],cx,cz)+Math.PI/2,len:3.6,name:'A watering trough of cut stone (the beasts drink here, not at the spring)'});}
  const bd=at([cx,cz],POOL.r+26,a0-.55);put({id:'w.board',kind:'waterboard',x:bd[0],z:bd[1],ry:face(bd[0],bd[1],CAMP.x,CAMP.z),
   name:'The water board: the five oases\' states chalked in four tongues (Yuni, Izani, Dasri, Xanadui)'});   /* the oases' names: CATCH.OASES, read when it is drawn (80c) */
  KEEP.push([st[0],st[1],7],[sh[0],sh[1],5],[at([cx,cz],POOL.r+14,a0-.06)[0],at([cx,cz],POOL.r+14,a0-.06)[1],12],[bd[0],bd[1],3]);}

 // ---------------------------------------------------------------- THE DIVERS: the Theodiga tunnel's apron (PLAN-SETPIECES.md section 4)
 {const PX=PORTAL.x-18,PZ=PORTAL.z;
  put({id:'d.shaft',kind:'windlass',x:PX-6,z:PZ-34,ry:face(PX-6,PZ-34,PX,PZ),name:'The windlass over the first shaft (the divers go down here; the tunnel\'s seal is a rubble plug deep inside)'});
  put({id:'d.licence',kind:'board',x:PX+4,z:PZ+14,ry:-Math.PI/2,name:'The licence board nobody reads (the merchants\' terms for a diving band)'});
  put({id:'d.tally',kind:'tally',x:PX+3,z:PZ-14,ry:-Math.PI/2,n:31,name:'The tally post: a notch for each diver who went in and did not come out'});
  put({id:'d.fly',kind:'tent',def:'tn-fly-l',dress:'yuni',culture:'yuni',x:PX-26,z:PZ+24,ry:face(PX-26,PZ+24,PX,PZ),cell:12,index:0,name:'The divers\' fly over the haul'});
  load('d.alloy','ancient-alloys',1150,'strongbox',PX-26,PZ+22,face(PX-26,PZ+22,PX,PZ),3.6,2,2,'The haul: 1,150 kg of Ancient alloy, bright, in strongboxes');
  load('d.cells','energy-cells',630,'cell_case',PX-26,PZ+26.6,face(PX-26,PZ+26.6,PX,PZ),3.4,1,2,'The haul: 35 energy cells (630 kg), intact, in padded cases');
  load('d.scrap','scrap',1400,'crate',PX-34,PZ+30,face(PX-34,PZ+30,PX,PZ),4.2,1,2,'Ancient salvage, sorted: 1,400 kg in crates');
  [['tn-wedge-m',-34,-6],['tn-wedge-m',-36,8]].forEach((T,ti)=>put({id:'d.tent.'+ti,kind:'tent',def:T[0],dress:'yuni',culture:'yuni',x:PX+T[1],z:PZ+T[2],ry:face(PX+T[1],PZ+T[2],PORTAL.x-40,PORTAL.z+10),cell:12,index:ti+1,name:'A diving band\'s tent'}));
  put({id:'d.coils',kind:'coils',x:PX-2,z:PZ-40,n:4,name:'The divers\' ropes, coiled'});
  put({id:'d.ladder',kind:'ladders',x:PX+2,z:PZ-30,ry:.3,n:2,name:'Rope ladders and a pole ladder, laid by'});
  KEEP.push([PX-30,PZ+20,16],[PX-6,PZ-34,6],[PX+4,PZ,18]);}

 // ---------------------------------------------------------------- THE SHRINE: where the crossing leaves the hollow northward
 {const x=-40,z=-360;put({id:'s.cairn',kind:'cairn',x,z,ry:.4,r:1.6,h:1.9,name:'A cairn shrine where the crossing leaves the hollow: a horned skull on it, salt cakes and coins in the stones (for the stage to the next oasis)'});KEEP.push([x,z,4]);}

 // the keep: no plant on a piece (45b's mask reads it)
 /* on(x, z): the set piece a point stands on (inside its disc proper, not the margin keep() fades over), or null */
 const on=(x,z)=>KEEP.find(k=>Math.hypot(x-k[0],z-k[1])<k[2])||null;
 const keep=(x,z)=>{let m=0;for(const k of KEEP){const d=Math.hypot(x-k[0],z-k[1]);if(d<k[2]+3)m=Math.max(m,smooth(k[2]+3,k[2],d));}return m;};
 // the plan's own check: every piece's id unique, no load over its bed, no two halts' pieces on each other
 function check(){const bad=ERR.slice(),ids=new Set();P.forEach(o=>{if(ids.has(o.id))bad.push('duplicate id '+o.id);ids.add(o.id);});
  const T=P.filter(o=>o.kind==='tent');for(let a=0;a<T.length;a++)for(let b=a+1;b<T.length;b++)if(Math.hypot(T[a].x-T[b].x,T[a].z-T[b].z)<5)bad.push(T[a].id+' on '+T[b].id);
  return bad;}
 return{GOODS,BOX,HALTS,ROW,pieces:P,errors:ERR,keep,on,check,holds,load};})();
caravanKeep=CARAVAN.keep;
