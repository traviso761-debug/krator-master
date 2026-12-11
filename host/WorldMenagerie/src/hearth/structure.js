// What holds Hearthdeep up, and how it was dug. Piers and ribs under every roof, struts raked out of the wall, the
// mast and its braces up the long rise, the steel sets and bolts that keep the rock where it is; and the marks of the
// digging: drill lines, old adits, and the headings where it is still going on.
import {mkRng} from '../core/rng.js';
export function structure(kit){
  const {THREE,root,put,flush,pipe,part,polar,V,M,basic,ph,BOX,CYL,CYL8,SPH,CONE,TIERS,tierY,tierR,RC,S,RA,wallR,rock,berthA,SITES,many,at,walk,LAMP,POST}=kit;
  const R=mkRng(6007),TAU=Math.PI*2,HALL=-2500,ticks=[],clearRA=(a,w)=>SITES.near(a,RA)>w;
  // a pier of rock left standing: waisted, flaring into the roof, never quite round
  const pier=(B,r,a,y0,y1,w,mat=M.stone)=>{const h=y1-y0,pts=[];for(let k=0;k<=14;k++){const u=k/14;pts.push(new THREE.Vector2(w*(1+0.65*Math.pow(1-u,6)+1.5*Math.pow(u,7)),h*u));}
    const g=new THREE.LatheGeometry(pts,18),p=g.attributes.position;for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),k=1+0.22*(rock.noise(x/w*1.4+a*20,y/w*0.7,z/w*1.4)-0.5);p.setXYZ(i,x*k,y,z*k);}
    g.computeVertexNormals();const c=polar(r,a,y0);put(B,g,mat,c.x,c.y,c.z,{uv:[3,Math.max(1,h/110)]});
    for(const f of [0.2,0.5,0.76])put(B,CYL,M.dark,c.x,y0+h*f,c.z,{sx:w*1.16,sy:4,sz:w*1.16});};
  // a built-up steel beam between two points: two chords and their lacing
  const truss=(B,p,q,d,mat=M.rust,r=1.6)=>{const n=Math.max(2,Math.round(p.distanceTo(q)/(d*1.3))),o=V(0,-d,0),L=u=>p.clone().lerp(q,u);pipe(B,mat,p,q,r,CYL8);pipe(B,mat,p.clone().add(o),q.clone().add(o),r,CYL8);
    for(let k=0;k<n;k++)pipe(B,mat,k%2?L(k/n):L(k/n).add(o),k%2?L((k+1)/n).add(o):L((k+1)/n),r*0.6,CYL8);};

  {const g=part('The great piers','Rock that was left when the rest was taken. Twelve hold the roof of the engineering hall, twelve the dock\'s, and sixteen stand on the top ledge under the roof of the city. The iron bands were put on after the Second Fall, and are checked every week by ear, with a hammer.'),B=new Map();
    for(let k=0;k<6;k++)for(const s of [-1,1])pier(B,1300,k*Math.PI/3+s*0.2,HALL,-1898,44);
    for(let k=0;k<16;k++){const a=k/16*TAU+0.1;if(SITES.near(a,SITES.water)<0.16)continue;pier(B,1515,a,tierY(7),-498,17);for(const s of [-1,1])for(const dr of [-1,1])pipe(B,M.rust,polar(1515+dr*16,a,-575),polar(1515+dr*85,a+s*60/1515,-502),3,CYL8);}
    for(let k=0;k<6;k++)for(const s of [-1,1]){pier(B,1230,berthA(k)+s*0.25,-420,252,30);pier(B,640,berthA(k)+s*0.27,-420,252,20);}
    flush(B,g);}

  {const g=part('The ribs','Beams under the roofs and fins up the faces of the terraces, with struts raked out of the wall to meet them. The weight of four kilometres of rock does not rest on the city; it is led round it.'),B=new Map();
    for(let k=0;k<24;k++){const a=k/24*TAU+0.065;
      // the hall's roof, and the city's: a deep beam out from the hole to the wall, and a truss raked up out of the rock under it
      at(B,M.metal,950,a,-1912,1660,22,9);at(B,M.metal,1060,a,-512,1400,20,8);
      if(clearRA(a,0.2)){truss(B,polar(wallR(a,-2110)+8,a,-2110),polar(1470,a,-1924),22,M.rust,3);at(B,M.dark,wallR(a,-2120)-2,a,-2120,16,50,34);
        truss(B,polar(wallR(a,-40)+8,a,-40),polar(1400,a,212),22,M.rust,3);at(B,M.dark,wallR(a,-50)-2,a,-50,16,50,34);}
      for(const r of [1000,1400])if(k%2)at(B,M.metal,r,a,-1930,10,14,TAU*r/24*1.02);}
    for(const r of [700,1100,1480]){put(B,new THREE.TorusGeometry(r,5,5,96).rotateX(Math.PI/2),M.metal,0,-520,0);put(B,new THREE.TorusGeometry(r+40,6,5,96).rotateX(Math.PI/2),M.metal,0,-1924,0);}
    // the fins on the terraces' faces, in line from the floor of the well to the top
    for(let i=0;i<TIERS;i++){const r=tierR(i),y=tierY(i),n=i<2?12:24;for(let k=0;k<n;k++){const a=k/n*TAU+0.13;if(SITES.near(a,SITES.water)<20/r||SITES.inclines.some(q=>SITES.near(a,q)<24/r))continue;
      if(i&&[0,1,2,3,4].some(q=>SITES.near(a,q/5*TAU+(i-1)*0.47+0.2)<120/r))continue;
      at(B,M.stone,r-4,a,y-70,12,140,9,{uv:[0.2,1]});at(B,M.stone,r-12,a,y-100,12,80,8,{uv:[0.2,0.6],rz:-0.12});at(B,M.stone,r-7,a,y-6,18,10,15,{uv:[0.2,0.1]});}}
    // the collars on the spine where the bridges meet it
    for(const i of [1,3,5,7])for(const d of [-22,8])put(B,CYL,M.rust,0,tierY(i)+d,0,{sx:72,sy:7,sz:72});
    flush(B,g);}

  {const g=part('The shaft steel','The long rise is four kilometres of open hole, and left alone it would close. A ring of steel every hundred and thirty metres, ribs between them, a mast up the middle, and eight braces at each station carry the push of one wall across to the other.'),B=new Map(),NA=48;
    for(let y=400;y<S-80;y+=130){for(let k=0;k<NA*2;k++){const a0=k/NA/2*TAU,a1=(k+1)/NA/2*TAU;pipe(B,M.rust,polar(wallR(a0,y)-7,a0,y),polar(wallR(a1,y)-7,a1,y),8,CYL8);}}
    for(let k=0;k<NA/2;k++){const a=k/NA*2*TAU+0.065;if(!clearRA(a,0.13))continue;for(let y=400;y<S-200;y+=65)pipe(B,M.rust,polar(wallR(a,y)-4,a,y),polar(wallR(a,y+65)-4,a,y+65),6,CYL8);}
    // the mast: four legs, laced
    const leg=k=>[k&1?34:-34,k&2?34:-34];for(let k=0;k<4;k++){const [x,z]=leg(k);pipe(B,M.metal,V(x,330,z),V(x,S-60,z),9,CYL8);}
    for(let y=330;y<S-100;y+=68)for(const [a,b] of [[0,1],[1,3],[3,2],[2,0]]){const p=leg(a),q=leg(b);pipe(B,M.metal,V(p[0],y,p[1]),V(q[0],y+68,q[1]),2,CYL8);pipe(B,M.metal,V(p[0],y,p[1]),V(q[0],y,q[1]),2,CYL8);}
    for(const y of [610,1120,1620,2200,2760,3300])for(let k=0;k<8;k++){const a=RA+0.52+k*TAU/8,w=wallR(a,y);if(!clearRA(a,0.3))continue;truss(B,polar(44,a,y+30),polar(w+6,a,y+30),52,M.rust,7);pipe(B,M.rust,polar(44,a,y-230),polar(w*0.4,a,y-22),7,CYL8);pipe(B,M.rust,polar(wallR(a,y-250)+5,a,y-250),polar(w*0.7,a,y-22),7,CYL8);
        at(B,M.dark,w-3,a,y+15,14,60,50);at(B,M.lamp,w*0.5,a,y-4,5,3,3);}
    // the lid: what the shaft head stands on
    for(let k=0;k<24;k++){const a=k/24*TAU+0.065;at(B,M.metal,1050,a,S-84,1500,28,12);if(clearRA(a,0.2))truss(B,polar(wallR(a,S-420)+6,a,S-420),polar(1150,a,S-100),30,M.rust,4);pipe(B,M.metal,polar(48,a,S-340),polar(620,a,S-96),5,CYL8);}
    flush(B,g);}

  {const g=part('Bolts and drill lines','Every plate is the head of a bolt six metres long, put in while the rock was still moving. The close upright grooves are half of a drill hole each: the line the old crews drilled, and then split the rock along.'),B=new Map(),plates=[],holes=[],patches=[];
    for(let k=0;k<5200;k++){const a=R()*TAU,lev=R(),y=lev<0.22?HALL+20+R()*560:lev<0.36?-390+R()*600:lev<0.42?-690+R()*180:350+R()*3150;const q=Math.round(a*RC/13)*13/RC,yy=Math.round(y/13)*13;plates.push([Math.cos(q)*(wallR(q,yy)-1.2),yy,Math.sin(q)*(wallR(q,yy)-1.2),-q,1.2,2.4,2.4]);}
    for(let k=0;k<150;k++){const a0=R()*TAU,y=k<40?HALL+60+R()*460:k<70?-330+R()*460:380+R()*3000,n=8+Math.floor(R()*20),h=26+R()*46;for(let q=0;q<n;q++){const a=a0+q*4.2/RC;holes.push([Math.cos(a)*(wallR(a,y)-0.4),y,Math.sin(a)*(wallR(a,y)-0.4),-a,1.5,h,1.3]);}}
    many(g,BOX,M.steel,plates);many(g,BOX,M.dark,holes);
    // adits: the mouths of old side workings, square-set in timber, each with its spoil under it
    const ad=[];for(let k=0;k<34;k++){const y=k<7?HALL+16:k<12?-395:450+R()*2950,a=R()*TAU;if(!clearRA(a,0.3)||(y<-300&&y>-500&&[0,1,2,3,4,5].some(q=>SITES.near(a,berthA(q))<0.12))||(y<-2000&&(a>3.7&&a<5.95)))continue;ad.push([a,y,11+R()*9]);}
    for(const [a,y,w] of ad){const r=Math.min(wallR(a,y),wallR(a+w/RC,y),wallR(a-w/RC,y))-3;at(B,M.black,r+4,a,y,8,w*2,w*1.8);for(const s of [-1,1])at(B,M.woodm,r,a+s*w*0.95/r,y,6,w*2.1,3.4);at(B,M.woodm,r,a,y+w+1,7,3.8,w*2.3);at(B,M.amber,r-4,a,y+w-3,1.6,2,1.6);
      at(B,M.stone,r-12,a,y-w-2,34,4,w*2.6,{uv:[0.2,0.3]});if(y<0)put(B,CONE,M.stone,Math.cos(a+0.05)*(r-30),y-w+9,Math.sin(a+0.05)*(r-30),{sx:34,sy:24,sz:30,uv:[1,0.4]});}
    flush(B,g);}

  // ======== where it is still being dug ========
  {const g=part('The Deep Heading','The hall is being made larger. Three faces are drilled, shot, and mucked out in turn, eight hours each, and the belt that carries the broken rock away has not stopped since it was started. Everything the city is built of came out of a hole like this one.'),B=new Map(),lumps=[],A=5.45;
    for(let k=0;k<3;k++){const a=A+(k-1)*0.16,w=wallR(a,HALL+50),r=w-14;
      at(B,M.black,r+10,a,HALL+42,6,84,118);put(B,new THREE.TorusGeometry(62,5,6,28,Math.PI),M.rust,Math.cos(a)*r,HALL+34,Math.sin(a)*r,{ry:-a+Math.PI/2});
      for(let q=1;q<4;q++)put(B,new THREE.TorusGeometry(62,3,6,28,Math.PI),M.rust,Math.cos(a)*(r-q*17),HALL+34,Math.sin(a)*(r-q*17),{ry:-a+Math.PI/2});for(const s of [-1,1])for(let q=0;q<4;q++)at(B,M.rust,r-q*17,a+s*62/r,HALL+17,6,36,6);
      for(const s of [-1,1])at(B,M.lamp,r-54,a+s*52/r,HALL+62,4,4,4);
      for(let q=0;q<26;q++){const s=3+R()*9;put(B,SPH,M.stone,Math.cos(a)*(r-20-R()*70)-Math.sin(a)*(R()-0.5)*110,HALL+s*0.4,Math.sin(a)*(r-20-R()*70)+Math.cos(a)*(R()-0.5)*110,{ry:R()*6,rx:R()*6,sx:s,sy:s*0.7,sz:s*1.2,uv:[0.2,0.2]});}
      // a drill rig: tracks, a cab, three booms at the face
      const rr=r-95;for(const s of [-1,1])at(B,M.dark,rr,a+s*11/rr,HALL+4,38,8,6);at(B,M.hazard,rr,a,HALL+13,32,11,18);at(B,M.glass,rr-8,a,HALL+23,12,10,12);
      for(const s of [-1,0,1]){pipe(B,M.hazard,polar(rr+16,a+s*5/rr,HALL+16),polar(r-30,a+s*26/r,HALL+34+(s?0:18)),2,CYL8);pipe(B,M.steel,polar(r-42,a+s*26/r,HALL+34+(s?0:18)),polar(r+4,a+s*26/r,HALL+34+(s?0:18)),0.9,CYL8);}
      kit.sparks.push(polar(r-4,a,HALL+52));
      // the branch belt, to the main one
      const p=polar(r-66,a+0.03,HALL+8),q=polar(1345,A,HALL+38);pipe(B,M.dark,p,q,2.4);const d=q.clone().sub(p);for(let j=0;j<=6;j++){const e=p.clone().addScaledVector(d,j/6);put(B,BOX,M.rust,e.x,(HALL+e.y)/2,e.z,{ry:-a,sx:2,sy:e.y-HALL,sz:9});}
      for(let j=0;j<16;j++)lumps.push({p,d,u:j/16,v:0.09});}
    // the crusher, the main belt up to the skip, the heaps
    {const c=polar(1330,A,HALL);put(B,BOX,M.rust,c.x,HALL+24,c.z,{ry:-A,sx:44,sy:48,sz:50});put(B,new THREE.CylinderGeometry(36,17,22,4,1),M.metal,c.x,HALL+58,c.z,{ry:-A+Math.PI/4});
      const p=polar(1306,A,HALL+12),q=polar(1120,A+0.2,HALL+96);pipe(B,M.dark,p,q,3.4);const d=q.clone().sub(p);for(let j=1;j<=8;j++){const e=p.clone().addScaledVector(d,j/8);put(B,BOX,M.rust,e.x,(HALL+e.y)/2,e.z,{ry:-A,sx:3,sy:e.y-HALL,sz:12});}for(let j=0;j<26;j++)lumps.push({p,d,u:j/26,v:0.07});
      put(B,CONE,M.stone,q.x,HALL+36,q.z,{sx:84,sy:74,sz:84,uv:[2,1]});}
    for(const [dr,da,h] of [[1500,-0.31,40],[1450,-0.25,28],[1480,0.3,46]])put(B,CONE,M.stone,Math.cos(A+da)*dr,HALL+h/2-2,Math.sin(A+da)*dr,{sx:h*1.5,sy:h,sz:h*1.4,uv:[2,0.6]});
    flush(B,g);walk(46,1520,HALL+0.9,{w:150,a:A,da:0.45});
    const n=lumps.length,m=many(g,new THREE.DodecahedronGeometry(1,0),M.stone,lumps.map(()=>[0,0,0,R()*6,2.2+R()*2,1.6+R()*1.6,2+R()*2])),E=m.instanceMatrix.array;
    ticks.push(dt=>{for(let i=0;i<n;i++){const q=lumps[i];q.u=(q.u+q.v*dt)%1;E[i*16+12]=q.p.x+q.d.x*q.u;E[i*16+13]=q.p.y+q.d.y*q.u+4;E[i*16+14]=q.p.z+q.d.z*q.u;}m.instanceMatrix.needsUpdate=true;});}

  {const g=part('The Ninth Ledge','The next terrace, above the last one. The wall is being taken back in benches, each the height of a drill; when it is done it will hold eleven thousand people. The families who are to live there do a day in ten on the face.'),B=new Map(),A=SITES.ninth,y0=tierY(7),n=26;
    for(let k=0;k<n;k++){const a=A+(k/(n-1)-0.5)*0.62,e=Math.min(1,Math.min(k,n-1-k)/5);for(let b=0;b<5;b++){const d=(126-b*25)*e*(0.75+0.35*R());if(d<10)continue;const w=wallR(a,y0+b*30);at(B,M.stone,w-d/2+8,a,y0+b*30+15,d+16,30,RC*0.62/(n-1)*1.04,{uv:[0.5,0.25]});
        if(R()<0.5)for(let q=0;q<7;q++)at(B,M.dark,w-d+7.6,a+(q-3)*4.6/w,y0+b*30+15,0.8,28,0.9);
        if(R()<0.16){at(B,M.hazard,w-d+18,a,y0+b*30+33,9,6,7);const p=polar(w-d+18,a,y0+b*30+36);pipe(B,M.steel,p,p.clone().add(V(0,20,0)),0.7,CYL8);}
        if(R()<0.14)kit.sparks.push(polar(w-d+6,a,y0+b*30+33));}}
    // the scaffold on its face, the hoist, the spoil chute down to the ledge
    const pl=[];for(let k=0;k<30;k++){const a=A+(k/29-0.5)*0.5,r=1640;for(const dr of [0,9]){const p=polar(r+dr,a,y0+60);pl.push([p.x,p.y,p.z,0,0.45,120,0.45]);}for(let h=1;h<6;h++)at(B,M.woodm,r+4.5,a,y0+h*20,9,0.7,RC*0.5/29);}
    many(g,POST,M.steel,pl);for(const s of [-1,1]){pipe(B,M.rust,polar(1650,A+s*0.16,y0+118),polar(1590,A+s*0.16,y0+8),4);put(B,CONE,M.stone,Math.cos(A+s*0.16)*1580,y0+9,Math.sin(A+s*0.16)*1580,{sx:26,sy:20,sz:26,uv:[1,0.4]});}
    for(let k=0;k<10;k++)at(B,M.lamp,1638,A+(k/9-0.5)*0.5,y0+122,3,3,3);flush(B,g);walk(40,1625,y0+0.9,{w:16,a:A,da:0.5});for(let h=1;h<6;h++)walk(9,1644,y0+h*20+1.2,{w:6,a:A,da:0.48});}
  return (dt,t)=>{for(const f of ticks)f(dt,t);};
}
