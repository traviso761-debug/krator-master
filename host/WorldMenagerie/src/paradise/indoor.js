// Paradise: indoor light. The halls, tunnels and shafts are lit by their own lamps, the same at noon and at midnight,
// whatever the town's sky is doing. The scene's sun, moon and sky light (paradise.js) would otherwise reach them
// through the rock, which casts no shadows: indoor(m) takes a lit material off the scene's lights and gives it a fixed
// light instead, a soft fill from above as from the hall lamps. Its emissive and its own shader edits are kept.
// INDOOR is the light's level: a floor of ambient (a) and the overhead lamps (b).
export const INDOOR={a:{value:0.34},b:{value:0.62}};
const OUT=[
  'vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;',
  'vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;'];
const DONE=new WeakSet();   // not userData: a clone copies userData but not the shader hook
export function indoor(m){
  if(!m||!(m.isMeshLambertMaterial||m.isMeshPhongMaterial)||DONE.has(m))return m;
  DONE.add(m);const prev=m.onBeforeCompile,key=m.customProgramCacheKey;
  m.onBeforeCompile=function(s,r){if(prev&&prev!==Object.getPrototypeOf(m).onBeforeCompile)prev.call(this,s,r);
    s.uniforms.uIndA=INDOOR.a;s.uniforms.uIndB=INDOOR.b;
    s.vertexShader='varying vec3 vIndN;\n'+s.vertexShader.replace('#include <beginnormal_vertex>',
      '#include <beginnormal_vertex>\n{vec3 n=objectNormal;\n#ifdef USE_INSTANCING\nn=mat3(instanceMatrix)*n;\n#endif\nvIndN=normalize(mat3(modelMatrix)*n);}');
    let f=s.fragmentShader;const lit='vec3 outgoingLight = diffuseColor.rgb*(uIndA+uIndB*(0.6+0.4*abs(normalize(vIndN).y))*(0.9+0.1*normalize(vIndN).z))+totalEmissiveRadiance;';
    for(const o of OUT)f=f.replace(o,lit);
    s.fragmentShader='varying vec3 vIndN;uniform float uIndA,uIndB;\n'+f;};
  m.customProgramCacheKey=function(){return (key&&key!==Object.getPrototypeOf(m).customProgramCacheKey?key.call(this):'')+'-indoor';};
  return m;
}
