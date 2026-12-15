// prefix: am
// ================================================================= THE TOOLKIT: round walls with real door gaps, shells of thatch and
// laterite, stadium walls and hipped thatch, the spire, leaves and shutters, paint bands (PLAN.md section 4)
// Bearings: a house's plan uses bearings b (x = sin b, z = cos b: b = 0 is the front, +z); the engine's sector() and lathe() take
// angles a (x = cos a, z = sin a). amA(b) turns one into the other. Every doorway is a gap cut in the wall with a leaf standing in
// it (svLeaf: a mat, plank or carved leaf, never a black void); every vent is a shutter, mat or louvre over solid wall.
const amA=b=>PI/2-b;
/* the doors this page cut for planned rooms (kits/interiors API.md section 7: the harness's doors-cut assert reads it) */
function amCut(planned,cut,first){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K.archmen||(K.archmen={planned:0,cut:0,uncut:0,first:[]});
 T.planned+=planned;T.cut+=cut;T.uncut+=planned-cut;if(first&&T.first.length<12)T.first.push(first);}
/* a profile [[r, y]...] (y rising) from height y0 up: the part of it at or above y0 */
function amProfFrom(prof,y0){const out=[];for(let i=0;i<prof.length;i++){const p=prof[i];
  if(p[1]>=y0){if(!out.length&&i>0){const q=prof[i-1],t=(y0-q[1])/((p[1]-q[1])||1);out.push([q[0]+(p[0]-q[0])*t,y0]);}out.push(p);}}
 return out.length>1?out:null;}
/* the radius of a profile at height y */
function amProfR(prof,y){for(let i=1;i<prof.length;i++){const q=prof[i-1],p=prof[i];if(y<=p[1]){const t=(y-q[1])/((p[1]-q[1])||1);return q[0]+(p[0]-q[0])*clamp(t,0,1);}}return prof[prof.length-1][0];}
/* the gaps [{b, w, h}] as angle intervals [a0, a1] (lathe angles, ascending), each with its opening height */
function amGapsA(gaps,R){return(gaps||[]).map(g=>{const hw=Math.min(PI*.45,(g.w/2)/Math.max(.3,R)),a=amA(g.b);return{a0:a-hw,a1:a+hw,h:g.h};}).sort((p,q)=>p.a0-q.a0);}
/* the solid stretches between gaps, as [a0, a1] (one full turn when there is none) */
function amSpans(G){if(!G.length)return[[0,TAU]];const out=[];for(let i=0;i<G.length;i++){const a=G[i].a1,b=i+1<G.length?G[i+1].a0:G[0].a0+TAU;if(b-a>1e-3)out.push([a,b]);}return out;}
/* a round wall about (cx, cz): centre radius R, thickness t, from y0 to y0 + h, with door gaps [{b, w, h}] cut to their height */
function amRingWall(mk,cx,cz,R,t,y0,h,col,gaps){const G=amGapsA(gaps,R),r0=R-t/2,r1=R+t/2;
 for(const s of amSpans(G))sector(mk,cx,cz,r0,r1,s[0],s[1],y0,y0+h,col);
 for(const g of G)if(g.h<h-.05)sector(mk,cx,cz,r0,r1,g.a0,g.a1,y0+g.h,y0+h,col,3);}
/* a shell of revolution (a cone of thatch, a beehive, a laterite dome): outer profile prof, lined at thickness t (the lining faces
   in), with door gaps [{b, w, h}] where only the part above the opening is drawn */
function amShell(mk,cx,cz,prof,seg,col,gaps,t,o){o=o||{};const R=prof[0][0],G=amGapsA(gaps,R);
 const lin=t>0?prof.map(p=>[Math.max(0,p[0]-t),p[1]]):null;
 for(const s of amSpans(G)){lathe(mk,cx,cz,prof,Math.max(3,Math.round(seg*(s[1]-s[0])/TAU)),col,{a0:s[0],a1:s[1],uv:o.uv});
  if(lin)lathe(o.inMk||mk,cx,cz,lin,Math.max(3,Math.round(seg*(s[1]-s[0])/TAU)),o.inCol||col,{a0:s[0],a1:s[1],inward:true,uv:o.uv});}
 /* a gap's height runs from the profile's foot (a hut on a raised pad has its door hole from the pad up) */
 for(const g of G){const gy=prof[0][1]+g.h,up=amProfFrom(prof,gy);if(!up)continue;lathe(mk,cx,cz,up,3,col,{a0:g.a0,a1:g.a1,uv:o.uv});
  if(lin){const ui=amProfFrom(lin,gy);if(ui)lathe(o.inMk||mk,cx,cz,ui,3,o.inCol||col,{a0:g.a0,a1:g.a1,inward:true,uv:o.uv});}}}
/* a leaf in a doorway at bearing b on a ring of radius R about (cx, cz): mat, plank or carved; never a void */
function amLeaf(kind,cx,cz,R,b,y,w,h,o){o=o||{};const x=cx+Math.sin(b)*R,z=cz+Math.cos(b)*R;
 const mk=kind==='mat'?'matS':'wood',col=kind==='mat'?P('pandan'):kind==='carved'?P('kauri'):P('kauri');
 /* a carved leaf's battens are the leaf's own (core/door's plank style), so they swing with it: drawn in the doorway they
    hung in the air whenever the leaf stood ajar */
 const D=svLeaf(x,y,z,b,w*.96,h*.98,{mk,col,t:kind==='mat'?.03:.06,ajar:o.ajar==null?.35:o.ajar,locked:false,name:o.name||(kind==='mat'?'hung mat':kind+' door'),split:false,
  style:kind==='carved'?'plank':undefined});
 return D;}
/* the jambs of a doorway on a ring: plain posts, or the broad carved ancestor jambs of a lineage or a chief */
function amJambs(carved,cx,cz,R,b,y,w,h,paint){const x=cx+Math.sin(b)*R,z=cz+Math.cos(b)*R;
 W(x,y,z,b,()=>{const jw=carved?.34:.12,jt=carved?.16:.12,jh=carved?h+.35:h+.08;
  for(const s of[-1,1]){const jx=s*(w/2+jw/2);
   if(carved){box('wood',jx,0,0,jw,jh,jt,P('kauri'));
    /* the carved face: a head, the body's chevrons and the root, the black-and-white pair between */
    sph('wood',jx,jh*.82,jt*.5,jw*.34,P('post'),.9,8);for(let k=0;k<5;k++)box('plain',jx,jh*(.18+k*.11),jt*.52,jw*.8,.05,.02,k%2?P('white'):P('black'));
    if(paint)box('plain',jx,jh*.7,jt*.52,jw*.86,.06,.02,P('red'));}
   else cyl('post',jx,0,0,jw/2,jh,P('post'),7);}
  box(carved?'wood':'post',0,h,0,w+jw*2,.14,jt,P(carved?'kauri':'post'));});}
/* a shutter or mat or louvre over solid wall at bearing b (a covered vent, never an opening) */
function amVent(kind,cx,cz,R,b,y,w,h){const x=cx+Math.sin(b)*(R+.02),z=cz+Math.cos(b)*(R+.02);
 W(x,y,z,b,()=>{box('post',0,-.05,.02,w+.14,.05,.06,P('post'));box('post',0,h,.02,w+.14,.05,.06,P('post'));
  if(kind==='mat'){box('matS',0,0,.05,w,h,.02,P('pandan'));cyl('post',0,h-.06,.07,.03,.02,P('post'));}
  else if(kind==='louvre')for(let i=0;i<5;i++)box('wood',0,h*(.08+i*.19),.05,w,.05,.06,P('kauri'),0,-.5);
  else{box('wood',-w/4,0,.05,w/2-.01,h,.04,P('kauri'));box('wood',w/4,0,.05,w/2-.01,h,.04,P('kauri'));}});}
/* paint bands round a ring wall: the black-and-white pair with red between (full adds the rift zig-zag and spring terraces) */
function amPaintRing(full,cx,cz,R,y0,h,gaps){const G=amGapsA(gaps,R),r=R+.012,bands=[[.12,'black'],[.24,'white'],[.36,'red']];
 for(const s of amSpans(G))for(const[f,c]of bands)sector('plain',cx,cz,r,r+.008,s[0],s[1],y0+h*f,y0+h*f+Math.min(.14,h*.08),P(c));
 if(!full)return;const n=Math.max(8,Math.round(TAU*R/.7));
 /* a stroke clear of every doorway: the angle to a gap's middle wrapped to (-PI, PI] (amA gives a door past bearing PI/2 a
    negative angle, which a and a + TAU never fell in, so strokes were painted across those doorways) */
 const inGap=a=>G.some(g=>{const d=((a-(g.a0+g.a1)/2)%TAU+TAU*1.5)%TAU-PI;return Math.abs(d)<(g.a1-g.a0)/2+.05;});
 for(let i=0;i<n;i++){const a=i/n*TAU;if(inGap(a))continue;
  const x=cx+Math.cos(a)*(r+.01),z=cz+Math.sin(a)*(r+.01);   /* the rift zig-zag: one stroke a step, leaning in turn */
  W(x,y0+h*.55,z,PI/2-a,()=>box('plain',0,0,0,.42,.06,.015,i%2?P('black'):P('white'),0,0,i%2?.6:-.6));}}
/* the spire: a carved post through the peak (cone), a post through a clay pot (cap, dome), or a pair at a ridge's ends */
function amSpire(kind,x,y,z,h,o){o=o||{};const green=!!o.green;
 W(x,y,z,0,()=>{
  if(kind==='pot'){sph('clay',0,.06,0,.24,P('clay'),.8,10);cyl('post',0,0,0,.06,h,P('post'),7);}
  else{cyl('post',0,0,0,.11,h,P('post'),8);
   /* the carved face of the spire, its shaft's chevrons and the strung shells */
   sph('wood',0,h*.38,0,.2,P('kauri'),1.2,9);for(let k=0;k<3;k++)ring('rope',0,h*(.55+k*.08),0,.13,.025,P('rope'));
   for(let k=0;k<6;k++){const a=k/6*TAU;sph('shell',Math.cos(a)*.16,h*.6-.12,Math.sin(a)*.16,.05,P('shell'),1.4,6);}
   if(o.paint){box('plain',0,h*.2,.11,.16,.05,.02,P('red'));box('plain',0,h*.24,.11,.16,.05,.02,P('white'));}}
  if(green)cone('green',0,h,0,kind==='pot'?.06:.09,kind==='pot'?.28:.42,P('green'),8);else cone('post',0,h,0,.07,.24,P('post'),7);
  if(o.boss)sph('brass',0,h*.86,0,.09,P('paktong'),.6,8);});}
/* a stadium (oval-ended) wall of length L along x, width W (outer), thickness t, from y0 to y0 + h, with a door on the +z side at
   x = dx of width dw and height dh: straight walls as boxes, the ends as sectors */
function amStadiumWall(mk,L,Wd,t,y0,h,col,dx,dw,dh){const r=Wd/2,hx=Math.max(0,L/2-r);
 /* the back long side, whole */
 if(hx>0)box(mk,0,y0,-(r-t/2),2*hx,h,t,col);
 /* the front long side, cut at the door */
 if(hx>0){const a=-hx,b=hx,d0=dx-dw/2,d1=dx+dw/2;
  if(d0-a>.02)box(mk,(a+d0)/2,y0,r-t/2,d0-a,h,t,col);if(b-d1>.02)box(mk,(d1+b)/2,y0,r-t/2,b-d1,h,t,col);
  box(mk,dx,y0+dh,r-t/2,dw,h-dh,t,col);}
 /* the round ends */
 sector(mk,hx,0,r-t,r,-PI/2,PI/2,y0,y0+h,col);sector(mk,-hx,0,r-t,r,PI/2,3*PI/2,y0,y0+h,col);}
/* the steep hipped thatch over a stadium: two long slopes and two half cones to a ridge of length 2 hx at height ridge */
function amHipThatch(mk,L,Wd,y0,ridge,col,over){const r=Wd/2+over,hx=Math.max(0,L/2-Wd/2),th=.28;
 if(hx>0)for(const s of[-1,1]){/* a long slope: eave at z = s r, ridge at z = 0 */
  plane4(mk,[-hx,y0,s*r],[hx,y0,s*r],[-hx,y0+ridge,0],th,col);}
 const prof=[[r,y0],[r*.55,y0+ridge*.5],[.04,y0+ridge]];
 lathe(mk,hx,0,prof,10,col,{a0:-PI/2,a1:PI/2});lathe(mk,-hx,0,prof,10,col,{a0:PI/2,a1:3*PI/2});
 /* the ridge roll */
 if(hx>0)beam(mk,[-hx,y0+ridge+.04,0],[hx,y0+ridge+.04,0],.22,col,true,8);}
/* a pen of split posts (pigs), a raised coop (fowl), a kraal of thorn brush (the herd) */
function amPen(kind,x,z,w,d){W(x,0,z,0,()=>{
 if(kind==='coop'){for(const s of[[-1,-1],[1,-1],[1,1],[-1,1]])cyl('post',s[0]*w/2*.8,0,s[1]*d/2*.8,.05,.9,P('post'),6);
  box('wood',0,.9,0,w,.7,d,P('kauri'));cone('thatch',0,1.6,0,Math.max(w,d)*.75,.6,P('sedge'),8);return;}
 if(kind==='kraal'){const R=Math.max(w,d)/2,n=Math.max(14,Math.round(TAU*R/.6));for(let i=0;i<n;i++){const a=i/n*TAU;if(Math.abs(Math.sin(a))<.12&&Math.cos(a)>0)continue;
   ellip('thorn',Math.cos(a)*R,.45,Math.sin(a)*R,.42,.45,.34,P('thorn'),a,6);}return;}
 const n=Math.round((w+d)*2/.45);for(let i=0;i<n;i++){const t=i/n*(2*w+2*d);let px,pz;
  if(t<w){px=-w/2+t;pz=-d/2;}else if(t<w+d){px=w/2;pz=-d/2+(t-w);}else if(t<2*w+d){px=w/2-(t-w-d);pz=d/2;}else{px=-w/2;pz=d/2-(t-2*w-d);}
  cyl('post',px,0,pz,.05,.95+((i*7)%3)*.06,P('post'),5);}
 for(const y of[.35,.75]){box('post',0,y,-d/2,w,.06,.06,P('post'));box('post',0,y,d/2,w,.06,.06,P('post'));
  box('post',-w/2,y,0,.06,.06,d,P('post'));box('post',w/2,y,0,.06,.06,d,P('post'));}});}
/* the cut-away: a solid plinth or platform stays whole (CUTC's flag off while it draws); the cut starts at the floor */
function amNoCut(fn){const keep=CUTC;CUTC=[keep[0],keep[1],keep[2],0];try{fn();}finally{CUTC=keep;}}
function amCutFloor(y){CUTC=[CUTC[0],CUTC[1],CUTC[2]+y,CUTC[3]];}
