/* ================================================================= XANADU — garden pieces: walks, beds, planters, a gate, a screen, a pavilion, a tank
   OPT-IN until the kit's next all-builds rebuild, as 88m (kits/xanadu/README.md, "Opt-in pieces"; 2026-12-05). The garden tiles
   of 85b are the rill's modules; these are the pieces between and round them, on the same 8 m grid (family Garden tiles, so
   kits/xanadu/tests/test-footprints.js holds each to its lot), the gate and the screen on the garden wall's line (88f's
   xa_garden_wall: along x, its outside +z). Seeds 35101-35199.
     xa_garden_walk   a walk across the tile on its centre line: v 0 gravel between stone kerbs, box hedges and flower borders;
                      v 1 two brick walks crossing at a sundial, clipped balls at the corners, four benches; v 2 a flagged walk
                      turning from the front edge to the east edge, hedged on its outer side, a cypress and a bed in the angles
     xa_garden_beds   four raised beds of soil in stone kerbs on gravel, each sown with one crop of kits/crops that the Vale
                      grows (CROPS.forBiome('xanadu'): every one fits the vale zone, by rain or wild); the crop ids are the
                      volume's note and G.userData.crops. v 0 the physic beds (monks-sage, herbs, saffron, bench-garlic),
                      v 1 the kitchen beds (greens, helix-bean on canes, sweet-potato, bench-garlic), v 2 the dye and fibre beds
                      (woad, broom, flax, saffron). The plants are the kit's small leaf and flower shapes (no crop has a model)
     xa_planters      v 0 four great pots on plinths round a basin, a whorl olive in each (the Vale's: xaPlant 'olive');
                      v 1 two long stone troughs of the Vale's shrubs (xaPlant 'shrub') either side of a bench;
                      v 2 the chabutra: a two-step octagonal platform round one Persian ironwood (the Vale's, species 10), a
                      lamp and the offering stone at its foot
     xa_garden_gate   the garden's gate on the wall's line: a through iwan (xnIwanOpen) with the wall's stubs to the lot's ends;
                      v 0 two chhatris on it, v 1 a tiled hip, v 2 a small gilt pavilion and lamps. 8 x 4
     xa_screen_wall   a taller garden wall, o.len long (8): v 0 jali panels between piers with bulb caps, v 1 a white wall of lamp
                      niches both sides under a tile coping, v 2 a fountain wall (a mosaic panel, the spout, the trough). 9 x 2
     xa_baradari      the twelve-door pavilion: three arches a side on a plinth, a flat roof under a chhajja, four corner
                      chhatris and a dome; a takht inside. v 0 white, v 1 red sandstone and a tiled dome, v 2 standing in a pool
                      on its causeway
     xa_stepped_tank  a kund: a square tank whose sides step down to the water in four tiers inside a coped rim (raised, as the
                      ground of a page is drawn at y 0), the stair up the rim along its front; v 1 a jet and lotus leaves,
                      v 2 the tiers tiled
   Plants: the Vale of Xanadu biome's species through xaPlant (86b-xa-plants.js), where a page loads the biome; the kit's own
   shapes stand in on the kit's sheet, which does not. */

const XTAG_XY_GDN={type:['infrastructure'],wealth:'civic',lit:false};
const xyGarden=(key,name,fn,o)=>xaGardenDef(key,name,fn,Object.assign({tags:XTAG_XY_GDN},o||{}));
/* a flower tuft on the ground at y: a leaf ball and a bloom */
function xyTuft(x,y,z,s,leafC,bloomC){kput('xLeaf',[x,y+s*.5,z],null,[s,s*.8,s],leafC);if(bloomC)vBall('xPaintBall',x,y+s*1.1,z,s*.25,bloomC);}

/* ---------------------------------------------------------------- the garden walk */
xyGarden('xa_garden_walk','Garden walk',function(G,o){reseed(35101+(o.v|0));const V=xV(o)%3,c=xC(xPick(XPAL.stone)),gravel=xC(0xd9c29a),leaf=xC(0x3f7a34);vnReg('Garden walk',0,0,4.2,1.2);
 const blooms=[0xd04a4a,0xe8a0c0,0xf0e060,0xf4efe4,0x9a4aa8];
 if(V===0){vB('xEarthB',0,-.05,0,2.4,.1,8,0,gravel);for(const s of[-1,1]){vB('vStone',s*1.29,0,0,.18,.12,8,0,c);xnXPHedge(s*1.95,0,0,0,8);
   for(let k=0;k<7;k++)xyTuft(s*rr(2.8,3.4),0,-3.4+k*1.13+rr(-.2,.2),rr(.26,.36),leaf.clone().multiplyScalar(rr(.85,1.1)),xC(xPick(blooms)));}}
 else if(V===1){vB('xBrickB',0,-.04,0,2.0,.08,8,0,null);for(const s of[-1,1])vB('xBrickB',s*2.5,-.04,0,3.0,.08,2.0,0,null);
  for(const sa of[-1,1])for(const sb of[-1,1]){vB('vStone',sa*1.09,0,sb*2.5,.18,.12,3.0,0,c);vB('vStone',sb*2.5,0,sa*1.09,3.0,.12,.18,0,c);
   kput('xLeaf',[sa*1.6,.42,sb*1.6],null,[.42,.42,.42],xC(XGP.hedge));vB('vStone',sa*2.9,0,sb*1.55,1.5,.42,.45,0,c);}
  kput('xDiscS',[0,.06,0],null,[1.2,.12,1.2],c);vPst('xColS',0,.12,0,.2,.85,c);kput('xDiscS',[0,1.0,0],null,[.38,.06,.38],c);vB('xGoldB',0,1.03,0,.02,.18,.3,0,xC(xPick(XPAL.gold)));}
 else{xnPave(0,1.4,2.4,5.2,0,c,1.2);xnPave(2.6,0,2.8,2.4,0,c,1.2);xnXPHedge(-1.95,0,1.0,0,6.0);xnXPHedge(1.0,0,-1.95,Math.PI/2,6.0);
  xnCypress(-3.1,-3.1,rr(4.5,6));vB('vStone',2.65,0,2.65,2.5,.16,2.5,0,c);vB('xEarthB',2.65,.16,2.65,2.2,.04,2.2,0,xC(0x5a4a34));
  for(let k=0;k<6;k++)xyTuft(2.65+rr(-.8,.8),.2,2.65+rr(-.8,.8),rr(.24,.32),leaf,xC(xPick(blooms)));xnXPPot(2.65,.2,2.65,.26,XGP.terracotta);}},{h:3});

/* ---------------------------------------------------------------- the raised beds: crops of kits/crops that fit the Vale */
/* each crop's id (kits/crops/src/20-crop-records.js) and how the kit draws it: tuft, bloom, spike, rosette, cane, sprawl, bush, tall */
const XY_BEDS=[
 [['monks-sage','tuft',0x8a9a7a],['herbs','tuft',0x4f8a3a],['saffron','bloom',0x4f7a3a,0x8a5ac8],['bench-garlic','spike',0x6a9a4a]],
 [['greens','rosette',0x5aa040],['helix-bean','cane',0x4a8a34],['sweet-potato','sprawl',0x4a7a3a],['bench-garlic','spike',0x6a9a4a]],
 [['woad','tall',0x5a8a44,0xe8d040],['broom','bush',0x4a7a34,0xf0c020],['flax','tall',0x5a9a54,0x6a8ad8],['saffron','bloom',0x4f7a3a,0x8a5ac8]]];
function xyCropPlant(form,x,y,z,leafC,bloomC){const lc=leafC.clone().multiplyScalar(rr(.88,1.08));
 if(form==='tuft')kput('xLeaf',[x,y+.1,z],null,[.2,.18,.2],lc);
 else if(form==='bloom'){kput('xLeaf',[x,y+.06,z],null,[.14,.1,.14],lc);vBall('xPaintBall',x,y+.16,z,.05,bloomC);}
 else if(form==='spike'){for(let k=0;k<3;k++)kput('xConeL',[x+rr(-.06,.06),y,z+rr(-.06,.06)],null,[.025,rr(.3,.42),.025],lc);}
 else if(form==='rosette')kput('xLeaf',[x,y+.05,z],qEuler(0,rng()*TAU,0),[.24,.1,.24],lc);
 else if(form==='cane'){vPst('vPost',x,y,z,.018,1.7,xC(0x8a7a58));for(let k=0;k<3;k++)kput('xLeaf',[x+rr(-.05,.05),y+.45+k*.42,z+rr(-.05,.05)],null,[.15,.2,.15],lc);}
 else if(form==='sprawl')kput('xLeaf',[x,y+.04,z],qEuler(0,rng()*TAU,0),[.34,.08,.26],lc);
 else if(form==='bush'){kput('xLeaf',[x,y+.28,z],null,[.26,.3,.26],lc);for(let k=0;k<3;k++)vBall('xPaintBall',x+rr(-.18,.18),y+.3+rr(0,.24),z+rr(-.18,.18),.05,bloomC);}
 else{kput('xLeaf',[x,y+.3,z],null,[.09,.34,.09],lc);vBall('xPaintBall',x,y+.68,z,.07,bloomC);}}
xyGarden('xa_garden_beds','Raised beds',function(G,o){reseed(35111+(o.v|0));const V=xV(o)%3,c=xC(xPick(XPAL.stone)),B=XY_BEDS[V],soil=xC(0x5a4a34);
 vnReg(['Physic beds','Kitchen beds','Dye and fibre beds'][V],0,0,4.2,1,{note:'crops (kits/crops): '+B.map(b=>b[0]).join(', ')});
 vB('xEarthB',0,-.05,0,8,.1,8,0,xC(0xd9c29a));G.userData.crops=[];
 B.forEach((b,i)=>{const sx=i%2?1:-1,sz=i<2?-1:1,x=sx*2.05,z=sz*2.05;vB('vStone',x,0,z,2.8,.4,2.8,0,c);vB('xEarthB',x,.4,z,2.5,.05,2.5,0,soil);
  for(let r=0;r<3;r++)for(let k=0;k<4;k++)xyCropPlant(b[1],x-.9+k*.6+rr(-.05,.05),.45,z-.7+r*.7,xC(b[2]),b[3]==null?null:xC(b[3]));
  G.userData.crops.push({crop:b[0],src:'kits/crops',bed:[x,z,2.5,2.5]});});
 vPst('xColS',0,0,0,.36,.3,c);vPst('vClayPot',0,.3,0,.26,.6,xC(0x9a5a38));},{h:3});

/* ---------------------------------------------------------------- the planters */
xyGarden('xa_planters','Planter court',function(G,o){reseed(35121+(o.v|0));const V=xV(o)%3,c=xC(xPick(XPAL.stone));
 vnReg(['Olive pots','Shrub troughs','Tree platform (chabutra)'][V],0,0,4.2,4);
 if(V===0){xnPave(0,0,7.6,7.6,0,c,1.9);kput('xOctS',[0,0,0],null,[1.1,.4,1.1],c);kput('xDiscWater',[0,.36,0],null,[.95,.06,.95],xC(XPAL.water));
  for(const sx of[-1,1])for(const sz of[-1,1]){vB('vStone',sx*2.6,0,sz*2.6,1.1,.5,1.1,0,c);xyPotTree(sx*2.6,.5,sz*2.6,3.2,'olive',1.3);}}
 else if(V===1){vB('xEarthB',0,-.05,0,8,.1,8,0,xC(0xd9c29a));
  for(const s of[-1,1]){vB('vStone',0,0,s*2.6,6.6,.7,1.0,0,c);vB('xEarthB',0,.7,s*2.6,6.3,.05,.75,0,xC(0x5a4a34));
   for(let k=0;k<5;k++){const x=-2.6+k*1.3,y=.75;if(!(typeof xaPlant==='function'&&xaPlant('shrub',x,y,s*2.6,1.2,{r:.5})))xyTuft(x,y,s*2.6,.42,xC(xPick(XPAL.leaf)),xC(xPick([0xe8a0c0,0xf4efe4,0xd04a4a])));}}
  vB('vStone',0,0,0,2.2,.45,.6,0,c);for(const s of[-1,1])vB('vStone',s*.9,0,0,.3,.42,.5,0,c.clone().multiplyScalar(.9));}
 else{const r0=3.3;kput('xOctS',[0,0,0],null,[r0,.35,r0],c);kput('xOctS',[0,.35,0],null,[r0-.7,.4,r0-.7],c.clone().multiplyScalar(1.06));
  kput('xOctS',[0,.75,0],null,[.6,.06,.6],xC(0x5a4a34));
  if(!(typeof xaPlant==='function'&&xaPlant('tree',0,.75,0,7,{sp:10})))xnTree(0,0,6.5,null,.75);
  vB('vStone',0,.75,.95,.36,.32,.26,0,xC(0xb84a2a));for(let k=0;k<3;k++){const u=-.2+k*.2;kput('xDiscG',[u,.77,1.25],null,[.06,.04,.06],xC(XPAL.gold[0]));vBall('vEmber',u,.84,1.25,.03,null,.05);}
  vPst('vPost',1.4,.75,1.4,.05,2.4,xC(0x5a4632));vB('vIron',1.4,3.15,1.4,.3,.24,.3,0,xC(0x2e2a26));vBall('vBulb',1.4,3.0,1.4,.08);}},{h:9});

/* ---------------------------------------------------------------- the garden gate: on the wall's line, 8 x 4 */
function buildXaGardenGate(G,o){reseed(35131+(o.v|0));const V=xV(o)%3,wash=xC(xPick(XPAL.wash)),stone=xC(xPick(XPAL.stone)),cope=stone.clone().multiplyScalar(1.15),tile=xC(xPick(XPAL.tile)),lit=V===2;
 const GW=5.0,GH=5.6,GD=3.2;vnReg('Garden gate house',0,0,3,GH+2);
 for(const s of[-1,1]){const x=s*(GW/2+(4-GW/2)/2),L=4-GW/2;vB('vPlaster',x,0,0,L,.95,.5,0,wash);vB('vStone',x,.95,0,L+.02,.14,.64,0,cope);}
 xnIwanOpen(0,0,GD/2,0,GW,GH,GD,wash,{through:true,lamps:lit});
 const top=GH+.14;
 if(V===0)for(const s of[-1,1])xnChhatri(s*1.55,top,0,.5,2.0,stone,null,6);
 else if(V===1){vnHipRoof('xHipT',0,top+.35,0,GW-.2,GD-.4,1.3,0,tile,.35);vBall('xGold',0,top+1.75,0,.14,xC(XPAL.gold[0]));}
 else{xnPavilion(0,top,0,2.4,1.6,2.2,0,{gilt:true,rise:.9,over:.6,noStair:true});for(const s of[-1,1])vnLampPost(s*3.1,0,1.0,2.8);}
 xnFolk(0,0,1.6,1,.6);}
XA.def({key:'xa_garden_gate',name:'Garden gate house',family:'Garden tiles',tags:XTAG_XY_GDN,w:8,d:4,h:9,fw:8,fd:3.4,nv:3,build:buildXaGardenGate});

/* ---------------------------------------------------------------- the screen wall: along x, o.len long, 9 x 2 */
function buildXaScreenWall(G,o){reseed(35141+(o.v|0));const V=xV(o)%3,L=o.len==null?8:o.len,wash=xC(xPick(XPAL.wash)),stone=xC(xPick(XPAL.stone)),cope=stone.clone().multiplyScalar(1.12),tile=xC(xPick(XPAL.tile)),gold=xC(xPick(XPAL.gold));
 vnReg(['Jali screen','Lamp-niche wall','Fountain wall'][V],0,0,L/2,2.6);
 const n=Math.max(2,Math.round(L/2)),pitch=(L-.5)/n,px=i=>-L/2+.25+i*pitch;
 const pier=(x,h,t)=>{t=t==null?.5:t;vB('vPlaster',x,0,0,.5,h,t,0,wash);vB('vStone',x,h,0,.62,.12,t+.12,0,cope);kput('xBulbW',[x,h+.12,0],null,[.17,.3,.17],xC(XPAL.white));vBall('xGold',x,h+.47,0,.05,gold);};
 if(V===0){for(let i=0;i<n;i++){const bx=(px(i)+px(i+1))/2,bw=pitch-.5;vB('vPlaster',bx,0,0,bw,.6,.36,0,wash);vB('vStone',bx,.6,0,bw,.06,.42,0,cope);
   kput('xJali',[bx,1.33,0],null,[bw-.04,1.34,1],xC(XPAL.white));vB('vPlaster',bx,2.0,0,bw,.3,.36,0,wash);vB('vStone',bx,2.3,0,bw,.08,.44,0,cope);}
  for(let i=0;i<=n;i++)pier(px(i),2.38);}
 else{vB('vPlaster',0,0,0,L,2.2,.5,0,wash);vB('xTilesB',0,2.2,0,L+.1,.14,.66,0,tile);for(const i of[0,n])pier(px(i),2.5,.62);
  if(V===1){const trim=xC(xPick(XPAL.trim));for(let i=0;i<n;i++){const bx=(px(i)+px(i+1))/2;for(const s of[-1,1]){
    kput('xArcP',[bx,.6,s*.26],null,[.8,1.1,.03],trim);kput('xArcDark',[bx,.68,s*.275],null,[.58,.88,.03]);kput('xDiscG',[bx,.72,s*.33],null,[.06,.04,.06],gold);vBall('vEmber',bx,.79,s*.33,.03,null,.05);}}}
  else{xnMural('xMosA',0,.95,.25,0,1.6,1.1);kput('vPipe',[0,1.05,.27],qEuler(Math.PI/2,0,0),[.035,.3,.035],xC(0xb08040));
   vB('vStone',0,0,.72,2.0,.6,.84,0,stone);vB('xWaterB',0,.42,.72,1.8,.12,.64,0,xC(XPAL.water));vPst('vTankW',0,.54,.6,.025,.5,xC(0xe8f4f8));
   for(const s of[-1,1])xnXPPot(s*2.4,0,.6,.26,XGP.turq);}}}
XA.def({key:'xa_screen_wall',name:'Screen wall',family:'Garden tiles',tags:XTAG_XY_GDN,w:9,d:2,h:3,fw:8,fd:.6,nv:3,build:buildXaScreenWall});

/* ---------------------------------------------------------------- the baradari: twelve doors, 8 x 8 */
xyGarden('xa_baradari','Garden pavilion (baradari)',function(G,o){reseed(35151+(o.v|0));const V=xV(o)%3,c=xC(xPick(XPAL.stone)),wash=xC(xPick(XPAL.wash)),
 red=xC(0xb0604a),body=V===1?red:wash,arch=V===1?'xArchS':'xArchW',pierI=V===1?'vStone':'vPlaster',Y=.51,H=2.8;
 vnReg('Baradari',0,0,3.2,7);
 if(V===2){xnPool(0,0,0,7.2,7.2,0,c);vB('vStone',0,0,3.45,1.6,Y,.9,0,c);for(const s of[[-1,-1],[1,-1],[-1,1],[1,1]])xnXPJet(s[0]*3.3,.28,s[1]*3.3,rr(.6,.9));}
 vB('vStone',0,0,0,6,.45,6,0,c);vB('vStone',0,.45,0,6.2,.06,6.2,0,c.clone().multiplyScalar(1.08));vB('xChevronB',0,Y,0,5.2,.03,5.2,0,null);
 if(V!==2)xnFlight(0,0,3.1+1.02,0,1.8,Y,'vStone',c);
 for(let k=0;k<4;k++){const a=k*Math.PI/2;for(const u of[-1.7,0,1.7]){const p=loc(0,0,u,2.4,a);xnArch(arch,p[0],Y,p[1],a,1.7,H,.5,body,{open:true});}}
 for(const sx of[-1,1])for(const sz of[-1,1])vB(pierI,sx*2.65,Y,sz*2.65,.5,H,.5,0,body);
 vB('xWashB',0,Y+H,0,5.8,.5,5.8,0,body);xvFr(0,Y+H+.08,0,5.84,.34,5.84,0);vB('vStone',0,Y+H+.5,0,6.5,.1,6.5,0,c);
 const yr=Y+H+.6;for(const sx of[-1,1])for(const sz of[-1,1])xnChhatri(sx*2.3,yr,sz*2.3,.3,1.3,V===1?red:c,V===1?xC(xPick(XPAL.tile)):null,4);
 xnDome(0,yr,0,1.3,V===1?'T':'W',{drum:.5,win:false,fin:.8});
 vB('vWood',0,Y,0,2.2,.35,1.6,0,xC(xPick(XPAL.dark)));vB('xPaint',0,Y+.35,0,2.0,.05,1.4,0,xC(xPick(XPAL.cloth)));
 xnFolk(0,Y,1.4,1,.5);},{h:8});

/* ---------------------------------------------------------------- the stepped tank: 8 x 8 */
xyGarden('xa_stepped_tank','Stepped tank (kund)',function(G,o){reseed(35161+(o.v|0));const V=xV(o)%3,c=xC(xPick(XPAL.stone)),RO=3.6,RT=.4,RH=1.0,T=.45,STEP=.2;
 vnReg('Stepped tank',0,0,3.8,1.5);
 for(const s of[-1,1]){vB('vStone',0,0,s*(RO-RT/2),2*RO,RH,RT,0,c);vB('vStone',s*(RO-RT/2),0,0,RT,RH,2*RO-2*RT,0,c);
  vB('vStone',0,RH,s*(RO-RT/2),2*RO+.16,.08,RT+.16,0,c.clone().multiplyScalar(1.1));vB('vStone',s*(RO-RT/2),RH,0,RT+.16,.08,2*RO-2*RT-.16,0,c.clone().multiplyScalar(1.1));}
 const tierI=V===2?'xTilesB':'vStone';
 for(let k=0;k<4;k++){const a=RO-RT-T*k,top=RH-STEP*(k+1),tc=V===2?xC(xPick([XPAL.turquoise,XPAL.lapis])):c.clone().multiplyScalar(rr(.9,1.02));
  for(const s of[-1,1]){vB(tierI,0,0,s*(a-T/2),2*a,top,T,0,tc);vB(tierI,s*(a-T/2),0,0,T,top,2*a-2*T,0,tc);}}
 const wa=RO-RT-4*T;vB('xWaterB',0,0,0,2*wa,.12,2*wa,0,xC(V===2?0x2a6aa0:XPAL.water));
 if(V===1){xnXPJet(0,.12,0,1.3);for(let k=0;k<8;k++)kput('xDisc',[rr(-wa+.3,wa-.3),.13,rr(-wa+.3,wa-.3)],null,[rr(.18,.28),.02,rr(.18,.28)],xC(xPick([0x3f7a34,0x4a8a3a])));}
 for(const sx of[-1,1])for(const sz of[-1,1])kput('xBulbW',[sx*(RO-RT/2),RH+.08,sz*(RO-RT/2)],null,[.16,.3,.16],xC(XPAL.white));
 xnFlight(-2.2,0,RO+.3,-Math.PI/2,.6,RH+.08,'vStone',c);
 xnFolk(1.5,RH+.08,RO-.2,1,.2);},{h:3});
