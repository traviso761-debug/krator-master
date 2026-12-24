// Paradise: the model, on the page the starships share (src/starship/page.js). Fan work after the television series
// Paradise (2025): a town for 25,000 people in a cavern under a Colorado mountain, under a sky that is a screen run by
// servers. Every shape and every line of text is this project's own; no character, event or set from the series is
// drawn. What is here is the town's machinery, and its days: the clock, the seasons' sun, the weather program.
//   shape.js   the plan: the cavern, the sky's height, the floor, the mountain, every hall, shaft and tunnel
//   rock.js    the mountain, the floor, the cliffs, the halls' shells, and the cut faces (half and quarter)
//   sky.js     the screen and the void over it: trusses, gantries, mains, ducts; the rain and snow through it
//   town.js    the streets, houses, shops, civic buildings, lake, creek, falls, trees, lamps, cars, fog lines, snow guns
//   plant.js   power, air, water, food, the servers and their control room, the lift, the portal
import {mkRng} from '../core/rng.js';
import {A,B,ZC,XC,TC,HALLS,RUNS,SHAFTS,shaftTop,XP,rho,screenY,mountH,floorY,LAKE,ss} from './shape.js';
import {rock} from './rock.js';
import {sky} from './sky.js';
import {town} from './town.js';
import {plant} from './plant.js';
import {extras} from './extras.js';
import {extras2} from './extras2.js';
import {props} from './props.js';
import {nukes} from './nukes.js';
import {TOWN} from './ideas-town.js';
import {WORKS} from './ideas-works.js';
import {SNOWLINE} from './rock.js';

const SEASONS=['summer','autumn','winter','spring'],DECL={summer:23.4,autumn:-2,winter:-23.4,spring:2};
const DAYTYPES={summer:[['storm',45],['clear',35],['cloudy',20]],autumn:[['clear',45],['cloudy',25],['rain',15],['fogmorning',15]],
  winter:[['snow',35],['clear',35],['cloudy',20],['fogmorning',10]],spring:[['rain',30],['cloudy',25],['clear',25],['snow',10],['fogmorning',10]]};
const MANUAL=['auto','clear','clouds','overcast','rain','storm','fog','snow'];

export function model(api){
  const {THREE,scene,camera,renderer,animHooks,C}=api;
  const K=C.paradise||{},NAMES=K.names||{},CARDS=K.cards||{};
  const card=k=>({name:NAMES[k]||k,info:CARDS[k]||''});
  const R=mkRng(K.seed==null?2025:K.seed),root=new THREE.Group();scene.add(root);
  renderer.localClippingEnabled=true;
  // ---- clipping: one list every clipped material shares; a quarter cut takes away only what is behind both planes ----
  const clip=[],MATS=[];const reg=m=>{m.clippingPlanes=clip;m.clipIntersection=true;MATS.push(m);return m;};
  const PZ=new THREE.Plane(new THREE.Vector3(0,0,-1),ZC),PXE=new THREE.Plane(new THREE.Vector3(-1,0,0),XC),PXW=new THREE.Plane(new THREE.Vector3(1,0,0),-XC);
  // ---- what the weather and the clock drive, shared by every shader ----
  const U={time:{value:0},snow:{value:0},snowFall:{value:0},rain:{value:0},wet:{value:0},wind:{value:0.2},fog:{value:0},autumn:{value:0},bare:{value:0},lit:{value:0.05},load:{value:0.4},shop:{value:0},lampT:{value:null},lampOn:{value:0}};
  // the weather on a material: snow on what faces up, the wet darkening it; and at night the street lamps' light (town.js
  // draws where it falls into U.lampT, a map over the town), on walls, trees, cars and ground near a lamp
  const weather=(m,{snow=0,wet=0})=>{m.onBeforeCompile=s=>{s.uniforms.uSnowC=U.snow;s.uniforms.uWet=U.wet;s.uniforms.uLampT=U.lampT;s.uniforms.uLampOn=U.lampOn;
      s.vertexShader='varying vec3 vWN;varying vec3 vLWP;\n'+s.vertexShader.replace('#include <project_vertex>','#include <project_vertex>\n{vec4 lw=vec4(transformed,1.0);\n#ifdef USE_INSTANCING\nlw=instanceMatrix*lw;\n#endif\nvLWP=(modelMatrix*lw).xyz;}').replace('#include <beginnormal_vertex>','#include <beginnormal_vertex>\n{vec3 wn=objectNormal;\n#ifdef USE_INSTANCING\nwn=mat3(instanceMatrix)*wn;\n#endif\nvWN=normalize(mat3(modelMatrix)*wn);}');
      s.fragmentShader='varying vec3 vWN;varying vec3 vLWP;uniform float uSnowC,uWet,uLampOn;uniform sampler2D uLampT;\n'+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
        if(uLampOn>0.01){vec2 luv=vec2((vLWP.x+1300.0)/2600.0,(vLWP.z+900.0)/1800.0);float lg=step(0.0,luv.x)*step(luv.x,1.0)*step(0.0,luv.y)*step(luv.y,1.0)*smoothstep(-8.0,-3.0,vLWP.y)*(1.0-smoothstep(16.0,30.0,vLWP.y));
          totalEmissiveRadiance+=diffuseColor.rgb*vec3(1.0,0.74,0.46)*texture2D(uLampT,luv).r*uLampOn*1.7*lg;}
        float upw=smoothstep(0.45,0.8,normalize(vWN).y);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.93,0.95,0.98),uSnowC*${snow.toFixed(2)}*upw);
        diffuseColor.rgb*=1.0-0.28*${wet.toFixed(2)}*uWet*(1.0-uSnowC);`);};
    m.customProgramCacheKey=()=>'paradise-w-'+snow+'-'+wet;return m;};
  const pick=[],P={THREE,root,reg,U,weather,card,pick,R};

  const RK=rock(P),SK=sky(P),TW=town(P);P.TW=TW;const PL=plant(P),PP=PL.portalPools(TW.poolTex),EX=extras(P,TW),EX2=extras2(P,TW),PR=props(P,TW,[...TOWN,...WORKS]);PL.hangarPools(TW.poolTex);

  // ---- light: the screen's sun, the sky's light all round, the moon; the page's own lights kept low ----
  const NK=nukes(P,{scene,camera,forest:()=>EX.forestMesh&&{mesh:EX.forestMesh,T:EX.forestT}});
  const sun=new THREE.DirectionalLight(0xfff2e0,1.2);scene.add(sun);scene.add(sun.target);
  const hemi=new THREE.HemisphereLight(0x9ab8e0,0x5a5040,0.5);scene.add(hemi);
  const moon=new THREE.DirectionalLight(0x8aa0c8,0.08);scene.add(moon);
  scene.fog=new THREE.FogExp2(0x9aa8b8,0.00003);

  // ---- labels on the cut ----
  const labels=new THREE.Group();scene.add(labels);let showLabels=true;
  const label=(text,x,y,z,side)=>{const c=document.createElement('canvas'),g=c.getContext('2d');c.width=512;c.height=64;g.font='30px Georgia,serif';const w=Math.min(500,g.measureText(text).width+24);
    g.fillStyle='rgba(10,12,16,0.72)';g.fillRect(0,8,w,48);g.fillStyle='#e8dcc0';g.fillText(text,12,42);const t=new THREE.CanvasTexture(c);
    const s=new THREE.Sprite(new THREE.SpriteMaterial({map:t,depthTest:false,transparent:true,sizeAttenuation:false}));s.center.set(0.02,0.5);s.scale.set(0.2,0.025,1);s.position.set(x,y,z);s.renderOrder=9;s.userData.side=side;s.userData.noWire=true;labels.add(s);};
  for(const [k,x0,x1,,y1] of HALLS)label(NAMES[k]||k,(x0+x1)/2-30,y1+12,ZC,(x0+x1)/2<XC?-1:1);
  label(NAMES.corridor||'corridor',-700,-2,ZC,0);label(NAMES.tunnel||'tunnel',-3000,130,ZC,-1);
  for(const s of SHAFTS.slice(0,3))label(NAMES[s[0]]||s[0],s[1]+12,(s[3]+shaftTop(s))/2,ZC,1);
  label(NAMES.sky||'sky',-250,305,ZC-60,0);label(NAMES.voidspace||'void',300,300,ZC-200,0);label(NAMES.town||'town',-200,40,ZC-150,0);

  // ---- the modes ----
  let mode='half';
  function setMode(m){mode=['half','east','west','closed'].includes(m)?m:'half';clip.length=0;
    if(mode!=='closed')clip.push(PZ);if(mode==='east')clip.push(PXE);if(mode==='west')clip.push(PXW);
    RK.faceZ.visible=mode!=='closed';RK.faceX.visible=mode==='east'||mode==='west';
    RK.faceZ.material.clippingPlanes=mode==='east'?[new THREE.Plane(new THREE.Vector3(1,0,0),-XC)]:mode==='west'?[new THREE.Plane(new THREE.Vector3(-1,0,0),XC)]:[];
    RK.faceX.material.clippingPlanes=[new THREE.Plane(new THREE.Vector3(0,0,1),-ZC)];
    for(const m of MATS)m.needsUpdate=true;RK.faceZ.material.needsUpdate=RK.faceX.material.needsUpdate=true;
    for(const l of labels.children)l.visible=showLabels&&mode!=='closed'&&!(mode==='east'&&l.userData.side<0)&&!(mode==='west'&&l.userData.side>0);}

  // ---- the clock, the season, the program ----
  const H0=new URLSearchParams(location.hash.slice(1));
  let hour=H0.has('hour')?+H0.get('hour'):10.5,day=1,moon0=H0.has('moon')?+H0.get('moon'):0.36,season=SEASONS.includes(H0.get('season'))?H0.get('season'):'summer',manual=MANUAL.includes(H0.get('weather'))?H0.get('weather'):'auto';
  const SPEEDS=[1,6,30,0];let speedI=0;const RATE=1/12;    // a game hour every twelve seconds at ×1
  const dayType=(d,s)=>{const r=mkRng(d*7919+SEASONS.indexOf(s)*131+(K.seed||2025))(),L=DAYTYPES[s];let a=0,t=L.reduce((q,x)=>q+x[1],0)*r;for(const [k,w] of L){a+=w;if(t<a)return k;}return L[0][0];};
  const bump=(h,a,b,e=0.8)=>ss(a-e,a+e,h)*(1-ss(b-e,b+e,h));
  // what the program asks for at an hour: cloud cover, overcast, storm dark, rain, fog, snow, wind
  function target(kind,h){const o={cloud:0.15,strat:0,dark:0,rain:0,fog:0,snow:0,wind:0.15};
    if(kind==='clear'||kind==='auto-clear'){o.cloud=0.1+0.15*bump(h,12,17,2);}
    else if(kind==='clouds'){o.cloud=0.6;o.wind=0.3;}
    else if(kind==='cloudy'){o.cloud=0.55+0.2*bump(h,10,16,2);o.strat=0.25;o.wind=0.3;}
    else if(kind==='overcast'){o.cloud=0.9;o.strat=0.8;o.wind=0.25;}
    else if(kind==='storm'){const b=bump(h,11,18.5,1.5),s=bump(h,14.3,16.4,0.5);o.cloud=0.15+0.7*b;o.strat=0.6*s;o.dark=s;o.rain=s;o.wind=0.2+0.7*s+0.2*b;}
    else if(kind==='storm-now'){o.cloud=0.9;o.strat=0.6;o.dark=1;o.rain=1;o.wind=0.9;}
    else if(kind==='rain'){const s=bump(h,9,15.5,1);o.cloud=0.6+0.35*s;o.strat=0.4+0.5*s;o.rain=0.55*s;o.wind=0.3;}
    else if(kind==='rain-now'){o.cloud=0.95;o.strat=0.9;o.rain=0.6;o.wind=0.3;}
    else if(kind==='fogmorning'){const f=1-ss(8.5,10.5,h);o.fog=f*(h>4?1:0.4);o.strat=0.5*f;o.cloud=0.3;o.wind=0.05;}
    else if(kind==='fog'){o.fog=1;o.strat=0.6;o.cloud=0.4;o.wind=0.05;}
    else if(kind==='snow'){const s=bump(h,8,14,1);o.cloud=0.7+0.25*s;o.strat=0.5+0.4*s;o.snow=s;o.wind=0.25;}
    else if(kind==='snow-now'){o.cloud=0.95;o.strat=0.9;o.snow=1;o.wind=0.3;}
    return o;}
  const kindNow=()=>manual==='auto'?dayType(day,season):manual==='storm'?'storm-now':manual==='rain'?'rain-now':manual==='snow'?'snow-now':manual;
  const W={cloud:0.2,strat:0,dark:0,rain:0,fog:0,snow:0,wind:0.15};let flash=0;
  const snap=()=>Object.assign(W,target(kindNow(),hour));snap();
  const setWeather=w=>{manual=MANUAL.includes(w)?w:'auto';};
  let riseSet=null;
  const setSeason=s=>{season=SEASONS.includes(s)?s:season;SNOWLINE.value={summer:1500,autumn:1080,winter:430,spring:820}[season];
    RK.MAT.floor.color.setRGB(...{summer:[1,1,1],autumn:[1.08,0.96,0.72],winter:[0.92,0.9,0.84],spring:[0.94,1.08,0.9]}[season]);riseSet=null;U.autumn.value=season==='autumn'?1:0;U.bare.value=season==='winter'?1:season==='spring'?0.35:0;U.snow.value=season==='winter'?0.75:0;};
  setSeason(season);

  // where the sun is in a Colorado sky (39° north) at an hour of a day in a season; the operators draw the real one
  const sunDir=(h,s,out)=>{const d=(typeof s==='number'?s:DECL[s])*Math.PI/180,phi=39*Math.PI/180,Hh=(h-12.9)*15*Math.PI/180;
    const e=-Math.cos(d)*Math.sin(Hh),n=Math.cos(phi)*Math.sin(d)-Math.sin(phi)*Math.cos(d)*Math.cos(Hh),u=Math.sin(phi)*Math.sin(d)+Math.cos(phi)*Math.cos(d)*Math.cos(Hh);return out.set(e,u,-n).normalize();};
  const mv=new THREE.Vector3(),moonPhase=()=>(((moon0+(day-1+hour/24)/29.53)%1)+1)%1;
  const PHN=['new moon','waxing crescent','first quarter','waxing gibbous','full moon','waning gibbous','last quarter','waning crescent'];
  const sd=new THREE.Vector3(),md=new THREE.Vector3(),col=new THREE.Color(),col2=new THREE.Color();

  let dayF=1;const power=()=>380*(0.015+0.985*dayF)*(1-0.45*W.strat)+20;
  // ---- the control room's wall: the dome as the servers see it, and the day's program ----
  const wall=document.createElement('canvas');wall.width=1024;wall.height=64;const wg=wall.getContext('2d'),wt=new THREE.CanvasTexture(wall);
  {const h=HALLS.find(q=>q[0]==='control'),m=new THREE.Mesh(new THREE.PlaneGeometry(196,8.6),reg(new THREE.MeshBasicMaterial({map:wt,side:THREE.DoubleSide})));m.position.set(0,(h[3]+h[4])/2+0.6,ZC-63.2);m.userData.info=card('wall');pick.push(m);root.add(m);}
  const KCOL={clear:'#3a78c8',clouds:'#8a98a8',cloudy:'#8a98a8',overcast:'#6a7480',rain:'#2a4a8a',storm:'#5a3a8a',fog:'#d8dce0',snow:'#bfe4ff'};
  function drawWall(){const g=wg;g.fillStyle='#05070a';g.fillRect(0,0,1024,64);
    g.fillStyle='#'+col.getHexString();g.beginPath();g.ellipse(60,32,52,28,0,0,Math.PI*2);g.fill();
    const sx=60+sd.x*48,sy=32+sd.z*26;if(sd.y>-0.05){g.fillStyle='#fff2c0';g.beginPath();g.arc(sx,sy,4,0,7);g.fill();}
    g.globalAlpha=Math.min(1,W.cloud+W.strat*0.5);g.fillStyle='#d8dce2';for(let i=0;i<14;i++){const a=i*2.4+hour*0.3;g.beginPath();g.arc(60+Math.cos(a)*30*((i%5)/5),32+Math.sin(a)*16*((i%3)/3),6,0,7);g.fill();}g.globalAlpha=1;
    const x0=140,x1=1010,kd=kindNow();for(let i=0;i<96;i++){const hh=i/4,t=target(kd,hh);const k=t.snow>0.3?'snow':t.rain>0.3?(t.dark>0.3?'storm':'rain'):t.fog>0.3?'fog':t.strat>0.5?'overcast':t.cloud>0.45?'clouds':'clear';
      g.fillStyle=KCOL[k];g.fillRect(x0+(x1-x0)*i/96,30,(x1-x0)/96-1,18);}
    g.fillStyle='#ffcc40';g.fillRect(x0+(x1-x0)*hour/24-1,24,3,30);
    g.fillStyle='#9fc4e0';g.font='13px monospace';g.fillText('SKY PROGRAM  '+season.toUpperCase()+'  DAY '+day+'  '+(manual==='auto'?kd.toUpperCase():'MANUAL: '+manual.toUpperCase())+'   LOAD '+Math.round(power())+' MW   AIR '+Math.round((0.4+0.4*W.wind+0.2*dayF)*100)+'%   RES '+Math.round(100*Math.max(0,Math.min(1,0.78-0.18*U.wet.value-0.1*W.rain)))+'%',x0,18);
    for(let hh=0;hh<=24;hh+=6)g.fillText(String(hh).padStart(2,'0'),x0+(x1-x0)*hh/24-6,62);wt.needsUpdate=true;}
  sunDir(hour,season,sd);drawWall();

  // ---- the clock runs ----
  let last=0,t=0,wallT=0,lastFlash=0;
  animHooks.push(now=>{const dt=Math.min(0.1,(now-(last||now))/1000);last=now;t+=dt;U.time.value=t;
    const gh=dt*RATE*SPEEDS[speedI];hour+=gh;if(hour>=24){hour-=24;day++;}
    // ease the weather toward the program, an hour or so to change
    const T=target(kindNow(),hour),k=Math.min(1,gh*1.6+dt*0.02);for(const q in W)W[q]+=(T[q]-W[q])*k;
    U.rain.value=W.rain;U.snowFall.value=W.snow;U.fog.value=W.fog;U.wind.value=W.wind;
    U.wet.value=Math.max(0,Math.min(1,U.wet.value+(W.rain*1.2-0.12)*gh));
    if(season!=='winter')U.snow.value=Math.max(season==='spring'?0:0,Math.min(1,U.snow.value+(W.snow*0.8-0.06)*gh));else U.snow.value=Math.min(1,Math.max(0.55,U.snow.value+W.snow*0.8*gh));
    // lightning in a storm: a flash, and the flicker after it
    if(W.dark>0.5&&W.rain>0.4&&t-lastFlash>2&&R()<dt*0.35){flash=1;lastFlash=t;const a=R()*6.283;SK.S.uBolt.value.set(Math.cos(a),R()*10,Math.sin(a));}
    flash*=Math.exp(-dt*7);const fl=flash*(t-lastFlash<0.25?(Math.sin((t-lastFlash)*90)>0?1:0.3):1);
    sunDir(hour,season,sd);
    // the moon: a 29.53-day month, so it rises about fifty minutes later each night; it stands as far east of the sun as
    // its phase (an hour of right ascension per 1/24 of the month), its declination swinging with the month; and it is
    // lit from where the sun is, so the shader shades its disc from that and the crescent's horns point the right way
    const ph=moonPhase(),el=ph*Math.PI*2;sunDir(((hour-ph*24)%24+24)%24,DECL[season]*Math.cos(el)-5*Math.sin(el),md);
    {const tv=mv.copy(sd).addScaledVector(md,-sd.dot(md));if(tv.lengthSq()<1e-6)tv.set(0,1,0);tv.normalize();
      SK.S.uMoonSun.value.copy(md).multiplyScalar(Math.cos(Math.min(el,Math.PI*2-el))).addScaledVector(tv,Math.sin(Math.min(el,Math.PI*2-el)));}
    const mlit=(1-Math.cos(el))/2;SK.S.uMoonK.value=0.25+0.75*mlit;
    dayF=ss(-0.1,0.14,sd.y);const twi=ss(-0.2,0.0,sd.y)*(1-ss(0.06,0.3,sd.y));
    const S=SK.S;S.uSun.value.copy(sd);S.uMoon.value.copy(md);S.uDay.value=dayF*(1-0.4*W.strat);S.uTwi.value=twi*(1-0.6*W.strat);S.uCloud.value=W.cloud;S.uStrat.value=W.strat;
    S.uDark.value=W.dark;S.uFog.value=W.fog;S.uFlash.value=fl;S.uStars.value=(1-ss(-0.12,0.02,sd.y))*(1-0.8*W.strat);S.uDrift.value.x+=dt*(0.002+0.03*W.wind)*SPEEDS[speedI]*0.5+dt*0.004;S.uDrift.value.y+=dt*0.0013;
    // the town's light: the sun the screen draws (the brightest tiles), the sky all round, the moon
    const cov=Math.max(W.cloud*0.7,W.strat);sun.position.copy(sd).multiplyScalar(3000).add(new THREE.Vector3(TC.x,0,TC.z));sun.target.position.set(TC.x,0,TC.z);
    sun.intensity=Math.max(0,dayF*(1-0.8*cov)*1.15)+fl*1.6;sun.color.setRGB(1,0.78+0.2*ss(0.05,0.35,sd.y),0.6+0.35*ss(0.05,0.35,sd.y));
    col.setRGB(0.09,0.11,0.19).lerp(col2.setRGB(0.42,0.58,0.82),dayF);col.lerp(col2.setRGB(0.55,0.58,0.62),W.strat*0.6);
    hemi.color.copy(col);hemi.groundColor.setRGB(0.25,0.22,0.18).multiplyScalar(0.2+0.8*dayF);hemi.intensity=0.22+0.6*dayF*(1-0.3*W.dark)+fl*0.8;
    moon.position.copy(md).multiplyScalar(3000);moon.intensity=md.y>0?0.16*mlit*(1-dayF)*(1-0.8*cov):0;
    const night=1-ss(0.05,0.4,dayF);U.lit.value=0.04+night*(0.25+0.35*ss(17,20,hour<5?hour+24:hour)*(1-ss(23.5,26,hour<5?hour+24:hour)));
    TW.tickLamps(night);if(PP)PP.opacity=0.9*night;{const hh=hour;U.shop.value=(0.12+0.88*night)*ss(6.5,7.5,hh)*(1-ss(21,22,hh));}TW.tickCars(dt,night);TW.fallsTex.offset.y-=dt*1.6;
    PL.screenMat.color.copy(col).multiplyScalar(1.6).addScalar(0.05);
    U.load.value=0.3+0.5*W.cloud+0.4*W.rain;
    // the fog: thick inside when the program calls for it, a little haze outside
    const cp=camera.position,inside=rho(cp.x,cp.z)<1&&cp.y<screenY(Math.min(1,rho(cp.x,cp.z)))&&cp.y>-1;
    scene.fog.density=inside?0.00008+0.0032*W.fog+0.0006*W.rain+0.0004*W.snow:0.000025;scene.fog.color.copy(col).lerp(col2.setRGB(0.6,0.62,0.64),0.5*W.fog).multiplyScalar(inside?1:0.7);
    NK.tick(dt,{sd,day:dayF,night,sun,hemi,fog:scene.fog,inside,screen:PL.screenMat});
    scene.background=scene.fog.color;
    SK.follow(cp);SK.tickG(t);SK.S.uCam.value.copy(cp);
    const st={hour,night,day:dayF,season,rain:W.rain,snow:W.snow,wind:W.wind,cloud:W.cloud,dow:day%7,speed:SPEEDS[speedI],air:0.4+0.4*W.wind+0.2*dayF,reservoir:Math.max(0,Math.min(1,0.78-0.18*U.wet.value-0.1*W.rain))};
    {EX.tick(t,dt,st);EX2.tick(t,dt,st);if(PR.root.visible)PR.tick(t,dt,st);EX2.ceiling(t,screenY,st);PL.drones(t,screenY,rho);
      const win=season==='winter'?1:0;SK.S.uAur.value=win&&day%3===0?(1-ss(0.05,0.15,sd.y+0.1))*(1-ss(0.3,0.6,W.cloud))*(1-W.strat):0;
      SK.S.uDog.value=(win+0.3*(season==='autumn'))*(1-ss(0.5,0.8,W.cloud))*(1-W.strat)*ss(0.02,0.1,sd.y)*(1-ss(0.4,0.6,sd.y));
      SK.S.uStars.value*=1.3-0.5*Math.min(1,SK.S.uMoonK.value);
      SK.S.uComet.value=season==='spring'&&day%5<3?1:0;SK.S.uMet.value=season==='summer'&&day%10===0?1:0;
      SK.S.uMHalo.value=win*ss(0.15,0.35,W.cloud)*(1-ss(0.6,0.8,W.cloud))*night;SK.S.uPillar.value=win*ss(-0.02,0.01,sd.y)*(1-ss(0.06,0.12,sd.y))*(1-W.strat);
      SK.S.uBow.value=ss(0.12,0.35,U.wet.value)*(1-ss(0.03,0.15,W.rain))*ss(0.02,0.1,sd.y)*(1-ss(0.45,0.65,sd.y))*(1-W.strat)*(1-0.6*W.cloud);
      SK.S.uTest.value=ss(3,3.03,hour)*(1-ss(3.17,3.2,hour));}
    PL.tick(t,dt,st);
    if(t-wallT>0.5){wallT=t;drawWall();syncBar();}});

  // ---- the views ----
  const v=(az,el,d,tx,ty,tz,x={})=>Object.assign({az,el,d,tx,ty,tz},x);const H=k=>{const h=HALLS.find(q=>q[0]==='servers'&&k==='servers')||HALLS.find(q=>q[0]===k);return {x:(h[1]+h[2])/2,y:h[3]};};
  const sp=(x,z)=>screenY(rho(x,z));
  const VIEWS={
    'Paradise in section':v(1.38,0.1,5200,0,120,ZC,{mode:'half'}),
    'A quarter cut away, east':v(0.85,0.26,6200,250,120,ZC,{mode:'east'}),
    'A quarter cut away, west':v(2.29,0.26,6200,-250,120,ZC,{mode:'west'}),
    'The mountain, closed':v(1.25,0.09,8200,0,650,0,{mode:'closed'}),
    'The ridge, from the west':v(Math.PI-0.1,0.09,9400,0,450,-500,{mode:'closed',hour:15,weather:'clear'}),
    'The town under its sky':v(1.0,0.2,820,TC.x,15,TC.z,{mode:'closed',hour:10.5,weather:'auto'}),
    'Main Street, late afternoon':v(0.25,0.06,130,TC.x,6,TC.z,{mode:'closed',hour:17.2}),
    'Main Street at night':v(0.3,0.12,110,TC.x+60,5,TC.z,{mode:'closed',hour:21.5,weather:'clear'}),
    'A street of houses':v(2.2,0.16,60,-540,4,-280,{mode:'closed',hour:16,weather:'clear'}),
    'The moon':(()=>{const h=23.2,ph=((moon0+(h/24)/29.53)%1),e=ph*Math.PI*2,m=sunDir(((h-ph*24)%24+24)%24,DECL[season]*Math.cos(e)-5*Math.sin(e),new THREE.Vector3()),d=30;
      return v(Math.atan2(-m.z,-m.x),Math.asin(-m.y),d,TC.x+m.x*d,20+m.y*d,TC.z+m.z*d,{mode:'closed',hour:h,weather:'clear'});})(),
    'Dawn over the lake':v(2.6,0.05,420,LAKE.x,3,LAKE.z,{mode:'closed',hour:6.05,weather:'clear'}),
    'Dusk: the horizon is a picture':v(0.35,0.08,1000,TC.x,25,TC.z,{mode:'closed',hour:19.9,season:'summer',weather:'clear'}),
    'Night: the stars are pixels':v(1.1,-0.42,260,TC.x,130,TC.z,{mode:'closed',hour:23.2,weather:'clear'}),
    'An afternoon thunderstorm':v(1.4,0.1,900,0,15,-320,{mode:'closed',hour:15.2,weather:'storm'}),
    'Fog in the trees':v(0.75,0.05,170,-930,18,-300,{mode:'closed',hour:6.8,weather:'fog'}),
    'Snow on the town':v(1.25,0.13,280,TC.x,8,TC.z,{mode:'closed',hour:10.5,weather:'snow',season:'winter'}),
    'Autumn: the aspens turn':v(1.0,0.15,420,-720,15,-380,{mode:'closed',hour:15,season:'autumn',weather:'clear'}),
    'The screen up close':v(0.6,-0.75,5,TC.x,sp(TC.x,TC.z)-0.3,TC.z,{mode:'closed',hour:13,weather:'clouds'}),
    'Above the sky: the void':v(0.35,0.06,70,220,sp(220,0)+6,0,{mode:'closed'}),
    'The rain comes through the screen':v(1.3,-0.35,90,TC.x,sp(TC.x,TC.z)-60,TC.z,{mode:'closed',hour:12,weather:'rain'}),
    "The sky's servers":v(1.15,0.16,95,-60,H('servers').y+6,ZC-30,{mode:'half'}),
    'The control room':v(1.35,0.12,70,-20,-34,ZC-40,{mode:'half'}),
    'The reactors':v(1.25,0.3,210,-1560,H('reactor').y+14,ZC-20,{mode:'half'}),
    'The turbine hall':v(1.2,0.22,150,-2010,H('turbine').y+12,ZC-30,{mode:'half'}),
    'Transformers, batteries and diesels':v(1.3,0.25,170,-2470,H('power').y+6,ZC-30,{mode:'half'}),
    'The air plant':v(1.2,0.14,190,1560,H('air').y+14,ZC-30,{mode:'east'}),
    'Air shafts and blast valves':v(1.5,0.04,1300,1650,420,ZC,{mode:'east'}),
    'Water and wastewater':v(1.25,0.25,240,1720,H('water').y+6,ZC-30,{mode:'east'}),
    'The reservoir':v(1.5,0.12,720,H('reservoir').x,H('reservoir').y+30,ZC-30,{mode:'east'}),
    'The wells':v(1.5,0.03,520,2580,-210,ZC,{mode:'east'}),
    'The farms':v(1.2,0.18,110,-620,H('farm').y+5,ZC-30,{mode:'half'}),
    'The deep levels':v(1.5,0.06,1150,-190,H('quantum').y+30,ZC-30,{mode:'half'}),
    'The quantum computer':v(1.3,0.06,72,-40,H('quantum').y+9,ZC-30,{mode:'half'}),
    'Inside the cage: an open refrigerator':v(1.05,0.12,22,-35,H('quantum').y+8,ZC-34,{mode:'half'}),
    'The helium plant':v(1.15,0.06,80,-540,H('cryo').y+8,ZC-30,{mode:'half'}),
    'The chilled-water plant':v(1.3,0.06,75,470,H('cooling').y+5,ZC-30,{mode:'half'}),
    'The archive':v(1.15,0.08,55,-1090,H('archive').y+4,ZC-30,{mode:'half'}),
    'Everything under the town':v(1.52,0.02,2300,-100,-120,ZC-30,{mode:'half'}),
    'The oxygen and nitrogen halls':v(1.3,0.1,190,2075,H('oxygen').y+14,ZC-30,{mode:'half'}),
    'The blending room: the town\'s air':v(1.35,0.12,40,2244,H('nitrogen').y+3,ZC-24,{mode:'half'}),
    'The undercroft: the columns under the town':v(1.25,0.06,150,700,H('undercroft').y+20,ZC-30,{mode:'half'}),
    'Recycling and the digesters':v(1.2,0.1,130,-2010,H('recycle').y+8,ZC-30,{mode:'half'}),
    'The refuge':v(1.25,0.1,110,2260,H('refuge').y+6,ZC-30,{mode:'half'}),
    'The subway: a station':v(1.35,0.05,45,-290,-174,ZC-6,{mode:'half'}),
    'The utility gallery':v(1.4,0.05,40,-800,-97,ZC-4,{mode:'half'}),
    'The mine level':v(1.5,0.04,1400,-200,-235,ZC-30,{mode:'half'}),
    'The mill':v(1.2,0.08,120,-680,H('mill').y+8,ZC-30,{mode:'half'}),
    'The works: an industrial floor':v(1.2,0.08,130,-230,H('works').y+10,ZC-30,{mode:'half'}),
    'A stope':v(1.3,0.08,90,1975,H('stope1').y+14,ZC-30,{mode:'half'}),
    'A haulage drift':v(1.4,0.06,40,800,-230,ZC-2,{mode:'half'}),
    'The farm racks, up close':v(1.0,0.12,26,-700,H('farm').y+4,ZC-14,{mode:'half'}),
    'Grain under the lamps':v(1.3,0.35,90,-492,H('farm').y+3,ZC-34,{mode:'half'}),
    'The water works':v(1.15,0.42,120,1500,H('water').y+3,ZC-34,{mode:'half'}),
    'Wastewater: basins, clarifiers, digesters':v(1.2,0.42,150,1880,H('water').y+4,ZC-34,{mode:'half'}),
    'Catwalks over the pools':v(1.35,0.45,95,-1665,H('reactor').y+22,ZC-34,{mode:'half'}),
    'Stores and the seed vault':v(1.75,0.18,160,760,H('stores').y+6,ZC-30,{mode:'half'}),
    'The pipe corridor':v(1.25,0.04,55,0,RUNS[0][3]+3,ZC-3,{mode:'half'}),
    'The road tunnel and its blast doors':v(1.15,0.06,70,-1330,24,ZC-1,{mode:'half'}),
    'The hangar doors':v(Math.PI-0.08,0.1,260,XP-20,222,ZC-25,{mode:'closed',hour:12,weather:'clear'}),
    'Inside the hangar':v(Math.PI-0.5,0.2,95,XP+70,206,ZC-36,{mode:'closed',hour:12}),
    'The hangar, cut open':v(Math.PI/2+0.25,0.12,260,XP+135,215,ZC-35,{mode:'half',hour:12}),
    'The airfield':v(Math.PI-0.35,0.22,1500,XP-900,200,ZC-25,{mode:'closed',hour:16,weather:'clear'}),
    'The hangar at night':v(Math.PI-0.3,0.25,280,XP-60,206,ZC-25,{mode:'closed',hour:22}),
    'The lift shaft':v(1.5,0.0,1250,2346,330,ZC,{mode:'east'}),
    'The falls':v(2.73,0.22,95,TW.fallsAt.x,TW.fallsAt.y-9,TW.fallsAt.z,{mode:'closed',hour:11,weather:'clear'}),
    'The farms outside the ring road':v(-0.9,0.42,320,-680,0,520,{mode:'closed',hour:10.5,season:'summer',weather:'clear'}),
    'Aspen Park and its pond':v(1.3,0.6,170,-440,0,-335,{mode:'closed',hour:16,season:'summer',weather:'clear'}),
    'The suburbs: crescents and cul-de-sacs':v(-1.2,0.5,300,560,0,-420,{mode:'closed',hour:9,weather:'clear'}),
    'East Park':v(1.57,1.25,170,280,0,-225,{mode:'closed',hour:12.5,weather:'clear'}),
    'The strike':v(-1.15,0.2,21000,0,900,ZC,{mode:'half',hour:11,weather:'clear',nuke:0}),
    'The mushroom clouds':v(-1.15,0.16,21000,0,1800,ZC,{mode:'half',hour:11,weather:'clear',nuke:95}),
    'A burst over the airfield':v(-0.6,0.16,7500,-6900,1100,140,{mode:'half',hour:11,weather:'clear',nuke:9}),
    'The shock fronts':v(-1.15,0.3,21000,0,600,ZC,{mode:'half',hour:11,weather:'clear',nuke:22}),
    'The forest laid flat':v(Math.PI+0.5,0.2,2600,-3600,400,-1200,{mode:'half',hour:15,weather:'clear',nuke:240}),
    'After the strike: the valleys burning':v(-1.15,0.3,22000,0,600,ZC,{mode:'half',hour:22.5,weather:'clear',nuke:900}),
    'The fire climbs the mountain':v(-0.7,0.22,9000,-2000,900,ZC,{mode:'closed',hour:21.5,weather:'clear',nuke:420}),
    'An hour after: ash on the mountain':v(-1.0,0.25,12000,0,700,ZC,{mode:'closed',hour:14,weather:'clear',nuke:3600}),
    'Rush hour on Main Street':v(0.5,0.1,150,TC.x-60,4,TC.z,{mode:'closed',hour:8.1,weather:'clear'}),
    'A snow day':v(0.9,0.18,240,-420,4,-180,{mode:'closed',hour:10,season:'winter',weather:'snow'}),
    'Autumn aspens':v(2.4,0.12,300,-700,20,350,{mode:'closed',hour:15.5,season:'autumn',weather:'clear'}),
    'A sortie from the hangar':v(-2.5,0.15,160,XP-450,203,ZC-25,{mode:'closed',hour:13,weather:'clear',sortie:0.305}),
    'Saturday market in the park':v(1.1,0.25,120,-200,4,-20,{mode:'closed',hour:9.5,day:6,season:'summer',weather:'clear'}),
    'Fireworks over the lake':v(2.5,0.05,420,LAKE.x,90,LAKE.z,{mode:'closed',hour:22.05,season:'summer',weather:'clear'}),
    'The lake frozen, skaters':v(2.3,0.2,260,LAKE.x,2,LAKE.z,{mode:'closed',hour:13,season:'winter',weather:'clear'}),
    'Aurora on a winter night':v(1.57,0.25,40,-200,30,200,{mode:'closed',hour:23,day:3,season:'winter',weather:'clear'}),
    'Sundogs on a cold morning':(()=>{const m=sunDir(10.2,'winter',new THREE.Vector3()),d=30;return v(Math.atan2(-m.z,-m.x),Math.asin(-m.y)+0.12,d,TC.x+m.x*d,24+m.y*d,TC.z+m.z*d,{mode:'closed',hour:10.2,season:'winter',weather:'clear'});})(),
    'The film in the park':v(1.4,0.12,90,-220,6,50,{mode:'closed',hour:21.6,season:'summer',weather:'clear'}),
    'Main Street: awnings and cafés':v(0.45,0.12,70,-300,3,-60,{mode:'closed',hour:12.5,season:'summer',weather:'clear'}),
    'The airfield at night: runway lights':v(Math.PI-0.3,0.12,900,XP-1500,215,ZC-25,{mode:'closed',hour:23,weather:'clear'}),
    'The forest on the slopes':v(Math.PI+0.5,0.16,5200,-2500,500,-2500,{mode:'closed',hour:16,weather:'clear'}),
    'A rainbow after the rain':v(Math.PI,0.03,40,-200,14,5,{mode:'closed',hour:17.6,weather:'clear',wet:0.6}),
    'Three in the morning: calibration':v(1.0,-0.3,300,TC.x,120,TC.z,{mode:'closed',hour:3.05,weather:'clear'}),
    'Winter on the plaza: the tree':v(0.3,0.12,70,-175,6,-79,{mode:'closed',hour:18.5,season:'winter',weather:'clear'}),
    'Winter nights: lights on the houses':v(2.2,0.2,90,-540,4,-280,{mode:'closed',hour:21,season:'winter',weather:'clear'}),
  };
  C.views=VIEWS;
  const apply=x=>{setTimeout(()=>syncBar(),0);if(x.mode)setMode(x.mode);if(x.nuke!=null)NK.launch(x.nuke);if(x.day!=null){day=x.day;riseSet=null;}if(x.sortie!=null&&PL.sortie)PL.sortie(x.sortie);if(x.wet!=null)U.wet.value=x.wet;if(x.season)setSeason(x.season);if(x.weather)setWeather(x.weather);if(x.hour!=null)hour=x.hour;if(x.hour!=null||x.weather||x.season)snap();};
  setMode(H0.get('mode')||'half');
  {const vn=(H0.get('view')||'').toLowerCase();for(const [n,x] of Object.entries(VIEWS))if(n.toLowerCase()===vn)apply(x);
    if(H0.has('hour'))hour=+H0.get('hour');if(H0.has('mode'))setMode(H0.get('mode'));if(H0.has('nuke'))NK.launch(+H0.get('nuke')||0);snap();}
  addEventListener('keydown',e=>{if(e.target&&e.target.tagName==='INPUT')return;if(e.key==='t'||e.key==='T')speedI=(speedI+1)%SPEEDS.length;
    const k={'1':()=>setMode('half'),'2':()=>setMode('east'),'3':()=>setMode('west'),'4':()=>setMode('closed'),'5':()=>{hour=6;},'6':()=>{hour=12.9;},'7':()=>{hour=19.5;},'8':()=>{hour=23;},
      'v':()=>{const [,x]=TOUR[tourI%TOUR.length];apply(x);api.view(x);tourI++;},'V':()=>{tourI=(tourI+TOUR.length-2)%TOUR.length;const [,x]=TOUR[tourI%TOUR.length];apply(x);api.view(x);tourI++;},
      'p':()=>{PR.root.visible=!PR.root.visible;},'P':()=>{PR.root.visible=!PR.root.visible;},
      'm':()=>{moon0=(moon0+0.125)%1;},'M':()=>{moon0=(moon0+0.125)%1;}}[e.key];if(k)k();});
  // the tour: every view in turn, fifteen seconds each
  let tour=false,tourT=0,tourI=0;const TOUR=Object.entries(VIEWS).filter(([,x])=>x.nuke==null);        // the strike is not part of the tour
  animHooks.push(()=>{if(!tour)return;tourT-=1/60;if(tourT<=0){const [,x]=TOUR[tourI%TOUR.length];apply(x);api.view(x);tourI++;tourT=15;}});

  api.ctx.details=Object.assign(api.ctx.details||{},TW.counts,{halls:HALLS.length,forest:EX.forest});
  // the day's date (each season starts at its solstice or equinox) and the sun's rising and setting on the screen
  const MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],MLEN=[31,28,31,30,31,30,31,31,30,31,30,31];
  const date=()=>{let d={spring:79,summer:171,autumn:265,winter:355}[season]+day-1;d%=365;let m=0;while(d>=MLEN[m]){d-=MLEN[m];m++;}return (d+1)+' '+MON[m];};
  const rs=()=>{if(riseSet)return riseSet;const v=new THREE.Vector3();let r=null,s2=null,prev=sunDir(0,season,v).y;for(let h=0.05;h<24;h+=0.05){const y=sunDir(h,season,v).y;if(prev<0&&y>=0)r=h;if(prev>=0&&y<0)s2=h;prev=y;}
    const f=h=>h==null?'--':String(Math.floor(h)).padStart(2,'0')+':'+String(Math.floor((h%1)*60)).padStart(2,'0');return riseSet='sun '+f(r)+'–'+f(s2);};
  // the temperature the program keeps (a season's mean, the day's swing, less under cloud and rain) and tomorrow's day type
  const temp=()=>Math.round({summer:24,autumn:12,winter:-3,spring:11}[season]+6*Math.sin((hour-9)/24*6.283)*(1-0.6*W.cloud)-3*W.rain-2*W.snow);
  const tomorrow=()=>dayType(day+1,season).replace('fogmorning','morning fog');
  // the HUD runs to two lines (the time and the sky; the people and the weather): the bar keeps its line break
  setTimeout(()=>syncBar(),0);setTimeout(()=>{const hb=document.getElementById('timebar');if(hb){hb.style.whiteSpace='pre';hb.style.textAlign='right';}},0);
  const DOW=['Sun','Mon','Tue','Wed','Thu','Fri','Sat'],hum=()=>Math.round(38+30*W.cloud+25*W.rain+15*W.fog-8*dayF),co2=()=>Math.round(410+60*(1-dayF)+30*W.strat);
  const wnd=()=>Math.round(W.wind*40)+' km/h '+['N','NE','E','SE','S','SW','W','NW'][Math.floor(((day*0.37+W.wind)%1)*8)];
  const hh=()=>{const h=Math.floor(hour),m=Math.floor((hour-h)*60);return String(h).padStart(2,'0')+':'+String(m).padStart(2,'0')+(SPEEDS[speedI]!==1?(SPEEDS[speedI]?' ×'+SPEEDS[speedI]:' paused'):'');};
  const CUTS=['half','east','west','closed'],CUTN={half:'Cut: half',east:'Cut: east',west:'Cut: west',closed:'Closed'};
  const TIMES=[[6,'dawn'],[12.9,'noon'],[19.5,'dusk'],[23,'night']],nextTime=()=>TIMES.find(([t])=>t>hour+0.05)||TIMES[0];
  const BAR={};let barReady=false;
  const syncBar=()=>{if(!barReady){for(const b of document.querySelectorAll('#ui button'))for(const k of ['Cut: half','Clock ×1','To dusk','Weather: auto','Season: summer','Labels','Props','Tour','Launch nukes'])if(b.textContent===k)BAR[k]=b;barReady=Object.keys(BAR).length>0;}
    const set=(k,t,p)=>{const b=BAR[k];if(!b)return;if(b.textContent!==t)b.textContent=t;if(p!=null)b.setAttribute('aria-pressed',p?'true':'false');};
    set('Cut: half',CUTN[mode]);set('Clock ×1',SPEEDS[speedI]?'Clock ×'+SPEEDS[speedI]:'Clock paused');set('To dusk','To '+nextTime()[1]);
    set('Weather: auto','Weather: '+manual);set('Season: summer','Season: '+season);set('Labels','Labels',showLabels);set('Props','Props',PR.root.visible);set('Tour','Tour',tour);
    set('Launch nukes',NK.active()?'Reset nukes':'Launch nukes',NK.active());};
  const wname=()=>{const k=W.snow>0.3?'snowing':W.rain>0.3?(W.dark>0.4?'thunderstorm':'rain'):W.fog>0.3?'fog':W.strat>0.5?'overcast':W.cloud>0.45?'cloudy':W.cloud>0.25?'fair':'clear';return k;};
  return {radius:2600,minD:2,adaptiveNear:true,pick,group:root,
    onView:(name,x)=>apply(x),
    hashExtra:()=>(NK.active()?'&nuke='+NK.time().toFixed(1):'')+'&mode='+mode+'&hour='+hour.toFixed(2)+'&season='+season+(manual!=='auto'?'&weather='+manual:'')+'&moon='+moon0.toFixed(3),
    // the bar: one button per control, each naming its state or what it will do, so it fits one row (it cycles
    // where there are several settings; keys 1-8 still go straight to each cut and hour)
    buttons:{'Cut: half':()=>{setMode(CUTS[(CUTS.indexOf(mode)+1)%4]);syncBar();},'Clock ×1':()=>{speedI=(speedI+1)%SPEEDS.length;syncBar();},
      'To dusk':()=>{hour=nextTime()[0];syncBar();},
      'Weather: auto':()=>{setWeather(MANUAL[(MANUAL.indexOf(manual)+1)%MANUAL.length]);syncBar();},'Season: summer':()=>{setSeason(SEASONS[(SEASONS.indexOf(season)+1)%4]);syncBar();},
      'Labels':()=>{showLabels=!showLabels;setMode(mode);syncBar();},'Props':()=>{PR.root.visible=!PR.root.visible;syncBar();},
      'Tour':()=>{tour=!tour;tourT=0;tourI=0;syncBar();},
      'Launch nukes':()=>{if(NK.active())NK.reset();else{NK.launch(0);api.view(VIEWS['The strike']);}syncBar();}},
    hud:()=>hh()+' · '+DOW[day%7]+' '+date()+' · '+rs()+' · '+wname()+(manual!=='auto'?' (by hand)':' ('+kindNow()+')')+' · '+PHN[Math.floor(moonPhase()*8+0.5)%8]+'\n'+(EX.out||0)+' out, '+(25000-(EX.out||0)*17)+' in · '+temp()+' °C, '+hum()+'% · wind '+wnd()+' · CO2 '+co2()+' ppm · tomorrow '+tomorrow()+NK.hud()};
}
