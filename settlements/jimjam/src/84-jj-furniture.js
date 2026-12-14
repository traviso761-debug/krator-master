// Separate Jimjam outdoor and household furniture. Every entry has its own
// inspector class and remains independently placeable through JJFURN.place().
const jjFurnMat={
 water:new THREE.MeshStandardMaterial({color:0x378d94,metalness:.16,roughness:.24}),
 glow:new THREE.MeshStandardMaterial({color:0xffb45a,emissive:0xff641c,emissiveIntensity:1.8,roughness:.32}),
 bronze:new THREE.MeshStandardMaterial({color:0xb77b2d,metalness:.58,roughness:.38})
};
jjFurnMat.water.userData.fam='water';jjFurnMat.glow.userData.fam='glow';jjFurnMat.bronze.userData.fam='gold';
for(const jjK in jjFurnMat){jjFurnMat[jjK].color.convertSRGBToLinear();if(jjFurnMat[jjK].emissive&&jjFurnMat[jjK].emissive.getHex())jjFurnMat[jjK].emissive.convertSRGBToLinear();}
const JJFURN={defs:{},order:[],
 def(jjD){jjD.cls='furniture';jjD.tags=Object.assign({culture:'jimjam',type:jjD.assetType||jjD.key.replace('jj_furn_',''),wealth:'civic',lit:false,setting:'outdoor'},jjD.tags||{});this.defs[jjD.key]=jjD;this.order.push(jjD.key);return jjD;},
 place(jjScene,jjKey,jjX,jjZ,jjRy,jjOptions){return jjPlaceAccessory(jjScene,this,'furniture',jjKey,jjX,jjZ,jjRy,jjOptions);}
};
function jjFurnGlow(jjX,jjY,jjZ,jjScale){jjPut('jj_furn_glow',JJGEO.sphere,jjFurnMat.glow,jjX,jjY,jjZ,jjScale,jjScale,jjScale);}
function jjFurnPoint(G,x,y,z,power,range,on){if(!on)return;const light=new THREE.PointLight(0xff9a42,power,range,2);light.position.set(x,y,z);G.add(light);}
function jjFurnBuildBench(){jjBox(-.72,.3,0,.28,.6,.62,'brickDeep');jjBox(.72,.3,0,.28,.6,.62,'brickDeep');jjBox(0,.68,0,1.9,.2,.72,'terracotta');jjBox(0,1.18,-.25,1.9,.16,.2,'brickDeep');jjBox(0,.98,-.31,.15,.62,.18,'brickDeep');}
function jjFurnBuildFountain(){jjCylinder(0,.2,0,1.75,.4,'marble',undefined,32);jjCylinder(0,.43,0,1.48,.08,'cream',undefined,32);jjPut('jj_furn_water',JJGEO.cyl32,jjFurnMat.water,0,.48,0,1.34,.06,1.34);jjCylinder(0,.78,0,.28,.66,'brickYellow',undefined,32);jjCylinder(0,1.18,0,.82,.22,'marble',undefined,32);jjCylinder(0,1.31,0,.64,.08,'cream',undefined,32);jjCylinder(0,1.55,0,.12,.42,'gold',undefined,16);jjFurnGlow(0,1.83,0,.13);}
function jjFurnBuildStatue(){
 // 3-tier octagonal lotus dais (brickDeep -> terracotta -> marble -> gold collar)
 jjCylinder(0,.14,0,.88,.28,'brickDeep',undefined,8);
 jjCylinder(0,.34,0,.74,.14,'terracotta',undefined,8);
 jjBox(0,.48,0,1.22,.14,1.22,'marble');
 jjCylinder(0,.58,0,.52,.07,'gold',undefined,12);
 // Fluted lower robe column + sculpted waist sash + broad torso & pectoral collar
 jjCylinder(0,1.02,0,.36,.82,'gold',undefined,12);
 for(let k=0;k<8;k++){const a=k*Math.PI/4;jjCylinder(Math.cos(a)*.34,1.02,Math.sin(a)*.34,.055,.78,'brickYellow',undefined,8);}
 jjCylinder(0,1.46,0,.31,.12,'terracotta',undefined,12);
 jjCylinder(0,1.76,0,.35,.52,'gold',undefined,12);
 jjBox(0,1.98,0,.92,.18,.34,'gold');
 jjCylinder(0,2.08,0,.22,.10,'brickYellow',undefined,12);
 // Bent arms holding raised gilt sun-discs
 for(const sx of [-1,1]){
  jjBeam([sx*.44,1.94,0],[sx*.62,1.62,.08],.10,'gold');
  jjBeam([sx*.62,1.62,.08],[sx*.56,1.38,.26],.09,'brickYellow');
  jjPut('jj_furn_statue_disc',JJGEO.cyl16,jjFurnMat.bronze,sx*.56,1.38,.32,.18,.04,.18,undefined,qEuler(Math.PI/2,0,0));
 }
 // Bronze sculpted guardian head, brow-band, tiered mukuta spire, and 9-ray sunburst halo
 jjCylinder(0,2.17,0,.12,.14,'gold',undefined,10);
 jjPut('jj_furn_statue_head',JJGEO.sphere,jjFurnMat.bronze,0,2.39,0,.30,.36,.30);
 jjCylinder(0,2.56,0,.26,.09,'gold',undefined,12);
 jjCylinder(0,2.74,0,.19,.26,'gold',undefined,10);
 jjCylinder(0,2.98,0,.11,.24,'gold',undefined,8);
 jjFurnGlow(0,3.16,0,.085);
 for(let k=0;k<9;k++){
  const a=-Math.PI*.62+k*(Math.PI*1.24)/8;
  jjBeam([Math.sin(a)*.30,2.42+Math.cos(a)*.30,-.16],[Math.sin(a)*.74,2.42+Math.cos(a)*.74,-.16],.042,'gold');
 }
}
function jjFurnBuildBrazier(G,o){jjCylinder(0,.18,0,.48,.36,'brickDeep',undefined,8);jjCylinder(0,.88,0,.16,1.12,'gold',undefined,12);jjCylinder(0,1.58,0,.58,.28,'brickYellow',undefined,12);jjCylinder(0,1.78,0,.42,.18,'gold',undefined,12);if(o&&o.lit!==false){jjFurnGlow(0,2.13,0,.27);jjFurnPoint(G,0,2.1,0,1.15,7,true);}}
function jjFurnBuildOilLamp(G,o){jjCylinder(0,.18,0,.32,.36,'brickDeep',undefined,12);jjCylinder(0,1.45,0,.11,2.55,'gold',undefined,12);jjCylinder(0,2.77,0,.25,.26,'brickYellow',undefined,12);jjCylinder(0,3.07,0,.42,.34,'marble',undefined,16);jjPut('jj_furn_lamp_glass',JJGEO.sphere,jjFurnMat.glow,0,3.1,0,.23,.25,.23);jjCylinder(0,3.31,0,.34,.11,'gold',undefined,16);if(o&&o.lit!==false)jjFurnPoint(G,0,3.1,0,.85,6,true);}
function jjFurnBuildBannerPole(){jjCylinder(0,2.7,0,.12,5.4,'brickDeep',undefined,12);jjCylinder(0,5.45,0,.22,.22,'gold',undefined,12);jjBeam([0,5.05,0],[1.6,5.05,0],.055,'gold');}
function jjFurnBuildPlanter(){jjBox(0,.28,0,1.8,.56,1.15,'terracotta');jjBox(0,.58,0,1.52,.12,.91,'brickDeep');jjBox(0,.67,0,1.34,.08,.72,'ochre');}
function jjFurnBuildPool(){jjBox(0,.18,0,4.6,.36,3.4,'brickDeep');jjBox(0,.39,0,4.82,.18,3.62,'marble');jjPut('jj_furn_pool_water',JJGEO.box,jjFurnMat.water,0,.38,0,4.26,.1,3.06);jjBox(0,.51,0,4.44,.12,3.24,'cream');}
function jjFurnBuildMarketStall(){
 // Grounded stepped brickDeep/brickYellow plinth from y = 0.00 m up to polished marble counter at y = 0.92 m!
 jjBox(0,.09,0,4.34,.18,1.88,'brickDeep');
 jjBox(0,.21,0,4.24,.06,1.78,'brickYellow');
 jjBox(0,.54,0,4.12,.60,1.66,'brickDeep');
 for(const sx of [-1.05,1.05])jjBox(sx,.54,.84,1.62,.38,.04,'ochre');
 jjBox(0,.88,0,4.36,.08,1.90,'marble');
 // Display trays & brass/ceramic bazaar wares on counter
 jjBox(-.95,.96,0,1.55,.08,.68,'woodCarved');jjBox(.95,.96,.05,1.35,.08,.62,'clothWarm');
 for(const [vx,vz,vm] of [[-1.35,-.05,'vessel'],[-.85,.08,'gold'],[-.45,-.06,'vessel'],[.65,.04,'vessel'],[1.22,.06,'gold']])jjCylinder(vx,1.11,vz,.11,.22,vm,undefined,12);
 // Corner carved timber pergola posts grounded cleanly into plinth + brass collars
 const tilt=.136,yRear=2.52,yFront=2.22,ym=(yRear+yFront)/2;
 for(const x of [-1.92,1.92]){
  jjCylinder(x,yRear/2,-.76,.075,yRear,'woodCarved',undefined,12);
  jjCylinder(x,yFront/2,.76,.075,yFront,'woodCarved',undefined,12);
  for(const z of [-.76,.76]){jjCylinder(x,.96,z,.092,.08,'gold',undefined,12);jjCylinder(x,(z<0?yRear:yFront)-.06,z,.092,.08,'gold',undefined,12);}
  jjBeam([x,yRear,-.88],[x,yFront,.88],.048,'wood');
 }
 jjBox(0,yRear-.06,-.76,4.28,.12,.12,'wood');jjBox(0,yFront-.06,.76,4.28,.12,.12,'wood');
 // Sloped striped Jimjam cloth canopy awning + scalloped brocade valance
 const qSlope=qEuler(tilt,0,0),nStripes=7,sw=4.56/nStripes;
 for(let i=0;i<nStripes;i++){
  const sx=-4.56/2+sw*(i+.5),m=i%2===0?'clothWarm':'brocade';
  jjPut('jj_box_'+m,JJGEO.box,JMAT[m],sx,ym+.06,0,sw+.01,.045,2.28,undefined,qSlope);
  jjBox(sx,yFront-.16,1.12,sw-.02,.22,.03,m);
 }
 jjBox(0,yFront-.04,1.13,4.58,.04,.04,'gold');
 for(const sx of [-1,1])jjPut('jj_box_brocade',JJGEO.box,JMAT.brocade,sx*2.27,ym-.05,0,.03,.20,2.24,undefined,qSlope);
}
JJFURN.def({key:'jj_furn_bench',name:'Jimjam carved bench',w:2.3,d:.9,h:1.3,r:1.4,build:jjFurnBuildBench,tags:{type:'bench',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_fountain',name:'Jimjam court fountain',w:3.8,d:3.8,h:2.1,r:2.1,build:jjFurnBuildFountain,tags:{type:'fountain',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_statue',name:'Jimjam sun guardian statue',w:1.8,d:1.8,h:3.3,r:1.4,build:jjFurnBuildStatue,tags:{type:'statue',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_brazier',name:'Jimjam oil brazier',w:1.2,d:1.2,h:2.5,r:.9,build:jjFurnBuildBrazier,tags:{type:'brazier',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_oil_lamp',name:'Jimjam oil lamp',w:.8,d:.8,h:3.5,r:.8,build:jjFurnBuildOilLamp,tags:{type:'lamp',setting:'both'}});
JJFURN.def({key:'jj_furn_banner_pole',name:'Jimjam banner pole',w:2,d:1,h:5.7,r:1.5,build:jjFurnBuildBannerPole,tags:{type:'banner pole',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_planter',name:'Jimjam marble planter',w:2,d:1.4,h:.8,r:1.3,build:jjFurnBuildPlanter,tags:{type:'planter',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_pool',name:'Jimjam reflecting pool',w:5,d:3.8,h:.7,r:3,build:jjFurnBuildPool,tags:{type:'pool',setting:'outdoor'}});
JJFURN.def({key:'jj_furn_market_stall',name:'Jimjam market stall frame',w:4.6,d:2.3,h:2.65,r:2.7,build:jjFurnBuildMarketStall,tags:{type:'market stall',setting:'outdoor'}});
