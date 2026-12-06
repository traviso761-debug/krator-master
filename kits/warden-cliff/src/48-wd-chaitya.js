// prefix: wd
// ================================================================= wd_chaitya_portal: the rock-cut horseshoe portal and its hall
// The Indian rock-cut grammar (SCOPE 3.3, item 1; Bhaja and Karle in feel): the facade carved smooth into the bedded riser, the
// great horseshoe arch cut back to a timber screen (the door below, the sun window's lattice above it), stained cedar ribs in
// its soffit as the old timber halls had, two pillars and a lintel in the recess (the pillared threshold), the carved balcony
// over the arch with its post-and-rail parapet, friezes of blind gavaksa arches either side; behind the screen the cave hall,
// its barrel vault ribbed in cedar, its pillars, and on the great portal the stupa in the apse.
// The face round the arch is cut in 0.15 m bands (each a trapezoid prism turned to stand in the x-y plane), so its edge follows
// the horseshoe without a boolean cut.
// Def: wd-chaitya (v 0 the great portal; 1 a lesser one).
/* a convex outline in the x-y plane (the face), extruded from z = -d0 back to z = -d1 */
function wdFacePrism(mk,pts,d0,d1,col){WX(0,0,0,0,-Math.PI/2,0,()=>prism(mk,wdCCW(pts),d0,d1,col));}
function wdPillar(x,z,h,r){const c=wdPal('sand');lathe('sand',x,z,[[r+.12,0],[r+.18,.18],[r+.02,.5],[r,.62]],8,c);cyl('sand',x,.62,z,r,h-1.2,c,8);
 lathe('sand',x,z,[[r,h-.58],[r+.22,h-.3],[r+.14,h-.2]],8,c);box('sand',x,h-.2,z,2*r+.5,.2,2*r+.5,c);}
function wdChaityaBuild(C){const S={bands:0,gavaksas:0,ribs:0,pillars:0,mullions:0,beds:0};wdRegister(C.parts,0,C.off[1]);
 W(0,0,C.off[1],0,()=>{const hw=C.W/2,re=C.recess,J=C.jamb,hW=C.hallW/2,zh0=-re,zh1=-re-C.hallD;
  /* the raw riser round the facade, proud of it by 0.5 m, and over it */
  S.beds+=wdBeds(C.cliff,-hw-3,-hw,-C.depth,.5,0,C.H+3)+wdBeds(C.cliff,hw,hw+3,-C.depth,.5,0,C.H+3)+wdBeds(C.cliff,-hw,hw,-C.depth,.5,C.H,C.H+3);
  /* the rock round the hall */
  const cc=wdPal('cliff');box('cliff',-(hw+hW)/2,0,(zh0-C.depth)/2,hw-hW,C.H,C.depth-re,cc);box('cliff',(hw+hW)/2,0,(zh0-C.depth)/2,hw-hW,C.H,C.depth-re,cc);
  box('cliff',0,0,(zh1-C.depth)/2,2*hW,C.H,C.depth+zh1,cc);box('cliff',0,C.hallH,(zh0+zh1)/2,2*hW,C.H-C.hallH,C.hallD,cc);
  /* the face: the bands round the arch, the solid over its crown */
  for(const R of C.rows){wdFacePrism('sand',[[R.w0,R.y0],[hw,R.y0],[hw,R.y1],[R.w1,R.y1]],0,re,wdPal('sand'));
   wdFacePrism('sand',[[-hw,R.y0],[-R.w0,R.y0],[-R.w1,R.y1],[-hw,R.y1]],0,re,wdPal('sand'));S.bands+=2;}
  box('sand',0,C.crown,-re/2,2*hw,C.H-C.crown,re,wdPal('sand'));
  /* the arch's moulding, down its jambs, the kudu's tip over the crown */
  const mo=wdShoePts(0,C.archYc,.12,C.archR+.2,C.gapA,28);for(let i=0;i<mo.length-1;i++)beam('sand',mo[i],mo[i+1],.34,wdPal('balus'),false);
  for(const p of [mo[0],mo[mo.length-1]])beam('sand',p,[p[0],0,p[2]],.34,wdPal('balus'),false);
  beam('sand',[0,C.crown+.2,.12],[0,C.crown+1.1,.05],.3,wdPal('balus'),true,6,.02);
  /* the cedar ribs in the soffit */
  for(let k=0;k<3;k++){const z=-.3-k*(re-.5)/2,rb=wdShoePts(0,C.archYc,z,C.archR-.09,C.gapA,20);for(let i=0;i<rb.length-1;i++)beam('lacq',rb[i],rb[i+1],.16,wdPal('lacq'),false);S.ribs++;}
  /* the screen: its panel either side of the door and over it, the sun window's lattice above */
  const D=C.door,zs=-re-.07;
  box('lacq',-(J+D.w/2)/2,0,zs,J-D.w/2,C.ls,.14,wdPal('lacq'));box('lacq',(J+D.w/2)/2,0,zs,J-D.w/2,C.ls,.14,wdPal('lacq'));
  box('lacq',0,D.h,zs,D.w,C.ls-D.h,.14,wdPal('lacq'));box('plain',0,0,zs-.09,D.w,D.h,.04,wdPal('cave'));
  for(let x=-J+.45;x<J-.2;x+=.45){const top=C.archYc+Math.sqrt(Math.max(0,C.archR*C.archR-x*x));beam('pole',[x,C.ls,zs],[x,top,zs],.07,wdPal('lacq'),false);S.mullions++;}
  for(let y=C.ls+.55;y<C.crown-.2;y+=.55){const w=WD.shoe(C,y);beam('pole',[-w,y,zs],[w,y,zs],.07,wdPal('lacq'),false);}
  /* the threshold: the recess's paving, its two pillars and lintel, the step before it */
  box('floor',0,0,-re/2,2*J,.05,re,wdPal('floor'));box('sand',0,0,.35,2*J+1,.17,.7,wdPal('sand'));
  for(const s of [-1,1]){wdPillar(s*(D.w/2+.55),-re/2,C.ls-.02,.24);S.pillars++;}
  box('sand',0,C.ls-.02,-re/2,2*J,.36,.5,wdPal('sand'));
  /* the balcony over the arch: its slab on corbels, the post-and-rail parapet */
  box('sand',0,C.balcony,.4,2*hw-2,.28,.8,wdPal('sand'));
  for(let x=-hw+1.6;x<hw-1.4;x+=1.5)box('sand',x,C.balcony-.42,.3,.3,.42,.6,wdPal('sand'));
  wdRail([-hw+1.3,.72],[hw-1.3,.72],C.balcony+.28,{key:'sand',col:'balus',h:.85,step:.42,post:4,mid:true,top:.12,r:.06,ends:true});
  /* the friezes: a moulding under each row, broken by the arch; the blind gavaksas */
  for(const fy of C.friezes){const a=Math.max(WD.shoe(C,fy-.25),WD.shoe(C,fy))+.45;
   if(a>.5){box('sand',-(hw+a)/2,fy-.28,.12,hw-a-.3,.2,.24,wdPal('balus'));box('sand',(hw+a)/2,fy-.28,.12,hw-a-.3,.2,.24,wdPal('balus'));}
   else box('sand',0,fy-.28,.12,2*hw-.6,.2,.24,wdPal('balus'));}
  for(const g of C.gav){wdGav(g.x,g.y,0,g.s);S.gavaksas++;}
  /* the hall: paving, the walls' lining, the ribbed barrel vault, the pillars, the stupa */
  const ys=C.hallH-hW;box('floor',0,0,(zh0+zh1)/2,2*hW,.05,C.hallD,wdPal('floor'));
  for(const s of [-1,1])box('sand',s*(hW-.04),0,(zh0+zh1)/2,.08,ys,C.hallD,wdPal('sand'));box('sand',0,0,zh1+.04,2*hW,ys,.08,wdPal('sand'));
  psurf('sand',(u,v)=>[-Math.cos(Math.PI*u)*hW,ys+Math.sin(Math.PI*u)*hW,zh0-v*C.hallD],16,4,wdPal('sand'));
  for(let z=zh0-.8;z>zh1+.3;z-=1.2){let q=null;for(let i=0;i<=8;i++){const a=Math.PI*i/8,p=[-Math.cos(a)*(hW-.09),ys+Math.sin(a)*(hW-.09),z];if(q)beam('lacq',q,p,.14,wdPal('lacq'),false);q=p;}S.ribs++;}
  for(const H of C.hallPillars){wdPillar(H.x,H.z,ys,.28);S.pillars++;}
  if(C.stupa){const z=zh1+2;cyl('sand',0,0,z,1.4,.4,wdPal('sand'),16);cyl('sand',0,.4,z,1.2,1.5,wdPal('sand'),16);sph('plaster',0,1.9,z,1.2,wdPal('plaster'),.85,16);
   box('sand',0,2.9,z,.7,.45,.7,wdPal('sand'));cyl('pole',0,3.35,z,.05,1.1,wdPal('pole'),6);cyl('lacq',0,4.2,z,.6,.06,wdPal('lacq'),12);cyl('lacq',0,3.8,z,.75,.06,wdPal('lacq'),12);}
  /* the way in: the screen's door */
  door(0,0,-re,0,D.w,D.h);});
 for(const k in S)wdSet(k,S[k]);return S;}
const WD_CHA_BOX=[0,1].map(v=>wdChaitya(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-chaitya',name:'Warden: a rock-cut chaitya portal and its hall',seed:9902,cut:false,w:WD_CHA_BOX.w,d:WD_CHA_BOX.d,h:WD_CHA_BOX.h,budget:120000,
 tags:{types:['religious'],wealth:'middle',style:'warden',role:'shrine'},
 note:'a Warden rock-cut portal (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3, Ajanta, Bhaja and Karle in feel): a horseshoe arch cut back into the riser to a timber screen with its door and sun window, cedar ribs in the soffit, the pillared threshold, the carved balcony and the friezes of blind gavaksa arches; behind it the cave hall with its ribbed barrel vault and pillars (v 0 with the stupa in the apse). v 0 the great portal, v 1 a lesser one',
 build(o){wdChaityaBuild(wdChaitya(o.v|0));}});
