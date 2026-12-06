// prefix: wd
// ================================================================= wd_hoist_derrick: the counterweight basket-hoist on a cliff lip
// SCOPE 3.3, item 4 (KratorCliffLift's rope and timber piece in the browser, godot/krator/cliff_lift.gd): on the lip of a riser an
// A-frame of two raked legs carries a boom out 2.4 m past the face, two sheaves on an axle at its head; over one runs the load
// basket's rope (the basket at the foot of the riser), over the other the counterweight basket of stones (part way up); both
// ropes run back under the boom over a guide sheave at its tail to the windlass drum under a shingle lean-to, with its cranks and
// brake. Back stays tie the boom's tail to the rock; a plank landing with side rails stands on the lip.
// Def: wd-hoist (v 0 an 11 m riser; v 1 16 m).
function wdBasket(x,y,z,r,h,stones){const c=wdPal('wicker');lathe('rope',x,z,[[r*.82,y],[r,y+h]],16,c);lathe('rope',x,z,[[r*.78,y+.04],[r*.96,y+h]],16,c,{inward:true});
 cyl('plank',x,y,z,r*.84,.06,wdPal('plank'),12);ring('rope',x,y+h,z,r,.04,wdPal('rope'));
 for(let i=0;i<4;i++){const a=i*Math.PI/2+Math.PI/4;beam('rope',[x+Math.cos(a)*r,y+h,z+Math.sin(a)*r],[x,y+h+.75,z],.025,wdPal('rope'),true,4);}
 if(stones)for(let i=0;i<6;i++){const a=i*1.1;sph('sand',x+Math.cos(a)*r*.45,y+h-.15,z+Math.sin(a)*r*.45,.2,wdPal('stoneW'),.8,6);}}
function wdHoistBuild(D){const S={beds:0,sheaves:0,ropes:0,baskets:0},oz=D.off[1];wdRegister(D.parts,0,oz);
 W(0,0,oz,0,()=>{const H=D.H,J=D.jib,wz=D.windlass.z,zb=J.z+.3,C=D.cliff;
  S.beds+=wdBeds(C,C.x0,C.x1,C.z0,0,0,H);
  /* the landing on the lip, its side rails */
  box('plank',0,H,(D.landing.z0+D.landing.z1)/2,D.landing.w,.12,D.landing.z1-D.landing.z0,wdPal('plank'));
  for(const s of [-1,1])wdRail([s*D.landing.w/2,D.landing.z0],[s*D.landing.w/2,D.landing.z1-.05],H+.12,{key:'pole',h:1.05,step:.7,post:1,ends:true});
  /* the frame: the boom, the A-frame's legs and their brace, the knee strut, the back stays */
  const head=[0,H+5,J.z],tail=[0,H+4.5,-2.8];beam('pole',tail,head,.26,wdPal('pole'),false);
  for(const s of [-1,1]){beam('pole',[s*1.5,H,-.9],[s*.18,H+4.7,-.5],.22,wdPal('pole'),true,8);box('sand',s*1.5,H-.05,-.9,.6,.2,.6,wdPal('sand'));
   beam('pole',tail,[s*1.6,H,-5.6],.16,wdPal('pole'),true,7);box('sand',s*1.6,H-.05,-5.6,.6,.3,.6,wdPal('sand'));}
  beam('pole',[-.85,H+2.4,-.7],[.85,H+2.4,-.7],.14,wdPal('pole'),false);beam('pole',[0,H+2.4,-.7],[0,H+4.84,1.2],.14,wdPal('pole'),false);
  /* the sheaves on their axle at the head, the guide sheave at the tail */
  box('pole',0,H+4.7,J.z,1.6,.14,.14,wdPal('pole'));
  for(const x of [D.load.x,D.cw.x]){WX(x,H+4.77,J.z,0,0,Math.PI/2,()=>cyl('pole',0,-.05,0,.3,.1,wdPal('lacq'),14));S.sheaves++;}
  WX(0,H+4.3,-2.75,0,0,Math.PI/2,()=>cyl('pole',0,-.2,0,.2,.4,wdPal('lacq'),12));
  /* the windlass: trestles, the drum, the cranks, the brake; its lean-to */
  const Lw=D.windlass.L,yd=H+1;for(const s of [-1,1]){box('pole',s*(Lw/2+.12),H,wz,.16,1.15,.5,wdPal('pole'));
   beam('pole',[s*(Lw/2+.22),yd,wz],[s*(Lw/2+.3),yd-.45,wz+.1],.06,wdPal('pole'),false);beam('pole',[s*(Lw/2+.3),yd-.45,wz+.1],[s*(Lw/2+.7),yd-.45,wz+.1],.05,wdPal('pole'),true,6);}
  WX(0,yd,wz,0,0,Math.PI/2,()=>cyl('pole',0,-Lw/2,0,D.windlass.r,Lw,wdPal('pole'),14));
  beam('pole',[Lw/2+.45,H+.15,wz+.4],[Lw/2+.45,H+1.6,wz+.9],.07,wdPal('pole'),true,6);
  for(const [x,z] of [[-1.5,wz-1],[1.5,wz-1],[-1.5,wz+1],[1.5,wz+1]])pole('pole',[x,H,z],[x,H+(z<wz?2.95:2.5),z],.08,wdPal('pole'),7);
  {const run=2.6,dy=.55,ang=Math.atan2(dy,run);box('shingle',0,H+2.72-.06,wz,3.6,.12,Math.hypot(run,dy),wdPal('shingle'),0,ang);}
  /* the ropes: down to each basket, back under the boom over the guide to the drum */
  const hb=D.load.h+.75;cord('rope',[[D.load.x,H+4.77,zb],[D.load.x,D.load.y+hb,zb]],.028,wdPal('rope'));
  cord('rope',[[D.cw.x,H+4.77,zb],[D.cw.x,D.cw.y+D.cw.h+.75,zb]],.028,wdPal('rope'));
  for(const x of [D.load.x,D.cw.x]){cord('rope',[[x,H+5.07,J.z],[x*.4,H+4.5,-2.75],[x*.5,yd+D.windlass.r,wz]],.026,wdPal('rope'));S.ropes++;}
  S.ropes+=2;
  /* the baskets: the load at the foot, the stones part way up */
  wdBasket(D.load.x,D.load.y,zb,D.load.r,D.load.h,false);wdBasket(D.cw.x,D.cw.y,zb,D.cw.r,D.cw.h,true);S.baskets+=2;
  /* the way in: the load basket at the foot */
  door(D.load.x,0,zb+1,0,1.4,2);});
 wdSet('riser',D.H);for(const k in S)wdSet(k,S[k]);return S;}
const WD_HOI_BOX=[0,1].map(v=>wdHoist(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-hoist',name:'Warden: a counterweight basket-hoist',seed:9907,cut:false,w:WD_HOI_BOX.w,d:WD_HOI_BOX.d,h:WD_HOI_BOX.h,budget:50000,
 tags:{types:['infrastructure'],wealth:'middle',style:'warden',role:'hoist'},
 note:'a Warden basket-hoist on a cliff lip (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3; KratorCliffLift in Godot): a timber A-frame and boom out over the face, two sheaves at its head, the load basket on one rope and a counterweight basket of stones on the other, both ropes back over a guide sheave to the windlass under a shingle lean-to; back stays, a plank landing. v 0 an 11 m riser, v 1 16 m',
 build(o){wdHoistBuild(wdHoist(o.v|0));}});
