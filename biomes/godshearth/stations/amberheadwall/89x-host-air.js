// ================================================================= HOST — Amber Headwall air & katabatic source (`amberheadwall`; PLAN.md sections 3, 7)
const GH_AIR=(function(){
 const q=new URLSearchParams(location.search);
 const season=()=>{const C=typeof KHOST!=='undefined'&&KHOST.host&&KHOST.host.clock;return C&&C.season?C.season().summer:0;};
 const hour=()=>{const C=typeof KHOST!=='undefined'&&KHOST.host&&KHOST.host.clock;return C&&C.hour!=null?C.hour:15.6;};
 const air=(x,y,z,s,h)=>{const m=4.0+8.0*s,day=Math.cos((h-15)/24*TAU);return m+8.5*day-6*Math.max(0,y)/1000;};
 const at=(x,y,z,s,h)=>{const g=terrainH(x,z),a=air(x,y,z,s,h),warm=Math.max(GH_HEAT(x,z),GEYSER.at(x,z).T);return y-g<3?Math.max(a,mix(warm,a,smooth(0,3,y-g))):a;};
 if(typeof KHAZ!=='undefined'&&KHAZ.provide)KHAZ.provide('temperature',(x,y,z)=>at(x,y,z,season(),hour()));
 let snow=null;
 if(q.get('snow')!=='0'&&ATMOS.snowCover&&ATMOS.snowBare){try{
  const S=TERR.R*1.1,cell=8,nx=Math.ceil(2*S/cell)+1,data=new Uint8Array(nx*nx),t0=STATION_SITE.amb+3,sf=3;
  for(let j=0;j<nx;j++)for(let i=0;i<nx;i++){const x=-S+i*cell,z=-S+j*cell,T=Math.max(GH_HEAT(x,z),GEYSER.at(x,z).T);data[j*nx+i]=Math.round(255*(1-smooth(t0,t0+sf,T)));}
  ATMOS.snowBare({x0:-S,z0:-S,cell,nx,nz:nx,data});
  snow=ATMOS.snow||null;if(snow&&q.get('snow')==='1')snow.depth=1;
 }catch(e){reportErr('snow: '+e.stack);}}
 let steam=null;
 try{
  const em=GH_FUM.map(f=>[f.x,terrainH(f.x,f.z)+.5,f.z,'steam']);
  GH_POOLS.forEach(p=>{for(let k=0;k<5;k++){const a=k/5*TAU;em.push([p.x+Math.cos(a)*p.r*.5,p.y+.3,p.z+Math.sin(a)*p.r*.5,'steam']);}});
  steam=ATMOS.smokeGroups?ATMOS.smokeGroups({vents:{emitters:em,n:24,k:1.0}}):ATMOS.smoke(em,{n:24});
 }catch(e){reportErr('steam: '+e.stack);}
 let kat=null;try{if(ATMOS.katabatic)kat=ATMOS.katabatic({hour,down:[0,1],speed:1.9,daySpeed:.65});}catch(e){reportErr('katabatic: '+e.stack);}
 const frostOn=q.get('frost')!=='0'&&!!(ATMOS.U&&ATMOS.U.snowBase);
 const frostK=(T,cloud,rain)=>.38*smooth(1.5,-5,T)*(1-smooth(.3,.8,cloud||0))*((rain||0)>.2?0:1);
 const frost=()=>{const W=ATMOS.W||{};return frostOn?frostK(air(400,1,300,season(),hour()),W.cloud,W.rain):0;};
 return{air,at,season,hour,snow,steam,kat,frost,frostK,frostOn};
})();
const GH_WORK={value:0};
tick(()=>{
 const d=new THREE.Vector3().subVectors(sun.position,sun.target.position).normalize(),alt=Math.asin(clamp(d.y,-1,1))*180/Math.PI;
 const t=ATMOS.clock?ATMOS.clock.t||0:0;
 if(GH_AIR.frostOn)ATMOS.U.snowBase.value=GH_AIR.frost();
 if(typeof HEARTH==='undefined')return;
 const hid=ATMOS.sunHidden?ATMOS.sunHidden(t):0,W=ATMOS.W||null;
 GH_WORK.value=HEARTH.work(t,{sunAlt:sun.intensity<.02?-20:alt,hidden:hid,W:W?{cloud:W.cloud==null?0:W.cloud}:null,atm:.96});
 BIO.breathState('hearths').value=GH_WORK.value;
});
