// ================================================================= HOST — Climax Grove water (`climaxgrove`; PLAN.md section 7)
// The boiling solfatara cauldrons and geysers are drawn by the geyser kit (`WATER.spring`, `WATER.geyser`); a warm geothermal runoff tarn pools in the
// south-east depression where the merged fissure channels collect before seeping into the obsidian talus.
const GH_LIN=c=>new THREE.Color(c).convertSRGBToLinear();
const GROVE_POOL=(function(){
 try{
  const poly=[];const N=36,cx=180,cz=210,lv=terrainH(cx,cz)+.42;
  for(let k=0;k<N;k++){const a=k/N*TAU,r=28+5*Math.sin(a*3+.7)+3*Math.cos(a*5);poly.push([cx+Math.cos(a)*r,cz+Math.sin(a)*r]);}
  const S=WATER.still({name:'Solfatara warm runoff tarn',level:lv,poly});
  const P=WATER.drawPools([S],{name:'Solfatara warm runoff tarn',color:0xffffff,roughness:.05,metalness:.06,envMapIntensity:.55,renderOrder:1,pick:true,
   gradient:{centre:GH_LIN(0x14829e).getHex(),rim:GH_LIN(0xd8ccb0).getHex(),power:1.3}});
  REGISTER({name:'Solfatara warm runoff tarn',x:cx,z:cz,y:lv-2,r:36,h:6});
  return P;
 }catch(e){reportErr('grove pool: '+e.stack);return null;}
})();
window._water={terraces:false,creek:false,pools:1,poolMeshes:GROVE_POOL?1:0,springs:LAYOUT.springs.length,lake:false};
