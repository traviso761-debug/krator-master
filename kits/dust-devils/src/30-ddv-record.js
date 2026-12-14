/* ================================================================= DUST-DEVILS: the record (kits/dust-devils/PLAN.md, step DD0)
   [G data]: plain records and pure functions; no three.js, no DOM. BF-12, the Dust-Devils (Dast' Difał): a Free Dasri local group
   that left the council's grazing compacts and raids the Empire's highway oases between Verge and Eidolon. Boss Old Woman Crow,
   war leader Laughs-at-Walls (lore/PLAN-DASRI-SPLIT.md; the proposal doc, Travis's "good", 2026-12-14). 4x-ddv-*.js draw from these
   numbers.
     DDVFIX.PIECES      the kit's fourteen pieces: lot (w, d), height, role, tags, openings (each with its closer), rooms where lived in
     DDVFIX.item(id)    a piece's kits/interiors item (null for an open piece)
     DDVFIX.check(id)   the rules a piece keeps (doors a body passes; every opening closed: no black void, Travis 2026-12-10)
     DDVFIX.openings(p) the opening rule alone, on any piece-shaped record (the negative test feeds it a fault)
     DDVFIX.SITES       the two seasonal HQs (summer the Crow's Table, winter the Thorn) on the 5.1 model, as canyon sites
     DDVFIX.hq(o)       KCAMP.outlawHQ (core/camp 52) on the canyon form with the band's census, mounts and kit slots, for a season
     DDVFIX.plan(rec)   the HQ's pieces laid in the programme's spine order: [{id, slot, key, x, z, ry, w, d}], every lot apart
     DDVFIX.tinajaHolds(rec)  the rock-pool cisterns hold the store's water (godot/krator/CARGO.md: the pool's volume, its fill)
   Front is +z; a lot is centred on 0. Seeds: a placement is KRAND.hash of (world, 'ddv:' + hq id, slot, index), never a draw count. */
const DDVFIX=(function(){
 'use strict';
 const r2=v=>Math.round(v*100)/100,r3=v=>Math.round(v*1000)/1000;
 const DOOR_H_MIN=1.7,DOOR_W_MIN=.8;
 const CLOSERS=['hide','flap','leaf','plank','lattice','grille','mat'];
 /* openings: {at: 'door' | 'smoke' | 'vent' | 'gate', closer (one of CLOSERS; null is a void and fails the rule)} */
 const O=(at,closer)=>({at,closer});
 const PIECES={
  wickiup:{name:'a wickiup, bear grass over a bent oak frame, a hide door',w:6.4,d:6.4,h:3.0,R:2.5,rise:2.6,beds:5,types:['dwelling-single'],role:'beds',
   door:{w:1.0,h:1.75},room:'barracks',openings:[O('door','hide'),O('smoke','flap')],materials:['card.grass.thatch','bark.juniper','leather.buckskin']},
  blacktent:{name:'Old Woman Crow\'s black tent, goat-hair cloth on two rows of poles, the front wall laced, a door flap',w:11,d:7.4,h:3.2,L:9,W:5,ridge:2.7,eave:1.75,
   types:['dwelling-single'],role:'boss',door:{w:1.1,h:1.8},room:'audience',openings:[O('door','flap')],materials:['cloth.goathair.saha','cloth.wool']},
  ramada:{name:'a ramada, a brush shade on four juniper posts',w:7,d:5,h:3.0,L:6,W:4,postH:2.4,types:['dwelling-single'],role:'shade',openings:[],
   materials:['bark.mesquite','card.grass.dry']},
  shelter:{name:'the shelter: a granite overhang walled in dry stone, a plank door with a bar (the vault)',w:8,d:7,h:4.8,in:{w:4.2,d:3.2},wallH:2.2,
   types:['military'],role:'vault',door:{w:.9,h:1.75},room:'store',openings:[O('door','plank')],materials:['rock.granite.tor']},
  lodge:{name:'the captives\' lodge: a guarded brush lodge in two cells behind a pole lattice, lattice doors',w:7,d:4.4,h:2.8,cells:2,cellW:3,cellD:3.2,wallH:2.1,
   types:['military'],role:'cages',door:{w:.85,h:1.75},room:'cell',openings:[O('door','lattice'),O('door','lattice')],materials:['bark.mesquite','card.grass.dry']},
  breastwork:{name:'a breastwork: dry stone stacked between two tors, a loophole of brush, the pole gate',w:14,d:5,h:3.6,wallH:1.4,gate:{w:2.6,h:1.6},
   types:['military'],role:'gate',openings:[O('gate','lattice'),O('vent','mat')],materials:['rock.granite.tor']},
  tinaja:{name:'the tinaja: a rock pool in the granite that the band walls and roofs with brush against the sun (the store\'s water)',w:9,d:9,h:2.0,R:3.4,depth:1.3,fill:.85,
   types:['infrastructure'],role:'store',openings:[],materials:['rock.granite.tor','card.grass.dry']},
  roastpit:{name:'the roasting pit: agave hearts under a mound of stones and earth, the ring of the old fires',w:7,d:7,h:1.2,R:2.2,types:['industry'],role:'kitchen',
   hazard:{kind:'fire',gap:20},openings:[],materials:['ash.hearth','rock.granite.tor']},
  remuda:{name:'the remuda: a brush corral for the horses and the carrying camels, the drag-pole gate',w:26,d:26,h:2.0,R:12.5,mounts:80,
   types:['farm'],role:'mounts',openings:[O('gate','lattice')],materials:['bark.mesquite']},
  forge:{name:'the forge under a ramada: a stone hearth, goat-skin bellows, the anvil stone, the arrow-straightener',w:7,d:6,h:3.0,postH:2.4,types:['industry'],role:'forge',
   job:'smithing',hazard:{kind:'fire',gap:20},openings:[],materials:['rock.granite.tor','bark.mesquite']},
  trade:{name:'the trade jacal: upright poles daubed with mud, a hide door, where Shade\'s brokers buy (the fence)',w:7,d:6,h:3.2,in:{w:4,d:3.2},wallH:2.2,
   types:['market'],role:'fence',job:'trading',door:{w:1.0,h:1.8},room:'shop',openings:[O('door','hide'),O('vent','mat')],materials:['dzMud','dzReed']},
  handrock:{name:'the hand rock: a tor painted with the red horns over an open hand, where tribute is laid',w:6,d:5,h:3.2,types:['religious'],role:'tribute',
   openings:[],materials:['rock.danxia.handstencils']},
  sweat:{name:'a sweat lodge: a low dome of hides over willow, the stone pit inside, a hide door',w:4.4,d:4.4,h:1.6,R:1.4,rise:1.25,types:['religious'],role:'sweat',
   door:{w:.8,h:1.0},openings:[O('door','hide')],materials:['hide.panels.sewn']},
  dance:{name:'the dance ground: a ring of brush open to the east, the fire at its middle',w:16,d:16,h:2.2,R:7,gap:3,types:['religious'],role:'dance',openings:[],
   materials:['card.grass.dry','ash.hearth']}
 };
 /* the sweat lodge's door is a crawl (a body goes in on its knees): the only door under the standing minimum, by design */
 const CRAWL={sweat:true};
 const ids=Object.keys(PIECES);

 /* ---------------------------------------------------------------- rooms */
 function rect(x0,z0,x1,z1){return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];}
 function circ(r,n,cx,cz){const o=[];for(let i=0;i<n;i++){const a=i/n*Math.PI*2;o.push([r3((cx||0)+Math.sin(a)*r),r3((cz||0)+Math.cos(a)*r)]);}return o;}
 function item(id){const P=PIECES[id];if(!P||!P.room)return null;let rooms;
  if(id==='wickiup'){/* the room stays inside the dome's lining to its top (asbuilt: no shell inside the room) */const r=P.R-.6;rooms=[{id:'main',kind:P.room,poly:circ(r,14),y:.05,h:1.65,level:0,doors:[{at:[0,r3(r)],w:P.door.w,swing:'none',to:'street'}]}];}
  else if(id==='blacktent'){const hx=P.L/2-.25,hz=P.W/2-.25;rooms=[{id:'main',kind:P.room,poly:rect(-hx,-hz,hx,hz),y:.05,h:P.eave-.05,level:0,
   doors:[{at:[0,r3(hz)],w:P.door.w,swing:'none',to:'street'}]}];}
  else if(id==='lodge'){rooms=[];const x0=-P.cells*P.cellW/2;for(let i=0;i<P.cells;i++)rooms.push({id:'cell'+i,kind:P.room,
   poly:rect(x0+i*P.cellW+.1,-P.cellD/2+.1,x0+(i+1)*P.cellW-.1,P.cellD/2-.1),y:.05,h:P.wallH-.1,level:0,
   doors:[{at:[r3(x0+(i+.5)*P.cellW),r3(P.cellD/2-.1)],w:P.door.w,swing:'none',to:'street'}]});}
  else{const I=P.in;rooms=[{id:'main',kind:P.room,poly:rect(-I.w/2,-I.d/2,I.w/2,I.d/2),y:.1,h:P.wallH,level:0,doors:[{at:[0,r3(I.d/2)],w:P.door.w,swing:'none',to:'street'}]}];}
  return{key:'ddv-fix-'+id,name:'Dust-Devil '+P.name.split(':')[0].split(',')[0],set:'dustdevil',culture:'dustdevil',wealth:id==='blacktent'?.6:.35,types:P.types.slice(),
   residence:id==='wickiup'||id==='blacktent',house:id==='wickiup'||id==='blacktent',units:1,lot:[P.w,P.d],bodies:[],rooms};}

 /* ---------------------------------------------------------------- the rules */
 function openings(P){const o=[];for(const q of(P.openings||[]))if(!q.closer||CLOSERS.indexOf(q.closer)<0)o.push((P.name||'a piece').split(':')[0]+': a '+q.at+' with no closer (a black void)');return o;}
 function check(id){const P=PIECES[id],o=[];if(!P)return['unknown piece '+id];
  if(P.door&&!CRAWL[id]&&(P.door.h<DOOR_H_MIN||P.door.w<DOOR_W_MIN))o.push(id+': door '+P.door.w+' x '+P.door.h+' too small');
  o.push(...openings(P));
  if(P.room&&!(P.openings||[]).some(q=>q.at==='door'))o.push(id+': a room with no door in its openings');
  const it=item(id);if(it)for(const r of it.rooms)if(!r.doors.length)o.push(id+': room '+r.id+' has no door');
  if(id==='wickiup'&&P.rise<P.door.h+.4)o.push('the wickiup is too low over its door');
  if(id==='remuda'&&Math.PI*P.R*P.R<P.mounts*6)o.push('the remuda holds under 6 m2 a head');
  return o;}

 /* ---------------------------------------------------------------- the ground: two HQs by season (5.1 model, 2 km a px) */
 const SITES={
  summer:{name:'the Crow\'s Table',free:'K\'raa T\'aabał',px:[1199,995],ground:'sky island summit 1,800-2,300 m over 1,000-1,500 m desert, 13-15 C',
   canyon:{axis:[0,-1],width:44,length:420,wind:[0,1]},why:'grass and water on the summit while the plain burns'},
  winter:{name:'the Thorn',free:'Thurn',px:[1103,1061],ground:'a dry range at 1,950 m, 140 mm of rain, 14 C',
   canyon:{axis:[0,-1],width:38,length:380,wind:[0,-1]},why:'22 km off the Eidolon-Yuni trunk: the winter trains go by below it'}};
 /* the band (PLAN.md section 1): followers about 30%, 1.5 mounts a rider, the camp's own slots */
 const TUNE={followers:.30,mountsPer:1.5,bedsPer:PIECES.wickiup.beds,mountsPerRemuda:PIECES.remuda.mounts,captivesPerCell:4,pad:3,lookoutOut:8,maxPools:3};   /* a canyon floor has few rock pools: three at most */
 const KIT_SLOTS=[{kind:'ddv_shade',need:{area:30}},{kind:'ddv_sweat',need:{area:20}},{kind:'ddv_dance',need:{area:200}},
  {kind:'ddv_roastpit',need:{area:40},hazard:{kind:'fire',gap:20}}];
 const FILLS={boss:{fill:'piece',key:'ddv-blacktent'},vault:{fill:'piece',key:'ddv-shelter'},store:{fill:'piece',key:'ddv-tinaja'},
  cages:{fill:'piece',key:'ddv-lodge'},fence:{fill:'piece',key:'ddv-trade'},forge:{fill:'piece',key:'ddv-forge'},beds:{fill:'piece',key:'ddv-wickiup'},
  mounts:{fill:'piece',key:'ddv-remuda'},lookouts:{fill:'piece',key:'ddv-breastwork'},gate:{fill:'piece',key:'ddv-breastwork'},tribute:{fill:'piece',key:'ddv-handrock'}};
 const SLOT_PIECE={boss:'blacktent',vault:'shelter',store:'tinaja',cages:'lodge',fence:'trade',forge:'forge',beds:'wickiup',mounts:'remuda',lookouts:'breastwork',
  gate:'breastwork',tribute:'handrock',ddv_shade:'ramada',ddv_sweat:'sweat',ddv_dance:'dance',ddv_roastpit:'roastpit'};
 function censusOf(K,o){/* the programme's draw with the band's followers: draw once, then set followers to 30% and let raiders take the rest */
  const base=K.outlawHQ({id:o.id,world:o.world,faction:'BF-12',prefix:'ddv_',stage:o.stage,site:{form:'open',x:0,z:0},kit:[],fills:FILLS});
  if(base.error||!base.census||!base.census.total)return o.stage==='shattered'?0:undefined;
  const t=base.census.total,R=base.census.roles,f=Math.round(t*TUNE.followers);
  const roles={boss:R.boss,lieutenants:R.lieutenants,smiths:R.smiths,cooks:R.cooks,scouts:R.scouts,captives:R.captives,followers:f};
  roles.raiders=t-(roles.boss+roles.lieutenants+roles.smiths+roles.cooks+roles.scouts+roles.captives+f);
  return roles.raiders>0?{total:t,roles}:{total:t};}
 function hq(o){o=o||{};const K=typeof KCAMP!=='undefined'?KCAMP:o.KCAMP;if(!K||!K.outlawHQ)return{error:'core/camp/52-camp-outlaw-hq.js is not loaded'};
  const season=o.season||'summer',S=SITES[season];if(!S)return{error:'no season '+season};
  const id=o.id||('bf12-hq-'+season),stage=o.stage||'established',world=o.world==null?12:o.world;
  const census=o.census!=null?o.census:censusOf(K,{id,world,stage});
  const rec=K.outlawHQ({id,world,faction:'BF-12',prefix:'ddv_',stage,census,mountsPer:TUNE.mountsPer,
   site:{form:'canyon',x:0,z:0,axis:S.canyon.axis,width:S.canyon.width,length:S.canyon.length,wind:S.canyon.wind},kit:KIT_SLOTS,fills:FILLS,goods:{},
   containers:o.containers});
  if(rec.error)return rec;
  return Object.assign(rec,{season,site:S});}
 /* the pieces a slot takes */
 function countOf(s){const p=SLOT_PIECE[s.kind],n=s.need||{};
  if(s.kind==='beds')return Math.max(1,Math.ceil((n.beds||0)/TUNE.bedsPer));
  if(s.kind==='mounts')return Math.max(1,Math.ceil((n.mounts||0)/TUNE.mountsPerRemuda));
  if(s.kind==='cages')return Math.max(1,Math.ceil(Math.max(1,n.captives||0)/(TUNE.captivesPerCell*PIECES.lodge.cells)));
  if(s.kind==='store'){const w=(n.goods||[]).find(g=>g.good==='water');return Math.min(TUNE.maxPools,Math.max(1,Math.ceil((w?w.kg:0)/tinajaKg())));}
  if(s.kind==='lookouts')return 0;   /* the lookouts are breastworks on the rims, laid below */
  return p?1:0;}
 function tinajaKg(){const P=PIECES.tinaja;/* a half ellipsoid bowl R across, depth deep, filled to fill of its depth: the cap's volume */
  /* the bowl x^2/R^2 + y^2/c^2 <= 1 below the rim, filled to h from its floor: the integral of pi R^2 (1 - y^2/c^2) dy from c - h to c */
  const h=P.depth*P.fill,R=P.R,c=P.depth,y0=c-h,v=Math.PI*R*R*((c-y0)-(c*c*c-y0*y0*y0)/(3*c*c));return Math.round(v*1000);}
 /* the HQ's pieces in the spine's order: each slot's pieces in rows across the canyon floor, the spine re-measured to what they
    take (the programme's order and its fume gaps kept); the fence 12 m outside the mouth, the lookouts on the rims */
 function plan(rec){if(!rec||rec.error)return{error:rec&&rec.error||'no record',pieces:[]};
  const W=rec.spine.width,ax=rec.spine.axis,out=[],seg=rec.spine.segments.slice().sort((a,b)=>a.s0-b.s0);
  const seed=typeof KCAMP!=='undefined'?KCAMP.seedOf(rec.world==null?12:rec.world,'ddv:'+rec.id):0;
  const H=(a,b)=>typeof KRAND!=='undefined'?KRAND.hash(seed,a*131+b)/4294967296:.5;
  const at=(s,x)=>({x:r2(ax[0]*s-ax[1]*x),z:r2(ax[1]*s+ax[0]*x)}),yaw=r3(Math.atan2(-ax[0],-ax[1]));   /* fronts face the mouth */
  let s=0,prevEnd=0;const spine=[];
  seg.forEach((g,si)=>{const sl=rec.slots.find(q=>q.id===g.id);if(!sl)return;const pid=SLOT_PIECE[sl.kind],n=countOf(sl);
   s+=si?Math.max(0,g.s0-prevEnd):0;prevEnd=g.s1;if(!pid||!n){spine.push({id:g.id,s0:r2(s),s1:r2(s)});return;}
   const P=PIECES[pid],pw=P.w+TUNE.pad,pd=P.d+TUNE.pad,perRow=Math.max(1,Math.floor(W/pw)),rows=Math.ceil(n/perRow),s0=s;
   for(let i=0;i<n;i++){const row=Math.floor(i/perRow),inRow=Math.min(perRow,n-row*perRow),col=i%perRow,
     x=(col-(inRow-1)/2)*pw+(H(si,i)-.5)*Math.min(1,(W-inRow*pw)/2),sd=s0+pd*(row+.5);
    out.push(Object.assign({id:sl.id+':'+i,slot:sl.kind,piece:pid,key:'ddv-'+pid,ry:yaw,w:P.w,d:P.d},at(sd,x)));}
   s=s0+rows*pd;spine.push({id:g.id,s0:r2(s0),s1:r2(s)});});
  const fence=rec.slots.find(q=>q.kind==='fence');
  if(fence){const P=PIECES.trade;out.push(Object.assign({id:fence.id+':0',slot:'fence',piece:'trade',key:'ddv-trade',ry:yaw,w:P.w,d:P.d},at(-12-P.d/2,0)));}
  const look=rec.slots.find(q=>q.kind==='lookouts');
  if(look){const n=Math.max(2,look.need&&look.need.n!=null?look.need.n:2),P=PIECES.breastwork;for(let i=0;i<n;i++){const side=i%2?1:-1,sd=s*(i+1)/(n+1);
   out.push(Object.assign({id:look.id+':'+i,slot:'lookouts',piece:'breastwork',key:'ddv-breastwork',ry:r3(yaw+side*Math.PI/2),w:P.w,d:P.d},at(sd,side*(W/2+TUNE.lookoutOut))));}}
  return{pieces:out,spine,length:r2(s),width:W};}
 /* every lot apart: centres at least 0.8 of the sum of their half extents (the pieces are round or nearly) */
 function overlaps(pl){const o=[],P=pl.pieces||[];for(let i=0;i<P.length;i++)for(let j=i+1;j<P.length;j++){const a=P[i],b=P[j],ra=Math.max(a.w,a.d)/2,rb=Math.max(b.w,b.d)/2;
   if(Math.hypot(a.x-b.x,a.z-b.z)<(ra+rb)*.8)o.push(a.id+' x '+b.id);}return o;}
 function tinajaHolds(rec){const st=rec.slots.find(s=>s.kind==='store');if(!st)return{ok:false,why:'no store slot'};
  const w=(st.need.goods||[]).find(g=>g.good==='water'),n=countOf(st),cap=n*tinajaKg();return{ok:!w||w.kg<=cap,need:w?w.kg:0,holds:cap,pools:n};}
 const API={PIECES,ids,item,check,openings,CLOSERS,SITES,TUNE,KIT_SLOTS,FILLS,SLOT_PIECE,hq,plan,overlaps,tinajaKg,tinajaHolds,DOOR_H_MIN,DOOR_W_MIN};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
