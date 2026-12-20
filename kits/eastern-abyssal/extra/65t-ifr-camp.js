/* ============================== 16X-I. ABYSS — the Ifrilen's camp (BF-14, the Red Frills) ==============================
   kits/eastern-abyssal/PLAN-IFRILEN.md IF3; LORE.md 6.9. OPT-IN: in extra/, outside abysskit.FILES (src/65-abyss-*), so only
   this kit's sheet (build.py) reads it: Locus, Mungo and Verge are untouched. The pieces fill the outlaw HQ's slots
   (core/camp/outlaws/58-camp-ifrilen.js: KCAMP.ifrilen.FILLS and KIT) and the lie-up sub-camp's keys (KCAMP.CULTURES.ifrilen,
   boxed at these sizes). The band's look: the delta's salvage stilts and sails, every sail and frill-rag crimson
   (PAL.abLacquer, abyss-lac), the Clutch's sand pale. Every opening is a plank door, a shuttered pane or an open sail:
   nothing is a dark card. Each builder draws in its LOCAL frame (+x right, +z FRONT, y up); the lizards are the fauna
   kit's, not drawn here.
     ifr_ostler_deck     the boss's stilt deck (the Ostler's, held by Sixth): a lacquer-posted cabin under a crimson sail
     ifr_salt_vault      the vault: a salt-block cellar half sunk, a plank door down three steps, a strapped lid
     ifr_feed_rack       the store: fish-drying racks, rice sacks and fodder bales under a sail
     ifr_stilt_cage      the cages: three barred cells on stilts over the brine, a plank to the guard's stool
     ifr_tack_shed       the forge: saddlery and the lacquer bench in an open shed, a small forge hearth at the end
     ifr_hammock_deck    the beds: a long stilt deck of slung hammocks under three sails
     ifr_shade_line      the mounts: a picket rail under a run of shade sails over a mud strip (one bay of 8 stalls)
     ifr_clutch_yard     the hatchery: a walled warm-sand yard, half sailed, egg pits ringed, rags on stakes
     ifr_wallow          the wallow: a dug mud pan with a sail over half
     ifr_breaking_ring   the breaking ring: post and rope, a snubbing post
     ifr_spur_post       a lookout: a pole platform under a sail, a tin signal mirror
     ifr_causeway_gate   the gate: salvage-and-reed leaves on a plank causeway between two drum towers
     ifr_toll_post       the Frill Toll: a post hung with knotted red rags and a board of red scales
     ifr_lieup_sail, ifr_hammock, ifr_take, ifr_picket   the lie-up's pieces (the sub-camp row's keys)               */
reseed(659101);
(function(){
  var PI=Math.PI, ROW='Ifrilen camp (BF-14)', CR=PAL.abLacquer, SAND=PAL.abSalt;
  KIT_ROWS.abyss.push(ROW);
  var ROPE=PAL.people.hair[2];
  /* a stilt deck W x D at height y: piles, a plank floor, a stair at the front (+z) */
  function deck(F, W, D, y, stairX){
    LOCUS.pileGrid(F, -W/2+0.3, W/2-0.3, -D/2+0.3, D/2-0.3, Math.max(2, Math.round(W/3)), Math.max(2, Math.round(D/3)), y, { r:0.14 });
    LOCUS.deck(F, 0, 0, W, D, y);
    if(y > 0.4) LOCUS.stair(F, stairX==null?0:stairX, D/2+0.1, 0, 1, y, 1.0);
  }
  /* a crimson-edged sail on four poles, corners at (+-w/2, +-d/2), the front higher */
  function sail(F, cx, cz, w, d, hb, hf, col){
    var P=[[cx-w/2,hb,cz-d/2],[cx+w/2,hb,cz-d/2],[cx+w/2,hf,cz+d/2],[cx-w/2,hf,cz+d/2]];
    P.forEach(function(p){ LOCUS.pole(F, p[0], p[2], p[1], 0.08, F.pick(TIMBERC)); });
    ABYSS.sail(F, P, col!=null?col:PAL.abSailOrange, { swoop:0.35, band:CR, bandW:0.45 });
  }
  /* knotted red rags on a line from a to b at height y */
  function rags(F, ax, az, bx, bz, y, n){
    F.rod(ax,y,az, bx,y,bz, 0.015, ROPE, 'timber');
    for(var i=1;i<n;i++){ var t=i/n, x=ax+(bx-ax)*t, z=az+(bz-az)*t; F.box(x, y-0.42-0.1*F.rnd(), z, 0.12, 0.42, 0.03, Math.atan2(bx-ax, bz-az), i%3?CR:PAL.abSailRed, 'cloth'); }
  }
  /* a picket rail along x from x0 to x1 at z, tie rings every 2 m */
  function picket(F, x0, x1, z){
    for(var x=x0; x<=x1+0.01; x+=2){ LOCUS.pole(F, x, z, 1.1, 0.08, F.pick(TIMBERC)); F.ball(x, 0.95, z+0.09, 0.06, STEELDC[1], 'metal'); }
    F.rod(x0,1.0,z, x1,1.0,z, 0.05, F.pick(TIMBERC), 'timber');
  }
  function mud(F, cx, cz, w, d){ F.box(cx, -0.02, cz, w, 0.06, d, 0, MUDBROWNC[2], 'adobe'); }

  /* ======================== the boss's deck */
  ASSET({ key:'ifr_ostler_deck', name:'Ostler deck (held by Sixth)', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military','single-family dwelling'],
    w:12, d:10, h:6.8, variants:2, sim:{ activity:'GARRISON', capacity:3 },
    build:function(F){ var y=1.8, W=7, D=5.4, H=2.7, cz=-0.6;
      deck(F, 10.5, 8.6, y, 3.4);
      /* the cabin: plank walls on lacquered posts, a door and two shuttered panes at the front */
      [[-W/2,-D/2],[W/2,-D/2],[W/2,D/2],[-W/2,D/2]].forEach(function(c){ F.cyl(c[0], y, cz+c[1], 0.16, H+0.2, 0, CR, 'relief'); F.ball(c[0], y+H+0.2, cz+c[1], 0.17, PAL.abGild, 'metal'); });
      var wall=F.pick(PLANKC);
      F.box(0, y, cz-D/2, W-0.3, H, 0.12, 0, wall, 'plank'); F.box(-W/2, y, cz, 0.12, H, D-0.3, 0, wall, 'plank'); F.box(W/2, y, cz, 0.12, H, D-0.3, 0, wall, 'plank');
      F.box(-W/2+1.6, y, cz+D/2, 3.0, H, 0.12, 0, wall, 'plank'); F.box(W/2-1.9, y, cz+D/2, 2.4, H, 0.12, 0, wall, 'plank');
      F.box(0.45, y+2.15, cz+D/2, 1.7, H-2.15, 0.12, 0, wall, 'plank');
      F.door(0.45, cz+D/2+0.06, 0, 1, 1.1, 2.1, PLANKC[3], y);
      LOCUS.shutterWin(F, -2.2, y+1.5, cz+D/2+0.07, 0, 1, 1.0, 0.8);
      LOCUS.shutterWin(F, W/2+0.07, y+1.5, cz, 1, 0, 1.0, 0.8);
      F.box(0, y+H, cz, W+0.2, 0.14, D+0.2, 0, F.pick(PLANKC), 'plank');
      /* the sail over it all, crimson, and a mast with the band's frill-pennant */
      ABYSS.sail(F, [[-5,y+H+1.6,-4],[5,y+H+1.6,-4],[5,y+H+2.2,4],[-5,y+H+2.2,4]], CR, { swoop:0.5, band:PAL.abGild, bandW:0.4 });
      [[-5,-4],[5,-4],[5,4],[-5,4]].forEach(function(p, i){ LOCUS.pole(F, p[0], p[1], y+H+(i<2?1.6:2.2), 0.1, F.pick(TIMBERC)); });
      LOCUS.rail(F, -5.1, 4.2, 2.8, 4.2, y, F.pick(TIMBERC), 0.95);
      rags(F, -5, 4, -5, -4, y+H+1.5, 7);
      LOCUS.lantern(F, 0.45, y+2.5, cz+D/2+0.6, 0.8, 10);
    } });

  /* ======================== the vault */
  ASSET({ key:'ifr_salt_vault', name:'Salt-block vault', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:7, d:7, h:2.4, variants:1, sim:{ activity:'STORE', capacity:1 },
    build:function(F){ var W=5, D=4.4;
      /* salt blocks laid dry, a crust of the pan's own salt; half sunk: the walls stand 1.5 m out of the ground */
      for(var c=0;c<4;c++) for(var r=0;r<3;r++){ var sh=((c+r)%2)*0.3-0.15;
        F.box(-W/2+0.3, r*0.5, -D/2+0.6+c*1.0+sh*0.2, 0.6, 0.48, 0.98, 0, shade(SAND, -0.05*(r%2)), 'rubble');
        F.box( W/2-0.3, r*0.5, -D/2+0.6+c*1.0-sh*0.2, 0.6, 0.48, 0.98, 0, shade(SAND, -0.05*(c%2)), 'rubble'); }
      F.box(0, 0, -D/2+0.3, W-1.2, 1.5, 0.6, 0, shade(SAND,-0.04), 'rubble');
      F.box(-1.4, 0, D/2-0.3, W-3.4, 1.5, 0.6, 0, shade(SAND,-0.02), 'rubble'); F.box(1.85, 0, D/2-0.3, W-3.9+0.2, 1.5, 0.6, 0, shade(SAND,-0.06), 'rubble');
      F.box(0, 1.5, 0, W+0.2, 0.22, D+0.2, 0, F.pick(PLANKC), 'plank');
      F.box(0, 1.72, 0, W+0.4, 0.1, D+0.4, 0, CR, 'canvas');                          /* the lacquered tarp lashed over the lid */
      [-1.6,0,1.6].forEach(function(x){ F.box(x, 1.82, 0, 0.08, 0.05, D+0.5, 0, STEELDC[1], 'metal'); });
      /* the door down three steps at the front */
      F.door(0.4, D/2+0.02, 0, 1, 1.0, 1.45, PLANKC[3], 0);
      for(var s=0;s<3;s++) F.box(0.4, -0.25*(s+1)+0.02, D/2+0.4+s*0.3, 1.2, 0.08, 0.3, 0, shade(SAND,-0.12), 'rubble');
      F.cyl(0.4+0.4, 0.75, D/2+0.12, 0.07, 0.2, [PI/2,0,0], STEELDC[0], 'metal');   /* the padlock hasp */
    } });

  /* ======================== the store */
  ASSET({ key:'ifr_feed_rack', name:'Feed and fish racks', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:12, d:7, h:3.6, variants:2,
    build:function(F){
      sail(F, 0, 0, 11, 6, 3.0, 3.5, PAL.abSailOrange);
      /* fish-drying racks: rails with split fish hung on them */
      [-1.6, 0.2].forEach(function(z){ [-4.6, -0.4].forEach(function(x0){ var x1=x0+3.8;
        LOCUS.pole(F, x0, z, 2.1, 0.06, F.pick(TIMBERC)); LOCUS.pole(F, x1, z, 2.1, 0.06, F.pick(TIMBERC));
        [1.3, 1.9].forEach(function(h){ F.rod(x0,h,z, x1,h,z, 0.03, F.pick(TIMBERC), 'timber');
          for(var x=x0+0.25; x<x1-0.1; x+=0.32) F.box(x, h-0.45, z, 0.14, 0.42, 0.04, 0, F.pick([0xb08a5a,0x9a7448,0xc09a66]), 'cloth'); }); }); });
      /* rice sacks stacked, fodder bales */
      /* the sacks on the ground, the second row in the first's saddles (an edome stands on its ly) */
      for(var i=0;i<8;i++){ var row=Math.floor(i/4); F.edome(3.4+(i%4)*0.62+row*0.31, row*0.2, 1.6, 0.32, 0.26, 0.42, 0, F.pick([0xd8cba8,0xcbbd96]), 'canvas'); }
      for(var b=0;b<4;b++) F.box(3.9+(b%2)*1.1, Math.floor(b/2)*0.6, -1.9, 1.0, 0.58, 0.6, 0, F.pick(REEDMATC), 'thatch');
      for(var j=0;j<5;j++) F.lathe('adobe', -4.6+j*0.7, 2.3, [[0.18,0],[0.3,0.35],[0.26,0.75],[0.14,0.85]], F.pick([0x9a6a48,0xa87a52]), { seg:10 });   /* jars */
    } });

  /* ======================== the cages */
  ASSET({ key:'ifr_stilt_cage', name:'Stilt cages over the brine', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:9, d:5.5, h:4.4, variants:1, sim:{ activity:'GARRISON', capacity:9 },
    build:function(F){ var y=1.6, cw=2.2, cd=2.4, H=2.0;
      deck(F, 7.6, 3.2, y, -3.0);
      for(var c=0;c<3;c++){ var cx=(c-1)*(cw+0.3);
        /* bars on every side but the back plank: lit from behind by the lantern, so the lattice reads as bars, not a hole */
        for(var x=-cw/2; x<=cw/2+0.01; x+=0.22){ F.cyl(cx+x, y, cd/2-1.2+1.2, 0.025, H, 0, STEELDC[0], 'rust'); }
        for(var z=-cd/2+0.4; z<=cd/2-0.3; z+=0.22){ F.cyl(cx-cw/2, y, z-0.2, 0.025, H, 0, STEELDC[0], 'rust'); F.cyl(cx+cw/2, y, z-0.2, 0.025, H, 0, STEELDC[0], 'rust'); }
        F.box(cx, y, -cd/2+0.25, cw, H, 0.1, 0, F.pick(PLANKC), 'plank');
        F.box(cx, y+H, -0.1, cw+0.2, 0.12, cd, 0, ABYSS.rust(F), 'corrugate'); }
      F.box(-3.9, y, 1.8, 0.5, 0.45, 0.5, 0, F.pick(TIMBERC), 'timber');                 /* the guard's stool */
      LOCUS.lantern(F, 0, y+H+0.6, -1.6, 0.6, 7);
    } });

  /* ======================== the forge */
  ASSET({ key:'ifr_tack_shed', name:'Tack shed and lacquer bench', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['industry'],
    w:10, d:6, h:3.8, variants:2,
    build:function(F){ var W=8, D=4.4;
      [[-W/2,-D/2],[W/2,-D/2],[W/2,D/2],[-W/2,D/2],[0,-D/2],[0,D/2]].forEach(function(p){ LOCUS.pole(F, p[0], p[1], 2.8, 0.1, F.pick(TIMBERC)); });
      F.box(0, 0, -D/2, W, 1.3, 0.08, 0, F.pick(PLANKC), 'plank');
      F.quad('corrugate', [-W/2-0.3,2.9,-D/2-0.3],[W/2+0.3,2.9,-D/2-0.3],[W/2+0.3,2.6,D/2+0.4],[-W/2-0.3,2.6,D/2+0.4], ABYSS.rust(F), [0,1,0]);
      /* saddles on a rail, frill-rags, a lacquer bench with pots */
      F.rod(-3.6,1.1,-1.2, -0.6,1.1,-1.2, 0.05, F.pick(TIMBERC), 'timber');
      [-3.5, -2.1, -0.7].forEach(function(x){ F.box(x, 0, -1.2, 0.1, 1.08, 0.1, 0, F.pick(TIMBERC), 'timber'); });   /* the saddle rail's trestle legs */
      for(var s=0;s<3;s++) F.edome(-3.1+s*1.0, 1.1, -1.2, 0.36, 0.22, 0.28, 0, F.pick([0x6a3a22,0x7a4a2a]), 'cloth');
      F.box(-1.8, 0, 0.8, 2.2, 0.85, 0.8, 0, F.pick(TIMBERC), 'timber');
      for(var p=0;p<4;p++) F.cyl(-2.6+p*0.5, 0.85, 0.8, 0.1, 0.18, 0, p%2?CR:PAL.abSailRed, 'relief');
      /* the hearth and anvil at the far end, under a flue hood */
      F.box(2.8, 0, -0.6, 1.4, 0.7, 1.4, 0, PAL.abRubble, 'rubble'); F.cone(2.8, 2.0, -0.6, 0.6, 1.4, 0, ABYSS.rust(F), 'rust');
      LOCUS.flame(F, 2.8, 0.72, -0.6, 0.2, 1.4);
      F.box(1.6, 0, 0.6, 0.5, 0.55, 0.4, 0, STEELDC[0], 'rust'); F.box(1.6, 0.55, 0.6, 0.7, 0.18, 0.28, 0, STEELDC[1], 'metal');
    } });

  /* ======================== the beds */
  ASSET({ key:'ifr_hammock_deck', name:'Hammock deck', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['multi-family dwelling'],
    w:16, d:7, h:5.6, variants:2, sim:{ activity:'SLEEP', capacity:12 },
    build:function(F){ var y=1.4;
      deck(F, 15, 5.6, y, -6.6);
      for(var b=0;b<3;b++){ var cx=-5+b*5;
        ABYSS.sail(F, [[cx-2.5,y+3.3,-2.8],[cx+2.5,y+3.3,-2.8],[cx+2.5,y+3.8,2.8],[cx-2.5,y+3.8,2.8]], b===1?CR:PAL.abSailOrange, { swoop:0.4, band:b===1?PAL.abGild:CR, bandW:0.35 });
        [[cx-2.5,-2.8],[cx+2.5,-2.8],[cx+2.5,2.8],[cx-2.5,2.8]].forEach(function(p, i){ if(b===0||p[0]>cx) LOCUS.pole(F, p[0], p[1], y+(i<2?3.3:3.8), 0.08, F.pick(TIMBERC)); });
        /* four hammocks slung between the poles and a centre post */
        LOCUS.pole(F, cx, 0, y+2.0, 0.08, F.pick(TIMBERC));
        [[-2.4,-1.8],[2.4,-1.8],[-2.4,1.8],[2.4,1.8]].forEach(function(h){ var hx=cx+h[0]*0.92, hz=h[1];
          F.tube('canvas', [{x:hx, y:y+1.5, z:hz, r:0.02},{x:(hx+cx)/2, y:y+0.95, z:hz*0.6, r:0.34},{x:cx, y:y+1.5, z:0, r:0.02}], F.pick([0xd8c8a0,0xc89060,0xb84a2a]), { seg:8 }); }); }
      LOCUS.rail(F, -7.5, 2.8, 7.5, 2.8, y, F.pick(TIMBERC), 0.9);
      LOCUS.lantern(F, 0, y+2.6, 0, 0.6, 9);
    } });

  /* ======================== the mounts */
  function shadeLine(F, L, D){
    mud(F, 0, 0.2, L, D-1.0);
    for(var k=0, x=-L/2; x<L/2-0.1; x+=4, k++) ABYSS.sail(F, [[x,2.9,-D/2],[x+4,2.9,-D/2],[x+4,3.3,D/2],[x,3.3,D/2]], k%2?CR:PAL.abSailOrange, { swoop:0.3 });
    for(var x2=-L/2; x2<=L/2+0.01; x2+=4){ LOCUS.pole(F, x2, -D/2, 2.9, 0.09, F.pick(TIMBERC)); LOCUS.pole(F, x2, D/2, 3.3, 0.09, F.pick(TIMBERC)); }
    picket(F, -L/2+0.5, L/2-0.5, -D/2+0.9);
    for(var t=0;t<L/4;t++) F.box(-L/2+2+t*4, 0, -D/2+0.45, 1.2, 0.45, 0.5, 0, F.pick([0x6a5a48,0x5a4a3a]), 'timber');   /* feed troughs */
  }
  ASSET({ key:'ifr_shade_line', name:'Shade line (eight stalls)', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:26, d:8, h:3.6, variants:1, sim:{ activity:'TEND', capacity:8 },
    build:function(F){ shadeLine(F, 24, 7); } });

  /* ======================== the hatchery */
  ASSET({ key:'ifr_clutch_yard', name:'Clutch yard (hatchery)', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:14, d:12, h:3.6, variants:1, sim:{ activity:'TEND', capacity:3 },
    build:function(F){ var W=13, D=11;
      F.box(0, -0.02, 0, W-0.6, 0.12, D-0.6, 0, shade(SAND,0.02), 'adobe');                  /* the warm sand */
      /* a mud-brick wall, waist high, a plank gate at the front */
      F.box(0, 0, -D/2, W, 1.3, 0.35, 0, F.pick(MUDBROWNC), 'adobe');
      F.box(-W/2, 0, 0, 0.35, 1.3, D, 0, F.pick(MUDBROWNC), 'adobe'); F.box(W/2, 0, 0, 0.35, 1.3, D, 0, F.pick(MUDBROWNC), 'adobe');
      F.box(-W/4-0.7, 0, D/2, W/2-1.4, 1.3, 0.35, 0, F.pick(MUDBROWNC), 'adobe'); F.box(W/4+0.7, 0, D/2, W/2-1.4, 1.3, 0.35, 0, F.pick(MUDBROWNC), 'adobe');
      F.door(0, D/2, 0, 1, 1.4, 1.25, PLANKC[2], 0);
      /* half sailed: the back half in shade, the front half in sun */
      ABYSS.sail(F, [[-W/2,2.8,-D/2],[W/2,2.8,-D/2],[W/2,3.1,0],[-W/2,3.1,0]], PAL.abSailOrange, { swoop:0.3, band:CR, bandW:0.4 });
      [[-W/2,-D/2],[W/2,-D/2],[W/2,0],[-W/2,0],[0,-D/2],[0,0]].forEach(function(p){ LOCUS.pole(F, p[0], p[1], p[1]<0?2.8:3.1, 0.08, F.pick(TIMBERC)); });
      /* the egg pits: rings of salt stones, a few pale eggs half buried, a crimson rag on a stake by each */
      for(var i=0;i<6;i++){ var px=-4.2+(i%3)*4.2, pz=(i<3?-2.6:2.4);
        for(var k=0;k<8;k++){ var a=k/8*TAU; F.ball(px+Math.cos(a)*0.75, -0.05, pz+Math.sin(a)*0.75, 0.12, shade(SAND,-0.1), 'rubble'); }
        for(var e=0;e<3+(i%3);e++){ var b=e*2.1+i; F.edome(px+Math.cos(b)*0.3, -0.04, pz+Math.sin(b)*0.3, 0.1, 0.13, 0.1, 0, 0xe8e0cc, 'plaster'); }
        LOCUS.pole(F, px+0.9, pz, 1.1, 0.03, F.pick(TIMBERC)); F.box(px+0.9, 0.7, pz+0.05, 0.12, 0.38, 0.03, 0, CR, 'cloth'); }
      F.box(5.6, 0, -4.6, 0.5, 0.45, 0.5, 0, F.pick(TIMBERC), 'timber');                    /* the egg-sitter's stool */
    } });

  /* ======================== the wallow, the ring */
  function wallow(F, W, D){ F.box(0, -0.12, 0, W, 0.14, D, 0, shade(PAL.abRubble,-0.3), 'adobe');
    F.box(0, -0.06, 0, W-1.4, 0.1, D-1.4, 0, 0x5a4a38, 'adobe');
    ABYSS.sail(F, [[-W/2,2.6,-D/2],[0,2.6,-D/2],[0,2.9,D/2],[-W/2,2.9,D/2]], PAL.abSailOrange, { swoop:0.25 });
    [[-W/2,-D/2],[0,-D/2],[0,D/2],[-W/2,D/2]].forEach(function(p, i){ LOCUS.pole(F, p[0], p[1], i===2||i===3?2.9:2.6, 0.08, F.pick(TIMBERC)); }); }
  ASSET({ key:'ifr_wallow', name:'Mud wallow', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:11, d:8, h:3.2, variants:1, build:function(F){ wallow(F, 10, 7); } });
  ASSET({ key:'ifr_breaking_ring', name:'Breaking ring', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:15, d:15, h:2.4, variants:1, sim:{ activity:'TEND', capacity:3 },
    build:function(F){ var R=7;
      F.cyl(0, -0.03, 0, R, 0.05, 0, shade(SAND,-0.08), 'adobe');
      for(var k=0;k<18;k++){ var a=k/18*TAU; if(k===4) continue; LOCUS.pole(F, Math.cos(a)*R, Math.sin(a)*R, 1.5, 0.1, F.pick(TIMBERC));
        var b=(k+1)/18*TAU; if(k!==3) [0.6,1.2].forEach(function(h){ F.rod(Math.cos(a)*R,h,Math.sin(a)*R, Math.cos(b)*R,h,Math.sin(b)*R, 0.03, ROPE, 'timber'); }); }
      F.cyl(0, 0, 0, 0.18, 1.9, 0, F.pick(TIMBERC), 'timber'); F.cyl(0, 1.5, 0, 0.22, 0.1, 0, STEELDC[1], 'metal');   /* the snubbing post */
      F.box(R*Math.cos(4/18*TAU)+0.0, 0, R*Math.sin(4/18*TAU), 1.4, 1.2, 0.08, -4/18*TAU+PI/2, F.pick(PLANKC), 'plank');   /* the hurdle gate, shut */
    } });

  /* ======================== the lookout, the gate, the toll */
  ASSET({ key:'ifr_spur_post', name:'Spur lookout', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:5, d:5, h:7.6, variants:1, sim:{ activity:'GUARD', capacity:2 },
    build:function(F){ var y=5;
      [[-1.3,-1.3],[1.3,-1.3],[1.3,1.3],[-1.3,1.3]].forEach(function(p){ F.rod(p[0]*1.3,0,p[1]*1.3, p[0],y,p[1], 0.1, F.pick(PILEC), 'bark'); });
      LOCUS.deck(F, 0, 0, 3.2, 3.2, y); LOCUS.ladder(F, 0, 0, 1.75, 0, 1, y, F.pick(TIMBERC));
      LOCUS.rail(F, -1.6, -1.6, 1.6, -1.6, y, F.pick(TIMBERC), 0.9); LOCUS.rail(F, -1.6, -1.6, -1.6, 1.6, y, F.pick(TIMBERC), 0.9); LOCUS.rail(F, 1.6, -1.6, 1.6, 1.6, y, F.pick(TIMBERC), 0.9);
      sail(F, 0, 0, 3.2, 3.2, y+2.2, y+2.5, CR);
      F.cyl(1.3, y+1.0, 1.3, 0.3, 0.04, [PI/2,0.6,0], PAL.abTin, 'tinmirror');                 /* the signal mirror */
    } });
  ASSET({ key:'ifr_causeway_gate', name:'Causeway gate', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military','infrastructure'],
    w:12, d:8, h:6.4, variants:1, sim:{ activity:'GUARD', capacity:4 },
    build:function(F){
      LOCUS.deck(F, 0, 0, 3.6, 8, 0.4);
      for(var z=-3.6; z<=3.6; z+=1.2){ LOCUS.pile(F, -1.9, z, 0.4, 0.12); LOCUS.pile(F, 1.9, z, 0.4, 0.12); }
      /* two towers of stacked drums and plate, a sail on each, crimson rags across the top */
      [-1,1].forEach(function(s){ var cx=s*3.8;
        for(var r=0;r<3;r++) for(var q=0;q<4;q++) LOCUS.drum(F, cx+(q%2-0.5)*0.7, r*0.92, (Math.floor(q/2)-0.5)*0.7, F.pick(RUSTC));
        F.box(cx, 2.76, 0, 1.8, 0.1, 1.8, 0, F.pick(PLANKC), 'plank'); LOCUS.rail(F, cx-0.9, 0.9, cx+0.9, 0.9, 2.86, F.pick(TIMBERC), 0.9);
        sail(F, cx, 0, 2.2, 2.2, 5.0, 5.3, CR); });
      /* the leaves: reed mats on a salvage frame, shut across the causeway */
      [-1,1].forEach(function(s){ F.box(s*0.9, 0.4, 0, 1.75, 2.4, 0.1, 0, F.pick(REEDMATC), 'thatch'); F.box(s*0.9, 0.4+2.4, 0, 1.8, 0.1, 0.14, 0, ABYSS.rust(F), 'rust');
        F.box(s*0.9, 0.4+0.8, 0.07, 1.7, 0.1, 0.05, 0, ABYSS.rust(F), 'rust'); });
      rags(F, -3.8, 0, 3.8, 0, 3.6, 12);
      [-1,1].forEach(function(s){ F.box(s*3.8, 2.86, 0, 0.08, 0.8, 0.08, 0, F.pick(TIMBERC), 'timber'); });   /* the rag line's posts on the tower decks */
    } });
  ASSET({ key:'ifr_toll_post', name:'The Frill Toll post', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military','infrastructure'],
    w:4, d:3, h:3.6, variants:2,
    build:function(F){
      F.cyl(0, 0, 0, 0.16, 3.2, 0, CR, 'relief'); F.ball(0, 3.2, 0, 0.2, PAL.abGild, 'metal');
      for(var k=0;k<14;k++){ var a=k*2.4, h=1.4+k*0.11; F.box(Math.cos(a)*0.2, h, Math.sin(a)*0.2, 0.1, 0.36+0.1*F.rnd(), 0.03, a, k%2?CR:PAL.abSailRed, 'cloth'); }
      /* the board of red scales: shed lizard scales lacquered crimson, one for every caravan that paid */
      F.box(1.1, 1.0, 0.0, 1.3, 0.9, 0.06, 0, F.pick(PLANKC), 'plank'); F.cyl(1.1, 0, 0.0, 0.06, 1.0, 0, F.pick(TIMBERC), 'timber');
      for(var r=0;r<3;r++) for(var c=0;c<5;c++) F.edome(0.6+c*0.24, 1.15+r*0.27, 0.05, 0.08, 0.1, 0.02, 0, (r+c)%3?CR:shade(CR,0.15), 'relief');
    } });

  /* ======================== the lie-up's pieces (KCAMP.CULTURES.ifrilen: the boxes there are these sizes) */
  ASSET({ key:'ifr_lieup_sail', name:'Lie-up leader sail', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:8, d:6, h:3.2, variants:2, sim:{ activity:'SLEEP', capacity:2 },
    build:function(F){ sail(F, 0, 0, 7.6, 5.6, 2.8, 3.2, CR);
      F.box(-1.6, 0, -1.2, 2.0, 0.12, 1.0, 0, F.pick([0x8a6a48,0x6a5a48]), 'cloth'); F.box(1.4, 0, -1.2, 2.0, 0.12, 1.0, 0, F.pick([0x8a6a48,0x6a5a48]), 'cloth');
      F.box(0, 0, 1.4, 0.9, 0.45, 0.6, 0, F.pick(TIMBERC), 'timber'); LOCUS.lantern(F, 0, 2.2, 0, 0.5, 6); } });
  ASSET({ key:'ifr_hammock', name:'Lie-up hammock sail', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:4.2, d:3.2, h:2.4, variants:2, sim:{ activity:'SLEEP', capacity:2 },
    build:function(F){ sail(F, 0, 0, 4.0, 3.0, 2.2, 2.4, PAL.abSailOrange);
      [-0.7,0.7].forEach(function(z){ F.tube('canvas', [{x:-2.0, y:1.4, z:z*1.9, r:0.02},{x:0, y:0.8, z:z, r:0.33},{x:2.0, y:1.4, z:z*1.9, r:0.02}], F.pick([0xd8c8a0,0xb84a2a]), { seg:8 }); }); } });
  ASSET({ key:'ifr_take', name:'Lie-up take', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['military'],
    w:4, d:4, h:2.4, variants:2,
    build:function(F){ sail(F, 0, 0, 3.8, 3.8, 2.2, 2.4, CR);
      for(var i=0;i<5;i++) F.box(-1+(i%3)*0.9, Math.floor(i/3)*0.6, -0.4+(i%2)*0.6, 0.8, 0.58, 0.55, 0.1*i, F.pick([0xc8b088,0x9a7a52,0xd8cba8]), 'canvas');
      LOCUS.drum(F, 1.2, 0, 1.1, ABYSS.rust(F)); } });
  ASSET({ key:'ifr_picket', name:'Lie-up picket line', family:'abyss', kit:'abyss', group:ROW, culture:'eastabyss', types:['farm'],
    w:16, d:6, h:3.2, variants:1, build:function(F){ shadeLine(F, 16, 6); } });
})();
