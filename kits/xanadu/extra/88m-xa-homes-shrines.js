/* ================================================================= XANADU — more houses and the village's sacred pieces
   OPT-IN until the kit's next all-builds rebuild (kits/xanadu/README.md, "Opt-in pieces"; 2026-12-05): the kit's own sheet
   (kits/xanadu/build.py) names this file, so no other page changes; it joins src/ and xanadu.py FILES with the ride-along
   rebuild, and a world takes it before then through its kit.json "external". Each piece is drawn in its own frame, front +z,
   its ground at local y 0, opening with its own reseed, on the kit's vocabulary (xnWall, xnStack, xnFlatRoof, xnTibWin,
   xnJharokha, xnIwan, xnArcade, xnChhatri, xnXDSanctum and xnXDDrums of 77, xwFlags of 88g, the garden pot of 85b ...).
   The gaps it fills (the kit had three houses a tier, the Temple at 34 m, the Wayside shrine at 6 m, nothing between):
     xa_poor_d       the one-room house: one battered earth room on a rubble footing, its door and two small windows, the
                     fodder on the roof, a walled yard before it; v 0 earth with the household's yak, v 1 fieldstone walls and
                     a lean-to byre, v 2 a ladder to the roof and a cloth shelter up there
     xa_mid_d        the roof-court house: a two-storey house whose upper storey covers only the back half, so the front half
                     of the roof is the family's court (the Tibetan roof terrace) behind its parapet; a timber bay looks onto
                     it; the stone stair up the side; the kitchen yard walled on the west with its bread oven; v 0 white,
                     v 1 ochre with the juniper burner on the roof, v 2 a jharokha in place of the bay and a tree in the yard
     xa_rich_d       the noble's haveli: four two-storey ranges round a closed court (the chowk) on a dressed plinth, the
                     street front a gate iwan between two gilt-capped jharokhas under the twig band, arcades round the court,
                     a pool and potted trees in it, chhatris on the roof's corners, a gilt pavilion over the gate. Electric;
                     v 0 white, v 1 ochre and tiled, v 2 the court a four-square garden and the pavilion tiled
     xa_lhakhang     the village temple (between the Wayside shrine and the Temple): a white hall on a plinth with the red
                     sanctum and its gilt roof on top, a portico of painted columns, drums down its sides, two chortens at the
                     stair foot, the tall prayer flag; v 1 ochre and domed, v 2 a walled forecourt with its gate
     xa_stupa        the great chorten: a stepped white throne on a paved kora terrace, the bell-shaped body, the harmika with
                     the sun and moon, thirteen gilt rings and the parasol; prayer drums round the base (v 0), four niches with
                     gilt images and a gilt collar (v 1), a terrace raised 1.4 m with a stair on every side (v 2)
     xa_wheel_house  the prayer-wheel house: the great wheel (a red drum banded in gold on its axle) in an open pavilion under a
                     gilt hip (v 0), a closed white chapel with drums on its flanks (v 1), a gallery of ten drums against a
                     wall under a shed roof (v 2)
   Real sizes: doors 1.9 m (poor) to 2.4 m, storeys 2.6-3.6 m, people 1.75 m. Seeds 35001-35059. Everything is registered as
   the kit's other defs are (VERN.place puts the def's record in REG, vnReg its volumes; the sheet's 91t hands REG to core/tags). */

/* ---------------------------------------------------------------- the one-room house: 10 x 10, the room at the back */
function buildXaPoorD(G,o){reseed(35001+(o.v|0));const V=xV(o)%3,W=5,D=4.4,F=.35,H=2.6,Z=-1.2,ZF=Z+D/2;
 const earth=xC(xPick(XPAL.earth)).multiplyScalar(rr(.9,1.05)),rub=xC(xPick(XPAL.rubble)),aged=xC(xPick(XPAL.aged)),trim=xC(xPick([XPAL.blue,XPAL.red,XPAL.white]));
 vnReg('One-room house (poor)',0,Z,3.4,F+H+1.4);vnReg('One-room house — yard',0,2.8,3.2,1.2);
 vB('xRubB',0,0,Z,W+.4,F,D+.4,0,rub);
 const k=xnWall(0,F,Z,W,H,D,0,V===1?rub:earth,V===1?'stone':'earth');
 /* the door (1.9 m) and a small window on the front; one on the east side */
 vnDoor(-1.1,F,ZF,0,.9,1.9,'vWood',aged,aged,true);xnTibWin(1.3,F+.95,ZF-.05,0,.6,.7,'shut',trim,{noVal:true});
 xnTibWin(W/2-.1,F+1.05,Z-.4,Math.PI/2,.5,.6,'shut',trim,{noVal:true});
 /* the flat roof: fodder along its back parapet, a clay smoke pot over the hearth */
 const top=xnFlatRoof(0,F+H,Z,W*k,D*k,0,V===1?rub:earth,{parapet:.45,corner:V===2?'flag':null});
 xnFodder(0,top-.45+.05,Z-D*k/2+.3,W*k-1.2,0);vPst('vClayPot',1.2,top-.45,Z-.6,.16,.5,xC(0x9a5a38));
 /* the yard: low rubble walls with brushwood on them, the gap of its gate at the door; jars, a woodpile */
 const YZ=4.4,YX=2.7;for(const s of[-1,1]){vB('xRubB',s*YX,0,(ZF+YZ)/2,.45,.9,YZ-ZF,0,rub);xnFodder(s*YX,.9,(ZF+YZ)/2,YZ-ZF,Math.PI/2);}
 vB('xRubB',-2.2,0,YZ,1.0+.45,.9,.45,0,rub);vB('xRubB',1.1,0,YZ,3.2+.45,.9,.45,0,rub);   /* the gap of the gate, 1.2 m, before the door */
 for(let j=0;j<3;j++)vPst('vClayPot',1.1+j*.45,0,ZF+.5,.17,.55,xC(xPick([0x9a5a38,0x8a4a30,0xa86a44])));
 kput('vThatchB',[-1.9,.35,ZF+.6],null,[1.0,.7,.7],xC(xPick(VPAL.thatch)));
 if(V===0)xnYak(1.1,3.1,.4);
 else if(V===1){/* the lean-to byre on the east, its rubble wall and a shed roof of earth on poles */
  vB('xRubB',W/2+1.25,0,Z,.4,1.7,D,0,rub);vB('xRubB',W/2+.65,0,Z-D/2+.2,1.2,1.7,.4,0,rub);
  vnShedRoof(W/2+.75,1.75,Z,D+.2,1.7,.4,Math.PI/2,'xEarthB',earth,.2,.2);kput('vThatchB',[W/2+.75,.35,Z+.4],null,[.9,.7,1.4],xC(xPick(VPAL.thatch)));}
 else{/* a ladder to the roof, and a cloth shelter on poles over its front half */
  vnLadder(-W/2-.45,F,Z+.6,-Math.PI/2,H+.4,aged);
  for(const sx of[-1,1])for(const sz of[0,1])vPst('vPost',sx*1.6,top-.45,Z+.2+sz*1.6,.045,1.9-sz*.2,aged);
  kput('vClothB',[0,top+1.38,Z+1.0],qEuler(.12,0,0),[3.6,.05,2.0],xC(xPick(XPAL.cloth)));}
 vPst('vPost',3.6,0,ZF+1.3,.05,3.3,aged);xnPennants([W*k/2-.2,top+.1,Z+D*k/2-.2],[3.6,3.25,ZF+1.3],7);
 xnFolk(-.6,0,2.8,1,.8);}

/* ---------------------------------------------------------------- the roof-court house: 16 x 16 */
function buildXaMidD(G,o){reseed(35011+(o.v|0));const V=xV(o)%3,W=10,D=9,P=.4,H1=3.1,H2=2.9,Z=-1.2;
 const body=xC(xPick(V===1?XPAL.ochre:XPAL.wash)),trim=xC(xPick(XPAL.trim)),trim2=xC(xPick(XPAL.trim)),tim=xC(xPick(XPAL.timber)),stone=xC(xPick(XPAL.stone)),rub=xC(xPick(XPAL.rubble));
 vnReg('Roof-court house (middle)',0,Z,6.6,P+H1+H2+2.4);vnReg('Roof-court house — kitchen yard',-6.4,Z,2.4,2.2);
 xnWall(0,0,Z,W+.4,P,D+.4,0,stone,'dressed');
 /* the ground storey, the full house: its door up two steps, painted windows */
 const k1=xnWall(0,P,Z,W,H1,D,0,body,'wash'),ZF=Z+D/2,TW=W*k1,TD=D*k1;
 vnDoor(-1.5,P,ZF,0,1.1,2.15,'vWood',tim,xC(xPick(XPAL.dark)),false);kput('xValance',[-1.5,P+2.2,ZF+.28],null,[1.9,.45,1],xC(xPick(XPAL.cloth)));
 xnFlight(-1.5,0,ZF+.7,0,1.6,P,'vStone',stone);
 for(const u of[1.4,3.4])xnTibWin(u,P+1.0,ZF-.05,0,.8,1.1,'glass',trim,{shutters:true});
 for(const z of[-2.4,1.2])for(const s of[-1,1])xnTibWin(s*(W/2-.1),P+1.0,Z+z,s*Math.PI/2,.75,1.0,'glass',trim);
 /* the roof court: the slab over the ground storey with its parapet; the upper storey on its back half */
 const y1=P+H1,ct=xnFlatRoof(0,y1,Z,TW,TD,0,body,{eave:true,eaveC:tim,parapet:.9,corner:'pinnacle'}),yd=y1+.35;
 const UD=4.4,UW=TW-.8,UZ=Z-TD/2+UD/2+.25,k2=xnWall(0,yd,UZ,UW,H2,UD,0,body,'wash'),UF=UZ+UD/2;
 vnDoor(-UW/2+1.2,yd,UF,0,.95,2.05,'vWood',tim,tim,false);
 if(V===2)xnJharokha(1,yd+.6,UF,0,2.6,2.0,stone,{dome:'W',jaliC:xC(XPAL.white)});
 else xyRabsel(1,yd,UF,0,4.4,2.5,.55,tim,trim2);
 for(const u of[-2.6,0,2.6])xnTibWin(u,yd+1.0,UZ-UD/2+.05,Math.PI,.75,1.0,'glass',trim,{noVal:true});
 for(const s of[-1,1])xnTibWin(s*(UW/2-.1),yd+1.0,UZ,s*Math.PI/2,.7,.95,'glass',trim2);
 const ut=xnFlatRoof(0,yd+H2,UZ,UW*k2,UD*k2,0,body,{eave:true,eaveC:tim,parapet:.6,corner:V===1?'flag':'pinnacle'});
 /* the court's life: pots of herbs on the parapet, a drying rack, a bench; v 1 the juniper burner (a white stove on the parapet) */
 for(let j=0;j<4;j++)vPst('vClayPot',-TW/2+1+j*.55,yd,ZF-.9,.18,.45,xC(0x9a5a38));
 vnDryingRack(1.6,yd,ZF-1.6,0,3);vB('vWood',3.2,yd+.4,UF+1.4,.5,.1,1.8,0,tim);
 if(V===1){vB('xWashB',TW/2-.6,yd,ZF-.9,.8,1.2,.8,0,xC(XPAL.white));vPst('vClayPot',TW/2-.6,yd+1.2,ZF-.9,.2,.35,xC(0x8a4a30));}
 /* the stair up the east side from the street to the court: solid steps rising toward the front */
 xnFlight(W/2+.8,0,Z-D/2+.6,Math.PI,1.1,yd,'vStone',stone);
 /* the kitchen yard on the west: a rubble wall with a door, the bread oven, a woodpile, the water jars */
 const KX=-W/2-.2,KW=2.8,KZ=ZF-.2;vB('xRubB',KX-KW,0,Z,.45,2.0,D,0,rub);vB('xRubB',KX-KW/2,0,Z-D/2+.2,KW,2.0,.45,0,rub);
 vB('xRubB',KX-KW+.85,0,KZ,1.7,2.0,.45,0,rub);vB('xRubB',KX+.05,0,KZ,.3,2.0,.45,0,rub);vB('xRubB',KX-.58,1.88,KZ,1.0,.12,.45,0,rub);
 vnDoor(KX-.58,0,KZ+.225,0,.95,1.85,'vWood',tim,tim,true);
 vB('vStone',KX-1.4,0,Z-2.2,1.6,.5,1.6,0,stone);kput('xDomeW',[KX-1.4,.5,Z-2.2],null,[.7,.9,.7],xC(xPick(XPAL.earth)));
 kput('vThatchB',[KX-1.4,.35,Z+.8],null,[1.4,.7,.8],xC(xPick(VPAL.thatch)));for(let j=0;j<2;j++)vPst('vClayPot',KX-.7,0,Z+2.4+j*.5,.2,.6,xC(0x9a5a38));
 if(V===2)xnTree(KX-1.4,Z+3.4,4.2);
 xnPennants([-UW*k2/2+.2,ut+.1,UF-.2],[TW/2-.2,ct+.1,ZF-.2],9);
 vnFolk(0,ZF+2.6,2,1.5);xnFolk(-1,yd,ZF-2.2,2,1);}

/* ---------------------------------------------------------------- the noble's haveli: 30 x 30, the court in the middle */
/* the ranges are curtain blocks (xWallW, xWallE: battered across their depth only, so the four meet without gaps); the front
   and back run the whole 24 m, the side ranges between them, their ends buried in the front's and the back's court faces */
function buildXaRichD(G,o){reseed(35021+(o.v|0));const V=xV(o)%3,S=24,R=6,P=.9,HS=[3.7,3.4],H=HS[0]+HS[1],lit=xLit()?'lit':'glass',LEAN=R*.1;
 const body=xC(xPick(V===1?XPAL.ochre:XPAL.wash)),trim=xC(xPick(XPAL.trim)),tim=xC(xPick(XPAL.dark)),stone=xC(xPick(XPAL.stone)),gold=xC(xPick(XPAL.gold)),tile=xC(xPick(XPAL.tile));
 const item=V===1?'xWallE':'xWallW',half=S/2,inner=half-R,mid=half-R/2;
 vnReg('Haveli (rich)',0,0,13,P+H+5);vnReg('Haveli — court',0,0,5.5,P+1);
 xnWall(0,0,0,S+.6,P,S+.6,0,stone,'dressed');vB('vStone',0,P-.14,0,S+.9,.14,S+.9,0,stone.clone().multiplyScalar(1.08));
 for(const s of[-1,1])kput(item,[0,P,s*mid],null,[S,H,R],body);
 for(const s of[-1,1])kput(item,[s*mid,P,0],qEuler(0,Math.PI/2,0),[S-2*R+2*LEAN-.02,H,R],body);
 /* a face's distance from the centre at height y: the outer faces lean in, the court's lean out (toward the court's middle) */
 const outF=y=>half-LEAN*(y-P)/H,inF=y=>inner+LEAN*(y-P)/H,yF=P+HS[0];
  /* the street front: the gate iwan, the jharokhas either side on the upper storey, barred windows below */
 xnIwan(0,P,outF(P)-.4,0,5.2,6.2,1.0,body,{guldasta:true});xnFlight(0,0,half+.6+1.7,0,4,P,'vStone',stone);
 for(const s of[-1,1]){xnJharokha(s*6.6,yF+.5,outF(yF+.5),0,2.4,2.2,stone,{dome:V===1?'T':'G',jaliC:xC(XPAL.white)});
  for(const u of[4.1,9.6])xnTibWin(s*u,P+1.2,outF(P+1.2)-.02,0,.8,1.1,'shut',trim,{shutters:true,noVal:true});
  for(const u of[3.6,9.8])xnTibWin(s*u,yF+1.0,outF(yF+1)-.02,0,.85,1.3,lit,trim);}
 /* the other three outer faces: windows on both storeys; a postern at the back */
 for(const f of[[Math.PI/2,1],[-Math.PI/2,-1],[Math.PI,0]])for(const u of[-8,-3,3,8]){const y0=P+1.2,y1=yF+1.0;
  for(const [yy,w,h,kind] of[[y0,.75,1.0,'shut'],[y1,.85,1.3,lit]]){const r=outF(yy)-.02,p=f[1]?[f[1]*r,u]:[u,-r];xnTibWin(p[0],yy,p[1],f[0],w,h,kind,trim,{noVal:kind==='shut'});}}
 vnDoor(0,P,-outF(P),Math.PI,1.2,2.3,'vWood',tim,tim,false);
 /* the court: arcades round its four faces below, windows above; a pool with a bowl fountain, or (v 2) the four-square garden */
 for(const f of[[0,1,Math.PI],[0,-1,0],[1,0,-Math.PI/2],[-1,0,Math.PI/2]]){const L=f[0]?2*inner-1.2:2*inner+.4,r=inF(P);
  xnArcade(f[0]*r,P,f[1]*r,f[2],L,3.0,f[0]?4:5,'xArchS',stone,.5,{open:false});
  for(const u of[-3.6,-1.2,1.2,3.6]){const rr2=inF(yF+1)+.02,p=f[0]?[f[0]*rr2,u]:[u,f[1]*rr2];xnTibWin(p[0],yF+1.0,p[1],f[2],.8,1.2,lit,trim,{noVal:true});}}
 const CW=2*inner-1.2;xnPave(0,0,CW,CW,0,stone,2,P);
 if(V===2){/* the four-square: two rills crossing at a fountain, four beds each with its hedge, its flowers and a potted tree */
  const yb=P+.03,hw=CW/2-.3;xnChannel([-hw,0],[hw,0],.7,stone,yb);xnChannel([0,-hw],[0,hw],.7,stone,yb);xnFountain(0,yb,0,1.1,stone);
  for(const sx of[-1,1])for(const sz of[-1,1]){const cx=sx*hw/2+sx*.3,cz=sz*hw/2+sz*.3,bw=hw-1.4;vB('xEarthB',cx,yb,cz,bw,.12,bw,0,xC(0x5a4a34));
   vB('xHedgeB',cx,yb,cz+sz*(bw/2-.15),bw,.45,.3,0,xC(XGP.hedge));vB('xHedgeB',cx+sx*(bw/2-.15),yb,cz,.3,.45,bw,0,xC(XGP.hedge));
   for(let k=0;k<6;k++){const px=cx+rr(-bw*.35,bw*.35),pz=cz+rr(-bw*.35,bw*.35);kput('xLeaf',[px,yb+.24,pz],null,[.3,.24,.3],xC(0x3f7a34));vBall('xPaintBall',px,yb+.4,pz,.08,xC(xPick([0xd04a4a,0xe8a0c0,0xf0e060])));}
   xyPotTree(cx-sx*.6,yb+.12,cz-sz*.6,2.8,'olive',1.2);}}
 else{xnPool(0,P,0,3.8,3.8,0,stone);xnXPBowl(0,P+.1,0,xC(XPAL.white));
  for(const sx of[-1,1])for(const sz of[-1,1])xyPotTree(sx*3.9,P,sz*3.9,3.2,'olive',1.4);}
 /* the roof: the street range's slab with the twig band and gold; the others plain; chhatris on the outer corners */
 const yr=P+H,tw=R-2*LEAN;
 const ft=xnFlatRoof(0,yr,mid,S,tw,0,body,{band:true,gold:true,parapet:.7,corner:'gold'});
 xnFlatRoof(0,yr,-mid,S,tw,0,body,{band:xC(xPick(XPAL.maroon)),parapet:.7,corner:'pinnacle'});
 for(const s of[-1,1]){const L=2*(inner+LEAN)-.26;vB('xWashB',s*mid,yr,0,tw+.24,.3,L,0,body);vB('xEarthB',s*mid,yr+.3,0,tw-.5,.05,L,0,xC(0x9a8462));
  for(const e of[-1,1])vB('xWashB',s*mid+e*(tw/2-.03),yr+.3,0,.3,.7,L,0,body);}
 const yd=yr+.35;for(const sx of[-1,1])for(const sz of[-1,1])xnChhatri(sx*(half-LEAN-1.2),yd,sz*(half-LEAN-1.2),.8,2.4,stone,V===1?tile:null,6);
 xnPavilion(0,yd,mid-.2,4.2,3,2.8,0,V===2?{c:xC(XPAL.red),tileC:tile,noStair:true}:{gilt:true,rise:1.3,over:.8,noStair:true});
 for(const s of[-1,1])xnFlagpole(s*3.4,yd,-mid,3.4,xC(XPAL.saffron));
 if(xLit())for(const s of[-1,1])vnLampPost(s*3.6,0,half+2.4,3.2);
 vnFolk(0,half+3,3,2.5);xnFolk(0,P,2.4,3,2);}
/* a terracotta pot with a tree of the Vale in it (xaPlant: its crown fitted to r), else the kit's leaf balls */
function xyPotTree(x,y,z,h,kind,r){xnXPPot(x,y,z,.42,XGP.terracotta,false);const y1=y+.59;
 const got=typeof xaPlant==='function'&&xaPlant(kind,x,y1,z,h,{r});if(got)return;
 vPst('vPostB',x,y1,z,.07,h*.45,xC(0x5a4632));for(let i=0;i<4;i++)kput('xLeaf',[x+rr(-.35,.35),y1+h*.6+rr(-.2,.3),z+rr(-.35,.35)],qEuler(rng(),rng(),0),[r*.55,r*.5,r*.55],xC(xPick(XPAL.leaf)).multiplyScalar(rr(.85,1.05)));}

/* the rabsel: a timber window bay standing on a floor at y against a face (x,z ON the face, ry outward), w along it, h high,
   d proud: a sill beam, the bay's timber body, a row of glazed lights across its front and one on each return, the head beam
   and a valance (the kit's cumba hangs on struts, so it is for a storey over a street, not one over a roof court) */
function xyRabsel(x,y,z,ry,w,h,d,tim,winC){const P=(u,v)=>loc(x,z,u,v,ry),c=P(0,d/2-.02);
 vB('vWood',c[0],y,c[1],w+.2,.3,d+.06,ry,tim);vB('vWood',c[0],y+.3,c[1],w,h-.5,d,ry,tim.clone().multiplyScalar(.85));vB('vWood',c[0],y+h-.2,c[1],w+.3,.2,d+.16,ry,tim);
 const n=Math.max(2,Math.round(w/1.1)),ww=w/n-.3;for(let i=0;i<n;i++){const f=P(-w/2+w*(i+.5)/n,d-.02);vnWin(f[0],y+.75,f[1],ry,ww,1.2,'glass','xPaint',winC,false);}
 for(const s of[-1,1]){const f=P(s*w/2,d/2-.02);vnWin(f[0],y+.75,f[1],ry+s*Math.PI/2,Math.min(.4,d*.6),1.2,'glass','xPaint',winC,false);}
 const v=P(0,d+.1);kput('xValance',[v[0],y+h-.45,v[1]],qEuler(0,ry,0),[w-.1,.4,1],xC(xPick(XPAL.cloth)));}

/* ---------------------------------------------------------------- the village temple: 20 x 22 */
function buildXaLhakhang(G,o){reseed(35031+(o.v|0));const V=xV(o)%3,W=10,D=8,P=.8,SZ=-2.6;
 const stone=xC(xPick(XPAL.stone)),wash=xC(xPick(XPAL.wash)),red=xC(xPick(V===1?XPAL.ochre:XPAL.redwall)),timD=xC(0x5a4632);
 vnReg('Village temple',0,SZ,6.5,P+4+2.8+4.5);
 xnWall(0,0,SZ+1.8,W+1.4,P,D+4.2,0,stone,'dressed');
 const K=xnXDSanctum(0,SZ,W,D,[4.0],6,5,2.8,{y:P,wash,red,doorGap:2.4,crown:V===1?'dome':null});
 const zf=SZ+D/2;xnPortico(0,P,zf,0,5,2.0,3.6,wash,{band:true,valC:xC(XPAL.saffron)});
 vnDoor(0,P,zf+.02,0,1.6,2.5,'xPaint',xC(XPAL.red),xC(xPick(XPAL.dark)),false);xnRoundel(0,P+3.0,zf+.02,0,.7);
 for(const s of[-1,1])xnMural('xMosA',s*1.9,P+.6,zf+.02,0,1.0,1.7);
 const pf=SZ+1.8+(D+4.2)/2;xnFlight(0,0,pf+1.7,0,3.6,P,'vStone',stone);
 /* drums down both flanks, two chortens at the stair foot, the tall prayer flag, flags from the gilt roof */
 for(const s of[-1,1])xnXDDrums(s*(W/2+.02),P,SZ,s*Math.PI/2,D-2,4);
 for(const s of[-1,1])xnShrine(s*3.6,0,pf+2.6,.8);
 xnFlagpole(-7.4,0,pf+1.4,7.5,xC(XPAL.white));vPst('vPost',7.4,0,pf+1.4,.06,3.4,timD);
 xwFlags([0,K.top-.1,SZ],[-7.4,7.3,pf+1.4],11);xwFlags([0,K.top-.1,SZ],[7.4,3.3,pf+1.4],11);
 if(V===2){/* the forecourt wall and its gate: a white wall with a tiled coping, the gate's piers and little roof */
  const FZ=9.2,FX=8.6,cope=xC(xPick(XPAL.tile));
  for(const s of[-1,1]){vB('xWashB',s*FX,0,(SZ+FZ)/2,.5,1.8,FZ-SZ,0,wash);vB('xTilesB',s*FX,1.8,(SZ+FZ)/2,.8,.18,FZ-SZ+.3,0,cope);
   vB('xWashB',s*(FX+1.6)/2,0,FZ,FX-1.6,1.8,.5,0,wash);vB('xTilesB',s*(FX+1.6)/2,1.8,FZ,FX-1.3,.18,.8,0,cope);
   vB('xWashB',s*1.55,0,FZ,.8,2.9,.9,0,wash);}
  vnGableRoof(0,2.9,FZ,4.2,1.6,.6,0,'xTilesB',cope,.3,'vGableSt',stone);}
 if(xLit())for(const s of[-1,1])vnLampPost(s*2.6,0,pf+1.2,3.0);
 vnFolk(0,pf+3.4,3,2.5);}

/* ---------------------------------------------------------------- the great chorten: 16 x 16 */
function buildXaStupa(G,o){reseed(35041+(o.v|0));const V=xV(o)%3,T=V===2?1.4:.6,wash=xC(xPick(XPAL.wash)),stone=xC(xPick(XPAL.stone)),gold=xC(xPick(XPAL.gold)),timD=xC(0x5a4632);
 vnReg('Great chorten',0,0,5,T+12);
 /* the kora terrace: paved, a stair on the front (v 2: raised, a stair on every side) */
 const TS=V===2?10.4:12.4;if(V===2)xnWall(0,0,0,TS,T,TS,0,stone,'dressed');else vB('vStone',0,0,0,TS,T,TS,0,stone);
 xnPave(0,0,V===2?TS*.96-.4:TS-.4,V===2?TS*.96-.4:TS-.4,0,stone,2.1,T);
 const fl=Math.max(2,Math.round(T/.17))*.34;
 for(const a of(V===2?[0,Math.PI/2,Math.PI,-Math.PI/2]:[0])){const p=loc(0,0,0,TS/2+fl,a);xnFlight(p[0],0,p[1],a,2.4,T,'vStone',stone);}
 /* the throne: four white steps, the first with the red frieze and roundels */
 let y=T;const tiers=[[8.0,1.2],[6.8,.6],[5.9,.5],[5.1,.45]];
 tiers.forEach((t,i)=>{vB('xWashB',0,y,0,t[0],t[1],t[0],0,wash);vB('xPaint',0,y+t[1]-.05,0,t[0]+.12,.1,t[0]+.12,0,xC(XPAL.white));
  if(i===0){vB('xBandB',0,y+.75,0,t[0]+.08,.3,t[0]+.08,0,xC(xPick(XPAL.maroon)));for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(0,0,0,t[0]/2,a);xnRoundel(p[0],y+.9,p[1],a,.34);}}
  y+=t[1];});
 /* v 1: a gilt niche with its image on each face of the first step */
 if(V===1)for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(0,0,0,4.02,a),q=loc(0,0,0,4.06,a);kput('xArcDark',[p[0],T+.12,p[1]],qEuler(0,a,0),[.7,.62,.06]);kput('xDiscG',[q[0],T+.42,q[1]],qEuler(0,a,0).multiply(qEuler(Math.PI/2,0,0)),[.16,.03,.16],gold);}
 /* the body: a drum, the bell, a gilt collar (v 1), the harmika with the sun and moon on each face */
 kput('xDrumW',[0,y,0],null,[2.5,.5,2.5],wash);y+=.5;kput('xDomeW',[0,y,0],null,[2.3,3.0,2.3],wash);
 if(V===1)vPst('xColG',0,y+.02,0,2.6,.24,gold);
 y+=2.75;vB('xPaint',0,y-.1,0,1.5,.2,1.5,0,xC(XPAL.saffron));vB('xWashB',0,y+.1,0,1.4,1.0,1.4,0,wash);
 for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(0,0,0,.71,a);xnRoundel(p[0],y+.6,p[1],a,.6);}
 vB('xPaint',0,y+1.1,0,1.7,.18,1.7,0,xC(XPAL.red));y+=1.28;
 /* the thirteen gilt rings, the parasol, the sun and moon finial */
 for(let k=0;k<13;k++)vPst('xColG',0,y+k*.24,0,.62-k*.03,.2,gold);
 y+=13*.24;kput('xDiscG',[0,y+.05,0],null,[.85,.1,.85],gold);vPst('xColG',0,y+.1,0,.05,.6,gold);vBall('xGold',0,y+.75,0,.18,gold);kput('xConeG',[0,y+.9,0],null,[.07,.55,.07],gold);
 /* prayer drums round the base (v 0), the butter-lamp ledge in front, four poles with the flags to the spire */
 if(V===0)for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(0,0,0,5.05,a);xnXDDrums(p[0],T,p[1],a,5.6,5);}
 const lz=V===0?6.0:4.9;vB('vStone',0,T,lz,2.0,.5,.45,0,stone);
 for(let k=0;k<6;k++){const u=-.7+k*.28;kput('xDiscG',[u,T+.525,lz],null,[.07,.05,.07],gold);vBall('vEmber',u,T+.6,lz,.03,null,.05);}
 const pc=TS/2-.5;for(const sx of[-1,1])for(const sz of[-1,1]){vPst('vPost',sx*pc,T,sz*pc,.06,3.4,timD);xwFlags([0,y-1.2,0],[sx*pc,T+3.35,sz*pc],12);}
 xnFolk(0,T,TS/2-1.2,3,2.5);}

/* ---------------------------------------------------------------- the prayer-wheel house: 8 x 8 */
/* the great wheel: a red drum r, h high, banded in gold and turquoise, on its axle, standing on a stone ring at y */
function xyWheel(x,y,z,r,h){const red=xC(XPAL.red),gold=xC(xPick(XPAL.gold));vPst('xColS',x,y,z,r+.15,.25,xC(xPick(XPAL.stone)));
 vPst('vPost',x,y+.25,z,.06,h+.7,xC(0x5a4632));vPst('xCol',x,y+.35,z,r,h,red);
 for(const t of[0,.48,.96])vPst('xColG',x,y+.33+h*t,z,r+.03,h*.06,gold);vPst('xCol',x,y+.35+h*.22,z,r+.015,h*.14,xC(XPAL.turquoise));vPst('xCol',x,y+.35+h*.7,z,r+.015,h*.14,xC(XPAL.turquoise));}
function buildXaWheelHouse(G,o){reseed(35051+(o.v|0));const V=xV(o)%3,wash=xC(xPick(XPAL.wash)),stone=xC(xPick(XPAL.stone)),gold=xC(xPick(XPAL.gold)),tim=xC(xPick(XPAL.dark)),red=xC(XPAL.red);
 vnReg('Prayer-wheel house',0,0,3.2,6);
 if(V===0){/* the open pavilion: four painted columns, a frame, the gilt hip; the wheel inside */
  vB('vStone',0,0,0,5.6,.4,5.6,0,stone);vB('vStone',0,.4,0,5.2,.06,5.2,0,stone.clone().multiplyScalar(1.1));
  for(const sx of[-1,1])for(const sz of[-1,1])xnCol(sx*2.2,.46,sz*2.2,3.0,.17,0,red);
  vB('vWood',0,3.3,0,5.0,.24,5.0,0,red);xnEave(0,3.0,0,4.6,4.6,0,tim,.45);vnHipRoof('xHipG',0,3.95,0,4.4,4.4,1.5,0,gold,.55);
  vBall('xGold',0,5.5,0,.2,gold);kput('xConeG',[0,5.6,0],null,[.07,.6,.07],gold);
  xyWheel(0,.46,0,.85,2.1);for(const s of[-1,1])vB('vStone',s*2.25,.46,0,.35,.45,2.6,0,stone);}
 else if(V===1){/* the closed chapel: white walls, the twig band, a gilt roof; drums on its flanks, the wheel behind the door */
  vB('vStone',0,0,0,5.4,.4,5.4,0,stone);const k=xnWall(0,.4,0,4.6,3.2,4.6,0,wash,'wash');
  const t=xnFlatRoof(0,3.6,0,4.6*k,4.6*k,0,wash,{band:true,gold:true,parapet:.45,corner:'gold'});
  vnHipRoof('xHipG',0,t+.05,0,2.4,2.4,1.0,0,gold,.4);vBall('xGold',0,t+1.15,0,.16,gold);
  vnDoor(0,.4,2.3,0,1.1,2.1,'xPaint',red,tim,false);xnRoundel(0,2.95,2.3,0,.5);
  for(const s of[-1,1]){xnXDDrums(s*2.32,.4,0,s*Math.PI/2,3.4,4);xnTibWin(s*1.5,1.5,2.28,0,.55,.8,'glass',xC(xPick(XPAL.trim)),{noVal:true});}}
 else{/* the drum gallery: a white back wall, ten drums before it, the shed roof on posts, small chortens at its ends */
  vB('vStone',0,0,-.6,7.2,.3,3.2,0,stone);xnWall(0,.3,-1.7,7,2.8,.9,0,wash,'wash');
  xnXDDrums(0,.3,-1.25,0,6.4,10);for(const x of[-3.2,0,3.2])vPst('vPost',x,.3,.7,.09,2.4,red);
  vB('vWood',0,2.7,.7,7.0,.2,.22,0,red);vnShedRoof(0,2.65,-.5,7.4,2.6,.5,0,'xTilesB',xC(xPick(XPAL.tile)),.3,.14);
  for(const s of[-1,1])xnShrine(s*3.1,0,2.6,.45);}
 xnFolk(0,0,3.2,1,.8);}

const XTAG_XY_SAC={type:['religious'],wealth:'civic',lit:false};
XA.def({key:'xa_poor_d',name:'One-room house',family:'Housing — poor',tags:XTAG_DW('poor'),w:10,d:10,h:5.5,fw:6,fd:5.4,nv:3,build:buildXaPoorD});
XA.def({key:'xa_mid_d',name:'Roof-court house',family:'Housing — middle',tags:XTAG_DW('middle'),w:18,d:16,h:10.5,fw:11,fd:10,nv:3,build:buildXaMidD});
XA.def({key:'xa_rich_d',name:'Haveli',family:'Housing — rich',tags:XTAG_DW('rich'),w:30,d:32,h:15,fw:25,fd:25,nv:3,build:buildXaRichD});
XA.def({key:'xa_lhakhang',name:'Village temple',family:'Sacred',tags:Object.assign({},XTAG_XY_SAC,{lit:true}),w:20,d:22,h:13,fw:12,fd:13,nv:3,build:buildXaLhakhang});
XA.def({key:'xa_stupa',name:'Great chorten',family:'Sacred',tags:XTAG_XY_SAC,w:16,d:16,h:14,fw:13,fd:13,nv:3,build:buildXaStupa});
XA.def({key:'xa_wheel_house',name:'Prayer-wheel house',family:'Sacred',tags:XTAG_XY_SAC,w:8,d:8,h:6,fw:6,fd:6,nv:3,build:buildXaWheelHouse});
