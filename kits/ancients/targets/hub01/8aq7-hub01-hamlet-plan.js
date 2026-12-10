/* ==================== Hub 01: the robot hamlets, the plan (plain data, [G data]) ====================
   Hub 01's ore comes up at outlying nodes, each a small mining settlement run by machines: a shaft or two, adits, a
   crusher, a loadout, drill rigs, and round a marshalling yard the docks the robots charge in. Each is a core/hamlet
   village (KHAMLET.village, core/hamlet/30-hamlet-village.js) of a culture row of its own, HB_BOTS, passed as an object
   so core/hamlet's table is not touched: a "household" is one robot, the houses are the docks that hold them (a rack of
   four crawlers, a garage of eight, a bay of sixteen, the overseer's dome), the shrine is the AI's relay mast, the hall
   the control node, the store the fabricator, the food the power yard, the warehouse the ore bin.
   HB_HAMLETS.make(ok) lays them out: a pure function of the specs and the ground rule ok(x, z), which the page builds
   from what 8aq-hub01.js knows of its own works (8aq8-hub01-hamlet-draw.js); a node test or Godot hands its own.
   Coordinates are the site's own (x east, z south, from the pit's centre). No three.js, no DOM. */
const HB_BOTS={kit:'ancients',household:1,workShare:.85,slopeMax:.12,
 religious:'hb-relay',civic:'hb-control',general:'hb-fab',food:'hb-power',warehouse:'hb-orebin',
 services:{religious:1,civic:2,general:4,food:2,warehouse:3},
 houses:{poor:[['hb-rack',4,3],['hb-garage',8,2]],middling:[['hb-garage',8,1],['hb-bay',16,1]],
  head:[['hb-overseer',1,1]],middlingShare:.25},
 works:{mine:[{key:'hb-headframe',jobs:30,share:.3},{key:'hb-adit',jobs:16,share:.2},{key:'hb-crusher',jobs:14,share:.2},
  {key:'hb-loadout',jobs:12,share:.15},{key:'hb-drill',jobs:5,share:.15}]},
 focusJobs:{mine:100},reach:{mine:380}};

/* THE MINE SET: each piece's box (w across its front, d deep, h tall; the front faces its lane) and what it is */
const HB_MINESET={
 'hb-headframe':{w:22,d:30,h:44,what:'a shaft: steel headframe over the collar, sheaves, back leg, hoist house'},
 'hb-adit':     {w:20,d:28,h:12,what:'a drift portal in a spoil berm, rails out, ore cars'},
 'hb-crusher':  {w:16,d:30,h:24,what:'a crusher house on legs, its hopper, the incline conveyor from the feed pit'},
 'hb-loadout':  {w:14,d:24,h:28,what:'twin bins on a frame over a rail siding, an ore wagon under them'},
 'hb-drill':    {w:10,d:16,h:26,what:'a tracked drill rig on its pad, mast up'},
 'hb-orebin':   {w:16,d:16,h:18,what:'a hopper bin on legs over the haul lane, the crushed-ore pile beside it'},
 'hb-power':    {w:18,d:14,h:10,what:'the power yard: transformers, the gantry, battery packs'},
 'hb-relay':    {w:10,d:10,h:48,what:'the AI\'s relay mast: a lattice tower, dishes, the eye on top'},
 'hb-control':  {w:14,d:10,h:8, what:'the control node: an armoured block, a lit slit, the aerial'},
 'hb-fab':      {w:20,d:14,h:10,what:'the fabricator: a sawtooth shed that makes and mends the robots'},
 'hb-rack':     {w:9, d:6, h:5, what:'a charging rack: four crawlers docked under a canopy'},
 'hb-garage':   {w:13,d:10,h:7, what:'a garage: eight bays behind two doors, haulers charging'},
 'hb-bay':      {w:20,d:14,h:9, what:'a maintenance bay: a hall with one wide door, haulers and crawlers'},
 'hb-overseer': {w:16,d:16,h:12,what:'the overseer\'s dome: an eight-sided drum, a lit ring, the node\'s eye'}};

/* THE NODES: three, in the valley floor's open sectors between the arms (8aq-hub01.js AR): north-east between the
   gallery and the pipeline, east-south-east between the gallery and the trench, south-south-west below the hangars.
   th in degrees from +x toward +z, r from the pit's centre; the ore body (res) lies beyond the village; workers is the
   node's jobs on the face (core/hamlet's resource.workers). dep: the ore deposits in the body, kits/resources nodes
   ({kind, grade}: RES_ORE, kits/resources/src/42r-res-ore.js), each at the body's point moved t metres along the
   ring (toward larger th) and r metres out; each mine digs the nearest in reach (resSource), so a body of two kinds
   splits its mines between them, and the grade sets the yield (x0.5, x1, x2). */
const HB_HAMLET_SPECS=[
 {id:'hub01-node-a',name:'Node A, the north-east shaft',th:-28,r:1230,res:{th:-24,r:1520},workers:100,pop:150,
  dep:[{kind:'rare-earth',grade:'high',t:0,r:0}]},
 {id:'hub01-node-b',name:'Node B, the east adits',th:30,r:1230,res:{th:34,r:1500},workers:70,pop:110,
  dep:[{kind:'tin',grade:'high',t:-30,r:0},{kind:'copper',grade:'medium',t:30,r:0}]},
 {id:'hub01-node-c',name:'Node C, the south diggings',th:118,r:1170,res:{th:114,r:1450},workers:120,pop:170,
  dep:[{kind:'iron',grade:'medium',t:-30,r:0},{kind:'rare-earth',grade:'low',t:35,r:0}]}];

const HB_HAMLETS=(function(){const D=Math.PI/180,P=(r,th)=>({x:r*Math.cos(th*D),z:r*Math.sin(th*D)});
 const dims=k=>HB_MINESET[k]||null;
 /* make(ok) -> [{spec, v: KHAMLET.village's result}] in the order of the specs: each village sees the ones before it */
 function make(ok){const out=[];
  for(const S of HB_HAMLET_SPECS){const site=P(S.r,S.th),res=P(S.res.r,S.res.th),link=P(S.r-320,S.th);
   const prior=out.map(o=>o.v).filter(v=>!v.error);
   const v=KHAMLET.village({id:S.id,world:12300,culture:HB_BOTS,focus:'mine',site:site,link:link,
    resource:{x:res.x,z:res.z,workers:S.workers},popMax:S.pop,dims:dims,siteReach:220,
    ground:{ok:(x,z)=>ok(x,z)&&!prior.some(p=>p.records.some(r=>Math.abs(r.x-x)<r.w/2+16&&Math.abs(r.z-z)<r.d/2+16))}});
   out.push({spec:S,v:v,deposits:v.error?[]:deposits(S,v,ok)});}
  return out;}
 /* the deposits: kits/resources nodes {id, kind, grade, x, z}, each moved out along its ray, 6 m at a time, until it
    is clear of every record of its village (its outcrop is drawn there) and on ground ok allows */
 function deposits(S,v,ok){const th=S.res.th*D,ux=Math.cos(th),uz=Math.sin(th),tx=-uz,tz=ux,recs=v.records.filter(Boolean);
  const size=g=>typeof RES_ORE!=='undefined'&&RES_ORE.grades[g]?RES_ORE.grades[g].size:5;
  return (S.dep||[]).map((d,i)=>{const h=size(d.grade)+4;let x=0,z=0;
   for(let k=0;k<60;k++){const r=S.res.r+(d.r||0)+k*6;x=r*ux+(d.t||0)*tx;z=r*uz+(d.t||0)*tz;
    if(!recs.some(R=>Math.abs(R.x-x)<R.w/2+h&&Math.abs(R.z-z)<R.d/2+h)&&ok(x,z))break;}
   return {id:S.id+':dep:'+i,kind:d.kind,grade:d.grade,x,z};});}
 return {SPECS:HB_HAMLET_SPECS,ROW:HB_BOTS,SET:HB_MINESET,dims:dims,make:make,deposits:deposits};})();
