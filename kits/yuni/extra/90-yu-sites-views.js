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
})();
