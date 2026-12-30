/* ==================== kits/yuni extra 59t: the sites' own pieces (ASSETs on the Yuni engine) ====================
   The pieces Ranger HQ and Lasso need that the kit had not drawn (59s YSITES.DIMS has their footprints): the fort's banco wall,
   a compound's low wall and gate, a domed cistern, the bounty
   board, a Stalker pneumatic gun on its mount (the gate guns, LORE.md 6.11), the salvage yard, the shared well, a trough, the
   Geomancers' drum store and their eye-stone. The buildings people live and work in (the Rangers' hall, barracks, store and the
   rest) and the watch towers, the fort gate and the hired hands' huts have rooms, so they are 59v's, drawn round 59u's cells. Front is +z (the outside, for a wall); every opening a door, a pane or the room
   card (no voids: kits/yuni/README.md "Openings"). Only build.py --sites loads it. */
reseed(590701);
(function(){
  function ga(F,i){ return ADOBEC[(F.variant+i)%ADOBEC.length]; }
  /* a Stalker pneumatic gun on a pivot mount (st_harpooner salvage): a post, a yoke, the long barrel with its air bottle */
  var gateGun = globalThis.ysGateGun = function(F, x, y, z, yaw){
    var c=Math.cos(yaw), s=Math.sin(yaw), L=2.4;
    F.cyl(x, y, z, 0.28, 0.9, 0, TARNC[1], 'metal');
    F.box(x, y+0.9, z, 0.9, 0.25, 0.9, yaw, TARNC[0], 'metal');
    F.beam(x-s*0.9, y+1.35, z-c*0.9, x+s*L, y+1.55, z+c*L, 0.24, 0.24, PAL.paintBlack[1], 'metal');
    F.cyl(x-s*0.5, y+1.05, z-c*0.5, 0.2, 0.55, 0, BRASSC[0], 'metal');
    F.box(x-s*0.95, y+1.2, z-c*0.95, 0.7, 0.4, 0.5, yaw, PAL.paintYellow[0], 'metal');
  }
  var merlons = globalThis.ysMerlons = function(F, W, D, y, t, col){   /* a crenellated parapet round a W x D top */
    var n=Math.max(2, Math.round(W/1.6));
    for(var i=0;i<n;i++){ var x=-W/2+W*(i+0.5)/n; F.box(x, y, D/2-t/2, W/n*0.55, 0.9, t, 0, col, 'adobe'); F.box(x, y, -D/2+t/2, W/n*0.55, 0.9, t, 0, col, 'adobe'); }
    var m=Math.max(2, Math.round(D/1.6));
    for(var j=1;j<m-1;j++){ var z=-D/2+D*(j+0.5)/m; F.box(W/2-t/2, y, z, t, 0.9, D/m*0.55, 0, col, 'adobe'); F.box(-W/2+t/2, y, z, t, 0.9, D/m*0.55, 0, col, 'adobe'); }
  }

  ASSET({ key:'site_wall', name:'Fort wall (banco, crenellated)', family:'prop', districts:[], wealth:[0,1], w:12, d:3, h:7.5, variants:1,
    build:function(F){ var c=ga(F,0);
      F.fr8(0,0,0, 12,6.4,2.8, 0, c, 'adobe');
      F.box(0,0,0, 12.04,0.8,2.9, 0, PAL.adobeDark[0], 'adobe');
      F.box(0,6.3,0, 12,0.25,2.2, 0, shade(c,-0.08), 'adobe');
      for(var i=0;i<5;i++) F.box(-4.8+i*2.4, 6.5, 0.95, 1.3, 0.95, 0.5, 0, c, 'adobe');
      for(var t=0;t<4;t++) F.toron(-4.5+t*3, 4.6, 1.15, 0,1, 0.8); } });

  ASSET({ key:'site_wall_low', name:'Compound wall (banco)', family:'prop', districts:[], wealth:[0,1], w:10, d:1.6, h:3.6, variants:1,
    build:function(F){ var c=ga(F,1);
      F.fr8(0,0,0, 10,3.0,1.4, 0, c, 'adobe');
      F.box(0,2.95,0, 10,0.18,1.0, 0, shade(c,0.06), 'plaster');
      [-4.6,0,4.6].forEach(function(x){ F.fr5(x,0,0.55, 0.7,3.5,0.7, 0, c, 'adobe'); F.cone(x,3.45,0.55, 0.2,0.5, 0, c, 'adobe'); }); } });

  ASSET({ key:'site_compound_gate', name:'Compound gate', family:'prop', districts:[], wealth:[0,1], w:8, d:4, h:6.5, variants:1,
    build:function(F){ var c=ga(F,1);
      [-2.7, 2.7].forEach(function(x){ F.fr5(x,0,0, 2.4,5.0,3.4, 0, c, 'adobe'); F.cone(x,4.95,0, 0.5,1.4, 0, c, 'adobe'); });
      F.box(0,3.5,0, 3.2,1.4,3.0, 0, c, 'adobe');
      F.archband('adobe', 0,0,1.55, 0, 3.0,3.5, 0.35, 0.25, shade(c,-0.12));
      F.door(0, 1.52, 0,1, 2.6, 3.3, PLANKC[0], 0, { style:'double' });
      F.lantern(1.9, 2.8, 1.9, 0.7, 10, 0); } });

  ASSET({ key:'site_cistern', name:'Domed cistern', family:'prop', districts:[], wealth:[0,1], w:10, d:10, h:5.5, variants:1,
    build:function(F){ var c=ga(F,2);
      F.cyl(0,0,0, 4.6,2.5, 0, c, 'adobe'); F.dome(0,2.45,0, 4.6,2.9, 0, shade(c,0.06), 'plaster');
      F.box(0,0,4.4, 2.2,2.6,1.4, 0, c, 'adobe'); F.door(0, 5.12, 0,1, 1.0, 1.9, PLANKC[3]);
      F.box(3.6,0,3.6, 1.6,0.6,0.9, Math.PI/4, STONEC[1], 'adobe'); F.box(3.6,0.55,3.6, 1.3,0.06,0.6, Math.PI/4, 0x3e6a7a, 'glass');
      F.cyl(3.0,1.0,3.0, 0.08,0.9, 0, BRASSC[0], 'metal'); } });

  ASSET({ key:'site_bounty_board', name:"The Rangers' bounty board", family:'prop', districts:[], wealth:[0,1], w:3.5, d:1.2, h:3.2, variants:1,
    build:function(F){
      [-1.5,1.5].forEach(function(x){ F.box(x,0,0, 0.18,2.9,0.18, 0, TIMBERC[1], 'timber'); });
      F.box(0,0.9,0.02, 3.1,1.7,0.1, 0, PLANKC[1], 'plank');
      F.box(0,2.85,0, 3.5,0.12,1.1, 0, THATCHC[0], 'thatch');
      var bills=[[-1.0,2.1],[-0.2,2.15],[0.75,2.05],[-0.7,1.35],[0.35,1.4],[1.15,1.3]];
      bills.forEach(function(b,i){ F.box(b[0],b[1]-0.3,0.09, 0.55,0.62,0.02, 0, i===2 ? PAL.paintYellow[0] : WHITEC[i%4], 'plaster'); });
      F.box(0,1.25,0.11, 0.9,0.18,0.06, 0, PAL.paintBlack[0], 'metal');        /* a Stalker blade nailed up as the bounty's sign */
      F.lantern(1.5, 2.6, 0.4, 0.6, 8, 0); } });

  ASSET({ key:'site_gate_gun', name:'Gate gun (Stalker pneumatic gun)', family:'prop', districts:[], wealth:[0,1], w:2, d:2, h:3, variants:1,
    build:function(F){ gateGun(F, 0, 0, 0, 0); } });

  ASSET({ key:'site_salvage_yard', name:'Stalker salvage yard', family:'prop', districts:[], wealth:[0,1], w:18, d:14, h:5, variants:1,
    build:function(F){
      for(var i=0;i<=8;i++){ var x=-8.6+i*2.15; F.box(x,0,-6.6, 0.15,2.1,0.15, 0, TIMBERC[0], 'timber'); F.box(x,0,6.6, 0.15,2.1,0.15, 0, TIMBERC[0], 'timber'); }
      for(var j=1;j<7;j++){ var z=-6.6+j*1.9; F.box(-8.6,0,z, 0.15,2.1,0.15, 0, TIMBERC[0], 'timber'); F.box(8.6,0,z, 0.15,2.1,0.15, 0, TIMBERC[0], 'timber'); }
      F.box(0,1.6,-6.6, 17.2,0.12,0.1, 0, PLANKC[0], 'plank'); F.box(0,1.6,6.6, 17.2,0.12,0.1, 0, PLANKC[0], 'plank');
      F.box(-8.6,1.6,0, 0.1,0.12,13.2, 0, PLANKC[0], 'plank'); F.box(8.6,1.6,0, 0.1,0.12,13.2, 0, PLANKC[0], 'plank');
      /* the hulls: a Stalker's long carapace, split, and a second one whole on its side */
      F.edome(-3.5,0,-1.5, 1.6,1.3,3.6, 0.3, 0x4c5054, 'metal'); F.edome(-3.5,0.1,-1.5, 1.35,1.05,3.3, 0.3, PAL.paintBlack[0], 'metal');
      F.edome(3.0,0,-2.0, 1.4,1.6,3.0, -0.5, 0x5a5550, 'metal'); F.box(3.0,0.6,-0.4, 1.2,0.5,0.8, -0.5, RUSTC[0], 'rust');
      [[-5.5,3.5],[-4.2,4.4],[-2.6,3.8]].forEach(function(p,i){ F.beam(p[0],0.3,p[1], p[0]+1.8,0.5+0.2*i,p[1]-0.4, 0.2,0.2, PAL.paintBlack[1], 'metal'); });   /* harpoon barrels */
      [[2.5,3.6],[3.4,3.6],[4.3,3.6],[2.9,4.6],[3.8,4.6]].forEach(function(p){ F.cyl(p[0],0,p[1], 0.32,0.9, 0, BRASSC[1], 'metal'); });   /* power cells */
      F.box(5.5,0,-4.6, 2.2,0.9,1.0, 0, PLANKC[2], 'plank');                     /* the tally table */
      [[-7.6,-5.6],[7.6,-5.6],[-7.6,5.6],[7.6,5.6]].forEach(function(p){ F.box(p[0],0,p[1], 0.2,3.6,0.2, 0, TIMBERC[1], 'timber'); });
      F.box(0,3.6,0, 15.6,0.14,11.6, 0, 0x9c8a66, 'cloth');                      /* the sun-faded canvas shade over the yard */
      F.lantern(5.6, 2.4, -4.0, 0.7, 10, 0); } });

  ASSET({ key:'site_grove', name:'Oasis grove (palms and reeds)', family:'prop', districts:[], wealth:[0,1], w:12, d:12, h:11, variants:2,
    variantNames:['date palms', 'olives and palms'],
    build:function(F){
      var pts=[[-3.6,-2.8],[2.4,-3.8],[3.8,2.6],[-2.4,3.4],[0.3,0.2]];
      pts.forEach(function(q,i){ F.tree(q[0], q[1], (F.variant===1 && i%2) ? 'olive' : 'palm', 7+((i*37)%5)*0.8, 0); });
      for(var r=0;r<9;r++){ var a=r*0.7, R=4.6+((r*13)%3)*0.4; F.tree(Math.cos(a)*R, Math.sin(a)*R*0.9, 'shrub', 0.8+((r*7)%3)*0.25, 0); } } });

  ASSET({ key:'site_shared_well', name:'The shared well', family:'prop', districts:[], wealth:[0,1], w:10, d:10, h:5, variants:1,
    build:function(F){
      F.cyl(0,0,0, 4.6,0.25, 0, STONEC[2], 'adobe');                            /* the stone apron */
      F.cyl(0,0.2,0, 1.7,1.0, 0, ADOBEC[1], 'adobe'); F.cyl(0,1.18,0, 1.85,0.14, 0, STONEC[0], 'adobe');
      F.cyl(0,1.0,0, 1.25,0.08, 0, 0x2e5662, 'glass');                          /* the water, deep in the shaft */
      [-1.9,1.9].forEach(function(x){ F.box(x,0.2,0, 0.3,3.4,0.3, 0, TIMBERC[1], 'timber'); });
      F.beam(-2.1,3.5,0, 2.1,3.5,0, 0.22,0.22, TIMBERC[0], 'timber');
      F.disc(0,3.1,0, 1,0, 0.55, 0.12, TIMBERC[2], 'timber');                   /* the pulley wheel */
      F.cyl(0.4,1.25,0.4, 0.3,0.45, 0, PLANKC[2], 'plank');                     /* a bucket on the kerb */
      [-3.2,3.2].forEach(function(x){ F.box(x,0.2,2.6, 0.5,1.0,0.5, 0, STONEC[1], 'adobe'); });
      F.box(0,2.2,-2.8, 3.2,0.08,0.06, 0, PAL.paintYellow[0], 'cloth');        /* the Guild's yellow rag on one post's rope... */
      F.box(-1.95,2.6,0.2, 0.06,0.7,0.5, 0, 0x2f6aa0, 'cloth'); } });          /* ...and the Geomancers' blue on the other */

  ASSET({ key:'site_trough', name:'Stone trough', family:'prop', districts:[], wealth:[0,1], w:6, d:2, h:1.1, variants:1,
    build:function(F){ F.box(0,0,0, 5.8,0.9,1.6, 0, STONEC[1], 'adobe'); F.box(0,0.8,0, 5.4,0.06,1.2, 0, 0x3e6a7a, 'glass'); } });

  ASSET({ key:'site_drum_store', name:"The Geomancers' drum store", family:'prop', districts:[], wealth:[0,1], w:10, d:6, h:4.2, variants:1,
    build:function(F){
      [[-4.6,-2.6],[4.6,-2.6],[-4.6,2.6],[4.6,2.6]].forEach(function(p){ F.box(p[0],0,p[1], 0.2,3.6,0.2, 0, TIMBERC[0], 'timber'); });
      F.box(0,3.6,0, 9.8,0.15,5.8, 0.0, RUSTC[0], 'rust');                       /* a sheet-iron roof */
      var cols=[0x2f6aa0, RUSTC[1], 0x2f6aa0, PAL.paintBlack[1]];
      for(var i=0;i<6;i++) for(var j=0;j<3;j++) F.cyl(-3.5+i*1.4, 0, -1.6+j*1.5, 0.55, 1.6, 0, cols[(i+j)%4], 'metal');
      for(var k=0;k<4;k++) F.cyl(-2.8+k*1.5, 1.62, -0.85, 0.55, 1.6, 0, cols[(k+1)%4], 'metal');
      F.box(3.4,0,2.0, 1.8,0.8,0.8, 0, PLANKC[1], 'plank'); } });

  ASSET({ key:'site_ley_stone', name:"The Lasso eye-stone (the Geomancers' ley mark)", family:'prop', districts:[], wealth:[0,1], w:3, d:3, h:2.6, variants:1,
    build:function(F){
      F.cyl(0,0,0, 1.4,0.25, 0, STONEC[2], 'adobe');
      F.fr5(0,0.2,0, 1.4,2.3,0.8, 0, ROCKC[1], 'rock');
      [0.55,0.38,0.2].forEach(function(r,i){ F.disc(0,1.5,0.42+i*0.02, 0,1, r, 0.05, i===2 ? PAL.paintBlack[0] : (i ? 0x2f6aa0 : WHITEC[0]), 'plaster'); });
      F.box(0.9,0.25,0.9, 0.6,0.8,0.08, 0.6, BRASSC[0], 'metal'); } });          /* a brass gnomon for the ley compasses */

  /* ==== S2 and S3 (Travis, 2026-12-21: "do s2 and s3"; openworld/PLAN-YUNI-SITES.md 3.2, 3.3 and 5.1) ==== */
  /* Upsprings' spring head: the stone basin round the rising, its overflow lip and the two runnels setting off down the fan */
  ASSET({ key:'site_spring_head', name:'Upsprings spring head (stone basin and runnels)', family:'prop', districts:[], wealth:[0,1], w:16, d:10, h:2.2, variants:1,
    build:function(F){
      F.box(0,0,0, 11.0,0.9,6.4, 0, STONEC[1], 'adobe'); F.box(0,0.85,0, 10.0,0.06,5.4, 0, 0x3e6a7a, 'glass');   /* the basin and its water */
      F.box(0,0,-3.6, 12.6,1.6,0.8, 0, STONEC[2], 'adobe');                       /* the back wall against the rising */
      [-1, 1].forEach(function(sx){ F.box(sx*5.9,0,0, 0.8,1.2,6.4, 0, STONEC[2], 'adobe'); });
      F.box(0,0.6,3.4, 2.2,0.3,0.6, 0, STONEC[0], 'adobe');                       /* the overflow lip */
      [-3.4, 3.4].forEach(function(x){ F.box(x,0,4.4, 0.9,0.35,1.3, 0, STONEC[1], 'adobe'); F.box(x,0.3,4.4, 0.5,0.04,1.3, 0, 0x3e6a7a, 'glass'); });
      for(var i=0;i<6;i++) F.box(-5+i*2, 0.9, -3.0, 0.5,0.2,0.3, 0, BRASSC[i%2], 'metal');   /* the draw spouts */
      F.tree(-7.2, -3.2, 'shrub', 1.4, 0); F.tree(7.0, -2.8, 'shrub', 1.2, 0); } });

  /* a stall row: a ramada of numbered stalls, one beast a stall, the manger along the back */
  ASSET({ key:'site_stall_row', name:'Stall row (a stall a beast)', family:'prop', districts:[], wealth:[0,1], w:28, d:6, h:3.2, variants:1,
    build:function(F){ var n = 14, W = 27.4;
      for(var i=0;i<=n;i++){ var x = -W/2 + W*i/n; F.box(x,0,-2.6, 0.16,2.8,0.16, 0, TIMBERC[1], 'timber'); F.box(x,0,2.6, 0.16,2.6,0.16, 0, TIMBERC[1], 'timber');
        F.box(x,0,0, 0.08,1.3,5.0, 0, PLANKC[(i%2)+1], 'plank'); }                  /* the stall partitions */
      F.box(0,0,-2.75, W,1.4,0.3, 0, ADOBEC[1], 'adobe');                         /* the back wall and the manger */
      F.box(0,0.7,-2.3, W-0.4,0.35,0.5, 0, PLANKC[0], 'plank');
      F.box(0,2.7,0, W+0.6,0.14,6.0, 0, THATCHC[1], 'thatch'); } });

  /* the muster yard's gate gun on its post (a gate gun raised over the halt: LORE.md 6.11) */
  ASSET({ key:'site_gun_post', name:'Gate gun on its post', family:'prop', districts:[], wealth:[0,1], w:3, d:3, h:7, variants:1,
    build:function(F){ var c = ga(F,1);
      F.fr5(0,0,0, 2.6,4.2,2.6, 0, c, 'adobe'); F.box(0,4.2,0, 2.9,0.2,2.9, 0, STONEC[1], 'adobe');
      for(var r=1;r<7;r++) F.box(0.4, r*0.6, -1.42, 0.6,0.05,0.06, 0, TIMBERC[1], 'timber');
      [-0.1, 0.9].forEach(function(x){ F.box(x,0,-1.42, 0.08,4.4,0.08, 0, TIMBERC[0], 'timber'); });
      gateGun(F, 0, 4.4, 0, 0); } });

  /* Downback's benches: earth fill behind a dry-stone face (the face to the front, downhill); a riser's end piece; the scarp
     above the top bench; the road's legs as ramps, each 40 m rising 2 m (variant k: from 2k to 2k+2 over its base) */
  function benchFill(F, W, D, H){
    /* the fill stops inside the face; the face stands 2 cm proud of it at the sides and on top (no plane drawn twice: check_coplanar) */
    F.box(0,0,-0.27, W,H-0.25,D-0.54, 0, PAL.adobeDark[1], 'adobe'); F.box(0,H-0.25,-0.27, W,0.25,D-0.54, 0, shade(ADOBEC[0],-0.04), 'adobe');
    F.box(0,-0.02,D/2-0.3, W+0.04,H+0.04,0.6, 0, STONEC[(F.variant||0)%STONEC.length], 'rock');   /* 2 cm into the ground too */
    for(var i=0;i<Math.floor(W/4);i++) F.box(-W/2+2+i*4, H*0.3+((i*7)%3)*0.4, D/2+0.02, 1.4,0.2,0.06, 0, STONEC[2], 'rock'); }
  ASSET({ key:'site_bench_fill', name:'A cut bench (fill behind a dry-stone face)', family:'prop', districts:[], wealth:[0,1], w:40, d:12, h:8, variants:1,
    build:function(F){ benchFill(F, 40, 12, 8); } });
  ASSET({ key:'site_riser_fill', name:'A bench end (fill behind a dry-stone face)', family:'prop', districts:[], wealth:[0,1], w:20, d:12, h:8, variants:1,
    build:function(F){ benchFill(F, 20, 12, 8); } });
  ASSET({ key:'site_scarp', name:'The scarp above the top bench', family:'prop', districts:[], wealth:[0,1], w:40, d:6, h:14, variants:1,
    build:function(F){ for(var i=0;i<5;i++){ var x=-16+i*8, hh=10+((i*5)%4)*1.2; F.fr5(x,0,0.2*(i%2), 8.6,hh,6, 0, ROCKC[i%ROCKC.length], 'rock'); } } });
  ASSET({ key:'site_road_ramp', name:'A leg of the scarp highway (a 5% ramp on its embankment)', family:'prop', districts:[], wealth:[0,1], w:40, d:12, h:8, variants:4,
    variantNames:['0 to 2 m', '2 to 4 m', '4 to 6 m', '6 to 8 m'],
    build:function(F){ var y0 = 2*F.variant, n = 8;
      for(var i=0;i<n;i++){ var xa=-20+40*i/n, xb=xa+40/n, top=y0+2*(xa+20)/40;
        F.box((xa+xb)/2,0,-0.275, xb-xa+0.02,Math.max(top,0.1),11.45, 0, PAL.adobeDark[1], 'adobe');   /* inside the face; never a top on the ground */
        F.box((xa+xb)/2,-0.02,5.7, xb-xa+0.06,top+0.22,0.6, 0, STONEC[1], 'rock'); }            /* the downhill face */
      F.beam(-20,y0-0.15,0, 20,y0+1.85,0, 0.4,7.0, shade(ADOBEC[1],-0.05), 'adobe');      /* the road's packed surface */
      F.beam(-20,y0+0.3,5.6, 20,y0+2.3,5.6, 0.6,0.5, STONEC[2], 'rock'); } });               /* the kerb on the drop */
  ASSET({ key:'site_seep', name:'The seep and its channel to the cistern', family:'prop', districts:[], wealth:[0,1], w:3, d:6, h:1.2, variants:1,
    build:function(F){ F.box(0,0,0, 1.2,0.4,5.8, 0, STONEC[1], 'adobe'); F.box(0,0.35,0, 0.6,0.04,5.8, 0, 0x3e6a7a, 'glass');
      F.box(0,-0.02,-2.6, 2.6,1.12,0.8, 0, STONEC[2], 'rock'); F.tree(1.1, -2.2, 'shrub', 0.9, 0); } });   /* the head stone 2 cm into the ground: no floor shared with the channel */

  /* Spindle Fan: the leat (an earth channel with its water), a field on the loess (ridged, a low bund, the crop's rows), and a
     windbreak of introduced trees (cypress stands in for the golden poplar here: the Yuni engine's tall narrow tree) */
  ASSET({ key:'site_leat', name:'The irrigation leat', family:'prop', districts:[], wealth:[0,1], w:40, d:2.4, h:0.6, variants:1,
    build:function(F){ [-1, 1].forEach(function(s){ F.box(0,0,s*0.95, 40,0.45,0.5, 0, shade(ADOBEC[0],-0.1), 'adobe'); });
      F.box(0,0.05,0, 40,0.12,1.4, 0, 0x3e6a7a, 'glass'); } });
  ASSET({ key:'site_field', name:'A field (ridged, bunded)', family:'prop', districts:[], wealth:[0,1], w:32, d:22, h:0.6, variants:4,
    variantNames:['grain', 'pulses', 'orchard (olives and apricots)', 'vines on posts'],
    build:function(F){ F.box(0,0,0, 32,0.12,22, 0, PAL.adobeDark[0], 'adobe');
      [[0,10.8,32,0.4],[0,-10.8,32,0.4]].forEach(function(b){ F.box(b[0],0,b[1], b[2],0.35,b[3], 0, shade(ADOBEC[0],-0.08), 'adobe'); });
      [-15.8, 15.8].forEach(function(x){ F.box(x,0,0, 0.4,0.35,22, 0, shade(ADOBEC[0],-0.08), 'adobe'); });
      if(F.variant === 2){ for(var i=0;i<4;i++) for(var j=0;j<3;j++) F.tree(-11.4+i*7.6, -6.6+j*6.6, (i+j)%2 ? 'olive' : 'shrub', (i+j)%2 ? 4.2 : 2.2, 0); return; }
      if(F.variant === 3){ for(var r3=0;r3<7;r3++){ var z3=-9+r3*3; F.beam(-14.5,1.4,z3, 14.5,1.4,z3, 0.05,0.05, TIMBERC[1], 'timber');
          for(var k=0;k<6;k++) F.box(-14.5+k*5.8,0,z3, 0.1,1.5,0.1, 0, TIMBERC[2], 'timber');
          F.box(0,0.9,z3, 29,0.6,0.5, 0, 0x5e7a34, 'leafy'); } return; }
      var col = F.variant ? 0x6f8a3a : 0xa89a4a;
      for(var r=0;r<12;r++) F.box(0,0.12,-9.6+r*1.75, 30.4,0.4,0.6, 0, col, 'leafy'); } });
  ASSET({ key:'site_hedge', name:'A windbreak of introduced trees', family:'prop', districts:[], wealth:[0,1], w:40, d:3, h:11, variants:1,
    build:function(F){ for(var i=0;i<10;i++) F.tree(-18+i*4, ((i*5)%3-1)*0.4, 'cypress', 8.5+((i*7)%4)*0.6, 0);
      for(var j=0;j<6;j++) F.tree(-16+j*6.4, 0.6, 'shrub', 1.1, 0); } });

  /* ==== S4 to S6 (Travis, 2026-12-21: "do s4-6"; openworld/PLAN-YUNI-SITES.md 3.4, 3.5, 5.2, 5.3, 5.4) ==== */
  var BAS = function(i){ return shade(ROCKC[i % ROCKC.length], -0.18); };
  /* Darling's wall: dry-stone basalt, battered, with a sod coping (no wall walk: the basin's outlaws are raiders, not sappers) */
  ASSET({ key:'site_dry_wall', name:"Darling's wall (dry-stone basalt, sod coping)", family:'prop', districts:[], wealth:[0,1], w:12, d:2, h:3.6, variants:1,
    /* battered in depth only (a box course over a narrower one): a frustum tapers along the run too, and left a V between pieces */
    build:function(F){ F.box(0,0,0, 12.1,1.7,1.9, 0, BAS(0), 'rock'); F.box(0,1.7,0, 12.1,1.5,1.6, 0, BAS(0), 'rock');
      F.box(0,3.15,0, 12.06,0.4,1.5, 0, 0x5f6c34, 'thatch');   /* the coping's ends inside the stone's */
      for(var i=0;i<6;i++) F.box(-5+i*2, 0.6+(i%3)*0.8, 0.9+(i%3===2?-0.15:0), 1.2,0.35,0.1, 0, BAS(i+1), 'rock'); } });
  /* the corner pier where two runs of Darling's wall meet (closes the notch at the corner) */
  ASSET({ key:'site_dry_corner', name:"Darling's wall, a corner pier", family:'prop', districts:[], wealth:[0,1], w:2.2, d:2.2, h:3.8, variants:1,
    build:function(F){ F.box(0,0,0, 2.2,3.3,2.2, 0, BAS(1), 'rock'); F.box(0,3.25,0, 2.0,0.45,2.0, 0, 0x5f6c34, 'thatch'); } });
  /* Ostrukh's terraces: fill behind a dry-stone face, 2, 4 or 6 m high (variant) */
  ASSET({ key:'site_terrace_fill', name:'A field terrace (fill behind a dry-stone face)', family:'prop', districts:[], wealth:[0,1], w:40, d:12, h:6, variants:3,
    variantNames:['2 m', '4 m', '6 m'],
    build:function(F){ var H = 2*(F.variant+1);
      F.box(0,0,-0.23, 40,H-0.2,11.54, 0, PAL.adobeDark[1], 'adobe'); F.box(0,H-0.2,-0.23, 40,0.2,11.54, 0, PAL.adobeDark[0], 'adobe');   /* inside the face */
      F.box(0,-0.02,5.75, 40.04,H+0.04,0.5, 0, STONEC[(F.variant+1)%STONEC.length], 'rock'); } });
  /* open water: a lake's or a river's surface (Lake Ostrukh, the Waita Riba, the Bruk Lona) and its bank */
  ASSET({ key:'site_water', name:'Open water (the lake)', family:'prop', districts:[], wealth:[0,1], w:60, d:40, h:0.3, variants:1,
    build:function(F){ F.box(0,-0.6,0, 60,0.62,40, 0, 0x3a6474, 'glass'); } });
  ASSET({ key:'site_river', name:'The river (its channel and banks)', family:'prop', districts:[], wealth:[0,1], w:40, d:14, h:0.3, variants:1,
    build:function(F){ F.box(0,-0.5,0, 39.96,0.52,11, 0, 0x3f6a72, 'glass');   /* the water's ends inside the banks' */
      [-1, 1].forEach(function(s){ F.box(0,-0.2,s*6.2, 40,0.3,1.6, 0, STONEC[1], 'adobe'); });
      for(var i=0;i<5;i++) F.tree(-16+i*8, ((i%2)*2-1)*6.4, 'shrub', 0.9, 0); } });
  /* a quay: a stone face to the water, a deck of packed earth, bollards, a crane post */
  ASSET({ key:'site_quay', name:'Quay (the polynya harbour)', family:'prop', districts:[], wealth:[0,1], w:40, d:8, h:1.2, variants:1,
    build:function(F){ F.box(0,-0.6,-0.27, 40,0.9,7.46, 0, PAL.adobeDark[0], 'adobe'); F.box(0,-1.2,3.7, 40.04,1.52,0.6, 0, STONEC[2], 'rock');   /* the deck inside its face */
      for(var i=0;i<5;i++) F.cyl(-16+i*8, 0.3, 3.2, 0.22, 0.6, 0, PAL.paintBlack[1], 'metal');
      F.box(14,0.3,1.5, 0.3,4.6,0.3, 0, TIMBERC[0], 'timber'); F.beam(14,4.6,1.5, 14,4.2,4.6, 0.2,0.2, TIMBERC[0], 'timber');
      for(var j=0;j<4;j++) F.edome(-12+j*1.1, 0.3, -2.0, 0.45, 0.6, 0.35, 0, THATCHC[j%3], 'cloth'); } });
  /* a qanat's line: the shaft mounds every 8 m, each capped */
  ASSET({ key:'site_qanat', name:"The qanat's shafts", family:'prop', districts:[], wealth:[0,1], w:40, d:4, h:1.5, variants:1,
    build:function(F){ for(var i=0;i<5;i++){ var x=-16+i*8; F.edome(x,0,0, 1.6,1.0,1.6, 0, shade(ADOBEC[0],-0.1), 'adobe'); F.cyl(x,0.95,0, 0.55,0.2, 0, STONEC[1], 'adobe'); F.disc(x,1.16,0, 0,1, 0.45, 0.06, PLANKC[1], 'plank'); } } });
  /* a low stone bridge (a deck 0.4 m over the water on piers): the lane over the river */
  ASSET({ key:'site_bridge', name:'The bridge (low, on stone piers)', family:'prop', districts:[], wealth:[0,1], w:8, d:24, h:1.6, variants:1,
    build:function(F){ F.box(0,0.15,0, 6.4,0.3,24, 0, STONEC[1], 'adobe');
      [-1, 1].forEach(function(s){ F.box(s*3.3,0.15,0, 0.4,0.9,24, 0, STONEC[2], 'adobe'); });
      for(var i=-1;i<=1;i++) F.box(0,-1.2,i*5, 6.8,1.4,1.4, 0, STONEC[0], 'rock'); } });
  ASSET({ key:'site_threshing_floor', name:'The threshing floor', family:'prop', districts:[], wealth:[0,1], w:14, d:14, h:0.6, variants:1,
    build:function(F){ F.cyl(0,0,0, 6.8,0.25, 0, STONEC[1], 'adobe'); F.cyl(0,0.22,0, 6.2,0.05, 0, 0xc4ae74, 'thatch');
      F.box(1.5,0.3,0.5, 1.6,0.12,0.9, 0.4, PLANKC[1], 'plank'); F.edome(-3.5,0.25,-2.5, 1.4,1.2,1.4, 0, 0xc4ae74, 'thatch'); } });
  /* Bissa: a pumpjack (the Geomancers' oil), a riveted tank, the coal drift's portal in its bank, the spoil tip */
  ASSET({ key:'site_pumpjack', name:'Pumpjack (the Geomancers\' oil)', family:'prop', districts:[], wealth:[0,1], w:8, d:3, h:6, variants:1,
    build:function(F){ F.box(0,0,0, 7.6,0.4,2.6, 0, STONEC[1], 'adobe');
      F.beam(-0.6,0.4,-0.8, 0,4.2,0, 0.25,0.25, TARNC[0], 'metal'); F.beam(-0.6,0.4,0.8, 0,4.2,0, 0.25,0.25, TARNC[0], 'metal');
      F.beam(-3.4,4.3,0, 3.0,4.6,0, 0.4,0.4, 0x2f6aa0, 'metal'); F.box(3.0,3.4,0, 0.9,1.7,0.5, 0, TARNC[1], 'metal');
      F.cyl(-3.0,0.4,0, 0.8,1.4, 0, RUSTC[0], 'rust'); F.cyl(3.2,0.4,0, 0.15,3.0, 0, PAL.paintBlack[1], 'metal'); } });
  ASSET({ key:'site_tank', name:'Oil tank (riveted)', family:'prop', districts:[], wealth:[0,1], w:8, d:8, h:6, variants:1,
    build:function(F){ F.cyl(0,0,0, 3.6,5.4, 0, RUSTC[1], 'rust'); F.dome(0,5.35,0, 3.6,0.6, 0, TARNC[0], 'metal');
      F.box(0,0,3.7, 0.6,5.4,0.1, 0, PAL.paintBlack[1], 'metal'); for(var r=1;r<9;r++) F.box(0,r*0.6,3.78, 0.5,0.05,0.06, 0, PAL.paintBlack[0], 'metal'); } });
  ASSET({ key:'site_coal_drift', name:'The coal drift (its portal in the bank)', family:'prop', districts:[], wealth:[0,1], w:12, d:8, h:6, variants:1,
    build:function(F){ F.edome(0,0,-1.0, 6.0,5.2,3.2, 0, shade(ADOBEC[0],-0.2), 'adobe');
      F.box(0,0,2.0, 3.6,3.0,0.5, 0, TIMBERC[0], 'timber'); F.door(0, 2.3, 0,1, 2.4, 2.4, PLANKC[0], 0, { style:'double' });
      F.beam(-1.0,0.05,3.6, -1.0,0.05,2.3, 0.1,0.1, TARNC[0], 'metal'); F.beam(1.0,0.05,3.6, 1.0,0.05,2.3, 0.1,0.1, TARNC[0], 'metal'); } });
  ASSET({ key:'site_spoil_tip', name:"The drift's spoil tip", family:'prop', districts:[], wealth:[0,1], w:20, d:16, h:7, variants:1,
    build:function(F){ F.edome(0,0,0, 9.6,6.4,7.6, 0, 0x34302c, 'adobe'); F.edome(4,0,3, 4.0,2.6,3.0, 0, 0x3e3a34, 'adobe'); } });
  /* Pit-Head 04: the rendering kettles (copper, on fire pits, under a sheet shade), the gantry foot with its hoist basket, and
     on the rim the gantry head over the drop */
  ASSET({ key:'site_kettles', name:'Rendering kettles (machine wax)', family:'prop', districts:[], wealth:[0,1], w:14, d:8, h:4, variants:1,
    build:function(F){ [-4.6, 0, 4.6].forEach(function(x, i){ F.cyl(x,0,0, 1.7,0.6, 0, STONEC[1], 'adobe'); F.cyl(x,0.55,0, 1.4,1.3, 0, 0xb06a3a, 'metal');
        F.cyl(x,1.8,0, 1.2,0.08, 0, 0x2a2418, 'adobe'); F.beam(x-1.4,2.6,0, x+1.4,2.6,0, 0.1,0.1, TIMBERC[i%2], 'timber'); });
      [[-6.6,-3.6],[6.6,-3.6],[-6.6,3.6],[6.6,3.6]].forEach(function(p){ F.box(p[0],0,p[1], 0.18,3.8,0.18, 0, TIMBERC[0], 'timber'); });
      F.box(0,3.8,0, 13.6,0.12,7.6, 0, RUSTC[0], 'rust'); } });
  ASSET({ key:'site_gantry_foot', name:'Gantry foot and hoist basket', family:'prop', districts:[], wealth:[0,1], w:10, d:10, h:12, variants:1,
    build:function(F){ [[-4,-4],[4,-4],[-4,4],[4,4]].forEach(function(p){ F.beam(p[0],0,p[1], p[0]*0.4,11.5,p[1]*0.4, 0.3,0.3, TIMBERC[0], 'timber'); });
      for(var y=3;y<11;y+=3.5){ var k=1-0.6*y/11.5; F.box(0,y,-4*k, 8*k,0.2,0.2, 0, TIMBERC[1], 'timber'); F.box(0,y,4*k, 8*k,0.2,0.2, 0, TIMBERC[1], 'timber'); }
      F.box(0,11.5,0, 3.6,0.3,3.6, 0, TIMBERC[1], 'timber'); F.disc(0,12.0,0, 1,0, 0.7, 0.2, TARNC[0], 'metal');
      F.box(0,0.1,0, 2.4,1.2,2.4, 0, PLANKC[1], 'plank'); F.beam(0,1.3,0, 0,12.0,0, 0.06,0.06, 0x3a3226, 'rope'); } });
  ASSET({ key:'site_gantry_head', name:'Gantry head over the drop (the rim)', family:'prop', districts:[], wealth:[0,1], w:12, d:8, h:10, variants:1,
    build:function(F){ F.box(0,0,-2.0, 10,0.8,3.6, 0, BAS(1), 'rock');
      [-3.5, 3.5].forEach(function(x){ F.beam(x,0.8,-2.5, x,9.0,3.6, 0.35,0.35, TIMBERC[0], 'timber'); F.beam(x,0.8,-3.8, x,9.0,3.6, 0.2,0.2, TIMBERC[1], 'timber'); });
      F.beam(-3.6,9.0,3.6, 3.6,9.0,3.6, 0.3,0.3, TIMBERC[0], 'timber'); F.disc(0,8.6,3.6, 1,0, 0.6, 0.2, TARNC[0], 'metal');
      F.beam(0,8.6,3.8, 0,0.2,4.0, 0.06,0.06, 0x3a3226, 'rope'); } });
})();
