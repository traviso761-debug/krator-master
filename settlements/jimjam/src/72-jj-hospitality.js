// Jimjam hospitality: the inn, the tavern and the caravanserai. Local frame: origin at the plot
// centre on the ground, +z is the front, y up. Seeds 9300-9349.
// The jjHosp* drawing helpers below are also used by 73-jj-civic.js, which loads after this file.
// Arched openings are real holes: a wall panel with a round-headed opening, extruded, cached per size
// and instanced (one draw call per size and material), so courts and galleries can be seen into.
const JJHOSP_GEO={};
function jjHospKey(jjA){return jjA.map(jjV=>typeof jjV==='number'?jjV.toFixed(2):jjV).join('_');}
// wall panel w x h (base at y=0, centred on x and z) with one round-headed opening of width ow springing at sp
function jjHospPanelGeo(jjW,jjH,jjOW,jjSp,jjD){const jjK='p'+jjHospKey([jjW,jjH,jjOW,jjSp,jjD]);if(JJHOSP_GEO[jjK])return JJHOSP_GEO[jjK];
 const jjR=jjOW/2,jjS=new THREE.Shape();jjS.moveTo(-jjW/2,0);jjS.lineTo(-jjR,0);jjS.lineTo(-jjR,jjSp);
 for(let jjI=1;jjI<12;jjI++){const jjA=Math.PI-jjI*Math.PI/12;jjS.lineTo(Math.cos(jjA)*jjR,jjSp+Math.sin(jjA)*jjR);}
 jjS.lineTo(jjR,jjSp);jjS.lineTo(jjR,0);jjS.lineTo(jjW/2,0);jjS.lineTo(jjW/2,jjH);jjS.lineTo(-jjW/2,jjH);
 const jjG=new THREE.ExtrudeGeometry(jjS,{depth:jjD,bevelEnabled:false,curveSegments:1});jjG.translate(0,0,-jjD/2);return JJHOSP_GEO[jjK]=jjG;}
// semicircular ring (archivolt), centre at the springing line (inner radius proud by 2.4 cm so soffit never Z-fights!)
function jjHospRingGeo(jjR,jjT,jjD){const jjK='r'+jjHospKey([jjR,jjT,jjD]);if(JJHOSP_GEO[jjK])return JJHOSP_GEO[jjK];
 const jjRi=Math.max(.08,jjR-.024),jjS=new THREE.Shape(),jjO=jjR+jjT;jjS.moveTo(jjO,0);for(let jjI=1;jjI<=12;jjI++){const jjA=jjI*Math.PI/12;jjS.lineTo(Math.cos(jjA)*jjO,Math.sin(jjA)*jjO);}
 jjS.lineTo(-jjRi,0);for(let jjI=11;jjI>=1;jjI--){const jjA=jjI*Math.PI/12;jjS.lineTo(Math.cos(jjA)*jjRi,Math.sin(jjA)*jjRi);}jjS.lineTo(jjRi,0);
 const jjG=new THREE.ExtrudeGeometry(jjS,{depth:jjD,bevelEnabled:false,curveSegments:1});jjG.translate(0,0,-jjD/2);return JJHOSP_GEO[jjK]=jjG;}
// half disc (lunette, gable infill), centre at its base line
function jjHospLunetteGeo(jjR,jjD){const jjK='l'+jjHospKey([jjR,jjD]);if(JJHOSP_GEO[jjK])return JJHOSP_GEO[jjK];
 const jjS=new THREE.Shape();jjS.moveTo(jjR,0);for(let jjI=1;jjI<16;jjI++){const jjA=jjI*Math.PI/16;jjS.lineTo(Math.cos(jjA)*jjR,Math.sin(jjA)*jjR);}jjS.lineTo(-jjR,0);
 const jjG=new THREE.ExtrudeGeometry(jjS,{depth:jjD,bevelEnabled:false,curveSegments:1});jjG.translate(0,0,-jjD/2);return JJHOSP_GEO[jjK]=jjG;}
// barrel vault shell along z, springing at y=0, UVs in metres (u round the arc, v along the length)
function jjHospVaultGeo(jjR,jjLen){const jjK='v'+jjHospKey([jjR,jjLen]);if(JJHOSP_GEO[jjK])return JJHOSP_GEO[jjK];
 const jjG=new THREE.CylinderGeometry(jjR,jjR,jjLen,24,1,true,Math.PI/2,Math.PI);jjG.rotateX(Math.PI/2);const jjUv=jjG.attributes.uv;
 for(let jjI=0;jjI<jjUv.count;jjI++)jjUv.setXY(jjI,jjUv.getX(jjI)*Math.PI*jjR,jjUv.getY(jjI)*jjLen);return JJHOSP_GEO[jjK]=jjG;}
function jjHospPut(jjName,jjGeo,jjMat,jjX,jjY,jjZ){jjPut('jjhosp_'+jjName+'_'+jjMat,jjGeo,JMAT[jjMat],jjX,jjY,jjZ,1,1,1);}
// One arched bay: wall panel (base y, centred on z, faces +z before ry) with marble archivolt and imposts.
// o: depth, mat, trim (archivolt material or false), back (material of a void plane behind the opening),
// backOff, rail (balustrade height), lit (glass instead of the back plane)
function jjHospBay(jjX,jjY,jjZ,jjW,jjH,jjOW,jjSpring,jjRy,jjO){jjO=jjO||{};const jjD=jjO.depth||.6,jjMat=jjO.mat||'brick',jjR=jjOW/2,jjSp=Math.max(.3,Math.min(jjSpring,jjH-.14-jjR));
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjHospPut('p'+jjHospKey([jjW,jjH,jjOW,jjSp,jjD]),jjHospPanelGeo(jjW,jjH,jjOW,jjSp,jjD),jjMat,jjX,jjY,jjZ);
  if(jjO.trim!==false){const jjT=Math.min(.3,jjR*.2),jjTm=jjO.trim||'marble';jjHospPut('r'+jjHospKey([jjR,jjT,jjD+.12]),jjHospRingGeo(jjR,jjT,jjD+.12),jjTm,jjX,jjY+jjSp,jjZ);
   for(const jjS of [-1,1])jjBox(jjX+jjS*(jjR+jjT*.3),jjY+jjSp-.1,jjZ,jjT+.22,.2,jjD+.18,'marble');
   jjBox(jjX,jjY+jjSp+jjR+jjT*.55,jjZ+jjD/2+.07,jjT*1.3,jjT*1.5,.16,jjTm);}
  if(jjO.back)jjBox(jjX,jjY+(jjSp+jjR)/2,jjZ-jjD/2-(jjO.backOff||.05),jjOW+.3,jjSp+jjR+.1,.06,jjO.back);
  if(jjO.rail){const jjRh=jjO.rail;jjBox(jjX,jjY+jjRh-.07,jjZ,jjOW+.04,.14,jjD*.88,'marble');jjBox(jjX,jjY+.06,jjZ,jjOW+.04,.12,jjD*.88,'marble');
   const jjN=Math.max(3,Math.round(jjOW/.32));for(let jjI=0;jjI<jjN;jjI++)jjBox(jjX-jjOW/2+(jjI+.5)*jjOW/jjN,jjY+jjRh/2,jjZ,.11,jjRh-.2,.11,'cream');}
 });}
// n equal bays along local x, centred at (cx,cz), turned by ry. o.skip: bay indices to leave out; o.railSkip: bay indices with open landings; o.each(i,x): extra drawing
function jjHospRow(jjCx,jjY,jjCz,jjLen,jjN,jjH,jjOW,jjSpring,jjRy,jjO){jjO=jjO||{};const jjBw=jjLen/jjN;
 jjWithYaw(jjCx,jjY,jjCz,jjRy,()=>{for(let jjI=0;jjI<jjN;jjI++){const jjX=jjCx-jjLen/2+(jjI+.5)*jjBw;if(jjO.skip&&jjO.skip.indexOf(jjI)>=0)continue;
  const jjBayO=(jjO.railSkip&&jjO.railSkip.indexOf(jjI)>=0)?Object.assign({},jjO,{rail:0}):jjO;
  jjHospBay(jjX,jjY,jjCz,jjBw,jjH,jjOW,jjSpring,0,jjBayO);if(jjO.each)jjO.each(jjI,jjX);}});}
// a tall arched window on a solid/hollow wall face (sill at y, face at z, faces +z before ry), proud of the face
function jjHospArchWin(jjX,jjY,jjZ,jjW,jjH,jjRy,jjO){jjO=jjO||{};const jjR=jjW/2,jjRect=Math.max(.2,jjH-jjR),jjFill=jjO.fill||(jjO.lit?'glass':'dark'),jjT=Math.min(.24,jjW*.14),jjTm=jjO.trim||'marble';
 if(jjFill==='glass')jjRegOpening(jjX,jjY,jjY+jjH,jjZ,jjW,jjRy,{});
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjBox(jjX,jjY+jjRect/2,jjZ+.03,jjW,jjRect,.04,jjFill);jjHospPut('l'+jjHospKey([jjR,.04]),jjHospLunetteGeo(jjR,.04),jjFill,jjX,jjY+jjRect,jjZ+.03);
  jjHospPut('r'+jjHospKey([jjR,jjT,.20]),jjHospRingGeo(jjR,jjT,.20),jjTm,jjX,jjY+jjRect,jjZ+.11);
  for(const jjS of [-1,1])jjBox(jjX+jjS*(jjR+jjT/2),jjY+jjRect/2,jjZ+.11,jjT,jjRect,.20,jjTm);
  jjBox(jjX,jjY-.08,jjZ+.16,jjW+jjT*2+.22,.16,.36,'marble');
  if(jjO.mullion)jjBox(jjX,jjY+jjRect/2+.1,jjZ+.09,.08,jjRect+jjR*.6,.08,'marble');
  if(jjO.shutter)for(const jjS of [-1,1])jjBox(jjX+jjS*(jjR+jjT+jjW*.22),jjY+jjRect*.5,jjZ+.14,jjW*.42,jjRect*.95,.08,'terracotta');
 });}
// wall lamp: iron bracket and a glowing lantern, on a face at z (faces +z before ry)
function jjHospLamp(jjX,jjY,jjZ,jjRy){jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{jjBeam([jjX,jjY+.35,jjZ],[jjX,jjY+.35,jjZ+.55],.035,'iron');jjBox(jjX,jjY,jjZ+.55,.26,.42,.26,'glow');jjBox(jjX,jjY+.25,jjZ+.55,.34,.08,.34,'gold');jjBox(jjX,jjY-.25,jjZ+.55,.2,.08,.2,'gold');});}
// a projecting balcony on corbels with a marble balustrade, floor at y, wall face at z
function jjHospBalcony(jjX,jjY,jjZ,jjW,jjDep,jjRy){jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
 jjBox(jjX,jjY-.1,jjZ+jjDep/2,jjW,.2,jjDep,'marble');jjBox(jjX,jjY-.32,jjZ+jjDep/2-.05,jjW-.2,.24,jjDep-.1,'brickYellow');
 for(let jjI=0;jjI<4;jjI++)jjBox(jjX-jjW/2+.35+jjI*(jjW-.7)/3,jjY-.75,jjZ+jjDep*.3,.24,.7,jjDep*.55,'brickYellow');
 jjBox(jjX,jjY+.95,jjZ+jjDep-.08,jjW,.12,.16,'marble');for(const jjS of [-1,1])jjBox(jjX+jjS*(jjW/2-.08),jjY+.95,jjZ+jjDep/2,.16,.12,jjDep,'marble');
 const jjN=Math.round(jjW/.3);for(let jjI=0;jjI<=jjN;jjI++)jjBox(jjX-jjW/2+.08+jjI*(jjW-.16)/jjN,jjY+.45,jjZ+jjDep-.08,.1,.9,.1,'cream');
 for(const jjS of [-1,1])for(let jjI=1;jjI<4;jjI++)jjBox(jjX+jjS*(jjW/2-.08),jjY+.45,jjZ+jjI*jjDep/4,.1,.9,.1,'cream');});}
// Place a registered furniture piece at a LOCAL point of the building being built.
function jjHospFurn(jjKey,jjX,jjY,jjZ,jjRy,jjO){const jjC=JJ.cur;if(!jjC)return null;const jjP=new THREE.Vector3(jjX,jjY,jjZ).applyMatrix4(jjC.G.matrixWorld);
 return JJFURN.place(JJ.scene,jjKey,jjP.x,jjP.z,(jjRy||0)+jjC.ry,Object.assign({},jjO||{},{y:jjP.y}));}
// four strips round the outside of a w x d rectangle (string courses, cornices, base courses)
function jjHospRing4(jjCx,jjCz,jjW,jjD,jjY,jjH,jjT,jjMat){jjBox(jjCx,jjY,jjCz+jjD/2+jjT/2-.02,jjW+jjT*2,jjH,jjT,jjMat);jjBox(jjCx,jjY,jjCz-jjD/2-jjT/2+.02,jjW+jjT*2,jjH,jjT,jjMat);
 for(const jjS of [-1,1])jjBox(jjCx+jjS*(jjW/2+jjT/2-.02),jjY,jjCz,jjT,jjH,jjD,jjMat);}
// crenellated parapet standing on the edge of a w x d rectangle (base y)
function jjHospParapet(jjCx,jjY,jjCz,jjW,jjD,jjT,jjH){jjCrenel(jjCx,jjY,jjCz+jjD/2-jjT/2,jjW,jjT,jjH);jjCrenel(jjCx,jjY,jjCz-jjD/2+jjT/2,jjW,jjT,jjH);
 for(const jjS of [-1,1]){const jjX=jjCx+jjS*(jjW/2-jjT/2);jjWithYaw(jjX,jjY,jjCz,Math.PI/2,()=>jjCrenel(jjX,jjY,jjCz,jjD-jjT*2,jjT,jjH));}}
// a ring of merlons on a round tower top (base y)
function jjHospRoundCrenel(jjX,jjY,jjZ,jjR,jjN){jjCylinder(jjX,jjY+.3,jjZ,jjR,.6,'brick',undefined,32);jjCylinder(jjX,jjY+.66,jjZ,jjR+.12,.14,'marble',undefined,32);
 for(let jjI=0;jjI<jjN;jjI++){const jjA=jjI*TAU/jjN;jjBox(jjX+Math.cos(jjA)*(jjR-.22),jjY+1.05,jjZ+Math.sin(jjA)*(jjR-.22),.44,.7,TAU*jjR/jjN*.55,'brickYellow',undefined,-jjA);}}
// barrel vault roof along z on walls whose tops are at y; outer shell, transverse marble ribs, ridge
function jjHospVault(jjX,jjY,jjZ,jjR,jjLen,jjRibs,jjMat){jjHospPut('v'+jjHospKey([jjR,jjLen]),jjHospVaultGeo(jjR,jjLen),jjMat||'tile',jjX,jjY,jjZ);
 for(let jjI=0;jjI<jjRibs;jjI++){const jjZ0=jjZ-jjLen/2+(jjI+.5)*jjLen/jjRibs;jjHospPut('r'+jjHospKey([jjR+.01,.22,.34]),jjHospRingGeo(jjR+.01,.22,.34),'marble',jjX,jjY,jjZ0);}
 for(const jjS of [-1,1])jjBox(jjX,jjY,jjZ+jjS*(jjLen/2-.15),jjR*2+.3,.3,.4,'marble');}
// Walkable marble/wood balustrade strip from [a0..a1] at fixed coordinate
function jjHospRailRun(jjA0,jjA1,jjFixed,jjY,jjAlongX,jjMat){const L=Math.abs(jjA1-jjA0),c=(jjA0+jjA1)/2;if(L<.15)return;const rh=.94,m=jjMat||'marble';
 if(jjAlongX){jjBox(c,jjY+rh-.06,jjFixed,L,.12,.18,m);jjBox(c,jjY+.06,jjFixed,L,.12,.18,m);}
 else{jjBox(jjFixed,jjY+rh-.06,c,.18,.12,L,m);jjBox(jjFixed,jjY+.06,c,.18,.12,L,m);}
 const n=Math.max(2,Math.round(L/.34));
 for(let i=0;i<=n;i++){const p=Math.min(jjA0,jjA1)+L*(i+.01)/(n+.02);if(jjAlongX)jjBox(p,jjY+rh/2,jjFixed,.09,rh-.2,.09,'cream');else jjBox(jjFixed,jjY+rh/2,p,.09,rh-.2,.09,'cream');}}

// ---------------------------------------------------------------------------------------------
// INN: three storeys round a court. Galleries on arches on every floor face the court; all room ranges
// across 0, 3.6, 7.2 m are hollow furnished guest rooms with courtyard-to-gallery staircases (0 -> 3.6 -> 7.2 m).
const JJHOSP_INN={H:3.6,TOP:10.8};
function buildJjHospInn(jjG,jjO){reseed(9300+(jjO.v|0));
 const jjH=JJHOSP_INN.H,jjTop=JJHOSP_INN.TOP,jjCz=3.5,jjPi=Math.PI,wt=.34,pt=.26;
 // court and gallery paving, with a raised round fountain plaza in the middle
 jjBox(0,.05,jjCz,20.4,.1,15.4,'marble');jjRoundPlaza(0,0,jjCz,2.6,{raised:false,inlay:true});jjBox(0,.05,14.2,3.6,.1,6,'marble');

 // Hollow outer perimeter walls of the 3-storey inn (preserving carriage gate [x in -1.8..1.8, y<3.45] at z=16 and back door at z=-9)
 for(const jjS of [-1,1])jjBox(jjS*(1.8+(15-1.8)/2),jjTop/2,16-wt/2,15-1.8,jjTop,wt,'brick');
 jjBox(0,(3.45+jjTop)/2,16-wt/2,3.6,jjTop-3.45,wt,'brick');
 jjBox(0,3.41,13.6,3.6,.16,4.8,'brickYellow');
 for(const jjS of [-1,1])jjBox(jjS*1.8-jjS*pt/2,3.45/2,13.6,pt,3.45,4.8,'brick');
 jjIntWallWithOpening(-15,15,-9+wt/2,0,jjTop,wt,true,'brick',[[-.82,.82,0,2.62]]);
 for(const jjS of [-1,1])jjBox(jjS*(15-wt/2),jjTop/2,jjCz,wt,jjTop,25-2*wt,'brick');
 // 4 outer corner rooms [|x| in 10.2..15, z in 11.2..16 or -9..-4.2] enclosed cleanly
 for(const jjS of [-1,1]){
  jjBox(jjS*10.2,jjTop/2,13.6,pt,jjTop,4.8,'brick');
  jjBox(jjS*10.2,jjTop/2,-6.6,pt,jjTop,4.8,'brick');
 }

 // Hollow gallery-facing walls, party walls, floor slabs & furnished guest rooms across all 3 floors (y = 0, 3.6, 7.2)
 const fbXs=[-6.4,-3.2,0,3.2,6.4],fbWalls=[-8.0,-4.8,-1.8,1.8,4.8,8.0];
 const sideZs=[-.17,3.5,7.17],sideWalls=[-4.2,1.67,5.33,11.2];
 for(let jjF=0;jjF<3;jjF++){
  const jjY=jjF*jjH,flY=jjF===0?.06:jjY;
  // Floor slabs for Front, Back, Left, Right room ranges
  if(jjF===0){
   jjIntSlab(-15+wt,-1.8,11.2,16-wt,.08,.08,'ochre');jjIntSlab(1.8,15-wt,11.2,16-wt,.08,.08,'ochre');
  }else{
   jjIntSlab(-15+wt,15-wt,11.2,16-wt,jjY,.22,'ochre');
  }
  jjIntSlab(-15+wt,15-wt,-9+wt,-4.2,jjF===0?.08:jjY,jjF===0?.08:.22,'ochre');
  for(const jjS of [-1,1])jjIntSlab(jjS>0?10.2:-15+wt,jjS>0?15-wt:-10.2,-4.2,11.2,jjF===0?.08:jjY,jjF===0?.08:.22,'ochre');

  // Front gallery back wall (z = 11.2 + pt/2)
  const fOps=[];for(const x of fbXs){if(jjF===0&&x===0)continue;fOps.push([x-.54,x+.54,jjY,jjY+2.3]);}
  if(jjF===0){
   jjIntWallWithOpening(-10.2,-1.8,11.2+pt/2,0,jjH,pt,true,'brick',fOps.filter(o=>o[1]<0));
   jjIntWallWithOpening(1.8,10.2,11.2+pt/2,0,jjH,pt,true,'brick',fOps.filter(o=>o[0]>0));
  }else{
   jjIntWallWithOpening(-10.2,10.2,11.2+pt/2,jjY,jjY+jjH,pt,true,'brick',fOps);
  }
  // Back gallery wall (z = -4.2 - pt/2)
  const bOps=fbXs.map(x=>[x-(jjF===0&&x===0?.75:.54),x+(jjF===0&&x===0?.75:.54),jjY,jjY+(jjF===0&&x===0?2.55:2.3)]);
  jjIntWallWithOpening(-10.2,10.2,-4.2-pt/2,jjY,jjY+jjH,pt,true,'brick',bOps);

  // Side gallery walls (x = ±(10.2 + pt/2))
  const sOps=sideZs.map(z=>[z-.54,z+.54,jjY,jjY+2.3]);
  for(const jjS of [-1,1])jjIntWallWithOpening(-4.2,11.2,jjS*(10.2+pt/2),jjY,jjY+jjH,pt,false,'brick',sOps);

  // Party walls & guest room furnishings (Front & Back ranges)
  for(const wx of fbWalls){
   if(!(jjF===0&&Math.abs(wx)<1.9))jjBox(wx,jjY+jjH/2,13.6,.22,jjH,4.8-wt-pt,'brick');
   jjBox(wx,jjY+jjH/2,-6.6,.22,jjH,4.8-wt-pt,'brick');
  }
  for(let ri=0;ri<5;ri++){
   const rx0=fbWalls[ri]+.12,rx1=fbWalls[ri+1]-.12,dx=fbXs[ri];
   if(!(jjF===0&&ri===2))jjFurnishRoom(rx0,rx1,11.2+pt,16-wt,flY,'bedroom',[dx-.75,dx+.75,11.2,12.7],jjF*19+ri);
   if(!(jjF===0&&ri===2))jjFurnishRoom(rx0,rx1,-9+wt,-4.2-pt,flY,'bedroom',[dx-.75,dx+.75,-5.7,-4.2],jjF*23+ri+5);
  }
  // Party walls & guest room furnishings (Left & Right side ranges)
  for(const wz of sideWalls)for(const jjS of [-1,1])jjBox(jjS*12.6,jjY+jjH/2,wz,4.8-wt-pt,jjH,.22,'brick');
  for(let si=0;si<3;si++){
   const rz0=sideWalls[si]+.12,rz1=sideWalls[si+1]-.12,dz=sideZs[si];
   jjFurnishRoom(-15+wt,-10.2-pt,rz0,rz1,flY,'bedroom',[-11.8,-10.2,dz-.75,dz+.75],jjF*29+si+11);
   jjFurnishRoom(10.2+pt,15-wt,rz0,rz1,flY,'bedroom',[10.2,11.8,dz-.75,dz+.75],jjF*31+si+15);
  }
 }

 // roof slabs over each range (they also roof the top gallery) and the outer cornice and parapet
 jjBox(0,jjTop+.17,12.375,30,.34,7.25,'brickDeep');jjBox(0,jjTop+.17,-5.375,30,.34,7.25,'brickDeep');for(const jjS of [-1,1])jjBox(jjS*11.375,jjTop+.17,jjCz,7.25,.34,10.5,'brickDeep');
 for(const jjS of [-1,1]){jjBox(jjS*8.4,.45,16.09,13.2,.9,.22,'brickDeep');jjBox(jjS*8.4,.45,-9.09,13.2,.9,.22,'brickDeep');jjBox(jjS*15.09,.45,jjCz,.22,.9,25.4,'brickDeep');}
 for(const jjY of [jjH,jjH*2])jjHospRing4(0,jjCz,30,25,jjY,.24,.16,'brickYellow');
 jjHospRing4(0,jjCz,30,25,jjTop+.12,.42,.36,'marble');jjHospParapet(0,jjTop+.34,jjCz,30.4,25.4,.45,1.25);
 // court cornice over the top arcade
 jjBox(0,jjTop+.42,8.95,16.9,.3,1,'marble');jjBox(0,jjTop+.42,-1.95,16.9,.3,1,'marble');for(const jjS of [-1,1])jjBox(jjS*7.95,jjTop+.42,jjCz,1,.3,11.9,'marble');

 // GALLERIES: three floors of arcades round the court (skipping gallery rails at stair landings!)
 const jjPats=['diamond','spiral','chevron','fleur'];
 for(let jjF=0;jjF<3;jjF++){const jjY=jjF*jjH,jjOpt=jjF?{depth:.5,rail:1.0}:{depth:.5},jjOW=jjF?2.3:2.5,jjSp=jjF?1.55:1.85;
  jjHospRow(0,jjY,9,16,5,jjH,jjOW,jjSp,jjPi,jjOpt);jjHospRow(0,jjY,-2,16,5,jjH,jjOW,jjSp,0,jjOpt);
  const lOpt=jjF===1?Object.assign({},jjOpt,{railSkip:[2]}):jjOpt;
  const rOpt=jjF===1?Object.assign({},jjOpt,{railSkip:[0]}):(jjF===2?Object.assign({},jjOpt,{railSkip:[2]}):jjOpt);
  jjHospRow(-8,jjY,jjCz,11,3,jjH,jjOW,jjSp,jjPi/2,lOpt);jjHospRow(8,jjY,jjCz,11,3,jjH,jjOW,jjSp,-jjPi/2,rOpt);
  // Real swinging doors into every guest room
  for(const jjX of fbXs){
   if(!(jjF===0&&jjX===0))jjDoor(jjX,jjY,11.2,1.08,2.3,jjPi,{leaf:'wood'});
   if(!(jjF===0&&jjX===0))jjDoor(jjX,jjY,-4.2,1.08,2.3,0,{leaf:'wood'});
  }
  for(const jjZ of sideZs)for(const jjS of [-1,1])jjDoor(jjS*10.2,jjY,jjZ,1.08,2.3,-jjS*jjPi/2,{leaf:'wood'});
  if(jjF>0){jjBox(0,jjY-.12,9.975,20.4,.3,2.45,'brickDeep');jjBox(0,jjY-.12,-3.075,20.4,.3,2.45,'brickDeep');for(const jjS of [-1,1])jjBox(jjS*9.1,jjY-.12,jjCz,2.2,.3,10.5,'brickDeep');}}
 for(const jjX of [-8,8])for(const jjZ of [-2,9])jjBox(jjX,jjTop/2,jjZ,.9,jjTop,.9,'brickYellow');
 let jjK=0;for(const jjX of [-4.8,-1.6,1.6,4.8]){jjColumn(jjX,0,8.5,.2,3.4,{pattern:jjPats[jjK++%4]});jjColumn(jjX,0,-1.5,.2,3.4,{pattern:jjPats[jjK++%4]});}
 for(const jjZ of [1.67,5.33])for(const jjS of [-1,1])jjColumn(jjS*7.5,0,jjZ,.2,3.4,{pattern:jjPats[jjK++%4]});

 // COURTYARD-TO-GALLERY STAIRCASES:
 // Flight 1 (0.10 -> 3.60 m) along Left court arcade into Left Bay 2 (z = 7.17)
 jjIntStair(.45,6.15,-6.88,1.38,.10,jjH,false,'marble');
 jjBox(-7.05,jjH-.14,7.15,1.8,.28,2.0,'marble');jjColumn(-6.28,0,7.95,.18,jjH-.28,{pattern:'spiral'});
 jjHospRailRun(.45,8.12,-6.18,jjH,false,'marble');jjHospRailRun(-7.85,-6.18,8.12,jjH,true,'marble');
 // Flight 2 (3.60 -> 7.20 m) along Right court arcade from Right Bay 0 (z = -0.17) to Right Bay 2 (z = 7.17)
 jjBox(7.05,jjH-.14,-.17,1.8,.28,1.9,'marble');jjColumn(6.28,0,-.95,.18,jjH-.28,{pattern:'diamond'});
 jjHospRailRun(6.18,7.85,-1.08,jjH,true,'marble');jjHospRailRun(-1.08,.75,6.18,jjH,false,'marble');
 jjIntStair(.75,6.15,6.88,1.38,jjH,jjH*2,false,'marble');
 jjBox(7.05,jjH*2-.14,7.15,1.8,.28,2.0,'marble');jjColumn(6.28,0,7.95,.18,jjH*2-.28,{pattern:'chevron'});
 jjHospRailRun(6.18,7.85,8.12,jjH*2,true,'marble');jjHospRailRun(6.15,8.12,6.18,jjH*2,false,'marble');

 // FRONT: the yellow gate tower with the carriage arch, a balcony, a gold porthole and a slate lantern dome
 jjHospBay(0,0,16.6,8,13.6,3,1.85,0,{depth:1.2,mat:'brickYellow'});jjBox(0,(11.14+13.6)/2,14.05,8,13.6-11.14,4.1,'brickYellow');
 for(const jjY of [jjH,jjH*2])jjBox(0,jjY,17.25,8.2,.24,.14,'marble');jjHospRing4(0,14.6,8,5.2,13.5,.4,.3,'marble');jjHospParapet(0,13.7,14.6,8.4,5.6,.4,1.2);
 jjHospBalcony(0,7.25,17.2,4.2,1.3,0);jjHospArchWin(0,7.3,17.2,1.4,2.6,0,{lit:true});jjPorthole(0,10.75,17.24,0,1.05);
 jjCylinder(0,14.8,14.6,2.05,2.4,'brickYellow',undefined,32);jjCylinder(0,16.05,14.6,2.2,.14,'marble',undefined,32);
 for(let jjI=0;jjI<8;jjI++){const jjA=jjI*TAU/8+TAU/16;jjBox(Math.cos(jjA)*2.06,15.2,14.6+Math.sin(jjA)*2.06,.5,.9,.1,'glass',undefined,-jjA+jjPi/2);}
 jjDome(0,16.1,14.6,2.1,{kind:'slate',shape:'ribbed'});
 for(const jjS of [-1,1])jjHospLamp(jjS*2.55,2.55,17.2,0);
 // front windows: arched with shutters below, arched over balconies on the first floor, portholes at the top
 for(const jjX of [-12,-7.5,7.5,12]){jjHospArchWin(jjX,.95,16,1.3,2.25,0,{lit:true,shutter:true});jjHospArchWin(jjX,4.35,16,1.25,2.3,0,{lit:true});
  if(Math.abs(jjX)<10)jjHospBalcony(jjX,4.3,16,2.2,.9,0);jjPorthole(jjX,9.05,16.02,0,.72);}
 for(const jjS of [-1,1])jjBanner(jjS*5.25,9.6,16.1,0,{w:1.1,h:4.2});
 // front corner turrets
 for(const jjS of [-1,1])jjTurret(jjS*15,0,16,1.25,11.6,{kind:'terracotta',shape:'onion',pattern:jjS<0?'chevron':'spiral'});
 // SIDES and BACK: glazed windows on every floor
 for(const jjS of [-1,1])for(const jjZ of [-5.5,-.5,4.5,9.5]){const jjRy=jjS*jjPi/2;jjHospArchWin(jjS*15,.95,jjZ,1.2,2.2,jjRy,{lit:true,shutter:true});jjHospArchWin(jjS*15,4.35,jjZ,1.2,2.2,jjRy,{lit:true});jjPorthole(jjS*15.02,9.05,jjZ,jjRy,.62);}
 for(const jjX of [-11,-6,6,11]){jjHospArchWin(jjX,.95,-9,1.2,2.2,jjPi,{lit:true,shutter:true});jjHospArchWin(jjX,4.35,-9,1.2,2.2,jjPi,{lit:true});jjPorthole(jjX,9.05,-9.02,jjPi,.62);}
 jjDoor(0,0,-9,1.6,2.6,jjPi,{leaf:'wood'});jjHospLamp(1.5,2.4,-9,jjPi);
 // chimney stacks on the side ranges and the back range
 jjChimneyStack(-12.6,jjTop+.34,jjCz+2,{n:4,h:3.1,seed:1});jjChimneyStack(12.6,jjTop+.34,jjCz-1,{n:3,h:3.4,seed:3});jjChimneyStack(-6,jjTop+.34,-6.6,{n:2,h:2.6,seed:4});
 // STABLES across the back of a small yard: arched stalls under a tiled barrel vault
 const jjSz=-16.575;jjBox(0,2.1,-17.425,22,4.2,3.15,'brick');jjHospRow(0,0,-14.45,22,6,4.2,2.3,1.65,0,{depth:.6,back:'brickDark',backOff:.6,mat:'brick'});
 for(const jjS of [-1,1])jjBox(jjS*10.7,2.1,jjSz,.6,4.2,4.85,'brick');
 for(let jjI=0;jjI<6;jjI++){const jjX=-11+(jjI+.5)*22/6;jjBox(jjX,.7,-14.82,2.25,1.4,.1,'wood');jjBox(jjX,1.42,-14.82,2.3,.08,.16,'iron');}
 jjBox(0,4.35,jjSz,22.4,.3,5.1,'marble');jjWithYaw(0,4.5,jjSz,jjPi/2,()=>jjHospVault(0,4.5,jjSz,2.45,22.2,5,'tile'));
 for(const jjS of [-1,1]){jjWithYaw(jjS*11.1,4.5,jjSz,jjPi/2,()=>jjHospPut('l'+jjHospKey([2.45,.5]),jjHospLunetteGeo(2.45,.5),'brick',jjS*11.1,4.5,jjSz));jjPorthole(jjS*11.37,5.45,jjSz,jjS*jjPi/2,.55);}
 // yard walls with an arched horse gate on the left, a trough and a hitching rail
 jjWall(14.7,0,-14,.6,3.2,10,0,{band:true});jjWall(-14.7,0,-11,.6,3.2,4,0,{band:true});jjWall(-14.7,0,-18,.6,3.2,2,0,{band:true});
 jjHospBay(-14.7,0,-15,4,3.64,2.5,1.9,-jjPi/2,{depth:.6,mat:'brickYellow'});
 for(const jjS of [-1,1])jjWall(jjS*12.85,0,-18.7,3.1,3.2,.6,0,{band:true});
 jjBox(9,.45,-11.2,3.2,.9,.9,'brickDeep');jjBox(9,.86,-11.2,2.9,.06,.6,'water');jjBeam([-6,1.1,-10.4],[-1.5,1.1,-10.4],.07,'wood');for(const jjX of [-6,-3.75,-1.5])jjBeam([jjX,0,-10.4],[jjX,1.15,-10.4],.08,'wood');
 jjReg('Inn court and galleries',0,jjCz,8,jjTop,{});jjReg('Inn gate tower',0,14.6,4.2,17.4,{});jjReg('Inn stables',0,jjSz,11,7.5,{type:['farm']});}

// ---------------------------------------------------------------------------------------------
// TAVERN: one long vaulted hall (11.6 x 17.2 m interior) under a tiled barrel vault with marble ribs,
// richly furnished with a glowing rear hearth fire, carved chai/arrack bar counter with brass samovars,
// 6 carpeted dining tables with benches, hanging brass lanterns, and a walkable upper mezzanine gallery (y=4.0 m)!
function buildJjHospTavern(jjG,jjO){reseed(9310+(jjO.v|0));
 const jjPi=Math.PI,jjB=.6,jjWallH=6,jjR=6.6,jjZ0=-11,jjZ1=7,jjLen=jjZ1-jjZ0,jjMid=(jjZ0+jjZ1)/2,jjSpr=jjB+jjWallH;
 // plinth with a marble cap, interior stone/runner floor, and front steps
 jjBox(0,jjB/2,-1.2,15.6,jjB,25.6,'brickDeep');jjBox(0,jjB-.06,-1.2,15.9,.12,25.9,'marble');jjStairs(0,0,12.4,9,1.5,jjB,3,0,{});
 jjBox(0,jjB+.015,jjMid,11.6,.03,17.2,'ochre');jjBox(0,jjB+.032,jjMid+.4,3.1,.016,15.2,'marble');

 // hall side walls with window openings, yellow buttress piers and tall arched glazed windows
 const winOps=[];for(let jjI=0;jjI<5;jjI++){const jjZ=jjZ0+(jjI+.5)*jjLen/5;winOps.push([jjZ-.75,jjZ+.75,jjB+1.3,jjB+4.9]);}
 for(const jjS of [-1,1]){
  jjIntWallWithOpening(jjZ0,jjZ1,jjS*6.2,jjB,jjSpr,.8,false,'brick',winOps);
  for(let jjI=0;jjI<=5;jjI++){const jjZ=jjZ0+jjI*jjLen/5;jjBox(jjS*6.75,jjB+(jjWallH-.3)/2,jjZ,.7,jjWallH-.3,1.05,'brickYellow');jjBox(jjS*6.85,jjB+jjWallH-.15,jjZ,.9,.35,1.25,'marble');}
  for(let jjI=0;jjI<5;jjI++){const jjZ=jjZ0+(jjI+.5)*jjLen/5;jjHospArchWin(jjS*6.6,jjB+1.3,jjZ,1.5,3.6,jjS*jjPi/2,{lit:true,mullion:true});}}
 jjBox(-6.95,jjSpr-.05,jjMid,.6,.4,jjLen+.4,'marble');jjBox(6.95,jjSpr-.05,jjMid,.6,.4,jjLen+.4,'marble');
 // the vault, its gable ends with rose portholes, and a slate lantern on the ridge
 jjHospVault(0,jjSpr,jjMid,jjR,jjLen,5,'tile');
 for(const jjZ of [jjZ1,jjZ0])jjHospPut('l'+jjHospKey([jjR,.8]),jjHospLunetteGeo(jjR,.8),'brick',0,jjSpr,jjZ);
 jjIntWallWithOpening(-6.2,6.2,jjZ1,jjB,jjSpr,.8,true,'brick',[[-.9,+.9,jjB,jjB+2.9],[-4.55,-3.25,jjB+1.2,jjB+3.7],[3.25,4.55,jjB+1.2,jjB+3.7]]);
 jjBox(0,jjSpr/2+jjB/2,jjZ0,12.4,jjWallH,.8,'brick');
 jjPorthole(0,jjSpr+3,jjZ1+.42,0,1.35);for(const jjS of [-1,1])jjPorthole(jjS*3.6,jjSpr+1.9,jjZ0-.42,jjPi,.75);
 jjBox(0,jjSpr+jjR-.15,jjMid,2.6,1.1,2.6,'brickYellow');jjCylinder(0,jjSpr+jjR+.95,jjMid,1.05,1.1,'brickYellow',undefined,32);
 for(let jjI=0;jjI<6;jjI++){const jjA=jjI*TAU/6;jjBox(Math.cos(jjA)*1.06,jjSpr+jjR+.95,jjMid+Math.sin(jjA)*1.06,.32,.6,.06,'glass',undefined,-jjA+jjPi/2);}
 jjCylinder(0,jjSpr+jjR+1.56,jjMid,1.2,.14,'marble',undefined,32);jjDome(0,jjSpr+jjR+1.62,jjMid,1.1,{kind:'slate',shape:'ribbed'});
 // front wall of the hall: a wide swinging door with lamps, two windows
 jjDoor(0,jjB,jjZ1+.4,1.8,2.9,0,{leaf:'wood'});for(const jjS of [-1,1]){jjHospLamp(jjS*1.75,jjB+2.6,jjZ1+.4,0);jjHospArchWin(jjS*3.9,jjB+1.2,jjZ1+.4,1.3,2.5,0,{lit:true,shutter:true});}

 // ---- RICH VAULTED HALL INTERIOR: Hearth, Chai/Arrack Bar, 6 Dining Tables, Lanterns & Mezzanine ----
 // 1. Glowing Hearth Fire in Rear Chimney Breast (z ~ -10.1)
 jjBox(0,jjB+3.0,-10.15,3.4,6.0,.9,'brickDeep');jjBox(0,jjB+1.95,-9.95,3.8,.22,1.15,'marble');
 for(const jjS of [-1,1])jjBox(jjS*1.25,jjB+.92,-9.85,.68,1.84,.72,'brickYellow');
 jjBox(0,jjB+1.62,-9.85,1.82,.44,.72,'brickYellow');jjBox(0,jjB+.72,-10.12,1.76,1.4,.36,'brickDark');
 jjBox(0,jjB+.12,-9.75,2.8,.16,.95,'marble');jjBox(0,jjB+.26,-9.92,1.42,.14,.48,'glow');
 jjBeam([-.55,jjB+.34,-9.9],[.52,jjB+.42,-9.82],.09,'wood');jjBeam([-.42,jjB+.44,-9.8],[.48,jjB+.32,-9.96],.08,'wood');
 for(const dx of [-.35,0,.35])jjBox(dx,jjB+.48,-9.88,.22,.26,.18,'glow');
 for(const sx of [-.95,0,.95])jjCylinder(sx,jjB+2.22,-9.82,.11,.32,'gold',undefined,12);
 jjRegFixture(0,jjB+1.05,-9.65,'hearth',1.55,13.5);

 // 2. Carved Chai & Arrack Serving Counter in Left Bay 0 (z = -8.70..-5.70)
 //    Leaves a completely clear 1.28 x 2.75 m Barista standing space at local (-4.76, 0.63, -7.20) facing +X (yaw = +1.5708)!
 jjBox(-3.78,jjB+.52,-7.20,.64,1.04,3.00,'woodCarved');jjBox(-3.78,jjB+1.06,-7.20,.76,.08,3.12,'marble');
 jjBox(-4.60,jjB+.52,-8.72,1.60,1.04,.54,'woodCarved');jjBox(-4.60,jjB+1.06,-8.72,1.70,.08,.64,'marble');
 for(const gy of [.28,.82])jjBox(-3.44,jjB+gy,-7.20,.04,.05,2.88,'gold');
 jjBeam([-3.36,jjB+.18,-8.65],[-3.36,jjB+.18,-5.75],.035,'gold');
 // Twin gleaming brass samovars flanking the open central serving window (z = -7.20 kept low & clear for Barista!)
 for(const sz of [-8.18,-6.22]){
  jjBox(-3.78,jjB+1.14,sz,.30,.08,.30,'brickDeep');
  jjCylinder(-3.78,jjB+1.40,sz,.19,.52,'gold',undefined,16);jjCylinder(-3.78,jjB+1.72,sz,.08,.16,'gold',undefined,12);
 }
 jjCylinder(-3.76,jjB+1.11,-7.20,.22,.025,'gold',undefined,16);
 for(const dz of [-7.32,-7.08])jjCylinder(-3.74,jjB+1.17,dz,.055,.10,'vessel',undefined,12);
 // Back tea, spice & bottle wall-cabinet against x = -5.58 (x in [-5.76, -5.40])
 jjBox(-5.58,jjB+1.45,-7.20,.36,2.70,2.90,'woodCarved');
 for(const sy of [.85,1.45,2.05]){jjBox(-5.54,jjB+sy,-7.20,.38,.05,2.76,'marble');
  for(let bi=0;bi<6;bi++)jjCylinder(-5.48,jjB+sy+.16,-8.35+bi*.46,.085,.28,bi%2===0?'vessel':'gold',undefined,12);}
 for(const bx of [-5.25,-4.55])jjCylinder(bx,jjB+.45,-9.12,.30,.84,'wood',undefined,16);

 // 3. Five Bay-Centered Carpeted Booths + 1 Hall Table (ZERO pillar intersections; full PBR wood/carpet/brocade/vessel!)
 const tblSpots=[[-4.55,-3.60],[-4.55,0.00],[-4.55,3.60],[4.55,-7.00],[4.55,-3.00],[2.15,2.50]];
 tblSpots.forEach(([tx,tz],ti)=>{
  jjBox(tx,jjB+.04,tz,2.10,.016,2.45,ti%2===0?'carpetA':'carpetB');
  jjBox(tx,jjB+.39,tz,1.62,.74,.84,'woodCarved');jjBox(tx,jjB+.78,tz,1.72,.05,.92,'marble');
  jjCylinder(tx-.22,jjB+.93,tz,.095,.24,'gold',undefined,12);jjCylinder(tx+.24,jjB+.86,tz+.12,.065,.11,'vessel',undefined,12);
  for(const sz of [-.76,.76]){
   jjBox(tx,jjB+.24,tz+sz,1.58,.42,.42,'woodCarved');
   jjBox(tx,jjB+.48,tz+sz,1.52,.09,.38,ti%2===0?'brocade':'clothWarm');
   jjBox(tx,jjB+.68,tz+sz+(sz>0?.18:-.18),1.54,.34,.08,'woodCarved');
  }
 });

 // 4. Hanging Brass Chandeliers / Lanterns along the Vault
 for(const lz of [-7.0,-2.0,3.0]){
  jjBeam([0,jjSpr+2.4,lz],[0,jjB+4.55,lz],.03,'iron');
  jjCylinder(0,jjB+4.45,lz,.52,.08,'gold',undefined,16);jjBox(0,jjB+4.25,lz,.34,.38,.34,'glow');jjBox(0,jjB+4.52,lz,.44,.08,.44,'gold');
  jjRegFixture(0,jjB+4.2,lz,'lantern',1.35,12.5);
 }

 // 5. Walkable Upper Mezzanine Gallery (y = 4.0 m) + Bay-Aligned Columns + Upstairs Guest Rooms & Tea Alcoves
 const mzY=4.0,mzT=.22;
 // Left gallery wing [-9.4..+5.4], Right gallery wing [-9.4..-0.8], Rear bridge [-9.4..-6.5]
 jjBox(-4.425,mzY-mzT/2,-2.00,2.75,mzT,14.8,'wood');jjBox(-3.08,mzY-mzT/2,-2.00,.14,mzT+.06,14.8,'marble');
 jjBox(4.425,mzY-mzT/2,-5.10,2.75,mzT,8.6,'wood');jjBox(3.08,mzY-mzT/2,-5.10,.14,mzT+.06,8.6,'marble');
 jjBox(0,mzY-mzT/2,-7.95,6.1,mzT,2.9,'wood');jjBox(0,mzY-mzT/2,-6.5,6.2,mzT+.06,.14,'marble');
 // Supporting patterned columns placed strictly on bay boundaries between booths (zero furniture overlap!)
 for(const cz of [-9.00,-5.40,-1.80,1.80,5.40])jjColumn(-3.18,jjB,cz,.20,mzY-mzT-jjB,{pattern:'spiral'});
 for(const cz of [-9.00,-5.00,-1.00])jjColumn(3.18,jjB,cz,.20,mzY-mzT-jjB,{pattern:'diamond'});
 // Wide 1.52 m interior staircase along right wall (x = 4.95, z = 4.8 -> -0.8, slope 31°)
 jjIntStair(4.8,-.8,4.95,1.52,jjB+.02,mzY,false,'wood');
 jjBeam([4.16,jjB+.95,4.8],[4.16,mzY+.92,-.8],.05,'wood');
 for(let si=0;si<=8;si++){const sz=4.8-si*5.6/8,sy=jjB+.02+(mzY-jjB-.02)*si/8;jjBox(4.16,sy+.46,sz,.06,.9,.06,'wood');}
 // Mezzanine balustrades (leaving right stair arrival x in [4.15..5.75] at z = -0.8 wide open!)
 jjHospRailRun(-6.5,5.36,-3.15,mzY,false,'wood');jjHospRailRun(-5.75,-3.15,5.36,mzY,true,'wood');
 jjHospRailRun(-3.15,3.15,-6.54,mzY,true,'wood');jjHospRailRun(-6.5,-.8,3.15,mzY,false,'wood');
 jjHospRailRun(3.15,4.16,-.84,mzY,true,'wood');jjHospRailRun(-3.15,3.15,-9.36,mzY,true,'wood');
 // Upstairs Jali-Screened Traveler Sleeping Bays (real carved teak beds!) + Rear Bridge Tea Lounge
 for(const [gx,gz,gry,gsd] of [[-5.14,-3.10,0,1],[-5.14,2.30,0,2],[5.14,-4.60,Math.PI,3]]){
  jjBox(gx,mzY+.01,gz,1.28,.016,2.25,gsd%2?'carpetA':'carpetB');
  jjBedTeak(gx,mzY,gz,gry,'single',gsd);
  const sgn=gx<0?1:-1;
  jjJaliScreen(gx,mzY,gz+1.26,1.26,1.85,0);jjJaliScreen(gx,mzY,gz-1.26,1.26,1.85,0);
  jjBox(gx+sgn*.42,mzY+.22,gz-.72,.44,.42,.44,'woodCarved');jjCylinder(gx+sgn*.42,mzY+.52,gz-.72,.07,.18,'gold',undefined,12);
 }
 // Rear bridge tea alcove overlooking the vaulted hall
 jjBox(0,mzY+.01,-8.05,2.40,.016,1.85,'carpetA');
 jjTakhtDivan(0,mzY,-8.65,Math.PI/2,1.90,2);
 jjBox(0,mzY+.21,-7.55,.82,.40,.54,'woodCarved');jjBox(0,mzY+.42,-7.55,.86,.04,.58,'marble');jjCylinder(0,mzY+.55,-7.55,.09,.22,'gold',undefined,12);
 jjRegFixture(-4.4,mzY+2.1,-1.2,'lantern',1.05,9.5);jjRegFixture(4.4,mzY+2.1,-4.8,'lantern',1.05,9.5);

 // FRONT LOGGIA: an open arcade of three bays across the front and one at each side, roofed, crenellated
 const jjLz=11,jjLh=5;
 jjHospRow(0,jjB,jjLz,15.2,3,jjLh,3.5,2.8,0,{depth:.7,mat:'brick'});
 for(const jjS of [-1,1])jjHospRow(jjS*7.25,jjB,(jjZ1+jjLz)/2+.2,3.9,1,jjLh,2.4,2.5,jjS*jjPi/2,{depth:.7});
 for(const jjX of [-2.53,2.53])jjColumn(jjX,jjB,jjLz+.65,.24,jjLh,{pattern:jjX<0?'spiral':'diamond'});
 jjBox(0,jjB+jjLh+.15,(jjZ1+jjLz)/2+.2,15.4,.3,4.6,'brickDeep');jjBox(0,jjB+jjLh+.42,jjLz+.1,15.9,.3,.95,'marble');jjCrenel(0,jjB+jjLh+.57,jjLz+.2,15.4,.5,1.1);
 for(const jjS of [-1,1])jjWithYaw(jjS*7.4,jjB+jjLh+.57,(jjZ1+jjLz)/2+.2,jjPi/2,()=>jjCrenel(jjS*7.4,jjB+jjLh+.57,(jjZ1+jjLz)/2+.2,4.4,.5,1.1));
 jjBox(0,jjB+.04,(jjZ1+jjLz)/2+.2,14,.08,4,'marble');for(const jjX of [-4.5,0,4.5])jjBox(jjX,jjB+.085,(jjZ1+jjLz)/2+.2,2.2,.02,2.2,'turquoise');
 for(const jjS of [-1,1])jjBanner(jjS*4.3,11,jjZ1+.45,0,{w:.9,h:2.6});
 for(const jjX of [-5.2,-2.4,2.4,5.2])jjHospFurn('jj_furn_bench',jjX,jjB+.08,8.0,0);
 // the big chimney: a stepped breast against the back gable carrying a five-shaft ornamental stack
 jjBox(0,(jjB+12.6)/2,jjZ0-1.6,4.4,12.6-jjB,2.6,'brickDark');jjBox(0,jjB+1.2,jjZ0-1.85,5.4,2.4,2.9,'brick');jjBox(0,jjB+2.5,jjZ0-1.85,5.6,.24,3.1,'marble');
 for(const jjY of [5,8.5,11.5])jjBox(0,jjY,jjZ0-1.6,4.6,.22,2.8,'brickYellow');
 jjChimneyStack(0,12.6,jjZ0-1.6,{n:5,h:3.6,r:.38,seed:2});
 // barrels by the back
 for(let jjI=0;jjI<4;jjI++)jjCylinder(5.2-(jjI%2)*.9,jjB+.5,jjZ0-1+((jjI/2)|0)*-.9,.4,1,'wood',undefined,16);
 jjReg('Tavern hall',0,jjMid,7,jjSpr+jjR,{});jjReg('Tavern loggia',0,9.2,7.6,jjLh+1.5,{});jjReg('Tavern chimney',0,jjZ0-1.25,2.5,17.5,{});}

// ---------------------------------------------------------------------------------------------
// CARAVANSERAI: a 50 m square walled court. All 34 ground cells and 36 upper gallery cells (~3.5 x 4.8 m)
// are hollow, walkable, furnished traveler rooms with crisp 3D swinging doors (zero dark void cards!)
// and 4 grand walkable marble/brick courtyard staircases rising gently (32.7°) into the y = 5.0 m upper gallery!
const JJHOSP_CS={Z:6.5,half:25,court:17,cell:19.7,g:5,top:9.5};
function buildJjHospCaravanserai(jjG,jjO){reseed(9320+(jjO.v|0));
 const jjC=JJHOSP_CS,jjZ=jjC.Z,jjA=jjC.half,jjK=jjC.court,jjL=jjC.cell,jjGh=jjC.g,jjTop=jjC.top,jjPi=Math.PI;
 // court floor: earth with marble paths in a cross and a raised round well platform
 jjBox(0,.04,jjZ,6,.08,34,'marble');jjBox(0,.04,jjZ,34,.08,6,'marble');jjBox(0,.02,jjZ,34,.04,34,'ochre');

 // Solid 5.3 x 5.3 m corner anchor blocks behind the 4 corner towers (all 9 bays along each range are hollow!)
 const jjBand='bandBrick',jjRw=jjA-jjL,owt=.38,fwt=.32,pwt=.26;
 for(const sx of [-1,1])for(const sz of [-1,1]){
  jjBox(sx*(jjK+(jjA-jjK)/2),jjTop/2,jjZ+sz*(jjL+jjRw/2),jjA-jjK,jjTop,jjRw,jjBand);
  jjBox(sx*(jjL+jjRw/2),jjTop/2,jjZ+sz*(jjK+1.35),jjRw,jjTop,2.7,jjBand);
 }
 // Hollow outer perimeter walls (bandBrick, flush at ±25.0 m so exterior is 100% identical)
 for(const sz of [-1,1]){
  for(const sx of [-1,1])jjBox(sx*(1.9+(jjK-1.9)/2),jjGh/2,jjZ+sz*(jjA-owt/2),jjK-1.9,jjGh,owt,jjBand);
  jjBox(0,(jjGh+jjTop)/2,jjZ+sz*(jjA-owt/2),jjK*2,jjTop-jjGh,owt,jjBand);
  for(const sx of [-1,1])jjBox(sx*(1.9+pwt/2),jjGh/2,jjZ+sz*(jjL+jjRw/2),pwt,jjGh,jjRw,jjBand);
 }
 for(const sx of [-1,1])jjBox(sx*(jjA-owt/2),jjTop/2,jjZ,owt,jjTop,jjK*2,jjBand);

 // Ground & Upper cells + 4 Grand Courtyard Staircases across all 4 ranges
 const jjN=9,jjBw=34/jjN,jjFrontZ=jjK+.6;
 const jjSides=[[0,jjZ+jjFrontZ,jjPi],[0,jjZ-jjFrontZ,0],[-jjFrontZ,jjZ,jjPi/2],[jjFrontZ,jjZ,-jjPi/2]];

 // Gallery slabs (y = 5.0 m)
 jjBox(0,jjGh-.15,jjZ+jjK+1.35,34+5.4,.3,2.7,'brickDeep');jjBox(0,jjGh-.15,jjZ-jjK-1.35,34+5.4,.3,2.7,'brickDeep');
 for(const jjS of [-1,1])jjBox(jjS*(jjK+1.35),jjGh-.15,jjZ,2.7,.3,34,'brickDeep');

 jjSides.forEach(([jjX,jjZZ,jjRy],jjSi)=>{
  jjHospRow(jjX,0,jjZZ,34,jjN,jjGh,2.7,2.55,jjRy,{depth:1.2,mat:'brick',skip:jjSi<2?[4]:[]});
  if(jjSi<2)jjHospRow(jjX,0,jjZZ,34,jjN,jjGh,3.3,2.2,jjRy,{depth:1.2,mat:'brickYellow',skip:[0,1,2,3,5,6,7,8]});
  jjWithYaw(jjX,0,jjZZ,jjRy,()=>{
   // Ground iwan piers & arch lintel
   for(let jjI=0;jjI<=jjN;jjI++){const jjPx=jjX-17+jjI*jjBw;jjBox(jjPx,jjGh/2,jjZZ-1.35,.9,jjGh,1.5,'brick');}
   jjBox(jjX,(3.95+jjGh)/2,jjZZ-1.35,34,jjGh-3.95,1.5,'brick');

   // Floor slabs for ground cells (y = 0.04) and upper cells (y = jjGh = 5.0)
   const cellZ0=jjZZ-7.4+owt,cellZ1=jjZZ-2.0-fwt/2,cellMidZ=(cellZ0+cellZ1)/2,cellDep=cellZ1-cellZ0;
   if(jjSi<2){
    for(const sx of [-1,1])jjBox(jjX+sx*(1.9+(17-1.9)/2),.03,cellMidZ,17-1.9,.06,cellDep,'ochre');
   }else{
    jjBox(jjX,.03,cellMidZ,34,.06,cellDep,'ochre');
   }
   jjBox(jjX,jjGh-.12,cellMidZ,34,.24,cellDep+.3,'ochre');

   // Front cell walls (at jjZZ - 2.0) with real openings (NO 'dark' void cards!) + party walls + 70 swinging doors + furnishings!
   const gOps=[],uOps=[];
   for(let jjI=0;jjI<jjN;jjI++){
    const jjPx=jjX-17+(jjI+.5)*jjBw;
    uOps.push([jjPx-.56,jjPx+.56,jjGh,jjGh+2.32]);
    if(!(jjSi<2&&jjI===4))gOps.push([jjPx-.56,jjPx+.56,0,2.32]);
   }
   if(jjSi<2){
    jjIntWallWithOpening(jjX-17,jjX-1.9,jjZZ-2.0,0,jjGh,fwt,true,'brick',gOps.filter(o=>o[1]<jjX));
    jjIntWallWithOpening(jjX+1.9,jjX+17,jjZZ-2.0,0,jjGh,fwt,true,'brick',gOps.filter(o=>o[0]>jjX));
   }else{
    jjIntWallWithOpening(jjX-17,jjX+17,jjZZ-2.0,0,jjGh,fwt,true,'brick',gOps);
   }
   jjIntWallWithOpening(jjX-17,jjX+17,jjZZ-2.0,jjGh,jjTop,fwt,true,jjBand,uOps);

   for(let jjI=0;jjI<=jjN;jjI++){
    const wx=jjX-17+jjI*jjBw;
    if(!(jjSi<2&&(jjI===4||jjI===5)))jjBox(wx,jjGh/2,cellMidZ,pwt,jjGh,cellDep,'brick');
    jjBox(wx,(jjGh+jjTop)/2,cellMidZ,pwt,jjTop-jjGh,cellDep,'brick');
   }

   for(let jjI=0;jjI<jjN;jjI++){
    const jjPx=jjX-17+(jjI+.5)*jjBw,cx0=jjPx-jjBw/2+.16,cx1=jjPx+jjBw/2-.16;
    if(!(jjSi<2&&jjI===4)){
     jjDoor(jjPx,0,jjZZ-2.0,1.12,2.32,0,{leaf:'wood'});
     jjFurnishRoom(cx0,cx1,cellZ0,cellZ1,.06,'cell',[jjPx-.8,jjPx+.8,cellZ1-1.35,cellZ1+.2],jjSi*19+jjI);
    }
    jjDoor(jjPx,jjGh,jjZZ-2.0,1.12,2.32,0,{leaf:'wood'});
    jjHospPut('r'+jjHospKey([.58,.18,.24]),jjHospRingGeo(.58,.18,.24),'brickYellow',jjPx,jjGh+2.56,jjZZ-1.92);
    jjFurnishRoom(cx0,cx1,cellZ0,cellZ1,jjGh,'cell',[jjPx-.8,jjPx+.8,cellZ1-1.35,cellZ1+.2],100+jjSi*23+jjI);
   }

   // Upper gallery arcade (skipping balustrade rail & curb on Bay 1 where the grand courtyard stair lands!)
   jjHospRow(jjX,jjGh,jjZZ+.35,34,jjN,jjTop-jjGh,2.5,1.85,0,{depth:.5,mat:'brickYellow',rail:1,railSkip:[1]});
   const bay1X=jjX-17+1.5*jjBw,gL=bay1X-1.12,gR=bay1X+1.12;
   jjBox((jjX-17+gL)/2,jjGh+.12,jjZZ+.35,gL-(jjX-17),.24,.62,'marble');
   jjBox((gR+jjX+17)/2,jjGh+.12,jjZZ+.35,(jjX+17)-gR,.24,.62,'marble');

   // Grand Walkable Marble/Brick Courtyard Staircase (w = 1.80 m, gentle 32.7° slope: 7.80 m run for 4.96 m rise!)
   const stW=1.80,stZ=jjZZ+1.55,stA0=jjX-2.41,stA1=gR,landX0=gL-.18;
   const nSt=25,sh=(jjGh-.04)/nSt,sd=(stA0-stA1)/nSt;
   for(let si=0;si<nSt;si++){
    const yt=.04+sh*(si+1),sx=stA0-sd*(si+.5);
    jjBox(sx,yt/2,stZ,sd+.03,yt,stW,'brick');
    jjBox(sx,yt-.03,stZ,sd+.05,.06,stW+.06,'marble');
    // Stepped court-side cheek spandrel + marble handrail
    jjBox(sx,(yt+.92)/2,stZ+stW/2+.11,sd+.03,yt+.92,.22,'brickYellow');
   }
   jjBeam([stA0,.98,stZ+stW/2+.11],[stA1,jjGh+.94,stZ+stW/2+.11],.09,'marble');
   // Top landing platform at y = 5.00 m flush into open Bay 1
   jjBox((landX0+stA1)/2,jjGh/2,(jjZZ+.35+stZ+stW/2+.22)/2,stA1-landX0,jjGh,(stZ+stW/2+.22)-(jjZZ+.35),'brick');
   jjBox((landX0+stA1)/2,jjGh-.06,(jjZZ+.2+stZ+stW/2+.22)/2,stA1-landX0+.08,.12,(stZ+stW/2+.22)-(jjZZ+.2),'marble');
   jjHospRailRun(landX0,stA1,stZ+stW/2+.11,jjGh,true,'marble');
   jjHospRailRun(jjZZ+.55,stZ+stW/2+.11,landX0+.09,jjGh,false,'marble');
  });
 });

 for(const jjX of [-jjK,jjK])for(const jjZZ of [jjZ-jjK,jjZ+jjK])jjBox(jjX,jjTop/2,jjZZ,1.4,jjTop,1.4,'brick');
 // roof, court cornice, outer string course, cornice and crenellated parapet
 jjBox(0,jjTop+.17,jjZ+(jjK+jjA)/2,jjA*2,.34,jjA-jjK+.4,'brickDeep');jjBox(0,jjTop+.17,jjZ-(jjK+jjA)/2,jjA*2,.34,jjA-jjK+.4,'brickDeep');for(const jjS of [-1,1])jjBox(jjS*(jjK+jjA)/2,jjTop+.17,jjZ,jjA-jjK+.4,.34,jjK*2-.4,'brickDeep');
 jjHospRing4(0,jjZ,jjK*2-.8,jjK*2-.8,jjTop+.25,.4,.5,'marble');
 // Outer base course split cleanly around front & back gate passages (zero threshold obstruction!)
 for(const sz of [-1,1])for(const sx of [-1,1])jjBox(sx*(1.95+(jjA+.24-1.95)/2),.45,jjZ+sz*(jjA+.1),jjA+.24-1.95,.9,.24,'brickDeep');
 for(const sx of [-1,1])jjBox(sx*(jjA+.1),.45,jjZ,.24,.9,jjA*2,'brickDeep');
 jjHospRing4(0,jjZ,jjA*2,jjA*2,jjGh,.26,.16,'marble');jjHospRing4(0,jjZ,jjA*2,jjA*2,jjTop+.12,.42,.36,'marble');
 jjHospParapet(0,jjTop+.34,jjZ,jjA*2+.4,jjA*2+.4,.5,1.3);
 // outer walls: glazed arched windows on the upper floor, half-round buttress towers mid-side
 for(let jjI=0;jjI<10;jjI++){const jjT=-22.5+jjI*5;if(Math.abs(jjT)<4)continue;
  if(Math.abs(Math.abs(jjT)-10)>3.5)jjHospArchWin(jjT,6.6,jjZ-jjA,.7,1.5,jjPi,{lit:true});for(const jjS of [-1,1])jjHospArchWin(jjS*jjA,6.6,jjZ+jjT,.7,1.5,jjS*jjPi/2,{lit:true});
  if(Math.abs(jjT)>10)jjHospArchWin(jjT,6.6,jjZ+jjA,.7,1.5,0,{lit:true});}
 for(const [jjX,jjZZ] of [[-jjA,jjZ],[jjA,jjZ],[-10,jjZ-jjA],[10,jjZ-jjA]]){jjCylinder(jjX,5.4,jjZZ,2.1,10.8,'brick');jjCylinder(jjX,.45,jjZZ,2.25,.9,'brickDeep');jjCylinder(jjX,jjGh,jjZZ,2.18,.26,'marble');jjHospRoundCrenel(jjX,10.8,jjZZ,2.2,8);}
 // corner towers: round, crenellated, with a small terracotta dome on a drum
 for(const jjX of [-jjA,jjA])for(const jjZZ of [jjZ-jjA,jjZ+jjA]){jjCylinder(jjX,6.25,jjZZ,3.4,12.5,'brick',undefined,32);jjCylinder(jjX,.5,jjZZ,3.6,1,'brickDeep',undefined,32);
  for(const jjY of [jjGh,9.2])jjCylinder(jjX,jjY,jjZZ,3.48,.3,'brickYellow',undefined,32);jjHospRoundCrenel(jjX,12.5,jjZZ,3.5,12);
  jjCylinder(jjX,13.4,jjZZ,1.7,1.8,'brickYellow',undefined,32);jjDome(jjX,14.3,jjZZ,1.8,{kind:'terracotta',shape:'hemi'});
  for(let jjI=0;jjI<4;jjI++){const jjAa=jjI*TAU/4+TAU/8;jjPorthole(jjX+Math.cos(jjAa)*3.4,7.4,jjZZ+Math.sin(jjAa)*3.4,Math.PI/2-jjAa,.42);}}
 // GATEHOUSE: a tall yellow pishtaq with a deep arch, the inner gate in its back wall, a balcony and a crenel crown
 const jjGz=jjZ+jjA,jjPd=3.4,jjPw=17,jjPh=17.5;
 jjHospBay(0,0,jjGz+jjPd/2,jjPw,jjPh,7.4,6.2,0,{depth:jjPd,mat:'brickYellow'});
 jjHospBay(0,0,jjGz+.3,7.6,10,3.8,3.0,0,{depth:.6,mat:'brick'});jjBox(0,(10+jjPh)/2,jjGz+.3,7.6,jjPh-10,.6,'brick');
 jjBox(0,jjPh-.35,jjGz+jjPd/2,jjPw+.6,.7,jjPd+.6,'brickDeep');jjBox(0,jjPh+.12,jjGz+jjPd/2,jjPw+1,.3,jjPd+1,'marble');jjHospParapet(0,jjPh+.27,jjGz+jjPd/2,jjPw+.6,jjPd+.6,.45,1.4);
 for(const jjS of [-1,1]){jjBox(jjS*(jjPw/2-.35),jjPh/2,jjGz+jjPd+.12,.5,jjPh-1,.3,'marble');jjBox(jjS*4.45,7.5,jjGz+jjPd+.1,.36,15,.2,'marble');}
 jjBox(0,jjPh-1.6,jjGz+jjPd+.1,jjPw-1,.36,.2,'marble');jjPorthole(0,13.6,jjGz+jjPd+.06,0,1.25);
 for(const jjS of [-1,1]){jjPorthole(jjS*6.4,13.6,jjGz+jjPd+.06,0,.8);jjHospLamp(jjS*2.5,3.2,jjGz+.6,0);jjBrickShaft(jjS*5.5,0,jjGz+jjPd+1.1,.55,6.5,{pattern:jjS<0?'spiral':'diamond',cap:'star',relief:true});}
 jjBanner(-6.4,10.6,jjGz+jjPd+.25,0,{w:1,h:3.4});jjBanner(6.4,10.6,jjGz+jjPd+.25,0,{w:1,h:3.4});
 jjBox(0,.04,jjGz+jjPd/2-.2,7.4,.08,jjPd+.4,'marble');jjBox(0,.04,jjZ+jjA-jjRw/2,3.8,.08,jjRw+.2,'marble');
 // the two thick staged spires either side of the pishtaq
 for(const jjS of [-1,1]){const jjX=jjS*(jjPw/2+2.9);jjCylinder(jjX,.6,jjGz+1.6,3.4,1.2,'brickDeep',undefined,32);jjCylinder(jjX,1.24,jjGz+1.6,3.55,.12,'marble',undefined,32);
  jjSpire(jjX,1.3,jjGz+1.6,3.0,4,{stageH:5.2,pattern:jjS<0?'tracery':'chevron',kind:'gold'});}
 // the well: a raised sunray platform, a round curb with water, and a kiosk of four patterned columns under a small gold dome
 jjRoundPlaza(0,0,jjZ,5.2,{raised:true,inlay:true});for(const jjS of [-1,1])jjStairs(0,0,jjZ+jjS*(5.2+.75),3,1.5,.9,3,jjS<0?jjPi:0,{});
 jjCylinder(0,1.45,jjZ,1.25,1.0,'brick',undefined,32);jjCylinder(0,2.0,jjZ,1.4,.1,'marble',undefined,32);jjCylinder(0,2.06,jjZ,1.02,.02,'water',undefined,32);
 for(const jjX of [-2.2,2.2])for(const jjZZ of [jjZ-2.2,jjZ+2.2])jjColumn(jjX,.91,jjZZ,.24,4.04,{pattern:jjX*(jjZZ-jjZ)>0?'spiral':'chevron'});
 jjBox(0,5.15,jjZ,5.4,.4,5.4,'brickYellow');jjBox(0,5.42,jjZ,5.7,.16,5.7,'marble');jjCylinder(0,5.9,jjZ,1.9,.8,'brick',undefined,32);jjDome(0,6.3,jjZ,2.0,{kind:'gold',shape:'onion'});
 jjBeam([-1.6,4.7,jjZ],[1.6,4.7,jjZ],.08,'wood');jjCylinder(0,4.45,jjZ,.2,.3,'iron',undefined,16);jjBeam([0,4.3,jjZ],[0,2.2,jjZ],.02,'iron');
 // BEAST YARD behind the back range: walls, an arched side gate, a lean-to shelter with troughs, hay
 const jjYz0=jjZ-jjA,jjYz1=jjYz0-16,jjYm=(jjYz0+jjYz1)/2;
 jjWall(0,0,jjYz1,jjA*2,3.6,.7,0,{band:true});for(const jjS of [-1,1]){jjWall(jjS*(jjA-.35),0,jjYm-3.5,.7,3.6,9,0,{band:true});jjWall(jjS*(jjA-.35),0,jjYz0-1.5,.7,3.6,3,0,{band:true});}
 jjHospBay(jjA-.35,0,jjYz0-5,4,4.4,3.0,2.4,jjPi/2,{depth:.8,mat:'brickYellow'});jjHospBay(-(jjA-.35),0,jjYz0-5,4,4.4,3.0,2.4,-jjPi/2,{depth:.8,mat:'brickYellow'});
 jjHospBay(0,0,jjYz0+.3,3.8,jjGh,2.8,2.6,jjPi,{depth:.6,mat:'brickYellow'});
 for(let jjI=0;jjI<=8;jjI++){const jjX=-21+jjI*5.25;jjBeam([jjX,0,jjYz1+4.2],[jjX,3.2,jjYz1+4.2],.14,'wood');}
 jjBox(0,3.35,jjYz1+2.3,43,.25,4.4,'tile');jjBox(0,3.2,jjYz1+4.25,43,.16,.25,'wood');
 for(let jjI=0;jjI<4;jjI++){const jjX=-15.75+jjI*10.5;jjBox(jjX,.4,jjYz1+3.4,4.2,.8,.9,'brickDeep');jjBox(jjX,.76,jjYz1+3.4,3.9,.05,.6,'water');}
 for(const [jjX,jjZZ] of [[-19,jjYz1+1.5],[-17.2,jjYz1+1.4],[18.5,jjYz1+1.6]])jjCylinder(jjX,.8,jjZZ,.9,1.6,'canvas',jjColor(0xd9b25a),16);
 for(let jjI=0;jjI<5;jjI++){const jjX=-12+jjI*6;jjBeam([jjX,0,jjYm+2],[jjX,1.2,jjYm+2],.1,'wood');}jjBeam([-12,1.1,jjYm+2],[12,1.1,jjYm+2],.06,'wood');
 jjReg('Caravanserai court',0,jjZ,17,jjTop,{});jjReg('Caravanserai gatehouse',0,jjGz+2,12,23,{});jjReg('Caravanserai well kiosk',0,jjZ,5.2,8.5,{type:['infrastructure']});
 jjReg('Caravanserai beast yard',0,jjYm,13,4,{type:['farm']});}

JJ.def({key:'jj_inn',name:'Inn',family:'hospitality',row:'Hospitality',w:33.4,d:37.5,h:18.8,r:18.8,cls:'building',tags:{type:['tavern/inn','multi-family dwelling'],wealth:'middle',lit:false},
 plantSpots:[[-6,-1],[6,-1],[-6,8],[6,8]],views:{'Inn — into the court':{cam:[-1.2,2.0,24],tgt:[0,3.2,0]},'Inn — court galleries':{cam:[-5.5,1.7,7.6],tgt:[4,6.5,-2]}},build:buildJjHospInn});
JJ.def({key:'jj_tavern',name:'Tavern',family:'hospitality',row:'Hospitality',w:16,d:27.4,h:18.4,r:13.7,cls:'building',tags:{type:['tavern/inn'],wealth:'middle',lit:true},
 plantSpots:[[-7.8,12.4],[7.8,12.4]],views:{'Tavern — loggia':{cam:[-5.5,1.75,16],tgt:[1,2.6,8.5]}},build:buildJjHospTavern});
JJ.def({key:'jj_caravanserai',name:'Caravanserai',family:'hospitality',row:'Hospitality',w:57.2,d:71.6,h:25,r:36,cls:'building',tags:{type:['tavern/inn','market/shop'],wealth:'civic',lit:true},
 plantSpots:[[-10,-3],[10,-3],[-10,16],[10,16]],views:{'Caravanserai — court':{cam:[-12,2.2,21],tgt:[6,4.5,-4]},'Caravanserai — gate':{cam:[-8,2.0,50],tgt:[0,8,30]},'Caravanserai — aerial':{cam:[-55,48,70],tgt:[0,4,2]}},build:buildJjHospCaravanserai});
