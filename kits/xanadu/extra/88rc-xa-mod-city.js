/* ================================================================= XANADU: the modular houses on a town's lots (PLAN-MODULAR-CITIES.md section 3, MC0)
   [G data]. What every Xanadu town shares between its lots and the modular houses (88p-88r); the town's own code keeps its lot
   seeds (the owner, 2026-12-07: core/city is not changed), this file only turns a lot into a house to draw.
     XMODCITY.lotSeed(world, lotId)          the lot's seed: KRAND.hash(world, the lot id's hash, 'mod'), the same build after build
     XMODCITY.lotPick(lot, o)                {modular, key, v, seed, opts, lot} for a house lot, or null for a lot that takes no house
       lot: {id, cls}  cls 'poor' | 'middle' | 'rich' (a house lot); any other class (civic, works, landmark, market) gets null
       o:   world, fixedShare (0.25: the owner, 2026-12-07), fixed ({key: factor} over the distinct weights), avail (the keys the
            page has: VERN.defs or a list), menu (N: the lot takes menu entry v in 0..N-1, the def's own seed for v, so the page
            and Godot draw one house; none: the lot's own seed), mix (a district's {frame, part} factors), trade, small, frame
       the fixed share draws a fixed house def (weighted to the ones least like a modular house: DISTINCT), the rest the
       wealth's modular def with opts for VERN.place (v, seed, id, world, mix, trade, small, frame)
       o.menu may be the menu json (kits/xanadu/mod-menu.json): a lot whose options it lists takes gkey <key>~<tag> and v in
       0..option_n-1; one whose options it does not list takes the plain entry with approx true and its options dropped
     XMODCITY.menuTag(opts)                  frame, trade, 'small' joined by '+' (tools/kit_pack.py menu_tag)
     XMODCITY.dims(key, o)                 the lot box a modular key takes ({w, d, h}; the small poor lot 10 x 10)
     XMODCITY.houseId(simId, lotId)          '<town sim_id>/<lot id>' (room ids are '<house id>/<room id>': the sim keys on them)
     XMODCITY.house(pick)                    the record a modular pick draws (XMOD.house), for the sim and the tests
     XMODCITY.check(lot, pick)               what is wrong with a pick on a lot (a modular key on a lot that takes no house, a yard
                                             with no trade, a key the page lacks): [] when nothing is
     XMODCITY.DISTINCT                       the fixed defs by wealth with their weights
     XMODCITY.tradeOf(t)                     the XMOD yard trade (XMOD.TRADES) for a lot's trade: t a census trade (XA_TRADES' `trade`,
                                             CENSUS_TRADE), a good a town makes (MAKE_TRADE) or a lake town's key (LAKE_TRADE),
                                             else null (a trade with no yard: the lot takes the plain house)
     XMODCITY.lakeTemples(towns, o)          the Orders' temples round one lake (section 2.7; the owner, 2026-12-07: one temple of each
                                             Order a lake, scattered among its towns, the Orders' monasteries not counted):
                                             [{id, town, order, tier, seed}], one entry an Order
       towns: [{key, brg (degrees from the lake's centre), people}]; o: lake (the id's prefix), world, orders (default ORDERS,
       XORDER.list's keys), affinity ({order: [town keys]}: an Order goes to one of these when it can, proposed, the owner's to
       strike), chapelUnder (2000: a town smaller takes the chapel tier, else 'temple')
       The towns are walked by bearing from a seeded start, the temples spaced evenly, so with at least twice as many towns as
       Orders no two stand in neighbouring towns; with fewer towns than Orders a town takes two before any takes three. The
       Orders are dealt in a seeded order, then swapped toward their affinities (spacing wins over an affinity: two affinity
       towns side by side cannot both have their Order). The seed of each temple is its id's (<lake>/<order>), not its town's:
       a temple moved to another town by an edit of the lake keeps its own building.
     XMODCITY.lakeCheck(temples, towns, o)   what is wrong with a lake's temples: an Order missing or twice, a town not of the
                                             lake, a town over its share, neighbours where the lake has room: [] when nothing is
   The distinct weights are a hand table (section 3, item 3): high (3) for the defs no modular frame imitates (the Andean
   houses and their cholet paint, the Turkish timber houses, the Palopo twins, the haveli and the hand-composed rich houses),
   plain (1) for the plain blocks, low (0.5) for what a modular frame does imitate (xa_mid_d's roof court and rabsel, the
   wind-catcher twins: the modular houses take the badgir top). */
const XMODCITY=(function(){
 'use strict';
 const K=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const XM=()=>typeof XMOD!=='undefined'?XMOD:require('./88p-xa-mod-record.js');
 const WEALTHS=['poor','middle','rich'],HI=3,PLAIN=1,LO=.5;
 const DIMS={xa_mod_poor:{w:12,d:12,h:9},xa_mod_middle:{w:16,d:16,h:13},xa_mod_rich:{w:22,d:22,h:17}},SMALL={w:10,d:10,h:9};
 /* the seed base of each def's menu (88r xmodBuild: KMODHOUSE.seedFor(35201, wealth index, v)) */
 const MENU_BASE=35201;
 const pal=(L,w)=>L.map(k=>[k+'_palopo',w]),bad=L=>L.map(k=>[k+'_badgir',LO]);
 const DISTINCT={
  poor:[['xa_andean_poor',HI],['xa_poor_a',PLAIN],['xa_poor_b',PLAIN],['xa_poor_c',PLAIN],['xa_poor_d',PLAIN]]
   .concat(pal(['xa_poor_a','xa_poor_b','xa_poor_c'],HI),bad(['xa_poor_b'])),
  middle:[['xa_andean_mid',HI],['xa_house_turk_a',HI],['xa_mid_a',PLAIN],['xa_mid_b',PLAIN],['xa_mid_c',PLAIN],['xa_mid_d',LO]]
   .concat(pal(['xa_mid_a','xa_mid_b','xa_mid_c','xa_house_turk_a'],HI),bad(['xa_mid_a','xa_mid_b','xa_house_turk_a'])),
  rich:[['xa_andean_rich',HI],['xa_house_turk_b',HI],['xa_rich_a',HI],['xa_rich_b',HI],['xa_rich_c',HI],['xa_rich_d',HI]]
   .concat(pal(['xa_rich_a','xa_rich_b','xa_rich_c','xa_house_turk_b'],HI),bad(['xa_rich_a','xa_rich_c','xa_house_turk_b']))};
 /* a string id's hash (FNV-1a over its UTF-16 units: core/rand's child does the same with a seed) */
 function idHash(id){if(typeof id==='number')return id>>>0;let h=0x811C9DC5;const s=String(id);for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,0x01000193);}return h>>>0;}
 function lotSeed(world,lotId){return K().hash(world|0,idHash(lotId),0x6D6F64)>>>0;}
 const has=(avail,k)=>!avail?true:Array.isArray(avail)?avail.indexOf(k)>=0:!!avail[k];
 function fixedMenu(wealth,o){const f=o.fixed||{};
  return DISTINCT[wealth].filter(e=>has(o.avail,e[0])).map(e=>[e[0],e[1]*(f[e[0]]!=null?f[e[0]]:1)]).filter(e=>e[1]>0);}
 function lotPick(lot,o){o=o||{};const wealth=lot.cls;if(WEALTHS.indexOf(wealth)<0)return null;
  const world=o.world|0,seed=lotSeed(world,lot.id),share=o.fixedShare==null?.25:o.fixedShare;
  if(KMH.u(seed,'fixed',0)<share){const L=fixedMenu(wealth,o);
   if(L.length){const key=KMH.pickW(seed,'fixedKey',L);return{modular:false,key,v:Math.floor(KMH.u(seed,'fixedV',0)*8),seed,opts:null,lot};}}
  const key='xa_mod_'+wealth,wi=WEALTHS.indexOf(wealth);let v=null,s=seed,gkey=key,approx=false;
  const opts={v:0,id:o.simId!=null?houseId(o.simId,lot.id):String(lot.id),world};
  for(const k of['mix','trade','frame'])if(o[k]!=null)opts[k]=o[k];
  if(typeof o.drop==='string'&&o.drop&&o.drop!=='flat')opts.drop=o.drop;
  if(o.small&&wealth==='poor')opts.small=true;
  /* the menu: a number (the plain entries) or kits/xanadu/mod-menu.json ({n, option_n, options}): a lot whose options are listed
     takes the option entry <key>~<tag>#v (v in 0..(entry.n || option_n)-1), else the plain entry and approx (Godot draws the plain house; the
     page draws the plain one too, so the two agree) */
  if(o.menu){const M=typeof o.menu==='number'?{n:o.menu}:o.menu,tag=menuTag(opts);
   const ent=tag&&M.options?(M.options[key]||[]).find(e=>menuTag(e)===tag):null,listed=!!ent;
   const n=listed?(ent.n==null?(M.option_n?M.option_n:M.n):ent.n):M.n;
   v=Math.floor(KMH.u(seed,'menu',0)*n);s=KMH.seedFor(MENU_BASE,wi,v);
   if(listed)gkey=key+'~'+tag;else if(tag){approx=true;delete opts.frame;delete opts.trade;delete opts.small;delete opts.mix;delete opts.drop;}}
  opts.v=v==null?0:v;
  if(v==null)opts.seed=s;
  return{modular:true,key,gkey,v,seed:s,opts,lot,approx};}
 /* a town option's menu tag (tools/kit_pack.py menu_tag): frame, drop, trade, 'small', joined by '+'; '' for none */
 function menuTag(op){op=op||{};return[op.frame,op.drop&&op.drop!=='flat'?op.drop:null,op.trade,op.small?'small':null].filter(x=>x).join('+');}
 function dims(key,o){const D=DIMS[key];if(!D)return null;return o&&o.small&&key==='xa_mod_poor'?Object.assign({},SMALL):Object.assign({},D);}
 function houseId(simId,lotId){return String(simId)+'/'+String(lotId);}
 function house(p){if(!p||!p.modular)return null;const O=p.opts;
  return XM().house({wealth:p.key.slice(7),seed:p.seed,id:O.id,world:O.world,mix:O.mix,trade:O.trade,small:O.small,frame:O.frame,drop:O.drop});}
 function check(lot,p,avail){const bad=[];if(!p)return bad;
  if(WEALTHS.indexOf(lot.cls)<0)bad.push(lot.id+': a '+lot.cls+' lot takes no house ('+p.key+')');
  if(p.modular&&!DIMS[p.key])bad.push(lot.id+': no modular def '+p.key);
  if(!has(avail,p.key))bad.push(lot.id+': the page has no '+p.key);
  if(p.modular){const H=house(p);if(H){for(const s of Object.keys(H.slots))if(s.startsWith('yard.')&&!H.frame.trade){bad.push(lot.id+': a yard with no trade');break;}
   for(const v of XM().validate(H))bad.push(lot.id+': '+v);}}
  return bad;}
 /* the yard trades (XMOD.TRADES) by census trade, by good and by lake town (MC2's "not done": XA_TRADES mapped on to XMOD's).
    A census trade with no yard of its own (the shop, the guard, the clerk) is not listed: tradeOf gives null */
 const CENSUS_TRADE={'weavers and dyers':'weaver','fishers':'fisher','farmhands and ploughmen':'farmer','orchardmen':'gardener',
  'dairymen':'herder','swineherds and duck keepers':'herder','shrine keepers':'devout','monks and lay brothers':'devout'};
 const MAKE_TRADE={fish:'fisher',grain:'farmer',fruit:'gardener',tea:'gardener',saffron:'gardener',cacao:'gardener',
  pottery:'potter',brocade:'weaver',mats:'weaver',silk:'silk',honey:'beekeeper',dairy:'herder',dye:'dyer'};
 /* the lake towns (XAN_TUNE.lake keys; their PLAN.md trades): the fishing towns make no listed good (their fish is the lake's
    fishK), the dyers are the dyer's; sulfur, stone and the hulls take no yard (their works are the town's landmark) */
 const LAKE_TRADE={'alph-head':'farmer','hot-bath':null,'tea-terraces':'gardener','pottery':'potter','saffron':'gardener',
  'weaver':'weaver','boatyard':null,'garden':'gardener','quarry':null,'orchard':'gardener','lotus':'weaver','fish-market':'fisher',
  'stack':'fisher','hive':'beekeeper','mulberry':'silk','net':'fisher','cocoa':'gardener','mouth':'fisher','old-thalaba':'fisher',
  'dyer':'dyer'};
 function tradeOf(t){if(t==null)return null;
  if(typeof t==='object'){/* a town's make: the good with the most kilograms that has a yard */
   let best=null,bk=-1;for(const g in t){const tr=MAKE_TRADE[g];if(tr&&(+t[g]||0)>bk){bk=+t[g]||0;best=tr;}}return best;}
  const k=String(t);return CENSUS_TRADE[k]||MAKE_TRADE[k]||(k in LAKE_TRADE?LAKE_TRADE[k]:null);}
 /* the eight Orders, spoke order (88v XORDER.list; copied so this file stands alone in a test, held equal there) */
 const ORDERS=['crimson','saffron','gold','green','turquoise','blue','violet','white'];
 function lakeTemples(towns,o){o=o||{};const lake=String(o.lake==null?'lake':o.lake),world=o.world|0;
  const orders=(o.orders||ORDERS).slice(),aff=o.affinity||{},under=o.chapelUnder==null?2000:o.chapelUnder;
  const T=towns.slice().sort((a,b)=>(a.brg-b.brg)||(a.key<b.key?-1:1)),n=T.length,k=orders.length;
  if(!n||!k)return[];
  const base=lotSeed(world,lake+'/temples'),start=Math.floor(KMH.u(base,'start',0)*n);
  /* the places: k slots spaced n/k apart from the start (a town at most ceil(k/n) times, filled round the lake in turn) */
  const at=[];for(let i=0;i<k;i++)at.push((start+Math.floor(i*n/k))%n);
  /* the Orders dealt in a seeded order (Fisher-Yates on the lake's seed) */
  const deal=orders.slice();for(let i=deal.length-1;i>0;i--){const j=Math.floor(KMH.u(base,'deal',i)*(i+1));const t=deal[i];deal[i]=deal[j];deal[j]=t;}
  /* affinities: an Order whose town is a slot takes it (a swap); else, when a town is free of temples and holds no fixed Order, the
     slot nearest it by bearing moves there if that keeps the spacing (no neighbour of another slot, when the lake allows) */
  const fixed=new Set();
  const gap=(a,b)=>{const d=Math.abs(a-b)%n;return Math.min(d,n-d);};
  const roomy=n>=2*k;
  for(const ord of orders){const want=(aff[ord]||[]).map(key=>T.findIndex(t=>t.key===key)).filter(i=>i>=0);if(!want.length)continue;
   const cur=deal.indexOf(ord);
   let si=-1;for(let s=0;s<k;s++)if(want.indexOf(at[s])>=0&&!fixed.has(s)){si=s;break;}
   if(si<0){for(const w of want){if(at.indexOf(w)>=0)continue;
     let best=-1,bd=1e9;for(let s=0;s<k;s++){if(fixed.has(s))continue;const d=gap(at[s],w);if(d<bd){bd=d;best=s;}}
     if(best<0)continue;
     const trial=at.slice();trial[best]=w;
     if(roomy){let fine=true;
      /* a neighbour of the new place steps one town further away when it is free to and the spacing holds after */
      for(let s=0;s<k&&fine;s++){if(s===best||gap(trial[s],w)>=2)continue;
       if(fixed.has(s)){fine=false;break;}
       const d=((trial[s]-w)%n+n)%n<=n/2?1:-1,q=((trial[s]+d)%n+n)%n;
       if(trial.some((p,r)=>r!==s&&gap(p,q)<2))fine=false;else trial[s]=q;}
      if(!fine)continue;}
     at.splice(0,k,...trial);si=best;break;}}
   if(si<0)continue;
   const t=deal[si];deal[si]=ord;deal[cur]=t;fixed.add(si);}
  return deal.map((ord,s)=>{const town=T[at[s]],id=lake+'/'+ord;
   return{id,town:town.key,order:ord,tier:(town.people|0)<under?'chapel':'temple',seed:lotSeed(world,id)};});}
 function lakeCheck(list,towns,o){o=o||{};const orders=o.orders||ORDERS,bad=[],n=towns.length,k=orders.length;
  for(const ord of orders){const c=list.filter(e=>e.order===ord).length;if(c!==1)bad.push(ord+': '+c+' temples');}
  for(const e of list)if(orders.indexOf(e.order)<0)bad.push(e.id+': no Order '+e.order);
  const T=towns.slice().sort((a,b)=>(a.brg-b.brg)||(a.key<b.key?-1:1)),ix=key=>T.findIndex(t=>t.key===key),per={};
  for(const e of list){if(ix(e.town)<0)bad.push(e.id+': '+e.town+' is not a town of the lake');per[e.town]=(per[e.town]||0)+1;}
  for(const t in per)if(per[t]>Math.ceil(k/Math.max(1,n)))bad.push(t+': '+per[t]+' temples');
  if(n>=2*k){const P=list.map(e=>ix(e.town)).sort((a,b)=>a-b);
   for(let i=0;i<P.length;i++){const a=P[i],b=P[(i+1)%P.length],d=((b-a)%n+n)%n;if(d<2&&P.length>1)bad.push('neighbours: '+T[a].key+', '+T[b].key);}}
  return bad;}
 return{lotSeed,lotPick,menuTag,dims,houseId,house,check,fixedMenu,lakeTemples,lakeCheck,ORDERS,tradeOf,CENSUS_TRADE,MAKE_TRADE,LAKE_TRADE,DISTINCT,DIMS,SMALL,MENU_BASE,idHash};
})();
if(typeof module!=='undefined')module.exports=XMODCITY;
