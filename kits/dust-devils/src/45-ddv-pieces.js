// prefix: ddv
/* ================================================================= DUST-DEVILS: the pieces, drawn (45; kits/dust-devils/PLAN.md, DD1)
   [draw]. From DDVFIX (30). Each piece a def `ddv-<id>`; o.state 'shattered' draws the abandoned camp's ruin (the wickiups' frames
   down, the tent fallen, the brush scattered), watched by core/ruins (91z). Every planned door is a gap with a leaf (KDOORCUT.dustdevil);
   the wickiup, the black tent, the shelter, the lodge's cells and the trade jacal carry rooms. The HQ defs (ddv-hq-summer and
   ddv-hq-winter) lay a whole camp from DDVFIX.plan on its canyon floor between granite tors. */
const DDV_DEFS=[],DDV_HQ_DEFS=[];
const DDV_SEED={wickiup:9620,blacktent:9621,ramada:9622,shelter:9623,lodge:9624,breastwork:9625,tinaja:9626,roastpit:9627,remuda:9628,forge:9629,
 trade:9630,handrock:9631,sweat:9632,dance:9633};
const ddvBroken=o=>!!(o&&o.state==='shattered');

/* ---------------------------------------------------------------- the wickiup */
function ddvWickiup(o){const D=DDVFIX.PIECES.wickiup,R=D.R,rise=D.rise,dw=D.door.w,dh=D.door.h;
 if(ddvBroken(o)){/* the frame fallen in: bent poles lying out from the ring, the grass bundles scattered, the hearth cold */
  for(let i=0;i<9;i++){const a=i/9*TAU+.3,l=R*(1.1+(i%3)*.15);pole('oak',[Math.sin(a)*R,.06,Math.cos(a)*R],[Math.sin(a+.5)*l*.4,.12+(i%2)*.25,Math.cos(a+.5)*l*.4],.05,P('oak'),6);}
  for(let i=0;i<7;i++){const a=i/7*TAU+1.1;ellip('grass',Math.sin(a)*R*.9,.14,Math.cos(a)*R*.9,.7,.14,.35,P('grassDry'),a,7);}
  ring('rock',0,.05,0,.35,.06,P('ash'));ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 const prof=[[R,0],[R*.98,rise*.35],[R*.85,rise*.68],[R*.55,rise*.9],[.25,rise]];
 ddvShell('grass',0,0,prof,22,P('grass'),[{b:0,w:dw+.1,h:dh}],.12,{inMk:'oak',inCol:P('oak')});
 /* the grass bundles' bands, the smoke hole's hide flap, the frame's tips through the crown */
 for(const f of[.22,.48,.72])ring('reed',0,rise*f,0,R*(1-f*f*.55)+.03,.035,P('brush'));
 W(0,rise-.04,0,0,()=>{ellip('hide',.12,.06,0,.34,.05,.3,P('hide'),.4,8);});
 for(let i=0;i<4;i++){const a=i/4*TAU+.4;pole('oak',[Math.sin(a)*.18,rise-.1,Math.cos(a)*.18],[Math.sin(a)*.32,rise+.3,Math.cos(a)*.32],.03,P('oak'),5);}
 ddvLeaf('hide',0,0,R-.02,0,dw,dh,{ajar:.25});
 ddvSign(-.95,1.05,R-.18,-.35,.5);
 door(0,0,R+.9,0,1.6,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the black tent */
function ddvBlackTent(o){const D=DDVFIX.PIECES.blacktent,L=D.L,Wd=D.W,hz=Wd/2,hx=L/2,eave=D.eave,ridge=D.ridge,dw=D.door.w,dh=D.door.h;
 if(ddvBroken(o)){/* the cloth down over its poles, one pole still standing */
  WX(0,.35,0,0,-.08,0,()=>plane4('goat',[-hx,0,-hz],[hx,0,-hz],[-hx,0,hz],.05,P('goat')));
  for(let i=0;i<4;i++)pole('pole',[-hx+1+i*2.3,.05,-.6+(i%2)],[-hx+1.6+i*2.3,.12,1.4],.05,P('pole'),6);
  cyl('pole',hx-1,0,-hz+.4,.06,ridge*.9,P('pole'),6);ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the poles: a centre row to the ridge, the side rows to the eaves */
 for(let i=0;i<4;i++){const x=-hx+.6+i*(L-1.2)/3;cyl('pole',x,0,0,.06,ridge,P('pole'),6);for(const s of[-1,1])cyl('pole',x,0,s*(hz-.12),.05,eave,P('pole'),6);}
 /* the roof in two pitches of goat-hair strips, the gable walls, the back wall and the laced front with its flap */
 for(const s of[-1,1])plane4('goat',[-hx-.3,ridge,0],[hx+.3,ridge,0],[-hx-.3,eave-.05,s*(hz+.25)],.04,P('goat'));
 for(let i=0;i<6;i++)beam('goat',[-hx-.3+i*(L+.6)/5,ridge+.03,0],[-hx-.3+i*(L+.6)/5,eave,hz+.25],.02,P('wool'),false,4);
 for(const x of[-hx,hx])ddvSlabZY('goat',P('goat'),x-.03,x+.03,[[-hz,0],[hz,0],[hz,eave],[0,ridge],[-hz,eave]]);
 box('goat',0,0,-hz,L,eave,.05,P('goat'));
 ddvWallX('goat',P('goat'),-hx,hx,hz,0,eave,.05,[{x:0,w:dw,h:dh}]);
 box('goat',0,dh,hz,dw,Math.max(.02,eave-dh),.05,P('goat'));
 /* the guy ropes and their stakes, the woven divider's bright band showing at the front */
 for(let i=0;i<4;i++){const x=-hx+.6+i*(L-1.2)/3;for(const s of[-1,1]){beam('plain',[x,eave,s*hz],[x,0,s*(hz+1.6)],.012,P('buck'),false,3);cyl('wood',x,0,s*(hz+1.6),.03,.25,P('wood'),4);}}
 box('wool',-hx*.55,eave*.55,hz+.03,1.6,.18,.01,P('wool'));
 ddvLeaf('flap',0,0,hz+.02,0,dw,dh,{ajar:.45});
 ddvSign(hx-1.3,.8,hz+.05,0,.6);
 door(0,0,hz+1.0,0,1.8,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the ramada */
function ddvRamada(o){const D=DDVFIX.PIECES.ramada,hx=D.L/2,hz=D.W/2,h=D.postH;
 if(ddvBroken(o)){for(const[x,z]of[[-hx,-hz],[hx,hz]])cyl('pole',x,0,z,.08,h,P('pole'),6);
  WX(0,.1,0,.2,.22,0,()=>box('brush',0,0,0,D.L*.8,.15,D.W*.6,P('brush')));pole('pole',[-hx,.05,hz],[hx*.4,.08,-hz*.3],.07,P('pole'),6);
  ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 for(const sx of[-1,1])for(const sz of[-1,1])cyl('pole',sx*hx,0,sz*hz,.09,h,P('pole'),7);
 for(const sz of[-1,1])beam('wood',[-hx-.3,h,sz*hz],[hx+.3,h,sz*hz],.1,P('wood'),true,6);
 for(let i=0;i<7;i++)beam('pole',[-hx+i*(2*hx)/6,h+.12,-hz-.3],[-hx+i*(2*hx)/6,h+.12,hz+.3],.05,P('pole'),true,5);
 box('brush',0,h+.18,0,D.L+.4,.22,D.W+.6,P('brush'));
 for(let i=0;i<10;i++){const x=-hx+i*(2*hx)/9;ellip('grass',x,h+.42,((i*7)%5-2)*.5,.5,.12,.4,P('grassDry'),i,6);}
 /* under it: a metate and a water olla on its ring, a hide being scraped */
 svNoWalk(()=>{box('rock',-1.2,0,.3,.6,.18,.4,P('rock'));cyl('mud',1.1,0,-.4,.25,.5,P('mud'),10,.12);WX(.2,.02,.6,0,-PI/2,0,()=>ellip('buck',0,0,0,.7,.5,.02,P('buck'),0,8));});
 door(0,0,hz+1.2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the shelter (the vault) */
function ddvShelter(o){const D=DDVFIX.PIECES.shelter,I=D.in,T=.45,h=D.wallH,dw=D.door.w,dh=D.door.h,z1=I.d/2,x1=I.w/2;
 /* the overhang: a granite slab over the room and the boulder mass behind it */
 ddvNoCut(()=>{ellip('rock',0,-.4,-I.d/2-T-2.0,D.w/2,3.0,1.8,P('rock'),.2,12);ddvTor(-x1-1.3,-.6,1.6,3);ddvTor(x1+1.2,-.9,1.4,5);});
 box('rock',0,h,-T/2,I.w+2*T+.3,.55,I.d+T+.5,P('rock'));
 if(ddvBroken(o)){/* the wall pulled down, the stones spilled, the door gone */
  for(let i=0;i<12;i++)box('stone',-x1+((i*37)%10)/10*I.w,0,z1+.3+((i*13)%7)/7*1.4,.35,.22,.3,P('stone'),i);
  ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 ddvWallX('stone',P('stone'),-x1-T,x1+T,z1+T/2,0,h,T,[{x:0,w:dw,h:dh}]);
 ddvWallZ('stone',P('stone'),-x1-T/2,-I.d/2,z1,0,h,T);ddvWallZ('stone',P('stone'),x1+T/2,-I.d/2,z1,0,h,T);box('stone',0,0,-I.d/2-T/2,I.w+2*T,h,T,P('stone'));
 for(let i=0;i<6;i++)box('stone',-x1+i*I.w/5,h*.5,z1+T+.01,.4,.06,.02,P('rock'));
 ddvLeaf('plank',0,0,z1+T/2,0,dw,dh,{ajar:0,locked:true,name:'barred plank door'});
 beam('wood',[-dw/2-.2,1.0,z1+T+.08],[dw/2+.2,1.0,z1+T+.08],.06,P('wood'),true,5);
 door(0,0,z1+T+1.0,0,1.6,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the captives' lodge */
function ddvLodge(o){const D=DDVFIX.PIECES.lodge,cw=D.cellW,cd=D.cellD,h=D.wallH,n=D.cells,x0=-n*cw/2,z1=cd/2,dw=D.door.w,dh=D.door.h;
 if(ddvBroken(o)){for(let i=0;i<8;i++)pole('pole',[x0+i*.8,.05,z1],[x0+i*.8+.6,.08,z1+1.2],.04,P('pole'),5);
  WX(0,.2,-.4,0,.15,0,()=>box('brush',0,0,0,n*cw*.8,.2,cd*.7,P('brush')));ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 box('brush',0,0,-cd/2-.15,n*cw+.3,h,.3,P('brush'));
 for(const x of[x0-.15,-x0+.15])box('brush',x,0,0,.3,h,cd,P('brush'));
 for(let i=1;i<n;i++)box('brush',x0+i*cw,0,0,.2,h,cd,P('brush'));
 box('brush',0,h,0,n*cw+.6,.25,cd+.6,P('brush'));
 for(let i=0;i<n;i++){const gx=x0+(i+.5)*cw;
  /* the lattice: upright poles a hand apart either side of the door, a rail top and bottom */
  for(let x=x0+i*cw+.12;x<x0+(i+1)*cw-.06;x+=.18){if(Math.abs(x-gx)<dw/2+.06)continue;cyl('pole',x,0,z1,.03,h,P('pole'),5);}
  for(const y of[.25,h-.15])box('pole',gx,y,z1,cw,.06,.06,P('pole'));
  box('pole',gx,dh,z1,dw+.12,.07,.07,P('pole'));
  ddvLeaf('lattice',gx,0,z1,0,dw,dh,{ajar:0,locked:true,name:'lattice door'});}
 /* the guard's seat and his ramada post */
 svNoWalk(()=>{box('rock',x0-.8,0,z1+1.1,.6,.45,.5,P('rock'));cyl('pole',x0-.8,0,z1+1.6,.07,2.2,P('pole'),6);});
 door(0,0,z1+1.2,0,2.0,2.2);
 return{rooms:n};}

/* ---------------------------------------------------------------- a breastwork */
function ddvBreastwork(o){const D=DDVFIX.PIECES.breastwork,hx=D.w/2,h=D.wallH,G=D.gate;
 ddvTor(-hx+1.4,0,2.2,1);ddvTor(hx-1.4,.2,2.0,4);
 if(ddvBroken(o)){for(let i=0;i<10;i++)box('stone',-hx+3+i*.85,0,.4+((i*7)%5)*.3,.45,.3,.35,P('stone'),i*.7);ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* dry stone in courses between the tors, the gate gap with its pole gate; the loophole covered with a brush mat */
 const x0=-hx+3,x1=hx-3;
 for(let k=0;k<4;k++){const y=k*h/4,inset=k*.08;ddvWallX('stone',P(k%2?'stone':'rock'),x0+inset,x1-inset,0,y,h/4,.9-k*.12,[{x:0,w:G.w,h:2}]);}
 ddvLeaf('lattice',-G.w/4,0,0,0,G.w/2,G.h,{ajar:.5,name:'pole gate'});ddvLeaf('lattice',G.w/4,0,0,0,G.w/2,G.h,{ajar:.1,name:'pole gate'});
 ddvVent('mat',x0+1.6,h+.02,.2,0,.8,.4);box('stone',x0+1.6,h,.0,1.2,.5,.5,P('stone'));
 door(0,0,2.2,0,G.w,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the tinaja */
function ddvTinaja(o){const D=DDVFIX.PIECES.tinaja,R=D.R,lip=.9;
 /* the granite pad and its bowl: the rim stands lip high, the pool inside it to its fill (the bowl's depth below the rim) */
 ddvNoCut(()=>{lathe('rock',0,0,[[R+1.4,0],[R+1.1,lip*.7],[R+.35,lip],[R,lip-.02]],26,P('rock'));
  cyl('rock',0,0,0,R,lip-.3,P('rock'),26);});
 if(!ddvBroken(o))cyl('plain',0,lip-.3,0,R*.98,.12,P('water'),24);
 else{ellip('earth',0,.2,0,R*.7,.15,R*.6,P('earth'),0,12);ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the brush shade on four posts over its south half, a gourd dipper and the water skins */
 for(const[x,z]of[[-R,.4],[R,.4],[-R,R+.6],[R,R+.6]])cyl('pole',x,0,z,.07,2.0,P('pole'),6);
 box('brush',0,1.95,R/2+.5,2*R+.6,.15,R+.6,P('brush'));
 svNoWalk(()=>{for(let i=0;i<3;i++)ellip('buck',-R+.6+i*.5,.3,R+1.1,.22,.3,.16,P('buck'),i,7);});
 door(0,0,R+1.8,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the roasting pit */
function ddvRoastPit(o){const D=DDVFIX.PIECES.roastpit,R=D.R;
 for(let i=0;i<16;i++){const a=i/16*TAU;sph('rock',Math.sin(a)*R,.12,Math.cos(a)*R,.24,P('rock'),.7,6);}
 if(ddvBroken(o)){cyl('ash',0,0,0,R*.9,.05,P('ash'),16);ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 ellip('earth',0,0,0,R*.85,.55,R*.85,P('earth'),0,14);
 smokeAt(0,.55,0,{r:.35,kind:'smoke'});
 /* the agave hearts waiting and the digging sticks */
 svNoWalk(()=>{for(let i=0;i<6;i++){const a=PI*.2+i*.18;sph('plain',Math.sin(a)*(R+1),.28,Math.cos(a)*(R+1),.3,P('agave'),.9,8);}
  for(const s of[-1,1])pole('wood',[s*(R+1.3),0,-.6],[s*(R+1.5),1.4,-.4],.03,P('wood'),5);});
 door(0,0,D.d/2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the remuda */
function ddvRemuda(o){const D=DDVFIX.PIECES.remuda,R=D.R,gw=3.4,n=Math.round(TAU*R/1.1),broken=ddvBroken(o);
 for(let i=0;i<n;i++){const b=i/n*TAU;if(Math.abs(Math.atan2(Math.sin(b),Math.cos(b)))<(gw/2)/R)continue;if(broken&&i%3)continue;
  const x=Math.sin(b)*R,z=Math.cos(b)*R;W(x,0,z,b,()=>{ellip('brush',0,.55,0,.75,.6,.35,P('brush'),0,7);cyl('pole',.2,0,0,.05,1.7,P('pole'),5);});}
 if(broken){ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the drag-pole gate across its gap, the trough of a split log, the hay */
 for(let k=0;k<3;k++)beam('pole',[-gw/2-.2,.45+k*.45,R],[gw/2+.2,.4+k*.45,R+.1],.05,P('pole'),true,5);
 svNoWalk(()=>{W(-R*.4,0,-R*.3,.6,()=>{box('wood',0,0,0,3.2,.45,.6,P('wood'));box('plain',0,.4,0,3.0,.03,.4,P('water'));});
  for(let i=0;i<3;i++)ellip('grass',R*.3+i*1.6,.3,R*.2,.8,.35,.7,P('grassDry'),i,7);});
 door(0,0,R+1.5,0,gw,2.4);
 return{rooms:0};}

/* ---------------------------------------------------------------- the forge */
function ddvForge(o){const D=DDVFIX.PIECES.forge,hx=2.6,hz=2.0,h=D.postH;
 for(const sx of[-1,1])for(const sz of[-1,1])cyl('pole',sx*hx,0,sz*hz,.08,h,P('pole'),6);
 box('brush',0,h,0,2*hx+.6,.2,2*hz+.6,P('brush'));
 if(ddvBroken(o)){box('stone',-.6,0,-.6,1.2,.35,.9,P('stone'));ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the stone hearth, the goat-skin bellows, the anvil stone, the quench pot, the arrow-straightener, the iron from the trains */
 svNoWalk(()=>{box('stone',-.6,0,-.6,1.4,.7,1.1,P('stone'));sph('plain',-.6,.75,-.6,.18,P('ember'),.4,7);smokeAt(-.6,.8,-.6,{r:.12,kind:'fire'});
  for(const s of[-1,1])ellip('hide',-1.6,.35,-.6+s*.22,.42,.2,.18,P('hide'),0,8);beam('wood',[-1.2,.35,-.6],[-.9,.4,-.6],.04,P('wood'),true,5);
  box('rock',.9,0,.2,.6,.55,.5,P('rock'));box('iron',.9,.55,.2,.3,.05,.15,P('iron'));
  cyl('mud',1.6,0,-.9,.25,.45,P('mud'),10,.2);box('rock',-.1,0,1.1,.35,.3,.3,P('rock'));
  for(let i=0;i<5;i++)box('iron',1.4+i*.12,.0,.9,.04,.04,.9,P('iron'));});
 door(0,0,hz+1.2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the trade jacal (the fence) */
function ddvTrade(o){const D=DDVFIX.PIECES.trade,I=D.in,T=.3,h=D.wallH,dw=D.door.w,dh=D.door.h,x1=I.w/2,z1=I.d/2;
 if(ddvBroken(o)){for(let i=0;i<10;i++)pole('pole',[-x1+i*.45,.05,z1],[-x1+i*.45+.4,.1,z1+1.4],.05,P('pole'),5);
  box('mud',0,0,-z1,I.w,1.0,T,P('mud'));ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the jacal: upright poles set close, daubed with mud inside and out; the door's hide, a mat over the vent; the flat roof on vigas */
 ddvWallX('mud',P('mud'),-x1-T,x1+T,z1+T/2,0,h,T,[{x:0,w:dw,h:dh}]);ddvWallX('mud',P('mud'),-x1-T,x1+T,-z1-T/2,0,h,T,[]);
 ddvWallZ('mud',P('mud'),-x1-T/2,-z1,z1,0,h,T);ddvWallZ('mud',P('mud'),x1+T/2,-z1,z1,0,h,T);
 for(let x=-x1-T/2;x<=x1+T/2;x+=.32){if(Math.abs(x)<dw/2+.08)continue;cyl('pole',x,0,z1+T+.02,.06,h+.15,P('pole'),5);}
 for(let i=0;i<5;i++)beam('wood',[-x1-.5+i*(I.w+1)/4,h+.05,-z1-.6],[-x1-.5+i*(I.w+1)/4,h+.05,z1+.6],.09,P('wood'),true,6);
 box('reed',0,h+.14,0,I.w+1.2,.12,I.d+1.2,P('reed'));box('mud',0,h+.26,0,I.w+.9,.1,I.d+.9,P('mud'));
 ddvLeaf('hide',0,0,z1+T/2,0,dw,dh,{ajar:.4});
 ddvVent('mat',x1-.6,1.2,z1+T+.01,0,.6,.45);
 /* the trading blanket under a canvas fly before the door, where the brokers' goods are laid out and weighed */
 svNoWalk(()=>{for(const s of[-1,1])cyl('pole',s*1.6,0,z1+2.3,.05,1.9,P('pole'),5);plane4('canvas',[-1.7,1.9,z1+2.3],[1.7,1.9,z1+2.3],[-1.7,h+.05,z1+T],.02,P('canvas'));
  box('wool',-1.2,0,z1+1.6,1.4,.02,.9,P('wool'));for(let i=0;i<3;i++)box('canvas',-1.5+i*.4,.02,z1+1.5,.3,.25,.3,P('canvas'));});
 door(0,0,z1+2.8,0,1.6,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the hand rock */
function ddvHandRock(o){const D=DDVFIX.PIECES.handrock;
 ddvNoCut(()=>{ellip('rock',0,1.5,-.6,2.4,1.6,1.5,P('paint'),.1,14);ddvTor(-1.8,-.2,1.1,2);ddvTor(1.9,-.4,.9,6);});
 if(!ddvBroken(o))ddvSign(0,.55,.86,0,2.2);else{box('plain',0,1.2,.86,1.6,1.0,.01,P('white'));ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 /* the tribute laid at its foot: horse tail hair bound in red, a saddle, a bolt of canvas, a pot of salt */
 svNoWalk(()=>{box('canvas',-.9,0,1.4,.9,.3,.4,P('canvas'));cyl('mud',.6,0,1.5,.22,.35,P('mud'),10,.15);ellip('buck',1.3,.25,1.3,.4,.25,.3,P('buck'),0,7);
  for(let i=0;i<3;i++)pole('plain',[-.2+i*.15,.05,1.8],[-.25+i*.15,.6,1.75],.02,P('ochre'),4);});
 door(0,0,D.d/2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the sweat lodge */
function ddvSweat(o){const D=DDVFIX.PIECES.sweat,R=D.R,rise=D.rise,dw=D.door.w,dh=D.door.h;
 if(ddvBroken(o)){for(let i=0;i<6;i++){const a=i/6*TAU;pole('oak',[Math.sin(a)*R,.05,Math.cos(a)*R],[0,.3,0],.03,P('oak'),5);}ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 const prof=[[R,0],[R*.92,rise*.5],[R*.6,rise*.88],[.1,rise]];
 ddvShell('hide',0,0,prof,18,P('hide'),[{b:0,w:dw+.1,h:dh}],.06,{inMk:'oak',inCol:P('oak')});
 ddvLeaf('hide',0,0,R-.02,0,dw,dh,{ajar:0,name:'sweat lodge flap'});
 /* the stone fire outside the door, its stones heating */
 for(let i=0;i<8;i++){const a=i/8*TAU;sph('rock',Math.sin(a)*.45,.1,R+1.3+Math.cos(a)*.45,.14,P('rock'),.8,6);}
 smokeAt(0,.2,R+1.3,{r:.2,kind:'fire'});
 door(0,0,R+2.0,0,1.2,1.6);
 return{rooms:0};}

/* ---------------------------------------------------------------- the dance ground */
function ddvDance(o){const D=DDVFIX.PIECES.dance,R=D.R,gap=D.gap,n=Math.round(TAU*R/.9);
 cyl('earth',0,0,0,R-.2,.03,P('earth'),28);
 /* the brush ring, open to the east (bearing PI/2, +x) where the sun comes in */
 for(let i=0;i<n;i++){const b=i/n*TAU,d=Math.atan2(Math.sin(b-PI/2),Math.cos(b-PI/2));if(Math.abs(d)<(gap/2)/R)continue;if(ddvBroken(o)&&i%2)continue;
  W(Math.sin(b)*R,0,Math.cos(b)*R,b,()=>ellip('brush',0,.8,0,.6,.85,.3,P('brush'),0,7));}
 if(ddvBroken(o)){ddvRuin({w:D.w,d:D.d});return{rooms:0};}
 for(let i=0;i<8;i++){const a=i/8*TAU;sph('rock',Math.sin(a)*.6,.1,Math.cos(a)*.6,.16,P('rock'),.7,6);}
 smokeAt(0,.2,0,{r:.35,kind:'fire'});
 svNoWalk(()=>{W(-R+1.4,0,0,PI/2,()=>{cyl('wood',0,.3,0,.3,.9,P('wood'),10);
  for(let k=0;k<3;k++){const a=k/3*TAU;cyl('wood',Math.cos(a)*.2,0,Math.sin(a)*.2,.035,.32,P('wood'),5);}   /* the drum's stand */WX(0,.3,0,0,0,PI/2,()=>cyl('buck',0,-.46,0,.31,.02,P('buck'),12));});});
 door(R+1,0,0,PI/2,gap,2.2);
 return{rooms:0};}

const DDV_DRAW={wickiup:ddvWickiup,blacktent:ddvBlackTent,ramada:ddvRamada,shelter:ddvShelter,lodge:ddvLodge,breastwork:ddvBreastwork,tinaja:ddvTinaja,
 roastpit:ddvRoastPit,remuda:ddvRemuda,forge:ddvForge,trade:ddvTrade,handrock:ddvHandRock,sweat:ddvSweat,dance:ddvDance};
/* the sheet's names (no colon or apostrophe: they name views) */
const DDV_NAME={wickiup:'a wickiup',blacktent:'the black tent of Old Woman Crow',ramada:'a ramada',shelter:'the shelter, the vault',lodge:'the captives lodge',
 breastwork:'a breastwork',tinaja:'the tinaja, a rock pool',roastpit:'the roasting pit',remuda:'the remuda',forge:'the forge',trade:'the trade jacal',
 handrock:'the hand rock',sweat:'a sweat lodge',dance:'the dance ground'};
if(typeof defBuilding==='function')for(const id of DDVFIX.ids){const D=DDVFIX.PIECES[id],key='ddv-'+id;DDV_DEFS.push(key);
 defBuilding({key,name:'Dust-Devil '+DDV_NAME[id],seed:DDV_SEED[id],cut:!!D.room,w:D.w,d:D.d,h:D.h,budget:id==='remuda'||id==='dance'?90000:60000,
  tags:Object.assign({types:D.types.slice(),wealth:'poor',style:'dustdevil',role:D.role},D.job?{job:D.job}:{}),front:{x:0,yaw:0},
  note:'A Dust-Devil piece (kits/dust-devils/PLAN.md; DDVFIX in 30): '+D.name+(D.room?'; its room planned for kits/interiors':'; open, no rooms'),
  build(o){const broken=ddvBroken(o),it=broken?null:DDVFIX.item(id);
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ddv=id;CURREC.ddvState=broken?'shattered':'standing';CURREC.ix=it||{skip:broken?'a ruin: no rooms':'open: no rooms'};}
   const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
   const out=DDV_DRAW[id](o);
   if(it)for(const r of it.rooms){for(const d of r.doors)ddvCut(1,1);
    if(!svixOn){let cx=0,cz=0;for(const p of r.poly){cx+=p[0];cz+=p[1];}cx/=r.poly.length;cz/=r.poly.length;ddvDressRoom(cx,r.y,cz,1.6);}}
   DDK.drawn.push({id,key,state:broken?'shattered':'standing',rooms:out.rooms,openings:(D.openings||[]).length});}});}
