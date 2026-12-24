// Paradise: more of the levels (shape.js HALLS, RUNS and SHAFTS), each hall its own mesh with its own card:
//   oxygen, nitrogen   the atmosphere: electrolysers and the oxygen store, the air-separation column and the nitrogen
//                      store, and the blending room whose panel reads the town's air
//   undercroft         the columns that carry the town, on footings, and an industrial floor between them
//   recycle            waste: shredder, trommel, sorting, balers, the digesters and their gas holder, compost
//   refuge             the emergency life support: bunks, oxygen candles, reserve scrubbers, water, food, batteries
//   gallery, pipeway   the pipe tunnels: under the farms, and the chilled water's on to the reservoir
//   subway             one line under everything: two tracks, stations, blast doors, two trains that stop at each
//   mill, works        the mine level: the ore mill; an industrial floor with its furnace, ladle and rolling mill
//   stope1, stope2     the workings: rock pillars, muck piles, a drill rig, a loader
//   drift1, drift2     the haulage drifts and their ore trains; the skip shaft and the ventilation raise
// Machines stand between Z0 and Z1 in the halls, and behind the cut (z < ZC) in the runs and shafts.
import {ZC,RUNS,SHAFTS} from './shape.js';
import {PC} from './works.js';
export function levels2(P,H,W){
  const {THREE,G,kit,reg,root,card,pick,out,Z0,Z1,ZM,R}=P;
  const M={m:reg(new THREE.MeshLambertMaterial({vertexColors:true})),glow:reg(new THREE.MeshBasicMaterial({vertexColors:true})),
    glass:reg(new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.28,depthWrite:false,side:THREE.DoubleSide}))};
  const finish=(KC,key,mats=M)=>{const g=new THREE.Group();for(const [k,geo] of Object.entries(KC.build())){const o=new THREE.Mesh(geo,mats[k]||mats.m);if(k==='glass')o.renderOrder=3;g.add(o);}
    g.userData.info=card(key);pick.push(g);root.add(g);return g;};
  const own=(KC)=>({K:KC,
    box:(col,x,y,z,sx,sy,sz,o={},k='m')=>KC.add(k,G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz},o)),
    cyl:(col,x,y,z,r,h,k='m')=>KC.add(k,G.cyl,col,x,y+h/2,z,{sx:r,sy:h,sz:r}),
    hcyl:(col,x,y,z,r,len,ax='x',k='m')=>KC.add(k,G.cyl,col,x,y,z,ax==='x'?{sx:r,sy:len,sz:r,rz:Math.PI/2}:{sx:r,sy:len,sz:r,rx:Math.PI/2}),
    sph:(col,x,y,z,r,sy,sz)=>KC.add('m',G.sph,col,x,y,z,{sx:r,sy:sy==null?r:sy,sz:sz==null?r:sz}),
    rock:(col,x,y,z,sx,sy,sz)=>KC.add('m',G.sph4,col,x,y,z,{sx,sy,sz}),
    pipe:(col,a,b,r,k='m')=>KC.pipe(k,col,a[0],a[1],a[2],b[0],b[1],b[2],r,G.cyl),
    glow:(col,x,y,z,sx,sy,sz)=>KC.add('glow',G.box,col,x,y,z,{sx,sy,sz})});
  const part=(build,key,mats)=>{const KC=kit();build(own(KC));return finish(KC,key,mats);};
  const mover=(o,ax,a,b,v,ph=0)=>out.movers.push({o,ax,a,b,v,ph});
  const rotor=(o,ax,v)=>out.rotors.push({o,ax,v});
  const ticks=[];
  // a blast door: a steel frame striped yellow and black, its leaf run back into a pocket in the wall beside it
  const blast=(A,x,y0,h,z0,z1,leaf=true)=>{const zc=(z0+z1)/2,zl=z1-z0;
    A.box(0x4a4c4e,x,y0+h,zc,2.2,1.6,zl);A.box(0x4a4c4e,x,y0,z0+0.6,2.2,h,1.2);
    for(let i=0;i<Math.floor(zl/1.2);i++)A.box(i%2?0x1a1a1a:0xd8b020,x+1.12,y0+h+0.2,z0+0.6+i*1.2,0.06,1.2,1.2);
    for(let i=0;i<Math.floor(h/1.2);i++)A.box(i%2?0x1a1a1a:0xd8b020,x+1.12,y0+i*1.2,z0+1.25,0.06,1.2,0.06);
    if(leaf){A.box(0x6a6c70,x+2.6,y0,z0+0.9,2.4,h,1.6);for(let i=0;i<4;i++)A.box(0x8a8c8e,x+2.6,y0+1+i*(h-2)/3,z0+1.75,2.0,0.3,0.1);}
    A.glow(0xd83020,x,y0+h+2,zc,0.4,0.4,0.6);};
  // a panel of text that can change: a canvas on a plane, facing the cut
  const panel=(w,h,x,y,z,draw)=>{const c=document.createElement('canvas');c.width=512;c.height=Math.round(512*h/w);const g=c.getContext('2d'),t=new THREE.CanvasTexture(c);
    const o=new THREE.Mesh(new THREE.PlaneGeometry(w,h),reg(new THREE.MeshBasicMaterial({map:t})));o.position.set(x,y,z);o.userData.noWire=true;root.add(o);
    const redraw=s=>{draw(g,c.width,c.height,s);t.needsUpdate=true;};redraw(null);return redraw;};
  const run=k=>{const r=RUNS.find(q=>q[0]===k);return {x0:r[1],x1:r[2],y0:r[3],y1:r[4],v:r[5],z0:r[6],z1:r[7]};};

  // ================= the atmosphere: oxygen =================
  {const h=H.oxygen,KC=kit(),A=own(KC),y0=h.y0;
    // the store: five tanks in a row along the back, white with a green band, on legs
    for(let i=0;i<5;i++){const x=h.x0+22+i*13,z=Z0+10;for(let k=0;k<4;k++)A.box(0x5a5c5e,x+Math.cos(k*1.57)*2,y0,z+Math.sin(k*1.57)*2,0.3,3,0.3);
      A.cyl(0xeeeeea,x,y0+3,z,2.6,16);A.sph(0xeeeeea,x,y0+19,z,2.6,1.2);A.sph(0xeeeeea,x,y0+3,z,2.6,1.0);A.cyl(0x2a9a4a,x,y0+12,z,2.65,0.9);
      A.pipe(0x2a9a4a,[x,y0+20,z],[x,y0+24,z],0.2);A.pipe(0x2a9a4a,[x,y0+24,z],[h.x0+2,y0+24,z],0.25);}
    // the electrolysers: water in, oxygen and hydrogen out; the rectifiers that feed them; the hydrogen vent stack
    for(let i=0;i<3;i++){const z=ZM+i*7-4,x=h.x0+110;A.box(0x3a3c40,x,y0,z,30,0.4,3);for(let k=0;k<26;k++)A.box(k%2?0xc8ccd0:0x8a8c90,x-13+k*1.04,y0+0.4,z,0.5,2.4,2.4);
      A.box(0x2a5a9a,x+17,y0,z,3,2.6,2.4);A.glow(0x80ff9a,x+18.52,y0+2,z,0.04,0.3,1.2);
      A.pipe(0x2a9a4a,[x-14,y0+3.2,z],[x-14,y0+8,z],0.18);A.pipe(0xc02a20,[x+14,y0+3.2,z],[x+14,y0+10,z],0.15);}
    A.pipe(0x2a9a4a,[h.x0+96,y0+8,ZM-4],[h.x0+96,y0+8,ZM+10],0.25);A.pipe(0xc02a20,[h.x0+124,y0+10,ZM-4],[h.x0+124,y0+10,ZM+10],0.2);
    A.pipe(0xc02a20,[h.x0+124,y0+10,ZM+3],[h.x0+124,h.y1+h.v-0.5,ZM+3],0.3);
    for(let i=0;i<4;i++)A.box(0x3a3c40,h.x1-30+i*5,y0,ZM+14,3.4,2.4,1.8);
    // the compressors that fill the store, and the manifold west to the air plant
    for(let i=0;i<2;i++){A.box(0x3a3c40,h.x0+60+i*14,y0,ZM+8,10,0.5,3);A.hcyl(0x2a9a4a,h.x0+58+i*14,y0+1.8,ZM+8,1.1,5);A.hcyl(0x3a3c40,h.x0+64+i*14,y0+1.6,ZM+8,0.9,3);}
    A.pipe(0x2a9a4a,[h.x0+0.5,y0+8,ZM],[h.x0+96,y0+8,ZM],0.4);
    A.box(0xc02a20,h.x0+40,y0+6,Z1-0.6,6,1.2,0.1,{},'glow');W.walk(h.x0+6,Z1-1.6,h.x1-6,Z1-1.6,y0+9,{w:1.2,hang:h.y1});
    blast(A,h.x1-2,y0,7,ZM+6,ZM+16);finish(KC,'oxygen');}

  // ================= the atmosphere: nitrogen, and the blending room =================
  {const h=H.nitrogen,KC=kit(),A=own(KC),y0=h.y0;
    // the air-separation unit: the main compressor, the sieves that strip water and CO2, the cold box with its column
    A.box(0x3a3c40,h.x0+30,y0,ZM-8,20,0.6,5);A.hcyl(0x2a5a9a,h.x0+26,y0+2.8,ZM-8,2.2,10);A.hcyl(0x3a3c40,h.x0+36,y0+2.6,ZM-8,1.6,6);
    for(let i=0;i<2;i++){A.hcyl(0xd0d0c8,h.x0+30,y0+2.4,ZM+4+i*7,2,12);for(const dx of [-4,4])A.box(0x5a5c5e,h.x0+30+dx,y0,ZM+4+i*7,0.4,1.6,2.6);}
    A.box(0xc8ccd0,h.x0+62,y0,ZM-4,8,52,8);for(let y=y0+6;y<y0+52;y+=8)A.box(0x8a8c90,h.x0+62,y,ZM-4,8.3,0.3,8.3);
    A.pipe(0xe0e4e8,[h.x0+36,y0+4,ZM-8],[h.x0+58,y0+4,ZM-8],0.5);A.pipe(0x6a7a9a,[h.x0+66,y0+44,ZM-4],[h.x0+90,y0+44,ZM-4],0.35);
    // the nitrogen store: four long tanks on saddles, grey, and the liquid tank with its vaporiser
    for(let r=0;r<2;r++)for(let c=0;c<2;c++){const x=h.x0+112,y=y0+2.6+r*5,z=Z0+8+c*5.2;A.hcyl(0x7a7c80,x,y,z,2.3,26);A.sph(0x7a7c80,x-13,y,z,2.3,2.3,2.3);A.sph(0x7a7c80,x+13,y,z,2.3,2.3,2.3);}
    for(const dx of [-9,0,9])A.box(0x4a4c4e,h.x0+112+dx,y0,Z0+10.6,0.6,0.6,10.4);
    A.cyl(0xeeeeea,h.x0+95,y0,ZM+10,3,22);A.sph(0xeeeeea,h.x0+95,y0+22,ZM+10,3,1);for(let i=0;i<10;i++)A.box(0xd8dcdc,h.x0+102+i,y0,ZM+10,0.12,6,2.4);
    // the blending room: a glass box where the oxygen and nitrogen lines meet the air plant's, their flow controllers,
    // the analysers; its panel reads the town's air
    const bx=h.x1-36;A.box(0x8aa0b0,bx,y0,ZM+4,52,4.4,22,{},'glass');A.box(0x5a5c5e,bx,y0+4.4,ZM+4,52.4,0.3,22.4);
    for(let i=0;i<8;i++){A.box(0x3a3c40,bx-20+i*5.5,y0,ZM-2,1.2,1.6,1.2);A.glow(i%2?0x80ff9a:0xffc040,bx-20+i*5.5,y0+1.2,ZM-1.38,0.4,0.2,0.04);}
    A.pipe(0x2a9a4a,[bx-24,y0+2.4,ZM-4],[bx+24,y0+2.4,ZM-4],0.25);A.pipe(0x6a7a9a,[bx-24,y0+3.1,ZM-4.6],[bx+24,y0+3.1,ZM-4.6],0.25);A.pipe(0xe8e0c0,[bx-24,y0+3.8,ZM-5.2],[bx+24,y0+3.8,ZM-5.2],0.3);
    A.pipe(0xe8e0c0,[bx-24,y0+3.8,ZM-5.2],[h.x0+0.5,y0+30,ZM-5.2],0.4);
    for(let r=0;r<2;r++)for(let i=0;i<4;i++)A.box(0x3a3c40,bx-15+i*9,y0,ZM+8+r*6,5,0.9,1.6);
    A.box(0x101418,bx,y0+0.4,ZM+14.6,30,3.6,0.2);
    W.walk(h.x0+6,Z1-1.6,h.x1-6,Z1-1.6,y0+9,{w:1.2,hang:h.y1});W.walk(h.x0+56,ZM-9,h.x0+68,ZM-9,y0+26,{w:1.2,hang:h.y1});
    blast(A,h.x0+2,y0,7,ZM+6,ZM+16);finish(KC,'nitrogen');
    // the panel: the town's air, read every few seconds, wandering a little as the plant trims it
    const draw=panel(28,3.2,bx,y0+2.2,ZM+14.75,(g,w,hh,s)=>{g.fillStyle='#08100c';g.fillRect(0,0,w,hh);g.font='bold 22px monospace';g.fillStyle='#7aff9a';
      const t=s?s.t:0,j=a=>(Math.sin(t*0.7+a)*0.5+Math.sin(t*0.23+a*2)*0.5);
      g.fillText('ATMOSPHERE · TOWN',12,24);g.fillStyle='#e8f0e0';
      g.fillText('O2 '+(20.9+0.08*j(1)).toFixed(2)+'%  N2 '+(78.08-0.08*j(1)).toFixed(2)+'%',12,50);
      g.fillText('CO2 '+(0.04+0.006*(s?s.co2:0)).toFixed(3)+'%  '+(101.3+0.2*j(3)).toFixed(1)+' kPa',12,74);});
    let last=-9;ticks.push((t,dt,st)=>{if(t-last>2){last=t;draw({t,co2:st?1-st.day:0});}});}

  // ================= the undercroft: the columns, and an industrial floor between them =================
  {const h=H.undercroft,KC=kit(),A=own(KC),y0=h.y0,top=h.y1+h.v,mid=y0+24;
    // the columns, on a grid of 46 m by three rows: footing, shaft, flared head under the rock; a strain gauge on each
    for(let x=h.x0+28;x<h.x1-20;x+=46)for(const z of [Z0+9,ZM,Z1-9]){A.box(0x8a8880,x,y0,z,9,1.6,9);A.box(0xa8a49c,x,y0+1.6,z,5,top-y0-4.6,5);
      A.box(0xa8a49c,x,top-3,z,8,3,8);A.box(0x9a968e,x,top-4.2,z,6.4,1.2,6.4);A.glow(0x60ff90,x+2.52,y0+8,z,0.04,0.3,0.3);A.glow(0x60ff90,x+2.52,mid+8,z,0.04,0.3,0.3);}
    // the industrial floor: a slab on beams between the columns; on it the fabrication shop, below it the spares
    A.box(0x8a8880,(h.x0+h.x1)/2,mid-0.8,ZM,h.x1-h.x0-6,0.8,Z1-Z0+2);for(let x=h.x0+5;x<h.x1-3;x+=23)A.box(0x6a6864,x,mid-2,ZM,1,1.2,Z1-Z0+2);
    A.box(0xc8a020,(h.x0+h.x1)/2,mid+0.01,Z1-3,h.x1-h.x0-20,0.04,0.4);
    for(let i=0;i<14;i++){const x=h.x0+40+i*60,z=ZM-14+(i%3)*12;
      if(i%3===0){A.box(0x4a6a8a,x,mid,z,6,1.6,1.6);A.hcyl(0x8a8c8e,x,mid+2,z,0.4,5);A.box(0x3a3c40,x-2.6,mid+1.6,z,1.2,1.4,1.4);}     // a lathe
      else if(i%3===1){A.box(0x4a6a8a,x,mid,z,3,2.2,3);A.box(0x4a6a8a,x,mid+2.2,z-1,1.4,2.6,1.2);A.box(0x8a8c8e,x,mid+3,z,0.6,0.8,0.6);}   // a mill
      else{A.box(0x8a3a2a,x,mid,z,3.6,5,2.4);A.box(0x3a3c40,x,mid+2.2,z+1.3,2.4,1.4,0.4);}}                                                    // a press
    for(let i=0;i<10;i++)A.box(0xc8b090,h.x0+60+i*80,mid,ZM+16,6,1.0,2.4);
    // below the floor: pallet racks of spares, a forklift lane, the sump and its pumps
    for(let i=0;i<9;i++){const x=h.x0+60+i*90;for(const z of [ZM-12,ZM+10]){for(const dx of [-8,8])A.box(0xd86a20,x+dx,y0,z,0.3,10,1.6);
      for(let k=0;k<4;k++){A.box(0x2a5a9a,x,y0+1+k*2.6,z,16.4,0.2,1.7);A.box(k%2?0xb89a6a:0x8a8c90,x,y0+1.2+k*2.6,z,14,1.4,1.4);}}}
    for(let i=0;i<4;i++){A.box(0x3a3c40,h.x1-60+i*8,y0,Z1-6,2,1.2,1.2);A.pipe(0x6a4a2a,[h.x1-60+i*8,y0+1.2,Z1-6],[h.x1-60+i*8,mid-2,Z1-6],0.12);}
    W.stair(h.x0+12,Z1-3,y0,mid,0,{w:1.4});W.walk(h.x0+6,Z1-1.6,h.x1-6,Z1-1.6,mid+9,{w:1.2,hang:top-2});
    finish(KC,'undercroft');}

  // ================= recycling =================
  {const h=H.recycle,KC=kit(),A=own(KC),y0=h.y0;
    // the line: tipping floor, shredder, trommel, the sorting belts, the balers and their bales
    A.box(0x5a5650,h.x0+20,y0,ZM,30,1.0,30);for(let i=0;i<14;i++)A.rock([0x6a8aa0,0x8a6a4a,0x9a9a8a,0x5a7a5a][i%4],h.x0+12+(i*7)%26,y0+1.6,ZM-10+(i*11)%22,1.6+(i%3),1+(i%2),1.6);
    A.box(0x3a3c40,h.x0+48,y0,ZM,8,5,7);A.box(0x6a6c70,h.x0+48,y0+5,ZM,6,2,5);
    A.box(0x3a3c40,h.x0+75,y0,ZM,22,1.4,4);
    for(let r=0;r<3;r++){const z=ZM-12+r*12;A.box(0x2a2c30,h.x0+150,y0+1.6,z,110,0.3,1.8);for(let x=h.x0+100;x<h.x0+200;x+=8)A.box(0x5a5c5e,x,y0,z,0.3,1.6,1.6);
      for(let k=0;k<4;k++){A.box(0x2a5a9a,h.x0+115+k*24,y0+2.2,z,3,2.4,3);A.glow(0x80ff9a,h.x0+115+k*24,y0+3.8,z+1.52,0.5,0.15,0.04);}}
    for(let i=0;i<2;i++){A.box(0x4a7a4a,h.x0+215+i*14,y0,ZM+12,6,4,3.4);}
    for(let i=0;i<24;i++)A.box([0x3a6ab0,0xa8acb0,0x9a7a4a,0x5a8a3a][i%4],h.x0+212+(i%6)*2.2,y0+Math.floor(i/6)%2*1.2,ZM-14+Math.floor(i/12)*4,2,1.2,1.2);
    // the digesters: food and farm waste to gas; the gas holder; the compost rows
    for(let i=0;i<2;i++){const x=h.x1-120+i*22;A.cyl(0x6a5a3a,x,y0,ZM-6,8,11);A.sph(0x7a6a4a,x,y0+11,ZM-6,8,3);A.pipe(0xd8c020,[x,y0+14,ZM-6],[x,y0+16,ZM-6],0.25);A.pipe(0xd8c020,[x,y0+16,ZM-6],[h.x1-60,y0+16,ZM-6],0.25);}
    A.sph(0xe8e8e2,h.x1-60,y0+6,ZM-6,6);A.cyl(0x5a5c5e,h.x1-60,y0,ZM-6,6.2,0.8);
    for(let i=0;i<4;i++)A.rock(0x5a4a30,h.x1-130+i*22,y0+0.2,ZM+14,9,1.8,2.2);
    W.walk(h.x0+6,Z1-1.6,h.x1-6,Z1-1.6,y0+8,{w:1.2,hang:h.y1});
    blast(A,h.x1-2,y0,6,ZM+8,ZM+16);finish(KC,'recycle');
    {const f=part(B=>{B.hcyl(0x7a7c70,0,0,0,2.2,18);for(let k=0;k<6;k++)B.box(0x5a5c5e,-8+k*3.2,0,0,0.3,4.6,4.6,{rx:k*0.5});},'recycle');f.position.set(h.x0+75,y0+3.8,ZM);rotor(f,'x',0.8);}
    {const f=part(B=>{for(let k=0;k<4;k++)B.box(0xa8acb0,0,0,0,0.4,4.2,0.6,{rx:k*Math.PI/4});},'recycle');f.position.set(h.x0+52.1,y0+3,ZM);rotor(f,'x',6);}
    // what rides the belts
    for(let r=0;r<3;r++)for(let k=0;k<5;k++){const o=part(B=>B.box([0x3a6ab0,0xa8acb0,0x9a7a4a][(r+k)%3],0,0,0,0.8,0.5,0.8),'recycle');o.position.set(h.x0+100,y0+2.15,ZM-12+r*12);mover(o,'x',h.x0+98,h.x0+202,0.02,k*1.25+r);}}

  // ================= the refuge =================
  {const h=H.refuge,KC=kit(),A=own(KC),y0=h.y0;
    // bunks, three high, for two thousand; the scrubbers and oxygen candles that keep them alive with the plant down
    for(let r=0;r<3;r++)for(let i=0;i<14;i++){const x=h.x0+30+i*9,z=Z0+8+r*8;for(const dx of [-3.8,3.8])for(const dz of [-0.9,0.9])A.box(0x5a6a5a,x+dx,y0,z+dz,0.15,6,0.15);
      for(let k=0;k<3;k++){A.box(0x5a6a5a,x,y0+0.6+k*1.9,z,7.8,0.12,1.9);A.box(0x8a9a7a,x,y0+0.72+k*1.9,z,7.4,0.2,1.7);}}
    for(let i=0;i<6;i++){const x=h.x1-120+i*10;A.box(0xe0e0dc,x,y0,ZM+10,3,2.6,2);for(let k=0;k<3;k++)A.cyl(0x6a7a8a,x-1+k,y0+2.6,ZM+10,0.35,0.9);A.glow(0x80ff9a,x+1.52,y0+2,ZM+11.02,0.04,0.3,0.4);}
    for(let i=0;i<5;i++)for(let k=0;k<12;k++)A.cyl(0xd8b020,h.x1-60+i*4+(k%4)*0.8,y0+0.2+Math.floor(k/4)*0.9,ZM-6+(k%3)*0.8,0.3,0.8);
    for(let i=0;i<5;i++)A.box(0x8a6a3a,h.x1-60+i*4,y0,ZM-5.2,3.4,0.2,3);
    for(let i=0;i<4;i++){A.cyl(0x2a6ab0,h.x1-25+(i%2)*6,y0,ZM-12+Math.floor(i/2)*6,2.2,5);}
    for(let i=0;i<8;i++)A.box(0xb89a6a,h.x1-100+i*5,y0,ZM-12,4,2,2.4);
    for(let i=0;i<10;i++){A.box(0x3a3c40,h.x1-40+i*2.6,y0,Z1-6,2.2,2,1.2);A.glow(0x60ff90,h.x1-40+i*2.6,y0+1.6,Z1-5.38,0.3,0.15,0.04);}
    for(let x=h.x0+10;x<h.x1;x+=20)A.glow(0xff3020,x,h.y1-1,Z1-2,1.2,0.3,0.3);
    A.box(0x101214,h.x0+60,h.y1-5,Z0-0.8,40,3,0.2);A.glow(0x40ff80,h.x0+60,h.y1-3.5,Z0-0.6,36,2,0.05);
    blast(A,h.x0+2,y0,6,ZM+6,ZM+14);blast(A,h.x1-2,y0,6,ZM+6,ZM+14);finish(KC,'refuge');}

  // ================= the pipe tunnels =================
  {const r=run('gallery'),KC=kit(),A=own(KC),zb=r.z0+0.8;
    const pipes=[[PC.potable,0.35],[PC.raw,0.35],[PC.ret,0.3],[PC.sludge,0.3],[PC.air,0.5],[PC.gas,0.2],[PC.chem,0.15],[PC.steam,0.3],[PC.fire,0.25]];
    pipes.forEach(([c,rr],i)=>{const y=r.y0+0.8+(i%5)*1.05,z=zb+0.5+Math.floor(i/5)*1.3;A.pipe(c,[r.x0+0.5,y,z],[r.x1-0.5,y,z],rr);});
    for(let x=r.x0+4;x<r.x1;x+=6)A.box(0x5a5c5e,x,r.y0,zb+1,0.2,r.y1-r.y0+0.5,0.2);
    for(let k=0;k<2;k++)A.box(0xb89a2a,(r.x0+r.x1)/2,r.y1-0.4-k*0.6,ZC-2.5,r.x1-r.x0-1,0.12,1.4);
    for(let x=r.x0+10;x<r.x1;x+=20)A.glow(0xfff0d0,x,r.y1+0.6,ZC-3,3,0.15,0.4);
    finish(KC,'gallery');}
  {const r=run('pipeway'),KC=kit(),A=own(KC);
    A.pipe(0x2a6ab0,[r.x0+0.5,r.y0+1.4,r.z0+1.6],[r.x1-0.5,r.y0+1.4,r.z0+1.6],1);A.pipe(0xb04a3a,[r.x0+0.5,r.y0+3.8,r.z0+1.6],[r.x1-0.5,r.y0+3.8,r.z0+1.6],1);
    for(let x=r.x0+6;x<r.x1;x+=12)A.box(0x5a5c5e,x,r.y0,r.z0+1.6,0.4,5,2.4);
    for(let x=r.x0+10;x<r.x1;x+=20)A.glow(0xfff0d0,x,r.y1+0.8,ZC-2,3,0.15,0.4);
    finish(KC,'pipeway');}

  // ================= the subway =================
  {const r=run('subway'),KC=kit(),A=own(KC),y0=r.y0,TZ=[ZC-7.2,ZC-1.8];
    const SX=[[-2380,'Power'],[-1500,'Reactors'],[-1050,'Archive'],[-290,'Deep lift'],[330,'Skip'],[900,'Undercroft'],[1700,'Reservoir'],[2330,'Refuge']];
    // the tracks: two rails and a third on each, sleepers every two metres
    for(const z of TZ){for(const dz of [-0.72,0.72])A.box(0x8a8c90,(r.x0+r.x1)/2,y0+0.3,z+dz,r.x1-r.x0-2,0.18,0.1);A.box(0xc8a020,(r.x0+r.x1)/2,y0+0.3,z+1.25,r.x1-r.x0-2,0.15,0.12);
      for(let x=r.x0+2;x<r.x1-1;x+=2)A.box(0x5a5650,x,y0,z,0.3,0.3,2.2);}
    // the walls' pipes and cables, the tunnel's lamps
    for(let k=0;k<4;k++)A.pipe([PC.potable,PC.fire,PC.air,0x3a3c3e][k],[r.x0+1,y0+2+k*0.8,r.z0+0.5],[r.x1-1,y0+2+k*0.8,r.z0+0.5],0.22);
    for(let k=0;k<3;k++)A.box(0xb89a2a,(r.x0+r.x1)/2,r.y1+1.8-k*0.4,r.z0+1.4,r.x1-r.x0-2,0.08,0.8);
    for(let x=r.x0+8;x<r.x1;x+=24)A.glow(0xfff0d0,x,r.y1+2.6,ZC-4.5,2.4,0.12,0.4);
    // the stations: an island platform, its lamps, benches, a stair up to the halls, its name
    for(const [sx,name] of SX){A.box(0x9a968e,sx,y0,ZC-4.5,90,1.1,2.1);A.box(0xd8c020,sx,y0+1.11,ZC-5.5,90,0.02,0.15);A.box(0xd8c020,sx,y0+1.11,ZC-3.5,90,0.02,0.15);
      for(let x=sx-40;x<=sx+40;x+=10)A.glow(0xfff4e0,x,r.y1+2.2,ZC-4.5,4,0.15,0.6);
      for(let k=-2;k<=2;k++)A.box(0x6a4a2a,sx+k*14+4,y0+1.1,ZC-4.5,2.4,0.5,0.6);
      for(let k=-1;k<=1;k+=2)A.box(0x5a5c5e,sx+k*22,y0+1.1,ZC-4.5,0.25,2.8,0.25);
      A.box(0x3a3c3e,sx-38,y0+1.1,ZC-4.5,6,3,1.2);
      const c=document.createElement('canvas');c.width=256;c.height=48;const g=c.getContext('2d');g.fillStyle='#1a3a6a';g.fillRect(0,0,256,48);g.fillStyle='#f0f0f0';g.font='bold 30px sans-serif';g.fillText(name.toUpperCase(),12,35);
      for(const dx of [-22,22]){const o=new THREE.Mesh(new THREE.PlaneGeometry(6,1.1),reg(new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(c)})));o.position.set(sx+dx,y0+4.2,ZC-4.5+0.15);o.userData.noWire=true;root.add(o);}}
    // the blast doors that can close the line in sections
    for(const x of [-1900,-700,620,2000])blast(A,x,y0,r.y1-y0+1.5,r.z0+0.2,ZC-0.3);
    finish(KC,'subway');
    // the trains: four cars each, one to a track, running end to end and stopping at every station
    const train=()=>part(B=>{for(let c=0;c<4;c++){const x=-28.5+c*19;B.box(0xc8ccd0,x,0,0,18,3.4,2.9);B.box(0xc02a20,x,0.9,0,18.05,0.3,2.95);
        for(let k=0;k<5;k++){B.glow(0xfff4c0,x-7+k*3.5,2.0,1.47,2.4,0.9,0.04);B.glow(0xfff4c0,x-7+k*3.5,2.0,-1.47,2.4,0.9,0.04);}
        B.box(0x2a2c30,x,3.4,0,16,0.3,1.4);}
      B.glow(0xfff8e0,38.2,1.6,0.8,0.1,0.4,0.5);B.glow(0xfff8e0,38.2,1.6,-0.8,0.1,0.4,0.5);B.glow(0xff2010,-38.2,1.6,0.8,0.1,0.4,0.5);B.glow(0xff2010,-38.2,1.6,-0.8,0.1,0.4,0.5);},'train');
    const xs=SX.map(s=>s[0]),dwell=18,spd=22,legs=[];let T=0;
    const order=[...xs.keys(),...[...xs.keys()].reverse().slice(1,-1)];
    for(let i=0;i<order.length;i++){const a=xs[order[i]],b=xs[order[(i+1)%order.length]],d=Math.abs(b-a)/spd+8;legs.push([T,a,a,dwell]);T+=dwell;legs.push([T,a,b,d]);T+=d;}
    const posAt=tt=>{tt=((tt%T)+T)%T;for(const [t0,a,b,d] of legs)if(tt<t0+d){const f=(tt-t0)/d,e=f*f*(3-2*f);return [a+(b-a)*e,Math.sign(b-a)];}return [xs[0],1];};
    const trains=TZ.map((z,i)=>{const o=train();o.position.set(xs[0],y0+0.55,z);return {o,ph:i*T*0.5};});
    ticks.push(t=>{for(const tr of trains){const [x,d]=posAt(t+tr.ph);tr.o.position.x=x;if(d)tr.o.rotation.y=d>0?0:Math.PI;}});}

  // ================= the mine level: the mill =================
  {const h=H.mill,KC=kit(),A=own(KC),y0=h.y0;
    // the ore bin under the skip's tip, the jaw crusher, the belt up to the mill
    A.box(0x5a5c5e,h.x1-30,y0+12,ZM,14,10,14);for(const dx of [-6,6])for(const dz of [-6,6])A.box(0x4a4c4e,h.x1-30+dx,y0,ZM+dz,0.6,12,0.6);
    A.box(0x3a3c40,h.x1-30,y0,ZM,8,5,6);A.box(0x8a6a2a,h.x1-30,y0+5,ZM,6,1.2,4);
    A.pipe(0x2a2c30,[h.x1-36,y0+3,ZM],[h.x0+150,y0+14,ZM],0.6);for(let i=0;i<8;i++){const f=i/7,x=h.x1-36+(h.x0+150-h.x1+36)*f;A.box(0x5a5c5e,x,y0,ZM,0.4,3+11*f,1.6);}
    // the cyclones, the flotation cells (froth on top), the thickener, the filter press, the concentrate
    for(let i=0;i<4;i++)KC.add('m',G.cone,0xd0d0c8,h.x0+112+i*3,y0+10,ZM+12,{sx:1.2,sy:-3.4,sz:1.2});
    for(let i=0;i<8;i++){const x=h.x0+170+i*9;A.box(0x4a6a8a,x,y0,ZM-12,7,4,7);A.box(0xd8d8c8,x,y0+4,ZM-12,6.6,0.4,6.6);A.box(0x3a3c40,x,y0+4.4,ZM-12,1,1.8,1);}
    A.cyl(0x6a6c70,h.x0+60,y0,ZM+6,13,3.2);A.cyl(0x5a4a3a,h.x0+60,y0+3,ZM+6,12.4,0.3);A.box(0x8a8c90,h.x0+60,y0+3.6,ZM+6,26,0.6,1.2);
    A.box(0x2a5a9a,h.x0+30,y0,ZM-14,14,3.6,3.4);for(let k=0;k<20;k++)A.box(0x8a8c90,h.x0+24+k*0.6,y0+0.5,ZM-14,0.2,2.8,3.6);
    A.rock(0x8a6a3a,h.x0+30,y0,ZM+16,9,3.5,4);
    W.walk(h.x0+6,Z1-1.6,h.x1-6,Z1-1.6,y0+9,{w:1.2,hang:h.y1});blast(A,h.x0+2,y0,6,ZM+8,ZM+16);
    finish(KC,'mill');
    // the ball mill, turning, and its girth gear
    const ml=part(B=>{B.hcyl(0x8a8c90,0,0,0,4.6,12,'z');B.hcyl(0xd8a030,0,0,0,5.2,0.6,'z');for(let k=0;k<8;k++)B.box(0x5a5c5e,0,0,0,0.4,9.4,12.2,{rz:k*Math.PI/8});},'mill');
    ml.position.set(h.x0+150,y0+6.2,ZM-2);rotor(ml,'z',0.35);
    // the thickener's rake bridge, slowly round
    const rk=part(B=>{B.box(0x8a8c90,0,0,0,24,0.4,0.8);B.box(0x3a3c40,0,0.4,0,1.4,1.4,1.4);},'mill');rk.position.set(h.x0+60,y0+4.2,ZM+6);rotor(rk,'y',0.08);}

  // ================= the mine level: the works, an industrial floor =================
  let pour=null;
  {const h=H.works,KC=kit(),A=own(KC),y0=h.y0,mid=y0+14;
    // the foundational columns, and the mezzanine they carry along the back
    for(let x=h.x0+20;x<h.x1-10;x+=40){for(const z of [Z0+6,ZM-4]){A.box(0x8a8880,x,y0,z,6,1.2,6);A.box(0xa8a49c,x,y0+1.2,z,3.4,h.y1+h.v-y0-3.2,3.4);A.box(0xa8a49c,x,h.y1+h.v-3,z,5.4,2,5.4);}}
    A.box(0x8a8880,(h.x0+h.x1)/2,mid-0.6,(Z0+ZM)/2-2,h.x1-h.x0-8,0.6,ZM-Z0+2);W.walk(h.x0+8,ZM+4.2,h.x1-8,ZM+4.2,mid,{w:1.2,rails:[1]});
    for(let i=0;i<14;i++){const x=h.x0+30+i*46,z=Z0+8+(i%2)*10;A.box(0x4a6a8a,x,mid,z,5,1.6,1.8);A.box(0x4a6a8a,x+2,mid+1.6,z,1.2,2.2,1.2);A.glow(0x80c0ff,x-2,mid+1.8,z+0.92,0.5,0.3,0.04);}
    W.stair(h.x0+14,ZM+2,y0,mid,0,{w:1.4});
    // the furnace: an arc furnace, its roof and three electrodes; the casting bay; the rolling mill; the press; the stock
    const fx=h.x0+90;A.cyl(0x3a3c40,fx,y0,ZM+12,4.2,4.4);A.cyl(0x5a5c5e,fx,y0+4.4,ZM+12,4.4,0.8);for(let k=0;k<3;k++)A.cyl(0x1a1a1a,fx+Math.cos(k*2.1)*1.4,y0+5.2,ZM+12+Math.sin(k*2.1)*1.4,0.35,5);
    A.box(0x3a3c40,fx,y0+5,ZM+10,1.2,6,0.6);for(let i=0;i<8;i++)A.box(0x4a4c4e,fx+20+i*4,y0,ZM+12,3,1.2,2);
    for(let i=0;i<5;i++){const x=h.x0+200+i*16;A.box(0x3a3c40,x,y0,ZM+12,3,6,5);A.hcyl(0x8a8c90,x,y0+2.2,ZM+12,0.9,5.4,'z');A.hcyl(0x8a8c90,x,y0+4.1,ZM+12,0.9,5.4,'z');}
    A.box(0x2a2c30,h.x0+232,y0+1.6,ZM+12,90,0.3,2);
    A.box(0x8a3a2a,h.x1-120,y0,ZM+12,8,12,6);A.box(0x3a3c40,h.x1-120,y0+5,ZM+12,6,2,4.6);
    for(let i=0;i<30;i++)A.box(i%3?0x8a8c90:0x6a6c70,h.x1-80+(i%10)*3,y0+Math.floor(i/10)*0.5,ZM+12,2.6,0.45,3.4);
    for(let i=0;i<12;i++)A.box(0xb06a3a,h.x1-40+(i%4)*1.2,y0+Math.floor(i/4)*0.6,ZM+16,0.9,0.55,6);
    blast(A,h.x1-2,y0,7,ZM+6,ZM+16);finish(KC,'works');
    // the furnace's mouth and the pour, glowing and flickering; the ladle on the crane, between the furnace and the moulds
    const gm=reg(new THREE.MeshBasicMaterial({vertexColors:true}));pour={m:gm};
    part(B=>{B.glow(0xffa030,fx,y0+3.4,ZM+16.2,2.4,1.4,0.1);for(let i=0;i<8;i++)B.glow(0xff7020,fx+20+i*4,y0+1.25,ZM+12,2.4,0.05,1.4);},'works',{m:gm,glow:gm});
    const cr=part(B=>{B.box(0xd8a030,0,0,0,4,2.4,Z1-Z0-2);B.box(0x3a3c3e,0,-2,8,2.6,1.6,3);B.pipe(0x2a2a2a,[0,-2,8],[0,-10,8],0.06);B.cyl(0x4a4c4e,0,-14,8,1.8,3.6);B.glow(0xff8030,0,-10.5,8,2.6,0.2,2.6);},'works');
    cr.position.set(fx,h.y1-1,ZM);mover(cr,'x',fx,fx+48,0.01);}

  // ================= the mine level: the stopes =================
  for(const k of ['stope1','stope2']){const h=H[k],KC=kit(),A=own(KC),y0=h.y0,w=h.x1-h.x0;
    // room and pillar: the ore taken, the pillars left to hold the back up; muck piles; bolts and mesh on the walls
    for(let i=0;i<3;i++)for(const z of [Z0+12,ZM+8]){const x=h.x0+w*(0.2+i*0.3);A.rock(0x6a645a,x,y0+(h.y1-y0)/2,z,7+R()*2,(h.y1-y0)/2+h.v,6+R()*2);}
    for(let i=0;i<5;i++)A.rock(0x7a6a4a,h.x0+12+R()*(w-24),y0,ZM-14+R()*30,4+R()*4,1.5+R()*2,4+R()*3);
    for(let x=h.x0+3;x<h.x1-2;x+=2.5)for(let y=y0+3;y<h.y1;y+=2.5)A.box(0x3a3a3a,x,y,Z0-5.4,0.25,0.25,0.25);
    A.box(0x8a8c8e,(h.x0+h.x1)/2,(y0+h.y1)/2,Z0-5.6,w-4,h.y1-y0-4,0.05,{},'glass');
    // the drill rig: a carrier, two booms raised to the face
    {const x=h.x0+w*0.35,z=ZM-6;A.box(0xd8a030,x,y0+0.6,z,7,2.2,2.6);A.box(0x2a2c30,x-1,y0+2.8,z,2.6,1.6,2.4);for(const s of [-1,1])A.pipe(0xd8a030,[x+3,y0+2.2,z+s*0.8],[x+9,y0+7,z+s*1.4],0.2);
      for(const s of [-1,1])for(const dx of [-2.2,2.2])A.cyl(0x1a1a1a,x+dx,y0,z+s*1.35,0.6,1.2);}
    // the ventilation duct in from the raise; the lamps on their string
    A.pipe(0xd8c020,[h.x0+1,h.y1-2,Z0+3],[h.x1-1,h.y1-2,Z0+3],0.6);for(let x=h.x0+8;x<h.x1;x+=12)A.glow(0xfff0c0,x,h.y1-3.2,ZM,0.6,0.3,0.6);
    finish(KC,k);
    // the loader, mucking to the ore pass and back
    const ld=part(B=>{B.box(0xd8a030,0,0.6,0,7,1.8,2.6);B.box(0x2a2c30,-2.4,2.4,0,1.8,1.4,2);B.box(0x8a8c90,4.2,0.6,0,1.4,1.4,2.8);for(const s of [-1,1])for(const dx of [-2.2,2.2])B.cyl(0x1a1a1a,dx,0,s*1.4,0.7,1.2);},k);
    ld.position.set(h.x0+20,y0,ZM+16);mover(ld,'x',h.x0+16,h.x1-16,0.012,k==='stope1'?0:2);}

  // ================= the drifts, the skip and the raise =================
  for(const k of ['drift1','drift2']){const r=run(k),KC=kit(),A=own(KC),z=ZC-2,y0=r.y0;
    for(const dz of [-0.45,0.45])A.box(0x8a8c90,(r.x0+r.x1)/2,y0+0.2,z+dz,r.x1-r.x0-1,0.12,0.08);for(let x=r.x0+1;x<r.x1;x+=2)A.box(0x5a4a3a,x,y0,z,0.25,0.2,1.4);
    A.hcyl(0xd8c020,(r.x0+r.x1)/2,r.y1-0.6,r.z0+1.0,0.55,r.x1-r.x0-1);
    A.pipe(PC.air,[r.x0+0.5,y0+2.4,r.z0+0.35],[r.x1-0.5,y0+2.4,r.z0+0.35],0.12);A.pipe(PC.raw,[r.x0+0.5,y0+2.0,r.z0+0.35],[r.x1-0.5,y0+2.0,r.z0+0.35],0.1);
    for(let x=r.x0+10;x<r.x1;x+=25)A.glow(0xfff0c0,x,r.y1-0.2,ZC-2,0.5,0.25,0.5);
    finish(KC,k);
    const tr=part(B=>{B.box(0xc8a020,-1,0,0,2.6,1.6,1.2);B.box(0x2a2c30,-1.6,1.6,0,1.2,0.6,1);for(let c=0;c<6;c++){B.box(0x6a6c70,2.4+c*2.6,0.2,0,2.2,1.2,1.1);B.rock(0x7a6a4a,2.4+c*2.6,1.4,0,0.9,0.35,0.45);}},k);
    tr.position.set(r.x0+4,y0+0.3,z);mover(tr,'x',r.x0+4,r.x1-20,0.004,k==='drift1'?0:1.5);}
  {const s=SHAFTS.find(q=>q[0]==='skip'),[,x,w,ya,yb]=s;
    const g=part(B=>{for(const dx of [-1.5,1.5])B.box(0x5a5c5e,x+dx,ya,ZC-3,0.2,yb-ya,0.2);for(let y=ya+4;y<yb;y+=4)B.box(0x3a3c3e,x,y,ZC-3,w-0.6,0.2,0.2);
      B.pipe(PC.raw,[x+3,ya,ZC-5],[x+3,yb,ZC-5],0.2);B.pipe(PC.air,[x+3.4,ya,ZC-4.5],[x+3.4,yb,ZC-4.5],0.15);B.glow(0xfff0c0,x,yb-1,ZC-4,1.6,0.2,0.4);},'skip');
    const sk=part(B=>{B.box(0x8a8c90,0,0,0,2.6,4.4,2.4);B.box(0x6a5a3a,0,4.4,0,2.2,0.4,2);B.pipe(0x2a2a2a,[0,4.4,0],[0,60,0],0.04);},'skip');
    sk.position.set(x,0,ZC-3);mover(sk,'y',ya+0.4,yb-5,0.009,0.3);}
  {const s=SHAFTS.find(q=>q[0]==='raise'),[,x,w,ya,yb]=s;
    part(B=>{for(let y=ya+0.3;y<yb;y+=0.3)B.box(0x8a8c8e,x-1.8,y,ZC-3,0.6,0.04,0.04);for(const dz of [-0.3,0.3])B.box(0x8a8c8e,x-1.8,ya,ZC-3+dz,0.05,yb-ya,0.05);
      B.hcyl(0xd8c020,x+1,yb-3,ZC-3,1.6,2.4,'x');B.pipe(0xd8c020,[x+1,ya,ZC-4.5],[x+1,yb-4.5,ZC-4.5],0.5);},'raise');
    const fan=part(B=>{for(let k=0;k<5;k++)B.box(0x4a4c4e,0,0,0,0.12,2.8,0.5,{rx:k*Math.PI/5});},'raise');fan.position.set(x+2.2,yb-3,ZC-3);rotor(fan,'x',9);}

  return {tick:(t,dt,st)=>{for(const f of ticks)f(t,dt,st);if(pour){const k=0.75+0.25*Math.sin(t*9)*Math.sin(t*3.7);pour.m.color.setRGB(k,k*0.9,k*0.8);}}};
}
