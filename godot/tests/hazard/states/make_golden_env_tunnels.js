// node godot/tests/hazard/states/make_golden_env_tunnels.js -- the page's env, tunnel and bore state functions sampled for the
// Godot port (godot/krator/hazard/states/env.gd and tunnels.gd; env_tunnels_test.gd reads golden_env_tunnels.json and must agree).
// Three parts, each in its own node process (each needs its own KHAZ): env (20 + 21 + 22-env), tunnel (20 + 22-tunnel, the
// tags' vocabulary loaded so the rows go in) and bore (20 + 22-bore). Each part is the exported records plus an op log the
// Godot test replays in order: states (whole, or at a point, or at a height), crust loads, saves and restores, flood levels,
// bursts, spalls, pressures, breaches, a bound door's live steps, doses.
'use strict';
const fs=require('fs'),path=require('path'),cp=require('child_process');
const C=p=>path.join(__dirname,'..','..','..','..','core',p);
const part=process.argv[2];
if(!part){
  const out={};['env','tunnel','bore'].forEach(function(p){out[p]=JSON.parse(cp.execFileSync(process.execPath,[__filename,p],{encoding:'utf8',maxBuffer:1<<26}));});
  fs.writeFileSync(path.join(__dirname,'golden_env_tunnels.json'),JSON.stringify(out)+'\n');
  console.log('golden_env_tunnels.json: '+Object.keys(out).map(function(k){return k+' '+out[k].records.length+' records, '+out[k].ops.length+' ops';}).join('; '));
  return;
}
require(C('rand/08-core-rand.js'));
const KT=require(C('tags/50-core-tags.js'));require(C('tags/52-core-tags-vocab.js'));
eval(fs.readFileSync(C('biome/37-core-traps.js'),'utf8'));
eval(fs.readFileSync(C('hazard/20-core-hazard.js'),'utf8'));
const H=globalThis.KHAZ;
const ops=[];
const st=(rec,t,x,z,y)=>{const s=H.state(rec,t,null,x,z,y),o={op:'state',id:rec.id,t:t,want:s};if(x!=null){o.x=x;o.z=z;}if(y!=null)o.y=y;ops.push(o);return s;};
const TS=[0,3,10,25,59.9,61,120,333.3,700,1500,3333,7300];
let T;

if(part==='env'){
  eval(fs.readFileSync(C('hazard/21-core-hazard-flow.js'),'utf8'));
  eval(fs.readFileSync(C('hazard/22-core-hazard-env.js'),'utf8'));
  T=KT.create({build:'env-golden'});
  // crusts: one that stays broken, one that heals over a mud pot on its own cycle
  const B=H.ENV.crust(4,{mass:60,below:'heat',under:{danger:.9,dose:3}});
  const crust=T.add({'class':'feature',kind:'crust',name:'Sinter',at:[0,0,0],r:4,h:1,tags:{hazard:B.crust}});B.below.under.crust=crust.id;
  const water=T.add({'class':'feature',kind:'spring',name:'Boiling water',at:[0,0,0],r:4,h:1,tags:{hazard:B.below}});
  const B2=H.ENV.crust([[-3,-3],[3,-3],[3,3],[-3,3]],{mass:80,heal:100,below:'sink',under:{cycle:{period:20,on:10,offset:0}}});
  const c2=T.add({'class':'feature',kind:'crust',name:'Opal crust',at:[50,0,0],r:3,h:1,tags:{hazard:B2.crust}});B2.below.under.crust=c2.id;
  const m2=T.add({'class':'feature',kind:'pot',name:'Mud pot',at:[50,0,0],r:3,h:1,tags:{hazard:B2.below}});
  // night air
  const gas=T.add({'class':'feature',kind:'hollow',name:'Gas hollow',at:[100,0,0],tags:{hazard:H.ENV.nightGas(6)}});
  const gas2=T.add({'class':'feature',kind:'hollow',name:'Gas hollow 2',at:[120,0,0],tags:{hazard:H.ENV.nightGas(5,{base:.2,from:22,to:4,ramp:1.5,cycle:{period:60,on:30,ramp:5,offset:5}})}});
  const cold=T.add({'class':'feature',kind:'floor',name:'Cold floor',at:[140,0,0],tags:{hazard:H.ENV.coldPool(20)}});
  // fronts: a repeating flood, a one-off flood on standing water, a charge, a charge with a bound herd
  const F1=H.ENV.flood([[0,0,200],[50,-2,200],[80,-3,230]],{period:300,start:10,rise:20,hold:30,fall:60,depth:2.5});
  const flood=T.add({'class':'feature',kind:'gorge',name:'Gorge',at:F1.at,ry:0,tags:{hazard:F1.hazard}});
  const F2=H.ENV.flood([[0,5,300],[0,4,360]],{w:3,speed:2,base:.5,depth:1.5,rise:10,hold:5,fall:15,start:20});
  const flood2=T.add({'class':'feature',kind:'gorge',name:'Gorge 2',at:F2.at,ry:0,tags:{hazard:F2.hazard}});
  const S1=H.ENV.stampede([[-100,0,0],[-100,0,120],[-60,0,160]],{fauna:'twosnout',period:200,start:5,len:25,edge:3});
  const stamp=T.add({'class':'feature',kind:'run',name:'The run',at:S1.at,ry:0,tags:{hazard:S1.hazard}});
  const S2=H.ENV.stampede([[-200,0,0],[-200,0,80]],{fauna:['a','b']});
  const herd=T.add({'class':'feature',kind:'run',name:'The herd',at:S2.at,ry:0,tags:{hazard:S2.hazard}});
  H.bindHerd(herd,function(t){return t<50?[{x:-200,z:t,r:4},{x:-198,z:t+6,r:3}]:[];});
  // the clock and the wind, read from vars the ops set
  let HOUR=12,WIND=[0,0];H.bindClock(function(){return HOUR;});H.bindWind(function(){return WIND;});
  const night=(rec,hr,w,t,x,z)=>{HOUR=hr;WIND=w;const s=H.state(rec,t,null,x,z),o={op:'night',id:rec.id,hour:hr,wind:w,t:t,want:s};if(x!=null){o.x=x;o.z=z;}ops.push(o);};
  // crust ops
  [crust,water,c2,m2].forEach(r=>st(r,5));
  const load=(rec,m,t)=>ops.push({op:'load',id:rec.id,mass:m,t:t,want:H.load(rec,m,t)});
  const trip=(rec,t,m)=>ops.push({op:'trip',id:rec.id,mass:m,t:t,want:H.trip(rec,t,m)});
  load(crust,59.9,20);st(crust,21);load(crust,60,20);[19,20,25,1e6].forEach(t=>{st(crust,t);st(water,t);});load(crust,500,30);
  trip(c2,0,70);trip(c2,0,80);[0,3,12,19,50,99.5,100,150].forEach(t=>{st(c2,t);st(m2,t);});
  ops.push({op:'save',want:H.saveCrusts()});
  H.mend(crust.id);ops.push({op:'mend',id:crust.id});st(crust,40);st(water,40);
  ops.push({op:'save',want:H.saveCrusts()});
  const saved={format:'krator-hazard-crusts',version:1,broken:{}};saved.broken[crust.id]={t:7,heal:13};saved.broken[c2.id]={t:200,heal:null};
  H.loadCrusts(saved);ops.push({op:'restore',value:saved});[6,7,12,20.5,199,250].forEach(t=>{st(crust,t);st(water,t);st(c2,t);st(m2,t);});
  ops.push({op:'save',want:H.saveCrusts()});
  load(crust,61,40);st(crust,45);
  H.rearm(crust);ops.push({op:'rearm',id:crust.id});st(crust,45);ops.push({op:'save',want:H.saveCrusts()});
  // night: hours round the clock, winds still to calm, a point's wind
  [0,3,5,6,6.7,7,8,12,17,18,19,19.5,20,21,22.4,23.9].forEach(hr=>{[[0,0],[1.2,.5],[2,2],[0,4.5]].forEach(w=>{night(gas,hr,w,33);night(cold,hr,w,33);});
    [0,17.5,31,47].forEach(t=>night(gas2,hr,[.5,0],t));});
  night(gas,23,[1.5,0],10,103,2);night(gas2,2,[0,0],40,121,1);
  // fronts: whole, at points, at heights
  const fpts=[[0,200],[10,201],[25,203],[25,206],[49,199],[60,210],[70,222],[80,230],[85,235],[-5,200]];
  [0,5,10,15,25,40,60,75,100,130,170,250,309,320,601.5].forEach(t=>{st(flood,t);fpts.forEach(p=>{st(flood,t,p[0],p[1]);st(flood,t,p[0],p[1],-1.2);st(flood,t,p[0],p[1],.1);
    ops.push({op:'floodLevel',id:flood.id,x:p[0],z:p[1],t:t,want:H.floodLevel(flood,p[0],p[1],t)});ops.push({op:'frontAt',id:flood.id,x:p[0],z:p[1],t:t,want:H.frontAt(flood,p[0],p[1],t)});});});
  [0,15,20,25,35,40,50,60,80].forEach(t=>{st(flood2,t);[[0,300],[1,320],[-2,359],[0,365],[4,330]].forEach(p=>{st(flood2,t,p[0],p[1]);st(flood2,t,p[0],p[1],4.8);
    ops.push({op:'floodLevel',id:flood2.id,x:p[0],z:p[1],t:t,want:H.floodLevel(flood2,p[0],p[1],t)});});});
  [0,3,5,8,12,20,30,40,60,199,210,240,410].forEach(t=>{st(stamp,t);[[-100,0],[-100,20],[-97,60],[-100,119],[-90,140],[-70,155],[-60,160],[-50,160],[-120,40]].forEach(p=>{st(stamp,t,p[0],p[1]);
    ops.push({op:'frontAt',id:stamp.id,x:p[0],z:p[1],t:t,want:H.frontAt(stamp,p[0],p[1],t)});});});
  [0,10,30,49,60].forEach(t=>{st(herd,t);[[-200,10],[-200,t],[-198,t+6],[-190,t]].forEach(p=>st(herd,t,p[0],p[1]));});
}

if(part==='tunnel'){
  eval(fs.readFileSync(C('hazard/22-core-hazard-tunnel.js'),'utf8'));
  T=KT.create({build:'tunnel-golden'});
  const deep=T.add({'class':'feature',kind:'deep',name:'The deep stretch',at:[0,0,1000],tags:{hazard:H.TUNNEL.rockburst({shape:{type:'box',w:400,d:32,h:14},
    cycle:{period:600,warn:10,ramp:.4,on:1.6,after:30,afterK:.25,offset:0}})}});
  const deep2=T.add({'class':'feature',kind:'deep',name:'Deep 2',at:[0,0,2000],tags:{hazard:H.TUNNEL.rockburst({shape:{type:'box',w:300,d:20,h:14},seed:'deep-two'})}});
  const turned=T.add({'class':'feature',kind:'deep',name:'Turned',at:[0,0,4000],ry:Math.PI/2,tags:{hazard:H.TUNNEL.rockburst({shape:{type:'box',w:400,d:32,h:14},cycle:{period:600,warn:10,ramp:.4,on:1.6,after:30,offset:0}})}});
  const poly=T.add({'class':'feature',kind:'deep',name:'Bent',at:[50,0,3000],ry:.4,tags:{hazard:H.TUNNEL.rockburst({shape:{type:'poly',pts:[[-20,-60],[20,-60],[25,70],[-15,75]],h:10},
    burst:{cell:25,throw:4,spall:[.1,.6]},cycle:{period:300,warn:5,ramp:.4,on:2,after:10,afterK:.3,offset:12}})}});
  const low=T.add({'class':'feature',kind:'low',name:'The low point',at:[0,-6,5000],tags:{hazard:H.TUNNEL.inrush({shape:{type:'box',w:120,d:32,h:8},
    cycle:{period:3600,warn:60,ramp:200,on:600,after:400,afterK:.15,offset:0}})}});
  const low2=T.add({'class':'feature',kind:'low',name:'Low 2',at:[0,-2,5500],tags:{hazard:H.TUNNEL.inrush({shape:{type:'box',w:60,d:20,h:6,y0:-1}})}});
  const once=T.add({'class':'feature',kind:'karst',name:'G3',at:[0,-6,6000],tags:{hazard:H.TUNNEL.inrush({shape:{type:'box',w:80,d:32,h:8},inrush:{depth:4,deep:1.4,at:1000}})}});
  const ghost=T.add({'class':'feature',kind:'section',name:'The ghost station',at:[0,0,8000],tags:{hazard:H.TUNNEL.seal({shape:{type:'box',w:200,d:32,h:14},seal:{door:'ghost.door',inside:1,outside:.05,bleed:40,refill:900}})}});
  const evs=T.add({'class':'feature',kind:'section',name:'Timetabled',at:[0,0,8500],tags:{hazard:H.TUNNEL.seal({shape:{type:'box',w:60,d:20,h:8},seal:{inside:.9,outside:.1,bleed:30,refill:500,events:[[50,1],[120,.4],[300,0]]}})}});
  const door=T.add({'class':'feature',kind:'section',name:'Bound',at:[0,0,9000],tags:{hazard:H.TUNNEL.seal({shape:{type:'box',w:50,d:32,h:14}})}});
  const fail=T.add({'class':'feature',kind:'section',name:'Leaky hot door',at:[0,0,10000],tags:{hazard:H.TUNNEL.seal({shape:{type:'box',w:50,d:32,h:14},
    seal:{outside:.02,bleed:20,refill:600,fail:{period:3600,warn:30,ramp:10,on:300,after:0,offset:0}}})}});
  const fail2=T.add({'class':'feature',kind:'section',name:'Leaky 2',at:[0,0,10500],tags:{hazard:H.TUNNEL.seal({shape:{type:'box',w:50,d:32,h:14},
    seal:{outside:.3,bleed:60,refill:400,fail:{period:900,warn:20,ramp:30,on:120,after:60,afterK:.2}}})}});
  // rockbursts: states whole and along the axis, burstAt, spalls
  const B=H.burstAt(deep,10.5);
  [deep,deep2,turned,poly].forEach(r=>{TS.concat([10.2,10.5,11,11.9,12,20,41.9,600*3+11,1812]).forEach(t=>{st(r,t);
    const b=H.burstAt(r,t);ops.push({op:'burstAt',id:r.id,t:t,want:b});
    [-60,-7,-5,0,5,20,47,200].forEach(dl=>{const lx=r===turned?b.x:b.x+dl,lz=r===turned?b.z+dl:b.z;st(r,t,lx,lz);});});
    [[600*5+20,4],[600*5+5,1],[3333,8],[7300,null],[0,3]].forEach(q=>ops.push({op:'spalls',id:r.id,t:q[0],n:q[1],want:H.spalls(r,q[0],q[1]==null?undefined:q[1])}));});
  ops.push({op:'note',B:B});
  // inrushes: the flood, states, doses at heights (the water over the feet)
  [low,low2,once].forEach(r=>{TS.concat([30,160,400,950,1000,1120,1200,3000,3500,1e7]).forEach(t=>{st(r,t);ops.push({op:'flood',id:r.id,t:t,want:H.flood(r,t)});
    [-6,-4.5,-3.5,-3.1,-2.5,-1,0].forEach(y=>ops.push({op:'dose',id:r.id,x:r.at[0]+1,z:r.at[2]+2,y:y,t:t,want:H.dose(r,r.at[0]+1,r.at[2]+2,t,y)}));});});
  // seals: closed forms, page events, a bound door stepped live
  [ghost,evs,fail,fail2].forEach(r=>TS.concat([20,50,80,119,120,140,200,300,301,1300,3500,3900]).forEach(t=>{st(r,t);ops.push({op:'pressure',id:r.id,t:t,want:H.pressure(r,t)});}));
  H.breach(ghost,100);ops.push({op:'breach',id:ghost.id,t:100,open:null});
  [100,140,200,300,399].forEach(t=>{st(ghost,t);ops.push({op:'pressure',id:ghost.id,t:t,want:H.pressure(ghost,t)});});
  H.reseal(ghost,400);ops.push({op:'reseal',id:ghost.id,t:400});
  H.breach(ghost,2000,.3);ops.push({op:'breach',id:ghost.id,t:2000,open:.3});
  [400,800,1300,1999,2100,2500,1e6].forEach(t=>{st(ghost,t);ops.push({op:'pressure',id:ghost.id,t:t,want:H.pressure(ghost,t)});});
  H.breach(evs,200,1);ops.push({op:'breach',id:evs.id,t:200,open:1});
  [150,199,200,230,299,300,400,900].forEach(t=>{st(evs,t);ops.push({op:'pressure',id:evs.id,t:t,want:H.pressure(evs,t)});});
  // the bound door: open between 20 and 60 s and .5 from 100 to 130, stepped at dt .5 (the Godot test binds the same function)
  H.bindDoor(door,function(t){return t>=20&&t<60?1:t>=100&&t<130?.5:0;});ops.push({op:'bindDoor',id:door.id});
  for(let i=0;i<400;i++){const t=i*.5;H.sealStep(t,.5,T);if(i%10===9){ops.push({op:'sealStep',t:t,dt:.5,id:door.id,n:10,want:H.pressure(door,t)});st(door,t);}}
}

if(part==='bore'){
  eval(fs.readFileSync(C('hazard/22-core-hazard-bore.js'),'utf8'));
  T=KT.create({build:'bore-golden'});
  const rbO={period:600,warn:8,on:3,after:20,shape:{type:'box',w:37,h:14,d:60},offset:0},irO={period:3600,warn:30,ramp:60,on:600,after:900,shape:{type:'box',w:37,h:6,d:80},offset:0};
  const rb=T.add({'class':'feature',kind:'stretch',name:'The deep stretch',at:[0,0,0],tags:{hazard:H.rockburst(rbO)}});
  const ir=T.add({'class':'feature',kind:'stretch',name:'The karst stretch',at:[0,0,500],tags:{hazard:H.inrush(irO)}});
  const ir2=T.add({'class':'feature',kind:'stretch',name:'Karst 2',at:[0,0,700],tags:{hazard:H.inrush({base:.2,seed:'k2'})}});
  const se=T.add({'class':'feature',kind:'section',name:'Past the inner door',at:[0,0,1000],tags:{hazard:H.seal({door:'door.n.inner',shape:{type:'box',w:37,h:14,d:200}})}});
  ops.push({op:'opts',rockburst:rbO,inrush:irO});
  [rb,ir,ir2,se].forEach(r=>TS.forEach(t=>st(r,t)));
  H.setSeal('door.n.inner',false);ops.push({op:'setSeal',door:'door.n.inner',sealed:false});[0,10,1e5].forEach(t=>st(se,t));
  H.setSeal('door.n.inner',true);ops.push({op:'setSeal',door:'door.n.inner',sealed:true});st(se,10);
}
console.log(JSON.stringify({records:H.export(T).records,raw:H.list(T).map(r=>({id:r.id,hazard:r.tags.hazard})),ops:ops}));
