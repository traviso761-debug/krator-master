// ---------- the foundry: where the slugs are caught and the collectors made ----------
// A world unit is ten metres. The foundry is where the drivers' slugs go: slugs fired from 78 degrees north at a little
// over escape speed are bent round by Mercury's gravity and all leave south of its orbit, so the foundry waits 97,000 km
// off Mercury, south of the plane and toward the Sun, and hangs there on the stream: the slugs' push on its catcher
// balances Mercury's pull on its half a million tonnes. It is three kilometres long, built along a truss with its frame
// turned so the Sun is always square to one side of it:
//   the catcher     a spinning cone of net, mouth to Mercury: the slugs come in at 1.3 km a second, slowed by the climb
//   the furnaces    three spheres, each at the focus of a mirror dish facing the Sun: the slugs re-melted
//   the film line   vacuum deposition (space is the vacuum): aluminium a few microns thick, onto a drum
//   the yard        the open factory floor: four assembly lines, their arms, and the launch platforms (yard.js)
//   the converter hall, the chip fab, the engine shop: on the spine, each with a belt down to the yard
//   the ring        where collectors that come home are taken apart for what is in them
//   the collectors  hexagons 300 m across: each turns its face to the Sun and drives itself out to its orbit on an ion
//                   engine run on its own power, with Mercury's waste oxygen for propellant
//   the panels      face the Sun; the radiators edge-on to it, so they see only the black sky
//   round it        the crew's wheel (spun for gravity) with a freighter from the Earth at its hub, the oxygen depot that
//                   fills the collectors' tanks, the chip fab, the dish to the Earth, a beam-test range where each new
//                   collector's emitter is tried on a rectenna, and the next foundry, half built, a few kilometres off
import {mkRng} from '../core/rng.js';
import {fittings} from './fittings.js';
import {yard} from './yard.js';

export function foundry(api,kit,K,G,sunDir){
  const {THREE,camera,animHooks,renderer}=api;
  const group=new THREE.Group();group.name='foundry';
  const rnd=mkRng(K.seed||88);
  const card=k=>({name:(K.names&&K.names[k])||k,info:(K.cards&&K.cards[k])||''});
  // the frame: x along the spine, z toward the Sun, y across
  const Z=sunDir.clone().normalize(),X=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),Z).normalize(),Y=new THREE.Vector3().crossVectors(Z,X);
  const frame=new THREE.Group();frame.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(X,Y,Z));group.add(frame);
  frame.updateMatrixWorld(true);
  const toLocal=v=>frame.worldToLocal(v.clone());
  const STEEL=0x8a8c90,DARK=0x2c2c2e,GOLD=0xc8a040,WHITE=0xacaca8,COPPER=0xb8703c,PAINT=0xc8902c;
  const pick=[],labels=new THREE.Group();frame.add(labels);
  const lab=(t,x,y,z)=>{const l=kit.label(t);l.position.set(x,y,z);labels.add(l);};
  const add=(m,k)=>{if(k){m.userData.info=card(k);m.userData.k=k;}frame.add(m);pick.push(m);return m;};
  const glowAt=(c,s,op,x,y,z)=>{const g=kit.glow(c,s,op);g.position.set(x,y,z);frame.add(g);return g;};

  // ---- Mercury, 97,000 km off: north of the foundry and away from the Sun, so seen gibbous ----
  // (a slug leaves on a path bent 61 degrees from its rail's heading: 29 degrees off Mercury's south pole, toward the Sun)
  // (drawn at a tenth of the distance and a tenth of the size, inside the camera's far plane: from here it looks the same)
  const MD0=K.mercuryD||9.7e6,MD=1e6,MR=244000*MD/MD0;
  const mDirW=new THREE.Vector3().addScaledVector(Y,Math.cos(29*Math.PI/180)).addScaledVector(Z,-Math.sin(29*Math.PI/180)).normalize();
  const merc=(()=>{const g=new THREE.SphereGeometry(MR,160,100),p=g.attributes.position,cc=new Float32Array(p.count*3);const cr=[];
    for(let i=0;i<500;i++){const u=rnd()*2-1,a=rnd()*6.283,s=Math.sqrt(1-u*u);cr.push([s*Math.cos(a),u,s*Math.sin(a),0.01+0.12*Math.pow(rnd(),3),rnd()]);}
    for(let i=0;i<p.count;i++){const x=p.getX(i)/MR,y=p.getY(i)/MR,z=p.getZ(i)/MR;let b=0.32+0.05*Math.sin(x*13+y*7)*Math.cos(z*11),f=0;
      for(const [cx,cy,cz,r,s] of cr){const d=Math.acos(Math.min(1,x*cx+y*cy+z*cz))/r;if(d<1.6){if(d<1)b-=0.05*(1-d*d);else b+=0.05*Math.exp(-((d-1)/0.15)*((d-1)/0.15));if(s>0.85)f=Math.max(f,(1-d/1.6)*0.6);}}
      const c=new THREE.Color(b,b*0.97,b*0.92).lerp(new THREE.Color(0.6,0.6,0.62),f);cc[i*3]=c.r;cc[i*3+1]=c.g;cc[i*3+2]=c.b;}
    g.setAttribute('color',new THREE.BufferAttribute(cc,3));const m=new THREE.Mesh(g,new THREE.MeshLambertMaterial({vertexColors:true}));
    m.position.copy(mDirW).multiplyScalar(MD);m.userData.info=card('mercury');m.userData.noWire=true;group.add(m);pick.push(m);return m;})();
  // the works on its surface: a scatter of lights along its day side's edge, the drivers' slugs rising from them
  const mL=toLocal(merc.position);

  // ---- the truss ----
  {const B=kit.builder();const x0=-150,x1=170,h=4;
    for(const [y,z] of [[-h,-h],[-h,h],[h,-h],[h,h]])B.beam([x0,y,z],[x1,y,z],0.5,STEEL);
    for(let x=x0;x<x1;x+=8){B.beam([x,-h,-h],[x+8,h,-h],0.25,STEEL).beam([x,-h,h],[x+8,h,h],0.25,STEEL).beam([x,-h,-h],[x+8,-h,h],0.25,STEEL).beam([x,h,-h],[x+8,h,h],0.25,STEEL);
      B.beam([x,-h,-h],[x,h,-h],0.25,STEEL).beam([x,-h,h],[x,h,h],0.25,STEEL);}
    add(kit.mesh(B.geo()),'truss');}

  // ---- the catcher ----
  const CAT=new THREE.Vector3(-185,0,0),mouthDir=mL.clone().sub(CAT).normalize();
  const catcher=new THREE.Group();catcher.position.copy(CAT);catcher.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),mouthDir);frame.add(catcher);
  const spin=new THREE.Group();catcher.add(spin);
  {const net=new THREE.Mesh(new THREE.CylinderGeometry(52,5,60,36,8,true),new THREE.MeshBasicMaterial({color:0xb08050,wireframe:true,transparent:true,opacity:0.55}));net.position.y=30;spin.add(net);
    const skin=new THREE.Mesh(new THREE.CylinderGeometry(51.5,5,60,36,1,true),new THREE.MeshLambertMaterial({color:0x6a5a48,transparent:true,opacity:0.18,side:THREE.DoubleSide,depthWrite:false}));skin.position.y=30;spin.add(skin);
    const B=kit.builder();B.torus(52,0.9,0,60,0,STEEL,{rx:Math.PI/2,ts:48}).cyl(7,7,14,16,0,0,0,DARK);
    for(let i=0;i<8;i++){const a=i/8*Math.PI*2;B.beam([Math.cos(a)*6,2,Math.sin(a)*6],[Math.cos(a)*52,60,Math.sin(a)*52],0.5,STEEL);}
    const rim=kit.mesh(B.geo());spin.add(rim);for(const o of [net,skin,rim])o.userData.info=card('catcher');pick.push(net,rim);}
  {const B=kit.builder();B.cyl(10,10,30,16,-150,0,0,DARK,{rz:Math.PI/2}).box(14,14,14,-130,0,0,STEEL);add(kit.mesh(B.geo()),'breaker');}
  lab('Catcher',CAT.x,60,0);

  // ---- the slug stream: coming in from Mercury, one a second, into the net ----
  // The last 30 km are drawn at the real speed (1.3 km/s: 130 units a second, a slug every 130 units): each a glint with a
  // short streak behind it, scattered by the rails' aim and converging on the mouth. Each hits the net with a brief
  // flash, slows down the cone to the apex in under a second, and drops into the breaker. Beyond, the stream back to
  // Mercury is a faint dashed line.
  const mouthW=CAT.clone().addScaledVector(mouthDir,60),apexW=CAT.clone().addScaledVector(mouthDir,4);
  const launchL=mL.clone().add(mouthW.clone().sub(mL).normalize().multiplyScalar(MR*1.002));
  const SPD=130,NA=24,RANGE=SPD*NA;
  const lat1=new THREE.Vector3().crossVectors(mouthDir,new THREE.Vector3(0,0,1)).normalize(),lat2=new THREE.Vector3().crossVectors(mouthDir,lat1);
  const hsh=i=>{const x=Math.sin(i*127.1+11.7)*43758.5453;return x-Math.floor(x);};
  const gPos=new Float32Array((NA+1)*3),gGeo=new THREE.BufferGeometry();gGeo.setAttribute('position',new THREE.BufferAttribute(gPos,3));
  const glints=new THREE.Points(gGeo,new THREE.PointsMaterial({map:kit.soft,color:0xfff0d8,size:6,sizeAttenuation:false,transparent:true,depthWrite:false}));
  glints.frustumCulled=false;glints.userData.noWire=true;frame.add(glints);
  const tPos=new Float32Array(NA*6),tCol=new Float32Array(NA*6),tGeo=new THREE.BufferGeometry();tGeo.setAttribute('position',new THREE.BufferAttribute(tPos,3));tGeo.setAttribute('color',new THREE.BufferAttribute(tCol,3));
  for(let i=0;i<NA;i++){tCol.set([0.9,0.8,0.65,0,0,0],i*6);}
  const trails=new THREE.LineSegments(tGeo,new THREE.LineBasicMaterial({vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));trails.frustumCulled=false;trails.userData.noWire=true;frame.add(trails);
  {const far=mouthW.clone().addScaledVector(mouthDir,RANGE);const l=new THREE.Line(new THREE.BufferGeometry().setFromPoints([far,launchL]),new THREE.LineDashedMaterial({color:0xc8b8a0,dashSize:900,gapSize:2600,transparent:true,opacity:0.35}));
    l.computeLineDistances();l.userData.noWire=true;l.frustumCulled=false;frame.add(l);}
  const hitFlash=kit.glow(0xfff0d0,14,0);frame.add(hitFlash);
  const slugAt=(id,dist,out)=>{const a=hsh(id)*6.283,r=Math.sqrt(hsh(id+0.5))*(28+dist*0.012);return out.copy(mouthW).addScaledVector(mouthDir,dist).addScaledVector(lat1,Math.cos(a)*r).addScaledVector(lat2,Math.sin(a)*r);};
  lab('Slugs coming in, a second apart',mouthW.x+mouthDir.x*700,mouthW.y+mouthDir.y*700+30,mouthW.z+mouthDir.z*700);

  // ---- the furnaces and their dishes ----
  const RING={x:110,r:46};
  const furn=[],furnG=[];
  {const B=kit.builder(),D=kit.builder();
    for(let k=0;k<3;k++){const a=k/3*Math.PI*2+0.5,F=new THREE.Vector3(-95+k*18,Math.cos(a)*22,Math.sin(a)*22*0.6-4);
      B.sphere(8,F.x,F.y,F.z,0x5a5250,{seg:20}).beam([F.x,0,0],[F.x,F.y,F.z],1.2,STEEL);furn.push(F);
      const R=70,dish=new THREE.SphereGeometry(R,36,6,0,Math.PI*2,0,0.42),axis=new THREE.Vector3(0,0,-1),O=F.clone().addScaledVector(axis,-R/2);
      D.geom(dish,O.x,O.y,O.z,0xd0d8e0,{rx:-Math.PI/2});
      for(let i=0;i<4;i++){const b=i/4*Math.PI*2;B.beam([F.x,F.y,F.z],[O.x+Math.cos(b)*R*0.4,O.y+Math.sin(b)*R*0.4,O.z-R*0.91],0.35,STEEL);}}
    add(kit.mesh(B.geo()),'furnace');
    const dm=kit.mesh(D.geo(),new THREE.MeshPhongMaterial({vertexColors:true,specular:0xffffff,shininess:160,side:THREE.DoubleSide}));add(dm,'dish');
    for(const F of furn){const g=kit.glow(0xffc070,40,0.9);g.position.copy(F);frame.add(g);const g2=kit.glow(0xff8030,90,0.35);g2.position.copy(F);frame.add(g2);furnG.push([g,g2]);}
    lab('Furnaces at the dishes\' focus',-77,48,-4);}

  // ---- the film line: a deposition chamber, the drum, the film running to the ring ----
  const filmTex=(()=>{const c=document.createElement('canvas');c.width=16;c.height=256;const g=c.getContext('2d');
    for(let y=0;y<256;y++){const v=180+40*Math.sin(y*0.4)+30*Math.sin(y*0.11);g.fillStyle='rgb('+v+','+(v+6)+','+(v+14)+')';g.fillRect(0,y,16,1);}
    const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(1,6);return t;})();
  {const B=kit.builder();B.box(80,14,14,-20,0,14,0x6a6c70).box(80,2,2,-20,8,14,GOLD).cyl(14,14,24,28,30,0,22,0xb8bcc4,{rx:Math.PI/2})
     .cyl(2,2,30,10,44,-12,22,STEEL,{rx:Math.PI/2}).cyl(2,2,30,10,60,12,22,STEEL,{rx:Math.PI/2});
    add(kit.mesh(B.geo()),'film');
    const film=new THREE.Mesh(new THREE.PlaneGeometry(52,22),new THREE.MeshPhongMaterial({map:filmTex,specular:0xffffff,shininess:120,side:THREE.DoubleSide}));
    film.position.set(58,0,22);film.rotation.set(0,0,0);film.userData.info=card('film');frame.add(film);pick.push(film);
    lab('Film line',-20,26,14);}

  // ---- along the spine: slugs from the catcher to the breaker and the furnaces; converters and frames from the line to the ring ----
  const SC=24,slugCarts=new THREE.InstancedMesh(new THREE.BoxGeometry(1.4,0.8,0.8),kit.vmat(),SC);slugCarts.instanceMatrix.setUsage(THREE.DynamicDrawUsage);slugCarts.frustumCulled=false;
  for(let i=0;i<SC;i++)slugCarts.setColorAt(i,new THREE.Color(0x4a4644));add(slugCarts,'breaker');
  {const B=kit.builder();B.beam([-170,-6,0],[-60,-6,0],0.4,STEEL).box(30,10,12,0,-12,0,0x6a6c70).box(30.6,1,12.6,0,-6.6,0,PAINT).box(2,6,6,0,-12,-8,GOLD);
    add(kit.mesh(B.geo()),'line');lab('Converter hall',0,-34,-8);}

  // ---- the overhaul ring: where collectors that come home are taken apart ----
const ring=new THREE.Group();ring.position.set(RING.x,0,0);frame.add(ring);
  {const B=kit.builder();B.torus(RING.r,2.2,0,0,0,0x9a9ca0,{ry:Math.PI/2,ts:64,rs:8});
    for(let i=0;i<6;i++){const a=i/6*Math.PI*2;B.beam([0,Math.cos(a)*5,Math.sin(a)*5],[0,Math.cos(a)*RING.r,Math.sin(a)*RING.r],0.8,STEEL);}
    for(let i=0;i<12;i++){const a=i/12*Math.PI*2,y=Math.cos(a)*RING.r,z=Math.sin(a)*RING.r;B.box(6,4,4,0,y,z,PAINT,{rx:a}).beam([0,y,z],[6,y*1.12,z*1.12],0.6,PAINT);}
    const m=kit.mesh(B.geo());m.userData.info=card('ring');ring.add(m);pick.push(m);lab('Overhaul ring',RING.x,RING.r+16,0);}
  // the arms: six on the ring, turning with it, each reaching out to an old collector and taking it apart
  const arms=[];
  {const seg=(l,c)=>{const B=kit.builder();B.box(l,1.4,1.4,l/2,0,0,c).sphere(1.3,0,0,0,DARK);return kit.mesh(B.geo());};
    for(let i=0;i<6;i++){const a=i/6*Math.PI*2+0.26,base=new THREE.Group();base.position.set(2,Math.cos(a)*RING.r,Math.sin(a)*RING.r);base.rotation.x=a;
      const s1=seg(16,PAINT),j=new THREE.Group(),s2=seg(12,WHITE);j.position.x=16;j.add(s2);s1.add(j);base.add(s1);ring.add(base);
      for(const o of [s1,s2])o.userData.info=card('ring');arms.push({s1,j,ph:i*1.3});}}

  // three on it now, each with fewer of its six panels left than the last, dull from years in the Sun
  {const B=kit.builder();for(let i=0;i<3;i++){const a=i/3*Math.PI*2+0.8,y=Math.cos(a)*RING.r,z=Math.sin(a)*RING.r,n=[5,3,2][i];B.geom(new THREE.CircleGeometry(15,n,0,n/3*Math.PI).rotateY(Math.PI/2),14,y,z,0x4a4844).geom(new THREE.CircleGeometry(15,n,0,n/3*Math.PI).rotateY(-Math.PI/2).rotateX(Math.PI*(1-n/3)+Math.PI),13.9,y,z,0x6a665e);
      for(let k=0;k<6;k++){const b=k/6*Math.PI*2;B.beam([13.8,y,z],[13.8,y+Math.sin(b)*15,z+Math.cos(b)*15],0.3,STEEL);}B.box(2,2.4,2.4,12.8,y,z,GOLD).beam([2,y,z],[12.6,y,z],1,PAINT);}
    const m=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}));m.userData.info=card('ring');ring.add(m);pick.push(m);}

  // ---- a collector, open (yard.js makes them, throws them and drives them off) ----
  const hex=(()=>{const B=kit.builder();B.geom(new THREE.CircleGeometry(15,6),0,0,0,0x1a2a5a).geom(new THREE.CircleGeometry(15,6).rotateY(Math.PI),0,0,-0.05,0xc8ccd4)
      .box(2.4,2.4,1.6,0,0,-0.9,GOLD);for(let i=0;i<6;i++){const a=i/6*Math.PI*2;B.beam([0,0,-0.2],[Math.cos(a)*15,Math.sin(a)*15,-0.2],0.25,STEEL);}return B.geo();})();

  // ---- panels and radiators ----
  {const P=kit.builder(),R=kit.builder();
    for(const s of [-1,1]){P.box(140,0.4,60,-10,s*40,-2,0x101a34,{rx:Math.PI/2}).beam([-10,s*6,0],[-10,s*70,0],0.8,STEEL);
      R.box(300,0.6,70,20,s*112,-10,0x5a3028).beam([20,s*6,0],[20,s*78,0],1,STEEL);}
    const pm=kit.mesh(P.geo(),new THREE.MeshPhongMaterial({vertexColors:true,specular:0x182030,shininess:30}));add(pm,'panels');
    const rm=kit.mesh(R.geo(),kit.vmat({emissive:0x2a0804}));add(rm,'radiators');lab('Radiators, edge-on to the Sun',20,150,-10);}

  // ---- tugs ----
  const TN=7,tugGeo=(()=>{const B=kit.builder();B.box(3,1.6,1.6,0,0,0,WHITE).cyl(0.7,0.9,1,8,-2,0,0,DARK,{rz:Math.PI/2}).box(0.6,3,0.2,0,0,0,0x101a34);return B.geo();})();
  const tugs=new THREE.InstancedMesh(tugGeo,kit.vmat(),TN);tugs.instanceMatrix.setUsage(THREE.DynamicDrawUsage);tugs.frustumCulled=false;tugs.userData.info=card('tug');frame.add(tugs);pick.push(tugs);
  const tugGlow=[];for(let i=0;i<TN;i++){const g=kit.glow(0x9fc8ff,6,0.9);frame.add(g);tugGlow.push(g);}

  // ---- the Sun ----
  const SUN_D=1.4e6,sw=2*SUN_D*Math.tan(0.0122);
  {const d=kit.glow(0xfffbf0,sw*1.5,1);d.position.copy(Z).multiplyScalar(SUN_D);group.add(d);const h=kit.glow(0xffe0b0,sw*8,0.3);h.position.copy(d.position);group.add(h);}

  // ---- the crew's wheel: 440 m across, two turns a minute for about the Earth's gravity at its rim; axis to the Sun ----
  const wheel=new THREE.Group();wheel.position.set(-60,0,-58);frame.add(wheel);
  {const B=kit.builder();B.torus(22,2.4,0,0,0,WHITE,{ts:64,rs:10});for(let i=0;i<4;i++){const a=i/4*Math.PI*2;B.beam([0,0,0],[Math.cos(a)*22,Math.sin(a)*22,0],1.1,STEEL);}
    B.cyl(3,3,8,16,0,0,0,STEEL,{rx:Math.PI/2});for(let i=0;i<24;i++){const a=i/24*Math.PI*2;B.box(1.4,1.4,1.2,Math.cos(a)*22,Math.sin(a)*22,2.5,0x3a4a5a,{rz:a});}
    const m=kit.mesh(B.geo());m.userData.info=card('crew');wheel.add(m);pick.push(m);
    for(let i=0;i<12;i++){const a=i/12*Math.PI*2,g=kit.glow(0xffe0b0,4,0.8);g.position.set(Math.cos(a)*22,Math.sin(a)*22,2.6);wheel.add(g);}
    const H=kit.builder();H.cyl(1.6,1.6,54,10,-60,0,-31,STEEL,{rx:Math.PI/2});add(kit.mesh(H.geo()),'crew');lab('Crew wheel',-60,30,-58);}
  // the freighter from the Earth, docked at the hub: chips, spares, people; it goes home with nothing but news
  {const B=kit.builder(),z0=-66;B.cyl(2.6,2.6,26,14,-60,0,z0-13,WHITE,{rx:Math.PI/2}).cyl(1.2,3.2,4,14,-60,0,z0-28,DARK,{rx:Math.PI/2});
    for(const s of [-1,1])B.sphere(3.4,-60+s*5.2,0,z0-18,0xc8c8c0,{seg:14}).box(0.3,9,6,-60+s*9,0,z0-6,0x101a34);
    add(kit.mesh(B.geo()),'freighter');lab('Freighter from the Earth',-60,-16,z0-20);}
  // the oxygen depot: Mercury's oxygen, come up liquid in the slugs, for the collectors' engines
  {const B=kit.builder();for(let i=0;i<6;i++){const x=140+(i%3)*9,y=-22-Math.floor(i/3)*9;B.sphere(4,x,y,-18,0xe0e0d8,{seg:16}).beam([x,y,-18],[x,-4,-4],0.4,STEEL);}
    {const a=new THREE.Vector3(124,4,12).applyEuler(new THREE.Euler(0.5,0,0)).add(new THREE.Vector3(-5,-92,88));B.beam([140,-31,-18],[a.x,a.y,a.z],0.9,WHITE);}B.box(20,2,22,149,-14,-18,0x5a3028);
    add(kit.mesh(B.geo()),'depot');lab('Oxygen depot',149,-44,-18);}
  // the chip fab: the converters' control chips, the one thing the first foundries had to have sent from the Earth
  {const B=kit.builder();B.box(30,10,12,55,-18,-24,0xd0d0c8).box(30,1,12,55,-12.6,-24,GOLD);for(let i=0;i<6;i++)B.box(0.4,14,10,42+i*5,-30,-24,0x5a3028);
    add(kit.mesh(B.geo()),'fab');lab('Chip fab',55,-42,-24);}
  // the dish to the Earth
  {const B=kit.builder();const d=new THREE.Vector3(0.5,0.35,0.8).normalize(),P=new THREE.Vector3(166,8,-10);
    const dish=new THREE.SphereGeometry(9,24,4,0,Math.PI*2,0,0.5);const q=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,-1,0),d),e=new THREE.Euler().setFromQuaternion(q);
    B.geom(dish,P.x+d.x*8.5,P.y+d.y*8.5,P.z+d.z*8.5,0xd8d8d0,{rx:e.x,ry:e.y,rz:e.z}).beam([P.x,P.y,P.z],[P.x+d.x*4,P.y+d.y*4,P.z+d.z*4],0.6,STEEL).beam([166,4,-4],[P.x,P.y,P.z],0.6,STEEL);
    const m=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}));add(m,'comms');}
  const partLabs=new THREE.Group();frame.add(partLabs);
  // the beam-test range: a finished collector held on a tether tries its emitter on a rectenna, then is let go
  const TC=new THREE.Vector3(235,-95,40),RX=new THREE.Vector3(330,-170,-20);
  {const t=new THREE.Mesh(hex,new THREE.MeshPhongMaterial({vertexColors:true,specular:0x8090b0,shininess:60,side:THREE.DoubleSide}));t.position.copy(TC);t.userData.info=card('beamtest');frame.add(t);pick.push(t);
    const r=new THREE.Mesh(new THREE.CircleGeometry(26,24),new THREE.MeshBasicMaterial({color:0x8a7a68,wireframe:true}));r.position.copy(RX);r.lookAt(frame.localToWorld(TC.clone()));r.userData.info=card('beamtest');frame.add(r);pick.push(r);
    const B=kit.builder();B.beam([RING.x,0,0],[TC.x,TC.y,TC.z-1],0.15,0x9a9ca0);add(kit.mesh(B.geo()),'beamtest');lab('Beam test',RX.x,RX.y+36,RX.z);
    // the collector's parts, on its back (away from the Sun): the converter at the hub, the emitter (a phased array of
    // small antennas, steering its beam with no moving parts), the ion engine and its oxygen, the spars
    const P=kit.builder(),{x,y,z}=TC;
    P.box(3,3,1.4,x,y,z-1.6,GOLD).cyl(5,5,0.3,24,x,y,z-2.6,0x3a3a44,{rx:Math.PI/2});
    for(let i=-4;i<=4;i+=1)for(let j=-4;j<=4;j+=1)if(i*i+j*j<=17)P.box(0.35,0.35,0.5,x+i*1.1,y+j*1.1,z-2.9,0xb8b8c0);
    P.sphere(1.6,x+5.5,y-5,z-1.8,0xd8d8d0,{seg:12}).cyl(0.5,0.8,2.2,10,x+7.5,y-6.5,z-1.8,0x5a5c66,{rz:-0.8});
    for(let i=0;i<6;i++){const a=i/6*Math.PI*2;P.beam([x,y,z-1],[x+Math.cos(a)*15,y+Math.sin(a)*15,z-0.2],0.18,STEEL);}
    const pm=kit.mesh(P.geo());pm.userData.info=card('collector');frame.add(pm);pick.push(pm);
    for(const [t,dx,dy,dz] of [['Film: aluminium and thin-film cells',-9,10,1],['Converter',2,2,-3],['Emitter',-3,-6,-4],['Ion engine and oxygen',8,-9,-3]]){
      const l=kit.label(t);l.position.set(x+dx,y+dy,z+dz);l.scale.multiplyScalar(0.8);partLabs.add(l);}}
  const beamMat=new THREE.LineBasicMaterial({color:0x9fd0ff,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false});
  {const L=new THREE.Line(new THREE.BufferGeometry().setFromPoints([TC.clone().add(new THREE.Vector3(0,0,-1)),RX]),beamMat);L.userData.noWire=true;frame.add(L);}
  const rxGlow=kit.glow(0x9fd0ff,30,0);rxGlow.position.copy(RX);frame.add(rxGlow);
  // the next foundry, a few kilometres off: half its spine, the first of its furnaces, tugs bringing it the parts
  const NF=new THREE.Vector3(-40,330,-260),sparks=[];
  {const B=kit.builder(),h=4,x0=NF.x-150,x1=NF.x+20;
    for(const [y,z] of [[-h,-h],[-h,h],[h,-h],[h,h]])B.beam([x0,NF.y+y,NF.z+z],[x1,NF.y+y,NF.z+z],0.5,STEEL);
    for(let x=x0;x<x1;x+=8)B.beam([x,NF.y-h,NF.z-h],[x+8,NF.y+h,NF.z-h],0.25,STEEL).beam([x,NF.y-h,NF.z+h],[x+8,NF.y+h,NF.z+h],0.25,STEEL);
    B.sphere(8,NF.x-95,NF.y+22,NF.z-4,0x5a5250,{seg:16}).beam([NF.x-95,NF.y,NF.z],[NF.x-95,NF.y+22,NF.z-4],1.2,STEEL).torus(46,2.2,NF.x+20,NF.y,NF.z,0x9a9ca0,{ry:Math.PI/2,ts:40,rs:6});
    for(let x=x1+4;x<x1+60;x+=14)B.box(6,6,6,x,NF.y-14,NF.z+8,0x8a8c90);
    add(kit.mesh(B.geo()),'next');lab('The next foundry, being built',NF.x-60,NF.y+60,NF.z);
    for(let i=0;i<5;i++){const g=kit.glow(0xc8e0ff,7,0);g.position.set(NF.x-140+i*36,NF.y+(i%2?4:-4),NF.z+4);frame.add(g);sparks.push(g);}}
  // detail on the works: the breaker's heat, the deposition sources in the film line, the slugs' pipe to the furnaces, nav lights
  {const B=kit.builder();for(let i=0;i<5;i++)B.box(0.3,12,10,-156+i*5,-12,0,0x5a3028);for(const F of furn)B.beam([-130,0,0],[F.x,F.y*0.4,F.z*0.4],0.5,0x6a6c70);add(kit.mesh(B.geo()),'breaker');
    glowAt(0xff7a30,20,0.5,-150,0,0);for(let i=0;i<4;i++){const g=glowAt(0xfff0c0,5,0,-150+(i-1.5)*3,(i%2?3:-3),5);sparks.push(g);}for(let i=0;i<3;i++)glowAt(0xc8e0ff,9,0.8,-45+i*20,0,21.5);}
  const navs=[];for(const [x,y,z,c] of [[-150,0,6,0xff3020],[170,0,6,0x30ff60],[20,112,25,0xff3020],[20,-112,25,0x30ff60]]){const g=kit.glow(c,6,0);g.position.set(x,y,z);frame.add(g);navs.push(g);}

  // ---- the trim stations on the stream: each slug is tracked by radar and nudged by an electric field as it passes ----
  const TRIM=[900,2200],trimGlow=[];
  {const qa=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,0,1),mouthDir),ea=new THREE.Euler().setFromQuaternion(qa);
    for(const D of TRIM){const P=mouthW.clone().addScaledVector(mouthDir,D),B=kit.builder(),r=46+D*0.012;
      B.torus(r,1.4,P.x,P.y,P.z,0x9a9ca0,{rx:ea.x,ry:ea.y,rz:ea.z,ts:48,rs:6});
      for(let i=0;i<4;i++){const a=i/4*Math.PI*2,o=P.clone().addScaledVector(lat1,Math.cos(a)*r).addScaledVector(lat2,Math.sin(a)*r);B.box(5,5,5,o.x,o.y,o.z,COPPER);}
      const hub=P.clone().addScaledVector(lat1,r+22);B.box(10,6,6,hub.x,hub.y,hub.z,WHITE).beam([hub.x,hub.y,hub.z],[P.x+lat1.x*r,P.y+lat1.y*r,P.z+lat1.z*r],0.8,STEEL);
      for(const s of [-1,1]){const w=hub.clone().addScaledVector(lat2,s*14);B.box(2,0.3,20,w.x,w.y,w.z,0x101a34,{rx:ea.x,ry:ea.y,rz:ea.z});}
      add(kit.mesh(B.geo()),'trim');const g=kit.glow(0x9fc8ff,r*1.4,0);g.position.copy(P);frame.add(g);trimGlow.push([g,D]);
      lab('Trim station, '+Math.round(D/100)+' km out',P.x+lat1.x*(r+30),P.y+lat1.y*(r+30)+20,P.z+lat1.z*(r+30));}}

  // ---- the Mercury shuttle: the crew's hopper, up from the works to a port on the spine and back ----
  const PORT=new THREE.Vector3(-110,10,0),shuttle=new THREE.Group(),shPlume=kit.glow(0xffd8b0,10,0);
  {const B=kit.builder();B.box(12,2,12,PORT.x,6,0,0x8a8c90).cyl(2.4,2.4,4,12,PORT.x,8.5,0,STEEL);add(kit.mesh(B.geo()),'shuttle');
    const H=kit.builder();H.cyl(0.4,0.46,1.6,16,0,1,0,WHITE).cone(0.4,0.6,16,0,2.1,0,WHITE).cyl(0.22,0.34,0.3,12,0,0.08,0,DARK);
    for(let k=0;k<4;k++){const a=k*Math.PI/2;H.beam([Math.cos(a)*0.4,0.6,Math.sin(a)*0.4],[Math.cos(a)*0.9,-0.12,Math.sin(a)*0.9],0.05,STEEL);}
    const m=kit.mesh(H.geo());m.rotation.x=Math.PI;m.position.y=2.6;m.userData.info=card('shuttle');shuttle.add(m);pick.push(m);shPlume.position.y=3.4;shuttle.add(shPlume);frame.add(shuttle);}

  // ---- the tug hangar: an open frame where the tugs are refuelled and mended ----
  const HGR=new THREE.Vector3(-125,52,38);
  {const B=kit.builder(),w=40,h=22,d=22,{x,y,z}=HGR;
    for(const sy of [-1,1])for(const sz of [-1,1])B.beam([x-w/2,y+sy*h/2,z+sz*d/2],[x+w/2,y+sy*h/2,z+sz*d/2],0.6,STEEL);
    for(const sx of [-1,0,1])for(const sy of [-1,1])B.beam([x+sx*w/2,y+sy*h/2,z-d/2],[x+sx*w/2,y+sy*h/2,z+d/2],0.6,STEEL);
    for(const sx of [-1,0,1])for(const sz of [-1,1])B.beam([x+sx*w/2,y-h/2,z+sz*d/2],[x+sx*w/2,y+h/2,z+sz*d/2],0.6,STEEL);
    B.box(w,0.4,d,x,y-h/2,z,0x5a5c60).box(3,1.6,1.6,x-8,y-2,z,WHITE).cyl(0.7,0.9,1,8,x-10,y-2,z,DARK,{rz:Math.PI/2}).box(6,6,6,x+10,y-7,z+5,0x8a8c90).sphere(2.4,x+12,y-6,z-6,0xd8d8d0,{seg:10});
    B.beam([x,y-h/2,z],[-125,4,0],0.8,STEEL);
    add(kit.mesh(B.geo()),'hangar');lab('Tug hangar',x,y+30,z);
    for(const sx of [-1,1])glowAt(0xfff0d0,14,0.6,x+sx*14,y+h/2-1,z);}

  // ---- more on the works ----
  // the tugs' paths, drawn faintly: each loops between the hangar, the ring and the catcher
  {const pts=[];for(let i=0;i<7;i++){const r=60+i*10;let prev=null;for(let s=0;s<=96;s++){const A=s/96*Math.PI*2;
      const v=new THREE.Vector3(-60+Math.cos(A)*r*1.4,Math.sin(A*1.3)*30+(i-3)*6,Math.sin(A)*r*0.4+12);if(prev)pts.push(prev,v);prev=v;}}
    const l=new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints(pts),new THREE.LineBasicMaterial({color:0x9fc8ff,transparent:true,opacity:0.13,depthWrite:false}));l.userData.noWire=true;frame.add(l);}
  // patches on the net, where worn panels were swapped: a different colour, a little brighter
  {const B=kit.builder();for(let i=0;i<9;i++){const a=rnd()*Math.PI*2,h=8+rnd()*46,r=5+(52-5)*h/60;B.box(5+rnd()*4,4+rnd()*3,0.3,Math.cos(a)*r,h,Math.sin(a)*r,0xc8b878,{ry:-a+Math.PI/2});}
    const m=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.7,side:THREE.DoubleSide}));m.userData.info=card('catcher');spin.add(m);}
  // an old first-generation collector, kept beyond the ring as a warning: dull, pitted by micrometeorites, a corner torn
  const TW=new THREE.Vector3(196,52,24);
  {const c=document.createElement('canvas');c.width=c.height=128;const g=c.getContext('2d');g.fillStyle='#2a2a30';g.fillRect(0,0,128,128);
    for(let i=0;i<260;i++){g.fillStyle=rnd()<0.5?'#8a8070':'#0a0a0a';g.beginPath();g.arc(rnd()*128,rnd()*128,0.5+rnd()*1.6,0,7);g.fill();}
    const geo=new THREE.CircleGeometry(15,6);const m=new THREE.Mesh(geo,new THREE.MeshLambertMaterial({map:new THREE.CanvasTexture(c),side:THREE.DoubleSide}));
    m.position.copy(TW);m.rotation.set(0.4,0.9,0.2);m.userData.info=card('wreck');m.userData.k='wreck';frame.add(m);pick.push(m);lab(card('wreck').name,TW.x,TW.y+22,TW.z);}
  // events: a slug that goes wide and the sweeper sent after it; a broken collector towed home; a solar storm
  const sweep={t:-1,g:kit.glow(0xffd090,8,0),tug:kit.glow(0x9fc8ff,10,0)};frame.add(sweep.g);frame.add(sweep.tug);
  const home={t:-1,m:new THREE.Mesh(hex,new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide})),tug:kit.glow(0x9fc8ff,10,0)};home.m.visible=false;frame.add(home.m,home.tug);
  let storm=-1,slow=1,tF=0,lastT=0,ir=false;const wheelLights=[];
  // the crew's shelter in the wheel's hub: lit red in a storm
  const shelter=kit.glow(0xff3020,26,0);frame.add(shelter);
  // the infrared view: everything by its temperature (rough): radiators and furnaces hot, the cells warm, the frame cold
  const IRC={radiators:0xff5a18,furnace:0xffe8a0,dish:0x3a0c08,breaker:0xffa040,panels:0xff7a28,collector:0xa83010,ring:0x401810,crew:0x9a3a14,next:0x301008,wreck:0x5a1a08,yard:0x200a04,melt:0x8a2a08,feed:0x281006,outfeed:0x281006,scrap:0x1c0a04,pack:0x7a2a0c,test:0x3a1408,shops:0x381408,reserve:0x100604,engines:0x4a1a08,barge:0x7a2a0c,press:0xff9a40,lines:0x481808,arm:0x7a2a0c,cart:0x8a3410,pad:0x38140a,stores:0x100604,slagnet:0x401408,rolls:0x281008,pod:0x9a3a14,spacewalk:0x9a3a14};
  const irMat={},irSave=new Map();
  function setIR(v){ir=v;frame.traverse(o=>{if(!o.isMesh||o.material.type==='SpriteMaterial'||(o.material.visible===false&&!irSave.has(o)))return;if(v){if(!irSave.has(o))irSave.set(o,o.material);const k=o.userData.k||((o.userData.info&&Object.keys(IRC).find(q=>card(q).name===o.userData.info.name))||'');
      const c=IRC[k]||0x0a0e1c;const mk=()=>new THREE.MeshBasicMaterial({color:c,side:THREE.DoubleSide,transparent:!!o.material.transparent,opacity:o.material.opacity});o.material=o.isInstancedMesh?mk():(irMat[c+':'+o.material.opacity]||(irMat[c+':'+o.material.opacity]=mk()));}else if(irSave.has(o))o.material=irSave.get(o);});
    if(!v)irSave.clear();}

  // ---- what is on it all (fittings.js), and the Sun's light on it ----
  const YD=yard({THREE,kit,frame,pick,lab,card,hex,NF,seed:K.seed||88});
  const FIT=fittings({THREE,kit,camera,group,frame,add,lab,card,glowAt,furn,RING,CAT,ring,wheel,spin,NF,HGR,sunDir:Z,K,pick});

  // ---- every frame ----
  const mm=new THREE.Matrix4(),qq=new THREE.Quaternion(),vv=new THREE.Vector3(),ss=new THREE.Vector3(),fz=new THREE.Vector3(0,0,1);
  const ringN=new THREE.Vector3(1,0,0);let on=false;const qFace=new THREE.Quaternion();          // a collector face-on to the Sun: its +z up the local z
  const tmp=new THREE.Vector3(),q2=new THREE.Quaternion();
  animHooks.push(now=>{if(!on)return;const dt=lastT?Math.min(0.1,now/1000-lastT):0;lastT=now/1000;tF+=dt*slow;const t=tF;
    // a furnace is tapped every forty seconds: its dish turned a little off the Sun, the focus going dim for a few seconds
    furnG.forEach(([g,g2],k)=>{const c=(t+k*13)%40,off=c<6?Math.sin(c/6*Math.PI):0;g.material.opacity=0.9*(1-0.85*off);g2.material.opacity=0.35*(1-0.85*off);});
    if(sweep.t>=0){sweep.t+=dt*slow;const s=sweep.t;const P=mouthW.clone().addScaledVector(mouthDir,400-s*60).addScaledVector(lat1,s*s*1.4);sweep.g.position.copy(P);sweep.g.material.opacity=s<20?0.9:0;
      const tg=Math.max(0,s-3)/17;sweep.tug.position.set(-118,30,18).lerp(sweep.g.position,Math.min(1,tg*1.05));sweep.tug.material.opacity=s<21?0.9:0;if(s>22)sweep.t=-1;}
    if(home.t>=0){home.t+=dt*slow;const f=Math.min(1,home.t/24);home.m.visible=true;home.m.position.set(RING.x+800*(1-f)*(1-f)+20,-300*(1-f)*(1-f)+40,200*(1-f)*(1-f));home.m.rotation.set(home.t*0.3,home.t*0.2,0.5);
      home.tug.position.copy(home.m.position).add(vv.set(-8,0,0));home.tug.material.opacity=0.9;if(home.t>28){home.t=-1;home.m.visible=false;home.tug.material.opacity=0;}}
    if(storm>=0){storm+=dt;shelter.position.set(-60,0,-58);shelter.material.opacity=storm<14?0.8*(0.6+0.4*Math.sin(storm*4)):0;if(storm>16)storm=-1;}
    FIT.tick(t);YD.tick(t);spin.rotation.y=t*0.05;ring.rotation.x=t*0.02;filmTex.offset.y=-t*0.25;
    // the incoming slugs: slug n reaches the mouth at time n seconds
    {const n0=Math.floor(t),fr=t-n0;
      for(let k=0;k<NA;k++){const id=n0+1+k,dist=(k+1-fr)*SPD;slugAt(id,dist,tmp);gPos[k*3]=tmp.x;gPos[k*3+1]=tmp.y;gPos[k*3+2]=tmp.z;
        tPos.set([tmp.x,tmp.y,tmp.z,tmp.x+mouthDir.x*22,tmp.y+mouthDir.y*22,tmp.z+mouthDir.z*22],k*6);}
      // the one that has just hit: down the cone, slowing to a stop at the apex in 0.9 s; a flash where it met the net
      const a=Math.min(1,fr/0.9),e=1-(1-a)*(1-a);slugAt(n0,0,tmp);const hit=tmp.clone();tmp.lerp(apexW,e);gPos[NA*3]=tmp.x;gPos[NA*3+1]=tmp.y;gPos[NA*3+2]=tmp.z;
      hitFlash.position.copy(hit);hitFlash.material.opacity=fr<0.18?0.9*(1-fr/0.18):0;hitFlash.scale.setScalar(10+30*fr);}
    gGeo.attributes.position.needsUpdate=true;tGeo.attributes.position.needsUpdate=true;
    for(let i=0;i<SC;i++){const f=(t*0.05+i/SC)%1;vv.set(-170+110*f,-6.9,0);mm.compose(vv,qq.identity(),ss.set(1,1,1));slugCarts.setMatrixAt(i,mm);}slugCarts.instanceMatrix.needsUpdate=true;
    for(const A of arms){A.s1.rotation.z=0.5+0.35*Math.sin(t*0.6+A.ph);A.s1.rotation.y=0.3*Math.sin(t*0.4+A.ph);A.j.rotation.z=-0.9+0.5*Math.sin(t*0.6+A.ph+1);}
    for(let i=0;i<TN;i++){const a=t*0.05+i*0.9,r=60+i*10;vv.set(-60+Math.cos(a)*r*1.4,Math.sin(a*1.3)*30+(i-3)*6,Math.sin(a)*r*0.4+12);
      tmp.set(-Math.sin(a)*1.4,Math.cos(a*1.3)*0.6,Math.cos(a)*0.4).normalize();q2.setFromUnitVectors(new THREE.Vector3(1,0,0),tmp);mm.compose(vv,q2,ss.set(1,1,1));tugs.setMatrixAt(i,mm);
      tugGlow[i].position.copy(vv).addScaledVector(tmp,-2.6);tugGlow[i].material.opacity=0.6+0.4*Math.sin(t*9+i);}
    tugs.instanceMatrix.needsUpdate=true;
    wheel.rotation.z=t*0.21;
    // a trim station lights as a slug passes through it
    {const fr=t-Math.floor(t);for(const [g,D] of trimGlow){const ph=((D/SPD+fr)%1+1)%1,k=Math.min(ph,1-ph);g.material.opacity=k<0.05?0.7*(1-k/0.05):0;}}
    // the shuttle: in from the Mercury side over 40 s, slowing; 40 s docked; away again
    {const c=t%120,far=1600;let d=0,burn=0;if(c<40){const f=1-c/40;d=far*f*f;burn=c>28?1:0.4;}else if(c<80)d=0;else{const f=(c-80)/40;d=far*f*f;burn=c<92?1:0.4;}
      // (its main engine burns far off, out of sight; near the port only its thrusters puff)
      shuttle.position.copy(PORT).addScaledVector(mouthDir,d);shuttle.visible=d<far*0.98;
      shuttle.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),mouthDir);
      shPlume.material.opacity=d>0.5&&d<300&&Math.sin(t*9)>0.3?0.7*burn:0;shPlume.scale.setScalar(3);}
    {const c=t%14;beamMat.opacity=c>3&&c<11?0.55+0.25*Math.sin(t*20):0;rxGlow.material.opacity=beamMat.opacity*0.8;}
    sparks.forEach((g,i)=>{g.material.opacity=Math.sin(t*23+i*7)>0.6&&Math.sin(t*0.7+i)>0?0.95:0;});
    const nb=(t%1.5)<0.2?0.95:0;for(const g of navs)g.material.opacity=nb;
    labels.visible=showLabels&&camera.position.length()<6000;partLabs.visible=showLabels&&camera.position.distanceTo(frame.localToWorld(tmp.copy(TC)))<160;merc.rotation.y=t*0.002;});
  let showLabels=true;
  // a view with Mercury behind the foundry: the camera on the far side from it, a little toward the Sun
  const cv=mDirW.clone().negate().addScaledVector(Z,0.5).addScaledVector(X,0.25).normalize();
  const behind={az:Math.atan2(cv.z,cv.x),el:Math.asin(cv.y),d:2200};
  // views on a part of the works, given in the frame (where the camera stands from the target): turned into the world's
  const lv=(t,c,d)=>{const T=frame.localToWorld(new THREE.Vector3(...t)),D=new THREE.Vector3(...c).normalize().applyQuaternion(frame.quaternion);
    return {stage:'foundry',tx:T.x,ty:T.y,tz:T.z,az:Math.atan2(D.z,D.x),el:Math.asin(D.y),d};};
  const views={'Foundry: Mercury behind':behind,
    'Foundry: the catcher':lv([-185,20,0],[-0.5,0.35,0.8],300),
    'Foundry: the crew wheel and the freighter':lv([-60,0,-70],[-0.7,0.4,-0.6],170),
    'Foundry: a collector, close':lv([TC.x,TC.y,TC.z-2],[-0.35,0.3,-0.9],48),
    'Foundry: the beam test':lv([(TC.x+RX.x)/2,(TC.y+RX.y)/2,(TC.z+RX.z)/2],[0.3,0.5,-0.8],260),
    'Foundry: the next foundry, being built':lv([NF.x-60,NF.y,NF.z],[0.2,0.5,0.8],300),
    'Foundry: the shuttle and the tug hangar':lv([-118,30,18],[-0.5,0.45,0.75],150),
    'Foundry: a trim station':(()=>{const P=mouthW.clone().addScaledVector(mouthDir,TRIM[0]),c=lat1.clone().multiplyScalar(0.8).addScaledVector(mouthDir,-0.6).addScaledVector(lat2,0.3);return lv([P.x,P.y,P.z],[c.x,c.y,c.z],260);})()};
  views['Foundry: in the crew wheel']=lv([-60,0,-58],[0.35,0.25,0.9],75);
  views['Foundry: the ring\'s arms']=lv([RING.x+10,8,0],[0.85,0.2,0.5],150);
  views['Foundry: an old collector']=lv([TW.x,TW.y,TW.z],[0.5,0.3,0.8],70);
  {const P=(x,y,z)=>{const p=YD.P(x,y,z);return [p.x,p.y,p.z];};
    views['Foundry: the yard']=lv(P(0,0,8),[0.35,0.75,0.85],370);
    views['Foundry: the melt shop and the mills']=lv(P(-150,3,-6),[-0.35,0.62,0.75],105);
    views['Foundry: metal in']=lv(P(-136,3,32),[0.12,0.36,0.9],46);
    views['Foundry: parts in']=lv(P(-24,7,-24),[0.8,0.6,0.5],80);
    views['Foundry: packs out']=lv(P(84,3,44),[0.75,0.6,0.35],95);
    views['Foundry: the shops and the dock']=lv(P(156,4,-6),[0.75,0.62,0.6],130);
    views['Foundry: ion engines']=lv(P(110,170,125),[0.45,-0.35,0.8],230);
    views['Foundry: collectors leaving']=lv(P(130,130,110),[-0.35,0.12,0.95],560);
    views['Foundry: the assembly lines']=lv(P(-20,2,-6),[-0.8,0.42,0.5],95);
    views['Foundry: the robot arms']=lv(P(31,3,6),[0.12,0.5,0.85],27);
    views['Foundry: the launch platforms']=lv(P(0,12,84),[0.85,0.35,0.75],150);}
  views['Foundry: the film line']=lv([-12,-8,18],[-0.5,-0.3,0.8],95);
  views['Foundry: furnaces and dishes']=lv([-77,0,-10],[-0.75,0.45,-0.55],120);
  views['Foundry: the stores and the spine']=lv([-5,14,-16],[0.75,0.5,-0.45],85);
  views['Foundry: the radiators']=lv([20,108,-10],[0.75,-0.35,-0.5],210);
  views['Foundry: slag in its net']=lv([FIT.SL.x,FIT.SL.y+12,FIT.SL.z],[-0.4,0.15,0.9],90);
  return {group,view:K.view||{az:0.9,el:0.3,d:620},views,
    buttons:{'Slow motion':function(){slow=slow===1?0.1:1;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Slow motion'||q.textContent==='Real speed');if(b)b.textContent=slow<1?'Real speed':'Slow motion';
        if(slow<1)kit.caption('A tenth of real speed: watch a slug hit the net and slow down the cone, and a collector unfold above its platform.',7);}},
    events:{
      'Thermal':()=>{setIR(!ir);kit.caption(ir?'Infrared, roughly: the radiators glow, the furnaces are white-hot, the cells are warm; the steel frame, edge-on in the shade, is cold.':'',7);},
      'A slug goes wide':()=>{sweep.t=0;kit.caption('About one slug in a million misses the trim stations\' corrections and goes wide. A sweeper tug goes after it: a lost slug is a tonne of metal on an orbit no one has planned.',9);},
      'A collector comes home':()=>{home.t=0;kit.caption('A collector that failed on its first orbit is towed back to the overhaul ring and taken apart: everything here is used again.',8);},
      'A solar storm':()=>{storm=0;kit.caption('A solar storm: two hours\' warning from the swarm\'s collectors nearest the Sun. The crew go to the shelter in the wheel\'s hub, behind the water tanks; the machines work on.',9);}},
    get pick(){return pick;},
    active(v){on=v;lastT=0;if(!v&&ir)setIR(false);FIT.active(v);
      // the Sun here is seven times the Earth's, on white paint and black sky at once: a film curve keeps both
      if(v){renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=K.exposure||0.62;}},
    labels(v){showLabels=v;},
    rows:()=>[{x:36,z:90,dpt:NA},{x:244000,z:MD0}]};
}
