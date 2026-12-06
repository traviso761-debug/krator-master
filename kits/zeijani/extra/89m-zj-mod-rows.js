/* ================================================================= ZEIJANI: modular showcase rows & views (89m, --modular)
   [G data]: plain data and pure arithmetic; no three.js, no DOM, no || numeric defaults, no ':' or "'" in row/view names.
   Appends five showcase rows onto FAMILIES (wooden kipuka, constructed tuff/basalt domes & ziggurat terraces, carved
   Cappadocian & red-oxide estates, procedural catacombs across all 4 topologies, and Dhelv outpost trade detailMix)
   and frames curated modular & underground cutaway camera views via zjModViews(V, rows, sites). */

function zjModViews(V,rows,sites){
 if(!V||!Array.isArray(rows)||!Array.isArray(sites))return;
 const modRows=rows.filter(r=>/^Modular /.test(r.family));
 if(!modRows.length)return;
 const first=modRows[0],last=modRows[modRows.length-1];
 const midZ=(first.z+last.z)*.5;
 V['Modular showcase overview']=[-105,82,first.z+75,0,2,midZ];

 const cataRow=rows.find(r=>r.family==='Modular procedural catacombs');
 if(cataRow){
  V['Modular catacombs cutaway']=[18,28,cataRow.z+cataRow.d*.5+34,0,-5,cataRow.z-4];
 }
 const carvedRow=rows.find(r=>r.family==='Modular carved Cappadocian and oxide estates');
 if(carvedRow){
  V['Modular carved estates cutaway']=[-16,24,carvedRow.z+carvedRow.d*.5+30,0,2,carvedRow.z-3];
 }
}

(function zjModPushRows(){
 if(typeof FAMILIES==='undefined'||!Array.isArray(FAMILIES))return;
 const outpostMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.dhelv_outpost_trade)?
  KMODHOUSE.PRESET_POLICIES.dhelv_outpost_trade.detailMix:null;
 const showcaseGraftMix=outpostMix?{rate:.85,donors:outpostMix.donors}:null;

 FAMILIES.push(
  {
   name:'Modular wooden kipuka dwellings',
   keys:[
    {key:'zj_mod_wood_poor',o:{v:0,frame:'stilt_round_hut'}},
    {key:'zj_mod_wood_poor',o:{v:1,frame:'oval_plank_thatch'}},
    {key:'zj_mod_wood_poor',o:{v:2,frame:'stilt_round_hut'}},
    {key:'zj_mod_wood_mid',o:{v:0,frame:'oval_plank_thatch'}},
    {key:'zj_mod_wood_mid',o:{v:1,frame:'twin_drum_wood_house'}},
    {key:'zj_mod_wood_mid',o:{v:2,frame:'twin_drum_wood_house'}}
   ]
  },
  {
   name:'Modular constructed tuff and basalt dwellings',
   keys:[
    {key:'zj_mod_built_poor',o:{v:0,rock:'tuff'}},
    {key:'zj_mod_built_poor',o:{v:1,rock:'basalt'}},
    {key:'zj_mod_built_mid',o:{v:0,domes:3,rock:'tuff'}},
    {key:'zj_mod_built_mid',o:{v:1,domes:4,rock:'basalt'}},
    {key:'zj_mod_built_rich',o:{v:0,frame:'ziggurat_terrace_house',rock:'tuff'}},
    {key:'zj_mod_built_rich',o:{v:1,frame:'jali_sanctuary_manor',rock:'basalt'}}
   ]
  },
  {
   name:'Modular carved Cappadocian and oxide estates',
   keys:[
    {key:'zj_mod_carved_poor',o:{v:0,frame:'cappadocia_cell_spine'}},
    {key:'zj_mod_carved_poor',o:{v:1,frame:'mushroom_hood_gallery'}},
    {key:'zj_mod_carved_mid',o:{v:0,frame:'plastered_cliff_house'}},
    {key:'zj_mod_carved_mid',o:{v:1,frame:'sunken_hearth_house'}},
    {key:'zj_mod_carved_rich',o:{v:0,frame:'petra_column_estate',rock:'tuff'}},
    {key:'zj_mod_carved_rich',o:{v:1,frame:'red_oxide_sanctuary',rock:'basalt'}}
   ]
  },
  {
   name:'Modular procedural catacombs',
   keys:[
    {key:'zj_mod_catacomb_minor',o:{v:0,topology:'cross_loculi',wings:2}},
    {key:'zj_mod_catacomb_minor',o:{v:1,topology:'cross_loculi',wings:3}},
    {key:'zj_mod_catacomb_hall',o:{v:0,topology:'herringbone_crypt',pairs:2}},
    {key:'zj_mod_catacomb_hall',o:{v:1,topology:'guanche_lava_tube'}},
    {key:'zj_mod_catacomb_hypogeum',o:{v:0,topology:'tiered_hypogeum',rock:'tuff'}},
    {key:'zj_mod_catacomb_hypogeum',o:{v:1,topology:'tiered_hypogeum',rock:'basalt'}}
   ]
  },
  {
   name:'Modular Dhelv outpost trade mix',
   keys:[
    {key:'zj_mod_wood_poor',o:{v:3,detailMix:showcaseGraftMix}},
    {key:'zj_mod_wood_mid',o:{v:3,detailMix:showcaseGraftMix}},
    {key:'zj_mod_built_mid',o:{v:2,domes:3,detailMix:outpostMix}},
    {key:'zj_mod_built_rich',o:{v:2,frame:'ziggurat_terrace_house',detailMix:showcaseGraftMix}},
    {key:'zj_mod_carved_poor',o:{v:2,detailMix:outpostMix}},
    {key:'zj_mod_carved_rich',o:{v:2,rock:'basalt',detailMix:outpostMix}}
   ]
  }
 );
})();
