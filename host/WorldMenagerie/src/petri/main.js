// ---------- Cultures: entry point for petri.html ----------
// A wooden desk in a study with twelve petri dishes on it, and in each dish, where a culture would be, a tropical
// island at its own true scale: a high isle with its village, an atoll, a mangrove isle, a sand cay, dry islets, a
// jungle under a lid, an erupting volcano, limestone towers, a granite isle, twin isles on a sandbar, an island three
// days old, and the control. Seen from the chair the dishes are 45 to 150 mm across; zoom down into one and it is an
// island two kilometres long, with palms twenty metres tall and the window's sun on its lagoon. The desk's clutter is
// props.js, the room's furniture room.js.
//
// Its own small renderer and turntable camera, like Kyrene and the ships: the shared engine draws a town on a
// plane under a sky dome, and here there is no sky, only the study's ceiling. Nothing from Krator's kits.
import {report,LOAD,configureLoading,installErrorHandlers,stage,section} from '../core/diag.js';
import {installMenagerie} from '../core/menagerie.js';
import {createWire,installWireUI} from '../core/wire.js';
import {createRenderer,trackResize,installContextLoss,mkBtn,runHooks,runLoop,finishLoading,boot,createAdaptiveRes} from '../core/shell.js';
import {readHash} from '../core/hash.js';
import {ORBIT_RATE,FAST,BIND,trackKeys,trackPointers} from '../core/input.js';
import {islands,DISHES,DESK_Y,WATER_U} from './islands.js';
import {desk} from './desk.js';
import {room} from './room.js';
import {props} from './props.js';

installErrorHandlers();window.LOAD=LOAD;
configureLoading({
  lines:[
    'Twelve petri dishes on a desk, and in each one a tropical island where the culture would be.',
    'One of them is erupting. Another is three days old and still steaming.',
    'The control dish has nothing in it but sea. Someone has put a boat in it.',
    'One millimetre of desk is thirteen metres here: a 90 mm dish is twelve hundred metres across inside.',
    'The palms are twenty metres tall. It is the desk that is the giant.',
    'The high isle is wet on its east side and dry in its lee, where the trees thin out to savanna and thorn.',
    'The atoll is a ring of reef awash at the surface, with four motu on it and a pass through it.',
    'The lidded dish is kept wet, and it is jungle down to the beach.',
    'The light is the window\'s. Evening turns it down and puts the desk lamp on.',
  ],
  prefix:'pouring the dishes… ',labels:{config:'reading the labels',desk:'polishing the desk',islands:'growing the cultures',room:'tidying the study',ui:'pulling up a chair'}});

const ctx=window._iz={};

async function build(){
  if(!window.THREE){document.getElementById('loading').textContent='three.js did not load (vendor/three/three.min.js). Check the site mounts and reload.';return;}
  const THREE=window.THREE,HASH=readHash();
  await stage('config');
  const seed=(()=>{const s=parseInt(HASH.get('seed'),10);return Number.isFinite(s)?s:2026;})();
  const low=HASH.has('low');

  await stage('desk');
  const scene=new THREE.Scene();
  const camera=new THREE.PerspectiveCamera(50,innerWidth/innerHeight,2,140000);
  // A browser with WebGL switched off (Firefox does this when it finds only software GL, e.g. a snap without the
  // graphics card) cannot draw this page at all: say so, rather than leave a stack trace.
  const probe=document.createElement('canvas');
  if(!(probe.getContext('webgl2')||probe.getContext('webgl'))){const l=document.getElementById('loading');
    if(l)l.textContent='This browser has WebGL switched off, so the page cannot draw. In Firefox, about:support shows why under '+
      '"WebGL 1 Driver Renderer"; about:config webgl.force-enabled = true turns it on in software (slow: add #low to the address). '+
      'A browser that can reach the graphics card (Chromium with --use-angle=gl) runs it properly.';
    return;}
  const renderer=createRenderer(THREE,{pixelCap:low?1:1.5,antialias:!low,clear:0x2a241e});
  installContextLoss(renderer);
  // The window's shadows are drawn once: nothing that casts one moves (the plume and the boat cast none).
  if(!low){renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;renderer.shadowMap.autoUpdate=false;}
  const animHooks=[],api={THREE,scene,camera,renderer,seed,animHooks,low};
  let D=null;section('desk',()=>{D=desk(api);});
  ctx.desk=D;

  await stage('islands');
  let I=null;section('islands',()=>{I=islands(api);});
  ctx.islands=I;
  WATER_U.uSun.value=D.sunDir.clone();WATER_U.uSky.value=new THREE.Color(0xdfe7ea);
  window._lotList=I.lots;window._lots=I.lots.length;     // the layout fingerprint tools/probe.py records

  await stage('room');
  let P=null;section('room',()=>{room(api,D);P=props(api,D);});
  // the room as the glass and the varnish see it: one prefiltered capture from just over the desk
  section('reflections',()=>{const pm=new THREE.PMREMGenerator(renderer);scene.environment=pm.fromScene(scene,.03,20,90000).texture;pm.dispose();});
  if(renderer.shadowMap.enabled)renderer.shadowMap.needsUpdate=true;

  // ---- the camera: a turntable round a target, which can be anywhere from the chair to a beach ----
  await stage('ui');
  const V={tx:450,ty:DESK_Y,tz:-150,dist:5200,yaw:-0.15,pitch:0.9};
  const VIEWS={
    'The desk from the chair':{tx:450,ty:DESK_Y,tz:-150,dist:5200,yaw:-0.15,pitch:0.9},
    'The whole desk':{tx:300,ty:DESK_Y,tz:400,dist:12000,yaw:-0.15,pitch:0.85},
    'Straight down':{tx:350,ty:DESK_Y,tz:-150,dist:8200,yaw:0,pitch:1.52},
    'Across the desk, low':{tx:0,ty:DESK_Y+60,tz:-200,dist:5200,yaw:-0.5,pitch:0.12},
    'The high isle':{tx:-1300,ty:0,tz:-110,dist:2100,yaw:0.9,pitch:0.55},
    'The high isle\'s village':{tx:-1230,ty:8,tz:-20,dist:420,yaw:1.3,pitch:0.3},
    'The atoll':{tx:750,ty:0,tz:-900,dist:1500,yaw:0.3,pitch:0.75},
    'On the atoll\'s motu':{tx:930,ty:4,tz:-1180,dist:220,yaw:2.4,pitch:0.12},
    'The mangrove bay':{tx:930,ty:0,tz:735,dist:380,yaw:2.7,pitch:0.42},
    'The sand cay':{tx:-200,ty:0,tz:1150,dist:900,yaw:-0.6,pitch:0.6},
    'The dry isles':{tx:2250,ty:0,tz:-150,dist:1700,yaw:-0.8,pitch:0.65},
    'The lidded dish':{tx:-450,ty:60,tz:-1450,dist:1500,yaw:0.4,pitch:0.45},
    'A palm against the glass':{tx:-1350+930,ty:120,tz:-150,dist:900,yaw:-1.57,pitch:0.08},
    'The erupting volcano':{tx:4570,ty:90,tz:-1380,dist:2000,yaw:0.9,pitch:0.32},
    'The limestone towers':{tx:-4000,ty:40,tz:-900,dist:1400,yaw:0.5,pitch:0.4},
    'Between the towers':{tx:-3990,ty:25,tz:-880,dist:420,yaw:2.2,pitch:0.1},
    'The granite isle':{tx:3990,ty:10,tz:1200,dist:900,yaw:-0.5,pitch:0.45},
    'The twin isles':{tx:-3900,ty:0,tz:900,dist:1200,yaw:0.4,pitch:0.6},
    'The new island':{tx:2300,ty:20,tz:-1950,dist:700,yaw:2.7,pitch:0.3},
    'The control':{tx:-2650,ty:0,tz:-2450,dist:700,yaw:0.3,pitch:0.6},
    'The notebook':{tx:600,ty:DESK_Y,tz:4100,dist:3800,yaw:0,pitch:1.05},
    'The study':{tx:300,ty:2500,tz:-2500,dist:23000,yaw:-0.3,pitch:0.25},
  };
  {const L=I.lots.find(l=>l.kind==='lava-sea');if(L)VIEWS['Lava meeting the sea']={tx:L.x,ty:10,tz:L.z,dist:420,yaw:-0.6,pitch:0.22};}
  {const H=I.lots.filter(l=>l.kind==='house');if(H.length){const x=H.reduce((a,l)=>a+l.x,0)/H.length,z=H.reduce((a,l)=>a+l.z,0)/H.length;
    VIEWS['The high isle\'s village']={tx:x,ty:4,tz:z,dist:170,yaw:1.75,pitch:.5};}}
  {const A=DISHES.find(d=>d.key==='atoll'),m=A.isles[0];VIEWS['On the atoll\'s motu']={tx:A.x+m.x,ty:2,tz:A.z+m.z,dist:240,yaw:Math.atan2(m.x,m.z),pitch:.16};}
  const DIST=[30,30000];
  function frame(){
    const cp=Math.cos(V.pitch);
    camera.position.set(V.tx+Math.sin(V.yaw)*cp*V.dist,V.ty+Math.sin(V.pitch)*V.dist,V.tz+Math.cos(V.yaw)*cp*V.dist);
    // never under the ground or the water, never through the desk
    const g=I.groundAt(camera.position.x,camera.position.z)+Math.max(3,V.dist*.01);
    if(camera.position.y<g)camera.position.y=g;
    camera.near=Math.max(.5,Math.min(40,V.dist*.004));camera.updateProjectionMatrix();
    camera.lookAt(V.tx,V.ty,V.tz);}
  const el=renderer.domElement,keys=trackKeys();
  const pan=(dx,dz)=>{const c=Math.cos(V.yaw),s=Math.sin(V.yaw);V.tx+=dx*c+dz*s;V.tz+=-dx*s+dz*c;
    V.tx=Math.max(D.box.x0,Math.min(D.box.x1,V.tx));V.tz=Math.max(D.box.z0,Math.min(D.box.z1,V.tz));
    // the target rides the surface it is over: the desk, the water in a dish or the island in it
    const want=I.dishAt(V.tx,V.tz)?Math.max(0,I.groundAt(V.tx,V.tz)):DESK_Y;V.ty+=(want-V.ty)*.25;};
  const zoom=f=>{V.dist=Math.max(DIST[0],Math.min(DIST[1],V.dist*f));};
  trackPointers(el,{
    drag:(dx,dy,{pan:p})=>{if(p){const k=V.dist*.0014;pan(-dx*k,-dy*k);}
      else{V.yaw-=dx*ORBIT_RATE;V.pitch=Math.max(.02,Math.min(1.55,V.pitch+dy*ORBIT_RATE));}},
    pinch:(ratio,mx,my)=>{zoom(ratio);const k=V.dist*.0014;pan(-mx*k,-my*k);},
    wheel:dy=>zoom(Math.exp(dy*.0012)),
    click:(x,y)=>pickAt(x,y)});

  // ---- the card: what was clicked ----
  const card=document.getElementById('card'),ray=new THREE.Raycaster(),targets=[...D.picks,...I.grounds,...I.waters];
  function showCard(p){if(!p){card.classList.remove('on');return;}
    card.innerHTML='';const h=document.createElement('h2');h.textContent=p.name;card.appendChild(h);
    const lines=p.mm?[p.mm+' mm dish: '+Math.round(p.R*2).toLocaleString()+' m across inside at the islands\' scale.',...p.text]:p.text;
    for(const t of lines){const e=document.createElement('p');e.textContent=t;card.appendChild(e);}
    if(p.mm){const b=document.createElement('button');b.type='button';b.textContent='Look closer';b.onclick=()=>{goTo(Object.keys(VIEWS).find(k=>k.toLowerCase().includes(p.name.toLowerCase().replace(/^the /,'')))||null,p);};card.appendChild(b);}
    card.classList.add('on');}
  function pickAt(x,y){ray.setFromCamera(new THREE.Vector2(x/innerWidth*2-1,-(y/innerHeight)*2+1),camera);
    const hit=ray.intersectObjects(targets,false).find(h=>h.object.userData.pick);showCard(hit?hit.object.userData.pick:null);}

  // ---- the panels ----
  const ui=document.getElementById('ui'),viewsEl=document.getElementById('views');
  const vbtn=mkBtn('Views',ui,()=>{const o=!viewsEl.classList.contains('open');viewsEl.classList.toggle('open',o);vbtn.setAttribute('aria-expanded',String(o));});
  vbtn.setAttribute('aria-expanded','false');
  {const h=document.createElement('div');h.className='sub';h.textContent='Viewpoints';viewsEl.appendChild(h);}
  let glide=null;
  function goTo(name,dish){const v=name?VIEWS[name]:{tx:dish.x,ty:0,tz:dish.z,dist:dish.R*2.4,yaw:V.yaw,pitch:.6};if(!v)return;
    glide={from:{...V},to:v,t0:performance.now()};viewsEl.classList.remove('open');vbtn.setAttribute('aria-expanded','false');}
  for(const name of Object.keys(VIEWS))mkBtn(name,viewsEl,()=>goTo(name));
  let evening=false;
  const ebtn=mkBtn('Evening',ui,()=>{evening=!evening;ebtn.textContent=evening?'Daytime':'Evening';light();});
  ebtn.title='Turn the window\'s light down and the desk lamp on';
  function light(){const L=D.lights;
    L.sun.intensity=evening?.12:1.3;L.hemi.intensity=evening?.18:.7;L.lamp.intensity=evening?2.6:0;
    D.pane.color.set(evening?0x253050:0xffffff);if(I.glow)I.glow.intensity=evening?3.2:1.4;D.bulb.color.set(evening?0xfff0c8:0x332e28);
    WATER_U.uLight.value=evening?.42:1;
    WATER_U.uSun.value.copy(evening?new THREE.Vector3().subVectors(L.lamp.position,new THREE.Vector3(300,0,0)).normalize():D.sunDir);
    WATER_U.uSky.value.set(evening?0x3a3428:0xdfe7ea);}
  if(HASH.has('evening')){evening=true;ebtn.textContent='Daytime';light();}
  const wire=createWire({THREE,scene,animHooks});
  installWireUI({ui,mkBtn,wire,hash:location.hash.slice(1)});ctx.wire=wire;
  installMenagerie({ui,mkBtn}).catch(e=>report('menagerie',e));
  {const vn=HASH.get('view');if(vn!==null){const want=vn.toLowerCase(),names=Object.keys(VIEWS);
    const n=names.find(k=>k.toLowerCase()===want)||names.find(k=>k.toLowerCase().includes(want));if(n)Object.assign(V,VIEWS[n]);}}

  const hud=document.createElement('div');hud.id='timebar';hud.style.cssText='font:12px Georgia,serif;color:#e8c98a';
  document.getElementById('side').appendChild(hud);
  trackResize(renderer,camera);
  const RES=createAdaptiveRes(renderer,{cap:low?1:1.5,min:.5});
  finishLoading({hintMs:14000,canvas:el});
  ctx.details={dishes:DISHES.length,plants:I.counts,seed};

  runLoop((now,dt)=>{
    if(keys.size){const s=V.dist*.9*dt*(keys.has(BIND.fast)?FAST:1);
      pan(((keys.has('d')?1:0)-(keys.has('a')?1:0))*s,((keys.has('s')?1:0)-(keys.has('w')?1:0))*s);
      if(keys.has('q'))zoom(1+dt*1.5);if(keys.has('e'))zoom(1-dt*1.5*.6);}
    if(glide){const k=Math.min(1,(now-glide.t0)/1400),e=k*k*(3-2*k),a=glide.from,b=glide.to;
      let dy=b.yaw-a.yaw;dy=Math.atan2(Math.sin(dy),Math.cos(dy));
      V.tx=a.tx+(b.tx-a.tx)*e;V.ty=a.ty+(b.ty-a.ty)*e;V.tz=a.tz+(b.tz-a.tz)*e;V.yaw=a.yaw+dy*e;V.pitch=a.pitch+(b.pitch-a.pitch)*e;
      V.dist=Math.exp(Math.log(a.dist)+(Math.log(b.dist)-Math.log(a.dist))*e);if(k>=1)glide=null;}
    WATER_U.uT.value=now/1000;
    runHooks(animHooks,now);
    frame();RES.tick(now);
    const dish=I.dishAt(V.tx,V.tz),m=Math.round(V.dist);
    hud.textContent=(dish?dish.name+' · ':'the desk · ')+(m>=1000?(m/1000).toFixed(1)+' km':m+' m')+' away ('+Math.max(1,Math.round(V.dist/13.3))+' mm of desk)';
    renderer.render(scene,camera);
  });
}

boot(build);
