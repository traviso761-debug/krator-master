// ================================================================= THE LAKE TOWNS — the ground in closed form (settlements/xanadu-lake/PLAN.md section 3)
// [G data] No drawing. Every lake town's ground from its spec (89zl XL.SPECS[key].layout) and its fit to the region
// (89zm XL.FIT[key], tools/fit_lake_town.py), as Phēr's 89zp-ph-site.js draws Phēr's:
//
// THE FRAME. Page metres from the landing (where the region's land crosses the lake's level on the town's bearing): x along
// the shore, z toward the lake, y over the lake's level (the world's height is y + XL.FIT[key].level, about -520 m). The
// world is the page turned by the bearing: world = the pin + Ry(rot)(page - centre), `centre` the page point on the pin.
//
// THE GROUND (xlH). d = xlShoreZ(key, x) - z, the distance inland of the waterline:
//   - the profile across the shore, prof(d): the fit's knots (the region's median over the town's width), the beach and
//     the bed falling lakeward, the slope and the wall rising inland;
//   - the terrace benches: each a band of the contour [d0, d1] cut and filled level at the profile's height at its middle,
//     its ends eased over 30 m, its risers over 18 m (the verify: level within 0.5 m);
//   - the stream (xlStream): a ravine down the slope to the shore, deepening inland, ending at its head (its `to`);
//   - outside the town's core (|x| < core.x, -core.lake < d < core.d) the region's rest (the fit's res, every 40 m in the page's x, z) fades in
//     over core.fade m, and in full from 50 m inside the footprint's edge (R round the pin), so at the footprint's edge and
//     the band the page's ground is the world's.
//   xlH(key, x, z)        the ground's height over the level
//   xlShoreZ(key, x)      z of the page's waterline at x (the fit's smoothed shore)
//   xlStream(key)         the stream: {x, drift, to, pts: [[x, z], ...] mouth first, every 20 m}, or null (layout.stream null:
//                         a town with no stream); xlStreamX(key, z) its x at z (NaN with none)
//   xlWorldFrame(key)     {rot, centre, y0} (core/world/bake_towns.py samples xlH through it); xlToWorld(key, x, z)
//   xlGeo(key)            the derived geometry: the benches with their levels and x extents, the stream, the core
const xlSm=(a,b,x)=>{const t=Math.min(1,Math.max(0,(x-a)/(b-a)));return t*t*(3-2*t);};
// a piecewise-linear lookup on sorted knots, held at the ends
function xlLerpK(K,V,v){if(v<=K[0])return V[0];const n=K.length-1;if(v>=K[n])return V[n];let i=1;while(K[i]<v)i++;const t=(v-K[i-1])/(K[i]-K[i-1]);return V[i-1]+(V[i]-V[i-1])*t;}
function xlFit(key){const F=XL.FIT&&XL.FIT[key];if(!F)throw new Error('xanadu-lake: no fit for '+key+' (python3 tools/fit_lake_town.py '+key+')');return F;}
// the profile across the shore: the fit's knots (beyond the last, the last knot's grade carries on)
function xlProf(F,d){const K=F.prof.d,V=F.prof.y,n=K.length-1;
 if(d>K[n])return V[n]+(V[n]-V[n-1])/(K[n]-K[n-1])*(d-K[n]);if(d<K[0])return V[0]+(V[1]-V[0])/(K[1]-K[0])*(d-K[0]);return xlLerpK(K,V,d);}
// the region's rest at the page's (x, z): bilinear on the fit's grid (tenths of a metre), held at its edges
function xlRes(F,x,z){const R=F.res,u=Math.min(R.nx-1.0001,Math.max(0,(x-R.x0)/R.step)),v=Math.min(R.nz-1.0001,Math.max(0,(z-R.z0)/R.step)),i=Math.floor(u),j=Math.floor(v),fu=u-i,fv=v-j,g=(a,b)=>R.v[b*R.nx+a]*.1;
 return (g(i,j)*(1-fu)+g(i+1,j)*fu)*(1-fv)+(g(i,j+1)*(1-fu)+g(i+1,j+1)*fu)*fv;}
// z of the waterline at x (the fit's smoothed shore every 50 m)
function xlShoreZ(key,x){const S=xlFit(key).shore,u=Math.min(S.z.length-1.0001,Math.max(0,(x-S.x0)/S.step)),i=Math.floor(u),t=u-i;return S.z[i]+(S.z[i+1]-S.z[i])*t;}
// the stream's x at inland distance d (its line drifts with the slope); at page z, solved from the shore there
const xlStreamXd=(G,d)=>G.stream?G.stream.x+G.stream.drift*Math.max(0,d):NaN;
function xlStreamX(key,z){const G=xlGeo(key);if(!G.stream)return NaN;let x=G.stream.x;for(let k=0;k<4;k++)x=xlStreamXd(G,xlShoreZ(key,x)-z);return x;}
// the stream's head (page z): its line's last point
function xlStreamTo(key){const G=xlGeo(key);if(!G.stream)return NaN;return xlShoreZ(key,xlStreamXd(G,G.stream.to))-G.stream.to;}
function xlStream(key){const G=xlGeo(key),pts=[];if(!G.stream)return null;for(let d=0;d<=G.stream.to+.1;d+=20){const x=xlStreamXd(G,d);pts.push([x,xlShoreZ(key,x)-d]);}
 return{x:G.stream.x,drift:G.stream.drift,to:G.stream.to,pts};}
// the derived geometry (cached a town): the benches' levels and x extents (kept 60 m clear of the stream), the core
const XL_GEO={};
/* a fit to the open world's ground (tools/fit_lake_town.py --ground xs01, or drawn: the drawn world the gallery opens) */
const xlOwnGround=F=>F.ground==='xs01'||F.ground==='drawn';
function xlGeo(key){if(XL_GEO[key])return XL_GEO[key];const S=XL.SPECS[key],F=xlFit(key),L=S.layout,st=L.stream;
 /* a town fitted to the open world's ground (F.ground 'xs01': tools/fit_lake_town.py --ground xs01) keeps the land's own relief up
    to the town: its core across the shore drawn in to the layout's half-width or its benches' (the further) and 60 m, faded over 150 m (the owner, 2026-12-08:
    "denser custom fits for the local landscape": Sīdarn-Kabhar's lots stand 24 m from a valley the profile had smoothed away) */
 const cx=xlOwnGround(F)?Math.max(L.half,L.benchHalf)+60:Infinity,core=cx<L.core.x?Object.assign({},L.core,{x:cx,fade:Math.min(L.core.fade,150)}):L.core;
 const G={key,S,F,L,stream:st?{x:st.x,drift:st.drift,to:st.to}:null,core,benches:[],
  wf:[-L.half-120,Math.max(L.half,st?st.x+60:-1e9)+120]};   /* the town's waterfront (tools/fit_lake_town.py's e0, e1) */
 L.benches.forEach(([d0,d1],i)=>{const hi=L.benchE==null?L.benchHalf:Math.min(L.benchHalf,L.benchE),x1=st?Math.min(hi,st.x+st.drift*d0-60):hi,x0=-L.benchHalf;
  G.benches.push({i,d0,d1,x0,x1,y:+xlProf(F,(d0+d1)/2).toFixed(2)});});
 return XL_GEO[key]=G;}
/* THE CONTOUR ROWS (layout.hug on an own-ground town; the owner, 2026-12-09: "less grid-like, hugging its canyon as it slopes
   upward"). The plan's depths are nominal: a row laid at depth d stands, at each x, where the land reaches the height that depth
   has across the town (the mean over |x| <= half of the land's rise, each column's taken as its running maximum inland so a dip
   does not fold a row back), so the rows run up a valley and out round a spur as contours do. hug.k the share taken (0: the
   shore's parallels), each row at most hug.max m off its parallel, the bend smoothed hug.smooth m along the shore, none at the
   shore road (the bend eases in from the road's depth over 30 m). xlDw(key, x, d) the depth inland of the waterline at x of the
   nominal depth d, xlDwInv its inverse, xlRowZ the page z; a town without hug keeps d (bit for bit) */
const XL_HUG={},XL_HUG_DX=10,XL_HUG_DD=4;
function xlHugT(key){if(key in XL_HUG)return XL_HUG[key];const S=XL.SPECS[key],L=S&&S.layout,H=L&&L.hug;
 if(!H||!L.own){XL_HUG[key]=null;return null;}
 const F=xlFit(key),own=(xx,dd)=>xlProf(F,dd)+xlRes(F,xx,xlShoreZ(key,xx)-dd),x0=-L.half-H.max-200,nx=Math.ceil((2*(L.half+H.max+200))/XL_HUG_DX)+1;
 const top=Math.max(L.rows[L.rows.length-1],...L.benches.map(b=>b[1]))+60,nd=Math.ceil(top/XL_HUG_DD)+1,ne=Math.ceil((top+H.max+200)/XL_HUG_DD)+1;
 /* each column's running maximum inland, to the bend's reach past the top row */
 const hm=[];for(let i=0;i<nx;i++){const x=x0+i*XL_HUG_DX,c=new Float64Array(ne);let m=-1e9;for(let j=0;j<ne;j++){m=Math.max(m,own(x,j*XL_HUG_DD));c[j]=m;}hm.push(c);}
 /* the reference: the mean across the town */
 const ref=new Float64Array(nd);let nin=0;for(let i=0;i<nx;i++){const x=x0+i*XL_HUG_DX;if(Math.abs(x)>L.half)continue;nin++;for(let j=0;j<nd;j++)ref[j]+=hm[i][j];}for(let j=0;j<nd;j++)ref[j]/=nin;
 const raw=[];for(let i=0;i<nx;i++){const c=hm[i],o=new Float64Array(nd);let k=0;
  for(let j=0;j<nd;j++){const d=j*XL_HUG_DD,h=ref[j];while(k<ne-1&&c[k+1]<h)k++;
   let cd=c[k]>=h?k*XL_HUG_DD:(k>=ne-1?(ne-1)*XL_HUG_DD:(k+(h-c[k])/Math.max(1e-6,c[k+1]-c[k]))*XL_HUG_DD);   /* where the column reaches the row's height */
   let D=d+H.k*(cd-d);D=Math.max(d-H.max,Math.min(d+H.max,D));D=d+(D-d)*xlSm(L.road,L.road+30,d);o[j]=D;}
  raw.push(o);}
 /* smoothed along the shore (a Gaussian of hug.smooth), then made to rise inland in every column (a row never crosses the next) */
 const sg=H.smooth/XL_HUG_DX,rr=Math.ceil(sg*2.5),T=[];
 for(let i=0;i<nx;i++){const o=new Float64Array(nd);for(let j=0;j<nd;j++){let s=0,w=0;for(let q=-rr;q<=rr;q++){const ii=Math.max(0,Math.min(nx-1,i+q)),g=Math.exp(-q*q/(2*sg*sg));s+=g*raw[ii][j];w+=g;}o[j]=s/w;}
  for(let j=1;j<nd;j++)o[j]=Math.max(o[j],o[j-1]+.25*XL_HUG_DD);T.push(o);}
 return XL_HUG[key]={x0,nx,nd,T};}
function xlDwCol(c,nd,d){if(d<=0)return d;const u=d/XL_HUG_DD;if(u>=nd-1)return c[nd-1]+(d-(nd-1)*XL_HUG_DD);const j=Math.floor(u),t=u-j;return c[j]+(c[j+1]-c[j])*t;}
function xlDwColInv(c,nd,D){if(D<=0)return D;if(D>=c[nd-1])return(nd-1)*XL_HUG_DD+(D-c[nd-1]);let a=0,b=nd-1;while(b-a>1){const m=(a+b)>>1;if(c[m]<=D)a=m;else b=m;}return(a+(D-c[a])/Math.max(1e-9,c[b]-c[a]))*XL_HUG_DD;}
function xlDw(key,x,d){const H=xlHugT(key);if(!H)return d;const u=Math.max(0,Math.min(H.nx-1.0001,(x-H.x0)/XL_HUG_DX)),i=Math.floor(u),t=u-i;
 return xlDwCol(H.T[i],H.nd,d)*(1-t)+xlDwCol(H.T[i+1],H.nd,d)*t;}
function xlDwInv(key,x,D){const H=xlHugT(key);if(!H)return D;const u=Math.max(0,Math.min(H.nx-1.0001,(x-H.x0)/XL_HUG_DX)),i=Math.floor(u),t=u-i;
 return xlDwColInv(H.T[i],H.nd,D)*(1-t)+xlDwColInv(H.T[i+1],H.nd,D)*t;}
function xlRowZ(key,x,d){return xlShoreZ(key,x)-xlDw(key,x,d);}
// the row's slope in page z across x (a piece in a block turns with it)
function xlRowSl(key,x,d,hw){return(xlRowZ(key,x+hw,d)-xlRowZ(key,x-hw,d))/(2*hw);}
// the ground
function xlH(key,x,z){const G=xlGeo(key),F=G.F,C=G.core,d=xlShoreZ(key,x)-z;let y=xlProf(F,d);
 /* layout.own (a steep town packed onto the drawn world's ground, 2026-12-08: Weaver first): the land's own ground across the whole town
    (the profile and the rest in full: no smoothed slope cut into the hill), each bench levelled along its contour at the land's own
    height there; the houses stand on their own plinths (godot/xsphere/xs_lake_plinths.gd), the town's terraces */
 if(G.L.own){const own=(xx,dd)=>xlProf(F,dd)+xlRes(F,xx,xlShoreZ(key,xx)-dd);y=own(x,d);
  /* inland of the fitted waterline the land is dry: a cove narrower than the fit's smoothing is filled (a beach 0.4 m over the level,
     rising 2 m in 100), so no house or stall of the shore stands in it; faded out across R..R+240 so an island's outer band keeps the lake */
  if(d>0){const fw=xlSm(G.wf[0]-80,G.wf[0],x)*xlSm(G.wf[1]+80,G.wf[1],x)*xlSm(G.S.world.R+220,G.S.world.R-20,d);if(fw>0)y+=Math.max(0,.4+.02*Math.min(d,100)-y)*fw;}   /* only along the town's waterfront & footprint */
  const dn=xlDwInv(key,x,d),isNB=!!(G.L.branch&&key!=='weaver');   /* the benches in the plan's nominal depths (layout.hug's rows) */
  for(const B of G.benches){const loE=isNB&&B.i===0?44:18,w=xlSm(B.x0-30,B.x0,x)*xlSm(B.x1+30,B.x1,x)*xlSm(B.d0-loE,B.d0,dn)*xlSm(B.d1+18,B.d1,dn);if(w>0)y+=(own(x,xlDw(key,x,(B.d0+B.d1)/2))-y)*w;}
  if(G.stream){const dx=x-xlStreamXd(G,d),s=G.stream,deep=(1.6+3.6*xlSm(0,260,d))*xlSm(s.to,s.to-160,d),wd=7+9*xlSm(0,300,d);
   if(deep>0&&Math.abs(dx)<wd*3)y-=deep*Math.exp(-(dx*dx)/(wd*wd))*xlSm(-12,25,d);}
  return y;}
 for(const B of G.benches){const w=xlSm(B.x0-30,B.x0,x)*xlSm(B.x1+30,B.x1,x)*xlSm(B.d0-18,B.d0,d)*xlSm(B.d1+18,B.d1,d);if(w>0)y+=(B.y-y)*w;}
 // the stream's ravine: 1.6 m at the shore, ~5 m on the slope, easing out to its head
 if(G.stream){const dx=x-xlStreamXd(G,d),s=G.stream,deep=(1.6+3.6*xlSm(0,260,d))*xlSm(s.to,s.to-160,d),wd=7+9*xlSm(0,300,d);
  if(deep>0&&Math.abs(dx)<wd*3)y-=deep*Math.exp(-(dx*dx)/(wd*wd))*xlSm(-12,25,d);}
 // outside the core the region's rest fades in
 /* ...and in full from 50 m inside the footprint's edge (R round the pin, the world's seam), whatever the core */
 const W=G.S.world,rr=Math.hypot(x-F.centre[0],z-F.centre[1]);
 /* and in full along the shore beyond the town's waterfront (the fit's eased line ends there: tools/fit_lake_town.py), so the
    waterline there is the region's own */
 const wf=Math.max(xlSm(G.wf[1],G.wf[1]+60,x),xlSm(G.wf[0],G.wf[0]-60,x))*xlSm(220,140,Math.abs(d));
 /* on the open world's ground the core's depth is measured from the shore at the town's own stretch (|x| within the core): beyond it the
    shore may bend inland up a valley whose floor lies a few metres over the level (Sīdarn-Kabhar's west, 295 m in 50 m), and a
    depth from that line jumped the rest in by 80 m in a step */
 const dc=xlOwnGround(F)?xlShoreZ(key,Math.max(-C.x,Math.min(C.x,x)))-z:d;
 const f=Math.max(xlSm(C.x,C.x+C.fade,Math.abs(x)),xlSm(C.d,C.d+C.fade,dc),xlSm(-C.lake,-C.lake-C.fade,dc),xlSm(W.R-350,W.R-50,rr),wf);
 if(f>0)y+=f*xlRes(F,x,z);
 return y;}
// THE WORLD'S FRAME (core/world/bake_towns.py samples xlH through it): world = the pin + Ry(rot)(page - centre), y0 the level
function xlWorldFrame(key){const F=xlFit(key);return{rot:F.rot,centre:F.centre.slice(),y0:F.level};}
// page metres to the world's: metres from the pin (x east, z south) and the world's height
function xlToWorld(key,x,z){const F=xlWorldFrame(key),dx=x-F.centre[0],dz=z-F.centre[1],c=Math.cos(F.rot),s=Math.sin(F.rot);return[dx*c+dz*s,-dx*s+dz*c,xlH(key,x,z)+F.y0];}
