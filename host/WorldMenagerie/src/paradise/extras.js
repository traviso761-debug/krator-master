// Paradise: the hundred things (README, "/paradise", the list). The town's street furniture and its life (traffic
// lights, crossings, signs, hydrants, parked cars, the bus, the people and their umbrellas, the vans and the plows),
// the yards (mailboxes, fences, pools, flowers, hedges), the places (courts, playground, ballfield, fountains, the
// police station), the lake's boats and ducks, the seasons' touches (lights in winter, pumpkins in autumn), the birds;
// outside, the forest and the boulders on the slopes, the airfield's fuel farm, helicopter, fire station, radar,
// fence and windsock, a truck on the valley road. What moves is in tick(t, dt, s).
import {A,B,ZC,TC,LAKE,XP,PORTAL,rho,floorY,mountH,ss,hash2,fbm} from './shape.js';
import {floorMeshY} from './rock.js';
import {makeKits} from '../silo/kit.js';

// the helpers both lists' modules share: the kit, floor heights, points, paths along the streets, vehicles
export function tools(P,TW){
  const {THREE,root,reg,card,pick,R,U,weather}=P,{kit}=makeKits(THREE),K=kit(),G=K.G;
  const fy=(x,z)=>floorMeshY(x,z);
  const box=(col,x,y,z,sx,sy,sz,o={},key='e')=>K.add(key,G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz},o));
  const cyl=(col,x,y,z,r,h,key='e',geo=G.cyl)=>K.add(key,geo,col,x,y+h/2,z,{sx:r,sy:h,sz:r});
  const glowB=(col,x,y,z,sx,sy,sz)=>K.add('g',G.box,col,x,y,z,{sx,sy,sz});
  const free=TW.free,mark=TW.mark,streets=TW.streets,movers=[],tickers=[];
  const ptsMat=(size,col,opts={})=>reg(new THREE.PointsMaterial(Object.assign({map:TW.soft,size,color:col,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending},opts)));
  const points=(arr,mat,cols)=>{const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(arr,3));if(cols)g.setAttribute('color',new THREE.Float32BufferAttribute(cols,3));
    const o=new THREE.Points(g,mat);o.userData.noWire=true;o.frustumCulled=false;root.add(o);return o;};
  // a path along a polyline, with its length and the floor's height sampled every 4 m
  const path=(pts,off=0)=>{const q=[];for(let i=0;i<pts.length-1;i++){const [ax,az]=pts[i],[bx,bz]=pts[i+1],L=Math.hypot(bx-ax,bz-az),n=Math.max(1,Math.ceil(L/4)),nx=-(bz-az)/L,nz=(bx-ax)/L;
      for(let k=0;k<n;k++){const x=ax+(bx-ax)*k/n+nx*off,z=az+(bz-az)*k/n+nz*off;q.push([x,fy(x,z),z]);}}
    const l=pts[pts.length-1],m=pts[pts.length-2],L=Math.hypot(l[0]-m[0],l[1]-m[1])||1,x=l[0]-(l[1]-m[1])/L*off,z=l[1]+(l[0]-m[0])/L*off;q.push([x,fy(x,z),z]);
    const cum=[0];for(let i=1;i<q.length;i++)cum.push(cum[i-1]+Math.hypot(q[i][0]-q[i-1][0],q[i][2]-q[i-1][2]));return {q,cum,L:cum[cum.length-1]};};
  const at=(p,s,o)=>{s=Math.max(0,Math.min(p.L-1e-3,s));let lo=0,hi=p.cum.length-1;while(hi-lo>1){const m=(lo+hi)>>1;if(p.cum[m]<=s)lo=m;else hi=m;}
    const f=(s-p.cum[lo])/Math.max(1e-6,p.cum[hi]-p.cum[lo]),a=p.q[lo],b=p.q[hi];o.x=a[0]+(b[0]-a[0])*f;o.y=a[1]+(b[1]-a[1])*f;o.z=a[2]+(b[2]-a[2])*f;o.h=Math.atan2(b[2]-a[2],b[0]-a[0]);return o;};
  const veh=(col,len,h,w,p,v,lane,when)=>{const g=new THREE.Group(),b=new THREE.Mesh(new THREE.BoxGeometry(len,h,w),reg(new THREE.MeshLambertMaterial({color:col})));b.position.y=h/2+0.3;g.add(b);
    const hl=new THREE.Mesh(new THREE.BoxGeometry(0.1,0.5,w*0.8),HL);hl.position.set(len/2+0.05,h*0.35+0.3,0);g.add(hl);
    const win=new THREE.Mesh(new THREE.BoxGeometry(len*0.9,h*0.3,w+0.02),reg(new THREE.MeshLambertMaterial({color:0x1a2228})));win.position.y=h*0.72+0.3;g.add(win);root.add(g);
    const PA=path(p.pts,lane),o={};let s=hash2(len,v)*PA.L,dir=1;
    movers.push((t,dt,st)=>{const on=when(st);g.visible=on;if(!on)return;s+=v*dt*dir;if(s>PA.L){s=PA.L;dir=-1;}if(s<0){s=0;dir=1;}at(PA,s,o);g.position.set(o.x,o.y,o.z);g.rotation.y=-o.h+(dir<0?Math.PI:0);});return g;};
  const finish=(K,each)=>{const b=K.build(),M={e:reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:0.8,wet:0.6})),g:reg(new THREE.MeshBasicMaterial({vertexColors:true})),
      w:reg(new THREE.MeshPhongMaterial({vertexColors:true,shininess:60,transparent:true,opacity:0.85})),glass:reg(new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.35})),
      flag:reg(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}))};
    for(const [k,g] of Object.entries(b)){const m=new THREE.Mesh(g,M[k]||M.e);root.add(m);if(each)each(k,m);}};
  const HL=reg(new THREE.MeshBasicMaterial({color:0xfff4d0,transparent:true,opacity:0}));
  tickers.push((t,dt,st)=>{HL.opacity=st.night;});
  return {THREE,root,reg,card,pick,R,U,weather,kit,K,G,fy,box,cyl,glowB,free,mark,streets,movers,tickers,ptsMat,points,path,at,veh,finish};}

export function extras(P,TW){
  const T=tools(P,TW),{THREE,root,reg,card,pick,R,U,weather,kit,K,G,fy,box,cyl,glowB,free,mark,streets,movers,tickers,ptsMat,points,path,at,veh,finish}=T,out={};
  const MAIN=streets.find(s=>s.w===20),RING=streets.find(s=>s.w===11&&s.pts.length>150);
  // the grid's crossings: where a north-south street meets an east-west one
  const ew=streets.filter(s=>s.w===12&&s.pts.length>2&&Math.abs(s.pts[0][1]-s.pts[s.pts.length-1][1])<1),ns=streets.filter(s=>s.w===12&&s.pts.length>2&&Math.abs(s.pts[0][0]-s.pts[s.pts.length-1][0])<1);
  const on=(s,x,z)=>s.pts.some(p=>Math.abs(p[0]-x)<6&&Math.abs(p[1]-z)<6);
  const X=[];for(const a of ew)for(const b of ns){const x=b.pts[0][0],z=a.pts[0][1];if(on(a,x,z)&&on(b,x,z))X.push([x,z]);}
  const MX=ns.map(b=>b.pts[0][0]).filter((x,i,a)=>a.indexOf(x)===i&&MAIN.pts.some(p=>Math.abs(p[0]-x)<60)&&ns.some(b=>b.pts[0][0]===x&&on(b,x,-50)||on(b,x,-70)));

  // ===== 1, 2: traffic lights and crossings on Main Street =====
  const TL=[];for(const x of MX){const y=fy(x,-60);
    for(const [dx,dz] of [[-9,-13],[9,13]]){cyl(0x3a3c3e,x+dx,y,-60+dz,0.12,5.6);box(0x3a3c3e,x+dx-Math.sign(dx)*2.5,y+5.4,-60+dz,5,0.15,0.15);box(0x2a2c2e,x+dx-Math.sign(dx)*4.6,y+4.3,-60+dz,0.4,1.2,0.4);
      TL.push([x+dx-Math.sign(dx)*4.6,y+4.75,-60+dz-Math.sign(dz)*0.22,0]);TL.push([x+dx+Math.sign(dz)*0.3,y+3.2,-60+dz-Math.sign(dx)*0.25*0,1]);}
    for(const sx of [-1,1])for(let k=-4;k<=4;k++)box(0xe8e8e0,x+sx*8,y+0.21,-60+k*2.1,2.6,0.03,1.0);                    // across Main Street
    for(const sz of [-1,1])for(let k=-2;k<=2;k++)box(0xe8e8e0,x+k*2.2,y+0.21,-60+sz*12.5,1.0,0.03,2.6);}
  {const g=new THREE.SphereGeometry(0.22,8,6),m=new THREE.InstancedMesh(g,reg(new THREE.MeshBasicMaterial()),TL.length),m4=new THREE.Matrix4(),c=new THREE.Color();
    TL.forEach((p,i)=>{m.setMatrixAt(i,m4.makeTranslation(p[0],p[1],p[2]));m.setColorAt(i,c.set(0x30ff60));});root.add(m);
    tickers.push(t=>{const ph=(t%40)/40;TL.forEach((p,i)=>{const main=p[3]===0,green=main?ph<0.5:ph>0.58&&ph<0.92,amber=main?ph>=0.5&&ph<0.58:ph>=0.92;m.setColorAt(i,c.set(green?0x30ff60:amber?0xffb020:0xff2a1a));});m.instanceColor.needsUpdate=true;});}
  // ===== 17, 18, 7, 19: street signs, stop signs, hydrants, utility boxes at the grid's crossings =====
  X.forEach(([x,z],i)=>{const y=fy(x+8.5,z+8.5);cyl(0x6a6c6e,x+8.5,y,z+8.5,0.05,3.2);box(0x1a6a3a,x+8.5,y+3.0,z+8.5,1.6,0.3,0.05);box(0x1a6a3a,x+8.5,y+2.7,z+8.5,0.05,0.3,1.6);
    cyl(0x6a6c6e,x-8.5,fy(x-8.5,z-8.5),z-8.5,0.05,2.4);K.add('e',G.cyl,0xc8201a,x-8.5,fy(x-8.5,z-8.5)+2.4,z-8.42,{sx:0.42,sy:0.05,sz:0.42,rx:Math.PI/2});
    cyl(0xc8201a,x+8,fy(x+8,z-8.5),z-8.5,0.2,0.8);K.add('e',G.sph4,0xc8201a,x+8,fy(x+8,z-8.5)+0.8,z-8.5,{sx:0.2,sy:0.15,sz:0.2});
    if(i%3===0)box(0x3a5a3a,x-8.6,fy(x-8.6,z+8.6),z+8.6,1.0,1.3,0.6);});
  // ===== 3, 31: parked cars and benches along Main Street =====
  {const PC=[];for(let x=-730;x<300;x+=6.2){if(MX.some(m=>Math.abs(m-x)<14)||Math.abs(x+200)<30)continue;for(const s of [-1,1])if(hash2(x,s*7)>0.35)PC.push([x,-60+s*8.2]);}
    const KC=kit();KC.add('c',G.box,0xffffff,0,0.75,0,{sx:4.4,sy:1,sz:1.9});KC.add('c',G.box,0xffffff,-0.2,1.55,0,{sx:2.4,sy:0.75,sz:1.7});
    const m=new THREE.InstancedMesh(KC.build().c,reg(new THREE.MeshLambertMaterial()),PC.length),m4=new THREE.Matrix4(),c=new THREE.Color(),CC=[0xd8d8d8,0x2a2c30,0x8a1a1a,0x2a4a7a,0x6a6a6a,0xc8c0a8,0x1a4a3a];
    PC.forEach((p,i)=>{m.setMatrixAt(i,m4.makeTranslation(p[0],fy(p[0],p[1])+0.2,p[1]));m.setColorAt(i,c.set(CC[i%CC.length]));});m.userData.info=card('cars');pick.push(m);root.add(m);
    for(let x=-720;x<300;x+=26)for(const s of [-1,1]){const z=-60+s*11.5,y=fy(x,z);box(0x6a4a2a,x,y+0.45,z,2,0.08,0.5);box(0x6a4a2a,x,y+0.7,z+s*0.25,2,0.5,0.06);box(0x2a2c2e,x,y,z,1.8,0.45,0.4);}}
  // ===== 27: string lights over Main Street's walks at night =====
  {const a=[];for(let x=-720;x<300;x+=2.2)for(const s of [-1,1])a.push(x,fy(x,-60+s*11)+4.6-0.5*Math.sin(((x%11)/11)*Math.PI),-60+s*11);
    const m=ptsMat(1.6,0xffd890);points(a,m);tickers.push((t,dt,st)=>{m.opacity=st.night*(1-ss(23,24,st.hour))+st.night*(st.hour<6?0:0);});}

  // ===== 8, 9, 10, 20, 21, 25, 26: the yards: mailboxes, fences, pools, flowers, hedges; winter lights, autumn pumpkins =====
  const XL=[],XC=[],PK=[];
  {const loc=(r,lx,lz)=>{const c=Math.cos(r[6]),s=Math.sin(r[6]);return [r[0]+lx*c+lz*s,r[1]-lx*s+lz*c];};
    const put=(r,col,lx,y,lz,sx,sy,sz,key='e')=>{const [x,z]=loc(r,lx,lz);K.add(key,G.box,col,x,y+sy/2,z,{sx,sy,sz,ry:r[6]});};
    TW.H.forEach((r,i)=>{if(!r[7])return;const [w,d]=[r[2],r[3]],y=fy(r[0],r[1]),h=hash2(r[0]*0.37,r[1]*0.53);
      put(r,0x5a5c5e,-w/2+3.6,y,d/2+12.5,0.1,1.1,0.1);put(r,[0x2a4a7a,0x1a1a1a,0x8a2a1a][i%3],-w/2+3.6,y+1.1,d/2+12.5,0.5,0.35,0.3);
      if(h<0.3){put(r,0xf0f0ea,w*0.15,y,d/2+10.5,w*0.75,0.9,0.06);}
      if(h>0.86&&free(...loc(r,0,-d/2-8),3)){put(r,0xe8e8e4,0,y,-d/2-7,7,0.18,4.4);put(r,0x2a8ac0,0,y+0.04,-d/2-7,6.4,0.18,3.8);}
      if(h>0.3&&h<0.7)for(const s of [-1,1])put(r,[0xd84a6a,0xe8c040,0xa060d0,0xf08030][i%4],s*w*0.3,y,d/2+0.6,w*0.3,0.35,0.6,'e');
      if(h>0.55&&h<0.8){put(r,0x2a4a2a,-w/2-1.2,y,d/2+5,0.9,1.3,9);}
      const ey=y+r[4]+0.05;for(let k=0;k<=8;k++){const [x,z]=loc(r,-w/2+w*k/8,d/2+0.55);XL.push(x,ey,z);const c=[[1,0.2,0.2],[0.2,1,0.3],[0.3,0.5,1],[1,0.85,0.3]][(i+k)%4];XC.push(...c);}
      if(h<0.45){const [x,z]=loc(r,((i*0.618)%1-0.5)*w*0.45+1.2,d/2+1.6);PK.push(x,y+0.65,z);}});}
  {const m=ptsMat(2.2,0xffffff,{vertexColors:true}),o=points(XL,m,XC);const pm=reg(new THREE.MeshLambertMaterial({color:0xe07a18,emissive:0x401800}));
    const pg=new THREE.SphereGeometry(0.32,8,6);pg.scale(1,0.8,1);const pk=new THREE.InstancedMesh(pg,pm,PK.length/3),m4=new THREE.Matrix4();for(let i=0;i<PK.length/3;i++)pk.setMatrixAt(i,m4.makeTranslation(PK[i*3],PK[i*3+1]-0.15,PK[i*3+2]));root.add(pk);
    tickers.push((t,dt,st)=>{m.opacity=(st.season==='winter'?1:0)*st.night*(0.75+0.25*Math.sin(t*2));pk.visible=st.season==='autumn';});}

  // ===== 11, 12, 13, 41, 42: the courts, the playground, the ballfield's backstop and bleachers, the goals, the flags =====
  const place=k=>TW.places.find(p=>p.key===k);
  {const f=place('field');if(f){const {x,z}=f,y=fy(x,z);
      for(let k=0;k<7;k++){const a=-0.9+k*0.3+0.6;box(0x5a5c5e,x-30+Math.cos(a)*6,y,z+22+Math.sin(a)*6,0.08,4,2.2,{ry:-a});}
      for(const s of [-1,1]){for(let r=0;r<4;r++)box(0x9aa0a6,x+s*42,y+r*0.45,z-36-r*0.8,14,0.1,0.8);}
      for(const s of [-1,1]){box(0xf0f0f0,x+s*50,y,z,0.15,2.4,0.15);box(0xf0f0f0,x+s*50,y+2.3,z+3.6,0.15,0.15,7.4);box(0xf0f0f0,x+s*50,y,z+7.2,0.15,2.4,0.15);}}
    const g=place('gym');if(g){const x=g.x+34,z=g.z,y=fy(x,z);if(free(x,z,10)){box(0x8a3a2a,x,y+0.02,z,15,0.06,28);box(0xf0f0e8,x,y+0.06,z,0.1,0.02,28);for(const s of [-1,1]){cyl(0x6a6c6e,x,y,z+s*13.4,0.1,3.4);box(0xf0f0f0,x,y+3.2,z+s*13,1.8,1.1,0.05);}mark(x,z,15);}}
    const p=place('park');if(p){const x=p.x+60,z=p.z+18,y=fy(x,z);box(0xc8a060,x,y,z,16,0.08,12);
      for(const s of [-1,1])box(0xc02a20,x-4+s*1.6,y,z-2,0.12,2.6,0.12,{rz:s*0.3});box(0xc02a20,x-4,y+2.5,z-2,0.12,0.12,0.12);box(0x5a5c5e,x-4,y+2.45,z-2,3.4,0.1,0.1);
      for(const dx of [-4.8,-3.2])box(0x3a3c3e,x+dx,y+0.6,z-2,0.5,0.06,0.3);box(0x2a7ac0,x+3,y,z+2,1.2,2.2,1.2);box(0xe8c030,x+3,y+0.9,z+3.5,1,0.1,3.2,{rx:0.6});}
    for(const k of ['school','clinic','townhall']){const q=place(k);if(!q)continue;const x=q.x+(k==='townhall'?24:-20),z=q.z+30*(k==='school'?-0.8:0.6),y=fy(x,z);cyl(0xd8d8d8,x,y,z,0.1,11);
      K.add('flag',G.box,0x2a4a8a,x+1.2,y+10,z,{sx:2.2,sy:1.3,sz:0.03});}}
  // ===== 14: the fountain on the town hall's plaza =====
  const FT=[];{const x=-160,z=-79,y=fy(x,z);cyl(0xd8d0c0,x,y,z,3.2,0.6);K.add('w',G.disc,0x3a7a9a,x,y+0.55,z,{sx:2.9,sy:0.05,sz:2.9});cyl(0xd8d0c0,x,y+0.6,z,0.4,1.2);FT.push([x,y+1.8,z,4,1.8]);}
  // ===== 15, 16: the grocery's car park, its bays and its chargers =====
  {const gr=place('grocery');if(gr){const x=gr.x+58,z=gr.z,y=fy(x,z);if(free(x,z,16)){box(0x3e4042,x,y+0.03,z,34,0.06,36);
        for(let k=0;k<12;k++)box(0xe8e8e0,x-15+k*2.7,y+0.08,z-8,0.12,0.02,5.2);for(let k=0;k<12;k++)box(0xe8e8e0,x-15+k*2.7,y+0.08,z+8,0.12,0.02,5.2);
        box(0xd8d8d0,x+12,y+3.4,z+14,10,0.25,6);for(const s of [-1,1])box(0x8a8c90,x+12+s*4.5,y,z+14,0.2,3.4,0.2);for(let k=0;k<4;k++){box(0x2a2c30,x+8.5+k*2.4,y,z+16.2,0.6,1.5,0.4);glowB(0x30c0ff,x+8.5+k*2.4,y+1.2,z+16,0.3,0.2,0.05);}
        mark(x,z,18);}}}
  // ===== 28, 29, 30: school buses, the police station and its cars' lights, the ambulance =====
  const BLINK=[];
  {const s=place('school');if(s){for(let k=0;k<4;k++)box(0xe8b818,s.x-30+k*4,fy(s.x,s.z+30),s.z+30,3,3,11);}
    let ps=null;for(const [x,z] of [[300,-100],[380,-100],[300,-20],[-640,-100]])if(free(x,z,18)){ps=[x,z];break;}
    if(ps){const [x,z]=ps,y=fy(x,z);box(0xb8b0a0,x,y,z,30,7,20);box(0x2a3a5a,x,y+7,z,30.6,0.6,20.6);box(0x2a3a5a,x,y+4.8,z+10.05,10,1,0.1);mark(x,z,18);TW.places.push({key:'police',x,y,z,h:7});
      for(let k=0;k<2;k++){const cx=x-8+k*6,cz=z+15;box(0xf0f0f0,cx,y+0.2,cz,1.9,1,4.4);box(0x1a1a1a,cx,y+1.2,cz,1.7,0.7,2.4);BLINK.push([cx-0.4,y+1.75,cz,0],[cx+0.4,y+1.75,cz,1]);}}
    const c=place('clinic');if(c){const x=c.x+34,z=c.z+10,y=fy(x,z);box(0xf0f0ea,x,y+0.2,z,2.2,2.6,6);box(0xd82a1a,x,y+1.6,z,2.24,0.3,6.04);BLINK.push([x,y+2.95,z+2,0],[x,y+2.95,z-2,1]);}}
  {const a=[],cl=[];BLINK.forEach(b=>{a.push(b[0],b[1],b[2]);cl.push(...(b[3]?[0.2,0.3,1]:[1,0.15,0.1]));});const m=ptsMat(2.4,0xffffff,{vertexColors:true}),o=points(a,m,cl);
    tickers.push(t=>{m.opacity=0.2+0.8*(Math.sin(t*9)>0?1:0);});}
  // ===== 22, 23, 24, 40: the lake: rowboats going round, ducks, the jet in the middle, the dock's lamps =====
  {const ly=LAKE.y+0.25,bm=reg(new THREE.MeshLambertMaterial({color:0x8a5a3a})),dm=reg(new THREE.MeshLambertMaterial({color:0x5a4a3a}));
    for(let i=0;i<5;i++){const b=new THREE.Group(),h=new THREE.Mesh(new THREE.BoxGeometry(4,0.6,1.5),bm);b.add(h);const p=new THREE.Mesh(new THREE.BoxGeometry(0.4,0.9,0.4),reg(new THREE.MeshLambertMaterial({color:[0xc83a2a,0x2a5a9a,0xe8c040][i%3]})));p.position.y=0.7;b.add(p);
      root.add(b);const r0=0.45+0.12*i,ph=i*1.7,v=0.006+0.002*i;movers.push((t,dt,st)=>{b.visible=st.season!=='winter';const a=t*v+ph;b.position.set(LAKE.x+Math.cos(a)*LAKE.a*r0,ly,LAKE.z+Math.sin(a)*LAKE.b*r0);b.rotation.y=-a-Math.PI/2;});}
    const D=[];for(let i=0;i<14;i++)D.push([LAKE.x-80+(i%7)*7,LAKE.z+60+Math.floor(i/7)*5]);const dg=new THREE.SphereGeometry(0.25,6,4);dg.scale(1.4,0.8,1);const dk=new THREE.InstancedMesh(dg,dm,D.length),m4=new THREE.Matrix4();root.add(dk);
    movers.push((t,dt,st)=>{dk.visible=st.season!=='winter';D.forEach((d,i)=>{const a=t*0.05+i*0.45;dk.setMatrixAt(i,m4.makeTranslation(d[0]+Math.cos(a)*6,ly-0.05,d[1]+Math.sin(a*1.3)*4));});dk.instanceMatrix.needsUpdate=true;});
    FT.push([LAKE.x+40,ly,LAKE.z-10,10,6]);
    const dl=[];for(let k=0;k<6;k++){const s=k/5;dl.push(LAKE.x-120+Math.sin(0.5)*(s-0.5)*34,ly+1.6,LAKE.z-100+Math.cos(0.5)*(s-0.5)*34);}const m=ptsMat(2.2,0xffd890);points(dl,m);tickers.push((t,dt,st)=>{m.opacity=st.night;});}
  // the fountains' spray: points thrown up and falling back
  {const N=400,a=new Float32Array(FT.length*N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));const m=reg(new THREE.PointsMaterial({color:0xe8f4ff,size:0.35,transparent:true,opacity:0.75,depthWrite:false}));
    const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    movers.push(t=>{FT.forEach(([x,y,z,hh,rr],j)=>{for(let i=0;i<N;i++){const s=(i*0.618)%1,f=(t*0.5+s)%1,ang=i*2.39996,r=rr*0.25*f;a.set([x+Math.cos(ang)*r,y+4*hh*f*(1-f),z+Math.sin(ang)*r],(j*N+i)*3);}});g.attributes.position.needsUpdate=true;});}

  // ===== 4, 32, 33, 34, 35: the bus on the ring road and its shelters; vans, the garbage truck, the plows =====
  if(RING){veh(0x2a6aa0,12,3,2.6,RING,9,2.8,()=>true);veh(0x2a6aa0,12,3,2.6,RING,9,-2.8,()=>true);
    for(let i=0;i<8;i++){const p=RING.pts[i*25],q=RING.pts[i*25+1],L=Math.hypot(q[0]-p[0],q[1]-p[1]),x=p[0]-(q[1]-p[1])/L*9,z=p[1]+(q[0]-p[0])/L*9,y=fy(x,z),ry=-Math.atan2(q[1]-p[1],q[0]-p[0]);
      K.add('e',G.box,0x3a3c3e,x,y+2.6,z,{sx:4,sy:0.12,sz:1.6,ry});K.add('glass',G.box,0x8ab0c8,x,y+1.3,z,{sx:4,sy:2.5,sz:0.05,ry});}}
  if(MAIN){veh(0xf0f0ea,6,2.6,2.2,MAIN,8,3,st=>st.hour>6&&st.hour<19);veh(0x8a5a2a,6,2.6,2.2,MAIN,7,-3,st=>st.hour>7&&st.hour<18);
    veh(0x3a7a3a,8,3.2,2.5,MAIN,5,3,st=>st.hour>5&&st.hour<9);
    for(const [p,l] of [[MAIN,-3],[RING,2.8],[RING,-2.8]])if(p){const g=veh(0xe87a18,7,2.8,2.6,p,7,l,st=>st.snow>0.15);const bl=new THREE.Mesh(new THREE.BoxGeometry(0.6,1,3.4),reg(new THREE.MeshLambertMaterial({color:0x5a5c5e})));bl.position.set(4,0.6,0);bl.rotation.y=0.3;g.add(bl);}}
  // ===== 5, 6: the people on the walks; umbrellas in the rain =====
  {const N=520,walks=streets.filter(s=>s.pts.length>3),PE=[];for(let i=0;i<N;i++){const st=walks[Math.floor(R()*walks.length)],side=R()<0.5?-1:1;PE.push({p:path(st.pts,side*(st.w/2+1.3+R()*1.6)),s:0,v:(1+R()*0.6)*(R()<0.5?-1:1),wake:5+R()*4,home:19+R()*4,o:{}});PE[i].s=R()*PE[i].p.L;}
    const KP=kit();KP.add('p',G.box,0xffffff,0,0.45,0,{sx:0.32,sy:0.9,sz:0.24});KP.add('p',G.box,0xffffff,0,1.15,0,{sx:0.42,sy:0.6,sz:0.28});KP.add('p',G.sph4,0xe8c8a8,0,1.6,0,{sx:0.13,sy:0.15,sz:0.13});
    const pm=new THREE.InstancedMesh(KP.build().p,reg(new THREE.MeshLambertMaterial({vertexColors:true})),N),ug=new THREE.ConeGeometry(0.6,0.35,8),um=new THREE.InstancedMesh(ug,reg(new THREE.MeshLambertMaterial()),N);
    const c=new THREE.Color(),SH=[0x2a4a7a,0xa83a2a,0x3a6a3a,0xd8c8a8,0x2a2c30,0x8a6a9a,0xe8e0d0,0xc8901a];for(let i=0;i<N;i++){pm.setColorAt(i,c.set(SH[i%SH.length]));um.setColorAt(i,c.set([0x1a1a1a,0xc02a20,0x2a5a9a,0xe8c040][i%4]));}
    pm.userData.info=card('people');pick.push(pm);root.add(pm);root.add(um);const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),one=new THREE.Vector3(1,1,1),zero=new THREE.Vector3(0,0,0);
    let cnt=0;movers.push((t,dt,st)=>{cnt=0;const rain=st.rain>0.2;PE.forEach((k,i)=>{const outside=st.hour>k.wake&&st.hour<k.home&&!(st.rain>0.6&&i%3);
        if(!outside){pm.setMatrixAt(i,m4.makeScale(0,0,0));um.setMatrixAt(i,m4);return;}cnt++;k.s+=k.v*dt;if(k.s>k.p.L||k.s<0){k.v=-k.v;k.s=Math.max(0,Math.min(k.p.L,k.s));}at(k.p,k.s,k.o);
        e.set(0,-k.o.h+(k.v<0?Math.PI:0),0);q.setFromEuler(e);m4.compose(v.set(k.o.x,k.o.y+0.15+Math.abs(Math.sin(t*7+i))*0.04,k.o.z),q,one);pm.setMatrixAt(i,m4);
        m4.compose(v.set(k.o.x,k.o.y+2.05,k.o.z),q,rain?one:zero);um.setMatrixAt(i,m4);});pm.instanceMatrix.needsUpdate=true;um.instanceMatrix.needsUpdate=true;out.out=cnt;});}

  // ===== 36: birds, flocks wheeling over the town by day =====
  {const N=180,a=new Float32Array(N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));const m=reg(new THREE.PointsMaterial({color:0x1a1a1a,size:0.9,transparent:true}));
    const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    movers.push((t,dt,st)=>{o.visible=st.day>0.3&&st.rain<0.3&&st.snow<0.3;if(!o.visible)return;for(let i=0;i<N;i++){const f=i%3,cx=[-300,200,-600][f],cz=[-150,120,250][f],r=60+20*Math.sin(t*0.2+f),ang=t*(0.12+0.03*f)+i*0.05;
        a.set([cx+Math.cos(ang)*r+Math.sin(i*1.7)*8,60+f*20+Math.sin(t+i)*4,cz+Math.sin(ang)*r*0.7+Math.cos(i*2.3)*8],i*3);}g.attributes.position.needsUpdate=true;});}
  // ===== 37, 39: mist off the lake at dawn; the lawn sprinklers before seven =====
  {const N=600,a=[];for(let i=0;i<N;i++){const ang=R()*6.283,r=Math.sqrt(R());a.push(LAKE.x+Math.cos(ang)*LAKE.a*r,LAKE.y+0.5+R()*6,LAKE.z+Math.sin(ang)*LAKE.b*r);}
    const m=reg(new THREE.PointsMaterial({map:TW.soft,size:26,color:0xe8eef4,transparent:true,depthWrite:false,opacity:0}));const o=points(a,m);
    tickers.push((t,dt,st)=>{m.opacity=0.22*ss(4.5,5.5,st.hour)*(1-ss(7.5,9,st.hour))*(st.season==='summer'?0.6:1);o.position.x=Math.sin(t*0.05)*6;});
    const SP=[];TW.H.forEach((r,i)=>{if(r[7]&&i%9===0)SP.push([r[0]+Math.sin(r[6])*(r[3]/2+5),fy(r[0],r[1])+0.3,r[1]+Math.cos(r[6])*(r[3]/2+5)]);});
    const n=24,sa=new Float32Array(SP.length*n*3),sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.BufferAttribute(sa,3));const sm=reg(new THREE.PointsMaterial({color:0xd8ecff,size:0.25,transparent:true,opacity:0.8,depthWrite:false}));
    const so=new THREE.Points(sg,sm);so.frustumCulled=false;so.userData.noWire=true;root.add(so);
    movers.push((t,dt,st)=>{so.visible=st.hour>5.5&&st.hour<7&&st.season!=='winter'&&st.rain<0.1;if(!so.visible)return;SP.forEach(([x,y,z],j)=>{const sw=Math.sin(t*0.8+j)*1.2;for(let i=0;i<n;i++){const f=((t*0.7+i/n)%1),ang=sw+(i%3-1)*0.15;sa.set([x+Math.cos(ang)*f*5,y+2.2*f*(1-f)*2,z+Math.sin(ang)*f*5],(j*n+i)*3);}});sg.attributes.position.needsUpdate=true;});}
  // ===== 77: the little hydro set where the falls' pipe comes out =====
  {const f=TW.fallsAt;box(0xb0aca4,f.x+8,fy(f.x+8,f.z+10),f.z+10,7,4,6);box(0x2a5a9a,f.x+8,fy(f.x+8,f.z+10)+4,f.z+10,7.4,0.3,6.4);glowB(0xfff0c8,f.x+8,fy(f.x+8,f.z+10)+2,f.z+13.05,2,1,0.05);}

  // ===== outside =====
  // 93, 94: the forest on the slopes and the boulders on the steep ground, kept off the airfield and the cutting
  {const T=[],Bd=[];for(let x=-9900;x<9900;x+=75)for(let z=-11900;z<10900;z+=75){const jx=x+(hash2(x*0.13,z*0.07)-0.5)*70,jz=z+(hash2(z*0.11,x*0.05)-0.5)*70,h=mountH(jx,jz);
      if(rho(jx,jz)<1.15&&h>250)continue;if(Math.abs(jz-PORTAL.zc)<260&&jx<XP+60&&jx>PORTAL.run[0]-500)continue;
      const e=8,sl=Math.hypot(mountH(jx+e,jz)-mountH(jx-e,jz),mountH(jx,jz+e)-mountH(jx,jz-e))/(2*e),n=fbm(jx/700,jz/700,3,77);
      if(h<1020+80*n&&sl<0.75&&n>0.5)T.push([jx,h,jz,1.0+0.7*hash2(jx,jz)]);else if(sl>0.7&&hash2(jx*3,jz)<0.25)Bd.push([jx,h,jz,3+6*hash2(jz,jx)]);}
    const tg=new THREE.ConeGeometry(4,1,6,1,true);tg.translate(0,0.5,0);const tm=new THREE.InstancedMesh(tg,reg(weather(new THREE.MeshLambertMaterial(),{snow:1})),T.length),m4=new THREE.Matrix4(),q=new THREE.Quaternion(),v=new THREE.Vector3(),s=new THREE.Vector3(),c=new THREE.Color();
    T.forEach((p,i)=>{m4.compose(v.set(p[0],p[1]-1,p[2]),q,s.set(p[3],16*p[3],p[3]));tm.setMatrixAt(i,m4);tm.setColorAt(i,c.setRGB(0.12+0.05*p[3],0.2+0.06*p[3],0.13));});tm.userData.info=card('slopes');pick.push(tm);root.add(tm);tickers.push((t,dt,st)=>{tm.material.color.setScalar(0.12+0.88*st.day);});
    const bg=new THREE.IcosahedronGeometry(1,0),bm=new THREE.InstancedMesh(bg,reg(new THREE.MeshLambertMaterial({color:0x7a756c})),Bd.length);Bd.forEach((p,i)=>{m4.compose(v.set(p[0],p[1],p[2]),q.setFromEuler(new THREE.Euler(p[3],p[3]*2,0)),s.set(p[3],p[3]*0.7,p[3]*1.2));bm.setMatrixAt(i,m4);});root.add(bm);out.forest=T.length;out.forestMesh=tm;out.forestT=T;}
  // 96: the summit mast's lamps, 92: the tower's beacon
  const BEAC=[];{const x=-180,z=-160;BEAC.push(x,mountH(x,z)+60.5,z);const tx=XP-260,tz=PORTAL.zc+95;BEAC.push(tx,mountH(tx,tz)+25.5,tz);}
  {const m=ptsMat(9,0xff2a1a);points(BEAC,m);tickers.push(t=>{m.opacity=Math.sin(t*2.2)>0.2?1:0.1;});}
  // 85, 86, 87, 88, 89, 90: the airfield: fuel farm, the helicopter on its pad, the fire station and its tender, the radar turning, the fence, the windsock
  {const zc=PORTAL.zc,gx=XP-420;for(let k=0;k<4;k++){const x=gx-k*22,z=zc-140,h=mountH(x,z);cyl(0xd8d8d0,x,h,z,8,9);cyl(0xb8b8b0,x,h+9,z,8.2,0.6);}
    box(0x9a968e,gx-33,mountH(gx-33,zc-140)-0.3,zc-140,96,1.2,22);
    {const x=XP-360,z=zc+120,h=mountH(x,z);box(0x6a6a66,x,h,z,24,0.2,24);box(0xe8e8e0,x,h+0.21,z,1.2,0.02,8);box(0xe8e8e0,x-3,h+0.21,z,1.2,0.02,8);box(0xe8e8e0,x-1.5,h+0.21,z,3,0.02,1.2);
      const hk=kit();hk.add('h',G.sph,0x2a3a2a,0,2.4,0,{sx:4,sy:1.7,sz:1.7});hk.add('h',G.box,0x2a3a2a,5.5,2.8,0,{sx:8,sy:0.6,sz:0.5});hk.add('h',G.box,0x2a3a2a,9.4,3.6,0,{sx:1.2,sy:2,sz:0.2});
      hk.add('h',G.box,0x1a1a1a,0,0.6,1.3,{sx:5,sy:0.15,sz:0.15});hk.add('h',G.box,0x1a1a1a,0,0.6,-1.3,{sx:5,sy:0.15,sz:0.15});hk.add('h',G.cyl,0x1a1a1a,0,4.3,0,{sx:0.25,sy:0.6,sz:0.25});
      const hm=new THREE.Mesh(hk.build().h,reg(new THREE.MeshLambertMaterial({vertexColors:true})));hm.position.set(x,h+0.2,z);hm.userData.info=card('aircraft');pick.push(hm);root.add(hm);
      const rot=new THREE.Mesh(new THREE.BoxGeometry(16,0.08,0.5),reg(new THREE.MeshLambertMaterial({color:0x1a1a1a})));rot.position.set(x,h+4.8,z);root.add(rot);movers.push((t,dt)=>{rot.rotation.y+=dt*0.15;});}
    {const x=XP-200,z=zc+130,h=mountH(x,z);box(0xb8302a,x,h,z,22,8,14);box(0xe8e8e0,x,h+8,z,22.6,0.5,14.6);for(let k=0;k<2;k++)box(0x2a2c2e,x-5+k*10,h,z-7.05,7,6,0.1);box(0xd8302a,x-5,h+0.4,z-12,4,3.4,10.5);}
    {const tx=XP-260,tz=zc+95,h=mountH(tx,tz)+24.6;const r=new THREE.Group(),dsh=new THREE.Mesh(new THREE.BoxGeometry(0.3,1.2,5),reg(new THREE.MeshLambertMaterial({color:0xe8e8e4})));dsh.position.set(0.6,0.6,0);r.add(dsh);r.position.set(tx,h,tz);root.add(r);movers.push((t,dt)=>{r.rotation.y+=dt*1.2;});}
    for(let x=XP-150;x>PORTAL.run[0]-300;x-=25)for(const s of [-1,1]){const z=zc+s*220,h=mountH(x,z);box(0x6a6c6e,x,h,z,0.12,2.4,0.12);box(0x8a8c8e,x-12.5,h+1.2,z,25,0.04,0.04);box(0x8a8c8e,x-12.5,h+2.2,z,25,0.04,0.04);}
    {const x=XP-300,z=zc-60,h=mountH(x,z);cyl(0x8a8c90,x,h,z,0.12,7);const ws=new THREE.Group(),sock=new THREE.Mesh(new THREE.ConeGeometry(0.6,3.2,10,1,true),reg(new THREE.MeshLambertMaterial({color:0xe86a20,side:THREE.DoubleSide})));
      sock.rotation.z=Math.PI/2;sock.position.x=1.6;ws.add(sock);ws.position.set(x,h+6.6,z);root.add(ws);movers.push((t,dt,st)=>{ws.rotation.y=-0.6+0.25*Math.sin(t*0.4);ws.rotation.z=-1.2*(1-Math.min(1,st.wind*1.4))+0.08*Math.sin(t*3);});}}
  // 91: a truck coming and going on the valley road
  {const pts=[];for(let x=PORTAL.face-150;x>-9000;x-=40)pts.push([x,PORTAL.zc+70]);const p={q:pts.map(([x,z])=>[x,Math.max(mountH(x,z),150)+0.5,z])};p.cum=[0];for(let i=1;i<p.q.length;i++)p.cum.push(p.cum[i-1]+40);p.L=p.cum[p.cum.length-1];
    const g=new THREE.Group(),bd=new THREE.Mesh(new THREE.BoxGeometry(14,3.4,2.5),reg(new THREE.MeshLambertMaterial({color:0xd8d8d0})));bd.position.set(1.5,2,0);g.add(bd);const cb=new THREE.Mesh(new THREE.BoxGeometry(2.6,2.6,2.4),reg(new THREE.MeshLambertMaterial({color:0x7a2a1a})));cb.position.set(-7,1.6,0);g.add(cb);root.add(g);
    const o={};movers.push(t=>{const f=0.5-0.5*Math.cos(t*0.004);at(p,f*p.L,o);g.position.set(o.x,o.y,o.z+(Math.sin(t*0.004)>0?2:-2));g.rotation.y=Math.sin(t*0.004)>0?Math.PI:0;});}

  finish(K,(k,m)=>{if(k==='e'){m.userData.info=card('street');pick.push(m);}if(k==='flag')out.flags=m;});
  out.tick=(t,dt,st)=>{for(const f of movers)f(t,dt,st);for(const f of tickers)f(t,dt,st);};
  return out;
}
