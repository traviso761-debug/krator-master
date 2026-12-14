/* ================================================================= TIN-SKULLS: the Launch's crash and its wreckage field (88u)
   [G data]: plain records and pure functions; no three.js, no DOM. The owner, 2026-12-14: "model a launch arcology
   crash-landing and design a wreckage field based on its trajectory that accounts for all parts of its structure ... sections
   of the curved hull plates being an overhang that keeps homes underneath cooler ... the cockpit/bridge toward one end of the
   field and the engines at the other".
   THE VEHICLE is kits/ancients/src/87-launch.js's group P (what leaves the pad; the gantry, masts, collar and apron stay):
   the blast skirt (rim r 242 at y 44, springing at y 130), the thrust plug (r 150 at y 94) and seven bells, the body (y 88-600,
   87's own rB profile, sixteen stringers, 32 m cornice bands, storeys on 7.4 m, six terraces at 152 ... 532 projecting
   17/20/16/13/10/8 m), the payload shroud (y 600-800: barrel to 660, then ogive; four panels on latch bands) and the pilot
   mast to 838. 87 draws no bridge; THE BRIDGE here is the command deck in the shroud's barrel (y 610-655) under the ogive,
   where a vehicle-city would steer from (a reading, flagged in PLAN.md).
   THE CRASH (the owner, 2026-12-14: "nose first from orbit ... at an oblique angle"; the numbers below are the model's): it came
   in from orbit nose first on a shallow slant, 280 m/s at the ground on an 8 degree path. In the last of the entry the air
   tore off what stood out of the stack, the six terraces (fins at that speed) and two of the shroud's four panels: they fall
   short of the impact. The nose struck first and dug an oblique gouge, longer than wide; the shroud crushed back on itself with
   the bridge in its barrel and stopped in the gouge's far wall, the top of the body accordioning against it. The stack broke
   at its joints and pivoted on over the buried nose: each section was released at a share of the impact speed that grows
   with its distance from the nose, hopped, then slid to rest on its friction. The engine block, at the far end of the stack
   and the heaviest thing in it, ploughed furthest: the bridge is at the gouge, the engines end the field. While a body
   section slides it sheds hull panels (one or two stringer bays by a cornice band) all along its path; a panel comes to rest
   as a vault (concave down, both long edges in the sand), leaning (one edge in, the other on a ridge of debris) or flat. The
   vaults and the leans with head room are OVERHANGS: shade a household can build under.
   EVERY PART IS ACCOUNTED FOR: each part of the inventory (and each of the body's 256 bay plates) ends in exactly one place
   (a piece of the field, the crater's fused floor, or the dust the burn and the plough made), and the masses sum to the
   vehicle's (TSCRASH.audit()).
   Field frame: s metres along the path from the first impact (the gouge's centre at s 0; what the air took lies at s < 0), n
   metres to its left; a piece's
   yaw is its long axis from the path. Test: node kits/tin-skulls/tests/test-tscrash.js. */
const TSCRASH=(function(){
 'use strict';
 const r1=v=>Math.round(v*10)/10,r2=v=>Math.round(v*100)/100;
 const KR=(typeof KRAND!=='undefined')?KRAND:(typeof globalThis!=='undefined'&&globalThis.KRAND)?globalThis.KRAND:null;
 const SEED=9590;
 const U=(...k)=>KR.unit(KR.hash(SEED,...k));
 const G=9.81,TAU=Math.PI*2;

 /* ---------------------------------------------------------------- the vehicle, as 87 measures it */
 const V={BY0:88,BY1:600,SKRO:242,SKY0:44,SKY1:130,PLGY:94,SY0:600,SBAR:660,SY1:800,STIP:838,
  TERR:[152,228,304,380,456,532],TPR:[17,20,16,13,10,8],storey:7.4,band:32,stringers:16,
  bellC:{r0:10,r1:30,yt:94,yb:52},bell:{r0:7,r1:24,yt:94,yb:56,n:6,ring:86},bridge:{y0:610,y1:655}};
 const bt=y=>Math.min(1,Math.max(0,(y-V.BY0)/(V.BY1-V.BY0)));
 const rB=y=>{const t=bt(y);return(116-58*Math.pow(t,1.06))*(1+.055*Math.exp(-Math.pow((t-.20)/.14,2)))*(1-.042*Math.exp(-Math.pow((t-.55)/.12,2)));};
 const rS=y=>{if(y<=V.SBAR)return 62+(57.5-62)*Math.min(1,Math.max(0,(y-V.SY0)/(V.SBAR-V.SY0)));
  const t=Math.min(1,Math.max(0,(y-V.SBAR)/(V.SY1-V.SBAR)));return 57.5*Math.pow(Math.max(0,1-t*t),.55);};
 /* areal and line densities (t/m2, t/m): the Ancients' white composite skin 0.4 m thick; a storey's floor with its fit-out;
    a stringer; the skirt and plug as heavy plate; a bell's wall with its pumps; a terrace's deck and parapet; the shroud's skin */
 const RHO={skin:.9,floor:.45,stringer:25,skirt:1.2,plug:2.6,bell:4.0,terrace:1.4,shroud:.6,mast:6,bridge:9000};

 /* ---------------------------------------------------------------- the inventory: every part, with its mass (t) */
 function frustumSide(ra,rb,h){return Math.PI*(ra+rb)*Math.hypot(ra-rb,h);}
 function bellArea(b){return frustumSide(b.r0,b.r1,b.yt-b.yb);}
 const PARTS=[];const part=(id,kind,y0,y1,t,o)=>{PARTS.push(Object.assign({id,kind,y0,y1,t:Math.round(t)},o||{}));};
 part('skirt','skirt',V.SKY0,V.SKY1,frustumSide(V.SKRO,rB(V.SKY1),V.SKY1-V.SKY0)*RHO.skirt);
 part('plug','plug',V.PLGY-6,V.PLGY+2,Math.PI*150*150*RHO.plug);
 part('bell-c','bell',V.bellC.yb,V.bellC.yt,bellArea(V.bellC)*RHO.bell);
 for(let k=0;k<V.bell.n;k++)part('bell-'+(k+1),'bell',V.bell.yb,V.bell.yt,bellArea(V.bell)*RHO.bell,{a:k*TAU/6+Math.PI/6});
 /* the body: the bay plates (16 a band), the storeys (floors), the stringers (one per 32 m band each) */
 const NB=Math.round((V.BY1-V.BY0)/V.band);   /* 16 bands */
 for(let b=0;b<NB;b++){const y0=V.BY0+b*V.band,y1=y0+V.band,r=(rB(y0)+rB(y1))/2,area=TAU*r*V.band/V.stringers;
  for(let k=0;k<V.stringers;k++)part('plate-'+b+'-'+k,'plate',y0,y1,area*RHO.skin,{band:b,bay:k,r:r2(r)});
  part('stringers-'+b,'stringer',y0,y1,V.stringers*V.band*RHO.stringer,{band:b});}
 for(let y=V.BY0+V.storey;y<V.BY1;y+=V.storey){const r=rB(y)*.94;part('floor-'+Math.round(y*10)/10,'floor',y,y+.6,Math.PI*r*r*RHO.floor);}
 V.TERR.forEach((y,i)=>{const r=rB(y);part('terrace-'+(i+1),'terrace',y-4.4,y,Math.PI*((r+V.TPR[i])**2-r*r)*RHO.terrace,{pr:V.TPR[i]});});
 /* the shroud: four panels (two stay on their latches), the bridge in its barrel, the pilot mast */
 {const area=frustumSide(62,57.5,V.SBAR-V.SY0);let og=0;const n=20;for(let i=0;i<n;i++){const ya=V.SBAR+(V.SY1-V.SBAR)*i/n,yb=V.SBAR+(V.SY1-V.SBAR)*(i+1)/n;og+=frustumSide(rS(ya),rS(yb),yb-ya);}
  for(let k=0;k<4;k++)part('shroud-panel-'+(k+1),'shroud',V.SY0,V.SY1,(area+og)/4*RHO.shroud,{panel:k});}
 part('bridge','bridge',V.bridge.y0,V.bridge.y1,RHO.bridge);
 part('pilot-mast','mast',V.SY1,V.STIP,(V.STIP-V.SY1)*RHO.mast);
 const MASS=PARTS.reduce((a,p)=>a+p.t,0);

 /* ---------------------------------------------------------------- the crash */
 const CRASH={v0:280,path:8*Math.PI/180,mu:{engine:.62,ring:.62,crumple:.9,terrace:.85,shroud:.48,panel:.75},
  /* the joints the stack broke at (heights): the nose (the shroud, the bridge, the mast) and the body above 540 crush into the
     gouge; the HQ section holds from 260 to 410; the engine block is everything below 140 */
  joints:[140,200,260,410,470,540],
  /* the share of each body band's skin that comes away while its section slides (the HQ section keeps most of its skin) */
  shed:{low:.5,hq:.12,high:.55},
  /* torn off by the air in the last of the entry, falling short of the impact: the terraces (fins at that speed) and two of the
     shroud's four panels, s metres before the gouge */
  air:{s0:-2600,s1:-300},
  dust:.03};   /* burnt and ploughed to dust: 3% of the body's skin and floors, spread along the path */
 const vh=CRASH.v0*Math.cos(CRASH.path),vz=CRASH.v0*Math.sin(CRASH.path),Ltot=V.STIP-V.SKY0;
 /* the release speed of a section by its distance from the nose: the nose stops in the gouge, and the stack behind it is
    stopped the less the further back it is (the body pivots over the buried nose and is flung on): f = 0.15 + 0.82 (d/L)^1.3 */
 const release=yc=>{const d=Math.max(0,V.STIP-yc)/Ltot;return .15+.82*Math.pow(d,1.3);};
 /* a released section hops (a share of the path's vertical speed, more the further back it rode), then slides */
 function travel(yc,mu){const f=release(yc),d=Math.max(0,V.STIP-yc)/Ltot,v=vh*f,w=vz*(.15+.5*d);
  const hop=2*v*w/G*.5,slide=v*v/(2*mu*G);return{f:r2(f),v:r1(v),hop:Math.round(hop),slide:Math.round(slide),d:Math.round(hop+slide)};}

 /* the sections that slide, nose end first: each ring, the HQ, then the engine block (the furthest from the nose) */
 const SECTIONS=[];
 {const J=[V.SKY0].concat(CRASH.joints);
  for(let i=J.length-2;i>=0;i--){const y0=J[i],y1=J[i+1],id=i===0?'engine':y0===260?'hq':'ring-'+y0+'-'+y1;
   SECTIONS.push({id,y0,y1,yc:(y0+y1)/2});}}
 const KN=CRASH.joints[CRASH.joints.length-1];   /* above this the body crushes into the gouge behind the nose */

 /* ---------------------------------------------------------------- the field */
 function build(){
  const F={pieces:[],dust:{t:0,parts:[]},crater:null,overhangs:[]},home={};
  const put=(p,piece)=>{if(home[p.id])throw new Error('part '+p.id+' placed twice');home[p.id]=piece.id;piece.parts.push(p.id);piece.t+=p.t;};
  const piece=(o)=>{const q=Object.assign({parts:[],t:0},o);F.pieces.push(q);return q;};
  const lat=(s,k,spread)=>Math.round(Math.abs(s)*Math.tan((U(k,1)-.5)*spread));
  const ycOf=p=>p.kind==='plate'||p.kind==='stringer'?(p.y0+p.y1)/2:p.kind==='terrace'?p.y1:p.y0;
  /* the gouge: the nose and the crushed top of the body driven in at a slant. Its energy is theirs; an oblique strike makes
     a furrow longer than it is wide (half again its width at 8 degrees and more) */
  const noseParts=PARTS.filter(p=>p.kind==='shroud'||p.kind==='bridge'||p.kind==='mast'||(ycOf(p)>=KN&&p.kind!=='terrace'));
  const Ek=.5*noseParts.reduce((a,p)=>a+p.t,0)*1000*CRASH.v0*CRASH.v0,ekt=Ek/4.184e12;
  const cr=Math.max(60*Math.cbrt(ekt),rS(V.SY0)*2.2);
  F.crater={s:0,n:0,r:Math.round(cr),long:Math.round(cr*(1+.6/Math.tan(CRASH.path*4))),depth:Math.round(Math.max(14,12*Math.cbrt(ekt))),
   rim:Math.round(Math.max(6,5*Math.cbrt(ekt))),energyKt:r1(ekt),oblique:r1(CRASH.path*180/Math.PI),
   note:'the spring rises in its floor: the nose broke the lake-bed clay over the aquifer'};
  /* the nose in the gouge's far wall: the shroud crushed back on itself, the bridge in its barrel, the mast bent under it.
     Two of its four panels stay on it; the other two went in the air */
  const nose=piece({id:'nose',zone:'bridge',kind:'shroud',s:Math.round(F.crater.long*.32),n:6,yaw:r2(.18),r:r1(rS(V.SY0)),bury:.55,
   note:'the nose driven in at a slant, the bridge in the barrel under the crushed ogive'});
  for(const p of PARTS.filter(q=>q.kind==='shroud'))if(p.panel===1||p.panel===3)put(p,nose);
  put(PARTS.find(p=>p.id==='bridge'),nose);put(PARTS.find(p=>p.id==='pilot-mast'),nose);
  /* the body above the last joint accordions into the gouge behind the nose */
  const crumple=piece({id:'crumple',zone:'crater',kind:'crumple',s:Math.round(F.crater.long*.55),n:-18,yaw:r2(.1),
   note:'the top storeys of the body accordioned against the nose: a ridge of plate, stringer and floor'});
  /* the air: the terraces and two shroud panels, torn off in the last of the entry, fall short of the gouge */
  for(const p of PARTS.filter(q=>q.kind==='terrace')){const s=Math.round(CRASH.air.s0+(CRASH.air.s1-CRASH.air.s0)*U(p.y0,8));
   put(p,piece({id:p.id,zone:'air',kind:'terrace',s,n:Math.round((U(p.y0,9)-.5)*700),yaw:r2((U(p.y0,10)-.5)*2.4),rest:'deck-tilted',
    pr:p.pr,arc:r2(.35+.25*U(p.y0,11)),note:'a torn arc of terrace that the air took off, its parapet and kiosks, a glazed gallery on two'}));}
  for(const p of PARTS.filter(q=>q.kind==='shroud'&&(q.panel===0||q.panel===2))){const s=Math.round(CRASH.air.s0*(.55+.4*U(p.panel,4)));
   put(p,piece({id:p.id,zone:'air',kind:'shroud-panel',s,n:Math.round((p.panel?1:-1)*(180+300*U(p.panel,5))),yaw:r2(U(p.panel,6)*Math.PI),rest:'vault',
    note:'a quarter of the shroud, peeled off by the air and fallen concave down'}));}
  /* the sections slide on, nose end first: release, hop, slide; each sheds panels along its path */
  const NBd=Math.round((V.BY1-V.BY0)/V.band);
  let prev=Math.round(F.crater.long*.55);
  for(const S of SECTIONS){
   const isEng=S.id==='engine',T=travel(S.yc,isEng?CRASH.mu.engine:CRASH.mu.ring);
   const s1=Math.max(prev+120,Math.round(F.crater.long*.5+T.d)),s0=Math.round(F.crater.long*.5+T.hop*.3);prev=s1;
   const body=piece({id:isEng?'engine-block':S.id,zone:isEng?'engines':S.id==='hq'?'hq':'body',kind:isEng?'engine':'ring',
    s:s1,n:lat(s1,S.y0,.05),yaw:r2((U(S.y0,2)-.5)*.6),y0:S.y0,y1:S.y1,release:T,r:r1(isEng?V.SKRO:rB(S.yc)),
    bury:r2(isEng?.3:.32+.1*U(S.y0,3)),length:S.y1-S.y0,tilt:isEng?.3:0,
    note:isEng?'the engine block, the heaviest thing in the stack, ploughed furthest: the skirt dug in, the plug and bells to the sky':undefined});
   if(isEng)for(const p of PARTS)if(['skirt','plug','bell'].indexOf(p.kind)>=0)put(p,body);
   const inS=y=>y>=S.y0&&y<S.y1;
   for(const p of PARTS){if(p.kind==='stringer'&&inS((p.y0+p.y1)/2))put(p,body);if(p.kind==='floor'&&inS(p.y0))put(p,body);}
   /* the skin: per band, the bays this section keeps, the panels it sheds along the path */
   const shed=S.id==='hq'?CRASH.shed.hq:S.y1<=260?CRASH.shed.low:CRASH.shed.high;
   for(let b=0;b<NBd;b++){if(!inS(V.BY0+(b+.5)*V.band))continue;
    const plates=PARTS.filter(p=>p.kind==='plate'&&p.band===b);
    let k=0;while(k<plates.length){const span=1+Math.floor(U(b,k,10)*2),grp=plates.slice(k,k+span);k+=span;
     if(U(b,k,11)>=shed){grp.forEach(p=>put(p,body));continue;}
     const t=U(b,k,12),s=Math.round(s0+(s1-s0)*t),r=grp[0].r,ang=span*TAU/V.stringers,chord=2*r*Math.sin(ang/2),sag=r*(1-Math.cos(ang/2));
     const u=U(b,k,13),rest=u<.42?'vault':u<.72?'lean':'flat',lean=rest==='lean'?r2(.12+.23*U(b,k,14)):0,prop=r1(3+5*U(b,k,17));
     const sink=rest==='vault'?r2(.4+.8*U(b,k,15)):0,clear=rest==='vault'?r2(sag-sink):rest==='lean'?r2(Math.min(chord*Math.sin(lean),prop)-.3):0;
     const pc=piece({id:'panel-'+b+'-'+grp[0].bay,zone:'path',kind:'panel',s,n:lat(s,b*31+k,.16),yaw:r2(U(b,k,16)*Math.PI),rest,
      bays:span,chord:r1(chord),length:V.band,r:r1(r),sagitta:r2(sag),lean,prop:rest==='lean'?prop:0,sink,clear,from:S.id});
     grp.forEach(p=>put(p,pc));
     /* an overhang a household can live under: head room 2.4 m over at least half the chord */
     if((rest==='vault'||rest==='lean')&&clear>=3){const w=rest==='vault'?chord*Math.sqrt(Math.max(0,1-Math.pow(1-2.4/Math.max(2.4,sag-sink),2)))*.9:Math.min(chord,(clear+.3)/Math.max(.05,Math.sin(lean)))*Math.cos(lean)*(1-2.4/Math.max(2.4,clear+.3));
      if(w>=6)F.overhangs.push({id:'overhang-'+pc.id,piece:pc.id,s,n:pc.n,yaw:pc.yaw,rest,clear,shadeW:r1(w),shadeL:V.band,shadeArea:Math.round(w*V.band),
       homes:Math.floor(w/7)*Math.floor(V.band/9)});}}}}
  /* what is left above the last joint went into the crumple */
  for(const p of PARTS)if(!home[p.id])put(p,crumple);
  /* dust: a share of every body piece's mass (each part stays placed once; the dust is mass, not parts) */
  for(const q of F.pieces)if(q.kind==='ring'||q.kind==='crumple'){const d=Math.round(q.t*CRASH.dust);q.t-=d;F.dust.t+=d;F.dust.parts.push(q.id);}
  F.home=home;F.length=Math.max(...F.pieces.map(q=>q.s));F.start=Math.min(...F.pieces.map(q=>q.s));
  F.pieces.sort((a,b)=>a.s-b.s);
  return F;}
 const FIELD=build();

 /* ---------------------------------------------------------------- the audit: every part placed once, every tonne accounted */
 function audit(){const o=[];const placed=Object.keys(FIELD.home).length;
  if(placed!==PARTS.length)o.push(placed+' of '+PARTS.length+' parts placed: missing '+PARTS.filter(p=>!FIELD.home[p.id]).slice(0,5).map(p=>p.id).join(','));
  const sum=FIELD.pieces.reduce((a,q)=>a+q.t,0)+FIELD.dust.t;if(Math.abs(sum-MASS)>1)o.push('mass '+sum+' t of '+MASS+' t');
  const eng=FIELD.pieces.find(q=>q.id==='engine-block'),br=FIELD.pieces.find(q=>q.parts.indexOf('bridge')>=0);
  if(!(br.s>=0&&br.s<FIELD.crater.long))o.push('the bridge is not in the gouge');
  if(FIELD.pieces.some(q=>q.s>eng.s))o.push('something lies beyond the engines');
  if(eng.parts.filter(p=>/^(skirt|plug|bell)/.test(p)).length!==9)o.push('the engine block lost a bell');
  for(let i=1;i<SECTIONS.length;i++){const a=FIELD.pieces.find(q=>q.id===SECTIONS[i-1].id),b=FIELD.pieces.find(q=>q.id===(SECTIONS[i].id==='engine'?'engine-block':SECTIONS[i].id));
   if(a&&b&&a.s>b.s)o.push(a.id+' lies beyond '+b.id);}
  if(FIELD.pieces.some(q=>q.zone==='air'&&q.s>=0))o.push('a piece the air took lies past the gouge');
  return o;}

 /* a summary by zone (for the plan and the doc) */
 function zones(){const Z={};for(const q of FIELD.pieces){const z=Z[q.zone]||(Z[q.zone]={n:0,t:0,s0:1e9,s1:-1e9});z.n++;z.t+=q.t;z.s0=Math.min(z.s0,q.s);z.s1=Math.max(z.s1,q.s);}return Z;}
 const API={V,RHO,PARTS,MASS,CRASH,SECTIONS,FIELD,rB,rS,travel,release,audit,zones};
 /* the trail the rest of the kit reads (TSFIX.TRAIL) now comes from the model */
 const TF=(typeof TSFIX!=='undefined')?TSFIX:null;
 if(TF&&TF.TRAIL){const get=id=>FIELD.pieces.find(q=>q.id===id);
  TF.TRAIL.length=FIELD.length;TF.TRAIL.start=FIELD.start;TF.TRAIL.source='TSCRASH (88u)';
  TF.TRAIL.pieces=[{id:'crater',s:0,n:0,piece:'tsw-crater'},{id:'crumple',s:get('crumple').s,n:get('crumple').n,piece:'tsw-crumple'},
   {id:'segment',s:get('hq').s,n:get('hq').n,piece:'tsw-segment'}]
   .concat(FIELD.pieces.filter(q=>q.kind==='terrace').map((q,i)=>({id:'terrace'+(i+1),s:q.s,n:q.n,piece:'tsw-terrace'})))
   .concat([{id:'engines',s:get('engine-block').s,n:get('engine-block').n,piece:'tsw-engines'}]).sort((a,b)=>a.s-b.s);}
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
