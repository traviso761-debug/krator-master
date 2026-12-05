// prefix: wd
// ================================================================= wd_stilt_gallery: the cantilevered timber walk along a riser
// SCOPE 3.3, item 4: a heavy timber gallery clinging to the face, its deck of planks on joists and two stringers, raking struts
// socketed into the rock under it (each socket a cut sandstone block), stilts down to the ledge at every bay, cross-braced in
// alternate bays, a rail with a bamboo lozenge lattice on its open side; a rock-cut horseshoe door at its west end, a ladder up from
// the ledge at its east; on the longer one its middle bays under an ochre-slipped shingle lean-to.
// Def: wd-gallery (v 0 14 m long, 6 m up; v 1 20 m, 7.5 m up, roofed).
function wdGalleryBuild(G){const S={stilts:0,struts:0,planks:0,braces:0,beds:0},oz=G.off[1];wdRegister(G.parts,0,oz);
 W(0,0,oz,0,()=>{const L=G.L,y=G.y,dw=G.dw,x0=-L/2,C=G.cliff;
  S.beds+=wdBeds(C,C.x0,C.x1,C.z0,0,0,C.y1);
  /* the bays: a stilt, a strut and its socket, a joist at each */
  for(let k=0;k<=G.nb;k++){const x=x0+k*G.bay,xs=k===0?x+.15:k===G.nb?x-.15:x;
   pole('pole',[xs,0,dw-.2],[xs,y-.3,dw-.2],.11,wdPal('pole'),8);S.stilts++;
   box('sand',xs,y-2.85,-.05,.42,.42,.2,wdPal('sand'));beam('pole',[xs,y-2.65,.05],[xs,y-.36,dw-.32],.18,wdPal('pole'),false);S.struts++;
   box('pole',xs,y-.3,dw/2,.16,.16,dw+.1,wdPal('pole'));
   if(k<G.nb&&k%2===0){const xb=x+G.bay;beam('pole',[xs,.4,dw-.2],[xb,y-.5,dw-.2],.08,wdPal('pole'),false);beam('pole',[xb,.4,dw-.2],[xs,y-.5,dw-.2],.08,wdPal('pole'),false);S.braces+=2;}}
  /* the stringers, the planks along the walk */
  for(const z of [.25,dw-.2])box('pole',0,y-.46,z,L+.2,.18,.16,wdPal('pole'));
  const np=Math.round(dw/.24);for(let i=0;i<np;i++){box('plank',0,y-.14+((i*7)%3)*.004,(i+.5)*dw/np,L+.1,.06,dw/np-.02,wdPal('plank'));S.planks++;}
  /* the rail on the open side, its gap at the ladder; the end rails */
  const lx=G.ladder.x;wdRail([x0+.1,dw-.08],[lx-.5,dw-.08],y-.08,{key:'pole',h:G.rail,step:1.2,post:1,ends:true});
  wdRail([lx+.5,dw-.08],[L/2-.05,dw-.08],y-.08,{key:'pole',h:G.rail,step:.5,post:1,ends:true});
  wdRail([L/2-.05,dw-.08],[L/2-.05,.1],y-.08,{key:'pole',h:G.rail,step:.5,post:2,ends:true});
  wdRail([x0+.05,.1],[x0+.05,dw-.08],y-.08,{key:'pole',h:G.rail,step:.5,post:2,ends:true});
  for(let x=x0+.1;x<lx-.9;x+=.6){beam('pole',[x,y+.1,dw-.08],[x+.6,y+G.rail-.12,dw-.08],.035,wdPal('wicker'),true,5);beam('pole',[x+.6,y+.1,dw-.08],[x,y+G.rail-.12,dw-.08],.035,wdPal('wicker'),true,5);}
  /* the rock-cut door at the west end: its dark, its horseshoe rim */
  const Dr=G.door;box('plain',Dr.x,y-.08,-.04,Dr.w,Dr.h,.1,wdPal('cave'));
  {const pts=wdShoePts(Dr.x,y+Dr.h-Dr.w/2,.03,Dr.w/2+.14,.3,10);for(let i=0;i<pts.length-1;i++)beam('sand',pts[i],pts[i+1],.18,wdPal('balus'),false);
   for(const p of [pts[0],pts[pts.length-1]])beam('sand',p,[p[0],y-.08,p[2]],.18,wdPal('balus'),false);}
  /* the ladder from the ledge to the gap in the rail */
  W(lx,0,dw+.5,0,()=>kmRails(0,y+1.8,0,-.55,.28));
  /* the lean-to over the middle bays (v 1) */
  if(G.roof){const R=G.roof,xm=(R.x0+R.x1)/2,Lr=R.x1-R.x0;for(let x=R.x0;x<=R.x1+.01;x+=G.bay)pole('pole',[x,y-.08,dw-.12],[x,y+R.h,dw-.12],.08,wdPal('pole'),7);
   box('pole',xm,y+R.h,dw-.12,Lr+.3,.16,.16,wdPal('pole'));
   const run=dw+.6,dy=.75,ang=Math.atan2(dy,run);box('shingle',xm,y+R.h+.02+dy/2-.06,(dw+.6)/2-.25,Lr+.8,.12,Math.hypot(run,dy),wdPal('shingle'),0,ang);}
  /* the way in: the ladder's foot */
  door(lx,0,dw+.7,0,.8,2.1);});
 wdSet('deckY',G.y);wdSet('bays',G.nb);for(const k in S)wdSet(k,S[k]);return S;}
const WD_GAL_BOX=[0,1].map(v=>wdGallery(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-gallery',name:'Warden: a stilt gallery along the riser',seed:9905,cut:false,w:WD_GAL_BOX.w,d:WD_GAL_BOX.d,h:WD_GAL_BOX.h,budget:60000,
 tags:{types:['infrastructure'],wealth:'middle',style:'warden',role:'walkway'},
 note:'a Warden cliff-walk (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3): a plank gallery clinging to the riser on raking struts socketed in the rock and stilts to the ledge, a rail with a bamboo lattice, a rock-cut horseshoe door at one end and a ladder at the other. v 0 14 m long and 6 m up; v 1 20 m and 7.5 m up, its middle bays roofed in ochre-slipped shingles',
 build(o){wdGalleryBuild(wdGallery(o.v|0));}});
