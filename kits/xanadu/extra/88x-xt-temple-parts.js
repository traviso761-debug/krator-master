/* ================================================================= XANADU: modular temples, the parts (PLAN-MODULAR-TEMPLES.md section 3)
   [draw]. XT_DRAW[part](c) draws one part of a temple record (88w, XTEMPLE); the part's metadata is the record's (XTEMPLE.PARTS),
   this file only draws, on the kit's own helpers (72-xa-helpers.js), so a door stays a core/door leaf and a window real glass.
   The contexts, in the def's local frame (origin the lot's centre on the ground, +x right, +z front):
     a crown    c = {x, z, y (the sanctum's top), w, d (its top plan), H (the crown's height, from the record), T, col}
     a front    c = {x, z (the face the way in stands on), y (its floor), w, h (the mass behind it), T, col}
     a flanker  c = {x, z, y (its foot), top (its top, from XTEMPLE.heights), roof (it sits on a roof corner), T, col}
     a window   c = {x, z, ry (the point on the wall face and the face's outward yaw), y (the level's floor), h (the level's
                height), bw (the bay's width), hi (a high window: a tall room's upper wall), T, col}
   col (xtCols, 88xb): wall, hall (the sanctum's colour: the Order's), band, trim, gold, stone, tim, dark, cloth, roof, white.
   Every part is registered (vnReg) before it draws. The helpers' own picks run on the temple's reseed (88xb). */
const XT_DRAW={};
/* Matte paint (the owner, 2026-12-07: "those look a bit too shiny"). The kit's flat paint (MAT.xPaint: no map, roughness 0.72)
   takes a sheen across a broad face: a roof, a column, a dais. The temples paint on the kit's wash instead (its plaster map,
   roughness 0.96), tinted, and stand their columns in it; gilt stays metal only where it is small. */
const XT_MATTE='xWashB',XT_SHAFT='xDrumW';
/* a flat roof as the kit's (xnFlatRoof), but open: the slab, an earth deck, a parapet of four walls with a coping on each, where
   the kit lays one painted lid over the whole roof. o: {band (a colour: the twig band under it), gold, parapet (m, or false),
   corner ('gold')}. Returns the parapet's top. */
function xtFlatRoof(x,y,z,w,d,ry,c,o){o=o||{};if(o.band)xnBand(x,y-.75,z,w,d,0,.75,o.band===true?null:o.band,{gold:o.gold,ring:true});
 vB('xWashB',x,y,z,w+.24,.3,d+.24,0,c);vB('xEarthB',x,y+.3,z,w-.36,.05,d-.36,0,xC(0xa89a80));
 const ph=o.parapet===false?0:(o.parapet==null?.6:o.parapet),t=.3,yy=y+.3,cap=c.clone().multiplyScalar(.84);
 if(ph)for(const s of[-1,1]){const pz=z+s*((d+.24)/2-t/2),px=x+s*((w+.24)/2-t/2);
  vB('xWashB',x,yy,pz,w+.24,ph,t,0,c);vB('xWashB',px,yy,z,t,ph,d+.24-2*t,0,c);vB('xWashB',x,yy+ph,pz,w+.3,.07,t+.06,0,cap);vB('xWashB',px,yy+ph,z,t+.06,.07,d+.24-2*t,0,cap);}
 if(o.corner==='gold')for(const sx of[-1,1])for(const sz of[-1,1]){const px=x+sx*(w/2-.1),pz=z+sz*(d/2-.1);vB('xWashB',px,yy+ph,pz,.5,.3,.5,0,xC(XPAL.white));vBall('xGold',px,yy+ph+.55,pz,.24,xC(xPick(XPAL.gold)));}
 return yy+ph;}
const xtReg=(name,x,z,r,h)=>vnReg(name,x,z,r,h);
/* a painted disc on a face: (x,z) on the face, y its centre, ry outward, r its radius, o metres out of the wall */
function xtDisc(item,x,y,z,ry,r,o,c){const p=loc(x,z,0,o,ry);kput(item,[p[0],y,p[1]],qEuler(0,ry,0).multiply(qEuler(Math.PI/2,0,0)),[r,.06,r],c);}
/* a finial: a gilt pole, a bulb and a ball, fh high from y */
function xtFinial(x,y,z,fh,col){vPst('xColG',x,y-.1,z,.07,fh*.55,col.gold);kput('xBulbG',[x,y+fh*.3,z],null,[fh*.16,fh*.45,fh*.16],col.gold);vBall('xGold',x,y+fh*.86,z,Math.max(.1,fh*.1),col.gold);}
/* the flat roof a crown stands on: the band the record chose under it, a low parapet, gilt corners; returns the deck */
function xtCrownDeck(c,parapet){const b=c.T.slots['sanctum.band'],o={parapet:parapet==null?.45:parapet,corner:'gold'};
 if(b==='kemar'){o.band=c.col.band;o.gold=true;}
 else if(b==='script')xvFr(c.x,c.y-.85,c.z,c.w+.14,.7,c.d+.14,0);
 else if(b==='paint')vB(XT_MATTE,c.x,c.y-.6,c.z,c.w+.12,.45,c.d+.12,0,c.col.trim);
 xtFlatRoof(c.x,c.y,c.z,c.w,c.d,0,c.col.hall,o);return c.y+.35;}

/* ---------------------------------------------------------------- the crowns (over the sanctum) */
/* the gilt roof, one to three tiers: each a painted frame under a gilt hip roof with flared corners; fitted to the record's height */
function xtGyaphib(c,n){xtReg(XTEMPLE.PARTS[c.T.slots.crown].name+' (crown)',c.x,c.z,Math.max(c.w,c.d)/2,c.y+c.H);
 let y=xtCrownDeck(c),w=Math.min(c.w*.66,11),d=Math.min(c.d*.66,9);const each=(c.H-.35-.9)/n;
 for(let i=0;i<n;i++){const fh=each*.42,rise=Math.max(.6,each*.58-.35);
  vB(XT_MATTE,c.x,y,c.z,w-.5,fh,d-.5,0,i%2?c.col.trim:c.col.hall);
  /* the frame's windows: a dark band between painted posts */
  for(const s of[-1,1]){vB('vDarkB',c.x,y+fh*.3,c.z+s*(d-.5)/2,w-1.1,fh*.45,.06,0);vB('vDarkB',c.x+s*(w-.5)/2,y+fh*.3,c.z,.06,fh*.45,d-1.1,0);}
  xnEave(c.x,y+fh-.6,c.z,w-.5,d-.5,0,c.col.tim,.45);
  const top=xnGiltRoof(c.x,y+fh,c.z,w,d,0,{frame:0,rise,over:.9,noStair:true});
  y=top-rise*.62;w*=.62;d*=.62;if(i===n-1)xtFinial(c.x,top-.1,c.z,.9,c.col);}}
XT_DRAW.gyaphib1=c=>xtGyaphib(c,1);XT_DRAW.gyaphib2=c=>xtGyaphib(c,2);XT_DRAW.gyaphib3=c=>xtGyaphib(c,3);
/* the onion dome: a white drum, a gilt collar of points, the bulb in the Order's colour, a tall finial */
XT_DRAW.onion=c=>{const sw=Math.min(c.w,c.d),r=sw*.36,dh=sw*.16,bh=c.H-.35-dh-sw*.2;xtReg('onion dome (crown)',c.x,c.z,r*1.2,c.y+c.H);
 let y=xtCrownDeck(c,.4);kput('xDrumW',[c.x,y,c.z],null,[r*.98,dh,r*.98],c.col.white);
 for(let k=0;k<8;k++){const a=k/8*TAU+Math.PI/8,p=loc(c.x,c.z,0,r*.98,a);xnArch('xArchS',p[0],y+dh*.15,p[1],a,r*.36,dh*.7,.12,c.col.stone);}
 y+=dh;kput('xDiscG',[c.x,y+.06,c.z],null,[r*1.08,.12,r*1.08],c.col.gold);
 for(let k=0;k<16;k++){const a=k/16*TAU;kput('xConeG',[c.x+Math.sin(a)*r*1.02,y+.1,c.z+Math.cos(a)*r*1.02],null,[r*.13,r*.42,r*.13],c.col.gold);}
 kput('xBulbT',[c.x,y+.1,c.z],null,[r,bh,r],c.col.dome);xtFinial(c.x,y+.1+bh-.15,c.z,sw*.22,c.col);};
/* the tiled dome on a windowed drum */
XT_DRAW.tiledome=c=>{const sw=Math.min(c.w,c.d);xtReg('tiled dome (crown)',c.x,c.z,sw*.42,c.y+c.H);
 const y=xtCrownDeck(c,.4);xnDome(c.x,y,c.z,sw*.4,'T',{drum:sw*.2,drumItem:'xDrumM',c:c.col.dome,fin:Math.max(.8,c.H-.35-sw*.7)});};
/* the lantern: a timber gallery of windows under a wide eave, the Order's lookout */
XT_DRAW.lantern=c=>{xtReg('lantern gallery (crown)',c.x,c.z,Math.max(c.w,c.d)/2+1.3,c.y+c.H);
 let y=c.y;vB('xWashB',c.x,y,c.z,c.w+.24,.3,c.d+.24,0,c.col.hall);y+=.3;
 const w=c.w*.9,d=c.d*.9,gh=2.5;
 xnEave(c.x,y-.5,c.z,w,d,0,c.col.tim,.55);vB('vWood',c.x,y,c.z,w+1.1,.12,d+1.1,0,c.col.tim);
 /* the rail round the gallery's walk, the body, its row of windows on every face */
 for(const s of[-1,1]){vB(XT_MATTE,c.x,y+.85,c.z+s*(d/2+.5),w+1.1,.08,.08,0,c.col.trim);vB(XT_MATTE,c.x+s*(w/2+.5),y+.85,c.z,.08,.08,d+1.1,0,c.col.trim);}
 for(const sx of[-1,1])for(const sz of[-1,1])vB(XT_MATTE,c.x+sx*(w/2+.5),y+.12,c.z+sz*(d/2+.5),.1,.8,.1,0,c.col.trim);
 vB(XT_MATTE,c.x,y+.12,c.z,w,gh,d,0,c.col.dark);
 const nx=Math.max(2,Math.round(w/1.3)),nz=Math.max(2,Math.round(d/1.3));
 for(const s of[-1,1]){for(let i=0;i<nx;i++)vnWin(c.x-w/2+w*(i+.5)/nx,y+.95,c.z+s*d/2,s>0?0:Math.PI,.7,1.15,'glass',XT_MATTE,c.col.trim);
  for(let j=0;j<nz;j++)vnWin(c.x+s*w/2,y+.95,c.z-d/2+d*(j+.5)/nz,s*Math.PI/2,.7,1.15,'glass',XT_MATTE,c.col.trim);}
 y+=.12+gh;xnEave(c.x,y-.55,c.z,w,d,0,c.col.tim,.8);
 const rise=Math.max(.8,c.H-.3-.12-gh-.9);vnHipRoof('xHipT',c.x,y+.35,c.z,w,d,rise,0,c.col.roof,1.3);
 for(const sx of[-1,1])for(const sz of[-1,1])kput('xArmG',[c.x+sx*(w/2+.95),y+.3,c.z+sz*(d/2+.95)],qEuler(0,xnCornerYaw(0,sx,sz),0),[1.1,.7,.3],c.col.gold);
 xtFinial(c.x,y+.35+rise-.15,c.z,.9,c.col);};
/* a crest of chhatris: one great kiosk, a lesser at each corner */
XT_DRAW.chhatri=c=>{const sw=Math.min(c.w,c.d);xtReg('crest of chhatris (crown)',c.x,c.z,sw/2,c.y+c.H);
 const y=xtCrownDeck(c,.5),r=sw*.17,h=c.H-.35-r*1.2-.3;
 xnChhatri(c.x,y,c.z,r,Math.max(1.6,h),c.col.stone,c.col.dome,8);
 for(const sx of[-1,1])for(const sz of[-1,1])xnChhatri(c.x+sx*(c.w/2-r*.8),y,c.z+sz*(c.d/2-r*.8),r*.5,Math.max(1.3,h*.6),c.col.stone,c.col.dome,6);};
/* the conical roof: a timber brim, a slate cone, a pole and its cloth */
XT_DRAW.conical=c=>{const r=Math.max(c.w,c.d)/2+.5;xtReg('conical roof (crown)',c.x,c.z,r,c.y+c.H);
 vB('xWashB',c.x,c.y,c.z,c.w+.24,.3,c.d+.24,0,c.col.hall);xnEave(c.x,c.y-.25,c.z,c.w,c.d,0,c.col.tim,.5);
 kput('xDiscS',[c.x,c.y+.4,c.z],null,[r*1.06,.2,r*1.06],xC(0x4a5560));kput('xConeT',[c.x,c.y+.5,c.z],null,[r,c.H-1.4,r],xC(0x6a7886));
 xtFinial(c.x,c.y+c.H-1.0,c.z,.9,c.col);};
/* the toron spire (the History Monks'): a tapering mud spire stuck with timber stakes */
XT_DRAW.toron=c=>{const sw=Math.min(c.w,c.d),bw=sw*.46;xtReg('toron spire (crown)',c.x,c.z,bw,c.y+c.H);
 const y=xtCrownDeck(c,.5),h=c.H-.35-.9,S=xnStack(c.x,y,c.z,bw,bw,0,[h*.3,h*.26,h*.22],c.col.hall,'earth',false);
 kput('xConeW',[c.x,S.y,c.z],null,[S.w*.52,h*.22,S.w*.52],c.col.hall);
 for(let k=0;k<3;k++){const yy=y+h*(.14+k*.26),half=bw*(1-.1*(k+1))/2;
  for(const s of[-1,1])for(const u of[-.5,.5]){vBeam([c.x+u*half,yy,c.z+s*half],[c.x+u*half,yy,c.z+s*(half+.6)],.07,c.col.dark);vBeam([c.x+s*half,yy,c.z+u*half],[c.x+s*(half+.6),yy,c.z+u*half],.07,c.col.dark);}}
 xtFinial(c.x,S.y+h*.22-.2,c.z,.9,c.col);};
/* the beacon's lamp room: glass between gilt posts, the lamp inside, a gilt cap */
XT_DRAW.beacon=c=>{xtReg('beacon lamp room (crown)',c.x,c.z,Math.max(c.w,c.d)/2,c.y+c.H);
 let y=xtCrownDeck(c,.9);const w=Math.min(c.w,c.d)*.52,gh=2.6;
 vB(XT_MATTE,c.x,y,c.z,w+.5,.5,w+.5,0,c.col.hall);y+=.5;
 for(const sx of[-1,1])for(const sz of[-1,1])vPst('xColG',c.x+sx*w/2,y,c.z+sz*w/2,.09,gh,c.col.gold);
 for(const s of[-1,1]){vB('vWinLit',c.x,y,c.z+s*w/2,w-.16,gh,.05,0);vB('vWinLit',c.x+s*w/2,y,c.z,.05,gh,w-.16,0);}
 vPst('xColG',c.x,y,c.z,.16,.9,c.col.gold);vBall('vBulb',c.x,y+1.35,c.z,.42);
 y+=gh;vB('xGoldB',c.x,y,c.z,w+.4,.14,w+.4,0,c.col.gold);const rise=Math.max(.5,c.H-.35-.5-gh-.9);
 vnHipRoof('xHipG',c.x,y+.45,c.z,w,w,rise,0,c.col.gold,.5);xtFinial(c.x,y+.45+rise-.15,c.z,.8,c.col);};

/* ---------------------------------------------------------------- the fronts (the frame of the way in) */
const xtDoor=(c,w,h)=>{if(c.hollow){for(const s of[-1,1])vB(XT_MATTE,c.x+s*(w/2+.16),c.y,c.z+.02,.28,h+.2,.78,0,c.col.trim);vB(XT_MATTE,c.x,c.y+h,c.z+.02,w+.6,.28,.82,0,c.col.trim);return;}vnDoor(c.x,c.y,c.z+.02,0,w,h,XT_MATTE,c.col.trim,c.col.dark,false);};
XT_DRAW.portico=c=>{const w=Math.min(c.w-1.2,c.T.wealth==='temple'?11:6.5),h=Math.min(4.2,c.h-.2);xtReg('portico (front)',c.x,c.z+1.1,w/2,c.y+h+.5);
 xnPortico(c.x,c.y,c.z,0,w,2.1,h,c.col.wall,{band:true,valC:c.col.band,colC:c.col.hall,capC:c.col.trim});xtDoor(c,c.T.wealth==='temple'?2.2:1.6,Math.min(3.0,h-.9));
 if(c.w>7)for(const s of[-1,1])xnMural('xMosA',c.x+s*(w*.28),c.y+.5,c.z+.02,0,1.3,Math.min(2.2,h-1.4));
 xnRoundel(c.x,c.y+Math.min(3.5,h-.5),c.z+.02,0,.8);};
XT_DRAW.pishtaq=c=>{const w=Math.min(c.w*.62,c.T.wealth==='temple'?8:5),h=c.h+1.3;xtReg('pishtaq (front)',c.x,c.z+.4,w/2,c.y+h+2.4);
 xnIwan(c.x,c.y,c.z,0,w,h,.7,c.col.wall,{guldasta:true});};
/* the keyhole door: a moon over the door in a painted ring */
XT_DRAW.keyhole=c=>{const r=c.T.wealth==='temple'?1.5:1.1,dw=r*1.05,dh=2.1,cy=c.y+dh+r*.55;xtReg('keyhole door (front)',c.x,c.z,r+.4,cy+r+.4);
 xtDisc('xDisc',c.x,cy,c.z,0,r+.34,.04,c.col.band);xtDisc('xDisc',c.x,cy,c.z,0,r+.14,.07,c.col.gold);xtDisc('xDisc',c.x,cy,c.z,0,r,.1,xC(XPAL.black));
 for(const s of[-1,1])vB(XT_MATTE,c.x+s*(dw/2+.24),c.y,c.z+.1,.3,dh+r*.4,.16,0,c.col.band);
 xtDoor(c,dw,dh);vB(XT_MATTE,c.x,c.y+dh+r*1.55+.4,c.z+.2,r*2.6,.14,.4,0,c.col.tim);xnCorbels(c.x,c.y+dh+r*1.55+.4,c.z,0,r*2.4,5,c.col.tim,.6);};
/* an arcade across the front: an open walk of pointed arches under a flat roof */
XT_DRAW.arcade=c=>{const w=c.w-.6,h=Math.min(3.6,c.h-.5),n=Math.max(3,Math.round(w/2.6)|1);xtReg('arcade (front)',c.x,c.z+1.2,w/2,c.y+h+.6);
 xnArcade(c.x,c.y,c.z+2.1,0,w,h,n,'xArchW',c.col.wall,.5,{open:true});
 vB('xWashB',c.x,c.y+h+.16,c.z+1.15,w+.2,.3,2.4,0,c.col.wall);xnParapet(c.x,c.y+h+.46,c.z+1.15,w+.2,2.4,0,.4,c.col.wall);
 for(const s of[-1,1])vB('xWashB',c.x+s*(w/2-.25),c.y,c.z+1.1,.5,h+.16,2.2,0,c.col.wall);
 xtDoor(c,c.T.wealth==='temple'?2.0:1.5,Math.min(2.8,h-.6));};
/* the parabolic gate between blue-banded pylons (the History Monks') */
XT_DRAW.pargate=c=>{const h=c.h+1.6,gw=c.T.wealth==='temple'?4.2:3.0;xtReg('parabolic gate (front)',c.x,c.z+.6,gw/2+1.4,c.y+h+1);
 for(const s of[-1,1]){const x=c.x+s*(gw/2+.75);xnWall(x,c.y,c.z+.55,1.5,h,1.5,0,c.col.hall,'earth');
  for(const f of[.3,.55,.8])vB(XT_MATTE,x,c.y+h*f,c.z+.55,1.5*(1-.09*f)+.06,.28,1.5*(1-.09*f)+.06,0,c.col.trim);
  kput('xConeW',[x,c.y+h,c.z+.55],null,[.55,1.0,.55],c.col.hall);}
 xnArch('xArchE',c.x,c.y,c.z+.2,0,gw,h*.82,.7,c.col.hall,{open:true});vB(XT_MATTE,c.x,c.y+h*.82,c.z+.55,gw+.2,.3,.74,0,c.col.trim);
 xtDoor(c,Math.min(2.2,gw*.52),Math.min(3.0,h*.5));};

/* ---------------------------------------------------------------- the flankers (a pair; c.x is this one's) */
XT_DRAW.minaret=c=>{const h=c.top-c.y,r=h>12?.75:.55;xtReg('minaret (flanker)',c.x,c.z,r+.5,c.top);
 kput('xOctS',[c.x,c.y,c.z],null,[r+.25,1.3,r+.25],c.col.stone);const sh=h*.7;
 kput('xDrumT',[c.x,c.y+1.3,c.z],null,[r,sh-1.3,r],c.col.dome);
 for(const f of[.25,.5,.75])kput('xDrumW',[c.x,c.y+sh*f,c.z],null,[r+.03,.3,r+.03],c.col.white);
 kput('xDiscS',[c.x,c.y+sh+.1,c.z],null,[r+.5,.2,r+.5],c.col.stone);
 for(let k=0;k<8;k++){const a=k/8*TAU;vPst('xColS',c.x+Math.sin(a)*(r+.42),c.y+sh+.2,c.z+Math.cos(a)*(r+.42),.04,.8,c.col.stone);}
 kput('xDrumW',[c.x,c.y+sh+.2,c.z],null,[r*.72,h*.16,r*.72],c.col.white);
 kput('xBulbT',[c.x,c.y+sh+.2+h*.16,c.z],null,[r*.8,h*.09,r*.8],c.col.dome);vBall('xGold',c.x,c.top-.12,c.z,.14,c.col.gold);};
XT_DRAW.drum=c=>{const h=c.top-c.y,r=c.T.wealth==='temple'?1.5:1.05;xtReg('drum tower (flanker)',c.x,c.z,r+.4,c.top+2);
 kput(c.col.drumItem,[c.x,c.y,c.z],null,[r,h,r],c.col.wall);kput('xDrumW',[c.x,c.y+h-.75,c.z],null,[r+.06,.5,r+.06],c.col.band);
 for(let k=0;k<4;k++){const a=k/4*TAU+Math.PI/4,p=loc(c.x,c.z,0,r-.02,a);vnWin(p[0],c.y+h-2.2,p[1],a,.45,.9,'glass',XT_MATTE,c.col.trim);}
 kput('xDiscS',[c.x,c.y+h+.08,c.z],null,[r+.5,.16,r+.5],xC(0x4a5560));kput('xConeT',[c.x,c.y+h+.16,c.z],null,[r+.4,1.9,r+.4],c.col.cone);
 vBall('xGold',c.x,c.y+h+2.2,c.z,.14,c.col.gold);};
/* a square bastion (a fortress's corner tower in Qiblai's crisp cubes): its crenel, a banner */
XT_DRAW.bastion=c=>{const h=c.top-c.y,w=c.T.wealth==='chapel'?2.6:4.2;xtReg('bastion (flanker)',c.x,c.z,w*.7,c.top+1.5);
 const k=c.col.qib?qnCube(c.x,c.y,c.z,w,h,w,0,c.col.wall,'wash'):xnWall(c.x,c.y,c.z,w,h,w,0,c.col.wall,c.col.kind==='box'?'wash':c.col.kind);
 vB(XT_MATTE,c.x,c.y+h-.9,c.z,w*k+.1,.5,w*k+.1,0,c.col.band);vB('xWashB',c.x,c.y+h,c.z,w*k+.2,.3,w*k+.2,0,c.col.wall);xnCrenel(c.x,c.y+h+.3,c.z,w*k+.2,w*k+.2,0,1.1,c.col.wall);
 for(const s of[-1,1])vnWin(c.x+s*w*k/2*.99,c.y+h-2.6,c.z,s*Math.PI/2,.45,.9,'glass',XT_MATTE,c.col.trim);vnWin(c.x,c.y+h-2.6,c.z+w*k/2*.99,0,.45,.9,'glass',XT_MATTE,c.col.trim);};
XT_DRAW.fchhatri=c=>{xtReg('chhatri (flanker)',c.x,c.z,.9,c.top);xnChhatri(c.x,c.y,c.z,.7,Math.max(1.4,c.top-c.y-.95),c.col.stone,c.col.dome,6);};
XT_DRAW.pavilion=c=>{xtReg('gilt pavilion (flanker)',c.x,c.z,1.1,c.top);xnGiltRoof(c.x,c.y,c.z,1.5,1.5,0,{frame:0,rise:.7,over:.6,noStair:true});
 for(const sx of[-1,1])for(const sz of[-1,1])vPst(XT_SHAFT,c.x+sx*.6,c.y-1.5,c.z+sz*.6,.09,1.5,c.col.hall);};

/* ---------------------------------------------------------------- the windows */
const xtAt=(c,u,o)=>loc(c.x,c.z,u,o,c.ry);
XT_DRAW.tib=c=>{const w=Math.min(1.0,c.bw-1.3),h=c.hi?1.3:1.1,y=c.y+c.sill;xtReg('Tibetan window',c.x,c.z,w/2+.4,y+h+.6);const p=xtAt(c,0,-.05);
 xnTibWin(p[0],y,p[1],c.ry,w,h,'glass',c.col.trim,{valC:c.col.cloth});};
XT_DRAW.win=c=>{const w=Math.min(1.15,c.bw-1.0),h=c.hi?1.8:1.4,y=c.y+c.sill;xtReg('glazed window',c.x,c.z,w/2,y+h);vnWin(c.x,y,c.z,c.ry,w,h,'glass',XT_MATTE,c.col.trim,false);};
XT_DRAW.jali=c=>{const w=Math.min(1.3,c.bw-1.0),h=c.hi?2.0:1.5,y=c.y+c.sill;xtReg('jali screen',c.x,c.z,w/2+.2,y+h+.3);
 const f=xtAt(c,0,.02);xnRoom(f[0],y,f[1],w,h,.06,c.ry);const j=xtAt(c,0,.12);kput('xJali',[j[0],y+h/2,j[1]],qEuler(0,c.ry,0),[w,h,1],c.col.white);
 for(const s of[-1,1]){const q=xtAt(c,s*(w/2+.09),.1);vB('vStone',q[0],y-.1,q[1],.18,h+.2,.2,c.ry,c.col.stone);}
 const t=xtAt(c,0,.12);vB('vStone',t[0],y+h,t[1],w+.5,.18,.26,c.ry,c.col.stone);vB('vStone',t[0],y-.2,t[1],w+.5,.12,.3,c.ry,c.col.stone);};
XT_DRAW.niche=c=>{const w=1.0,h=c.hi?2.2:1.6,y=c.y+c.sill;xtReg('blind niche',c.x,c.z,w/2,y+h);const p=xtAt(c,0,0);
 xnArch('xArchW',p[0],y,p[1],c.ry,w+.3,h,.16,c.col.stone,{open:true});const q=xtAt(c,0,.03);vB(XT_MATTE,q[0],y,q[1],w-.2,h-.5,.04,c.ry,c.col.trim);};
/* coloured glass in a pointed stone frame */
XT_DRAW.glass=c=>{const w=Math.min(1.3,c.bw-1.0),h=c.hi?2.4:1.7,y=c.y+c.sill;xtReg('coloured glass',c.x,c.z,w/2+.2,y+h);
 const p=xtAt(c,0,.04);xnPane(p[0],y,p[1],w,h,.12,c.ry,'stained');const a=xtAt(c,0,0);xnArch('xArchS',a[0],y-.15,a[1],c.ry,w+.5,h+.5,.22,c.col.stone,{open:true});};
XT_DRAW.jharokha=c=>{const w=Math.min(2.2,c.bw-.6),h=Math.min(2.0,c.h-.8);xtReg('jharokha',c.x,c.z,w/2+.5,c.y+c.h);
 xnJharokha(c.x,c.y+.6,c.z,c.ry,w,h,c.col.stone,{dome:c.top?'W':false,jaliC:c.col.white});};
/* the window column up a shaft's front (c.y its foot, c.h its height): a timber strip, a window a level, a balcony at its head */
XT_DRAW.stackwin=c=>{xtReg('window column',c.x,c.z,1,c.y+c.h);const w=1.5,p=xtAt(c,0,.06);
 vB(XT_MATTE,p[0],c.y,p[1],w+.5,c.h,.12,c.ry,c.col.dark);
 for(const s of[-1,1]){const q=xtAt(c,s*(w/2+.3),.1);vB(XT_MATTE,q[0],c.y-.15,q[1],.16,c.h+.3,.2,c.ry,c.col.trim);}
 const n=Math.max(2,Math.round(c.h/2.0));for(let i=0;i<n;i++){const y=c.y+c.h*(i+.22)/n,q=xtAt(c,0,.1);vnWin(q[0],y,q[1],c.ry,w-.5,c.h/n*.55,'glass',XT_MATTE,c.col.trim);}
 const t=xtAt(c,0,.3);vB('vWood',t[0],c.y+c.h,t[1],w+1.2,.16,.7,c.ry,c.col.tim);xnCorbels(c.x,c.y+c.h,c.z,c.ry,w+.9,4,c.col.tim,.6);};
