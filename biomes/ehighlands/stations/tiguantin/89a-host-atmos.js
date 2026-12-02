// ================================================================= HOST - the atmosphere (core/atmos), bound: station 7 (replaces src/89a-host-atmos.js)
// The same binding, weather, wind and rain cover as src's (read it there). The station's own air, from nhighlands' station 6: the height fog's dawn
// mist pooled in the gully (its floor ~2,445-2,475 m: STAGE.hfog.mist, a level of its own, where src's sits over the lowest pool, here the spring
// pool high at the gully head), and THE FOG BELT (STAGE.belt, ATMOS.fogBelt): the Lesser Throne's stratus deck, 2,390-2,570 m, so the sheet's top
// stands in the cloud and the spur's crown just above it. ?hfog=0 no height fog, ?belt=0 no belt.
ATMOS.bindHost({THREE,scene,camera,renderer,ticks:TICKS,ground:(x,z)=>terrainH(x,z),hour:()=>typeof KHOST!=='undefined'&&KHOST.host&&KHOST.host.clock?KHOST.host.clock.hour:13,seed:8110,viewH:()=>innerHeight});
ATMOS.bindWeather({climate:STAGE.climate||{wet:true},sun,hemi:scene.children.find(o=>o.isHemisphereLight),grounds:[MAT_GROUND]});
BIO.bindAtmosWind();
const AIR=(function(){const Q=new URLSearchParams(location.search),out={hfog:false,raincover:false};
 if(Q.get('hfog')!=='0'&&ATMOS.heightFog){const HF=STAGE.hfog||{};
  ATMOS.heightFog({falloff:HF.falloff==null?1/850:HF.falloff,shape:'exp',compress:[4000,5000],sun:.35,sky:.35,mist:HF.mist||undefined});
  if(STAGE.belt&&Q.get('belt')!=='0'&&ATMOS.fogBelt){const B=STAGE.belt;try{window._belt=ATMOS.fogBelt({y0:B.y0,y1:B.y1,windward:B.windward,density:B.density==null?.0008:B.density,depth:B.depth==null?60:B.depth,lee:.3,rise:.5,
   extent:[-TERR.R*2,-TERR.R*2,TERR.R*2,TERR.R*2],res:128,steps:6});out.belt=true;}catch(e){reportErr('fog belt: '+e.stack);}}
  ATMOS.heightFogScene(scene);out.hfog=true;}
 if(ATMOS.rainCover){try{out.raincover=!!ATMOS.rainCover({renderer});}catch(e){reportErr('rain cover: '+e.stack);}}
 return out;})();
