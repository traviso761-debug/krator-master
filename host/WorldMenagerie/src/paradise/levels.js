// Paradise: the deep levels, a row of halls 140 m under the town floor (shape.js HALLS 'archive', 'cryo', 'quantum',
// 'cooling'), joined to the corridor under the town by the deep lift (SHAFTS 'deep').
//   archive   the town's record: a tape library whose robots run the rows, a reading room, a round vault door
//   cryo      the helium plant: compressors, the cold box and its turbines, the gas store, liquid nitrogen
//   quantum   the quantum computer: eight dilution refrigerators on an isolation slab in a copper-mesh cage, two of
//             them open to show the gold stages, their pulse-tube compressors, the microwave racks, a control room
//   cooling   the chilled-water plant that carries the servers' and the quantum hall's heat to the reservoir
// Each hall is its own mesh, so a click anywhere in it reads that hall's card. Machines stand between Z0 and Z1 as
// in plant.js, so the cut opens every hall without cutting a machine.
import {ZC,SHAFTS} from './shape.js';
export function levels(P,H,W){
  const {THREE,G,kit,reg,root,card,pick,out,Z0,Z1,ZM}=P;
  const M={m:reg(new THREE.MeshLambertMaterial({vertexColors:true})),glow:reg(new THREE.MeshBasicMaterial({vertexColors:true})),
    glass:reg(new THREE.MeshLambertMaterial({vertexColors:true,transparent:true,opacity:0.28,depthWrite:false,side:THREE.DoubleSide}))};
  const finish=(KC,key)=>{const g=new THREE.Group();for(const [k,geo] of Object.entries(KC.build())){const o=new THREE.Mesh(geo,M[k]||M.m);if(k==='glass')o.renderOrder=3;g.add(o);}
    g.userData.info=card(key);pick.push(g);root.add(g);return g;};
  const own=(KC)=>({
    box:(col,x,y,z,sx,sy,sz,o={},k='m')=>KC.add(k,G.box,col,x,y+sy/2,z,Object.assign({sx,sy,sz},o)),
    cyl:(col,x,y,z,r,h,k='m')=>KC.add(k,G.cyl,col,x,y+h/2,z,{sx:r,sy:h,sz:r}),
    hcyl:(col,x,y,z,r,len,ax='x',k='m')=>KC.add(k,G.cyl,col,x,y,z,ax==='x'?{sx:r,sy:len,sz:r,rz:Math.PI/2}:{sx:r,sy:len,sz:r,rx:Math.PI/2}),
    sph:(col,x,y,z,r,sy,k='m')=>KC.add(k,G.sph,col,x,y,z,{sx:r,sy:sy==null?r:sy,sz:r}),
    pipe:(col,a,b,r,k='m')=>KC.pipe(k,col,a[0],a[1],a[2],b[0],b[1],b[2],r,G.cyl),
    glow:(col,x,y,z,sx,sy,sz)=>KC.add('glow',G.box,col,x,y,z,{sx,sy,sz})});
  // a lone moving part: its own mesh, posed by plant.js's movers and rotors
  const part=(build,key)=>{const KC=kit();build(own(KC));return finish(KC,key);};
  const mover=(o,ax,a,b,v,ph=0)=>out.movers.push({o,ax,a,b,v,ph});
  const pulses=[];
  // doors at each end of a hall, to the tunnels behind the rock, with a green sign over them
  const doors=(A,h)=>{for(const x of [h.x0+0.3,h.x1-0.3]){A.box(0x101214,x,h.y0,ZM+10,0.4,4.5,4);A.box(0x5a5c5e,x,h.y0+4.5,ZM+10,0.5,0.3,4.6);A.glow(0x30c060,x,h.y0+5.2,ZM+10,0.55,0.5,1.4);}};

  // ================= the quantum computer =================
  {const h=H.quantum,KC=kit(),A=own(KC),y0=h.y0,Ys=y0+2.0,cx=(h.x0+h.x1)/2;
    // the isolation slab: a separate block of concrete on springs, so the footsteps of the hall do not reach the qubits
    A.box(0x9a9890,cx,y0+0.8,ZM,320,1.2,52);for(let x=cx-155;x<=cx+155;x+=10)for(const z of [ZM-25.5,ZM+25.5])A.box(0x2a2a2c,x,y0,z,1.2,0.8,1.2);
    A.box(0xc8a020,cx,Ys+0.01,ZM+24,316,0.04,0.5);
    // the cage: copper mesh walls and roof (glass), their copper frame
    const cx0=cx-150,cx1=cx+150,cz0=ZM-22,cz1=ZM+20,ch=16;
    A.box(0xc87a3a,cx,Ys,cz0,300,ch,0.2,{},'glass');A.box(0xc87a3a,cx,Ys,cz1,300,ch,0.2,{},'glass');
    for(const x of [cx0,cx1])A.box(0xc87a3a,x,Ys,(cz0+cz1)/2,0.2,ch,cz1-cz0,{},'glass');A.box(0xc87a3a,cx,Ys+ch,(cz0+cz1)/2,300,0.2,cz1-cz0,{},'glass');
    for(let x=cx0;x<=cx1;x+=15)for(const z of [cz0,cz1])A.box(0xa8602a,x,Ys,z,0.3,ch,0.3);
    for(const z of [cz0,cz1])A.box(0xa8602a,cx,Ys+ch,z,300,0.3,0.3);
    // the doors into the cage, a vestibule each side
    for(const x of [cx0+20,cx1-20]){A.box(0x3a3c3e,x,Ys,cz1,4,3.2,0.6);A.glow(0xd83020,x,Ys+3.6,cz1+0.4,0.6,0.25,0.1);}
    // the eight refrigerators
    out.qChips=[];
    [-105,-35,35,105].forEach((dx,i)=>[ZM-8,ZM+8].forEach((z,j)=>{const x=cx+dx,top=Ys+10,open=(i===1&&j===1)||(i===2&&j===0);
      for(const [a,b] of [[-2.4,-2.4],[2.4,-2.4],[-2.4,2.4],[2.4,2.4]])A.box(0x5a5c60,x+a,Ys,z+b,0.25,10,0.25);
      A.box(0x6a6c70,x,top,z,5.4,0.4,5.4);A.box(0x8a8c90,x,top+0.4,z,1.6,0.8,1.6);A.cyl(0xb8bcc0,x+0.6,top+1.2,z,0.25,0.9);   // the top plate, the valve block, the pulse-tube head
      if(!open){A.cyl(0xc8ccd0,x,Ys+3.6,z,1.35,6.4);A.sph(0xc8ccd0,x,Ys+3.6,z,1.35,0.6);A.box(0x2a6ab0,x,Ys+8.2,z+1.36,0.8,0.25,0.04);}
      else{// the gold stages: 50 K, 4 K, still, cold plate, mixing chamber, each a plate on rods, coax running down
        const pl=[[9.4,1.2],[8.3,1.05],[7.2,0.92],[6.1,0.8],[5.0,0.62]];
        pl.forEach(([yy,r],k)=>{A.cyl(0xd8a840,x,Ys+yy,z,r,0.14);if(k<pl.length-1){const nx=pl[k+1];for(let q=0;q<4;q++){const a=q*Math.PI/2+0.4;
          A.pipe(0xc89838,[x+Math.cos(a)*nx[1]*0.8,Ys+nx[0],z+Math.sin(a)*nx[1]*0.8],[x+Math.cos(a)*r*0.8,Ys+yy,z+Math.sin(a)*r*0.8],0.04);}}});
        A.pipe(0xd8a840,[x,Ys+9.8,z],[x,Ys+10,z],0.5);
        for(let q=0;q<10;q++){const a=q/10*Math.PI*2;A.pipe(0xc0c4c8,[x+Math.cos(a)*0.35,Ys+10,z+Math.sin(a)*0.35],[x+Math.cos(a)*0.2,Ys+4.4,z+Math.sin(a)*0.2],0.018);}
        A.box(0xb87a3a,x,Ys+4.1,z,0.5,0.35,0.5);out.qChips.push([x,Ys+4.0,z]);
        // its can, lowered onto a cart beside it
        A.box(0x4a4c50,x+4.2,Ys,z,2.2,0.6,2.2);A.cyl(0xc8ccd0,x+4.2,Ys+0.6,z,1.35,6.4);}
      // the gas-handling cabinet, its gauges; the microwave racks behind; the coax bundle over to the top plate
      A.box(0xe0e0dc,x-4.4,Ys,z,1.2,2.0,1.4);for(let q=0;q<3;q++)A.glow(0x80ff9a,x-3.78,Ys+1.2+q*0.25,z-0.4+q*0.4,0.04,0.12,0.12);
      const rz=j===0?cz0+2.5:cz1-2.5;for(let q=0;q<3;q++){const rx=x-1.6+q*1.6;A.box(0x1c1e22,rx,Ys,rz,1.0,2.4,1.0);for(let k=0;k<5;k++)A.glow(k%3?0x40a0ff:0xffb040,rx,Ys+0.4+k*0.4,rz+(j===0?0.52:-0.52),0.7,0.05,0.04);}
      A.pipe(0x6a8aa0,[x,Ys+2.5,rz],[x,top+2.2,rz],0.14);A.pipe(0x6a8aa0,[x,top+2.2,rz],[x,top+2.2,z],0.14);A.pipe(0x6a8aa0,[x,top+2.2,z],[x+0.2,top+0.8,z],0.12);
      // the flex lines up through the cage roof to the compressors on the gallery behind
      A.pipe(0x9a9a9a,[x+0.6,top+2.1,z],[x+0.6,Ys+ch+3,z],0.08);A.pipe(0x9a9a9a,[x+0.6,Ys+ch+3,z],[x+0.6,Ys+ch+3,cz0-4],0.08);}));
    // the compressors and the chilled-water skids, behind the cage on a deck
    W.deck(cx,cz0-4.5,300,6,Ys+ch+1.5,{rails:'s',floor:y0});
    for(let x=cx0+15;x<cx1;x+=35){A.box(0x2a5a9a,x,Ys+ch+1.5,cz0-5,3.2,1.6,2.0);A.glow(0x60ff90,x+1.2,Ys+ch+2.6,cz0-3.98,0.2,0.2,0.04);}
    // west, outside the cage: the control room, a glass box of desks and screens; east: the helium-3 recovery and the UPS
    {const x0=h.x0+6;A.box(0x8aa0b0,x0+28,y0,ZM,56,3.4,26,{},'glass');A.box(0x5a5c5e,x0+28,y0+3.4,ZM,56.4,0.3,26.4);
      for(let r=0;r<3;r++)for(let i=0;i<5;i++){const dx=x0+8+i*10,dz=ZM-8+r*7;A.box(0x3a3c40,dx,y0,dz,7,0.9,1.8);for(let k=0;k<3;k++)A.box(0xffffff,dx-2.4+k*2.4,y0+1.5,dz-0.5,2.0,1.1,0.06,{},'glow');}
      A.box(0x101418,x0+28,y0+0.4,ZM-12.6,40,2.8,0.2);A.glow(0x2a5ab0,x0+28,y0+1.8,ZM-12.4,38,2.4,0.05);}
    for(let i=0;i<6;i++){A.cyl(0xd8d8d0,h.x1-40+(i%3)*5,y0,ZM-14+Math.floor(i/3)*6,1.6,5.2);A.sph(0xd8d8d0,h.x1-40+(i%3)*5,y0+5.2,ZM-14+Math.floor(i/3)*6,1.6,0.6);}
    for(let i=0;i<8;i++){A.box(0x3a3c40,h.x1-40+i*3,y0,ZM+12,2.4,2.2,1.4);A.glow(0x60ff90,h.x1-40+i*3,y0+1.8,ZM+12.72,0.3,0.15,0.04);}
    // the gallery along the front, for visitors who are told not to stamp; a stair down
    W.walk(h.x0+8,Z1-1.6,h.x1-8,Z1-1.6,y0+9,{w:1.4,hang:h.y1});W.stair(h.x0+10,Z1-3.2,y0,y0+9,0,{w:1.2});
    doors(A,h);
    A.box(0x101214,cx,h.y1-9,Z0-1,60,3,0.2);
    finish(KC,'quantum');
    // the chips at the bottom of the open refrigerators: a faint pulse while a job runs
    out.qGlow=part(B=>{for(const [x,y,z] of out.qChips)B.box(0x6ad0ff,x,y-0.12,z,0.3,0.08,0.3,{},'glow');},'qubits');
    // the crane over the cage, for lifting the cans
    const cr=part(B=>{B.box(0xd8a030,0,0,0,4,2.4,Z1-Z0+4);B.box(0x3a3c3e,0,-2.2,0,2.4,2,3);B.pipe(0x2a2a2a,[0,-2.2,0],[0,-4.4,0],0.05);B.box(0x3a3c3e,0,-4.8,0,1.2,0.6,1.2);},'crane');
    cr.position.set(cx,h.y1-6,ZM);mover(cr,'x',cx-120,cx+120,0.006);}

  // ================= the helium plant =================
  {const h=H.cryo,KC=kit(),A=own(KC),y0=h.y0;
    // the cold box and its turbines; the second, smaller one for the purifier
    A.cyl(0xd8dcdc,h.x0+120,y0,ZM,3.6,22);A.sph(0xd8dcdc,h.x0+120,y0+22,ZM,3.6,1.2);A.cyl(0xc8ccd0,h.x0+136,y0,ZM+8,2.4,16);A.sph(0xc8ccd0,h.x0+136,y0+16,ZM+8,2.4,1);
    for(let i=0;i<3;i++){A.box(0x5a6a7a,h.x0+124.6,y0+4+i*5,ZM-2+i*2,1.6,1.8,1.6);A.pipe(0xd8dcdc,[h.x0+123.6,y0+5+i*5,ZM-2+i*2],[h.x0+124,y0+5+i*5,ZM-2+i*2],0.3);}
    W.deck(h.x0+120,ZM,10,10,y0+12,{floor:y0,rails:'nsew'});W.ladder(h.x0+125.2,ZM+4.6,y0,y0+12,0);
    // the screw compressors, their motors, the oil separators
    for(let i=0;i<4;i++){const x=h.x0+30+i*18,z=ZM-12;A.box(0x3a3c40,x,y0,z,14,0.6,4);A.hcyl(0x2a5a9a,x-2,y0+2.0,z,1.3,7);A.hcyl(0x3a3c40,x+4.5,y0+1.8,z,1.1,3.5);
      A.cyl(0xd0d0c8,x-1,y0,z+5,0.8,5.5);A.sph(0xd0d0c8,x-1,y0+5.5,z+5,0.8,0.5);A.pipe(0xd8c020,[x-1,y0+5.6,z+5],[x-1,y0+7,z+5],0.12);A.pipe(0xd8c020,[x-1,y0+7,z+5],[h.x0+116,y0+7,z+5],0.12);}
    // the gas store: banks of long tubes, and the warm-gas bags' frames
    for(let r=0;r<3;r++)for(let c=0;c<4;c++)A.hcyl(0x9a9ca0,h.x0+215,y0+1.0+r*1.3,Z0+6+c*1.3,0.6,34);
    for(const x of [h.x0+198,h.x0+232])A.box(0x4a4c4e,x,y0,Z0+8,0.4,4.6,6);
    // liquid nitrogen: the tank, its vaporiser fins, frost on the lines
    A.cyl(0xf0f0ea,h.x1-60,y0,ZM+6,3.2,20);A.sph(0xf0f0ea,h.x1-60,y0+20,ZM+6,3.2,1);for(let i=0;i<4;i++)A.box(0x8a8c8e,h.x1-60+Math.cos(i*1.57)*2.8,y0,ZM+6+Math.sin(i*1.57)*2.8,0.3,2,0.3);
    for(let i=0;i<14;i++)A.box(0xd8dcdc,h.x1-40+(i%7)*1.0,y0,ZM-10+Math.floor(i/7)*3,0.12,7,2.4);
    A.pipe(0xf4f6f8,[h.x1-60,y0+2,ZM+3],[h.x1-40,y0+2,ZM-8],0.32);
    // dewars on the floor for the labs, and the transfer lines east, along the roof, to the quantum hall
    for(let i=0;i<8;i++)A.cyl(0xc8ccd0,h.x1-100+i*2.2,y0,ZM+16,0.6,1.6);
    for(const [dy,dz] of [[0,0],[0,1.2]])A.pipe(0xe0e4e8,[h.x0+120,h.y1-6+dy,ZM+dz],[h.x1-0.5,h.y1-6+dy,ZM+dz],0.22);
    W.walk(h.x0+8,Z1-1.6,h.x1-8,Z1-1.6,y0+7,{w:1.2,hang:h.y1});
    doors(A,h);finish(KC,'cryo');
    // the compressors' fans, turning
    out.rotors=out.rotors||[];
    for(let i=0;i<4;i++){const f=part(B=>{for(let k=0;k<4;k++)B.box(0x8a8c8e,0,0,0,0.12,1.8,0.3,{rx:k*Math.PI/4});},'cryo');f.position.set(h.x0+30+i*18+6.4,y0+1.8,ZM-12);out.rotors.push({o:f,ax:'x',v:14});}
    // vapour off the vaporiser: a few sprites that rise and thin
    {const n=60,p=new Float32Array(n*3),ph=[];for(let i=0;i<n;i++){ph.push(P.R());p.set([h.x1-37+(i%7)*0.4,y0,ZM-9+(i%3)],i*3);}
      const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(p,3));
      const o=new THREE.Points(g,reg(new THREE.PointsMaterial({color:0xf4f6f8,size:2.4,transparent:true,opacity:0.5,depthWrite:false})));o.userData.noWire=true;root.add(o);
      pulses.push(t=>{const a=g.attributes.position;for(let i=0;i<n;i++){const f=(t*0.08+ph[i])%1;a.setY(i,y0+1+f*12);}a.needsUpdate=true;o.material.opacity=0.45;});}}

  // ================= the chilled-water plant =================
  {const h=H.cooling,KC=kit(),A=own(KC),y0=h.y0;
    // four chillers: evaporator under condenser, the compressor and its panel on top
    for(let i=0;i<6;i++){const x=h.x0+34+i*36,z=ZM-4;A.box(0x3a3c40,x,y0,z,6,0.6,16);A.hcyl(0x2a6aa8,x,y0+2.2,z,1.5,14,'z');A.hcyl(0x3a7ab0,x,y0+5.3,z,1.4,14,'z');
      A.box(0x8a8c90,x,y0+6.6,z-2,3,2.4,4);A.box(0xd0d0c8,x+3.2,y0,z+6,1.2,2.2,1.4);A.glow(0x80ff9a,x+3.82,y0+1.6,z+6,0.04,0.4,0.8);
      for(const [yy,col] of [[2.2,0x2a6ab0],[5.3,0xb04a3a]])A.pipe(col,[x,y0+yy,z+7],[x,y0+yy,Z1-6],0.45);}
    // the headers: supply blue, return red, the length of the hall and on to the reservoir
    A.pipe(0x2a6ab0,[h.x0+20,y0+2.2,Z1-6],[h.x1-0.5,y0+2.2,Z1-6],0.8);A.pipe(0xb04a3a,[h.x0+20,y0+5.3,Z1-6],[h.x1-0.5,y0+5.3,Z1-6],0.8);
    for(let x=h.x0+24;x<h.x1-10;x+=12)A.box(0x5a5c5e,x,y0,Z1-6,0.4,6.4,2.2);
    // the plate heat exchangers against the reservoir loop
    for(let i=0;i<3;i++){const x=h.x1-112+i*22,z=ZM-14;A.box(0x3a3c40,x,y0,z,0.6,4,3);A.box(0x3a3c40,x+7,y0,z,0.6,4,3);A.box(0x5a5c5e,x+3.5,y0+3.8,z,7.6,0.3,0.3);
      for(let k=0;k<40;k++)A.box(k%2?0xc8ccd0:0xa8acb0,x+0.6+k*0.15,y0+0.3,z,0.08,3.2,2.4);}
    // the pumps, with their fans; the expansion tank; the water-treatment skid
    for(let i=0;i<6;i++){const x=h.x1-92+i*12,z=ZM+12;A.box(0x3a3c40,x,y0,z,4,0.5,2);A.cyl(0x2a6ab0,x-1,y0+0.5,z,0.9,1.4);A.hcyl(0x4a7a4a,x+0.9,y0+1.3,z,0.7,2);}
    A.cyl(0xd0d0c8,h.x1-40,y0,ZM-6,2.2,6);A.sph(0xd0d0c8,h.x1-40,y0+6,ZM-6,2.2,0.7);
    A.box(0xe0e0dc,h.x1-14,y0,ZM+14,6,2,2);for(let q=0;q<3;q++)A.cyl(0x8a4aa0,h.x1-16+q*2,y0+2,ZM+14,0.4,1.2);
    W.walk(h.x0+8,Z1-1.6,h.x1-8,Z1-1.6,y0+7.5,{w:1.2,hang:h.y1});
    doors(A,h);finish(KC,'cooling');
    for(let i=0;i<6;i++){const f=part(B=>{for(let k=0;k<3;k++)B.box(0x8a8c8e,0,0,0,0.1,1.2,0.25,{rx:k*Math.PI/3});},'cooling');f.position.set(h.x1-92+i*12+1.95,y0+1.3,ZM+12);out.rotors.push({o:f,ax:'x',v:12+i});}}

  // ================= the archive =================
  {const h=H.archive,KC=kit(),A=own(KC),y0=h.y0,rows=6,rx0=h.x0+12,rx1=h.x1-90;
    // the tape library: rows of cabinets, a window down each, the cartridges' labels behind it, a rail on top for the robot
    for(let r=0;r<rows;r++){const z=Z0+8+r*8;A.box(0x2a2c30,(rx0+rx1)/2,y0,z,rx1-rx0,3.2,1.6);A.box(0x8ab0c8,(rx0+rx1)/2,y0+0.4,z+0.82,rx1-rx0-2,2.4,0.04,{},'glass');
      for(let x=rx0+2;x<rx1-2;x+=6)A.glow(r%2?0x40a0ff:0x40d0a0,x,y0+3.0,z+0.84,0.3,0.06,0.04);
      A.box(0x5a5c5e,(rx0+rx1)/2,y0+3.2,z,rx1-rx0,0.15,0.4);}
    // the reading room: shelves, tables, lamps
    {const x0=h.x1-80;for(let r=0;r<6;r++)A.box(0x6a4a2a,x0+10,y0,Z0+8+r*6,16,2.4,0.8);for(let i=0;i<4;i++){const x=x0+40+i*8;A.box(0x7a5a3a,x,y0,ZM+6,4,0.8,1.6);A.cyl(0x2a2a2a,x,y0+0.8,ZM+6,0.05,0.5);A.glow(0xffe0a0,x,y0+1.4,ZM+6,0.4,0.15,0.4);}
      A.box(0x8a3a2a,x0+48,y0,ZM+16,30,0.02,8);}
    // the vault door, swung open on the east wall
    {const dx=h.x1-1.5;A.box(0x4a4c4e,dx,y0,ZM-6,1.0,10,12);A.hcyl(0x8a8c8e,dx-5,y0+5,ZM-12.5,4.6,1.4,'z');for(let k=0;k<8;k++){const a=k*Math.PI/4;A.hcyl(0xc8ccd0,dx-5+Math.cos(a)*3.8,y0+5+Math.sin(a)*3.8,ZM-11.6,0.25,0.6,'z');}
      A.box(0x101214,dx,y0+0.5,ZM-6,0.5,9,9);}
    W.walk(h.x0+8,Z1-1.6,h.x1-8,Z1-1.6,y0+6,{w:1.2,hang:h.y1});
    doors(A,h);finish(KC,'archive');
    // the robots, one to a row, running to fetch a tape
    for(let r=0;r<rows;r++){const z=Z0+8+r*8,o=part(B=>{B.box(0xd8a030,0,0,0,1.4,0.9,1.2);B.glow(0xff7020,0,0.95,0.6,0.3,0.12,0.04);},'archive');o.position.set(rx0,y0+3.3,z);mover(o,'x',rx0+3,rx1-3,0.011+r*0.003,r*1.7);}}

  // ================= the deep lift =================
  {const s=SHAFTS.find(q=>q[0]==='deep'),[,x,w,ya,yb]=s;
    const sh=part(B=>{for(const dx of [-w/2+0.4,w/2-0.4])B.box(0x5a5c5e,x+dx,ya,ZC-3,0.3,yb-ya,0.3);
      for(let y=ya+3;y<yb;y+=6)B.box(0x3a3c3e,x,y,ZC-3,w-0.6,0.2,0.2);
      for(const y of [ya+5,yb-1])B.glow(0xfff0d0,x,y,ZC-5,2,0.15,0.4);},'deep');
    const car=part(B=>{B.box(0x8a8c90,0,0,0,4,3,4);B.box(0x8ab0c8,0,0.4,2.02,3.2,2.0,0.04,{},'glass');B.glow(0xfff0d0,0,2.9,0,2,0.1,2);B.pipe(0x2a2a2a,[0,3,0],[0,40,0],0.04);},'deep');
    car.position.set(x,0,ZC-3);mover(car,'y',ya+0.2,yb-4.5,0.004,0.6);}

  return {tick:(t,dt,st)=>{for(const f of pulses)f(t);if(out.qGlow){const k=0.55+0.45*Math.sin(t*2.3);out.qGlow.children.forEach(m=>{m.visible=k>0.2;m.scale.setScalar(1);});}}};
}
