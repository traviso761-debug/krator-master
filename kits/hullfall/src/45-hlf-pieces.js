// prefix: hlf
// ================================================================= THE PIECES: Hullfall's houses, works and the Tooth's wreck (kits/hullfall/PLAN.md, H2)
/* [draw]. From HLFIX (30). Each piece a def `hlf-<id>`. A piece called with o.mini (under an overhang, on the wall sheet) draws the
   same body without its rooms. Every opening is closed (Travis, 2026-12-10): plank, plate and hide leaves, plate shutters, iron grilles,
   the sealed hatch locked. The wreck pieces (the overhang's plate, the rib gate, the bulkhead) are watched by core/ruins. */
const HLF_SEED={smith:9651,hauler:9652,buyers:9653,forge:9654,cutting:9655,yard:9656,well:9657,rib:9658,sealed:9659,overhang:9660};
const HLF_NAME={smith:'a smith family house',hauler:'a hauler house',buyers:'the Izani buyers house',forge:'the cutting forge',
 cutting:'the cutting ground',yard:'the loading yard',well:'the deep well',rib:'the rib gate',sealed:'the sealed compartment',overhang:'a hull plate overhang'};
const HLF_DEFS=[];
/* an iron grille over solid wall (the buyers' vents) */
function hlfGrille(x,y,z,yaw,w,h){W(x,y,z,yaw,()=>{box('wood',0,-.06,.03,w+.12,.06,.07,P('wood'));box('wood',0,h,.03,w+.12,.06,.07,P('wood'));
 box('plain',0,0,.02,w,h,.01,P('black'));for(let i=0;i<5;i++)box('iron',-w/2+(i+.5)*w/5,0,.06,.025,h,.025,P('iron'));});}
/* the two-room block of the smith's and the buyers' houses: walls with their door gaps, the partition, the sheet roof, the leaves */
function hlfBlock(D,mk,col,leaves,vent){const F=HLFIX.blockFrame(D),T=.4,h=D.wallH,dw=D.door.w,dh=D.door.h,sw=D.shopW||D.block.w*.42;
 const xa=(F.x0+F.mid)/2,xb=F.mid+sw/2,rise=.45;
 tsWallX(mk,col,F.x0-T/2,F.x1+T/2,F.z1,0,h,T,[{x:xa,w:dw+.1,h:dh},{x:xb,w:dw+.1,h:dh}]);
 tsWallX(mk,col,F.x0-T/2,F.x1+T/2,F.z0,0,h+rise,T,[]);
 for(const x of[F.x0,F.x1]){tsWallZ(mk,col,x,F.z0-T/2,F.z1+T/2,0,h,T);tsSlabZY(mk,col,x-T/2,x+T/2,[[F.z0,h-.01],[F.z0,h+rise],[F.z1,h+.08],[F.z1,h-.01]]);}
 tsWallZ(mk,col,F.mid,F.z0+T/2,F.z1-T/2,0,h,.24);
 hlfSheetRoof(0,h+rise+.06,(F.z0+F.z1)/2-.15,F.x1-F.x0+.8,F.z1-F.z0+.5,rise+.1);   /* no eave over the court: a door must open onto the open sky (asbuilt) */
 tsLeaf(leaves[0],xa,0,F.z1,0,dw,dh,{ajar:.3});tsLeaf(leaves[1],xb,0,F.z1,0,dw,dh,{ajar:.2});
 for(const x of[xa,xb])vent(x,1.5,F.z0-T/2-.02,PI,.7,.5);
 return F;}
function hlfSmith(o){const D=HLFIX.PIECES.smith,T=.4;
 const F=hlfBlock(D,'brick',P('brick'),['plank','plate'],(x,y,z,yaw,w,h)=>tsVent('plate',x,y,z,yaw,w,h));
 /* the court wall (1.9 m) with its plank gate, the court's hearth, the anvil, the quench and the plate on its rack */
 const zf=D.d/2-.3,xs=D.w/2-.3;
 tsWallX('brick',P('brick'),-xs,xs,zf,0,1.9,.3,[{x:0,w:2.4,h:2.3}]);
 for(const s of[-1,1]){tsWallZ('brick',P('brick'),s*xs,F.z1,zf,0,1.9,.3);tsWallX('brick',P('brick'),Math.min(s*xs,s*(F.x1+.2)),Math.max(s*xs,s*(F.x1+.2)),F.z1,0,1.9,.3,[]);}   /* the court closes on the block's front: no alley behind it */
 tsLeaf('plank',0,0,zf,0,2.3,1.8,{ajar:.5,name:'court gate'});
 svNoWalk(()=>{W(-3.4,0,F.z1+2.4,0,()=>{box('brick',0,0,0,1.6,.8,1.1,P('brick'));box('charcoal',0,.8,0,1.1,.12,.7,P('charcoal'));
   sph('plain',0,.92,0,.18,P('ember'),.5,6);cyl('mud',.9,0,0,.12,1.4,P('mud'),6);});
  W(-.6,0,F.z1+2.6,0,()=>{cyl('wood',0,0,0,.3,.55,P('wood'),8);box('iron',0,.55,0,.5,.2,.22,P('iron'));});
  W(1.6,0,F.z1+2.4,0,()=>{box('wood',0,0,0,1.4,.5,.6,P('wood'));box('plain',0,.42,0,1.25,.04,.48,P('water'));});
  tsPlateRack(5.4,0,zf-1.2);});
 return{rooms:o.mini?0:2};}
function hlfHauler(o){const D=HLFIX.PIECES.hauler,R=D.R,rise=D.rise,dw=D.door.w,dh=D.door.h;
 const prof=[[R,0],[R*.98,rise*.35],[R*.85,rise*.68],[R*.55,rise*.9],[.25,rise]];
 hlfShell('hide',prof,22,P('hide'),[{b:0,w:dw+.1,h:dh}],.12,{inMk:'pole',inCol:P('pole')});
 /* the offcut plate scales riveted over the hides, in courses, clear of the door */
 for(const f of[.18,.42,.64,.82]){const y=rise*f,r=R*(1-f*f*.55)+.06,n=Math.max(6,Math.round(TAU*r/.9));
  for(let i=0;i<n;i++){const a=i/n*TAU;if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a)))<(dw/2+.45)/R&&y<dh+.3)continue;
   ellip('plate',Math.sin(a)*r,y,Math.cos(a)*r,.42,.3,.04,P('plate'),a,7);}}
 W(0,rise-.04,0,0,()=>{ellip('plate',.1,.06,0,.36,.05,.32,P('plate'),.4,8);});
 tsLeaf('hide',0,0,R-.02,0,dw,dh,{ajar:.25});
 tsVent('plate',0,1.6,-R*.96,PI,.5,.4);
 svNoWalk(()=>{W(1.6,0,R+1.3,0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;sph('rock',Math.cos(a)*.3,.08,Math.sin(a)*.3,.12,P('rock'),.7,6);}box('ash',0,.01,0,.4,.02,.4,P('ash'));});
  W(-1.9,0,R+.6,.3,()=>{box('wood',0,0,0,.5,.9,.4,P('wood'));box('hide',0,.9,0,.6,.25,.5,P('hide'));});});
 return{rooms:o.mini?0:1};}
function hlfBuyers(o){const D=HLFIX.PIECES.buyers;
 const F=hlfBlock(D,'white',P('white'),['plank','plank'],hlfGrille);
 /* the veranda: a plate awning on alloy posts across the front, the steelyard hung from its beam, the bales waiting */
 const zv=F.z1+2.4,wv=D.block.w+.6;for(const x of[-wv/2,-wv/6,wv/6,wv/2])box('alloy',x,0,zv,.16,2.7,.16,P('alloy'));
 plane4('plate',[-wv/2-.2,2.75,zv+.2],[-wv/2-.2,3.25,F.z1+.25],[wv/2+.2,2.75,zv+.2],.04,P('plate'));
 svNoWalk(()=>{W(2.6,0,zv-.8,0,()=>{pole('iron',[0,2.7,0],[0,2.1,0],.015,P('iron'),4);box('iron',0,2.06,0,1.3,.05,.05,P('iron'));
   pole('iron',[-.5,2.06,0],[-.5,1.4,0],.01,P('iron'),4);box('plate',-.5,1.36,0,.5,.04,.5,P('plate'));cyl('iron',.55,1.9,0,.08,.16,P('iron'),8);});
  for(let i=0;i<3;i++)box('canvas',-3+i*.9,0,zv-.6,.8,.6,.6,P('canvas'));
  W(-4.4,0,zv-.6,0,()=>{for(let i=0;i<6;i++)box('plate',0,i*.012,0,2,.012,1,P('plate'));});});
 return{rooms:o.mini?0:2};}
function hlfForge(o){const D=HLFIX.PIECES.forge,S=D.shed,zb=-S.d/2;
 /* the lean-to: a mudbrick back wall, plate roof falling to the front on alloy posts */
 box('brick',0,0,zb,S.w,S.h,.45,P('brick'));
 for(const x of[-S.w/2,0,S.w/2])box('alloy',x,0,S.d/2,.22,S.h-1.2,.22,P('alloy'));
 plane4('plate',[-S.w/2-.3,S.h+.05,zb],[-S.w/2-.3,S.h-1.2+.05,S.d/2+.4],[S.w/2+.3,S.h+.05,zb],.05,P('plate'));
 /* the hearth, the saltpeter pot and its clay pipes, the bellows, the quench, the anvil, the plate on trestles */
 svNoWalk(()=>{W(-2.6,0,zb+1.2,0,()=>{box('brick',0,0,0,2.2,.95,1.5,P('brick'));box('charcoal',0,.95,0,1.6,.15,1.0,P('charcoal'));
   sph('plain',0,1.08,0,.3,P('ember'),.45,8);sph('plain',.3,1.15,.1,.16,P('flame'),1.4,6);
   cyl('mud',-1.6,0,.2,.32,.8,P('mud'),8);for(const s of[-1,1])pole('mud',[-1.4,.7,.2+s*.15],[-.6,.9,s*.25],.05,P('mud'),5);
   for(const s of[-1,1])W(1.6,.5,s*.5,0,()=>{ellip('hide',0,0,0,.5,.18,.35,P('hide'),0,8);box('wood',0,.2,0,.9,.04,.6,P('wood'));});});
  W(1.0,0,zb+1.6,0,()=>{cyl('wood',0,0,0,.32,.6,P('wood'),8);box('iron',0,.6,0,.55,.22,.24,P('iron'));});
  W(2.6,0,zb+1.0,0,()=>{box('wood',0,0,0,1.6,.55,.6,P('wood'));box('plain',0,.47,0,1.45,.04,.48,P('water'));});
  W(0,0,1.6,0,()=>{for(const x of[-1.6,0,1.6])for(const s of[-1,1])pole('alloy',[x,0,s*.6],[x,.9,0],.05,P('alloy'),5);
   box('hull',0,.92,0,4,.12,1.8,P('hull'));});
  W(4,0,zb+.8,0,()=>{box('wood',0,0,0,1.2,.8,1.0,P('wood'));box('charcoal',0,.8,0,1.1,.15,.9,P('charcoal'));});});
 return{rooms:0};}
function hlfCutting(o){const D=HLFIX.PIECES.cutting;
 /* the plate on three A-frame trestles (curved: it is the tube's own skin), the lance trench rimmed with slag, the heap, the offcuts */
 for(const x of[-4,0,4])for(const s of[-1,1])pole('alloy',[x,0,-2+s*1.2],[x,1.5,-2],.08,P('alloy'),5);
 for(let i=0;i<8;i++){const a=-.35+i*.1,b=a+.1;plane4('hull',[-5.5,1.55+Math.cos(a)*.6-.6,-2+Math.sin(a)*6],[-5.5,1.55+Math.cos(b)*.6-.6,-2+Math.sin(b)*6],[5.5,1.55+Math.cos(a)*.6-.6,-2+Math.sin(a)*6],.3,P('hullEtched'));}
 box('slag',0,0,3.2,9,.05,1.0,P('charcoal'));for(const s of[-1,1])box('slag',0,0,3.2+s*.75,9.4,.3,.5,P('slag'));
 ellip('slag',6.5,1.1,3.6,2.4,1.3,2,P('slag'),.3,10);
 svNoWalk(()=>{for(let i=0;i<4;i++)W(-7+i*1.4,0,4.4,0,()=>{for(let k=0;k<3+i;k++)box('plate',0,k*.06,0,.7+i*.2,.06,.5+i*.1,P('plate'));});
  W(-7.4,0,-2,0,()=>{cyl('mud',0,0,0,.45,1.3,P('mud'),8,.3);sph('plain',0,1.32,0,.14,P('ember'),.5,6);pole('mud',[.3,1,0],[1.6,1.5,0],.05,P('mud'),5);});});
 return{rooms:0};}
function hlfYard(o){const D=HLFIX.PIECES.yard,Y=HLFIX.YARD,R=HLFIX.yard(),hx=D.w/2-.4,hz=D.d/2-.4;
 /* the pole fence and its lattice gate */
 for(const s of[-1,1]){for(let x=-hx;x<=hx+.01;x+=2.4)cyl('pole',x,0,s*hz,.06,1.6,P('pole'),5);beam('pole',[-hx,1.45,s*hz],[s>0?-1.4:hx,1.45,s*hz],.06,P('pole'),true,5);}
 beam('pole',[1.4,1.45,hz],[hx,1.45,hz],.06,P('pole'),true,5);
 for(const s of[-1,1]){for(let z=-hz;z<=hz+.01;z+=2.4)cyl('pole',s*hx,0,z,.06,1.6,P('pole'),5);beam('pole',[s*hx,1.45,-hz],[s*hx,1.45,hz],.06,P('pole'),true,5);}
 tsLeaf('plank',0,0,hz,0,2.6,1.6,{ajar:.6,name:'yard gate'});
 /* the racks: each stack its sheets at 4 mm (an 18 kg sheet of the composite, 2 x 1 m) */
 Y.stacks.forEach((n,i)=>W(-6+i*3.4,0,-3.4,0,()=>{for(const s of[-1,1])for(const t of[-1,1])box('wood',s*1.05,0,t*.55,.1,.35,.1,P('wood'));
  box('wood',0,.35,0,2.2,.08,1.2,P('wood'));box('plate',0,.43,0,2,n*.004,1,P('plate'));}));
 /* the Izani wagon, its bed loaded to the kilogram (HLFIX.yard: the sheets the bed holds) */
 W(3,0,2.6,0,()=>{const B=Y.wagon.bedM;box('wood',0,.8,0,B[0],.12,B[1],P('wood'));for(const s of[-1,1])box('wood',0,.92,s*B[1]/2,B[0],.4,.06,P('wood'));
  for(const sx of[-1,1])for(const sz of[-1,1])ellip('wood',sx*B[0]*.36,.55,sz*(B[1]/2+.12),.55,.55,.07,P('wood'),0,12);
  beam('wood',[B[0]/2,.85,0],[B[0]/2+2.4,.7,0],.08,P('wood'),true,5);
  box('plate',0,.92,0,2,R.wagonSheets*.004,1,P('plate'));});
 return{rooms:0};}
function hlfWell(o){const D=HLFIX.PIECES.well;
 /* the stone head, the plate lid (shut but for the rope's slot), the windlass, the plate canopy on four posts, the trough, the mule ring */
 cyl('stone',0,0,0,1.5,.9,P('stone'),14);box('hull',0,.9,0,2.6,.08,2.6,P('plate'));box('plain',0,.95,0,.3,.01,.12,P('black'));
 for(const s of[-1,1])box('wood',s*1.2,.9,0,.16,1.6,.16,P('wood'));cyl('wood',0,2.2,0,.22,.01,P('wood'),8);beam('wood',[-1.3,2.2,0],[1.3,2.2,0],.22,P('wood'),true,8);
 pole('pole',[0,2.2,0],[0,.97,0],.015,P('pole'),4);
 for(const sx of[-1,1])for(const sz of[-1,1])box('alloy',sx*3.2,0,sz*3.2,.18,4.3,.18,P('alloy'));
 plane4('plate',[-3.6,4.35,-3.6],[-3.6,4.35,3.6],[3.6,4.35,-3.6],.04,P('plate'));
 box('wood',0,0,3.9,3,.5,.6,P('wood'));box('plain',0,.42,3.9,2.8,.04,.45,P('water'));
 ring('ash',0,.02,0,4.4,.25,P('earth'));
 return{rooms:0};}
function hlfRib(o){const D=HLFIX.PIECES.rib;
 /* two torn ring frames, their feet buried in slag and sand, bent over into each other above the road; the cutters' marks */
 W(-13,0,0,0,()=>hlfFrame(11.2,22,D.section));W(13,0,0,PI,()=>hlfFrame(11.2,22,D.section));
 for(const s of[-1,1])ellip('rock',s*13,1.0,0,4,1.4,3.4,P('slag'),0,10);
 for(const s of[-1,1])box('plain',s*12.4,2.2,1.65,1.2,.5,.02,P('red'));
 hlfRuin({w:D.w,d:D.d,part:'the frames'});
 return{rooms:0};}
function hlfSealed(o){const D=HLFIX.PIECES.sealed,hr=D.hatch.r;
 /* the north wall's breccia over and round the bulkhead, the bulkhead a dished face of the hull composite, its seam lines etched */
 tsSlabZY('rock',P('rock'),-D.w/2,D.w/2,[[-4,-.2],[-5.5,20],[-D.d/2,22],[-D.d/2,-.2]]);
 ellip('hull',0,6.4,-3.6,10.5,8.6,1.6,P('hull'),0,26);
 for(const y of[2.6,6.4,10.2])box('hull',0,y,-2.1,y===6.4?20:16,.12,.1,P('hullEtched'));
 /* the hatch: a ring of alloy, the leaf shut and locked, three chains across, the cutters' offerings at its foot */
 for(let i=0;i<16;i++){const a=i/16*TAU;box('alloy',Math.cos(a)*(hr+.25),1.2+hr+Math.sin(a)*(hr+.25),-2,.5,.5,.3,P('alloy'),0,0,a);}
 svLeaf(0,1.2,-1.95,0,2*hr*.9,2*hr*.9,{mk:'hull',col:P('hullEtched'),t:.2,ajar:0,locked:true,name:'the sealed hatch',split:false});
 for(const y of[2.0,3.4,4.8])pole('iron',[-hr-.6,y,-1.75],[hr+.6,y-.2,-1.75],.05,P('iron'),5);
 svNoWalk(()=>{for(let i=0;i<9;i++){const x=-3.2+i*.8;W(x,0,-.6+(i%2)*.4,0,()=>{if(i%3===0){cyl('mud',0,0,0,.12,.18,P('mud'),6);sph('plain',0,.2,0,.05,P('flame'),1.5,5);}
   else box('wool',0,0,0,.4,.12+(i%2)*.1,.3,P('offering'));});}});
 hlfRuin({w:D.w,d:D.d,part:'the bulkhead'});
 return{rooms:0};}
/* draw a piece by id inside the current frame (the overhang and the wall sheet place the houses this way) */
function hlfMini(id,x,z,ry){W(x,0,z,ry||0,()=>HLF_DRAW[id]({mini:true}));}
function hlfOverhangPiece(o){const S=HLFIX.SAMPLE_OVH,dz=(.18*(S.lip+10+S.depth*.25)+S.back-3.2)/2;   /* centres the cliff-to-ridge span on the lot */
 W(0,0,dz,0,()=>{hlfOverhang(S);const want={smith:6,forge:2,hauler:20};
  for(const f of HLFIX.fill(S,want))hlfMini(f.id,f.lx,f.lz,0);});
 hlfRuin({w:S.chord+8,d:S.depth+S.back,part:'the plate',dz});
 return{rooms:0};}
const HLF_DRAW={smith:hlfSmith,hauler:hlfHauler,buyers:hlfBuyers,forge:hlfForge,cutting:hlfCutting,yard:hlfYard,well:hlfWell,rib:hlfRib,
 sealed:hlfSealed,overhang:hlfOverhangPiece};

if(typeof defBuilding==='function')for(const id of HLFIX.ids){const D=HLFIX.PIECES[id],key='hlf-'+id;HLF_DEFS.push(key);
 defBuilding({key,name:'Hullfall '+HLF_NAME[id],seed:HLF_SEED[id],cut:!!D.rooms,w:D.w,d:D.d,h:D.h,budget:id==='overhang'?400000:90000,
  tags:Object.assign({types:D.types.slice(),wealth:id==='buyers'?'middle':'poor',style:'hullfall',role:D.role},D.job?{job:D.job}:{}),front:{x:0,yaw:0},
  note:'A Hullfall piece (kits/hullfall/PLAN.md; HLFIX in 30): '+D.name+(D.rooms?'; its rooms planned for kits/interiors':'; open, no rooms'),
  build(o){const it=HLFIX.item(id);
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.hlf=id;CURREC.ix=it||{skip:'open: no rooms'};}
   const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
   const out=HLF_DRAW[id](o||{});
   if(it)for(const r of it.rooms){for(const d of r.doors)hlfCut(1,1);
    if(!svixOn){let cx=0,cz=0;for(const p of r.poly){cx+=p[0];cz+=p[1];}cx/=r.poly.length;cz/=r.poly.length;hlfDressRoom(cx,r.y,cz);}}
   HLK.drawn.push({id,key,rooms:out.rooms,openings:(D.openings||[]).length});}});}
