// ================================================================= DALAB — materials + kit items (prefix d / D)
// What the people of Dalab build: Cahokian monumentality in rammed earth, wood, stone and scrap. Circular plans,
// thatch and shingle cones, earth mounds turfed green, and — for the priest-caste and the wealthy — megalithic
// grey stone with carved relief bands and painted murals in a Tiwanaku / Mesoamerican / Amerindian-deco idiom.
// The only saturated colours are the mural paints (red ochre, turquoise, gold, black on cream) and The God's
// light, which is COLD: a teal-white, unlike Iziz's warm bulbs — an Ancient light, kept alive by the priests.
//
// Everything textured is painted near-grey and tinted per instance with vC() (69b), except the mural, the
// mosaic and the tile, which are colour textures and are placed untinted (white).
const DPAL={
 earth:[0xb5824f,0xa8763f,0xc4915c,0x9c6d3a,0xb98a5a,0xa07a48],         // rammed earth lifts, sun-dried
 earthDark:[0x8a5e34,0x7a5230,0x92663c],                                // wet foot of a wall, plinths
 stone:[0x8a8478,0x9a948a,0x7c766c,0xa29c92,0x8e8880],                  // andesite grey — the priests' stone
 stoneWarm:[0xa89a80,0xb8a888,0x9a8c72],                                // a sandstone band, steles
 wood:[0x8a6a44,0x7a5a38,0x9a7a50,0x6a4e30],                            // oak, oiled
 woodGrey:[0x9a8c78,0x8a7a66,0xa89a86,0x7c6e5e],                        // weathered
 thatch:[0xb0985a,0xa08a4e,0xc0a868,0x9a8248],
 shingle:[0x7a6448,0x6a563e,0x8a7454,0x5e4a36],
 red:[0xa8382a,0xb8442e,0x9a3020],                                      // red ochre paint
 turq:[0x2f9a8a,0x3aa896,0x2a8a7a],                                     // turquoise paint, copper-green
 gold:[0xd8a838,0xc89a30,0xe0b848],
 skin:[0x6a9a4a,0x5a8a42,0x7aa852,0x4f7f3c,0x86b060],                   // photosynthetic green, every citizen
 robe:[0xe8dcc0,0xa8382a,0x2f9a8a,0xd8a838,0x3b3b4a,0xf0e8d8,0x8a6a3a],
 priest:[0xf0e8d8,0x2f9a8a,0xd8a838],                                   // white, turquoise, gold: the caste
 turf:[0x5f8a3a,0x6a9a44,0x557f36,0x6f9a48],
 god:0x9af0e0,                                                          // The God's light
 // THE SACRED DECO (round 4, from the reference sheet): terracotta-red walls, cream trim, turquoise-inlaid fret,
 // gold finials — the Amerindian-deco of the temples, priests' houses, the palace and the compound chapels
 sacred:[0x9c4e3c,0xa85a44,0x8e4636,0xa2523e],
 cream:[0xe8dcc0,0xf0e6cc],
 trim:[0xdcbc8e,0xe4c69a,0xd4b284],
 tq:0x3f9a88,
 laterite:[0x8a4a2a,0x9a5630,0x7a4224],                                 // the Historians' Djenne earth
 vothStone:[0x7a7068,0x8a8078,0x6a625a],                                // Voth's cooler ashlar
 // PLAN-REVAMP.md D-R1 additions (2026-12-05): glazed stoneware, cold biogel, living wood, cultured hide, cyclopean & south stone
 glazeTeal:[0x2b7e74,0x348c80,0x246e66],
 glazeCream:[0xeae0c8,0xf2ead6],
 biogel:[0x7ce8b4,0x6adca8],                                            // cold working light of biogel vats (#2)
 bioFlora:[0x68f0b8,0x82f49e],                                          // bioluminescent yard plants (#1, #2)
 livingWood:[0x6e583a,0x7a6242,0x5e4c32],                               // pleached fig / madrone living wood (#1)
 foliage:[0x3d6d2c,0x4b7d35,0x335f25,0x568b3d,0x628f42,0x746632],       // pleached pillar-fig & sprawl-oak leaf crown tints
 humus:[0x443626,0x3b2e20,0x4c3d2c],                                    // rich dark grove humus & biocompost soil
 hide:[0xc8ad82,0xbc9e72,0xd4ba90],                                     // stretched cultured hide
 cyclopean:[0x78746e,0x848078,0x6e6a64],                                // polygonal Giant-fitted andesite
 shumarStone:[0xb29e82,0xa69276,0xbeaa8e],                              // assimilated Shumari coursed warm stone (#4)
 southStone:[0x847d70,0x7a7468,0x8e8678],                               // South Dalab gneiss/drystone blending with Fellgangs (#4)
};
const dPick=a=>a[(rng()*a.length)|0];
const dCol=(arr,k)=>vC(dPick(arr),k);

// ---------------------------------------------------------------- textures
// Rammed earth (Chan Chan / pisé): horizontal lifts ~0.35 m with a shadow line at each joint, form-board marks,
// grit, and a damp darkening toward the foot. 128 px = 2 m.
TEX.dRammed=canvasTex(128,128,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const lift=Math.floor(y/22),fy=y%22;
  let v=186+(h3(lift*1.7,0,3.1)-.5)*30;                       // lift to lift
  v+=(fbm(x/26,y/7,4.1,3)-.5)*26;                              // the tamping, streaky along the lift
  v+=(fbm(x/3,y/3,7.2,1)-.5)*12;                               // grit
  if(fy<1)v-=58;else if(fy<2)v-=22;else if(fy>20)v+=8;         // joint shadow, lit lip of the lift above
  if(((x+lift*53)%128)<1&&fy>2)v-=18;                          // form-board ends
  const pit=fbm(x/5,y/5,lift*.9,2);if(pit>.74)v-=(pit-.74)*140; // pock marks
  d[i]=v;d[i+1]=v*.94;d[i+2]=v*.86;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Carved relief: a stepped-fret meander (the Andean chakana / Mesoamerican xicalcoliuhqui key) cut into stone,
// raised faces lit from above, recesses in shadow. Grey, tinted. 256 px = 4 m; one motif cell = 1 m.
TEX.dRelief=canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;const CELL=64;
 // height field: nested stepped diamonds in each cell, alternating raised / recessed; a border groove round the cell
 const hf=(x,y)=>{const cx=x%CELL,cy=y%CELL;const bx=Math.floor(x/CELL),by=Math.floor(y/CELL);
  const u=Math.abs(cx-CELL/2),v=Math.abs(cy-CELL/2);const q=8;const su=Math.floor(u/q),sv=Math.floor(v/q);
  const ring=Math.max(su,sv);                                   // stepped square rings
  const spiral=((bx+by)%2)?((ring+ (su>sv?1:0))%2):(ring%2);    // alternate cells break the symmetry
  let z=spiral?1:0;
  if(cx<3||cy<3||cx>CELL-4||cy>CELL-4)z=0;                      // groove between cells
  if(ring===0)z=1;
  return z;};
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const z=hf(x,y);
  const up=hf(x,(y-2+h)%h),lf=hf((x-2+w)%w,y),dn=hf(x,(y+2)%h);
  let v=z?188:132;v+=(fbm(x/9,y/9,5.5,2)-.5)*18+(fbm(x/2.5,y/2.5,8.1,1)-.5)*8;
  if(z&&!up)v+=34;if(z&&!lf)v+=12;if(!z&&up)v-=30;if(!z&&dn)v+=6;     // lit top arris, shadow under a ledge
  d[i]=v;d[i+1]=v*.96;d[i+2]=v*.9;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Murals: COLOUR friezes, 2 x 2 m tiles, four variants (dMuralTex(v)). Stepped-fret borders top and bottom; between them
//   0  an avatar of The God (rayed head, one great eye, staffs) and a hero in profile (spear, shield)
//   1  a procession of three heroes with spears and banners, walking left
//   2  two avatars flanking the eye-in-the-sun, rays to the border — His watchful benevolence
//   3  the beasts of the fields: two lizards under a fret sky, a sheaf of maize between them — the peasant mural
// Red ochre, turquoise, gold, black on a cream lime wash; the paint worn at the foot.
function dMuralTex(v){return canvasTex(256,256,(g,w,h)=>{
 g.fillStyle='#e6d8b8';g.fillRect(0,0,w,h);
 const RED='#a8382a',TQ='#2f9a8a',GOLD='#d8a838',BLK='#2a2420',CREAM='#efe6cc';
 const fret=(y0,hh,col)=>{g.fillStyle=col;const s=hh/4;for(let x=0;x<w;x+=s*6){
  g.fillRect(x,y0,s*5,s);g.fillRect(x,y0+hh-s,s*5,s);g.fillRect(x,y0,s,hh);g.fillRect(x+s*2,y0+s,s*3,s);g.fillRect(x+s*4,y0+s,s,hh-s*2);g.fillRect(x+s*2,y0+s,s,hh-s*2-s);}};
 g.fillStyle=RED;g.fillRect(0,0,w,10);g.fillRect(0,h-10,w,10);fret(12,28,BLK);fret(h-40,28,BLK);
 g.fillStyle=TQ;g.fillRect(0,42,w,3);g.fillRect(0,h-45,w,3);
 const god=(cx,cy,s)=>{
  for(let k=0;k<9;k++){const a=Math.PI*(k/8);const rx=cx+Math.cos(a)*s*.95,ry=cy-s*.55-Math.sin(a)*s*.9;g.fillStyle=k%2?RED:GOLD;g.fillRect(rx-s*.06,ry-s*.14,s*.12,s*.28);}
  g.fillStyle=RED;g.fillRect(cx-s*.5,cy-s*.95,s,s*.8);
  g.fillStyle=BLK;g.fillRect(cx-s*.5,cy-s*.95,s,s*.08);g.fillRect(cx-s*.5,cy-s*.15,s,s*.05);
  g.fillStyle=CREAM;g.beginPath();g.arc(cx,cy-s*.55,s*.26,0,TAU);g.fill();g.fillStyle=BLK;g.beginPath();g.arc(cx,cy-s*.55,s*.12,0,TAU);g.fill();
  g.fillStyle=TQ;g.fillRect(cx-s*.42,cy-s*.15,s*.84,s*.9);g.fillStyle=GOLD;for(let k=0;k<3;k++)g.fillRect(cx-s*.34,cy+s*(.05+k*.25),s*.68,s*.08);
  g.fillStyle=BLK;g.fillRect(cx-s*.72,cy-s*.7,s*.08,s*1.5);g.fillRect(cx+s*.64,cy-s*.7,s*.08,s*1.5);
  g.fillStyle=RED;g.fillRect(cx-s*.78,cy-s*.78,s*.2,s*.14);g.fillRect(cx+s*.58,cy-s*.78,s*.2,s*.14);
  g.fillStyle=BLK;g.fillRect(cx-s*.36,cy+s*.75,s*.26,s*.22);g.fillRect(cx+s*.1,cy+s*.75,s*.26,s*.22);};
 const hero=(cx,cy,s,flip,banner)=>{const f=flip?-1:1;
  g.fillStyle=BLK;g.fillRect(cx-s*.28,cy-s*.7,s*.56,s*.5);
  g.fillStyle=RED;g.fillRect(cx-s*.28,cy-s*.86,s*.56,s*.16);g.fillRect(cx+f*s*.2,cy-s*.55,f*s*.22,s*.16);
  g.fillStyle=GOLD;g.fillRect(cx-s*.36,cy-s*.2,s*.72,s*.8);g.fillStyle=TQ;g.fillRect(cx-s*.36,cy+s*.2,s*.72,s*.14);
  g.fillStyle=BLK;g.fillRect(cx+f*s*.5,cy-s*1.0,s*.07,s*1.9);
  if(banner){g.fillStyle=banner;g.fillRect(cx+f*s*.5+(f>0?s*.07:-s*.5),cy-s*1.0,s*.5,s*.36);}
  else{g.fillStyle=RED;g.beginPath();g.arc(cx-f*s*.62,cy+s*.1,s*.3,0,TAU);g.fill();g.fillStyle=CREAM;g.beginPath();g.arc(cx-f*s*.62,cy+s*.1,s*.12,0,TAU);g.fill();}
  g.fillStyle=BLK;g.fillRect(cx-s*.3,cy+s*.6,s*.22,s*.34);g.fillRect(cx+s*.08,cy+s*.6,s*.22,s*.34);};
 const sun=(cx,cy,r)=>{for(let k=0;k<16;k++){const a=k/16*TAU;g.fillStyle=k%2?RED:GOLD;g.beginPath();g.moveTo(cx+Math.cos(a-.08)*r*1.05,cy+Math.sin(a-.08)*r*1.05);g.lineTo(cx+Math.cos(a)*r*1.8,cy+Math.sin(a)*r*1.8);g.lineTo(cx+Math.cos(a+.08)*r*1.05,cy+Math.sin(a+.08)*r*1.05);g.fill();}
  g.fillStyle=GOLD;g.beginPath();g.arc(cx,cy,r,0,TAU);g.fill();g.fillStyle=CREAM;g.beginPath();g.ellipse(cx,cy,r*.62,r*.36,0,0,TAU);g.fill();g.fillStyle=BLK;g.beginPath();g.arc(cx,cy,r*.26,0,TAU);g.fill();};
 const liz=(cx,cy,s,f)=>{g.fillStyle=TQ;g.beginPath();g.ellipse(cx,cy,s*.9,s*.32,0,0,TAU);g.fill();   // body
  g.beginPath();g.moveTo(cx-f*s*.85,cy-s*.12);g.lineTo(cx-f*s*2.0,cy+s*.05);g.lineTo(cx-f*s*.85,cy+s*.2);g.fill();   // tail
  g.fillStyle=GOLD;for(let k=0;k<5;k++)g.fillRect(cx-s*.6+k*s*.3,cy-s*.16,s*.12,s*.32);                             // stripes
  g.fillStyle=TQ;g.fillRect(cx+f*s*.8,cy-s*.28,f*s*.55,s*.36);g.fillStyle=BLK;g.fillRect(cx+f*s*1.15,cy-s*.2,f*s*.1,s*.1);   // head, eye
  g.fillStyle=BLK;for(const lx of[-.45,.45]){g.fillRect(cx+lx*s-s*.06,cy+s*.2,s*.12,s*.5);g.fillRect(cx+lx*s-s*.18,cy+s*.62,s*.36,s*.08);}};
 if(v===0){god(64,132,34);hero(192,138,30,false);}
 else if(v===1){hero(48,138,28,true,GOLD);hero(128,138,28,true,TQ);hero(208,138,28,true,RED);}
 else if(v===2){god(40,136,26);sun(128,124,26);god(216,136,26);}
 else{liz(64,130,24,1);liz(196,130,24,-1);g.fillStyle=GOLD;for(let k=0;k<5;k++)g.fillRect(122+k*3,96+Math.abs(k-2)*8,3,60);g.fillStyle=TQ;g.fillRect(118,150,22,8);}
 const id=g.getImageData(0,0,w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const wear=clamp((fbm(x/40,y/40,6.6+v,3)-.42)*2.2,0,1)*.45+clamp((y/h-.7)*1.6,0,1)*.5*fbm(x/9,y/9,2.2,2);
  for(let c=0;c<3;c++)d[i+c]=d[i+c]+(214-d[i+c])*wear*.8;const gr=(fbm(x/5,y/5,1.7,1)-.5)*14;d[i]+=gr;d[i+1]+=gr;d[i+2]+=gr;}
 g.putImageData(id,0,0);});}
TEX.dMural=dMuralTex(0);TEX.dMural1=dMuralTex(1);TEX.dMural2=dMuralTex(2);TEX.dMural3=dMuralTex(3);
/* variants 4 to 7 (the library's giants, harvest, priests and the eye-god's second hall) have no painter of their own: the procedural stand-ins repeat the first four */
for(let v=4;v<8;v++)TEX['dMural'+v]=dMuralTex(v-4);
// The same stepped-fret height field, in COLOUR: cream faces over turquoise recesses (the inlay of the deco temples).
TEX.dReliefTq=canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;const CELL=64;
 const hf=(x,y)=>{const cx=x%CELL,cy=y%CELL;const bx=Math.floor(x/CELL),by=Math.floor(y/CELL);
  const u=Math.abs(cx-CELL/2),v=Math.abs(cy-CELL/2);const q=8;const su=Math.floor(u/q),sv=Math.floor(v/q);const ring=Math.max(su,sv);
  const spiral=((bx+by)%2)?((ring+(su>sv?1:0))%2):(ring%2);let z=spiral?1:0;if(cx<3||cy<3||cx>CELL-4||cy>CELL-4)z=0;if(ring===0)z=1;return z;};
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const z=hf(x,y);const up=hf(x,(y-2+h)%h);
  let r,gg,b;if(z){r=226;gg=196;b=150;if(!up){r+=22;gg+=20;b+=16;}}else{r=56;gg=140;b=124;if(up){r-=18;gg-=30;b-=26;}}
  const n=(fbm(x/9,y/9,5.5,2)-.5)*16;r+=n;gg+=n;b+=n;d[i]=r;d[i+1]=gg;d[i+2]=b;d[i+3]=255;}
 g.putImageData(id,0,0);});
// A tall deco panel (1 x 4): a turquoise field with a cream stylised avatar — the rayed head, the great eye, chevron
// body, three vertical lines — the pier ornament of the temples. Plain UVs; never tiles.
TEX.dDecoPanel=canvasTex(64,256,(g,w,h)=>{g.fillStyle='#3f9a88';g.fillRect(0,0,w,h);g.fillStyle='#e4c69a';
 g.fillRect(3,3,w-6,3);g.fillRect(3,h-6,w-6,3);g.fillRect(3,3,3,h-6);g.fillRect(w-6,3,3,h-6);
 for(let k=0;k<7;k++){const a=Math.PI*(k/6);g.fillRect(32+Math.cos(a)*22-2,44-Math.sin(a)*20-8,4,12);}   // rays
 g.fillRect(18,40,28,26);g.fillStyle='#3f9a88';g.fillRect(24,48,16,10);g.fillStyle='#e4c69a';g.fillRect(29,50,6,6);   // head, eye
 g.fillRect(14,72,36,4);for(let k=0;k<5;k++){g.fillRect(16+k*8,80,4,60);}                                   // shoulders, five lines
 for(let k=0;k<4;k++){const y=150+k*22;g.beginPath();g.moveTo(14,y);g.lineTo(32,y+10);g.lineTo(50,y);g.lineTo(50,y+5);g.lineTo(32,y+15);g.lineTo(14,y+5);g.fill();}   // chevrons
 g.fillRect(22,238,20,8);g.fillRect(28,232,8,6);});
TEX.dDecoPanel.wrapS=TEX.dDecoPanel.wrapT=THREE.ClampToEdgeWrapping;
// Diamond-checker tile, 2 m: ochre, turquoise and cream lozenges with dark grout.
TEX.dChecker=canvasTex(128,128,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;const S=32;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const u=x/S,v=y/S;const a=Math.floor(u+v),b=Math.floor(u-v+64);const k=((a%2)+2*(((b%2)+2)%2));
  const fu=(u+v)%1,fv=(u-v+64)%1;const grout=fu<.06||fv<.06;const COL=[[204,140,72],[70,150,134],[228,206,166],[184,110,64]];let c=COL[k%4];
  const n=(fbm(x/7,y/7,3.3,2)-.5)*18;let r=c[0]+n,gg=c[1]+n,bb=c[2]+n;if(grout){r*=.45;gg*=.45;bb*=.45;}d[i]=r;d[i+1]=gg;d[i+2]=bb;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Banner: a hung cloth with the eye of The God as its device, GREY so the field takes the tint; the device stays pale.
TEX.dBanner=canvasTex(64,192,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const u=x/w-.5,v=y/h;let val=112+(fbm(x/6,y/6,2.2,2)-.5)*18+((x%3<1)?-6:0);
  const r=Math.hypot(u*2.2,(v-.36)*2.4);if(r<.34&&r>.24)val=236;if(r<.11)val=236;                       // the eye: ring + pupil
  for(let k=0;k<7;k++){const a=Math.PI*(k/6);const rx=Math.cos(a)*.42,ry=-.36-Math.sin(a)*.42*.45;if(Math.abs(u-rx)<.03&&Math.abs(v-ry+.36-.36)<.04)val=236;}   // rays
  if(v>.62&&v<.66)val=236;if(v>.70&&v<.74)val=236;                                                     // two bars
  if(v>.94&&((x%6)<3))val=0;if(v<.03)val=200;if(Math.abs(u)>.47)val*=.7;
  d[i]=val;d[i+1]=val;d[i+2]=val;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Turf: cropped grass over a mound, greyscale (tinted green per instance); mole-hills of bare earth.
TEX.dTurf=canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;let v=170+(fbm(x/30,y/30,1.9,3)-.5)*40+(fbm(x/4,y/4,4.4,2)-.5)*44;
  const bare=fbm(x/22,y/22,7.3,2);if(bare>.76)v=140+(bare-.76)*200;d[i]=v;d[i+1]=v*1.02;d[i+2]=v*.78;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Ground for the showcase: the SW lowlands — packed earth, grass, a hoof-worn plaza around each site.
TEX.dGround=canvasTex(512,512,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const n=fbm(x/60,y/60,.7,3),n2=fbm(x/7,y/7,3.2,2),gr=clamp((fbm(x/40,y/40,5.5,2)-.42)*3,0,1);
  let r=132+(n-.5)*50+(n2-.5)*22,gg=102+(n-.5)*36+(n2-.5)*14,b=70+(n-.5)*26;
  r=lerp(r,78+n2*30,gr);gg=lerp(gg,112+n2*36,gr);b=lerp(b,48,gr);d[i]=r;d[i+1]=gg;d[i+2]=b;d[i+3]=255;}
 g.putImageData(id,0,0);});
// Pantile (for the Vothic embassy hall) and blue-and-white mosaic (the Historians'): short re-descriptions of the
// Iziz ported kit's vp* maps, kept here so the Dalab kit needs nothing from 75/76.
TEX.dTile=canvasTex(128,128,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const row=Math.floor(y/19),fy=y%19,off=(row%2)*8,fx=(x+off)%16,tx=Math.floor((x+off)/16);
  const curve=Math.sin(fx/16*Math.PI);let v=150+curve*46+(h3(tx*1.7,row*2.3,3.1)-.5)*30+(fbm(x/9,y/9,4.4,2)-.5)*14;
  if(fy>16)v-=55;else if(fy<1)v+=8;if(fx<1)v-=30;d[i]=v;d[i+1]=v*.92;d[i+2]=v*.86;d[i+3]=255;}
 g.putImageData(id,0,0);});
TEX.dMosaic=canvasTex(128,128,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const tx=Math.floor(x/8),ty=Math.floor(y/8),grout=(x%8<1)||(y%8<1);
  const u=(x/128)%.5,vv=(y/128);const diamond=Math.abs(u-.25)+Math.abs(vv-.5)<.24;const blue=diamond?(Math.abs(u-.25)+Math.abs(vv-.5)>.12):false;
  let r,gg,b;if(blue){r=42+h3(tx,ty,1)*30;gg=106+h3(tx,ty,2)*40;b=176+h3(tx,ty,3)*40;}else{r=236+h3(tx,ty,4)*14;gg=232+h3(tx,ty,5)*12;b=218+h3(tx,ty,6)*14;}
  if(diamond&&!blue){r=216;gg=150+h3(tx,ty,7)*30;b=48;}if(grout){r*=.55;gg*=.55;b*=.55;}d[i]=r;d[i+1]=gg;d[i+2]=b;d[i+3]=255;}
 g.putImageData(id,0,0);});
// the showcase ground swaps to the lowlands map (MAT.dirt was made in 69b against TEX.dirt)
MAT.dirt.map=TEX.dGround;MAT.dirt.needsUpdate=true;

// ---------------------------------------------------------------- materials
MAT.dRammed=new THREE.MeshStandardMaterial({map:TEX.dRammed,color:0xffffff,roughness:.98,metalness:0,side:DS});vWorldUV(MAT.dRammed,.5);
// four more library surfaces (2026-10-19), each its own material so the kit's other earth and stone keep theirs: eroded
// banco (earth.banco.eroded.b) for the poor quarter's walls, rendered stone (stone.rendered) for the bath house's hot room,
// ruined render (stone.rendered.ruined) for the watch tower's footing, sandstone blocks (rock.sandstone_blocks_04) for the
// scribes' hall's podium. The procedural maps stand in under ?mat=proc.
MAT.dBancoE=new THREE.MeshStandardMaterial({map:TEX.dRammed,color:0xffffff,roughness:.98,metalness:0,side:DS});vWorldUV(MAT.dBancoE,.5);
MAT.dRender=new THREE.MeshStandardMaterial({map:TEX.stone,color:0xffffff,roughness:.96,metalness:0,side:DS});vWorldUV(MAT.dRender,.5);
MAT.dRenderR=new THREE.MeshStandardMaterial({map:TEX.stone,color:0xffffff,roughness:.97,metalness:0,side:DS});vWorldUV(MAT.dRenderR,.5);
MAT.dBlock=new THREE.MeshStandardMaterial({map:TEX.stone,color:0xffffff,roughness:.96,metalness:0,side:DS});vWorldUV(MAT.dBlock,.5);
MAT.dRelief=new THREE.MeshStandardMaterial({map:TEX.dRelief,color:0xffffff,roughness:.95,metalness:0,side:DS});vWorldUV(MAT.dRelief,.25);
MAT.dMural=new THREE.MeshStandardMaterial({map:TEX.dMural,color:0xffffff,roughness:.94,metalness:0,side:DS});vWorldUV(MAT.dMural,.5);   // boxes: a 2 m band shows the whole frieze and tiles along the wall
MAT.dMuralP=new THREE.MeshStandardMaterial({map:TEX.dMural,color:0xffffff,roughness:.94,metalness:0,side:DS});                          // planes: one whole tile stretched to the plane (round-house facets)
for(const v of[1,2,3,4,5,6,7]){MAT['dMural'+v]=new THREE.MeshStandardMaterial({map:TEX['dMural'+v],color:0xffffff,roughness:.94,metalness:0,side:DS});vWorldUV(MAT['dMural'+v],.5);MAT['dMuralP'+v]=new THREE.MeshStandardMaterial({map:TEX['dMural'+v],color:0xffffff,roughness:.94,metalness:0,side:DS});}
MAT.dReliefTq=new THREE.MeshStandardMaterial({map:TEX.dReliefTq,color:0xffffff,roughness:.9,metalness:0,side:DS});vWorldUV(MAT.dReliefTq,.25);
MAT.dDecoPanel=new THREE.MeshStandardMaterial({map:TEX.dDecoPanel,color:0xffffff,roughness:.9,metalness:0,side:DS});
/* second takes of the pier panel, the cream-and-turquoise fret and the carved relief: the same procedural maps stand in under ?mat=proc */
MAT.dDecoPanelB=new THREE.MeshStandardMaterial({map:TEX.dDecoPanel,color:0xffffff,roughness:.9,metalness:0,side:DS});
MAT.dReliefRd=new THREE.MeshStandardMaterial({map:TEX.dReliefTq,color:0xffffff,roughness:.9,metalness:0,side:DS});vWorldUV(MAT.dReliefRd,.25);
MAT.dReliefCh=new THREE.MeshStandardMaterial({map:TEX.dRelief,color:0xffffff,roughness:.95,metalness:0,side:DS});vWorldUV(MAT.dReliefCh,.25);
MAT.dChecker=new THREE.MeshStandardMaterial({map:TEX.dChecker,color:0xffffff,roughness:.7,metalness:0,side:DS});vWorldUV(MAT.dChecker,.5);
MAT.dBanner=new THREE.MeshStandardMaterial({map:TEX.dBanner,color:0xffffff,roughness:.9,metalness:0,side:DS});                          // plain UVs: the device must not tile
MAT.dTurf=new THREE.MeshStandardMaterial({map:TEX.dTurf,color:0xffffff,roughness:1,metalness:0,side:DS});vWorldUV(MAT.dTurf,.25);
// a mound is a real mesh (lathe), whose UVs are the geometry's 0..1: this copy tiles the turf across it by repeat
MAT.dTurfMesh=new THREE.MeshStandardMaterial({map:(()=>{const t=TEX.dTurf.clone();t.needsUpdate=true;t.repeat.set(24,8);return t;})(),color:vC(0x6a9a44),roughness:1,metalness:0,side:DS});   // a mesh has no instance tint: the colour lives on the material
MAT.dTile=new THREE.MeshStandardMaterial({map:TEX.dTile,color:0xffffff,roughness:.9,metalness:0,side:DS});vWorldUV(MAT.dTile,.5);
MAT.dMosaic=new THREE.MeshStandardMaterial({map:TEX.dMosaic,color:0xffffff,roughness:.45,metalness:.05,side:DS});vWorldUV(MAT.dMosaic,1);
MAT.dGilt=new THREE.MeshStandardMaterial({color:0xd0a53c,roughness:.32,metalness:.75,side:DS});
MAT.dTurqGlaze=new THREE.MeshStandardMaterial({color:0x2fa896,roughness:.22,metalness:.08});
MAT.dObsidian=new THREE.MeshStandardMaterial({color:0x121418,roughness:.08,metalness:.16});
MAT.dGlaze=new THREE.MeshStandardMaterial({map:TEX.stone,color:0xffffff,roughness:.24,metalness:.06,side:DS});vWorldUV(MAT.dGlaze,.5);
MAT.dBiogel=new THREE.MeshBasicMaterial({color:0x74ecae});                                              // Cold amber-green working light of biogel vats (ruling #2)
MAT.dGod=new THREE.MeshBasicMaterial({color:0x5fe0cc,transparent:true,opacity:.48,depthWrite:false,side:DS});         // The God's light: semi-transparent glowing pane so interiors read behind it
MAT.dGodDay=new THREE.MeshStandardMaterial({color:0x1c4a48,metalness:.25,roughness:.18,transparent:true,opacity:.38,depthWrite:false,side:DS});   // the same pane by day: translucent teal-green glass
// the spill of a light: a radial card, teal, additive — the same idea as the Ancients' ember card
TEX.dGlow=canvasTex(64,64,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const rad=Math.hypot(x-w/2,y-h/2)/(w/2);const a=Math.pow(clamp(1-rad,0,1),2.4);d[i]=150;d[i+1]=240;d[i+2]=225;d[i+3]=clamp(a,0,1)*255;}
 g.putImageData(id,0,0);});
TEX.dGlow.wrapS=TEX.dGlow.wrapT=THREE.ClampToEdgeWrapping;
MAT.dGodGlow=new THREE.MeshBasicMaterial({map:TEX.dGlow,color:0xffffff,transparent:true,opacity:.55,blending:THREE.AdditiveBlending,depthWrite:false,fog:false,side:DS});   // spill halo, night

// ---------------------------------------------------------------- custom botanical flora textures & backlit Lambert materials
// 1. Gnarled fluted strangler-fig / madrone bark with diagonal graft ridges and olive crevice moss
TEX.dBarkLiving=canvasTex(256,512,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;
  const flute=Math.sin(x/w*TAU*7+fbm(x/42,y/96,5.2,2)*2.6);
  const grain=(fbm(x/9,y/38,11.4,3)-.5)*42+(fbm(x/3,y/12,19.1,2)-.5)*18;
  const callus=Math.pow(Math.max(0,Math.sin(y/h*TAU*5+x/w*TAU*2+fbm(x/28,y/28,8.7,2)*2)),6)*22;
  let v=clamp(146+flute*24+grain+callus,62,228);
  const moss=clamp((fbm(x/22,y/26,31.3,3)-.58)*2.4,0,1)*(1-y/h*.55);
  d[i]=clamp(v*(1-moss*.26)+moss*88,0,255);
  d[i+1]=clamp(v*.95*(1-moss*.1)+moss*126,0,255);
  d[i+2]=clamp(v*.84*(1-moss*.35)+moss*64,0,255);
  d[i+3]=255;}
 g.putImageData(id,0,0);});
MAT.dBarkLiving=new THREE.MeshStandardMaterial({map:TEX.dBarkLiving,color:0xffffff,roughness:.88,metalness:0,side:DS});

// 2. Botanical pleached-fig & live-oak leaf-spray atlas (512x512 RGBA; mid-leaf RGB in alpha=0 texels prevents dark mip fringes)
TEX.dLeafSpray=canvasTex(512,512,(g,w,h)=>{
 g.clearRect(0,0,w,h);
 const drawLeaf=(x,y,len,wid,ang,lum)=>{
  g.save();g.translate(x,y);g.rotate(ang);
  const baseL=Math.round(clamp(lum*.80,82,226)),midL=Math.round(clamp(lum*1.04,106,248)),tipL=Math.round(clamp(lum*1.12,120,254));
  const grd=g.createLinearGradient(0,0,len,0);
  grd.addColorStop(0,`rgb(${Math.round(baseL*.84)},${Math.min(255,baseL+14)},${Math.round(baseL*.68)})`);
  grd.addColorStop(.52,`rgb(${Math.round(midL*.88)},${Math.min(255,midL+16)},${Math.round(midL*.70)})`);
  grd.addColorStop(1,`rgb(${Math.round(tipL*.94)},${Math.min(255,tipL+12)},${Math.round(tipL*.74)})`);
  g.fillStyle=grd;
  g.beginPath();g.moveTo(0,0);
  g.bezierCurveTo(len*.24,wid*1.05,len*.72,wid*.86,len,0);
  g.bezierCurveTo(len*.72,-wid*.86,len*.24,-wid*1.05,0,0);
  g.fill();
  g.strokeStyle=`rgba(${Math.max(55,baseL-28)},${Math.max(64,baseL-18)},${Math.max(48,baseL-32)},0.55)`;
  g.lineWidth=1.1;g.stroke();
  /* pale sunlit midrib + lateral secondary veins */
  const ribL=Math.min(252,midL+26);
  g.strokeStyle=`rgba(${ribL},${ribL+3},${ribL-8},0.72)`;g.lineWidth=1.35;
  g.beginPath();g.moveTo(len*.04,0);g.lineTo(len*.90,0);g.stroke();
  g.lineWidth=.75;
  for(let v=1;v<=4;v++){const u=v*.19,vw=wid*(1-Math.abs(u-.42)*1.3)*.72;
   g.beginPath();g.moveTo(len*u,0);g.lineTo(len*(u+.11),vw);g.moveTo(len*u,0);g.lineTo(len*(u+.11),-vw);g.stroke();}
  g.restore();
 };
 /* woody forked twigs radiating from central node */
 const cx=w*.5,cy=h*.52;
 g.lineCap='round';
 const boughs=[];
 for(let b=0;b<11;b++){
  const a=b/11*TAU+(h3(b,1.7,2.3)-.5)*.34,r=w*(b%2===0?.29:.22)*(0.82+.32*h3(b,4.1,1.9));
  const bx=cx+Math.cos(a)*r,by=cy+Math.sin(a)*r;
  boughs.push([bx,by,a]);
  g.strokeStyle='rgba(118,98,74,0.95)';g.lineWidth=3.4;
  g.beginPath();g.moveTo(cx,cy+14);g.quadraticCurveTo((cx+bx)*.5+Math.sin(a)*14,(cy+by)*.5-Math.cos(a)*14,bx,by);g.stroke();
 }
 /* two passes: deeper shadowed inner leaves first, then bright sunlit outer rosette leaves */
 for(let pass=0;pass<2;pass++){
  const nLeaves=pass===0?48:44;
  for(let i=0;i<nLeaves;i++){
   const s1=h3(i*1.31,pass*7.1,3.7),s2=h3(i*2.17,pass*5.3,9.1),s3=h3(i*3.07,pass*2.9,14.3);
   const nb=boughs[i%boughs.length];
   const spread=pass===0?w*.14:w*.16;
   const lx=(pass===0&&i<12?cx:nb[0])+(s1-.5)*spread*1.55;
   const ly=(pass===0&&i<12?cy:nb[1])+(s2-.5)*spread*1.55;
   const outA=Math.atan2(ly-cy,lx-cx)+(s3-.5)*1.05;
   const len=(pass===0?56:48)+s1*28,wid=len*(.30+s2*.11);
   const lum=(pass===0?124:174)+s3*56;
   drawLeaf(lx-Math.cos(outA)*len*.28,ly-Math.sin(outA)*len*.28,len,wid,outA,lum);
  }
 }
 const id=g.getImageData(0,0,w,h),d=id.data;
 for(let o=0;o<d.length;o+=4){
  if(d[o+3]<64){d[o]=146;d[o+1]=154;d[o+2]=138;if(d[o+3]<22)d[o+3]=0;}
 }
 g.putImageData(id,0,0);
});
TEX.dLeafSpray.wrapS=TEX.dLeafSpray.wrapT=THREE.ClampToEdgeWrapping;

// 3. Pendulous aerial pillar-fig rootlets & trailing creeper tendrils (v=1 at top attachment, v=0 at hanging tips)
TEX.dVineTendril=canvasTex(256,256,(g,w,h)=>{
 g.clearRect(0,0,w,h);g.lineCap='round';
 for(let s=0;s<8;s++){
  const x0=w*(.10+.80*(s+.5)/8)+(h3(s,1.1,2.2)-.5)*14,len=h*(.48+.44*h3(s,3.4,5.6));
  g.strokeStyle=`rgb(${124+(s%3)*12},${114+(s%2)*14},92)`;g.lineWidth=2.6-(s%2)*.6;
  g.beginPath();g.moveTo(x0,2);
  let px=x0,py=2;
  for(let k=1;k<=8;k++){
   const t=k/8,nx=x0+Math.sin(t*5.2+s*1.7)*9,ny=2+len*t;
   g.lineTo(nx,ny);
   if(k<8&&(k+s)%2===0){
    const side=((k+s)%4<2)?1:-1,ang=Math.PI*.5+side*.65,ll=15+6*h3(s,k,8.1),lw=ll*.38;
    g.save();g.translate(nx,ny);g.rotate(ang);
    const lm=158+((k*17+s*11)%52);
    g.fillStyle=`rgb(${lm-6},${lm+8},${lm-12})`;
    g.beginPath();g.moveTo(0,0);g.quadraticCurveTo(ll*.45,lw,ll,0);g.quadraticCurveTo(ll*.45,-lw,0,0);g.fill();
    g.restore();
   }
   px=nx;py=ny;
  }
  void px;void py;g.stroke();
 }
 const id=g.getImageData(0,0,w,h),d=id.data;
 for(let o=0;o<d.length;o+=4){
  if(d[o+3]<56){d[o]=142;d[o+1]=150;d[o+2]=132;if(d[o+3]<20)d[o+3]=0;}
 }
 g.putImageData(id,0,0);
});
TEX.dVineTendril.wrapS=TEX.dVineTendril.wrapT=THREE.ClampToEdgeWrapping;

MAT.dLeaf=new THREE.MeshLambertMaterial({map:TEX.dLeafSpray,color:0xffffff,alphaTest:.40,side:DS});
MAT.dVine=new THREE.MeshLambertMaterial({map:TEX.dVineTendril,color:0xffffff,alphaTest:.36,side:DS});

// ---------------------------------------------------------------- Godot-equivalent zero-triangle procedural edge bevelling & arris wear
// Ports godot/shaders/library_body.gdshaderinc (crease_uv2 + edge_bevel) to Dalab's Three.js preview via KHOOK:
// flat architectural faces (VBOX, wedges) carry aCrease in [-1..1]^2 while curved drums/cones/domes default to (0,0) and stay smooth.
if(typeof KHOOK!=='undefined'&&KHOOK&&KHOOK.add){
 for(const g of[VBOX,VGABLE,VPYR,VBATTER,VHIP]){
  if(g&&g.attributes&&g.attributes.uv&&!g.attributes.aCrease){
   const u=g.attributes.uv.array,cr=new Float32Array(u.length);
   for(let i=0;i<u.length;i++)cr[i]=u[i]*2-1;
   g.setAttribute('aCrease',new THREE.BufferAttribute(cr,2));
  }
 }
 const dBevelSpec={
  vertex:{
   head:'attribute vec2 aCrease;\nvarying vec2 vCrease;\n',
   at:[{at:'begin_vertex',after:'vCrease = aCrease;'}]
  },
  fragment:{
   head:'varying vec2 vCrease;\n',
   at:[{at:'lights_physical_fragment',before:`
   {
    vec3 _bq0 = dFdx(-vViewPosition);
    vec3 _bq1 = dFdy(-vViewPosition);
    vec3 _bN = length(normal) > 1e-5 ? normalize(normal) : vec3(0.0, 0.0, 1.0);
    float _bArea = dot(cross(_bq0, _bq1), _bN);
    vec2 _bdx = dFdx(vCrease);
    vec2 _bdy = dFdy(vCrease);
    if (abs(_bArea) > 1e-10 && (dot(_bdx, _bdx) + dot(_bdy, _bdy)) > 1e-10) {
     float _bInv = 1.0 / _bArea;
     vec3 _bq1p = cross(_bq1, _bN);
     vec3 _bq0p = cross(_bN, _bq0);
     vec3 _bgu = _bq1p * (_bdx.x * _bInv) + _bq0p * (_bdy.x * _bInv);
     vec3 _bgv = _bq1p * (_bdx.y * _bInv) + _bq0p * (_bdy.y * _bInv);
     float _blu = length(_bgu);
     float _blv = length(_bgv);
     float _bpx = sqrt(max(dot(_bq0, _bq0), dot(_bq1, _bq1)));
     float _bev = 0.052;
     float _baa = 1.0 - smoothstep(_bev * 0.70, _bev * 2.40, _bpx);
     if (_baa > 0.001 && (_blu + _blv) > 1e-4) {
      vec3 _btilt = vec3(0.0);
      float _bwear = 0.0;
      if (_blu > 1e-4) {
       float _bru = min(_bev, 0.34 / _blu);
       float _bdu = max(0.0, 1.0 - abs(vCrease.x)) / _blu;
       float _bwu = smoothstep(_bru, 0.0, _bdu);
       _btilt += (_bgu / _blu) * (sign(vCrease.x) * _bwu * 0.74);
       _bwear = max(_bwear, _bwu);
      }
      if (_blv > 1e-4) {
       float _brv = min(_bev, 0.34 / _blv);
       float _bdv = max(0.0, 1.0 - abs(vCrease.y)) / _blv;
       float _bwv = smoothstep(_brv, 0.0, _bdv);
       _btilt += (_bgv / _blv) * (sign(vCrease.y) * _bwv * 0.74);
       _bwear = max(_bwear, _bwv);
      }
      _bwear *= _baa;
      normal = normalize(_bN + _btilt * _baa);
      diffuseColor.rgb *= (1.0 + _bwear * 0.09);
      roughnessFactor = clamp(roughnessFactor - _bwear * 0.06, 0.08, 1.0);
     }
    }
   }`}]
  }
 };
 MAT.dHide=MAT.dHide||new THREE.MeshStandardMaterial({color:0xffffff,roughness:.85,metalness:0});
 for(const m of[MAT.wood,MAT.woodV,MAT.stone,MAT.plaster,MAT.shingle,MAT.iron,MAT.verdigris,MAT.clay,MAT.dRammed,MAT.dBancoE,MAT.dRender,MAT.dRenderR,MAT.dBlock,MAT.dRelief,MAT.dReliefTq,MAT.dReliefRd,MAT.dReliefCh,MAT.dTile,MAT.dGilt,MAT.dGlaze,MAT.dHide,MAT.dBarkLiving]){
  if(m)KHOOK.add(m,'dalab-bevel',dBevelSpec);
 }
 const dLeafSpec={
  fragment:{
   at:[{at:'aomap_fragment',before:`
   #ifdef DOUBLE_SIDED
    reflectedLight.directDiffuse = (vLightFront + 0.42 * vLightBack) * BRDF_Diffuse_Lambert( diffuseColor.rgb ) * getShadowMask();
    reflectedLight.indirectDiffuse = (0.78 * vIndirectFront + 0.30 * vIndirectBack) * BRDF_Diffuse_Lambert( diffuseColor.rgb );
   #endif`}]
  }
 };
 for(const m of[MAT.dLeaf,MAT.dVine])if(m)KHOOK.add(m,'dalab-leaf',dLeafSpec);
}

// ---------------------------------------------------------------- geometry
const DDRUM=new THREE.CylinderGeometry(1,1,1,24).translate(0,.5,0);         // base at y=0, round enough for a house
const DDRUMB=new THREE.CylinderGeometry(.93,1,1,24).translate(0,.5,0);      // battered drum
const DRING=new THREE.TorusGeometry(1,.08,8,32);
const DCONESH=new THREE.ConeGeometry(1,1,24).translate(0,.5,0);
const DDOMELOW=new THREE.SphereGeometry(1,24,8,0,TAU,0,Math.PI/2);
// Sculpted sun-eye totem primitives + ribbed glazed stoneware vat tun + Thracian architectural primitives
const DGILTDISC=(()=>{const pts=[[0,-.5],[.82,-.5],[.95,-.42],[1,-.2],[1,.2],[.95,.42],[.82,.5],[0,.5]].map(p=>new THREE.Vector2(p[0],p[1]));
 const g=new THREE.LatheGeometry(pts,32);g.rotateX(Math.PI/2);g.computeVertexNormals();return g;})();
const DGILTRAY=(()=>{const pts=[[0,0],[.55,.04],[.42,.18],[.68,.32],[.26,.78],[0,1]].map(p=>new THREE.Vector2(p[0],p[1]));
 const g=new THREE.LatheGeometry(pts,6);g.scale(1,1,.46);g.computeVertexNormals();return g;})();
const DEYELENS=new THREE.SphereGeometry(1,24,14).scale(1,.62,.34);
const DEYELID=new THREE.TorusGeometry(1,.115,10,24,Math.PI*.84);
const DGLAZETUN=(()=>{const pts=[[0,0],[.84,0],[.92,.08],[1.0,.28],[1.04,.46],[.98,.49],[1.04,.52],[1.02,.72],[.95,.75],[1.0,.78],[.92,.93],[.98,.97],[.96,1],[.84,1],[.82,.92],[0,.92]].map(p=>new THREE.Vector2(p[0],p[1]));
 const g=new THREE.LatheGeometry(pts,24);g.computeVertexNormals();return g;})();
// Starosel / Sveshtari / Seuthopolis Thracian tapered Doric column with entasis, necking grooves & swelling cushion echinus
const DDORICCOL=(()=>{const pts=[[0,0],[1.08,0],[1.08,.05],[1.0,.06],[.96,.32],[.89,.58],[.81,.80],[.75,.815],[.82,.83],[1.16,.89],[1.38,.95],[1.42,1],[0,1]].map(p=>new THREE.Vector2(p[0],p[1]));
 const g=new THREE.LatheGeometry(pts,16);g.computeVertexNormals();return g;})();
// Odrysian / Agrianian Thracian lunate pelta crescent shield (twin upper cusps, double scalloped notch, bossed umbo)
const DPELTA=(()=>{const rim=[],a0=Math.PI-.58,span=Math.PI+1.16;
 for(let k=0;k<=14;k++){const a=a0+span*k/14;rim.push([Math.cos(a)*.52,Math.sin(a)*.46]);}
 const rx=rim[14][0],ry0=rim[14][1],lx=rim[0][0],ly0=rim[0][1];
 for(let j=1;j<=4;j++){const u=j/5;rim.push([lerp(rx,0,u),lerp(ry0,.22,u)-.19*Math.sin(u*Math.PI)]);}
 rim.push([0,.22]);
 for(let j=1;j<=4;j++){const u=j/5;rim.push([lerp(0,lx,u),lerp(.22,ly0,u)-.19*Math.sin(u*Math.PI)]);}
 const N=rim.length,pos=[0,-.08,.095, 0,-.08,-.025],idx=[];
 for(let i=0;i<N;i++)pos.push(rim[i][0],rim[i][1],.022);
 for(let i=0;i<N;i++)pos.push(rim[i][0],rim[i][1],-.022);
 for(let i=0;i<N;i++){const a=2+i,b=2+(i+1)%N,c=2+N+i,d=2+N+(i+1)%N;idx.push(0,a,b, 1,d,c, a,c,d, a,d,b);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setIndex(idx);g.computeVertexNormals();return g;})();
// Thracian forward-curling Phrygian-horn / palmette ridge akroterion crest (base y=0, forward curl toward +z at y=1)
const DAKROTERION=(()=>{const RINGS=8,SEG=6,pos=[],idx=[];
 for(let r=0;r<=RINGS;r++){const t=r/RINGS,cy=t,cz=-.05*Math.sin(t*Math.PI)+.32*Math.pow(t,2.3);
  const wx=Math.max(.02,(1-.84*Math.pow(t,1.3))*(.28+.11*Math.sin(t*Math.PI*1.35))),wz=Math.max(.016,(1-.82*Math.pow(t,1.3))*.16);
  for(let s=0;s<SEG;s++){const a=s/SEG*TAU;pos.push(Math.cos(a)*wx,cy,cz+Math.sin(a)*wz);}}
 const tipIdx=pos.length/3;pos.push(0,1.03,.34, 0,0,0);
 for(let r=0;r<RINGS;r++)for(let s=0;s<SEG;s++){const a=r*SEG+s,b=r*SEG+(s+1)%SEG,c=(r+1)*SEG+s,d=(r+1)*SEG+(s+1)%SEG;idx.push(a,b,d, a,d,c);}
 for(let s=0;s<SEG;s++){idx.push(RINGS*SEG+s,RINGS*SEG+(s+1)%SEG,tipIdx);idx.push(tipIdx+1,(s+1)%SEG,s);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setIndex(idx);g.computeVertexNormals();return g;})();
// Custom botanical pleached-tree primitives (unit scale, outward CCW winding)
// 1. Fluted 5-buttress-root, twin-inosculated living Pillar-Fig trunk curving gracefully inward (+z*0.26 at y=1)
const DPLEACHTRUNK=(()=>{const RINGS=9,SEG=10,pos=[],uv=[],idx=[];
 for(let r=0;r<=RINGS;r++){const t=r/RINGS,cy=t,cz=.26*Math.pow(t,1.55),cx=.035*Math.sin(t*Math.PI*1.6);
  const baseR=1-.42*Math.pow(t,.72);
  for(let s=0;s<=SEG;s++){const u=s/SEG,a=u*TAU;
   const buttress=Math.pow(1-t,2.4)*.44*Math.max(0,Math.cos(5*a+.35));
   const braid=.14*Math.sin(2*a+t*3.6)*(1-.25*t);
   const rad=Math.max(.34,baseR*(1+buttress+braid));
   pos.push(cx+Math.cos(a)*rad,cy,cz+Math.sin(a)*rad);uv.push(u*2,t*2.5);}}
 const stride=SEG+1;
 for(let r=0;r<RINGS;r++)for(let s=0;s<SEG;s++){const a=r*stride+s,b=a+1,c=(r+1)*stride+s,d=c+1;idx.push(a,c,d, a,d,b);}
 const botC=pos.length/3;pos.push(0,0,0);uv.push(.5,0);
 const topC=pos.length/3;pos.push(0,1,.26);uv.push(.5,2.5);
 for(let s=0;s<SEG;s++){idx.push(botC,s,s+1);const tc=RINGS*stride+s;idx.push(topC,tc+1,tc);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setIndex(idx);g.computeVertexNormals();return g;})();
// 2. Sinuous arched living pleached branch / aerial root bough (x=-0.5..+0.5, upward arch y=0.14*sin(pi*u))
const DPLEACHBOUGH=(()=>{const RINGS=8,SEG=7,pos=[],uv=[],idx=[];
 for(let r=0;r<=RINGS;r++){const u=r/RINGS,cx=u-.5,cy=.14*Math.sin(u*Math.PI),cz=.042*Math.sin(u*TAU);
  const rad=1-.18*Math.abs(u-.5)+.16*Math.pow(Math.sin(u*Math.PI*3),2);
  for(let s=0;s<=SEG;s++){const v=s/SEG,a=v*TAU;
   pos.push(cx,cy+Math.cos(a)*rad,cz+Math.sin(a)*rad);uv.push(v,u*2);}}
 const stride=SEG+1;
 for(let r=0;r<RINGS;r++)for(let s=0;s<SEG;s++){const a=r*stride+s,b=a+1,c=(r+1)*stride+s,d=c+1;idx.push(a,b,d, a,d,c);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setIndex(idx);g.computeVertexNormals();return g;})();
// 3. 7-plane 3D domed botanical leaf-spray cloud with spherical outward normals (zero slab / zero X-star silhouette)
const DLEAFCLUMP=(()=>{const pos=[],nor=[],uv=[];
 const cards=[
  [0,.18,0, 1,0,0, 0,.16,.99, 1.02],
  [0,.16,0, -.5,.12,.86, -.85,.22,-.48, .96]
 ];
 for(let k=0;k<5;k++){
  const az=k/5*TAU+.28,tilt=.82+(k%2)*.18,ca=Math.cos(az),sa=Math.sin(az),ct=Math.cos(tilt),st2=Math.sin(tilt);
  cards.push([ca*.16,(k%2)*.07-.02,sa*.16, -sa,0,ca, -ct*ca,st2,-ct*sa, .94]);
 }
 for(const C0 of cards){
  const [cx,cy,cz,ux,uy,uz,vx,vy,vz,sc]=C0;
  const ul=Math.hypot(ux,uy,uz)||1,vl=Math.hypot(vx,vy,vz)||1;
  const U=[ux/ul*sc*.5,uy/ul*sc*.5,uz/ul*sc*.5],V=[vx/vl*sc*.5,vy/vl*sc*.5,vz/vl*sc*.5];
  const P=[[-1,-1,0,0],[1,-1,1,0],[1,1,1,1],[-1,1,0,1]].map(q=>[cx+U[0]*q[0]+V[0]*q[1],cy+U[1]*q[0]+V[1]*q[1],cz+U[2]*q[0]+V[2]*q[1],q[2],q[3]]);
  for(const i of[0,1,2,0,2,3]){
   const p=P[i],ny=p[1]*1.45+.58,nl=Math.hypot(p[0],ny,p[2])||1;
   pos.push(p[0],p[1],p[2]);nor.push(p[0]/nl,ny/nl,p[2]/nl);uv.push(p[3],p[4]);
  }
 }
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));return g;})();
// 4. Crossed hanging aerial rootlet / vine curtain (top at y=0, hangs down to y=-1)
const DVINEHANG=(()=>{const pos=[],nor=[],uv=[];
 for(let k=0;k<2;k++){const a=k*Math.PI*.5+.35,ca=Math.cos(a),sa=Math.sin(a);
  const P=[[-.5,0,0,1],[.5,0,1,1],[.5,-1,1,0],[-.5,-1,0,0]].map(q=>[ca*q[0],q[1],sa*q[0],q[2],q[3]]);
  for(const i of[0,1,2,0,2,3]){pos.push(P[i][0],P[i][1],P[i][2]);nor.push(-sa,.35,ca);uv.push(P[i][3],P[i][4]);}}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));return g;})();
// 5. Sculpted 2-tier 12-frond ground fern / broadleaf rosette (base y=0, arching outward to r=1, h=1)
const DFERNROSETTE=(()=>{const pos=[],nor=[],uv=[],idx=[];
 for(let tier=0;tier<2;tier++){const n=tier===0?7:5,len=tier===0?1.0:.68,rise=tier===0?.62:.95,wid=tier===0?.24:.19;
  for(let k=0;k<n;k++){const a=(k+(tier*.5))/n*TAU,ca=Math.cos(a),sa=Math.sin(a),tx=-sa,tz=ca;
   const base=pos.length/3;
   const pts=[[0,.04,0,.5,.5],[ca*len*.46,rise*.78,sa*len*.46,.5,.72],[ca*len,rise*.52,sa*len,.5,.95]];
   pos.push(pts[0][0],pts[0][1],pts[0][2], pts[1][0]-tx*wid,pts[1][1],pts[1][2]-tz*wid, pts[1][0]+tx*wid,pts[1][1],pts[1][2]+tz*wid, pts[2][0],pts[2][1],pts[2][2]);
   for(let j=0;j<4;j++){nor.push(ca*.35,.92,sa*.35);uv.push(.35+(j===1?-.18:j===2?.18:0),.35+j*.15);}
   idx.push(base,base+2,base+1, base+1,base+2,base+3);}}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setIndex(idx);return g;})();

// ---------------------------------------------------------------- kit items
kdef('dEarth',VBOX,MAT.dRammed);kdef('dEarthBat',VBATTER,MAT.dRammed);kdef('dEarthDrum',DDRUM,MAT.dRammed);kdef('dEarthDrumB',DDRUMB,MAT.dRammed);kdef('dEarthDome',DDOMELOW,MAT.dRammed);
kdef('dRelief',VBOX,MAT.dRelief);kdef('dReliefTq',VBOX,MAT.dReliefTq);kdef('dDecoPanel',VPLANE,MAT.dDecoPanel);kdef('dChecker',VBOX,MAT.dChecker);kdef('dDecoPanelB',VPLANE,MAT.dDecoPanelB);kdef('dReliefRd',VBOX,MAT.dReliefRd);kdef('dReliefCh',VBOX,MAT.dReliefCh);kdef('dReliefBat',VBATTER,MAT.dRelief);kdef('dReliefDrum',DDRUM,MAT.dRelief);
kdef('dRenderDrum',DDRUM,MAT.dRender);kdef('dRenderRDrum',DDRUM,MAT.dRenderR);kdef('dRenderB',VBOX,MAT.dRender);kdef('dRenderRB',VBOX,MAT.dRenderR);kdef('dBlockB',VBOX,MAT.dBlock);kdef('dEarthE',VBOX,MAT.dBancoE);kdef('dEarthBatE',VBATTER,MAT.dBancoE);
kdef('dStoneDrum',DDRUM,MAT.stone);kdef('dStoneDrumB',DDRUMB,MAT.stone);kdef('dStoneDome',DDOMELOW,MAT.stone);kdef('dStonePyr',VPYR,MAT.stone);
kdef('dMural',VPLANE,MAT.dMuralP);kdef('dMuralB',VBOX,MAT.dMural);for(const v of[1,2,3,4,5,6,7]){kdef('dMural'+v,VPLANE,MAT['dMuralP'+v]);kdef('dMuralB'+v,VBOX,MAT['dMural'+v]);}
const DMURALS=['dMural','dMural1','dMural2','dMural3','dMural4','dMural5','dMural6','dMural7'],DMURALBS=['dMuralB','dMuralB1','dMuralB2','dMuralB3','dMuralB4','dMuralB5','dMuralB6','dMuralB7'];
kdef('dBanner',VPLANE,MAT.dBanner);
kdef('dTurf',VBOX,MAT.dTurf);kdef('dTurfDome',DDOMELOW,MAT.dTurf);kdef('dTurfDrum',DDRUMB,MAT.dTurf);kdef('dTurfCone',DCONESH,MAT.dTurf);
kdef('dWoodDrum',DDRUM,MAT.woodV);kdef('dStaveDrum',new THREE.CylinderGeometry(1,1,1,18).translate(0,.5,0),MAT.woodV);
kdef('dConeSh',DCONESH,MAT.shingle);kdef('dConeT',DCONESH,MAT.thatch);kdef('dConeTile',DCONESH,MAT.dTile);kdef('dConeCu',DCONESH,MAT.verdigris);kdef('dConeScrap',DCONESH,MAT.corrugate);
kdef('dTile',VBOX,MAT.dTile);kdef('dGableTile',VGABLE,MAT.dTile);kdef('dHipTile',VHIP,MAT.dTile);kdef('dPyrTile',VPYR,MAT.dTile);
kdef('dMosaic',VBOX,MAT.dMosaic);kdef('dGilt',VBOX,MAT.dGilt);kdef('dGiltDome',VDOME,MAT.dGilt);kdef('dGiltBall',VBALL,MAT.dGilt);
kdef('dGiltDisc',DGILTDISC,MAT.dGilt);kdef('dBronzeDisc',DGILTDISC,MAT.iron);kdef('dGiltRing',DRING,MAT.dGilt);kdef('dGiltRay',DGILTRAY,MAT.dGilt);
kdef('dEyeSclera',DEYELENS,MAT.plaster);kdef('dEyeIris',DEYELENS,MAT.dTurqGlaze);kdef('dEyePupil',DEYELENS,MAT.dObsidian);kdef('dEyeLid',DEYELID,MAT.dGilt);
kdef('dGlazeTun',DGLAZETUN,MAT.dGlaze);kdef('dGlazeBox',VBOX,MAT.dGlaze);kdef('dGlazeDrum',DDRUM,MAT.dGlaze);
kdef('dBiogel',VBOX,MAT.dBiogel);kdef('dBiogelBall',VBALL,MAT.dBiogel);kdef('dBiogelDrum',DDRUM,MAT.dBiogel);
kdef('dDoricCol',DDORICCOL,MAT.stone);kdef('dDoricColW',DDORICCOL,MAT.woodV);
kdef('dPeltaGilt',DPELTA,MAT.dGilt);kdef('dPeltaCu',DPELTA,MAT.verdigris);
kdef('dAkroterion',DAKROTERION,MAT.dGilt);kdef('dAkroterionCu',DAKROTERION,MAT.verdigris);
kdef('dPleachTrunk',DPLEACHTRUNK,MAT.dBarkLiving);kdef('dPleachBough',DPLEACHBOUGH,MAT.dBarkLiving);
kdef('dLeafClump',DLEAFCLUMP,MAT.dLeaf);kdef('dVineHang',DVINEHANG,MAT.dVine);kdef('dFernRosette',DFERNROSETTE,MAT.dLeaf);
kdef('dPanelDome',VDOME,MAT.white);kdef('dRustDome',VDOME,MAT.rust);kdef('dPanelDrum',DDRUM,MAT.white);kdef('dRustDrum',DDRUM,MAT.rust);
kdef('dGlow',VBOX,MAT.dGod);kdef('dGlowDay',VBOX,MAT.dGodDay);kdef('dGodBall',VBALL,MAT.dGod);kdef('dGlassBall',VBALL,MAT.darkGlass);kdef('dGodStrip',new THREE.BoxGeometry(1,.14,.14),MAT.dGod);kdef('dGodHalo',VPLANE,MAT.dGodGlow);
MAT.dHide=MAT.dHide||new THREE.MeshStandardMaterial({color:0xffffff,roughness:.85,metalness:0});   // animal hide: tinted per instance
kdef('dHideBall',VBALL,MAT.dHide);kdef('dHideCone',VCONE,MAT.dHide);kdef('dHideBox',VBOX,MAT.dHide);kdef('dHideDrum',DDRUM,MAT.dHide);
kdef('dRing',DRING,MAT.iron);kdef('dRopeRing',DRING,MAT.tarp);
// what the hour toggles (see 94-dalab-light.js): The God's light and the hearth fires by night, dark glass by day
const DNIGHT_ITEMS=['dGlow','dGodBall','dGodStrip','dGodHalo','fireWin','ember','emberB'];
const DDAY_ITEMS=['dGlowDay','dGlassBall'];
