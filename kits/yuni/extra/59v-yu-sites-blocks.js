/* ==================== kits/yuni extra 59v: the sites' buildings with rooms (ASSETs on the Yuni engine) ====================
   [draw]. Travis, 2026-12-15: "build interiors". ysBlock(F, key, o) draws a 59u block through Yuni's frame F: each cell solid
   (interiors off), or (F.hollow) as four banco walls cut round its street doors, its doorways and its windows, a beaten-earth
   floor and a mud roof slab inside, the parapet on every stretch no taller cell covers. Every door 59u lists is cut and hung
   (core/door leaves through F.door, no dark reveal when hollow) and counted in KDOORCUT['yuni-sites'] (kits/interiors/API.md
   section 7); a window is cut with a pair of plank shutters in it, never a void (kits/yuni/README.md "Openings"). Then each
   building's own dress. The rooms are planned and furnished by 66-yu-sites-furnish.js (YSF) from YSROOMS.interior, one body a
   cell, so the planner adds no partition this drawer did not draw. Gaudi work only on the Rangers' hall, the fort's civic
   building. Seeds from the placement, never F.rnd(). Only build.py --sites loads it. */
(function(){
  'use strict';
  var KC = null;
  /* ?roofs=0: the cut-away (a look into the rooms from above): no roof slab, cap, parapet or roof dress; the rooms as built */
  var OPEN = typeof location !== 'undefined' && /[?&]roofs=0\b/.test(location.search || '');
  function kc(){ if(!KC){ var K = globalThis.KDOORCUT = globalThis.KDOORCUT || {}; KC = K['yuni-sites'] = K['yuni-sites'] || { planned:0, cut:0, uncut:0, first:[] }; } return KC; }
  /* a rectangle's four walls of thickness t, split round the cuts {face, u (from the face's middle), w, y0, y1} (59h's shell) */
  function shell(F, x0,x1,z0,z1, h, t, cuts, colour, fam){
    function face(id, len, mk){ var ops = cuts.filter(function(o){ return o.face === id; }).sort(function(a,b){ return a.u-b.u; }), u = -len/2;
      function seg(a,b,ya,yb){ if(b-a < 0.05 || yb-ya < 0.05) return; mk((a+b)/2, b-a, ya, yb-ya); }
      ops.forEach(function(o){ var a = Math.max(-len/2, o.u-o.w/2), b = Math.min(len/2, o.u+o.w/2); seg(u,a,0,h); seg(a,b,0,o.y0); seg(a,b,o.y1,h); u = Math.max(u,b); });
      seg(u, len/2, 0, h); }
    var cx = (x0+x1)/2, cz = (z0+z1)/2;
    face('S', x1-x0, function(m,w,y,hh){ F.box(cx+m, y, z1-t/2, w, hh, t, 0, colour, fam); });
    face('N', x1-x0, function(m,w,y,hh){ F.box(cx+m, y, z0+t/2, w, hh, t, 0, colour, fam); });
    face('E', z1-z0, function(m,w,y,hh){ F.box(x1-t/2, y, cz+m, t, hh, w, 0, colour, fam); });
    face('W', z1-z0, function(m,w,y,hh){ F.box(x0+t/2, y, cz+m, t, hh, w, 0, colour, fam); });
  }
  function along(c, e, x, z){ return e === 'S' || e === 'N' ? x-(c.x0+c.x1)/2 : z-(c.z0+c.z1)/2; }
  /* the stretches of edge e of cell c that no cell at least as tall covers (where the parapet runs) */
  function openStretches(C, c, e){
    var E = e === 'S' || e === 'N' ? [c.x0, c.x1] : [c.z0, c.z1], free = [E];
    C.forEach(function(o){ if(o === c || o.h < c.h) return; var lo, hi, touch = false;
      if(e === 'S' && Math.abs(o.z0-c.z1) < 1e-6 || e === 'N' && Math.abs(o.z1-c.z0) < 1e-6){ touch = true; lo = o.x0; hi = o.x1; }
      if(e === 'E' && Math.abs(o.x0-c.x1) < 1e-6 || e === 'W' && Math.abs(o.x1-c.x0) < 1e-6){ touch = true; lo = o.z0; hi = o.z1; }
      if(!touch) return;
      free = free.reduce(function(acc, f){ if(hi <= f[0] || lo >= f[1]) acc.push(f); else { if(lo > f[0]) acc.push([f[0], lo]); if(hi < f[1]) acc.push([hi, f[1]]); } return acc; }, []); });
    return free;
  }
  function ysBlock(F, key, o){
    var C = YSROOMS.cells(key), D = YSROOMS.doors(key), L = YSROOMS.links(key), W = YSROOMS.windows(key), t = YSROOMS.T, hollow = !!F.hollow;
    var wall = o.wall, fam = o.fam || 'adobe', roof = o.roof != null ? o.roof : shade(wall, -0.06), floor = o.floor != null ? o.floor : PAL.adobeDark[0];
    var shut = o.shutter != null ? o.shutter : PLANKC[1], dcol = o.door != null ? o.door : PLANKC[3], lint = TIMBERC[1];
    C.forEach(function(c){
      var cx = (c.x0+c.x1)/2, cz = (c.z0+c.z1)/2, w = c.x1-c.x0, d = c.z1-c.z0;
      if(hollow){
        var cuts = D.filter(function(q){ return q.cell === c.id; }).map(function(q){ return { face:q.edge, u:along(c, q.edge, q.x, q.z), w:q.w, y0:0, y1:q.h }; })
          .concat(L.filter(function(l){ return !l.bad && (l.a === c.id || l.b === c.id); }).map(function(l){ var e = l.a === c.id ? l.ea : l.eb; return { face:e, u:along(c, e, l.x, l.z), w:l.w, y0:0, y1:l.h }; }))
          .concat(W.filter(function(q){ return q.cell === c.id; }).map(function(q){ return { face:q.edge, u:along(c, q.edge, q.x, q.z), w:q.w, y0:q.y0, y1:q.y1 }; }));
        shell(F, c.x0, c.x1, c.z0, c.z1, c.h, t, cuts, wall, fam);
        F.box(cx, 0, cz, w-2*t+0.02, 0.04, d-2*t+0.02, 0, floor, 'adobe');                        /* the beaten-earth floor */
        if(!OPEN) F.box(cx, c.h-0.3, cz, w-2*t+0.02, 0.3, d-2*t+0.02, 0, roof, 'adobe');           /* the roof slab, seen from below */
      }
      else F.box(cx, 0, cz, w, c.h, d, 0, wall, fam);
      if(OPEN && hollow || o.top === false) return;                                              /* o.top false: a solid mass stands on it */
      F.box(cx, c.h, cz, w+0.08, 0.12, d+0.08, 0, roof, 'adobe');                                 /* the mud cap */
      ['S','N','E','W'].forEach(function(e){ openStretches(C, c, e).forEach(function(f){ var L0 = f[1]-f[0]; if(L0 < 0.3) return; var m = (f[0]+f[1])/2;
        if(e === 'S') F.box(m, c.h+0.12, c.z1-0.15, L0, 0.6, 0.3, 0, wall, fam);
        else if(e === 'N') F.box(m, c.h+0.12, c.z0+0.15, L0, 0.6, 0.3, 0, wall, fam);
        else if(e === 'E') F.box(c.x1-0.15, c.h+0.12, m, 0.3, 0.6, L0, 0, wall, fam);
        else F.box(c.x0+0.15, c.h+0.12, m, 0.3, 0.6, L0, 0, wall, fam); }); });
    });
    /* windows: a pair of plank shutters in the cut (on the face when solid), a timber lintel over it outside */
    W.forEach(function(q){ var n = q.n, tx = -n[1], tz = n[0], hh = q.y1-q.y0, off = hollow ? -t/2 : 0.05, lw = q.w/2-0.02;
      [-1, 1].forEach(function(s){ var x = q.x+n[0]*off+tx*s*q.w/4, z = q.z+n[1]*off+tz*s*q.w/4;
        F.box(x, q.y0, z, Math.abs(tx)*lw+Math.abs(n[0])*0.08, hh, Math.abs(tz)*lw+Math.abs(n[1])*0.08, 0, shut, 'plank'); });
      F.box(q.x+n[0]*0.06, q.y1, q.z+n[1]*0.06, Math.abs(tx)*(q.w+0.4)+Math.abs(n[0])*0.14, 0.14, Math.abs(tz)*(q.w+0.4)+Math.abs(n[1])*0.14, 0, lint, 'timber'); });
    /* the street doors: a leaf in each (it opens onto the rooms when they are drawn), a lintel over it */
    D.forEach(function(q){ var n = q.n, tx = -n[1], tz = n[0];
      F.door(q.x, q.z, n[0], n[1], q.w, q.h, dcol, 0, { noReveal:hollow, to:hollow ? 'rooms' : 'interior', style:q.w > 1.75 ? 'double' : 'plank' });
      F.box(q.x+n[0]*0.06, q.h, q.z+n[1]*0.06, Math.abs(tx)*(q.w+0.5)+Math.abs(n[0])*0.16, 0.18, Math.abs(tz)*(q.w+0.5)+Math.abs(n[1])*0.16, 0, lint, 'timber');
      if(hollow){ kc().planned++; kc().cut++; } });
    /* the doorways between rooms: one leaf on the line the two walls share */
    if(hollow) L.forEach(function(l){ kc().planned++;
      if(l.bad){ kc().uncut++; if(kc().first.length < 12) kc().first.push({ key:key, room:l.a, door:l.id, at:null, why:l.bad }); return; }
      F.door(l.x, l.z, l.n[0], l.n[1], l.w, l.h, dcol, 0, { noReveal:true, to:'rooms' }); kc().cut++; });
    F.ixItem = YSROOMS.interior(key);
    return { cells:C, doors:D, links:L, windows:W };
  }
  globalThis.ysBlock = ysBlock; globalThis.YS_ROOFS_OFF = OPEN;
  function ixOn(){ return typeof YSF !== 'undefined' && YSF && YSF.useInteriors; }
  function torons(F, x0, x1, y, z, nz, step){ for(var x = x0; x <= x1+1e-6; x += step) F.toron(x, y, z, 0, nz, 0.7); }
  /* an ASSET whose body is a 59u block: dims from the block, the dress after the walls */
  function blockAsset(key, a, look, dress){
    var b = YSROOMS.BLOCKS[key];
    ASSET({ key:key, name:b.name, family:a.family || 'house', types:a.types || (b.residence ? ['dwelling-single'] : ['civic']), districts:[],
      wealth:a.wealth || [0.2, 0.6], w:b.w, d:b.d, h:a.h, variants:a.variants || 1, variantNames:a.variantNames,
      build:function(F){ var ix = ixOn(); if(ix) F.hollow = true;
        var o = look(F), r = ysBlock(F, key, o); if(dress && !(OPEN && ix)) dress(F, o, r); if(ix) YSF.house(F, key); } });
  }
  function ga(F, i){ return ADOBEC[(F.variant+i)%ADOBEC.length]; }

  /* ---- the Rangers' hall: the muster hall behind the parabolic portal, the map room behind it, the duty room, the bounty
     records, the armoury and the stores in the low wings. The fort's civic building, so its Gaudi work: the portal, the
     trencadis frieze, the leaning pinnacles with gilt balls and Yuni's yellow hyperboloid over the door */
  blockAsset('site_rangers_hall', { family:'civic', wealth:[0.5,1], h:13.6 },
    function(F){ return { wall:WHITEC[1], fam:'plaster', roof:shade(WHITEC[1], -0.08) }; },
    function(F, o){ var base = ADOBEC[2], c = o.wall;
      F.box(0, 8.2-0.75, 6.92, 11.4, 0.55, 0.14, 0, MOSBLUEC[1], 'mosaic');                      /* the trencadis frieze, front and back */
      F.box(0, 8.2-0.75, -8.12, 11.4, 0.55, 0.14, 0, MOSWARMC[0], 'mosaic');
      /* the portal: two piers and the attic over a parabolic arch, the hyperboloid on top; the door is in the hall's wall behind it */
      [-1, 1].forEach(function(s){ F.fr5(s*3.6, 0, 8.0, 1.6, 9.6, 2.2, 0, base, 'adobe'); });
      F.box(0, 7.4, 8.0, 8.8, 2.2, 2.2, 0, base, 'adobe');
      F.archband('adobe', 0, 0, 9.12, 0, 5.6, 7.4, 0.7, 0.5, shade(base, -0.15));
      F.box(0, 7.7, 9.13, 6.0, 1.2, 0.12, 0, MOSGREENC[0], 'mosaic');
      F.lathe('plaster', 0, 8.0, [[0.9,9.6,GILDC[0]],[0.45,10.5],[0.32,11.0],[0.45,11.5],[0.9,12.2]], PAL.paintYellow[0]);
      /* pinnacle-buttresses, Gaudi's leaning shafts, clear of the rooms' walls */
      [-12.4, -6.6, 6.6, 12.4].forEach(function(x){ [7.5, -8.7].forEach(function(z){ var hh = Math.abs(x) < 7 ? 9.8 : 7.0;
        F.fr5(x, 0, z, 1.1, hh, 1.1, 0, c, 'plaster'); F.cone(x, hh-0.05, z, 0.34, 1.3, 0, c, 'plaster'); F.ball(x, hh+1.35, z, 0.26, GILDC[1], 'metal'); }); });
      torons(F, -12.2, -6.8, 3.9, 6.95, 1, 1.35); torons(F, 6.8, 12.2, 3.9, 6.95, 1, 1.35);
      F.lantern(-2.6, 3.9, 9.4, 1.0, 16, 0); F.lantern(2.6, 3.9, 9.4, 1.0, 16, 0); });

  /* ---- a watch tower: the guard room on the ground (its door at the back, into the fort), the solid battered tower over it,
     its slit windows, the merlons, a ladder up the back; variant 1 carries a gate gun, variant 0 a thatched shade */
  blockAsset('site_watch_tower', { family:'prop', wealth:[0,1], h:17, variants:2, variantNames:['plain', 'with a gate gun'] },
    function(F){ return { wall:ga(F,2), top:false }; },
    function(F, o){ var c = o.wall, H = 14.2, y0 = 4.2;
      F.fr8(0, y0, 0, 8.6, H-y0, 8.6, 0, c, 'adobe');
      F.box(0, H, 0, 7.6, 0.25, 7.6, 0, shade(c, -0.1), 'adobe');
      if(!OPEN) ysMerlons(F, 7.6, 7.6, H+0.2, 0.55, c);
      [[0,1],[1,0],[0,-1],[-1,0]].forEach(function(n){ [7.2, 10.6].forEach(function(y){ var of = 4.3*(1-0.16*(y-y0+0.65)/(H-y0))+0.03; F.window(n[0]*of, y, n[1]*of, n[0], n[1], 0.45, 1.3); }); });
      for(var t = 0; t < 4; t++) F.toron(-2.4+t*1.6, 11.2, 3.95, 0, 1, 0.7);
      [1.6, 2.2].forEach(function(x){ F.box(x, 0, -4.42, 0.1, H+0.9, 0.1, 0, TIMBERC[0], 'timber'); });       /* the ladder up the back */
      for(var r = 1; r < 24; r++) F.box(1.9, r*0.6, -4.42, 0.6, 0.05, 0.06, 0, TIMBERC[1], 'timber');
      F.lantern(-2.5, 2.6, -4.7, 0.8, 12, 0);
      if(OPEN) return;
      if(F.variant === 1) ysGateGun(F, 0, H+0.25, 0.6, 0);
      else { F.box(-2.2, H+0.2, -2.2, 0.22, 2.2, 0.22, 0, TIMBERC[0], 'timber'); F.box(2.2, H+0.2, -2.2, 0.22, 2.2, 0.22, 0, TIMBERC[0], 'timber');
        F.box(0, H+2.35, -1.4, 5.2, 0.18, 3.2, 0, THATCHC[1], 'thatch'); } });

  /* ---- the fort gate: a guard room and the wardens' armoury in the piers' feet, the solid piers over them with their gate
     guns, the lintel block over the passage, the double gate in the arch */
  blockAsset('site_fort_gate', { family:'prop', wealth:[0,1], h:12 },
    function(F){ return { wall:ga(F,3), top:false }; },
    function(F, o){ var c = o.wall;
      [-5.4, 5.4].forEach(function(x){ F.fr8(x, 4.2, 0, 5.0, 6.0, 9.4, 0, c, 'adobe');
        if(!OPEN){ ysMerlons(F, 4.2, 8.2, 10.15, 0.5, c); ysGateGun(F, x, 10.15, 1.4, 0); }
        F.window(x, 6.6, 4.55, 0, 1, 0.45, 1.2); });
      F.box(0, 5.0, 0, 5.8, 4.4, 9.0, 0, c, 'adobe');                                            /* the lintel block over the passage */
      F.box(0, 0, -0.4, 5.8, 0.12, 8.6, 0, PAL.adobeDark[1], 'adobe');                           /* the passage floor */
      F.archband('adobe', 0, 0, 4.55, 0, 4.4, 5.0, 0.5, 0.35, shade(c, -0.14));
      F.door(0, 4.52, 0, 1, 3.6, 4.6, PLANKC[2], 0, { style:'double', to:'street' });
      F.box(0, 9.4, 4.6, 3.6, 0.9, 0.12, 0, PAL.paintYellow[1], 'plaster');                     /* the Emirate's yellow band over the arch */
      for(var t = 0; t < 6; t++) F.toron(-2.5+t, 8.6, 4.55, 0, 1, 0.7);
      F.lantern(-2.6, 3.4, 5.0, 0.9, 14, 0); F.lantern(2.6, 3.4, 5.0, 0.9, 14, 0); });

  /* ---- Lasso's hired hands: a dark mud home and its store, a brush ramada in front with the hearth stones and a water jar */
  blockAsset('site_hands_hut', { family:'house', wealth:[0,0.3], h:4.0 },
    function(F){ return { wall:shade(ADOBEC[(F.variant+4)%ADOBEC.length], -0.12), roof:PAL.adobeDark[1] }; },
    function(F){ [[-3.6,1.8],[0.2,1.8],[-3.6,4.3],[0.2,4.3]].forEach(function(p){ F.box(p[0], 0, p[1], 0.14, 2.3, 0.14, 0, TIMBERC[2], 'timber'); });
      F.box(-1.7, 2.3, 3.05, 4.4, 0.16, 2.9, 0, THATCHC[2], 'thatch');                             /* the brush ramada */
      [0, 1, 2, 3, 4].forEach(function(i){ var a = i*1.257; F.box(2.0+Math.cos(a)*0.45, 0, 3.4+Math.sin(a)*0.45, 0.22, 0.18, 0.22, a, STONEC[1], 'adobe'); });
      F.cone(3.2, 0, 2.2, 0.32, 0.7, 0, ADOBEC[1], 'adobe'); });

  /* ---- the barracks: two dormitories either side of the mess and its galley, a shaded gallery along the front */
  blockAsset('site_barracks', { family:'house', types:['dwelling-multi'], wealth:[0.2,0.5], h:5.4 },
    function(F){ return { wall:ga(F,2) }; },
    function(F, o){ var W = 29;
      F.beam(-W/2+0.6, 3.2, 5.6, W/2-0.6, 3.2, 5.6, 0.2, 0.2, TIMBERC[0], 'timber');
      F.box(0, 3.3, 5.05, W-1.0, 0.1, 1.3, 0, THATCHC[0], 'thatch');
      for(var p = 0; p < 7; p++) F.box(-W/2+0.8+p*(W-1.6)/6, 0, 5.6, 0.18, 3.2, 0.18, 0, TIMBERC[1], 'timber');
      torons(F, -13.8, 13.8, 3.6, 4.55, 1, 2.3);
      F.box(3.8, 4.4, -3.2, 0.9, 1.6, 0.9, 0, shade(o.wall, -0.1), 'adobe');                       /* the galley's chimney */
      F.lantern(-6, 2.6, 5.4, 0.7, 10, 0); F.lantern(6, 2.6, 5.4, 0.7, 10, 0); });

  /* ---- the quartermaster's store: three bays under low vaults, the middle one the fort's armoury */
  blockAsset('site_storehouse', { family:'house', wealth:[0,1], h:6.6 },
    function(F){ return { wall:ga(F,0) }; },
    function(F, o){ [-7, 0, 7].forEach(function(x){ F.edome(x, 5.12, 0, 2.8, 1.2, 3.4, 0, shade(o.wall, 0.05), 'adobe'); });
      F.box(0, 3.2, 4.62, 2.4, 0.5, 0.1, 0, PAL.paintYellow[0], 'paintcol');                     /* the armoury's yellow board */
      F.lantern(-3.5, 2.9, 5.0, 0.7, 10, 0); F.lantern(3.5, 2.9, 5.0, 0.7, 10, 0); });

  /* ---- the smithy: the forge room and the coal store, a chimney and a shade over the yard where the iron cools */
  blockAsset('site_smithy', { family:'house', wealth:[0.2,0.5], h:7.6 },
    function(F){ return { wall:ga(F,1) }; },
    function(F, o){ F.box(-4.4, 4.6, -3.3, 1.2, 2.8, 1.2, 0, shade(o.wall, -0.12), 'adobe'); F.box(-4.4, 7.4, -3.3, 1.5, 0.2, 1.5, 0, PAL.adobeDark[1], 'adobe');
      [[-5.6,5.8],[1.2,5.8]].forEach(function(p){ F.box(p[0], 0, p[1], 0.18, 3.0, 0.18, 0, TIMBERC[0], 'timber'); });
      F.box(-2.2, 3.0, 5.2, 7.6, 0.1, 1.6, 0.0, RUSTC[0], 'rust');                               /* a sheet-iron shade */
      F.box(-4.2, 0, 6.4, 0.8, 0.75, 0.4, 0, PAL.paintBlack[1], 'metal');                          /* the yard's anvil and quench */
      F.cyl(-2.8, 0, 6.6, 0.45, 0.7, 0, PLANKC[2], 'plank'); });

  /* ---- the surgeon's infirmary: the ward, the surgery and a kitchen */
  blockAsset('site_infirmary', { family:'house', wealth:[0.3,0.6], h:5.0 },
    function(F){ return { wall:WHITEC[0], fam:'plaster', roof:ADOBEC[1] }; },
    function(F){ F.box(-2.5, 3.0, 5.02, 6.6, 0.3, 0.08, 0, MOSBLUEC[0], 'paintcol');
      F.lantern(-1.5, 2.6, 5.3, 0.7, 10, 0); });

  /* ---- the commander's house: the reception hall, the office, the bedroom and the kitchen; a pergola on the roof */
  blockAsset('site_commander_house', { family:'house', wealth:[0.6,0.9], h:7.2 },
    function(F){ return { wall:WHITEC[2], fam:'plaster', roof:ADOBEC[0] }; },
    function(F){ F.box(0, 4.0, 7.03, 12.6, 0.3, 0.08, 0, MOSBLUEC[1], 'mosaic');
      torons(F, -5.4, 6.4, 3.4, 7.04, 1, 1.4);
      var y = 4.72; [[-5.2,-6.2],[-0.8,-6.2],[-5.2,-1.0],[-0.8,-1.0]].forEach(function(p){ F.box(p[0], y, p[1], 0.14, 2.2, 0.14, 0, TIMBERC[0], 'timber'); });
      F.box(-3.0, y+2.2, -3.6, 4.8, 0.08, 5.6, 0, THATCHC[1], 'thatch');
      F.lantern(-0.3, 2.5, 7.3, 0.7, 10, 0); });

  /* ---- an officer's house: living room, bedroom, kitchen and store */
  blockAsset('site_officers_house', { family:'house', wealth:[0.35,0.6], h:5.0 },
    function(F){ return { wall:ga(F,3) }; },
    function(F){ torons(F, -5.0, 5.0, 3.1, 5.55, 1, 1.65);
      F.box(-2, 2.45, 6.0, 2.2, 0.08, 1.1, 0, THATCHC[0], 'thatch');
      [-3.0, -1.0].forEach(function(x){ F.box(x, 0, 6.45, 0.12, 2.45, 0.12, 0, TIMBERC[1], 'timber'); }); });

  /* ---- two family homes under one roof: a one-room home each (bed, hearth, food and chest) and a store behind */
  blockAsset('site_family_row', { family:'house', wealth:[0,0.35], h:4.4 },
    function(F){ return { wall:ga(F,4) }; },
    function(F){ [-2.75, 2.75].forEach(function(x){ F.box(x, 2.3, 6.0, 1.8, 0.08, 1.0, 0, THATCHC[2], 'thatch');
        [x-0.8, x+0.8].forEach(function(px){ F.box(px, 0, 6.4, 0.1, 2.3, 0.1, 0, TIMBERC[0], 'timber'); }); });
      [-4.2, 1.3].forEach(function(x, i){ F.cone(x, 3.32, -4.6, 0.2, 0.5, 0, ADOBEC[(i+1)%ADOBEC.length], 'adobe'); }); });

  /* ---- Lasso: the Guild's caravanserai: the taproom, its kitchen and store, the drovers' dormitory; a yellow Guild band */
  blockAsset('site_caravanserai', { family:'house', wealth:[0.3,0.6], h:5.2 },
    function(F){ return { wall:ga(F,0) }; },
    function(F){ F.box(0, 3.6, 6.03, 13.4, 0.3, 0.08, 0, PAL.paintYellow[0], 'paintcol');
      [[-6.4,7.6],[1.4,7.6]].forEach(function(p){ F.box(p[0], 0, p[1], 0.16, 2.9, 0.16, 0, TIMBERC[0], 'timber'); });
      F.box(-2.5, 2.9, 6.8, 8.2, 0.1, 1.8, 0, THATCHC[0], 'thatch');
      F.lantern(-2.5, 2.7, 6.3, 0.8, 12, 0); F.lantern(4.5, 2.7, 6.3, 0.7, 10, 0); });

  /* ---- Lasso: the Guild's counting house: the counting room, the factor's quarters, the strong store; Sahel pinnacles at the door */
  blockAsset('site_counting_house', { family:'house', wealth:[0.4,0.7], h:6.4 },
    function(F){ return { wall:ga(F,1) }; },
    function(F, o){ [-2.6, -0.4].forEach(function(x){ F.fr5(x, 0, 4.85, 0.7, 5.6, 0.7, 0, shade(o.wall, 0.04), 'adobe'); F.cone(x, 5.55, 4.85, 0.26, 0.7, 0, o.wall, 'adobe'); });
      torons(F, -5.0, 0.6, 3.2, 4.55, 1, 1.4);
      F.box(-1.5, 2.7, 4.56, 1.6, 0.22, 0.08, 0, PAL.paintYellow[0], 'paintcol'); });

  /* ---- Lasso: the Geomancers' survey house: the chapter room (the strata table), the assay room, the crew's bunks; a survey
     mast and its brass vane on the roof; the Geomancers' blue */
  blockAsset('site_survey_house', { family:'house', wealth:[0.4,0.7], h:9.6 },
    function(F){ return { wall:ga(F,2) }; },
    function(F){ F.box(-3.25, 3.4, 5.03, 6.0, 0.3, 0.08, 0, 0x2f6aa0, 'paintcol');
      F.cyl(-4.6, 4.56, -3.2, 0.12, 4.6, 0, TIMBERC[0], 'timber'); F.box(-4.6, 8.9, -3.2, 1.2, 0.08, 0.3, 0, BRASSC[0], 'metal');
      F.ball(-4.6, 9.3, -3.2, 0.18, BRASSC[1], 'metal'); });

  /* ---- Lasso: the Geomancers' workshop and its store, a sheet-iron shade over the bench yard */
  blockAsset('site_geo_workshop', { family:'house', wealth:[0.3,0.6], h:5.4 },
    function(F){ return { wall:ga(F,3) }; },
    function(F){ F.box(-3.25, 3.2, 5.53, 5.8, 0.3, 0.08, 0, 0x2f6aa0, 'paintcol');
      [[-6.0,6.9],[-0.5,6.9]].forEach(function(p){ F.box(p[0], 0, p[1], 0.16, 2.9, 0.16, 0, TIMBERC[0], 'timber'); });
      F.box(-3.25, 2.9, 6.25, 6.2, 0.1, 1.5, 0, RUSTC[1], 'rust'); });
})();
