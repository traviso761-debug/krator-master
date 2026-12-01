// ================================================================= HOST — the land of station 7: the Tiguantin cloud-terraces (moved here from nhighlands, 2026-11-29)
// Gemini's showcase station 6 (openworld/GEOLOGY-STATIONS-5.1.md), built 2026-11-16 as nhighlands' station 6 on that kit's montane land; its site
// sits 710 km outside the n highlands polygon and 43.8 km inside e highlands (rmvkaq9fftvpp), so it moved to this kit (HANDOFF-REBUILD.md B3).
// Scale model 5.1 px 1092.68,860 (old canvas 820.68,530; re-sited 2026-11-30 with scale model edit 43, key 5.1e42, which rerouted the tube and
// moved Tiguantin Viejo here): the down-tube end of tube_lesser_06 ("Lesser Throne Buried Archive Tube") and its cavern cav_monks_archive
// ("Entombed First Monastery Lava-Tube Vaults", 140 x 90 x 22 m, a 16 m skylight; LORE.md 6.15; the model's pin 1093,860, 640 m east, inside its
// 2 km pixel), under Tiguantin Viejo, where the plateau's shoulder breaks west to the cloud forest (the model: 2,480 m here, 4,000 mm, Cfa), 77 km
// down the tube from station 3's caldera, 1.17 atm. Until edit 43 the site was px 1138,858, which reads 4,616 m and tundra in the model: the
// station was always this cloud belt. HEIGHTS ARE THE REAL ONES (datum 0: 2,320-2,680 m on the showcase stretch); the kit reads heights only
// through the fields below. The giant at azimuth 60.
// THE LAND (x east, z south; s runs up the shoulder to the E, toward the plateau and the Lesser Throne 66 km off; t across it to the S). In
// nhighlands the frame had s rising to the SE; at the first ehighlands site (px 1138,858) it rose to the NW, mirrored across the cross-axis
// (s' = -s); at this site (edit 43) the same frame is turned 135 degrees, rigidly, so the shoulder climbs east to the plateau and the tube runs
// west down it, every form keeping its side of the gully. Every form is defined on (s, t), so each keeps its shape and its side:
//   THE OLD VALLEY   the shoulder's ramp (+5.5% up to the E) cut by an old valley along the stream (34 m deep, 100 m wide), its N flank the
//                    TIGUANTIN TERRACES: drystone cloud-terraces on carbonate-shelf spring benches, a 3 m riser each, four walls below a bench
//   THE SHEET        the Lesser Throne's burial: a 36 m sheet over the ramp (outland-tuff welded ignimbrite on a baked red paleosol, then tibasalt
//                    pahoehoe), upslope of a lobate front (TIG.edge) across the map; a flat-ish top, its pahoehoe hummocked
//   THE GULLY        the stream re-cut the old valley through the sheet: the fill is gone within G of its axis, the walls a cliff of tuff and basalt
//                    whose foot stands on the highest exhumed terrace (the contact, TIG.C: the red paleosol line), so the KSTRATA stack's contacts
//                    are planes dipping with the ramp and every exposure in the walls reads the same column
//   THE SPUR         a megabreccia ridge of the Inner Wall's slump blocks on the S side, standing above the sheet
//   THE TUBE         tube_lesser_06 in the tibasalt (shared/45t-host-tube.js: the record station 3 reads too), the archive vault on it, a 16 m
//                    skylight through its roof (89zt-host-tiguantin.js draws them)
// The forest is this kit's (55: the fields below): the cloud forest's laurels and tree ferns on the treads, the springs and the gully floor,
// the combed beeches of the cool rainforest over the sheet with firs in its mistiest patches, the ragbarks on the spur; the Throne's elfin and
// veil trees read in place (88k). Nothing roots on the skylight's lip, the winch camp or the cliffs (`barren`).
const STAGE={id:'tiguantin',name:'The Tiguantin cloud-terraces',R:2400,giantAz:60,groundN:640,datum:0,
 site:{px:820.68,py:530},model:{px51:[1092.68,860],h:2480,rain:4000,cls:'Cfa',tm:12,tw:23,tc:1,atm:1.17},
 title:'Krator biome — the eastern highlands: the Tiguantin cloud-terraces',
 hint:'The eastern highlands, station 7: the Tiguantin cloud-terraces on the Lesser Throne\'s cloud-belt shoulder (~2.48 km, ~1.17 atm), under Tiguantin Viejo where the plateau breaks to the cloud forest, 77 km down the tube from the Lesser Throne\'s caldera. A gully the stream cut back through the Lesser Throne\'s burial: the Ancients\' drystone terraces half-exhumed on its N flank under the red paleosol line, the welded ignimbrite and tibasalt in its walls, and through the tibasalt the skylight of tube_lesser_06 into the entombed First Monastery, where the History Monks\' winches let down their lanterns. The cloud forest grows toward the giant',
 climate:{wet:true},
 sky:{"air":{"pressure":1.17,"dustK":0.05,"dust":[0.82,0.85,0.88]},"clouds":{"cover":0.55},"fogDensity":0.0002,
  "ridges":[{"base":6.5,"amp":1.6,"cycles":24,"octaves":3,"seed":771,"win":[86,40,1.6],"floor":-1,"dist":14000,"haze":0.3,"rock":[0.34,0.32,0.32],"snow":[0.95,0.95,0.97],"snowH":3600},
   {"base":-0.3,"amp":0.2,"cycles":40,"octaves":2,"seed":772,"dist":60000,"haze":0.85,"rock":[0.48,0.54,0.6]}]},
 expect:{species:['laurel','treefern','beech','fir','ragbark'],mother:false,vigil:false,chemistry:false},
 fields:['forest','mixed','taiga','terrace','cliff','sheet','spur','keep','spring','mist'],ground:['moss','needles','turf'],
 hfog:{falloff:1/850,mist:{density:.0011,y:2462,depth:22,noise:.7}},
 /* THE FOG BELT: the cloud forest's stratus deck rising up the escarpment from the west, 2,390-2,570 m, so the sheet's top stands in the cloud */
 belt:{y0:2390,y1:2570,windward:[-1,0],density:.0009,depth:70},
 far:{out:14000,col:{a:[42,60,34],b:[56,74,40],scree:[96,96,90],snow:[226,232,238],haze:[150,166,178]},cold:y=>clamp((y-3400)/2700,0,1)},
 lod:{hero:300,mid:820,far:2500,floor:[260,640]},poolName:'The spring pool at the gully head',regH:3200};   /* regH: the ideal type's volume from y 0, over real heights */
camera.far=40000;camera.updateProjectionMatrix();
const TERR={R:STAGE.R};
const GIANT_AZ=STAGE.giantAz,GX=Math.sin(GIANT_AZ*Math.PI/180),GZ=-Math.cos(GIANT_AZ*Math.PI/180);
const MOTHER=null,BOG=null,TARN=null,TARNL=null,GEO=null,TORS=[],GULLY=[],VENTS=[],FLOWERING=null;
const zF=x=>0,xg=(G,z)=>0;
// ---------------------------------------------------------------- the site's forms (TIG), on (s, t)
const TIG=(function(){const R=Math.SQRT1_2;
 const T={ramp0:2480,rampK:.055,vd:34,wv:100,G:78,bench:8,cw:13,sheet:36,riser:3.0,nTer:4};
 T.ramp=s=>T.ramp0+T.rampK*s;
 T.sOf=(x,z)=>x;T.tOf=(x,z)=>z;T.xzOf=(s,t)=>[s,t];   /* s east (up the shoulder), t south: the old NW/NE frame turned 135 degrees (edit 43) */
 T.C=s=>T.ramp(s)-T.vd*Math.exp(-((T.G-T.bench)**2)/(T.wv*T.wv));   // the contact: the top exhumed tread (a bench 8 m wide at the cliff's foot), the paleosol's base
 T.edge=t=>-950+110*Math.sin(t*.0021+.4)+40*Math.sin(t*.0067+1.3);   // the sheet's lobate front (s), across the whole map
 T.WIN={s0:-380,s1:420,t0:-330,t1:260};                         // the terraces' reach along and across (s, t): the station's showcase stretch
 return T;})();
const SITE={
 name:'The Tiguantin cloud-terraces (station 7)',R:STAGE.R,
 ramp:s=>TIG.ramp(s),
 /* past the map (the model along y 860): up the shoulder to the plateau, E (s > 0; about +1,000 m by 15 km), down the escarpment to the cloud
    forest and the lowlands, W (s < 0; about -2,900 m by 9 km) */
 farUp:d=>d*.01+900*smooth(0,11000,d),farDown:d=>-d*.12-1900*smooth(1500,9000,d),
 knolls:[{x:TIG.xzOf(-120,135)[0],z:TIG.xzOf(-120,135)[1],R:95,h:80},{x:TIG.xzOf(-300,200)[0],z:TIG.xzOf(-300,200)[1],R:90,h:50}],   /* the megabreccia spur, two humps: its crest on the gully's S lip, clear of the terraces' flank */
 // a carbonate ledge far down the shoulder: the stream plunges over it toward the Ring Sea trough
 scarps:[{s0:-1650,amp:28,a:90,f:.0016,ph:.3,seed:76}],
 stream:{name:'The gully stream',src:3150,end:-3300,t0:0,a1:24,f1:.0016,p1:.6,a2:8,f2:.0041,p2:1.1,halfW:[1.0,2.6],dep:[.3,.6],Wv:100,Vd:34},
 tarn:{r:14,depth:2.2},
 /* the LOD spine (s, t): the showcase's middle, the spur, the skylight's side of the gully, the terraces' far end. Four rings, as the mixed belt's:
    nhighlands' eleven (the stream every 800 m and six places) put this kit's beeches past the instance cap */
 spine:[[0,-20],[-150,170],[110,-120],[330,-60]]};
(function(T){const sm=smooth,ST=SITE.stream;
 T.TS=s=>ST.t0+ST.a1*Math.sin(s*ST.f1+ST.p1)+ST.a2*Math.sin(s*ST.f2+ST.p2);
 T.dv=(x,z)=>T.tOf(x,z)-T.TS(T.sOf(x,z));
 // the terraces' window: 1 in the showcase stretch, fading over 60 m
 T.win=(s,t)=>sm(T.WIN.s0,T.WIN.s0+60,s)*sm(T.WIN.s1,T.WIN.s1-60,s)*sm(T.WIN.t0,T.WIN.t0+60,t)*sm(T.WIN.t1,T.WIN.t1-60,t);
 // the old flank's distance from the axis at a height (the valley inverted: h = ramp - vd exp(-(dv/wv)^2))
 T.dvAt=(s,h)=>{const k=(T.ramp(s)-h)/T.vd;return k>=1?0:k<=1e-6?1e9:T.wv*Math.sqrt(-Math.log(k));};
 // the sheet's region: inside when d > 0 (outside the gully and upslope of the front), and its cliff profile (steep, a talus toe, a rounded lip)
 T.d=(x,z)=>{const s=T.sOf(x,z),t=T.tOf(x,z);return Math.min(Math.abs(t-T.TS(s))-T.G,s-T.edge(t));};
 T.prof=d=>d<=0?0:sm(0,T.cw,d)*.93+.07*sm(0,T.cw*.35,d);
 T.top=(x,z)=>{const s=T.sOf(x,z);return T.ramp(s)+T.sheet+1.4*(fbm(x*.021+3,z*.021-7,6611,2)-.5)+2.6*(fbm(x*.0052-2,z*.0052+9,6612,2)-.5);};   /* pahoehoe hummocks */
 // the relief away from the gully, kept off the exposures
 T.rel=(x,z,dvv)=>sm(240,460,Math.abs(dvv))*(26*(fbm(x*.0011+7,z*.0011-5,6613,3)-.5)+6*(fbm(x*.0048-1,z*.0048+4,6614,2)-.5));
 // the terraces: the N flank between the stream's banks and the contact, quantized to treads (a 3 m riser over the last 22% of each step); above
 // the contact the bench, flat at C under the cliff's foot (the tread the tuff ran over)
 T.terraceK=(s,t,dvv)=>dvv<0?T.win(s,t)*sm(-16,-28,dvv):0;
 T.quant=(h,C)=>{const u=(h-C)/T.riser;if(u>=0||u<-T.nTer-.2)return h;const k=Math.floor(u),f=u-k;return C+T.riser*(k+sm(.78,1,f));};
 T.shape=(x,z,h0)=>{const s=T.sOf(x,z),t=T.tOf(x,z),dvv=t-T.TS(s),C=T.C(s);
  let h=h0+T.rel(x,z,dvv);
  const tk=T.terraceK(s,t,dvv);if(tk>0)h=mix(h,h>=C?C:T.quant(h,C),tk);
  const d=Math.min(Math.abs(dvv)-T.G,s-T.edge(t));
  if(d>0){const hs=T.top(x,z);h=Math.max(h,h+(hs-h)*T.prof(d));}
  return h;};
 // ---- the tube and its archive: tube_lesser_06 from the shared record (its line laid 176 m N of the model's, under a 2 km pixel, so it runs in
 // the tibasalt beside the gully and not under its floor), the vault on it under the sheet N of the gully; the tube's floor eroded a little into
 // the tuff (ramp + 3.5). The skylight: the roof fallen through where it is thinnest (~9 m), on the vault's side nearest the gully
 T.LINE=TUBE_L06.local(STAGE.model.px51,TUBE_L06.skylights.tiguantin.off);T.D=T.LINE.dir;   /* the record's last segment, running W to the archive */
 {const v=T.xzOf(110,-150),u=T.LINE.u(v[0],v[1]),p=T.LINE.at(u);T.V={x:p[0],z:p[1],u};T.V.floor=T.ramp(T.sOf(T.V.x,T.V.z))+3.5;}
 T.VAULT={id:TUBE_L06.cavern.id,name:TUBE_L06.cavern.name,rx:TUBE_L06.cavern.span[0]/2,rz:TUBE_L06.cavern.span[1]/2,h:TUBE_L06.cavern.h};
 {const SK=TUBE_L06.skylights.tiguantin,n=[-T.D[1],T.D[0]],q=[T.V.x+n[0]*-24-T.D[0]*30,T.V.z+n[1]*-24-T.D[1]*30];   /* toward the gully (S of the vault's axis) and toward its up-tube end */
  T.SKY={id:SK.id,x:q[0],z:q[1],r:SK.r,rim:SK.rim,name:SK.name};}
 T.TUBE={id:TUBE_L06.id,name:TUBE_L06.name,w:TUBE_L06.w,h:TUBE_L06.h,from:-300,to:150};
 // the winch camp round the skylight's lip, and its keep-clear
 T.keep=(x,z)=>sm(T.SKY.r+34,T.SKY.r+16,Math.hypot(x-T.SKY.x,z-T.SKY.z));
 // the spur's own rise: the megabreccia wherever it stands proud of the old surface
 T.knollH=(x,z)=>{let k=0;for(const K of SITE.knolls){const r=Math.hypot(x-K.x,z-K.z)/K.R;if(r<1.6)k+=K.h*Math.exp(-r*r*2.2);}return k;};
 T.cliffAt=(x,z)=>{const d=T.d(x,z);return d>0?sm(0,2,d)*sm(T.cw+3,T.cw-1,d):0;};
 // the station's fields: terrace treads, cliffs, the sheet's top, the spur above the sheet, the camp, the springs at the contact
 T.zone=(x,z,h)=>{const s=T.sOf(x,z),t=T.tOf(x,z),dvv=t-T.TS(s),d=Math.min(Math.abs(dvv)-T.G,s-T.edge(t)),tk=T.terraceK(s,t,dvv);
  const C=T.C(s);
  return{terrace:tk*sm(T.G+2,T.G-4,Math.abs(dvv))*sm(C-T.riser*T.nTer-2,C-T.riser*T.nTer+1,h),cliff:d>0?sm(0,2,d)*sm(T.cw+3,T.cw-1,d):0,sheet:d>0?sm(T.cw-2,T.cw+6,d):0,
   spur:sm(10,24,T.knollH(x,z)),keep:T.keep(x,z),spring:dvv<0?T.win(s,t)*sm(T.G-9,T.G-2,Math.abs(dvv))*sm(T.G+2,T.G,Math.abs(dvv)):0,floor:sm(T.G+2,T.G-6,Math.abs(dvv))};};
 // ---- THE ROCK: the KSTRATA stack (core/terrain/35-core-strata.js) with its contacts dipping with the ramp (beds rise .055 a metre up s: KSTRATA's
 // yy = y + slope (x dx + z dz), with (dx, dz) along -s, read off the frame), placed so the paleosol's base is TIG.C (yy = ramp0 - 18.5)
 const C0=T.C(0);
 T.STACK={seed:61138,range:[2000,3000],dip:[-T.xzOf(1,0)[0],-T.xzOf(1,0)[1],T.rampK],   /* -s in the page's x, z: it turns with the frame */
 warp:[1.1,.35],warpF:[.012,.05],formations:[
  {recipe:'megabreccia',top:C0-26},{recipe:'carbonate-shelf',top:C0},{recipe:'tig-paleosol',th:1.5},{recipe:'tig-ignimbrite',th:22},{recipe:'tibasalt'}]};
 T.ZONES={paleosol:C0,tuff:C0+1.5,basalt:C0+23.5};   /* the contacts at s = 0 (yy) */
})(TIG);
// ---------------------------------------------------------------- the land (the base's ramp, valley, ledge and knolls; then TIG.shape)
const SMAX=TERR.R*1.415,rampH=s=>SITE.ramp(clamp(s,-SMAX,SMAX));
const FAR_RAMP=s=>s>SMAX?SITE.ramp(SMAX)+SITE.farUp(s-SMAX):s<-SMAX?SITE.ramp(-SMAX)+SITE.farDown(-SMAX-s):SITE.ramp(s);
function scarpAt(Sc,s,t){const sc=Sc.s0+Sc.a*Math.sin(t*Sc.f+Sc.ph)+60*(fbm(t*.004,Sc.seed,5,2)-.5);
 const gap=smooth(.38,.52,fbm(t*.0016+Sc.seed,3.3,Sc.seed,2)),atStream=smooth(260,40,Math.abs(t-TIG.TS(sc)));
 return{sc,a:Sc.amp*Math.max(gap,atStream),k:smooth(sc-11,sc+11,s)};}
function baseH(x,z){const s=TIG.sOf(x,z),t=TIG.tOf(x,z),ST=SITE.stream;let h=rampH(s);
 const dv=t-TIG.TS(s);h-=ST.Vd*Math.exp(-(dv*dv)/(ST.Wv*ST.Wv));
 for(const Sc of SITE.scarps){const k=scarpAt(Sc,s,t);h+=k.a*(k.k-smooth(Sc.s0-900,Sc.s0+900,s));}
 h+=TIG.knollH(x,z);
 return TIG.shape(x,z,h);}
// THE STREAM (nhighlands' tracing: a monotone bed, plunge pools under every drop), from the spring pool at the gully head down the shoulder
const STREAM=(function(){const ST=SITE.stream,P=[],S=[],ds=12;
 for(let s=ST.src;s>=ST.end;s-=ds){P.push(TIG.xzOf(s,TIG.TS(s)));S.push(ST.src-s);}
 const n=P.length,LEN=S[n-1],halfW=i=>mix(ST.halfW[0],ST.halfW[1],smooth(0,1,S[i]/LEN));
 const bed=[],dep=[],drop=[];let prev=1e9;const TARN_LEVEL=baseH(P[0][0],P[0][1])-1.2;
 for(let i=0;i<n;i++){let b=baseH(P[i][0],P[i][1])-mix(1.4,2.6,S[i]/LEN);if(i===0)b=TARN_LEVEL-1.5;b=Math.min(b,prev-.02);bed.push(b);prev=b;}
 for(let i=0;i<n;i++){const a=bed[Math.max(0,i-1)],c=bed[Math.min(n-1,i+1)];drop.push((a-c)/(2*ds));dep.push(mix(ST.dep[0],ST.dep[1],S[i]/LEN));}
 const pool=new Float32Array(n);
 for(let i=1;i<n;i++)if(drop[i]>.4){for(let k=1;k<=6;k++){const j=i+k;if(j<n&&drop[j]<.3)pool[j]=Math.max(pool[j],2.2*Math.sin(k/7*Math.PI));}}
 for(let i=0;i<n;i++){const r=Math.sin(S[i]*.021+1.1);if(r>.78&&drop[i]<.15)pool[i]=Math.max(pool[i],.8*(r-.78)/.22);}
 for(let i=0;i<n;i++){bed[i]-=pool[i];dep[i]+=pool[i];}
 const level=bed.map((b,i)=>b+dep[i]),bank=bed.map((b,i)=>b+pool[i]);
 const falls=[];for(let i=1;i<n-1;i++)if(drop[i]>.9&&drop[i-1]<=.9)falls.push(i);
 let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;P.forEach(p=>{x0=Math.min(x0,p[0]);x1=Math.max(x1,p[0]);z0=Math.min(z0,p[1]);z1=Math.max(z1,p[1]);});
 return{P,S,LEN,bed,bank,dep,level,drop,halfW,falls,TARN_LEVEL,box:[x0-200,z0-200,x1+200,z1+200],src:P[0]};})();
const SPRING={x:STREAM.src[0],z:STREAM.src[1],r:SITE.tarn.r,level:STREAM.TARN_LEVEL};
function streamNear(x,z){const B=STREAM.box;if(x<B[0]||x>B[2]||z<B[1]||z>B[3])return null;
 const P=STREAM.P;let bd=1e18,bi=0,bf=0;
 for(let i=0;i<P.length-1;i+=6){const a=P[i],b=P[Math.min(P.length-1,i+6)];const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1;const t=clamp(((x-a[0])*dx+(z-a[1])*dz)/l2,0,1);const px=a[0]+dx*t-x,pz=a[1]+dz*t-z,d2=px*px+pz*pz;if(d2<bd){bd=d2;bi=i;}}
 if(bd>300*300)return null;
 bd=1e18;const i0=Math.max(0,bi-6),i1=Math.min(P.length-2,bi+12);
 for(let i=i0;i<=i1;i++){const a=P[i],b=P[i+1];const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1;const t=clamp(((x-a[0])*dx+(z-a[1])*dz)/l2,0,1);const px=a[0]+dx*t-x,pz=a[1]+dz*t-z,d2=px*px+pz*pz;if(d2<bd){bd=d2;bi=i;bf=t;}}
 return{d:Math.sqrt(bd),s:mix(STREAM.S[bi],STREAM.S[bi+1],bf),i:bi,f:bf,bed:mix(STREAM.bed[bi],STREAM.bed[bi+1],bf),bank:mix(STREAM.bank[bi],STREAM.bank[bi+1],bf),level:mix(STREAM.level[bi],STREAM.level[bi+1],bf),w:STREAM.halfW(bi)};}
const _tm={x:NaN,z:NaN,h:0};
function terrainH(x,z){if(x===_tm.x&&z===_tm.z)return _tm.h;const h=terrainH0(x,z);_tm.x=x;_tm.z=z;_tm.h=h;return h;}
function terrainH0(x,z){let h=baseH(x,z);const P=SPRING,dt=Math.hypot(x-P.x,z-P.z);
 if(dt<P.r+60){const bowl=P.level-SITE.tarn.depth*(1-Math.pow(Math.min(1,dt/P.r),2))+Math.max(0,dt-P.r)*.32+(dt<P.r?0:.6);if(bowl<h)h=bowl;
  const crest=P.level+.9-Math.max(0,dt-P.r-4)*.55-Math.max(0,P.r+2-dt)*.4;if(dt>P.r-2&&crest>h)h=crest;}
 const r=streamNear(x,z);
 if(r){const w=r.w,t=Math.max(0,r.d-w),bank=Math.max(r.bank,r.level-.35)+.55+t*.2+Math.max(0,t-8)*.9;
  if(r.d<w)h=Math.min(h,r.bed-.35*(1-r.d/w));else if(bank<h)h=bank;
  if(r.d<w+4)h=Math.min(h,r.level-.55-.25*(1-r.d/(w+4)));}
 return h;}
// the spring pool at the gully head: the host's pool (89w draws it, r x 1.2 = the bowl's water)
const POOLS=[{x:SPRING.x,z:SPRING.z,r:(SPRING.r+4)/1.2,y:SPRING.level,name:'The spring pool at the gully head'}];
function waterH(x,z){if(Math.hypot(x-SPRING.x,z-SPRING.z)<SPRING.r+8)return SPRING.level;
 const r=streamNear(x,z);if(r&&r.d<r.w+5)return r.level;return -1e9;}
// the stream drawn (89w: WATER.flow, its falls WATER.fallsOf's breaks), the run that stays over the ground's square
const STREAMW=2;
const LAND_FLOWS=(function(){const E=TERR.R*1.08,runs=[[]];STREAM.P.forEach((p,i)=>{if(Math.abs(p[0])<E&&Math.abs(p[1])<E)runs[runs.length-1].push(i);else if(runs[runs.length-1].length)runs.push([]);});
 const I=runs.sort((a,b)=>b.length-a.length)[0]||[];
 return I.length<3?[]:[{name:SITE.stream.name,pts:I.map(i=>[STREAM.P[i][0],STREAM.P[i][1],STREAM.level[i]]),width:I.map(i=>2*(STREAM.halfW(i)+4)),speed:I.map(i=>.8+3*smooth(.05,.9,STREAM.drop[i]))}];})();
const SPTS=[];
// ---------------------------------------------------------------- the climate fields (the definitions; 47-host-fields.js caches them)
// The kit's: cold (0 here: the wet face's scale, FACE_COLD, upright firs below ~4.8 km), wet (fog-drip: .78-.95), rock, sun; the belts: `forest` the
// cloud forest (laurels, tree ferns) on the treads, the springs and the gully floor, `mixed` the beeches everywhere else but the spur, `taiga` the firs
// in the mistiest patches of the sheet's top, `gully` the ragbarks on the spur's breccia; `barren` the winch camp and the cliffs. The station's own:
// terrace, cliff, sheet, spur, keep, spring, mist
const SUNH=(function(){const l=Math.hypot(SUNP[0],SUNP[2]);return[SUNP[0]/l,SUNP[2]/l];})();
const LIN=(v,a,b)=>clamp(.5+.4*(v-a)/(b-a),0,1);   /* the kit roots nothing where smooth(.5, .9, barren): a field's [a, b] onto that ramp */
const SHOW=TIG.xzOf(0,TIG.TS(0));   /* the showcase's middle: the gully at the terraces */
const barrenAt=(kp,cf)=>Math.max(kp>.15?LIN(kp,.15,.45):0,cf>.2?LIN(cf,.2,.5):0);
function fieldsAt(x,z,h,slope,gx,gz){const Z=TIG.zone(x,z,h),r=streamNear(x,z),dS=Math.hypot(x-SPRING.x,z-SPRING.z),s=TIG.sOf(x,z),dv=TIG.tOf(x,z)-TIG.TS(s);
 const valley=Math.exp(-(dv*dv)/(SITE.stream.Wv*SITE.stream.Wv*1.6)),flow=Math.max(r?smooth(70,5,r.d):0,smooth(SPRING.r+50,SPRING.r,dS)),rip=r?smooth(40,6,r.d):0;
 const n1=fbm(x*.0021+4,z*.0021-6,88,2)-.5,n2=fbm(x*.0016,z*.0016,673,2)-.5;
 const mist=clamp(.45+.3*smooth(2440,2540,h)+.25*valley,0,1),wet=clamp(.78+.12*valley+.1*flow+.06*n1,0,1);
 const rock=clamp(Math.max(smooth(.62,.9,slope)*.9,Z.cliff*.9),0,1),gl=Math.hypot(gx,gz)||1,sunF=clamp(-(gx*SUNH[0]+gz*SUNH[1])/gl,0,1)*smooth(.08,.3,slope);
 /* the gully's floor and the stream's banks are cloud forest near the showcase (1.1 km of it); up and down the shoulder past that they are the beeches'
    (the far tree ferns are dark blobs: a whole map of them drew the far bucket under the soot guard's 2%) */
 const near=smooth(1400,1000,Math.hypot(x-SHOW[0],z-SHOW[1]));
 const sp=Z.spur*(1-Z.floor),forest=clamp(Math.max(.45*Z.terrace,Z.spring,.85*Z.floor*(1-Z.terrace)*near,rip*.9*near)*(1-sp),0,1);
 const taiga=clamp(-.3+.85*Z.sheet*smooth(.6,.85,mist)+.7*n2,0,1)*(1-sp),mixed=1-sp;
 return{wet,flow,upland:clamp((h-2000)/1000,0,1),rock,slope,cold:clamp(.6+(h-4800)*.00044,0,1),bog:0,mother:0,geo:0,gully:sp,sun:sunF,tarn:0,tor:0,
  canyon:0,rim:0,dune:0,oasis:0,abyss:0,salt:0,barren:barrenAt(Z.keep,Z.cliff),forest,mixed,taiga,
  terrace:Z.terrace,cliff:Z.cliff,sheet:Z.sheet,spur:Z.spur,keep:Z.keep,spring:Z.spring,mist};}
/* the camp's keep-clear and the cliffs are a few metres across and the fields' cache is 12.6 m a cell: read at full resolution (STAGE.exact) */
STAGE.exact={keep:(x,z)=>TIG.keep(x,z),cliff:(x,z)=>TIG.cliffAt(x,z),barren:(x,z)=>barrenAt(TIG.keep(x,z),TIG.cliffAt(x,z))};
// ---------------------------------------------------------------- the LOD spine and the kit's windows
const OBSTACLES=[];
const SPINE=SITE.spine.map(q=>{const p=TIG.xzOf(q[0],q[1]);return[Math.round(p[0]),Math.round(p[1])];});
STAGE.windows={water:[-TERR.R,-TERR.R,TERR.R,TERR.R]};
STAGE.places=[{name:'The sheet\'s lobate front (the Lesser Throne\'s burial, its edge)',x:TIG.xzOf(TIG.edge(0)+20,0)[0],z:TIG.xzOf(TIG.edge(0)+20,0)[1],r:220,h:80,dy:30},
 {name:'The carbonate ledge (the stream\'s fall down the shoulder)',x:TIG.xzOf(SITE.scarps[0].s0,TIG.TS(SITE.scarps[0].s0))[0],z:TIG.xzOf(SITE.scarps[0].s0,TIG.TS(SITE.scarps[0].s0))[1],r:260,h:80,dy:40}];
// the far field (85): the shoulder carried on up to the Lesser Throne and down toward the Ring Sea trough
STAGE.farH=(x,z)=>FAR_RAMP(TIG.sOf(x,z));
// the export profile's box (verify.py): the gully at the terraces: the stream, a cistern
STAGE.exportBox=(function(){const c=TIG.xzOf(0,TIG.TS(0));return[Math.round(c[0]-150),Math.round(c[1]-150),Math.round(c[0]+150),Math.round(c[1]+150)];})();
