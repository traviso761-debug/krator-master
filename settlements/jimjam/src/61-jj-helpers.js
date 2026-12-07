// Jimjam building vocabulary. Builders work in a local frame, origin at grade, +z front.
// Cylinders carry u premultiplied by 2*PI on their sides, so world-UV materials tile them by arc length
// (u*radius). cyl32raw keeps 0..1 for the shaft-pattern maps, which must wrap a whole number of times.
function jjCylGeo(jjN){const jjG=new THREE.CylinderGeometry(1,1,1,jjN),jjUv=jjG.attributes.uv,jjNo=jjG.attributes.normal;for(let jjI=0;jjI<jjUv.count;jjI++)if(Math.abs(jjNo.getY(jjI))<.5)jjUv.setX(jjI,jjUv.getX(jjI)*TAU);return jjG;}
const JJGEO={box:new THREE.BoxGeometry(1,1,1),cyl:jjCylGeo(16),cyl32:jjCylGeo(32),cyl8:jjCylGeo(8),cyl32raw:new THREE.CylinderGeometry(1,1,1,32),cyl8raw:new THREE.CylinderGeometry(1,1,1,8),sphere:new THREE.SphereGeometry(1,24,16)};
const JJ={defs:{},order:[],cur:null,scene:null,
 def(jjD){if(!jjD.key||!jjD.build)throw new Error('JJ.def needs key+build');jjD.tags=Object.assign({culture:'jimjam',type:['infrastructure'],wealth:'civic',lit:false},jjD.tags||{});jjD.cls=jjD.cls||'building';this.defs[jjD.key]=jjD;this.order.push(jjD.key);return jjD;},
 place(jjScene,jjKey,jjX,jjZ,jjRy,jjOptions){const jjD=this.defs[jjKey];if(!jjD){reportErr('JJ.place: no such key '+jjKey);return null;}jjOptions=Object.assign({v:0,scale:1,y:0},jjOptions||{});const jjG=new THREE.Group();jjG.position.set(jjX,jjOptions.y,jjZ);jjG.rotation.y=jjRy||0;jjG.scale.setScalar(jjOptions.scale);jjScene.add(jjG);jjG.updateMatrix();jjG.updateMatrixWorld(true);this.scene=jjScene;
  useGroupXF(jjG);this.cur={D:jjD,G:jjG,x:jjX,z:jjZ,ry:jjRy||0,o:jjOptions,scale:jjOptions.scale||1};globalThis.CM=jjG.matrix.clone();globalThis.CMS=[globalThis.CM];CURKEY=jjKey;
  try{jjD.build(jjG,jjOptions);endGroupXF();if(typeof fillSockets==='function')fillSockets();jjReg(jjD.name||jjKey,0,0,jjD.r||8,jjD.h||16,{cls:jjD.cls||'building'});}
  catch(jjE){reportErr(jjKey+' '+(jjE.stack||jjE));}endGroupXF();this.cur=null;CURKEY=null;return jjG;},
 wealthName(jjW){return ['poor','middle','rich','civic'][jjW]||'civic';},frame:null
};
function jjReg(jjName,jjX,jjZ,jjR,jjH,jjExtraTags){if(!JJ.cur||!JJ.cur.G)return null;const jjMeta=Object.assign({},JJ.cur.D.tags||{},jjExtraTags||{}),jjCls=jjMeta.cls||JJ.cur.D.cls||'building';delete jjMeta.cls;const jjM=JJ.cur.G.matrixWorld.clone();if(JJ.frame)jjM.multiply(JJ.frame);const jjP=new THREE.Vector3(jjX,0,jjZ).applyMatrix4(jjM),jjS=JJ.cur.scale||1,jjD=JJ.cur.D;const jjEntry={name:jjName,key:jjD.key,type:jjD.key,x:jjP.x,y:jjP.y,z:jjP.z,r:jjR*jjS,h:jjH*jjS,cls:jjCls,tags:jjMeta};REG.push(jjEntry);return jjEntry;}
function jjPlaceAccessory(jjScene,jjRegistry,jjCls,jjKey,jjX,jjZ,jjRy,jjOptions){const jjD=jjRegistry.defs[jjKey];if(!jjD){reportErr('no '+jjCls+' asset '+jjKey);return null;}jjOptions=Object.assign({v:0,scale:1,y:0},jjOptions||{});const jjG=new THREE.Group();jjG.position.set(jjX,jjOptions.y,jjZ);jjG.rotation.y=jjRy||0;jjG.scale.setScalar(jjOptions.scale);jjScene.add(jjG);jjG.updateMatrix();jjG.updateMatrixWorld(true);const jjPrev={cur:JJ.cur,scene:JJ.scene,frame:JJ.frame,cm:globalThis.CM,cms:globalThis.CMS,key:CURKEY,tstat:TSTAT.cur,kxf:KXF};JJ.scene=jjScene;useGroupXF(jjG);JJ.cur={D:jjD,G:jjG,x:jjX,z:jjZ,ry:jjRy||0,o:jjOptions,scale:jjOptions.scale||1};globalThis.CM=jjG.matrix.clone();globalThis.CMS=[globalThis.CM];CURKEY=jjKey;TSTAT.cur=jjKey+'/'+(jjOptions.v||0);JJ.frame=null;try{jjD.build(jjG,jjOptions);endGroupXF();const jjTags=Object.assign({},jjD.tags||{});if(jjOptions.lit!==undefined)jjTags.lit=!!jjOptions.lit;jjReg(jjD.name||jjKey,0,0,jjD.r||1,jjD.h||1,Object.assign(jjTags,{cls:jjCls}));}catch(jjE){reportErr(jjKey+' '+(jjE.stack||jjE));}finally{endGroupXF();KXF=jjPrev.kxf;JJ.cur=jjPrev.cur;JJ.scene=jjPrev.scene;JJ.frame=jjPrev.frame;globalThis.CM=jjPrev.cm;globalThis.CMS=jjPrev.cms;CURKEY=jjPrev.key;TSTAT.cur=jjPrev.tstat;}return jjG;}

const JJ_ITEM={};
function jjWithYaw(jjX,jjY,jjZ,jjRy,jjDraw){if(!jjRy){jjDraw();return;}const jjLocal=new THREE.Matrix4().makeTranslation(jjX,jjY,jjZ).multiply(new THREE.Matrix4().makeRotationY(jjRy)).multiply(new THREE.Matrix4().makeTranslation(-jjX,-jjY,-jjZ));const jjPrev=JJ.frame;JJ.frame=jjPrev?jjPrev.clone().multiply(jjLocal):jjLocal;try{jjDraw();}finally{JJ.frame=jjPrev;}}
function jjPut(jjName,jjGeometry,jjMaterial,jjX,jjY,jjZ,jjSX,jjSY,jjSZ,jjTint,jjQuaternion){if(!KIT.defs[jjName])kdef(jjName,jjGeometry,jjMaterial);const jjS=JJ.cur?JJ.cur.scale:1;const jjC=jjTint===undefined?null:(jjTint&&jjTint.isColor?jjTint:jjColor(jjTint));let jjP=[jjX,jjY,jjZ],jjQ=jjQuaternion||null;if(JJ.frame){const jjV=new THREE.Vector3(jjX,jjY,jjZ).applyMatrix4(JJ.frame),jjF=new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().extractRotation(JJ.frame));jjP=[jjV.x,jjV.y,jjV.z];jjQ=jjQ?jjF.multiply(jjQ):jjF;}kput(jjName,jjP,jjQ,[jjSX*jjS,jjSY*jjS,jjSZ*jjS],jjC);}
function jjBox(jjX,jjY,jjZ,jjW,jjH,jjD,jjMatKey,jjTint,jjRy){const jjM=typeof jjMatKey==='string'?JMAT[jjMatKey]:jjMatKey;const jjK=typeof jjMatKey==='string'?jjMatKey:'m'+jjMatKey.uuid.slice(0,8);jjPut('jj_box_'+jjK,JJGEO.box,jjM,jjX,jjY,jjZ,jjW,jjH,jjD,jjTint,jjRy?qEuler(0,jjRy,0):null);}
function jjCylinder(jjX,jjY,jjZ,jjR,jjH,jjMatKey,jjTint,jjRadial){const jjM=typeof jjMatKey==='string'?JMAT[jjMatKey]:jjMatKey;const jjK=typeof jjMatKey==='string'?jjMatKey:'m'+jjMatKey.uuid.slice(0,8);const jjGeo=jjRadial===32?JJGEO.cyl32:JJGEO.cyl;jjPut('jj_cyl_'+jjK+'_'+jjRadial,jjGeo,jjM,jjX,jjY,jjZ,jjR,jjH,jjR,jjTint);}
function jjBeam(jjA,jjB,jjR,jjMatKey,jjTint,jjSides){const jjAV=new THREE.Vector3(jjA[0],jjA[1],jjA[2]),jjBV=new THREE.Vector3(jjB[0],jjB[1],jjB[2]),jjD=jjBV.clone().sub(jjAV),jjLen=jjD.length();if(jjLen<.001)return;const jjQ=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),jjD.normalize()),jjRad=jjSides===32?32:16,jjM=typeof jjMatKey==='string'?JMAT[jjMatKey]:jjMatKey,jjKey=typeof jjMatKey==='string'?jjMatKey:'m'+jjMatKey.uuid.slice(0,8);jjPut('jj_cyl_'+jjKey+'_'+jjRad,jjRad===32?JJGEO.cyl32:JJGEO.cyl,jjM,(jjAV.x+jjBV.x)/2,(jjAV.y+jjBV.y)/2,(jjAV.z+jjBV.z)/2,jjR,jjLen,jjR,jjTint,jjQ);}
function jjMesh(jjGeo,jjMat,jjX,jjY,jjZ,jjRy){const jjM=mesh(jjGeo,jjMat,JJ.cur.G);let jjP=new THREE.Vector3(jjX,jjY,jjZ),jjQ=qEuler(0,jjRy||0,0);if(JJ.frame){const jjF=new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().extractRotation(JJ.frame));jjP.applyMatrix4(JJ.frame);jjQ.premultiply(jjF);}jjM.position.copy(jjP);jjM.quaternion.copy(jjQ);return jjM;}
function jjDomeGeo(jjShape){if(JJGEO['dome_'+jjShape])return JJGEO['dome_'+jjShape];let jjG;if(jjShape==='onion'){jjG=new THREE.LatheGeometry([new THREE.Vector2(0,0),new THREE.Vector2(.66,.08),new THREE.Vector2(.84,.26),new THREE.Vector2(.78,.48),new THREE.Vector2(.57,.72),new THREE.Vector2(.34,.91),new THREE.Vector2(.17,1.05),new THREE.Vector2(0,1.1)],32);}else jjG=new THREE.SphereGeometry(1,32,20,0,TAU,0,Math.PI/2);JJGEO['dome_'+jjShape]=jjG;return jjG;}
function jjWall(jjX,jjY,jjZ,jjW,jjH,jjD,jjRy,jjOptions){jjOptions=jjOptions||{};jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{jjBox(jjX,jjY+jjH/2,jjZ,jjW,jjH,jjD,'brick');if(jjOptions.band){for(const jjYY of (jjOptions.bandMid===undefined?jjH<=6:jjOptions.bandMid)?[jjY+.7,jjY+jjH*.5,jjY+jjH-.42]:[jjY+.7,jjY+jjH-.42])jjBox(jjX,jjYY,jjZ,jjW+.12,.22,jjD+.12,'brickYellow');jjBox(jjX,jjY+jjH+.12,jjZ,jjW+.65,.32,jjD+.65,'marble');}});return jjX;}
function jjPlinth(jjX,jjY,jjZ,jjW,jjH,jjD,jjRy,jjOptions){jjOptions=jjOptions||{};const jjM=jjOptions.mat||'brickDeep';jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{jjBox(jjX,jjY+jjH*.325,jjZ,jjW*.94,jjH*.65,jjD*.94,jjM);jjBox(jjX,jjY+jjH*.72,jjZ,jjW,jjH*.18,jjD,jjOptions.band?'brickYellow':'marble');jjBox(jjX,jjY+jjH*.905,jjZ,jjW+.28,jjH*.19,jjD+.28,'brick');});}
function jjStairs(jjX,jjY,jjZ,jjW,jjRun,jjRise,jjSteps,jjRy,jjOptions){jjOptions=jjOptions||{};const jjN=Math.max(1,jjSteps|0),jjStepH=jjRise/jjN,jjStepD=jjRun/jjN;jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{for(let jjI=0;jjI<jjN;jjI++)jjBox(jjX,jjY+jjStepH*(jjI+1)/2,jjZ+jjRun/2-jjStepD*(jjI+.5),jjW,jjStepH*(jjI+1),jjStepD+.03,jjOptions.mat||'marble');});}
function jjColumn(jjX,jjY,jjZ,jjR,jjH,jjOptions){jjOptions=jjOptions||{};const jjPattern=jjOptions.pattern||'diamond',jjBase=jjOptions.base===false?0:.55;jjCylinder(jjX,jjY+jjBase+(jjH-jjBase)*.5,jjZ,jjR,jjH-jjBase,'shaft_'+jjPattern,undefined,32);if(jjBase)jjPlinth(jjX,jjY,jjZ,jjR*2.5,jjBase,jjR*2.5,0,{mat:'brickDeep',band:true});jjBox(jjX,jjY+jjH-.12,jjZ,jjR*2.5,.24,jjR*2.5,'brickYellow');if(jjOptions.lattice)jjRelief(jjX,jjY+jjBase,jjZ,jjR,jjH-jjBase,jjPattern);}
function jjBrickShaft(jjX,jjY,jjZ,jjR,jjH,jjOptions){jjOptions=jjOptions||{};const jjPattern=jjOptions.pattern||'plain',jjSec=jjOptions.section||'round',jjMaterial=jjPattern==='plain'?'brick':'shaft_'+jjPattern,jjHbase=jjOptions.base===false?0:.65;const jjRaw=jjPattern!=='plain';let jjGeo=jjRaw?JJGEO.cyl32raw:JJGEO.cyl32;if(jjSec==='octagon')jjGeo=jjRaw?JJGEO.cyl8raw:JJGEO.cyl8;if(jjSec==='square')jjGeo=JJGEO.box;jjPut('jj_shaft_'+jjSec+'_'+jjMaterial,jjGeo,JMAT[jjMaterial],jjX,jjY+jjHbase+(jjH-jjHbase)/2,jjZ,jjR,(jjH-jjHbase),jjR,jjOptions.c);
 if(jjHbase)jjPlinth(jjX,jjY,jjZ,jjR*2.7,jjHbase,jjR*2.7,0,{mat:'brickDeep',band:true});
 for(const jjF of [.28,.57,.84])jjCylinder(jjX,jjY+jjHbase+(jjH-jjHbase)*jjF,jjZ,jjR*1.04,.16,'brickYellow',undefined,32);
 const jjCap=jjOptions.cap||'corbel';if(jjCap==='crenel'){jjCylinder(jjX,jjY+jjH+.32,jjZ,jjR*1.32,.48,'brickYellow',undefined,32);for(let jjI=0;jjI<8;jjI++){const jjA=jjI*TAU/8;jjBox(jjX+Math.cos(jjA)*jjR*1.18,jjY+jjH+.8,jjZ+Math.sin(jjA)*jjR*1.18,jjR*.48,.58,jjR*.48,'brick',undefined,jjA);}}
 else if(jjCap==='star'){jjCylinder(jjX,jjY+jjH+.18,jjZ,jjR*1.35,.28,'gold',undefined,32);for(let jjI=0;jjI<8;jjI++){const jjA=jjI*TAU/8;jjBeam([jjX+Math.cos(jjA)*jjR*.4,jjY+jjH+.2,jjZ+Math.sin(jjA)*jjR*.4],[jjX+Math.cos(jjA)*jjR*1.5,jjY+jjH+.2,jjZ+Math.sin(jjA)*jjR*1.5],.13,'gold');}}
 else if(jjCap!=='none')jjPlinth(jjX,jjY+jjH-.2,jjZ,jjR*2.7,.75,jjR*2.7,0,{mat:'brickYellow'});
 if(jjPattern!=='plain'&&jjOptions.relief)jjRelief(jjX,jjY+jjHbase,jjZ,jjR,jjH-jjHbase,jjPattern);}
function jjRelief(jjX,jjY,jjZ,jjR,jjH,jjPattern){if(jjPattern==='spiral'){for(let jjL=0;jjL<2;jjL++){let jjPrev=null;for(let jjI=0;jjI<=32;jjI++){const jjT=jjI/32,jjA=jjT*TAU*2+jjL*Math.PI,jjP=[jjX+Math.cos(jjA)*jjR*1.015,jjY+jjT*jjH,jjZ+Math.sin(jjA)*jjR*1.015];if(jjPrev)jjBeam(jjPrev,jjP,.095,'brickYellow');jjPrev=jjP;}}return;}
 const jjRows=8,jjCols=12;for(let jjRow=0;jjRow<jjRows;jjRow++)for(let jjCol=0;jjCol<jjCols;jjCol++){const jjA=jjCol*TAU/jjCols+(jjRow%2)*Math.PI/jjCols,jjYY=jjY+jjH*(jjRow+.5)/jjRows,jjX0=jjX+Math.cos(jjA)*jjR*1.025,jjZ0=jjZ+Math.sin(jjA)*jjR*1.025;
 if(jjPattern==='diamond'||jjPattern==='fleur')jjBox(jjX0,jjYY,jjZ0,jjR*.22,.42,.14,'brickYellow',undefined,jjA);
 else if(jjPattern==='chevron'||jjPattern==='tracery'){const jjA2=jjA+(jjCol%2?-.18:.18);jjBeam([jjX0,jjYY-.24,jjZ0],[jjX+Math.cos(jjA2)*jjR*1.03,jjYY+.24,jjZ+Math.sin(jjA2)*jjR*1.03],.07,'brickYellow');}
 else if(jjPattern==='ogee'){jjBox(jjX0,jjYY,jjZ0,.12,.3,.12,'marble');}}
}
function jjChimneyStack(jjX,jjY,jjZ,jjOptions){jjOptions=jjOptions||{};const jjN=Math.min(6,Math.max(1,jjOptions.n||4)),jjH=jjOptions.h||3.2,jjR=jjOptions.r||.34,jjPatterns=jjOptions.patterns||['spiral','diamond','chevron','fleur','ogee','tracery'],jjGap=jjR*2.5,jjRy=jjOptions.ry||0;
 // a row of N shafts (two rows when N>3) on one stepped brick base, joined under one corbelled, crenellated cap (images 6-8)
 const jjCols=jjN>3?Math.ceil(jjN/2):jjN,jjRows=jjN>3?2:1,jjBW=jjCols*jjGap+jjR*.8,jjBD=jjRows*jjGap+jjR*.8;
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
 jjBox(jjX,jjY+.35,jjZ,jjBW+.3,.7,jjBD+.3,'brick');jjBox(jjX,jjY+.78,jjZ,jjBW+.12,.16,jjBD+.12,'brickYellow');jjBox(jjX,jjY+.95,jjZ,jjBW,.2,jjBD,'brickDeep');
 let jjK=0;for(let jjRw=0;jjRw<jjRows;jjRw++)for(let jjC=0;jjC<jjCols&&jjK<jjN;jjC++,jjK++){const jjPx=jjX-(jjCols-1)*jjGap/2+jjC*jjGap,jjPz=jjZ-(jjRows-1)*jjGap/2+jjRw*jjGap,jjP=jjPatterns[(jjK+(jjOptions.seed|0))%jjPatterns.length];
  jjBrickShaft(jjPx,jjY+1.05,jjPz,jjR,jjH,{pattern:jjP,section:jjK%3===2?'octagon':'round',relief:jjOptions.relief===true,cap:'none',base:false});
  jjBox(jjPx,jjY+1.05+.2,jjPz,jjR*2.3,.4,jjR*2.3,'brickDeep');}
 const jjTop=jjY+1.05+jjH;jjBox(jjX,jjTop+.1,jjZ,jjBW,.2,jjBD,'brickDeep');jjBox(jjX,jjTop+.32,jjZ,jjBW+.25,.24,jjBD+.25,'brickYellow');jjBox(jjX,jjTop+.56,jjZ,jjBW+.45,.24,jjBD+.45,'brick');
 const jjM=Math.max(2,Math.round(jjBW/.42));for(let jjI=0;jjI<jjM;jjI+=2)for(const jjS of [-1,1])jjBox(jjX-jjBW/2+(jjBW)*(jjI+.5)/jjM,jjTop+.88,jjZ+jjS*(jjBD/2+.1),jjBW/jjM*.9,.4,.22,'brick');
 const jjM2=Math.max(2,Math.round(jjBD/.42));for(let jjI=0;jjI<jjM2;jjI+=2)for(const jjS of [-1,1])jjBox(jjX+jjS*(jjBW/2+.1),jjTop+.88,jjZ-jjBD/2+jjBD*(jjI+.5)/jjM2,.22,.4,jjBD/jjM2*.9,'brick');
 jjRegFlue(jjX,jjTop+1.08,jjZ,'chimney_stack',{n:jjN});});
 return jjY+1.05+jjH+1.1;}
function jjArchGeo(jjW,jjH,jjDepth){const jjS=new THREE.Shape(),jjT=Math.min(.72,jjW*.18,jjH*.22),jjIW=Math.max(.16,jjW-jjT*2),jjIH=Math.max(.16,jjH-jjT);jjS.moveTo(-jjW/2,0);for(let jjI=0;jjI<=24;jjI++){const jjX=-jjW/2+jjW*jjI/24;jjS.lineTo(jjX,jjH*(1-Math.pow(2*jjX/jjW,2)));}jjS.lineTo(jjW/2,0);jjS.lineTo(jjIW/2,0);const jjHolo=new THREE.Path();jjHolo.moveTo(jjIW/2,0);for(let jjI=23;jjI>=0;jjI--){const jjX=-jjIW/2+jjIW*jjI/24;jjHolo.lineTo(jjX,jjIH*(1-Math.pow(2*jjX/jjIW,2)));}jjHolo.lineTo(-jjIW/2,0);jjHolo.lineTo(jjIW/2,0);jjS.holes.push(jjHolo);const jjG=new THREE.ExtrudeGeometry(jjS,{depth:jjDepth,bevelEnabled:false,curveSegments:24});jjG.translate(0,0,-jjDepth/2);return jjG;}
function jjArch(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions){jjOptions=jjOptions||{};let jjOut=null;jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{jjOut=jjMesh(jjArchGeo(jjW,jjH,jjOptions.depth||.65),JMAT[jjOptions.mat||'brick']||JMAT.brick,jjX,jjY,jjZ,0);});return jjOut;}
function jjArcade(jjX,jjY,jjZ,jjN,jjBayW,jjH,jjRy,jjOptions){jjOptions=jjOptions||{};const jjD=jjOptions.depth||1.1,jjSpan=jjN*jjBayW;jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{for(let jjI=0;jjI<=jjN;jjI++)jjColumn(jjX-jjSpan/2+jjI*jjBayW,jjY,jjZ,jjOptions.r||.42,jjH,{pattern:'diamond'});for(let jjI=0;jjI<jjN;jjI++)jjArch(jjX-jjSpan/2+jjBayW*(jjI+.5),jjY,jjZ,jjBayW-.02,jjH,0,{depth:jjD+.04});jjBox(jjX,jjY+jjH+.35,jjZ,jjSpan+1,.7,jjD+.35,'brickYellow');});}
function jjDome(jjX,jjY,jjZ,jjR,jjOptions){jjOptions=jjOptions||{};const jjKind=jjOptions.kind||'terracotta',jjShape=jjOptions.shape||'hemi',jjMat=jjKind==='gold'?'domeGold':jjKind==='slate'?'slate':'terracotta',jjGeo=jjDomeGeo(jjShape);jjPut('jj_dome_'+jjShape+'_'+jjMat,jjGeo,JMAT[jjMat],jjX,jjY,jjZ,jjR,jjR*(jjShape==='onion'?1.12:1),jjR);
 if(jjShape==='ribbed'||jjOptions.ribs){for(let jjI=0;jjI<12;jjI++){const jjA=jjI*TAU/12,jjPrev=[];for(let jjK=0;jjK<=12;jjK++){const jjT=jjK/12,jjPhi=jjT*Math.PI/2,jjRR=jjR*Math.sin(jjPhi),jjYY=jjY+jjR*Math.cos(jjPhi);const jjP=[jjX+Math.cos(jjA)*jjRR,jjYY,jjZ+Math.sin(jjA)*jjRR];if(jjPrev.length)jjBeam(jjPrev,jjP,.055,jjMat==='domeGold'?'gold':'marble');jjPrev.splice(0,jjPrev.length,...jjP);}}}
 const jjFin='jj_finial_'+jjMat;if(!KIT.defs[jjFin])kdef(jjFin,new THREE.SphereGeometry(.24,12,8),jjMat==='domeGold'?JMAT.gold:JMAT[jjMat]);const jjFs=Math.min(1,jjR/1.6);jjPut(jjFin,null,null,jjX,jjY+jjR*(jjShape==='onion'?1.13:1),jjZ,jjFs,1.5*jjFs,jjFs,jjColor(jjKind==='gold'?JPAL.gold:JPAL.marble));}
function jjSpire(jjX,jjY,jjZ,jjR,jjStages,jjOptions){jjOptions=jjOptions||{};const jjN=Math.min(5,Math.max(1,jjStages|0)),jjStageH=jjOptions.stageH||3.1;for(let jjI=0;jjI<jjN;jjI++){const jjRR=jjR*Math.pow(.79,jjI),jjY0=jjY+jjI*jjStageH;jjBrickShaft(jjX,jjY0,jjZ,jjRR,jjStageH,{pattern:jjOptions.pattern||'tracery',section:jjI%2?'octagon':'round',relief:jjOptions.relief!==false,cap:'none',base:jjI===0});jjCylinder(jjX,jjY0+jjStageH-.34,jjZ,jjRR*1.1,.22,'brickYellow',undefined,32);jjCylinder(jjX,jjY0+jjStageH-.12,jjZ,jjRR*1.24,.24,'marble',undefined,32);jjCylinder(jjX,jjY0+jjStageH+.06,jjZ,jjRR*1.04,.14,'brickDeep',undefined,32);}if(jjOptions.terminal!==false)jjDome(jjX,jjY+jjN*jjStageH,jjZ,jjR*.48,{kind:jjOptions.kind||'gold',shape:'onion'});}
function jjTurret(jjX,jjY,jjZ,jjR,jjH,jjOptions){jjOptions=jjOptions||{};jjBrickShaft(jjX,jjY,jjZ,jjR,jjH,{section:'round',pattern:jjOptions.pattern||'ogee',relief:true,cap:'crenel'});jjDome(jjX,jjY+jjH+.8,jjZ,jjR*.72,{kind:jjOptions.kind||'gold',shape:jjOptions.shape||'hemi'});}
const JJ_OPENINGS=[];
function jjRegOpening(jjX,jjY0,jjY1,jjZFace,jjW,jjRy,jjOpts){if(jjW<.15||jjY1-jjY0<.15)return;jjOpts=jjOpts||{};
 let p=new THREE.Vector3(jjX,jjY0,jjZFace),n=new THREE.Vector3(Math.sin(jjRy||0),0,Math.cos(jjRy||0)),s=JJ.cur?(JJ.cur.scale||1):1;
 if(JJ.frame){p.applyMatrix4(JJ.frame);n.transformDirection(JJ.frame);}
 if(JJ.cur&&JJ.cur.G){p.applyMatrix4(JJ.cur.G.matrix);n.transformDirection(JJ.cur.G.matrix);}
 const nl=Math.hypot(n.x,n.z)||1,nx=n.x/nl,nz=n.z/nl;
 JJ_OPENINGS.push({x:p.x,z:p.z,y0:p.y,y1:p.y+(jjY1-jjY0)*s,w:jjW*s,nx,nz,ux:nz,uz:-nx,isBay:!!jjOpts.isBay,isDoor:!!jjOpts.isDoor});}
function jjRegFlue(jjX,jjY,jjZ,jjKind,jjExtra){if(!JJ.cur||!JJ.cur.G)return;let p=new THREE.Vector3(jjX,jjY,jjZ);if(JJ.frame)p.applyMatrix4(JJ.frame);
 const ud=JJ.cur.G.userData||(JJ.cur.G.userData={}),list=ud.flues||(ud.flues=[]);
 list.push(Object.assign({pos:[+p.x.toFixed(3),+p.y.toFixed(3),+p.z.toFixed(3)],kind:jjKind||'chimney'},jjExtra||{}));}
function jjPorthole(jjX,jjY,jjZ,jjRy,jjR){jjRegOpening(jjX,jjY-jjR*.55,jjY+jjR*.55,jjZ,jjR*1.1,jjRy,{});jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{jjPut('jj_porthole_rim',new THREE.CylinderGeometry(1,1,1,32),JMAT.brickDeep,jjX,jjY,jjZ,jjR,.18,jjR,undefined,qEuler(Math.PI/2,0,0));const jjFrame=new THREE.TorusGeometry(jjR*.83,.12,8,36);jjMesh(jjFrame,JMAT.gold,jjX,jjY,jjZ+.12,0);jjMesh(new THREE.CircleGeometry(jjR*.69,32),JMAT.glass,jjX,jjY,jjZ+.16,0);});}
function jjWindow(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions){jjOptions=jjOptions||{};jjRegOpening(jjX,jjY-jjH/2,jjY+jjH/2,jjZ,jjW,jjRy,{});jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{const ft=.17,fh=.19;jjBox(jjX-jjW/2-ft/2,jjY,jjZ+.02,ft,jjH+fh*2,.14,'brickYellow');jjBox(jjX+jjW/2+ft/2,jjY,jjZ+.02,ft,jjH+fh*2,.14,'brickYellow');jjBox(jjX,jjY+jjH/2+fh/2,jjZ+.02,jjW,fh,.14,'brickYellow');jjBox(jjX,jjY-jjH/2-fh/2,jjZ+.02,jjW,fh,.14,'brickYellow');jjBox(jjX,jjY,jjZ+.03,jjW,jjH,.04,'glass');jjBox(jjX,jjY,jjZ+.09,.08,jjH,.06,'marble');jjBox(jjX,jjY,jjZ+.095,jjW,.07,.05,'marble');if(jjOptions.shutter)for(const jjS of [-1,1])jjBox(jjX+jjS*(jjW/2+.13),jjY,jjZ+.16,.18,jjH,.14,'terracotta');});}
function jjRegDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions){if(!JJ.cur||!JJ.cur.G)return;jjOptions=jjOptions||{};if(jjOptions.noPortal)return;let p=new THREE.Vector3(jjX,jjY,jjZ),ry=jjRy||0;if(JJ.frame){p.applyMatrix4(JJ.frame);const d=new THREE.Vector3(Math.sin(ry),0,Math.cos(ry)).transformDirection(JJ.frame);ry=Math.atan2(d.x,d.z);}const ud=JJ.cur.G.userData||(JJ.cur.G.userData={});const list=ud.doors||(ud.doors=[]);const ux=Math.cos(ry),uz=-Math.sin(ry);list.push({id:(CURKEY||'jj')+'.d'+list.length,at:[+p.x.toFixed(3),+p.y.toFixed(3),+p.z.toFixed(3)],hinge:[+(p.x-ux*jjW*.5).toFixed(3),+p.y.toFixed(3),+(p.z-uz*jjW*.5).toFixed(3)],yaw:+ry.toFixed(4),w:+jjW.toFixed(3),h:+jjH.toFixed(3),t:.075,pair:jjW>=1.75,explicit:true});}
function jjRegFixture(jjX,jjY,jjZ,jjKind,jjAmp,jjRange){if(!JJ.cur||!JJ.cur.G)return;let p=new THREE.Vector3(jjX,jjY,jjZ);if(JJ.frame)p.applyMatrix4(JJ.frame);const ud=JJ.cur.G.userData||(JJ.cur.G.userData={});const list=ud.fixtures||(ud.fixtures=[]);if(list.length<24)list.push({pos:[+p.x.toFixed(3),+p.y.toFixed(3),+p.z.toFixed(3)],kind:jjKind||'lantern',amp:jjAmp||1.15,range:jjRange||8.5});}
function jjDoorLeafBox(jjX,jjY,jjZ,jjW,jjH,jjD,jjMatKey,jjRy){const mk=typeof jjMatKey==='string'?jjMatKey:'wood',nm='vDoorLeaf_jj_'+mk;jjPut(nm,JJGEO.box,JMAT[mk]||JMAT.wood,jjX,jjY,jjZ,jjW,jjH,jjD,undefined,jjRy?qEuler(0,jjRy,0):null);}
function jjDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions){jjOptions=jjOptions||{};jjRegDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions);jjRegOpening(jjX,jjY,jjY+jjH,jjZ,jjW,jjRy,{isDoor:true});jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{const jt=.21,lh=.24;jjBox(jjX-jjW/2-jt/2,jjY+jjH/2,jjZ,jt,jjH,.24,'brickYellow');jjBox(jjX+jjW/2+jt/2,jjY+jjH/2,jjZ,jt,jjH,.24,'brickYellow');jjBox(jjX,jjY+jjH+lh/2,jjZ,jjW+jt*2,lh,.26,'brickYellow');jjDoorLeafBox(jjX,jjY+jjH/2,jjZ+.04,jjW-.04,jjH-.03,.07,jjOptions.leaf||'wood',0);});}
// ---- Interior walkable staircases, floor slabs with stairwell cutouts, and cultural room furnishings ----
function jjIntSlab(jjX0,jjX1,jjZ0,jjZ1,jjY,jjThick,jjMat,jjHole){const t=jjThick||.18,ym=jjY-t/2,m=jjMat||'ochre';if(!jjHole){jjBox((jjX0+jjX1)/2,ym,(jjZ0+jjZ1)/2,jjX1-jjX0,t,jjZ1-jjZ0,m);return;}
 const hx0=Math.max(jjX0,jjHole[0]),hx1=Math.min(jjX1,jjHole[1]),hz0=Math.max(jjZ0,jjHole[2]),hz1=Math.min(jjZ1,jjHole[3]);
 if(hx1<=hx0+.05||hz1<=hz0+.05){jjBox((jjX0+jjX1)/2,ym,(jjZ0+jjZ1)/2,jjX1-jjX0,t,jjZ1-jjZ0,m);return;}
 if(hz0-jjZ0>.06)jjBox((jjX0+jjX1)/2,ym,(jjZ0+hz0)/2,jjX1-jjX0,t,hz0-jjZ0,m);
 if(jjZ1-hz1>.06)jjBox((jjX0+jjX1)/2,ym,(hz1+jjZ1)/2,jjX1-jjX0,t,jjZ1-hz1,m);
 if(hx0-jjX0>.06)jjBox((jjX0+hx0)/2,ym,(hz0+hz1)/2,hx0-jjX0,t,hz1-hz0,m);
 if(jjX1-hx1>.06)jjBox((hx1+jjX1)/2,ym,(hz0+hz1)/2,jjX1-hx1,t,hz1-hz0,m);}
// Straight interior stair climbing from y0 at (x, z0) to y1 at (x, z1) (along Z) or along X when alongX=true
function jjIntStair(jjA0,jjA1,jjFixed,jjW,jjY0,jjY1,jjAlongX,jjMat){const rise=jjY1-jjY0;if(rise<=.15)return;const run=Math.abs(jjA1-jjA0),dir=jjA1>=jjA0?1:-1,n=Math.max(4,Math.ceil(rise/.21)),sh=rise/n,sd=run/n,m=jjMat||'wood';
 for(let i=0;i<n;i++){const a=jjA0+dir*sd*(i+.5),yt=jjY0+sh*(i+1),hh=Math.min(yt-jjY0,.26);
  if(jjAlongX)jjBox(a,yt-hh/2,jjFixed,sd+.03,hh,jjW,m);else jjBox(jjFixed,yt-hh/2,a,jjW,hh,sd+.03,m);}
 // Stringer beam & low safety rail on open side
 if(jjAlongX)jjBeam([jjA0,jjY0+.1,jjFixed],[jjA1,jjY1-.08,jjFixed],.07,'wood');else jjBeam([jjFixed,jjY0+.1,jjA0],[jjFixed,jjY1-.08,jjA1],.07,'wood');}
function jjIntWallWithOpening(jjA0,jjA1,jjFixed,jjY0,jjY1,jjT,jjAlongX,jjMat,jjOpenings){const m=jjMat||'brick',ops=(jjOpenings||[]).slice().sort((a,b)=>a[0]-b[0]);
 if(!ops.length){const L=jjA1-jjA0,c=(jjA0+jjA1)/2;if(L>.04){if(jjAlongX)jjBox(c,(jjY0+jjY1)/2,jjFixed,L,jjY1-jjY0,jjT,m);else jjBox(jjFixed,(jjY0+jjY1)/2,c,jjT,jjY1-jjY0,L,m);}return;}
 // Vertical slices between openings + lintels/sills over openings
 let cur=jjA0;for(const op of ops){const oa0=Math.max(jjA0,op[0]),oa1=Math.min(jjA1,op[1]),oy0=Math.max(jjY0,op[2]),oy1=Math.min(jjY1,op[3]);
  if(oa0-cur>.04){const L=oa0-cur,c=(cur+oa0)/2;if(jjAlongX)jjBox(c,(jjY0+jjY1)/2,jjFixed,L,jjY1-jjY0,jjT,m);else jjBox(jjFixed,(jjY0+jjY1)/2,c,jjT,jjY1-jjY0,L,m);}
  if(oa1-oa0>.04){const L=oa1-oa0,c=(oa0+oa1)/2;
   if(oy0-jjY0>.04){if(jjAlongX)jjBox(c,(jjY0+oy0)/2,jjFixed,L,oy0-jjY0,jjT,m);else jjBox(jjFixed,(jjY0+oy0)/2,c,jjT,oy0-jjY0,L,m);}
   if(jjY1-oy1>.04){if(jjAlongX)jjBox(c,(oy1+jjY1)/2,jjFixed,L,jjY1-oy1,jjT,m);else jjBox(jjFixed,(oy1+jjY1)/2,c,jjT,jjY1-oy1,L,m);}}
  cur=Math.max(cur,oa1);}
 if(jjA1-cur>.04){const L=jjA1-cur,c=(cur+jjA1)/2;if(jjAlongX)jjBox(c,(jjY0+jjY1)/2,jjFixed,L,jjY1-jjY0,jjT,m);else jjBox(jjFixed,(jjY0+jjY1)/2,c,jjT,jjY1-jjY0,L,m);}}

// ---- Articulated PBR Domestic Furniture & Logical Household Zones ----
// Woven rope & turned-timber cot (charpoy, ~1.02 x 1.88 m) with mattress, brocade quilt & cylindrical bolster
function jjBedCharpoy(jjX,jjY,jjZ,jjRy,jjSeed){const w=1.00,d=1.84,s=(jjSeed|0);
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  for(const sx of [-1,1])for(const sz of [-1,1]){
   jjCylinder(jjX+sx*(w/2-.05),jjY+.29,jjZ+sz*(d/2-.05),.046,.58,'woodCarved',undefined,12);
   jjCylinder(jjX+sx*(w/2-.05),jjY+.60,jjZ+sz*(d/2-.05),.052,.05,'gold',undefined,12);
  }
  for(const sx of [-1,1])jjBox(jjX+sx*(w/2-.05),jjY+.32,jjZ,.06,.08,d-.1,'wood');
  for(const sz of [-1,1])jjBox(jjX,jjY+.32,jjZ+sz*(d/2-.05),w-.1,.08,.06,'wood');
  jjBox(jjX,jjY+.36,jjZ,w-.1,.09,d-.12,'clothWarm');
  jjBox(jjX,jjY+.41,jjZ-.56,w-.16,.04,.46,'cream');
  jjBox(jjX,jjY+.42,jjZ+.26,w-.06,.07,d*.58,s%2===0?'brocade':'carpetA');
  jjBeam([jjX-w*.38,jjY+.48,jjZ-.64],[jjX+w*.38,jjY+.48,jjZ-.64],.105,s%2===0?'clothWarm':'brocade',undefined,16);
 });}
// Carved teak/marquetry bedstead (palang, single 1.08 x 1.92 m or double 1.32 x 1.98 m, optional 4-poster canopy)
function jjBedTeak(jjX,jjY,jjZ,jjRy,jjMode,jjSeed){const single=jjMode==='single',canopy=jjMode===true||jjMode==='canopy';
 const w=single?1.08:1.30,d=single?1.90:1.98,s=(jjSeed|0);
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  const ph=canopy?2.04:.56;
  for(const sx of [-1,1])for(const sz of [-1,1]){
   jjCylinder(jjX+sx*(w/2-.05),jjY+ph/2,jjZ+sz*(d/2-.05),.052,ph,'woodCarved',undefined,12);
   jjCylinder(jjX+sx*(w/2-.05),jjY+.04,jjZ+sz*(d/2-.05),.064,.08,'gold',undefined,12);
  }
  jjBox(jjX,jjY+.26,jjZ,w,.22,d,'woodCarved');
  // Carved headboard + brass studs + low footboard
  jjBox(jjX,jjY+.62,jjZ-d/2+.05,w,.56,.07,'woodCarved');jjBox(jjX,jjY+.93,jjZ-d/2+.05,w*.68,.12,.08,'woodCarved');
  for(const bx of [-w*.28,0,w*.28])jjBox(jjX+bx,jjY+.68,jjZ-d/2+.09,.06,.06,.03,'gold');
  jjBox(jjX,jjY+.42,jjZ+d/2-.04,w,.24,.06,'woodCarved');
  // Mattress, sheet, silk coverlet & bolsters
  jjBox(jjX,jjY+.42,jjZ,w-.08,.14,d-.12,'cream');
  jjBox(jjX,jjY+.50,jjZ+.26,w-.04,.08,d*.60,s%2===0?'brocade':'clothWarm');
  jjBeam([jjX-w*.40,jjY+.54,jjZ-d/2+.26],[jjX+w*.40,jjY+.54,jjZ-d/2+.26],.11,'brocade',undefined,16);
  for(const sx of [-1,1])jjCylinder(jjX+sx*(w*.41),jjY+.54,jjZ-d/2+.26,.112,.03,'gold',undefined,12);
  if(canopy){
   jjBox(jjX,jjY+ph+.05,jjZ,w+.08,.10,d+.08,'woodCarved');
   jjBox(jjX,jjY+ph+.11,jjZ,w-.04,.04,d-.04,'clothWarm');
   for(const sz of [-1,1])jjBox(jjX,jjY+ph-.09,jjZ+sz*(d/2+.02),w+.06,.20,.03,'brocade');
   for(const sx of [-1,1])jjBox(jjX+sx*(w/2+.02),jjY+ph-.09,jjZ,.03,.20,d+.06,'brocade');
  }
 });}
// Clay/brick chulha cooking stove with glowing coals, cooking pot & matka water jars on stand (~1.24 x 0.68 m)
function jjKitchenHearth(jjX,jjY,jjZ,jjRy){
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjBox(jjX,jjY+.05,jjZ,1.22,.10,.66,'brickDeep');
  jjBox(jjX-.24,jjY+.24,jjZ-.02,.68,.30,.52,'ochre');
  jjBox(jjX-.24,jjY+.19,jjZ+.22,.26,.20,.08,'brickDark');jjBox(jjX-.24,jjY+.14,jjZ+.18,.20,.07,.14,'glow');
  jjCylinder(jjX-.36,jjY+.47,jjZ-.02,.14,.18,'vessel',undefined,16);jjCylinder(jjX-.36,jjY+.57,jjZ-.02,.15,.03,'gold',undefined,16);
  jjCylinder(jjX-.10,jjY+.44,jjZ-.02,.11,.13,'iron',undefined,12);
  // Wooden matka water-jar stand on right
  jjBox(jjX+.36,jjY+.22,jjZ,.44,.34,.46,'wood');
  for(const dx of [-.11,.11]){
   jjPut('jj_matka_vessel',JJGEO.sphere,JMAT.vessel,jjX+.36+dx,jjY+.53,jjZ,.12,.15,.12);
   jjCylinder(jjX+.36+dx,jjY+.68,jjZ,.06,.05,'vessel',undefined,12);
  }
  jjCylinder(jjX+.36,jjY+.72,jjZ-.11,.05,.04,'gold',undefined,12);
 });}
// Low carved chowki meal table + brass thalis + two woven mora stools (~1.26 x 0.72 m)
function jjMealLowTable(jjX,jjY,jjZ,jjRy){
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjBox(jjX,jjY+.17,jjZ,.74,.32,.56,'woodCarved');jjBox(jjX,jjY+.34,jjZ,.78,.04,.60,'marble');
  for(const dx of [-.18,.18])jjCylinder(jjX+dx,jjY+.37,jjZ,.11,.02,'gold',undefined,12);
  jjCylinder(jjX,jjY+.44,jjZ-.10,.06,.14,'vessel',undefined,12);
  for(const sx of [-.52,.52]){
   jjCylinder(jjX+sx,jjY+.14,jjZ,.16,.26,'clothWarm',undefined,12);
   jjCylinder(jjX+sx,jjY+.27,jjZ,.17,.03,'wood',undefined,12);
  }
 });}
// Upholstered takht sitting divan (~0.84 x jjLen)
function jjTakhtDivan(jjX,jjY,jjZ,jjRy,jjLen,jjSeed){const L=jjLen||1.68,s=(jjSeed|0);
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjBox(jjX,jjY+.19,jjZ,.82,.34,L,'woodCarved');
  jjBox(jjX,jjY+.40,jjZ,.76,.10,L-.06,s%2===0?'clothWarm':'brocade');
  jjBox(jjX-.32,jjY+.58,jjZ,.12,.28,L-.10,'brocade');
  for(const sz of [-1,1])jjBeam([jjX-.24,jjY+.50,jjZ+sz*(L/2-.16)],[jjX+.28,jjY+.50,jjZ+sz*(L/2-.16)],.09,'clothWarm',undefined,12);
 });}
// Tall carved wooden almirah wardrobe or bookshelf (~0.84 x 1.78 x 0.42 m)
function jjAlmirah(jjX,jjY,jjZ,jjRy,jjBooks){
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  jjBox(jjX,jjY+.89,jjZ,.84,1.78,.40,'woodCarved');jjBox(jjX,jjY+1.81,jjZ,.90,.07,.46,'woodCarved');
  if(jjBooks){
   jjBox(jjX,jjY+.92,jjZ+.18,.72,1.52,.08,'books');
  }else{
   for(const sx of [-.19,.19]){jjBox(jjX+sx,jjY+.90,jjZ+.20,.34,1.54,.03,'wood');jjBox(jjX+sx*.35,jjY+.92,jjZ+.22,.03,.12,.03,'gold');}
  }
 });}
// Carved timber jali privacy screen to zone sleeping alcoves without blocking light (~jjW x jjH x 0.07 m)
function jjJaliScreen(jjX,jjY,jjZ,jjW,jjH,jjRy){
 jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
  for(const sx of [-1,1])jjBox(jjX+sx*(jjW/2-.035),jjY+jjH/2,jjZ,.07,jjH,.07,'woodCarved');
  for(const sy of [.04,jjH-.04])jjBox(jjX,jjY+sy,jjZ,jjW,.07,.07,'woodCarved');
  jjBox(jjX,jjY+.26,jjZ,jjW-.12,.40,.04,'woodCarved');
  const n=Math.max(3,Math.round((jjW-.14)/.18));
  for(let i=1;i<n;i++)jjBox(jjX-(jjW-.14)/2+i*(jjW-.14)/n,jjY+.46+(jjH-.52)/2,jjZ,.025,jjH-.52,.03,'wood');
  for(let k=1;k<4;k++)jjBox(jjX,jjY+.46+k*(jjH-.52)/4,jjZ,jjW-.14,.025,.03,'wood');
 });}

// Cultural Jimjam indoor room furniture with real beds, domestic zones & PBR textures (keeps >= 1.1 m doorway/stair paths clear!)
function jjFurnishRoom(jjX0,jjX1,jjZ0,jjZ1,jjY,jjRole,jjAvoidBox,jjSeed){const w=jjX1-jjX0,d=jjZ1-jjZ0;if(w<1.75||d<1.75)return;
 const cx=(jjX0+jjX1)/2,cz=(jjZ0+jjZ1)/2,s=(jjSeed|0);
 const avoids=[];
 if(jjAvoidBox&&jjAvoidBox.length){if(Array.isArray(jjAvoidBox[0]))for(const b of jjAvoidBox)avoids.push(b);else avoids.push(jjAvoidBox);}
 const placed=[];
 const clear=(x,z,rx,rz,pad)=>{const p=pad===undefined?.22:pad;
  if(x-rx<jjX0+.08||x+rx>jjX1-.08||z-rz<jjZ0+.08||z+rz>jjZ1-.08)return false;
  for(const b of avoids)if(x+rx>b[0]-p&&x-rx<b[1]+p&&z+rz>b[2]-p&&z-rz<b[3]+p)return false;
  for(const b of placed)if(x+rx>b[0]-.16&&x-rx<b[1]+.16&&z+rz>b[2]-.16&&z-rz<b[3]+.16)return false;
  return true;};
 const mark=(x,z,rx,rz)=>placed.push([x-rx,x+rx,z-rz,z+rz]);

 // Central bordered medallion carpet (thin 1.6 cm, 0..1 UV on carpetA/carpetB!)
 const rw=Math.min(2.8,w*.58),rd=Math.min(3.6,d*.58);
 jjBox(cx,jjY+.008,cz,rw,.016,rd,s%2===0?'carpetA':'carpetB');

 const isBedRole=(jjRole==='cell'||jjRole==='poor_bed'||jjRole==='bedroom'||jjRole==='upper'||jjRole==='rich_bed'||jjRole==='cottage_all'||jjRole==='shop_living');
 if(isBedRole){
  const charpoy=(jjRole==='cell'||jjRole==='poor_bed'||jjRole==='cottage_all');
  const canopy=(jjRole==='rich_bed'&&w>=3.4&&d>=3.4);
  const single=(!charpoy&&(w<3.0||d<3.0));
  const bw=charpoy?1.02:(single?1.10:1.32),bd=charpoy?1.86:(single?1.92:2.00);
  // Try all 8 wall-corner bed placements (both N-S and E-W) so every room gets a real 3D bed!
  const cands=[
   [jjX0+bw/2+.12,jjZ0+bd/2+.12,0,bw/2,bd/2],[jjX1-bw/2-.12,jjZ0+bd/2+.12,0,bw/2,bd/2],
   [jjX0+bw/2+.12,jjZ1-bd/2-.12,Math.PI,bw/2,bd/2],[jjX1-bw/2-.12,jjZ1-bd/2-.12,Math.PI,bw/2,bd/2],
   [jjX0+bd/2+.12,jjZ0+bw/2+.12,Math.PI/2,bd/2,bw/2],[jjX0+bd/2+.12,jjZ1-bw/2-.12,Math.PI/2,bd/2,bw/2],
   [jjX1-bd/2-.12,jjZ0+bw/2+.12,-Math.PI/2,bd/2,bw/2],[jjX1-bd/2-.12,jjZ1-bw/2-.12,-Math.PI/2,bd/2,bw/2]
  ];
  let bedCount=0,maxBeds=(w>=4.6&&d>=3.6&&jjRole!=='cell'&&jjRole!=='cottage_all'&&jjRole!=='shop_living')?2:1;
  let firstBed=null;
  for(const [bx,bz,bry,rx,rz] of cands){
   if(clear(bx,bz,rx,rz,.18)){
    if(charpoy)jjBedCharpoy(bx,jjY,bz,bry,s+bedCount);
    else jjBedTeak(bx,jjY,bz,bry,canopy?'canopy':(single?'single':'double'),s+bedCount);
    mark(bx,bz,rx+.12,rz+.12);
    if(!firstBed)firstBed=[bx,bz,rx,rz];
    bedCount++;
    if(bedCount>=maxBeds)break;
   }
  }
  // Live-in multi-floor shop apartment ('shop_living'): jali privacy screen + kitchenette hearth + low meal table & stools!
  if(jjRole==='shop_living'){
   if(firstBed&&w>=4.8){
    const sgn=firstBed[0]<cx?1:-1,jx=firstBed[0]+sgn*(firstBed[2]+.16),jz=firstBed[1];
    if(clear(jx,jz,.06,.78,.08)){jjJaliScreen(jx,jjY,jz,1.52,1.82,Math.PI/2);mark(jx,jz,.08,.80);}
   }
   for(const [hx,hz,hry,rx,rz] of [[jjX1-.72,jjZ0+.44,0,.64,.36],[jjX0+.72,jjZ0+.44,0,.64,.36],[jjX1-.44,jjZ1-.76,-Math.PI/2,.36,.64],[jjX0+.44,jjZ1-.76,Math.PI/2,.36,.64]]){
    if(clear(hx,hz,rx,rz,.16)){jjKitchenHearth(hx,jjY,hz,hry);mark(hx,hz,rx,rz);break;}
   }
   for(const [mx,mz] of [[cx+.35,cz+.20],[cx-.35,cz+.20],[cx,cz]]){
    if(clear(mx,mz,.64,.34,.16)){jjMealLowTable(mx,jjY,mz,0);mark(mx,mz,.64,.34);break;}
   }
  }
  // If cottage_all (one-room home), also place compact hearth!
  if(jjRole==='cottage_all'){
   for(const [hx,hz,hry,rx,rz] of [[jjX1-.70,jjZ1-.42,Math.PI,.62,.34],[jjX0+.70,jjZ1-.42,Math.PI,.62,.34],[jjX1-.42,cz,-Math.PI/2,.34,.62]]){
    if(clear(hx,hz,rx,rz,.16)){jjKitchenHearth(hx,jjY,hz,hry);mark(hx,hz,rx,rz);break;}
   }
  }
  // Wardrobe (almirah) or brass-bound chest
  for(const [ax,az,ary,rx,rz] of [[jjX1-.48,jjZ0+.32,0,.44,.22],[jjX0+.48,jjZ0+.32,0,.44,.22],[jjX1-.32,cz,-Math.PI/2,.22,.44],[jjX0+.32,cz,Math.PI/2,.22,.44]]){
   if(clear(ax,az,rx,rz,.16)){
    if(charpoy){jjBox(ax,jjY+.26,az,.78,.50,.44,'woodCarved',undefined,ary);jjBox(ax,jjY+.52,az,.82,.04,.48,'gold',undefined,ary);}
    else jjAlmirah(ax,jjY,az,ary,jjRole==='rich_bed'||s%3===0);
    mark(ax,az,rx,rz);break;
   }
  }
  // Bedside / tea table with vessel ewer
  if(w>=2.7&&d>=2.7){
   for(const [tx,tz] of [[cx,cz],[jjX1-.55,jjZ1-.55],[jjX0+.55,jjZ1-.55]]){
    if(clear(tx,tz,.40,.32,.16)){jjBox(tx,jjY+.21,tz,.72,.40,.54,'woodCarved');jjBox(tx,jjY+.42,tz,.76,.04,.58,'marble');jjCylinder(tx-.12,jjY+.55,tz,.08,.22,'gold',undefined,12);jjCylinder(tx+.16,jjY+.50,tz,.07,.12,'vessel',undefined,12);mark(tx,tz,.40,.32);break;}
   }
  }
 }else if(jjRole==='work'||jjRole==='shop_back'){
  // Worktable, storage shelves with glazed vessels & brass-strapped crates
  if(clear(cx,jjZ0+.36,Math.min(1.2,w*.38),.28,.16)){const sw=Math.min(2.3,w-.6);jjBox(cx,jjY+.95,jjZ0+.28,sw,1.88,.34,'woodCarved');for(const sy of [.48,.96,1.44]){jjBox(cx,jjY+sy,jjZ0+.30,sw-.08,.05,.32,'marble');for(let k=-1;k<=1;k++)jjCylinder(cx+k*(sw*.26),jjY+sy+.14,jjZ0+.30,.095,.24,k===0?'gold':'vessel',undefined,12);}mark(cx,jjZ0+.36,sw/2,.28);}
  if(clear(jjX0+.62,cz,.50,.40,.16)){jjBox(jjX0+.62,jjY+.38,cz,.90,.74,.66,'wood');jjBox(jjX0+.62,jjY+.76,cz,.96,.05,.72,'marble');jjCylinder(jjX0+.55,jjY+.90,cz,.10,.24,'gold',undefined,12);mark(jjX0+.62,cz,.50,.40);}
  if(clear(jjX1-.45,jjZ1-.52,.36,.36,.16)){jjBox(jjX1-.45,jjY+.28,jjZ1-.52,.62,.54,.54,'wood');jjCylinder(jjX1-.45,jjY+.28,jjZ0+.72,.24,.54,'vessel',undefined,12);mark(jjX1-.45,jjZ1-.52,.36,.36);}
 }else{
  // Domestic Ground Living + Hearth & Cooking Zone ('living' / 'kitchen_living')
  for(const [hx,hz,hry,rx,rz] of [[jjX1-.72,jjZ0+.44,0,.64,.36],[jjX0+.72,jjZ0+.44,0,.64,.36],[jjX1-.44,jjZ0+.74,-Math.PI/2,.36,.64],[jjX0+.44,jjZ0+.74,Math.PI/2,.36,.64]]){
   if(clear(hx,hz,rx,rz,.18)){jjKitchenHearth(hx,jjY,hz,hry);mark(hx,hz,rx,rz);break;}
  }
  const dl=Math.min(1.82,d-.9);
  for(const [dx,dz,dry,rx,rz] of [[jjX0+.50,cz,0,.44,dl/2],[jjX1-.50,cz,Math.PI,.44,dl/2],[cx,jjZ0+.50,-Math.PI/2,dl/2,.44]]){
   if(dl>=1.25&&clear(dx,dz,rx,rz,.18)){jjTakhtDivan(dx,jjY,dz,dry,dl,s);mark(dx,dz,rx,rz);break;}
  }
  if(w>=3.1&&d>=3.0){
   for(const [mx,mz] of [[cx+.22,cz+.25],[cx-.22,cz-.25],[cx,cz]]){
    if(clear(mx,mz,.64,.34,.18)){jjMealLowTable(mx,jjY,mz,0);mark(mx,mz,.64,.34);break;}
   }
  }
  for(const [ax,az,ary,rx,rz] of [[jjX1-.46,jjZ1-.34,Math.PI,.44,.22],[jjX0+.46,jjZ1-.34,Math.PI,.44,.22],[jjX1-.34,cz+.6,-Math.PI/2,.22,.44]]){
   if(clear(ax,az,rx,rz,.18)){jjAlmirah(ax,jjY,az,ary,s%2===0);mark(ax,az,rx,rz);break;}
  }
 }
 // Warm glowing brass oil lamp fixture suspended from room ceiling
 jjCylinder(cx,jjY+2.95,cz,.025,.9,'gold',undefined,8);jjBox(cx,jjY+2.35,cz,.18,.24,.18,'glow');jjBox(cx,jjY+2.5,cz,.26,.06,.26,'gold');jjRegFixture(cx,jjY+2.25,cz,'lantern',1.15,8.5);}
function jjCrenel(jjX,jjY,jjZ,jjW,jjD,jjH,jjOptions){jjOptions=jjOptions||{};jjBox(jjX,jjY+jjH*.28,jjZ,jjW,jjH*.56,jjD,'brick');const jjN=Math.max(2,Math.round(jjW/1.1));for(let jjI=0;jjI<jjN;jjI+=2)jjBox(jjX-jjW/2+jjW*(jjI+.5)/jjN,jjY+jjH*.78,jjZ,jjW/jjN*.74,jjH*.44,jjD+.08,'brickYellow');}
function jjCornice(jjX,jjY,jjZ,jjW,jjD,jjRy,jjOptions){jjOptions=jjOptions||{};jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{for(let jjI=0;jjI<3;jjI++)jjBox(jjX,jjY+jjI*.34,jjZ,jjW+jjI*.22,.3,jjD+jjI*.22,jjI===1?'brickYellow':'brick');jjBox(jjX,jjY+1.05,jjZ,jjW+.8,.32,jjD+.8,'marble');});}
function jjRoundPlaza(jjX,jjY,jjZ,jjR,jjOptions){jjOptions=jjOptions||{};const jjRaised=jjOptions.raised?1:0;if(jjRaised){jjCylinder(jjX,jjY+.32,jjZ,jjR*1.04,.64,'brickDeep',undefined,32);jjCylinder(jjX,jjY+.72,jjZ,jjR,.22,'brickYellow',undefined,32);}const jjFloorGeo=new THREE.CylinderGeometry(1,1,.14,64);jjPut('jj_round_plaza_floor',jjFloorGeo,JMAT[jjOptions.inlay?'sunray':'marble'],jjX,jjY+.84+jjRaised*.0,jjZ,jjR,.14,jjR);jjCylinder(jjX,jjY+.99,jjZ,jjR*.17,.14,'gold',undefined,32);}
function jjSock(jjType,jjX,jjY,jjZ,jjRy,jjO){if(JJ.frame){const jjV=new THREE.Vector3(jjX,jjY,jjZ).applyMatrix4(JJ.frame),jjA=new THREE.Vector3(1,0,0).transformDirection(JJ.frame);return sock(jjType,jjV.x,jjV.y,jjV.z,(jjRy||0)+Math.atan2(-jjA.z,jjA.x),jjO||{});}return sock(jjType,jjX,jjY,jjZ,jjRy||0,jjO||{});}
function jjAwning(jjX,jjY,jjZ,jjRy,jjOptions){return jjSock('awning',jjX,jjY,jjZ,jjRy,jjOptions);}
function jjBanner(jjX,jjY,jjZ,jjRy,jjOptions){return jjSock('banner',jjX,jjY,jjZ,jjRy,jjOptions);}

// Socket-host adapter for the unchanged core/sockets fragments (37 + 80).
function jjSockCount(jjGeo){const jjT=tcur();if(jjT){jjT.meshes++;jjT.tris+=triOf(jjGeo);}}
function jjSockMatrix(jjX,jjY,jjZ,jjRy){return globalThis.CM.clone().multiply(new THREE.Matrix4().compose(new THREE.Vector3(jjX,jjY,jjZ),qEuler(0,jjRy||0,0),new THREE.Vector3(1,1,1)));}
function jjSockMeshGroup(){const jjG=new THREE.Group();jjG.matrixAutoUpdate=false;jjG.matrix.copy(globalThis.CM);jjG.matrixWorldNeedsUpdate=true;JJ.scene.add(jjG);return jjG;}
function jjSockFam(jjItem){return(jjItem==='wood'||jjItem==='plank')?'timber':((jjItem==='iron'||jjItem==='rust')?'cityRust':'canvas');}
function jjSockBox(jjItem,jjX,jjY,jjZ,jjW,jjH,jjD,jjColorValue){const jjM=jjSockMatrix(jjX,jjY,jjZ,0),jjP=new THREE.Vector3(),jjQ=new THREE.Quaternion(),jjS=new THREE.Vector3();jjM.decompose(jjP,jjQ,jjS);const jjMat=MAT[jjItem]||JMAT.brick;if(!jjMat.userData.fam)jjMat.userData.fam=jjSockFam(jjItem);const jjName='jj_sock_box_'+jjItem;if(!KIT.defs[jjName])kdef(jjName,JJGEO.box,jjMat);const jjCol=jjColorValue===undefined?null:(jjColorValue&&jjColorValue.isColor?jjColorValue:jjColor(jjColorValue));kput(jjName,[jjP.x,jjP.y,jjP.z],jjQ,[jjW*jjS.x,jjH*jjS.y,jjD*jjS.z],jjCol);}
function jjSockBeam(jjItem,jjA,jjB,jjR,jjColorValue,jjCyl,jjSegments){const jjGeo=new THREE.CylinderGeometry(1,1,1,jjSegments||8),jjA0=new THREE.Vector3(...jjA),jjB0=new THREE.Vector3(...jjB),jjD=jjB0.clone().sub(jjA0),jjLen=jjD.length(),jjQ=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),jjD.normalize()),jjM=new THREE.Matrix4().compose(jjA0.add(jjB0).multiplyScalar(.5),jjQ,new THREE.Vector3(jjR,jjLen,jjR));jjM.premultiply(globalThis.CM);const jjP=new THREE.Vector3(),jjR0=new THREE.Quaternion(),jjS=new THREE.Vector3();jjM.decompose(jjP,jjR0,jjS);const jjMat=MAT[jjItem]||JMAT.brick;if(!jjMat.userData.fam)jjMat.userData.fam=jjSockFam(jjItem);const jjName='jj_sock_beam_'+jjItem;if(!KIT.defs[jjName])kdef(jjName,jjGeo,jjMat);kput(jjName,[jjP.x,jjP.y,jjP.z],jjR0,[jjS.x,jjS.y,jjS.z],jjColorValue&&jjColorValue.isColor?jjColorValue:jjColorValue===undefined?null:jjColor(jjColorValue));}
function jjSockQuad(jjItem,jjX,jjY,jjZ,jjW,jjH,jjColorValue,jjRy){const jjG=jjSockMeshGroup(),jjMat=(MAT[jjItem]||JMAT.canvas).clone();jjMat.userData={fam:jjSockFam(jjItem)};if(jjColorValue!==undefined)jjMat.color=jjColorValue&&jjColorValue.isColor?jjColorValue:jjColor(jjColorValue);const jjM=new THREE.Mesh(new THREE.PlaneGeometry(jjW,jjH),jjMat);jjM.position.set(jjX,jjY,jjZ);jjM.rotation.y=jjRy||0;jjG.add(jjM);jjSockCount(jjM.geometry);}
function jjSockPlane4(jjItem,jjA,jjB,jjC,jjD,jjThickness,jjColorValue){const jjGeo=new THREE.BufferGeometry(),jjPts=[...jjA,...jjC,...jjB,...jjB,...jjC,...jjD];jjGeo.setAttribute('position',new THREE.Float32BufferAttribute(jjPts,3));jjGeo.setAttribute('uv',new THREE.Float32BufferAttribute([0,0,0,1,1,0,1,0,0,1,1,1],2));jjGeo.computeVertexNormals();const jjMat=(MAT[jjItem]||JMAT.canvas).clone();jjMat.userData={fam:jjSockFam(jjItem)};if(jjColorValue!==undefined)jjMat.color=jjColorValue&&jjColorValue.isColor?jjColorValue:jjColor(jjColorValue);const jjG=jjSockMeshGroup();const jjM=new THREE.Mesh(jjGeo,jjMat);jjG.add(jjM);jjSockCount(jjGeo);}
function jjSockDecal(jjKey,jjX,jjY,jjZ,jjW,jjH,jjRy){jjSockQuad(jjKey,jjX,jjY,jjZ+.02,jjW,jjH,undefined,jjRy);}
function jjSockPoly(jjItem,jjPoints,jjColorValue,jjDouble){const jjShape=new THREE.Shape();jjPoints.forEach((jjP,jjI)=>{if(jjI===0)jjShape.moveTo(jjP[0],jjP[1]);else jjShape.lineTo(jjP[0],jjP[1]);});jjShape.closePath();const jjGeo=new THREE.ShapeGeometry(jjShape),jjMat=(MAT[jjItem]||JMAT.canvas).clone();jjMat.userData={fam:jjSockFam(jjItem)};jjMat.side=jjDouble?THREE.DoubleSide:THREE.FrontSide;if(jjColorValue!==undefined)jjMat.color=jjColorValue&&jjColorValue.isColor?jjColorValue:jjColor(jjColorValue);const jjG=jjSockMeshGroup(),jjM=new THREE.Mesh(jjGeo,jjMat);jjM.position.z=.03;jjG.add(jjM);jjSockCount(jjGeo);}
globalThis.CM=new THREE.Matrix4();globalThis.CMS=[globalThis.CM];globalThis.TILE={};
globalThis.TF=(jjX,jjY,jjZ,jjRy)=>new THREE.Matrix4().compose(new THREE.Vector3(jjX,jjY,jjZ),qEuler(0,jjRy||0,0),new THREE.Vector3(1,1,1));
globalThis.jc=(jjHex,jjAmount)=>jjColor(jjHex,jjAmount);
globalThis.pick=jjArray=>jjArray[(rng()*jjArray.length)|0];
globalThis.P=jjName=>{const jjColors={cloth:0xb9a27a,tarp:0x736b58,wood:0x594632,iron:0x50453b,rust:0x704435,plank:0x705339};return jjColor(jjColors[jjName]||JPAL.canvasCream);};
globalThis.box=jjSockBox;globalThis.beam=jjSockBeam;globalThis.quad=jjSockQuad;globalThis.plane4=jjSockPlane4;globalThis.decal=jjSockDecal;globalThis.poly=jjSockPoly;globalThis.W=jjSockBox;

function buildJjHelperGallery(jjG,jjO){reseed(9100+(jjO.v|0));
 jjWall(-39,0,-26,23,8,1.6,0,{band:true});jjDoor(-44,0,-25.12,2.3,4.3,0,{mat:'dark'});jjWindow(-35,4.8,-25.05,2.2,2.6,0,{shutter:true});jjAwning(-44,5.2,-24.9,0,{w:3.1,d:1.25,drop:.45,h:2.3});jjBanner(-33,7.1,-24.9,0,{w:1.05,h:3.6});jjCrenel(-39,8.5,-26,23,1.9,1.3,{});
 jjArcade(-5,0,-26,3,5.1,7.6,0,{depth:1.1,r:.42});
 jjPlinth(22,0,-26,9.3,1.1,9.3,0,{mat:'brickDeep',band:true});jjDome(22,1.1,-26,4.4,{kind:'gold',shape:'hemi'});
 jjPlinth(35,0,-26,9.3,1.1,9.3,0,{mat:'brickDeep',band:true});jjDome(35,1.1,-26,4.4,{kind:'slate',shape:'onion'});
 jjPlinth(48,0,-26,9.3,1.1,9.3,0,{mat:'brickDeep',band:true});jjDome(48,1.1,-26,4.4,{kind:'terracotta',shape:'ribbed'});
 jjSpire(-41,0,-3,2.35,2,{kind:'gold'});jjSpire(-25,0,-3,2.35,3,{kind:'slate'});jjSpire(-6,0,-3,2.35,5,{kind:'gold'});
 jjChimneyStack(13,0,-4,{n:4,h:2.8,patterns:['spiral','chevron','diamond','fleur'],relief:true});jjTurret(28,0,-4,2.25,8.2,{kind:'terracotta',pattern:'ogee'});
 jjRoundPlaza(43,0,4,9.2,{raised:true,inlay:true});jjStairs(43,.02,14.2,7.5,5.8,1.5,4,0,{mat:'marble'});
 const jjPatterns=['spiral','chevron','diamond','ogee','fleur','tracery'];for(let jjI=0;jjI<jjPatterns.length;jjI++){const jjX=-31+jjI*12;for(let jjR=0;jjR<2;jjR++)jjBrickShaft(jjX+(jjR?2.8:0),0,39,1.0,7.2,{pattern:jjPatterns[jjI],section:jjI%2?'octagon':'round',relief:jjR===1,cap:jjI%3===0?'crenel':jjI%3===1?'star':'corbel'});}
 jjWall(-54,0,8,6.2,7,2.2,0,{band:true});jjPorthole(-54,3.4,9.14,0,1.15);jjCornice(-54,6.75,8,5.6,2.4,0,{});}
JJ.def({key:'jj_helper_gallery',name:'Jimjam helper gallery',family:'architecture',row:'Helper gallery',w:110,d:60,r:84,h:34,cls:'building',tags:{type:['infrastructure','civic'],wealth:'civic',lit:false,role:'landmark'},build:buildJjHelperGallery});
