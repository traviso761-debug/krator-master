// The Novacula: the hull. Fan work after the Empire's superweapon in Foundation's third season (Apple TV+). Nothing
// from the series, its models, its art or its sound is used: every shape here is this project's own geometry, made in
// the Imperial manner (black metal, gold, hard symmetry), after the name (novacula: Latin for a razor) and after the
// physics of a black hole bomb (cage.js), which is what this ship carries: two blades that end in claws, holding a
// gimbal ring, and in the ring a spinning black hole in a mirror cage that can be widened or drawn in.
//
// Axes: the hole is at the origin, +x is the bow and the way the weapon fires, +y is up. Lengths in metres.
import {tube,sweep,lathe,SECT} from '../starship/parts.js';
import {blackHoleBomb} from './cage.js';
import {weapon} from './weapon.js';
import {buildEscorts} from './escorts.js';

// A razor's section: flat, thick at the middle, ground to an edge on both sides.
const BLADE=[[1,0],[0.62,0.34],[0,1],[-0.62,0.34],[-1,0],[-0.62,-0.34],[0,-1],[0.62,-0.34]];

function mkRng(seed){let s=seed>>>0;return()=>{s=(s+0x6D2B79F5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);
  t^=t+Math.imul(t^(t>>>7),t|61);return((t^(t>>>14))>>>0)/4294967296;};}

export function model(api){
  const {THREE,C,scene,fold}=api;
  const K=C.ship||{};
  const rnd=mkRng(K.seed==null?3125:K.seed);
  const M=api.palette({hull:0x2e3138,panelA:0x35383f,panelB:0x2a2d33,dark:0x14161a,trim:0x5a5e66,
                       glass:0x0e141a,lit:0xffd49a,specular:0x4a4438,shininess:28});
  const gold=new THREE.MeshPhongMaterial({color:0xb48c3c,specular:0xffe2a0,shininess:70,flatShading:true});
  const goldDim=new THREE.MeshPhongMaterial({color:0x6e5426,specular:0x8a6a30,shininess:40,flatShading:true});
  const nozzleMat=new THREE.MeshPhongMaterial({color:0x1a1c20,specular:0x3a3a40,shininess:20,side:THREE.DoubleSide});

  const ship=new THREE.Group();ship.name='novacula';scene.add(ship);
  const pick=[];
  const part=(name,info)=>{const g=new THREE.Group();g.userData.info={name,info};ship.add(g);pick.push(g);return g;};
  const box=(parts,mat,x,y,z,w,h,d)=>{const m=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),mat);m.position.set(x,y,z);parts.push(m);return m;};
  const X=new THREE.Vector3(1,0,0);
  const bar=(parts,mat,a,b,h,d)=>{const A=new THREE.Vector3(...a),B=new THREE.Vector3(...b),L=A.distanceTo(B);
    const m=new THREE.Mesh(new THREE.BoxGeometry(L,h,d),mat);m.position.copy(A).add(B).multiplyScalar(0.5);
    m.quaternion.setFromUnitVectors(X,B.clone().sub(A).normalize());parts.push(m);return m;};

  const RC=K.ringRadius||1520;          // the gimbal ring; the widest cage must fit inside it
  const heelX0=-5600,heelX1=-6600;

  // ---- the heel ----
  {
    const g=part('The heel','The block the two blades are forged into. Six drives aft, the command ziggurat on top, '+
      'and inside it the reactors and the matter store that feed the spine.');
    const P=[];
    P.push(tube(THREE,[
      {x:heelX0+260,rz:420,ry:170},{x:heelX0,rz:760,ry:300},{x:heelX0-300,rz:880,ry:370},
      {x:heelX1+180,rz:900,ry:390},{x:heelX1,rz:820,ry:340}],0,M.hull,true,true,SECT.hex));
    for(let i=0;i<24;i++){
      const x=heelX1+160+rnd()*(heelX0-heelX1-200),z=(rnd()-0.5)*1250,w=90+rnd()*220,d=80+rnd()*260;
      box(P,rnd()<0.5?M.panelA:M.panelB,x,372+rnd()*10,z,w,18+rnd()*16,d);
    }
    for(const x of [heelX0-120,heelX1+260])box(P,gold,x,0,0,40,790,1820);
    for(const s of [-1,1])for(let deck=0;deck<3;deck++)for(let i=0;i<26;i++){
      const x=heelX1+240+i*((heelX0-heelX1-400)/25);
      box(P,M.lit,x,-120+deck*95,s*(895-deck*8),14,9,6);
    }
    fold(g,P);
  }

  // ---- the command ziggurat ----
  {
    const g=part('The command ziggurat','Stepped like the Imperial palace and for the same reason: so that whoever '+
      'stands at the top is seen to stand there. The fire command is in the uppermost step, under the spire, looking '+
      'down the spine at the cage.');
    const P=[];
    let y=380;const cx=-6150;
    const steps=[[700,820,110],[560,660,100],[430,500,95],[310,350,90],[190,210,140]];
    steps.forEach(([w,d,h],k)=>{
      box(P,k%2?M.panelA:M.hull,cx+k*18,y+h/2,0,w,h,d);
      box(P,gold,cx+k*18,y+h-6,0,w+16,12,d+16);
      const nw=Math.max(4,Math.round(d/48));
      for(let i=0;i<nw;i++)box(P,M.lit,cx+k*18+w/2+3,y+h*0.45,-d/2+(i+0.5)*d/nw,6,h*0.22,d/nw*0.55);
      for(const s of [-1,1])for(let i=0;i<Math.round(w/60);i++)box(P,M.lit,cx+k*18-w/2+(i+0.5)*60,y+h*0.45,s*(d/2+3),30,h*0.2,6);
      y+=h;
    });
    const sp=new THREE.Mesh(new THREE.CylinderGeometry(6,34,520,8),gold);sp.position.set(cx+72,y+260,0);P.push(sp);
    const orb=new THREE.Mesh(new THREE.OctahedronGeometry(30,0),M.lit);orb.position.set(cx+72,y+530,0);P.push(orb);
    fold(g,P);
  }

  // ---- the blades, and the claws they end in ----
  // Each blade runs flat from the heel, then bends out round the cage as a claw, through the gimbal ring at its
  // widest, and closes in again ahead of it: the razor's two edges, with the hole between them.
  for(const s of [-1,1]){
    const g=part(s<0?'The port blade':'The starboard blade','One of the two blades the ship is named for: from the '+
      'heel to the claw that holds the gimbal ring, and on round the cage to the tine ahead of it. The gold along its '+
      'ridge carries the field that keeps the mirror in shape.');
    const P=[];
    const st=[
      {x:-1550,rz:250,ry:130,cz:s*700},
      {x:-3000,rz:285,ry:140,cz:s*620},
      {x:-4600,rz:270,ry:150,cz:s*560},
      {x:heelX0-100,rz:240,ry:160,cz:s*520},
    ];
    P.push(tube(THREE,st,0,M.hull,false,true,BLADE));
    for(let i=0;i<st.length-1;i++)for(const v of [1,-1])
      bar(P,gold,[st[i].x,v*st[i].ry,st[i].cz],[st[i+1].x,v*st[i+1].ry,st[i+1].cz],8,26);
    // the claw: a sweep round the ring from the end of the blade to the tine
    const path=[];
    const a0=Math.PI-Math.asin(700/RC)*1.0,a1=0.42,n=24;
    path.push({p:[-1700,0,s*690]});
    for(let i=0;i<=n;i++){const a=a0+(a1-a0)*i/n,t=i/n;
      path.push({p:[RC*Math.cos(a),0,s*RC*Math.sin(a)],w:1-t});}
    for(let i=0;i<path.length;i++){const a=path[Math.max(0,i-1)].p,b=path[Math.min(path.length-1,i+1)].p;
      const d=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],l=Math.hypot(...d);path[i].dir=d.map(c=>c/l);
      const w=path[i].w==null?1:path[i].w;path[i].rz=40+220*Math.pow(w,0.7);path[i].ry=20+110*Math.pow(w,0.8);}
    P.push(sweep(THREE,path,0,M.hull,BLADE));
    // gold down the claw's ridge, and lit points on its inner edge facing the cage
    for(let i=1;i<path.length-1;i++){const p=path[i].p,q=path[i+1].p;
      bar(P,gold,[p[0],path[i].ry,p[2]],[q[0],path[i+1].ry,q[2]],8,22);
      if(i%3===0){const r=Math.hypot(p[0],p[2]),k=(r-path[i].rz*0.9)/r;box(P,M.lit,p[0]*k,0,p[2]*k,26,10,26);}}
    // plating on the flat of the blade
    for(let i=0;i<40;i++){
      const x=-5400+rnd()*3700,t=(x+5400)/3700,cz=s*(520+180*t),rz=250,u=(rnd()*0.7+0.1)*(rnd()<0.5?-1:1);
      for(const v of [1,-1]){const m=box(P,rnd()<0.5?M.panelA:M.panelB,x,v*(140*(1-0.9*Math.abs(u))+4),cz+u*rz,60+rnd()*220,10+rnd()*8,30+rnd()*40);
        m.rotation.x=v*Math.sign(u)*Math.atan(0.3);}
    }
    fold(g,P);
  }

  // ---- the gimbal ring, held by the claws ----
  {
    const g=part('The gimbal ring','Fifteen hundred metres in radius and set across the ship, so that the bow is open '+
      'to the weapon. The claws hold it at its sides; the telescopic struts from it hold the cage, and draw in or let '+
      'out as the cage is tightened or widened.');
    const P=[];
    const tor=new THREE.Mesh(new THREE.TorusGeometry(RC,70,12,128),M.hull);tor.rotation.y=Math.PI/2;P.push(tor);
    for(const dx of [-80,80]){const b=new THREE.Mesh(new THREE.TorusGeometry(RC,24,6,128),gold);b.rotation.y=Math.PI/2;b.position.x=dx;P.push(b);}
    for(let i=0;i<36;i++){const a=i/36*Math.PI*2;box(P,i%3?M.panelB:M.lit,0,Math.sin(a)*(RC-72),Math.cos(a)*(RC-72),60,i%3?40:16,i%3?40:16);}
    fold(g,P);
  }

  // ---- the spine: the feed ----
  // From the heel's matter store to the injector on the cage's aft wall. The sixteen rings light heel to bow as the seed
  // wave is made and sent in.
  const spineX0=heelX0,spineX1=-1640,R=130;
  const rings=[];
  {
    const g=part('The spine','The feed: from the matter store in the heel to the injector on the cage\'s aft wall. It '+
      'carries the parcels of matter for the Penrose process and for spinning the hole up, and it makes the seed wave '+
      'that the bomb grows from. Its sixteen rings light heel to bow as the seed is sent in.');
    const P=[];
    P.push(tube(THREE,[{x:spineX1,rz:R*0.9,ry:R*0.9},{x:spineX1-200,rz:R,ry:R},{x:spineX0+300,rz:R,ry:R},{x:spineX0,rz:R*1.4,ry:R*1.4}],
      0,M.dark,true,true,SECT.ring(20)));
    for(let k=0;k<6;k++){const a=k/6*Math.PI*2+0.26;
      bar(P,k%2?M.trim:goldDim,[spineX0+300,Math.cos(a)*R*1.04,Math.sin(a)*R*1.04],[spineX1-160,Math.cos(a)*R*1.04,Math.sin(a)*R*1.04],18,18);}
    for(const x of [-4800,-3600,-2400]){
      const half=x<-4000?545:x<-3000?600:660;
      box(P,M.hull,x,0,0,140,90,half*2);box(P,gold,x,47,0,90,6,half*2-40);
      for(const s of [-1,1])box(P,M.panelB,x,0,s*(R+70),220,240,90);
    }
    // the injector: a gold horn on the end of the spine, its mouth towards the hole
    const horn=lathe(THREE,[[R*0.9,0],[R*1.3,80],[R*2.1,200]],24,new THREE.MeshPhongMaterial({color:0xb48c3c,specular:0xffe2a0,shininess:70,side:THREE.DoubleSide}));
    horn.rotation.z=-Math.PI/2;horn.position.x=spineX1;P.push(horn);
    fold(g,P);
    const n=K.rings||16;
    for(let i=0;i<n;i++){
      const x=-5300+i*(3400/(n-1));
      const m=new THREE.Mesh(new THREE.TorusGeometry(R+60,30,8,40),
        new THREE.MeshPhongMaterial({color:0x3c3428,specular:0x806a40,shininess:40,emissive:0x000000}));
      m.rotation.y=Math.PI/2;m.position.x=x;g.add(m);rings.push(m);
    }
  }

  // ---- the engines ----
  const glows=[];
  {
    const g=part('The engines','Six drives across the heel, in two rows. They burn harder when the weapon fires: '+
      'the ship has to be held against its own recoil.');
    const P=[];
    for(const y of [-175,175])for(const z of [-540,0,540]){
      const bell=lathe(THREE,[[150,0],[205,150],[255,320]],24,nozzleMat);
      bell.rotation.z=Math.PI/2;bell.position.set(heelX1+60,y,z);P.push(bell);
      const collar=new THREE.Mesh(new THREE.CylinderGeometry(170,170,60,24),gold);collar.rotation.z=Math.PI/2;
      collar.position.set(heelX1+40,y,z);P.push(collar);
    }
    fold(g,P);
    for(const y of [-175,175])for(const z of [-540,0,540]){
      const d=new THREE.Mesh(new THREE.CircleGeometry(235,24),new THREE.MeshBasicMaterial({color:0x7fb0ff}));
      d.rotation.y=-Math.PI/2;d.position.set(heelX1-200,y,z);d.userData.noWire=true;g.add(d);
      const pl=new THREE.Mesh(new THREE.ConeGeometry(210,1,24,1,true),new THREE.MeshBasicMaterial({color:0x6a9cff,transparent:true,
        opacity:0.2,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));
      // the cone's base at the nozzle, its point up its own +y; turned 90 degrees round z that is -x, aft
      pl.geometry.translate(0,0.5,0);pl.rotation.z=Math.PI/2;pl.position.set(heelX1-200,y,z);pl.userData.noWire=true;
      pl.scale.set(1,700,1);g.add(pl);glows.push({disc:d,plume:pl});
    }
  }

  // ---- the bomb, and the struts that hold its cage in the ring ----
  const B=blackHoleBomb(api,{parent:ship,M:K.holeM||80,a0:K.spin==null?0.99:K.spin,rm0:K.cageIdle||18,rmMin:K.cageMin||4,rmMax:K.cageIdle||18,ringR:RC});
  B.cage.userData.info={name:'The mirror cage','info':'A geodesic sphere of mirror tiles round the hole. It sends the '+
    'waves the hole has amplified back in to be amplified again: that is what makes it a bomb. Its size sets the '+
    'frequency of the trapped wave, and only a wave turning slower than the horizon (w < m W_H) '+
    'grows: too tight a cage and nothing happens. At rest it stands wide and its mirror is off, so nothing can grow; '+
    'to fire it draws in and the mirror comes on. The tiles on the bow side fold away to let the light out.'};
  pick.push(B.cage,B.lens);
  const struts=[];
  {
    const sm=new THREE.MeshPhongMaterial({color:0x2a2d33,specular:0x5a5040,shininess:30,flatShading:true});
    for(const deg of [60,90,120,240,270,300]){const a=deg*Math.PI/180,dir=new THREE.Vector3(0,Math.sin(a),Math.cos(a));
      const outer=new THREE.Mesh(new THREE.CylinderGeometry(34,34,1,8),sm),inner=new THREE.Mesh(new THREE.CylinderGeometry(22,22,1,8),gold);
      outer.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),dir);inner.quaternion.copy(outer.quaternion);
      ship.add(outer,inner);struts.push({dir,outer,inner});}
  }
  const placeStruts=()=>{const r=B.radius();for(const s of struts){
    const L=RC-60-r,Lo=Math.min(L,420),Li=L;
    s.outer.scale.set(1,Lo,1);s.outer.position.copy(s.dir).multiplyScalar(RC-60-Lo/2);
    s.inner.scale.set(1,Li,1);s.inner.position.copy(s.dir).multiplyScalar(r+Li/2);}};
  placeStruts();

  // ---- more of her: radiators down the heel's flanks, sensor dishes, the shuttle dock, hull lights ----
  {
    const g=part('The heel\'s works','Radiators down both flanks of the heel (the reactors run hot even when the weapon is cold), '+
      'sensor dishes on the shoulders, and the shuttle dock on the dorsal deck, where the escorts\' boats come and go.');
    const P=[],fin=new THREE.MeshPhongMaterial({color:0x2a2620,specular:0x806040,shininess:30,flatShading:true});
    for(const s of [-1,1])for(let i=0;i<9;i++){const x=heelX1+160+i*95;
      const f=new THREE.Mesh(new THREE.BoxGeometry(60,520,8),fin);f.position.set(x,0,s*(930+260));f.rotation.x=s*0.0;P.push(f);
      const r=new THREE.Mesh(new THREE.BoxGeometry(62,6,520),gold);r.position.set(x,s>0?262:-262,s*(930+260)-s*0);
      r.position.set(x,262,s*1190);P.push(r);}
    for(const s of [-1,1]){const arm=new THREE.Mesh(new THREE.BoxGeometry(900,40,40),M.dark);arm.position.set(heelX1+500,0,s*930);P.push(arm);}
    for(const [x,z] of [[-5750,-640],[-5750,640],[-6450,-560],[-6450,560]]){
      const d=lathe(THREE,[[4,0],[50,18],[90,48]],18,new THREE.MeshPhongMaterial({color:0x8e9298,specular:0xffffff,shininess:60,side:THREE.DoubleSide}));
      d.position.set(x,420,z);d.rotation.z=0.5;P.push(d);const m=new THREE.Mesh(new THREE.CylinderGeometry(8,8,70,6),M.dark);m.position.set(x,385,z);P.push(m);}
    // the dock: a recess with its lights, where the shuttles land
    box(P,M.dark,-5700,392,0,240,30,300);
    for(let i=0;i<10;i++)for(const s of [-1,1])box(P,M.lit,-5810+i*24,410,s*150,8,8,8);
    // nav lights and running lights down the spine and the claws
    const red=new THREE.MeshBasicMaterial({color:0xff4030}),grn=new THREE.MeshBasicMaterial({color:0x40ff70});
    for(let i=0;i<12;i++){box(P,i%2?red:grn,-5200+i*300,R*1.05,0,14,14,14);}
    fold(g,P);
  }
  const E=buildEscorts(api,ship,K.escorts);
  pick.push(...E.pick);

  const W=weapon(api,{ship,rings,glows,B,placeStruts});
  pick.push(...W.pick);

  return {
    radius:4200,
    photoTarget:()=>new THREE.Vector3(),
    minD:300,
    adaptiveNear:true,
    group:ship,
    pick,
    buttons:W.buttons,
    hud:W.hud,
    hashExtra:W.hashExtra,
  };
}
