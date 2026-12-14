/* ================================================================= THE BLACK NINTH: the monastery of the Ninth Spoke (PLAN-BANDITS.md XB3)
   [draw]. Travis, 2026-12-14: "we can widen the base too. let's give them a proper ninja stronghold/monastery/dojo". The Tower of
   the Ninth Spoke (88zgt) stands at the back of a walled compound: a battered curtain of dry-laid basalt, crenellated, black-banded,
   square bastions at its corners, the gate (xb_gate) in its front; inside, round a court of beaten earth, the dojo (the Hall of the
   Withheld Storm, the practice hall the Violet Storm's Orders keep, here long and two-storeyed with a gallery over its floor), the
   ronin's range (a two-storey row of cells, a rope gallery along its upper storey, drawn up at night), the practice court
   (xb_court), the wheel house (xb_wheelhouse, its wheel turned widdershins), the cistern and the rope frame; the hidden door
   (xb_hidden) in the back corner is the way out the Abbot keeps. Every door is a shut leaf, every window shuttered (Travis,
   2026-12-10: no black voids).
     xa_xb_monastery   o.v (the tower's seed), o.stage ('shattered' soots the walls). MONASTERY {W, D, wallH, tower {x, z}}: the
                       compound's size, about its centre on the ground, front +z.
   Seeds 36481-36489. */
const XB_MONASTERY={W:104,D:140,wallH:7.2,wallT:2.2,bast:9,bastH:11};
function xbCrenel(x0,x1,z0,z1,y,c){/* merlons along a wall top from (x0, z0) to (x1, z1) */
 const L=Math.hypot(x1-x0,z1-z0),n=Math.max(2,Math.floor(L/1.7)),ry=Math.atan2(x1-x0,z1-z0)+Math.PI/2;
 for(let i=0;i<n;i++){const t=(i+.5)/n;vB('xbBasB',x0+(x1-x0)*t,y,z0+(z1-z0)*t,.9,.9,.7,ry,c);}}
function xbCurtain(x,z,len,along,c,M){/* a curtain wall: along 'x' (a front or back run) or 'z' (a side run), centred at (x, z) */
 const h=M.wallH,t=M.wallT,w=along==='x'?len:t,d=along==='x'?t:len;const k=xbWall(x,0,z,w,h,d,0,c,'basalt');
 const tw=along==='x'?len:t*k,td=along==='x'?t*k:len;vB('xbFlagB',x,h,z,tw,.2,td,0,c);
 vB('xPaint',x,h-.9,z,tw+.04,.6,td+.04,0,XB_COL.black);vB('xPaint',x,h-.98,z,tw+.08,.08,td+.08,0,XB_COL.violet);
 if(along==='x')for(const s of[-1,1])xbCrenel(x-len/2,x+len/2,z+s*(t*k/2-.35),z+s*(t*k/2-.35),h+.2,c);
 else for(const s of[-1,1])xbCrenel(x+s*(t*k/2-.35),x+s*(t*k/2-.35),z-len/2,z+len/2,h+.2,c);}
function xbBastion(x,z,c,M){const b=M.bast,k=xbWall(x,0,z,b,M.bastH,b,0,c,'basalt'),tb=b*k;
 vB('xPaint',x,M.bastH-1.0,z,tb+.04,.7,tb+.04,0,XB_COL.black);vB('xbFlagB',x,M.bastH,z,tb,.25,tb,0,c);
 for(const s of[-1,1]){xbCrenel(x-tb/2,x+tb/2,z+s*(tb/2-.35),z+s*(tb/2-.35),M.bastH+.25,c);xbCrenel(x+s*(tb/2-.35),x+s*(tb/2-.35),z-tb/2+.7,z+tb/2-.7,M.bastH+.25,c);}
 /* the arrow slits, shuttered, on the two outer faces */
 for(let y=2.4;y<M.bastH-2;y+=3.2){vnWin(x,y,z+(z>0?1:-1)*(b/2*(1-(1-k)*y/M.bastH))+(z>0?.02:-.02),z>0?0:Math.PI,.3,1.0,'shut','xbJunB',XB_COL.jun,false);}
 xnFlagpole(x,M.bastH+.25,z,4.2,XB_COL.black);}

/* the dojo: the Hall of the Withheld Storm. A long two-storey hall, its ground storey basalt with three leaf doors onto the court,
   its upper storey limewashed with Tibetan windows (crimson lacquer shutters) over the practice floor's gallery, the black band,
   a flat roof with a parapet; (x, z) its centre, ry the way its doors face */
function xbDojo(x,z,ry,c,M){const W=34,D=14,h0=4.2,h1=3.6;
 const P=(u,v)=>loc(x,z,u,v,ry);
 const k0=xbWall(x,0,z,D,h0,W,ry+Math.PI/2,c,'basalt');   /* drawn turned: its long side along the face */
 const w1=W*k0,d1=D*k0;const k1=xbWall(x,h0,z,d1,h1,w1,ry+Math.PI/2,xbSoot(XB_COL.wash),'wash');
 const top=h0+h1,tw=w1*k1,td=d1*k1;
 vB('xPaint',x,top-.85,z,td+.05,.7,tw+.05,ry+Math.PI/2,XB_COL.black);
 xnFlatRoof(x,top,z,tw,td,ry,c,{parapet:.7});
 /* the doors (three, onto the court) and the windows over them */
 for(const u of[-10,0,10]){const f=P(u,D/2*(1-(1-k0)*.25)+.06);xbOpeningAt(f[0],0,f[1],ry,'plank_door');}
 for(const u of[-13,-8,-3,3,8,13]){const f=P(u,d1/2*(1-(1-k1)*.5)+.06);xnTibWin(f[0],h0+1.1,f[1],ry,1.0,1.2,'shut',xC(0xa8302a),{valC:XB_COL.violet});}
 /* the name board over the middle door: the Withheld Storm, the sword point down */
 const b=P(0,D/2*(1-(1-k0)*.85)+.12);vB('xPaint',b[0],h0-1.0,b[1],3.2,.7,.06,ry,XB_COL.black);vB('xPaint',b[0],h0-.92,b[1]+.0,.08,.55,.08,ry,XB_COL.violet);
 vnReg('the dojo, the Hall of the Withheld Storm',x,z,W/2,top+1);}
/* a door or window of the parts table at a point on a face (88zf's closers), the surround as on the houses */
function xbOpeningAt(x,y,z,ry,part){const P=XBMOD.PARTS[part];const s=loc(x,z,0,-.04,ry);vB('xPaint',s[0],y-.17,s[1],P.w+.42,P.h+.34,.16,ry,XB_COL.black);xbPart(part,x,y,z,ry);}

/* the ronin's range: a two-storey row of cells along a side wall, a door and a slit to each cell below, a shuttered window above,
   the rope gallery along the upper storey, drawn up at night (its ladders hang from the gallery) */
function xbRange(x,z,ry,c,n){const cw=4.4,W=n*cw,D=7,h0=3.0,h1=2.8;const P=(u,v)=>loc(x,z,u,v,ry);
 const k0=xbWall(x,0,z,D,h0,W,ry+Math.PI/2,c,'basalt'),k1=xbWall(x,h0,z,D*k0,h1,W*k0,ry+Math.PI/2,c,'basalt');
 const top=h0+h1,tw=W*k0*k1,td=D*k0*k1;vB('xbJunB',x,top,z,td+.1,.12,tw+.1,ry+Math.PI/2,XB_COL.jun);vB('xbTurfB',x,top+.12,z,td+.2,.2,tw+.2,ry+Math.PI/2,XB_COL.white);
 for(let i=0;i<n;i++){const u=-W/2+cw*(i+.5);
  const f=P(u-.8,D/2*(1-(1-k0)*.3)+.06);xbOpeningAt(f[0],0,f[1],ry,i%3===2?'felt_hanging':'plank_door');
  const g=P(u+1.0,D/2*(1-(1-k0)*.4)+.06);xbOpeningAt(g[0],1.0,g[1],ry,'slit_shutter');
  const h=P(u,D*k0/2*(1-(1-k1)*.5)+.06);xbOpeningAt(h[0],h0+.9,h[1],ry,'tib_shutter');}
 /* the gallery: planks on beams along the upper storey's foot, a rope rail, two ladders hanging */
 const gd=1.0,g0=P(0,D/2+gd/2),side=Math.abs(Math.sin(ry))>.5;vB('xbJunB',g0[0],h0-.12,g0[1],side?gd:W,.12,side?W:gd,0,XB_COL.jun);
 for(const u of[-W/2+.4,W/2-.4]){const q=P(u,D/2+gd);kput('vRope',[q[0],.15,q[1]],null,[.03,h0-.3,.03],xC(0x6a5a48));}
 vnReg('the ronin\'s range ('+n+' cells)',x,z,W/2,top+.5);}

function xbMonasteryDraw(o){const M=XB_MONASTERY,v=o.v|0,stage=o.stage||'established',c=xbSoot(XB_COL.stone,{style:{burnt:stage==='shattered'}});
 const W=M.W,D=M.D,gate=9.6;   /* the gate's towers (xb_gate) span 9.6 m: the curtain meets them */
 /* the curtain: the back and the sides whole, the front in two runs either side of the gate */
 xbCurtain(0,-D/2,W-M.bast,'x',c,M);for(const s of[-1,1])xbCurtain(s*W/2,0,D-M.bast,'z',c,M);
 const run=(W-M.bast)/2-gate/2;for(const s of[-1,1])xbCurtain(s*(gate/2+run/2),D/2,run,'x',c,M);
 for(const sx of[-1,1])for(const sz of[-1,1])xbBastion(sx*W/2,sz*D/2,c,M);
 xnSub('xb_gate',0,0,D/2,0,{stage});
 /* the tower at the back, its stair onto the court */
 const TD=VERN.defs.xa_xb_tower,tz=-D/2+M.wallT+TD.d/2+1;xnSub('xa_xb_tower',0,0,tz,0,{v,stage});
 const court0=tz+TD.d/2;   /* the court: from the tower's front to the gate */
 /* the dojo along the east wall, the ronin's range along the west, both facing the court */
 xbDojo(W/2-M.wallT-9,court0+(D/2-court0)*.48,-Math.PI/2,c,M);
 xbRange(-W/2+M.wallT+5,court0+(D/2-court0)*.48,Math.PI/2,c,8);
 /* the yard's pieces */
 xnSub('xb_court',0,0,court0+(D/2-court0)*.45,0,{stage});
 xnSub('xb_wheelhouse',-16,0,court0+5,0,{stage});xnSub('xb_cistern',16,0,court0+5,0,{stage});
 xnSub('xb_ropes',-W/2+M.wallT+6,0,-D/2+M.wallT+10,Math.PI/2,{stage});
 xnSub('xb_hidden',W/2-M.wallT-6,0,-D/2+M.wallT+6,-Math.PI/2,{stage});
 vnReg('the monastery of the Ninth Spoke',0,0,Math.max(W,D)/2,M.bastH);}
function buildXbMonastery(G,o){reseed(36481+(o.v|0));G.userData.xbmonastery={stage:o.stage||'established',v:o.v|0};xbMonasteryDraw(o);}
XA.def({key:'xa_xb_monastery',name:'the monastery of the Ninth Spoke',family:'Black Ninth - the monastery',tags:{type:['religious','military'],wealth:'civic',lit:false},
 w:XB_MONASTERY.W+XB_MONASTERY.bast+2,d:XB_MONASTERY.D+XB_MONASTERY.bast+8,h:58,fw:XB_MONASTERY.W+XB_MONASTERY.bast,fd:XB_MONASTERY.D+XB_MONASTERY.bast+6,nv:2,build:buildXbMonastery});
