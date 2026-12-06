// prefix: wd
// ================================================================= wd_octagonal_platform: the Wardens' eight-sided covered platform
// The tribe's landmark (SCOPE 3.3, item 3): a carved sandstone plinth and its stair, eight red-stained cedar columns on stone bases
// on pot-shaped stone bases under carved corbels (the chaitya pillars' grammar, not stacked bracket sets), pale carved
// balustrades in seven bays (the front bay open to the stair), the octagonal roof nearly straight with only a slight flare at its
// eave and corners, slightly domed, verdigris ridge caps with a knob at each foot, and a pot (kalasha) finial; two roofs with the lantern between
// them on the larger. The owner, 2026-12-05: "a bit less explicitly Chinese" (the first take had a strongly swept roof, upswept
// corner curls, stacked brackets and a gourd finial).
// The roof's surface is one sheet: at angle t round and height v up the roof, its radius is the octagon's at t (shrinking from
// the eave to the top), its height rise x (1 - (1 - v)^1.45): a low, slightly domed octagon, closer to a chhatri than a pagoda,
// each corner lifted a little toward the eave.
// Def: wd-octagon (v 0 everyday, one roof, shingles; 1 civic, glazed tile; 2 civic, two roofs; 3 everyday, two roofs).
const WD_OCT_A0=Math.PI/8;
/* the octagon's radius at angle t for a corner radius Rc (corners at pi/8 + k pi/4), and how near t is to a corner (1 at it) */
function wdOctR(t,Rc){const q=Math.PI/4,f=((t-WD_OCT_A0)%q+q)%q;return Rc*Math.cos(Math.PI/8)/Math.cos(f-Math.PI/8);}
function wdOctC(t){const q=Math.PI/4,f=((t-WD_OCT_A0)%q+q)%q;return Math.pow(Math.abs(f-Math.PI/8)/(Math.PI/8),3);}
function wdOctPts(Rc){const out=[];for(let i=0;i<8;i++){const a=WD_OCT_A0+i*Math.PI/4;out.push([Math.cos(a)*Rc,Math.sin(a)*Rc]);}return out;}
/* one roof: its tiles (or shingles) over, the stained boards under, the fascia round the eave, the hip ridges, their knobs */
function wdOctRoof(r,key,civic,S){const pt=(u,v,dy)=>{const t=WD_OCT_A0+u*TAU,c=wdOctC(t),Rc=r.Re+(r.Rt-r.Re)*v,rr=wdOctR(t,Rc)*(1+.02*c*(1-v));
  const y=r.y+r.rise*(1-Math.pow(1-v,1.45))+r.lift*c*Math.pow(1-v,3)+(dy||0);return [Math.cos(t)*rr,y,Math.sin(t)*rr];};
 psurf(key,(u,v)=>pt(u,v,0),64,10,wdPal(key),{up:true});
 psurf('lacq',(u,v)=>pt(u,v*.92,-.16),64,6,wdPal('lacq'));
 psurf('lacq',(u,v)=>{const p=pt(u,0,0);p[1]-=.16*v;return p;},64,1,wdPal('lacq'));
 /* the hips: a ridge of caps down each corner, a verdigris knob at its foot */
 const cap=civic?'verd':key;for(let i=0;i<8;i++){const u=i/8,P0=[];for(let k=0;k<=5;k++){const p=pt(u,k/5,.07);P0.push(p);}
  for(let k=0;k<5;k++)beam(cap,P0[k],P0[k+1],civic?.09:.08,wdPal(cap),true,6);
  const e=P0[0];sph('verd',e[0],e[1]+.06,e[2],civic?.13:.1,wdPal('verd'),1,8);S.knobs++;}}
function wdOctBuild(O){const S={columns:0,brackets:0,balusters:0,steps:0,roofs:0,knobs:0};wdRegister(O.parts,0,0);
 const R=O.R,pl=O.plinth,sw=2*R*Math.sin(Math.PI/8)-.5;
 /* the plinth: a footing course, the carved body, the paving's coping */
 prism('sand',wdCCW(wdOctPts(O.Rp+.12)),0,.22,wdPal('stoneW'));prism('sand',wdCCW(wdOctPts(O.Rp)),.22,pl-.08,wdPal('sand'));
 prism('floor',wdCCW(wdOctPts(O.Rp+.08)),pl-.08,pl,wdPal('floor'));
 /* the stair into the front bay, its cheek walls */
 for(let k=0;k<O.steps;k++){box('sand',0,0,O.ap+(O.steps-k-.5)*O.run,sw,(k+1)*O.rise,O.run,wdPal('sand'));S.steps++;}
 for(const s of [-1,1])box('sand',s*(sw/2+.15),0,O.ap+O.steps*O.run/2,.3,pl+.12,O.steps*O.run,wdPal('balus'));
 /* the columns on their pot bases, the carved corbels, the beam ring */
 const yB=O.yB,cr=O.civic?.2:.17;
 for(const c of O.cols){lathe('sand',c.x,c.z,[[cr+.12,pl],[cr+.2,pl+.16],[cr+.06,pl+.44],[cr,pl+.52]],8,wdPal('balus'));
  cyl('lacq',c.x,pl+.52,c.z,cr,O.colH-.52,wdPal('lacq'),10,cr*.94);S.columns++;
  /* a cushion capital, then a two-step corbel reaching out under the purlin (no tangent arms) */
  W(c.x,yB,c.z,Math.atan2(c.x,c.z),()=>{lathe('sand',0,0,[[cr,-.3],[cr+.14,-.14],[cr+.12,0]],8,wdPal('balus'));
   box('lacq',0,0,.12,.3,.2,.62,wdPal('lacq'));box('lacq',0,.2,.25,.3,.18,.95,wdPal('lacq'));S.brackets++;});}
 for(let i=0;i<8;i++){const a=O.cols[i],b=O.cols[(i+1)%8];beam('lacq',[a.x,yB+.12,a.z],[b.x,yB+.12,b.z],.24,wdPal('lacq'),false);
  /* the eave's purlin ring over the brackets' arms */
  const f=(O.R+.55)/O.R;beam('lacq',[a.x*f,O.yE-.08,a.z*f],[b.x*f,O.yE-.08,b.z*f],.18,wdPal('lacq'),false);}
 /* the balustrades: seven bays, the front one (between columns 7 and 0) open to the stair */
 for(let i=0;i<7;i++){const a=O.cols[i],b=O.cols[i+1],sh=(p,q)=>{const L=Math.hypot(q.x-p.x,q.z-p.z);return [p.x+(q.x-p.x)*cr*1.4/L,p.z+(q.z-p.z)*cr*1.4/L];};
  wdRail(sh(a,b),sh(b,a),pl,{key:'sand',col:'balus',h:.95,step:.28,top:.14,r:.05});S.balusters+=Math.round(Math.hypot(b.x-a.x,b.z-a.z)/.28)-1;}
 /* the roofs, and the lantern between two */
 wdOctRoof(O.r1,O.roof,O.civic,S);S.roofs++;
 if(O.drum){const D=O.drum,pts=wdOctPts(D.r);
  for(let i=0;i<8;i++){const a=pts[i],b=pts[(i+1)%8];cyl('lacq',a[0],D.y0,a[1],.11,D.h,wdPal('lacq'),8);
   beam('lacq',[a[0],D.y0+.08,a[1]],[b[0],D.y0+.08,b[1]],.18,wdPal('lacq'),false);beam('lacq',[a[0],D.y0+D.h-.1,a[1]],[b[0],D.y0+D.h-.1,b[1]],.2,wdPal('lacq'),false);
   /* the screen: three plain mullions in each panel */
   for(let k=1;k<=3;k++){const t=k/4,x=a[0]+(b[0]-a[0])*t,z=a[1]+(b[1]-a[1])*t;beam('pole',[x,D.y0+.16,z],[x,D.y0+D.h-.2,z],.05,wdPal('lacq'),false);}}
  /* the dark inside the lantern */
  prism('plain',wdCCW(wdOctPts(D.r-.25)),D.y0,D.y0+D.h,wdPal('cave'));
  wdOctRoof(O.r2,O.roof,O.civic,S);S.roofs++;}
 /* the finial: a kalasha, the pot on its lotus disc, its neck and a small bud (a civic platform's larger) */
 const yt=O.top-.05,f=O.fin,k=O.civic?1:.8;cyl('verd',0,yt,0,.42,.14,wdPal('verd'),12,.36);
 lathe('verd',0,0,[[.1,yt+.14],[.3*k,yt+.24*k+.14],[.3*k,yt+.42*k+.14],[.12,yt+.6*k+.14],[.1,yt+.7*k+.14],[.18*k,yt+.76*k+.14],[.02,yt+f*.9]],12,wdPal('verd'));
 /* the way in: the stair's foot */
 door(0,0,O.ap+O.steps*O.run,0,sw,O.colH);
 for(const k in S)wdSet(k,S[k]);wdSet('tiers',O.tiers);wdSet('roofKey',O.roof);return S;}
const WD_OCT_BOX=[0,1,2,3].map(v=>wdOct(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-octagon',name:'Warden: an eight-sided covered platform',seed:9901,cut:false,w:WD_OCT_BOX.w,d:WD_OCT_BOX.d,h:WD_OCT_BOX.h,budget:60000,
 tags:{types:['civic'],wealth:'middle',style:'warden',role:'platform'},
 note:'the Warden Tribe\'s eight-sided covered platform (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3): an open octagon of red-stained cedar columns on a carved sandstone plinth, pale balustrades, the ochre roof, nearly straight with a slight flare at its eave, verdigris ridges and a pot finial. v 0 everyday (ochre-slipped cedar shingles), v 1 civic (low-fire ochre-glazed tiles), v 2 civic with the lantern and a second roof, v 3 everyday with two roofs. Watch-decks, markets and council pavilions on piers, bench lips and bridgeheads',
 build(o){wdOctBuild(wdOct(o.v|0));}});
