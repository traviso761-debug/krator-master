// Undertow: the model the starship page draws (src/starship/page.js). An original ocean giant: a deep blue-violet sea
// under amber storm bands, drifting pumice rafts and kelp mats, grey-white storms with waterspouts, a spar station
// tethered to a station on the ice floor. Cut in half or a quarter away to see the shells. The clock runs a 20-hour day
// and a 40-day year with a storm season; T runs it faster.
import {mkRng} from '../core/rng.js';
import {R,LAYERS,world} from './world.js';
import {life,NS} from './life.js';
const DAY=20,YEAR=40,TILT=0.36,SEASONS=['spring','summer','autumn','winter'],TARGET=[4,7,6,2],SPEEDS=[0,0.05,0.25,1,4];
export function model(api){
  const {THREE,scene,renderer,animHooks,C}=api;
  const K=C.undertow||{},NAMES=K.names||{},CARDS=K.cards||{};
  const card=k=>({name:NAMES[k]||k,info:CARDS[k]||''});
  const rnd=mkRng(K.seed==null?4417:K.seed),root=new THREE.Group();scene.add(root);
  renderer.localClippingEnabled=true;
  const clip=[];const reg=m=>{m.clippingPlanes=clip;m.clipIntersection=true;return m;};
  const PZ=new THREE.Plane(new THREE.Vector3(0,0,-1),0),PXE=new THREE.Plane(new THREE.Vector3(-1,0,0),0),PXW=new THREE.Plane(new THREE.Vector3(1,0,0),0);
  const U={uTime:{value:0},uSunD:{value:new THREE.Vector3(1,0,0)},uStorm:{value:Array.from({length:NS},()=>new THREE.Vector4())},uStormV:{value:Array.from({length:NS},()=>new THREE.Vector4())}};
  const pick=[];const P={THREE,root,reg,U,card,pick,rnd};
  const W=world(P);P.flash=()=>W.flash;const L=life(P);
  const sun=new THREE.DirectionalLight(0xfff0d8,1.6);scene.add(sun);scene.add(sun.target);

  // ---- the labels of the shells, in the face of the cut ----
  const labels=new THREE.Group();scene.add(labels);let showLabels=true;
  const label=(text,x,y,z)=>{const c=document.createElement('canvas'),g=c.getContext('2d');c.width=512;c.height=64;g.font='30px Georgia,serif';const w=Math.min(500,g.measureText(text).width+24);
    g.fillStyle='rgba(10,12,22,0.72)';g.fillRect(0,8,w,48);g.fillStyle='#e8dcc0';g.fillText(text,12,42);
    const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),depthTest:false,transparent:true,sizeAttenuation:false}));
    s.center.set(0.02,0.5);s.scale.set(0.2,0.025,1);s.position.set(x,y,z);s.renderOrder=9;s.userData.noWire=true;labels.add(s);};
  for(const [k,r0,r1] of LAYERS){const r=k==='core'?40:(r0+r1)/2,a=k==='air'?2.2:2.45;label(NAMES['layer-'+k]||k,Math.cos(a)*r,Math.sin(a)*r,0.5);}

  // ---- the modes: the same four cuts as Paradise ----
  let mode='half';
  function setMode(m){mode=['half','east','west','closed'].includes(m)?m:'half';clip.length=0;
    if(mode!=='closed')clip.push(PZ);if(mode==='east')clip.push(PXE);if(mode==='west')clip.push(PXW);
    const [fz,fx]=W.faces;fz.g.visible=mode!=='closed';fx.g.visible=mode==='east'||mode==='west';
    fz.m.clippingPlanes=mode==='east'?[new THREE.Plane(new THREE.Vector3(1,0,0),0)]:mode==='west'?[new THREE.Plane(new THREE.Vector3(-1,0,0),0)]:[];
    fx.m.clippingPlanes=[new THREE.Plane(new THREE.Vector3(0,0,1),0)];
    root.traverse(o=>{if(o.material)o.material.needsUpdate=true;});
    labels.visible=showLabels&&mode!=='closed';}
  setMode('half');

  // ---- the clock: h in world hours; the sun's longitude follows it, its latitude the year ----
  let h=DAY*YEAR*0.3+3,speedI=2,t=0,last=0;
  const yearF=()=>((h/DAY)/YEAR)%1,season=()=>SEASONS[Math.floor(yearF()*4)%4];
  const sunD=v=>{const ph=2*Math.PI*h/DAY,dl=TILT*Math.sin(2*Math.PI*yearF());return v.set(Math.cos(ph)*Math.cos(dl),Math.sin(dl),Math.sin(ph)*Math.cos(dl));};
  const lonS=Math.atan2(L.TD.z,L.TD.x);
  const local=()=>{const ph=2*Math.PI*h/DAY;let l=DAY/2-(lonS-ph)*DAY/(2*Math.PI);return ((l%DAY)+DAY)%DAY;};
  const setLocal=lt=>{const d=local(),dh=((lt-d)%DAY+DAY)%DAY;h+=dh;};
  // put the sun over a direction: its local hour lt (10 is noon)
  const dayAt=(n,lt)=>{const lon=Math.atan2(n.z,n.x),ph=2*Math.PI*h/DAY;let l=DAY/2-(lon-ph)*DAY/(2*Math.PI);l=((l%DAY)+DAY)%DAY;h+=((lt-l)%DAY+DAY)%DAY;};
  setLocal(8.5);
  // the first storms: some already grown, one making for the spar station
  for(let i=0;i<5;i++){const s=L.spawn();if(s)s.age=s.life*(0.15+rnd()*0.5);}
  {const E=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),L.TD).normalize(),d=L.TD.clone().applyAxisAngle(new THREE.Vector3().crossVectors(L.TD,E).normalize(),0.22);
    const s=L.spawn(d,L.TD.clone().sub(d).normalize());if(s){s.age=s.life*0.3;s.w0=0.12;}}
  const moonPos=(v,r,per,inc,ph)=>{const a=2*Math.PI*h/per+ph;return v.set(Math.cos(a)*r,Math.sin(a)*r*Math.sin(inc),Math.sin(a)*r*Math.cos(inc));};
  const moonLon=(r,per,inc,ph)=>{const v=moonPos(new THREE.Vector3(),r,per,inc,ph);return Math.atan2(v.z,v.x);};
  const MO=[[6000,30,0.12,0],[9500,70,0.3,2]];
  // what the station hears: the nearest storm, the wind, the tide, the lift
  const angTo=(a,b)=>Math.acos(THREE.MathUtils.clamp(a.dot(b),-1,1));
  const nearest=()=>{let best=null,bd=9;for(const s of L.storms)if(s.on&&s.w>0.02){const a=angTo(s.d,L.TD);if(a<bd){bd=a;best=s;}}return [best,bd];};
  const wind=()=>{const [s,a]=nearest();if(!s)return 18;const k=a/s.w;if(k<0.1)return 12;return Math.round(18+240*Math.max(0,1-k/1.6)*Math.min(1,k/0.25));};
  const tide=()=>{let v=0;MO.forEach(([r,p,i,ph],j)=>{v+=(j?0.6:1.4)*Math.cos(2*(lonS-moonLon(r,p,i,ph)));});return v;};
  const weatherWord=()=>{const [s,a]=nearest();if(!s)return 'calm';const k=a/s.w;return k<0.1?'in the eye':k<0.6?'storm':k<1.1?'squalls':k<1.6?'rain bands':'fair';};
  const V3=new THREE.Vector3();
  MO.forEach(([r,p,i,ph],j)=>moonPos(L.moons[j].position,r,p,i,ph));

  animHooks.push(now=>{const rdt=Math.min(0.1,(now-(last||now))/1000);last=now;t+=rdt;U.uTime.value=t;
    const dh=rdt*SPEEDS[speedI];h+=dh;sunD(V3);U.uSunD.value.copy(V3);sun.position.copy(V3).multiplyScalar(20000);
    MO.forEach(([r,p,i,ph],j)=>moonPos(L.moons[j].position,r,p,i,ph));
    // the storm season: storms form while there are fewer than the season wants
    const on=L.storms.filter(s=>s.on).length,want=TARGET[Math.floor(yearF()*4)%4];if(on<want&&rnd()<0.12*dh)L.spawn();
    L.tick(t,dh,{rdt,liftPeriod:600,calm:on<2});});

  // ---- the views: in the cut they are fixed; on the sea they find what they follow when chosen ----
  const v=(az,el,d,tx,ty,tz,x={})=>Object.assign({az,el,d,tx,ty,tz},x);
  // the camera stands south of what it looks at (turn 0): world up and the local up then share a plane, so the horizon is level
  const aim=(p,n,d,tilt,turn,x={})=>{const e=new THREE.Vector3(0,1,0).addScaledVector(n,-n.y).normalize().negate().applyAxisAngle(n,turn);
    const dir=n.clone().multiplyScalar(Math.cos(tilt)).addScaledVector(e,Math.sin(tilt)).normalize();
    return Object.assign({az:Math.atan2(dir.z,dir.x),el:Math.asin(dir.y),d,tx:p.x,ty:p.y,tz:p.z},x);};
  const big=north=>{let b=null;for(const s of L.storms)if(s.on&&(!north||s.d.y>0.1)&&(!b||s.w0>b.w0))b=s;return b||(north?big(false):null);};
  const TD=L.TD,tr=r=>TD.clone().multiplyScalar(r);
  const VIEWS={
    'Undertow in section':v(Math.PI/2,0.22,3300,0,0,0,{mode:'half'}),
    'A quarter cut away, east':v(0.78,0.3,3500,0,0,0,{mode:'east'}),
    'A quarter cut away, west':v(2.36,0.3,3500,0,0,0,{mode:'west'}),
    'The whole world, closed':v(1.1,0.35,3800,0,0,0,{mode:'closed'}),
    'The core and the ice':v(Math.PI/2,0.1,1500,0,0,0,{mode:'half'}),
    'The twilight band and its lights':v(Math.PI/2,0.05,260,Math.cos(2.0)*935,Math.sin(2.0)*935,0,{mode:'half'}),
    'The tether in the cut':v(Math.PI/2,0.05,620,...tr(775).toArray(),{mode:'half'}),
    'The station on the ice floor':v(Math.PI/2,0.3,55,...tr(553).toArray(),{mode:'half'}),
    'The spar station':v(0,0,0,0,0,0,{follow:'spar',mode:'closed'}),
    'A storm from above':v(0,0,0,0,0,0,{follow:'storm',mode:'closed'}),
    'Waterspouts on the eye wall':v(0,0,0,0,0,0,{follow:'spouts',mode:'closed'}),
    'A pumice raft and its platform':v(0,0,0,0,0,0,{follow:'raft',mode:'closed'}),
    'A raft platform up close':v(0,0,0,0,0,0,{follow:'platform',mode:'closed'}),
    'The kelp mats':v(0,0,0,0,0,0,{follow:'kelp',mode:'closed'}),
    'The night side, lightning':v(0,0,0,0,0,0,{follow:'night',mode:'closed'}),
    'The moons':v(0,0,0,0,0,0,{follow:'moons',mode:'closed'}),
  };
  C.views=VIEWS;
  function apply(x){if(x.mode)setMode(x.mode);if(!x.follow)return;let r=null;const n=new THREE.Vector3();
    if(x.follow==='spar'){n.copy(TD);r=aim(tr(R+0.1),n,1.3,1.05,0.6);}
    else if(x.follow==='storm'||x.follow==='spouts'){const s=big(x.follow==='spouts');if(s){n.copy(s.d);const w=Math.max(s.w,s.w0*0.6);r=x.follow==='storm'?aim(n.clone().multiplyScalar(R+20),n,w*R*4.2,0.3,0):aim(n.clone().applyAxisAngle(new THREE.Vector3().crossVectors(n,new THREE.Vector3(0,1,0)).normalize(),w*0.32).multiplyScalar(R+10),n,80,1.2,0);}}
    else if(x.follow==='raft'){const I=L.platforms[0];n.copy(I.d);r=aim(n.clone().multiplyScalar(R),n,Math.min(I.rad*2.6,24),0.85,0);}
    else if(x.follow==='platform'){const I=L.platforms[0];n.copy(I.d);r=aim(n.clone().multiplyScalar(R+I.body.scale.y+0.12),n,0.9,1.0,0.5);}
    else if(x.follow==='kelp'){const I=L.isles.find(i=>i.kelp&&i.rad>6)||L.isles[2];n.copy(I.d);r=aim(n.clone().multiplyScalar(R),n,Math.min(I.rad*2,20),0.75,0);}
    else if(x.follow==='night'){sunD(n).negate();r=aim(n.clone().multiplyScalar(R),n,1500,0.3,0);}
    // the near moon over the planet's limb: the camera behind the planet, just off the line to the moon
    else if(x.follow==='moons'){dayAt(L.moons[0].position.clone().normalize().negate(),10);MO.forEach(([r,p,i,ph],j)=>moonPos(L.moons[j].position,r,p,i,ph));const M=L.moons[0].position.clone(),m=M.clone().normalize(),side=new THREE.Vector3(0,1,0).addScaledVector(m,-m.y).normalize();
      const Cm=m.clone().multiplyScalar(-2200).addScaledVector(side,1750),dir=Cm.clone().sub(M),d=dir.length();dir.normalize();
      r={az:Math.atan2(dir.z,dir.x),el:Math.asin(dir.y),d,tx:M.x,ty:M.y,tz:M.z};}
    if(r&&x.follow!=='night'&&x.follow!=='moons')dayAt(n,8.8);if(r)Object.assign(x,r);}

  // a #view= link opens a view without onView: apply it here, before the page reads the hash
  {const m=/[#&]view=([^&]*)/.exec(location.hash);if(m){const want=decodeURIComponent(m[1]).toLowerCase();for(const [n,x] of Object.entries(VIEWS))if(n.toLowerCase()===want)apply(x);}}
  const hh=x=>{const a=Math.floor(x),m=Math.floor((x-a)*60);return String(a).padStart(2,'0')+':'+String(m).padStart(2,'0');};
  const nStorms=()=>L.storms.filter(s=>s.on&&s.w>0.02).length;
  const keys={'5':()=>setLocal(5),'6':()=>setLocal(10),'7':()=>setLocal(15),'8':()=>setLocal(0)};
  addEventListener('keydown',e=>{if(e.target&&e.target.tagName==='INPUT')return;if(keys[e.key])keys[e.key]();
    if(e.key==='t'||e.key==='T')speedI=(speedI+1)%SPEEDS.length;if('1234'.includes(e.key)&&e.key.length===1)setMode(['half','east','west','closed'][+e.key-1]);});
  setTimeout(()=>{const hb=document.getElementById('timebar');if(hb){hb.style.whiteSpace='pre';hb.style.textAlign='right';}},0);
  return {radius:1100,minD:0.05,adaptiveNear:true,pick,group:root,
    onView:(name,x)=>apply(x),
    hashExtra:()=>'&mode='+mode,
    buttons:{'Cut: half':()=>setMode('half'),'Cut: quarter east':()=>setMode('east'),'Cut: quarter west':()=>setMode('west'),'Closed':()=>setMode('closed'),
      'Clock speed (T)':()=>{speedI=(speedI+1)%SPEEDS.length;},'Dawn':()=>setLocal(5),'Noon':()=>setLocal(10),'Dusk':()=>setLocal(15),'Night':()=>setLocal(0),
      'Season':()=>{h+=DAY*YEAR/4;},'Storm':()=>{const E=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),TD).normalize(),d=TD.clone().addScaledVector(E,0.3).normalize();L.spawn(d,TD.clone().sub(d).normalize());},
      'Labels':()=>{showLabels=!showLabels;labels.visible=showLabels&&mode!=='closed';}},
    hudOnly:()=>{const a=api.camera.position.length()-R;return (a<0?Math.round(-a).toLocaleString('en')+' km down':a>=1?Math.round(a).toLocaleString('en')+' km up':Math.round(a*1000)+' m up')+' · spar station '+hh(local())+' of 20 · day '+(Math.floor(h/DAY)%YEAR+1)+' of 40, '+season()+(SPEEDS[speedI]!==0.25?(SPEEDS[speedI]?' · ×'+(SPEEDS[speedI]/0.25):' · paused'):'')+'\n'
      +nStorms()+' storms · '+weatherWord()+', wind '+wind()+' km/h · tide '+(tide()>=0?'+':'')+tide().toFixed(1)+' m · lift '+Math.round(R-L.liftR)+' km down';},
  };
}
