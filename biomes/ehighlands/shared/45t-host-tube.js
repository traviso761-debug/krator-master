// ================================================================= HOST — tube_lesser_06, ONE record for the two stations that cut a skylight into it
// Station 3 (the Lesser Throne, stations/lesser) and station 7 (the Tiguantin cloud-terraces, stations/tiguantin) both open a skylight into the same
// lava tube: the Lesser Throne Buried Archive Tube of scale model 5.1 (tools/scale-model/model/data/tubes.json: 15 x 10 m, 77 km, depth_m 65, in tuff
// and basalt, region rmucd8b2jn3d6), whose cavern cav_monks_archive (140 x 90 x 22 m, a 16 m skylight) is the First Monastery the eruption buried
// (LORE.md 6.15). Both stations read this one record (station.json "paths"), so the two pages agree on the tube: its id, its section, its line and
// the two skylights on it. Plain data and small functions (no three.js, no DOM).
//   THE LINE     the model's polyline (2 km a pixel; edit 43, key 5.1e42, 2026-11-30: rerouted so the archive lies under Tiguantin Viejo in the
//                cloud forest): from the Lesser Throne's vent (1130, 854) WSW down the flank, then west under the plateau's shoulder to the
//                archive at its end (1093, 860), where the escarpment falls to the cloud forest. Eight points, a run measured from the vent
//   A PAGE       local(origin, off): the segment nearest the page's origin (5.1 px) in the page's own metres (x east, z south), laid `off` m to
//                its n side (n = [-dir.z, dir.x]: north of station 7's westward segment; a pixel is 2 km, so a station lays the tube where
//                its ground puts the tibasalt, never more than half a pixel off); at(u) and u() in the run from the vent, d() the lay
//   SKYLIGHTS    each a collapse of the tube's roof, a little wider than the tube: r its radius at the lip, roof the rock over the tube there
//                (the depth of the hole is roof + the tube's height); `u` where it lies along the line, from the vent, and `off` the station's lay
const TUBE_L06=(function(){const M=2000,PX=[[1130,854],[1126,857],[1121,859],[1116,860],[1111,860],[1105,860],[1099,860],[1093,860]];
 const SEG=[];let run=0;
 for(let i=0;i<PX.length-1;i++){const a=PX[i],b=PX[i+1],dx=(b[0]-a[0])*M,dz=(b[1]-a[1])*M,L=Math.hypot(dx,dz),dir=[dx/L,dz/L];
  SEG.push({a,dir,n:[-dir[1],dir[0]],L,u0:run,bearing:Math.atan2(dir[0],-dir[1])*180/Math.PI});run+=L;}
 const T={id:'tube_lesser_06',name:'Lesser Throne Buried Archive Tube',region:'rmucd8b2jn3d6',rock:'tuff_and_basalt',state:'buried_vault',w:15,h:10,km:77,depthM:65,
  mPerPx:M,px:PX,vent:PX[0],seg:SEG,len:run,
  cavern:{id:'cav_monks_archive',name:'Entombed First Monastery Lava-Tube Vaults',px:[1093,860],span:[140,90],h:22,skylightM:16},
  skylights:{
   lesser:{id:'lesser-skylight',station:'lesser',name:'The skylight of the buried archive (tube_lesser_06)',u:3450,off:0,r:11,roof:4},
   tiguantin:{id:'tiguantin-skylight',station:'tiguantin',name:'The skylight (a 16 m collapse through the tibasalt roof of tube_lesser_06)',off:176,r:8,rim:3,roof:9}}};
 // the segment nearest a point in 5.1 px (its projection clamped to the segment), and the segment holding a run u
 T.segAt=o=>{let best=0,bd=1e18;SEG.forEach((S,k)=>{const px=(o[0]-S.a[0])*M,pz=(o[1]-S.a[1])*M,t=Math.max(0,Math.min(S.L,px*S.dir[0]+pz*S.dir[1])),
   ex=px-S.dir[0]*t,ez=pz-S.dir[1]*t,d2=ex*ex+ez*ez;if(d2<bd){bd=d2;best=k;}});return best;};
 T.segOfRun=u=>{for(let k=0;k<SEG.length;k++)if(u<=SEG[k].u0+SEG[k].L)return k;return SEG.length-1;};
 // a segment in a page's metres about its origin o (5.1 px): a the point of run 0 on the segment's own line, so at(u) and u() read the run
 // from the vent while u lies on this segment; d() the lay off the model's line, minus the page's own lay
 T.local=(o,off,k)=>{off=off||0;k=k==null?T.segAt(o):k;const S=SEG[k],dir=S.dir,n=S.n,
   a=[(S.a[0]-o[0])*M+n[0]*off-dir[0]*S.u0,(S.a[1]-o[1])*M+n[1]*off-dir[1]*S.u0];
  return{a,dir,n,off,seg:k,bearing:S.bearing,at:u=>[a[0]+dir[0]*u,a[1]+dir[1]*u],u:(x,z)=>(x-a[0])*dir[0]+(z-a[1])*dir[1],d:(x,z)=>(x-a[0])*n[0]+(z-a[1])*n[1]};};
 // a point in a page's metres (about origin o) as a run from the vent and a lay off the model's line, on the nearest segment
 T.runOf=(o,x,z)=>{const q=[o[0]+x/M,o[1]+z/M],L=T.local(o,0,T.segAt(q));return{u:L.u(x,z),d:L.d(x,z),seg:L.seg};};
 // a station's skylight in its page's metres (and its depth)
 T.skylight=(key,o)=>{const S=T.skylights[key],Lp=S.u==null?T.local(o,S.off):T.local(o,S.off,T.segOfRun(S.u));const p=S.u==null?null:Lp.at(S.u);
  return Object.assign({},S,p?{x:p[0],z:p[1]}:{},{d:S.roof+T.h,line:Lp});};
 return T;})();
