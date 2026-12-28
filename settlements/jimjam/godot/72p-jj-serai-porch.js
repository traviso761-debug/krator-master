/* ==== The caravanserai's porch, for the Godot kit alone (tools/skipped_kits_sealers.py puts this after 72-jj-hospitality.js) ====
   A range's cells open on a porch behind its arches, which a solid pier parts into nine bays. Its court stair, solid too,
   stands before three of those: their cells had no way in at all. Here the three piers between them and the bay at the stair's
   top are cut into doorways, 2.6 m high, so that one goes along the porch. The page keeps the piers it was checked with. */
(function(){
 const jjWas=jjBox,jjDef=JJ.defs.jj_caravanserai,jjBuild=jjDef&&jjDef.build;
 if(typeof jjBuild!=='function')throw new Error('72p-jj-serai-porch: the caravanserai has no builder to wrap');
 const jjOver=2.6;
 jjDef.build=function(){
  let jjN=0;
  jjBox=function(jjX,jjY,jjZ,jjW,jjH,jjD,jjMat){
   if(jjW===.9&&jjD===1.5&&jjH===5&&jjMat==='brick'){
    const jjI=jjN++%10;
    if(jjI>=1&&jjI<=3)return jjWas(jjX,(jjOver+jjH)/2,jjZ,jjW,jjH-jjOver,jjD,jjMat);
   }
   return jjWas.apply(this,arguments);
  };
  try{return jjBuild.apply(this,arguments);}
  finally{jjBox=jjWas;if(jjN!==40)reportErr('72p-jj-serai-porch: '+jjN+' piers, not 40');}
 };
 jjDef.marks=['porch'];
})();
