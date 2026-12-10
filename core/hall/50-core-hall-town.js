// ================================================================= CORE — hall: halls in a town (the groundwork for H4)
// [G data]: plain records and pure functions; no three.js, no DOM. core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md, step H4's
// groundwork (the owner, 2026-12-07: "lay groundwork for 4, but don't rebuild any city pages yet"). Nothing here runs in a
// built page yet. Three joins, each a pure function a town, a camp or the simulation can call:
//
// 1. A town's guild halls from its census.
//   KHALL.CENSUS              {trade: [[census trade, share]]}: which of the census's 44 trades (tools/trades_census.json) a
//                             guild's members are counted in, and what share of them are the guild's (proposed)
//   KHALL.MASTERS_IN          one worker in this many is a master (6: a master, journeymen, apprentices; proposed)
//   KHALL.mastersOf(trade, byJob)      byJob {census trade: n | {n}} (a town's census: Voth's is PLAN.census.byJob) -> masters
//   KHALL.townHalls(byJob, {culture, trades, fixed})   -> [{kind 'guild', trade, masters, rank}], a hall a guild of the culture
//                             with at least a lodge's eight masters; fixed {trade: rank}: a seat on record, whatever the count
//   KHALL.cityKit(spec, requests, o)   the halls as a city's kit pieces, for core/city (KCITY.create's kit.dims and TUNE.civic):
//       -> {records {key: H}, dims(key, v) -> {key, v, w, d, h} | null, civic [{key, v, near}], keys}
//       key 'hall:<trade>', 'company:<code>', 'bourse:<id>'; w, d the record's lot; near: a guild by the market, a company
//       and a bourse by the gate (core/city's scorers). wrap(kitDims): a dims that answers these keys and passes on the rest
// 2. A band lodges at its hall.
//   KHALL.seatsOf(code)       the bourses a tradition pitches at (the scope's)
//   KHALL.lodging(P, bands)   P a company's programme; bands [{id, tradition, people | warriors}] ->
//       {hall, beds, lodged [{band, n}], free, turnedAway [{band, n, why}]}: a bed a soldier, a band whole or not at all, a
//       band of another tradition turned away
// 3. A hall's board carries work.
//   KHALL.board(P)            {id, hall, capacity, kinds, notices: []}
//   KHALL.post(B, notice)     -> a new board, or throws: notice {id, kind, payer, pay, days, ref}; the kind one the board
//                             carries, the board not full, the id not on it twice
//   KHALL.take(B, id, taker)  -> {board, notice}: the notice off the board, marked taken by `taker`
//   KHALL.noticeFromWarrant(w)   a bounty warrant of core/simulation (SIM.bountyPost's record) as a notice of kind 'bounty'
//   SIM.contract does not exist yet (core/region/MERCENARIES-SCOPE.md section 1 plans it): a notice's kinds are the scope's
//   missions as a board names them, so a contract posts as a notice when it is written.
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K)throw new Error('core/hall: 10-core-hall.js first');
 const CENSUS={masons:[['quarrymen and masons',1]],miners:[['miners',1]],farmers:[['farmhands and ploughmen',1],['orchardmen',1],['chinampa growers',1],['granary keepers and millers',1]],
  smiths:[['smiths and craftsmen',.6]],goldsmiths:[['smiths and craftsmen',.15]],mechanics:[['smiths and craftsmen',.25]],forgemasters:[['industrial workers',.4]],
  alchemists:[['industrial workers',.2],['healers and nurses',.25]],rocketeers:[['industrial workers',.15]],spicers:[['market traders',.3],['shopkeepers and assistants',.15]],
  salvagers:[['porters and warehousemen',.25]],beasthunters:[['butchers',.3],['tanners',.3]],astronomers:[['teachers and scholars',.2]],
  navigators:[['shipwrights and boatbuilders',.2],['ferrymen',.5]],pearlmongers:[['fishers',.15]]};
 const MASTERS_IN=6,num=v=>v==null?0:typeof v==='number'?v:(v.n==null?0:v.n);
 function mastersOf(trade,byJob){const C=CENSUS[trade];if(!C)throw new Error('KHALL.mastersOf: no census trades for '+trade);let n=0;for(const e of C)n+=num(byJob[e[0]])*e[1];return Math.round(n/MASTERS_IN);}
 function townHalls(byJob,o){o=o||{};const out=[],fixed=o.fixed||{};
  const trades=o.trades||Object.keys(K.TRADES).filter(t=>!o.culture||(K.TRADES[t].cultures||[]).indexOf(o.culture)>=0);
  for(const t of trades){const m=mastersOf(t,byJob),least=K.RANKS.lodge.members[0];
   if(fixed[t]){const R=K.RANKS[fixed[t]].members;out.push({kind:'guild',trade:t,masters:Math.max(R[0],Math.min(R[1],m)),rank:fixed[t],fixed:true});}
   else if(m>=least)out.push({kind:'guild',trade:t,masters:m,rank:K.rankFor(m)});}
  return out;}
 function cityKit(spec,requests,o){o=o||{};const records={},civic=[],near=o.near||{guild:'market',company:'gate',bourse:'gate'};
  for(const q of requests){const key=q.kind==='guild'?'hall:'+q.trade:q.kind==='company'?'company:'+q.tradition:'bourse:'+q.bourse;
   if(records[key])throw new Error('KHALL.cityKit: two halls of key '+key);
   const H=spec.hall(Object.assign({seed:o.seed==null?0:o.seed},q,q.kind==='guild'&&q.fixed?{masters:undefined}:{}));records[key]=H;civic.push({key,v:0,near:near[q.kind]});}
  const top=H=>Math.round((H.frame.heights.plinth+H.frame.ranges.reduce((m,g)=>Math.max(m,g.levels.reduce((a,b)=>a+b,0)),0)+1)*10)/10;
  const dims=(key,v)=>{const H=records[key];return H?{key,v:v==null?0:v,w:H.lot.w,d:H.lot.d,h:top(H)}:null;};
  return{records,civic,keys:Object.keys(records),dims,wrap:kitDims=>(key,v)=>dims(key,v)||kitDims(key,v)};}
 const seatsOf=code=>K.BOURSES.filter(b=>b.bands.indexOf(code)>=0).map(b=>b.id);
 function lodging(P,bands){if(P.kind!=='company')throw new Error('KHALL.lodging: a company\'s hall');const b=P.rooms.find(r=>r.id==='barracks'),beds=b?b.holds.beds:0;
  let free=beds;const lodged=[],away=[];
  for(const B of bands){const n=B.warriors!=null?B.warriors:B.people==null?0:B.people;
   if(B.tradition!==P.tradition)away.push({band:B.id,n,why:'another tradition\'s hall'});
   else if(n>free)away.push({band:B.id,n,why:'no beds: '+free+' free'});
   else{lodged.push({band:B.id,n});free-=n;}}
  return{hall:P.id,beds,lodged,free,turnedAway:away};}
 const board=P=>({id:P.id+'/board',hall:P.id,capacity:P.board.notices,kinds:P.board.posts.slice(),notices:[]});
 function post(B,N){if(!N||N.id==null)throw new Error('KHALL.post: a notice has an id');
  if(B.kinds.indexOf(N.kind)<0)throw new Error('KHALL.post: this board does not carry '+N.kind);
  if(B.notices.length>=B.capacity)throw new Error('KHALL.post: the board is full ('+B.capacity+')');
  if(B.notices.some(q=>q.id===N.id))throw new Error('KHALL.post: '+N.id+' is on the board');
  return Object.assign({},B,{notices:B.notices.concat([Object.assign({taken:null},N)])});}
 function take(B,id,taker){const N=B.notices.find(q=>q.id===id);if(!N)throw new Error('KHALL.take: no notice '+id);
  return{board:Object.assign({},B,{notices:B.notices.filter(q=>q.id!==id)}),notice:Object.assign({},N,{taken:taker==null?true:taker})};}
 const noticeFromWarrant=w=>({id:'warrant:'+w.id,kind:'bounty',payer:w.issuerAcct==null?'treasury:'+w.issuerSettlement:w.issuerAcct,pay:w.amount,days:null,ref:w.id,target:w.target,tier:w.tier});
 Object.assign(K,{CENSUS,MASTERS_IN,mastersOf,townHalls,cityKit,seatsOf,lodging,board,post,take,noticeFromWarrant});
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
