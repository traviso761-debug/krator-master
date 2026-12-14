// prefix: ddv
// ================================================================= THE TOOLKIT: round walls and shells with real door gaps, slabs, leaves
// and covers (never a black void), the tors, the band's sign (PLAN.md section 4). Taken from kits/archmen 40-am-kit.js and
// kits/tin-skulls 40-ts-kit.js (2026-12-14), renamed to this kit's prefix.
// Bearings: a plan uses bearings b (x = sin b, z = cos b: b = 0 is the front, +z); the engine's sector() and lathe() take angles a
// (x = cos a, z = sin a). ddvA(b) turns one into the other. Every doorway is a gap cut in its wall with a leaf standing in it (svLeaf:
// a hide, a flap, a plank, a pole lattice); every vent is a mat or a hide over solid wall.
const ddvA=b=>PI/2-b;
/* the doors this page cut for planned rooms (kits/interiors API.md section 7: the harness's doors-cut assert reads it) */
function ddvCut(planned,cut,first){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K.dustdevil||(K.dustdevil={planned:0,cut:0,uncut:0,first:[]});
 T.planned+=planned;T.cut+=cut;T.uncut+=planned-cut;if(first&&T.first.length<12)T.first.push(first);}
function ddvProfFrom(prof,y0){const out=[];for(let i=0;i<prof.length;i++){const p=prof[i];
  if(p[1]>=y0){if(!out.length&&i>0){const q=prof[i-1],t=(y0-q[1])/((p[1]-q[1])||1);out.push([q[0]+(p[0]-q[0])*t,y0]);}out.push(p);}}
 return out.length>1?out:null;}
function ddvGapsA(gaps,R){return(gaps||[]).map(g=>{const hw=Math.min(PI*.45,(g.w/2)/Math.max(.3,R)),a=ddvA(g.b);return{a0:a-hw,a1:a+hw,h:g.h};}).sort((p,q)=>p.a0-q.a0);}
function ddvSpans(G){if(!G.length)return[[0,TAU]];const out=[];for(let i=0;i<G.length;i++){const a=G[i].a1,b=i+1<G.length?G[i+1].a0:G[0].a0+TAU;if(b-a>1e-3)out.push([a,b]);}return out;}
/* a ring wall of radius R (thickness t) from y0 to y0 + h with door gaps [{b, w, h}] */
function ddvRingWall(mk,cx,cz,R,t,y0,h,col,gaps){const G=ddvGapsA(gaps,R),r0=R-t/2,r1=R+t/2;
 for(const s of ddvSpans(G))sector(mk,cx,cz,r0,r1,s[0],s[1],y0,y0+h,col);
 for(const g of G)if(g.h<h-.05)sector(mk,cx,cz,r0,r1,g.a0,g.a1,y0+g.h,y0+h,col,3);}
/* a shell of revolution (a wickiup, a sweat lodge): outer profile prof [[r, y]...], lined at thickness t (the lining faces in),
   with door gaps [{b, w, h}] where only the part above the opening is drawn */
function ddvShell(mk,cx,cz,prof,seg,col,gaps,t,o){o=o||{};const R=prof[0][0],G=ddvGapsA(gaps,R);
 const lin=t>0?prof.map(p=>[Math.max(0,p[0]-t),p[1]]):null;
 for(const s of ddvSpans(G)){const n=Math.max(3,Math.round(seg*(s[1]-s[0])/TAU));lathe(mk,cx,cz,prof,n,col,{a0:s[0],a1:s[1]});
  if(lin)lathe(o.inMk||mk,cx,cz,lin,n,o.inCol||col,{a0:s[0],a1:s[1],inward:true});}
 for(const g of G){const gy=prof[0][1]+g.h,up=ddvProfFrom(prof,gy);if(!up)continue;lathe(mk,cx,cz,up,3,col,{a0:g.a0,a1:g.a1});
  if(lin){const ui=ddvProfFrom(lin,gy);if(ui)lathe(o.inMk||mk,cx,cz,ui,3,o.inCol||col,{a0:g.a0,a1:g.a1,inward:true});}}}
/* a convex outline extruded in the z-y plane between x0 and x1 (a tent's gable end); points [[z, y]...], any winding */
function ddvCcw(pts){let a=0;for(let i=0;i<pts.length;i++){const p=pts[i],q=pts[(i+1)%pts.length];a+=p[0]*q[1]-q[0]*p[1];}return a>0?pts:pts.slice().reverse();}
function ddvSlabZY(mk,col,x0,x1,pts){WX(0,0,0,PI/2,-PI/2,0,()=>prism(mk,ddvCcw(pts.map(p=>[-p[0],p[1]])),-x1,-x0,col));}
/* a wall along x at z (thickness t), from y0 to y0 + h, with gaps [{x, w, h}] cut to their height */
function ddvWallX(mk,col,x0,x1,z,y0,h,t,gaps){const G=(gaps||[]).slice().sort((a,b)=>a.x-b.x);let x=x0;
 for(const g of G){const a=g.x-g.w/2,b=g.x+g.w/2;if(a-x>.02)box(mk,(x+a)/2,y0,z,a-x,h,t,col);if(g.h<h-.03)box(mk,g.x,y0+g.h,z,g.w,h-g.h,t,col);x=b;}
 if(x1-x>.02)box(mk,(x+x1)/2,y0,z,x1-x,h,t,col);}
function ddvWallZ(mk,col,x,z0,z1,y0,h,t){box(mk,x,y0,(z0+z1)/2,t,h,z1-z0,col);}
/* the leaf in a doorway at (x, y, z) facing yaw: a hide, a door flap of goat cloth, a plank door, a pole lattice; never a void */
function ddvLeaf(kind,x,y,z,yaw,w,h,o){o=o||{};
 const mk=kind==='hide'?'hide':kind==='flap'?'goat':kind==='lattice'?'pole':'wood',col=kind==='hide'?P('hide'):kind==='flap'?P('goat'):kind==='lattice'?P('pole'):P('wood');
 const D=svLeaf(x,y,z,yaw,w*.96,h*.98,{mk,col,t:kind==='hide'||kind==='flap'?.03:.06,ajar:o.ajar==null?.3:o.ajar,locked:!!o.locked,
  name:o.name||(kind==='hide'?'hide door':kind==='flap'?'door flap':kind==='lattice'?'lattice door':'plank door'),split:false});
 if(kind==='lattice')W(x,y,z,yaw,()=>{for(let i=0;i<4;i++)box('pole',0,h*(.15+i*.25),.05,w*.9,.05,.04,P('pole'));});
 W(x,y,z,yaw,()=>{for(const s of[-1,1])cyl('pole',s*(w/2+.05),0,.02,.05,h+.1,P('pole'),6);box('pole',0,h,.02,w+.2,.08,.08,P('pole'));});
 return D;}
/* a cover over solid wall: a mat of reed or a hide over a vent (a covered opening, never a hole) */
function ddvVent(kind,x,y,z,yaw,w,h){W(x,y,z,yaw,()=>{box('pole',0,-.05,.02,w+.14,.05,.06,P('pole'));box('pole',0,h,.02,w+.14,.05,.06,P('pole'));
 if(kind==='mat')box('reed',0,0,.05,w,h,.02,P('reed'));else box('hide',0,0,.05,w,h,.02,P('hide'));});}
/* a tor: three or four granite boulders heaped (the canyons' rims, the hand rock's base) */
function ddvTor(x,z,s,seed){W(x,0,z,0,()=>{const n=3+(seed%2);for(let i=0;i<n;i++){const a=i/n*TAU+seed,r=s*(.35+((seed*7+i*13)%5)*.05);
  ellip('rock',Math.cos(a)*s*.35,r*.55,Math.sin(a)*s*.35,r,r*.75,r*.9,P('rock'),a,10);}
 ellip('rock',0,s*.55+s*.3,0,s*.42,s*.34,s*.38,P('rock'),seed,10);});}
/* the band's sign in red ochre: the horns over an open hand, painted flat on a face at z facing +z, s across */
function ddvSign(x,y,z,yaw,s){W(x,y,z,yaw,()=>{const c=P('ochre');
 for(const k of[-1,1]){for(let i=0;i<5;i++){const t=i/4,px=k*(s*.12+t*s*.3),py=s*.62+Math.sin(t*PI*.9)*s*.22;box('plain',px,py,.02,s*.09,s*.07,.01,c,0,0,k*(t-.4));}}
 box('plain',0,s*.08,.02,s*.3,s*.32,.01,c);for(let i=0;i<4;i++)box('plain',-s*.11+i*s*.075,s*.4,.02,s*.05,s*.2-(Math.abs(i-1.5)*s*.03),.01,c);
 box('plain',s*.2,s*.18,.02,s*.05,s*.16,.01,c,0,0,-.6);});}
/* a hearth for a room drawn without interiors: three stones and the fire, a bedroll */
function ddvDressRoom(cx,y,cz,r){W(cx,y,cz,0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;sph('rock',Math.cos(a)*.22,.06,Math.sin(a)*.22,.1,P('rock'),.7,6);}
 smokeAt(0,.15,0,{r:.12,kind:'fire'});box('wool',0,.01,-Math.max(.6,r*.55),Math.min(1.8,r*1.1),.04,.8,P('wool'));});}
/* the cut-away: a pad or a mound stays whole (CUTC's flag off while it draws); a raised floor lifts the cut */
function ddvNoCut(fn){const keep=CUTC;CUTC=[keep[0],keep[1],keep[2],0];try{fn();}finally{CUTC=keep;}}
/* the shattered stage: the ruin's lot, watched by core/ruins (91z) */
const DDV_RUINS=[];
function ddvRuin(o){if(typeof CURREC!=='undefined'&&CURREC)DDV_RUINS.push({name:CURREC.name,x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:o.w,d:o.d});}
