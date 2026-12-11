// ---------- the yard: the foundry's open factory floor ----------
// Three decks side by side, 3.7 km by 1.3, with no roof and no walls because there is no weather, hung under the panels on
// the Sun's side and tipped toward it so that the light rakes across the floor. Everything that leaves the foundry is made
// here, and can be followed from one end to the other:
//   in    melt from the furnaces runs down to the melt shop (the west deck), is cast, and goes through four rolling mills,
//         one at the head of each line, cooling as it goes; a press stamps each billet into a frame
//         converters, emitters, engines and folded film come down from the shops on the spine on four inclined belts, cross
//         over the lines, and drop to the feeders that run behind the arms
//   make  thirteen stops a line; the line stands while the arms work, then moves on one place
//   out   a finished pack waits at the line's end to be tested, rides the outfeed to its own platform, is filled with
//         oxygen, thrown clear, opens, and lights its ion engine
//   back  offcuts and failed parts go west again on the scrap line, to be melted
// One pack leaves a line every three seconds and one is launched every three seconds: they are the same packs (see trip()).
// In the deck's own frame: x along the lines, y up off the floor, z toward the platforms; a unit is ten metres.
import {mkRng} from '../core/rng.js';

export function yard(Y){
  const {THREE,kit,frame,pick,lab,card,hex,seed,NF}=Y;
  const rnd=mkRng(seed+5150),ticks=[],TAU=Math.PI*2,W=240,D=130,EX=64,TILT=0.5;
  const STEEL=0x8a8c90,DARK=0x2c2c2e,GOLD=0xc8a040,WHITE=0xc8c8c4,PAINT=0xc8902c,ORANGE=0xd86a1c,PIPE=0xa8acb0,BELT=0x34363a;
  const deck=new THREE.Group();deck.position.set(-5,-92,88);deck.rotation.x=TILT;deck.updateMatrix();frame.add(deck);
  const P=(x,y,z)=>new THREE.Vector3(x,y,z).applyMatrix4(deck.matrix),pa=(x,y,z)=>P(x,y,z).toArray();
  const into=(o,k,parent=deck)=>{o.userData.info=card(k);o.userData.k=k;parent.add(o);pick.push(o);return o;};
  const bake=(B,k,mat,parent)=>into(kit.mesh(B.geo(),mat),k,parent),litM=new THREE.MeshBasicMaterial({vertexColors:true});
  const fleet=(geo,n,k,mat,parent)=>{const m=new THREE.InstancedMesh(geo,mat||kit.vmat(),n);m.instanceMatrix.setUsage(THREE.DynamicDrawUsage);m.frustumCulled=false;return into(m,k,parent);};
  const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),s=new THREE.Vector3(1,1,1);
  const set=(m,i,x,y,z,ry=0,rz=0,k=1)=>{e.set(0,ry,rz,'YZX');q.setFromEuler(e);m4.compose(v.set(x,y,z),q,s.setScalar(k));m.setMatrixAt(i,m4);};
  const ease=x=>x<=0?0:x>=1?1:x*x*(3-2*x),mod=(a,b)=>((a%b)+b)%b;
  const LINES=[-46,-20,6,32],PITCH=15,NS=13,X0=-88,stop=i=>X0+i*PITCH;     // the lines' z, and the stops along them
  const PADS=[-96,-48,0,48,96].map(x=>[x,88]),NL=PADS.length;
  const BEAT=12,TAKT=BEAT/LINES.length;         // seconds a place, and seconds between packs: the lines finish in turn
  const beat=(t,l)=>{const u=t/BEAT+l*0.25,n=Math.floor(u);return [n,u-n];};
  const OUTX=112,OUTZ=58,VB=12;                 // the outfeed: down x=112, along z=58, then out to a platform

  // ---- what a collector is made of, in the order it is fitted: at which stop, and the shape ----
  const hexa=(r,h)=>new THREE.CylinderGeometry(r,r,h,6);
  const FIT_AT=[-1,2,5,8,10],PART=[
    B=>{for(let i=0;i<6;i++){const a=i/6*TAU;B.beam([0,0,0],[Math.cos(a)*2.9,0,Math.sin(a)*2.9],0.35,STEEL);}B.torus(2.9,0.22,0,0,0,STEEL,{rx:Math.PI/2,ts:6,rs:4});},
    B=>B.geom(hexa(1.5,1.2),0,0.7,0,GOLD).box(1.2,0.6,1.2,0,1.5,0,0x7a4a2c),
    B=>{B.geom(hexa(2.4,0.3),0,1.75,0,0x3a3a44);for(let i=-2;i<=2;i++)for(let j=-2;j<=2;j++)if(i*i+j*j<6)B.box(0.35,0.4,0.35,i*0.8,2.05,j*0.8,WHITE);},
    B=>{for(let i=0;i<3;i++){const a=i/3*TAU+0.5;B.sphere(0.7,Math.cos(a)*2.3,0.9,Math.sin(a)*2.3,WHITE,{seg:8}).cyl(0.2,0.4,0.8,7,Math.cos(a+0.5)*2.4,0,Math.sin(a+0.5)*2.4,DARK);}},
    B=>B.geom(hexa(3,1.5),0,2.9,0,0x2a3868).geom(hexa(3.06,0.25),0,2.4,0,0xb8bcc4).geom(hexa(3.06,0.25),0,3.4,0,0xb8bcc4)];
  const geoOf=(...fs)=>{const B=kit.builder();for(const f of fs)f(B);return B.geo();},packGeo=geoOf(...PART);

  // ---- belts: a ribbon whose ribs run, and things riding on it ----
  const beltTex=(()=>{const c=document.createElement('canvas');c.width=64;c.height=32;const g=c.getContext('2d');g.fillStyle='#3a3c40';g.fillRect(0,0,64,32);g.strokeStyle='#5c5e62';g.lineWidth=5;for(const x of [4,36]){g.beginPath();g.moveTo(x,0);g.lineTo(x+12,16);g.lineTo(x,32);g.stroke();}const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=8;return t;})();
  // (a material for each speed, so that the ribs keep pace with what rides on them)
  const beltMat={};const beltM=sp=>{if(!beltMat[sp]){const x=beltTex.clone();x.needsUpdate=true;beltMat[sp]=new THREE.MeshLambertMaterial({map:x,side:THREE.DoubleSide});ticks.push(t=>{x.offset.x=-(t*sp/4)%1;});}return beltMat[sp];};
  function belts(list,k,sp,parent){const Pp=[],U=[],I=[],B=kit.builder();for(const {pts,w,legs} of list)for(let i=1;i<pts.length;i++){const a=new THREE.Vector3(...pts[i-1]),b=new THREE.Vector3(...pts[i]),d=b.clone().sub(a),L=d.length();if(L<0.01)continue;d.divideScalar(L);
        const up=Math.abs(d.y)>0.95?new THREE.Vector3(1,0,0):new THREE.Vector3(0,1,0),n=new THREE.Vector3().crossVectors(d,up).normalize().multiplyScalar(w/2),o=Pp.length/3;for(const [p,u] of [[a,0],[b,L/4]])for(const sd of [-1,1]){Pp.push(p.x+n.x*sd,p.y+n.y*sd,p.z+n.z*sd);U.push(u,sd<0?0:1);}I.push(o,o+1,o+2,o+1,o+3,o+2);
        for(const sd of [-1,1])B.beam([a.x+n.x*sd,a.y+n.y*sd,a.z+n.z*sd],[b.x+n.x*sd,b.y+n.y*sd,b.z+n.z*sd],0.45,legs===0?STEEL:PAINT);
        if(legs)for(let f=3;f<L;f+=8)for(const sd of [-1,1]){const x=a.x+d.x*f+n.x*sd,z=a.z+d.z*f+n.z*sd,y=a.y+d.y*f;B.box(0.4,y,0.4,x,y/2,z,STEEL);}
        else for(let f=0;f+6<=L;f+=6){const g=j=>[a.x+d.x*j,a.y+d.y*j-1.6,a.z+d.z*j];B.beam(g(f),g(f+6),0.3,STEEL);for(const sd of [-1,1])B.beam([a.x+d.x*f+n.x*sd,a.y+d.y*f,a.z+d.z*f+n.z*sd],g(f+3),0.22,STEEL);}}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(Pp,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(U,2));g.setIndex(I);g.computeVertexNormals();into(new THREE.Mesh(g,beltM(sp)),k,parent);bake(B,k,null,parent);}
  // things on paths, evenly spaced and moving: one instanced mesh for each kind of thing
  function ride(geo,paths,gap,speed,k,parent,mat,scale=1){const R=[];for(const pts of paths){const V=pts.map(p=>new THREE.Vector3(...p)),len=[0];for(let i=1;i<V.length;i++)len.push(len[i-1]+V[i].distanceTo(V[i-1]));const L=len[len.length-1],n=Math.max(1,Math.floor(L/gap)),j=rnd()*gap;for(let i=0;i<n;i++)R.push({V,len,L,s:i*L/n+j});}
    const m=fleet(geo,R.length,k,mat,parent);ticks.push(t=>{R.forEach((r,i)=>{const d=(r.s+t*speed)%r.L;let a=1;while(a<r.len.length-1&&r.len[a]<d)a++;const A=r.V[a-1],C=r.V[a],f=(d-r.len[a-1])/(r.len[a]-r.len[a-1]);set(m,i,A.x+(C.x-A.x)*f,A.y+(C.y-A.y)*f,A.z+(C.z-A.z)*f,Math.hypot(C.x-A.x,C.z-A.z)>0.1?-Math.atan2(C.z-A.z,C.x-A.x):0,0,scale*Math.min(1,d*0.8+0.05,(r.L-d)*0.8+0.05));});m.instanceMatrix.needsUpdate=true;});return m;}

  // ---- the floor: steel plate, lanes painted on it, the girders under it, the rail round it ----
  const plates=(g,w,h,u)=>{g.fillStyle='#55585c';g.fillRect(0,0,w,h);for(let y=0;y<h;y+=u)for(let x=0;x<w;x+=u){const l=88+rnd()*24;g.fillStyle='rgb('+(l|0)+','+(l+2|0)+','+(l+5|0)+')';g.fillRect(x+0.7,y+0.7,u-1.4,u-1.4);}
    for(let i=0;i<w/4;i++){g.fillStyle='rgba(20,18,16,'+(0.04+rnd()*0.12)+')';g.beginPath();g.ellipse(rnd()*w,rnd()*h,4+rnd()*26,2+rnd()*9,rnd()*3,0,7);g.fill();}};
  const floorM=cv=>{const t=new THREE.CanvasTexture(cv);t.anisotropy=8;return new THREE.MeshPhongMaterial({map:t,specular:0x22242a,shininess:24});};
  {const cv=document.createElement('canvas');cv.width=2048;cv.height=1110;const g=cv.getContext('2d'),sx=2048/W,X=x=>(x+W/2)*sx,Z=z=>(z+D/2)*sx;plates(g,2048,1110,5*sx);
    g.lineWidth=3;for(const z of LINES){g.fillStyle='rgba(44,46,50,0.6)';g.fillRect(X(-120),Z(z-8.8),226*sx,17.6*sx);g.strokeStyle='#d8a020';g.strokeRect(X(-120),Z(z-8.8),226*sx,17.6*sx);}
    // green for walking, between the feeders; white for the carts
    for(const z of [-33,-7,19]){g.fillStyle='rgba(60,120,80,0.6)';g.fillRect(X(-96),Z(z-1.1),200*sx,2.2*sx);}g.strokeStyle='#d8d4c8';g.setLineDash([18,14]);g.beginPath();g.moveTo(X(-120),Z(52.2));g.lineTo(X(105),Z(52.2));g.stroke();g.setLineDash([]);
    g.fillStyle='#d8d4c8';g.font='bold 30px sans-serif';PADS.forEach(([x],i)=>g.fillText('PAD '+(i+1),X(x)+44,Z(64)));
    for(let i=0;i<W/3;i++){g.fillStyle=i%2?'#d8a020':'#1c1c1c';g.fillRect(i*3*sx,1110-7,3*sx,7);g.fillRect(i*3*sx,0,3*sx,7);}
    const f=new THREE.Mesh(new THREE.PlaneGeometry(W,D).rotateX(-Math.PI/2),floorM(cv));f.position.y=0.02;into(f,'yard');
    const c2=document.createElement('canvas');c2.width=546;c2.height=1110;plates(c2.getContext('2d'),546,1110,5*sx);const em=floorM(c2);for(const sd of [-1,1]){const f2=new THREE.Mesh(new THREE.PlaneGeometry(EX,D).rotateX(-Math.PI/2),em);f2.position.set(sd*(W/2+EX/2),0.02,0);into(f2,sd<0?'melt':'shops');}
    const B=kit.builder(),E=W/2+EX;B.box(2*E,1.2,D,0,-0.65,0,0x4a4c50);for(let x=-180;x<=180;x+=20){B.beam([x,-1,-65],[x,-1,65],1.4,STEEL).beam([x,-9,-58],[x,-9,58],0.9,STEEL);for(let z=-60;z<60;z+=15)B.beam([x,z/15%2?-1:-9,z],[x,z/15%2?-9:-1,z+15],0.5,STEEL);}for(const z of [-58,-20,20,58])B.beam([-E,-9,z],[E,-9,z],0.9,STEEL);
    const gap=x=>PADS.some(p=>Math.abs(p[0]-x)<4.6);for(let x=-E;x<=E;x+=4){B.box(0.14,1.2,0.14,x,0.6,-65,PAINT);if(!gap(x))B.box(0.14,1.2,0.14,x,0.6,65,PAINT);}for(const y of [0.65,1.2]){B.box(2*E,0.12,0.12,0,y,-65,PAINT);let x0=-E;for(const [px] of [...PADS,[E+4.6]]){B.box(px-4.6-x0,0.12,0.12,(px-4.6+x0)/2,y,65,PAINT);x0=px+4.6;}for(const x of [-E,E])B.box(0.12,0.12,D,x,y,0,PAINT);}
    bake(B,'yard');}
  // what holds it: six legs up to the spine
  {const B=kit.builder();for(const x of [-140,-85,-25,35,95,150]){const a=pa(x,-1,-62);B.beam(a,[x-5,-5,4],1.6,STEEL).beam(pa(x,-9,-20),[x-5,-5,4],1,STEEL).beam(pa(x-14,-1,-62),[x-5,-5,4],0.6,STEEL).beam(pa(x+14,-1,-62),[x-5,-5,4],0.6,STEEL);}bake(B,'yard',null,frame);}

  // ---- in: the melt shop. Melt down a covered runner, along a channel, into four tilting vessels, cast and rolled ----
  const heat=new THREE.Color(),hotC=f=>f<0.35?heat.setRGB(4.5-f*5,2.7-f*5.2,0.9-f*2.4):heat.setRGB(2.75-(f-0.35)*3.3,0.88-(f-0.35)*1.15,0.08);   // 0 just cast, 1 nearly cold
  const vessels=[],pourG=[],rams=[],MX=-176;
  {const B=kit.builder(),H=kit.builder(),F=kit.builder();const a=[-77,-14,8],b=pa(-181,15,-54);F.beam(a,b,3.2,0x5a5250);for(let i=1;i<12;i++){const f=i/12,c=[0,1,2].map(j=>a[j]+(b[j]-a[j])*f);F.torus(2.6,0.35,c[0],c[1],c[2],STEEL,{ry:Math.PI/2,ts:14,rs:4});}bake(F,'melt',null,frame);
    const n=16,hot=[],A=new THREE.Vector3(...a),C=new THREE.Vector3(...b);for(let i=0;i<n;i++){const g=kit.glow(0xff8a30,5,0.9);frame.add(g);hot.push(g);}ticks.push(t=>hot.forEach((g,i)=>{const f=(t*0.04+i/n)%1;g.position.copy(A).lerp(C,f);g.position.z+=2;g.material.opacity=0.9-0.3*f;}));
    // the holding furnace and the channel past the vessels
    B.box(9,14,11,-181,7,-55,0x5a5250).cyl(4,4.6,3,18,-181,15.4,-55,0x4a4442).box(2.6,1.4,92,-184.4,13,-5,0x4a4442);H.cyl(3.4,3.4,0.3,18,-181,17,-55,0xffc070).box(1.5,0.3,91,-184.4,13.8,-5,0xff9a40);for(let z=-48;z<42;z+=9)B.box(0.8,12.4,0.8,-184.4,6.2,z,STEEL);
    for(const z of LINES){B.box(1.4,11,1.4,MX,5.5,z-5.6,STEEL).box(1.4,11,1.4,MX,5.5,z+5.6,STEEL).box(5,0.8,1.6,-181.6,13,z,0x4a4442);H.box(4.6,0.2,0.8,-181.6,13.6,z,0xffa040);
      const V=kit.builder();V.cyl(4,4,5,18,0,0.6,0,0x6a5a50).cyl(2.4,4,3,18,0,4.6,0,0x5a4c44).sphere(4,0,-1.9,0,0x5a4c44,{seg:16}).torus(4.2,0.45,0,0.6,0,STEEL,{rx:Math.PI/2,ts:22,rs:5}).box(1.2,1.2,11,0,0.6,0,DARK);const g=new THREE.Group();g.position.set(MX,11,z);deck.add(g);const m=kit.mesh(V.geo());m.userData.info=card('melt');m.userData.k='melt';g.add(m);pick.push(m);const L=kit.builder();L.cyl(2.2,2.2,0.2,16,0,6.1,0,0xffd080);const lm=new THREE.Mesh(L.geo(),litM);lm.userData.k='press';g.add(lm);vessels.push(g);
      // the mould and its platform, then the mill: five stands with their drives, a hood that carries the heat away, the shear
      B.box(5,7,7,-167,3.5,z,0x6a6c70).box(3,1.4,3.4,-167,7.7,z,DARK).box(8,0.3,11,-168,6.9,z,STEEL);H.box(1.6,0.2,2,-167,8.45,z,0xffd080);
      B.box(66,0.8,4.2,-131,1.3,z,DARK);for(let x=-163;x<-100;x+=2)B.cyl(0.35,0.35,4.4,7,x,1.75,z,PIPE,{rx:Math.PI/2});
      for(let i=0;i<5;i++){const x=-156+i*8.5;for(const d of [-3.4,3.4])B.box(3,8.4,1.6,x,4.2,z+d,i%2?0x4a6a5a:0x3f5c50);B.box(3.2,1.4,8.6,x,8.9,z,0x3f5c50).cyl(0.5,0.5,2.4,8,x,10.4,z-2,PIPE).cyl(0.5,0.5,2.4,8,x,10.4,z+2,PIPE);for(const y of [1.1,3.5])B.cyl(0.95,0.95,5.2,14,x,y,z,0xb8bcc0,{rx:Math.PI/2});for(const y of [5.3])B.cyl(1.1,1.1,5.2,14,x,y,z,STEEL,{rx:Math.PI/2});
        B.box(2.6,2.4,3.4,x,1.4,z+8,0x3a5a78).cyl(0.3,0.3,3,7,x,2.6,z+5.6,PIPE,{rx:Math.PI/2}).cyl(0.9,0.9,0.5,12,x,1.8,z+9.9,DARK,{rx:Math.PI/2});}
      for(let i=0;i<4;i++)B.box(0.2,3,6,-117+i*2.2,5.6,z,0x5a3028);B.box(9,0.4,0.6,-113.6,7.2,z-2.8,STEEL).box(9,0.4,0.6,-113.6,7.2,z+2.8,STEEL).box(1,8,9,-107.5,4,z,ORANGE);}
    // the presses, one at the head of each line
    for(const z of LINES){for(const dx of [-3.6,3.6])for(const dz of [-5,5])B.box(1.2,13,1.2,-97+dx,6.5,z+dz,ORANGE);B.box(10,3,12.4,-97,13.6,z,ORANGE).box(8.4,1.6,9,-97,0.8,z,DARK).cyl(1.2,1.2,4,12,-97,16.6,z,PIPE).cyl(0.8,0.8,3,10,-99.6,16,z+3,PIPE).cyl(0.8,0.8,3,10,-99.6,16,z-3,PIPE);
      const R=kit.builder();R.box(6.6,2,8,0,0,0,STEEL).cyl(1,1,5,10,0,3.2,0,PIPE);const m=bake(R,'press');m.position.set(-97,8,z);rams.push(m);}
    // round them: ingots stacked to cool, spare rolls in their racks, the transformers, the bunker the scrap line ends at
    for(let i=0;i<5;i++)for(let j=0;j<3;j++)for(let k=0;k<4;k++)if(rnd()<0.85)B.box(4.4,0.9,1.5,-176+i*5.4,0.5+j,43+k*1.8,[0x9a9488,0x8a8c90,0x7a7064][(i+j)%3]);for(let i=0;i<6;i++)for(let j=0;j<2;j++)B.cyl(0.95,0.95,5.2,12,-146+i*2.4,1+j*2,46,0xb0b4b8,{rx:Math.PI/2});
    for(let i=0;i<5;i++){const x=-140+i*6.4;B.box(4.6,4.6,3.6,x,2.3,59,0x5a6a60);for(let j=0;j<3;j++){B.cyl(0.25,0.4,2,7,x-1.4+j*1.4,5.6,59,0x9a5a3a);H.box(0.2,0.2,0.2,x-1.4+j*1.4,6.8,59,0x9fd0ff);}for(let j=0;j<6;j++)B.box(0.2,3.6,1.2,x-2+j*0.8,2.2,56.7,DARK);}
    B.box(12,5,8,-130,2.5,-59,0x4a4c50).box(10.6,0.4,6.6,-130,5.1,-59,0x2a2826);for(let i=0;i<40;i++)B.box(0.5+rnd()*1.6,0.3+rnd()*0.6,0.5+rnd(),-134.5+rnd()*9,5.4+rnd()*0.9,-61.4+rnd()*5,[0x8a8c90,0x9a9488,0x7a4a2c][i%3],{rx:rnd()*3,ry:rnd()*3});
    bake(B,'melt');into(new THREE.Mesh(H.geo(),litM),'press');
    // the billets: one to each press a beat, longer, thinner and cooler at every stand
    const NB=8,bi=new THREE.InstancedMesh(new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({color:0xffffff}),NB*4);bi.instanceMatrix.setUsage(THREE.DynamicDrawUsage);bi.frustumCulled=false;for(let i=0;i<NB*4;i++)bi.setColorAt(i,heat.setRGB(1,1,1));into(bi,'press');
    for(const z of LINES){const g=kit.glow(0xffa040,16,0.6);g.position.set(-170.5,12,z);deck.add(g);pourG.push(g);const g2=kit.glow(0xff7a28,22,0.3);g2.position.set(-158,4,z);deck.add(g2);}
    ticks.push(t=>LINES.forEach((z,l)=>{const [,u]=beat(t,l);const tip=ease((u-0.1)/0.15)*(1-ease((u-0.55)/0.2));vessels[l].rotation.z=-1.15*tip;pourG[l].material.opacity=0.15+0.75*(tip>0.9?1:0)*(0.85+0.15*Math.sin(t*23));
      for(let j=0;j<NB;j++){const x=-97+9.2*(u-0.3-j),f=Math.min(1,Math.max(0,(x+166)/66)),on=x<-97&&x>-166,len=3.4+5*f,h=1.5-0.95*f;s.set(on?len:0.001,h,on?2.2+0.7*f:0.001);q.identity();m4.compose(v.set(x,2.1+h/2,z),q,s);bi.setMatrixAt(l*NB+j,m4);bi.setColorAt(l*NB+j,hotC(f));}
      rams[l].position.y=8-4.6*Math.max(0,Math.sin(Math.min(1,Math.max(0,(u-0.3)/0.16))*Math.PI));if(l===3){bi.instanceMatrix.needsUpdate=true;bi.instanceColor.needsUpdate=true;}}));}

  // ---- in: the parts. Four shops on the spine, each with its belt down, over the lines, and to the feeders at its stop ----
  const CROSS=[null,-65.5,-20.5,24.5,54.5],CY=12.4,FY=1.6;
  {const SRC=[null,[[0,-16,0],[-50,-16,0]],[[38,-20,-24]],[[22,-34,10]],[[86,-5,28]]],down=[],cross=[],drops=[],feeds=[[]];
    const B=kit.builder();for(let ty=1;ty<5;ty++){const x=CROSS[ty];down.push({pts:[...SRC[ty],pa(x,CY,-64)],w:4.4,legs:0});cross.push({pts:[[x,CY,-64],[x,CY,44]],w:4.4,legs:0});feeds.push([]);
      for(const z of LINES)for(const sg of [-1,1]){const fz=z+sg*10.5,x1=ty<4?CROSS[ty+1]-3:96;feeds[ty].push([[x,CY+0.6,fz],[x,FY+0.5,fz],[x1,FY+0.5,fz]]);drops.push({pts:[[x-1.4,FY,fz],[x1,FY,fz]],w:2.4,legs:1});
        // the lift that brings them down off the crossing, and what holds the crossing up
        for(const dx of [-1.9,1.9])B.box(0.3,CY,0.3,x+dx,CY/2,fz-sg*1.1,ORANGE).box(0.3,CY,0.3,x+dx,CY/2,fz+sg*1.1,ORANGE);B.box(4.2,0.6,2.8,x,CY+3,fz,ORANGE).box(1.6,2.2,2.4,x1+0.6,1.9,fz,DARK);for(const dx of [-2.2,2.2])B.box(0.7,CY,0.7,x+dx,CY/2,z+sg*8.2,STEEL);}
      for(const dx of [-2.2,2.2])B.box(0.7,CY,0.7,x+dx,CY/2,-64,STEEL);}
    // the ribs' feeders, from the presses to the first stops
    for(const z of LINES)for(const sg of [-1,1]){const fz=z+sg*10.5;feeds[0].push([[-93,FY+0.5,fz],[-69,FY+0.5,fz]]);drops.push({pts:[[-94,FY,fz],[-69,FY,fz]],w:2.4,legs:1});B.box(2.6,3.4,3,-95,1.7,fz,ORANGE);}
    bake(B,'feed');belts(down,'feed',3,frame);belts(cross,'feed',3);belts(drops,'feed',1.25);
    PART.forEach((f,ty)=>{const g=geoOf(f);g.translate(0,[0,-0.4,-1.4,-0.3,-2.3][ty],0);ride(g,feeds[ty],ty===4?5.5:5,1.25,'feed',deck,null,ty===4?0.42:0.45);if(ty){ride(g,[[[CROSS[ty],CY+0.7,-64],[CROSS[ty],CY+0.7,44]]],6,3,'feed',deck,null,0.62);ride(g,[[...SRC[ty],pa(CROSS[ty],CY,-64)].map(p=>[p[0],p[1]+0.9,p[2]])],6.5,3,'feed',frame,null,0.62);}});
    // the engine shop, hung from the spine between the converter hall and the film line; the folder at the end of the film
    const S=kit.builder();S.box(24,13,13,25,-27,8,0x7a7c80).box(24.6,1,13.6,25,-20,8,ORANGE).beam([17,-20,6],[17,-4,3],0.8,STEEL).beam([33,-20,6],[33,-4,-3],0.8,STEEL);for(let i=0;i<5;i++)S.cyl(1,1.6,3,12,16+i*4.5,-27,15.8,DARK,{rx:-Math.PI/2}).cyl(0.9,0.9,0.3,12,16+i*4.5,-27,17.4,0x7ab0ff,{rx:Math.PI/2});for(let i=0;i<4;i++)S.sphere(1.8,15+i*6.6,-35.4,6,WHITE,{seg:12});
    S.box(8,26,9,88,0,22,0x7a7c80).box(8.6,1.2,9.6,88,13.4,22,ORANGE).box(6,4,6,86,-6,27,DARK);bake(S,'engines',null,frame);lab(card('engines').name,25,-44,8);}

  // ---- the lines themselves, and what is on them ----
  {const B=kit.builder(),H=kit.builder();for(const z of LINES){B.box(204,0.5,6.4,2,1.9,z,BELT).box(204,0.7,0.5,2,2,z-3.5,PAINT).box(204,0.7,0.5,2,2,z+3.5,PAINT);for(let x=-98;x<=102;x+=5){B.cyl(0.35,0.35,6.6,8,x,1.5,z,PIPE,{rx:Math.PI/2});if(x%10===2||x%10===-8)for(const d of [-3,3])B.box(0.5,1.8,0.5,x,0.9,z+d,STEEL);}
      // the test stand at the line's end: an arch the pack waits under while it is looked through
      B.box(5,2,6.6,106.4,1,z,DARK);for(const d of [-4.6,4.6])B.box(2.4,9,1,106.6,4.5,z+d,WHITE);B.box(2.4,1.2,10.2,106.6,9.4,z,WHITE);H.box(2.5,0.25,7.4,106.6,8.7,z,0x7fd8ff);}
    bake(B,'lines');into(new THREE.Mesh(H.geo(),litM),'test');
    const lamps=LINES.map(z=>{const g=kit.glow(0x60ff90,5,0);g.position.set(106.6,10.8,z);deck.add(g);const r=kit.glow(0x7fd8ff,12,0);r.position.set(106.6,6,z);deck.add(r);return [g,r];});ticks.push(t=>lamps.forEach(([g,r],l)=>{const [,u]=beat(t,l);g.material.opacity=u>0.8||u<0.08?0.95:0.05;r.material.opacity=u>0.32&&u<0.78?0.35+0.25*Math.sin(t*17):0;}));}
  const onLine=PART.map(f=>fleet(geoOf(f),LINES.length*(NS+1),'lines'));
  ticks.push(t=>{let i=0;LINES.forEach((z,l)=>{const [,u]=beat(t,l),f=ease(u/0.28);for(let k=0;k<=NS;k++,i++){const x=k?stop(k-1+f):-97+f*9;onLine.forEach((m,ty)=>set(m,i,x,2.5,z,0,0,k-1+(u>0.62?1:0)>FIT_AT[ty]?1:0));}});for(const m of onLine)m.instanceMatrix.needsUpdate=true;});

  // ---- the arms: one each side of every stop, two-link, each doing the one job it has ----
  // Half of them place: round to the feeder behind, down, close, round again, down on to the work. Half weld.
  const L1=4.6,L2=4.2,SH=2.6,ARMS=[];
  LINES.forEach((z,l)=>{for(let i=0;i<NS;i++)for(const sg of [-1,1])ARMS.push({x:stop(i)+(sg>0?1.2:-1.2),z:z+sg*6.6,sg,l,weld:(i+(sg>0?1:0))%2===0,ty:Math.max(0,FIT_AT.indexOf(i)),j:rnd()*9});});
  // and those in the shops on the east deck, at benches of their own
  for(let i=0;i<4;i++)for(let j=0;j<3;j++)for(const sg of [-1,1])ARMS.push({x:134+i*13,z:-50+j*17+sg*5,sg,l:(i+j)%4,weld:(i+j+(sg>0?1:0))%2===0,ty:1+(i+j)%4,j:rnd()*9,shop:true});
  {const n=ARMS.length;const geo=f=>{const B=kit.builder();f(B);return B.geo();};
    const base=fleet(geo(B=>B.cyl(1.5,1.8,1.3,12,0,0.65,0,DARK).cyl(1.1,1.2,1.5,12,0,1.9,0,ORANGE)),n,'arm'),lo=fleet(geo(B=>B.box(L1,1,0.5,L1/2,0,0.75,ORANGE).box(L1,1,0.5,L1/2,0,-0.75,ORANGE).cyl(0.95,0.95,2.3,12,0,0,0,DARK,{rx:Math.PI/2}).cyl(0.28,0.28,L1*0.8,7,L1*0.45,0.85,0,PIPE,{rz:Math.PI/2})),n,'arm'),
      hi=fleet(geo(B=>B.box(L2,0.75,0.75,L2/2,0,0,ORANGE).cyl(0.75,0.75,2.1,12,0,0,0,DARK,{rx:Math.PI/2}).box(1.5,1,1,-0.7,0.2,0,DARK).box(0.5,0.5,1.1,L2,0,0,DARK)),n,'arm'),
      hand=fleet(geo(B=>B.cyl(0.35,0.35,1,8,0,-0.5,0,STEEL).box(1.5,0.25,0.5,0,-1,0,DARK).box(0.2,0.9,0.5,0.65,-1.4,0,STEEL).box(0.2,0.9,0.5,-0.65,-1.4,0,STEEL)),n,'arm');
    // what each carries is the part its stop fits: ribs, a converter, an emitter, an engine, the folded film
    const load=PART.map((f,ty)=>{const c=ARMS.filter(a=>!a.weld&&a.ty===ty);c.forEach((a,i)=>a.li=i);const g=geo(f);g.scale(0.7,0.7,0.7);g.translate(0,ty===4?-3.8:-2.4,0);return fleet(g,Math.max(1,c.length),'arm');});
    ARMS.forEach((a,i)=>set(base,i,a.x,0,a.z));base.instanceMatrix.needsUpdate=true;
    // a cabinet beside each that welds; the arms that place draw from the feeders
    const B=kit.builder();for(const a of ARMS)if(a.weld)B.box(2,2.4,1.2,a.x+(a.shop?-3.4:4),1.2,a.z+a.sg*0.6,0x5a6070).box(1.4,0.5,0.1,a.x+(a.shop?-3.4:4),1.9,a.z-a.sg*0.05,0x9fc8e0);
    bake(B,'arm');
    const nw=ARMS.filter(a=>a.weld).length,sp=new Float32Array(nw*3),sc=new Float32Array(nw*3),sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.BufferAttribute(sp,3));sg.setAttribute('color',new THREE.BufferAttribute(sc,3));
    const pts=new THREE.Points(sg,new THREE.PointsMaterial({map:kit.soft,size:5,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));pts.frustumCulled=false;pts.userData.noWire=true;deck.add(pts);
    ticks.push(t=>{let w=0;ARMS.forEach((a,i)=>{const [,u]=beat(t,a.l);let yaw=0,R,H,carry=false,spark=0;                  // yaw 0 faces the line, 1 the bin
        if(a.weld){const k=ease((u-0.28)/0.12)*(1-ease((u-0.9)/0.1));R=3.6+(1.5+1.1*Math.sin(t*1.9+a.j))*k;H=3.6-1.1*k;yaw=0.16*Math.sin(t*1.3+a.j)*k;spark=k>0.95&&Math.sin(t*3.1+a.j)>-0.5?0.35+0.65*Math.abs(Math.sin(t*41+a.j*7)):0;}
        else{const out=ease((u-0.66)/0.14),back=ease((u-0.2)/0.2);yaw=u<0.5?1-back:out;const bin=u<0.5?1-ease((u-0.1)/0.1):ease((u-0.82)/0.12),down=ease((u-0.42)/0.12)*(1-ease((u-0.62)/0.06));R=4+1.9*down+0.2*bin;H=4.4-1.5*down-2.5*bin;carry=u<0.6||u>0.95;}
        const ry=(a.sg>0?1:-1)*Math.PI/2+yaw*Math.PI*(a.j>4.5?1:-1),d=Math.min(L1+L2-0.02,Math.hypot(R,H)),al=Math.atan2(H,R)+Math.acos(Math.max(-1,Math.min(1,(L1*L1+d*d-L2*L2)/(2*L1*d)))),ex=L1*Math.cos(al),ey=L1*Math.sin(al),be=Math.atan2(H-ey,R-ex),cx=Math.cos(ry),cz=-Math.sin(ry);
        set(lo,i,a.x,SH,a.z,ry,al);set(hi,i,a.x+cx*ex,SH+ey,a.z+cz*ex,ry,be);const hx=a.x+cx*R,hz=a.z+cz*R;set(hand,i,hx,SH+H,hz,ry);if(!a.weld)set(load[a.ty],a.li,hx,SH+H,hz,ry,0,carry?1:0);
        if(a.weld){sp[w*3]=hx;sp[w*3+1]=SH+H-1.9;sp[w*3+2]=hz;sc[w*3]=0.75*spark;sc[w*3+1]=0.88*spark;sc[w*3+2]=spark;w++;}});
      for(const m of [lo,hi,hand,...load])m.instanceMatrix.needsUpdate=true;sg.attributes.position.needsUpdate=true;sg.attributes.color.needsUpdate=true;});}

  // ---- cranes that straddle the whole floor, each carrying something somewhere ----
  {const B=kit.builder();for(const z of [-63.5,63.5]){B.box(236,0.5,0.8,0,26,z,STEEL);for(let x=-108;x<=108;x+=24)B.box(1.4,26,1.4,x,13,z,STEEL).beam([x,18,z],[x+7,25.6,z],0.5,STEEL).beam([x,18,z],[x-7,25.6,z],0.5,STEEL);}bake(B,'crane');
    for(let k=0;k<3;k++){const g=new THREE.Group(),C=kit.builder();for(const d of [-2,2]){C.box(0.8,1.6,128,d,18.6,0,PAINT);for(let z=-60;z<60;z+=8)C.beam([d,19.4,z],[d,21.6,z+4],0.3,PAINT).beam([d,21.6,z+4],[d,19.4,z+8],0.3,PAINT);C.box(0.4,0.4,120,d,21.7,0,PAINT);}for(const z of [-63.5,63.5])C.box(7,1.6,2,0,17.9,z,DARK);
      const m=kit.mesh(C.geo());m.userData.info=card('crane');g.add(m);pick.push(m);const T=kit.builder();T.box(5.6,1.6,4,0,20,0,DARK).box(2,2.2,2.4,3.8,17.8,0,0x223040);for(const a of [-1.4,1.4])T.box(0.14,7,0.14,a,16,0,PIPE);[()=>T.geom(hexa(3,4),0,11,0,0x2a3868),()=>T.box(9,2.6,3.4,0,11,0,0xa8842c),()=>T.cyl(2.2,2.2,8,16,0,11,0,0xc0c4cc,{rx:Math.PI/2})][k]();const tr=kit.mesh(T.geo());g.add(tr);g.position.y=9;deck.add(g);
      const l=kit.glow(0xffc040,5,0.8);l.position.set(0,22.6,0);g.add(l);ticks.push(t=>{g.position.x=-66+k*66+26*Math.sin(t*0.045+k*2);tr.position.z=46*Math.sin(t*0.07+k*1.7);l.material.opacity=(t*1.3+k*0.3)%1<0.4?0.9:0.1;});}}

  // ---- out: the outfeed, from the lines' ends to the platforms, and the scrap line going the other way ----
  belts([{pts:[[OUTX,2.2,-50],[OUTX,2.2,OUTZ+3]],w:6.4,legs:1},{pts:[[OUTX-3,2.2,OUTZ],[-99.5,2.2,OUTZ]],w:6.4,legs:1},...LINES.map(z=>({pts:[[104,2.2,z],[OUTX-3,2.2,z]],w:6.4,legs:1}))],'outfeed',VB);
  belts(PADS.map(([x,z])=>({pts:[[x,2.2,OUTZ+3],[x,2.2,z-5]],w:6.4,legs:1})),'outfeed',VB);
  belts([{pts:[[180,1.8,-60],[-125,1.8,-60]],w:3,legs:1}],'scrap',5);
  {const B=kit.builder();for(let i=0;i<7;i++)B.box(0.5+rnd()*1.3,0.25+rnd()*0.4,0.4+rnd()*0.9,(rnd()-0.5)*2,0.4+rnd()*0.5,(rnd()-0.5)*1.6,[0x8a8c90,0x9a9488,0x7a4a2c,0x2a3868][i%4],{rx:rnd()*3,ry:rnd()*3});ride(B.geo(),[[[180,1.9,-60],[-125,1.9,-60]]],5,5,'scrap');}

  // ---- the launch platforms ----
  {const B=kit.builder(),H=kit.builder();for(const [x,z] of PADS){B.cyl(13,13,1.4,40,x,-0.7,z,0x5a5c60).cyl(9.4,9.4,0.3,40,x,0.1,z,0x3a3c40).torus(13,0.45,x,0,z,PAINT,{rx:Math.PI/2,ts:48,rs:5}).cyl(4.2,4.8,2,24,x,1.1,z,STEEL);
      B.box(9,1,14,x,-0.5,70,0x5a5c60);for(const d of [-9,9])B.beam([x+d,-1.4,z],[x+d*0.6,-9,58],1,STEEL);B.beam([x,-1.4,z+10],[x,-9,58],1,STEEL);for(let i=0;i<36;i++){const a=i/36*TAU;if(Math.abs(a-TAU*0.75)<0.45)continue;B.box(0.16,1.3,0.16,x+Math.cos(a)*12.7,0.6,z+Math.sin(a)*12.7,PAINT);}
      // its tower: four legs, laced, three landings, an umbilical at each, and the oxygen riser
      const tx=x+10,tz=z-8;for(const a of [-1.6,1.6])for(const b of [-1.6,1.6])B.box(0.45,26,0.45,tx+a,13,tz+b,ORANGE);for(let y=0;y<26;y+=3.25)for(const b of [-1.6,1.6])B.beam([tx-1.6,y,tz+b],[tx+1.6,y+3.25,tz+b],0.22,ORANGE).beam([tx+b,y,tz-1.6],[tx+b,y+3.25,tz+1.6],0.22,ORANGE);for(const y of [7,14,21])B.box(5,0.3,5,tx,y,tz,STEEL);B.box(1.2,3,1.2,tx,27.5,tz,DARK).beam([tx,-2.4,67],[tx,-2.4,tz],0.7,WHITE).beam([tx+2.2,-2.4,tz],[tx+2.2,21,tz],0.7,WHITE);
      // the rails that throw it: three, round the pack, open toward the belt
      for(let i=0;i<3;i++){const a=i/3*TAU+TAU/4;B.box(0.7,22,0.9,x+Math.cos(a)*5.2,11,z+Math.sin(a)*5.2,0x9a9ca0,{ry:-a});for(let y=2;y<22;y+=2.2)B.box(1.2,0.5,1.5,x+Math.cos(a)*5.5,y,z+Math.sin(a)*5.5,0xb8703c,{ry:-a});}
      for(let i=0;i<12;i++){const a=i/12*TAU;H.cyl(0.35,0.35,0.3,8,x+Math.cos(a)*11,0.3,z+Math.sin(a)*11,0xffe0a0);}}
    B.beam([124,-2.4,67],[-90,-2.4,67],0.9,WHITE).beam([124,-2.4,67],[124,-2.4,30],0.9,WHITE).beam([124,-2.4,30],[124,2,30],0.9,WHITE);bake(B,'pad');into(new THREE.Mesh(H.geo(),litM),'pad');}

  // ---- a pack's whole trip, from the end of its line to its orbit ----
  // Pack m is finished at 3m seconds, by line (-m mod 4), and goes to platform (m mod 5). At this speed no two meet where the
  // belts join: no two come closer than twelve units, and a pack is six across. Each platform fires every fifteen
  // seconds on the clock, four to twelve seconds after its pack comes, and is empty again three before the next.
  const T0=PADS.map(([px])=>(5+(OUTZ-LINES[0])+(OUTX-px)+30)/VB+4),FLY=105,NN=Math.ceil((Math.max(...T0)+FLY)/TAKT)+1;
  const UP=new THREE.Vector3(0,1,0).applyAxisAngle(new THREE.Vector3(1,0,0),TILT),AWAY=new THREE.Vector3(1,0.12,0.45).normalize();
  {const packs=fleet(packGeo,NN,'pack'),open=fleet(hex,NN,'collector',new THREE.MeshPhongMaterial({vertexColors:true,specular:0x8090b0,shininess:60,side:THREE.DoubleSide}),frame);
    // the ion engine: a hard blue-white point and a long thin cone of light behind it
    const cg=new THREE.CylinderGeometry(0.5,4.2,64,14,8,true).translate(0,-32,0),cp=cg.attributes.position,cc=new Float32Array(cp.count*3);for(let i=0;i<cp.count;i++){const k=Math.pow(1+cp.getY(i)/64,1.8);cc[i*3]=0.35*k;cc[i*3+1]=0.8*k;cc[i*3+2]=1.7*k;}cg.setAttribute('color',new THREE.BufferAttribute(cc,3));
    const ion=fleet(cg,NN,'collector',new THREE.MeshBasicMaterial({vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide}),frame);ion.userData.noWire=true;const jet=Array.from({length:NN},()=>{const g=kit.glow(0xa8d0ff,9,0);frame.add(g);return g;});
    const arm=kit.builder();arm.box(6,0.6,0.8,-3,0,0,WHITE).box(0.8,1.2,1.2,-6,0,0,DARK);const arms=fleet(arm.geo(),NL*3,'pad'),beac=PADS.map(([x,z])=>{const g=kit.glow(0xff4020,9,0);g.position.set(x+10,29.6,z-8);deck.add(g);return g;});
    const p0=PADS.map(([x,z])=>P(x,2.5,z)),q0=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,0,1),UP),q1=new THREE.Quaternion(),qq=new THREE.Quaternion(),qi=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),AWAY),none=new THREE.Matrix4().makeScale(0,0,0);
    ticks.push(t=>{const M=Math.floor(t/TAKT);for(let j=0;j<NN;j++){const m=M-j,i=mod(m,NN),age=t-m*TAKT,l=mod(-m,4),p=mod(m,NL),[px,pz]=PADS[p],f=age-T0[p];let seen=false;jet[i].material.opacity=0;
        if(f<3){let d=age*VB,x=107,z=LINES[l];const step=(dx,dz)=>{const L=Math.abs(dx+dz),k=Math.min(L,d);x+=Math.sign(dx)*(dx?k:0);z+=Math.sign(dz)*(dz?k:0);d-=k;};step(OUTX-107,0);step(0,OUTZ-LINES[l]);step(px-OUTX,0);step(0,pz-OUTZ);
          const h=f<=0?0:f<1.2?6*f*f:8.64+14.4*(f-1.2);set(packs,i,x,2.5+h,z);packs.getMatrixAt(i,m4);open.setMatrixAt(i,none);ion.setMatrixAt(i,none);seen=true;}
        if(!seen){packs.setMatrixAt(i,none);if(f>FLY){open.setMatrixAt(i,none);ion.setMatrixAt(i,none);continue;}
          const u=ease((f-3)/4),b=Math.max(0,f-6.5);v.copy(p0[p]).addScaledVector(UP,8.64+14.4*(f-1.2)).addScaledVector(AWAY,0.9*b*b);qq.copy(q0).slerp(q1,ease((f-3.5)/4.5));s.set(0.2+0.8*u,0.2+0.8*u,1);m4.compose(v,qq,s);open.setMatrixAt(i,m4);
          const on=ease(b/1.5);v.z-=2.4;jet[i].position.copy(v);jet[i].scale.setScalar(15+b*0.3);jet[i].material.opacity=0.95*on;m4.compose(v,qi,s.set(on,on*(0.94+0.06*Math.sin(t*31+i)),on));ion.setMatrixAt(i,on>0?m4:none);}}
      for(const m of [packs,open,ion])m.instanceMatrix.needsUpdate=true;
      // the tower's arms: on the pack while it fills, back before it goes, in again when the next has come
      PADS.forEach(([x,z],p)=>{const c=mod(t-T0[p]-TAKT*p,15),sw=c>13?ease((c-13)/1.2):1-ease((c-11.2)/1.4);for(let k=0;k<3;k++)set(arms,p*3+k,x+8.4,4.6+k*7,z-8,-0.95*(1-sw)-2.6*sw);beac[p].material.opacity=(c>10.5||c<1)&&(t*2.4)%1<0.5?0.95:0;});arms.instanceMatrix.needsUpdate=true;});}

  // ---- the east deck: the shops, the tank farm, packs held in reserve, the dock ----
  {const B=kit.builder(),H=kit.builder();
    // three open bays with a sawtooth of panels over them, benches under, the arms above at work on them
    for(let j=0;j<3;j++){const z=-50+j*17;for(let i=0;i<=4;i++){const x=127.5+i*13;for(const d of [-8,8])B.box(0.7,16,0.7,x,8,z+d,STEEL);B.beam([x,16,z-8],[x,20.4,z+4],0.6,STEEL).beam([x,20.4,z+4],[x,16,z+8],0.6,STEEL).beam([x,16,z-8],[x,16,z+8],0.5,STEEL);}
      for(const d of [-8,8])B.box(52,0.6,0.6,153.5,16,z+d,STEEL);for(let i=0;i<4;i++){const x=134+i*13;B.box(11.6,0.2,12.4,x,18.4,z-2,0x1a2a5a,{rx:-0.352});H.box(9,0.15,0.5,x,15.6,z,0xfff0d8);B.box(7,1.9,4.6,x,0.95,z,0x4a4c50).box(6.4,0.3,4,x,2.05,z,PIPE);}}
    // oxygen for the engines, down from the depot; the tanks it waits in
    for(let i=0;i<4;i++)for(let j=0;j<2;j++){const x=134+i*13,z=12+j*12;B.sphere(4.6,x,6.2,z,0xd8d8d0,{seg:18}).torus(4.65,0.2,x,6.2,z,STEEL,{rx:Math.PI/2,ts:24,rs:4});for(let k=0;k<4;k++){const a=k/4*TAU+0.78;B.box(0.4,6,0.4,x+Math.cos(a)*4,3,z+Math.sin(a)*4,STEEL);}B.box(0.6,0.6,12,x,1,z-6,WHITE);}B.box(52,0.8,0.8,150,1,6,WHITE).box(52,0.8,0.8,150,1,30,WHITE).box(26,0.8,0.8,131,1.2,30,WHITE);
    for(let i=0;i<5;i++)B.cyl(2,2,13,16,132+i*5,2.6,-4,[0xc8a040,WHITE][i%2],{rx:Math.PI/2});
    // the dock on the far edge: a pier, its crane, crates waiting
    B.box(16,1,20,191,-0.5,-20,0x5a5c60).box(1.6,15,1.6,186,7.5,-31,ORANGE).beam([186,15,-31],[200,17,-20],0.9,ORANGE).beam([200,17,-20],[200,11,-20],0.15,PIPE).box(3,2.4,3,200,10,-20,0xa8842c);for(let i=0;i<14;i++)B.box(2.8,2.2,2.8,181-(i%2)*3.2,1.1+(i>9?2.3:0),-34+(i%5)*6,[0x7a4a2c,0x5a6070,0xa8842c,0x4a5a4a][i%4]);
    bake(B,'shops');into(new THREE.Mesh(H.geo(),litM),'shops');
    const R=kit.builder();for(let j=0;j<3;j++)for(const z of [42,50,58])R.box(54,0.3,7,153,0.4+j*5.2,z,STEEL);for(let i=0;i<=6;i++)for(const z of [38.5,46,54,61.5])R.box(0.5,14,0.5,126+i*9,7,z,PAINT);bake(R,'reserve');
    const at=[];for(let j=0;j<3;j++)for(const z of [42,50,58])for(let i=0;i<6;i++)if(rnd()<0.8)at.push([130.5+i*9,0.8+j*5.2,z]);const m=fleet(packGeo,at.length,'reserve');at.forEach((a,i)=>set(m,i,...a));
    const K=kit.builder();K.box(1,20,1,0,10,0,ORANGE).box(1.2,1,24,0,20,0,ORANGE).box(3,1.4,3,0,9,0,DARK);const st=bake(K,'reserve');ticks.push(t=>st.position.set(153+26*Math.sin(t*0.12),0,36));}
  // barges: half of what is made goes to build the next foundry, and the barges come back for more
  {const C=new THREE.CatmullRomCurve3([P(202,5,-20),new THREE.Vector3(262,-40,105),new THREE.Vector3(300,150,-40),new THREE.Vector3(180,315,-200),new THREE.Vector3(NF.x+40,NF.y-28,NF.z+10),new THREE.Vector3(150,270,-250),new THREE.Vector3(330,110,-110),new THREE.Vector3(300,-60,60)],true,'centripetal'),n=12,B=kit.builder();
    B.box(13,0.6,5,0,-1.5,0,STEEL).box(2.6,2.6,3.4,-5.4,0.2,0,WHITE).box(0.2,1,2.4,-4,0.6,0,0xffdca0).box(0.3,7,4,-5.4,4.6,0,0x1a2a5a);for(let i=0;i<3;i++)B.box(2.8,2.4,4.2,-2+i*3.1,0,0,[0xa8842c,0x7a4a2c,0x5a6070][i]);for(const z of [-1.6,1.6])B.cyl(0.6,0.9,1.4,10,-7.4,-0.6,z,DARK,{rz:-Math.PI/2});
    const bg=fleet(B.geo(),n,'barge',null,frame),gl=[],X=new THREE.Vector3(1,0,0),d=new THREE.Vector3(),c=new THREE.Vector3();for(let i=0;i<n;i++){const g=kit.glow(0x8fc0ff,7,0.9);frame.add(g);gl.push(g);}
    C.arcLengthDivisions=400;ticks.push(t=>{for(let i=0;i<n;i++){const u=(i/n+t/260)%1;C.getPointAt(u,c);C.getTangentAt(u,d);q.setFromUnitVectors(X,d);m4.compose(c,q,s.setScalar(1));bg.setMatrixAt(i,m4);gl[i].position.copy(c).addScaledVector(d,-9);}bg.instanceMatrix.needsUpdate=true;});}

  // ---- the carts, on their own lanes, and the people ----
  {const B=kit.builder();B.box(3.6,0.7,2,0,0.6,0,0x3a3c40).box(0.6,1.1,1.8,1.5,1.3,0,PAINT).box(2.4,1.2,1.7,-0.4,1.5,0,WHITE);
    const LOOP=[{a:[-180,52.2],b:[103,52.2],n:34},{a:[121.5,-54],b:[121.5,28],n:8}],A=[];for(const L of LOOP){const dx=L.b[0]-L.a[0],dz=L.b[1]-L.a[1],len=Math.hypot(dx,dz);for(let i=0;i<L.n;i++)A.push({L,ux:dx/len,uz:dz/len,len,s:i/L.n*2*(len+4.1)});}
    const n=A.length,c=fleet(B.geo(),n,'cart'),col=new THREE.Color();for(let i=0;i<n;i++)c.setColorAt(i,col.set([0xffffff,0xd8b070,0x9ab0c8,0xc88a70][i%4]));
    const lp=new Float32Array(n*3),lg=new THREE.BufferGeometry();lg.setAttribute('position',new THREE.BufferAttribute(lp,3));const L=new THREE.Points(lg,new THREE.PointsMaterial({map:kit.soft,size:3,color:0xfff0d0,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));L.frustumCulled=false;L.userData.noWire=true;deck.add(L);
    // out along one side, round the end, back along the other
    const R=1.3,TURN=Math.PI*R;ticks.push(t=>{A.forEach((a,i)=>{const p=(a.s+t*5)%(2*(a.len+TURN));let al,off,hd;if(p<a.len){al=p;off=R;hd=0;}else if(p<a.len+TURN){const w=(p-a.len)/R;al=a.len+Math.sin(w)*R;off=Math.cos(w)*R;hd=w;}else if(p<2*a.len+TURN){al=a.len-(p-a.len-TURN);off=-R;hd=Math.PI;}else{const w=(p-2*a.len-TURN)/R;al=-Math.sin(w)*R;off=-Math.cos(w)*R;hd=Math.PI+w;}
        const x=a.L.a[0]+a.ux*al-a.uz*off,z=a.L.a[1]+a.uz*al+a.ux*off,h=Math.atan2(a.uz,a.ux)-hd;set(c,i,x,0,z,-h,0,0.9);lp[i*3]=x+Math.cos(h)*2;lp[i*3+1]=1;lp[i*3+2]=z+Math.sin(h)*2;});c.instanceMatrix.needsUpdate=true;lg.attributes.position.needsUpdate=true;});
    const Q=kit.builder();Q.cyl(0.06,0.07,0.16,6,0,0.1,0,WHITE).sphere(0.06,0,0.22,0,0xe8c060,{seg:6});const np=200,m=fleet(Q.geo(),np,'spacewalk');for(let i=0;i<np;i++)set(m,i,i%5===4?(rnd()<0.5?-1:1)*(128+rnd()*50):(rnd()-0.5)*196,0.03,[-33,-7,19][i%3]+(rnd()-0.5)*2);}

  // ---- the floor's furniture: control towers, light masts, racks of spares, a pipe bridge down the back ----
  {const B=kit.builder(),H=kit.builder();for(const [x,z] of [[112,-55],[118.6,42],[-112,60]]){B.box(5,18,5,x,9,z,0x6a6c70).cyl(5.4,4.2,4,8,x,20,z,WHITE).cyl(5.8,5.8,0.6,8,x,22.4,z,DARK).cyl(0.15,0.15,7,6,x,26,z,STEEL).sphere(1.6,x+2.6,23.6,z,WHITE,{seg:10});for(let i=0;i<8;i++){const a=(i+0.5)/8*TAU;H.box(3.2,1.8,0.2,x+Math.cos(a)*4.75,20.3,z+Math.sin(a)*4.75,0xffdca0,{ry:Math.PI/2-a});}for(let y=3;y<17;y+=3)H.box(0.2,0.9,3.6,x-2.55,y,z,0x9fc8e0);}
    for(let x=-80;x<=96;x+=32)for(const z of [-33,19]){B.cyl(0.35,0.5,15,8,x,7.5,z,STEEL).box(3.4,0.5,1.4,x,15.2,z,DARK);H.box(3,0.2,1.1,x,14.9,z,0xfff0d8);}
    for(let i=0;i<17;i++){const x=-92+i*11.5;for(let j=0;j<3;j++){B.box(9.6,0.25,3.2,x,1+j*2.4,47.3,STEEL);for(let k=0;k<3;k++)if(rnd()<0.85)B.box(2.5,1.7,2.6,x-3+k*3,2+j*2.4,47.3,[GOLD,0x5a6070,0x7a4a2c,WHITE,0x3a3868][Math.floor(rnd()*5)]);}for(const d of [-4.7,4.7])B.box(0.25,8,3.2,x+d,4,47.3,STEEL);}
    for(let i=0;i<4;i++)B.cyl(0.4,0.4,300,8,0,8.6+i*0.1,-63.6+i*1.1,[PIPE,0x7a4a2c,WHITE,PIPE][i],{rz:Math.PI/2});for(let x=-146;x<=146;x+=14)if(!CROSS.some(c=>c!=null&&Math.abs(c-x)<3.4))B.box(0.6,8,0.6,x,4,-63.8,STEEL).box(0.6,0.5,4.6,x,8,-62,STEEL);
    bake(B,'yard');into(new THREE.Mesh(H.geo(),litM),'yard');}

  for(const [k,x,y,z] of [['yard',-40,36,-60],['melt',-160,24,-30],['press',-97,24,6],['feed',24,20,-40],['lines',20,14,-20],['outfeed',60,9,58],['pad',0,40,88],['shops',153,27,-34],['reserve',153,24,50],['scrap',-60,7,-60]]){const p=P(x,y,z);lab(card(k).name,p.x,p.y,p.z);}
  return {P,UP,AWAY,tick:t=>{for(const f of ticks)f(t);}};
}
