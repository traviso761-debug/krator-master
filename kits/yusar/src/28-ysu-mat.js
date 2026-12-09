// ================================================================= YUSAR: PBR MATERIAL TUNING & CATALOG BRIDGE
// [draw]. Tunes metallic, anodized-alloy, copper-Faraday, steatite-porcelain & salvaged-celadon roughness on packed PBR
// families, rebinds engine fallback keys ('plain', 'brass', 'bone', 'flag', 'room') to real packed maps so 100% of opaque
// surfaces carry PBR textures, and links KratorInteriors.CULTURE_FAMILY.yusar to yusar -> eternian -> ancient -> post-apoc.
for(const k of['plain','brass','bone','flag','room']){
 if(SV_LIB[k])svLibMat(k,{rough:k==='brass'?.34:.82,metal:k==='brass'?.80:0});
}
svAnimHooks();

if(MAT.vulcan){MAT.vulcan.roughness=.74;MAT.vulcan.metalness=.06;}
if(MAT.alloy){MAT.alloy.roughness=.42;MAT.alloy.metalness=.64;}
if(MAT.titanium){MAT.titanium.roughness=.38;MAT.titanium.metalness=.58;}
if(MAT.gunmetal){MAT.gunmetal.roughness=.40;MAT.gunmetal.metalness=.68;}
if(MAT.cont){MAT.cont.roughness=.52;MAT.cont.metalness=.54;}
if(MAT.corr){MAT.corr.roughness=.56;MAT.corr.metalness=.50;}
if(MAT.steel){MAT.steel.roughness=.36;MAT.steel.metalness=.74;}
if(MAT.iron){MAT.iron.roughness=.48;MAT.iron.metalness=.70;}
if(MAT.lead){MAT.lead.roughness=.58;MAT.lead.metalness=.38;}
if(MAT.rust){MAT.rust.roughness=.68;MAT.rust.metalness=.48;}
if(MAT.copper){MAT.copper.roughness=.30;MAT.copper.metalness=.84;}
if(MAT.verdigris){MAT.verdigris.roughness=.48;MAT.verdigris.metalness=.42;}
if(MAT.steatite){MAT.steatite.roughness=.24;MAT.steatite.metalness=.04;}
if(MAT.celadon){MAT.celadon.roughness=.28;MAT.celadon.metalness=.04;}
if(MAT.alabaster){MAT.alabaster.roughness=.34;}
if(MAT.onyx){MAT.onyx.roughness=.22;MAT.onyx.metalness=.08;}
if(MAT.slag){MAT.slag.roughness=.36;MAT.slag.metalness=.08;}
if(MAT.cable){MAT.cable.roughness=.66;MAT.cable.metalness=.08;}
if(MAT.tarp){MAT.tarp.roughness=.64;MAT.tarp.metalness=.04;}

if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY){
 KratorInteriors.CULTURE_FAMILY.yusar=['eternian','ancient','ancients-salvage','post-apoc','scrap','generic'];
}
