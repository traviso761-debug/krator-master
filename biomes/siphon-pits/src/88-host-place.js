// ================================================================= HOST — the station's placement (89z runs STATION_BUILD; PLAN.md sections 3 and 7)
// the air as ambient fields (45: AIR_P, AIR_T): core/hazard's thin-air and cold rows read the station's corrected record
if(typeof KHAZ!=='undefined'&&KHAZ.provide){KHAZ.provide('pressure',(x,y,z)=>AIR_P(x,y,z));KHAZ.provide('temperature',(x,y,z)=>AIR_T(x,y,z));}
const GH=(x,z)=>typeof DRAWN_H==='function'?DRAWN_H(x,z):terrainH(x,z);
const DRY=(x,z)=>{const w=waterH(x,z);return w<-1e8||GH(x,z)>w+.3?1:0;};
// STATION 3's wall points for the galls and condensate veils: round the maar, the first steep ground above the talus below the inversion lid
function gallPoints(){const out=[];if(SKEY!=='pitfloor')return out;const n=1800;
 for(let k=0;k<n;k++){reseed(KRAND.hash(9861,k));if(rng()>.45)continue;const a=k/n*TAU,cx=Math.cos(a),cz=Math.sin(a);
  for(let r=L.edgeR-140;r<SITE.maar.r;r+=3){const x=cx*r,z=cz*r,s=SLOPE_AT(x,z);if(s>.55){const y=GH(x,z);if(y>SITE.fog.top-6)break;
   out.push({x,y:y-.2,z,nx:-cx,nz:-cz,tx:-cz,tz:cx,s:rr(.7,1.3)});break;}}}
 return out;}
const STATION_BUILD=function(Q){Q=Q==null?1:Q;let st;
 if(SKEY==='pitfloor'){const camp=PLAN.camp||(()=>1e9);
  st=SIPHON.build({station:'pitfloor',R:SITE.maar.r,quality:Q,heat:HEAT_AT,cap:SIPHON.TREECAP.pitfloor,galls:gallPoints(),
   keep:(x,z)=>DRY(x,z)&&camp(x,z)>12?1:0});}
 else if(SKEY==='terraces'){const lot=PLAN.lot||(()=>1e9),tMean=SITE.temp.mean==null?15:SITE.temp.mean;
  st=SIPHON.build({station:'terraces',R:TERR.R-150,quality:Q,fieldAt:FIELD_OF,braid:PLAN.braid,willow:SITE.willow,heat:()=>tMean,
   keep:(x,z)=>DRY(x,z)&&lot(x,z)>6?1:0});}
 else if(SKEY==='polynya'){const lot=PLAN.lot||(()=>1e9),braid=PLAN.braid||(()=>1e9);
  const lead=(x,z)=>{const dd=L.dOf(x,z),s=L.shoreD(L.aOf(x,z)),sh=smooth(s-SITE.shore.beach-18,s-SITE.shore.beach+4,dd)*smooth(s+4,s-3,dd);
   return Math.max(sh*smooth(2.8,8,HEAT_AT(x,z)),smooth(16,2,braid(x,z))*.75);};
  st=SIPHON.build({station:'polynya',R:TERR.R-150,quality:Q,fieldAt:FIELD_OF,braid,lead,heat:HEAT_AT,willow:[3,26],
   keep:(x,z)=>DRY(x,z)&&lot(x,z)>6?1:0});}
 else if(SKEY==='scarp'){const road=(x,z)=>L.ROAD.at(x,z).d;
  const trough=(x,z)=>clamp(.25+clamp(-L.FROST.h(x,z)/.18,0,1)*.85,0,1)*(1-smooth(.24,.52,SLOPE_AT(x,z)));
  st=SIPHON.build({station:'scarp',R:TERR.R-150,quality:Q,slope:SLOPE_AT,trough,normal:(x,z)=>KF.normal(x,z),keep:(x,z)=>road(x,z)>5?1:0});}
 else{
  const wd=[Math.cos((SITE.wind.dir==null?290:SITE.wind.dir)*Math.PI/180),Math.sin((SITE.wind.dir==null?290:SITE.wind.dir)*Math.PI/180)];
  st=SIPHON.build({station:'arete',R:TERR.R-150,quality:Q,slope:SLOPE_AT,normal:(x,z)=>KF.normal(x,z),grass:.22,
   shelter:(x,z)=>{const n=KF.normal(x,z);return clamp(.35+1.6*(n[0]*wd[0]+n[2]*wd[1]),0,1);},
   keep:(x,z)=>Math.abs(z)<4&&Math.abs(x)<SITE.crest[1]?0:1});}
 st.trees=SIPHON.TREES.length;st.treeRule=SIPHON.treeRule(SKEY,SIPHON.TREES);
 return st;};
