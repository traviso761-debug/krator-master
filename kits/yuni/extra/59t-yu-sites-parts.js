/* ==================== kits/yuni extra 59t: the sites' own pieces (ASSETs on the Yuni engine) ====================
   The pieces Ranger HQ and Lasso need that the kit had not drawn (59s YSITES.DIMS has their footprints): the fort's banco wall,
   watch tower and gate, a compound's low wall and gate, the Rangers' hall (the fort's one civic building, so its Gaudi work:
   a parabolic portal, trencadis, pinnacles and Yuni's yellow hyperboloid), the quartermaster's store, a domed cistern, the bounty
   board, a Stalker pneumatic gun on its mount (the gate guns, LORE.md 6.11), the salvage yard, the shared well, a trough, the
   Geomancers' drum store and their eye-stone. Front is +z (the outside, for a wall); every opening a door, a pane or the room
   card (no voids: kits/yuni/README.md "Openings"). Only build.py --sites loads it. */
reseed(590701);
(function(){
  function ga(F,i){ return ADOBEC[(F.variant+i)%ADOBEC.length]; }
  /* a Stalker pneumatic gun on a pivot mount (st_harpooner salvage): a post, a yoke, the long barrel with its air bottle */
  function gateGun(F, x, y, z, yaw){
    var c=Math.cos(yaw), s=Math.sin(yaw), L=2.4;
    F.cyl(x, y, z, 0.28, 0.9, 0, TARNC[1], 'metal');
    F.box(x, y+0.9, z, 0.9, 0.25, 0.9, yaw, TARNC[0], 'metal');
    F.beam(x-s*0.9, y+1.35, z-c*0.9, x+s*L, y+1.55, z+c*L, 0.24, 0.24, PAL.paintBlack[1], 'metal');
    F.cyl(x-s*0.5, y+1.05, z-c*0.5, 0.2, 0.55, 0, BRASSC[0], 'metal');
    F.box(x-s*0.95, y+1.2, z-c*0.95, 0.7, 0.4, 0.5, yaw, PAL.paintYellow[0], 'metal');
  }
  function merlons(F, W, D, y, t, col){   /* a crenellated parapet round a W x D top */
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

  ASSET({ key:'site_watch_tower', name:'Watch tower of the Rangers', family:'prop', districts:[], wealth:[0,1], w:9, d:9, h:17, variants:2,
    variantNames:['plain', 'with a gate gun'],
    build:function(F){ var c=ga(F,2), H=14.2;
      F.fr8(0,0,0, 8.6,H,8.6, 0, c, 'adobe');
      F.box(0,0,0, 8.7,1.0,8.7, 0, PAL.adobeDark[1], 'adobe');
      F.box(0,H,0, 7.6,0.25,7.6, 0, shade(c,-0.1), 'adobe');
      merlons(F, 7.6, 7.6, H+0.2, 0.55, c);
      [[0,1],[1,0],[0,-1],[-1,0]].forEach(function(n){   /* slit windows, glazed, on every face: on the battered face at their own height */
        [5.2, 9.6].forEach(function(y){ var o=4.3*(1-0.16*(y+0.65)/H)+0.03; F.window(n[0]*o, y, n[1]*o, n[0],n[1], 0.45, 1.3); }); });
      F.door(0, 4.3*0.97, 0,1, 1.15, 2.3, PLANKC[1]);
      for(var t=0;t<4;t++) F.toron(-2.4+t*1.6, 11.2, 3.95, 0,1, 0.7);
      F.lantern(1.2, 2.6, 4.6, 0.8, 12, 0);
      if(F.variant===1) gateGun(F, 0, H+0.25, 0.6, 0);
      else { F.box(-2.2,H+0.2,-2.2, 0.22,2.2,0.22, 0, TIMBERC[0], 'timber'); F.box(2.2,H+0.2,-2.2, 0.22,2.2,0.22, 0, TIMBERC[0], 'timber');
             F.box(0,H+2.35,-1.4, 5.2,0.18,3.2, 0, THATCHC[1], 'thatch'); } } });

  ASSET({ key:'site_fort_gate', name:'Fort gate with its gate guns', family:'prop', districts:[], wealth:[0,1], w:16, d:10, h:12, variants:1,
    build:function(F){ var c=ga(F,3);
      [-5.4, 5.4].forEach(function(x){ F.fr8(x,0,0, 5.0,10.2,9.4, 0, c, 'adobe'); F.box(x,0,0, 5.1,1.0,9.5, 0, PAL.adobeDark[0], 'adobe');
        merlons(F, 4.2, 8.2, 10.15, 0.5, c); F.window(x, 6.6, 4.62, 0,1, 0.45, 1.2); gateGun(F, x, 10.15, 1.4, 0); });
      F.box(0,5.0,0, 6.0,4.4,9.0, 0, c, 'adobe');                                  /* the lintel block over the passage */
      F.box(0,0,-0.4, 5.9,0.12,8.6, 0, PAL.adobeDark[1], 'adobe');                   /* the passage floor */
      F.archband('adobe', 0,0,4.55, 0, 4.4,5.0, 0.5, 0.35, shade(c,-0.14));
      F.door(0, 4.52, 0,1, 3.6, 4.6, PLANKC[2], 0, { style:'double' });
      F.box(0,9.4,4.6, 3.6,0.9,0.12, 0, PAL.paintYellow[1], 'plaster');             /* the Emirate's yellow band over the arch */
      for(var t=0;t<6;t++) F.toron(-2.5+t, 8.6, 4.55, 0,1, 0.7);
      F.lantern(-2.6, 3.4, 5.0, 0.9, 14, 0); F.lantern(2.6, 3.4, 5.0, 0.9, 14, 0); } });

  ASSET({ key:'site_compound_gate', name:'Compound gate', family:'prop', districts:[], wealth:[0,1], w:8, d:4, h:6.5, variants:1,
    build:function(F){ var c=ga(F,1);
      [-2.7, 2.7].forEach(function(x){ F.fr5(x,0,0, 2.4,5.0,3.4, 0, c, 'adobe'); F.cone(x,4.95,0, 0.5,1.4, 0, c, 'adobe'); });
      F.box(0,3.5,0, 3.2,1.4,3.0, 0, c, 'adobe');
      F.archband('adobe', 0,0,1.55, 0, 3.0,3.5, 0.35, 0.25, shade(c,-0.12));
      F.door(0, 1.52, 0,1, 2.6, 3.3, PLANKC[0], 0, { style:'double' });
      F.lantern(1.9, 2.8, 1.9, 0.7, 10, 0); } });

  /* the Rangers' hall: the fort's civic building, so the one with Gaudi work */
  ASSET({ key:'site_rangers_hall', name:"The Rangers' hall", family:'civic', districts:[], wealth:[0.5,1], w:28, d:18, h:13, variants:1,
    build:function(F){ var W=26, D=15, H=8.2, c=WHITEC[1], base=ADOBEC[2];
      F.fr8(0,0,-0.6, W,H,D, 0, c, 'plaster');
      F.box(0,0,-0.6, W+0.1,1.1,D+0.1, 0, base, 'adobe');
      F.box(0,H-0.75,-0.6+D/2+0.02, W*0.86,0.55,0.14, 0, MOSBLUEC[1], 'mosaic');   /* the trencadis frieze under the parapet */
      F.box(0,H-0.75,-0.6-D/2-0.02, W*0.86,0.55,0.14, 0, MOSWARMC[0], 'mosaic');
      /* the portal: a tall parabolic arch in its own block, the hyperboloid of Yuni over it */
      F.fr5(0,0,6.6, 9.0,11.0,3.4, 0, base, 'adobe');
      F.archband('adobe', 0,0,8.32, 0, 5.0,7.2, 0.7, 0.5, shade(base,-0.15));
      F.box(0,7.6,8.34, 5.6,1.2,0.12, 0, MOSGREENC[0], 'mosaic');
      F.door(0, 8.3, 0,1, 3.4, 5.6, PLANKC[1], 0, { style:'double' });
      F.lathe('plaster', 0, 6.6, [[0.9,11.0,GILDC[0]],[0.45,11.9],[0.32,12.4],[0.45,12.9],[0.9,13.6]], PAL.paintYellow[0]);
      /* pinnacle-buttresses with gilt balls, Gaudi's leaning shafts */
      [-W/2, -W/4, W/4, W/2].forEach(function(x){ [1,-1].forEach(function(s){ var z=-0.6+s*(D/2)*0.96;
        F.fr5(x*0.985,0,z, 1.2,H+1.6,1.2, 0, c, 'plaster'); F.cone(x*0.985,H+1.55,z, 0.36,1.4, 0, c, 'plaster'); F.ball(x*0.985,H+3.05,z, 0.28, GILDC[1], 'metal'); }); });
      /* windows: a row on each long face and the back */
      [-9.5,-5.5,5.5,9.5].forEach(function(x){ F.window(x, 3.0, -0.6+D/2*0.93+0.05, 0,1, 1.0, 1.6); F.window(x, 3.0, -0.6-D/2*0.93-0.05, 0,-1, 1.0, 1.6); });
      [-3,3].forEach(function(z){ F.window(W/2*0.93+0.05, 3.0, z-0.6, 1,0, 1.0, 1.6); F.window(-W/2*0.93-0.05, 3.0, z-0.6, -1,0, 1.0, 1.6); });
      for(var t=0;t<10;t++) F.toron(-11+t*2.45, H-1.6, -0.6+D/2*0.9+0.1, 0,1, 0.8);
      F.lantern(-2.6, 3.9, 8.9, 1.0, 16, 0); F.lantern(2.6, 3.9, 8.9, 1.0, 16, 0); } });

  ASSET({ key:'site_storehouse', name:"The quartermaster's store", family:'prop', districts:[], wealth:[0,1], w:22, d:10, h:7, variants:1,
    build:function(F){ var c=ga(F,0);
      F.fr8(0,0,0, 21,5.6,9.2, 0, c, 'adobe'); F.box(0,0,0, 21.1,0.9,9.3, 0, PAL.adobeDark[0], 'adobe');
      for(var i=0;i<3;i++){ var x=-7+i*7; F.edome(x,5.55,0, 3.0,1.3,3.6, 0, shade(c,0.05), 'adobe');   /* three low vaults on the roof */
        F.door(x, 4.62, 0,1, 1.8, 2.6, PLANKC[i%4], 0, { style:'double' }); F.card(x+2.1, 3.9, 4.6, 0.6, 0.5, 0.1, 0); }
      F.lantern(-3.5, 3.0, 5.0, 0.7, 10, 0); F.lantern(3.5, 3.0, 5.0, 0.7, 10, 0); } });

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

  ASSET({ key:'site_barracks', name:"Rangers' barracks", family:'prop', types:['dwelling-multi'], districts:[], wealth:[0.2,0.5], w:30, d:10, h:9, variants:1,
    build:function(F){ var c=ga(F,2), W=29, D=9, H=7.4;
      F.fr8(0,0,0, W,H,D, 0, c, 'adobe'); F.box(0,0,0, W+0.1,0.9,D+0.1, 0, PAL.adobeDark[1], 'adobe');
      F.box(0,H-0.02,0, W*0.86,0.35,D*0.84, 0, shade(c,-0.06), 'adobe');
      for(var i=0;i<6;i++){ var x=-12+i*4.8, zf=D/2*(1-0.16*0.3/H)+0.02;
        F.door(x, zf, 0,1, 1.1, 2.2, PLANKC[i%4]);
        F.window(x+1.6, 1.7, D/2*(1-0.16*1.7/H)+0.04, 0,1, 0.7, 0.9);
        F.window(x, 4.9, D/2*(1-0.16*4.9/H)+0.04, 0,1, 0.8, 1.0);
        F.window(x, 4.9, -D/2*(1-0.16*4.9/H)-0.04, 0,-1, 0.8, 1.0); }
      F.beam(-W/2+0.6,3.6,D/2*0.95+0.8, W/2-0.6,3.6,D/2*0.95+0.8, 0.2,0.2, TIMBERC[0], 'timber');   /* the gallery's beam and its shade */
      F.box(0,3.6,D/2*0.95+0.9, W-1.2,0.12,1.9, 0, THATCHC[0], 'thatch');
      for(var p=0;p<7;p++) F.box(-W/2+0.8+p*(W-1.6)/6, 0, D/2*0.95+1.7, 0.18,3.6,0.18, 0, TIMBERC[1], 'timber');
      for(var t=0;t<12;t++) F.toron(-13.2+t*2.4, H-1.3, D/2*(1-0.16*(H-1.3)/H)+0.05, 0,1, 0.7);
      F.lantern(-6, 3.0, D/2+1.4, 0.7, 10, 0); F.lantern(6, 3.0, D/2+1.4, 0.7, 10, 0); } });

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
})();
