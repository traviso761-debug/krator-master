/* ================================================================= SHUMARI: modular showcase rows (89m, --modular)
   [G data]. Appends four 6-seed modular showcase rows (cadet -ko, hearth -ra, Giant-cleared sword -su, and Doriyan /
   South-Dalab border mix with KMODHOUSE.PRESET_POLICIES.south_dalab_border.detailMix) onto FAMILIES without touching src/89-rows.js. */
if(typeof FAMILIES!=='undefined'&&Array.isArray(FAMILIES)){
 const smBorderMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.south_dalab_border)?
  KMODHOUSE.PRESET_POLICIES.south_dalab_border.detailMix:null;
 FAMILIES.push(
  {
   name:'Modular cadet dwellings - upland and probationer',
   keys:[0,1,2,3,4,5].map(i=>({key:'sm-mod-cadet',o:{v:i,caste:'cadet',place:'highland'}}))
  },
  {
   name:'Modular Hearth-Commons houses - highland commons',
   keys:[0,1,2,3,4,5].map(i=>({key:'sm-mod-hearth',o:{v:i,caste:'hearth',place:'highland'}}))
  },
  {
   name:'Modular Sword-caste compounds - Giant-cleared elite',
   keys:[0,1,2,3,4,5].map(i=>({key:'sm-mod-sword',o:{v:i,caste:'sword',place:'highland'}}))
  },
  {
   name:'Modular Doriyan and south-Dalab border houses',
   keys:[0,1,2,3,4,5].map(i=>({
    key:'sm-mod-doriyan',
    o:{
     v:i,
     caste:['hearth','sword','hearth','cadet','sword','hearth'][i],
     place:i%2===0?'south_dalab':'doriyan',
     detailMix:smBorderMix
    }
   }))
  }
 );
}
