# Scene recipes (compact, copy and adapt)

## Deterministic randomness
```js
let seed=1337;const rnd=()=>{seed=(seed*16807)%2147483647;return (seed-1)/2147483646;};
const rr=(a,b)=>a+(b-a)*rnd(), pick=a=>a[Math.floor(rnd()*a.length)];
const smooth=(e0,e1,x)=>{const t=Math.min(1,Math.max(0,(x-e0)/(e1-e0)));return t*t*(3-2*t);};
// value noise vn(x,z) + fbm = 0.5*vn + 0.25*vn(2x) + 0.125*vn(4x)
```

## Heightmap pattern
Analytic pieces summed/blended with `smooth`: base ground `1+4·fbm`, plateau (`PLATEAU` inside a boundary radius fn), hill (gaussian at a landmark), ring chasm (down to `CHASM` between r+4 and r+44 with `smooth` edges), causeway ramps along road directions (`max(h, ramp)` within a perpendicular distance), flattened aprons (`mix` toward a constant within a radius). Boundary as `wallR(θ)=R0+Σ aᵢ·sin(kᵢθ+φᵢ)`.

Terrain mesh: `PlaneGeometry(W,W,240,240).rotateX(-π/2)`, set each vertex `y=terrainH(x,z)`, `computeVertexNormals`. Canvas px ↔ world: `px(v)=(v+W/2)·(CS/W)`; canvas y ↔ world z directly after the rotation.

## Rectangular frustum (with UVs, outward winding)
```js
function rectFrus(tx,tz){const b=.5,X=tx*.5,Z=tz*.5;
 const v=[[-b,0,-b],[b,0,-b],[b,0,b],[-b,0,b],[-X,1,-Z],[X,1,-Z],[X,1,Z],[-X,1,Z]];
 const faces=[[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7],[4,5,6,7],[3,2,1,0]];
 const uvOf=[p=>[p[0]+.5,p[1]],p=>[p[2]+.5,p[1]],p=>[p[0]+.5,p[1]],p=>[p[2]+.5,p[1]],p=>[p[0]+.5,p[2]+.5],p=>[p[0]+.5,p[2]+.5]];
 const pos=[],uv=[];faces.forEach((f,i)=>[[0,2,1],[0,3,2]].forEach(t=>t.forEach(k=>{pos.push(...v[f[k]]);uv.push(...uvOf[i](v[f[k]]));})));
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.computeVertexNormals();return g;}
```
`rectFrus(1,0.04)` = gable roof; `rectFrus(0.36,0.28)` = wedge tower; `rectFrus(2.6,2.6)` = buttress leg (wide top).

## Instanced placement helper
```js
const dm=new THREE.Object3D(),col=new THREE.Color();
function put(im,i,x,y,z,sx,sy,sz,ry,color){dm.position.set(x,y,z);dm.scale.set(sx,sy,sz);dm.rotation.set(0,ry,0);dm.updateMatrix();im.setMatrixAt(i,dm.matrix);if(color!==undefined)im.setColorAt(i,col.set(color));}
// local→world offset consistent with rotation.y=ry:
const loc=(x,z,lx,lz,ry)=>[x+lx*Math.cos(ry)+lz*Math.sin(ry), z-lx*Math.sin(ry)+lz*Math.cos(ry)];
```

## Wall builder
Trapezoid `Shape` (battered: wide base, narrow top) → `ExtrudeGeometry` along each polygon segment; rotation `π/2−segmentAngle`; base at `min(terrainH(a),terrainH(b))−3`. Add a parapet band per segment and a tower every N vertices (wedge or polygon; user's silhouette matters). Skip segments within ±0.075 rad of gates; gatehouse group at the gate point with `rotation.y=−θ` so local +x points outward; bridge as a box along local +x spanning the chasm, piers below.

## World-unit UV hook (textures that don't stretch)
```js
const uvHook=K=>sh=>{sh.vertexShader=sh.vertexShader.replace('#include <uv_vertex>',`#ifdef USE_UV
#ifdef USE_INSTANCING
mat4 _m=modelMatrix*instanceMatrix;
#else
mat4 _m=modelMatrix;
#endif
vec3 _sc=vec3(length(_m[0].xyz),length(_m[1].xyz),length(_m[2].xyz));
vUv=uv*vec2(max(_sc.x,_sc.z),_sc.y)*${K.toFixed(4)};
#endif`);};
// tag materials: mat.userData.tex='sand'; after build, traverse scene and set map + onBeforeCompile per unique material
```
Ground shader: sample the painted map, then `gray=1−clamp((|r−g|+|g−b|)·9)`, `green=clamp((g−r)·6)` → `mix(mix(earth,grass,green),paving,gray)` detail multipliers sampled at world xz.

## Glow layer
Collect `[x,y,z,r,g,b,size]` for every light; one `THREE.Points` with a ShaderMaterial: `gl_PointSize=clamp(psize*560/dist,2,160)`, alpha from a radial-gradient canvas × `exp(−dist·0.0022)`, additive blending, `depthWrite:false`, `frustumCulled=false`.

## Eased multi-stop route
```js
legs=[{dur,dwell,pts:[...]}].map(l=>(l.curve=new THREE.CatmullRomCurve3(l.pts,false,'centripetal',0.35),l));
t=(now/1000+phase*TOTAL)%TOTAL; walk legs subtracting dur then dwell; lu=smoothstep(t/dur) or 1 while dwelling
yaw=atan2(tan.x,tan.z) smoothed; pitch=clamp(atan2(tan.y,horiz)*0.5,±0.3); bank←turn-rate*0.25; rotation.set(-pitch,yaw,bank,'YXZ')
```

## Orbit controls (pointer events)
State `{target,theta,phi,radius}`. One pointer: rotate. Two: pinch radius by distance ratio, pan target by centroid delta along camera-right/forward (horizontal). Wheel: radius×(1±0.1). WASD/QE move target. Clamp camera `y ≥ terrainH+2.5`. Presets via `setView(cx,cy,cz,tx,ty,tz)` converting to spherical.

## Sky
Inverted sphere (BackSide, `fog:false`) with a vertical-gradient canvas (deep blue → horizon → dark green below); wavy light streaks for painted cloud bands. Sun/moon as sprites (canvas discs with swirls/rays), repositioned each frame at `camera + dir·2300`. Directional light along the sun direction, blue-ish ambient + hemisphere.
