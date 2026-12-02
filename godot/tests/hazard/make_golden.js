// node godot/tests/hazard/make_golden.js -- the page's KHAZ on a few records, sampled for the Godot port
// (godot/krator/hazard/khazard.gd; khazard_test.gd reads golden.json and must agree)
'use strict';
const fs=require('fs'),path=require('path');
const C=p=>path.join(__dirname,'..','..','..','core',p);
require(C('rand/08-core-rand.js'));
const KT=require(C('tags/50-core-tags.js'));require(C('tags/52-core-tags-vocab.js'));
eval(fs.readFileSync(C('biome/37-core-traps.js'),'utf8'));
eval(fs.readFileSync(C('hazard/20-core-hazard.js'),'utf8'));
eval(fs.readFileSync(C('hazard/21-core-hazard-flow.js'),'utf8'));
const H=globalThis.KHAZ;
const T=KT.create({build:'hz-golden'});
T.add({'class':'feature',kind:'pool',name:'An acid pool',at:[10,0,0],r:5,h:2,tags:{hazard:{kind:'acid'}}});
T.add({'class':'feature',kind:'vent',name:'A fumarole',at:[-20,0,0],r:4,h:6,tags:{hazard:{kind:'heat',falloff:'linear',cycle:{period:60,warn:5,ramp:2,on:10,after:6}}}});
T.add({'class':'feature',kind:'geyser',name:'A geyser',at:[-40,0,5],r:3,h:8,tags:{hazard:{kind:'heat',dose:4,cycle:{period:90,warn:3,ramp:1.5,on:12,after:20,offset:17,base:.1}}}});
T.add({'class':'feature',kind:'crack',name:'A crack',at:[0,0,40],ry:Math.PI/3,size:[2,30,8],tags:{hazard:{kind:'cold'}}});
T.add({'class':'feature',kind:'marsh',name:'Acid marsh',at:[0,0,-60],tags:{hazard:{kind:'poison',shape:{type:'poly',pts:[[-10,-10],[10,-10],[12,8],[-10,10]],h:3,edge:4}}}});
T.add({'class':'feature',kind:'lava',name:'Lava',at:[60,0,0],r:6,h:1,tags:{hazard:{kind:'lava'}}});
T.add({'class':'feature',kind:'gas',name:'Gas cloud',at:[30,2,30],tags:{hazard:{kind:'gas',shape:{type:'sphere',r:5}}}});
T.add({'class':'feature',kind:'luck',name:'Bad ground',at:[-30,0,-30],r:8,h:4,tags:{hazard:{kind:'luck'}}});
T.add({'class':'feature',kind:'seal',name:'A seal',at:[0,0,80],r:6,h:4,tags:{hazard:{kind:'time',time:{scale:.001}}}});
T.add({'class':'feature',kind:'trap',name:'A trap',at:[15,0,-15],r:1,h:1,tags:{hazard:{kind:'trap',effects:[{effect:'shock',dose:10},{effect:'paralysis',dose:4}]}}});
// moving and pooling (21-core-hazard-flow.js): a throat's in-breath that pulls, a sump's gas that pools, a mire that slows
T.add({'class':'feature',kind:'throat',name:'A throat',at:[-60,0,20],r:6,h:4,tags:{hazard:{kind:'grab',dose:0,falloff:'linear',move:{speed:.4,pull:2.5,slip:.3,still:.8},
  cycle:{period:30,warn:2,ramp:1,on:12,after:0}}}});
T.add({'class':'feature',kind:'sump',name:'A sump',at:[-60,-1,-20],r:5,h:4,tags:{hazard:{kind:'gas',shape:{type:'cyl',r:5,h:4,y0:0,pool:2}}}});
T.add({'class':'feature',kind:'mire',name:'A mire',at:[40,0,-40],r:7,h:2,tags:{hazard:{kind:'sink',move:{speed:.3,sink:.05,to:[2,0,-1]}}}});
// taboo areas: a keep-out ring barring every people (with its luck), a grove barring the raiders, a slab barring two peoples
T.add({'class':'feature',kind:'ring',name:'A keep-out ring',at:[100,0,100],r:12,h:2,tags:{hazard:{kind:'luck'},taboo:{of:null,why:'the dead walk here'}}});
T.add({'class':'feature',kind:'grove',name:'A sacred grove',at:[140,0,90],tags:{taboo:{of:['raider'],why:'the grove is theirs',shape:{type:'poly',pts:[[-8,-6],[9,-4],[7,8],[-6,7]],h:2}}}});
T.add({'class':'feature',kind:'slab',name:'A tomb slab',at:[120,0,140],ry:0.6,size:[10,4,2],tags:{taboo:{of:['monk','iziz'],why:'a tomb'}}});
const ex=H.export(T);
const tpts=[[100,100],[110,100],[113,100],[140,90],[148,95],[135,85],[120,140],[124,141],[118,143],[60,60]];
const whos=['raider','monk','iziz',null,{tags:{faction:'raider'}},{tags:{culture:'monk'}}];
const taboo={areas:ex.areas,forbids:[],ok:[],audit:null};
tpts.forEach(p=>whos.forEach((w,i)=>taboo.forbids.push({p:p,w:i,ids:H.forbids(p[0],p[1],w,T).map(r=>r.id)})));
const shapes=[[95,95],{x:120,z:100,r:9},{x:150,z:80,r:3},{c:[125,135],u:[1,0],v:[0,1],hw:6,hd:3},{c:[60,60],u:[0.8,0.6],v:[-0.6,0.8],hw:4,hd:4},{c:[140,92],u:[1,0],v:[0,1],hw:1,hd:1}];
shapes.forEach((o,k)=>whos.forEach((w,i)=>taboo.ok.push({o:k,w:i,ok:H.tabooOk(w,T)(o)})));
T.add({'class':'feature',kind:'house',name:'A raider hut',at:[140,0,91],r:2,tags:{culture:'raider'}});
T.add({'class':'feature',kind:'house',name:'A monk cell',at:[141,0,92],r:2,tags:{culture:'monk'}});
T.add({'class':'feature',kind:'house',name:'A hut in the ring',at:[104,0,100],r:2,tags:{faction:'iziz'}});
taboo.audit=H.tabooAudit(T);
taboo.people=[{id:'p1',at:[140,0,91],tags:{culture:'raider'}},{id:'p2',at:[141,0,92],tags:{culture:'monk'}},{id:'p3',at:[104,0,100],tags:{faction:'iziz'}}];
const pts=[[10,1,0],[12,1,1],[14.9,1,0],[-20,1,0],[-18,1,1],[-40,1,5],[-38,1,6],[0,1,40],[3,1,44],[-6,1,55],[0,1,-60],[8,1,-52],[11,1,5],
  [60,.5,0],[65,.5,1],[70,.5,0],[67,3,0],[30,2,30],[32,4,31],[-30,1,-30],[0,1,80],[3,1,82],[15,.5,-15],
  [-60,1,20],[-57,1,22],[-55.5,2,20],[-60,-0.5,-20],[-60,0.4,-19],[-58,1.6,-21],[-60,3,-20],[40,.5,-40],[44,.5,-43],[38,1.5,-36]];
const ts=[0,3.5,11,20,33.3,47,59.9,61,77,95,140.25];
const samples=[];
ex.records.forEach(function(r){var rec=T.get(r.id);
  ts.forEach(function(t){var s=H.state(rec,t);samples.push({id:r.id,t:t,state:s.state,k:s.k});});
  pts.forEach(function(p){samples.push({id:r.id,p:p,inside:H.inside(rec,p[0],p[2],p[1]),beyond:H.beyond(rec,p[0],p[2],p[1]),
    doses:ts.slice(0,4).map(function(t){return H.doses(rec,p[0],p[2],t,p[1],12);}),time:H.time?H.time(rec,p[0],p[2],0,p[1]):null});});});
const phases=['a','vent-1','geyser','hz-golden:12','\u00e9t\u00e9'].map(function(id){return {id:id,ph:globalThis.KTRAPS.phase(id)};});
// the ambient bridge: each field read from `cur`, so one value set at a time
let cur={};['pressure','temperature','rain','ph','dust','ash','alkali','visibility'].forEach(function(f){H.provide(f,function(){return cur[f]==null?NaN:cur[f];});});
const sets=[{temperature:20},{temperature:-12},{temperature:-55},{temperature:52,dust:30},{temperature:30,dust:3,alkali:.3},{ph:2.5,rain:6},
  {pressure:.3,temperature:-20},{ash:12,visibility:800},{dust:200},{visibility:40,dust:1},{pressure:.05,ash:40,temperature:75}];
const ambient=sets.map(function(v){cur=v;return {vals:v,hits:H.ambient(0,0,0,0),guarded:H.ambient(0,0,0,0,{dust:.7,cold:.5,hot:1}),sight:H.sight(0,0,0,0)};});
const seen=[[0,100],[10,100],[50,100],[99,100],[120,100],[5,Infinity]].map(function(q){return {d:q[0],range:q[1]===Infinity?null:q[1],k:H.seen(q[0],q[1])};});
// moveAt and poolK at every point and a few times, for the records that have them
const moves=[];ex.records.forEach(function(r){var rec=T.get(r.id),h=H.of(rec);if(!h.move&&!(h.shape&&h.shape.pool!=null))return;
  pts.forEach(function(p){[0,5,13.5,22].forEach(function(t){var m=H.moveAt(rec,p[0],p[2],t,p[1]);moves.push({id:r.id,p:p,t:t,move:m,pool:H.poolK(rec,p[1])});});});});
fs.writeFileSync(path.join(__dirname,'golden.json'),JSON.stringify({records:ex.records,samples:samples,phases:phases,ambient:ambient,seen:seen,moves:moves,taboo:taboo,whos:whos,shapes:shapes})+'\n');
console.log('golden.json: '+ex.records.length+' records, '+samples.length+' samples');
