// prefix: ds
/* ================================================================= DASRI: modular showcase rows (89m, --modular)
   [G data]. Appends 4 standalone 6-seed modular inspection rows onto FAMILIES without touching src/89-rows.js.
   Strict rules: zero || numeric defaults (tools/check_port.py), zero colons or apostrophes in row names (tools/check_views.py). */
if(typeof FAMILIES!=='undefined'&&Array.isArray(FAMILIES)){
 const dsCaravanMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.catch_caravan_crossing)?
  KMODHOUSE.PRESET_POLICIES.catch_caravan_crossing.detailMix:null;
 FAMILIES.push(
  {
   name:'Modular Jabal urban poor and middle towers',
   keys:[
    {key:'ds_mod_jabal_poor',o:{v:0}},
    {key:'ds_mod_jabal_poor',o:{v:1}},
    {key:'ds_mod_jabal_poor',o:{v:2}},
    {key:'ds_mod_jabal_mid',o:{v:0}},
    {key:'ds_mod_jabal_mid',o:{v:1}},
    {key:'ds_mod_jabal_mid',o:{v:2}}
   ]
  },
  {
   name:'Modular Jabal urban rich towers and stepped mansions',
   keys:[0,1,2,3,4,5].map(i=>({key:'ds_mod_jabal_rich',o:{v:i}}))
  },
  {
   name:'Modular Dasri village and oasis dwellings',
   keys:[
    {key:'ds_mod_vil_poor',o:{v:0}},
    {key:'ds_mod_vil_poor',o:{v:1}},
    {key:'ds_mod_vil_mid',o:{v:0}},
    {key:'ds_mod_vil_mid',o:{v:1}},
    {key:'ds_mod_vil_rich',o:{v:0}},
    {key:'ds_mod_vil_rich',o:{v:1}}
   ]
  },
  {
   name:'Modular Catch caravan crossing - Zeijani and Shumari mix',
   keys:[0,1,2,3,4,5].map(i=>({
    key:'ds_mod_caravan_mix',
    o:{v:i,detailMix:dsCaravanMix}
   }))
  }
 );
}
