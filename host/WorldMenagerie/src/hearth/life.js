// More of the city: the districts that fill out the ledges, the towers hung from the roof, and the traffic.
import {mkRng} from '../core/rng.js';
export function life(kit){
  const {THREE,root,put,flush,pipe,part,polar,V,M,X,basic,ph,softT,BOX,CYL,CYL8,HEX,SPH,DOME,CONE,TIERS,tierY,tierR,RC,S,RA,wallR,rock,berthA,SITES,many,at,walk,LAMP,POST}=kit;
  const R=mkRng(9029),TAU=Math.PI*2,F=-420,HALL=-2500,ticks=[],still=o=>o.traverse(q=>{q.userData.noWire=true;});
  const D=SITES.districts;

  {const g=part('The Hangings','When the ledges were full, the city built down from the roof. Thirty towers hang over the well on steel let deep into the rock, with the best rooms at the bottom, where the view is. People who live in them say the ledges are noisy.'),B=new Map(),T=[];
    for(let k=0;k<400&&T.length<30;k++){const a=R()*TAU,r=520+R()*760,w=15+R()*13,h=60+R()*R()*150;if([0,1,2,3,4].some(q=>polar(900,q/5*TAU+0.55,0).distanceTo(polar(r,a,0))<48+w*1.8)||T.some(q=>q.p.distanceTo(polar(r,a,0))<w+q.w+26))continue;T.push({p:polar(r,a,0),a,r,w,h});}
    for(const q of T){let y=-522,w=q.w;const n=2+Math.floor(q.h/55);put(B,HEX,M.stone,q.p.x,y+8,q.p.z,{sx:w*1.7,sy:30,sz:w*1.7,rx:Math.PI,uv:[2,0.3]});
      for(let s=0;s<n;s++){const h=q.h/n;put(B,HEX,M.home,q.p.x,y-h/2,q.p.z,{ry:s*0.3,rx:Math.PI,sx:w,sy:h,sz:w,uv:[Math.max(1,Math.round(w*6/40)),Math.max(1,Math.round(h/4.6))/8]});put(B,HEX,M.rust,q.p.x,y-h,q.p.z,{ry:s*0.3,sx:w*1.06,sy:2.4,sz:w*1.06});y-=h;w*=0.86;}
      put(B,CONE,M.copper,q.p.x,y-w*0.7,q.p.z,{rx:Math.PI,sx:w*0.95,sy:w*1.4,sz:w*0.95});put(B,SPH,M.lamp,q.p.x,y-w*1.5,q.p.z,{sx:2.6,sy:3.4,sz:2.6});q.y=-522-q.h/n;
      for(let j=0;j<4;j++){const b=j/4*TAU+0.4;pipe(B,M.steel,V(q.p.x+Math.cos(b)*q.w*0.9,-522-q.h*0.5,q.p.z+Math.sin(b)*q.w*0.9),V(q.p.x+Math.cos(b)*(q.w+24),-505,q.p.z+Math.sin(b)*(q.w+24)),0.8,CYL8);}}
    // footbridges from each to its nearest
    for(const q of T){const o=T.filter(e=>e!==q).sort((c,d)=>c.p.distanceTo(q.p)-d.p.distanceTo(q.p))[0],L=o.p.distanceTo(q.p);if(L>260)continue;const y=-548,p=V(q.p.x,y,q.p.z),e=V(o.p.x,y,o.p.z),ry=-Math.atan2(e.z-p.z,e.x-p.x);
      put(B,BOX,M.metal,(p.x+e.x)/2,y,(p.z+e.z)/2,{ry,sx:L,sy:1.2,sz:5});for(const s of [-1,1])put(B,BOX,M.steel,(p.x+e.x)/2+Math.sin(ry)*s*2.4,y+3,(p.z+e.z)/2+Math.cos(ry)*s*2.4,{ry,sx:L,sy:0.4,sz:0.4});for(let j=1;j<5;j++)put(B,BOX,M.lamp,p.x+(e.x-p.x)*j/5,y+3.6,p.z+(e.z-p.z)*j/5,{sx:0.9,sy:0.9,sz:0.9});}
    flush(B,g);}

  {const g=part('The Baths','The water comes back up from the hall still hot, and the first place it goes is here. Nine pools under low domes on the first ledge, open at every hour, and the only place in the city where rank is not worn.'),B=new Map(),y=tierY(0),r=tierR(0);
    for(let k=0;k<9;k++){const a=D.baths+(k-4)*0.105,w=11+(k%3)*4;const p=polar(r+62+(k%2)*30,a,y);put(B,CYL,X.white,p.x,y+5,p.z,{sx:w+3,sy:10,sz:w+3});if(k%3){put(B,DOME,M.copper,p.x,y+10,p.z,{sx:w+3,sy:w*0.6,sz:w+3});put(B,CYL8,M.lamp,p.x,y+10+w*0.6,p.z,{sx:2,sy:2,sz:2});}else{put(B,CYL,X.pool,p.x,y+10.3,p.z,{sx:w,sy:0.5,sz:w});kit.puffs.push(V(p.x,y+12,p.z));}}
    flush(B,g);walk(50,r+60,y+0.9,{w:40,a:D.baths,da:0.9});}

  {const g=part('The Gloaming garden','The only trees. Pale things grown from seed-bank stock under violet lamps, and between them the fungus that lights itself. Couples come here. So does everyone who is about to go up.'),B=new Map(),y=tierY(4),r=tierR(4),trunk=[],crown=[],glow=[];
    at(B,X.leaf,r+92,D.garden,y+1,104,2,250);for(let k=0;k<90;k++){const rr=r+46+R()*92,a=D.garden+(R()-0.5)*240/r,h=5+R()*9,p=polar(rr,a,y);trunk.push([p.x,y+h/2,p.z,0,0.5,h,0.5]);crown.push([p.x,y+h+1.5,p.z,R()*6,3+R()*3,3+R()*3.4,3+R()*3]);}
    for(let k=0;k<180;k++){const p=polar(r+42+R()*100,D.garden+(R()-0.5)*248/r,y);glow.push([p.x,y+2.4,p.z,0,0.5+R()*0.9,0.5+R()*0.8,0.5+R()*0.9]);}
    many(g,POST,X.wood,trunk);many(g,new THREE.IcosahedronGeometry(1,0),ph(0x5f8068,{emissive:0x0c1c18}),crown);many(g,LAMP,basic(0x50e0c0),glow);at(B,X.pool,r+95,D.garden,y+2.2,34,0.6,50);for(const s of [-1,1])at(B,M.farm,r+92,D.garden+s*80/r,y+26,4,1,60);flush(B,g);walk(40,r+90,y+2.9,{w:80,a:D.garden,da:0.22});}

  {const g=part('The Round','The theatre: a half bowl of steps cut into the sixth ledge, its stage at the rail, so that the whole dark of the well is the backcloth.'),B=new Map(),y=tierY(5),r=tierR(5),c=polar(r+44,D.theatre,y);
    for(let s=0;s<7;s++){const q=new THREE.CylinderGeometry(26+s*7,26+s*7,3+s*3,36,1,false,-D.theatre,Math.PI);put(B,q,M.stone,c.x,y+(3+s*3)/2,c.z,{uv:[2,0.1]});}
    put(B,CYL,X.wood,c.x,y+21.5,c.z,{sx:22,sy:1.6,sz:22});for(const s of [-1,1])at(B,X.cloth[0],r+36,D.theatre+s*24/r,y+34,2,26,9);at(B,X.cloth[0],r+36,D.theatre,y+46,2.4,4,58);for(let k=-3;k<=3;k++)at(B,M.lamp,r+33,D.theatre+k*7/r,y+24,1.2,1.2,1.2);flush(B,g);}

  {const g=part('Dyers\' Row','Where the market\'s cloth is made. The vats are old turbine casings; the colours are iron, copper, lichen and rust.'),B=new Map(),y=tierY(2),r=tierR(2);
    for(let k=0;k<22;k++){const a=D.dyers+(k/21-0.5)*0.42,rr=r+40+(k%3)*36,p=polar(rr,a,y);put(B,CYL,M.metal,p.x,y+3,p.z,{sx:6,sy:6,sz:6});put(B,CYL,X.cloth[k%6],p.x,y+6.1,p.z,{sx:5.4,sy:0.3,sz:5.4});
      at(B,X.wood,rr+14,a,y+9,0.7,18,0.7);at(B,X.wood,rr+14,a+15/rr,y+9,0.7,18,0.7);at(B,X.cloth[(k*5+1)%6],rr+14,a+7.5/rr,y+10,0.2,13,13);}
    flush(B,g);walk(40,r+60,y+0.9,{w:70,a:D.dyers,da:0.42});}

  {const g=part('The Vats','Brewers, picklers and the makers of lamp oil. It is on the top ledge, under the fans, by order of everyone else.'),B=new Map(),y=tierY(7),r=tierR(7);
    for(let k=0;k<15;k++){const a=D.vats+(k%5-2)*0.034,rr=r+64+Math.floor(k/5)*46,p=polar(rr,a,y),h=26+(k*7%4)*7;put(B,CYL,M.copper,p.x,y+h/2+5,p.z,{sx:14,sy:h,sz:14});put(B,CONE,M.copper,p.x,y+h+11,p.z,{sx:14,sy:13,sz:14});put(B,CYL8,M.copper,p.x,y+h+24,p.z,{sx:2,sy:20,sz:2});put(B,CYL8,M.dark,p.x,y+2.5,p.z,{sx:11,sy:5,sz:11});
      if(k%5<4)pipe(B,M.steel,V(p.x,y+h,p.z),polar(rr,a+0.034,y+h),1.2,CYL8);if(k%4===0)kit.puffs.push(V(p.x,y+h+34,p.z));}
    flush(B,g);walk(26,r+80,y+0.9,{w:90,a:D.vats,da:0.18});}

  {const g=part('The Wall of Names','Everyone who went up and did not come down. The lamps are refilled by whoever is passing.'),B=new Map(),y=tierY(6),r=tierR(6),c=[];
    for(let k=0;k<13;k++){const a=D.names+(k-6)*13/r;at(B,M.stone,r+128,a,y+21,5,42+(k===6?18:0),11.6,{uv:[0.1,0.4]});}at(B,M.stone,r+92,D.names,y+1,74,2,160,{uv:[0.6,1]});
    for(let k=0;k<420;k++){const p=polar(r+124-R()*R()*30,D.names+(R()-0.5)*150/r,y+2.6);c.push([p.x,p.y,p.z,0,0.35,0.9,0.35]);}many(g,LAMP,M.amber,c);flush(B,g);walk(24,r+90,y+2.9,{w:50,a:D.names,da:0.1});}

  {const g=part('The ball court','Third ledge, beside the school. The game has nine rules and one of them is secret.'),B=new Map(),y=tierY(2),r=tierR(2),a=D.court;
    at(B,X.cloth[4],r+84,a,y+0.6,46,1.2,96);for(const s of [-1,1]){at(B,M.stone,r+84+s*32,a,y+6,14,12,100,{uv:[0.1,0.6]});at(B,M.hazard,r+84,a+s*46/r,y+8,12,0.7,0.7);at(B,M.hazard,r+84,a+s*46/r,y+5,0.7,8,0.7);at(B,M.cool,r+84+s*38,a,y+24,2,2,30);at(B,M.dark,r+84+s*38,a,y+12,1,24,1);}
    flush(B,g);walk(22,r+84,y+1.9,{w:40,a,da:0.11,v:3});for(const s of [-1,1])walk(34,r+84+s*32,y+13,{w:11,a,da:0.13,v:0.15});}

  // ======== traffic ========
  {const g=part('The Inclines','Three railways straight up the terraces, floor to rim, two cars to each, one going down as the other comes up. Most of what the city eats, wears and burns rides on them once.'),B=new Map(),cars=[];
    const p0=V(tierR(0)-12,tierY(0)-5,0),p1=V(tierR(7)+6,tierY(7)+12,0),L=p0.distanceTo(p1),sl=Math.atan2(p1.y-p0.y,p1.x-p0.x);
    for(const a of SITES.inclines){const e=(u,z)=>{const r=p0.x+(p1.x-p0.x)*u;return V(Math.cos(a)*r-Math.sin(a)*z,p0.y+(p1.y-p0.y)*u,Math.sin(a)*r+Math.cos(a)*z);};
      for(const z of [-10,-4,4,10])pipe(B,M.steel,e(0,z),e(1,z),0.6,CYL8);for(const z of [-11,0,11])pipe(B,M.rust,e(0,z).add(V(0,-5,0)),e(1,z).add(V(0,-5,0)),1.5,CYL8);
      for(let k=0;k<=130;k++){const p=e(k/130,0).add(V(0,-1.4,0));put(B,BOX,M.woodm,p.x,p.y,p.z,{ry:-a,rz:sl,sx:2,sy:1,sz:24});}
      for(let i=0;i<7;i++)for(const f of [0.25,0.5,0.75]){const r=tierR(i)+150*f,y=tierY(i),top=p0.y+(p1.y-p0.y)*(r-p0.x)/(p1.x-p0.x)-6;for(const z of [-11,11]){const q=V(Math.cos(a)*r-Math.sin(a)*z,0,Math.sin(a)*r+Math.cos(a)*z);pipe(B,M.rust,V(q.x,y,q.z),V(q.x,top,q.z),1.6,CYL8);}at(B,M.rust,r,a,top,3,3,26);}
      at(B,M.metal,tierR(7)+34,a,tierY(7)+18,36,36,44);at(B,M.lamp,tierR(7)+15.6,a,tierY(7)+22,0.8,12,36);put(B,CYL,M.rust,Math.cos(a)*(tierR(7)+34),tierY(7)+42,Math.sin(a)*(tierR(7)+34),{ry:-a,rx:Math.PI/2,sx:12,sy:5,sz:12});
      for(const s of [-1,1]){const c=new THREE.Group(),B2=new Map();put(B2,BOX,M.hazard,0,5,0,{sx:16,sy:7,sz:9});put(B2,BOX,M.lamp,0,7.2,0,{sx:15,sy:2.4,sz:9.3});put(B2,BOX,M.rust,0,9.6,0,{sx:17,sy:1.4,sz:10});put(B2,BOX,M.dark,0,1,0,{rz:sl,sx:20,sy:1.6,sz:8});flush(B2,c);c.rotation.y=-a;still(c);g.add(c);cars.push({c,e,z:s*7,s,ph:a});}}
    ticks.push((dt,t)=>{for(const q of cars){const w=((t/46+q.ph)%2+2)%2,u=w<1?w:2-w,f=u*u*(3-2*u);q.c.position.copy(q.e(0.02+0.95*(q.s>0?f:1-f),q.z));}});flush(B,g);}

  {const g=part('The ledge roads','Two lanes on every terrace, inside the walk: barrows, oil carts, post, the night soil, and a great many children on things with wheels. Keep to the rock side going up the numbers.'),rows=[],cars=[],lo=[];
    for(let i=0;i<TIERS;i++)if(i!==4){const y=tierY(i),r=tierR(i);const road=new THREE.Mesh(new THREE.RingGeometry(r+17,r+25.5,160,1).rotateX(-Math.PI/2),M.road);road.position.y=y+0.25;g.add(road);
      const n=Math.round(TAU*r/62);for(let k=0;k<n;k++){const s=k%2?1:-1,big=R()<0.25;cars.push({r:r+21.2+s*2.2,y,a:(k+R()*0.6)/n*TAU,w:s*(5+R()*5)/r,big,s});}}
    for(const r of [1380,560]){const n=r>1000?34:14;for(let k=0;k<n;k++){const s=k%2?1:-1;cars.push({r:r+s*4,y:F,a:k/n*TAU,w:s*(8+R()*6)/r,big:true,s});}}
    for(let k=0;k<26;k++){const s=k%2?1:-1;cars.push({r:1218+s*8,y:HALL,a:k/26*TAU,w:s*(7+R()*5)/1218,big:true,s});}
    const n=cars.length,body=many(g,BOX,M.paint,cars.map(q=>[0,q.y+(q.big?2.1:1.3),0,0,q.big?2.8:1.7,q.big?3:1.6,q.big?8:3.6])),lamp=many(g,BOX,M.lamp,cars.map(q=>[0,q.y+1.2,0,0,1.9,0.5,0.4])),tail=many(g,BOX,M.red,cars.map(q=>[0,q.y+1.2,0,0,1.8,0.4,0.3])),c=new THREE.Color();
    for(let i=0;i<n;i++)body.setColorAt(i,c.set([0x9a4a30,0x4a6a70,0xb08a3a,0x7a7468,0x5a6a48,0xa8a090][Math.floor(R()*6)]));
    const set=(m,i,x,z,a,sx,sz)=>{const E=m.instanceMatrix.array,k=i*16,ca=Math.cos(a),sa=Math.sin(a);E[k]=ca*sx;E[k+2]=sa*sx;E[k+8]=-sa*sz;E[k+10]=ca*sz;E[k+12]=x;E[k+14]=z;};
    ticks.push(dt=>{for(let i=0;i<n;i++){const q=cars[i];q.a+=q.w*dt;const L=q.big?4.1:1.9,d=q.s*L/q.r;set(body,i,Math.cos(q.a)*q.r,Math.sin(q.a)*q.r,q.a,q.big?2.8:1.7,q.big?8:3.6);set(lamp,i,Math.cos(q.a+d)*q.r,Math.sin(q.a+d)*q.r,q.a,1.9,0.4);set(tail,i,Math.cos(q.a-d)*q.r,Math.sin(q.a-d)*q.r,q.a,1.8,0.3);}
      for(const m of [body,lamp,tail])m.instanceMatrix.needsUpdate=true;});}

  {const g=part('The float lamps','Paper and warm air: each carries a lamplighter\'s boy, a can of oil and a long line. The well\'s own draught takes them up, and they pull themselves down again.'),fl=[];
    for(let k=0;k<14;k++){const c=new THREE.Group(),B2=new Map();put(B2,SPH,k%3?M.lampGlass:X.cloth[k%6],0,13,0,{sx:8,sy:9.5,sz:8});put(B2,CONE,M.rust,0,3.4,0,{rx:Math.PI,sx:5,sy:5,sz:5});put(B2,BOX,X.wood,0,-3,0,{sx:3,sy:2,sz:3});for(const s of [-1,1])for(const z of [-1,1])put(B2,BOX,M.dark,s*1.3,0.5,z*1.3,{sx:0.15,sy:6,sz:0.15});put(B2,SPH,M.amber,0,1.6,0,{sx:0.9,sy:1.2,sz:0.9});flush(B2,c);still(c);g.add(c);fl.push({c,r:130+R()*330,a:R()*TAU,y:-1300+R()*620,p:R()*9,w:(R()<0.5?-1:1)*(0.008+R()*0.012)});}
    ticks.push((dt,t)=>{for(const q of fl){q.a+=q.w*dt;q.c.position.set(Math.cos(q.a)*(q.r+20*Math.sin(t*0.05+q.p)),q.y+60*Math.sin(t*0.03+q.p),Math.sin(q.a)*(q.r+20*Math.sin(t*0.05+q.p)));}});}

  {const n=260,p=new Float32Array(n*3),q=Array.from({length:n},(_,i)=>({f:i%4,a:R()*TAU,r:R()*46,h:(R()-0.5)*34,w:1.6+R()*1.4})),geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(p,3));
    const m=new THREE.Points(geo,new THREE.PointsMaterial({color:0x0c0a09,size:3.4}));m.frustumCulled=false;m.userData.noWire=true;root.add(m);   // the bats
    ticks.push((dt,t)=>{for(let i=0;i<n;i++){const b=q[i],u=t*0.07*(b.f%2?1:-1)+b.f*1.7,R0=430+90*Math.sin(t*0.05+b.f*2),y=-1020+b.f*110+50*Math.sin(t*0.11+b.f);b.a+=b.w*dt;p[i*3]=Math.cos(u)*R0+Math.cos(b.a)*b.r;p[i*3+1]=y+b.h+5*Math.sin(b.a*2.3);p[i*3+2]=Math.sin(u)*R0+Math.sin(b.a)*b.r;}geo.attributes.position.needsUpdate=true;});}

  // steam and smoke wherever a block asked for it
  {const src=kit.puffs,n=src.length*9,p=new Float32Array(n*3),g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(p,3));const m=new THREE.Points(g,new THREE.PointsMaterial({color:0xcfc6ba,size:26,map:softT,transparent:true,opacity:0.2,depthWrite:false}));m.frustumCulled=false;m.userData.noWire=true;root.add(m);
    ticks.push((dt,t)=>{for(let i=0;i<n;i++){const s=src[i%src.length],a=(t*0.1+i*0.137)%1;p[i*3]=s.x+Math.sin(i*1.7+a*4)*(2+a*14);p[i*3+1]=s.y+a*58;p[i*3+2]=s.z+Math.cos(i*2.3+a*3)*(2+a*14);}g.attributes.position.needsUpdate=true;});}
  return (dt,t)=>{for(const f of ticks)f(dt,t);};
}
