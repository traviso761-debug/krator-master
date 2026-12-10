// ================================================================= CORE — hall: a kit's spec (KHALL.spec)
// [G data]: plain records; no three.js, no DOM. A kit's halls are a SPEC on core/modhouse (KMODHOUSE), as its modular houses
// are, so a city, a census and a test read every kit's halls one way. The set-out, the layout and the lights are core/hall's
// (20, 30); a kit says only how its halls look and what its catalog holds:
//   const XHALL = KHALL.spec({name, kitId, idHead, culture, emblem: {owner: colour}, pieces: {bunk: {key, w, d}, ...},
//                             reuse: true | false, parts: {id: {name, ...}} (to rename or add), ids: {neutral: own}, cap})
//     name 'XHALL' (for errors), kitId, idHead ('xh.': a hall's id is idHead + its programme's id), culture (the kit's:
//     a guild's hall is its own culture's, a company's is its HOST's), emblem (a colour an owner: a trade, a tradition code,
//     'bourse'), pieces (the kit's catalog keys for KHALL.layout), reuse (true: the kit can draw an Ancient shell, so a
//     programme that asks for one is fitted into it: KHALL.SHELLS; false: it is set out new-built and frame.reuseOwed says so)
//   -> the engine (house, validate, edit, signature, PARTS, RULES...) and:
//     .hall({kind, trade, rank, masters | tradition, host, atm | bourse, seed, id, reuse})   the record
//     .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L)                 core/hall's, with the kit's pieces
//     .text(H), .programme(o), .rectGap, .EMBLEM, .spec (the def)
//   The parts are the same for every kit (a gate, what crowns it, a band, a sign, a window, the showpiece: gate.arch, gate.beam,
//   crown.roof, crown.parapet, band.rich, band.paint, sign.roundel, sign.board, win.wide, win.slit, show): a kit's drawer gives
//   each its own form, def.parts names it in the kit's words, and def.ids lets a kit keep ids its records were written with
//   (Xanadu's crown.gilt, kemar, paint, win.tib); E.ID(neutral) gives the kit's id.
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K||!K.setOut)throw new Error('core/hall: 10 and 20 first');
 K.spec=function(def){
  const KMH=root.KMODHOUSE||(typeof KMODHOUSE!=='undefined'?KMODHOUSE:null);if(!KMH)throw new Error('KHALL.spec: core/modhouse (KMODHOUSE) first');
  const r2=KMH.r2,pickW=KMH.pickW,ALL=['lodge','hall','great'];
  /* the parts, by neutral ids; a kit may keep ids of its own (def.ids: {neutral: its id}) and names what each is in its dress (def.parts) */
  const ID=k=>(def.ids&&def.ids[k])||k,PARTS={};
  const BASE={'gate.arch':{slot:'gate',wealth:ALL,tris:260,name:'arched gate'},'gate.beam':{slot:'gate',wealth:ALL,tris:120,name:'timber lintel on corbels'},
   'crown.roof':{slot:'gatecrown',wealth:['hall','great'],tris:700,name:'roof over the gate'},'crown.parapet':{slot:'gatecrown',wealth:ALL,tris:80,name:'raised parapet over the gate'},
   'band.rich':{slot:'band',wealth:ALL,tris:200,name:'moulded band under the eaves'},'band.paint':{slot:'band',wealth:ALL,tris:60,name:'painted band'},
   'sign.roundel':{slot:'sign',wealth:ALL,tris:90,name:'the owner\'s emblem, a roundel over the gate'},'sign.board':{slot:'sign',wealth:ALL,tris:40,name:'a painted board over the gate'},
   'win.wide':{slot:'win',wealth:ALL,tris:40,name:'window'},'win.slit':{slot:'win',wealth:ALL,tris:20,name:'slit window'},
   show:{slot:'show',wealth:ALL,tris:600,name:'what a visitor remembers, in the yard or on the street'}};
  for(const k in BASE)PARTS[ID(k)]=BASE[k];
  for(const k in(def.parts||{}))PARTS[k]=Object.assign({},PARTS[k]||{},def.parts[k]);
  const WEALTH={lodge:{frame:[['hallyard',1]]},hall:{frame:[['hallyard',1],['court',1]]},great:{frame:[['court',1]]}};
  const CAP=def.cap||{lodge:14000,hall:30000,great:60000},EMBLEM=def.emblem||{};
  function programme(o){if(o.prog)return o.prog;const kind=o.kind||(o.tradition?'company':o.bourse?'bourse':o.node?'chapter':'guild');
   if(kind==='chapter'){if(!K.chapter)throw new Error('KHALL.spec: core/hall 60 (the chapters) first');return K.chapter({node:o.node,monks:o.monks,lay:o.lay,rank:o.rank,seed:o.seed,culture:o.culture==null?(o.node?undefined:def.culture):o.culture,tower:o.tower});}
   if(kind==='bourse')return K.bourse(o.bourse);
   if(kind==='company')return K.company({tradition:o.tradition,kind:o.rank==='lodge'?'lodge':'hall',seed:o.seed,host:o.host==null?def.culture:o.host,atm:o.atm,reuse:def.reuse?o.reuse:null});
   return K.guild({trade:o.trade,rank:o.rank,masters:o.masters,seed:o.seed,culture:o.culture==null?def.culture:o.culture,patron:o.patron});}
  const wealthOf=P=>P.kind==='chapter'?(P.rank==='regional'?'great':P.rank==='chapter'?'hall':'lodge'):P.kind==='bourse'?'great':P.rank==='lodge'?'lodge':P.rank==='great'?'great':'hall';
  function frameOf(seed,wealth,_kind,o){o=o||{};const P=programme(Object.assign({},o,{seed}));
   return K.setOut(P,{shell:def.reuse&&o.reuse!==false?K.shellFor(P):null});}
  function styleOf(seed,wealth,F){const P=F.prog,key=P.kind==='guild'?P.trade:P.kind==='company'?P.tradition:P.kind==='chapter'?'order':'bourse';
   return{owner:key,kind:P.kind,emblem:EMBLEM[key]==null?0xc8a23a:EMBLEM[key],skin:'wash',lavish:r2(wealth==='great'?.9:wealth==='hall'?.6:.3)};}
  function fill(seed,wealth,F){const slots={},W=(a)=>a.map(q=>[ID(q[0]),q[1]]);
   slots.gate=F.prog.kind==='chapter'?ID('gate.arch'):pickW(seed,'gate',W(wealth==='lodge'?[['gate.beam',3],['gate.arch',1]]:[['gate.arch',3],['gate.beam',1]]));
   slots.gatecrown=wealth==='lodge'?ID('crown.parapet'):pickW(seed,'gatecrown',W(wealth==='great'?[['crown.roof',1]]:[['crown.roof',1],['crown.parapet',1]]));
   slots.band=pickW(seed,'band',W(wealth==='lodge'?[['band.paint',1]]:[['band.rich',2],['band.paint',1]]));
   slots.sign=pickW(seed,'sign',W([['sign.roundel',3],['sign.board',1]]));
   slots.win=F.prog.kind==='company'?pickW(seed,'win',W([['win.slit',2],['win.wide',1]])):ID('win.wide');
   slots.show='show';return slots;}
  const needOf=H=>({front:1.5,w:H.frame.span,d:H.frame.depth});
  const extraTris=H=>H.frame.ranges.reduce((t,q)=>t+420*q.levels.length,0)+H.frame.rooms.length*140+600;
  const RULES=Object.assign({},K.PLAN_RULES,{'under its cap':H=>H.tris>CAP[H.wealth]?[H.tris+' triangles over '+CAP[H.wealth]]:[]});
  const E=KMH.create({name:def.name,kitId:def.kitId,idPrefix:def.idPrefix||(def.name.toLowerCase()+'-'),defaultWealth:'hall',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:{},
   frameOf,styleOf,fill,needOf,extraTris,rules:RULES,signature:H=>[H.frame.prog.id,H.frame.kind,Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',')].join('|')});
  /* the Order's houses take the Order's furniture whatever the host (core/hall 60, KHALL.ORDER_PIECES): a chapter, or every hall of a
     spec that is the Order's own (def.order: Keepwell); def.orderPieces overrides a piece there */
  const piecesOf=H=>(def.order||H.frame.kind==='chapter')&&K.ORDER_PIECES?Object.assign({},def.pieces,K.ORDER_PIECES,def.orderPieces):def.pieces;
  const hall=o=>{o=o||{};const P=programme(o);return E.house(Object.assign({},o,{wealth:wealthOf(P),prog:P,seed:o.seed==null?P.seed:o.seed,id:o.id==null?(def.idHead||'')+P.id:o.id}));};
  return Object.assign(E,{hall,programme,EMBLEM,ID,spec:def,rectGap:K.rectGap,FRONT0:K.FRONT0,UPPER:K.UPPER,SHED:K.SHED,
   text:H=>K.planText(H,E.PARTS[H.slots.gate]?E.PARTS[H.slots.gate].name:null),
   layout:H=>K.layout(H,piecesOf(H)),layoutFaults:(H,L)=>K.layoutFaults(H,L,piecesOf(H)),lights:(H,L)=>K.lights(H,L,piecesOf(H)),lightFaults:(H,Li,L)=>K.lightFaults(H,Li,L,piecesOf(H))});};
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
