// Hearthdeep's detail: what people put on the levels deep.js lays out. Each block is one clickable part, with the
// same toolkit deep.js uses (kit), and returns through `tick` whatever moves. Its own random stream, so adding a stall
// never moves a tower on the surface.
import {mkRng} from '../core/rng.js';
import {structure} from './structure.js';
import {life} from './life.js';

export function detail(kit){
  const {THREE,root,put,flush,pipe,part,polar,V,M,basic,ph,tex,softT,BOX,CYL,CYL8,HEX,SPH,DOME,CONE,TIERS,tierY,tierR,RC,S,RA,wallR,rock,ground,berthA,SITES}=kit;
  const R=mkRng(4711),TAU=Math.PI*2,ticks=[],F=-420,HALL=-2500;
  const LAMP=new THREE.OctahedronGeometry(1,0),POST=new THREE.CylinderGeometry(1,1,1,5,1),TUBE=new THREE.CylinderGeometry(1,1,1,24,1,true);
  const X={cloth:[0xb04a38,0xc88a3a,0x4a7a78,0x8a5a7a,0x7a8a4a,0xb8a888].map(c=>ph(c,{side:THREE.DoubleSide})),white:ph(0xc8c8c0),wood:ph(0x6a4a32),
    water:ph(0x1c4650,{shininess:120,specular:0x99bbcc,transparent:true,opacity:0.88}),pool:basic(0x3fb8d0),crystal:ph(0xa890d8,{shininess:120,specular:0xffffff,emissive:0x38205a}),
    leaf:ph(0x4a7a3a),skin:new THREE.MeshLambertMaterial({color:0xffffff}),dead:ph(0x4a4641)};
  // many of one thing: rows of [x,y,z,ry,sx,sy,sz]
  const o3=new THREE.Object3D();
  const many=(parent,geo,mat,rows)=>{const m=new THREE.InstancedMesh(geo,mat,rows.length);rows.forEach((q,i)=>{o3.position.set(q[0],q[1],q[2]);o3.rotation.set(0,q[3]||0,0);o3.scale.set(q[4],q[5],q[6]);o3.updateMatrix();m.setMatrixAt(i,o3.matrix);});
    m.frustumCulled=false;m.userData.noWire=true;parent.add(m);return m;};
  // a box at (radius, angle, height), x out from the spine, z along the ring
  const at=(B,mat,r,a,y,sx,sy,sz,o={})=>put(B,o.geo||BOX,mat,Math.cos(a)*r,y,Math.sin(a)*r,Object.assign({ry:-a,sx,sy,sz},o));
  const people=[],walk=(n,r,y,o={})=>{for(let k=0;k<n;k++)people.push({r:r+(R()-0.5)*(o.w||8),y,a:o.a===undefined?R()*TAU:o.a+(R()-0.5)*o.da,w:(R()<0.5?-1:1)*(0.6+R()*0.9)*(o.v||1)/Math.max(60,r),a0:o.a,da:o.da});};

  Object.assign(kit,{many,at,walk,LAMP,POST,X,puffs:[]});Object.assign(M,{woodm:X.wood,road:ph(0x3c3936,{shininess:4}),paint:ph(0xffffff,{shininess:30})});
  const more=[structure(kit),life(kit)];

  // ======== the ledges: rails, lamps, stairs, and the people on them ========
  {const g=part('The ledges','Every terrace keeps its edge clear: a walk twenty metres wide, railed and lit, all the way round the well. By custom the walk is nobody\'s, so it is where everyone is. The stairs climb the faces in pairs; there are more than two thousand steps from the floor of the well to the top ledge, and people race them once a year.'),B=new Map();
    const posts=[],lampP=[],lampH=[];
    for(let i=0;i<TIERS;i++){const y=tierY(i),r=tierR(i);
      for(const h of [0.7,1.3])put(B,new THREE.TorusGeometry(r+3,0.12,4,180).rotateX(Math.PI/2),M.steel,0,y+4+h,0);
      const n=Math.round(TAU*r/7);for(let k=0;k<n;k++){const a=k/n*TAU;posts.push([Math.cos(a)*(r+3),y+4.7,Math.sin(a)*(r+3),0,0.14,1.5,0.14]);}
      const m=Math.round(TAU*r/46);for(let k=0;k<m;k++){const a=k/m*TAU,x=Math.cos(a)*(r+15),z=Math.sin(a)*(r+15);lampP.push([x,y+5,z,0,0.22,10,0.22]);lampH.push([x,y+10.4,z,0,0.9,1.2,0.9]);}
      walk(130+i*26,r+9,y+0.9);
      // the stairs: two flights and a landing against the face of the next terrace
      if(i<TIERS-1)for(let k=0;k<5;k++){const r2=tierR(i+1)-6,a0=k/5*TAU+i*0.47+0.2,run=78,da=run/r2,sl=Math.atan2(70,run),L=Math.hypot(70,run);
        for(let q=0;q<2;q++){const a=a0,rr=r2-q*9,yy=y+35+q*70;at(B,M.slab,rr,a,yy,7,2,L,{rx:q?sl:-sl});at(B,M.steel,rr-3.4,a,yy+2.4,0.3,0.3,L,{rx:q?sl:-sl});
          at(B,M.slab,r2-4.5,a0+(q?-1:1)*(da/2+6/r2),y+70*(q+1),17,2,14);}
        at(B,M.lamp,r2-9,a0+da/2+6/r2,y+74,1.4,1.4,1.4);}}
    many(g,POST,M.steel,posts);many(g,POST,M.dark,lampP);many(g,LAMP,M.lamp,lampH);flush(B,g);}

  // ======== the water ========
  {const g=part('The Long Water','The city\'s river. Seepage out of the old rock is gathered in the cisterns on the top ledge, and let down the terraces in a channel, a fall at each face, so that every ledge can draw from it. It ends in the ring pool at the bottom of the well and is pumped up again, warm.'),B=new Map(),a=SITES.water;
    const flow=tex(64,128,c=>{c.clearRect(0,0,64,128);const r=mkRng(5);for(let i=0;i<220;i++){c.fillStyle=`rgba(${200+r()*55|0},235,245,${0.12+r()*0.4})`;const h=10+r()*50,y=r()*128,x=r()*64,w=1+r()*3;c.fillRect(x,y,w,h);c.fillRect(x,y-128,w,h);}});
    const fall=new THREE.MeshBasicMaterial({map:flow,color:0x9fc8d0,transparent:true,depthWrite:false,side:THREE.DoubleSide,opacity:0.85});
    for(let i=0;i<TIERS;i++){const y=tierY(i),r=tierR(i),r2=i<TIERS-1?tierR(i+1):RC-150,L=r2-r;
      at(B,X.water,r+L/2,a,y+2.2,L,1.2,12);for(const s of [-1,1])at(B,M.stone,r+L/2,a+s*8/(r+L/2),y+2.4,L,3.4,3);
      for(let k=1;k<3;k++)at(B,M.slab,r+L*k/3,a,y+5,8,1.4,24);
      const m=new THREE.Mesh(new THREE.PlaneGeometry(12,tierY(0)-(-1820),1,1),fall);m.position.copy(polar(r-2,a,y-70));m.rotation.y=-a-Math.PI/2;m.userData.noWire=true;g.add(m);}
    ticks.push(dt=>{flow.offset.y=(flow.offset.y+dt*0.55)%1;});
    const pool=new THREE.RingGeometry(290,346,96,1).rotateX(-Math.PI/2);put(B,pool,X.water,0,-1815.5,0);
    for(const r of [289,347])put(B,new THREE.TorusGeometry(r,2.2,5,96).rotateX(Math.PI/2),M.stone,0,-1815,0);
    for(let k=0;k<5;k++)at(B,M.slab,318,a+0.6+k*TAU/5,-1813,66,1.6,12);
    // the cisterns
    for(let k=-2;k<=2;k++)if(k){const p=polar(1590,a+k*0.052,tierY(7));put(B,CYL,M.copper,p.x,p.y+32,p.z,{sx:30,sy:64,sz:30});put(B,DOME,M.copper,p.x,p.y+64,p.z,{sx:30,sy:9,sz:30});for(const h of [12,34,56])put(B,CYL,M.dark,p.x,p.y+h,p.z,{sx:31,sy:2,sz:31});}
    flush(B,g);}

  // ======== the market, the school, the infirmary, the works, the farms ========
  {const g=part('The Second Ledge market','Four hundred stalls on the second terrace, under cloth dyed in the colour of the family that keeps it. Mushrooms, cellar fish, mended tools, and things the surface parties bring down: glass, wire, once a piano.'),B=new Map(),y=tierY(1),r=tierR(1);
    const poles=[];for(let row=0;row<5;row++)for(let k=0;k<34;k++){if(R()<0.1)continue;const a=SITES.market[0]+(SITES.market[1]-SITES.market[0])*(k+0.5)/34,rr=r+34+row*21,w=8+R()*4,h=4.4+R()*1.6;
        at(B,X.cloth[Math.floor(R()*6)],rr,a,y+h,11,0.3,w,{rz:(R()-0.5)*0.35});at(B,X.wood,rr+2,a,y+1,4,2,w*0.8);
        for(let q=0;q<4;q++)at(B,[M.rust,X.leaf,M.copper,X.white,X.cloth[q]][Math.floor(R()*5)],rr+2+(R()-0.5)*3,a+(R()-0.5)*w*0.6/rr,y+2.5,1+R(),1,1+R());
        for(const [dr,s] of [[-4.5,-1],[-4.5,1],[4.5,-1],[4.5,1]]){const p=polar(rr+dr,a+s*w*0.45/rr,y+h/2);poles.push([p.x,p.y,p.z,0,0.12,h,0.12]);}
        if(R()<0.5)at(B,M.lamp,rr,a,y+h-1,0.7,0.7,0.7);}
    many(g,POST,M.dark,poles);for(let q=0;q<5;q++)walk(45,r+24+q*21,y+0.9,{w:6,a:(SITES.market[0]+SITES.market[1])/2,da:SITES.market[1]-SITES.market[0]});flush(B,g);}

  {const g=part('The Lantern School','The school and the library under one dome on the third ledge. The glass of the dome came down from the surface a pane at a time. On its floor is a map of the sky, drawn from memory by the last people who had seen it.'),B=new Map(),y=tierY(2),c=polar(tierR(2)+82,SITES.school,y);
    for(let s=0;s<3;s++)put(B,CYL,M.stone,c.x,y+1+s*2,c.z,{sx:54-s*3,sy:2,sz:54-s*3});put(B,TUBE,X.white,c.x,y+17,c.z,{sx:34,sy:22,sz:34});
    for(let k=0;k<20;k++){const a=k/20*TAU,x=c.x+Math.cos(a)*43,z=c.z+Math.sin(a)*43;put(B,CYL8,X.white,x,y+17,z,{sx:1.8,sy:22,sz:1.8});put(B,BOX,M.lamp,c.x+Math.cos(a+0.16)*34.4,y+16,c.z+Math.sin(a+0.16)*34.4,{ry:-a-0.16,sx:0.6,sy:14,sz:5});}
    put(B,CYL,M.stone,c.x,y+29.5,c.z,{sx:47,sy:3,sz:47});put(B,DOME,M.lampGlass,c.x,y+31,c.z,{sx:34,sy:26,sz:34});
    for(let k=0;k<6;k++)put(B,new THREE.TorusGeometry(34.3,0.7,5,24,Math.PI),M.copper,c.x,y+31,c.z,{ry:k/6*Math.PI,sy:0.77});
    put(B,CYL8,M.copper,c.x,y+62,c.z,{sx:4,sy:10,sz:4});put(B,CONE,M.copper,c.x,y+71,c.z,{sx:5,sy:9,sz:5});flush(B,g);}

  {const g=part('The farms','The fourth ledge feeds the city: racks five trays deep under red and blue lamps, mushrooms in the dark sheds behind, and tanks of blind fish that came in with the seepage and stayed. The lamps never go out here, and children are told that this is what noon was like.'),B=new Map(),y=tierY(3),r=tierR(3),legs=[];
    for(let k=0;k<110;k++){const a=k/110*TAU;if(SITES.clear(3,a,r+80,14))continue;for(let row=0;row<3;row++){const rr=r+42+row*36;if(R()<0.07){at(B,X.pool,rr,a,y+4.2,20,0.4,20);at(B,M.metal,rr,a,y+2,22,4,22);continue;}
        for(let h=0;h<4;h++){at(B,X.leaf,rr,a,y+2+h*5,24,1.4,17);at(B,M.farm,rr,a,y+5.8+h*5,22,0.3,1.2);}
        for(const [dr,s] of [[-12,-1],[-12,1],[12,-1],[12,1]]){const p=polar(rr+dr,a+s*8.5/rr,y+10.5);legs.push([p.x,p.y,p.z,0,0.25,21,0.25]);}}}
    many(g,POST,M.steel,legs);walk(120,r+60,y+0.9,{w:70});flush(B,g);}

  {const g=part('The tram','One line, one ring, round the fifth ledge. Four cars, a bell, and no fare.'),B=new Map(),y=tierY(4),r=tierR(4)+19;
    for(const d of [-1,1])put(B,new THREE.TorusGeometry(r+d,0.18,4,220).rotateX(Math.PI/2),M.steel,0,y+0.4,0);
    for(let k=0;k<8;k++){const a=k/8*TAU+0.2;at(B,M.slab,r+6,a,y+0.8,5,1.6,30);at(B,X.cloth[2],r+6,a,y+6,7,0.4,30);for(const s of [-1,1])at(B,M.dark,r+7,a+s*13/r,y+3.5,0.4,5,0.4);at(B,M.lamp,r+6,a,y+5.5,0.6,0.5,20);}
    flush(B,g);const cars=[];for(let k=0;k<4;k++){const c=new THREE.Group(),B2=new Map();put(B2,BOX,M.hazard,0,2.2,0,{sx:3.6,sy:2,sz:20});put(B2,BOX,M.lamp,0,4,0,{sx:3.3,sy:1.6,sz:19});put(B2,BOX,M.rust,0,5.1,0,{sx:3.8,sy:0.7,sz:20.4});
      for(let q=-4;q<=4;q++)put(B2,BOX,M.rust,0,4,q*2.3,{sx:3.5,sy:1.7,sz:0.3});flush(B2,c);c.traverse(o=>{o.userData.noWire=true;});g.add(c);cars.push({c,a:k/4*TAU});}
    // sixteen stops' worth of pauses: the angle runs on a clock that eases into each stop
    ticks.push((dt,t)=>{for(const q of cars){const u=t/26+q.a/TAU*8,i=Math.floor(u),f=Math.min(1,(u-i)*1.35),a=(i+f*f*(3-2*f))/8*TAU+0.2;q.c.position.copy(polar(r,a,y));q.c.rotation.y=-a;}});}

  {const g=part('The infirmary','White tile, green lamps, the cleanest air in the city: it has the first branch off the great fans. Most of what it treats is lungs.'),B=new Map(),y=tierY(5),r=tierR(5),a=SITES.infirmary;
    at(B,X.white,r+85,a,y+14,60,28,110);at(B,X.white,r+85,a,y+34,40,14,60);for(const s of [-1,1])at(B,X.white,r+62,a+s*62/r,y+9,90,18,24);
    for(let f=0;f<4;f++)at(B,M.cool,r+54.6,a,y+5+f*6.4,0.6,2.4,104);at(B,M.green,r+64.6,a,y+35,0.6,4,16);for(const s of [-1,1])at(B,M.cool,r+16.8,a+s*62/r,y+9,0.6,6,16);
    at(B,M.metal,r+100,a,y+48,10,16,10,{geo:CYL8});flush(B,g);walk(40,r+30,y+0.9,{w:24,a,da:0.12});}

  {const g=part('The smiths\' ledge','The seventh terrace is the loud one: forges, foundries, the gas holders that feed them, and the shops where everything in Hearthdeep is mended, because nothing in it can be replaced.'),B=new Map(),y=tierY(6),r=tierR(6);
    const sparks=[];for(let k=0;k<16;k++){const a=SITES.smiths[0]+(SITES.smiths[1]-SITES.smiths[0])*(k+0.5)/16;
      if(k%5===2){const p=polar(r+84,a,y);put(B,CYL,M.rust,p.x,y+22,p.z,{sx:27,sy:44,sz:27});put(B,DOME,M.rust,p.x,y+44,p.z,{sx:27,sy:7,sz:27});for(let q=0;q<10;q++)put(B,BOX,M.dark,p.x+Math.cos(q/10*TAU)*29,y+29,p.z+Math.sin(q/10*TAU)*29,{sx:1.4,sy:58,sz:1.4});put(B,new THREE.TorusGeometry(29,0.8,5,24).rotateX(Math.PI/2),M.dark,p.x,y+57,p.z);continue;}
      at(B,M.dark,r+84,a,y+12,86,24,42);for(let q=0;q<4;q++)at(B,M.rust,r+54+q*20,a,y+27,20,1.4,46,{rz:0.42});at(B,M.heat,r+40.6,a,y+6,0.6,10,14);
      const p=polar(r+112,a+12/r,y+42);put(B,CYL8,M.rust,p.x,p.y,p.z,{sx:4,sy:62,sz:4});sparks.push(polar(r+36,a,y+5));}
    flush(B,g);kit.sparks.push(...sparks);walk(70,r+28,y+0.9,{w:18,a:(SITES.smiths[0]+SITES.smiths[1])/2,da:SITES.smiths[1]-SITES.smiths[0]});}

  // ======== over the well: gondolas, lines, fans ========
  {const g=part('The well lines','Two cable lines cross the open well, so that going across does not mean going round. The small lines between them carry washing, post and gossip.'),B=new Map(),cars=[];
    for(const [i,a0,a1] of [[6,0.95,3.0],[4,3.55,5.6]]){const y=tierY(i),p=polar(tierR(i)+10,a0,y+26),q=polar(tierR(i)+10,a1,y+26),n=24;
      for(const [e,a] of [[p,a0],[q,a1]]){put(B,BOX,M.rust,e.x,y+14,e.z,{ry:-a,sx:5,sy:28,sz:12});put(B,CYL,M.metal,e.x,y+27,e.z,{sx:8,sy:2,sz:8});put(B,BOX,M.lamp,e.x,y+30,e.z,{sx:2,sy:2,sz:2});}
      const L=u=>V(p.x+(q.x-p.x)*u,p.y-60*4*u*(1-u)*0.5,p.z+(q.z-p.z)*u),side=V(-(q.z-p.z),0,q.x-p.x).normalize().multiplyScalar(7);
      for(const s of [-1,1])for(let k=0;k<n;k++)pipe(B,M.dark,L(k/n).addScaledVector(side,s),L((k+1)/n).addScaledVector(side,s),0.3,POST);
      for(const s of [-1,1])for(let k=0;k<3;k++){const c=new THREE.Group(),B2=new Map();put(B2,BOX,M.hazard,0,-8,0,{sx:5,sy:2.4,sz:9});put(B2,BOX,M.lamp,0,-6,0,{sx:4.6,sy:1.8,sz:8.6});put(B2,BOX,M.dark,0,-4.6,0,{sx:5.4,sy:0.8,sz:9.4});put(B2,BOX,M.dark,0,-2,0,{sx:0.4,sy:5,sz:0.4});flush(B2,c);c.traverse(o=>{o.userData.noWire=true;});c.rotation.y=Math.atan2(q.x-p.x,q.z-p.z);g.add(c);cars.push({c,L,side,s,u:k/3});}}
    ticks.push(dt=>{for(const q of cars){q.u=(q.u+dt*0.012)%1;q.c.position.copy(q.L(q.s>0?q.u:1-q.u)).addScaledVector(q.side,q.s);}});
    // washing: from one ledge's lamp posts to the next along, with cloth on it
    for(let k=0;k<70;k++){const i=Math.floor(R()*7),r=tierR(i)-1,a=R()*TAU,d=44/r,y=tierY(i)+4;const p=polar(r,a,y),q=polar(r,a+d,y),m=8;let o=p.clone();
      for(let j=1;j<=m;j++){const u=j/m,e=V(p.x+(q.x-p.x)*u,y-9*u*(1-u)*4*0.5,p.z+(q.z-p.z)*u);pipe(B,M.dark,o,e,0.07,POST);if(R()<0.75)put(B,BOX,X.cloth[Math.floor(R()*6)],(o.x+e.x)/2,(o.y+e.y)/2-1.2,(o.z+e.z)/2,{ry:-a-d*u,sx:0.12,sy:2+R(),sz:2.4+R()*1.6});o=e;}}
    flush(B,g);}

  {const g=part('The great fans','Five fans in the roof of the city, each ninety metres across, drawing the used air up through the dock and out along the runners\' tunnels. If they stopped, the top terraces would know within the hour. They have stopped twice.'),B=new Map(),rot=[];
    for(let k=0;k<5;k++){const a=k/5*TAU+0.55,p=polar(900,a,-512);put(B,new THREE.TorusGeometry(48,5,8,40).rotateX(Math.PI/2),M.metal,p.x,p.y,p.z);put(B,new THREE.CircleGeometry(47,40).rotateX(Math.PI/2),M.black,p.x,-501,p.z);
      for(let q=0;q<3;q++)put(B,BOX,M.dark,p.x,p.y-5,p.z,{ry:q*Math.PI/3,sx:96,sy:2,sz:2.4});put(B,CYL8,M.rust,p.x,p.y-4,p.z,{sx:8,sy:10,sz:8});
      // the duct it feeds, along the roof and into the spine
      for(const s of [-1,1]){const q=polar(852,a,-518),e=polar(370,a,-518);q.x+=-Math.sin(a)*s*12;q.z+=Math.cos(a)*s*12;e.x+=-Math.sin(a)*s*12;e.z+=Math.cos(a)*s*12;pipe(B,M.steel,q,e,8);}
      const f=new THREE.Group(),B2=new Map();for(let q=0;q<7;q++){const b=q/7*TAU;put(B2,BOX,M.steel,Math.cos(b)*25,0,Math.sin(b)*25,{ry:-b,rx:0.45,sx:38,sy:0.8,sz:13});}flush(B2,f);f.position.copy(p);f.traverse(o=>{o.userData.noWire=true;});g.add(f);rot.push(f);}
    ticks.push(dt=>{for(const f of rot)f.rotation.y+=dt*1.5;});flush(B,g);}

  {const g=part('The Moot','The steps round the Hearthstone, where the city meets. There is no roof to the meeting and no door: anyone on any ledge can lean on the rail and listen, and the well carries the sound up.'),B=new Map();
    for(let s=0;s<5;s++){const r=172+s*14;put(B,new THREE.CylinderGeometry(r,r,3+s*3,72,1,true),M.stoneIn,0,-1815+(3+s*3)/2,0);put(B,new THREE.RingGeometry(r,r+14,72,1).rotateX(-Math.PI/2),M.stone,0,-1815+3+s*3,0);}
    put(B,new THREE.CylinderGeometry(242,242,15,72,1,true),M.stone,0,-1807.5,0);
    for(let k=0;k<12;k++){const a=k/12*TAU;at(B,X.cloth[k%6],161,a,-1800,0.5,18,7);at(B,M.dark,161,a,-1796,0.6,30,0.6);}
    flush(B,g);for(let s=0;s<5;s++)walk(26,178+s*14,-1811+s*3,{w:4});walk(60,120,-1809,{w:60});}

  // ======== the engineering hall ========
  {const g=part('The watch room','Where the heat is kept. Four people sit here at every hour of every day, with one hand, the saying goes, on the planet\'s pulse. The red wheel on the end wall shuts the trench. Nobody has ever turned it, and everyone is shown how.'),B=new Map(),a=1.85,r=900,y=-2198;
    at(B,M.metal,r,a,y-3,90,6,130);at(B,M.dark,r,a,y+31,84,4,124);at(B,M.metal,r,a,y+5,78,10,118);at(B,M.lampGlass,r,a,y+19,76,18,116);
    for(let q=-4;q<=4;q++)for(const d of [-39,39])at(B,M.dark,r+d,a+q*14/r,y+19,1.4,20,1.4);for(let q=0;q<9;q++)at(B,[M.green,M.amber,M.cool][q%3],r-30,a+(q-4)*11/r,y+12,3,5,7);
    for(const [dr,dz] of [[-36,-50],[36,-50],[-36,50],[36,50]]){const p=polar(r+dr,a+dz/r,0);pipe(B,M.rust,V(p.x,HALL,p.z),V(p.x,y-6,p.z),3,CYL8);}
    at(B,M.red,r,a+60/r,y+18,9,9,1.6,{geo:new THREE.TorusGeometry(0.9,0.12,6,20)});flush(B,g);}

  {const g=part('The hall floor','Pumps, tanks, pipe and tools. The pumps send the spent water back down to the rock; the blue pools are where it cools first. The fitters\' bays along the wall keep one spare of everything, and a spare rotor that has been waiting for its turn for sixty years.'),B=new Map(),rot=[];
    for(let k=0;k<30;k++){const a=k/30*TAU+0.05;if((a>3.7&&a<4.95)||(a>5.05&&a<5.85))continue;const r=1420+(k%2)*44,p=polar(r,a,HALL);
      if(k%5===0){put(B,CYL,M.steel,p.x,HALL+55,p.z,{sx:34,sy:110,sz:34});put(B,DOME,M.steel,p.x,HALL+110,p.z,{sx:34,sy:14,sz:34});for(const h of [20,60,100])put(B,CYL,M.dark,p.x,HALL+h,p.z,{sx:35.5,sy:3,sz:35.5});
        for(let h=0;h<26;h++)at(B,M.hazard,r-36,a,HALL+3+h*4,0.5,0.5,5);for(const s of [-1,1])at(B,M.hazard,r-36,a+s*2.6/r,HALL+54,0.5,108,0.5);}
      else{at(B,M.dark,r,a,HALL+5,44,10,22);put(B,CYL8,M.copper,p.x,HALL+20,p.z,{ry:-a,rz:Math.PI/2,sx:10,sy:24,sz:10});at(B,M.rust,r+16,a,HALL+18,16,16,16);at(B,M.green,r+16,a,HALL+27,3,2,3);
        pipe(B,M.steel,polar(r-12,a,HALL+20),polar(r-12,a,HALL+64),4,CYL8);pipe(B,M.steel,polar(r-12,a,HALL+64),polar(wallR(a,HALL+64)+10,a,HALL+64),4,CYL8);
        at(B,M.red,r-12,a,HALL+48,6,6,6,{geo:new THREE.TorusGeometry(1,0.14,5,14)});}}
    for(let k=0;k<3;k++){const a=2.49+k*0.13;at(B,M.stone,1270,a,HALL+5,96,10,150);at(B,X.pool,1270,a,HALL+10.4,82,0.6,136);for(let q=-3;q<=3;q++)at(B,M.metal,1270,a+q*20/1270,HALL+12,90,1.2,2);}
    // the fitters' bays
    for(let k=0;k<9;k++){const a=3.78+k*0.13,r=1520;at(B,M.dark,r+60,a,HALL+26,8,52,150);at(B,M.metal,r,a+78/r,HALL+18,120,36,3);at(B,M.rust,r+10,a,HALL+54,130,3,160,{rz:0.06});at(B,M.lamp,r-10,a,HALL+50,3,1.5,90);
      for(let q=0;q<3;q++){at(B,X.wood,r-20+q*24,a+(q-1)*38/r,HALL+6,12,1.6,26);for(let j=0;j<3;j++)at(B,[M.steel,M.copper,M.hazard][j],r-20+q*24,a+((q-1)*38+(j-1)*8)/r,HALL+8.5,4,3+R()*3,4);}
      for(let h=0;h<4;h++)for(let j=0;j<6;j++)if(R()<0.8)at(B,[M.rust,M.steel,M.copper,M.hazard][Math.floor(R()*4)],r+48,a+(j-2.5)*22/r,HALL+7+h*11,9,6,14);
      if(k%2===0)kit.sparks.push(polar(r-20,a,HALL+9));}
    {const a=4.19,r=1330,p=polar(r,a,HALL);for(let q=-4;q<=4;q++)put(B,CYL,M.steel,p.x-Math.sin(a)*q*18,HALL+42,p.z+Math.cos(a)*q*18,{ry:-a-Math.PI/2,rz:Math.PI/2,sx:34-Math.abs(q)*3,sy:5,sz:34-Math.abs(q)*3});
      at(B,M.metal,r,a,HALL+42,7,7,200);for(const s of [-1,1])at(B,M.hazard,r,a+s*88/r,HALL+20,40,40,8);}
    // the turbines' open ends: a wheel of blades, turning
    for(let k=0;k<6;k++){const b=k/6*TAU+Math.PI/6,T=b+Math.PI/2,c=polar(1150,b,-2380);c.x-=Math.cos(T)*146;c.z-=Math.sin(T)*146;const f=new THREE.Group(),B2=new Map();
      put(B2,SPH,M.hazard,0,0,0,{sx:10,sy:10,sz:10});for(let q=0;q<14;q++){const u=q/14*TAU;put(B2,BOX,M.steel,0,Math.cos(u)*32,Math.sin(u)*32,{rx:u,sx:7,sy:48,sz:2.4});}flush(B2,f);f.traverse(o=>{o.userData.noWire=true;});
      const h=new THREE.Group();h.position.copy(c);h.rotation.y=-T;h.add(f);g.add(h);rot.push(f);}
    ticks.push(dt=>{for(const f of rot)f.rotation.x+=dt*5;});
    // the heat in the rock itself: cracks in the floor round the trench
    for(let k=0;k<26;k++){let a=R()*TAU,r=456;const n=3+Math.floor(R()*4);for(let j=0;j<n;j++){const a1=a+(R()-0.5)*0.09,r1=r+14+R()*18;pipe(B,M.heat,polar(r,a,HALL+0.2),polar(r1,a1,HALL+0.2),1.5*(1-j/n)+0.3,POST);a=a1;r=r1;}}
    walk(120,1330,HALL+0.9,{w:260});walk(40,900,-2197.6,{w:8});walk(60,1480,HALL+0.9,{w:60,a:4.3,da:1.1});flush(B,g);}

  // ======== the dock ========
  {const g=part('The dock floor','Between the berths: stores in boxes older than anyone stacking them, the charging masts, the tool sheds, and the opening they call the Eye, where the dock looks down into the city.'),B=new Map();
    // the Eye: its rim, rail, ribs and the four bridges to the rotunda
    put(B,new THREE.TorusGeometry(362,5,6,96).rotateX(Math.PI/2),M.hazard,0,F+1,0);for(const h of [3,6])put(B,new THREE.TorusGeometry(368,0.3,4,96).rotateX(Math.PI/2),M.steel,0,F+h,0);
    for(let k=0;k<24;k++)at(B,M.dark,255,k/24*TAU,F-6,214,7,3);put(B,new THREE.TorusGeometry(255,2,5,72).rotateX(Math.PI/2),M.dark,0,F-5,0);
    for(let k=0;k<4;k++){const a=k*Math.PI/2+0.26;at(B,M.metal,262,a,F+0.5,228,3,22);for(const s of [-1,1]){at(B,M.steel,262,a+s*10/262,F+6,228,0.5,0.5);for(let q=0;q<9;q++)at(B,M.lamp,160+q*25,a+s*10/(160+q*25),F+6.6,0.9,0.9,0.9);}}
    for(let k=0;k<6;k++){const a=berthA(k)+Math.PI/6;
      if(k%3===2){ // charging masts and drums
        for(let q=0;q<6;q++){const p=polar(800+(q%3)*95,a+(q<3?-1:1)*0.06,F);put(B,CYL,q%2?M.copper:X.white,p.x,F+28,p.z,{sx:20,sy:56,sz:20});put(B,DOME,q%2?M.copper:X.white,p.x,F+56,p.z,{sx:20,sy:9,sz:20});put(B,CYL8,M.hazard,p.x,F+20,p.z,{sx:20.6,sy:4,sz:20.6});}
        at(B,M.rust,900,a,F+60,14,120,14);at(B,M.cool,900,a,F+122,16,5,16);}
      else if(k!==1)for(let q=0;q<70;q++){const rr=760+Math.floor(R()*11)*34,z=(Math.floor(R()*7)-3)*18,h=Math.floor(R()*R()*4);for(let j=0;j<=h;j++)at(B,[M.rust,M.steel,M.hazard,M.copper,X.cloth[2],M.dark][Math.floor(R()*6)],rr,a+z/rr,F+6+j*12,30,11.4,13);}
      // a shed at the wall, lit, and a jib crane before it
      {const rr=1440;at(B,M.metal,rr,a,F+18,60,36,150);at(B,M.dark,rr,a,F+38,70,4,160);at(B,M.lamp,rr-30.5,a,F+22,0.8,8,130);for(let q=-2;q<=2;q++)at(B,M.dark,rr-30.8,a+q*28/rr,F+12,1,24,10);
        const p=polar(1330,a,F);put(B,CYL8,M.hazard,p.x,F+45,p.z,{sx:4,sy:90,sz:4});at(B,M.hazard,1290,a,F+88,110,5,5);at(B,M.dark,1246,a,F+70,0.6,34,0.6);at(B,M.rust,1246,a,F+50,10,8,10);}
      walk(26,1000,F+0.9,{w:420,a,da:0.3});}
    for(let k=0;k<3;k++)walk(14,1100,F+0.9,{w:300,a:berthA(k*2),da:0.12});
    // roof trusses and their lamps
    for(let k=0;k<24;k++){const a=k/24*TAU;at(B,M.dark,860,a,236,1560,8,5);at(B,M.dark,860,a,214,1560,4,4);for(let q=0;q<16;q++)at(B,M.dark,120+q*98,a,225,3,26,3,{rz:q%2?0.8:-0.8});for(let q=1;q<5;q++)at(B,M.cool,q*330,a,210,26,2,4);}
    for(const r of [500,1000,1500])put(B,new THREE.TorusGeometry(r,3,5,96).rotateX(Math.PI/2),M.dark,0,225,0);
    flush(B,g);}

  {const g=part('The seventh hull','A new runner on the slip, the first laid down in forty years. The ribs are conduit steel, cut from the pipe that failed. She has a name already, chosen by the school, and the yard will not say what it is until she moves.'),B=new Map(),a=berthA(1)+Math.PI/6,q0=new THREE.Quaternion();
    const loc=(x,y,z)=>V(Math.cos(a)*(980+x)-Math.sin(a)*z,F+62+y,Math.sin(a)*(980+x)+Math.cos(a)*z);
    for(let x=-100;x<=70;x+=14){const p=loc(x,0,0),full=x<-20;put(B,new THREE.TorusGeometry(26,1.4,6,28,full?TAU:Math.PI*1.2),M.steel,p.x,p.y,p.z,{ry:-a+Math.PI/2,rz:full?0:-Math.PI*1.1});}
    for(const [y,z] of [[-26,0],[-18,18],[-18,-18],[0,26],[0,-26]])pipe(B,M.steel,loc(-100,y,z),loc(70,y,z),1.3,CYL8);
    for(let k=0;k<16;k++){const x=-93+(k%6)*14,b=Math.PI+(k/16-0.5)*2.6,p=loc(x,Math.cos(b)*27,Math.sin(b)*27);put(B,BOX,M.rust,p.x,p.y,p.z,{ry:-a,rx:b,sx:13,sy:1,sz:13});}
    for(const s of [-1,1]){for(let x=-110;x<=90;x+=25){pipe(B,M.hazard,loc(x,-62,s*42),loc(x,40,s*42),0.9,CYL8);pipe(B,M.hazard,loc(x,-62,s*50),loc(x,40,s*50),0.9,CYL8);}
      for(const y of [-30,0,30]){const p=loc(-10,y,s*46);put(B,BOX,X.wood,p.x,p.y,p.z,{ry:-a,sx:205,sy:1,sz:10});}}
    for(const x of [-80,-20,40]){const p=loc(x,-45,0);put(B,BOX,M.dark,p.x,p.y,p.z,{ry:-a,sx:12,sy:34,sz:40});}
    kit.sparks.push(loc(-30,10,27),loc(22,-18,-26),loc(50,20,18));flush(B,g);walk(18,980,F+0.9,{w:220,a,da:0.14});}

  {const g=part('The runners\' tunnels','Six bores through living rock, the longest of them nine hundred kilometres. Lamps for the first mile; after that a runner carries its own light.'),B=new Map(),bore=rock.stone.clone();bore.onBeforeCompile=rock.stone.onBeforeCompile;bore.side=THREE.BackSide;
    for(let k=0;k<6;k++){const a=berthA(k),L=1500,p=polar(RC+60+L/2,a,-350);put(B,new THREE.CylinderGeometry(78,78,L,28,8,true),bore,p.x,p.y,p.z,{ry:-a,rz:Math.PI/2,uv:[3,10]});
      for(let q=0;q<14;q++){const e=polar(RC+110+q*104,a,-350);put(B,new THREE.TorusGeometry(76,2.5,5,28),M.metal,e.x,e.y,e.z,{ry:-a+Math.PI/2});const l=polar(RC+110+q*104,a,-350+70);put(B,BOX,M.amber,l.x,l.y,l.z,{ry:-a,sx:12,sy:3,sz:6});}
      for(const s of [-1,1])at(B,M.steel,RC+60+L/2,a+s*18/(RC+L/2),-426,L,3,3,{ry:-a});}
    flush(B,g);}

  // ======== the long rise ========
  {const g=part('The old levels','The city was not always this deep. Each of these broken ledges was Hearthdeep once, for a lifetime or two, until the cold or the Harvest came down to it and the people went lower. There are names on the doors still. Lamps are kept lit on the stairs, for manners.'),B=new Map();
    const lamps=[];for(const [y,n] of [[820,4],[1330,3],[1900,4],[2480,3],[3020,2]]){for(let k=0;k<n;k++){const a0=RA+0.55+(k+R()*0.4)/n*(TAU-1.1),span=0.35+R()*0.5,seg=Math.round(span/0.035);if(a0+span>RA+TAU-0.35)continue;
        for(let q=0;q<seg;q++){const a=a0+q/seg*span,e=Math.min(1,Math.min(q,seg-1-q)/4+0.25),w=wallR(a,y),d=(70+90*rock.noise(a*9,y,k))*e,r=w-d/2;
          at(B,M.stone,r,a,y-7,d+30,14+R()*5,TAU*w/ (TAU/0.035)*1.06,{uv:[1,0.4]});at(B,M.stone,w-d*0.22,a,y-24,d*0.55+20,26,62,{uv:[1,0.4],rz:0.3});
          if(R()<0.72&&d>50){const h=9+R()*R()*38,bw=16+R()*22,br=w-16-R()*(d-44);at(B,M.ruin,br,a,y+h/2,16+R()*12,h,bw,{uv:[2,Math.max(1,Math.round(h/12))]});if(R()<0.5)at(B,M.ruin,br+2,a+6/br,y+h+3,10,8,bw*0.4,{rz:(R()-0.5)*0.4,uv:[1,1]});}
          if(q%5===2)lamps.push([Math.cos(a)*(w-d+3),y+5,Math.sin(a)*(w-d+3),0,1.6,2,1.6]);}}}
    many(g,LAMP,M.amber,lamps);flush(B,g);}

  {const g=part('The Halfway House','Two kilometres up, two kilometres to go. A way station for the conduit crews, hung off the rock on brackets: bunks, a stove, a winch, and a visitors\' book that goes back three hundred years. It is the highest place anyone lives.'),B=new Map(),a=RA+0.22,y=1700,w=wallR(a,y),r=w-70;
    at(B,M.metal,r,a,y,170,5,230);for(let q=-2;q<=2;q++)pipe(B,M.rust,polar(r-78,a+q*48/r,y-2),polar(wallR(a+q*48/r,y-130)+6,a+q*48/r,y-130),4,CYL8);
    for(const [dr,dz,h,d,wd] of [[20,-50,44,70,70],[26,28,30,60,60],[10,82,20,50,36]]){at(B,M.home,r+dr,a+dz/r,y+3+h/2,d,h,wd,{uv:[1,Math.max(1,Math.round(h/46))]});at(B,M.rust,r+dr,a+dz/r,y+h+6,d+8,3,wd+8,{rz:0.12});}
    at(B,M.dark,r+26,a+20/r,y+48,5,30,5);for(let q=-8;q<=8;q++)at(B,M.steel,r-83,a+q*14/r,y+6,0.8,10,0.8);at(B,M.steel,r-83,a,y+11,0.8,0.8,228);for(const q of [-1,1])at(B,M.lamp,r-80,a+q*110/r,y+15,4,5,4);
    flush(B,g);walk(9,r-60,y+3.4,{w:24,a,da:0.12});}

  {const g=part('The Glass Vein','The crews broke into it driving the fourth conduit: a hollow the size of a house, grown over with violet crystal. They bent the pipe to go round it.'),B=new Map(),a=RA-0.42,y=2200,w=wallR(a,y);
    for(let k=0;k<150;k++){const u=R()*TAU,q=Math.sqrt(R()),yy=y+Math.sin(u)*q*95,aa=a+Math.cos(u)*q*80/RC,L=(16+R()*46)*(1.15-q*0.7);const p=polar(wallR(aa,yy)+6,aa,yy),d=V(-Math.cos(aa)+(R()-0.5)*1.1,(R()-0.5)*1.2,-Math.sin(aa)+(R()-0.5)*1.1).normalize();
      pipe(B,X.crystal,p,p.clone().addScaledVector(d,L),2+R()*4.5,HEX);}
    flush(B,g);const L=new THREE.PointLight(0xa070ff,1.1,420,1);L.position.copy(polar(w-130,a,y));g.add(L);}

  // ======== the surface ========
  const gy=(x,z)=>S+ground(x,z);
  {const g=part('The reapers','Tracked machines, each the size of a street, that work the ruins for metal and take it to the spires. They do not look up or down. Surface parties move when a reaper passes, because nothing can be heard over it.'),cr=[];
    for(let k=0;k<6;k++){const c=new THREE.Group(),B=new Map();for(const s of [-1,1]){put(B,BOX,M.dark,0,12,s*34,{sx:130,sy:24,sz:20});for(const e of [-1,1])put(B,CYL,M.dark,e*65,12,s*34,{rx:Math.PI/2,sx:12,sy:20,sz:12});for(let q=-6;q<=6;q++)put(B,BOX,M.metal,q*10,25,s*34,{sx:3,sy:2,sz:22});}
      put(B,BOX,M.metal,-6,40,0,{sx:120,sy:34,sz:64});put(B,BOX,M.dark,-28,68,0,{sx:60,sy:26,sz:50});put(B,CYL,M.rust,74,24,0,{rx:Math.PI/2,sx:22,sy:92,sz:22});
      for(let q=0;q<12;q++)for(let j=0;j<6;j++){const u=q/12*TAU+j*0.2;put(B,BOX,M.steel,74+Math.cos(u)*24,24+Math.sin(u)*24,(j-2.5)*15,{rz:u,sx:9,sy:4,sz:5});}
      for(const s of [-1,1]){put(B,BOX,M.metal,50,42,s*38,{rz:-0.5,sx:60,sy:7,sz:6});put(B,CYL8,M.rust,-52,92,s*16,{sx:6,sy:44,sz:6});put(B,BOX,M.amber,55,56,s*18,{sx:3,sy:5,sz:14});}
      put(B,BOX,M.amber,2.5,68,0,{sx:2,sy:6,sz:40});put(B,BOX,M.red,-58,62,0,{sx:3,sy:3,sz:50});flush(B,c);c.traverse(o=>{o.userData.noWire=true;});g.add(c);
      const beam=new THREE.Mesh(new THREE.PlaneGeometry(230,150).rotateX(-Math.PI/2),basic(0xffa040,{map:softT,transparent:true,opacity:0.35,blending:THREE.AdditiveBlending,depthWrite:false}));beam.position.set(190,5,0);beam.userData.noWire=true;c.add(beam);
      cr.push({c,r:2050+k%3*260+(k>2?1100:0),a:k*1.07,w:(k%2?-1:1)*5});}
    ticks.push(dt=>{for(const q of cr){q.a+=q.w*dt/q.r;const x=Math.cos(q.a)*q.r,z=Math.sin(q.a)*q.r;q.c.position.set(x,gy(x,z),z);q.c.rotation.y=-q.a+(q.w>0?-Math.PI/2:Math.PI/2);}});}

  {const g=part('The Lookout','The city\'s one window. A hatch under a broken wall, ash-cloth over it, three people and a glass. They write down the weather: it has been the same for a very long time, and they still write it down.'),B=new Map(),a=SITES.lookout,r=2150,c=polar(r,a,0),y=gy(c.x,c.z);
    const P=(dx,dz)=>V(c.x+dx,0,c.z+dz);
    for(const [dx,dz,w,h,d,ry,rz] of [[-30,0,8,46,90,0.2,0.05],[10,52,90,30,8,0.1,-0.06],[40,-40,50,16,10,0.7,0.3],[-14,-44,40,24,9,0.4,0]]){const p=P(dx,dz);put(B,BOX,M.ruin,p.x,y+h/2-3,p.z,{ry,rz,sx:w,sy:h,sz:d,uv:[3,2]});}
    put(B,BOX,M.ash,c.x,y+14,c.z,{ry:0.3,rz:0.22,sx:52,sy:0.8,sz:46});for(const [dx,dz] of [[-20,-18],[22,-16],[-18,20],[22,18]]){const p=P(dx,dz);put(B,POST,M.dark,p.x,y+7,p.z,{sx:0.5,sy:15,sz:0.5});}
    put(B,CYL,M.metal,c.x,y+1.5,c.z,{sx:8,sy:3,sz:8});put(B,CYL,M.lamp,c.x,y+3.1,c.z,{sx:6,sy:0.4,sz:6});put(B,CYL8,M.copper,c.x+12,y+6,c.z+6,{rz:1.2,ry:0.5,sx:0.9,sy:8,sz:0.9});
    for(const [dx,dz] of [[10,-4],[14,9],[-8,9]])put(B,CYL8,X.white,c.x+dx,y+0.9,c.z+dz,{sx:0.5,sy:1.8,sz:0.5});
    {const L=new THREE.PointLight(0xffb060,1.3,330,1);L.position.set(c.x-14,y+26,c.z+6);g.add(L);}
    // the wrecked runner that found the hatch
    for(let q=0;q<9;q++){const p=P(120+q*15,-70-q*5);put(B,new THREE.TorusGeometry(26,1.6,5,20,Math.PI*(0.7+R()*0.5)),M.rust,p.x,y-2,p.z,{ry:Math.PI/2+0.3,rz:(R()-0.5)*0.4});}
    flush(B,g);}

  {const g=part('The old road','An elevated road into what was the middle of the old city. It stops in the air.'),B=new Map(),a=SITES.road;
    for(let k=0;k<46;k++){const r=2650+k*120,c=polar(r,a+0.05*Math.sin(k*0.16),0),y=gy(c.x,c.z),gone=(k>12&&k<16)||(k>29&&k<32)||k===0;
      at(B,M.ruin,r,a+0.05*Math.sin(k*0.16),y+38,14,78,26,{uv:[1,2]});at(B,M.ruin,r,a+0.05*Math.sin(k*0.16),y+76,16,10,74,{uv:[1,1]});
      if(!gone){at(B,M.ash,r+60,a+0.05*Math.sin(k*0.16+0.08),y+84,122,6,72);for(const s of [-1,1])at(B,M.dark,r+60,a+0.05*Math.sin(k*0.16+0.08)+s*35/r,y+89,122,5,1.5);}
      else if(k)at(B,M.ash,r+50,a+0.05*Math.sin(k*0.16),y+32,112,6,70,{rz:0.75});}
    flush(B,g);}

  // ======== sparks, and everyone ========
  {const n=kit.sparks.length,p=new Float32Array(n*3),c=new Float32Array(n*3);kit.sparks.forEach((v,i)=>p.set([v.x,v.y,v.z],i*3));const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(p,3));geo.setAttribute('color',new THREE.BufferAttribute(c,3));
    const m=new THREE.Points(geo,new THREE.PointsMaterial({size:26,map:softT,vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));m.frustumCulled=false;m.userData.noWire=true;root.add(m);
    ticks.push((dt,t)=>{for(let i=0;i<n;i++){const on=Math.sin(t*0.7+i*2.4)>0.1,f=on?(0.4+0.6*Math.abs(Math.sin(t*37+i*9)*Math.sin(t*23+i))):0;c[i*3]=0.75*f;c[i*3+1]=0.88*f;c[i*3+2]=f;}geo.attributes.color.needsUpdate=true;});}
  {const n=people.length,m=many(root,new THREE.CylinderGeometry(0.22,0.42,1,6,1),X.skin,people.map(q=>[Math.cos(q.a)*q.r,q.y,Math.sin(q.a)*q.r,0,1,1.8,1])),c=new THREE.Color(),E=m.instanceMatrix.array;m.raycast=()=>{};
    for(let i=0;i<n;i++)m.setColorAt(i,c.setHSL(0.04+R()*0.1+(R()<0.2?0.45:0),0.15+R()*0.3,0.3+R()*0.35));
    ticks.push(dt=>{for(let i=0;i<n;i++){const q=people[i];q.a+=q.w*dt;if(q.da&&Math.abs(q.a-q.a0)>q.da/2)q.w=q.a>q.a0?-Math.abs(q.w):Math.abs(q.w);E[i*16+12]=Math.cos(q.a)*q.r;E[i*16+14]=Math.sin(q.a)*q.r;}m.instanceMatrix.needsUpdate=true;});}

  return (dt,t)=>{for(const f of ticks)f(dt,t);for(const f of more)f(dt,t);};
}
