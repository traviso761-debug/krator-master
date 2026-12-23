// ---------- the things on the desk ----------
// A microscope, the open lab notebook, a mug of coffee and the ring it left, a magnifying glass, a rack of test tubes,
// a dropper, a spray bottle of water for the dishes, a sticky note, the wax pencil, and a stack of clean dishes.
// Real sizes in millimetres, times MM (13.3 m to the mm).
import {DESK_Y} from './islands.js';
import {MM,glass,shadowTexture} from './desk.js';
import {mkRng} from '../core/rng.js';
const TAU=Math.PI*2;
const HAND='"Segoe Print","Bradley Hand","Comic Sans MS",cursive';

export function props(api,D){const {THREE,scene,seed}=api,pick=D.pick,out={};
 const Y=DESK_Y;
 const put=(G,x,z,ry,title,text,shadowR)=>{G.position.set(x,Y,z);G.rotation.y=ry||0;scene.add(G);
  G.traverse(o=>{if(o.isMesh){o.castShadow=o.userData.noShadow?false:true;o.receiveShadow=true;pick(o,title,text);}});
  if(shadowR)D.footShadow(x,z,shadowR*.75,shadowR*.5,.35);return G;};
 const mesh=(geo,mat,x,y,z,rx,ry,rz)=>{const m=new THREE.Mesh(geo,mat);m.position.set(x||0,y||0,z||0);m.rotation.set(rx||0,ry||0,rz||0);return m;};
 const enamel=new THREE.MeshStandardMaterial({color:0xe9e4d6,roughness:.35}),black=new THREE.MeshStandardMaterial({color:0x1a1a1c,roughness:.45}),
  chrome=new THREE.MeshStandardMaterial({color:0xd8dadc,metalness:1,roughness:.18}),brass=new THREE.MeshStandardMaterial({color:0xb08a3c,metalness:.9,roughness:.3});

 // the microscope
 {const G=new THREE.Group(),m=x=>x*MM;
  G.add(mesh(new THREE.BoxGeometry(m(200),m(30),m(240)),enamel,0,m(15),0));
  G.add(mesh(new THREE.BoxGeometry(m(60),m(260),m(70)),enamel,0,m(160),-m(90),-.12,0,0));               // the arm
  G.add(mesh(new THREE.BoxGeometry(m(140),m(10),m(130)),black,0,m(135),m(10)));                          // the stage
  G.add(mesh(new THREE.BoxGeometry(m(80),m(2),m(26)),new THREE.MeshStandardMaterial({color:0xe0f0f0,transparent:true,opacity:.6,roughness:.05}),0,m(141),m(10)));   // a slide
  G.add(mesh(new THREE.CylinderGeometry(m(22),m(22),m(14),6),black,0,m(212),m(10)));                     // the nosepiece
  for(let k=0;k<4;k++){const a=k/4*TAU;G.add(mesh(new THREE.CylinderGeometry(m(6),m(8),m(36),12),chrome,Math.cos(a)*m(14),m(190),m(10)+Math.sin(a)*m(14),Math.sin(a)*.25,0,-Math.cos(a)*.25));}
  G.add(mesh(new THREE.CylinderGeometry(m(16),m(18),m(90),16),black,0,m(260),-m(10),-.5,0,0));           // the head
  for(const sx of [-1,1])G.add(mesh(new THREE.CylinderGeometry(m(11),m(11),m(70),16),black,sx*m(20),m(310),m(28),-.6,0,0));
  for(const sx of [-1,1])G.add(mesh(new THREE.CylinderGeometry(m(28),m(28),m(14),24),chrome,sx*m(42),m(95),-m(80),0,0,Math.PI/2));   // focus knobs
  G.add(mesh(new THREE.CylinderGeometry(m(20),m(20),m(10),20),new THREE.MeshBasicMaterial({color:0xfff6d8}),0,m(36),m(10)));          // the lamp in the foot
  put(G,-6300,-2550,.12,'The microscope',['For looking closer than the camera can: a palm\'s fronds are a fiftieth of a millimetre here.'],2000);}

 // the lab notebook, open, with the day's notes and a sketch of the eruption
 {const pw=148*MM,ph=210*MM,c=document.createElement('canvas');c.width=2048;c.height=1452;const g=c.getContext('2d'),R=mkRng(seed+51);g.scale(2,2);
  g.fillStyle='#f4efe1';g.fillRect(0,0,1024,726);g.strokeStyle='rgba(90,120,170,.35)';g.lineWidth=1.2;for(let y=70;y<726;y+=26){g.beginPath();g.moveTo(14,y);g.lineTo(498,y);g.moveTo(526,y);g.lineTo(1010,y);g.stroke();}
  g.strokeStyle='rgba(200,60,60,.4)';g.beginPath();g.moveTo(60,0);g.lineTo(60,726);g.moveTo(572,0);g.lineTo(572,726);g.stroke();
  const shade=g.createLinearGradient(470,0,554,0);shade.addColorStop(0,'rgba(0,0,0,0)');shade.addColorStop(.5,'rgba(0,0,0,.22)');shade.addColorStop(1,'rgba(0,0,0,0)');g.fillStyle=shade;g.fillRect(470,0,84,726);
  g.fillStyle='#1d2a5a';g.font=`25px ${HAND}`;
  const lines=['Day 41.','ISL-01  village up to 12 houses.','ISL-02  motu stable, lagoon clear.','ISL-03  mangroves spreading N.','ISL-05  burnt again (why?)','ISL-06  lid fogged - leave it.',
   'ISL-08  towers: jungle on all tops','ISL-09  more boulders exposed','ISL-10  bar holding, both sides wet','CONTROL  nothing (good)'];
  lines.forEach((l,i)=>g.fillText(l,72,64+i*26*1.0+(R()-.5)*3));
  g.font=`bold 24px ${HAND}`;g.fillText('ISL-07  ERUPTED  14:20 !!',584,64);g.font=`22px ${HAND}`;
  g.fillText('flow SE to the sea, steam',584,90);g.fillText('do NOT lift the lid on 11',584,116);
  // the sketch: a cone, its plume, the flow
  g.strokeStyle='#2a2a2a';g.lineWidth=2;g.beginPath();g.moveTo(640,560);g.quadraticCurveTo(740,380,770,330);g.lineTo(810,330);g.quadraticCurveTo(840,380,940,560);g.stroke();
  for(let k=0;k<7;k++){g.beginPath();g.arc(790+k*14+(R()-.5)*10,300-k*28,16+k*5,0,TAU);g.stroke();}
  g.strokeStyle='#8a2a1a';g.lineWidth=3;g.beginPath();g.moveTo(805,335);g.bezierCurveTo(830,420,880,470,900,560);g.stroke();
  g.strokeStyle='#2a2a2a';g.lineWidth=1.5;g.beginPath();g.moveTo(600,560);g.lineTo(990,560);g.stroke();
  for(let k=0;k<26;k++){const x=600+k*15;g.beginPath();g.moveTo(x,566);g.quadraticCurveTo(x+4,562,x+8,566);g.stroke();}
  const tex=new THREE.CanvasTexture(c);tex.anisotropy=8;
  const geo=new THREE.PlaneGeometry(pw*2,ph,48,1),p=geo.attributes.position;
  for(let i=0;i<p.count;i++){const x=p.getX(i)/pw;p.setZ(i,(Math.abs(x)<.06?-30*(1-Math.abs(x)/.06):0)+60*Math.pow(Math.min(1,Math.abs(x)),.5)*(1-Math.pow(Math.abs(x),6)));}
  geo.computeVertexNormals();
  const G=new THREE.Group(),pages=mesh(geo,new THREE.MeshStandardMaterial({map:tex,roughness:.9}),0,90,0,-Math.PI/2,0,0);G.add(pages);
  G.add(mesh(new THREE.BoxGeometry(pw*2+300,60,ph+300),new THREE.MeshStandardMaterial({color:0x22382a,roughness:.7}),0,30,0));
  G.add(mesh(new THREE.BoxGeometry(pw*2+100,50,ph+100),new THREE.MeshStandardMaterial({color:0xeee8d8,roughness:1}),0,62,0));
  put(G,600,4100,.06,'The lab notebook',['Day 41 of the cultures. Each dish gets a line; today the volcano took a page of its own.']);}

 // the mug of coffee, and the ring it left on the desk earlier
 {const G=new THREE.Group(),r=40*MM,h=95*MM,t=4*MM;
  const prof=[new THREE.Vector2(0,0),new THREE.Vector2(r-6,0),new THREE.Vector2(r,10),new THREE.Vector2(r,h),new THREE.Vector2(r-t,h),new THREE.Vector2(r-t,t*2),new THREE.Vector2(0,t*2)];
  const cer=new THREE.MeshStandardMaterial({color:0xf0ece4,roughness:.25});G.add(mesh(new THREE.LatheGeometry(prof,40),cer));
  const handle=mesh(new THREE.TorusGeometry(h*.26,6*MM,10,24,Math.PI*1.1),cer,r+h*.06,h*.5,0,0,0,-Math.PI*.55);G.add(handle);
  const cof=mesh(new THREE.CircleGeometry(r-t,40),new THREE.MeshStandardMaterial({color:0x2a160c,roughness:.08}),0,h*.82,0,-Math.PI/2,0,0);cof.userData.noShadow=true;G.add(cof);
  put(G,6300,3000,2.3,'A mug of coffee',['Gone cold. 80 mm across: a kilometre at the islands\' scale.'],r);
  const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d');g.strokeStyle='rgba(60,30,10,.35)';g.lineWidth=7;g.beginPath();g.arc(128,128,110,.3,TAU-.5);g.stroke();
  g.lineWidth=2;g.strokeStyle='rgba(60,30,10,.25)';g.beginPath();g.arc(131,126,104,0,TAU);g.stroke();
  const ring=mesh(new THREE.PlaneGeometry(r*2.2,r*2.2),new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(c),transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2}),5300,Y+.5,3900,-Math.PI/2,0,0);scene.add(ring);}

 // the magnifying glass, lying by the cay
 {const G=new THREE.Group(),r=45*MM;
  G.add(mesh(new THREE.TorusGeometry(r,4*MM,10,48),black,0,0,0,Math.PI/2,0,0));
  const lens=mesh(new THREE.SphereGeometry(r*3,32,16,0,TAU,0,.34),glass(THREE,.12,.5),0,-r*2.83,0);lens.userData.noShadow=true;G.add(lens);
  const lens2=lens.clone();lens2.rotation.x=Math.PI;lens2.position.y=r*2.83;G.add(lens2);
  G.add(mesh(new THREE.CylinderGeometry(9*MM,11*MM,110*MM,12),new THREE.MeshStandardMaterial({color:0x5a2e18,roughness:.5}),r+62*MM,0,0,0,0,Math.PI/2));
  G.add(mesh(new THREE.CylinderGeometry(10*MM,10*MM,14*MM,12),brass,r+10*MM,0,0,0,0,Math.PI/2));
  G.children.forEach(o=>o.position.y+=11*MM);G.rotation.z=.04;
  put(G,-4700,3500,-.4,'A magnifying glass',['Three times. Held over a dish, it brings an island down to the height of a plane.'],r);}

 // the rack of test tubes: seawater, sand, an algae culture, a fourth with nothing written on it
 {const G=new THREE.Group(),w=170*MM,d=50*MM,wood=new THREE.MeshStandardMaterial({color:0x8a6a44,roughness:.6});
  for(const [y,t] of [[8*MM,16*MM],[70*MM,10*MM]])G.add(mesh(new THREE.BoxGeometry(w,t,d),wood,0,y,0));
  for(const sx of [-1,1])G.add(mesh(new THREE.BoxGeometry(10*MM,80*MM,d),wood,sx*(w/2-5*MM),40*MM,0));
  const fills=[[0x3a7aa8,.7],[0xd8c8a0,.35],[0x3a7a3a,.6],[0x7aa8c8,.5],[0xe0e0d8,.2],[0x6a3a2a,.45]];
  fills.forEach(([col,f],k)=>{const x=-w/2+20*MM+k*26*MM,tr=8*MM,th=150*MM;
   const tube=mesh(new THREE.CylinderGeometry(tr,tr,th,16,1,true),glass(THREE,.15,.5),x,th/2+8*MM,0);tube.userData.noShadow=true;tube.renderOrder=3;G.add(tube);
   G.add(mesh(new THREE.SphereGeometry(tr,16,8,0,TAU,Math.PI/2,Math.PI/2),glass(THREE,.15,.5),x,8*MM,0));
   const liq=mesh(new THREE.CylinderGeometry(tr*.9,tr*.9,th*f,16),new THREE.MeshStandardMaterial({color:col,roughness:.2,transparent:true,opacity:.85}),x,th*f/2+8*MM,0);G.add(liq);
   G.add(mesh(new THREE.CylinderGeometry(tr*1.15,tr*1.05,14*MM,16),new THREE.MeshStandardMaterial({color:[0xc02a2a,0x2a6ac0,0xe0c020][k%3],roughness:.6}),x,th+12*MM,0));});
  put(G,3100,-3300,.1,'A rack of test tubes',['Seawater, sand, an algae culture, and three more whose labels have come off.'],w*.6);}

 // a dropper with its red bulb
 {const G=new THREE.Group(),L=140*MM;
  const tube=mesh(new THREE.CylinderGeometry(4*MM,1.5*MM,L,12),glass(THREE,.25,.6),0,5*MM,0,0,0,Math.PI/2);G.add(tube);
  G.add(mesh(new THREE.SphereGeometry(11*MM,16,12),new THREE.MeshStandardMaterial({color:0xa82020,roughness:.4}),-L/2-8*MM,10*MM,0,0,0,0));
  G.children[1].scale.set(1.5,.9,.9);
  put(G,4400,2550,-.3,'A dropper',['For topping the dishes up: one drop is a lagoon\'s worth of water here.']);}

 // the spray bottle of water, for keeping the cultures damp
 {const G=new THREE.Group(),r=30*MM,h=170*MM,pl=new THREE.MeshStandardMaterial({color:0xf2f4f4,roughness:.3,transparent:true,opacity:.75});
  G.add(mesh(new THREE.CylinderGeometry(r,r,h,24),pl,0,h/2,0));
  G.add(mesh(new THREE.CylinderGeometry(r*.96,r*.96,h*.55,24),new THREE.MeshStandardMaterial({color:0x9ac8e0,transparent:true,opacity:.5,roughness:.1}),0,h*.28,0));
  G.add(mesh(new THREE.CylinderGeometry(r*.5,r*.7,30*MM,16),new THREE.MeshStandardMaterial({color:0x2a6ac0,roughness:.4}),0,h+15*MM,0));
  G.add(mesh(new THREE.BoxGeometry(60*MM,28*MM,22*MM),new THREE.MeshStandardMaterial({color:0x2a6ac0,roughness:.4}),18*MM,h+42*MM,0));
  G.add(mesh(new THREE.BoxGeometry(10*MM,45*MM,16*MM),new THREE.MeshStandardMaterial({color:0x2a6ac0,roughness:.4}),18*MM,h+5*MM,0,0,0,.3));
  const c=document.createElement('canvas');c.width=256;c.height=128;const g=c.getContext('2d');g.fillStyle='#fff';g.fillRect(0,0,256,128);g.fillStyle='#1d2a5a';g.font=`bold 44px ${HAND}`;g.fillText('DI water',18,78);
  G.add(mesh(new THREE.CylinderGeometry(r*1.01,r*1.01,40*MM,24,1,true,-.7,1.4),new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(c),roughness:.8}),0,h*.62,0));
  put(G,7400,1500,-.9,'A spray bottle',['Distilled water, misted over the dishes morning and evening: it is all the rain the islands get.'],r);}

 // a sticky note, curling a little at its free edge
 {const s=76*MM,c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d');g.fillStyle='#f4e36a';g.fillRect(0,0,256,256);
  g.fillStyle='#22222a';g.font=`26px ${HAND}`;['ISL-07:','don\'t lift','the lid','- ash!!'].forEach((l,i)=>g.fillText(l,20,56+i*46));
  const geo=new THREE.PlaneGeometry(s,s,8,8),p=geo.attributes.position;for(let i=0;i<p.count;i++){const v=p.getY(i)/s+.5;p.setZ(i,v>.6?Math.pow((v-.6)/.4,2)*90:0);}geo.computeVertexNormals();
  const G=new THREE.Group();G.add(mesh(geo,new THREE.MeshStandardMaterial({map:new THREE.CanvasTexture(c),roughness:.9,side:THREE.DoubleSide}),0,3,0,-Math.PI/2,0,0));
  put(G,5700,-3250,.25,'A sticky note',['ISL-07: don\'t lift the lid - ash!! (The volcano has no lid. Someone wrote this in a hurry.)']);}

 // the wax pencil the labels were written with
 {const len=150*MM,r=4*MM,G=new THREE.Group(),B=new THREE.Group();B.position.y=r*.87;G.add(B);
  const body=new THREE.Mesh(new THREE.CylinderGeometry(r,r,len,6),new THREE.MeshStandardMaterial({color:0x2b3f8a,roughness:.55}));body.rotation.z=Math.PI/2;B.add(body);
  const paper=new THREE.Mesh(new THREE.CylinderGeometry(r*1.02,r*1.02,len*.3,6),new THREE.MeshStandardMaterial({color:0xe9e2cf,roughness:.9}));paper.rotation.z=Math.PI/2;paper.position.x=-len*.18;B.add(paper);
  const tip=new THREE.Mesh(new THREE.ConeGeometry(r*.9,r*3,6),new THREE.MeshStandardMaterial({color:0x1d2a5a,roughness:.4}));tip.rotation.z=-Math.PI/2;tip.position.x=len/2+r*1.5;B.add(tip);
  put(G,-2900,2700,.42,'A wax pencil',['Blue, for writing on glass and tape: 150 mm long, two kilometres at the islands\' scale.']);}

 // a stack of clean dishes and lids, waiting for the next culture
 {const r=440;for(let k=0;k<4;k++)D.lid(-6400+k*12,1400-k*9,r,10*MM,DESK_Y+8/2+k*150,true,'Clean dishes',false);
  D.footShadow(-6400,1400,r,90,.4);}
 return out;}
