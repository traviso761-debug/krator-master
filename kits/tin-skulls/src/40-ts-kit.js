// prefix: ts
// ================================================================= THE TOOLKIT: walls with real door gaps, vaults and gables, slabs in
// any plane, leaves and covers (never a black void), the plates, the serial stencil, the yard things (PLAN.md, step T2)
// A shanty's plan is in its own frame: x along the row of cells, front +z. Every doorway is a gap cut in its wall with a leaf
// standing in it (svLeaf: a hide flap, a plank, a plate or an Ancient hatch); every vent is a cover over solid wall (a hide
// screen, a plate shutter, an Ancient pane in its frame).
/* the doors this page cut for planned rooms (kits/interiors API.md section 7: the harness's doors-cut assert reads it) */
function tsCut(planned,cut,first){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K.tinskull||(K.tinskull={planned:0,cut:0,uncut:0,first:[]});
 T.planned+=planned;T.cut+=cut;T.uncut+=planned-cut;if(first&&T.first.length<12)T.first.push(first);}
/* a convex outline extruded: in the x-y plane between z0 and z1 (tsSlabXY), or in the z-y plane between x0 and x1 (tsSlabZY);
   the outline's points are [[x, y]...] or [[z, y]...] in this frame, any winding */
function tsCcw(pts){let a=0;for(let i=0;i<pts.length;i++){const p=pts[i],q=pts[(i+1)%pts.length];a+=p[0]*q[1]-q[0]*p[1];}return a>0?pts:pts.slice().reverse();}
function tsSlabXY(mk,col,z0,z1,pts){WX(0,0,0,0,-PI/2,0,()=>prism(mk,tsCcw(pts.map(p=>[p[0],p[1]])),-z1,-z0,col));}
function tsSlabZY(mk,col,x0,x1,pts){WX(0,0,0,PI/2,-PI/2,0,()=>prism(mk,tsCcw(pts.map(p=>[-p[0],p[1]])),-x1,-x0,col));}
/* a wall along x at z (its thickness t centred there), from y0 to y0 + h, with gaps [{x, w, h}] cut to their height */
function tsWallX(mk,col,x0,x1,z,y0,h,t,gaps){const G=(gaps||[]).slice().sort((a,b)=>a.x-b.x);let x=x0;
 for(const g of G){const a=g.x-g.w/2,b=g.x+g.w/2;if(a-x>.02)box(mk,(x+a)/2,y0,z,a-x,h,t,col);if(g.h<h-.03)box(mk,g.x,y0+g.h,z,g.w,h-g.h,t,col);x=b;}
 if(x1-x>.02)box(mk,(x+x1)/2,y0,z,x1-x,h,t,col);}
/* a wall along z at x */
function tsWallZ(mk,col,x,z0,z1,y0,h,t){box(mk,x,y0,(z0+z1)/2,t,h,z1-z0,col);}
/* a half-ellipse vault along z over a cell centred at cx: half-span a, springing at hs, rise b; n strips */
function tsArc(a,hs,b,n){const P=[];for(let i=0;i<=n;i++){const th=i/n*PI;P.push([Math.cos(th)*a,hs+Math.sin(th)*b]);}return P;}
function tsVault(mk,col,cx,z0,z1,a,hs,b,t,n){const P=tsArc(a,hs,b,n||10);
 for(let i=0;i<P.length-1;i++)plane4(mk,[cx+P[i][0],P[i][1],z0],[cx+P[i+1][0],P[i+1][1],z0],[cx+P[i][0],P[i][1],z1],t,col);}
/* the gable end of such a vault at z (thickness t), with a door of w x h at the middle (null: whole) */
function tsGable(mk,col,cx,z,a,hs,b,t,door){const n=12,z0=z-t/2,z1=z+t/2,yAt=x=>hs+b*Math.sqrt(Math.max(0,1-(x*x)/(a*a)));
 if(!door){const P=[[-a,0]];for(let i=0;i<=n;i++){const x=-a+2*a*i/n;P.push([x,yAt(x)]);}P.push([a,0]);tsSlabXY(mk,col,z0,z1,P.map(p=>[cx+p[0],p[1]]));return;}
 const dw=door.w/2;for(const s of[-1,1]){const P=[[s*dw,0],[s*a,0]];for(let i=0;i<=n;i++){const x=s*(a-(a-dw)*i/n);P.push([x,yAt(x)]);}
  tsSlabXY(mk,col,z0,z1,P.map(p=>[cx+p[0],p[1]]));}
 const top=[[-dw,door.h],[dw,door.h]];for(let i=0;i<=6;i++){const x=dw-2*dw*i/6;top.push([x,yAt(x)]);}
 if(yAt(0)-door.h>.04)tsSlabXY(mk,col,z0,z1,top.map(p=>[cx+p[0],p[1]]));}
/* the leaf in a doorway: hide, plank, plate or an Ancient hatch; never a void */
function tsLeaf(kind,x,y,z,yaw,w,h,o){o=o||{};
 const mk=kind==='hide'?'hide':kind==='plate'?'plate':kind==='hatch'?'hull':'wood',col=kind==='hide'?P('hide'):kind==='plate'?P('plate'):kind==='hatch'?P('hull'):P('wood');
 const D=svLeaf(x,y,z,yaw,w*.96,h*.98,{mk,col,t:kind==='hide'?.03:kind==='hatch'?.08:.05,ajar:o.ajar==null?.3:o.ajar,locked:false,
  name:o.name||(kind==='hide'?'hide flap':kind==='hatch'?'Ancient hatch':kind+' door'),split:false});
 if(kind==='hatch')W(x,y,z,yaw,()=>{box('alloy',0,-.04,.05,w+.16,.08,.08,P('alloy'));box('alloy',0,h,.05,w+.16,.08,.08,P('alloy'));
  for(const s of[-1,1])box('alloy',s*(w/2+.04),0,.05,.08,h,.08,P('alloy'));box('plain',0,h+.02,.095,w*.5,.04,.01,P('strip'));});   /* the strip on the lintel's face (the leaf swings) */
 else if(kind==='plate')W(x,y,z,yaw,()=>{for(const s of[-1,1])cyl('pole',s*(w/2+.05),0,.02,.05,h+.1,P('pole'),6);box('pole',0,h,.02,w+.2,.08,.08,P('pole'));});
 else W(x,y,z,yaw,()=>{for(const s of[-1,1])cyl('pole',s*(w/2+.04),0,.02,.045,h+.08,P('pole'),6);box('pole',0,h,.02,w+.16,.07,.07,P('pole'));});
 return D;}
/* a cover over solid wall: a hide screen with a slit, a plate shutter on its pin, an Ancient pane in its frame */
function tsVent(kind,x,y,z,yaw,w,h){W(x,y,z,yaw,()=>{
 if(kind==='glass'){box('alloy',0,-.06,.03,w+.12,.06,.06,P('alloy'));box('alloy',0,h,.03,w+.12,.06,.06,P('alloy'));
  for(const s of[-1,1])box('alloy',s*(w/2+.03),0,.03,.06,h,.06,P('alloy'));box('glass',0,0,.03,w,h,.02,0x9fb8c0);}
 else if(kind==='plate'){ellip('plate',0,h/2,.05,w*.62,h*.6,.05,P('plate'),0,8);cyl('iron',0,h*.95,.06,.025,.06,P('iron'),5);}
 else{box('hide',0,0,.04,w,h,.02,P('hide'));box('plain',0,h*.55,.05,w*.7,.03,.005,P('black'));box('pole',0,h,.05,w+.14,.05,.05,P('pole'));}});}
/* a stencilled serial: a pale ground and black strokes, four figures and a letter (the band's mark by every door) */
function tsStencil(x,y,z,yaw,serial,red){W(x,y,z,yaw,()=>{box('plain',0,0,.01,.62,.2,.01,P(red?'plate':'hullEtched'));
 const s=String(serial||'0000-A');for(let i=0;i<5;i++){const c=s.charCodeAt(i===4?5:i)||48;
  box('plain',-.24+i*.12,.04,.017,.07,.03,.004,P(red&&i===4?'red':'black'));if(c%2)box('plain',-.24+i*.12,.085,.017,.02,.06,.004,P('black'));
  box('plain',-.24+i*.12,.14,.017,.07,.03,.004,P('black'));if(c%3)box('plain',-.27+i*.12,.085,.017,.02,.06,.004,P('black'));}});}
/* Stalker plates riveted over a face w x h (overlapping scales of plate like shingles, waxed or not), standing at z facing +z */
function tsPlates(x,y,z,yaw,w,h,waxed){W(x,y,z,yaw,()=>{const nx=Math.max(1,Math.round(w/.42)),ny=Math.max(1,Math.round(h/.34)),cw=w/nx,ch=h/ny;
 /* a backing sheet, then the scales row on row from the top down, each row lapping the one below, every scale tipped out at
    its foot and riveted at its head; a scale in five is an odd one (a waxed one on a bare wall, a scuffed one on a waxed) */
 box('plate',0,0,0,w,h,.02,P('hullEtched'));
 for(let j=ny-1;j>=0;j--)for(let i=0;i<nx;i++){const px=-w/2+(i+.5)*cw+(j%2?cw*.5:0),py=(j+.42)*ch;if(px>w/2-cw*.3)continue;
  const odd=KRAND.hash(9569,i,j)%5===0,col=P((waxed!==odd)?'plateWax':'plate');
  WX(px,py,.03+(j%2)*.014,0,-.12,(KRAND.unit(KRAND.hash(9569,i,j,1))-.5)*.12,()=>box('plate',0,-ch*.55,0,cw*.98,ch*1.18,.018,col));
  sph('iron',px,py+ch*.48,.06,.018,P('iron'),1,4);}});}
/* a plated helmet (the Stalker-mimic's tin skull) */
function tsHelm(x,y,z){sph('plate',x,y,z,.16,P('plate'),1.1,8);box('plain',x,y-.02,z+.14,.18,.04,.02,P('black'));sph('plain',x,y+.02,z+.15,.03,P('cyan'),1,5);}
function tsHelmRow(x,y,z,yaw,n){W(x,y,z,yaw,()=>{box('pole',0,1.5,0,n*.38+.2,.06,.06,P('pole'));
 for(const s of[-1,1])cyl('pole',s*(n*.19+.06),0,0,.035,1.56,P('pole'),5);   /* the rail on two stakes */for(let i=0;i<n;i++){const px=-n*.19+.19+i*.38;cyl('pole',px,1.5,.06,.02,.1,P('pole'),4);tsHelm(px,1.72,.1);}});}
/* a totem of Stalker scrap: a pole, a sensor head, plates and a harpoon arm */
function tsTotem(x,y,z,h){W(x,y,z,0,()=>{cyl('pole',0,0,0,.07,h,P('pole'),7);sph('plate',0,h,0,.26,P('plate'),1.1,10);sph('plain',0,h+.02,.22,.07,P('cyan'),1,6);
 for(let i=0;i<3;i++)ellip('plate',0,h*(.45+i*.15),.08,.22,.16,.06,P(i%2?'plateWax':'plate'),0,7);beam('alloy',[0,h*.75,0],[.55,h*.62,.18],.05,P('alloy'),true,6);});}
/* the yard things */
function tsWaxPot(x,y,z){W(x,y,z,0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;sph('rock',Math.cos(a)*.3,.08,Math.sin(a)*.3,.12,P('rock'),.7,6);}
 smokeAt(0,.2,0,{r:.1,kind:'fire'});cyl('iron',0,.2,0,.26,.34,P('iron'),10,.3);cyl('wax',0,.5,0,.25,.04,P('wax'),10);});}
function tsSkins(x,y,z){W(x,y,z,0,()=>{for(const a of[0,2.1,4.2])beam('pole',[Math.cos(a)*.5,0,Math.sin(a)*.5],[0,1.7,0],.04,P('pole'),true,5);
 for(let i=0;i<3;i++)ellip('hide',Math.cos(i*2.1)*.18,1.1,Math.sin(i*2.1)*.18,.14,.3,.12,P('hide'),0,7);});}
function tsHitch(x,y,z,w){W(x,y,z,0,()=>{for(const s of[-1,1])cyl('pole',s*w/2,0,0,.06,1.1,P('pole'),6);box('pole',0,1.0,0,w+.2,.07,.07,P('pole'));});}
function tsPlateRack(x,y,z){W(x,y,z,0,()=>{for(const s of[-1,1])cyl('pole',s*.8,0,0,.05,1.5,P('pole'),6);for(const yy of[.5,1.0,1.4])box('pole',0,yy,0,1.7,.05,.05,P('pole'));
 for(let i=0;i<4;i++)ellip('plate',-.6+i*.4,1.1,.05,.18,.24,.05,P('plate'),0,7);box('iron',0,0,.7,.5,.6,.4,P('iron'));});}
/* the cut-away: a berm or a plinth stays whole (CUTC's flag off while it draws) */
function tsNoCut(fn){const keep=CUTC;CUTC=[keep[0],keep[1],keep[2],0];try{fn();}finally{CUTC=keep;}}
/* a drift of sand: the top half of an ellipsoid rx x h x rz turned by yaw, nothing under the ground (a dune heaped on a wreck) */
function tsDrift(x,z,rx,h,rz,yaw,n){n=n||14;W(x,0,z,yaw||0,()=>psurf('sand',(u,v)=>{const a=u*TAU,t=Math.sin(v*PI/2),c=Math.cos(v*PI/2);return[Math.cos(a)*rx*c,h*t,Math.sin(a)*rz*c];},n,Math.max(3,n>>2),P('sand'),{up:true}));}
