// ---------- the desk, the glass, the window and the light ----------
// What holds the cultures: an oiled and varnished hardwood desk (its grain drawn on a canvas, which is also its bump
// map), each dish's glass wall with a rounded lip and a tape label written in wax pencil, the lidded dish's lid fogged
// on the inside, two loose lids lying upside down, soft contact shadows, and the window the light comes in by, with a
// garden outside it. The room's furniture is room.js; the things on the desk are props.js.
// The scale is the islands': 1 mm of desk is 13.3 m. The desk is 1,200 x 750 mm and 40 mm thick, 750 mm off the floor.
import {DESK_Y,FLOOR,DISHES} from './islands.js';
import {mkRng} from '../core/rng.js';
export const MM=13.3;
const TAU=Math.PI*2;

// the wood: long boards of warm brown hardwood, the grain as wandering darker lines, a few knots
function woodCanvas(seed){const c=document.createElement('canvas');c.width=1024;c.height=1024;const g=c.getContext('2d'),R=mkRng(seed);
 const boards=6,bw=1024/boards;
 for(let b=0;b<boards;b++){const tone=R()*.18;
  g.fillStyle=`rgb(${Math.round(92-tone*50)},${Math.round(58-tone*30)},${Math.round(40-tone*22)})`;g.fillRect(0,b*bw,1024,bw);
  for(let k=0;k<80;k++){const y0=b*bw+R()*bw,amp=2+R()*7,f=.002+R()*.006,ph=R()*TAU,dark=R()<.5;
   g.strokeStyle=dark?`rgba(40,18,10,${.08+R()*.2})`:`rgba(150,105,72,${.05+R()*.1})`;g.lineWidth=.6+R()*2.2;g.beginPath();
   for(let x=0;x<=1024;x+=8){const y=y0+Math.sin(x*f+ph)*amp+Math.sin(x*f*3.1+ph*2)*amp*.3;x?g.lineTo(x,y):g.moveTo(x,y);}g.stroke();}
  // the pores: short dark flecks along the grain
  for(let k=0;k<900;k++){const x=R()*1024,y=b*bw+R()*bw;g.fillStyle=`rgba(30,12,6,${.1+R()*.2})`;g.fillRect(x,y,2+R()*6,.8);}
  g.fillStyle='rgba(20,8,4,.55)';g.fillRect(0,b*bw,1024,1.5);}      // the joint between two boards
 for(let k=0;k<5;k++){const x=R()*1024,y=R()*1024,r=8+R()*16;const gr=g.createRadialGradient(x,y,0,x,y,r);gr.addColorStop(0,'rgba(40,16,8,.55)');gr.addColorStop(1,'rgba(40,16,8,0)');
  g.fillStyle=gr;g.beginPath();g.ellipse(x,y,r*2.5,r,0,0,TAU);g.fill();}
 // wear: a paler, duller patch where the arms rest at the front, a few fine scratches
 const w=g.createRadialGradient(512,980,0,512,980,420);w.addColorStop(0,'rgba(190,150,110,.12)');w.addColorStop(1,'rgba(190,150,110,0)');g.fillStyle=w;g.fillRect(0,0,1024,1024);
 for(let k=0;k<40;k++){const x=R()*1024,y=R()*1024,a=R()*TAU,l=10+R()*60;g.strokeStyle=`rgba(210,180,150,${.05+R()*.08})`;g.lineWidth=.5;g.beginPath();g.moveTo(x,y);g.lineTo(x+Math.cos(a)*l,y+Math.sin(a)*l);g.stroke();}
 return c;}

// a radial shadow, dark under the object and fading out past its edge
export function shadowTexture(THREE,inner,dark){const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d'),G=g.createRadialGradient(128,128,128*inner,128,128,128);
 G.addColorStop(0,`rgba(0,0,0,${dark==null?.5:dark})`);G.addColorStop(1,'rgba(0,0,0,0)');g.fillStyle=G;g.beginPath();g.arc(128,128,128,0,TAU);g.fill();return new THREE.CanvasTexture(c);}

// glass: nearly clear face on, thickening to a pale edge at a grazing angle, so a wall reads as a line from above
export function glass(THREE,opacity,edge,extra){const m=new THREE.MeshStandardMaterial(Object.assign({color:0xeef6f4,roughness:.06,metalness:0,transparent:true,opacity,side:THREE.DoubleSide,depthWrite:false,envMapIntensity:1.4},extra||{}));
 m.onBeforeCompile=sh=>{sh.fragmentShader=sh.fragmentShader.replace('#include <tonemapping_fragment>','{float kgF=1.0-abs(dot(normalize(normal),normalize(vViewPosition)));gl_FragColor.a=mix(gl_FragColor.a,'+edge.toFixed(2)+',pow(kgF,2.5));}\n#include <tonemapping_fragment>');};
 m.customProgramCacheKey=()=>'petri-glass-'+edge+'-'+opacity+(extra&&extra.map?'-map':'');return m;}

// the garden outside the window: sky, clouds, a far hill, trees, a hedge and a lawn, in summer
function windowView(THREE,seed){const W=1024,H=700,c=document.createElement('canvas');c.width=W;c.height=H;const g=c.getContext('2d'),R=mkRng(seed+3);
 let G=g.createLinearGradient(0,0,0,H*.62);G.addColorStop(0,'#5f8fc8');G.addColorStop(.7,'#a9c7e2');G.addColorStop(1,'#dfe9ee');g.fillStyle=G;g.fillRect(0,0,W,H);
 for(let k=0;k<14;k++){const x=R()*W,y=40+R()*220,s=30+R()*70;for(let j=0;j<9;j++){const gx=x+(R()-.5)*s*2.4,gy=y+(R()-.5)*s*.5,r=s*(.4+R()*.5);
  const cg=g.createRadialGradient(gx,gy,0,gx,gy,r);cg.addColorStop(0,'rgba(255,255,255,.7)');cg.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=cg;g.fillRect(gx-r,gy-r,r*2,r*2);}}
 g.fillStyle='#7f98a6';g.beginPath();g.moveTo(0,H*.6);for(let x=0;x<=W;x+=16)g.lineTo(x,H*.56-Math.sin(x*.004+1)*30-Math.sin(x*.013)*10);g.lineTo(W,H);g.lineTo(0,H);g.fill();   // the far hill
 for(let k=0;k<60;k++){const x=R()*W,y=H*.6+R()*30,r=18+R()*40;g.fillStyle=`rgb(${50+R()*30|0},${78+R()*30|0},${48+R()*20|0})`;g.beginPath();g.ellipse(x,y,r,r*1.3,0,0,TAU);g.fill();}   // trees
 G=g.createLinearGradient(0,H*.7,0,H);G.addColorStop(0,'#6e9a4c');G.addColorStop(1,'#4f7a36');g.fillStyle=G;g.fillRect(0,H*.7,W,H*.3);                              // the lawn
 for(let x=0;x<W;x+=6){g.fillStyle=`rgb(${38+R()*20|0},${66+R()*25|0},${34+R()*15|0})`;g.fillRect(x,H*.66+R()*8,7,H*.08);}                                          // the hedge
 // a big tree close to the window on the left, its trunk and canopy
 g.fillStyle='#3d3226';g.fillRect(90,H*.25,26,H*.6);for(let k=0;k<50;k++){const x=40+R()*220,y=R()*H*.45,r=24+R()*44;g.fillStyle=`rgba(${38+R()*30|0},${70+R()*35|0},${36+R()*20|0},.92)`;g.beginPath();g.arc(x,y,r,0,TAU);g.fill();}
 return new THREE.CanvasTexture(c);}

// condensation inside a lid: a faint fog and thousands of droplets, bigger towards the middle where it is warmest
function fogTexture(THREE,seed){const S=1024,c=document.createElement('canvas');c.width=c.height=S;const g=c.getContext('2d'),R=mkRng(seed+11);
 g.fillStyle='rgba(235,240,240,.28)';g.beginPath();g.arc(S/2,S/2,S/2,0,TAU);g.fill();
 for(let k=0;k<5200;k++){const a=R()*TAU,r=Math.sqrt(R())*S*.49,x=S/2+Math.cos(a)*r,y=S/2+Math.sin(a)*r,s=(1.2+R()*3.4)*(1.25-r/S);
  g.fillStyle=`rgba(255,255,255,${.25+R()*.3})`;g.beginPath();g.arc(x,y,s,0,TAU);g.fill();
  g.fillStyle='rgba(255,255,255,.8)';g.beginPath();g.arc(x-s*.3,y-s*.3,s*.3,0,TAU);g.fill();}
 return new THREE.CanvasTexture(c);}

export function desk(api){const {THREE,scene,seed,low}=api;
 const out={picks:[],lights:{}},W=1200*MM,DP=750*MM,TH=40*MM,LEG=710*MM,CX=300,CZ=800,GT=8;
 const FLOOR_Y=DESK_Y-TH-LEG;out.floorY=FLOOR_Y;out.box={x0:CX-W/2,x1:CX+W/2,z0:CZ-DP/2,z1:CZ+DP/2};out.CX=CX;out.CZ=CZ;
 const pick=(m,title,text)=>{m.userData.pick={name:title,text};out.picks.push(m);return m;};
 out.pick=pick;
 // the desk: varnished, so it takes the window and the room in its clearcoat
 const wc=woodCanvas(seed),wood=new THREE.CanvasTexture(wc);wood.wrapS=wood.wrapT=THREE.RepeatWrapping;wood.anisotropy=8;wood.repeat.set(W/2800,DP/2800);
 const deskMat=new THREE.MeshPhysicalMaterial({map:wood,bumpMap:wood,bumpScale:.8,roughness:.6,metalness:0,clearcoat:.3,clearcoatRoughness:.4,envMapIntensity:.45});
 const edgeMat=new THREE.MeshPhysicalMaterial({map:wood,roughness:.55,clearcoat:.4,clearcoatRoughness:.3,envMapIntensity:.5});
 const top=new THREE.Mesh(new THREE.BoxGeometry(W,TH,DP),[edgeMat,edgeMat,deskMat,edgeMat,edgeMat,edgeMat]);top.position.set(CX,DESK_Y-TH/2,CZ);top.receiveShadow=true;scene.add(top);
 pick(top,'The desk',['Oiled and varnished hardwood, 1,200 by 750 mm. At the islands\' scale it is sixteen kilometres long and its top is half a kilometre thick.']);
 out.deskMat=deskMat;
 const legMat=new THREE.MeshStandardMaterial({color:0x3a1e12,roughness:.6});
 for(const [sx,sz] of [[-1,-1],[1,-1],[-1,1],[1,1]]){const L=new THREE.Mesh(new THREE.BoxGeometry(50*MM,LEG,50*MM),legMat);L.position.set(CX+sx*(W/2-60*MM),DESK_Y-TH-LEG/2,CZ+sz*(DP/2-60*MM));L.castShadow=true;scene.add(L);}
 // the apron and a drawer under the front edge, with a brass pull
 {const ap=new THREE.Mesh(new THREE.BoxGeometry(W-140*MM,90*MM,DP-140*MM),legMat);ap.position.set(CX,DESK_Y-TH-45*MM,CZ);scene.add(ap);
  const dr=new THREE.Mesh(new THREE.BoxGeometry(480*MM,75*MM,10*MM),edgeMat);dr.position.set(CX,DESK_Y-TH-45*MM,CZ+DP/2-68*MM);scene.add(dr);
  const pull=new THREE.Mesh(new THREE.CylinderGeometry(4*MM,4*MM,90*MM,10),new THREE.MeshStandardMaterial({color:0xb08a3c,metalness:.9,roughness:.3}));
  pull.rotation.z=Math.PI/2;pull.position.set(CX,DESK_Y-TH-45*MM,CZ+DP/2-58*MM);scene.add(pull);}
 // the room: walls, floor, ceiling; the window in the wall behind the desk
 const RX0=CX-26000,RX1=CX+26000,RZ0=CZ-DP/2-2600,RZ1=CZ+34000,RY1=FLOOR_Y+2700*MM;
 out.room={RX0,RX1,RZ0,RZ1,RY1,FLOOR_Y};
 const wall=new THREE.MeshLambertMaterial({color:0x8a8470,side:THREE.BackSide}),floorM=new THREE.MeshLambertMaterial({color:0x3c2c20,side:THREE.BackSide}),ceil=new THREE.MeshLambertMaterial({color:0xb8b2a6,side:THREE.BackSide});
 const room=new THREE.Mesh(new THREE.BoxGeometry(RX1-RX0,RY1-FLOOR_Y,RZ1-RZ0),[wall,wall,ceil,floorM,wall,wall]);room.position.set((RX0+RX1)/2,(FLOOR_Y+RY1)/2,(RZ0+RZ1)/2);room.receiveShadow=true;scene.add(room);
 out.walls={wall,floorM,ceil};
 const WIN_W=1500*MM,WIN_H=1100*MM,WIN_Y=DESK_Y+200*MM+WIN_H/2;out.win={W:WIN_W,H:WIN_H,Y:WIN_Y,Z:RZ0};
 const view=windowView(THREE,seed),paneMat=new THREE.MeshBasicMaterial({map:view,fog:false});out.pane=paneMat;
 const pane=new THREE.Mesh(new THREE.PlaneGeometry(WIN_W,WIN_H),paneMat);pane.position.set(CX,WIN_Y,RZ0+20);scene.add(pane);
 pick(pane,'The window',['A garden in summer. The light comes in here, over the desk: the sun on the water in the dishes is this window.']);
 const frameM=new THREE.MeshStandardMaterial({color:0xece6da,roughness:.5});
 for(const [w,h,x,y,d] of [[WIN_W+700,350,0,WIN_H/2,240],[WIN_W+700,350,0,-WIN_H/2,240],[350,WIN_H,-WIN_W/2,0,240],[350,WIN_H,WIN_W/2,0,240],[200,WIN_H,0,0,160],[WIN_W,200,0,WIN_H*.12,160]]){
  const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),frameM);b.position.set(CX+x,WIN_Y+y,RZ0+d/2);scene.add(b);}
 {const sill=new THREE.Mesh(new THREE.BoxGeometry(WIN_W+1400,250,2400),frameM);sill.position.set(CX,WIN_Y-WIN_H/2-200,RZ0+1200);sill.receiveShadow=true;scene.add(sill);out.sillY=WIN_Y-WIN_H/2-75;}
 // the curtains: linen, gathered in folds either side, on a pole
 {const cm=new THREE.MeshStandardMaterial({color:0xd9ccb0,roughness:.95,side:THREE.DoubleSide});const H=WIN_H+2600,Wc=5200;
  for(const sx of [-1,1]){const g=new THREE.PlaneGeometry(Wc,H,48,8),p=g.attributes.position;
   for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),u=(x/Wc+.5);p.setZ(i,Math.sin(u*TAU*5)*420*(.6+.4*(y/H+.5))+(1-u)*200);}
   g.computeVertexNormals();const cu=new THREE.Mesh(g,cm);cu.position.set(CX+sx*(WIN_W/2+Wc/2-300),WIN_Y+600,RZ0+900);if(sx<0)cu.scale.x=-1;cu.castShadow=true;scene.add(cu);
   pick(cu,'The curtains',['Linen, drawn right back so the dishes get all the light there is.']);}
  const pole=new THREE.Mesh(new THREE.CylinderGeometry(90,90,WIN_W+12500,12),new THREE.MeshStandardMaterial({color:0x2a2018,roughness:.5,metalness:.3}));
  pole.rotation.z=Math.PI/2;pole.position.set(CX,WIN_Y+H/2+700,RZ0+900);scene.add(pole);}
 // the radiator under the window
 {const rm=new THREE.MeshStandardMaterial({color:0xe8e4dc,roughness:.45}),G=new THREE.Group();
  for(let k=0;k<24;k++){const f=new THREE.Mesh(new THREE.BoxGeometry(380,7000,1000),rm);f.position.set(-k*700+8000,0,0);G.add(f);}
  const p1=new THREE.Mesh(new THREE.CylinderGeometry(260,260,17000,10),rm);p1.rotation.z=Math.PI/2;p1.position.set(0,3400,0);G.add(p1);const p2=p1.clone();p2.position.y=-3400;G.add(p2);
  G.position.set(CX,FLOOR_Y+1200+3500,RZ0+1100);scene.add(G);}

 // the lights: the window's daylight (key, casting the scene's shadows), the room's bounce, and the desk lamp for the evening
 const SUN_OFF=new THREE.Vector3(-3000,9000,-6000).normalize();
 const sun=new THREE.DirectionalLight(0xfff0d8,1.3);sun.position.copy(SUN_OFF).multiplyScalar(30000).add(new THREE.Vector3(CX,DESK_Y,CZ-600));sun.target.position.set(CX,DESK_Y,CZ-600);scene.add(sun,sun.target);
 if(!low){sun.castShadow=true;sun.shadow.mapSize.set(4096,4096);const sc=sun.shadow.camera;sc.left=-9400;sc.right=9400;sc.top=8400;sc.bottom=-8400;sc.near=5000;sc.far=60000;
  sun.shadow.bias=-.00025;sun.shadow.normalBias=2.5;sun.shadow.radius=2;}
 const hemi=new THREE.HemisphereLight(0xd8e0e4,0x4a3a2c,.7);scene.add(hemi);
 const lamp=new THREE.PointLight(0xffc98a,0,30000,1.4);scene.add(lamp);
 out.lights={sun,hemi,lamp};out.sunDir=SUN_OFF.clone();
 // the desk lamp: a weighted foot, two arms and a shade over the far right corner
 {const M=new THREE.MeshStandardMaterial({color:0x22262a,roughness:.35,metalness:.6}),G=new THREE.Group();
  const foot=new THREE.Mesh(new THREE.CylinderGeometry(900,1000,250,32),M);foot.position.y=125;G.add(foot);
  const arm1=new THREE.Mesh(new THREE.CylinderGeometry(70,70,4200,10),M);arm1.position.set(-500,2100,500);arm1.rotation.set(.25,0,.2);G.add(arm1);
  const arm2=new THREE.Mesh(new THREE.CylinderGeometry(60,60,3400,10),M);arm2.position.set(-1100,4200,-500);arm2.rotation.set(-.9,0,.35);G.add(arm2);
  const shade=new THREE.Mesh(new THREE.ConeGeometry(1000,1300,32,1,true),M);shade.position.set(-1700,5400,-1700);shade.rotation.set(-.5,0,.5);G.add(shade);
  const bulbM=new THREE.MeshBasicMaterial({color:0x332e28});out.bulb=bulbM;const bulb=new THREE.Mesh(new THREE.SphereGeometry(300,16,12),bulbM);bulb.position.set(-1600,5100,-1600);G.add(bulb);
  G.position.set(CX+6600,DESK_Y,CZ-1800);scene.add(G);lamp.position.copy(G.position).add(new THREE.Vector3(-1700,4600,-1500));
  G.traverse(o=>{if(o.isMesh){o.castShadow=o!==bulb;pick(o,'The desk lamp',['For the evening (the Evening button): it lights the dishes from the side when the window has gone dark.']);}});}

 const wallMat=glass(THREE,.08,.32),lipMat=glass(THREE,.3,.7),lidTop=glass(THREE,.06,.45);
 const shadowMat=(inner,dark)=>new THREE.MeshBasicMaterial({map:shadowTexture(THREE,inner,dark),transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2});
 function footShadow(x,z,r,spread,dark){const Rs=r+spread,s=new THREE.Mesh(new THREE.CircleGeometry(Rs,96),shadowMat(r/Rs,dark));s.rotation.x=-Math.PI/2;s.position.set(x,DESK_Y+.4,z);scene.add(s);return s;}
 out.footShadow=footShadow;
 // a dish's wall: a lathe of its section, the inner face from its floor up, the rounded lip, the outer face down to the desk
 function wallGeo(R,y0,y1,t){const p=[new THREE.Vector2(R,y0)];for(let k=0;k<=8;k++){const a=Math.PI-k/8*Math.PI;p.push(new THREE.Vector2(R+t/2+Math.cos(a)*t/2,y1-t/2+Math.sin(a)*t/2));}
  p.push(new THREE.Vector2(R+t,DESK_Y));return new THREE.LatheGeometry(p,180);}
 const ring=(R,y,t,mat,order)=>{const m=new THREE.Mesh(new THREE.TorusGeometry(R,t,8,240),mat);m.rotation.x=Math.PI/2;m.position.y=y;m.renderOrder=order;return m;};
 out.wallGeo=wallGeo;out.ring=ring;out.glassMats={wallMat,lipMat,lidTop};
 // the label: masking tape, written on in blue wax pencil, its edges torn
 function label(D){const [line1,line2]=D.label,c=document.createElement('canvas');c.width=512;c.height=160;const g=c.getContext('2d'),R=mkRng(D.i*31+5);
  g.fillStyle='#efe6cc';g.beginPath();g.moveTo(0,0);for(let y=0;y<=160;y+=10)g.lineTo(R()*8,y);for(let y=160;y>=0;y-=10)g.lineTo(512-R()*8,y);g.fill();
  g.fillStyle='rgba(120,100,60,0.12)';for(let i=0;i<512;i+=7)g.fillRect(i,0,2,160);
  g.fillStyle=D.control?'#8a1c1c':'#1d2a5a';g.font='bold 58px "Segoe Print","Bradley Hand","Comic Sans MS",cursive';g.fillText(line1,22,70);
  g.font='40px "Segoe Print","Bradley Hand","Comic Sans MS",cursive';g.fillText(line2,22,130);
  const tex=new THREE.CanvasTexture(c);tex.anisotropy=8;
  const R0=D.R+GT+.8,len=42*MM,h=13*MM,th=len/R0;
  const L=new THREE.Mesh(new THREE.CylinderGeometry(R0,R0,h,24,1,true,D.turn-th/2,th),new THREE.MeshStandardMaterial({map:tex,roughness:.85,transparent:true,alphaTest:.5}));
  L.position.set(D.x,DESK_Y+D.H*.55,D.z);scene.add(L);return L;}
 DISHES.forEach(D=>{
  const w=new THREE.Mesh(wallGeo(D.R,FLOOR,D.top,GT),wallMat);w.position.set(D.x,0,D.z);w.renderOrder=3;scene.add(w);
  const lip=ring(D.R+GT/2,D.top-GT/2,GT*.55,lipMat,3);lip.position.x=D.x;lip.position.z=D.z;scene.add(lip);
  const foot=ring(D.R+GT/2,DESK_Y+GT*.5,GT*.6,lipMat,3);foot.position.x=D.x;foot.position.z=D.z;scene.add(foot);
  footShadow(D.x,D.z,D.R+GT,60);
  const L=label(D);
  for(const m of [w,lip,L])m.userData.pick=D;out.picks.push(w,lip,L);
  if(D.lid)lid(D.x,D.z,D.R+GT+3,10*MM,D.top+6,false,D.name+'\'s lid',true);});
 // a lid: a disc of glass with a skirt, on its dish or lying upside down on the desk
 function lid(x,z,Rl,skirt,yTop,up,name,fogged){
  const s=new THREE.Mesh(new THREE.LatheGeometry([new THREE.Vector2(Rl,up?yTop+skirt:yTop-skirt),new THREE.Vector2(Rl,yTop),new THREE.Vector2(Rl+GT,yTop),new THREE.Vector2(Rl+GT,up?yTop+skirt:yTop-skirt)],180),wallMat);
  s.position.set(x,0,z);s.renderOrder=4;scene.add(s);
  const e1=ring(Rl+GT/2,up?yTop+skirt:yTop-skirt,GT*.55,lipMat,4),e2=ring(Rl+GT/2,yTop,GT*.5,lipMat,4);for(const e of [e1,e2]){e.position.x=x;e.position.z=z;scene.add(e);}
  const t=new THREE.Mesh(new THREE.CircleGeometry(Rl+GT,120),lidTop);t.rotation.x=-Math.PI/2;t.position.set(x,yTop,z);t.renderOrder=4;scene.add(t);
  if(fogged){const f=new THREE.Mesh(new THREE.CircleGeometry(Rl,120),new THREE.MeshStandardMaterial({map:fogTexture(THREE,seed),transparent:true,depthWrite:false,roughness:.2,envMapIntensity:1.2}));
   f.rotation.x=-Math.PI/2;f.position.set(x,yTop-2,z);f.renderOrder=4;scene.add(f);}
  for(const m of [s,t])pick(m,name,['Glass, 10 mm deep. A lid keeps the culture\'s air wet'+(fogged?': this one has fogged on the inside, and the droplets are rain on the jungle under it.':' and its plants from drying.')]);}
 out.lid=lid;
 out.loose=[{x:2350,z:1450,R:620},{x:-2150,z:1650,R:420}];
 out.loose.forEach(L=>{lid(L.x,L.z,L.R,10*MM,DESK_Y+GT/2,true,'A lid, lying upside down');footShadow(L.x,L.z,L.R+GT,40);});
 return out;}
