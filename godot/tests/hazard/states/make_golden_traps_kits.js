// node godot/tests/hazard/states/make_golden_traps_kits.js -- the page's named hazard state functions sampled for the Godot
// port (godot/krator/hazard/states/traps_fire_lava.gd and kits.gd; traps_kits_test.gd reads golden_traps_kits.json):
//   KTRAPS.state (core/biome/37-core-traps.js), KFIRE.run (a live KFIRE.run, rebound from the export's `front` so the page
//   and the port read the same arrivals), KLAVA.flow (a KLAVA sim, its cells written out for the port's stand-in),
//   GEYSER.state, KORONA.pitState and GODT.lake (the kits' own code, cut from their fragments by marker and run here)
'use strict';
const fs=require('fs'),path=require('path');
const ROOT=path.join(__dirname,'..','..','..','..');
const F=p=>path.join(ROOT,p);
const src=p=>fs.readFileSync(F(p),'utf8');
require(F('core/rand/08-core-rand.js'));
const KT=require(F('core/tags/50-core-tags.js'));require(F('core/tags/52-core-tags-vocab.js'));
eval(src('core/biome/37-core-traps.js'));
eval(src('core/hazard/20-core-hazard.js'));
eval(src('core/biome/38-core-fire.js'));
require(F('core/terrain/46-core-lava.js'));
const H=globalThis.KHAZ,TR=globalThis.KTRAPS,KFIRE=globalThis.KFIRE,KLAVA=globalThis.KLAVA;
// a piece of a kit's fragment, from a marker to the end of another (inclusive)
function cut(text,a,b){const i=text.indexOf(a);if(i<0)throw new Error('no marker '+a);const j=text.indexOf(b,i);if(j<0)throw new Error('no end '+b);return text.slice(i,j+b.length);}
const clamp=(v,a,b)=>v<a?a:v>b?b:v;

const T=KT.create({build:'hz-states'});
const tags={};                                 // id -> the record's tags.trap (rides in the exported record for the port)
function add(r){const s=T.add(r);if(r.tags.trap)tags[s.id]=r.tags.trap;return s;}

// ---- KTRAPS.state: carnivores (Korona's way: tags.trap beside tags.hazard)
const kor=src('biomes/korona/src/50-biome-korona-species.js');
const KORONA={SPEED:1};
Function('KORONA','KTRAPS','KHAZ','clamp',cut(kor,'KORONA.MEMBRANE=','KHAZ.speed=KORONA.SPEED;}')+'\n'+cut(kor,'KORONA.HAZARDS=','KORONA.HAZARDS[key]);};'))(KORONA,TR,H,clamp);
const snap=TR.make({kind:'snap',mouth:.3,preyMax:'person',danger:.8});
add({'class':'flora',kind:'plant',name:'A snap trap',at:[5,0,5],r:1,h:1,tags:{trap:snap,hazard:KORONA.hazardOf('beartrap',snap,'kor-snap-1')}});
const grab=TR.make({kind:'grab',mouth:1,preyMax:'person',danger:.9,cycle:{wait:600,shut:1.5,digest:500,reopen:300}});
add({'class':'flora',kind:'plant',name:'A maneater',at:[9,0,5],r:2,h:3,tags:{trap:grab,hazard:Object.assign(KORONA.hazardOf('maneater',grab,'x'),{seed:12345})}});
add({'class':'flora',kind:'plant',name:'A raw flypaper',at:[12,0,5],r:1,h:1,tags:{trap:{kind:'flypaper',mouth:.03,cycle:{wait:100,shut:40}},hazard:{kind:'grab',danger:.4,stateFn:'KTRAPS.state'}}});
add({'class':'flora',kind:'plant',name:'A snare',at:[15,0,5],r:1,h:1,tags:{trap:TR.make({kind:'snare',mouth:.1,preyMax:'person',danger:.7,cycle:{wait:900,shut:.4,digest:3000,reopen:600}}),hazard:{kind:'poison',danger:.7,stateFn:'KTRAPS.state',seed:'numb-7'}}});
add({'class':'flora',kind:'plant',name:'A pitcher',at:[18,0,5],r:1,h:1,tags:{trap:TR.make({kind:'pitfall',mouth:.2,preyMax:'small',danger:.3}),hazard:{kind:'drown',stateFn:'KTRAPS.state'}}});
add({'class':'flora',kind:'plant',name:'No trap',at:[21,0,5],r:1,h:1,tags:{hazard:{kind:'grab',stateFn:'KTRAPS.state'}}});
// ---- KORONA.pitState: the punji pit's membrane
['pit-a','pit-b'].forEach(function(id,i){add({'class':'flora',kind:'plant',name:'A punji pit '+id,at:[30+i*4,0,5],r:1.2,h:2,
  tags:{trap:{kind:'pitfall',danger:1,membrane:{phase:TR.phase(id),seed:7,hang:.6}},hazard:KORONA.hazardOf('punjipit',{danger:1},id)}});});
add({'class':'flora',kind:'plant',name:'A pit with no membrane',at:[40,0,5],r:1.2,h:2,tags:{trap:{kind:'pitfall',danger:1},hazard:KORONA.hazardOf('punjipit',{danger:1},'pit-c')}});

// ---- GEYSER.state: the record's own cycle, and a bound geyser whose clock an erupt moved
const gey=src('biomes/geyser/src/46-biome-geyser-layout.js');
const GEYSER={},GR={geysers:[],springs:[]};
Function('GEYSER','R','KTRAPS','KHAZ',cut(gey,'GEYSER.byKey=',"KHAZ.STATES['GEYSER.state']=GEYSER.state;"))(GEYSER,GR,TR,H);
const g1={key:'gy-1',kind:'cone',period:80,pre:6,dur:10,steam:15,off:13,sprayR:8,H:20};
const g2={key:'gy-2',kind:'cone',period:47.5,pre:4.25,dur:7,steam:9.5,off:-3.3,sprayR:5,H:12};
add({'class':'feature',kind:'geyser',name:'Geyser one',at:[0,0,30],tags:{hazard:GEYSER.hazard.geyser(g1)}});
add({'class':'feature',kind:'geyser',name:'Geyser two',at:[10,0,30],tags:{hazard:GEYSER.hazard.geyser(g2)}});
const g2live={key:'gy-2',period:g2.period,pre:g2.pre,dur:g2.dur,steam:g2.steam,off:20-g2.pre+.01};   // GEYSER.erupt('gy-2', 20)

// ---- KFIRE.run: a live fire through a history's fuel
const hist=KFIRE.history({height:function(){return 0;},burn:function(x,z){return .55+.4*Math.abs(Math.sin(x*.013+z*.007));},R:300,cell:20,seed:5,old:0,fires:[],warp:null});
const run=KFIRE.run(hist,{x:10,z:-20,wind:[1,.3]});
if(!run.ok)throw new Error('the fire did not take');
const fh=H.fireHazard(run,{lit:5,burn:30,smoulder:100,smoulderK:.3});
const fireRec=add({'class':'feature',kind:'fire',name:'A grass fire',at:fh.at,tags:{hazard:fh.hazard}});
H.bindFire(T.get(fireRec.id),run);
const fh2=H.fireHazard(run,{lit:-50});
const fireRec2=add({'class':'feature',kind:'fire',name:'An older fire',at:fh2.at,tags:{hazard:fh2.hazard}});
H.bindFire(T.get(fireRec2.id),run);
add({'class':'feature',kind:'fire',name:'An unbound fire',at:[0,0,-200],tags:{hazard:{kind:'fire',stateFn:'KFIRE.run',fire:{lit:0},shape:{type:'box',w:20,d:20,h:12}}}});

// ---- KLAVA.flow: a sim run on a slope (the vent off at 900 s), bound by id and by key
const NX=24,NZ=24,ST=5,HT=[];for(let j=0;j<NZ;j++)for(let i=0;i<NX;i++){const x=i*ST,z=j*ST;HT.push(40-.25*x+3*Math.sin(z*.08)+.002*(z-60)*(z-60));}
const sim=KLAVA.create({x0:0,z0:0,step:ST,nx:NX,nz:NZ,heights:HT,seed:3,rough:.2,dtMax:30});
sim.vent({x:15,z:60,r:8,Q:function(t){return t<900?6:0;},T:1400});
sim.run(+(process.env.LAVA_S||5400));
const lz=sim.hazard({}),lzk=sim.hazard({key:'flow-b'});
const lavaA=add({'class':'feature',kind:'lava',name:'A lava flow',at:lz.at,tags:{hazard:lz.hazard}});
const lavaB=add({'class':'feature',kind:'lava',name:'A lava flow by key',at:lzk.at,tags:{hazard:lzk.hazard}});
const lavaC=add({'class':'feature',kind:'lava',name:'An unbound flow',at:lz.at,tags:{hazard:lz.hazard}});
KLAVA.bind(T.get(lavaA.id),sim);KLAVA.bind('flow-b',sim);

// ---- GODT.lake: the lava lake's time-lapse on a bowl (the kit's hypsometry and eruption, cut from its fragment)
const god=src('biomes/godthrone/src/89c-host-lake.js');
const PIT={x:120,z:-80,rimR:200},bowl=(x,z)=>{const r=Math.hypot(x-PIT.x,z-PIT.z);return .004*r*r-100+6*Math.sin(x*.02)*Math.cos(z*.017);};
const GF={step:10,nx:61,nz:61,x0:PIT.x-300,z0:PIT.z-300,heights:[]};
for(let j=0;j<GF.nz;j++)for(let i=0;i<GF.nx;i++)GF.heights.push(bowl(GF.x0+i*GF.step,GF.z0+j*GF.step));
const lakeCode=cut(god,'const LAKE=STN.vent?','})():null;').replace('return{E,V,','return{VV,n,E,V,');
if(lakeCode.indexOf('return{VV,n,')<0)throw new Error('the lake fragment changed: no return{E,V,');
const lakeStates=cut(god,"KHAZ.STATES['GODT.lake']=",'return{state:s.phase===\'erupting\'?\'molten\':\'crusting\',k:s.phase===\'erupting\'?1:.5,on:true};};');
const LAKE=Function('STN','GROUND_F','PIT','terrainH','VENT','clamp','TAU','KHAZ',lakeCode+'\nconst P=PIT;\n'+lakeStates+'\nreturn LAKE;')
  ({vent:true},GF,PIT,bowl,{top:-20},clamp,Math.PI*2,H);
const E=LAKE.E;
const lakeRec=add({'class':'feature',kind:'hazard',name:'The lava lake',at:[PIT.x,E.L0-5,PIT.z],
  tags:{hazard:H.GROUND.lavaLake(PIT.rimR,{shape:{type:'cyl',r:PIT.rimR,h:E.Lmax-E.L0+10,y0:0},stateFn:'GODT.lake'})}});

// ---- the export, each record carrying its tags.trap
const ex=H.export(T);
ex.records.forEach(function(r){if(tags[r.id])r.tags={trap:tags[r.id]};});
// the fires rebound from the front as exported (the arrivals rounded to .01 s): what the port reads
function fromFront(Fr){const N=Fr.N,cs=Fr.cs,x0=Fr.x0,z0=Fr.z0,A=new Map();Fr.cells.forEach(function(c,i){A.set(c,Fr.arrive[i]);});
  const near=(x,z)=>clamp(Math.round((z-z0)/cs),0,N-1)*N+clamp(Math.round((x-x0)/cs),0,N-1);
  /* (the arrivals as the page's run holds them, a grid of N x N: KHAZ's per-cell radiant heat reads it) */
  const grid=new Array(N*N).fill(Infinity);Fr.cells.forEach(function(c,i){grid[c]=Fr.arrive[i];});
  return {ok:true,order:Fr.cells,arrive:grid,N:N,cs:cs,x0:x0,z0:z0,at:function(x,z){const c=near(x,z);return A.has(c)?A.get(c):Infinity;},
    range:function(t0,t1){const lo=function(t){let a=0,b=Fr.cells.length;while(a<b){const m=(a+b)>>1;if(Fr.arrive[m]<t)a=m+1;else b=m;}return a;};return [lo(t0),lo(t1)];}};}
ex.records.forEach(function(r){if(r.front)H.bindFire(T.get(r.id),fromFront(r.front));});

const enc=v=>v===Infinity?'inf':v===-Infinity?'-inf':(typeof v==='number'&&isNaN(v))?'nan':v;
function pack(s){const o={state:s.state,k:enc(s.k),on:s.on};['left','warn','hidden'].forEach(function(k){if(s[k]!==undefined)o[k]=enc(s[k]);});return o;}
const samples=[];
function sample(id,t,speed,p,extra){const s=H.state(T.get(id),t,speed,p?p[0]:null,p?p[1]:null);const o={id:id,t:t,speed:speed,p:p||null,s:pack(s)};if(extra)Object.assign(o,extra);samples.push(o);}
const idOf=name=>ex.records.find(r=>T.get(r.id).name===name).id;

// the clocks: fine early, then cubed out to ~3.7e6 s (a snap trap's fortnight)
const ts=[];for(let i=0;i<60;i++)ts.push(+(i*13.7).toFixed(4));for(let i=1;i<90;i++)ts.push(+(i*i*i*5.31+i*.137).toFixed(4));
const trapIds=['A snap trap','A maneater','A raw flypaper','A snare','A pitcher','No trap','A punji pit pit-a','A punji pit pit-b','A pit with no membrane'].map(idOf);
[1,60].forEach(function(sp){trapIds.forEach(function(id){ts.forEach(function(t){sample(id,t,sp);});});});
// geysers: first the record's cycle (nothing bound), then gy-2 bound live (its erupt), then the show's clock
const gyIds=['Geyser one','Geyser two'].map(idOf);
const gts=[];for(let i=0;i<200;i++)gts.push(+(i*1.37-20).toFixed(4));
gyIds.forEach(function(id){gts.forEach(function(t){sample(id,t,1,null,{geyser:'record'});});});
GR.geysers.push(g2live);
gyIds.forEach(function(id){gts.forEach(function(t){sample(id,t,1,null,{geyser:'bound'});});});
GEYSER.SHOW={t:33.3};
gyIds.forEach(function(id){[0,10,99].forEach(function(t){sample(id,t,1,null,{geyser:'show'});});});
GEYSER.SHOW=null;GR.geysers.length=0;
// the pits' own state (hang, gap, scar, progress)
const pits=[];[0,.13,.5,.999].forEach(function(ph){gts.concat([300,719.9,720.3,720.6,780,840.6,1000,1200.5]).forEach(function(t){pits.push({phase:ph,t:t,s:KORONA.pitState({phase:ph},t)});});});
// fires: whole and at points over the box, many times
const fts=[-10,0,4,5,6,20,35,60,90,130,200,300,420,560,700,900,1100,1300,1600,2000];
[fireRec.id,fireRec2.id,idOf('An unbound fire')].forEach(function(id){const r=ex.records.find(q=>q.id===id),s=r.shape;
  fts.forEach(function(t){sample(id,t,1);
    for(let a=-1;a<=1;a+=.25)for(let b=-1;b<=1;b+=.25){const x=+(r.at[0]+a*(s.w/2+15)+.37).toFixed(3),z=+(r.at[2]+b*(s.d/2+15)-.21).toFixed(3);sample(id,t,1,[x,z]);}});});
// the fire's radiant heat by its nearest burning cell (KHAZ radiantK's fire branch), at points round and beyond the box
const radiant=[];
[fireRec.id].forEach(function(id){const r=ex.records.find(q=>q.id===id),s=r.shape;
  [20,60,130,300,560].forEach(function(t){for(let a=-1.4;a<=1.4;a+=.35)for(let b=-1.4;b<=1.4;b+=.35){
    const x=+(r.at[0]+a*(s.w/2)+.41).toFixed(3),z=+(r.at[2]+b*(s.d/2)-.17).toFixed(3);radiant.push({id:id,t:t,p:[x,z],d:H.doses(T.get(id),x,z,t,1)});}});});
// lava: three views of the sim's clock (now, an hour on, two days on), the cells written for the port's stand-in
const lavaViews=[];const t0=sim.t;
[0,3600,172800].forEach(function(dt){sim.t=t0+dt;const N=sim.nx*sim.nz,cells={h:[],dep:[],frozeAt:[],molten:[],pond:[]};
  for(let k=0;k<N;k++){const i=k%sim.nx,j=(k-i)/sim.nx,c=sim.at(sim.x0+i*sim.cs,sim.z0+j*sim.cs);
    cells.h.push(c.h);cells.dep.push(c.dep);cells.frozeAt.push(enc(c.frozeAt));cells.molten.push(!!c.molten);cells.pond.push(!!c.pond);}
  lavaViews.push({t:sim.t,molten:sim.molten,x0:sim.x0,z0:sim.z0,cs:sim.cs,nx:sim.nx,nz:sim.nz,cells:cells});
  const v=lavaViews.length-1;
  [lavaA.id,lavaB.id,lavaC.id].forEach(function(id){sample(id,sim.t,1,null,{lava:v});
    for(let x=-3.3;x<NX*ST+3;x+=4.1)for(let z=-2.7;z<NZ*ST+3;z+=4.3)sample(id,sim.t,1,[+x.toFixed(3),+z.toFixed(3)],{lava:v});});});
sim.t=t0;
// the lake: its days, the state bound to each, at points across the pit
const days=[-1];for(let f=0;f<=1.2;f+=.05)days.push(E.days*f);for(let g=0;g<=1.3;g+=.1)days.push(E.days+E.crustDays*g);days.push(E.days+E.crustDays+5);
const lakeAt=[];
days.forEach(function(day,di){const s=LAKE.at(day);lakeAt.push({day:day,s:s});LAKE.state=s;
  sample(lakeRec.id,0,1,null,{lake:di});
  for(let r=0;r<=PIT.rimR+30;r+=23)for(let a=0;a<6.2;a+=1.1)sample(lakeRec.id,0,1,[+(PIT.x+r*Math.cos(a)).toFixed(3),+(PIT.z+r*Math.sin(a)).toFixed(3)],{lake:di});});
LAKE.state=null;sample(lakeRec.id,0,1,null,{lake:-1});
const lake={VV:Array.from(LAKE.VV),n:LAKE.n,E:{Q0:E.Q0,tau:E.tau,T:E.T,days:E.days,crustDays:E.crustDays,L0:E.L0,coneTop:E.coneTop}};

const out={records:ex.records,samples:samples,radiant:radiant,binds:{lava:[lavaA.id,'flow-b'],lake:lakeRec.id},geyserBound:{'gy-2':g2live},pits:pits,lavaViews:lavaViews,lake:lake,lakeAt:lakeAt};
fs.writeFileSync(path.join(__dirname,'golden_traps_kits.json'),JSON.stringify(out)+'\n');
const cnt={};samples.forEach(function(s){const r=ex.records.find(q=>q.id===s.id);const k=r.hazard.stateFn;cnt[k]=(cnt[k]||0)+1;});
const st={};samples.forEach(function(s){const k=s.s.state;st[k]=(st[k]||0)+1;});
console.log('golden_traps_kits.json: '+ex.records.length+' records, '+samples.length+' samples',JSON.stringify(cnt),JSON.stringify(st),'lava t',t0,'molten',sim.molten);
