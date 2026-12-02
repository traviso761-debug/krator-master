// ================================================================= HOST — the Outlands views and checks (read by 99-host-take.js)
// Views are found on the map from what was placed (OUTL.INST). Checks enforce the colony rule across all nine colony types (32 forms)
// plus the three solitary decomposers, each paired with a negative control that must fail.
const STATION_TITLE='the Fog Wall';
const STATION_HINT='The Outlands, station 1: the Fog Wall and its colonial basins, from the fellfield rim (4.5 km) through the fog belt (3.5-4.4 km) and wet band down to the nursery bench, cold steppe, gem shoulder, seep tarn and terminal salt pan (2.3 km). Nine colonial fungoid types (32 forms) wall each other off along dark Voronoi seams; three solitary decomposers work fallen trunks, carrion and dark ravines';
const gh=(x,z,dy)=>Math.max(terrainH(x,z),typeof DRAWN_H==='function'?DRAWN_H(x,z):terrainH(x,z))+(dy==null?0:dy);
const look=(cx,cz,dyc,tx,tz,dyt)=>[cx,gh(cx,cz,dyc),cz,tx,gh(tx,tz,dyt),tz];
function nearForm(key,x,z,f){let b=null,bd=1e18;for(const I of OUTL.INST){if(I.key!==key||(f&&!f(I)))continue;const d=(I.x-x)**2+(I.z-z)**2;if(d<bd){bd=d;b=I;}}return b||{x,z,y:gh(x,z),H:4,cr:2};}
function atForm(I,d,az,dy,ty){const cx=I.x+Math.cos(az)*d,cz=I.z+Math.sin(az)*d;return[cx,Math.max(gh(cx,cz,2),I.y+(dy==null?2:dy)),cz,I.x,I.y+(ty==null?(I.H==null?2:I.H)*.5:ty),I.z];}
function STATION_VIEWS(){
 const V=nearForm('veilcap',0,-1700,I=>I.H>12),L=nearForm('lantern',V.x,V.z),P=nearForm('pleatcol',0,-300),D=nearForm('deckcap',0,200),
  W=nearForm('combmast',0,300),W2=nearForm('combmast',W.x,W.z,I=>I!==W&&I.colony===W.colony&&Math.hypot(I.x-W.x,I.z-W.z)>25),
  Lc=nearForm('lacecrust',-1000,2200),St=nearForm('stilt',ravX(RAV[1],2000),2000),
  Pt=nearForm('podtower',-2200,1650),Em=nearForm('ember',2000,1550,I=>I.c2type&&I.c2type!==I.type),
  Sf=nearForm('saltfan',SALT_PAN.x,SALT_PAN.z),Gb=nearForm('glowbell',RIVER_SEEP.x,RIVER_SEEP.z),Fp=nearForm('frostpuff',0,-3000);
 const dx=W2.x-W.x,dz=W2.z-W.z,dl=Math.hypot(dx,dz)||1;
 return{
  'The fog wall from the shoulder':look(200,2900,30,0,-1400,150),
  'The mosaic from the crest':look(-300,-3000,420,200,1200,0),
  'A veil cap':atForm(V,V.H*1.1,.7,V.H*.35,V.H*.75),
  'Under the veil caps':(function(){const a=.4;return[V.x+Math.cos(a)*6,gh(V.x+Math.cos(a)*6,V.z+Math.sin(a)*6,1.7),V.z+Math.sin(a)*6,V.x-Math.cos(a)*60,gh(V.x-Math.cos(a)*60,V.z-Math.sin(a)*60,8),V.z-Math.sin(a)*60];})(),
  'Lantern stalks':atForm(L,9,2.1,2.5,(L.H==null?5:L.H)*.9),
  'A line of comb masts on a seam':(function(){const cx=W.x-dx/dl*30+dz/dl*8,cz=W.z-dz/dl*30-dx/dl*8;return[cx,gh(cx,cz,3),cz,W2.x,gh(W2.x,W2.z,6),W2.z];})(),
  'Deck caps on the wet band':atForm(D,24,2.6,3,(D.H==null?8:D.H)*.6),
  'Pleat columns on the dry ledges':atForm(P,18,1.2,3,(P.H==null?5:P.H)*.5),
  'Lace crust on the copper beds':atForm(Lc,16,.9,4,.5),
  'The open-cast pit':look(PIT.c[0]+PIT.r*2.2,PIT.c[1]+PIT.r*1.2,35,PIT.c[0],PIT.c[1],-PIT.depth*.6),
  'A wadi and its stilt mounds':atForm(St,14,.3,2.5,.8),
  'Pod towers and brood pads':atForm(Pt,12,.8,2.6,(Pt.H==null?4:Pt.H)*.55),
  'Ember scrub on a steppe seam':atForm(Em,11,1.1,2.4,.7),
  'Salt fans and glass tubes':atForm(Sf,10,2.2,2.2,.5),
  'Mire pads and glow bells':atForm(Gb,10,1.7,2.2,.6),
  'Frost puffs and pebble mats':atForm(Fp,7,.6,1.8,.2),
 };}

const STATION_FORMS=OUTL.TYPES.filter(T=>T.station).reduce((a,T)=>a.concat(Object.values(T.forms)),[]).filter((k,i,a)=>a.indexOf(k)===i);
const DECOMP_KEYS=OUTL.DECOMPOSERS.map(S=>S.key);
const ALL_SPECIES_KEYS=OUTL.SPECIES.map(S=>S.key);

// ---------------------------------------------------------------- the colony and decay checks
const COLCHK={
 placed(C,keys){const zero=keys.filter(k=>!(C[k]>0));return{ok:!zero.length,detail:zero.length?'never placed: '+zero.join(', '):keys.length+' species placed, the scarcest '+keys.map(k=>k+' '+C[k]).sort((a,b)=>+a.split(' ')[1]-+b.split(' ')[1])[0]};},
 types9(M,types){const miss=types.filter(t=>!M.colonies.some(c=>c.type===t));return{ok:!miss.length,detail:miss.length?'missing colony types: '+miss.join(', '):types.length+' colony types seeded ('+M.colonies.length+' total colonies)'};},
 tagged(L){const bad=[];for(const S of L){const t=S.tags||{},k=t.koppen||[],dec=S.type==null;
   const roleOk=dec?(t.colony===null&&t.role==='decomposer'):(t.colony===S.type&&OUTL.ROLES.indexOf(t.role)>=0);
   if(!t.climate||!t.aridity||t.abyssal==null||!t.riparian||!roleOk||!t.harvest||!k.length||k.some(c=>!(c in OUTL.KOPPEN)))bad.push(S.key);}
  return{ok:!bad.length,detail:bad.length?'untagged or invalid colony/role/Koppen: '+bad.join(', '):L.length+' species tagged with climate, Koppen, harvest and colonial or solitary role'};},
 owned(I){const colI=I.filter(f=>f.role!=='decomposer'),A={},bad=colI.filter(f=>{OUTL.COLONY.at(f.x,f.z,A);return !A.c||A.c.id!==f.colony||A.c.type!==f.type;});
  return{ok:colI.length>0&&!bad.length,detail:bad.length?bad.length+' forms outside their colony territory (first '+bad[0].key+' of '+bad[0].colony+')':colI.length+' colonial forms, each inside its own colony territory'};},
 solitary(I,keys){const dec=I.filter(f=>f.role==='decomposer'),bad=dec.filter(f=>f.colony!==null||f.type!==null),miss=keys.filter(k=>!dec.some(f=>f.key===k));
  return{ok:!bad.length&&!miss.length&&dec.length>0,detail:miss.length?'missing decomposers: '+miss.join(', '):bad.length?bad.length+' decomposers carrying a colony id':dec.length+' solitary decomposers across '+keys.length+' saprophyte species (colony null)'};},
 seams(I){const A={},bad=I.filter(f=>{OUTL.COLONY.at(f.x,f.z,A);return f.role==='warden'?!A.seam:A.seam;});
  const cm=I.filter(f=>f.key==='combmast').length,em=I.filter(f=>f.key==='ember').length;
  return{ok:!bad.length&&cm>0&&em>0,detail:bad.length?bad.length+' wrong (first a '+bad[0].key+(bad[0].role==='warden'?' off a seam':' on a seam')+')':!(cm>0&&em>0)?'missing warden species (combmast '+cm+', ember '+em+')':(cm+em)+' wardens (combmast '+cm+', ember '+em+') on seams, '+I.filter(f=>f.role!=='warden').length+' other forms off them'};},
 ore(I){const m=I.filter(f=>f.role==='miner'),bad=m.filter(f=>!(FIELD.oreX(f.x,f.z)>.2));return{ok:m.length>0&&!bad.length,detail:bad.length?bad.length+' of '+m.length+' miners off the ore':m.length+' miners, every one on a copper or turquoise bed, the pit or its spoil'};},
 reach(I){const A={},r=I.filter(f=>f.role==='runner'),bad=r.filter(f=>{OUTL.COLONY.at(f.x,f.z,A);return f.type==='wadi'?!(FIELD.wadiX(f.x,f.z)>=.5&&FIELD.wadiX(f.x,f.z)<.99):A.level!==1;});
  const kinds=['pleatcol','stilt','pebblemat'].filter(k=>r.some(f=>f.key===k));
  return{ok:r.length>0&&!bad.length&&kinds.length===3,detail:bad.length?bad.length+' of '+r.length+' runners on their colony core':kinds.length<3?'runner kinds placed: '+kinds.join(', '):r.length+' runners across all 3 runner species, each on its colony reach'};},
 unlike(W){const pairs=new Set();W.forEach(f=>{if(f.c2type&&f.c2type!==f.type)pairs.add([f.type,f.c2type].sort().join('|'));});
  return{ok:pairs.has('mast|veil')&&pairs.has('copper|mast')&&pairs.has('copper|steppe'),detail:pairs.size?'wardens stand on seams between '+[...pairs].join(', '):'no seam between unlike colonies'};}};

function STATION_CHECKS(add){const I=OUTL.INST;
 add('all nine colony types seeded on the map',COLCHK.types9(OUTL.COLONY,OUTL.STATION_TYPES));
 add('every colonial and solitary species placed',COLCHK.placed(OUTL.PLACED,ALL_SPECIES_KEYS));
 add('every species tagged with its role, Koppen and HV harvest',COLCHK.tagged(OUTL.SPECIES));
 add('every colonial form inside its own colony territory',COLCHK.owned(I));
 add('solitary decomposers carry no colony id',COLCHK.solitary(I,DECOMP_KEYS));
 add('wardens (combmast and ember) only on seams, nothing else on one',COLCHK.seams(I));
 add('miners only on the ore',COLCHK.ore(I));
 add('runners (pleatcol, stilt, pebblemat) on the reach, not the core',COLCHK.reach(I));
 add('seams between unlike colony types (veil|mast, mast|copper, copper|steppe)',COLCHK.unlike(I.filter(f=>f.role==='warden')));}

function STATION_NEGATIVES(add){const I=OUTL.INST,A={};
 const v=I.find(f=>f.key==='veilcap'),w=I.find(f=>f.role==='warden'),m=I.find(f=>f.role==='miner'),r=I.find(f=>f.key==='pleatcol'),dc=I.find(f=>f.role==='decomposer');
 add('a missing colony type',COLCHK.types9({colonies:OUTL.COLONY.colonies.filter(c=>c.type!=='salt')},OUTL.STATION_TYPES));
 const C=Object.assign({},OUTL.PLACED);C[ALL_SPECIES_KEYS[0]]=0;add('a species never placed',COLCHK.placed(C,ALL_SPECIES_KEYS));
 add('a form with an unknown role',COLCHK.tagged([Object.assign({},OUTL.byKey.veilcap,{tags:Object.assign({},OUTL.byKey.veilcap.tags,{role:'gardener'})})]));
 if(v){const o=OUTL.COLONY.colonies.find(c=>c.id!==v.colony);add('a veil cap credited to another colony',COLCHK.owned([Object.assign({},v,{colony:o.id})]));}
 if(dc){add('a solitary decomposer credited to a colony',COLCHK.solitary(I.map(f=>f===dc?Object.assign({},f,{colony:'0_0'}):f),DECOMP_KEYS));}
 if(w){let p=null;for(let k=1;k<60&&!p;k++){const x=w.x+k*3,z=w.z;OUTL.COLONY.at(x,z,A);if(A.c&&!A.seam)p={x,z};}if(p)add('a warden moved off its seam',COLCHK.seams(I.map(f=>f===w?Object.assign({},f,p):f)));}
 if(v){let p=null;for(const f of I)if(f.role==='warden'){p={x:f.x,z:f.z};break;}if(p)add('a veil cap on a seam',COLCHK.seams(I.map(f=>f===v?Object.assign({},f,p):f)));}
 if(m)add('a miner on bare gravel',(function(){for(let k=0;k<400;k++){const x=-2400+k*12,z=1800;if(!(FIELD.oreX(x,z)>.2)&&FIELD.wadiX(x,z)===0)return COLCHK.ore([Object.assign({},m,{x,z})]);}return{ok:true,detail:'no bare gravel found'};})());
 if(r){const c=OUTL.COLONY.colonies.find(c=>c.id===r.colony);add('a pleat column at its colony seed (the core)',COLCHK.reach(I.filter(f=>f.role==='runner').map(f=>f===r?Object.assign({},f,{x:c.x,z:c.z}):f)));}
 add('wardens only between veil colonies',COLCHK.unlike([{type:'veil',c2type:'veil'}]));}
