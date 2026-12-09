// prefix: ds
/* ================================================================= DASRI: modular camera presets (96m, --modular)
   [web]. Framed directly from open street aisles between ROWS and the flat desert valley before DS_MOD_CLIFF so every eye
   stands cleanly in open air above KDRAWN ground. Zero apostrophes or colons in view names (tools/check_views.py). */
(function(){
 if(typeof ROWS==='undefined'||typeof VIEWS==='undefined')return;
 const rowBy=name=>ROWS.find(r=>r.family===name)||ROWS[ROWS.length-1]||{z:-220,w:90,d:14,h:18};
 const rUrbPM=rowBy('Modular Jabal urban poor and middle towers');
 const rUrbR=rowBy('Modular Jabal urban rich towers and stepped mansions');
 const rVil=rowBy('Modular Dasri village and oasis dwellings');
 const rMix=rowBy('Modular Catch caravan crossing - Zeijani and Shumari mix');

 Object.assign(VIEWS,{
  'Modular Jabal poor and middle - front':[8,16,rUrbPM.z+rUrbPM.d*.5+18,0,8.5,rUrbPM.z],
  'Modular Jabal poor and middle - back':[-8,16,rUrbPM.z-rUrbPM.d*.5-18,0,8.5,rUrbPM.z],
  'Modular Jabal rich towers and skybridges - front':[10,27,rUrbR.z+38,0,11.5,rUrbR.z],
  'Modular Jabal rich towers and skybridges - back':[-10,27,rUrbR.z-38,0,11.5,rUrbR.z],
  'Modular Dasri village and oasis - front':[8,13,rVil.z+rVil.d*.5+17,0,4.5,rVil.z],
  'Modular Dasri village and oasis - back':[-8,13,rVil.z-rVil.d*.5-17,0,4.5,rVil.z],
  'Modular Catch caravan crossing mix - front':[10,21,rMix.z+rMix.d*.5+20,0,9.0,rMix.z],
  'Modular cliffside escarpment - Jabal and oasis':[-160,22,-252,-162,11,-300]
 });
})();
