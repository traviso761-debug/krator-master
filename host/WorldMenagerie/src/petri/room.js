// ---------- the study round the desk ----------
// A bookcase to the left of the window, a framed chart of the dishes (drawn from the islands themselves) and a clock that
// keeps the real time to the right of it, a rug under the desk, a skirting board, and a potted palm on the sill.
// Everything is in the islands' metres: 1 mm is 13.3 m.
import {DISHES} from './islands.js';
import {MM} from './desk.js';
import {mkRng} from '../core/rng.js';
const TAU=Math.PI*2;

export function room(api,D){const {THREE,scene,seed,animHooks}=api,R=D.room,CX=D.CX,pick=D.pick,FL=R.FLOOR_Y;
 const out={};
 // the skirting board round the walls
 {const m=new THREE.MeshStandardMaterial({color:0xe4ddcf,roughness:.5}),h=120*MM,t=18*MM;
  for(const [w,x,z,ry] of [[R.RX1-R.RX0,(R.RX0+R.RX1)/2,R.RZ0+t/2,0],[R.RX1-R.RX0,(R.RX0+R.RX1)/2,R.RZ1-t/2,0],[R.RZ1-R.RZ0,R.RX0+t/2,(R.RZ0+R.RZ1)/2,Math.PI/2],[R.RZ1-R.RZ0,R.RX1-t/2,(R.RZ0+R.RZ1)/2,Math.PI/2]]){
   const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,t),m);b.position.set(x,FL+h/2,z);b.rotation.y=ry;scene.add(b);}}
 // the rug: a faded red kilim, its border and a row of lozenges
 {const c=document.createElement('canvas');c.width=1024;c.height=700;const g=c.getContext('2d'),Rr=mkRng(seed+21);
  g.fillStyle='#7a2f26';g.fillRect(0,0,1024,700);g.strokeStyle='#d8c39a';g.lineWidth=18;g.strokeRect(40,40,944,620);g.strokeStyle='#2c3a52';g.lineWidth=10;g.strokeRect(70,70,884,560);
  for(let k=0;k<5;k++){const x=200+k*156,y=350;g.fillStyle=k%2?'#c78a3c':'#2c3a52';g.beginPath();g.moveTo(x,y-130);g.lineTo(x+60,y);g.lineTo(x,y+130);g.lineTo(x-60,y);g.fill();
   g.fillStyle='#d8c39a';g.beginPath();g.moveTo(x,y-50);g.lineTo(x+24,y);g.lineTo(x,y+50);g.lineTo(x-24,y);g.fill();}
  for(let k=0;k<26000;k++){g.fillStyle=`rgba(${Rr()<.5?0:255},${Rr()<.5?0:240},${Rr()<.5?0:220},.05)`;g.fillRect(Rr()*1024,Rr()*700,2,1);}     // the weave
  const t=new THREE.CanvasTexture(c);t.anisotropy=8;
  const rug=new THREE.Mesh(new THREE.PlaneGeometry(2200*MM,1500*MM),new THREE.MeshStandardMaterial({map:t,roughness:1}));rug.rotation.x=-Math.PI/2;rug.position.set(CX,FL+8,D.CZ+2000);rug.receiveShadow=true;scene.add(rug);
  pick(rug,'The rug',['A kilim, red faded to brick where the window\'s sun reaches it.']);}

 // the bookcase: five shelves of books, binders and a few jars, against the window wall on the left
 {const W=720*MM,H=1900*MM,Dp=300*MM,x0=CX-25000+W/2+200,z0=R.RZ0+Dp/2+40,G=new THREE.Group(),Rb=mkRng(seed+31);
  const wood=new THREE.MeshStandardMaterial({color:0x4a2e1c,roughness:.6}),T=20*MM;
  const add=(w,h,d,x,y,z,m)=>{const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);b.position.set(x,y,z);b.castShadow=b.receiveShadow=true;G.add(b);return b;};
  add(T,H,Dp,-W/2+T/2,H/2,0,wood);add(T,H,Dp,W/2-T/2,H/2,0,wood);add(W,T,Dp,0,H-T/2,0,wood);add(W,H,T,0,H/2,-Dp/2+T/2,wood);
  const shelves=5,sh=(H-T)/shelves,cols=[0x7a2a22,0x23405e,0x2e5a3a,0x8a6a2a,0x5a3a5e,0x1e1e22,0x9a8a6a,0x6a1e1e,0x3a5a6a,0xc8b890,0x40302a];
  const bookGeo=new THREE.BoxGeometry(1,1,1),books=[],bm=new THREE.MeshStandardMaterial({roughness:.75});
  for(let s=0;s<shelves;s++){const y=s*sh;add(W-2*T,T,Dp-T,0,y+T/2,T/2,wood);
   let x=-W/2+T+40;while(x<W/2-T-300){const bw=(18+Rb()*38)*MM,bh=(sh-T)*(.62+Rb()*.3),bd=Dp*(.6+Rb()*.3);
    if(Rb()<.06){x+=bw*2;continue;}                                                    // a gap
    const lean=x>W/2-T-1500&&Rb()<.5?.25:0;
    books.push({x:x+bw/2+(lean?bh*.12:0),y:y+T+bh/2-(lean?bh*.03:0),z:Dp/2-bd/2-30,w:bw,h:bh,d:bd,lean,c:cols[(Rb()*cols.length)|0]});x+=bw+(lean?bh*.25:6);}}
  const im=new THREE.InstancedMesh(bookGeo,bm,books.length),M=new THREE.Matrix4(),q=new THREE.Quaternion(),c=new THREE.Color();
  books.forEach((b,i)=>{q.setFromEuler(new THREE.Euler(0,0,-b.lean));M.compose(new THREE.Vector3(b.x,b.y,b.z),q,new THREE.Vector3(b.w,b.h,b.d));im.setMatrixAt(i,M);
   c.setHex(b.c).multiplyScalar(.75+.4*Rb());im.setColorAt(i,c);});
  im.castShadow=im.receiveShadow=true;G.add(im);
  // jars of specimens and sand on the top shelf
  const jm=new THREE.MeshStandardMaterial({color:0xf0f4f0,transparent:true,opacity:.35,roughness:.05}),fill=[0xd8c8a0,0x3a6a4a,0x2a4a6a];
  for(let k=0;k<3;k++){const jx=-W/2+1500+k*1900,jy=(shelves-1)*sh+T;const j=new THREE.Mesh(new THREE.CylinderGeometry(700,700,2600,24),jm);j.position.set(jx,jy+1300,0);G.add(j);
   const f=new THREE.Mesh(new THREE.CylinderGeometry(660,660,1200+k*300,24),new THREE.MeshStandardMaterial({color:fill[k],roughness:.9}));f.position.set(jx,jy+600+k*150,0);G.add(f);
   const lidm=new THREE.Mesh(new THREE.CylinderGeometry(730,730,300,24),new THREE.MeshStandardMaterial({color:0x2a2a2a,metalness:.6,roughness:.4}));lidm.position.set(jx,jy+2750,0);G.add(lidm);}
  G.position.set(x0,FL,z0);scene.add(G);G.traverse(o=>{if(o.isMesh)pick(o,'The bookcase',['Field guides, reef surveys, a run of bound journals, and jars of sand, soil and seawater from the real thing.']);});}

 // the chart: a survey of the dishes on the desk, drawn from their ground
 {const cw=768,ch=432,c=document.createElement('canvas');c.width=cw;c.height=ch;const g=c.getContext('2d');
  g.fillStyle='#efe5cc';g.fillRect(0,0,cw,ch);
  const X0=-5000,X1=5600,Z0=-3000,Z1=2500,sx=(cw-60)/(X1-X0),sz=(ch-80)/(Z1-Z0),s=Math.min(sx,sz),ox=30+((cw-60)-(X1-X0)*s)/2,oz=55;
  const img=g.createImageData(cw,ch),px=img.data;
  for(let j=0;j<ch;j++)for(let i=0;i<cw;i++){const x=X0+(i-ox)/s,z=Z0+(j-oz)/s,k0=(j*cw+i)*4;px[k0]=239;px[k0+1]=229;px[k0+2]=204;px[k0+3]=255;
   for(const d of DISHES){const dx=x-d.x,dz=z-d.z;if(dx*dx+dz*dz>d.R*d.R)continue;const h=d.ground.height(dx,dz),k=(j*cw+i)*4;
    let r,gg,b;if(h<0){const t=Math.min(1,-h/30);r=170-120*t;gg=210-110*t;b=215-60*t;}else if(h<2){r=220;gg=205;b=160;}else{const t=Math.min(1,h/120);r=110+90*t;gg=140+40*t;b=80+60*t;}
    if(d.volcanic&&h>0&&d.ground.bare(dx,dz,h,d.isles[0]))r=gg=b=90;
    px[k]=r;px[k+1]=gg;px[k+2]=b;break;}}
  g.putImageData(img,0,0);
  g.strokeStyle='rgba(60,40,20,.5)';g.lineWidth=1;for(const d of DISHES){g.beginPath();g.arc(ox+(d.x-X0)*s,oz+(d.z-Z0)*s,d.R*s,0,TAU);g.stroke();
   g.fillStyle='#3a2a1a';g.font='11px Georgia,serif';g.fillText(d.label[0],ox+(d.x-X0)*s-18,oz+(d.z-Z0)*s+d.R*s+12);}
  g.fillStyle='#3a2a1a';g.font='bold 22px Georgia,serif';g.fillText('THE CULTURES',30,34);g.font='italic 14px Georgia,serif';g.fillText('a survey of the dishes, 1 mm to 13.3 m',200,34);
  g.strokeStyle='#3a2a1a';g.lineWidth=2;g.strokeRect(6,6,cw-12,ch-12);
  const t=new THREE.CanvasTexture(c);t.anisotropy=8;
  const W=600*MM,H=W*ch/cw,x=CX+19500,y=D.win.Y,z=R.RZ0;
  const frame=new THREE.Mesh(new THREE.BoxGeometry(W+700,H+700,300),new THREE.MeshStandardMaterial({color:0x1e1610,roughness:.4}));frame.position.set(x,y,z+150);frame.castShadow=true;scene.add(frame);
  const p=new THREE.Mesh(new THREE.PlaneGeometry(W,H),new THREE.MeshStandardMaterial({map:t,roughness:.8}));p.position.set(x,y,z+310);scene.add(p);
  const gl=new THREE.Mesh(new THREE.PlaneGeometry(W,H),new THREE.MeshStandardMaterial({color:0xffffff,transparent:true,opacity:.06,roughness:.02,envMapIntensity:1.5}));gl.position.set(x,y,z+330);scene.add(gl);
  for(const m of [frame,p,gl])pick(m,'The chart',['A survey of the dishes on this desk, drawn from the islands themselves: the reefs, the shallows, the land, the ash.']);}

 // the clock: it keeps the real time
 {const S=512,c=document.createElement('canvas');c.width=c.height=S;const g=c.getContext('2d');
  g.fillStyle='#f6f1e4';g.beginPath();g.arc(S/2,S/2,S/2,0,TAU);g.fill();g.fillStyle='#1e1a16';
  for(let k=0;k<60;k++){const a=k/60*TAU,r0=k%5?S*.44:S*.4;g.save();g.translate(S/2,S/2);g.rotate(a);g.fillRect(-(k%5?1.5:4),-S*.46,k%5?3:8,S*.46-r0);g.restore();}
  g.font='bold 40px Georgia,serif';g.textAlign='center';g.textBaseline='middle';for(let k=1;k<=12;k++){const a=k/12*TAU;g.fillText(String(k),S/2+Math.sin(a)*S*.33,S/2-Math.cos(a)*S*.33);}
  const t=new THREE.CanvasTexture(c),G=new THREE.Group(),r=150*MM;
  const face=new THREE.Mesh(new THREE.CircleGeometry(r,48),new THREE.MeshStandardMaterial({map:t,roughness:.6}));G.add(face);
  const rim=new THREE.Mesh(new THREE.TorusGeometry(r,10*MM,10,64),new THREE.MeshStandardMaterial({color:0x2a2420,metalness:.5,roughness:.35}));G.add(rim);
  const hm=new THREE.MeshStandardMaterial({color:0x111111}),hand=(l,w,zz)=>{const g2=new THREE.BoxGeometry(w,l,40);g2.translate(0,l/2-l*.1,0);const m=new THREE.Mesh(g2,hm);m.position.z=zz;G.add(m);return m;};
  const hh=hand(r*.55,9*MM,60),mh=hand(r*.82,6*MM,120),sh=hand(r*.88,2*MM,180);sh.material=new THREE.MeshStandardMaterial({color:0xa02020});
  G.position.set(CX+19500,D.win.Y+(600*MM*432/768)/2+250*MM,R.RZ0+80);scene.add(G);
  animHooks.push(()=>{const d=new Date(),s=d.getSeconds()+d.getMilliseconds()/1000,m=d.getMinutes()+s/60,h=(d.getHours()%12)+m/60;
   sh.rotation.z=-s/60*TAU;mh.rotation.z=-m/60*TAU;hh.rotation.z=-h/12*TAU;});
  G.traverse(o=>{if(o.isMesh)pick(o,'The clock',['It keeps the real time: the time where you are.']);});}

 // a potted palm on the window sill, a real one, for scale
 {const G=new THREE.Group(),pot=new THREE.Mesh(new THREE.CylinderGeometry(70*MM,52*MM,120*MM,24),new THREE.MeshStandardMaterial({color:0xa4532e,roughness:.85}));pot.position.y=60*MM;G.add(pot);
  const soil=new THREE.Mesh(new THREE.CircleGeometry(66*MM,24),new THREE.MeshStandardMaterial({color:0x2a1e14,roughness:1}));soil.rotation.x=-Math.PI/2;soil.position.y=115*MM;G.add(soil);
  const lm=new THREE.MeshStandardMaterial({color:0x3e6a2c,roughness:.7,side:THREE.DoubleSide}),Rp=mkRng(seed+41);
  for(let k=0;k<9;k++){const a=k/9*TAU+Rp()*.3,len=(220+Rp()*160)*MM;const st=new THREE.Mesh(new THREE.CylinderGeometry(2*MM,3*MM,len,4),lm);
   const tilt=.35+Rp()*.45;st.position.set(Math.cos(a)*Math.sin(tilt)*len/2,115*MM+Math.cos(tilt)*len/2,Math.sin(a)*Math.sin(tilt)*len/2);st.rotation.set(Math.sin(a)*tilt,0,-Math.cos(a)*tilt);G.add(st);
   const lf=new THREE.PlaneGeometry(len*.7,60*MM,6,1),p=lf.attributes.position;for(let i=0;i<p.count;i++){const u=p.getX(i)/(len*.7)+.5;p.setY(i,p.getY(i)*Math.sin(u*Math.PI));p.setZ(i,-u*u*len*.25);}lf.computeVertexNormals();
   const leaf=new THREE.Mesh(lf,lm);const tip=new THREE.Vector3(Math.cos(a)*Math.sin(tilt)*len,115*MM+Math.cos(tilt)*len,Math.sin(a)*Math.sin(tilt)*len);
   leaf.position.copy(tip).multiplyScalar(.75).setY(tip.y*.85);leaf.rotation.set(-Math.PI/2+.4,-a,0);G.add(leaf);}
  G.position.set(CX+7000,D.sillY,R.RZ0+1200);G.traverse(o=>{if(o.isMesh){o.castShadow=true;pick(o,'A potted palm',['A real one, on the sill, about 40 cm tall. Put in a dish, it would stand five kilometres high.']);}});scene.add(G);}
 return out;}
