// ================================================================= HOST — wadi pools, seep-tarn pools and brine dishes (core/water)
// The wadi records' pools, the warm seep tarn's shallow pools and the terminal salt pan's pink brine pools drawn as WATER.still.
{const env=new THREE.Scene(),WENV={environment:null};
 env.add(new THREE.Mesh(sky.geometry,sky.material));{const g=giant.clone();g.position.copy(giantDir).multiplyScalar(GIANT_DIST);env.add(g);}
 ATMOS.skylight({renderer,sky:env,scene:WENV,ground:()=>new THREE.Color(0x6a5a4a)});}
const lin=h=>new THREE.Color(h).convertSRGBToLinear();
const circ=(x,z,r,n)=>{const p=[];for(let k=0;k<n;k++){const a=k/n*TAU;p.push([x+Math.cos(a)*r,z+Math.sin(a)*r]);}return p;};
const FRESH_POOLS=POOLS.filter(P=>!P.brine),BRINE_LIST=POOLS.filter(P=>P.brine);
const POOL_STILLS=FRESH_POOLS.map((P,i)=>WATER.still({name:(P.seep?'A warm seep pool ':'A wadi pool ')+(i+1),level:P.l,poly:circ(P.x,P.z,P.r*1.05,16)}));
const BRINE_STILLS=BRINE_LIST.map((P,i)=>WATER.still({name:'A halophilic brine pool '+(i+1),level:P.l,poly:circ(P.x,P.z,P.r*1.05,16)}));
const POOL_DRAW=POOL_STILLS.length?WATER.drawPools(POOL_STILLS,{color:lin(0x52523e),roughness:.1,metalness:.04,envMapIntensity:.35,renderOrder:1,pick:true,name:'Wadi and seep pools'}):null;
const BRINE_DRAW=BRINE_STILLS.length?WATER.drawPools(BRINE_STILLS,{color:lin(0x9e5868),roughness:.08,metalness:.06,envMapIntensity:.4,renderOrder:1,pick:true,name:'Halophilic brine pools'}):null;
if(POOL_DRAW)POOL_DRAW.mesh.userData.inspectLabel='A shallow pool (wadi floodwater and seep tarn)';
if(BRINE_DRAW)BRINE_DRAW.mesh.userData.inspectLabel='A pink brine pool (colored by the salt colony\'s brine film)';
window._water={pools:POOL_STILLS.length+BRINE_STILLS.length,brine:BRINE_STILLS.length};
if(WATER.breakupAll&&new URLSearchParams(location.search).get('breakup')!=='0'){try{WATER.breakupAll();}catch(e){reportErr('breakup: '+e.stack);}}
