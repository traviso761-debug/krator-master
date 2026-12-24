// Paradise: the second hundred (README, "/paradise", the lists). The yards through the year (bins out on collection
// mornings, laundry, trampolines, swings, sheds, hoops, snowmen, leaf piles, blossom), Main Street's awnings, café
// tables, neon and the cinema, the town hall's clock, the plaza's statue, the town's sign; the parks (tennis, a
// putting green, allotments, a dog park, a skate park), a substation, roadworks, a crane over a building site; the
// street sweeper, taxis, the mail van, cyclists, joggers and their dogs, the crossing guard; steam from the manholes
// on winter mornings; the market on Saturdays, the summer film in the park, fireworks over the lake, the lake frozen
// with skaters; leaves, pollen and fireflies by season. Outside, deer, eagles, power lines along the valley road, a
// ranger's cabin, cloud on the slopes. What moves is in tick(t, dt, s); s as extras.js has it, plus dow (0 Sunday).
import {LAKE,XP,PORTAL,rho,mountH,ss,hash2} from './shape.js';
import {tools} from './extras.js';

export function extras2(P,TW){
  const T=tools(P,TW),{THREE,root,reg,card,pick,R,kit,K,G,fy,box,cyl,glowB,free,mark,streets,movers,tickers,ptsMat,points,path,at,veh,finish}=T,out={};
  const lam=c=>reg(new THREE.MeshLambertMaterial({color:c}));
  const seasonal=(o,f)=>{tickers.push((t,dt,st)=>{o.visible=!!f(st);});return o;};
  const group=()=>{const g=new THREE.Group();root.add(g);return g;};
  const gbox=(g,col,x,y,z,sx,sy,sz,o={})=>{const m=new THREE.Mesh(new THREE.BoxGeometry(sx,sy,sz),typeof col==='number'?lam(col):col);m.position.set(x,y+sy/2,z);if(o.ry)m.rotation.y=o.ry;g.add(m);return m;};
  // a spot near (px,pz) with r metres clear, searched on growing rings; marked taken
  const spot=(px,pz,r)=>{for(let d=0;d<500;d+=15)for(let k=0;k<Math.max(1,Math.round(d/10));k++){const a=k/Math.max(1,Math.round(d/10))*6.283,x=px+Math.cos(a)*d,z=pz+Math.sin(a)*d;
      if(rho(x,z)<0.82&&free(x,z,r)){mark(x,z,r);return [x,z,fy(x,z)];}}return null;};
  const MAIN=streets.find(s=>s.w===20),RING=streets.find(s=>s.w===11&&s.pts.length>150),place=k=>TW.places.find(p=>p.key===k);
  const loc=(r,lx,lz)=>{const c=Math.cos(r[6]),s=Math.sin(r[6]);return [r[0]+lx*c+lz*s,r[1]-lx*s+lz*c];};
  const put=(KK,key,r,col,lx,y,lz,sx,sy,sz,o={})=>{const [x,z]=loc(r,lx,lz);KK.add(key,o.geo||G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz,ry:r[6]},o.rot||{}));};

  // ===== the yards: 101 bins, 102 laundry, 103 trampolines, 104 swing sets, 105 sheds, 106 hoops; 107 snowmen,
  // 108 leaf piles, 109 blossom (each season's set its own mesh, shown in its season) =====
  {const KY={bins:kit(),summer:kit(),winter:kit(),autumn:kit()},BL=[];
    TW.H.forEach((r,i)=>{if(!r[7])return;const [w,d]=[r[2],r[3]],y=fy(r[0],r[1]),h=hash2(r[0]*0.71,r[1]*0.29),h2=hash2(r[1]*0.43,r[0]*0.19);
      put(K,'e',r,0x3a5a3a,w/2-1,y,d/2+12,0.7,1.1,0.7);
      put(KY.bins,'b',r,i%2?0x2a6a3a:0x2a3a6a,w/2-2.2,y,d/2+13.2,0.7,1.1,0.7);
      if(h<0.25){for(const s of [-1,1])put(K,'e',r,0x8a8c8e,s*4,y,-d/2-9,0.08,2,0.08);put(KY.summer,'s',r,0xf0f0f0,-1,y+1.2,-d/2-9,2.2,0.9,0.04);put(KY.summer,'s',r,0x7aa0d0,1.6,y+1.3,-d/2-9,1.4,0.7,0.04);}
      else if(h<0.35){put(K,'e',r,0x1a1a1a,0,y+0.6,-d/2-10,3.6,0.1,3.6,{geo:G.cyl});put(K,'e',r,0x2a6ac0,0,y+0.55,-d/2-10,3.8,0.12,3.8,{geo:G.cyl});}
      else if(h<0.45){put(K,'e',r,0xc8302a,0,y,-d/2-9,4,0.1,0.1);for(const s of [-1,1])put(K,'e',r,0xc8302a,s*2,y,-d/2-9,0.1,2.4,1.6);put(K,'e',r,0xc8302a,0,y+2.4,-d/2-9,4,0.1,0.1);}
      else if(h<0.6)put(K,'e',r,0x8a6a4a,w/2-2,y,-d/2-12,3,2.4,2.4);
      if(h2<0.15){put(K,'e',r,0xe0e0e0,-w/2+1.2,y,d/2+7.5,0.1,3,0.1);put(K,'e',r,0xf0f0f0,-w/2+1.2,y+3,d/2+7.2,1.2,0.8,0.05);}
      if(h2>0.7&&h2<0.82){put(KY.winter,'w',r,0xf4f6f8,2,y+0.5,d/2+6,1,1,1,{geo:G.sph});put(KY.winter,'w',r,0xf4f6f8,2,y+1.3,d/2+6,0.7,0.7,0.7,{geo:G.sph});put(KY.winter,'w',r,0xe07a18,2,y+1.4,d/2+6.4,0.1,0.1,0.4);}
      if(h2>0.3&&h2<0.5)put(KY.autumn,'a',r,[0xc8601a,0xa83a1a,0xd8a030][i%3],-w/4,y,-d/2-6,2.2,0.5,1.8,{geo:G.sph4});
      if(h2>0.5&&h2<0.62){const [x,z]=loc(r,w/2+3,-d/2-6);for(let k=0;k<14;k++)BL.push(x+Math.sin(k*2.4)*2.2,y+3+Math.cos(k*1.7)*1.2+1.2,z+Math.cos(k*2.4)*2.2);}});
    const mk=(KK,key,col,when)=>{const g=KK.build()[key];if(!g)return;const m=new THREE.Mesh(g,reg(new THREE.MeshLambertMaterial({vertexColors:true})));root.add(m);seasonal(m,when);};
    mk(KY.bins,'b',0,st=>st.hour>5&&st.hour<12&&st.dow===2);mk(KY.summer,'s',0,st=>st.season!=='winter'&&st.rain<0.2&&st.hour>8&&st.hour<19);mk(KY.winter,'w',0,st=>st.season==='winter');mk(KY.autumn,'a',0,st=>st.season==='autumn');
    const bm=reg(new THREE.PointsMaterial({color:0xf4b8d0,size:1.6,transparent:true,opacity:0.9}));const bo=points(BL,bm);seasonal(bo,st=>st.season==='spring');}

  // ===== Main Street: 110 awnings, 111 café tables and umbrellas, 112 neon in the windows at night, 113 the cinema's
  // marquee and its chasing bulbs, 114 a food truck at lunch, 115 the town hall's clock keeping the game's time =====
  const NE=[],NC=[];
  {const shops=TW.SH.filter(r=>Math.abs(r[1]+60)<45);shops.forEach((r,i)=>{const [cx,cz,w,d,h]=r,s=Math.sign(-60-cz)||1,fz=cz+s*d/2,y=fy(cx,fz);
      K.add('aw',G.box,i%2?0xc8302a:0x2a6a4a,cx,y+3.4,fz+s*0.8,{sx:w*0.8,sy:0.12,sz:1.8,rx:-s*0.3});K.add('aw',G.box,0xf0ece0,cx,y+3.15,fz+s*1.65,{sx:w*0.8,sy:0.35,sz:0.05});
      if(i%3===0){NE.push(cx-w*0.2,y+2.2,fz+s*0.1);NC.push(...[[1,0.2,0.5],[0.2,0.9,1],[1,0.5,0.1]][i%3===0?(i/3)%3:0]);}
      if(i%4===1)for(let k=0;k<3;k++){const x=cx-w*0.3+k*w*0.3,z=fz+s*2.6;cyl(0x2a2c2e,x,fy(x,z),z,0.4,0.8);cyl(0xe8e0d0,x,fy(x,z)+2.4,z,1.2,0.08,'e',G.cone);cyl(0x8a8c8e,x,fy(x,z),z,0.03,2.4);}});
    const big=shops.slice().sort((a,b)=>b[2]-a[2])[0];if(big){const [cx,cz,w,d]=big,s=Math.sign(-60-cz)||1,fz=cz+s*d/2,y=fy(cx,fz);K.add('e',G.box,0x1a1a1e,cx,y+4.6,fz+s*1.4,{sx:w*0.7,sy:1.6,sz:2.8});
      const ch=[];for(let k=0;k<40;k++)ch.push(cx-w*0.35+k*w*0.7/39,y+5.45,fz+s*2.85);const cm=ptsMat(1.2,0xfff0b0);const co=points(ch,cm);const cg=co.geometry,cols=new Float32Array(120);cg.setAttribute('color',new THREE.BufferAttribute(cols,3));cm.vertexColors=true;
      tickers.push(t=>{const f=Math.floor(t*8);for(let k=0;k<40;k++){const on=(k+f)%4===0?1:0.25;cols.set([on,on*0.9,on*0.6],k*3);}cg.attributes.color.needsUpdate=true;});
      const c=document.createElement('canvas');c.width=512;c.height=96;const g=c.getContext('2d');g.fillStyle='#1a1a1e';g.fillRect(0,0,512,96);g.fillStyle='#ffe8a0';g.font='bold 54px sans-serif';g.textAlign='center';g.fillText('THE GRAND',256,68);
      const m=new THREE.Mesh(new THREE.PlaneGeometry(w*0.66,1.4),reg(new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(c)})));m.position.set(cx,y+4.6+0.8,fz+s*2.82);if(s<0)m.rotation.y=Math.PI;root.add(m);}}
  {const m=ptsMat(2.2,0xffffff,{vertexColors:true});points(NE,m,NC);tickers.push((t,dt,st)=>{m.opacity=st.night*(st.hour>17||st.hour<1?1:0)*(0.85+0.15*Math.sin(t*30));});}
  {const g=group(),p=place('park');gbox(g,0xf0f0ea,0,0,0,2.2,2.6,5.6);gbox(g,0xe8402a,0,0.6,2.9,2.3,0.3,0.1);gbox(g,0x2a2c2e,1.12,1.2,-0.8,0.05,1,2.4);if(p){g.position.set(p.x+30,fy(p.x+30,p.z-26),p.z-26);g.rotation.y=Math.PI/2;}
    seasonal(g,st=>st.hour>11&&st.hour<14.5&&st.rain<0.4);}
  {const y=fy(-200,-100)+20,mat=lam(0x1a1a1a),mk=(L,wd)=>{const gg=new THREE.BoxGeometry(wd,L,0.08);gg.translate(0,L/2,0);const m=new THREE.Mesh(gg,mat);m.position.set(-200,y,-95.78);root.add(m);return m;};
    const hh=mk(0.6,0.14),mm=mk(0.95,0.09);tickers.push((t,dt,st)=>{hh.rotation.z=-(st.hour%12)/12*6.283;mm.rotation.z=-(st.hour%1)*6.283;});}
  // ===== 116 the statue on the plaza, 117 the town's sign where the road comes in =====
  {const x=-240,z=-79,y=fy(x,z);box(0xb8b4ac,x,y,z,2.4,2.2,2.4);cyl(0x4a6a5a,x,y+2.2,z,0.35,1.8);K.add('e',G.sph4,0x4a6a5a,x,y+4.25,z,{sx:0.3,sy:0.32,sz:0.3});box(0x4a6a5a,x+0.4,y+3.6,z,0.9,0.18,0.18,{rz:0.6});}
  if(MAIN){const [x0,z0]=MAIN.pts[0],x=x0+6,z=z0+16,y=fy(x,z),c=document.createElement('canvas');c.width=512;c.height=256;const g=c.getContext('2d');g.fillStyle='#2a4a3a';g.fillRect(0,0,512,256);g.strokeStyle='#e8e0c8';g.lineWidth=8;g.strokeRect(12,12,488,232);
    g.fillStyle='#f0e8d0';g.textAlign='center';g.font='bold 76px serif';g.fillText('PARADISE',256,120);g.font='34px serif';g.fillText('pop. 25,000 · elev. 0',256,190);
    for(const s of [-1,1])cyl(0x5a3a2a,x+s*2.6,y,z,0.15,3.4);const m=new THREE.Mesh(new THREE.PlaneGeometry(6,3),reg(new THREE.MeshLambertMaterial({map:new THREE.CanvasTexture(c),side:THREE.DoubleSide})));m.position.set(x,y+3.3,z);m.rotation.y=Math.PI/2;root.add(m);}

  // ===== the parks: 118 tennis courts, 119 a putting green, 120 allotments, 121 a dog park, 122 a skate park;
  // 123 a substation, 124 roadworks with amber lamps, 125 a tower crane turning over a building site =====
  const AMB=[];
  {let s=spot(-380,300,22);if(s){const [x,z,y]=s;for(const o of [-9,9]){box(0x3a6a8a,x+o,y,z,16,0.05,30);box(0xf0f0f0,x+o,y+0.05,z,0.1,0.02,30);box(0x1a1a1a,x+o,y,z,16,1,0.05);}for(const sx of [-1,1])box(0x2a4a2a,x+sx*18,y,z,0.05,3,32);mark(x,z,24);}
    s=spot(-640,330,16);if(s){const [x,z,y]=s;K.add('e',G.cyl,0x5a9a4a,x,y+0.05,z,{sx:26,sy:0.1,sz:18});for(let k=0;k<4;k++){const a=k*1.6;cyl(0xf0f0f0,x+Math.cos(a)*8,y,z+Math.sin(a)*5,0.03,1.6);box(0xe8302a,x+Math.cos(a)*8+0.3,y+1.4,z+Math.sin(a)*5,0.5,0.3,0.02);}}
    s=spot(-250,350,18);if(s){const [x,z,y]=s;for(let i=0;i<5;i++)for(let j=0;j<4;j++){box([0x5a3a22,0x4a7a3a,0x6a8a3a,0x3a5a2a][(i+j)%4],x-12+i*6,y,z-9+j*6,5,0.3,5);}box(0xb0b0a8,x+16,y,z,2,2.2,2);}
    s=spot(60,330,14);if(s){const [x,z,y]=s;for(let k=0;k<20;k++){const a=k/20*6.283;box(0x6a6c6e,x+Math.cos(a)*12,y,z+Math.sin(a)*12,0.06,1.4,3.8,{ry:-a});}
      const dg=group();for(let k=0;k<3;k++){const d=gbox(dg,[0xc89a5a,0x2a2a2a,0xe8e0d0][k],0,0,0,0.9,0.5,0.3);movers.push((t)=>{const a=t*(0.5+k*0.2)+k*2;d.position.set(x+Math.cos(a)*(5+k*2),y+0.3,z+Math.sin(a*1.3)*(4+k));d.rotation.y=-a;});}}
    s=spot(250,300,13);if(s){const [x,z,y]=s;box(0xb8b8b0,x,y,z,22,0.1,18);for(const o of [-1,1]){K.add('e',G.cyl,0xa8a8a0,x+o*6,y-1.3,z,{sx:7,sy:3,sz:7,rx:Math.PI/2});}box(0xb0b0a8,x,y,z+7,10,1.2,3);}
    s=spot(320,-260,14);if(s){const [x,z,y]=s;for(let k=0;k<3;k++){box(0x7a7c80,x-6+k*6,y,z,3.4,3.6,2.6);box(0x5a5c60,x-6+k*6,y+3.6,z,0.3,2,0.3);}
      for(let k=0;k<16;k++){const a=k/16*6.283;box(0x8a8c8e,x+Math.cos(a)*11,y,z+Math.sin(a)*8,0.05,2.6,3.6,{ry:-a});}}
    {const st=streets.filter(q=>q.w===12)[7]||streets[3],[ax,az]=st.pts[1],[bx,bz]=st.pts[2],x=(ax+bx)/2,z=(az+bz)/2,y=fy(x,z);
      for(let k=0;k<8;k++){K.add('e',G.cone,0xe86a18,x-6+k*1.7,y+0.4,z+2.5,{sx:0.3,sy:0.8,sz:0.3});AMB.push(x-6+k*1.7,y+0.95,z+2.5);}
      box(0xe8b818,x+2,y,z,4,1.8,2.4);box(0xe8b818,x+5,y+1.6,z,4,0.3,0.4,{rz:0.5});box(0x6a4a2a,x-3,y,z-2,3,0.6,2);}
    s=spot(-420,-330,20);if(s){const [x,z,y]=s;for(let f=0;f<5;f++)for(const [dx,dz] of [[-8,-6],[8,-6],[-8,6],[8,6]])box(0x9a9690,x+dx,y+f*3.2,z+dz,0.5,3.2,0.5);for(let f=1;f<=5;f++)box(0xb8b4ac,x,y+f*3.2,z,17,0.3,13);
      box(0xe8b818,x+12,y,z,1.6,46,1.6);const jib=group();gbox(jib,0xe8b818,8,0,0,40,1.2,1.2);gbox(jib,0x8a8c8e,-12,-1.4,0,4,2,2);gbox(jib,0x5a5c5e,1,0,0,2.4,2.4,2.4);const hook=gbox(jib,0x2a2c2e,22,-18,0,0.05,18,0.05);
      jib.position.set(x+12,y+46,z);movers.push((t)=>{jib.rotation.y=0.6*Math.sin(t*0.05);});}}
  {const m=ptsMat(1.6,0xffa020);points(AMB,m);tickers.push(t=>{m.opacity=Math.sin(t*5)>0?1:0.1;});}

  // ===== on the streets: 126 the street sweeper in the small hours, 127 taxis at night, 128 the mail van, 129 cyclists,
  // 130 joggers by the lake at dawn and dusk with 131 their dogs, 132 the crossing guard at the school =====
  if(MAIN){veh(0xf0f0f0,5,2.4,2.2,MAIN,3,-3.2,st=>st.hour>1&&st.hour<4.5);for(let k=0;k<3;k++)veh(0xe8c018,4.6,1.5,1.9,MAIN,10+k,k%2?3:-3,st=>st.hour>18||st.hour<2);}
  if(RING){veh(0x2a4a8a,5.5,2.6,2.2,RING,6,2.8,st=>st.hour>9&&st.hour<15&&st.dow!==0);for(let k=0;k<6;k++)veh([0xc8302a,0x2a6aa0,0x1a1a1a][k%3],1.8,1.2,0.4,RING,5+k*0.4,(k%2?1:-1)*6.2,st=>st.hour>7&&st.hour<20&&st.rain<0.3&&st.season!=='winter');}
  {const n=10,ring=[];for(let k=0;k<=72;k++){const a=k/72*6.283;ring.push([LAKE.x+Math.cos(a)*LAKE.a*1.12,LAKE.z+Math.sin(a)*LAKE.b*1.15]);}const pa=path(ring),fig=kit();
    fig.add('j',G.box,0x2a2c30,0,0.45,0,{sx:0.3,sy:0.9,sz:0.22});fig.add('j',G.box,0xe84a6a,0,1.15,0,{sx:0.42,sy:0.6,sz:0.26});fig.add('j',G.sph4,0xe8c8a8,0,1.6,0,{sx:0.13,sy:0.15,sz:0.13});const fg=fig.build().j,fm=reg(new THREE.MeshLambertMaterial({vertexColors:true}));
    const o={};for(let k=0;k<n;k++){const g=group(),j=new THREE.Mesh(fg,fm);g.add(j);if(k%2===0){const d=new THREE.Mesh(new THREE.BoxGeometry(0.7,0.4,0.25),lam(0x8a5a2a));d.position.set(1.2,0.35,0.5);g.add(d);}
      const s0=k/n*pa.L,v=2.6+0.4*(k%3);movers.push((t,dt,st)=>{g.visible=((st.hour>6&&st.hour<8.5)||(st.hour>17.5&&st.hour<19.5))&&st.rain<0.4;if(!g.visible)return;at(pa,(s0+t*v)%pa.L,o);g.position.set(o.x,o.y+Math.abs(Math.sin(t*9+k))*0.1,o.z);g.rotation.y=-o.h;});}}
  {const s=place('school');if(s){const g=group(),x=s.x+40,z=s.z-30;gbox(g,0x2a2c30,0,0,0,0.3,0.9,0.22);gbox(g,0xe8e020,0,0.9,0,0.46,0.6,0.3);gbox(g,0xe8c8a8,0,1.5,0,0.24,0.26,0.24);gbox(g,0x8a8c8e,0.35,0.5,0,0.04,1.6,0.04);
      const sg=gbox(g,0xe8302a,0.35,2.1,0,0.7,0.7,0.04);g.position.set(x,fy(x,z),z);seasonal(g,st=>((st.hour>7.3&&st.hour<8.6)||(st.hour>14.8&&st.hour<15.6))&&st.dow>0&&st.dow<6&&st.season!=='summer');}}
  // ===== 133 steam from the manholes on winter mornings =====
  {const MH=[];for(const s of streets.filter(q=>q.w===12).slice(0,12)){const p=s.pts[Math.floor(s.pts.length/2)];MH.push([p[0],fy(p[0],p[1]),p[1]]);}
    const N=30,a=new Float32Array(MH.length*N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));const m=reg(new THREE.PointsMaterial({map:TW.soft,size:3,color:0xe8eef4,transparent:true,opacity:0.5,depthWrite:false}));
    const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    movers.push((t,dt,st)=>{o.visible=st.season==='winter'&&st.hour>5&&st.hour<10;if(!o.visible)return;MH.forEach(([x,y,z],j)=>{for(let i=0;i<N;i++){const f=(t*0.25+i/N)%1;a.set([x+Math.sin(i*3.1+t*0.3)*f*1.5+st.wind*f*3,y+f*5,z+Math.cos(i*2.3)*f*1.2],(j*N+i)*3);}});g.attributes.position.needsUpdate=true;});}

  // ===== the calendar: 134 the market in the park on Saturday mornings, 135 the summer film in the park, 136 fireworks
  // over the lake on summer nights at ten, 137 the lake frozen in winter and 138 skaters on it =====
  {const p=place('park');if(p){const g=group();for(let i=0;i<8;i++){const x=p.x-50+(i%4)*12,z=p.z-34+Math.floor(i/4)*14,y=fy(x,z);gbox(g,0x8a6a4a,x,y,z,4,0.9,2);const r=gbox(g,[0xe84a3a,0xf0f0ea,0x3a7ac0,0xe8c040][i%4],x,y+2.4,z,4.6,0.15,2.8);
        for(const s of [-1,1])for(const q of [-1,1])gbox(g,0x8a8c8e,x+s*2.2,y,z+q*1.3,0.06,2.4,0.06);for(let k=0;k<4;k++)gbox(g,[0xd84a2a,0xe8a020,0x6aa03a,0x8a4ac0][(i+k)%4],x-1.5+k,y+0.9,z,0.8,0.25,1.4);}
      seasonal(g,st=>st.dow===6&&st.hour>7.5&&st.hour<13.5&&st.rain<0.5&&st.season!=='winter');
      const sc=group(),x=p.x-20,z=p.z+44,y=fy(x,z);gbox(sc,0x2a2c2e,0,0,0,0.3,10,0.3).position.x=-8;gbox(sc,0x2a2c2e,8,0,0,0.3,10,0.3);const fm=reg(new THREE.MeshBasicMaterial({color:0x8aa0c0}));const scr=gbox(sc,fm,0,3,0,16,7,0.1);sc.position.set(x,y,z);
      tickers.push((t,dt,st)=>{sc.visible=st.season==='summer'&&st.hour>20.8&&st.hour<23&&st.rain<0.2;if(sc.visible){const k=Math.floor(t*0.7);fm.color.setHSL((k*0.137)%1,0.4,0.6+0.1*Math.sin(t*13)*Math.sin(t*3.7));}});}}
  {const NB=6,NP=110,a=new Float32Array(NB*NP*3),cl=new Float32Array(NB*NP*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));g.setAttribute('color',new THREE.BufferAttribute(cl,3));
    const m=reg(new THREE.PointsMaterial({map:TW.soft,size:7,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    const D=[];for(let i=0;i<NP;i++){const u=R()*2-1,ph=R()*6.283,s=Math.sqrt(1-u*u);D.push([s*Math.cos(ph),u,s*Math.sin(ph)]);}const C=[[1,0.3,0.2],[0.3,0.6,1],[1,0.85,0.3],[0.4,1,0.5],[1,0.4,0.9],[1,1,1]];
    movers.push((t,dt,st)=>{o.visible=st.season==='summer'&&st.hour>21.9&&st.hour<22.6&&st.rain<0.2;if(!o.visible)return;for(let b=0;b<NB;b++){const P0=3.4,k=Math.floor((t+b*0.57)/P0),f=((t+b*0.57)%P0)/P0,c=C[(k+b)%6];
        const cx=LAKE.x+(hash2(k,b)-0.5)*200,cz=LAKE.z+(hash2(b,k)-0.5)*120,cy=90+40*hash2(k*3,b),r=45*Math.sqrt(f),fade=Math.max(0,1-f*1.15);
        for(let i=0;i<NP;i++){const d=D[i];a.set([cx+d[0]*r,cy+d[1]*r-14*f*f,cz+d[2]*r],(b*NP+i)*3);cl.set([c[0]*fade,c[1]*fade,c[2]*fade],(b*NP+i)*3);}}g.attributes.position.needsUpdate=true;g.attributes.color.needsUpdate=true;});}
  {const ice=new THREE.Mesh(new THREE.CircleGeometry(1,64),reg(new THREE.MeshPhongMaterial({color:0xc4d4e0,shininess:60,transparent:true,opacity:0.86})));ice.rotation.x=-Math.PI/2;ice.scale.set(LAKE.a*0.98,LAKE.b*0.98,1);ice.position.set(LAKE.x,LAKE.y+0.3,LAKE.z);root.add(ice);
    ice.userData.info=card('lake');pick.push(ice);seasonal(ice,st=>st.season==='winter');
    const sk=kit();sk.add('k',G.box,0x2a2c30,0,0.45,0,{sx:0.3,sy:0.9,sz:0.22});sk.add('k',G.box,0xffffff,0,1.15,0,{sx:0.42,sy:0.6,sz:0.26});sk.add('k',G.sph4,0xe8c8a8,0,1.6,0,{sx:0.13,sy:0.15,sz:0.13});const N=16,im=new THREE.InstancedMesh(sk.build().k,reg(new THREE.MeshLambertMaterial({vertexColors:true})),N);
    const c=new THREE.Color();for(let i=0;i<N;i++)im.setColorAt(i,c.set([0xc8302a,0x2a5a9a,0xf0f0f0,0x2a7a4a][i%4]));root.add(im);const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),one=new THREE.Vector3(1,1,1);
    movers.push((t,dt,st)=>{im.visible=st.season==='winter'&&st.hour>9&&st.hour<20;if(!im.visible)return;for(let i=0;i<N;i++){const r=0.25+0.5*hash2(i,7),w=(0.05+0.04*hash2(i,3))*(i%3?1:-1),a=t*w+i;e.set(0,-a+(w>0?-1:1)*Math.PI/2,0.15*Math.sign(w));q.setFromEuler(e);
        m4.compose(v.set(LAKE.x+Math.cos(a)*LAKE.a*r,LAKE.y+0.35,LAKE.z+Math.sin(a)*LAKE.b*r),q,one);im.setMatrixAt(i,m4);}im.instanceMatrix.needsUpdate=true;});}
  // ===== the air by season: 139 leaves blowing in autumn, 140 pollen drifting in spring, 141 fireflies on summer nights =====
  {const N=1600,a=new Float32Array(N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));const B=[];for(let i=0;i<N;i++){const x=-650+R()*1100,z=-380+R()*760;B.push([x,R()*25,z,R(),fy(x,z)]);}
    const ml=reg(new THREE.PointsMaterial({size:0.5,color:0xc8641a,transparent:true})),o=new THREE.Points(g,ml);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    const F=[];for(let i=0;i<500;i++){const p=place(i%2?'park':'field')||{x:0,z:0};F.push(p.x+(R()-0.5)*90,fy(p.x,p.z)+0.6+R()*2.5,p.z+(R()-0.5)*70);}const fm=ptsMat(1.1,0xd8ff60),fo=points(F,fm);
    movers.push((t,dt,st)=>{const au=st.season==='autumn'&&st.day>0.2,sp=st.season==='spring'&&st.day>0.2&&st.rain<0.2;o.visible=au||sp;fm.opacity=st.season==='summer'?st.night*(0.5+0.5*Math.sin(t*2.3)):0;fo.visible=fm.opacity>0;fo.position.y=0.3*Math.sin(t*0.7);
      if(!o.visible)return;ml.color.set(au?0xc8641a:0xf4f0e0);ml.size=au?0.5:0.18;const wv=0.5+3*st.wind;for(let i=0;i<N;i++){const b=B[i],x=b[0]+((t*wv*(0.6+b[3]))%1100),yy=b[1]*(au?0.4:1)+1+Math.sin(t*(1+b[3])+i)*0.6;
        a.set([x>450?x-1100:x,b[4]+yy,b[2]+Math.sin(t*0.5+i)*2],i*3);}g.attributes.position.needsUpdate=true;});}

  // ===== outside: 142 deer grazing by the valley road, 143 eagles over the ridge, 144 power lines along the valley,
  // 145 the ranger's cabin and its trailhead, 146 cloud on the slopes when the weather is down =====
  {const zc=PORTAL.zc,N=14,dk=kit();dk.add('d',G.box,0x8a5a3a,0,1.1,0,{sx:1.6,sy:0.7,sz:0.5});dk.add('d',G.box,0x8a5a3a,0.95,1.6,0,{sx:0.35,sy:0.7,sz:0.3});dk.add('d',G.box,0x6a4a2a,0,0.4,0,{sx:1.4,sy:0.8,sz:0.35});
    const im=new THREE.InstancedMesh(dk.build().d,reg(new THREE.MeshLambertMaterial({vertexColors:true})),N);root.add(im);const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),one=new THREE.Vector3(1,1,1);
    const hx=XP-2200,hz=zc+420;movers.push(t=>{for(let i=0;i<N;i++){const x=hx+Math.sin(i*2.1+t*0.004)*40+Math.cos(i)*15,z=hz+Math.cos(i*1.3+t*0.003)*30;e.set(0,i+t*0.01,0);q.setFromEuler(e);m4.compose(v.set(x,mountH(x,z),z),q,one);im.setMatrixAt(i,m4);}im.instanceMatrix.needsUpdate=true;});
    const eg=new THREE.BufferGeometry();const ea=new Float32Array(9);eg.setAttribute('position',new THREE.BufferAttribute(ea,3));const em=reg(new THREE.PointsMaterial({color:0x1a1410,size:2.4,transparent:true}));const eo=new THREE.Points(eg,em);eo.frustumCulled=false;root.add(eo);
    const ex=XP-1200,ez=zc-700,ey=mountH(ex,ez)+180;movers.push((t,dt,st)=>{eo.visible=st.day>0.3;for(let i=0;i<3;i++){const a=t*(0.08+i*0.02)+i*2;ea.set([ex+Math.cos(a)*(90+i*30),ey+i*25+Math.sin(t*0.3+i)*6,ez+Math.sin(a)*(90+i*30)],i*3);}eg.attributes.position.needsUpdate=true;});
    let prev=null;for(let x=XP-350;x>-9200;x-=320){const z=zc+130,y=Math.max(mountH(x,z),150);box(0x7a7c80,x,y,z,1.2,24,1.2);box(0x7a7c80,x,y+22,z,0.6,0.6,9);if(prev){for(const s of [-4,0,4])K.pipe('e',0x2a2c2e,prev[0],prev[1]+22,z+s,x,y+22,z+s,0.04);}prev=[x,y];}
    {const x=XP-900,z=zc+330,y=mountH(x,z);box(0x6a4a2a,x,y,z,8,3.2,6);K.add('e',G.box,0x3a3a2e,x,y+3.6,z,{sx:8.6,sy:4.4,sz:4.4,rx:Math.PI/4});box(0x6a6a66,x+14,y,z,16,0.1,12);for(let k=0;k<2;k++)box([0x3a5a3a,0x8a8c8e][k],x+10+k*6,y+0.2,z,4.2,1.5,1.8);
      cyl(0x5a3a2a,x-6,y,z+6,0.1,2);box(0x5a3a2a,x-6,y+1.6,z+6,1.6,0.8,0.08);}
    const W=[];for(let i=0;i<20000&&W.length<660;i++){const x=-6000+R()*12000,z=-7000+R()*12000,h=mountH(x,z);if(h<700||rho(x,z)<1.15)continue;W.push(x,h+40+R()*120,z);}
    const wm=reg(new THREE.PointsMaterial({map:TW.soft,size:420,color:0xdde2e8,transparent:true,depthWrite:false,opacity:0}));points(W,wm);tickers.push((t,dt,st)=>{wm.opacity=0.35*Math.min(1,st.cloud*1.6)*(0.3+0.7*st.day);});}

  // ===== the sky's maintenance gantry (147): a lamp crossing the ceiling at night on the screens' back =====
  {const g=new THREE.BufferGeometry(),a=new Float32Array(6);g.setAttribute('position',new THREE.BufferAttribute(a,3));const m=reg(new THREE.PointsMaterial({map:TW.soft,size:14,color:0xffc060,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));
    const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);out.ceiling=(t,screenY,st)=>{o.visible=st.night>0.5;const u=(t*0.004)%1,x=-1200+2400*u;for(let i=0;i<2;i++){const z=-200+i*500;a.set([x,screenY(Math.min(0.99,rho(x,z)))-6,z],i*3);}g.attributes.position.needsUpdate=true;m.opacity=Math.sin(t*3)>0?1:0.5;};}

  // ===== the last eight: 193 chimney smoke in winter, 194 kites over the field on windy days, 195 sailing dinghies in summer,
  // 196 the swimming buoys, 197 the rink's lamps round the frozen lake, 198 the plaza's Christmas tree =====
  {const CH=[];TW.H.forEach((r,i)=>{if(r[7]&&i%6===0)CH.push([r[0],fy(r[0],r[1])+r[4]+r[7]+1,r[1]]);});const N=12,a=new Float32Array(CH.length*N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));
    const m=reg(new THREE.PointsMaterial({map:TW.soft,size:3.5,color:0xb8bcc0,transparent:true,opacity:0.4,depthWrite:false}));const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);
    movers.push((t,dt,st)=>{o.visible=st.season==='winter'||(st.season==='autumn'&&(st.hour<9||st.hour>18));if(!o.visible)return;CH.forEach(([x,y,z],j)=>{for(let i=0;i<N;i++){const f=(t*0.12+i/N+j*0.37)%1;a.set([x+f*(3+8*st.wind),y+f*10,z+Math.sin(i+t*0.4)*f],(j*N+i)*3);}});g.attributes.position.needsUpdate=true;});}
  {const f=place('field');if(f){const KT=[],cols=[0xe8302a,0x2a8ae8,0xe8c018,0x3ac04a];for(let k=0;k<4;k++){const m=new THREE.Mesh(new THREE.PlaneGeometry(1.4,1.8),reg(new THREE.MeshLambertMaterial({color:cols[k],side:THREE.DoubleSide})));m.rotation.z=Math.PI/4;root.add(m);KT.push(m);}
      movers.push((t,dt,st)=>{KT.forEach((m,k)=>{m.visible=st.wind>0.35&&st.day>0.4&&st.rain<0.2&&st.season!=='winter';m.position.set(f.x-30+k*18+Math.sin(t*0.7+k)*3,f.y+22+k*3+Math.sin(t*1.3+k)*2,f.z+10+Math.cos(t*0.5+k)*3);m.rotation.y=Math.sin(t+k)*0.4;});});}}
  {const sm=reg(new THREE.MeshLambertMaterial({color:0xf8f8f4,side:THREE.DoubleSide}));for(let k=0;k<3;k++){const g=group(),hl=new THREE.Mesh(new THREE.BoxGeometry(3,0.4,1.1),lam(0xf0f0f0));g.add(hl);
      const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.Float32BufferAttribute([0,0.4,0, 0,5,0, 1.8,0.4,0],3));sg.computeVertexNormals();g.add(new THREE.Mesh(sg,sm));
      movers.push((t,dt,st)=>{g.visible=st.season==='summer'&&st.day>0.4;const a=t*(0.01+0.004*k)+k*2;g.position.set(LAKE.x+Math.cos(a)*LAKE.a*0.55,LAKE.y+0.3,LAKE.z+Math.sin(a)*LAKE.b*0.55);g.rotation.y=-a;g.rotation.x=0.12*st.wind;});}
    const BU=kit();for(let k=0;k<12;k++)BU.add('u',G.sph4,0xe86a18,LAKE.x-150+k*5,LAKE.y+0.3,LAKE.z+40-k*3,{sx:0.35,sy:0.3,sz:0.35});const bu=new THREE.Mesh(BU.build().u,reg(new THREE.MeshLambertMaterial({vertexColors:true})));root.add(bu);seasonal(bu,st=>st.season==='summer');
    const RL=[];for(let k=0;k<48;k++){const a=k/48*6.283;RL.push(LAKE.x+Math.cos(a)*LAKE.a*0.97,LAKE.y+4,LAKE.z+Math.sin(a)*LAKE.b*0.97);}const rm=ptsMat(3,0xfff4e0);points(RL,rm);tickers.push((t,dt,st)=>{rm.opacity=st.season==='winter'?st.night*(st.hour>16||st.hour<1?1:0):0;});}
  {const x=-180,z=-79,y=fy(x,z),g=group();const c=new THREE.Mesh(new THREE.ConeGeometry(3.2,10,10),lam(0x1a4a2a));c.position.set(x,y+5.6,z);g.add(c);const tr=new THREE.Mesh(new THREE.CylinderGeometry(0.35,0.35,1,6),lam(0x5a3a2a));tr.position.set(x,y+0.5,z);g.add(tr);
    const L=[],C=[];for(let k=0;k<70;k++){const f=k/70,a=k*2.4,r=3.1*(1-f);L.push(x+Math.cos(a)*r,y+1.2+f*9.6,z+Math.sin(a)*r);C.push(...[[1,0.2,0.2],[1,0.85,0.3],[0.3,0.5,1],[1,1,1]][k%4]);}const lm=ptsMat(1.2,0xffffff,{vertexColors:true}),lo=points(L,lm,C);
    seasonal(g,st=>st.season==='winter');tickers.push((t,dt,st)=>{lo.visible=st.season==='winter';lm.opacity=0.6+0.4*Math.sin(t*3);});}

  finish(K,(k,m)=>{if(k==='e'){m.userData.info=card('street');pick.push(m);}});
  out.tick=(t,dt,st)=>{for(const f of movers)f(t,dt,st);for(const f of tickers)f(t,dt,st);};
  return out;
}
