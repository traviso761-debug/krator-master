// ---------------------------------------------------------------- CULTURE SYMBOLS (shared: core/sockets/38-symbols.js)
// The emblem of every culture as a 2D canvas drawing: (g, cx, cy, R, ink, ink2) draws inside a box of half-size R. Pure canvas, no engine:
// core/sockets/80-cultures.js draws them on banners, flags and plates; kits/catalog's furniture kit draws the same ones on tapestries,
// banners, friezes and scrolls (it reads this file in place: kits/catalog/catalog.py resolves krator-symbols.js here), so a dressed building and the
// furniture in it carry one emblem. A new culture adds one function here. SYMBOL_OF names each pack's symbol for anyone without a pack.
const SYM_TAU = Math.PI * 2, SYM_PI = Math.PI;
function drawTriskele(g,cx,cy,R,cols,lw){g.lineCap='round';g.lineWidth=lw;for(let k=0;k<3;k++){g.strokeStyle=cols[k%cols.length];g.beginPath();const a0=k*SYM_TAU/3-SYM_PI/2;
 for(let i=0;i<=24;i++){const t=i/24;const a=a0+t*2.5;const r=R*(.12+.86*t);const x=cx+Math.cos(a)*r,y=cy+Math.sin(a)*r;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();
  const ae=a0+2.5;g.fillStyle=cols[k%cols.length];g.beginPath();g.arc(cx+Math.cos(ae)*R*.98,cy+Math.sin(ae)*R*.98,lw*.75,0,SYM_TAU);g.fill();}}
// ------------------------------------------------------------------ symbols: each draws in the box (cx,cy,R) with two ink colours
const SYMBOLS={
 sun:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.92,0,SYM_TAU);g.fill();g.fillStyle=c2;g.beginPath();g.arc(cx,cy,R*.54,0,SYM_TAU);g.fill();g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.24,0,SYM_TAU);g.fill();
  for(let k=0;k<12;k++){const a=k*SYM_TAU/12;g.fillStyle=c1;g.beginPath();g.moveTo(cx+Math.cos(a-.11)*R*.98,cy+Math.sin(a-.11)*R*.98);g.lineTo(cx+Math.cos(a)*R*1.18,cy+Math.sin(a)*R*1.18);g.lineTo(cx+Math.cos(a+.11)*R*.98,cy+Math.sin(a+.11)*R*.98);g.fill();}},
 triskele:(g,cx,cy,R,c1,c2)=>{drawTriskele(g,cx,cy,R*.82,[c1,c2,'#c9963a'],Math.max(3,R*.27));},
 diamond:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c1;g.lineWidth=Math.max(2,R*.11);g.lineJoin='round';g.beginPath();g.moveTo(cx,cy-R);g.lineTo(cx+R*.75,cy);g.lineTo(cx,cy+R);g.lineTo(cx-R*.75,cy);g.closePath();g.stroke();g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.16,0,SYM_TAU);g.fill();},
 // hyperboloid of one sheet: the cooling-tower profile with its ruling lines (Yuni)
 hyperboloid:(g,cx,cy,R,c1,c2)=>{const a=R*.4,hh=R*.92,b=hh*.55;const xw=t=>a*Math.sqrt(1+(t*hh/b)*(t*hh/b));const rx=xw(1),ry=R*.13;
  g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(2,R*.05);
  for(let k=0;k<7;k++){const th=k*SYM_TAU/7;g.beginPath();g.moveTo(cx+Math.cos(th)*rx,cy-hh+Math.sin(th)*ry);g.lineTo(cx+Math.cos(th+1.05)*rx,cy+hh+Math.sin(th+1.05)*ry);g.stroke();}
  g.lineWidth=Math.max(2.5,R*.1);for(const sx of [-1,1]){g.beginPath();for(let i=0;i<=28;i++){const t=-1+2*i/28;const x=cx+sx*xw(t),y=cy+t*hh;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();}
  for(const [yy,r_x] of [[cy-hh,rx],[cy,a],[cy+hh,rx]]){g.beginPath();g.ellipse(cx,yy,r_x,ry*(r_x===a?.8:1),0,0,SYM_TAU);g.stroke();}},
 // three parallel talon slashes (Beast Riders)
 claw:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;for(let k=-1;k<=1;k++){const x0=cx+k*R*.5;g.beginPath();g.moveTo(x0-R*.2,cy-R*.95);g.quadraticCurveTo(x0+R*.62,cy-R*.15,x0+R*.08,cy+R*1.0);g.quadraticCurveTo(x0+R*.2,cy-R*.05,x0-R*.2,cy-R*.95);g.closePath();g.fill();}},
 // three wind-curls streaming over a breaking wave (Hykkousoi; the hexareme's sail in kits/ringsea): c1 the wind, c2 the wave
 windwave:(g,cx,cy,R,c1,c2)=>{g.lineCap='round';g.lineJoin='round';g.strokeStyle=c1;g.lineWidth=Math.max(2,R*.08);
  for(let k=0;k<3;k++){const y=cy-R*(.74-k*.2),x0=cx-R*(.92-k*.14),x1=cx+R*(.42-k*.22),r=R*(.085-k*.012);g.beginPath();g.moveTo(x0,y);g.lineTo(x1,y);g.arc(x1,y-r,r,Math.PI/2,-Math.PI*1.1,true);g.stroke();}
  const r0=R*.3,a0=-Math.PI*.75,ox=cx+R*.31,oy=cy+R*.23;g.strokeStyle=c2;g.lineWidth=Math.max(2.5,R*.11);g.beginPath();g.moveTo(cx-R*.95,cy+R*.62);
  g.quadraticCurveTo(cx-R*.3,cy+R*.6,ox+Math.cos(a0)*r0,oy+Math.sin(a0)*r0);
  for(let i=1;i<=32;i++){const t=i/32,a=a0+t*1.6*Math.PI,rr=r0*(1-.65*t);g.lineTo(ox+Math.cos(a)*rr,oy+Math.sin(a)*rr);}g.stroke();
  g.beginPath();g.moveTo(ox+r0,oy);g.quadraticCurveTo(ox+r0*1.15,oy+R*.32,cx+R*.95,cy+R*.62);g.stroke();
  g.lineWidth=Math.max(2,R*.08);g.beginPath();for(let i=0;i<=24;i++){const x=-R*.95+1.9*R*i/24,y=cy+R*.84+Math.sin(x/R*SYM_TAU)*R*.05;if(i)g.lineTo(cx+x,y);else g.moveTo(cx+x,y);}g.stroke();},
 // the eight-spoked wheel (Xanadu; the carrack's sails): c1 rim and spokes, c2 the hub
 wheel:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c1;g.lineWidth=Math.max(2,R*.12);g.beginPath();g.arc(cx,cy,R*.78,0,SYM_TAU);g.stroke();g.lineWidth=Math.max(2,R*.07);
  for(let i=0;i<8;i++){const a=i/8*SYM_TAU;g.beginPath();g.moveTo(cx+Math.cos(a)*R*.18,cy+Math.sin(a)*R*.18);g.lineTo(cx+Math.cos(a)*R*.95,cy+Math.sin(a)*R*.95);g.stroke();}
  g.fillStyle=c2;g.beginPath();g.arc(cx,cy,R*.2,0,SYM_TAU);g.fill();},
 // the white moon of the islands (the oruwa's sail): a full disc, a thin ring round it
 moon:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.62,0,SYM_TAU);g.fill();g.strokeStyle=c1;g.lineWidth=Math.max(1.5,R*.04);g.beginPath();g.arc(cx,cy,R*.86,0,SYM_TAU);g.stroke();},
};
// ---- symbols added for the furniture sets (cultures without a socket pack yet; a pack that arrives later picks its symbol from here)
Object.assign(SYMBOLS, {
 // a coiled serpent, head out (Lizardmen)
 serpent:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(2,R*.16);g.beginPath();for(let i=0;i<=60;i++){const t=i/60,a=t*SYM_TAU*1.75,r=R*(.15+.72*t);const x=cx+Math.cos(a)*r,y=cy+Math.sin(a)*r;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();
  const ae=SYM_TAU*1.75,hx=cx+Math.cos(ae)*R*.87,hy=cy+Math.sin(ae)*R*.87;g.fillStyle=c1;g.beginPath();g.ellipse(hx,hy,R*.2,R*.13,ae,0,SYM_TAU);g.fill();g.fillStyle=c2;g.beginPath();g.arc(hx+Math.cos(ae+1.3)*R*.07,hy+Math.sin(ae+1.3)*R*.07,R*.035,0,SYM_TAU);g.fill();},
 // an eight-pointed star of two squares, a disc at the heart (East Abyss)
 star:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;for(const rot of [0,SYM_PI/4]){g.beginPath();for(let k=0;k<4;k++){const a=rot+k*SYM_PI/2;g.lineTo(cx+Math.cos(a)*R*.95,cy+Math.sin(a)*R*.95);}g.closePath();g.fill();}
  g.fillStyle=c2;g.beginPath();g.arc(cx,cy,R*.3,0,SYM_TAU);g.fill();g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.12,0,SYM_TAU);g.fill();},
 // a pair of curling ram's horns over a disc (Eastern Nomads)
 horns:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(2,R*.17);for(const s of [-1,1]){g.beginPath();for(let i=0;i<=30;i++){const t=i/30,a=-SYM_PI/2+s*t*SYM_PI*1.15,r=R*(.9-.55*t);const x=cx+s*R*.1+Math.cos(a)*r,y=cy+R*.1+Math.sin(a)*r;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();}
  g.fillStyle=c2;g.beginPath();g.arc(cx,cy+R*.15,R*.24,0,SYM_TAU);g.fill();},
 // a fir tree on a mountain line (Rustic Highlanders)
 fir:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;for(let k=0;k<3;k++){const y=cy-R*.9+k*R*.42,w=R*(.35+k*.25);g.beginPath();g.moveTo(cx,y);g.lineTo(cx+w,y+R*.55);g.lineTo(cx-w,y+R*.55);g.closePath();g.fill();}
  g.fillRect(cx-R*.08,cy+R*.4,R*.16,R*.35);g.strokeStyle=c2;g.lineWidth=Math.max(2,R*.08);g.beginPath();g.moveTo(cx-R,cy+R*.95);g.lineTo(cx-R*.5,cy+R*.6);g.lineTo(cx-R*.25,cy+R*.85);g.moveTo(cx+R*.25,cy+R*.85);g.lineTo(cx+R*.5,cy+R*.6);g.lineTo(cx+R,cy+R*.95);g.stroke();},
 // a formline raven's head: the ovoid eye in a beaked outline (Painted Men)
 raven:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();g.moveTo(cx-R*.9,cy);g.quadraticCurveTo(cx-R*.9,cy-R*.85,cx,cy-R*.8);g.quadraticCurveTo(cx+R*.7,cy-R*.75,cx+R*.98,cy-R*.1);g.lineTo(cx+R*.3,cy+R*.2);g.quadraticCurveTo(cx+R*.5,cy+R*.75,cx-R*.1,cy+R*.8);g.quadraticCurveTo(cx-R*.9,cy+R*.8,cx-R*.9,cy);g.closePath();g.fill();
  g.fillStyle=c2;g.beginPath();g.ellipse(cx-R*.25,cy-R*.1,R*.36,R*.26,0,0,SYM_TAU);g.fill();g.fillStyle=c1;g.beginPath();g.ellipse(cx-R*.25,cy-R*.1,R*.14,R*.12,0,0,SYM_TAU);g.fill();g.strokeStyle=c2;g.lineWidth=Math.max(2,R*.06);g.beginPath();g.moveTo(cx+R*.2,cy-R*.05);g.lineTo(cx+R*.85,cy-R*.1);g.stroke();},
 // a fish in a ring of reeds (Reed Lake)
 fish:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c2;g.lineWidth=Math.max(2,R*.06);for(let k=0;k<12;k++){const a=k*SYM_TAU/12;g.beginPath();g.moveTo(cx+Math.cos(a)*R*.78,cy+Math.sin(a)*R*.78);g.lineTo(cx+Math.cos(a)*R*.98,cy+Math.sin(a)*R*.98);g.stroke();}
  g.fillStyle=c1;g.beginPath();g.ellipse(cx-R*.08,cy,R*.5,R*.24,0,0,SYM_TAU);g.fill();g.beginPath();g.moveTo(cx+R*.35,cy);g.lineTo(cx+R*.68,cy-R*.3);g.lineTo(cx+R*.68,cy+R*.3);g.closePath();g.fill();g.fillStyle=c2;g.beginPath();g.arc(cx-R*.38,cy-R*.05,R*.06,0,SYM_TAU);g.fill();},
 // a skull, teeth and all (Screamers)
 skull:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();g.arc(cx,cy-R*.15,R*.62,0,SYM_TAU);g.fill();g.fillRect(cx-R*.4,cy+R*.2,R*.8,R*.5);g.fillStyle=c2;for(const s of [-1,1]){g.beginPath();g.ellipse(cx+s*R*.26,cy-R*.15,R*.17,R*.2,0,0,SYM_TAU);g.fill();}
  g.beginPath();g.moveTo(cx,cy+R*.05);g.lineTo(cx-R*.1,cy+R*.28);g.lineTo(cx+R*.1,cy+R*.28);g.closePath();g.fill();for(let k=0;k<5;k++)g.fillRect(cx-R*.36+k*R*.16,cy+R*.42,R*.06,R*.26);},
 // a spiral sinking into a stepped arch: the way in (Zeijani): c1 the stepped stone and the spiral, c2 the dark of the opening
 spiralarch:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();g.moveTo(cx-R*.95,cy+R*.95);
  for(const [x,y] of [[-.95,-.35],[-.72,-.35],[-.72,-.6],[-.48,-.6],[-.48,-.85],[.48,-.85],[.48,-.6],[.72,-.6],[.72,-.35],[.95,-.35],[.95,.95]])g.lineTo(cx+x*R,cy+y*R);g.closePath();g.fill();
  const ow=R*.42,oy=cy-R*.12;g.fillStyle=c2;g.beginPath();g.moveTo(cx-ow,cy+R*.95);g.lineTo(cx-ow,oy);g.arc(cx,oy,ow,SYM_PI,0);g.lineTo(cx+ow,cy+R*.95);g.closePath();g.fill();
  g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(2,R*.08);g.beginPath();const sx=cx,sy=cy+R*.3;for(let i=0;i<=60;i++){const t=i/60,a=-SYM_PI/2+t*SYM_TAU*2.1,r=R*.34*(1-t*.92);const x=sx+Math.cos(a)*r,y=sy+Math.sin(a)*r;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();
  g.fillStyle=c1;g.beginPath();g.arc(sx,sy,R*.05,0,SYM_TAU);g.fill();},
 // a scroll unrolled, the wheel of eight spokes written on it between lines of the record (the Order of Historians, the
 // History Monks; the owner, 2026-10-20): c1 the ink, the rollers and their knobs; c2 the paper (parchment when absent)
 scroll:(g,cx,cy,R,c1,c2)=>{const pw=R*.85,ph=R*.58,wr=R*.36;g.fillStyle=c2||'#f0e4c4';g.fillRect(cx-pw,cy-ph,pw*2,ph*2);
  g.fillStyle=c1;for(const s of [-1,1]){const x=cx+s*pw;g.fillRect(x-R*.11,cy-ph-R*.12,R*.22,ph*2+R*.24);
   g.beginPath();g.arc(x,cy-ph-R*.17,R*.075,0,SYM_TAU);g.fill();g.beginPath();g.arc(x,cy+ph+R*.17,R*.075,0,SYM_TAU);g.fill();}
  g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(1.5,R*.065);g.beginPath();g.arc(cx,cy,wr,0,SYM_TAU);g.stroke();
  g.lineWidth=Math.max(1,R*.04);g.beginPath();for(let k=0;k<8;k++){const a=k*SYM_TAU/8;g.moveTo(cx+Math.cos(a)*wr*.25,cy+Math.sin(a)*wr*.25);g.lineTo(cx+Math.cos(a)*wr,cy+Math.sin(a)*wr);}g.stroke();
  g.beginPath();g.arc(cx,cy,wr*.2,0,SYM_TAU);g.fill();
  g.lineWidth=Math.max(1,R*.028);g.beginPath();for(const s of [-1,1])for(let k=0;k<4;k++){const y=cy-ph*.66+k*ph*.44;g.moveTo(cx+s*wr*1.22,y);g.lineTo(cx+s*(pw-R*.18),y);}g.stroke();},
 // the white lotus (Xanadu; the owner, 2026-10-20): petals in three rows rising from a pad, c1 the petals, c2 their outline
 lotus:(g,cx,cy,R,c1,c2)=>{const by=cy+R*.45,pet=(a,len,wid)=>{g.save();g.translate(cx,by);g.rotate(a);g.beginPath();g.moveTo(0,0);
   g.quadraticCurveTo(-wid,-len*.55,0,-len);g.quadraticCurveTo(wid,-len*.55,0,0);g.closePath();g.fill();g.stroke();g.restore();};
  g.fillStyle=c1;g.strokeStyle=c2||'#6e1a32';g.lineWidth=Math.max(1,R*.035);g.lineJoin='round';
  for(const a of [-1.15,1.15])pet(a,R*.95,R*.32);for(const a of [-.68,.68])pet(a,R*1.1,R*.34);for(const a of [-.3,.3])pet(a,R*1.2,R*.34);pet(0,R*1.3,R*.36);
  g.beginPath();g.ellipse(cx,cy+R*.52,R*.72,R*.12,0,0,SYM_TAU);g.fill();g.stroke();},
 // the God's single eye (Dalab, settlements/span and settlements/dalab; 2026-11-09): an almond, its iris and pupil, a ring of
 // short rays round it; c1 the eye's white and the rays, c2 the iris
 eye:(g,cx,cy,R,c1,c2)=>{g.strokeStyle=c1;g.lineCap='round';g.lineWidth=Math.max(1.5,R*.07);g.beginPath();
   for(let k=0;k<12;k++){const a=k*SYM_TAU/12,ca=Math.cos(a),sa=Math.sin(a),r0=Math.abs(sa)>.5?R*.62:R*.8;g.moveTo(cx+ca*r0,cy+sa*r0);g.lineTo(cx+ca*R*.97,cy+sa*R*.97);}g.stroke();
  g.fillStyle=c1;g.beginPath();g.moveTo(cx-R*.78,cy);g.quadraticCurveTo(cx,cy-R*.62,cx+R*.78,cy);g.quadraticCurveTo(cx,cy+R*.62,cx-R*.78,cy);g.closePath();g.fill();
  g.fillStyle=c2;g.beginPath();g.arc(cx,cy,R*.27,0,SYM_TAU);g.fill();g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.11,0,SYM_TAU);g.fill();},
 // a toothed gear (post-apoc salvage and scrap)
 gear:(g,cx,cy,R,c1,c2)=>{g.fillStyle=c1;g.beginPath();for(let k=0;k<32;k++){const a=k*SYM_TAU/32,r=(k%4<2)?R*.95:R*.75;g.lineTo(cx+Math.cos(a)*r,cy+Math.sin(a)*r);}g.closePath();g.fill();g.fillStyle=c2;g.beginPath();g.arc(cx,cy,R*.45,0,SYM_TAU);g.fill();g.fillStyle=c1;g.beginPath();g.arc(cx,cy,R*.2,0,SYM_TAU);g.fill();},
 // a brass flame rising on an earth-brown disc with a brass rim (Geomancers, LORE.md 6.9)
 geomancer:(g,cx,cy,R,c1,c2)=>{const br=c1||'#c99a3a',ea='#5a3b26',hi=c2||'#edd078';
  g.fillStyle=ea;g.beginPath();g.arc(cx,cy,R*.88,0,SYM_TAU);g.fill();
  g.strokeStyle=br;g.lineWidth=Math.max(2,R*.1);g.beginPath();g.arc(cx,cy,R*.88,0,SYM_TAU);g.stroke();
  g.lineWidth=Math.max(1,R*.032);g.beginPath();g.arc(cx,cy,R*.74,0,SYM_TAU);g.stroke();
  g.fillStyle=br;g.beginPath();g.moveTo(cx,cy-R*.64);
  g.bezierCurveTo(cx+R*.24,cy-R*.38,cx+R*.42,cy-R*.08,cx+R*.34,cy+R*.26);
  g.quadraticCurveTo(cx+R*.44,cy+R*.04,cx+R*.46,cy-R*.12);
  g.bezierCurveTo(cx+R*.56,cy+R*.14,cx+R*.38,cy+R*.52,cx,cy+R*.56);
  g.bezierCurveTo(cx-R*.38,cy+R*.52,cx-R*.56,cy+R*.14,cx-R*.46,cy-R*.12);
  g.quadraticCurveTo(cx-R*.44,cy+R*.04,cx-R*.34,cy+R*.26);
  g.bezierCurveTo(cx-R*.42,cy-R*.08,cx-R*.24,cy-R*.38,cx,cy-R*.64);g.closePath();g.fill();
  g.fillStyle=hi;g.beginPath();g.moveTo(cx,cy-R*.28);
  g.quadraticCurveTo(cx+R*.2,cy+R*.06,cx,cy+R*.42);
  g.quadraticCurveTo(cx-R*.2,cy+R*.06,cx,cy-R*.28);g.closePath();g.fill();},
 // Coyote Men (Hām-Hau / Lōk-Hau): upright-eared coyote protome & paw over a carved Hām contour groove ending in a howl sweep
 coyote:(g,cx,cy,R,c1,c2)=>{const ink=c1||'#c88a2e',acc=c2||'#2aa198';
  g.strokeStyle=ink;g.lineCap='round';g.lineJoin='round';
  /* coyote protome silhouette: twin tall upright ears + tapered snout tilted in howl */
  g.fillStyle=ink;g.beginPath();
  g.moveTo(cx-R*.52,cy+R*.18);g.lineTo(cx-R*.46,cy-R*.36);g.lineTo(cx-R*.56,cy-R*.88);g.lineTo(cx-R*.22,cy-R*.44);
  g.lineTo(cx-R*.02,cy-R*.86);g.lineTo(cx+R*.08,cy-R*.38);g.lineTo(cx+R*.62,cy-R*.52);
  g.lineTo(cx+R*.56,cy-R*.32);g.lineTo(cx+R*.22,cy-R*.18);g.lineTo(cx+R*.50,cy-R*.14);
  g.lineTo(cx+R*.14,cy+R*.08);g.lineTo(cx+R*.08,cy+R*.24);g.closePath();g.fill();
  g.fillStyle=acc;g.beginPath();g.arc(cx+R*.02,cy-R*.30,R*.065,0,SYM_TAU);g.fill();
  /* four-toe digitigrade paw pad at lower left */
  g.fillStyle=acc;g.beginPath();g.ellipse(cx-R*.52,cy+R*.48,R*.14,R*.10,0,0,SYM_TAU);g.fill();
  for(let k=0;k<4;k++){const a=-2.35+k*.58;g.beginPath();g.ellipse(cx-R*.52+Math.cos(a)*R*.22,cy+R*.46+Math.sin(a)*R*.20,R*.05,R*.07,a+SYM_PI/2,0,SYM_TAU);g.fill();}
  /* Hām tonal contour groove with upward sentence-ending howl sweep */
  g.strokeStyle=ink;g.lineWidth=Math.max(2,R*.09);g.beginPath();
  g.moveTo(cx-R*.88,cy+R*.76);g.lineTo(cx-R*.56,cy+R*.76);g.lineTo(cx-R*.42,cy+R*.58);g.lineTo(cx-R*.28,cy+R*.80);
  g.lineTo(cx+R*.08,cy+R*.66);g.quadraticCurveTo(cx+R*.46,cy+R*.64,cx+R*.66,cy+R*.12);
  g.lineTo(cx+R*.78,cy+R*.12);g.quadraticCurveTo(cx+R*.86,cy+R*.52,cx+R*.92,cy+R*.84);g.stroke();},
 // Urban Tabisti: Zsolnay 8-pointed mirror-star framing geometric Tabist Tifinagh Yaz (ⵣ) stroke
 tabisti:(g,cx,cy,R,c1,c2)=>{const st=c1||'#1c9b95',hi=c2||'#e2b24a';
  g.fillStyle=st;for(const rot of [0,SYM_PI/4]){g.beginPath();for(let k=0;k<4;k++){const a=rot+k*SYM_PI/2;
   g.lineTo(cx+Math.cos(a)*R*.94,cy+Math.sin(a)*R*.94);g.lineTo(cx+Math.cos(a+SYM_PI/4)*R*.52,cy+Math.sin(a+SYM_PI/4)*R*.52);}g.closePath();g.fill();}
  g.strokeStyle=hi;g.lineWidth=Math.max(1.8,R*.07);g.beginPath();g.arc(cx,cy,R*.56,0,SYM_TAU);g.stroke();
  /* Tifinagh Yaz (ⵣ): central vertical bar + twin outward curved brackets */
  g.lineCap='round';g.lineWidth=Math.max(2.2,R*.095);
  g.beginPath();g.moveTo(cx,cy-R*.40);g.lineTo(cx,cy+R*.40);g.stroke();
  for(const sx of [-1,1]){g.beginPath();g.moveTo(cx+sx*R*.32,cy-R*.32);g.quadraticCurveTo(cx+sx*R*.08,cy,cx+sx*R*.32,cy+R*.32);g.stroke();}},
 // Painted Men (Payntja-Tuka): stencilled ochre hand inside concentric track-rings & rarrk rays (0 letters, 0 Tlingit raven)
 handstencil:(g,cx,cy,R,c1,c2)=>{const oc=c1||'#b53324',pc=c2||'#f4ede0';
  g.fillStyle=oc;g.beginPath();g.arc(cx,cy,R*.92,0,SYM_TAU);g.fill();
  g.strokeStyle=pc;g.lineCap='round';g.lineWidth=Math.max(1.5,R*.055);
  g.beginPath();g.arc(cx,cy,R*.82,0,SYM_TAU);g.stroke();
  g.setLineDash([Math.max(2,R*.09),Math.max(2,R*.07)]);g.beginPath();g.arc(cx,cy,R*.68,0,SYM_TAU);g.stroke();g.setLineDash([]);
  /* rarrk cross-hatch ticks around outer ring */
  g.lineWidth=Math.max(1.2,R*.04);for(let k=0;k<16;k++){const a=k*SYM_TAU/16;g.beginPath();g.moveTo(cx+Math.cos(a)*R*.70,cy+Math.sin(a)*R*.70);g.lineTo(cx+Math.cos(a)*R*.81,cy+Math.sin(a)*R*.81);g.stroke();}
  /* stencilled open palm & five spread fingers in pipeclay */
  g.fillStyle=pc;g.beginPath();g.ellipse(cx+R*.03,cy+R*.16,R*.24,R*.26,0,0,SYM_TAU);g.fill();
  const fg=[[-0.48,0.02,-0.62,0.34],[-0.24,-0.12,-0.22,0.44],[-0.04,-0.16,-0.02,0.48],[0.15,-0.14,0.16,0.44],[0.31,-0.06,0.36,0.36]];
  g.strokeStyle=pc;g.lineWidth=Math.max(2.2,R*.105);
  for(const [x0,y0,ang,len] of fg){g.beginPath();g.moveTo(cx+x0*R,cy+y0*R);g.lineTo(cx+x0*R+Math.sin(ang)*len*R,cy+y0*R-Math.cos(ang)*len*R);g.stroke();}},
 // Korona (KT7 Hām / "The Hum"): 6-tone pitch-contour grooves with vowel-colour dots & nasal hook (0 letters, 0 consonants)
 korona:(g,cx,cy,R,c1,c2)=>{const gr=c1||'#e8dfc4',dt=c2||'#2aa696';
  g.strokeStyle=gr;g.lineCap='round';g.lineJoin='round';g.lineWidth=Math.max(1.6,R*.06);
  g.beginPath();g.arc(cx,cy,R*.90,0,SYM_TAU);g.stroke();
  /* 6 tonal register reference notches on left stele edge */
  for(let t=0;t<6;t++){const y=cy+R*(.55-t*.22);g.beginPath();g.moveTo(cx-R*.72,y);g.lineTo(cx-R*.58,y);g.stroke();}
  /* 6-tone Hām pitch contour groove + nasal hook */
  g.lineWidth=Math.max(2.4,R*.105);g.beginPath();
  g.moveTo(cx-R*.50,cy+R*.33);g.bezierCurveTo(cx-R*.32,cy-R*.35,cx-R*.12,cy-R*.35,cx+R*.02,cy+R*.10);
  g.bezierCurveTo(cx+R*.16,cy+R*.48,cx+R*.32,cy-R*.48,cx+R*.52,cy-R*.32);
  g.quadraticCurveTo(cx+R*.68,cy-R*.20,cx+R*.58,cy+R*.04);g.stroke();
  /* vowel-colour dots above/below tonal peaks */
  g.fillStyle=dt;for(const [dx,dy] of [[-.22,-.42],[.02,.32],[.42,-.52]]){g.beginPath();g.arc(cx+dx*R,cy+dy*R,Math.max(2,R*.075),0,SYM_TAU);g.fill();}},
 // Silkhead (Spī-Kōr KH6): 8-ray wild-silk gossamer web & zero-iron lodestone compass needle
 silkhead:(g,cx,cy,R,c1,c2)=>{const sk=c1||'#e8be48',ld=c2||'#2aa198';
  g.strokeStyle=sk;g.lineCap='round';g.lineWidth=Math.max(1.4,R*.05);
  for(let k=0;k<8;k++){const a=k*SYM_TAU/8;g.beginPath();g.moveTo(cx,cy);g.lineTo(cx+Math.cos(a)*R*.92,cy+Math.sin(a)*R*.92);g.stroke();}
  for(const rr of [R*.34,R*.60,R*.84]){g.beginPath();for(let k=0;k<=8;k++){const a=k*SYM_TAU/8,a2=(k-.5)*SYM_TAU/8;
   const x=cx+Math.cos(a)*rr,y=cy+Math.sin(a)*rr;if(k){g.quadraticCurveTo(cx+Math.cos(a2)*rr*.86,cy+Math.sin(a2)*rr*.86,x,y);}else g.moveTo(x,y);}g.stroke();}
  /* zero-iron nephrite/lodestone diamond needle */
  g.fillStyle=ld;g.beginPath();g.moveTo(cx,cy-R*.54);g.lineTo(cx+R*.15,cy);g.lineTo(cx,cy+R*.54);g.lineTo(cx-R*.15,cy);g.closePath();g.fill();
  g.fillStyle=sk;g.beginPath();g.arc(cx,cy,R*.11,0,SYM_TAU);g.fill();},
 // Brotherhood of the Two Horns / Dasri: swept annulated ibex horns framing a V-notched split tally
 twohorns:(g,cx,cy,R,c1,c2)=>{const hn=c1||'#e2b43c',tl=c2||'#f4efe4';
  g.strokeStyle=hn;g.lineCap='round';
  for(const sx of [-1,1]){g.lineWidth=Math.max(2.6,R*.14);g.beginPath();
   for(let i=0;i<=24;i++){const t=i/24,a=SYM_PI*.5+sx*(.25+t*1.95),rr=R*(.22+.68*Math.sin(t*SYM_PI*.78));
    const x=cx+sx*R*.14+Math.cos(a)*rr,y=cy+R*.34-Math.sin(t*SYM_PI*.82)*R*1.08;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();}
  /* central split juniper tally stick with three V-notches */
  g.fillStyle=tl;g.fillRect(cx-R*.09,cy-R*.44,R*.075,R*.92);g.fillRect(cx+R*.015,cy-R*.44,R*.075,R*.92);
  g.fillStyle=hn;for(const dy of [-.22,0,.22]){g.fillRect(cx-R*.12,cy+dy*R,R*.24,R*.055);}},
 // Dzagh-Vardzi (Vardzieti Gorge-Kingdoms): Bolnisi/khachkar flaring cross-medallion with emerald-nephrite boss & vine curls
 dzaghcross:(g,cx,cy,R,c1,c2)=>{const cr=c1||'#2e8a62',ac=c2||'#d97b54';
  g.strokeStyle=ac;g.lineWidth=Math.max(1.8,R*.07);g.beginPath();g.arc(cx,cy,R*.88,0,SYM_TAU);g.stroke();
  g.fillStyle=cr;for(let k=0;k<4;k++){g.save();g.translate(cx,cy);g.rotate(k*SYM_PI/2);g.beginPath();
   g.moveTo(-R*.10,-R*.14);g.lineTo(-R*.28,-R*.74);g.quadraticCurveTo(0,-R*.62,R*.28,-R*.74);g.lineTo(R*.10,-R*.14);g.closePath();g.fill();g.restore();}
  g.strokeStyle=ac;g.lineCap='round';g.lineWidth=Math.max(1.4,R*.055);
  for(let k=0;k<4;k++){const a=SYM_PI/4+k*SYM_PI/2;g.beginPath();g.moveTo(cx+Math.cos(a)*R*.22,cy+Math.sin(a)*R*.22);
   g.quadraticCurveTo(cx+Math.cos(a+.28)*R*.58,cy+Math.sin(a+.28)*R*.58,cx+Math.cos(a)*R*.64,cy+Math.sin(a)*R*.64);g.stroke();}
  g.fillStyle=ac;g.beginPath();g.arc(cx,cy,R*.18,0,SYM_TAU);g.fill();g.fillStyle=cr;g.beginPath();g.arc(cx,cy,R*.08,0,SYM_TAU);g.fill();},
 // Kulanewa Free-Towns: flat-topped valge-vask Uncrowned Bell (no crown loop!) over an ampala-kiri wedge-seal bar
 uncrownedbell:(g,cx,cy,R,c1,c2)=>{const bl=c1||'#d8ddd8',am=c2||'#d88c28';
  /* flat-sheared Uncrowned Bell silhouette (strictly flat top — never a royal crown!) */
  g.fillStyle=bl;g.beginPath();
  g.moveTo(cx-R*.30,cy-R*.62);g.lineTo(cx+R*.30,cy-R*.62);
  g.bezierCurveTo(cx+R*.34,cy-R*.12,cx+R*.56,cy+R*.18,cx+R*.68,cy+R*.42);
  g.lineTo(cx-R*.68,cy+R*.42);g.bezierCurveTo(cx-R*.56,cy+R*.18,cx-R*.34,cy-R*.12,cx-R*.30,cy-R*.62);g.closePath();g.fill();
  g.strokeStyle=am;g.lineWidth=Math.max(1.8,R*.065);g.beginPath();g.moveTo(cx-R*.36,cy-R*.62);g.lineTo(cx+R*.36,cy-R*.62);g.stroke();
  g.beginPath();g.moveTo(cx-R*.64,cy+R*.28);g.lineTo(cx+R*.64,cy+R*.28);g.stroke();
  g.fillStyle=am;g.beginPath();g.arc(cx,cy+R*.48,R*.13,0,SYM_TAU);g.fill();
  /* three ampala-kiri wedge-seal marks below */
  for(const dx of [-.42,0,.42]){g.beginPath();g.moveTo(cx+(dx-.11)*R,cy+R*.70);g.lineTo(cx+(dx+.12)*R,cy+R*.76);g.lineTo(cx+(dx-.11)*R,cy+R*.82);g.closePath();g.fill();}},
 // Drum (Vinvolk / Drïm): Ancient L01 arcology cylinder crowned by five radial structural fins & Vothic diamond-eye
 vinvolk:(g,cx,cy,R,c1,c2)=>{const fn=c1||'#d0a53c',ac=c2||'#6e2832';
  const w=R*1.04,h=R*1.12,x0=cx-w/2,y0=cy-h*.38;
  g.fillStyle=fn;g.fillRect(x0,y0,w,h);
  for(let i=-2;i<=2;i++)g.fillRect(cx+i*(w*.22)-R*.042,y0-R*.30,R*.084,h+R*.38);
  g.fillStyle=ac;g.beginPath();g.moveTo(cx,y0+h*.18);g.lineTo(cx+R*.30,y0+h*.52);g.lineTo(cx,y0+h*.86);g.lineTo(cx-R*.30,y0+h*.52);g.closePath();g.fill();
  g.fillStyle=fn;g.beginPath();g.arc(cx,y0+h*.52,R*.10,0,SYM_TAU);g.fill();},
 // Torus (Rinkvolk / Tors): sunlit Forest Ring torus with hanging ruby fruitvine clusters below both rims
 rinkvolk:(g,cx,cy,R,c1,c2)=>{const rg=c1||'#eeebe2',vn=c2||'#7a2638';
  g.strokeStyle=rg;g.lineWidth=Math.max(2.4,R*.23);g.beginPath();g.arc(cx,cy-R*.16,R*.66,0,SYM_TAU);g.stroke();
  g.fillStyle=vn;
  for(const sx of [-.66,-.36,.36,.66]){
   g.fillRect(cx+sx*R-R*.045,cy+R*.14,R*.09,R*.58);
   g.beginPath();g.arc(cx+sx*R,cy+R*.76,R*.105,0,SYM_TAU);g.fill();
   g.beginPath();g.arc(cx+sx*R-R*.06,cy+R*.64,R*.07,0,SYM_TAU);g.fill();
   g.beginPath();g.arc(cx+sx*R+R*.06,cy+R*.64,R*.07,0,SYM_TAU);g.fill();}},
 // Eternal State (closedeye): faceted octagonal gold ancestor medallion with 100% closed horizontal eyelids & 0% sun-rays
 closedeye:(g,cx,cy,R,c1,c2)=>{const gd=c1||'#dfb038',sl=c2||'#141416';
  g.fillStyle=gd;g.beginPath();for(let k=0;k<8;k++){const a=k*SYM_PI/4+SYM_PI/8;
   if(k)g.lineTo(cx+Math.cos(a)*R*.88,cy+Math.sin(a)*R*.88);else g.moveTo(cx+Math.cos(a)*R*.88,cy+Math.sin(a)*R*.88);}g.closePath();g.fill();
  g.strokeStyle=sl;g.lineCap='round';g.lineWidth=Math.max(2,R*.10);
  for(const sx of [-1,1]){const ex=cx+sx*R*.32,ey=cy-R*.08,ew=R*.21;
   g.beginPath();g.moveTo(ex-ew,ey);g.lineTo(ex+ew,ey);g.stroke();}
  g.beginPath();g.moveTo(cx,cy-R*.24);g.lineTo(cx,cy+R*.16);g.stroke();
  g.beginPath();g.moveTo(cx-R*.20,cy+R*.34);g.lineTo(cx+R*.20,cy+R*.34);g.stroke();},
 // Hayrant (sutarpira): cyber-syncretic closed-eye ancestor totem with HV porcelain pin-insulators & nephrite chime
 sutarpira:(g,cx,cy,R,c1,c2)=>{const jd=c1||'#287e58',gd=c2||'#d8b24a';
  g.fillStyle=jd;g.fillRect(cx-R*.26,cy-R*.62,R*.52,R*.92);
  g.strokeStyle=gd;g.lineWidth=Math.max(2,R*.09);g.strokeRect(cx-R*.30,cy-R*.66,R*.60,R*.96);
  g.beginPath();for(const sx of [-1,1]){g.moveTo(cx+sx*R*.17,cy-R*.22);g.lineTo(cx+sx*R*.05,cy-R*.22);}g.stroke();
  g.beginPath();g.moveTo(cx-R*.76,cy-R*.12);g.lineTo(cx+R*.76,cy-R*.12);g.stroke();
  for(const sx of [-.58,.58]){g.fillStyle=gd;g.fillRect(cx+sx*R-R*.09,cy-R*.38,R*.18,R*.24);
   g.fillStyle=jd;g.fillRect(cx+sx*R-R*.06,cy+R*.02,R*.12,R*.58);}},
 // Battered Isle (barelintel): chiselled-blank portal lintel arch over an open-eyed prow wave (anti-Sanctum Unpainted Exiles)
 barelintel:(g,cx,cy,R,c1,c2)=>{const st=c1||'#d6dcd8',wv=c2||'#2e7890';
  g.strokeStyle=st;g.lineWidth=Math.max(2.4,R*.14);g.lineJoin='miter';
  g.beginPath();g.moveTo(cx-R*.68,cy+R*.48);g.lineTo(cx-R*.68,cy-R*.56);g.lineTo(cx+R*.68,cy-R*.56);g.lineTo(cx+R*.68,cy+R*.48);g.stroke();
  g.strokeRect(cx-R*.38,cy-R*.84,R*.76,R*.24);
  g.strokeStyle=wv;g.lineCap='round';g.lineWidth=Math.max(2,R*.10);
  g.beginPath();g.moveTo(cx-R*.82,cy+R*.70);g.quadraticCurveTo(cx-R*.35,cy+R*.44,cx,cy+R*.68);g.quadraticCurveTo(cx+R*.35,cy+R*.90,cx+R*.82,cy+R*.64);g.stroke();
  g.fillStyle=st;g.beginPath();g.arc(cx,cy+R*.05,R*.16,0,SYM_TAU);g.fill();g.fillStyle=wv;g.beginPath();g.arc(cx,cy+R*.05,R*.07,0,SYM_TAU);g.fill();},
 // Yusar / Wheel (yusarwheel): eight-spoke Wheel rim pierced by neural circuit traces & Faraday cage ring
 yusarwheel:(g,cx,cy,R,c1,c2)=>{const cyCol=c1||'#4ef6ff',gd=c2||'#d8b24a';
  g.strokeStyle=gd;g.lineWidth=Math.max(2.2,R*.12);g.beginPath();g.arc(cx,cy,R*.78,0,SYM_TAU);g.stroke();
  g.strokeStyle=cyCol;g.lineWidth=Math.max(1.6,R*.065);
  for(let k=0;k<8;k++){const a=k*SYM_TAU/8;g.beginPath();g.moveTo(cx+Math.cos(a)*R*.26,cy+Math.sin(a)*R*.26);g.lineTo(cx+Math.cos(a)*R*.76,cy+Math.sin(a)*R*.76);g.stroke();}
  g.strokeRect(cx-R*.24,cy-R*.24,R*.48,R*.48);g.fillStyle=cyCol;g.beginPath();g.arc(cx,cy,R*.10,0,SYM_TAU);g.fill();},
 // Free Giants / Vrivolci (vrivolci): clockwise right-handed bronze spirla rising over a snapped iron shackle & open torc
 vrivolci:(g,cx,cy,R,c1,c2)=>{const br=c1||'#d8a838',ir=c2||'#4a4e56';
  /* open-ended Freedman's Torc framing the emblem */
  g.strokeStyle=br;g.lineCap='round';g.lineWidth=Math.max(2.4,R*.13);
  g.beginPath();g.arc(cx,cy-R*.06,R*.74,SYM_PI*.68,SYM_PI*.32,false);g.stroke();
  g.fillStyle=br;for(const sx of [-1,1]){g.beginPath();g.arc(cx+sx*R*.39,cy+R*.56,R*.11,0,SYM_TAU);g.fill();}
  /* clockwise outward right-handed spirla (+1) in the heart */
  g.lineWidth=Math.max(2.0,R*.09);g.beginPath();
  for(let i=0;i<=48;i++){const t=i/48,a=-SYM_PI/2+t*SYM_TAU*2.15,r=R*(.06+.44*t);
   const x=cx+Math.cos(a)*r,y=cy-R*.10+Math.sin(a)*r;if(i)g.lineTo(x,y);else g.moveTo(x,y);}g.stroke();
  /* snapped iron slave-shackle halves flung apart below */
  g.strokeStyle=ir;g.lineWidth=Math.max(2.0,R*.085);
  for(const sx of [-1,1]){g.beginPath();g.moveTo(cx+sx*R*.86,cy+R*.82);g.lineTo(cx+sx*R*.52,cy+R*.82);g.lineTo(cx+sx*R*.44,cy+R*.70);g.stroke();}},
});
// the symbol each culture pack draws (mkCulture's `sym`), for code that has a culture key and no pack
const SYMBOL_OF = { iziz:'sun', republic:'triskele', talovolci:'triskele', vrivolci:'vrivolci', 'free-giants':'vrivolci', voth:'diamond', yuni:'hyperboloid', 'beast-rider':'claw', hykkousoi:'windwave', xanadu:'lotus',
 'ringsea-islander':'moon', lizardmen:'serpent', eastabyss:'star', tabisti:'tabisti', nomad:'horns', rustic:'fir', painted:'handstencil', 'painted-men':'handstencil',
 'timpar-kuran':'raven', reedlake:'fish', screamer:'skull', 'post-apoc':'gear', scrap:'gear',
 zeijani:'spiralarch', order:'scroll', dalab:'eye', geomancer:'geomancer', qiblai:'wheel',
 coyote:'coyote', korona:'korona', silkhead:'silkhead', dasri:'twohorns', 'two-horns':'twohorns',
 ashnomad:'triskele', 'dzagh-vardzi':'dzaghcross', kulanewa:'uncrownedbell',
 vinvolk:'vinvolk', rinkvolk:'rinkvolk', 'drum-vinvolk':'vinvolk', 'torus-rinkvolk':'rinkvolk',
 eternian:'closedeye', hayrant:'sutarpira', battered_isle:'barelintel', 'battered-isle':'barelintel',
 yusar:'yusarwheel', 'yusar-wheel':'yusarwheel', valley_expedition:'closedeye' };
