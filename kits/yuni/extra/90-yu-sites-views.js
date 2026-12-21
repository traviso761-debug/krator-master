/* ==================== kits/yuni extra 90: the sites' views (build.py --sites only) ====================
   Named presets for the host's view select and the verify's --views: each site whole from above, from its approach, and a
   few close looks, all from the records (71-yu-sites-draw.js YS_SITES). [eye x, y, z, target x, y, z] in sheet metres. */
(function(){
  function at(id, x, z){ var o = YS_SITES.origin[id]; return [o[0] + x, o[1] + z]; }
  function V(name, id, ex, ey, ez, tx, ty, tz){ var e = at(id, ex, ez), t = at(id, tx, tz); YS_VIEWS[name] = [e[0], ey, e[1], t[0], ty, t[1]]; }
  V('Ranger HQ from above', 'ranger_hq', -30, 150, 120, -25, 0, -4);
  V('Ranger HQ from the road', 'ranger_hq', -190, 26, 40, -40, 6, -4);
  V('Ranger HQ gate and bounty board', 'ranger_hq', -112, 9, -26, -70, 6, -2);
  V('Ranger HQ parade and hall', 'ranger_hq', 4, 14, 30, 0, 7, -30);
  V('Ranger HQ salvage yard and smithy', 'ranger_hq', 6, 12, 2, 40, 3, 14);
  V('Ranger HQ from the south east', 'ranger_hq', 150, 60, 150, 10, 4, 0);
  V('Lasso from above', 'lasso', 0, 105, 85, 0, 0, 6);
  V('Lasso, the well between the compounds', 'lasso', 4, 12, 40, 0, 3, -2);
  V('Lasso, the Guild compound', 'lasso', -22, 22, 32, -52, 3, 0);
  V('Lasso, the Geomancers compound', 'lasso', 30, 20, 26, 54, 3, -6);
  /* inside the buildings (59v, 66): an eye in a piece's own frame (x right, z to its front), so the views follow the records */
  function piece(id, role, n){ var S = YS_SITES.list.filter(function(s){ return s.id === id; })[0]; return S.pieces.filter(function(p){ return p.role === role; })[n || 0]; }
  function lp(p, lx, lz){ var c = Math.cos(p.ry), s = Math.sin(p.ry); return [p.x + lx*c + lz*s, p.z - lx*s + lz*c]; }
  function IV(name, id, role, n, e, t){ var p = piece(id, role, n), a = lp(p, e[0], e[2]), b = lp(p, t[0], t[2]); V(name, id, a[0], e[1], a[1], b[0], t[1], b[1]); }
  IV('Inside the Rangers hall', 'ranger_hq', 'hall', 0, [3.5, 2.2, 5.6], [-2.5, 1.2, -6.5]);
  IV('Inside a barracks dormitory', 'ranger_hq', 'barracks', 0, [-6.2, 1.9, 3.6], [-12.5, 0.6, -3.0]);
  IV('Inside the officers house', 'ranger_hq', 'officers', 0, [0.6, 1.9, 4.6], [-4.0, 0.7, -0.2]);
  IV('Inside the Lasso taproom', 'lasso', 'lodging', 0, [1.2, 1.9, 5.2], [-6.0, 0.8, -0.5]);
  IV('Inside the Geomancers chapter room', 'lasso', 'survey-house', 0, [-0.9, 1.9, 4.2], [-5.8, 0.8, -4.2]);
  IV('Inside a watch tower guard room', 'ranger_hq', 'corner-tower', 3, [-2.6, 1.8, -2.6], [2.4, 0.8, 2.6]);
  IV('Lasso, the hired hands huts', 'lasso', 'hands', 1, [6, 5, 16], [0, 1.5, 0]);
  /* the cut-away (open the page with ?roofs=0): the rooms seen from above */
  IV('Rooms of the fort gate from above', 'ranger_hq', 'gate', 0, [0, 18, -14], [0, 0, 0]);
  IV('Rooms of the hired hands huts from above', 'lasso', 'hands', 1, [4, 16, 13], [0, 0, -1]);
  IV('Rooms of the Rangers hall from above', 'ranger_hq', 'hall', 0, [0, 19, 15], [0, 0, -1.5]);
  IV('Rooms of the barracks from above', 'ranger_hq', 'barracks', 0, [0, 15, 12], [0, 0, -0.5]);
  IV('Rooms of the north range from above', 'ranger_hq', 'commander', 0, [4, 18, 15], [-2, 0, -1]);
  IV('Rooms of the family rows from above', 'ranger_hq', 'families', 2, [6, 15, 13], [6, 0, -0.5]);
  IV('Rooms of the Guild compound from above', 'lasso', 'lodging', 0, [6, 20, 15], [-8, 0, 1]);
  IV('Rooms of the Geomancers compound from above', 'lasso', 'survey-house', 0, [3, 18, 14], [-4, 0, 0]);
  /* S2 and S3 (2026-12-21): Upsprings, Downback, Spindle Fan */
  V('Upsprings from above', 'upsprings', 0, 175, 150, 0, 0, 12);
  V('Upsprings, the spring and the well-house', 'upsprings', 16, 9, -22, -2, 4, -58);
  V('Upsprings, the muster yard', 'upsprings', -62, 15, 62, 2, 3, 18);
  V('Upsprings, down the fan', 'upsprings', 0, 28, 132, 0, 0, 55);
  V('Downback from below', 'downback', 60, 46, 150, -5, 8, -25);
  V('Downback, the switchback from the east', 'downback', 190, 34, -4, 50, 8, -22);
  V('Downback, the relay bench', 'downback', 62, 22, 8, -25, 10, -26);
  V('Downback, the upper bench', 'downback', -10, 28, -28, 10, 17, -68);
  V('Downback, the Tabisti quarter', 'downback', -10, 9, 52, -30, 2, 20);
  V('Spindle Fan from above', 'spindle_fan', 0, 190, 190, 0, 0, -5);
  V('Spindle Fan, the waystation', 'spindle_fan', 24, 10, -42, 0, 5, -80);
  V('Spindle Fan, homesteads along the leat', 'spindle_fan', -190, 12, 6, -60, 2, 18);
  V('Spindle Fan, a claim at the edge', 'spindle_fan', -172, 7, 52, -200, 1, 24);
  IV('Inside the Order well-house', 'upsprings', 'well-house', 0, [2.6, 1.9, 4.6], [-2.2, 1.0, -1.0]);
  IV('Inside the Upsprings serai taproom', 'upsprings', 'serai', 0, [1.2, 1.9, 5.2], [-6.0, 0.8, -0.5]);
  IV('Inside a Tabisti house', 'downback', 'tabisti-house', 2, [0.2, 1.8, 4.2], [-4.6, 0.8, -0.2]);
  IV('Inside the waystation common room', 'spindle_fan', 'waystation', 0, [4.0, 2.0, 6.2], [-3.5, 1.0, -1.0]);
  IV('Inside a frontier homestead', 'spindle_fan', 'homestead', 2, [-2.2, 1.8, -0.4], [-6.4, 0.8, -5.6]);
  IV('Rooms of the Upsprings serai from above', 'upsprings', 'serai', 0, [4, 18, 14], [0, 0, 0]);
  IV('Rooms of the Downback relay from above', 'downback', 'serai', 1, [8, 26, 18], [-6, 8, 0]);
  IV('Rooms of the waystation from above', 'spindle_fan', 'waystation', 0, [0, 22, 17], [0, 0, -1]);
  IV('Rooms of a homestead from above', 'spindle_fan', 'homestead', 2, [3, 15, 12], [0, 0, -1]);
  /* S4 to S6 (2026-12-21): Darling, Ostrukh-on-Water, Sista Riba, Bissa, Pit-Head 04 */
  V('Darling from above', 'darling', 0, 170, 175, 0, 0, 5);
  V('Darling, the south gate and the serai yard', 'darling', 18, 12, 92, 0, 3, 40);
  V('Darling, the square and the frontier hall', 'darling', 10, 12, 20, -32, 5, 0);
  V('Ostrukh from the lake', 'ostrukh', 40, 40, 150, 0, 4, -30);
  V('Ostrukh, the terraces and the priory', 'ostrukh', -40, 22, -2, 0, 8, -62);
  V('Ostrukh, the quay', 'ostrukh', -70, 9, 40, 0, 2, 28);
  V('Sista Riba from above', 'sista_riba', 0, 160, 190, 0, 0, 10);
  V('Sista Riba, the river road', 'sista_riba', -100, 9, 20, 0, 3, 18);
  V('Sista Riba, the bridge and the river', 'sista_riba', 30, 12, 90, 0, 1, 50);
  V('Bissa from above', 'bissa', 0, 180, 170, 20, 0, 20);
  V('Bissa, the oil field and the tanks', 'bissa', 120, 18, 110, 170, 3, 20);
  V('Bissa, the workers lines', 'bissa', 0, 10, -36, 0, 2, 40);
  V('Pit-Head from above', 'pit_head', 0, 170, 120, 0, 0, -40);
  V('Pit-Head, the kettles and the claims', 'pit_head', 40, 14, 50, 0, 2, 0);
  V('Pit-Head, the rim gantry', 'pit_head', 30, 14, -110, 0, 4, -150);
  IV('Inside the Darling frontier hall', 'darling', 'hall', 0, [3.0, 2.0, 6.0], [-3.0, 1.0, -2.0]);
  IV('Inside the Ostrukh priory', 'ostrukh', 'priory', 0, [3.0, 8.0, 6.0], [-3.0, 7.0, -0.5]);
  IV('Inside a courtyard house', 'sista_riba', 'courtyard', 2, [-5.5, 1.8, 6.5], [-5.5, 0.8, -6.5]);
  IV('Inside a workers line home', 'bissa', 'workers', 0, [-9.0, 1.7, 3.0], [-9.0, 0.7, -3.5]);
  IV('Inside a felt claim', 'pit_head', 'claim', 0, [0.0, 1.6, 2.6], [0.0, 0.6, -2.5]);
  IV('Rooms of the Darling gate from above', 'darling', 'gate', 1, [0, 16, 12], [0, 0, 0]);
  IV('Rooms of a courtyard house from above', 'sista_riba', 'courtyard', 2, [0, 20, 16], [0, 0, 0]);
  IV('Rooms of the Ostrukh priory from above', 'ostrukh', 'priory', 0, [0, 28, 18], [0, 6, 0]);
})();
