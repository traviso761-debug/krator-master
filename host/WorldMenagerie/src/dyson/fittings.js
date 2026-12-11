// ---------- the foundry's fittings ----------
// foundry.js lays out the foundry's machines as shapes; this is what is on them, in the foundry's own frame (x along
// the spine, z to the Sun, a unit ten metres): the Sun's hard light and the shadows it throws, the cells on the panels,
// the pipes in the radiators, the furnaces' plumbing, the modules along the spine, the ring's cradles, and the crew,
// pods and drones that work on it all.
import {mkRng} from '../core/rng.js';

export function fittings(F){
  const {THREE,kit,camera,group,frame,add,lab,card,glowAt,furn,RING,CAT,ring,wheel,spin,NF,HGR,sunDir,K}=F;
  const rnd=mkRng((K.seed||88)+909),ticks=[],TAU=Math.PI*2;
  const STEEL=0x8a8c90,DARK=0x2c2c2e,GOLD=0xc8a040,WHITE=0xa8a8a4,PAINT=0xc8902c,PIPE=0xa8acb0,HOT=0x5a3028;
  const basic=(c,o={})=>new THREE.MeshBasicMaterial(Object.assign({color:c},o));
  const into=(parent,B,k,mat)=>{const m=kit.mesh(B.geo(),mat);m.userData.info=card(k);m.userData.k=k;parent.add(m);F.pick.push(m);return m;};
  const canvas=(w,h,f)=>{const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'),w,h);const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=8;return t;};

  // ---- the panels: cells in strings in modules, a few dead, the frame behind ----
  {const tex=canvas(512,256,(g,w,h)=>{g.fillStyle='#0c1430';g.fillRect(0,0,w,h);for(let y=0;y<16;y++)for(let x=0;x<32;x++){const v=rnd();g.fillStyle=v<0.02?'#15120f':'rgb('+(14+v*12|0)+','+(24+v*16|0)+','+(58+v*34|0)+')';g.fillRect(x*16+1,y*16+1,14,14);}
      g.strokeStyle='#8a8f98';g.lineWidth=2;for(let x=0;x<=w;x+=64){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke();}for(let y=0;y<=h;y+=64){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke();}});tex.repeat.set(3.5,3);
    const B=kit.builder();for(const s of [-1,1]){const m=new THREE.Mesh(new THREE.PlaneGeometry(139,59),new THREE.MeshPhongMaterial({map:tex,specular:0x0c1220,shininess:30}));m.position.set(-10,s*40,-1.7);add(m,'panels');
      for(let i=0;i<=10;i++)B.beam([-80+i*14,s*10,-2.8],[-80+i*14,s*70,-2.8],0.35,STEEL);for(let j=0;j<=4;j++)B.beam([-80,s*(10+j*15),-2.8],[60,s*(10+j*15),-2.8],0.35,STEEL);
      for(let i=0;i<10;i++)B.beam([-80+i*14,s*(i%2?10:70),-3],[-66+i*14,s*(i%2?70:10),-3],0.18,STEEL);B.cyl(1.6,1.6,5,12,-10,s*9,-3,DARK).box(5,3,3,-10,s*12,-4.4,GOLD);}
    add(kit.mesh(B.geo()),'panels');}

  // ---- the radiators: glowing dull red, hottest along the middle header where the sodium comes in ----
  {const tex=canvas(64,256,(g,w,h)=>{const gr=g.createLinearGradient(0,0,0,h);gr.addColorStop(0,'#2a0a05');gr.addColorStop(0.46,'#a8300c');gr.addColorStop(0.5,'#ff8a3a');gr.addColorStop(0.54,'#a8300c');gr.addColorStop(1,'#2a0a05');g.fillStyle=gr;g.fillRect(0,0,w,h);
      g.fillStyle='rgba(0,0,0,0.55)';g.fillRect(0,0,3,h);for(let i=0;i<7;i++){g.fillStyle='rgba(255,170,90,0.2)';g.fillRect(8+i*8,0,2,h);}for(let i=1;i<6;i++){g.fillStyle='rgba(0,0,0,0.4)';g.fillRect(0,i*h/6,w,2);}});tex.repeat.set(30,1);
    const B=kit.builder();for(const s of [-1,1]){for(const f of [-1,1]){const m=new THREE.Mesh(new THREE.PlaneGeometry(299,69),new THREE.MeshLambertMaterial({color:0x2a1a16,emissive:0xffffff,emissiveMap:tex,emissiveIntensity:0.75}));m.rotation.x=f*-Math.PI/2;m.position.set(20,s*112+f*0.34,-10);add(m,'radiators');}
      for(const z of [-45,-10,25])B.beam([-130,s*112,z],[170,s*112,z],z===-10?1.5:0.8,PIPE);for(let i=0;i<=30;i++)B.beam([-130+i*10,s*112,-45],[-130+i*10,s*112,25],0.75,0x6a5a52);
      // what holds them off: two masts, their stays, and the supply and return pipes up them
      for(const x of [-70,110]){for(const [dx,dz] of [[-2,-2],[2,-2],[-2,2],[2,2]])B.beam([x+dx,s*5,-6+dz],[x+dx,s*111,-6+dz],0.35,STEEL);for(let y=6;y<108;y+=8){B.beam([x-2,s*y,-8],[x+2,s*(y+8),-8],0.2,STEEL).beam([x-2,s*(y+8),-4],[x+2,s*y,-4],0.2,STEEL);}B.beam([x,s*5,-6],[x,s*112,-6],0.7,PIPE);for(const e of [-45,45])B.beam([x,s*84,-6],[x+e,s*111.5,-10],0.3,STEEL);}
      B.box(8,4,6,20,s*9,-9,DARK).cyl(2,2,6,12,20,s*13,-9,PIPE);}
    add(kit.mesh(B.geo()),'radiators');}

  // ---- the furnaces: bands, ports, a tap spout, the runner to the film line; ribs on the dishes' backs ----
  const pours=[];
  {const B=kit.builder(),H=kit.builder();furn.forEach((P,k)=>{for(const r of [0,0.7,-0.7])B.torus(8.15*Math.cos(r),0.4,P.x,P.y+8.15*Math.sin(r),P.z,DARK,{rx:Math.PI/2,ts:28,rs:5});
      for(let i=0;i<8;i++){const a=i/8*TAU+0.2;B.cyl(0.7,0.9,1.4,8,P.x+Math.cos(a)*8.4,P.y+2.6,P.z+Math.sin(a)*8.4,STEEL,{rz:-Math.PI/2*Math.cos(a),rx:Math.PI/2*Math.sin(a)});}
      // the ring of struts it hangs in, its gas line, its service platform and the window the light comes in by
      B.torus(11,0.35,P.x,P.y,P.z,PAINT,{ts:32,rs:5});for(let i=0;i<6;i++){const a=i/6*TAU;B.beam([P.x+Math.cos(a)*8,P.y+Math.sin(a)*8,P.z],[P.x+Math.cos(a)*11,P.y+Math.sin(a)*11,P.z],0.3,PAINT);}B.box(7,0.3,4,P.x,P.y+9.6,P.z+2,STEEL).cyl(1.6,1.6,5,12,P.x+9.5,P.y,P.z-4,WHITE,{rx:Math.PI/2});
      H.cyl(2.6,2.6,0.4,20,P.x,P.y,P.z-8.1,0xfff0c8,{rx:Math.PI/2});for(let i=0;i<5;i++)H.box(0.5,0.5,0.2,P.x-3+i*1.5,P.y+3.4,P.z+7.2,0xffb050);
      const q=new THREE.Vector3(-58+k*6,(k-1)*3,14),a=new THREE.Vector3(P.x,P.y*0.65,P.z+6);B.beam([a.x,a.y,a.z],[q.x,q.y,q.z],1.1,0x5a5250);for(let i=0;i<4;i++){const v=a.clone().lerp(q,(i+0.5)/4);B.torus(0.95,0.2,v.x,v.y,v.z,STEEL,{ts:12,rs:4});}pours.push([a,q]);
      const R=70.7,O=[P.x,P.y,P.z+35];for(let i=0;i<14;i++){const b=i/14*TAU;let pr=null;for(let j=0;j<=5;j++){const th=0.42*j/5,v=[O[0]+Math.cos(b)*R*Math.sin(th),O[1]+Math.sin(b)*R*Math.sin(th),O[2]-R*Math.cos(th)];if(pr)B.beam(pr,v,0.32,STEEL);pr=v;}}
      for(const th of [0.14,0.28,0.42]){B.torus(R*Math.sin(th),0.3,O[0],O[1],O[2]-R*Math.cos(th),STEEL,{ts:40,rs:4});}});
    add(kit.mesh(B.geo()),'furnace');const m=new THREE.Mesh(H.geo(),basic(0xffffff,{vertexColors:true}));add(m,'furnace');
    const n=12,g=[];for(let i=0;i<n;i++){const s=kit.glow(0xff9a40,3.4,0.9);frame.add(s);g.push(s);}ticks.push(t=>g.forEach((s,i)=>{const [a,q]=pours[i%3],f=(t*0.16+Math.floor(i/3)/4)%1;s.position.copy(a).lerp(q,f);s.material.opacity=0.9*Math.sin(f*Math.PI);}));}

  // ---- the film line: lit ports along the chamber, pumps, guide rollers, and the finished rolls in their rack ----
  {const B=kit.builder(),H=kit.builder();for(let i=0;i<13;i++){const x=-56+i*6;B.box(0.7,15.4,15.4,x,0,14,STEEL);H.box(2.4,1.6,0.2,x+3,2,21.15,i%3?0xffc070:0x9fd0ff);for(const s of [-1,1]){B.cyl(1.1,1.3,2.6,10,x+3,s*8.6,10,WHITE).beam([x+3,s*10,10],[x+3,s*10,16],0.35,PIPE);}}
    for(const s of [-1,1])B.beam([-58,s*10,16],[20,s*10,16],0.6,PIPE);
    for(const s of [-1,1]){B.box(3,30,1.4,30,0,22+s*15.6,STEEL).box(50,1.2,1.2,58,s*13,22,STEEL);for(let i=0;i<5;i++)B.cyl(0.9,0.9,23,12,38+i*11,0,22+s*0.95,PIPE);}for(let i=0;i<4;i++)B.beam([40+i*14,-13,21],[40+i*14,13,21],0.4,STEEL);
    for(let i=0;i<3;i++)for(let j=0;j<5;j++){const x=-48+j*7,y=-13-i*6.4;B.cyl(2.7,2.7,13,20,x,y,24,(i*5+j)%7===3?0x3a3c40:0xc0c4cc,{rx:Math.PI/2}).cyl(0.7,0.7,15,8,x,y,24,DARK,{rx:Math.PI/2});}
    for(const x of [-52,-16])for(const z of [17.5,30.5])B.beam([x,-8,z],[x,-30,z],0.5,PAINT);for(const y of [-9.8,-16.2,-22.6,-29])for(const z of [17.5,30.5])B.beam([-52,y,z],[-16,y,z],0.35,PAINT);
    add(kit.mesh(B.geo()),'film');add(new THREE.Mesh(H.geo(),basic(0xffffff,{vertexColors:true})),'film');lab(card('rolls').name,-34,-38,24);}

  // ---- along the spine: pressure modules with lit windows, tanks, cabinets, a gantry on rails, cable runs ----
  {const B=kit.builder(),H=kit.builder();const free=(x,face)=>face==='y'?!(x>-124&&x<-50)&&!(x>14&&x<26):!(Math.abs(x+60)<9||Math.abs(x-55)<19||x>134||Math.abs(x-20)<8||(x>-40&&x<30));
    for(const face of ['y','z'])for(let x=-144;x<162;){const k=rnd(),L=4+rnd()*8;if(free(x+L/2,face)&&free(x,face)&&free(x+L,face)){const c=x+L/2,p=(d,u)=>face==='y'?[c,4.4+d,u]:[c,u,-4.4-d];
          if(k<0.34){const [a,b,e]=p(2.2,0);B.cyl(2,2,L,16,a,b,e,WHITE,{rz:Math.PI/2}).sphere(2,a-L/2,b,e,WHITE,{seg:14}).sphere(2,a+L/2,b,e,WHITE,{seg:14});for(const q of [-0.3,0.3])B.torus(2.06,0.12,a+L*q,b,e,GOLD,{ry:Math.PI/2,ts:18,rs:4});for(let i=0;i<L-1.5;i+=1.3)H.box(0.5,face==='y'?0.4:0.5,face==='y'?0.5:0.4,a-L/2+1+i,face==='y'?b+1.1:b+1.1,face==='y'?e+1.7:e-1.7,rnd()<0.7?0xffdca0:0x2a2a30);}
          else if(k<0.55){for(let i=0;i<L;i+=2.6){const [,b,e]=p(1.3,(Math.floor(i)%2)*2.4-1.2);B.sphere(1.2,x+i+1.2,b,e,rnd()<0.5?GOLD:0xd8d8d0,{seg:10});}}
          else if(k<0.8){for(let i=0;i<L;i+=1.9){const h=0.8+rnd()*2.2,[,b,e]=p(h/2,(rnd()-0.5)*4);face==='y'?B.box(1.6,h,2.2,x+i+0.9,b,e,[0x6a6c70,GOLD,0x4a4c50,WHITE][Math.floor(rnd()*4)]):B.box(1.6,2.2,h,x+i+0.9,b,e,[0x6a6c70,GOLD,0x4a4c50,WHITE][Math.floor(rnd()*4)]);}}
          else{for(let i=0;i<4;i++){const [a,b,e]=p(1.6+i*0.1,-3+i*2);face==='y'?B.box(L,3,0.16,a,b,e,HOT):B.box(L,0.16,3,a,b,e,HOT);}}}
        x+=L+1.2+rnd()*2;}
    for(const [y,z] of [[4.5,2.8],[4.5,3.3],[-4.5,3],[2.6,-4.5],[-2.6,-4.5]])B.beam([-150,y,z],[170,y,z],0.22,[0x1c1c1c,0x7a4a2c,0x1c1c1c,PIPE,0x1c1c1c][Math.floor(rnd()*5)]);for(let x=-148;x<170;x+=8)for(const y of [-4,4])for(const z of [-4,4])B.box(0.95,0.95,0.95,x-2,y,z,PIPE);
    add(kit.mesh(B.geo()),'truss');add(new THREE.Mesh(H.geo(),basic(0xffffff,{vertexColors:true})),'truss');
    const G=kit.builder();G.box(2,1,16,0,8.6,0,PAINT).box(2,14,1,0,2,7.6,PAINT).box(2,14,1,0,2,-7.6,PAINT).box(3,2,3,0,9.8,0,DARK).beam([0,10,0],[7,15,4],0.7,PAINT).beam([7,15,4],[13,11,5],0.5,WHITE).box(1.2,1.2,1.2,13,10.4,5,DARK);const gm=into(frame,G,'gantry');ticks.push(t=>{gm.position.x=28+9*Math.sin(t*0.05)+92;});}

  // ---- the stores: containers in a rack behind the panels, the crane that picks from it ----
  {const B=kit.builder(),cols=[0x7a4a2c,0x5a6070,0xa8842c,0x8a8c90,0x4a5a4a,0xb0aca0];for(let i=0;i<9;i++)for(let j=0;j<5;j++)for(let k=0;k<3;k++){if(rnd()<0.18)continue;const x=-33+i*7,y=14+j*3.6,z=-15-k*5;B.box(6.1,2.6,2.6,x,y,z,cols[Math.floor(rnd()*6)]).box(0.2,2.8,2.8,x-2,y,z,DARK).box(0.2,2.8,2.8,x+2,y,z,DARK);}
    for(let i=0;i<=3;i++)for(const z of [-12.6,-27.4]){const x=-37+i*21;B.beam([x,4,z===-12.6?-5:-5],[x,31,z],0.4,STEEL);}for(let j=0;j<=5;j++)for(const z of [-12.6,-27.4])B.beam([-37,12.2+j*3.6,z],[26,12.2+j*3.6,z],0.3,STEEL);
    add(kit.mesh(B.geo()),'stores');lab(card('stores').name,-4,38,-20);const G=kit.builder();G.box(1,24,1,0,21,-30,PAINT).box(3,2,4,0,20,-29,DARK).box(6.1,2.6,2.6,0,20,-33,0xa8842c);const m=into(frame,G,'stores');ticks.push(t=>{m.position.x=-4+26*Math.sin(t*0.09);m.position.y=5*Math.sin(t*0.13);});}

  // ---- slag: held in a net till there is enough to be worth throwing away ----
  const SL=new THREE.Vector3(-150,-52,-16);
  {const g=new THREE.DodecahedronGeometry(1,0),n=150,m=new THREE.InstancedMesh(g,new THREE.MeshPhongMaterial({color:0x3a3430,flatShading:true,specular:0x18130f}),n),o=new THREE.Object3D();for(let i=0;i<n;i++){const u=rnd()*2-1,a=rnd()*TAU,r=12*Math.cbrt(rnd()),s=Math.sqrt(1-u*u);o.position.set(SL.x+r*s*Math.cos(a),SL.y+r*u,SL.z+r*s*Math.sin(a));o.rotation.set(rnd()*6,rnd()*6,0);o.scale.setScalar(0.7+rnd()*1.9);o.updateMatrix();m.setMatrixAt(i,o.matrix);}m.frustumCulled=false;add(m,'slagnet');
    const net=new THREE.Mesh(new THREE.IcosahedronGeometry(14.6,2),basic(0x9a8a70,{wireframe:true,transparent:true,opacity:0.45}));net.position.copy(SL);add(net,'slagnet');const B=kit.builder();B.beam([-150,-18,0],[SL.x,SL.y+14,SL.z],0.7,STEEL).cyl(2.6,2.6,3,14,SL.x,SL.y+15,SL.z,PAINT);add(kit.mesh(B.geo()),'slagnet');lab(card('slagnet').name,SL.x,SL.y-22,SL.z);}

  // ---- the catcher's rim and drum: tension reels, shock struts, guide lamps ----
  {const B=kit.builder();for(let i=0;i<24;i++){const a=i/24*TAU,c=Math.cos(a),s=Math.sin(a);B.box(3,2.6,2.2,c*53,60,s*53,i%3?STEEL:PAINT,{ry:-a});B.beam([c*52,60,s*52],[c*(5+47*0.62),38,s*(5+47*0.62)],0.22,0xb8a878);}for(const h of [14,30,46]){const r=5+47*h/60+0.5;B.torus(r,0.3,0,h,0,STEEL,{rx:Math.PI/2,ts:40,rs:4});}
    for(let i=0;i<8;i++){const a=i/8*TAU+0.39;B.beam([Math.cos(a)*8,-6,Math.sin(a)*8],[Math.cos(a)*17,18,Math.sin(a)*17],0.8,PIPE).cyl(1.2,1.2,6,10,Math.cos(a)*9.5,-2,Math.sin(a)*9.5,PAINT);}into(spin,B,'catcher');
    for(let i=0;i<8;i++){const a=i/8*TAU,g=kit.glow(i%2?0xff5030:0xfff0d0,4,0.8);g.position.set(Math.cos(a)*54,61.6,Math.sin(a)*54);spin.add(g);}
    const C=kit.builder();for(let i=0;i<5;i++)C.torus(10.3,0.6,-163+i*6.4,0,0,STEEL,{ry:Math.PI/2,ts:28,rs:5});for(let i=0;i<6;i++){const a=i/6*TAU;C.cyl(1.3,1.3,18,10,-149,Math.cos(a)*12,Math.sin(a)*12,PAINT,{rz:Math.PI/2}).cyl(0.7,0.7,24,8,-149,Math.cos(a)*12,Math.sin(a)*12,PIPE,{rz:Math.PI/2});}C.cone(6,8,4,-131,-10,0,0x5a5250,{rx:Math.PI});add(kit.mesh(C.geo()),'breaker');}

  // ---- the ring: its rail, its lamps, and the cradles that hold what has been taken off ----
  {const B=kit.builder(),H=kit.builder();for(const [r,x] of [[RING.r+2.9,0],[RING.r-2.9,0],[RING.r,2.6],[RING.r,-2.6]])B.torus(r,0.3,x,0,0,PIPE,{ry:Math.PI/2,ts:72,rs:4});
    for(let i=0;i<72;i++){const a=i/72*TAU,y=Math.cos(a),z=Math.sin(a);B.box(5.6,1,0.5,0,y*RING.r,z*RING.r,i%6?STEEL:PAINT,{rx:a});if(i%3===0)H.box(0.5,0.4,0.9,2.7,y*(RING.r+1.4),z*(RING.r+1.4),0xfff0d0,{rx:a});}
    for(let i=0;i<12;i++){const a=i/12*TAU+0.13,y=Math.cos(a),z=Math.sin(a),r=RING.r-7;B.geom(new THREE.CylinderGeometry(2.6,2.6,2.2+(i%4)*0.9,6).rotateZ(Math.PI/2),2,y*r,z*r,[0xb8bcc4,0x2a3868][i%2],{rx:a}).box(1,5.4,0.5,0.4,y*(r+2),z*(r+2),PAINT,{rx:a}).box(5,0.5,6,1.4,y*(r-3),z*(r-3),STEEL,{rx:a});}
    // the hub: a control cab, its windows looking along the ring's axis
    B.cyl(6,6,7,20,0,0,0,WHITE,{rz:Math.PI/2}).cyl(4,6,3,20,5,0,0,STEEL,{rz:-Math.PI/2});for(let i=0;i<14;i++){const a=i/14*TAU;H.box(0.3,1.1,1.4,5.4,Math.cos(a)*5,Math.sin(a)*5,0xffd8a0,{rx:a});}
    into(ring,B,'ring');const m=new THREE.Mesh(H.geo(),basic(0xffffff,{vertexColors:true}));m.userData.info=card('ring');ring.add(m);}

  // ---- the crew wheel: two rows of windows, hull plates, lifts in its spokes ----
  {const B=kit.builder(),H=kit.builder();for(let i=0;i<48;i++){const a=i/48*TAU,c=Math.cos(a),s=Math.sin(a);if(i%2===0)B.torus(2.48,0.13,c*22,s*22,0,i%8?STEEL:PAINT,{rx:Math.PI/2,ry:0,rz:0,order:'ZYX',rz:a,ts:16,rs:4});}
    for(let i=0;i<120;i++){const a=i/120*TAU;for(const f of [0.75,2.39]){const r=22-2.45*Math.sin(f),z=2.45*Math.cos(f);H.box(0.36,0.62,0.36,Math.cos(a)*r,Math.sin(a)*r,z,rnd()<0.72?0xffdca0:rnd()<0.5?0x9fc8e0:0x1a1a20,{rz:a});}}
    B.cyl(4,4,3,20,0,0,3,0x9a9ca0,{rx:Math.PI/2}).cyl(2,3,2,16,0,0,5.4,GOLD,{rx:Math.PI/2});into(wheel,B,'crew');const m=new THREE.Mesh(H.geo(),basic(0xffffff,{vertexColors:true}));m.userData.info=card('crew');wheel.add(m);
    const L=kit.builder();L.box(2,1.7,1.7,0,0,0,PAINT);const g=L.geo(),cars=[];for(let i=0;i<4;i++){const c=kit.mesh(g);wheel.add(c);cars.push(c);}ticks.push(t=>cars.forEach((c,i)=>{const a=i/4*TAU,r=11+7.5*Math.sin(t*0.16+i*1.9);c.position.set(Math.cos(a)*r,Math.sin(a)*r,0.9);c.rotation.z=a;}));}

  // ---- the next foundry: scaffold round its ring, a furnace shell half plated, trusses waiting in a bundle ----
  {const B=kit.builder(),x=NF.x+20;for(let i=0;i<20;i++){const a=i/20*TAU,y=NF.y+Math.cos(a)*46,z=NF.z+Math.sin(a)*46;B.beam([x-6,NF.y+Math.cos(a)*51,NF.z+Math.sin(a)*51],[x+6,NF.y+Math.cos(a)*51,NF.z+Math.sin(a)*51],0.3,PAINT).beam([x-6,y,z],[x-6,NF.y+Math.cos(a)*51,NF.z+Math.sin(a)*51],0.3,PAINT);if(i%3)B.box(4,3,9,x,y,z,[0x9a9ca0,0x7a7c80][i%2],{rx:a});}
    for(const d of [-6,6])B.torus(51,0.25,x+d,NF.y,NF.z,PAINT,{ry:Math.PI/2,ts:48,rs:4});
    for(const [dx,s] of [[-77,-1],[-59,1]]){const c=[NF.x+dx,NF.y+s*20,NF.z+8];for(let i=0;i<9;i++)B.torus(8,0.25,c[0],c[1],c[2],STEEL,{ry:i/9*Math.PI,ts:28,rs:4});for(let i=0;i<26;i++){const u=rnd()*2-1,a=rnd()*2.6,q=Math.sqrt(1-u*u);B.box(2.6,2.6,0.2,c[0]+8.1*q*Math.sin(a),c[1]+8.1*u,c[2]+8.1*q*Math.cos(a),0x5a5250,{ry:a,rx:-Math.asin(u),order:'YXZ'});}B.beam([c[0],NF.y,NF.z],c,0.9,STEEL);}
    for(let i=0;i<4;i++)for(let j=0;j<3;j++){const y=NF.y-30-j*3.4,z=NF.z-8+i*3.4;for(const [a,b] of [[-1,-1],[-1,1],[1,-1],[1,1]])B.beam([NF.x-110,y+a,z+b],[NF.x-50,y+a,z+b],0.25,STEEL);}add(kit.mesh(B.geo()),'next');}

  // ---- who is out on it: people in suits (a fifth of a unit tall), their pods, and the drones that look for cracks ----
  {const B=kit.builder(),sites=[[-22,8.4,21.6],[-19,8.4,21.8],[RING.x+3,6.6,0.6],[-74,5,4.4],[-71.5,5,4.4],[34,14.8,20],[-118,11,2],[-30,12,-13],[60,4.6,4.4],[90,4.6,4.4],[92,4.6,4.2],[-140,4.6,4.4]];
    for(const [x,y,z] of sites)B.cyl(0.05,0.06,0.15,7,x,y+0.08,z,0xe8e8e0).sphere(0.05,x,y+0.19,z,0xe8c060,{seg:7}).box(0.1,0.12,0.05,x,y+0.11,z-0.06,0xc0c0bc);add(kit.mesh(B.geo()),'spacewalk');for(const [x,y,z] of sites)glowAt(0xfff0d0,0.7,0.9,x,y+0.22,z+0.06);
    const P=kit.builder();P.sphere(0.5,0,0,0,WHITE,{seg:12}).cyl(0.36,0.36,0.1,12,0.45,0,0,0x223040,{rz:Math.PI/2}).box(0.5,0.3,0.9,-0.4,0,0,0x5a5c60).beam([0.3,-0.3,0.3],[1.1,-0.4,0.35],0.08,PAINT).beam([0.3,-0.3,-0.3],[1.1,-0.4,-0.35],0.08,PAINT);
    const n=14,pods=new THREE.InstancedMesh(P.geo(),kit.vmat(),n),o=new THREE.Object3D(),lamp=[],A=Array.from({length:n},()=>({x:-135+rnd()*290,s:rnd()*9,y:(rnd()<0.5?-1:1)*(9+rnd()*9),z:(rnd()<0.5?-1:1)*(10+rnd()*16),w:0.05+rnd()*0.08}));pods.frustumCulled=false;add(pods,'pod');for(let i=0;i<n;i++){const g=kit.glow(0xfff0d0,2,0.9);frame.add(g);lamp.push(g);}
    ticks.push(t=>{A.forEach((p,i)=>{const a=t*p.w+p.s;o.position.set(p.x+18*Math.sin(a),p.y+3*Math.sin(a*1.7),p.z+3*Math.cos(a*1.3));o.rotation.set(0,Math.cos(a)>0?0:Math.PI,0.2*Math.sin(a*2));o.updateMatrix();pods.setMatrixAt(i,o.matrix);lamp[i].position.copy(o.position);lamp[i].position.x+=Math.cos(a)>0?0.6:-0.6;});pods.instanceMatrix.needsUpdate=true;});
    const nd=90,dp=new Float32Array(nd*3),dg=new THREE.BufferGeometry();dg.setAttribute('position',new THREE.BufferAttribute(dp,3));const D=Array.from({length:nd},()=>[rnd()*TAU,rnd()*300-140,7+rnd()*22,0.1+rnd()*0.3,rnd()*9]);const m=new THREE.Points(dg,new THREE.PointsMaterial({map:kit.soft,color:0x9fe0ff,size:3.2,sizeAttenuation:false,transparent:true,depthWrite:false}));m.frustumCulled=false;m.userData.noWire=true;frame.add(m);
    ticks.push(t=>{D.forEach(([a,x,r,w,p],i)=>{const u=a+t*w;dp[i*3]=x+9*Math.sin(t*0.11+p);dp[i*3+1]=Math.cos(u)*r;dp[i*3+2]=Math.sin(u)*r;});dg.attributes.position.needsUpdate=true;});}

  // ---- the light: one Sun, no air, so what it does not reach is dark but for what the foundry's own sides throw back ----
  const sun=new THREE.DirectionalLight(0xfff6ea,K.sunI||2.3);sun.castShadow=true;sun.shadow.mapSize.set(4096,4096);sun.shadow.bias=-0.0003;sun.shadow.normalBias=0.12;sun.shadow.camera.near=10;sun.shadow.camera.far=2600;sun.visible=false;group.add(sun,sun.target);
  const hemi=new THREE.HemisphereLight(0x8a92a4,0x8a6a54,0.85);group.add(hemi);
  frame.traverse(o=>{if(!o.isMesh||o.material.transparent||o.material.isMeshBasicMaterial)return;o.castShadow=o.receiveShadow=true;});
  const d=new THREE.Vector3(),f=new THREE.Vector3();
  function light(){const L=Math.min(700,camera.position.length());camera.getWorldDirection(d);f.copy(camera.position).addScaledVector(d,Math.min(L,650)*0.9);if(f.length()>520)f.setLength(520);const ext=Math.max(60,Math.min(430,camera.position.distanceTo(f)*0.85)),c=sun.shadow.camera;
    sun.target.position.copy(f);sun.position.copy(f).addScaledVector(sunDir,1200);sun.target.updateMatrixWorld();if(Math.abs(c.right-ext)>ext*0.06){c.left=c.bottom=-ext;c.right=c.top=ext;c.updateProjectionMatrix();}}
  return {SL,tick:t=>{light();for(const q of ticks)q(t);},active:v=>{sun.visible=v;}};
}
