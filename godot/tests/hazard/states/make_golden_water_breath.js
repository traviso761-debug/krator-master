// node godot/tests/hazard/states/make_golden_water_breath.js -- the page's water and breath state functions sampled for the
// Godot port (godot/krator/hazard/states/water.gd and breath.gd; water_breath_test.gd reads golden_water_breath.json):
//   KHAZ.tide, KHAZ.race (core/hazard/23-core-hazard-tide.js), KHAZ.tsunami (24-core-hazard-tsunami.js), on records built as
//   core/hazard/test-hazard-tide.js and test-hazard-tsunami.js build them; GILLS.suck (the stations' 87-host-gills.js, on
//   biomes/gills/src/44-gills-life.js's GILLS.breath) and LUNG.breath (biomes/clivobredos/src/41-biome-lung-data.js, loaded
//   as biomes/clivobredos/tests/test-lung.js loads it).
// The tsunami's wave (core/water/ext/64-core-water-tsunami.js, WATER.tsunami) is not ported: every sample and stateAt the
// hazard asks of it is recorded here by (mode, x, z, t) and replayed to the Godot side as its bound source.
'use strict';
const fs=require('fs'),path=require('path');
const ROOT=path.join(__dirname,'..','..','..','..');
const C=p=>path.join(ROOT,'core',p);
const rd=f=>fs.readFileSync(path.join(ROOT,f),'utf8');
global.window=global;
require(C('rand/08-core-rand.js'));
const KT=require(C('tags/50-core-tags.js'));require(C('tags/52-core-tags-vocab.js'));
eval(fs.readFileSync(C('biome/37-core-traps.js'),'utf8'));
eval(rd('core/clock/20-core-clock.js')+';global.KCLOCK=KCLOCK;');
eval(fs.readFileSync(C('water/ext/64-core-water-tsunami.js'),'utf8'));
const AT=path.join(ROOT,'core','atmos');
eval(['../shader/06-core-khook.js','../shader/06b-core-kcolor.js'].concat(fs.readdirSync(AT).filter(f=>/^89-atmos-.*\.js$/.test(f)).sort())
  .map(f=>fs.readFileSync(path.join(AT,f),'utf8')).join('\n')+';global.ATMOS=ATMOS;');
eval(rd('core/atmos/fx/89-atmos-fx-deckday.js'));
for(const n of ['20-core-hazard.js','21-core-hazard-flow.js','23-core-hazard-tide.js','24-core-hazard-tsunami.js'])eval(rd('core/hazard/'+n));
const H=globalThis.KHAZ;
global.KHAZ=H;
eval(rd('biomes/gills/src/44-gills-life.js')+';global.GILLS=GILLS;');
eval(rd('biomes/clivobredos/src/41-biome-lung-data.js')+';global.LUNG=LUNG;');
const f4=v=>(+v).toFixed(4);
const out={};

// ================================================================ the tides
const T=KT.create({build:'wb-golden'});
const tideMode={m:'normal'};
H.bindTide('sound',function(t){
  if(tideMode.m==='drawdown')return {y:-7.5,vy:-0.008,vRace:-4.2,drawdown:true};
  if(tideMode.m==='surge')return {y:8.2,vy:0.015,vRace:5.4,drawdown:false};
  const w=2*Math.PI/86400;
  return {y:5.4*Math.sin(w*t),vy:5.4*w*Math.cos(w*t),vRace:4.8*Math.cos(w*t),drawdown:false};});
H.bindTide('plain',t=>2*Math.sin(t/5000)+0.5);           /* a number: vy by the central difference */
H.bindTide('bare',t=>({y:3*Math.cos(t/9000)-1}));        /* an object without vy or vRace */
const bench=T.add({'class':'feature',kind:'slipway',name:'Careening Ghat',at:[0,1.0,0],r:12,h:16,
  tags:{hazard:H.TIDE.bench(12,{basin:'sound',full:1.4,drawdownY:-6.8})}});
const bench2=T.add({'class':'feature',kind:'slipway',name:'Plain ghat',at:[30,0.2,-10],
  tags:{hazard:H.TIDE.bench({w:20,d:8},{basin:'plain',full:0.8,warnRate:0.0001,warnLead:900})}});
const bench3=T.add({'class':'feature',kind:'quay',name:'Bare quay',at:[-30,-0.5,10],
  tags:{hazard:H.TIDE.bench([[-6,-4],[6,-4],[7,5],[-5,6]],{basin:'bare',drawdownY:-3.2})}});
const race=T.add({'class':'feature',kind:'narrows',name:'West Sector Lock Race',at:[100,0,0],
  tags:{hazard:H.TIDE.race({w:30,d:20,h:24},{basin:'sound',axis:[1,0],vMax:4.8,slackV:0.35,falloff:'none'})}});
const race2=T.add({'class':'feature',kind:'narrows',name:'Plain race',at:[140,0,40],ry:0.4,
  tags:{hazard:H.TIDE.race(15,{basin:'plain',axis:[3,4],vMax:3,slackV:0.2,vyScale:4000})}});
const race3=T.add({'class':'feature',kind:'narrows',name:'Bare race',at:[-140,0,-40],
  tags:{hazard:H.TIDE.race({w:12,d:40},{basin:'bare',axis:[0,-2]})}});
const tideRecs=[bench,bench2,bench3,race,race2,race3];
const tideT=[0,1,2500,7200,18000,21600,30000,43200,50000,64800,72000,86399.5,100000];
const tideY=[null,-8,-3,-0.4,0,0.2,1.05,1.2,3,6,12];
const tideStates=[],tideSamples=[],raceMoves=[];
['normal','surge','drawdown'].forEach(m=>{tideMode.m=m;
  ['sound','plain','bare'].forEach(b=>tideT.forEach(t=>tideSamples.push({mode:m,basin:b,t,s:H.tideSample(b,t)})));
  tideRecs.forEach(r=>tideT.forEach(t=>tideY.forEach(y=>{
    tideStates.push({mode:m,id:r.id,t,y,st:H.state(r,t,null,r.at[0],r.at[2],y)});})));
  [race,race2,race3].forEach(r=>tideT.forEach(t=>[[0,0],[5,3],[14,0],[-20,9]].forEach(dp=>[null,-2,10].forEach(y=>{
    const x=r.at[0]+dp[0],z=r.at[2]+dp[1];raceMoves.push({mode:m,id:r.id,x,z,t,y,m:H.moveAt(r,x,z,t,y)});}))));});
tideMode.m='normal';
out.tide={records:H.export(T).records,raw:tideRecs.map(r=>({id:r.id,hazard:r.tags.hazard})),samples:tideSamples,states:tideStates,moves:raceMoves,
  builders:[
    {fn:'bench',p:12,o:{basin:'sound',full:1.4,drawdownY:-6.8},out:H.TIDE.bench(12,{basin:'sound',full:1.4,drawdownY:-6.8})},
    {fn:'bench',p:{w:20,d:8},o:{basin:'plain',full:0.8,warnRate:0.0001,warnLead:900,danger:.5},out:H.TIDE.bench({w:20,d:8},{basin:'plain',full:0.8,warnRate:0.0001,warnLead:900,danger:.5})},
    {fn:'race',p:{w:30,d:20,h:24},o:{basin:'sound',axis:[1,0],vMax:4.8,slackV:0.35,falloff:'none'},out:H.TIDE.race({w:30,d:20,h:24},{basin:'sound',axis:[1,0],vMax:4.8,slackV:0.35,falloff:'none'})},
    {fn:'race',p:[[0,0],[5,0],[5,5]],o:{kind:'drown',y0:-3},out:H.TIDE.race([[0,0],[5,0],[5,5]],{kind:'drown',y0:-3})}]};

// ================================================================ the tsunami (WATER.tsunami recorded, replayed in Godot)
const TS=globalThis.WATER.tsunami({key:'cove',regime:'seamount',dir:[1,0],shoreOrigin:[0,0],drawdownM:7.0,boreHeightM:14.0,runupMaxM:28.0,
  startS:-650,inlandReachM:950,frontWidthM:28});
const tsMode={m:'calm'};
const rec={sample:{},state:{},fn:{}};
const proxy={sample:(x,z,t)=>{const r=TS.sample(x,z,t);rec.sample[tsMode.m+'|'+f4(x)+'|'+f4(z)+'|'+f4(t)]=r;return r;},
  stateAt:t=>{const r=TS.stateAt(t);rec.state[tsMode.m+'|'+f4(t)]=r;return r;},trimlineM:TS.trimlineM};
H.bindTsunami('cove',proxy);
const hf=TS.hazardFn();
H.bindTsunami('fn',(x,z,t)=>{const r=hf(x,z,t);rec.fn[tsMode.m+'|'+f4(x)+'|'+f4(z)+'|'+f4(t)]=r;return r;});
const R=KT.create({build:'wb-ts'});
const zone=R.add({'class':'feature',kind:'coast',name:'Arch Cove Tsunami Zone',at:[0,0,0],
  tags:{hazard:H.TSUNAMI.zone({w:2200,d:1200,h:60},{key:'cove',fullDepth:1.4,fluxLethal:18.0})}});
const fnRec=R.add({'class':'feature',kind:'quay',name:'Quay',at:[60,2.5,0],r:20,h:30,
  tags:{hazard:H.TSUNAMI.zone(20,{key:'fn',kind:'crush',effect:'bleed'})}});
const high=R.add({'class':'feature',kind:'quay',name:'High quay',at:[400,6,30],r:60,h:40,
  tags:{hazard:H.TSUNAMI.zone(60,{key:'cove',trimlineM:12,fullDepth:2,fluxLethal:30,falloff:'linear'})}});
const tsRecs=[zone,fnRec,high];
const tsStates=[],tsMoves=[];
const modes=['calm','tremor','drawdown','bore','runup','backwash','seiche','live'];
const tsT=[0,20,60,120,180,260,400,700];
const tsX=[-300,-100,0,15,60,140,200,420,500,850,1200],tsZ=[0,30],tsY=[null,0.2,1,2.5,5,8,26.8,30];
modes.forEach(m=>{tsMode.m=m;TS.setMode(m);const tl=m==='live'?tsT:[0];
  tsRecs.forEach(r=>{
    tl.forEach(t=>tsStates.push({mode:m,id:r.id,t,x:null,z:null,y:null,st:H.state(r,t,null,null,null,null)}));
    tl.forEach(t=>tsX.forEach(x=>tsZ.forEach(z=>tsY.forEach(y=>tsStates.push({mode:m,id:r.id,t,x,z,y,st:H.state(r,t,null,x,z,y)})))));
    tl.forEach(t=>tsX.forEach(x=>[null,0.2,7.2,30].forEach(y=>tsMoves.push({mode:m,id:r.id,x,z:0,t,y,m:H.moveAt(r,x,0,t,y)}))));});});
TS.setMode('calm');
out.tsunami={records:H.export(R).records,raw:tsRecs.map(r=>({id:r.id,hazard:r.tags.hazard})),trimlineM:TS.trimlineM,
  recorded:rec,states:tsStates,moves:tsMoves,
  builders:[{p:{w:2200,d:1200,h:60},o:{key:'cove',fullDepth:1.4,fluxLethal:18.0},out:H.TSUNAMI.zone({w:2200,d:1200,h:60},{key:'cove',fullDepth:1.4,fluxLethal:18.0})},
    {p:20,o:{key:'fn',kind:'crush',effect:'bleed'},out:H.TSUNAMI.zone(20,{key:'fn',kind:'crush',effect:'bleed'})},
    {p:60,o:{key:'cove',trimlineM:12,fullDepth:2,fluxLethal:30,falloff:'linear'},out:H.TSUNAMI.zone(60,{key:'cove',trimlineM:12,fullDepth:2,fluxLethal:30,falloff:'linear'})}]};

// ================================================================ the Gills' suck (the stations' one line, its clock a variable here)
let gillsDays=0;
H.STATES['GILLS.suck']=(r,h,t)=>{const k=1-GILLS.breath(gillsDays);return{state:k>0?'drawing':'still',k,on:k>0};};
const G=KT.create({build:'wb-gills'});
const sump=G.add({'class':'feature',kind:'mouth',name:'Gill mouth',at:[0,-8,0],
  tags:{hazard:{kind:'grab',danger:.7,falloff:'linear',shape:{type:'cyl',r:6,h:12,y0:-8},move:{speed:.5,pull:1.2,to:[0,-8,0]},stateFn:'GILLS.suck'}}});
const gb=[],gs=[];
for(let i=0;i<=600;i++){const t=-3+i*0.0137;gb.push({t,breath:GILLS.breath(t),nod:GILLS.nodPhase(t)});}
[{phase:0.1},{phase:0.37},{phase:0.9},{phase:0.6431}].forEach(o=>gb.push({lib:o.phase,breath:GILLS.breath(o)}));
const peaks=[0,1,2,7,30,100.5,365].map(d=>({day:d,hour:GILLS.peakHour(d)}));
for(let i=0;i<=200;i++){gillsDays=i*0.031+0.004;gs.push({days:gillsDays,st:H.state(sump,123)});}
out.gills={record:H.export(G).records[0],breath:gb,peaks,states:gs};

// ================================================================ the Cliff Lungs' breath
const Lw=[null,{},{summer:0},{summer:-1,cloud:0},{summer:1},{summer:0,cloud:1},{summer:0,wet:.2},{summer:0,sun:0},{summer:-.4,cloud:.3,wind:12,wet:.5,sun:.6},{wind:0},{wet:2,cloud:-1,wind:20}];
const le=[];
for(let i=0;i<=160;i++){const t=i*0.0613+3.01;Lw.forEach((W,wi)=>le.push({t,w:wi,e:LUNG.engines(t,W)}));}
[0,60,120,180,240,300].forEach(d=>[2,6.5,12,18.6].forEach(h=>le.push({t:d+h/24,w:0,e:LUNG.engines(d+h/24,null)})));
const rk=[];['draw','cold','film','sphincter'].forEach(role=>[-1,-.2,-.1,-.03,0,.01,.03,.1,.2,.5,1].forEach(b=>rk.push({role,b,r:LUNG.roleK(role,b)})));
const deck=[];for(let h=-3;h<=27;h+=0.25)deck.push({h,k:LUNG.deckK(h)});
const bands=[1.6,1.58,1.55,1.5,1.43,1.37,1.3,1.21,1.12,1.06,1.0,0.97,0.5].map(a=>({atm:a,b:LUNG.bandAt(a)}));
const atm=[0,500,1500,3000,4200].map(y=>({y,atm:LUNG.atmAt(y),back:LUNG.yAt(LUNG.atmAt(y))}));
const LT=KT.create({build:'wb-lung'});
const lrecs=['draw','cold','film','sphincter','none'].map((role,i)=>LT.add({'class':'feature',kind:'lung',name:'Lung '+role,at:[i*20,0,0],r:4,h:4,
  tags:{hazard:{kind:'grab',stateFn:'LUNG.breath',seed:role==='none'?'lung0.bell':'lung0.bell:'+role}}}));
const ls=[];
[[0.5,null],[10.5,{summer:0}],[10.27,{summer:0}],[10.775,{summer:0}],[10.083,{summer:-1,cloud:0}],[180.1,null],[3.6,{summer:.3,cloud:.5}]].forEach(q=>{
  LUNG.now=()=>q;lrecs.forEach(r=>ls.push({now:q,id:r.id,st:H.state(r,0)}));});
LUNG.now=()=>[0.5,null];
out.lung={weathers:Lw,engines:le,roleK:rk,deck,bands,atm,records:H.export(LT).records,states:ls};

fs.writeFileSync(path.join(__dirname,'golden_water_breath.json'),JSON.stringify(out)+'\n');
console.log('golden_water_breath.json: tide '+tideStates.length+' states, '+raceMoves.length+' moves; tsunami '+tsStates.length+' states, '+tsMoves.length+
  ' moves; gills '+gs.length+'; lung '+le.length+' engines, '+ls.length+' states');
