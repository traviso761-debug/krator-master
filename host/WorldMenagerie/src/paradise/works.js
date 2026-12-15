// Paradise: the works in detail. The catwalks, stairs, ladders and pipe racks every hall is walked and serviced by;
// the farms (a nutrient room, vertical racks nine tiers high with their grow lights and harvest robots, grain and
// potatoes under high-bay lamps with an irrigation boom, fish tanks, the germination room, packing and the cold room);
// the water works (raw water pumps, flocculation, lamella settling, sand filters, UV, chlorine contact, the chemical
// bund; and for the wastewater the screens and grit, aeration basins, clarifiers, blowers, digesters, the gas holder
// and the engines that burn it, the belt presses); and catwalks and service decks in the other halls.
// Everything is drawn into the plant's kit (plant.js passes it in); what moves is handed back in out.movers/out.rotors.
import {ZC} from './shape.js';

const RAIL=0xd8b020,STEEL=0x5a5e62,GRATE=0x7a7e82,CONC=0x9a968e;

export function parts(P){
  const {K,G}=P;
  // a straight catwalk from (x0,z0) to (x1,z1), its deck at y: open grating, toe boards, two rails and posts every
  // 1.8 m, a cross beam every 6 m, hung on rods from o.hang or stood on posts from o.floor
  function walk(x0,z0,x1,z1,y,o={}){const w=o.w==null?1.2:o.w,L=Math.hypot(x1-x0,z1-z0);if(L<0.2)return;const ry=-Math.atan2(z1-z0,x1-x0),cx=(x0+x1)/2,cz=(z0+z1)/2,ux=(x1-x0)/L,uz=(z1-z0)/L,nx=-uz,nz=ux;
    K.add('grate',G.box,GRATE,cx,y-0.04,cz,{sx:L,sy:0.08,sz:w,ry});
    for(const s of [-1,1])K.add('m',G.box,STEEL,cx+nx*s*w/2,y-0.14,cz+nz*s*w/2,{sx:L,sy:0.2,sz:0.07,ry});
    for(const s of (o.rails||[-1,1])){const ox=nx*s*(w/2-0.03),oz=nz*s*(w/2-0.03);
      K.add('m',G.box,RAIL,cx+ox,y+1.08,cz+oz,{sx:L,sy:0.06,sz:0.06,ry});K.add('m',G.box,RAIL,cx+ox,y+0.56,cz+oz,{sx:L,sy:0.04,sz:0.04,ry});
      K.add('m',G.box,STEEL,cx+ox,y+0.07,cz+oz,{sx:L,sy:0.14,sz:0.02,ry});
      const n=Math.max(1,Math.round(L/1.8));for(let i=0;i<=n;i++){const f=i/n-0.5;K.add('m',G.box,RAIL,cx+ux*L*f+ox,y+0.55,cz+uz*L*f+oz,{sx:0.05,sy:1.1,sz:0.05});}}
    const n=Math.max(1,Math.round(L/6));for(let i=0;i<=n;i++){const f=i/n-0.5,px=cx+ux*L*f,pz=cz+uz*L*f;
      K.add('m',G.box,STEEL,px,y-0.2,pz,{sx:0.14,sy:0.2,sz:w+0.12,ry});
      if(o.hang!=null)for(const s of [-1,1])K.add('m',G.box,STEEL,px+nx*s*(w/2+0.06),(y+o.hang)/2,pz+nz*s*(w/2+0.06),{sx:0.05,sy:o.hang-y,sz:0.05});
      else if(o.floor!=null)K.add('m',G.box,STEEL,px,(y+o.floor)/2-0.1,pz,{sx:0.16,sy:y-o.floor-0.2,sz:0.16});}}
  // a rectangular deck at y with a rail round the sides named in o.rails ('n','s','e','w'), on posts to o.floor
  function deck(x,z,sx,sz,y,o={}){K.add('grate',G.box,GRATE,x,y-0.04,z,{sx,sy:0.08,sz});
    const rl=o.rails||'nsew',r=(a,b,c,d)=>{const L=Math.hypot(c-a,d-b),ry=-Math.atan2(d-b,c-a),cx=(a+c)/2,cz=(b+d)/2,ux=(c-a)/L,uz=(d-b)/L;
      K.add('m',G.box,RAIL,cx,y+1.08,cz,{sx:L,sy:0.06,sz:0.06,ry});K.add('m',G.box,RAIL,cx,y+0.56,cz,{sx:L,sy:0.04,sz:0.04,ry});
      const n=Math.max(1,Math.round(L/1.8));for(let i=0;i<=n;i++){const f=i/n-0.5;K.add('m',G.box,RAIL,cx+ux*L*f,y+0.55,cz+uz*L*f,{sx:0.05,sy:1.1,sz:0.05});}};
    if(rl.includes('n'))r(x-sx/2,z-sz/2,x+sx/2,z-sz/2);if(rl.includes('s'))r(x-sx/2,z+sz/2,x+sx/2,z+sz/2);
    if(rl.includes('w'))r(x-sx/2,z-sz/2,x-sx/2,z+sz/2);if(rl.includes('e'))r(x+sx/2,z-sz/2,x+sx/2,z+sz/2);
    if(o.floor!=null)for(const [a,b] of [[-1,-1],[1,-1],[-1,1],[1,1]])K.add('m',G.box,STEEL,x+a*(sx/2-0.2),(y+o.floor)/2,z+b*(sz/2-0.2),{sx:0.2,sy:y-o.floor,sz:0.2});}
  // a straight stair from (x,z) on y0 up to y1, climbing toward angle ang (0 is +x); 40 degrees, 0.2 m risers.
  // Returns where it lands.
  function stair(x,z,y0,y1,ang,o={}){const w=o.w==null?1.0:o.w,ux=Math.cos(ang),uz=Math.sin(ang),nx=-uz,nz=ux,h=y1-y0,run=h*1.19,n=Math.max(2,Math.ceil(h/0.2)),ry=-ang;
    for(let i=0;i<n;i++){const f=(i+0.5)/n;K.add('grate',G.box,GRATE,x+ux*run*f,y0+h*(i+1)/n-0.03,z+uz*run*f,{sx:run/n+0.04,sy:0.05,sz:w,ry});}
    for(const s of [-1,1]){const ox=nx*s*w/2,oz=nz*s*w/2;K.pipe('m',STEEL,x+ox,y0,z+oz,x+ux*run+ox,y1,z+uz*run+oz,0.08,G.box);
      K.pipe('m',RAIL,x+ox,y0+1.0,z+oz,x+ux*run+ox,y1+1.0,z+uz*run+oz,0.03,G.cyl6);
      const m=Math.max(1,Math.round(run/1.8));for(let i=0;i<=m;i++){const f=i/m;K.add('m',G.box,RAIL,x+ux*run*f+ox,y0+h*f+0.5,z+uz*run*f+oz,{sx:0.05,sy:1.0,sz:0.05});}}
    return [x+ux*run,z+uz*run];}
  // a caged ladder up a wall or a tank, facing angle ang
  function ladder(x,z,y0,y1,ang){const nx=-Math.sin(ang),nz=Math.cos(ang),ux=Math.cos(ang),uz=Math.sin(ang);
    for(const s of [-1,1])K.add('m',G.box,RAIL,x+nx*s*0.25,(y0+y1)/2,z+nz*s*0.25,{sx:0.05,sy:y1-y0,sz:0.05});
    for(let y=y0+0.3;y<y1;y+=0.3)K.add('m',G.box,RAIL,x,y,z,{sx:0.03,sy:0.03,sz:0.5,ry:-ang+Math.PI/2*0});
    for(let y=y0+2.4;y<y1;y+=1.2){for(const s of [-1,1])K.add('m',G.box,RAIL,x+ux*0.4+nx*s*0.35,y,z+uz*0.4+nz*s*0.35,{sx:0.04,sy:0.04,sz:0.8,ry:-ang});
      K.add('m',G.box,RAIL,x+ux*0.75,y,z+uz*0.75,{sx:0.04,sy:0.04,sz:0.75,ry:-ang+Math.PI/2});}}
  // a pipe rack: T posts every 8 m along x at z, the pipes ([colour, radius, height over y]) laid on its beam
  function rack(x0,x1,z,y,pipes,o={}){const w=o.w==null?3:o.w,top=y+Math.max(...pipes.map(p=>p[2]))+0.6;
    for(let x=x0;x<=x1;x+=8){K.add('m',G.box,STEEL,x,(y+top)/2,z,{sx:0.3,sy:top-y,sz:0.3});for(const hh of new Set(pipes.map(p=>p[2])))K.add('m',G.box,STEEL,x,y+hh-0.15,z,{sx:0.25,sy:0.25,sz:w});}
    pipes.forEach(([col,r,hh],i)=>{const zz=z-w/2+0.4+((i*1.37)%(w-0.8));K.pipe('m',col,x0,y+hh+r,zz,x1,y+hh+r,zz,r,G.cyl);});}
  return {walk,deck,stair,ladder,rack};
}

// colour code for pipes: potable, raw, treated return, sludge, air, gas, chemical, nutrient, steam, fire
export const PC={potable:0x2a6ab0,raw:0x3a8a5a,ret:0x5a9a6a,sludge:0x6a4a2a,air:0xe8e0c0,gas:0xd8c020,chem:0x8a4aa0,nutr:0x2a9a9a,steam:0xc8c0b0,fire:0xc02a20};

// ===== the farms =====
export function farm(P,h,W){
  const {K,G,box,cyl,hcyl,pipe,glow,THREE,reg,root,card,pick,out,Z0,Z1}=P,y=h.y0,R=P.R;
  // the nutrient room at the west end: stock tanks, the mixers, the UV that keeps the water clean, the pumps
  {const x=-886;for(const [k,c] of [[0,0xe8e8e0],[1,0x3a6ab0],[2,0xc84a3a],[3,0xe8e8e0]]){cyl(c,x,y,Z0+5+k*4,1.3,3.2);cyl(0x3a3c3e,x,y+3.2,Z0+5+k*4,0.4,0.6);}
    for(let k=0;k<2;k++){cyl(0xd8dcdc,-872,y,Z0+8+k*9,3,5.5);cyl(0x6a6c70,-872,y+5.5,Z0+8+k*9,0.6,1.2);W.ladder(-872+3.1,Z0+8+k*9,y,y+5.5,0);}
    for(let k=0;k<3;k++){hcyl(0xc8ccd0,-878,y+1.4,Z0+30+k*2.4,0.35,4);box(0x2a4a7a,-882,y,Z0+30+k*2.4,1.2,1,0.9);}
    box(0x5a5c60,-866,y,Z0+40,4,2.4,8);for(let k=0;k<6;k++)glow(k%3?0x30ff60:0xffa020,-863.9,y+1.8,Z0+37+k,0.05,0.15,0.15);
    W.deck(-872,Z0+12.5,8,14,y+5.6,{floor:y,rails:'nsew'});W.stair(-866,Z0+21,y,y+5.6,-Math.PI/2);}
  // the supply and return mains along the back wall, a drop to every rack
  W.rack(-880,-360,Z0+1.8,y+9,[[PC.nutr,0.35,0],[PC.ret,0.35,0],[PC.potable,0.5,1.4],[PC.fire,0.3,1.4],[PC.air,0.7,2.8]],{w:3.2});
  // the vertical racks: eight rows across the hall, each in 34 m bays, nine tiers to 7.5 m; a crop to each row
  const CROPS=[0x6aa848,0x8a3a4a,0x3a7a2a,0x2a5a3a,0x7ac050,0x4a8a38,0x9a4a5a,0x5a9a40];
  const rows=[];for(let r=0;r<8;r++)rows.push(Z0+8+r*6.4);
  for(const [ri,zz] of rows.entries())for(let x=-852;x<-570;x+=38){const cx=x+17,L=34,col=CROPS[ri];
    for(let t=0;t<9;t++){const ty=y+0.45+t*0.84;box(0xe8e8e4,cx,ty,zz,L,0.07,2);
      K.add('leaf',G.box,col,cx,ty+0.07+0.14,zz,{sx:L-0.4,sy:0.22+0.12*R(),sz:1.8});
      for(const dz of [-0.5,0.5])glow(t%2?0xff60e8:0xffe0f8,cx,ty+0.8,zz+dz,L-1,0.04,0.2);}
    for(let k=0;k<=17;k++)for(const dz of [-1,1])box(0xd8d8d8,cx-L/2+k*2,y,zz+dz,0.07,8,0.07);
    pipe(PC.nutr,[cx-L/2-0.4,y+0.3,zz-0.6],[cx-L/2-0.4,y+9,zz-0.6],0.08);pipe(PC.ret,[cx+L/2+0.4,y+0.3,zz+0.6],[cx+L/2+0.4,y+9,zz+0.6],0.08);}
  // the picking catwalks hung in every aisle at the fifth tier, a spine across their east ends and a stair down
  for(let r=0;r<7;r++)W.walk(-850,rows[r]+3.2,-562,rows[r]+3.2,y+4.15,{w:1,hang:h.y1});
  W.walk(-562,rows[0]+1,-562,rows[6]+5.4,y+4.15,{w:1.2,hang:h.y1,rails:[1]});W.stair(-561.4,rows[6]+6.2,y,y+4.15,Math.PI,{w:1});
  // the harvest robots, one to each aisle
  {const m=reg(new THREE.MeshLambertMaterial({color:0xe07a20})),mm=reg(new THREE.MeshLambertMaterial({color:0x3a3c3e}));
    for(let r=0;r<7;r++){const g=new THREE.Group(),b=new THREE.Mesh(new THREE.BoxGeometry(1.6,0.7,1.1),m);b.position.y=0.5;g.add(b);
      const mast=new THREE.Mesh(new THREE.BoxGeometry(0.2,3.6,0.2),mm);mast.position.set(0.5,2.4,0);g.add(mast);const arm=new THREE.Mesh(new THREE.BoxGeometry(0.8,0.15,0.9),m);arm.position.set(0.5,1.2+r*0.4,0);g.add(arm);
      g.position.set(-700,y,rows[r]+3.2);g.userData.info=card('farm');pick.push(b);root.add(g);out.movers.push({o:g,ax:'x',a:-845,b:-575,v:0.012+0.006*(r%3),ph:r*0.9});}}
  // dehumidifiers and their fabric ducts along the crown
  for(const zz of [Z0+18,Z0+42]){box(0x9aa0a6,-848,h.y1-5,zz,6,3,4);hcyl(0x3a6ab0,-705,h.y1-3.5,zz,0.7,280);}
  // grain, potatoes, soy and maize in beds under the high-bay lamps; the irrigation boom running down them
  {const x0=-552,x1=-432,cx=(x0+x1)/2;[[0xc8b850,1.0],[0x4a7a3a,0.6],[0x5a8a3a,0.8],[0x6a9a3a,2.2]].forEach(([c,hh],i)=>{const zz=Z0+9+i*12.5;
      box(0x4a3a2a,cx,y,zz,x1-x0,0.5,10.5);K.add('leaf',G.box,c,cx,y+0.5+hh/2,zz,{sx:x1-x0-1,sy:hh,sz:10});});
    for(let x=x0+4;x<x1;x+=6)for(let zz=Z0+6;zz<Z1-4;zz+=5.5)glow(0xfff2d8,x,y+15,zz,2.6,0.2,0.6);
    for(const zz of [Z0+16,Z0+40])W.walk(x0,zz,x1,zz,y+16,{w:0.9,hang:h.y1});W.ladder(x1+1,Z0+16,y,y+16,0);
    for(const zz of [Z0+3,Z1-3])box(STEEL,cx,y+0.2,zz,x1-x0,0.3,0.3);
    const KB=P.kit();KB.add('b',G.box,0xc8ccd0,0,3.6,0,{sx:0.8,sy:0.6,sz:Z1-Z0-4});for(const e of [-1,1])KB.add('b',G.box,0xc8ccd0,0,1.8,e*(Z1-Z0-6)/2,{sx:0.5,sy:3.6,sz:0.5});
    for(let k=0;k<22;k++)KB.add('b',G.box,0x2a6ab0,0,3.1,-(Z1-Z0-6)/2+k*2.6,{sx:0.08,sy:0.8,sz:0.08});
    const bm=new THREE.Mesh(KB.build().b,reg(new THREE.MeshLambertMaterial({vertexColors:true})));bm.position.set(cx,y,(Z0+Z1)/2);bm.userData.info=card('farm');pick.push(bm);root.add(bm);
    out.movers.push({o:bm,ax:'x',a:x0+3,b:x1-3,v:0.01,ph:0});}
  // aquaponics: eight fish tanks, a drum filter, the biofilter; the germination room behind glass; packing and cold
  {for(let i=0;i<8;i++){const x=-422+(i%4)*7.5,zz=Z0+7+Math.floor(i/4)*8;cyl(0x4a6a7a,x,y,zz,3.2,2.2);K.add('water',G.disc,0x1a4a5a,x,y+2.05,zz,{sx:3,sy:0.05,sz:3});}
    hcyl(0x8a9aa0,-420,y+1.6,Z0+24,1.4,5);box(CONC,-404,y,Z0+24,8,2,5);K.add('foam',G.box,0x4a6a50,-404,y+2.01,Z0+24,{sx:7.6,sy:0.02,sz:4.6});
    W.walk(-425,Z0+11,-399,Z0+11,y+2.6,{w:0.9,floor:y});
    box(0x9ab0c0,-381,y,Z0+46,18,4,20,{},'glass');for(let r=0;r<4;r++)for(let t=0;t<3;t++){box(0xe8e8e4,-381,y+0.6+t*1,Z0+39+r*4.5,14,0.06,1.4);K.add('leaf',G.box,0x9ad060,-381,y+0.7+t*1,Z0+39+r*4.5,{sx:13.6,sy:0.08,sz:1.3});glow(0xf8f0ff,-381,y+1.45+t*1,Z0+39+r*4.5,13,0.04,0.3);}
    box(0x2a2c2e,-366,y+0.8,Z0+26,1.2,0.15,40);for(let k=0;k<40;k++)box(0x8a8c90,-366,y,Z0+6.5+k,1,0.8,0.08);
    for(let k=0;k<10;k++)box(k%2?0x3a8a4a:0x2a5a9a,-366,y+0.95,Z0+8+k*3.6,0.8,0.4,0.6);
    for(let p=0;p<6;p++){const x=-359+(p%2)*2.4,zz=Z0+30+Math.floor(p/2)*3;box(0xb89a6a,x,y,zz,1.6,0.15,1.2);for(let t=0;t<4;t++)box(p%2?0x3a8a4a:0x2a5a9a,x,y+0.15+t*0.42,zz,1.5,0.4,1.1);}
    box(0xe8e8e4,-357,y,Z0+12,10,5,14);box(0x9aa0a6,-362.1,y,Z0+12,0.3,3.2,3);glow(0x30ff60,-362.3,y+3.6,Z0+14,0.05,0.2,0.2);}
  // the farm's front walk, hung along the cut, from the nutrient room to the packing floor
  W.walk(-858,Z1-1.6,-360,Z1-1.6,y+9,{w:1.2,hang:h.y1});W.stair(-858,Z1-3.2,y,y+9,0,{w:1});
}

// ===== the water works =====
export function water(P,h,W){
  const {K,G,box,cyl,hcyl,pipe,glow,THREE,reg,root,card,pick,out,Z0,Z1}=P,y=h.y0;
  // a basin: four walls with their coping, the water 0.4 m under the top
  const basin=(x,z,sx,sz,hh,col,key='water',wall=0.6)=>{for(const s of [-1,1]){box(CONC,x+s*(sx-wall)/2,y,z,wall,hh,sz);box(CONC,x,y,z+s*(sz-wall)/2,sx,hh,wall);}
    box(0xb8b4ac,x,y+hh,z,sx+0.2,0.12,0.3+0*sz);K.add(key,G.box,col,x,y+hh-0.4,z,{sx:sx-2*wall,sy:0.04,sz:sz-2*wall});};
  const rotor=(o,ax,v)=>{root.add(o);out.rotors.push({o,ax,v});};
  // drinking water: the raw water pumps, from the wells and the reservoir
  for(let i=0;i<6;i++){const zz=Z0+6+i*4;box(0x6a6c70,1374,y,zz,2.2,0.4,2.2);cyl(0x2a5a9a,1374,y+0.4,zz,0.6,1.2);cyl(0x3a6a9a,1374,y+1.6,zz,0.8,1.6);pipe(PC.raw,[1374,y+1,zz],[1380,y+1,zz],0.25);}
  pipe(PC.raw,[1380,y+1,Z0+4],[1380,y+1,Z0+28],0.4);pipe(PC.raw,[1380,y+1,Z0+16],[1404,y+1,Z0+16],0.5);
  // flocculation: three basins, two paddle reels turning slowly in each
  {const pm=reg(new THREE.MeshLambertMaterial({color:0x6a7a6a}));
    for(let b=0;b<3;b++){const x=1412+b*17;basin(x,Z0+20,16,24,5,0x4a5a48);
      for(const dx of [-4,4]){const g=new THREE.Group();for(let k=0;k<4;k++){const a=new THREE.Group();a.rotation.z=k/4*Math.PI*2;const pd=new THREE.Mesh(new THREE.BoxGeometry(0.25,2.2,20),pm);pd.position.y=1.6;a.add(pd);g.add(a);}
        const ax=new THREE.Mesh(new THREE.CylinderGeometry(0.15,0.15,22,8),pm);ax.rotation.x=Math.PI/2;g.add(ax);g.position.set(x+dx,y+4.7,Z0+20);rotor(g,'z',0.25+0.08*b);}
      box(0x3a5a7a,x,y+5,Z0+20-12.6,1.8,1.4,1.2);}}
  // settling: one long basin with lamella plates, launders across it, the sludge scraper's track
  {const x0=1440+22,x1=1522,cx=(x0+x1)/2;basin(cx,Z0+20,x1-x0,24,5.2,0x4a5a50);
    for(let x=x0+2;x<x1-2;x+=0.7)box(0xd8d8d0,x,y+4.2,Z0+20,0.04,1.2,20,{rz:0.85});
    for(let x=x0+6;x<x1;x+=12)box(0x8a8c90,x,y+5.1,Z0+20,0.8,0.5,22);
    W.walk(x0,Z0+7.4,x1,Z0+7.4,y+5.3,{w:1,floor:y});}
  // eight rapid sand filters in two rows, a pipe gallery with its valves in front; one of them backwashing
  {for(let i=0;i<8;i++){const x=1532+(i%4)*15,zz=Z0+12+Math.floor(i/4)*16;basin(x,zz,14,13,5,i===5?0xb8b0a0:0x5a7088,i===5?'foam':'water');box(0x8a8c90,x,y+4.2,zz,1,1,12);}
    pipe(PC.potable,[1524,y+1.5,Z0+30],[1590,y+1.5,Z0+30],0.6);pipe(PC.raw,[1524,y+2.8,Z0+30.6],[1590,y+2.8,Z0+30.6],0.5);
    for(let i=0;i<8;i++){const x=1532+(i%4)*15+(i>3?3:-3);K.add('m',G.disc,0xc02a20,x,y+3.6,Z0+29.5,{sx:0.45,sy:0.08,sz:0.45,rx:Math.PI/2});}
    W.walk(1525,Z0+20,1588,Z0+20,y+5.2,{w:1.2,floor:y});W.stair(1525,Z0+21.4,y,y+5.2,Math.PI,{w:1});}
  // UV reactors, chlorine contact tank with its baffles, the high-lift pumps that send the water up to the town
  {for(let i=0;i<4;i++){const zz=Z0+8+i*4;hcyl(0xc8ccd0,1606,y+1.5,zz,0.6,4);for(let k=0;k<3;k++)glow(0x7a6aff,1604.6+k*1.4,y+1.5,zz-0.62,0.3,0.3,0.05);pipe(PC.potable,[1603,y+1.5,zz],[1600,y+1.5,zz],0.3);}
    basin(1630,Z0+16,26,26,4.5,0x3a6a8a);for(let k=0;k<5;k++)box(CONC,1620+k*5,y,Z0+16+(k%2?3:-3),0.4,4.6,20);
    for(let i=0;i<4;i++){const x=1620+i*6;box(0x5a5c60,x,y,Z0+33,2.4,0.4,2.4);cyl(0x2a5a9a,x,y+0.4,Z0+33,0.7,1.2);cyl(0x3a6a9a,x,y+1.6,Z0+33,0.9,1.8);}
    pipe(PC.potable,[1616,y+4,Z0+33],[1645,y+4,Z0+33],0.6);pipe(PC.potable,[1645,y+4,Z0+33],[1645,h.y1+2,Z0+33],0.6);
    W.walk(1617,Z0+2.6,1643,Z0+2.6,y+4.7,{w:1,floor:y});}
  // the chemical bund: hypochlorite, alum, polymer, caustic; the dosing pumps
  {box(CONC,1630,y,Z0+46,30,0.9,16);box(0x6a6a66,1630,y+0.05,Z0+46,29,0.05,15);
    [[0xe8e8b0,'hypo'],[0xe8e8e4,'alum'],[0x3a6ab0,'poly'],[0xd8d8d0,'caustic']].forEach(([c],i)=>{const x=1620+i*7;cyl(c,x,y+0.1,Z0+44,1.6,4.2);W.ladder(x,Z0+42.3,y,y+4.3,-Math.PI/2);});
    for(let i=0;i<6;i++)box(0x8a4aa0,1619+i*2.2,y,Z0+51,1,0.8,0.8);pipe(PC.chem,[1617,y+1,Z0+52],[1617,y+1,Z0+18],0.12);}
  // wastewater: the inlet channels and their bar screens, the screenings skip; the grit chamber
  {for(let c=0;c<2;c++){const zz=Z0+10+c*5;box(CONC,1694,y,zz,26,2.2,3.6);K.add('water',G.box,0x4a4a32,1694,y+1.9,zz,{sx:25,sy:0.04,sz:2.6});
      for(let k=0;k<12;k++)box(0x5a5c5e,1688,y+1.6,zz-1.2+k*0.2,0.06,3,0.06,{rz:0.6});box(0x6a6c70,1687.4,y+2.2,zz,1.4,2.2,3.4,{rz:0.6});}
    box(0x6a8a6a,1682,y,Z0+22,4,1.8,3);cyl(CONC,1700,y,Z0+30,4.5,3.6);K.add('water',G.disc,0x4a4a32,1700,y+3.4,Z0+30,{sx:4.1,sy:0.05,sz:4.1});
    W.walk(1695.5,Z0+30,1704.5,Z0+30,y+3.8,{w:1});}
  // two aeration basins, churning white; the air header along each, its drop legs into the water
  {const x0=1714,x1=1836,cx=(x0+x1)/2;for(const zz of [Z0+14,Z0+38]){basin(cx,zz,x1-x0,20,6,0x6a7a5a,'foam');
      pipe(PC.air,[x0+2,y+7,zz-8.6],[x1-2,y+7,zz-8.6],0.4);for(let x=x0+4;x<x1;x+=6)pipe(PC.air,[x,y+7,zz-8.6],[x,y+5.5,zz-8.6],0.12);}
    W.walk(x0,Z0+26,x1,Z0+26,y+6,{w:1.6});W.stair(x0-0.2,Z0+26,y,y+6,Math.PI,{w:1.2});}
  // the clarifiers' bridges are the catwalks to their centres (plant.js turns them); the clarifiers themselves
  {out.bridges=[];const bm=reg(new THREE.MeshLambertMaterial({color:0xd8a030})),rm=reg(new THREE.MeshLambertMaterial({color:0xd8b020}));
    for(let c=0;c<2;c++){const cx=1864+c*30,cz=Z0+26;cyl(CONC,cx,y,cz,12,5);K.add('water',G.disc,0x3a4a4a,cx,y+4.8,cz,{sx:11.6,sy:0.05,sz:11.6});cyl(0x6a6c70,cx,y+5,cz,1.4,1.6);
      const g=new THREE.Group(),b=new THREE.Mesh(new THREE.BoxGeometry(12,0.5,1.4),bm);b.position.set(6,0,0);g.add(b);
      for(const s of [-0.7,0.7]){const r=new THREE.Mesh(new THREE.BoxGeometry(12,0.06,0.06),rm);r.position.set(6,1.1,s);g.add(r);}
      const sk=new THREE.Mesh(new THREE.BoxGeometry(0.3,4,11),bm);sk.position.set(11.5,-2.2,0);sk.rotation.y=Math.PI/2;g.add(sk);
      g.position.set(cx,y+5.6,cz);root.add(g);out.bridges.push(g);}}
  // the blowers that feed the basins' air
  {for(let i=0;i<4;i++){const zz=Z0+8+i*6;box(0x4a6a8a,1962,y,zz,4,2.6,3);cyl(0x8a9096,1957,y,zz,0.9,3.4);box(0x3a3c3e,1966,y,zz,1.6,1.8,1.6);pipe(PC.air,[1962,y+2.6,zz],[1962,y+5,zz],0.35);}
    pipe(PC.air,[1962,y+5,Z0+6],[1962,y+5,Z0+28],0.6);pipe(PC.air,[1962,y+5,Z0+6],[1836,y+7,Z0+5.4],0.6);
    box(0x9aa0a6,1962,y,Z0+40,14,4.5,10);for(let k=0;k<5;k++)glow(0xfff0d0,1957+k*2.4,y+3,Z0+34.9,1.6,0.8,0.05);}
  // two digesters, egg-shaped, clad in steel, with the stair tower between them; the gas holder; the engines
  {for(const x of [1992,2018]){K.add('m',G.sph,0xb8bcc0,x,y+13,Z0+20,{sx:8,sy:13,sz:8});cyl(0x6a6c70,x,y+25.6,Z0+20,1.4,1.4);pipe(PC.gas,[x,y+27,Z0+20],[2045,y+27,Z0+20],0.3);pipe(PC.sludge,[x,y+1,Z0+20],[x,y+1,Z0+34],0.4);}
    {let z=Z0+30,yy=y;for(let f=0;f<5;f++){const d=f%2?-1:1;W.stair(2005-d*3,z,yy,yy+5,d>0?0:Math.PI,{w:1});yy+=5;W.deck(2005+d*3.8*0+((d>0)?3:-3),z,2,2,yy,{rails:'s',floor:null});}
      W.deck(2005,Z0+25,32,3,y+25.8,{rails:'ns'});}
    K.add('m',G.sph,0xc8d0c0,2050,y,Z0+20,{sx:8,sy:8,sz:8});cyl(0x8a8c90,2050,y,Z0+20,8.2,0.8);pipe(PC.gas,[2045,y+27,Z0+20],[2045,y+7,Z0+20],0.3);
    for(let i=0;i<2;i++){const zz=Z0+36+i*7;box(0x3a7a4a,2058,y,zz,9,3,3.4);hcyl(0x8a8c90,2064,y+2.4,zz,0.6,3);pipe(0x5a5450,[2064,y+3,zz],[2064,h.y1+2,zz],0.35);}}
  // the belt presses and the cake skip; the control room up on its mezzanine
  {for(let i=0;i<2;i++){const zz=Z0+8+i*7;box(0x5a6a7a,2085,y,zz,8,2.4,2.6);box(0x2a2c2e,2085,y+2.4,zz,7.6,0.1,2.2);box(0x6a6c70,2090,y,zz+3.2,5,1.6,2.4);}
    box(0x6a4a2a,2093,y,Z0+22,4,1.8,4);
    W.deck(2098,Z0+40,22,14,y+7,{floor:y,rails:'nwe'});box(0xd8d8d0,2098,y+7,Z0+40,18,3.4,10);box(0x2a3a44,2098,y+8.2,Z0+34.95,16,1.6,0.1);
    for(let k=0;k<6;k++)glow(0xfff0c8,2091+k*2.8,y+9,Z0+34.9,2.2,1.4,0.05);W.stair(2084,Z0+34.4,y,y+7,0,{w:1.2});}
  // the hall's pipe rack along the back wall, and its front walk under the crown, a stair down at each end
  W.rack(1372,2110,Z0+1.8,y+12,[[PC.potable,0.6,0],[PC.raw,0.5,0],[PC.sludge,0.45,0],[PC.air,0.7,1.6],[PC.gas,0.3,1.6],[PC.chem,0.15,1.6],[PC.fire,0.35,1.6]],{w:3.2});
  W.walk(1372,Z1-1.6,2110,Z1-1.6,y+12,{w:1.2,hang:h.y1+2});W.stair(1372,Z1-3.2,y,y+12,0,{w:1});W.stair(2110,Z1-3.2,y,y+12,Math.PI,{w:1});
  // treated water to the falls; the effluent main
  pipe(PC.ret,[1840,y+3,Z1-7],[1380,y+3,Z1-7],0.6);pipe(PC.potable,[1380,y+9,Z1-6],[1380,y+30,Z1-6],0.6);
}

// ===== catwalks and service decks in the other halls =====
export function others(P,H,W){
  const {K,G,box,cyl,hcyl,pipe,glow,Z0,Z1,ZM}=P;
  // the reactor hall: the walk round the back of the pools, a bridge across each, stairs down at both ends
  {const h=H.reactor,y=h.y0;for(const px of [-1665,-1455]){W.walk(px-34,ZM-27,px+34,ZM-27,y+23.1,{w:1.6,rails:[-1]});W.walk(px,ZM-26,px,Z1-2,y+23.4,{w:2.4});box(0x6a6c70,px,y+24.5,ZM-16,3,1.4,3);}
    W.walk(-1699,ZM-27,-1421,ZM-27,y+23.1,{w:1.6,hang:h.y1});W.stair(-1718,ZM-28,y,y+23.1,0,{w:1.2});W.stair(-1402,ZM-28,y,y+23.1,Math.PI,{w:1.2});
    W.walk(-1750,Z1-1.6,-1370,Z1-1.6,y+34,{w:1.2,hang:h.y1+4});}
  // the turbine hall: the walk between the two sets at the operating floor, the gallery under the crane rail
  {const h=H.turbine,y=h.y0;W.walk(-2084,ZC-35,-1936,ZC-35,y+9,{w:2,floor:y});W.stair(-2088,ZC-35,y,y+9,0,{w:1.2});
    W.walk(-2210,Z0-0.5,-1810,Z0-0.5,h.y1-8.5,{w:1,rails:[1],hang:h.y1});W.walk(-2210,Z1+0.5,-1810,Z1+0.5,h.y1-8.5,{w:1,rails:[-1],hang:h.y1});
    for(let k=0;k<4;k++)box(0x6a7a8a,-1960+k*30,y+9,ZC-35+3,4,2.4,2);}
  // the switch room: a line of switchgear, its lamps; cable trays over it; a walk over the transformers
  {const h=H.power,y=h.y0;for(let i=0;i<32;i++){const x=-2660+i*1.2;box(0xb8bcc0,x,y,Z1-4,1.1,2.3,1.1);glow(i%7?0x30ff60:0xff4020,x,y+1.9,Z1-3.42,0.12,0.12,0.04);glow(0xfff0d0,x,y+1.5,Z1-3.42,0.3,0.12,0.04);}
    for(let k=0;k<3;k++)box(0xb89a2a,-2641,y+3.2+k*0.6,Z1-4,40,0.12,0.8);
    W.walk(-2372,Z1-6.5,-2290,Z1-6.5,y+7.8,{w:1,floor:y});W.stair(-2376.8,Z1-6.5,y,y+7.8,0,{w:1});
    for(let i=0;i<4;i++){const x=-2300-i*22;for(let k=0;k<3;k++){cyl(0xc8a860,x-2+k*2,y+9.2,Z1-12,0.18,1.6);for(let r=0;r<5;r++)cyl(0x8a6a3a,x-2+k*2,y+9.4+r*0.3,Z1-12,0.3,0.08);}}}
  // the air plant: a walk over the handlers, a stair to it; the humidifier racks; the duct's hangers
  {const h=H.air,y=h.y0;W.walk(1468,ZM,1574,ZM,y+15.5,{w:1.2,hang:h.y1});W.stair(1450,ZM,y,y+15.5,0,{w:1.2});
    for(let i=0;i<4;i++){const x=1560-i*30;W.ladder(x+11.2,ZM+6,y,y+14,0);for(let k=0;k<8;k++)pipe(PC.potable,[x-6+k*1.6,y+1,Z1-0.5],[x-6+k*1.6,y+9,Z1-0.5],0.06);}
    W.walk(1660,Z1-1.6,1810,Z1-1.6,y+18,{w:1.2,hang:h.y1});W.stair(1810,Z1-3,y,y+18,Math.PI,{w:1});}
  // the reservoir: the pump deck over the water, its vertical pumps, the walk to it along the wall
  {const h=H.reservoir,y=h.y0;W.deck(1500,ZM,30,10,y+48,{rails:'nsew'});for(let i=0;i<5;i++){const x=1488+i*6;cyl(0x2a5a9a,x,y+48,ZM,0.9,1.6);cyl(0x3a6a9a,x,y+49.6,ZM,1.1,1.8);pipe(PC.potable,[x,y+2,ZM+3],[x,y+48,ZM+3],0.35);}
    W.walk(1330,Z1-1.6,2410,Z1-1.6,y+48,{w:1.2,hang:h.y1+5});W.walk(1500,ZM+5,1500,Z1-1.6,y+48,{w:1.2,hang:h.y1+5});W.stair(1330,Z1-3.2,y+48,h.y1-0.5,0,{w:1});}
  // the servers: a walk over the hot aisles for the cable trays' sake
  {const h=H.servers,y=h.y0;W.walk(h.x0+10,Z1-1.6,h.x1-10,Z1-1.6,y+5.4,{w:1,hang:h.y1});W.stair(h.x0+6,Z1-3,y,y+5.4,0,{w:1});}
  // the stores: a mezzanine over the cold store, its stair
  {const h=H.stores,y=h.y0;W.deck(h.x1-90,ZC-34,40,40,y+10.2,{rails:'nsew'});W.stair(h.x1-112,ZC-50,y,y+10.2,0,{w:1.2});}
}

// ===== the plant's life (the list, 53 to 80): what moves, glows and stands about in the halls =====
export function more(P,H,W,TW){
  const {K,G,box,cyl,hcyl,pipe,glow,THREE,reg,root,card,pick,out,Z0,Z1,ZM,R}=P,pulses=[];
  const mover=(geo,col,ax,a,b,v,ph,x,y,z)=>{const m=new THREE.Mesh(geo,reg(new THREE.MeshLambertMaterial({color:col})));m.position.set(x,y,z);root.add(m);out.movers.push({o:m,ax,a,b,v,ph});return m;};
  const pulse=(col,x,y,z,sx,sy,sz,f)=>{const m=reg(new THREE.MeshBasicMaterial({color:col,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));const o=new THREE.Mesh(new THREE.BoxGeometry(sx,sy,sz),m);o.position.set(x,y,z);o.userData.noWire=true;root.add(o);pulses.push([m,f]);return o;};
  // 53: the pools' Cherenkov blue, breathing; 54: the refuelling bridge running over a pool
  {const h=H.reactor,y=h.y0;for(const px of [-1665,-1455])pulse(0x2a7aff,px,y+21.2,ZM-8,62,0.1,30,t=>0.25+0.12*Math.sin(t*0.7+px));
    const br=new THREE.Group(),bm=reg(new THREE.MeshLambertMaterial({color:0xd8a030}));const b1=new THREE.Mesh(new THREE.BoxGeometry(3,1.6,40),bm);b1.position.set(0,0,0);br.add(b1);const mast=new THREE.Mesh(new THREE.BoxGeometry(1.2,10,1.2),reg(new THREE.MeshLambertMaterial({color:0x8a8c90})));mast.position.set(0,-5,-4);br.add(mast);
    br.position.set(-1665,y+24.2,ZM-6);root.add(br);out.movers.push({o:br,ax:'x',a:-1695,b:-1635,v:0.004,ph:0});}
  // 55: the turbine hall's control desks; 56: the condenser water down to the reservoir
  {const h=H.turbine,y=h.y0;for(let k=0;k<5;k++){box(0x3a3c40,-2195+k*4,y,Z1-3,3,1,1.4);glow(0x30d0ff,-2195+k*4,y+1.6,Z1-3.5,2.6,1,0.05);}
    for(const zz of [ZC-22,ZC-48])pipe(0x3a6a9a,[-2010,y+1,zz-9],[-2010,H.reservoir.y0+40,zz-9],0.9);}
  // 57: the power's cable trays along the corridor to the town; 58: the battery hall's fire gas; 59: the diesels' day tanks
  {const h=H.power,y=h.y0;for(let k=0;k<12;k++)cyl(0xc02a20,-2660+k*1.6,y,Z1-10,0.4,1.9);for(let k=0;k<6;k++)hcyl(0xd8c890,-2440,y+1.2,Z0+8+k*9,1,3);}
  {const y=-13;for(let k=0;k<3;k++)box(0xb89a2a,0,y+4.4+k*0.5,ZC+4.6,2150,0.1,0.9);}
  // 60: the tape library's robot; 61: the operators at their desks
  {const h=H.servers,y=h.y0;box(0x2a2c30,h.x1-50,y,Z1-10,30,2.6,2);mover(new THREE.BoxGeometry(0.8,0.8,1),0xd8a030,'x',h.x1-64,h.x1-36,0.05,0,h.x1-50,y+1.8,Z1-8.6);}
  const KW=P.kit(),fig=(x,y,z,col)=>{KW.add('w',G.box,0x2a3a5a,x,y+0.45,z,{sx:0.32,sy:0.9,sz:0.24});KW.add('w',G.box,col,x,y+1.15,z,{sx:0.44,sy:0.6,sz:0.3});KW.add('w',G.sph4,0xe8c8a8,x,y+1.62,z,{sx:0.13,sy:0.15,sz:0.13});KW.add('w',G.sph4,0xf0f0f0,x,y+1.75,z,{sx:0.16,sy:0.08,sz:0.16});};
  {const h=H.control,y=h.y0;for(let r=0;r<3;r++)for(let i=0;i<7;i++)if((i+r)%2===0){fig(-75+i*25,y-0.3,ZC-64+30+r*8+1.6,0x3a4a6a);}}
  // 63: forklifts in the stores' aisles; 64: the vault door's wheel; 65: the tug train in the corridor
  {const h=H.stores,y=h.y0;for(let k=0;k<3;k++){const f=mover(new THREE.BoxGeometry(2.6,2.2,1.3),0xe8b818,'x',h.x0+80,h.x1-140,0.012+k*0.004,k*2,h.x0+200,y+1.1,Z0+9.75+k*15);
      const mast=new THREE.Mesh(new THREE.BoxGeometry(0.2,4,1.1),reg(new THREE.MeshLambertMaterial({color:0x3a3c3e})));mast.position.set(-1.4,1,0);f.add(mast);}
    const wh=new THREE.Mesh(new THREE.TorusGeometry(1.6,0.12,6,20),reg(new THREE.MeshLambertMaterial({color:0xb0b4b8})));wh.position.set(h.x1-20,y+5.5,Z0+1.3);root.add(wh);out.rotors.push({o:wh,ax:'z',v:0.3});}
  {const [,x0,x1,y0,,,z0]=[...['c',-1080,1080,-13,-6,0,ZC-12,ZC+6]];for(let k=0;k<4;k++)mover(new THREE.BoxGeometry(3,1.6,1.6),k?0x5a7a9a:0xd8a030,'x',x0+20-k*3.4,x1-30-k*3.4,0.006,0,0,y0+1.1,z0+9.6);}
  // 66: the scrubbers' beds, one regenerating (warm) while the other works; 80: the air plant's readout
  {const h=H.air,y=h.y0;for(let i=0;i<3;i++)pulse(0xff7a20,1430-i*14,y+12,Z0+17.4,4,8,0.1,t=>0.35*Math.max(0,Math.sin(t*0.15+i*2.1)));
    box(0x1a1c1e,1500,y,Z1-2,8,3.4,0.4);pulse(0x30ff90,1500,y+2.4,Z1-1.75,7,1.6,0.05,t=>0.55+0.1*Math.sin(t*3));}
  // 67: the water lab; 68: the reservoir's staff gauges; 69: the well pumps' motors turning; 70: the lift cars' lights
  {const h=H.water,y=h.y0;box(0xe8e8e4,1690,y,Z1-12,14,4,8);for(let k=0;k<4;k++)glow(0xf0f8ff,1685+k*3.4,y+2.4,Z1-7.95,2.4,1.2,0.05);}
  {const h=H.reservoir,y=h.y0;for(let x=h.x0+110;x<h.x1-60;x+=120)for(let k=0;k<14;k++)box(k%2?0xe8e8e0:0xc02a20,x-5.1,y+2+k*3,ZM,0.06,3,2.4);}
  {const h=H.wells,y=h.y0;for(const x of [2531,2631]){const f=new THREE.Mesh(new THREE.CylinderGeometry(1.1,1.1,0.3,10),reg(new THREE.MeshLambertMaterial({color:0x2a5a9a})));f.position.set(x,y+5.2,ZC-4);root.add(f);
      const mk=new THREE.Mesh(new THREE.BoxGeometry(1.4,0.32,0.2),reg(new THREE.MeshLambertMaterial({color:0xd8c020})));f.add(mk);out.rotors.push({o:f,ax:'y',v:4});}}
  for(const c of out.cars||[]){const l=new THREE.Mesh(new THREE.BoxGeometry(5,0.1,4),reg(new THREE.MeshBasicMaterial({color:0xfff4d8})));l.position.y=3.95;c.c.add(l);}
  // 71: a second shuttle in the east tunnel
  {const [s0,s1,sy]=out.shuttleRun;const m=mover(new THREE.BoxGeometry(9,3,3.2),0xd8a030,'x',s1,s0,0.017,1.5,s0,sy,ZC+2);m.userData.info=card('east');pick.push(m);}
  // 72, 73, 74, 75: refuge chambers, sprinkler mains along every crown, exit signs, bollards at the doors; 76: the crews
  for(const [k,h] of Object.entries(H)){if(k==='lobby')continue;const y=h.y0,L=h.x1-h.x0;
    box(0xe87a18,h.x0+12,y,Z1-6,6,2.6,2.6);glow(0x30ff60,h.x0+12,y+2.8,Z1-4.65,1.4,0.3,0.05);
    pipe(0xc02a20,[h.x0+3,h.y1-1.6,ZM-12],[h.x1-3,h.y1-1.6,ZM-12],0.18);pipe(0xc02a20,[h.x0+3,h.y1-1.6,ZM+12],[h.x1-3,h.y1-1.6,ZM+12],0.18);
    for(const x of [h.x0+4,h.x1-4])glow(0x20e060,x,y+3,Z1-1,0.06,0.5,1.2);for(let i=0;i<4;i++)cyl(0xd8b020,h.x0+2,y,Z1-6-i*1.6,0.12,1);
    const n=Math.max(2,Math.round(L/60));for(let i=0;i<n;i++){const x=h.x0+10+R()*(L-20),z=Z0+6+R()*(Z1-Z0-12);fig(x,y,z,i%2?0xe8d020:0xe87a18);}}
  {const wm=new THREE.Mesh(KW.build().w,reg(new THREE.MeshLambertMaterial({vertexColors:true})));wm.userData.info=card('crews');pick.push(wm);root.add(wm);}
  {const KM=P.kit();KM.add('w',G.box,0x2a3a5a,0,0.45,0,{sx:0.32,sy:0.9,sz:0.24});KM.add('w',G.box,0xe8d020,0,1.15,0,{sx:0.44,sy:0.6,sz:0.3});KM.add('w',G.sph4,0xe8c8a8,0,1.62,0,{sx:0.13,sy:0.15,sz:0.13});KM.add('w',G.sph4,0xf0f0f0,0,1.75,0,{sx:0.16,sy:0.08,sz:0.16});
    const gg=KM.build().w,mm=reg(new THREE.MeshLambertMaterial({vertexColors:true}));for(const [k,h] of Object.entries(H)){if(k==='lobby'||k==='control')continue;for(let i=0;i<2;i++){const m=new THREE.Mesh(gg,mm);m.position.set(h.x0+20,h.y0,Z1-3-i*1.2);root.add(m);out.movers.push({o:m,ax:'x',a:h.x0+15,b:h.x1-15,v:0.004+0.003*i,ph:i*2+h.x0});}}}
  // 78: bee boxes by the grain; 79: drones inspecting the backs of the tiles, in the void
  for(let k=0;k<6;k++){box(0xe8d8a0,-548+k*3,H.farm.y0,Z1-6,1.2,1,1);box(0x8a6a3a,-548+k*3,H.farm.y0+1,Z1-6,1.3,0.1,1.1);}
  {const N=12,a=new Float32Array(N*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(a,3));const m=reg(new THREE.PointsMaterial({map:TW.soft,size:6,color:0x60ff90,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));
    const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);out.drones=(t,screenY,rho)=>{for(let i=0;i<N;i++){const ang=t*0.02*(1+i%3*0.3)+i*0.52,r=0.2+0.06*i,x=1300*r*Math.cos(ang),z=900*r*Math.sin(ang);a.set([x,screenY(Math.min(0.99,rho(x,z)))+8+2*Math.sin(t+i),z],i*3);}
      g.attributes.position.needsUpdate=true;m.opacity=Math.sin(t*4)>0?1:0.4;};}
  out.pulse=t=>{for(const [m,f] of pulses)m.opacity=f(t);};
}

// ===== the plant's second list (158 to 180) =====
export function more2(P,H,W,TW){
  const {K,G,box,cyl,hcyl,pipe,glow,THREE,reg,root,card,pick,out,Z0,Z1,ZM,R}=P,tk=[];
  const pts=(arr,size,col,add=true,cols)=>{const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(arr,3));if(cols)g.setAttribute('color',new THREE.Float32BufferAttribute(cols,3));
    const m=reg(new THREE.PointsMaterial({map:P.soft,size,color:cols?0xffffff:col,vertexColors:!!cols,transparent:true,depthWrite:false,blending:add?THREE.AdditiveBlending:THREE.NormalBlending}));const o=new THREE.Points(g,m);o.userData.noWire=true;o.frustumCulled=false;root.add(o);return o;};
  const crane=(h,col)=>{const g=new THREE.Group(),m=reg(new THREE.MeshLambertMaterial({color:col}));const b=new THREE.Mesh(new THREE.BoxGeometry(3,2.2,Z1-Z0-2),m);g.add(b);const tr=new THREE.Mesh(new THREE.BoxGeometry(2.4,1.6,2.4),reg(new THREE.MeshLambertMaterial({color:0x3a3c3e})));tr.position.y=-1.8;g.add(tr);
    const hk=new THREE.Mesh(new THREE.BoxGeometry(0.1,8,0.1),reg(new THREE.MeshLambertMaterial({color:0x2a2a2a})));hk.position.y=-6.5;g.add(hk);g.position.set(h.x0+20,h.y1-4,ZM);root.add(g);out.movers.push({o:g,ax:'x',a:h.x0+20,b:h.x1-20,v:0.003,ph:h.x0});
    tk.push(t=>{tr.position.z=(Z1-Z0-8)/2*Math.sin(t*0.05+h.x0);hk.position.z=tr.position.z;});};
  // 158 the reactors' rod-drive status lamps, blinking; 159 steam from the turbines' relief valves; 160, 161 overhead cranes in the turbine hall and the stores
  {const h=H.reactor,a=[],c=[];for(const px of [-1665,-1455])for(let k=0;k<30;k++){a.push(px-24+k*1.6,h.y0+23.5,ZM+9);c.push(...(k%7===3?[1,0.6,0.1]:[0.2,1,0.3]));}const o=pts(a,0.9,0,true,c);tk.push(t=>{o.material.opacity=0.6+0.4*Math.sin(t*6);});}
  {const h=H.turbine,N=60,v=[];for(let i=0;i<N;i++)v.push(0,0,0);const o=pts(v,4,0xe8eef4,false);o.material.opacity=0.45;const a=o.geometry.attributes.position;
    tk.push(t=>{const on=(t%40)<9;o.visible=on;if(!on)return;for(let i=0;i<N;i++){const f=((t*0.5+i/N)%1);a.setXYZ(i,-2100+(i%3)*30+Math.sin(i)*0.5,h.y0+14+f*14,ZM-12+Math.cos(i*1.7)*f*2);}a.needsUpdate=true;});
    crane(h,0xe8b818);}
  crane(H.stores,0xd8a030);
  // 162 crates on the farm's packing conveyor; 163 the hens' house
  {const h=H.farm,y=h.y0,x0=h.x1-90,x1=h.x1-20,z=Z1-14;box(0x3a3c3e,(x0+x1)/2,y,z,x1-x0,0.9,1.2);const N=14,im=new THREE.InstancedMesh(new THREE.BoxGeometry(0.8,0.5,0.8),reg(new THREE.MeshLambertMaterial({color:0x8a6a3a})),N),m4=new THREE.Matrix4();root.add(im);
    tk.push(t=>{for(let i=0;i<N;i++){const f=((t*0.03+i/N)%1);im.setMatrixAt(i,m4.makeTranslation(x0+(x1-x0)*f,y+1.15,z));}im.instanceMatrix.needsUpdate=true;});
    const hx=h.x0+40,hz=Z1-12;box(0xd8c8a0,hx,y,hz,14,3,7);box(0x8a3a2a,hx,y+3,hz,14.6,0.3,7.6);for(let k=0;k<10;k++)K.add('e',G.sph4,k%3?0xf0ece0:0xa85a2a,hx-6+k*1.3,y+0.25,hz+4.5+Math.sin(k)*0.8,{sx:0.22,sy:0.25,sz:0.22});}
  // 164 the server racks' lamps flickering; 165 the chillers' fans turning
  {const h=H.servers,y=h.y0,a=[],c=[];for(let x=h.x0+12;x<h.x1-60;x+=3)for(let r=0;r<6;r++){a.push(x,y+0.8+((x*7+r)%5)*0.35,Z0+10+r*7.5);c.push(...((x+r)%11===0?[1,0.5,0.1]:[0.2,0.6,1]));}
    const o=pts(a,0.6,0,true,c);tk.push(t=>{o.material.opacity=0.5+0.5*Math.abs(Math.sin(t*17));});
    for(let k=0;k<4;k++){const x=h.x1-50+k*9;box(0x8a8c90,x,y,Z1-6,7,3,5);const f=new THREE.Mesh(new THREE.CylinderGeometry(2.2,2.2,0.2,12),reg(new THREE.MeshLambertMaterial({color:0x2a2c2e})));f.position.set(x,y+3.2,Z1-6);root.add(f);
      const bl=new THREE.Mesh(new THREE.BoxGeometry(4.2,0.25,0.5),reg(new THREE.MeshLambertMaterial({color:0x8a8c8e})));f.add(bl);out.rotors.push({o:f,ax:'y',v:6});}}
  // 166 the ozone generator's violet; 167 the diesels' Monday test, their stacks smoking; 168 the battery strings' status strips
  {const h=H.water;const m=new THREE.Mesh(new THREE.BoxGeometry(6,2,0.1),reg(new THREE.MeshBasicMaterial({color:0xb070ff,transparent:true,blending:THREE.AdditiveBlending})));m.position.set(h.x0+40,h.y0+2.4,Z1-2.5);root.add(m);tk.push(t=>{m.material.opacity=0.5+0.3*Math.sin(t*2.3);});}
  {const h=H.power,y=h.y0,N=80,v=new Array(N*3).fill(0),o=pts(v,5,0x5a5a5a,false),a=o.geometry.attributes.position;o.material.opacity=0.5;
    tk.push((t,dt,st)=>{const on=st.dow===1&&st.hour>10&&st.hour<11;o.visible=on;if(!on)return;for(let i=0;i<N;i++){const f=((t*0.3+i/N)%1),k=i%6;a.setXYZ(i,-2440+Math.sin(i*2.1)*f*3,y+10+f*24,Z0+8+k*9);}a.needsUpdate=true;});
    for(let k=0;k<10;k++)glow(0x30ff60,-2660+k*1.6,y+2.2,Z1-9.55,1.2,0.08,0.05);}
  // 169 low emergency strips along the corridor; 170 the PA horns, 171 gas cylinders in their cages, 172 first-aid and eyewash points,
  // 173 each hall's name stencilled big on its far wall, 174 hazard stripes at the doors, 175 cameras with their red lamps
  glow(0x30ff80,0,-12.8,ZC+5.6,2150,0.06,0.06);glow(0x30ff80,0,-12.8,ZC-11.6,2150,0.06,0.06);
  const CAM=[],NAMES={reactor:'REACTORS',turbine:'TURBINE HALL',power:'POWER',farm:'FARMS',water:'WATER WORKS',air:'AIR PLANT',reservoir:'RESERVOIR',servers:'SKY SERVERS',stores:'STORES',control:'CONTROL',wells:'WELLS',hangar:'HANGAR',quantum:'QUANTUM',cryo:'HELIUM PLANT',cooling:'CHILLED WATER',archive:'ARCHIVE',oxygen:'OXYGEN',nitrogen:'NITROGEN',undercroft:'UNDERCROFT',recycle:'RECYCLING',refuge:'REFUGE',mill:'MILL',works:'WORKS',stope1:'STOPE 1',stope2:'STOPE 2'};
  for(const [k,h] of Object.entries(H)){if(k==='lobby')continue;const y=h.y0,yt=h.y1-6;
    cyl(0x6a6c6e,h.x0+30,y,Z0+1.2,0.08,yt-y);K.add('e',G.cone,0x8a8c8e,h.x0+30,yt+0.4,Z0+1.8,{sx:0.5,sy:0.9,sz:0.5,rx:-Math.PI/2});
    for(let i=0;i<4;i++)cyl(i%2?0x3a7a3a:0x8a8c8e,h.x1-25+i*0.6,y,Z0+1,0.22,1.5);box(0x5a5c5e,h.x1-24,y,Z0+1.2,3,1.8,1.4);
    box(0x2a8a3a,h.x0+40,y+1.2,Z1-0.4,0.6,0.6,0.2);box(0xf0f0f0,h.x0+40,y+1.47,Z1-0.55,0.4,0.06,0.02);box(0xf0f0f0,h.x0+40,y+1.47,Z1-0.55,0.06,0.4,0.02);
    for(let i=0;i<8;i++)box(i%2?0x1a1a1a:0xe8c018,h.x0+0.6,y,Z0+4+i*0.8,0.3,0.02,0.8);
    CAM.push(h.x0+6,yt+1.5,Z1-1.2,h.x1-6,yt+1.5,Z0+1.2);box(0x1a1a1a,h.x0+6,yt+1.2,Z1-1.2,0.6,0.4,0.9);
    const nm=NAMES[k];if(nm&&k!=='hangar'){const c=document.createElement('canvas');c.width=1024;c.height=128;const g=c.getContext('2d');g.fillStyle='rgba(0,0,0,0)';g.clearRect(0,0,1024,128);g.fillStyle='#e8c018';g.font='bold 100px sans-serif';g.textAlign='center';g.fillText(nm,512,100);
      const m=new THREE.Mesh(new THREE.PlaneGeometry(Math.min(60,(h.x1-h.x0)*0.5),7.5),reg(new THREE.MeshLambertMaterial({map:new THREE.CanvasTexture(c),transparent:true,depthWrite:false})));m.position.set((h.x0+h.x1)/2,Math.min(h.y1-8,y+16),Z0+0.6);root.add(m);}}
  {const o=pts(CAM,1.2,0xff2010);tk.push(t=>{o.material.opacity=Math.sin(t*2)>0?1:0.2;});}
  // 176 the canteen in the lobby; 177 the radiation portal monitors at the reactors' door; 178 the air handlers' intake fans; 179 streamers on the
  // air outlets, showing the flow; 180 pressure gauges on the mains
  {const h=H.lobby;if(h){const y=h.y0;for(let i=0;i<6;i++){const x=(h.x0+h.x1)/2-15+i*6;box(0xd8d0c0,x,y+0.75,ZM,2.4,0.08,1.2);for(const s of [-1,1])box(0x8a3a2a,x,y,ZM+s*1.2,2,0.45,0.4);}box(0xc0c4c8,(h.x0+h.x1)/2,y,ZM+8,16,1,1.2);}}
  {const h=H.reactor;for(const s of [0,4]){box(0xd8d8d0,h.x1-12,y0(h),Z1-8-s,0.4,2.4,0.4);box(0xd8d8d0,h.x1-12,y0(h),Z1-10-s,0.4,2.4,0.4);box(0xd8d8d0,h.x1-12,y0(h)+2.4,Z1-9-s,0.4,0.3,2.4);glow(0x30ff60,h.x1-12,y0(h)+2.9,Z1-9-s,0.3,0.15,0.3);}}
  {const h=H.air,y=h.y0;for(let i=0;i<4;i++){const f=new THREE.Mesh(new THREE.CylinderGeometry(2.6,2.6,0.2,14),reg(new THREE.MeshLambertMaterial({color:0x3a3c3e})));f.rotation.z=Math.PI/2;f.position.set(h.x0+18+i*12,y+6,Z1-1.4);root.add(f);
      const b=new THREE.Mesh(new THREE.BoxGeometry(0.25,5,0.5),reg(new THREE.MeshLambertMaterial({color:0x8a8c8e})));f.add(b);out.rotors.push({o:f,ax:'x',v:3+i*0.2});}
    const SR=[];for(let i=0;i<6;i++){const m=new THREE.Mesh(new THREE.BoxGeometry(0.05,1.4,0.2),reg(new THREE.MeshLambertMaterial({color:0xe84a1a})));m.position.set(h.x1-40+i*5,y+12,Z0+1.5);root.add(m);SR.push(m);}
    tk.push((t,dt,st)=>{SR.forEach((m,i)=>{m.rotation.x=-0.6-0.5*(st.air||0.5)+0.15*Math.sin(t*9+i);});});}
  for(const [k,h] of Object.entries(H)){if(k==='lobby'||k==='hangar')continue;for(let x=h.x0+50;x<h.x1-20;x+=80){K.add('e',G.cyl,0xf0f0ea,x,h.y1-1.6,ZM-11.6,{sx:0.35,sy:0.06,sz:0.35,rx:Math.PI/2});}}
  function y0(h){return h.y0;}
  out.tick2=(t,dt,st)=>{for(const f of tk)f(t,dt,st||{});};
}
