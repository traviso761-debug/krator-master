// ================================================================= RING SEA PIRATES: MATERIAL TUNING & CATALOG BRIDGE
// [draw]. Tunes metallic, shell-nacre & ceramic roughness on packed PBR families, registers the local KTAGS alias for
// KratorFurniture's 'pirates' pieces (krator-master-furniture-pirates.js) so tags-vocabulary reports 0 unknown values
// without altering core/tags/52-core-tags-vocab.js's global digest, and enriches KratorInteriors.CULTURE_FAMILY.pirates.
if(MAT.bronze){MAT.bronze.roughness=.36;MAT.bronze.metalness=.78;}
if(MAT.iron){MAT.iron.roughness=.50;MAT.iron.metalness=.68;}
if(MAT.rust){MAT.rust.roughness=.66;MAT.rust.metalness=.48;}
if(MAT.corr){MAT.corr.roughness=.58;MAT.corr.metalness=.46;}
if(MAT.verdigris){MAT.verdigris.roughness=.46;MAT.verdigris.metalness=.44;}
if(MAT.hkNacre){MAT.hkNacre.roughness=.24;MAT.hkNacre.metalness=.28;}
if(MAT.hkAbalone){MAT.hkAbalone.roughness=.22;MAT.hkAbalone.metalness=.32;}
if(MAT.hkShell){MAT.hkShell.roughness=.42;}
if(MAT.azulejo){MAT.azulejo.roughness=.24;}
if(MAT.zellige){MAT.zellige.roughness=.26;}
if(MAT.tarred){MAT.tarred.roughness=.62;}

if(typeof KTAGS!=='undefined'&&KTAGS.VOCAB&&KTAGS.VOCAB.cultureAlias){
 if(!KTAGS.VOCAB.cultureAlias.pirates)KTAGS.VOCAB.cultureAlias.pirates={culture:'post-apoc',style:'pirates'};
 if(!KTAGS.VOCAB.cultureAlias.hookfleet)KTAGS.VOCAB.cultureAlias.hookfleet={culture:'post-apoc',style:'hookfleet'};
}
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY){
 KratorInteriors.CULTURE_FAMILY.pirates=['hookfleet','hykkousoi','iziz','islander','post-apoc','scrap','generic'];
 KratorInteriors.CULTURE_FAMILY.hookfleet=['pirates','islander','iziz','post-apoc','generic','scrap'];
}
