// ================================================================= HOST — tube_lesser_06, ONE record for the two stations that cut a skylight into it
// Station 3 (the Lesser Throne, stations/lesser) and station 7 (the Tiguantin cloud-terraces, stations/tiguantin) both open a skylight into the same
// lava tube: the Lesser Throne Buried Archive Tube of scale model 5.1 (tools/scale-model/model/data/tubes.json: 15 x 10 m, 38 km, depth_m 65, in tuff
// and basalt, region rmucd8b2jn3d6), whose cavern cav_monks_archive (140 x 90 x 22 m) is the First Monastery the eruption buried (LORE.md 6.15).
// Both stations read this one record (station.json "paths"), so the two pages agree on the tube: its id, its section, its line and the two
// skylights on it. Plain data and two small functions (no three.js, no DOM).
//   THE LINE     the model's polyline (2 km a pixel), run back up-tube 3 px to the Lesser Throne's vent (1130, 854), where it starts: it passes
//                150 m from the vent and runs ESE (bearing 118) down the flank and under the shoulder
//   A PAGE       local(origin, off): the line in a page's own metres (x east, z south) about its origin in 5.1 px, laid `off` m to the line's SW
//                side (a pixel is 2 km: a station lays the tube where its ground puts the tibasalt, never more than half a pixel off)
//   SKYLIGHTS    each a collapse of the tube's roof, a little wider than the tube: r its radius at the lip, roof the rock over the tube there
//                (the depth of the hole is roof + the tube's height); `u` where it lies along the line, from the vent, and `off` the station's lay
const TUBE_L06=(function(){const M=2000,PX=[[1133,855.5],[1138,858],[1144.5,861.5],[1151,865]],d=[PX[3][0]-PX[0][0],PX[3][1]-PX[0][1]],L=Math.hypot(d[0],d[1]),dir=[d[0]/L,d[1]/L],n=[-dir[1],dir[0]];
 const T={id:'tube_lesser_06',name:'Lesser Throne Buried Archive Tube',region:'rmucd8b2jn3d6',rock:'tuff_and_basalt',state:'buried_vault',w:15,h:10,km:38,depthM:65,
  mPerPx:M,px:PX,vent:[1130,854],dir,n,bearing:Math.atan2(dir[0],-dir[1])*180/Math.PI,
  cavern:{id:'cav_monks_archive',name:'Entombed First Monastery Lava-Tube Vaults',px:[1138,858],span:[140,90],h:22},
  skylights:{
   lesser:{id:'lesser-skylight',station:'lesser',name:'The skylight of the buried archive (tube_lesser_06)',u:3450,off:0,r:11,roof:4},
   tiguantin:{id:'tiguantin-skylight',station:'tiguantin',name:'The skylight (a 16 m collapse through the tibasalt roof of tube_lesser_06)',off:176,r:8,rim:3,roof:9}}};
 // the line in a page's metres: a its foot at the vent's nearest point, at(u) u metres down-tube from there, u() and d() a point's run and lay
 T.local=(o,off)=>{off=off||0;const p0=[(PX[0][0]-o[0])*M+n[0]*off,(PX[0][1]-o[1])*M+n[1]*off],v=[(T.vent[0]-o[0])*M,(T.vent[1]-o[1])*M],
   u0=(v[0]-p0[0])*dir[0]+(v[1]-p0[1])*dir[1],a=[p0[0]+dir[0]*u0,p0[1]+dir[1]*u0];
  return{a,dir,n,off,at:u=>[a[0]+dir[0]*u,a[1]+dir[1]*u],u:(x,z)=>(x-a[0])*dir[0]+(z-a[1])*dir[1],d:(x,z)=>(x-a[0])*n[0]+(z-a[1])*n[1]};};
 // a station's skylight in its page's metres (and its depth)
 T.skylight=(key,o)=>{const S=T.skylights[key],Lp=T.local(o,S.off);const p=S.u==null?null:Lp.at(S.u);return Object.assign({},S,p?{x:p[0],z:p[1]}:{},{d:S.roof+T.h,line:Lp});};
 return T;})();
