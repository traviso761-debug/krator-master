// ---------- the swarm: the inner Solar System, year by year ----------
// A world unit is 10,000 km. The Sun is to scale (70 units across the middle); the planets are drawn eighty times their
// size, or they would not be seen. The swarm is collectors on circular orbits between 0.50 and 0.66 AU, inside Venus,
// each ring of them in its own plane so that between them they cover the sky round the Sun. It is drawn as points, each
// standing for an equal share of the whole: the number shown is the share built by the year on the bar, so for the first
// two decades there is almost nothing to see. That is the point of an exponential: the chart (top right) has the same
// numbers on a scale that can show them.
//   Mercury     shrinks as it is dug (to the ball what is left would make), and glows where the works are
//   the stream  collectors leaving Mercury's orbit on their own ion engines, half a turn round the Sun out to the rings
//   the Sun     alive (sun.js): granulation, spots carried round by differential rotation, flares; Sun: H-alpha shows
//               its chromosphere and prominences. It dims as the swarm closes, seen from outside it; Infrared shows where
//               its light went (the swarm's backs)
//   the infrastructure (drawn schematically: at this scale a machine is far smaller than a pixel)
//               the building front (the ring being filled now, lit orange); the foundries round Mercury, their number
//               growing with the works; power beamed back from the swarm to Mercury's works and, once there is power to
//               spare, to receivers round the Earth; relays at the Earth's L4 and L5 that see round the Sun
import {mkRng,smooth} from '../core/rng.js';
import {big,watts,growthModel} from './growth.js';
import {makeSun} from './sun.js';
import {earthTake} from './earth.js';

const LOGV='#include <common>\n#include <logdepthbuf_pars_vertex>\n',LOGVM='\n#include <logdepthbuf_vertex>\n',LOGF='#include <logdepthbuf_pars_fragment>\n',LOGFM='\n#include <logdepthbuf_fragment>\n';

export function swarm(api,kit,K,G){
  const {THREE,camera,renderer,animHooks}=api;
  const group=new THREE.Group();group.name='swarm';
  const rnd=mkRng(K.seed||1960);
  const card=k=>({name:(K.names&&K.names[k])||k,info:(K.cards&&K.cards[k])||''});
  const AU=14959.8,SUNR=69.57,BIG=K.planetScale||80;
  const T=kit.T;
  const pick=[],labels=new THREE.Group();group.add(labels);

  // ---- the Sun ----
  const SUN=makeSun(THREE,kit,{R:SUNR,LOGV,LOGVM,LOGF,LOGFM,seed:K.seed});group.add(SUN.group);
  const sun=SUN.mesh;sun.userData.info=card('sun');pick.push(sun);
  const corona=[kit.glow(0xffd8a0,SUNR*16,0.35),kit.glow(0xffc080,SUNR*60,0.12)];for(const c of corona)group.add(c);
  group.add(new THREE.PointLight(0xfff4e6,2.2,0,0));

  // ---- the planets on their orbits ----
  const planets=[];
  const orbitLine=(a,e,col,op)=>{const pts=[];for(let i=0;i<=256;i++){const E=i/256*Math.PI*2,x=a*(Math.cos(E)-e),z=a*Math.sqrt(1-e*e)*Math.sin(E);pts.push(new THREE.Vector3(x,0,z));}
    const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineBasicMaterial({color:col,transparent:true,opacity:op}));l.userData.noWire=true;group.add(l);return l;};
  const planet=(k,a,e,P,R,colA,colB,M0)=>{const g=new THREE.SphereGeometry(R*BIG,40,26),p=g.attributes.position,cc=new Float32Array(p.count*3),A=new THREE.Color(colA),B=new THREE.Color(colB),c=new THREE.Color();
    for(let i=0;i<p.count;i++){const y=p.getY(i)/(R*BIG),x=p.getX(i)/(R*BIG),z=p.getZ(i)/(R*BIG);c.copy(A).lerp(B,0.5+0.5*Math.sin(x*7+z*5+y*3)*Math.cos(z*9-x*4));cc[i*3]=c.r;cc[i*3+1]=c.g;cc[i*3+2]=c.b;}
    g.setAttribute('color',new THREE.BufferAttribute(cc,3));const m=new THREE.Mesh(g,new THREE.MeshLambertMaterial({vertexColors:true,emissive:0x000000}));m.userData.info=card(k);group.add(m);pick.push(m);
    const l=kit.label(K.names&&K.names[k]||k);labels.add(l);orbitLine(a,e,0x6a7a90,0.45);const o={k,a,e,P,m,l,R,M0};planets.push(o);return o;};
  const MERC=planet('mercury',0.387098*AU,0.2056,87.969,0.24397,'#8a8680','#5a5650',0.6);
  planet('venus',0.723332*AU,0.0068,224.701,0.60518,'#e8d8a8','#c8b080',2.3);
  planet('earth',AU,0.0167,365.256,0.63710,'#2a5f9c','#5a8a4a',4.1);
  // where a planet is on a given day: Kepler's equation, a few Newton steps
  const posAt=(o,day,out)=>{const M=2*Math.PI*(day/o.P)+o.M0;let E=M;for(let i=0;i<5;i++)E-=(E-o.e*Math.sin(E)-M)/(1-o.e*Math.cos(E));
    out.set(o.a*(Math.cos(E)-o.e),0,o.a*Math.sqrt(1-o.e*o.e)*Math.sin(E));return out;};
  // the shells' edges, faintly
  const r0=G.shells[0]*AU,r1=G.shells[1]*AU,rMid=(r0+r1)/2;
  for(const r of [r0,r1]){const pts=[];for(let i=0;i<=200;i++){const a=i/200*Math.PI*2;pts.push(new THREE.Vector3(Math.cos(a)*r,0,Math.sin(a)*r));}
    const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineDashedMaterial({color:0xd8803a,dashSize:300,gapSize:300,transparent:true,opacity:0.5}));l.computeLineDistances();l.userData.noWire=true;group.add(l);}
  const swarmLabel=kit.label('The swarm: '+G.shells[0].toFixed(2)+' to '+G.shells[1].toFixed(2)+' AU');swarmLabel.position.set(r1*0.72,r1*0.72,0);labels.add(swarmLabel);

  // ---- the swarm ----
  // rings in the order they are built; points round each ring in the order they are launched
  const RINGS=K.rings||240,PER=K.perRing||400,N=RINGS*PER;
  const aI=new Float32Array(N);for(let i=0;i<N;i++)aI[i]=i;
  const aN=new Float32Array(N*3),aR=new Float32Array(N),aPh=new Float32Array(N),aW=new Float32Array(N),aPos=new Float32Array(N*3);
  // Each ring has a radius of its own, evenly spaced across the shells (some 100,000 km apart) and built in a shuffled
  // order: two circular orbits round the Sun of different radii never meet, so however their planes are tilted no two
  // rings cross. Every collector in a ring is at the ring's radius, so the ring keeps its shape as it turns.
  const radii=[];for(let k=0;k<RINGS;k++)radii.push(r0+(r1-r0)*(k+0.5)/RINGS);
  for(let k=RINGS-1;k>0;k--){const j=Math.floor(rnd()*(k+1));[radii[k],radii[j]]=[radii[j],radii[k]];}
  for(let k=0;k<RINGS;k++){const u=rnd()*2-1,th=rnd()*Math.PI*2,s=Math.sqrt(1-u*u),nx=s*Math.cos(th),ny=u,nz=s*Math.sin(th),r=radii[k],ph0=rnd()*6.283;
    for(let j=0;j<PER;j++){const i=k*PER+j;aN[i*3]=nx;aN[i*3+1]=ny;aN[i*3+2]=nz;aR[i]=r;aPh[i]=ph0+j/PER*Math.PI*2;aW[i]=rnd();}}
  const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.BufferAttribute(aPos,3));sg.setAttribute('aN',new THREE.BufferAttribute(aN,3));
  sg.setAttribute('aR',new THREE.BufferAttribute(aR,1));sg.setAttribute('aPh',new THREE.BufferAttribute(aPh,1));sg.setAttribute('aW',new THREE.BufferAttribute(aW,1));sg.setAttribute('aI',new THREE.BufferAttribute(aI,1));
  sg.boundingSphere=new THREE.Sphere(new THREE.Vector3(),r1*1.05);
  const side=Math.sqrt(4*Math.PI*rMid*rMid/N)*1.35;
  const swMat=new THREE.ShaderMaterial({uniforms:{uDays:{value:0},uScale:{value:800},uSize:{value:side},uIR:{value:0},uHead:{value:0},uFront:{value:1},uEdir:{value:new THREE.Vector3(1,0,0)},uVdir:{value:new THREE.Vector3(0,0,1)},uWin:{value:0},uVwin:{value:0},uStorm:{value:0},uByYear:{value:0},uYears:{value:30},uTd:{value:0.75},uN:{value:1},uY0:{value:18}},
    vertexShader:LOGV+`attribute vec3 aN;attribute float aR;attribute float aPh;attribute float aW;attribute float aI;uniform float uDays;uniform float uScale;uniform float uSize;uniform float uHead;uniform float uFront;uniform vec3 uEdir;uniform vec3 uVdir;uniform float uWin;uniform float uVwin;uniform float uStorm;uniform float uYears;uniform float uTd;uniform float uN;uniform float uY0;
      varying float vBack;varying float vW;varying float vR;varying float vNew;varying float vEdge;varying float vYr;
      void main(){vec3 n=normalize(aN);vec3 hh=abs(n.y)<0.9?vec3(0.,1.,0.):vec3(1.,0.,0.);vec3 u=normalize(cross(n,hh));vec3 v=cross(n,u);
        float om=6.2831853/(365.256*pow(aR/14959.8,1.5));float ph=aPh+om*uDays;vec3 p=aR*(cos(ph)*u+sin(ph)*v);
        vec4 mv=modelViewMatrix*vec4(p,1.);gl_Position=projectionMatrix*mv;vNew=uFront*step(uHead-${PER.toFixed(1)},aI);vec3 pd=normalize(p);vEdge=max(uStorm,max(uWin*smoothstep(0.9982,0.9994,dot(pd,uEdir)),uVwin*smoothstep(0.9982,0.9994,dot(pd,uVdir))));
        vYr=clamp((uYears+uTd*log2((aI+1.)/uN)-uY0)/max(0.1,uYears-uY0),0.,1.);
        gl_PointSize=clamp(uSize*uScale/-mv.z,1.5,36.)*(1.+0.25*vNew)*(1.-0.75*vEdge);
        vec3 wp=(modelMatrix*vec4(p,1.)).xyz;vBack=step(0.,dot(normalize(wp),normalize(cameraPosition-wp)));vW=aW;vR=aR;`+LOGVM+'}',
    fragmentShader:LOGF+`varying float vBack;varying float vW;varying float vR;varying float vNew;varying float vEdge;varying float vYr;uniform float uIR;uniform float uByYear;
      void main(){vec2 c=gl_PointCoord-0.5;if(dot(c,c)>0.25)discard;
        vec3 front=vec3(0.50,0.58,0.78)*(0.75+0.35*vW);
        vec3 back=mix(vec3(0.20,0.17,0.15),vec3(1.0,0.34,0.10),uIR)*(0.8+0.3*vW);
        vec3 col=mix(mix(front,back,vBack),vec3(1.,0.62,0.25),0.8*vNew*(1.-uIR));
        vec3 yc=vYr<0.5?mix(vec3(0.25,0.35,0.95),vec3(0.3,0.9,0.6),vYr*2.):mix(vec3(0.3,0.9,0.6),vec3(1.,0.75,0.2),vYr*2.-1.);
        col=mix(col,yc*(0.8+0.3*vW),uByYear*(1.-uIR));gl_FragColor=vec4(col*(1.-0.6*vEdge),1.);`+LOGFM+'}'});
  const swPts=new THREE.Points(sg,swMat);swPts.userData.noWire=true;swPts.frustumCulled=false;group.add(swPts);
  // the shell: what the swarm looks like from far off once it is most of the way there
  const shMat=new THREE.ShaderMaterial({uniforms:{uOp:{value:0},uIR:{value:0}},transparent:true,depthWrite:false,side:THREE.DoubleSide,
    vertexShader:LOGV+'varying vec3 vW;void main(){vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;'+LOGVM+'}',
    fragmentShader:LOGF+`varying vec3 vW;uniform float uOp;uniform float uIR;void main(){float back=step(0.,dot(normalize(vW),normalize(cameraPosition-vW)));
      vec3 c=mix(vec3(0.45,0.52,0.70),mix(vec3(0.15,0.13,0.12),vec3(0.95,0.30,0.08),uIR),back);gl_FragColor=vec4(c,uOp);`+LOGFM+'}'});
  const shell=new THREE.Mesh(new THREE.SphereGeometry(rMid,96,64),shMat);shell.userData.noWire=true;shell.userData.info=card('swarm');group.add(shell);
  // a pick target for the swarm itself
  const swHit=new THREE.Mesh(new THREE.SphereGeometry(r1,24,16),new THREE.MeshBasicMaterial({visible:false,side:THREE.DoubleSide}));swHit.userData.info=card('swarm');swHit.userData.noWire=true;group.add(swHit);

  // ---- the stream outward from Mercury ----
  const SN=1400,stPos=new Float32Array(SN*3),stG=new THREE.BufferGeometry();stG.setAttribute('position',new THREE.BufferAttribute(stPos,3));
  const stMat=new THREE.PointsMaterial({map:kit.soft,color:0xffc890,size:4,sizeAttenuation:false,transparent:true,opacity:0.8,depthWrite:false,blending:THREE.AdditiveBlending});
  const stream=new THREE.Points(stG,stMat);stream.frustumCulled=false;stream.userData.noWire=true;group.add(stream);
  const stR=new Float32Array(SN),stI=new Float32Array(SN),stN=new Float32Array(SN);for(let i=0;i<SN;i++){stR[i]=r0+(r1-r0)*rnd();stI[i]=(rnd()-0.5)*1.2;stN[i]=rnd()*6.283;}
  const scar=new THREE.Color(0xff5a18),ironC=new THREE.Color(1.55,1.5,1.5);

  // ---- the infrastructure ----
  // where collector i is on a day: the same sum the swarm's shader does
  const hU=new THREE.Vector3(),hV=new THREE.Vector3(),hN=new THREE.Vector3(),hH=new THREE.Vector3();
  const colAt=(i,day,out)=>{hN.set(aN[i*3],aN[i*3+1],aN[i*3+2]).normalize();hH.set(Math.abs(hN.y)<0.9?0:1,Math.abs(hN.y)<0.9?1:0,0);hU.crossVectors(hN,hH).normalize();hV.crossVectors(hN,hU);
    const om=2*Math.PI/(365.256*Math.pow(aR[i]/AU,1.5)),ph=aPh[i]+om*day;return out.copy(hU).multiplyScalar(Math.cos(ph)*aR[i]).addScaledVector(hV,Math.sin(ph)*aR[i]);};
  // power beams: from collectors to Mercury's works and to the Earth (each line one of many thousands)
  const BN=48,bPos=new Float32Array(BN*12),bCol=new Float32Array(BN*12),bG=new THREE.BufferGeometry();bG.setAttribute('position',new THREE.BufferAttribute(bPos,3));bG.setAttribute('color',new THREE.BufferAttribute(bCol,3));
  const beams=new THREE.LineSegments(bG,new THREE.LineBasicMaterial({vertexColors:true,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false}));beams.frustumCulled=false;beams.userData.noWire=true;group.add(beams);
  const bPick=[];for(let i=0;i<BN;i++)bPick.push(rnd());
  // the Earth's receivers: a ring of orbiting rectennas (drawn round the Earth as it is drawn, eighty times too big)
  const EARTH=planets[2],VEN=planets[1];
  const rxRing=(()=>{const n=36,P=new Float32Array(n*3);for(let i=0;i<n;i++){const a=i/n*Math.PI*2;P[i*3]=Math.cos(a);P[i*3+1]=0.18*Math.sin(a*3);P[i*3+2]=Math.sin(a);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));
    const m=new THREE.Points(g,new THREE.PointsMaterial({color:0x9fd0ff,size:3,sizeAttenuation:false,transparent:true,opacity:0}));m.frustumCulled=false;m.userData.noWire=true;m.scale.setScalar(EARTH.R*BIG*1.9);group.add(m);return m;})();
  const rxLab=kit.label(K.names&&K.names.receivers||'Receivers');labels.add(rxLab);
  // the relays at the Earth's L4 and L5, sixty degrees ahead of it and behind on its orbit
  const relays=[0,1].map(k=>{const g=kit.glow(0x9fe0c0,260,0.9);group.add(g);const l=kit.label((K.names&&K.names.relays||'Relay')+(k?', L5':', L4'));labels.add(l);
    const hit=new THREE.Mesh(new THREE.SphereGeometry(300,8,6),new THREE.MeshBasicMaterial({visible:false}));hit.userData.info=card('relays');hit.userData.noWire=true;group.add(hit);pick.push(hit);return {g,l,hit,k};});
  // the foundries round Mercury: one glint for each doubling of the works (their real orbits are inside Mercury as drawn)
  const FN=64,fPos=new Float32Array(FN*3),fG=new THREE.BufferGeometry();fG.setAttribute('position',new THREE.BufferAttribute(fPos,3));
  const fdry=new THREE.Points(fG,new THREE.PointsMaterial({map:kit.soft,color:0xffe0b0,size:6,sizeAttenuation:false,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));fdry.frustumCulled=false;fdry.userData.noWire=true;group.add(fdry);
  const fOrb=[];for(let i=0;i<FN;i++)fOrb.push([1.5+rnd()*1.4,rnd()*6.283,(rnd()-0.5)*1.4,0.5+rnd()]);
  const fLab=kit.label(K.names&&K.names.foundries||'Foundries');labels.add(fLab);
  const fHit=new THREE.Mesh(new THREE.SphereGeometry(1,12,8),new THREE.MeshBasicMaterial({visible:false}));fHit.userData.info=card('foundries');fHit.userData.noWire=true;group.add(fHit);pick.push(fHit);
  const frontLab=kit.label(K.names&&K.names.front||'The building front');labels.add(frontLab);const cv=new THREE.Vector3(),ev=new THREE.Vector3();

  // ---- events and extras ----
  // a solar storm: a coronal mass ejection blowing out through the swarm, the collectors turning edge-on until it passes
  const cme=new THREE.Mesh(new THREE.SphereGeometry(1,48,32),new THREE.MeshBasicMaterial({color:0xffa060,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));
  cme.userData.noWire=true;cme.visible=false;group.add(cme);let stormT=-1;
  // a sungrazing comet, diving through the swarm round the Sun
  const CT=90,ctPos=new Float32Array(CT*3),ctG=new THREE.BufferGeometry();ctG.setAttribute('position',new THREE.BufferAttribute(ctPos,3));
  const comet=new THREE.Points(ctG,new THREE.PointsMaterial({map:kit.soft,color:0xc8e8ff,size:7,sizeAttenuation:false,transparent:true,opacity:0.9,depthWrite:false,blending:THREE.AdditiveBlending}));
  comet.frustumCulled=false;comet.userData.noWire=true;comet.visible=false;group.add(comet);const cLab=kit.label(K.names&&K.names.comet||'A sungrazing comet');cLab.visible=false;labels.add(cLab);let cometT=-1;
  const cPl=new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(0.5,0.9,0.3));
  // a sail ship pushed out of the system on the swarm's light
  const SB=24,sbPos=new Float32Array(SB*6),sbG=new THREE.BufferGeometry();sbG.setAttribute('position',new THREE.BufferAttribute(sbPos,3));
  const sailBeams=new THREE.LineSegments(sbG,new THREE.LineBasicMaterial({color:0xb0ffd0,transparent:true,opacity:0.45,blending:THREE.AdditiveBlending,depthWrite:false}));
  sailBeams.frustumCulled=false;sailBeams.userData.noWire=true;sailBeams.visible=false;group.add(sailBeams);
  const sail=kit.glow(0xe0fff0,500,1);sail.visible=false;group.add(sail);const sLab=kit.label(K.names&&K.names.sail||'A sail ship, on the swarm\'s light');sLab.visible=false;labels.add(sLab);let sailT=-1;
  const sailDir=new THREE.Vector3(0.8,0.25,-0.55).normalize();
  // a Matrioshka shell: a second swarm outside the first, running on the first's waste heat
  const mat2=new THREE.Mesh(new THREE.SphereGeometry(1.6*AU,96,64),new THREE.ShaderMaterial({uniforms:{uOp:{value:0}},transparent:true,depthWrite:false,side:THREE.DoubleSide,
    vertexShader:LOGV+'varying vec3 vW;void main(){vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;'+LOGVM+'}',
    fragmentShader:LOGF+`varying vec3 vW;uniform float uOp;void main(){float back=step(0.,dot(normalize(vW),normalize(cameraPosition-vW)));
      float g=0.5+0.5*sin(vW.x*0.004)*sin(vW.z*0.004)*sin(vW.y*0.004);gl_FragColor=vec4(mix(vec3(0.55,0.25,0.12),vec3(0.25,0.08,0.05),back)*(0.8+0.4*g),uOp);`+LOGFM+'}'}));
  mat2.userData.noWire=true;mat2.visible=false;group.add(mat2);const mLab=kit.label(K.names&&K.names.matrioshka||'A second shell, at 1.6 AU, on the first\'s heat');mLab.position.set(0,1.6*AU*0.75,1.6*AU*0.6);mLab.visible=false;labels.add(mLab);let showM=false;
  // the windows, ring colours, faster orbits, following one collector out
  let win=true,vwin=false,byYear=false,fast=1,followC=-1;

  // ---- every frame ----
  const pv=new THREE.Vector3(),tv=new THREE.Vector3();let on=false,days=0,lastNow=0,ir=false,lastYear=-1,chartFor=-1;
  const DPS=K.daysPerSec||6,TRANSIT=K.transitDays||61;
  animHooks.push(now=>{if(!on)return;const dt=lastNow?Math.min(0.1,(now-lastNow)/1000):0;lastNow=now;days+=dt*DPS*fast;
    const y=T.year,cov=G.coverage(y),built=y<G.years;
    SUN.update(now/1000,days,camera);swMat.uniforms.uDays.value=days;
    swMat.uniforms.uScale.value=renderer.domElement.height/(2*Math.tan(camera.fov*Math.PI/360));
    sg.setDrawRange(0,Math.min(N,Math.round(N*cov)));
    shMat.uniforms.uOp.value=smooth(0.25,1,cov)*0.93;
    const outside=camera.position.length()>r0;const dim=outside&&!(fromEarth&&win)?1-0.985*smooth(0.02,1,cov)*(1-0.9*swMat.uniforms.uStorm.value):1;
    {const U=swMat.uniforms;U.uWin.value=win?1:0;U.uVwin.value=vwin?1:0;U.uByYear.value+=((byYear?1:0)-U.uByYear.value)*0.1;U.uYears.value=G.years;U.uTd.value=G.Td;U.uN.value=N;U.uY0.value=Math.max(0,G.years-14*G.Td);}
    // the glare sprites stand for the Sun seen small; close to it they would fog the whole sky, so they fade out
    const glare=dim*(SUN.ha?0.3:1)*smooth(500,4000,camera.position.length());SUN.corona(0.9*dim);corona[0].material.opacity=0.35*glare;corona[1].material.opacity=0.12*glare;
    for(const o of planets){posAt(o,days,pv);o.m.position.copy(pv);o.m.rotation.y=days*0.02;o.l.position.copy(pv).add(tv.set(0,o.R*BIG*1.6+60,0));}
    // Mercury: what is left, pressed back into a ball, glowing where it is being dug
    const rf=G.radiusFrac(y),mined=G.minedKg(y)/G.mercuryKg;MERC.m.scale.setScalar(Math.max(0.02,rf));
    // once the crust and mantle are gone (about a third of its mass) the digging is into the iron core: Mercury turns metal
    MERC.m.material.color.setRGB(1,1,1).lerp(ironC,smooth(0.3,0.45,mined));
    MERC.m.material.emissive.copy(scar).multiplyScalar(built?Math.min(0.85,smooth(0.0,0.4,mined)*0.85+(mined>1e-6?0.05:0)):0.12);
    // the stream: collectors leaving Mercury over the last TRANSIT days, on transfer arcs out to their rings
    const strength=built?smooth(0,13,Math.log10(1+G.works(y))):0;stMat.opacity=0.15+0.75*strength;stream.visible=strength>0.001;
    if(stream.visible)for(let i=0;i<SN;i++){const f=((i/SN)+days/TRANSIT)%1,dl=days-f*TRANSIT;posAt(MERC,dl,pv);const rM=pv.length(),aM=Math.atan2(pv.z,pv.x);
      const e=f*f*(3-2*f),r=rM+(stR[i]-rM)*e,om=2*Math.PI/(365.256*Math.pow(((rM+r)/2)/AU,1.5)),a=aM+om*f*TRANSIT;const inc=stI[i]*e;
      stPos[i*3]=Math.cos(a)*r*Math.cos(inc);stPos[i*3+2]=Math.sin(a)*r*Math.cos(inc);stPos[i*3+1]=Math.sin(inc)*r*Math.sin(a-stN[i]);}
    stG.attributes.position.needsUpdate=true;
    swMat.uniforms.uIR.value+=((ir?1:0)-swMat.uniforms.uIR.value)*0.08;shMat.uniforms.uIR.value=swMat.uniforms.uIR.value;
    // the building front: the ring being filled now
    const head=Math.min(N,Math.round(N*cov));swMat.uniforms.uHead.value=head;swMat.uniforms.uFront.value=built&&head>0?1:0;
    frontLab.visible=built&&head>PER*2&&head<N;if(frontLab.visible)colAt(Math.max(0,head-PER/2),days,frontLab.position).multiplyScalar(1.04);
    // the foundries round Mercury: one more for each doubling of the works
    const wk=built?G.works(y):0,nf=Math.min(FN,Math.max(wk>0?1:0,Math.floor(Math.log2(1+wk))+(wk>0?1:0))),mR=MERC.R*BIG*Math.max(0.02,rf);
    fG.setDrawRange(0,nf);for(let i=0;i<nf;i++){const [r,a0,inc,sp]=fOrb[i],a=a0+days*0.4*sp;fPos[i*3]=MERC.m.position.x+Math.cos(a)*r*mR;fPos[i*3+1]=Math.sin(a)*inc*r*mR*0.5;fPos[i*3+2]=MERC.m.position.z+Math.sin(a)*r*mR;}
    fG.attributes.position.needsUpdate=true;fdry.visible=nf>0;fLab.visible=nf>0&&camera.position.distanceTo(MERC.m.position)<9000;fLab.position.copy(MERC.m.position).add(tv.set(0,-0.035*camera.position.distanceTo(MERC.m.position),0));
    fHit.position.copy(MERC.m.position);fHit.scale.setScalar(mR*3);
    // the beams: to Mercury's works once there are collectors to spare, to the Earth once there is power to send it
    const toM=head>0?smooth(0,6,Math.log10(1+head*1e3)):0,toE=smooth(0,0.3,earthTake(G,y).share);
    beams.material.opacity=Math.max(toM,toE)*0.6*(1-0.75*smooth(0.15,0.9,cov));const nb=Math.round(BN*(1-0.6*smooth(0.15,0.9,cov))/2)*2;bG.setDrawRange(0,nb*4);beams.visible=head>0&&beams.material.opacity>0.01;
    // (each beam is two segments: straight, or by way of a relay when the Sun is in the way)
    if(beams.visible){for(let b=0;b<BN;b++){const i=Math.floor(bPick[b]*head),half=b%2===0,w=half?toM:toE;colAt(i,days,cv);const tgt=half?MERC.m.position:EARTH.m.position;
        const c=half?[1,0.7,0.35]:[0.55,0.8,1];let via=null;
        // a beam to the Earth that would pass within 8 degrees of the Sun, as the Earth sees it, goes by a relay instead
        if(!half){ev.copy(cv).sub(tgt).normalize();const sunAng=Math.acos(Math.max(-1,Math.min(1,ev.dot(tv.copy(tgt).negate().normalize()))));
          if(sunAng<0.14){let best=null,bd=-2;for(const R of relays){const d=tv.copy(R.g.position).sub(cv).normalize().dot(ev.copy(R.g.position).negate().normalize());const sep=-d;if(sep>bd){bd=sep;best=R;}}via=best&&best.g.position;}}
        const mid=via||tgt;bPos.set([cv.x,cv.y,cv.z,mid.x,mid.y,mid.z],b*12);bCol.set([c[0]*w,c[1]*w,c[2]*w,c[0]*w*0.4,c[1]*w*0.4,c[2]*w*0.4],b*12);
        if(via){bPos.set([via.x,via.y,via.z,tgt.x,tgt.y,tgt.z],b*12+6);bCol.set([0.6*w,1*w,0.8*w,0.2*w,0.35*w,0.3*w],b*12+6);}else{bPos.fill(0,b*12+6,b*12+12);bCol.fill(0,b*12+6,b*12+12);}}
      bG.attributes.position.needsUpdate=true;bG.attributes.color.needsUpdate=true;}
    rxRing.position.copy(EARTH.m.position);rxRing.rotation.y=days*0.3;rxRing.material.opacity=toE;rxLab.visible=toE>0.05&&camera.position.distanceTo(EARTH.m.position)<9000;rxLab.position.copy(EARTH.m.position).add(tv.set(0,-0.035*camera.position.distanceTo(EARTH.m.position),0));
    // the relays ride the Earth's orbit, sixty degrees off it each way
    {const ea=Math.atan2(EARTH.m.position.z,EARTH.m.position.x),er=EARTH.m.position.length();
      for(const R of relays){const a=ea+(R.k?-1:1)*Math.PI/3;R.g.position.set(Math.cos(a)*er,0,Math.sin(a)*er);R.hit.position.copy(R.g.position);R.l.position.copy(R.g.position).add(tv.set(0,320,0));const vis=head>0;R.g.visible=R.l.visible=vis;}}
    // From the Earth: the camera rides with the Earth, looking at the Sun, so you see the swarm as the sky would show it
    if(fromEarth){const E=EARTH.m.position,L=E.length();api.view({az:Math.atan2(E.z,E.x),el:Math.asin(E.y/L),d:L-EARTH.R*BIG*1.6,tx:0,ty:0,tz:0});}
    swMat.uniforms.uEdir.value.copy(EARTH.m.position).normalize();swMat.uniforms.uVdir.value.copy(VEN.m.position).normalize();
    // the storm: twelve seconds, the swarm edge-on while the cloud passes
    if(stormT>=0){stormT+=dt;const r=SUNR*1.5+stormT*stormT*260,f=smooth(0,1.5,stormT)*(1-smooth(8,12,stormT));cme.visible=true;cme.scale.setScalar(r);cme.material.opacity=0.22*(1-smooth(0,1.4*AU,r));
      swMat.uniforms.uStorm.value=smooth(0,1.2,stormT)*(1-smooth(9,12,stormT));if(stormT>12){stormT=-1;cme.visible=false;swMat.uniforms.uStorm.value=0;}}
    // the comet: a parabola with its perihelion two solar radii above the Sun's surface; its tail points away from the Sun
    if(cometT>=0){cometT+=dt;const s=Math.sinh((cometT/18-0.5)*4.6),q=SUNR*3,nu=2*Math.atan(s),r=2*q/(1+Math.cos(nu));
      pv.set(Math.cos(nu)*r,0,Math.sin(nu)*r).applyMatrix4(cPl);const tl=Math.min(6000,9e5/Math.max(r,1));ev.copy(pv).normalize();
      for(let i=0;i<CT;i++){const k=i/(CT-1);ctPos[i*3]=pv.x+ev.x*tl*k*k;ctPos[i*3+1]=pv.y+ev.y*tl*k*k+(i%3-1)*tl*0.02*k;ctPos[i*3+2]=pv.z+ev.z*tl*k*k;}
      ctG.attributes.position.needsUpdate=true;comet.visible=cLab.visible=true;cLab.position.copy(pv).add(tv.set(0,220,0));if(cometT>18){cometT=-1;comet.visible=cLab.visible=false;}}
    // the sail ship: twenty-four collectors' beams on one sail, pushing it out at a few hundred g
    if(sailT>=0){sailT+=dt;const r=rMid*1.05+sailT*sailT*160;pv.copy(sailDir).multiplyScalar(r);sail.position.copy(pv);sLab.position.copy(pv).add(tv.set(0,700,0));
      const hb=Math.max(1,Math.min(N,Math.round(N*cov)));for(let b=0;b<SB;b++){colAt(Math.floor(bPick[b%BN]*hb*((b*0.37)%1+0.01))%hb,days,cv);sbPos.set([cv.x,cv.y,cv.z,pv.x,pv.y,pv.z],b*6);}
      sbG.attributes.position.needsUpdate=true;sail.visible=sLab.visible=sailBeams.visible=true;sailBeams.material.opacity=0.45*(1-smooth(14,18,sailT));if(sailT>18){sailT=-1;sail.visible=sLab.visible=sailBeams.visible=false;}}
    mat2.visible=mLab.visible=showM;if(showM)mat2.material.uniforms.uOp.value=0.22;
    // following one collector from Mercury out to its ring
    if(followC>=0){const f=((followC/SN)+days/TRANSIT)%1;if(f>0.97||!stream.visible){followC=-1;kit.caption('There it joins its ring: a few kilometres of film among a few million million others.',6);}
      else{api.view({az:0.9+f*0.6,el:0.35,d:900+f*1500,tx:stPos[followC*3],ty:stPos[followC*3+1],tz:stPos[followC*3+2]});}}
    labels.visible=showLabels;
    if(Math.abs(y-chartFor)>0.02&&kit.chart.on){chartFor=y;drawChart(y);}});
  let showLabels=true,fromEarth=false;

  // the Sun's filter, and the button that says which one it is not showing
  function filter(h){SUN.filter(h);const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent.startsWith('Sun:'));if(b)b.textContent=h?'Sun: white light':'Sun: H-alpha';}

  // ---- the chart: the same numbers on a scale that can show them ----
  const MODES=[['growth','Mercury into a swarm'],['light','The Sun\'s light, by year'],['power','Where the power goes'],['sens','What the finish year rests on']];let mode=0;
  const reG=o=>growthModel(Object.assign({mercuryKg:G.mercuryKg,sunW:G.sunW,shells:G.shells,areal:G.areal,yield:G.yieldF,doublingYears:G.Td,efficiency:G.eff,humanityW:G.humanityW,collectorM2:G.collectorM2,worksKgPerSec:G.worksKgS},o));
  function axes(g,x0,x1,y0,y1,xs,ys){g.strokeStyle='rgba(240,230,214,0.22)';g.lineWidth=1;g.fillStyle='#c0b4a0';g.font='17px Georgia, serif';
    for(const [v,t] of ys){g.beginPath();g.moveTo(x0,v);g.lineTo(x1,v);g.stroke();g.fillText(t,2,v+6);}for(const [v,t] of xs)g.fillText(t,v-8,y0+24);}
  function drawChart(y){const M=MODES[mode][0];if(M==='light')return chartLight(y);if(M==='power')return chartPower(y);if(M==='sens')return chartSens(y);chartGrowth(y);}
  function chartLight(y){const c=kit.chart,g=c.g,W=c.w,Hh=c.h,x0=52,x1=W-8,y0=Hh-34,y1=10,Y1=Math.ceil(G.years)+3;g.clearRect(0,0,W,Hh);
    const X=yr=>x0+(x1-x0)*yr/Y1,Yv=v=>y0-(y0-y1)*v;axes(g,x0,x1,y0,y1,[0,10,20,30].filter(v=>v<=Y1).map(v=>[X(v),String(v)]),[[Yv(0),'0'],[Yv(0.5),'50%'],[Yv(1),'100%']]);
    const line=(f,col,w,dash)=>{g.setLineDash(dash||[]);g.strokeStyle=col;g.lineWidth=w;g.beginPath();for(let i=0;i<=300;i++){const yr=Y1*i/300,px=X(yr),py=Yv(f(yr));if(i)g.lineTo(px,py);else g.moveTo(px,py);}g.stroke();g.setLineDash([]);};
    line(yr=>1,'#8fd0ff',3,[10,6]);line(yr=>1-G.coverage(yr),'#ffe08a',3);line(yr=>G.coverage(yr),'#ff6a3a',3);
    g.strokeStyle='#f0e6d6';g.lineWidth=2;g.beginPath();g.moveTo(X(y),y1);g.lineTo(X(y),y0);g.stroke();
    g.font='17px Georgia, serif';g.fillStyle='#8fd0ff';g.fillText('from the Earth, with its window',x0+10,Yv(1)+20);g.fillStyle='#ffe08a';g.fillText('from far off: sunlight',x0+10,Yv(1)+42);g.fillStyle='#ff6a3a';g.fillText('from far off: the swarm\'s infrared',x0+10,Yv(0)-10);
    const cv=G.coverage(y);c.note('Year '+y.toFixed(1)+': seen from another star the Sun gives '+((1-cv)*100).toPrecision(3)+'% of its old light, and the rest as heat from the swarm\'s films at about 420 K, peaking near 7 µm: the infrared excess astronomers search for. From the Earth, with the window kept open, nothing changes.');}
  function chartPower(y){const c=kit.chart,g=c.g,W=c.w,Hh=c.h;g.clearRect(0,0,W,Hh);const P=G.electricW(y),EM=(C_more_MJ())*1e6;
    const copy=Math.min(P,G.digKgYr(y)*G.yieldF*EM/31557600*3),earth=Math.min(P-copy,earthTake(G,y).W),rest=Math.max(0,P-copy-earth);
    const rows=[['Copying the industry (a guess)',copy,'#e8883a'],['Beamed to the Earth',earth,'#8fd0ff'],['Spare: other projects, or unused',rest,'#c8b8a0']];
    const lo=9,hi=Math.max(14,Math.ceil(Math.log10(Math.max(P,1)))),L=v=>v<=0?0:Math.max(0,(Math.log10(v)-lo)/(hi-lo));g.font='18px Georgia, serif';
    rows.forEach(([t,v,col],i)=>{const yy=30+i*72;g.fillStyle='#c0b4a0';g.fillText(t,10,yy);g.fillStyle=col;g.fillRect(10,yy+10,(W-140)*L(v),26);g.fillStyle='#f0e6d6';g.fillText(v>0?watts(v):'none',10+(W-140)*L(v)+8,yy+30);});
    c.note('Year '+y.toFixed(1)+': the swarm makes '+watts(P)+' of electricity (bars on a scale of powers of ten from 1 GW). Copying is the energy to make each year\'s new collectors, three times over for the works\' other needs: a guess. Most of a finished swarm\'s power has no use yet.');}
  function chartSens(y){const c=kit.chart,g=c.g,W=c.w,Hh=c.h;g.clearRect(0,0,W,Hh);g.font='16px Georgia, serif';
    const P=[['Doubling time, months','doublingYears',0.3,2,v=>(v*12).toFixed(0),G.Td],['Collector mass, kg/m²','areal',0.1,4,v=>v.toFixed(1),G.areal],['One works, kg/s','worksKgPerSec',300,8000,v=>Math.round(v/1000*10)/10+'k',G.worksKgS]];
    const pw=(W-20)/3;P.forEach(([t,k,lo,hi,fmt,now],j)=>{const x0=10+j*pw+34,x1=10+(j+1)*pw-8,y0=Hh-40,y1=28,ys=[];for(let i=0;i<=40;i++){const v=lo+(hi-lo)*i/40;ys.push([v,reG({[k]:v}).years]);}
      const mx=Math.max(80,Math.ceil(Math.max(...ys.map(q=>q[1]))/20)*20),X=v=>x0+(x1-x0)*(v-lo)/(hi-lo),Yv=v=>y0-(y0-y1)*v/mx;
      g.strokeStyle='rgba(240,230,214,0.22)';g.lineWidth=1;g.fillStyle='#c0b4a0';for(const v of [0,mx/2,mx]){g.beginPath();g.moveTo(x0,Yv(v));g.lineTo(x1,Yv(v));g.stroke();g.fillText(String(v),x0-32,Yv(v)+5);}
      g.fillText(fmt(lo),x0-6,y0+20);g.fillText(fmt(hi),x1-30,y0+20);g.fillText(t,x0-28,16);
      g.strokeStyle='#8fb0ff';g.lineWidth=3;g.beginPath();ys.forEach(([v,yr],i)=>{if(i)g.lineTo(X(v),Yv(yr));else g.moveTo(X(v),Yv(yr));});g.stroke();
      g.fillStyle='#e8883a';g.beginPath();g.arc(X(now),Yv(G.years),6,0,7);g.fill();});
    c.note('Years from the seed to the whole swarm, as each assumption changes and the others stay (the dot: now). Only the doubling time matters much: the finish year is about forty doublings of it, whatever the rest.');}
  const C_more_MJ=()=>(K.embodiedMJkg||100);
  function chartGrowth(y){const c=kit.chart,g=c.g,W=c.w,Hh=c.h,x0=48,x1=W-8,y0=Hh-34,y1=10,Y1=Math.ceil(G.years)+3,lo=9,hi=24;
    const X=yr=>x0+(x1-x0)*yr/Y1,Yv=kg=>y0-(y0-y1)*(Math.log10(Math.max(1,kg))-lo)/(hi-lo);
    g.clearRect(0,0,W,Hh);g.font='18px Georgia, serif';g.fillStyle='#c0b4a0';g.strokeStyle='rgba(240,230,214,0.22)';g.lineWidth=1;
    for(let e=lo;e<=hi;e+=3){g.beginPath();g.moveTo(x0,Yv(Math.pow(10,e)));g.lineTo(x1,Yv(Math.pow(10,e)));g.stroke();g.fillText('10'+String(e).split('').map(q=>'⁰¹²³⁴⁵⁶⁷⁸⁹'[+q]).join(''),4,Yv(Math.pow(10,e))+6);}
    for(let yr=0;yr<=Y1;yr+=5)g.fillText(String(yr),X(yr)-6,Hh-10);g.fillText('years',x1-50,Hh-10);
    const line=(f,col,w)=>{g.strokeStyle=col;g.lineWidth=w;g.beginPath();for(let i=0;i<=240;i++){const yr=Y1*i/240,v=f(yr);const px=X(yr),py=Math.max(y1,Math.min(y0,Yv(v)));if(i)g.lineTo(px,py);else g.moveTo(px,py);}g.stroke();};
    // the guess's spread: the swarm's line for a doubling time a fifth shorter and a fifth longer, shaded
    {const A=reG({doublingYears:G.Td*0.8}),B=reG({doublingYears:G.Td*1.2});g.fillStyle='rgba(143,176,255,0.16)';g.beginPath();
      for(let i=0;i<=240;i++){const yr=Y1*i/240;g.lineTo(X(yr),Math.max(y1,Math.min(y0,Yv(A.swarmKg(yr)))));}for(let i=240;i>=0;i--){const yr=Y1*i/240;g.lineTo(X(yr),Math.max(y1,Math.min(y0,Yv(B.swarmKg(yr)))));}g.closePath();g.fill();}
    line(yr=>G.mercuryLeftKg(yr),'#b8b0a4',3);line(yr=>G.swarmKg(yr),'#8fb0ff',3);line(yr=>G.digKgYr(yr),'#e8883a',2);
    // where the swarm's power passes Kardashev's type 1 (10¹⁶ W)
    {let a=0,b=G.years;if(G.interceptW(b)>=1e16){for(let i=0;i<50;i++){const m=(a+b)/2;if(G.interceptW(m)>=1e16)b=m;else a=m;}g.setLineDash([6,5]);g.strokeStyle='#d8a0ff';g.lineWidth=1.5;g.beginPath();g.moveTo(X(b),y1);g.lineTo(X(b),y0);g.stroke();g.setLineDash([]);g.fillStyle='#d8a0ff';g.fillText('Kardashev 1',X(b)+4,y0-8);}}
    // the books balance: dug plus left is Mercury
    {const okB=Math.abs(G.minedKg(Math.min(y,G.years))+G.mercuryLeftKg(Math.min(y,G.years))-G.mercuryKg)/G.mercuryKg<1e-9||G.fracMercury>1;g.font='14px Georgia, serif';g.fillStyle=okB?'#8fd08f':'#ff6a6a';g.fillText(okB?'✓ dug + left = Mercury':'✗ the books do not balance',x1-190,y1+14);g.font='18px Georgia, serif';}
    g.strokeStyle='#f0e6d6';g.lineWidth=2;g.beginPath();g.moveTo(X(y),y1);g.lineTo(X(y),y0);g.stroke();
    g.fillStyle='#b8b0a4';g.fillText('Mercury, kg',x0+8,Yv(G.mercuryKg)+22);g.fillStyle='#8fb0ff';g.fillText('swarm, kg',X(Math.max(1,G.years-12)),Yv(G.swarmKg(G.years-12))-10);
    g.fillStyle='#e8883a';g.fillText('dug a year',X(4),Yv(G.digKgYr(4))-10);g.fillStyle='rgba(143,176,255,0.7)';g.font='14px Georgia, serif';g.fillText('shaded: doubling time ±20%',x0+8,y0-8);g.font='18px Georgia, serif';
    c.note('Year '+y.toFixed(1)+': '+(G.coverage(y)*100<0.01?(G.coverage(y)*100).toExponential(1):(G.coverage(y)*100).toPrecision(3))+'% of the Sun caught, '+watts(G.interceptW(y))+' ('+big(G.interceptW(y)/G.humanityW)+' times what humanity uses), '
      +big(G.collectors(y))+' collectors; Mercury '+(G.mercuryLeftKg(y)/G.mercuryKg*100).toFixed(1)+'% left.');}

  const RET={group,ownSky:false,view:K.view||{az:0.7,el:0.55,d:32000},
    get pick(){return pick.concat([swHit]);},
    active(v){on=v;if(!v&&fromEarth){fromEarth=false;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Back out');if(b)b.textContent='From the Earth';}lastNow=0;chartFor=-1;if(v)kit.chart.show(MODES[mode][1],'');else{kit.chart.hide();followC=-1;}},
    buttons:{'Infrared':()=>{ir=!ir;},
      'From the Earth':function(){fromEarth=!fromEarth;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='From the Earth'||q.textContent==='Back out');
        if(b)b.textContent=fromEarth?'Back out':'From the Earth';if(!fromEarth)api.view(K.view||{az:0.7,el:0.55,d:32000});},
      'Sun: H-alpha':function(){filter(!SUN.ha);},
      'Chart: next':()=>{mode=(mode+1)%MODES.length;kit.chart.show(MODES[mode][1],'');chartFor=-1;}},
    events:{'A solar storm':()=>{stormT=0;kit.caption('A coronal mass ejection: the collectors are warned some hours ahead and turn edge-on, so the cloud of plasma passes through a swarm that shows it almost no surface. From the Earth, the Sun brightens for a day.',9);},
      'A sungrazing comet':()=>{cometT=0;kit.caption('A sungrazer dives through the swarm and round the Sun. The collectors in its path have months of warning and drift aside; the ones it misses see a coma of ice and dust, sandblasting their films.',9);},
      'A sail ship leaves':()=>{sailT=0;kit.caption('A few thousand collectors aim their beams at one sail: a probe pushed out of the Solar System at a tenth of light\'s speed. To the swarm it is a rounding error.',9);},
      'Earth window':()=>{win=!win;kit.caption(win?'The collectors on the line from the Sun to the Earth turn edge-on as the Earth passes behind them: the Earth keeps its sunlight.':'No window: as the swarm closes the Earth goes dark and cold. (Drawn wider than it is, so it shows.)',7);},
      'Venus window':()=>{vwin=!vwin;kit.caption(vwin?'Venus gets a window too.':'Venus left in the swarm\'s shadow: it would freeze, its thick air falling as snow of carbon dioxide over centuries.',7);},
      'Colour the rings by year':()=>{byYear=!byYear;kit.caption(byYear?'Each collector coloured by the year it was built: blue the first, gold the last. Half of them are gold: the last nine months.':'',6);},
      'Orbits ×30':()=>{fast=fast===1?30:1;kit.caption(fast>1?'Thirty times faster: the inner rings overtake the outer, as Kepler\'s third law says (a period goes as the radius to the power 1.5).':'',6);},
      'A second shell (Matrioshka)':()=>{showM=!showM;kit.caption(showM?'A second shell at 1.6 AU catching the first one\'s 420 K heat and running on it, radiating at about 260 K: the idea of a Matrioshka brain.':'',8);},
      'Follow a collector':()=>{if(!stream.visible){kit.caption('Nothing is leaving Mercury now: move the year back.',5);return;}let bi=0,bf=2;for(let i=0;i<SN;i++){const f=((i/SN)+days/TRANSIT)%1;if(f<bf){bf=f;bi=i;}}followC=bi;
        kit.caption('A new collector leaves the foundry near Mercury on its own ion engine: two months of thrust, half a turn round the Sun, out to its ring.',8);}},
    filter:f=>filter(f==='ha'||f===true),
    labels(v){showLabels=v;},
    rows:()=>[{x:RINGS,z:PER,w:side,dpt:N},{x:r0,z:r1,w:BIG,dpt:SUNR}]};
  return RET;
}
