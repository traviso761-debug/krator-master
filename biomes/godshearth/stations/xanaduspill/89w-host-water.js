// ================================================================= HOST — Spillway Gorge cataract water (`xanaduspill`; PLAN.md section 7)
const GH_LIN=c=>new THREE.Color(c).convertSRGBToLinear();
const SPILL_WATER=(function(){
 try{
  const pools=GH_SPILL_POOLS.map(p=>{
   const poly=[];for(let k=0;k<36;k++){const a=k/36*TAU,r=p.r*(1+.06*Math.sin(a*3)+.04*Math.cos(a*6));poly.push([p.x+Math.cos(a)*r,p.z+Math.sin(a)*r]);}
   REGISTER({name:p.name,x:p.x,z:p.z,y:p.y-2,r:p.r+4,h:8});
   return WATER.still({name:p.name,level:p.y,poly});
  });
  const falls=[];
  for(let i=0;i<GH_SPILL_POOLS.length-1;i++){
   const a=GH_SPILL_POOLS[i],b=GH_SPILL_POOLS[i+1],dx=b.x-a.x,dz=b.z-a.z,dl=Math.hypot(dx,dz)||1,ux=dx/dl,uz=dz/dl;
   const lx=a.x+ux*a.r*.92,lz=a.z+uz*a.r*.92,px=-uz*9,pz=ux*9;
   falls.push(WATER.fall({name:'Spillway cataract drop '+(i+1),lip:[[lx-px,lz-pz,a.y],[lx+px,lz+pz,a.y]],dir:[ux,uz],speed:1.15,drop:a.y-b.y,
    foot:[b.x-ux*b.r*.82,b.z-uz*b.r*.82,b.y],fit:true,spread:.78}));
  }
  const P=WATER.drawPools(pools,{name:'Spillway mineral cataract pools',color:0xffffff,roughness:.05,metalness:.06,envMapIntensity:.58,renderOrder:1,pick:true,
   gradient:{centre:GH_LIN(0x14928a).getHex(),rim:GH_LIN(0xe8dec2).getHex(),power:1.25}});
  const F=WATER.drawFalls(falls,{name:'Spillway mineral cataract falls',color:GH_LIN(0xf0f8f4),opacity:.82,rowStep:.45,cols:10,spray:true,plunge:true,renderOrder:3});
  return{pools:P,falls:F};
 }catch(e){reportErr('spillway water: '+e.stack);return null;}
})();
window._water={terraces:true,creek:false,pools:GH_SPILL_POOLS.length,poolMeshes:SPILL_WATER?1:0,springs:LAYOUT.springs.length,lake:false};
