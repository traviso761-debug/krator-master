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

  /* ==== S2 and S3 (Travis, 2026-12-21: "do s2 and s3"; openworld/PLAN-YUNI-SITES.md 3.2, 3.3 and 5.1) ==== */
  /* ---- Upsprings: the Order's well-house over the spring's outflow, the town's one Gaudi piece: a parabolic portal under a
     trencadis band, a ribbed dome over the water hall, the Order's white and the spring's blue, the runnel out under the door */
  blockAsset('site_well_house', { family:'civic', wealth:[0.4,0.8], h:10.5 },
    function(F){ return { wall:WHITEC[0], fam:'plaster', roof:shade(WHITEC[0], -0.08) }; },
    function(F, o){ var c = o.wall;
      F.archband('adobe', 0, 0, 5.56, 0, 2.6, 3.6, 0.45, 0.35, shade(c, -0.14));
      F.box(0, 4.6, 5.53, 8.6, 0.5, 0.1, 0, MOSBLUEC[0], 'mosaic');                               /* the trencadis band */
      F.edome(0, 6.4, 2.0, 3.6, 2.6, 3.3, 0, shade(c, 0.04), 'plaster');                           /* the ribbed dome over the water hall */
      for(var r = 0; r < 8; r++){ var a = r*Math.PI/4; F.beam(Math.cos(a)*3.5, 6.5, 2.0+Math.sin(a)*3.2, 0, 9.0, 2.0, 0.16, 0.16, MOSBLUEC[1], 'mosaic'); }
      F.lathe('plaster', 0, 2.0, [[0.5,8.9,GILDC[0]],[0.28,9.5],[0.22,9.8],[0.3,10.1],[0.5,10.5]], MOSBLUEC[0]);
      [-1, 1].forEach(function(s){ F.fr5(s*7.0, 0, 6.05, 0.9, 5.4, 0.9, 0, c, 'plaster'); F.cone(s*7.0, 5.35, 6.05, 0.3, 1.1, 0, c, 'plaster');
        F.ball(s*7.0, 6.5, 6.05, 0.22, GILDC[1], 'metal'); });
      F.box(0, 0, 7.8, 0.8, 0.25, 4.4, 0, STONEC[1], 'adobe'); F.box(0, 0.2, 7.8, 0.45, 0.04, 4.4, 0, 0x3e6a7a, 'glass');   /* the runnel out */
      F.lantern(-1.9, 2.9, 5.9, 0.7, 10, 0); F.lantern(1.9, 2.9, 5.9, 0.7, 10, 0); });

  /* ---- a muster serai's range: the drovers' taproom, the dormitory, a shaded gallery and the Guild's yellow band */
  blockAsset('site_serai_range', { family:'house', types:['dwelling-multi'], wealth:[0.3,0.6], h:5.2 },
    function(F){ return { wall:ga(F,1) }; },
    function(F){ F.box(0, 3.6, 6.03, 13.4, 0.3, 0.08, 0, PAL.paintYellow[0], 'paintcol');
      [[-6.4,7.6],[0.4,7.6],[6.4,7.6]].forEach(function(p){ F.box(p[0], 0, p[1], 0.16, 2.9, 0.16, 0, TIMBERC[0], 'timber'); });
      F.box(0, 2.9, 6.8, 13.4, 0.1, 1.8, 0, THATCHC[0], 'thatch');
      torons(F, -6.2, 6.2, 4.0, 6.05, 1, 1.55);
      F.lantern(-2.5, 2.7, 6.3, 0.8, 12, 0); F.lantern(4.5, 2.7, 6.3, 0.7, 10, 0); });

  /* ---- a shop house: the shop's wide door under an awning, the trade's sign by variant (harness, water-skins and casks,
     chandler, cooper) */
  blockAsset('site_shop_house', { family:'house', wealth:[0.25,0.5], h:5.0, variants:4, variantNames:['harness maker', 'water-skins', 'chandler', 'cask maker'] },
    function(F){ return { wall:ga(F,F.variant) }; },
    function(F){ [-5.6, 0.6].forEach(function(x){ F.box(x, 0, 6.4, 0.14, 2.6, 0.14, 0, TIMBERC[1], 'timber'); });
      F.box(-2.5, 2.6, 5.75, 6.6, 0.08, 1.5, 0, F.variant % 2 ? 0x9c8a66 : THATCHC[1], F.variant % 2 ? 'cloth' : 'thatch');
      var v = F.variant;
      /* the trade's sign, beside the shop's door (x -3.5 to -1.5), never in front of it */
      if(v === 0){ F.box(-4.7, 1.3, 5.1, 0.9, 0.9, 0.08, 0, PLANKC[2], 'plank'); F.disc(-4.7, 1.75, 5.18, 0, 1, 0.3, 0.06, BRASSC[0], 'metal'); }
      else if(v === 1){ for(var i = 0; i < 3; i++) F.edome(-5.4+i*0.55, 0.9, 5.3, 0.25, 0.45, 0.2, 0, 0x7a5a3a, 'cloth'); }
      else if(v === 2){ for(var k = 0; k < 4; k++) F.cyl(-5.4+k*0.4, 1.4, 5.3, 0.06, 0.5, 0, WHITEC[1], 'plaster'); }
      else { [[-5.3,5.6],[-5.3,6.5],[-4.5,6.9]].forEach(function(q, j){ F.cyl(q[0], 0, q[1], 0.4, 1.0, 0, PLANKC[j%3], 'plank'); }); }
      torons(F, -5.0, 5.0, 3.3, 5.05, 1, 1.65); });

  /* ---- a middling house: a toron row, a shade over the door, a roof shelter */
  blockAsset('site_village_house', { family:'house', wealth:[0.35,0.6], h:5.0, variants:3 },
    function(F){ return { wall:ga(F,F.variant+2) }; },
    function(F){ torons(F, -5.0, 5.0, 3.1, 5.55, 1, 1.65);
      F.box(-2, 2.45, 6.0, 2.2, 0.08, 1.1, 0, THATCHC[F.variant%THATCHC.length], 'thatch');
      [-3.0, -1.0].forEach(function(x){ F.box(x, 0, 6.45, 0.12, 2.45, 0.12, 0, TIMBERC[1], 'timber'); });
      if(F.variant === 1) F.cone(3.6, 4.32, -3.4, 0.22, 0.6, 0, ADOBEC[2], 'adobe'); });

  /* ---- a poor house: one room and its store, a brush shade and a water jar */
  blockAsset('site_village_hut', { family:'house', wealth:[0,0.3], h:4.0, variants:3 },
    function(F){ return { wall:shade(ga(F,F.variant), -0.06), roof:PAL.adobeDark[1] }; },
    function(F){ [[-3.6,5.1],[-0.6,5.1]].forEach(function(p){ F.box(p[0], 0, p[1], 0.12, 2.2, 0.12, 0, TIMBERC[2], 'timber'); });
      F.box(-2.1, 2.2, 4.8, 3.4, 0.1, 1.4, 0, THATCHC[2], 'thatch');
      F.cone(2.4, 0, 5.0, 0.3, 0.65, 0, ADOBEC[1], 'adobe'); });

  /* ---- Downback's lower bench: a Tabisti house (lime-washed, a lattice porch, an indigo door band, a roof screen) */
  blockAsset('site_tabisti_house', { family:'house', wealth:[0.2,0.45], h:4.8, variants:2 },
    function(F){ return { wall:WHITEC[F.variant%WHITEC.length], fam:'plaster', roof:ADOBEC[1], door:0x2c3e6a }; },
    function(F){ [-5.2, -3.0, 0.8].forEach(function(x){ F.box(x, 0, 6.6, 0.14, 2.5, 0.14, 0, TIMBERC[0], 'timber'); });
      F.box(-2.2, 2.5, 5.85, 6.4, 0.1, 1.7, 0, PLANKC[1], 'plank');
      for(var i = 0; i < 8; i++) F.box(-5.0+i*0.8, 1.2, 6.62, 0.06, 1.2, 0.06, 0, PLANKC[2], 'plank');   /* the lattice */
      F.box(-1.5, 2.3, 5.04, 1.6, 0.22, 0.08, 0, 0x2c3e6a, 'paintcol');
      for(var j = 0; j < 5; j++) F.box(-5.0+j*2.5, 3.9, -4.85, 0.12, 0.8, 0.12, 0, TIMBERC[1], 'timber'); });

  /* ---- a toll gate on the highway: the two piers with their rooms, the lintel and the toll bar across the passage */
  blockAsset('site_toll_gate', { family:'prop', wealth:[0,1], h:6.5 },
    function(F){ return { wall:ga(F,3) }; },
    function(F, o){ F.box(0, 4.4, 0, 5.4, 1.2, 4.6, 0, shade(o.wall, -0.05), 'adobe');
      if(!YS_ROOFS_OFF) ysMerlons(F, 12, 5, 3.92, 0.45, o.wall);
      F.beam(-2.4, 1.1, 2.2, 2.4, 1.1, 2.2, 0.18, 0.18, PAL.paintYellow[0], 'timber');
      F.box(0, 5.0, 2.36, 1.6, 0.6, 0.08, 0, PAL.paintYellow[1], 'paintcol');
      F.lantern(-2.3, 3.2, 2.6, 0.7, 10, 0); F.lantern(2.3, 3.2, -2.6, 0.7, 10, 0); });

  /* ---- Spindle Fan: the frontier waystation, the expedition base (civic, so its Gaudi work): a catenary arch to the common
     room, the trencadis band, the stepped lantern over the map room, buttress cones; rammed loess and a flat mud roof */
  blockAsset('site_waystation', { family:'civic', wealth:[0.4,0.8], h:11.5 },
    function(F){ return { wall:ga(F,0) }; },
    function(F, o){ var c = o.wall;
      F.archband('adobe', 0, 0, 7.56, 0, 3.2, 4.4, 0.55, 0.4, shade(c, -0.14));
      F.box(0, 5.6, 7.04, 11.6, 0.45, 0.12, 0, MOSWARMC[0], 'mosaic');
      F.lathe('plaster', 0, -4.5, [[2.0,6.8,WHITEC[0]],[1.5,8.0],[1.0,9.0],[0.7,10.2],[0.9,11.0]], WHITEC[1]);
      F.ball(0, 11.2, -4.5, 0.3, GILDC[0], 'metal');
      [-11.5, -6, 6, 11.5].forEach(function(x){ F.fr5(x, 0, 7.4, 0.9, 4.0, 0.9, 0, c, 'adobe'); F.cone(x, 3.95, 7.4, 0.32, 1.0, 0, c, 'adobe'); });
      torons(F, -11.0, -6.6, 3.4, 7.04, 1, 1.4); torons(F, 6.6, 11.0, 3.4, 7.04, 1, 1.4);
      F.lantern(-2.4, 3.6, 7.5, 0.9, 14, 0); F.lantern(2.4, 3.6, 7.5, 0.9, 14, 0); });

  /* ---- the cable crews' rope store: the rope walk, the hemp store and the coil store, a twisting wheel and coils in the yard */
  blockAsset('site_rope_store', { family:'house', wealth:[0.2,0.5], h:5.0 },
    function(F){ return { wall:ga(F,2) }; },
    function(F){ F.box(0, 3.3, 4.05, 18.6, 0.25, 0.08, 0, PAL.paintYellow[1], 'paintcol');
      F.disc(5.5, 1.2, 5.2, 0, 1, 0.9, 0.14, TIMBERC[0], 'timber'); F.box(5.5, 0, 5.2, 0.2, 1.2, 0.3, 0, TIMBERC[1], 'timber');
      for(var i = 0; i < 3; i++) F.cyl(-1.8+i*1.4, 0, 5.4, 0.55, 0.55, 0, 0x9c8455, 'cloth'); });

  /* ---- the salt shed: one bay, the salt in sacks, a weighing beam over the door */
  blockAsset('site_salt_shed', { family:'house', wealth:[0,1], h:4.6 },
    function(F){ return { wall:ga(F,4) }; },
    function(F){ F.beam(-1.6, 2.9, 4.4, 1.6, 2.9, 4.4, 0.14, 0.14, TIMBERC[0], 'timber');
      for(var i = 0; i < 3; i++) F.edome(2.8+i*0.7, 0, 4.6, 0.32, 0.5, 0.26, 0, WHITEC[2], 'cloth'); });

  /* ---- the granary: two bays, Sahel cones on the roof over the vents, buttresses */
  blockAsset('site_granary', { family:'civic', wealth:[0,1], h:7.8 },
    function(F){ return { wall:ga(F,1) }; },
    function(F, o){ [-3.4, 3.4].forEach(function(x){ F.cone(x, 5.52, -1.2, 1.2, 2.2, 0, shade(o.wall, 0.05), 'adobe'); });
      [-6.8, 0, 6.8].forEach(function(x){ F.fr5(x, 0, 5.0, 0.8, 4.8, 0.6, 0, shade(o.wall, -0.04), 'adobe'); });
      torons(F, -6.0, 6.0, 4.6, 4.65, 1, 2.0); });

  /* ---- a frontier homestead: the longhouse at the back of its walled yard, the yard's gate, a hearth and a pen */
  blockAsset('site_homestead', { family:'house', wealth:[0.2,0.4], h:4.4, variants:3 },
    function(F){ return { wall:ga(F,F.variant+1), roof:PAL.adobeDark[1] }; },
    function(F, o){ var c = shade(o.wall, -0.06);
      F.box(-7.75, 0, 3.75, 0.5, 1.7, 6.5, 0, c, 'adobe');                                         /* the yard wall: west, */
      F.box(7.75, 0, 5.5, 0.5, 1.7, 3.0, 0, c, 'adobe');                                           /* east past the store, */
      F.box(-4.6, 0, 6.75, 6.8, 1.7, 0.5, 0, c, 'adobe'); F.box(4.6, 0, 6.75, 6.8, 1.7, 0.5, 0, c, 'adobe');   /* the front, the gate between */
      [-1.2, 1.2].forEach(function(x){ F.box(x, 0, 6.75, 0.4, 2.2, 0.6, 0, shade(c, 0.05), 'adobe'); });
      [0, 1, 2, 3, 4].forEach(function(i){ var a = i*1.257; F.box(-4.5+Math.cos(a)*0.45, 0, 3.6+Math.sin(a)*0.45, 0.22, 0.18, 0.22, a, STONEC[1], 'adobe'); });
      F.cone(-6.6, 0, 1.6, 0.3, 0.7, 0, ADOBEC[1], 'adobe');
      if(F.variant !== 2){ [[1.0,2.0],[3.0,2.0],[1.0,5.6],[3.0,5.6]].forEach(function(p){ F.box(p[0], 0, p[1], 0.12, 1.2, 0.12, 0, TIMBERC[2], 'timber'); });
        F.box(2.0, 0.9, 2.0, 2.0, 0.08, 0.08, 0, TIMBERC[2], 'timber'); F.box(2.0, 0.9, 5.6, 2.0, 0.08, 0.08, 0, TIMBERC[2], 'timber'); } });

  /* ---- a claim's dugout: the room cut into the loess, bermed to its roof behind and on both sides, the cut's walls and steps
     in front, a stovepipe through the sod */
  blockAsset('site_dugout', { family:'house', wealth:[0,0.2], h:3.4, variants:2 },
    function(F){ return { wall:shade(ADOBEC[(F.variant+3)%ADOBEC.length], -0.1), roof:PAL.adobeDark[1] }; },
    function(F){ var earth = shade(ADOBEC[0], -0.12);
      F.box(0, 0, -3.4, 9.0, 2.9, 1.2, 0, earth, 'adobe');
      [-1, 1].forEach(function(s){ F.box(s*4.1, 0, -0.9, 0.8, 2.9, 6.2, 0, earth, 'adobe'); F.box(s*1.4, 0, 3.1, 0.3, 1.0, 1.8, 0, earth, 'adobe'); });
      if(!YS_ROOFS_OFF) F.box(0, 2.92, -0.3, 8.8, 0.3, 5.2, 0, 0x6f7a3a, 'thatch');              /* the sod over the roof */
      F.cyl(2.4, 2.9, -1.6, 0.12, 1.1, 0, RUSTC[0], 'rust'); });

  /* ==== S4 to S6 (Travis, 2026-12-21: "do s4-6"; openworld/PLAN-YUNI-SITES.md 3.4, 3.5, 5.2, 5.3, 5.4) ==== */
  /* the basin's dry-stone basalt (the Yuni engine's rock family: the frontier page's basalt family stays on that page) under sod */
  var BASALT = function(F, i){ return shade(ROCKC[(F.variant + (i||0)) % ROCKC.length], -0.18); }, SOD = 0x5f6c34;
  function sod(F, w, d, y, x, z){ if(!YS_ROOFS_OFF) F.box(x||0, y, z||0, w, 0.3, d, 0, SOD, 'thatch'); }
  /* ---- Darling: a homestead of dry-stone basalt under sod, its walled yard */
  blockAsset('site_stone_homestead', { family:'house', wealth:[0.2,0.4], h:4.6, variants:3 },
    function(F){ return { wall:BASALT(F), fam:'rock', roof:PAL.adobeDark[1] }; },
    function(F, o){ var c = shade(o.wall, 0.04);
      sod(F, 15.4, 7.4, 3.92, 0, -3.0);
      F.box(-7.75, 0, 3.75, 0.6, 1.5, 6.5, 0, c, 'rock'); F.box(7.75, 0, 5.5, 0.6, 1.5, 3.0, 0, c, 'rock');
      F.box(-4.6, 0, 6.75, 6.8, 1.5, 0.6, 0, c, 'rock'); F.box(4.6, 0, 6.75, 6.8, 1.5, 0.6, 0, c, 'rock');
      F.cone(-6.4, 0, 1.6, 0.3, 0.7, 0, ADOBEC[1], 'adobe');
      if(F.variant !== 1){ [[1.0,2.0],[3.0,2.0],[1.0,5.6],[3.0,5.6]].forEach(function(p){ F.box(p[0], 0, p[1], 0.12, 1.2, 0.12, 0, TIMBERC[2], 'timber'); }); } });

  /* ---- the factor's (agronomist's) big house: banco with a basalt plinth, a glazed upper window (glass is rich-only), a roof
     pergola */
  blockAsset('site_factor_house', { family:'house', wealth:[0.6,0.9], h:7.0 },
    function(F){ return { wall:WHITEC[1], fam:'plaster', roof:ADOBEC[0] }; },
    function(F){ F.box(0, 0, 6.6, 15.2, 0.7, 0.2, 0, shade(ROCKC[0], -0.15), 'rock');
      torons(F, -7.0, 7.0, 3.6, 6.55, 1, 1.75);
      F.box(-1.5, 2.55, 7.2, 2.6, 0.08, 1.2, 0, THATCHC[0], 'thatch'); [-2.7, -0.3].forEach(function(x){ F.box(x, 0, 7.7, 0.12, 2.55, 0.12, 0, TIMBERC[1], 'timber'); });
      var y = 4.72; [[-6.6,-5.8],[-2.6,-5.8],[-6.6,-1.4],[-2.6,-1.4]].forEach(function(p){ F.box(p[0], y, p[1], 0.14, 2.2, 0.14, 0, TIMBERC[0], 'timber'); });
      F.box(-4.6, y+2.2, -3.6, 4.4, 0.08, 4.8, 0, THATCHC[1], 'thatch');
      F.lantern(-1.5, 2.4, 7.0, 0.7, 10, 0); });

  /* ---- Darling's gate: basalt piers with rooms, a timber lintel and walk over the passage, the leaves in the passage */
  blockAsset('site_basalt_gate', { family:'prop', wealth:[0,1], h:7.0 },
    function(F){ return { wall:BASALT(F,1), fam:'rock', roof:PAL.adobeDark[1] }; },
    function(F, o){ F.box(0, 4.0, 0, 5.4, 1.1, 6.0, 0, o.wall, 'rock'); sod(F, 14.2, 6.2, 4.1);
      F.beam(-2.5, 3.9, 3.0, 2.5, 3.9, 3.0, 0.3, 0.3, TIMBERC[0], 'timber');
      F.door(0, 0, 0, 1, 5.0, 3.8, PLANKC[0], 0, { style:'double', to:'street' });
      F.lantern(-2.3, 3.2, 3.2, 0.7, 10, 0); F.lantern(2.3, 3.2, -3.2, 0.7, 10, 0); });

  /* ---- Darling's frontier hall (civic, so its Gaudi work): a catenary porch on leaning basalt piers, the trencadis band, a
     stepped lantern over the hall */
  blockAsset('site_frontier_hall', { family:'civic', wealth:[0.4,0.8], h:10.5 },
    function(F){ return { wall:ga(F,2) }; },
    function(F, o){ F.archband('adobe', 0, 0, 7.56, 0, 3.0, 4.2, 0.5, 0.4, shade(o.wall, -0.14));
      F.box(0, 5.2, 7.04, 11.6, 0.45, 0.12, 0, MOSGREENC[0], 'mosaic');
      [-5.2, 5.2].forEach(function(x){ F.fr5(x, 0, 8.0, 1.0, 4.6, 1.0, 0, BASALT(F), 'rock'); F.cone(x, 4.55, 8.0, 0.4, 1.0, 0, o.wall, 'adobe'); });
      F.lathe('plaster', 0, 2.0, [[1.6,6.4,WHITEC[0]],[1.2,7.6],[0.8,8.6],[0.55,9.6],[0.8,10.4]], WHITEC[1]);
      F.ball(0, 10.6, 2.0, 0.28, GILDC[0], 'metal');
      F.lantern(-2.2, 3.4, 7.5, 0.9, 14, 0); F.lantern(2.2, 3.4, 7.5, 0.9, 14, 0); });

  /* ---- Ostrukh's byre: the wide byre door, a hay loft gable, a tethering rail */
  blockAsset('site_byre', { family:'house', wealth:[0.1,0.3], h:5.6 },
    function(F){ return { wall:ga(F,3) }; },
    function(F){ F.box(-2.5, 4.42, 0, 12.6, 1.0, 9.2, 0, THATCHC[2], 'thatch');
      F.beam(-8.5, 1.1, 6.2, 3.5, 1.1, 6.2, 0.12, 0.12, TIMBERC[1], 'timber');
      [-8.5, -2.5, 3.5].forEach(function(x){ F.box(x, 0, 6.2, 0.14, 1.2, 0.14, 0, TIMBERC[1], 'timber'); }); });

  /* ---- Ostrukh's priory (civic, the Order): Yuni earth on Xanadu terraces, a white chapter with its blue band, a ribbed dome,
     the Order's gilt finial */
  blockAsset('site_priory', { family:'civic', wealth:[0.5,0.9], h:11.0 },
    function(F){ return { wall:WHITEC[2], fam:'plaster', roof:shade(WHITEC[2], -0.08) }; },
    function(F, o){ F.archband('adobe', 0, 0, 7.56, 0, 2.8, 4.0, 0.45, 0.35, shade(o.wall, -0.14));
      F.box(0, 5.0, 7.04, 9.6, 0.45, 0.1, 0, MOSBLUEC[1], 'mosaic');
      F.edome(0, 6.6, 3.0, 3.6, 2.6, 3.4, 0, shade(o.wall, 0.04), 'plaster');
      F.lathe('plaster', 0, 3.0, [[0.4,9.1,GILDC[0]],[0.22,9.8],[0.3,10.3],[0.45,11.0]], GILDC[1]);
      [-11, 11].forEach(function(x){ F.fr5(x, 0, 8.4, 0.9, 5.2, 0.9, 0, o.wall, 'plaster'); F.ball(x, 5.4, 8.4, 0.24, GILDC[1], 'metal'); });
      F.lantern(-1.8, 3.0, 7.9, 0.7, 10, 0); F.lantern(1.8, 3.0, 7.9, 0.7, 10, 0); });

  /* ---- Sista Riba's courtyard house: the court's wall and gate on the road, a vine pergola over the court, a well-head */
  blockAsset('site_courtyard_house', { family:'house', wealth:[0.4,0.7], h:5.0, variants:3 },
    function(F){ return { wall:ga(F,F.variant+1) }; },
    function(F, o){ var c = shade(o.wall, -0.05);
      F.box(-2.4, 0, 7.75, 2.2, 2.2, 0.5, 0, c, 'adobe'); F.box(2.4, 0, 7.75, 2.2, 2.2, 0.5, 0, c, 'adobe');
      [-1.35, 1.35].forEach(function(x){ F.box(x, 0, 7.75, 0.4, 2.7, 0.6, 0, shade(c, 0.05), 'adobe'); });
      F.door(0, 7.75, 0, 1, 2.3, 2.3, PLANKC[2], 0, { style:'double', to:'court' });
      [[-2.8,0.6],[2.8,0.6],[-2.8,6.2],[2.8,6.2]].forEach(function(p){ F.box(p[0], 0, p[1], 0.12, 2.6, 0.12, 0, TIMBERC[1], 'timber'); });
      for(var i = 0; i < 6; i++) F.box(-2.8+i*1.12, 2.6, 3.4, 0.08, 0.08, 5.8, 0, TIMBERC[2], 'timber');
      F.tree(-1.6, 4.6, 'shrub', 1.0, 2.5); F.cyl(1.2, 0, 3.0, 0.55, 0.8, 0, STONEC[1], 'adobe');
      torons(F, -7.6, -3.9, 3.2, 8.05, 1, 1.2); });

  /* ---- the mill: the undershot wheel on its leat side (west), the race, the millstones' chute, sacks */
  blockAsset('site_mill', { family:'house', wealth:[0.3,0.5], h:6.4 },
    function(F){ return { wall:ga(F,0) }; },
    function(F){ F.disc(-7.6, 2.2, 0, 1, 0, 2.2, 0.5, TIMBERC[0], 'timber'); F.cyl(-7.9, 2.0, 0, 0.18, 0.4, 0, PAL.paintBlack[1], 'metal');
      for(var k = 0; k < 8; k++){ var a = k*Math.PI/4; F.box(-7.6, 2.2+Math.sin(a)*2.0, Math.cos(a)*2.0, 0.6, 0.12, 0.5, 0, TIMBERC[1], 'timber'); }
      F.box(-8.9, 0, 0, 1.6, 0.5, 9.6, 0, STONEC[1], 'adobe'); F.box(-8.9, 0.45, 0, 1.0, 0.04, 9.6, 0, 0x3e6a7a, 'glass');
      for(var j = 0; j < 3; j++) F.edome(-4.8+j*0.7, 0, 5.4, 0.3, 0.55, 0.25, 0, WHITEC[1], 'cloth'); });

  /* ---- the small chapter house (civic): white, the Order's blue band, a parabolic door arch, a gilt finial on a short lantern */
  blockAsset('site_chapter_house', { family:'civic', wealth:[0.4,0.8], h:9.0 },
    function(F){ return { wall:WHITEC[0], fam:'plaster', roof:shade(WHITEC[0], -0.08) }; },
    function(F, o){ F.archband('adobe', -2.5, 0, 5.56, 0, 2.4, 3.4, 0.4, 0.3, shade(o.wall, -0.14));
      F.box(-2.5, 4.4, 5.03, 8.4, 0.4, 0.08, 0, MOSBLUEC[0], 'mosaic');
      F.lathe('plaster', -2.5, 0, [[1.0,6.0,WHITEC[1]],[0.7,7.2],[0.45,8.0],[0.6,8.6]], WHITEC[1]); F.ball(-2.5, 8.8, 0, 0.22, GILDC[0], 'metal');
      F.lantern(-4.4, 2.8, 5.4, 0.7, 10, 0); });

  /* ---- Bissa's still: the column and its condenser coil outside, the drum rack, the Geomancers' blue */
  blockAsset('site_still', { family:'house', wealth:[0.3,0.6], h:11.0 },
    function(F){ return { wall:ga(F,1) }; },
    function(F){ F.box(-3, 3.4, 5.03, 9.6, 0.3, 0.08, 0, 0x2f6aa0, 'paintcol');
      F.cyl(-6.0, 0, 6.6, 0.8, 10.6, 0, TARNC[0], 'metal'); F.cyl(-6.0, 10.5, 6.6, 0.95, 0.3, 0, TARNC[1], 'metal');
      F.beam(-6.0, 9.0, 6.6, -2.0, 3.0, 6.6, 0.2, 0.2, BRASSC[0], 'metal');
      F.cyl(-2.0, 0, 6.6, 0.7, 3.0, 0, BRASSC[1], 'metal');
      for(var i = 0; i < 4; i++) F.cyl(3.0+i*1.2, 0, 6.2, 0.45, 1.2, 0, i%2 ? 0x2f6aa0 : RUSTC[1], 'metal'); });

  /* ---- Bissa's workers' lines: a sheet-iron shade along the front, a hearth jar at each door */
  blockAsset('site_workers_line', { family:'house', types:['dwelling-multi'], wealth:[0,0.25], h:4.4, variants:2 },
    function(F){ return { wall:shade(ga(F,F.variant+3), -0.06), roof:PAL.adobeDark[1] }; },
    function(F){ F.box(0, 2.4, 4.75, 23.6, 0.08, 1.4, 0, RUSTC[F.variant%RUSTC.length], 'rust');
      for(var i = 0; i <= 4; i++) F.box(-11.8+i*5.9, 0, 5.4, 0.12, 2.4, 0.12, 0, TIMBERC[2], 'timber');
      [-10.6, -4.6, 1.4, 7.4].forEach(function(x){ F.cone(x, 0, 4.9, 0.28, 0.6, 0, ADOBEC[1], 'adobe'); }); });

  /* ---- Pit-Head 04: a Roper's felt claim: felt walls over the frame, a felt dome over the room, a tarred apron */
  blockAsset('site_felt_claim', { family:'house', wealth:[0,0.2], h:4.2, variants:3 },
    function(F){ return { wall:[0x8a7a62, 0x6e6252, 0x9a8a70][F.variant%3], fam:'cloth', roof:0x5a4e40, top:false }; },
    function(F, o){ if(!YS_ROOFS_OFF) F.edome(0, 2.8, 0, 3.4, 1.3, 3.4, 0, shade(o.wall, -0.08), 'cloth');
      F.box(0, 0, 4.0, 3.0, 0.05, 1.2, 0, PAL.paintBlack[0], 'adobe'); F.cyl(2.4, 0, 4.0, 0.25, 0.6, 0, RUSTC[0], 'rust'); });

  /* ---- the ingot store: the racks drawn along the back (what they hold is what the store holds: godot/krator/CARGO.md), the
     wax ingots stacked on them, the tally board */
  blockAsset('site_ingot_store', { family:'house', wealth:[0,1], h:5.0 },
    function(F){ return { wall:ga(F,2) }; },
    function(F){ F.box(-2.5, 2.8, 4.03, 3.0, 0.5, 0.08, 0, PLANKC[1], 'plank');
      F.box(4.0, 0, 5.0, 2.4, 0.9, 1.0, 0, PLANKC[2], 'plank'); });

  /* ---- the fodder and food store: a hay rick against it, a cart shade */
  blockAsset('site_fodder_store', { family:'house', wealth:[0,1], h:5.2 },
    function(F){ return { wall:ga(F,4) }; },
    function(F){ F.edome(-7.6, 0, -1.5, 0.9, 2.2, 2.4, 0, THATCHC[0], 'thatch');
      F.box(3.5, 2.6, 5.0, 6.4, 0.08, 2.0, 0, RUSTC[0], 'rust'); [0.6, 6.4].forEach(function(x){ F.box(x, 0, 5.9, 0.12, 2.6, 0.12, 0, TIMBERC[1], 'timber'); }); });

  /* ---- a windlass house on the rim: the drum's axle through the wall, the cable out over the drop (south) */
  blockAsset('site_windlass_house', { family:'house', wealth:[0,1], h:6.4 },
    function(F){ return { wall:BASALT(F,2), fam:'rock' }; },
    function(F){ F.cyl(-2.0, 2.4, 5.4, 0.5, 0.5, 0, TIMBERC[0], 'timber');
      F.beam(-2.0, 2.6, 5.5, -2.0, 0.4, 12.0, 0.08, 0.08, 0x3a3226, 'rope'); sod(F, 8.2, 10.2, 5.72, -2, 0); });

  /* ---- the rim bothy: dry-stone under sod, a smoke hole and a water barrel */
  blockAsset('site_bothy', { family:'house', wealth:[0,0.2], h:4.0 },
    function(F){ return { wall:BASALT(F,0), fam:'rock', roof:PAL.adobeDark[1] }; },
    function(F){ sod(F, 5.5, 8.2, 3.52, -1.85, 0); F.cyl(-3.4, 0, 4.6, 0.4, 0.9, 0, PLANKC[2], 'plank'); });
})();
