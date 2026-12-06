// ================================================================= MATERIAL LUSTER & FALLBACK REFINEMENTS ([draw])
// Runs immediately after core/engine/27-mat.js (which resets MAT.plain, MAT.brass and MAT.bone to untextured materials).
// Re-applies svLibMat so 100% of opaque surfaces carry real PBR library textures, and calibrates metallic, vitreous,
// resinous and earthy roughness values across ores, crystals, gems, salts and bitumens.
svLibMat('plain',{rough:.84});
svLibMat('brass',{rough:.30,metal:.84});
svLibMat('bone',{rough:.46});
svLibMat('iron',{rough:.42,metal:.68});
for(const [resMk,resR,resM] of [
 ['goldm',.26,.88],['copperm',.32,.82],['ironm',.42,.68],
 ['galena',.28,.62],['magnetite',.34,.52],['sphalerite',.30,.26],['sulfide',.40,.34],['ferromn',.46,.28],
 ['opalinlay',.14,.05],['ammolite',.18,.08],['opalsinter',.28,0],['nephrite',.26,0],['serpentinite',.38,0],
 ['druze',.16,0],['selenite',.14,0],['mquartz',.22,0],['smoky',.18,0],['quartz',.28,0],['trinitite',.16,0],
 ['onyx',.24,0],['alabaster',.34,0],['calacatta',.34,0],['marble',.36,0],['bmarble',.32,0],['halite',.32,0],
 ['turq',.32,0],['malachite',.36,0],['azurite',.34,0],['cassiterite',.30,.18],['coal',.34,0],['tar',.26,0]
]){if(MAT[resMk]){MAT[resMk].roughness=resR;if(resM)MAT[resMk].metalness=resM;}}
if(MAT.glass){MAT.glass.roughness=.08;MAT.glass.opacity=.84;}
if(MAT.water){MAT.water.roughness=.06;MAT.water.metalness=.14;MAT.water.opacity=.88;}
svAnimHooks();
