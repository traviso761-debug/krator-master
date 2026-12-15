/* ==================== kits/yuni extra 69: the sites page's row filter (build.py --sites only) ====================
   The kit sheet (targets/sheet/70-ys-sheet.js) lays out every ASSET with no `kit` field. On the sites page only the sites'
   own pieces (59t, keys site_*) go in the rows; the town's pieces the sites place (kits/yuni 55-59o) are marked as the town's
   here so the rows leave them out, and 71-yu-sites-draw.js builds them where the sites' records put them. */
ASSETS.forEach(function(A){ if(!/^site_/.test(A.key) && !A.kit) A.kit = 'yuni-town'; });
