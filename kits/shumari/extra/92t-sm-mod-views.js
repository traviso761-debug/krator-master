/* ================================================================= SHUMARI: modular showcase views (92t, --modular)
   [G data]. Framed directly from placed REG coordinates; zero apostrophes or colons in view names (tools/check_views.py). */
(function smConfigureModViews(){
 if(typeof REG==='undefined'||typeof VIEWS==='undefined')return;
 const addRowView=(key,label,eyeH,dist)=>{
  const list=REG.filter(r=>r.key===key);
  if(!list.length)return;
  const xs=list.map(r=>r.x),minX=Math.min(...xs),maxX=Math.max(...xs);
  const cx=(minX+maxX)*.5,cz=list[0].z;
  const span=Math.max(24,maxX-minX);
  VIEWS[label]=[cx-6,eyeH,cz+Math.max(dist,span*.52),cx,4.8,cz-1.2];
 };
 addRowView('sm-mod-cadet','Modular cadet dwellings',13.5,28);
 addRowView('sm-mod-hearth','Modular Hearth-Commons houses',15.5,32);
 addRowView('sm-mod-sword','Modular Sword-caste compounds',18.5,38);
 addRowView('sm-mod-doriyan','Modular Doriyan and south-Dalab houses',15.5,32);
})();
