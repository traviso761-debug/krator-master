// ---------- the other foundries: the family this one belongs to ----------
// The industry doubles every nine months, and a foundry is built by a foundry: half of what each makes goes into the
// next one, a few kilometres off, and when that is finished it starts on another while the new one starts on its own.
// So round any foundry are its daughters and theirs, some working and some in every state of being built, and the
// number goes on doubling. Here that family is drawn as a tree from the page's year:
//   family()     who was started when, by whom, how long each took (seven to eleven months), and where it hangs
//   model()      one foundry, a piece at a time in the order it is built: spine, catcher, furnaces and mirrors, panels,
//                radiators, the wheel and the ring, the yard deck by deck, the lines, the platforms, the lights.
//                Each piece carries when it is fitted (aOrder); the material shows what is done, a faint outline of
//                what is not, and fresh metal glowing at the front where the work is
//   the nearest dozen are drawn whole; the rest are points of light, warm when working and blue when building
import {mkRng} from '../core/rng.js';

export function fleet(F){
  const {THREE,kit,frame,labels,card,pick,furn,CAT,mouthDir,NF,P,UP,AWAY,T,K}=F;
  const TAU=Math.PI*2,rnd=mkRng((K.seed||88)+3131),ticks=[];
  const STEEL=0x8a8c90,DARK=0x3a3a3c,GOLD=0xc8a040,WHITE=0xb8b8b4,PAINT=0xc8902c,ORANGE=0xd86a1c,PANEL=0x16224a,RAD=0x5a3028,DECK=0x6a6c70;

  // ---- the family ----
  const YCAP=6.6,CAP=1600,TD=0.75;
  const nodes=[{start:-1.15,dur:0.75,pos:new THREE.Vector3()}],lane=new THREE.Vector3(0.45,0.55,0.7).normalize();
  const place=(par,first)=>{if(first)return NF.clone();let best=null,bd=-1;for(let k=0;k<40;k++){const a=rnd()*TAU,b=(rnd()-0.5)*1.4,r=680+rnd()*420,v=new THREE.Vector3(Math.cos(a)*Math.cos(b)*r,Math.sin(b)*r*0.7,Math.sin(a)*Math.cos(b)*r).add(par);
      // keep out of the lane the collectors leave by
      if(v.length()<4000&&v.clone().normalize().dot(lane)>0.72)continue;let d=1e9;for(const n of nodes)d=Math.min(d,n.pos.distanceTo(v));if(d>bd){bd=d;best=v;}if(d>560)break;}return best;};
  for(let i=0;i<nodes.length&&nodes.length<CAP;i++){const n=nodes[i];let s=n.start+n.dur+rnd()*0.05;
    while(s<YCAP&&nodes.length<CAP){const dur=TD*(0.78+0.4*rnd());nodes.push({start:s,dur,pos:place(n.pos,i===0&&nodes.length===1),par:i});s+=dur+rnd()*0.05;}}
  const prog=(n,y)=>Math.max(0,Math.min(1,(y-n.start)/n.dur));
  const byNear=nodes.slice(1).sort((a,b)=>a.pos.length()-b.pos.length());

  // ---- one foundry, piece by piece ----
  const pieces=[];const at=(o,f)=>pieces.push([o,f]);const span=(a,b,n,f)=>{for(let i=0;i<n;i++)at(a+(b-a)*(i+0.5)/n,B=>f(B,i));};
  const lat1=new THREE.Vector3().crossVectors(mouthDir,new THREE.Vector3(0,0,1)).normalize(),lat2=new THREE.Vector3().crossVectors(mouthDir,lat1),cp=(d,r,a)=>CAT.clone().addScaledVector(mouthDir,d).addScaledVector(lat1,Math.cos(a)*r).addScaledVector(lat2,Math.sin(a)*r).toArray();
  const D=0.5,pa=(x,y,z)=>P(x,y,z).toArray();
  span(0,0.12,40,(B,i)=>{const x=-150+i*8,h=4;for(const [y,z] of [[-h,-h],[-h,h],[h,-h],[h,h]])B.beam([x,y,z],[x+8,y,z],0.5,STEEL);B.beam([x,-h,-h],[x+8,h,-h],0.25,STEEL).beam([x,-h,h],[x+8,h,h],0.25,STEEL).beam([x,-h,-h],[x+8,-h,h],0.25,STEEL);});
  at(0.125,B=>B.sphere(7,CAT.x,CAT.y,CAT.z,DARK,{seg:12}).box(14,14,14,-130,0,0,STEEL).cyl(10,10,30,14,-150,0,0,DARK,{rz:Math.PI/2}));
  span(0.13,0.16,8,(B,i)=>B.beam(cp(2,6,i/8*TAU),cp(60,52,i/8*TAU),0.6,STEEL));
  span(0.16,0.2,16,(B,i)=>{B.beam(cp(60,52,i/16*TAU),cp(60,52,(i+1)/16*TAU),0.9,STEEL);for(const d of [20,40])B.beam(cp(d,5+47*d/60,i/16*TAU),cp(d,5+47*d/60,(i+1)/16*TAU),0.3,0xb08050);B.beam(cp(4,5,i/16*TAU),cp(60,52,(i+0.5)/16*TAU),0.25,0xb08050);});
  furn.forEach((Fp,k)=>{at(0.21+k*0.05,B=>B.sphere(8,Fp.x,Fp.y,Fp.z,0x5a5250,{seg:16}).beam([Fp.x,0,0],[Fp.x,Fp.y,Fp.z],1.2,STEEL));
    span(0.215+k*0.05,0.26+k*0.05,12,(B,i)=>B.geom(new THREE.SphereGeometry(70,3,3,i/12*TAU,TAU/12,0,0.42),Fp.x,Fp.y,Fp.z+35,0xd0d8e0,{rx:-Math.PI/2}));});
  for(const s of [-1,1]){at(0.37,B=>B.beam([-10,s*6,0],[-10,s*72,0],0.8,STEEL));span(0.375,0.53,28,(B,i)=>{if(s>0&&i%2)return;const x=-80+(i%7)*20+10,y=s*(10+Math.floor(i/7)*15+7.5);B.box(19.4,0.4,14.4,x,y,-2,PANEL,{rx:Math.PI/2});});}
  for(const s of [-1,1])span(0.375,0.53,14,(B,i)=>{const x=-80+(i%7)*20+10,y=s*(10+(Math.floor(i/7)*2+1)*15+7.5);B.box(19.4,0.4,14.4,x,y,-2,PANEL,{rx:Math.PI/2});});
  for(const s of [-1,1]){at(0.54,B=>{for(const x of [-70,110])B.beam([x,s*5,-6],[x,s*111,-6],0.7,STEEL);});span(0.545,0.66,15,(B,i)=>B.box(19.6,0.6,70,-120+i*20,s*112,-10,RAD));}
  span(0.6,0.64,8,(B,i)=>B.geom(new THREE.TorusGeometry(22,2.4,6,6,TAU/8).rotateZ(i/8*TAU),-60,0,-58,WHITE).beam([-60,0,-58],[-60+Math.cos(i/8*TAU)*22,Math.sin(i/8*TAU)*22,-58],i%2?0.01:1,STEEL));
  span(0.64,0.67,8,(B,i)=>B.geom(new THREE.TorusGeometry(46,2.2,6,8,TAU/8).rotateZ(i/8*TAU).rotateY(Math.PI/2),110,0,0,0x9a9ca0));
  at(0.665,B=>{for(const x of [-140,-85,-25,35,95,150])B.beam(pa(x,-1,-62),[x-5,-5,4],1.6,STEEL);B.box(30,10,12,0,-12,0,0x6a6c70).box(24,13,13,25,-27,8,0x7a7c80);for(let i=0;i<6;i++)B.sphere(4,140+(i%3)*9,-22-Math.floor(i/3)*9,-18,0xe0e0d8,{seg:10});});
  // the yard: the deck goes down west to east, a plate at a time; then its fittings
  span(0.67,0.85,64,(B,i)=>{const gx=Math.floor(i/4),gz=i%4,c=P(-184+gx*23+11.5,-0.6,-65+gz*32.5+16.25);B.box(22.4,1.2,32,c.x,c.y,c.z,DECK,{rx:D});});
  [-46,-20,6,32].forEach((z,l)=>span(0.85+l*0.012,0.862+l*0.012,4,(B,i)=>{const c=P(-98+i*51+25.5,1.9,z);B.box(51,0.6,6.4,c.x,c.y,c.z,0x34363a,{rx:D});for(let k=0;k<3;k++){const a=P(-90+i*51+k*15,3,z-6.6),b=P(-90+i*51+k*15,3,z+6.6);B.box(1.6,4,1.6,a.x,a.y,a.z,ORANGE,{rx:D}).box(1.6,4,1.6,b.x,b.y,b.z,ORANGE,{rx:D});}}));
  span(0.9,0.93,4,(B,l)=>{const z=[-46,-20,6,32][l],c=P(-176,11,z),m=P(-140,4,z);B.sphere(4.4,c.x,c.y,c.z,0x5a4c44,{seg:10}).box(40,8,10,m.x,m.y,m.z,0x3f5c50,{rx:D});});
  span(0.93,0.96,5,(B,i)=>{const x=-96+i*48,c=P(x,-0.7,88),t=P(x+10,13,80);B.cyl(13,13,1.4,20,c.x,c.y,c.z,0x5a5c60,{rx:D}).box(3.4,26,3.4,t.x,t.y,t.z,ORANGE,{rx:D});});
  span(0.96,0.985,6,(B,i)=>{const c=P(i<3?140+i*13:-150,8,i<3?-30:-50+(i-3)*30);B.box(12,16,14,c.x,c.y,c.z,i<3?0x6a6c70:0x5a5250,{rx:D});});
  // merged, every vertex carrying its piece's order; and where each piece is, for the sparks at the front
  const pos=[],nor=[],col=[],ord=[],front=[];
  pieces.sort((a,b)=>a[0]-b[0]);for(const [o,f] of pieces){const B=kit.builder();f(B);let g=B.geo();if(g.index)g=g.toNonIndexed();const p=g.attributes.position,n=g.attributes.normal,c=g.attributes.color;g.computeBoundingBox();front.push([o,g.boundingBox.getCenter(new THREE.Vector3())]);
    for(let i=0;i<p.count;i++){pos.push(p.getX(i),p.getY(i),p.getZ(i));nor.push(n.getX(i),n.getY(i),n.getZ(i));c?col.push(c.getX(i),c.getY(i),c.getZ(i)):col.push(0.6,0.6,0.6);ord.push(o);}}
  const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));geo.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));geo.setAttribute('color',new THREE.Float32BufferAttribute(col,3));geo.setAttribute('aOrder',new THREE.Float32BufferAttribute(ord,1));geo.computeBoundingSphere();
  const staged=(m,ghost)=>{const u={value:0};m.onBeforeCompile=s=>{s.uniforms.uP=u;s.vertexShader=s.vertexShader.replace('#include <common>','#include <common>\nattribute float aOrder;varying float vO;').replace('#include <begin_vertex>','#include <begin_vertex>\nvO=aOrder;');
      s.fragmentShader=s.fragmentShader.replace('#include <common>','#include <common>\nuniform float uP;varying float vO;').replace('#include <color_fragment>','#include <color_fragment>\n'+(ghost?'if(vO<=uP)discard;':'if(vO>uP)discard;diffuseColor.rgb=mix(diffuseColor.rgb,vec3(2.2,1.5,0.8),smoothstep(uP-0.012,uP,vO)*step(uP,0.999));'));};
    m.customProgramCacheKey=()=>ghost?'fleet-ghost':'fleet-built';m.userData.uP=u;return m;};

  // ---- the near ones, whole ----
  const NS=12,slots=[];
  for(let k=0;k<NS;k++){const g=new THREE.Group();g.visible=false;frame.add(g);
    const built=new THREE.Mesh(geo,staged(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}),false));built.userData.info=card('sister');built.userData.k='next';g.add(built);pick.push(built);
    const ghost=new THREE.Mesh(geo,staged(new THREE.MeshBasicMaterial({color:0x6a9ad0,transparent:true,opacity:0.07,depthWrite:false}),true));ghost.userData.noWire=true;g.add(ghost);
    const lights=new THREE.Group();g.add(lights);for(const Fp of furn){const l=kit.glow(0xffc070,40,0.85);l.position.copy(Fp);lights.add(l);}for(let i=0;i<5;i++){const l=kit.glow(0xffd8a0,14,0.6);l.position.copy(P(-96+i*48,8,80));lights.add(l);}
    const sp=Array.from({length:7},()=>{const s=kit.glow(0xd8ecff,6,0);g.add(s);return s;});
    // what it launches, once it works: packs off its platforms, opening, away on their engines
    const nP=26,pp=new Float32Array(nP*3),pg=new THREE.BufferGeometry();pg.setAttribute('position',new THREE.BufferAttribute(pp,3));const stream=new THREE.Points(pg,new THREE.PointsMaterial({map:kit.soft,color:0xa8d0ff,size:5,sizeAttenuation:false,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));stream.frustumCulled=false;stream.userData.noWire=true;lights.add(stream);
    const tags=['sister','working'].map(c=>{const l=kit.label(card(c).name);labels.add(l);l.visible=false;return l;});
    slots.push({g,built,ghost,lights,sp,pp,pg,tags,node:null,p:0});}
  // ---- the rest, as lights ----
  const far=new THREE.Points(new THREE.BufferGeometry(),new THREE.PointsMaterial({map:kit.soft,size:6,sizeAttenuation:false,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));
  far.geometry.setAttribute('position',new THREE.BufferAttribute(new Float32Array(CAP*3),3));far.geometry.setAttribute('color',new THREE.BufferAttribute(new Float32Array(CAP*3),3));far.frustumCulled=false;far.userData.noWire=true;frame.add(far);

  let shownY=null;
  function setYear(y){shownY=y;const live=byNear.filter(n=>n.start<=y);
    slots.forEach((s,k)=>{const n=live[k];s.node=n||null;s.g.visible=!!n;s.tags.forEach(l=>l.visible=false);if(!n)return;s.p=prog(n,y);s.g.position.copy(n.pos);s.built.material.userData.uP.value=s.p;s.ghost.material.userData.uP.value=s.p;s.ghost.visible=s.p<1;s.lights.visible=s.p>=0.985;
      const l=s.tags[s.p<1?0:1];l.visible=true;l.position.copy(n.pos).add(new THREE.Vector3(0,190,0));});
    const fp=far.geometry.attributes.position.array,fc=far.geometry.attributes.color.array;let m=0;for(const n of live.slice(NS)){const p=prog(n,y),w=p>=1;fp.set(n.pos.toArray(),m*3);fc.set(w?[1,0.78,0.5]:[0.35+0.3*p,0.5+0.2*p,0.9],m*3);m++;}
    far.geometry.setDrawRange(0,m);far.geometry.attributes.position.needsUpdate=true;far.geometry.attributes.color.needsUpdate=true;}
  const v=new THREE.Vector3(),p0=[-96,-48,0,48,96].map(x=>P(x,2.5,88));
  ticks.push(t=>{if(shownY===null||Math.abs(T.year-shownY)>0.002)setYear(T.year);
    slots.forEach((s,k)=>{if(!s.node)return;
      // the work at the front: welders' sparks on the pieces being fitted
      if(s.p>0&&s.p<1){let lo=0,hi=front.length;while(lo<hi){const m=(lo+hi)>>1;if(front[m][0]<s.p-0.03)lo=m+1;else hi=m;}s.sp.forEach((g,i)=>{const j=Math.min(front.length-1,lo+((i*7+Math.floor(t*0.7+k))%Math.max(1,Math.round(front.length*0.03))));const f=front[j];if(f[0]>s.p){g.material.opacity=0;return;}g.position.copy(f[1]);g.material.opacity=Math.sin(t*19+i*5+k)>0.2?0.95:0;});}
      else s.sp.forEach(g=>g.material.opacity=0);
      if(s.p>=0.985){const pp=s.pp;for(let i=0;i<26;i++){const f=((t+i*3+k*7)%78),b=Math.max(0,f-6.5);v.copy(p0[i%5]).addScaledVector(UP,8.64+14.4*f).addScaledVector(AWAY,0.9*b*b);pp[i*3]=v.x;pp[i*3+1]=v.y;pp[i*3+2]=v.z;}s.pg.attributes.position.needsUpdate=true;}});});
  // where to look: the first one being built two years in, and the whole family at three and at six
  let at2=null,fy=2.2;for(const y of [2.2,2.6,1.8,3,1.5,3.4]){const near=byNear.filter(n=>n.start<=y).slice(0,NS),n=near.find(n=>prog(n,y)>0.4&&prog(n,y)<0.8);if(n){at2=n;fy=y;break;}}if(!at2){at2=byNear[0];fy=0;}
  return {tick:t=>{for(const f of ticks)f(t);},count:y=>nodes.filter(n=>n.start+n.dur<=y).length,focus:at2.pos,focusYear:fy};
}
