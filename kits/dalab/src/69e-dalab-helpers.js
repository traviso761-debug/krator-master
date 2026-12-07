// ================================================================= DALAB — building blocks (prefix dn, local frame, y = base)
// Everything here builds in the same LOCAL frame as the Iziz Vernacular helpers (69c): origin at the plot centre on
// the ground, +z the front, metres. A bearing `ry` on a round building means the OUTWARD direction of that point of
// the wall, so the same ry serves vnDoor / vnWin / vnLamp unchanged: the point on a drum of radius r at bearing ry
// is dnOnRing(x,z,r,ry) = loc(x,z,0,r,ry).
//
// Dalab registers through VERN (69c) so the inspector, labels, DOORS and the city placer all work unchanged; dDef
// stamps culture:'dalab'. Tags: type (project list), wealth (peasant|noble|priest|civic, plus the Iziz tiers where a
// building is what an outsider built), lit (true only for priest / noble / civic — The God's light is the priests'
// to give), caste.
function dDef(D){D.tags=Object.assign({culture:'dalab'},D.tags||{});return VERN.def(D);}
const dnOnRing=(x,z,r,ry)=>loc(x,z,0,r,ry);
const dRi=(a,b)=>a+Math.floor(rng()*(b-a+1));
function dnDrum(item,x,y,z,r,h,c){kput(item,[x,y,z],null,[r,h,r],c||null);}
function dnDado(item,x,y,z,w,h,d,ry,c,t){if(typeof vnBand==='function')vnBand(item,x,y,z,w,h,d,ry,c,t);else vB(item,x,y,z,w,h,d,ry,c);}

// ---------------------------------------------------------------- The God's light (night) and hearth fire (night)
// A lit window is TWO panes at the same spot — the teal translucent pane at night, the tinted green glass by day —
// sitting at the hollow wall's mid-plane when hollow so furnished rooms show through by day and night (zero dark voids).
function dnGodWin(x,y,z,ry,w,h,frameItem,c){
 const F=typeof vnOnHollow==='function'?vnOnHollow(x,y,z,ry):null;
 vnWin(x,y,z,ry,w,h,'glass',frameItem,c);
 const f=loc(x,z,0,F?.05-F.B.t/2:.102,ry);
 vB('dGlow',f[0],y,f[1],w,h,.026,ry);vB('dGlowDay',f[0],y,f[1],w,h,.026,ry);
 const g=loc(x,z,0,.5,ry);kput('dGodHalo',[g[0],y+h/2,g[1]],vQ(ry,0,0),[w*2.4,h*2.2,1],null);}
function dnGodLamp(x,y,z,ry){const a=loc(x,z,0,.05,ry),b=loc(x,z,0,.6,ry);vBeam([a[0],y,a[1]],[b[0],y+.05,b[1]],.05,vC(0x2e2a26),'vIron');
 vB('vIron',b[0],y-.02,b[1],.3,.05,.3,ry,vC(0x2e2a26));vBall('dGodBall',b[0],y-.2,b[1],.14);vBall('dGlassBall',b[0],y-.2,b[1],.14);
 kput('dGodHalo',[b[0],y-.2,b[1]],vQ(ry,0,0),[1.6,1.6,1],null);const g=loc(x,z,0,1.2,ry);kput('dGodHalo',[g[0],.06,g[1]],qEuler(-Math.PI/2,0,0),[y*1.2,y*1.2,1],null);}
function dnGodPost(x,y,z,h){vPst('vPipe',x,y,z,.07,h,vC(0x2e2a26));vB('vIron',x,y+h,z,.5,.06,.5,0,vC(0x2e2a26));vBall('dGodBall',x,y+h-.2,z,.16);vBall('dGlassBall',x,y+h-.2,z,.16);
 kput('dGodHalo',[x,y+h-.2,z],vQ(0,0,0),[2,2,1],null);kput('dGodHalo',[x,y+h-.2,z],vQ(Math.PI/2,0,0),[2,2,1],null);kput('dGodHalo',[x,y+.06,z],qEuler(-Math.PI/2,0,0),[h*1.4,h*1.4,1],null);}
function dnGodStrip(x,y,z,ry,L){const f=loc(x,z,0,.08,ry);kput('dGodStrip',[f[0],y,f[1]],vQ(ry,0,0),[L,1,1],null);kput('dGodHalo',[f[0],y,f[1]],vQ(ry,0,0),[L*1.1,.9,1],null);}
// Firelight in an opening: the kit's own flame + ember cards (69-mat-salvage). Night only. (x,z) ON the face.
function dnHearth(x,y,z,ry,w,h){const f=loc(x,z,0,.08,ry),g=loc(x,z,0,.4,ry);kput('fireWin',[f[0],y+h/2,f[1]],vQ(ry,0,0),[w,h,1],null);
 kput('ember',[g[0],y+h*.6,g[1]],vQ(ry,0,0),[w*3.4,h*3.6,1],null);}
function dnFirePit(x,y,z,s){for(let k=0;k<7;k++){const a=k/7*TAU;kput('vRock',[x+Math.cos(a)*s*.9,y+.12,z+Math.sin(a)*s*.9],qEuler(rng(),rng(),0),[s*.3,s*.22,s*.3],vC(0x6a625a));}
 for(let k=0;k<3;k++)kput('vPost',[x,y+.12,z],qEuler(0,k*1.1,Math.PI/2),[.09,s*1.2,.09],vC(0x3a2a1c));firePit('dalab',x,y+.1,z,s);}

// ---------------------------------------------------------------- relief, murals, banners, gates, steles
// Carved band proud of a face; (x,z) ON the face, ry outward. dRelief tiles 1 m cells.
const dnPar=(x,z)=>(Math.round(x*2)+Math.round(z*2))&1;   /* a face's own parity: which of two takes a band or panel gets, the same on every run */
function dnReliefBand(x,y,z,ry,w,h,c){const f=loc(x,z,0,.1,ry);vB(dnPar(f[0],f[1])?'dReliefCh':'dRelief',f[0],y,f[1],w,h,.16,ry,c);}
// Painted frieze on a flat face (2 m tile of avatars and heroes).
function dnMuralBand(x,y,z,ry,w,h,v){const f=loc(x,z,0,.04,ry);vB(DMURALBS[v==null?dRi(0,7):v],f[0],y,f[1],w,h,.06,ry);}
// The same frieze round a drum: flat facets tangent to the wall, one whole tile each.
function dnMuralRing(x,y,z,r,h,c,v){const n=Math.max(8,Math.round(TAU*r/1.5));const it=DMURALS[v==null?dRi(0,7):v];for(let k=0;k<n;k++){const a=k/n*TAU;const p=dnOnRing(x,z,r+.035,a);vPl(it,p[0],y+h/2,p[1],TAU*(r+.035)/n+.02,h,a,c||null);}}
// A rammed-earth wall band painted in two colours (poor houses: no mural, just a red foot and a turquoise line).
function dnPaintRing(x,y,z,r,h,c){dnDrum('dEarthDrum',x,y,z,r+.03,h,c);}
// Banner hung from a crossbar at (x,y,z); the top is fixed, the foot free. ry = the direction it faces.
function dnBanner(x,y,z,ry,w,h,c){const q=vQ(ry,0,0);kput('dBanner',[x,y-h/2,z],q,[w,h,1],c||dCol(DPAL.red));vB('vWood',x,y-.04,z,w+.3,.08,.08,ry,vC(0x5a4632));}
// Tall pole with a crossbar and a banner beside it; ry = the direction the banner faces.
function dnBannerPole(x,y,z,ry,h,c){vPst('vPost',x,y,z,.09,h,vC(0x5a4632));const p=loc(x,z,.75,0,ry);vB('vWood',p[0],y+h-.3,p[1],1.5,.08,.08,ry,vC(0x5a4632));
 kput('dBanner',[p[0],y+h-.35-h*.2,p[1]],vQ(ry,0,0),[1.0,h*.4,1],c||dCol(DPAL.red));vBall('dGiltBall',x,y+h+.15,z,.14);}
// Tiwanaku cornice: a relief band, then stepped stone courses each further out, then a cap. Returns the top y.
function dnCornice(x,y,z,w,d,ry,c,steps,tr){if(tr){const f=loc(x,z,0,d/2,ry);dnFretBand(f[0],y+.1,f[1],ry,w-.4,.7);}else dnReliefBand(x,y,z+0,0,w,.9,c);   // front only is carved; the sides get the plain courses
 vB('vStone',x,y,z,w+.16,.9,d+.16,ry,c);let yy=y+.9;steps=steps||2;for(let k=0;k<steps;k++){const o=.22+.26*k;vB('vStone',x,yy,z,w+2*o,.36,d+2*o,ry,tr||c);yy+=.36;}
 vB('vStone',x,yy,z,w+.2,.3,d+.2,ry,(tr||c).clone().multiplyScalar(1.06));return yy+.3;}
// Trilithon gate (the Gate of the Sun): two monolithic piers, a lintel carrying a relief frieze, a stepped crest.
function dnGate(x,y,z,ry,w,h,c,tr){for(const s of[-1,1]){const p=loc(x,z,s*(w/2+.5),0,ry);vB('vStone',p[0],y,p[1],1.0,h,1.3,ry,c);const q=loc(p[0],p[1],0,.65,ry);if(tr)dnDecoPanel(q[0],y+.5,q[1],ry,.7,h-1.0);else dnReliefBand(p[0]+0,y+.6,p[1],ry,.7,h-1.2,c);}
 vB('vStone',x,y+h,z,w+2.2,1.1,1.4,ry,tr||c);const f=loc(x,z,0,.7,ry);if(tr)dnFretBand(f[0],y+h+.1,f[1],ry,w+1.6,.9);else dnReliefBand(f[0],y+h+.1,f[1],ry,w+1.6,.9,c);
 vB('vStone',x,y+h+1.1,z,w+1.4,.3,1.2,ry,c);vB('vStone',x,y+h+1.4,z,w*.5,.35,1.0,ry,c);vB('vStone',x,y+h+1.75,z,w*.22,.35,.9,ry,c);}
// A carved stele (Ponce monolith): a battered shaft with a relief front and a squared head.
function dnStele(x,y,z,ry,h,c,tq){vB('vStone',x,y,z,1.0,h,.7,ry,c);const f=loc(x,z,0,.35,ry);if(tq)dnFretBand(f[0],y+.4,f[1],ry,.7,h-.9);else dnReliefBand(f[0],y+.4,f[1],ry,.7,h-.9,c);vB('vStone',x,y+h,z,1.1,.3,.8,ry,c);
 const g=loc(x,z,0,.4,ry);vB('dGlazeBox',g[0],y+h-.55,g[1],.5,.25,.05,ry,dCol(DPAL.glazeTeal));}
// Altar: a stone table with a brazier (fire by night) in front of a temple door.
function dnAltar(x,y,z,ry,c){vB('vStone',x,y,z,2.2,1.0,1.2,ry,c);dnReliefBand(x,y+.15,z,ry,2.0,.7,c);vB('vStone',x,y+1.0,z,2.5,.2,1.5,ry,c);vPst('vPipe',x,y+1.2,z,.35,.6,vC(0x2e2a26));firePit('dalab',x,y+1.55,z,.7);}


// ---------------------------------------------------------------- the sacred deco (round 4)
// Fret band in colour (cream over turquoise inlay), proud of a face; (x,z) ON the face, ry outward.
function dnFretBand(x,y,z,ry,w,h){const f=loc(x,z,0,.1,ry);vB(dnPar(f[0],f[1])?'dReliefRd':'dReliefTq',f[0],y,f[1],w,h,.16,ry);}
// A tall deco panel of the avatar on a pier: turquoise field, cream figure, a cream frame; (x,z) ON the face.
function dnDecoPanel(x,y,z,ry,w,h){const f=loc(x,z,0,.06,ry);kput(dnPar(f[0],f[1])?'dDecoPanelB':'dDecoPanel',[f[0],y+h/2,f[1]],vQ(ry,0,0),[w,h,1],null);const tr=dCol(DPAL.trim);
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2+.07),.1,ry);vB('vStone',p[0],y-.1,p[1],.14,h+.2,.18,ry,tr);}const p=loc(x,z,0,.1,ry);vB('vStone',p[0],y+h,p[1],w+.28,.14,.2,ry,tr);vB('vStone',p[0],y-.14,p[1],w+.28,.14,.2,ry,tr);}
// Stepped parapet crest (the ziggurat top of the reference facades): three cream-trimmed steps over a fret band,
// centred on (x,z), width w, ry the facing.
function dnCrest(x,y,z,w,ry,wallC){const tr=dCol(DPAL.trim);const W=[w,w*.62,w*.3],H=[.9,.8,.7];let yy=y;
 for(let k=0;k<3;k++){vB('vStone',x,yy,z,W[k],H[k],1.2,ry,wallC);vB('vStone',x,yy+H[k]-.16,z,W[k]+.24,.16,1.44,ry,tr);const f=loc(x,z,0,.6,ry);if(k<2)dnFretBand(f[0],yy+.2,f[1],ry,W[k]-.6,.5);yy+=H[k];}
 vBall('dGiltBall',x,yy+.2,z,.22);return yy;}
// Cream string course round a box (a horizontal band of trim).
function dnTrimBand(x,y,z,w,d,ry,h){vB('vStone',x,y,z,w+.2,h||.3,d+.2,ry,dCol(DPAL.trim));}
// Diamond-checker paving.
function dnChecker(x,y,z,w,d,ry){vB('dChecker',x,y-.06,z,w,.08,d,ry);}
// ---------------------------------------------------------------- the round house
// o: {wall:item, wallC, roof:'thatch'|'shingle'|'scrap'|'tile', rise, roofC, door:ry, win:[ry...], winKind, band:'mural'|'paint'|'relief'|null,
//     hearth:bool, finial:bool, wood:colour, foot:bool}
function dnRoundHouse(x,y,z,r,h,o){o=o||{};const wall=o.wall||'dEarthDrum',wc=o.wallC||dCol(DPAL.earth),wood=o.wood||dCol(DPAL.woodGrey);
 dnDrum(wall,x,y,z,r,h,wc);
 if(o.foot!==false)dnDrum(wall==='dStoneDrum'?'dStoneDrum':'dEarthDrum',x,y-.05,z,r+.1,.45,wall==='dStoneDrum'?wc.clone().multiplyScalar(.85):dCol(DPAL.earthDark));
 const rise=o.rise||r*1.05,rc=o.roofC;
 if(o.roof==='shingle'){kput('dConeSh',[x,y+h-.35,z],null,[r*1.22,rise+.35,r*1.22],rc||dCol(DPAL.shingle));dnDrum('vWood',x,y+h-.55,z,r*1.24,.22,wood);}
 else if(o.roof==='scrap'){kput('dConeScrap',[x,y+h-.3,z],null,[r*1.2,rise+.3,r*1.2],null);for(let k=0;k<Math.round(r*2);k++){const a=rng()*TAU,rr0=rr(r*.3,r*1.0);const t=rr0/(r*1.2);kput('vRock',[x+Math.cos(a)*rr0,y+h-.3+(rise+.3)*(1-t)+.1,z+Math.sin(a)*rr0],qEuler(rng(),rng(),0),[.3,.2,.28],vC(0x6a625a));}}
 else if(o.roof==='tile'){kput('dConeTile',[x,y+h-.35,z],null,[r*1.22,rise+.35,r*1.22],rc||null);dnDrum('vStone',x,y+h-.5,z,r*1.24,.2,wc);}
 else{vnThatchCone(x,y+h,z,r,rise,rc||dCol(DPAL.thatch));}
 if(o.finial!==false){vPst('vPost',x,y+h+rise-.4,z,.07,1.3,vC(0x5a4632));if(o.roof==='thatch'||!o.roof)kput('dConeT',[x,y+h+rise-.5,z],null,[.7,.9,.7],rc||dCol(DPAL.thatch));else vBall('dGiltBall',x,y+h+rise+.9,z,.16);}
 if(o.band==='mural')dnMuralRing(x,y+h-1.55,z,r,1.2);
 else if(o.band==='relief'){dnDrum('dReliefDrum',x,y+h-1.25,z,r+.06,.9,wc);}
 else if(o.band==='paint'){dnDrum('dEarthDrum',x,y+h-.5,z,r+.03,.22,dCol(DPAL.turq));dnDrum('dEarthDrum',x,y+.4,z,r+.03,.5,dCol(DPAL.red));}
 const dr=o.door!==undefined?o.door:0;const dp=dnOnRing(x,z,r+.06,dr);vnDoor(dp[0],y,dp[1],dr,o.doorW||.95,o.doorH||1.9,o.frame||'vWood',wood,o.leafC||vC(0x6a5a48),false);
 (o.win||[]).forEach((wr,i)=>{const p=dnOnRing(x,z,r+.06,wr);if(o.lit)dnGodWin(p[0],y+1.25,p[1],wr,.8,.7,o.frame||'vWood',wood);else vnWin(p[0],y+1.25,p[1],wr,.8,.7,o.winKind||'open',o.frame||'vWood',wood);
  if(o.hearth&&i===0)dnHearth(p[0],y+1.25,p[1],wr,.8,.7);});
 return y+h+rise;}

// ---------------------------------------------------------------- the earth mound
// A dome-shaped ceremonial mound: a turfed lathe (real mesh) whose profile is a smoothstep from the foot radius r
// to a flat plateau of radius rt at height h — flat at the foot and the top, steepest half way, walkable. A stone
// stair with kerbs climbs the front (bearing ry) from an apron to the plateau. Optional o.terrace={r,h}: a lower,
// broader terrace ring round the foot. Returns {top:h, prof(rho)}.
function dnMoundProfile(r,rt,h){return rho=>{if(rho<=rt)return h;if(rho>=r)return 0;const t=1-(rho-rt)/(r-rt);return h*t*t*(3-2*t);};}
// Every mound and ring bank goes into DMOUND_GEOS in WORLD space and 94-dalab-light merges them into one mesh
// (one draw call however many mounds a settlement has). Triangles are charged to the site through TSTAT here.
const DMOUND_GEOS=[];
function dnMoundGeo(geo,x,z){const c=VERN.cur;geo.translate(x,-.05,z);if(c)geo.applyMatrix4(c.G.matrix);DMOUND_GEOS.push(geo);const t=tcur();if(t){t.meshes++;t.tris+=triOf(geo);}}
function dnMound(x,z,r,rt,h,ry,o){o=o||{};const prof=dnMoundProfile(r,rt,h);
 const mk=(R,RT,H,pf)=>{const pts=[];const N=22;for(let k=0;k<=N;k++){const rho=R-(R-RT)*k/N;pts.push(new THREE.Vector2(rho*(1+(fbm(k*.7,R,3.3,2)-.5)*.02),pf(rho)));}
  pts.push(new THREE.Vector2(RT*.6,H),new THREE.Vector2(0,H));const g=new THREE.LatheGeometry(pts,72);g.computeVertexNormals();return g;};
 dnMoundGeo(mk(r,rt,h,prof),x,z);
 if(o.terrace){const T=o.terrace;const pf=dnMoundProfile(T.r,r-2,T.h);dnMoundGeo(mk(T.r,r-2,T.h,pf),x,z);}
 const stC0=o.stoneC||dCol(DPAL.stone);
 if(o.crepis!==false){
  const gapW=o.noStair?8.0:(o.dualOrder?7.4:5.6);
  dnTumulusCrepis(x,0,z,r-.3,Math.min(1.65,Math.max(.85,h*.11)),ry,gapW,stC0,o.trimC);
  if(o.terrace)dnTumulusCrepis(x,0,z,o.terrace.r-.3,Math.min(1.35,Math.max(.75,o.terrace.h*.18)),ry,gapW+.8,stC0,o.trimC);
 }
 if(o.noStair){return{top:h,prof,stoneC:stC0};}
 const stC=stC0;
 // the stair: a continuous ramp of tilted slabs following the profile (so no gaps where the slope is steep), kerb
 // stringers both sides; when o.dualOrder is set (PLAN-REVAMP.md D-R8), a central spine divides a Giant stair lane
 // (0.60 m steps) on -x from a human stair lane (0.30 m steps) on +x
 {const r0=r+3.0,r1=rt-1.2,dual=!!o.dualOrder;const pf=rho=>(o.terrace&&rho>r?dnMoundProfile(o.terrace.r,r-2,o.terrace.h)(rho):prof(rho));
  const n=Math.round((r0-r1)/1.2);const W=dual?5.2:3.6;
  for(let k=0;k<n;k++){const ra=r0-(r0-r1)*k/n,rb=r0-(r0-r1)*(k+1)/n;const ya=pf(ra),yb=pf(rb);const L=Math.hypot(ra-rb,yb-ya),a=Math.atan2(yb-ya,ra-rb);
   const p=dnOnRing(x,z,(ra+rb)/2,ry);const q=vQ(ry,a,0);
   kput('vStone',[p[0],(ya+yb)/2-.12,p[1]],q,[W,.4,L+.08],stC);
   for(const sd of(dual?[-1,.12,1]:[-1,1])){const lx=sd===.12?sd*W/2:sd*(W/2+.2);const kp=loc(x,z,lx,(ra+rb)/2,ry);kput('vStone',[kp[0],(ya+yb)/2+.18,kp[1]],q,[sd===.12?.32:.42,.6,L+.08],stC.clone().multiplyScalar(.9));}}
  // treads: human lane (or full width) every 0.3 m of rise; Giant lane every 0.6 m of rise when dualOrder
  {let yy=.3,rho=r0,stepIdx=1;while(yy<h-.05&&rho>r1){while(rho>r1&&pf(rho)<yy)rho-=.05;
   if(dual){
    const ph=loc(x,z,W*.28,rho,ry);vB('vStone',ph[0],yy-.08,ph[1],W*.40,.12,.48,ry,stC.clone().multiplyScalar(1.05));
    if(stepIdx%2===0){const pg=loc(x,z,-W*.22,rho,ry);vB('vStone',pg[0],yy-.12,pg[1],W*.52,.22,.72,ry,stC.clone().multiplyScalar(1.07));}
   }else{const p=dnOnRing(x,z,rho,ry);vB('vStone',p[0],yy-.08,p[1],W-.1,.12,.5,ry,stC.clone().multiplyScalar(1.05));}
   yy+=.3;stepIdx++;}}
  // landings every ~4 m of rise
  for(let yl=4;yl<h-1;yl+=4){let rho=r0;while(rho>r1&&pf(rho)<yl)rho-=.05;const p=dnOnRing(x,z,rho-.6,ry);vB('vStone',p[0],yl-.1,p[1],W+.6,.3,2.0,ry,stC);
   for(const sd of[-1,1]){const q=loc(x,z,sd*(W/2+.6),rho-.6,ry);vB('vStone',q[0],yl,q[1],.6,1.0,.6,ry,stC);vBall('dGiltBall',q[0],yl+1.1,q[1],.14);}}
  for(const sd of[-1,1]){const q=loc(x,z,sd*2.8,r0+.8,ry);dnStele(q[0],0,q[1],ry,3.2,stC);const t=loc(x,z,sd*2.8,r1-.6,ry);dnStele(t[0],h,t[1],ry,2.6,stC);}
  const ap=loc(x,z,0,r0+3.2,ry);vnPaving(ap[0],.02,ap[1],7,4,ry,stC,10);}
 return{top:h,prof};}
// A straight stone flight from A to B (local frame, y = the walking surface): a tilted ramp slab with kerb stringers,
// treads every 0.3 m of rise, and a solid stone wall beneath it down to `floorY` (so a flight up a hillside never floats).
function dnFlight(ax,ay,az,bx,by,bz,W,c,floorY){c=c||dCol(DPAL.stone);const dx=bx-ax,dz=bz-az,run=Math.hypot(dx,dz),rise=by-ay;const ry=Math.atan2(dx,dz);const a=Math.atan2(rise,run),L=Math.hypot(run,rise);
 const mx=(ax+bx)/2,mz=(az+bz)/2,my=(ay+by)/2;const q=vQ(ry,-a,0);
 kput('vStone',[mx,my-.12,mz],q,[W,.4,L+.1],c);
 for(const sd of[-1,1]){const kp=loc(mx,mz,sd*(W/2+.2),0,ry);kput('vStone',[kp[0],my+.18,kp[1]],q,[.42,.6,L+.1],c.clone().multiplyScalar(.9));}
 const n=Math.max(1,Math.round(rise/.3));for(let k=0;k<=n;k++){const t=k/n;const p=loc(ax,az,0,run*t,ry);vB('vStone',p[0],ay+rise*t-.08,p[1],W-.1,.12,.5,ry,c.clone().multiplyScalar(1.05));}
 if(floorY!=null){const depth=Math.max(0,my-.3-floorY);if(depth>.3)vB('vStone',mx,floorY,mz,W+.2,depth,run+.4,ry,c.clone().multiplyScalar(.85));}
 return{ry,L};}
// A balustrade of stone posts and a rail along a local line from A to B.
function dnBalustrade(ax,ay,az,bx,by,bz,c){const L=Math.hypot(bx-ax,bz-az),n=Math.max(1,Math.round(L/1.6));for(let k=0;k<=n;k++){const t=k/n;vPst('vPostS',ax+(bx-ax)*t,ay+(by-ay)*t,az+(bz-az)*t,.12,1.0,c);}vBeam([ax,ay+1.0,az],[bx,by+1.0,bz],.16,c,'vStone');}
// A cable with sag between two points (six segments of a parabola).
function dnCable(a,b,sag,w,c){const n=6;let prev=a;for(let k=1;k<=n;k++){const t=k/n;const p=[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t-sag*4*t*(1-t),a[2]+(b[2]-a[2])*t];vBeam(prev,p,w||.05,c||vC(0x3a3a3a),'vRope');prev=p;}}
// Windmill sails live in their own small group (two merged meshes) so 94-dalab-light can turn them: DWIND holds {grp,rate}.
const DWIND=[];
// A ring earthwork (the High Priest's wall): a turf bank of width w and height h at radius r, open for gapW at gapRy;
// the bank ends are faced with rammed earth. A shallow ditch band outside it.
function dnRingBank(x,z,r,h,w,gapRy,gapW,o){const ga=gapW/(2*r);
 const pts=[new THREE.Vector2(r-w/2,0),new THREE.Vector2(r-w*.3,h*.85),new THREE.Vector2(r-w*.12,h),new THREE.Vector2(r+w*.12,h),new THREE.Vector2(r+w*.3,h*.85),new THREE.Vector2(r+w/2,0)];
 const g=new THREE.LatheGeometry(pts,140,gapRy+ga,TAU-2*ga);g.computeVertexNormals();dnMoundGeo(g,x,z);
 for(const s of[-1,1]){const a=gapRy+s*ga;const p=dnOnRing(x,z,r,a);kput('dEarthBat',[p[0],0,p[1]],qEuler(0,-a+Math.PI/2,0),[2.2,h+.3,w*1.06],dCol(DPAL.earth));
  const q=dnOnRing(x,z,r,a+s*ga*.06);vB('dEarth',q[0],h-.1,q[1],3,.5,w*.9,a+Math.PI/2,dCol(DPAL.earthDark));}
 if(o&&o.palisade){const n=Math.round(TAU*r/.45);const c=vC(0x7a5a3e);for(let k=0;k<n;k++){const a=k/n*TAU;let d=Math.abs(((a-gapRy)%TAU+TAU)%TAU);if(d>Math.PI)d=TAU-d;if(d<ga+.02)continue;
  const p=dnOnRing(x,z,r,a);vPst('vPostB',p[0],h-.3,p[1],.16,2.4+rr(-.2,.2),c.clone().multiplyScalar(rr(.85,1.1)));}}}
// Battered rammed-earth platform (a noble's house stands on one).
function dnPlatform(x,y,z,w,d,h,ry,c){kput('dEarthBat',[x,y,z],ry?qEuler(0,ry,0):null,[w,h,d],c||dCol(DPAL.earth));vB('dEarth',x,y+h-.06,z,w*.88,.12,d*.88,ry,dCol(DPAL.earthDark));}
// Rectangular rammed-earth compound wall, battered, with a cap, drum buttresses at the corners, a gate in the front
// (+z) of width `gate` flanked by pylons; o.relief carves a band on the outer front; o.mural paints one instead.
// o.item, o.capItem, o.capC: another wall and coping (a dressed-stone wall: 'vStone'; settlements/span's watch post).
function dnEarthWall(x,y,z,w,d,ry,h,gate,o){o=o||{};const c=o.c||dCol(DPAL.earth),t=o.t||1.1;
 const seg=(lx,lz,L,a)=>{const p=loc(x,z,lx,lz,ry);kput(o.item||'dEarthBat',[p[0],y,p[1]],qEuler(0,ry+a,0),[L,h,t],c);vB(o.capItem||'dEarth',p[0],y+h-.05,p[1],L+.1,.25,t*.86+.2,ry+a,o.capC||dCol(DPAL.earthDark));};
 seg(0,-d/2,w,0);seg(-w/2,0,d,Math.PI/2);seg(w/2,0,d,Math.PI/2);
 if(gate){const L=(w-gate)/2-1.2;seg(-(gate/2+1.2+L/2),d/2,L,0);seg(gate/2+1.2+L/2,d/2,L,0);
  for(const s of[-1,1]){const p=loc(x,z,s*(gate/2+.7),d/2,ry);vB(o.stoneGate?'vStone':'dEarth',p[0],y,p[1],1.4,h+1.3,t+.8,ry,o.stoneGate?dCol(DPAL.stone):c);
   const f=loc(x,z,s*(gate/2+.7),d/2+t/2+.4,ry);dnReliefBand(f[0],y+.5,f[1],ry,1.0,h+.3,o.stoneGate?dCol(DPAL.stone):c);}
  if(o.lintel!==false){const p=loc(x,z,0,d/2,ry);vB('vWood',p[0],y+h+.6,p[1],gate+1.4,.4,t+.3,ry,dCol(DPAL.wood));}
  if(o.relief){for(const s of[-1,1]){const f=loc(x,z,s*(gate/2+1.2+L/2),d/2+t/2+.02,ry);dnReliefBand(f[0],y+h*.45,f[1],ry,L-.6,1.0,c);}}
  if(o.mural){for(const s of[-1,1]){const f=loc(x,z,s*(gate/2+1.2+L/2),d/2+t/2+.02,ry);dnMuralBand(f[0],y+h*.3,f[1],ry,L-.6,Math.min(2,h-.8));}}}
 else seg(0,d/2,w,0);
 for(const sx of[-1,1])for(const sz of[-1,1]){const p=loc(x,z,sx*w/2,sz*d/2,ry);dnDrum('dEarthDrumB',p[0],y,p[1],t*1.1,h+.5,c);}}
// A circular wall of box segments (stone or earth) with a gap of gapW at bearing gapRy; buttress drums every 1/8.
function dnRingWall(x,y,z,r,h,gapRy,gapW,item,c,t){t=t||1.0;const n=Math.round(TAU*r/2.6);const ga=gapW/(2*r);
 for(let k=0;k<n;k++){const a=(k+.5)/n*TAU;let d=Math.abs(((a-gapRy)%TAU+TAU)%TAU);if(d>Math.PI)d=TAU-d;if(d<ga)continue;const p=dnOnRing(x,z,r,a);vB(item,p[0],y,p[1],TAU*r/n+.12,h,t,a,c);
  if(k%Math.round(n/8)===0)dnDrum(item==='vStone'?'dStoneDrumB':'dEarthDrumB',p[0],y,p[1],t*1.3,h+.4,c);}
 for(const s of[-1,1]){const p=dnOnRing(x,z,r,gapRy+s*ga);vB(item,p[0],y,p[1],1.6,h+1.2,t+.9,gapRy+s*ga,c);}}

// ---------------------------------------------------------------- people
// Static cylinder/box stick-mannequins (figB/figH, peg Giants) removed across all Dalab buildings:
// rigged Dalabite & Giant characters spawn via runtime KActors / dalabites_native.py.
function dnFolk(){}
function dnPriest(){}
function dnGiant(){}

// ---------------------------------------------------------------- furniture
// Market stall: counter, four posts, a thatch or cloth shed roof, goods.
function dnStall(x,z,ry,o){o=o||{};const wood=dCol(DPAL.woodGrey);const W=3.2,D=2.2;
 const c=loc(x,z,0,0,ry);vB('vWood',c[0],.8,c[1],W,.12,.9,ry,wood);for(const s of[-1,1]){const p=loc(x,z,s*(W/2-.2),.2,ry);vB('vWood',p[0],0,p[1],.3,.8,.6,ry,wood);}
 for(const sx of[-1,1])for(const sz of[-1,1]){const p=loc(x,z,sx*(W/2-.1),sz*(D/2-.1),ry);vPst('vPost',p[0],0,p[1],.06,2.3+(sz<0?.5:0),wood);}
 if(o.cloth){kput('vClothB',[...(()=>{const p=loc(x,z,0,0,ry);return[p[0],2.55,p[1]];})()],vQ(ry,.2,0),[W+.5,.05,D+.6],dCol([0xa8382a,0x2f9a8a,0xd8a838,0xe8dcc0]));}
 else vnShedRoof(x,2.3,z,W,D,.5,ry,'vThatchB',dCol(DPAL.thatch),.45,.28);
 const g=loc(x,z,0,-.2,ry);const kind=o.kind!==undefined?o.kind:dRi(0,3);
 if(kind===0)for(let k=0;k<5;k++)vBall('vGourd',g[0]+rr(-1.2,1.2),1.05,g[1]+rr(-.25,.25),.17,dCol([0xb08a4a,0x8a9a3a,0xc09a5a,0x6a9a4a]),.2);
 else if(kind===1)for(let k=0;k<4;k++)vPst('vClayPot',g[0]-1.1+k*.72,.92,g[1],.2,.45,dCol([0x9a5a38,0xa86a44,0x7a4a2a]));
 else if(kind===2)vnSacks(g[0],.92,g[1],3);
 else for(let k=0;k<3;k++)kput('vClothB',[g[0]-.8+k*.8,1.0,g[1]],null,[.6,.25,.5],dCol(DPAL.robe));
 if(o.folk!==false)dnFolk(x,z,1,.4);}
// Raised granary basket on stilts: a stave drum under a thatch cone, a ladder.
function dnGranary(x,y,z,r,h,o){o=o||{};const wood=dCol(DPAL.woodGrey);const FL=o.fl||1.6;
 for(let k=0;k<6;k++){const a=k/6*TAU;vPst('vPostB',x+Math.cos(a)*r*.8,y-.2,z+Math.sin(a)*r*.8,.14,FL+.2,wood);vB('vStone',x+Math.cos(a)*r*.8,y+FL-.1,z+Math.sin(a)*r*.8,.6,.1,.6,0,vC(0x9a8a78));}   // rat guards
 vB('vWood',x,y+FL,z,r*2.2,.16,r*2.2,0,wood);dnDrum('dStaveDrum',x,y+FL+.16,z,r,h,dCol(DPAL.wood));
 for(const yy of[.3,h*.5,h-.3])kput('dRopeRing',[x,y+FL+.16+yy,z],qEuler(Math.PI/2,0,0),[r*1.03,r*1.03,1],vC(0xb8a888));
 vnThatchCone(x,y+FL+.16+h,z,r,r*1.1,dCol(DPAL.thatch));kput('dConeT',[x,y+FL+.16+h+r*1.1-.4,z],null,[.6,.8,.6],dCol(DPAL.thatch));
 const dp=dnOnRing(x,z,r,o.door||0);vB('vWood',dp[0],y+FL+.56,dp[1],.84,.88,.12,o.door||0,wood);vB('vWood',dp[0],y+FL+.6,dp[1],.72,.78,.16,o.door||0,wood.clone().multiplyScalar(.78));
 const lp=dnOnRing(x,z,r+.9,o.door||0);vnLadder(lp[0],y,lp[1],(o.door||0)+Math.PI,FL+.9,wood);}
// A drying rack of maize / a stack of firewood / a water jar: peasant-yard clutter.
function dnJar(x,y,z,r){vPst('vClayPot',x,y,z,r,r*2.2,dCol([0x9a5a38,0xa86a44,0x7a4a2a]));vBall('vGourd',x,y+r*2.2,z,r*.7,vC(0x6a4a30),r*.3);}
function dnWoodpile(x,y,z,ry,L){for(let k=0;k<3;k++)for(let j=0;j<4-k;j++){const p=loc(x,z,0,-.45+j*.3+k*.15,ry);kput('vPost',[p[0],y+.15+k*.28,p[1]],vQ(ry,0,Math.PI/2),[.14,L,.14],dCol(DPAL.wood));}}
// Live-oak vault trees are the biome's job; the kit has none.

// ---------------------------------------------------------------- fauna (round 6)
// A registry of animal builders so a ranch, a farm or the life layer can ask for a kind by name and get whatever
// model the kit has for it today: DFAUNA.def('lizard',fn). fn(x,y,z,ry,s,opt) builds in the local frame, standing
// on y, facing ry, at scale s (1 = the species' normal size). Monsters register the same way when they exist.
const DFAUNA={defs:{},def(k,fn,meta){DFAUNA.defs[k]={fn,meta:meta||{}};},kinds:()=>Object.keys(DFAUNA.defs)};
function dnAnimal(kind,x,y,z,ry,s,opt){const D=DFAUNA.defs[kind];if(!D){reportErr('dnAnimal: no such kind '+kind);return;}D.fn(x,y,z,ry||0,s==null?1:s,opt||{});}
// the Dalab lizard: a fat-bodied, striped ground lizard the farms keep for meat and hide — 2.4 m nose to tail at s=1
DFAUNA.def('lizard',function(x,y,z,ry,s,opt){const hide=opt.c||dCol([0x6a8a3a,0x7a9a44,0x8a8a3a,0x5f7f36,0x9a8a4a]),st=dCol([0xd8a838,0xa8382a,0x3f9a88]);const L=(lx,lz)=>loc(x,z,lx,lz,ry);
 const B=.62*s;const b=L(0,0);kput('dHideBall',[b[0],y+B*.55,b[1]],vQ(ry,0,0),[B*.75,B*.55,B*1.2],hide);                                  // body
 for(let k=0;k<4;k++){const p=L(0,-B*.6+k*B*.4);kput('dHideBox',[p[0],y+B*1.05,p[1]],vQ(ry,0,0),[B*.7,B*.08,B*.14],st);}          // stripes
 const t1=L(0,-B*1.4),t2=L(0,-B*2.6);kput('dHideCone',[t1[0],y+B*.5,t1[1]],vQ(ry+Math.PI,Math.PI/2,0),[B*.4,B*1.3,B*.4],hide);   // tail
 kput('dHideCone',[t2[0],y+B*.4,t2[1]],vQ(ry+Math.PI,Math.PI/2,0),[B*.2,B*1.2,B*.2],hide.clone().multiplyScalar(.9));
 const hd=L(0,B*1.35);kput('dHideBall',[hd[0],y+B*.62,hd[1]],vQ(ry,0,0),[B*.42,B*.34,B*.6],hide);                                 // head
 for(const sd of[-1,1]){const e=L(sd*B*.3,B*1.5);vBall('vBall',e[0],y+B*.78,e[1],B*.07,vC(0x1a1a10));}                          // eyes
 for(const sd of[-1,1])for(const lz of[-B*.7,B*.7]){const p=L(sd*B*.85,lz);kput('dHideBox',[p[0],y+B*.28,p[1]],vQ(ry,0,sd*.9),[B*.16,B*.7,B*.16],hide);const f=L(sd*B*1.1,lz+B*.1);kput('dHideBox',[f[0],y+B*.05,f[1]],vQ(ry,0,0),[B*.34,B*.1,B*.3],hide.clone().multiplyScalar(.85));}   // legs, feet
 if(opt.frill){for(let k=0;k<5;k++){const p=L(0,B*.9-k*B*.12);kput('dHideCone',[p[0],y+B*.9,p[1]],null,[B*.06,B*.35,B*.06],st);}}},
 {name:'Dalab lizard',size:2.4,tags:{type:['livestock']}});

// ---------------------------------------------------------------- revamp language helpers (PLAN-REVAMP.md D-R1, D-R5..D-R9)
// 1. Sculpted Tiwanaku / Cahokian gilded All-Seeing Eye sun-medallion & standard (ruling #11)
function dnEyeMedallion(x,y,z,ry,s,creamC){
 const crm=creamC||dCol(DPAL.cream),qFace=vQ(ry,0,0),qHoriz=qEuler(Math.PI/2,0,0);
 kput('dBronzeDisc',[x,y-s*.50,z],qHoriz,[s*.20,s*.16,s*.12],null);
 kput('dGiltRing',[x,y-s*.44,z],qHoriz,[s*.16,s*.16,s*.22],null);
 kput('dGiltRing',[x,y,z],qFace,[s*.68,s*.68,s*.75],null);
 kput('dRing',[x,y,z],qFace,[s*.44,s*.44,s*.95],null);
 for(let k=0;k<16;k++){
  const a=k/16*TAU,major=(k%2)===0,r0=s*(major?.39:.41),len=s*(major?.50:.31),rw=s*(major?.115:.078);
  const p=loc(x,z,Math.cos(a)*r0,0,ry);
  kput('dGiltRay',[p[0],y+Math.sin(a)*r0,p[1]],vQ(ry,0,a-Math.PI/2),[rw,len,rw],null);
  if((k%4)===0){const tip=loc(x,z,Math.cos(a)*(r0+len+.03*s),0,ry);vBall('dGiltBall',tip[0],y+Math.sin(a)*(r0+len+.03*s),tip[1],s*.052);}
 }
 kput('dGiltDisc',[x,y,z],qFace,[s*.43,s*.43,s*.09],null);
 for(const sg of[1,-1]){
  const qSide=vQ(ry+(sg<0?Math.PI:0),0,0);
  const pScl=loc(x,z,0,sg*s*.036,ry),pIris=loc(x,z,0,sg*s*.068,ry),pPup=loc(x,z,0,sg*s*.096,ry),pLid=loc(x,z,0,sg*s*.048,ry);
  kput('dEyeSclera',[pScl[0],y,pScl[1]],qSide,[s*.31,s*.26,s*.22],crm);
  kput('dEyeLid',[pLid[0],y-s*.025,pLid[1]],vQ(ry+(sg<0?Math.PI:0),0,Math.PI*.08),[s*.29,s*.19,s*.26],null);
  kput('dEyeLid',[pLid[0],y+s*.025,pLid[1]],vQ(ry+(sg<0?Math.PI:0),0,Math.PI+Math.PI*.08),[s*.29,s*.19,s*.26],null);
  kput('dEyeIris',[pIris[0],y,pIris[1]],qSide,[s*.145,s*.21,s*.18],null);
  kput('dEyePupil',[pPup[0],y,pPup[1]],qSide,[s*.072,s*.135,s*.16],null);
 }
}
function dnEyeStandard(x,y,z,ry,s,shaftH){
 const sh=shaftH==null?1.4:shaftH,st=dCol(DPAL.stone);
 vB('vStone',x,y,z,s*1.1,.22,s*1.1,ry,st);vB('vStone',x,y+.22,z,s*.76,.16,s*.76,ry,st);
 vPst('vPostB',x,y+.38,z,Math.max(.07,s*.14),sh,dCol(DPAL.wood));
 dnEyeMedallion(x,y+.38+sh+s*.48,z,ry,s);
}
// 2. Sacred Relic fixed-width monospace letter frieze in turquoise inlay on cream (ruling #9: priests/temples/sanctums)
function dnRelicLetters(x,y,z,ry,w,h,seed){
 const crm=dCol(DPAL.glazeCream),tq=dCol(DPAL.turq),f=loc(x,z,0,.04,ry);
 vB('dGlazeBox',f[0],y,f[1],w,h,.08,ry,crm);
 vB('dGlazeBox',f[0],y+h-.05,f[1],w+.04,.05,.1,ry,tq);vB('dGlazeBox',f[0],y,f[1],w+.04,.05,.1,ry,tq);
 const cell=Math.max(.28,h*.56),n=Math.max(4,Math.min(26,Math.floor((w-.3)/cell))),sp=(w-.24)/n;
 for(let i=0;i<n;i++){
  const u=-(n-1)*sp/2+i*sp,g=(((seed==null?71:seed)>>>0)+i*13)%8,p=loc(x,z,u,.085,ry),cw=cell*.56,ch=h*.62,y0=y+h*.19;
  const L=loc(p[0],p[1],-cw*.42,0,ry),R0=loc(p[0],p[1],cw*.42,0,ry);
  if(g!==7)vB('dGlazeBox',L[0],y0,L[1],.045,ch,.03,ry,tq);
  if(g%2===0||g===5)vB('dGlazeBox',R0[0],y0,R0[1],.045,ch,.03,ry,tq);
  if(g!==2&&g!==4)vB('dGlazeBox',p[0],y0+ch-.045,p[1],cw,.045,.03,ry,tq);
  if(g===0||g===2||g===3||g===6)vB('dGlazeBox',p[0],y0,p[1],cw,.045,.03,ry,tq);
  if(g===1||g===3||g===4||g===5||g===7)vB('dGlazeBox',p[0],y0+ch*.48,p[1],cw*.88,.045,.03,ry,tq);
 }
}
// 3. Ribbed glazed stoneware biogel / fermentation tun with cold amber-green working light & copper hood (rulings #2, #10)
function dnBiogelTun(x,y,z,r,h,o){o=o||{};const gl=o.glaze||dCol(DPAL.glazeTeal),st=dCol(DPAL.stone);
 dnDrum('vStone',x,y,z,r*1.08,.24,st);
 kput('dGlazeTun',[x,y+.22,z],null,[r,h,r],gl);
 kput('dBiogelDrum',[x,y+.22+h*.86,z],null,[r*.78,h*.09,r*.78],null);
 for(const a of[0,Math.PI]){const p=dnOnRing(x,z,r*1.01,a);vB('dBiogel',p[0],y+.22+h*.28,p[1],.14,h*.44,.06,a);}
 if(o.hood!==false){
  const hy=y+.22+h+.55;
  for(let k=0;k<3;k++){const a=k/3*TAU+.4,p=dnOnRing(x,z,r*.88,a);vPst('vPipeC',p[0],y+.22+h-.08,p[1],.045,.68,null);}
  kput('dConeCu',[x,hy,z],null,[r*1.12,r*.85,r*1.12],null);
  vPst('vPipeC',x,hy+r*.75,z,r*.16,o.flueH==null?1.4:o.flueH,null);
 }
 if(o.glow!==false)kput('dGodHalo',[x,y+.08,z],qEuler(-Math.PI/2,0,0),[r*3.0,r*3.0,1],vC(0x88f4b4));
}
// 4. Mis-mounted salvaged Ancient Lab panel (PLAN-REVAMP.md §3: mounted crooked/upside-down with iron clamps)
function dnMisMountedPanel(x,y,z,ry,w,h,seed){
 const tilt=(((seed>>>0)%7)-3)*.035,rust=((seed>>>0)&1)===1,p=loc(x,z,0,.07,ry);
 kput(rust?'vRustB':'vPanelB',[p[0],y+h/2,p[1]],vQ(ry,0,tilt),[w,h,.07],rust?null:vC(0xe6e2d6));
 dnRelicLetters(p[0],y+h*.32,p[1],ry,w*.78,Math.min(.32,h*.36),(seed>>>0)+19);
 for(const sx of[-1,1])for(const sy of[.18,.82]){const c=loc(x,z,sx*(w/2-.08),.11,ry);vB('vIron',c[0],y+h*sy,c[1],.16,.08,.08,ry);}
}
// 5. Two-order civic portal: Giant 2.2 x 4.35 m cyclopean trilithon beside a 1.05 x 2.1 m human portal
//    (compact 4.92 m total lintel height so overhanging eaves on 5.2-6.0 m halls clear it cleanly with zero roof poke-through)
function dnTwoOrderPortal(x,y,z,ry,cycC,trimC,o){
 o=o||{};const st=cycC||dCol(DPAL.cyclopean),tr=trimC||dCol(DPAL.trim),wood=vC(0x36281c);
 const gH=o.giantH==null?4.35:o.giantH,gP=loc(x,z,-1.35,0,ry),hP=loc(x,z,2.15,0,ry);
 for(const s of[-1,1]){
  const p=loc(gP[0],gP[1],s*1.48,.22,ry);
  vB('vStone',p[0],y,p[1],.68,gH+.08,.56,ry,st);
  const fp=loc(p[0],p[1],0,.28,ry);
  dnDecoPanel(fp[0],y+.35,fp[1],ry,.48,gH-.75);
 }
 const gl=loc(gP[0],gP[1],0,.24,ry);
 vB('vStone',gl[0],y+gH+.06,gl[1],3.85,.44,.62,ry,tr);
 dnFretBand(gl[0],y+gH+.10,gl[1],ry,3.35,.34);
 vB('vStone',gl[0],y+gH+.50,gl[1],4.05,.12,.68,ry,st);
 vnDoor(gP[0],y,gP[1],ry,2.2,gH,'vStone',st,wood,false);
 for(const s of[-1,1]){const j=loc(hP[0],hP[1],s*.72,.14,ry);vB('vStone',j[0],y,j[1],.34,2.25,.34,ry,st);}
 const hl=loc(hP[0],hP[1],0,.16,ry);vB('vStone',hl[0],y+2.2,hl[1],1.95,.36,.38,ry,tr);
 vnDoor(hP[0],y,hP[1],ry,1.05,2.1,'vStone',tr,wood,false);
}
// 6. Botanical living-wood bough, bioluminescent plant, living hedgerow, root-arch footbridge & pleached pillar-fig canopy (#1, #2)
function dnLivingBough(a,b,r,col,archScale){
 const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L=Math.hypot(dx,dy,dz);if(L<.04)return;
 const hd=Math.hypot(dx,dz),ry=hd>1e-4?Math.atan2(-dz,dx):0,rz=Math.atan2(dy,Math.max(1e-4,hd));
 const ar=archScale==null?Math.max(r*2.2,L*.16):archScale;
 kput('dPleachBough',[(a[0]+b[0])*.5,(a[1]+b[1])*.5,(a[2]+b[2])*.5],vQ(ry,0,rz),[L,ar,r*2],col||dCol(DPAL.livingWood));
}
function dnBioPlant(x,y,z,s){
 const sc=s==null?1:s,fl=dCol(DPAL.foliage),lw=dCol(DPAL.livingWood);
 kput('dFernRosette',[x,y,z],qEuler(0,rng()*TAU,0),[.52*sc,.44*sc,.52*sc],fl);
 dnLivingBough([x,y+.08*sc,z],[x+.08*sc,y+.58*sc,z+.04*sc],.028*sc,lw,.06*sc);
 vBall('dBiogelBall',x+.09*sc,y+.62*sc,z+.05*sc,.095*sc);
 vBall('dGlassBall',x+.09*sc,y+.62*sc,z+.05*sc,.10*sc);
}
function dnLivingHedge(x,y,z,ry,len,h){
 const hh=h==null?1.05:h,lw=dCol(DPAL.livingWood),n=Math.max(3,Math.round(len/.78)),sp=len/n;
 for(let i=0;i<=n;i++){
  const u=-len/2+i*sp,p=loc(x,z,u,0,ry);
  kput('dPleachTrunk',[p[0],y,p[1]],vQ(ry+(i%2?Math.PI:0),0,0),[.065,hh*.88,.065],lw);
  if(i<n){
   const q=loc(x,z,u+sp,0,ry);
   dnLivingBough([p[0],y+hh*.42,p[1]],[q[0],y+hh*.68,q[1]],.038,lw,.08);
   dnLivingBough([p[0],y+hh*.72,p[1]],[q[0],y+hh*.44,q[1]],.035,lw,.08);
   const m=loc(x,z,u+sp*.5,0,ry);
   kput('dLeafClump',[m[0],y+hh*.62,m[1]],vQ(ry+i*.9,0,0),[.92,hh*.72,.78],dCol(DPAL.foliage));
   kput('dLeafClump',[m[0],y+hh*.90,m[1]],vQ(ry+i*1.7+.6,.08,0),[.82,hh*.58,.72],dCol(DPAL.foliage));
  }
 }
}
function dnRootBridge(ax,ay,az,bx,by,bz,w){
 const lw=dCol(DPAL.livingWood),dx=bx-ax,dz=bz-az,L=Math.hypot(dx,dz),ry=Math.atan2(dx,dz),N=8;
 const arch=t=>ay+(by-ay)*t+Math.sin(t*Math.PI)*Math.max(.58,L*.115);
 for(const [ex,ey,ez,dir] of[[ax,ay,az,1],[bx,by,bz,-1]]){
  for(const s of[-1,1]){
   const rp=loc(ex,ez,s*w*.56,-dir*.28,ry);
   kput('dPleachTrunk',[rp[0],ey-.28,rp[1]],vQ(ry+(dir>0?0:Math.PI)-s*.35,0,0),[.16,1.25,.16],lw);
   kput('dFernRosette',[rp[0],ey-.02,rp[1]],qEuler(0,s*1.1,0),[.62,.48,.62],dCol(DPAL.foliage));
   kput('dLeafClump',[rp[0],ey+.95,rp[1]],vQ(ry+s*.7,0,0),[1.05,.82,1.05],dCol(DPAL.foliage));
  }
 }
 for(let i=0;i<N;i++){
  const t0=i/N,t1=(i+1)/N,tm=(t0+t1)/2;
  const x0=ax+dx*t0,z0=az+dz*t0,y0=arch(t0),x1=ax+dx*t1,z1=az+dz*t1,y1=arch(t1);
  for(const s of[-1,1]){
   const a0=loc(x0,z0,s*w*.48,0,ry),a1=loc(x1,z1,s*w*.48,0,ry);
   dnLivingBough([a0[0],y0-.04,a0[1]],[a1[0],y1-.04,a1[1]],.095,lw,.12);
   dnLivingBough([a0[0],y0+.84,a0[1]],[a1[0],y1+.84,a1[1]],.052,lw,.09);
   dnLivingBough([a0[0],y0+.02,a0[1]],[a1[0],y1+.82,a1[1]],.036,lw,.06);
   dnLivingBough([a0[0],y0+.82,a0[1]],[a1[0],y1+.02,a1[1]],.036,lw,.06);
   if(i%2===1){
    const vm=loc(ax+dx*tm,az+dz*tm,s*w*.50,0,ry);
    kput('dVineHang',[vm[0],arch(tm)+.76,vm[1]],qEuler(0,ry+i*.8,0),[.48,.78,.48],dCol(DPAL.foliage));
   }
  }
  const xm=ax+dx*tm,zm=az+dz*tm,ym=arch(tm);
  vB('vWood',xm,ym-.04,zm,w,.09,L/N+.08,ry,lw);
 }
}
// 7. Tightly latticed living pillar-fig & sprawl-oak canopy (ruling #1: sculpted fluted trunks, woven arched boughs, multi-layer botanical leaf clouds & aerial tendrils)
function dnLatticeCanopy(x,y,z,ry,span,h){
 const sp=span==null?3.8:span,hh=h==null?3.1:h,lw=dCol(DPAL.livingWood),lw2=lw.clone().multiplyScalar(.9);
 /* 4 corner fluted pillar-fig trunks curving inward (+ optional mid-side trunks on wide spans) */
 const posts=[[-1,-1],[1,-1],[-1,1],[1,1]];
 if(sp>=5.4){posts.push([-1,0],[1,0]);}
 const tops=[];
 for(let pi=0;pi<posts.length;pi++){
  const [sx,sz]=posts[pi];
  const f0=loc(x,z,sx*sp*.43,sz*sp*.39,ry);
  const inRy=Math.atan2(x-f0[0],z-f0[1]);
  const trR=Math.max(.11,sp*.034);
  kput('dPleachTrunk',[f0[0],y,f0[1]],vQ(inRy,0,0),[trR,hh,trR],pi%2?lw:lw2);
  /* top of DPLEACHTRUNK lands +0.26*trR inward along inRy; add forked secondary limbs to weave into the lattice */
  const tx=f0[0]+Math.sin(inRy)*trR*.26,tz=f0[1]+Math.cos(inRy)*trR*.26;
  tops.push([tx,y+hh,tz,sx,sz]);
  const forkY=y+hh*.58,fx=f0[0]+Math.sin(inRy)*trR*.14,fz=f0[1]+Math.cos(inRy)*trR*.14;
  const bA=loc(x,z,sx*sp*.16,sz*sp*.38,ry),bB=loc(x,z,sx*sp*.38,sz*sp*.14,ry);
  dnLivingBough([fx,forkY,fz],[bA[0],y+hh+.06,bA[1]],trR*.52,lw,.18);
  dnLivingBough([fx,forkY+.12,fz],[bB[0],y+hh+.08,bB[1]],trR*.48,lw2,.18);
  kput('dFernRosette',[f0[0],y+.02,f0[1]],qEuler(0,pi*1.3,0),[.54,.42,.54],dCol(DPAL.foliage));
 }
 /* arched perimeter ring & tightly woven diagonal diamond lattice of living branches */
 const crY=y+hh+.06,hw=sp*.44,hd=sp*.40;
 const corners=[[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(q=>loc(x,z,q[0],q[1],ry));
 for(let c=0;c<4;c++){
  const c0=corners[c],c1=corners[(c+1)%4];
  dnLivingBough([c0[0],crY,c0[1]],[c1[0],crY,c1[1]],.052,lw,.20);
 }
 for(let i=-2;i<=2;i++){
  const u=i*.36;
  const d0=loc(x,z,-hw,clamp(u*hd*1.6,-hd,hd),ry),d1=loc(x,z,hw,clamp(-u*hd*1.6,-hd,hd),ry);
  const e0=loc(x,z,clamp(u*hw*1.6,-hw,hw),-hd,ry),e1=loc(x,z,clamp(-u*hw*1.6,-hw,hw),hd,ry);
  dnLivingBough([d0[0],crY+.02,d0[1]],[d1[0],crY+.08,d1[1]],.042,lw,.24);
  dnLivingBough([e0[0],crY+.05,e0[1]],[e1[0],crY+.02,e1[1]],.042,lw2,.24);
 }
 /* multi-tier billowing botanical leaf crown: scalloped outer eaves + lush mid-ring + sunlit central dome */
 const eaveN=sp>=5.2?14:11;
 for(let k=0;k<eaveN;k++){
  const a=k/eaveN*TAU+.19,scallop=.92+.12*Math.sin(k*2.7);
  const rx=Math.cos(a)*sp*.45*scallop,rz=Math.sin(a)*sp*.41*scallop;
  const p=loc(x,z,rx,rz,ry),cs=Math.max(1.15,sp*.34)*(.92+.18*((k*7)%3)/2);
  kput('dLeafClump',[p[0],crY+.18+(k%2)*.11,p[1]],vQ(ry+a+k*.7,.12,0),[cs,cs*.72,cs],dCol(DPAL.foliage));
  if(k%2===0){
   kput('dVineHang',[p[0],crY+.10,p[1]],qEuler(0,ry+a+.4,0),[.52,.68+.28*(k%3)*.5,.52],dCol(DPAL.foliage));
  }
 }
 const midN=8;
 for(let k=0;k<midN;k++){
  const a=k/midN*TAU+.42,p=loc(x,z,Math.cos(a)*sp*.25,Math.sin(a)*sp*.23,ry),cs=Math.max(1.30,sp*.38);
  kput('dLeafClump',[p[0],crY+.44+(k%2)*.09,p[1]],vQ(ry+k*1.15,-.06,.05),[cs,cs*.76,cs],dCol(DPAL.foliage));
 }
 for(let k=0;k<4;k++){
  const a=k/4*TAU+.78,p=loc(x,z,Math.cos(a)*sp*.09,Math.sin(a)*sp*.08,ry),cs=Math.max(1.38,sp*.40);
  kput('dLeafClump',[p[0],crY+.66+(k%2)*.08,p[1]],vQ(ry+k*1.6,.04,-.04),[cs,cs*.78,cs],dCol(DPAL.foliage));
 }
}

// ---------------------------------------------------------------- Thracian architectural vocabulary (Starosel, Sveshtari, Kazanlak, Seuthopolis)
// 8. Kazanlak / Starosel Thracian tumulus crepis retaining kerb ring around an earth mound or tholos toe
function dnTumulusCrepis(x,y,z,r,h,gapRy,gapW,stoneC,trimC){
 const st=stoneC||dCol(DPAL.cyclopean),tr=trimC||st.clone().multiplyScalar(1.08);
 const n=Math.max(16,Math.round(TAU*r/2.3)),ga=(gapW||0)/(2*r),segW=TAU*r/n+.08;
 for(let k=0;k<n;k++){
  const a=(k+.5)/n*TAU;
  if(ga>0){let d=Math.abs(((a-(gapRy||0))%TAU+TAU)%TAU);if(d>Math.PI)d=TAU-d;if(d<ga)continue;}
  const p=dnOnRing(x,z,r,a);
  vB('vStone',p[0],y,p[1],segW,h*.84,.58,a,st);
  vB('vStone',p[0],y+h*.82,p[1],segW+.04,h*.18,.72,a,tr);
 }
 if(ga>0){
  for(const s of[-1,1]){const p=dnOnRing(x,z,r+.12,(gapRy||0)+s*ga);vB('vStone',p[0],y,p[1],.78,h*1.18,.88,(gapRy||0)+s*ga,tr);}
 }
}
// 9. Tapered Thracian proto-Doric column with entasis, cushion echinus & bevelled square abacus capital
function dnThracianCol(x,y,z,r,h,c,wood){
 const col=c||(wood?dCol(DPAL.wood):dCol(DPAL.stone)),abH=Math.max(.10,h*.08),shH=Math.max(.4,h-abH-.08);
 vB(wood?'vWood':'vStone',x,y,z,r*2.35,.09,r*2.35,0,col.clone().multiplyScalar(.92));
 kput(wood?'dDoricColW':'dDoricCol',[x,y+.08,z],null,[r,shH,r],col);
 vB(wood?'vWood':'vStone',x,y+.08+shH,z,r*2.85,abH,r*2.85,0,col.clone().multiplyScalar(1.06));
}
// 10. Embossed lunate Thracian pelta crescent shield & solar umbo boss (echoing rhomphaia/sica wargear)
function dnPeltaShield(x,y,z,ry,s,copper){
 const f=loc(x,z,0,.05,ry),b=loc(x,z,0,.11,ry);
 kput(copper?'dPeltaCu':'dPeltaGilt',[f[0],y,f[1]],vQ(ry,0,0),[s,s*.92,s],null);
 vBall('dGiltBall',b[0],y-s*.07,b[1],s*.11);
}
// 11. Eaves row of sculpted Thracian Phrygian-horn / palmette antefixes along a roof line
function dnAntefixRow(x,y,z,ry,w,step,copper){
 const sp=step==null?1.4:step,n=Math.max(2,Math.floor((w-.3)/sp)),it=copper?'dAkroterionCu':'dAkroterion';
 for(let i=0;i<=n;i++){
  const u=-w*.46+(w*.92)*(i/n),p=loc(x,z,u,0,ry);
  kput(it,[p[0],y,p[1]],vQ(ry,0,0),[.24,.30,.24],null);
 }
}
// 12. Sveshtari four-armed Giant Caryatid / Telamon monolithic relief pier bracing an entablature
function dnTelamonPier(x,y,z,ry,h,stoneC,trimC){
 const st=stoneC||dCol(DPAL.cyclopean),tr=trimC||dCol(DPAL.trim),figC=st.clone().multiplyScalar(1.08);
 vB('vStone',x,y,z,.88,h,.68,ry,st);
 vB('vStone',x,y,z,1.06,h*.14,.84,ry,tr);
 vB('vStone',x,y+h-.24,z,1.12,.24,.90,ry,tr);
 const f=loc(x,z,0,.38,ry);
 /* carved high-relief Giant legs, kilt, chest, brow-banded head & four upraised Sveshtari arms holding the abacus */
 for(const s of[-1,1]){const lg=loc(f[0],f[1],s*.16,0,ry);vB('vStone',lg[0],y+h*.14,lg[1],.22,h*.28,.22,ry,figC);}
 vB('vStone',f[0],y+h*.38,f[1],.58,h*.12,.26,ry,tr);
 vB('vStone',f[0],y+h*.48,f[1],.54,h*.24,.28,ry,figC);
 vBall('vRock',f[0],y+h*.78,f[1],.20,figC,1.18);
 vB('dGilt',f[0],y+h*.80,f[1],.38,.06,.34,ry);
 for(const s of[-1,1]){
  const sh1=loc(f[0],f[1],s*.28,0,ry),up1=loc(f[0],f[1],s*.42,.04,ry);
  const sh2=loc(f[0],f[1],s*.24,-.02,ry),up2=loc(f[0],f[1],s*.22,.06,ry);
  vBeam([sh1[0],y+h*.68,sh1[1]],[up1[0],y+h-.20,up1[1]],.12,figC,'vStone');
  vBeam([sh2[0],y+h*.56,sh2[1]],[up2[0],y+h-.20,up2[1]],.11,figC,'vStone');
 }
}
// 13. Classical-Thracian Doric triglyph-metope entablature + triangular pediment + bronze Phrygian-horn akroteria
function dnThracianPediment(x,y,z,w,rise,d,ry,stoneC,trimC,o){
 o=o||{};const st=stoneC||dCol(DPAL.stone),tr=trimC||dCol(DPAL.trim),tympC=o.tympC||dCol(DPAL.sacred);
 const archH=.28,frzH=.46,entH=archH+frzH;
 /* Doric architrave & frieze block */
 vB('vStone',x,y,z,w+.18,archH,d+.14,ry,tr);
 vB('vStone',x,y+archH,z,w+.06,frzH,d+.04,ry,st);
 /* triglyph blocks & embossed bronze pelta metopes on the front face (+ry) */
 const nTrig=Math.max(3,Math.round(w/1.45)),sp=w/(nTrig-1);
 for(let i=0;i<nTrig;i++){
  const u=-w/2+i*sp,tp=loc(x,z,u,d/2+.05,ry);
  vB('vStone',tp[0],y+archH+.02,tp[1],.22,frzH-.04,.08,ry,tr);
  if(i<nTrig-1){
   const mp=loc(x,z,u+sp*.5,d/2+.03,ry);
   dnPeltaShield(mp[0],y+archH+frzH*.52,mp[1],ry,Math.min(.42,frzH*.82),(i%2)===1);
  }
 }
 /* projecting horizontal geison cornice + triangular stone pediment (VGABLE ridge along local X -> rotate ry+PI/2) */
 const py=y+entH;
 vB('vStone',x,py,z,w+.42,.18,d+.36,ry,tr);
 kput('vGableSt',[x,py+.16,z],qEuler(0,ry+Math.PI/2,0),[d+.24,rise,w+.36],tr);
 const tymp=loc(x,z,0,.07,ry);
 kput('vGableSt',[tymp[0],py+.20,tymp[1]],qEuler(0,ry+Math.PI/2,0),[d+.14,Math.max(.25,rise-.22),Math.max(.8,w-.68)],tympC);
 /* central tympanum device (all-seeing Eye or bronze pelta-rosette) */
 const dev=loc(x,z,0,d/2+.16,ry);
 if(o.device==='pelta')dnPeltaShield(dev[0],py+.18+rise*.38,dev[1],ry,Math.min(.72,rise*.62),false);
 else dnEyeMedallion(dev[0],py+.18+rise*.40,dev[1],ry,Math.min(.52,rise*.42));
 /* apex + corner Thracian Phrygian-horn bronze akroteria */
 const ak=o.copper?'dAkroterionCu':'dAkroterion',af=loc(x,z,0,d/2-.05,ry);
 kput(ak,[af[0],py+.14+rise,af[1]],vQ(ry,0,0),[.46,.76,.46],null);
 for(const s of[-1,1]){
  const cf=loc(x,z,s*(w/2+.12),d/2-.05,ry);
  kput(ak,[cf[0],py+.16,cf[1]],vQ(ry,0,-s*.22),[.34,.54,.34],null);
 }
 return py+.16+rise;
}
// 14. Odrysian / Seuthopolis Thracian prostas portico (stylobate, Doric echinus columns / Sveshtari telamones, tile roof, pediment)
function dnThracianPortico(x,y,z,w,d,h,ry,stoneC,trimC,o){
 o=o||{};const st=stoneC||dCol(DPAL.stone),tr=trimC||dCol(DPAL.trim),nCols=o.cols||4,rise=o.rise==null?Math.max(1.05,w*.19):o.rise;
 vB('vStone',x,y-.18,z,w+.44,.22,d+.36,ry,st.clone().multiplyScalar(.9));
 if(o.checker!==false)dnChecker(x,y+.03,z,w-.2,d-.2,ry);
 const colZ=d/2-.28,colR=o.colR==null?.24:o.colR,half=(w-.6)/2,sp=(w-.6)/Math.max(1,nCols-1);
 const inner4=nCols===4?Math.min(half-(colR*2+.34),Math.max(half/3,(o.doorW==null?1.85:o.doorW)/2+colR+.18)):0;
 for(let i=0;i<nCols;i++){
  const u=nCols===4?(i===0?-half:i===1?-inner4:i===2?inner4:half):(-half+i*sp),cp=loc(x,z,u,colZ,ry);
  if(o.telamon&&(i===1||i===nCols-2)&&nCols>=4)dnTelamonPier(cp[0],y,cp[1],ry,h,st,tr);
  else dnThracianCol(cp[0],y,cp[1],colR,h,tr,!!o.woodCols);
 }
 /* rear antae pilasters against wall */
 for(const s of[-1,1]){const ap=loc(x,z,s*(w/2-.22),-d/2+.22,ry);vB('vStone',ap[0],y,ap[1],.38,h,.38,ry,st);}
 /* tile roof behind the front pediment + lateral eaves antefixes */
 kput('dGableTile',[x,y+h+.74,z],qEuler(0,ry+Math.PI/2,0),[d+.18,rise+.14,w+.28],null);
 for(const s of[-1,1]){const ep=loc(x,z,s*(w/2+.16),0,ry);dnAntefixRow(ep[0],y+h+.86,ep[1],ry+s*Math.PI/2,d-.4,1.35,!!o.copper);}
 const fp=loc(x,z,0,d/2-.32,ry);
 return dnThracianPediment(fp[0],y+h,fp[1],w,.98*rise,.68,ry,st,tr,o);
}
