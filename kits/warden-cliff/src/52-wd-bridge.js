// prefix: wd
// ================================================================= wd_suspension_bridge: the plank walkway on wallhemp ropes
// SCOPE 3.3, item 4: the walk across a cascade or a fissure between benches. Two footropes carry planks laid across them every
// 0.32 m, sagging a 22nd of the span; two handropes 1.05 m over the deck rise at the ends to the crossbars of the gate frames; a
// hanger every metre; every rope runs on over the abutment to an anchor stone behind it. The abutments are coursed sandstone with
// paved tops; the gate frames red-stained cedar under a small shingle cap with verdigris knobs.
// Def: wd-bridge (v 0 a 24 m span; v 1 36 m).
function wdBridgeBuild(B){const S={planks:0,hangers:0,ropes:0},sp=B.span,h2=sp/2,dw=B.dw,yA=B.yA,gt=yA+B.gateH;wdRegister(B.parts,0,0);
 const hand=x=>wdDeckY(B,x)+B.rail+(B.gateH-.25-B.rail)*Math.pow(Math.abs(2*x/sp),8);
 const curve=(f,z)=>{const pts=[],n=Math.max(24,Math.round(sp/1.2));for(let i=0;i<=n;i++){const x=-h2+sp*i/n;pts.push([x,f(x),z]);}return pts;};
 for(const s of [-1,1]){const xa=s*(h2+B.ab.d/2),xg=s*(h2+.3),xn=s*(h2+B.ab.d+B.anch*.6);
  /* the abutment: a footing course, the coursed body, the paved top */
  box('sand',xa,0,0,B.ab.d+.3,.3,B.ab.w+.3,wdPal('stoneW'));box('sand',xa,.3,0,B.ab.d,yA-.4,B.ab.w,wdPal('sand'));box('floor',xa,yA-.1,0,B.ab.d+.1,.1,B.ab.w+.1,wdPal('floor'));
  /* the gate frame: two posts, the crossbar, its shingle cap and verdigris knobs */
  for(const zs of [-1,1]){const z=zs*(dw/2+.42);cyl('sand',xg,yA,z,.24,.3,wdPal('balus'),8);cyl('lacq',xg,yA+.3,z,.15,B.gateH-.3,wdPal('lacq'),10);sph('verd',xg,gt+.32,zs*(dw/2+1),.1,wdPal('verd'),1,8);}
  box('lacq',xg,gt-.12,0,.3,.3,dw+1.8,wdPal('lacq'));box('lacq',xg,gt-.7,0,.2,.18,dw+1,wdPal('lacq'));
  for(const t of [-1,1])box('shingle',xg+t*.24,gt+.12,0,.56,.07,dw+2,wdPal('shingle'),0,0,-t*.5);
  /* the anchor stone behind the abutment */
  box('sand',xn,0,0,1.3,1,dw+1.2,wdPal('stoneW'));
  /* each rope's run off the span: footropes over the abutment's top to the stone, handropes over the crossbar to it */
  for(const zs of [-1,1]){const zf=zs*dw/2,zh=zs*(dw/2+.06);
   cord('rope',[[s*h2,yA-.06,zf],[s*(h2+B.ab.d-.25),yA+.06,zf],[xn-s*.5,.95,zf*.8]],.035,wdPal('rope'));
   cord('rope',[[s*h2,gt-.25,zh],[xg,gt+.04,zh],[xn-s*.4,1.0,zh*.7]],.03,wdPal('rope'));S.ropes+=2;}}
 /* the span: footropes and handropes, the hangers, the planks */
 for(const zs of [-1,1]){cord('rope',curve(x=>wdDeckY(B,x)-.06,zs*dw/2),.035,wdPal('rope'));cord('rope',curve(hand,zs*(dw/2+.06)),.03,wdPal('rope'));
  for(let x=-h2+B.hanger;x<h2-.1;x+=B.hanger){beam('rope',[x,wdDeckY(B,x)-.06,zs*dw/2],[x,hand(x),zs*(dw/2+.06)],.014,wdPal('rope'),true,4);S.hangers++;}}
 for(let x=-h2+.16;x<h2;x+=B.plank){const sl=B.sag*8*x/(sp*sp);box('plank',x,wdDeckY(B,x)-.04,0,.26,.05,dw+.14,wdPal('plank'),0,0,Math.atan(sl));S.planks++;}
 /* the way in: the west gate */
 door(-h2-.6,yA,0,-Math.PI/2,dw,2.1);
 wdSet('span',sp);wdSet('sag',B.sag);for(const k in S)wdSet(k,S[k]);return S;}
const WD_BRI_BOX=[0,1].map(v=>wdBridge(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-bridge',name:'Warden: a plank suspension bridge',seed:9906,cut:false,w:WD_BRI_BOX.w,d:WD_BRI_BOX.d,h:WD_BRI_BOX.h,budget:60000,
 tags:{types:['infrastructure'],wealth:'middle',style:'warden',role:'bridge'},
 note:'a Warden suspension walkway (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3): planks laid across two wallhemp footropes, two handropes rising to the crossbars of red-stained cedar gate frames, a hanger every metre, every rope anchored to a stone behind its sandstone abutment. Across cascades and fissures between benches. v 0 a 24 m span, v 1 36 m',
 build(o){wdBridgeBuild(wdBridge(o.v|0));}});
