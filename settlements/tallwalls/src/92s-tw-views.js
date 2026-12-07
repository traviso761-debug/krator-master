/* ================================================================= TALLWALLS CAMERA VIEWS
   [G data] Curated inspection and acceptance views across Tallwalls' twin 494 m Great Veil waterfalls, Cataract
   Switchback, Brink Bridges, Vrinemeton Citadel, Captured Biogel & Genepriest Hormone Sanctuary, Freedmen's Courts,
   Undergate Skylight & Waterfall Wheel Smithies, and Veil Basin paddies.
   Strictly alphanumeric, spaces, and hyphens in view keys (tools/check_views.py). */

(function () {
  for (const k in VIEWS) delete VIEWS[k];
  Object.assign(VIEWS, {
    'Opening': [-285, 575, -760, 12, 340, -240],
    'Overview': [-680, 920, -1180, 20, 380, -80],
    'Great Veil Twin Waterfalls and Plunge Basin': [0, 225, -820, 0, 55, -515],
    'Cataract Switchback and Brink Bridges': [310, 548, -420, 145, 502, -285],
    'Vrinemeton Hall of the Unchained and Skylight': [0, 542, -74, 0, 524, 42],
    'Captured Biogel and Genepriest Sanctuary': [-14, 535, 36, -46, 526, 36],
    'Council of Torcs and Clan Roundhall': [12, 536, 42, 46, 526, 38],
    'Middle Spiral Avenue and Freedmens Courts': [-172, 526, 26, -144, 514, 62],
    'Undergate Skylight Vault and Reserve Biogel': [-8, 454, -15, 18, 451, -24],
    'Undergate Waterfall Wheel Smithies': [-8, 454, -46, -20, 452, -99],
    'Veil Basin Paddies and Millipede Barn': [56, 42, -835, -18, 12, -705]
  });
})();
