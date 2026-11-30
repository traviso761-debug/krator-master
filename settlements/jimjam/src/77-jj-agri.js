// Jimjam agriculture and storage: field, two farmhouses, granary, windmill, two warehouses.
// Seeds 9600-9699. Top-level prefixes: jjAgri…, buildJjAgri…. Farm buildings are plain brick and
// plaster (no gold, no patterned shafts); the granary and windmill are civic works with a little marble.
// Uses jjMilTower / jjMilArchRingGeo from 76-jj-military.js (same author, earlier in the build order).
// Plants are never drawn: the field and farmhouses publish PLANTING SPOTS (local [x,y,z] points) on
// their def (JJ.defs[key].plantingSpots) and in JJ_AGRI_PLANTING[key].

JMAT.jjAgriSoil=new THREE.MeshStandardMaterial({color:jjColor(0x5f4431),roughness:1});
JMAT.jjAgriEarth=new THREE.MeshStandardMaterial({color:jjColor(0xb69a78),roughness:1});
JMAT.jjAgriCrateWood=new THREE.MeshStandardMaterial({color:jjColor(0xa07c56),roughness:.85});
JMAT.jjAgriStone=new THREE.MeshStandardMaterial({color:jjColor(0xbdb2a2),roughness:.95});
const JJ_AGRI_MUD=jjColor(0xb8a090),JJ_AGRI_PLANTING={},JJ_AGRI_GEO={};

// ---- props and small pieces -----------------------------------------------------------------------
function jjAgriCrate(jjX,jjY,jjZ,jjS,jjRy){jjBox(jjX,jjY+jjS/2,jjZ,jjS,jjS,jjS,'jjAgriCrateWood',undefined,jjRy);jjBox(jjX,jjY+jjS/2,jjZ,jjS+.04,jjS*.16,jjS+.04,'wood',undefined,jjRy);}
function jjAgriSack(jjX,jjY,jjZ,jjS){jjPut('jjAgri_sack',JJGEO.sphere,JMAT.canvas,jjX,jjY+jjS*.32,jjZ,jjS*.42,jjS*.34,jjS*.36,jjColor(0xd8c49a));}
function jjAgriBarrel(jjX,jjY,jjZ){jjCylinder(jjX,jjY+.45,jjZ,.38,.9,'wood');for(const jjF of [.18,.72])jjCylinder(jjX,jjY+jjF,jjZ,.395,.06,'iron');}
function jjAgriGoods(jjX,jjZ,jjN,jjSpread){for(let jjI=0;jjI<jjN;jjI++){const jjA=rr(0,TAU),jjD=rr(0,jjSpread),jjXx=jjX+Math.cos(jjA)*jjD,jjZz=jjZ+Math.sin(jjA)*jjD,jjK=rng();
 if(jjK<.4){const jjS=rr(.7,1.1);jjAgriCrate(jjXx,0,jjZz,jjS,rr(-.3,.3));if(rng()<.4)jjAgriCrate(jjXx,jjS,jjZz,jjS*.8,rr(-.3,.3));}else if(jjK<.75)jjAgriSack(jjXx,0,jjZz,rr(.75,1));else jjAgriBarrel(jjXx,0,jjZz);}}
function jjAgriMudWall(jjX,jjZ,jjL,jjH,jjT,jjRy){jjWithYaw(jjX,0,jjZ,jjRy,()=>{jjBox(jjX,jjH/2,jjZ,jjL,jjH,jjT,'brickYellow',JJ_AGRI_MUD);jjBox(jjX,jjH+.06,jjZ,jjL+.08,.14,jjT+.1,'ochre',jjColor(0xe0cdb5));});}
function jjAgriFence(jjX,jjZ,jjL,jjRy){jjWithYaw(jjX,0,jjZ,jjRy,()=>{const jjN=Math.max(1,Math.round(jjL/1.6));for(let jjI=0;jjI<=jjN;jjI++)jjBox(jjX-jjL/2+jjI*jjL/jjN,.65,jjZ,.14,1.3,.14,'wood');for(const jjY of [.55,1.1])jjBox(jjX,jjY,jjZ,jjL,.09,.07,'wood');});}
function jjAgriSqWindow(jjX,jjY,jjZ,jjW,jjH,jjRy,jjShut){jjRegOpening(jjX,jjY-jjH/2,jjY+jjH/2,jjZ,jjW,jjRy,{});jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{const ft=.14;
 jjBox(jjX-jjW/2-ft/2,jjY,jjZ,ft,jjH+ft*2,.12,'brickDeep');jjBox(jjX+jjW/2+ft/2,jjY,jjZ,ft,jjH+ft*2,.12,'brickDeep');
 jjBox(jjX,jjY+jjH/2+ft/2,jjZ,jjW,ft,.12,'brickDeep');jjBox(jjX,jjY-jjH/2-ft/2,jjZ,jjW,ft,.12,'brickDeep');
 jjBox(jjX,jjY,jjZ+.04,jjW,jjH,.04,'glass');jjBox(jjX,jjY-jjH/2-.08,jjZ+.1,jjW+.3,.1,.2,'brickDeep');
 if(jjShut)for(const jjS of [-1,1])jjBox(jjX+jjS*(jjW*.75),jjY,jjZ+.12,jjW*.45,jjH,.06,'wood');});}
function jjAgriDoor(jjX,jjZ,jjW,jjH,jjRy,jjY){const y0=jjY||0;
 jjRegDoor(jjX,y0,jjZ,jjW,jjH,jjRy,{});jjRegOpening(jjX,y0,y0+jjH,jjZ,jjW,jjRy,{isDoor:true});
 jjWithYaw(jjX,y0,jjZ,jjRy,()=>{const jt=.16;
  jjBox(jjX-jjW/2-jt/2,y0+jjH/2,jjZ,jt,jjH+.14,.2,'brickDeep');jjBox(jjX+jjW/2+jt/2,y0+jjH/2,jjZ,jt,jjH+.14,.2,'brickDeep');
  jjBox(jjX,y0+jjH+.14,jjZ+.08,jjW+.6,.18,.3,'wood');
  jjDoorLeafBox(jjX,y0+jjH/2,jjZ+.04,jjW-.04,jjH-.03,.07,'wood',0);});}
function jjAgriParapet(jjX,jjY,jjZ,jjW,jjD,jjH,jjMat,jjTint,jjGap){
 const run=(side,a0,a1,fixed,alongX)=>{let segs=[[a0,a1]];if(jjGap&&jjGap.side===side){segs=[];if(jjGap.a>a0)segs.push([a0,jjGap.a]);if(jjGap.b<a1)segs.push([jjGap.b,a1]);}
  for(const s of segs){const L=s[1]-s[0],c=(s[0]+s[1])/2;if(L<.05)continue;
   if(alongX)jjBox(c,jjY+jjH/2,fixed,L,jjH,.28,jjMat,jjTint);else jjBox(fixed,jjY+jjH/2,c,.28,jjH,L,jjMat,jjTint);}};
 run('f',jjX-jjW/2,jjX+jjW/2,jjZ+jjD/2-.14,true);run('b',jjX-jjW/2,jjX+jjW/2,jjZ-jjD/2+.14,true);
 run('l',jjZ-jjD/2+.28,jjZ+jjD/2-.28,jjX-jjW/2+.14,false);run('r',jjZ-jjD/2+.28,jjZ+jjD/2-.28,jjX+jjW/2-.14,false);}
function jjAgriPent(jjX,jjW,jjZ0,jjZ1,jjY1,jjY0){const jjDz=jjZ1-jjZ0,jjDy=jjY1-jjY0,jjL=Math.hypot(jjDz,jjDy);jjPut('jj_box_tile',JJGEO.box,JMAT.tile,jjX,(jjY0+jjY1)/2,(jjZ0+jjZ1)/2,jjW,.2,jjL,undefined,qEuler(Math.atan2(jjDy,jjDz),0,0));}
function jjAgriSpots(jjKey,jjPts){JJ_AGRI_PLANTING[jjKey]=jjPts;return jjPts;}

// ---- farm field -----------------------------------------------------------------------------------
const JJ_AGRI_FIELD={w:28,d:22,laterals:[-8,-3,2,7],ridge:1.0};
const JJ_AGRI_FIELD_SPOTS=jjAgriSpots('jj_farm_field',(()=>{const jjF=JJ_AGRI_FIELD,jjOut=[],jjBeds=[[-8,-3],[-3,2],[2,7],[7,10.7]];
 for(const jjB of jjBeds)for(let jjZ=jjB[0]+.9;jjZ<jjB[1]-.45;jjZ+=jjF.ridge)for(let jjX=1.6;jjX<jjF.w/2-.6;jjX+=1.5)for(const jjS of [-1,1])jjOut.push([+(jjS*jjX).toFixed(2),.47,+jjZ.toFixed(2)]);return jjOut;})());
function buildJjAgriField(jjG,jjO){reseed(9600+(jjO.v|0));const jjF=JJ_AGRI_FIELD,jjHw=jjF.w/2,jjHd=jjF.d/2;
 jjBox(0,.15,0,jjF.w+.6,.3,jjF.d+.6,'jjAgriSoil');
 jjAgriMudWall(0,-jjHd-.3,jjF.w+1.2,1.0,.55,0);for(const jjS of [-1,1]){jjAgriMudWall(jjS*(jjHw+.3),0,jjF.d+.6,1.0,.55,Math.PI/2);jjAgriMudWall(jjS*(1.9+(jjHw+.65-1.9)/2),jjHd+.3,jjHw+.65-1.9,1.0,.55,0);jjBox(jjS*1.55,.75,jjHd+.3,.7,1.5,.7,'brickYellow',JJ_AGRI_MUD);}
 jjCylinder(0,.75,-jjHd+1.9,1.7,1.5,'brickDeep',undefined,32);jjCylinder(0,1.42,-jjHd+1.9,1.45,.08,'water',undefined,32);jjCylinder(0,1.55,-jjHd+1.9,1.78,.12,'ochre',jjColor(0xe0cdb5),32);
 const jjZ0=-jjHd+3.6;jjBox(0,.42,(jjZ0+jjHd)/2,.8,.08,jjHd-jjZ0,'water');for(const jjS of [-1,1])jjBox(jjS*.55,.45,(jjZ0+jjHd)/2,.3,.32,jjHd-jjZ0,'brickDeep');
 for(const jjZl of jjF.laterals){for(const jjS of [-1,1]){const jjXc=jjS*(jjHw+.7)/2;jjBox(jjXc,.38,jjZl,jjHw-.7,.06,.42,'water');for(const jjE of [-1,1])jjBox(jjXc,.4,jjZl+jjE*.29,jjHw-.7,.22,.16,'brickDeep');jjBox(jjS*.86,.55,jjZl,.06,.4,.6,'wood');}}
 const jjBeds=[[-8,-3],[-3,2],[2,7],[7,10.7]];for(const jjB of jjBeds)for(let jjZ=jjB[0]+.9;jjZ<jjB[1]-.45;jjZ+=jjF.ridge)for(const jjS of [-1,1])jjBox(jjS*(jjHw+.7)/2,.38,jjZ,jjHw-.9,.18,.42,'jjAgriSoil',jjColor(0xffffff,1.18));
 const jjSx=jjHw-2.2,jjSz=-jjHd+1.6;for(const jjDx of [-1.3,1.3])for(const jjDz of [-.8,.8])jjBox(jjSx+jjDx,1.2-(jjDz>0?.15:0),jjSz+jjDz,.16,2.4-(jjDz>0?.3:0),.16,'wood');jjAgriPent(jjSx,3.2,jjSz-1.05,jjSz+1.05,2.45,2.08);
 jjAgriSack(jjSx-.6,.3,jjSz,.8);jjAgriSack(jjSx+.4,.3,jjSz+.2,.8);
 jjReg('Field plot',0,0,jjHw,1.6,{part:'field'});jjReg('Cistern',0,-jjHd+1.9,1.8,1.7,{part:'cistern'});}

// ---- farmhouse A: walled courtyard, hollow furnished rooms, animal pens, threshing floor ------------
function buildJjAgriFarmhouseA(jjG,jjO){reseed(9610+(jjO.v|0));const jjW=21,jjD=19,jjHw=jjW/2,jjHd=jjD/2,wt=.28;
 jjBox(0,.05,0,jjW+.4,.1,jjD+.4,'jjAgriEarth');
 const jjBz=-jjHd+3.2;
 // Hollow 1-storey plaster left wing (x in [-10.0, 3.9], z in [jjBz-3.1, jjBz+3.1])
 jjBox(-3,.2,jjBz,14.6,.4,6.6,'brickDeep');
 jjBox(-3.05,2.0,jjBz-3.1+wt/2,13.9,3.2,wt,'ochre');
 jjIntWallWithOpening(-10.0,3.9,jjBz+3.1-wt/2,.4,3.6,wt,true,'ochre',[[-5-.56,-5+.56,.4,2.58]]);
 jjBox(-10.0+wt/2,2.0,jjBz,wt,3.2,6.2-2*wt,'ochre');
 jjIntSlab(-10.0+wt,3.9,jjBz-3.1+wt,jjBz+3.1-wt,.44,.06,'ochre');
 jjBox(-3,3.66,jjBz,14.3,.14,6.5,'brickDeep');
 jjAgriParapet(-3,3.73,jjBz,14.3,6.5,.55,'ochre',undefined,{side:'f',a:.55,b:2.05});

 // Hollow 2-storey brick right wing (x in [3.9, 9.3], z in [jjBz-3.3, jjBz+3.3]) connected via open archway + interior stair!
 const brT=jjColor(0xe0b8a8),stHole=[5.05,8.15,jjBz-3.3+wt,jjBz-3.3+wt+1.18];
 jjBox(6.6,.15,jjBz,5.5,.3,6.7,'brickDeep');
 jjBox(6.6,3.45,jjBz-3.3+wt/2,5.4,6.3,wt,'brick',brT);
 jjIntWallWithOpening(3.9,9.3,jjBz+3.3-wt/2,.3,6.6,wt,true,'brick',[[6.6-.56,6.6+.56,.3,2.52]]);
 jjBox(9.3-wt/2,3.45,jjBz,wt,6.3,6.6-2*wt,'brick',brT);
 jjIntWallWithOpening(jjBz-3.3+wt,jjBz+3.3-wt,3.9+wt/2,.3,6.6,wt,false,'brick',[[jjBz-.66,jjBz+.66,.4,2.65]]);
 jjIntSlab(3.9+wt,9.3-wt,jjBz-3.3+wt,jjBz+3.3-wt,.36,.08,'ochre');
 jjIntSlab(3.9+wt,9.3-wt,jjBz-3.3+wt,jjBz+3.3-wt,3.55,.18,'ochre',stHole);
 jjIntStair(5.05,8.15,jjBz-3.3+wt+.58,1.12,.36,3.55,true,'wood');
 jjBox(6.6,6.66,jjBz,5.7,.14,6.9,'brickDeep');jjAgriParapet(6.6,6.73,jjBz,5.7,6.9,.6,'brick');

 jjAgriDoor(-5,jjBz+3.12,1.12,2.18,0,.4);jjAgriDoor(6.6,jjBz+3.32,1.12,2.22,0,.3);
 for(const jjX of [-8.6,-1.6,2.2])jjAgriSqWindow(jjX,2.2,jjBz+3.12,.7,.8,0,true);jjAgriSqWindow(6.6,4.9,jjBz+3.32,.8,.9,0,true);
 jjAgriSqWindow(-10.02,2.2,jjBz,.6,.7,-Math.PI/2,false);
 jjBox(8.4,7.8,jjBz-1.8,.9,2.2,.9,'brickDeep');jjBox(8.4,8.98,jjBz-1.8,1.1,.16,1.1,'brickDeep');jjBox(-7,4.45,jjBz-2,.8,1.3,.8,'brickDeep');
 jjRegFlue(8.4,9.06,jjBz-1.8,'hearth_chimney');jjRegFlue(-7,5.10,jjBz-2,'hearth_chimney');jjRegFlue(-8.4,1.90,-1.8,'bread_oven');
 // Furnish all 3 farmhouse rooms (ground hearth + living, tool workroom, upper charpoy bedroom!)
 jjFurnishRoom(-9.7,3.8,jjBz-2.8,jjBz+2.8,.44,'living',[-5.8,-4.2,jjBz+1.5,jjBz+2.8],101);
 jjFurnishRoom(4.2,9.0,jjBz-1.8,jjBz+3.0,.36,'work',[5.8,7.4,jjBz+1.6,jjBz+3.0],102);
 jjFurnishRoom(4.2,9.0,jjBz-1.8,jjBz+3.0,3.55,'poor_bed',null,103);

 // External stair to the low roof
 jjStairs(1.3,0,jjBz+3.75,1.12,4.6,3.66,15,Math.PI/2,{mat:'brickDeep'});
 // Courtyard wall with timber-lintelled gate, byre down left side
 jjAgriMudWall(-jjHw/2-1.1,jjHd-.3,jjHw-2.2,2.4,.5,0);jjAgriMudWall(jjHw/2+1.1,jjHd-.3,jjHw-2.2,2.4,.5,0);for(const jjS of [-1,1])jjBox(jjS*1.9,1.45,jjHd-.3,.8,2.9,.8,'brickDeep');jjBox(0,3.0,jjHd-.3,4.6,.3,.7,'wood');
 for(const jjS of [-1,1])jjAgriMudWall(jjS*(jjHw-.25),(jjBz+3.3+jjHd)/2,jjHd-jjBz-3.3,2.4,.5,Math.PI/2);
 const jjBx=-jjHw+2.2;jjBox(jjBx-1.6,1.4,1.7,.4,2.8,10,'brick',brT);for(const jjZ of [-2.6,0,2.6,5.2])jjBox(jjBx+1.4,1.25,jjZ+.9,.2,2.5,.2,'wood');jjWithYaw(jjBx,0,1.7,Math.PI/2,()=>jjAgriPent(jjBx,10.4,1.7-2.1,1.7+2.1,2.95,2.45));
 for(const jjZ of [-1.3,1.3,3.9])jjBox(jjBx-.5,.9,jjZ+.9,1.8,.1,.1,'wood');jjBox(jjBx-.9,.4,1.7,.5,.5,8,'wood');
 // Animal pens (front right) with trough, threshing floor & bread oven
 jjAgriFence(5.8,1.4,8.4,0);jjAgriFence(1.6,4.2,5.6,Math.PI/2);jjAgriFence(5.8,7,8.4,0);jjBox(6,.35,6.2,2.6,.5,.6,'wood');jjBox(6,.58,6.2,2.4,.06,.4,'water');
 jjBox(5.6,.06,4.3,8,.04,8.6,'jjAgriSoil');
 jjCylinder(-2.8,.12,3.4,3.1,.24,'jjAgriStone',undefined,32);jjCylinder(-2.8,.07,3.4,3.3,.14,'brickDeep',undefined,32);jjCylinder(-2.8,1.2,3.4,.12,2.2,'wood');
 jjPut('jjAgri_roller',JJGEO.cyl,JMAT.jjAgriStone,-1.1,.69,3.4,.45,1.1,.45,undefined,qEuler(0,0,Math.PI/2));
 jjBox(-8.4,.5,-1.8,2,1,2,'brick',brT);jjDome(-8.4,1,-1.8,.9,{kind:'terracotta',shape:'hemi'});jjBox(-8.4,1.25,-.92,.5,.45,.1,'brickDark');
 jjAgriSack(-4,0,jjBz+4,.9);jjAgriSack(-3.2,0,jjBz+4.2,.85);jjAgriBarrel(-2.3,0,jjBz+3.9);
 jjReg('Farmhouse',-1,jjBz,7.5,7.5,{part:'house'});jjReg('Animal pens',5.6,2.9,4,1.4,{part:'pens'});jjReg('Threshing floor',-2.8,3.4,3.2,1.2,{part:'threshing floor'});jjReg('Byre',jjBx,1.7,3,3,{part:'byre'});}

// ---- farmhouse B: compact hollow two-storey house, small dome, roof terrace, lean-to ----------------
function buildJjAgriFarmhouseB(jjG,jjO){reseed(9620+(jjO.v|0));const jjHz=-1,wt=.28;
 jjBox(0,.05,0,15.6,.1,13.6,'jjAgriEarth');
 // Hollow two-storey main block (x in [-6.0, 3.0], z in [-5.0, 3.0]) + interior staircase + domed room archway!
 const stHole=[-2.1,1.65,-5.0+wt,-5.0+wt+1.18];
 jjBox(-1.5,.2,jjHz,9.4,.4,8.4,'brickDeep');
 jjBox(-1.5,1.9,jjHz-4+wt/2,9,3.0,wt,'brick',jjColor(0xe4c0b0));
 jjIntWallWithOpening(-6.0,3.0,jjHz+4-wt/2,.4,3.45,wt,true,'brick',[[-1.5-.56,-1.5+.56,.4,2.62]]);
 jjIntWallWithOpening(jjHz-4+wt,jjHz+4-wt,-6.0+wt/2,.4,3.45,wt,false,'brick',[[jjHz-1.5-.64,jjHz-1.5+.64,.4,2.65]]);
 jjBox(3.0-wt/2,1.9,jjHz,wt,3.0,8-2*wt,'brick',jjColor(0xe4c0b0));
 // Exterior string band + upper ochre hollow walls
 for(const sz of [-1,1])jjBox(-1.5,3.45,jjHz+sz*(4+.02),9.2,.14,.16,'brickDeep');
 for(const sx of [-1,1])jjBox(-1.5+sx*(4.5+.02),3.45,jjHz,.16,.14,8.2,'brickDeep');
 jjBox(-1.5,5.0,jjHz-4+wt/2,9,3.0,wt,'ochre',jjColor(0xf2dcc4));
 jjBox(-1.5,5.0,jjHz+4-wt/2,9,3.0,wt,'ochre',jjColor(0xf2dcc4));
 for(const sx of [-1,1])jjBox(-1.5+sx*(4.5-wt/2),5.0,jjHz,wt,3.0,8-2*wt,'ochre',jjColor(0xf2dcc4));
 jjIntSlab(-6.0+wt,3.0-wt,jjHz-4+wt,jjHz+4-wt,.44,.06,'ochre');
 jjIntSlab(-6.0+wt,3.0-wt,jjHz-4+wt,jjHz+4-wt,3.52,.18,'ochre',stHole);
 jjIntStair(1.65,-2.1,jjHz-4+wt+.58,1.14,.44,3.52,true,'wood');
 jjBox(-1.5,6.55,jjHz,9.3,.14,8.3,'brickDeep');
 jjAgriParapet(-1.5,6.62,jjHz,9.3,8.3,.8,'ochre',jjColor(0xf2dcc4),{side:'b',a:2.4,b:3.15});

 for(const jjX of [-4.8,1.8])for(const jjY of [2.3,5.1])jjAgriSqWindow(jjX,jjY,jjHz+4.02,.7,.85,0,true);
 jjAgriDoor(-1.5,jjHz+4.02,1.12,2.22,0,.4);jjAgriSqWindow(-1.5,5.1,jjHz+4.02,.6,.7,0,false);
 for(const jjZ of [-2.6,.6])jjAgriSqWindow(-6.02,5.1,jjHz+jjZ,.6,.7,-Math.PI/2,true);

 // Terrace shade frame, water jar, chimney, and external stair up right flank
 for(const jjX of [-5.2,-1.6])for(const jjZ of [jjHz-3,jjHz-.6])jjBox(jjX,7.75,jjZ,.12,2.2,.12,'wood');for(const jjZ of [jjHz-3,jjHz-.6])jjBox(-3.4,8.85,jjZ,3.9,.1,.12,'wood');for(let jjI=0;jjI<6;jjI++)jjBox(-5.2+jjI*.72,8.92,jjHz-1.8,.07,.07,2.9,'wood');
 jjPut('jjAgri_jar',JJGEO.sphere,JMAT.terracotta,1.4,7.1,jjHz+2.4,.35,.42,.35);jjBox(2.2,7.7,jjHz-2.9,.8,2.2,.8,'brickDeep');jjBox(2.2,8.86,jjHz-2.9,1,.14,1,'brickDeep');
 jjRegFlue(2.2,8.93,jjHz-2.9,'hearth_chimney');
 jjStairs(3.6,0,jjHz-.2,1.14,7.2,6.62,18,Math.PI,{mat:'brickDeep'});jjBeam([4.2,1,jjHz-3.8],[4.2,7.1,jjHz+2.85],.05,'wood');

 // Hollow domed room on the left connected to main house!
 const jjDx=-7.6,jjDz=jjHz-1.5;
 jjBox(jjDx,1.75,jjDz-2.2+wt/2,3.6,3.5,wt,'ochre',jjColor(0xf2dcc4));
 jjBox(jjDx,1.75,jjDz+2.2-wt/2,3.6,3.5,wt,'ochre',jjColor(0xf2dcc4));
 jjBox(jjDx-1.8+wt/2,1.75,jjDz,wt,3.5,4.4-2*wt,'ochre',jjColor(0xf2dcc4));
 jjIntSlab(jjDx-1.8+wt,-6.0,jjDz-2.2+wt,jjDz+2.2-wt,.42,.08,'ochre');
 jjBox(jjDx,3.57,jjDz,3.8,.14,4.6,'brickDeep');jjCylinder(jjDx,3.95,jjDz,1.6,.7,'brickDeep',undefined,32);jjDome(jjDx,4.3,jjDz,1.6,{kind:'terracotta',shape:'hemi'});
 jjAgriSqWindow(jjDx,2.2,jjDz+2.22,.5,.6,0,false);
 // Furnish all 3 rooms (ground hearth + living, upper & domed charpoy bedrooms!)
 jjFurnishRoom(-5.7,2.7,jjHz-2.4,jjHz+3.7,.44,'living',[-2.3,-.7,jjHz+2.4,jjHz+3.7],111);
 jjFurnishRoom(-5.7,2.7,jjHz-2.4,jjHz+3.7,3.52,'poor_bed',null,112);
 jjFurnishRoom(jjDx-1.5,-6.0,jjDz-1.9,jjDz+1.9,.42,'poor_bed',[-6.7,-5.8,jjDz-.8,jjDz+.8],113);

 // Lean-to at back & front yard well
 for(const jjX of [-5.4,-1.5,2.4])jjBox(jjX,1.2,jjHz-6.4,.18,2.4,.18,'wood');jjAgriPent(-1.5,8.6,jjHz-4,jjHz-6.7,3.1,2.4);
 for(let jjI=0;jjI<4;jjI++)jjBeam([-4.6,.25+jjI*.24,jjHz-5.2],[-2.4,.25+jjI*.24,jjHz-5.2],.12,'wood');for(let jjI=0;jjI<3;jjI++)jjBeam([-4.5,.37+jjI*.24,jjHz-4.9],[-2.5,.37+jjI*.24,jjHz-4.9],.12,'wood');
 jjBox(.9,.85,jjHz-5.4,1.6,.12,2.4,'wood');for(const jjS of [-1,1])jjPut('jjAgri_wheel',JJGEO.cyl,JMAT.wood,.9+jjS*.88,.55,jjHz-5.4,.55,.1,.55,undefined,qEuler(0,0,Math.PI/2));jjBeam([.9,.8,jjHz-4.2],[.9,.35,jjHz-2.8],.06,'wood');
 jjAgriMudWall(-4.9,5.9,5.6,1.1,.45,0);jjAgriMudWall(4.4,5.9,6.6,1.1,.45,0);for(const jjS of [-1,1])jjAgriMudWall(jjS*7.55,2.95,5.9,1.1,.45,Math.PI/2);
 jjCylinder(4.6,.45,3.6,.75,.9,'brickDeep',undefined,32);jjCylinder(4.6,.91,3.6,.6,.04,'water',undefined,32);for(const jjS of [-1,1])jjBox(4.6+jjS*.75,1.3,3.6,.12,1.7,.12,'wood');jjBox(4.6,2.12,3.6,1.7,.12,.12,'wood');
 jjReg('Farmhouse',-1.5,jjHz,5,9.5,{part:'house'});jjReg('Domed room',jjDx,jjDz,2.2,6,{part:'dome'});jjReg('Lean-to',-1.5,jjHz-5.4,4.5,3.2,{part:'lean-to'});}

// ---- granary: beehive silos on a raised platform ----------------------------------------------------
function jjAgriBeehiveGeo(){if(JJ_AGRI_GEO.hive)return JJ_AGRI_GEO.hive;const jjPts=[[0,0],[1,0],[1,.32],[.98,.46],[.93,.58],[.84,.7],[.71,.8],[.54,.89],[.34,.95],[.14,.99],[0,1]].map(jjP=>new THREE.Vector2(jjP[0],jjP[1]));const jjG=new THREE.LatheGeometry(jjPts,32),jjUv=jjG.attributes.uv;for(let jjI=0;jjI<jjUv.count;jjI++)jjUv.setX(jjI,jjUv.getX(jjI)*TAU);return JJ_AGRI_GEO.hive=jjG;}
function buildJjAgriGranary(jjG,jjO){reseed(9630+(jjO.v|0));const jjPh=2.4,jjPw=22,jjPd=10.5,jjPz=-1.5,jjFront=jjPz+jjPd/2;
 jjBox(0,jjPh*.45,jjPz,jjPw,jjPh*.9,jjPd,'brickDeep');jjBox(0,jjPh*.93,jjPz,jjPw+.3,jjPh*.14,jjPd+.3,'marble');
 for(let jjI=0;jjI<6;jjI++){const jjX=-jjPw/2+1.9+jjI*(jjPw-3.8)/5;jjBox(jjX,.9,jjFront+.06,.8,1.3,.12,'brickDark');
  for(const bx of [-.22,0,.22])jjBox(jjX+bx,.9,jjFront+.13,.04,1.26,.04,'iron');
  jjBox(jjX,1.6,jjFront+.16,1.1,.14,.3,'brickYellow');}
 // loading stairs (front centre) with cheek walls
 jjStairs(0,0,jjFront+2,4.4,4,jjPh,9,0,{mat:'marble'});for(const jjS of [-1,1]){jjBox(jjS*2.5,jjPh*.55,jjFront+1.9,.5,jjPh*1.1,3.8,'brickDeep');jjBox(jjS*2.5,jjPh*1.12,jjFront+1.9,.62,.12,3.9,'marble');}
 // four beehive silos in yellow brick with red courses, hatches and gold finials
 const jjR=2.35,jjH=7.6,jjXs=[-7.8,-2.6,2.6,7.8];
 for(const jjX of jjXs){const jjZ=jjPz-.4;jjPut('jjAgri_hive_brickYellow',jjAgriBeehiveGeo(),JMAT.brickYellow,jjX,jjPh,jjZ,jjR,jjH,jjR);
  for(const jjF of [.12,.3])jjCylinder(jjX,jjPh+jjH*jjF,jjZ,jjR*1.01,.22,'brick',undefined,32);
  jjCylinder(jjX,jjPh+.2,jjZ,jjR*1.06,.4,'brickDeep',undefined,32);
  jjCylinder(jjX,jjPh+jjH+.12,jjZ,.42,.5,'brick',undefined,16);jjCylinder(jjX,jjPh+jjH+.42,jjZ,.5,.1,'wood',undefined,16);jjPut('jjAgri_finial',JJGEO.sphere,JMAT.gold,jjX,jjPh+jjH+.62,jjZ,.13,.2,.13);
  jjBox(jjX,jjPh+1.15,jjZ+jjR-.02,1.1,1.9,.2,'brickDeep');jjBox(jjX,jjPh+1.05,jjZ+jjR+.05,.8,1.6,.1,'wood');jjBox(jjX,jjPh+2.15,jjZ+jjR+.04,1.3,.16,.3,'marble');}
 // sacks on the platform and at the foot of the stairs
 jjAgriSack(-1.4,jjPh,jjFront-.8,.9);jjAgriSack(1.5,jjPh,jjFront-.7,.9);jjAgriSack(1,jjPh,jjFront-1.6,.85);jjAgriSack(-3.6,0,jjFront+3.4,.9);jjAgriSack(-4.3,0,jjFront+2.8,.9);jjAgriCrate(4,0,jjFront+3.2,1,0.2);
 jjReg('Granary platform',0,jjPz,11,jjPh,{part:'platform'});for(const jjX of jjXs)jjReg('Silo',jjX,jjPz-.4,jjR,jjPh+jjH+1,{part:'silo'});}

// ---- windmill: hollow 16-sided brick tower, interior millstone, flour sacks & curved stair to loft! --
const JJ_AGRI_SAIL={len:8.2,inner:1.5,w:1.9,rps:.11};
function jjAgriSailsGeo(){const jjS=JJ_AGRI_SAIL,jjWood=[],jjCloth=[],jjBoxG=(jjW,jjH,jjD,jjX,jjY,jjZ,jjA)=>{const jjG=new THREE.BoxGeometry(jjW,jjH,jjD);jjG.translate(jjX,jjY,jjZ);jjG.rotateZ(jjA);return jjG;};
 for(let jjK=0;jjK<4;jjK++){const jjA=jjK*Math.PI/2;jjWood.push(jjBoxG(.26,jjS.len+.6,.26,0,jjS.len/2-.1,0,jjA));
  const jjN=9;for(let jjI=0;jjI<=jjN;jjI++){const jjY=jjS.inner+(jjS.len-jjS.inner)*jjI/jjN;jjWood.push(jjBoxG(jjS.w+.15,.09,.1,jjS.w/2,jjY,.12,jjA));}
  jjWood.push(jjBoxG(.1,jjS.len-jjS.inner,.1,jjS.w+.05,(jjS.len+jjS.inner)/2,.12,jjA));
  jjCloth.push(jjBoxG(jjS.w-.1,jjS.len-jjS.inner-.25,.04,jjS.w/2+.03,(jjS.len+jjS.inner)/2,.06,jjA));}
 const jjHub=new THREE.CylinderGeometry(.55,.55,.7,16);jjHub.rotateX(Math.PI/2);jjWood.push(jjHub);return{wood:jjWood,cloth:jjCloth};}
function jjAgriSails(jjX,jjY,jjZ){const jjGrp=new THREE.Group();jjGrp.name='jj_windmill_sails';jjGrp.position.set(jjX,jjY,jjZ);JJ.cur.G.add(jjGrp);const jjGeo=jjAgriSailsGeo();meshMerged(jjGeo.wood,JMAT.wood,jjGrp);meshMerged(jjGeo.cloth,JMAT.canvas,jjGrp);
 jjGrp.rotation.z=.35;if(typeof FRAME_HOOKS!=='undefined')FRAME_HOOKS.push(jjDt=>{jjGrp.rotation.z-=jjDt*TAU*JJ_AGRI_SAIL.rps;});return jjGrp;}

function buildJjAgriWindmill(jjG,jjO){reseed(9640+(jjO.v|0));
 const jjR=4.2,jjB=.45,st0H=8.2,tap=.92,wt=.44,N=16;
 // Circular earth/brick base terrace + entry step
 jjCylinder(0,jjB/2,0,6.6,jjB,'brickDeep',undefined,32);jjCylinder(0,jjB+.04,0,6.3,.08,'jjAgriEarth',undefined,32);
 jjStairs(0,0,6.75,2.8,.8,jjB,2,0,{mat:'marble'});

 // Hollow 16-sided tapering brick base tower (y = jjB..jjB+st0H, open front doorway at z = +4.2!)
 const rBot=jjR,rTop=jjR*tap,batter=Math.atan2(rBot-rTop,st0H);
 for(let k=0;k<N;k++){
  const a=k*TAU/N,sx=Math.sin(a),cz=Math.cos(a);
  const drawSeg=(y0,y1,mat,extraR,th)=>{
   const ym=(y0+y1)/2,rm=rBot+(rTop-rBot)*((ym-jjB)/st0H)+(extraR||0)-th/2;
   const segW=2*(rm+th/2)*Math.tan(Math.PI/N)+.08;
   jjPut('jj_box_'+mat,JJGEO.box,JMAT[mat],sx*rm,ym,cz*rm,segW,(y1-y0)/Math.cos(batter),th,undefined,
    new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0,1,0),a).multiply(qEuler(-batter,0,0)));
  };
  if(k===0){
   // Open front doorway from jjB to jjB+2.65 at z = +4.2!
   drawSeg(jjB+2.65,jjB+st0H,'brick',0,wt);
  }else if(k===4||k===8||k===12){
   // Glazed lower & loft windows on side/back facets
   drawSeg(jjB,jjB+2.1,'brick',0,wt);drawSeg(jjB+3.55,jjB+5.35,'brick',0,wt);drawSeg(jjB+6.75,jjB+st0H,'brick',0,wt);
   for(const wy of [jjB+2.82,jjB+6.05]){
    const wr=rBot+(rTop-rBot)*((wy-jjB)/st0H);
    jjWithYaw(sx*wr,wy,cz*wr,a,()=>{
     jjBox(sx*wr,wy,cz*wr+.04,.96,1.52,.22,'brickYellow');jjBox(sx*wr,wy,cz*wr+.12,.64,1.26,.06,'glass');
     jjBox(sx*wr,wy-.8,cz*wr+.15,1.12,.14,.32,'marble');
    });
   }
  }else{
   drawSeg(jjB,jjB+st0H,'brick',0,wt);
  }
  if(k!==0){
   drawSeg(jjB,jjB+1.4,'brickDeep',.26,.28);drawSeg(jjB+1.4,jjB+1.64,'brickYellow',.16,.22);
  }
  for(const yf of [.36,.70])if(!(k===0&&yf<.4))drawSeg(jjB+st0H*yf-.14,jjB+st0H*yf+.14,'brickYellow',.08,.18);
 }
 // Top corbel & marble ring of Stage 0 + upper Stage 1 via jjMilTower (identical top height & radius!)
 jjMilFrustum(0,jjB+st0H-.55,0,rTop,.55,1.1,'brickYellow');jjMilRing(0,jjB+st0H,0,rTop*1.07+.16,.34,'marble');
 const st1BaseY=jjB+st0H+.34,jjT=jjMilTower(0,st1BaseY,0,rTop*.86,{stages:[5.4],taper:tap,crenel:false,cap:'none',wins:[[0,Math.PI/2],[0,0],[0,Math.PI]]});

 // Hollow front entry porch at z = +4.2..+4.92 with real swinging wood door!
 for(const sx of [-1,1])jjBox(sx*1.02,jjB+1.5,jjR+.16,.36,3.0,1.28,'brick');
 jjBox(0,jjB+2.76,jjR+.16,2.4,.48,1.28,'brick');jjBox(0,jjB+3.08,jjR+.2,2.7,.2,1.42,'marble');
 jjAgriDoor(0,jjR+.72,1.3,2.4,0,jjB);

 // ---- WINDMILL INTERIOR: Grinding Floor, Millstone Rig, Flour Sacks & Wall-Hugging Stair to Loft (y = 4.6 m)! ----
 const flY=jjB+.06,loftY=4.60;
 // Circular stone grinding floor (chord strips inside r = 3.74 m)
 for(let si=-6;si<=6;si++){const fz=si*.54,hw=Math.sqrt(Math.max(0,3.74*3.74-(Math.abs(fz)+.27)*(Math.abs(fz)+.27)));if(hw>.2)jjBox(0,flY-.02,fz,hw*2,.06,.56,'jjAgriStone');}
 jjBox(0,flY-.01,4.35,1.65,.06,1.15,'marble');

 // Central Millstone Vat, Runner Stone, Grain Hopper & Vertical Oak Drive-Shaft!
 const mz=-.45;
 jjCylinder(0,flY+.34,mz,1.04,.68,'brickDeep',undefined,16);jjCylinder(0,flY+.71,mz,1.08,.08,'wood',undefined,16);
 jjCylinder(0,flY+.86,mz,.86,.24,'jjAgriStone',undefined,24);jjCylinder(0,flY+1.02,mz,.24,.12,'iron',undefined,16);
 // Wooden hopper frame & vertical shaft up to crown gear
 for(const sx of [-.68,.68])jjBeam([sx,flY+.72,mz-.55],[sx,flY+2.05,mz-.55],.06,'wood');
 jjBox(0,flY+1.82,mz,.74,.48,.74,'wood');jjBeam([0,flY+.98,mz],[0,st1BaseY+.4,mz],.16,'wood');
 jjCylinder(0,loftY+2.85,mz,1.15,.18,'wood',undefined,16);
 // Meal bin & interior flour sacks + barrels
 jjBox(1.35,flY+.32,mz+.55,.82,.64,1.1,'wood');jjAgriSack(1.35,flY+.45,mz+.55,.68);
 for(const [sx,sz,ss] of [[2.25,1.15,.92],[2.55,.45,.88],[1.95,1.75,.84],[-2.15,-2.15,.92],[-1.55,-2.45,.86]])jjAgriSack(sx,flY,sz,ss);
 jjAgriBarrel(2.45,flY,-1.15);jjAgriCrate(-2.35,flY,-1.25,.82,.18);

 // Upper Mill Loft at y = 4.60 m (chord-fitted wooden deck across rear half, leaving left landing at z = -1.10!)
 for(let si=0;si<8;si++){
  const sz=-3.22+si*.48,zEdge=Math.max(Math.abs(sz-.24),Math.abs(sz+.24));
  const maxX=Math.sqrt(Math.max(0,3.56*3.56-zEdge*zEdge));
  if(maxX<.35)continue;
  const x0=sz>-1.08?0:-maxX,x1=maxX;
  if(x1-x0>.25)jjBox((x0+x1)/2,loftY-.09,sz,x1-x0,.18,.50,'wood');
 }
 jjBeam([-3.35,loftY-.24,-1.15],[3.35,loftY-.24,-1.15],.11,'wood');
 // Loft safety rails along open edges (leaving stair arrival x in [-3.4..-2.05] at z = -1.08 wide open!)
 jjBox(1.65,loftY+.88,.22,3.1,.06,.06,'wood');for(let i=0;i<=6;i++)jjBox(.1+i*3.1/6,loftY+.44,.22,.05,.88,.05,'wood');
 jjBox(.08,loftY+.88,-.43,.06,.06,1.34,'wood');
 jjBox(-1.02,loftY+.88,-1.08,2.05,.06,.06,'wood');for(let i=0;i<=4;i++)jjBox(-2.04+i*2.05/4,loftY+.44,-1.08,.05,.88,.05,'wood');
 // Loft grain sacks, crate & warm lanterns
 for(const [lx,lz] of [[1.65,-1.85],[2.15,-1.35],[1.15,-2.25],[-.85,-2.35]])jjAgriSack(lx,loftY,lz,.86);
 jjAgriCrate(2.15,loftY,-.55,.78,-.15);
 jjBox(0,flY+3.35,1.25,.22,.28,.22,'glow');jjRegFixture(0,flY+3.25,1.25,'lantern',1.3,10.5);
 jjBox(.85,loftY+2.25,-1.45,.22,.28,.22,'glow');jjRegFixture(.85,loftY+2.15,-1.45,'lantern',1.15,9.5);

 // Wall-Hugging Curved Wooden Staircase (y = 0.51 -> 4.60 m, w = 1.18 m, 20 treads along left inner wall!)
 const nSteps=20,th0=-.30,th1=-1.96,rSt=2.84,stW=1.18,stRise=loftY-flY;
 let prevRail=null;
 for(let i=0;i<nSteps;i++){
  const t=(i+.5)/nSteps,ang=th0+(th1-th0)*t,yt=flY+stRise*(i+1)/nSteps;
  const tx=Math.sin(ang)*rSt,tz=Math.cos(ang)*rSt;
  jjPut('jj_box_wood',JJGEO.box,JMAT.wood,tx,yt-.12,tz,stW,.24,.34,undefined,qEuler(0,ang,0));
  // Outer post down to stringer & inner safety handrail
  const rx=Math.sin(ang)*(rSt-stW/2+.04),rz=Math.cos(ang)*(rSt-stW/2+.04);
  if(i%3===0||i===nSteps-1)jjBox(rx,yt+.44,rz,.05,.88,.05,'wood');
  const curRail=[rx,yt+.88,rz];if(prevRail)jjBeam(prevRail,curRail,.035,'wood');prevRail=curRail;
 }

 // Cap: short drum and terracotta dome with gold finial, hood for the wind shaft, and turning sails
 const jjRc=jjT.r*1.04,jjCy=jjT.y;jjCylinder(0,jjCy+.45,0,jjRc,.9,'brickYellow',undefined,32);jjCylinder(0,jjCy+.95,0,jjRc+.12,.18,'marble',undefined,32);jjDome(0,jjCy+1.04,0,jjRc,{kind:'terracotta',shape:'hemi'});jjPut('jjAgri_finial',JJGEO.sphere,JMAT.gold,0,jjCy+1.1+jjRc,0,.2,.32,.2);
 const jjHy=jjCy+1.04+jjRc*.42,jjHz=jjRc+2.05;jjBox(0,jjHy,jjRc*.9,1.4,1.5,1.6,'brick');jjBox(0,jjHy+.8,jjRc*.9,1.7,.16,1.9,'marble');jjBeam([0,jjHy,jjRc*.4],[0,jjHy,jjHz],.24,'wood');
 const jjSails=jjAgriSails(0,jjHy,jjHz);
 // Exterior spare millstone and sacks at the foot
 jjPut('jjAgri_millstone',JJGEO.cyl,JMAT.jjAgriStone,-3.3,jjB+.7,4.4,.7,.25,.7,undefined,qEuler(Math.PI/2,0,.3));jjCylinder(3.1,jjB+.12,4.6,.75,.24,'jjAgriStone');
 jjAgriSack(2.2,jjB,4.9,.9);jjAgriSack(2.9,jjB,5.4,.85);jjAgriSack(1.6,jjB,5.6,.8);
 jjReg('Windmill tower',0,0,jjR,jjCy+jjRc+1.5,{part:'tower'});jjReg('Windmill sails',0,jjHz,JJ_AGRI_SAIL.len,jjHy+JJ_AGRI_SAIL.len,{part:'sails',animated:true});
 return jjSails;}

// ---- warehouses --------------------------------------------------------------------------------------
function jjAgriVaultGeo(jjOpen){const jjK='vault'+(jjOpen?1:0);if(JJ_AGRI_GEO[jjK])return JJ_AGRI_GEO[jjK];const jjG=new THREE.CylinderGeometry(1,1,1,24,1,jjOpen,0,Math.PI),jjUv=jjG.attributes.uv,jjNo=jjG.attributes.normal;for(let jjI=0;jjI<jjUv.count;jjI++)if(Math.abs(jjNo.getY(jjI))<.5)jjUv.setX(jjUv.getX(jjI)*Math.PI);return JJ_AGRI_GEO[jjK]=jjG;}
function jjAgriVault(jjX,jjY,jjZ,jjR,jjL,jjMat,jjOpen){jjPut('jjAgri_vault'+(jjOpen?'o':'c')+'_'+jjMat,jjAgriVaultGeo(jjOpen),JMAT[jjMat],jjX,jjY,jjZ,jjR,jjL,jjR,undefined,qEuler(0,0,Math.PI/2));}
function jjAgriHall(jjX,jjZ,jjL,jjD,jjH,jjBays){jjBox(jjX,.25,jjZ,jjL+.6,.5,jjD+.6,'brickDeep');jjBox(jjX,jjH/2,jjZ,jjL,jjH,jjD,'brick');for(const jjY of [2.2,jjH-.9])jjBox(jjX,jjY,jjZ,jjL+.08,.26,jjD+.08,'brickYellow');jjBox(jjX,jjH-.12,jjZ,jjL+.4,.24,jjD+.4,'marble');
 for(let jjI=0;jjI<=jjBays;jjI++){const jjXx=jjX-jjL/2+jjI*jjL/jjBays;for(const jjS of [-1,1]){jjBox(jjXx,(jjH-.6)/2,jjZ+jjS*(jjD/2+.35),.9,jjH-.6,.7,'brick');jjBox(jjXx,jjH-.55,jjZ+jjS*(jjD/2+.4),1.1,.2,.85,'brickYellow');}}}
function jjAgriLoadingDoor(jjX,jjY,jjZ,jjW,jjH,jjPointed){if(jjPointed){const jjS=jjH-.742*jjW;jjMesh(jjMilArchRingGeo(jjW,jjS,.5,.45),JMAT.marble,jjX,jjY,jjZ+.12,0);jjBox(jjX,jjY+jjS/2,jjZ+.02,jjW,jjS,.1,'dark');jjBox(jjX,jjY+jjS+(jjH-jjS)*.4,jjZ+.02,jjW*.62,(jjH-jjS)*.8,.1,'dark');}
 else{jjArch(jjX,jjY,jjZ+.12,jjW+1.1,jjH+.55,0,{depth:.45});jjBox(jjX,jjY+jjH*.4,jjZ+.02,jjW,jjH*.8,.1,'dark');jjBox(jjX,jjY+jjH*.86,jjZ+.02,jjW*.6,jjH*.25,.1,'dark');}
 for(const jjS of [-1,1]){jjBox(jjX+jjS*(jjW/2+.05),jjY+jjH*.36,jjZ+jjW*.24,.12,jjH*.72,jjW*.46,'wood');jjBox(jjX+jjS*(jjW/2+.12),jjY+jjH*.2,jjZ+jjW*.24,.04,.12,jjW*.46,'iron');}}
function buildJjAgriWarehouseA(jjG,jjO){reseed(9650+(jjO.v|0));const jjL=30,jjD=12,jjH=6.5,jjZ=-4,jjF=jjZ+jjD/2;
 jjBox(0,.04,0,jjL+4,.08,jjD+10,'jjAgriEarth');
 jjAgriHall(0,jjZ,jjL,jjD,jjH,5);
 jjAgriVault(0,jjH,jjZ,jjD/2,jjL,'brick',false);jjAgriVault(0,jjH,jjZ,jjD/2+.22,jjL+.7,'tile',true);
 for(const jjS of [-1,1]){jjPut('jjAgri_disc_dark',new THREE.CylinderGeometry(1,1,1,24),JMAT.dark,jjS*(jjL/2+.02),jjH+2.4,jjZ,.85,.1,.85,undefined,qEuler(0,0,Math.PI/2));jjPut('jjAgri_disc_marble',new THREE.CylinderGeometry(1,1,1,24),JMAT.marble,jjS*(jjL/2),jjH+2.4,jjZ,1.05,.08,1.05,undefined,qEuler(0,0,Math.PI/2));
  jjWithYaw(jjS*jjL/2,0,jjZ,jjS*Math.PI/2,()=>jjAgriLoadingDoor(jjS*jjL/2,0,jjZ,2.6,3.6,false));}
 for(const jjX of [-6,0,6])jjAgriLoadingDoor(jjX,1.05,jjF,3.2,4.2,false);
 jjBox(0,.5,jjF+1.6,22,1,3.2,'brickDeep');jjBox(0,1.04,jjF+1.6,22.2,.1,3.3,'marble');for(const jjS of [-1,1])jjPut('jj_box_brickDeep',JJGEO.box,JMAT.brickDeep,jjS*12.8,.45,jjF+1.6,3.8,.25,3.2,undefined,qEuler(0,0,-jjS*Math.atan2(1,3.6)));
 jjBox(-9.5,.7,jjF+7.8,13,1.4,.5,'brick');jjBox(9.5,.7,jjF+7.8,13,1.4,.5,'brick');for(const jjS of [-1,1]){jjBox(jjS*3.2,1.1,jjF+7.8,.9,2.2,.9,'brickYellow');jjBox(jjS*3.2,2.27,jjF+7.8,1.1,.14,1.1,'marble');jjBox(jjS*16,.7,jjF+3.9,.5,1.4,7.8,'brick');}
 jjAgriGoods(-9,jjF+4.6,9,2.2);jjAgriGoods(8,jjF+4.8,8,2);for(let jjI=0;jjI<3;jjI++)jjAgriCrate(8.2+jjI*1.0,1.09,jjF+2.3,.85,0);jjAgriSack(-8.6,1.09,jjF+2.2,.9);jjAgriSack(-9.6,1.09,jjF+2.4,.9);
 jjReg('Vaulted storehouse',0,jjZ,jjL/2,jjH+jjD/2+.3,{part:'hall'});jjReg('Loading yard',0,jjF+4.6,8,2,{part:'yard'});}
function buildJjAgriWarehouseB(jjG,jjO){reseed(9660+(jjO.v|0));const jjL=32,jjD=12,jjH=6.2,jjZ=-4,jjF=jjZ+jjD/2,jjN=4,jjBay=jjL/jjN;
 jjBox(0,.04,0,jjL+4,.08,jjD+10,'jjAgriEarth');
 jjAgriHall(0,jjZ,jjL,jjD,jjH,jjN);
 jjBox(0,jjH+.45,jjF-.15,jjL,.7,.3,'brick');jjBox(0,jjH+.45,jjZ-jjD/2+.15,jjL,.7,.3,'brick');jjMilMerlons(0,jjH+.8,jjF-.15,jjL,.32,.7,'brick');
 for(let jjI=0;jjI<jjN;jjI++){const jjX=-jjL/2+(jjI+.5)*jjBay;jjBox(jjX,jjH+.45,jjZ,6.6,.9,6.6,'brickYellow');jjCylinder(jjX,jjH+1.3,jjZ,3.05,.8,'brick',undefined,32);jjCylinder(jjX,jjH+1.75,jjZ,3.2,.14,'marble',undefined,32);jjDome(jjX,jjH+1.82,jjZ,3,{kind:'terracotta',shape:'hemi'});
  jjCylinder(jjX,jjH+4.95,jjZ,.45,.5,'brick',undefined,16);
  jjAgriLoadingDoor(jjX,.9,jjF,3,4.2,true);}
 jjBeam([-jjL/2+1.5*jjBay,jjH+.2,jjF-.4],[-jjL/2+1.5*jjBay,jjH+.2,jjF+2.6],.16,'wood');jjBeam([-jjL/2+1.5*jjBay,jjH+.2,jjF+2.4],[-jjL/2+1.5*jjBay,jjH-1.9,jjF+2.4],.03,'iron');jjAgriCrate(-jjL/2+1.5*jjBay-.45,jjH-2.9,jjF+2.4,.9,0);
 jjWithYaw(jjL/2,0,jjZ,Math.PI/2,()=>jjAgriDoor(jjL/2+.02,jjZ,1.4,2.6,0));
 jjBox(0,.45,jjF+1.5,jjL,.9,3,'brickDeep');jjBox(0,.94,jjF+1.5,jjL+.2,.1,3.1,'marble');jjStairs(-jjL/2-1.2,0,jjF+1.5,3,2.4,.9,4,-Math.PI/2,{mat:'marble'});
 jjAgriGoods(-8,jjF+5.2,8,2.4);jjAgriGoods(9,jjF+5,9,2.4);
 jjBox(1,.75,jjF+5.5,1.8,.12,1.1,'wood');for(const jjS of [-1,1])jjPut('jjAgri_wheel',JJGEO.cyl,JMAT.wood,1+jjS*.7,.48,jjF+5.5,.48,.08,.48,undefined,qEuler(0,0,Math.PI/2));jjBeam([1,.75,jjF+6],[1,.4,jjF+7.3],.05,'wood');jjAgriSack(1,.81,jjF+5.5,.7);
 jjReg('Domed storehouse',0,jjZ,jjL/2,jjH+5,{part:'hall'});jjReg('Loading yard',0,jjF+5,8,2,{part:'yard'});}

// ---- registry ---------------------------------------------------------------------------------------
JJ.def({key:'jj_farm_field',name:'Farm field',family:'agriculture',row:'Agriculture and storage',w:30,d:24,h:2.6,r:16,cls:'building',plantingSpots:JJ_AGRI_FIELD_SPOTS,tags:{type:['farm'],wealth:'poor',lit:false},build:buildJjAgriField});
JJ.def({key:'jj_farmhouse_a',name:'Farmhouse A — courtyard and pens',family:'agriculture',row:'Agriculture and storage',w:22,d:20,h:9.2,r:12,cls:'building',plantingSpots:jjAgriSpots('jj_farmhouse_a',[[-9.4,0,7.6],[-7.6,0,7.6],[9.2,0,-3.2]]),tags:{type:['farm','single-family dwelling'],wealth:'poor',lit:false},build:buildJjAgriFarmhouseA});
JJ.def({key:'jj_farmhouse_b',name:'Farmhouse B — dome and roof terrace',family:'agriculture',row:'Agriculture and storage',w:20,d:16,h:9,r:10,cls:'building',plantingSpots:jjAgriSpots('jj_farmhouse_b',[[-6.4,0,4.6],[-5,0,5.2],[6.4,0,5.2],[-4.4,6.62,-3.2]]),tags:{type:['farm','single-family dwelling'],wealth:'poor',lit:false},build:buildJjAgriFarmhouseB});
JJ.def({key:'jj_granary',name:'Granary — beehive silos',family:'agriculture',row:'Agriculture and storage',w:24,d:16,h:10.8,r:12,cls:'building',tags:{type:['farm','infrastructure'],wealth:'civic',lit:false},build:buildJjAgriGranary});
JJ.def({key:'jj_windmill',name:'Windmill',family:'agriculture',row:'Agriculture and storage',w:18,d:18,h:26,r:9,cls:'building',tags:{type:['farm','industry'],wealth:'civic',lit:true},build:buildJjAgriWindmill});
JJ.def({key:'jj_warehouse_a',name:'Warehouse A — barrel vault',family:'storage',row:'Agriculture and storage',w:36,d:24,h:12.8,r:18,cls:'building',tags:{type:['industry','market/shop'],wealth:'middle',lit:false},build:buildJjAgriWarehouseA});
JJ.def({key:'jj_warehouse_b',name:'Warehouse B — row of domes',family:'storage',row:'Agriculture and storage',w:38,d:24,h:11.4,r:19,cls:'building',tags:{type:['industry','market/shop'],wealth:'middle',lit:false},build:buildJjAgriWarehouseB});
