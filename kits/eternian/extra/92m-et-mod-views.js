/* ================================================================= ETERNIAN: modular showcase views (92m, --modular)
   [G data]: framed directly from placed ROWS and REG coordinates; zero apostrophes or colons in view names (tools/check_views.py). */
(function etConfigureModViews(){
 if(typeof ROWS==='undefined'||typeof REG==='undefined'||typeof VIEWS==='undefined')return;
 const modRows=ROWS.filter(r=>r.family.indexOf('Modular ')===0);
 if(!modRows.length)return;
 const first=modRows[0],last=modRows[modRows.length-1];
 const midZ=(first.z+last.z)*.5;
 VIEWS['Modular showcase overview']=[-68,48,first.z+46,0,5,(first.z+midZ)*.5];

 const rowCam=(fam,label,eyeH,dist)=>{
  const r=ROWS.find(x=>x.family===fam);
  if(!r)return;
  const span=Math.max(28,r.w);
  VIEWS[label]=[6,eyeH,r.z+r.d*.5+Math.max(dist,span*.38),0,5.2,r.z-1.2];
 };
 rowCam('Modular Eternal State - poor and common','Modular Eternal State poor and common',15.5,28);
 rowCam('Modular Eternal State - ministry and court','Modular Eternal State ministry and court',21.0,38);
 rowCam('Modular Farport - upper plateau and low knockdown mole','Modular Farport upper and low',16.0,30);
 rowCam('Modular Yusar quarantine frontier','Modular Yusar frontier row',16.5,30);
 rowCam('Modular Unpainted Eternian Exiles','Modular Unpainted Exiles row',18.0,34);

 const siteCam=(key,idx,label,dx,eyeY,dz,ty)=>{
  const hits=REG.filter(r=>r.key===key);
  const s=hits[idx<hits.length?idx:0];
  if(!s)return;
  VIEWS[label]=[s.x+dx,eyeY,s.z+dz,s.x,ty,s.z];
 };
 siteCam('et_mod_ministry',0,'Modular double-eave palace close',7.5,9.2,20.5,6.8);
 siteCam('et_mod_farport_low',0,'Modular Farport knockdown crib close',4.8,5.4,13.5,3.8);
 siteCam('et_mod_frontier',0,'Modular Yusar frontier grafts close',5.5,7.2,16.5,5.0);
 siteCam('et_mod_exile_rich',0,'Modular Unpainted Exiles lintel close',6.8,8.4,19.5,5.8);
})();
