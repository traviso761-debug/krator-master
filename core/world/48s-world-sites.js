// ================================================================= OPEN WORLD — sites: settlements planned on the world's ground
// [G data] openworld/PLAN-SITES.md section 3. A region's sites (WORLD_DATA.meta.sites, written by
// tools/scale-model/cut_site.py from openworld/SITES.json) are planned here on the world's own land (WORLD.H, WORLD.water,
// WORLD.inside): no ground of their own. The modules plan; this file only finds the ground, calls them, and writes one
// record the page draws and Godot reads. No THREE, no DOM, no Math.random: the same spec, world fields and seeds give the
// same plan in node (core/world/bake_sites.py), in the page and in Godot.
//
//   (every height read is WORLD.Hland: the land without the roads, as the road bake reads it)
//   KSITES.groundOk(x, z)           good ground for a camp or a village: inside the region, dry (1.2 m over any water), not
//                                   steeper than SLOPE, not a town's or a cleared place's (WORLD.townW)
//   KSITES.discOk(x, z, R)          a whole disc of good ground (rings from the middle out: the middle fails first)
//   KSITES.siteFor(near, look, R)   the nearest point to `near` (a 50 m grid out to `look` m) with a disc of R m
//   KSITES.plan(spec, kit)          -> the region's plan (below). spec: the region's SITE_SPEC (a hamlet's `link`
//                                   [dx, dz] aims its main lane, `road: false` lays it no road: a page-less site's own house;
//                                   `laid` puts a village its own page laid on the world as it is: laidVillage below)
//                                   {region, world, sites: {<site id>: {camps: [{tribe, near: [dx, dz] from the site, look?}
//                                   (a Beast Riders' band) | a tent camp's CAMP SPEC with a kind (48w)], road?: {r}}}, camps?:
//                                   [CAMP SPEC] (the region's own tent camps, 48w)}; kit: {dims(key, v) -> {w, d, h},
//                                   programs(tribe) -> a band's program} (a tent camp takes its boxes from the Tents kit: 48w)
//   KSITES.hash(plan)               FNV-1a of the plan's canonical text (no log, no hash): the bake and a re-plan agree
//   KSITES.check(plan)              the plan against the world as it stands: {ok, problems, counts}
//   KSITES.coreOf(site, siteSpec)   the radius (m) of a site's core: the streams within it are its channels (channels() below)
//   KSITES.channelAt(plan, x, z)    the site channel whose walls hold (x, z), and the crossing there: {site, channel, crossing} | null
//
// THE PLAN (format 'krator-site-plan'; metres in the region's frame, rounded to the centimetre):
//   {format, version, region, map, world, sites: [{id, name, type, x, z, camps: [CAMP], roads: [ROAD], channels?: [CHANNEL]}], errors, hash}
//   VERSION 2 (Stage 8 T26, 2026-11-24): the pitched tent camps (core/world 48w KWCAMPS; its CAMP record there, with a `kind`):
//   a site's spec camp with a `kind` is laid beside the bands in its site's `camps`; the region's own list (SITE_SPEC.camps:
//   [CAMP SPEC], each naming its site, a point or a place on the canvas) goes to the plan's `camps`, and a camp whose point the
//   cut does not hold yet to its `uncut` [{id, site, why}]. A region with no tent camp is planned exactly as before and written
//   as version 1 (its baked hash stands); a reader of a version 1 plan sees no tent camps (KWCAMPS.of), never an error
//   CAMP {id: '<site>/camp/<tribe>', tribe, name, site: {x, z}, way, R, hearth, gate, census: {pop, adults, children, elders,
//         riders, mounts, households}, records: [{id, key, v, kind, x, z, ry, w, d, h}], hedge, fence, pasture, short}
//   ROAD {id: '<site>/road/<n>', from (a camp's id), to (the site's id), hw, pts: [[x, z, e]], length_m, maxGrade}
//   LINK {id: '<site>/link/<site>', from, to, hw, pts, length_m, maxGrade, stops?: [STOP], gaps?: [{id, kind, at_m, why}]}
//        (plan's `links`; STOP: stops(); a gap is a stop the road had no ground for)
//   WAY  {id: '<site>/way/<id>', from, start?, name, to: {x, z, px?}, end: {x, z}, short?, hw, pts, length_m, maxGrade}
//        (plan's `ways`, opt-in: a road from a site, or one of its villages, to a point; ways() below)
// Every id begins with the site's id in the scale model, so an edit (core/edits) keeps its target when the plan is redone.
var KSITES=(function(){'use strict';
const SLOPE=.3,RINGS=[0,.3,.6,1],SPOKES=12,GRID=50;
const r2=v=>Math.round(v*100)/100;
/* the land the planners read: without the roads (WORLD.Hland), so a road laid after the plan does not move it */
const HL=(x,z)=>WORLD.Hland?WORLD.Hland(x,z):WORLD.H(x,z);
function slopeAt(x,z){const e=6,h=HL(x,z);return Math.max(Math.abs(HL(x+e,z)-h),Math.abs(HL(x,z+e)-h))/e;}
/* a landform record (relief P10; the owner, 2026-11-15: the planners may build on a mesa's top): its top is ground like any
   other, its walls and a fissure are not, nor the RIM band in from a top's edge (a camp on a mesa stands back from its lip) */
const RIM=12;
function recordOk(x,z){const L=WORLD.landformAt?WORLD.landformAt(x,z):null;if(!L)return true;if(L.cut!=null||L.wall)return false;return !(L.d>-RIM);}
function groundOk(x,z,slack){if(!WORLD.inside(x,z))return false;const h=HL(x,z);
 if(WORLD.water(x,z)>h-1.2)return false;if(slopeAt(x,z)>SLOPE+(slack==null?0:slack))return false;if(!recordOk(x,z))return false;return !WORLD.townW(x,z);}
/* check() reads a box from its record, which keeps x and z to the centimetre and ry to 1e-4: a corner the planner tested at
   slope 0.300 may stand a few millimetres off when read back, and the fine ground's slope moves ~0.001 a centimetre there
   (xanadu-oidong-highrift's alph.pheri: a farmhouse corner read 0.30004, 2026-12-01). The check allows the slope that much */
const RSLACK=.005;
const groundOkRec=(x,z)=>groundOk(x,z,RSLACK);
function discOk(x,z,R){for(const k of RINGS){const r=k*R,n=r?SPOKES:1;
  for(let i=0;i<n;i++){const a=i/n*Math.PI*2;if(!groundOk(x+Math.cos(a)*r,z+Math.sin(a)*r))return false;}}return true;}
function siteFor(near,look,R){const n=Math.floor(look/GRID),C=[];
 for(let j=-n;j<=n;j++)for(let i=-n;i<=n;i++){if(i*i+j*j<=n*n)C.push([i,j,i*i+j*j]);}
 C.sort((a,b)=>a[2]-b[2]||a[1]-b[1]||a[0]-b[0]);   /* nearest first, a fixed order for ties */
 for(const c of C){const x=near[0]+c[0]*GRID,z=near[1]+c[1]*GRID;if(discOk(x,z,R))return{x,z};}
 return null;}
const rec=r=>({id:r.id,key:r.key,v:r.v|0,kind:r.kind,x:r2(r.x),z:r2(r.z),ry:Math.round(r.ry*1e4)/1e4,w:r.w,d:r.d,h:r.h});
const loop=L=>L?{key:L.key,v:L.v,gateV:L.gateV,pts:L.pts.map(p=>[r2(p[0]),r2(p[1])]),gates:(L.gates||[]).map(r2)}:null;
/* a camp's ground: the disc a band's ring, pens and pasture take (its program's pasture hectares as a square, the ring
   about 60 m), searched round the spec's point */
const campR=prog=>{const ha=prog&&prog.pasture&&prog.pasture.ha||0;return Math.max(90,60+Math.sqrt(ha*1e4)*.8);};
/* THE STREAMS A SITE TAKES IN (the owner, 2026-12-01: "we should be able to have streams on sites if they are integrated into
   the design"). Every carved stream run within the site's core (its spec's `core` m, else CORE by its type) is a CHANNEL of
   the site: its course walled in stone (`bank`: the walls' distance from the centreline), a crossing wherever one of the
   site's roads meets it (a culvert under a narrow stream, a bridge over a wider), and, where the course passes the site's own
   point, a footbridge that point stands on. The streams' tracer is not asked to dodge a site. A site with no stream in its
   core is planned as before (no `channels`, so its plan's hash stands).
   CHANNEL {id: '<site>/channel/<n>', line, wet, hw, bank, wall: 'stone', pts: [[x, z, bed]], crossings: [CROSSING]}
   CROSSING {kind: 'culvert'|'bridge'|'footbridge', x, z, ry (the stream's heading there; the deck spans across it), span,
             road?: the road's id, at?: 'pin' (the site's point stands on it)} */
const CORE={city:800,town:500},CORE_ELSE=250,BANK_PAD=.8,CULVERT_HW=1.5;
function coreOf(S,SP){return SP&&SP.core!=null?SP.core:CORE[S.type]==null?CORE_ELSE:CORE[S.type];}
function segX(a,b,c,d){const r0=b[0]-a[0],r1=b[1]-a[1],s0=d[0]-c[0],s1=d[1]-c[1],den=r0*s1-r1*s0;if(Math.abs(den)<1e-9)return null;
 const t=((c[0]-a[0])*s1-(c[1]-a[1])*s0)/den,u=((c[0]-a[0])*r1-(c[1]-a[1])*r0)/den;return t>=0&&t<=1&&u>=0&&u<=1?[a[0]+r0*t,a[1]+r1*t]:null;}
/* the nearest point of a polyline to (x, z): {d, x, z, ry: the line's heading there} */
function nearOn(P,x,z){let b={d:1e18,x:0,z:0,ry:0};for(let j=0;j<P.length-1;j++){const a=P[j],c=P[j+1],dx=c[0]-a[0],dz=c[1]-a[1],l2=dx*dx+dz*dz;
  let t=l2>0?((x-a[0])*dx+(z-a[1])*dz)/l2:0;t=t<0?0:t>1?1:t;const px=a[0]+dx*t,pz=a[1]+dz*t,d=Math.hypot(px-x,pz-z);if(d<b.d)b={d,x:px,z:pz,ry:Math.atan2(dx,dz)};}
 return b;}
const r4=v=>Math.round(v*1e4)/1e4;
function channels(S,SP,site){if(typeof WORLD.streamsNear!=='function')return [];const out=[];
 WORLD.streamsNear(S.x,S.z,coreOf(S,SP)).forEach((U,n)=>{let hw=0;for(const p of U.pts){const a=WORLD.streamAt(p[0],p[1]);if(a&&a.d<3&&a.hw>hw)hw=a.hw;}
  hw=r2(Math.max(hw,.5));const bank=r2(hw+BANK_PAD),span=r2(2*bank+2);
  const C={id:site.id+'/channel/'+n,line:U.line,wet:U.wet,hw,bank,wall:'stone',pts:U.pts.map(p=>[r2(p[0]),r2(p[1]),r2(p[2])]),crossings:[]};
  for(const Rd of site.roads){const P=Rd.pts;for(let i=0;i<P.length-1;i++)for(let j=0;j<C.pts.length-1;j++){const q=segX(P[i],P[i+1],C.pts[j],C.pts[j+1]);
   if(q)C.crossings.push({kind:hw<=CULVERT_HW?'culvert':'bridge',x:r2(q[0]),z:r2(q[1]),ry:r4(Math.atan2(C.pts[j+1][0]-C.pts[j][0],C.pts[j+1][1]-C.pts[j][1])),span,road:Rd.id});}}
  const pn=nearOn(C.pts,S.x,S.z);if(pn.d<=bank)C.crossings.push({kind:'footbridge',at:'pin',x:r2(S.x),z:r2(S.z),ry:r4(pn.ry),span});
  out.push(C);});
 return out;}
/* the channel of a plan's site whose walls hold (x, z), and the crossing over it there: {site, channel, crossing} | null */
function channelAt(P,x,z){for(const St of (P&&P.sites)||[])for(const C of St.channels||[]){const q=nearOn(C.pts,x,z);if(q.d>C.bank)continue;
  const X=C.crossings.find(k=>Math.hypot(k.x-x,k.z-z)<=k.span/2+1)||null;return {site:St.id,channel:C,crossing:X};}
 return null;}
function plan(spec,kit){const out={format:'krator-site-plan',version:1,region:spec.region,map:(WORLD_DATA.meta.cut||{}).map||null,
  world:spec.world,sites:[],errors:[]};
 const sites=WORLD_DATA.meta.sites||[];
 /* the tent camps (version 2): the region's list, or a site's camp with a kind */
 const KW=typeof KWCAMPS!=='undefined'?KWCAMPS:null,tents=!!(spec.camps&&spec.camps.length)||Object.keys(spec.sites||{}).some(k=>((spec.sites[k]||{}).camps||[]).some(c=>c.kind));
 const WH=typeof WHAZ!=='undefined'?WHAZ:null,WF=typeof WFIX!=='undefined'?WFIX:null;
 const hasHaz=!!(spec.hazards&&spec.hazards.length),hasFix=!!(spec.fixtures&&spec.fixtures.length);
 if(tents)out.version=2;
 if(hasHaz||hasFix)out.version=3;
 for(const S of sites){const SP=(spec.sites||{})[S.id];if(!SP)continue;
  const site={id:S.id,name:S.name,type:S.type,x:S.x,z:S.z,camps:[],roads:[]};
  for(const C of SP.camps||[]){
   /* a pitched tent camp (a kind: a KWCAMPS formation), laid beside the bands on this site */
   if(C.kind){if(!KW){out.errors.push(S.id+'/'+C.id+': a tent camp, but core/world 48w (KWCAMPS) is not loaded');continue;}
    const L=KW.lay(C,spec.world,{anchor:S});if(L.uncut)(out.uncut||(out.uncut=[])).push(L.uncut);if(L.error)out.errors.push(L.error);
    (L.errors||[]).forEach(e=>out.errors.push(e));if(L.camp)site.camps.push(L.camp);continue;}
   const id=S.id+'/camp/'+C.tribe,prog=kit.programs(C.tribe);
   if(!prog){out.errors.push(id+': no program for '+C.tribe);continue;}
   const R=campR(prog),at=siteFor([S.x+C.near[0],S.z+C.near[1]],C.look==null?1500:C.look,R);
   if(!at){out.errors.push(id+': no ground for a camp within '+(C.look==null?1500:C.look)+' m of its point');continue;}
   const way=[S.x-at.x,S.z-at.z];
   const c=KCAMP.pitch({id,world:spec.world,culture:'beast-rider',program:prog,site:at,dims:kit.dims,ground:{ok:groundOk},way});
   const cs=KCAMP.census({id,world:spec.world,culture:'beast-rider',program:prog});
   if(c.error)out.errors.push(id+': '+c.error);if(c.short&&c.short.length)out.errors.push(id+': not pitched: '+c.short.join(', '));
   site.camps.push({id,tribe:C.tribe,name:C.name||('the '+C.tribe+' band'),site:{x:r2(at.x),z:r2(at.z)},way:way.map(r2),R:r2(c.R),
    hearth:{x:r2(c.hearth.x),z:r2(c.hearth.z)},gate:{x:r2(c.gate.x),z:r2(c.gate.z)},
    census:{pop:cs.pop,adults:cs.adults,children:cs.children,elders:cs.elders,riders:cs.riders,mounts:cs.mounts,households:cs.households.length},
    records:c.records.map(rec),hedge:loop(c.hedge),fence:loop(c.fence),pasture:c.pasture?{pts:c.pasture.pts.map(p=>[r2(p[0]),r2(p[1])]),ha:r2(c.pasture.ha)}:null,
    short:(c.short||[]).slice()});}
  /* the hamlets (core/hamlet): each village searched from its spot (px: a place on the 5.1 canvas, near: an offset from the
     site, or a bearing and a distance), laid out by KHAMLET.village on the world's land with the site's town as its link */
  if(SP.hamlets)site.hamlets=[];
  for(const Hs of SP.hamlets||[]){const id=S.id+'/hamlet/'+Hs.id,look=Hs.look==null?3000:Hs.look;
   if(Hs.laid){site.hamlets.push(laidVillage(id,Hs,S,SP));if(Hs.road===false)site.hamlets[site.hamlets.length-1].noRoad=true;continue;}
   const near=Hs.px?WORLD.fromPx(Hs.px[0],Hs.px[1]):Hs.near?[S.x+Hs.near[0],S.z+Hs.near[1]]:[S.x+Math.sin(Hs.bearing*Math.PI/180)*Hs.km*1000,S.z-Math.cos(Hs.bearing*Math.PI/180)*Hs.km*1000];
   const at=siteFor(near,look,HAMLET_R);if(!at){out.errors.push(id+': no ground for a village within '+look+' m of its spot');continue;}
   if(typeof KHAMLET==='undefined'){out.errors.push(id+': core/hamlet is not on the page');continue;}
   /* link: where the village's main lane points (the site, or an offset from it: a house that is itself the site's
      heart points its lane down its road, not at its own green) */
   const lk=Hs.link?{x:S.x+Hs.link[0],z:S.z+Hs.link[1]}:{x:S.x,z:S.z};
   const v=KHAMLET.village({id,world:spec.world,culture:Hs.culture||SP.culture,focus:Hs.focus,site:at,link:lk,dims:kit.dims,
    ground:{ok:groundOk},popMax:Hs.pop,camp:Hs.camp});
   if(v.error)out.errors.push(id+': '+v.error);
   const main=(v.lanes||[]).find(l=>l.main)||(v.lanes||[])[0],end=main?main.pts[main.pts.length-1]:[v.site.x,v.site.z];
   site.hamlets.push({id,name:Hs.name||(Hs.focus+' village'),focus:Hs.focus,culture:Hs.culture||SP.culture,site:{x:r2(v.site.x),z:r2(v.site.z)},
    end:{x:r2(end[0]),z:r2(end[1])},census:{pop:v.census.pop,households:v.census.households},
    green:v.green?{x:r2(v.green.x),z:r2(v.green.z),w:v.green.w,d:v.green.d,ry:Math.round((v.green.ry||0)*1e4)/1e4}:null,
    records:v.records.map(r=>({id:r.id,key:r.key,role:r.role,pending:!!r.pending,x:r2(r.x),z:r2(r.z),ry:Math.round(r.ry*1e4)/1e4,w:r.w,d:r.d,h:r.h})),
    lanes:(v.lanes||[]).map(l=>({id:l.id,w:l.w,main:!!l.main,pts:l.pts.map(p=>[r2(p[0]),r2(p[1])])})),error:v.error||null});
   if(Hs.road===false)site.hamlets[site.hamlets.length-1].noRoad=true;}
  /* the roads: each camp's gate and each village's lane end to the site, by the world's own router (the grade held,
     cliffs avoided) */
  if(SP.road&&typeof ROADS!=='undefined'){const to={name:S.id,x:S.x,z:S.z,r:SP.road.r==null?600:SP.road.r},hw=SP.road.hw,ro={kind:SP.road.kind,grade:SP.road.grade,hw:SP.road.hw};
   /* road.join: each road runs to the nearest point of the site's roads already laid when that is nearer than the
      town's reach, and takes that road's height there, so the roads share a trunk instead of meeting the town side by
      side at different grades (busy-keller's road bake joins its network the same way) */
   const toFor=at=>{if(!SP.road.join||!site.roads.length)return to;let best=null,bd=Math.hypot(at.x-S.x,at.z-S.z)-to.r;
    for(const R of site.roads)for(const p of R.pts){const d=Math.hypot(p[0]-at.x,p[1]-at.z);if(d<bd){bd=d;best=p;}}
    return best?{name:S.id+'/junction',x:best[0],z:best[1],r:0,e:best[2]}:to;};
   const lay=(fromId,at)=>{const T=toFor(at),R=road(site.roads.length,S.id,fromId,at,T,hw,ro);if(!R){out.errors.push(fromId+': no road to the site');return;}
    if(T.e!=null){const L=R.pts[R.pts.length-1];L[0]=r2(T.x);L[1]=r2(T.z);L[2]=r2(T.e);R.joins=true;}site.roads.push(R);};
   site.camps.forEach(C=>{if(!C.kind||C.road)lay(C.id,C.gate);});   /* a tent camp's road only when its spec asks (road: true) */
   (site.hamlets||[]).forEach(V=>{if(!V.noRoad)lay(V.id,V.end);});}
  if(spec.bridges)site.roads=site.roads.map(R=>bridged(R,spec,out));
  /* the streams through the site's core, taken into its design (channels() below); none: planned as before */
  {const ch=channels(S,SP,site);if(ch.length)site.channels=ch;}
  out.sites.push(site);}
 /* a site's tent camps whose site the cut does not hold yet: uncut (the region's next recut lays them) */
 for(const k of Object.keys(spec.sites||{}).sort())if(!sites.some(s=>s.id===k))for(const C of (spec.sites[k].camps||[]))if(C.kind)
  (out.uncut||(out.uncut=[])).push({id:C.id,site:k,why:'the cut has no site '+k+' yet (the region\'s next recut)'});
 /* the region's own tent camps (spec.camps: [CAMP SPEC]), laid by KWCAMPS on the world's ground */
 if(spec.camps&&spec.camps.length){if(!KW)out.errors.push('tent camps asked for, but core/world 48w (KWCAMPS) is not loaded');
  else{const T=KW.plan({world:spec.world,camps:spec.camps},{sites});out.camps=T.camps;if(T.uncut.length)(out.uncut||(out.uncut=[])).push(...T.uncut);T.errors.forEach(e=>out.errors.push(e));}}
 /* the roads between the towns (spec.links: [a, b, {hw, r, kind, grade}]): from one site's reach to the other's */
 if(spec.links&&typeof ROADS!=='undefined'){out.links=[];
  for(const L of spec.links){const A=out.sites.find(s=>s.id===L[0]),B=out.sites.find(s=>s.id===L[1]),o=L[2]||{};
   if(!A||!B){out.errors.push('link '+L[0]+'-'+L[1]+': a site is missing');continue;}
   const ro=(o.kind!=null||o.grade!=null||o.hw!=null)?{kind:o.kind,grade:o.grade,hw:o.hw}:undefined;
   const R=o.keep?keptRoute(A,B,spec.bridges?Object.assign({},o,{bridged:true}):o):ROADS.route({name:A.id,x:A.x,z:A.z,r:o.r==null?2000:o.r},{name:B.id,x:B.x,z:B.z,r:o.r==null?2000:o.r},ro);
   if(!R||!R.pts||R.pts.length<2){out.errors.push('link '+A.id+'-'+B.id+': no route');continue;}
   const Lk={id:A.id+'/link/'+B.id,from:A.id,to:B.id,hw:o.hw==null?R.hw:o.hw,pts:R.pts.map(p=>[r2(p[0]),r2(p[1]),r2(p[2]==null?HL(p[0],p[1]):p[2])]),
    length_m:Math.round(R.length_m),maxGrade:Math.round((R.maxGrade||0)*1e4)/1e4};
   if(R.kind)Lk.kind=R.kind;if(R.grade!=null)Lk.grade=R.grade;
   if(o.stops){const St=stops(Lk,o.stops,kit,A.name,B.name);Lk.stops=St.stops;if(St.gaps.length)Lk.gaps=St.gaps;St.errors.forEach(e=>out.errors.push(e));}
   out.links.push(spec.bridges?bridged(Lk,spec,out,o.culture):Lk);}}
 if(spec.ways&&typeof ROADS!=='undefined')ways(spec,out,kit);
 /* version 3: hazards (48h) and fixtures (48f) planned after roads, links and ways so way-bound hazards and fixtures find them */
 if(hasHaz){if(!WH)out.errors.push('hazards asked for, but core/world 48h (WHAZ) is not loaded');
  else{const H=WH.plan(spec,{sites,plan:out});out.hazards=H.hazards;if(H.ways&&H.ways.length)out.hazardWays=H.ways;
   if(H.uncut.length)(out.uncut||(out.uncut=[])).push(...H.uncut);H.errors.forEach(e=>out.errors.push(e));}}
 if(hasFix){if(!WF)out.errors.push('fixtures asked for, but core/world 48f (WFIX) is not loaded');
  else{const F=WF.plan(spec,{sites,plan:out,dims:kit&&kit.dims});out.fixtures=F.fixtures;
   if(F.uncut.length)(out.uncut||(out.uncut=[])).push(...F.uncut);F.errors.forEach(e=>out.errors.push(e));}}
 out.hash=hash(out);return out;}
/* THE ROADS TO A POINT (spec.ways, opt-in, 2026-11-16: Thalaba's expedition road up Godshearth's gorge to the Spillway, the
   owner: "Grow the cut up the gorge"): [{id, from (a site id, or {px:[x,y]} | {x,z,id?} for a point-started trail), start?
   (one of its hamlets: the road goes on from that village's lane end), to: {px: [x, y]} | {x, z} | siteId, kind? ('trail'|
   'path'), grade?, stops?, name?, hw?, r?, via?, guide? ([[px, py]]: a line up a valley)}].
   Routed as a kept link (keptRoute: in hops, never leaving the cut, bridged when the region asks) to the point itself; a point
   outside the cut ends the road at the cut's edge, at the last point inside on the line toward it (the guide's, else the
   straight one), 300 m back from where it leaves, until the cut grows. WAY {id: '<from>/way/<id>', from, start?, name, to:
   {x, z, px?}, end: {x, z}, short: true when it ends at the cut's edge, short of its point, hw, pts, length_m, maxGrade}.
   A region without `ways` plans exactly as before */
function ways(spec,out,kit){out.ways=[];const F=WORLD_DATA.meta.frame,PX=q=>[(q[0]-F.origin_px[0])*2000,(q[1]-F.origin_px[1])*2000];
 const clipEdge=(A,line)=>{let px=A.x,pz=A.z,trail=[[A.x,A.z]],left=false;
  for(const q of line){const L=Math.hypot(q[0]-px,q[1]-pz),n=Math.max(1,Math.ceil(L/100));
   for(let k=1;k<=n&&!left;k++){const x=px+(q[0]-px)*k/n,z=pz+(q[1]-pz)*k/n;if(!WORLD.inside(x,z)){left=true;break;}trail.push([x,z]);}
   if(left)break;px=q[0];pz=q[1];}
  const back=trail[Math.max(0,trail.length-1-3)];return{x:r2(back[0]),z:r2(back[1])};};
 for(const W of spec.ways){const fromPoint=W.from&&typeof W.from==='object';
  const fromKey=fromPoint?(W.from.id||'point'):W.from,id=fromKey+'/way/'+W.id;
  let S=null,H=null,A=null,fromPointSpec=null,shortStart=false;
  if(fromPoint){const p0=W.from.px?PX(W.from.px):[W.from.x,W.from.z];fromPointSpec=Object.assign({x:r2(p0[0]),z:r2(p0[1])},W.from.px?{px:W.from.px.slice()}:{});
   A={id:fromKey,x:p0[0],z:p0[1]};}
  else{S=out.sites.find(s=>s.id===W.from);if(!S){out.errors.push(id+': no site '+W.from);continue;}
   H=W.start?(S.hamlets||[]).find(h=>h.id===W.from+'/hamlet/'+W.start):null;
   if(W.start&&!H){out.errors.push(id+': no village '+W.start+' at '+W.from);continue;}
   A=H?{id:H.id,x:H.end.x,z:H.end.z}:{id:S.id,x:S.x,z:S.z};}
  const Tsite=typeof W.to==='string'?out.sites.find(s=>s.id===W.to):null;
  if(typeof W.to==='string'&&!Tsite){out.errors.push(id+': no site '+W.to);continue;}
  const T=Tsite?[Tsite.x,Tsite.z]:W.to.px?PX(W.to.px):[W.to.x,W.to.z];
  const gPts=W.guide?W.guide.map(PX):[];
  /* if a point-started way starts outside the cut (e.g. Strongbow at the Catch-Bowl seam), walk inward from the first inside
     point back toward the start to clip 300 m inside the boundary */
  if(fromPoint&&!WORLD.inside(A.x,A.z)){const rev=[T].concat(gPts.slice().reverse(),[[A.x,A.z]]);
   const firstIn=rev.find(q=>WORLD.inside(q[0],q[1]));
   if(!firstIn){(out.uncut||(out.uncut=[])).push({id,site:fromKey,why:'its whole line is outside the cut'});continue;}
   const cA=clipEdge({x:firstIn[0],z:firstIn[1]},gPts.slice().reverse().concat([[A.x,A.z]]));
   A={id:fromKey,x:cA.x,z:cA.z};shortStart=true;}
  /* the end: the point, or the last point inside the cut on the line toward it (100 m steps), 300 m back from the edge */
  const line=gPts.concat([T]);let E={x:T[0],z:T[1]},short=shortStart;
  if(!WORLD.inside(T[0],T[1])){E=clipEdge(A,line);short=true;}
  const B={id:id+'/end',x:E.x,z:E.z},rStart=H||fromPoint?(W.r==null?0:W.r):(W.r==null?900:W.r),rEnd=Tsite?(W.rB==null?900:W.rB):0;
  const o={r:rStart,rB:rEnd,via:W.via,guide:W.guide,net:W.net,keep:true,bridged:!!spec.bridges,kind:W.kind,grade:W.grade,hw:W.hw};
  if(Math.hypot(B.x-A.x,B.z-A.z)<(o.r+o.rB+200)){out.errors.push(id+": its end is within its start's reach");continue;}
  const R=keptRoute(A,B,o);if(!R||!R.pts||R.pts.length<2){out.errors.push(id+': no route');continue;}
  /* its ends pinned where they belong (the router's first and last points are its grid's): the village's lane end (from a
     village) or point start, and the end point, each joined to the route at its ruling grade, the router's points within 1 m dropped */
  const jg=(R.grade==null?.08:R.grade)*.9375;
  const P0=R.pts.map(p=>[p[0],p[1],p[2]==null?HL(p[0],p[1]):p[2]]).filter(p=>Math.hypot(p[0]-A.x,p[1]-A.z)>1&&Math.hypot(p[0]-B.x,p[1]-B.z)>1);
  const join=(at,q)=>{const d=Math.hypot(q[0]-at.x,q[1]-at.z),g=jg*d;return[at.x,at.z,q[2]+Math.max(-g,Math.min(g,HL(at.x,at.z)-q[2]))];};
  const pinStart=!!(H||(fromPoint&&o.r===0)),pinEnd=!Tsite||o.rB===0;
  const pts=(pinStart?[join(A,P0[0])]:[]).concat(P0,pinEnd?[join(B,P0[P0.length-1])]:[]);
  const toRec=Tsite?{site:Tsite.id,x:r2(T[0]),z:r2(T[1])}:Object.assign({x:r2(T[0]),z:r2(T[1])},W.to.px?{px:W.to.px.slice()}:{});
  const Wy={id,from:fromKey,name:W.name||W.id,to:toRec,end:{x:E.x,z:E.z},short,
   hw:W.hw==null?R.hw:W.hw,pts:pts.map(p=>[r2(p[0]),r2(p[1]),r2(p[2])]),length_m:0,maxGrade:0};
  if(H)Wy.start=H.id;if(fromPointSpec){Wy.fromAt=fromPointSpec;Wy.startAt={x:r2(A.x),z:r2(A.z)};}
  if(R.kind)Wy.kind=R.kind;if(R.grade!=null)Wy.grade=R.grade;
  const Q=spec.bridges?bridged(Wy,spec,out,W.culture):Wy;
  /* its length and grade read off its own points as laid (bridged: the decks over the rivers), not the router's figures */
  let mg=0,len=0;for(let i=1;i<Q.pts.length;i++){const a=Q.pts[i-1],b=Q.pts[i],d=Math.hypot(b[0]-a[0],b[1]-a[1]);len+=d;if(d>1)mg=Math.max(mg,Math.abs(b[2]-a[2])/d);}
  Q.length_m=Math.round(len);Q.maxGrade=Math.round(mg*1e4)/1e4;
  if(W.stops&&kit){const St=stops(Q,W.stops,kit,S?S.name:fromKey,W.name||W.id);Q.stops=St.stops;if(St.gaps.length)Q.gaps=St.gaps;St.errors.forEach(e=>out.errors.push(e));}
  out.ways.push(Q);}}
/* BRIDGES (42b-world-bridges.js, the owner 2026-11-11): a region that asks (SITE_SPEC.bridges: true or the planner's
   options) has every road and link it lays bridged where it crosses a named river: the road's heights over the water lifted
   to a deck (its `spans`), the bridges in the plan's `bridges` (BRIDGE records). Opt-in: the other regions' plans are
   unchanged */
function bridged(R,spec,out,culture){if(typeof BRIDGES==='undefined'){out.errors.push(R.id+': bridges asked for, but core/world 42b is not loaded');return R;}
 const o=Object.assign({},spec.bridges===true?{}:spec.bridges,{culture:culture||(spec.bridges&&spec.bridges.culture)||null}),B=BRIDGES.plan(R,o);
 B.errors.forEach(e=>out.errors.push(e));(out.bridges||(out.bridges=[])).push(...B.bridges);
 const Q=Object.assign({},R,{pts:B.road.pts});if(B.spans.length)Q.spans=B.spans.map(x=>x.slice());return Q;}
/* a link that follows a line (a link's `guide`: [[px, py]] on the 5.1 canvas, the spec's own) or a route of the map's network (a link's `net`: the id of a route in WORLD_NET, the Ancient network's
   routes, openworld/network-proposal/net51.json, in 5.1 px): its via points are that route's line in the region's frame,
   one every `via` m, instead of the straight line between the towns */
function netPath(id){const N=typeof WORLD_NET!=='undefined'&&WORLD_NET&&WORLD_NET.routes&&WORLD_NET.routes[id];if(!N)return null;
 const F=WORLD_DATA.meta.frame,ox=F.origin_px[0],oy=F.origin_px[1];return N.px.map(p=>[(p[0]-ox)*2000,(p[1]-oy)*2000]);}
/* the stops along a link (a link's {stops: {every, inn, rest, culture, setback, look, drop}}): an inn (`inn`, a kit key)
   every `every` m of road and a rest stop (`rest`) halfway between, none in the last quarter of `every` before a town
   (the towns are the ends' stops). Each stands beside the road on good ground (KSITES.groundOk at its corners and
   middle, the ground under it falling no more than `drop` m), its front to the road, `setback` m off the shoulder, with
   a lane to the carriageway; it is searched along the road (100 m steps out to `look` m either way) and on either side,
   the sides taken in turn. STOP {id: '<link>/stop/<n>', kind: 'inn'|'rest', name, culture, at_m (along the road from
   its first town), side, x, z, staff, records: [{id, key, role, x, z, ry, w, d, h}], lane: {w, pts}} */
/* a link kept inside the region (a link's {keep: true, via (m, 8000)}): the router's coarse pass searches the whole box
   and may leave a narrow cut (the Iziz cluster's corridors: 24 km off the line), so the link is routed in hops between
   points on the straight line every `via` m, and its fine pass may not leave the polygon (ROADS.route opts.avoid). The
   hops' lines are joined end to end; a hop's grade is held within it */
function keptRoute(A,B,o){let n;const via=o.via==null?8000:o.via,r=o.r==null?2000:o.r,L=Math.hypot(B.x-A.x,B.z-A.z),rB=o.rB==null?r:o.rB,
  span=o.rB==null?L-2*r:L-r-o.rB;n=Math.max(1,Math.round(span/via));   /* o.rB: the far end's reach (a way's point, 0); absent, both ends r, as before */
 const W=[];for(let k=0;k<=n;k++){const t=(r+span*k/n)/L;W.push({x:A.x+(B.x-A.x)*t,z:A.z+(B.z-A.z)*t});}
 const F0=WORLD_DATA.meta.frame,NP=o.guide?o.guide.map(q=>[(q[0]-F0.origin_px[0])*2000,(q[1]-F0.origin_px[1])*2000]):o.net?netPath(o.net):null;   /* `guide`: a line in 5.1 px given by the spec (up a valley the straight line would leave), `net`: a network route */
 if(NP){/* the network's line (`net`) or spec `guide`: its points inside the cut, oriented A to B, resampled every `via` m, the ends at the towns */
  let pts=NP.filter(q=>WORLD.inside(q[0],q[1]));
  if(o.guide&&pts.length>=1)pts=[[A.x,A.z]].concat(pts,[[B.x,B.z]]);
  if(pts.length>1){if(Math.hypot(pts[0][0]-A.x,pts[0][1]-A.z)>Math.hypot(pts[pts.length-1][0]-A.x,pts[pts.length-1][1]-A.z))pts.reverse();
   const c=[0];for(let i=1;i<pts.length;i++)c.push(c[i-1]+Math.hypot(pts[i][0]-pts[i-1][0],pts[i][1]-pts[i-1][1]));const T=c[c.length-1];
   W.length=0;W.push({x:A.x,z:A.z});for(let d=via;d<T-via/2;d+=via){let i=1;while(i<c.length-1&&c[i]<d)i++;const t=(d-c[i-1])/((c[i]-c[i-1])>0?(c[i]-c[i-1]):1);
    const x=pts[i-1][0]+(pts[i][0]-pts[i-1][0])*t,z=pts[i-1][1]+(pts[i][1]-pts[i-1][1])*t;if(Math.hypot(x-A.x,z-A.z)>r&&Math.hypot(x-B.x,z-B.z)>rB)W.push({x,z});}
   W.push({x:B.x,z:B.z});n=W.length-1;}}   /* no point of the route inside the cut: the straight line, as before */
 /* nor run down a river's bed (a cell with a named river's channel at its middle or 80 m to any side: the road crosses a
    river in one step between two cells, on a causeway, but never lies along it, burying it) */
 const RW=WORLD.riverWater,wetAt=(x,z)=>RW?[[0,0],[80,0],[-80,0],[0,80],[0,-80]].some(o=>RW(x+o[0],z+o[1])>-1e8):false;
 /* a bridged region (SITE_SPEC.bridges) lets the road cross the rivers' bands: the router's own price on water (40 times
    its length) makes it cross square rather than run along a bed, and 42b bridges the crossing */
 const out={pts:[],length_m:0,maxGrade:0,hw:null},avoid=o.bridged?(x,z)=>!WORLD.inside(x,z):(x,z)=>!WORLD.inside(x,z)||wetAt(x,z);
 const ropt={avoid,kind:o.kind,grade:o.grade,hw:o.hw};
 if(o.bridged){
  /* a via point in a cul-de-sac (a terrace the next hop must leave the way the last one came: the map's line is coarser
     than the ground) makes the road run in and back out over itself, two levels on one spot that no ground can hold.
     Such a via point is dropped and its two hops routed as one, until no hop doubles back on the one before */
  const V=[{name:A.id,x:A.x,z:A.z,r}].concat(W.slice(1,n).map((w,k)=>({name:A.id+'/via/'+(k+1),x:w.x,z:w.z,r:0}))).concat([{name:B.id,x:B.x,z:B.z,r:rB}]);
  const hop=(a,b)=>{const R=ROADS.route(a,b,ropt);return R&&R.pts&&R.pts.length>1?R:null;};
  const Hs=[];for(let k=0;k<V.length-1;k++){const R=hop(V[k],V[k+1]);if(!R)return null;Hs.push(R);}
  const doubles=(R1,R2,at)=>{const far=p=>Math.hypot(p[0]-at.x,p[1]-at.z)>300,P1=R1.pts.filter(far),P2=R2.pts.filter(far);
   for(let i=0;i<P2.length;i+=2)for(let j=0;j<P1.length;j+=2)if(Math.abs(P2[i][0]-P1[j][0])<40&&Math.abs(P2[i][1]-P1[j][1])<40)return true;return false;};
  for(let guard=0;guard<40;guard++){let k=1;for(;k<Hs.length;k++)if(doubles(Hs[k-1],Hs[k],V[k]))break;if(k>=Hs.length)break;
   const R=hop(V[k-1],V[k+1]);if(!R)return null;V.splice(k,1);Hs.splice(k-1,2,R);}
  for(const R of Hs){const P=out.pts.length?R.pts.filter((p,i)=>i>0||Math.hypot(p[0]-out.pts[out.pts.length-1][0],p[1]-out.pts[out.pts.length-1][1])>1):R.pts;
   out.pts.push(...P);out.length_m+=R.length_m;out.maxGrade=Math.max(out.maxGrade,R.maxGrade||0);
   if(out.hw==null)out.hw=R.hw;if(R.kind&&!out.kind)out.kind=R.kind;if(R.grade!=null&&out.grade==null)out.grade=R.grade;}
  holdGrade(out.pts,out.grade==null?.08:out.grade);
  return out;}
 for(let k=0;k<n;k++){const a=k?{name:A.id+'/via/'+k,x:W[k].x,z:W[k].z,r:0}:{name:A.id,x:A.x,z:A.z,r},
   b=k<n-1?{name:A.id+'/via/'+(k+1),x:W[k+1].x,z:W[k+1].z,r:0}:{name:B.id,x:B.x,z:B.z,r:rB};
  const R=ROADS.route(a,b,ropt);if(!R||!R.pts||R.pts.length<2)return null;
  const P=out.pts.length?R.pts.filter((p,i)=>i>0||Math.hypot(p[0]-out.pts[out.pts.length-1][0],p[1]-out.pts[out.pts.length-1][1])>1):R.pts;
  out.pts.push(...P);out.length_m+=R.length_m;out.maxGrade=Math.max(out.maxGrade,R.maxGrade||0);
  if(out.hw==null)out.hw=R.hw;if(R.kind&&!out.kind)out.kind=R.kind;if(R.grade!=null&&out.grade==null)out.grade=R.grade;}
 holdGrade(out.pts,out.grade==null?.08:out.grade);
 return out;}
/* the joins between a kept link's hops: each hop pins its two ends to the land there (42's route, e[0] and e[n-1]), and the
   next hop's first point is a grid cell a few metres from the last one's end (kept when over 1 m away), so on a steep
   slope the join was a step at the land's own grade (the Iziz cluster's Mav's Refuge-Girder link, 2026-11-30: 1.79 m over
   5.7 m, 31.4 %). Each hop holds its own grade; this holds the joined line's: an interior point under the ruling grade from
   a neighbour is raised to it (forward, then back: the upper envelope, exact in two passes), never lowered, so no point
   drops toward the water a hop's causeway rides over; the two ends stay where the router pinned them. P: [[x, z, e]] */
function holdGrade(P,rg){const n=P.length;if(n<3)return P;const d=[0];for(let i=1;i<n;i++)d.push(Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]));
 for(let i=1;i<n-1;i++){const lo=P[i-1][2]-rg*d[i];if(P[i][2]<lo)P[i][2]=lo;}
 for(let i=n-2;i>0;i--){const lo=P[i+1][2]-rg*d[i+1];if(P[i][2]<lo)P[i][2]=lo;}
 return P;}
const STOP_STAFF={inn:12,rest:4};
function segDist(P,x,z,i0,i1){let best=1e18;for(let i=Math.max(1,i0);i<=Math.min(P.length-1,i1);i++){const a=P[i-1],b=P[i],ex=b[0]-a[0],ez=b[1]-a[1],L2=ex*ex+ez*ez>0?ex*ex+ez*ez:1,
  t=Math.max(0,Math.min(1,((x-a[0])*ex+(z-a[1])*ez)/L2)),d=Math.hypot(x-a[0]-ex*t,z-a[1]-ez*t);if(d<best)best=d;}return best;}
function boxPts(x,z,ry,w,d){const c=Math.cos(ry),s=Math.sin(ry),u=[c*w/2,-s*w/2],v=[s*d/2,c*d/2];
 return[[x,z],[x-u[0]-v[0],z-u[1]-v[1]],[x+u[0]-v[0],z+u[1]-v[1]],[x+u[0]+v[0],z+u[1]+v[1]],[x-u[0]+v[0],z-u[1]+v[1]]];}
function stops(Lk,S,kit,fromName,toName){const out=[],errors=[],gaps=[],P=Lk.pts,hw=Lk.hw,every=S.every==null?25000:S.every,set=S.setback==null?8:S.setback,
  look=S.look==null?3000:S.look,drop=S.drop==null?4:S.drop;
 const cum=[0];for(let i=1;i<P.length;i++)cum.push(cum[i-1]+Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]));const L=cum[cum.length-1];
 const along=d=>{let lo=1,hi=P.length-1;while(lo<hi){const m=(lo+hi)>>1;if(cum[m]<d)lo=m+1;else hi=m;}
  const a=P[lo-1],b=P[lo],sl=(cum[lo]-cum[lo-1])>0?(cum[lo]-cum[lo-1]):1,t=Math.max(0,Math.min(1,(d-cum[lo-1])/sl));return{x:a[0]+(b[0]-a[0])*t,z:a[1]+(b[1]-a[1])*t,tx:(b[0]-a[0])/sl,tz:(b[1]-a[1])/sl,i:lo};};
 for(let k=1;k*every/2<L-every/4;k++){const kind=k%2?'rest':'inn',key=S[kind],D=key&&kit.dims(key,0),id=Lk.id+'/stop/'+k;
  if(!D){errors.push(id+': no box for '+key);continue;}
  const first=k%4<2?1:-1;let got=null;
  /* the ground under it may fall `drop` m; failing that anywhere in reach, twice that (the footing is deeper) */
  for(const dropK of [drop,drop*2])for(let dd=0;dd<=look&&!got;dd+=100)for(const sg of dd?[1,-1]:[1])for(const side of [first,-first]){if(got)break;
   const d0=k*every/2+sg*dd;if(d0<every/4||d0>L-every/4)continue;
   const p=along(d0),nx=-p.tz,nz=p.tx,off=hw+set+D.d/2,x=p.x+side*nx*off,z=p.z+side*nz*off,ry=Math.atan2(-side*nx,-side*nz);
   const B=boxPts(x,z,ry,D.w,D.d);if(!B.every(q=>groundOk(q[0],q[1])))continue;
   const hs=B.map(q=>HL(q[0],q[1]));if(Math.max.apply(null,hs)-Math.min.apply(null,hs)>dropK)continue;
   if(!B.every(q=>segDist(P,q[0],q[1],p.i-80,p.i+80)>hw+2))continue;
   got={d:d0,p,x,z,ry,side,nx,nz};}
  if(!got){gaps.push({id,kind,at_m:Math.round(k*every/2),why:'no good ground within '+look+' m along the road (water, a slope, the edge of the region)'});continue;}
  const g=got,km=Math.round(g.d/1000),fx=g.x-g.side*g.nx*D.d/2,fz=g.z-g.side*g.nz*D.d/2,ex=g.p.x+g.side*g.nx*hw,ez=g.p.z+g.side*g.nz*hw;
  out.push({id,kind,name:(kind==='inn'?'the caravanserai':'the rest stop')+' at km '+km+' from '+fromName+' to '+toName,culture:S.culture||null,
   at_m:Math.round(g.d),side:g.side,x:r2(g.x),z:r2(g.z),staff:STOP_STAFF[kind],
   records:[{id:id+'/b',key,role:kind,x:r2(g.x),z:r2(g.z),ry:Math.round(g.ry*1e4)/1e4,w:D.w,d:D.d,h:D.h}],
   lane:{w:kind==='inn'?6:4,pts:[[r2(fx),r2(fz)],[r2(ex),r2(ez)]]}});}
 return{stops:out,errors,gaps};}
/* one road from a point (a camp's gate, a village's lane end) to a site, as a record: the router starts on its own grid,
   so the road begins at the point itself, its height there held to the road's grade from the router's first point (the
   ground is shaped to the road) */
function road(n,siteId,fromId,at,to,hw,ro){const opts=(ro&&(ro.kind!=null||ro.grade!=null||ro.hw!=null))?ro:undefined;
 const R=ROADS.route({name:fromId,x:at.x,z:at.z,r:0},to,opts);
 if(!R||!R.pts||R.pts.length<2)return null;
 const rest=R.pts.filter(p=>Math.hypot(p[0]-at.x,p[1]-at.z)>1);
 /* the router's first grid point can lie behind the start (the next point nearer the start than it): a spur that doubles
    back, whose two carriageways the ground cannot both lie on (Qiblai's first village, 2026-11-11): drop it */
 while(rest.length>2&&Math.hypot(rest[1][0]-at.x,rest[1][1]-at.z)<Math.hypot(rest[0][0]-at.x,rest[0][1]-at.z))rest.shift();
 const p1=rest[0],d1=Math.hypot(p1[0]-at.x,p1[1]-at.z),e1=p1[2]==null?HL(p1[0],p1[1]):p1[2];
 const rg=R.grade==null?.08:R.grade,g=(rg*.9375)*d1,eg=e1+Math.max(-g,Math.min(g,HL(at.x,at.z)-e1));
 const pts=[[at.x,at.z,eg]].concat(rest);
 const out={id:siteId+'/road/'+n,from:fromId,to:siteId,hw:hw==null?R.hw:hw,pts:pts.map(p=>[r2(p[0]),r2(p[1]),r2(p[2]==null?0:p[2])]),
  length_m:Math.round(R.length_m),maxGrade:Math.round((R.maxGrade||0)*1e4)/1e4};
 if(R.kind)out.kind=R.kind;if(R.grade!=null)out.grade=R.grade;
 return out;}
/* A VILLAGE LAID BY ITS OWN PAGE (a hamlet's `laid`, opt-in, 2026-11-22: Gihon's Landing, settlements/gihon/src/43-gh-landing.js
   on core/city, over core/hamlet's 500; settlements/gihon/bake_landing.js writes it). Hs.laid: {records: [{id, key, v, kind, role,
   x, z, ry, w, d, h, people?, on?, deck?, len?}], lanes: [{id, w, main, pts}], end: [x, z] (where its road starts), census: {pop}}
   in metres from its own origin, which stands at Hs.px (the 5.1 canvas) or the site's offset Hs.near, moved by Hs.shift [dx, dz]
   and turned by Hs.turn (degrees, clockwise seen from above) round itself. Nothing is searched or laid again: each record is
   kept where the world's ground takes it and dropped where it does not (the village's `dropped`: the laid ids), so the plan says
   what the world lacks. On land: KSITES.groundOk at its corners and middle. `on: 'water'`: a pier's run or its light stands
   from the bed, its deck `deck` m over the water, where the ground under its middle is below its deck; a boat (kind 'boat')
   floats where there is water under its middle. `level` is the water those records stand on (88s seats them on it). */
function laidOk(r){const x=r.x,z=r.z;if(r.on==='water'){const w=WORLD.water(x,z),h=HL(x,z);return w>-1e8&&(r.kind==='boat'?w>h+.5:h<w+r.deck-.3);}
 return boxPts(x,z,r.ry,r.w,r.d).every(p=>groundOk(p[0],p[1]));}
function laidVillage(id,Hs,S,SP){const L=Hs.laid,o=Hs.px?WORLD.fromPx(Hs.px[0],Hs.px[1]):[S.x+(Hs.near||[0,0])[0],S.z+(Hs.near||[0,0])[1]],sh=Hs.shift||[0,0];
 const ox=o[0]+sh[0],oz=o[1]+sh[1],a=(Hs.turn||0)*Math.PI/180,ca=Math.cos(a),sa=Math.sin(a),P=p=>[r2(p[0]*ca-p[1]*sa+ox),r2(p[0]*sa+p[1]*ca+oz)];
 const records=[],dropped=[];let level=null,pop=0,households=0;
 for(const r of L.records){const [x,z]=P([r.x,r.z]),q={id:id+'/'+r.id,key:r.key,role:r.role,kind:r.kind,pending:false,x,z,ry:Math.round((r.ry-a)*1e4)/1e4,w:r.w,d:r.d,h:r.h};
  if(r.on==='water'){q.on='water';q.deck=r.deck;if(r.len)q.len=r.len;}
  if(!laidOk(q)){dropped.push(r.id);continue;}
  if(q.on)level=Math.max(level==null?-1e9:level,WORLD.water(x,z));
  records.push(q);pop+=r.people||0;if(r.kind==='house')households++;}
 const end=P(L.end);
 return{id,name:Hs.name||'a laid village',focus:Hs.focus||'laid',culture:Hs.culture||SP.culture,site:{x:r2(ox),z:r2(oz)},end:{x:end[0],z:end[1]},
  census:{pop,households},green:null,records,
  lanes:L.lanes.map(l=>({id:id+'/'+l.id,w:l.w,main:!!l.main,pts:l.pts.map(P)})),error:records.length?null:'no record on the world\'s ground',
  laid:L.from||true,turn:Hs.turn||0,level:level==null?null:r2(level),dropped};}
const HAMLET_R=120;   /* a village's ground: core/hamlet wants a 45 m disc of good ground at its green; its houses, lanes and works reach farther */
function hash(P){const s=JSON.stringify(P,(k,v)=>k==='hash'||k==='log'||k==='ms'?undefined:v);let h=0x811c9dc5;
 for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,0x01000193)>>>0;}return('00000000'+h.toString(16)).slice(-8);}
/* the plan against the world as it stands (a stale bake, ground that moved): every camp whole, its records on good
   ground and apart (KCAMP.check), each road's ends at its camp's gate and within the site's reach */
/* a pitched tent camp (48w, version 2): whole (nothing short), its tents and its escort's no two within half a metre (KCAMP's
   oriented boxes), each box's corners on good ground */
function tentCheck(C,problems,counts,ok){counts.camps++;counts.tents=(counts.tents==null?0:counts.tents)+1;const R=C.records.concat(C.escort?C.escort.records:[]);counts.records+=R.length;
 const sh=C.short.concat(C.escort?C.escort.short:[]);if(sh.length)problems.push(C.id+': not pitched '+sh.join(','));let ov=0,off=0;
 for(let i=0;i<R.length;i++){for(let j=i+1;j<R.length;j++)if(KCAMP.overlaps(R[i],R[j],.5))ov++;if(!KCAMP.box(R[i],0).every(q=>ok(q[0],q[1])))off++;}
 if(ov)problems.push(C.id+': '+ov+' overlapping tents');if(off)problems.push(C.id+': '+off+' tents off good ground');if(!R.length)problems.push(C.id+': no tent');}
function check(P,opt){opt=opt||{};const problems=[],counts={sites:0,camps:0,records:0,roads:0};
 for(const C of P.camps||[])tentCheck(C,problems,counts,opt.groundOk||groundOkRec);
 for(const S of P.sites){counts.sites++;
  for(const C of S.camps){if(C.kind){tentCheck(C,problems,counts,opt.groundOk||groundOkRec);continue;}
   counts.camps++;counts.records+=C.records.length;
   if(C.short.length)problems.push(C.id+': not pitched '+C.short.join(','));
   const k=KCAMP.check({records:C.records,hedge:C.hedge},{ok:opt.groundOk||groundOkRec});
   if(k.overlaps)problems.push(C.id+': '+k.overlaps+' overlapping boxes');if(k.offGround)problems.push(C.id+': '+k.offGround+' boxes off good ground');
   if(k.outside)problems.push(C.id+': '+k.outside+' boxes outside its hedge');
   if(!(C.census.pop>=10&&C.census.households>0))problems.push(C.id+': '+C.census.pop+' people in '+C.census.households+' households');}
  for(const V of S.hamlets||[]){counts.hamlets=(counts.hamlets||0)+1;counts.records+=V.records.length;
   if(V.error)problems.push(V.id+': '+V.error);
   /* the generator's own rules (core/hamlet's test): no two boxes overlap (touching allowed), each box's corners and
      centre on good ground */
   /* a laid village's records on the water (laidVillage): its own rule, and apart from the boxes on land */
   const wet=V.records.filter(r=>r.on),wbad=wet.filter(r=>!laidOk(r)).length;if(wbad)problems.push(V.id+': '+wbad+' records on the water with no water for them');
   const ok=opt.groundOk||groundOkRec,RS=(wet.length?V.records.filter(r=>!r.on):V.records).map(r=>KHAMLET.rect(r.x,r.z,Math.cos(r.ry),-Math.sin(r.ry),r.w,r.d));let ov=0,off=0;
   for(let i=0;i<RS.length;i++){for(let j=i+1;j<RS.length;j++)if(KHAMLET.overlap(RS[i],RS[j],0))ov++;
    if(!KHAMLET.corners(RS[i]).concat([[RS[i].x,RS[i].z]]).every(q=>ok(q[0],q[1])))off++;}
   if(ov)problems.push(V.id+': '+ov+' overlapping boxes');if(off)problems.push(V.id+': '+off+' boxes off good ground');
   if(!(V.census.pop>0&&V.records.length>0))problems.push(V.id+': '+V.census.pop+' people, '+V.records.length+' buildings');}
  for(const R of S.roads){counts.roads++;const a=R.pts[0],C=S.camps.find(c=>c.id===R.from),V=(S.hamlets||[]).find(h=>h.id===R.from),p=C?C.gate:V?V.end:null;
   if(!p||Math.hypot(a[0]-p.x,a[1]-p.z)>5)problems.push(R.id+': does not start at its '+(V?'village\'s lane end':'camp\'s gate'));}
  /* its channels: every road of the site that meets one crosses it on a crossing, the site's point on its footbridge where
     the course passes it, and no building of the site within its walls */
  for(const C of S.channels||[]){counts.channels=(counts.channels||0)+1;counts.crossings=(counts.crossings||0)+C.crossings.length;
   for(const R of S.roads)for(let i=0;i<R.pts.length-1;i++)for(let j=0;j<C.pts.length-1;j++){const q=segX(R.pts[i],R.pts[i+1],C.pts[j],C.pts[j+1]);
    if(q&&!C.crossings.some(k=>k.road===R.id&&Math.hypot(k.x-q[0],k.z-q[1])<1))problems.push(C.id+': '+R.id+' meets it with no crossing');}
   if(nearOn(C.pts,S.x,S.z).d<=C.bank&&!C.crossings.some(k=>k.at==='pin'))problems.push(C.id+': the site\'s point stands in it with no footbridge');
   const inC=[];for(const V of (S.hamlets||[]).concat(S.camps))for(const r of V.records||[])if(!r.on&&nearOn(C.pts,r.x,r.z).d<C.bank+Math.hypot(r.w,r.d)/2)inC.push(r.id);
   if(inC.length)problems.push(C.id+': '+inC.length+' buildings within its walls ('+inC.slice(0,3).join(', ')+')');}}
 for(const L of P.links||[]){counts.links=(counts.links||0)+1;const A=P.sites.find(s=>s.id===L.from),B=P.sites.find(s=>s.id===L.to),a=L.pts[0],b=L.pts[L.pts.length-1];
  if(!A||!B||Math.hypot(a[0]-A.x,a[1]-A.z)>4000||Math.hypot(b[0]-B.x,b[1]-B.z)>4000)problems.push(L.id+': its ends are not at its towns');
  /* its stops: each building on good ground at its corners and middle and clear of the carriageway */
  for(const St of L.stops||[]){counts.stops=(counts.stops||0)+1;
   for(const r of St.records){counts.records++;const B=boxPts(r.x,r.z,r.ry,r.w,r.d);
    if(!B.every(q=>(opt.groundOk||groundOkRec)(q[0],q[1])))problems.push(St.id+': off good ground');
    if(!B.every(q=>segDist(L.pts,q[0],q[1],1,L.pts.length-1)>L.hw+1))problems.push(St.id+': on the road');}}}
 /* the ways (spec.ways): each starts at its village's lane end, its point start, or within its site's reach, and ends at its end (the point, or the cut's edge) */
 for(const Wy of P.ways||[]){counts.ways=(counts.ways==null?0:counts.ways)+1;const S=P.sites.find(s=>s.id===Wy.from),H=Wy.start&&S?(S.hamlets||[]).find(h=>h.id===Wy.start):null,a=Wy.pts[0],b=Wy.pts[Wy.pts.length-1];
  const pt=Wy.startAt||Wy.fromAt,Tsite=Wy.to&&Wy.to.site?P.sites.find(s=>s.id===Wy.to.site):null;
  if(pt){if(Math.hypot(a[0]-pt.x,a[1]-pt.z)>50)problems.push(Wy.id+': does not start at its point');}
  else if(!S||(H?Math.hypot(a[0]-H.end.x,a[1]-H.end.z)>50:Math.hypot(a[0]-S.x,a[1]-S.z)>4000))problems.push(Wy.id+': does not start at '+(H?'its village':'its town'));
  if(Math.hypot(b[0]-Wy.end.x,b[1]-Wy.end.z)>(Tsite&&!Wy.shortEnd?4000:50))problems.push(Wy.id+': does not reach its end');
  for(const St of Wy.stops||[]){counts.stops=(counts.stops==null?0:counts.stops)+1;
   for(const r of St.records){counts.records++;const B=boxPts(r.x,r.z,r.ry,r.w,r.d);
    if(!B.every(q=>(opt.groundOk||groundOkRec)(q[0],q[1])))problems.push(St.id+': off good ground');
    if(!B.every(q=>segDist(Wy.pts,q[0],q[1],1,Wy.pts.length-1)>Wy.hw+1))problems.push(St.id+': on the road');}}}
 /* the bridges (42b): every span has its bridge, every deck clears its water, the grade held, the piers on the ground */
 if(P.bridges&&typeof BRIDGES!=='undefined'){const all=P.sites.flatMap(S=>S.roads).concat(P.links||[]).concat(P.ways||[]),K=BRIDGES.check(all,P.bridges);
  counts.bridges=K.counts.bridges;counts.spans=K.counts.spans;counts.piers=K.counts.piers;K.problems.forEach(q=>problems.push(q));}
 /* the hazards (48h) and fixtures (48f), when present on a version 3 plan */
 if((P.hazards||P.hazardWays)&&typeof WHAZ!=='undefined'){const Hk=WHAZ.check(P,opt);counts.hazards=Hk.counts.hazards;counts.hazardWays=Hk.counts.ways;Hk.problems.forEach(q=>problems.push(q));}
 if(P.fixtures&&typeof WFIX!=='undefined'){const Fk=WFIX.check(P,opt);counts.fixtures=Fk.counts.fixtures;counts.fixtureSlots=Fk.counts.slots;Fk.problems.forEach(q=>problems.push(q));}
 return{ok:!problems.length,problems,counts};}
return{VERSION:3,SLOPE,groundOk,discOk,siteFor,plan,hash,check,slopeAt,holdGrade,coreOf,channelAt};})();
