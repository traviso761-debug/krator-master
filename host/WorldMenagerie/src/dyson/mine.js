// ---------- the Mercury works: one mine of the first generation ----------
// A world unit is a metre. The works stand at about 78 degrees north, where the Sun never climbs more than about 12
// degrees (Mercury's axis is almost upright, so the most it can climb is 90 less the latitude) and circles the sky once
// every 176 days: power all the time from panels standing upright, radiators that need only
// turn their edge to it, and craters nearby that never see it at all. The process runs left to right across the plain:
//   the pit          an oval of terraced benches cut by bucket-wheel excavators on its long walls; bench conveyors
//                    feed the incline belt up the face; a ramp spirals down for the service trucks
//   the crusher      breaks it and sorts it, magnetic metal from the rest
//   the roaster      a rotary kiln that drives off the sulfur and carbon Mercury's crust is rich in, before the cells
//   the cells        molten regolith electrolysis: the rock melted and split by current into oxygen and metal
//   the furnace      a tower lit by a field of mirrors, for the heat the cells and the mill need
//   the mill         rolls the metal to foil and lays film on it; the slug press packs foil, ingots and parts
//   the haulers      take the slag away in glowing pots to the heaps
//   the panels       thin film on wire frames, upright to the low Sun; the radiators edge-on to it
//   the driver yard  six coilguns 3.3 km long at headings 60 degrees apart, round one magazine: Mercury is not locked to
//                    the Sun, so the heading that sends slugs to the foundry turns once a solar day, and one rail fires
//                    at a time, each for a sixth of the day; buckets at 300 g to a little over escape speed, one a second
//   the seed factory builds more of all of the above, out of the above: here, laying the yard's sixth rail
// Every number the cards quote is from K (data/cities/dyson.json "mine") or computed here from it.
import {mkRng,smooth,makeNoise,createLcg,clamp} from '../core/rng.js';
import {polyline} from './kit.js';
import {groundMaterial,landforms,dress} from './ground.js';

export function mine(api,kit,K,G){
  const {THREE,camera,renderer,animHooks}=api;
  const group=new THREE.Group();group.name='mine';
  const rnd=mkRng(K.seed||1974);
  const noise=makeNoise(createLcg(K.seed||1974).rnd);
  // a card's text may name a number this file works out, as {name}: it is filled in when the card is opened
  const VAL={};const fill=s=>s.replace(/\{(\w+)\}/g,(m,k)=>VAL[k]!=null?VAL[k]:m);
  const card=k=>({name:(K.names&&K.names[k])||k,get info(){return fill((K.cards&&K.cards[k])||'');}});
  const RM=2.4397e6,CX=3500,CZ=0;
  const sunAz=K.sun&&K.sun.az!=null?K.sun.az:-0.9,sunEl=K.sun&&K.sun.el!=null?K.sun.el:0.12;
  const S=new THREE.Vector3(Math.cos(sunEl)*Math.cos(sunAz),Math.sin(sunEl),Math.cos(sunEl)*Math.sin(sunAz));
  const Sh=new THREE.Vector3(S.x,0,S.z).normalize();
  const sunRy=Math.atan2(Sh.x,Sh.z);              // turns a part's +z to face the Sun across the ground

  // ---- where everything stands ----
  // The pit: an oval (PIT.a by PIT.b, its long axis at PIT.ang) with a wavering edge, cut in NB benches of bh. Its depth at
  // a point is set by u, the distance from the middle as a share of the edge's in that direction.
  const PIT={x:-2600,z:-1400,a:1250,b:800,ang:1.89,NB:9,bh:26,uf:0.34};PIT.R=PIT.a;PIT.bwu=(1-PIT.uf)/PIT.NB;PIT.D=PIT.NB*PIT.bh;
  {const pr=mkRng((K.seed||1974)+7);PIT.ph=[pr()*6.283,pr()*6.283,pr()*6.283];}
  const pitRad=th=>{const t=th-PIT.ang,c=Math.cos(t),s=Math.sin(t);
    return (1+0.045*Math.sin(3*th+PIT.ph[0])+0.03*Math.sin(5*th+PIT.ph[1])+0.016*Math.sin(9*th+PIT.ph[2]))/Math.sqrt(c*c/(PIT.a*PIT.a)+s*s/(PIT.b*PIT.b));};
  const wrap=a=>((a%(2*Math.PI))+2*Math.PI)%(2*Math.PI);
  // the ramp: from the edge on the side away from the works it spirals down 3.6 radians round the wall (the sunward side,
  // in shadow, leaving the lit far wall to the excavators) to the floor, about 10%
  const thC=Math.atan2(-1000-PIT.z,-1400-PIT.x),RAMP={th0:3.35,PHI:3.6,w:16};
  const rampU=f=>0.985-f*(0.985-PIT.uf-0.02);
  // The driver yard: six rails round a magazine, at headings sixty degrees apart, the first pointing at the Sun's bearing
  // now (the one that fires: see the driver's card). A rail is the accelerator (LEN, at DR.g) and the brake (BRAKE, at
  // DR.brakeG) in one straight, level line; the bucket comes back on a track beside it.
  const DR=K.driver||{};const vOut=DR.speed||4400,acc=(DR.g||300)*9.81,LEN=vOut*vOut/(2*acc),bAcc=(DR.brakeG||600)*9.81,BRAKE=vOut*vOut/(2*bAcc);
  const HUB={x:2000,z:7000},R0=150,NR=DR.rails||6,LAYING=DR.laying!=null?DR.laying:5,LAID=DR.laid!=null?DR.laid:0.6,RET=16;
  const RAIL=[];for(let k=0;k<NR;k++){const a=sunAz+k*2*Math.PI/NR,dx=Math.cos(a),dz=Math.sin(a);
    RAIL.push({k,a,dx,dz,x0:HUB.x+dx*R0,z0:HUB.z+dz*R0,hd:Math.atan2(-dz,dx),len:k===LAYING?LEN*LAID:LEN+BRAKE,building:k===LAYING});}
  const railAt=(r,s,off,out)=>{out[0]=r.x0+r.dx*s-r.dz*(off||0);out[1]=r.z0+r.dz*s+r.dx*(off||0);return out;};
  const segD=(x,z,r)=>{const t=clamp((x-r.x0)*r.dx+(z-r.z0)*r.dz,-80,LEN+BRAKE+80);return Math.hypot(x-(r.x0+r.dx*t),z-(r.z0+r.dz*t));};
  // the works' infrastructure: the spaceport (and the ice road off the map from it), the night store, the switchyard,
  // the maintenance hangar, the comms dishes, the spares yard
  const SPP={x:-2600,z:3600},NS={x:350,z:1050},SW={x:30,z:-1350},HG={x:-900,z:250},CM={x:-600,z:720},WH={x:-850,z:2170};
  const sites=[[SPP.x,SPP.z,380],[NS.x,NS.z,170],[SW.x,SW.z,130],[HG.x,HG.z,150],[CM.x,CM.z,90],[WH.x,WH.z,120],[PIT.x,PIT.z,PIT.a*1.12+150],[-1400,-1000,200],[-1150,-1150,160],[-600,-1100,300],[500,-2200,900],[400,-600,300],[700,-200,150],
    [-1950,550,450],[-400,1700,250],[-200,600,200],[-1600,1800,200],[4900,-2150,2700],[2000,300,300],[HUB.x,HUB.z,360]];
  const nearSite=(x,z,m)=>{for(const [sx,sz,r] of sites)if(Math.hypot(x-sx,z-sz)<r+m)return true;
    for(const r of RAIL)if(segD(x,z,r)<70+m)return true;return false;};

  // ---- the ground ----
  // Craters by a power law of size: many small, few large. None is let fall on a site, or under the driver.
  const craters=[];
  for(let i=0;i<260;i++){const r=Math.min(6000,60*Math.pow(1-rnd(),-0.8)),x=CX+(rnd()-0.5)*140000,z=CZ+(rnd()-0.5)*140000;
    if(nearSite(x,z,r*1.6+200))continue;craters.push([x,z,r,rnd()]);}
  for(let i=0;i<320;i++){const r=12+rnd()*110,x=-4500+rnd()*16000,z=-4200+rnd()*16300;if(nearSite(x,z,r*1.8+60)||rnd()>smooth(200,1800,Math.min(x+4500,11500-x,z+4250,12250-z)))continue;craters.push([x,z,r,rnd()]);}
  // the works' ground is graded flatter than the plain: all of the near ground, and on past its edges into the far, so the
  // edge between them is not also an edge between two kinds of ground
  const nearM=(x,z)=>Math.min(x+4500,11500-x,z+4250,12250-z);
  const inWorks=(x,z)=>smooth(-2600,-400,nearM(x,z));
  // which craters reach a place: those near it, from a two-kilometre grid, in their own order
  const CB=2000,buckets0=new Map();craters.forEach((c,i)=>{const R=c[2]*4;for(let a=Math.floor((c[0]-R)/CB);a<=Math.floor((c[0]+R)/CB);a++)for(let b=Math.floor((c[1]-R)/CB);b<=Math.floor((c[1]+R)/CB);b++){const k=a*100003+b;let L=buckets0.get(k);if(!L)buckets0.set(k,L=[]);L.push(c);}});
  const NONE=[],cratersAt=(x,z)=>buckets0.get(Math.floor(x/CB)*100003+Math.floor(z/CB))||NONE;
  const LF=landforms(noise,sunAz);
  function H(x,z){
    const rr=Math.hypot(x-CX,z-CZ),fade=1-smooth(30000,60000,rr),g=(1-0.85*inWorks(x,z))*fade;
    let h=(noise.fbm(x/2600+11,z/2600+3)-0.45)*60*g+(noise.fbm(x/420,z/420+40)-0.45)*10*g;
    for(const [cx,cz,R,s] of cratersAt(x,z)){const dx=x-cx,dz=z-cz;if(Math.abs(dx)>R*2.4||Math.abs(dz)>R*2.4)continue;
      const d=Math.sqrt(dx*dx+dz*dz)/R;if(d>2.4||fade<=0)continue;const dep=(R>1500?0.07:0.19)*fade;
      if(d<1)h+=R*dep*(R>1500?Math.max(-0.75,d*d-1):d*d-1);
      h+=fade*R*0.035*Math.exp(-((d-1)/0.22)*((d-1)/0.22))+(d>1?R*0.006*(1-d/2.4)*(0.5+s):0);}
    return h+LF.add(x,z)-((x-CX)*(x-CX)+(z-CZ)*(z-CZ))/(2*RM);}
  const fresh=(x,z)=>{let f=0;for(const [cx,cz,R,s] of cratersAt(x,z)){if(s<0.8||R>800)continue;const d=Math.hypot(x-cx,z-cz)/R;if(d<4)f=Math.max(f,(1-d/4)*(s-0.8)*5);}return f;};
  function pitH(x,z){const dx=x-PIT.x,dz=z-PIT.z,r=Math.hypot(dx,dz),h=H(x,z);if(r>PIT.a*1.15)return h;
    const th=Math.atan2(dz,dx),R=pitRad(th);if(r>=R)return h;
    const s=(1-r/R)/PIT.bwu,lv=Math.floor(s);let d;
    if(lv>=PIT.NB)d=PIT.D;else{const f=s-lv;d=PIT.bh*(lv+smooth(0,0.3,f));
      // the faces are broken rubble, a few metres rough; the benches are graded
      d+=smooth(0,0.05,f)*(1-smooth(0.24,0.32,f))*(noise.vn(x/11,z/11)-0.5)*5;}
    // the ramp, cut into the wall where the benches stand above it and built up where they fall below
    const f=wrap(th-RAMP.th0)/RAMP.PHI;if(f<=1){const dr=Math.abs(r-rampU(f)*R);if(dr<RAMP.w+10){const w=1-smooth(RAMP.w-4,RAMP.w+10,dr);d+=(PIT.D*f-d)*w;}}
    return h-d;}
  const ground=pitH;
  const pitOut=(x,z)=>{const dx=x-PIT.x,dz=z-PIT.z;return Math.hypot(dx,dz)-pitRad(Math.atan2(dz,dx));};

  const col=new THREE.Color();
  function shade(x,z,y,cut){const n=noise.vn(x/180+5,z/180+9),f=fresh(x,z);
    col.setRGB(0.36,0.35,0.33).multiplyScalar(0.86+0.26*n);
    if(f>0)col.lerp(new THREE.Color(0.52,0.52,0.53),Math.min(0.7,f));
    if(cut>0)col.lerp(new THREE.Color(0.47,0.44,0.40),cut);
    return col;}
  // the hollows' places are drawn now, from their own stream, because the ground's material draws them
  const HOL=[];{const hr=mkRng((K.seed||1974)+31);for(let i=0;i<400&&HOL.length<16;i++){const k=i%3,c=[[-3300,1900],[-2900,2500],[-3700,2700]][k],x=c[0]+(hr()-0.5)*620,z=c[1]+(hr()-0.5)*520,r=22+hr()*52;if(nearSite(x,z,r+40)||HOL.some(q=>Math.hypot(q[0]-x,q[1]-z)<(q[2]+r)*0.85))continue;HOL.push([x,z,r]);}}
  const RAYS=craters.filter(c=>c[3]>0.7&&c[2]>70&&c[2]<900&&Math.hypot(c[0]-CX,c[1]-4000)<17000).sort((a,b)=>b[3]*Math.sqrt(b[2])-a[3]*Math.sqrt(a[2])).slice(0,6);
  const terrMat=groundMaterial(THREE,RAYS,HOL);
  // how far the ground here has been graded, 0 to 1: flat and swept on a site or under a rail, left alone off it
  const graded=(x,z)=>{let g=0;for(const [sx,sz,r] of sites){const d=Math.hypot(x-sx,z-sz);if(d<r+120)g=Math.max(g,1-smooth(r*0.72,r+120,d));}if(Math.hypot(x-HUB.x,z-HUB.z)<6500)for(const r of RAIL){const d=segD(x,z,r);if(d<110)g=Math.max(g,1-smooth(45,110,d));}return g;};
  function terrain(w,d,nx,nz,cx,cz,yfun,cutfun){
    const g=new THREE.PlaneGeometry(w,d,nx,nz);g.rotateX(-Math.PI/2);const p=g.attributes.position,cc=new Float32Array(p.count*3),gr=new Float32Array(p.count);
    for(let i=0;i<p.count;i++){const x=p.getX(i)+cx,z=p.getZ(i)+cz,y=yfun(x,z);gr[i]=graded(x,z);p.setXYZ(i,x,y,z);const c=shade(x,z,y,cutfun?cutfun(x,z):0);cc[i*3]=c.r;cc[i*3+1]=c.g;cc[i*3+2]=c.b;}
    g.setAttribute('color',new THREE.BufferAttribute(cc,3));g.setAttribute('aGrade',new THREE.BufferAttribute(gr,1));g.computeVertexNormals();return g;}
  // the near ground at 40 m, with a hole for the pit (which has its own finer mesh); the vertices on the hole's edge are
  // moved onto the line 20 m outside the pit's edge, where the pit's mesh meets them, so the seam is a smooth curve
  const nearGeo=terrain(16000,16500,400,412,3500,4000,H);
  {const idx=nearGeo.index.array,p=nearGeo.attributes.position,col=nearGeo.attributes.color,keep=[],dropV=new Set(),keepV=new Set();
    const inPit=i=>pitOut(p.getX(i),p.getZ(i))<20;
    for(let i=0;i<idx.length;i+=3){const a=idx[i],b=idx[i+1],c=idx[i+2];if(inPit(a)||inPit(b)||inPit(c)){dropV.add(a);dropV.add(b);dropV.add(c);}else{keep.push(a,b,c);keepV.add(a);keepV.add(b);keepV.add(c);}}
    for(const i of dropV)if(keepV.has(i)){const dx=p.getX(i)-PIT.x,dz=p.getZ(i)-PIT.z,th=Math.atan2(dz,dx),r=pitRad(th)+20,x=PIT.x+Math.cos(th)*r,z=PIT.z+Math.sin(th)*r,y=H(x,z);
      p.setXYZ(i,x,y,z);const c=shade(x,z,y,0);col.setXYZ(i,c.r,c.g,c.b);}
    nearGeo.setIndex(keep);nearGeo.computeVertexNormals();}
  const near=new THREE.Mesh(nearGeo,terrMat);
  near.receiveShadow=true;near.userData.info=card('ground');group.add(near);
  // the far ground at a kilometre, out to the horizon, sunk under the near ground where they overlap
  // (only a few metres down near its edges, so the far ground's long triangles do not rise to meet it there in lit slopes)
  // and far deeper than the pit wherever the pit is, so that it cannot come up through its floor)
  const sinkIn=(x,z)=>{const m=nearM(x,z);return Math.max((8*smooth(0,300,m)+412*smooth(1000,2600,m))/420,(900/420)*smooth(700,300,pitOut(x,z)));};
  const far=new THREE.Mesh(terrain(150000,150000,300,300,CX,CZ,(x,z)=>H(x,z)-420*sinkIn(x,z)-260*smooth(52000,72000,Math.hypot(x-CX,z-CZ))),terrMat);far.receiveShadow=true;far.userData.noWire=true;group.add(far);
  // the rest of Mercury: a sphere with no cap (the ground above covers it), its rings close near the top and wide below
  {const th=[];for(let t=0.02;t<Math.PI;t*=1.09)th.push(t);th.push(Math.PI);const seg=160,P=[],Cc=[],I=[];
    for(let i=0;i<th.length;i++)for(let j=0;j<seg;j++){const a=j/seg*Math.PI*2,s=Math.sin(th[i]);const x=s*Math.cos(a),y=Math.cos(th[i]),z=s*Math.sin(a);
      P.push(CX+x*RM,y*RM-RM-90,CZ+z*RM);const b=0.34*(0.85+0.3*noise.vn(x*40+3,z*40+y*17));Cc.push(b,b*0.97,b*0.92);}
    for(let i=0;i<th.length-1;i++)for(let j=0;j<seg;j++){const a=i*seg+j,b=i*seg+(j+1)%seg,c=a+seg,d=b+seg;I.push(a,b,c,b,d,c);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(Cc,3));g.setAttribute('aGrade',new THREE.Float32BufferAttribute(new Float32Array(P.length/3),1));g.setIndex(I);g.computeVertexNormals();
    const ball=new THREE.Mesh(g,terrMat);ball.userData.noWire=true;ball.userData.info=card('ground');group.add(ball);}
  // the pit: 250 rings out to its edge (about 5 m apart on the long axis), 360 round, then a skirt to 20 m past the edge,
  // where it meets the near ground, and on a few metres under it
  {const NU=250,NA=13,seg=360,P=[],Cc=[],I=[],RAMPC=new THREE.Color(0.30,0.29,0.27);
    for(let i=0;i<=NU+NA;i++)for(let j=0;j<seg;j++){const a=j/seg*Math.PI*2,R=pitRad(a),r=i<=NU?R*i/NU:R+(i-NU)*2.5,x=PIT.x+Math.cos(a)*r,z=PIT.z+Math.sin(a)*r;
      const y=i<=NU?pitH(x,z):H(x,z)-0.8*smooth(20,22,r-R);P.push(x,y,z);
      // colour: benches dusted grey, faces fresher and banded by the layers they cut, the floor fresh, the ramp packed darker
      const s=(1-r/R)/PIT.bwu,f=s-Math.floor(s);let cut=0;if(i<NU)cut=s>=PIT.NB?0.7:(f<0.3?1:0.35);
      const c=shade(x,z,y,cut);if(i<NU&&s<PIT.NB&&f<0.3)c.multiplyScalar(0.8+0.2*Math.sin(y*0.42+noise.vn(x/90,z/90)*4));
      const rf=wrap(a-RAMP.th0)/RAMP.PHI;if(i<NU&&rf<=1&&Math.abs(r-rampU(rf)*R)<RAMP.w)c.lerp(RAMPC,0.65);
      Cc.push(c.r,c.g,c.b);}
    // (wound so the faces point up: outward then round is anticlockwise seen from above)
    for(let i=0;i<NU+NA;i++)for(let j=0;j<seg;j++){const a=i*seg+j,b=i*seg+(j+1)%seg,c=a+seg,d=b+seg;I.push(a,b,c,b,d,c);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(Cc,3));g.setAttribute('aGrade',new THREE.Float32BufferAttribute(new Float32Array(P.length/3).fill(2),1));g.setIndex(I);g.computeVertexNormals();
    const m=new THREE.Mesh(g,terrMat);m.receiveShadow=true;m.castShadow=true;m.userData.info=card('pit');group.add(m);}

  // ---- the Sun, low on the horizon, and the light ----
  const SUN_D=45000,sunW=2*SUN_D*Math.tan(0.0122);
  const sunDisc=kit.glow(0xfffbf0,sunW*1.5,1);sunDisc.position.copy(S).multiplyScalar(SUN_D);group.add(sunDisc);
  const sunHalo=kit.glow(0xffe0b0,sunW*9,0.35);sunHalo.position.copy(sunDisc.position);group.add(sunHalo);
  const sun=new THREE.DirectionalLight(0xfff4e6,K.sunI||2.7);sun.castShadow=true;
  sun.shadow.mapSize.set(4096,4096);sun.shadow.bias=-0.0004;sun.shadow.normalBias=0.6;sun.shadow.camera.near=100;sun.shadow.camera.far=70000;
  group.add(sun,sun.target);
  // no sky to light the shadows: what fills them is the regolith, a little, from below
  const hemi=new THREE.HemisphereLight(0x0a0c10,0x4a4238,0.6);group.add(hemi);
  // ---- a Mercury day: 176 Earth days, 88 of them light, in DAY_S seconds (the button) ----
  // At 78 north with no axial tilt the Sun climbs no higher than 12 degrees: it rises, swings low round the southern sky
  // to noon (where the page opens) and sets. At night the works stop: their clock runs only while the Sun is up.
  const DAY_S=K.daySecs||90,LAT=78*Math.PI/180,SL=S.clone(),south=new THREE.Vector3(Math.cos(sunAz),0,Math.sin(sunAz)),east=new THREE.Vector3(-Math.sin(sunAz),0,Math.cos(sunAz));
  let dayOn=false,hour=0,worksT=0,sunUp=1;
  const sunAt=h=>SL.copy(south).multiplyScalar(Math.sin(LAT)*Math.cos(h)).addScaledVector(east,-Math.sin(h)).addScaledVector(new THREE.Vector3(0,1,0),Math.cos(LAT)*Math.cos(h)).normalize();
  // Venus and the Earth in the black sky: from Mercury, Venus is brighter than anything but the Sun, and the Earth and
  // its Moon a blue-white pair
  {const sky=(az,el,c,s,t)=>{const d=new THREE.Vector3(Math.cos(el)*Math.cos(az),Math.sin(el),Math.cos(el)*Math.sin(az)).multiplyScalar(40000),g=kit.glow(c,s,1);g.position.copy(d);group.add(g);
      const l=kit.label(t);l.position.copy(d).add(new THREE.Vector3(0,600,0));return [g,l];};
    const [v,vl]=sky(sunAz+2.3,0.42,0xfff4dc,1700,'Venus');const [e,el]=sky(sunAz-2.0,0.3,0xcfe0ff,1100,'The Earth and the Moon');const [m]=sky(sunAz-2.0+0.012,0.305,0xd8d8d0,420,'');
    var skyBits=[v,e,m],skyLabs=[vl,el];}
  renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;
  const shadowed=o=>{o.traverse(q=>{if(q.isMesh){q.castShadow=true;q.receiveShadow=true;}});return o;};

  const PAINT=0xc8902c,STEEL=0x7a7c80,DARK=0x2c2c2e,RUST=0x7a4a2c,COPPER=0xb8703c,WHITE=0xd8d8d0,CONC=0x8a8680,GLASS=0x223040,BELT=0x1c1c1c;
  const labels=new THREE.Group();group.add(labels);for(const l of skyLabs)labels.add(l);
  const lab=(t,x,y,z)=>{const l=kit.label(t);l.position.set(x,y,z);labels.add(l);};
  const pick=[near];
  const add=(m,k,cast=true)=>{if(k){m.userData.info=card(k);m.userData.k=k;}if(cast)shadowed(m);group.add(m);pick.push(m);return m;};
  const glows=[];const glowAt=(c,s,op,x,y,z,pulse)=>{const g=kit.glow(c,s,op);g.position.set(x,y,z);group.add(g);glows.push([g,op,pulse||0,rnd()*6]);return g;};

  // ---- the bucket-wheel excavators ----
  const bweGeo=(()=>{const B=kit.builder();
    B.box(26,6,7,0,3,-8,DARK).box(26,6,7,0,3,8,DARK).box(18,4,20,0,7.5,0,STEEL).cyl(9,9,2,20,0,10.5,0,STEEL).box(20,10,14,-2,16,0,PAINT).box(5,4,5,6,23,6,GLASS)
     .box(3,30,3,-4,36,0,PAINT).beam([4,18,0],[44,10,0],2.8,PAINT).beam([4,23,0],[44,13,0],1.2,PAINT).beam([-6,20,0],[-34,22,0],2.2,PAINT)
     .box(9,9,11,-37,20,0,CONC).beam([-4,50,0],[44,13,0],0.35,STEEL).beam([-4,50,0],[-34,25,0],0.35,STEEL).box(30,0.8,2.4,-18,18.6,2.8,BELT);
    for(let i=0;i<6;i++)B.beam([6+i*6.3,18.5-i*1.3,-1.5],[9+i*6.3,22.5-i*1.3,1.5],0.4,PAINT);
    return B.geo();})();
  const wheelGeo=(()=>{const B=kit.builder();B.torus(9,0.9,0,0,0,STEEL,{rs:6,ts:28});
    for(let i=0;i<12;i++){const a=i/12*Math.PI*2;B.box(3.4,2.6,3.4,Math.cos(a)*9.4,Math.sin(a)*9.4,0,PAINT,{rz:a});B.beam([0,0,0],[Math.cos(a)*8.6,Math.sin(a)*8.6,0],0.5,STEEL);}
    B.cyl(1.6,1.6,4,12,0,0,0,DARK,{rx:Math.PI/2});return B.geo();})();
  // They work the long wall facing the Sun, where the benches are widest, one to a bench, each stood 40 m back from the face it cuts and
  // slewing its boom across it; they advance a few metres an hour, so here they only slew.
  const bwes=[],benchR=(lv,a,k)=>(1-(lv+k)*PIT.bwu)*pitRad(a);
  for(const [lv,a] of [[1,1.5],[2,2.2],[4,1.75],[5,2.45],[6,1.95]]){
    const g=new THREE.Group(),body=new THREE.Mesh(bweGeo,kit.vmat()),wh=new THREE.Mesh(wheelGeo,kit.vmat());wh.position.set(46,10,0);g.add(body,wh);
    g.userData.info=card('excavator');shadowed(g);group.add(g);pick.push(g);bwes.push({g,wh,lv,a,r:Math.max(benchR(lv,a,0.96),benchR(lv,a,0.3)-40)});}
  // floodlights on masts round the edge: the Sun is too low to see into the pit
  {const B=kit.builder();for(let k=0;k<6;k++){const a=k/6*Math.PI*2+0.4,R=pitRad(a)+45,x=PIT.x+Math.cos(a)*R,z=PIT.z+Math.sin(a)*R,y=H(x,z);
      B.cyl(1,1.6,60,6,x,y+30,z,STEEL).box(10,3,3,x,y+60,z,DARK,{ry:-a});
      const g=kit.glow(0xfff2dc,30,0.9);g.position.set(x,y+61,z);group.add(g);}
    // one light standing in for the masts' together, high over the middle, falling to nothing past the edge
    const L=new THREE.PointLight(0xfff2dc,1.2,1700,1.3);L.position.set(PIT.x,H(PIT.x,PIT.z)+300,PIT.z);group.add(L);
    add(kit.mesh(B.geo()),'pit');}
  const placeBWE=(b,t)=>{const x=PIT.x+Math.cos(b.a)*b.r,z=PIT.z+Math.sin(b.a)*b.r;b.g.position.set(x,pitH(x,z),z);
    b.g.rotation.y=-b.a+0.3*Math.sin(t*0.05+b.lv*1.7);b.wh.rotation.z=-t*0.5;};
  for(const b of bwes)placeBWE(b,0);
  // bench conveyors: along each working bench from its excavator to the foot of the incline belt, shifted as the face advances
  const benchBelts=bwes.map(b=>{const pts=[];const n=Math.max(2,Math.ceil((thC-b.a)/0.015));for(let i=0;i<=n;i++){const a=b.a+(thC-b.a)*i/n,r=benchR(b.lv,a,0.97),x=PIT.x+Math.cos(a)*r,z=PIT.z+Math.sin(a)*r;pts.push([x,pitH(x,z)+2.2,z]);}return polyline(pts);});
  {const B=kit.builder();for(const pl of benchBelts){const P=pl.pts;for(let i=1;i<P.length;i++){B.beam(P[i-1],P[i],2.4,BELT);if(i%3===0)B.box(0.5,2,3,P[i][0],P[i][1]-1.2,P[i][2],STEEL);}
      const e=P[P.length-1];B.box(10,8,10,e[0],e[1]+2,e[2],PAINT);}
    add(kit.mesh(B.geo()),'benchbelt');}
  const bOre=(()=>{let n=0;for(const pl of benchBelts)n+=Math.floor(pl.total/9);const m=new THREE.InstancedMesh(new THREE.DodecahedronGeometry(0.9),new THREE.MeshLambertMaterial({color:0x6a6258}),n);
    m.instanceMatrix.setUsage(THREE.DynamicDrawUsage);m.frustumCulled=false;group.add(m);return m;})();
  // spill off the wheels: with no air there is no dust cloud, only grit flying in clean arcs and settling at once
  const SPN=36,spill=bwes.map(()=>{const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(new Float32Array(SPN*3),3));
    const pts=new THREE.Points(g,new THREE.PointsMaterial({color:0x9a9488,size:1.1}));pts.frustumCulled=false;pts.userData.noWire=true;group.add(pts);return pts;});
  const spillV=[];for(let i=0;i<SPN;i++){const h=Math.sin(i*91.7)*0.5+0.5,k=Math.sin(i*37.3)*0.5+0.5;spillV.push([-(2+4*h),1+3.5*k,(Math.sin(i*13.1))*2.5]);}
  // the ramp: service trucks up and down it, and a road from its head to the crusher's
  const rampPath=(()=>{const pts=[],top=[];const a0=RAMP.th0,R0=pitRad(a0)+60;top.push([PIT.x+Math.cos(a0-0.08)*R0,0,PIT.z+Math.sin(a0-0.08)*R0]);
    for(let i=0;i<=72;i++){const f=i/72,a=RAMP.th0+f*RAMP.PHI,r=rampU(f)*pitRad(a);pts.push([PIT.x+Math.cos(a)*r,0,PIT.z+Math.sin(a)*r]);}
    return polyline(top.concat(pts).map(q=>[q[0],pitH(q[0],q[2]),q[2]]));})();
  const truckGeo=(()=>{const B=kit.builder();B.box(9,2.4,4.6,0,2.4,0,PAINT).box(3,2.6,4.2,3.2,4.6,0,0x3a3a3c).box(5.4,2.4,4.6,-1.6,4.6,0,0x9a9ca0);for(const x of [-3,3])for(const z of [-2.4,2.4])B.cyl(1.1,1.1,0.8,10,x,1.1,z,DARK,{rx:Math.PI/2});return B.geo();})();
  const TKN=4,trucks=new THREE.InstancedMesh(truckGeo,kit.vmat(),TKN);trucks.instanceMatrix.setUsage(THREE.DynamicDrawUsage);trucks.frustumCulled=false;add(trucks,'ramp');
  {const t0=rampPath.pts[0];lab('Haul ramp',t0[0],t0[1]+40,t0[2]);}

  // ---- the belt: pit floor, up the face, to the crusher, to the cells ----
  const CR={x:-1400,z:-1000},MRE={x:-600,z:-1000};
  const beltPts=(()=>{const dx=CR.x-PIT.x,dz=CR.z-PIT.z,L=Math.hypot(dx,dz),ux=dx/L,uz=dz/L;
    const Rc=pitRad(thC),a=[PIT.x+ux*Rc*0.2,0,PIT.z+uz*Rc*0.2],b=[PIT.x+ux*(Rc+50),0,PIT.z+uz*(Rc+50)];
    a[1]=ground(a[0],a[2])+8;b[1]=ground(b[0],b[2])+16;
    let lift=0;for(let i=0;i<=60;i++){const f=i/60,x=a[0]+(b[0]-a[0])*f,z=a[2]+(b[2]-a[2])*f,y=a[1]+(b[1]-a[1])*f;lift=Math.max(lift,ground(x,z)+5-y);}
    a[1]+=lift;b[1]+=lift;
    return [a,b,[CR.x-50,ground(CR.x-50,CR.z)+34,CR.z],[CR.x+40,ground(CR.x+40,CR.z)+12,CR.z],[MRE.x-240,ground(MRE.x-240,MRE.z)+20,MRE.z]];})();
  const belt=polyline(beltPts);
  {const B=kit.builder();const tr=[];
    for(let i=1;i<beltPts.length;i++){const a=beltPts[i-1],b=beltPts[i];B.beam(a,b,4.4,BELT);B.beam([a[0],a[1]+1.4,a[2]+2.4],[b[0],b[1]+1.4,b[2]+2.4],0.4,STEEL);
      const L=Math.hypot(b[0]-a[0],b[2]-a[2]);for(let s=15;s<L;s+=30){const f=s/L,x=a[0]+(b[0]-a[0])*f,z=a[2]+(b[2]-a[2])*f,y=a[1]+(b[1]-a[1])*f,gy=ground(x,z);if(y-gy>1.5)tr.push([x,gy,z,y]);}}
    for(const [x,gy,z,y] of tr){B.beam([x,gy,z-2],[x,y,z-2],0.7,STEEL);B.beam([x,gy,z+2],[x,y,z+2],0.7,STEEL);}
    add(kit.mesh(B.geo()),'belt');}
  const ore=(()=>{const n=Math.floor(belt.total/7),m=new THREE.InstancedMesh(new THREE.DodecahedronGeometry(1.2),new THREE.MeshLambertMaterial({color:0x6a6258}),n);m.userData.n=n;
    m.instanceMatrix.setUsage(THREE.DynamicDrawUsage);m.castShadow=true;group.add(m);return m;})();

  // ---- the crusher and separator ----
  {const B=kit.builder(),y=ground(CR.x,CR.z);
    B.box(70,40,50,CR.x,y+20,CR.z,CONC).box(40,12,40,CR.x-20,y+46,CR.z,RUST).cone(14,22,8,CR.x-50,y+30,CR.z,STEEL,{rx:Math.PI}).box(16,30,16,CR.x+30,y+15,CR.z+36,STEEL)
     .cyl(6,6,30,12,CR.x+10,y+15,CR.z-36,STEEL).cyl(6,6,30,12,CR.x+26,y+15,CR.z-36,STEEL);
    for(let i=0;i<4;i++)B.box(2,46,2,CR.x-34+i*22,y+23,CR.z+26,DARK);
    add(kit.mesh(B.geo()),'crusher');lab('Crusher and separator',CR.x,y+80,CR.z);}

  // ---- the roaster: a rotary kiln that drives the sulfur and carbon off the gravel before the cells ----
  const KL={x:-1150,z:-1110,len:150,r:6.5};let kiln=null;
  {const y=ground(KL.x,KL.z)+11,B=kit.builder(),Bs=kit.builder();
    kiln=new THREE.Group();kiln.position.set(KL.x,y,KL.z);kiln.rotation.z=-0.035;group.add(kiln);
    Bs.cyl(KL.r,KL.r,KL.len,24,0,0,0,RUST,{rz:Math.PI/2});for(const dx of [-50,0,50])Bs.torus(KL.r+0.6,0.6,dx,0,0,STEEL,{ry:Math.PI/2,rs:6,ts:28});
    for(let i=0;i<8;i++)Bs.box(KL.len*0.9,0.5,0.5,0,Math.cos(i/8*6.283)*(KL.r+0.1),Math.sin(i/8*6.283)*(KL.r+0.1),0x5a3a28);
    const shell=kit.mesh(Bs.geo());shell.userData.info=card('roaster');shadowed(shell);kiln.add(shell);pick.push(shell);
    // the frame it turns on: rollers under each tyre, the drive, the hoods at each end
    for(const dx of [-50,0,50]){const g=ground(KL.x+dx,KL.z);B.box(4,y-KL.r-g,14,KL.x+dx,(y-KL.r+g)/2,KL.z,CONC);}
    B.box(12,20,18,KL.x-KL.len/2-5,y,KL.z,0x6a6c70).box(14,24,20,KL.x+KL.len/2+6,y-2,KL.z,0x6a6c70).box(8,8,6,KL.x+10,y-KL.r-1,KL.z+10,DARK);
    // the gas off it: sulfur condensed in the tower and run out to a heap, the carbon (graphite) bagged for the steel
    const tx=KL.x+20,tz=KL.z-80,ty=ground(tx,tz);B.cyl(6,7,46,16,tx,ty+23,tz,WHITE).beam([KL.x-KL.len/2-5,y+10,KL.z],[tx,ty+40,tz],1.6,STEEL);
    B.cone(34,13,24,KL.x+110,ground(KL.x+110,KL.z-110)+5,KL.z-110,0xd8c048);
    add(kit.mesh(B.geo()),'roaster');glowAt(0xff8a30,22,0.7,KL.x+KL.len/2+13,y-3,KL.z,0.3);
    lab('Roaster: sulfur and carbon off',KL.x,y+40,KL.z);lab('Sulfur',KL.x+110,ground(KL.x+110,KL.z-110)+40,KL.z-110);}

  // ---- the electrolysis cells ----
  const cellTops=[];
  {const B=kit.builder(),T=kit.builder();
    for(let row=0;row<2;row++)for(let i=0;i<10;i++){const x=MRE.x-200+i*42,z=MRE.z-36+row*72,y=ground(x,z);
      B.cyl(8,9,18,16,x,y+9,z,0x4a4646).cyl(9.5,9.5,2,16,x,y+18.5,z,0x8a5a3a).box(2,6,22,x+10,y+13,z+(row?-12:12),COPPER);
      T.cyl(6.4,6.4,0.6,16,x,y+19.7,z,0xffa040);cellTops.push([x,y+22,z]);}
    B.box(430,2,3,MRE.x-11,ground(MRE.x,MRE.z)+20,MRE.z-12,COPPER).box(430,2,3,MRE.x-11,ground(MRE.x,MRE.z)+20,MRE.z+12,COPPER)
     .box(60,26,90,MRE.x+240,ground(MRE.x+240,MRE.z)+13,MRE.z,CONC);
    add(kit.mesh(B.geo()),'cells');
    const tops=new THREE.Mesh(T.geo(),new THREE.MeshBasicMaterial({vertexColors:true}));tops.userData.info=card('cells');group.add(tops);pick.push(tops);
    for(const [x,y,z] of cellTops)glowAt(0xff7a20,34,0.55,x,y,z,0.25);
    lab('Molten regolith electrolysis',MRE.x-200,ground(MRE.x,MRE.z)+70,MRE.z);}
  // the ladle crane: a gantry over both rows on rails, its trolley carrying a ladle of metal from the taps to the casting end
  const crane=new THREE.Group();
  {const B=kit.builder(),y0=ground(MRE.x,MRE.z);for(const s of [-1,1]){B.box(2,36,2,0,18,s*54,PAINT).box(2,36,2,-14,18,s*54,PAINT).box(16,2,2,-7,35,s*54,PAINT);}
    B.box(3,3,112,0,37,0,PAINT).box(3,3,112,-14,37,0,PAINT);const m=kit.mesh(B.geo());m.userData.info=card('crane');shadowed(m);crane.add(m);pick.push(m);
    crane.position.set(MRE.x,y0,MRE.z);group.add(crane);
    const T=kit.builder();T.box(16,3,6,0,0,0,DARK).beam([-3,-1,0],[-3,-16,0],0.3,STEEL).beam([3,-1,0],[3,-16,0],0.3,STEEL).cyl(3.2,2.6,5,14,0,-19,0,0x3a3434);
    const trolley=kit.mesh(T.geo());trolley.position.set(-7,38,0);crane.add(trolley);crane.userData.trolley=trolley;
    const hot=new THREE.Mesh(new THREE.CircleGeometry(2.8,14),new THREE.MeshBasicMaterial({color:0xffa040}));hot.rotation.x=-Math.PI/2;hot.position.y=-16.4;trolley.add(hot);
    const g=kit.glow(0xff8a30,16,0.7);g.position.y=-15;trolley.add(g);
    // the rails it runs on
    const R=kit.builder();for(const s of [-1,1])R.box(400,0.8,1.2,MRE.x-11,y0+0.4,MRE.z+s*54,STEEL);add(kit.mesh(R.geo()),'crane');}
  // the oxygen, kept in spheres
  {const B=kit.builder();for(let i=0;i<6;i++){const x=MRE.x-180+i*44,z=MRE.z-300,y=ground(x,z);B.sphere(14,x,y+20,z,WHITE,{seg:20});
      for(let k=0;k<4;k++){const a=k*Math.PI/2+0.4;B.beam([x+Math.cos(a)*10,y,z+Math.sin(a)*10],[x+Math.cos(a)*9,y+18,z+Math.sin(a)*9],1,STEEL);}}
    const y=ground(MRE.x,MRE.z-150);B.beam([MRE.x-200,y+6,MRE.z-280],[MRE.x-200,y+6,MRE.z-40],1.2,WHITE);
    add(kit.mesh(B.geo()),'oxygen');lab('Oxygen',MRE.x-70,y+58,MRE.z-300);}
  // hot metal from the cells to the mill: ingots, cooling as they go
  const ingotPath=polyline([[MRE.x+270,ground(MRE.x+270,MRE.z)+8,MRE.z],[150,ground(150,-820)+8,-820],[210,ground(210,-640)+8,-640]]);
  {const B=kit.builder();for(let i=1;i<ingotPath.pts.length;i++){const a=ingotPath.pts[i-1],b=ingotPath.pts[i];B.beam([a[0],a[1]-1.2,a[2]],[b[0],b[1]-1.2,b[2]],3,BELT);
      const L=Math.hypot(b[0]-a[0],b[2]-a[2]);for(let s=10;s<L;s+=25){const f=s/L,x=a[0]+(b[0]-a[0])*f,z=a[2]+(b[2]-a[2])*f;B.beam([x,ground(x,z),z],[x,a[1]+(b[1]-a[1])*f-2,z],0.6,STEEL);}}
    add(kit.mesh(B.geo()),'belt');}
  const ingots=new THREE.InstancedMesh(new THREE.BoxGeometry(3,1,1.6),new THREE.MeshBasicMaterial({color:0xffffff}),Math.floor(ingotPath.total/9));
  ingots.instanceMatrix.setUsage(THREE.DynamicDrawUsage);group.add(ingots);

  // ---- the solar furnace: a tower and its field of mirrors ----
  let HEL=null,PVI=null;
  const TW={x:500,z:-2200,h:150};const twY=ground(TW.x,TW.z),RCV=new THREE.Vector3(TW.x,twY+TW.h+12,TW.z);
  {const B=kit.builder();B.cyl(9,14,TW.h,16,TW.x,twY+TW.h/2,TW.z,CONC).box(24,26,24,TW.x,twY+TW.h+12,TW.z,DARK).box(30,3,30,TW.x,twY+TW.h-2,TW.z,STEEL)
     .cyl(1.5,1.5,TW.h,8,TW.x+16,twY+TW.h/2,TW.z,WHITE).cyl(1.5,1.5,TW.h,8,TW.x-16,twY+TW.h/2,TW.z,WHITE);
    add(kit.mesh(B.geo()),'furnace');
    const R=new THREE.Mesh(new THREE.BoxGeometry(24.4,18,24.4),new THREE.MeshBasicMaterial({color:0xfff0d0}));R.position.copy(RCV);group.add(R);
    glowAt(0xfff0c0,260,0.9,RCV.x,RCV.y,RCV.z,0.05);glowAt(0xffb060,900,0.25,RCV.x,RCV.y,RCV.z,0.08);lab('Solar furnace',TW.x,twY+TW.h+60,TW.z);}
  // The Sun goes round the sky, so the field goes all round the tower: at any hour the side away from the Sun does most of
  // the work, its mirrors turned nearly square to it, and the side toward it least, its mirrors nearly flat.
  {const pos=[],rd=[150,-820,480,-2060];const offRoad=(x,z)=>{const dx=rd[2]-rd[0],dz=rd[3]-rd[1],t=clamp(((x-rd[0])*dx+(z-rd[1])*dz)/(dx*dx+dz*dz),0,1);return Math.hypot(x-rd[0]-dx*t,z-rd[1]-dz*t)>16;};
    for(let r=130,row=0;r<780;r+=19,row++){const n=Math.floor(2*Math.PI*r/17);for(let i=0;i<n;i++){const a=(i+(row%2?0.5:0))/n*Math.PI*2;const x=TW.x+Math.cos(a)*r,z=TW.z+Math.sin(a)*r;if(offRoad(x,z))pos.push([x,ground(x,z),z]);}}
    const mir=new THREE.InstancedMesh(new THREE.BoxGeometry(11,7.5,0.25),new THREE.MeshPhongMaterial({color:0x9aa8b8,specular:0xffffff,shininess:220,emissive:0x101418}),pos.length);
    const ped=new THREE.InstancedMesh(new THREE.CylinderGeometry(0.4,0.7,5,6),new THREE.MeshLambertMaterial({color:STEEL}),pos.length);
    const m=new THREE.Matrix4(),q=new THREE.Quaternion(),v=new THREE.Vector3(),n=new THREE.Vector3(),one=new THREE.Vector3(1,1,1),Z=new THREE.Vector3(0,0,1);let cs=0;
    pos.forEach(([x,y,z],i)=>{v.set(x,y+5.5,z);n.copy(RCV).sub(v).normalize().add(S).normalize();cs+=n.dot(S);q.setFromUnitVectors(Z,n);m.compose(v,q,one);mir.setMatrixAt(i,m);
      m.makeTranslation(x,y+2.5,z);ped.setMatrixAt(i,m);});
    VAL.helioN=pos.length.toLocaleString('en');VAL.helioCos=Math.round(cs/pos.length*100);VAL.helioMW=Math.round(pos.length*82.5*9100*cs/pos.length*0.8/1e6);
    mir.userData.info=card('heliostats');mir.userData.k='heliostats';add(mir,null);add(ped,null);pick.push(mir);HEL={mir,pos};}

  // ---- the mill, the coils and the slug press ----
  const ML={x:400,z:-600},SP={x:700,z:-200};
  {const B=kit.builder(),y=ground(ML.x,ML.z),T=kit.builder();
    B.box(360,26,60,ML.x,y+13,ML.z,0x6a6c70).box(360,6,16,ML.x,y+29,ML.z,STEEL);
    for(let i=0;i<9;i++)B.box(3,30,64,ML.x-180+i*45,y+15,ML.z,DARK);
    T.box(320,2.4,0.4,ML.x,y+9,ML.z-30.3,0xff9a40).box(320,2.4,0.4,ML.x,y+9,ML.z+30.3,0xff9a40);
    for(let r=0;r<4;r++)for(let i=0;i<10;i++)B.cyl(3,3,6,14,ML.x+196+i*7,y+3+r*0,ML.z-24+r*16,0xd0d4d8,{rx:Math.PI/2});
    add(kit.mesh(B.geo()),'mill');const t=new THREE.Mesh(T.geo(),new THREE.MeshBasicMaterial({vertexColors:true}));t.userData.info=card('mill');group.add(t);pick.push(t);
    lab('Rolling mill and film line',ML.x-160,y+60,ML.z);
    const yS=ground(SP.x,SP.z);const C2=kit.builder();C2.box(80,30,60,SP.x,yS+15,SP.z,CONC).box(20,44,20,SP.x-30,yS+22,SP.z-20,STEEL).cyl(4,4,40,10,SP.x+30,yS+20,SP.z+22,DARK);
    add(kit.mesh(C2.geo()),'press');lab('Slug press',SP.x,yS+64,SP.z);}

  // ---- the driver yard ----
  // Each rail is level, at the height of the highest ground under it plus the piers' clearance.
  const o2=[0,0];for(const r of RAIL){let y=-1e9;for(let s=-60;s<=LEN+BRAKE+80;s+=40)for(const off of [0,RET]){railAt(r,s,off,o2);y=Math.max(y,ground(o2[0],o2[1]));}r.y=y+5;}
  const yHub=ground(HUB.x,HUB.z),COILD=3,FIRE=RAIL[0];
  {const B=kit.builder(),o=[0,0];
    // the magazine: a round store the slug belt fills, and a feeder from it to each breech
    B.cyl(48,52,22,32,HUB.x,yHub+11,HUB.z,CONC).cyl(50,50,2,32,HUB.x,yHub+23,HUB.z,STEEL).cyl(6,6,36,12,HUB.x,yHub+40,HUB.z,STEEL).sphere(5,HUB.x,yHub+60,HUB.z,WHITE);
    for(const r of RAIL){const L=r.len,hd=r.hd,full=LEN+BRAKE;
      // piers the whole planned length (on the rail being laid too), every 30 m
      for(let s=-40;s<=full+40;s+=30){railAt(r,s,0,o);const g=ground(o[0],o[1]);if(r.y-2.4-g>0.2)B.box(1.4,r.y-2.4-g,1.4,o[0],(r.y-2.4+g)/2,o[1],CONC);
        if(!r.building){railAt(r,s,RET,o);const g2=ground(o[0],o[1]);if(r.y-3.2-g2>0.2)B.box(1,r.y-3.2-g2,1,o[0],(r.y-3.2+g2)/2,o[1],CONC);}}
      // the guideway: a box girder with a trough on it, as far as it is laid; the coils go round the trough (instanced, below)
      railAt(r,(L-40)/2,0,o);B.box(L+40,1.6,2.6,o[0],r.y-1.6,o[1],0x5a5c60,{ry:hd});
      for(const sd of [-1.15,1.15]){railAt(r,(L-40)/2,sd,o);B.box(L+40,0.9,0.18,o[0],r.y-0.4,o[1],STEEL,{ry:hd});}
      // the breech: a hall on the ground round the rail's start, the feeder in at its roof, the flywheels beside it
      railAt(r,-28,0,o);{const g=ground(o[0],o[1]);B.box(44,r.y+5-g,16,o[0],(r.y+5+g)/2,o[1],0x6a6c70,{ry:hd});}
      railAt(r,-40,0,o);B.beam([HUB.x+r.dx*50,yHub+20,HUB.z+r.dz*50],[o[0],r.y+5.5,o[1]],1.4,BELT);
      for(let i=0;i<3;i++){railAt(r,-34+i*17,-24,o);const g=ground(o[0],o[1]);B.cyl(7,7,4,20,o[0],g+2,o[1],0x8a8c90).cyl(1.4,1.4,6,8,o[0],g+3,o[1],DARK);}
      railAt(r,-10,-24,o);B.box(20,8,12,o[0],ground(o[0],o[1])+4,o[1],0x4a4c50,{ry:hd});
      // coil drivers: a cabinet of switches and capacitors every 400 m beside the accelerator, a lamp on each
      r.lamps=[];for(let s=200;s<Math.min(L,LEN);s+=400){railAt(r,s,-8,o);const g=ground(o[0],o[1]);B.box(6,4,3,o[0],g+2,o[1],PAINT,{ry:hd});
        const p=[0,0];railAt(r,s,-1.3,p);B.beam([o[0],g+3.6,o[1]],[p[0],r.y-1,p[1]],0.3,DARK);r.lamps.push([o[0],g+4.6,o[1],s]);}
      if(!r.building){
        // the return track, lower and lighter, the loop at the far end where the bucket crosses to it, the stop
        railAt(r,(L-40)/2,RET,o);B.box(L+20,1,1.6,o[0],r.y-2.6,o[1],0x5a5c60,{ry:hd});
        let prev=null;for(let i=0;i<=8;i++){const th=i/8*Math.PI,p=[0,0];railAt(r,L+10+Math.sin(th)*9,RET/2-Math.cos(th)*RET/2,p);const q=[p[0],r.y-1.6-1.0*i/8,p[1]];if(prev)B.beam(prev,q,1.2,0x5a5c60);prev=q;}
        railAt(r,L+28,RET/2,o);{const g=ground(o[0],o[1]);B.box(10,r.y+2-g,RET+12,o[0],(r.y+2+g)/2,o[1],CONC,{ry:hd});}
        // the muzzle: a gantry over the rail where the bucket lets go and the brake begins, with the aiming beacons
        for(const sd of [-6,6]){railAt(r,LEN,sd,o);const g=ground(o[0],o[1]);B.box(0.8,r.y+8-g,0.8,o[0],(r.y+8+g)/2,o[1],STEEL);}
        railAt(r,LEN,0,o);B.box(0.8,0.8,13,o[0],r.y+8,o[1],STEEL,{ry:hd});
      }else{
        // the rail being laid: the layer, a gantry astride the end of the guideway, and coil stacks waiting ahead of it
        for(const sd of [-7,7]){railAt(r,L+6,sd,o);const g=ground(o[0],o[1]);B.box(1.6,r.y+10-g,1.6,o[0],(r.y+10+g)/2,o[1],PAINT);}
        railAt(r,L+6,0,o);B.box(4,2.4,16,o[0],r.y+10,o[1],PAINT,{ry:hd}).box(3,2,2.4,o[0],r.y+6,o[1],DARK,{ry:hd});
        for(let s=L+60;s<LEN;s+=150){railAt(r,s,14,o);const g=ground(o[0],o[1]);for(let k=0;k<3;k++)B.cyl(1,1,0.3,12,o[0],g+0.2+k*0.34,o[1],COPPER);B.box(3.4,0.4,3.4,o[0],g+0.1,o[1],0x6a5a48);}
      }}
    add(kit.mesh(B.geo()),'driver');
    const nC=RAIL.reduce((n,r)=>n+Math.floor(r.len/COILD),0),coils=new THREE.InstancedMesh(new THREE.TorusGeometry(0.9,0.14,4,12),new THREE.MeshLambertMaterial({color:0xffffff}),nC);
    const m=new THREE.Matrix4(),cu=new THREE.Color(COPPER),gr=new THREE.Color(0x6a6c70);let i=0;
    for(const r of RAIL){const rot=Math.atan2(r.dx,r.dz);for(let s=0;s+COILD<=r.len;s+=COILD,i++){railAt(r,s,0,o);m.makeRotationY(rot).setPosition(o[0],r.y+0.3,o[1]);coils.setMatrixAt(i,m);coils.setColorAt(i,s<LEN?cu:gr);}}
    coils.frustumCulled=false;coils.userData.info=card('driver');group.add(coils);pick.push(coils);
    const ln=(r,s)=>{railAt(r,s,0,o);return [o[0],r.y,o[1]];};
    const dayN=k=>Math.round(k*176/NR);
    for(const r of RAIL){const [x,y,z]=ln(r,Math.min(r.len,LEN)*0.45);
      lab(r.k===0?'Rail 1: firing, at the Sun\'s bearing':r.building?'Rail '+(r.k+1)+': being laid (its turn in '+dayN(r.k)+' days)':'Rail '+(r.k+1)+': its turn in '+dayN(r.k)+' days',x,y+40,z);}
    lab('Magazine',HUB.x,yHub+90,HUB.z);{const [x,y,z]=ln(FIRE,-30);lab('Breech, flywheels',x,y+30,z);}{const [x,y,z]=ln(FIRE,LEN);lab('Muzzle: '+(LEN/1000).toFixed(1)+' km on, at '+(vOut/1000).toFixed(1)+' km/s',x,y+30,z);}
    {const [x,y,z]=ln(FIRE,LEN+BRAKE*0.6);lab('Brake, and the loop back',x,y+24,z);}}
  VAL.len=(LEN/1000).toFixed(1);VAL.brake=(BRAKE/1000).toFixed(1);VAL.g=Math.round(acc/9.81);VAL.bg=Math.round(bAcc/9.81);VAL.te=(vOut/acc).toFixed(1);VAL.v=(vOut/1000).toFixed(1);
  const SLUG=DR.slugKg||900,BUCK=DR.bucketKg||300,shotDt=DR.interval||1;
  VAL.slug=SLUG;VAL.gj=(0.5*SLUG*vOut*vOut/1e9).toFixed(1);VAL.gw=Math.round(0.5*(SLUG+BUCK)*vOut*vOut/shotDt/1e9);VAL.mt=Math.round(SLUG/shotDt*3.156e7/1e9);VAL.days=Math.round(176/NR);VAL.rails=NR;
  // the slugs: the belt from the press to the magazine (sampled every 60 m along the ground), then the feeder to the rail that fires
  const dense=(pts,step,h)=>{const out=[];for(let i=1;i<pts.length;i++){const [ax,az]=pts[i-1],[bx,bz]=pts[i],n=Math.max(1,Math.round(Math.hypot(bx-ax,bz-az)/step));
      for(let k=(i===1?0:1);k<=n;k++){const x=ax+(bx-ax)*k/n,z=az+(bz-az)*k/n;out.push([x,ground(x,z)+h,z]);}}return out;};
  const feedA=[HUB.x+FIRE.dx*50,yHub+20,HUB.z+FIRE.dz*50],feedB=(()=>{const o=[0,0];railAt(FIRE,-40,0,o);return [o[0],FIRE.y+5.5,o[1]];})();
  const beltPts2=dense([[SP.x+40,SP.z],[900,600],[1700,1500],[2200,2200],[HUB.x+60,HUB.z-310]],60,6);
  const slugPath=polyline(beltPts2.concat([[HUB.x+30,yHub+20,HUB.z-50],feedA,feedB]));
  {const B=kit.builder();for(let i=1;i<beltPts2.length;i++){const a=beltPts2[i-1],b=beltPts2[i];B.beam([a[0],a[1]-1,a[2]],[b[0],b[1]-1,b[2]],2.4,BELT);
      const L=Math.hypot(b[0]-a[0],b[2]-a[2]);for(let s=10;s<L;s+=30){const f=s/L,x=a[0]+(b[0]-a[0])*f,z=a[2]+(b[2]-a[2])*f;B.beam([x,ground(x,z),z],[x,a[1]+(b[1]-a[1])*f-2,z],0.6,STEEL);}}
    const e=beltPts2[beltPts2.length-1];B.beam([e[0],e[1]-1,e[2]],[HUB.x+30,yHub+19,HUB.z-50],2.4,BELT);
    add(kit.mesh(B.geo()),'slugs');lab('Slug belt to the yard',1700,ground(1700,1500)+50,1500);}
  const slugGeo=(()=>{const B=kit.builder();B.cyl(0.38,0.38,0.9,10,0,0,0,0x3a3836,{rz:Math.PI/2}).cyl(0.4,0.4,0.14,10,0.25,0,0,0xa8acb0,{rz:Math.PI/2});return B.geo();})();
  const slugs=new THREE.InstancedMesh(slugGeo,kit.vmat(),Math.floor(slugPath.total/6));slugs.instanceMatrix.setUsage(THREE.DynamicDrawUsage);slugs.frustumCulled=false;group.add(slugs);
  // buckets on the rail that fires: a cradle with the armature rings the coils push on; the slug rides in it to the muzzle
  const bucketGeo=(()=>{const B=kit.builder();B.box(2.2,0.3,1.0,0,-0.35,0,0x9a9ca0).box(2.2,0.6,0.12,0,0,-0.5,0x9a9ca0).box(2.2,0.6,0.12,0,0,0.5,0x9a9ca0)
    .torus(0.72,0.12,-0.85,0,0,COPPER,{ry:Math.PI/2,rs:4,ts:12}).torus(0.72,0.12,0.85,0,0,COPPER,{ry:Math.PI/2,rs:4,ts:12});return B.geo();})();
  const SLOTS=4;
  const buckets=new THREE.InstancedMesh(bucketGeo,kit.vmat(),SLOTS);buckets.instanceMatrix.setUsage(THREE.DynamicDrawUsage);buckets.frustumCulled=false;add(buckets,'driver');
  const flying=new THREE.InstancedMesh(slugGeo,kit.vmat(),SLOTS);flying.instanceMatrix.setUsage(THREE.DynamicDrawUsage);flying.frustumCulled=false;group.add(flying);
  // a slug in flight is only a glint of sunlight: drawn as a faint streak, as a long exposure would catch it
  const tracers=new THREE.InstancedMesh(new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({color:0xfff0d8,transparent:true,opacity:0.4,blending:THREE.AdditiveBlending,depthWrite:false}),SLOTS);
  tracers.instanceMatrix.setUsage(THREE.DynamicDrawUsage);tracers.frustumCulled=false;tracers.userData.noWire=true;group.add(tracers);
  const lamps=FIRE.lamps.map(([x,y,z,s])=>{const g=kit.glow(0xffb040,7,0.1);g.position.set(x,y,z);group.add(g);return [g,s];});
  const RET_V=60,retN=Math.ceil(FIRE.len/(RET_V*shotDt));
  const returns=new THREE.InstancedMesh(bucketGeo,kit.vmat(),retN);returns.instanceMatrix.setUsage(THREE.DynamicDrawUsage);returns.frustumCulled=false;group.add(returns);

  // ---- the haulers and the slag heaps ----
  const heaps=[[-1700,600,200,60],[-2200,350,160,45],[-2050,850,140,40]];
  const heapG=[];
  {for(const [x,z,r,h] of heaps){const y=ground(x,z),B=kit.builder();B.cone(r,h,28,0,h/2-4,0,0x262322);const m=kit.mesh(B.geo());m.position.set(x,y,z);add(m,'slag');heapG.push(m);
      for(let i=0;i<5;i++){const a=rnd()*6.28,g=glowAt(0xff5a10,14,0.5,0,0,0,0.4);group.remove(g);g.position.set(Math.cos(a)*r*0.5,h*0.5,Math.sin(a)*r*0.5);m.add(g);}}
    lab('Slag heaps',-1950,ground(-1950,600)+110,600);}
  const haulPath=polyline([[-560,0,-880],[-900,0,-520],[-1300,0,-80],[-1680,0,330],[-1560,0,420],[-1180,0,60],[-740,0,-520],[-470,0,-860]].map(p=>[p[0],ground(p[0],p[2]),p[2]]));
  const haulGeo=(()=>{const B=kit.builder();B.box(16,2.4,6.4,0,3,0,0x5a5c60).box(4,4,6,6.5,6,0,PAINT).box(9,4.4,5.6,-2.5,6.4,0,0x3a3434);
    for(const x of [-5.5,0,5.5])for(const z of [-3.4,3.4])B.cyl(1.7,1.7,1.4,12,x,1.7,z,DARK,{rx:Math.PI/2});return B.geo();})();
  const HN=12,haulers=new THREE.InstancedMesh(haulGeo,kit.vmat(),HN),pots=new THREE.InstancedMesh(new THREE.BoxGeometry(8.4,0.3,5),new THREE.MeshBasicMaterial({color:0xff6a20}),HN);
  haulers.instanceMatrix.setUsage(THREE.DynamicDrawUsage);pots.instanceMatrix.setUsage(THREE.DynamicDrawUsage);haulers.castShadow=true;add(haulers,'haulers');group.add(pots);

  // ---- power: the panels, the radiators, the lines ----
  // Square to the Sun at Mercury a panel would run at some 270 C; these are tilted back from it by PVOFF (as MESSENGER's
  // were), which keeps them near 160 C and lays them almost flat, in rows across the Sun's bearing, turning with it.
  const PV={x0:2400,x1:7400,z0:-3600,z1:-700},PVOFF=(K.panelOff!=null?K.panelOff:65)*Math.PI/180;
  {const pos=[],W=new THREE.Vector3(-Sh.z,0,Sh.x),cx=(PV.x0+PV.x1)/2,cz=(PV.z0+PV.z1)/2;
    for(let u=-3600;u<=3600;u+=40)for(let w=-3600;w<=3600;w+=64){const x=cx+Sh.x*u+W.x*(w+(Math.round(u/40)%2?32:0)),z=cz+Sh.z*u+W.z*(w+(Math.round(u/40)%2?32:0));
      if(x<PV.x0||x>PV.x1||z<PV.z0||z>PV.z1)continue;pos.push([x,ground(x,z),z]);}
    const panGeo=(()=>{const B=kit.builder();B.box(60,20,0.15,0,0,0.1,0x14204a).box(60,20,0.15,0,0,-0.1,0x9a9ca0);for(let i=0;i<5;i++)B.box(0.5,20,0.5,-28+i*14,0,-0.4,STEEL);return B.geo();})();
    const pan=new THREE.InstancedMesh(panGeo,new THREE.MeshPhongMaterial({vertexColors:true,specular:0x8090c0,shininess:90}),pos.length);
    const post=new THREE.InstancedMesh(new THREE.CylinderGeometry(0.35,0.5,5,6),new THREE.MeshLambertMaterial({color:STEEL}),pos.length*2);
    const m=new THREE.Matrix4(),q=new THREE.Quaternion().setFromEuler(new THREE.Euler(-(sunEl+PVOFF),sunRy,0,'YXZ')),one=new THREE.Vector3(1,1,1),v=new THREE.Vector3(),side=new THREE.Vector3(1,0,0).applyQuaternion(q);
    pos.forEach(([x,y,z],i)=>{v.set(x,y+5.2,z);m.compose(v,q,one);pan.setMatrixAt(i,m);for(const s of [-1,1]){m.makeTranslation(x+side.x*26*s,y+2.5,z+side.z*26*s);post.setMatrixAt(i*2+(s>0?1:0),m);}});
    add(pan,'panels');add(post,null);pan.userData.n=pos.length;PVI={pan,pos};lab('Thin-film panels',(PV.x0+PV.x1)/2,ground(4900,-2150)+60,(PV.z0+PV.z1)/2);
    const km2=pos.length*1200/1e6;VAL.pvN=pos.length;VAL.pvKm2=km2.toFixed(1);VAL.pvOff=Math.round(PVOFF*180/Math.PI);VAL.pvGW=(km2*1e6*9100*Math.cos(PVOFF)*0.2/1e9).toFixed(1);}
  {const B=kit.builder(),R={x:2000,z:300};const across=new THREE.Vector3(-Sh.z,0,Sh.x);
    for(let i=0;i<30;i++){const x=R.x+across.x*(i-15)*18,z=R.z+across.z*(i-15)*18,y=ground(x,z);B.box(0.8,38,120,x,y+21,z,0x6a5048,{ry:sunRy});B.cyl(0.6,0.6,4,6,x,y+1,z,STEEL);}
    const rad=kit.mesh(B.geo(),kit.vmat({emissive:0x140402}));add(rad,'radiators');lab('Radiators, edge-on to the Sun',R.x,ground(R.x,R.z)+70,R.z);}
  // the lines, pylon to pylon, from the panels to the cells and to the flywheels
  {const B=kit.builder(),pts=[];const runs=[[[2400,-1700],[1200,-1450],[0,-1250],[-380,-1080]],[[1500,-1400],[1350,-200],[1500,1450],[2400,2250],[2350,6600]]];
    const lines=new THREE.Group();lines.userData.noWire=true;const lm=new THREE.LineBasicMaterial({color:0x1a1a1a});
    for(const run of runs){const P=[];for(let i=1;i<run.length;i++){const [ax,az]=run[i-1],[bx,bz]=run[i],L=Math.hypot(bx-ax,bz-az),n=Math.max(1,Math.round(L/280));
        for(let k=(i===1?0:1);k<=n;k++){const x=ax+(bx-ax)*k/n,z=az+(bz-az)*k/n;P.push([x,ground(x,z),z,Math.atan2(-(bz-az),bx-ax)]);}}
      for(const [x,y,z,h] of P){B.cyl(0.8,2.2,38,4,x,y+19,z,STEEL,{ry:h}).box(1,1,16,x,y+36,z,STEEL,{ry:h});}
      for(const off of [-7,0,7])for(let i=1;i<P.length;i++){const a=P[i-1],b=P[i],g=[];const ox=Math.sin(a[3])*off,oz=Math.cos(a[3])*off;
        for(let k=0;k<=12;k++){const f=k/12;g.push(new THREE.Vector3(a[0]+(b[0]-a[0])*f+ox,a[1]+(b[1]-a[1])*f+36-14*4*f*(1-f),a[2]+(b[2]-a[2])*f+oz));}
        lines.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(g),lm));}}
    add(kit.mesh(B.geo()),'lines');group.add(lines);}

  // ---- the seed factory and the twin it is laying out ----
  const SF={x:-400,z:1700};
  {const B=kit.builder(),y=ground(SF.x,SF.z);
    B.box(240,50,120,SF.x,y+25,SF.z,0x7a7c80).box(240,8,30,SF.x,y+54,SF.z,STEEL).box(4,44,90,SF.x+121,y+22,SF.z,0x1a1410);
    for(let i=0;i<4;i++)B.cyl(10,10,30,14,SF.x-90+i*40,y+65,SF.z-40,0x8a8c90);
    // a coil line in a lean-to on its side: the coils for the rail being laid go out on flatbeds
    B.box(120,18,40,SF.x+40,y+9,SF.z+80,0x6a6c70);for(let i=0;i<5;i++)B.torus(0.9,0.14,SF.x-10+i*22,y+1.2,SF.z+112,COPPER,{rx:Math.PI/2,rs:4,ts:12});
    add(kit.mesh(B.geo()),'seed');lab('Seed factory',SF.x,y+90,SF.z);}
  // new machines driving out of the seed factory, toward the pit
  const outPath=polyline([[SF.x+130,0,SF.z],[SF.x+300,0,SF.z-300],[-800,0,900],[-1500,0,-200],[-1750,0,-700]].map(p=>[p[0],ground(p[0],p[2]),p[2]]));
  const crewPath=polyline([[-200,0,600],[900,0,600],[1700,0,1450],[2250,0,2150],[HUB.x+110,0,HUB.z-280]].map(p=>[p[0],ground(p[0],p[2]),p[2]]));
  const roverGeo=(()=>{const B=kit.builder();B.box(7,2.2,3.6,0,2.2,0,WHITE).box(2.4,1.6,3.2,2.6,3.9,0,GLASS);for(const x of [-2.4,2.4])for(const z of [-1.9,1.9])B.cyl(0.9,0.9,0.7,10,x,0.9,z,DARK,{rx:Math.PI/2});return B.geo();})();
  const RN=5,rovers=new THREE.InstancedMesh(roverGeo,kit.vmat(),RN);rovers.instanceMatrix.setUsage(THREE.DynamicDrawUsage);rovers.frustumCulled=false;add(rovers,'rover');
  const newbies=new THREE.InstancedMesh(haulGeo,kit.vmat(),4);newbies.instanceMatrix.setUsage(THREE.DynamicDrawUsage);add(newbies,'seed');

  // ---- where the people are: a buried station, and the lander that started it ----
  {const B=kit.builder(),x0=-200,z0=600,y=ground(x0,z0);
    for(const [dx,dz,r] of [[0,0,22],[50,10,16],[-40,30,14]]){B.sphere(r,x0+dx,y-r*0.3,z0+dz,0x3a3632,{seg:24});}
    B.cyl(0.8,0.8,24,6,x0+20,y+12,z0-40,STEEL).sphere(7,x0+20,y+26,z0-40,WHITE,{seg:14});
    add(kit.mesh(B.geo()),'station');for(let i=0;i<6;i++)glowAt(0xffe0a0,6,0.9,x0-30+i*12,y+4,z0-21,0);lab('Control station',x0,y+50,z0);
    const xp=-1600,zp=1800,yp=ground(xp,zp),L=kit.builder();
    L.cyl(45,45,0.6,40,xp,yp+0.3,zp,0x4a4844).cyl(5,6,12,12,xp,yp+14,zp,0xa09a90).cyl(3,5,5,12,xp,yp+5.5,zp,DARK).sphere(3.4,xp+6,yp+10,zp,WHITE).sphere(3.4,xp-6,yp+10,zp,WHITE);
    for(let k=0;k<4;k++){const a=k*Math.PI/2+0.78;L.beam([xp+Math.cos(a)*4,yp+10,zp+Math.sin(a)*4],[xp+Math.cos(a)*11,yp+0.5,zp+Math.sin(a)*11],0.5,STEEL);}
    add(kit.mesh(L.geo()),'lander');lab('Year 0: the seed',xp,yp+40,zp);}

  // ---- the spaceport: three pads in blast berms, the crew hopper, a cargo lander, propellant in the shade ----
  const icePath=polyline([[SPP.x+140,0,SPP.z+170],[-3300,0,4400],[-3900,0,4900],[-4400,0,5500]].map(p=>[p[0],ground(p[0],p[2]),p[2]]));
  const hopper=new THREE.Group(),hopPlume=kit.glow(0xffd8b0,30,0);
  {const B=kit.builder(),y=ground(SPP.x,SPP.z);
    for(const [dx,dz] of [[-150,0],[0,-90],[150,0]]){const x=SPP.x+dx,z=SPP.z+dz,yy=ground(x,z);
      B.cyl(32,32,0.8,40,x,yy+0.4,z,CONC).torus(48,5,x,yy+1,z,0x3a3632,{rx:Math.PI/2,s:[1,1,0.45],ts:40,rs:6});
      for(let i=0;i<8;i++){const a=i/8*Math.PI*2;glowAt(0xffe8c0,5,0.8,x+Math.cos(a)*30,yy+1.2,z+Math.sin(a)*30);}}
    // a cargo lander on the east pad
    {const x=SPP.x+150,z=SPP.z,yy=ground(x,z);B.box(18,9,18,x,yy+9,z,0x8a8a84).cyl(5,7,5,12,x,yy+2.5,z,DARK);
      for(let k=0;k<4;k++){const a=k*Math.PI/2+0.78;B.beam([x+Math.cos(a)*9,yy+8,z+Math.sin(a)*9],[x+Math.cos(a)*16,yy+0.4,z+Math.sin(a)*16],0.7,STEEL);}
      for(const s of [-1,1])B.sphere(4,x+s*5,yy+16,z,WHITE,{seg:12});}
    // propellant: oxygen from the cells and hydrogen from the ice, in spheres under a sunshade
    for(let i=0;i<6;i++){const x=SPP.x-60+(i%3)*26,z=SPP.z+150+Math.floor(i/3)*26,yy=ground(x,z);B.sphere(10,x,yy+12,z,i<3?0xd8d8d0:0xb8c8d8,{seg:18}).cyl(1.2,1.2,3,6,x,yy+1.5,z,STEEL);}
    B.box(100,1,80,SPP.x-34,ground(SPP.x,SPP.z+163)+30,SPP.z+163,WHITE);for(const [ax,az] of [[-82,126],[14,126],[-82,200],[14,200]])B.cyl(0.8,0.8,30,6,SPP.x+ax,ground(SPP.x+ax,SPP.z+az)+15,SPP.z+az,STEEL);
    // the ice road's end: the water tanks and the plant that splits it
    for(let i=0;i<3;i++){const x=SPP.x+120+i*14,z=SPP.z+175,yy=ground(x,z);B.cyl(6,6,40,16,x,yy+7,z,0xa8a8a0,{rx:Math.PI/2});}
    B.box(40,14,30,SPP.x+90,ground(SPP.x+90,SPP.z+230)+7,SPP.z+230,0x7a7c80).cyl(1,1,90,6,SPP.x+30,ground(SPP.x+30,SPP.z+175)+8,SPP.z+175,STEEL,{rz:Math.PI/2});
    // the blockhouse, bermed, with its window slit to the pads
    B.box(50,12,24,SPP.x-40,y+4,SPP.z+70,0x4a4640).box(30,2,1,SPP.x-40,y+8,SPP.z+58,GLASS).cyl(0.6,0.6,30,6,SPP.x-10,y+15,SPP.z+70,STEEL).sphere(4,SPP.x-10,y+31,SPP.z+70,WHITE,{seg:10});
    add(kit.mesh(B.geo()),'spaceport');lab('Spaceport',SPP.x,y+80,SPP.z);lab('Ice road from the pole',-3700,ground(-3700,4750)+40,4750);
    // the crew hopper: up to the foundry and back
    const H=kit.builder();H.cyl(4,4.6,16,16,0,10,0,WHITE).cone(4,6,16,0,21,0,WHITE).cyl(2.2,3.4,3,12,0,0.8,0,DARK).box(1.4,2,0.4,0,14,4.4,GLASS);
    for(let k=0;k<4;k++){const a=k*Math.PI/2;H.beam([Math.cos(a)*4,6,Math.sin(a)*4],[Math.cos(a)*9,-1.2,Math.sin(a)*9],0.5,STEEL);}
    const hm=kit.mesh(H.geo());hm.userData.info=card('hopper');shadowed(hm);hopper.add(hm);pick.push(hm);hopPlume.position.y=-6;hopper.add(hopPlume);
    hopper.position.set(SPP.x,ground(SPP.x,SPP.z-90)+1.2,SPP.z-90);hopper.userData.y0=hopper.position.y;group.add(hopper);}
  // the water tankers on the ice road: there and back
  const iceLoop=polyline(icePath.pts.concat(icePath.pts.slice(0,-1).reverse()));
  const tankGeo=(()=>{const B=kit.builder();B.box(28,1.4,5,0,2.6,0,DARK).cyl(2.6,2.6,22,14,-2,5.8,0,0xd0d0c8,{rz:Math.PI/2}).box(4,4,4.6,11.5,5,0,PAINT).box(1.2,1.6,4,13.8,5.6,0,GLASS);
    for(let i=0;i<4;i++)for(const z of [-2.8,2.8])B.cyl(1.4,1.4,1,10,-11+i*7,1.4,z,DARK,{rx:Math.PI/2});return B.geo();})();
  const ICN=4,tankers=new THREE.InstancedMesh(tankGeo,kit.vmat(),ICN);tankers.instanceMatrix.setUsage(THREE.DynamicDrawUsage);tankers.frustumCulled=false;add(tankers,'iceroad');

  // ---- the night store: sintered regolith blocks, heated by day, that keep the station and the press warm through the night ----
  {const B=kit.builder(),y=ground(NS.x,NS.z);
    for(let i=0;i<5;i++)B.box(36,14,90,NS.x-80+i*40,y+6,NS.z,0x4a4440);
    B.box(200,3,6,NS.x,y+16,NS.z-50,0x8a6a50).box(40,22,30,NS.x+130,y+11,NS.z,0x7a7c80);
    for(let i=0;i<8;i++)B.box(0.6,20,30,NS.x+155+i*5,y+11,NS.z,0x5a3028);
    for(let i=0;i<5;i++)B.cyl(1.6,1.6,14,8,NS.x-80+i*40,y+14,NS.z-50,0x8a6a50);
    add(kit.mesh(B.geo()),'nightstore');lab('Night store',NS.x,y+50,NS.z);
    for(let i=0;i<5;i++)glowAt(0xff6a20,22,0.18,NS.x-80+i*40,y+13.5,NS.z,0.15);}

  // ---- the switchyard: the panels' direct current split and stepped down for the cells ----
  {const B=kit.builder(),y=ground(SW.x,SW.z);B.box(130,0.6,90,SW.x,y+0.3,SW.z,CONC);
    for(let i=0;i<6;i++)for(let j=0;j<2;j++){const x=SW.x-50+i*20,z=SW.z-20+j*40;B.box(8,7,10,x,y+3.5,z,0x5a6058);for(let f=0;f<4;f++)B.box(0.3,6,10,x-5+f*0.8-1.2,y+3.5,z,0x4a4e48);B.cyl(0.5,0.5,6,6,x,y+10,z,0xc8c0a8);}
    for(const x of [-60,0,60])B.beam([SW.x+x,y,SW.z-40],[SW.x+x,y+22,SW.z-40],1,STEEL).beam([SW.x+x,y,SW.z+40],[SW.x+x,y+22,SW.z+40],1,STEEL).beam([SW.x+x,y+22,SW.z-40],[SW.x+x,y+22,SW.z+40],0.8,STEEL);
    for(const z of [-14,0,14])B.beam([SW.x-60,y+18,SW.z+z],[SW.x+60,y+18,SW.z+z],0.4,COPPER);
    B.box(40,14,20,SW.x+20,y+7,SW.z+60,0x8a8c90);
    add(kit.mesh(B.geo()),'switchyard');lab('Switchyard',SW.x,y+50,SW.z);}

  // ---- the maintenance hangar: where the excavators' wheels and the haulers come to be mended ----
  {const B=kit.builder(),y=ground(HG.x,HG.z),hd=Math.atan2(-(CM.z-HG.z),CM.x-HG.x);
    const c=Math.cos(hd),s=-Math.sin(hd),P=(u,w)=>[HG.x+c*u-s*w,HG.z+s*u+c*w];
    // three walls and a roof, open at the end facing the station road
    for(const w of [-35,35]){const [x,z]=P(0,w);B.box(170,40,2,x,y+20,z,0x8a8c90,{ry:hd});}
    {const [x,z]=P(-85,0);B.box(2,40,70,x,y+20,z,0x8a8c90,{ry:hd});}
    {const [x,z]=P(0,0);B.box(174,3,74,x,y+41,z,0x6a6c70,{ry:hd});}
    for(let u=-80;u<=80;u+=20){const [x,z]=P(u,0);B.box(2,3,70,x,y+37,z,PAINT,{ry:hd});}
    // a gantry crane inside, a bucket wheel off its boom on the floor, a hauler with its bed up
    {const [x,z]=P(-20,0);B.box(4,3,68,x,y+34,z,PAINT,{ry:hd}).box(6,4,6,x,y+31,z,DARK,{ry:hd});}
    {const [x,z]=P(-40,0);B.torus(10,1.4,x,y+11,z,PAINT,{ry:hd,ts:24,rs:6});for(let i=0;i<10;i++){const a=i/10*Math.PI*2,[bx,bz]=P(-40+Math.cos(a)*10,0);B.box(3,3,3,bx,y+11+Math.sin(a)*10,bz,DARK,{ry:hd});}}
    {const [x,z]=P(30,0);B.box(16,2.4,6.4,x,y+3,z,0x5a5c60,{ry:hd}).box(9,4.4,5.6,x,y+8,z,0x3a3434,{ry:hd,rz:0.4});}
    // racks of spares outside
    for(let i=0;i<4;i++){const [x,z]=P(-60+i*30,55);B.box(22,6,6,x,y+3,z,i%2?0x5a6070:0x6a5a48,{ry:hd});}
    add(kit.mesh(B.geo()),'hangar');lab('Maintenance hangar',HG.x,y+70,HG.z);
    for(let u=-60;u<=60;u+=30){const [x,z]=P(u,0);glowAt(0xfff0d0,16,0.5,x,y+36,z);}}

  // ---- the comms dishes: to the Earth, and to the foundry ----
  {const B=kit.builder(),y=ground(CM.x,CM.z);
    const dish=(x,z,r,az,el)=>{const yy=ground(x,z),d=new THREE.Vector3(Math.cos(el)*Math.cos(az),Math.sin(el),Math.cos(el)*Math.sin(az)),
      q=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,-1,0),d),e=new THREE.Euler().setFromQuaternion(q),P=new THREE.Vector3(x,yy+r*0.9,z);
      B.cyl(r*0.12,r*0.18,r*0.9,10,x,yy+r*0.45,z,STEEL).geom(new THREE.SphereGeometry(r,24,4,0,Math.PI*2,0,0.55),P.x+d.x*r*0.85,P.y+d.y*r*0.85,P.z+d.z*r*0.85,0xd8d8d0,{rx:e.x,ry:e.y,rz:e.z})
       .beam([P.x,P.y,P.z],[P.x+d.x*r*0.6,P.y+d.y*r*0.6,P.z+d.z*r*0.6],0.4,STEEL);};
    dish(CM.x-30,CM.z,14,0.6,0.5);dish(CM.x+10,CM.z-20,10,0.6,0.5);dish(CM.x+20,CM.z+25,8,2.2,0.9);
    B.box(14,5,10,CM.x-5,y+2.5,CM.z+5,0x7a7c80).sphere(2.4,CM.x-5,y+6,CM.z+5,0x2a2a30,{seg:12});
    const m=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}));add(m,'comms');lab('Dishes to the Earth and the foundry',CM.x,y+50,CM.z);}

  // ---- the spares yard: what the seed factory has made and the works will want ----
  const stack=[];
  {const B=kit.builder(),y=ground(WH.x,WH.z),cols=[0x6a5a48,0x5a6070,0x7a6040,0x8a8c90,0x4a5a4a];const pr=mkRng((K.seed||1974)+11);
    for(let r=0;r<4;r++)for(let i=0;i<9;i++){const h=1+Math.floor(pr()*3);for(let k=0;k<h;k++)B.box(12,5.6,5.6,WH.x-60+i*14,y+2.8+k*5.8,WH.z-30+r*16,cols[Math.floor(pr()*5)]);}
    for(const s of [-1,1])B.beam([WH.x-70,y,WH.z+s*42],[WH.x-70,y+30,WH.z+s*42],1.2,PAINT).beam([WH.x+70,y,WH.z+s*42],[WH.x+70,y+30,WH.z+s*42],1.2,PAINT).beam([WH.x-70,y+30,WH.z+s*42],[WH.x+70,y+30,WH.z+s*42],1.2,PAINT);
    add(kit.mesh(B.geo()),'spares');lab('Spares yard',WH.x,y+60,WH.z);
    const G=kit.builder();G.box(3,3,86,0,0,0,PAINT).box(6,4,6,0,-3,0,DARK);const gm=kit.mesh(G.geo());gm.position.set(WH.x,y+30,WH.z);gm.userData.info=card('spares');group.add(gm);stack.push(gm);}

  // ---- roads: graded strips between the sites ----
  let ROADS=[];
  {const roads=[haulPath.pts,outPath.pts,[[-1700,0,-1100],[-1480,0,-1060]],[rampPath.pts[0],[-3550,0,-500],[-2700,0,250],[-1700,0,330]],[[-200,0,600],[-1600,0,1750]],[[150,0,-820],[480,0,-2060]],[[SP.x,0,SP.z],[900,0,600],[1700,0,1450],[2250,0,2150],[HUB.x+110,0,HUB.z-280]],[[SF.x+130,0,SF.z+60],[300,0,2600],(()=>{const o=[0,0];railAt(RAIL[LAYING],RAIL[LAYING].len+40,32,o);return [o[0],0,o[1]];})()],[[-200,0,600],[-400,0,-850]],[[-1600,0,1800],[-2100,0,2700],[SPP.x+60,0,SPP.z-110]],icePath.pts,[[HG.x,0,HG.z],[-200,0,600]],[[NS.x-120,0,NS.z],[-200,0,600]],[[SW.x,0,SW.z+60],[0,0,-1250]]];
    ROADS=roads;const P=[],I=[];let base=0;
    for(const r of roads){const seg=[];for(let i=1;i<r.length;i++){const a=r[i-1],b=r[i],L=Math.hypot(b[0]-a[0],b[2]-a[2]),n=Math.ceil(L/15);for(let k=(i===1?0:1);k<=n;k++)seg.push([a[0]+(b[0]-a[0])*k/n,a[2]+(b[2]-a[2])*k/n]);}
      for(let i=0;i<seg.length;i++){const p=seg[Math.max(0,i-1)],q=seg[Math.min(seg.length-1,i+1)],dx=q[0]-p[0],dz=q[1]-p[1],L=Math.hypot(dx,dz)||1,nx=-dz/L*9,nz=dx/L*9,[x,z]=seg[i];
        P.push(x+nx,ground(x+nx,z+nz)+0.4,z+nz,x-nx,ground(x-nx,z-nz)+0.4,z-nz);if(i)I.push(base+i*2-2,base+i*2-1,base+i*2,base+i*2-1,base+i*2+1,base+i*2);}
      base+=seg.length*2;}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);g.computeVertexNormals();
    const m=new THREE.Mesh(g,new THREE.MeshLambertMaterial({color:0x4a4640,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2,side:THREE.DoubleSide}));m.receiveShadow=true;m.userData.info=card('roads');group.add(m);pick.push(m);}

  // ---- warning lights on what is tall ----
  const blinks=[];for(const [x,y,z] of [[TW.x,twY+TW.h+26,TW.z],[CR.x-20,ground(CR.x,CR.z)+53,CR.z],[HUB.x,yHub+62,HUB.z],[SF.x-90,ground(SF.x,SF.z)+82,SF.z-40]]){
    const g=kit.glow(0xff3020,14,0);g.position.set(x,y,z);group.add(g);blinks.push(g);}
  for(const r of RAIL)if(!r.building){const o=[0,0];for(const sd of [-6,6]){railAt(r,LEN,sd,o);const g=kit.glow(0xff3020,8,0);g.position.set(o[0],r.y+9,o[1]);group.add(g);blinks.push(g);}}

  // ---- more on the works ----
  // the lamps of the second works, thirty kilometres off: the doubling seen from the ground
  const second=[];{const a0=sunAz+Math.PI+0.5;for(let i=0;i<40;i++){const a=a0+(i/40-0.5)*0.05,r=30000+(i%5)*300,x=Math.cos(a)*r,z=Math.sin(a)*r,g=kit.glow(i%7?0xffd8a0:0xff6a30,i%7?90:180,0.3);g.position.set(x,ground(x,z)+20,z);group.add(g);second.push(g);}
    const l=kit.label(card('second').name);l.position.copy(second[20].position).add(new THREE.Vector3(0,900,0));labels.add(l);}
  // robots walking the firing rail, swapping coils
  const RBN=6,robots=new THREE.InstancedMesh((()=>{const B=kit.builder();B.box(2.2,1.6,1.4,0,0.8,0,PAINT).box(0.3,2.2,0.3,0.6,2,0,STEEL).sphere(0.5,-0.6,1.9,0,WHITE);return B.geo();})(),kit.vmat(),RBN);
  robots.instanceMatrix.setUsage(THREE.DynamicDrawUsage);add(robots,'robots');
  // the dust-cleaning rigs: gantries riding the panel rows, sweeping the dust off with electric fields (no water)
  const CLN=8,clean=new THREE.InstancedMesh((()=>{const B=kit.builder();B.box(6,1.2,24,0,0,0,0xd8d8d0).box(1,5,1,0,-2.5,11,STEEL).box(1,5,1,0,-2.5,-11,STEEL).box(5,0.4,22,0,-1,0,0x5a7aa0);return B.geo();})(),kit.vmat(),CLN);
  clean.instanceMatrix.setUsage(THREE.DynamicDrawUsage);add(clean,'cleaner');const Wd=new THREE.Vector3(-Sh.z,0,Sh.x);
  // the crew outside, at a person's scale, and the greenhouse lit violet under the station's cover of slag
  const STN={x:-200,z:600};
  {const y=ground(STN.x+30,STN.z-48),B=kit.builder();for(let i=0;i<5;i++){const x=STN.x+22+i*3.4,z=STN.z-48+(i%2)*2.5;B.cyl(0.32,0.38,1.25,8,x,y+0.62,z,WHITE).sphere(0.26,x,y+1.45,z,0xe8c060).box(0.5,0.6,0.3,x,y+0.9,z-0.35,0x8a8c90);}
    add(kit.mesh(B.geo()),'suits');lab(card('suits').name,STN.x+30,y+12,STN.z-48);
    const gx=STN.x-70,gz=STN.z+40,gy=ground(gx,gz),G2=kit.builder();G2.box(36,2.5,16,gx,gy+1.2,gz,0x3a3632);for(let i=0;i<4;i++)G2.box(6,0.3,10,gx-12+i*8,gy+2.6,gz,0x2a2040);
    add(kit.mesh(G2.geo()),'greenhouse');for(let i=0;i<4;i++)glowAt(0xb070ff,14,0.85,gx-12+i*8,gy+3.2,gz,0.05);lab(card('greenhouse').name,gx,gy+24,gz);}
  // sodium and sulfur escaping from the roaster: a faint yellow tail, pushed away from the Sun as Mercury's own sodium is
  const NAN=260,naPos=new Float32Array(NAN*3),naG=new THREE.BufferGeometry();naG.setAttribute('position',new THREE.BufferAttribute(naPos,3));
  const naTail=new THREE.Points(naG,new THREE.PointsMaterial({map:kit.soft,color:0xffd040,size:5,sizeAttenuation:false,transparent:true,opacity:0.35,depthWrite:false,blending:THREE.AdditiveBlending}));naTail.frustumCulled=false;naTail.userData.noWire=true;group.add(naTail);
  const naSeed=[];for(let i=0;i<NAN;i++)naSeed.push([rnd(),rnd()-0.5,rnd()-0.5]);const naY=ground(KL.x,KL.z)+16;lab(card('sodium').name,KL.x+300,naY+260,KL.z-200);
  // hollows: bright, young pits where volatiles boil off (MESSENGER found them on crater floors)
  // (drawn by the ground's own material: here only something for a click to find)
  {const B=kit.builder();for(const [x,z,r] of HOL)B.geom(new THREE.CircleGeometry(r*1.2,20).rotateX(-Math.PI/2),x,ground(x,z)+0.8,z,0xb8c8d8);
    const m=kit.mesh(B.geo(),new THREE.MeshBasicMaterial({visible:false}));m.userData.noWire=true;add(m,'hollows',false);lab(card('hollows').name,-3200,ground(-3200,2200)+60,2200);}
  // an electrolysis cell cut away: the anode above, the melt, the iron pooling at the bottom
  const CUT={x:MRE.x+60,z:MRE.z+190};
  {const y=ground(CUT.x,CUT.z),B=kit.builder();
    B.geom(new THREE.CylinderGeometry(9,10,18,24,1,true,0,Math.PI),CUT.x,y+9,CUT.z,0x4a4646).geom(new THREE.CircleGeometry(10,24,0,Math.PI).rotateX(-Math.PI/2),CUT.x,y+0.05,CUT.z,0x3a3636)
     .geom(new THREE.PlaneGeometry(19,18).rotateY(Math.PI/2).rotateY(-Math.PI/2),CUT.x,y+9,CUT.z,0x2a2626)
     .geom(new THREE.CylinderGeometry(8.6,9,2.6,24,1,false,0,Math.PI),CUT.x,y+1.4,CUT.z,0xc8c8cc).box(10,1,0.6,CUT.x,y+14,CUT.z+4,COPPER).box(1,6,1,CUT.x,y+17,CUT.z+4,COPPER);
    add(kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide})),'cutaway');
    const melt=new THREE.Mesh(new THREE.CylinderGeometry(8.6,8.6,8,24,1,false,0,Math.PI),new THREE.MeshBasicMaterial({color:0xff7a20}));melt.position.set(CUT.x,y+6.7,CUT.z);melt.userData.info=card('cutaway');group.add(melt);pick.push(melt);
    for(let i=0;i<10;i++)glowAt(0xfff0d0,2.4,0.7,CUT.x-6+rnd()*12,y+8+rnd()*3,CUT.z+1+rnd()*6,0.6);lab(card('cutaway').name,CUT.x,y+34,CUT.z);}
  // a radio telescope on a crater's rim, far from the works' noise
  const RT={x:-5200,z:-3900};
  {const y=ground(RT.x,RT.z),B=kit.builder();B.geom(new THREE.SphereGeometry(45,32,8,0,Math.PI*2,0,0.5).rotateX(Math.PI-0.55),RT.x,y+44+40,RT.z+22,0xd8d8d4).cyl(2,4,40,10,RT.x,y+20,RT.z,STEEL).beam([RT.x,y+40,RT.z],[RT.x,y+60,RT.z+22],0.6,STEEL);
    const m=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}));add(m,'radio');lab(card('radio').name,RT.x,y+110,RT.z);}
  // what lies on the ground: boulders, overburden, tracks, the road being made, the prospecting lines; the far landforms
  const DR2=dress({THREE,kit,group,add,lab,card,H,ground,nearSite,craters,roads:ROADS.map(r=>r.map(p=>[p[0],0,p[2]])),PIT,pitRad,thC,SPP,seed:K.seed||1974,glowAt,terrMat});
  {const [x,z]=LF.scarp(-6000);lab(card('scarp').name,x,ground(x,z)+2300,z);lab(card('basin').name,LF.basin.x,ground(LF.basin.x,LF.basin.z)+1500,LF.basin.z);}
  // events: a meteorite strike, a jammed wheel
  const met={t:-1,flash:kit.glow(0xfff4e0,240,0),rover:kit.glow(0xffd070,22,0),ring:null,x:0,z:0};group.add(met.flash,met.rover);
  const jam={t:-1,i:1,at:0,rover:kit.glow(0xffd070,22,0)};group.add(jam.rover);
  // grit thrown when the hopper lifts off and lands: ballistic, no air to stop it (why the pads have berms)
  const GRN=300,grPos=new Float32Array(GRN*3),grG=new THREE.BufferGeometry();grG.setAttribute('position',new THREE.BufferAttribute(grPos,3));
  const grit=new THREE.Points(grG,new THREE.PointsMaterial({color:0xb0a898,size:2,sizeAttenuation:false,transparent:true,opacity:0}));grit.frustumCulled=false;grit.userData.noWire=true;group.add(grit);
  const grV=[];for(let i=0;i<GRN;i++){const a=rnd()*6.283,v=20+rnd()*90,e=0.05+rnd()*0.3;grV.push([Math.cos(a)*v*Math.cos(e),v*Math.sin(e),Math.sin(a)*v*Math.cos(e),rnd()]);}
  // the stars, seen once the Sun has set
  const stars=(()=>{const n=1800,P=new Float32Array(n*3);for(let i=0;i<n;i++){const u=rnd()*2-1,t=rnd()*6.283,s=Math.sqrt(1-u*u);P[i*3]=s*Math.cos(t)*50000;P[i*3+1]=Math.abs(u)*50000;P[i*3+2]=s*Math.sin(t)*50000;}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));const m=new THREE.Points(g,new THREE.PointsMaterial({color:0xffffff,size:1.6,sizeAttenuation:false,transparent:true,opacity:0,depthWrite:false}));m.frustumCulled=false;m.userData.noWire=true;group.add(m);return m;})();
  // the heliostats and panels turn with the Sun through a Mercury day (and stow flat at night)
  const rq=new THREE.Quaternion(),rm=new THREE.Matrix4(),rv=new THREE.Vector3(),rn=new THREE.Vector3(),rOne=new THREE.Vector3(1,1,1),rZ=new THREE.Vector3(0,0,1),rE=new THREE.Euler();
  function reaim(){const up=SL.y>0.005;
    if(HEL){HEL.pos.forEach(([x,y,z],i)=>{rv.set(x,y+5.5,z);if(up)rn.copy(RCV).sub(rv).normalize().add(SL).normalize();else rn.set(0,1,0);rq.setFromUnitVectors(rZ,rn);rm.compose(rv,rq,rOne);HEL.mir.setMatrixAt(i,rm);});HEL.mir.instanceMatrix.needsUpdate=true;}
    if(PVI){const el=up?Math.asin(SL.y):-PVOFF+Math.PI/2-0.02,ry=Math.atan2(SL.x,SL.z);rE.set(-(el+PVOFF),ry,0,'YXZ');rq.setFromEuler(rE);PVI.pos.forEach(([x,y,z],i)=>{rv.set(x,y+5.2,z);rm.compose(rv,rq,rOne);PVI.pan.setMatrixAt(i,rm);});PVI.pan.instanceMatrix.needsUpdate=true;}}
  let reT=0,wasDay=false;
  // a lens flare: in a black sky the Sun's glare scatters in the camera's glass, ghosts along the line through the middle
  const flare=[];{const box=document.createElement('div');box.style.cssText='position:fixed;inset:0;pointer-events:none;z-index:1;overflow:hidden';document.body.appendChild(box);
    for(const [s,c,k] of [[90,'255,230,180',0.35],[40,'180,220,255',0.6],[120,'255,200,140',0.9],[26,'200,255,220',1.25],[70,'255,180,120',1.6]]){const d=document.createElement('div');
      d.style.cssText='position:absolute;width:'+s+'px;height:'+s+'px;border-radius:50%;background:radial-gradient(circle,rgba('+c+',0.22),rgba('+c+',0.08) 55%,rgba('+c+',0) 70%);transform:translate(-50%,-50%);display:none';box.appendChild(d);flare.push([d,k]);}}
  const fp=new THREE.Vector3();
  // the infrared view: everything by its temperature, roughly
  const IRC={radiators:0xff6a20,slag:0xff4a10,furnace:0xfff0c0,cells:0xffb040,roaster:0xff8a30,panels:0xd04a18,press:0xa04018,mill:0xc05020,cutaway:0xffa040,haulers:0x5a2010,station:0x4a1a0c,heliostats:0x3a1008,ground:0x2a0c06};
  const irMat={},irSave=new Map();let ir=false;
  function setIR(v){ir=v;group.traverse(o=>{if(!o.isMesh||o.material.type==='SpriteMaterial'||(o.material.visible===false&&!irSave.has(o)))return;if(v){if(!irSave.has(o))irSave.set(o,o.material);const k=o.userData.k||((o.userData.info&&Object.keys(IRC).find(q=>card(q).name===o.userData.info.name))||'');
      const c=IRC[k]||0x140a10;o.material=o.isInstancedMesh?new THREE.MeshBasicMaterial({color:c}):(irMat[c]||(irMat[c]=new THREE.MeshBasicMaterial({color:c})));}else if(irSave.has(o))o.material=irSave.get(o);});if(!v)irSave.clear();}
  // the sound of the drivers through the ground: a thump at every shot (a suit's microphone hears only what it stands on)
  let snd=null,lastShot=-1;const thump=()=>{if(!snd)return;const o=snd.createOscillator(),g=snd.createGain();o.frequency.setValueAtTime(55,snd.currentTime);o.frequency.exponentialRampToValueAtTime(28,snd.currentTime+0.35);
    g.gain.setValueAtTime(0.5,snd.currentTime);g.gain.exponentialRampToValueAtTime(0.001,snd.currentTime+0.4);o.connect(g).connect(snd.destination);o.start();o.stop(snd.currentTime+0.45);};

  // ---- every frame ----
  const out=[0,0,0,0,0],mm=new THREE.Matrix4(),qq=new THREE.Quaternion(),ee=new THREE.Euler(),vv=new THREE.Vector3(),ss=new THREE.Vector3(1,1,1),zero=new THREE.Vector3(0,0,0);
  const hot=new THREE.Color(0xffa040),cold=new THREE.Color(0x8a8a8c),tc=new THREE.Color();
  const put=(im,i,x,y,z,ry,rz,sc)=>{ee.set(0,ry||0,rz||0,'YZX');qq.setFromEuler(ee);vv.set(x,y,z);if(sc==null)ss.set(1,1,1);else if(typeof sc==='number')ss.setScalar(sc);else ss.set(sc[0],sc[1],sc[2]);mm.compose(vv,qq,ss);im.setMatrixAt(i,mm);};
  const hide=(im,i)=>{mm.makeScale(0,0,0);im.setMatrixAt(i,mm);};
  let on=false,slow=false,driveT=0,lastNow=0;const ray=new THREE.Vector3(),focus=new THREE.Vector3();
  animHooks.push(now=>{if(!on)return;const dt=lastNow?Math.min(0.1,(now-lastNow)/1000):0;lastNow=now;
    if(dayOn){hour+=dt*2*Math.PI/DAY_S;sunAt(hour);}else{hour=0;SL.copy(S);}
    sunUp=smooth(-0.012,0.012,SL.y);worksT+=dt*sunUp;const t=worksT;
    sun.intensity=(K.sunI||2.7)*sunUp;hemi.intensity=0.08+0.52*sunUp;sunDisc.position.copy(SL).multiplyScalar(SUN_D);sunHalo.position.copy(sunDisc.position);
    sunDisc.visible=sunHalo.visible=SL.y>-0.02;
    // the shadow follows the camera: a box round where it is looking, as wide as the view
    camera.getWorldDirection(ray);let dist=12000;if(ray.y<-0.01)dist=Math.min(12000,(camera.position.y-0)/-ray.y);
    focus.copy(camera.position).addScaledVector(ray,dist);const ext=clamp(dist*0.9,200,9000),sc=sun.shadow.camera;
    sun.position.copy(focus).addScaledVector(SL,30000);sun.target.position.copy(focus);sun.target.updateMatrixWorld();
    if(Math.abs(sc.right-ext)>ext*0.05){sc.left=-ext;sc.right=ext;sc.top=ext;sc.bottom=-ext;sc.updateProjectionMatrix();}
    for(const b of bwes)placeBWE(b,jam.t>=0&&b===bwes[jam.i]?jam.at:t);
    // the night: the second works' lamps and the stars come out; the panels and mirrors follow the Sun
    {const night=1-sunUp;for(const g of second)g.material.opacity=0.12+0.7*night;stars.material.opacity=0.9*night;stars.position.copy(camera.position);
      reT+=dt;if((dayOn&&reT>0.4)||(dayOn!==wasDay)){reT=0;wasDay=dayOn;reaim();}}
    // the slag heaps: a tenth of their size the day the works started, grown with every year it has run
    {const Y=kit.T?kit.T.year:0,s=0.55+0.45*smooth(0,6,Y)+0.3*smooth(6,30,Y);for(const m of heapG)m.scale.setScalar(s);}
    // robots on the firing rail and the cleaning rigs on the panels
    for(let i=0;i<RBN;i++){const s=((t*1.5+i*LEN/RBN)%LEN);railAt(FIRE,s,i%2?4.2:-4.2,out);put(robots,i,out[0],FIRE.y-0.2,out[1],FIRE.hd);}robots.instanceMatrix.needsUpdate=true;
    {const cx=(PV.x0+PV.x1)/2,cz=(PV.z0+PV.z1)/2;for(let i=0;i<CLN;i++){const u=-2000+i*520,w=((t*3+i*700)%4400)-2200,x=cx+Sh.x*u+Wd.x*w,z=cz+Sh.z*u+Wd.z*w;put(clean,i,x,ground(x,z)+9,z,sunRy+Math.PI/2);}clean.instanceMatrix.needsUpdate=true;}
    // the sodium tail
    for(let i=0;i<NAN;i++){const [f0,a,b]=naSeed[i],f=(f0+t*0.02)%1,d=f*2600;naPos[i*3]=KL.x+75-Sh.x*d+a*d*0.25;naPos[i*3+1]=naY+d*0.35+b*d*0.1;naPos[i*3+2]=KL.z-Sh.z*d+b*d*0.25;}
    naG.attributes.position.needsUpdate=true;naTail.material.opacity=0.35*sunUp;
    // a meteorite strike: the flash, a fresh crater with bright ejecta, a crew driving out
    if(met.t>=0){met.t+=dt;met.flash.material.opacity=met.t<0.6?1-met.t/0.6:0;met.flash.scale.setScalar(240*(1+met.t*3));if(met.ring)met.ring.visible=met.t>0.2;
      const f=smooth(3,25,met.t);met.rover.position.set(HG.x+(met.x-HG.x)*f,ground(HG.x+(met.x-HG.x)*f,HG.z+(met.z-HG.z)*f)+4,HG.z+(met.z-HG.z)*f);met.rover.material.opacity=met.t>3&&met.t<40?0.9:0;if(met.t>40)met.t=-1;}
    // a wheel jammed: it stops; a repair crew comes out from the hangar
    if(jam.t>=0){jam.t+=dt;const b=bwes[jam.i];b.wh.getWorldPosition(vv);const f=smooth(2,16,jam.t);jam.rover.position.set(HG.x+(vv.x-HG.x)*f,vv.y+(1-f)*(ground(HG.x,HG.z)-vv.y)+4,HG.z+(vv.z-HG.z)*f);jam.rover.material.opacity=jam.t<30?0.9:0;if(jam.t>30)jam.t=-1;}
    // grit from the pad
    {const c=t%160,y0=hopper.userData.y0;let k=-1;if(c>50&&c<58)k=c-50;else if(c>150&&c<158)k=c-150;grit.material.opacity=k>=0?0.85:0;
      if(k>=0){for(let i=0;i<GRN;i++){const [vx,vy,vz,ph]=grV[i],tau=(k+ph*3)%3;grPos[i*3]=SPP.x+vx*tau;grPos[i*3+1]=Math.max(y0,y0+vy*tau-1.85*tau*tau);grPos[i*3+2]=SPP.z-90+vz*tau;}grG.attributes.position.needsUpdate=true;}}
    // the hopper: 50 s on the pad, a minute's flight up out of sight, 50 s back down onto it
    {const c=t%160,y0=hopper.userData.y0;let h=0,burn=0;
      if(c>50&&c<80){const f=(c-50)/30;h=1400*f*f;burn=1;}else if(c>=80&&c<130)h=1400+99999;else if(c>=130&&c<158){const f=(158-c)/28;h=1400*f*f;burn=1;}
      hopper.visible=h<1400;hopper.position.y=y0+Math.min(h,1400);hopPlume.material.opacity=burn?0.85:0;hopPlume.scale.setScalar(20+12*Math.sin(t*30));}
    for(let i=0;i<ICN;i++){iceLoop.at(t*5+i*iceLoop.total/ICN,out);vv.set(out[0],out[1]+0.2,out[2]);ee.set(0,out[3],0);qq.setFromEuler(ee);mm.compose(vv,qq,ss.set(1,1,1));tankers.setMatrixAt(i,mm);}
    tankers.instanceMatrix.needsUpdate=true;
    DR2.tick(t);
    for(const g of stack)g.position.x=WH.x+55*Math.sin(t*0.05);
    {let k=0;for(const pl of benchBelts){const n=Math.floor(pl.total/9);for(let i=0;i<n;i++,k++){pl.at(t*4+i*9,out);put(bOre,k,out[0],out[1]+1.6,out[2],i,i*0.9);}}bOre.instanceMatrix.needsUpdate=true;}
    // the spill: each grain from the wheel's top on its own parabola, under Mercury's 3.7 m/s², for 3.6 s
    bwes.forEach((b,j)=>{b.wh.getWorldPosition(vv);const arr=spill[j].geometry.attributes.position.array,c=Math.cos(b.g.rotation.y),s=Math.sin(b.g.rotation.y);
      for(let i=0;i<SPN;i++){const tau=(t+i*3.6/SPN+j*0.7)%3.6,[vx,vy,vz]=spillV[i],wx=vx*c+vz*s,wz=-vx*s+vz*c;
        arr[i*3]=vv.x+wx*tau;arr[i*3+1]=Math.max(vv.y-14,vv.y+8+vy*tau-1.85*tau*tau);arr[i*3+2]=vv.z+wz*tau;}
      spill[j].geometry.attributes.position.needsUpdate=true;});
    for(let i=0;i<TKN;i++){const L=rampPath.total,s=(t*7+i*L*2/TKN)%(2*L),up=s>L;rampPath.at(up?2*L-s:s,out);
      put(trucks,i,out[0],out[1],out[2],out[3]+(up?Math.PI:0),up?-out[4]:out[4]);}trucks.instanceMatrix.needsUpdate=true;
    for(let i=0;i<ore.userData.n;i++){belt.at(t*5+i*7,out);put(ore,i,out[0],out[1]+2.6,out[2],i,i*0.7);}ore.instanceMatrix.needsUpdate=true;
    for(let i=0;i<ingots.count;i++){const s=(t*3+i*9)%ingotPath.total;ingotPath.at(s,out);put(ingots,i,out[0],out[1]+0.4,out[2],out[3]);tc.copy(hot).lerp(cold,Math.min(1,s/ingotPath.total*1.6));ingots.setColorAt(i,tc);}
    ingots.instanceMatrix.needsUpdate=true;if(ingots.instanceColor)ingots.instanceColor.needsUpdate=true;
    for(let i=0;i<slugs.count;i++){slugPath.at(t*6+i*6,out);put(slugs,i,out[0],out[1]+0.6,out[2],out[3]);}slugs.instanceMatrix.needsUpdate=true;
    for(let i=0;i<HN;i++){const s=t*9+i*haulPath.total/HN;haulPath.at(s,out);const loaded=((s%haulPath.total)/haulPath.total)<0.5;put(haulers,i,out[0],out[1],out[2],out[3]);
      if(loaded)put(pots,i,out[0]-2.5*Math.cos(out[3]),out[1]+8.7,out[2]+2.5*Math.sin(out[3]),out[3]);else hide(pots,i);}
    haulers.instanceMatrix.needsUpdate=true;pots.instanceMatrix.needsUpdate=true;
    // the roaster turns once a minute; the crane runs up and down the cells; the rovers come and go along the yard road
    kiln.children[0].rotation.x=t*0.105;crane.position.x=MRE.x-11+165*Math.sin(t*0.035);crane.userData.trolley.position.z=36*Math.sin(t*0.09);
    for(let i=0;i<RN;i++){const s=(t*11+i*crewPath.total/RN*2)%(2*crewPath.total),back=s>crewPath.total;crewPath.at(back?2*crewPath.total-s:s,out);
      put(rovers,i,out[0]-(back?-1:1)*Math.sin(out[3])*6,out[1],out[2]-(back?-1:1)*Math.cos(out[3])*6,out[3]+(back?Math.PI:0));}rovers.instanceMatrix.needsUpdate=true;
    for(let i=0;i<4;i++){outPath.at(t*7+i*outPath.total/4,out);put(newbies,i,out[0],out[1],out[2],out[3]);}newbies.instanceMatrix.needsUpdate=true;
    // the rail that fires: real time, or a twentieth of it
    const te=vOut/acc,tb=vOut/bAcc,R=FIRE,cyc=SLOTS*shotDt;const bs=[];
    // following a slug: slot 0, from the breech; slowed to a twentieth along the rail and a sixth once it is flying
    let fTau=0;if(follow){fTau=((driveT)%cyc+cyc)%cyc;}
    {const k=Math.floor(driveT/shotDt);if(k!==lastShot){lastShot=k;thump();}}
    driveT+=dt*sunUp*(follow?(fTau<te?0.05:0.18):slow?0.05:1);
    if(follow){const tau=((driveT)%cyc+cyc)%cyc,back=Math.atan2(-R.dz,-R.dx);
      if(tau<te){const s=0.5*acc*tau*tau;railAt(R,s,0,out);api.view({tx:out[0],ty:R.y+0.4,tz:out[1],az:back+0.35,el:0.14,d:22+s*0.012});
        if(kit.caption&&!follow.said1){follow.said1=true;kit.caption('A 900 kg slug in its bucket, from the breech: 300 g for 1.5 seconds, to 4.4 km a second in 3.3 km. Shown at a twentieth of its speed.');}}
      else{const u=tau-te,sf=LEN+vOut*u;railAt(R,sf,0,out);api.view({tx:out[0],ty:R.y+0.4,tz:out[1],az:back+0.2,el:0.1+0.05*u,d:40+u*260});
        if(kit.caption&&!follow.said2){follow.said2=true;kit.caption('Off the muzzle the bucket brakes away and the slug flies on alone, straight and level, while Mercury curves away beneath it. In a few hours it reaches the foundry.');}
        if(u>2.4){follow=null;if(followEnd)followEnd();}}}
    for(let k=0;k<SLOTS;k++){const tau=((driveT-k*shotDt)%cyc+cyc)%cyc;let s=null;
      if(tau<te)s=0.5*acc*tau*tau;else if(tau<te+tb){const u=tau-te;s=LEN+vOut*u-0.5*bAcc*u*u;}
      if(s!=null){railAt(R,s,0,out);put(buckets,k,out[0],R.y+0.3,out[1],R.hd,0);bs.push(s);}else hide(buckets,k);
      // the slug rides in the bucket to the muzzle, then flies on alone, straight and level, as the ground curves away under it
      if(tau<te){railAt(R,s,0,out);put(flying,k,out[0],R.y+0.4,out[1],R.hd,0);hide(tracers,k);}
      else{const u=tau-te,sf=LEN+vOut*u;if(u<2.5){railAt(R,sf,0,out);put(flying,k,out[0],R.y+0.4,out[1],R.hd,0);const len=Math.min(vOut*0.02,vOut*u);railAt(R,sf-len/2,0,out);put(tracers,k,out[0],R.y+0.4,out[1],R.hd,0,[len,0.35,0.35]);}
        else{hide(flying,k);hide(tracers,k);}}}
    buckets.instanceMatrix.needsUpdate=true;flying.instanceMatrix.needsUpdate=true;tracers.instanceMatrix.needsUpdate=true;
    for(const [g,s] of lamps){let on2=false;for(const b of bs)if(Math.abs(b-s)<150)on2=true;g.material.opacity=on2?0.95:0.08;}
    for(let i=0;i<retN;i++){const s=R.len-((driveT*RET_V+i*RET_V*shotDt)%R.len);railAt(R,s,RET,out);put(returns,i,out[0],R.y-1.7,out[1],R.hd+Math.PI,0);}returns.instanceMatrix.needsUpdate=true;
    for(const [g,op,p,ph] of glows)g.material.opacity=op*(1-p+p*(0.5+0.5*Math.sin(t*2.3+ph)));
    const bl=(t%1.6)<0.25?0.9:0;for(const b of blinks)b.material.opacity=bl;
    const d=camera.position.distanceTo(focus);labels.visible=showLabels&&d<14000;
    {fp.copy(sunDisc.position).project(camera);const vis=sunDisc.visible&&fp.z<1&&Math.abs(fp.x)<1.1&&Math.abs(fp.y)<1.1,W=innerWidth,Hh=innerHeight;
      for(const [el,k] of flare){if(!vis){el.style.display='none';continue;}el.style.display='block';const g=1-k*1.2;el.style.left=((1+fp.x*g)*0.5*W)+'px';el.style.top=((1-fp.y*g)*0.5*Hh)+'px';}}});
  let showLabels=true,follow=null,followEnd=null;

  // views of the yard, worked out from where the rails are: they replace the city file's numbers for these names
  function railViews(){const o=[0,0],v=(tx,ty,tz,az,el,d)=>({stage:'mine',tx,ty,tz,az,el,d});const R=FIRE,back=Math.atan2(-R.dz,-R.dx);
    railAt(R,-30,0,o);const breech=v(o[0],R.y,o[1],back+0.9,0.22,140);
    railAt(R,60,0,o);const along=v(o[0],R.y+1,o[1],back+0.12,0.05,26);
    railAt(R,LEN,0,o);const muzzle=v(o[0],R.y,o[1],back+1.3,0.16,320);
    // the laying front, seen from beyond it, the seed factory behind it
    const L=RAIL[LAYING];railAt(L,L.len,0,o);const fx=o[0],fz=o[1],faz=Math.atan2(fz-SF.z,fx-SF.x)+0.35;
    const bw=bwes[3],pt=[PIT.x+Math.cos(bw.a)*bw.r,PIT.z+Math.sin(bw.a)*bw.r],wall=bw.a;
    // both from the Sun's side, onto the lit wall where the excavators work
    const pitV=v(PIT.x+Math.cos(1.9)*250,H(PIT.x,PIT.z)-150,PIT.z+Math.sin(1.9)*250,sunAz+0.35,0.62,1900);
    const inPit=v(pt[0],pitH(pt[0],pt[1])+12,pt[1],sunAz+0.75,0.42,260);
    return {'Works: the spaceport':v(SPP.x,ground(SPP.x,SPP.z),SPP.z+60,sunAz+2.6,0.32,700),'Works: hangar, switchyard and night store':v(-250,ground(-250,-200),-200,sunAz+2.9,0.45,2000),
      'Works: the pit':pitV,'Works: in the pit':inPit,'Driver: the yard':v(HUB.x,yHub,HUB.z,-1.6,0.62,11000),'Driver: the breech':breech,'Driver: along the rail':along,'Driver: the muzzle':muzzle,
      'Works: seed factory and the sixth rail':v(fx,L.y,fz,faz,0.22,420),
      'Works: crew at the station':v(STN.x+29,ground(STN.x+29,STN.z-48)+1,STN.z-48,sunAz+2.4,0.18,22),
      'Works: an electrolysis cell, cut away':v(CUT.x,ground(CUT.x,CUT.z)+8,CUT.z,Math.PI/2+0.4,0.25,55),
      'Works: the radio telescope':v(RT.x,ground(RT.x,RT.z)+40,RT.z,sunAz+2.2,0.2,240),
      'Works: hollows':v(-3250,ground(-3250,2100),2150,sunAz+2.5,0.5,900),
      'Works: boulders at a young crater':(()=>{const c=craters.filter(q=>q[3]>0.75&&q[2]>55&&q[2]<190&&q[0]>-3800&&q[0]<10800&&q[1]>-3600&&q[1]<11600).sort((a,b)=>b[3]-a[3])[0]||[0,3000,80];return v(c[0],ground(c[0],c[1]),c[1],sunAz+2.2,0.28,c[2]*3.4);})(),
      'Works: overburden and the dozers':(()=>{const a=1.9,R=pitRad(a)+95,x=PIT.x+Math.cos(a)*R,z=PIT.z+Math.sin(a)*R;return v(x,H(x,z)+6,z,a+Math.PI/2+0.2,0.3,360);})(),
      'Works: prospecting':v(DR2.PR.x+250,ground(DR2.PR.x+250,DR2.PR.z+150)+8,DR2.PR.z+150,sunAz+1.1,0.2,110),
      'Works: the road being made':v(-3990,ground(-3990,140)+3,140,sunAz+0.8,0.26,130),
      'Mercury: the scarp':(()=>{const [x,z]=LF.scarp(0);return v(x,ground(x,z)-300,z,sunAz+0.35,0.12,17000);})(),
      'Mercury: the basin and its peak':v(LF.basin.x,-400,LF.basin.z,sunAz+1.5,0.5,24000)};}

  return {group,view:K.view||{az:-2.2,el:0.32,d:7200,tx:400,ty:0,tz:-200},
    get pick(){return pick;},
    active(v){on=v;sun.visible=v;lastNow=0;if(!v&&ir)setIR(false);if(!v)for(const [el] of flare)el.style.display='none';
      // a wall square to Mercury's Sun is lit five times as brightly as the ground it grazes: a film curve keeps both
      if(v){renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=K.exposure||0.8;}else renderer.toneMapping=THREE.NoToneMapping;},
    buttons:{'Driver: slow motion':function(){slow=!slow;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent.startsWith('Driver:'));if(b)b.textContent=slow?'Driver: real speed':'Driver: slow motion';},
      'Follow a slug':function(){if(follow){follow=null;return;}follow={};driveT=Math.ceil(driveT/(SLOTS*shotDt))*SLOTS*shotDt;},
      'A Mercury day':function(){dayOn=!dayOn;const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='A Mercury day'||q.textContent==='Back to noon');if(b)b.textContent=dayOn?'Back to noon':'A Mercury day';},
      'Heat':()=>{setIR(!ir);kit.caption(ir?'In the infrared, roughly: the furnace\'s receiver white-hot, the cells and the slag glowing, the panels at 160 °C; the ground in shadow cold.':'',7);},
      'Sound':function(){if(snd){snd.close();snd=null;}else{snd=new (window.AudioContext||window.webkitAudioContext)();kit.caption('No air, so no sound but through the ground: a suit\'s microphone on the regolith hears each slug fired, a thump a second.',7);}
        const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Sound'||q.textContent==='Sound off');if(b)b.textContent=snd?'Sound off':'Sound';}},
    events:{'A meteorite strikes':()=>{let x,z;for(let i=0;i<50;i++){x=-3000+rnd()*6000;z=-2500+rnd()*5000;if(!nearSite(x,z,60))break;}met.x=x;met.z=z;met.t=0;met.flash.position.set(x,ground(x,z)+20,z);
        if(met.ring)group.remove(met.ring);const B=kit.builder();B.geom(new THREE.RingGeometry(14,60,32).rotateX(-Math.PI/2),0,0,0,0xd8d0c0).geom(new THREE.CircleGeometry(14,24).rotateX(-Math.PI/2),0,-0.2,0,0x1a1816);
        met.ring=kit.mesh(B.geo(),new THREE.MeshLambertMaterial({vertexColors:true,polygonOffset:true,polygonOffsetFactor:-4,transparent:true,opacity:0.9}));met.ring.position.set(x,ground(x,z)+0.6,z);met.ring.visible=false;group.add(met.ring);
        kit.caption('A meteorite: no air to burn it up, so even a pebble arrives at tens of kilometres a second. A flash, a fresh crater with bright ejecta round it, and a crew driving out to see what it hit.',9);},
      'A wheel jams':()=>{jam.at=worksT;jam.t=0;kit.caption('A bucket wheel jams on a boulder too big for it. It stops; a repair crew drives out from the hangar. The other wheels dig on.',8);}},
    labels(v){showLabels=v;},
    numbers:{LEN,BRAKE,vOut,acc,NR,HUB,SUN:S},
    views:railViews(),
    set onFollowEnd(f){followEnd=f;},
    rows:()=>[{x:LEN,z:vOut,w:acc,dpt:craters.length},{x:PIT.a,z:PIT.NB,w:PIT.bh,dpt:bwes.length},{x:FIRE.y,z:LEN+BRAKE,w:NR,dpt:pick.length}]};
}
