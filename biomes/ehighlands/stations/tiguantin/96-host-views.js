// ================================================================= HOST — station 7's preset views, its negatives' points, its own checks (the Tiguantin cloud-terraces)
// From nhighlands' station 6 (its 98-host-station-take.js). Each check with a broken input that must fail. core/ruins' own check (every stone of the
// terraces and of the First Monastery's cells stands on the ground or on stone, every fallen stone lies on its lowest points) runs in every verify
// (KRUINS.watch, 89zt). The page opens at the sky's dawn (06:00), so the fog belt's view needs no light mode of its own.
const VIEWS=(function(){const T=TIG,P=(s,t)=>T.xzOf(s,t),G=terrainH,K0=SITE.knolls[0],o={};const add=(k,v)=>{o[k]=v;};
 // the plan's framing: from the spur's gully side, looking NNW across the gully to the half-exhumed terraces, the red line, the cliff, the sheet beyond
 {const c=P(-112,T.TS(-112)+96),t=P(30,T.TS(30)-60);add('Across the gully to the terraces',[c[0],G(c[0],c[1])+4,c[1],t[0],T.C(30)-5,t[1]]);}
 {const c=P(-60,T.TS(-60)-28),t=P(30,T.TS(30)-T.G);add('The terraces under the red line',[c[0],G(c[0],c[1])+1.7,c[1],t[0],T.C(30)+3,t[1]]);}
 {const c=P(-10,T.TS(-10)-T.G+3),t=P(60,T.TS(60)-T.G-2);add('The column at the cliff foot',[c[0],G(c[0],c[1])+1.7,c[1],t[0],T.C(60)+8,t[1]]);}
 {const S=T.SKY,a=Math.atan2(S.z-T.V.z,S.x-T.V.x),cx=S.x+Math.cos(a)*30,cz=S.z+Math.sin(a)*30;add('The skylight and the winches',[cx,G(cx,cz)+5,cz,S.x,G(S.x,S.z)-6,S.z]);}
 {const S=T.SKY;add('Down the skylight',[S.x+3,G(S.x,S.z)+14,S.z+2,S.x-1,T.V.floor+3,S.z-1]);}
 {const S=T.SKY,V=T.V,dx=V.x-S.x,dz=V.z-S.z,l=Math.hypot(dx,dz)||1,cx=S.x+dx/l*46,cz=S.z+dz/l*46,y=STATION_FLOOR(cx,cz);add('The archive vault (cav_monks_archive)',[cx,y+1.8,cz,S.x,T.V.floor+8,S.z]);}
 {const c=P(420,-420),t=P(260,-300);add('The cloud forest on the sheet',[c[0],G(c[0],c[1])+2,c[1],t[0],G(t[0],t[1])+8,t[1]]);}
 {const c=P(-1500,600),t=P(150,-60);add('Overview of the shoulder and the gully',[c[0],G(c[0],c[1])+260,c[1],t[0],G(t[0],t[1]),t[1]]);}
 {const c=P(-112,T.TS(-112)+96),t=P(260,-120);add('The fog belt from the spur',[c[0],G(c[0],c[1])+6,c[1],t[0],G(t[0],t[1])+10,t[1]]);}
 /* up the shoulder (s rises to the E) and up the tube's run toward the plateau and the Lesser Throne, 66 km off: station 3 */
 {const c=P(-350,T.TS(-350)+150),gc=G(c[0],c[1]);add('Up the shoulder to the Lesser Throne',[c[0],gc+30,c[1],c[0]-T.D[0]*2000,gc+260,c[1]-T.D[1]*2000]);}
 if(STREAM.falls.length){const f=STREAM.falls.find(i=>{const p=STREAM.P[i];return Math.abs(p[0])<TERR.R&&Math.abs(p[1])<TERR.R;});
  if(f!=null){const i=Math.min(STREAM.P.length-1,f+10),p=STREAM.P[i],q=STREAM.P[Math.max(0,f-1)];add('The stream fall down the shoulder',[p[0],STREAM.level[i]+4,p[1],q[0],STREAM.level[Math.max(0,f-3)]+2,q[1]]);}}
 return o;})();
const NEG=(function(){const c=TIG.xzOf(0,TIG.TS(0)),r=streamNear(c[0],c[1]);
 return{wet:[c[0],(r?r.level:terrainH(c[0],c[1]))-1.8,c[1]],
  cliff:(function(){let bx=0,bz=0,bs=-1;for(let z=-2300;z<=2300;z+=12)for(let x=-2300;x<=2300;x+=12){const s=FIELD.slope(x,z)*FIELD.rock(x,z);if(s>bs){bs=s;bx=x;bz=z;}}return[bx,bz];})(),
  env:[[0,0],TIG.xzOf(300,-200),TIG.xzOf(-600,300)]};})();
const STATION_CHK={
 // the column: the gully's foot is the paleosol's base, carbonate-shelf under it, the ignimbrite over it, the tibasalt at the sheet's top (KSTRATA's CPU twin)
 column(S,dz){if(!S||!S.at)return{ok:false,detail:'no KSTRATA stack on the page'};const bad=[];let n=0;
  for(let s=-300;s<=340;s+=80){const p=TIG.xzOf(s,TIG.TS(s)-TIG.G),g=terrainH(p[0],p[1])+(dz||0),r=y=>S.at(p[0],y,p[1]).recipe;n++;
   const got=[r(g-1.2),r(g+.7),r(g+8),r(TIG.ramp(s)+TIG.sheet-3)];if(got.join()!=='carbonate-shelf,tig-paleosol,tig-ignimbrite,tibasalt')bad.push(s+': '+got.join('/'));}
  return{ok:!bad.length,detail:bad.length?bad.length+' of '+n+' sections off the column: '+bad.slice(0,2).join('; '):n+' sections: carbonate-shelf under the red paleosol at the cliff\'s foot, welded ignimbrite over it, tibasalt at the top'};},
 // the terraces: the N flank in steps (at least three treads, each flat to 0.4 m over 4 m, risers of 2.5-3.5 m) at every section
 steps(h){const bad=[];let n=0;for(let s=-260;s<=260;s+=65){n++;const L=[];let prev=null,run=0;
   for(let d=30;d<=TIG.G-1;d+=.5){const p=TIG.xzOf(s,TIG.TS(s)-d),y=h(p[0],p[1]);if(prev!=null&&Math.abs(y-prev)<.05){run+=.5;}else{if(run>=4)L.push(prev);run=0;}prev=y;}if(run>=4)L.push(prev);
   const lv=L.filter((v,i)=>!i||Math.abs(v-L[i-1])>1);let ok=lv.length>=3;for(let i=1;i<lv.length;i++){const r=lv[i]-lv[i-1];if(r<2.5||r>3.5)ok=false;}if(!ok)bad.push(s+' ('+lv.length+' treads)');}
  return{ok:!bad.length,detail:bad.length?'unstepped sections: '+bad.join(', '):n+' sections, each with three or more treads 3 m apart'};},
 // the vault entombed: rock over it everywhere but the skylight (KCAVERN), the skylight open down to the cone
 tomb(C,sky){if(!C)return{ok:false,detail:'no cavern'};const leaks=C.skyLeaks?C.skyLeaks(4).filter(p=>Math.hypot(p[0]-sky.x,p[2]-sky.z)>sky.r+sky.rim+2):[];
  let open=true;const g=terrainH(sky.x,sky.z);for(let y=g-2;y>TIG.V.floor+8;y-=1)if(C.sdf(sky.x,y,sky.z)<=0)open=false;
  return{ok:!leaks.length&&open&&!!C.holeAt(sky.x,sky.z),detail:(leaks.length?leaks.length+' points of the voids open to the sky away from the skylight; ':'no void open to the sky but the skylight; ')+(open?'the skylight open from the lip to the cone':'the skylight is shut')};},
 // nothing grows on the skylight's lip, in the winch camp or on the cliffs
 clear(trees){const bad=trees.filter(T=>T.lv>0&&(FIELD.keep(T.x,T.z)>.5||FIELD.cliff(T.x,T.z)>.6));return{ok:!bad.length,detail:bad.length?bad.length+' trees on the lip or the cliffs (first at '+[bad[0].x|0,bad[0].z|0]+')':trees.length+' trees: the lip, the camp and the cliffs clear'};},
 // the Throne's cloud trees, read in place
 kin(K){const n=k=>(K&&K[k]?K[k].length:0);return{ok:n('elfin')>=50&&n('veil')>=1,detail:'elfin '+n('elfin')+', veil trees '+n('veil')};},
 // ONE TUBE WITH STATION 3 (shared/45t-host-tube.js): the same id, section and run; this page's tube laid on its recorded offset from the model's line;
 // its skylight on the tube; station 3's skylight, from the same record, on the same line and up-tube of this one (toward the vent)
 // the line is the model's polyline (edit 43): this page's segment is the one nearest its origin; station 3's skylight is read as a run from the
 // vent and a lay on its own segment, so the two compare along the whole tube, round its bends
 tube(D,w,h,V,SKY,id){const R=TUBE_L06,o=STAGE.model.px51,L0=R.local(o,0),sl=R.skylight('lesser',R.vent),lx=sl.x+(R.vent[0]-o[0])*R.mPerPx,lz=sl.z+(R.vent[1]-o[1])*R.mPerPx,r3=R.runOf(o,lx,lz);
  const dot=D[0]*L0.dir[0]+D[1]*L0.dir[1],off=L0.d(V.x,V.z),lay=TIG.LINE.d(SKY.x,SKY.z),du=L0.u(SKY.x,SKY.z)-r3.u,ok=id===R.id&&w===R.w&&h===R.h&&dot>.9999&&Math.abs(off-R.skylights.tiguantin.off)<1&&Math.abs(r3.d-R.skylights.lesser.off)<1&&Math.abs(r3.u-R.skylights.lesser.u)<1&&Math.abs(lay)<40&&du>10000;
  return{ok,detail:id+' '+w+' x '+h+' m, this segment\'s bearing '+L0.bearing.toFixed(1)+' (run agrees '+dot.toFixed(5)+'), laid '+off.toFixed(1)+' m off the model\'s line (recorded '+R.skylights.tiguantin.off+'), the skylight '+lay.toFixed(1)+' m off the tube, station 3\'s skylight '+(du/1000).toFixed(2)+' km up-tube (its run '+r3.u.toFixed(0)+' m from the vent, lay '+r3.d.toFixed(1)+' m)'};}};
STAGE.checks=[
 ()=>Object.assign({name:'the gully foot is the column red paleosol line (KSTRATA)'},STATION_CHK.column(TIGX.S,0)),
 ()=>Object.assign({name:'the terraces step down the N flank'},STATION_CHK.steps(terrainH)),
 ()=>Object.assign({name:'the archive vault is entombed but for its skylight (KCAVERN)'},STATION_CHK.tomb(TIGX.C,TIG.SKY)),
 ()=>Object.assign({name:'nothing grows on the skylight lip or the cliffs'},STATION_CHK.clear(EHIGH.TREES)),
 ()=>Object.assign({name:'the Throne cloud trees grow here (read in place)'},STATION_CHK.kin(STATION_KIN)),
 ()=>Object.assign({name:'one tube with station 3 (tube_lesser_06, two skylights)'},STATION_CHK.tube(TIG.D,TIG.TUBE.w,TIG.TUBE.h,TIG.V,TIG.SKY,TIG.TUBE.id))];
STAGE.negatives=[
 ()=>Object.assign({name:'the contact read 6 m high'},STATION_CHK.column(TIGX.S,6)),
 ()=>Object.assign({name:'the flank as it was before the terraces'},STATION_CHK.steps((x,z)=>{const s=TIG.sOf(x,z),dv=TIG.tOf(x,z)-TIG.TS(s);return TIG.ramp(s)-TIG.vd*Math.exp(-(dv*dv)/(TIG.wv*TIG.wv));})),
 ()=>Object.assign({name:'the skylight looked for 40 m off'},STATION_CHK.tomb(TIGX.C,{x:TIG.SKY.x+40,z:TIG.SKY.z,r:TIG.SKY.r,rim:TIG.SKY.rim})),
 ()=>Object.assign({name:'a tree on the skylight lip'},STATION_CHK.clear([{x:TIG.SKY.x+TIG.SKY.r+4,z:TIG.SKY.z,lv:2}])),
 ()=>Object.assign({name:'no elfin trees'},STATION_CHK.kin({veil:STATION_KIN.veil})),
 ()=>Object.assign({name:'a tube run 20 degrees off station 3s'},STATION_CHK.tube([Math.cos(.349)*TIG.D[0]-Math.sin(.349)*TIG.D[1],Math.sin(.349)*TIG.D[0]+Math.cos(.349)*TIG.D[1]],TIG.TUBE.w,TIG.TUBE.h,TIG.V,TIG.SKY,TIG.TUBE.id))];
