// prefix: sth
// ================================================================= THE TOOLKIT: straight walls with real door gaps, leaves and covers, the
// sack and slab faces, jars and sacks that hold what they say, the band's dress (PLAN.md sections 6 and 8)
// Bearings: a piece's plan faces +z (b = 0 is the front). Every doorway is a gap cut in its wall with a leaf standing in it (svLeaf:
// a hide, a canvas flap, cart planks, a plank door or a trash-rack grille with a hide behind; never a black void); every vent is a
// flap, a shutter or a grille over solid wall.
/* the doors this page cut for planned rooms (kits/interiors API.md section 7: the harness's doors-cut assert reads it) */
function sthCut(planned,cut,first){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K['salt-thirsters']||(K['salt-thirsters']={planned:0,cut:0,uncut:0,first:[]});
 T.planned+=planned;T.cut+=cut;T.uncut+=planned-cut;if(first&&T.first.length<12)T.first.push(first);}
/* the cut-away: a floor slab or the culvert's shell stays whole (CUTC's flag off while it draws); the cut starts at the floor */
function sthNoCut(fn){const keep=CUTC;CUTC=[keep[0],keep[1],keep[2],0];try{fn();}finally{CUTC=keep;}}
function sthCutFloor(y){CUTC=[CUTC[0],CUTC[1],CUTC[2]+y,CUTC[3]];}
/* a wall's material key and colour from its part (88p STHMOD.PARTS[..].mk) and the house's mud */
function sthWallOf(part,S){const mk=part&&part.mk||'mud';
 if(mk==='slab')return['slab',P('slab')];if(mk==='rubble')return['rubble',P('rubble')];if(mk==='kershef')return['kershef',P('kershef')];
 if(mk==='sack')return['sack',P(S&&S.site==='solta'?'sackSalt':'sack')];if(mk==='canvas')return['sack',P('sack')];
 return['mud',P(S&&S.mud||'silt')];}
/* a straight wall from (x0, z0) to (x1, z1) (axis-aligned), thickness t, from y0 to y0 + h, its face toward the outside n (+1/-1 on
   the other axis); gaps [{at (distance from the start), w, h}] are cut to their height (the wall above a gap is drawn as a lintel) */
function sthWall(mk,col,x0,z0,x1,z1,t,y0,h,gaps){const alongX=Math.abs(x1-x0)>=Math.abs(z1-z0),L=alongX?Math.abs(x1-x0):Math.abs(z1-z0);if(L<.02||h<.02)return;
 const sx=x1>=x0?1:-1,sz=z1>=z0?1:-1;
 const seg=(a,b,ya,yh)=>{if(b-a<.02||yh<.02)return;const m=(a+b)/2;
  if(alongX)box(mk,x0+sx*m,ya,z0,b-a,yh,t,col);else box(mk,x0,ya,z0+sz*m,t,yh,b-a,col);};
 const G=(gaps||[]).map(g=>({a:Math.max(0,g.at-g.w/2),b:Math.min(L,g.at+g.w/2),h:g.h})).sort((p,q)=>p.a-q.a);
 let s=0;for(const g of G){seg(s,g.a,y0,h);if(g.h<h-.02)seg(g.a,g.b,y0+g.h,h-g.h);s=g.b;}seg(s,L,y0,h);}
/* the faces that make a wall read as what it is: sack bulges in courses, slab joints and rust, kershef block courses */
function sthWallFace(kind,x0,z0,x1,z1,t,y0,h,out,gaps){const alongX=Math.abs(x1-x0)>=Math.abs(z1-z0),L=alongX?Math.abs(x1-x0):Math.abs(z1-z0);
 const sx=x1>=x0?1:-1,sz=z1>=z0?1:-1,G=gaps||[];const inGap=(a,y)=>G.some(g=>a>g.at-g.w/2-.15&&a<g.at+g.w/2+.15&&y<g.h+.1);
 const at=(a,y,fn)=>{const x=alongX?x0+sx*a:x0+out*(t/2+.01),z=alongX?z0+out*(t/2+.01):z0+sz*a;W(x,y,z,alongX?(out>0?0:PI):(out>0?PI/2:-PI/2),fn);};
 if(kind==='sack'){const cw=.62,ch=.3;for(let r=0;r*ch<h-.1;r++){const off=r%2?cw/2:0;for(let a=off+cw/2;a<L-.15;a+=cw){const y=y0+r*ch+ch/2;if(inGap(a,y))continue;
   at(a,y,()=>ellip('sack',0,0,0,cw*.48,ch*.5,.07,P('sack'),0,6));}}}
 else if(kind==='kershef'){const bw=.48,bh=.26;for(let r=1;r*bh<h-.05;r++){const y=y0+r*bh;if(G.length&&inGap(L/2,y)){}at(L/2,y,()=>box('salt',0,-.01,0,L-.04,.02,.012,P('salt')));}}
 else if(kind==='slab'){for(let a=1.2;a<L-.3;a+=1.2+((a*7|0)%3)*.2){if(inGap(a,1))continue;at(a,y0,()=>{box('slab',0,0,0,.04,h,.012,P('slabDark'));box('iron',.15,h*.4,0,.06,h*.35,.01,P('rust'));});}}}
/* a leaf in a doorway: hide, canvas, cart planks, a plank door, or the trash-rack grille with a hide behind it; never a void */
function sthLeaf(kind,x,y,z,b,w,h,o){o=o||{};
 if(kind==='grille'){   /* the trash-rack's iron as the leaf (a hide hangs inside it when it is shut: the leaf's own colour) */
  return svLeaf(x,y,z,b,w*.96,h*.98,{mk:'iron',col:P('iron'),t:.05,ajar:o.ajar==null?.2:o.ajar,locked:!!o.locked,name:o.name||'trash-rack grille',split:false});}
 const mk=kind==='hide'?'hide':kind==='canvas'?'canvas':'wood',col=kind==='hide'?P('hide'):kind==='canvas'?P('canvas'):P('plank');
 const D=svLeaf(x,y,z,b,w*.96,h*.98,{mk,col,t:kind==='hide'||kind==='canvas'?.03:.06,ajar:o.ajar==null?.35:o.ajar,locked:!!o.locked,
  name:o.name||(kind==='hide'?'hung hide':kind==='canvas'?'canvas flap':kind==='cart'?'cart-plank door':'plank door'),split:false});
 if(kind==='cart')W(x,y,z,b,()=>{for(const f of[.2,.78])box('wood',0,h*f,.04,w*.9,.08,.03,P('post'));});
 if(kind==='hide'||kind==='canvas')W(x,y,z,b,()=>cyl('post',-w*.55,h+.02,0,.035,.04,P('post'),5));
 return D;}
/* the frame round a doorway: poles for hide and canvas, a plank frame for cart and plank doors, slab jambs for the grille */
function sthJambs(kind,x,y,z,b,w,h,t){W(x,y,z,b,()=>{const jw=kind==='grille'?.22:.1;
 for(const s of[-1,1]){if(kind==='grille')box('slab',s*(w/2+jw/2),0,0,jw,h+.12,t+.06,P('slab'));else cyl('post',s*(w/2+.05),0,0,.05,h+.05,P('post'),6);}
 box(kind==='grille'?'slab':'post',0,h,0,w+jw*2+.04,.12,t+.04,P(kind==='grille'?'slab':'post'));});}
/* a covered vent over solid wall (flap, shutter, grille); 'none' draws nothing */
function sthVent(cover,x,y,z,b,w,h){if(!cover||cover==='none')return;W(x,y,z,b,()=>{
 box('post',0,-.04,.02,w+.12,.04,.05,P('post'));box('post',0,h,.02,w+.12,.04,.05,P('post'));
 if(cover==='flap'){box('sack',0,0,.05,w,h,.02,P('sack'));cyl('post',0,h-.06,.07,.025,.02,P('post'));}
 else if(cover==='grille'){box('sack',0,0,.03,w,h,.015,P('sack'));for(let i=0;i<5;i++)box('iron',-w/2+w*(i+.5)/5,0,.06,.025,h,.025,P('iron'));box('iron',0,h/2,.06,w,.025,.025,P('iron'));}
 else{box('wood',-w/4,0,.05,w/2-.01,h,.04,P('plank'));box('wood',w/4,0,.05,w/2-.01,h,.04,P('plank'));}});}
/* jars that hold what they say: n water jars (25 kg) or grain jars (40 kg) under a sack shade on poles */
function sthJars(good,n,x,z,ry){W(x,0,z,ry||0,()=>{const sp=.52,w=n*sp+.3;
 for(let i=0;i<n;i++){const px=-w/2+.3+i*sp;cyl('clay',px,0,0,good==='grain'?.26:.21,good==='grain'?.72:.62,P('clay'),10,good==='grain'?.18:.14);
  cyl('wood',px,good==='grain'?.72:.62,0,.13,.03,P('plank'),8);}
 if(good==='water'){for(const s of[-1,1])for(const t of[-1,1])cyl('post',s*w/2,0,t*.4,.035,1.5,P('post'),5);box('sack',0,1.5,0,w+.2,.02,1.0,P('sack'));}});}
/* the Train's salt sacks (50 kg) on a slab, the blue seal on each */
function sthSalt(n,x,z,ry){W(x,0,z,ry||0,()=>{box('slab',0,0,0,Math.ceil(n/2)*.62+.2,.12,1.0,P('slab'));
 for(let i=0;i<n;i++){const col=i%2,row=Math.floor(i/2),px=-Math.ceil(n/2)*.31+.31+row*.62,pz=col?.22:-.22;
  ellip('sack',px,.27,pz,.28,.16,.2,P('sackSalt'),0,7);box('plain',px,.3,pz+(col?.2:-.2),.12,.1,.01,P('seal'));}});}
/* a mud bread oven, a saddle rack, a drying rack */
function sthOven(x,z){W(x,0,z,0,()=>{lathe('mud',0,0,[[.62,0],[.64,.35],[.5,.7],[.22,.92],[.05,.98]],12,P('silt'));box('wood',0,.12,.6,.4,.32,.04,P('plank'));smokeAt(0,1.0,0,{r:.08,kind:'smoke'});});}
function sthSaddleRack(x,z,ry){W(x,0,z,ry||0,()=>{for(const s of[-1,1])cyl('post',s*.8,0,0,.05,1.0,P('post'),5);beam('post',[-.85,.95,0],[.85,.95,0],.06,P('post'),true,6);
 for(let i=0;i<2;i++){const px=-.4+i*.8;box('wood',px,.95,0,.5,.12,.4,P('plank'),0,0,.0);box('hide',px,.62,0,.55,.33,.04,P('hide'));}});}
function sthDryingRack(x,z,ry){W(x,0,z,ry||0,()=>{for(const s of[-1,1])cyl('post',s*1.0,0,0,.04,1.6,P('post'),5);beam('rope',[-1,1.5,0],[1,1.5,0],.015,P('rope'),true,4);
 for(let i=0;i<5;i++)box(i%2?'hide':'plain',-.8+i*.4,1.05,0,.22,.42,.02,i%2?P('hide'):P('dates'));});}
/* the band's dress: a dust-cloak on a pole, Dry-Tongue's cracked waterskin, the stolen Train seal, strung empty skins, a skull */
function sthDress(kind,x,y,z,b){if(!kind||kind==='dressNone')return;W(x,y,z,b||0,()=>{
 if(kind==='sealBoard'){box('wood',0,0,0,.6,.42,.04,P('plank'));box('plain',0,.08,.03,.3,.26,.01,P('seal'));return;}
 if(kind==='skull'){sph('bone',0,.1,.04,.16,P('bone'),.8,8);box('bone',0,.0,.12,.14,.06,.1,P('bone'));return;}
 cyl('post',0,0,0,.04,2.6,P('post'),6);
 if(kind==='cloak'){box('canvas',.22,1.6,0,.42,.95,.02,P('cloak'));beam('post',[0,2.5,0],[.5,2.5,0],.02,P('post'),true,4);}
 else if(kind==='waterskin'){/* the mark: a waterskin slit open and dry, hung neck down from a crosspiece */
  beam('post',[-.35,2.45,0],[.35,2.45,0],.025,P('post'),true,4);ellip('hide',0,1.98,0,.22,.36,.14,P('hide'),0,8);
  cyl('hide',0,2.3,0,.05,.15,P('hide'),6);box('plain',.0,1.75,.13,.04,.46,.01,P('goathair'),0,0,.25);box('plain',.05,2.05,.13,.03,.2,.01,P('goathair'),0,0,-.4);}
 else if(kind==='skins'){beam('rope',[0,2.3,0],[1.6,1.9,0],.012,P('rope'),true,4);for(let i=0;i<4;i++)ellip('hide',.35+i*.35,2.05-i*.09,0,.1,.18,.06,P('hide'),0,6);}});}
/* a triangle panel (a tent's gable): base w at y, apex h above, thickness t, turned ry */
function sthTri(mk,x,y,z,ry,w,h,t,col){const m=TF(x,y+h/2,z,ry||0);m.scale(new THREE.Vector3(w,h,t));emit(mk,svTriGeo(),m,col);}
/* the dust in a struck or shattered place: a slumped cloth, a scatter of rubble */
function sthDebris(x,z,w,d,mk,col){W(x,0,z,0,()=>{plane4(mk,[-w/2,.04,-d/2],[w/2,.04,-d/2],[-w/2,.22,d/2],.06,col);
 for(let i=0;i<5;i++)ellip('rubble',-w/2+w*(i+.5)/5,.08,(i%2-.5)*d*.4,.22,.14,.18,P('rubble'),i,5);});}
