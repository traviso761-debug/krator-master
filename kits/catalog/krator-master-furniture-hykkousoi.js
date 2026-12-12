/* ======================================================================
   Hykkousoi furniture: the culture's palette and its fourteen shell-grown pieces, ported from the Ys settlement
   (settlements/ys/src/66-hyk-furniture.js): a cradle bed, two chests, a larder, a net rack, a fish rack, a pearl table,
   a chart table, a stool, a jar lamp, a tide niche, a hearth basin, a cushion ring and a scroll rack. Nacre and
   mother-of-pearl throughout, pale sea-linen and slate blue from the Hykkousoi pack (core/sockets/80-cultures.js),
   olive wood, bronze. Influences: Greek, Polynesian, organic. The bodies are lathes and the ribs, horns and cords are
   tubes (F.lathe, F.tube, F.ell in krator-furniture-core.js). Still to build: HYK_COMMON / HYK_COURT style sheets
   (accent 'nacre', accentFam 'nacre', motif 'wave', tapestry 'waves' or 'sun', statue 'figure') and the FK.set() tiers.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('hykkousoi', { name: 'Hykkousoi', pack: 'hykkousoi', influences: 'Greek; Polynesian; organic',
  materials: 'nacre and mother-of-pearl, shell, bone, olive wood, sea-linen, bronze, white marble',
  palette: {
    nacre: 0xe8e4ec, nacreRose: 0xe8d8dc, nacreSea: 0xd0e0e4, timberOlive: 0x9a8a5a, timberOliveDark: 0x6a5e3a, timberOliveLight: 0xb8a878,
    clothLinen: 0xe4eff0, clothSlate: 0x3f6a82, clothSlateDeep: 0x2c5a74, clothGoldSun: 0xd8a640, clothSeaGreen: 0x4a9a8a,
    bronze: 0x8a6a3a, gold: 0xd8a640, marbleWhite: 0xeae6de, stoneSea: 0x6a8a90, clayWhite: 0xe0dcd0, ropeFlax: 0xc8b888,
    flame: 0xffc861, ember: 0xd9762c,
    /* the Ys kit's shell palette (HPAL in settlements/ys/src/60-hyk-mat.js): the sea-city's white, cream and warm shell, coral, teal, barnacle grey, weed and crust */
    shellWhite: 0xf3ece0, shellCream: 0xeee5d6, shellWarm: 0xe9d9c2, shellWarmDeep: 0xdcc9ad, coralPink: 0xe8a08c, tealSea: 0x3e9c96, seaGreen: 0x6aa892,
    barnacle: 0xcdc8bd, barnacleDark: 0xb3aea3, boneIvory: 0xf1e9d8, boneCream: 0xe4dac6, weedGreen: 0x3c5a3a, crustBlack: 0x2a2622, lensTeal: 0x9fe0d8,
    pearlCool: 0x8ff0e0, coalWarm: 0xffd9a0,
    arilBlue: 0x246298, bayPurple: 0x742660, abaloneTeal: 0x56b8ae, sulfurYellow: 0xe6c838
  } });
/* END PALETTE */

/* Hykkousoi's pieces were written for the Ys settlement (settlements/ys/src/66-hyk-furniture.js) against its own F: a lathe
   and a tube take the Ys material names, an ellipsoid takes three radii. These wrappers map them onto the catalog F
   (F.lathe, F.tube, F.ell in krator-furniture-core.js): shell -> family 'shell', nacre -> 'nacre', bone -> 'bone', weed ->
   'cloth' (drawn double-sided), lens -> 'glass', barn and dark -> 'stone'. */
const HYK_FAM = { shell: 'shell', nacre: 'nacre', bone: 'bone', weed: 'cloth', lens: 'glass', barn: 'stone', dark: 'stone' };
function hykFurnLathe(F, x, z, prof, col, m, o) { o = o || {}; F.lathe(x, 0, z, prof, 0, col, HYK_FAM[m || 'shell'], { nu: o.nu, nv: o.nv, lobes: o.lobes, flute: o.flute, double: m === 'weed' || m === 'lens' }); }
function hykFurnTube(F, pts, r, col, m, o) { o = o || {}; F.tube(pts, r, col, HYK_FAM[m || 'shell'], { seg: o.seg == null ? 8 : o.seg }); }
function hykFurnEll(F, x, y, z, rx, ry, rz, col, m, rot) { F.ell(x, y, z, rx, ry, rz, rot || 0, col, HYK_FAM[m || 'shell']); }
/* a lit pearl or coal: a glowing ball (no point light, a sheet of a thousand pieces would not compile), on a bone bracket when o.bracket is given */
function hykFurnLight(F, x, y, z, o) { o = o || {};
  if (o.bracket) hykFurnTube(F, [o.bracket, [x, y - o.r * 0.7, z]], 0.012, F.pick(['boneIvory', 'boneCream']), 'bone', { seg: 6 });
  F.ball(x, y, z, o.r, F.col(o.cool ? 'pearlCool' : 'coalWarm'), 'glow'); }

// ---------------------------------------------------------------- the helpers (all through F)
// an oval for a lathe or a ring. F.lathe modulates r by `lobes` (cos nθ) and `flute` (a raised cosine; plain cos nθ at
// sharp 1), and r = R(1 + a cos2θ) alone is not an ellipse: once a > .2 its minor extent bulges past R(1 - a). Fitting
// both, the flute at n 4, puts r(0) at rx, r(90°) at rz and r(45°) on the ellipse, and the extents then peak on the axes.
// Returns {R, rx, rz, lobes, flute, at(θ)}: draw the body with radii as multiples of R and pass lobes and flute on.
function hykFurnOval(rx,rz){const k=rx/rz,p=(k-1)/(k+1),b=rz/rx;const R=rx*b/Math.sqrt(.5*b*b+.5);const A=rx/(R*(1+p))-1;
 return {R,rx,rz,lobes:{n:2,amp:p},flute:{n:4,amp:A,sharp:1},at:a=>R*(1+p*Math.cos(2*a))*(1+A*.5+A*.5*Math.cos(4*a))};}
// an ellipsoid of revolution about a vertical axis: r across, ry up, centre (x,yc,z); o:{lobes,flute,n,nu} (an oval's lobes and flute make it an oval)
function hykFurnBlob(F,x,yc,z,r,ry,col,m,o){o=o||{};const n=o.n == null ? 8 : o.n;const prof=[];
 for(let i=0;i<=n;i++){const a=-Math.PI/2+Math.PI*i/n;prof.push([Math.max(0,r*Math.cos(a)),yc+ry*Math.sin(a)]);}
 hykFurnLathe(F,x,z,prof,col,m,{nu:o.nu == null ? 18 : o.nu,nv:o.nv||n*2,lobes:o.lobes,flute:o.flute,inside:true});}
// a body about a vertical axis at (x,z) from a profile [[r,y],...] (y increasing), into the interior bucket
function hykFurnBody(F,x,z,prof,col,m,o){o=o||{};hykFurnLathe(F,x,z,prof,col,m,{nu:o.nu == null ? 24 : o.nu,nv:o.nv||Math.max(6,prof.length*2),lobes:o.lobes,flute:o.flute,inside:true});}
// a lip: a tube round a horizontal ring at height y, ring radius R modulated like a lathe (o.lobes, o.flute), tube radius r
function hykFurnRing(F,x,y,z,R,r,col,m,o){o=o||{};const n=o.n == null ? 28 : o.n;const pts=[];
 for(let i=0;i<=n;i++){const a=i/n*F.TAU;let R1=R;if(o.lobes)R1*=1+o.lobes.amp*Math.cos(o.lobes.n*a+(o.lobes.ph||0));
  if(o.flute)R1*=1+o.flute.amp*Math.pow(.5+.5*Math.cos(o.flute.n*a),o.flute.sharp == null ? 2 : o.flute.sharp);
  pts.push([x+R1*Math.cos(a),y+(o.wave?o.wave*Math.sin(a*(o.waveN == null ? 3 : o.waveN)):0),z+R1*Math.sin(a)]);}
 hykFurnTube(F,pts,r,col,m,{seg:o.seg == null ? 7 : o.seg});}
// the same ring stood up about the z axis (a scroll's tie, a loupe's rim seen edge-on)
function hykFurnRingZ(F,x,y,z,R,r,col,m,o){o=o||{};const n=o.n == null ? 16 : o.n;const pts=[];
 for(let i=0;i<=n;i++){const a=i/n*F.TAU;pts.push([x+R*Math.cos(a),y+R*Math.sin(a),z]);}hykFurnTube(F,pts,r,col,m,{seg:o.seg == null ? 5 : o.seg});}
// a knuckle: the ball that closes a tube's end
function hykFurnKnob(F,x,y,z,r,col,m){hykFurnBlob(F,x,y,z,r,r*.92,col,m,{n:5,nu:10});}
// a stalk from a to b, bowed sideways along o.dir by o.bow, radius r0 at a tapering to r1 at b, knuckled at each end
// that is not buried (o.noA, o.noB)
function hykFurnStalk(F,a,b,r0,r1,col,m,o){o=o||{};const n=o.n == null ? 6 : o.n;const pts=[];const bow=o.bow||0;const dir=o.dir||[1,0,0];
 for(let i=0;i<=n;i++){const t=i/n;const s=Math.sin(t*Math.PI)*bow;pts.push([a[0]+(b[0]-a[0])*t+dir[0]*s,a[1]+(b[1]-a[1])*t+dir[1]*s,a[2]+(b[2]-a[2])*t+dir[2]*s]);}
 hykFurnTube(F,pts,t=>r0+(r1-r0)*t,col,m,{seg:o.seg == null ? 7 : o.seg});
 if(!o.noA)hykFurnKnob(F,a[0],a[1],a[2],r0*1.25,col,m);if(!o.noB)hykFurnKnob(F,b[0],b[1],b[2],r1*1.25,col,m);}
// a sealed shell jar: a fluted belly drawn in to a neck, a nacre lid dished over the mouth, a weed binding at the seal
function hykFurnJar(F,x,y,z,r,h,col,lid,o){o=o||{};
 hykFurnBody(F,x,z,[[r*.45,y],[r*.8,y+h*.06],[r,y+h*.3],[r*.95,y+h*.55],[r*.6,y+h*.74],[r*.5,y+h*.8],[r*.55,y+h*.84]],col,'shell',{nu:16,nv:14,flute:{n:o.fl == null ? 9 : o.fl,amp:.06,sharp:1.5}});
 hykFurnBody(F,x,z,[[r*.5,y+h*.84],[r*.68,y+h*.86],[r*.6,y+h*.93],[r*.2,y+h*.98],[0,y+h]],lid,'nacre',{nu:14,nv:6});
 hykFurnRing(F,x,y+h*.845,z,r*.6,r*.05,F.col('weedGreen'),'weed',{n:16,seg:5});}
// a dish: the wall climbs to the rim at (R, yr) and caps flush over it (F.lathe winds outward only, so a hollow has no
// visible inside); a dark fill a finger proud inside the lip reads as the shadowed hollow; a lip ring stands on the rim.
// o.prof replaces the default wall; o.oval (hykFurnOval, with R = oval.R) makes it an oval; o.flute ribs a round one;
// o.lip the lip's tube radius; o.fill its colour
function hykFurnDish(F,x,z,R,yr,col,m,o){o=o||{};const y0=o.y0||0;const H=yr-y0;const O=o.oval;const lob=O?O.lobes:o.lobes,fl=O?O.flute:o.flute;
 const prof=o.prof||[[R*.3,y0],[R*.55,y0+H*.2],[R*.85,y0+H*.55],[R,y0+H*.9],[R*.98,yr],[R*.9,yr+.012],[0,yr+.02]];
 hykFurnBody(F,x,z,prof,col,m,{nu:o.nu == null ? 28 : o.nu,nv:o.nv == null ? 16 : o.nv,lobes:lob,flute:fl});
 const fx=O?O.rx*.9:R*.9*(1+(fl?fl.amp*.5:0)),fz=O?O.rz*.9:fx;
 hykFurnEll(F,x,yr+.02,z,fx,.012,fz,o.fill||F.col('crustBlack'),'dark');
 hykFurnRing(F,x,yr+.01,z,R*.97,o.lip||R*.06,o.lipCol||col,o.lipM||m,{lobes:lob,flute:fl,n:O?40:28});}
// a bone upright for a rack: a flattened shell pad for a foot, the stalk bowed outward, knuckled at the head
function hykFurnUpright(F,x,z,hx,hy,hz,r,col,o){o=o||{};
 hykFurnBlob(F,x,.05,z,r*2.6,.05,F.pick(['shellWarm','shellWarmDeep']),'shell',{n:4,nu:12,lobes:{n:3,amp:.06}});
 hykFurnStalk(F,[x,.03,z],[hx,hy,hz],r,r*.7,col,'bone',{bow:o.bow == null ? .05 : o.bow,dir:o.dir||[1,0,0],noA:true,n:7});}
// a salt fish hung by the tail: a flat lathe (lobes n 2) from the snout at y up to the tail fan at y+L, flat side to +z
function hykFurnFish(F,x,y,z,L,col){const r=L*.17;
 hykFurnBody(F,x,z,[[r*.15,y],[r*.7,y+L*.12],[r,y+L*.4],[r*.8,y+L*.62],[r*.3,y+L*.78],[r*.65,y+L*.92],[0,y+L]],col,'shell',{nu:12,nv:12,lobes:{n:2,amp:.55}});}

// ---------------------------------------------------------------- the pieces
// the bed: a hammock slung in a half-shell cradle. The cradle is an oval saddle closed over its back; two bone horns
// rise from its ends and the cloth sling hangs between them, dipping to rest on the shell.
FURN({key:'hykkousoi_shell_cradle_bed',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_shell_cradle_bed',name:'Shell cradle bed',culture:'hykkousoi',type:'bed',setting:'indoor',rooms:['bedroom'],w:2.1,d:1.0,h:.9,anchor:'floor',tier:'common',clearance:{left:.6,right:.6},materials:['bone','cloth'],
 build(F){const cs=F.pick(['shellWarm','shellWarmDeep']),cb=F.pick(['boneIvory','boneCream']),cw=F.col('tealSea'),cc=F.pick(['boneIvory','boneCream']),cg=F.col('seaGreen');
  const O=hykFurnOval(.95,.46),R=O.R;
  hykFurnBody(F,0,0,[[R*.4,0],[R*.78,.07],[R*.94,.18],[R,.33],[R*.9,.42],[R*.45,.46],[0,.48]],cs,'shell',{nu:44,nv:16,lobes:O.lobes,flute:O.flute});
  hykFurnRing(F,0,.36,0,R,.03,cs,'shell',{lobes:O.lobes,flute:O.flute,n:44});
  for(const s of [-1,1])hykFurnStalk(F,[s*.85,.3,0],[s*.70,.84,0],.07,.035,cb,'bone',{bow:.05,dir:[s,0,0],noA:true,n:7});
  const S=hykFurnOval(.82,.42);
  hykFurnLathe(F,0,0,[[S.R*.13,.50],[S.R*.68,.555],[S.R*.9,.60],[S.R,.635]],cw,'weed',{nu:30,nv:8,lobes:S.lobes,flute:S.flute,inside:true});   // the sling, open: cloth is two-sided
  for(const s of [-1,1])hykFurnTube(F,[[s*.78,.635,0],[s*.76,.72,0],[s*.70,.82,0]],.015,cc,'weed',{seg:5});
  const B=hykFurnOval(.26,.14);hykFurnBlob(F,-.5,.60,0,B.R,.085,F.col('coralPink'),'weed',{n:6,nu:14,lobes:B.lobes,flute:B.flute});   // the bolster
  hykFurnBlob(F,.35,.585,.05,.22,.045,cg,'weed',{n:5,nu:14,lobes:{n:3,amp:.08}});}});                                           // a folded cover

// the item container: a clam drum on a flared skirt under a nacre lid with a teal seam, a pearl clasp at the front and
// two bone hinges behind
FURN({key:'hykkousoi_nacre_chest',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_nacre_chest',name:'Nacre chest',culture:'hykkousoi',type:'storage',setting:'indoor',rooms:['bedroom','hall','store'],w:1.2,d:.7,h:.7,anchor:'floor',tier:'common',clearance:{front:.6},materials:['bone','nacre'],
 build(F){const cs=F.pick(['shellWhite','shellCream']),cn=F.col('nacre'),cb=F.pick(['boneIvory','boneCream']),ct=F.col('tealSea');
  const O=hykFurnOval(.565,.325),R=O.R;
  hykFurnBody(F,0,0,[[R*.86,0],[R*.98,.03],[R*.94,.1],[R*.97,.26],[R,.42],[R*.96,.5],[R*.6,.515],[0,.52]],cs,'shell',{nu:40,nv:18,lobes:O.lobes,flute:O.flute});
  hykFurnBody(F,0,0,[[R*.98,.5],[R*1.03,.53],[R*.99,.58],[R*.84,.64],[R*.5,.675],[0,.69]],cn,'nacre',{nu:40,nv:12,lobes:O.lobes,flute:O.flute});
  hykFurnRing(F,0,.515,0,R,.018,ct,'nacre',{lobes:O.lobes,flute:O.flute,n:40});
  hykFurnKnob(F,0,.55,.30,.03,cn,'nacre');
  for(const s of [-1,1])hykFurnKnob(F,s*R*.5,.52,-.31,.028,cb,'bone');}});

// the food container: sealed oyster-shell jars on a bone tripod stand, three on the dish and two on the shelf, the
// stalks drawn in to a crown ring and a nacre finial
FURN({key:'hykkousoi_oyster_larder',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_oyster_larder',name:'Oyster larder',culture:'hykkousoi',type:'storage',setting:'indoor',rooms:['bedroom','hall','kitchen','store'],w:.8,d:.8,h:1.1,anchor:'floor',tier:'common',clearance:{front:.5},materials:['bone','cloth','nacre'],
 build(F){const cb=F.pick(['boneIvory','boneCream']),cs=F.pick(['shellWhite','shellCream']),cn=F.col('nacre');
  hykFurnBody(F,0,0,[[.22,0],[.34,.025],[.36,.05],[.3,.065],[0,.07]],cs,'shell',{nu:30,nv:6,lobes:{n:3,amp:.05}});
  hykFurnBody(F,0,0,[[.2,.48],[.29,.5],[.28,.53],[0,.54]],cs,'shell',{nu:28,nv:5,lobes:{n:3,amp:.05,ph:Math.PI/3}});
  for(let k=0;k<3;k++){const a=k/3*F.TAU+.4;const c=Math.cos(a),s=Math.sin(a);
   hykFurnStalk(F,[.33*c,.04,.33*s],[.2*c,1.0,.2*s],.028,.02,cb,'bone',{bow:.03,dir:[c,0,s],noA:true,n:7});}
  hykFurnRing(F,0,1.0,0,.2,.016,cb,'bone',{n:20,seg:6});
  for(let k=0;k<3;k++){const a=k/3*F.TAU+.4+Math.PI/3;hykFurnTube(F,[[.2*Math.cos(a),1.0,.2*Math.sin(a)],[.1*Math.cos(a),1.04,.1*Math.sin(a)],[0,1.06,0]],.012,cb,'bone',{seg:5});}
  hykFurnKnob(F,0,1.06,0,.03,cn,'nacre');
  for(let k=0;k<3;k++){const a=k/3*F.TAU+.4+Math.PI/3;hykFurnJar(F,.19*Math.cos(a),.065,.19*Math.sin(a),F.rr(.12,.135),F.rr(.36,.41),F.pick(['shellWarm','shellWarmDeep']),cn,{fl:7+k});}
  for(const k of [0,1]){const a=k*Math.PI+.4;hykFurnJar(F,.13*Math.cos(a),.535,.13*Math.sin(a),F.rr(.085,.1),F.rr(.26,.3),F.pick(['shellWhite','shellCream']),cn,{fl:9});}}});

// nets and floats on a bone rack: two bowed uprights on pad feet, a sagging top bar and a mid bar, twine draped from
// bar to bar, two rolled nets bound with cord, glass floats hung from the mid bar
FURN({key:'hykkousoi_net_rack',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_net_rack',name:'Net rack',culture:'hykkousoi',type:'rack',setting:'both',rooms:['hall','workshop','store'],w:1.8,d:.5,h:2.0,anchor:'floor',tier:'common',task:['storage'],clearance:{front:.6},materials:['bone','cloth','glass'],
 build(F){const cb=F.pick(['boneIvory','boneCream']),ct=F.pick(['shellWarm','shellWarmDeep']),cl=F.col('lensTeal');
  for(const s of [-1,1])hykFurnUpright(F,s*.76,0,s*.80,1.9,0,.05,cb,{bow:.04,dir:[s,0,0]});
  hykFurnTube(F,[[-.80,1.9,0],[-.4,1.87,0],[0,1.86,0],[.4,1.87,0],[.80,1.9,0]],.035,cb,'bone',{seg:7});
  hykFurnTube(F,[[-.78,1.05,0],[0,1.02,0],[.78,1.05,0]],.03,cb,'bone',{seg:6});
  const N=9;for(let i=0;i<N;i++){const x0=-.62+1.24*i/(N-1);const x1=x0+F.rr(-.25,.25);const x2=x1+F.rr(-.15,.15);const yb=F.rr(.25,.6);
   hykFurnTube(F,[[x0,1.88,.03],[x0*.9+x1*.1,1.5,.09],[x1,1.03,.04],[x2,yb,F.rr(-.06,.06)],[x2+F.rr(-.05,.05),yb-.1,0]],.011,F.pick(['boneIvory','boneCream']),'weed',{seg:4});}
  for(const k of [0,1]){const x=k?.42:-.38;hykFurnBlob(F,x,1.42,.02,.11,.42,F.col('seaGreen'),'weed',{n:7,nu:14,lobes:{n:5,amp:.06}});
   hykFurnRing(F,x,1.3,.02,.1,.012,ct,'weed',{n:14,seg:5});hykFurnRing(F,x,1.58,.02,.1,.012,ct,'weed',{n:14,seg:5});}
  for(let i=0;i<4;i++){const x=-.55+1.1*i/3+F.rr(-.05,.05);const y=F.rr(.72,.86);hykFurnTube(F,[[x,1.03,0],[x,y+.06,0]],.009,ct,'weed',{seg:4});hykFurnBlob(F,x,y,0,.065,.065,cl,'lens',{n:6,nu:12});}}});

// the pearl-sorting table: one lathe from the foot through the stem to an oval top with a raised edge; three lipped
// trays of graded pearls on it, and the sorter's loupe laid at the near edge
FURN({key:'hykkousoi_pearl_table',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_pearl_table',name:'Pearl table',culture:'hykkousoi',type:'table',setting:'indoor',rooms:['workshop','hall'],w:1.6,d:.9,h:.8,anchor:'floor',tier:'common',task:[],clearance:{front:.7},materials:['bone','glass','nacre','stone'],
 build(F){const cs=F.pick(['shellWhite','shellCream']),cw=F.pick(['shellWarm','shellWarmDeep']),cb=F.pick(['boneIvory','boneCream']),cl=F.col('lensTeal');
  const O=hykFurnOval(.74,.42),R=O.R;
  hykFurnBody(F,0,0,[[.3,0],[.26,.04],[.14,.14],[.11,.36],[.16,.52],[R*.55,.6],[R*.92,.645],[R,.67],[R*.98,.69],[R*.6,.70],[0,.705]],cw,'shell',{nu:44,nv:26,lobes:O.lobes,flute:O.flute});
  hykFurnRing(F,0,.695,0,R*.99,.02,cs,'shell',{lobes:O.lobes,flute:O.flute,n:44});
  const T=[[-.4,-.08,.16,.012],[.05,.12,.14,.018],[.4,-.1,.13,.024]];
  for(const t of T){const x=t[0],z=t[1],r=t[2],pr=t[3];hykFurnBody(F,x,z,[[r*.8,.70],[r,.715],[r*.95,.73],[0,.735]],cs,'shell',{nu:20,nv:4});
   hykFurnEll(F,x,.735,z,r*.86,.006,r*.86,F.col('crustBlack'),'dark');hykFurnRing(F,x,.73,z,r*.97,.01,cs,'shell',{n:20,seg:5});
   const n=5+Math.floor(F.rr(0,5));for(let i=0;i<n;i++){const a=F.rr(0,F.TAU),d=F.rr(0,r*.6);hykFurnBlob(F,x+d*Math.cos(a),.742+pr,z+d*Math.sin(a),pr,pr,F.col('nacre'),'nacre',{n:4,nu:8});}}
  hykFurnBlob(F,.5,.717,.3,.05,.012,cl,'lens',{n:3,nu:14});hykFurnRing(F,.5,.717,.3,.052,.007,cb,'bone',{n:16,seg:5});
  hykFurnTube(F,[[.55,.717,.33],[.66,.717,.39]],.009,cb,'bone',{seg:5});hykFurnKnob(F,.66,.717,.39,.012,cb,'bone');}});

// the low shell stool, two variants: a waisted limpet with a domed seat, or a barnacle drum in grey with a cushion
FURN({key:'hykkousoi_shell_stool',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_shell_stool',name:'Shell stool',culture:'hykkousoi',type:'chair',setting:'indoor',rooms:['hall','tavern','bedroom','workshop'],w:.5,d:.5,h:.45,variants:2,variantNames:['limpet','barnacle'],anchor:'floor',tier:'common',clearance:{front:.4},materials:['bone','cloth','stone'],
 build(F){if(F.variant%2===0){
   hykFurnBody(F,0,0,[[.2,0],[.21,.02],[.15,.1],[.12,.2],[.14,.3],[.22,.38],[.23,.405],[.2,.43],[.1,.44],[0,.445]],F.pick(['shellWarm','shellWarmDeep']),'shell',{nu:30,nv:16,flute:{n:12,amp:.05,sharp:1.5}});
   hykFurnRing(F,0,.405,0,.225,.012,F.pick(['shellWhite','shellCream']),'shell',{n:28,seg:5});}
  else{
   hykFurnBody(F,0,0,[[.225,0],[.23,.03],[.21,.2],[.195,.35],[.165,.38],[0,.39]],F.pick(['barnacle','barnacleDark']),'barn',{nu:28,nv:10,flute:{n:8,amp:.07,sharp:2.5}});
   hykFurnBlob(F,0,.40,0,.2,.04,F.col('tealSea'),'weed',{n:5,nu:18,lobes:{n:6,amp:.04}});hykFurnKnob(F,0,.43,0,.015,F.pick(['boneIvory','boneCream']),'bone');}}});

// the bioluminescent jar lamp: a limpet foot drawn up into a stalk, the cool pearl in its socket on a bracket from the
// stalk's head, a lens-glass jar round it stoppered in shell and corded at the neck
FURN({key:'hykkousoi_jar_lamp',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_jar_lamp',name:'Jar lamp',culture:'hykkousoi',type:'lamp',setting:'both',rooms:['hall','bedroom','tavern','workshop','library'],w:.4,d:.4,h:.6,anchor:'floor',tier:'common',task:[],clearance:{},materials:['bone','cloth','emissive','glass'],
 build(F){const cs=F.pick(['shellWhite','shellCream']),cw=F.col('weedGreen');
  hykFurnBody(F,0,0,[[.17,0],[.18,.015],[.12,.05],[.055,.1],[.04,.2],[.05,.25],[.035,.27]],cs,'shell',{nu:22,nv:12,flute:{n:9,amp:.05,sharp:1.5}});
  hykFurnLight(F,0,.40,0,{cool:true,r:.085,bracket:[0,.26,0]});   // the bracket is in the piece's frame (F.light transforms it)
  hykFurnLathe(F,0,0,[[.055,.30],[.12,.33],[.14,.40],[.125,.47],[.08,.52],[.065,.545],[.075,.56]],F.col('lensTeal'),'lens',{nu:20,nv:12,inside:true});
  hykFurnBody(F,0,0,[[.065,.555],[.075,.565],[.05,.585],[0,.595]],cs,'shell',{nu:14,nv:4});
  hykFurnRing(F,0,.55,0,.07,.01,cw,'weed',{n:16,seg:5});}});

// the plainer sea chest in barnacle grey: a long oval drum, a shallow lid, a bone seam and hasp, barnacles grown on
// the lower body, rope handles at the ends
FURN({key:'hykkousoi_sea_chest',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_sea_chest',name:'Sea chest',culture:'hykkousoi',type:'storage',setting:'indoor',rooms:['bedroom','store','hall'],w:1.4,d:.6,h:.6,anchor:'floor',tier:'common',clearance:{front:.6},materials:['bone','cloth','stone'],
 build(F){const cg=F.pick(['barnacle','barnacleDark']),cg2=F.pick(['barnacle','barnacleDark']),cb=F.pick(['boneIvory','boneCream']),cw=F.pick(['barnacle','barnacleDark']);
  const O=hykFurnOval(.66,.285),R=O.R;
  hykFurnBody(F,0,0,[[R*.8,0],[R*.96,.03],[R*.98,.2],[R,.38],[R*.97,.42],[R*.5,.435],[0,.44]],cg,'barn',{nu:40,nv:14,lobes:O.lobes,flute:O.flute});
  hykFurnBody(F,0,0,[[R*.97,.43],[R*1.02,.46],[R*.98,.5],[R*.8,.55],[R*.4,.58],[0,.59]],cg2,'barn',{nu:40,nv:10,lobes:O.lobes,flute:O.flute});
  hykFurnRing(F,0,.445,0,R*.98,.014,cb,'bone',{lobes:O.lobes,flute:O.flute,n:40});
  for(let i=0;i<10;i++){if(!F.chance(.75))continue;const a=F.rr(0,F.TAU);const rr1=O.at(a)*.97;const s=F.rr(.012,.022);hykFurnBlob(F,rr1*Math.cos(a),F.rr(.04,.3),rr1*Math.sin(a),s,s*.6,F.pick(['barnacle','barnacleDark']),'barn',{n:3,nu:8});}
  hykFurnKnob(F,0,.45,O.rz*.93,.025,cb,'bone');
  for(const s of [-1,1]){const x=s*O.rx*.95;hykFurnTube(F,[[x-s*.12,.3,0],[x+s*.03,.33,0],[x+s*.05,.24,0],[x-s*.12,.2,0]],.013,cw,'weed',{seg:5});}}});

// the tide-shrine niche (wall-anchored, its back at -z): a stem rising to an oval basin whose pool is a dark hollow under
// a lens skin; a fluted nacre crest and two lesser spires grown from the back of the rim, the pearl held before the crest
// on a bracket, offerings on the rim and weed hanging from it
FURN({key:'hykkousoi_tide_niche',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_tide_niche',name:'Tide niche',culture:'hykkousoi',type:'shrine',setting:'indoor',rooms:['hall','shrine','bedroom'],w:.9,d:.4,h:1.2,anchor:'wall',tier:'common',clearance:{front:.6},materials:['bone','cloth','emissive','glass','nacre','stone'],
 build(F){const cs=F.pick(['shellWhite','shellCream']),cn=F.col('nacre'),cw=F.col('weedGreen'),ct=F.col('tealSea');
  const O=hykFurnOval(.33,.17),R=O.R;
  hykFurnDish(F,0,0,R,.70,cs,'shell',{oval:O,nu:36,nv:22,lip:.016,lipCol:cn,lipM:'nacre',prof:[[.16,0],[.19,.03],[.1,.1],[.08,.3],[.1,.5],[R*.7,.6],[R*.95,.67],[R,.70],[R*.9,.712],[0,.72]]});
  hykFurnLathe(F,0,0,[[R*.86,.722],[R*.6,.728],[0,.73]],ct,'lens',{nu:28,nv:3,lobes:O.lobes,flute:O.flute,inside:true});
  hykFurnBody(F,0,-.085,[[.07,.69],[.1,.78],[.1,.92],[.065,1.06],[.02,1.16],[0,1.18]],cn,'nacre',{nu:20,nv:12,flute:{n:10,amp:.1,sharp:2}});
  for(const s of [-1,1])hykFurnBody(F,s*.26,-.1,[[.05,.68],[.065,.76],[.055,.86],[.02,.95],[0,.97]],cn,'nacre',{nu:14,nv:8,flute:{n:8,amp:.1,sharp:2}});
  hykFurnLight(F,0,.94,.03,{cool:true,r:.07,nacre:true,bracket:[0,.9,-.085]});
  for(let i=0;i<4;i++){const a=F.rr(.3,2.8);const rr1=O.at(a)*.95;hykFurnBlob(F,rr1*Math.cos(a),.735,rr1*Math.sin(a),.014,.014,F.col('nacre'),'nacre',{n:4,nu:8});}
  hykFurnTube(F,[[.2,.71,.12],[.26,.6,.17],[.24,.45,.15]],.01,cw,'weed',{seg:4});}});

// the salt-fish rack: two bowed uprights, a top bar and a mid bar, flat fish hung by the tail from both, a salt tub at
// the foot with a drift of salt in it
FURN({key:'hykkousoi_fish_rack',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_fish_rack',name:'Fish rack',culture:'hykkousoi',type:'rack',setting:'both',rooms:['kitchen','workshop','store'],w:1.6,d:.6,h:2.1,anchor:'floor',tier:'common',task:['storage'],clearance:{front:.6},materials:['bone','cloth','stone'],
 build(F){const cb=F.pick(['boneIvory','boneCream']),cw=F.pick(['shellWarm','shellWarmDeep']);
  for(const s of [-1,1])hykFurnUpright(F,s*.66,0,s*.70,2.0,0,.045,cb,{bow:.035,dir:[s,0,0]});
  hykFurnTube(F,[[-.70,2.0,0],[-.35,1.97,0],[0,1.96,0],[.35,1.97,0],[.70,2.0,0]],.03,cb,'bone',{seg:7});
  hykFurnTube(F,[[-.69,1.25,0],[0,1.22,0],[.69,1.25,0]],.025,cb,'bone',{seg:6});
  const hang=(x,yb,z)=>{const L=F.rr(.36,.5);const y0=yb-.06-L;hykFurnTube(F,[[x,yb,z],[x,y0+L-.02,z]],.008,cw,'weed',{seg:4});hykFurnFish(F,x,y0,z,L,(F.chance(.6)?F.col('boneIvory'):F.col('barnacle')));};
  for(let i=0;i<6;i++)hang(-.55+1.1*i/5+F.rr(-.03,.03),1.95,F.rr(-.1,.1));
  for(let i=0;i<5;i++)hang(-.5+1.0*i/4+F.rr(-.03,.03),1.22,F.rr(-.08,.08));
  hykFurnDish(F,.15,.05,.2,.26,F.pick(['barnacle','barnacleDark']),'barn',{nu:24,nv:12,lip:.014,prof:[[.1,0],[.18,.04],[.2,.18],[.2,.26],[.18,.272],[0,.28]]});
  for(let i=0;i<5;i++){const a=F.rr(0,F.TAU),d=F.rr(0,.1);hykFurnBlob(F,.15+d*Math.cos(a),.29,.05+d*Math.sin(a),F.rr(.02,.035),.012,F.pick(['shellWhite','shellCream']),'shell',{n:3,nu:8});}}});

// the hearth basin: three bone feet carry a ring, the wide fluted basin rests in it, its hollow a bed of ash and charcoal
// with three coals glowing bare in it (warm lights), and a pot set on the coals
FURN({key:'hykkousoi_hearth_basin',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_hearth_basin',name:'Hearth basin',culture:'hykkousoi',type:'stove',setting:'indoor',rooms:['hall','kitchen','tavern'],w:1.0,d:1.0,h:.5,anchor:'floor',tier:'common',task:['cooking','socializing'],clearance:{front:.8},materials:['bone','emissive','stone'],
 build(F){const cs=F.pick(['shellWarm','shellWarmDeep']),cb=F.pick(['boneIvory','boneCream']),cc=F.col('crustBlack');
  for(let k=0;k<3;k++){const a=k/3*F.TAU+.6;const c=Math.cos(a),s=Math.sin(a);hykFurnBlob(F,.36*c,.035,.36*s,.055,.035,F.pick(['shellWhite','shellCream']),'shell',{n:4,nu:10});
   hykFurnStalk(F,[.36*c,.03,.36*s],[.3*c,.12,.3*s],.035,.03,cb,'bone',{n:3,noA:true});}
  hykFurnRing(F,0,.12,0,.3,.025,cb,'bone',{n:30,seg:7});
  const R=.455;hykFurnDish(F,0,0,R,.37,cs,'shell',{nu:40,nv:14,flute:{n:14,amp:.04,sharp:1.5},lip:.022,fill:cc,prof:[[.12,.08],[.3,.14],[R*.9,.26],[R,.37],[R*.93,.382],[0,.39]]});
  for(let i=0;i<6;i++){const a=F.rr(0,F.TAU),d=F.rr(.05,.3);hykFurnEll(F,d*Math.cos(a),.395,d*Math.sin(a),F.rr(.03,.05),.02,F.rr(.02,.035),cc,'dark',F.rr(0,3));}
  for(let i=0;i<3;i++){const a=i/3*F.TAU+F.rr(0,1),d=F.rr(.04,.22);hykFurnLight(F,d*Math.cos(a),.40,d*Math.sin(a),{r:F.rr(.035,.05),bare:true});}
  hykFurnBody(F,-.16,.08,[[.06,.39],[.1,.41],[.11,.45],[.09,.475],[.1,.485],[.04,.49],[0,.495]],F.pick(['barnacle','barnacleDark']),'barn',{nu:16,nv:8});}});

// the cushion ring: seven cushions in sea colours (teal, undyed, sea-green, pale: the weed cloth's green cast turns
// coral to mud) round a low nacre-lipped dish with three cups set in its hollow
FURN({key:'hykkousoi_cushion_ring',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_cushion_ring',name:'Cushion ring',culture:'hykkousoi',type:'bench',setting:'indoor',rooms:['hall','tavern'],w:2.4,d:2.4,h:.4,anchor:'floor',tier:'common',task:['resting','socializing'],clearance:{},materials:['bone','cloth','nacre','stone'],
 build(F){const cs=F.pick(['shellWhite','shellCream']),cn=F.col('nacre');
  hykFurnDish(F,0,0,.42,.27,cs,'shell',{nu:36,nv:14,flute:{n:10,amp:.05,sharp:1.6},lip:.02,lipCol:cn,lipM:'nacre',prof:[[.22,0],[.24,.03],[.13,.1],[.12,.17],[.3,.22],[.42,.27],[.39,.282],[0,.29]]});
  for(let k=0;k<3;k++){const a=k/3*F.TAU+.5;hykFurnBody(F,.2*Math.cos(a),.2*Math.sin(a),[[.03,.29],[.05,.31],[.055,.35],[.045,.37],[0,.375]],F.pick(['shellWarm','shellWarmDeep']),'shell',{nu:12,nv:6});}
  const n=7,dye=[F.col('tealSea'),F.col('shellWarm'),F.col('seaGreen'),F.col('lensTeal')];for(let k=0;k<n;k++){const a=k/n*F.TAU+F.rr(-.08,.08);const d=F.rr(.80,.84);const x=d*Math.cos(a),z=d*Math.sin(a);const r=F.rr(.28,.32),ry=F.rr(.085,.1);
   hykFurnBlob(F,x,ry,z,r,ry,dye[k%4],'weed',{n:6,nu:20,lobes:{n:5,amp:.05,ph:F.rr(0,F.TAU)}});
   hykFurnKnob(F,x,ry*2-.01,z,.018,F.pick(['boneIvory','boneCream']),'bone');}}});

// the Navigator's chart table: two fluted pedestals under an oval top with a nacre chart inlaid in it, a bone rail on
// posts round the far edge, two lenses on stalks, a loupe laid on the chart, pearl markers and dividers
FURN({key:'hykkousoi_chart_table',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_chart_table',name:'Chart table',culture:'hykkousoi',type:'table',setting:'indoor',rooms:['hall','library'],w:2.0,d:1.2,h:.9,anchor:'floor',tier:'common',task:['reading','writing'],clearance:{front:.8},materials:['bone','glass','nacre'],
 build(F){const cs=F.pick(['shellWarm','shellWarmDeep']),cb=F.pick(['boneIvory','boneCream']),cn=F.col('nacre'),cl=F.col('lensTeal');
  const O=hykFurnOval(.94,.52),R=O.R;
  for(const s of [-1,1])hykFurnBody(F,s*.48,0,[[.24,0],[.25,.03],[.14,.12],[.1,.4],[.13,.62],[.22,.72],[.26,.745]],cs,'shell',{nu:24,nv:14,flute:{n:10,amp:.05,sharp:1.6},lobes:{n:2,amp:.15}});
  hykFurnBody(F,0,0,[[R*.5,.74],[R*.9,.755],[R,.78],[R*.99,.8],[R*.6,.812],[0,.815]],cs,'shell',{nu:48,nv:8,lobes:O.lobes,flute:O.flute});
  const C=hykFurnOval(.65,.36);hykFurnLathe(F,0,0,[[C.R,.815],[C.R*.96,.82],[0,.822]],cn,'nacre',{nu:40,nv:3,lobes:C.lobes,flute:C.flute,inside:true});
  const posts=10,rp=[];for(let k=0;k<=posts;k++){const a=Math.PI/2+.35+k/posts*(F.TAU-.7);const rr1=O.at(a)*.96;rp.push([rr1*Math.cos(a),rr1*Math.sin(a)]);}
  hykFurnTube(F,rp.map(p=>[p[0],.875,p[1]]),.014,cb,'bone',{seg:6});
  for(let k=0;k<=posts;k+=2){const p=rp[k];hykFurnStalk(F,[p[0],.8,p[1]],[p[0],.875,p[1]],.012,.012,cb,'bone',{n:2,noA:true});}
  for(const s of [-1,1]){hykFurnStalk(F,[s*.55,.81,-.3],[s*.5,.845,-.26],.012,.009,cb,'bone',{n:3,noA:true});hykFurnBlob(F,s*.5,.845,-.26,.042,.042,cl,'lens',{n:5,nu:12});}
  hykFurnBlob(F,.25,.83,.2,.055,.008,cl,'lens',{n:3,nu:14});hykFurnRing(F,.25,.83,.2,.055,.007,cb,'bone',{n:16,seg:5});
  for(let i=0;i<5;i++)hykFurnBlob(F,F.rr(-.4,.4),.835,F.rr(-.2,.2),.013,.013,F.col('nacre'),'nacre',{n:4,nu:8});
  hykFurnTube(F,[[-.3,.83,.25],[-.1,.86,.18],[.08,.83,.1]],.006,cb,'bone',{seg:4});}});

// the Library's scroll-cell rack (wall-anchored, its back at -z): an oval honeycomb of six-sided shell cells, each a short
// open tube along z, scrolls in most of them capped in bone and tied in nacre, the comb's back dark, a bone rim round
// it, three pad feet under it
FURN({key:'hykkousoi_scroll_rack',source:'settlements/ys/src/66-hyk-furniture.js hykkousoi_scroll_rack',name:'Scroll rack',culture:'hykkousoi',type:'shelf',setting:'indoor',rooms:['library','study'],w:2.4,d:.6,h:2.2,anchor:'wall',tier:'common',task:['storage','reading'],clearance:{front:.8},materials:['bone','nacre','stone'],
 build(F){const cb=F.pick(['boneIvory','boneCream']),cn=F.col('nacre');
  const RX=1.08,RY=.95,CY=1.13,cr=.128,dx=.225,dy=.195;
  hykFurnEll(F,0,CY,-.27,RX*1.0,RY*1.0,.02,F.col('crustBlack'),'dark');
  for(let j=-5;j<=5;j++){const y=CY+j*dy;const off=(j&1)?dx/2:0;for(let i=-5;i<=5;i++){const x=i*dx+off;
    const ex=x/(RX-cr),ey=(y-CY)/(RY-cr);if(ex*ex+ey*ey>1)continue;
    hykFurnTube(F,[[x,y,-.24],[x,y,.24]],cr,F.pick(['shellWhite','shellCream']),'shell',{seg:6});
    if(F.chance(.62)){const r=F.rr(.06,.08);const z1=F.rr(.1,.2);hykFurnTube(F,[[x,y-.02,-.2],[x,y-.02,z1]],r,(F.chance(.5)?F.col('boneIvory'):F.col('shellWarm')),'bone',{seg:9});
     hykFurnBlob(F,x,y-.02,z1,r,r,cb,'bone',{n:4,nu:9});hykFurnRingZ(F,x,y-.02,z1-.04,r*1.05,.008,cn,'nacre',{n:12,seg:4});}}}
  const rim=[];for(let k=0;k<=40;k++){const a=k/40*F.TAU;rim.push([RX*1.06*Math.cos(a),CY+RY*1.06*Math.sin(a),-.05]);}hykFurnTube(F,rim,.03,cb,'bone',{seg:7});
  for(const x of [-.65,0,.65])hykFurnBlob(F,x,.06,-.05,.17,.06,F.pick(['shellWarm','shellWarmDeep']),'shell',{n:4,nu:14,lobes:{n:3,amp:.06}});}});

/* ======================================================================
   Wave #4 Expansion: 10 League of Amphitriton Masterwork Pieces (15..24)
   Biological, Material & Epigraphic Laws:
     - Trueborn rib-gill clearance (`gill_safe`): open lateral rib-gill channels
       and humid abalone/shell misting basins on klinai couches & court thrones.
     - Zero electrical technology: grown nacre, abalone, shell-lime, karst
       marble, olive-wood, bronze, murex `bayPurple` & `arilBlue`, biolume pearls.
     - Hykkousik Script (`Σ, Δ, Ω, ψ, λ, κ, α` + wind-over-wave full stop):
       drawn as pure deterministic vector strokes on canvas decals (0% English!).
   ====================================================================== */

function hykFurnDrawGlyph(ctx, idx, cx, cy, r, col, lw) {
  const g = idx % 8;
  ctx.strokeStyle = col;
  ctx.lineWidth = lw;
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  ctx.beginPath();
  if (g === 0) {
    /* Sigma (Σ) */
    ctx.moveTo(cx + r * 0.70, cy - r * 0.80);
    ctx.lineTo(cx - r * 0.70, cy - r * 0.80);
    ctx.lineTo(cx + r * 0.12, cy);
    ctx.lineTo(cx - r * 0.70, cy + r * 0.80);
    ctx.lineTo(cx + r * 0.70, cy + r * 0.80);
  } else if (g === 1) {
    /* Delta (Δ) */
    ctx.moveTo(cx, cy - r * 0.82);
    ctx.lineTo(cx + r * 0.76, cy + r * 0.78);
    ctx.lineTo(cx - r * 0.76, cy + r * 0.78);
    ctx.closePath();
  } else if (g === 2) {
    /* Omega (Ω) */
    ctx.arc(cx, cy - r * 0.10, r * 0.68, Math.PI * 0.82, Math.PI * 2.18, false);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(cx - r * 0.82, cy + r * 0.70);
    ctx.lineTo(cx - r * 0.34, cy + r * 0.70);
    ctx.moveTo(cx + r * 0.34, cy + r * 0.70);
    ctx.lineTo(cx + r * 0.82, cy + r * 0.70);
  } else if (g === 3) {
    /* Psi (ψ) */
    ctx.moveTo(cx, cy - r * 0.84);
    ctx.lineTo(cx, cy + r * 0.84);
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, cy - r * 0.24, r * 0.68, 0, Math.PI, false);
  } else if (g === 4) {
    /* Lambda (λ) */
    ctx.moveTo(cx - r * 0.54, cy - r * 0.82);
    ctx.lineTo(cx + r * 0.64, cy + r * 0.82);
    ctx.moveTo(cx + r * 0.04, cy);
    ctx.lineTo(cx - r * 0.64, cy + r * 0.82);
  } else if (g === 5) {
    /* Kappa (κ) */
    ctx.moveTo(cx - r * 0.55, cy - r * 0.82);
    ctx.lineTo(cx - r * 0.55, cy + r * 0.82);
    ctx.moveTo(cx + r * 0.62, cy - r * 0.72);
    ctx.lineTo(cx - r * 0.44, cy + r * 0.04);
    ctx.lineTo(cx + r * 0.66, cy + r * 0.80);
  } else if (g === 6) {
    /* Alpha (α) */
    ctx.arc(cx - r * 0.16, cy, r * 0.48, 0, Math.PI * 2);
    ctx.moveTo(cx + r * 0.24, cy - r * 0.52);
    ctx.lineTo(cx + r * 0.72, cy + r * 0.56);
  } else {
    /* Wind-over-wave full stop */
    for (let k = 0; k < 5; k++) {
      const px = cx - r * 0.72 + k * r * 0.36;
      const py = cy + (k % 2 === 1 ? r * 0.26 : -r * 0.08);
      if (k === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, cy - r * 0.42, r * 0.38, Math.PI * 1.1, Math.PI * 1.9, false);
  }
  ctx.stroke();
}

function hykFurnPaintMosaic(bgCss, frameCss, primaryCss, accentCss, seedOff) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(4, Math.min(W, H) * 0.06);
    ctx.strokeStyle = frameCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.04);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
    /* Wave-crest meander header & footer bands */
    const nWave = Math.max(4, Math.round(W / 28));
    for (const fy of [0.18, 0.84]) {
      ctx.strokeStyle = primaryCss;
      ctx.lineWidth = Math.max(1.8, Math.min(W, H) * 0.025);
      ctx.beginPath();
      for (let i = 0; i <= nWave * 2; i++) {
        const wx = pad * 1.6 + (W - pad * 3.2) * (i / (nWave * 2));
        const wy = H * fy + (i % 2 === 0 ? -1 : 1) * H * 0.035;
        if (i === 0) ctx.moveTo(wx, wy); else ctx.lineTo(wx, wy);
      }
      ctx.stroke();
    }
    /* Central Amphitriton Hykkousik biological glyph sequence (0% English!) */
    const cols = 4;
    for (let c = 0; c < cols; c++) {
      const gx = pad * 2.2 + (W - pad * 4.4) * ((c + 0.5) / cols);
      const gy = H * 0.51;
      const gr = Math.min((W - pad * 4) / (cols * 2.5), H * 0.16);
      hykFurnDrawGlyph(ctx, c + seedOff, gx, gy, gr, c % 2 === 0 ? primaryCss : accentCss, Math.max(2, gr * 0.18));
    }
  };
}

/* 15. Gill-Safe Klinai Symposium & Sleeping Couch */
FURN({
  key: 'hykkousoi_gill_safe_klinai_couch',
  name: 'Gill-safe klinai couch',
  culture: 'hykkousoi', tier: 'court', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'hall', 'tavern', 'audience', 'barracks'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.25, left: 0.4, right: 0.4 },
  materials: ['timber', 'bronze', 'nacre', 'bone', 'cloth', 'glass', 'stone'],
  w: 2.08, d: 0.98, h: 0.94, variants: 2,
  variantNames: ['aril-blue-silk-and-nacre', 'bay-purple-murex-and-olive'],
  build: function (F) {
    const v = F.variant % 2;
    const wood = F.col('timberOlive'), woodDark = F.col('timberOliveDark'), brz = F.col('bronze');
    const clothCol = F.col(v === 0 ? 'arilBlue' : 'bayPurple');
    const trimCol = F.col(v === 0 ? 'nacre' : 'abaloneTeal');
    /* Four turned bronze-shod olive-wood Greek klinai legs */
    for (const sx of [-0.88, 0.88]) {
      for (const sz of [-0.35, 0.35]) {
        F.cyl(sx, 0, sz, 0.052, 0.06, 0, brz, 'bronze');
        F.lathe(sx, 0.06, sz, [[0.046, 0], [0.034, 0.10], [0.054, 0.20], [0.038, 0.30], [0.052, 0.35]], 0, woodDark, 'wood', { nu: 14 });
      }
      F.box(sx, 0.16, 0, 0.05, 0.045, 0.68, 0, wood, 'wood');
    }
    /* Olive-wood couch rail & nacre wave-meander apron inlay */
    F.box(0, 0.40, 0, 1.96, 0.07, 0.82, 0, wood, 'wood');
    F.box(0, 0.42, 0.408, 1.82, 0.032, 0.018, 0, trimCol, 'nacre');
    F.box(0, 0.42, -0.408, 1.82, 0.032, 0.018, 0, trimCol, 'nacre');
    /* Plush murex-dyed mattress & linen bolster */
    F.pillow(0.06, 0.505, 0.03, 1.72, 0.08, 0.72, 0, clothCol, 'cloth', { side: 0.45, puff: 0.35 });
    F.bolster(-0.72, 0.59, 0.03, 0.64, 0.082, Math.PI / 2, F.col('clothLinen'), 'cloth');
    /* Curved head-end fulcrum volute (-x) */
    for (const sz of [-0.34, 0.34]) {
      hykFurnStalk(F, [-0.88, 0.46, sz], [-0.96, 0.82, sz], 0.045, 0.032, woodDark, 'shell', { bow: -0.06, dir: [1, 0, 0], noA: true, n: 6 });
    }
    F.cyl(-0.96, 0.82, 0, 0.038, 0.04, 0, brz, 'bronze');
    F.rod(-0.96, 0.82, -0.36, -0.96, 0.82, 0.36, 0.030, trimCol, 'nacre');
    /* GILL-SAFE SPLIT BACKREST: twin scalloped nacre-and-olive wings leaving a 0.52 m open lateral rib-gill channel */
    for (const wx of [-0.52, 0.52]) {
      for (const dx of [-0.18, 0.18]) {
        F.beam(wx + dx, 0.46, -0.37, wx + dx, 0.84, -0.40, 0.045, 0.04, woodDark, 'wood');
      }
      F.box(wx, 0.78, -0.40, 0.42, 0.09, 0.035, 0, trimCol, 'nacre');
      F.pillow(wx, 0.66, -0.36, 0.36, 0.12, 0.06, 0, F.col('clothLinen'), 'cloth', { side: 0.4, puff: 0.3 });
    }
    /* Humid gill-misting abalone bowl & wet sea-sponge mounted on rear-head bronze arm */
    F.beam(-0.88, 0.46, -0.35, -0.92, 0.62, -0.42, 0.035, 0.035, brz, 'bronze');
    hykFurnDish(F, -0.92, -0.42, 0.11, 0.68, trimCol, 'nacre', { y0: 0.61, nu: 18, nv: 8, lip: 0.010, fill: F.col('lensTeal') });
    F.cyl(-0.92, 0.675, -0.42, 0.088, 0.016, 0, F.col('lensTeal'), 'glass');
    F.ell(-0.90, 0.695, -0.41, 0.038, 0.024, 0.032, 0, F.col('clothGoldSun'), 'cloth');
  }
});

/* 16. Archon's Gill-Safe Court Nacre Throne */
FURN({
  key: 'hykkousoi_court_nacre_throne',
  name: 'Archon court nacre throne',
  culture: 'hykkousoi', tier: 'court', type: 'chair', role: 'throne', setting: 'indoor',
  rooms: ['audience', 'court', 'hall', 'shrine'],
  anchor: 'floor', clearance: { front: 0.8, back: 0.25, left: 0.35, right: 0.35 },
  materials: ['stone', 'bronze', 'nacre', 'bone', 'cloth', 'glass'],
  w: 1.06, d: 0.92, h: 1.56, variants: 2,
  variantNames: ['archon-nacre-scallop', 'amphitriton-bay-purple'],
  build: function (F) {
    const v = F.variant % 2;
    const marble = F.col('marbleWhite'), brz = F.col('bronze'), gold = F.col('gold');
    const nacre = F.col(v === 0 ? 'nacre' : 'abaloneTeal');
    const cushion = F.col(v === 0 ? 'bayPurple' : 'arilBlue');
    /* Stepped karst marble dais & bronze wave plinth */
    F.box(0, 0, 0, 1.02, 0.11, 0.88, 0, marble, 'stone');
    F.box(0, 0.11, 0, 0.90, 0.04, 0.76, 0, brz, 'bronze');
    /* Four bronze dolphin-scroll legs supporting marble seat */
    for (const sx of [-0.36, 0.36]) {
      for (const sz of [-0.28, 0.28]) {
        hykFurnStalk(F, [sx, 0.15, sz], [sx * 0.96, 0.49, sz * 0.96], 0.046, 0.036, F.col('boneIvory'), 'bone', { bow: 0.035, dir: [sx > 0 ? 1 : -1, 0, 0], noA: true, n: 6 });
        F.cyl(sx, 0.15, sz, 0.052, 0.04, 0, brz, 'bronze');
      }
      /* Curved bone-and-bronze armrests ending in humid gill-misting abalone cups at rear shoulders */
      F.beam(sx, 0.52, 0.24, sx, 0.72, 0.24, 0.045, 0.045, brz, 'bronze');
      F.beam(sx, 0.52, -0.22, sx, 0.74, -0.24, 0.045, 0.045, brz, 'bronze');
      F.rod(sx, 0.72, 0.25, sx, 0.74, -0.24, 0.026, nacre, 'nacre');
      hykFurnDish(F, sx, -0.24, 0.075, 0.79, nacre, 'nacre', { y0: 0.74, nu: 16, nv: 6, lip: 0.008 });
      F.cyl(sx, 0.785, -0.24, 0.056, 0.012, 0, F.col('lensTeal'), 'glass');
    }
    F.box(0, 0.48, 0.02, 0.82, 0.055, 0.66, 0, marble, 'stone');
    F.pillow(0, 0.565, 0.03, 0.68, 0.06, 0.54, 0, cushion, 'cloth', { side: 0.45, puff: 0.35 });
    /* GILL-SAFE OPEN LATERAL BACKREST: narrow central spinal column (w = 0.16 m) leaving both lateral rib-gill zones wide open! */
    F.box(0, 0.53, -0.27, 0.16, 0.60, 0.06, 0, marble, 'stone');
    F.box(0, 0.58, -0.238, 0.11, 0.50, 0.018, 0, nacre, 'nacre');
    /* Giant 7-rib grown tridacna-nacre scallop fan crest above shoulders (y = 1.10..1.54) */
    F.cyl(0, 1.10, -0.27, 0.09, 0.06, Math.PI / 2, gold, 'bronze');
    for (let k = -3; k <= 3; k++) {
      const ang = k * 0.22;
      const tx = Math.sin(ang) * 0.42;
      const ty = 1.12 + Math.cos(ang) * 0.41;
      hykFurnStalk(F, [0, 1.12, -0.27], [tx, ty, -0.30], 0.036, 0.022, nacre, 'nacre', { bow: 0.02, dir: [0, 0, -1], noA: true, n: 5 });
    }
    F.ball(0, 1.13, -0.23, 0.042, gold, 'bronze');
  }
});

/* 17. Drowned-Genelab Bioluminescent Culture-Vial Vitrine (ZERO ELECTRICITY!) */
FURN({
  key: 'hykkousoi_genelab_vial_vitrine',
  name: 'Drowned-genelab culture-vial vitrine',
  culture: 'hykkousoi', tier: 'court', type: 'shelf', setting: 'indoor',
  rooms: ['study', 'library', 'workshop', 'hall', 'shop'],
  anchor: 'wall', clearance: { front: 0.75 },
  materials: ['timber', 'stone', 'bronze', 'nacre', 'glass', 'emissive', 'plaster'],
  w: 1.44, d: 0.52, h: 1.96, variants: 2,
  variantNames: ['biolume-culture-vials', 'coral-graft-ampullae'],
  build: function (F) {
    const v = F.variant % 2;
    const marble = F.col('marbleWhite'), wood = F.col('timberOlive'), woodDark = F.col('timberOliveDark');
    const brz = F.col('bronze'), nacre = F.col('nacre'), lens = F.col('lensTeal');
    /* Karst marble & olive-wood base cupboard (y = 0..0.64, back flush to z = -0.26) */
    F.box(0, 0, 0, 1.42, 0.10, 0.50, 0, marble, 'stone');
    F.box(0, 0.10, -0.01, 1.36, 0.52, 0.48, 0, woodDark, 'wood');
    F.box(0, 0.62, 0, 1.44, 0.05, 0.52, 0, marble, 'stone');
    /* Twin cupboard doors bearing Hykkousik Greek biological glyph tablets (0% English!) */
    const paintFn = hykFurnPaintMosaic(
      F.css(F.col('marbleWhite')), F.css(brz),
      F.css(F.col(v === 0 ? 'arilBlue' : 'bayPurple')), F.css(F.col('tealSea')), v * 3
    );
    for (const sx of [-0.33, 0.33]) {
      F.box(sx, 0.15, 0.232, 0.58, 0.42, 0.022, 0, wood, 'wood');
      F.decal(sx, 0.18, 0.246, 0.50, 0.36, 0, 'hyk-vitrine-glyphs-' + v + '-' + (sx < 0 ? 'L' : 'R'), paintFn, 'plaster');
    }
    /* Upper bronze-mullioned sea-glass vitrine (y = 0.67..1.76) */
    F.box(0, 0.67, -0.24, 1.36, 1.09, 0.03, 0, woodDark, 'wood');
    for (const sx of [-0.66, 0, 0.66]) {
      F.box(sx, 0.67, 0.22, 0.045, 1.09, 0.045, 0, brz, 'bronze');
    }
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0.67, -0.22, 0.045, 1.09, 0.045, 0, brz, 'bronze');
      F.box(sx, 0.69, 0, 0.016, 1.04, 0.42, 0, lens, 'glass');
    }
    F.box(0, 0.69, 0.22, 1.30, 1.04, 0.016, 0, lens, 'glass');
    /* Two nacre shelves lit by grown bioluminescent pearls + stoppered culture vials */
    for (let si = 0; si < 2; si++) {
      const sy = 1.02 + si * 0.36;
      F.box(0, sy, -0.01, 1.30, 0.028, 0.42, 0, nacre, 'nacre');
      hykFurnLight(F, -0.34, sy + 0.24, -0.14, { cool: true, r: 0.042 });
      hykFurnLight(F, 0.34, sy + 0.24, -0.14, { cool: true, r: 0.042 });
      for (let vi = 0; vi < 6; vi++) {
        const vx = -0.50 + vi * 0.20;
        const vh = 0.14 + ((vi + si) % 3) * 0.03;
        F.cyl(vx, sy + 0.028, 0.02, 0.032, vh, 0, lens, 'glass');
        F.cyl(vx, sy + 0.034, 0.02, 0.022, vh * 0.65, 0, F.col(v === 0 ? 'seaGreen' : 'coralPink'), 'glass');
        F.cyl(vx, sy + 0.028 + vh, 0.02, 0.024, 0.025, 0, nacre, 'nacre');
      }
    }
    /* Crown cornice & central nacre scallop pediment (y = 1.76..1.96) */
    F.box(0, 1.76, 0, 1.44, 0.06, 0.52, 0, marble, 'stone');
    F.dome(0, 1.82, 0.02, 0.22, 0.13, 0, nacre, 'nacre');
    F.ball(0, 1.94, 0.02, 0.025, brz, 'bronze');
  }
});

/* 18. Kallipolis Simmering Murex & Aril-Blue Dye Vat */
FURN({
  key: 'hykkousoi_murex_dye_vat',
  name: 'Kallipolis murex dye vat',
  culture: 'hykkousoi', tier: 'common', type: 'workstation', role: 'vat', job: 'dyeing', setting: 'both',
  rooms: ['workshop', 'store', 'kitchen'],
  anchor: 'floor', clearance: { front: 0.75, left: 0.4, right: 0.4 },
  materials: ['stone', 'bronze', 'bone', 'cloth', 'emissive', 'timber'],
  w: 1.24, d: 1.24, h: 1.06, variants: 2,
  variantNames: ['bay-purple-murex', 'aril-blue-indigo'],
  build: function (F) {
    const v = F.variant % 2;
    const stone = F.col('marbleWhite'), brz = F.col('bronze'), wood = F.col('timberOlive');
    const dyeCol = F.col(v === 0 ? 'bayPurple' : 'arilBlue');
    /* Circular karst-limestone furnace drum & glowing coal stoke-mouth */
    F.lathe(0, 0, 0, [[0.54, 0], [0.56, 0.08], [0.52, 0.48], [0.56, 0.54], [0.44, 0.56]], 0, stone, 'stone', { nu: 24 });
    F.box(0, 0.02, 0.48, 0.26, 0.24, 0.12, 0, F.col('crustBlack'), 'stone');
    F.ball(0, 0.12, 0.49, 0.075, F.col('ember'), 'glow');
    /* Cast-bronze cauldron rim & brimming murex / aril-blue dye liquor */
    F.lathe(0, 0.52, 0, [[0.44, 0], [0.53, 0.18], [0.50, 0.24], [0.43, 0.25]], 0, brz, 'bronze', { nu: 24 });
    F.cyl(0, 0.71, 0, 0.44, 0.04, 0, dyeCol, 'cloth');
    /* Bronze wringing rail upright & draped freshly-dyed sea-linen skein + bone stirring paddle */
    for (const sx of [-0.46, 0.46]) {
      F.cyl(sx, 0.74, -0.10, 0.024, 0.30, 0, brz, 'bronze');
    }
    F.rod(-0.48, 1.02, -0.10, 0.48, 1.02, -0.10, 0.020, wood, 'wood');
    F.box(0.14, 0.76, -0.10, 0.32, 0.28, 0.06, 0, dyeCol, 'cloth');
    F.beam(-0.26, 0.72, 0.06, -0.38, 1.04, 0.26, 0.032, 0.024, wood, 'wood');
    /* Crushed murex-shell dish beside furnace foot */
    hykFurnDish(F, 0.42, 0.36, 0.16, 0.20, F.col('shellWarm'), 'shell', { y0: 0, nu: 16, nv: 8, lip: 0.012 });
    F.dome(0.42, 0.18, 0.36, 0.12, 0.07, 0, F.col('coralPink'), 'shell');
  }
});

/* 19. Iridescent Abalone & Bronze Tripod Gill-Misting Wash Stand */
FURN({
  key: 'hykkousoi_abalone_wash_stand',
  name: 'Abalone tripod wash stand',
  culture: 'hykkousoi', tier: 'common', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom', 'hall', 'antechamber', 'shrine'],
  anchor: 'floor', clearance: { front: 0.6 },
  materials: ['bronze', 'nacre', 'bone', 'glass', 'cloth', 'stone'],
  w: 0.76, d: 0.76, h: 0.94, variants: 2,
  variantNames: ['iridescent-abalone', 'pearl-nacre-shell'],
  build: function (F) {
    const v = F.variant % 2;
    const brz = F.col('bronze'), shell = F.col(v === 0 ? 'abaloneTeal' : 'nacre');
    /* Three curved Greek bronze tripod legs joined by lower shelf ring at y = 0.24 & waist ring at y = 0.56 */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.52;
      const c = Math.cos(a), s = Math.sin(a);
      F.cyl(c * 0.32, 0, s * 0.32, 0.042, 0.035, 0, brz, 'bronze');
      F.tube([[c * 0.32, 0.03, s * 0.32], [c * 0.20, 0.44, s * 0.20], [c * 0.28, 0.78, s * 0.28]], 0.020, brz, 'bronze', { seg: 8 });
    }
    hykFurnRing(F, 0, 0.24, 0, 0.24, 0.015, brz, 'nacre', { n: 22 });
    F.cyl(0, 0.23, 0, 0.22, 0.022, 0, F.col('shellCream'), 'shell');
    hykFurnJar(F, -0.05, 0.25, 0.02, 0.085, 0.24, F.col('shellWarm'), shell, { fl: 8 });
    F.ell(0.08, 0.29, -0.04, 0.055, 0.038, 0.048, 0, F.col('clothGoldSun'), 'cloth');
    /* Wide fluted abalone / nacre washbasin (y = 0.72..0.90) brimming with clear water & side sea-linen towel */
    hykFurnDish(F, 0, 0, 0.34, 0.88, shell, 'nacre', {
      y0: 0.72, nu: 32, nv: 12, flute: { n: 12, amp: 0.045, sharp: 1.6 }, lip: 0.018, fill: F.col('tealSea')
    });
    F.cyl(0, 0.875, 0, 0.29, 0.016, 0, F.col('lensTeal'), 'glass');
    F.box(0.32, 0.56, 0, 0.05, 0.24, 0.18, 0, F.col('clothLinen'), 'cloth');
  }
});

/* 20. Fluted Amphitriton Bronze Tripod Brazier */
FURN({
  key: 'hykkousoi_bronze_tripod_brazier',
  name: 'Amphitriton bronze tripod brazier',
  culture: 'hykkousoi', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['hall', 'shrine', 'tavern', 'bedroom', 'audience', 'study'],
  anchor: 'floor', clearance: { front: 0.6 },
  materials: ['bronze', 'stone', 'emissive', 'nacre'],
  w: 0.86, d: 0.86, h: 0.90, variants: 2,
  variantNames: ['burnished-amphitriton-bronze', 'verdigris-sea-patina'],
  build: function (F) {
    const v = F.variant % 2;
    const brz = F.col(v === 0 ? 'bronze' : 'seaGreen');
    const gold = F.col('gold'), ash = F.col('crustBlack');
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.35;
      const c = Math.cos(a), s = Math.sin(a);
      F.cyl(c * 0.36, 0, s * 0.36, 0.048, 0.04, 0, brz, 'bronze');
      F.tube([[c * 0.36, 0.035, s * 0.36], [c * 0.23, 0.34, s * 0.23], [c * 0.33, 0.72, s * 0.33]], 0.024, brz, 'bronze', { seg: 8 });
      F.rod(0, 0.24, 0, c * 0.26, 0.24, s * 0.26, 0.016, brz, 'bronze');
    }
    F.cyl(0, 0.22, 0, 0.065, 0.04, 0, F.col('nacre'), 'nacre');
    /* Gadrooned bronze fire-bowl, charcoal bed & glowing coals */
    F.lathe(0, 0.56, 0, [[0.14, 0], [0.34, 0.08], [0.40, 0.20], [0.36, 0.23], [0.0, 0.14]], 0, brz, 'bronze', {
      nu: 28, flute: { n: 16, amp: 0.04, sharp: 1.5 }
    });
    F.cyl(0, 0.72, 0, 0.33, 0.04, 0, ash, 'stone');
    F.dome(0, 0.75, 0, 0.24, 0.09, 0, F.col('ember'), 'glow');
    for (let i = 0; i < 3; i++) {
      const ca = (i / 3) * F.TAU + 0.4;
      F.ball(Math.cos(ca) * 0.11, 0.83, Math.sin(ca) * 0.11, 0.038, gold, 'glow');
    }
  }
});

/* 21. Carved Olive-Wood & Pointed Sea-Wine Amphora Stand */
FURN({
  key: 'hykkousoi_olive_amphora_stand',
  name: 'Olive-wood sea-wine amphora stand',
  culture: 'hykkousoi', tier: 'common', type: 'storage', role: 'store', setting: 'indoor',
  rooms: ['kitchen', 'store', 'hall', 'tavern', 'bedroom', 'shop'],
  anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'bronze', 'terracotta', 'nacre', 'rope'],
  w: 1.18, d: 0.64, h: 1.06, variants: 2,
  variantNames: ['resinated-sea-wine', 'trigon-olive-oil'],
  build: function (F) {
    const v = F.variant % 2;
    const wood = F.col('timberOlive'), woodDark = F.col('timberOliveDark'), brz = F.col('bronze');
    const clay = F.col(v === 0 ? 'coralPink' : 'shellWarmDeep');
    const neckCol = F.col(v === 0 ? 'bayPurple' : 'arilBlue');
    /* Four olive-wood corner posts, lower toe-socket rail (y = 0.10) & upper collar grid (y = 0.54) */
    for (const sx of [-0.50, 0.50]) {
      for (const sz of [-0.22, 0.22]) {
        F.cyl(sx, 0, sz, 0.042, 0.04, 0, brz, 'bronze');
        F.cyl(sx, 0.04, sz, 0.034, 0.56, 0, woodDark, 'wood');
      }
      F.box(sx, 0.54, 0, 0.06, 0.055, 0.50, 0, wood, 'wood');
    }
    F.box(0, 0.10, 0, 1.06, 0.05, 0.36, 0, woodDark, 'wood');
    for (const sz of [-0.22, 0.22]) {
      F.box(0, 0.54, sz, 1.08, 0.055, 0.055, 0, wood, 'wood');
    }
    /* Three pointed-toe Greek amphorae seated in the rack with twin handles, rope collars & nacre wax seals */
    for (const ax of [-0.33, 0, 0.33]) {
      F.lathe(ax, 0.13, 0, [
        [0.022, 0], [0.085, 0.14], [0.145, 0.38], [0.138, 0.54],
        [0.055, 0.68], [0.048, 0.80], [0.068, 0.86], [0.0, 0.86]
      ], 0, clay, 'terracotta', { nu: 18 });
      F.cyl(ax, 0.85, 0, 0.054, 0.05, 0, neckCol, 'terracotta');
      F.cyl(ax, 0.77, 0, 0.058, 0.032, 0, F.col('ropeFlax'), 'rope');
      F.dome(ax, 0.99, 0, 0.046, 0.045, 0, F.col('nacre'), 'nacre');
      for (const hs of [-1, 1]) {
        F.tube([
          [ax + hs * 0.11, 0.68, 0],
          [ax + hs * 0.14, 0.82, 0],
          [ax + hs * 0.055, 0.90, 0]
        ], 0.015, clay, 'terracotta', { seg: 6 });
      }
    }
  }
});

/* 22. Nephtos Bronze-Bound Trireme Oar & Boarding-Drepane Rack */
FURN({
  key: 'hykkousoi_trireme_oar_rack',
  name: 'Nephtos trireme oar rack',
  culture: 'hykkousoi', tier: 'common', type: 'rack', setting: 'both',
  rooms: ['armoury', 'barracks', 'guard', 'hall', 'store', 'workshop'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bronze', 'nacre', 'rope'],
  w: 1.72, d: 0.48, h: 2.04, variants: 2,
  variantNames: ['nephtos-bronze-oars', 'boarding-drepane-and-oars'],
  build: function (F) {
    const v = F.variant % 2;
    const wood = F.col('timberOlive'), woodDark = F.col('timberOliveDark'), brz = F.col('bronze');
    /* Grounded sill feet, rear uprights (z = -0.18, flush within d/2 = 0.24), butt trough & notched crossbars */
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0, 0, 0.10, 0.07, 0.44, 0, woodDark, 'wood');
      F.box(sx, 0.07, -0.18, 0.08, 1.84, 0.08, 0, woodDark, 'wood');
      F.dome(sx, 1.91, -0.18, 0.05, 0.05, 0, F.col('nacre'), 'nacre');
    }
    F.box(0, 0.06, -0.02, 1.56, 0.06, 0.24, 0, wood, 'wood');
    F.box(0, 1.06, -0.16, 1.60, 0.07, 0.07, 0, wood, 'wood');
    F.box(0, 1.80, -0.16, 1.64, 0.08, 0.08, 0, wood, 'wood');
    /* Four upright tapered olive-wood trireme oars shod in naval bronze */
    for (let i = 0; i < 4; i++) {
      const ox = -0.51 + i * 0.34;
      F.cyl(ox, 0.12, -0.02, 0.032, 0.10, 0, brz, 'bronze');
      F.cyl(ox, 0.22, -0.02, 0.024, 1.18, 0, wood, 'wood');
      F.cyl(ox, 1.04, -0.02, 0.030, 0.06, 0, F.col('ropeFlax'), 'rope');
      F.box(ox, 1.38, -0.02, 0.13, 0.60, 0.024, 0, wood, 'wood');
      F.box(ox, 1.88, -0.02, 0.136, 0.12, 0.028, 0, brz, 'bronze');
    }
    /* Variant 1 adds a racked bronze Hykkousoi boarding drepane sickle-polearm across the front pegs */
    if (v === 1) {
      for (const sx of [-0.46, 0.46]) {
        F.beam(sx, 1.09, -0.13, sx, 1.11, 0.12, 0.035, 0.035, brz, 'bronze');
      }
      F.rod(-0.66, 1.13, 0.09, 0.56, 1.15, 0.09, 0.020, woodDark, 'wood');
      F.tube([[0.54, 1.15, 0.09], [0.70, 1.22, 0.10], [0.64, 1.36, 0.10], [0.48, 1.32, 0.10]], 0.018, brz, 'bronze', { seg: 6 });
    }
  }
});

/* 23. Spiraled Nautilus-Shell & Bioluminescent Pearl Chandelier (ZERO ELECTRICITY, anchor: 'ceiling') */
FURN({
  key: 'hykkousoi_nautilus_chandelier',
  name: 'Nautilus bioluminescent chandelier',
  culture: 'hykkousoi', tier: 'court', type: 'lamp', setting: 'indoor',
  rooms: ['hall', 'audience', 'tavern', 'library', 'shrine', 'study'],
  anchor: 'ceiling', clearance: {},
  materials: ['bronze', 'nacre', 'bone', 'emissive', 'glass'],
  w: 1.12, d: 1.12, h: 0.88, variants: 2,
  variantNames: ['six-nautilus-biolume', 'imperial-abalone-crown'],
  build: function (F) {
    const v = F.variant % 2;
    const brz = F.col('bronze'), shell = F.col(v === 0 ? 'nacre' : 'abaloneTeal');
    /* Ceiling canopy rose at top y = 0.80..0.88 + central drop rod & 3 suspension chains */
    F.lathe(0, 0.78, 0, [[0.04, 0], [0.12, 0.06], [0.16, 0.10], [0.0, 0.10]], 0, brz, 'bronze', { nu: 20 });
    F.cyl(0, 0.22, 0, 0.022, 0.58, 0, brz, 'bronze');
    /* Central pendant nacre finial reaching y = 0.02 */
    F.lathe(0, 0.02, 0, [[0.0, 0], [0.065, 0.10], [0.085, 0.18], [0.03, 0.22]], 0, shell, 'nacre', { nu: 18 });
    hykFurnLight(F, 0, 0.26, 0, { cool: true, r: 0.065 });
    /* Main bronze wave-ring at y = 0.34 (R = 0.40) suspended by 3 diagonal rods */
    hykFurnRing(F, 0, 0.34, 0, 0.40, 0.020, brz, 'nacre', { n: 32, wave: 0.015, waveN: 6 });
    for (let c = 0; c < 3; c++) {
      const ca = (c / 3) * F.TAU;
      F.rod(Math.cos(ca) * 0.11, 0.80, Math.sin(ca) * 0.11, Math.cos(ca) * 0.39, 0.35, Math.sin(ca) * 0.39, 0.010, brz, 'bronze');
    }
    /* Six chambered nautilus shell cups around the ring, each cradling a bioluminescent pearl */
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU;
      const nx = Math.cos(a) * 0.42, nz = Math.sin(a) * 0.42;
      hykFurnBody(F, nx, nz, [[0.02, 0.26], [0.095, 0.31], [0.115, 0.38], [0.085, 0.42], [0, 0.36]], shell, 'nacre', {
        nu: 16, nv: 8, lobes: { n: 1, amp: 0.18, ph: a }
      });
      hykFurnLight(F, nx, 0.41, nz, { cool: true, r: 0.045 });
      F.dome(nx, 0.40, nz, 0.068, 0.055, 0, F.col('lensTeal'), 'glass');
    }
  }
});

/* 24. Three-Leaf Greek Wave-Meander & Hykkousik Mosaic Folding Screen (0% English!) */
FURN({
  key: 'hykkousoi_meander_mosaic_screen',
  name: 'Wave-meander and nacre mosaic screen',
  culture: 'hykkousoi', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['bedroom', 'hall', 'audience', 'study', 'antechamber', 'bath'],
  anchor: 'floor', clearance: {},
  materials: ['timber', 'bronze', 'nacre', 'plaster'],
  w: 1.68, d: 0.32, h: 1.82, variants: 2,
  variantNames: ['aril-blue-meander', 'bay-purple-amphitriton'],
  build: function (F) {
    const v = F.variant % 2;
    const wood = F.col('timberOlive'), woodDark = F.col('timberOliveDark'), brz = F.col('bronze');
    const nacre = F.col('nacre');
    const primaryCol = F.col(v === 0 ? 'arilBlue' : 'bayPurple');
    const leaves = [
      { cx: -0.53, cz: 0.04, ry: 0.16, tag: 'L' },
      { cx: 0.0, cz: -0.04, ry: -0.16, tag: 'C' },
      { cx: 0.53, cz: 0.04, ry: 0.16, tag: 'R' }
    ];
    for (let li = 0; li < leaves.length; li++) {
      const Lf = leaves[li];
      const paintLeaf = hykFurnPaintMosaic(
        F.css(F.col('marbleWhite')), F.css(brz),
        F.css(primaryCol), F.css(F.col('tealSea')), li * 2 + v
      );
      /* Bronze shoe-feet grounded at y = 0 + olive-wood leaf frame */
      for (const s of [-0.23, 0.23]) {
        const fx = Lf.cx + Math.cos(Lf.ry) * s;
        const fz = Lf.cz - Math.sin(Lf.ry) * s;
        F.box(fx, 0, fz, 0.06, 0.06, 0.14, Lf.ry, brz, 'bronze');
        F.box(fx, 0.06, fz, 0.05, 1.68, 0.045, Lf.ry, woodDark, 'wood');
        F.dome(fx, 1.74, fz, 0.032, 0.06, Lf.ry, nacre, 'nacre');
      }
      for (const ryBar of [0.10, 0.72, 1.40, 1.70]) {
        F.box(Lf.cx, ryBar, Lf.cz, 0.50, 0.045, 0.045, Lf.ry, wood, 'wood');
      }
      /* Lower murex-and-shell dado panel + middle Hykkousik Greek script mosaic decal (front & back) */
      F.box(Lf.cx, 0.145, Lf.cz, 0.42, 0.575, 0.022, Lf.ry, primaryCol, 'nacre');
      const nx = Math.sin(Lf.ry) * 0.015, nz = Math.cos(Lf.ry) * 0.015;
      F.decal(Lf.cx + nx, 0.765, Lf.cz + nz, 0.42, 0.635, Lf.ry, 'hyk-screen-mosaic-' + v + '-' + Lf.tag, paintLeaf, 'plaster');
      F.decal(Lf.cx - nx, 0.765, Lf.cz - nz, 0.42, 0.635, Lf.ry + Math.PI, 'hyk-screen-mosaic-' + v + '-' + Lf.tag, paintLeaf, 'plaster');
      /* Upper pierced nacre lattice spindles (y = 1.44..1.70) */
      for (const sx of [-0.14, 0, 0.14]) {
        const px = Lf.cx + Math.cos(Lf.ry) * sx;
        const pz = Lf.cz - Math.sin(Lf.ry) * sx;
        F.cyl(px, 1.445, pz, 0.016, 0.255, 0, nacre, 'nacre');
      }
    }
  }
});
