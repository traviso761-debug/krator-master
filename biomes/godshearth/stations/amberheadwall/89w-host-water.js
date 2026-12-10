// ================================================================= HOST — Amber Headwall water (`amberheadwall`; PLAN.md section 7)
// Meltwater waterfall cascading down the Godthrone radial gully into 3 steaming cliff-foot jade-iron travertine mixing pools.
const GH_LIN=c=>new THREE.Color(c).convertSRGBToLinear();
const HEADWALL_WATER=(function(){
 try{
  const pools=GH_POOLS.map(p=>{
   const poly=[];for(let k=0;k<36;k++){const a=k/36*TAU,r=p.r*(1+.05*Math.sin(a*4)+.03*Math.cos(a*7));poly.push([p.x+Math.cos(a)*r,p.z+Math.sin(a)*r]);}
   REGISTER({name:p.name,x:p.x,z:p.z,y:p.y-2,r:p.r+4,h:8});
   return WATER.still({name:p.name,level:p.y,poly});
  });
  const topY=terrainH(-12,-365);
  const falls=[
   WATER.fall({name:'Godthrone gully meltwater cascade',lip:[[-21,-365,topY],[-3,-365,topY]],dir:[0,1],speed:1.35,drop:Math.max(12,topY-GH_POOLS[0].y),foot:[-12,-225,GH_POOLS[0].y],fit:true,spread:.8}),
   WATER.fall({name:'Upper mixing-pool spill curtain',lip:[[-18,GH_POOLS[0].z+GH_POOLS[0].r*.92,GH_POOLS[0].y],[0,GH_POOLS[0].z+GH_POOLS[0].r*.92,GH_POOLS[0].y]],dir:[.2,1],speed:.95,drop:GH_POOLS[0].y-GH_POOLS[1].y,foot:[0,GH_POOLS[1].z-GH_POOLS[1].r*.75,GH_POOLS[1].y],fit:true,spread:.7}),
   WATER.fall({name:'Lower mixing-pool spill curtain',lip:[[-6,GH_POOLS[1].z+GH_POOLS[1].r*.92,GH_POOLS[1].y],[10,GH_POOLS[1].z+GH_POOLS[1].r*.92,GH_POOLS[1].y]],dir:[-.25,1],speed:.95,drop:GH_POOLS[1].y-GH_POOLS[2].y,foot:[-10,GH_POOLS[2].z-GH_POOLS[2].r*.75,GH_POOLS[2].y],fit:true,spread:.7})
  ];
  const P=WATER.drawPools(pools,{name:'Ring-fault cliff-foot mixing pools',color:0xffffff,roughness:.05,metalness:.06,envMapIntensity:.58,renderOrder:1,pick:true,
   gradient:{centre:GH_LIN(0x1694b2).getHex(),rim:GH_LIN(0xe8dcc2).getHex(),power:1.25}});
  const F=WATER.drawFalls(falls,{name:'Ring-fault headwall falls',color:GH_LIN(0xf2f8f8),opacity:.82,rowStep:.5,cols:10,spray:true,plunge:true,renderOrder:3});
  return{pools:P,falls:F};
 }catch(e){reportErr('headwall water: '+e.stack);return null;}
})();
window._water={terraces:true,creek:false,pools:GH_POOLS.length,poolMeshes:HEADWALL_WATER?1:0,springs:LAYOUT.springs.length,lake:false};
