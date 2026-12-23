/* ================================================================= GLASS-EATERS: the BF-06 bandits' houses, the record (kits/yuni/PLAN-GLASS-EATERS.md G1)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND, via core/modhouse), keyed by name.
   GEMOD is a third modular tier beside YMOD and YFMOD, a spec on core/modhouse (KMODHOUSE.create) composed on the frontier tier:
   a Glass-Eater house is a YFMOD outlaw house (same 0.6 m grid, span cap, frame, openings, annex spots and rules) that the band
   has made its own: walls cut into the slot's rock for a cave, iron-strapped doors, their own smoked panes on the middle and the
   rich (never on the front, an outlaw sees out but not in), an iron grate where the frontier leaves a vent, one stolen tin roof at
   most, flues and smoke pots, pot racks and jar stacks, a shard-topped wall, and the dress of a retort camp (cullet heaps, soot,
   sulfur stains, the cracked-retort mark). Cracked Davo's own house carries the signal post on its tower.
   Frames (plan section 0 records the merge): ledge (a YFMOD longhouse on basalt: bunk rows on a ledge), cave (a YFMOD dugout cut
   into rock, not loess: frame.rock), claim (a raider's shelter), towerhouse (a lieutenant's or the boss's). The plan's bunkrow is a
   ledge; its works frame is the retort row, a fixed piece (59k).
   Roles: raider (poor), apprentice (middle, on a ledge), lieutenant (middle, a tower), boss (rich). frame.occupant stays 'outlaw'
   so every YFMOD rule that reads it still holds; frame.role says which Glass-Eater lives there.
   The parts are added to YFMOD.PARTS (additive: YFMOD's own fill never picks them), so YFMOD.openings, annexes and trisOf, and the
   frontier drawer (59h), read them; their drawers are 59j's. */
const GEMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const Y=typeof YFMOD!=='undefined'?YFMOD:require('./59f-yu-frontier-record.js');
 const{u,pickW,irng,r2}=KMH;
 const EPS=1e-6;
 const P=['poor'],PM=['poor','middle'],MR=['middle','rich'],ALL=['poor','middle','rich'],R=['rich'];

 const GE_PARTS={
  /* walls and roofs */
  cut:       {slot:'wall',t:.45,wealth:P,tris:0,heavy:true,ge:true,name:'cut into the slot\'s rock, the face dressed'},
  rock:      {slot:'roof',pitch:0,wealth:P,tris:40,walls:['cut'],frames:['cave'],ge:true,name:'the rock overhead'},
  tin:       {slot:'roof',pitch:8,wealth:PM,tris:70,walls:['rubble','rammed','banco','wattle','plank'],stolen:true,ge:true,name:'stolen tin sheets, roped down'},
  /* doors and windows */
  ironStrap: {slot:'door',w:.9,h:1.8,wealth:ALL,tris:130,ge:true,name:'plank door strapped with bar iron, a spy slit'},
  smoked:    {slot:'window',w:.5,y0:1.1,y1:1.7,wealth:MR,tris:60,smoked:true,ge:true,name:'a pane of their own smoked glass'},
  grate:     {slot:'window',w:.6,y0:1.7,y1:2.1,wealth:ALL,tris:50,ge:true,name:'an iron grate over a plank shutter'},
  /* roof tops */
  flue:      {slot:'top',wealth:ALL,tris:40,hearth:true,ge:true,name:'an iron-banded flue, a cracked retort for a cowl'},
  signal:    {slot:'top',wealth:MR,tris:90,ge:true,name:'signal post: a polished pan on a pole, a smoke pot under it'},
  smokePots: {slot:'top',wealth:ALL,tris:50,flatOnly:true,ge:true,name:'dung-smoke pots for a night raid'},
  /* annexes */
  potRack:   {slot:'ann',w:1.8,d:1.2,wealth:ALL,tris:90,ge:true,name:'a rack of glass and clay pots'},
  jarStack:  {slot:'ann',w:1.2,d:1.2,wealth:ALL,tris:70,ge:true,name:'a stack of naphtha jars in straw'},
  /* the yard */
  shardWall: {slot:'yard.wall',h:1.6,t:.5,wealth:MR,tris:30,ge:true,name:'dry-stone wall topped with broken glass'},
  /* dress */
  cullet:    {slot:'dress',wealth:ALL,tris:40,ge:true,name:'a heap of cullet by the door'},
  glassMosaic:{slot:'dress',wealth:R,tris:40,ge:true,name:'retort glass set in the render round the door'},
  sootBand:  {slot:'dress',wealth:ALL,tris:20,ge:true,name:'a soot band over the door and the flue'},
  sulfurStain:{slot:'dress',wealth:ALL,tris:20,ge:true,name:'yellow sulfur stains down the wall'},
  warnMark:  {slot:'dress',wealth:ALL,tris:20,ge:true,name:'the cracked-retort mark daubed by the door'}
 };
 const PARTS=Y.PARTS;for(const k in GE_PARTS)if(!PARTS[k])PARTS[k]=GE_PARTS[k];

 const KINDS=['ledge','cave','claim','towerhouse'];
 const BASE={ledge:'longhouse',cave:'dugout',claim:'claim',towerhouse:'towerhouse'};
 const ROLES=['raider','apprentice','lieutenant','boss'];
 const WEALTH={
  poor:{frame:[['ledge',4],['cave',4],['claim',2]],role:'raider'},
  middle:{frame:[['ledge',3],['towerhouse',4]],role:null},
  rich:{frame:[['towerhouse',1]],role:'boss'}
 };
 /* YFMOD's caps: the band's dress fits under them (G1 test: poor max ~2200, middle ~3000, rich ~3600) */
 const CAP={poor:3000,middle:7000,rich:14000};
 const FRAME_TRIS={poor:0,middle:0,rich:0};
 const roleOf=(wealth,kind)=>WEALTH[wealth].role||(kind==='towerhouse'?'lieutenant':'apprentice');
 const SITE={ledge:'basalt',cave:'basalt',claim:'basalt',towerhouse:'basalt'};

 /* the YFMOD house a Glass-Eater house is made from (deterministic in wealth, seed, kind and site) */
 function baseOf(seed,wealth,kind,o){
  return Y.house({wealth,seed,occupant:'outlaw',site:o&&o.site==='tuff'?'tuff':SITE[kind],kind:BASE[kind],abandoned:!!(o&&o.abandoned),id:'ge-base'});}

 function frameOf(seed,wealth,kind,o){o=o||{};
  if(o.kind&&KINDS.indexOf(o.kind)>=0&&WEALTH[wealth].frame.some(e=>e[0]===o.kind))kind=o.kind;
  const B=baseOf(seed,wealth,kind,o),F=JSON.parse(JSON.stringify(B.frame));
  if(F.kind!==BASE[kind])throw new Error('GEMOD: YFMOD gave '+F.kind+' for '+kind);
  F.base=F.kind;F.kind=kind;F.role=roleOf(wealth,kind);F.culture='glass-eaters';
  if(kind==='cave'){F.rock=true;for(const c of F.cells){c.wall='cut';c.t=PARTS.cut.t;}}
  return{lot:B.lot,frame:F};}

 function styleOf(seed,wealth,F,o){o=o||{};
  const B=baseOf(seed,wealth,F.kind,o),S=JSON.parse(JSON.stringify(B.style));
  S.role=F.role;S.culture='glass-eaters';S.yuni='none';
  S.smoked=wealth!=='poor'&&u(seed,'ge.smoked',1)<(wealth==='rich'?1:.6);
  S.stolen=wealth!=='rich'&&u(seed,'ge.tin',1)<.25;
  return S;}

 const isYuniDress=p=>!!(PARTS[p]&&PARTS[p].yuni);
 const overlap=(a,b)=>Math.min(a.x1,b.x1)-Math.max(a.x0,b.x0)>1e-3&&Math.min(a.z1,b.z1)-Math.max(a.z0,b.z0)>1e-3;

 function fill(seed,wealth,F,S,o){o=o||{};
  const B=baseOf(seed,wealth,F.kind,o),slots={},cs=F.cells;
  for(const k in B.slots)slots[k]=B.slots[k];
  /* walls and roofs: a cave's are the rock; one stolen tin roof on a pitched cell */
  if(F.rock)for(const c of cs){slots[c.id+'.wall']='cut';slots[c.id+'.roof']='rock';}
  if(S.stolen){const c=cs.find(q=>q.storeys===1&&['sod','thatch'].indexOf(slots[q.id+'.roof'])>=0&&PARTS.tin.walls.indexOf(slots[q.id+'.wall'])>=0);
   if(c)slots[c.id+'.roof']='tin';}
  /* openings: the band's doors, no vent left as a hole, smoked panes off the front */
  for(const k in slots){const m=/^(\w+)\.([SNEW])\.(\d+)\.(\d+)$/.exec(k);if(!m)continue;const p=slots[k];
   if(p==='barred'&&(wealth==='rich'||u(seed,'ge.strap.'+k,1)<.5))slots[k]='ironStrap';
   else if(p==='vents')slots[k]='grate';
   else if(S.smoked&&m[2]!=='S'&&(p==='shuttered'||p==='gut'||p==='glazed'))slots[k]='smoked';}
  /* roof tops: a flue for the hearth's chimney now and then; the boss's tower (and a lieutenant's, often) the signal; smoke pots */
  for(const c of cs){const tops=Object.keys(slots).filter(k=>k.indexOf(c.id+'.top.')===0);let n=tops.length;
   for(const k of tops)if((slots[k]==='chimney'||slots[k]==='potChimney')&&u(seed,'ge.flue.'+k,1)<.5)slots[k]='flue';
   if(c.storeys>1&&(wealth==='rich'||(wealth==='middle'&&u(seed,'ge.signal',1)<.6)))slots[c.id+'.top.'+(n++)]='signal';
   const flat=!!PARTS[slots[c.id+'.roof']].flat,hasLadder=tops.some(k=>slots[k]==='ladder');
   if(flat&&hasLadder&&u(seed,'ge.pots.'+c.id,1)<.5)slots[c.id+'.top.'+(n++)]='smokePots';}
  /* annexes: the frontier's sunk cistern (an open jar mouth, drawn dark) becomes a jar stack of the same size; then a pot rack and
     a jar stack where a spot is free */
  for(const k in slots)if(/^ann\.\d+$/.test(k)&&slots[k]==='cistern')slots[k]='jarStack';
  const hx=F.front.x1+.6,hz=F.front.z1+.6,used={},placed=[];
  for(const k in slots){const m=/^ann\.(\d+)$/.exec(k);if(m){used[m[1]]=1;placed.push(Y.annexRect({frame:F,slots},+m[1]));}}
  const want=['potRack'];if(wealth!=='poor'||u(seed,'ge.jars',1)<.5)want.push('jarStack');
  for(const p of want){for(let k=0;k<F.spots.length;k++){if(used[k])continue;const s=F.spots[k],A=PARTS[p];
    if(s.along<A.w-EPS||s.out<A.d-EPS)continue;
    const r=Y.annexRect({frame:F,slots:{['ann.'+k]:p}},k);
    if(!r||r.x0<-hx+.6-EPS||r.x1>hx-.6+EPS||r.z0<-hz+.6-EPS||r.z1>hz-.6+EPS)continue;
    if(cs.some(c=>overlap(r,c))||(F.yard&&!s.inYard&&overlap(r,F.yard))||(F.bank&&overlap(r,F.bank))||placed.some(q=>overlap(r,q)))continue;
    const pen=Y.penOf({seed,frame:F,slots});
    if(pen&&overlap(r,{x0:pen.cx-pen.r,x1:pen.cx+pen.r,z0:pen.cz-pen.r,z1:pen.cz+pen.r}))continue;
    used[k]=1;placed.push(r);slots['ann.'+k]=p;break;}}
  /* the yard: the middle and the rich top their wall with glass */
  if(slots['yard.wall']==='abatis'&&wealth!=='poor')slots['yard.wall']='shardWall';
  /* dress: the Yuni dress goes (they are no one's settlers now); the retort camp's comes */
  const keep=Object.keys(slots).filter(k=>/^dress\.\d+$/.test(k)).sort((a,b)=>+a.split('.')[1]-+b.split('.')[1]).map(k=>slots[k]).filter(p=>!isYuniDress(p));
  for(const k of Object.keys(slots))if(/^dress\.\d+$/.test(k))delete slots[k];
  const add=[...keep,'cullet','warnMark'];
  if(cs.some(c=>Object.keys(slots).some(k=>k.indexOf(c.id+'.top.')===0&&PARTS[slots[k]].hearth)))add.push('sootBand');
  if(u(seed,'ge.sulfur',1)<.4)add.push('sulfurStain');
  if(wealth==='rich')add.push('glassMosaic');
  add.forEach((p,i)=>{slots['dress.'+i]=p;});
  return slots;}

 /* need and extra tris as YFMOD's (they are not exported: the same sums) */
 function needOf(H){const F=H.frame;let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  const add=(a,b,c,d)=>{x0=Math.min(x0,a);x1=Math.max(x1,b);z0=Math.min(z0,c);z1=Math.max(z1,d);};
  for(const c of F.cells)add(c.x0,c.x1,c.z0,c.z1);
  for(const a of Y.annexes(H))add(a.x0,a.x1,a.z0,a.z1);
  if(F.bank)add(F.bank.x0,F.bank.x1,F.bank.z0,F.bank.z1);
  return{w:r2(x1-x0),d:r2(z1-z0),x0:r2(x0),x1:r2(x1),z0:r2(z0),z1:r2(z1),front:r2(H.lot.d/2-z1)};}
 const extraTris=H=>{let t=0;for(const c of H.frame.cells)t+=160+120*(c.storeys-1)+(c.round?120:0);
  if(H.frame.bank)t+=80;if(H.slots['yard.wall'])t+=PARTS[H.slots['yard.wall']].tris*12;return t;};

 /* interior: the frontier's, keyed and set for the band */
 const IXW={poor:.1,middle:.3,rich:.55};
 function interior(H){const I=Y.interior(H),F=H.frame;
  I.key='yu_ge_'+H.wealth+'_'+F.role+'_'+F.kind+'@'+H.seed;I.set='glass-eaters';I.band='glass-eaters';I.culture='outlaw-bf06';I.wealth=IXW[H.wealth];
  /* outlaw-bf06 chains outlaw (shared HQ + BF-06 ge_* rows), then yuni-poor, yuni-common, scrap, generic */
  I.name='Glass-Eater '+F.role+' ('+F.kind+', '+H.wealth+')';I.note='made from record (GEMOD.interior): '+F.kind+', '+F.cells.length+' cells, '+F.role;
  return I;}

 /* ---------------------------------------------------------------- rules: YFMOD's, the roof rule widened for the rock, and the band's */
 const RULES={};
 for(const k in Y.RULES)if(k!=='roof follows its wall'&&k!=='under its cap'&&k!=='a farmer keeps water and grain')RULES[k]=Y.RULES[k];
 RULES['roof follows its wall']=H=>H.frame.cells.filter(c=>{const rid=H.slots[c.id+'.roof'],r=PARTS[rid],w=H.slots[c.id+'.wall'];if(!r)return true;
   if(r.walls.indexOf(w)<0)return true;if(r.frames&&r.frames.indexOf(H.frame.kind)<0&&r.frames.indexOf(H.frame.base)<0)return true;
   if(H.frame.kind==='cave'&&rid!=='rock')return true;if(H.frame.base==='dugout'&&H.frame.kind!=='cave'&&rid!=='earth')return true;return false;})
   .map(c=>c.id+' '+H.slots[c.id+'.roof']+' on '+H.slots[c.id+'.wall']);
 RULES['under its cap']=H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[];
 RULES['no void openings']=H=>Object.keys(H.slots).filter(k=>H.slots[k]==='vents'||H.slots[k]==='cistern');   /* both draw a dark card (59g) */
 RULES['one stolen part at most']=H=>{const n=Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&(PARTS[H.slots[k]].stolen||PARTS[H.slots[k]].salvage)).length;return n>1?['stolen parts '+n]:[];};
 RULES['smoked glass only middle and rich, never on the front']=H=>Object.keys(H.slots).filter(k=>H.slots[k]==='smoked'&&(H.wealth==='poor'||/\.S\.\d+\.\d+$/.test(k)));
 RULES['the boss keeps a signal']=H=>H.frame.role!=='boss'||Object.keys(H.slots).some(k=>H.slots[k]==='signal')?[]:['no signal post'];
 RULES['the band\'s mark']=H=>Object.keys(H.slots).some(k=>H.slots[k]==='warnMark')?[]:['no cracked-retort mark'];
 RULES['no Yuni dress']=H=>Object.keys(H.slots).filter(k=>isYuniDress(H.slots[k]));
 RULES['a cave is in rock']=H=>H.frame.kind!=='cave'?[]:H.frame.cells.filter(c=>H.slots[c.id+'.wall']!=='cut').map(c=>c.id).concat(H.frame.rock?[]:['frame not rock']);

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.role,F.site,S.age,S.wear,F.cells.map(c=>c.id+':'+r2(c.x1-c.x0)+'x'+r2(c.z1-c.z0)).join(';')].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 /* ---------------------------------------------------------------- the naphtha magazine (the HQ's store, 59k yu_ge_magazine)
    Every container the store rule counts (core/camp/outlaws/53 KCAMP.glassEaters.CONTAINERS must be this list), and where each
    stands in the piece's own frame (origin the piece's centre, +z the front): a half-sunk bunker, inside x -6.3..2.1,
    z -3.6..1.2, its door at x -2.1 on the front; the cistern cut beside it. Each item {good, x, y, z, w, h, d} is one container
    drawn at its true size (a jar 0.44 m by 0.6 m holds 0.091 m3; a sulfur sack 0.5 x 0.35 x 0.3 m; a grain sack 0.6 x 0.42 x
    0.28 m; the cistern 3.1 x 5.4 x 1.5 m). Sizes and counts are guesses until the HQ is measured on its ground. */
 const MAGAZINE={
  containers:[
   {good:'naphtha',cap_kg:80,cap_m3:0.08,n:40},{good:'kerosene',cap_kg:80,cap_m3:0.08,n:8},
   {good:'sulfur',cap_kg:50,cap_m3:0.05,n:32},{good:'water',cap_kg:25000,cap_m3:25,n:1},{good:'grain',cap_kg:50,cap_m3:0.07,n:30}],
  bunker:{x0:-6.9,x1:2.7,z0:-4.2,z1:1.8,t:.6,h:2.4,door:{x:-2.1,w:1.0,h:1.9}},
  cistern:{x0:3.3,x1:7.0,z0:-4.2,z1:1.8,curb:.3,depth:1.5},
  layout(){const out=[];
   /* jars: two rows of twelve against the back wall, two tiers (the upper on a plank shelf): naphtha first, kerosene last */
   let n=0;for(const ty of[.1,.87])for(const z of[-3.35,-2.85])for(let i=0;i<12;i++){out.push({good:n<40?'naphtha':'kerosene',kind:'jar',x:r2(-6.0+.5*i),y:ty,z,w:.44,h:.6,d:.44});n++;}
   /* sulfur: eight stacks of four sacks on the east side */
   for(const x of[.6,1.5])for(const z of[-3.2,-2.4,-1.6,-.8])for(let k=0;k<4;k++)out.push({good:'sulfur',kind:'sack',x,y:r2(.3*k),z,w:.5,h:.3,d:.35});
   /* grain: six stacks of five sacks on the west side */
   for(const x of[-5.9,-5.2])for(const z of[-1.9,-1.1,-.3])for(let k=0;k<5;k++)out.push({good:'grain',kind:'sack',x,y:r2(.28*k),z,w:.6,h:.28,d:.42});
   const C=MAGAZINE.cistern;out.push({good:'water',kind:'cistern',x:r2((C.x0+C.x1)/2),y:-C.depth,z:r2((C.z0+C.z1)/2),w:r2(C.x1-C.x0-.6),h:C.depth,d:r2(C.z1-C.z0-.6)});
   return out;}
 };

 const E=KMH.create({name:'GEMOD',idPrefix:'gemod-',defaultWealth:'poor',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{MAGAZINE,GE_PARTS,KINDS,ROLES,CAP,interior,openings:Y.openings,annexes:Y.annexes,links:Y.links,penOf:Y.penOf,LOT:Y.LOT});
})();
if(typeof module!=='undefined')module.exports=GEMOD;
