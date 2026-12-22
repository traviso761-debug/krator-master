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
})();
