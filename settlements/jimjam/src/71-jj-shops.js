// ---------------------------------------------------------------- JIMJAM SHOPS (row 'Shops', seeds 9200-9299, prefix jjShop / buildJjShop)
// Eight two-storey shops: an open stall on the ground floor (counter, goods), hollow furnished back workrooms, interior walkable
// staircases, furnished living quarters above, rooftop mumties on flat-roofed shops, canvas awnings and trade signs through sockets.
//   weapons   8.4 m  red brick     two-bay arcade              crenellated terrace + ornamental forge chimney stack
//   armor     7.2 m  yellow brick  one big arch (iwan)         barrel vault with a round gable and porthole
//   general  10.0 m  ochre plaster timber shopfront + jharokha terrace + rooftop pavilion (chhatri)
//   food      9.6 m  banded brick  arcaded porch + balcony     roof pergola; a domed bread oven in the side yard
//   alchemy   6.4 m  dark brick    door + stall bay, rose glass small slate ribbed dome + smoking flue
//   textiles 10.0 m  yellow/red    arched ground + loggia      drying frame with carpets on the roof terrace
//   jeweler   6.0 m  marble front  door + lit display niche    gold onion dome, gold pinnacles (rich, lit)
//   spice     8.0 m  ochre/deep    timber gallery on brackets  twin terracotta domes
// Local frame: origin at the plot centre on the ground, +z front. Sockets are declared at the top level (never inside jjWithYaw:
// sock() reads CM, not JJ.frame, so a socket declared inside a yaw would ignore it).
const JJ_SHOP_GEO={},JJ_SHOP_MAT={};
function jjShopGeo(jjK){if(JJ_SHOP_GEO[jjK])return JJ_SHOP_GEO[jjK];let jjG;
 if(jjK==='ball')jjG=new THREE.SphereGeometry(1,10,7);else if(jjK==='cyl')jjG=new THREE.CylinderGeometry(1,1,1,12);else if(jjK==='cone')jjG=new THREE.ConeGeometry(1,1,12);
 else if(jjK==='half')jjG=new THREE.CylinderGeometry(1,1,1,18,1,false,-Math.PI/2,Math.PI);else if(jjK==='disc')jjG=new THREE.CylinderGeometry(1,1,1,28);
 else if(jjK==='ring')jjG=new THREE.TorusGeometry(1,.11,6,28);else jjG=JJGEO.box;return JJ_SHOP_GEO[jjK]=jjG;}
function jjShopMat(jjK){if(JJ_SHOP_MAT[jjK])return JJ_SHOP_MAT[jjK];if(JMAT[jjK])return JMAT[jjK];
 if(jjK.startsWith('carpet')){const jjI=+jjK.slice(6);return JJ_SHOP_MAT[jjK]=JMAT[jjI%2===0?'carpetA':'carpetB'];}
 let jjM,fam='cream';
 if(jjK==='goods'){jjM=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.88});fam='cream';}
 else if(jjK==='steel'){jjM=new THREE.MeshStandardMaterial({color:0xc4c8cc,metalness:.85,roughness:.28});fam='steel';}
 else if(jjK==='glaze'){jjM=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.35,metalness:.05});fam='marble';}
 else if(jjK==='rose'){jjM=new THREE.MeshStandardMaterial({map:jjCanvas(128,128,(g,w,h)=>{g.fillStyle='#1a2a3a';g.fillRect(0,0,w,h);const cx=w/2,cy=h/2,cols=['#2fa0c8','#c8302a','#e0b030','#3aa060','#7a3ab0','#e07a2a'];
   for(let k=0;k<12;k++){g.fillStyle=cols[k%cols.length];g.beginPath();g.moveTo(cx,cy);g.arc(cx,cy,w*.47,k*TAU/12+.04,(k+1)*TAU/12-.04);g.closePath();g.fill();}
   g.fillStyle='#e0b030';g.beginPath();g.arc(cx,cy,w*.17,0,TAU);g.fill();g.fillStyle='#c8302a';g.beginPath();g.arc(cx,cy,w*.1,0,TAU);g.fill();
   g.strokeStyle='#2a2018';g.lineWidth=3;for(const r of [.17,.3,.47]){g.beginPath();g.arc(cx,cy,w*r,0,TAU);g.stroke();}}),color:0xffffff,roughness:.2,emissive:0x302018,emissiveMap:null});fam='warmPane';}
 if(jjM){if(!jjM.map)jjM.color.convertSRGBToLinear();jjM.userData.fam=fam;}
 return JJ_SHOP_MAT[jjK]=jjM;}
function jjShopPut(jjName,jjGeoK,jjMatK,jjX,jjY,jjZ,jjSX,jjSY,jjSZ,jjTint,jjQ){jjPut('jj_shop_'+jjName,jjShopGeo(jjGeoK),typeof jjMatK==='string'?jjShopMat(jjMatK):jjMatK,jjX,jjY,jjZ,jjSX,jjSY,jjSZ,jjTint,jjQ);}
// ---- goods primitives (y = the BASE of the object unless named *C)
function jjShopBlock(jjX,jjY,jjZ,jjW,jjH,jjD,jjHex,jjRy){jjShopPut('goodsbox','box','goods',jjX,jjY+jjH/2,jjZ,jjW,jjH,jjD,jjHex,jjRy?qEuler(0,jjRy,0):undefined);}
function jjShopBallC(jjX,jjY,jjZ,jjRx,jjRy,jjRz,jjHex,jjMatK){jjShopPut('ball_'+(jjMatK||'goods'),'ball',jjMatK||'goods',jjX,jjY,jjZ,jjRx,jjRy,jjRz,jjHex);}
function jjShopCylC(jjX,jjY,jjZ,jjR,jjH,jjHex,jjQ,jjMatK){jjShopPut('cyl_'+(jjMatK||'goods'),'cyl',jjMatK||'goods',jjX,jjY,jjZ,jjR,jjH,jjR,jjHex,jjQ);}
function jjShopCone(jjX,jjY,jjZ,jjR,jjH,jjHex){jjShopPut('cone','cone','goods',jjX,jjY+jjH/2,jjZ,jjR,jjH,jjR,jjHex);}
function jjShopRod(jjA,jjB,jjR,jjHex,jjMatK){const jjD=new THREE.Vector3(jjB[0]-jjA[0],jjB[1]-jjA[1],jjB[2]-jjA[2]),jjL=jjD.length();if(jjL<.001)return;jjShopCylC((jjA[0]+jjB[0])/2,(jjA[1]+jjB[1])/2,(jjA[2]+jjB[2])/2,jjR,jjL,jjHex,new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),jjD.normalize()),jjMatK);}
function jjShopSteel(jjX,jjY,jjZ,jjW,jjH,jjD,jjQ){jjShopPut('steel','box','steel',jjX,jjY,jjZ,jjW,jjH,jjD,undefined,jjQ);}
const JJ_SHOP_QX=qEuler(Math.PI/2,0,0),JJ_SHOP_QZ=qEuler(0,0,Math.PI/2);
function jjShopCrate(jjX,jjY,jjZ,jjS,jjRy){jjShopBlock(jjX,jjY,jjZ,jjS,jjS*.8,jjS,0x9c7448,jjRy);for(const jjF of [.22,.62])jjBox(jjX,jjY+jjS*.8*jjF,jjZ,jjS+.03,.06,jjS+.03,'wood',undefined,jjRy);}
function jjShopSack(jjX,jjY,jjZ,jjR,jjHex){const jjC=jjHex||0xcbb488;jjShopBallC(jjX,jjY+jjR*1.05,jjZ,jjR,jjR*1.08,jjR*.9,jjC);jjShopBallC(jjX,jjY+jjR*2.05,jjZ,jjR*.36,jjR*.3,jjR*.36,jjC);jjShopCylC(jjX,jjY+jjR*1.82,jjZ,jjR*.22,jjR*.14,0x5a3a20);}
function jjShopOpenSack(jjX,jjY,jjZ,jjR,jjH,jjFill){jjShopCylC(jjX,jjY+jjH/2,jjZ,jjR,jjH,0xcbb488);jjShopCylC(jjX,jjY+jjH,jjZ,jjR*1.12,.09,0xbba070);jjShopBallC(jjX,jjY+jjH,jjZ,jjR*.98,jjR*.45,jjR*.98,jjFill);}
function jjShopBarrel(jjX,jjY,jjZ,jjR,jjH){jjShopCylC(jjX,jjY+jjH/2,jjZ,jjR,jjH,0x7a5230);for(const jjF of [.18,.82])jjShopCylC(jjX,jjY+jjH*jjF,jjZ,jjR*1.04,.07,0x35302c);jjShopCylC(jjX,jjY+jjH+.01,jjZ,jjR*.9,.03,0x5a3a20);}
function jjShopBasket(jjX,jjY,jjZ,jjR,jjHex){jjShopCylC(jjX,jjY+.14,jjZ,jjR,.28,0xb48a50);jjShopCylC(jjX,jjY+.29,jjZ,jjR*1.06,.05,0x8a6a3a);const jjB=jjR*.34;
 jjShopBallC(jjX,jjY+.3+jjB*.5,jjZ,jjB,jjB,jjB,jjHex);for(let jjK=0;jjK<6;jjK++){const jjA=jjK*TAU/6;jjShopBallC(jjX+Math.cos(jjA)*jjR*.6,jjY+.3+jjB*.2,jjZ+Math.sin(jjA)*jjR*.6,jjB,jjB,jjB,jjHex);}}
function jjShopJar(jjX,jjY,jjZ,jjS,jjHex,jjMatK){const jjM=jjMatK||'glaze';jjShopBallC(jjX,jjY+.36*jjS,jjZ,.3*jjS,.36*jjS,.3*jjS,jjHex,jjM);jjShopCylC(jjX,jjY+.78*jjS,jjZ,.12*jjS,.2*jjS,jjHex,undefined,jjM);jjShopCylC(jjX,jjY+.9*jjS,jjZ,.17*jjS,.05*jjS,jjHex,undefined,jjM);}
function jjShopCounter(jjX,jjY,jjZ,jjW,jjD,jjH,jjMat){jjBox(jjX,jjY+(jjH-.08)/2,jjZ,jjW,jjH-.08,jjD,jjMat||'brickDeep');jjBox(jjX,jjY+jjH-.04,jjZ,jjW+.14,.08,jjD+.14,'marble');}
// shelving against a wall face at z (the shelves stand in front of it): returns the shelf-top heights
function jjShopShelves(jjX,jjY,jjZ,jjW,jjH,jjN,jjDep){jjDep=jjDep||.4;const jjOut=[];for(const jjS of [-1,1])jjBox(jjX+jjS*(jjW/2-.04),jjY+jjH/2,jjZ+jjDep/2,.08,jjH,jjDep,'wood');
 for(let jjI=0;jjI<jjN;jjI++){const jjYY=jjY+.35+jjI*(jjH-.45)/Math.max(1,jjN-1);jjBox(jjX,jjYY,jjZ+jjDep/2,jjW,.05,jjDep,'wood');jjOut.push(jjYY+.025);}return jjOut;}
// Perimeter string course (4 exterior strips; pass noFront=true on ground-level courses so open shop stalls stay 100% open!)
function jjShopBand(jjCx,jjCz,jjW,jjD,jjY,jjH,jjOut,jjMat,jjNoFront){const t=.16,p=jjOut||.06;
 if(!jjNoFront)jjBox(jjCx,jjY,jjCz+jjD/2+p-t/2,jjW+p*2,jjH,t,jjMat);
 jjBox(jjCx,jjY,jjCz-jjD/2-p+t/2,jjW+p*2,jjH,t,jjMat);
 for(const s of [-1,1])jjBox(jjCx+s*(jjW/2+p-t/2),jjY,jjCz,t,jjH,jjD,jjMat);}
// Low stair-well balustrade along [x0..x1] at z
function jjShopStairRail(jjX0,jjX1,jjY,jjZ){const L=Math.abs(jjX1-jjX0),cx=(jjX0+jjX1)/2;if(L<.15)return;
 jjBox(cx,jjY+.88,jjZ,L,.06,.06,'wood');const n=Math.max(2,Math.round(L/.42));
 for(let i=0;i<=n;i++)jjBox(Math.min(jjX0,jjX1)+L*i/n,jjY+.44,jjZ,.05,.88,.05,'wood');}
// Walkable interior staircase with closed overlapping risers and tucked under-tread stringer
function jjShopWalkStair(jjA0,jjA1,jjFixed,jjW,jjY0,jjY1,jjAlongX,jjMat){
 const rise=jjY1-jjY0,run=Math.abs(jjA1-jjA0),dir=jjA1>jjA0?1:-1,n=Math.max(4,Math.ceil(rise/.21)),sd=run/n,sh=rise/n,m=jjMat||'wood';
 for(let i=0;i<n;i++){const ac=jjA0+dir*sd*(i+.5),yt=jjY0+sh*(i+1),hh=Math.min(.34,yt-jjY0);
  if(jjAlongX)jjBox(ac,yt-hh/2,jjFixed,sd+.04,hh,jjW,m);else jjBox(jjFixed,yt-hh/2,ac,jjW,hh,sd+.04,m);}
 if(rise>.6){const sy0=Math.max(jjY0+.05,jjY0+sh-.22),sy1=Math.max(sy0+.1,jjY1-.24);
  if(jjAlongX)jjBeam([jjA0+dir*sd*.6,sy0,jjFixed],[jjA1-dir*sd*.4,sy1,jjFixed],.055,m);else jjBeam([jjFixed,sy0,jjA0+dir*sd*.6],[jjFixed,sy1,jjA1-dir*sd*.4],.055,m);}}

// ---- architecture
// Hollow walkable two-storey shop shell: plinth, hollow ground back workroom, open stall, hollow upper living floor,
// interior staircases (ground -> upper, plus upper -> rooftop mumty on flat-roofed shops), windows and room furnishings.
function jjShopShell(jjO){const S={w:jjO.w,d:jjO.d,bh:jjO.bh===undefined?.3:jjO.bh,pw:jjO.pw||.5};
 S.ww=S.w-.3;S.fz=jjO.fz!==undefined?jjO.fz:S.d/2-.3;S.zb=-S.d/2+.15;S.zp=S.fz-(jjO.sd||3.4);
 S.y1=S.bh;S.y2=S.bh+jjO.h1;S.y3=S.y2+jjO.h2;
 const wt=.28,m1=jjO.m1||'brick',m2=jjO.m2||m1,jjSw=jjO.stallW||S.ww-2*S.pw;S.sw=jjSw;
 const uf=jjO.upperFz!==undefined?jjO.upperFz:S.fz;S.uf=uf;
 const x0=-S.ww/2,x1=S.ww/2,ix0=x0+wt,ix1=x1-wt,iz0=S.zb+wt,iz1=S.zp-.13,uiz1=uf-wt;
 const doorX=jjO.doorX!==undefined?jjO.doorX:(jjO.stallX||0);S.doorX=doorX;

 // Solid low plinth + front threshold step + stall marble floor + back-room interior paving slab
 jjBox(0,S.bh/2,0,S.w,S.bh,S.d,'brickDeep');
 if(S.bh>.18)jjBox(0,S.bh*.25,S.d/2+.15,S.w-.2,S.bh*.5,.30,'brickDeep');
 jjBox(jjO.stallX||0,S.bh+.015,(S.zp+S.fz)/2,jjSw,.03,S.fz-S.zp,'marble');
 jjIntSlab(ix0,ix1,iz0,iz1+.13,S.y1+.02,.04,'ochre');

 // Ground back-room hollow 0.28 m walls (back, left, right, and partition at S.zp)
 jjBox(0,(S.y1+S.y2)/2,S.zb+wt/2,S.ww,jjO.h1,wt,m1);
 for(const s of [-1,1])jjIntWallWithOpening(S.zb+wt,S.zp-.13,s*(S.ww/2-wt/2),S.y1,S.y2,wt,false,m1,
  jjO.noSideWin?[]:[[(iz0+iz1)/2-.05,(iz0+iz1)/2+.75,S.y1+1.15,S.y1+2.25]]);
 const dw=jjO.openArch?1.26:1.12,dh=jjO.openArch?2.42:2.24;
 jjIntWallWithOpening(x0+wt,x1-wt,S.zp-.01,S.y1,S.y2,.24,true,m1,[[doorX-dw/2,doorX+dw/2,S.y1,S.y1+dh]]);
 if(jjO.openArch){
  for(const s of [-1,1])jjBox(doorX+s*(dw/2+.1),S.y1+dh/2,S.zp,.2,dh,.28,'marble');
  jjBox(doorX,S.y1+dh+.11,S.zp,dw+.44,.22,.3,'marble');
 }else{
  jjDoor(doorX,S.y1,S.zp,1.12,2.24,0,{leaf:'wood'});
  jjBox(doorX,S.y1+2.54,S.zp+.06,1.48,.12,.14,'marble');
 }
 if(!jjO.noSideWin)for(const s of [-1,1])jjWindow(s*S.ww/2,S.y1+1.7,(iz0+iz1)/2+.35,.76,1.06,s*Math.PI/2,{});

 // Optional hollow front-left street vestibule (alchemy & jeweler) so street doors walk straight into the shop
 if(jjO.vestibule){const V=jjO.vestibule,vx0=V.x0,vx1=V.x1,vdx=V.doorX,vdw=V.doorW||1.08,vdh=V.doorH||2.36,vdy=V.doorY!==undefined?V.doorY:S.y1;
  jjIntWallWithOpening(S.zp+.11,S.fz-wt,vx0+wt/2,S.y1,S.y2,wt,false,m1,[]);
  jjIntWallWithOpening(S.zp+.11,S.fz-wt,vx1-wt/2,S.y1,S.y2,wt,false,m1,[]);
  jjIntWallWithOpening(vx0,vx1,S.fz-wt/2,S.y1,S.y2,wt,true,m1,[[vdx-vdw/2,vdx+vdw/2,vdy,vdy+vdh]]);
  jjIntSlab(vx0+wt,vx1-wt,S.zp,S.fz-wt,S.y1+.025,.05,'marble');
 }

 // Ground stall side piers
 if(!jjO.noPiers)for(const jjS of [-1,1])jjBox(jjS*(S.ww/2-S.pw/2),S.y1+jjO.h1/2,(S.zp+S.fz)/2,S.pw,jjO.h1,S.fz-S.zp,m1);

 // Flight 1: walkable interior staircase (S.y1 -> S.y2) along the back wall
 const land1=jjO.h1>4.1?1.12:1.18,maxRun1=jjO.h1>4.1?4.2:3.75;
 const spanX=ix1-ix0,run1=Math.min(maxRun1,spanX-2*land1),stA0=ix0+land1,stA1=stA0+run1,stW=1.16,stZ1=iz0+stW/2+.02;
 const hole1=[stA0,stA1,iz0,iz0+stW+.06];
 jjShopWalkStair(stA0,stA1,stZ1,stW,S.y1+.02,S.y2,true,'wood');

 // Upper floor slab at S.y2 (spanning back wall to S.fz so loggias/terraces also have floor slabs)
 jjIntSlab(x0,x1,S.zb,S.fz,S.y2,.18,uf<S.fz-.05?'marble':'ochre',hole1);
 jjShopStairRail(stA0,stA1,S.y2,iz0+stW+.09);jjBox(stA0,S.y2+.44,iz0+(stW+.09)/2,.05,.88,stW+.09,'wood');

 // Upper-floor hollow 0.28 m walls (back, sides, and front at uf with optional balcony/loggia door openings)
 const ufOps=(jjO.upperFrontDoors||[]).map(d=>[d[0]-d[1]/2,d[0]+d[1]/2,S.y2,S.y2+d[2]]);
 const ubWinX=Math.min(ix1-.75,stA1-.45);
 jjIntWallWithOpening(x0,x1,S.zb+wt/2,S.y2,S.y3,wt,true,m2,[[ubWinX-.42,ubWinX+.42,S.y2+1.15,S.y2+2.25]]);
 jjWindow(ubWinX,S.y2+1.7,S.zb,.8,1.08,Math.PI,{shutter:true});
 const usWinZ=(iz0+2.5+uiz1)/2;
 for(const s of [-1,1]){
  jjIntWallWithOpening(S.zb+wt,uf-wt,s*(S.ww/2-wt/2),S.y2,S.y3,wt,false,m2,[[usWinZ-.42,usWinZ+.42,S.y2+1.15,S.y2+2.25]]);
  jjWindow(s*S.ww/2,S.y2+1.7,usWinZ,.8,1.08,s*Math.PI/2,{});
 }
 jjIntWallWithOpening(x0,x1,uf-wt/2,S.y2,S.y3,wt,true,m2,ufOps);
 if(jjO.course!==false)jjShopBand(0,(S.zb+S.fz)/2,S.ww,S.fz-S.zb,S.y2+.1,.2,.07,'marble');

 // Flight 2 + Rooftop Mumty (S.y2 -> S.y3) on flat-roofed terrace shops
 let hole2=null;
 if(!jjO.noRoofStair){
  const b0=.78,b1=-2.42,stZ2=iz0+stW+.70;
  hole2=[b1,b0,stZ2-stW/2-.03,stZ2+stW/2+.03];
  jjShopWalkStair(b0,b1,stZ2,stW,S.y2,S.y3,true,'wood');
  jjShopStairRail(b1,b0,S.y2,stZ2+stW/2+.06);
  // Hollow rooftop mumty enclosing hole2 + 1.24 m top landing on the left, with door onto front terrace
  const mt=.22,mx0=Math.max(x0+.26,b1-1.26),mx1=b0+.26,mz0=hole2[2]-mt,mz1=hole2[3]+mt,mh=2.36,mdx=(mx0+b1)/2;
  jjBox((mx0+mx1)/2,S.y3+mh/2,mz0+mt/2,mx1-mx0,mh,mt,m2);
  for(const xw of [mx0+mt/2,mx1-mt/2])jjBox(xw,S.y3+mh/2,(mz0+mz1)/2,mt,mh,mz1-mz0-2*mt,m2);
  jjIntWallWithOpening(mx0,mx1,mz1-mt/2,S.y3,S.y3+mh,mt,true,m2,[[mdx-.54,mdx+.54,S.y3,S.y3+2.16]]);
  jjDoor(mdx,S.y3,mz1-mt/2,1.08,2.16,0,{leaf:'wood'});
  jjBox((mx0+mx1)/2,S.y3+mh+.07,(mz0+mz1)/2,mx1-mx0+.18,.14,mz1-mz0+.18,'brickDeep');
 }
 jjIntSlab(x0,x1,S.zb,uf,S.y3,.18,m2,hole2);

 // Furnish ground workroom and upper live-in apartment (jeli-screened teak bed, wardrobe, meal table & chulha hearth!)
 jjFurnishRoom(ix0,ix1,iz0+stW+.12,iz1,S.y1+.02,'shop_back',[doorX-.85,doorX+.85,iz1-1.35,iz1+.2],Math.round(S.w*13));
 const uz0=iz0+(jjO.noRoofStair?stW+.14:stW*2+.82);
 jjFurnishRoom(ix0,ix1,uz0,uiz1,S.y2,'shop_living',jjO.upperAvoid||null,Math.round(S.d*17)+3);
 return S;}
function jjShopParapet(S,jjH,jjMat,jjO){jjO=jjO||{};const t=.28,L=S.fz-S.zb,cz=(S.zb+S.fz)/2,y=S.y3;
 jjBox(0,y+jjH/2,S.fz-t/2,S.ww,jjH,t,jjMat);jjBox(0,y+jjH/2,S.zb+t/2,S.ww,jjH,t,jjMat);for(const s of [-1,1])jjBox(s*(S.ww/2-t/2),y+jjH/2,cz,t,jjH,L-2*t,jjMat);
 if(jjO.coping!==false){const c=jjO.coping||'marble';jjBox(0,y+jjH+.06,S.fz-t/2,S.ww+.1,.12,t+.1,c);jjBox(0,y+jjH+.06,S.zb+t/2,S.ww+.1,.12,t+.1,c);for(const s of [-1,1])jjBox(s*(S.ww/2-t/2),y+jjH+.06,cz,t+.1,.12,L-2*t,c);}
 if(jjO.crenel){const mh=.5,yy=y+jjH+.12+mh/2,n=Math.max(3,Math.round(S.ww/.8)|1);for(let i=0;i<n;i+=2){const x=-S.ww/2+(i+.5)*S.ww/n;for(const z of [S.fz-t/2,S.zb+t/2])jjBox(x,yy,z,S.ww/n*.9,mh,t+.04,jjO.crenel);}
  const m=Math.max(3,Math.round((L-2*t)/.8)|1);for(let i=0;i<m;i+=2){const z=S.zb+t+(i+.5)*(L-2*t)/m;for(const s of [-1,1])jjBox(s*(S.ww/2-t/2),yy,z,t+.04,mh,(L-2*t)/m*.9,jjO.crenel);}}}
// fills the rectangle above a parabolic arch (as jjArch draws it: outer curve y=H(1-(2x/W)^2)) up to topY, in strips recessed behind the ring
function jjShopSpandrel(jjXc,jjY0,jjZ,jjW,jjH,jjTop,jjDep,jjMat){const N=8;for(let i=0;i<N;i++){const xi=i*jjW/2/N,xo=(i+1)*jjW/2/N,bot=jjY0+jjH*(1-Math.pow(2*xo/jjW,2));if(bot>=jjTop-.02)continue;
 for(const s of [-1,1])jjBox(jjXc+s*(xi+xo)/2,(bot+jjTop)/2,jjZ,jjW/2/N+.02,jjTop-bot,jjDep,jjMat);}}
// columns with arches springing from their capitals, filled spandrels and an entablature whose top is topY (proud arch depth -> zero Z-fight!)
function jjShopArcade(jjX,jjY,jjZ,jjN,jjBay,jjColH,jjTop,jjO){jjO=jjO||{};const r=jjO.r||.28,dep=jjO.depth||.6,ha=jjTop-.5-(jjY+jjColH);
 for(let i=0;i<=jjN;i++)jjColumn(jjX-jjN*jjBay/2+i*jjBay,jjY,jjZ,r,jjColH,{pattern:jjO.pattern||'diamond'});
 for(let i=0;i<jjN;i++){const xc=jjX-jjN*jjBay/2+(i+.5)*jjBay;jjArch(xc,jjY+jjColH,jjZ,jjBay-.02,ha,0,{depth:dep+.08});jjShopSpandrel(xc,jjY+jjColH,jjZ,jjBay-.02,ha,jjTop-.5,Math.max(.18,dep-.08),jjO.mat||'brick');}
 jjBox(jjX,jjTop-.25,jjZ,jjO.entW||jjN*jjBay+r*3,.5,dep+.18,jjO.ent||'marble');}
// a window on a front face: frame, pane, marble sill and hood
function jjShopWin(jjX,jjYc,jjZ,jjW,jjH,jjO){jjO=jjO||{};jjWindow(jjX,jjYc,jjZ,jjW,jjH,0,{shutter:jjO.shutter,lit:jjO.lit});if(jjO.lit)for(const sx of [-1,1])jjBox(jjX+sx*jjW/4,jjYc,jjZ+.135,jjW*.44,jjH*.94,.01,'glow');
 jjBox(jjX,jjYc-jjH/2-.26,jjZ+.12,jjW+.5,.12,.3,'marble');jjBox(jjX,jjYc+jjH/2+.3,jjZ+.1,jjW+.6,.16,.26,jjO.hood||'marble');}
// a half-cylinder vault: axis along local z, springing at y, radius r across x, rising `rise`
function jjShopVault(jjX,jjY,jjZ,jjR,jjLen,jjRise,jjMat){jjPut('jj_shop_vault_'+jjMat,jjShopGeo('half'),JMAT[jjMat],jjX,jjY,jjZ,jjR,jjLen,jjRise,undefined,qEuler(-Math.PI/2,0,0));}
// a chhatri: four slim marble columns on a platform, an eave slab and a small dome
function jjShopChhatri(jjX,jjY,jjZ,jjS,jjH,jjKind){jjBox(jjX,jjY+.12,jjZ,jjS+.3,.24,jjS+.3,'marble');for(const sx of [-1,1])for(const sz of [-1,1]){jjCylinder(jjX+sx*jjS/2,jjY+.24+jjH/2,jjZ+sz*jjS/2,.1,jjH,'marble');jjBox(jjX+sx*jjS/2,jjY+.3,jjZ+sz*jjS/2,.28,.12,.28,'brickYellow');}
 jjBox(jjX,jjY+.24+jjH+.08,jjZ,jjS+.6,.16,jjS+.6,'marble');jjBox(jjX,jjY+.24+jjH+.24,jjZ,jjS+.2,.16,jjS+.2,'brickYellow');jjDome(jjX,jjY+.24+jjH+.32,jjZ,jjS*.5,{kind:jjKind||'terracotta',shape:'hemi'});return jjY+.24+jjH+.32+jjS*.5;}
// a jharokha: a hollow projecting 3-sided glazed oriel on stepped corbels, opening directly into the upper room!
function jjShopJharokha(jjX,jjY,jjZ,jjW,jjH,jjO){jjO=jjO||{};const dp=jjO.dp||.9,zc=jjZ+dp/2,wh=jjH-1.1,wy=jjY+.8+wh/2;
 jjRegOpening(jjX,jjY+.78,jjY+jjH-.28,jjZ,jjW-.32,0,{isBay:true});
 for(let i=0;i<3;i++)jjBox(jjX,jjY-.16-i*.22,jjZ+(dp-.12)*(1-i*.3)/2,jjW-.3-i*.5,.2,(dp-.12)*(1-i*.3),i===1?'brickYellow':'marble');
 jjBox(jjX,jjY-.05,zc,jjW,.1,dp,'marble');
 jjBox(jjX,jjY+.42,jjZ+dp-.06,jjW-.1,.75,.1,'woodCarved');for(const sx of [-1,1])jjBox(jjX+sx*(jjW/2-.05),jjY+.42,zc,.1,.75,dp-.1,'woodCarved');
 jjBox(jjX,jjY+.80,zc,jjW-.04,.06,dp-.04,'marble');
 // 3 thin glass panes (front + left/right sides) so the bay interior is completely hollow and see-through!
 jjBox(jjX,wy,jjZ+dp-.10,jjW-.28,wh,.04,'glass');
 for(const sx of [-1,1]){
  jjBox(jjX+sx*(jjW/2-.08),wy,zc,.04,wh,dp-.24,'glass');
  jjBox(jjX+sx*(jjW/2-.07),wy,jjZ+.08,.12,wh,.12,'marble');
 }
 const n=Math.round((jjW-.3)/.22);for(let i=1;i<n;i++)jjBox(jjX-(jjW-.3)/2+i*(jjW-.3)/n,wy,jjZ+dp-.07,.035,wh,.035,'wood');
 for(let k=1;k<4;k++)jjBox(jjX,jjY+.8+k*wh/4,jjZ+dp-.07,jjW-.3,.035,.035,'wood');
 for(const sx of [-1,0,1])jjBox(jjX+sx*(jjW/2-.08),wy,jjZ+dp-.06,.14,wh,.14,'marble');
 jjBox(jjX,jjY+jjH-.22,zc+.05,jjW+.3,.14,dp+.3,'marble');
 jjWithYaw(jjX,jjY+jjH-.15,zc+.05,Math.PI/2,()=>jjShopVault(jjX,jjY+jjH-.15,zc+.05,(dp+.3)/2,jjW+.3,jjO.rise||.55,jjO.roof||'tile'));
 if(jjO.finial)jjShopFinial(jjX,jjY+jjH-.15+(jjO.rise||.55)-.03,zc+.05,1);}
// hung round shield on a wall face (faces +z unless wrapped in jjWithYaw)
function jjShopShield(jjX,jjYc,jjZ,jjR,jjHex){jjShopCylC(jjX,jjYc,jjZ+.04,jjR,.06,jjHex,JJ_SHOP_QX);jjShopPut('ring_gold','ring','gold',jjX,jjYc,jjZ+.07,jjR*.94,jjR*.94,jjR*.6);jjShopBallC(jjX,jjYc,jjZ+.08,jjR*.24,jjR*.24,jjR*.18,undefined,'gold');}
// a small gold finial (jjDome's own finial is a fixed 0.24 m ball, too big on a dome under ~0.5 m)
function jjShopFinial(jjX,jjY,jjZ,jjS){jjShopCylC(jjX,jjY+.05*jjS,jjZ,.12*jjS,.1*jjS,undefined,undefined,'gold');jjShopBallC(jjX,jjY+.22*jjS,jjZ,.15*jjS,.18*jjS,.15*jjS,undefined,'gold');jjShopCone(jjX,jjY+.36*jjS,jjZ,.05*jjS,.4*jjS,0xd9a520);}
function jjShopLantern(jjX,jjY,jjZ){jjBox(jjX,jjY+.42,jjZ-.18,.05,.05,.36,'iron');jjBox(jjX,jjY,jjZ,.26,.36,.26,'glow');for(const sx of [-1,1])for(const sz of [-1,1])jjBox(jjX+sx*.13,jjY,jjZ+sz*.13,.03,.4,.03,'iron');jjBox(jjX,jjY+.22,jjZ,.34,.06,.34,'gold');jjBox(jjX,jjY+.3,jjZ,.12,.12,.12,'gold');}
const JJ_SHOP_TAGS=(jjW)=>({type:['market/shop','single-family dwelling'],wealth:jjW||'middle',lit:jjW==='rich'});

// =============================================================== 1. WEAPONSMITH: red brick, two-bay arcade, crenellated terrace, forge chimney
function buildJjShopWeapons(jjG,jjO){reseed(9200+(jjO.v|0));
 const S=jjShopShell({w:8.4,d:9,h1:3.5,h2:3.2,sd:3.6,pw:.45,doorX:.88,m1:'brick',m2:'brick'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh;
 jjShopArcade(0,bh,fz-.3,2,(S.ww-.4)/2,1.8,y2,{r:.3,pattern:'diamond',depth:.6,mat:'brick',entW:S.ww});
 for(const y of [bh+.7,y3-.5])jjShopBand(0,(S.zb+fz)/2,S.ww,fz-S.zb,y,.18,.04,'brickYellow',y<y2);
 // living floor: two shuttered windows, the sign between them, banners on the corners
 for(const x of [-2.3,2.3])jjShopWin(x,y2+1.85,fz,1.0,1.2,{shutter:true});
 jjShopParapet(S,.75,'brick',{crenel:'brickYellow'});
 jjChimneyStack(2.25,y3,-2.4,{n:3,h:2.3,r:.3,patterns:['spiral','chevron','diamond'],seed:1});
 // the forge in the right of the stall: hearth, coals, hood and flue into the stack above
 const fx=2.60,fzz=S.zp+.75;jjBox(fx,bh+.45,fzz,1.35,.9,1.3,'brickDark');jjBox(fx,bh+.93,fzz,1.0,.06,.9,'glow');jjBox(fx,bh+2.15,fzz,1.45,.5,1.4,'brickDeep');jjBox(fx,bh+2.95,fzz-.2,.7,1.2,.7,'brickDeep');
 jjBox(fx-.86,bh+.5,fzz,.32,.45,.8,'wood');jjBox(fx-.86,bh+.78,fzz,.28,.1,.7,'iron');
 // anvil on a stump in front of forge, quench trough (leaving x ~ 0.88 right-bay aisle wide open to back door!)
 jjShopCylC(2.05,bh+.22,S.zp+2.3,.28,.44,0x6a4a2a);jjBox(2.05,bh+.56,S.zp+2.3,.3,.24,.22,'iron');jjBox(2.05,bh+.74,S.zp+2.3,.66,.13,.24,'iron');jjBox(2.46,bh+.76,S.zp+2.3,.2,.08,.12,'iron');
 jjBox(3.05,bh+.3,S.zp+2.3,.5,.6,1.0,'wood');jjBox(3.05,bh+.58,S.zp+2.3,.4,.04,.9,'water');
 // the counter with blades laid out, and a sword rack on the stall's left back wall
 jjShopCounter(-1.95,bh,fz-1.05,2.8,.7,1.0,'brickDeep');
 for(let i=0;i<4;i++){const x=-3.05+i*.7;jjShopSteel(x,bh+1.02,fz-1.05,.08,.02,.62,qEuler(0,.3,0));jjBox(x-.12,bh+1.03,fz-1.05+.32*Math.cos(.3),.22,.04,.05,'gold',undefined,.3);}
 const rz=S.zp+.12;for(const x of [-3.25,-.45])jjBox(x,bh+1.25,rz,.12,2.5,.12,'wood');for(const y of [bh+.55,bh+1.95])jjBox(-1.85,y,rz,2.9,.1,.1,'wood');
 for(let i=0;i<6;i++){const x=-3.0+i*.45;jjShopSteel(x,bh+1.15,rz+.1,.07,1.0,.02);jjBox(x,bh+1.68,rz+.1,.3,.05,.07,'gold');jjShopCylC(x,bh+1.82,rz+.1,.025,.24,0x3a2418);jjShopBallC(x,bh+1.96,rz+.1,.04,.04,.04,undefined,'gold');}
 for(let i=0;i<3;i++){const x=-3.55+i*.18;jjBeam([x,bh,S.zp+1.2],[x,bh+2.9,S.zp+1.0],.025,'wood');jjShopCone(x,bh+2.88,S.zp+1.0,.05,.3,0xc4c8cc);}
 // a street rack under the awning: posts, a top bar, hanging blades and two axes; a grindstone
 const sx0=2.5,sz0=fz+1.7;for(const dx of [-.8,.8])jjBox(sx0+dx,.8,sz0,.1,1.6,.1,'wood');jjBox(sx0,1.6,sz0,1.8,.1,.12,'wood');jjBox(sx0,.05,sz0,1.9,.1,.5,'wood');
 for(let i=0;i<4;i++){const x=sx0-.6+i*.4;jjShopSteel(x,.98,sz0+.08,.07,.9,.02);jjBox(x,1.45,sz0+.08,.26,.05,.06,'gold');}
 for(const dx of [-.95,.95]){jjBeam([sx0+dx,.1,sz0+.25],[sx0+dx*.92,1.5,sz0+.12],.03,'wood');jjShopSteel(sx0+dx*.92,1.35,sz0+.2,.32,.24,.03);}
 const gx=-2.7,gz=fz+1.9;for(const dx of [-.3,.3])jjBox(gx+dx,.4,gz,.08,.8,.5,'wood');jjShopCylC(gx,.85,gz,.42,.14,0x9a948a,JJ_SHOP_QZ);jjBox(gx,.1,gz+.45,.9,.2,.3,'wood');
 // sockets: one long awning on posts, the sign over the arcade, two banners
 jjAwning(0,y2+.32,fz+.08,0,{w:S.ww-.5,d:2.4,drop:.75,h:y2+.32-.75,scheme:'gold'});
 sock('sign',0,y2+.85,fz+.05,0,{w:2.3,h:.72,trade:'WEAPONS'});
 for(const x of [-3.45,3.45])jjBanner(x,y3-.15,fz+.02,0,{w:.62,h:2.0});
 jjReg('Weaponsmith forge',fx,fzz,1.2,y3+3.7,{type:['market/shop','industry']});jjReg('Weaponsmith stall',0,(S.zp+fz)/2,3.4,S.y2);jjReg('Weaponsmith living floor',0,0,4.2,y3,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_weapons',name:'Weaponsmith',family:'shops',row:'Shops',w:8.4,d:9,h:11.9,r:6,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopWeapons});

// =============================================================== 2. ARMOURER: yellow brick, one big arch, barrel vault with a round gable
function buildJjShopArmor(jjG,jjO){reseed(9210+(jjO.v|0));
 const W=4.9,S=jjShopShell({w:7.2,d:8.6,h1:4.6,h2:2.9,sd:3.6,pw:(7.2-.3-W)/2,doorX:1.80,noRoofStair:true,noSideWin:true,m1:'brickYellow',m2:'brickYellow'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh;
 jjArch(0,bh,fz-.24,W,4.25,0,{depth:.76});jjShopSpandrel(0,bh,fz-.28,W,4.25,y2,.50,'brickYellow');
 jjBox(0,y2-.2,fz-.1,S.ww+.08,.4,.3,'brick');for(const y of [bh+.65,y3-.35])jjShopBand(0,(S.zb+fz)/2,S.ww,fz-S.zb,y,.2,.04,'brick',y<y2);
 for(const s of [-1,1]){jjBox(s*(S.ww/2-.06),y3/2,fz-.05,.24,y3,.3,'brick');}
 // the vault: tiles over the whole roof, a brick gable proud of the front with a gold porthole, marble eaves
 const cz=(S.zb+fz)/2,L=fz-S.zb;jjShopVault(0,y3,cz,S.ww/2+.2,L+.3,2.0,'tile');jjShopVault(0,y3,fz+.05,S.ww/2-.05,.4,1.9,'brickYellow');
 jjShopBand(0,cz,S.ww,L,y3+.06,.12,.25,'marble');jjPorthole(0,y3+.85,fz+.25,0,.5);jjShopFinial(0,y3+1.98,cz,1.2);
 // the stall: three armour stands under the arch (shifted slightly left so right aisle leads straight to doorX=1.80)
 const stand=(x,z,body)=>{jjBox(x,bh+.04,z,.5,.08,.5,'wood');jjShopCylC(x,bh+.6,z,.04,1.1,0x5a3a24);jjShopCylC(x,bh+1.0,z,.26,.4,body);jjShopPut('cuirass','cyl','steel',x,bh+1.45,z,.25,.55,.19);
  for(const s of [-1,1])jjShopBallC(x+s*.27,bh+1.68,z,.13,.11,.13,undefined,'steel');jjShopBallC(x,bh+1.92,z,.15,.17,.15,undefined,'steel');jjShopCone(x,bh+2.06,z,.04,.16,0xd9a520);jjBox(x,bh+1.84,z+.13,.2,.04,.04,'gold');};
 stand(-1.75,S.zp+1.5,0xa8322a);stand(-.75,S.zp+1.05,0x2f6a8a);stand(.35,S.zp+1.5,0x6a4a2a);
 const hexes=[0xa8322a,0xd9a33a,0x2f6a8a,0x7e2220,0xc4602f];
 for(let i=0;i<4;i++)jjShopShield(-2.0+i*.95,bh+2.6+(i%2)*.35,S.zp+.02,.36,hexes[i]);
 for(const s of [-1,1])jjShopShield(s*(S.ww/2-S.pw/2),bh+2.3,fz,.38,hexes[s>0?1:0]);
 jjShopCounter(-.95,bh,fz-.55,1.8,.55,.95,'brick');for(const x of [-1.55,-.95,-.35])jjShopBallC(x,bh+1.05,fz-.55,.13,.13,.13,undefined,'steel');
 // the shield wall: a lean-to on the left side wall with a rack of shields and a bench of helmets
 const lx=-S.ww/2;jjWithYaw(lx,0,1.2,-Math.PI/2,()=>{for(let i=0;i<6;i++)jjShopShield(lx-1.5+(i%3)*1.0,1.2+Math.floor(i/3)*.95,1.2,.4,hexes[(i+2)%5]);});
 jjBox(lx-.6,.25,1.2,.6,.5,3.0,'wood');for(const z of [.3,.9,1.5,2.1])jjShopBallC(lx-.6,.62,z,.14,.16,.14,undefined,'steel');
 // the living floor: windows with small bracketed awnings, the sign between them, corner banners
 for(const x of [-1.85,1.85])jjShopWin(x,y2+1.4,fz,.85,1.15,{shutter:false});
 for(const x of [-1.85,1.85])jjAwning(x,y2+2.5,fz+.05,0,{w:1.5,d:.75,drop:.28,posts:false,scheme:'turq'});
 jjAwning(lx,3.1,1.2,-Math.PI/2,{w:3.6,d:1.6,drop:.6,h:3.1-.6,scheme:'red'});
 sock('sign',0,y2+1.35,fz+.03,0,{w:1.7,h:.68,trade:'ARMOR'});
 for(const x of [-3.0,3.0])jjBanner(x,y3-.1,fz+.12,0,{w:.5,h:1.9});
 jjReg('Armourer stall',0,(S.zp+fz)/2,2.8,y2);jjReg('Armourer shield wall',lx-.9,1.2,1.9,3.2);jjReg('Armourer living floor',0,0,3.8,y3+2,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_armor',name:'Armourer',family:'shops',row:'Shops',w:10.2,d:8.6,h:10.2,r:5.1,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopArmor});

// =============================================================== 3. GENERAL GOODS: ochre plaster, timber shopfront under a jharokha, rooftop pavilion
function buildJjShopGeneral(jjG,jjO){reseed(9220+(jjO.v|0));
 const S=jjShopShell({w:10,d:8.4,h1:3.3,h2:3.1,sd:3.7,pw:.45,doorX:1.10,m1:'ochre',m2:'ochre'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh;
 for(const s of [-1,1])for(let k=0;k<6;k++)jjBox(s*(S.ww/2-.2),bh+.3+k*1.0,fz+.02,.44+(k%2)*.2,.42,.1,'brickDeep');      // quoins
 jjShopBand(0,(S.zb+fz)/2,S.ww,fz-S.zb,bh+.25,.5,.04,'brickDeep',true);
 // timber shopfront: posts, a carved lintel with brackets, folded-back shutters
 const px=[-3.4,-.85,2.35,3.75];for(const x of px){jjBox(x,bh+(S.y2-.4-bh)/2,fz-.12,.22,S.y2-.4-bh,.22,'wood');jjBox(x,bh+.1,fz-.12,.34,.2,.34,'marble');}
 jjBox(0,y2-.22,fz-.1,S.ww-.6,.42,.3,'wood');jjBox(0,y2-.45,fz-.02,S.ww-.8,.06,.2,'brickYellow');
 for(const x of px)for(const s of [-1,1])if(Math.abs(x+s*.35)<S.ww/2-.5)jjBeam([x+s*.1,y2-1.0,fz-.1],[x+s*.45,y2-.45,fz-.1],.05,'wood');
 for(const s of [-1,1])for(const k of [0,1])jjBox(s*(S.ww/2-.62),bh+1.5,fz-.5-k*.55,.06,2.6,.5,'wood');
 // goods: shelves on the left & right leaving a wide unobstructed aisle at x = 1.10
 const sh=jjShopShelves(-1.65,bh,S.zp,3.7,2.6,4,.4);for(const y of sh.slice(0,3))for(let i=0;i<5;i++){const x=-3.15+i*.74;if(i%3===1)jjShopJar(x,y,S.zp+.2,.5,[0xc4602f,0x3aa6a0,0xd9a33a][i%3]);else jjShopBlock(x,y,S.zp+.2,.45,.3,.3,[0xb08a5a,0xd8c8a0,0x8a6a4a][(i+Math.floor(y))%3]);}
 const shR=jjShopShelves(2.85,bh,S.zp,1.8,2.6,4,.4);for(const y of shR.slice(0,3))for(const dx of [-.45,.45])jjShopJar(2.85+dx,y,S.zp+.2,.45,0x3aa6a0);
 jjShopCounter(-1.65,bh,fz-1.2,3.2,.6,.95,'wood');for(let i=0;i<5;i++)jjShopBlock(-2.95+i*.62,bh+.95,fz-1.2,.4,.18+(i%2)*.12,.35,[0xd8c8a0,0xb08a5a,0xa8322a][i%3]);
 jjShopCrate(2.85,bh,fz-1.1,.72,.1);jjShopCrate(3.45,bh,fz-1.6,.68,-.2);jjShopCrate(3.05,bh+.58,fz-1.35,.58,.3);
 jjShopCrate(-3.9,0,fz+.9,.8,.15);jjShopCrate(-3.85,.64,fz+.85,.62,-.2);jjShopCrate(-3.0,0,fz+1.0,.7,-.1);
 for(let i=0;i<4;i++)jjShopSack(-1.8+i*.6,0,fz+.85+(i%2)*.2,.3,[0xcbb488,0xb8a070,0xd8c8a0][i%3]);
 for(const [x,z] of [[2.55,fz+.8],[3.25,fz+.95],[3.95,fz+.8]])jjShopBarrel(x,0,z,.32,.85);jjShopBarrel(2.9,.86,fz+.85,.3,.8);
 jjShopBasket(4.45,0,fz+1.0,.35,0xd8b040);
 // living floor: a jharokha over the middle bay, square shuttered windows to the sides
 jjShopJharokha(0,y2+.45,fz,2.8,2.35,{dp:.95,roof:'tile',rise:.5,finial:true});
 for(const x of [-3.2,3.2])jjShopWin(x,y2+1.6,fz,.85,1.05,{shutter:true,hood:'brickDeep'});
 jjShopParapet(S,.95,'ochre',{coping:'brickDeep'});
 jjShopChhatri(2.7,y3,-1.8,2.0,1.9,'terracotta');
 // sockets: two awnings either side of the jharokha's corbels, the sign on the parapet, a banner
 jjAwning(-3.05,y2-.0,fz+.06,0,{w:2.9,d:2.0,drop:.6,h:y2-.6,scheme:'turq'});jjAwning(3.05,y2-.0,fz+.06,0,{w:2.9,d:2.0,drop:.6,h:y2-.6,scheme:'red'});
 sock('sign',0,y3+.7,fz+.02,0,{w:2.8,h:.8,trade:'GENERAL'});
 jjBanner(-4.45,y3-.1,fz+.02,0,{w:.5,h:1.8});jjBanner(4.45,y3-.1,fz+.02,0,{w:.5,h:1.8});
 jjReg('General goods stall',0,(S.zp+fz)/2,4,y2);jjReg('General goods rooftop pavilion',2.7,-1.8,1.6,y3+4.5,{type:['single-family dwelling']});jjReg('General goods living floor',0,0,5,y3,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_general',name:'General goods',family:'shops',row:'Shops',w:10,d:8.4,h:10.4,r:6.5,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopGeneral});

// =============================================================== 4. GROCER AND BAKER: banded brick, arcaded porch with a balcony, bread oven in the yard
function buildJjShopFood(jjG,jjO){reseed(9230+(jjO.v|0));
 const w=9.6,d=9.2,bh=.3,h1=3.4,h2=3.1,bx=1.3,bw=7.0,fz=d/2-2.0,zb=-d/2+.15,zp=fz-2.8,y2=bh+h1,y3=y2+h2,wt=.28;
 const x0=bx-bw/2,x1=bx+bw/2,ix0=x0+wt,ix1=x1-wt,iz0=zb+wt,iz1=zp-.13,uiz1=fz-wt,doorX=1.45;
 jjBox(0,bh/2,0,w,bh,d,'brickDeep');jjBox(bx,bh*.25,d/2+.15,bw-.2,bh*.5,.30,'brickDeep');
 // Hollow main block (x in [-2.2, 4.8]): back workroom, stall piers, upper living floor, interior stairs & rooftop mumty
 jjIntSlab(ix0,ix1,iz0,zp,bh+.02,.04,'ochre');
 jjBox(bx,bh+h1/2,zb+wt/2,bw,h1,wt,'bandBrick');
 for(const s of [-1,1]){
  jjIntWallWithOpening(zb+wt,zp-.13,bx+s*(bw/2-wt/2),bh,y2,wt,false,'bandBrick',[[(iz0+iz1)/2-.35,(iz0+iz1)/2+.45,bh+1.15,bh+2.25]]);
  jjWindow(bx+s*(bw/2),bh+1.7,(iz0+iz1)/2+.05,.76,1.06,s*Math.PI/2,{});
  jjBox(bx+s*(bw/2-.25),bh+h1/2,(zp+fz)/2,.5,h1,fz-zp,'bandBrick');
 }
 jjIntWallWithOpening(ix0,ix1,zp-.01,bh,y2,.24,true,'bandBrick',[[doorX-.56,doorX+.56,bh,bh+2.24]]);
 jjDoor(doorX,bh,zp,1.12,2.24,0,{leaf:'wood'});jjBox(doorX,bh+2.54,zp+.06,1.46,.12,.14,'marble');
 jjBox(bx,bh+.015,(zp+fz)/2,bw-1,.03,fz-zp,'marble');

 // Flight 1 (bh -> y2) along back wall, connecting directly to upper salon & balcony door
 const stW=1.16,stA0=ix0+1.18,stA1=ix1-1.18,stZ1=iz0+stW/2+.02,hole1=[stA0,stA1,iz0,iz0+stW+.06];
 jjShopWalkStair(stA0,stA1,stZ1,stW,bh+.02,y2,true,'wood');
 jjIntSlab(x0,x1,zb,fz,y2,.18,'ochre',hole1);
 jjShopStairRail(stA0,stA1,y2,iz0+stW+.09);jjBox(stA0,y2+.44,iz0+(stW+.09)/2,.05,.88,stW+.09,'wood');

 // Upper floor hollow walls + Flight 2 (y2 -> y3 roof pergola) + rooftop mumty on left
 jjIntWallWithOpening(x0,x1,zb+wt/2,y2,y3,wt,true,'bandBrick',[[bx+1.6,bx+2.4,y2+1.15,y2+2.25]]);
 jjWindow(bx+2.0,y2+1.7,zb,.78,1.06,Math.PI,{shutter:true});
 for(const s of [-1,1]){
  jjIntWallWithOpening(zb+wt,fz-wt,bx+s*(bw/2-wt/2),y2,y3,wt,false,'bandBrick',[[.15,.95,y2+1.15,y2+2.25]]);
  jjWindow(bx+s*(bw/2),y2+1.7,.55,.78,1.06,s*Math.PI/2,{});
 }
 jjIntWallWithOpening(x0,x1,fz-wt/2,y2,y3,wt,true,'bandBrick',[[bx-.56,bx+.56,y2,y2+2.28]]);
 jjShopBand(bx,(zb+fz)/2,bw,fz-zb,y2+.1,.2,.07,'marble');

 const b0=bx+.85,b1=ix0+1.26,stZ2=iz0+stW+.70,hole2=[b1,b0,stZ2-stW/2-.03,stZ2+stW/2+.03];
 jjShopWalkStair(b0,b1,stZ2,stW,y2,y3,true,'wood');
 jjShopStairRail(b1,b0,y2,stZ2+stW/2+.06);
 jjIntSlab(x0,x1,zb,fz,y3,.18,'bandBrick',hole2);
 const mt=.22,mx0=ix0,mx1=b0+.26,mz0=hole2[2]-mt,mz1=hole2[3]+mt,mh=2.36,mdx=(mx0+b1)/2;
 jjBox((mx0+mx1)/2,y3+mh/2,mz0+mt/2,mx1-mx0,mh,mt,'bandBrick');
 for(const xw of [mx0+mt/2,mx1-mt/2])jjBox(xw,y3+mh/2,(mz0+mz1)/2,mt,mh,mz1-mz0-2*mt,'bandBrick');
 jjIntWallWithOpening(mx0,mx1,mz1-mt/2,y3,y3+mh,mt,true,'bandBrick',[[mdx-.54,mdx+.54,y3,y3+2.16]]);
 jjDoor(mdx,y3,mz1-mt/2,1.08,2.16,0,{leaf:'wood'});
 jjBox((mx0+mx1)/2,y3+mh+.07,(mz0+mz1)/2,mx1-mx0+.18,.14,mz1-mz0+.18,'marble');

 // Furnish both ground workroom & upper live-in apartment (teak bed, jali screen, meal table & chulha hearth!)
 jjFurnishRoom(ix0,ix1,iz0+stW+.12,iz1,bh+.02,'shop_back',[doorX-.85,doorX+.85,iz1-1.35,iz1+.2],41);
 jjFurnishRoom(ix0,ix1,iz0+stW*2+.82,uiz1,y2,'shop_living',[bx-.85,bx+.85,uiz1-1.2,uiz1+.2],43);

 // the porch: three bays on spiral columns, a balcony with a balustrade on its roof
 const pz=d/2-.45;jjShopArcade(bx,bh,pz,3,2.25,2.0,y2,{r:.27,pattern:'spiral',depth:.55,mat:'bandBrick'});
 jjBox(bx,y2-.06,(fz+pz)/2,bw,.12,pz-fz+.4,'marble');jjBox(bx,bh+.015,(fz+pz)/2,bw-.4,.03,pz-fz,'marble');
 for(let i=0;i<=12;i++)jjCylinder(bx-bw/2+.25+i*(bw-.5)/12,y2+.4,pz,.07,.7,'marble');jjBox(bx,y2+.8,pz,bw-.2,.12,.22,'marble');for(const s of [-1,1])jjBox(bx+s*(bw/2-.1),y2+.4,(fz+pz)/2,.12,.8,pz-fz,'marble');
 // living floor: a real swinging door onto the balcony between two windows; parapet; timber pergola on right side of roof
 jjDoor(bx,y2,fz,1.12,2.28,0,{leaf:'wood'});for(const x of [bx-2.0,bx+2.0])jjShopWin(x,y2+1.55,fz,.9,1.2,{shutter:true});
 jjBox(bx,y3+.4,fz-.14,bw,.8,.28,'bandBrick');jjBox(bx,y3+.4,zb+.14,bw,.8,.28,'bandBrick');for(const s of [-1,1])jjBox(bx+s*(bw/2-.14),y3+.4,(zb+fz)/2,.28,.8,fz-zb-.56,'bandBrick');
 jjBox(bx,y3+.86,fz-.14,bw+.1,.12,.38,'marble');jjBox(bx,y3+.86,zb+.14,bw+.1,.12,.38,'marble');for(const s of [-1,1])jjBox(bx+s*(bw/2-.14),y3+.86,(zb+fz)/2,.38,.12,fz-zb-.56,'marble');
 for(const x of [bx+.4,bx+2.8])for(const z of [-1.2,1.6])jjBox(x,y3+1.1,z,.16,2.2,.16,'wood');for(const z of [-1.2,1.6])jjBox(bx+1.6,y3+2.24,z,2.8,.14,.14,'wood');for(let i=0;i<6;i++)jjBox(bx+.4+i*.48,y3+2.36,.2,.08,.1,3.4,'wood');
 // the bread oven in the left yard: brick base, drum, terracotta dome, mouth, flue and smoke; a bread rack
 const ox=-3.45,oz=1.6;jjBox(ox,bh+.35,oz,2.5,.7,2.6,'brickDeep');jjBox(ox,bh+.72,oz,2.6,.08,2.7,'marble');jjCylinder(ox,bh+.76+.45,oz,1.05,.9,'brick');jjDome(ox,bh+1.66,oz,1.05,{kind:'terracotta',shape:'hemi'});
 jjBox(ox,bh+1.15,oz+1.02,.62,.5,.14,'brickYellow');jjBox(ox,bh+1.12,oz+1.06,.44,.4,.1,'brickDark');jjBox(ox,bh+1.0,oz+1.08,.4,.06,.08,'glow');
 jjCylinder(ox-.45,bh+2.7,oz-.35,.16,1.1,'brick');jjBox(ox-.45,bh+3.3,oz-.35,.42,.12,.42,'brickYellow');jjRegFlue(ox-.45,bh+3.36,oz-.35,'bread_oven');
 const rk=jjShopShelves(ox,bh,-2.9,2.0,1.7,3,.45);for(const y of rk)for(let i=0;i<5;i++)jjShopBallC(ox-.8+i*.4,y+.08,-2.67,.16,.09,.1,0xc08a48);
 // produce: a stepped display of baskets in the right porch bay, loaves on the left counter (leaving middle-bay aisle x=1.45 wide open!)
 jjShopCounter(-.55,bh,fz-.8,2.5,.6,1.0,'brickDeep');for(let i=0;i<5;i++)jjShopBallC(-1.45+i*.45,bh+1.08,fz-.8,.18,.1,.11,[0xc89050,0xb07838][i%2]);
 for(let t=0;t<3;t++)jjBox(3.30,bh+.18+t*.3,fz+1.15-t*.38,1.9,.36,.38,'wood');
 const fruit=[0xe08a2a,0xb8302a,0x6a9a3a,0xe6c64a,0x4a2a5a,0xd06a28,0x8ab83a,0xc8302a,0xe0b040];for(let t=0;t<3;t++)for(let i=0;i<3;i++)jjShopBasket(2.70+i*.6,bh+.36+t*.3,fz+1.15-t*.38,.20,fruit[t*3+i]);
 for(let i=0;i<3;i++)jjShopSack(ox-.5+i*.55,0,d/2-.1+.55,.3,0xe8e0d0);jjShopBasket(ox-1.0,0,d/2+.5,.3,0xe08a2a);
 // sockets: an awning over the yard display (on the block's side wall), the sign on the porch, a banner and a sun emblem
 jjAwning(bx-bw/2,3.25,-1.55,-Math.PI/2,{w:3.6,d:2.4,drop:.7,h:3.25-.7,scheme:'red'});
 sock('sign',bx,y2-.25,pz+.3,0,{w:2.2,h:.46,trade:'FOOD'});
 jjBanner(bx+bw/2-.35,y3-.1,fz+.02,0,{w:.5,h:2.0});sock('emblem',bx-bw/2+.45,y3-.9,fz+.02,0,{w:.6});
 jjReg('Baker oven',ox,oz,1.4,3.9,{type:['market/shop','industry']});jjReg('Grocer porch',bx,(fz+pz)/2,3.5,y2);jjReg('Grocer living floor',bx,-.5,3.8,y3,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_food',name:'Grocer and baker',family:'shops',row:'Shops',w:9.6,d:9.2,h:9.4,r:6.6,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopFood});

// =============================================================== 5. ALCHEMIST: dark brick, narrow; door and a jar stall, rose porthole, slate ribbed dome, smoking flue
function buildJjShopAlchemy(jjG,jjO){reseed(9240+(jjO.v|0));
 const S=jjShopShell({w:6.4,d:8,h1:3.2,h2:3.0,sd:2.6,noPiers:true,stallW:3.2,stallX:1.15,doorX:-1.75,openArch:true,noRoofStair:true,
  vestibule:{x0:-3.05,x1:-.65,doorX:-1.75,doorW:1.08,doorH:2.35},m1:'brickDark',m2:'brickDeep'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh;
 // right pier of the stall bay (left side is now a hollow walkable vestibule leading straight through an open archway into the lab!)
 jjBox(S.ww/2-.15,bh+(y2-bh)/2,(S.zp+fz)/2,.3,y2-bh,fz-S.zp,'brickDark');
 jjDoor(-1.75,bh,fz,1.08,2.35,0,{leaf:'wood'});jjBox(-1.75,bh+2.9,fz+.08,1.5,.16,.2,'turquoise');
 for(const y of [bh+.05,y2-.25])jjBox(1.15,y,fz+.02,3.5,.14,.08,'turquoise');jjBox(1.15,y2-.25,fz-.12,3.4,.5,.3,'wood');
 // the jar stall: four shelves of coloured jars and a counter with a retort and a mortar
 const sh=jjShopShelves(1.15,bh,S.zp,3.0,2.5,4,.36),jc=[0x2fa0c8,0x7a3ab0,0x3aa060,0xc8302a,0xe0b030,0x1e3a6a,0xe07a2a];
 for(let k=0;k<sh.length;k++)for(let i=0;i<7;i++)jjShopJar(-.1+i*.42,sh[k],S.zp+.18,.36+((i+k)%3)*.07,jc[(i*3+k)%7]);
 jjShopCounter(1.15,bh,fz-.6,3.0,.6,1.0,'brickDeep');jjShopBallC(.3,bh+1.2,fz-.6,.17,.17,.17,0x3aa060,'glaze');jjShopRod([.42,bh+1.3,fz-.6],[.95,bh+1.55,fz-.6],.03,0x3aa060,'glaze');
 jjShopCylC(1.6,bh+1.1,fz-.6,.13,.18,0x8a8078);jjShopCylC(1.68,bh+1.25,fz-.6,.02,.3,0x6a6058,qEuler(0,0,.4));jjShopJar(2.25,bh+1.0,fz-.6,.5,0x7a3ab0);
 // the living floor: the rose porthole in a gold ring, a lancet window, a turquoise frieze
 const rx=-.7,ry=y2+1.5;jjPut('jj_porthole_rim',new THREE.CylinderGeometry(1,1,1,32),JMAT.brickDeep,rx,ry,fz,1.0,.2,1.0,undefined,JJ_SHOP_QX);
 jjShopPut('ring_gold','ring','gold',rx,ry,fz+.12,.9,.9,.7);jjShopPut('rose','disc','rose',rx,ry,fz+.11,.8,.04,.8,undefined,JJ_SHOP_QX);
 jjShopWin(1.2,y2+1.5,fz,.7,1.4,{shutter:true});jjBox(0,y3-.35,fz+.03,S.ww+.04,.22,.1,'turquoise');
 // the roof: plain parapet with turquoise coping, a slate ribbed dome on a drum with a lantern, the flue with smoke
 jjShopParapet(S,.7,'brickDark',{coping:'turquoise'});
 jjCylinder(.3,y3+.4,-.9,1.45,.8,'brickYellow',undefined,32);jjCylinder(.3,y3+.85,-.9,1.55,.12,'marble',undefined,32);jjDome(.3,y3+.9,-.9,1.4,{kind:'slate',shape:'ribbed'});
 jjCylinder(.3,y3+2.45,-.9,.32,.4,'marble');jjBox(.3,y3+2.7,-.9,.8,.1,.8,'gold');jjShopFinial(.3,y3+2.75,-.9,1.3);
 const flx=-2.2,flz=-2.7;jjBox(flx,y3+1.4,flz,.6,2.8,.6,'brick');jjBox(flx,y3+2.85,flz,.8,.14,.8,'brickYellow');for(const s of [-1,1])jjBox(flx+s*.22,y3+3.1,flz,.14,.36,.6,'brick');jjBox(flx,y3+3.32,flz,.8,.1,.8,'brickYellow');
 jjRegFlue(flx,y3+3.37,flz,'alembic_flue');
 // sockets: the stall awning, a bracketed sign by the door, a banner on the right
 jjAwning(1.15,y2+.05,fz+.05,0,{w:3.4,d:1.7,drop:.55,h:y2+.05-.55,scheme:'turq'});
 jjBeam([-S.ww/2+.2,2.95,fz],[-S.ww/2+.2,2.95,fz+1.2],.03,'iron');jjBeam([-S.ww/2+.2,2.4,fz],[-S.ww/2+.2,2.95,fz+.6],.025,'iron');
 sock('sign',-S.ww/2+.2,2.55,fz+.65,-Math.PI/2,{w:1.0,h:.62,trade:'ALCHEMY'});
 jjBanner(2.45,y3-.45,fz+.02,0,{w:.45,h:1.7});
 jjReg('Alchemist stall',1.15,(S.zp+fz)/2,1.8,y2);jjReg('Alchemist dome',.3,-.9,1.6,y3+3.1);jjReg('Alchemist living floor',0,0,3.4,y3,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_alchemy',name:'Alchemist',family:'shops',row:'Shops',w:6.4,d:8,h:11.6,r:5,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopAlchemy});

// =============================================================== 6. CLOTH AND CARPETS: yellow brick, arched ground floor, loggia, carpet drying frame on the roof
function buildJjShopTextiles(jjG,jjO){reseed(9250+(jjO.v|0));
 const lz0=8.6/2-.3-1.2;
 const S=jjShopShell({w:10,d:8.6,h1:3.6,h2:3.3,sd:3.6,noPiers:true,doorX:.78,upperFz:lz0,
  upperFrontDoors:[[-1.35,1.08,2.22],[1.35,1.08,2.22]],upperAvoid:[-2.1,2.1,lz0-1.45,lz0],m1:'brickYellow',m2:'brickYellow'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh,cz=(S.zb+fz)/2;
 // ground: four brick piers and three arches (proud arch depth & non-overlapping spans so zero Z-fighting!)
 const pw=.55,bay=(S.ww-4*pw)/3;for(let i=0;i<4;i++){const x=-S.ww/2+pw/2+i*(bay+pw);jjBox(x,bh+(y2-bh)/2,(S.zp+fz)/2,pw,y2-bh,fz-S.zp,'brickYellow');jjBox(x,bh+.15,fz+.05,pw+.12,.3,.25,'marble');}
 for(let i=0;i<3;i++){const xc=-S.ww/2+pw+bay/2+i*(bay+pw);jjArch(xc,bh,fz-.26,bay+pw*.36,3.05,0,{depth:.66});jjShopSpandrel(xc,bh,fz-.32,bay+pw*.36,3.05,y2,.48,'brickYellow');}
 for(const y of [y2-.12,y3-.2])jjShopBand(0,cz,S.ww,fz-S.zb,y,.24,.04,'brick');
 // upper floor: a loggia recessed 1.2 m behind three arches on columns, a balustrade with carpets thrown over it, and real doors!
 const lz=fz-1.2;
 jjShopArcade(0,y2+.2,fz-.3,3,(S.ww-1.2)/3,1.55,y3,{r:.24,pattern:'chevron',depth:.5,mat:'brickYellow',ent:'brick'});
 for(const s of [-1,1])jjBox(s*(S.ww/2-.3),(y2+y3)/2,fz-.6,.6,y3-y2,1.2,'brickYellow');
 jjBox(0,y2+1.1,fz-.25,S.ww-1.2,.1,.16,'marble');for(let i=0;i<=16;i++)jjBox(-(S.ww-1.4)/2+i*(S.ww-1.4)/16,y2+.65,fz-.25,.06,.9,.06,'marble');
 for(const [x,k] of [[-2.6,0],[0,1],[2.6,2]]){jjShopPut('carpet'+k,'box','carpet'+k,x,y2+.55,fz-.1,1.5,1.25,.03);jjShopPut('carpet'+k,'box','carpet'+k,x,y2+1.17,fz-.25,1.5,.03,.32);}
 for(const x of [-1.35,1.35])jjDoor(x,y2,lz,1.08,2.22,0,{leaf:'wood'});
 // ground stall: carpets hanging in the side arches, counter and bolts of cloth, two flanking shelves leaving center-right aisle x=0.78 clear!
 const hx=bay+pw;for(const s of [-1,1]){jjBox(s*hx,bh+2.62,fz-.7,bay+.2,.05,.05,'wood');for(const k of [-1,1])jjShopPut('carpet'+(s>0?3:(k>0?1:2)),'box','carpet'+(s>0?3:(k>0?1:2)),s*hx+k*.48,bh+1.6,fz-.7,.9,2.0,.03);}
 jjShopCounter(-1.02,bh,fz-1.35,1.65,.6,.9,'wood');const bc=[0xa8322a,0x2f6a8a,0xd9a33a,0x3aa060,0x7a3ab0,0xe8e0d0,0xe07a2a];
 for(let r=0;r<3;r++)for(let i=0;i<4-r;i++)jjShopCylC(-1.55+i*.35+r*.17,bh+.98+r*.17,fz-1.35,.09,.62,bc[(i+r*2)%7],JJ_SHOP_QZ);
 const shL=jjShopShelves(-2.15,bh,S.zp,2.4,2.6,5,.42);for(const y of shL)for(let i=0;i<4;i++)jjShopCylC(-3.0+i*.56,y+.1,S.zp+.24,.1,.4,bc[(i+Math.round(y*3))%7],JJ_SHOP_QX);
 const shR=jjShopShelves(2.75,bh,S.zp,1.8,2.6,5,.42);for(const y of shR)for(let i=0;i<3;i++)jjShopCylC(2.15+i*.56,y+.1,S.zp+.24,.1,.4,bc[(i+Math.round(y*3)+2)%7],JJ_SHOP_QX);
 for(let i=0;i<3;i++)jjShopRod([-4.15+i*.34,0,fz+.75],[-4.45+i*.3,1.45,fz+.3],.13,bc[i+2]);
 // the roof: plain parapet, a timber drying frame with carpets hung over the front terrace (clear of the rooftop stair mumty!)
 jjShopParapet(S,.85,'brickYellow',{coping:'marble'});
 const dfz=1.05;for(const x of [-3.6,3.6])jjBox(x,y3+1.4,dfz,.16,2.8,.16,'wood');jjBox(0,y3+2.75,dfz,7.6,.12,.12,'wood');
 for(const [x,k] of [[-2.4,1],[0,3],[2.4,0]]){jjShopPut('carpet'+k,'box','carpet'+k,x,y3+1.75,dfz+.08,1.6,2.0,.03);jjShopPut('carpet'+k,'box','carpet'+k,x,y3+2.1,dfz-.1,1.6,1.3,.03);}
 jjShopPut('carpet2','box','carpet2',-S.ww/2-.03,y3+.3,.6,.03,1.4,1.6);
 // sockets: one long awning over the arches, the sign on the parapet, banners on the loggia's end walls
 jjAwning(0,y2+.18,fz+.08,0,{w:S.ww-.6,d:2.2,drop:.75,h:y2+.18-.75,scheme:'red'});
 sock('sign',0,y3+.55,fz+.02,0,{w:2.7,h:.78,trade:'TEXTILES'});
 for(const x of [-(S.ww/2-.3),S.ww/2-.3])jjBanner(x,y3-.3,fz+.02,0,{w:.48,h:2.0});
 jjReg('Cloth merchant stall',0,(S.zp+fz)/2,4.2,y2);jjReg('Cloth merchant loggia',0,fz-.6,4.2,y3,{type:['single-family dwelling']});jjReg('Carpet drying frame',0,dfz,3.9,y3+2.9);}
JJ.def({key:'jj_shop_textiles',name:'Cloth and carpet merchant',family:'shops',row:'Shops',w:10,d:8.6,h:10.2,r:6.6,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopTextiles});

// =============================================================== 7. JEWELLER: small, a marble front, gold onion dome, lit (rich)
function buildJjShopJeweler(jjG,jjO){reseed(9260+(jjO.v|0));
 const S=jjShopShell({w:6,d:7.6,h1:3.3,h2:3.0,sd:2.0,noPiers:true,stallW:2.4,stallX:1.2,doorX:-1.45,openArch:true,noRoofStair:true,
  vestibule:{x0:-2.85,x1:-.05,doorX:-1.45,doorW:1.08,doorH:2.35,doorY:.45},
  upperFrontDoors:[[-.15,1.08,2.24]],upperAvoid:[-.95,.65,1.9,3.5],m1:'brick',m2:'brick'}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh,mf=fz+.08;
 jjBox(0,bh+.075,fz+.24,S.w-.1,.15,.42,'marble');                                       // marble step along the front
 jjBox(S.ww/2-.08,bh+(y2-bh)/2,(S.zp+fz)/2,.16,y2-bh,fz-S.zp,'brick');
 // the marble front: pilasters with gold capitals, a frieze, a cornice; red brick panels between
 for(const x of [-2.75,-.15,2.75]){if(x===-.15)jjBox(x,bh+y2/2-.15,mf,.42,y2-bh,.16,'marble');else jjBox(x,(bh+y3)/2,mf,.42,y3-bh,.16,'marble');for(const y of [y2-.25,y3-.25])jjBox(x,y,mf+.04,.56,.18,.2,'gold');jjBox(x,bh+.2,mf+.04,.56,.4,.22,'marble');}
 jjBox(0,y2-.1,mf+.02,S.ww+.1,.26,.2,'marble');jjBox(0,y2-.26,mf+.1,S.ww+.12,.08,.2,'gold');jjCornice(0,y3-.05,fz-.4,S.ww,1.0,0);
 // ground: street door opening into the hollow marble vestibule + open archway into the back studio, lit display niche on right
 jjIntWallWithOpening(-2.55,-.35,fz+.04,bh,y2,.08,true,'marble',[[-1.45-.56,-1.45+.56,bh+.15,bh+2.5]]);
 jjDoor(-1.45,bh+.15,mf+.05,1.08,2.35,0,{leaf:'wood'});jjBox(-1.45,bh+2.95,mf+.14,1.7,.14,.3,'marble');jjBox(-1.45,bh+3.06,mf+.14,1.5,.08,.26,'gold');for(const x of [-2.42,-.48])jjShopLantern(x,bh+2.3,mf+.35);
 jjShopBlock(1.2,bh,S.zp+.06,2.4,2.9,.06,0x5a1a2a);jjBox(1.2,bh+2.85,S.zp+.3,2.2,.06,.3,'glow');
 const sh=jjShopShelves(1.2,bh+.6,S.zp+.1,2.2,1.9,3,.3);for(const y of sh)for(let i=0;i<4;i++){jjShopBlock(.55+i*.43,y,S.zp+.27,.34,.04,.22,0x5a1a2a);jjShopBallC(.55+i*.43,y+.08,S.zp+.27,.06,.05,.06,undefined,'gold');}
 jjShopCounter(1.2,bh,fz-.45,2.3,.55,1.0,'marble');jjBox(1.2,bh+1.0,fz-.45,2.1,.02,.42,'glow');
 for(let i=0;i<5;i++){jjShopPut('ring_gold','ring','gold',.4+i*.4,bh+1.04,fz-.5,.07,.07,.07,undefined,JJ_SHOP_QX);jjShopBallC(.4+i*.4,bh+1.05,fz-.34,.04,.04,.04,[0xc8302a,0x2fa0c8,0x3aa060,0xe8e0d0,0x7a3ab0][i],'glaze');}
 // upper floor: walkable marble balcony with balustrade, real balcony jjDoor, and gold-framed portholes
 jjBox(-.15,y2+.06,fz+.42,3.0,.12,.76,'marble');for(const s of [-1,1]){jjBox(-.15+s*1.4,y2-.18,fz+.3,.2,.38,.45,'marble');jjBox(-.15+s*1.4,y2-.4,fz+.18,.2,.2,.2,'gold');}
 for(let i=0;i<=9;i++)jjCylinder(-1.55+i*.31,y2+.52,fz+.74,.05,.8,'marble');jjBox(-.15,y2+.96,fz+.74,3.0,.1,.14,'gold');for(const s of [-1,1])jjBox(-.15+s*1.45,y2+.52,fz+.42,.12,.9,.62,'marble');
 jjDoor(-.15,y2+.12,mf+.02,1.08,2.22,0,{leaf:'wood'});jjBox(-.15,y2+2.64,mf+.14,1.6,.16,.28,'gold');
 for(const x of [-1.95,1.85])jjPorthole(x,y2+1.65,mf+.08,0,.48);
 // roof: a gold onion dome on a marble drum, gold pinnacles on the corners
 jjShopParapet(S,.8,'brick',{coping:'marble'});
 jjCylinder(0,y3+.55,-.9,1.25,1.1,'marble',undefined,32);jjCylinder(0,y3+1.15,-.9,1.35,.12,'gold',undefined,32);jjDome(0,y3+1.2,-.9,1.2,{kind:'gold',shape:'onion'});
 for(const sx of [-1,1])for(const z of [fz-.4,S.zb+.3]){jjBox(sx*(S.ww/2-.25),y3+1.0,z,.4,2.0,.4,'marble');jjShopFinial(sx*(S.ww/2-.25),y3+2.0,z,1.1);}
 // sockets: a small awning over the display, the sign on the frieze, narrow banners on the outer pilasters
 jjAwning(1.2,y2-.12,mf+.1,0,{w:2.5,d:1.4,drop:.45,h:y2-.12-.45,scheme:'gold'});
 sock('sign',1.2,y2-.08,mf+.14,0,{w:1.8,h:.44,trade:'JEWELER'});
 for(const x of [-2.75,2.75])jjBanner(x,y3-.55,mf+.08,0,{w:.4,h:1.5});
 jjReg('Jeweller display',1.2,fz-.6,1.4,y2);jjReg('Jeweller dome',0,-.9,1.4,y3+3.6);jjReg('Jeweller living floor',0,0,3.2,y3,{type:['single-family dwelling']});}
JJ.def({key:'jj_shop_jeweler',name:'Jeweller',family:'shops',row:'Shops',w:6,d:7.6,h:10.2,r:4.3,tags:JJ_SHOP_TAGS('rich'),build:buildJjShopJeweler});

// =============================================================== 8. SPICE AND POTTERY: ochre over deep brick, a timber gallery on brackets, twin terracotta domes
function buildJjShopSpice(jjG,jjO){reseed(9270+(jjO.v|0));
 const S=jjShopShell({w:8,d:8.2,h1:3.4,h2:3.0,sd:3.4,pw:.7,doorX:2.15,noRoofStair:true,
  upperFrontDoors:[[-2.1,1.06,2.18],[0,1.06,2.18],[2.1,1.06,2.18]],upperAvoid:[-2.8,2.8,2.3,3.8],m1:'brickDeep',m2:'ochre',course:false}),fz=S.fz,y2=S.y2,y3=S.y3,bh=S.bh;
 for(const s of [-1,1])jjBox(s*(S.ww/2-.35),y2-.3,fz+.05,.9,.6,.3,'brickYellow');
 // the gallery: a timber floor on carved brackets, posts, a rail with turned balusters, walkable doors behind
 const gd=1.05;jjBox(0,y2-.08,fz+gd/2,S.ww+.1,.16,gd,'wood');jjBox(0,y2-.22,fz+gd-.05,S.ww+.1,.14,.12,'brickYellow');
 for(let i=0;i<5;i++){const x=-S.ww/2+.4+i*(S.ww-.8)/4;jjBeam([x,y2-.9,fz],[x,y2-.15,fz+gd-.1],.06,'wood');jjBox(x,y2-.7,fz+.08,.14,.6,.16,'wood');}
 for(let i=0;i<5;i++){const x=-S.ww/2+.2+i*(S.ww-.4)/4;jjBox(x,y2+1.2,fz+gd-.1,.12,2.4,.12,'wood');}
 jjBox(0,y2+.95,fz+gd-.1,S.ww,.08,.1,'wood');for(let i=0;i<=24;i++)jjCylinder(-S.ww/2+.2+i*(S.ww-.4)/24,y2+.45,fz+gd-.1,.035,.86,'wood');
 for(const x of [-2.1,0,2.1])jjDoor(x,y2,fz,1.06,2.18,0,{leaf:'wood'});
 jjShopBand(0,(S.zb+fz)/2,S.ww,fz-S.zb,y3-.25,.18,.06,'brickDeep');
 // roof: low parapet, twin terracotta domes on drums
 jjShopParapet(S,.6,'ochre',{coping:'brickDeep'});
 for(const x of [-1.8,1.8]){jjCylinder(x,y3+.35,-1.4,1.25,.7,'brickDeep');jjBox(x,y3+.74,-1.4,2.7,.08,2.7,'marble');jjDome(x,y3+.7,-1.4,1.2,{kind:'terracotta',shape:'hemi'});}
 // the stall: three-step stand of heaped spice cones & jar shelves on left/center so right aisle (x=2.15) walks straight to back door!
 const spice=[0xe0a020,0xb8341c,0xd86a1a,0x8a5a2a,0x7a8a3a,0x7a4020,0x3a2a24,0xe8c84a,0x9a2a2a];
 for(let t=0;t<3;t++){const z=fz-.9-t*.45,y=bh+.25+t*.3;jjBox(-.65,y-.1,z,3.7,.2,.45,'wood');for(let i=0;i<5;i++){const x=-2.15+i*.75,c=spice[(i+t*2)%9];jjShopCylC(x,y+.03,z,.2,.06,0xa86a38);jjShopCone(x,y+.06,z,.18,.36,c);}}
 for(let t=0;t<3;t++)jjBox(-.65,bh+.12+t*.15,fz-.9-t*.45,3.8,.24+t*.3,.4,'brickDeep');
 const sh=jjShopShelves(-.75,bh,S.zp,4.2,2.6,4,.38);for(const y of sh)for(let i=0;i<6;i++)jjShopJar(-2.45+i*.68,y,S.zp+.2,.42,[0xc4602f,0xa84a26,0xd8a060,0x3aa6a0][(i+Math.round(y*2))%4],'goods');
 for(let i=0;i<4;i++)jjShopOpenSack(-2.0+i*.95,0,fz+.85,.3,.55,spice[(i*2+1)%9]);
 for(const [x,s] of [[-3.45,1.2],[3.45,1.25],[2.95,.85],[-2.8,.9]])jjShopJar(x,0,fz+.75,s,0xc4602f,'goods');
 for(let i=0;i<4;i++)jjShopCylC(3.35,.08+i*.1,fz+1.6,.3-i*.03,.1,0xb85a2c);
 // sockets: a street awning hung from the gallery edge, an awning over the gallery, a bracketed sign, banners on the piers
 jjAwning(0,y2-.32,fz+gd,0,{w:S.ww-1.2,d:1.6,drop:.55,h:y2-.32-.55,scheme:'gold'});
 jjAwning(0,y3-.2,fz+.05,0,{w:S.ww-.2,d:gd+.1,drop:.55,h:y3-.2-.55-y2,scheme:'turq'});
 jjBeam([S.ww/2-.2,y2-1.1,fz],[S.ww/2-.2,y2-1.1,fz+1.0],.03,'iron');
 sock('sign',S.ww/2-.2,y2-1.55,fz+.6,Math.PI/2,{w:1.0,h:.62,trade:'SPICE'});
 jjBanner(-(S.ww/2-.35),y2-1.05,fz+.06,0,{w:.5,h:1.5});
 jjReg('Spice stall',0,(S.zp+fz)/2,3.4,y2);jjReg('Spice gallery',0,fz+.5,3.8,y3,{type:['single-family dwelling']});jjReg('Spice domes',0,-1.4,3.2,y3+2);}
JJ.def({key:'jj_shop_spice',name:'Spice and pottery',family:'shops',row:'Shops',w:8,d:8.2,h:8.6,r:5.6,tags:JJ_SHOP_TAGS('middle'),build:buildJjShopSpice});
