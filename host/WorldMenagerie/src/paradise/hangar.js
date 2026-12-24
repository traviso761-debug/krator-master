// Paradise: the hangar under the mountain's west slope, and the airfield in front of it. Six sliding doors, run back
// into their pockets, the hall carved 250 m into the rock (shape.js HALLS 'hangar'), the road tunnel running on from
// its back wall; the aircraft parked in it: the President's jet (a four-engine wide-body in the presidential blue and
// white), a heavy transport, a tanker and a flight of fighters, one of them in its maintenance dock; the tug, the air
// stairs, the fuel truck and the ground power carts. Outside: the apron in the cutting, its retaining walls, the
// taxiway, the runway graded into the valley (shape.js mountRaw) with its lights, the tower and the windsock.
// Every aircraft is this page's own generic shape, not a model of any real airframe.
import {ZC,XP,PORTAL,mountH,tunnel} from './shape.js';
import {PC} from './works.js';

// the livery shader: wherever a part is coloured pure white, it is painted by height on the fuselage: belly, the
// light blue band, the dark cheat line, the white top
function liveryMat(THREE,reg,y0,r,L){const m=reg(new THREE.MeshLambertMaterial({vertexColors:true}));
  m.onBeforeCompile=s=>{s.vertexShader='varying vec3 vLoc;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvLoc=position;');
    s.fragmentShader='varying vec3 vLoc;\n'+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      if(all(greaterThan(vColor.rgb,vec3(0.99)))){float b=(vLoc.y-${y0.toFixed(2)})/${r.toFixed(2)};
        vec3 c=b>0.34?vec3(0.95,0.95,0.94):b>0.24?vec3(0.1,0.2,0.42):b>-0.3?vec3(0.55,0.72,0.86):vec3(0.62,0.66,0.72);
        if(abs(b-0.18)<0.05&&abs(vLoc.x)<${(L*0.33).toFixed(1)})c=vec3(0.08,0.1,0.12);   // the windows
        diffuseColor.rgb=c;}`);};
  m.customProgramCacheKey=()=>'paradise-livery-'+y0.toFixed(1)+r.toFixed(1);return m;}

// one aircraft, nose toward -x, its gear on y = 0: L length of the body, r its radius, span, chord at the root,
// sweep (radians), engines at these half-spans (under the wing, or on it if high), fin height, T-tail or not
export function aircraft(P,o){const {THREE,G,kit,reg}=P,KJ=kit(),a=(geo,col,x,y,z,q)=>KJ.add('j',geo,col,x,y,z,q);
  const {L,r,span,chord,sweep,eng=[],engR=1.2,fin,gh=1.6,high=false,ttail=false,hump=false,body=0xffffff,wing=0xa8acb0,fighter=false}=o,y0=gh+r,c=Math.cos(sweep),t=Math.tan(sweep);
  a(G.cyl,body,0,y0,0,{sx:r,sy:L*0.7,sz:r,rz:Math.PI/2});a(G.sph,body,-0.35*L,y0,0,{sx:0.15*L,sy:r,sz:r});
  a(G.cone,body,0.35*L+0.09*L,y0+0.3*r,0,{sx:r*0.95,sy:0.18*L,sz:r*0.95,rz:-Math.PI/2});
  if(hump)a(G.sph,body,-0.25*L,y0+0.62*r,0,{sx:0.17*L,sy:0.6*r,sz:0.78*r});
  a(G.box,0x1a1e24,-0.42*L,y0+0.42*r,0,{sx:0.04*L,sy:0.22*r,sz:1.1*r});                                        // the cockpit's glass
  const wx=o.wingX==null?-0.02*L:o.wingX*L,wy=high?y0+0.85*r:y0-0.55*r;
  for(const s of [-1,1]){const z0=r*0.9,z1=span*0.17,z2=span/2;
    for(const [za,zb,ca,cb] of [[z0,z1,chord,chord*0.62],[z1,z2,chord*0.62,chord*0.22]]){const zm=(za+zb)/2,len=(zb-za)/c;
      a(G.box,wing,wx+t*(zm-z0)+(ca-cb)*0.25,wy+(high?0:(zm-z0)*0.04),s*zm,{sx:(ca+cb)/2,sy:fighter?0.25:0.45,sz:len,ry:s*sweep});}
    for(const e of eng){const ex=wx+t*(e-z0)-(high?2.2:2.8),ey=high?wy-engR-0.3:wy-engR-0.35;a(G.cyl,0xd8dadc,ex,ey,s*e,{sx:engR,sy:engR*3.4,sz:engR,rz:Math.PI/2});
      a(G.disc,0x2a2c2e,ex-engR*1.71,ey,s*e,{sx:engR*0.85,sy:0.1,sz:engR*0.85,rz:Math.PI/2});a(G.box,wing,ex+engR,(ey+wy)/2,s*e,{sx:engR*2,sy:Math.abs(wy-ey),sz:0.3});}
    // the tailplane
    const sy=ttail?y0+r+fin*0.95:y0+0.25*r,ss=(o.stab||span*0.32)/2;a(G.box,wing,0.43*L+t*ss*0.4,sy,s*ss/2,{sx:0.11*L,sy:0.25,sz:ss/Math.cos(sweep*1.1),ry:s*sweep*1.1});
    if(fighter){a(G.box,body,0.4*L,y0+r+fin*0.45,s*r*0.8,{sx:0.16*L,sy:fin,sz:0.12,rz:-0.55,rx:s*0.35});a(G.box,0x3a3e44,-0.05*L,y0-0.3*r,s*r*1.15,{sx:0.3*L,sy:r*1.1,sz:r*0.7});
      a(G.cyl,0x3a3c3e,0.5*L,y0,s*r*0.5,{sx:r*0.42,sy:0.08*L,sz:r*0.42,rz:Math.PI/2});}
    // the main gear
    a(G.box,0x3a3c3e,wx+chord*0.4,gh/2+0.2,s*(fighter?r*1.2:r*1.4),{sx:0.25,sy:gh,sz:0.25});a(G.cyl,0x1a1a1a,wx+chord*0.4,0.6,s*(fighter?r*1.2:r*1.4),{sx:0.6,sy:fighter?0.3:1.6,sz:0.6,rx:Math.PI/2});}
  if(!fighter)a(G.box,body,0.4*L,y0+r+fin/2,0,{sx:0.13*L,sy:fin,sz:0.4,rz:-0.55});
  else a(G.sph,0x2a3a48,-0.3*L,y0+0.85*r,0,{sx:0.1*L,sy:0.45*r,sz:0.45*r});
  a(G.box,0x3a3c3e,-0.38*L,gh/2,0,{sx:0.2,sy:gh,sz:0.2});a(G.cyl,0x1a1a1a,-0.38*L,0.4,0,{sx:0.45,sy:0.4,sz:0.45,rx:Math.PI/2});
  const m=new THREE.Mesh(KJ.build().j,o.livery?liveryMat(THREE,reg,y0,r,L):reg(new THREE.MeshLambertMaterial({vertexColors:true})));return m;}

export function hangar(P,W){
  const {THREE,K,G,box,cyl,hcyl,pipe,glow,reg,root,card,pick,out}=P,F=PORTAL.face,zc=PORTAL.zc,y=200,C=0xa8a49c,C2=0x96928a,STEEL=0x5a5e62;
  const z0=ZC-70,z1=ZC+20,hx0=F+2,hx1=XP+260;                                             // the hall (shape.js HALLS)
  // ---- the doors: six leaves 15.5 by 36 m, three run back into each pocket; the header and its track; the lintel ----
  // the leaves run on three tracks; open, three are stacked in each pocket; closed, they cover the mouth. They open
  // at six and close at nine (st.hour), a minute or so to travel (hangarTick)
  const LV=[],lg=new THREE.BoxGeometry(1.2,36,15.5);lg.translate(0,18,0);const lm=reg(new THREE.MeshLambertMaterial({color:0x6a7078})),rb=reg(new THREE.MeshLambertMaterial({color:0x5a6068})),st=reg(new THREE.MeshLambertMaterial({color:0xd8b020}));
  for(let i=0;i<6;i++){const s=i<3?-1:1,k=i<3?2-i:i-3,tr=(i%3),open=(s<0?z0:z1)+s*(7.75-2.5+k*2.2),shut=z0+7.75+i*15.08,o=new THREE.Group(),m=new THREE.Mesh(lg,lm);o.add(m);
    for(let r=1;r<9;r++){const b=new THREE.Mesh(new THREE.BoxGeometry(0.1,0.35,15.3),rb);b.position.set(-0.65,r*4,0);o.add(b);}const sb=new THREE.Mesh(new THREE.BoxGeometry(0.05,0.6,15.3),st);sb.position.set(-0.66,1.3,0);o.add(sb);
    o.position.set(F-1.2-tr*1.5,y,open);m.userData.info=card('hangar');pick.push(m);root.add(o);LV.push({o,open,shut});}
  let df=1;const DB=new THREE.Points(new THREE.BufferGeometry().setAttribute('position',new THREE.Float32BufferAttribute([F-3,y+38,z0+4,F-3,y+38,z1-4],3)),reg(new THREE.PointsMaterial({map:P.soft,size:5,color:0xffa020,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending})));DB.frustumCulled=false;root.add(DB);
  out.hangarTick=(t,dt,st)=>{DB.visible=df>0.01&&df<0.99&&Math.sin(t*6)>0;const want=st&&st.hour!=null?(st.hour>6&&st.hour<21?1:0):1;df+=Math.sign(want-df)*Math.min(Math.abs(want-df),dt*0.02*(st&&st.speed?st.speed:1));
    for(const l of LV)l.o.position.z=l.shut+(l.open-l.shut)*(0.5-0.5*Math.cos(df*Math.PI));if(out.taxi)out.taxi(t,dt,df);for(const f of out.hangarMovers)f(t,dt,st||{});};
  box(0x4a4e52,F-3,y+36,(z0+z1)/2,6,1.2,z1-z0+36);box(C,F-0.5,y+37.2,(z0+z1)/2,5,9.5,z1-z0+4);box(0x9a968e,F-3.2,y+46.6,(z0+z1)/2,1,0.6,z1-z0+4);
  box(0x7a7a78,F-2,y-0.4,(z0+z1)/2,12,0.45,z1-z0+30);                                          // the threshold slab
  // ---- the hall: its floor, the taxi lines to each stand, the lights, the walks along its walls ----
  box(0x8a8c8a,(hx0+hx1)/2,y-0.18,(z0+z1)/2,hx1-hx0,0.2,z1-z0);
  const stands=[[F+56,ZC-36],[F+130,ZC-38],[F+195,ZC-40]];
  for(const [x,z] of stands){box(0xd8b020,(F-120+x)/2,y+0.02,z,x-20-(F-120),0.03,0.3);box(0xd8b020,x-30,y+0.02,z,0.3,0.03,8);}
  for(let x=hx0+10;x<hx1;x+=16)for(const z of [ZC-58,ZC-36,ZC-14,ZC+8])glow(0xfff4e0,x,y+45.5-Math.abs(z-(z0+z1)/2)*0.15,z,3,0.25,1.2);
  W.walk(hx0+4,z0+1,hx1-2,z0+1,y+22,{w:1.2,rails:[1],hang:y+40});W.walk(hx0+4,z1-1,hx1-2,z1-1,y+22,{w:1.2,rails:[-1],hang:y+40});
  W.stair(hx1-30,z0+2.4,y,y+22,0,{w:1.2});W.ladder(hx0+6,z1-0.4,y,y+22,Math.PI/2);
  // the road through to the tunnel, and the inner blast door in the back wall
  box(0x3a3b3d,(F+hx1)/2,y+0.05,ZC-1,hx1-F,0.06,8);for(let x=F+4;x<hx1;x+=9)box(0xe8e8e0,x,y+0.09,ZC-1,4,0.02,0.2);
  box(0x6a7078,hx1-1.2,y,ZC-1+7,1.6,10,14);box(0xc8a020,hx1-2.05,y+8.6,ZC-1+3,0.1,0.8,6);box(C,hx1-0.6,y+10,ZC-1,1.2,2,22);
  // ---- the aircraft ----
  const NAV=[];
  // the wingtips and the tail, found on the drawn shape: red to port (the nose is -x, so port is +z), green to starboard, white aft
  const tips=(m)=>{m.updateMatrixWorld(true);let lo=null,hi=null,aft=null;const v=new THREE.Vector3();m.traverse(o=>{if(!o.isMesh)return;const a=o.geometry.attributes.position;for(let i=0;i<a.count;i++){v.fromBufferAttribute(a,i).applyMatrix4(o.matrixWorld);
      if(!lo||v.z<lo.z)lo=v.clone();if(!hi||v.z>hi.z)hi=v.clone();if(!aft||v.x>aft.x)aft=v.clone();}});return {lo,hi,aft};};
  const put=(m,x,z,key='aircraft')=>{m.position.set(x,y,z);m.userData.info=P.card(key);pick.push(m);root.add(m);const q=tips(m);NAV.push([q.hi,[1,0.1,0.1]],[q.lo,[0.1,1,0.2]],[q.aft,[1,1,1]]);return m;};
  put(aircraft(P,{L:68,r:3.25,span:64,chord:15,sweep:0.66,eng:[12,21],engR:1.35,fin:12.5,gh:2.6,hump:true,livery:true,wing:0xb8bcc2}),stands[0][0],stands[0][1],'af1');
  put(aircraft(P,{L:50,r:3.4,span:51,chord:10,sweep:0.44,eng:[8,14.5],engR:1.15,fin:9,gh:1.4,high:true,ttail:true,body:0x5a6068,wing:0x565c64,stab:20,wingX:-0.05}),stands[1][0],stands[1][1]);
  put(aircraft(P,{L:47,r:2.7,span:47,chord:10,sweep:0.55,eng:[8],engR:1.45,fin:10,gh:2.2,body:0x8a9098,wing:0x7a8088}),stands[2][0],stands[2][1]);
  for(let i=0;i<4;i++)put(aircraft(P,{L:18,r:0.95,span:13.6,chord:9,sweep:0.75,fin:3.4,gh:1.5,fighter:true,body:0x7a8088,wing:0x6e747c,stab:9}),F+240,ZC-60+i*15);
  put(aircraft(P,{L:18,r:0.95,span:13.6,chord:9,sweep:0.75,fin:3.4,gh:1.5,fighter:true,body:0x7a8088,wing:0x6e747c,stab:9}),F+150,ZC+11);
  // the fighter's dock: decks either side on posts, a stair, the tool chests, the engine stand
  W.deck(F+150,ZC+3.2,16,2.4,y+2.6,{floor:y,rails:'n'});W.deck(F+150,ZC+18.6,16,2.4,y+2.6,{floor:y,rails:'s'});W.stair(F+139,ZC+3.2,y,y+2.6,0,{w:1});
  for(let k=0;k<4;k++)box(k%2?0xc02a20:0x2a4a8a,F+142+k*2.2,y,ZC+0.6,1.4,1.1,0.7);box(STEEL,F+170,y,ZC+11,3,1,2);hcyl(0x5a5c5e,F+170,y+1.8,ZC+11,0.9,4);
  // the jet's stairs truck at its forward door, its tug at the nose, a ground power cart, chocks
  {const [x,z]=stands[0];box(0xe8e8e4,x-22,y,z+11,6,2.4,2.6);W.stair(x-24,z+12.6,y+2.4,y+8.8,-Math.PI/2,{w:1.4});W.deck(x-24,z+5.2,2,1.6,y+8.8,{rails:'ew'});
    box(0xd8b020,x-40,y,z,5,1.6,3);box(0x2a2c2e,x-37,y+0.4,z,3,0.4,0.4);box(0x5a6a3a,x-20,y,z-10,3,1.4,1.8);for(const s of [-1,1])box(0xd8b020,x+0.5,y,z+s*4.6,0.5,0.4,1.2);}
  {const [x,z]=stands[2];box(0xd8d8d0,x-6,y+0.6,z+28,9,2.6,2.6);box(0x2a4a7a,x-11.6,y+0.6,z+28,2.4,2.4,2.4);box(0x2a2c2e,x-7,y,z+28,12,0.7,2);pipe(0x1a1a1a,[x-6,y+0.5,z+26.7],[x-2,y+0.5,z+12],0.12);}
  // ---- outside: the cutting's retaining walls, panel by panel, topped at the ground behind them ----
  // panels 8 m long, each a quad strip whose top follows the ground behind it, with a 5 m coping back into the slope
  {const Pp=[],Cc=[],Ii=[],q=(a,b,c,d,col)=>{const n=Pp.length/3;Pp.push(...a,...b,...c,...d);for(let k=0;k<4;k++)Cc.push(...col);Ii.push(n,n+1,n+2,n+1,n+3,n+2);};
    const rgb=h=>[(h>>16&255)/255,(h>>8&255)/255,(h&255)/255],top=(x,s2)=>Math.max(y+1.5,mountH(x,zc+s2*(PORTAL.half+5))+0.4);
    for(let x=F-2;x>F-6-PORTAL.walls;x-=8)for(const s2 of [-1,1]){const xa=x,xb=x-8,za=zc+s2*PORTAL.half,zb=zc+s2*(PORTAL.half+5),ta=top(xa,s2),tb=top(xb,s2),col=rgb(((x/8)&1)?C:C2);
      if(s2<0){q([xa,y,za],[xb,y,za],[xa,ta,za],[xb,tb,za],col);q([xa,ta,za],[xb,tb,za],[xa,ta,zb],[xb,tb,zb],rgb(0xb0aca4));}
      else{q([xb,y,za],[xa,y,za],[xb,tb,za],[xa,ta,za],col);q([xb,tb,za],[xa,ta,za],[xb,tb,zb],[xa,ta,zb],rgb(0xb0aca4));}
      box(0x7a7874,xa,y,za-s2*0.2,0.7,ta-y,0.5);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(Pp,3));g.setAttribute('color',new THREE.Float32BufferAttribute(Cc,3));g.setIndex(Ii);g.computeVertexNormals();
    const m=new THREE.Mesh(g,reg(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide})));m.userData.info=card('portal');pick.push(m);root.add(m);}
  // the apron, the taxiway, the runway and its markings, its edge lights; the tower and the windsock
  box(0x6a6a66,F-75,y-0.08,zc,150,0.2,PORTAL.half*2);for(let x=F-10;x>F-145;x-=12)box(0xd8b020,x,y+0.04,zc,6,0.03,0.3);
  const strip=(xa,xb,z,w,col,dy)=>{for(let x=xa;x>xb;x-=20){const x2=Math.max(xb,x-20),ya=mountH(x,z),yb=mountH(x2,z);box(col,(x+x2)/2,(ya+yb)/2-0.12+dy,z,x-x2+0.4,0.24,w,{rz:Math.atan2(ya-yb,x-x2)});}};
  const [r0,r1]=PORTAL.run;strip(F-150,r1-10,zc,23,0x5a5c5e,0.05);strip(r1,r0,zc,45,0x3e4042,0.08);
  for(let x=r1-30;x>r0+30;x-=48){const h=mountH(x,zc);box(0xe8e8e0,x,h+0.12,zc,24,0.03,0.9);}
  for(const xe of [r1-8,r0+8])for(let k=-7;k<=7;k++){if(!k)continue;const h=mountH(xe,zc);box(0xe8e8e0,xe+(xe>r0+100?-14:14),h+0.12,zc+k*2.7,30,0.03,1.5);}
  for(const s of [-1,1]){for(let x=r1;x>r0;x-=60){const h=mountH(x,zc+s*24);glow(0xfff0c8,x,h+0.5,zc+s*24,0.5,0.4,0.5);}for(let x=r1;x>r0;x-=8)box(0xe8e8e0,x,mountH(x,zc+s*22)+0.12,zc+s*21.6,8,0.03,0.6);}
  for(let k=0;k<10;k++){const x=r0-30-k*30,h=mountH(x,zc);box(STEEL,x,h,zc,0.3,2+k*0.15,0.3);glow(0xffffff,x,h+2.2+k*0.15,zc,0.6,0.3,6);}
  {const tx=XP-260,tz=zc+95,h=mountH(tx,tz);box(0xc8c4bc,tx,h,tz,6,20,6);box(0x2a3a44,tx,h+20,tz,9,4,9,{},'glass');box(0x6a6a66,tx,h+24,tz,10,0.5,10);glow(0x60ff90,tx,h+21.5,tz-4.6,7,2,0.05);
    box(0xb0aca4,tx+14,h,tz,16,4,10);}
  // the road out: along the runway's north side, then down the valley
  {let px=null,py=null;for(let x=F-150;x>-9000;x-=10){const z=zc+70,h=Math.max(mountH(x,z),150)+(x>XP-440?0.15:0.5);if(px!==null)box(0x3a3b3d,(x+px)/2,(h+py)/2-0.15,z,10.4,0.3,8,{rz:Math.atan2(py-h,10)});px=x;py=h;}}
  // floodlights over the apron and its pools at night; the guard post at the gate
  for(const x of [F-40,F-115])for(const s2 of [-1,1]){const z=zc+s2*(PORTAL.half-2);box(STEEL,x,y,z,0.5,18,0.5);box(0x3a3c3e,x,y+18,z,1.6,0.9,2.4);glow(0xfff8e8,x,y+18,z-s2*1.2,1.4,0.2,0.4);}
  {const gx=F-140,gz=zc+PORTAL.half-6;box(0xc8c4bc,gx,y,gz,6,3.2,5);box(0x2a3a44,gx,y+1.2,gz-2.55,5,1.4,0.1);glow(0xfff0c8,gx,y+1.9,gz-2.6,4.6,1.0,0.05);box(0x6a6a66,gx,y+3.2,gz,7,0.3,6);}
  // the runway's centre line lights
  {const [r0,r1]=PORTAL.run;for(let x=r1-15;x>r0;x-=30)glow(0xf0f0ff,x,mountH(x,zc)+0.25,zc,0.5,0.2,0.5);}
  // a fighter's sortie, every eight minutes: out of the doors, down the taxiway, along the runway, and away
  {const f=aircraft(P,{L:18,r:0.95,span:13.6,chord:9,sweep:0.75,fin:3.4,gh:1.5,fighter:true,body:0x7a8088,wing:0x6e747c,stab:9});f.userData.info=card('aircraft');pick.push(f);root.add(f);
    const q0=tips(f),fl=new THREE.Points(new THREE.BufferGeometry().setAttribute('position',new THREE.Float32BufferAttribute([q0.hi.x,q0.hi.y,q0.hi.z,q0.lo.x,q0.lo.y,q0.lo.z],3)).setAttribute('color',new THREE.Float32BufferAttribute([1,0.1,0.1,0.1,1,0.2],3)),
      reg(new THREE.PointsMaterial({map:P.soft,size:2.4,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending})));fl.frustumCulled=false;f.add(fl);
    const ab=new THREE.Mesh(new THREE.ConeGeometry(0.75,6,10,1,true),reg(new THREE.MeshBasicMaterial({color:0xff9a40,transparent:true,opacity:0.8,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide})));
    ab.rotation.z=Math.PI/2;ab.position.set(q0.aft.x+3,q0.aft.y-0.4,q0.aft.z);ab.userData.noWire=true;f.add(ab);let off=0,lastT=0;out.sortie=u=>{off=u*480-(lastT%480);};
    const [r0,r1]=PORTAL.run,yAt=x=>mountH(x,zc);
    out.taxi=(t,dt,df)=>{lastT=t;const T=480,u=(((t+off)%T)+T)%T/T;ab.visible=u>0.3&&u<0.5;ab.scale.y=0.8+0.3*Math.sin(t*40);let x,yy,z=zc,pitch=0;f.visible=true;
      if(u<0.08){x=F+120-(u/0.08)*140;yy=y;z=ZC+10;f.visible=df>0.6;}                       // out from its stand to the doors
      else if(u<0.3){const k=(u-0.08)/0.22;x=F-20+(r1-(F-20))*k;yy=yAt(x);z=zc+10*(1-k);}   // down the apron and the taxiway
      else if(u<0.38){const k=(u-0.3)/0.08,s=k*k;x=r1+(r0+600-r1)*s;yy=yAt(x);}            // the roll
      else if(u<0.6){const k=(u-0.38)/0.22;x=r0+600-k*4000;yy=yAt(Math.max(x,r0))+k*k*900;pitch=0.18;}   // away
      else{f.visible=false;return;}
      f.position.set(x,yy,z);f.rotation.z=-pitch;const fm=out.followMe;fm.visible=u>0.08&&u<0.3;if(fm.visible){const fx=x-40;fm.position.set(fx,mountH(fx,z),z);fm.rotation.y=Math.PI;}};}
  // the parked aircraft's navigation lights
  {const a=[],c=[];for(const [p,k] of NAV){a.push(p.x,p.y,p.z);c.push(...k);}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(a,3));g.setAttribute('color',new THREE.Float32BufferAttribute(c,3));
    const o=new THREE.Points(g,reg(new THREE.PointsMaterial({size:0.6,vertexColors:true})));o.userData.noWire=true;root.add(o);}
  // the hall's light: its high-bay lamps light the floor and the aircraft whatever the hour (the only lamp in the page that
  // lights other things; the town's are pools)
  // the hall's lamp: a decay above 0, or three.js (r128) ignores the distance and it lights the whole world
  {const L=new THREE.PointLight(0xfff0dc,2.4,240,1.2);L.position.set((hx0+hx1)/2,y+34,(z0+z1)/2);root.add(L);out.hangarLight=L;}
  // ground crew round the President's jet, a baggage train going up and down the hall, the de-icing truck in winter
  {const KC=P.kit();for(let i=0;i<7;i++){const x=F+40+i*6,z=ZC-36+(i%2?14:-14)+((i*7)%5);KC.add('w',G.box,0x2a3a5a,x,y+0.45,z,{sx:0.32,sy:0.9,sz:0.24});KC.add('w',G.box,i%3?0xe8d020:0xe87a18,x,y+1.15,z,{sx:0.44,sy:0.6,sz:0.3});KC.add('w',G.sph4,0xe8c8a8,x,y+1.62,z,{sx:0.13,sy:0.15,sz:0.13});}
    root.add(new THREE.Mesh(KC.build().w,reg(new THREE.MeshLambertMaterial({vertexColors:true}))));
    const tr=new THREE.Group(),m1=reg(new THREE.MeshLambertMaterial({color:0xe8e8e0})),m2=reg(new THREE.MeshLambertMaterial({color:0x3a5a8a}));for(let k=0;k<4;k++){const b=new THREE.Mesh(new THREE.BoxGeometry(2.6,k?1.4:1.6,1.6),k?m1:m2);b.position.set(k*3.1,0.9,0);tr.add(b);}
    tr.position.set(F+30,y,ZC+2);root.add(tr);let dir=1,bx=F+30;out.hangarMovers=[(t,dt)=>{bx+=dir*dt*3;if(bx>hx1-30)dir=-1;if(bx<F+20)dir=1;tr.position.x=bx;tr.rotation.y=dir>0?Math.PI:0;}];
    const di=new THREE.Group();const db=new THREE.Mesh(new THREE.BoxGeometry(8,3,2.6),reg(new THREE.MeshLambertMaterial({color:0xe8b818})));db.position.y=1.8;di.add(db);const bm=new THREE.Mesh(new THREE.BoxGeometry(0.4,0.4,9),reg(new THREE.MeshLambertMaterial({color:0xd8d8d0})));bm.position.set(2,5.5,3);bm.rotation.x=-0.5;di.add(bm);
    di.position.set(F+70,y,ZC-36+20);root.add(di);out.deicer=di;}
  // the runway: threshold lights (green out, red in), the PAPI's four lamps, the approach strobes running in to the threshold;
  // the plow in winter; the follow-me truck that leads the fighter out
  {const [r0,r1]=PORTAL.run,th=r1-8,TH=[],TC=[];for(let k=-9;k<=9;k++){TH.push(th,mountH(th,zc+k*2.5)+0.3,zc+k*2.5);TC.push(0.2,1,0.3);TH.push(r0+8,mountH(r0+8,zc+k*2.5)+0.3,zc+k*2.5);TC.push(1,0.15,0.1);}
    for(let k=0;k<4;k++){const x=r1-300,z=zc-30-k*9;TH.push(x,mountH(x,z)+1,z);TC.push(...(k<2?[1,1,1]:[1,0.15,0.1]));}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(TH,3));g.setAttribute('color',new THREE.Float32BufferAttribute(TC,3));
    const o=new THREE.Points(g,reg(new THREE.PointsMaterial({map:P.soft,size:3.2,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending})));o.userData.noWire=true;o.frustumCulled=false;root.add(o);
    const ST=[];for(let k=1;k<=12;k++){const x=r1+k*30;ST.push(x,Math.max(mountH(x,zc),150)+1.5,zc);}const sg=new THREE.BufferGeometry(),sa=new Float32Array(3);sg.setAttribute('position',new THREE.BufferAttribute(sa,3));
    const so=new THREE.Points(sg,reg(new THREE.PointsMaterial({map:P.soft,size:9,color:0xffffff,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending})));so.frustumCulled=false;so.userData.noWire=true;root.add(so);
    const pl=new THREE.Group(),pb=new THREE.Mesh(new THREE.BoxGeometry(7,3,2.8),reg(new THREE.MeshLambertMaterial({color:0xe87a18})));pb.position.y=1.8;pl.add(pb);const bl=new THREE.Mesh(new THREE.BoxGeometry(0.6,1.2,6),reg(new THREE.MeshLambertMaterial({color:0x5a5c5e})));bl.position.set(-4.5,0.7,0);bl.rotation.y=0.4;pl.add(bl);root.add(pl);
    const fm=new THREE.Group(),fb=new THREE.Mesh(new THREE.BoxGeometry(4.6,1.8,2),reg(new THREE.MeshLambertMaterial({color:0xe8c018})));fb.position.y=1.2;fm.add(fb);const fl=new THREE.Mesh(new THREE.BoxGeometry(0.4,0.3,1.6),reg(new THREE.MeshBasicMaterial({color:0xffa020})));fl.position.y=2.3;fm.add(fl);root.add(fm);
    out.hangarMovers.push((t,dt,st)=>{const k=Math.floor((t*12)%16);if(k<12){sa.set([ST[(11-k)*3],ST[(11-k)*3+1],ST[(11-k)*3+2]]);so.visible=true;}else so.visible=false;
      pl.visible=st.season==='winter';if(pl.visible){const u=(t*0.006)%2,f=u<1?u:2-u;const x=r1+(r0-r1)*f;pl.position.set(x,mountH(x,zc+8)+0.1,zc+8);pl.rotation.y=u<1?0:Math.PI;}
      out.deicer.visible=st.season==='winter';fl.visible=Math.sin(t*8)>0;out.hangarLight.intensity=0.25+2.1*(st.night==null?0:st.night);});
    out.followMe=fm;}
  // the hangar's own lamps' light on its floor
  out.hangarPools=(tex)=>{const m=reg(new THREE.MeshBasicMaterial({map:tex,color:0xfff4e0,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:0.35}));
    for(let x=hx0+18;x<hx1;x+=32)for(const z of [ZC-58,ZC-36,ZC-14,ZC+8]){const o=new THREE.Mesh(new THREE.PlaneGeometry(26,26),m);o.rotation.x=-Math.PI/2;o.position.set(x,y+0.12,z);o.renderOrder=2;o.userData.noWire=true;root.add(o);}return m;};
  out.portalPools=(tex)=>{const m=reg(new THREE.MeshBasicMaterial({map:tex,color:0xfff0d8,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:0}));
    for(const [x,z,r] of [[F-40,zc-30,32],[F-40,zc+30,32],[F-115,zc-30,32],[F-115,zc+30,32]]){const o=new THREE.Mesh(new THREE.PlaneGeometry(2*r,2*r),m);o.rotation.x=-Math.PI/2;o.position.set(x,y+0.4,z);o.renderOrder=2;o.userData.noWire=true;root.add(o);}
    return m;};
  cyl(0x8a8680,F+300,mountH(F+300,ZC-40),ZC-40,1.6,34);                       // the stack the tunnel's and the hangar's air goes out by
}
