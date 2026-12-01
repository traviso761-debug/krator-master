// ================================================================= HOST — the station's placement (89z runs STATION_BUILD; PLAN.md sections 7 and 12)
// The battery's 18 native species on the strand (GALV.place), handed the host's water, acid, flood, brine, iron-hat and season; then the Rift's
// savannah trees on neutral hills past the acid (87-host-kin.js).
const STORE_AT=(function(){const memo=new Map();return(x,z)=>{const y=Math.round(OVER(x,terrainH(x,z),z)*100);if(!memo.has(y))memo.set(y,GALV_PHYS.store(y/100,{day:DAY,amp:SWING}));return memo.get(y);};})();
const STATION_BUILD=function(Q){Q=Q==null?1:Q;const st={};
 BIO.cur='galvanic/strand';
 Object.assign(st,GALV.build({R:TERR.R-120,quality:Q,ph:PH_AT,flood:FLOOD_AT,store:STORE_AT,hat:HAT_AT,brine:SITE.shore!==false||!!DP,
  streams:STREAMS,mounds:MOUNDS.length?MOUNDS:SEEPS,seeps:SEEPS,deep:DP?{x:DP.x,z:DP.z,r:DP.r}:null,spires:typeof CHIMNEYS!=='undefined'?CHIMNEYS:null,
  world:SKEY==='strand'?null:'galvanic/'+SKEY,keep:HILL?(x,z)=>PH_AT(x,z)<5.0&&HAT_AT(x,z)<.12?1:0:(x,z)=>PH_AT(x,z)<5.0?1:0}));
 try{st.kin=growKin();}catch(e){reportErr('kin: '+e.stack);}
 BIO.cur=null;return st;};
