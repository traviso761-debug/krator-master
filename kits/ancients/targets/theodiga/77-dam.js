// ================================================================= DAM ARCOLOGY — "Theodiga" (after Soleri)
// In targets/theodiga since 2026-11-15 (the owner: it was in src/, so every edit re-hashed all 49 Ancients pages, though
// only Theodiga's places the dam). 90-scene.js takes buildDam into BUILDERS when a page carries it.
function buildDam(scene,gx,gz,d){reseed(9260+d);KOFF=[gx,0,gz];const G=new THREE.Group();G.position.set(gx,0,gz);scene.add(G);const skin=SHELL(d);
 const H=400,SPAN=640,CH=440;REGISTER({name:'Dam arcology — Theodiga ('+STATE(d)+')',x:0,z:0,r:520,h:H+40});
 // canyon walls: two rock masses, rough, running upstream (−z) and downstream (+z)
 // The canyon was too smooth — a pair of soft banks rather than cut rock. It
 // now carries bedding planes, vertical gullies and a coarser base noise, at a
 // grid fine enough to show them, plus a talus of fallen blocks at the foot.
 // All six wall meshes merge into one: they always shared a material.
 const ROCK=[];let EAST=null;
 // THE BORE TO STAIR (theodiga-today, T-town-6; settlements/theodiga PLAN.md): the Ancients' dead bore opens in the east wall at the
 // canyon floor, below the Salvage Road's lowest legs. Its mouth is two of the wall's grid columns (106 and 107 of 118, z 468 to
 // 490) and two rows (0 to 23 m) left open; the town's drawer sets the headwall in front of the hole and the bore behind it
 // (src/8ay3-th-works.js). The talus is kept out of the mouth (its draws taken all the same). Without the town, as it was.
 const BORE=d>0&&typeof thTownDraw==='function'&&typeof TH_WORKS!=='undefined',BOREZ=-700+107*1300/118;
 for(const s of [-1,1]){const CX=s*(SPAN/2+150);
  const face=(u,v)=>{
   const strata=9*Math.sin(v*34+fbm(u*4,0,2205,2)*7);                        // bedding planes
   const gully=26*Math.pow(Math.abs(fbm(u*19,v*3,2206+s,3)-.5)*2,1.7);       // vertical gullies
   const inner=-s*(150-32*fbm(u*13,v*7,2200+s,4)-strata-gully-18*(1-v)*(1-v));
   const wob=1+.12*fbm(u*6,v*2,2210,2);return CX+inner*wob;};
  ROCK.push(gridSurface((u,v)=>[face(u,v),v*CH,-700+u*1300],118,38,{uS:40,vS:14,hole:s>0&&BORE?(u,v)=>u*118>106&&u*118<108&&v*38<2:null}));
  if(s>0)EAST=face;   /* the east wall, for the town's ways down it (thTownDraw below): read as drawn, on its grid */
  // THE PLATEAU starts at the cliff's top edge (2026-11-11). It ran from CX-300, 150 m inside the face, and hung
  // over the reservoir as a lid at the rim's height: invisible from downstream, a ceiling over the Dome on the Water
  // from upstream. Its inner edge is the face's top edge, column for column, so the two meet with no crack.
  // THE TOWN'S GROUND (theodiga-today, 2026-11-16): with the town on the page (THCITY, settlements/theodiga) the ruin's east
  // plateau is the town's own ground (THCITY.town.ground: 440 m and a 2 m swell, 440 at the rim) and runs on to x 1260,
  // past the upland farms, so every lot stands on what is drawn. Without the town it is as it was.
  const TG=s>0&&d>0&&typeof THCITY!=='undefined'?THCITY.town.ground:null,XEND=TG?1260:CX+s*300;
  ROCK.push(gridSurface((u,v)=>{const z=-700+u*1300,x=lerp(face(u,1),XEND,v);
   return[x,TG?TG(x,z):CH+v*(8*fbm(u*7,v*7,2220+s,2)+16*fbm(u*3,v*3,2221+s,2)),z];},118,TG?60:12,{uS:40,vS:TG?60:20}));
  ROCK.push(gridSurface((u,v)=>{const z=-700+u*1300;const x=XEND;return[x,v*(TG?TG(x,z):CH),z];},40,6,{}));
  for(let k=0;k<70;k++){const z=-700+rng()*1300,t=Math.pow(rng(),1.8);
   const bx=CX-s*(150-34*fbm((z+700)/1300*13,.1,2200+s,4))*(1-t*.5)+s*t*70;
   const sc=rr(3,15)*(1-t*.45);
   const q=qEuler(rng()*3,rng()*3,rng()*3),sz=[sc*rr(.7,1.5),sc*rr(.5,1),sc*rr(.7,1.5)],col=new THREE.Color().setHSL(rr(.05,.09),rr(.1,.3),rr(.26,.44));
   if(s>0&&BORE&&Math.abs(z-BOREZ)<34)continue;
   kput('rubble',[bx,sc*.4+t*4,z],q,sz,col);}}
 meshMerged(ROCK,MAT.rock,G);
 // the dam: arc in plan bulging upstream; downstream face battered, upstream face vertical
 const zc=x=>-140*(1-Math.pow(x/(SPAN/2),2));const th_=y=>50+110*(1-y/H);
 const dsFace=(u,v)=>{const x=(u-.5)*SPAN,y=v*H;return[x,y,zc(x)+th_(y)];};
 // LIGHT TUNNELS are chosen HERE, before the face is built, because the face
 // has to be punched where they break through it. Generating them afterwards
 // left every shaft behind an unbroken elevation — all that showed was the 2 m
 // of collar that protruded, so they read as blind bosses rather than openings.
 // THE RUIN'S CREST HAS GONE. Everything else about the ruin read close up --
 // the fallen fins, the drawn-down reservoir, moss and stains -- but at the
 // hero distance it was the intact dam with a dark stripe: the QA brief's
 // "intact with patches". A dam this old fails at the crest first, where it
 // is thinnest and the overtopping works: a ragged notch 120-28 m wide taken
 // 128 m down, off the fin cruciform so it does not fight it. Every surface,
 // tunnel and crest block on that line asks notch().
 const NX=-221,NB=H-128;   // its top edge stops short of the -138 fin (x -153)
 // its sill widened 2026-12-16 (the owner: the cascade narrower than the river at its foot, "enlarge the dam break"): 18 a side
 // at the sill (the lip about 33 m, the river below starts at 30), the top edge unchanged clear of the fin
 const notchW=y=>18+42*clamp((y-NB)/(H-NB),0,1)+6*(fbm(y*.05,.3,2360,2)*2-1);
 const notch=(x,y)=>d>0&&y>NB+4*(fbm(x*.07,.2,2361,2)*2-1)&&Math.abs(x-NX)<notchW(y);
 const TUNS=[],SPILL=[];
 for(let k=-5;k<=5;k++){const tx=k*52;
  for(let j=0;j<3;j++){
   if(rng()<.18)continue;                                  // not a perfect grid
   const ty=96+j*82+rr(-9,9),tR=rr(7.5,10.5),blk=d>0&&rng()<.30;
   if(notch(tx,ty)||notch(tx-tR,ty)||notch(tx+tR,ty))continue;
   if(d>0&&Math.abs(tx-NX)<36&&ty<NB)continue;              /* under the cascade (below): the face stays whole */
   TUNS.push({x:tx,y:ty,R:tR,blocked:blk});}}
 const tunHole=(x,y)=>{for(const t of TUNS){const dx=x-t.x,dy=y-t.y;
  if(dx*dx+dy*dy<t.R*t.R*.86)return true;}return false;};
 const fh=holeFn(d*.5,2300,null,1.6);
 const FACE=[gridSurface(dsFace,160,80,{uS:32,vS:20,hole:(u,v)=>
   notch((u-.5)*SPAN,v*H)||tunHole((u-.5)*SPAN,v*H)||(fh?fh(u,v):false)}),
  gridSurface((u,v)=>{const x=(u-.5)*SPAN,y=v*H;return[x,y,zc(x)-2];},96,10,{uS:32,vS:20,
   hole:(u,v)=>notch((u-.5)*SPAN,v*H)}),
  gridSurface((u,v)=>{const x=(u-.5)*SPAN;return[x,H,zc(x)+v*th_(H)];},96,4,{uS:32,vS:4,
   hole:(u,v)=>notch((u-.5)*SPAN,H)})];
 // The notch's own walls: its two cheeks and its floor, through the full
 // thickness of the dam, in the same concrete, with the arcology's floor
 // plates standing out of the cheeks every 8 m so the break reads as a
 // section through a city and not as a gap in a wall.
 if(d>0){const nzA=x=>zc(x)-2,nzB=(x,y)=>zc(x)+th_(y);
  for(const sg of [-1,1])FACE.push(gridSurface((u,v)=>{const y=lerp(NB,H,v),x=NX+sg*notchW(y);
    return[x,y,lerp(nzA(x),nzB(x,y),u)];},8,26,{uS:4,vS:12}));
  FACE.push(gridSurface((u,v)=>{const x=NX+(v*2-1)*notchW(NB);
    return[x,NB,lerp(nzA(x),nzB(x,NB),u)];},8,4,{uS:4,vS:2}));
  for(let y=NB+6;y<H-4;y+=8)for(const sg of [-1,1]){const x=NX+sg*notchW(y);
   const L=rr(3,11),zm=(nzA(x)+nzB(x,y))*.5,dep=th_(y);
   kput(BOXC(d),[x-sg*(L*.5-1),y,zm],qEuler(0,0,sg*rr(-.12,.05)),[L,1.2,dep*rr(.55,.9)],null);}
  // what came out of it, down the face and at the toe
  // (drawn below, once the canyon floor's height is known: each seated on its lowest points, core/ruins' rule; the draws
  // are made here, in their old order, so nothing after them moves)
  for(let i=0;i<46;i++){const t=Math.pow(rng(),1.4);
   const x=NX+rr(-50,50)*(.4+t),sc=rr(6,22)*(1-t*.3);
   const p=[x,sc*.3,zc(x)+th_(0)+4+rr(0,90)*t];
   SPILL.push({p:p,q:qEuler(rng()*3,rng()*3,rng()*3),s:[sc*rr(.8,1.8),sc*rr(.4,.8),sc*rr(.7,1.5)]});}}
 meshMerged(FACE,CONC(d),G);
 // THE ONE PLAN (theodiga-today, 2026-12-08: settlements/theodiga/src/8zz0-th-arc-shell.js): the clergy's levels are the plan's units,
 // drawn round their storeys by TH_ARC_SHELL; this builder leaves out what they inhabit (the crest's blocks, the fin heads, the inner
 // skin through the gallery, 382-400 m). Without that fragment (the theodiga target) nothing here changes, nor any draw from rng().
 const PLAN=d>0&&typeof TH_ARC_SHELL!=='undefined'&&typeof aikSlab==='function',PU=id=>PLAN?TH_ARC_SHELL.unit(id):null;
 const GAL=PLAN?TH_ARC_SHELL.unit('th.arc.gallery.10'):null;
 if(d>0)mesh(gridSurface((u,v)=>{const x=(u-.5)*SPAN,y=v*H;return[x,y,zc(x)+th_(y)-6];},48,20,
  {hole:(u,v)=>notch((u-.5)*SPAN,v*H)||(GAL&&v*H>GAL.y0-2&&(u-.5)*SPAN>GAL.x0-1&&(u-.5)*SPAN<GAL.x1+1)}),MAT.guts,G);
 // crest: light wells (arc of slots), residential arc, public centre dome, cultural domes. With the town (theodiga-today) the
 // crest is the clergy's inhabited levels (T-arc-1): its face-side windows are glazed and kept, not the ruin's dead ones
 // (with the plan, a block it inhabits is its shell: the windows stand in its wall, the strip that ran through its rooms goes)
 for(let k=-13;k<=13;k++){const x=k*22;const z=zc(x);const gone=d>0&&rng()<.15;if(notch(x,H-1)||notch(x+9,H-1)||notch(x-9,H-1))continue;const ks=(k>=0?'+':'')+k,pA=PU('th.arc.crest.'+ks+'A'),pB=PU('th.arc.crest.'+ks+'B');
  if(!pA){kput(BOXC(d),[x,H+9,z+8],null,[15,18,28],null);kput('boxD',[x,H+18.2,z+8],null,[9,.4,20],null);}if(!pB)kput(BOXC(d),[x,H+8,z+50],null,[18,16,22],null);for(let r=0;r<2;r++)for(let c=-1;c<=1;c++)kput(d>0&&!BORE?'winSmD':'winSmI',[x+c*5,H+5+r*6,z+(pB?61.4:61.2)],qFacing([0,0,1]),[2,2.4,1],null);
  if(!gone){const lit=d>0?rng()<.12:true;if(!pA)kput('strip',[x,H+12.6,z+10],qEuler(0,Math.PI/2,0),[16,1,1],lit?CYAN:DEAD);}}
 // THE DOME ON THE WATER (the owner, 2026-11-11): with targets/theodiga's fragments on the page, the great dome
 // (THEODOME, drawn at the end of this builder) takes the public dome inside it as its hall. Without them the
 // crest keeps its old low public dome, below.
 const DOME=typeof THEODOME!=='undefined';
 /* (with the plan the B blocks are lived in to their roof: the cultural domes, which stood 4 m down into the solid blocks, sit on it) */
 const CREST_TOP_B=(()=>{const u=PU('th.arc.crest.+4B');return u?u.y0+u.n*u.h:H+12;})();
 if(!DOME)mesh(lathe({rFn:y=>44*Math.pow(clamp(1-Math.pow(y/26,2),0,1),.55),H:26,flutes:24,amp:.06,sharp:2,nu:96,nv:14,hole:(u,y)=>Math.cos(u*TAU*24)<.3&&y>3&&y<22||(d>0&&fbm(u*4,y*.1,2310,2)<.3)}),skin,G,0,H+12,zc(0)+20);
 if(DOME){}else if(d===0)mesh(lathe({rFn:y=>42*Math.pow(clamp(1-Math.pow(y/26,2),0,1),.55),H:26,nu:48,nv:10}),MAT.glass,G,0,H+12,zc(0)+20);else mesh(lathe({rFn:y=>40*Math.pow(clamp(1-Math.pow(y/26,2),0,1),.55),H:26,nu:48,nv:10}),MAT.dark,G,0,H+12,zc(0)+20);
 // the six cultural domes; in the ruin the one the Notch reaches (x -170: its rim over the break) went down with the crest
 // (the owner, 2026-11-16: "the dome in the center here hangs precariously"), as the crest's blocks over it did (above)
 for(const s of [-1,1])for(let k=0;k<3;k++){const x=s*(90+k*40);if(notch(x,H-1)||notch(x-16,H-1)||notch(x+16,H-1))continue;mesh(lathe({rFn:y=>15*Math.pow(clamp(1-Math.pow(y/12,2),0,1),.5)+.01,H:12,flutes:12,amp:.08,nu:36,nv:8,hole:holeFn(d*.7,2320+k,null,2.5)}),skin,G,x,PLAN?CREST_TOP_B:H+12,zc(x)+40);}
 // the cruciform on the downstream face: upper residential fins, learning-centre beam, lower splayed fins, central spine
 const zf=y=>zc(0)+th_(y);const fins=[];for(let k=-3;k<=3;k++)fins.push([k*46,244,H+10,30,d>0&&(k===2)]);for(let k=-2.5;k<=2.5;k++)fins.push([k*52,50,214,34,d>0&&(k===-1.5)]);
 // (with the plan, an inhabited head is its shell from its first floor up (hd.y0, 368.4 m on the fin's slab there): the fin's
 // box, its dark core and its slabs stop under it, its cells stand off the shell's wall and only where the head is, its cap on the roof)
 fins.forEach((f,i)=>{const [x,y0,y1,w,broken]=f;const top=broken?lerp(y0,y1,.45):y1;const L=top-y0;const cy=(y0+top)/2;const zz=zf(cy);const splay=y0<100?.06:0;
  const q=qEuler(0,0,x>0?-splay:splay);const prot=y0<100?50:44;const hd=y0>100&&!broken?PU('th.arc.fin.'+(x>=0?'+':'')+x):null,yb=hd?hd.y0-.3:top;
  kput(BOXC(d),[x+(x>0?1:-1)*splay*20,(y0+yb)/2,zz+prot/2-4],q,[w,yb-y0,prot],null);kput('boxD',[x+(x>0?1:-1)*splay*20,(y0+yb)/2,zz+prot/2-4],q,[w-1.5,yb-y0+.5,prot-1.5],null);
  for(let yy=y0+4;yy<top-2;yy+=8)if(!hd||yy<=hd.y0)kput(BOXC(d),[x+(x>0?1:-1)*splay*20,yy,zz+prot/2-3],q,[w+1.5,.8,prot+1],null);
  // mosaic of cells on the fin faces (the Soleri hieroglyph texture)
  // MOSAIC. Cells used to be scattered by a flat coin-flip, which reads as
  // noise. Soleri's facades are a hieroglyph: cells clump into patches and run
  // in bands, with occasional double-height openings and whole blank panels.
  // fbm supplies the patches, a sine the banding, and the two are mixed.
  for(let yy=y0+6;yy<top-4;yy+=5)for(const s of [-1,1]){const n=Math.round(prot/5);
   const cv=(yy-y0)/Math.max(1,top-y0);
   for(let c=0;c<n;c++){const cu=(c+.5)/n;
    const patch=fbm(cu*3.4+i*2.3,cv*6.5,2340+i,3);
    const band=Math.abs(Math.sin(cv*Math.PI*5.5+fbm(cu*2.2,0,2341,2)*3.4));
    const m=patch*.70+band*.30;
    if(m<.47)continue;
    const tall=m>.745;                       // a taller opening where the mosaic is densest
    const lit=d>0?rng()<.05:rng()<.55;
    const z=zz-4+(c+.5)*prot/n,cx=x+s*(w/2+.15+(hd&&yy>=yb?.4:0))+(x>0?1:-1)*splay*20;
    if(hd&&yy>=yb&&(z<hd.z0+2||z>hd.z1-2))continue;
    kput('cell',[cx,yy+(tall?1.1:0),z],qFacing([s,0,0]),[3.6,tall?5.2:3,1],
     lit?(m>.62?WARM:CYAN).clone().multiplyScalar(rr(.4,.95)):(d>0?DEAD:new THREE.Color(0x1a2a3a)));}}
  if(broken){rubbleRing(x*1.5,0,zf(0)+40+Math.abs(x)*.3,10,60,60,3);}else if(hd){const yr=hd.y0+hd.n*hd.h;kput(BOXC(d),[x,yr+1,(hd.z0+hd.z1)/2],null,[w+2,2,hd.z1-hd.z0+2],null);}else{kput(BOXC(d),[x,top+1,zz+prot/2-4],null,[w+2,2,prot+2],null);if(y0>100&&d===0)kput('finial',[x,top+6,zz+prot/2-4],null,[2.5,4,2.5],null);}});
 // LIGHT TUNNELS. A dam this deep has no daylight anywhere behind its face, so
 // shafts are driven back through the mass from the downstream elevation and up
 // to the crest. Each reads as a lit throat ringed by a collar on the face, with
 // its matching slot cut in the crest deck directly above.
 const TUN=[];
 TUNS.forEach(t=>{const tx=t.x,ty=t.y,R0=t.R;
  // the face BULGES: zc(x) runs from -140 at mid-span to 0 at the abutments, so
  // the tunnel z comes from zc(tx), not zf() which is only true at x=0.
  const tz=zc(tx)+th_(ty);
  // An OPEN tube: the kit's 'tube' is a CAPPED CylinderGeometry and built a
  // closed drum whose flat end cap was all you saw. lathe() is open-ended.
  TUN.push(lathe({rFn:()=>R0,H:34,nu:14,nv:2}).rotateX(-Math.PI/2).translate(tx,ty,tz+2));
  kput(d>0?'ringR':'ringW',[tx,ty,tz+1.2],null,[R0*1.22,R0*1.22,2.6],null);
  if(!t.blocked){const lit=d>0?rng()<.14:true;
   // recessed a little way inside the collar: a plate on the axis is only
   // visible looking straight down the bore, and nothing views this face square-on
   kput('dot',[tx,ty,tz-9],qFacing([0,0,1]),[R0*1.14,R0*2.29,1],
    lit?CYAN.clone().multiplyScalar(rr(.55,1)):DEAD);}
  if(!(notch(tx,H-1)||notch(tx-5,H-1)||notch(tx+5,H-1))){
    /* (with the plan, over an inhabited A block the slot lies on its roof, the plan's top, not on the ruin's block at 418) */
    let ys=H+18.4;if(PLAN)for(const kk of [Math.floor(tx/22),Math.ceil(tx/22)]){const u=PU('th.arc.crest.'+(kk>=0?'+':'')+kk+'A');if(u&&Math.abs(tx-kk*22)<(u.x1-u.x0)/2+3.75)ys=Math.min(ys,u.y0+u.n*u.h+.3);}
    kput('boxD',[tx,ys,zc(tx)+8],null,[7.5,.6,26],null);}});   // its slot on the crest (none where the crest fell: it hung in the air over the Notch)
 meshMerged(TUN,d>0?MAT.guts:MAT.dark,G);
 // learning-centre beam (horizontal), and the spine
 const by=228;kput(BOXC(d),[0,by,zf(by)+18],null,[340,26,44],null);kput('boxD',[0,by,zf(by)+18],null,[338,24,42],null);
 for(let k=-16;k<=16;k++){if(k%2)continue;const lit=d>0?rng()<.1:true;kput('strip',[k*10,by+4,zf(by)+40.2],null,[8,1,1],lit?CYAN:DEAD);if(d===0)kput('pane',[k*10,by-3,zf(by)+40.3],null,[9,9,1],null);else if(rng()<.5)kput('paneD',[k*10,by-3,zf(by)+40.3],null,[9,9,1],null);}
 // (an empty loop body used to sit here: it computed a y and discarded it)
 mesh(gridSurface((u,v)=>{const y=v*(by-13);const w=14;return[(u-.5)*w,y,zf(y)+38];},4,40,{uS:2,vS:20,hole:holeFn(d*.7,2330,null,1.5)}),MAT.dark,G);
 for(let y=10;y<by-13;y+=9){const lit=d>0?rng()<.12:true;kput('strip',[0,y,zf(y)+38.3],null,[12,1,1],lit?CYAN:DEAD);}
 for(const s of [-1,1])kput(BOXC(d),[s*8,(by-13)/2,zf((by-13)/2)+36],qEuler(-Math.atan2(110,H),0,0),[2.5,by-13,6],null);
 // base: production/utilities blocks, outlets with waterfalls, the park in the canyon floor
 for(let k=-4;k<=4;k++){const x=k*48;if(Math.abs(k)<2)continue;kput(BOXC(d),[x,14,zf(14)+22],null,[38,28,48],null);kput('boxD',[x,14,zf(14)+22],null,[36,26,46],null);for(let j=0;j<3;j++)kput('archOpen',[x-12+j*12,6,zf(14)+46.5],qFacing([0,0,1]),[1,.9,1.5],null);
  kput(d>0?'pipeR':'pipe',[x,30,zf(30)+30],null,[1.2,40,1.2],null);}
 // WTR: Theodiga's page draws all its water on core/water (targets/theodiga/90w, the owner, 2026-11-15: "make sure this
 // build is on core/water"): the lake, the outlets' falls, the cascade and the river are records handed to it below, and
 // none of the kit's own water meshes is drawn. A page without that fragment keeps them.
 const WTR=typeof THEOWATER!=='undefined';
 for(const s of [-1,1]){const x=s*40;kput('tube',[x,26,zf(26)+2],null,[9,12,9],null);
  if(d===0&&!WTR)mesh(gridSurface((u,v)=>{const y=lerp(26,2,v);return[x+(u-.5)*14*(1+v*.8),y,zf(26)+6+v*20+v*v*20];},8,12,{}),MAT.spray,G);}
 // THE RIVER (the owner, 2026-11-15: "there should still be a river/cascade passing through the broken dam"). In the
 // ruin the lake stands at the Notch's sill and pours over it down the face (below); on the canyon floor the river runs
 // from the plunge pool to the page's edge in a channel cut into the mud. The scene's ground plane is at 0, so the river
 // is its own ribbon at 1 m, its edges tucked under the channel's banks. The intact dam keeps its outlets' spray.
 const RIVX=z=>NX+(z-zf(0)-70)/500*90+22*Math.sin((z-zf(0)-70)/115);
 const RIVW=z=>15+6*clamp((z-zf(0)-60)/200,0,1);
 const chan=(x,z)=>d>0?clamp(1-Math.pow((x-RIVX(z))/(RIVW(z)+5),2),0,1):0;
 const floorY=(x,z)=>{const u=x/(SPAN-40)+.5,v=(z-zf(0)-60)/500,c=chan(x,z);
  return(1.5+3*fbm(u*6,v*6,2400,2)+(z>zf(0)+120?0:-1.5))*(1-c)-1.5*c;};
 mesh(gridSurface((u,v)=>{const x=(u-.5)*(SPAN-40),z=zf(0)+60+v*500;return[x,floorY(x,z),z];},d>0?120:40,d>0?100:30,{}),d>0?MAT.mud:MAT.lawn,G);
 // the Notch's spill, seated: the centre at the ground (the floor's mud, never under the scene's plane at 0) plus the
 // piece's half-height as turned (|R10| sx/2 + |R11| sy/2 + |R12| sz/2), sunk 0.3 m
 {const M=new THREE.Matrix4(),z0=zf(0)+60;
  for(const b of SPILL){const x=b.p[0],z=b.p[2],e=M.makeRotationFromQuaternion(b.q).elements;
   const g=z>=z0&&z<=z0+500&&Math.abs(x)<(SPAN-40)/2?Math.max(floorY(x,z),0):0;
   b.p[1]=g+(Math.abs(e[1])*b.s[0]+Math.abs(e[5])*b.s[1]+Math.abs(e[9])*b.s[2])/2-.3;
   kput(BOXC(d),b.p,b.q,b.s,null);}}
 if(!WTR)mesh(gridSurface((u,v)=>{const x=(u-.5)*(SPAN-60),z=zf(0)+56+v*520;return[x,-1+0*u,z];},4,4,{}),MAT.water,G).position.y=0;
 if(d>0&&!WTR){mesh(gridSurface((u,v)=>{const z=zf(0)+62+v*510;return[RIVX(z)+(u-.5)*2*RIVW(z),1,z];},4,60,{uS:4,vS:40}),MAT.water,G);
  mesh(gridSurface((u,v)=>{const a=u*TAU,r=v*30;return[NX+r*Math.cos(a),1.05,zc(NX)+th_(0)+14+r*.7*Math.sin(a)];},24,4,{}),MAT.water,G);}
 // the park's trees go through the shared VEG.tree (leaf cards) -- they were a
 // trunk box with a 'moss' blob on top, which from every preset read as 60
 // green lollipops standing on the lawn. In the ruin a tree that would stand in the river moves to its bank: the
 // draws are the same, so nothing after them moves.
 for(let i=0;i<60;i++){let x=rr(-280,280);const z=zf(0)+rr(90,540);if(chan(x,z)>0)x=RIVX(z)+(x<RIVX(z)?-1:1)*(RIVW(z)+8);VEG.tree(x,1,z,i%3,rr(6,14));}
 // reservoir behind (full when intact; silted when ruined, held at the Notch's sill and spilling through it)
 const WL=d>0?NB+1:378;if(!WTR)mesh(gridSurface((u,v)=>{const x=(u-.5)*(SPAN+80),z=-700+v*(700+zc(x)-6);return[x,WL,z];},32,16,{}),MAT.water,G);
 // the silt banks up against the dam, but the river keeps its way open to the Notch
 const bedY=(x,z)=>{const u=x/(SPAN+40)+.5,v=clamp((z+700)/(700+zc(x)-2),0,1);
  return WL-6+(30*fbm(u*5,v*5,2500,2)-18*Math.exp(-Math.pow((x-NX)/45,2)))*v*v;};
 if(d>0)mesh(gridSurface((u,v)=>{const x=(u-.5)*(SPAN+40),z=-700+v*(700+zc(x)-2);return[x,bedY(x,z),z];},48,24,{uS:20,vS:20}),MAT.mud,G);
 // THE CASCADE: the lake over the Notch's sill, through the Notch and down the battered face to the canyon floor, a sheet
 // of white water that widens as it falls and stands off the face where it leaves the lip; its spray at the foot.
 if(d>0&&!WTR){const wN=notchW(NB)-1.5;
  mesh(gridSurface((u,v)=>{const x=NX+(u-.5)*2*wN;return[x,WL,lerp(zc(x)-2,zc(x)+th_(NB),v)];},6,8,{}),MAT.water,G);
  mesh(gridSurface((u,v)=>{const y=lerp(WL,0,v),w=wN+10*v,x=NX+(u-.5)*2*w;
   return[x,y,zc(x)+th_(y)+1.5+6*Math.sin(Math.PI*clamp(v*10,0,1))+2.5*fbm(u*6,v*24,2420,2)];},12,72,{uS:4,vS:30}),MAT.spray,G);
  mesh(lathe({rFn:y=>30*Math.sqrt(clamp(1-Math.pow(y/24,2),0,1))*(1+.15*fbm(y*.2,0,2421,2)),H:24,nu:28,nv:8}),MAT.spray,G,NX,0,zc(NX)+th_(0)+12);}
 // ruin: cracks, moss on the face, rubble at the toe
 // decay read off the structure rather than sprayed in rings
 /* (with the plan, the moss, vines and stains this scatters over the crest deck and the face are taken out again where they fall in a unit's
    rooms: after the draws, so nothing from rng() moves) */
 const DRESS=['moss','vine','stain'],MK={};if(PLAN)for(const nm of DRESS)MK[nm]=KIT.items[nm]?KIT.items[nm].length:0;
 if(d>0){mossOnSurface(FACE,0,0,0,140,2.6);vinesFromLedge(FACE,0,0,0,60,26);stainsFromLedge(FACE,0,0,0,70,22);
  mossOnSurface(ROCK,0,0,0,120,3.4);
  scatterMoss(0,2,zf(0)+200,0,300,120,3);rubbleRing(0,2,zf(0)+70,20,220,120,4);vinesOnRing(0,H+12,zc(0)+10,60,20,60);for(let k=0;k<30;k++)kput('vine',[rr(-300,300),rr(120,H),zf(200)+2],qEuler(rr(-.05,.05),0,0),[1.5,rr(15,60),1.5],null);}
 if(PLAN)for(const nm of DRESS){const it=KIT.items[nm];if(!it)continue;const keep=it.slice(0,MK[nm]);
  for(let i=MK[nm];i<it.length;i++){const o=it[i],x=o.p[0]-KOFF[0],y=o.p[1]-KOFF[1],z=o.p[2]-KOFF[2],hy=(typeof o.s==='number'?o.s:o.s[1])/2;let hit=false;
   for(let k=0;k<=6&&!hit;k++)hit=TH_ARC_SHELL.inside(x,y-2*hy+k*hy/2,z,1);
   if(hit){const t=tcur();if(t){t.inst--;t.tris-=ktri(nm);}}else keep.push(o);}
  KIT.items[nm]=keep;}
 figures(0,zf(0)+200,10,60);
 // last, so its records draw nothing from rng() ahead of the dam's own decay and figures
 /* the Dome as the faith keeps it today (the pilgrims' stairs, the re-glazed frame), with the town: 8ay4-th-dome-today.js */
 if(DOME)THEODOME.draw(G,d,{gx:gx,gz:gz,H:H,SPAN:SPAN,BOW:140,CREST:50,zc:zc,WL:WL,today:BORE&&typeof thDomeToday!=='undefined'?thDomeToday:null});
 if(WTR)THEOWATER.dam(d,{gx:gx,gz:gz,H:H,SPAN:SPAN,WL:WL,NX:NX,NB:NB,wN:notchW(NB)-1.5,zc:zc,th:th_,zf:zf,
  RIVX:RIVX,RIVW:RIVW,floorY:floorY,bedY:bedY,outlets:[-40,40]});
 // THE TOWN on the east rim (theodiga-today: settlements/theodiga/src/8ay1-th-town.js, read in place), beside the ruin only
 // the ways down from it (T-town-3) hang on the east wall as DRAWN: its face at the grid's nodes (118 along the canyon, 38 up
 // it), bilinear between them; the canyon floor downstream (the mud, the scene's plane beyond it) and the silt upstream
 /* the plan's shells round the clergy's storeys (src/8zz0-th-arc-shell.js), in the dam's frame; no rng() */
 /* THE WORLD'S EXPORT (theodiga-today ?thworld=1: settlements/theodiga/world, TH_WORLD in its 89z-rows.js): the open world draws the
    shells and the clergy's rooms at its own scale (full-size storeys in the 0.7 dam) and lays the town on its own rim, so the
    page leaves out the shells, the town and everything the town's drawer draws (the ways down, the works, the people) */
 const THW=typeof TH_WORLD!=='undefined'&&TH_WORLD;
 if(PLAN&&!THW)TH_ARC_SHELL.draw({kput:(n,p,qq,sc)=>kput(n,p,qq,sc,null),wall:BOXC(d),slab:aikSlab,mesh:g=>meshMerged(g,CONC(d),G)});
 if(d>0&&!THW&&typeof thTownDraw==='function'){const NU=118,NV=38,FC=new Map(),node=(i,j)=>{const k=i*64+j;let f=FC.get(k);if(f==null){f=EAST(i/NU,j/NV);FC.set(k,f);}return f;};
  const wall=(z,y)=>{const u=clamp((z+700)/1300,0,1)*NU,v=clamp(y/CH,0,1)*NV,i=Math.min(NU-1,Math.floor(u)),j=Math.min(NV-1,Math.floor(v)),a=u-i,b=v-j;
   return (node(i,j)*(1-a)+node(i+1,j)*a)*(1-b)+(node(i,j+1)*(1-a)+node(i+1,j+1)*a)*b;};
  const z0=zf(0)+60,floor=(x,z)=>z>=z0&&z<=z0+500&&Math.abs(x)<(SPAN-40)/2?Math.max(floorY(x,z),0):0;
  /* the bore's headwall: its front 1 m proud of the nearest the drawn wall comes over the mouth and its margins (z +-15, up to
     26 m), its back 2 m past the farthest the wall falls back there, so the hole is inside it */
  let bore=null;if(BORE){let lo=1e9,hi=-1e9;for(let z=BOREZ-15;z<=BOREZ+15;z+=1.5)for(let y=0;y<=26;y+=1.5){const f=wall(z,y);lo=Math.min(lo,f);hi=Math.max(hi,f);}
   bore={x:lo-1,back:hi+2,z:BOREZ};}
  /* and for the works below (T-town-4): where the floor is drawn, the river on it, the dam's upstream face, the Dome's piers */
  thTownDraw(gx,gz,{wall,floor,bed:(x,z)=>Math.abs(x)<=(SPAN+40)/2?bedY(x,z):WL-6,WL,crest:{x:300,z0:4,z1:28,y:H},zc,
   floorZone:{x1:(SPAN-40)/2,z0:z0,z1:z0+500},river:{x:RIVX,w:RIVW},face:x=>Math.abs(x)<=SPAN/2?zc(x):0,dome:{x:0,z:zc(0)-65,r:165},bore});}
 KOFF=[0,0,0];return G;}

