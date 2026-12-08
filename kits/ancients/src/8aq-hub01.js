// ================================================================= HUB 01 — the arcology in the pit
// The ruined arcology high in the Stalker Peaks (LORE.md §4, "Hub 01"; biomes/catch/PLAN.md section 6c): a combined
// mining and industrial works. A tower stands in an open pit, its foot on the pit floor 240 m below the valley, its
// crown 500 m above it; six bridges tie it to a collar of buildings round the rim, and the works reach out from the
// collar into the valley along six arms:
//   east        a conveyor gallery on trestles to the concentrator (mill hall, crusher tower, thickeners, silos)
//   north-east  a pipe bundle on bents to the tank farm
//   south-east  a cut-and-covered trench to a station of domes
//   south       the road to the tunnel portal in the valley wall (the Ancient road out, 44 km of it in tunnel)
//   west        the hangars: three barrel vaults on an apron
//   north-west  the mine: two headframes, the waste dump and the tailings pond
//
// INTACT (d 0) it is the Ancients' works in use: pale panels, lit windows, smoke from the four stacks, glowing slag
// channels on the pit floor, people and haul trucks. RUINED (d 1) is the present: a third of the tower's blocks gone,
// the crown broken and its mast down, one bridge fallen into the pit and one stack across the benches, the pit's
// cladding slumped off the rock, drifts against everything. But the works still run: one stack still smokes, the
// foundry pools on the pit floor still glow, cold cyan lights burn in slits low in the pit and in the broken crown,
// and on the hangar apron stand rows of small white hulls. The game shows the mad AI and its Stalkers; it never says.
//
// THE DATUM. The kit's camera stops at y = 2 (92-camera.js), and the pit goes 240 m below the valley floor, so the
// whole site stands on a datum HB_Y0 = 260 m up: the valley floor is y = 260 and the pit floor y = 20. The target
// hides the kit's flat ground plane (targets/hub01/91z-views.js) and this builder draws its own valley, ridges, pit,
// trench, dump and pond as one heightfield, so nothing here assumes the ground is at y = 0.
//
// Local frame: x east, z south, azimuth th from +x toward +z. All geometry is written in the site's local frame into
// per-material quad buffers with world-scale UVs (the Drum's method), one mesh per material; small repeated things
// go through the instancing kit. Seed 12300+d (12100 and 12200 are the Podium's).

// ---------------------------------------------------------------- the skins
// INDUSTRIAL PANEL, a 16 m tile (32 px a metre): 4 m storeys of ribbed spandrel, a window band and a lintel; every
// fourth 2 m bay is a service duct. One room in four lit. Ruined: rust-streaked, the glass out.
function hbPanelTex(dec,emis){const S=emis?256:512;
 return canvasTex(S,S,(g,w,h)=>{const id=g.createImageData(w,h),D=id.data,pm=w/16;
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4,mx=x/pm,my=y/pm;
   const st=Math.floor(my/4),sy=my-st*4,col=Math.floor(mx/2),cx=mx-col*2,duct=col%3===2;
   const inWin=!duct&&st%2===0&&sy>1.1&&sy<2.2&&cx>.4&&cx<1.6;
   const lit=fbm(col*1.91+.3,st*2.37+.7,71.3,1)>.62;
   if(emis){const a=inWin&&lit?.85:0;D[i]=255*a;D[i+1]=186*a;D[i+2]=112*a;D[i+3]=255;continue;}
   const n=fbm(x/40,y/40,72.1+dec,3),sp=fbm(x/3,y/3,72.9,1);let r,gg,b;
   if(inWin){if(dec){const k=10+sp*14;r=k;gg=k;b=k+2;}
    else if(lit){r=118;gg=96;b=70;}else{const k=34+sp*22;r=k*.82;gg=k*.94;b=k*1.16;}
    if(Math.abs(cx-1)<.03){r*=.5;gg*=.5;b*=.5;}}
   else{let v=duct?112:146;v+=(n-.5)*30+(sp-.5)*14;
    if(sy<.8){v-=10;if((y%Math.round(pm*.25))<1)v-=18;}            // the lintel's ribs
    else if(sy>=2.4){v-=4;if(((y+3)%Math.round(pm*.4))<1)v-=14;}   // the spandrel's
    if(Math.abs(sy-2.4)<.06||Math.abs(sy-.8)<.05)v-=40;              // sill and head shadow
    if(cx<.08||cx>1.92)v-=22;                                        // the bay joint
    r=v;gg=v*.985;b=v*.955;
    if(dec){const ru=fbm(x/6,y/90,73.7,2),pa=fbm(x/26,y/26,74.3,3);r*=.66;gg*=.62;b*=.6;
     if(ru>.55){r=lerp(r,96,.6);gg=lerp(gg,58,.6);b=lerp(b,38,.6);}  // rust runs from every sill
     if(pa>.66){r*=.7;gg*=.7;b*=.72;}}}
   if(dec===2){const sx=hbSoot(x,y,w,pm);r*=sx;gg*=sx*.97;b*=sx*.94;}
   D[i]=clamp(r,0,255);D[i+1]=clamp(gg,0,255);D[i+2]=clamp(b,0,255);D[i+3]=255;}
  g.putImageData(id,0,0);});}
function hbSmooth(a,b,x){const t=Math.min(1,Math.max(0,(x-a)/(b-a)));return t*t*(3-2*t);}
// BURNT (dec 2, Hub 02 and the Ancient Mines): the factor soot leaves on a skin at pixel (x,y), tile w px, pm px a
// metre. Fire went through everything: a black film over all of it, and plumes rising from every opening, darkest
// where the flames licked up past the head of a window, fading upward, broken by the wind; patches burnt to the
// bare grey of the substrate where the paint went.
function hbSoot(x,y,w,pm){const col=Math.floor(x/pm/2),st=Math.floor(y/pm/4),sy=y/pm-st*4;
 const plume=fbm(col*3.7+x/pm*.35,y/pm/7,83.9,2),edge=fbm(x/9,y/14,84.5,2),bare=fbm(x/40,y/40,85.1,3);
 // the plume from the window below climbs this storey: darkest just over the head (sy near 1.1 going up)
 const up=sy<1.1?sy/1.1:Math.max(0,1-(sy-1.1)/2.9),lick=hbSmooth(.3,.75,plume)*(.45+.55*up);
 let k=.42-.12*lick-(edge>.62?.1:0);if(bare>.7)k=lerp(k,.62,hbSmooth(.7,.8,bare));
 return Math.max(.14,k);}
// RIBBED STEEL, an 8 m tile: standing seams every half metre, a lap every 2 m. Intact blue-grey; ruined the
// purple-grey and rust of old steel.
function hbMetalTex(dec){return canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),D=id.data,pm=w/8;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;
  const rib=.5+.5*Math.cos(x/pm/.5*TAU),n=fbm(x/30,y/30,75.1+dec,3);
  let v=96+rib*26+(n-.5)*24;if(((y/pm)%2)<.06)v-=30;
  let r=v*.92,gg=v*.97,b=v*1.06;
  if(dec){const ru=fbm(x/5,y/70,75.9,2),pa=fbm(x/16,y/90,76.3,3);r=v*.8;gg=v*.74;b=v*.8;
   const m=hbSmooth(.5,.68,pa);r=lerp(r,104,m*.75);gg=lerp(gg,64,m*.75);b=lerp(b,46,m*.75);
   if(ru>.62){r*=.7;gg*=.66;b*=.66;}}
  // burnt steel: black where the paint burnt, blued and straw-tinted where the heat ran along a sheet
  if(dec===2){const sx=hbSoot(x,y,w,pm),ht=fbm(x/22,y/11,86.3,2);r*=sx;gg*=sx;b*=sx*1.02;
   if(ht>.62){const t=hbSmooth(.62,.74,ht)*.5;r=lerp(r,58,t);gg=lerp(gg,50,t);b=lerp(b,64,t);}}
  D[i]=clamp(r,0,255);D[i+1]=clamp(gg,0,255);D[i+2]=clamp(b,0,255);D[i+3]=255;}
 g.putImageData(id,0,0);});}
// BEDROCK in the pit wall, a 32 m tile: strata, joints, the odd seam of ore.
TEX.hbRock=canvasTex(512,512,(g,w,h)=>{const id=g.createImageData(w,h),D=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;
  const wy=y+18*fbm(x/90,1.3,77.1,2),band=fbm(.5,wy/22,77.7,3),n=fbm(x/9,y/9,78.3,2),jt=fbm(x/3,y/70,78.9,2);
  let r=lerp(92,150,band)+(n-.5)*34,gg=lerp(84,128,band)+(n-.5)*30,b=lerp(78,110,band)+(n-.5)*26;
  if(band>.62&&band<.66){r*=1.18;gg*=.86;b*=.7;}                        // an ochre seam
  if(jt>.66){r*=.55;gg*=.55;b*=.55;}                                    // joints
  D[i]=clamp(r,0,255);D[i+1]=clamp(gg,0,255);D[i+2]=clamp(b,0,255);D[i+3]=255;}
 g.putImageData(id,0,0);});
// RETAINING WALL that clads the benches, an 8 m tile: 4 x 2 m precast panels, a weep hole in each.
function hbCladTex(dec){return canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),D=id.data,pm=w/8;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4,mx=x/pm,my=y/pm;
  const px=mx%4,py=my%2,n=fbm(x/24,y/24,79.1+dec,3),sp=fbm(x/2,y/2,79.7,1);
  let v=168+(n-.5)*30+(sp-.5)*12;
  if(px<.07||py<.07)v-=48;
  if(Math.abs(px-2)<.12&&Math.abs(py-1.5)<.12)v=40;
  let r=v,gg=v*.97,b=v*.92;
  if(dec){const st=fbm(x/5,y/50,80.3,2),pa=fbm(x/30,y/30,80.9,3);r*=.6;gg*=.58;b*=.55;
   if(st>.56){r*=.6;gg*=.6;b*=.6;}if(pa>.64){r=lerp(r,84,.5);gg=lerp(gg,70,.5);b=lerp(b,52,.5);}}
  if(dec===2){const sx=hbSoot(x,y,w,pm)*1.15;r*=sx;gg*=sx;b*=sx;}
  D[i]=clamp(r,0,255);D[i+1]=clamp(gg,0,255);D[i+2]=clamp(b,0,255);D[i+3]=255;}
 g.putImageData(id,0,0);});}
// GRAVEL, a 32 m tile, near neutral: the ground's colour is in its vertices.
TEX.hbGround=canvasTex(512,512,(g,w,h)=>{const id=g.createImageData(w,h),D=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;
  const n=fbm(x/60,y/60,81.1,3),q=fbm(x/4,y/4,81.7,2),sp=fbm(x*.9,y*.9,82.3,1);
  const v=196+(n-.5)*40+(q-.5)*30+(sp>.7?-40:0);
  D[i]=clamp(v*1.01,0,255);D[i+1]=clamp(v,0,255);D[i+2]=clamp(v*.98,0,255);D[i+3]=255;}
 g.putImageData(id,0,0);});
// HUB 01'S MARK (proposed: the lore names the mark, LORE.md §4 and biomes/catch/PLAN.md 6c, but not its look):
// a ring broken at the top, a stencilled 01 in it, a bar under. Drawn with shapes, not text, so every machine's
// fonts draw the same mark. White on clear: the material tints it.
TEX.hbMark=canvasTex(256,256,(g,w,h)=>{g.clearRect(0,0,w,h);g.fillStyle='#fff';g.strokeStyle='#fff';
 g.lineWidth=18;g.beginPath();g.arc(128,128,108,-Math.PI/2+.42,Math.PI*1.5-.42);g.stroke();
 g.fillRect(122,6,12,34);
 g.lineWidth=17;g.beginPath();g.moveTo(102,86);g.arc(86,86,16,0,Math.PI,true);g.lineTo(70,166);g.arc(86,166,16,Math.PI,0,true);g.closePath();g.stroke();
 g.fillRect(68,118,36,6);                                  // the stencil bridge across the 0
 g.fillRect(146,70,20,112);g.fillRect(130,70,20,14);g.fillRect(138,182,36,10);
 g.fillRect(70,204,116,12);});
TEX.hbMark.wrapS=TEX.hbMark.wrapT=THREE.ClampToEdgeWrapping;
TEX.hbPanel=hbPanelTex(0,0);TEX.hbPanelR=hbPanelTex(1,0);TEX.hbPanelE=hbPanelTex(0,1);
TEX.hbMetal=hbMetalTex(0);TEX.hbMetalR=hbMetalTex(1);
TEX.hbClad=hbCladTex(0);TEX.hbCladR=hbCladTex(1);

const hbStd=o=>new THREE.MeshStandardMaterial(Object.assign({roughnessMap:TEX.concreteRM,roughness:1,metalness:0,side:DS},o));
MAT.hbPanel =hbStd({map:TEX.hbPanel,emissive:0xffffff,emissiveMap:TEX.hbPanelE,emissiveIntensity:.5});
MAT.hbPanelR=hbStd({map:TEX.hbPanelR});
MAT.hbMetal =hbStd({map:TEX.hbMetal});
MAT.hbMetalR=hbStd({map:TEX.hbMetalR});
MAT.hbClad  =hbStd({map:TEX.hbClad,color:0x8e8980});
MAT.hbCladL =hbStd({map:TEX.hbClad,color:0x5e5a54});
MAT.hbCladRL=hbStd({map:TEX.hbCladR,color:0x8a8a8a});
MAT.hbRockL =hbStd({map:TEX.hbRock,roughnessMap:null,color:0x8c8c8c});
MAT.hbCladR =hbStd({map:TEX.hbCladR});
MAT.hbRock  =hbStd({map:TEX.hbRock,roughnessMap:null});
MAT.hbLedge =hbStd({map:TEX.hbGround,roughnessMap:null,color:0x5c564c});
MAT.hbLedgeL=hbStd({map:TEX.hbGround,roughnessMap:null,color:0x3e3a34});
MAT.hbLedgeR=hbStd({map:TEX.hbGround,roughnessMap:null,color:0x86735e});
MAT.hbLedgeRL=hbStd({map:TEX.hbGround,roughnessMap:null,color:0x5e5244});
MAT.hbConc  =hbStd({map:TEX.concrete,color:0x8c867c});
MAT.hbConcR =hbStd({map:TEX.concrete,color:0x7a7268});
MAT.hbDeck  =hbStd({map:TEX.concrete,color:0x6c675f});
MAT.hbDeckR =hbStd({map:TEX.concrete,color:0x5e5850});
MAT.hbRoof  =hbStd({map:TEX.concrete,color:0x6c6862});
MAT.hbRoofR =hbStd({map:TEX.concrete,color:0x4a4440});
// shade is painted: nothing casts a shadow here, so a block's underside is a dark material
MAT.hbShade =hbStd({map:TEX.concrete,color:0x36332f});
MAT.hbRoad  =hbStd({map:TEX.concrete,color:0x45423d});
MAT.hbRoadR =hbStd({map:TEX.concrete,color:0x6b6256});
MAT.hbDome  =hbStd({map:TEX.hbClad,color:0xd6d0c4});
MAT.hbDomeR =hbStd({map:TEX.hbCladR,color:0xd8cfc0});
MAT.hbTank  =hbStd({map:TEX.hbMetal,color:0xc4beb2});
MAT.hbTankR =hbStd({map:TEX.hbMetalR,color:0xd4c8b8});
// molten slag in the channels and pools of the pit floor: lit by itself, day and night
MAT.hbFoundry=hbStd({map:TEX.concrete,color:0x2a160c,emissive:0xff6a1e,emissiveIntensity:1.25,roughnessMap:null});
MAT.hbSlurry =hbStd({color:0x7f8a80,roughness:.35,roughnessMap:null});
MAT.hbSlurryR=hbStd({map:TEX.hbGround,color:0xc8c0ac,roughnessMap:null});
MAT.hbTerr  =new THREE.MeshStandardMaterial({map:TEX.hbGround,vertexColors:true,roughness:1,metalness:0});
MAT.hbKit   =hbStd({map:TEX.concrete,color:0xffffff});
MAT.hbPodM  =new THREE.MeshStandardMaterial({color:0xffffff,roughness:.35,metalness:.05});
MAT.hbSmokeM=new THREE.MeshStandardMaterial({color:0xa49e94,roughness:1,transparent:true,opacity:.3,depthWrite:false});
kdef('hbBox',new THREE.BoxGeometry(1,1,1),MAT.hbKit);
kdef('hbCyl',new THREE.CylinderGeometry(1,1,1,12),MAT.hbKit);
kdef('hbPipe',new THREE.CylinderGeometry(1,1,1,8).rotateX(Math.PI/2),MAT.hbKit);   // axis along z: scale [r,r,len], qFacing(dir)
kdef('hbBall',new THREE.SphereGeometry(1,14,10),MAT.hbKit);
kdef('hbRing',new THREE.TorusGeometry(1,.06,5,36),MAT.hbKit);
kdef('hbDrift',new THREE.SphereGeometry(1,10,5,0,TAU,0,Math.PI/2),hbStd({map:TEX.hbGround,roughnessMap:null,color:0xffffff}));
kdef('hbPod',new THREE.SphereGeometry(1,12,8),MAT.hbPodM);
kdef('hbSmoke',new THREE.IcosahedronGeometry(1,1),MAT.hbSmokeM);
kdef('hbMark',new THREE.PlaneGeometry(1,1),new THREE.MeshStandardMaterial({map:TEX.hbMark,color:0xffffff,transparent:true,depthWrite:false,
 roughness:.9,metalness:0,side:DS,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2}));
kdef('hbLamp',new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({color:0xffd49a}));
kdef('hbAI',new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({color:0x8ff0ff}));
kdef('hbEyeW',new THREE.SphereGeometry(1,16,12),new THREE.MeshBasicMaterial({color:0xfff2d8}));
kdef('hbEyeC',new THREE.SphereGeometry(1,16,12),new THREE.MeshBasicMaterial({color:0x9ff4ff}));

// Presets are DERIVED from this: targets/hub01/91z-views.js runs after 90-scene.js, so both builders have left
// their dimensions and their ground function here.
const HB_SITE={};
const HB_Y0=260;

// THE MARK of a hub: the ring, the stencilled 0 and the hub's digit, the bar (Hub 01's own is TEX.hbMark, above)
function hbMarkTex(n){return canvasTex(256,256,(g,w,h)=>{g.clearRect(0,0,w,h);g.fillStyle='#fff';g.strokeStyle='#fff';
 g.lineWidth=18;g.beginPath();g.arc(128,128,108,-Math.PI/2+.42,Math.PI*1.5-.42);g.stroke();
 g.fillRect(122,6,12,34);
 g.lineWidth=17;g.beginPath();g.moveTo(102,86);g.arc(86,86,16,0,Math.PI,true);g.lineTo(70,166);g.arc(86,166,16,Math.PI,0,true);g.closePath();g.stroke();
 g.fillRect(68,118,36,6);
 if(n===2){g.lineWidth=18;g.beginPath();g.arc(156,96,22,Math.PI*1.05,Math.PI*2.2);g.lineTo(134,178);g.stroke();g.fillRect(126,172,52,18);}
 else{g.fillRect(146,70,20,112);g.fillRect(130,70,20,14);g.fillRect(138,182,36,10);}
 g.fillRect(70,204,116,12);});}
// BURNT, made the first time a burnt site is built (Hub 01's page never pays for them)
function hbBurntMats(){if(MAT.hbPanelB)return;
 TEX.hbPanelB=hbPanelTex(2,0);TEX.hbMetalB=hbMetalTex(2);TEX.hbCladB=hbCladTex(2);
 TEX.hbMark2=hbMarkTex(2);TEX.hbMark2.wrapS=TEX.hbMark2.wrapT=THREE.ClampToEdgeWrapping;
 MAT.hbPanelB=hbStd({map:TEX.hbPanelB});MAT.hbMetalB=hbStd({map:TEX.hbMetalB});
 MAT.hbCladB=hbStd({map:TEX.hbCladB});MAT.hbCladBL=hbStd({map:TEX.hbCladB,color:0x8a8a8a});
 MAT.hbLedgeB=hbStd({map:TEX.hbGround,roughnessMap:null,color:0x0e0c0b});MAT.hbLedgeBL=hbStd({map:TEX.hbGround,roughnessMap:null,color:0x0a0908});
 MAT.hbConcB=hbStd({map:TEX.concrete,color:0x1a1816});MAT.hbDeckB=hbStd({map:TEX.concrete,color:0x131110});
 MAT.hbRoofB=hbStd({map:TEX.concrete,color:0x0c0b0a});MAT.hbRoadB=hbStd({map:TEX.concrete,color:0x161412});
 MAT.hbDomeB=hbStd({map:TEX.hbCladB,color:0xb4aca2});MAT.hbTankB=hbStd({map:TEX.hbMetalB,color:0xc0b8ac});
 // the slag on the pit floor, cold: black glass and clinker
 MAT.hbSlagB=hbStd({map:TEX.concrete,color:0x0d0c0b,roughnessMap:null,roughness:.55,metalness:.1});
 // the tailings burnt to a grey crust; the water standing in the dead pit
 MAT.hbSlurryB=hbStd({map:TEX.hbGround,color:0x1e1c1a,roughnessMap:null});
 MAT.hbRockB=hbStd({map:TEX.hbRock,roughnessMap:null,color:0x2e2a27});MAT.hbRockBL=hbStd({map:TEX.hbRock,roughnessMap:null,color:0x221f1c});   /* rock smoke-blackened */
 MAT.hbVoidB=hbStd({color:0x030303,roughnessMap:null});   /* doorways and shafts burnt out to black */
 MAT.hbWaterB=hbStd({color:0x050807,roughness:.32,roughnessMap:null,metalness:0});
 kdef('hbMark2',new THREE.PlaneGeometry(1,1),new THREE.MeshStandardMaterial({map:TEX.hbMark2,color:0xffffff,transparent:true,depthWrite:false,
  roughness:.9,metalness:0,side:DS,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2}));}

// opt (Hub 02's page, targets/hub02): {name, seed, key (the HB_SITE slot), mark (the hub's digit), mines (the Ancient
// Mines: the pit and its works, no tower), west (the west road's name), pre and tag (the hamlets' record prefix
// and core/tags set)}. Hub 01 passes none.
// d 2 is BURNT OUT: fire went through all of it, and nothing runs (Hub 02, the Ancient Mines; targets/hub02/NOTES.md).
function buildHub01(scene,gx,gz,d,opt){opt=opt||{};reseed(opt.seed!=null?opt.seed:12300+d);
 const Y0=HB_Y0;KOFF=[gx,Y0,gz];
 const G=new THREE.Group();G.position.set(gx,Y0,gz);scene.add(G);
 const dd=d>0?1:0,bd=d===2?1:0,D2R=Math.PI/180;
 const NM=opt.name||'Hub 01',MN=!!opt.mines,SK=opt.key!=null?opt.key:d;
 if(bd)hbBurntMats();
 const sm=(a,b,x)=>{const t=clamp((x-a)/(b-a),0,1);return t*t*(3-2*t);};

 // ---- the figure ---------------------------------------------------------------------
 // The pit: rim RP, depth DP, NB benches of BH, each a face of run FR and a ledge of LW; floor radius RFL.
 const RP=430,DP=240,RFL=150,NB=8,BH=30,FR=10,LW=25;
 const RB=k=>RFL+k*(FR+LW),YB=k=>-DP+k*BH;
 // burnt, the core broke at +150 and all above it came down into the pit; the mines have no tower at all
 const SEC=MN?[]:bd?[{y0:-222,y1:-40,r:78},{y0:-40,y1:150,r:70}]:[{y0:-222,y1:-40,r:78},{y0:-40,y1:210,r:70},{y0:210,y1:390,r:54},{y0:390,y1:dd?446:470,r:40}];
 const BRA=[0,1,2,3,4,5].map(k=>(30+60*k)*D2R);            // bridges, deck at +10..+14
 const LEGA=[0,1,2,3,4,5].map(k=>(60*k)*D2R);              // buttress legs
 const GALA=[90*D2R,270*D2R];                              // the low galleries, under bridges 1 and 4
 // The two roads out are the roads draft's (openworld/ancient-roads-draft.json): to Yuni, due north from Hub 01's
 // node and 44 km of it in tunnel, so the portal is in the north wall; to Stair, due west along the valley.
 const AR={gal:0,pipe:-55*D2R,trench:60*D2R,portal:-90*D2R,stair:Math.PI,hangar:165*D2R,mine:-150*D2R};
 const P2=(r,th)=>[r*Math.cos(th),r*Math.sin(th)];
 const DUMP=P2(1150,-140*D2R),POND=P2(1260,-105*D2R);
 const along=(x,z,th)=>x*Math.cos(th)+z*Math.sin(th),perp=(x,z,th)=>-x*Math.sin(th)+z*Math.cos(th);
 const TR0=470,TR1=1410,TRW=22,TRD=26;

 // ---- the ground ------------------------------------------------------------------------
 // A valley running east-west: its floor rolls a few metres, the ridges rise past |z| 1 600 m to 1.3 km over it.
 // Ridges and roll are in WORLD coordinates, so the two sites' tiles meet at x = 0 without a seam; near the
 // works (r < 1 700) the roll is levelled out and the ground is y = 0.
 const nat=(x,z)=>{const wx=x+gx,wz=z+gz,m=clamp((Math.abs(wz)-1600)/2400,0,1);
  const ridge=m>0?1300*Math.pow(m,1.5)*(.7+.6*fbm(wx/1100+3.1,wz/1100+.7,121.3,3))+180*m*(fbm(wx/220+9.1,wz/220,122.7,3)-.5):0;
  const flo=16*(fbm(wx/520+1.3,wz/520+2.9,123.1,3)-.5)+5*(fbm(wx/110,wz/110,124.9,2)-.5);
  return ridge+flo*sm(1700,2300,Math.hypot(x,z));};
 // the portal is where the road south meets the valley wall
 let PORT=1500;for(;PORT<3400;PORT+=8){const q=P2(PORT,AR.portal);if(nat(q[0],q[1])>=34)break;}
 const H=(x,z)=>{const r=Math.hypot(x,z);if(r<RP+1)return 0;let h=nat(x,z);
  {const t=clamp(1-Math.hypot(x-DUMP[0],z-DUMP[1])/230,0,1);                 // the dump, in 12 m lifts
   if(t>0){const hm=50*Math.min(1,t*1.7)/12,fl=Math.floor(hm);h+=12*(fl+sm(.62,1,hm-fl));}}
  {const dp=Math.hypot(x-POND[0],z-POND[1]);if(dp<235)h-=5*sm(235,190,dp);}   // the pond
  if(!MN){const a=along(x,z,AR.trench),p=Math.abs(perp(x,z,AR.trench));              // the trench (the mines have none)
   if(a>TR0-4&&a<TR1+18&&p<48)h=Math.min(h,-(TRD+4)*sm(48,40,p)*sm(TR0-4,TR0+4,a)*sm(TR1+18,TR1+8,a));}
  {const a=along(x,z,AR.portal),p=Math.abs(perp(x,z,AR.portal));              // the cutting to the portal
   if(a>1600&&a<PORT+40&&p<34)h=lerp(h,Math.min(h,0),sm(34,20,p));}
  return h;};

 // ---- the merge lists ------------------------------------------------------------------
 const ACC={};
 const TILE={CLADL:8,ROCKL:32,LEDGEL:24,PANEL:16,METAL:8,CLAD:8,ROCK:32,LEDGE:24,CONC:12,DECK:12,ROOF:12,SHADE:12,ROAD:16,FOUNDRY:16,VOID:8,DOME:8,TANK:8,SLURRY:40,WATER:40};
 const Q=(key,P4,UV4)=>{const A=ACC[key]||(ACC[key]={P:[],N:[],U:[],I:[],n:0});
  const a=P4[0],b=P4[1],c=P4[2],e=P4[3];
  const ux=c[0]-a[0],uy=c[1]-a[1],uz=c[2]-a[2],vx=e[0]-b[0],vy=e[1]-b[1],vz=e[2]-b[2];
  let fx=uy*vz-uz*vy,fy=uz*vx-ux*vz,fz=ux*vy-uy*vx;const fl=Math.hypot(fx,fy,fz)||1;fx/=fl;fy/=fl;fz/=fl;
  for(let k=0;k<4;k++){const p=P4[k];A.P.push(p[0],p[1],p[2]);A.N.push(fx,fy,fz);A.U.push(UV4[k][0],UV4[k][1]);}
  const n=A.n;A.I.push(n,n+1,n+2,n,n+2,n+3);A.n+=4;};
 const dst=(a,b)=>Math.hypot(b[0]-a[0],b[1]-a[1],b[2]-a[2]);
 const PT=(r,th,y)=>[r*Math.cos(th),y,r*Math.sin(th)];
 const PO=(r,th,o,y)=>[r*Math.cos(th)-o*Math.sin(th),y,r*Math.sin(th)+o*Math.cos(th)];
 // a wall from a to b (bottom edge), y0..y1, u running on from u0
 const WALL=(key,a,b,y0,y1,u0)=>{const t=TILE[key]||8,L=Math.hypot(b[0]-a[0],b[2]-a[2]),u=u0||0;
  Q(key,[[a[0],y0,a[2]],[b[0],y0,b[2]],[b[0],y1,b[2]],[a[0],y1,a[2]]],[[u/t,y0/t],[(u+L)/t,y0/t],[(u+L)/t,y1/t],[u/t,y1/t]]);return u+L;};
 // any quad with UVs in world x/z (decks, roofs, ramps)
 const FLAT=(key,P4)=>{const t=TILE[key]||8;Q(key,P4,P4.map(p=>[p[0]/t,p[2]/t]));};
 // an n-gon frustum round (cx,cz), radius r0 at y0 to r1 at y1
 const NG=(key,cx,cz,n,rot,y0,y1,r0,r1)=>{let u=0;
  for(let i=0;i<n;i++){const a0=rot+i/n*TAU,a1=rot+(i+1)/n*TAU,t=TILE[key]||8;
   const p00=[cx+r0*Math.cos(a0),y0,cz+r0*Math.sin(a0)],p10=[cx+r0*Math.cos(a1),y0,cz+r0*Math.sin(a1)],
    p11=[cx+r1*Math.cos(a1),y1,cz+r1*Math.sin(a1)],p01=[cx+r1*Math.cos(a0),y1,cz+r1*Math.sin(a0)];
   const L=dst(p00,p10);Q(key,[p00,p10,p11,p01],[[u/t,y0/t],[(u+L)/t,y0/t],[(u+L)/t,y1/t],[u/t,y1/t]]);u+=L;}};
 // a flat annulus (r0 = 0 for a disc), optionally only a0..a1
 const ANN=(key,cx,cy,cz,r0,r1,n,a0,a1)=>{a0=a0||0;a1=a1==null?TAU:a1;
  for(let i=0;i<n;i++){const t0=a0+(a1-a0)*i/n,t1=a0+(a1-a0)*(i+1)/n;
   FLAT(key,[[cx+r0*Math.cos(t0),cy,cz+r0*Math.sin(t0)],[cx+r1*Math.cos(t0),cy,cz+r1*Math.sin(t0)],
    [cx+r1*Math.cos(t1),cy,cz+r1*Math.sin(t1)],[cx+r0*Math.cos(t1),cy,cz+r0*Math.sin(t1)]]);}};
 // a box: centre (cx,cz), foot y0, sizes sx (along rot) sy sz; top/bot material keys or null
 const BOX=(key,top,cx,y0,cz,sx,sy,sz,rot,bot)=>{const c=Math.cos(rot||0),s=Math.sin(rot||0),y1=y0+sy;
  const C=(a,b)=>[cx+a*c-b*s,0,cz+a*s+b*c],k=[C(-sx/2,-sz/2),C(sx/2,-sz/2),C(sx/2,sz/2),C(-sx/2,sz/2)];
  let u=0;for(let i=0;i<4;i++)u=WALL(key,k[i],k[(i+1)%4],y0,y1,u);
  if(top)FLAT(top,k.map(p=>[p[0],y1,p[2]]));if(bot)FLAT(bot,k.map(p=>[p[0],y0,p[2]]));};
 // a beam of w x h section from p0 to p1
 const BEAM=(key,p0,p1,w,h)=>{const ax=[p1[0]-p0[0],p1[1]-p0[1],p1[2]-p0[2]],L=Math.hypot(ax[0],ax[1],ax[2]);
  ax[0]/=L;ax[1]/=L;ax[2]/=L;let sv=Math.abs(ax[1])>.99?[1,0,0]:[-ax[2],0,ax[0]];const sl=Math.hypot(sv[0],sv[2]);sv=[sv[0]/sl,0,sv[2]/sl];
  const uv=[sv[1]*ax[2]-sv[2]*ax[1],sv[2]*ax[0]-sv[0]*ax[2],sv[0]*ax[1]-sv[1]*ax[0]],t=TILE[key]||8;
  const P=(p,a,b)=>[p[0]+sv[0]*a+uv[0]*b,p[1]+sv[1]*a+uv[1]*b,p[2]+sv[2]*a+uv[2]*b];
  const cs=[[-w/2,-h/2],[w/2,-h/2],[w/2,h/2],[-w/2,h/2]];
  for(let i=0;i<4;i++){const a=cs[i],b=cs[(i+1)%4],sw=Math.hypot(b[0]-a[0],b[1]-a[1]);
   Q(key,[P(p0,a[0],a[1]),P(p0,b[0],b[1]),P(p1,b[0],b[1]),P(p1,a[0],a[1])],[[0,0],[sw/t,0],[sw/t,L/t],[0,L/t]]);}
  for(const p of [p0,p1])Q(key,cs.map(c=>P(p,c[0],c[1])),[[0,0],[w/t,0],[w/t,h/t],[0,h/t]]);};
 // lathed shells (domes, tank roofs, holed tanks), merged per material at the end
 const LGEO={};const LG=(key,geo,x,y,z)=>{(LGEO[key]||(LGEO[key]=[])).push(geo.translate(x,y,z));};

 // ---- materials by state --------------------------------------------------------------------
 const MK={PANEL:dd?MAT.hbPanelR:MAT.hbPanel,METAL:dd?MAT.hbMetalR:MAT.hbMetal,CLAD:dd?MAT.hbCladR:MAT.hbClad,ROCK:MAT.hbRock,
  LEDGE:dd?MAT.hbLedgeR:MAT.hbLedge,LEDGEL:dd?MAT.hbLedgeRL:MAT.hbLedgeL,CLADL:dd?MAT.hbCladRL:MAT.hbCladL,ROCKL:MAT.hbRockL,CONC:dd?MAT.hbConcR:MAT.hbConc,DECK:dd?MAT.hbDeckR:MAT.hbDeck,ROOF:dd?MAT.hbRoofR:MAT.hbRoof,
  SHADE:MAT.hbShade,ROAD:dd?MAT.hbRoadR:MAT.hbRoad,FOUNDRY:MAT.hbFoundry,VOID:MAT.drVoid,DOME:dd?MAT.hbDomeR:MAT.hbDome,
  TANK:dd?MAT.hbTankR:MAT.hbTank,SLURRY:dd?MAT.hbSlurryR:MAT.hbSlurry};
 if(bd)Object.assign(MK,{PANEL:MAT.hbPanelB,METAL:MAT.hbMetalB,CLAD:MAT.hbCladB,CLADL:MAT.hbCladBL,LEDGE:MAT.hbLedgeB,LEDGEL:MAT.hbLedgeBL,
  CONC:MAT.hbConcB,DECK:MAT.hbDeckB,ROOF:MAT.hbRoofB,ROAD:MAT.hbRoadB,FOUNDRY:MAT.hbSlagB,DOME:MAT.hbDomeB,TANK:MAT.hbTankB,
  SLURRY:MAT.hbSlurryB,WATER:MAT.hbWaterB,ROCK:MAT.hbRockB,ROCKL:MAT.hbRockBL,VOID:MAT.hbVoidB});

 // ---- the small things ----------------------------------------------------------------------
 const put=(n,p,q,s,c)=>kput(n,p,q,s,c);
 const steel=()=>new THREE.Color().setHSL(dd?rr(.02,.08):rr(.55,.6),dd?rr(.12,.25):rr(.05,.12),bd?rr(.025,.055):dd?rr(.22,.32):rr(.34,.46));
 const pale=()=>new THREE.Color().setHSL(rr(.08,.12),rr(.04,.1),bd?rr(.05,.09):dd?rr(.36,.46):rr(.7,.8));
 const PIPEC=bd?new THREE.Color(0x0e0f10):dd?new THREE.Color(0x6f8492):new THREE.Color(0x4f86b8);
 const q0=new THREE.Quaternion();
 const rubble=(x,y,z,s)=>put('rubble',[x,y+s*.3,z],qEuler(rng()*3,rng()*3,rng()*3),[s*rr(.7,1.5),s*rr(.5,1),s*rr(.7,1.5)],
  new THREE.Color().setHSL(rr(.05,.1),rr(.04,.12),bd?rr(.04,.09):rr(.18,.3)));
 const heap=(x,y,z,r,n,sz)=>{for(let i=0;i<n;i++){const a=rng()*TAU,q=Math.pow(rng(),1.8);
  rubble(x+Math.cos(a)*r*q,y+(1-q)*sz*.6,z+Math.sin(a)*r*q,rr(.6,1)*sz*(1.2-.6*q));}};
 // drifts of sand on the ruin; burnt, banks of ash and soot-dark sand
 const drift=(x,y,z,l,w,h,rot)=>{if(!dd)return;put('hbDrift',[x,y-.3,z],qEuler(0,-rot,0),[l,h,w],
  bd?new THREE.Color().setHSL(rr(.06,.1),rr(.03,.08),rr(.07,.13)):new THREE.Color().setHSL(rr(.07,.1),rr(.12,.22),rr(.6,.7)));};
 // a burnt-out truck: the frame on its rims, the cab gutted, rust and soot; tipped a little where it stood
 const husk=(x,y,z,rot,big)=>{const s=big?1.8:1,dx=Math.cos(rot),dz=Math.sin(rot),c=new THREE.Color().setHSL(rr(.03,.07),rr(.2,.4),rr(.03,.07)),q=qEuler(rr(-.06,.06),-rot,rr(-.08,.08));
  put('hbBox',[x+dx*2.2*s,y+1.7*s,z+dz*2.2*s],q,[7*s,2.4*s,4.4*s],c);
  put('hbBox',[x-dx*3.4*s,y+2.1*s,z-dz*3.4*s],q,[3*s,3.4*s,4*s],c.clone().offsetHSL(0,0,-.05));
  put('hbBox',[x-dx*3.4*s,y+2.6*s,z-dz*3.4*s],q,[2.2*s,1.4*s,4.1*s],new THREE.Color(0x0c0b0a));};
 // an Ancient worker's hull burnt where it fell: on its side, charred
 const hulk=(x,y,z)=>{const c=new THREE.Color().setHSL(rr(.04,.08),rr(.05,.15),rr(.015,.035)),q=qEuler(Math.PI/2*rr(.75,1),rng()*TAU,rr(-.3,.3));
  put('hbPod',[x,y+.42,z],q,[.42,.5,1.05],c);put('hbPod',[x+rr(-1.2,1.2),y+.22,z+rr(-1.2,1.2)],qEuler(rng()*3,rng()*3,0),[.26,.2,.3],c);
  for(let k=0;k<2;k++)put('hbBox',[x+rr(-1.5,1.5),y+.08,z+rr(-1.5,1.5)],qEuler(0,rng()*TAU,Math.PI/2),[.13,1.5,.13],new THREE.Color(0x2a2724));};
 const person=(x,y,z)=>{if(dd)return;put('figB',[x,y,z],qEuler(0,rng()*TAU,0),1,new THREE.Color().setHSL(rr(0,.12),rr(.2,.5),rr(.25,.5)));
  put('figH',[x,y,z],null,1,new THREE.Color(0xc9a17e));};
 const lamp=(x,y,z,h)=>{put('hbCyl',[x,y+h/2,z],null,[.25,h,.25],steel());put('hbLamp',[x,y+h+.3,z],null,[1.2,.4,1.2]);};
 const truck=(x,y,z,rot,big)=>{const s=big?1.8:1,c=new THREE.Color().setHSL(.1,.5,.55);const dx=Math.cos(rot),dz=Math.sin(rot);
  put('hbBox',[x+dx*2.2*s,y+2.2*s,z+dz*2.2*s],qEuler(0,-rot,0),[7*s,3.4*s,4.4*s],c);
  put('hbBox',[x-dx*3.4*s,y+2.6*s,z-dz*3.4*s],qEuler(0,-rot,0),[3*s,4*s,4*s],c.clone().offsetHSL(0,0,-.15));};
 const pipe=(p0,p1,r,c)=>{const dx=p1[0]-p0[0],dy=p1[1]-p0[1],dz=p1[2]-p0[2],L=Math.hypot(dx,dy,dz);
  put('hbPipe',[(p0[0]+p1[0])/2,(p0[1]+p1[1])/2,(p0[2]+p1[2])/2],qFacing([dx,dy,dz]),[r,r,L],c);};
 const strut=(p0,p1,t,c)=>{const dx=p1[0]-p0[0],dy=p1[1]-p0[1],dz=p1[2]-p0[2],L=Math.hypot(dx,dy,dz);
  put('hbBox',[(p0[0]+p1[0])/2,(p0[1]+p1[1])/2,(p0[2]+p1[2])/2],qFacing([dx,dy,dz]),[t,t,L],c);};
 // the mark on a face: centre p, facing outward along n (horizontal), size m; faded on the ruin
 const MARKC=bd?new THREE.Color(0x8a8278):dd?new THREE.Color(0x5a4a40):new THREE.Color(0x23262b);
 const MARKN=opt.mark===0?null:opt.mark===2?'hbMark2':'hbMark';   /* 0: no hub's mark (the Ancient Mines) */
 const mark=(p,n,m)=>{if(MARKN)put(MARKN,p,qFacing(n),[m,m,1],MARKC);};
 const smoke=(x,y,z,n,s)=>{for(let i=0;i<n;i++){const t=i/n,sc=s*(1+t*3.2);
  put('hbSmoke',[x+t*t*160+rr(-4,4),y+8+t*150,z+t*40+rr(-4,4)],qEuler(rng()*3,rng()*3,rng()*3),[sc,sc*.8,sc],
   new THREE.Color().setHSL(.08,.04,rr(.62,.78)-t*.12));}};

 const ST=bd?'burnt out':STATE(d);
 if(!MN)REGISTER({name:NM+' — the tower ('+ST+')',x:0,z:0,y:Y0-DP,r:96,h:DP+(bd?160:dd?470:620)});
 REGISTER({name:NM+(MN?' — the open pit ('+ST+')':' — the pit'),x:0,z:0,y:Y0-DP,r:RP,h:DP});
 if(!MN)REGISTER({name:NM+' — the collar ('+ST+')',x:0,z:0,y:Y0,r:RP+40,h:50});

 // ============================================================ THE GROUND
 {const lin=(a,b,st)=>{const n=Math.max(1,Math.ceil((b-a)/st-1e-9)),o=[];for(let i=0;i<=n;i++)o.push(a+(b-a)*i/n);return o;};
  const samp=(a,b,c0,c1,f,c)=>{c0=Math.max(a,c0);c1=Math.min(b,c1);let o=c0>a?lin(a,c0,c):[];const m=lin(c0,c1,f);
   o=o.length?o.concat(m.slice(1)):m;if(b>c1)o=o.concat(lin(c1,b,c).slice(1));return o;};
  const XW=6000,xa=(gx<0?gx-XW:gx>0?0:-XW)-gx,xb=(gx<0?0:gx+XW)-gx;
  // fine (16 m) over the works and the cutting to the portal, coarse (64 m) beyond
  const ZF=Math.max(1800,PORT+140),XS=samp(xa,xb,-1800,1800,16,64),ZS=samp(-5200,5200,-ZF,ZF,16,64);
  const nx=XS.length,nz=ZS.length,NV=nx*nz;
  const P=new Float32Array(NV*3),U=new Float32Array(NV*2),C=new Float32Array(NV*3),inPit=new Uint8Array(NV);
  for(let j=0;j<nz;j++)for(let i=0;i<nx;i++){const v=j*nx+i,x=XS[i],z=ZS[j];
   P[v*3]=x;P[v*3+1]=H(x,z);P[v*3+2]=z;U[v*2]=x/32;U[v*2+1]=z/32;inPit[v]=Math.hypot(x,z)<RP+.5?1:0;}
  const I=[];
  for(let j=0;j<nz-1;j++)for(let i=0;i<nx-1;i++){const a=j*nx+i,b=a+1,c=a+nx,e=c+1;
   if(inPit[a]||inPit[b]||inPit[c]||inPit[e])continue;I.push(a,c,b,b,c,e);}
  const g=new THREE.BufferGeometry();
  g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('uv',new THREE.BufferAttribute(U,2));
  g.setIndex(new THREE.BufferAttribute(new Uint32Array(I),1));g.computeVertexNormals();
  const N=g.attributes.normal.array;
  for(let v=0;v<NV;v++){const x=P[v*3],y=P[v*3+1],z=P[v*3+2],ny=N[v*3+1],nzN=-N[v*3+2],r=Math.hypot(x,z),wx=x+gx,wz=z+gz;
   const s=fbm(wx/260,wz/260,125.3,3),slope=1-ny;
   let cr=.43+.07*s,cg=.39+.05*s,cb=.34+.04*s;
   const rk=sm(.25,.5,slope),k2=fbm(wx/70,wz/70,125.9,2);
   cr=lerp(cr,.44+.06*k2,rk);cg=lerp(cg,.41+.05*k2,rk);cb=lerp(cb,.4+.05*k2,rk);
   const wk=sm(1500,1000,r)*(dd?.35:.7);                                     // the works' compacted ground
   cr=lerp(cr,.4,wk);cg=lerp(cg,.39,wk);cb=lerp(cb,.37,wk);
   if(bd){const bn=sm(1900,1100,r)*clamp(.75+.6*fbm(wx/140,wz/140,128.7,3),0,1);   // burnt: the ground scorched black round the works
    cr=lerp(cr,.12,bn);cg=lerp(cg,.11,bn);cb=lerp(cb,.1,bn);}
   const dmp=clamp(1-Math.hypot(x-DUMP[0],z-DUMP[1])/240,0,1);              // waste rock: rust and ochre
   if(dmp>0){const t=sm(0,.25,dmp);cr=lerp(cr,.66,t);cg=lerp(cg,.5,t);cb=lerp(cb,.38,t);}
   const pb=Math.hypot(x-POND[0],z-POND[1]);                                 // the pond's pale beach
   if(pb<250){const t=sm(250,205,pb);cr=lerp(cr,.8,t);cg=lerp(cg,.78,t);cb=lerp(cb,.7,t);}
   // snow: high, and on the slopes that face north; thin patches lower down where the works are not
   let sn=clamp(sm(260,820,y)*(.5+1.1*nzN)+sm(950,1350,y),0,1)*(1-sm(.5,.78,slope));
   const pat=sm(.64,.72,fbm(wx/90,wz/90,126.1,3))*clamp(nzN*3+.25,0,1)*sm(dd?600:1400,dd?900:1800,r);
   sn=Math.max(sn,pat*.85);
   cr=lerp(cr,.9,sn);cg=lerp(cg,.92,sn);cb=lerp(cb,.97,sn);
   // the colours above are written as seen (sRGB); vertex colours are linear here, so convert, or it all comes out pale
   C[v*3]=Math.pow(cr,2.2);C[v*3+1]=Math.pow(cg,2.2);C[v*3+2]=Math.pow(cb,2.2);}
  g.setAttribute('color',new THREE.BufferAttribute(C,3));
  const tm=mesh(g,MAT.hbTerr,G);tm.userData.probeSkip=true;}

 // ============================================================ THE PIT
 // Eight benches round a floor 150 m across. Intact, the faces are clad in precast retaining wall with a rib every
 // 12 m; ruined, most of the cladding has slumped and the rock shows, with talus at the foot of every bare face.
 const NS=160;
 const CLADOK=[];for(let k=0;k<NB;k++){CLADOK[k]=[];for(let gi=0;gi<NS/4;gi++)CLADOK[k][gi]=!dd||rng()<.38;}
 for(let i=0;i<NS;i++){const t0=i/NS*TAU,t1=(i+1)/NS*TAU,tm=(t0+t1)/2;
  for(let k=0;k<NB;k++){const ra=RB(k),rb=ra+FR,rc=RB(k+1),ya=YB(k),yb=ya+BH;
   const lo=k<4?'L':'',key=(CLADOK[k][i>>2]?'CLAD':'ROCK')+lo,t=TILE[key],L0=ra*TAU/NS,L1=rb*TAU/NS,u=i*ra*TAU/NS;
   Q(key,[PT(ra,t0,ya),PT(ra,t1,ya),PT(rb,t1,yb),PT(rb,t0,yb)],[[u/t,ya/t],[(u+L0)/t,ya/t],[(u+L1)/t,yb/t],[u/t,yb/t]]);
   FLAT(k<3?'LEDGEL':'LEDGE',[PT(rb,t0,yb),PT(rc,t0,yb),PT(rc,t1,yb),PT(rb,t1,yb)]);
   if(key.indexOf('CLAD')===0&&i%3===0)strut(PT(ra+.7,tm,ya),PT(rb+.7,tm,yb),1.6,pale());
   if(key.indexOf('ROCK')===0&&k>0&&i%2===0)for(let n=0;n<3;n++)rubble(PT(ra-rr(1,9),tm+rr(-.01,.01),ya)[0],ya,PT(ra-rr(1,9),tm,ya)[2],rr(1.5,4));
   if(dd&&rng()<.05)drift(...PT(rb+LW*.5,tm,0).filter((v,j)=>j!==1).slice(0,1),yb,PT(rb+LW*.5,tm,0)[2],rr(8,16),rr(6,10),rr(1,2.5),tm);
   if(!dd&&i%10===5&&k>0)lamp(...PT(rc-3,tm,0).slice(0,1),yb,PT(rc-3,tm,0)[2],8);}
  // the apron outside the rim, under the edge of the ground
  FLAT('LEDGE',[PT(RP,t0,-.25),PT(RP+40,t0,-.25),PT(RP+40,t1,-.25),PT(RP,t1,-.25)]);
  // the floor: slag channels in the paving (intact), glowing pools in the waste (ruined)
  const hot=dd?fbm(Math.cos(tm)*2+4.1,Math.sin(tm)*2+1.7,127.3,3)>.52:(i%(NS/12))<2;
  FLAT(hot?'FOUNDRY':dd?'LEDGEL':'CONC',[PT(MN?0:112,t0,-DP),PT(RFL,t0,-DP),PT(RFL,t1,-DP),PT(MN?0:112,t1,-DP)]);}
 // the mines' pit floor drowned: the pumps stopped when the works burnt, and the water stands black over the lowest bench's foot
 if(MN){ANN('WATER',0,-DP+9,0,0,RFL+3.2,64);
  for(let n=0;n<14;n++){const a=rng()*TAU,r=rr(20,140);rubble(...PT(r,a,0).slice(0,1),-DP+7,PT(r,a,0)[2],rr(3,7));}}
 // the spiral haul road: one ramp down each bench face, each starting where the last one ended
 const RAMPS=[];
 {let th=AR.portal-.08;
  for(let k=NB-1;k>=0;k--){const r0=RB(k),dth=300/(r0+FR*.5),n=25;
   for(let s=0;s<n;s++){const f0=s/n,f1=(s+1)/n,a0=th-dth*f0,a1=th-dth*f1,y0=YB(k)+BH*(1-f0),y1=YB(k)+BH*(1-f1);
    const rf0=r0+FR*(1-f0),rf1=r0+FR*(1-f1);
    FLAT('ROAD',[PT(rf0-14,a0,y0+.4),PT(rf0+2,a0,y0+.4),PT(rf1+2,a1,y1+.4),PT(rf1-14,a1,y1+.4)]);
    const t=TILE.CLAD,L=(rf0-14)*dth/n;
    Q(dd&&k%2?'ROCK':'CLAD',[PT(rf0-14,a0,YB(k)),PT(rf1-14,a1,YB(k)),PT(rf1-14,a1,y1+.4),PT(rf0-14,a0,y0+.4)],
     [[s*L/t,YB(k)/t],[(s+1)*L/t,YB(k)/t],[(s+1)*L/t,(y1+.4)/t],[s*L/t,(y0+.4)/t]]);
    if(!dd&&s%3===0)put('hbBox',PT(rf0-13.5,a0,y0+1.1),qEuler(0,-a0,0),[.5,1.4,.5],new THREE.Color(0xd8b24a));
    if(!dd&&s===12&&k%2===0)truck(...PT(rf0-6,a0,0).slice(0,1),y0+.4,PT(rf0-6,a0,0)[2],a0-Math.PI/2,true);
    if(bd&&s===12&&k%3===1)husk(...PT(rf0-6,a0,0).slice(0,1),y0+.4,PT(rf0-6,a0,0)[2],a0-Math.PI/2,true);}
   RAMPS.push({k,a0:th,a1:th-dth});th-=dth;}}
 if(dd)for(let n=0;n<8;n++){const a=rng()*TAU,k=1+Math.floor(rng()*6);heap(...PT(RB(k)+FR+8,a,0).slice(0,1),YB(k)+BH,PT(RB(k)+FR+8,a,0)[2],14,10,4);}

 // ============================================================ THE TOWER
 // A podium on the pit floor; a twelve-sided core in four setbacks; round it, blocks of works hung on the core in
 // four bands, process columns on their roofs, four stacks on the top setback, a dome and the mast with its eye.
 if(!MN){
 NG('CONC',0,0,24,0,-DP,-222,112,112);ANN('DECK',0,-222,0,78,112,24);
 const ROT12=15*D2R;
 for(let si=0;si<SEC.length;si++){const S=SEC[si];NG('PANEL',0,0,12,ROT12,S.y0,S.y1,S.r,S.r);
  for(let i=0;i<12;i++){const a=ROT12+i/12*TAU;put('hbBox',PT(S.r+.8,a,(S.y0+S.y1)/2),qEuler(0,-a,0),[3,S.y1-S.y0,3.4],steel());}}
 ANN('DECK',0,-40,0,70,78,12,ROT12,ROT12+TAU);
 if(!bd){ANN('DECK',0,210,0,54,82,24);ANN('SHADE',0,209.6,0,70,82,24);NG('METAL',0,0,24,0,207,210,82,82);
 ANN('DECK',0,390,0,40,66,24);ANN('SHADE',0,389.6,0,54,66,24);NG('METAL',0,0,24,0,387,390,66,66);}
 if(!bd)for(let i=0;i<48;i++){const a=i/48*TAU;put('hbBox',PT(81,a,211.2),qEuler(0,-a,0),[.4,2.4,10.6],steel());if(i%2)put('hbBox',PT(65,a,391.2),qEuler(0,-a,0),[.4,2.4,8.6],steel());}
 // the head
 if(!dd){LG('DOME',lathe({rFn:y=>40*Math.sqrt(Math.max(0,1-Math.pow(y/34,2)))+.01,H:34,nu:36,nv:10}),0,470,0);
  put('hbCyl',[0,560,0],null,[2.4,120,2.4],steel());
  for(const [y,r] of [[528,17],[552,12],[576,8]])put('hbRing',[0,y,0],qEuler(Math.PI/2,0,0),r,steel());
  for(let i=0;i<6;i++){const a=i/6*TAU;put('hbCyl',PT(30,a,492),qEuler(0,0,0),[.6,26,.6],steel());put('hbLamp',PT(30,a,505.5),null,[1,1,1]);}
  put('hbEyeW',[0,505,0],null,7);}
 else if(bd){
  // burnt out: the core broke at 150, its upper three setbacks down in the pit; a ragged stub, open to the sky
  ANN('FOUNDRY',0,149,0,0,69.5,12,ROT12,ROT12+TAU);   /* the floor the top fell through: charred slag-black */
  for(let i=0;i<12;i++){const a0=ROT12+i/12*TAU,a1=ROT12+(i+1)/12*TAU,am=(a0+a1)/2,hm=rr(0,26);
   for(let j=0;j<3;j++){const b0=a0+(a1-a0)*j/3,b1=a0+(a1-a0)*(j+1)/3,h=hm*rr(.2,1);
    if(h>2)WALL('PANEL',PT(70,b0,0),PT(70,b1,0),150,150+h);}
   if(rng()<.5)BEAM('METAL',PT(69,am,150),PT(rr(40,62),am+rr(-.1,.1),150+rr(6,22)),2.4,2.4);}
  heap(0,149,0,42,26,5);
  // the fallen setbacks: they went down the south-west and north-east faces and lie across the benches
  for(const [a,w,key] of [[205*D2R,40,'PANEL'],[28*D2R,32,'PANEL'],[118*D2R,26,'METAL']]){
   BEAM(key,PT(96,a,-212),PT(318,a+.04,-88),w,w*.9);
   heap(...PT(130,a,0).slice(0,1),-222,PT(130,a,0)[2],30,18,6);heap(...PT(326,a+.04,0).slice(0,1),-88,PT(326,a+.04,0)[2],22,12,5);}
  BEAM('METAL',PT(150,300*D2R,-238),PT(250,306*D2R,-150),4,4);
  put('hbEyeC',PT(162,300*D2R,-236),null,5.2);}
 else{ANN('VOID',0,438,0,0,39.5,12,ROT12,ROT12+TAU);
  heap(0,438,0,30,30,5);
  // the mast came down across the top setback and over its edge
  BEAM('METAL',PT(12,200*D2R,446),PT(120,212*D2R,372),4,4);
  put('hbEyeC',[0,446,0],null,5.2);
  for(let i=0;i<10;i++){const a=ROT12+(i+.5)/10*TAU;put('hbAI',PT(40.6,a,rr(400,436)),qEuler(0,-a,0),[.3,.6,rr(4,9)]);}}
 for(let i=0;i<4;i++){const a=i*Math.PI/2;mark(PT(70*Math.cos(Math.PI/12)+.25,a,bd?112:150),[Math.cos(a),0,Math.sin(a)],26);}
 // the blocks of works
 const MODS=[];
 const band=(y0,y1,rc,n,hm,hM,dm,dM,wm,wM)=>{for(let i=0;i<n;i++){const a=(i+rr(-.3,.3))/n*TAU+rr(0,.2),h=rr(hm,hM),dep=rr(dm,dM);
   let yb=rr(y0,y1-h);
   for(const ga of GALA)if(Math.abs(Math.atan2(Math.sin(a-ga),Math.cos(a-ga)))<.25&&yb<-96&&yb+h>-130)yb=-96;
   MODS.push({a,yb,h,dep,w:rr(wm,wM),rc,metal:rng()<.3,gone:dd&&rng()<(bd?.7:.3),col:rng()<.45});}};
 band(-214,-48,78,9,26,58,14,26,26,44);band(-214,-48,78,6,18,36,26,40,20,30);
 band(22,200,70,13,24,64,14,30,24,42);band(22,200,70,7,16,34,30,44,18,28);
 band(220,378,54,9,20,48,12,24,18,34);band(396,dd?440:462,40,5,10,24,8,14,12,20);
 if(bd)for(const M of MODS)if(M.yb+M.h>146)M.gone=true;
 for(const M of MODS){const rm=M.rc+M.dep/2-3,cx=rm*Math.cos(M.a),cz=rm*Math.sin(M.a);
  if(M.gone){if(M.yb>-200&&!(bd&&M.yb>150))heap(...PT(M.rc+M.dep*.6,M.a,0).slice(0,1),bd||M.yb<0?-222:M.yb<210?-.5:210,PT(M.rc+M.dep*.6,M.a,0)[2],8,6,3);continue;}
  BOX(M.metal?'METAL':'PANEL','ROOF',cx,M.yb,cz,M.dep,M.h,M.w,M.a,'SHADE');
  const top=M.yb+M.h,ro=M.rc+M.dep-3;
  for(let v=0;v<2;v++){const o=rr(-M.w*.35,M.w*.35);put('hbBox',PO(ro-rr(3,M.dep*.6),M.a,o,top+1.2),qEuler(0,-M.a,0),[rr(2,5),2.4,rr(2,5)],steel());}
  pipe(PO(ro+.9,M.a,M.w*.3,M.yb+1),PO(ro+.9,M.a,M.w*.3,top),.7,PIPEC);
  if(M.col&&M.rc>=54&&M.rc<=70){const r=rr(4,8),hh=dd&&rng()<.4?rr(10,30):rr(30,90),px=PO(M.rc+M.dep*.55,M.a,rr(-M.w*.2,M.w*.2),0);
   NG('METAL',px[0],px[2],10,0,top,top+hh,r,r*.92);if(!(dd&&hh<30))ANN('ROOF',px[0],top+hh,px[2],0,r*.92,10);
   for(let y=top+12;y<top+hh-4;y+=18)put('hbRing',[px[0],y,px[2]],qEuler(Math.PI/2,0,0),r+1.2,steel());}
  if(dd&&!bd&&M.yb<-20&&rng()<.55)for(let n=0;n<3;n++){const o=rr(-M.w*.4,M.w*.4);put('hbAI',PO(ro+.25,M.a,o,rr(M.yb+3,top-3)),qEuler(0,-M.a,0),[.3,.6,rr(3,7)]);}}
 // cold slits low on the core itself: the works are alive
 if(dd&&!bd)for(let i=0;i<34;i++){const a=ROT12+(Math.floor(rng()*12)+.5)/12*TAU;put('hbAI',PT(78*Math.cos(Math.PI/12)+.3,a,rr(-215,-50)),qEuler(0,-a,0),[.3,.7,rr(5,14)]);}
 // the stacks
 for(let k=0;k<4;k++){const a=(45+90*k)*D2R,c=PT(52,a,0);
  if(bd){
   // all four came down with the top of the core: lying on the benches, broken in two
   const fa=a+rr(-.15,.15),m=rr(.45,.6);
   BEAM('CONC',PT(118,fa,-214),PT(118+212*m,fa+.03,-214+132*m),15,15);
   BEAM('CONC',PT(118+212*m+10,fa+.05,-214+132*m+4),PT(330,fa+.07,-82),13,13);
   heap(...PT(118+212*m+5,fa+.04,0).slice(0,1),-214+132*m,PT(118+212*m+5,fa+.04,0)[2],14,10,4);continue;}
  if(dd&&k===3){
   // it fell outward, across the benches to the rim
   const fa=a+.02;BEAM('CONC',PT(236,fa,-148),PT(418,fa+.1,-2),15,15);heap(...PT(240,fa,0).slice(0,1),-150,PT(240,fa,0)[2],16,14,4);
   heap(c[0],390,c[2],9,8,3);continue;}
  const top=dd&&k===1?466:600;
  NG('CONC',c[0],c[2],14,0,390,top-(top===600?22:0),8.6,6.8);
  if(top===600){NG('SHADE',c[0],c[2],14,0,578,600,7,6.8);ANN('VOID',c[0],599,c[2],0,6.6,14);}
  for(let y=420;y<top-10;y+=40)put('hbRing',[c[0],y,c[2]],qEuler(Math.PI/2,0,0),8.6-(y-390)/210*1.8+.6,steel());
  if(!dd||k===0)smoke(c[0],600,c[2],dd?9:12,7);}
 // buttress legs from the second ledge to the core
 for(const a of LEGA){if(bd&&Math.round(a/D2R)%120){BEAM('CONC',PT(244,a,-147),PT(170,a+.02,-112),14,12);heap(...PT(150,a,0).slice(0,1),-200,PT(150,a,0)[2],16,12,4);
   BOX('CONC','DECK',...PT(246,a,0).filter((v,j)=>j===0),-150,PT(246,a,0)[2],22,8,26,a);continue;}
  BEAM('CONC',PT(244,a,-147),PT(82,a,-52),14,12);BOX('CONC','DECK',...PT(246,a,0).filter((v,j)=>j===0),-150,PT(246,a,0)[2],22,8,26,a);}
 // the low galleries to the third ledge
 for(const a of GALA){if(bd&&a===GALA[1]){BEAM('METAL',PT(80,a,-218),PT(262,a+.02,-122),12,10);heap(...PT(110,a,0).slice(0,1),-222,PT(110,a,0)[2],14,10,4);
   BOX('PANEL',null,...PT(277,a,0).filter((v,j)=>j===0),-120,PT(277,a,0)[2],18,9,26,a);continue;}
  BEAM('METAL',PT(78,a,-113),PT(270,a,-113),12,10);
  BOX('PANEL','ROOF',...PT(277,a,0).filter((v,j)=>j===0),-120,PT(277,a,0)[2],18,20,26,a);}
 // the bridges: a deck on a deep truss from the core to the gatehouses on the collar
 for(let k=0;k<6;k++){const a=BRA[k],fell=dd&&(k===2||bd&&k!==4),patchy=dd&&(k===5||bd&&k===4);
  const span=(r0,r1)=>{BEAM('METAL',PT(r0,a,12),PT(r1,a,12),22,4);
   for(let r=r0;r<r1-1;r+=20){const r2=Math.min(r1,r+20);if(!(patchy&&r>190&&r<300))FLAT('DECK',[PO(r,a,-10,14.06),PO(r2,a,-10,14.06),PO(r2,a,10,14.06),PO(r,a,10,14.06)]);}
   for(const o of [-10,10]){BEAM('METAL',PO(r0+8,a,o,-12),PO(r1-8,a,o,-12),3,3);
    for(let r=r0+8;r<r1-8;r+=20){const c=steel();strut(PO(r,a,o,-12),PO(r,a,o,10),1.6,c);if(r+20<r1-8)strut(PO(r,a,o,-12),PO(r+20,a,o,10),1.4,c);}
    for(let r=r0;r<r1-1;r+=20)put('hbBox',PO(r+10,a,o*1.02,15),qEuler(0,-a,0),[20,1.2,.3],steel());}
   pipe(PO(r0,a,12.5,6),PO(r1,a,12.5,6),1.3,PIPEC);pipe(PO(r0,a,12.5,2.5),PO(r1,a,12.5,2.5),1,PIPEC);
   if(!dd)for(let r=r0+15;r<r1;r+=30){lamp(...PO(r,a,-9.5,0).slice(0,1),14,PO(r,a,-9.5,0)[2],5);for(let n=0;n<2;n++)person(...PO(r+rr(-8,8),a,rr(-7,7),0).slice(0,1),14.1,PO(r,a,rr(-7,7),0)[2]);}};
  if(fell){span(67,112);span(384,RP-12);
   BEAM('METAL',PT(150,a+.02,-232),PT(262,a+.05,-142),22,6);BEAM('METAL',PT(292,a-.03,-114),PT(372,a-.01,-27),22,6);
   heap(...PT(150,a,0).slice(0,1),-DP,PT(150,a,0)[2],18,16,4);heap(...PT(296,a,0).slice(0,1),-120,PT(296,a,0)[2],14,12,3.5);}
  else span(67,RP-12);
  // the gatehouse; burnt, every other one fell in
  if(bd&&k%2){heap(...PT(RP+12,a,0).slice(0,1),0,PT(RP+12,a,0)[2],30,30,6);put('hbCyl',PT(RP+30,a+.03,1),qEuler(0,-a,Math.PI/2),[1,16,1],steel());continue;}
  const gc=PT(RP+12,a,0);BOX('PANEL','ROOF',gc[0],0,gc[2],48,44,38,a);
  Q('VOID',[PO(RP-12.1,a,-9,0),PO(RP-12.1,a,9,0),PO(RP-12.1,a,9,14),PO(RP-12.1,a,-9,14)],[[0,0],[1,0],[1,1],[0,1]]);
  put('hbCyl',PT(RP+12,a,52),null,[1,16,1],steel());mark(PT(RP+36.25,a,30),[Math.cos(a),0,Math.sin(a)],13);}
 // the collar: twenty-four curved blocks round the rim, a slot between each pair
 for(let b=0;b<24;b++){const a0=b/24*TAU+.6*D2R,a1=(b+1)/24*TAU-.6*D2R,am=(a0+a1)/2,hh=b%3===1?34:24;
  if(dd&&rng()<(bd?.6:.22)){heap(...PT(RP+12,am,0).slice(0,1),0,PT(RP+12,am,0)[2],26,26,5);continue;}
  const n=6;let uo=0,ui=0;
  for(let s=0;s<n;s++){const t0=a0+(a1-a0)*s/n,t1=a0+(a1-a0)*(s+1)/n;
   uo=WALL('PANEL',PT(RP+30,t0,0),PT(RP+30,t1,0),0,hh,uo);ui=WALL('PANEL',PT(RP-4,t0,0),PT(RP-4,t1,0),0,hh,ui);
   FLAT('DECK',[PT(RP-4,t0,hh),PT(RP+30,t0,hh),PT(RP+30,t1,hh),PT(RP-4,t1,hh)]);}
  WALL('PANEL',PT(RP-4,a0,0),PT(RP+30,a0,0),0,hh);WALL('PANEL',PT(RP-4,a1,0),PT(RP+30,a1,0),0,hh);
  for(let v=0;v<3;v++)put('hbBox',PT(RP+rr(2,24),am+rr(-.08,.08),hh+1.5),qEuler(0,-am,0),[rr(4,9),3,rr(4,8)],steel());
  if(!dd)for(let v=0;v<3;v++)person(...PT(RP+rr(0,26),am+rr(-.1,.1),0).slice(0,1),hh,PT(RP+rr(0,26),am+rr(-.1,.1),0)[2]);
  drift(...PT(RP+36,am,0).slice(0,1),0,PT(RP+36,am,0)[2],rr(22,40),rr(8,14),rr(3,7),am+Math.PI/2);}
 }
 // the ring road
 ANN('ROAD',0,.5,0,500,516,160);
 if(!dd)for(let i=0;i<40;i++){const a=i/40*TAU;lamp(...PT(520,a,0).slice(0,1),0,PT(520,a,0)[2],9);}
 if(!dd)for(let i=0;i<10;i++){const a=rng()*TAU;truck(...PT(508,a,0).slice(0,1),.35,PT(508,a,0)[2],a+Math.PI/2);}
 if(bd)for(let i=0;i<7;i++){const a=rng()*TAU;husk(...PT(508,a,0).slice(0,1),.35,PT(508,a,0)[2],a+Math.PI/2+rr(-.4,.4),rng()<.4);}
 const RAYS=[];   // the roads laid, for the robot hamlets' ground rule and their feeder roads
 const ROADRAY=(th,r0,r1,w)=>{RAYS.push({th,r0,r1,w,road:1});for(let r=r0;r<r1-1;r+=24){const r2=Math.min(r1,r+24);
  FLAT('ROAD',[PO(r,th,-w/2,.5),PO(r2,th,-w/2,.5),PO(r2,th,w/2,.5),PO(r,th,w/2,.5)]);}};

 // ============================================================ EAST: THE CONVEYOR GALLERY AND THE CONCENTRATOR
 {const a=AR.gal,g0=470,g1=1480,gy0=26,gy1=42,GAP=bd?[3,4,9,10,15,22,27]:dd?[9,10,22]:[];
  const yAt=r=>lerp(gy0,gy1,(r-g0)/(g1-g0));
  ROADRAY(a+.05,516,1530,12);
  for(let r=g0+16,i=0;r<g1;r+=32,i++){const y=yAt(r)-4.5,c=steel();
   for(const o of [-6,6])put('hbBox',PO(r,a,o,y/2),null,[1.6,y,1.6],c);
   put('hbBox',PO(r,a,0,y-.6),qEuler(0,-a,0),[1.6,1.2,14],c);
   drift(...PO(r,a,0,0).slice(0,1),0,PO(r,a,0,0)[2],rr(6,12),rr(5,8),rr(1,2.5),a);}
  for(let i=0;(g0+i*32)<g1;i++){const r0=g0+i*32,r1=Math.min(g1,r0+32);
   if(GAP.indexOf(i)>=0){if(i===GAP[0]||bd&&GAP.indexOf(i-1)<0){BEAM('METAL',PO(r0+4,a,3,3.5),PO(r0+60,a,-7,9),10,9);heap(...PO(r0+30,a,0,0).slice(0,1),0,PO(r0+30,a,0,0)[2],26,18,3);}continue;}
   BEAM('METAL',PT(r0,a,yAt(r0)),PT(r1,a,yAt(r1)),10,9);}
  // the concentrator
  const C0=PT(1500,a,0);BOX('METAL','ROOF',C0[0],0,C0[2],40,78,40,a);
  for(let v=0;v<3;v++)put('hbBox',PT(1500+rr(-12,12),a+rr(-.008,.008),79.2),null,[rr(3,6),3,rr(3,6)],steel());
  mark(PT(1479.7,a,60),[-1,0,0],18);
  const M0=PT(1620,a,0);BOX('PANEL',bd?null:'ROOF',M0[0],0,M0[2],160,44,90,a);
  if(bd){heap(M0[0],0,M0[2],60,40,6);for(let v=0;v<5;v++)BEAM('METAL',PO(1620+rr(-70,70),a,rr(-40,40),rr(0,4)),PO(1620+rr(-70,70),a,rr(-40,40),rr(10,40)),2,2);}
  if(!dd){const M1=PT(1640,a,0);BOX('PANEL','ROOF',M1[0],44,M1[2],110,18,60,a);}else heap(...PT(1640,a,0).slice(0,1),44,PT(1640,a,0)[2],40,20,4);
  for(let i=0;i<5;i++){const c=PO(1560+i*28,a,60,0);BOX('METAL','ROOF',c[0],0,c[2],24,18+i*4,30,a);}
  for(let i=0;i<4;i++){const c=PO(1560+i*48,a,-78,0);NG('CONC',c[0],c[2],28,0,-.5,7,19,19);
   ANN(dd?'LEDGE':'SLURRY',c[0],6.2,c[2],0,18.6,28);put('hbRing',[c[0],7.2,c[2]],qEuler(Math.PI/2,0,0),19.4,steel());
   put('hbBox',[c[0],8,c[2]],null,[1.2,1.2,38],steel());
   if(i)pipe(PO(1560+(i-1)*48+19,a,-78,2),PO(1560+i*48-19,a,-78,2),1.1,PIPEC);}
  for(let i=0;i<3;i++){const c=PO(1730,a,-30+i*24,0),hh=dd&&(i===1||bd)?(bd?[14,22,30][i]:22):48;NG('CONC',c[0],c[2],16,0,-.5,hh,9.5,9.5);
   if(hh===48)LG('CONC',lathe({rFn:y=>9.5*(1-y/6)+.01,H:6,nu:16,nv:2}),c[0],48,c[2]);else heap(c[0],0,c[2],14,10,3);}
  for(let v=0;v<6;v++)drift(...PO(1620+rr(-70,70),a,rr(-1,1)>0?47:-47,0).slice(0,1),0,PO(1620,a,47,0)[2]*(rng()<.5?1:-1),rr(20,40),rr(6,12),rr(2,6),a);
  if(!dd)for(let v=0;v<10;v++)person(...PO(1530+rr(0,180),a,rr(-1,1)>0?52:-52,0).slice(0,1),0,PO(1600,a,52,0)[2]);
  REGISTER({name:NM+' — the conveyor gallery',x:PT(980,a,0)[0],z:PT(980,a,0)[2],y:Y0,r:480,h:50});
  REGISTER({name:NM+' — the concentrator ('+ST+')',x:PT(1630,a,0)[0],z:PT(1630,a,0)[2],y:Y0,r:140,h:82});}

 // ============================================================ NORTH-EAST: THE PIPELINE AND THE TANK FARM
 if(!MN){const a=AR.pipe,p0=470,p1=1340;
  ROADRAY(a-.035,516,1330,10);
  for(let r=p0+12,i=0;r<p1;r+=24,i++){const c=steel();
   put('hbBox',PT(r,a,3.2),null,[1.2,6.4,1.2],c);put('hbBox',PT(r,a,6.6),qEuler(0,-a,0),[1,.8,9],c);
   if(dd&&rng()<(bd?.5:.14)){if(rng()<.5)pipe(PO(r+3,a,rr(-6,6),.8),PO(r+22,a,rr(-9,9),.8),1.1,PIPEC);continue;}
   for(const o of [-2.6,0,2.6])pipe(PO(r,a,o,7.9),PO(r+24,a,o,7.9),1.05,PIPEC);}
  const TF=1450,TFc=PT(TF,a,0);
  for(let i=0;i<6;i++){const c=PO(TF-50+(i%3)*50,a,i<3?-30:30,0),holed=dd&&(i===1||i===5||bd);
   if(holed)LG('TANK',lathe({rFn:()=>18,H:24,nu:28,nv:6,hole:holeFn(.85,12111+i,null,1.2)}),c[0],0,c[2]);
   else{NG('TANK',c[0],c[2],28,0,0,24,18,18);LG('ROOF',lathe({rFn:y=>18*(1-y/3.5)+.01,H:3.5,nu:28,nv:2}),c[0],24,c[2]);}
   pipe([c[0],1.5,c[2]],PO(TF-80,a,0,1.5),.8,PIPEC);}
  for(let i=0;i<2;i++){const c=PO(TF+60,a,i?-34:34,0),c2=pale();
   if(bd&&i){put('hbBall',[c[0]+9,11,c[2]+5],null,13,c2);heap(c[0],0,c[2],16,10,3);continue;}
   put('hbBall',[c[0],20,c[2]],null,13,c2);
   for(let l=0;l<6;l++){const t=l/6*TAU;put('hbBox',[c[0]+Math.cos(t)*10,6,c[2]+Math.sin(t)*10],null,[1.4,12,1.4],steel());}}
  {const hw=96,hd=62;let u=0;const C=(x,z)=>PO(TF+x,a,z,0),cs=[C(-hw,-hd),C(hw,-hd),C(hw,hd),C(-hw,hd)];
   for(let i=0;i<4;i++){u=WALL('CONC',cs[i],cs[(i+1)%4],-.5,2.2,u);}}
  for(let v=0;v<5;v++)drift(...PO(TF+rr(-80,80),a,rr(-50,50),0).slice(0,1),0,PO(TF+rr(-80,80),a,rr(-50,50),0)[2],rr(14,30),rr(6,12),rr(2,4),a);
  if(!dd)for(let v=0;v<5;v++)truck(...PO(TF-110,a,rr(-20,20),0).slice(0,1),0,PO(TF-110,a,rr(-20,20),0)[2],a);
  REGISTER({name:NM+' — the pipeline',x:PT(900,a,0)[0],z:PT(900,a,0)[2],y:Y0,r:440,h:14});
  REGISTER({name:NM+' — the tank farm ('+ST+')',x:TFc[0],z:TFc[2],y:Y0,r:110,h:36});}

 // ============================================================ SOUTH-EAST: THE TRENCH AND THE DOMES
 if(!MN){const a=AR.trench;
  let u1=0,u2=0;
  for(let r=TR0;r<TR1-1;r+=24){const r2=Math.min(TR1,r+24);
   u1=WALL('CLAD',PO(r,a,-TRW,0),PO(r2,a,-TRW,0),-TRD,0,u1);u2=WALL('CLAD',PO(r,a,TRW,0),PO(r2,a,TRW,0),-TRD,0,u2);
   FLAT('ROAD',[PO(r,a,-TRW,-TRD),PO(r2,a,-TRW,-TRD),PO(r2,a,TRW,-TRD),PO(r,a,TRW,-TRD)]);
   for(const s of [-1,1])FLAT('CONC',[PO(r,a,s*TRW,.3),PO(r2,a,s*TRW,.3),PO(r2,a,s*52,.3),PO(r,a,s*52,.3)]);
   if(!dd)for(const o of [-4,4])put('hbBox',PO(r+12,a,o,-TRD+.3),qEuler(0,-a,0),[24,.4,.5],steel());}
  for(const rr0 of [TR0,TR1])WALL('CLAD',PO(rr0,a,-TRW,0),PO(rr0,a,TRW,0),-TRD,0);
  Q('VOID',[PO(TR0+.1,a,-8,-TRD),PO(TR0+.1,a,8,-TRD),PO(TR0+.1,a,8,-TRD+12),PO(TR0+.1,a,-8,-TRD+12)],[[0,0],[1,0],[1,1],[0,1]]);
  FLAT('CONC',[PO(TR1,a,-52,.3),PO(TR1+46,a,-52,.3),PO(TR1+46,a,52,.3),PO(TR1,a,52,.3)]);
  FLAT('CONC',[PO(TR0-8,a,-52,.3),PO(TR0,a,-52,.3),PO(TR0,a,52,.3),PO(TR0-8,a,52,.3)]);
  const pd=[-Math.sin(a),0,Math.cos(a)];
  for(let r=TR0+30;r<TR1;r+=48){const c=steel();
   if(dd&&rng()<(bd?.65:.3)){put('hbBox',PO(r+rr(-6,6),a,rr(-8,8),-TRD+2),qFacing([pd[0]+rr(-.5,.5),.12,pd[2]+rr(-.5,.5)]),[2,2.6,46],c);continue;}
   put('hbBox',PO(r,a,0,1.6),qFacing(pd),[2,2.6,54],c);}
  if(!dd)for(let i=0;i<6;i++){const r=TR0+80+i*140;for(let k=0;k<3;k++)put('hbBox',PO(r+k*7,a,4,-TRD+2),qEuler(0,-a,0),[6,3,4],new THREE.Color().setHSL(.07,.3,.32));}
  else for(let i=0;i<9;i++)drift(...PO(TR0+60+i*100+rr(-20,20),a,rr(-10,10),0).slice(0,1),-TRD,PO(TR0+60+i*100,a,rr(-10,10),0)[2],rr(18,36),rr(10,16),rr(2,6),a);
  // the domes
  const DC=PT(1570,a,0),cx=DC[0],cz=DC[2];
  NG('CONC',cx,cz,40,0,-.5,2.5,112,112);ANN('DECK',cx,2.5,cz,0,112,40);
  NG('PANEL',cx,cz,32,0,2.5,14,44,44);
  LG('DOME',lathe({rFn:y=>44*Math.sqrt(Math.max(0,1-Math.pow(y/40,2)))+.01,H:40,nu:40,nv:14,hole:dd?holeFn(bd?.35:.7,12121,null,1.4):null}),cx,14,cz);
  if(dd)LG('SHADE',lathe({rFn:y=>42*Math.sqrt(Math.max(0,1-Math.pow(y/38,2)))+.01,H:38,nu:20,nv:6}),cx,14,cz);
  for(let i=0;i<12;i++){const t=i/12*TAU;put('hbBox',[cx+Math.cos(t)*44.6,8,cz+Math.sin(t)*44.6],qEuler(0,-t,0),[1.4,12,2],pale());}
  put('hbCyl',[cx,70,cz],null,[1,24,1],steel());
  for(let k=0;k<4;k++){const t=a+(45+90*k)*D2R,c=[cx+Math.cos(t)*80,cz+Math.sin(t)*80];
   NG('PANEL',c[0],c[1],20,0,2.5,8.5,13,13);
   LG('DOME',lathe({rFn:y=>13*Math.sqrt(Math.max(0,1-Math.pow(y/12,2)))+.01,H:12,nu:20,nv:6,hole:dd&&(k===2||bd)?holeFn(.9,12125+(bd?k:0),null,2):null}),c[0],8.5,c[1]);}
  for(let i=0;i<14;i++){const t=(i+.5)/14*TAU;if(Math.abs(Math.atan2(Math.sin(t-a-Math.PI),Math.cos(t-a-Math.PI)))<.3)continue;
   put('hbBox',[cx+Math.cos(t)*104,2.5+3.5,cz+Math.sin(t)*104],qEuler(rr(-.05,.05)*dd,-t,0),[2.2,7,4.4],new THREE.Color().setHSL(.08,.08,.22));}
  for(let v=0;v<6;v++){const t=rng()*TAU;drift(cx+Math.cos(t)*116,0,cz+Math.sin(t)*116,rr(20,34),rr(8,12),rr(2,4),t+Math.PI/2);}
  REGISTER({name:NM+' — the trench',x:PT(940,a,0)[0],z:PT(940,a,0)[2],y:Y0-TRD,r:480,h:TRD+6});
  REGISTER({name:NM+' — the domes ('+ST+')',x:cx,z:cz,y:Y0,r:114,h:60});}

 // ============================================================ SOUTH: THE ROAD TO THE PORTAL
 {const a=AR.portal;ROADRAY(a,516,PORT,16);
  for(let r=PORT-300;r<PORT;r+=20){const nh=nat(...P2(r+10,a));if(nh<2)continue;
   for(const s of [-1,1]){const c=PO(r+10,a,s*20,0);BOX('CLAD','CONC',c[0],-.5,c[2],20,nh+2.5,3,a);}}
  const pc=PT(PORT+8,a,0);BOX('CONC','CONC',pc[0],-.5,pc[2],18,52,90,a);
  Q('VOID',[PO(PORT-1.05,a,-19,0),PO(PORT-1.05,a,19,0),PO(PORT-1.05,a,19,32),PO(PORT-1.05,a,-19,32)],[[0,0],[1,0],[1,1],[0,1]]);
  for(const s of [-1,1])put('hbBox',PO(PORT-2,a,s*20.5,16.5),null,[3,33,3],pale());
  put('hbBox',PO(PORT-2,a,0,33.5),qEuler(0,-a,0),[3,3,44],pale());
  mark(PT(PORT-1.25,a,43),[-Math.cos(a),0,-Math.sin(a)],15);
  if(dd&&!bd&&typeof KratorMechs!=='undefined'&&KratorMechs.has('st_harpooner'))[['st_harpooner',-7,6],['st_blade',6,14]].forEach((m,i)=>{
   const p=PO(PORT-m[2],a,m[1],0),g=KratorMechs.build(m[0],{seed:12190+i});g.position.set(p[0],p[1],p[2]);
   g.rotation.y=Math.atan2(-Math.cos(a),-Math.sin(a))+(i?.4:-.2);KratorMechs.lights(g,true);G.add(g);});
  if(bd){heap(...PO(PORT-14,a,0,0).slice(0,1),0,PO(PORT-14,a,0,0)[2],22,30,5);husk(...PO(PORT-60,a,-4,0).slice(0,1),.5,PO(PORT-60,a,-4,0)[2],a+.3,true);}
  if(dd){heap(...PO(PORT-30,a,-8,0).slice(0,1),0,PO(PORT-30,a,-8,0)[2],18,14,3);for(let v=0;v<4;v++)drift(...PO(PORT-rr(40,250),a,rr(-12,12),0).slice(0,1),0,PO(PORT-120,a,rr(-12,12),0)[2],rr(20,40),rr(8,14),rr(2,5),a);}
  else for(let r=560;r<PORT-20;r+=60)lamp(...PO(r,a,9,0).slice(0,1),0,PO(r,a,9,0)[2],9);
  REGISTER({name:NM+(bd?' — the Line\'s tunnel portal (burnt out)':' — the tunnel portal'),x:pc[0],z:pc[2],y:Y0,r:60,h:56});}

 // ============================================================ WEST: THE ROAD TO STAIR
 // The roads draft's other way out (510 km, no tunnel): due west along the valley floor, a mile post at the edge
 // of the works.
 {const a=AR.stair;ROADRAY(a,516,1690,14);
  for(let r=600;r<1690;r+=90)put('hbBox',PO(r,a,9,.9),null,[.4,1.8,.4],pale());
  const mp=PO(1660,a,-10,0);put('hbBox',[mp[0],3,mp[2]],qEuler(0,-a,0),[1.2,6,2.4],pale());mark(PO(1660,a,-10,4.6),[-Math.cos(a),0,-Math.sin(a)].map(v=>v),2);
  REGISTER({name:NM+' — '+(opt.west||'the road west, to Stair'),x:PT(1100,a,0)[0],z:PT(1100,a,0)[2],y:Y0,r:600,h:8});}

 // ============================================================ WEST: THE HANGARS
 // Three barrel vaults on an apron, their doors to the pit. Ruined, the middle vault is open to the sky, and on
 // the apron stand rows of small white hulls on two legs, all facing the pit.
 const HG=[];
 if(!MN){const a=AR.hangar,rc=1080,L=150,W=40,RI=24,NP=12;
  ROADRAY(a,516,930,14);
  FLAT('CONC',[PO(930,a,-96,.2),PO(1005,a,-96,.2),PO(1005,a,96,.2),PO(930,a,96,.2)]);
  for(let hI=0;hI<3;hI++){const o=(hI-1)*56,open=dd&&(hI===1||bd),hf=open?holeFn(.9,12131+(bd?hI:0),null,1.5):null;
   const prof=j=>{const f=Math.PI*j/NP;return[-W/2*Math.cos(f),RI*Math.sin(f)];};
   for(let s=0;s<10;s++){const ra=rc-L/2+s*L/10,rb=ra+L/10;
    for(let j=0;j<NP;j++){if(hf&&hf(j/NP,s*15))continue;const p=prof(j),q=prof(j+1),t=TILE.METAL;
     const sg=Math.hypot(q[0]-p[0],q[1]-p[1]),v0=j*sg/t;
     Q('METAL',[PO(ra,a,o+p[0],p[1]),PO(rb,a,o+p[0],p[1]),PO(rb,a,o+q[0],q[1]),PO(ra,a,o+q[0],q[1])],[[ra/t,v0],[rb/t,v0],[rb/t,v0+sg/t],[ra/t,v0+sg/t]]);}}
   for(const re of [rc-L/2,rc+L/2]){for(let j=0;j<NP/2;j++){const p=prof(j),q=prof(j+1),pp=prof(NP-j),qq=prof(NP-j-1);
     WALL('PANEL',PO(re,a,o+p[0],0),PO(re,a,o+q[0],0),0,q[1]);WALL('PANEL',PO(re,a,o+qq[0],0),PO(re,a,o+pp[0],0),0,qq[1]);}}
   Q('VOID',[PO(rc-L/2-.15,a,o-14,0),PO(rc-L/2-.15,a,o+14,0),PO(rc-L/2-.15,a,o+14,18),PO(rc-L/2-.15,a,o-14,18)],[[0,0],[1,0],[1,1],[0,1]]);
   mark(PO(rc-L/2-.3,a,o,20.6),[-Math.cos(a),0,-Math.sin(a)],5);
   for(let s=0;s<=10;s++){const r=rc-L/2+s*L/10;put('hbBox',PO(r,a,o+W/2+.5,1.5),qEuler(0,-a,0),[1.2,3,1.2],pale());}
   if(open)heap(...PO(rc,a,o,0).slice(0,1),0,PO(rc,a,o,0)[2],22,24,4);
   HG.push(PO(rc,a,o,0));
   drift(...PO(rc,a,o+W/2+4,0).slice(0,1),0,PO(rc,a,o+W/2+4,0)[2],rr(40,70),rr(8,12),rr(3,6),a);}
  if(!dd){for(let v=0;v<4;v++)truck(...PO(rr(945,990),a,rr(-80,80),0).slice(0,1),.2,PO(970,a,rr(-80,80),0)[2],a+Math.PI/2);
   for(let v=0;v<14;v++)person(...PO(rr(940,1000),a,rr(-90,90),0).slice(0,1),.2,PO(970,a,rr(-90,90),0)[2]);}
  else if(bd){
   // burnt: the ranks broke and burnt where they stood; hulls toppled, charred, a few gone altogether
   for(let row=0;row<4;row++)for(let col=0;col<7;col++){if(rng()<.3)continue;
    const p=PO(948+row*14+rr(-3,3),a,(col-3)*11+(row%2)*3+rr(-3,3),0);hulk(p[0],.2,p[2]);}}
  else if(typeof KratorMechs!=='undefined'&&KratorMechs.has('st_blade')&&KratorMechs.has('st_harpooner')){
   // THE STALKERS (kits/mechs, culture stalker; the bundle is 8ap9-mechs-bundle.js, build.py MECH_TARGETS): six
   // triads, a harpooner and two blades, in three ranks before the doors, standing, eyes lit, all facing the pit
   let n=0;for(let row=0;row<3;row++)for(let col=0;col<6;col++){const o=(col-2.5)*13+(row%2)*4,r0=950+row*16;
    for(let m=0;m<3;m++){const kind=m===0?'st_harpooner':'st_blade',p=PO(r0+(m?3.5:0),a,o+(m?(m===1?-2.6:2.6):0),.2);
     const g=KratorMechs.build(kind,{seed:12150+n++});g.position.set(p[0],p[1],p[2]);g.rotation.y=Math.atan2(-Math.cos(a),-Math.sin(a));
     KratorMechs.lights(g,true);g.traverse(c=>{c.userData.inspectLabel=(kind==='st_blade'?'Blade':'Harpooner')+' Stalker';});G.add(g);}}}
  else{const face=qFacing([-Math.cos(a),0,-Math.sin(a)]),hull=new THREE.Color(0xeceae4);
   for(let row=0;row<4;row++)for(let col=0;col<7;col++){const p=PO(948+row*14,a,(col-3)*11+(row%2)*3,0);
    const lean=face.clone().multiply(qEuler(.22,0,0)),o=(col-3)*11+(row%2)*3,r0=948+row*14;
    put('hbPod',[p[0],1.75,p[2]],lean,[.42,.5,1.05],hull);
    put('hbPod',PO(r0-1.05,a,o,1.98),face,[.26,.2,.3],hull);put('hbBox',PO(r0-1.3,a,o,1.98),face,[.36,.07,.06],new THREE.Color(0x15181c));
    for(const sd of [-.3,.3]){put('hbBox',PO(r0+.25,a,o+sd,.75),qEuler(0,0,sd*.25),[.13,1.5,.13],new THREE.Color(0xa8a49a));
     put('hbBox',PO(r0-.7,a,o+sd*1.5,1.45),face.clone().multiply(qEuler(.5,0,0)),[.06,.06,.9],new THREE.Color(0x9a968c));}}}
  REGISTER({name:NM+' — the hangars ('+ST+')',x:PT(1060,a,0)[0],z:PT(1060,a,0)[2],y:Y0,r:150,h:30});}

 // ============================================================ NORTH-WEST: THE MINE, THE DUMP AND THE POND
 {const a=AR.mine;ROADRAY(a,516,790,12);
  for(const s of [-1,1]){const t=a+s*.05,c=PT(830,t,0),c2=steel();
   const C=(o1,o2,y,sz)=>PO(830+o1*sz,t,o2*sz,y);
   if(bd&&s>0){
    // burnt: it came down across its own winder house
    for(const o2 of [-1,1])BEAM('METAL',C(-1,o2,0,11),PO(830+60,t,o2*6,1.5),2.4,2.4);
    BOX('PANEL',null,c[0],0,c[2],30,8,30,t);heap(c[0],0,c[2],20,16,4);
    put('hbRing',PO(888,t,0,1),qEuler(0,-t,0),7,c2);
    const w=PT(880,t,0);BOX('PANEL',null,w[0],0,w[2],26,9,22,t);continue;}
   for(const o1 of [-1,1])for(const o2 of [-1,1])BEAM('METAL',C(o1,o2,0,11),C(o1,o2,62,4),2.4,2.4);
   BEAM('METAL',C(1,0,62,4),C(1,0,0,40),3,3);
   BOX('METAL','DECK',c[0],56,c[2],10,2,10,t);
   for(const o of [-2.4,2.4])put('hbRing',PO(830,t,o,66),qFacing([-Math.sin(t),0,Math.cos(t)]),7,c2);
   const w=PT(880,t,0);BOX('PANEL','ROOF',w[0],0,w[2],26,16,22,t);BOX('PANEL','ROOF',c[0],0,c[2],30,14,30,t);
   drift(...PT(845,t,0).slice(0,1),0,PT(845,t,0)[2],rr(16,30),rr(8,12),rr(2,4),t);}
  if(!dd)for(let v=0;v<4;v++){const t=rng()*TAU,r=rr(40,150);truck(DUMP[0]+Math.cos(t)*r,H(DUMP[0]+Math.cos(t)*r,DUMP[1]+Math.sin(t)*r)+.3,DUMP[1]+Math.sin(t)*r,t+Math.PI/2,true);}
  if(bd)for(let v=0;v<3;v++){const t=rng()*TAU,r=rr(40,150);husk(DUMP[0]+Math.cos(t)*r,H(DUMP[0]+Math.cos(t)*r,DUMP[1]+Math.sin(t)*r)+.3,DUMP[1]+Math.sin(t)*r,t+Math.PI/2,true);}
  if(dd)for(let v=0;v<3;v++){const t=rng()*TAU,r=rr(60,170);rubble(DUMP[0]+Math.cos(t)*r,H(DUMP[0]+Math.cos(t)*r,DUMP[1]+Math.sin(t)*r),DUMP[1]+Math.sin(t)*r,4);}
  ANN('SLURRY',POND[0],-2.5,POND[1],0,212,64);
  for(let v=0;v<6;v++){const t=v/6*TAU;put('hbBox',[POND[0]+Math.cos(t)*222,.5,POND[1]+Math.sin(t)*222],null,[2,1.4,2],steel());}
  pipe([POND[0]+Math.cos(1.2)*222,1,POND[1]+Math.sin(1.2)*222],PO(470,-120*D2R,0,1),.9,PIPEC);
  REGISTER({name:NM+' — the headframes ('+ST+')',x:PT(840,a,0)[0],z:PT(840,a,0)[2],y:Y0,r:110,h:72});
  REGISTER({name:NM+' — the waste dump',x:DUMP[0],z:DUMP[1],y:Y0,r:230,h:52});
  REGISTER({name:NM+' — the tailings pond',x:POND[0],z:POND[1],y:Y0-5,r:235,h:10});}

 // ============================================================ THE MINES: HEADFRAMES ROUND THE RIM
 // The Ancient Mines have no tower: the pit itself was the work. Shafts went down from the apron to the drifts under
 // the benches, a headframe over each; burnt, half of them fell, most of those into the pit.
 if(MN){const TH=[38,84,128,212,252,304,338].map(v=>v*D2R);
  TH.forEach((t,i)=>{const r=RP+14,c2=steel(),C=(o1,o2,y,sz)=>PO(r+o1*sz,t,o2*sz,y),fallen=bd&&i%2===0;
   BOX('CONC','DECK',...PT(r,t,0).filter((v,j)=>j===0),-.5,PT(r,t,0)[2],26,1.5,26,t);
   Q('VOID',[C(-.4,-.4,1.06,10),C(.4,-.4,1.06,10),C(.4,.4,1.06,10),C(-.4,.4,1.06,10)],[[0,0],[1,0],[1,1],[0,1]]);
   if(fallen){for(const o2 of [-1,1])BEAM('METAL',C(1,o2,1,11),PO(r-56,t+o2*.01,o2*5,-30),2.4,2.4);
    put('hbRing',PO(r-58,t,0,-30),qEuler(rr(0,1),-t,rr(0,1)),7,c2);heap(...PT(r-20,t,0).slice(0,1),-8,PT(r-20,t,0)[2],12,8,3);}
   else{for(const o1 of [-1,1])for(const o2 of [-1,1])BEAM('METAL',C(o1,o2,1,11),C(o1,o2,54,4),2.2,2.2);
    BEAM('METAL',C(1,0,54,4),C(1,0,1,34),2.6,2.6);BOX('METAL','DECK',...PT(r,t,0).filter((v,j)=>j===0),49,PT(r,t,0)[2],10,2,10,t);
    for(const o of [-2.4,2.4])put('hbRing',PO(r,t,o,57),qFacing([-Math.sin(t),0,Math.cos(t)]),6,c2);}
   const w=PT(r+34,t,0);BOX('PANEL',bd?null:'ROOF',w[0],0,w[2],22,bd?rr(6,11):14,20,t);
   if(bd)heap(w[0],0,w[2],12,8,3);
   mark(PO(r+22.75,t,0,bd?3.5:8),[-Math.cos(t),0,-Math.sin(t)],bd?4:6);
   drift(...PT(r+22,t,0).slice(0,1),0,PT(r+22,t,0)[2],rr(16,28),rr(8,12),rr(2,4),t+Math.PI/2);});
  REGISTER({name:NM+' — the shaft headframes round the rim ('+ST+')',x:0,z:0,y:Y0,r:RP+70,h:62});}

 // the worker robots that fell where the fire caught them (burnt): on the ring road, in the concentrator's yard, on the pit
 // floor (the Mines: the apron, the floor is drowned). targets/hub02/91x draws them as the robot itself, lying dead.
 const DEADW=[];
 if(bd){const dw=(x,y,z)=>DEADW.push([x,y,z,rng()*TAU]);
  for(let i=0;i<16;i++){const a=rng()*TAU,r=rr(500,514);dw(r*Math.cos(a),.5,r*Math.sin(a));}
  for(let i=0;i<10;i++){const p=PO(1530+rr(0,180),AR.gal,rng()<.5?51:-51,0);dw(p[0],0,p[2]);}
  for(let i=0;i<10;i++){const a=rng()*TAU,r=MN?RP+rr(8,34):rr(118,146);dw(r*Math.cos(a),MN?-.25:-DP,r*Math.sin(a));}}

 // ============================================================ THE ROBOT HAMLETS (targets/hub01/8aq7, 8aq8)
 // Three outlying mine nodes run by machines, core/hamlet villages on the valley floor between the arms. They keep
 // off the roads laid above, the arms' corridors and the works below; hbHamlets draws from core/rand only.
 const NODES=typeof hbHamlets==='function'?hbHamlets({d,dd,bd,dk:SK,NM,pre:opt.pre,tag:opt.tag,ST,gx,gz,Y0,G,Q,FLAT,NG,BOX,BEAM,LG,put,mark,H,
  RAYS:RAYS.concat([{th:AR.gal,r0:470,r1:1480,w:30},{th:AR.pipe,r0:470,r1:1340,w:24},{th:AR.trench,r0:TR0,r1:TR1+46,w:110}]),
  KEEP:[[...P2(1620,AR.gal),190],[...P2(1450,AR.pipe),130],[...P2(1570,AR.trench),125],[...P2(1060,AR.hangar),165],
   [...P2(840,AR.mine),115],[DUMP[0],DUMP[1],250],[POND[0],POND[1],250]]}):[];

 // ---- what the presets are derived from ---------------------------------------------
 HB_SITE[SK]={x:gx,z:gz,Y0,d,dd,bd,name:NM,mines:MN,RP,DP,RFL,NB,BH,RB:[...Array(NB+1).keys()].map(RB),SEC:SEC.map(S=>Object.assign({},S)),BRA,AR,PORT,
  TR0,TR1,TRD,DUMP,POND,HG:HG.map(p=>[p[0],p[2]]),RAMPS,H,NODES,
  dead:bd?DEADW.concat((NODES.dead||[]).map(w=>[w.x,0,w.z,w.yaw])):[]};

 // ---- merge ---------------------------------------------------------------------------
 for(const key in ACC){const A=ACC[key];if(!A.n)continue;
  const g=new THREE.BufferGeometry();
  g.setAttribute('position',new THREE.Float32BufferAttribute(A.P,3));
  g.setAttribute('normal',new THREE.Float32BufferAttribute(A.N,3));
  g.setAttribute('uv',new THREE.Float32BufferAttribute(A.U,2));
  g.setIndex(A.I);
  mesh(g,MK[key],G);}
 for(const key in LGEO)meshMerged(LGEO[key],MK[key],G);
 KOFF=[0,0,0];return G;}
