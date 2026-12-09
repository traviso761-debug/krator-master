// ================================================================= 69w. SHELL: Brutalist "Scrap Uruk-Hai" & Clamshell Palette
// [draw]. Locked 1:1 to iziz_subjects.py Region 5 (`shell`) and PROPOSAL-IZIZ-EXCLAVES.md §3.2:
//   - 10–18 deg battered raw board-formed ferrocrete (#58544e) & Steampits sulfur-streaked concrete (#666052)
//   - dark vitrified fireclay brick (#422b24) & cyclopean slag-basalt plinths (#2e2d2b)
//   - soot-blackened parkerized angular slab-iron (#36383b / #26282b), forged antique bronze (#a38148)
//   - oxblood-vermilion (#a6361e), burnt redlead (#c45e2c) hazard chevrons, stark lime-white (#ebe7dc) stencils
//   - Ancient fluted ceramic-white clamshell valves (#eae5db) with modeled dark soffits (#5a5246), rust & moss.

const SHLPAL={
 ferrocrete:[0x58544e,0x524e48,0x605b53],
 sulfurConc:[0x666052,0x6c654f,0x5e594b],
 fireclay:[0x422b24,0x4b3128,0x39241e],
 slag:[0x2e2d2b,0x262523,0x353330],
 slabIron:[0x484c52,0x4e5259,0x40444a],
 darkIron:[0x303338,0x282b2f],
 slateIron:[0x62666e,0x6e737c],
 bronze:[0xb28d50,0xb88a48,0xa38148],
 oxblood:[0xa6361e,0x8f2c18],
 redlead:[0xc45e2c,0xb85226],
 lime:[0xebe7dc,0xe2ddd0],
 shellWhite:[0xeae5db,0xe0d9cc,0xd8d0c0],
 shellSoffit:[0x5a5246,0x4d463b],
 shellRust:[0x9c552b,0x854422],
 moss:[0x3d5c31,0x4b6e38,0x2f4a26],
 timber:[0x4a382b,0x3e2f24]
};

MAT.shlConc=MAT.concrete.clone();MAT.shlConc.color.set(0xffffff);MAT.shlConc.roughness=.95;vWorldUV(MAT.shlConc,.25);
MAT.shlBrick=MAT.stone.clone();MAT.shlBrick.color.set(0xffffff);MAT.shlBrick.roughness=.90;vWorldUV(MAT.shlBrick,.45);
MAT.shlSlab=new THREE.MeshStandardMaterial({map:TEX.concrete,color:0xffffff,roughness:.56,metalness:.36,side:DS});vWorldUV(MAT.shlSlab,.5);
MAT.shlBronze=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.40,metalness:.38,side:DS});
MAT.shlShell=MAT.white.clone();MAT.shlShell.color.set(0xffffff);MAT.shlShell.roughness=.74;MAT.shlShell.metalness=.08;MAT.shlShell.side=DS;vWorldUV(MAT.shlShell,.125);
MAT.shlSoffit=MAT.concrete.clone();MAT.shlSoffit.color.set(0xffffff);MAT.shlSoffit.roughness=.96;MAT.shlSoffit.side=DS;vWorldUV(MAT.shlSoffit,.2);

// Parametric fluted bivalve clamshell valve: rear hinge umbo at z = -0.5, cantilevered scalloped mouth at z = +0.5, y in 0..1.
function shlMakeClamGeo(nFlutes,nu,nv,soffit,shard){
 const pos=[],uv=[],idx=[];
 const thSpan=shard?.92:Math.PI*.94,v0=shard?.28:0;
 const pt=(iu,iv)=>{
  const u=iu/nu,fv=iv/nv,v=v0+(1-v0)*fv;
  const th=(u-.5)*thSpan;
  const fl=Math.cos(nFlutes*(u-.5)*Math.PI);
  const sc=1+(shard?.055:.044)*fv*fl;
  let x,z,y;
  if(shard){
   x=(u-.5)/.98*sc;
   z=(fv-.5)*sc;
   const archU=Math.cos(th*1.35),archV=Math.sin((.22+.68*fv)*Math.PI);
   y=Math.max(0,archU*(.35+.52*archV)+.08*(.5+.5*fl));
  }else{
   x=(.11*(u-.5)*2*(1-v)+.5*Math.sin(th)*v)*sc;
   z=-.5+(.24+.76*Math.cos(th*.82))*v*sc;
   const archU=Math.max(.12,Math.cos(th*.92)),archV=Math.sin(v*Math.PI*.74);
   const ridge=.072*Math.sin(v*Math.PI*.92)*(.5+.5*fl);
   y=Math.max(0,archV*(.28+.70*archU)+ridge);
  }
  if(soffit)y=Math.max(0,y-(.07+.05*(1-fv)));
  return[x,y,z];
 };
 for(let iv=0;iv<=nv;iv++){
  for(let iu=0;iu<=nu;iu++){
   const p=pt(iu,iv);
   pos.push(p[0],p[1],p[2]);
   uv.push(iu/nu*4,iv/nv*3);
  }
 }
 const stride=nu+1;
 for(let iv=0;iv<nv;iv++){
  for(let iu=0;iu<nu;iu++){
   const a=iv*stride+iu,b=a+1,c=a+stride+1,d=a+stride;
   if(soffit)idx.push(a,b,c,a,c,d);
   else idx.push(a,c,b,a,d,c);
  }
 }
 const g=new THREE.BufferGeometry();
 g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));
 g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
 g.setIndex(idx);
 g.computeVertexNormals();
 return g;
}

// Spiked triangular Uruk gusset plate (right triangle in yz plane, extruded thin in x)
function shlMakeGussetGeo(){
 const s=new THREE.Shape();s.moveTo(0,0);s.lineTo(0,1);s.lineTo(1,0);s.lineTo(0,0);
 const g=new THREE.ExtrudeGeometry(s,{depth:1,bevelEnabled:false});
 g.translate(-.5,0,-.5);g.rotateY(Math.PI/2);
 g.computeVertexNormals();
 return g;
}

const SHL_BATTER14=vnWedgeGeo(.78,.78);
const SHL_SPIKE=new THREE.ConeGeometry(1,1,4).translate(0,.5,0);
const SHL_VALVE_TOP=shlMakeClamGeo(9,26,10,false,false);
const SHL_VALVE_SOFFIT=shlMakeClamGeo(9,26,10,true,false);
const SHL_SHIELD_TOP=shlMakeClamGeo(3,12,6,false,true);
const SHL_SHIELD_SOFFIT=shlMakeClamGeo(3,12,6,true,true);
const SHL_GUSSET=shlMakeGussetGeo();

kdef('shlConc',VBOX,MAT.shlConc);
kdef('shlBatterC',SHL_BATTER14,MAT.shlConc);
kdef('shlBrick',VBOX,MAT.shlBrick);
kdef('shlBatterB',SHL_BATTER14,MAT.shlBrick);
kdef('shlSlag',VBOX,MAT.stone);
kdef('shlBatterSlag',SHL_BATTER14,MAT.stone);
kdef('shlSlab',VBOX,MAT.shlSlab);
kdef('shlBronze',VBOX,MAT.shlBronze);
kdef('shlBronzeCyl',VPOST,MAT.shlBronze);
kdef('shlSpike',SHL_SPIKE,MAT.shlSlab);
kdef('shlGusset',SHL_GUSSET,MAT.shlSlab);
kdef('shlValveTop',SHL_VALVE_TOP,MAT.shlShell);
kdef('shlValveRust',SHL_VALVE_TOP,MAT.rust);
kdef('shlValveSoffit',SHL_VALVE_SOFFIT,MAT.shlSoffit);
kdef('shlShieldTop',SHL_SHIELD_TOP,MAT.shlShell);
kdef('shlShieldSoffit',SHL_SHIELD_SOFFIT,MAT.shlSoffit);
