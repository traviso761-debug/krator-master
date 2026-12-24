// Paradise: the plant that keeps it alive, in the halls along the cut (shape.js HALLS), and what shows of it on the
// mountain. Machines stand from ZC-64 to ZC-4, so the cut opens every hall without cutting a machine.
//   west     power: six small reactors in two pools; the turbine hall; transformers, batteries and the diesels
//   middle   under the town: the farms, the sky's servers and their control room, the stores and the seed vault,
//            and the corridor every pipe and cable runs along; under those the deep levels (levels.js): the archive,
//            the helium plant, the quantum computer and the chilled-water plant, and the deep lift down to them
//   east     air: the intake shaft's blast valve, filters, the air handlers, CO2 scrubbers, the oxygen store;
//            water: the treatment train, the wastewater basins and clarifiers, the reservoir, the wells; the lift
// Sizes are this page's guesses at what a town of 25,000 sealed under a mountain would need: see the cards.
import {ZC,DEPTH,FRONT,HALLS,RUNS,SHAFTS,shaftTop,XP,PORTAL,tunnel,tunnelY,mountH,mountRaw} from './shape.js';
import {makeKits} from '../silo/kit.js';
import {parts,farm,water,others,more,more2} from './works.js';
import {hangar} from './hangar.js';
import {levels} from './levels.js';
import {levels2} from './levels2.js';
import {indoor} from './indoor.js';

export function plant(P0){const {THREE,root,reg:reg0,U,card,pick,R}=P0;
  // the plant is lit by its own lamps, the same at any hour (indoor.js); the hangar and the mountain's top are not
  const reg=m=>indoor(reg0(m));
  const out={anim:[],movers:[],rotors:[]},{kit}=makeKits(THREE),K=kit(),G=K.G;
  const H={};for(const h of HALLS)H[h[0]]={x0:h[1],x1:h[2],y0:h[3],y1:h[4],v:h[5]};
  const Z0=ZC-64,Z1=ZC-4,ZM=(Z0+Z1)/2;
  const box=(col,x,y,z,sx,sy,sz,o={},key='m')=>K.add(key,G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz},o));
  const cyl=(col,x,y,z,r,h,key='m',geo=G.cyl)=>K.add(key,geo,col,x,y+h/2,z,{sx:r,sy:h,sz:r});
  const hcyl=(col,x,y,z,r,len,ax='x',key='m')=>K.add(key,G.cyl,col,x,y,z,ax==='x'?{sx:r,sy:len,sz:r,rz:Math.PI/2}:{sx:r,sy:len,sz:r,rx:Math.PI/2});
  const pipe=(col,a,b,r,key='m')=>K.pipe(key,col,a[0],a[1],a[2],b[0],b[1],b[2],r,G.cyl);
  const glow=(col,x,y,z,sx,sy,sz)=>K.add('glow',G.box,col,x,y,z,{sx,sy,sz});
  const lights=(h,rows=2)=>{for(let x=h.x0+8;x<h.x1-6;x+=14)for(let k=0;k<rows;k++)glow(0xfff4e0,x,h.y1-0.6,ZC-14-k*30,6,0.25,0.6);};
  const rail=(h)=>{box(0x4a4c4e,(h.x0+h.x1)/2,h.y1-7,Z0-2,h.x1-h.x0-6,1.2,1.2);box(0x4a4c4e,(h.x0+h.x1)/2,h.y1-7,Z1+1,h.x1-h.x0-6,1.2,1.2);};
  const crane=(h,x,col=0xd8a030)=>{const KC=kit();KC.add('c',G.box,col,0,0,0,{sx:5,sy:3,sz:Z1-Z0+6});KC.add('c',G.box,0x3a3c3e,0,-2.6,(Z1-Z0)/6,{sx:4,sy:2.4,sz:4});
    const m=new THREE.Mesh(KC.build().c,reg(new THREE.MeshLambertMaterial({vertexColors:true})));m.position.set(x,h.y1-5.3,ZM);m.userData.info=card('crane');pick.push(m);root.add(m);return m;};
  const floorLines=h=>{box(0xc8a020,(h.x0+h.x1)/2,h.y0+0.02,Z1-2,h.x1-h.x0-8,0.06,0.4);box(0xc8a020,(h.x0+h.x1)/2,h.y0+0.02,Z0+3,h.x1-h.x0-8,0.06,0.4);};
  for(const [k,h] of Object.entries(H))if(k!=='hangar'){lights(h,h.y1-h.y0>20?2:1);floorLines(h);}
  const PP={THREE,K,G,kit,box,cyl,hcyl,pipe,glow,reg,root,card,pick,R,U,out,Z0,Z1,ZM,soft:P0.TW&&P0.TW.soft},W=parts(PP);

  // ===== power =====
  {const h=H.reactor,y=h.y0;
    for(const [px,n] of [[-1665,3],[-1455,3]]){
      // the pool: walls 22 m, water to 21; three modules standing on its floor, a bay to lift one out
      // its walls run on past the cut, so the cut opens the pool and the modules stand in it, in section
      box(0xa8a49c,px,y,ZM-25,70,23,2);for(const e of [-1,1])box(0xa8a49c,px+e*34,y,(ZM-26+ZC+12)/2,2,23,ZC+12-(ZM-26));box(0x8a9aa0,px,y,(ZM-26+ZC+12)/2,70,0.6,ZC+12-(ZM-26));
      K.add('pool',G.box,0x2a7ab0,px,y+0.6+10.2,(ZM-24+ZC+12)/2,{sx:66,sy:20.4,sz:ZC+12-(ZM-24)});
      for(let i=0;i<n;i++){const mx=px-22+i*22,mz=ZM-4;cyl(0x8a9096,mx,y+1,mz,2.6,18);K.add('m',G.sph,0x8a9096,mx,y+19,mz,{sx:2.6,sy:1.6,sz:2.6});
        for(let k=0;k<8;k++)cyl(0x5a5e62,mx+Math.cos(k*0.785)*2.6,y+17,mz+Math.sin(k*0.785)*2.6,0.18,1.2);
        glow(0x2a7aff,mx,y+21.75,mz,6,0.05,6);}
      for(let k=0;k<4;k++)box(0x6a6c6e,px-34+k*22.5,y+22,Z1-1,1.2,1.4,1.2);}
    // spent fuel between the pools, glowing blue
    box(0xa8a49c,-1560,y,ZM-10,30,14,26);glow(0x3a8aff,-1560,y+13.7,ZM-10,27,0.1,23);
    for(let i=0;i<5;i++)for(let j=0;j<4;j++)glow(0x5ab0ff,-1572+i*6,y+11.5,ZM-19+j*6,3,0.2,3);
    // steam out to the turbines, feedwater back; the control room on its gallery
    pipe(0xc8c0b0,[-1700,y+24,ZM+8],[-1790,y+24,ZM+8],1.2);pipe(0x3a6a9a,[-1700,y+19,ZM+12],[-1790,y+19,ZM+12],0.8);
    box(0x5a5c5e,-1395,y+16,ZM,40,0.6,30);box(0x9ab0c0,-1395,y+16.6,ZM,34,6,24,{},'glass');for(let i=0;i<6;i++)glow(0x6ab0e0,-1408+i*5,y+18.5,ZM+11.5,3.4,1.8,0.1);
    out.reactorCrane=crane(h,-1560);rail(h);}
  {const h=H.turbine,y=h.y0;
    for(const [zz,ph] of [[ZC-22,0],[ZC-48,1]]){box(0x8a8680,-2010,y,zz,150,9,14);box(0x5a6a7a,-2010,y,zz,120,6,18);  // the deck, and the condenser under it
      hcyl(0x4a7a5a,-2060,y+11.5,zz,2.4,14);hcyl(0x4a7a5a,-2030,y+12.5,zz,4.2,14);hcyl(0x4a7a5a,-2000,y+12.5,zz,4.2,14);
      for(const x of [-2030,-2000])box(0x3e6a4e,x,y+9,zz,12,6,11);
      hcyl(0xa83a2a,-1964,y+12.5,zz,3.4,20);hcyl(0x6a6c6e,-1946,y+11.5,zz,1.6,8);
      for(let k=0;k<4;k++)cyl(0x2a5a9a,-2070+k*20,y,zz+10,1.2,3);}
    pipe(0x3a6a9a,[-2080,y+3,ZC-60],[-2080,y-1,ZC-60],1.4);out.turbineCrane=crane(h,-1900,0xc84a2a);rail(h);
    // the shafts turn: a coupling disc on each set, marked so you can see it go round
    out.spin=[];for(const zz of [ZC-22,ZC-48])for(const x of [-2045,-1982]){const g=new THREE.Group();const d=new THREE.Mesh(new THREE.CylinderGeometry(2.1,2.1,1.2,16),reg(new THREE.MeshLambertMaterial({color:0x9a9ca0})));d.rotation.z=Math.PI/2;g.add(d);
      const mk=new THREE.Mesh(new THREE.BoxGeometry(1.4,0.6,0.5),reg(new THREE.MeshLambertMaterial({color:0xd8c020})));mk.position.set(0,1.7,0);g.add(mk);g.position.set(x,y+12.5,zz);root.add(g);out.spin.push(g);}}
  {const h=H.power,y=h.y0;
    for(let i=0;i<4;i++){const x=-2300-i*22;box(0x7a7c7a,x,y,Z1-12,9,7,6);for(let k=0;k<7;k++)box(0x5a5c5a,x-4+k*1.3,y+0.5,Z1-8,0.2,6,1.6);for(let k=0;k<3;k++)cyl(0x9a9078,x-2+k*2,y+7,Z1-12,0.4,2.2);}
    for(let i=0;i<10;i++)box(0x9aa0a6,-2400-i*4,y,Z1-12,3.4,3,2.4);
    // the battery hall: eight rows of racks, every rack's lamp a dot
    for(let r=0;r<8;r++)for(let x=-2650;x<-2470;x+=12){box(0x2a2c30,x,y,Z0+4+r*5,11,3,1.2);for(let k=0;k<6;k++)glow(R()<0.9?0x30ff60:0xffa020,x-5+k*2,y+2.5,Z0+4+r*5+0.62,0.15,0.15,0.05);}
    // the diesels: six, with their exhausts up to the duct along the road tunnel's crown
    for(let i=0;i<6;i++){const zz=Z0+8+i*9;box(0xc8b030,-2420,y,zz,16,4,3.6);box(0x3a3c3e,-2410,y,zz,4,4.2,3.8);pipe(0x5a5450,[-2426,y+4,zz],[-2426,h.y1+3,zz],0.45);}
    for(let k=0;k<3;k++)box(0xb89a2a,(h.x0+h.x1)/2,h.y1-4-k*1.2,ZM+k*3,h.x1-h.x0-10,0.3,1.2);}

  // ===== under the town =====
  farm(PP,H.farm,W);
  {const h=H.servers,y=h.y0;out.leds=[];
    for(let r=0;r<8;r++)for(let x=h.x0+16;x<h.x1-30;x+=24){const zz=Z0+6+r*7;box(0x15171a,x,y,zz,22,2.4,1.2);
      for(let k=0;k<70;k++)out.leds.push([x-10.6+R()*21.2,y+0.25+R()*2.0,zz+(r%2?0.62:-0.62),R()]);
      if(r%2===0)box(0x8ab0c8,x,y+2.4,zz+3.5,22,0.1,7,{},'glass');}
    for(let i=0;i<12;i++)box(0xd0d4d8,h.x0+20+i*38,y,Z0-1.2,6,3,2.2);
    for(let r=0;r<8;r++){box(0xb89a2a,(h.x0+h.x1)/2-8,y+3.4,Z0+6+r*7,h.x1-h.x0-40,0.2,0.6);pipe(0x2a6a9a,[h.x0+6,y+4.6,Z0+9.5+r*7],[h.x1-6,y+4.6,Z0+9.5+r*7],0.22);}
    for(let i=0;i<10;i++)cyl(0xc02a20,h.x1-12+((i%2)?1.2:0),y,Z0+6+i*2.2,0.4,1.8);
    for(let i=0;i<6;i++)box(0x5a5c60,h.x1-22,y,Z0+10+i*7,6,2.2,1.6);}
  {const h=H.control,y=h.y0;
    for(let r=0;r<3;r++)for(let i=0;i<7;i++){const x=-75+i*25,zz=Z0+30+r*8;box(0x3a3c40,x,y,zz,18,0.9,2.2);for(let k=0;k<4;k++)K.add('screen',G.box,0xffffff,x-6+k*4,y+1.6,zz-0.4,{sx:3.2,sy:1.4,sz:0.08});}
    box(0x1a1c1e,0,y,Z0-0.4,200,h.y1-h.y0-0.4,0.3);}
  {const h=H.stores,y=h.y0;
    for(let r=0;r<7;r++){const zz=Z0+6+r*7.5;for(let x=h.x0+70;x<h.x1-130;x+=2.8){box(0xd06a1a,x,y,zz-1.2,0.15,8,0.15);box(0xd06a1a,x,y,zz+1.2,0.15,8,0.15);}
      for(let t=0;t<4;t++){box(0x2a4a8a,(h.x0+h.x1)/2-30,y+0.4+t*2,zz,h.x1-h.x0-200,0.15,2.6);for(let x=h.x0+72;x<h.x1-132;x+=2.8)if(R()<0.85)box([0xb89a6a,0xa8885a,0xd8d0c0,0x5a7a5a][Math.floor(R()*4)],x+1.4,y+0.55+t*2,zz,2.2,1.3,2.2);}}
    box(0xe8e8e4,h.x1-90,y,ZM,40,10,40);box(0x9aa0a6,h.x1-70.2,y,ZM,0.4,8,6);
    cyl(0x8a8c90,h.x1-20,y+4,Z0-1,5,1.4,'m',G.cyl);K.add('m',G.cyl,0x9a9ca0,h.x1-20,y+5.5,Z0-0.2,{sx:5.2,sy:1.4,sz:5.2,rx:Math.PI/2});
    K.add('m',G.cyl,0x6a6c70,h.x1-20,y+5.5,Z0+0.6,{sx:1,sy:0.6,sz:1,rx:Math.PI/2});}
  {const [,x0,x1,y0,,,z0,z1]=RUNS[0],zc=(z0+z1)/2;
    const P=[[0x2a6ab0,1.0,0.5],[0x3a8a5a,0.5,0.5],[0xc02a20,2.6,0.3],[0x7a7c7e,0.7,0.9],[0x8a4aa0,3.6,0.35],[0x3a8a5a,4.4,0.5]];
    for(const [col,yy,r] of P)pipe(col,[x0+4,y0+yy+0.5,z0+1.6+(yy*7)%3],[x1-4,y0+yy+0.5,z0+1.6+(yy*7)%3],r);
    box(0xb89a2a,(x0+x1)/2,y0+5.4,z1-2.2,x1-x0-8,0.2,1.2);box(0x5a5c5e,(x0+x1)/2,y0,zc+2,x1-x0-8,0.2,3.4);
    for(let x=x0+10;x<x1;x+=20)glow(0xfff4e0,x,y0+6.6,zc,3,0.15,0.4);}

  // ===== east =====
  {const h=H.air,y=h.y0;
    // the intake: down the shaft, through its blast valve, into the plenum and the filters
    cyl(0x5a5c5e,1726,h.y1-2,ZC-6,7,3);box(0x7a7c7e,1726,y,ZM,30,16,40);
    for(let b=0;b<3;b++)for(let i=0;i<6;i++){const x=1690-b*14,zz=Z0+6+i*9;box(b===2?0x1a1a1c:0x9aa0a6,x,y,zz,b===2?6:2,b===2?12:10,7);}
    // four air handlers, each a fan you can watch, then the scrubbers and the oxygen
    out.fans=[];for(let i=0;i<4;i++){const x=1560-i*30;box(0xa8acb0,x,y,ZM,22,14,30);box(0x6a6c70,x,y+2,Z1-2,16,10,4);
      const f=new THREE.Group();for(let k=0;k<6;k++){const bl=new THREE.Mesh(new THREE.BoxGeometry(0.8,4.2,0.2),reg(new THREE.MeshLambertMaterial({color:0x3a3c3e})));bl.position.set(0,2.1,0);const a=new THREE.Group();a.rotation.z=k/6*Math.PI*2;a.add(bl);f.add(a);}
      f.position.set(x,y+7,Z1+0.2);root.add(f);out.fans.push(f);cyl(0x2a2c2e,x,y+7,Z1-0.05,4.6,0.3,'m');}
    for(let i=0;i<3;i++){cyl(0xd8d8d0,1430-i*14,y,Z0+14,3.2,26);cyl(0xb0b0a8,1430-i*14,y,Z0+26,1.8,14);pipe(0x7a7c7e,[1430-i*14,y+24,Z0+14],[1430-i*14,y+12,Z0+26],0.5);}
    for(let i=0;i<4;i++){hcyl(0xf0f0ea,1395,y+4+(i%2)*7,Z0+36+Math.floor(i/2)*12,2.6,20);}
    for(let k=0;k<6;k++)box(0xd8dadc,1362,y,Z0+38+k*3,2,10,0.3);
    // the supply trunk out to the void, the exhaust fan under its shaft
    pipe(0x9aa0a6,[1560,y+18,ZC-30],[1336,74,ZC-30],2.3);pipe(0x9aa0a6,[1560,y+14,ZC-30],[1560,y+18,ZC-30],2.3);
    cyl(0x5a5c5e,1565,h.y1-6,ZC-5,5.5,6);cyl(0x5a5c5e,1565,h.y1-1,ZC-5,6.2,1);}
  water(PP,H.water,W);
  {const h=H.reservoir,y=h.y0;out.resY0=y;
    const wm=reg(new THREE.MeshPhongMaterial({color:0x123848,specular:0x557788,shininess:40,transparent:true,opacity:0.92}));
    const wg=new THREE.BoxGeometry(h.x1-h.x0-2,1,DEPTH+FRONT);wg.translate(0,0.5,0);const w=new THREE.Mesh(wg,wm);w.position.set((h.x0+h.x1)/2,y,ZC-DEPTH/2+FRONT/2);w.userData.info=card('reservoir');pick.push(w);root.add(w);out.resWater=w;
    for(let x=h.x0+110;x<h.x1-60;x+=120)box(0x8a8680,x,y,ZM,10,h.y1-h.y0+2,10);
    box(0x5a5c5e,(h.x0+h.x1)/2,y+46,Z0-1,h.x1-h.x0-10,0.4,2.4);for(let x=h.x0+40;x<h.x1;x+=150)pipe(0x2a6ab0,[x,y+2,Z0+3],[x,h.y1+12,Z0+3],0.8);}
  {const h=H.wells,y=h.y0;for(const x of [2531,2631]){cyl(0x2a5aa0,x,y,ZC-4,1.6,3);box(0x3a6a9a,x,y+3,ZC-4,3,2,3);pipe(0x7a7c7e,[x,y,ZC],[x,-375,ZC],0.5);pipe(0x2a6ab0,[x,y+4,ZC-4],[h.x0,y+4,ZC-4],0.4);}
    pipe(0x2a6ab0,[h.x0,y+4,ZC-4],[2120,-46,ZC-4],0.4);}
  // ---- the lift: two cars and their counterweights in the shaft, the hoist in the headhouse on the mountain ----
  {const s=SHAFTS.find(q=>q[0]==='lift'),top=shaftTop(s),y0=s[3];out.liftSpan=[y0+2,top-8];
    for(const dx of [-6,6])for(const dz of [-3,3])box(0x5a5c5e,s[1]+dx,y0,ZC+dz-1,0.3,top-y0,0.3);
    out.cars=[0,1].map(k=>{const g=new THREE.Group(),c=new THREE.Mesh(new THREE.BoxGeometry(6,4,5),reg(new THREE.MeshLambertMaterial({color:k?0xc8a030:0xd8d8d0})));c.position.y=2;g.add(c);
      const cw=new THREE.Mesh(new THREE.BoxGeometry(1.6,5,2),reg(new THREE.MeshLambertMaterial({color:0x3a3c3e})));g.add(cw);root.add(g);return {g,c,cw,dx:k?5:-5,ph:k*0.5};});
    const hy=mountH(s[1],ZC);box(0xb0aca4,s[1],hy-2,ZC-10,28,14,22,{},'out');for(const dx of [-5,5])K.add('out',G.cyl,0x6a6c70,s[1]+dx,hy+8,ZC-10,{sx:3,sy:1,sz:3,rx:Math.PI/2});
    box(0x5a5c5e,s[1],hy+12,ZC-10,30,0.6,24,{},'out');}
  // the shafts' blast valves, and their tops: the intake hidden in a heap of boulders, the exhaust a grille in the rock
  {for(const k of ['intake','exhaust']){const s=SHAFTS.find(q=>q[0]===k),top=shaftTop(s),hy=mountH(s[1],ZC);
      cyl(0x4a4c4e,s[1],top-4,ZC-1,s[2]/2+1,2.4);cyl(0x4a4c4e,s[1],s[3]+20,ZC-1,s[2]/2+0.8,2);
      if(k==='intake'){for(let i=0;i<14;i++){const a=i/14*6.28,r=8+R()*6;K.add('out',G.sph4,0x7a746a,s[1]+Math.cos(a)*r,hy+1,ZC-8+Math.sin(a)*r*0.8,{sx:4+R()*4,sy:3+R()*4,sz:4+R()*4});}
        for(let i=0;i<6;i++)box(0x3a3c3e,s[1]-6+i*2.4,hy-1,ZC-8,0.5,4,9,{},'out');}
      else{box(0x3a3c3e,s[1],hy-1,ZC-6,14,2.5,14,{},'out');for(let i=0;i<7;i++)box(0x6a6c6e,s[1]-6+i*2,hy+1.5,ZC-6,0.4,0.6,14,{},'out');}}}
  // ---- the road tunnel: its two blast doors, the road, the duct along the crown that carries the diesels' smoke out ----
  {const yAt=tunnelY;for(let x=tunnel.x0+10;x<tunnel.x1;x+=24){const y=yAt(x);box(0x3a3b3d,x,y,ZC-1,24.5,0.3,8);glow(0xfff0d0,x,y+8.4,ZC-1,4,0.2,0.4);}
    pipe(0x8a8c8e,[tunnel.x0+6,yAt(tunnel.x0)+7.6,ZC-3.6],[-2426,yAt(-2426)+7.6,ZC-3.6],1.1);
    for(const xd of [-1300,tunnel.x0+40]){const y=yAt(xd);box(0x7a7c80,xd,y,ZC-4.4,2.8,9,1.6);box(0x7a7c80,xd-6,y,ZC+2.5,2.8,9,0.8,{ry:0.8});box(0x5a5c5e,xd,y+9,ZC-1,4,1.2,12);}
  }
  // the hangar in its own kit, lit by the scene: its doors open on the day, and its apron and aircraft are outdoors
  const K2=kit(),PPo=Object.assign({},PP,{K:K2,reg:reg0,
    box:(col,x,y,z,sx,sy,sz,o={},key='m')=>K2.add(key,G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz},o)),
    cyl:(col,x,y,z,r,h,key='m',geo=G.cyl)=>K2.add(key,geo,col,x,y+h/2,z,{sx:r,sy:h,sz:r}),
    hcyl:(col,x,y,z,r,len,ax='x',key='m')=>K2.add(key,G.cyl,col,x,y,z,ax==='x'?{sx:r,sy:len,sz:r,rz:Math.PI/2}:{sx:r,sy:len,sz:r,rx:Math.PI/2}),
    pipe:(col,a,b,r,key='m')=>K2.pipe(key,col,a[0],a[1],a[2],b[0],b[1],b[2],r,G.cyl),
    glow:(col,x,y,z,sx,sy,sz)=>K2.add('glow',G.box,col,x,y,z,{sx,sy,sz})});
  hangar(PPo,parts(PPo));
  others(PP,H,W);
  // ---- the summit: the radio mast and its radome, the one thing up top that does not pretend to be rock ----
  {const x=-180,z=-160,y=mountH(x,z);cyl(0x9a9c9e,x,y,z,0.8,60);for(let i=0;i<6;i++)box(0xd8d8d8,x,y+20+i*7,z,4,0.3,0.3);K.add('m',G.sph,0xe8e8e4,x+20,y+8,z+10,{sx:8,sy:8,sz:8});cyl(0xb0aca4,x+20,y,z+10,5,4);}
  // the east service tunnel: the road, its lamps
  {const [,x0,x1,y0]=RUNS[1];for(let x=x0+12;x<x1;x+=24){box(0x3a3b3d,x,y0+0.5,ZC,24.5,0.2,7);glow(0xfff0d0,x,y0+7.4,ZC,3,0.15,0.4);}
    out.shuttle=new THREE.Mesh(new THREE.BoxGeometry(9,3,3.2),reg(new THREE.MeshLambertMaterial({color:0x2a6a9a})));out.shuttle.userData.info=card('east');pick.push(out.shuttle);root.add(out.shuttle);out.shuttleRun=[x0+8,x1-8,y0+2.2];}

  more(PP,H,W,P0.TW||{});more2(PP,H,W,P0.TW||{});const LV=levels(PP,H,W),LV2=levels2(PP,H,W);
  // open grating: bars every 4 cm one way and 10 cm the other, in world space, fading to their average far off
  function wp(m,frag,key,rg=reg){m.onBeforeCompile=s=>{s.uniforms.uT=U.time;s.vertexShader='varying vec3 vWp;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvWp=(modelMatrix*vec4(transformed,1.0)).xyz;');
      s.fragmentShader='varying vec3 vWp;uniform float uT;\n'+s.fragmentShader.replace('#include <color_fragment>','#include <color_fragment>\n'+frag);};m.customProgramCacheKey=()=>'paradise-'+key;return rg(m);}
  function gridMat(rg){return wp(new THREE.MeshLambertMaterial({vertexColors:true}),`{vec2 g=vec2(vWp.x+vWp.z*0.0,vWp.z)/vec2(0.04,0.1);float fw=max(fwidth(g.x),fwidth(g.y)),p=max(step(0.3,fract(g.x)),step(0.85,fract(g.y)));
      diffuseColor.rgb*=mix(mix(0.25,1.1,p),0.62,smoothstep(0.25,0.8,fw));}`,'grate',rg);}
  // leaves: a blotchy green from a hash on 12 cm cells, the grow lights' pink in the shadows
  function leafMat(rg){return wp(new THREE.MeshLambertMaterial({vertexColors:true}),`{vec3 c=floor(vWp/0.12);float n=fract(sin(dot(c,vec3(12.9898,78.233,37.719)))*43758.5453);
      diffuseColor.rgb*=0.6+0.7*n;}`,'leaf',rg);}
  // aerated water: churning white over the basin's brown-green
  function foamMat(rg){return wp(new THREE.MeshLambertMaterial({vertexColors:true}),`{vec2 q=vWp.xz*0.9;float n=0.5+0.25*sin(q.x*3.1+uT*1.7+sin(q.y*2.3+uT))+0.25*sin(q.y*3.7-uT*1.3+sin(q.x*1.9));
      diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.86,0.88,0.84),smoothstep(0.45,0.85,n));}`,'foam',rg);}
  const mats=reg=>({m:reg(new THREE.MeshLambertMaterial({vertexColors:true})),glow:reg(new THREE.MeshBasicMaterial({vertexColors:true})),
    water:reg(new THREE.MeshBasicMaterial({vertexColors:true,transparent:true,opacity:0.8})),pool:reg(new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.32,depthWrite:false,side:THREE.DoubleSide})),glass:reg(new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.25,depthWrite:false})),
    screen:reg(new THREE.MeshBasicMaterial({vertexColors:true})),grate:gridMat(reg),leaf:leafMat(reg),foam:foamMat(reg)});
  const MATS=mats(reg),MATSo=mats(reg0);MATS.out=MATSo.m;
  out.screenMat=MATS.screen;
  const built=K.build();for(const [k,g] of Object.entries(built)){const m=new THREE.Mesh(g,MATS[k]);root.add(m);if(k==='m'){m.userData.info=card('plant');pick.push(m);}}
  for(const [k,g] of Object.entries(K2.build())){const m=new THREE.Mesh(g,MATSo[k]);root.add(m);if(k==='m'){m.userData.info=card('hangar');pick.push(m);}}
  // every rack's lamps, blinking
  {const n=out.leds.length,P=new Float32Array(n*3),S=new Float32Array(n);out.leds.forEach((l,i)=>{P.set(l.slice(0,3),i*3);S[i]=l[3];});
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('aS',new THREE.BufferAttribute(S,1));
    const m=reg(new THREE.PointsMaterial({color:0x60ff90,size:2.2,sizeAttenuation:false,transparent:true}));m.onBeforeCompile=s=>{s.uniforms.uT=U.time;s.uniforms.uLoad=U.load;
      s.vertexShader='attribute float aS;uniform float uT,uLoad;\n'+s.vertexShader.replace('gl_PointSize = size;','gl_PointSize = size*step(0.5,fract(uT*(0.6+aS*5.0*(0.3+uLoad))+aS*17.0));');};
    m.customProgramCacheKey=()=>'paradise-leds';const p=new THREE.Points(g,m);p.userData.noWire=true;root.add(p);}
  out.tick=(t,dt,st)=>{
    for(const f of out.fans)f.rotation.z-=dt*(2+9*st.air);
    for(const g of out.spin)g.rotation.x+=dt*18;
    for(const m of out.movers){const f=0.5-0.5*Math.cos(t*m.v*6.283+m.ph);m.o.position[m.ax]=m.a+(m.b-m.a)*f;}
    for(const r of out.rotors)r.o.rotation[r.ax]+=dt*r.v;out.pulse(t);out.tick2(t,dt,st);LV.tick(t,dt,st);LV2.tick(t,dt,st);if(out.hangarTick)out.hangarTick(t,dt,st);
    out.bridges.forEach((b,i)=>b.rotation.y=t*0.05+i);
    out.reactorCrane.position.x=-1560+70*Math.sin(t*0.02);out.turbineCrane.position.x=-2010+150*Math.sin(t*0.013+1);
    const [l0,l1]=out.liftSpan;out.cars.forEach(c=>{const f=0.5-0.5*Math.cos(Math.min(1,Math.max(0,(Math.sin(t*0.035+c.ph*Math.PI)*1.25+1)/2))*Math.PI),yy=l0+(l1-l0)*f;
      c.g.position.set(SHAFTS[2][1]+c.dx*0.6,0,ZC-1);c.c.position.y=yy;c.cw.position.set(-c.dx*0.9,l1-(yy-l0)+2,0);});
    const [s0,s1,sy]=out.shuttleRun;out.shuttle.position.set(s0+(s1-s0)*(0.5-0.5*Math.cos(t*0.03)),sy,ZC-1);
    out.resWater.scale.y=18+30*st.reservoir;
  };
  return out;
}
