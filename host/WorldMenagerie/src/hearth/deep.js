// Hearthdeep: the last city, kilometres down beside the planet's heat, drawn as a cutaway core of rock. Original to
// this project: the city, its engineering hall, its dock and runners, the conduits and the works on the surface are
// all this project's own design.
//
// One vertical column, y up, the surface at S. From the bottom:
//   the engineering hall   (-2620 .. -1900)  the heat trench round the spine, exchangers, turbines, catwalks
//   the city               (-1820 .. -500)   terraces stepping out and up round the open well, homes on each,
//                                            lit facades on each riser, bridges across the well, hanging lamps
//   the dock               (-420 .. 250)     six runners in cradles, pointed at six tunnel doors in the wall
//   the long rise          (330 .. S)        the conduits climbing the rock to the surface, with their platforms, and
//                                            the broken ledges of the older, higher cities
//   the surface            (S)               a dead city under a storm, and the Harvest over the shaft head
// Seen from outside, the near half is cut away (section.js) and the cut rock drawn, so the column reads as a section.
import {mkRng} from '../core/rng.js';
// rock.js makes the pit's wall and the floors' stone; detail.js, structure.js and life.js put the people's things,
// the supports and the traffic on every level; section.js cuts the near half away.
import {rockKit} from './rock.js';
import {detail} from './detail.js';
import {section} from './section.js';

export function model(api){
  const {THREE,scene,animHooks,camera,C}=api,K=C.deep||{};
  const R=mkRng(K.seed||2199),root=new THREE.Group();scene.add(root);
  const RC=1800,S=3600,BOT=-2620;
  const TIERS=8,T0=-1820,TH=140,tierY=i=>T0+(i+1)*TH,tierR=i=>360+i*150;
  const RA=0.3,berthA=b=>b/6*Math.PI*2+0.26+Math.PI/6;   // the conduits' bearing; the berths, turned to leave it clear
  const rock=rockKit(THREE,{RC,S,BOT,flats:[{a:RA,da:0.15,y0:-2140,y1:S},...[0,1,2,3,4,5].map(b=>({a:berthA(b),da:0.07,y0:-445,y1:-255}))]});
  // what the terraces keep clear of homes: the water's channel everywhere, and one quarter of a ledge for each of these
  const TAU=Math.PI*2,near=(a,b)=>Math.abs(((a-b+TAU*2.5)%TAU)-Math.PI);
  const SITES={water:2.35,market:[0.7,1.9],school:4.1,infirmary:5.2,smiths:[3.3,4.9],lookout:1.3,road:2.2,ninth:0.95,inclines:[0.12,2.85,5.62],near,
    districts:{baths:4.4,garden:1.5,theatre:1.05,dyers:5.75,vats:4.45,names:1.75,court:4.62}};
  const TAKEN=[[0,SITES.districts.baths,180],[4,SITES.districts.garden,140],[5,SITES.districts.theatre,80],[2,SITES.districts.dyers,160],[7,SITES.districts.vats,140],[6,SITES.districts.names,95],[2,SITES.districts.court,62],[7,SITES.ninth,480]];
  SITES.clear=(i,a,r,w)=>{a=((a%TAU)+TAU)%TAU;const m=w/r;return near(a,SITES.water)<m+16/r||SITES.inclines.some(q=>near(a,q)<m+(i===7?30:17)/r)||TAKEN.some(q=>q[0]===i&&near(a,q[1])<m+q[2]/r)||(i===1&&a>SITES.market[0]-m&&a<SITES.market[1]+m)||(i===2&&near(a,SITES.school)<m+62/r)
    ||(i===5&&near(a,SITES.infirmary)<m+84/r)||(i===6&&a>SITES.smiths[0]-m&&a<SITES.smiths[1]+m)||(i===7&&near(a,SITES.water)<0.14);};

  // ---- merging: everything static is put into a bucket by material and merged at the end of its part ----
  const m4=new THREE.Matrix4(),qq=new THREE.Quaternion(),ee=new THREE.Euler(),v1=new THREE.Vector3(),v2=new THREE.Vector3(),UP=new THREE.Vector3(0,1,0);
  function put(B,geo,mat,x,y,z,o={}){
    if(o.q)qq.copy(o.q);else{ee.set(o.rx||0,o.ry||0,o.rz||0,'YXZ');qq.setFromEuler(ee);}
    m4.compose(v1.set(x,y,z),qq,v2.set(o.sx||1,o.sy||1,o.sz||1));
    const g=geo.index?geo.toNonIndexed():geo.clone();
    if(o.uv){const u=g.attributes.uv;for(let i=0;i<u.count;i++)u.setXY(i,u.getX(i)*o.uv[0],u.getY(i)*o.uv[1]);}
    g.applyMatrix4(m4);let L=B.get(mat);if(!L)B.set(mat,L=[]);L.push(g);}
  function flush(B,parent){for(const [mat,L] of B){let n=0;for(const g of L)n+=g.attributes.position.count;
      const P=new Float32Array(n*3),N=new Float32Array(n*3),U=new Float32Array(n*2);let o=0;
      for(const g of L){P.set(g.attributes.position.array,o*3);N.set(g.attributes.normal.array,o*3);if(g.attributes.uv)U.set(g.attributes.uv.array,o*2);o+=g.attributes.position.count;g.dispose();}
      const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.BufferAttribute(P,3));G.setAttribute('normal',new THREE.BufferAttribute(N,3));G.setAttribute('uv',new THREE.BufferAttribute(U,2));
      G.computeBoundingSphere();parent.add(new THREE.Mesh(G,mat));}B.clear();return parent;}
  // a cylinder from a to b
  const pipe=(B,mat,a,b,r,geo)=>{const d=v1.subVectors(b,a),L=d.length();qq.setFromUnitVectors(UP,d.normalize());
    const q=qq.clone();put(B,geo||CYL,mat,(a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2,{q,sx:r,sy:L,sz:r});};
  const V=(x,y,z)=>new THREE.Vector3(x,y,z),polar=(r,a,y)=>V(Math.cos(a)*r,y,Math.sin(a)*r);
  const part=(name,info)=>{const g=new THREE.Group();g.userData.info={name,info};root.add(g);return g;};

  const BOX=new THREE.BoxGeometry(1,1,1),CYL=new THREE.CylinderGeometry(1,1,1,16,1),CYL8=new THREE.CylinderGeometry(1,1,1,8,1),
    HEX=new THREE.CylinderGeometry(0.78,1,1,6,1),SPH=new THREE.SphereGeometry(1,14,10),DOME=new THREE.SphereGeometry(1,40,14,0,Math.PI*2,0,Math.PI/2),
    CONE=new THREE.ConeGeometry(1,1,16,1);

  // ---- textures, painted here ----
  const TR=mkRng(77);
  const tex=(w,h,draw)=>{const c=document.createElement('canvas');c.width=w;c.height=h;draw(c.getContext('2d'),w,h);const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=4;return t;};
  const ashT=tex(256,256,(g,w,h)=>{g.fillStyle='#3e3a37';g.fillRect(0,0,w,h);
    for(let i=0;i<3000;i++){const l=40+TR()*40;g.fillStyle=`rgba(${l|0},${l-3|0},${l-6|0},${0.2+TR()*0.3})`;g.fillRect(TR()*w,TR()*h,1+TR()*8,1+TR()*5);}});
  // a facade, eight bays by eight floors: each window its own size and shutter, a balcony here and there, doors at
  // the foot; its twin holds only the lit ones, for the emissive map
  const FW=[];for(let i=0;i<64;i++)FW.push({on:TR()<0.42,w:6+TR()*9,h:9+TR()*7,dx:TR()*6,c:TR(),b:TR()<0.28,s:TR()});
  const eachW=fn=>FW.forEach((q,i)=>fn(q,(i%8)*32+6+q.dx,(i>>3)*32+6,q.w,q.h));
  const facade=tex(256,256,g=>{g.fillStyle='#6d665e';g.fillRect(0,0,256,256);
    for(let i=0;i<1500;i++){const l=70+TR()*60;g.fillStyle=`rgba(${l|0},${l-5|0},${l-12|0},0.16)`;g.fillRect(TR()*256,TR()*256,2+TR()*14,2+TR()*9);}
    eachW((q,x,y,w,h)=>{g.fillStyle='#4a443e';g.fillRect(x-1.5,y-1.5,w+3,h+3);g.fillStyle=q.on?'#2a2522':'#171514';g.fillRect(x,y,w,h);
      if(q.s<0.3){g.fillStyle=['#7a4a34','#4a6a66','#8a7440'][Math.floor(q.s*10)];g.fillRect(x-4,y,3,h);g.fillRect(x+w+1,y,3,h);}
      if(q.b){g.fillStyle='#3a3531';g.fillRect(x-4,y+h+1,w+8,3);g.fillStyle='#8a8278';g.fillRect(x-4,y+h-3,w+8,1);}});});
  const glowT=tex(256,256,g=>{g.fillStyle='#000';g.fillRect(0,0,256,256);
    eachW((q,x,y,w,h)=>{if(!q.on)return;g.fillStyle=q.c<0.55?'#e89a48':q.c<0.8?'#ffc47a':q.c<0.93?'#b06a30':'#8ab8d8';g.fillRect(x,y,w,h);g.fillStyle='rgba(0,0,0,0.55)';if(q.s>0.6)g.fillRect(x,y,w,h*(q.s-0.5));g.fillRect(x+w/2-0.5,y,1,h);});});
  // the melt in the trench: a dark skin in plates, the heat showing where they part (nearest two of a wrapped set of points)
  const meltT=tex(256,256,g=>{const P=Array.from({length:60},()=>[TR()*256,TR()*256]),im=g.createImageData(256,256);for(let y=0;y<256;y++)for(let x=0;x<256;x++){let a=1e9,b=1e9;for(const p of P){let u=Math.abs(x-p[0]),v=Math.abs(y-p[1]);if(u>128)u=256-u;if(v>128)v=256-v;const d=Math.hypot(u,v);if(d<a){b=a;a=d;}else if(d<b)b=d;}
      const h=Math.max(0,1-(b-a)/9),o=(y*256+x)*4;im.data[o]=70+185*h;im.data[o+1]=14+150*h*h;im.data[o+2]=6+50*h*h*h*h;im.data[o+3]=255;}g.putImageData(im,0,0);});meltT.repeat.set(7,7);
  const softT=tex(64,64,(g)=>{const r=g.createRadialGradient(32,32,0,32,32,32);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.4,'rgba(255,255,255,0.5)');r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,64,64);});

  const ph=(c,o={})=>new THREE.MeshPhongMaterial(Object.assign({color:c,shininess:12,specular:0x111111},o));
  const basic=(c,o={})=>new THREE.MeshBasicMaterial(Object.assign({color:c},o));
  const M={
    slab:rock.floor,stone:rock.stone,stoneIn:rock.stone.clone(),lampGlass:ph(0xffd8a0,{emissive:0x9a6a30,transparent:true,opacity:0.62,shininess:90}),
    metal:ph(0x6c7076,{shininess:40,specular:0x333333}),dark:ph(0x2c2d30),rust:ph(0x8a5a32,{shininess:20}),steel:ph(0x8e949a,{shininess:50,specular:0x444444}),
    copper:ph(0x9a6040,{shininess:40,specular:0x553322}),home:ph(0xd0c8be,{map:facade,emissiveMap:glowT,emissive:0xffffff,emissiveIntensity:1}),
    riser:ph(0xb0a89e,{map:facade,emissiveMap:glowT,emissive:0xffffff,emissiveIntensity:1,side:THREE.BackSide}),
    ruin:ph(0x8a827a,{map:facade,shininess:4}),ash:ph(0x9a928a,{map:ashT,shininess:2}),
    glass:ph(0x1e2a36,{shininess:90,specular:0x8899aa}),farm:basic(0xd070c0),lamp:basic(0xffe2b0),cool:basic(0xbfe4ff),
    amber:basic(0xffa040),red:basic(0xff3020),green:basic(0x40ff70),hazard:ph(0xc8a030),
    heat:basic(0xff6a1a),black:basic(0x060606)};
  M.stoneIn.onBeforeCompile=rock.stone.onBeforeCompile;M.stoneIn.side=THREE.BackSide;

  // ======== the rock ========
  {const g=part('The rock','Four kilometres of it between the city and the sky. The city was cut into it, the dock above the city, and the old heat conduits climb through it to the surface; drawn here as a cutaway, its near half taken off.'),B=new Map();
    g.add(rock.wall());
    // the floors and roofs between the levels: a floor, a roof, the edge of the hole; each runs out to the wall's own line
    const slab=(y0,y1,rIn)=>{put(B,rock.ring(rIn,y1),M.slab,0,y1,0);put(B,rock.ring(rIn,y0,{down:true}),M.stone,0,y0,0);
      if(rIn>0)put(B,new THREE.CylinderGeometry(rIn,rIn,y1-y0,60,1,true),M.stoneIn,0,(y0+y1)/2,0,{uv:[Math.max(4,Math.round(rIn/22)),0.6]});};
    slab(BOT,-2560,0);slab(-2560,-2500,450);         // the hall's floor, round the heat trench
    slab(-1900,-1820,95);                            // between the hall and the city
    slab(-500,-420,360);                             // between the city and the dock
    slab(250,330,0);                                 // the dock's roof
    slab(S-70,S-4,300);                              // the shaft's lid, which the works stand on
    put(B,rock.ring(300,S),M.ash,0,S-1,0);
    flush(B,g);}

  // ======== the spine: the lift core from the hall to the dock ========
  const lifts=[];
  {const g=part('The spine','The lift core: one shaft from the floor of the engineering hall up through the city to the dock, with four lift cars running on its faces.'),B=new Map();
    put(B,CYL,M.metal,0,(-2560+250)/2,0,{sx:60,sy:2810,sz:60});
    for(let k=0;k<4;k++){const a=k*Math.PI/2+Math.PI/4;put(B,BOX,M.dark,Math.cos(a)*62,(-2560+250)/2,Math.sin(a)*62,{ry:-a,sx:6,sy:2810,sz:10});}
    for(let y=-2500;y<250;y+=120)put(B,CYL8,M.steel,0,y,0,{sx:66,sy:6,sz:66});
    flush(B,g);
    for(let k=0;k<4;k++){const a=k*Math.PI/2,car=new THREE.Mesh(BOX,M.lamp);car.scale.set(14,18,14);car.position.set(Math.cos(a)*70,0,Math.sin(a)*70);car.userData.noWire=true;root.add(car);
      lifts.push({car,ph:k*0.27,span:[-2540,-430+(k%2?0:-30)],rate:0.011+k*0.002});}}

  // ======== the engineering hall ========
  const steam=[],trench=[];
  {const g=part('The engineering hall','The bottom of the city, and the reason it is here: the heat of the deep rock, let up through a trench round the spine. Six exchangers drink it, six turbines turn on it, and a ring header carries what is left into the conduits that rise to the surface.'),B=new Map();
    const tr=new THREE.Mesh(new THREE.RingGeometry(62,450,72,1).rotateX(-Math.PI/2),basic(0xffffff,{map:meltT}));tr.position.y=-2555;tr.userData.noWire=true;root.add(tr);trench.push(tr);
    const tg=new THREE.Mesh(new THREE.RingGeometry(300,480,72,1).rotateX(-Math.PI/2),basic(0xff7a30,{map:softT,transparent:true,opacity:0.5,blending:THREE.AdditiveBlending,depthWrite:false}));tg.position.y=-2540;tg.userData.noWire=true;root.add(tg);trench.push(tg);
    // the trench's grating, and its rim
    for(let k=0;k<48;k++){const a=k/48*Math.PI*2;put(B,BOX,M.dark,Math.cos(a)*390,-2502,Math.sin(a)*390,{ry:-a,sx:120,sy:4,sz:6});}
    put(B,new THREE.TorusGeometry(455,4,6,96).rotateX(Math.PI/2),M.hazard,0,-2498,0);
    // six exchangers on a ring, banded, each in a cage of jacket pipes, a dome on top, a steam stack
    for(let k=0;k<6;k++){const a=k/6*Math.PI*2,x=Math.cos(a)*680,z=Math.sin(a)*680;
      put(B,CYL,M.copper,x,-2500+240,z,{sx:72,sy:480,sz:72});put(B,DOME,M.copper,x,-2020,z,{sx:72,sy:40,sz:72});
      for(let y=-2460;y<-2030;y+=55)put(B,CYL8,M.dark,x,y,z,{sx:80,sy:8,sz:80});
      for(let q=0;q<10;q++){const b=q/10*Math.PI*2;put(B,CYL8,M.steel,x+Math.cos(b)*88,-2270,z+Math.sin(b)*88,{sx:5,sy:460,sz:5});}
      put(B,CYL,M.metal,x,-1985,z,{sx:14,sy:70,sz:14});steam.push(V(x,-1950,z));
      // a feed from the trench, low, and a pipe across to its turbine
      pipe(B,M.steel,polar(450,a,-2470),polar(612,a,-2470),16);
      const b=a+Math.PI/6;pipe(B,M.steel,V(x,-2380,z),polar(1080,b,-2380),18);
      // the turbine: a long drum on a plinth, its generator at one end, cables up
      const tx=Math.cos(b)*1150,tz=Math.sin(b)*1150,tan=b+Math.PI/2;
      put(B,BOX,M.dark,tx,-2470,tz,{ry:-tan,sx:340,sy:60,sz:140});
      put(B,CYL,M.steel,tx,-2380,tz,{ry:-tan,rz:Math.PI/2,sx:58,sy:280,sz:58});
      for(let q=-2;q<=2;q++)put(B,CYL8,M.dark,tx+Math.cos(tan)*q*55,-2380,tz+Math.sin(tan)*q*55,{ry:-tan,rz:Math.PI/2,sx:64,sy:8,sz:64});
      put(B,BOX,M.rust,tx+Math.cos(tan)*190,-2385,tz+Math.sin(tan)*190,{ry:-tan,sx:110,sy:120,sz:120});
      put(B,BOX,M.amber,tx+Math.cos(tan)*190,-2350,tz+Math.sin(tan)*190,{ry:-tan,sx:112,sy:6,sz:122});
      pipe(B,M.dark,V(tx+Math.cos(tan)*190,-2325,tz+Math.sin(tan)*190),V(tx+Math.cos(tan)*190,-1910,tz+Math.sin(tan)*190),6);}
    // the ring header at the top of the exchangers, and its feeds; the riser leaves it at the conduits' bearing
    {const n=72;for(let k=0;k<n;k++){const a0=k/n*Math.PI*2,a1=(k+1)/n*Math.PI*2;pipe(B,M.copper,polar(1000,a0,-2140),polar(1000,a1,-2140),22);}
      for(let k=0;k<6;k++){const a=k/6*Math.PI*2;pipe(B,M.copper,polar(720,a,-2040),polar(990,a,-2140),14);}}
    // the catwalk ring and its spokes to the spine, railed and lit
    for(let k=0;k<96;k++){const a=k/96*Math.PI*2;put(B,BOX,M.metal,Math.cos(a)*900,-2200,Math.sin(a)*900,{ry:-a,sx:14,sy:3,sz:62});
      put(B,BOX,M.dark,Math.cos(a)*907,-2192,Math.sin(a)*907,{ry:-a,sx:1.5,sy:14,sz:60});if(k%4===0)put(B,BOX,M.lamp,Math.cos(a)*893,-2196,Math.sin(a)*893,{ry:-a,sx:3,sy:3,sz:3});}
    for(let k=0;k<4;k++){const a=k*Math.PI/2+0.3;put(B,BOX,M.metal,Math.cos(a)*480,-2200,Math.sin(a)*480,{ry:-a,sx:840,sy:3,sz:12});}
    // lamps along the hall's floor, and service gantries round the wall
    for(let k=0;k<60;k++){const a=k/60*Math.PI*2;put(B,BOX,M.lamp,Math.cos(a)*1700,-2490,Math.sin(a)*1700,{ry:-a,sx:4,sy:20,sz:4});
      put(B,BOX,M.metal,Math.cos(a)*1640,-2300,Math.sin(a)*1640,{ry:-a,sx:30,sy:4,sz:190});}
    flush(B,g);}

  // ======== the city ========
  {const g=part('Hearthdeep','The city: eight terraces stepping out and up round an open well, homes cut back into each riser and built along each ledge, bridges from the spine across the well, and lamps hung from the roof. A little under two hundred thousand people live here.'),B=new Map(),R2=mkRng(3301);
    for(let i=0;i<TIERS;i++){const y=tierY(i),r=tierR(i),r2=i<TIERS-1?tierR(i+1):RC;
      // the ledge, and the riser below it, its face all windows
      put(B,rock.ring(r,y,{r1:i<TIERS-1?r2+2:0}),M.slab,0,y,0);
      put(B,new THREE.CylinderGeometry(r,r,TH,Math.round(24+r/30),1,true),M.riser,0,y-TH/2,0,{uv:[Math.round(TAU*r/64),3]});
      // the kerb at the edge; the face's pilasters and the two galleries along it
      put(B,new THREE.CylinderGeometry(r,r,4,120,1,true),M.stoneIn,0,y+2,0,{uv:[40,0.1]});put(B,new THREE.RingGeometry(r,r+5,120,1).rotateX(-Math.PI/2),M.stone,0,y+4,0);put(B,new THREE.CylinderGeometry(r+5,r+5,4,120,1,true),M.stone,0,y+2,0,{uv:[40,0.1]});
      {const np=Math.round(TAU*r/64);for(let k=0;k<np;k++){const a=k/np*TAU;put(B,BOX,M.stone,Math.cos(a)*(r-1),y-TH/2,Math.sin(a)*(r-1),{ry:-a,sx:7,sy:TH,sz:5+R2()*3,uv:[0.1,1]});}
        for(const h of [47,94]){put(B,new THREE.RingGeometry(r-5,r+1,120,1).rotateX(-Math.PI/2),M.stone,0,y-TH+h,0);put(B,new THREE.CylinderGeometry(r-5,r-5,2.4,120,1,true),M.stoneIn,0,y-TH+h,0,{uv:[40,0.1]});}}
      // the homes along the ledge, set back from its edge, close-packed
      if(i===3)continue;   // the farms (detail.js)
      const n=Math.round(2*Math.PI*(r+60)/27);
      for(let k=0;k<n;k++)for(let row=0;row<2;row++){const a=(k+R2()*0.4+row*0.5)/n*TAU,w=14+R2()*14,d=16+R2()*20,h=10+R2()*R2()*(row?66:34),lo=r+26+d/2+(row?52:0),rr=Math.min(r2-15-d/2,lo+R2()*(row?28:14));
        if(SITES.clear(i,a,rr,w/2))continue;
        put(B,BOX,M.home,Math.cos(a)*rr,y+h/2,Math.sin(a)*rr,{ry:-a,sx:d,sy:h,sz:w,uv:[Math.max(2,Math.round(w/5))/8,Math.max(2,Math.round(h/4.6))/8]});
        const q=R2();if(q<0.3)put(B,BOX,M.dark,Math.cos(a)*rr,y+h+3,Math.sin(a)*rr,{ry:-a,sx:d*0.5,sy:6,sz:w*0.4});
        else if(q<0.42)put(B,CYL8,M.rust,Math.cos(a)*rr,y+h+5,Math.sin(a)*rr,{sx:3.4,sy:9,sz:3.4});
        else if(q<0.7)put(B,BOX,M.home,Math.cos(a)*(rr+d*0.15),y+h+5,Math.sin(a)*(rr+d*0.15),{ry:-a,sx:d*0.6,sy:10,sz:w*0.7,uv:[1,0.375]});
        put(B,BOX,M.stone,Math.cos(a)*rr,y+h+0.6,Math.sin(a)*rr,{ry:-a,sx:d+1.6,sy:1.2,sz:w+1.6,uv:[0.2,0.2]});}}
    // bridges from the spine across the well to the ledges
    for(const i of [1,3,5,7])for(let k=0;k<4;k++){const a=k*Math.PI/2+i*0.4,r=tierR(i),y=tierY(i);
      put(B,BOX,M.metal,Math.cos(a)*(r+60)/2,y,Math.sin(a)*(r+60)/2,{ry:-a,sx:r-60,sy:3,sz:12});
      // its truss below, its rails, and stays from the spine
      for(const sd of [-1,1]){const off=p=>p.add(V(-Math.sin(a)*sd*5.6,0,Math.cos(a)*sd*5.6)),n=Math.round((r-60)/22);pipe(B,M.steel,off(polar(62,a,y+4)),off(polar(r,a,y+4)),0.3,CYL8);pipe(B,M.dark,off(polar(62,a,y-12)),off(polar(r,a,y-12)),0.8,CYL8);
        for(let q=0;q<n;q++){const r0=62+(r-62)*q/n,r1=62+(r-62)*(q+1)/n;pipe(B,M.dark,off(polar(r0,a,y-(q%2?1:12))),off(polar(r1,a,y-(q%2?12:1))),0.5,CYL8);}
        for(let q=1;q<5;q++)pipe(B,M.steel,off(polar(62,a,y+30+q*26)),off(polar(62+(r-60)*q/5.2,a,y+3)),0.45,CYL8);}
      for(let q=1;q<6;q++)put(B,BOX,M.lamp,Math.cos(a)*(60+(r-60)*q/6),y+4,Math.sin(a)*(60+(r-60)*q/6),{ry:-a,sx:2,sy:2,sz:2});}
    // the Hearthstone: the floor of the well, a ring of standing lamps round a stone round the spine
    put(B,CYL,M.slab,0,-1815,0,{sx:160,sy:10,sz:160,uv:[6,1]});
    for(let k=0;k<20;k++){const a=k/20*Math.PI*2;put(B,BOX,M.dark,Math.cos(a)*260,-1800,Math.sin(a)*260,{sx:3,sy:40,sz:3});put(B,SPH,M.lamp,Math.cos(a)*260,-1778,Math.sin(a)*260,{sx:5,sy:5,sz:5});}
    // lamps hung from the roof on long chains
    for(let k=0;k<30;k++){const a=k/30*Math.PI*2+R()*0.1,r=600+R()*1000,L=60+R()*160;
      put(B,BOX,M.dark,Math.cos(a)*r,-500-L/2,Math.sin(a)*r,{sx:1.5,sy:L,sz:1.5});put(B,SPH,M.lamp,Math.cos(a)*r,-500-L,Math.sin(a)*r,{sx:12,sy:10,sz:12});}
    flush(B,g);}

  // ======== the dock ========
  const berths=[],carts=[];
  {const g=part('The dock','Six berths round the spine, each a runner in its cradle under a gantry, pointed at its own tunnel door in the wall. The tunnels go out a long way through the rock; the runners go out through them.'),B=new Map();
    const F=-420;
    // the control rotunda on the spine
    put(B,CYL,M.home,0,F+60,0,{sx:150,sy:120,sz:150,uv:[18,4]});put(B,CYL,M.dark,0,F+124,0,{sx:160,sy:8,sz:160});put(B,CYL,M.dark,0,F-1,0,{sx:152,sy:3,sz:152});put(B,CYL,M.glass,0,F+150,0,{sx:110,sy:44,sz:110});put(B,DOME,M.metal,0,F+172,0,{sx:110,sy:30,sz:110});
    // a cart rail ring near the wall, and one round the rotunda
    for(const rr of [420,1580]){const n=Math.round(rr/12);for(let k=0;k<n;k++){const a=k/n*Math.PI*2;put(B,BOX,M.steel,Math.cos(a)*rr,F+1,Math.sin(a)*rr,{ry:-a,sx:3,sy:2,sz:2*Math.PI*rr/n+1});}}
    for(let b=0;b<6;b++){const a=berthA(b),ca=Math.cos(a),sa=Math.sin(a),at=(r,y,z0=0)=>V(ca*r-sa*z0,y,sa*r+ca*z0);
      // the berth's floor markings
      for(const z0 of [-55,55]){const p=at(980,F+0.6,z0);put(B,BOX,M.hazard,p.x,p.y,p.z,{ry:-a,sx:620,sy:1,sz:4});}
      // the cradle: three U-frames under the hull
      for(const r of [880,960,1040]){for(const z0 of [-34,34]){const p=at(r,F+22,z0);put(B,BOX,M.metal,p.x,p.y,p.z,{ry:-a,sx:8,sy:44,sz:8});}
        const p=at(r,F+4,0);put(B,BOX,M.dark,p.x,p.y,p.z,{ry:-a,sx:10,sy:8,sz:76});}
      // the gantry: legs either side, a beam over the berth, a trolley on it
      for(const r of [800,1160])for(const z0 of [-80,80]){const p=at(r,F+110,z0);put(B,BOX,M.rust,p.x,p.y,p.z,{ry:-a,sx:10,sy:220,sz:10});}
      for(const z0 of [-80,80]){const p=at(980,F+222,z0);put(B,BOX,M.rust,p.x,p.y,p.z,{ry:-a,sx:380,sy:10,sz:10});}
      for(const r of [800,1160]){const p=at(r,F+222,0);put(B,BOX,M.rust,p.x,p.y,p.z,{ry:-a,sx:10,sy:10,sz:170});}
      {const p=at(1000,F+214,0);put(B,BOX,M.hazard,p.x,p.y,p.z,{ry:-a,sx:30,sy:16,sz:170});}
      for(const z0 of [-80,80]){const p=at(980,F+230,z0);put(B,BOX,M.cool,p.x,p.y,p.z,{ry:-a,sx:200,sy:3,sz:3});}
      // the tunnel door in the wall: a frame, the black of the tunnel behind, two leaves that slide apart
      const fp=at(RC-12,F+70,0);put(B,CYL,M.metal,fp.x,fp.y,fp.z,{ry:-a,rz:Math.PI/2,sx:92,sy:16,sz:92});
      const hole=at(RC-4,F+70,0);put(B,CYL,M.black,hole.x,hole.y,hole.z,{ry:-a,rz:Math.PI/2,sx:78,sy:6,sz:78});
      const beacons=[];for(const sd of [-1,1]){const p=at(RC-34,F+158,sd*72),m=new THREE.Mesh(BOX,M.red);m.scale.set(6,10,10);m.position.copy(p);m.rotation.y=-a;m.userData.noWire=true;root.add(m);beacons.push(m);}
      const leaves=[];for(const sd of [-1,1]){const m=new THREE.Mesh(BOX,M.hazard);m.scale.set(8,150,76);const p=at(RC-22,F+70,sd*38);m.position.copy(p);m.rotation.y=-a;m.userData.noWire=true;root.add(m);leaves.push({m,sd});}
      const ship=runner();ship.position.copy(at(960,F+62,0));ship.rotation.y=-a;root.add(ship);
      berths.push({a,at,ship,leaves,beacons,ph:b*41});}
    flush(B,g);
    for(let k=0;k<10;k++){const c=new THREE.Mesh(BOX,k%3?M.rust:M.hazard);c.scale.set(14,10,10);c.userData.noWire=true;root.add(c);carts.push({c,a:k/10*Math.PI*2,r:k%2?1580:420,w:(k%2?0.012:0.03)*(k%4<2?1:-1)});}}

  // a runner: a tunnel ship, long and round, a cutting crown at its nose, tracks along its flanks, its drive aft
  function runner(){const g=new THREE.Group(),B=new Map();g.userData.info={name:'A runner',info:'One of the city\'s tunnel ships: a long round hull, a cutting crown at the nose for rock that has moved since the last pass, four tracks to run the tunnel walls, and a drive aft. Each carries a crew of eight and a hold full of whatever the surface parties brought back.'};
    put(B,CYL,M.steel,-10,0,0,{rz:Math.PI/2,sx:26,sy:170,sz:26});
    for(let x=-90;x<=70;x+=22)put(B,CYL8,M.dark,x,0,0,{rz:Math.PI/2,sx:29,sy:4,sz:29});
    put(B,CONE,M.metal,98,0,0,{rz:-Math.PI/2,sx:28,sy:46,sz:28});put(B,CYL,M.dark,76,0,0,{rz:Math.PI/2,sx:33,sy:10,sz:33});
    for(let q=0;q<10;q++){const b=q/10*Math.PI*2;put(B,BOX,M.hazard,80,Math.cos(b)*33,Math.sin(b)*33,{rx:b,sx:10,sy:10,sz:5});}
    for(let q=0;q<4;q++){const b=q/4*Math.PI*2+Math.PI/4;put(B,BOX,M.dark,-10,Math.cos(b)*28,Math.sin(b)*28,{rx:b,sx:150,sy:6,sz:12});}
    put(B,SPH,M.glass,46,20,0,{sx:22,sy:10,sz:14});
    for(const sd of [-1,1]){put(B,BOX,M.rust,-30,-4,sd*30,{sx:64,sy:16,sz:12});put(B,BOX,sd>0?M.green:M.red,2,-4,sd*36,{sx:3,sy:3,sz:2});}
    put(B,BOX,M.rust,-40,26,0,{sx:80,sy:4,sz:10});put(B,CYL8,M.dark,-20,40,0,{sx:1.2,sy:30,sz:1.2});
    put(B,CYL,M.dark,-102,0,0,{rz:Math.PI/2,sx:22,sy:18,sz:22});
    flush(B,g);
    const glow=new THREE.Mesh(new THREE.CircleGeometry(18,20).rotateY(-Math.PI/2),basic(0x7fd0ff,{transparent:true,opacity:0.5,blending:THREE.AdditiveBlending,depthWrite:false}));glow.position.x=-112;g.add(glow);g.userData.glow=glow;
    g.traverse(o=>{o.userData.noWire=true;});return g;}

  // ======== the conduits: the long rise ========
  const pipes=[];
  {const g=part('The conduits','Seven pipes that carried the deep heat up to the surface when the surface was where people lived. They still do, but what draws on them now is the Harvest. Platforms every four hundred metres, from the years when crews went up to mend them.'),B=new Map();
    for(let q=0;q<7;q++){const a=RA+(q-3)*0.035,r=1640+(q%2)*40,rad=14+(q%3)*6,top=S+30,p=V(Math.cos(a)*r,0,Math.sin(a)*r);
      pipe(B,q%2?M.copper:M.steel,V(p.x,-2140,p.z),V(p.x,top,p.z),rad);pipes.push({x:p.x,z:p.z,r:rad,a});
      for(let y=-2100;y<top;y+=80)put(B,CYL8,M.dark,p.x,y,p.z,{sx:rad*1.3,sy:6,sz:rad*1.3});
      // at the top, bent over and run in along the ground to the shaft head on trestles
      const r0=r,r1=540,ya=S+30+q*4;pipe(B,q%2?M.copper:M.steel,V(Math.cos(a)*r0,ya,Math.sin(a)*r0),V(Math.cos(a)*r1,ya,Math.sin(a)*r1),rad);
      for(let rr=r1+60;rr<r0;rr+=150)put(B,BOX,M.dark,Math.cos(a)*rr,S+ (ya-S)/2,Math.sin(a)*rr,{ry:-a,sx:8,sy:ya-S,sz:rad*2.4});}
    // the platforms and their lamps, a cage of stairs between them
    for(let y=500;y<S;y+=400){const p=polar(1590,RA,y);put(B,BOX,M.metal,p.x,y,p.z,{ry:-RA,sx:60,sy:4,sz:260});
      for(const sd of [-1,1]){const pp=polar(1590,RA+sd*0.075,y+8);put(B,BOX,M.lamp,pp.x,pp.y,pp.z,{sx:4,sy:4,sz:4});}
      put(B,BOX,M.dark,p.x,y+200,p.z,{ry:-RA,sx:24,sy:400,sz:24});}
    // the old maintenance car's rail
    {const p=polar(1560,RA-0.13,0);put(B,BOX,M.steel,p.x,(330+S)/2,p.z,{ry:-RA,sx:4,sy:S-330,sz:6});}
    flush(B,g);}
  const climb=new THREE.Mesh(BOX,M.hazard);climb.scale.set(18,24,18);climb.userData.noWire=true;root.add(climb);
  // the heat in the pipes, going up
  const NP=140,pp=new Float32Array(NP*3),pAge=Float32Array.from({length:NP},()=>R()),pPipe=Uint8Array.from({length:NP},()=>Math.floor(R()*7));
  const pg=new THREE.BufferGeometry();pg.setAttribute('position',new THREE.BufferAttribute(pp,3));
  const pulses=new THREE.Points(pg,new THREE.PointsMaterial({color:0xff9040,size:70,map:softT,transparent:true,opacity:0.8,blending:THREE.AdditiveBlending,depthWrite:false}));
  pulses.frustumCulled=false;pulses.userData.noWire=true;root.add(pulses);
  // the steam off the exchangers
  const NS=240,sp=new Float32Array(NS*3),sAge=Float32Array.from({length:NS},()=>R()),sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.BufferAttribute(sp,3));
  const steamP=new THREE.Points(sg,new THREE.PointsMaterial({color:0xd8cfc4,size:60,map:softT,transparent:true,opacity:0.22,depthWrite:false}));steamP.frustumCulled=false;steamP.userData.noWire=true;root.add(steamP);

  // ======== the surface ========
  // the ash's own ground: level at the pit's lip and the works, drifts and old craters further out
  const groundY=(x,z)=>{const r=Math.hypot(x,z);return rock.step(RC+120,RC+700,r)*(14*Math.sin(x*0.004)*Math.cos(z*0.005)+70*(rock.fbm(x/900+20,3,z/900,3)-0.5));};
  {const g=part('The surface','What was the old city on the surface: towers broken off, rubble, ash, and no sun for as long as anyone in Hearthdeep can remember.'),B=new Map();
    const ground=new THREE.RingGeometry(RC+30,9500,180,60).rotateX(-Math.PI/2),gp=ground.attributes.position;
    for(let i=0;i<gp.count;i++){const x=gp.getX(i),z=gp.getZ(i),r=Math.hypot(x,z);if(r<RC+31){const a=Math.atan2(z,x),q=rock.wallR(a,S)-2;gp.setXYZ(i,Math.cos(a)*q,0,Math.sin(a)*q);}else gp.setY(i,groundY(x,z));}
    {const uu=ground.attributes.uv;for(let i=0;i<uu.count;i++)uu.setXY(i,uu.getX(i)*80,uu.getY(i)*80);}ground.computeVertexNormals();put(B,ground,M.ash,0,S,0);
    // the dead city
    for(let k=0;k<420;k++){const a=R()*Math.PI*2,r=2700+Math.pow(R(),0.7)*6400,x=Math.cos(a)*r,z=Math.sin(a)*r;
      if(Math.abs(((a-RA+Math.PI*3)%(Math.PI*2))-Math.PI)<0.02)continue;
      const w=40+R()*90,d=40+R()*90,h=40+R()*R()*560,lean=R()<0.3?(R()-0.5)*0.25:0,ry=R()*Math.PI;
      put(B,BOX,M.ruin,x,S+h/2-6,z,{ry,rx:lean,sx:w,sy:h,sz:d,uv:[Math.round(w/18),Math.round(h/16)]});
      if(R()<0.5){const hh=h*(0.1+R()*0.25);put(B,BOX,M.ruin,x+(R()-0.5)*w*0.4,S+h+hh/2-8,z+(R()-0.5)*d*0.4,{ry:ry+R()*0.5,rx:lean+(R()-0.5)*0.5,rz:(R()-0.5)*0.5,sx:w*(0.3+R()*0.4),sy:hh,sz:d*(0.3+R()*0.4),uv:[2,2]});}
      put(B,CONE,M.ash,x+(R()-0.5)*w,S,z+(R()-0.5)*d,{sx:w*0.6,sy:12+R()*24,sz:d*0.6});}
    flush(B,g);}

  // ======== the Harvest ========
  const crowns=[];
  {const g=part('The Harvest','The works built over the shaft head after the surface was given up: a dome capping the old shaft, the conduits run into it, and seven spires on a ring round it, stepped, finned, burning amber at their crowns. What it does with the heat it takes, nobody below has seen.'),B=new Map();
    put(B,DOME,M.dark,0,S,0,{sx:540,sy:300,sz:540});
    for(let k=0;k<24;k++){const a=k/24*Math.PI*2;put(B,BOX,M.metal,Math.cos(a)*400,S+150,Math.sin(a)*400,{ry:-a,rz:-0.75,sx:10,sy:380,sz:14});}
    for(const [y,r] of [[S+60,532],[S+170,470],[S+250,330]])put(B,CYL,M.metal,0,y,0,{sx:r,sy:10,sz:r});
    put(B,CYL,M.amber,0,S+8,0,{sx:546,sy:6,sz:546});put(B,CYL,M.amber,0,S+300,0,{sx:60,sy:16,sz:60});
    for(let k=0;k<7;k++){const a=k/7*Math.PI*2+0.75,x=Math.cos(a)*2400,z=Math.sin(a)*2400;let y=S,r=150;
      put(B,HEX,M.dark,x,y+100,z,{ry:a,sx:r*1.25,sy:200,sz:r*1.25});y+=200;
      const n=5+(k%3);for(let s=0;s<n;s++){const h=260+((k*3+s*5)%4)*40;put(B,HEX,s%2?M.metal:M.dark,x,y+h/2,z,{ry:a+s*0.26,sx:r,sy:h,sz:r});
        for(let f=0;f<6;f++){const b=a+s*0.26+f/6*Math.PI*2+Math.PI/6;put(B,BOX,M.dark,x+Math.cos(b)*r*0.95,y+h/2,z+Math.sin(b)*r*0.95,{ry:-b,sx:r*0.5,sy:h*0.8,sz:6});}
        put(B,CYL8,M.amber,x,y+h-6,z,{sx:r*0.82,sy:4,sz:r*0.82});y+=h;r*=0.8;}
      put(B,CYL,M.amber,x,y+12,z,{sx:r*0.9,sy:24,sz:r*0.9});put(B,CONE,M.dark,x,y+24+r*2,z,{sx:r*0.6,sy:r*4,sz:r*0.6});crowns.push(V(x,y+24+r*4,z));
      // the overhead conduit in to the dome, on trestles
      const ya=S+140;pipe(B,M.copper,polar(560,a,ya),polar(2250,a,ya),26);for(let rr=700;rr<2250;rr+=220)put(B,BOX,M.dark,Math.cos(a)*rr,S+ya/2-S/2,Math.sin(a)*rr,{ry:-a,sx:10,sy:140,sz:60});}
    flush(B,g);}
  // the swarm round the spires
  const ND=360,dp=new Float32Array(ND*3),dk=Array.from({length:ND},(_,i)=>({s:i%7,r:220+R()*600,h:200+R()*1800,w:(R()<0.5?-1:1)*(0.08+R()*0.2),a:R()*6.28}));
  const dg=new THREE.BufferGeometry();dg.setAttribute('position',new THREE.BufferAttribute(dp,3));
  const swarm=new THREE.Points(dg,new THREE.PointsMaterial({color:0xffb050,size:10,transparent:true,opacity:0.9,depthWrite:false}));swarm.frustumCulled=false;swarm.userData.noWire=true;root.add(swarm);

  // ======== the storm ========
  const SU={uT:{value:0},uF:{value:0}};
  {const sky=new THREE.Mesh(new THREE.SphereGeometry(10500,64,24,0,Math.PI*2,0,Math.PI/2),new THREE.ShaderMaterial({uniforms:SU,side:THREE.BackSide,depthWrite:false,
      vertexShader:'varying vec3 vD;void main(){vD=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}',
      fragmentShader:`uniform float uT,uF;varying vec3 vD;
        float h(vec3 p){return fract(sin(dot(p,vec3(12.9898,78.233,37.719)))*43758.5453);}
        float n(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
          return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
        float fb(vec3 p){float s=0.0,a=0.5;for(int k=0;k<5;k++){s+=a*n(p);p*=2.1;a*=0.5;}return s;}
        void main(){vec3 d=normalize(vD);vec2 q=d.xz/(0.25+d.y);
          float c=fb(vec3(q*1.6,uT*0.02)+vec3(uT*0.01,0.0,0.0)),c2=fb(vec3(q*4.0+vec2(c*2.0),uT*0.03));
          vec3 col=mix(vec3(0.05,0.045,0.045),vec3(0.2,0.18,0.17),smoothstep(0.35,0.75,c*0.6+c2*0.5));
          col+=vec3(0.32,0.17,0.06)*smoothstep(0.35,0.0,d.y)*0.6;           // the works' glow under the cloud, near the horizon
          col+=vec3(0.75,0.8,1.0)*uF*smoothstep(0.3,0.8,c2);
          gl_FragColor=vec4(col,1.0);}`}));
    sky.position.y=S;sky.userData.noWire=true;sky.renderOrder=-1;root.add(sky);}
  const boltM=new THREE.LineBasicMaterial({color:0xe8eeff,transparent:true});let bolts=[],nextBolt=4;
  const strike=()=>{const c=crowns[Math.floor(R()*crowns.length)],pts=[],top=V(c.x+(R()-0.5)*3000,S+5200,c.z+(R()-0.5)*3000);
    for(let i=0;i<=22;i++){const t=i/22;pts.push(V(top.x+(c.x-top.x)*t+(R()-0.5)*400*(1-t)*Math.sin(t*3),top.y+(c.y-top.y)*t,top.z+(c.z-top.z)*t+(R()-0.5)*400*(1-t)));}
    const L=new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),boltM.clone());L.frustumCulled=false;L.userData.noWire=true;root.add(L);bolts.push({L,t:0});SU.uF.value=1;};

  // ======== the lights ========
  for(const [c,i,d,x,y,z] of [[0xff7a30,1.7,2600,0,-2380,0],[0xffc890,0.95,3400,0,-1150,0],[0xd8e8ff,1.05,2400,0,-120,0],[0xffa050,1.6,7000,0,S+900,0]]){
    const L=new THREE.PointLight(c,i,d,1);L.position.set(x,y,z);root.add(L);if(y<-2000)trench.push(L);}

  // ======== the people's things, on every level ========
  const ticks=detail({THREE,root,put,flush,pipe,part,polar,V,M,basic,ph,tex,softT,BOX,CYL,CYL8,HEX,SPH,DOME,CONE,TIERS,tierY,tierR,RC,S,RA,wallR:rock.wallR,rock,ground:groundY,berthA,SITES,sparks:[]});

  const cutaway=section({THREE,root,renderer:api.renderer,camera,RC,S,BOT,TIERS,tierY,tierR,TH,rock,mkRng});

  // ======== the clock ========
  let last=0,t=0;const ease=x=>x<0?0:x>1?1:x*x*(3-2*x);
  animHooks.push(now=>{const dt=Math.min(0.1,(now-(last||now))/1000);last=now;t+=dt;ticks(dt,t);cutaway();
    for(const L of lifts){const u=0.5-0.5*Math.cos((t*L.rate+L.ph)*Math.PI*2);L.car.position.y=L.span[0]+(L.span[1]-L.span[0])*u;}
    // the trench breathes
    const f=0.85+0.15*Math.sin(t*1.7)+0.05*Math.sin(t*7.3);trench[0].material.color.setRGB(f,f,f);trench[1].material.opacity=0.1+0.1*f;meltT.offset.set(t*0.0012,t*0.0007);if(trench[2])trench[2].intensity=1.7*f;
    for(let k=0;k<NP;k++){pAge[k]=(pAge[k]+dt*0.035)%1;const P=pipes[pPipe[k]];pp[k*3]=P.x;pp[k*3+1]=-2140+pAge[k]*(S+30+2140);pp[k*3+2]=P.z;}pg.attributes.position.needsUpdate=true;
    for(let k=0;k<NS;k++){sAge[k]=(sAge[k]+dt*0.12)%1;const s=steam[k%6],a=sAge[k];sp[k*3]=s.x+Math.sin(k*1.3+a*4)*(10+a*70);sp[k*3+1]=s.y+a*260;sp[k*3+2]=s.z+Math.cos(k*2.1+a*3)*(10+a*70);}sg.attributes.position.needsUpdate=true;
    {const u=0.5-0.5*Math.cos(t*0.012*Math.PI*2);climb.position.copy(polar(1560,RA-0.13,0));climb.position.x+=Math.cos(RA-0.13)*-14;climb.position.z+=Math.sin(RA-0.13)*-14;climb.position.y=360+u*(S-420);}
    for(const c of carts){c.a+=c.w*dt;c.c.position.set(Math.cos(c.a)*c.r,-412,Math.sin(c.a)*c.r);c.c.rotation.y=-c.a;}
    // one berth at a time sends its runner out down its tunnel, and later takes it back
    for(const b of berths){const T=(t+b.ph)%240,open=ease((T-10)/6)*(1-ease((T-80)/6))+ease((T-140)/6)*(1-ease((T-206)/6)),FAR=RC+1440;
      for(const L of b.leaves){const p=b.at(RC-22,-350,L.sd*(38+open*80));L.m.position.copy(p);}
      let r=960;if(T>16&&T<80)r=960+ease((T-16)/62)*(FAR-960);else if(T>=80&&T<142)r=FAR;else if(T>=142&&T<204)r=FAR-ease((T-142)/62)*(FAR-960);
      b.ship.position.copy(b.at(r,-358+Math.min(8,Math.max(0,(r-1500)/30)),0));b.ship.visible=r<FAR-1;for(const L of b.beacons)L.visible=open<0.02||(t*1.6%1)<0.5;b.ship.userData.glow.material.opacity=(r>961&&r<FAR)?0.9:0.35;}
    for(const s of dk){s.a+=s.w*dt;const c=crowns[s.s];dp.set([c.x+Math.cos(s.a)*s.r,S+s.h,c.z+Math.sin(s.a)*s.r],dk.indexOf(s)*3);}dg.attributes.position.needsUpdate=true;
    SU.uT.value=t;SU.uF.value=Math.max(0,SU.uF.value-dt*3);nextBolt-=dt;if(nextBolt<0){strike();nextBolt=3+R()*9;}
    bolts=bolts.filter(b=>{b.t+=dt;b.L.material.opacity=Math.max(0,1-b.t/0.4);if(b.t>0.4){root.remove(b.L);b.L.geometry.dispose();b.L.material.dispose();return false;}return true;});});

  const picks=root.children.filter(o=>o.userData.info);for(const b of berths)picks.push(b.ship);
  const where=y=>y>S?'above the ground':y>330?'in the rock':y>-420?'the dock':y>-1820?'the city':'the engineering hall';
  return {radius:6000,minD:40,adaptiveNear:true,pick:picks,group:root,
    hud:()=>{const y=camera.position.y;return y>S?Math.round(y-S)+' m above the surface':((S-y)/1000).toFixed(2)+' km down · '+where(y);}};
}
