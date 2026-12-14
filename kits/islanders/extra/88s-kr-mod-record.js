/* ================================================================= PF-02 TEI LETE (THE RED TAILS): KRMOD, the cove's record (88s)
   [G data]: plain records and pure functions; no three.js, no DOM. kits/islanders/PLAN-SEA-ROVERS.md (K1).
   KRMOD is a preset over ISMOD (88p), not a house engine of its own: Kautoan (East) houses only, over the water, scrap kept
   low (the rovers take iron to use it), standing for wealth, the state from the band's stage. On top of each ISMOD record it
   adds `kr`: the White Moon and Red Tail jack, a prop-root skirt round the piles (the house stands inside the mangrove, not
   in front of it), and accents grafted from core/modhouse's donor registry (20-modhouse-donors.js: the Ring Sea pirates'
   and the Islanders' own parts, by their donor ids; the drawer draws them in the Islanders' hand).
     KRMOD.house({standing: 'oar' | 'hand' | 'kapitan', stage, seed, id, frame?, state?, scrap?}) -> H (an ISMOD record + H.kr)
     KRMOD.validate(H) -> [fault...]   ISMOD's rules and the rovers' (RULES below)
     KRMOD.cove(o) -> {cove, houses, pieces, chart, faults}: the band's cove (KCAMP.pirateCove with KRMOD's fills and kit
                     slots), its houses (one kapitan's, the hands', the oars'; enough beds for the census less the captives)
     KRMOD.chart(seed, o?) -> a stick chart: {id, w, h, swells [[x, z]...], isles [{x, z}], wrecks [{x, z, tier}], shoals}
     KRMOD.mastsOk(hulls, canopy) -> [fault...]: no berthed hull's mast stands above the mangrove canopy
     KRMOD.PIECES {key: {w, d, h, what, slot?}}, KRMOD.STANDING, KRMOD.SLEEPS, KRMOD.HULLS_BY_STAGE
   Test: node kits/islanders/tests/test-kr-mod.js. */
const KRMOD=(function(){
 'use strict';
 const req=typeof require==='function';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(!KMH.donors()['ringsea-pirates']&&req)require('../../../core/modhouse/20-modhouse-donors.js');
 const IS=typeof ISMOD!=='undefined'?ISMOD:require('./88p-is-mod-record.js');
 const{u,pickW}=KMH;

 const STANDING={oar:'poor',hand:'middle',kapitan:'rich'};
 const FRAMES={oar:[['hut',3],['longhut',4]],hand:[['uma',5],['twin',3]],kapitan:[['clan',1]]};
 const STAGE_STATE={foothold:[['new',2],['kept',3]],established:[['kept',5],['worn',1]],surge:[['kept',3],['patched',2]],
  'bought-back':[['kept',1]],shattered:[['abandoned',1]]};
 const SLEEPS={hut:4,longhut:8,uma:6,twin:8,clan:10,hipped:6,compound:14};
 const SCRAP_MAX=.3;
 /* the grafts: donor ids (core/modhouse 20), each to a standing; drawn by 88t in the kit's hand */
 const GRAFTS={
  jack:   {id:null,standing:['oar','hand','kapitan'],name:'the White Moon and Red Tail jack on a bamboo staff'},
  rack:   {id:'islanders:outrigger_float_rack',standing:['oar','hand'],name:'an outrigger float bench and coir net floats'},
  awning: {id:'ringsea-pirates:patched_tanja_sail',standing:['hand'],share:.5,name:'a shot-patched tanja sail over the veranda'},
  jambs:  {id:'islanders:carved_ancestor_jambs',standing:['kapitan'],name:'carved ancestor jambs at the door'},
  swivel: {id:'ringsea-pirates:lantaka_swivel_rail',standing:['kapitan'],name:'a bronze lantaka on the veranda rail'},
  prize:  {id:'ringsea-pirates:capstan_and_grog_casks',standing:['kapitan'],name:'a prize capstan and casks below the stair'}
 };
 const HULLS_BY_STAGE={foothold:[['h0','lanong']],established:[['h0','lanong'],['h1','lanong'],['h2','karakoa']],
  surge:[['h0','lanong'],['h1','lanong'],['h2','karakoa']],'bought-back':[['h0','lanong'],['h1','lanong'],['h2','karakoa']],
  shattered:[['h0','lanong'],['h2','karakoa']]};
 /* the fixed pieces (88t draws them; the camp pitches the posts' boxes until a kit gives dims) */
 const PIECES={
  kr_chart_house:{w:9,d:7,h:9,slot:'fence',what:'the chart house: stick charts on the walls, the fence\'s table'},
  kr_store:{w:7,d:5,h:7.5,slot:'store',what:'a pile store with rat-guard collars: spice, cloth, tool chests'},
  kr_cage:{w:4.4,d:3.4,h:3.4,slot:'cages',what:'a cane cage on piles, a lamp behind its lattice'},
  kr_tar_works:{w:8,d:6,h:4,slot:'forge',what:'pitch pots on a hearth and a nail forge under a thatch roof'},
  kr_root_berth:{w:9,d:30,h:8,slot:'mounts',what:'a berth in the roots: mooring posts, a plank catwalk, the mast laid along the thwarts'},
  kr_mast_tree:{w:8,d:8,h:16,slot:'lookouts',what:'a lookout platform in the tallest mangrove, a ladder of lashed rungs'},
  kr_pass_boom:{w:24,d:3,h:5,slot:'gate',what:'a floating log boom on the creek with a hidden gap'},
  kr_offering_raft:{w:4,d:3,h:5.5,slot:'tribute',what:'a moored raft with a moon post where a struck coaster leaves its share'},
  kr_careen:{w:16,d:28,h:5,what:'a shell-sand spit with a hull hove down on its side'},
  kr_ancestor:{w:5,d:5,h:4.5,what:'a Kautoan ancestor shrine: carved posts and a stone table'},
  kr_post_chief:{w:5,d:4,h:3.2,what:'the post captain\'s hut on piles'},kr_post_hut:{w:4,d:3.5,h:2.8,what:'a sleeping hut on piles'},
  kr_post_leanto:{w:3,d:2.4,h:1.8,what:'a thatched lean-to over mats'},kr_post_cache:{w:2.5,d:2.5,h:1.6,what:'the take, under mats'},
  kr_post_rack:{w:12,d:5,h:1.6,what:'a canoe rack at the water'}
 };
 const GAP=2;   /* the path between two bands along the walkway, m */
 const MAST_H={lanong:14,karakoa:12,korakora:11,drua:16,lakatoi:9,oruwa:7};

 function standingOf(o){return STANDING[o.standing]?o.standing:'hand';}
 function grafts(seed,st,state){
  const G={};if(state==='abandoned')return G;
  for(const k in GRAFTS){const g=GRAFTS[k];if(g.standing.indexOf(st)<0)continue;if(g.share!=null&&u(seed,'kr-graft-'+k)>=g.share)continue;G[k]=g.id;}
  return G;}
 function house(o){o=o||{};const st=standingOf(o),wealth=STANDING[st],seed=o.seed==null?1:o.seed;
  const stage=STAGE_STATE[o.stage]?o.stage:'established';
  const frame=o.frame||pickW(seed,'kr-frame',FRAMES[st]);
  const state=o.state||pickW(seed,'kr-state',STAGE_STATE[stage]);
  const scrap=Math.min(SCRAP_MAX,o.scrap==null?u(seed,'kr-scrap')*SCRAP_MAX:o.scrap);
  const H=IS.house({wealth,style:'east',setting:'water',seed,id:o.id||('kr-'+st+'-'+seed),frame,state,scrap,
   trade:st==='oar'?'fisher':'boatwright',rank:st==='kapitan'?3:1});
  const roots=5+Math.floor(u(seed,'kr-roots')*5);
  H.kr={standing:st,stage,grafts:grafts(seed,st,H.state),skirt:{roots,reach:+(1.4+u(seed,'kr-reach')*.8).toFixed(2)},
   sleeps:SLEEPS[H.frame.kind]||6,jack:H.state!=='abandoned'};
  return H;}

 const RULES={
  'east, over the water':H=>H.frame.style==='east'&&H.frame.setting==='water'?[]:['a rover house is '+H.frame.style+', '+H.frame.setting],
  'frame fits the standing':H=>FRAMES[H.kr.standing].some(e=>e[0]===H.frame.kind)?[]:[H.frame.kind+' for a '+H.kr.standing],
  'scrap kept low':H=>H.state==='abandoned'||H.state==='patched'||H.style.scrap<=SCRAP_MAX+1e-9?[]:['scrap '+H.style.scrap],   /* a patched house shows its patches */
  'grafts resolve':H=>{const f=[];for(const k in H.kr.grafts){const id=H.kr.grafts[k];if(id==null)continue;const p=KMH.donorPart(id);
   if(!p)f.push(k+': no donor part '+id);else if(p.wealth&&p.wealth.indexOf(H.wealth)<0)f.push(k+': '+id+' is not for '+H.wealth);}return f;},
  'the swivel gun is the kapitan\'s':H=>H.kr.grafts.swivel&&H.kr.standing!=='kapitan'?['a lantaka on a '+H.kr.standing+'\'s house']:[],
  'the jack flies while the band holds':H=>H.state!=='abandoned'&&!H.kr.jack?['no jack']:[],
  'a root skirt':H=>H.kr.skirt&&H.kr.skirt.roots>=5?[]:['no prop-root skirt']
 };
 function validate(H){const f=IS.validate(H).slice();for(const k in RULES)for(const m of RULES[k](H))f.push(k+': '+m);return f;}

 /* the stick chart: split-cane swells curving round the isles, a cowrie an isle, a black shell a drowned Tier 2 wreck */
 function chart(seed,o){o=o||{};const w=o.w==null?1.2:o.w,h=o.h==null?.9:o.h,nI=3+Math.floor(u(seed,'ch-isles')*3);
  const isles=[],wrecks=[],swells=[],shoals=[];
  for(let i=0;i<nI;i++)isles.push({x:+((u(seed,'ch-ix',i)-.5)*w*.8).toFixed(3),z:+((u(seed,'ch-iz',i)-.5)*h*.8).toFixed(3)});
  const nW=1+Math.floor(u(seed,'ch-wrecks')*3);
  for(let i=0;i<nW;i++)wrecks.push({x:+((u(seed,'ch-wx',i)-.5)*w*.85).toFixed(3),z:+((u(seed,'ch-wz',i)-.5)*h*.85).toFixed(3),tier:2});
  for(let i=0;i<2;i++)shoals.push({x:+((u(seed,'ch-sx',i)-.5)*w*.8).toFixed(3),z:+((u(seed,'ch-sz',i)-.5)*h*.8).toFixed(3)});
  /* swells: arcs bending round each isle (a curved stick a swell refracted by it) */
  isles.forEach((I,i)=>{const r=.12+u(seed,'ch-r',i)*.1,a0=u(seed,'ch-a',i)*Math.PI*2,pts=[];
   for(let k=0;k<=6;k++){const a=a0+k/6*Math.PI*.9;pts.push([+(I.x+Math.cos(a)*r).toFixed(3),+(I.z+Math.sin(a)*r).toFixed(3)]);}swells.push(pts);});
  /* the frame's straight sticks: the lattice the swells are lashed to */
  const lattice=[[[-w/2,-h/2],[w/2,h/2]],[[-w/2,h/2],[w/2,-h/2]],[[-w/2,0],[w/2,0]],[[0,-h/2],[0,h/2]]];
  const clampIn=p=>({x:Math.max(-w/2,Math.min(w/2,p.x)),z:Math.max(-h/2,Math.min(h/2,p.z))});
  return{id:'kr-chart-'+seed,w,h,isles:isles.map(clampIn),wrecks:wrecks.map(clampIn),shoals:shoals.map(clampIn),swells,lattice};}

 function mastsOk(hulls,canopy){const f=[];for(const h of hulls||[]){const m=h.mastUp?(MAST_H[h.kind]==null?10:MAST_H[h.kind]):0;
  if(m>canopy)f.push('hull '+h.id+' ('+h.kind+') shows a '+m+' m mast over a '+canopy+' m canopy');}return f;}

 /* the cove: the outlaw HQ's cove form with KRMOD's fills, kit slots and hulls; then the houses that sleep the band */
 function cove(o){o=o||{};const stage=o.stage||'established',world=o.world==null?0:o.world,id=o.id||'kr-cove';
  const hulls=(o.hulls||HULLS_BY_STAGE[stage]||[]).map(h=>Array.isArray(h)?{id:h[0],kind:h[1],mastUp:false}:h);
  const fills={boss:{fill:'room',house:id+':kapitan',room:'hall'},vault:{fill:'room',house:id+':kapitan',room:'b0'},
   beds:{fill:'piece',key:'kr_houses'}};
  for(const k in PIECES)if(PIECES[k].slot&&PIECES[k].slot!=='lookouts')fills[PIECES[k].slot]={fill:'piece',key:k};
  fills.lookouts={fill:'piece',key:'kr_mast_tree'};
  const spec=areas=>KCAMP.pirateCove({id,world,faction:'PF-02',prefix:'kr_',stage,hulls,areas,cagesAshore:true,
   kit:[{kind:'kr_careen',need:{area:PIECES.kr_careen.w*PIECES.kr_careen.d}},{kind:'kr_ancestor',need:{area:PIECES.kr_ancestor.w*PIECES.kr_ancestor.d}}],
   fills,goods:{spice:o.spice==null?400:o.spice,cloth:o.cloth==null?600:o.cloth,tools:o.tools==null?300:o.tools},
   density:{spice:500,cloth:300,tools:1500},containers:o.containers,
   site:Object.assign({x:0,z:0,axis:[0,1],width:30,wind:[0,-1]},o.site||{}),road:o.road,ground:o.ground,box:o.box,cover:o.cover});
  /* two passes: the census (keyed by id and world, the same both times) gives the houses; their lots and the pieces' boxes
     then size the strand */
  let rec=spec(null);
  const C=rec.census,r=C.roles,seed0=KRAND.hash(KCAMP.seedOf(world,'kr:'+id),1),houses=[];
  const mk=(st,n,frame)=>{const H=house({standing:st,stage,seed:KRAND.hash(seed0,st.length,n),id:id+':'+(st==='kapitan'?'kapitan':st+'-'+n),frame});houses.push(H);return H;};
  const need=Math.max(0,C.total-r.captives);
  if(C.total>0||stage==='shattered'){
   mk('kapitan',0,'clan');
   let hands=r.lieutenants+r.smiths+r.cooks,slept=Math.min(need,SLEEPS.clan),n=0;
   while(hands>0&&slept<need){const H=mk('hand',n++);hands-=H.kr.sleeps;slept+=H.kr.sleeps;}
   n=0;while(slept<need){const H=mk('oar',n++);slept+=H.kr.sleeps;}
   if(stage==='shattered'&&houses.length<3){mk('hand',0);mk('oar',0);}}
  /* the contract lays a slot as a band across the strand, its length its area over the strand's width: so each area here is
     the depth the piece or the houses take along the walkway (plus a path), times that width */
  const Wd=(o.site&&o.site.width!=null?o.site.width:30),band=d=>(d+GAP)*Wd,areas={};
  if(houses.length){const rest=houses.slice(1);areas.boss=band(houses[0].lot.d);
   let rows=0;for(let i=0;i<rest.length;i+=2)rows+=Math.max(rest[i].lot.d,rest[i+1]?rest[i+1].lot.d:0)+GAP;areas.beds=Math.max(rows,GAP)*Wd;}   /* two rows along the walkway */
  for(const k in PIECES){const P0=PIECES[k];if(P0.slot&&P0.slot!=='lookouts'&&P0.slot!=='mounts'&&P0.slot!=='beds')areas[P0.slot]=band(P0.d);}
  areas.kr_careen=band(PIECES.kr_careen.d);areas.kr_ancestor=band(PIECES.kr_ancestor.d);
  rec=spec(areas);
  const beds=houses.reduce((a,H)=>a+(H.state==='abandoned'?0:H.kr.sleeps),0);
  const faults=(rec.faults||[]).slice();
  if(C.total>0&&beds<need)faults.push('houses: '+beds+' beds for '+need);
  houses.forEach(H=>validate(H).forEach(m=>faults.push(H.id+': '+m)));
  mastsOk(hulls,o.canopy==null?11:o.canopy).forEach(m=>faults.push('masts: '+m));
  return{cove:rec,houses,beds,hulls,pieces:PIECES,chart:chart(KRAND.hash(seed0,7)),faults,error:faults[0]};}

 return{house,validate,cove,chart,mastsOk,RULES,PIECES,STANDING,FRAMES,SLEEPS,GRAFTS,HULLS_BY_STAGE,STAGE_STATE,MAST_H,SCRAP_MAX};
})();
if(typeof module!=='undefined')module.exports=KRMOD;
