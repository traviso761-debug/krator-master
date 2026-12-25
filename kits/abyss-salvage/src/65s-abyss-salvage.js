/* ============================== 16S. ABYSS SALVAGE — Kenshi-swamp-influenced village & suburb kit ==============================
   Compact, focused salvage-architecture kit for East Abyss hamlets, small villages, and marsh suburbs
   (Locus outer suburbs, Mungo marsh skirts, Sista Riba / Bissa / swamp hamlets).
   Uses existing Locus/Abyss material families (corrugate, rust, plank, timber, bark, dark, canvas, glowmat)
   and LOCUS / ABYSS helpers so it adds zero extra draw calls. Every asset draws in its local frame (+x right,
   +z front, y up from ground). */
reseed(658901);
(function(){
  var PI=Math.PI, TAU2=PI*2;

  function patchCol(F, i, j){
    var idx = Math.abs((i*7 + j*13 + ((F.seed||1)%11))) % 6;
    if(idx===0) return STEELDC[0];
    if(idx===1) return STEELDC[1];
    if(idx===2) return STEELDC[2];
    if(idx===3) return RUSTC[0];
    if(idx===4) return RUSTC[2];
    return PAL.abTin || STEELDC[1];
  }

  /* Watertight sloped-roof salvage cabin (shed / mono-pitch): walls rise flush from y0 up to the exact roof plane
     (zero triangular air gaps!), framed with rusted corner angle-iron straps, timber rafter tails, and double-sided
     overhanging corrugated roof sheet (`slopeAxis`: 'z' slopes high-back hB -> low-front hF; '-z' low-back -> high-front;
     'x' high-left hB -> low-right hF; '-x' low-left -> high-right). */
  function swampShedBox(F, cx, y0, cz, W, D, hLow, hHigh, slopeAxis, wallCol, roofCol, opt){
    opt = opt || {};
    var x0 = cx - W*0.5, x1 = cx + W*0.5, z0 = cz - D*0.5, z1 = cz + D*0.5;
    var ovX = opt.ovX == null ? 0.52 : opt.ovX, ovZ = opt.ovZ == null ? 0.56 : opt.ovZ;
    var famW = opt.wallFam || 'corrugate', famR = opt.roofFam || 'corrugate';
    var trimC = opt.trimCol || STEELDC[0], raftC = opt.raftCol || TIMBERC[1];
    function roofY(x, z){
      if(slopeAxis === '-z'){ var tz = (z - z0) / Math.max(0.1, D); return y0 + hLow + (hHigh - hLow) * tz; }
      if(slopeAxis === 'x'){ var tx = (x1 - x) / Math.max(0.1, W); return y0 + hLow + (hHigh - hLow) * tx; }
      if(slopeAxis === '-x'){ var tx2 = (x - x0) / Math.max(0.1, W); return y0 + hLow + (hHigh - hLow) * tx2; }
      var tz0 = (z1 - z) / Math.max(0.1, D); return y0 + hLow + (hHigh - hLow) * tz0;
    }
    var y00 = roofY(x0, z0), y10 = roofY(x1, z0), y11 = roofY(x1, z1), y01 = roofY(x0, z1);
    if(opt.openFront !== true){
      F.quad(famW, [x0,y0,z1], [x1,y0,z1], [x1,y11,z1], [x0,y01,z1], wallCol, [0,0,1]);
    }
    if(opt.openBack !== true){
      F.quad(famW, [x1,y0,z0], [x0,y0,z0], [x0,y00,z0], [x1,y10,z0], shade(wallCol,-0.06), [0,0,-1]);
    }
    if(opt.openLeft !== true){
      F.quad(famW, [x0,y0,z0], [x0,y0,z1], [x0,y01,z1], [x0,y00,z0], shade(wallCol,-0.03), [-1,0,0]);
    }
    if(opt.openRight !== true){
      F.quad(famW, [x1,y0,z1], [x1,y0,z0], [x1,y10,z0], [x1,y11,z1], shade(wallCol,-0.03), [1,0,0]);
    }
    /* Solid ceiling soffit / interior darkness floor so open doorways never see up to empty sky */
    F.quad('dark', [x0+0.08,y0+0.02,z0+0.08], [x1-0.08,y0+0.02,z0+0.08], [x1-0.08,y0+0.02,z1-0.08], [x0+0.08,y0+0.02,z1-0.08], ROOMC, [0,1,0]);
    /* Corner rusted angle-iron posts meeting exact roof corners */
    [[x0,z0,y00],[x1,z0,y10],[x1,z1,y11],[x0,z1,y01]].forEach(function(c){
      F.box(c[0], y0, c[1], 0.14, Math.max(0.2, c[2]-y0), 0.14, 0, trimC, 'rust');
    });
    /* Overhanging roof plane (top + underside + perimeter fascia beams + timber rafters) */
    var rx0 = x0 - ovX, rx1 = x1 + ovX, rz0 = z0 - ovZ, rz1 = z1 + ovZ, thk = 0.09;
    var r00 = roofY(rx0, rz0), r10 = roofY(rx1, rz0), r11 = roofY(rx1, rz1), r01 = roofY(rx0, rz1);
    F.quad(famR, [rx0,r00+thk,rz0], [rx1,r10+thk,rz0], [rx1,r11+thk,rz1], [rx0,r01+thk,rz1], roofCol, [0,1,0]);
    F.quad(famR, [rx0,r00,rz0], [rx0,r01,rz1], [rx1,r11,rz1], [rx1,r10,rz0], shade(roofCol,-0.22), [0,-1,0]);
    F.beam(rx0,r00+thk*0.5,rz0, rx1,r10+thk*0.5,rz0, thk, 0.11, trimC, 'rust');
    F.beam(rx0,r01+thk*0.5,rz1, rx1,r11+thk*0.5,rz1, thk, 0.11, trimC, 'rust');
    F.beam(rx0,r00+thk*0.5,rz0, rx0,r01+thk*0.5,rz1, 0.11, thk, trimC, 'rust');
    F.beam(rx1,r10+thk*0.5,rz0, rx1,r11+thk*0.5,rz1, 0.11, thk, trimC, 'rust');
    var nR = Math.max(3, Math.round(W / 1.8));
    for(var ri=0; ri<=nR; ri++){
      var rpx = x0 + (W * ri) / nR;
      F.beam(rpx, roofY(rpx, rz0)-0.05, rz0+0.06, rpx, roofY(rpx, rz1)-0.05, rz1-0.06, 0.07, 0.09, raftC, 'timber');
    }
  }

  /* Watertight gabled salvage cabin: solid walls to y0+hEave, closed triangular corrugated gable pediments to y0+hEave+rise,
     exposed ridge beam & purlins, and double-sided overhanging pitched roof sheets (`ridgeAlongX`: true => ridge runs along X). */
  function swampGableBox(F, cx, y0, cz, W, D, hEave, rise, ridgeAlongX, wallCol, roofCol, opt){
    opt = opt || {};
    var x0 = cx - W*0.5, x1 = cx + W*0.5, z0 = cz - D*0.5, z1 = cz + D*0.5;
    var ye = y0 + hEave, yr = ye + rise, ov = opt.ov == null ? 0.54 : opt.ov, thk = 0.09;
    var famW = opt.wallFam || 'corrugate', famR = opt.roofFam || 'corrugate';
    var trimC = opt.trimCol || STEELDC[0], raftC = opt.raftCol || TIMBERC[1];
    if(opt.noBody !== true){
      F.box(cx, y0, cz, W, hEave, D, 0, wallCol, famW);
      [[x0,z0],[x1,z0],[x1,z1],[x0,z1]].forEach(function(c){ F.box(c[0], y0, c[1], 0.14, hEave, 0.14, 0, trimC, 'rust'); });
    }
    if(ridgeAlongX !== false){
      /* Triangular gable pediments on -x and +x */
      if(opt.noBody !== true){
        F.tri(famW, [x0,ye,z0], [x0,ye,z1], [x0,yr,cz], shade(wallCol,-0.04), [-1,0,0]);
        F.tri(famW, [x1,ye,z1], [x1,ye,z0], [x1,yr,cz], shade(wallCol,-0.04), [1,0,0]);
      }
      var dz = D*0.5 + ov, drop = rise * (ov / Math.max(0.2, D*0.5)), yeOut = ye - drop;
      var rx0 = x0 - ov*0.85, rx1 = x1 + ov*0.85;
      /* Front (+z) & Back (-z) slopes (top + underside + bargeboards + ridge cap) */
      F.quad(famR, [rx0,yr+thk,cz], [rx1,yr+thk,cz], [rx1,yeOut+thk,cz+dz], [rx0,yeOut+thk,cz+dz], roofCol, [0,1,0.35]);
      F.quad(famR, [rx0,yr,cz], [rx0,yeOut,cz+dz], [rx1,yeOut,cz+dz], [rx1,yr,cz], shade(roofCol,-0.22), [0,-1,-0.35]);
      F.quad(famR, [rx1,yr+thk,cz], [rx0,yr+thk,cz], [rx0,yeOut+thk,cz-dz], [rx1,yeOut+thk,cz-dz], shade(roofCol,-0.04), [0,1,-0.35]);
      F.quad(famR, [rx1,yr,cz], [rx1,yeOut,cz-dz], [rx0,yeOut,cz-dz], [rx0,yr,cz], shade(roofCol,-0.22), [0,-1,0.35]);
      F.beam(rx0, yr+thk+0.02, cz, rx1, yr+thk+0.02, cz, 0.16, 0.10, trimC, 'rust');
      [rx0+0.04, rx1-0.04].forEach(function(bx){
        F.beam(bx, yr+0.03, cz, bx, yeOut+0.03, cz+dz, 0.09, 0.12, raftC, 'timber');
        F.beam(bx, yr+0.03, cz, bx, yeOut+0.03, cz-dz, 0.09, 0.12, raftC, 'timber');
      });
    } else {
      /* Ridge runs along Z: triangular gable pediments on +z (front) and -z (back) */
      if(opt.noBody !== true){
        F.tri(famW, [x0,ye,z1], [x1,ye,z1], [cx,yr,z1], wallCol, [0,0,1]);
        F.tri(famW, [x1,ye,z0], [x0,ye,z0], [cx,yr,z0], shade(wallCol,-0.04), [0,0,-1]);
      }
      var dx = W*0.5 + ov, dropX = rise * (ov / Math.max(0.2, W*0.5)), yeOutX = ye - dropX;
      var rz0 = z0 - ov*0.85, rz1 = z1 + ov*0.85;
      F.quad(famR, [cx,yr+thk,rz1], [cx,yr+thk,rz0], [cx+dx,yeOutX+thk,rz0], [cx+dx,yeOutX+thk,rz1], roofCol, [0.35,1,0]);
      F.quad(famR, [cx,yr,rz1], [cx+dx,yeOutX,rz1], [cx+dx,yeOutX,rz0], [cx,yr,rz0], shade(roofCol,-0.22), [-0.35,-1,0]);
      F.quad(famR, [cx,yr+thk,rz0], [cx,yr+thk,rz1], [cx-dx,yeOutX+thk,rz1], [cx-dx,yeOutX+thk,rz0], shade(roofCol,-0.04), [-0.35,1,0]);
      F.quad(famR, [cx,yr,rz0], [cx-dx,yeOutX,rz0], [cx-dx,yeOutX,rz1], [cx,yr,rz1], shade(roofCol,-0.22), [0.35,-1,0]);
      F.beam(cx, yr+thk+0.02, rz0, cx, yr+thk+0.02, rz1, 0.16, 0.10, trimC, 'rust');
      [rz0+0.04, rz1-0.04].forEach(function(bz){
        F.beam(cx, yr+0.03, bz, cx+dx, yeOutX+0.03, bz, 0.09, 0.12, raftC, 'timber');
        F.beam(cx, yr+0.03, bz, cx-dx, yeOutX+0.03, bz, 0.09, 0.12, raftC, 'timber');
      });
    }
  }

  /* Lapped riveted-plate saucer dome on ABYSS.grid, centred at (cx, cy, cz), base radius R, height H. */
  function swampDome(F, cx, cy, cz, R, H, rings, segs){
    rings = rings || 6; segs = segs || 16;
    var TOP = PI*0.5*0.94;
    function pt(a, b, k){ var rad = R*Math.cos(a)*k, yy = H*Math.sin(a)*k; return [cx+Math.cos(b)*rad, cy+yy, cz+Math.sin(b)*rad]; }
    function hint(p){ return [(p[0]-cx)/(R*R), (p[1]-cy)/(H*H), (p[2]-cz)/(R*R)]; }
    for(var r=0; r<rings; r++) for(var s=0; s<segs; s++){
      var a0=(r/rings)*TOP, a1=((r+1)/rings)*TOP, b0=(s/segs)*TAU2, b1=((s+1)/segs)*TAU2;
      var k = 1 + 0.015*((r+s)%2), P=[], U=[], h=(r*7+s*3+((F.seed||1)%5))%2;
      for(var i=0; i<=2; i++){ var rowP=[], rowU=[]; for(var j=0; j<=2; j++){
        rowP.push(pt(a0+(a1-a0)*i/2, b0+(b1-b0)*j/2, k)); rowU.push([0.5*h + 0.25*j, 0.5*((r+s)%2) + 0.25*i]); }
        P.push(rowP); U.push(rowU); }
      ABYSS.grid(F, 'rust', P, patchCol(F, r, s), { uv:U, hint:hint, under:STEELDC[0] });
    }
    for(var m=0; m<segs; m+=2){
      var bm=(m/segs)*TAU2;
      for(var q=0; q<rings; q++){
        var p0=pt((q/rings)*TOP, bm, 1.03), p1=pt(((q+1)/rings)*TOP, bm, 1.03);
        F.rod(p0[0],p0[1],p0[2], p1[0],p1[1],p1[2], 0.05, STEELDC[0], 'rust');
      }
    }
    F.cyl(cx, cy+0.02, cz, R-0.04, 0.10, 0, PLANKC[1], 'plank');                                   /* the floor, and the hoop round its foot */
    for(var hp=0; hp<segs; hp++){ var h0=(hp/segs)*TAU2, h1=((hp+1)/segs)*TAU2; F.beam(cx+Math.cos(h0)*(R+0.05), cy+0.19, cz+Math.sin(h0)*(R+0.05), cx+Math.cos(h1)*(R+0.05), cy+0.19, cz+Math.sin(h1)*(R+0.05), 0.14, 0.34, STEELDC[0], 'rust'); }
    var top=pt(TOP, 0, 1);
    F.cyl(cx, top[1]-0.12, cz, Math.max(0.5, R*0.2), 0.5, 0, STEELDC[0], 'rust');
  }

  /* Tall ring of cross-braced stilts supporting a circular catwalk deck at y = deckY */
  function stiltRing(F, R, deckY, nPosts, stairZ){
    var pCol = F.pick(PILEC), bCol = F.pick(TIMBERC), dkCol = F.pick(PLANKC);
    F.cyl(0, deckY-0.18, 0, R+0.95, 0.22, 0, dkCol, 'plank');
    F.cyl(0, deckY-0.36, 0, R+1.05, 0.16, 0, STEELDC[0], 'rust');
    var pts = [];
    for(var i=0; i<nPosts; i++){
      var a = (i / nPosts) * TAU2;
      var px = Math.cos(a)*(R+0.55), pz = Math.sin(a)*(R+0.55);
      pts.push([px, pz, a]);
      LOCUS.pile(F, px, pz, deckY, 0.15, pCol);
      if(i%2===0) LOCUS.pile(F, Math.cos(a)*(R*0.52), Math.sin(a)*(R*0.52), deckY, 0.17, pCol);
    }
    var midY = deckY * 0.48;
    for(var j=0; j<nPosts; j++){
      var A = pts[j], B = pts[(j+1)%nPosts];
      F.beam(A[0], midY, A[1], B[0], midY, B[1], 0.10, 0.12, bCol, 'timber');
      if(j%2===0) F.beam(A[0], 0.4, A[1], B[0], deckY-0.3, B[1], 0.08, 0.10, bCol, 'timber');
      if(!(A[1] > R*0.75 && B[1] > R*0.75 && Math.abs(A[0]+B[0]) < 3.0)){
        LOCUS.rail(F, A[0]*1.03, A[1]*1.03, B[0]*1.03, B[1]*1.03, deckY, bCol, 0.95);
      }
    }
    LOCUS.stair(F, 0, stairZ+deckY*1.15, 0, -1, deckY, 1.8, dkCol);
  }

  /* Cross-braced rectangular stilt frame + plank deck + front stair */
  function stiltDeck(F, W, D, deckY, stairW, stairX){
    var pCol = F.pick(PILEC), bCol = F.pick(TIMBERC), dkCol = F.pick(PLANKC);
    var nx = Math.max(2, Math.round(W/3.0)), nz = Math.max(2, Math.round(D/3.0));
    LOCUS.pileGrid(F, -W/2+0.4, W/2-0.4, -D/2+0.4, D/2-0.4, nx, nz, deckY, { r:0.15, col:pCol });
    var my = deckY * 0.46;
    F.beam(-W/2+0.4, my, -D/2+0.4, W/2-0.4, my, -D/2+0.4, 0.10, 0.12, bCol, 'timber');
    F.beam(-W/2+0.4, my,  D/2-0.4, W/2-0.4, my,  D/2-0.4, 0.10, 0.12, bCol, 'timber');
    F.beam(-W/2+0.4, my, -D/2+0.4, -W/2+0.4, my, D/2-0.4, 0.10, 0.12, bCol, 'timber');
    F.beam( W/2-0.4, my, -D/2+0.4,  W/2-0.4, my, D/2-0.4, 0.10, 0.12, bCol, 'timber');
    F.beam(-W/2+0.4, 0.3, D/2-0.4, W/2-0.4, deckY-0.3, D/2-0.4, 0.08, 0.09, bCol, 'timber');
    LOCUS.deck(F, 0, 0, W+0.8, D+0.8, deckY, dkCol);
    LOCUS.stair(F, stairX || 0, D/2+0.4+deckY*1.15, 0, -1, deckY, stairW || 1.4, dkCol);
  }

  /* 1. Large Kenshi-style patchwork saucer dome hall on stilts */
  ASSET({ key:'swamp_dome_hall', name:'Swamp salvage dome hall', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['civic'],
    w:18, d:18, h:9.5, variants:2,
    build:function(F){
      var deckY = 3.1, R = 6.8, H = 4.6;
      stiltRing(F, R, deckY, 18, R+0.9);
      swampDome(F, 0, deckY, 0, R, H, 6, 18);
      /* Collared gabled iron airlock vestibule facing +z */
      swampGableBox(F, 0, deckY, R-0.45, 3.1, 1.55, 2.45, 0.46, false, STEELDC[0], RUSTC[0], { ov:0.24, wallFam:'rust', roofFam:'rust' });
      F.door(0, R+0.34, 0, 1, 1.7, 2.15, PLANKC[3], deckY);
      [-1.9, 1.9].forEach(function(bx){
        F.cyl(bx, deckY, R+0.45, 0.16, 0.85, 0, STEELDC[0], 'rust');
        F.lamp(bx, deckY+1.05, R+0.45, 0.85, 11);
      });
      F.cyl(0, deckY+H, 0, 0.08, 2.6, 0, STEELDC[1], 'rust');
      F.box(0, deckY+H+2.2, 0, 1.2, 0.12, 0.12, 0.4, STEELDC[2], 'rust');
      [-1,1].forEach(function(s){
        F.rod(0, deckY+H+2.1, 0, s*R*0.65, deckY+H*0.55, 0, 0.025, STEELDC[0], 'rust');
        F.cyl(s*2.2, deckY+H*0.76, -1.2, 0.65, 0.45, [0.25,0,s*0.2], RUSTC[1], 'rust');
      });
    }
  });

  /* 2. Swamp tavern dome ("Dancing Skeleton" style signboard + warm braziers) */
  ASSET({ key:'swamp_tavern_dome', name:'Swamp stilt tavern dome', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['tavern/inn'],
    w:16, d:16, h:9.2, variants:2,
    build:function(F){
      var deckY = 3.0, R = 6.0, H = 4.2;
      stiltRing(F, R, deckY, 16, R+0.85);
      swampDome(F, 0, deckY, 0, R, H, 6, 16);
      swampGableBox(F, 0, deckY, R-0.4, 2.9, 1.45, 2.35, 0.42, false, STEELDC[0], RUSTC[1], { ov:0.22, wallFam:'rust', roofFam:'rust' });
      F.door(0, R+0.34, 0, 1, 1.6, 2.1, PLANKC[2], deckY);
      F.box(0, deckY+2.9, R+0.12, 2.1, 1.15, 0.14, 0, TIMBERC[0], 'timber');
      F.box(0, deckY+2.98, R+0.20, 1.85, 0.92, 0.06, 0, PAL.abBrightYellow || PAL.glowWarm, 'glowmat');
      [-2.1, 2.1].forEach(function(bx){
        F.cyl(bx, deckY, R+0.4, 0.14, 1.1, 0, STEELDC[0], 'rust');
        F.cone(bx, deckY+1.1, R+0.4, 0.18, 0.38, 0, PAL.flare, 'glowmat');
        F.lamp(bx, deckY+1.3, R+0.4, 1.0, 13);
      });
      LOCUS.drum(F, -R*0.65, deckY, R*0.45, RUSTC[0], false, 0);
      LOCUS.drum(F, -R*0.52, deckY, R*0.58, RUSTC[2], true, 0.6);
    }
  });

  /* 3. Small circular swamp pod hut on tall stilts (fixed pitched gable entry hood) */
  ASSET({ key:'swamp_pod_hut', name:'Swamp stilt pod hut', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['single-family dwelling'],
    w:10, d:10, h:7.2, variants:3,
    build:function(F){
      var deckY = 2.6, R = 3.3, H = 3.1;
      stiltRing(F, R, deckY, 10, R+0.8);
      swampDome(F, 0, deckY, 0, R, H, 5, 12);
      /* True pitched gable entry hood (closed pediment, zero flat coplanar slabs) */
      swampGableBox(F, 0, deckY, R-0.3, 2.05, 1.30, 2.0, 0.44, false, patchCol(F, 2, 1), RUSTC[1], { ov:0.24 });
      F.door(0, R+0.36, 0, 1, 1.1, 1.85, PLANKC[3], deckY);
      F.cyl(0.4, deckY+H-0.2, -0.4, 0.14, 1.1, 0, STEELDC[0], 'rust');
      F.cone(0.4, deckY+H+0.9, -0.4, 0.28, 0.22, 0, RUSTC[0], 'rust');
      F.lamp(0, deckY+2.3, R+0.6, 0.55, 8);
    }
  });

  /* 4. Elevated lean-to patchwork salvage shack (closed trapezoidal shed walls meeting roof 100% flush) */
  ASSET({ key:'swamp_shack_a', name:'Swamp salvage lean-to shack', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['single-family dwelling'],
    w:11, d:10, h:6.4, variants:3,
    build:function(F){
      var deckY = 2.3, W = 7.4, D = 5.6;
      stiltDeck(F, W+1.2, D+1.6, deckY, 1.2);
      /* Shed cabin sloping cleanly from high front (+z: 3.10 m) down to low back (-z: 2.38 m) with zero wall-roof gap */
      swampShedBox(F, 0, deckY, -0.4, W, D, 2.38, 3.10, '-z', patchCol(F, 1, 2), patchCol(F, 4, 1), { ovX:0.52, ovZ:0.58 });
      /* Lapped patchwork salvage sheets pinned onto the walls */
      F.box(-W*0.26, deckY+0.12, -0.4+D/2+0.04, W*0.40, 2.35, 0.06, 0, patchCol(F, 3, 4), 'corrugate');
      F.box( W*0.28, deckY+0.12, -0.4-D/2-0.04, W*0.36, 1.95, 0.06, 0, RUSTC[1], 'rust');
      F.door(0.6, -0.4+D/2+0.05, 0, 1, 1.05, 1.95, PLANKC[2], deckY);
      LOCUS.shutterWin(F, -1.8, deckY+1.55, -0.4+D/2+0.05, 0, 1, 1.0, 0.85);
      LOCUS.rail(F, -W/2-0.4, D/2+0.9, -0.8, D/2+0.9, deckY, F.pick(TIMBERC), 0.9);
      LOCUS.rail(F,  0.8, D/2+0.9,  W/2+0.4, D/2+0.9, deckY, F.pick(TIMBERC), 0.9);
      F.cyl(W/2-0.6, deckY+2.35, -D/2+0.4, 0.14, 1.65, 0, STEELDC[0], 'rust');
      F.cone(W/2-0.6, deckY+4.0, -D/2+0.4, 0.28, 0.22, 0, RUSTC[0], 'rust');
      F.lamp(0.6, deckY+2.35, D/2+0.2, 0.55, 8);
    }
  });

  /* 5. Double-bay elevated swamp stilt house (exact piece from user screenshot — closed shed & side-shed roofs, zero gap!) */
  ASSET({ key:'swamp_shack_b', name:'Swamp double-bay stilt house', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['single-family dwelling'],
    w:13, d:10, h:6.8, variants:3,
    build:function(F){
      var deckY = 2.4, W = 9.4, D = 5.8;
      stiltDeck(F, W+1.2, D+1.8, deckY, 1.3);
      var bCol = F.pick(TIMBERC);
      /* Main left bay: high-back/low-front OR high-left/low-front closed shed cabin — walls meet roof plane 100% flush! */
      swampShedBox(F, -1.55, deckY, -0.35, 5.5, D, 2.65, 3.32, '-z', patchCol(F, 0, 3), STEELDC[1], { ovX:0.46, ovZ:0.55 });
      /* Lower right side-wing bay tucked cleanly into the main bay's flank, sloping outward toward +x */
      swampShedBox(F,  2.85, deckY, -0.20, 3.6, D-0.6, 2.18, 2.68, 'x', patchCol(F, 2, 5), RUSTC[0], { ovX:0.44, ovZ:0.46 });
      /* Salvage patch plates & perimeter deck rails */
      F.box(-2.9, deckY+0.15, -0.35-D/2-0.04, 2.2, 2.1, 0.06, 0, RUSTC[2], 'rust');
      F.door(-1.15, -0.35+D/2+0.05, 0, 1, 1.1, 1.95, PLANKC[3], deckY);
      F.door( 2.85, -0.20+(D-0.6)/2+0.05, 0, 1, 0.95, 1.85, PLANKC[1], deckY);
      LOCUS.shutterWin(F, -3.05, deckY+1.55, -0.35+D/2+0.05, 0, 1, 0.95, 0.85);
      LOCUS.shutterWin(F,  4.65, deckY+1.42, -0.20, 1, 0, 0.90, 0.78);
      LOCUS.rail(F, -W/2-0.5, D/2+1.0, -0.9, D/2+1.0, deckY, bCol, 0.92);
      LOCUS.rail(F,  0.9, D/2+1.0,  W/2+0.5, D/2+1.0, deckY, bCol, 0.92);
      LOCUS.rail(F, -W/2-0.5, -D/2-0.9, -W/2-0.5, D/2+1.0, deckY, bCol, 0.92);
      LOCUS.drum(F, -W/2+0.2, deckY, D/2+0.45, STEELDC[2], false, 0);
      F.cyl(-3.4, deckY+2.65, -2.4, 0.13, 1.45, 0, STEELDC[0], 'rust');
      F.lamp(0.8, deckY+2.3, D/2+0.2, 0.6, 9);
    }
  });

  /* 6. Elevated salvage iron workshop with conical flue & exhaust pipes (closed shed walls + hoist beam) */
  ASSET({ key:'swamp_workshop', name:'Swamp salvage workshop', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['market/shop'],
    w:14, d:11, h:7.8, variants:2,
    build:function(F){
      var deckY = 2.5, W = 10.0, D = 6.2;
      stiltDeck(F, W+1.4, D+1.6, deckY, 1.6);
      swampShedBox(F, 0, deckY, -0.4, W, D, 2.75, 3.35, '-z', patchCol(F, 1, 0), STEELDC[0], { ovX:0.50, ovZ:0.55 });
      /* Conical furnace flue hood seated flush through roof slope */
      F.cyl(3.2, deckY+2.85, -0.6, 1.45, 0.65, 0, STEELDC[1], 'rust');
      F.cone(3.2, deckY+3.45, -0.6, 1.35, 1.75, 0, STEELDC[0], 'rust');
      F.cyl(3.2, deckY+5.05, -0.6, 0.34, 0.95, 0, RUSTC[0], 'rust');
      /* Triple exhaust stacks seated cleanly into back roof slope */
      [-2.8, -1.4, 0.0].forEach(function(vx){
        F.cyl(vx, deckY+2.72, -1.6, 0.16, 1.45, 0, STEELDC[1], 'rust');
        F.box(vx, deckY+4.15, -1.6, 0.55, 0.12, 0.38, 0, RUSTC[1], 'rust');
      });
      /* Projecting iron hoist beam over front deck */
      F.beam(2.4, deckY+3.18, 1.8, 2.4, deckY+3.18, 3.85, 0.12, 0.16, STEELDC[1], 'rust');
      F.rod(2.4, deckY+3.12, 3.65, 2.4, deckY+2.35, 3.65, 0.022, STEELDC[2], 'rust');
      F.door(2.4, -0.4+D/2+0.05, 0, 1, 1.35, 2.05, PLANKC[3], deckY);
      LOCUS.shutterWin(F, -2.2, deckY+1.6, -0.4+D/2+0.05, 0, 1, 1.6, 0.95);
      LOCUS.drum(F, -4.4, deckY, D/2+0.45, RUSTC[0], false, 0);
      LOCUS.drum(F, -3.5, deckY, D/2+0.45, STEELDC[1], false, 0);
      F.lamp(2.4, deckY+2.5, D/2+0.25, 0.75, 10);
    }
  });

  /* 7. Tall windowless ribbed iron stronghouse / storehouse (with pitched armored ridge roof & cornice) */
  ASSET({ key:'swamp_storehouse', name:'Swamp iron stronghouse', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['industry'],
    w:11, d:11, h:7.8, variants:2,
    build:function(F){
      var W = 8.4, D = 7.6, H = 5.4;
      F.box(0, 0, 0, W+0.8, 0.9, D+0.8, 0, PAL.abRubble || STEELDC[0], 'rubble');
      swampGableBox(F, 0, 0.85, 0, W, D, H, 0.65, true, STEELDC[0], STEELDC[1], { ov:0.36, roofFam:'rust' });
      for(var ix=-3; ix<=3; ix++){
        var rx = ix * (W/7.2);
        F.box(rx, 0.85,  D/2+0.12, 0.24, H+0.08, 0.26, 0, STEELDC[1], 'rust');
        F.box(rx, 0.85, -D/2-0.12, 0.24, H+0.08, 0.26, 0, STEELDC[1], 'rust');
      }
      for(var iz=-2; iz<=2; iz++){
        var rz = iz * (D/5.2);
        F.box(-W/2-0.12, 0.85, rz, 0.26, H+0.08, 0.24, 0, RUSTC[0], 'rust');
        F.box( W/2+0.12, 0.85, rz, 0.26, H+0.08, 0.24, 0, RUSTC[0], 'rust');
      }
      F.box(0, 0.85, D/2-0.08, 2.2, 2.55, 0.55, 0, RUSTC[0], 'rust');
      F.door(0, D/2+0.20, 0, 1, 1.35, 2.1, STEELDC[2], 0.9);
      LOCUS.stair(F, 0, D/2+0.4+0.9*1.15, 0, -1, 0.9, 1.5, PLANKC[2]);
      F.cyl(W/2-0.8, 0.85+H+0.2, -D/2+1.0, 0.18, 1.15, 0, STEELDC[1], 'rust');
      F.lamp(0, 3.6, D/2+0.45, 0.65, 9);
    }
  });

  /* 8. Timber-and-iron stilt marsh watch-gate */
  ASSET({ key:'swamp_gatehouse', name:'Swamp stilt watch-gate', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['military'],
    w:12, d:10, h:9.5, variants:2,
    build:function(F){
      var deckY = 2.8, W = 7.2, D = 5.2;
      /* a deck on two rows of piles with the road clear between them (5.8 m, 2.6 m high) and its stair at one side */
      var pCol = F.pick(PILEC), bCol = F.pick(TIMBERC), dkCol = F.pick(PLANKC), gx = (W+1.6)/2-0.4, gz = (D+1.6)/2-0.4;
      [-1, 1].forEach(function(s){
        [-gz, 0, gz].forEach(function(z){ LOCUS.pile(F, s*gx, z, deckY, 0.17, pCol); });
        F.beam(s*gx, deckY*0.46, -gz, s*gx, deckY*0.46, gz, 0.10, 0.12, bCol, 'timber');
        F.beam(s*gx, 0.3, -gz, s*gx, deckY-0.3, gz, 0.08, 0.09, bCol, 'timber');
      });
      LOCUS.deck(F, 0, 0, W+2.4, D+2.4, deckY, dkCol);
      LOCUS.stair(F, 3.0, (D+1.6)/2+0.4+deckY*1.15, 0, -1, deckY, 1.5, dkCol);
      [-1, 1].forEach(function(s){
        F.box(s*(W/2+1.2), 0.2, 0, 2.2, 4.4, 0.45, 0, patchCol(F, s+2, 1), 'corrugate');
        F.cyl(s*(W/2+2.1), 0, 0, 0.18, 5.2, 0, F.pick(PILEC), 'bark');
        F.beam(s*(W/2+2.05), 0.4, -1.3, s*(W/2+2.05), 3.2, 0, 0.10, 0.12, TIMBERC[1], 'timber');
      });
      F.box(0, deckY, 0, W-1.2, 3.0, D-1.0, 0, STEELDC[0], 'corrugate');
      LOCUS.deck(F, 0, 0, W-0.4, D-0.2, deckY+3.08, PLANKC[2]);
      LOCUS.rail(F, -(W-0.6)/2, -(D-0.4)/2,  (W-0.6)/2, -(D-0.4)/2, deckY+3.08, TIMBERC[0], 1.0);
      LOCUS.rail(F, -(W-0.6)/2,  (D-0.4)/2,  (W-0.6)/2,  (D-0.4)/2, deckY+3.08, TIMBERC[0], 1.0);
      LOCUS.rail(F,  (W-0.6)/2, -(D-0.4)/2,  (W-0.6)/2,  (D-0.4)/2, deckY+3.08, TIMBERC[0], 1.0);
      LOCUS.ladder(F, -(W-0.8)/2-0.2, deckY, 0, -1, 0, 3.08, TIMBERC[1]);
      /* Slanted tin canopy over crow's-nest lookout */
       [-1,1].forEach(function(sx){ [-1,1].forEach(function(sz){
        F.cyl(sx*(W-1.6)/2, deckY+3.08, sz*(D-1.4)/2, 0.06, 2.15+(sz<0?0.32:0), 0, TIMBERC[1], 'timber');
      }); });
      F.quad('corrugate', [-(W-0.8)/2,deckY+5.55,-(D-0.6)/2], [(W-0.8)/2,deckY+5.55,-(D-0.6)/2], [(W-0.8)/2,deckY+5.20,(D-0.6)/2], [-(W-0.8)/2,deckY+5.20,(D-0.6)/2], RUSTC[0], [0,1,0]);
      F.quad('corrugate', [-(W-0.8)/2,deckY+5.49,-(D-0.6)/2], [-(W-0.8)/2,deckY+5.14,(D-0.6)/2], [(W-0.8)/2,deckY+5.14,(D-0.6)/2], [(W-0.8)/2,deckY+5.49,-(D-0.6)/2], STEELDC[0], [0,-1,0]);
      F.door(0, (D-1.0)/2+0.06, 0, 1, 1.3, 2.0, PLANKC[3], deckY);
      F.lamp(0, deckY+5.0, (D-1.2)/2, 0.9, 14);
    }
  });

  /* 9. Swamp Salvage Sump Pit & Mire Pump-Ring (full quality overhaul: cofferdam ring, radial catwalk, wind-rotor dredge & settling tanks) */
  ASSET({ key:'swamp_paddy_ring', name:'Swamp salvage sump pit', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['farm','industry'],
    w:18, d:18, h:6.8, variants:2,
    build:function(F){
      var R = 6.8, H = 2.15, n = 20, pCol = F.pick(PILEC), dkCol = F.pick(PLANKC), tmCol = F.pick(TIMBERC);
      /* Sheet-pile corrugated iron & heavy-timber cofferdam wall + diagonal raker shores + iron tension hoops */
      for(var i=0; i<n; i++){
        var a = (i/n)*TAU2, a2 = ((i+1)/n)*TAU2;
        var ax = Math.cos(a)*R, az = Math.sin(a)*R, bx = Math.cos(a2)*R, bz = Math.sin(a2)*R;
        LOCUS.pile(F, ax, az, H+0.55, 0.16, pCol);
        var mx = (ax+bx)*0.5, mz = (az+bz)*0.5, L = Math.hypot(bx-ax, bz-az)+0.06, yaw = Math.atan2(bx-ax, bz-az)+PI*0.5;
        F.box(mx, 0, mz, L, H, 0.20, yaw, i%2===0?STEELDC[0]:RUSTC[0], 'corrugate');
        F.box(mx, 0, mz, L*0.96, H-0.08, 0.24, yaw, dkCol, 'plank');
        if(i%2===0 && !(az > R*0.8 && Math.abs(ax) < 2.2)){
          var nx = Math.cos(a), nz = Math.sin(a);
          F.beam(ax+nx*0.12, H*0.72, az+nz*0.12, ax+nx*1.35, 0.05, az+nz*1.35, 0.11, 0.13, tmCol, 'timber');
        }
      }
      /* Double exterior iron tension bands clamping the cofferdam */
      F.lathe('rust', 0, 0, [[R+0.13, 0.55], [R+0.13, 0.67]], STEELDC[1], { seg:n });
      F.lathe('rust', 0, 0, [[R+0.13, 1.48], [R+0.13, 1.60]], STEELDC[1], { seg:n });
      /* Complete 4-face ('tbio' including inner riser!) plank walkway ring + outer guardrail */
      F.sector('plank', 0, 0, R-1.35, R+0.16, 0, TAU2, H-0.16, H, dkCol, { faces:'tbio', step:1.2 });
      for(var r=0; r<n; r++){
        var ra0 = (r/n)*TAU2, ra1 = ((r+1)/n)*TAU2;
        if(!(Math.sin((ra0+ra1)*0.5) > 0.88)) LOCUS.rail(F, Math.cos(ra0)*(R+0.06), Math.sin(ra0)*(R+0.06), Math.cos(ra1)*(R+0.06), Math.sin(ra1)*(R+0.06), H, tmCol, 0.92);
      }
      /* Dark slick mire & sump basin floor + concentric weir baffle ring + submerged filter cages */
      F.cyl(0, 0.02, 0, R-0.15, 0.26, 0, OILC[0], 'adobe');
      F.sector('rust', 0, 0, 3.05, 3.22, 0, TAU2, 0.24, 0.72, STEELDC[0], { faces:'tbio', step:1.1 });
      [1.1, 2.7, 4.4].forEach(function(ca){
        var cx = Math.cos(ca)*4.3, cz = Math.sin(ca)*4.3;
        F.box(cx, 0.24, cz, 1.15, 0.68, 0.95, ca, RUSTC[1], 'rust');
        F.cyl(cx, 0.92, cz, 0.18, 0.24, 0, STEELDC[2], 'rust');
      });
      /* Radial service catwalk bridge from -z walkway to central sump pump island + service ladder down into sump */
      F.cyl(0, 0.24, 0, 1.65, H-0.36, 0, PAL.abRubble || STEELDC[0], 'rubble');
      F.cyl(0, H-0.16, 0, 1.85, 0.18, 0, dkCol, 'plank');
      LOCUS.deck(F, 0, -(R-0.6)/2, 1.45, R-2.2, H+0.01, dkCol);
      LOCUS.rail(F, -0.68, -1.75, -0.68, -(R-1.3), H, tmCol, 0.9);
      LOCUS.rail(F,  0.68, -1.75,  0.68, -(R-1.3), H, tmCol, 0.9);
      LOCUS.ladder(F, 1.55, 0.28, 0.85, 0.85, 0.52, H-0.28, STEELDC[1]);
      /* Central Kenshi-style Riveted Sump Dredge & Scrap Wind-Rotor Derrick */
      LOCUS.tank(F, 0, 0, 1.15, 2.05+H-0.1, RUSTC[0], { bands:2, pitch:0.18, seg:16 });
      for(var leg=0; leg<3; leg++){
        var la = leg*(TAU2/3)+0.35;
        F.beam(Math.cos(la)*1.35, H, Math.sin(la)*1.35, Math.cos(la)*0.24, H+3.85, Math.sin(la)*0.24, 0.10, 0.10, STEELDC[1], 'rust');
      }
      F.cyl(0, H+2.1, 0, 0.14, 2.35, 0, STEELDC[2], 'rust');
      /* 6-blade salvage tin wind-pump rotor & tail vane */
      F.beam(0, H+4.25, -0.95, 0, H+4.25, 0.95, 0.11, 0.11, STEELDC[0], 'rust');
      F.box(0, H+4.05, -1.15, 0.06, 0.65, 0.85, 0, PAL.abSailOrange || RUSTC[2], 'corrugate');
      for(var bl=0; bl<6; bl++){
        var ba = (bl/6)*TAU2 + 0.25, bx2 = Math.cos(ba)*0.88, by2 = H+4.25+Math.sin(ba)*0.88;
        F.rod(0, H+4.25, 0.92, bx2, by2, 0.92, 0.035, STEELDC[1], 'rust');
        F.box(bx2*0.68, H+4.25+Math.sin(ba)*0.68-0.14, 0.94, 0.28, 0.62, 0.04, [0, 0.32, ba], bl%2?STEELDC[2]:RUSTC[1], 'corrugate');
      }
      /* Overhead iron discharge pipe + valve manifold feeding side settling tank & drums */
      LOCUS.pipe(F, [[0, H+1.35, 0], [-3.2, H+1.25, 1.4], [-R-0.65, H+0.85, 2.1], [-R-0.65, 1.15, 2.1]], 0.14, STEELDC[1], 'rust');
      LOCUS.valve(F, -2.6, H+1.28, 1.15, 0.15, RUSTC[2]);
      F.cyl(-R-0.75, 0, 2.1, 1.15, 1.35, 0, RUSTC[0], 'rust');
      LOCUS.drum(F, -R-0.55, 0, 3.65, STEELDC[1], false, 0);
      LOCUS.drum(F,  R-0.65, H, 1.2, RUSTC[2], false, 0);
      /* Entry stair up onto front (+z) walkway + oil mire-lanterns */
      LOCUS.stair(F, 0, R+0.16+H*1.15, 0, -1, H, 1.5, dkCol);
      [-1.35, 1.35].forEach(function(sx){
        F.cyl(sx, H, R-0.15, 0.07, 1.35, 0, tmCol, 'timber');
        F.lamp(sx, H+1.45, R-0.15, 0.65, 10);
      });
    }
  });

  /* 10. Kenshi Armored Ribbed Swamp Rotunda (wide low-profile plated dome with 12 external steel arch-ribs & slit collar) */
  ASSET({ key:'swamp_ribbed_rotunda', name:'Swamp armored ribbed rotunda', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['civic','industry'],
    w:20, d:20, h:8.6, variants:2,
    build:function(F){
      var deckY = 1.65, R = 7.8, drumH = 1.85, domeH = 3.45, nRibs = 12;
      var dkCol = F.pick(PLANKC), pCol = F.pick(PILEC);
      /* Low mud-ringed sheet-metal caisson & pile ring */
      F.cyl(0, 0, 0, R+0.95, deckY-0.12, 0, STEELDC[0], 'corrugate');
      F.cyl(0, deckY-0.16, 0, R+1.15, 0.20, 0, dkCol, 'plank');
      F.lathe('rust', 0, 0, [[R+1.02, 0.65], [R+1.02, 0.82], [R+1.18, deckY-0.20], [R+1.18, deckY+0.02]], STEELDC[1], { seg:24 });
      for(var pi=0; pi<nRibs; pi++){
        var pa = (pi/nRibs)*TAU2;
        LOCUS.pile(F, Math.cos(pa)*(R+1.02), Math.sin(pa)*(R+1.02), deckY+0.25, 0.16, pCol);
      }
      /* Battered armored cylindrical collar drum with recessed horizontal observation slit-windows */
      F.lathe('rust', 0, 0, [[R, deckY], [R-0.25, deckY+drumH]], patchCol(F, 0, 1), { seg:24 });
      F.sector('dark', 0, 0, R-0.55, R-0.26, 0, TAU2, deckY+0.05, deckY+drumH, ROOMC, { faces:'i', step:1.6 });
      for(var wi=0; wi<nRibs; wi++){
        var wa = ((wi+0.5)/nRibs)*TAU2;
        if(Math.sin(wa) > 0.82) continue; /* keep +z portal clear */
        var wx = Math.cos(wa)*(R-0.12), wz = Math.sin(wa)*(R-0.12);
        if(wi%2===0){
          F.window(wx, deckY+1.18, wz, Math.cos(wa), Math.sin(wa), 1.35, 0.46);
          F.box(wx*1.02, deckY+1.45, wz*1.02, 1.55, 0.08, 0.34, Math.atan2(Math.cos(wa), Math.sin(wa)), RUSTC[0], 'rust');
        }
      }
      /* Low-slung concentric stepped Kenshi armor saucer dome + 12 heavy curved exterior arch-ribs */
      swampDome(F, 0, deckY+drumH-0.08, 0, R-0.18, domeH, 5, 24);
      for(var rb=0; rb<nRibs; rb++){
        var ra = (rb/nRibs)*TAU2;
        if(Math.sin(ra) > 0.90) continue;
        var ux = Math.cos(ra), uz = Math.sin(ra);
        /* Perimeter buttress leg + 4-segment curved structural steel arch rib clamping over the dome */
        F.beam(ux*(R+0.55), deckY, uz*(R+0.55), ux*(R-0.08), deckY+drumH+0.15, uz*(R-0.08), 0.22, 0.28, STEELDC[1], 'rust');
        for(var rs=0; rs<4; rs++){
          var t0 = (rs/4)*PI*0.46, t1 = ((rs+1)/4)*PI*0.46;
          var r0 = (R-0.10)*Math.cos(t0), y0r = deckY+drumH + (domeH+0.14)*Math.sin(t0);
          var r1 = (R-0.10)*Math.cos(t1), y1r = deckY+drumH + (domeH+0.14)*Math.sin(t1);
          F.beam(ux*r0, y0r, uz*r0, ux*r1, y1r, uz*r1, 0.20, 0.22, rb%2?STEELDC[1]:RUSTC[0], 'rust');
        }
      }
      /* Central rooftop exhaust cupola drum + leaning salvage mast */
      var topY = deckY + drumH + domeH * 0.94;
      F.cyl(0, topY-0.25, 0, 1.65, 0.72, 0, STEELDC[0], 'rust');
      F.mcone('rust', 0, topY+0.47, 0, 1.85, 0.35, 0.55, RUSTC[1], 16, { under:true });
      F.beam(0.3, topY+0.6, -0.2, 1.15, topY+2.55, -0.65, 0.08, 0.08, STEELDC[2], 'rust');
      /* Projecting armored front airlock + wide cleated boarding ramp */
      swampGableBox(F, 0, deckY, R-0.25, 3.4, 1.85, 2.35, 0.45, false, STEELDC[0], RUSTC[0], { ov:0.26, wallFam:'rust', roofFam:'rust' });
      F.door(0, R+0.68, 0, 1, 1.75, 2.15, STEELDC[2], deckY);
      LOCUS.stair(F, 0, R+1.15+deckY*1.15, 0, -1, deckY, 2.2, dkCol);
      [-2.1, 2.1].forEach(function(lx){ F.lamp(lx, deckY+2.15, R+0.8, 0.85, 12); });
    }
  });

  /* 11. Kenshi Open Swamp Canopy Platform & Gangway Stage (elevated circular caisson deck, ochre tent canopy & stepped bridge-stair) */
  ASSET({ key:'swamp_canopy_platform', name:'Swamp canopy platform & gangway', family:'pavilion', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['market/shop','tavern/inn'],
    w:19, d:22, h:8.6, variants:2,
    build:function(F){
      var R = 6.6, deckY = 2.85, cz = -2.2, dkCol = F.pick(PLANKC), tmCol = F.pick(TIMBERC), pCol = F.pick(PILEC);
      /* Circular riveted-iron & corrugated salvage caisson drum on dense swamp pilings */
      var nPiles = 18;
      for(var i=0; i<nPiles; i++){
        var a = (i/nPiles)*TAU2, aNext = ((i+1)/nPiles)*TAU2, am = (a+aNext)*0.5;
        LOCUS.pile(F, Math.cos(a)*(R-0.25), cz+Math.sin(a)*(R-0.25), deckY, 0.17, pCol);
        if(i%2===0) LOCUS.pile(F, Math.cos(a)*(R*0.48), cz+Math.sin(a)*(R*0.48), deckY, 0.17, pCol);
        /* Textured lapped corrugated & rusted iron hull strakes around the entire caisson drum */
        var sx = Math.cos(am)*(R+0.08), sz = cz+Math.sin(am)*(R+0.08), sw = (TAU2*R/nPiles)+0.08;
        F.box(sx, deckY-1.38, sz, sw, 1.38, 0.12, -am+PI*0.5, patchCol(F, i, 2), i%2===0?'corrugate':'rust');
        F.box(Math.cos(a)*(R+0.15), deckY-1.42, cz+Math.sin(a)*(R+0.15), 0.12, 1.44, 0.14, -a+PI*0.5, STEELDC[0], 'rust');
      }
      /* Upper & lower riveted iron tension hoops + weathered plank deck */
      F.lathe('rust', 0, cz, [[R+0.16, deckY-1.32], [R+0.16, deckY-1.18]], STEELDC[1], { seg:nPiles });
      F.lathe('rust', 0, cz, [[R+0.18, deckY-0.24], [R+0.18, deckY-0.06]], STEELDC[0], { seg:nPiles });
      F.cyl(0, deckY-0.18, cz, R+0.08, 0.20, 0, dkCol, 'plank');
      /* Radial plank deck boards & cross-braced sub-deck beams */
      for(var db=-5; db<=5; db++){
        var bx0 = db*1.12, halfZ = Math.sqrt(Math.max(0.2, (R-0.18)*(R-0.18) - bx0*bx0));
        F.box(bx0, deckY-0.02, cz, 1.06, 0.05, halfZ*1.96, 0, db%2?dkCol:PLANKC[1], 'plank');
      }
      /* Raised iron & timber perimeter railings (open at +z bridge-stair mouth) */
      for(var r=0; r<16; r++){
        var a0 = (r/16)*TAU2, a1 = ((r+1)/16)*TAU2, am2 = (a0+a1)*0.5;
        if(Math.sin(am2) > 0.86 && Math.abs(Math.cos(am2)) < 0.34) continue;
        LOCUS.rail(F, Math.cos(a0)*(R-0.12), cz+Math.sin(a0)*(R-0.12), Math.cos(a1)*(R-0.12), cz+Math.sin(a1)*(R-0.12), deckY, tmCol, 0.95);
      }
      /* Central splayed-pole woven-canvas tarp canopy pavilion + timber ridge ribs */
      var canR = 4.35, eaveY = deckY + 2.55, peakY = eaveY + 1.85, tentPts = [];
      F.cyl(0, deckY, cz, 0.15, peakY-deckY+0.35, 0, STEELDC[1], 'rust');
      for(var k=0; k<6; k++){
        var ka = (k/6)*TAU2 + PI/6;
        var bx = Math.cos(ka)*(canR+0.45), bz = cz+Math.sin(ka)*(canR+0.45);
        var tx = Math.cos(ka)*canR, tz = cz+Math.sin(ka)*canR;
        F.beam(bx, deckY, bz, tx, eaveY+0.15, tz, 0.12, 0.12, tmCol, 'timber');
        F.beam(tx, eaveY+0.06, tz, 0, peakY-0.05, cz, 0.07, 0.08, tmCol, 'timber');
        F.rod(tx, eaveY, tz, Math.cos(ka)*(R-0.25), deckY+0.15, cz+Math.sin(ka)*(R-0.25), 0.028, tmCol, 'timber');
        tentPts.push([tx, eaveY, tz]);
      }
      ABYSS.sail(F, tentPts, PAL.abBrightYellow || PAL.abSailOrange, { fam:'canvas', peak:1.85, swoop:0.42, band:PAL.abSailOrange, bandW:0.55 });
      /* Ring bar counter (plank staves + timber bar-top), trade crates, barrels & warm hanging mire lanterns */
      F.sector('plank', 0, cz, 1.35, 2.05, PI*0.72, TAU2+PI*0.28, deckY, deckY+0.90, PLANKC[2], { faces:'tbios', step:0.9 });
      F.sector('timber', 0, cz, 1.28, 2.14, PI*0.72, TAU2+PI*0.28, deckY+0.90, deckY+0.98, tmCol, { faces:'tbios', step:0.9 });
      LOCUS.drum(F, -2.8, deckY, cz-1.6, RUSTC[0], false, 0);
      LOCUS.drum(F, -2.2, deckY, cz-2.3, STEELDC[1], true, 0.5);
      F.box(2.6, deckY, cz-1.5, 1.25, 0.78, 0.95, 0.25, PLANKC[1], 'plank');
      [-1.8, 1.8].forEach(function(lx){ F.lamp(lx, deckY+2.45, cz+1.4, 0.95, 14); });

      /* Stepped timber bridge-stair (+z) from lower landing stage (stgY) up to main platform (deckY) */
      var gZ0 = cz + R - 0.15, gZ1 = gZ0 + 3.6, stgD = 2.8, stgZ0 = gZ1, stgZ1 = stgZ0 + stgD, stgY = 1.42;
      for(var gs=0; gs<=2; gs++){
        var gt = gs/2, gz = mix(gZ0+0.15, gZ1-0.15, gt), gy = mix(deckY, stgY, gt);
        LOCUS.pile(F, -1.18, gz, gy, 0.14, pCol);
        LOCUS.pile(F,  1.18, gz, gy, 0.14, pCol);
      }
      var nSteps = 8;
      for(var st=0; st<nSteps; st++){
        var tS = (st+0.5)/nSteps, szS = mix(gZ1-0.12, gZ0+0.12, tS), syS = mix(stgY, deckY, (st+1)/nSteps);
        F.box(0, syS-0.10, szS, 2.42, 0.10, (gZ1-gZ0)/nSteps + 0.08, 0, st%2?dkCol:PLANKC[2], 'plank');
        F.box(0, syS-0.22, szS+((gZ1-gZ0)/nSteps)*0.45, 2.34, 0.13, 0.06, 0, tmCol, 'timber');
      }
      [-1.22, 1.22].forEach(function(sx){
        F.beam(sx, deckY-0.14, gZ0, sx, stgY-0.14, gZ1, 0.14, 0.22, tmCol, 'timber');
        F.beam(sx, deckY+0.94, gZ0, sx, stgY+0.94, gZ1, 0.07, 0.09, tmCol, 'timber');
        F.beam(sx, deckY+0.48, gZ0, sx, stgY+0.48, gZ1, 0.05, 0.06, tmCol, 'timber');
        [0, 0.5, 1].forEach(function(pt){
          F.cyl(sx, mix(deckY, stgY, pt)-0.05, mix(gZ0, gZ1, pt), 0.055, 1.02, 0, tmCol, 'timber');
        });
      });

      /* Lower dockside entry stage + wide FRONT wooden stairs to ground (zero door!) */
      var stgMidZ = (stgZ0 + stgZ1) * 0.5;
      LOCUS.pileGrid(F, -2.2, 2.2, stgZ0+0.2, stgZ1-0.2, 2, 2, stgY, { r:0.15, col:pCol });
      F.beam(-2.2, 0.25, stgZ1-0.2, 2.2, stgY-0.2, stgZ1-0.2, 0.08, 0.10, tmCol, 'timber');
      LOCUS.deck(F, 0, stgMidZ, 4.8, stgD, stgY, dkCol);
      /* Guardrails around lower landing leaving the 2.0m front stair mouth & rear bridge-stair mouth open */
      LOCUS.rail(F, -2.32, stgZ0+0.08, -2.32, stgZ1-0.08, stgY, tmCol, 0.92);
      LOCUS.rail(F,  2.32, stgZ0+0.08,  2.32, stgZ1-0.08, stgY, tmCol, 0.92);
      LOCUS.rail(F, -2.32, stgZ0+0.08, -1.26, stgZ0+0.08, stgY, tmCol, 0.92);
      LOCUS.rail(F,  1.26, stgZ0+0.08,  2.32, stgZ0+0.08, stgY, tmCol, 0.92);
      LOCUS.rail(F, -2.32, stgZ1-0.08, -1.05, stgZ1-0.08, stgY, tmCol, 0.92);
      LOCUS.rail(F,  1.05, stgZ1-0.08,  2.32, stgZ1-0.08, stgY, tmCol, 0.92);
      /* Prominent wide front stair flight climbing straight onto the lower landing stage */
      LOCUS.stair(F, 0, stgZ1+stgY*1.15, 0, -1, stgY, 1.95, dkCol);
      F.cyl(1.95, stgY, stgZ1-0.22, 0.07, 2.05, 0, tmCol, 'timber');
      F.lamp(1.95, stgY+2.10, stgZ1-0.22, 0.65, 9);
    }
  });

  /* 12. Kenshi Barrel-Vault Boat-Rib Swamp Stilt Pod (elongated curved salvage hull on splayed spider-leg stilts) */
  ASSET({ key:'swamp_vault_pod', name:'Swamp barrel-vault stilt pod', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['single-family dwelling'],
    w:10, d:14, h:7.4, variants:3,
    build:function(F){
      var deckY = 2.45, Rw = 2.85, H = 3.25, L = 8.4, z0 = -4.4, z1 = z0 + L;
      var pCol = F.pick(PILEC), tmCol = F.pick(TIMBERC), dkCol = F.pick(PLANKC);
      /* Splayed spider-leg stilts + braced timber cradle platform */
      for(var iz=0; iz<4; iz++){
        var pz = mix(z0+0.4, z1+1.2, iz/3);
        [-1, 1].forEach(function(sx){
          F.beam(sx*3.25, -0.25, pz+0.25*(iz-1.5), sx*2.35, deckY-0.08, pz, 0.18, 0.18, pCol, 'bark');
        });
        F.beam(-2.6, deckY-0.22, pz, 2.6, deckY-0.22, pz, 0.14, 0.22, tmCol, 'timber');
        if(iz<3) F.rod(-2.5, 0.5, pz, 2.5, deckY-0.3, mix(z0+0.4, z1+1.2, (iz+1)/3), 0.06, tmCol, 'timber');
      }
      LOCUS.deck(F, 0, -0.1, 5.8, L+2.4, deckY, dkCol);
      LOCUS.stair(F, 0, z1+1.9+deckY*1.15, 0, -1, deckY, 1.35, dkCol);
      /* Curved barrel-vault salvage hull strakes (ABYSS.grid with inner face) + closed front/rear bulkheads */
      var nSeg = 12, nLen = 8, grid = [];
      for(var li=0; li<=nLen; li++){
        var zz = mix(z0, z1, li/nLen), taper = 1 - 0.10*Math.pow((li/nLen - 0.5)*2, 2), row = [];
        for(var si=0; si<=nSeg; si++){
          var a = PI * (1 - si/nSeg); /* left (-x) over crown (+y) to right (+x) */
          row.push([Math.cos(a)*Rw*taper, deckY + Math.sin(a)*H*(0.92+0.08*taper), zz]);
        }
        grid.push(row);
      }
      ABYSS.grid(F, 'rust', grid, function(i,j){ return patchCol(F, i, j); }, {
        hint: function(p){ return [p[0], Math.max(0.25, p[1]-deckY), 0]; },
        under: STEELDC[0]
      });
      /* Solid front & back semicircular corrugated end-bulkheads closing the barrel vault */
      [z0, z1].forEach(function(bz, bi){
        var tap = 0.90, sgn = bi ? 1 : -1;
        for(var k=0; k<nSeg; k++){
          var a0 = PI*(1 - k/nSeg), a1 = PI*(1 - (k+1)/nSeg);
          F.tri('corrugate', [0, deckY, bz],
            [Math.cos(a0)*Rw*tap, deckY+Math.sin(a0)*H*0.92, bz],
            [Math.cos(a1)*Rw*tap, deckY+Math.sin(a1)*H*0.92, bz],
            patchCol(F, bi+1, k), [0, 0, sgn]);
        }
      });
      /* 5 external riveted steel hoop-ribs clamping the pod hull */
      for(var hr=0; hr<5; hr++){
        var hz = mix(z0+0.5, z1-0.5, hr/4), htap = 1 - 0.10*Math.pow(((hz-z0)/L - 0.5)*2, 2);
        for(var hs=0; hs<10; hs++){
          var ha0 = PI*(1 - hs/10), ha1 = PI*(1 - (hs+1)/10);
          F.beam(Math.cos(ha0)*(Rw*htap+0.07), deckY+Math.sin(ha0)*(H*0.94+0.07), hz,
                 Math.cos(ha1)*(Rw*htap+0.07), deckY+Math.sin(ha1)*(H*0.94+0.07), hz, 0.12, 0.14, STEELDC[1], 'rust');
        }
      }
      /* Projecting gabled corrugated porch vestibule at +z + side shuttered louver flaps + exhaust pipe */
      swampGableBox(F, 0, deckY, z1+0.55, 2.15, 1.35, 2.05, 0.46, false, patchCol(F, 3, 2), RUSTC[1], { ov:0.24 });
      F.door(0, z1+1.24, 0, 1, 1.05, 1.88, PLANKC[2], deckY);
      [-1, 1].forEach(function(sx){
        F.box(sx*(Rw*0.94), deckY+1.55, -0.3, 0.55, 0.06, 1.45, [0, 0, -sx*0.45], RUSTC[0], 'corrugate');
        F.window(sx*(Rw*0.86), deckY+1.25, -0.3, sx, 0, 1.15, 0.62);
      });
      LOCUS.rail(F, -2.75, z1+1.85, -0.85, z1+1.85, deckY, tmCol, 0.9);
      LOCUS.rail(F,  0.85, z1+1.85,  2.75, z1+1.85, deckY, tmCol, 0.9);
      F.cyl(-0.8, deckY+H*0.86, z0+0.9, 0.14, 1.35, 0, STEELDC[0], 'rust');
      F.lamp(0, deckY+2.35, z1+1.45, 0.55, 8);
    }
  });

  /* 13. Kenshi Multi-Deck Patchwork Stilt Outpost & Covered Veranda House */
  ASSET({ key:'swamp_patchwork_outpost', name:'Swamp patchwork stilt outpost', family:'abyss', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['single-family dwelling','market/shop'],
    w:14, d:13, h:8.8, variants:3,
    build:function(F){
      var deckY = 2.55, W = 9.6, D = 6.2, dkCol = F.pick(PLANKC), tmCol = F.pick(TIMBERC);
      stiltDeck(F, W+1.6, D+3.0, deckY, 1.45, -2.2);
      /* Main gabled patchwork hull cabin at rear (-z) */
      swampGableBox(F, -0.6, deckY, -1.1, 8.2, 5.2, 2.85, 0.95, true, patchCol(F, 1, 3), STEELDC[1], { ov:0.52 });
      /* Offset upper 2nd-storey lookout cabin rising on right (+x) with closed sloped shed roof */
      swampShedBox(F, 2.15, deckY+2.55, -0.85, 4.1, 4.4, 2.05, 2.55, '-z', patchCol(F, 4, 2), RUSTC[0], { ovX:0.44, ovZ:0.48 });
      /* Covered front timber veranda porch (+z) with corrugated lean-to canopy & railings */
      var vz0 = 1.45, vz1 = 4.15;
      [-4.6, -1.5, 1.5, 4.6].forEach(function(px){
        F.cyl(px, deckY, vz1, 0.09, 2.42, 0, tmCol, 'timber');
      });
      F.quad('corrugate', [-5.0,deckY+2.92,vz0], [5.0,deckY+2.92,vz0], [5.0,deckY+2.38,vz1+0.35], [-5.0,deckY+2.38,vz1+0.35], patchCol(F, 2, 0), [0,1,0.2]);
      F.quad('corrugate', [-5.0,deckY+2.85,vz0], [-5.0,deckY+2.31,vz1+0.35], [5.0,deckY+2.31,vz1+0.35], [5.0,deckY+2.85,vz0], STEELDC[0], [0,-1,-0.2]);
      LOCUS.rail(F, -5.2, vz1+0.15, -3.1, vz1+0.15, deckY, tmCol, 0.92);
      LOCUS.rail(F, -1.3, vz1+0.15,  5.2, vz1+0.15, deckY, tmCol, 0.92);
      LOCUS.rail(F, -5.2, -4.1, -5.2, vz1+0.15, deckY, tmCol, 0.92);
      LOCUS.rail(F,  5.2, -4.1,  5.2, vz1+0.15, deckY, tmCol, 0.92);
      /* Doors, windows, rainwater drum & crooked stovepipe */
      F.door(-1.8, 1.52, 0, 1, 1.15, 2.0, PLANKC[3], deckY);
      LOCUS.shutterWin(F, 1.4, deckY+1.55, 1.52, 0, 1, 1.25, 0.88);
      LOCUS.shutterWin(F, 2.15, deckY+3.85, 1.37, 0, 1, 1.15, 0.80);
      LOCUS.drum(F, 4.3, deckY, 3.3, RUSTC[1], false, 0);
      F.box(-3.6, deckY, 2.9, 1.35, 0.72, 0.85, 0.1, PLANKC[1], 'plank');
      F.cyl(-3.2, deckY+3.25, -2.4, 0.14, 1.75, [0.08, 0, -0.06], STEELDC[0], 'rust');
      F.lamp(-1.5, deckY+2.35, vz1-0.1, 0.75, 11);
    }
  });

  /* 14. Kenshi Corduroy Log Swamp Causeway & Skiff Dock Landing (enclosed 4-wall weigh-house cabin + open dock stair) */
  ASSET({ key:'swamp_corduroy_dock', name:'Swamp corduroy log dock & landing', family:'pier', kit:'abyss', group:'Swamp Salvage', culture:'eastabyss', types:['infrastructure','market/shop'],
    w:14, d:12, h:5.4, variants:2,
    build:function(F){
      var deckY = 1.45, pCol = F.pick(PILEC), dkCol = F.pick(PLANKC), tmCol = F.pick(TIMBERC);
      /* Bundled corduroy swamp-log boardwalk ramps fanning across the mire at y = 0..0.35 */
      [[-5.8, 3.2, -1.4, 2.2], [1.4, 2.2, 5.8, 3.6]].forEach(function(seg){
        var nL = 11, dx = seg[2]-seg[0], dz = seg[3]-seg[1], yaw = Math.atan2(dx, dz);
        F.beam(seg[0], 0.08, seg[1], seg[2], 0.08, seg[3], 0.16, 0.16, pCol, 'bark');
        for(var k=0; k<=nL; k++){
          var t = k/nL, lx = mix(seg[0], seg[2], t), lz = mix(seg[1], seg[3], t);
          F.cyl(lx-Math.cos(yaw)*0.95, 0.16, lz+Math.sin(yaw)*0.95, 0.13, 1.9, [PI*0.5, yaw+PI*0.5, 0], k%2?pCol:dkCol, k%3===0?'plank':'bark');
        }
      });
      /* Stilted plank skiff-dock stage + open wooden stair flight down to corduroy log path (zero door on stairs!) */
      LOCUS.pileGrid(F, -4.4, 4.4, -3.6, 1.2, 4, 2, deckY, { r:0.16, col:pCol });
      F.beam(-4.4, 0.25, 1.2, 4.4, deckY-0.2, 1.2, 0.09, 0.11, tmCol, 'timber');
      LOCUS.deck(F, 0, -1.2, 9.4, 5.4, deckY, dkCol);
      LOCUS.rail(F, -4.55, 1.38, -1.15, 1.38, deckY, tmCol, 0.90);
      LOCUS.rail(F,  1.15, 1.38,  4.55, 1.38, deckY, tmCol, 0.90);
      LOCUS.stair(F, 0, 1.5+deckY*1.15, 0, -1, deckY, 2.1, dkCol);

      /* Enclosed 4-wall corrugated & plank dockmaster weigh-house on left of dock (-x) */
      var sx = -1.65, sz = -1.95, sw = 5.2, sd = 3.0, hBack = 2.12, hFront = 2.68, wt = 0.12;
      var wCol = patchCol(F, 0, 2), rCol = RUSTC[0];
      swampShedBox(F, sx, deckY, sz, sw, sd, hBack, hFront, '-z', wCol, rCol, { openFront:true, ovX:0.42, ovZ:0.48 });
      /* Solid thick 3D inner/outer wall backing on left, right, and back so walls are 100% solid from every camera angle! */
      F.box(sx, deckY, sz-sd*0.5+wt*0.5, sw-0.06, hBack, wt, 0, shade(wCol,-0.05), 'corrugate');
      F.box(sx-sw*0.5+wt*0.5, deckY, sz, wt, hBack, sd-0.06, 0, shade(wCol,-0.03), 'corrugate');
      F.box(sx+sw*0.5-wt*0.5, deckY, sz, wt, hBack, sd-0.06, 0, shade(wCol,-0.03), 'corrugate');
      /* Framed front (+z) wall with open timber doorway on left & half-wall weigh-counter window on right */
      var fz = sz + sd*0.5 - wt*0.5;
      /* Left corner pier + doorway lintel + right counter dado & flanking pier + top transom header */
      F.box(sx-2.18, deckY, fz, 0.84, hFront-0.04, wt, 0, wCol, 'corrugate');
      F.box(sx-1.15, deckY+2.06, fz, 1.26, hFront-2.08, wt, 0, wCol, 'corrugate');
      F.box(sx+1.04, deckY, fz, 3.12, 1.02, wt, 0, dkCol, 'plank');
      F.box(sx+2.18, deckY+1.02, fz, 0.84, hFront-1.06, wt, 0, wCol, 'corrugate');
      F.box(sx+0.62, deckY+2.06, fz, 2.32, hFront-2.08, wt, 0, wCol, 'corrugate');
      /* Timber door jambs, lintel, weigh-counter shelf & propped corrugated awning shutter */
      [-1.76, -0.54, 1.76].forEach(function(jx){ F.box(sx+jx, deckY, fz+0.02, 0.11, 2.12, 0.16, 0, tmCol, 'timber'); });
      F.box(sx+0.45, deckY+2.04, fz+0.02, 4.55, 0.11, 0.16, 0, tmCol, 'timber');
      F.box(sx+0.62, deckY+1.02, fz+0.14, 2.36, 0.09, 0.44, 0, PLANKC[2], 'plank');
      F.box(sx+0.62, deckY+2.04, fz+0.42, 2.24, 0.06, 0.82, [0.36, 0, 0], RUSTC[1], 'corrugate');
      LOCUS.shutterWin(F, sx-sw*0.5-0.02, deckY+1.35, sz, -1, 0, 1.05, 0.78);

      /* Mooring bollards along back canal edge, salvage drums, cargo crates & crooked lantern mast */
      [-4.1, 0.2, 4.1].forEach(function(bx){
        F.cyl(bx, deckY, -3.65, 0.16, 0.68, 0, pCol, 'bark');
        F.rod(bx-0.22, deckY+0.48, -3.65, bx+0.22, deckY+0.48, -3.65, 0.04, STEELDC[1], 'rust');
      });
      LOCUS.drum(F, 2.35, deckY, -2.4, STEELDC[1], false, 0);
      LOCUS.drum(F, 3.25, deckY, -2.1, RUSTC[2], true, 0.4);
      F.box(-2.35, deckY, -2.35, 1.35, 0.68, 0.88, 0.08, PLANKC[1], 'plank');
      F.box( 2.95, deckY, -0.35, 1.15, 0.62, 0.82, -0.18, PLANKC[2], 'plank');
      F.beam(3.8, deckY, 0.9, 4.15, deckY+3.55, 1.15, 0.11, 0.11, tmCol, 'timber');
      F.rod(4.12, deckY+3.45, 1.15, 3.45, deckY+3.25, 1.55, 0.04, STEELDC[1], 'rust');
      F.lamp(3.45, deckY+2.95, 1.55, 0.85, 13);
    }
  });
})();
