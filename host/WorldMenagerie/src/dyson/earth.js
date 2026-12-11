// ---------- the Earth's end of it: a receiver station in geostationary orbit, and a rectenna on the ground ----------
// Why two steps. The swarm is 0.4 to 1.6 AU from the Earth, and a beam spreads by its wavelength over its aperture:
// microwaves from there would need a transmitter thousands of kilometres across to land on a field, while a laser
// (about a micron) needs only some tens of metres. But laser light does not go through cloud. So the collectors aim
// lasers at receiver stations above the weather, 36,000 km up, whose cells are tuned to the laser's line; each station
// turns that into microwaves, which go through cloud and rain, and beams them down to a rectenna on the ground.
//   receiver   the station (ten metres a unit): the laser receiver facing the swarm, the converters, radiators edge-on to
//              the Sun, the kilometre-wide transmitter facing the Earth, the beam down to it; the Earth below (drawn at a
//              tenth of the distance and size, inside the far plane), the other stations along the geostationary ring
//   rectenna   the field (a metre a unit), at 40 north: rows of antenna mesh on posts tilted to the station, the land
//              under them still farmed and grazed, converter stations at the edge, the lines out, the pilot-beam mast
import {mkRng,smooth} from '../core/rng.js';
import {watts} from './growth.js';

const LOGV='#include <common>\n#include <logdepthbuf_pars_vertex>\n',LOGVM='\n#include <logdepthbuf_vertex>\n',LOGF='#include <logdepthbuf_pars_fragment>\n',LOGFM='\n#include <logdepthbuf_fragment>\n';
const STEEL=0x8a8c90,DARK=0x2c2c2e,GOLD=0xc8a040,WHITE=0xd8d8d4,PAINT=0xc8902c;

// value noise on a lattice, and its sum over octaves: the Earth's land, and its clouds
function noise3(seed){const h=(x,y,z)=>{const s=Math.sin(x*127.1+y*311.7+z*74.7+seed*13.3)*43758.5453;return s-Math.floor(s);};
  const f=t=>t*t*(3-2*t);
  const n=(x,y,z)=>{const xi=Math.floor(x),yi=Math.floor(y),zi=Math.floor(z),xf=f(x-xi),yf=f(y-yi),zf=f(z-zi);
    const l=(a,b,t)=>a+(b-a)*t;
    return l(l(l(h(xi,yi,zi),h(xi+1,yi,zi),xf),l(h(xi,yi+1,zi),h(xi+1,yi+1,zi),xf),yf),l(l(h(xi,yi,zi+1),h(xi+1,yi,zi+1),xf),l(h(xi,yi+1,zi+1),h(xi+1,yi+1,zi+1),xf),yf),zf);};
  return (x,y,z,o=5)=>{let s=0,a=0.5,fq=1;for(let i=0;i<o;i++){s+=a*n(x*fq,y*fq,z*fq);a*=0.5;fq*=2.03;}return s;};}

// ---------------------------------------------------------------------------------------------------------------
export function receiver(api,kit,K,G,sunDir){
  const {THREE,camera,animHooks}=api;
  const group=new THREE.Group();group.name='receiver';
  const rnd=mkRng(K.seed||36);
  const card=k=>({name:(K.names&&K.names[k])||k,info:(K.cards&&K.cards[k])||''});
  const pick=[],labels=new THREE.Group();
  // the frame: x along the spine, z toward the Sun (and the swarm, which is never more than 40 degrees from it), y across
  const Z=sunDir.clone().normalize(),X=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),Z).normalize(),Y=new THREE.Vector3().crossVectors(Z,X);
  const frame=new THREE.Group();frame.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(X,Y,Z));group.add(frame);frame.add(labels);frame.updateMatrixWorld(true);
  const add=(m,k)=>{if(k)m.userData.info=card(k);frame.add(m);pick.push(m);return m;};
  const lab=(t,x,y,z)=>{const l=kit.label(t);l.position.set(x,y,z);labels.add(l);return l;};
  const glowAt=(c,s,op,x,y,z)=>{const g=kit.glow(c,s,op);g.position.set(x,y,z);frame.add(g);return g;};

  // ---- the Earth: 36,000 km below, drawn at a tenth of the distance and size ----
  const dE=new THREE.Vector3(-0.15,-1,0.3).normalize(),ED=421640,ER=63710,EC=dE.clone().multiplyScalar(ED);
  const tex=(w,h,fn)=>{const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d'),im=g.createImageData(w,h);
    for(let j=0;j<h;j++){const la=(0.5-j/h)*Math.PI,cy=Math.sin(la),cr=Math.cos(la);for(let i=0;i<w;i++){const lo=i/w*Math.PI*2,o=(j*w+i)*4,c4=fn(cr*Math.cos(lo),cy,cr*Math.sin(lo),la);im.data.set(c4,o);}}
    g.putImageData(im,0,0);const t=new THREE.CanvasTexture(c);t.anisotropy=4;return t;};
  const nz=noise3(7),nc=noise3(19);
  const earthTex=tex(1024,512,(x,y,z,la)=>{const e=nz(x*2.2+5,y*2.2,z*2.2,6)+0.05*Math.cos(la*3);const ice=Math.abs(la)>1.2+0.08*nz(x*8,y*8,z*8,2);
    if(ice)return [232,238,244,255];
    if(e<0.53){const d=Math.min(1,(0.53-e)*6);return [Math.round(18+10*(1-d)),Math.round(52+40*(1-d)),Math.round(96+50*(1-d)),255];}
    const dry=Math.abs(la)<0.6&&nz(x*4+9,y*4,z*4,3)>0.52,hi=e>0.66;
    return hi?[120,110,92,255]:dry?[176,150,102,255]:[Math.round(60+30*(e-0.53)*4),Math.round(98-20*(e-0.53)*4),48,255];});
  const cloudTex=tex(1024,512,(x,y,z,la)=>{const c=nc(x*3,y*3,z*3,6)+0.12*Math.cos(la*6)*Math.cos(la);const a=Math.max(0,Math.min(1,(c-0.5)*3.2));return [255,255,255,Math.round(a*235)];});
  const earth=new THREE.Mesh(new THREE.SphereGeometry(ER,128,96),new THREE.MeshPhongMaterial({map:earthTex,specular:0x223344,shininess:18}));
  earth.position.copy(EC);earth.userData.info=card('earth');frame.add(earth);pick.push(earth);
  const clouds=new THREE.Mesh(new THREE.SphereGeometry(ER*1.008,96,72),new THREE.MeshLambertMaterial({map:cloudTex,transparent:true,depthWrite:false}));clouds.position.copy(EC);frame.add(clouds);
  const atmo=kit.glow(0x6aa0ff,ER*2.45,0.4);atmo.position.copy(EC);frame.add(atmo);
  // the Earth's spin axis, so that the ring of stations lies over its equator, and the ring itself
  const AX=new THREE.Vector3().crossVectors(dE,X).normalize(),T2=new THREE.Vector3().crossVectors(AX,dE).normalize();
  earth.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),AX);clouds.quaternion.copy(earth.quaternion);
  {const pts=[];for(let i=0;i<=360;i++){const a=i/360*Math.PI*2;pts.push(EC.clone().addScaledVector(dE,-ED*Math.cos(a)).addScaledVector(T2,ED*Math.sin(a)));}
    const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineDashedMaterial({color:0x8a9ab0,dashSize:6000,gapSize:9000,transparent:true,opacity:0.35}));
    l.computeLineDistances();l.userData.noWire=true;l.frustumCulled=false;frame.add(l);
    // the other stations along it: by the end there are thousands; a few are drawn
    const P=[];for(let k=1;k<36;k++){const a=k/36*Math.PI*2+(rnd()-0.5)*0.05;const p=EC.clone().addScaledVector(dE,-ED*Math.cos(a)).addScaledVector(T2,ED*Math.sin(a));P.push(p.x,p.y,p.z);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));
    var others=new THREE.Points(g,new THREE.PointsMaterial({map:kit.soft,color:0xffe8c8,size:7,sizeAttenuation:false,transparent:true,depthWrite:false}));others.frustumCulled=false;others.userData.noWire=true;frame.add(others);
    const p4=EC.clone().addScaledVector(dE,-ED*Math.cos(0.5)).addScaledVector(T2,ED*Math.sin(0.5));var othersLab=lab('Other receiver stations on the geostationary ring',p4.x,p4.y,p4.z);}
  // where the beam lands: a rectenna, five kilometres across (the glow is drawn far bigger than that)
  const spot=EC.clone().addScaledVector(dE,-ER*1.001);
  const spotG=glowAt(0x9fd0ff,2600,0.85,spot.x,spot.y,spot.z);const spotLab=lab('A rectenna, 5 km across',spot.x,spot.y+9000,spot.z);

  // ---- the station ----
  // the spine
  {const B=kit.builder(),h=3;for(const [y,z] of [[-h,-h],[-h,h],[h,-h],[h,h]])B.beam([-110,y,z],[90,y,z],0.5,STEEL);
    for(let x=-110;x<90;x+=8){B.beam([x,-h,-h],[x+8,h,-h],0.22,STEEL).beam([x,-h,h],[x+8,h,h],0.22,STEEL).beam([x,-h,-h],[x+8,-h,h],0.22,STEEL).beam([x,h,-h],[x+8,h,h],0.22,STEEL);}
    add(kit.mesh(B.geo()),'spine');}
  // the laser receiver: 700 m square of cells tuned to the lasers' line, facing the swarm; a filter on it turns the
  // rest of the sunlight away
  const PV={x:-60,z:10,s:70};
  {const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d');g.fillStyle='#24182e';g.fillRect(0,0,256,256);
    for(let i=0;i<16;i++)for(let j=0;j<16;j++){const v=30+Math.floor(rnd()*14);g.fillStyle='rgb('+(v+8)+','+(v-6)+','+(v+22)+')';g.fillRect(i*16+1,j*16+1,14,14);}
    const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(4,4);
    const m=new THREE.Mesh(new THREE.PlaneGeometry(PV.s,PV.s),new THREE.MeshLambertMaterial({map:t,color:0x6a5a7a,side:THREE.DoubleSide}));
    m.position.set(PV.x,0,PV.z);add(m,'cells');
    const B=kit.builder(),s=PV.s/2;for(const [a,b] of [[[-s,-s],[s,-s]],[[s,-s],[s,s]],[[s,s],[-s,s]],[[-s,s],[-s,-s]]])B.beam([PV.x+a[0],a[1],PV.z+0.5],[PV.x+b[0],b[1],PV.z+0.5],0.8,STEEL);
    for(const [x,y] of [[-s,-s],[s,-s],[s,s],[-s,s]])B.beam([PV.x+x,y,PV.z-0.5],[PV.x+x*0.2,0,0],0.5,STEEL);
    add(kit.mesh(B.geo()),'cells');lab('Laser receiver, 700 m',PV.x-30,s+12,PV.z);}
  // the lasers: in from the swarm, each from one of many collectors, spread over the cells (infrared: drawn, not seen)
  const LN=14,lPos=new Float32Array(LN*6),lCol=new Float32Array(LN*6),lG=new THREE.BufferGeometry();lG.setAttribute('position',new THREE.BufferAttribute(lPos,3));lG.setAttribute('color',new THREE.BufferAttribute(lCol,3));
  for(let i=0;i<LN;i++){const d=new THREE.Vector3((rnd()-0.5)*1.1,(rnd()-0.5)*1.1,1).normalize(),hx=PV.x+(rnd()-0.5)*PV.s*0.8,hy=(rnd()-0.5)*PV.s*0.8,hz=PV.z+0.3;
    lPos.set([hx+d.x*30000,hy+d.y*30000,hz+d.z*30000,hx,hy,hz],i*6);lCol.set([0.15,0.03,0.02,1,0.35,0.25],i*6);}
  const lasers=new THREE.LineSegments(lG,new THREE.LineBasicMaterial({vertexColors:true,transparent:true,opacity:0.7,blending:THREE.AdditiveBlending,depthWrite:false}));
  lasers.frustumCulled=false;lasers.userData.noWire=true;frame.add(lasers);
  const lHit=new THREE.Mesh(new THREE.CylinderGeometry(60,60,4000,8,1,true),new THREE.MeshBasicMaterial({visible:false}));lHit.position.set(PV.x,0,PV.z+2000);lHit.rotation.x=Math.PI/2;lHit.userData.info=card('lasers');lHit.userData.noWire=true;frame.add(lHit);pick.push(lHit);
  lab('Lasers from the swarm (infrared: drawn, not seen)',PV.x+20,30,PV.z+420);
  // the converters: direct current from the cells into microwaves, by magnetrons or solid-state amplifiers
  {const B=kit.builder();for(let i=0;i<8;i++)B.box(8,6,6,-18+i*9,-9,0,0x6a6c70).box(8,1,6,-18+i*9,-5.6,0,GOLD);
    for(let i=0;i<8;i++)B.beam([-18+i*9,-6,0],[-18+i*9,-3,0],0.6,STEEL);add(kit.mesh(B.geo()),'converters');lab('Converters',14,-22,0);}
  // the radiators: what is not turned into microwaves is heat (a fifth or so of what comes in); edge-on to the Sun
  {const B=kit.builder();for(const s of [-1,1]){B.box(150,0.6,46,10,s*58,-6,0x5a3028).beam([10,s*4,0],[10,s*35,-6],0.9,STEEL);}
    add(kit.mesh(B.geo(),kit.vmat({emissive:0x2a0804})),'radiators');lab('Radiators, edge-on to the Sun',10,82,-6);}
  // the transmitter: a kilometre-wide phased array facing the Earth, its face tiled with small antennas
  const TX=new THREE.Vector3(70,0,0).addScaledVector(dE,14);
  {const c=document.createElement('canvas');c.width=c.height=512;const g=c.getContext('2d');g.fillStyle='#6a6c70';g.fillRect(0,0,512,512);g.strokeStyle='#3a3c40';g.lineWidth=2;
    for(let j=0;j<24;j++)for(let i=0;i<24;i++){const x=i*22+(j%2)*11,y=j*19;g.beginPath();for(let k=0;k<6;k++){const a=k/6*Math.PI*2;g.lineTo(x+10*Math.cos(a),y+10*Math.sin(a));}g.closePath();g.stroke();}
    const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(3,3);
    const face=new THREE.Mesh(new THREE.CircleGeometry(50,72),new THREE.MeshPhongMaterial({map:t,specular:0x9a9ca0,shininess:40,side:THREE.DoubleSide}));
    face.position.copy(TX);face.quaternion.setFromUnitVectors(new THREE.Vector3(0,0,1),dE);add(face,'transmitter');
    const B=kit.builder(),q=face.quaternion,u=new THREE.Vector3(1,0,0).applyQuaternion(q),v=new THREE.Vector3(0,1,0).applyQuaternion(q);
    for(let i=0;i<12;i++){const a=i/12*Math.PI*2,r=TX.clone().addScaledVector(u,Math.cos(a)*50).addScaledVector(v,Math.sin(a)*50),back=TX.clone().addScaledVector(dE,-10);
      B.beam([r.x,r.y,r.z],[back.x,back.y,back.z],0.5,STEEL);const r2=TX.clone().addScaledVector(u,Math.cos(a+Math.PI/12)*50).addScaledVector(v,Math.sin(a+Math.PI/12)*50);B.beam([r.x,r.y,r.z],[r2.x,r2.y,r2.z],0.7,STEEL);}
    {const back=TX.clone().addScaledVector(dE,-10);B.beam([back.x,back.y,back.z],[60,0,0],1,STEEL);}
    add(kit.mesh(B.geo()),'transmitter');lab('Microwave transmitter, 1 km',TX.x+30,TX.y-60,TX.z);}
  // the beam down: 5.8 GHz, through cloud and rain; in fact unseen
  {const L=ED-ER-14,g=new THREE.CylinderGeometry(50,25,L,48,1,true);g.translate(0,-L/2,0);
    const m=new THREE.Mesh(g,new THREE.MeshBasicMaterial({color:0x9fd0ff,transparent:true,opacity:0.025,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));
    m.position.copy(TX);m.quaternion.setFromUnitVectors(new THREE.Vector3(0,-1,0),dE);m.userData.info=card('beamdown');m.userData.noWire=true;frame.add(m);pick.push(m);
    const p=TX.clone().addScaledVector(dE,900);lab('The beam down, 36,000 km',p.x+40,p.y,p.z);}
  // the crew's module and a tug: people come up a few times a year to mend what the robots cannot
  {const B=kit.builder();B.cyl(3,3,16,14,-20,12,-14,WHITE,{rz:Math.PI/2}).cyl(3,3,10,14,-6,12,-14,WHITE,{rz:Math.PI/2}).beam([-20,4,-3],[-20,10,-12],0.6,STEEL)
      .box(3,1.6,1.6,-34,12,-14,WHITE).cyl(0.7,0.9,1,8,-36,12,-14,DARK,{rz:Math.PI/2});
    add(kit.mesh(B.geo()),'hab');lab('Crew module and tug',-20,26,-14);for(let i=0;i<4;i++)glowAt(0xffe0b0,3,0.8,-26+i*6,15.2,-14);}
  const navs=[];for(const [x,y,z,c] of [[-110,0,4,0xff3020],[90,0,4,0x30ff60],[10,95,-6,0xff3020],[10,-95,-6,0x30ff60]])navs.push(glowAt(c,6,0,x,y,z));
  const puff=glowAt(0xe0e8ff,6,0,-112,0,-3);

  // ---- every frame ----
  let on=false,showLabels=true;const tmp=new THREE.Vector3();
  animHooks.push(now=>{if(!on)return;const t=now/1000,y=kit.T.year;
    earth.rotation.y=0;earth.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),AX);earth.rotateY(t*0.004);clouds.quaternion.copy(earth.quaternion);clouds.rotateY(t*0.0012);
    const nb=(t%1.5)<0.2?0.95:0;for(const g of navs)g.material.opacity=nb;puff.material.opacity=(t%11)<0.4?0.8:0;
    // until the swarm has power to spare for the Earth, the station is being readied: no lasers, no beam down
    const live=smooth(0,0.08,earthTake(G,y).share);lasers.material.opacity=0.7*live;spotG.material.opacity=0.85*live;
    labels.visible=showLabels;const near=camera.position.distanceTo(frame.getWorldPosition(tmp))<6000;for(const l of labels.children)if(l!==othersLab&&l!==spotLab)l.visible=near;spotLab.visible=!near||true;othersLab.visible=showLabels&&camera.position.distanceTo(frame.localToWorld(tmp.copy(EC)))<ED*1.8;});
  const lv=(t,c,d)=>{const T=frame.localToWorld(new THREE.Vector3(...t)),D=new THREE.Vector3(...c).normalize().applyQuaternion(frame.quaternion);
    return {stage:'receiver',tx:T.x,ty:T.y,tz:T.z,az:Math.atan2(D.z,D.x),el:Math.asin(D.y),d};};
  const views={'Receiver: the station':lv([0,0,0],[0.45,0.55,0.7],520),
    'Receiver: the transmitter and the Earth':lv([TX.x,TX.y,TX.z],[0.3-dE.x*0.6,0.3-dE.y*0.6,0.2-dE.z*0.6],260),
    'Receiver: the laser receiver':lv([PV.x,0,PV.z],[0.2,0.25,1],230),
    'Receiver: the Earth and the ring':lv([EC.x,EC.y,EC.z],[-dE.x+0.5,-dE.y,-dE.z+0.4],ED*1.9)};
  return {group,view:views['Receiver: the station'],views,
    get pick(){return pick;},
    active(v){on=v;},
    labels(v){showLabels=v;},
    rows:()=>[{x:ED,z:ER,w:LN,dpt:pick.length}]};
}

// ---------------------------------------------------------------------------------------------------------------
export function rectenna(api,kit,K,G){
  const {THREE,scene,camera,renderer,animHooks}=api;
  const group=new THREE.Group();group.name='rectenna';
  const rnd=mkRng(K.seed||40);
  const card=k=>({name:(K.names&&K.names[k])||k,info:(K.cards&&K.cards[k])||''});
  const pick=[],labels=new THREE.Group();group.add(labels);
  const add=(m,k)=>{if(k)m.userData.info=card(k);group.add(m);pick.push(m);return m;};
  const lab=(t,x,y,z)=>{const l=kit.label(t);l.material.fog=false;l.position.set(x,y,z);labels.add(l);return l;};
  const glowAt=(c,s,op,x,y,z)=>{const g=kit.glow(c,s,op);g.material.fog=false;g.position.set(x,y,z);group.add(g);return g;};

  // the station is due south, 44 degrees up (from 40 north); the field is an ellipse stretched north-south to match
  const EL=44*Math.PI/180,SRC=new THREE.Vector3(0,Math.sin(EL),Math.cos(EL)),AX=2500,AZ=3000;
  const inField=(x,z)=>(x*x)/(AX*AX)+(z*z)/(AZ*AZ);
  const ground=(x,z)=>14*Math.sin(x/2300+1)*Math.cos(z/1900)+7*Math.sin((x+z)/900)+3*Math.sin(x/310)*Math.sin(z/270);

  // ---- the sky, the Sun and the haze ----
  const skyU={uDay:{value:1},uRain:{value:0},uSun:{value:new THREE.Vector3(0,1,0)}};
  const sky=new THREE.Mesh(new THREE.SphereGeometry(90000,32,16),new THREE.ShaderMaterial({side:THREE.BackSide,depthWrite:false,fog:false,uniforms:skyU,
    vertexShader:LOGV+'varying vec3 vD;void main(){vD=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
    fragmentShader:LOGF+`varying vec3 vD;uniform float uDay;uniform float uRain;uniform vec3 uSun;
      float hs(vec3 p){return fract(sin(dot(p,vec3(12.9898,78.233,45.164)))*43758.5453);}
      void main(){float h=max(vD.y,0.);vec3 day=mix(vec3(0.78,0.85,0.92),vec3(0.27,0.47,0.78),pow(h,0.55));
        vec3 dusk=mix(vec3(0.95,0.6,0.35),vec3(0.18,0.22,0.42),pow(h,0.4));vec3 night=mix(vec3(0.05,0.07,0.12),vec3(0.01,0.015,0.04),pow(h,0.5));
        float sUp=uSun.y;vec3 c=sUp>0.?mix(dusk,day,smoothstep(0.,0.25,sUp)):mix(night,dusk,smoothstep(-0.12,0.,sUp));
        c+=vec3(1.,0.8,0.5)*pow(max(dot(vD,uSun),0.),40.)*0.5*smoothstep(-0.05,0.1,sUp);
        vec3 q=floor(vD*700.);float st=step(0.9985,hs(q))*(1.-smoothstep(-0.15,0.02,sUp))*step(0.,vD.y);c+=vec3(st);
        c=mix(c,vec3(0.42,0.45,0.48)*(0.15+0.85*uDay),uRain*0.92);if(vD.y<0.)c=mix(c,vec3(0.3,0.33,0.36)*(0.1+0.9*uDay),0.5);gl_FragColor=vec4(c,1.);`+LOGFM+'}'}));
  sky.renderOrder=-10;sky.userData.noWire=true;sky.frustumCulled=false;group.add(sky);
  const SUNV=new THREE.Vector3(-0.45,0.62,0.64).normalize();
  const sun=new THREE.DirectionalLight(0xfff4e0,2.1);sun.position.copy(SUNV).multiplyScalar(20000);group.add(sun,sun.target);
  const hemi=new THREE.HemisphereLight(0xa8c4e8,0x5a6040,0.85);group.add(hemi);
  const sunG=kit.glow(0xfffaf0,5000,1);sunG.material.fog=false;sunG.position.copy(SUNV).multiplyScalar(80000);group.add(sunG);
  const fog=new THREE.Fog(0xc7d9eb,2500,19500);

  // ---- the land: fields, hedges, lanes, a river and a village, painted on one texture ----
  const W=40000;
  const landTex=(()=>{const N=2048,c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d'),s=N/W,P=(x,z)=>[(x+W/2)*s,(z+W/2)*s];
    const cols=['#b8a55a','#c8b468','#6a8a3a','#5a7a32','#7a6a48','#8a9a50','#a89a5a','#4e6e2e'];
    g.fillStyle='#5a7a32';g.fillRect(0,0,N,N);
    // the fields: a grid turned a little, each a crop or a pasture
    const ang=0.21,ca=Math.cos(ang),sa=Math.sin(ang);g.save();g.translate(N/2,N/2);g.rotate(ang);
    // each block of the grid split into one to four fields of its own crop, strips one way or the other
    for(let i=-40;i<40;i++)for(let j=-40;j<40;j++){const x=i*460,z=j*420,n=1+Math.floor(rnd()*4),across=rnd()<0.5;let o=0;
      for(let k=0;k<n;k++){const f=k===n-1?1-o:(1-o)*(0.3+rnd()*0.5);g.fillStyle=cols[Math.floor(rnd()*cols.length)];
        const r=across?[x,z+o*420,460,f*420]:[x+o*460,z,f*460,420];g.fillRect(r[0]*s,r[1]*s,r[2]*s,r[3]*s);
        if(rnd()<0.5){g.fillStyle='rgba(0,0,0,0.06)';for(let q=0;q<6;q++)g.fillRect((r[0]+(across?0:q*r[2]/6))*s,(r[1]+(across?q*r[3]/6:0))*s,(across?r[2]:2)*s,(across?2:r[3])*s);}
        g.strokeStyle='#3a5226';g.lineWidth=1.4;g.strokeRect(r[0]*s,r[1]*s,r[2]*s,r[3]*s);o+=f;}
      if(rnd()<0.05){g.fillStyle='#3e5e2a';g.beginPath();g.ellipse((x+230)*s,(z+210)*s,(80+rnd()*120)*s,(60+rnd()*100)*s,rnd()*3,0,Math.PI*2);g.fill();}}
    g.restore();
    // the river, the lanes, the village
    g.strokeStyle='#3a5a78';g.lineWidth=7;g.beginPath();g.moveTo(...P(-20000,9000));g.bezierCurveTo(...P(-8000,5200),...P(-3000,12000),...P(6000,8200));g.bezierCurveTo(...P(12000,6000),...P(15000,11000),...P(20000,10000));g.stroke();
    g.strokeStyle='#8a8070';g.lineWidth=3;for(const l of [[[-20000,-3600],[20000,-3200]],[[-6500,-20000],[-5200,20000]],[[3600,-20000],[4200,-2000],[9000,20000]]]){g.beginPath();g.moveTo(...P(...l[0]));for(const p of l.slice(1))g.lineTo(...P(...p));g.stroke();}
    g.fillStyle='#8a8478';for(let i=0;i<60;i++){const [x,z]=P(-6800+rnd()*900,-3800+rnd()*700);g.fillRect(x,z,3,3);}
    // inside the fence the land is grazed: one pasture, a little paler
    g.fillStyle='rgba(120,150,70,0.55)';g.beginPath();g.ellipse(N/2,N/2,AX*1.07*s,AZ*1.07*s,0,0,Math.PI*2);g.fill();
    const t=new THREE.CanvasTexture(c);t.anisotropy=8;return t;})();
  {const g=new THREE.PlaneGeometry(W,W,220,220);g.rotateX(-Math.PI/2);const p=g.attributes.position;for(let i=0;i<p.count;i++)p.setY(i,ground(p.getX(i),p.getZ(i)));g.computeVertexNormals();
    const m=new THREE.Mesh(g,new THREE.MeshLambertMaterial({map:landTex}));m.userData.info=card('land');group.add(m);pick.push(m);var landM=m;}

  // ---- the rectenna: rows of antenna mesh on posts, each panel facing the station ----
  // A panel is a grid of dipoles and diodes on a wire mesh that lets most of the sunlight through; rows run east-west,
  // twenty metres apart, with a lane north-south every 600 m.
  const PW=36,PH=9,ROW=20,LIFT=3.5,pos=[];
  for(let z=-AZ;z<=AZ;z+=ROW){const half=AX*Math.sqrt(Math.max(0,1-(z*z)/(AZ*AZ)));for(let x=-half+PW/2;x<=half-PW/2;x+=PW+4){if(Math.abs(((x%600)+600)%600-300)>286)continue;if(Math.abs(z)<14)continue;pos.push([x,z]);}}
  // the mesh: fine wire (a few centimetres) over the panel, the dipoles in rows, a frame round it; from far off a grey veil
  const meshTex=(()=>{const c=document.createElement('canvas');c.width=512;c.height=128;const g=c.getContext('2d');g.fillStyle='rgba(60,62,68,0.38)';g.fillRect(0,0,512,128);
    g.strokeStyle='rgba(40,42,46,0.9)';g.lineWidth=1;for(let i=0;i<=512;i+=4){g.beginPath();g.moveTo(i+0.5,0);g.lineTo(i+0.5,128);g.stroke();}for(let j=0;j<=128;j+=4){g.beginPath();g.moveTo(0,j+0.5);g.lineTo(512,j+0.5);g.stroke();}
    g.fillStyle='rgba(150,150,156,1)';for(let j=8;j<128;j+=16)for(let i=4;i<512;i+=16)g.fillRect(i,j,9,2);
    g.fillStyle='rgba(30,32,36,1)';g.fillRect(0,0,512,5);g.fillRect(0,123,512,5);g.fillRect(0,0,5,128);g.fillRect(507,0,5,128);
    const t=new THREE.CanvasTexture(c);t.anisotropy=8;return t;})();
  const panGeo=new THREE.PlaneGeometry(PW,PH);
  const pan=new THREE.InstancedMesh(panGeo,new THREE.MeshLambertMaterial({map:meshTex,transparent:true,depthWrite:false,side:THREE.DoubleSide,color:0xb0b2b8}),pos.length);
  const post=new THREE.InstancedMesh(new THREE.BoxGeometry(0.3,1,0.3),new THREE.MeshLambertMaterial({color:STEEL}),pos.length*2);
  function layPanels(el,kz){const m=new THREE.Matrix4(),q=new THREE.Quaternion().setFromEuler(new THREE.Euler(-(Math.PI/2-el),0,0)),one=new THREE.Vector3(1,1,1),v=new THREE.Vector3(),s=new THREE.Vector3();
    pos.forEach(([x,z0],i)=>{const z=z0*kz,y=ground(x,z)+LIFT+PH/2*Math.sin(el);v.set(x,y,z);m.compose(v,q,one);pan.setMatrixAt(i,m);
      for(const k of [0,1]){const px=x+(k?PW/2-1:-PW/2+1),gy=ground(px,z),h=y-gy;v.set(px,gy+h/2,z);s.set(1,h,1);m.compose(v,new THREE.Quaternion(),s);post.setMatrixAt(i*2+k,m);}});
    pan.instanceMatrix.needsUpdate=true;post.instanceMatrix.needsUpdate=true;}
  layPanels(EL,1);
  add(pan,'panels');add(post,'panels');
  lab('The rectenna: '+(2*AX/1000).toFixed(0)+' by '+(2*AZ/1000).toFixed(0)+' km',0,ground(0,-AZ*0.6)+160,-AZ*0.6);

  // ---- the pilot-beam mast at the middle: the station aims by it, and without it the beam spreads out ----
  {const y=ground(0,0),B=kit.builder();B.cyl(1.2,2.4,40,8,0,y+20,0,0xd8d8d0).box(6,4,6,0,y+41,0,0x8a8c90);
    const d=SRC,dish=new THREE.SphereGeometry(4,20,4,0,Math.PI*2,0,0.6),q=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,-1,0),d),e=new THREE.Euler().setFromQuaternion(q);
    B.geom(dish,d.x*4,y+45+d.y*4,d.z*4,0xe8e8e0,{rx:e.x,ry:e.y,rz:e.z});
    add(kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide})),'pilot');lab('Pilot-beam mast',0,y+80,0);}
  const pilotG=glowAt(0xff3020,12,0,0,ground(0,0)+44,0);

  // ---- the beam: a column from the sky, densest at the middle (it would not be seen) ----
  {const L=40000,g=new THREE.CylinderGeometry(AX*0.95,AX*0.95,L,64,1,true);g.translate(0,L/2,0);
    const mat=new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,fog:false,uniforms:{uOp:{value:0.04}},
      vertexShader:LOGV+'varying float vH;void main(){vH=position.y/40000.;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
      fragmentShader:LOGF+'varying float vH;uniform float uOp;void main(){gl_FragColor=vec4(vec3(0.55,0.75,1.)*uOp*(1.-vH)*(1.-vH),1.);'+LOGFM+'}'});
    const m=new THREE.Mesh(g,mat);m.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),SRC);m.position.y=ground(0,0);m.userData.info=card('beam');m.userData.noWire=true;group.add(m);var beamMat=mat,beamMesh=m;}

  const nightLights=[];
  // ---- the converter stations round the edge, and the lines out ----
  const CS=[];for(let k=0;k<8;k++){const a=k/8*Math.PI*2+0.2;CS.push([Math.cos(a)*AX*1.05,Math.sin(a)*AZ*1.05,a]);}
  {const B=kit.builder();
    for(const [x,z,a] of CS){const y=ground(x,z),hd=-a;B.box(60,0.6,40,x,y+0.3,z,0x8a8680,{ry:hd}).box(36,12,18,x,y+6,z,0xb8b8b0,{ry:hd});
      for(let i=0;i<4;i++){const u=-20+i*12,c=Math.cos(hd),s=-Math.sin(hd);B.box(5,6,6,x+c*u+s*14,y+3,z-s*u+c*14,0x5a6058,{ry:hd}).cyl(0.4,0.4,5,6,x+c*u+s*14,y+8,z-s*u+c*14,0xc8c0a8);}}
    var convM=add(kit.mesh(B.geo()),'converter');}
  lab('Converter station',CS[1][0],ground(CS[1][0],CS[1][1])+70,CS[1][1]);
  // the HVDC lines: three trunks from the stations to the grid, pylon to pylon
  {const B=kit.builder(),lines=new THREE.Group(),lm=new THREE.LineBasicMaterial({color:0x2a2a2a});lines.userData.noWire=true;
    for(const k of [1,4,6]){const [x0,z0,a]=CS[k],P=[];for(let i=0;i<=40;i++){const r=i*420;const x=x0+Math.cos(a)*r,z=z0+Math.sin(a)*r;P.push([x,ground(x,z),z]);}
      for(const [x,y,z] of P)B.cyl(0.8,2.4,46,4,x,y+23,z,STEEL,{ry:-a}).box(1,1,18,x,y+44,z,STEEL,{ry:-a});
      for(const off of [-8,8])for(let i=1;i<P.length;i++){const p=P[i-1],q=P[i],g=[];const ox=Math.sin(a)*off,oz=-Math.cos(a)*off;
        for(let j=0;j<=10;j++){const f=j/10;g.push(new THREE.Vector3(p[0]+(q[0]-p[0])*f+ox,p[1]+(q[1]-p[1])*f+44-16*4*f*(1-f),p[2]+(q[2]-p[2])*f+oz));}
        lines.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(g),lm));}}
    var hvdcM=add(kit.mesh(B.geo()),'hvdc'),hvdcL=lines;group.add(lines);
    const [x,z,a]=CS[4];lab('HVDC line to the grid',x+Math.cos(a)*3000,ground(x,z)+120,z+Math.sin(a)*3000);}
  // the fence, and the control building at the south gate
  {const pts=[];for(let i=0;i<=240;i++){const a=i/240*Math.PI*2,x=Math.cos(a)*AX*1.1,z=Math.sin(a)*AZ*1.1;pts.push(new THREE.Vector3(x,ground(x,z)+2,z));}
    const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineBasicMaterial({color:0x5a5a58}));l.userData.noWire=true;group.add(l);var fenceL=l;
    const B=kit.builder(),x=300,z=AZ*1.16,y=ground(x,z);B.box(50,10,24,x,y+5,z,0xd0ccc0).box(50,1,24,x,y+10.5,z,0x6a6c70).box(40,0.3,30,x+60,y+0.2,z,0x5a5a58);
    for(let i=0;i<10;i++)B.box(4.5,1.4,2,x+44+(i%5)*5,y+0.9,z+(i<5?-6:6),[0xa83a2a,0x2a4a7a,0xd8d8d0,0x3a3a3a][i%4]);
    var ctrlM=add(kit.mesh(B.geo()),'control');lab('Control building',x,y+40,z);}
  // a village beyond the fence, for scale
  {const B=kit.builder();for(let i=0;i<70;i++){const x=-6800+rnd()*900,z=-3800+rnd()*700,y=ground(x,z),a=rnd()*3;
      B.box(10,6,8,x,y+3,z,[0xd8d0c0,0xc8b8a0,0xe0dcd0][i%3],{ry:a}).box(11,0.8,9,x,y+6.6,z,0x8a3a2a,{ry:a});}
    B.cyl(4,4,30,8,-6350,ground(-6350,-3450)+15,-3450,0xc8c0b0).cone(4.5,10,8,-6350,ground(-6350,-3450)+35,-3450,0x6a6c70);
    var villM=add(kit.mesh(B.geo()),'village');lab('Village',-6350,ground(-6350,-3450)+90,-3450);
    for(let i=0;i<40;i++){const x=-6800+rnd()*900,z=-3800+rnd()*700;nightLights.push(glowAt(0xffc880,18,0,x,ground(x,z)+4,z));}}
  for(const [x,z] of CS){nightLights.push(glowAt(0xfff0d0,60,0,x,ground(x,z)+14,z));}

  // ---- what lives under it: sheep, and a tractor in a lane ----
  const SN=600,sheepGeo=(()=>{const B=kit.builder();B.box(1.3,0.8,0.7,0,0.75,0,0xe8e4d8).box(0.4,0.4,0.35,0.8,0.95,0,0x2a2a28);for(const x of [-0.45,0.45])for(const z of [-0.22,0.22])B.box(0.12,0.4,0.12,x,0.2,z,0x2a2a28);return B.geo();})();
  const sheep=new THREE.InstancedMesh(sheepGeo,kit.vmat(),SN);sheep.instanceMatrix.setUsage(THREE.DynamicDrawUsage);add(sheep,'sheep');
  const flock=[];for(let f=0;f<12;f++){const a=rnd()*6.283,r=Math.sqrt(rnd())*0.85,cx=Math.cos(a)*AX*r,cz=Math.sin(a)*AZ*r;for(let i=0;i<SN/12;i++){const b=rnd()*6.283,d=Math.sqrt(rnd())*60;flock.push([cx+Math.cos(b)*d,cz+Math.sin(b)*d,rnd()*6.283,rnd()]);}}
  const tracGeo=(()=>{const B=kit.builder();B.box(4,2,2.4,0,1.8,0,0x2a6a3a).box(1.8,1.8,2,-0.8,3.6,0,GLASSC()).cyl(1.3,1.3,0.6,12,-1.2,1.3,1.3,DARK,{rx:Math.PI/2}).cyl(1.3,1.3,0.6,12,-1.2,1.3,-1.3,DARK,{rx:Math.PI/2})
    .cyl(0.7,0.7,0.5,10,1.4,0.7,1.2,DARK,{rx:Math.PI/2}).cyl(0.7,0.7,0.5,10,1.4,0.7,-1.2,DARK,{rx:Math.PI/2}).box(1.2,1,6,-3.4,0.8,0,0x8a6a3a);return B.geo();})();
  function GLASSC(){return 0x2a3a4a;}
  const tractor=kit.mesh(tracGeo);tractor.userData.info=card('tractor');group.add(tractor);pick.push(tractor);

  // ---- more round the field ----
  // a city at the end of a trunk line, seventeen kilometres off: its lights come on at dusk
  {const [x0,z0,a]=CS[4],cx=x0+Math.cos(a)*17500,cz=z0+Math.sin(a)*17500;for(let i=0;i<70;i++){const r=Math.sqrt(rnd())*1800,b=rnd()*6.283,x=cx+Math.cos(b)*r,z=cz+Math.sin(b)*r;nightLights.push(glowAt(i%9?0xffd8a0:0xfff4e0,i%9?70:140,0,x,ground(x,z)+10,z));}
    const B=kit.builder();for(let i=0;i<30;i++){const r=Math.sqrt(rnd())*1400,b=rnd()*6.283,x=cx+Math.cos(b)*r,z=cz+Math.sin(b)*r,h=20+rnd()*(r<500?120:40);B.box(40+rnd()*40,h,40+rnd()*40,x,ground(x,z)+h/2,z,[0xb8b4a8,0xa8a8b0,0xc8c0b0][i%3]);}
    add(kit.mesh(B.geo()),'city');lab(card('city').name,cx,ground(cx,cz)+400,cz);}
  // a hydrogen plant beside a converter station: power to fuel, for ships and planes and steel
  {const [x0,z0,a]=CS[6],x=x0+Math.cos(a)*260,z=z0+Math.sin(a)*260,y=ground(x,z),B=kit.builder();
    B.box(80,14,40,x,y+7,z,0xd8d8d0,{ry:-a});for(let i=0;i<4;i++)B.sphere(9,x-30+i*20,y+9,z+40,0xe8e8e0,{seg:16});B.cyl(1.5,1.5,30,8,x+40,y+15,z-14,0x8a8c90);
    add(kit.mesh(B.geo()),'hydrogen');lab(card('hydrogen').name,x,y+60,z);}
  // a maintenance robot running along a row, swapping failed diodes
  const robot=(()=>{const B=kit.builder();B.box(2,1.2,1.4,0,0.6,0,0xc8902c).box(0.3,1.6,0.3,0.5,1.6,0,0x8a8c90).box(0.8,0.4,0.6,0.5,2.4,0.3,0x2a2a2c);const m=kit.mesh(B.geo());m.userData.info=card('robot');group.add(m);pick.push(m);return m;})();
  const robotG=kit.glow(0xffb040,6,0.9);group.add(robotG);
  // aircraft routed round the beam (its edge is marked on their charts), and a skein of geese flying through it unharmed
  const plane=(()=>{const B=kit.builder();B.box(38,4,4,0,0,0,0xe8e8e8).box(4,1,34,2,0,0,0xd8d8d8).box(3,6,1,-17,3,0,0xd8d8d8).box(3,1,10,-17,1,0,0xd8d8d8);const m=kit.mesh(B.geo());m.userData.info=card('aircraft');group.add(m);pick.push(m);return m;})();
  const planeG=kit.glow(0xff3020,30,0.9);group.add(planeG);
  const GN=11,geese=new THREE.InstancedMesh((()=>{const B=kit.builder();B.box(0.9,0.2,0.25,0,0,0,0x5a5048).box(0.2,0.05,1.6,0,0.05,0,0x6a6058);return B.geo();})(),kit.vmat(),GN);geese.instanceMatrix.setUsage(THREE.DynamicDrawUsage);geese.userData.info=card('geese');group.add(geese);pick.push(geese);
  // a solar farm of the same average power, for comparison (shown at the desert site)
  const solarCmp=(()=>{const g=new THREE.Mesh(new THREE.PlaneGeometry(6300,6300).rotateX(-Math.PI/2),new THREE.MeshLambertMaterial({color:0x1a2a4a,polygonOffset:true,polygonOffsetFactor:-2}));g.position.set(9000,30,-1500);g.userData.info=card('solarcmp');g.visible=false;group.add(g);pick.push(g);
    const l=kit.label(card('solarcmp').name);l.position.set(9000,500,-1500);l.visible=false;labels.add(l);return {g,l};})();
  // the sites: farmland at 40° north (the page's), out at sea, in a desert, far north where the beam comes in low
  const paint=(base,f)=>{const N=1024,c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d');g.fillStyle=base;g.fillRect(0,0,N,N);f(g,N,N/W);const t=new THREE.CanvasTexture(c);t.anisotropy=8;return t;};
  const seaTex=paint('#2a5068',(g,N,s)=>{for(let i=0;i<5000;i++){g.fillStyle=rnd()<0.5?'rgba(255,255,255,0.06)':'rgba(0,20,40,0.08)';g.fillRect(rnd()*N,rnd()*N,4+rnd()*14,1.5);}
    g.fillStyle='#6a7a4a';g.fillRect(0,0,(W/2-6000)*s,N);g.fillStyle='#c8b888';g.fillRect((W/2-6000)*s-6,0,8,N);});
  const sandTex=paint('#d0b480',(g,N,s)=>{for(let i=0;i<260;i++){g.strokeStyle='rgba(150,110,60,0.25)';g.lineWidth=2+rnd()*4;g.beginPath();const x=rnd()*N,y=rnd()*N;g.moveTo(x,y);g.quadraticCurveTo(x+30,y-12,x+70+rnd()*60,y);g.stroke();}
    g.fillStyle='rgba(160,140,100,0.5)';g.beginPath();g.ellipse(N/2,N/2,AX*1.07*s,AZ*1.07*s,0,0,Math.PI*2);g.fill();});
  const tundraTex=paint('#6a7458',(g,N,s)=>{for(let i=0;i<1600;i++){g.fillStyle=['#5a6448','#7a8060','#4a5a40','#8a8a70','#3a5060'][i%5];g.beginPath();g.ellipse(rnd()*N,rnd()*N,4+rnd()*30,3+rnd()*20,rnd()*3,0,7);g.fill();}});
  const SITES=[{n:'farmland, 40° north',el:44,tex:landTex,life:true},{n:'at sea, 40° north',el:44,tex:seaTex,life:false},{n:'a desert, 28° north',el:57,tex:sandTex,life:false,solar:true},{n:'far north, 60° north',el:21,tex:tundraTex,life:true}];
  let site=0;
  function setSite(k){site=k;const S=SITES[k],el=S.el*Math.PI/180,kz=Math.sin(EL)/Math.sin(el);landM.material.map=S.tex;landM.material.needsUpdate=true;layPanels(el,kz);
    for(const o of [fenceL,convM,hvdcM,hvdcL,ctrlM])if(o)o.scale.z=kz;sheep.visible=tractor.visible=S.life;villM.visible=k!==1;solarCmp.g.visible=solarCmp.l.visible=!!S.solar;
    SRC.set(0,Math.sin(el),Math.cos(el));beamMesh.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),SRC);beamMesh.scale.z=kz;fieldKZ=kz;}
  let fieldKZ=1;

  // ---- rain: streaks round the camera, a cloud deck, the haze closing in; the beam goes on through it ----
  const RN=5000,rPos=new Float32Array(RN*6),rSeed=new Float32Array(RN*3),rG=new THREE.BufferGeometry();rG.setAttribute('position',new THREE.BufferAttribute(rPos,3));
  for(let i=0;i<RN;i++){rSeed[i*3]=rnd();rSeed[i*3+1]=rnd();rSeed[i*3+2]=rnd();}
  const rain=new THREE.LineSegments(rG,new THREE.LineBasicMaterial({color:0xb8c4d0,transparent:true,opacity:0.5,depthWrite:false}));rain.frustumCulled=false;rain.userData.noWire=true;rain.visible=false;group.add(rain);
  const deck=new THREE.Mesh(new THREE.PlaneGeometry(120000,120000).rotateX(Math.PI/2),new THREE.MeshBasicMaterial({color:0x5a6068,transparent:true,opacity:0,depthWrite:false,fog:false,side:THREE.DoubleSide}));
  deck.position.y=1600;deck.userData.noWire=true;group.add(deck);
  let rainOn=false,rainK=0,dayOn=false,hour=0,pilotOff=false,spread=0,landChart=false,power=2.0;
  const LAT=40*Math.PI/180,E_=new THREE.Vector3(1,0,0),S_=new THREE.Vector3(0,0,1),U_=new THREE.Vector3(0,1,0),SL=SUNV.clone();
  const fogDay=new THREE.Color(0xc7d9eb),fogRain=new THREE.Color(0x8a9098),fogNight=new THREE.Color(0x0a0e18),fc=new THREE.Color();
  const sayBtn=(from,to)=>{const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent===from||q.textContent===to);return b;};

  // ---- every frame ----
  let on=false,showLabels=true,prevBg=null,prevFog=null,prevTM=null,prevExp=1;
  const mm=new THREE.Matrix4(),qq=new THREE.Quaternion(),vv=new THREE.Vector3(),one=new THREE.Vector3(1,1,1),up=new THREE.Vector3(0,1,0);
  animHooks.push(now=>{if(!on)return;const t=now/1000,y=kit.T.year;
    sky.position.copy(camera.position);
    flock.forEach(([x,z,a,r],i)=>{const w=a+t*0.03*(r-0.5),px=x+Math.sin(t*0.02+r*9)*6,pz=z+Math.cos(t*0.017+r*7)*6;vv.set(px,ground(px,pz),pz);qq.setFromAxisAngle(up,w);mm.compose(vv,qq,one);sheep.setMatrixAt(i,mm);});
    sheep.instanceMatrix.needsUpdate=true;
    {const lane=-1500,z=ROW*Math.round(((t*4)%(2*AZ*0.8))/ROW)*0+(((t*4)%(2*AZ*0.8))-AZ*0.8);const x=lane+300;tractor.position.set(x,ground(x,z),z);tractor.rotation.y=-Math.PI/2;}
    const dt=lastT?Math.min(0.1,t-lastT):0;lastT=t;
    // the Sun: still (the page opens mid-afternoon), or a day in a minute
    if(dayOn){hour+=dt*2*Math.PI/60;}else hour=0;
    if(dayOn)SL.copy(S_).multiplyScalar(Math.sin(LAT)*Math.cos(hour)).addScaledVector(E_,-Math.sin(hour)).addScaledVector(U_,Math.cos(LAT)*Math.cos(hour)).normalize();else SL.copy(SUNV);
    const day=smooth(-0.1,0.12,SL.y);rainK+=((rainOn?1:0)-rainK)*Math.min(1,dt*0.8);
    sun.position.copy(SL).multiplyScalar(20000);sun.intensity=2.1*smooth(-0.02,0.1,SL.y)*(1-0.75*rainK);hemi.intensity=(0.06+0.79*day)*(1-0.35*rainK);
    sunG.position.copy(SL).multiplyScalar(80000);sunG.visible=SL.y>-0.03;sunG.material.opacity=1-rainK;
    skyU.uSun.value.copy(SL);skyU.uDay.value=day;skyU.uRain.value=rainK;deck.material.opacity=0.9*rainK;
    fc.copy(fogDay).lerp(fogRain,rainK).lerp(fogNight,1-day);fog.color.copy(fc);fog.near=2500-1200*rainK;fog.far=19500-6500*rainK;
    for(const g of nightLights)g.material.opacity=0.9*(1-day);
    // the rain: drops falling 9 m a second, in a box round the camera
    rain.visible=rainK>0.02;if(rain.visible){const c=camera.position;rain.material.opacity=0.5*rainK;
      for(let i=0;i<RN;i++){const x=c.x+(rSeed[i*3]-0.5)*400,z=c.z+(rSeed[i*3+1]-0.5)*400,yy=c.y-150+(((rSeed[i*3+2]*300-t*9*3)%300)+300)%300;rPos.set([x,yy,z,x+0.3,yy+2.2,z],i*6);}
      rG.attributes.position.needsUpdate=true;}
    // the beam, and what happens without the pilot: no focus, the power spread over a huge area, the field gets nothing
    spread+=((pilotOff?1:0)-spread)*Math.min(1,dt*0.7);
    const live=smooth(0,0.08,earthTake(G,y).share);
    beamMat.uniforms.uOp.value=0.04*live*(1-spread)*(1-spread);beamMesh.scale.set(1+40*spread,1,1+40*spread);
    power=2.0*live*(1-spread)*(1-0.07*rainK);
    pilotG.material.opacity=!pilotOff&&(t%2)<0.3?0.9:0;labels.visible=showLabels;
    // being built: the posts first, then the mesh, over the year and a half before the first rectennas carry power
    {const E=earthTake(G,y),b=smooth(E.y0-1.5,E.y0,y);pan.count=Math.round(pos.length*smooth(0.3,1,b));post.count=Math.round(pos.length*2*smooth(0,0.6,b));}
    // the robot, the aircraft, the geese
    {const row=Math.round(((t*0.02)%1)*10)*2-10,x=((t*2.5)%(2*AX*0.8))-AX*0.8,z=row*ROW*fieldKZ;robot.position.set(x,ground(x,z)+LIFT+PH*Math.sin(EL)+0.5,z);robotG.position.copy(robot.position).add(vv.set(0,2.8,0));}
    {const a=t*0.018,R=AX*2.4,x=Math.cos(a)*R,z=Math.sin(a)*AZ*fieldKZ*2.1;plane.position.set(x,3200,z);plane.rotation.y=-a-Math.PI;planeG.position.copy(plane.position);planeG.material.opacity=(t%1.2)<0.15?0.9:0.05;}
    {const f=((t*0.012)%1),cx=-AX*1.6+f*AX*3.2,cz=-AZ*0.4+f*AZ*0.8;for(let i=0;i<GN;i++){const k=(i+1)>>1,sgn=i%2?1:-1;vv.set(cx-k*6,ground(cx,cz)+70+Math.sin(t*5+i)*0.3,cz+sgn*k*5);qq.setFromAxisAngle(up,-0.25);mm.compose(vv,qq,one);geese.setMatrixAt(i,mm);}geese.instanceMatrix.needsUpdate=true;}});
  let lastT=0;

  const v=(tx,tz,az,el,d,dy=0)=>({stage:'rectenna',tx,ty:ground(tx,tz)+dy,tz,az,el,d});
  const views={'Rectenna: the field':v(0,0,0.9,0.38,9000),'Rectenna: under the panels':v(flock[0][0],flock[0][1],2.6,0.05,34,1.7),
    'Rectenna: a converter station':v(CS[1][0],CS[1][1],CS[1][2]+0.4,0.3,280),'Rectenna: from the village':v(-3800,-2000,3.4,0.12,3400,60)};
  return {group,view:views['Rectenna: the field'],views,
    get pick(){return pick;},
    active(a){on=a;
      if(a){prevBg=scene.background;prevFog=scene.fog;prevTM=renderer.toneMapping;prevExp=renderer.toneMappingExposure;scene.fog=fog;
        renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=K.exposure||0.95;}
      else if(prevTM!==null){scene.fog=prevFog;renderer.toneMapping=prevTM;renderer.toneMappingExposure=prevExp;prevTM=null;}},
    labels(a){showLabels=a;},
    numbers:{panels:pos.length,AX,AZ},
    get power(){return power;},get site(){return SITES[site].n;},get rain(){return rainOn;},get night(){return SL.y<0;},get pilotOff(){return pilotOff;},get landChart(){return landChart;},
    buttons:{
      'Pilot: cut':function(){pilotOff=!pilotOff;const b=sayBtn('Pilot: cut','Pilot: restore');if(b)b.textContent=pilotOff?'Pilot: restore':'Pilot: cut';
        if(kit.caption)kit.caption(pilotOff?'The pilot beam is cut. The station has nothing to phase its antennas by, so the beam loses its focus and spreads over hundreds of kilometres: too weak anywhere to harm anything, and the rectenna gets nothing.':'The pilot beam is back: the station locks on and the beam refocuses on the field.');},
      'Rain':function(){rainOn=!rainOn;const b=sayBtn('Rain','Clear');if(b)b.textContent=rainOn?'Clear':'Rain';
        if(kit.caption&&rainOn)kit.caption('A downpour. Laser light would stop at the cloud; microwaves at 5.8 GHz go through it, losing a few percent in heavy rain. This is why the lasers end in orbit, above the weather.');},
      'A day':function(){dayOn=!dayOn;const b=sayBtn('A day','Afternoon');if(b)b.textContent=dayOn?'Afternoon':'A day';
        if(kit.caption&&dayOn)kit.caption('A day in a minute. Sunset, night, sunrise: the beam does not change, because the swarm always has the Sun. Power at night, every night, is what a rectenna sells.');},
      'Site':function(){setSite((site+1)%SITES.length);const S=SITES[site];
        kit.caption(['The page\'s site: farmland at 40° north. The beam comes in at 44°.','Out at sea: a rectenna on floats, for a country with no land to spare. The mesh is open, so waves and fish go on under it.',
          'In a desert at 28° north, the beam steeper at 57°. Beside it, a solar farm of the same average power: 40 km², since the desert has night and the beam does not.','Far north at 60°: the beam comes in at 21°, so its footprint is stretched, and a field for the same power is twice as long north to south.'][site],9);},
      'Land per GW':function(){landChart=!landChart;const b=sayBtn('Land per GW','Beam strength');if(b)b.textContent=landChart?'Beam strength':'Land per GW';if(kit.redraw)kit.redraw();}},
    rows:()=>[{x:pos.length,z:AX,w:AZ,dpt:SN}]};
}

// ---------------------------------------------------------------------------------------------------------------
// What the Earth takes from the swarm, by year. The swarm spends nearly all its power on its own growth (beamed back to
// Mercury's works); the Earth's rectennas are built once it catches a million times what humanity uses, so that their
// share costs the growth nothing that shows, and over BUILD years they come to carry what humanity uses (held at
// today's 19 TW; it would grow)
export function earthTake(G,y,BUILD=7,SPARE=1e6){const y0=G.years+G.Td*Math.log2(SPARE*G.humanityW/G.sunW),y1=Math.min(G.years,y0+BUILD);
  const f=y<=y0?0:y>=y1?1:smooth(y0,y1,y);return {W:f*G.humanityW,share:f,y0,y1,rectennas:Math.round(f*G.humanityW/2e9)};}

// ---------------------------------------------------------------------------------------------------------------
// the grid: the Earth from space, a hundred kilometres a unit, its night side lit by its cities and, year by year, by
// the rectennas (a dot for every few), the stations on the geostationary ring above
export function grid(api,kit,K,G,sunDir){
  const {THREE,camera,animHooks}=api;
  const group=new THREE.Group();group.name='grid';
  const rnd=mkRng(K.seed||71);
  const card=k=>({name:(K.names&&K.names[k])||k,info:(K.cards&&K.cards[k])||''});
  const pick=[],labels=new THREE.Group();group.add(labels);
  const R=63.71,GEO=421.64;
  const nz=noise3(7);const land=(x,y,z)=>{const la=Math.asin(y);return Math.abs(la)<1.2&&nz(x*2.2+5,y*2.2,z*2.2,6)+0.05*Math.cos(la*3)>=0.53;};
  // the day map is the receiver's Earth, the night map its land dark and its cities lit
  const tex=(w,h,fn)=>{const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d'),im=g.createImageData(w,h);
    for(let j=0;j<h;j++){const la=(0.5-j/h)*Math.PI,cy=Math.sin(la),cr=Math.cos(la);for(let i=0;i<w;i++){const lo=i/w*Math.PI*2;im.data.set(fn(cr*Math.cos(lo),cy,cr*Math.sin(lo),la),(j*w+i)*4);}}
    g.putImageData(im,0,0);return c;};
  const dayC=tex(1024,512,(x,y,z,la)=>{if(Math.abs(la)>1.2+0.08*nz(x*8,y*8,z*8,2))return [232,238,244,255];const e=nz(x*2.2+5,y*2.2,z*2.2,6)+0.05*Math.cos(la*3);
    if(e<0.53){const d=Math.min(1,(0.53-e)*6);return [18+10*(1-d)|0,52+40*(1-d)|0,96+50*(1-d)|0,255];}return e>0.66?[120,110,92,255]:Math.abs(la)<0.6&&nz(x*4+9,y*4,z*4,3)>0.52?[176,150,102,255]:[60+120*(e-0.53)|0,98-80*(e-0.53)|0,48,255];});
  const nightC=tex(1024,512,(x,y,z,la)=>{const e=nz(x*2.2+5,y*2.2,z*2.2,6)+0.05*Math.cos(la*3);return e<0.53?[2,4,10,255]:[10,10,9,255];});
  {const g=nightC.getContext('2d');for(let i=0;i<26000;i++){const u=rnd()*2-1,lo=rnd()*Math.PI*2,la=Math.asin(u)*0.9,x=Math.cos(la)*Math.cos(lo),y=Math.sin(la),z=Math.cos(la)*Math.sin(lo);
      if(!land(x,y,z))continue;const w=Math.exp(-Math.pow((Math.abs(la)-0.7)/0.45,2))*(nz(x*9,y*9,z*9,3)>0.5?1:0.25);if(rnd()>w)continue;
      const px=lo/(Math.PI*2)*1024,py=(0.5-la/Math.PI)*512,b=0.4+0.6*rnd();g.fillStyle='rgba(255,'+(190+40*rnd()|0)+',110,'+b.toFixed(2)+')';g.fillRect(px,py,1+(rnd()<0.1?1:0),1);}}
  const T=c=>{const t=new THREE.CanvasTexture(c);t.anisotropy=4;return t;};
  const mat=new THREE.ShaderMaterial({uniforms:{uDay:{value:T(dayC)},uNight:{value:T(nightC)},uSun:{value:sunDir.clone().normalize()}},
    vertexShader:LOGV+'varying vec2 vUv;varying vec3 vN;void main(){vUv=uv;vN=normalize(mat3(modelMatrix)*normal);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
    fragmentShader:LOGF+`uniform sampler2D uDay;uniform sampler2D uNight;uniform vec3 uSun;varying vec2 vUv;varying vec3 vN;
      void main(){float l=dot(normalize(vN),uSun);vec3 d=texture2D(uDay,vUv).rgb*max(l,0.)*1.1;vec3 n=texture2D(uNight,vUv).rgb*1.4;
        gl_FragColor=vec4(mix(n,d,smoothstep(-0.12,0.08,l))+vec3(0.08,0.14,0.3)*pow(1.-max(dot(normalize(vN),normalize(cameraPosition-vec3(0.))),0.),3.)*0.6,1.);`+LOGFM+'}'});
  const earth=new THREE.Mesh(new THREE.SphereGeometry(R,128,96),mat);earth.userData.info=card('earth');group.add(earth);pick.push(earth);
  const atmo=kit.glow(0x6aa0ff,R*2.5,0.3);group.add(atmo);
  // the rectennas: where land is, between 50 south and 60 north, in the order they are built
  const NMAX=3200,rp=[];while(rp.length<NMAX){const u=rnd()*2-1,lo=rnd()*Math.PI*2,la=Math.asin(u);if(la<-0.87||la>1.05)continue;const x=Math.cos(la)*Math.cos(lo),y=Math.sin(la),z=Math.cos(la)*Math.sin(lo);
    if(!land(x,y,z))continue;rp.push(x*R*1.003,y*R*1.003,z*R*1.003);}
  const rg=new THREE.BufferGeometry();rg.setAttribute('position',new THREE.Float32BufferAttribute(rp,3));
  const rects=new THREE.Points(rg,new THREE.PointsMaterial({map:kit.soft,color:0x9fd8ff,size:5,sizeAttenuation:false,transparent:true,depthWrite:true,blending:THREE.AdditiveBlending}));
  rects.userData.noWire=true;rects.userData.info=card('rectennas');group.add(rects);pick.push(rects);
  // the ring of stations, and their beams down
  const AX=new THREE.Vector3(0,1,0);const SN=240,sp=[];for(let i=0;i<SN;i++){const a=i/SN*Math.PI*2;sp.push(Math.cos(a)*GEO,0,Math.sin(a)*GEO);}
  const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.Float32BufferAttribute(sp,3));
  const stations=new THREE.Points(sg,new THREE.PointsMaterial({map:kit.soft,color:0xffe8c8,size:4,sizeAttenuation:false,transparent:true,depthWrite:false}));stations.userData.noWire=true;stations.userData.info=card('ring');group.add(stations);pick.push(stations);
  {const pts=[];for(let i=0;i<=256;i++){const a=i/256*Math.PI*2;pts.push(new THREE.Vector3(Math.cos(a)*GEO,0,Math.sin(a)*GEO));}const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineBasicMaterial({color:0x6a7a90,transparent:true,opacity:0.35}));l.userData.noWire=true;group.add(l);}
  const BN=60,bp=new Float32Array(BN*6),bg=new THREE.BufferGeometry();bg.setAttribute('position',new THREE.BufferAttribute(bp,3));
  const downs=new THREE.LineSegments(bg,new THREE.LineBasicMaterial({color:0x9fd0ff,transparent:true,opacity:0.22,blending:THREE.AdditiveBlending,depthWrite:false}));downs.userData.noWire=true;downs.frustumCulled=false;group.add(downs);
  const bPick=[];for(let i=0;i<BN;i++)bPick.push(rnd());
  const labE=kit.label('The Earth at night');labels.add(labE);const labR=kit.label('Stations on the geostationary ring');labR.position.set(GEO*0.72,40,GEO*0.72);labels.add(labR);
  // the Earth turns once a day; on the page, once a minute
  let on=false,showLabels=true;const v=new THREE.Vector3(),w=new THREE.Vector3();
  animHooks.push(now=>{if(!on)return;const t=now/1000,y=kit.T.year,E=earthTake(G,y);
    const spin=t*2*Math.PI/60;earth.rotation.y=spin;rects.rotation.y=spin;stations.rotation.y=spin;downs.rotation.y=spin;
    const n=Math.min(NMAX,Math.round(NMAX*E.share));rg.setDrawRange(0,n);rects.visible=n>0;
    const live=Math.min(BN,Math.ceil(BN*E.share));for(let b=0;b<BN;b++){if(b>=live||n===0){bp.fill(0,b*6,b*6+6);continue;}const i=Math.floor(bPick[b]*n);v.set(rp[i*3],rp[i*3+1],rp[i*3+2]);
      // the station above it: on the ring, at its longitude (a rectenna away from the equator looks up at a slant)
      const a=Math.atan2(v.z,v.x);w.set(Math.cos(a)*GEO,0,Math.sin(a)*GEO);bp.set([w.x,w.y,w.z,v.x,v.y,v.z],b*6);}
    bg.attributes.position.needsUpdate=true;
    labE.position.set(0,-R*1.45,0);labels.visible=showLabels;});
  const s=sunDir.clone().normalize(),night=s.clone().negate();const side=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),s).normalize();
  const vw=(dir,d)=>{const D=dir.clone().normalize();return {stage:'grid',tx:0,ty:0,tz:0,az:Math.atan2(D.z,D.x),el:Math.asin(D.y),d};};
  const views={'The grid: the Earth at night':vw(night.clone().addScaledVector(side,0.55).add(new THREE.Vector3(0,0.35,0)),230),
    'The grid: the ring of stations':vw(night.clone().addScaledVector(side,1.2).add(new THREE.Vector3(0,0.9,0)),1300)};
  let heat=false;
  return {group,view:views['The grid: the Earth at night'],views,get pick(){return pick;},active(a){on=a;},labels(a){showLabels=a;},get heatChart(){return heat;},
    buttons:{'Heat budget':function(){heat=!heat;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Heat budget'||q.textContent==='Power chart');if(b)b.textContent=heat?'Power chart':'Heat budget';if(kit.redraw)kit.redraw();}},
    rows:()=>[{x:R,z:GEO,w:NMAX,dpt:BN}]};
}
