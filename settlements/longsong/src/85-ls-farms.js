// ================================================================= HOST — the farms and the gardens, drawn from the plan
// [draw] ROOMS.md section 5; the records are 40b-ls-farms.js (LS.FARMS), the crops the Crops kit's (kits/crops). Every
// group is a core/tags record (class feature, types farm) before it is drawn; nothing here decides where a thing goes.
//   the fields' ground   one merged mesh: each strip, terrace, pool and bed draped over the land, coloured by its crop
//                        (the library's tilled soil under it), furrows across its rows
//   the crops            the library's crop and orchard cards (materials.json c_*) in one atlas, crossed cards, one draw;
//                        a crop's card is the Crops kit's own (CROPS.BY_ID[id].card) where the atlas has it
//   the walls            dry stone round the groups and between their strips, the terraces' risers (ARCH drystone)
//   the works            the leat and the tail race, the tsampa mill's wheel and the paper mill's, the threshing floors,
//                        the field shrines, the bee wall, the dye house's drying poles, the herders' tents and pens
//   the herds            yak and dzo as placeholder figures (instanced) until the fauna kit has a yak
// Its own seeds through core/rand (KRAND.hash of the group, the cell and the index), never a running stream.
const FARMDRAW=(function(){const F=LS.FARMS,SEED=KRAND.child(5150,'longsong-farms');
 const u=(...a)=>KRAND.unit(KRAND.hash(SEED,...a));
 const C=h=>new THREE.Color(h).convertSRGBToLinear();
 // ---------------------------------------------------------------- what a crop looks like: its ground's colour, its card, its height, its spacing
 const TONE={frostoat:0xb4ae64,emmer:0xc4a85a,'basin-amaranth':0x9a4a44,'wild-rice':0x5e8a5a,'helix-bean':0x5a7438,frostroot:0x6a8444,flax:0x7088b0,
  fallow:0x8a7c5c,saffron:0x7a62a0,tea:0x3a5630,greens:0x587e38,murnong:0x6e8e44,'umbel-seed':0xa8a868,fiddlehead:0x46723a,'monks-sage':0x84947a,
  woad:0xb8b444,broom:0xc8b444,'snow-lotus':0xc8ccc0,'valley-ginseng':0x46663a,'sky-poppy':0x6688bc,camphor:0x46663a,'chalice-grass':0x94aa9c};
 // the atlas: one cell per card family (materials.json); a crop takes the Crops kit's card when the atlas has it
 const CELLS=['c_grain','c_bean','c_clover','c_flax','c_plume','c_saffron','c_woad','c_tea','c_greens','c_rosette','c_orchard','c_blossom','c_weeper','c_juniper','c_sage','c_broom'];
 const LIBS={};CELLS.forEach((f,i)=>{const L=(typeof KMAT!=='undefined'&&KMAT.mode==='lib')?KMAT.packed('longsong',f):null;if(L)LIBS[L.lib]=i;});
 const FALL={'umbel-seed':'c_sage','snow-lotus':'c_rosette','valley-ginseng':'c_greens','sky-poppy':'c_flax',camphor:'c_orchard','chalice-grass':'c_grain',
  fiddlehead:'c_greens',greens:'c_greens',apricot:'c_orchard',crabapple:'c_orchard',persimmon:'c_orchard',mulberry:'c_orchard',cherry:'c_blossom',willow:'c_weeper',juniper:'c_juniper','monks-sage':'c_sage'};
 const cellOf=id=>{const R=typeof CROPS!=='undefined'&&CROPS.BY_ID[id];if(R&&R.card&&LIBS[R.card]!=null)return LIBS[R.card];const f=FALL[id];const i=f?CELLS.indexOf(f):-1;
  return i>=0&&(typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed('longsong',f))?i:-1;};
 const HT={frostoat:1,emmer:1.1,'basin-amaranth':1.5,'wild-rice':1.1,'helix-bean':.8,frostroot:.5,flax:.8,saffron:.35,tea:1.1,greens:.5,murnong:.4,'umbel-seed':.9,
  fiddlehead:.6,'monks-sage':.6,woad:.8,broom:1.2,'snow-lotus':.4,'valley-ginseng':.5,'sky-poppy':.7,camphor:2.4,'chalice-grass':1.3};
 const STEP=o=>o.kind==='beds'?1.1:o.kind==='pools'?1.6:o.id==='tea-garden'?1.5:2.3;
 // ---------------------------------------------------------------- the records
 const FREC={};
 F.GROUPS.forEach(o=>{const cx=(o.x0+o.x1)/2,cz=(o.z0+o.z1)/2;let lo=1e9;for(const a of [0,.5,1])for(const b of [0,.5,1])lo=Math.min(lo,terrainH(lerp(o.x0,o.x1,a),lerp(o.z0,o.z1,b)));
  const kind=o.kind==='orchard'?'orchard':o.kind==='grove'?'grove':o.kind==='pasture'?'pasture':o.kind==='beds'?'garden':'field';
  const rec={name:o.name,cls:'feature',kind,key:'longsong_farm_'+o.id,x:cx,z:cz,y:lo-1.5,r:Math.hypot(o.x1-o.x0,o.z1-o.z0)/2,h:kind==='pasture'?260:o.kind==='grove'?18:o.kind==='orchard'?10:o.id==='terraces-south'||o.id==='tea-garden'?40:8,
   tags:{culture:'order',types:kind==='garden'||kind==='orchard'?['farm','park']:['farm']},note:o.who?'worked by '+o.who:null};
  REGISTER(rec);FREC[o.id]=rec;});
 // ---------------------------------------------------------------- the fields' ground: one mesh
 // the year (40b F.stage): each annual crop its calendar slot (0: what stands all year), its stage set each frame as uniforms
 const CAL=['(standing)'];F.GROUPS.forEach(o=>{if(o.kind==='strips'||o.kind==='terraces'||o.kind==='pools'||o.kind==='beds')F.strips(o).forEach(s=>{
  if(s.crop&&!F.PERENNIAL.has(s.crop)&&CAL.indexOf(s.crop)<0)CAL.push(s.crop);});});
 const calOf=c=>Math.max(0,CAL.indexOf(c)),NCAL=32,U={uH:{value:new Array(NCAL).fill(1)},uRipe:{value:new Array(NCAL).fill(0)},uSoil:{value:new Array(NCAL).fill(0)}};
 let CURC=0;
 const pos=[],col=[],uv=[],row=[],idx=[],gcal=[];const tc=new THREE.Color();const padG=()=>{while(gcal.length<pos.length/3)gcal.push(CURC);};
 const sheet=(x0,x1,z0,z1,step,hAt,tone,rowOf,wet)=>{const nx=Math.max(1,Math.ceil((x1-x0)/step)),nz=Math.max(1,Math.ceil((z1-z0)/step)),o=pos.length/3;
  for(let j=0;j<=nz;j++)for(let i=0;i<=nx;i++){const x=lerp(x0,x1,i/nx),z=lerp(z0,z1,j/nz),n=fbm(x*.05,z*.05,77,2)-.5;
   pos.push(x,hAt(x,z),z);tc.set(tone).convertSRGBToLinear().multiplyScalar(.9+n*.5);col.push(tc.r,tc.g,tc.b);uv.push(x/4,z/4);row.push(wet?-1:rowOf(x,z));}
  for(let j=0;j<nz;j++)for(let i=0;i<nx;i++){const a=o+j*(nx+1)+i,b=a+nx+1;idx.push(a,b,a+1,b,b+1,a+1);}};
 const lift=.14;
 // a bed is level: it stands on a terrace's tread (the physic terraces' five) or nowhere. Its ground over five points; a
 // bed whose ground falls more than 0.4 m across it is on a riser and is not made (2026-10-19: they draped over the risers)
 const bedLevel=s=>{const H=[[s.x0,s.z0],[s.x1,s.z0],[s.x0,s.z1],[s.x1,s.z1],[(s.x0+s.x1)/2,(s.z0+s.z1)/2]].map(p=>terrainH(p[0],p[1]));
  const lo=Math.min(...H),hi=Math.max(...H);return hi-lo>.4?null:{lo,hi,y:hi+.3};};
 F.GROUPS.forEach(o=>{if(!(o.kind==='strips'||o.kind==='terraces'||o.kind==='pools'||o.kind==='beds'))return;
  F.strips(o).forEach(s=>{const tone=TONE[s.crop]==null?0x7a6a4a:TONE[s.crop],st=Math.min(3,(s.x1-s.x0)/2,(s.z1-s.z0)/2);
   if(o.kind==='pools')return;   // its water is core/water's (89w), in the basin the stage cuts (45: poolCut)
   const ns=o.run!=='ew'&&o.kind!=='terraces';
   CURC=calOf(s.crop);
   if(o.kind==='beds'){const L=bedLevel(s);if(L)sheet(s.x0,s.x1,s.z0,s.z1,st,()=>L.y,tone,x=>x,false);padG();return;}
   sheet(s.x0,s.x1,s.z0,s.z1,st,(x,z)=>terrainH(x,z)+lift,tone,ns?(x=>x):((x,z)=>z),false);padG();});});
 CURC=0;padG();
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('color',new THREE.Float32BufferAttribute(col,3));
 g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setAttribute('aRow',new THREE.Float32BufferAttribute(row,1));g.setAttribute('aCal',new THREE.Float32BufferAttribute(gcal,1));g.setIndex(idx);g.computeVertexNormals();
 const TL=(typeof KMAT!=='undefined'&&KMAT.mode==='lib')?KMAT.packed('longsong','tilled'):null,TT=TL?KMAT.textures(TL,{aniso:8}):null;
 const gm=new THREE.MeshLambertMaterial({vertexColors:true,map:TT?TT.map:null,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2});
 // the furrows: across the rows (aRow is the coordinate across them), every 0.8 m; a pool's water (aRow -1) is left smooth
 // the year: a strip's earth showing as its crop is ploughed in and sown (uSoil), its straw as it ripens and is cut (uRipe)
 gm.onBeforeCompile=sh=>{sh.uniforms.uRipe=U.uRipe;sh.uniforms.uSoil=U.uSoil;
  sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nattribute float aRow;attribute float aCal;varying float vRow;varying float vDist;varying float vRipeG;varying float vSoil;uniform float uRipe['+NCAL+'];uniform float uSoil['+NCAL+'];')
   .replace('#include <begin_vertex>','#include <begin_vertex>\nvRow=aRow;{int ci=int(aCal+.5);vRipeG=uRipe[ci];vSoil=uSoil[ci];}')
   .replace('#include <project_vertex>','#include <project_vertex>\nvDist=-mvPosition.z;');
  sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nvarying float vRow;varying float vDist;varying float vRipeG;varying float vSoil;')
   .replace('#include <map_fragment>',TT?'#include <map_fragment>\ndiffuseColor.rgb*=1.9;':'#include <map_fragment>')
   .replace('#include <color_fragment>','#include <color_fragment>\ndiffuseColor.rgb=mix(diffuseColor.rgb,vec3(.62,.5,.24),vRipeG*.55);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.2,.13,.08),vSoil*.8);\nif(vRow>-.5){float f=abs(fract(vRow/0.8)-.5)*2.;float k=1.-smoothstep(40.,160.,vDist);diffuseColor.rgb*=mix(1.,mix(.72,1.06,smoothstep(.15,.6,f)),k);}');};
 gm.customProgramCacheKey=()=>'ls-fields-y'+(TT?'t':'');
 const ground=new THREE.Mesh(g,gm);ground.userData.host=true;ground.userData.arch=true;ground.userData.cls='feature';ground.userData.inspectLabel='The fields (the Order\'s and its tenants\')';scene.add(ground);

 // ---------------------------------------------------------------- the crops and the trees: the cards
 const cards={pos:[],nor:[],uv:[],col:[],cal:[]};let nCards=0;
 const CW=512,cv=document.createElement('canvas');cv.width=CW*4;cv.height=CW*4;const g2=cv.getContext('2d');
 const atlas=new THREE.CanvasTexture(cv);atlas.encoding=THREE.sRGBEncoding;atlas.anisotropy=4;
 CELLS.forEach((f,i)=>{const L=(typeof KMAT!=='undefined'&&KMAT.mode==='lib')?KMAT.packed('longsong',f):null;if(!L)return;
  KMAT.image(L,img=>{const c=L.cell,dx=(i%4)*CW,dy=Math.floor(i/4)*CW;
   if(c&&c.length===4){const iw=img.naturalWidth||img.width||CW,ih=img.naturalHeight||img.height||CW;
    g2.drawImage(img,c[0]*iw,c[1]*ih,(c[2]-c[0])*iw,(c[3]-c[1])*ih,dx,dy,CW,CW);}
   else g2.drawImage(img,dx,dy,CW,CW);
   atlas.needsUpdate=true;});});
 const cellUV=i=>{const cx=i%4,cy=Math.floor(i/4),e=3/(CW*4);return [cx/4+e,1-(cy+1)/4+e,(cx+1)/4-e,1-cy/4-e];};
 const quadC=(P,n,cell,k)=>{const U=cellUV(cell),T=[[U[0],U[1]],[U[2],U[1]],[U[2],U[3]],[U[0],U[3]]];
  for(const j of [0,1,2,0,2,3]){cards.pos.push(P[j][0],P[j][1],P[j][2]);cards.nor.push(n[0],n[1],n[2]);cards.uv.push(T[j][0],T[j][1]);cards.col.push(k,k,k);cards.cal.push(CURC,P[0][1]);}};
 // a plant as crossed upright cards (n of them), base x,y,z, width w, height h, yaw a
 const cross=(x,y,z,w,h,a,cell,k,n)=>{n=n==null?2:n;nCards++;for(let q=0;q<n;q++){const b=a+q*Math.PI/n,ux=Math.cos(b)*w/2,uz=Math.sin(b)*w/2;
  quadC([[x-ux,y,z-uz],[x+ux,y,z+uz],[x+ux,y+h,z+uz],[x-ux,y+h,z-uz]],[-Math.sin(b),0,Math.cos(b)],cell,k);}};
 F.GROUPS.forEach((o,gi)=>{if(!(o.kind==='strips'||o.kind==='terraces'||o.kind==='pools'||o.kind==='beds'))return;const step=STEP(o);
  F.strips(o).forEach(s=>{if(s.crop==='fallow')return;const cell=cellOf(s.crop);if(cell<0)return;CURC=calOf(s.crop);const h=HT[s.crop]==null?.8:HT[s.crop],base=o.kind==='pools'?.12:lift;
   const BL=o.kind==='beds'?bedLevel(s):null;if(o.kind==='beds'&&!BL)return;
   const nx=Math.max(1,Math.floor((s.x1-s.x0)/step)),nz=Math.max(1,Math.floor((s.z1-s.z0)/(o.id==='tea-garden'?o.rows:step)));
   for(let j=0;j<nz;j++)for(let i=0;i<nx;i++){const k=j*nx+i,x=s.x0+(i+.5+(u(gi,s.i,k,1)-.5)*.6)*(s.x1-s.x0)/nx,z=s.z0+(j+.5+(u(gi,s.i,k,2)-.5)*.6)*(s.z1-s.z0)/nz;
    const y=BL?BL.y:o.kind==='pools'?poolLevel(s)-.05:terrainH(x,z)+base;
    cross(x,y-.05,z,h*1.2*(.85+.3*u(gi,s.i,k,3)),h*(.85+.3*u(gi,s.i,k,4)),u(gi,s.i,k,5)*Math.PI,cell,.82+.18*u(gi,s.i,k,6));}});});
 CURC=0;
 // the trees: orchards and groves (branching trunks & boughs with layered foliage clusters; bamboo drawn as multi-tiered canes below)
 const TREES=[];
 const limbBox=(x0,y0,z0,x1,y1,z1,r,col)=>{const dx=x1-x0,dy=y1-y0,dz=z1-z0,hz=Math.hypot(dx,dz)||1e-4,L=Math.hypot(hz,dy);if(L<.05)return;
  const n=Math.max(2,Math.ceil(L/.85));for(let s=0;s<n;s++){const t=(s+.5)/n,rt=r*(1-.45*t);
   ARCH.cyl('wood',x0+dx*t,y0+dy*(s/n),z0+dz*t,rt,rt*.82,Math.max(.22,Math.abs(dy)/n+.28),{seg:5,col});}};
 F.GROUPS.forEach(o=>{if(o.kind!=='orchard'&&o.kind!=='grove')return;F.trees(o).forEach((t,k)=>{
  // Keep orchard & willow trees clear of the waterwheels, canal raceways, and the tsampa millhouse
  if(F.WHEELS.some(w=>Math.hypot(t.x-w.x,t.z-w.z)<7.5)||Math.hypot(t.x-F.MILL.x,t.z-F.MILL.z)<8.5)return;
  if(t.crop==='bamboo'){TREES.push(t);return;}const cell=cellOf(t.crop);if(cell<0)return;
  const y=terrainH(t.x,t.z),weep=t.crop==='willow',big=weep?1.35:1.05,H=4.8*t.s*big,W=4.2*t.s*big,wc=weep?0x584434:0x4e3a2c;
  const hTrunk=H*(weep?.42:.38),r0=.2*t.s*big;
  ARCH.cyl('wood',t.x,y-.25,t.z,r0*1.25,r0*.72,hTrunk+.25,{seg:7,col:wc});
  const nb=weep?6:5,a0=u(9,t.x|0,t.z|0)*Math.PI*2,kk=.84+.16*u(10,t.x|0,t.z|0);
  for(let b=0;b<nb;b++){const a=a0+b/nb*Math.PI*2+(u(11,k,b,1)-.5)*.45,reach=W*(.32+.18*u(11,k,b,2)),topY=y+hTrunk+H*(weep?.26:.22)+H*.12*u(11,k,b,3);
   const bx=t.x+Math.cos(a)*reach,bz=t.z+Math.sin(a)*reach;
   limbBox(t.x,y+hTrunk*.88,t.z,bx,topY,bz,r0*.45,wc);
   if(weep){const hangH=H*(.46+.16*u(11,k,b,4));
    cross(bx,topY-hangH*.88,bz,W*.34,hangH,a+.3,cell,kk*(.92+.1*u(11,k,b,5)),2);
    cross(t.x+Math.cos(a)*reach*.55,topY-hangH*.62,t.z+Math.sin(a)*reach*.55,W*.3,hangH*.78,a+1.1,cell,kk,2);}
   else{cross(bx,topY-H*.16,bz,W*.46,H*.42,a+.4,cell,kk*(.9+.12*u(11,k,b,5)),3);}}
  cross(t.x,y+hTrunk+(weep?H*.02:H*.1),t.z,W*(weep?.42:.54),H*(weep?.52:.48),a0+.7,cell,kk*1.04,3);});});
 // the chorten garden's junipers and incense cedars, between the rows of chortens
 {const G=LS.CHORTEN_GARDEN,cell=cellOf('juniper');if(cell>=0)for(let k=0;k<28;k++){const x=lerp(G.x0+4,G.x1-4,u(31,k,1)),z=lerp(G.z0+4,G.z1-4,u(31,k,2));
   const rowZ=r=>G.z0+10+r*(G.z1-G.z0-20)/(G.rows-1);let near=false;for(let r=0;r<G.rows;r++)if(Math.abs(z-rowZ(r))<3.2)near=true;if(near)continue;
   const y=terrainH(x,z),s=.85+.65*u(31,k,3),a0=u(31,k,4)*Math.PI;
   ARCH.cyl('wood',x,y-.2,z,.14*s,.05*s,3.4*s,{seg:6,col:0x4a3628});
   for(let tier=0;tier<3;tier++){const f=tier/2,tw=(2.4-1.0*f)*s,th=(2.1-.45*f)*s;cross(x,y+(.25+1.15*tier)*s,z,tw,th,a0+tier*.9,cell,1.35+.12*tier,3);}}}
 // the held cherry's crown (64's Garden of Held Water)
 {const Hc=LS.HELD.cherry,cell=cellOf('cherry');if(cell>=0){const a0=.3;
  for(let b=0;b<5;b++){const a=a0+b/5*Math.PI*2;cross(Hc.x+Math.cos(a)*1.6,LS.ROCK.top+1.9,Hc.z+Math.sin(a)*1.6,3.2,2.8,a,cell,1.02,3);}
  cross(Hc.x,LS.ROCK.top+2.6,Hc.z,3.8,3.2,.8,cell,1.06,3);}}
 // the field shrines' juniper sprigs
 F.SHRINES.forEach((S,k)=>{const cell=cellOf('juniper');if(cell>=0)cross(S.x,terrainH(S.x,S.z)+2.3,S.z,1.3,1.5,k,cell,1.4,3);});
 // the bamboo: dense canes in clumps (instanced), with multi-tiered foliage sprays from mid-culm to tip
 let canes=null;
 if(TREES.length){const P=[],cell=cellOf('willow');TREES.forEach((t,k)=>{const y=terrainH(t.x,t.z);for(let q=0;q<9;q++){const a=u(41,k,q,1)*6.28,r=u(41,k,q,2)*1.05,H=(8.5+5.5*u(41,k,q,3))*t.s;
   const cx=t.x+Math.cos(a)*r,cz=t.z+Math.sin(a)*r,lean=(u(41,k,q,4)-.5)*.14;
   P.push([cx,y-.2,cz,H,lean]);
   if(cell>=0&&q%2===0){for(let tr=0;tr<3;tr++){const yf=y+H*(.46+.2*tr);cross(cx+lean*H*(.5+.2*tr),yf-1.1*t.s,cz+lean*.7*H*(.5+.2*tr),1.9*t.s,2.3*t.s,a+tr*1.1,cell,.82+.08*tr,2);}}}
  if(cell>=0)cross(t.x,y+5.2*t.s,t.z,2.8*t.s,3.6*t.s,u(41,k,9)*Math.PI,cell,.88,3);});
  const cg=new THREE.CylinderGeometry(.032,.055,1,6,1);cg.translate(0,.5,0);const cm=new THREE.MeshLambertMaterial({color:0x8ab07a});
  canes=new THREE.InstancedMesh(cg,cm,P.length);const M=new THREE.Matrix4(),Q=new THREE.Quaternion(),E=new THREE.Euler(),S=new THREE.Vector3(),V=new THREE.Vector3();
  P.forEach((p,i)=>{E.set(p[4],0,p[4]*.7);Q.setFromEuler(E);S.set(1,p[3],1);V.set(p[0],p[1],p[2]);M.compose(V,Q,S);canes.setMatrixAt(i,M);});
  canes.userData.host=true;canes.userData.arch=true;canes.userData.cls='flora';canes.userData.inspectLabel='The bamboo grove (the paper mill\'s canes)';scene.add(canes);}
 let cardMesh=null;
 if(cards.pos.length){const cg=new THREE.BufferGeometry();cg.setAttribute('position',new THREE.Float32BufferAttribute(cards.pos,3));cg.setAttribute('normal',new THREE.Float32BufferAttribute(cards.nor,3));
  cg.setAttribute('uv',new THREE.Float32BufferAttribute(cards.uv,2));cg.setAttribute('color',new THREE.Float32BufferAttribute(cards.col,3));
  cg.setAttribute('aCal',new THREE.Float32BufferAttribute(cards.cal,2));
  const cm=new THREE.MeshLambertMaterial({map:atlas,vertexColors:true,alphaTest:.42,side:THREE.DoubleSide});
  // the year: a crop's cards drawn to its height (from their foot, aCal.y) and turned to straw as it ripens
  cm.onBeforeCompile=sh=>{sh.uniforms.uH=U.uH;sh.uniforms.uRipe=U.uRipe;
   sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nattribute vec2 aCal;uniform float uH['+NCAL+'];uniform float uRipe['+NCAL+'];varying float vRipeC;')
    .replace('#include <begin_vertex>','#include <begin_vertex>\n{int ci=int(aCal.x+.5);transformed.y=aCal.y+(transformed.y-aCal.y)*uH[ci];vRipeC=uRipe[ci];}');
   sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nvarying float vRipeC;')
    .replace('#include <color_fragment>','#include <color_fragment>\ndiffuseColor.rgb=mix(diffuseColor.rgb,diffuseColor.rgb*vec3(1.35,1.1,.45)+vec3(.1,.07,0.),vRipeC*.85);');};
  cm.customProgramCacheKey=()=>'ls-crops-y';
  cardMesh=new THREE.Mesh(cg,cm);cardMesh.userData.host=true;cardMesh.userData.arch=true;cardMesh.userData.cls='flora';cardMesh.userData.inspectLabel='The crops and the orchards (the library\'s cards)';scene.add(cardMesh);}

 // ---------------------------------------------------------------- the walls: dry stone round the groups, between the strips, the terraces' risers
 const dry=(x0,z0,x1,z1,h,w)=>{const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.ceil(L/5)),ry=Math.atan2(-(z1-z0),x1-x0);
  for(let i=0;i<n;i++){const t=(i+.5)/n,x=lerp(x0,x1,t),z=lerp(z0,z1,t),g0=Math.min(terrainH(lerp(x0,x1,i/n),lerp(z0,z1,i/n)),terrainH(lerp(x0,x1,(i+1)/n),lerp(z0,z1,(i+1)/n)));
   ARCH.box('drystone',x,g0-.3,z,L/n+.08,h+.3+(terrainH(x,z)-g0),w,{ry,col:0xffffff,batter:.12,topCol:0xb8b4a8});}};
 F.GROUPS.forEach(o=>{if(o.kind==='pools'||o.kind==='terraces')return;F.walls(o).forEach(sg=>dry(sg[0],sg[1],sg[2],sg[3],.95,.7));});
 // the terraces' risers: between two treads, from the lower to 0.35 m over the higher (the stage's levels: 45 TERRACES);
 // round the group's edge, between the tread and the land it was cut from or built over
 const riser=(x0,z0,x1,z1,lo,hi)=>{const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.ceil(L/5)),ry=Math.atan2(-(z1-z0),x1-x0);
  for(let k=0;k<n;k++){const t=(k+.5)/n,x=lerp(x0,x1,t),z=lerp(z0,z1,t),a=lo(x,z),b=hi(x,z),y0=Math.min(a,b)-.35;
   ARCH.box('drystone',x,y0,z,L/n+.08,Math.max(a,b)+.35-y0,.9,{ry,col:0xffffff,batter:.12,topCol:0xb8b4a8});}};
 for(const id in TERRACES){const T=TERRACES[id],o=T.o,R=T.rows,lev=j=>(x=>R[j].a+R[j].b*x);
  for(let j=1;j<R.length;j++){const z=R[j].s.z0;riser(o.x0,z,o.x1,z,lev(j-1),lev(j));}
  riser(o.x0,o.z0,o.x1,o.z0,(x)=>terrainBase(x,o.z0-1.5),lev(0));riser(o.x1,o.z1,o.x0,o.z1,lev(R.length-1),(x)=>terrainBase(x,o.z1+1.5));
  R.forEach((r,j)=>{for(const xe of [o.x0,o.x1])riser(xe,r.s.z0,xe,r.s.z1,(x,z)=>r.a+r.b*xe,(x,z)=>terrainBase(xe+(xe===o.x0?-1.5:1.5),z));});}
 // the rice pools' bunds: round every pool, from the ground (its basin cut on the high side) to 0.2 m over its water
 {const o=F.group('rice-pools');F.strips(o).forEach(s=>{const y=poolLevel(s)+.2;
  for(const [x0,z0,x1,z1] of [[s.x0,s.z0,s.x1,s.z0],[s.x1,s.z0,s.x1,s.z1],[s.x1,s.z1,s.x0,s.z1],[s.x0,s.z1,s.x0,s.z0]]){const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.ceil(L/3)),ry=Math.atan2(-(z1-z0),x1-x0);
   for(let k=0;k<n;k++){const t=(k+.5)/n,x=lerp(x0,x1,t),z=lerp(z0,z1,t),g=Math.min(terrainH(x,z),poolLevel(s)-.3)-.2;ARCH.box('drystone',x,g,z,L/n+.1,y-g,.55,{ry,col:0xb8ae96,topCol:0x8a9a6a});}}});}
 // the kitchen gardens', the dye garden's and the physic terraces' beds: stone kerbs
 F.GROUPS.filter(o=>o.kind==='beds'&&o.inside).forEach(o=>F.strips(o).forEach(s=>{const L=bedLevel(s);if(!L)return;const cx=(s.x0+s.x1)/2,cz=(s.z0+s.z1)/2;
  ARCH.box('drystone',cx,L.lo-.2,cz,s.x1-s.x0+.2,L.y+.03-(L.lo-.2),s.z1-s.z0+.2,{col:0xd0ccc0,top:false});}));

 // ---------------------------------------------------------------- the water: the leat and the tail race; the mills' wheels
 // Mitered continuous drystone canal trough: exact bisector miters at every corner (including [-186, -193.5]) so zero outer
 // corner gap ever opens and water stays strictly inside the 0.72 m stone walls.
 const canal=(P,w)=>{if(P.length<2)return;const tw=.72,hw=w/2;
  const segN=[];for(let i=1;i<P.length;i++){const dx=P[i][0]-P[i-1][0],dz=P[i][1]-P[i-1][1],L=Math.hypot(dx,dz)||1;segN.push([-dz/L,dx/L]);}
  const miters=P.map((p,i)=>{const nA=segN[Math.max(0,i-1)],nB=segN[Math.min(segN.length-1,i)];
   let mx=nA[0]+nB[0],mz=nA[1]+nB[1],ml=Math.hypot(mx,mz);
   if(ml<1e-4){mx=nA[0];mz=nA[1];ml=1;}else{mx/=ml;mz/=ml;}
   const sc=1/Math.max(.38,mx*nA[0]+mz*nA[1]);return [mx*sc,mz*sc];});
  for(let i=1;i<P.length;i++){
   const a=P[i-1],b=P[i],mA=miters[i-1],mB=miters[i],nrm=segN[i-1];
   const len=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.max(1,Math.ceil(len/2.0));
   for(let k=0;k<n;k++){
    const t0=k/n,t1=(k+1)/n;
    const stAt=t=>{const x=lerp(a[0],b[0],t),z=lerp(a[1],b[1],t),y=lerp(a[3],b[3],t),mx=lerp(mA[0],mB[0],t),mz=lerp(mA[1],mB[1],t);return {x,z,y,mx,mz};};
    const s0=stAt(t0),s1=stAt(t1);
    const xm=(s0.x+s1.x)/2,zm=(s0.z+s1.z)/2;
    // Where the elevated leat crosses over the Great Gate's front causeway (|x| < 5.6, z ≈ -243), carry it as an open granite aqueduct arch so walkers pass freely underneath!
    const overCauseway=P===CANAL.leat&&Math.abs(xm)<5.6&&zm<-225&&zm>-260;
    for(const sd of [-1,1]){
     const i0=[s0.x+s0.mx*sd*hw,s0.z+s0.mz*sd*hw],o0=[s0.x+s0.mx*sd*(hw+tw),s0.z+s0.mz*sd*(hw+tw)];
     const i1=[s1.x+s1.mx*sd*hw,s1.z+s1.mz*sd*hw],o1=[s1.x+s1.mx*sd*(hw+tw),s1.z+s1.mz*sd*(hw+tw)];
     const yBot0=overCauseway?s0.y-.88:Math.min(terrainH(o0[0],o0[1]),terrainH(i0[0],i0[1]),s0.y-.65)-.35;
     const yBot1=overCauseway?s1.y-.88:Math.min(terrainH(o1[0],o1[1]),terrainH(i1[0],i1[1]),s1.y-.65)-.35;
     const yTop0=overCauseway?s0.y+.44:Math.max(terrainH(o0[0],o0[1])+.16,s0.y+.38);
     const yTop1=overCauseway?s1.y+.44:Math.max(terrainH(o1[0],o1[1])+.16,s1.y+.38);
     const fam=overCauseway?'ashlar':'drystone',cOut=overCauseway?LSP.granite:0xd8d4c8,cTop=overCauseway?LSP.granite2:0xc4bfb2;
     const nOut=[nrm[0]*sd,0,nrm[1]*sd],nIn=[-nrm[0]*sd,0,-nrm[1]*sd];
     ARCH.face(fam,[o0[0],yBot0,o0[1]],[o1[0],yBot1,o1[1]],[o1[0],yTop1,o1[1]],[o0[0],yTop0,o0[1]],nOut,cOut);
     ARCH.face(fam,[i0[0],yBot0,i0[1]],[i1[0],yBot1,i1[1]],[i1[0],yTop1,i1[1]],[i0[0],yTop0,i0[1]],nIn,0xbab4a6);
     ARCH.face(fam,[i0[0],yTop0,i0[1]],[i1[0],yTop1,i1[1]],[o1[0],yTop1,o1[1]],[o0[0],yTop0,o0[1]],[0,1,0],cTop);
     if(i===1&&k===0){const tx=(b[0]-a[0])/len,tz=(b[1]-a[1])/len;ARCH.face(fam,[i0[0],yBot0,i0[1]],[o0[0],yBot0,o0[1]],[o0[0],yTop0,o0[1]],[i0[0],yTop0,i0[1]],[-tx,0,-tz],cTop);}
     if(i===P.length-1&&k===n-1){const tx=(b[0]-a[0])/len,tz=(b[1]-a[1])/len;ARCH.face(fam,[i1[0],yBot1,i1[1]],[o1[0],yBot1,o1[1]],[o1[0],yTop1,o1[1]],[i1[0],yTop1,i1[1]],[tx,0,tz],cTop);}
    }
    // Continuous stone canal bed floor across the full inner width + wall seat (plus granite soffit when bridging over the front causeway!)
    const bL0=[s0.x-s0.mx*(hw+.25),s0.y-.62,s0.z-s0.mz*(hw+.25)],bR0=[s0.x+s0.mx*(hw+.25),s0.y-.62,s0.z+s0.mz*(hw+.25)];
    const bL1=[s1.x-s1.mx*(hw+.25),s1.y-.62,s1.z-s1.mz*(hw+.25)],bR1=[s1.x+s1.mx*(hw+.25),s1.y-.62,s1.z+s1.mz*(hw+.25)];
    ARCH.face('drystone',bL0,bR0,bR1,bL1,[0,1,0],0x8a8478);
    if(overCauseway){
     const sL0=[s0.x-s0.mx*(hw+tw),s0.y-.88,s0.z-s0.mz*(hw+tw)],sR0=[s0.x+s0.mx*(hw+tw),s0.y-.88,s0.z+s0.mz*(hw+tw)];
     const sL1=[s1.x-s1.mx*(hw+tw),s1.y-.88,s1.z-s1.mz*(hw+tw)],sR1=[s1.x+s1.mx*(hw+tw),s1.y-.88,s1.z+s1.mz*(hw+tw)];
     ARCH.face('ashlar',sL0,sR0,sR1,sL1,[0,-1,0],LSP.granite2);
    }
   }
  }
 };
 canal(CANAL.leat,CANAL.w);canal(CANAL.tail,CANAL.wt);
 // Seal the width step between leat (w = 2.2) and tail race (wt = 1.8) at [-150, -193.5]
 {const j=CANAL.tail[0];for(const sd of [-1,1])ARCH.box('drystone',j[0],j[3]-.9,j[1]+sd*((CANAL.w+CANAL.wt)/4+.36),.8,1.3,.95,{col:0xd0ccc0});}
 // Dressed granite aqueduct piers & corbelled arch haunches flanking the Great Gate causeway where the leat spans overhead; plus flat stone bridges on side tracks!
 for(const P of [CANAL.leat,CANAL.tail])for(let i=1;i<P.length;i++){const a=P[i-1],b=P[i];
  if(P===CANAL.leat&&a[0]*b[0]<0){const t=-a[0]/(b[0]-a[0]),zc=lerp(a[1],b[1],t),yc=lerp(a[3],b[3],t);
   if(zc>BRIDGE.z+BRIDGE.L/2&&zc<LS.GROUNDS.z0){
    const ryA=Math.atan2(-(b[1]-a[1]),b[0]-a[0]),dp=CANAL.w+1.65;
    for(const sx of [-1,1]){
     const px=sx*6.2,pz=lerp(a[1],b[1],(px-a[0])/(b[0]-a[0])),gp=Math.min(terrainH(px,pz),yc-5.8)-.6;
     ARCH.box('ashlar',px,gp,pz,1.5,yc-.82-gp,dp,{ry:ryA,col:LSP.granite,batter:.14});
     ARCH.box('ashlar',px-sx*.95,yc-1.55,pz-(b[1]-a[1])/(b[0]-a[0])*sx*.95,1.1,.68,dp-.12,{ry:ryA,col:LSP.granite2,bottom:true});
     ARCH.box('ashlar',px-sx*1.65,yc-1.18,pz-(b[1]-a[1])/(b[0]-a[0])*sx*1.65,.9,.34,dp-.16,{ry:ryA,col:LSP.granite2,bottom:true});}}}
  const L=Math.hypot(b[0]-a[0],b[1]-a[1]);for(let s=0;s<L;s+=1){const x=lerp(a[0],b[0],s/L),z=lerp(a[1],b[1],s/L);
   if(Math.abs(x)>8&&LS.trackD(x,z)<1){ARCH.box('ashlar',x,Math.max(terrainH(x,z),lerp(a[3],b[3],s/L)+.38),z,CANAL.w+1.8,.3,CANAL.w+1.8,{col:LSP.granite,bottom:true});break;}}}
 // Build an animated waterwheel + integral rotating drive axle mesh centered at its hub so it spins with the moving canal water!
 const WHEEL_MESHES=[];
 const buildWheelMesh=(Wh,x,y,z,r,ax,az,nx,nz,toward,reach,farSpan)=>{
  const pos=[],nor=[],uv=[],col=[],cWood=C(LSP.wood),cDark=C(LSP.woodDark),cIron=C(0x3b3530);
  const addTri=(a,b,c,n,cl)=>{for(const p of [a,b,c]){pos.push(p[0],p[1],p[2]);nor.push(n[0],n[1],n[2]);uv.push(p[0]*.6+p[2]*.6,p[1]*.6);col.push(cl.r,cl.g,cl.b);}};
  const addFace=(p,q,r2,s,out,cl)=>{const ux=q[0]-p[0],uy=q[1]-p[1],uz=q[2]-p[2],vx=r2[0]-p[0],vy=r2[1]-p[1],vz=r2[2]-p[2];
   const d=(uy*vz-uz*vy)*out[0]+(uz*vx-ux*vz)*out[1]+(ux*vy-uy*vx)*out[2];const nm=Math.hypot(out[0],out[1],out[2])||1,nn=[out[0]/nm,out[1]/nm,out[2]/nm];
   if(d<0){addTri(p,s,r2,nn,cl);addTri(p,r2,q,nn,cl);}else{addTri(p,q,r2,nn,cl);addTri(p,r2,s,nn,cl);}};
  const P=(a,rr,o)=>[ax*Math.cos(a)*rr+nx*o,Math.sin(a)*rr,az*Math.cos(a)*rr+nz*o];
  const N=16;
  for(let i=0;i<N;i++){
   const a=i/N*Math.PI*2,b=(i+1)/N*Math.PI*2,am=(a+b)/2,rx=ax*Math.cos(am),ry2=Math.sin(am),rz=az*Math.cos(am);
   const tx=-ax*Math.sin(am),ty=Math.cos(am),tz=-az*Math.sin(am);
   // Twin heavy wooden rim shrouds + inner sole plate
   for(const o of [-.38,.38]){const sg=o<0?-1:1;
    addFace(P(a,r,o-.04),P(b,r,o-.04),P(b,r-.24,o-.04),P(a,r-.24,o-.04),[-nx,0,-nz],cDark);
    addFace(P(a,r,o+.04),P(b,r,o+.04),P(b,r-.24,o+.04),P(a,r-.24,o+.04),[nx,0,nz],cDark);
    addFace(P(a,r,o-.04),P(b,r,o-.04),P(b,r,o+.04),P(a,r,o+.04),[rx,ry2,rz],cIron);
    void sg;}
   addFace(P(a,r-.24,-.38),P(b,r-.24,-.38),P(b,r-.24,.38),P(a,r-.24,.38),[rx,ry2,rz],cDark);
   addFace(P(a,r-.28,-.38),P(b,r-.28,-.38),P(b,r-.28,.38),P(a,r-.28,.38),[-rx,-ry2,-rz],cDark);
   // Angled undershot bucket paddles catching the stream + radial spokes
   const aTip=a-.12;
   addFace(P(aTip,r+.26,-.42),P(aTip,r+.26,.42),P(a,r-.24,.42),P(a,r-.24,-.42),[tx,ty,tz],cWood);
   addFace(P(aTip,r+.26,-.42),P(aTip,r+.26,.42),P(a-.03,r-.24,.42),P(a-.03,r-.24,-.42),[-tx,-ty,-tz],cDark);
   if(i%2===0)for(const o of [-.34,.34]){
    const bSp=a+.055;
    addFace(P(a,.22,o-.04),P(bSp,.22,o-.04),P(bSp,r-.22,o-.04),P(a,r-.22,o-.04),[tx,ty,tz],cDark);
    addFace(P(a,.22,o+.04),P(bSp,.22,o+.04),P(bSp,r-.22,o+.04),P(a,r-.22,o+.04),[-tx,-ty,-tz],cDark);
    addFace(P(a,.22,o-.04),P(a,r-.22,o-.04),P(a,r-.22,o+.04),P(a,.22,o+.04),[nx,0,nz],cWood);
    addFace(P(bSp,.22,o-.04),P(bSp,r-.22,o-.04),P(bSp,r-.22,o+.04),P(bSp,.22,o+.04),[-nx,0,-nz],cWood);}
  }
  // Octagonal timber axle shaft spanning continuously from the far stone pier bearing right into the millhouse wall!
  const sA=-toward*farSpan,sB=toward*reach,NS=8,rAx=.19,rHub=.34;
  for(let i=0;i<NS;i++){const a=i/NS*Math.PI*2,b=(i+1)/NS*Math.PI*2,am=(a+b)/2;
   const Q=(ang,rr,o)=>[ax*Math.cos(ang)*rr+nx*o,Math.sin(ang)*rr,az*Math.cos(ang)*rr+nz*o];
   const outN=[ax*Math.cos(am),Math.sin(am),az*Math.cos(am)];
   addFace(Q(a,rAx,sA),Q(b,rAx,sA),Q(b,rAx,sB),Q(a,rAx,sB),outN,cDark);
   addFace(Q(a,rHub,-.52),Q(b,rHub,-.52),Q(b,rHub,.52),Q(a,rHub,.52),outN,cIron);}
  const geo=new THREE.BufferGeometry();
  geo.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));
  geo.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));
  geo.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
  geo.setAttribute('color',new THREE.Float32BufferAttribute(col,3));
  geo.computeBoundingSphere();
  const matW=(ARCH.MATS.wood||ARCH.MATS.wall)();
  const mesh=new THREE.Mesh(geo,matW);
  mesh.name='waterwheel:'+Wh.id;
  mesh.position.set(x,y,z);
  const axis=new THREE.Vector3(nx,0,nz).normalize(),speed=.85/r; // positive omega around (-az,0,ax) drives bottom paddles downstream at canal speed!
  mesh.userData={host:true,arch:true,cls:'fixture',inspectLabel:Wh.name,
   waterwheel:{id:Wh.id,x,y,z,ax,az,nx:axis.x,nz:axis.z,r,speed}};
  scene.add(mesh);
  WHEEL_MESHES.push({mesh,axis,speed});
 };
 // the wheels: undershot, their lowest paddles 0.45 m into the canal's water where they stand; far stone bearing pier + millhouse bearing boss!
 const WHEELDRAW=F.WHEELS.map(Wh=>{let best=null;for(const P of [CANAL.leat])for(let i=1;i<P.length;i++){const a=P[i-1],b=P[i],dx=b[0]-a[0],dz=b[1]-a[1],l=dx*dx+dz*dz||1,
   t=clamp(((Wh.x-a[0])*dx+(Wh.z-a[1])*dz)/l,0,1),d=Math.hypot(Wh.x-a[0]-dx*t,Wh.z-a[1]-dz*t);if(!best||d<best.d)best={d,x:a[0]+dx*t,z:a[1]+dz*t,y:lerp(a[3],b[3],t),ax:dx/Math.sqrt(l),az:dz/Math.sqrt(l)};}
  const yc=best.y+Wh.r-.45;
  const nx=-best.az,nz=best.ax,mill=Wh.id==='wheel-paper'?LS.building('paper-mill'):F.MILL,toward=Math.sign((mill.x-best.x)*nx+(mill.z-best.z)*nz)||1;
  // Exact distance from wheel center into the millhouse's facing north masonry wall + bearing housing
  const millFaceZ=toward>0?(mill.z-mill.d/2):(mill.z+mill.d/2);
  const millFaceDist=Math.abs(millFaceZ-best.z);
  const reach=millFaceDist+.65,farSpan=CANAL.w/2+.85;
  buildWheelMesh(Wh,best.x,yc,best.z,Wh.r,best.ax,best.az,nx,nz,toward,reach,farSpan);
  // Far-side stone bearing pier + bronze journal pillow block
  const px=best.x-nx*toward*(CANAL.w/2+.78),pz=best.z-nz*toward*(CANAL.w/2+.78),gp=terrainH(px,pz);
  ARCH.box('drystone',px,gp-.4,pz,1.05,yc-gp+.55,1.05,{col:0xd8d4c8,topCol:0xc0bcb0});
  ARCH.box('bronze',px,yc-.26,pz,.52,.52,.52,{col:0x6a5438});
  // Millhouse-side stone & timber axle bearing housing anchored directly onto the mill wall!
  const bx=best.x+nx*toward*(millFaceDist-.08),bz=best.z+nz*toward*(millFaceDist-.08),gb=terrainH(bx,bz);
  ARCH.box('ashlar',bx,Math.min(gb,yc-2.2)-.4,bz,1.5,yc-(Math.min(gb,yc-2.2)-.4)+.75,1.1,{col:LSP.granite,topCol:LSP.granite2});
  ARCH.box('wood',bx,yc-.34,bz,.74,.68,.84,{col:LSP.woodDark});
  ARCH.box('bronze',bx-nx*toward*.38,yc-.26,bz-nz*toward*.38,.46,.52,.46,{col:0x6a5438});
  return {id:Wh.id,x:best.x,y:yc,z:best.z,r:Wh.r,water:best.y,dist:best.d};});
 TICKS.push((dt,t)=>{const tt=t==null?performance.now()*.001:t;WHEEL_MESHES.forEach(w=>w.mesh.setRotationFromAxisAngle(w.axis,tt*w.speed));});
 // Tsampa Mill on the south bank of the leat beside the valley track (ROOMS.md 5.1: "roasting pans and a water-driven stone")
 {const M=F.MILL,W=WHEELDRAW[0],g0=minG(M.x,M.z,M.w,M.d),fl=M.floors||1,st=M.storey||4.6;
  const sDoor=[{u0:M.w/2-.9,u1:M.w/2+.9,v0:g0,v1:g0+2.7,ry:g0,depth:.85}];
  lsBlock(M.x,M.z,M.w,M.d,g0-.8,g0,fl,st,{batter:.26,winSides:'nsew',win:{spacing:3.4},extraDoors:{s:sDoor}});
  lsDoor(M.x,g0,M.z+M.d/2+.05,0,1,1.8,2.7,{curtain:LSP.saffron});
  // Complete interior: stone floor, limewashed inner lining, timber roof soffit, crown gear + vertical iron spindle from waterwheel shaft, paired granite millstones, barley-roasting hearth & iron pan, flour bins!
  const iw=M.w-1.3,id2=M.d-1.3;
  ARCH.box('paving',M.x,g0-.18,M.z,iw,.2,id2,{col:LSP.granite});
  ARCH.box('wall',M.x,g0,M.z,iw-.04,fl*st-.12,id2-.04,{col:0xefe8da,inside:true,top:true,topCol:LSP.woodDark,
   faceHoles:{s:[{u0:iw/2-.9,u1:iw/2+.9,v0:g0,v1:g0+2.7}]}});
  // Crown bevel gear on horizontal waterwheel shaft + vertical iron drive spindle down to the granite millstones
  const gyGear=Math.max(g0+1.6,Math.min(g0+fl*st-.65,W.y));
  ARCH.cyl('wood',W.x,gyGear-.48,M.z-id2/2+.65,.56,.56,.26,{seg:14,col:LSP.woodDark,bottom:true});
  ARCH.cyl('bronze',W.x,g0+.85,M.z-.55,.09,.09,Math.max(.6,gyGear-g0-.85),{seg:8,col:0x4a3b2c});
  ARCH.box('wood',W.x,gyGear-.12,M.z-.1,.24,.18,id2*.48,{col:LSP.woodDark,bottom:true});
  ARCH.cyl('ashlar',W.x,g0,M.z-.55,1.08,1.08,.52,{seg:16,col:LSP.granite});
  ARCH.cyl('ashlar',W.x,g0+.53,M.z-.55,.98,.98,.34,{seg:16,col:LSP.granite2});
  ARCH.cyl('wood',W.x,g0+1.05,M.z-.55,.52,.18,.62,{seg:10,col:LSP.wood,bottom:true});   // grain hopper
  // Stone barley-roasting hearth with wide iron roasting pan & glowing embers + wooden tsampa flour bins
  ARCH.box('ashlar',M.x-2.5,g0,M.z-.7,2.1,.82,1.6,{col:LSP.granite2});
  ARCH.cyl('bronze',M.x-2.5,g0+.82,M.z-.7,.78,.68,.22,{seg:14,col:0x36302c});
  ARCH.cyl('glow',M.x-2.5,g0+.32,M.z+.08,.22,.22,.18,{seg:8,col:0xff9838});
  ARCH.box('wood',M.x+2.7,g0,M.z-.9,1.8,.88,1.1,{col:LSP.wood});
  ARCH.cyl('glow',M.x,g0+fl*st-.55,M.z+.4,.11,.11,.24,{seg:8,col:0xffe8b0});
  REGISTER({name:M.name,cls:'building',kind:'mill',key:'longsong_'+M.id,x:M.x,z:(M.z+W.z)/2,y:Math.min(g0,W.water)-1.5,r:9,h:fl*st+4,tags:{culture:'order',types:['industry','farm']}});}
 // Tea pickers' shelter on the north edge of the tea garden (ROOMS.md 5.1: "the tea garden ... a pickers' shelter")
 {const tx=-118,tz=533,tw=7.6,td=4.8,gy=minG(tx,tz,tw,td);
  ARCH.box('paving',tx,gy-.25,tz,tw+.4,.32,td+.4,{col:LSP.granite});
  ARCH.box('drystone',tx,gy,tz+td/2-.28,tw,2.55,.56,{col:0xd8d4c8});
  for(const sx of [-1,1])ARCH.box('drystone',tx+sx*(tw/2-.28),gy,tz,.56,2.55,td,{col:0xd8d4c8});
  for(const u of [-2.4,0,2.4])ARCH.cyl('wood',tx+u,gy,tz-td/2+.28,.12,.11,2.55,{seg:6,col:LSP.woodDark});
  ARCH.box('wood',tx,gy+2.52,tz,tw+.8,.24,td+1.1,{col:LSP.woodDark,topCol:LSP.roof,bottom:true,botCol:LSP.woodDark});
  ARCH.box('wood',tx-1.8,gy+.05,tz+.9,2.6,.46,.52,{col:LSP.wood});
  for(let b=0;b<3;b++)ARCH.cyl('slat',tx+1.4+b*.85,gy+.05,tz+.8,.34,.26,.58,{seg:8,col:0xc8ae74});
  ARCH.box('ashlar',tx,gy+.05,tz-.4,.85,.32,.85,{col:LSP.granite2});
  ARCH.cyl('bronze',tx,gy+.37,tz-.4,.22,.18,.28,{seg:10,col:0x9a6438});
  REGISTER({name:'The tea pickers\' shelter (baskets and a kettle hearth by the tea garden)',cls:'building',kind:'shelter',key:'longsong_tea_shelter',x:tx,z:tz,y:gy-.5,r:5,h:3.6,tags:{culture:'order',types:['farm']}});}

 // ---------------------------------------------------------------- the works: threshing floors, field shrines, the bee wall, the dye house's poles
 F.THRESH.forEach(T=>{const y=terrainH(T.x,T.z);ARCH.cyl('paving',T.x,y-.3,T.z,T.r,T.r,.45,{seg:28,col:0xc4bcaa});
  for(let i=0;i<22;i++){const a=i/22*Math.PI*2,b=(i+1)/22*Math.PI*2;ARCH.box('drystone',T.x+Math.cos((a+b)/2)*(T.r+.3),y-.2,T.z+Math.sin((a+b)/2)*(T.r+.3),T.r*.3,.6,.5,{ry:-(a+b)/2+Math.PI/2,col:0xd8d4c8});}
  ARCH.dome('cloth',T.x+T.r*.4,y+.15,T.z-T.r*.3,1.6,{seg:10,rows:4,col:0xd8c488,k:.7});   // a heap of sheaves
  REGISTER({name:T.name,cls:'feature',kind:'threshing-floor',key:'longsong_'+T.id,x:T.x,z:T.z,y:y-1,r:T.r+1,h:4,tags:{culture:'order',types:['farm']}});});
 F.SHRINES.forEach(S=>{const y=terrainH(S.x,S.z);ARCH.box('wall',S.x,y-.3,S.z,2,1.6,2,{col:LSP.white,batter:.25});ARCH.box('wall',S.x,y+1.3,S.z,1.1,.9,1.1,{col:LSP.white,batter:.15});
  ARCH.box('twig',S.x,y+1.05,S.z,1.55,.25,1.55,{col:LSP.maroon,top:false});ARCH.cyl('wood',S.x+1.4,y,S.z,.06,.04,5,{seg:5,col:LSP.woodDark});
  ARCH.quad('cloth',[S.x+1.4,y+4.9,S.z],[S.x+3.2,y+4.7,S.z],[S.x+3.2,y+3.9,S.z],[S.x+1.4,y+4.1,S.z],LSP.saffron);
  REGISTER({name:S.name,cls:'landmark',kind:'lhatho',key:'longsong_'+S.id,x:S.x,z:S.z,y:y-1,r:3.5,h:7,tags:{culture:'order',types:['religious','farm']}});});
 {const B=F.BEEWALL,L=B.x1-B.x0,cz=B.z,cx=(B.x0+B.x1)/2,y=terrainH(cx,cz);ARCH.box('drystone',cx,y-.3,cz,L,B.h+.3,1.2,{col:0xd8d4c8,topCol:0xb8b4a8});
  for(let i=0;i<B.niches;i++){const x=B.x0+(i+.5)*L/B.niches;ARCH.box('dark',x,y+.9,cz-.62,1.1,.9,.04,{col:LSP.black});
   ARCH.cyl('slat',x,y+.9,cz-.8,.38,.12,.75,{seg:8,col:0xd8c088,bottom:true});}
  REGISTER({name:B.name,cls:'fixture',kind:'beehives',key:'longsong_beewall',x:cx,z:cz,y:y-1,r:L/2+1,h:4,tags:{culture:'order',types:['farm']}});}
 {const D=F.DYEHOUSE,y=LS.wardY(D.z),x0=D.x-D.w/2-8;for(let k=0;k<3;k++)ARCH.cyl('wood',x0,y,D.z-4+k*4,.08,.06,3.2,{seg:5,col:LSP.woodDark});
  ARCH.box('wood',x0,y+3.1,D.z,.1,.1,8.2,{col:LSP.woodDark});
  [LSP.saffron,LSP.blue,0x6a2018,LSP.saffron].forEach((c,k)=>{const zz=D.z-3.4+k*2.2;ARCH.quad('cloth',[x0,y+3.05,zz-.9],[x0,y+3.05,zz+.9],[x0,y+.9,zz+.9],[x0,y+.9,zz-.9],c);});}

 // ---------------------------------------------------------------- the pastures: the herders' tents and pens; the herds
 F.TENTS.forEach(T=>{const y=terrainH(T.x,T.z),w=7,d=5,h=2.6,K=0x2a2622,Kin=0x38322c;
  const a=[T.x-w/2,y,T.z-d/2],b=[T.x+w/2,y,T.z-d/2],c=[T.x+w/2,y,T.z+d/2],e=[T.x-w/2,y,T.z+d/2],r0=[T.x-w/2+1,y+h,T.z],r1=[T.x+w/2-1,y+h,T.z];
  // Outer & inner yak-hair cloth slopes + north entrance doorway flap + furnished interior (rugs, stone hearth, butter churn, bedrolls)
  const dnL=[T.x-.75,y,T.z-d/2],dnR=[T.x+.75,y,T.z-d/2],dnTL=[T.x-.55,y+1.85,T.z-d/2+1.42],dnTR=[T.x+.55,y+1.85,T.z-d/2+1.42];
  ARCH.quad('cloth',dnL,a,r0,dnTL,K);ARCH.quad('cloth',a,dnL,dnTL,r0,Kin);
  ARCH.quad('cloth',b,dnR,dnTR,r1,K);ARCH.quad('cloth',dnR,b,r1,dnTR,Kin);
  ARCH.quad('cloth',dnTR,dnTL,r0,r1,K);ARCH.quad('cloth',dnTL,dnTR,r1,r0,Kin);
  ARCH.quad('cloth',e,c,r1,r0,K);ARCH.quad('cloth',c,e,r0,r1,Kin);
  ARCH.tri('cloth',a,e,r0,ARCH.col(K));ARCH.tri('cloth',e,a,r0,ARCH.col(Kin));
  ARCH.tri('cloth',c,b,r1,ARCH.col(K));ARCH.tri('cloth',b,c,r1,ARCH.col(Kin));
  ARCH.box('wood',T.x,y+h,T.z,w-1.6,.1,.1,{col:LSP.woodDark});
  for(const sx of [-1.6,1.6])ARCH.cyl('wood',T.x+sx,y,T.z,.07,.06,h,{seg:6,col:LSP.woodDark});
  ARCH.box('cloth',T.x-1.6,y+.04,T.z+.4,1.9,.08,2.2,{col:LSP.maroon});
  ARCH.box('cloth',T.x+1.6,y+.04,T.z+.4,1.9,.08,2.2,{col:0x8e5c2c});
  ARCH.box('drystone',T.x,y+.02,T.z+.2,.92,.26,.92,{col:0x8a8478});
  ARCH.cyl('glow',T.x,y+.28,T.z+.2,.18,.18,.12,{seg:8,col:0xff9838});
  ARCH.cyl('wood',T.x+.95,y+.04,T.z-.8,.18,.16,.88,{seg:8,col:LSP.wood});   // yak-butter tea churn
  REGISTER({name:'A herder\'s black tent (yak hair)',cls:'building',kind:'tent',key:'longsong_'+T.id,x:T.x,z:T.z,y:y-1,r:4.5,h:5,tags:{culture:'order',types:['dwelling-single','farm']}});});
 F.PENS.forEach(Pn=>{const N=Math.ceil(Pn.r*2*Math.PI/3);for(let i=0;i<N;i++){if(i===0)continue;const a=(i+.5)/N*Math.PI*2,x=Pn.x+Math.cos(a)*Pn.r,z=Pn.z+Math.sin(a)*Pn.r,y=terrainH(x,z);
   ARCH.box('drystone',x,y-.3,z,Pn.r*2*Math.PI/N+.1,1.5,.8,{ry:-a+Math.PI/2,col:0xd8d4c8,topCol:0x5a4a3a});}   // dung cakes drying on the top
  REGISTER({name:'A stone pen (the herd\'s night fold; dung drying on its wall)',cls:'infrastructure',kind:'pen',key:'longsong_'+Pn.id,x:Pn.x,z:Pn.z,y:terrainH(Pn.x,Pn.z)-1,r:Pn.r+1,h:3,tags:{culture:'order',types:['farm']}});});
 // the herds: the Fauna kit's yak (its black, brown and dun) and its highland cow standing for the dzo (kits/fauna, read
 // in place as a bundle: 58-fauna-bundle.js). Each kind is built once, posed (grazing or standing), and baked into one
 // vertex-coloured geometry (its parts' transforms applied), then drawn instanced: a handful of draw calls for every
 // beast on the pastures. They walk (2026-10-20, core/biome's walker, BIO.walker): each beast a slow loop of its own
 // on its herd's pasture, clear of the water, its place and heading a pure function of the BIO clock (so the export pins
 // it and a port replays it). A walker's legs move (2026-10-20): its kind is also baked at GAIT phases of the Fauna kit's
 // walk (KratorFauna.animate 'walk'), and each frame a walking beast is drawn from the phase its distance walked puts it
 // in (a cycle every walk speed / gait freq metres: the feet keep their ground, at a walk as slow as theirs); one standing
 // still keeps its grazing or standing pose. The sets are dynamic: core/lod and the culling leave them alone.
 const BREEDS=[{key:'yak',variant:0,mode:'graze',t:.3},{key:'yak',variant:1,mode:'graze',t:1.1},{key:'yak',variant:2,mode:'idle',t:.6},
  {key:'yak',variant:0,mode:'idle',t:2.2},{key:'cattle',variant:3,mode:'graze',t:.8,dzo:true}];
 const GAIT=6,bake=(b,walkT)=>{const g=KratorFauna.build(b.key,{variant:b.variant,seed:b.variant+7});KratorFauna.animate(g,walkT==null?b.t:walkT,walkT==null?b.mode:'walk');g.updateMatrixWorld(true);
  const P=[],N=[],C=[],v=new THREE.Vector3(),n=new THREE.Vector3(),nm=new THREE.Matrix3();
  g.traverse(o=>{if(!o.isMesh)return;const G=o.geometry.index?o.geometry.toNonIndexed():o.geometry,pa=G.attributes.position,na=G.attributes.normal,ca=G.attributes.color,mc=o.material.color||new THREE.Color(1,1,1);
   nm.getNormalMatrix(o.matrixWorld);for(let i=0;i<pa.count;i++){v.fromBufferAttribute(pa,i).applyMatrix4(o.matrixWorld);n.fromBufferAttribute(na,i).applyMatrix3(nm).normalize();
    P.push(v.x,v.y,v.z);N.push(n.x,n.y,n.z);C.push((ca?ca.getX(i):1)*mc.r,(ca?ca.getY(i):1)*mc.g,(ca?ca.getZ(i):1)*mc.b);}});
  const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.Float32BufferAttribute(P,3));geo.setAttribute('normal',new THREE.Float32BufferAttribute(N,3));
  geo.setAttribute('color',new THREE.Float32BufferAttribute(C,3));geo.computeBoundingSphere();return {geo,name:g.userData.name+(b.dzo?' (a dzo: the highland cow stands for it)':' ('+g.userData.variantName+')')};};
 const HP=BREEDS.map(()=>[]);F.HERDS.forEach((Hd,hi)=>{for(let k=0;k<Hd.n;k++){const a=u(61,hi,k,1)*6.28,r=Math.sqrt(u(61,hi,k,2))*Hd.r,x=Hd.x+Math.cos(a)*r,z=Hd.z+Math.sin(a)*r;
  const bi=u(61,hi,k,4)<.18?4:Math.floor(u(61,hi,k,5)*4);HP[bi].push([x,terrainH(x,z),z,u(61,hi,k,3)*6.28,hi,k]);}});
 let walking=0;const herd=[],hm=new THREE.MeshLambertMaterial({vertexColors:true}),M=new THREE.Matrix4(),Q=new THREE.Quaternion(),E=new THREE.Euler(),S=new THREE.Vector3(1,1,1),V=new THREE.Vector3();
 if(typeof KratorFauna!=='undefined')BREEDS.forEach((b,bi)=>{if(!HP[bi].length)return;const T=bake(b),im=new THREE.InstancedMesh(T.geo,hm,HP[bi].length);
  HP[bi].forEach((p,i)=>{E.set(0,p[3],0);Q.setFromEuler(E);V.set(p[0],p[1]-.03,p[2]);M.compose(V,Q,S);im.setMatrixAt(i,M);});
  // each beast's loop (from its own stream: the herd, the beast), round where it stood, inside its herd's ground
  const W=HP[bi].map(p=>{const Hd=F.HERDS[p[4]],R=KRAND.stream(KRAND.hash(6101,p[4],p[5]));
   const ok=(x,z)=>Math.hypot(x-Hd.x,z-Hd.z)<Hd.r&&terrainH(x,z)-waterH(x,z)>.4;
   const pts=BIO.walkLoop(p[0],p[2],5+R.range(0,9),ok,()=>R.range(0,1));return pts?BIO.walker(pts,[],.12+R.range(0,.1),0,R.range(0,900),1.2):null;});
  if(W.some(w=>w)){im.instanceMatrix.setUsage(THREE.DynamicDrawUsage);im.userData.herd=true;
   // the walk's phases: one set each, as many places as the kind has beasts (the first k drawn: count)
   const En=KratorFauna.entry(b.key),gd=En&&En.data&&En.data.gait||{freq:1},sp=En&&En.data&&En.data.speed&&En.data.speed.walk||1.2,cyc=sp/(gd.freq||1);
   const PH=[];for(let k=0;k<GAIT;k++){const T2=bake(b,k/(GAIT*(gd.freq||1))),pm=new THREE.InstancedMesh(T2.geo,hm,HP[bi].length);pm.count=0;
    pm.instanceMatrix.setUsage(THREE.DynamicDrawUsage);pm.frustumCulled=false;pm.userData.herd=true;pm.userData.host=true;pm.userData.cls='life';pm.userData.inspectLabel='The Order\'s herds: '+T.name+' (walking)';
    scene.add(pm);herd.push(pm);PH.push(pm);}
   const NONE=new THREE.Matrix4().makeScale(0,0,0),cnt=new Array(GAIT).fill(0);
   const upd=t=>{cnt.fill(0);for(let i=0;i<W.length;i++){if(!W[i])continue;const o=BIO.walkAt(W[i],t,0,6);E.set(0,o.hd,0);Q.setFromEuler(E);
     V.set(o.x,terrainH(o.x,o.z)-.03,o.z);M.compose(V,Q,S);
     if(o.vf>.05){const f=o.d/cyc,k=Math.floor((f-Math.floor(f))*GAIT)%GAIT;PH[k].setMatrixAt(cnt[k]++,M);im.setMatrixAt(i,NONE);}else im.setMatrixAt(i,M);}
    im.instanceMatrix.needsUpdate=true;PH.forEach((pm,k)=>{pm.count=cnt[k];pm.instanceMatrix.needsUpdate=true;});};
   upd(BIO.WIND.t.value);BIO.host.ticks(()=>upd(BIO.WIND.t.value));walking+=W.filter(w=>w).length;}
  im.userData.host=true;im.userData.cls='life';im.userData.inspectLabel='The Order\'s herds: '+T.name;scene.add(im);herd.push(im);});
 F.HERDS.forEach(Hd=>REGISTER({name:'A herd of yak and dzo ('+Hd.n+')',cls:'life',kind:'herd',key:'longsong_'+Hd.id,x:Hd.x,z:Hd.z,y:terrainH(Hd.x,Hd.z)-3,r:Hd.r+3,h:12,tags:{culture:'order'}}));
 // the year's stage of every crop, each frame (the world clock's day and hour)
 const YR={day:null,stages:{}};
 function year(day){if(YR.day!=null&&Math.abs(day-YR.day)<.01)return;YR.day=day;
  CAL.forEach((c,i)=>{if(!i)return;const S=F.stage(c,day);U.uH.value[i]=S.h;U.uRipe.value[i]=S.ripe;U.uSoil.value[i]=S.soil;YR.stages[c]=S.name;});YR.season=F.season(day);}
 const dayNow=()=>{const c=typeof _hostH!=='undefined'&&_hostH&&_hostH.clock;return c?(c.day||0)+(c.hour||0)/24:0;};
 TICKS.push(()=>year(dayNow()));year(0);
 return {ground,cards:nCards,cardMesh,canes,herd,records:FREC,year:YR,setYear:year,CAL,uniforms:U,beasts:HP.reduce((t,a)=>t+a.length,0),get walking(){return walking;},wheels:WHEELDRAW};})();
_mark('farms');

// ---------------------------------------------------------------- the farms' checks (verify.py --assert; 64's monasteryChecks calls them)
const FCHK={
 // every crop the plan sows is one the Crops kit says the Oidong Valley can grow (rain-fed, wild, irrigated, or in the dark beds)
 crops(S){const ok=CROPS.forBiome('oidong',{works:['dark-beds']}).filter(r=>r.how!=='trade').map(r=>r.crop.id),bad=Object.keys(S).filter(c=>ok.indexOf(c)<0);
  return{ok:Object.keys(S).length>15&&!bad.length,detail:Object.keys(S).length+' crops sown'+(bad.length?'; not the Oidong Valley\'s: '+bad.join(', '):', every one the Crops kit\'s for the Oidong Valley')};},
 // the fields lie on dry land outside the wall, off the track, the kora and the pond; the gardens inside it
 clear(G){const bad=[];G.forEach(o=>{const S=LS.FARMS.strips(o),T=LS.FARMS.trees(o);
   const cells=S.length?S:T.length?T.map(t=>({x0:t.x,x1:t.x,z0:t.z,z1:t.z})):[{x0:o.x0,x1:o.x1,z0:o.z0,z1:o.z1}];
   cells.forEach(s=>{const x=(s.x0+s.x1)/2,z=(s.z0+s.z1)/2;
    // (a rice pool is water by design: it must keep out of the stream)
    if(o.kind==='pools'?(()=>{const n=streamNear(x,z);return !!n&&n.d<n.hw+3;})():waterH(x,z)>terrainH(x,z)-.2)bad.push(o.id+' (in the water)');
    if(!o.inside&&LS.inGrounds(x,z,2))bad.push(o.id+' (inside the wall)');if(o.inside&&!LS.inGrounds(x,z))bad.push(o.id+' (outside the wall)');
    if(!o.inside&&LS.trackD(x,z)<6)bad.push(o.id+' (on the track)');});});
  const u=[...new Set(bad)];return{ok:!u.length,detail:u.length?u.slice(0,4).join(', '):G.length+' groups: the fields dry and clear of the wall, the track and the pond; the gardens inside'};},
 // the house's own grain is a real share of its need, and the rest is said to come from somewhere (the estate's tithe)
 // the fields go through the year: across its seasons every annual crop is ploughed, sown, grown, ripe and cut, and the
 // page draws what the day says (the crops' heights its uniforms hold for that day)
 year(stage,annual,drawn){const Y=LS.FARMS.YEAR,bad=[],names=new Set();
  annual.forEach(c=>{const seen=new Set();for(let d=0;d<Y.days;d+=2){const S=stage(c,d);seen.add(S.name);names.add(S.name);}
   ['ploughed','sown','growing','ripe','harvested'].forEach(n=>{if(!seen.has(n))bad.push(c+' never '+n);});});
  if(drawn&&!drawn.ok)bad.push(drawn.detail);
  return{ok:annual.length>5&&!bad.length,detail:annual.length+' annual crops through '+Y.days+' days ('+Y.seasons.join(', ')+'): '+[...names].join(', ')+(drawn?'; '+drawn.detail:'')+(bad.length?'; '+bad.slice(0,3).join('; '):'')};},
 /* 2026-11-11: the house counts its 1,344 (it was 550), so its own grain is ~10 %; the ring's tithe (LS.RING) must cover
    the rest of its grain, the dairy a fifth of its food */
 /* the ring (LS.RING, openworld/oidong-highrift's plan): its make-up by focus, and the page's own three villages (40h)
    standing in the plan within 150 m of where the page lays them (its spots are offsets from the house, as the plan's, the plan's on
    the compass and the page's in its turned frame: LS.dirToPage) */
 ring(R,specs){if(!R||!R.villages)return{ok:false,detail:'no LS.RING (build.py: openworld/oidong-highrift/plan/sites.json)'};
  const n=f=>R.villages.filter(v=>v.focus===f).length,bad=[];
  if(n('farming')!==12||n('ranch')!==2||n('silk')!==1)bad.push(n('farming')+' farming, '+n('ranch')+' herding, '+n('silk')+' silk');
  const near={'longsong-east':'east','longsong-west':'west','longsong-herders':'herders'};
  (specs||[]).forEach(S=>{const V=R.villages.find(v=>v.id.endsWith('/'+near[S.id]));if(!V){bad.push(S.id+' not in the plan');return;}
   const a=V.bearing*Math.PI/180,q=LS.dirToPage(Math.sin(a)*V.km*1000,-Math.cos(a)*V.km*1000),x=q[0],z=q[1];if(Math.hypot(x-S.site.x,z-S.site.z)>150)bad.push(S.id+' '+Math.round(Math.hypot(x-S.site.x,z-S.site.z))+' m off');});
  return{ok:!bad.length,detail:(bad.length?bad.join('; ')+'; ':'')+R.villages.length+' villages, '+R.pop+' people (plan '+R.hash+'); the Order\'s houses: '+(R.houses||[]).map(h=>h.name+' '+h.parts.reduce((a,p)=>a+p.pop,0)).join(', ')};},
 provision(P){const ring=P.suppliedT!=null&&P.grainNeedT!=null;
  return{ok:P.share>.05&&P.share<.8&&!!P.tithe&&(!ring||P.suppliedT>=P.grainNeedT),detail:'own grain '+P.ownT.toFixed(1)+' t of '+P.needT.toFixed(0)+' t needed ('+(P.share*100).toFixed(0)+' %)'
   +(ring?'; the ring\'s tithe '+P.ringT.toFixed(0)+' t from '+P.ringHouseholds+' farming households: '+P.suppliedT.toFixed(0)+' t against '+P.grainNeedT.toFixed(0)+' t of grain':'')+'; the rest: '+P.tithe};}};
function farmChecks(add){const F=LS.FARMS;add('the farms sow only what the Oidong Valley can grow (the Crops kit)',FCHK.crops(F.sown()));
 add('the fields dry, outside the wall, off the track; the gardens inside',FCHK.clear(F.GROUPS));
 add('the house\'s own fields feed a share of it; the estate the rest',FCHK.provision(F.provision()));
 add('the valley\'s ring as the open world plans it: 12 farming, 2 herding, 1 silk and paper, the page\'s three where it lays them',FCHK.ring(LS.RING,LS.HAMLETS.SPECS));
 // drawn: the uniforms at a harvest day against high summer's (then back to the clock's day)
 const D=FARMDRAW,k0=D.year.day;
 const hOf=d=>{D.setYear(d);return D.uniforms.uH.value.slice(1,D.CAL.length);};const a=hOf(0),b=hOf(20);D.setYear(k0==null?0:k0);
 add('the fields go through the year (ploughed, sown, grown, ripe, cut)',FCHK.year(F.stage,D.CAL.slice(1),{ok:a.some((v,i)=>Math.abs(v-b[i])>.3),detail:'high summer\'s crops '+a.map(v=>v.toFixed(1)).slice(0,4).join('/')+', autumn\'s '+b.map(v=>v.toFixed(1)).slice(0,4).join('/')}));}
function farmNegatives(add){add('a field of cotton (not the valley\'s)',FCHK.crops(Object.assign({cotton:['x']},LS.FARMS.sown())));
 add('a field laid across the stream',FCHK.clear([{id:'wet',kind:'strips',x0:-40,x1:40,z0:-380,z1:-350,run:'ns',w:14,off:0,rot:['frostoat'],wallEvery:4}]));
 add('fields that stand the same all year',FCHK.year(()=>({h:1,ripe:0,soil:0,name:'standing'}),LS.FARMS?FARMDRAW.CAL.slice(1):[],null));
 add('a house that grows all its grain and names no other source',FCHK.provision({share:1,ownT:100,needT:100,tithe:''}));
 add('a ring of three villages (the old plan)',FCHK.ring(LS.RING&&Object.assign({},LS.RING,{villages:LS.RING.villages.slice(0,3)}),LS.HAMLETS.SPECS));
 add('a house whose ring tithes too little',FCHK.provision({share:.1,ownT:24,needT:243,tithe:'the ring',ringT:40,ringHouseholds:100,grainNeedT:195,suppliedT:64}));}
