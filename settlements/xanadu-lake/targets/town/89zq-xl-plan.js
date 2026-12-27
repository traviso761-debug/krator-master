// ================================================================= THE LAKE TOWNS — the plan on core/city (settlements/xanadu-lake/PLAN.md section 3)
// [G data] records, no drawing. One KCITY.create instance a town (rand 'krand', index in insertion order), its steps from
// the spec (89zl XL.SPECS[key]) on the ground of 89zp, every number of the layout the spec's, every count the tune's or the
// spec's; 90q draws the ground and the water, 90r the records, 90s the boats. A town's records (XL_TOWN):
//   place     every standing building in page metres: {id, key, v, x, z, ry, w, d, h, o: {v, y}, kind: 'civic' | 'work' |
//             'house' | 'stall', quarter, wealth, why, bo: {c, u, hw, hd}, drop}
//   ways      every way in page metres: {cls, w, tag, pts, closed}
//   fields    the benches' fields: {bench, poly, rows (the furrows' direction), crop}
//   blocks    the blocks the houses fill: {id, quarter, poly}
//   boats     {moored: [{id, key, v, x, z, ry, beached}], out: [{id, key, v, x, z, ry, r, w}]}
//   census    {target (the tune's people / XL.HH), houses, byQuarter: {id: [houses, target]}, wealth: {poor, middle, rich},
//             andean, people (houses x XL.HH)}
// THE STEPS (a town's own frame: its origin `o` the page point at the town's middle, so the raster covers it):
//   the ground       the zone from the waterline to the top bench, the stream's corridor kept open (green) but at the bridge,
//                    the market square (green), the benches' fields (green)
//   the civic pieces the landing stair (xa_ghat), the quay, the fish racks and boat sheds on the beach, the temple and the
//                    governor's house by the landing, the bridge, the trade's works on the slope (each the host of its block),
//                    a wayside shrine at the main stair's head on each bench; each stamped HARD before the streets
//   the streets      the shore road (main), the contour rows (side) up to the town's top, the terrace stairs (side) from the
//                    shore road up to the top bench, a lane along each bench
//   frontage, courts the blocks between the rows and the stairs, each in its quarter (the spec's), filled by core/city's
//                    frontage-courts from the quarter's pools; then each quarter kept to its share of the tune's households,
//                    the farthest from the landing let go first
const xlDims=(key,v)=>{const D=XL.MOD_DIMS[key]||(typeof VERN!=='undefined'&&VERN.defs&&VERN.defs[key])||(typeof XL_KIT_DIMS!=='undefined'&&XL_KIT_DIMS[key]);
 /* a variant past the def's count (works spread i%3 over a two-variant def) is the def's v mod its count: the page draws, and Godot's
    pack holds, only the def's own variants */
 const nv=D?(D.nv==null?(D.variants==null?0:D.variants):D.nv):0;v=v==null?0:v;if(nv>0)v=v%nv;
 return D?{key,v,w:D.w,d:D.d,h:D.h==null?8:D.h}:null;};
XL.SEED=20261122;
XL.DENSITY=1/520;   /* houses a square metre of a block's free ground (was 1/1100, Romāntik-Kāzam's; the packed courts hold about one a 450-500 m2) */
XL.MARGIN=1.15;     /* a quarter takes blocks until their room holds its share x this (was 1.4: the census let a third of the born go) */
XL.seed=key=>KRAND.child(XL.SEED,'xanadu-lake:'+key);
// the wealth of a quarter by its role (a harbour's and a farm's poorer, a market's richer); the residential quarters take
// what is left of the spec's shares, so the town's houses come out at the spec's [poor, mid, rich]
XL.TILT={harbour:[.75,.25,0],market:[.2,.5,.3],farm:[.8,.2,0],industry:[.7,.3,0]};
function xlWealth(S){const W=S.wealth,out={},rest=[W[0],W[1],W[2]];let rs=0;
 for(const q of S.quarters){if(q.role==='ruin'){out[q.id]=[1,0,0];continue;}const t=XL.TILT[q.role];if(t){out[q.id]=t;for(let i=0;i<3;i++)rest[i]-=t[i]*q.share;}else rs+=q.share;}
 const r=rest.map(v=>Math.max(0,rs>0?v/rs:0)),sum=r[0]+r[1]+r[2],n=sum>0?sum:1;for(const q of S.quarters)if(!out[q.id])out[q.id]=r.map(v=>v/n);return out;}
// the pools: a quarter's wealth split between the kit's houses and the Andean set (the spec's andean share); the market's
// middling are the shop-houses (the Turkish shops, the Palopó shop-house: a household over each)
XL.HOUSES={poor:['xa_poor_a','xa_poor_b','xa_poor_c'],middle:['xa_mid_a','xa_mid_b','xa_mid_c','xa_house_turk_a'],rich:['xa_rich_a','xa_rich_b','xa_rich_c','xa_house_turk_b'],
 andean:{poor:'xa_andean_poor',middle:'xa_andean_mid',rich:'xa_andean_rich'},shops:['xa_shops','xa_shop_turk_a','xa_shop_turk_b']};
/* the modular houses (PLAN-MODULAR-CITIES.md MC3, section 2.2: the lake towns built small). Each wealth's modular def takes
   1 - XL.FIXED of the wealth's share in a quarter's pool, the fixed houses above the rest (the owner, 2026-12-07: 25 % fixed).
   core/city's pool draw makes the fixed-or-modular choice here, not XMODCITY.lotPick's lot-seed draw: a fixed house is drawn on
   a lot sized for it (the fixed defs are 14-32 m, the modular lots 10-22 m), so the choice has to come before the lot is cut.
   A modular lot's house is then its lot's (XMODCITY.lotPick on the lot id: the menu entry v, the trade, the frame).
   The lot boxes: the poor's small 10 x 10 lot (every lake poor house), the middle's 16 and the rich's 22 */
XL.FIXED=.25;
XL.MOD={poor:'xa_mod_poor',middle:'xa_mod_middle',rich:'xa_mod_rich'};
XL.MOD_DIMS={xa_mod_poor:{w:10,d:10,h:9},xa_mod_middle:{w:16,d:16,h:13},xa_mod_rich:{w:22,d:22,h:17}};
/* THE ATITLAN STONE HOUSES (kits/xanadu/ATITLAN.md, "Switching the lake plan to it"; the owner, 2026-12-09: "rebuild weaver with
   the new atitlan xanadu set", "sprinkle in some regular xanadu style buildings too, like 25%"). A town whose layout.atitlan is
   set takes XATMOD's lot table (kits/xanadu/atitlan-lots.json, as XAT_LOTS) for its modular share, the fixed Xanadu houses
   (XL.FIXED, a quarter) beside them: narrow lots laid wall to wall along the contour (XL.ATL_GAPS), each house turned to face
   downhill and stepped down its lot by its slope form (xlAtlLots) */
XL.ATL=typeof XAT_LOTS!=='undefined'?XAT_LOTS:null;
if(XL.ATL)Object.assign(XL.MOD_DIMS,XL.ATL.MOD_DIMS);
XL.modKey=(S,c)=>S&&S.layout.atitlan&&XL.ATL?XL.ATL.MOD[c]:XL.MOD[c];
XL.ATL_GAPS={harbour:[0,0],market:[0,0],residential:[0,0],industry:[0,.6]};
/* an Atitlan town's courts (the owner, 2026-12-09, "pack the rows"): plots that may stand wall to wall (5 cm apart), the blocks'
   middles filled on a 6 m lattice with no jitter and no yards; with the town's contour streets 28 m apart (its spec's rows) a
   block is two rows back to back, each fronting its street, and the lattice only closes what is left. No turn (XL.TURN): a
   row stands square to its street */
XL.ATL_COURTS={margin:.05,setback:.6,infill:{step:6,jitter:0,yard:0,yardR:5,yardReach:22,dooryard:.6,reach:34}};
/* the share of a town's poor and middling houses that keep its trade's yard (the rest are labourers, boatmen and shops) */
XL.TRADE_SHARE=.5;
/* the poor modular weight's factor: the small 10 m lot fits gaps a middling house does not, so frontage-courts draws more of them\n   than their share; this brings the towns' poor back to the spec's (test-xl-towns.js, within .12) */
XL.POOR_W=.6;
XL.CLASS=(()=>{const C={};for(const w of['poor','middle','rich']){for(const k of XL.HOUSES[w])C[k]=w;C[XL.HOUSES.andean[w]]=w;C[XL.MOD[w]]=w;if(XL.ATL)C[XL.ATL.MOD[w]]=w;}for(const k of XL.HOUSES.shops)C[k]='middle';return C;})();
/* layout.fixed: a town's own share of the pool for the fixed houses (an Atitlan town's narrow lots fit where a fixed house's do
   not, so it asks for more to stand a quarter: the owner, 2026-12-09, "like 25%") */
function xlPools(S){const W=xlWealth(S),a=S.andean,P={},F=S.layout.fixed==null?XL.FIXED:S.layout.fixed;
 for(const q of S.quarters){const w=W[q.id],pool=[];['poor','middle','rich'].forEach((c,i)=>{const share=w[i];if(!(share>0))return;const K=XL.HOUSES[c];
   pool.push([XL.modKey(S,c),share*(1-F)*(c==='poor'?XL.POOR_W:1)]);
   K.forEach(k=>pool.push([k,share*F*(1-a)/K.length]));pool.push([XL.HOUSES.andean[c],share*F*a]);});
  if(q.role==='market')XL.HOUSES.shops.forEach(k=>pool.push([k,.12]));
  P[q.id]=pool.map(([k,v])=>[k,+v.toFixed(4)]);}
 return P;}
/* maxSlope: core/city's steepest lot, 0.3 unless the town's layout sets its own (layout.maxSlope: Insens-Bēring's steeper wall on the
   re-run's model, 2026-11-24) */
/* md: the stance's largest drop under a lot (9 m; an Atitlan town 12 m: its houses step down in their own walls, the plinth
   only under what their slope forms do not take, Weaver's 40-degree flanks, 2026-12-09) */
const xlTune=(half,ms,md)=>({cell:2.5,rasterHalf:half,maxSlope:ms==null?.3:ms,exact:true,
 width:{avenue:10,main:8,side:5.5,alley:3,highway:10,lane:4.5},lot:{side:1.6,setback:1.4,rear:3,inset:1,step:3},
 classes:{rich:[['xa_rich_a',0]],middle:[['xa_mid_a',0],['xa_mid_c',0]],poor:[['xa_poor_c',0]]},fallback:{rich:'middle',middle:'poor',poor:null},
 civic:[],civicSpacing:120,voidMax:40,voidIters:0,voidBatch:0,sideSpacing:48,sideMax:200,alleyFrac:.25,blindMax:90,interiorDepth:9,interiorRounds:0,
 avenueSnap:60,ringGap:8,verge:7,wall:{},plazaArt:{},mapHalf:half,stance:'high',stanceOpt:{maxDrop:md==null?9:md}});
// a page point at (x, d): d metres inland of the waterline at x
const xlAt=(key,x,d)=>[x,xlRowZ(key,x,d)];
// a block between two contours (dA < dB inland) from x0 to x1, inset from its streets, in the level's frame
function xlBand(key,L,dA,dB,x0,x1,inset){const P=[],n=Math.max(1,Math.ceil((x1-x0)/90));
 for(let i=0;i<=n;i++){const x=x0+inset+(x1-x0-2*inset)*i/n;P.push(L.P(x,xlHugT(key)?xlRowZ(key,x,dA+inset):xlShoreZ(key,x)-dA-inset));}
 for(let i=n;i>=0;i--){const x=x0+inset+(x1-x0-2*inset)*i/n;P.push(L.P(x,xlHugT(key)?xlRowZ(key,x,dB-inset):xlShoreZ(key,x)-dB+inset));}
 return P;}
// the stream's east edge of the town at d: its line less the corridor
const xlEast=(G,d)=>xlStreamXd(G,d)-24;

// ---------------------------------------------------------------- the civic pieces: [key, x, d (inland of the waterline) | 'water' | 'beach' | 'ghat', ry, why, v]
// 'water': at the waterline, its deck 1.2 m over the lake (the quays, the sheds, the landing stair); 'beach': on the beach
// below the shore road; every other piece on its ground by core/city's stance
XL.WHY={xa_timber_yard:'a timber yard: the logs, the saw pit, the planks seasoning',xa_slipway:'a slipway: a hull on the stocks',xa_slip:'a slip: the barges hauled up',xa_drydock:'the dry dock: the Sultan\'s launches',xa_loom_house:'a loom house: thirty looms working',xa_saffron_house:'a saffron house: the drying loft over the picking floor',xa_kiln_yard:'a kiln yard: the kilns, the clay pit, the sherd heap',xa_tea_factory:'a tea factory: the leaf withered, rolled and fired',xa_sulfur_works:'the sulfur works: the crust beds and the melting shed',xa_bath:'the bath house over the hot spring',xa_windmill:'a windmill on the rim',xa_warehouse:'a warehouse',xa_teahouse:'a teahouse',
 xa_net_loft:'a net loft: the nets laid up and hung to dry on their frames',xa_fermentary:'a fermentary: the cacao sweating in its boxes',
 xa_apiary:'an apiary: the hive walls',xa_reeling_house:'a reeling house: the silk wound off the cocoons',xa_watermill:'a watermill',xa_workshop:'a workshop',
 xa_farm:'a drying floor (the beans spread in the sun)',xa_caravanserai:'the han at the road\'s start',xa_orchard_plot:'an orchard plot',
 xa_ghat:'the landing stair: the broad steps into the lake where the dugouts are drawn up and the washing done',
 xa_quay:'the quay: the launches\' and the market boat\'s landing',xa_temple:'the temple of the Decree',xa_governor:'the governor\'s house: the town\'s head, the Sultan\'s man',
 xa_shops:'the market\'s hall at the head of the square',xa_bridge:'the footbridge: the shore road over the stream',xa_fish_racks:'the fish racks: the catch drying',
 xa_boatshed:'a boat shed',xa_dye_works:'a dye works: the vats, the coppers, the cloth drying down to the beach',xa_granary:'the town\'s granary (the terraces\' grain and the hub\'s)',
 xa_smithy:'the smithy (the boats\' nails, the hoes)',xa_wayside_shrine:'a wayside shrine at a terrace stair\'s head',xa_serai_ruin:'the old caravan market, left empty when Thalaba moved up'};
XL.WATER_KEYS={xa_boatshed:1,xa_slipway:1,xa_slip:1,xa_drydock:1};   /* the beach's pieces that stand out into the lake (the rest stand on the beach): the boat sheds, and the shipwrights' slipways, slips and dry dock (L3: Sanles-Sī, Sēkrid-Rībhar's barge slips) */
// the main stair: the terrace stair nearest the landing
const xlMain=Lay=>Lay.stairs.reduce((a,b)=>Math.abs(b)<Math.abs(a)?b:a,Lay.stairs[0]);
// a beach piece fitted between the water and the shore road: the shore's turn across it, half that, then square-on, each set so
// its lowest front corner stands 4 m up the beach; the first whose back corners stay 5 m clear of the road; else 6 m further
// along (dir), at most six tries. {x, z, ry} or null
function xlBeachFit(key,D,x,dir){const R0=XL.SPECS[key].layout.road;
 /* the front's depth up the beach: 4 m, or as far as the beach takes to stand 0.3 m over the level (at most 10 m: Haibh's flat
    beach on the second move, 2026-11-24, is 0.13 m up at 4 m) */
 const PF=xlFit(key);let dfr=4;while(dfr<10&&xlProf(PF,dfr)<.3)dfr+=.5;
 for(let t=0;t<6;t++,x+=6*dir){const hw=D.w/2+10,sl=(xlShoreZ(key,x+hw)-xlShoreZ(key,x-hw))/(2*hw),rt=Math.max(-.35,Math.min(.35,Math.atan2(-sl,1)));
  for(const ry of[rt,rt/2,0]){const c=Math.cos(ry),s=Math.sin(ry),pt=(lx,lz)=>[x+lx*c+lz*s,-lx*s+lz*c];
   const fr=[pt(-D.w/2,D.d/2),pt(D.w/2,D.d/2),pt(0,D.d/2)],bk=[pt(-D.w/2,-D.d/2),pt(D.w/2,-D.d/2),pt(0,-D.d/2)];
   const z=Math.min(...fr.map(q=>xlShoreZ(key,q[0])-dfr-q[1]));   /* every front corner dfr m or more up the beach */
   if(Math.max(...bk.map(q=>xlShoreZ(key,q[0])-(q[1]+z)))<=R0-5)return{x,z,ry};}}
 return null;}
function xlBoxSpan(key,x,z,ry,w,d){const ca=Math.cos(ry),sa=Math.sin(ry);let lo=1e9,hi=-1e9;
 for(const sx of[-.5,0,.5])for(const sz of[-.5,0,.5]){const h=xlH(key,x+sx*w*ca+sz*d*sa,z-sx*w*sa+sz*d*ca);if(h<lo)lo=h;if(h>hi)hi=h;}
 return hi-lo;}
function xlCivicSpec(key){const S=XL.SPECS[key],G=xlGeo(key),L=S.layout,out=[],R=L.road,mk=L.market,main=xlMain(L);
 const lm=S.landmarks.filter(l=>l.at!=='slope'||l.key==='xa_shops'),has=k=>lm.some(l=>l.key===k);
 if(has('xa_ghat'))out.push(['xa_ghat',main,'ghat',0,XL.WHY.xa_ghat,0]);
 if(has('xa_quay'))out.push(['xa_quay',main-36,'water',0,XL.WHY.xa_quay,0]);
 // the beach: the shore's works in the spec's order, each side of the landing in turn, from the landing outward (the
 // sheds standing out into the lake); a side that is full passes its piece to the other
 const east=G.stream?G.stream.x-40:L.half+40,west=-L.half-40,cur=[main+(has('xa_ghat')?20:8),main-(has('xa_quay')?61:8)];let side=0;
 for(const w of S.works){if(w.at!=='shore')continue;for(let i=0;i<w.n;i++){const D=xlDims(w.key,0);if(!D)continue;let placed=false;
  if(L.levelBig&&!XL.WATER_KEYS[w.key]){let best=null;
   for(const sd of[0,1]){const dir=sd===0?1:-1,x0=sd===0?cur[0]+D.w/2:cur[1]-D.w/2,ok=sd===0?cur[0]+D.w<=east:cur[1]-D.w>=west;if(!ok)continue;
    const f=xlBeachFit(key,D,x0,dir);if(!f)continue;const sp=xlBoxSpan(key,f.x,f.z,f.ry,D.w,D.d);if(!best||sp<best.sp)best={sd,f,sp};}
   if(best){const why=XL.WHY[w.key]||'a work of the town\'s trade';out.push([w.key,best.f.x,{z:best.f.z,ry:best.f.ry},0,why,i%3]);placed=true;
    if(best.sd===0)cur[0]=best.f.x+D.w/2+8;else cur[1]=best.f.x-D.w/2-8;}}
  for(let t=0;t<2&&!placed;t++){const sd=(side+t)%2;
   const dir=sd===0?1:-1,x0=sd===0?cur[0]+D.w/2:cur[1]-D.w/2,ok=sd===0?cur[0]+D.w<=east:cur[1]-D.w>=west;if(!ok)continue;
   const why=XL.WHY[w.key]||'a work of the town\'s trade';
   if(XL.WATER_KEYS[w.key]){out.push([w.key,x0,'water',0,why,i%3]);placed=true;}
   else{const f=xlBeachFit(key,D,x0,dir);if(f){out.push([w.key,f.x,{z:f.z,ry:f.ry},0,why,i%3]);placed=true;}}
   if(placed){const xe=out[out.length-1][1];if(sd===0)cur[0]=xe+D.w/2+8;else cur[1]=xe-D.w/2-8;}}
  side=1-side;}}
 // the landmarks by the landing: either side of the main stair above the shore road, west first; the market's hall at the
 // head of the square; the bridge on the shore road over the stream
 const lc=[main-20,main+20];let ls=0;
 for(const l of lm){if(l.key==='xa_ghat'||l.key==='xa_quay'||l.key==='xa_bridge')continue;const D=xlDims(l.key,0);if(!D)continue;
  if(l.key==='xa_shops'){if(mk){const D=xlDims('xa_shops',0);out.push(['xa_shops',mk.x,(mk.d0==null?R+6:mk.d0)+mk.d-D.d/2,0,XL.WHY.xa_shops,0]);}continue;}   /* inside the square's head */
  let sUse=ls;if(L.levelBig){const dL=R+D.d/2+8,xA=lc[0]-D.w/2,xB=lc[1]+D.w/2,pA=xlAt(key,xA,dL),pB=xlAt(key,xB,dL);
   const okM=xx=>!mk||Math.abs(xx-mk.x)>=mk.w/2+D.w/2+6;
   const sA=okM(xA)?xlBoxSpan(key,pA[0],pA[1],0,D.w,D.d):1e9,sB=okM(xB)?xlBoxSpan(key,pB[0],pB[1],0,D.w,D.d):1e9;
   if(sA<1e8||sB<1e8)sUse=sA<=sB?0:1;}
  const x=sUse===0?lc[0]-D.w/2:lc[1]+D.w/2;if(sUse===0)lc[0]-=D.w+6;else lc[1]+=D.w+6;ls=1-sUse;
  out.push([l.key,x,R+D.d/2+8,0,XL.WHY[l.key]||'a landmark',0,true]);}
 if(has('xa_bridge')&&G.stream)out.push(['xa_bridge',xlStreamXd(G,R),R,Math.PI/2,XL.WHY.xa_bridge,0]);
 return out;}
function xlPlaceCivic(key,C,L,list){const K=KCITY.lib,SLx=K.SL,PLAN_=K.plan(),out=[];
 for(let [k,x,dd,ry,why,v0,swing,inBlock] of list){const D=xlDims(k,v0|0),v=D?D.v:v0|0;if(!D){out.push({key:k,err:'no def'});continue;}
  /* every piece turned to the shore's line across its own width and 10 m either side (at most 20 degrees; its front to the
     lake), so on a curving or jagged shore no corner reaches across the shore road or a contour row; its x kept */
  if(dd&&typeof dd==='object'){const q=L.P(x,dd.z),r=dd.ry+ry,u=[Math.cos(r),-Math.sin(r)],o=K.obb(q,u,D.w/2,D.d/2);   /* a fitted beach piece (xlBeachFit) */
   const lot={id:PLAN_.lots.length,cls:'landmark',role:why,key:k,v,slot:0,wealth:1,x:q[0],z:q[1],y:0,ry:r,w:D.w,d:D.d,h:D.h,lot:o,bo:o,way:-1,side:0,s:0,born:1,died:null,civic:true,why};
   const st=KCITY.stance(o,(a,b)=>L.h(a,b),{maxDrop:12});lot.y=st?st.y:L.h(q[0],q[1]);if(st)lot.drop=st.drop;
   PLAN_.lots.push(lot);SLx.hashLot(lot);SLx.register(lot);SLx.R.stampPoly(K.obbCorners(K.obb(q,u,D.w/2+3,D.d/2+3)),K.OCC.HARD,lot.id);out.push(lot);continue;}
  const num=typeof dd==='number'&&!!xlHugT(key),zs=num?xlRowZ(key,x,dd)+dd:xlShoreZ(key,x),hw=D.w/2+10,sl=num?xlRowSl(key,x,dd,hw):(xlShoreZ(key,x+hw)-xlShoreZ(key,x-hw))/(2*hw),R0=XL.SPECS[key].layout.road;   /* a piece at a depth stands on its row (xlRowZ: layout.hug's contour rows) and turns with it */
  /* a beach piece turns no further than its swing leaves it clear of the water and of the shore road (its depth plus 5 m in
     front and 5 m behind) */
  /* a host in a block between two contour rows turns with them whatever the shore does (the rows follow the shore's line):
     held at 20 degrees on a shore bent harder (the re-run's model, 2026-11-24) it stood askew and its corners reached a row */
  const cap=dd==='beach'?Math.asin(Math.max(0,Math.min(.34,(R0-10-D.d)/D.w))):inBlock?1.2:.35,rt=Math.max(-cap,Math.min(cap,Math.atan2(-sl,1)));
  const off=dd==='ghat'?-1.7:dd==='water'?-D.d/2+5:dd==='beach'?-D.d/2-5-Math.abs(Math.sin(rt))*D.w/2:-dd-(swing?Math.abs(Math.sin(rt))*D.w/2:0);   /* + toward the lake; a turned landmark above the road set back by its swing */
  const x1=x;let z=zs+off;
  /* a landmark above the shore road: its depth was measured at its middle's x, but on a bent shore (the re-run's model,
     2026-11-24: Phlōting-Hēr's han) a corner stands where the shore lies nearer; stepped inland until every corner, measured at
     its own x, clears the road's line by 5 m (the road's half width and a metre) */
  if(swing)for(let it=0;it<8;it++){const c=Math.cos(ry+rt),s=Math.sin(ry+rt);let dmin=1e9;
   for(const [a,b] of [[1,1],[1,-1],[-1,1],[-1,-1]]){const cx=x1+c*a*D.w/2+s*b*D.d/2,cz=z-s*a*D.w/2+c*b*D.d/2;dmin=Math.min(dmin,xlDwInv(key,cx,xlShoreZ(key,cx)-cz));}
   const need=R0+5-dmin;if(need<=.05)break;z-=need;}
  ry=ry+rt;
  const q=L.P(x1,z),u=[Math.cos(ry),-Math.sin(ry)],o=K.obb(q,u,D.w/2,D.d/2);
  const lot={id:PLAN_.lots.length,cls:'landmark',role:why,key:k,v,slot:0,wealth:1,x:q[0],z:q[1],y:0,ry,w:D.w,d:D.d,h:D.h,lot:o,bo:o,way:-1,side:0,s:0,born:1,died:null,civic:true,why};
  const st=KCITY.stance(o,(a,b)=>L.h(a,b),{maxDrop:12});lot.y=st?st.y:L.h(q[0],q[1]);if(st)lot.drop=st.drop;
  if(dd==='water'||dd==='ghat'){lot.y=1.2;delete lot.drop;lot.water=true;}   /* the deck at the strand's foot, 1.2 m over the lake */
  if(/_ruin$|^xa_ruin_/.test(k)){lot.y=L.h(q[0],q[1]);delete lot.drop;lot.ruin=true;}   /* a ruin follows the ground itself (88h) */
  PLAN_.lots.push(lot);SLx.hashLot(lot);SLx.register(lot);SLx.R.stampPoly(K.obbCorners(K.obb(q,u,D.w/2+3,D.d/2+3)),K.OCC.HARD,lot.id);out.push(lot);}
 return out;}
// the stream's corridor kept open (green) up the slope, 16 m either side (but where the bridge stands)
function xlStreamClear(key,G,R,L,OCC){const S=xlStream(key);if(!S)return;let a=null;for(const p of S.pts){const q=L.P(p[0],p[1]);if(a)R.eachNearSeg(a,q,16,k=>{if(R.occ[k]!==OCC.HARD)R.occ[k]=OCC.GREEN;});a=q;}}
// a quarter's gaps between houses and its gardens, by its role
/* the gaps between neighbours along a street (m) and the share of frontage left as a garden: an Atitlan hill town's, wall nearly
   to wall up the slope, a few gaps a stair or a garden (the owner, 2026-12-08: "denser and more chaotic"; were [3,7] and .1) */
XL.GAPS={harbour:[.6,2.5],market:[.4,1.6],residential:[.6,3],farm:[2,6],industry:[1.5,4],civic:[1.5,4],ruin:[3,8]};
XL.GARDEN={harbour:.03,market:.02,residential:.04,farm:.14,industry:.04,civic:.06,ruin:.12};
/* the courts' fill (core/city frontage-courts): plots that may stand 0.8 m apart, a shallow setback, the blocks' insides packed on
   a 7 m lattice turned every way, few and small yards; a house 34 m in from its street still fronts it (a passage between the\n   frontage houses: the blocks' 28 m middles filled) */
XL.COURTS={step:6,sides:99,margin:.4,setback:1.1,infill:{step:7,jitter:3,yard:.1,yardR:5,yardReach:22,dooryard:1.4,reach:34}};
// the ruined quarter's pool: the ruins the size of the kit's small, middling and large houses (88h)
XL.RUIN_POOL=[['xa_ruin_s',4],['xa_ruin_m',4],['xa_ruin_l',1]];
// the quarter that takes the slope's leftover blocks: the one the spec marks `rest`, else its largest slope quarter
const xlRest=S=>S.quarters.find(q=>q.rest)||S.quarters.filter(q=>q.at==='slope').sort((a,b)=>b.share-a.share)[0]||null;
// the households a quarter holds: its share of the tune's (the ruined quarter: the spec's count of ruins)
function xlQuarterTargets(key){const S=XL.SPECS[key],target=XL.households(key),out={};let assigned=0;const live=S.quarters.filter(q=>q.role!=='ruin');
 live.forEach((q,i)=>{const t=i===live.length-1?target-assigned:Math.round(q.share*target);assigned+=t;out[q.id]=t;});
 for(const q of S.quarters)if(q.role==='ruin')out[q.id]=S.ruins?S.ruins.houses:0;
 return out;}

// ---------------------------------------------------------------- the town's steps
/* THE CANYON LANES (layout.hug.fill; the owner, 2026-12-09: Weaver's canyon floor stood empty between its contour rows). Where two
   contour rows part further than hug.fill m (up a valley the rows follow its contours far apart, 40 to 236 m at Weaver's mouth), n
   lanes run between them at even shares of the gap, over the stretch where each band keeps hug.minLane m (24), each end carried to the
   nearest terrace stair within 70 m (so a lane meets the town's streets); [{j, n, xa, xb}] */
function xlCanyonLanes(key){const S=XL.SPECS[key],Lay=S.layout,H=Lay.hug,rows=Lay.rows,out=[];if(!H||!H.fill||!xlHugT(key))return out;
 const G=xlGeo(key),west=-Lay.half,minL=H.minLane==null?24:H.minLane;
 const halfE=Lay.halfE==null?Lay.half:Lay.halfE;
 for(let j=0;j<rows.length-1;j++){const east=G.stream?Math.min(halfE,xlEast(G,(rows[j]+rows[j+1])/2)):halfE,gap=x=>xlDw(key,x,rows[j+1])-xlDw(key,x,rows[j]);
  if((H.skip||[]).includes(j))continue;   /* hug.skip: a band kept whole (Weaver's 124-180 band: its regular houses back to back) */
  let n=0;for(let x=west;x<=east;x+=10)n=Math.max(n,Math.ceil(gap(x)/H.fill)-1);if(n<1)continue;
  /* the longest stretch where every band keeps minLane */
  let best=null,cur=null;for(let x=west;x<=east+.1;x+=10){if(gap(x)/(n+1)>=minL){if(!cur)cur=[x,x];cur[1]=x;}else if(cur){if(!best||cur[1]-cur[0]>best[1]-best[0])best=cur;cur=null;}}
  if(cur&&(!best||cur[1]-cur[0]>best[1]-best[0]))best=cur;if(!best||best[1]-best[0]<60)continue;
  let [xa,xb]=best;const st=Lay.stairs.slice().sort((a,b)=>a-b);
  const lo=st.filter(s=>s<=xa&&xa-s<=70&&gap(s)/(n+1)>=minL*.75).pop(),hi=st.filter(s=>s>=xb&&s-xb<=70&&gap(s)/(n+1)>=minL*.75)[0];
  /* hug.snapIn: an end with no stair within 70 m outward drawn in to the stair inside it (within snapIn m), so no strip of a column
     is left between the lane's end and the stair (Weaver's 45-55 m strips at the canyon's edges held 2 to 5 houses, 2026-12-09) */
  const sIn=H.snapIn||0,lo2=lo==null&&sIn?st.filter(s=>s>xa&&s-xa<=sIn&&s<xb-60)[0]:null,hi2=hi==null&&sIn?st.filter(s=>s<xb&&xb-s<=sIn&&s>xa+60).pop():null;
  if(lo!=null)xa=lo;else if(lo2!=null)xa=lo2;if(hi!=null)xb=hi;else if(hi2!=null)xb=hi2;if(xa<=west+20)xa=west;if(xb>=east-20)xb=east;out.push({j,n,xa,xb});}   /* an end within 20 m of the town's edge runs to it (its blocks split to the edge) */
 return out;}
// a band between shares fA and fB of the warped gap between rows dA and dB (the canyon lanes' blocks)
function xlBandW(key,L,dA,dB,fA,fB,x0,x1,inset){const P=[],n=Math.max(1,Math.ceil((x1-x0)/30)),zf=(x,f)=>{const a=xlDw(key,x,dA),b=xlDw(key,x,dB);return xlShoreZ(key,x)-(a+(b-a)*f);};
 for(let i=0;i<=n;i++){const x=x0+inset+(x1-x0-2*inset)*i/n;P.push(L.P(x,zf(x,fA)-inset));}
 for(let i=n;i>=0;i--){const x=x0+inset+(x1-x0-2*inset)*i/n;P.push(L.P(x,zf(x,fB)+inset));}
 return P;}
function xlSmoothPts(pts,passes){let P=pts.map(p=>[p[0],p[1]]);
 for(let it=0;it<passes;it++){if(P.length<3)break;const N=[P[0]];
  for(let i=0;i<P.length-1;i++){const a=P[i],b=P[i+1];if(i>0)N.push([a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25]);if(i<P.length-2)N.push([a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75]);}
  N.push(P[P.length-1]);P=N;}
 const out=[P[0]];for(let i=1;i<P.length;i++){const a=out[out.length-1],b=P[i],d=Math.hypot(b[0]-a[0],b[1]-a[1]);
  if(d>12){const m=Math.ceil(d/9);for(let k=1;k<=m;k++)out.push([a[0]+(b[0]-a[0])*k/m,a[1]+(b[1]-a[1])*k/m]);}
  else if(d>=2.5||i===P.length-1)out.push(b);}
 return out;}
function xlPlaceDirect(key,L,k,x,z,ry,why,v0,mode){const K=KCITY.lib,SLx=K.SL,PLAN_=K.plan(),D=xlDims(k,v0|0),v=D?D.v:v0|0;if(!D)return null;
 const q=L.P(x,z),u=[Math.cos(ry),-Math.sin(ry)],o=K.obb(q,u,D.w/2,D.d/2);
 const lot={id:PLAN_.lots.length,cls:'landmark',role:why,key:k,v,slot:0,wealth:1,x:q[0],z:q[1],y:0,ry,w:D.w,d:D.d,h:D.h,lot:o,bo:o,way:-1,side:0,s:0,born:1,died:null,civic:true,why};
 if(mode==='water'){lot.y=1.2;lot.water=true;}
 else if(mode==='ruin'||/_ruin$|^xa_ruin_/.test(k)){lot.y=L.h(q[0],q[1]);lot.ruin=true;}
 else{const st=KCITY.stance(o,(a,b)=>L.h(a,b),{maxDrop:22});lot.y=st?st.y:L.h(q[0],q[1]);if(st)lot.drop=st.drop;}
 PLAN_.lots.push(lot);SLx.hashLot(lot);SLx.register(lot);
 const pad=mode==='bridge'?.2:2.6;
 SLx.R.stampPoly(K.obbCorners(K.obb(q,u,D.w/2+pad,D.d/2+pad)),K.OCC.HARD,lot.id);return lot;}
/* Data-driven organic central-square & branching-avenue planner for the 7 North-Shore lake towns (2026-12-10):
   Handles each town's civic landmarks, Order chapel (XL.temple), stream ravine & footbridge, west caravan/millrace quarter
   (Phlōting-Hēr), bench orchards & apiaries, Ansestral-Bhōis's waterfront village + 331-house ruined upper town, and strict
   5x5 plinth-padded road clearance so zero buildings or stone terrace decks ever encroach on a street. */
function xlNorthBranchSteps(key,T){const S=XL.SPECS[key],G=xlGeo(key),Lay=S.layout,BR=Lay.branch,L=T.L,K=()=>KCITY.lib;
 const sqW=BR.sq.w==null?64:BR.sq.w,sqD=BR.sq.d==null?52:BR.sq.d,hx=BR.hx==null?0:BR.hx,R0=Lay.road;
 const sq={x:BR.sq.x,z:Math.min(BR.sq.z,xlShoreZ(key,BR.sq.x)-126)};
 const west=-Lay.half,halfE=Lay.halfE==null?Lay.half:Lay.halfE,top=G.benches.length?G.benches[G.benches.length-1].d1:360;
 const eastLim=d=>G.stream?Math.min(halfE,xlEast(G,d)):halfE;
 const hwSq=sqW/2,hdSq=sqD/2;
 const sqPoly=[[sq.x-hwSq+4,sq.z+hdSq],[sq.x+hwSq-4,sq.z+hdSq],[sq.x+hwSq,sq.z+hdSq-4],[sq.x+hwSq,sq.z-hdSq+4],
  [sq.x+hwSq-4,sq.z-hdSq],[sq.x-hwSq+4,sq.z-hdSq],[sq.x-hwSq,sq.z-hdSq+4],[sq.x-hwSq,sq.z+hdSq-4]];
 const tq=xlQuarterTargets(key);T.quarterTarget=tq;
 T.blocks=S.quarters.map((q,qi)=>({id:'br-'+q.id,i:qi,j:0,quarter:q.id,kind:q.id,poly:[L.P(west-40,15),L.P(halfE+40,15),L.P(halfE+40,-top-40),L.P(west-40,-top-40)]}));
 const gradP=(x,z)=>[(xlH(key,x+3,z)-xlH(key,x-3,z))/6,(xlH(key,x,z+3)-xlH(key,x,z-3))/6];
 const hasLm=k=>S.landmarks.some(l=>l.key===k);
 const vOf=(kk,i)=>{const D=xlDims(kk,0);return i%Math.max(1,(D&&D.nv)||3);};
 const segDist2=(px,pz,ax,az,bx,bz)=>{const dx=bx-ax,dz=bz-az,l2=dx*dx+dz*dz;
  const t=l2>1e-9?Math.max(0,Math.min(1,((px-ax)*dx+(pz-az)*dz)/l2)):0;
  return Math.hypot(ax+dx*t-px,az+dz*t-pz);};
 const hitsWay5=(cL,u0,wB,dB,pad)=>{const allW=K().plan().ways,v0=[-u0[1],u0[0]],hw=wB/2,hd=dB/2;
  for(const sx of[-1,-.5,0,.5,1])for(const sz of[-1,-.5,0,.5,1]){
   const px=cL[0]+u0[0]*(hw*sx)+v0[0]*(hd*sz),pz=cL[1]+u0[1]*(hw*sx)+v0[1]*(hd*sz);
   for(const w of allW){const lim=w.w/2+pad;
    for(let i=1;i<w.pts.length;i++)if(segDist2(px,pz,w.pts[i-1][0],w.pts[i-1][1],w.pts[i][0],w.pts[i][1])<lim)return true;}}
  return false;};
 const badWaterOrStream=(px,pz,ry,wB,dB)=>{const ca=Math.cos(ry),sa=Math.sin(ry);
  for(const sx of[-.5,0,.5])for(const sz of[-.5,0,.5]){
   const qx=px+ca*(wB*sx)+sa*(dB*sz),qz=pz-sa*(wB*sx)+ca*(dB*sz);
   if(xlH(key,qx,qz)<.32)return true;
   if(G.stream){const d=xlShoreZ(key,qx)-qz;if(d>-5&&d<G.stream.to+12&&Math.abs(qx-xlStreamXd(G,Math.max(0,d)))<13.5)return true;}}
  return false;};
 let deferredShoreWorks=[];
 return[
 {name:'the ground',run(C){const k=K(),R=k.SL.R=new k.Raster(C.tune.rasterHalf,C.tune.cell);R.occ.fill(k.OCC.OUT);
   const eastZ=G.stream?G.stream.x+80:halfE+70,Z=[];
   for(let x=west-70;x<=eastZ;x+=25)Z.push(L.P(x,xlShoreZ(key,x)-3));
   for(let x=eastZ;x>=west-70;x-=25)Z.push(L.P(x,xlShoreZ(key,x)-top-24));
   k.SL.R.land=KCITY.site.zoneRaster(R,Z,{dry:1,h:L.h});k.SL.minSpacing=14;k.plan().zone=Z;
   xlStreamClear(key,G,R,L,k.OCC);
   const mq=sqPoly.map(p=>L.P(p[0],p[1]));R.stampPoly(mq,k.OCC.GREEN,-1);
   k.plan().greens.push({id:0,kind:'plaza',poly:mq,district:'the central market and temple square',born:2});
   for(const F of T.fields)R.stampPoly(F.poly.map(p=>L.P(p[0],p[1])),k.OCC.GREEN,-1);}},
 {name:'the civic pieces',run(C){const civ=[],push=l=>{if(l)civ.push(l);};deferredShoreWorks=[];
   /* 1. Harbour landing (ghat & quay) + water/beach works */
   const wetFrontZ=(kk,xx,off0)=>{const Dk=xlDims(kk,0),hd=Dk?Dk.d/2:6;let zz=xlShoreZ(key,xx)+off0;
    for(let it=0;it<45&&xlH(key,xx,zz+hd)>=-.25;it++)zz+=1.0;
    return zz;};
   if(hasLm('xa_ghat'))push(xlPlaceDirect(key,L,'xa_ghat',hx,wetFrontZ('xa_ghat',hx,-1.7),0,XL.WHY.xa_ghat,0,'water'));
   if(hasLm('xa_quay'))push(xlPlaceDirect(key,L,'xa_quay',hx-38,wetFrontZ('xa_quay',hx-38,-3.0),0,XL.WHY.xa_quay,0,'water'));
   const eastB=G.stream?G.stream.x-28:halfE+32,westB=west-32,cur=[hx+20,hx-62];let wSide=0;
   /* Place waterline boatsheds first, then dry beach racks/works; defer any excess shore works to inland strand frontage */
   const shoreW=S.works.filter(w=>w.at==='shore').slice().sort((a,b)=>(XL.WATER_KEYS[b.key]?1:0)-(XL.WATER_KEYS[a.key]?1:0));
   for(const w of shoreW){const D=xlDims(w.key,0);if(!D)continue;
    for(let i=0;i<w.n;i++){
     if(XL.WATER_KEYS[w.key]){let done=false;
      for(let t=0;t<2&&!done;t++){const sd=(wSide+t)%2,x0=sd===0?cur[0]+D.w/2:cur[1]-D.w/2;
       if(sd===0?x0+D.w/2>eastB:x0-D.w/2<westB)continue;
       const sl=(xlShoreZ(key,x0+12)-xlShoreZ(key,x0-12))/24,rt=Math.max(-.32,Math.min(.32,Math.atan2(-sl,1)));
       push(xlPlaceDirect(key,L,w.key,x0,xlShoreZ(key,x0)-D.d/2+5,rt,XL.WHY[w.key]||'a boat shed',vOf(w.key,i),'water'));
       if(sd===0)cur[0]=x0+D.w/2+6;else cur[1]=x0-D.w/2-6;done=true;}
      wSide=1-wSide;continue;}
     let best=null;
     for(const sd of[0,1]){const dir=sd===0?1:-1,x0=sd===0?cur[0]+D.w/2:cur[1]-D.w/2;
      if(sd===0?x0+D.w/2>eastB:x0-D.w/2<westB)continue;
      const f=xlBeachFit(key,D,x0,dir);if(!f)continue;
      if(sd===0?f.x+D.w/2>eastB:f.x-D.w/2<westB)continue;
      if(badWaterOrStream(f.x,f.z,f.ry,D.w,D.d)&&!{xa_fish_racks:1,xa_dye_works:1}[w.key])continue;
      const sp=xlBoxSpan(key,f.x,f.z,f.ry,D.w,D.d);if(!best||sp<best.sp)best={sd,f,sp};}
     if(best){push(xlPlaceDirect(key,L,w.key,best.f.x,best.f.z,best.f.ry,XL.WHY[w.key]||'a shore work',vOf(w.key,i),'ground'));
      if(best.sd===0)cur[0]=best.f.x+D.w/2+5.5;else cur[1]=best.f.x-D.w/2-5.5;}
     else deferredShoreWorks.push({key:w.key,v:vOf(w.key,i)});}}
   /* 2. Central Market & Temple Square landmarks + Order Chapel */
   const steepSq=Math.hypot(...gradP(sq.x,sq.z))>.26;
   if(hasLm('xa_temple')){const Dt=xlDims('xa_temple',0);push(xlPlaceDirect(key,L,'xa_temple',sq.x,sq.z-hdSq-15-Dt.d/2,0,XL.WHY.xa_temple,0,'ground'));}
   if(hasLm('xa_governor')){const Dg=xlDims('xa_governor',0);
    const gry=steepSq?Math.atan2(-gradP(sq.x-hwSq-15-Dg.d/2,sq.z)[0],-gradP(sq.x-hwSq-15-Dg.d/2,sq.z)[1]):Math.PI/2;
    push(xlPlaceDirect(key,L,'xa_governor',sq.x-hwSq-15-(steepSq?Dg.w/2:Dg.d/2),sq.z,gry,XL.WHY.xa_governor,0,'ground'));}
   if(hasLm('xa_shops')){const Ds=xlDims('xa_shops',0);
    const sry=steepSq?Math.atan2(-gradP(sq.x+hwSq+15+Ds.d/2,sq.z)[0],-gradP(sq.x+hwSq+15+Ds.d/2,sq.z)[1]):-Math.PI/2;
    push(xlPlaceDirect(key,L,'xa_shops',sq.x+hwSq+15+(steepSq?Ds.w/2:Ds.d/2),sq.z,sry,XL.WHY.xa_shops,0,'ground'));}
   const TE=XL.temple(key);
   if(TE){const tk=XL.TEMPLE_KEY[TE.tier],Do=xlDims(tk,0);
    if(Do){let ox=sq.x+hwSq+16+Do.d/2,oz=sq.z,ory=-Math.PI/2;
     if(hasLm('xa_shops')){ox=sq.x-hwSq-38-Do.w/2;oz=sq.z-hdSq-36-Do.d/2;ory=0;}
     const ol=xlPlaceDirect(key,L,tk,ox,oz,ory,'the lake\'s temple of the '+TE.order+' Order',0,'ground');
     if(ol){ol.order=TE.order;ol.tseed=TE.seed;ol.tid=TE.id;push(ol);}else T.templeMissed=TE.id;}}
   if(hasLm('xa_serai_ruin')){
    let bestS=null;
    for(let sx=-90;sx<=90;sx+=18)for(let sz=-285;sz<=-205;sz+=18){
     if(Math.abs(sx)<32)continue;
     const sp=xlBoxSpan(key,sx,sz,0,34,28);if(!bestS||sp<bestS.sp)bestS={x:sx,z:sz,sp};}
    const sr=bestS||{x:54,z:-240};
    push(xlPlaceDirect(key,L,'xa_serai_ruin',sr.x,sr.z,0,XL.WHY.xa_serai_ruin,0,'ruin'));}
   const sh=S.works.find(w=>w.key==='xa_wayside_shrine');
   if(sh){
    const shRy=(px,pz)=>{const g=gradP(px,pz),gl=Math.hypot(g[0],g[1]);return gl>.08?Math.atan2(-g[0],-g[1]):0;};
    if(sh.n>=1)push(xlPlaceDirect(key,L,'xa_wayside_shrine',sq.x-23,sq.z-hdSq-14,shRy(sq.x-23,sq.z-hdSq-14),'the west shrine at the temple square',0,'ground'));
    if(sh.n>=2)push(xlPlaceDirect(key,L,'xa_wayside_shrine',sq.x+23,sq.z-hdSq-14,shRy(sq.x+23,sq.z-hdSq-14),'the east shrine at the temple square',1,'ground'));
    if(sh.n>=3&&G.benches.length){const bp=xlAt(key,-52,G.benches[0].d0+18);push(xlPlaceDirect(key,L,'xa_wayside_shrine',bp[0],bp[1],shRy(bp[0],bp[1]),'the wayside shrine on bench 1',2,'ground'));}
    if(sh.n>=4&&G.benches.length){const bp2=xlAt(key,52,G.benches[G.benches.length>1?1:0].d0+18);push(xlPlaceDirect(key,L,'xa_wayside_shrine',bp2[0],bp2[1],shRy(bp2[0],bp2[1]),'the wayside shrine on bench 2',3,'ground'));}}
   /* 3. Bench works (apiaries, rearing workshops) & bench orchard plots (cacao, mulberry) */
   const bw=xlPlaceCivic(key,C,L,xlBenchWorks(key).map(([wk,bx,bd])=>[wk,bx,bd,0,XL.WHY[wk]||'a bench work',0,false,true]));
   for(const l of bw)push(l);
   const FS=Lay.fields||{};
   if(FS.orchard)for(const F of T.fields){
    const op=xlPlaceCivic(key,C,L,(F.plots||[]).map(([px,pd])=>['xa_orchard_plot',px,pd,0,'the '+(F.crop||'orchard')+' plot on bench '+(F.bench+1),FS.plot|0,false,true]));
    for(const l of op)push(l);}
   T.civic=civ;}},
 {name:'branching avenues, streets and alleys',run(C){const k=K(),S_=k.SL,R=S_.R,OCC=k.OCC;
   const addW=(cls,ptsP,tag,wOpt)=>{const pts=ptsP.map(p=>L.P(p[0],p[1]));if(wOpt!=null)C.tune.width[cls]=wOpt;return S_.addWay(cls,pts,3,{tag});};
   const onHard=(x,z,m)=>{const q=L.P(x,z);return T.civic.some(l=>{if(!l.bo||l.water||l.key==='xa_bridge'||l.key==='xa_wayside_shrine')return false;const dx=q[0]-l.bo.c[0],dz=q[1]-l.bo.c[1],u=dx*l.bo.u[0]+dz*l.bo.u[1],v=-dx*l.bo.u[1]+dz*l.bo.u[0];return Math.abs(u)<l.bo.hw+m&&Math.abs(v)<l.bo.hd+m;});};
   const segHitsHard=(a,b,m)=>{const n=Math.max(2,Math.ceil(Math.hypot(b[0]-a[0],b[1]-a[1])/3));
    for(let i=0;i<=n;i++)if(onHard(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n,m))return true;
    return false;};
   const routeClear=(pts,m)=>{const out=[pts[0].slice()];
    for(let i=1;i<pts.length;i++){const prev=out[out.length-1],cur=pts[i].slice();
     if(i<pts.length-1&&onHard(cur[0],cur[1],m)){
      let fixed=false;
      for(const rad of[10,18,26,36])for(const [dx,dz] of [[0,-1],[0,1],[-1,0],[1,0],[-.7,-.7],[.7,-.7]]){
       if(!onHard(cur[0]+dx*rad,cur[1]+dz*rad,m)&&!segHitsHard(prev,[cur[0]+dx*rad,cur[1]+dz*rad],m*.85)){cur[0]+=dx*rad;cur[1]+=dz*rad;fixed=true;break;}
       if(fixed)break;}}
     if(segHitsHard(prev,cur,m*.9)){
      const mx=(prev[0]+cur[0])*.5,mz=(prev[1]+cur[1])*.5;
      for(const rad of[12,22,34,46])for(const [dx,dz] of [[0,-1],[0,1],[-1,0],[1,0]]){
       const wp=[mx+dx*rad,mz+dz*rad];
       if(!segHitsHard(prev,wp,m*.85)&&!segHitsHard(wp,cur,m*.85)){out.push(wp);break;}}}
     out.push(cur);}
    return out;};
   /* 1. Central Square Promenade & Cross Walks */
   const nG=[sq.x,sq.z+hdSq+6],sG=[sq.x,sq.z-hdSq-6],nwG=[sq.x-hwSq-1,sq.z+hdSq+2],swG=[sq.x-hwSq-1,sq.z-hdSq-2],neG=[sq.x+hwSq+1,sq.z+hdSq+2],seG=[sq.x+hwSq+1,sq.z-hdSq-2];
   const wProm=addW('avenue',xlSmoothPts([nG,nwG,[sq.x-hwSq-7,sq.z],swG,sG],1),'the temple square west promenade',6.5);
   const eProm=addW('avenue',xlSmoothPts([nG,neG,[sq.x+hwSq+7,sq.z],seG,sG],1),'the temple square east promenade',6.5);
   addW('lane',[nG,[sq.x,sq.z],sG],'the square temple walk',4.5);
   addW('lane',[[sq.x-hwSq-7,sq.z],[sq.x,sq.z],[sq.x+hwSq+7,sq.z]],'the square market walk',4.5);
   /* 2. Harbour Strand & Stream Footbridge (mouth) + Bench agricultural lanes */
   const stX0=west+12,stX1=G.stream?G.stream.x+42:halfE-12,strandPts=[];
   for(let x=stX0;x<=stX1;x+=10){let z=xlShoreZ(key,x)-R0;while(onHard(x,z,7.4)&&z>xlShoreZ(key,x)-R0-52)z-=2.5;strandPts.push([x,z]);}
   const smStrand=xlSmoothPts(strandPts,1);
   for(let i=0;i<smStrand.length;i++)while(onHard(smStrand[i][0],smStrand[i][1],6.2)&&smStrand[i][1]>xlShoreZ(key,smStrand[i][0])-R0-54)smStrand[i][1]-=2.0;
   const strand=addW('main',smStrand,'the harbour strand',6);
   if(hasLm('xa_bridge')&&G.stream){
    const bx0=xlStreamXd(G,R0),bz0=xlShoreZ(key,bx0)-R0,q0=L.P(bx0,bz0),np=strand.F.nearest(q0);
    const pB=strand.F.at(np.s),tB=strand.F.tan(np.s,6),bx=pB[0]+L.o[0],bz=pB[1]+L.o[1],bry=Math.atan2(tB[0],tB[1]);
    const bl=xlPlaceDirect(key,L,'xa_bridge',bx,bz,bry,XL.WHY.xa_bridge,0,'bridge');
    if(bl){
     const hA=xlH(key,bx-tB[0]*10.5,bz-tB[1]*10.5),hB=xlH(key,bx+tB[0]*10.5,bz+tB[1]*10.5);
     bl.y=+(Math.max(hA,hB)+.24).toFixed(3);delete bl.drop;
     T.civic.push(bl);}}
   const strandAt=x=>{let best=strandPts[0],bd=1e9;for(const p of strandPts){const d=Math.abs(p[0]-x);if(d<bd){bd=d;best=p;}}return[best[0],best[1]];};
   const benchWays=[],bPt=(bi,x)=>{const B=G.benches[bi];if(!B)return[x,-top];
    const P=benchWays[bi];if(!P)return xlAt(key,x,B.d0+7);
    let best=P[0],bd=1e9;for(const p of P){const d=Math.abs(p[0]-x);if(d<bd){bd=d;best=p;}}return[best[0],best[1]];};
   for(const B of G.benches){const P=[];for(let x=B.x0+6;x<=B.x1-6;x+=15)P.push(xlAt(key,x,B.d0+7));benchWays.push(P);addW('lane',P,'the lane on bench '+(B.i+1),4.5);}
   /* 3. Radiating Primary Avenues off the Central Square (climbing to bench 1 -> bench 2 along x = 0 stair corridor so zero bench works/fields are crossed!) */
   const avenues=[wProm,eProm],eA=Math.min(halfE-22,eastLim(180)-18),wA=west+22;
   const stMid=Lay.stairs.indexOf(0)>=0?0:xlMain(Lay),stW0=Lay.stairs[0],stE0=Lay.stairs[Lay.stairs.length-1];
   const midZ1=-(G.benches.length?G.benches[0].d0-34:250),midZ0=(sq.z-hdSq-36+midZ1)/2;
   const inSt=(xx,zz)=>[xx,Math.min(zz,strandAt(xx)[1]-16)];
   const wH1=inSt(wA*.48,sq.z+26),wH2=inSt(wA*.78,sq.z+38),wH3=inSt(wA,sq.z+30);
   const eH1=inSt(eA*.48,sq.z+24),eH2=inSt(eA*.78,sq.z+36),eH3=inSt(eA,sq.z+26);
   const avSpecs=[
    ['the harbour avenue',[nG,[sq.x+(hx-sq.x)*.45,(sq.z+hdSq+strandAt(hx)[1])*.5],strandAt(hx)]],
    ['the upper valley avenue',[swG,[sq.x-34,sq.z-hdSq-28],[-22,midZ0],[stMid,midZ1],bPt(0,stMid),bPt(G.benches.length>1?1:0,stMid)]],
    ['the east valley avenue',[seG,[sq.x+34,sq.z-hdSq-28],[38,midZ0],[Math.min(eA-10,stE0),midZ1],bPt(0,Math.min(eA-10,stE0))]],
    ['the west harbour avenue',[nwG,wH1,wH2,wH3]],
    ['the west harbour link',[wH1,[wA*.52,(wH1[1]+strandAt(wA*.52)[1])*.5],strandAt(wA*.52)]],
    ['the west amphitheatre avenue',[nwG,[sq.x-hwSq-52,sq.z+20],inSt(wA*.65,sq.z-24),inSt(wA,sq.z-68)]],
    ['the southwest spur avenue',[swG,[sq.x-hwSq-16,sq.z-hdSq-18],inSt(wA*.58,midZ0-8),inSt(wA,midZ1+10)]],
    ['the east harbour avenue',[neG,eH1,eH2,eH3]],
    ['the east harbour link',[eH1,[eA*.52,(eH1[1]+strandAt(eA*.52)[1])*.5],strandAt(eA*.52)]],
    ['the east amphitheatre avenue',[neG,[sq.x+hwSq+46,sq.z+20],inSt(eA*.65,sq.z-26),inSt(eA,sq.z-72)]],
    ['the southeast valley avenue',[seG,[sq.x+hwSq+16,sq.z-hdSq-18],inSt(eA*.58,midZ0-10),inSt(eA,midZ1+8)]]];
   if(S.ruins){
    /* Old-Thalaba's overgrown upper contour streets winding across the 331-house ruined town */
    avSpecs.push(['the lower ruins contour',[[wA+6,-136],[-110,-142],[0,-138],[110,-144],[eA-6,-136]]]);
    avSpecs.push(['the mid-low ruins contour',[[wA+6,-186],[-105,-194],[0,-188],[108,-196],[eA-6,-188]]]);
    avSpecs.push(['the mid ruins contour',[[wA+8,-238],[-100,-246],[0,-240],[105,-248],[eA-8,-240]]]);
    avSpecs.push(['the mid-high ruins contour',[[wA+8,-292],[-96,-300],[0,-294],[100,-302],[eA-8,-294]]]);
    avSpecs.push(['the upper ruins contour',[[wA+10,-348],[-92,-356],[0,-350],[96,-358],[eA-10,-350]]]);
    avSpecs.push(['the top ruins contour',[[wA+10,-404],[-88,-412],[0,-406],[92,-412],[eA-10,-404]]]);}
   if(G.stream){
    const sxM=xlStreamXd(G,135)-24,sxU=xlStreamXd(G,230)-24;
    avSpecs.push(['the stream bank lane',[strandAt(xlStreamXd(G,R0)-26),[sxM,-135],[sxU,-230]]]);}
   if(XL.households(key)>=600){
    /* Extra organic contour avenues for the two 4,000-person market hubs (alph-head, fish-market) */
    avSpecs.push(['the west midslope avenue',[[wA+12,midZ0+36],[wA*.55,midZ0+22],[sq.x-hwSq-22,midZ0+16]]]);
    avSpecs.push(['the east midslope avenue',[[sq.x+hwSq+22,midZ0+16],[eA*.55,midZ0+24],[eA-12,midZ0+38]]]);
    avSpecs.push(['the west upper avenue',[[wA+16,midZ1+26],[wA*.52,midZ1+18],[-28,midZ1+14]]]);
    avSpecs.push(['the east upper avenue',[[34,midZ1+14],[eA*.52,midZ1+18],[eA-16,midZ1+26]]]);}
   for(const[tg,ctrl]of avSpecs){
    let eased=ctrl.map(p=>p.slice());
    if({hive:1,dyer:1,boatyard:1,garden:1,quarry:1}[key]){
     /* Subdivide long spans & insert contour switchbacks across >40-deg local bluffs on steep cliff towns (hive, dyer) */
     eased=[ctrl[0].slice()];
     for(let i=1;i<ctrl.length;i++){const a=ctrl[i-1],b=ctrl[i],m=Math.max(1,Math.ceil(Math.hypot(b[0]-a[0],b[1]-a[1])/26));
      for(let k=1;k<=m;k++)eased.push([a[0]+(b[0]-a[0])*k/m,a[1]+(b[1]-a[1])*k/m]);}
     for(let pass=0;pass<2;pass++){const nxt=[eased[0]];
      for(let i=1;i<eased.length;i++){const a=nxt[nxt.length-1],b=eased[i],dist=Math.hypot(b[0]-a[0],b[1]-a[1]),dh=Math.abs(xlH(key,b[0],b[1])-xlH(key,a[0],a[1]));
       if(dist>4&&dh/dist>.82){
        const mx=(a[0]+b[0])*.5,mz=(a[1]+b[1])*.5,g=gradP(mx,mz),gl=Math.hypot(g[0],g[1]);
        if(gl>.05){const cx=-g[1]/gl,cz=g[0]/gl,sw=Math.min(54,Math.max(22,(dh/.72-dist)*.85)),sgn=((i+pass)%2===0?1:-1);
         const clp=p=>[Math.max(west+16,Math.min(eastLim(Math.max(0,-p[1]))-16,p[0])),Math.min(xlShoreZ(key,p[0])-R0-4,Math.max(-top+12,p[1]))];
         const q1=clp([mx+cx*sw*sgn,mz+cz*sw*sgn]);
         if(!onHard(q1[0],q1[1],5.2))nxt.push(q1);
         else{const q2=clp([mx-cx*sw*sgn,mz-cz*sw*sgn]);if(!onHard(q2[0],q2[1],5.2))nxt.push(q2);}}}
       nxt.push(b);}
      eased=nxt;}}
    const sm=xlSmoothPts(routeClear(eased,5.2),2);
    /* Final post-smooth vertex nudge so no smoothed bend ever touches a pre-placed civic/work OBB */
    for(let i=1;i<sm.length-1;i++)if(onHard(sm[i][0],sm[i][1],4.2)){
     for(const rad of[6,12,18,26])for(const [dx,dz] of [[0,-1],[0,1],[-1,0],[1,0]]){
      if(!onHard(sm[i][0]+dx*rad,sm[i][1]+dz*rad,4.2)){sm[i]=[sm[i][0]+dx*rad,sm[i][1]+dz*rad];break;}
      if(!onHard(sm[i][0],sm[i][1],4.2))break;}}
    avenues.push(addW('avenue',sm,tg,6.0));}
   /* Mulberry's West Road Bridge (xa_river_span, spanning the western millrace beside the caravan avenue) & Caravanserai (xa_caravanserai) */
   if(hasLm('xa_river_span')){
    const Dr=xlDims('xa_river_span',0);
    if(Dr){let bestR=null;
     for(const w of avenues){if(!/west (harbour|amphitheatre)/.test(w.tag))continue;const F=w.F;
      for(let s=22;s<F.len-18;s+=12){const a=F.at(s),tn=F.tan(s,4);
       for(const sd of[1,-1]){const n=[tn[1]*sd,-tn[0]*sd],off=w.w/2+3.2+Dr.d/2;
        const cL=[a[0]+n[0]*off,a[1]+n[1]*off],px=cL[0]+L.o[0],pz=cL[1]+L.o[1],ry=Math.atan2(-n[0],-n[1]),u0=[Math.cos(ry),-Math.sin(ry)];
        if(px>sq.x-40||px<west+18||pz>xlShoreZ(key,px)-26||pz<-top+30)continue;
        if(badWaterOrStream(px,pz,ry,Dr.w,Dr.d)||hitsWay5(cL,u0,Dr.w,Dr.d,2.5))continue;
        if(R.blockedRect(k.obb(cL,u0,Dr.w/2+1.2,Dr.d/2+1.2),.15))continue;
        const pad=k.obb(cL,u0,Dr.w/2+4,Dr.d/2+4);
        if(T.civic.some(l=>l.bo&&S_.pen(pad,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0))continue;
        const sp=xlBoxSpan(key,px,pz,ry,Dr.w,Dr.d);if(!bestR||sp<bestR.sp)bestR={px,pz,ry,sp};}}}
     if(bestR){const br=xlPlaceDirect(key,L,'xa_river_span',bestR.px,bestR.pz,bestR.ry,'the Qol Sitrim millrace span',0,'ground');if(br)T.civic.push(br);}}}
   if(hasLm('xa_caravanserai')){
    const Dh=xlDims('xa_caravanserai',0);
    if(Dh){let bestH=null;
     for(const w of avenues){if(Lay.side==='west'&&!/west (harbour|amphitheatre)|southwest/.test(w.tag))continue;if(/promenade|link/.test(w.tag))continue;const F=w.F;
      for(let s=24;s<F.len-18;s+=12){const a=F.at(s),tn=F.tan(s,4);
       for(const sd of[1,-1]){const n=[tn[1]*sd,-tn[0]*sd],off=w.w/2+3.4+Dh.d/2;
        const cL=[a[0]+n[0]*off,a[1]+n[1]*off],px=cL[0]+L.o[0],pz=cL[1]+L.o[1],ry=Math.atan2(-n[0],-n[1]),u0=[Math.cos(ry),-Math.sin(ry)];
        if((Lay.side==='west'&&px>sq.x-35)||px<west+20||px>eastLim(Math.max(0,-pz))-20||pz>xlShoreZ(key,px)-28||pz<-top+30)continue;
        if(badWaterOrStream(px,pz,ry,Dh.w,Dh.d)||hitsWay5(cL,u0,Dh.w,Dh.d,2.5))continue;
        if(R.blockedRect(k.obb(cL,u0,Dh.w/2+1.5,Dh.d/2+1.5),.15))continue;
        const pad=k.obb(cL,u0,Dh.w/2+4,Dh.d/2+4);
        if(T.civic.some(l=>l.bo&&S_.pen(pad,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0))continue;
        const sp=xlBoxSpan(key,px,pz,ry,Dh.w,Dh.d);if(!bestH||sp<bestH.sp)bestH={px,pz,ry,sp};}}}
     if(bestH){const hl=xlPlaceDirect(key,L,'xa_caravanserai',bestH.px,bestH.pz,bestH.ry,XL.WHY.xa_caravanserai,0,'ground');if(hl)T.civic.push(hl);}}}
   /* 4. Place Additional South-Shore Landmarks (xa_bath, xa_warehouse, xa_teahouse, xa_rill_garden) + Slope, Stream & Deferred Shore Works */
   const workQueue=[];
   for(const lm of S.landmarks){
    if(['xa_ghat','xa_quay','xa_temple','xa_governor','xa_shops','xa_bridge','xa_river_span','xa_caravanserai','xa_serai_ruin'].indexOf(lm.key)>=0)continue;
    if(!T.civic.some(c=>c.key===lm.key))workQueue.push({key:lm.key,v:0,at:lm.at||'slope',lm:true});}
   for(const dw of deferredShoreWorks)workQueue.push({key:dw.key,v:dw.v,at:'shore'});
   for(const w of S.works)if(w.at==='slope'||w.at==='stream')for(let i=0;i<w.n;i++)workQueue.push({key:w.key,v:vOf(w.key,i),at:w.at});
   for(const wi of workQueue){const Dw=xlDims(wi.key,wi.v);if(!Dw)continue;const cands=[];
    const wayPool=wi.at==='shore'?[strand].concat(avenues):avenues.concat([strand]);
    for(const w of wayPool){if(/promenade/.test(w.tag)&&!wi.lm)continue;
     if(wi.at==='shore'&&!wi.lm&&w!==strand&&!/harbour/.test(w.tag))continue;
     const F=w.F;
     for(let s=10;s<F.len-10;s+=7){const a=F.at(s),tn=F.tan(s,4);
      for(const sd of[1,-1]){const n=[tn[1]*sd,-tn[0]*sd],off=w.w/2+2.6+Dw.d/2;
       const cL=[a[0]+n[0]*off,a[1]+n[1]*off],px=cL[0]+L.o[0],pz=cL[1]+L.o[1],ry=Math.atan2(-n[0],-n[1]),u0=[Math.cos(ry),-Math.sin(ry)];
       if(px<west+10||px>eastLim(Math.max(0,-pz))-10||pz>xlShoreZ(key,px)-18||pz<-top+20)continue;
       if(badWaterOrStream(px,pz,ry,Dw.w,Dw.d))continue;
       const sp=xlBoxSpan(key,px,pz,ry,Dw.w,Dw.d);if(sp>(wi.lm?22:18.5))continue;
       if(hitsWay5(cL,u0,Dw.w,Dw.d,2.1))continue;
       if(R.blockedRect(k.obb(cL,u0,Dw.w/2+.8,Dw.d/2+.8),.15))continue;
       const pad=k.obb(cL,u0,Dw.w/2+2.6,Dw.d/2+2.6);
       if(T.civic.some(l=>l.bo&&S_.pen(pad,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0))continue;
       const sideBias=wi.at==='stream'&&Lay.side==='west'?(px<0?0:140):(wi.at==='stream'&&G.stream?Math.abs(px-xlStreamXd(G,Math.max(0,-pz)))*.6:0);
       const shoreBias=wi.at==='shore'?Math.abs(xlShoreZ(key,px)-pz-R0-14)*1.5:0;
       cands.push({px,pz,ry,sc:sp*38+sideBias+shoreBias+Math.hypot(px-sq.x,pz-sq.z)*.18});}}}
    cands.sort((a,b)=>a.sc-b.sc);
    if(cands.length){const c=cands[0],wl=xlPlaceDirect(key,L,wi.key,c.px,c.pz,c.ry,XL.WHY[wi.key]||'a work',wi.v,'ground');if(wl)T.civic.push(wl);}}
   /* 5. Sprout Secondary Branching Streets (w=4.5) & Hillside Alleys (w=3.0) with no redundant mini-loops */
   const stB=KRAND.stream(KRAND.child(T.seed,'north-branch-ways')),allWays=k.plan().ways;
   const nearOtherWay=(x,z,rad,skipIds)=>{const q=L.P(x,z);
    for(const w of allWays){if(skipIds.indexOf(w.id)>=0)continue;
     for(let i=1;i<w.pts.length;i++)if(segDist2(q[0],q[1],w.pts[i-1][0],w.pts[i-1][1],w.pts[i][0],w.pts[i][1])<rad)return w;}
    return null;};
   const needDense=(XL.households(key)+(S.ruins?S.ruins.houses:0))>=320;
   const growBranch=(pStart,dir0,parentW,gen)=>{
    const step=7.5,maxSteps=gen===1?(needDense?22:18):11,minSteps=gen===1?5:3,gapR=gen===1?(needDense?18.5:21):14,cls=gen===1?'side':'alley',wUse=gen===1?4.5:3.0;
    const drift=(stB.next()*2-1)*(gen===1?.08:.14),pts=[pStart.slice()];
    let p=pStart.slice(),prev=dir0.slice(),joined=false;
    for(let s=1;s<=maxSteps;s++){
     const g=gradP(p[0],p[1]),gl=Math.hypot(g[0],g[1]);
     let dir=prev;
     if(s>=2&&gl>.04){
      let c1=[-g[1]/gl,g[0]/gl];if(c1[0]*prev[0]+c1[1]*prev[1]<0)c1=[-c1[0],-c1[1]];
      const up=[-g[0]/gl*drift,-g[1]/gl*drift],wb=(stB.next()-.5)*.20;
      const rx=c1[0]+up[0]-c1[1]*wb,rz=c1[1]+up[1]+c1[0]*wb,rl=Math.max(1e-9,Math.hypot(rx,rz));
      dir=[prev[0]*.34+(rx/rl)*.66,prev[1]*.34+(rz/rl)*.66];const dl=Math.max(1e-9,Math.hypot(dir[0],dir[1]));dir=[dir[0]/dl,dir[1]/dl];}
     const nx=p[0]+dir[0]*step,nz=p[1]+dir[1]*step,dIn=xlShoreZ(key,nx)-nz;
     if(nx<west+12||nx>eastLim(Math.max(0,dIn))-12||nz>xlShoreZ(key,nx)-22||dIn>(G.benches.length?G.benches[0].d0-12:top-16))break;
     if(xlH(key,nx,nz)<.8||Math.abs(xlH(key,nx,nz)-xlH(key,p[0],p[1]))/step>.46)break;
     const ng=gradP(nx,nz);if(Math.hypot(ng[0],ng[1])>.88)break;
     const qL=L.P(nx,nz),occ=R.at(qL[0],qL[1]);
     if(occ===OCC.OUT||occ===OCC.HARD||occ===OCC.GREEN||onHard(nx,nz,wUse/2+2.6))break;
     const hitW=nearOtherWay(nx,nz,s<=2?wUse+2.2:gapR,s<=4?[parentW.id]:[]);
     if(hitW){
      if(gen===1&&s>=minSteps&&hitW.id!==parentW.id&&hitW.cls==='avenue'){const np=hitW.F.nearest(qL),jp=hitW.F.at(np.s);
       const jPage=[jp[0]+L.o[0],jp[1]+L.o[1]];
       if(Math.hypot(jPage[0]-pStart[0],jPage[1]-pStart[1])>=90&&Math.hypot(jPage[0]-p[0],jPage[1]-p[1])<=gapR+6&&!onHard(jPage[0],jPage[1],wUse/2+2.4)){pts.push(jPage);joined=true;}}
      break;}
     pts.push([nx,nz]);prev=dir;p=[nx,nz];}
    if(pts.length<minSteps+1)return null;
    const sm=xlSmoothPts(pts,1);sm[0]=pStart.slice();if(joined)sm[sm.length-1]=pts[pts.length-1].slice();
    /* verify smoothed curve never touches any placed civic/work OBB + 2.5m */
    if(sm.some(pt=>onHard(pt[0],pt[1],wUse/2+2.45)))return null;
    const w=addW(cls,sm,'branch '+(gen===1?'street ':'alley ')+allWays.length,wUse);w.joined=joined;return w;};
   const gen1=[],spStep=needDense?21:27;
   for(const av of avenues){if(/promenade|link/.test(av.tag))continue;
    const ptsP=av.pts.map(q=>[q[0]+L.o[0],q[1]+L.o[1]]);let acc=0,nextAt=16+stB.next()*10;
    for(let i=1;i<ptsP.length-1;i++){acc+=Math.hypot(ptsP[i][0]-ptsP[i-1][0],ptsP[i][1]-ptsP[i-1][1]);if(acc<nextAt)continue;
     acc=0;nextAt=spStep+stB.next()*11;
     const tx=ptsP[i+1][0]-ptsP[i-1][0],tz=ptsP[i+1][1]-ptsP[i-1][1],tl=Math.max(1e-9,Math.hypot(tx,tz));
     for(const sd of(stB.next()<.5?[1,-1]:[-1,1])){
      const ang=(stB.next()-.5)*.32,nx=(tz/tl)*sd,nz=(-tx/tl)*sd;
      const dx=nx*Math.cos(ang)-nz*Math.sin(ang),dz=nx*Math.sin(ang)+nz*Math.cos(ang);
      const br=growBranch(ptsP[i],[dx,dz],av,1);if(br)gen1.push(br);}}}
   for(const stW of gen1.concat(avenues)){if(/promenade/.test(stW.tag))continue;
    const ptsP=stW.pts.map(q=>[q[0]+L.o[0],q[1]+L.o[1]]);let acc=0,nextAt=15+stB.next()*10;
    for(let i=1;i<ptsP.length-1;i++){acc+=Math.hypot(ptsP[i][0]-ptsP[i-1][0],ptsP[i][1]-ptsP[i-1][1]);if(acc<nextAt)continue;
     acc=0;nextAt=(needDense?19:24)+stB.next()*12;
     const tx=ptsP[i+1][0]-ptsP[i-1][0],tz=ptsP[i+1][1]-ptsP[i-1][1],tl=Math.max(1e-9,Math.hypot(tx,tz));
     for(const sd of[1,-1]){if(stB.next()<(needDense?.15:.25))continue;
      const nx=(tz/tl)*sd,nz=(-tx/tl)*sd,br=growBranch(ptsP[i],[nx,nz],stW,2);if(br)break;}}}}},
 {name:'organic frontage and pocket courts',run(C){const k=K(),S_=k.SL,R=S_.R,OCC=k.OCC;
   const pools=xlPools(S),atl=([kk])=>/^xa_atl_/.test(kk),fPools={},fxCompact={},aPools={};
   for(const q of S.quarters){if(q.role==='ruin'){aPools[q.id]=XL.RUIN_POOL;fPools[q.id]=XL.RUIN_POOL;fxCompact[q.id]=XL.RUIN_POOL;continue;}
    const pq=pools[q.id]||[];
    aPools[q.id]=pq.filter(atl);
    const fx=pq.filter(e=>!atl(e)&&xlDims(e[0],0)&&xlDims(e[0],0).w<=20&&xlDims(e[0],0).d<=16);
    fPools[q.id]=fx.length?fx:pq;
    const fc=fx.filter(([kk])=>{const D=xlDims(kk,0);return D&&D.w<=16&&D.d<=15;});
    fxCompact[q.id]=fc.length?fc:fPools[q.id];}
   const benchQ=S.quarters.find(q=>q.at==='bench'),mktQ=S.quarters.find(q=>q.role==='market'),civQ=S.quarters.find(q=>q.role==='civic');
   const harbQ=S.quarters.find(q=>q.role==='harbour'),shIndQ=S.quarters.find(q=>q.at==='shore'&&q.role==='industry');
   const shResQ=S.quarters.find(q=>q.at==='shore'&&q.role==='residential');
   const strIndQ=S.quarters.find(q=>q.at==='stream'&&q.role==='industry'),strMktQ=S.quarters.find(q=>q.at==='stream'&&q.role==='market'),strResQ=S.quarters.find(q=>q.at==='stream'&&q.role==='residential');
   const restQ=xlRest(S),liveSlopeQ=S.quarters.find(q=>q.at==='slope'&&q.role!=='ruin')||shResQ||harbQ;
   const isRuinTown=!!S.ruins,ruinId=S.ruins?S.ruins.quarter:null;
   const b0d=G.benches.length?G.benches[0].d0:300;
   const qAt=(px,pz)=>{
    const dIn=xlShoreZ(key,px)-pz,dSq=Math.hypot(px-sq.x,pz-sq.z);
    if(benchQ&&dIn>=b0d-8)return benchQ.id;
    if(isRuinTown){
     if(dIn>116)return ruinId;
     if(civQ&&dSq<54)return civQ.id;
     if(harbQ&&dIn<68&&Math.abs(px-hx)<75)return harbQ.id;
     return(shResQ||harbQ).id;}
    if(G.stream&&strResQ&&Math.abs(px-xlStreamXd(G,Math.max(0,dIn)))<78)return strResQ.id;
    if(Lay.side==='west'&&px<-58){
     if(strMktQ&&dIn<175)return strMktQ.id;
     if(strIndQ)return strIndQ.id;}
    if(mktQ&&dSq<66)return mktQ.id;
    if(civQ&&dSq<66)return civQ.id;
    if(dIn<96){
     if(shIndQ&&px<hx-16)return shIndQ.id;
     if(shResQ&&px>hx+34)return shResQ.id;
     if(harbQ)return harbQ.id;}
    return(restQ||liveSlopeQ).id;};
   /* Keep XL.FIXED (~25-27%) balanced on gentle and steep valleys alike while reserving big courtyard houses for gentler avenues */
   const stF=KRAND.stream(KRAND.child(T.seed,'north-branch-front')),placed=[];let nLive=0,nFix=0;
   const recordPlaced=e=>{placed.push(e);if(e.q!==ruinId){nLive++;if(!/^xa_(mod|atl)_/.test(e.l.key))nFix++;}};
   const pickPool=(qid,gLoc,cls)=>{
    if(qid===ruinId)return XL.RUIN_POOL;
    const deficit=XL.FIXED+(isRuinTown?.12:.06)-nFix/Math.max(1,nLive);
    if(gLoc>(deficit>.05?.96:.62))return aPools[qid];
    const pFix=deficit>.04?(cls==='alley'?.72:.92):deficit>-.02?(cls==='avenue'?.68:cls==='main'?.60:.45):.12;
    if(stF.next()<pFix)return gLoc<=.30?fPools[qid]:fxCompact[qid];
    return aPools[qid];};
   const waysOrd=k.plan().ways.slice().sort((a,b)=>{
    const rk=w=>/promenade/.test(w.tag)?0:w.cls==='avenue'?1:w.cls==='main'?2:/^the lane on bench/.test(w.tag)?3:w.cls==='side'?4:5;
    return rk(a)-rk(b)||a.id-b.id;});
   const aprons=[],mkObb=(c,u,hw,hd)=>({c,u,v:[-u[1],u[0]],hw,hd}),hitApron=bo=>aprons.some(a=>S_.pen(a,bo)>0);
   const hitAnyLot=bo=>k.plan().lots.some(l=>!l.died&&l.bo&&S_.pen(bo,mkObb(l.bo.c,l.bo.u,l.bo.hw,l.bo.hd))>0);
   const inForecourt=(px,pz)=>(Math.abs(px-sq.x)<hwSq+2&&pz<sq.z-hdSq+10&&pz>sq.z-hdSq-48)||(hasLm('xa_governor')&&px<sq.x-hwSq+2&&px>sq.x-hwSq-46&&Math.abs(pz-sq.z)<18)||((hasLm('xa_shops')||(XL.temple(key)&&!hasLm('xa_shops')))&&px>sq.x+hwSq-2&&px<sq.x+hwSq+44&&Math.abs(pz-sq.z)<18);
   const placeHouse=(kk,D,c,f,blk,marg,why,wayId)=>{
    const px0=c[0]+L.o[0],pz0=c[1]+L.o[1];if(inForecourt(px0,pz0))return null;
    const isRuin=/^xa_ruin_/.test(kk),isAtl=/^xa_atl_/.test(kk),ry=Math.atan2(f[0],f[1]);
    if(badWaterOrStream(px0,pz0,ry,D.w,D.d))return null;
    const u0=[-f[1],f[0]],boTest=mkObb(c,u0,D.w/2+.15,D.d/2+.15);
    if(hitApron(boTest))return null;
    /* Strict 5x5 OBB road-clearance guard: 1.45m for non-Atitlan (clearing XsLakePlinths 1.45m front deck), 0.70m for Atitlan/ruins */
    if(hitsWay5(c,u0,D.w,D.d,(isAtl||isRuin)?.70:1.45))return null;
    let apron=null;
    if(!isAtl&&!isRuin){
     const hf=xlH(key,px0+f[0]*D.d/2,pz0+f[1]*D.d/2),hb=xlH(key,px0-f[0]*D.d/2,pz0-f[1]*D.d/2);
     const df=hf<=hb?f:[-f[0],-f[1]],ud=[-df[1],df[0]];
     /* Front terrace deck is 1.45m deep from front wall D.d/2 -> center at D.d/2 + 0.725, half-depth 0.725 */
     const apC=[c[0]+df[0]*(D.d/2+.725),c[1]+df[1]*(D.d/2+.725)];
     apron=mkObb(apC,ud,D.w/2+.25,.725);
     if(hitAnyLot(apron)||hitApron(apron)||hitsWay5(apC,ud,D.w+.3,1.45,.05))return null;}
    const rec=KCITY.courts.place(kk,c,f,blk,{margin:marg,step:12},why,{way:wayId});
    if(rec){
     if(isRuin){rec.y=L.h(rec.x,rec.z);delete rec.drop;}
     else if(apron){aprons.push(apron);R.stampPoly(k.obbCorners(apron),OCC.HARD,rec.id);}}
    return rec;};
   for(const w of waysOrd){if(/^the square (temple|market) walk$/.test(w.tag))continue;
    const F=w.F,isProm=/promenade/.test(w.tag),isStrand=w.tag==='the harbour strand',isBench=/^the lane on bench/.test(w.tag);
    for(const sd of[1,-1]){
     KCITY.prim.frontageRun({t0:3.5,t1:F.len-3.5,
      attempt(t){
       const a=F.at(t+3),tan=F.tan(Math.min(F.len-1,t+3),3),n=[tan[1]*sd,-tan[0]*sd];
       const pr=[a[0]+n[0]*(w.w/2+6)+L.o[0],a[1]+n[1]*(w.w/2+6)+L.o[1]],dPr=xlShoreZ(key,pr[0])-pr[1];
       if(dPr<(isStrand?R0+2:20))return{adv:4};
       if(isBench){const bi=w.tag.endsWith('1')?0:1,B=G.benches[bi];if(!B||dPr<B.d0+8||dPr>B.d0+40)return{stop:true};}
       const qid=isBench&&benchQ?benchQ.id:qAt(pr[0],pr[1]),g=gradP(pr[0],pr[1]),gl=Math.hypot(g[0],g[1]);
       const pool=pickPool(qid,gl,w.cls);if(!pool||!pool.length)return{stop:true};
       const kk=KCITY.courts.pick(stF,pool),D=xlDims(kk,0);if(!D)return{adv:3};
       if(t+D.w>F.len-2.5)return{stop:true};
       const isAtl=/^xa_atl_/.test(kk),isRuin=/^xa_ruin_/.test(kk);
       const setB=(isAtl||isRuin)?(isProm?1.1:.85):(isProm?2.15:2.05),marg=(isAtl||isRuin)?.05:.32;
       const m=t+D.w/2,am=F.at(m),tm=F.tan(m,3),nm=[tm[1]*sd,-tm[0]*sd];
       const c=[am[0]+nm[0]*(w.w/2+setB+D.d/2),am[1]+nm[1]*(w.w/2+setB+D.d/2)],f=[-nm[0],-nm[1]];
       const blk={id:'br-'+qid,kind:qid,wealth:.5};
       const rec=placeHouse(kk,D,c,f,blk,marg,'branch frontage',w.id);
       if(!rec){
        if(!isAtl&&!isRuin&&aPools[qid]&&aPools[qid].length){
         const k2=KCITY.courts.pick(stF,aPools[qid]),D2=xlDims(k2,0);
         if(D2&&t+D2.w<=F.len-2.5){const m2=t+D2.w/2,a2=F.at(m2),t2=F.tan(m2,3),n2=[t2[1]*sd,-t2[0]*sd];
          const c2=[a2[0]+n2[0]*(w.w/2+.85+D2.d/2),a2[1]+n2[1]*(w.w/2+.85+D2.d/2)];
          const r2=placeHouse(k2,D2,c2,[-n2[0],-n2[1]],blk,.05,'branch frontage',w.id);
          if(r2){recordPlaced({l:r2,q:qid,px:c2[0]+L.o[0],pz:c2[1]+L.o[1]});return{adv:D2.w+.15+stF.next()*.45,rec:r2};}}}
        return{adv:2.5};}
       recordPlaced({l:rec,q:qid,px:c[0]+L.o[0],pz:c[1]+L.o[1]});
       const gap=isRuin?(.10+stF.next()*.45):isAtl?(.05+stF.next()*.55):(.8+stF.next()*1.8);
       return{adv:D.w+gap,rec};}});}}
   /* Pocket court infill within 24 m (64 m in Old-Thalaba's ruined upper town & 38 m in bench strips) of a street/alley */
   const stepIn=isRuinTown?3.6:(XL.households(key)>=600?5.2:XL.households(key)>=320?6.5:7.5);
   for(let px=west+8;px<=halfE-8;px+=stepIn)for(let pz=-top+14;pz<=-R0-4;pz+=stepIn){
    const jx=px+(stF.next()*2-1)*1.4,jz=pz+(stF.next()*2-1)*1.4;let dIn=xlShoreZ(key,jx)-jz;
    if(dIn<R0+3||jx>eastLim(Math.max(0,dIn))-8)continue;
    let inBenchBand=false;
    for(const B of G.benches){if(dIn>=B.d0-4&&dIn<=B.d1+4){if(dIn>=B.d0+9&&dIn<=B.d0+40&&jx>=B.x0+10&&jx<=B.x1-10)inBenchBand=true;else dIn=-1;}}
    if(dIn<0)continue;
    const g=gradP(jx,jz),gl=Math.hypot(g[0],g[1]);if(gl>.88)continue;
    const qL=L.P(jx,jz);if(R.at(qL[0],qL[1])!==OCC.FREE)continue;
    const qid=inBenchBand&&benchQ?benchQ.id:qAt(jx,jz);
    let bestW=null,bestD=qid===ruinId?64:(inBenchBand?38:25),bestPt=null;
    for(const w of waysOrd){const np=w.F.nearest(qL),wp=w.F.at(np.s),d=Math.hypot(wp[0]-qL[0],wp[1]-qL[1]);if(d<bestD){bestD=d;bestW=w;bestPt=wp;}}
    if(!bestW||bestD<4.6)continue;
    const pool=pickPool(qid,gl,'side');if(!pool||!pool.length)continue;
    const kk=KCITY.courts.pick(stF,pool),D=xlDims(kk,0);if(!D)continue;
    const fx=bestPt[0]-qL[0],fz=bestPt[1]-qL[1],fl=Math.max(1e-9,Math.hypot(fx,fz)),f=[fx/fl,fz/fl];
    const isAtl=/^xa_atl_/.test(kk),isRuin=/^xa_ruin_/.test(kk);
    const rec=placeHouse(kk,D,qL,f,{id:'br-'+qid,kind:qid,wealth:.5},(isAtl||isRuin)?.05:.32,'pocket court',bestW.id);
    if(rec)recordPlaced({l:rec,q:qid,px:jx,pz:jz});}
   /* Quarter balancing & census trimming (never mixing live houses with Old-Thalaba's ruined quarter!) */
   const anchorQ={};
   for(const q of S.quarters){
    anchorQ[q.id]=q.at==='bench'&&G.benches.length?[0,-G.benches[0].d0-20]:
     q.at==='stream'?(G.stream?[xlStreamXd(G,120)-30,-120]:[-145,-140]):
     q.role==='harbour'?[hx,-R0-10]:q.at==='shore'?[q.role==='industry'?hx-80:hx+60,-R0-24]:
     q.role==='ruin'?[0,-250]:[sq.x,sq.z];}
   const byQ={};for(const q of S.quarters)byQ[q.id]=[];
   for(const e of placed)if(byQ[e.q])byQ[e.q].push(e);
   /* Reassign surplus between live quarters so every quarter hits >= 95-100% of its target share */
   const liveQs=S.quarters.filter(q=>q.role!=='ruin');
   for(const q of liveQs){const want=tq[q.id]==null?0:tq[q.id];let need=want-byQ[q.id].length;if(need<=0)continue;
    for(const donor of liveQs.slice().sort((a,b)=>(byQ[b.id].length-(tq[b.id]==null?0:tq[b.id]))-(byQ[a.id].length-(tq[a.id]==null?0:tq[a.id])))){
     if(donor.id===q.id||need<=0)break;
     const dWant=tq[donor.id]==null?0:tq[donor.id],surp=byQ[donor.id].length-dWant;if(surp<=0)continue;
     const a=anchorQ[q.id]||[sq.x,sq.z];
     byQ[donor.id].sort((u,v)=>Math.hypot(u.px-a[0],u.pz-a[1])-Math.hypot(v.px-a[0],v.pz-a[1]));
     const take=byQ[donor.id].splice(0,Math.min(need,surp));
     for(const e of take){e.q=q.id;e.l.court='br-'+q.id;byQ[q.id].push(e);}
     need=want-byQ[q.id].length;}}
   for(const q in byQ){const a=anchorQ[q]||[sq.x,sq.z],want=tq[q]==null?byQ[q].length:tq[q];
    byQ[q].sort((u,v)=>{
     const fu=(isRuinTown&&q!==ruinId&&!/^xa_(mod|atl)_/.test(u.l.key))?-38:0,fv=(isRuinTown&&q!==ruinId&&!/^xa_(mod|atl)_/.test(v.l.key))?-38:0;
     const du=Math.hypot(u.px-a[0],u.pz-a[1])+(Math.hypot(...gradP(u.px,u.pz))*80)+fu,dv=Math.hypot(v.px-a[0],v.pz-a[1])+(Math.hypot(...gradP(v.px,v.pz))*80)+fv;
     return du-dv||u.l.id-v.l.id;});
    byQ[q].slice(want).forEach(e=>{e.l.died=13;e.l.why='let go: quarter full';});}}}];}
/* ORGANIC BRANCHING VILLAGE AROUND A CENTRAL MARKET & TEMPLE SQUARE (layout.branch; Weaver, 2026-12-10):
   No coastal grid: a central market and temple plaza in the flat canyon bowl framed by the Temple, Governor's house, Market Hall
   and wayside shrines; curved avenues radiating down to the harbour landing, up the gentle loom-house valley floor to the terrace
   benches, and out across both amphitheatre flanks; secondary contour/spur streets and hillside alleys branching off them; and
   houses lining the avenues, streets and alleys with larger courtyard dwellings on level valley ground and narrow terraced
   Atitlan houses climbing the branching hillside lanes. */
function xlBranchSteps(key,T){if(key!=='weaver')return xlNorthBranchSteps(key,T);const S=XL.SPECS[key],G=xlGeo(key),Lay=S.layout,BR=Lay.branch,L=T.L,K=()=>KCITY.lib;
 const sq=BR.sq,hx=BR.hx==null?0:BR.hx,west=-Lay.half,halfE=Lay.halfE==null?Lay.half:Lay.halfE,top=G.benches.length?G.benches[G.benches.length-1].d1:320;
 const sqPoly=[[sq.x-30,sq.z+26],[sq.x+30,sq.z+26],[sq.x+34,sq.z+22],[sq.x+34,sq.z-22],[sq.x+30,sq.z-26],[sq.x-30,sq.z-26],[sq.x-34,sq.z-22],[sq.x-34,sq.z+22]];
 const tq=xlQuarterTargets(key);T.quarterTarget=tq;
 T.blocks=S.quarters.map((q,qi)=>({id:'br-'+q.id,i:qi,j:0,quarter:q.id,kind:q.id,poly:[L.P(-360,10),L.P(280,10),L.P(280,-560),L.P(-360,-560)]}));
 const gradP=(x,z)=>[(xlH(key,x+3,z)-xlH(key,x-3,z))/6,(xlH(key,x,z+3)-xlH(key,x,z-3))/6];
 return[
 {name:'the ground',run(C){const k=K(),R=k.SL.R=new k.Raster(C.tune.rasterHalf,C.tune.cell);R.occ.fill(k.OCC.OUT);
   const Z=[];for(let x=west-60;x<=halfE+60;x+=30)Z.push(L.P(x,xlShoreZ(key,x)-3));
   for(let x=halfE+60;x>=west-60;x-=30)Z.push(L.P(x,xlHugT(key)?xlRowZ(key,x,top+16):xlShoreZ(key,x)-top-16));
   k.SL.R.land=KCITY.site.zoneRaster(R,Z,{dry:1,h:L.h});k.SL.minSpacing=14;k.plan().zone=Z;
   const mq=sqPoly.map(p=>L.P(p[0],p[1]));R.stampPoly(mq,k.OCC.GREEN,-1);
   k.plan().greens.push({id:0,kind:'plaza',poly:mq,district:'the central market and temple square',born:2});
   for(const F of T.fields)R.stampPoly(F.poly.map(p=>L.P(p[0],p[1])),k.OCC.GREEN,-1);}},
 {name:'the civic pieces',run(C){const civ=[],push=l=>{if(l)civ.push(l);};
   /* 1. Harbour landing at the canyon mouth & waterfront works */
   push(xlPlaceDirect(key,L,'xa_ghat',hx,xlShoreZ(key,hx)-1.7,0,XL.WHY.xa_ghat,0,'water'));
   push(xlPlaceDirect(key,L,'xa_quay',hx-38,xlShoreZ(key,hx-38)-3.0,0,XL.WHY.xa_quay,0,'water'));
   const cur=[hx+22,hx-63];
   for(const w of S.works){if(w.at!=='shore')continue;const D=xlDims(w.key,0);if(!D)continue;
    for(let i=0;i<w.n;i++){let best=null;
     for(const sd of[0,1]){const dir=sd===0?1:-1,x0=sd===0?cur[0]+D.w/2:cur[1]-D.w/2;
      const f=xlBeachFit(key,D,x0,dir);if(!f)continue;const sp=xlBoxSpan(key,f.x,f.z,f.ry,D.w,D.d);if(!best||sp<best.sp)best={sd,f,sp};}
     if(best){push(xlPlaceDirect(key,L,w.key,best.f.x,best.f.z,best.f.ry,XL.WHY[w.key]||'a work',i%3,'ground'));
      if(best.sd===0)cur[0]=best.f.x+D.w/2+8;else cur[1]=best.f.x-D.w/2-8;}}}
   /* 2. The Central Market & Temple Square landmarks: Temple at the uphill south head, Governor on the west, Market Hall on the east */
   push(xlPlaceDirect(key,L,'xa_temple',sq.x,sq.z-55,0,XL.WHY.xa_temple,0,'ground'));
   push(xlPlaceDirect(key,L,'xa_governor',sq.x-58,sq.z,Math.PI/2,XL.WHY.xa_governor,0,'ground'));
   push(xlPlaceDirect(key,L,'xa_shops',sq.x+53,sq.z,-Math.PI/2,XL.WHY.xa_shops,0,'ground'));
   const sh=S.works.find(w=>w.key==='xa_wayside_shrine');
   if(sh){
    if(sh.n>=1)push(xlPlaceDirect(key,L,'xa_wayside_shrine',sq.x-22,sq.z-39,0,'the west shrine at the temple square',0,'ground'));
    if(sh.n>=2)push(xlPlaceDirect(key,L,'xa_wayside_shrine',sq.x+22,sq.z-39,0,'the east shrine at the temple square',1,'ground'));
    if(sh.n>=3&&G.benches.length){const bp=xlAt(key,-60,G.benches[0].d0+17);push(xlPlaceDirect(key,L,'xa_wayside_shrine',bp[0],bp[1],Math.PI/2,'the wayside shrine at the upper valley head',2,'ground'));}}
   T.civic=civ;}},
 {name:'branching avenues, streets and alleys',run(C){const k=K(),S_=k.SL,R=S_.R,OCC=k.OCC;
   const addW=(cls,ptsP,tag,wOpt)=>{const pts=ptsP.map(p=>L.P(p[0],p[1]));if(wOpt!=null)C.tune.width[cls]=wOpt;return S_.addWay(cls,pts,3,{tag});};
   const onHard=(x,z,m)=>{const q=L.P(x,z);return T.civic.some(l=>{if(!l.bo||l.water)return false;const dx=q[0]-l.bo.c[0],dz=q[1]-l.bo.c[1],u=dx*l.bo.u[0]+dz*l.bo.u[1],v=-dx*l.bo.u[1]+dz*l.bo.u[0];return Math.abs(u)<l.bo.hw+m&&Math.abs(v)<l.bo.hd+m;});};
   /* 1. The Central Square Promenade (two bowed half-rings meeting at North Harbour Gate & South Temple Forecourt) */
   const nG=[sq.x,sq.z+32],sG=[sq.x,sq.z-32],nwG=[sq.x-33,sq.z+28],swG=[sq.x-33,sq.z-28],neG=[sq.x+33,sq.z+28],seG=[sq.x+33,sq.z-28];
   const wProm=addW('avenue',xlSmoothPts([nG,nwG,[sq.x-40,sq.z],swG,sG],1),'the temple square west promenade',7);
   const eProm=addW('avenue',xlSmoothPts([nG,neG,[sq.x+40,sq.z],seG,sG],1),'the temple square east promenade',7);
   addW('lane',[nG,[sq.x,sq.z],sG],'the square temple walk',5);
   addW('lane',[[sq.x-40,sq.z],[sq.x,sq.z],[sq.x+40,sq.z]],'the square market walk',4.5);
   /* 2. Harbour Strand along the waterfront & Bench agricultural lanes */
   const strandPts=[];for(let x=-180;x<=160;x+=17){let z=xlShoreZ(key,x)-36;while(onHard(x,z,4.5)&&z>-68)z-=3;strandPts.push([x,z]);}
   const strand=addW('main',xlSmoothPts(strandPts,1),'the harbour strand',6);
   const strandAt=x=>{let best=strandPts[0],bd=1e9;for(const p of strandPts){const d=Math.abs(p[0]-x);if(d<bd){bd=d;best=p;}}return[best[0],best[1]];};
   const b0Pt=x=>xlAt(key,x,G.benches[0].d0+7),b1Pt=x=>xlAt(key,x,G.benches[1].d0+7);
   for(const B of G.benches){const P=[];for(let x=B.x0+6;x<=B.x1-6;x+=16)P.push(xlAt(key,x,B.d0+7));addW('lane',P,'the lane on bench '+(B.i+1),4.5);}
   /* 3. Radiating Primary Avenues off the Central Square */
   const avenues=[wProm,eProm];
   const avSpecs=[
    ['the harbour avenue',[nG,[sq.x-3,sq.z+66],[hx-2,sq.z+104],strandAt(hx)]],
    ['the loom valley avenue',[swG,[-32,sq.z-78],[-35,-308],[-44,-368],[-48,-426],b0Pt(-48),b1Pt(-48)]],
    ['the east loom loop',[seG,[22,sq.z-78],[12,-304],[-6,-356],[-44,-368]]],
    ['the west harbour avenue',[nwG,[-76,-116],[-124,-96],[-172,-88],[-198,-94]]],
    ['the west harbour link',[[-124,-96],[-134,-64],strandAt(-136)]],
    ['the west amphitheatre avenue',[nwG,[-68,-132],[-114,-154],[-158,-180],[-198,-206]]],
    ['the southwest spur avenue',[swG,[-72,-214],[-118,-248],[-158,-282],[-188,-312]]],
    ['the east harbour avenue',[neG,[70,-116],[116,-100],[158,-106],[194,-118]]],
    ['the east harbour link',[[116,-100],[122,-66],strandAt(122)]],
    ['the east amphitheatre avenue',[neG,[62,-142],[108,-168],[152,-198],[194,-232]]],
    ['the southeast valley avenue',[seG,[66,-218],[112,-256],[150,-292],[184,-326]]]];
   for(const[tg,ctrl]of avSpecs)avenues.push(addW('avenue',xlSmoothPts(ctrl,2),tg,6.5));
   /* 4. Place the 10 Loom Houses along the gentle Valley & Lower Avenues before secondary streets sprout */
   const loomSpec=S.works.find(w=>w.key==='xa_loom_house'),loomD=loomSpec?xlDims('xa_loom_house',0):null;
   if(loomSpec&&loomD){const cands=[];
    for(const w of avenues.concat([strand])){if(/promenade/.test(w.tag))continue;const F=w.F;
     for(let s=16;s<F.len-16;s+=11){const a=F.at(s),tan=F.tan(s,4);
      for(const sd of[1,-1]){const n=[tan[1]*sd,-tan[0]*sd],cL=[a[0]+n[0]*(w.w/2+1.6+loomD.d/2),a[1]+n[1]*(w.w/2+1.6+loomD.d/2)];
       const px=cL[0]+L.o[0],pz=cL[1]+L.o[1],ry=Math.atan2(-n[0],-n[1]);
       if(pz>xlShoreZ(key,px)-24||pz<-465)continue;
       const g=gradP(px,pz),gl=Math.hypot(g[0],g[1]);if(gl>.46)continue;
       const sp=xlBoxSpan(key,px,pz,ry,loomD.w,loomD.d);if(sp>10.5)continue;
       const dSq=Math.hypot(px-sq.x,pz-sq.z);
       cands.push({px,pz,ry,sc:sp*42+Math.abs(dSq-125)*.32+(pz<-210?-18:0)});}}}
    cands.sort((a,b)=>a.sc-b.sc);
    let placedL=0;
    for(const c of cands){if(placedL>=loomSpec.n)break;
     const q=L.P(c.px,c.pz),u=[Math.cos(c.ry),-Math.sin(c.ry)],bo=k.obb(q,u,loomD.w/2,loomD.d/2),pad=k.obb(q,u,loomD.w/2+4.5,loomD.d/2+4.5);
     if(R.blockedRect(k.obb(q,u,loomD.w/2+1,loomD.d/2+1),.2))continue;
     if(S_.streetHit(k.obb(q,u,loomD.w/2+.8,loomD.d/2+.8)))continue;
     if(T.civic.some(l=>l.bo&&S_.pen(pad,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0))continue;
     const lot=xlPlaceDirect(key,L,'xa_loom_house',c.px,c.pz,c.ry,XL.WHY.xa_loom_house,placedL%3,'ground');
     if(lot){T.civic.push(lot);placedL++;}}}
   /* 5. Sprout Secondary Branching Streets (w=4.5) & Tertiary Hillside Alleys (w=3.0) off the Avenues */
   const stB=KRAND.stream(KRAND.child(T.seed,'branch-ways')),allWays=k.plan().ways;
   const nearOtherWay=(x,z,rad,skipIds)=>{const q=L.P(x,z);
    for(const w of allWays){if(skipIds.indexOf(w.id)>=0)continue;
     for(let i=1;i<w.pts.length;i++){const a=w.pts[i-1],b=w.pts[i],dx=b[0]-a[0],dz=b[1]-a[1],l2=Math.max(1e-9,dx*dx+dz*dz);
      const t=Math.max(0,Math.min(1,((q[0]-a[0])*dx+(q[1]-a[1])*dz)/l2));
      if(Math.hypot(a[0]+dx*t-q[0],a[1]+dz*t-q[1])<rad)return w;}}
    return null;};
   const growBranch=(pStart,dir0,parentW,gen)=>{
    const step=7.5,maxSteps=gen===1?19:10,minSteps=gen===1?5:3,gapR=gen===1?21:14.5,cls=gen===1?'side':'alley',wUse=gen===1?4.5:3.0;
    const drift=(stB.next()*2-1)*(gen===1?.08:.14),pts=[pStart.slice()];
    let p=pStart.slice(),prev=dir0.slice(),joined=false;
    for(let s=1;s<=maxSteps;s++){
     const g=gradP(p[0],p[1]),gl=Math.hypot(g[0],g[1]);
     let dir=prev;
     if(s>=2&&gl>.04){
      let c1=[-g[1]/gl,g[0]/gl];if(c1[0]*prev[0]+c1[1]*prev[1]<0)c1=[-c1[0],-c1[1]];
      const up=[-g[0]/gl*drift,-g[1]/gl*drift],wb=(stB.next()-.5)*.22;
      const rx=c1[0]+up[0]-c1[1]*wb,rz=c1[1]+up[1]+c1[0]*wb,rl=Math.max(1e-9,Math.hypot(rx,rz));
      dir=[prev[0]*.32+(rx/rl)*.68,prev[1]*.32+(rz/rl)*.68];const dl=Math.max(1e-9,Math.hypot(dir[0],dir[1]));dir=[dir[0]/dl,dir[1]/dl];}
     const nx=p[0]+dir[0]*step,nz=p[1]+dir[1]*step;
     if(nx<-204||nx>200||nz>xlShoreZ(key,nx)-20||nz<-378)break;
     if(Math.abs(xlH(key,nx,nz)-xlH(key,p[0],p[1]))/step>.46)break;
     const ng=gradP(nx,nz);if(Math.hypot(ng[0],ng[1])>.88)break;
     const qL=L.P(nx,nz),occ=R.at(qL[0],qL[1]);
     if(occ===OCC.OUT||occ===OCC.HARD||occ===OCC.GREEN||onHard(nx,nz,wUse/2+2.2))break;
     const hitW=nearOtherWay(nx,nz,s<=2?wUse+2:gapR,s<=4?[parentW.id]:[]);
     if(hitW){
      if(gen===1&&s>=minSteps&&hitW.id!==parentW.id&&hitW.cls==='avenue'){const np=hitW.F.nearest(qL),jp=hitW.F.at(np.s);
       const jPage=[jp[0]+L.o[0],jp[1]+L.o[1]];
       if(Math.hypot(jPage[0]-pStart[0],jPage[1]-pStart[1])>=75&&Math.hypot(jPage[0]-p[0],jPage[1]-p[1])<=gapR+6&&!onHard(jPage[0],jPage[1],wUse/2+1.8)){pts.push(jPage);joined=true;}}
      break;}
     pts.push([nx,nz]);prev=dir;p=[nx,nz];}
    if(pts.length<minSteps+1)return null;
    const sm=xlSmoothPts(pts,1);sm[0]=pStart.slice();if(joined)sm[sm.length-1]=pts[pts.length-1].slice();
    const w=addW(cls,sm,'branch '+(gen===1?'street ':'alley ')+allWays.length,wUse);w.joined=joined;return w;};
   const gen1=[];
   for(const av of avenues){if(/promenade|link/.test(av.tag))continue;
    const ptsP=av.pts.map(q=>[q[0]+L.o[0],q[1]+L.o[1]]);let acc=0,nextAt=20+stB.next()*12;
    for(let i=1;i<ptsP.length-1;i++){acc+=Math.hypot(ptsP[i][0]-ptsP[i-1][0],ptsP[i][1]-ptsP[i-1][1]);if(acc<nextAt)continue;
     acc=0;nextAt=28+stB.next()*14;
     const tx=ptsP[i+1][0]-ptsP[i-1][0],tz=ptsP[i+1][1]-ptsP[i-1][1],tl=Math.max(1e-9,Math.hypot(tx,tz));
     for(const sd of(stB.next()<.5?[1,-1]:[-1,1])){
      const ang=(stB.next()-.5)*.36,nx=(tz/tl)*sd,nz=(-tx/tl)*sd;
      const dx=nx*Math.cos(ang)-nz*Math.sin(ang),dz=nx*Math.sin(ang)+nz*Math.cos(ang);
      const br=growBranch(ptsP[i],[dx,dz],av,1);if(br)gen1.push(br);}}}
   for(const stW of gen1.concat(avenues)){if(/promenade/.test(stW.tag))continue;
    const ptsP=stW.pts.map(q=>[q[0]+L.o[0],q[1]+L.o[1]]);let acc=0,nextAt=18+stB.next()*12;
    for(let i=1;i<ptsP.length-1;i++){acc+=Math.hypot(ptsP[i][0]-ptsP[i-1][0],ptsP[i][1]-ptsP[i-1][1]);if(acc<nextAt)continue;
     acc=0;nextAt=24+stB.next()*14;
     const tx=ptsP[i+1][0]-ptsP[i-1][0],tz=ptsP[i+1][1]-ptsP[i-1][1],tl=Math.max(1e-9,Math.hypot(tx,tz));
     for(const sd of[1,-1]){if(stB.next()<.25)continue;
      const nx=(tz/tl)*sd,nz=(-tx/tl)*sd,br=growBranch(ptsP[i],[nx,nz],stW,2);if(br)break;}}}}},
 {name:'organic frontage and pocket courts',run(C){const k=K(),S_=k.SL,R=S_.R,OCC=k.OCC;
   const pools=xlPools(S),atl=([kk])=>/^xa_atl_/.test(kk),fPools={},fxCompact={},aPools={};
   for(const q of S.quarters){const pq=pools[q.id]||[];
    aPools[q.id]=pq.filter(atl);
    const fx=pq.filter(e=>!atl(e)&&xlDims(e[0],0)&&xlDims(e[0],0).w<=20&&xlDims(e[0],0).d<=16);
    fPools[q.id]=fx.length?fx:pq;
    const fc=fx.filter(([kk])=>{const D=xlDims(kk,0);return D&&D.w<=16&&D.d<=15;});
    fxCompact[q.id]=fc.length?fc:fPools[q.id];}
   const looms=T.civic.filter(l=>l.key==='xa_loom_house').map(l=>[l.x+L.o[0],l.z+L.o[1]]);
   const dyes=T.civic.filter(l=>l.key==='xa_dye_works').map(l=>[l.x+L.o[0],l.z+L.o[1]]);
   const qAt=(px,pz)=>{
    const dSq=Math.hypot(px-sq.x,pz-sq.z);
    if(dSq<74||(pz<-390&&px>-135&&px<45))return'temple';
    if(pz>-92&&px>-38)return'landing';
    if(pz>-118&&(px<=-38||dyes.some(d=>Math.hypot(px-d[0],pz-d[1])<75)))return'dyes';
    if((px>-92&&px<62&&pz<=-195&&pz>=-390)||looms.some(l=>Math.hypot(px-l[0],pz-l[1])<52))return'looms';
    return'town';};
   const stF=KRAND.stream(KRAND.child(T.seed,'branch-front')),placed=[];
   const waysOrd=k.plan().ways.slice().sort((a,b)=>{
    const rk=w=>/promenade/.test(w.tag)?0:w.cls==='avenue'?1:w.cls==='main'?2:w.cls==='side'?3:4;
    return rk(a)-rk(b)||a.id-b.id;});
   const pickPool=(qid,gLoc,cls)=>{
    if(gLoc<=.32)return stF.next()<(cls==='alley'?.75:.96)?fPools[qid]:aPools[qid];
    if(gLoc<=.60)return stF.next()<(cls==='avenue'?.88:cls==='side'?.72:.52)?fxCompact[qid]:aPools[qid];
    return aPools[qid];};
   const aprons=[],mkObb=(c,u,hw,hd)=>({c,u,v:[-u[1],u[0]],hw,hd}),hitApron=bo=>aprons.some(a=>S_.pen(a,bo)>0);
   const hitAnyLot=bo=>k.plan().lots.some(l=>!l.died&&l.bo&&S_.pen(bo,mkObb(l.bo.c,l.bo.u,l.bo.hw,l.bo.hd))>0);
   const inForecourt=(px,pz)=>(Math.abs(px-sq.x)<30&&pz<sq.z-17&&pz>sq.z-72)||(px<sq.x-32&&px>sq.x-74&&Math.abs(pz-sq.z)<16)||(px>sq.x+32&&px<sq.x+68&&Math.abs(pz-sq.z)<12);
   const placeHouse=(kk,D,c,f,blk,marg,why,wayId)=>{
    const px0=c[0]+L.o[0],pz0=c[1]+L.o[1];if(inForecourt(px0,pz0))return null;
    const isAtl=/^xa_atl_/.test(kk),u0=[-f[1],f[0]],boTest=mkObb(c,u0,D.w/2+.15,D.d/2+.15);
    if(hitApron(boTest))return null;
    let apron=null;
    if(!isAtl){
     const hf=xlH(key,px0+f[0]*D.d/2,pz0+f[1]*D.d/2),hb=xlH(key,px0-f[0]*D.d/2,pz0-f[1]*D.d/2);
     const df=hf<=hb?f:[-f[0],-f[1]],ud=[-df[1],df[0]];
     apron=mkObb([c[0]+df[0]*(D.d/2+1.45),c[1]+df[1]*(D.d/2+1.45)],ud,D.w/2+.35,1.45);
     if(hitAnyLot(apron)||hitApron(apron))return null;}
    const rec=KCITY.courts.place(kk,c,f,blk,{margin:marg,step:12},why,{way:wayId});
    if(rec&&apron){aprons.push(apron);R.stampPoly(k.obbCorners(apron),OCC.HARD,rec.id);}
    return rec;};
   for(const w of waysOrd){if(/^the lane on bench|^the square (temple|market) walk$/.test(w.tag))continue;
    const F=w.F,isProm=/promenade/.test(w.tag),isStrand=w.tag==='the harbour strand',setB=isProm?1.4:w.cls==='avenue'?1.1:.65;
    for(const sd of[1,-1]){
     KCITY.prim.frontageRun({t0:3.5,t1:F.len-3.5,
      attempt(t){
       const a=F.at(t+3),tan=F.tan(Math.min(F.len-1,t+3),3),n=[tan[1]*sd,-tan[0]*sd];
       const pr=[a[0]+n[0]*(w.w/2+6)+L.o[0],a[1]+n[1]*(w.w/2+6)+L.o[1]];
       if(pr[1]>xlShoreZ(key,pr[0])-(isStrand?37:18))return{adv:4};
       const qid=qAt(pr[0],pr[1]),g=gradP(pr[0],pr[1]),gl=Math.hypot(g[0],g[1]);
       const pool=pickPool(qid,gl,w.cls);if(!pool||!pool.length)return{stop:true};
       const kk=KCITY.courts.pick(stF,pool),D=xlDims(kk,0);if(!D)return{adv:3};
       if(t+D.w>F.len-2.5)return{stop:true};
       const m=t+D.w/2,am=F.at(m),tm=F.tan(m,3),nm=[tm[1]*sd,-tm[0]*sd];
       const c=[am[0]+nm[0]*(w.w/2+setB+D.d/2),am[1]+nm[1]*(w.w/2+setB+D.d/2)],f=[-nm[0],-nm[1]];
       const isAtl=/^xa_atl_/.test(kk),marg=isAtl?.06:.45;
       const blk={id:'br-'+qid,kind:qid,wealth:.5};
       const rec=placeHouse(kk,D,c,f,blk,marg,'branch frontage',w.id);
       if(!rec){
        if(!isAtl&&gl<=.60&&fxCompact[qid]&&fxCompact[qid].length){
         const kc=KCITY.courts.pick(stF,fxCompact[qid]),Dc=xlDims(kc,0);
         if(Dc&&t+Dc.w<=F.len-2.5){const mc=t+Dc.w/2,ac=F.at(mc),tc=F.tan(mc,3),nc=[tc[1]*sd,-tc[0]*sd];
          const cc=[ac[0]+nc[0]*(w.w/2+setB+Dc.d/2),ac[1]+nc[1]*(w.w/2+setB+Dc.d/2)];
          const rc=placeHouse(kc,Dc,cc,[-nc[0],-nc[1]],blk,.40,'branch frontage',w.id);
          if(rc){placed.push({l:rc,q:qid,px:cc[0]+L.o[0],pz:cc[1]+L.o[1]});return{adv:Dc.w+.6+stF.next()*1.2,rec:rc};}}}
        if(!isAtl&&aPools[qid]&&aPools[qid].length){
         const k2=KCITY.courts.pick(stF,aPools[qid]),D2=xlDims(k2,0);
         if(D2&&t+D2.w<=F.len-2.5){const m2=t+D2.w/2,a2=F.at(m2),t2=F.tan(m2,3),n2=[t2[1]*sd,-t2[0]*sd];
          const c2=[a2[0]+n2[0]*(w.w/2+.65+D2.d/2),a2[1]+n2[1]*(w.w/2+.65+D2.d/2)];
          const r2=placeHouse(k2,D2,c2,[-n2[0],-n2[1]],blk,.06,'branch frontage',w.id);
          if(r2){placed.push({l:r2,q:qid,px:c2[0]+L.o[0],pz:c2[1]+L.o[1]});return{adv:D2.w+.15+stF.next()*.45,rec:r2};}}}
        return{adv:2.5};}
       placed.push({l:rec,q:qid,px:c[0]+L.o[0],pz:c[1]+L.o[1]});
       const gap=isAtl?(.05+stF.next()*.55):(.8+stF.next()*1.8);
       return{adv:D.w+gap,rec};}});}}
   /* Pocket court infill in quiet crooks within 20 m of a street/alley so Y-junctions and bends feel organically settled */
   for(let px=-285;px<=255;px+=8)for(let pz=-445;pz<=-38;pz+=8){
    const jx=px+(stF.next()*2-1)*2.5,jz=pz+(stF.next()*2-1)*2.5;
    if(jz>xlShoreZ(key,jx)-38)continue;
    const g=gradP(jx,jz),gl=Math.hypot(g[0],g[1]);if(gl>.82)continue;
    const qL=L.P(jx,jz);if(R.at(qL[0],qL[1])!==OCC.FREE)continue;
    let bestW=null,bestD=21,bestPt=null;
    for(const w of waysOrd){const np=w.F.nearest(qL),wp=w.F.at(np.s),d=Math.hypot(wp[0]-qL[0],wp[1]-qL[1]);if(d<bestD){bestD=d;bestW=w;bestPt=wp;}}
    if(!bestW||bestD<6)continue;
    const qid=qAt(jx,jz),pool=gl<=.56&&stF.next()<.70?fxCompact[qid]:aPools[qid];if(!pool||!pool.length)continue;
    const kk=KCITY.courts.pick(stF,pool),D=xlDims(kk,0);if(!D)continue;
    const fx=bestPt[0]-qL[0],fz=bestPt[1]-qL[1],fl=Math.max(1e-9,Math.hypot(fx,fz)),f=[fx/fl,fz/fl];
    const isAtl=/^xa_atl_/.test(kk),rec=placeHouse(kk,D,qL,f,{id:'br-'+qid,kind:qid,wealth:.5},isAtl?.08:.45,'pocket court',bestW.id);
    if(rec)placed.push({l:rec,q:qid,px:jx,pz:jz});}
   /* Re-assign overflow between adjacent quarters & trim farthest fringe tips to hit each quarter's household target */
   const anchorQ={temple:[sq.x,sq.z],landing:[hx,-32],dyes:[hx-75,-48],looms:[-20,-280],town:[sq.x,sq.z]};
   const byQ={};for(const q of S.quarters)byQ[q.id]=[];
   for(const e of placed)byQ[e.q].push(e);
   /* If a specialized quarter is slightly short while `town` has surplus nearby, let adjacent houses join that quarter */
   for(const q of S.quarters){if(q.id==='town')continue;const tqQ=tq[q.id]==null?0:tq[q.id],tqT=tq.town==null?0:tq.town,need=tqQ-byQ[q.id].length;
    if(need>0&&byQ.town.length>tqT){const a=anchorQ[q.id]||[sq.x,sq.z];
     byQ.town.sort((u,v)=>Math.hypot(u.px-a[0],u.pz-a[1])-Math.hypot(v.px-a[0],v.pz-a[1]));
     const take=byQ.town.splice(0,Math.min(need,byQ.town.length-tqT));
     for(const e of take){e.q=q.id;e.l.court='br-'+q.id;byQ[q.id].push(e);}}}
   for(const q in byQ){const a=anchorQ[q]||[sq.x,sq.z],want=tq[q]==null?byQ[q].length:tq[q];
    byQ[q].sort((u,v)=>{
     const du=Math.hypot(u.px-a[0],u.pz-a[1])+(Math.hypot(...gradP(u.px,u.pz))*95),dv=Math.hypot(v.px-a[0],v.pz-a[1])+(Math.hypot(...gradP(v.px,v.pz))*95);
     return du-dv||u.l.id-v.l.id;});
    byQ[q].slice(want).forEach(e=>{e.l.died=13;e.l.why='let go: quarter full';});}}}];}
function xlSteps(key,T){const S=XL.SPECS[key],G=xlGeo(key),Lay=S.layout,L=T.L,K=()=>KCITY.lib,R0=Lay.road,rows=Lay.rows,top=G.benches.length?G.benches[G.benches.length-1].d1:rows[rows.length-1];
 const west=-Lay.half,eastAll=G.stream?G.stream.x+80:Lay.half+60,mk=Lay.market||null,md0=mk?(mk.d0==null?R0+6:mk.d0):0,mkP=mk?[xlAt(key,mk.x-mk.w/2,md0),xlAt(key,mk.x+mk.w/2,md0),xlAt(key,mk.x+mk.w/2,md0+mk.d),xlAt(key,mk.x-mk.w/2,md0+mk.d)]:null;
 /* layout.halfE: the blocks' east edge when the town stops short of its half-width there (Weaver: its census keeps the houses nearest the
    landing, at the west; its far-east blocks stood empty but for two loom houses its rows ran on to, 2026-12-09) */
 const halfE=Lay.halfE==null?Lay.half:Lay.halfE,eastAt=d=>G.stream?Math.min(halfE,xlEast(G,d)):halfE;
 return[
 {name:'the ground',run(C){const k=K(),R=k.SL.R=new k.Raster(C.tune.rasterHalf,C.tune.cell);R.occ.fill(k.OCC.OUT);
   const Z=[];for(let x=west-60;x<=eastAll;x+=30)Z.push(L.P(x,xlShoreZ(key,x)-4));for(let x=eastAll;x>=west-60;x-=30)Z.push(L.P(x,xlHugT(key)?xlRowZ(key,x,top+12):xlShoreZ(key,x)-top-12));
   k.SL.R.land=KCITY.site.zoneRaster(R,Z,{dry:1,h:L.h});k.SL.minSpacing=KCITY.site.minSpacing();k.plan().zone=Z;
   xlStreamClear(key,G,R,L,k.OCC);
   if(mkP){const mq=mkP.map(p=>L.P(p[0],p[1]));R.stampPoly(mq,k.OCC.GREEN,-1);k.plan().greens.push({id:0,kind:'plaza',poly:mq,district:'the market square',born:2});}
   for(const F of T.fields)R.stampPoly(F.poly.map(p=>L.P(p[0],p[1])),k.OCC.GREEN,-1);}},
 {name:'the civic pieces',run(C){T.civic=xlPlaceCivic(key,C,L,xlCivicSpec(key));
   /* the wayside shrines at the main stair's head on each bench (beside the stair, uphill of the bench lane) */
   const sh=S.works.find(w=>w.key==='xa_wayside_shrine'),main=xlMain(Lay);
   if(sh)T.civic=T.civic.concat(xlPlaceCivic(key,C,L,G.benches.slice(0,Math.min(sh.n,G.benches.length)).map(B=>['xa_wayside_shrine',main+9,B.d0+17,0,'the wayside shrine at the terrace stair\'s head on bench '+(B.i+1),B.i%3])));
   /* a third shrine and more: at the other stairs' heads on the lowest bench */
   if(sh&&sh.n>G.benches.length&&G.benches.length){const others=Lay.stairs.filter(x=>x!==main).slice(0,sh.n-G.benches.length);
    T.civic=T.civic.concat(xlPlaceCivic(key,C,L,others.map((x,k)=>['xa_wayside_shrine',x+9,G.benches[0].d0+17,0,'the wayside shrine at a terrace stair\'s head',(k+1)%3])));}
   /* the bench's works behind the bench houses, and the orchards' plots over their fields */
   /* both turned fully with the bench (it follows the shore's line, as the contour rows do: xlPlaceCivic's inBlock), so on a
      bent shore a work and the plot behind it stay apart (Phlōting-Hēr's west end on the re-run's model, 2026-11-24) */
   T.civic=T.civic.concat(xlPlaceCivic(key,C,L,xlBenchWorks(key).map(([k,x,d])=>[k,x,d,0,XL.WHY[k]||'a work of the town\'s trade',0,false,true])));
   const FS=Lay.fields||{};if(FS.orchard)for(const F of T.fields)T.civic=T.civic.concat(xlPlaceCivic(key,C,L,(F.plots||[]).map(([x,d])=>['xa_orchard_plot',x,d,0,'the '+(F.crop||'orchard')+' plot on bench '+(F.bench+1),FS.plot|0,false,true])));}},
 {name:'the streets',run(C){const S_=K().SL,line=(d,x0,x1,st)=>{const P=[];for(let x=x0;x<=x1+.1;x+=st)P.push(L.P(x,xlRowZ(key,x,d)));return P;};
   S_.addWay('main',line(R0,west-40,G.stream?G.stream.x+70:Lay.half+40,15),3,{tag:'the shore road'});
   /* a row left out between two stairs (layout.omit [[row, x0, x1]]) is drawn in its pieces either side */
   for(let i=1;i<rows.length;i++){const d=rows[i],x1=eastAt(d)-(G.stream?6:0),om=(Lay.omit||[]).filter(o=>o[0]===i).sort((a,b)=>a[1]-b[1]);let xs=west,pc=0;
    for(const o of om){if(o[1]-xs>=15)S_.addWay('side',line(d,xs,o[1],15),3,{tag:'row '+i+(pc++?' ('+(pc)+')':'')});xs=Math.max(xs,o[2]);}
    if(x1-xs>=15)S_.addWay('side',line(d,xs,x1,15),3,{tag:'row '+i+(pc?' ('+(pc+1)+')':'')});}
   for(const x of Lay.stairs){const P=[];for(let d=R0;d<=top+.1;d+=15)P.push(L.P(x,xlRowZ(key,x,d)));S_.addWay('side',P,3,{tag:'the terrace stair x'+x});}
   for(const B of G.benches)S_.addWay('lane',line(B.d0+7,B.x0+6,B.x1-6,15),3,{tag:'the lane on bench '+(B.i+1)});
   /* the canyon lanes (layout.hug.fill) */
   /* ...broken where a civic piece stands across it (5 m clear of its footprint: Weaver's governor's house at the canyon's west edge) */
   const onCivic=q=>(T.civic||[]).some(l=>{const o=l.bo;if(!o)return false;const dx=q[0]-o.c[0],dz=q[1]-o.c[1],u=dx*o.u[0]+dz*o.u[1],v=-dx*o.u[1]+dz*o.u[0];return Math.abs(u)<o.hw+5&&Math.abs(v)<o.hd+5;});
   for(const C_ of xlCanyonLanes(key))for(let k=1;k<=C_.n;k++){const dA=rows[C_.j],dB=rows[C_.j+1];let P=[],seg=0;const flush=()=>{if(P.length>=3)S_.addWay('side',P,3,{tag:'the canyon lane '+(C_.j+1)+'.'+k+(seg?' ('+(seg+1)+')':'')}),seg++;P=[];};
    for(let x=C_.xa;x<=C_.xb+.1;x+=10){const a=xlDw(key,x,dA),b=xlDw(key,x,dB),q=L.P(x,xlShoreZ(key,x)-(a+(b-a)*k/(C_.n+1)));if(onCivic(q))flush();else P.push(q);}flush();}}},
 {name:'frontage and courts',run(C){const blocks=[],k=K();
   /* the blocks between the rows, cut by the stairs, the last column up against the stream (or the town's east edge) */
   const CL=xlCanyonLanes(key);
   for(let j=0;j<rows.length-1;j++){const dA=rows[j],dB=rows[j+1],east=eastAt((dA+dB)/2),cl=CL.find(c=>c.j===j);
    let E=[west].concat(Lay.stairs.filter(x=>x>west+40&&x<east-40),[east]);if(cl)E=E.concat([cl.xa,cl.xb].filter(x=>x>west+20&&x<east-20&&!E.some(e=>Math.abs(e-x)<20))).sort((a,b)=>a-b);
    for(let i=0;i<E.length-1;i++){const last=G.stream?i===E.length-2:(Lay.side==='west'?i===0:i===E.length-2),inL=cl&&E[i]>=cl.xa-1&&E[i+1]<=cl.xb+1;
     /* layout.omit: a column whose upper row is left out takes the band above into one block (two rows of houses back to back,
        the owner 2026-12-09: Weaver's regular houses stood one row to a 38 m band); the band above it is then not its own block */
     const omIn=r=>(Lay.omit||[]).some(o=>o[0]===r&&E[i]>=o[1]-1&&E[i+1]<=o[2]+1);
     if(!inL&&omIn(j))continue;
     if(!inL&&j+2<rows.length&&omIn(j+1)&&!CL.some(c=>c.j===j+1)){const hi=rows[j+2];blocks.push({id:'b-'+i+'-'+j,i,j,last,lo:dA,hi,merged:true,at:[(E[i]+E[i+1])/2,(dA+hi)/2],poly:xlBand(key,L,dA,hi,E[i],E[i+1],j===0?5:4.5),lanes:false});continue;}
     if(!inL){blocks.push({id:'b-'+i+'-'+j,i,j,last,at:[(E[i]+E[i+1])/2,(dA+dB)/2],poly:xlBand(key,L,dA,dB,E[i],E[i+1],j===0?5:4.5),lanes:false});continue;}
     /* a column the canyon lanes cross: a block between each pair of them (at its nominal depths lo, hi) */
     const xm=(E[i]+E[i+1])/2,a=xlDw(key,xm,dA),b=xlDw(key,xm,dB);
     for(let k=0;k<=cl.n;k++){const fA=k/(cl.n+1),fB=(k+1)/(cl.n+1),lo=xlDwInv(key,xm,a+(b-a)*fA),hi=xlDwInv(key,xm,a+(b-a)*fB);
      blocks.push({id:'b-'+i+'-'+j+(k?'-'+k:''),i,j,last,lo,hi,fA,fB,at:[xm,xlDwInv(key,xm,a+(b-a)*(fA+fB)/2)],poly:xlBandW(key,L,dA,dB,fA,fB,E[i],E[i+1],j===0&&k===0?5:4.5),lanes:false});}}}
   /* the bench houses: a strip on each bench's lake side, behind its lane, cut at the stairs */
   G.benches.forEach(B=>{const E=[B.x0+8].concat(Lay.stairs.filter(x=>x>B.x0+40&&x<B.x1-40),[B.x1-8]);
    for(let i=0;i<E.length-1;i++)blocks.push({id:'bench-'+B.i+'-'+i,i:20+i,j:10+B.i,bench:true,at:[(E[i]+E[i+1])/2,B.d0+25],poly:xlBand(key,L,B.d0+7,B.d0+42,E[i],E[i+1],4),lanes:false});});
   /* the quarters (the spec's): each takes blocks until their room (the block's free raster, at XL.DENSITY houses a square
      metre) holds its households with a margin: the bench quarters the benches' strips, the stream's the column against the
      stream, the shore's the two lowest rows and the slope's the rows above, each nearest its anchor (the market's square,
      the temple, else the landing); the rest quarter (xlRest) what is left */
   const tq=xlQuarterTargets(key),room=b=>{let n=0;k.SL.R.eachInPoly(b.poly,kk=>{if(k.SL.R.occ[kk]===k.OCC.FREE)n++;});return n*C.tune.cell*C.tune.cell*(Lay.density==null?XL.DENSITY:Lay.density)*(b.merged?(Lay.omitRoom==null?.6:Lay.omitRoom):1);};   /* a merged block (layout.omit) fronts its two streets as a single band does: its middle is backs and yards */   /* layout.density: an Atitlan town packs a house to some 150 m2 of block, not 520 */
   const free=blocks.slice(),capQ={},take=(q,list)=>{let cap=capQ[q.id]||0;const want=tq[q.id]*XL.MARGIN*((T.marginQ||{})[q.id]||1);for(const b of list){if(cap>=want)break;b.quarter=q.id;b.kind=q.id;cap+=room(b);free.splice(free.indexOf(b),1);}capQ[q.id]=cap;return cap>=want;};
   const temple=T.civic.find(l=>l.key==='xa_temple'),main=xlMain(Lay);
   const anchor=q=>q.role==='market'&&mk?[mk.x,md0+mk.d/2]:q.role==='civic'&&temple?[temple.x+L.o[0],xlDwInv(key,temple.x+L.o[0],xlShoreZ(key,temple.x+L.o[0])-(temple.z+L.o[1]))]:[main,R0];
   const rest=xlRest(S),rank={bench:0,stream:1,shore:2,slope:3};
   const order=S.quarters.filter(q=>q!==rest).sort((a,b)=>(rank[a.at]-rank[b.at])||(a.role==='market'?-1:b.role==='market'?1:0));
   const near=(a)=>(u,v)=>(Math.hypot(u.at[0]-a[0],u.at[1]-a[1])-Math.hypot(v.at[0]-a[0],v.at[1]-a[1]))||u.i-v.i;
   for(const q of order){
    const pool=free.filter(b=>q.at==='bench'?b.bench:q.at==='stream'?(b.last&&!b.bench&&(b.j>=1||!G.stream)):q.at==='shore'?(!b.bench&&b.j<=1):(!b.bench&&b.j>=1)),a=anchor(q);
    const full=take(q,pool.sort(q.at==='stream'?(u,v)=>u.j-v.j:near(a)));
    /* a quarter its own rows could not hold reaches further: the free blocks nearest its anchor (a stream quarter's: its column's) */
    if(!full&&q.at!=='bench'){const a2=q.at==='stream'?(blocks.filter(b=>b.quarter===q.id)[0]||{at:a}).at:a;take(q,free.filter(b=>!b.bench).sort(near(a2)));}}
   for(const b of free.slice()){if(b.bench&&(!rest||rest.at!=='bench'))continue;if(!rest)continue;b.quarter=rest.id;b.kind=rest.id;}
   for(let i=blocks.length-1;i>=0;i--)if(!blocks[i].quarter)blocks.splice(i,1);
   /* the hosts: the landmarks on the slope (in their quarter's block nearest its anchor) and the slope's works (in the rest
      quarter's blocks nearest the landing), a block each; the piece placed at the block's middle, the houses ring it */
   const far=(b,a)=>{const c=xlPolyC(b.poly),x=c[0]+L.o[0],z=c[1]+L.o[1];return Math.hypot(x-a[0],xlDwInv(key,x,xlShoreZ(key,x)-z)-a[1]);};
   /* a host stands in a block of its quarter (else of the rest quarter) with no host yet, clear of the market square and of every
      civic piece already placed (core/city's exact overlap, SL.pen, with 3 m between) */
   const mkC=mkP?xlPolyC(mkP):null,mkB=mkP&&Lay.levelBig?[Math.min(...mkP.map(p=>p[0])),Math.max(...mkP.map(p=>p[0])),Math.min(...mkP.map(p=>p[1])),Math.max(...mkP.map(p=>p[1]))]:null;
   const clash=(c,D)=>{const SLx=k.SL,o={c,u:[1,0],v:[0,1],hw:D.w/2+3,hd:D.d/2+3};
     if(mkB){const X=c[0]+L.o[0],Z=c[1]+L.o[1];if(X>mkB[0]-D.w/2-6&&X<mkB[1]+D.w/2+6&&Z>mkB[2]-D.d/2-6&&Z<mkB[3]+D.d/2+6)return true;}
     else if(mkC&&Math.abs(c[0]+L.o[0]-mkC[0])<mk.w/2+D.w/2+3&&Math.abs(c[1]+L.o[1]-mkC[1])<mk.d/2+D.d/2+3)return true;
     return T.civic.some(l=>l.bo&&SLx.pen(o,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0);};
   /* the piece as placed (turned to the shore's line there, which bends at a town's edge on xs01's ground: Sēkrid-Rībhar's drying
      floors, 2026-12-08) clear of every civic piece by 3 m */
   const placedClash=(b,D,xUse,dUse,pad)=>{const SLx=k.SL,x=xUse==null?b.at[0]:xUse,d0=dUse==null?b.at[1]:dUse,p0=pad==null?3:pad,hw0=D.w/2+10,sl=xlHugT(key)?xlRowSl(key,x,d0,hw0):(xlShoreZ(key,x+hw0)-xlShoreZ(key,x-hw0))/(2*hw0),
     rt=Math.max(-1.2,Math.min(1.2,Math.atan2(-sl,1))),bc=L.P(x,xlRowZ(key,x,d0)),bu=[Math.cos(rt),-Math.sin(rt)],v=[-bu[1],bu[0]],
     bo={c:bc,u:bu,hw:D.w/2,hd:D.d/2},o={c:bc,u:bu,v,hw:bo.hw+p0,hd:bo.hd+p0};   /* xlPlaceCivic's turn for a piece in a block */
     if(T.civic.some(l=>l.bo&&SLx.pen(o,{c:l.bo.c,u:l.bo.u,v:[-l.bo.u[1],l.bo.u[0]],hw:l.bo.hw,hd:l.bo.hd})>0))return true;
     if(b.bench){const xs=b.poly.map(p=>p[0]+L.o[0]);return x-D.w/2<Math.min(...xs)+4||x+D.w/2>Math.max(...xs)-4;}
     if(b.j==null||rows[b.j+1]==null)return false;
     const xs=b.poly.map(p=>p[0]+L.o[0]),xLo=Math.min(...xs)+4,xHi=Math.max(...xs)-4;
     for(const sx of [-1,1])for(const sz of [-1,1]){const X=bc[0]+bu[0]*bo.hw*sx+v[0]*bo.hd*sz+L.o[0],Z=bc[1]+bu[1]*bo.hw*sx+v[1]*bo.hd*sz+L.o[1],d=xlDwInv(key,X,xlShoreZ(key,X)-Z);
      if(xUse!=null&&(X<xLo||X>xHi))return true;
      if(b.fA!=null){const wa=xlDw(key,X,rows[b.j]),wb=xlDw(key,X,rows[b.j+1]),wd=xlDw(key,X,d),m=4.5/Math.max(1,wb-wa),f=(wd-wa)/Math.max(1,wb-wa);if(f<b.fA+m||f>b.fB-m)return true;continue;}   /* a canyon lane's block: its share of the gap at the corner's own x (the lanes bend across a column) */
      if(d<(b.lo==null?rows[b.j]:b.lo)+4.5||d>(b.hi==null?rows[b.j+1]:b.hi)-4.5)return true;}   /* a merged block (layout.omit): its own bounds */
     return false;};
   /* deep: only a block whose rows stand far enough apart for the piece's depth (its insets and 4 m): the Orders' temples and the\n      slope's works (on xs01's ground, 2026-12-08, Sēkrid-Rībhar's drying floors outgrew their rows onto the street) */
   const host=(wk,qid,a,why,v,deep)=>{const D=xlDims(wk,v|0);if(!D)return false;const fits=b=>!deep||(b.j<rows.length-1&&(b.lo==null?rows[b.j+1]-rows[b.j]:xlDw(key,b.at[0],b.hi)-xlDw(key,b.at[0],b.lo))-9-4>=D.d);   /* a canyon lane's block: its own depth */
    if(Lay.levelBig){const slots=[];
     for(const q2 of [qid,rest&&rest.id,'*']){if(!q2)continue;const tier=q2===qid?0:(q2==='*'?1:.5);
      for(const b of blocks){if(!(q2==='*'?b.quarter&&(qid==='*'||b.quarter!==qid&&(!rest||b.quarter!==rest.id)):b.quarter===q2))continue;
       const hn=b.hostN==null?0:b.hostN;if((b.bench&&D.d>24)||(!b.bench&&!fits(b))||hn>=(b.bench?1:2))continue;
       const xs=b.poly.map(p=>p[0]+L.o[0]),xLo=Math.min(...xs)+D.w/2+6,xHi=Math.max(...xs)-D.w/2-6,xList=[b.at[0]];
       for(let dx=28;dx<=140;dx+=28){if(b.at[0]-dx>=xLo)xList.push(b.at[0]-dx);if(b.at[0]+dx<=xHi)xList.push(b.at[0]+dx);}
       for(const xx of xList){const d0=b.at[1],zz=xlRowZ(key,xx,d0),c=L.P(xx,zz);if(clash(c,D)||placedClash(b,D,xx,d0,8))continue;
        const hw0=D.w/2+10,sl=xlHugT(key)?xlRowSl(key,xx,d0,hw0):0,rt=Math.max(-1.2,Math.min(1.2,Math.atan2(-sl,1)));
        const sp=xlBoxSpan(key,xx,zz,rt,D.w,D.d),dist=Math.hypot(xx-a[0],d0-a[1]);
        slots.push({b,xx,d0,sc:tier*60+sp*55+dist*.6+hn*30});}}}
     slots.sort((u,w)=>u.sc-w.sc);
     if(slots.length){const s=slots[0],lot=xlPlaceCivic(key,C,L,[[wk,s.xx,s.d0,0,why,v|0,false,true]])[0];
      if(lot&&lot.bo){s.b.host={c:lot.bo.c,u:lot.bo.u,hw:lot.bo.hw,hd:lot.bo.hd};s.b.hostN=(s.b.hostN==null?0:s.b.hostN)+1;T.civic.push(lot);return true;}}}
    /* its quarter's blocks, the rest quarter's, then any slope block (MC3: the small houses moved the re-runs' margins, and
       Dānsing-Rāk's rest quarter came out with fewer blocks than its eight slope works) */
    for(const q2 of [qid,rest&&rest.id,'*']){if(!q2)continue;const cand=blocks.filter(b=>(q2==='*'?b.quarter&&(qid==='*'||b.quarter!==qid&&(!rest||b.quarter!==rest.id)):b.quarter===q2)&&!b.host&&!b.bench&&fits(b)).sort((u,w)=>far(u,a)-far(w,a)||u.i-w.i||u.j-w.j);
     for(const b of cand){const c=L.P(b.at[0],xlRowZ(key,b.at[0],b.at[1]));if(clash(c,D)||placedClash(b,D))continue;   /* at the block's own middle: its x, its mid-depth */
      const lot=xlPlaceCivic(key,C,L,[[wk,b.at[0],b.at[1],0,why,v|0,false,true]])[0];if(lot&&lot.bo){b.host={c:lot.bo.c,u:lot.bo.u,hw:lot.bo.hw,hd:lot.bo.hd};T.civic.push(lot);return true;}}}
    return false;};
   const streamQ=S.quarters.find(q=>q.at==='stream'&&q.role==='industry')||S.quarters.find(q=>q.at==='stream');
   for(const l of S.landmarks)if((l.at==='slope'||l.at==='stream')&&l.key!=='xa_shops'){if(l.key==='xa_river_span'&&!G.stream)continue;   /* a bridge wants the town's stream */
    const q=S.quarters.find(q=>q.id===l.q)||(l.at==='stream'?streamQ:null)||rest;if(q)host(l.key,q.id,anchor(q),XL.WHY[l.key]||'a landmark',0);}
   /* the lake's temple of an Order, when this town holds one (XL.temple): a civic lot in the temple's quarter (else the rest),
      hosted before the works; its Order, seed and id ride on the lot to the record (o.order, o.seed, o.id) */
   /* a temple tier deeper than the town's deepest slope block (its rows' gap less the blocks' insets and 4 m) takes the chapel's\n      plan instead (the lake towns built small, the owner 2026-12-07: Phīsh-Mārkiṭ's 57 m temple reached its upper street) */
   {const E=XL.temple(key);let tk=E&&XL.TEMPLE_KEY[E.tier];const gapR=Math.max(0,...rows.slice(1).map((r,i)=>r-rows[i]))-9-4;
    if(tk&&xlDims(tk,0)&&xlDims(tk,0).d>gapR){tk=XL.TEMPLE_KEY.chapel;T.templeTier='chapel';}
    if(tk&&xlDims(tk,0)){const q=S.quarters.find(q=>q.role==='civic')||rest;
     const placed=q&&(host(tk,q.id,anchor(q),'the lake\'s temple of the '+E.order+' Order',0,true)||(tk!==XL.TEMPLE_KEY.chapel&&(tk=XL.TEMPLE_KEY.chapel,T.templeTier='chapel',host(tk,q.id,anchor(q),'the lake\'s temple of the '+E.order+' Order',0,true))));
     if(placed){const lot=T.civic[T.civic.length-1];lot.order=E.order;lot.tseed=E.seed;lot.tid=E.id;}
     else T.templeMissed=E.id;}}
   S.works.filter(w=>w.at==='slope'||w.at==='stream').forEach(w=>{const q=w.at==='stream'&&streamQ?streamQ:Lay.worksNear?'*':rest;for(let i=0;i<w.n;i++)if(q)host(w.key,q==='*'?'*':q.id,[main,R0+80],XL.WHY[w.key]||'a work of the town\'s trade',0);});
   T.blocks=blocks;
   const pools=xlPools(S),small={},gaps={},garden={};
   for(const q of S.quarters){if(q.role==='ruin')pools[q.id]=XL.RUIN_POOL;gaps[q.id]=(S.layout.atitlan&&XL.ATL_GAPS[q.role])||XL.GAPS[q.role]||[3,7];garden[q.id]=XL.GARDEN[q.role]==null?.1:XL.GARDEN[q.role];}
   /* an Atitlan town's regular Xanadu houses by the block (the owner, 2026-12-09: "sprinkle in some regular xanadu style buildings
      too, like 25%"): drawn into the same run, a wide fixed house the row could not take left a 6 m hole and broke every row,
      so a seeded share of the blocks (layout.fixedBlocks) takes only the quarter's fixed houses (kind <quarter>:x), the rest
      only its Atitlan houses, each wall to wall */
   const bGrade=b=>{const xs=b.poly.map(p=>p[0]),zs=b.poly.map(p=>p[1]),g=[];for(let x=Math.min(...xs);x<=Math.max(...xs);x+=8)for(let z=Math.min(...zs);z<=Math.max(...zs);z+=8)
     if(Lay.levelBig?xlInPoly([x,z],b.poly):(KCITY.lib.pointInPoly?KCITY.lib.pointInPoly([x,z],b.poly):true))g.push(Math.hypot(L.h(x+2,z)-L.h(x-2,z),L.h(x,z+2)-L.h(x,z-2))/4);g.sort((a,c)=>a-c);return g.length?g[g.length>>1]:1;};
   if(S.layout.atitlan&&XL.ATL){const atl=([kk])=>/^xa_atl_/.test(kk),fb=S.layout.fixedBlocks==null?.3:S.layout.fixedBlocks;
    for(const q of S.quarters){const pq=pools[q.id];if(!pq||q.role==='ruin')continue;const A=pq.filter(atl),X=pq.filter(e=>!atl(e));if(!A.length||!X.length)continue;
     /* only the fixed houses a block between streets 28 m apart can hold (16 m deep, the kerbs' insets and the setback off its
        19 m): a deeper one is refused and its 6 m step leaves a hole (Weaver's regular blocks thinned to a house or two) */
     const gapR=Math.min(...Lay.rows.slice(1).map((r,i)=>r-Lay.rows[i])),dMax=Math.max(12,gapR-12),fit=([kk])=>{const D=xlDims(kk,0);return D&&D.d<=dMax&&D.w<=22;};
     const X2=X.filter(fit),X3=X2.filter(([kk])=>{const D=xlDims(kk,0);return D&&D.w<=16&&D.d<=15;});
     pools[q.id]=A;pools[q.id+':x']=(X2.length?X2:X).concat(S.layout.fixedMix?A.map(e=>[e[0],(e[1]==null?1:e[1])*S.layout.fixedMix].concat(e.slice(2))):[]);   /* layout.fixedMix: a regular block may take Atitlan houses where a regular one does not fit (Weaver's thin terrace bands) */gaps[q.id+':x']=XL.GAPS[q.role]||[3,7];garden[q.id+':x']=garden[q.id];
     if(S.layout.levelBig&&X3.length){pools[q.id+':xs']=X3;gaps[q.id+':xs']=gaps[q.id+':x'];garden[q.id+':xs']=garden[q.id];}}
    /* only on gentle ground (layout.fixedGrade: the block's median gradient, 0.45): a fixed house 13-16 m deep on Weaver's
       40-degree flanks falls 12-16 m, past the stance's drop, and its block stood near empty (2026-12-09) */
    const grade=bGrade;
    const gMax=S.layout.fixedGrade==null?.45:S.layout.fixedGrade;
    /* fb under 1: the regular blocks by area, a share fb of the eligible blocks' ground, taken in seeded order, each block only
       where it brings the share nearer (a town of few blocks, old Thalaba's, jumped 15-51 % on a per-block coin, 2026-12-09) */
    /* and only a block deep enough for a regular house on each side (layout.fixedMinD, 0 by default): Weaver's 24-27 m terrace bands
       held a regular house on one side only, one every 30 m, a wide street through the grass (2026-12-09); an Atitlan row packs them */
    const depth=b=>{const xs=b.poly.map(p=>p[0]),zs=b.poly.map(p=>p[1]);return Math.min(Math.max(...xs)-Math.min(...xs),Math.max(...zs)-Math.min(...zs));};
    const ok=blocks.filter(b=>pools[b.quarter+':x']&&grade(b)<gMax&&depth(b)>=(S.layout.fixedMinD||0)&&!(S.layout.fixedSkip||[]).includes(b.quarter));
    /* weighed by the houses each block holds once the census has cut the town (a probe run with no regular block: area alone
       missed, the census keeps only the blocks nearest the landing; Romantik-Kazam drew 0 %) */
    if(fb>=1)for(const b of ok)b.kind=b.quarter+(S.layout.levelBig&&grade(b)>.26&&pools[b.quarter+':xs']?':xs':':x');
    else if(XL._probing!==key&&XL._bcount[key]){
     const cnt=XL._bcount[key],ar=b=>cnt[b.id]==null?0:cnt[b.id];
     const tot=ok.reduce((s,b)=>s+ar(b),0)||1;let got=0;
     const ord=S.layout.levelBig?ok.map(b=>[grade(b),b]).sort((p,q)=>p[0]-q[0]):ok.map(b=>[KMODHOUSE.u(XMODCITY.lotSeed(0,key+':'+b.id),'xl.fixedblock',0),b]).sort((p,q)=>p[0]-q[0]);
     for(const[gb,b]of ord){const n=(got+ar(b))/tot;if(Math.abs(n-fb)<Math.abs(got/tot-fb)){b.kind=b.quarter+(S.layout.levelBig&&gb>.26&&pools[b.quarter+':xs']?':xs':':x');got+=ar(b);}}}}
   for(const q in pools)small[q]=pools[q].filter(([kk])=>{const D=xlDims(kk,0);return D&&D.w<=20&&D.d<=20;});
   T.courts=KCITY.strategies['frontage-courts'].run(blocks,Object.assign({},XL.COURTS,S.layout.atitlan&&XL.ATL?XL.ATL_COURTS:{},{seed:T.seed,focus:L.P(main,xlShoreZ(key,main)),pools,small,gaps,garden}));
   /* the census: each quarter kept to its households, the farthest from the landing let go first */
   const byQ={},blockQ={};for(const b of blocks)blockQ[b.id]=b.quarter;
   for(const lot of k.plan().lots){if(lot.died!=null||lot.civic||!lot.court)continue;const q=blockQ[lot.court];(byQ[q]=byQ[q]||[]).push(lot);}
   T.quarterTarget=tq;
   /* block by block (the owner, 2026-12-08, "denser"): a quarter's blocks nearest the landing kept whole, the farthest emptied, the
      last one kept thinned from its far side; one by one over the whole quarter left every block half empty */
   const bD={};for(const b of blocks){const c=xlPolyC(b.poly);bD[b.id]=Math.hypot(c[0]+L.o[0]-main,c[1]+L.o[1])+(Lay.levelBig?bGrade(b)*280:0);}
   for(const q in byQ){const list=byQ[q].map(l=>({l,b:bD[l.court],d:Math.hypot(l.x+L.o[0]-main,l.z+L.o[1])})).sort((a,b)=>a.b-b.b||a.d-b.d||a.l.id-b.l.id);
    list.slice(tq[q]==null?list.length:tq[q]).forEach(e=>{e.l.died=13;e.l.why='let go: the quarter is full (the tune\'s households)';});
    /* layout.remnant: the last block kept, thinned to fewer houses than this, let go whole (a house or five standing alone in an
       emptied block: Weaver's, 2026-12-09) */
    const rem=S.layout.remnant||0,kept=list.filter(e=>e.l.died==null);if(rem&&kept.length){const lb=kept[kept.length-1].l.court,inB=kept.filter(e=>e.l.court===lb),all=list.filter(e=>e.l.court===lb);
     if(inB.length<all.length&&inB.length<rem)inB.forEach(e=>{e.l.died=13;e.l.why='let go: the last few of an emptied block';});}}
   if(!(S.layout.atitlan&&XL.ATL))xlTurn(T.seed,k,C.tune);}}];}
/* THE TURN (the owner, 2026-12-08: "more chaotic"): every court house turned off its street's square by up to XL.TURN radians (a
   seeded draw by its lot id, KRAND), kept only where the turned box still clears every standing footprint (core/city's exact
   overlap, SL.pen, with XL.TURN_GAP between) and every street (SL.streetHit); else half the turn, else square. Its plot turns with it */
XL.TURN=.14;XL.TURN_GAP=.3;XL.ROW_REACH=14;XL.GAP_MAX=50;XL.TRACK_W=2.4;
function xlTurn(seed,k,tune){const SL=k.SL,live=k.plan().lots.filter(l=>l.died==null&&l.bo),I=(k.KSPACE||KSPACE).create({cell:40});
 live.forEach(l=>I.insert(l,l.bo.c[0],l.bo.c[1],Math.hypot(l.bo.hw,l.bo.hd)));
 const box=(l,ry)=>{const f=[Math.sin(ry),Math.cos(ry)],u=[f[1],-f[0]];return{c:l.bo.c,u,v:[-u[1],u[0]],hw:l.bo.hw,hd:l.bo.hd};};
 const clear=(l,o)=>{if(tune.exact&&SL.streetHit(o))return false;const g={c:o.c,u:o.u,v:o.v,hw:o.hw+XL.TURN_GAP,hd:o.hd+XL.TURN_GAP};
   return !I.query(o.c[0],o.c[1],Math.hypot(o.hw,o.hd)+30).some(m=>m!==l&&SL.pen(g,{c:m.bo.c,u:m.bo.u,v:m.bo.v||[-m.bo.u[1],m.bo.u[0]],hw:m.bo.hw,hd:m.bo.hd})>0);};
 for(const l of live){if(!l.court||l.civic)continue;const a=(KRAND.unit(KRAND.hash(seed,7717,l.id))*2-1)*XL.TURN;
  for(const s of [1,.5]){const ry=l.ry+a*s,o=box(l,ry);if(!clear(l,o))continue;
   l.ry=ry;l.bo.u=o.u;if(l.bo.v)l.bo.v=o.v;l.turn=+(a*s).toFixed(3);
   if(l.lot&&l.lot.u){const r=[l.lot.c[0]-o.c[0],l.lot.c[1]-o.c[1]],ca=Math.cos(a*s),sa=Math.sin(a*s);l.lot.c=[o.c[0]+r[0]*ca+r[1]*sa,o.c[1]-r[0]*sa+r[1]*ca];l.lot.u=o.u;if(l.lot.v)l.lot.v=o.v;}
   break;}}}
function xlPolyC(P){let sx=0,sz=0;for(const p of P){sx+=p[0];sz+=p[1];}return[sx/P.length,sz/P.length];}

// ---------------------------------------------------------------- the benches' fields (records): the bench behind its houses, cut at the stairs
// a field's crop: from kits/crops (CROPS, sealed in gen/89zc-crops-bundle.js) when the spec names a bucket (Dalsimar's dye
// plants: layout.fields.bucket 'dye'): a seeded pick among the bucket's field plants the Vale grows by rain, its colour the crop's; else
// the terraces' grain (vale rice, a third amaranth). {crop, colour, bucket}
XL.GRAIN_COLOUR={'vale-rice':'green','amaranth':'red'};
function xlCrop(key,bench,i){const F=XL.SPECS[key].layout.fields||{};
 if(F.crop)return{crop:F.crop,colour:F.colour||'green',bucket:typeof CROPS!=='undefined'&&CROPS.BY_ID[F.crop]?CROPS.BY_ID[F.crop].bucket:null};   /* a named crop: the orchards' */
 if(F.bucket&&typeof CROPS!=='undefined'){   /* the bucket's own plants grown by rain in fields (no tree or lichen, nothing whose first use is another bucket's) */
  const Q=CROPS.forBiome(F.biome||'xanadu').filter(r=>r.crop.bucket===F.bucket&&r.how==='rain'&&r.crop.form!=='tree'&&!/lichen/.test(r.crop.id))   /* a lichen is gathered off rock, not sown */.sort((a,b)=>a.crop.id<b.crop.id?-1:1);
  if(Q.length){const r=Q[KRAND.hash(XL.seed(key),bench,i)%Q.length];return{crop:r.crop.id,colour:r.crop.colour||'green',bucket:F.bucket};}}
 const c=KRAND.hash(XL.seed(key),bench,i)%3===0?'amaranth':'vale-rice';return{crop:c,colour:XL.GRAIN_COLOUR[c],bucket:'grain'};}
// the bench's works (the spec's works at 'bench' but the wayside shrines: Hani-Dyū's apiaries, Phlōting-Hēr's rearing houses): a row on
// each bench behind its houses, spread over the benches in turn, clear of the stairs; [key, x, d, bench]
function xlBenchWorks(key){const S=XL.SPECS[key],G=xlGeo(key),Lay=S.layout,out=[],cur=G.benches.map(B=>B.x0+16);let bi=0;
 for(const w of S.works){if(w.at!=='bench'||w.key==='xa_wayside_shrine')continue;const D=xlDims(w.key,0);if(!D)continue;
  for(let i=0;i<w.n;i++){for(let t=0;t<G.benches.length;t++){const B=G.benches[(bi+t)%G.benches.length];let x=cur[B.i];
    while(Lay.stairs.some(sx=>Math.abs(x+D.w/2-sx)<D.w/2+8))x+=6;
    if(x+D.w>B.x1-10)continue;out.push([w.key,x+D.w/2,B.d0+46+D.d/2,B.i]);cur[B.i]=x+D.w+6;bi=(B.i+1)%G.benches.length;break;}}}
 return out;}
// the depth behind a bench's houses its works take (the fields start behind them)
function xlBenchBack(key,B){let m=0;for(const w of xlBenchWorks(key))if(w[3]===B.i){const D=xlDims(w[0],0);m=Math.max(m,D?D.d:0);}return m?m+12:0;}
function xlFields(key){const S=XL.SPECS[key],G=xlGeo(key),Lay=S.layout,FS=Lay.fields||{},out=[];
 for(const B of G.benches){const E=[B.x0+4].concat(Lay.stairs.filter(x=>x>B.x0+30&&x<B.x1-30),[B.x1-4]);
  for(let i=0;i<E.length-1;i++){const x0=E[i]+8,x1=E[i+1]-8,dA=B.d0+42+xlBenchBack(key,B),dB=B.d1-3;   /* 8 m clear of a stair's middle */if(x1-x0<20||dB-dA<10)continue;const P=[];
   for(let x=x0;x<=x1+.1;x+=(x1-x0)/Math.max(2,Math.ceil((x1-x0)/30)))P.push(xlAt(key,x,dA));
   for(let x=x1;x>=x0-.1;x-=(x1-x0)/Math.max(2,Math.ceil((x1-x0)/30)))P.push(xlAt(key,x,dB));
   const F=Object.assign({id:'field-'+B.i+'-'+i,bench:B.i,y:B.y,poly:P,x0,x1,dA,dB},xlCrop(key,B.i,i));
   /* an orchard (layout.fields.orchard: the cacao groves, the mulberry plots): the field tiled with the kit's orchard plots */
   if(FS.orchard){F.plots=[];for(let x=x0+17;x+16<=x1;x+=35)for(let d=dA+14;d+13<=dB;d+=28)F.plots.push([x,d]);}
   out.push(F);}}
 return out;}

// ---------------------------------------------------------------- the boats: the dugouts drawn up and out fishing, the launches and the barge at the quay
function xlBoats(key,T){const S=XL.SPECS[key],c=S.craft,B={moored:[],out:[]},st=KRAND.stream(KRAND.child(T.seed,'boats')),zs=x=>xlShoreZ(key,x);
 const quay=T.civic.find(l=>l.key==='xa_quay'),ghat=T.civic.find(l=>l.key==='xa_ghat'),qx=quay?quay.x+T.L.o[0]:-36,gx=ghat?ghat.x+T.L.o[0]:0;
 // the launches and the barge moored off the quay's face
 const deep=(x,z0)=>{let z=z0;while(xlH(key,x,z)>-.9&&z<z0+200)z+=2;return z;};   /* out from the quay's face to 0.9 m of water */
 for(let i=0;i<c.launches;i++){const x=qx-10+i*9;B.moored.push({id:'launch:'+i,key:'xa_launch',v:1,x,z:deep(x,zs(x)+12),ry:Math.PI/2,beached:false});}
 for(let i=0;i<c.barges;i++){const x=qx+12+i*16;B.moored.push({id:'barge:'+i,key:'xa_lake_barge',v:1,x,z:deep(x,zs(x)+14)+4,ry:Math.PI/2,beached:false});}
 /* the market boat of the town's round (XAN_TUNE T.rounds; 89zn XL_DAYS), its berth past the town's own barges: 90s draws it
    on the town's market day only. Its own field, so the craft the spec asks (xl-boats) stay the town's */
 if(typeof XL_DAYS!=='undefined'&&XL_DAYS.ROUND[key]){const x=qx+12+c.barges*16+4;B.round={id:'barge:round',key:'xa_lake_barge',v:1,x,z:deep(x,zs(x)+14)+4,ry:Math.PI/2,beached:false,round:XL_DAYS.ROUND[key].id};}
 // half the dugouts drawn up: on the ghat's lower steps and along the beach east/west of the racks, bows to the lake
 const beachZ=(x,z0)=>{if(!S.layout.own)return z0;let z=z0;
  for(let it=0;it<40&&xlH(key,x,z)<=-1.1;it++)z-=1.2;
  for(let it=0;it<40&&xlH(key,x,z)>=1.6;it++)z+=1.2;
  return z;};
 const ashore=Math.floor(c.dugouts/2),onGhat=Math.min(6,ashore);
 for(let i=0;i<onGhat;i++){const x=gx-8.5+i*3.4;B.moored.push({id:'dugout:ghat:'+i,key:'xa_dugout',v:2,x,z:beachZ(x,zs(x)-.6+(i%2)*.8),ry:(st.next()-.5)*.2,beached:true,ghat:true});}
 const racksE=T.civic.filter(l=>l.key==='xa_boatshed'||l.key==='xa_fish_racks').reduce((m,l)=>Math.max(m,l.x+T.L.o[0]+l.w/2),40)+8;
 const maxX=S.layout.own?S.layout.half+70:1e9,spanB=Math.max(40,maxX-Math.min(racksE,maxX-40));
 for(let i=0;i<ashore-onGhat;i++){
  const x=S.layout.own?(-S.layout.half+24+((i*11.5)%(2*S.layout.half-48))):racksE+i*3.6;
  B.moored.push({id:'dugout:beach:'+i,key:'xa_dugout',v:2,x,z:beachZ(x,zs(x)+.4),ry:(st.next()-.5)*.25,beached:true});}
 // the rest out on the near grounds: 150 m to 1.6 km out, each drifting on a small circle, none within 50 m of another
 let n=0,tries=0;const want=c.dugouts-ashore;while(n<want&&tries<6000){tries++;const x=-1600+st.next()*3200,z=zs(x)+150+st.next()*1450,h=xlH(key,x,z);
  if(h>-4)continue;if(B.out.some(o=>Math.hypot(o.x-x,o.z-z)<50))continue;
  B.out.push({id:'dugout:out:'+n,key:'xa_dugout',v:1,x,z,ry:st.next()*Math.PI*2,r:4+st.next()*12,w:(st.next()<.5?-1:1)*(.004+st.next()*.01)});n++;}
 return B;}

// ---------------------------------------------------------------- run a town
var XL_TOWN=null,XL_ERR=null;
/* a modular lot's house (MC3): XMODCITY.lotPick on the lot's id with the town's options, written into the record so the page and
   Godot draw one house. The options: the poor's small lot; the frame (a harbour quarter's shore row of poor houses the ghat, a boat
   store under the home; the other poor the row; the middling row or block by the lot's own draw; the rich their own menu); the
   town's trade's yard (XMODCITY.LAKE_TRADE) on XL.TRADE_SHARE of the poor and middling. The menu (kits/xanadu/mod-menu.json, as
   XA_MOD_MENU) gives the entry: gkey <key>~<tag> with v, or the plain entry (approx) when the menu does not list the options.
   P.hid is the house id the sim keys on ('lk.<town>/<lot>'); P.gkey and P.v are what Godot's pack holds */
XL.MOD_MENU=typeof XA_MOD_MENU!=='undefined'?XA_MOD_MENU:null;
/* the Orders' temples round Erehwon's lake (PLAN-MODULAR-CITIES.md section 2.7; the owner, 2026-12-07: one temple of each Order a
   lake, scattered among its towns): one list for the twenty (XAN_TUNE.lake, Phēr apart: its own build), XMODCITY.lakeTemples by
   the towns' bearings, the affinities the plan proposes (Viridian Thought the tea terraces, the White Lily the baths, the Azure
   Dream the fish market), the tier by the town's people. XL.temple(key): the town's entry {id, town, order, tier, seed}, or null */
XL.TEMPLE_AFFINITY={green:['tea-terraces'],white:['hot-bath'],blue:['fish-market','net','mouth']};
XL.temples=()=>{if(XL._temples)return XL._temples;
 const towns=XAN_TUNE.lake.filter(r=>r.key!=='pher').map(r=>({key:r.key,brg:r.brg,people:r.people}));
 return XL._temples=XMODCITY.lakeTemples(towns,{lake:'lk',world:0,affinity:XL.TEMPLE_AFFINITY});};
XL.temple=key=>XL.temples().find(t=>t.town===key)||null;
XL.TEMPLE_KEY={temple:'xa_temple_town',chapel:'xa_temple_chapel'};
XL.modOpts=(key,P,block)=>{const KMH=KMODHOUSE,s=XMODCITY.lotSeed(0,P.id),w=P.wealth,S=XL.SPECS[key],o={};
 if(w==='poor'){o.small=true;const q=S.quarters.find(q=>q.id===P.quarter);o.frame=q&&q.role==='harbour'&&block&&block.j===0?'ghat':'block';}
 /* the lake towns' lots stand apart (core/city's gaps, 3 to 7 m), so no party-walled frame (row, arcade, rowend: a row's blind
    sides stood bare on a detached lot, the RTX shots 2026-12-08): the block, or the middling's ell */
 else if(w==='middle')o.frame=KMH.u(s,'xl.frame',0)<.5?'ell':'block';
 const tr=XMODCITY.LAKE_TRADE[key];if(tr&&w!=='rich'&&KMH.u(s,'xl.trade',0)<XL.TRADE_SHARE)o.trade=tr;
 /* a ghat house of a trade the menu has no ghat entry for (the dyers', the farmers') is a boatman's: the boat store, no yard
    (the block-wise census, 2026-12-08, keeps more of the harbour's shore row) */
 const M=XL.MOD_MENU;if(o.frame==='ghat'&&o.trade&&M&&M.options&&!(M.options['xa_mod_'+w]||[]).some(e=>XMODCITY.menuTag(e)===XMODCITY.menuTag(o)))delete o.trade;
 return o;};
function xlModLot(key,P,block){const o=XL.modOpts(key,P,block);
 const pick=XMODCITY.lotPick({id:P.id,cls:P.wealth},Object.assign({world:0,fixedShare:0,menu:XL.MOD_MENU==null?24:XL.MOD_MENU},o));
 P.v=pick.v;P.o=Object.assign({},pick.opts,{y:P.o.y});P.gkey=pick.gkey;P.approx=!!pick.approx;P.hid='lk.'+key+'/'+String(P.id).slice(key.length+1);
 P.trade=pick.opts.trade||null;P.frame=pick.opts.frame||null;return P;}
/* the Atitlan houses as laid (kits/xanadu/ATITLAN.md steps 3-4): each turned so its front (+z) faces downhill, its street floor (the
   piece's origin, P.o.y) the uphill ground at its back, its slope form the largest whose drop the lot's drop across its depth
   reaches (DROPS.<wealth>.<form>.take); its frame 'row' where a house abuts its east side (local +x), else 'end' (the open side);
   gkey <def>~<frame>[+<form>], v from the lot's seed over the entry's n. P.base is where its walls stop: a lot dropping past the
   last form's reach stands on a plinth below that (godot/xsphere/xs_lake_plinths.gd) */
function xlGridH(key,x,z){const c=10,x0=Math.floor(x/c)*c,z0=Math.floor(z/c)*c,tx=(x-x0)/c,tz=(z-z0)/c;
 const h00=xlH(key,x0,z0),h10=xlH(key,x0+c,z0),h01=xlH(key,x0,z0+c),h11=xlH(key,x0+c,z0+c);
 return(h00*(1-tx)+h10*tx)*(1-tz)+(h01*(1-tx)+h11*tx)*tz;}
function xlSurfMax(key,x,z,ry,xs,zs){const fx=Math.sin(ry),fz=Math.cos(ry),rx=Math.cos(ry),rz=-Math.sin(ry);let hi=-1e9;
 for(const lx of xs)for(const lz of zs){const qx=x+rx*lx+fx*lz,qz=z+rz*lx+fz*lz,g=Math.max(xlH(key,qx,qz),xlGridH(key,qx,qz));if(g>hi)hi=g;}
 return hi;}
function xlAtlLots(key,place){const A=XL.ATL;if(!A)return;const L=place.filter(P=>P.kind==='house'&&/^xa_atl_/.test(P.key));if(!L.length)return;
 const h=(x,z)=>xlH(key,x,z),M=XL.MOD_MENU,on=n=>Math.max(1,n|0),chkDoor=!!(XL.SPECS[key]&&XL.SPECS[key].layout.slopeHouses);
 const edge=(P,s)=>{const f=[Math.sin(P.ry),Math.cos(P.ry)],r=[Math.cos(P.ry),-Math.sin(P.ry)],v=[];
  for(const a of[-.4,0,.4])v.push(h(P.x+f[0]*s*P.d/2+r[0]*a*P.w,P.z+f[1]*s*P.d/2+r[1]*a*P.w));return v;};
 for(const P of L){let F=edge(P,1),B=edge(P,-1);const mean=a=>a.reduce((s,v)=>s+v,0)/a.length;
  if(mean(F)>mean(B)){P.ry+=Math.PI;[F,B]=[B,F];}
  const fMax=chkDoor?xlSurfMax(key,P.x,P.z,P.ry,[-P.w*.42,0,P.w*.42],[P.d/2-1.1,P.d/2-.3,P.d/2+.6]):-1e9;
  const y=chkDoor?Math.max(Math.max(...B),fMax+.08):Math.max(...B),drop=Math.max(0,y-Math.min(...F)),D=A.DROPS[P.wealth]||A.DROPS.poor;
  let form='flat';for(const f in D){if(drop<D[f].take[0]||D[f].drop<D[form].drop)continue;
   if(chkDoor&&f!=='cellar'&&f!=='flat'){const pl=D[f].plinth==null?.22:D[f].plinth;if(y-D[f].drop+pl<fMax+.16)continue;}
   form=f;}
  P.o.y=+y.toFixed(3);P.drop=+drop.toFixed(2);P.form=form;P.base=+(y-D[form].drop).toFixed(3);}
 const allB=place.filter(Q=>!Q.water&&Q.kind!=='stall'&&Q.o&&Q.o.y!=null);
 const hasSideNb=(P,sd)=>{const r=[Math.cos(P.ry),-Math.sin(P.ry)],f=[Math.sin(P.ry),Math.cos(P.ry)];
  return allB.some(Q=>{if(Q===P)return false;
   const du=((Q.x-P.x)*r[0]+(Q.z-P.z)*r[1])*sd;if(du<=0)return false;
   const c=Math.abs(Math.cos(Q.ry-P.ry)),sn=Math.abs(Math.sin(Q.ry-P.ry));
   const qw=Q.w*c+Q.d*sn,qd=Q.d*c+Q.w*sn;if(du-(P.w+qw)/2>2.2)return false;
   const dv=Math.abs((Q.x-P.x)*f[0]+(Q.z-P.z)*f[1]);if((P.d+qd)/2-dv<3.0)return false;
   return Q.o.y>=P.o.y-2.5;});};
 /* shared lake mural pool (naturalistic lake life + Kubla Khan themes + lake geometric) paired with each town's spec.murals */
 const sp=XL.SPECS[key],tMur=(sp&&sp.murals)||[];
 const mWeights=[];for(const tm of tMur)mWeights.push([tm,9]);
 mWeights.push(['pleasure-dome',3],['sacred-alph',3],['volcano-lake',3],['flora-vine',3],['grain-sun',3],['herons-lotus',3],['stepped-fret',2],['kaleido-star',2]);
 const mTot=mWeights.reduce((a,e)=>a+e[1],0);
 for(const P of L){const nbW=hasSideNb(P,-1),nbE=hasSideNb(P,1);
  P.frame=nbW&&nbE?'row':nbW?'end':nbE?'endw':'free';const tag=P.frame+(P.form==='flat'?'':'+'+P.form);
  const ent=M&&M.options&&(M.options[P.key]||[]).find(e=>XMODCITY.menuTag(e)===tag||(e.frame===P.frame&&(e.drop||'flat')===P.form));
  const n=on(ent&&ent.n!=null?ent.n:(M?M.option_n:4)),s=XMODCITY.lotSeed(0,P.id);
  P.v=Math.floor(KMODHOUSE.u(s,'xl.atl',0)*n)%n;P.gkey=P.key+'~'+tag;P.approx=!ent;P.o=Object.assign({},P.o,{frame:P.frame,drop:P.form});
  if(P.frame!=='row'){let r=KMODHOUSE.u(s,'xl.mural:'+key,0)*mTot,pick=mWeights[0][0];
   for(const e of mWeights){r-=e[1];if(r<=0){pick=e[0];break;}}
   P.mural='xatM_'+pick.replace(/-/g,'_');}
  P.hid='lk.'+key+'/'+String(P.id).slice(key.length+1);}}
/* slope-sinking non-Atitlan houses (layout.slopeHouses; Weaver, 2026-12-09): every regular Xanadu/Andean/Turkish or XMOD house
   turned so its front (+z) faces downhill, seated into the uphill bank, and stepped down its lot with its own undercroft slope form
   (cellar, one, one-tall, two, two-tall: 72-xa-helpers XA.DROPS / 88p XMOD.DROPS) instead of standing on a tall terrace podium */
XL.FIXED_DROPS={flat:0,cellar:1.5,one:3.2,'one-tall':4.4,two:6,'two-tall':7.2};
function xlSlopeHouses(key,place){const S=XL.SPECS[key];if(!S||!S.layout.slopeHouses)return;
 const L=place.filter(P=>P.kind==='house'&&!/^xa_atl_/.test(P.key)&&!P.water&&!P.ruin&&P.o&&P.o.y!=null);if(!L.length)return;
 const h=(x,z)=>xlH(key,x,z),M=XL.MOD_MENU,on=n=>Math.max(1,n|0);
 const edge=(P,s)=>{const f=[Math.sin(P.ry),Math.cos(P.ry)],r=[Math.cos(P.ry),-Math.sin(P.ry)],v=[];
  for(const a of[-.4,0,.4])v.push(h(P.x+f[0]*s*P.d/2+r[0]*a*P.w,P.z+f[1]*s*P.d/2+r[1]*a*P.w));return v;};
 for(const P of L){let F=edge(P,1),B=edge(P,-1);const mean=a=>a.reduce((s,v)=>s+v,0)/a.length;
  if(mean(F)>mean(B)){P.ry+=Math.PI;[F,B]=[B,F];if(P.bo&&P.bo.u)P.bo.u=[-P.bo.u[0],-P.bo.u[1]];}
  const gC=h(P.x,P.z),lo=Math.min(gC,...F,...B),isAnd=/andean|_palopo$/.test(P.key);
  const fDoorMax=xlSurfMax(key,P.x,P.z,P.ry,isAnd?[-2.2,0,2.2,3.8]:[-2.2,0,2.2],[P.d/2-1.0,P.d/2-.2,P.d/2+.8]);
  const y=Math.max(fDoorMax+.22,gC-1.5,lo,Math.min(Math.max(...B),Math.max(lo+8.6,gC+2.4)));
  const dropMin=Math.max(0,y-Math.min(...F)),dropDoor=Math.max(0,y-fDoorMax+.08);
  const isMod=/^xa_mod_/.test(P.key),wCls=P.wealth?P.wealth:'poor',T=isMod&&typeof XMOD!=='undefined'&&XMOD.takes?XMOD.takes(wCls):null;
  let form='flat',fDrop=0;
  if(T){for(const fk in T){const td=T[fk].drop;if(fk==='cellar'?dropMin>=T[fk].take[0]:(dropDoor>=td&&dropMin>=T[fk].take[0]))if(td>=fDrop){form=fk;fDrop=td;}}}
  else{for(const fk in XL.FIXED_DROPS){const fd=XL.FIXED_DROPS[fk];if(fk==='cellar'?dropMin>=fd:dropDoor>=fd)if(fd>=fDrop){form=fk;fDrop=fd;}}}
  P.o.y=+y.toFixed(3);P.drop=+dropMin.toFixed(2);P.form=form;P.base=+(y-fDrop).toFixed(3);
  if(isMod){const op=Object.assign({},P.o,form==='flat'?{}:{drop:form});delete op.frame;delete op.trade;
   const tag=XMODCITY.menuTag(op),ent=M&&M.options?(M.options[P.key]||[]).find(e=>XMODCITY.menuTag(e)===tag):null;
   if(ent&&tag){const n=on(ent.n==null?(M.option_n==null?4:M.option_n):ent.n),s=XMODCITY.lotSeed(0,P.id);
    P.v=Math.floor(KMODHOUSE.u(s,'xl.slope',0)*n)%n;P.gkey=P.key+'~'+tag;P.approx=false;P.o=Object.assign({v:P.v,y:P.o.y},op.small?{small:true}:{},form==='flat'?{}:{drop:form});}
   else if(form!=='flat'){P.base=P.o.y;P.form='flat';}}
  else{if(form!=='flat'){const ent=M&&M.options?(M.options[P.key]||[]).find(e=>e.drop===form):null;
    if(ent){const n=on(ent.n==null?4:ent.n);P.v=(P.v|0)%n;P.gkey=P.key+'~'+form;P.o=Object.assign({},P.o,{v:P.v,drop:form});}
    else{P.base=P.o.y;P.form='flat';}}
   else P.gkey=P.key;}}}
/* a regular house on an own-ground town's slope (layout.own; the owner, 2026-12-09: "keep shrinking" the podiums) is cut into the
   hill: its floor lowered from the uphill corner by XL.CUT of its drop (at most XL.CUT_MAX m), its back sunk into the slope as a
   hillside house's is, so the plinth under its downhill side stands that much lower. P.cut records it */
XL.CUT=.35;XL.CUT_MAX=2.4;XL._bcount={};XL._probing=null;
function xlCutLots(key,place){const S=XL.SPECS[key],C=S&&S.layout.cut;if(!S||!S.layout.own)return;
 for(const P of place){const wk=C&&C.works&&(P.kind==='work'||P.kind==='civic');
  if((P.kind!=='house'&&!wk)||/^xa_atl_/.test(P.key)||P.base!=null||P.water||P.ruin||!P.o||P.o.y==null||!(P.drop>0))continue;
  /* a piece whose stance already fell back to center ground has drop 0 (already half-sunk); a low cottage (h <= 7) or work caps its cut so its uphill eave stays clear */
  const hCap=wk?3.2:(P.h!=null&&P.h<=7?3.4:(C&&C.max!=null?C.max:XL.CUT_MAX)),kUse=wk?.45:(P.h!=null&&P.h<=7?.55:(C&&C.k!=null?C.k:XL.CUT));
  let c=+Math.min(hCap,P.drop*kUse).toFixed(2);   /* layout.cut {k, max, works}: a town's own (Weaver's steep flanks, 2026-12-09) */
  if(wk&&P.o.y-c<1.8)c=+Math.max(0,P.o.y-1.8).toFixed(2);
  if(c<.2)continue;P.o.y=+(P.o.y-c).toFixed(3);P.drop=+Math.max(.3,P.drop-c).toFixed(2);P.cut=c;}}
/* TERRACES (layout.terrace {gap, ry, lat, works}; the owner, 2026-12-09, "terrace them" rather than a wedge a house): a town's regular
   houses (and inline slope/shore works when O.works is set) on the slope that stand side by side along their row or stair form one
   ordered chain, each turned to its canonical downhill yaw P.pry (+v downhill, +u left-to-right along the run) so upper-row and
   lower-row houses alike align along their retaining wall and meet at shared joints in Godot (godot/xsphere/xs_lake_plinths.gd).
   P.pod {w, du}, P.terrace, P.tord, P.pry; T.terraces [{id, n}] */
function xlTerraceLots(key,place,ways){const S=XL.SPECS[key],O=S&&S.layout.terrace;if(!O)return[];
 const gap=O.gap==null?6:O.gap,dry=O.ry==null?.12:O.ry,lat=O.lat==null?3:O.lat,wlat=Math.min(lat,3);
 const H=place.filter(P=>(P.kind==='house'||(O.works&&P.kind==='work'))&&!/^xa_atl_/.test(P.key)&&P.base==null&&P.o&&P.o.y!=null&&!P.water&&!P.ruin);
 const pry=H.map(P=>{const r=P.ry==null?0:P.ry,fx=Math.sin(r),fz=Math.cos(r);
  return xlH(key,P.x+fx*P.d*.5,P.z+fz*P.d*.5)<=xlH(key,P.x-fx*P.d*.5,P.z-fz*P.d*.5)?r:r+Math.PI;});
 const keep=H.map(P=>{const r=P.ry==null?0:P.ry,ca=Math.cos(r),sa=Math.sin(r);let lo=1e9;
  for(const sx of[-.5,.5])for(const sz of[-.5,.5])lo=Math.min(lo,xlH(key,P.x+sx*P.w*ca+sz*P.d*sa,P.z-sx*P.w*sa+sz*P.d*ca));return P.o.y-lo>.25;});
 const ax=r=>({u:[Math.cos(r),-Math.sin(r)],v:[Math.sin(r),Math.cos(r)]}),SLx=KCITY.lib.SL;
 const segD=(p,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],L2=Math.max(1e-9,dx*dx+dz*dz),t=Math.max(0,Math.min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/L2));return Math.hypot(a[0]+dx*t-p[0],a[1]+dz*t-p[1]);};
 const blocked=(iA,iB,um,vm)=>{const A=H[iA],B=H[iB],ua=ax(pry[iA]),ub=ax(pry[iB]);
  const ra=[A.x+ua.u[0]*A.w*.5,A.z+ua.u[1]*A.w*.5],lb=[B.x-ub.u[0]*B.w*.5,B.z-ub.u[1]*B.w*.5],mc=[(ra[0]+lb[0])*.5,(ra[1]+lb[1])*.5];
  if((ways||[]).some(w=>{for(let k=1;k<w.pts.length;k++)if(segD(mc,w.pts[k-1],w.pts[k])<w.w*.5+.8)return true;return false;}))return true;
  const g=Math.hypot(lb[0]-ra[0],lb[1]-ra[1]);if(g<1.2)return false;
  const br={c:mc,u:um,v:vm,hw:Math.max(.2,g*.5-.4),hd:Math.max(A.d,B.d)*.5+1.5};
  return place.some(Q=>Q!==A&&Q!==B&&!Q.water&&Q.kind!=='stall'&&Q.bo&&SLx.pen(br,{c:Q.bo.c,u:Q.bo.u,v:[-Q.bo.u[1],Q.bo.u[0]],hw:Q.bo.hw-.1,hd:Q.bo.hd-.1})>0);};
 const L=H.map(()=>null),Rt=H.map(()=>null);
 for(let i=0;i<H.length;i++){if(!keep[i])continue;const A=H[i],a=ax(pry[i]);
  for(let j=0;j<H.length;j++){if(j===i||!keep[j])continue;const B=H[j];let dr=Math.abs(pry[i]-pry[j])%(2*Math.PI);if(Math.min(dr,2*Math.PI-dr)>dry)continue;
   const b=ax(pry[j]),um=[(a.u[0]+b.u[0])*.5,(a.u[1]+b.u[1])*.5],vm=[(a.v[0]+b.v[0])*.5,(a.v[1]+b.v[1])*.5],ul=Math.max(1e-9,Math.hypot(um[0],um[1]));
   um[0]/=ul;um[1]/=ul;vm[0]/=ul;vm[1]/=ul;
   const dx=B.x-A.x,dz=B.z-A.z,du=dx*um[0]+dz*um[1],dv=dx*vm[0]+dz*vm[1],lim=(A.kind==='work'||B.kind==='work')?wlat:lat;
   const dvF=Math.abs(dv+(B.d-A.d)*.5),dvE=(A.kind==='work'||B.kind==='work')?dvF:Math.min(dvF,Math.abs(dv-(B.d-A.d)*.5));
   if(dvE>lim)continue;const g=Math.abs(du)-(A.w+B.w)*.5;if(g>gap||g<-1.5)continue;
   if(du>0?blocked(i,j,um,vm):blocked(j,i,um,vm))continue;
   const sc=Math.max(0,g)+dvE*.8;
   if(du>0){if(!Rt[i]||sc<Rt[i].s)Rt[i]={j,g:Math.max(0,g),s:sc};}else if(!L[i]||sc<L[i].s)L[i]={j,g:Math.max(0,g),s:sc};}}
 for(let i=0;i<H.length;i++){if(Rt[i]&&(!L[Rt[i].j]||L[Rt[i].j].j!==i))Rt[i]=null;if(L[i]&&(!Rt[L[i].j]||Rt[L[i].j].j!==i))L[i]=null;}
 const seen=new Uint8Array(H.length),out=[];
 for(let i=0;i<H.length;i++){if(seen[i]||!keep[i]||L[i]||!Rt[i])continue;const ch=[];
  for(let c=i;c!=null&&!seen[c];c=Rt[c]?Rt[c].j:null){seen[c]=1;ch.push(c);}if(ch.length<2)continue;const id='t'+out.length;
  ch.forEach((ci,ord)=>{const P=H[ci],l=L[ci]?L[ci].g/2:0,rt=Rt[ci]?Rt[ci].g/2:0;
   P.terrace=id;P.tord=ord;P.pry=+pry[ci].toFixed(4);P.pod={w:+(P.w+l+rt).toFixed(2),du:+((rt-l)/2).toFixed(2)};});
  out.push({id,n:ch.length});}
 H.forEach((P,i)=>{if(keep[i]&&P.pry==null)P.pry=+pry[i].toFixed(4);});
 /* the governor's court is walked: where the hill crosses the way from its gate to its door, the house stands higher, its floor at
    the highest ground of the open court (between the west wall and the office), and its terrace's front is the gate's side */
 if(O.works)for(const P of place)if(P.key==='xa_governor'&&P.o&&P.o.y!=null){
  const r=P.ry==null?0:P.ry,c=Math.cos(r),s=Math.sin(r),top=(u0,u1,v1)=>{let m=-Infinity;
   for(let u=u0;u<=u1;u+=.5)for(let v=0;v<=v1;v+=.5)m=Math.max(m,xlH(key,P.x+u*c+v*s,P.z-u*s+v*c));return m;};
  if(top(-2,2,15.5)>P.o.y+.07){P.o.y=+top(-13,6.5,12).toFixed(3);P.pry=+r.toFixed(4);}}
 /* civic landmarks on slope also get canonical downhill pry so their plinth coping/ledge faces downhill */
 if(O.works)for(const P of place)if(P.kind==='civic'&&!P.water&&!P.ruin&&P.o&&P.o.y!=null&&P.pry==null){
  const r=P.ry==null?0:P.ry,fx=Math.sin(r),fz=Math.cos(r);
  P.pry=+(xlH(key,P.x+fx*P.d*.5,P.z+fz*P.d*.5)<=xlH(key,P.x-fx*P.d*.5,P.z-fz*P.d*.5)?r:r+Math.PI).toFixed(4);}
 return out;}
/* how many separate pieces a town's streets fall into (ways touching within half their widths and 4 m): its cuts may not raise it */
function xlWayParts(ways){const pts=[],par=ways.map((_,i)=>i),f=i=>par[i]===i?i:(par[i]=f(par[i]));
 ways.forEach((w,wi)=>{for(let i=0;i<w.pts.length;i++){const a=w.pts[i],b=w.pts[Math.min(i+1,w.pts.length-1)],n=Math.max(1,Math.ceil(Math.hypot(b[0]-a[0],b[1]-a[1])/4));
  for(let k=0;k<n;k++)pts.push([a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n,wi]);}});
 const G=new Map(),C=24,key=(x,z)=>Math.floor(x/C)+','+Math.floor(z/C);for(const p of pts){const k=key(p[0],p[1]);if(!G.has(k))G.set(k,[]);G.get(k).push(p);}
 for(const p of pts){const cx=Math.floor(p[0]/C),cz=Math.floor(p[1]/C);for(let dx=-1;dx<=1;dx++)for(let dz=-1;dz<=1;dz++){const L=G.get((cx+dx)+','+(cz+dz));if(!L)continue;
  for(const q of L){if(q[2]===p[2]||f(q[2])===f(p[2]))continue;if(Math.hypot(q[0]-p[0],q[1]-p[1])<(ways[p[2]].w+ways[q[2]].w)/2+4)par[f(q[2])]=f(p[2]);}}}
 return new Set(ways.map((_,i)=>f(i))).size;}
function xlRun(key){const S=XL.SPECS[key];if(!S)throw new Error('xanadu-lake: no spec '+key);
 /* the regular blocks' probe (layout.fixedBlocks under 1): the town once with no regular block, its houses counted by block, before
    this run (a run inside a run spoiled the outer's plan) */
 if(!S.layout.branch&&S.layout.atitlan&&XL.ATL&&S.layout.fixedBlocks!=null&&S.layout.fixedBlocks<1&&!XL._bcount[key]&&XL._probing!==key){XL._probing=key;let T0;try{T0=xlRun(key);}finally{XL._probing=null;}
      const c={},pip=(q,p)=>{let o=false;for(let i=0,j=p.length-1;i<p.length;j=i++)if((p[i][1]>q[1])!==(p[j][1]>q[1])&&q[0]<(p[j][0]-p[i][0])*(q[1]-p[i][1])/(p[j][1]-p[i][1])+p[i][0])o=!o;return o;};for(const P of T0.place)if(P.kind==='house'){const B=T0.blocks.find(B=>pip([P.x,P.z],B.poly));if(B)c[B.id]=(c[B.id]||0)+1;}
      XL._bcount[key]=c;}const G=xlGeo(key),Lay=S.layout;
 const mid=[0,xlShoreZ(key,0)-(G.benches.length?G.benches[G.benches.length-1].d1:Lay.rows[Lay.rows.length-1])/2];
 const L={o:mid,h:(x,z)=>xlH(key,x+mid[0],z+mid[1]),P:(x,z)=>[x-mid[0],z-mid[1]]};
 /* the plan, run again (at most four times) with a larger share of blocks for any quarter that came out short of its
    households, the run with the least shortfall kept: deterministic, each run from the town's own seed */
 let T=null,best=null,marginQ=Object.assign({},Lay.marginQ||{});
 for(let attempt=0;attempt<(Lay.branch?1:4);attempt++){
 T={key,seed:XL.seed(key),L,civic:[],blocks:[],fields:xlFields(key),marginQ:Object.assign({},marginQ)};
 const C=KCITY.create({name:'xanadu-lake:'+key,tune:xlTune(Math.ceil(Math.max(Lay.half+260,G.stream?G.stream.x+220:0,(Lay.rows[Lay.rows.length-1]+400)))/10*10,Lay.maxSlope,Lay.atitlan&&XL.ATL?12:null),seed:T.seed,ground:{h:L.h},kit:{dims:xlDims},
  rand:'krand',index:{order:'insertion'},steps:Lay.branch?xlBranchSteps(key,T):xlSteps(key,T)});
 T.C=C;T.plan=C.run();
 const got={};for(const l of T.plan.lots){if(l.died!=null||l.civic||!l.court)continue;const b=T.blocks.find(b=>b.id===l.court);if(b)got[b.quarter]=(got[b.quarter]||0)+1;}
 let short=0;const bump=[];for(const q in T.quarterTarget){const s=T.quarterTarget[q]-(got[q]||0);if(s>0){short+=s;if(s>T.quarterTarget[q]*.05)bump.push(q);}}
 if(!best||short<best.short)best={T,short};if(!bump.length)break;
 const restQ=xlRest(S);for(const q of bump){if(restQ&&q===restQ.id){for(const q2 in T.quarterTarget)if(q2!==q&&(got[q2]||0)>=T.quarterTarget[q2])marginQ[q2]=Math.max(.7,(marginQ[q2]||1)-.2);}
  else marginQ[q]=(marginQ[q]||1)+.5;}}   /* the rest quarter short: the others take less; any other: it takes more */
 T=best.T;
 const blockQ={};for(const b of T.blocks)blockQ[b.id]=b.quarter;
 const place=[];
 for(const l of T.plan.lots){if(l.died!=null||!l.bo)continue;const q=[l.x+L.o[0],l.z+L.o[1]];
  const ruinQ=l.court&&S.quarters.some(q=>q.id===blockQ[l.court]&&q.role==='ruin'),kind=l.ruin?'ruin-civic':l.key==='xa_orchard_plot'?'orchard':l.civic?(S.works.some(w=>w.key===l.key)?'work':'civic'):ruinQ?'ruin':'house';
  const P={id:key+':'+l.id,key:l.key,v:l.v|0,x:q[0],z:q[1],ry:l.ry,w:l.w,d:l.d,h:l.h,o:{v:l.v|0,y:l.y==null?xlH(key,q[0],q[1]):l.y},kind,
   quarter:l.court?blockQ[l.court]:null,wealth:kind==='house'?XL.CLASS[l.key]||'poor':null,why:l.why||l.role||null,water:!!l.water,ruin:kind==='ruin'||kind==='ruin-civic',
   bo:{c:q,u:l.bo.u,hw:l.bo.hw,hd:l.bo.hd},drop:l.drop||0};
  if(l.order){P.order=l.order;P.o.order=l.order;P.o.seed=l.tseed;P.o.id=l.tid;}
  if(kind==='house'&&/^xa_mod_/.test(l.key))xlModLot(key,P,T.blocks.find(b=>b.id===l.court));
  place.push(P);}
 xlSlopeHouses(key,place);xlAtlLots(key,place);xlCutLots(key,place);
 // the market's stalls (opt-in extra/88e): two rows in the square's lower half facing their aisle (the hall at its head), the
 // trade from each stall's own hash
 {const D=xlDims('xa_stall',0),mk=Lay.market,sqB=Lay.branch&&Lay.branch.sq;if(D&&sqB&&S.stalls>0){
  const xs=[-22,-15.5,-9,9,15.5,22],zs=[8.5,-8.5];
  for(let r=0;r<2;r++)for(let i=0;i<xs.length&&r*xs.length+i<S.stalls;i++){const x=sqB.x+xs[i],z=sqB.z+zs[r],ry=r?0:Math.PI,v=KRAND.hash(T.seed,r,i)%4;
   place.push({id:key+':stall:'+r+':'+i,key:'xa_stall',v,x,z,ry,w:D.w,d:D.d,h:D.h,o:{v,y:xlH(key,x,z)+.05},kind:'stall',quarter:'market',wealth:null,why:'a stall of the central market and temple square',water:false,
    bo:{c:[x,z],u:[Math.cos(ry),-Math.sin(ry)],hw:D.w/2,hd:D.d/2},drop:0});}}
  else if(D&&mk&&S.stalls>0){const per=Math.ceil(S.stalls/2),dx=Math.min(9,(mk.w-16)/per);
  for(let r=0;r<2;r++)for(let i=0;i<per&&r*per+i<S.stalls;i++){const x=mk.x-(per-1)*dx/2+i*dx,d=(mk.d0==null?Lay.road+6:mk.d0)+(r?19:9),q=xlAt(key,x,d),ry=r?0:Math.PI,v=KRAND.hash(T.seed,r,i)%4;
   place.push({id:key+':stall:'+r+':'+i,key:'xa_stall',v,x:q[0],z:q[1],ry,w:D.w,d:D.d,h:D.h,o:{v,y:xlH(key,q[0],q[1])+.05},kind:'stall',quarter:'market',wealth:null,why:'a stall of the market square',water:false,
    bo:{c:q,u:[Math.cos(ry),-Math.sin(ry)],hw:D.w/2,hd:D.d/2},drop:0});}}}
 /* a contour row runs only as far as the buildings that line it (XL.ROW_REACH m from one, a point of the row past it either way):
    the census lets the farthest blocks go whole (2026-12-08), and a row on through them was a street across the grass */
 const stand=(KCITY.lib.KSPACE||KSPACE).create({cell:40});for(const p of place)if(!p.water&&p.kind!=='stall')stand.insert(p,p.x,p.z,Math.hypot(p.bo.hw,p.bo.hd));
 const lined=(x,z)=>stand.query(x,z,XL.ROW_REACH+30).some(p=>Math.hypot(p.x-x,p.z-z)-Math.hypot(p.bo.hw,p.bo.hd)<XL.ROW_REACH);
 const linedBr=(x,z)=>stand.query(x,z,46).some(p=>Math.hypot(p.x-x,p.z-z)-Math.hypot(p.bo.hw,p.bo.hd)<14.5);
 /* THE STREETS ONLY WHERE THE TOWN IS (the owner, 2026-12-09: "we shouldn't have long stretches of street with no buildings"):
    a row, a bench lane, a terrace stair and the shore road run only as far as the buildings and fields that line them (XL.ROW_REACH
    m from one), and a stretch inside one longer than XL.GAP_MAX with nothing beside it is cut out, each cut kept only if it leaves
    the town's streets as joined as they were (xlWayParts: a house is never cut off from the market) */
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l=dx*dx+dz*dz||1,u=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l));return Math.hypot(a[0]+dx*u-x,a[1]+dz*u-z);};
 const fieldAt=(x,z)=>(T.fields||[]).some(f=>f.poly&&(xlInPoly([x,z],f.poly)||f.poly.some((p,i)=>segD(x,z,p,f.poly[(i+1)%f.poly.length])<XL.ROW_REACH+6)));
 const lin=(x,z)=>lined(x,z)||fieldAt(x,z);
 const isFlankAv=tg=>/^the (west|east|southeast|southwest|lower ruins|mid-low ruins|mid ruins|mid-high ruins|upper ruins|top ruins) (harbour|amphitheatre|valley|spur|contour|midslope|upper)( avenue)?$/.test(tg)||tg==='the stream bank lane';
 const trimTag=tg=>/^row \d+( \(\d+\))?$/.test(tg)||/^the lane on bench/.test(tg)||/^the terrace stair/.test(tg)||/^the canyon lane/.test(tg)||tg==='the shore road'||tg==='the harbour strand'||/^branch /.test(tg)||isFlankAv(tg);
 const W=[],gaps=[];
 for(const w of T.plan.ways){let pts=w.pts.map(p=>[p[0]+L.o[0],p[1]+L.o[1]]);const tg=w.tag||'',isBr=/^branch /.test(tg)||isFlankAv(tg);
  if(trimTag(tg)&&!w.closed&&!isBr){
   const on=pts.map(p=>lin(p[0],p[1]));
   const a=on.indexOf(true),b=on.lastIndexOf(true);if(a<0)continue;
   pts=pts.slice(a,b+1);const on2=on.slice(a,b+1);if(pts.length<2)continue;
   const wi=W.length;let k=0;while(k<on2.length){if(on2[k]){k++;continue;}let e=k;while(e<on2.length&&!on2[e])e++;
    let len=0;for(let q=Math.max(1,k);q<=Math.min(on2.length-1,e);q++)len+=Math.hypot(pts[q][0]-pts[q-1][0],pts[q][1]-pts[q-1][1]);
    if(k>0&&e<on2.length&&len>XL.GAP_MAX)gaps.push({wi,k,e,len});k=e;}}
  W.push({cls:w.cls,w:w.w,tag:w.tag,pts,closed:w.closed,_isBr:isBr});}
 /* Prune unlined outer branch tails leaf-to-root while preserving single-component street connectivity (xlWayParts) */
 if(Lay.branch){const p0=xlWayParts(W);
  for(let i=W.length-1;i>=0;i--){const w=W[i];if(!w._isBr)continue;
   const onB=w.pts.map(p=>linedBr(p[0],p[1]));
   if(!onB.slice(1).some(Boolean)){const W2=W.filter((_,j)=>j!==i);
    if(xlWayParts(W2)<=p0){W.splice(i,1);for(const g of gaps)if(g.wi>i)g.wi--;continue;}}
   const last=onB.lastIndexOf(true);
   if(last>=1&&last+1<w.pts.length){const old=w.pts;w.pts=old.slice(0,last+1);if(xlWayParts(W)>p0)w.pts=old;}}
  W.forEach((w,wi)=>{if(!w._isBr)return;const onB=w.pts.map(p=>linedBr(p[0],p[1]));let k=0;
   while(k<onB.length){if(onB[k]){k++;continue;}let e=k;while(e<onB.length&&!onB[e])e++;
    let len=0;for(let q=Math.max(1,k);q<=Math.min(onB.length-1,e);q++)len+=Math.hypot(w.pts[q][0]-w.pts[q-1][0],w.pts[q][1]-w.pts[q-1][1]);
    if(k>0&&e<onB.length&&len>22)gaps.push({wi,k,e,len});k=e;}
   delete w._isBr;});}
 /* a stretch whose cut would split the town (a stair across the empty belt to the bench fields) stays as a footpath: XL.TRACK_W wide,
    a lane, its tag "(track)" */
 const cut=new Set(),parts=(track)=>{const out=[];W.forEach((w,wi)=>{const g=gaps.filter(g=>g.wi===wi&&(cut.has(g)||track)).sort((p,q)=>p.k-q.k);
   if(!g.length){out.push(w);return;}let s=0;for(const c of g){const pts=w.pts.slice(s,c.k+1);if(pts.length>=2)out.push(Object.assign({},w,{pts}));s=c.e-1;
    if(!cut.has(c)){const tp=w.pts.slice(c.k,c.e);if(tp.length>=2)out.push(Object.assign({},w,{pts:tp,w:Math.min(w.w,XL.TRACK_W),cls:'lane',tag:(w.tag||'')+' (track)'}));s=c.e-1;}}
   const pts=w.pts.slice(Math.max(0,s));if(pts.length>=2)out.push(Object.assign({},w,{pts}));});return out;};
 const base=xlWayParts(parts());
 for(const g of gaps.slice().sort((p,q)=>q.len-p.len)){cut.add(g);if(xlWayParts(parts())>base)cut.delete(g);}
 const ways=parts(true);
 T.terraces=xlTerraceLots(key,place,ways);
 const houses=place.filter(p=>p.kind==='house'),byQuarter={},wealth={poor:0,middle:0,rich:0};
 for(const q of S.quarters)byQuarter[q.id]=[0,T.quarterTarget?T.quarterTarget[q.id]:0];
 for(const h of houses){if(byQuarter[h.quarter])byQuarter[h.quarter][0]++;wealth[h.wealth]++;}
 for(const h of place)if(h.kind==='ruin'&&byQuarter[h.quarter])byQuarter[h.quarter][0]++;
 const tune=XL.tune(key);
 XL_TOWN={key,name:tune?tune.name:key,spec:S,geo:G,L,place,ways,fields:T.fields,terraces:T.terraces||[],blocks:T.blocks.map(b=>({id:b.id,quarter:b.quarter,poly:b.poly.map(p=>[p[0]+L.o[0],p[1]+L.o[1]])})),
  greens:(T.plan.greens||[]).map(g=>({kind:g.kind,district:g.district,poly:g.poly.map(p=>[p[0]+L.o[0],p[1]+L.o[1]])})),
  census:{target:XL.households(key),people:tune?tune.people:null,houses:houses.length,byQuarter,wealth,andean:houses.filter(h=>/andean/.test(h.key)).length,hh:XL.HH,peopleHoused:+(houses.length*XL.HH).toFixed(1),
   ruins:place.filter(p=>p.kind==='ruin').length}};
 XL_TOWN.temple=XL.temple(key)&&Object.assign({},XL.temple(key),T.templeTier?{drawn:T.templeTier}:{});XL_TOWN.templeMissed=T.templeMissed||null;
 XL_TOWN.boats=xlBoats(key,T);
 return XL_TOWN;}

// ---------------------------------------------------------------- the flora's mask (the Vale of Xanadu biome on Xanadu's page)
// From the plan's records, never from pixels: the stream's ravine wooded (1), the slope's grass between the houses (.4), the
// wall above the benches (.55), the beach bare (.04); a yard in a block (.05); never in the lake, on a way, on a field or in
// a building's footprint (core/space's indexes of the records)
// the distance across from the stream's line at (x, z) (1e9 for a town with no stream)
const xlStreamD=(key,G,x,z)=>G.stream?Math.abs(x-xlStreamXd(G,xlShoreZ(key,x)-z)):1e9;
function xlInPoly(p,P){let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if(((a[1]>p[1])!==(b[1]>p[1]))&&(p[0]<(b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0]))c=!c;}return c;}
function xlBioMask(T){const S=KCITY.lib.KSPACE,B=S.create({cell:40}),W=S.create({cell:60}),K=S.create({cell:120}),key=T.key,G=T.geo;
 for(const p of T.place)B.insert(p,p.x,p.z,Math.hypot(p.bo.hw,p.bo.hd)+1.5);
 for(const w of T.ways)for(let i=1;i<w.pts.length;i++){const a=w.pts[i-1],b=w.pts[i];W.insert({a,b,r:w.w/2+1.5},(a[0]+b[0])/2,(a[1]+b[1])/2,Math.hypot(b[0]-a[0],b[1]-a[1])/2+w.w);}
 for(const P of T.blocks.map(b=>({P:b.poly,yard:true})).concat(T.fields.map(f=>({P:f.poly,field:true})))){const xs=P.P.map(q=>q[0]),zs=P.P.map(q=>q[1]);
  K.insert(P,(Math.min(...xs)+Math.max(...xs))/2,(Math.min(...zs)+Math.max(...zs))/2,Math.hypot(Math.max(...xs)-Math.min(...xs),Math.max(...zs)-Math.min(...zs))/2);}
 return function(x,z){if(xlH(key,x,z)<.8)return 0;
  for(const q of W.query(x,z,1)){const dx=q.b[0]-q.a[0],dz=q.b[1]-q.a[1],L2=Math.max(1e-9,dx*dx+dz*dz);let t=((x-q.a[0])*dx+(z-q.a[1])*dz)/L2;t=t<0?0:t>1?1:t;if(Math.hypot(q.a[0]+dx*t-x,q.a[1]+dz*t-z)<q.r)return 0;}
  for(const p of B.query(x,z,1))if(Math.abs((x-p.x)*p.bo.u[0]+(z-p.z)*p.bo.u[1])<p.bo.hw+1.5&&Math.abs(-(x-p.x)*p.bo.u[1]+(z-p.z)*p.bo.u[0])<p.bo.hd+1.5)return 0;
  const d=xlShoreZ(key,x)-z,sd=G.stream?Math.abs(x-xlStreamXd(G,d)):1e9;if(sd<5&&d<G.stream.to)return 0;   /* the stream's own channel */
  for(const k of K.query(x,z,1))if(xlInPoly([x,z],k.P))return k.field?0:.05;
  if(G.stream&&sd<45&&d<G.stream.to+60)return 1;if(d<24)return .04;if(d<T.spec.layout.rows[T.spec.layout.rows.length-1]+20)return .4;return .55;};}

// on the page: the town its query names, the ground every builder and the camera read, the core/tags registry under its name
XL.KEY=XL.pick();
if(typeof VERN!=='undefined'){terrainH=(x,z)=>xlH(XL.KEY,x,z);if(typeof KTAGS!=='undefined')KTAGS.page=KTAGS.page||KTAGS.create({build:'xanadu-lake'});
 try{xlRun(XL.KEY);}catch(e){XL_ERR=String(e&&e.stack||e);if(typeof reportErr==='function')reportErr('lake town plan: '+XL_ERR);}
 if(typeof BIO!=='undefined'&&BIO.host&&XL_TOWN&&!XL_ERR){const T=XL_TOWN,G=T.geo;
  Object.assign(BIO.host,{mask:xlBioMask(T),origin:[[0,-100],[G.stream?G.stream.x:300,-400],[0,-700]],center:[0,-400],
   fields:{wet:(x,z)=>Math.min(1,.6+Math.max(0,1-xlStreamD(T.key,G,x,z)/80)*.4),salt:()=>0,upland:()=>0,
    flow:(x,z)=>Math.max(0,1-xlStreamD(T.key,G,x,z)/16),mist:()=>0}});}
 if(typeof window!=='undefined'){const T=XL_TOWN||{};window._xl={key:XL.KEY,name:T.name,err:XL_ERR,placed:(T.place||[]).length,census:T.census,
  civic:(T.place||[]).filter(p=>p.kind==='civic').length,works:(T.place||[]).filter(p=>p.kind==='work').length,houses:(T.place||[]).filter(p=>p.kind==='house').length,
  stalls:(T.place||[]).filter(p=>p.kind==='stall').length,ways:(T.ways||[]).length,fields:(T.fields||[]).length,
  boats:T.boats?{moored:T.boats.moored.length,out:T.boats.out.length}:null};}}
