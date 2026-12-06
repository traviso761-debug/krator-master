// prefix: wd
// ================================================================= THE WARDEN PIECES: their records (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3)
// Every piece of the kit as plain records in its def's frame (y 0 the walking level at its foot, +z its front, metres; people
// 1.75 m, doors 2.1 m, rails 1.05 m, stair rises 0.18 m): the drawing (46-52) decides nothing about where or how big.
//   wdOct(v)      wd_octagonal_platform: the eight-sided covered platform, one or two roofs; glazed tile (civic) or ochre-slipped
//                 cedar shingles (everyday)
//   wdChaitya(v)  wd_chaitya_portal: a horseshoe arch cut into the riser, its timber-ribbed screen and door, the carved balcony
//                 friezes of blind gavaksa arches, the pillared threshold, the cave hall behind
//   wdAlcove(v)   wd_alcove_pueblo: stacked cliff rooms under an overhang; the rooms are core/pueblo's (KPUEBLO.house, a line
//                 block against the alcove's back wall), the alcove the kit's
//   wdKiva(v)     wd_cliff_kiva: the Hall's round kiva (kits/kimr/src/45-km-kiva.js kmKivaRec, round_kiva's numbers) set into a
//                 niche of the riser, a paved forecourt, the ventilator shaft
//   wdGallery(v)  wd_stilt_gallery: a plank walk along the riser on struts socketed in the rock and stilts to the ledge below
//   wdBridge(v)   wd_suspension_bridge: a plank walkway hung from wallhemp ropes between two stone abutments and their gate frames
//   wdHoist(v)    wd_hoist_derrick: the counterweight basket-hoist on a cliff lip (KratorCliffLift's piece in the browser)
// Each record carries `parts`: what core/tags registers under the def's record ({kind, name, at [x, y, z], size [w, d, h],
// role, cls}). Plain data ([G data]): KRAND and core/pueblo only, no three.js. Every draw is KRAND.hash(world, a, b, salt).
const WD_TAU=Math.PI*2;
function wdU(w,a,b,s){return KRAND.unit(KRAND.hash(w|0,a|0,b|0,s|0));}
function wdR3(x){return +x.toFixed(3);}
/* the cliff: a block of bedded rock from x0 to x1, its back z0, its face zf, from y0 to y1; the beds 1.1-2.2 m, each set back
   0-0.45 m from the face (never forward: the galleries and stairs stand against zf), every third or so a darker bed */
function wdCliffRec(w,x0,x1,z0,zf,y0,y1){const beds=[];let y=y0,j=0;
 while(y<y1-.05){const h=Math.min(y1-y,1.1+wdU(w,j,1,11)*1.1);beds.push({y0:wdR3(y),y1:wdR3(y+h),set:wdR3(wdU(w,j,2,11)*.45),dark:wdU(w,j,3,11)<.3});y+=h;j++;}
 return {x0,x1,z0,zf,y0,y1,beds};}
/* ---------------------------------------------------------------- wd_octagonal_platform */
/* v 0: everyday, one roof, shingles; v 1: civic, one roof, glazed tile; v 2: civic, two roofs and the lantern; v 3: everyday,
   two roofs, shingles. The octagon has a flat side to the front (+z): the stair climbs into the front bay */
const WD_OCT=[{R:3.4,colH:2.85,plinth:.72,tiers:1,roof:'shingle',civic:false},{R:4.2,colH:3.1,plinth:.9,tiers:1,roof:'tileG',civic:true},
 {R:5,colH:3.3,plinth:1.08,tiers:2,roof:'tileG',civic:true},{R:4.2,colH:3,plinth:.72,tiers:2,roof:'shingle',civic:false}];
function wdOct(v){const S=WD_OCT[(v|0)%WD_OCT.length],R=S.R,over=S.civic?1.3:1.15;
 const ang=i=>Math.PI/2+Math.PI/8+i*Math.PI/4;   /* column i's angle; the bay between columns 7 and 0 faces +z */
 const cols=[];for(let i=0;i<8;i++)cols.push({i,x:wdR3(Math.cos(ang(i))*R),z:wdR3(Math.sin(ang(i))*R),a:ang(i)});
 const steps=Math.ceil(S.plinth/.18),rise=S.plinth/steps,run=.3,Rp=R+.85,ap=Rp*Math.cos(Math.PI/8);   /* the plinth's apothem */
 const yB=S.plinth+S.colH,brk=.55,yE=yB+brk;   /* the beam ring, the bracket sets, the eave line */
 const r1={y:yE,Re:R+over,Rt:S.tiers>1?R*.48:.34,rise:S.tiers>1?R*.32:R*.46,lift:S.civic?.1:.08};
 let r2=null,drum=null;
 if(S.tiers>1){drum={r:R*.48,y0:r1.y+r1.rise-.1,h:S.civic?1.5:1.2,posts:8};
  r2={y:drum.y0+drum.h,Re:drum.r+(S.civic?1.05:.9),Rt:.3,rise:drum.r*.8,lift:S.civic?.08:.06};}
 const top=(r2||r1).y+(r2||r1).rise,fin=S.civic?1.35:.95;
 const parts=[{kind:'plinth',name:'the plinth and its stair',at:[0,0,0],size:[2*Rp,2*Rp+steps*run,S.plinth],role:'plinth',cls:'part'},
  {kind:'platform',name:'the covered floor',at:[0,S.plinth,0],size:[2*R,2*R,S.colH],role:S.civic?'assembly':'shelter',cls:'part'},
  {kind:'roof',name:S.roof==='tileG'?'the glazed-tile roof':'the ochre-slipped shingle roof',at:[0,yE,0],size:[2*r1.Re,2*r1.Re,top-yE],role:'roof',cls:'part'}];
 return {key:'wd-octagon',v:v|0,...S,over,cols,steps,rise,run,Rp,ap,yB,brk,yE,r1,r2,drum,top,fin,
  box:{w:wdR3(2*(r1.Re+.5)),d:wdR3(2*Math.max(r1.Re+.5,ap+steps*run+.3)),h:wdR3(top+fin+.3)},parts};}
/* ---------------------------------------------------------------- wd_chaitya_portal */
/* v 0: the great portal (a horseshoe 5.4 m across, its crown 8.9 m up; a hall 7 m wide and 8 m deep, five pillars a side, the
   stupa in the apse); v 1: a lesser portal (3.6 m, a cell hall 5 x 5 m) */
const WD_CHA=[{W:18,H:15,depth:11,archR:2.7,archYc:6.2,gapA:.42,recess:1.3,hallW:7,hallD:8,hallH:7.4,pillars:5,friezes:[3.2,10.2,12.3],balcony:9.6,stupa:true},
 {W:12,H:10.5,depth:7.5,archR:1.8,archYc:4.1,gapA:.4,recess:.9,hallW:5,hallD:5,hallH:5.2,pillars:2,friezes:[2.4,7.2],balcony:6.9,stupa:false}];
/* the horseshoe's half-width at height y: the circle past its springing (gapA below the centre), straight jambs under it */
function wdShoe(C,y){const r=C.archR,yc=C.archYc,ys=yc-r*Math.sin(C.gapA);if(y<=ys)return r*Math.cos(C.gapA);if(y>=yc+r)return 0;return Math.sqrt(Math.max(0,r*r-(y-yc)*(y-yc)));}
function wdChaitya(v){const C=Object.assign({key:'wd-chaitya',v:v|0},WD_CHA[(v|0)%WD_CHA.length]),w=32100+(v|0);
 C.crown=C.archYc+C.archR;C.spring=C.archYc-C.archR*Math.sin(C.gapA);C.hallH=Math.max(C.hallH,wdR3(C.crown+.4));C.jamb=wdR3(C.archR*Math.cos(C.gapA));
 /* the screen: a panel up to ls, the sun window's lattice over it */
 C.ls=wdR3(Math.min(3,C.spring-.3));
 /* the rows of the face cut round the arch: 0.15 m bands, each its half-width at its bottom and top */
 C.rows=[];for(let y=0;y<C.crown+.001;y+=.15){const y1=Math.min(C.crown,y+.15);C.rows.push({y0:wdR3(y),y1:wdR3(y1),w0:wdR3(wdShoe(C,y)),w1:wdR3(wdShoe(C,y1))});}
 /* the screen across the arch (set back in the recess), its door 1.3 x 2.2 m */
 C.door={w:C.v?1.1:1.3,h:2.2};
 /* the blind gavaksas: small horseshoes in rows on the frieze bands, either side of the arch, clear of it by 0.8 m */
 C.gav=[];C.friezes.forEach((fy,r)=>{const s=.55,step=1.25;for(const sd of [-1,1]){let x=Math.max(wdShoe(C,fy),wdShoe(C,fy+1.1))+.8+s;
  for(let k=0;x+s<C.W/2-.6;k++,x+=step)C.gav.push({x:wdR3(sd*x),y:fy,s,row:r});}});
 /* the threshold's pillars: two in the recess either side of the door; the hall's rows inside */
 C.hallPillars=[];for(let k=0;k<C.pillars;k++)for(const sd of [-1,1])C.hallPillars.push({x:wdR3(sd*(C.hallW/2-1)),z:wdR3(-C.recess-1.6-k*(C.hallD-2.8)/Math.max(1,C.pillars-1))});
 C.cliff=wdCliffRec(w,-C.W/2-3,C.W/2+3,-C.depth,.5,0,C.H+3);
 C.parts=[{kind:'facade',name:'the rock-cut facade (the chaitya arch, the gavaksa friezes)',at:[0,0,0],size:[C.W,1.5,C.H],role:'shrine',cls:'part'},
  {kind:'hall',name:'the cave hall',at:[0,0,-C.recess-C.hallD/2],size:[C.hallW,C.hallD,C.hallH],role:C.stupa?'worship':'meeting',cls:'part'},
  {kind:'balcony',name:'the carved balcony',at:[0,C.balcony,.3],size:[C.W-2,.8,1.2],role:'lookout',cls:'part'}];
 C.box={w:C.W+6.4,d:C.depth+1.4,h:C.H+3.3};C.off=[0,(C.depth-1)/2];return C;}
/* ---------------------------------------------------------------- wd_alcove_pueblo */
/* the rooms: a core/pueblo line block, three rows deep against the alcove's back wall, stepping up to three storeys; v 0 four
   cells long, v 1 six. The alcove: the back wall 0.4 m behind the last row, the overhang's underside 1.8 m over the highest roof
   at the back, sloping up to the lip 2.6 m out past the yard's front; the cliff above it, the alcove's flanks curling forward */
const WD_ALC={cache:{},spec(v){v=v|0;return {id:'wd-alcove'+v,world:31300+v,shape:'line',segs:4+2*(v%2),rows:3,maxStoreys:3,base:1,rise:1,yard:3.2,
 ragged:.08,people:2.2,popMax:400,kivas:{great:[],small:0},ladderEvery:2,along:3.6,deep:3.4,storey:2.4,hero:true};}};
function wdAlcovePlan(v){const sp=WD_ALC.spec(v),k=sp.id+':'+sp.world;return WD_ALC.cache[k]||(WD_ALC.cache[k]=KPUEBLO.house(sp));}
function wdAlcove(v,P){P=P||wdAlcovePlan(v);const B=P.bounds,w=31400+(v|0);
 const back=B.z0-.4,lip=B.z1+3.2+2.6,yB=B.h+2.4,yL=B.h+4.8,thick=4.5,flank=3;
 const A={key:'wd-alcove',v:v|0,plan:P.id,back,lip,yB,yL,thick,flank,x0:B.x0-flank,x1:B.x1+flank,
  cliff:wdCliffRec(w,B.x0-flank-2,B.x1+flank+2,back-4,back,0,yL+thick+3),
  /* the overhang's beds, from the back to the lip, each stepping out and down a little: a ragged stratified roof */
  roof:[],ledge:{z0:back,z1:lip+.8,h:.25}};
 for(let j=0;j<4;j++){const t=j/3,z1=back+(lip-back)*(.55+.15*j),y0=yB+(yL-yB)*t*.6-j*.15;A.roof.push({z0:back,z1:wdR3(Math.min(lip,z1)),y0:wdR3(y0),y1:wdR3(y0+thick/4+.4),set:wdR3((wdU(w,j,4,12)-.5)*.5)});}
 A.box={w:wdR3(A.x1-A.x0+4.4),d:wdR3(lip-back+4.8),h:wdR3(yL+thick+3.3)};A.off=[0,-(back-4+lip+.8)/2];
 A.parts=[{kind:'alcove',name:'the alcove (its overhang and back wall)',at:[0,0,back],size:[A.x1-A.x0,lip-back,yL],role:'shelter',cls:'part'}];
 return A;}
/* ---------------------------------------------------------------- wd_cliff_kiva */
/* v 0: a clan's kiva (radius 4.2); v 1: the town's great kiva (6.2). The drum's back half stands in a niche cut in the riser, its
   front on a paved forecourt with a low parapet; the ventilator shaft rises beside the door, as in the Hall */
function wdKiva(v){v=v|0;const K=kmKivaRec({radius:v?6.2:4.2,wall_h:v?3.2:2.7}),w=31500+v,r=K.rad,niche=r+.55,Wc=2*r+9;
 const fore={z1:r+3.8,parapet:.9};
 const vent={x:wdR3(-(r*.55)),z:wdR3(r+1.1),w:.7,h:K.wallH+.9};
 const D={key:'wd-kiva',v,K,niche,Wc,fore,vent,cliff:wdCliffRec(w,-Wc/2,Wc/2,-niche-4,0,0,K.top+4.5),
  parts:[{kind:'kiva',name:'the kiva (the Hall\'s round shape)',at:[0,0,0],size:[2*r+.7,2*r+.7,K.top],role:'meeting',cls:'part'},
   {kind:'forecourt',name:'the forecourt',at:[0,0,r+1.9],size:[Wc-2,3.8,.2],role:'plaza',cls:'part'},
   {kind:'ventilator',name:'the ventilator shaft',at:[vent.x,0,vent.z],size:[vent.w,vent.w,vent.h],role:'vent',cls:'fixture'}]};
 D.box={w:Wc+.4,d:wdR3(niche+4+fore.z1+.6),h:wdR3(Math.max(K.top+1.4,K.top+4.5)+.3)};D.off=[0,-(fore.z1-niche-4)/2];return D;}
/* ---------------------------------------------------------------- wd_stilt_gallery */
/* v 0: 14 m long, the deck 6 m up; v 1: 20 m, 7.5 m up, its middle bays roofed with ochre shingles. The deck 2.2 m deep against
   the face; struts from the rock 2.6 m under it; stilts to the ledge every bay; a rock-cut door at the west end, a ladder at the east */
function wdGallery(v){v=v|0;const L=v?20:14,y=v?7.5:6,dw=2.2,bay=2.8,w=31600+v,nb=Math.round(L/bay),H=y+(v?8:6.5);
 const G={key:'wd-gallery',v,L,y,dw,bay:L/nb,nb,rail:1.05,roof:v?{x0:-L/2+L/nb*2,x1:L/2-L/nb*2,h:2.5}:null,
  door:{x:-L/2+1.1,w:1.1,h:2.1},ladder:{x:L/2-.9},cliff:wdCliffRec(w,-L/2-3,L/2+3,-3.5,0,0,H)};
 G.parts=[{kind:'gallery',name:'the stilt gallery (its deck)',at:[0,y,dw/2],size:[L,dw,G.rail],role:'walkway',cls:'part'},
  {kind:'door',name:'the rock-cut door',at:[G.door.x,y,0],size:[G.door.w,.6,G.door.h],role:'way-in',cls:'fixture'},
  {kind:'ladder',name:'the ladder from the ledge',at:[G.ladder.x,0,dw+.5],size:[.7,.5,y+1.8],role:'way-in',cls:'fixture'}];
 G.box={w:L+6.4,d:3.5+dw+1.6,h:H+.3};G.off=[0,(3.5-dw-.8)/2];return G;}
/* ---------------------------------------------------------------- wd_suspension_bridge */
/* v 0: a 24 m span; v 1: 36 m. The deck 1.4 m wide hangs on two footropes 3.2 m up at the abutments, sagging a 22nd of the span;
   the handropes 1.05 m over it; a hanger every metre; the ropes run over each gate frame's crossbar to anchor stones behind */
function wdBridge(v){v=v|0;const span=v?36:24,yA=3.2,sag=span/22,dw=1.4,ab={d:3,w:3.4},anch=2.6;
 const B={key:'wd-bridge',v,span,yA,sag,dw,rail:1.05,plank:.32,hanger:1,ab,anch,gateH:3.4};
 const L=span+2*(ab.d+anch+.6);B.parts=[{kind:'bridge',name:'the walkway',at:[0,yA-sag,0],size:[span,dw,1.2],role:'walkway',cls:'part'}];
 for(const s of [-1,1])B.parts.push({kind:'abutment',name:'an abutment and its gate frame',at:[s*(span/2+ab.d/2),0,0],size:[ab.d,ab.w,yA+B.gateH],role:'abutment',cls:'part'});
 B.box={w:L+.4,d:ab.w+1.2,h:yA+B.gateH+.9};return B;}
/* the deck's height at x along the span (a parabola through the abutments' 3.2 m, its lowest the sag under them) */
function wdDeckY(B,x){return B.yA-B.sag*(1-Math.pow(2*x/B.span,2));}
/* ---------------------------------------------------------------- wd_hoist_derrick */
/* v 0: an 11 m riser; v 1: 16 m. On the lip an A-frame of two raked legs, the jib out 2.4 m over the face, two sheaves at its head:
   the load basket on one rope (at the foot), the counterweight basket of stones on the other (part way up); the windlass under a
   shingle lean-to behind; a plank landing on the lip with its rails */
function wdHoist(v){v=v|0;const H=v?16:11,w=31700+v,back=7.5;
 const D={key:'wd-hoist',v,H,back,jib:{z:2.4,y:H+5,legZ:-2.2,legW:1.6},windlass:{z:-4.4,r:.32,L:1.9},
  load:{x:-.55,y:0,r:.75,h:1.1},cw:{x:.55,y:wdR3(H*.5),r:.5,h:.8},landing:{z0:-1.4,z1:.05,w:3},
  cliff:wdCliffRec(w,-5,5,-back,0,0,H)};
 D.parts=[{kind:'derrick',name:'the hoist derrick',at:[0,H,0],size:[3,6.8,5.6],role:'hoist',cls:'part'},
  {kind:'basket',name:'the load basket',at:[D.load.x,0,D.jib.z],size:[1.5,1.5,1.1],role:'lift',cls:'fixture'},
  {kind:'counterweight',name:'the counterweight basket',at:[D.cw.x,D.cw.y,D.jib.z],size:[1,1,.8],role:'counterweight',cls:'fixture'}];
 D.box={w:10.4,d:back+D.jib.z+1.4,h:H+5.8};D.off=[0,(back-D.jib.z-.7)/2];return D;}
Object.assign(WD,{oct:wdOct,chaitya:wdChaitya,alcove:wdAlcove,alcovePlan:wdAlcovePlan,kiva:wdKiva,gallery:wdGallery,bridge:wdBridge,hoist:wdHoist,shoe:wdShoe});
