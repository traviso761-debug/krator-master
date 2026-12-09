/* ==================== Hub 01: the machines' economy (core/simulation, [G data]) ====================
   The basic sim layer of the present-day Hub 01 (d = 1): the robot nodes mine rare earths and the other ores, keep
   the facility in repair, and very slowly build new robots to replace the ones that wear out. It is a core/simulation
   world (SCHEMA.md "How a world is declared"), one SIM.settlement per node and one for the hub itself, every
   settlement run at the ABSTRACT level (77-sim-7-lod.js): the books run, producers make by the robots whose
   schedule says WORK, the haulers are the economy's carts on straight lines, nobody is posed. The page (91y) shows as
   many drawn robots as this counts and drives the haul routes' trucks from the routes' timers.

   THE CHAIN, per node. The ore is the node's deposits' (kits/resources nodes, 8aq7: A rare earth, high grade; B copper,
   medium, and tin, low; C iron, medium, and rare earth, low): each mine digs the nearest deposit in reach (resSource)
   at T.mineRate times the grade's yield.
     mines (headframe, adit, drill)  --ore-->  warehouses (ore bin, loadout)  --ore-->  crusher  --concentrate-->
     warehouses  -->  fabricator: parts (iron, tin), cores (rare earths, copper)  -->  warehouses
     overseer's dome: a robot from 30 parts and 6 cores, at a crawl (T.robotRate a robot-hour, one overseer)
   UPKEEP, each day (a step hook): each node draws parts for its buildings and the hub draws parts, cores and rare
   earths for itself (SIM.supply); what it gets moves its condition (cond, 0..1) up, what it lacks lets it fall, and a
   node's robots work at an efficiency that follows its condition. THE HAUL: one timer route (SIM.trade) goes round the
   three nodes and the hub, each landing buying what the next stop wants and this one can spare, so node A's rare earths
   reach the iron at C and the hub is fed. THE ROBOTS: each has a service life (KRAND-hashed from its id, T.life days)
   and an age; worn out it is retired (removed); each day a node commissions a robot for each one its overseer has made
   and a dock has a bed for, into the role furthest under its posts. The nodes start at T.start of their posts, so
   their number climbs, slowly, while the parts last.
   HB_SIM.make(nodes, opt) declares it all on the global SIM (nodes: hbHamlets's result for d = 1, with each record);
   HB_SIM.report() reads it. No three.js, no DOM: test-hub01-sim.js runs it in node for a simulated year. */
const HB_SIM=(function(){
 const NODE_ORES={'hub01-node-a':['re'],'hub01-node-b':['cu','sn'],'hub01-node-c':['fe','re']};
 const ORE={re:'ore-re',cu:'ore-cu',sn:'ore-sn',fe:'ore-fe'},CONC={re:'rare-earths',cu:'copper',sn:'tin',fe:'iron'};
 const KIND_ORE={'rare-earth':'re',copper:'cu',tin:'sn',iron:'fe'};   /* kits/resources kinds -> this economy's ores */
 const GOODS=['ore-re','ore-cu','ore-sn','ore-fe','rare-earths','copper','tin','iron','parts','cores','robot'];
 const INPUTS={'rare-earths':{'ore-re':5},copper:{'ore-cu':3},tin:{'ore-sn':4},iron:{'ore-fe':2},
  parts:{iron:2,tin:1},cores:{'rare-earths':2,copper:1},robot:{parts:30,cores:6}};
 /* work posts per building, and the beds (charging berths) of each dock */
 const POSTS={'hb-headframe':12,'hb-adit':8,'hb-drill':3,'hb-crusher':6,'hb-loadout':4,'hb-orebin':4,'hb-fab':4,
  'hb-overseer':1,'hb-control':2,'hb-relay':1,'hb-power':2};
 const BEDS={'hb-rack':4,'hb-garage':8,'hb-bay':16,'hb-overseer':1};
 /* the roles: the buildings each works at; a hauler is the economy's cart */
 const ROLES=[{id:'miner',at:['hb-headframe','hb-adit','hb-drill']},{id:'crusher',at:['hb-crusher']},
  {id:'hauler',at:['hb-loadout','hb-orebin'],cart:true},{id:'fabber',at:['hb-fab']},{id:'overseer',at:['hb-overseer']},
  {id:'keeper',at:['hb-control','hb-relay','hb-power']}];
 /* three charging shifts, so the works never stop: 21 hours of WORK, 3 on the charger */
 const SHIFTS=[0,8,16].map(h=>[[0,'WORK'],[h,'SLEEP'],[h+3,'WORK']]);
 const T={start:.72,mineRate:1.5,crushRate:1.2,fabRate:.5,robotRate:.006,life:[2000,4000],haulerSpeed:4,
  upkeep:{node:{parts:.25},hub:{'rare-earths':10,iron:16,copper:6,tin:3}},fabKeep:{parts:60,cores:12},robotDays:30,cond0:{node:.55,hub:.4},
  gain:.015,loss:.006,binCap:{'hb-orebin':6000,'hb-loadout':12000},binStop:.8,trade:{cap:300,carriers:1,minutes:120,mins:60,keep:2,want:10}};
 const SEED=20261207,HUB='hub01';
 let S=null;
 const hashU=(id,salt)=>KRAND.unit(KRAND.hash(KRAND.child(SEED,'robot'),KHAMLET.idHash(id),salt|0));
 const clamp01=v=>v<0?0:v>1?1:v;

 function make(nodes,opt){opt=opt||{};
  S={nodes:[],cond:{},made:{},built:{},retired:{},commissioned:{},serial:0,day:-1,rec:{},trade:null,hub:HUB};
  ['WORK','SLEEP','IDLE','HAUL'].forEach(id=>SIM.activity({id,indoor:id==='SLEEP'}));
  SIM.faction({id:'hub01-ai',name:'Hub 01\'s mind'});
  SIM.org({id:'hub01-machines',faction:'hub01-ai',name:'The machines'});
  const econ=s=>SIM.economy({goods:Object.fromEntries(GOODS.map(g=>[g,{}])),inputs:INPUTS,every:60,window:2,
   cart:{cap:40,load:10,unload:10,minLoad:10},imports:{days:3,scan:240},exports:{minDays:6,made:true}},{settlement:s});
  // the hub: a depot at the concentrator, and its upkeep
  SIM.settlement({id:HUB,faction:'hub01-ai',name:'Hub 01'});econ(HUB);
  const hx=opt.hubAt?opt.hubAt[0]:1620,hz=opt.hubAt?opt.hubAt[1]:0;
  SIM.place({id:'hub01-depot',kind:'depot',name:'Hub 01\'s depot',x:hx,z:hz,y:0,settlement:HUB,activities:{IDLE:1}});
  SIM.store('hub01-depot',{kind:'warehouse',cap:1e6});
  S.cond[HUB]=T.cond0.hub;S.made[HUB]=0;
  for(const N of nodes){const s=N.id,recs=N.recs||[];if(!recs.length)continue;
   SIM.settlement({id:s,faction:'hub01-ai',name:N.name});econ(s);
   const deps=(N.deposits||[]).filter(D=>KIND_ORE[D.kind]),useDeps=deps.length&&typeof resSource==='function';
   const node={id:s,name:N.name,ores:[],beds:0,posts:{},depot:null,overseer:null,places:[],deposits:deps,rate:{},dig:{},idle:0};
   for(const r of recs){const beds=r.wk?0:(BEDS[r.key]||0),posts=r.wk?0:(POSTS[r.key]||0),act={};
    if(beds)act.SLEEP=beds;if(posts)act.WORK=posts;if(!beds&&!posts)act.IDLE=1;
    SIM.place({id:r.id,kind:r.key,name:N.name+': '+r.key.slice(3),x:r.x,z:r.z,y:0,ry:r.ry,settlement:s,activities:act,posts:posts||undefined,job:posts?'mine':undefined});
    node.places.push(r.id);node.beds+=beds;
    if(r.key==='hb-orebin'||r.key==='hb-loadout'){SIM.store(r.id,{kind:'warehouse',cap:T.binCap[r.key]});(node.stores=node.stores||[]).push(r.id);if(!node.depot||r.key==='hb-loadout')node.depot=r.id;}
    if(posts&&!r.wk){
     // a mine digs the nearest deposit in reach (kits/resources's resSource), at T.mineRate times the deposit's grade
     // yield; none in reach, it stands idle. With no deposits (an old caller), the node's ores round-robin (NODE_ORES).
     // A crusher takes every ore the node digs.
     if(/headframe|adit|drill/.test(r.key)){let o=null,rate=T.mineRate;
      if(useDeps){const src=resSource({x:r.x,z:r.z,works:'mine'},deps);
       if(src){o=KIND_ORE[src.kind];rate=T.mineRate*src.efficiency;node.dig[r.id]=src.node;}}
      else{const L=NODE_ORES[s]||['re'];o=L[(node.mines=(node.mines||0)+1)%L.length];}
      if(o){SIM.recipe(r.id,{out:[ORE[o]],rate,cap:3000});node.rate[r.id]=rate;(node.mineIds=node.mineIds||[]).push(r.id);
       if(node.ores.indexOf(o)<0)node.ores.push(o);}
      else node.idle++;}
     else if(r.key==='hb-crusher')node.crushers=(node.crushers||0)+1;
     else if(r.key==='hb-fab')node.fab=r.id;
     else if(r.key==='hb-overseer')node.overseer=r.id;}
    for(const R of ROLES)if(posts&&R.at.indexOf(r.key)>=0)node.posts[R.id]=(node.posts[R.id]||0)+posts;}
   // the roles of this node: its robots start at T.start of their posts
   for(const R of ROLES){const n=Math.min(node.posts[R.id]||0,Math.max(R.id==='overseer'?1:0,Math.floor((node.posts[R.id]||0)*T.start)));
    SIM.role({id:s+':'+R.id,org:'hub01-machines',settlement:s,count:n,homes:['hb-overseer','hb-bay','hb-garage','hb-rack'].filter(k=>R.id==='overseer'||k!=='hb-overseer'),
     work:{kinds:R.at,act:'WORK'},sched:SHIFTS[0],variants:SHIFTS,speed:R.cart?T.haulerSpeed:undefined,
     prefers:{SLEEP:{pin:'home'},WORK:{pin:'work'}}});}
   SIM.populate({settlement:s,prefix:s+':a'});
   S.cond[s]=T.cond0.node;S.made[s]=0;S.retired[s]=0;S.commissioned[s]=0;S.nodes.push(node);}
  // every robot: a life and an age; the haulers to the economy
  SIM.all('actor').forEach(a=>{tag(a,true);});
  // the haul: a route from each node's loadout to the hub's depot and back
  S.trade=S.nodes.filter(n=>n.depot).map((n,k)=>SIM.trade(Object.assign({id:'hub01-haul-'+n.id.slice(-1),
   stops:[{settlement:n.id,place:n.depot},{settlement:HUB,place:'hub01-depot'}],stagger:k*40},T.trade)));
  // and between the nodes, a ring each way: what one node digs and another lacks goes straight across
  const ring=S.nodes.filter(n=>n.depot).map(n=>({settlement:n.id,place:n.depot}));
  if(ring.length>2)[ring,ring.slice().reverse()].forEach((st,k)=>S.trade.push(SIM.trade(Object.assign({id:'hub01-ring-'+k,stops:st,stagger:20+k*60},T.trade))));
  SIM.stepHooks.push(daily);
  for(const n of S.nodes)SIM.level(n.id,'abstract');SIM.level(HUB,'abstract');
  effAll();
  return S;}

 function roleOf(a){return a.role.slice(a.role.lastIndexOf(':')+1);}
 function tag(a,first){const u=hashU(a.id,1),life=Math.round(T.life[0]+(T.life[1]-T.life[0])*u);
  a.life=life;a.age=first?Math.floor(hashU(a.id,2)*life):0;
  if(roleOf(a)==='hauler'&&!a.driven)SIM.cart(a);}
 function effAll(){SIM.all('actor').forEach(a=>{const s=SIM.settlementOf(a);if(s!=null&&S.cond[s]!=null)a.absEff=.6+.4*S.cond[s];});}

 /* the step hook: once a world day, the upkeep, the robots' wear, and the commissioning */
 function daily(minute){const day=Math.floor(minute/1440);if(day===S.day)return;
  if(S.day<0){S.day=day;return;}
  const days=day-S.day;S.day=day;
  for(let k=0;k<days;k++){
   upkeep(HUB,T.upkeep.hub);
   for(const n of S.nodes){const b=SIM.all('place').filter(P=>P.settlement===n.id).length,U={};
    for(const g in T.upkeep.node)U[g]=T.upkeep.node[g]*b;upkeep(n.id,U);throttle(n);crush(n);fabricate(n);wear(n);build(n);commission(n);}}
  effAll();}
 function upkeep(s,U){let f=0,k=0;
  for(const g in U){const need=Math.ceil(U[g]);if(!need)continue;const had=SIM.supply(g,need,false,s);f+=had/need;k++;}
  const frac=k?f/k:1;S.cond[s]=clamp01(S.cond[s]+T.gain*frac-T.loss);}
 function wear(n){SIM.all('actor').filter(a=>SIM.settlementOf(a)===n.id).forEach(a=>{
  a.age++;if(a.age<a.life)return;
  SIM.release(a);if(a.driven){const E=SIM.econ(n.id),i=E.carts.indexOf(a);if(i>=0)E.carts.splice(i,1);}
  SIM.remove('actor',a.id);S.retired[n.id]++;});}
 /* the fabricator, once a day: as many units as its robots at work can make (T.fabRate a robot-hour, 21 hours), parts
    until the node holds T.fabKeep.parts, then cores until T.fabKeep.cores, each drawing its inputs whole from the
    warehouses (a draw that fails is the node's want: the haul brings what it lacks) */
 const crew=(n,r)=>SIM.all('actor').filter(a=>SIM.settlementOf(a)===n.id&&roleOf(a)===r);
 const effOf=n=>.6+.4*S.cond[n.id];
 /* the crushers, once a day: their robots' T.crushRate a robot-hour of concentrate, shared evenly over the node's ores,
    each unit drawing its ore (INPUTS) from the warehouses */
 /* the bins are bounded (T.binCap) and core/simulation's carts unload without looking: so the node stops its mines while
    its warehouses stand over T.binStop full, and starts them again below it (the ore already dug still comes in) */
 function fill(n){let h=0,c=0;for(const id of n.stores||[]){const P=SIM.R.place[id];c+=P.cap;for(const g in P.stock)h+=P.stock[g];}return c?h/c:0;}
 function throttle(n){const E=SIM.econ(n.id),stop=fill(n)>T.binStop;n.stopped=stop;
  for(const id of n.mineIds||[])if(E.recipes[id])E.recipes[id].rate=stop?0:n.rate[id];}
 function crush(n){if(!n.crushers||!n.depot)return;const cap=Math.floor(crew(n,'crusher').length*21*T.crushRate*effOf(n));
  const per=Math.floor(cap/n.ores.length);
  for(const o of n.ores){const c=CONC[o],k=INPUTS[c][ORE[o]],m=Math.min(per,Math.floor(SIM.stockOf(ORE[o],n.id)/k));
   if(m>0){SIM.supply(ORE[o],m*k,true,n.id);land(n,c,m);}}}
 function fabricate(n){if(!n.fab||!n.depot)return;let cap=Math.floor(crew(n,'fabber').length*21*T.fabRate*effOf(n));
  for(const g of ['parts','cores']){const keep=T.fabKeep[g],I=INPUTS[g];
   while(cap>0&&SIM.stockOf(g,n.id)<keep){let okAll=true;
    for(const i in I)if(SIM.stockOf(i,n.id)<I[i]){SIM.supply(i,I[i],true,n.id);okAll=false;}
    if(!okAll)break;for(const i in I)SIM.supply(i,I[i],true,n.id);if(!land(n,g,1))break;cap--;}}}
 /* what a node makes goes into its warehouses with room, the emptiest first (the bins are bounded: T.binCap, tonnes) */
 function land(n,g,m){let left=m;const W=(n.stores||[]).map(id=>SIM.R.place[id]).map(P=>[P,P.cap-Object.values(P.stock).reduce((s,v)=>s+v,0)])
   .sort((a,b)=>b[1]-a[1]);
  for(const [P,room] of W){if(left<=0)break;const k=Math.min(left,Math.floor(room));if(k>0)left-=SIM.produce(P.id,g,k);}
  return m-left;}
 /* the overseer's line: T.robotDays a robot, by its overseer at work; a finished frame draws its parts and cores */
 function build(n){const O=n.overseer&&SIM.R.place[n.overseer];if(!O)return;
  /* no overseer (worn out): the dome finishes the frame on the line itself, and that robot takes the post */
  if(!crew(n,'overseer').length){n.progress=Math.max(n.progress||0,1);}
  n.progress=(n.progress||0)+effOf(n)/T.robotDays;
  if(n.progress<1)return;
  const I=INPUTS.robot;let okAll=true;for(const i in I)if(SIM.stockOf(i,n.id)<I[i]){SIM.supply(i,I[i],true,n.id);okAll=false;}
  if(!okAll){n.progress=1;n.waiting=true;return;}
  for(const i in I)SIM.supply(i,I[i],true,n.id);n.progress-=1;n.waiting=false;
  O.stock=O.stock||{};O.stock.robot=(O.stock.robot||0)+1;S.built[n.id]=(S.built[n.id]||0)+1;}
 function commission(n){const O=n.overseer&&SIM.R.place[n.overseer];if(!O||!O.stock)return;
  while((O.stock.robot||0)>=1){
   const res={};SIM.all('actor').forEach(a=>{if(a.home!=null)res[a.home]=(res[a.home]||0)+1;});
   const dock=n.places.map(id=>SIM.R.place[id]).find(P=>(P.activities.SLEEP||0)>(res[P.id]||0)&&P.kind!=='hb-overseer');
   if(!dock)break;
   const cnt={};SIM.all('actor').forEach(a=>{if(SIM.settlementOf(a)===n.id){const r=roleOf(a);cnt[r]=(cnt[r]||0)+1;}});
   /* the role furthest under its posts; an empty overseer's post first (without it the line stops) */
   let best=null,gap=0;for(const R of ROLES){const g=(n.posts[R.id]||0)-(cnt[R.id]||0)+(R.id==='overseer'&&!cnt.overseer?1e3:0);if(g>gap){gap=g;best=R;}}
   if(!best)break;
   const load={};SIM.all('actor').forEach(a=>{if(a.work)load[a.work]=(load[a.work]||0)+1;});
   const work=n.places.map(id=>SIM.R.place[id]).filter(P=>best.at.indexOf(P.kind)>=0&&(P.activities.WORK||0)>0)
    .sort((a,b)=>(load[a.id]||0)/a.activities.WORK-(load[b.id]||0)/b.activities.WORK)[0];
   if(!work)break;
   O.stock.robot--;
   const a=SIM.actor({id:n.id+':m'+(++S.serial),role:n.id+':'+best.id,home:dock.id,work:work.id,sched:SHIFTS[S.serial%3]});
   tag(a,false);S.commissioned[n.id]++;}
  S.made[n.id]=S.commissioned[n.id];}

 /* what the panel and the test read */
 function report(){if(!S)return null;const out={day:S.day,hub:{cond:S.cond[HUB],stock:stockOf(HUB)},nodes:[],trade:S.trade?SIM.tradeReport():null};
  for(const n of S.nodes){const A=SIM.all('actor').filter(a=>SIM.settlementOf(a)===n.id),by={};A.forEach(a=>{const r=roleOf(a);by[r]=(by[r]||0)+1;});
   const O=n.overseer&&SIM.R.place[n.overseer];
   const dig=Object.values(n.dig),deposits=n.deposits.map(D=>({id:D.id,kind:D.kind,grade:D.grade,mines:dig.filter(x=>x===D.id).length}));
   out.nodes.push({id:n.id,name:n.name,ores:n.ores.map(o=>CONC[o]),deposits,idleMines:n.idle,robots:A.length,beds:n.beds,by,cond:S.cond[n.id],
    retired:S.retired[n.id],commissioned:S.commissioned[n.id],built:S.built[n.id]||0,progress:n.progress||0,waiting:!!n.waiting,stopped:!!n.stopped,fill:fill(n),stock:stockOf(n.id)});}
  return out;}
 function stockOf(s){const o={};for(const g of GOODS)o[g]=Math.round(SIM.stockOf(g,s));return o;}
 return {make,report,T,GOODS,INPUTS,POSTS,BEDS,ROLES,NODE_ORES,KIND_ORE,state:()=>S};})();
