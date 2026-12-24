// The strike's mark on the ground outside, shared by the terrain's shader (rock.js) and nukes.js, so the two agree:
// where each burst's heat chars at once, where its shock front has passed, and the fire that spreads out from it over
// a quarter of an hour, up the mountain's slopes, a line of flame at its edge and ash behind it.
// STRIKE.uS is the seconds since launch (-1: no strike); STRIKE.uB holds [x, z, yield, burst time] for each burst.
export const STRIKE={uS:{value:-1},uB:{value:new Float32Array(20)}};
export const FRONT=9000,FT=22;
export const front=(tau,Y)=>FRONT*Y*(1-Math.exp(-Math.max(0,tau)/FT));
export const reach=(d,Y)=>d>=FRONT*Y*0.985?Infinity:-FT*Math.log(1-d/(FRONT*Y));
// the fire's radius tau s after a burst: 0.45 of the front's reach at once, 1.2 of it after 15 minutes
const sm=(a,b,x)=>{x=(x-a)/(b-a);x=x<0?0:x>1?1:x;return x*x*(3-2*x);};
export const fireR=(tau,Y)=>tau<0?0:FRONT*Y*(0.45+0.75*sm(20,900,tau));
// when the fire reaches d (s after the burst), by bisection on the smoothstep
export const fireAt=(d,Y)=>{const k=(d/(FRONT*Y)-0.45)/0.75;if(k<=0)return 0.5;if(k>=1)return Infinity;let a=0,b=1;for(let i=0;i<24;i++){const m=(a+b)/2;if(m*m*(3-2*m)<k)a=m;else b=m;}return 20+880*((a+b)/2);};
export const STRIKE_GLSL=`
uniform float uStrS;uniform vec4 uStrB[5];
float sH(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float sN(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(sH(i),sH(i+vec2(1,0)),f.x),mix(sH(i+vec2(0,1)),sH(i+vec2(1,1)),f.x),f.y);}
float sF(vec2 p){return 0.5*sN(p)+0.25*sN(p*2.1)+0.125*sN(p*4.3)+0.0625*sN(p*8.7);}
// x: how burnt (brown), y: how charred (ash), z: the fire line burning now
vec3 strike(vec3 w){vec3 r=vec3(0.0);if(uStrS<0.0)return r;
  for(int i=0;i<5;i++){vec4 b=uStrB[i];float tau=uStrS-b.w;if(tau<0.0)continue;
    float R=${FRONT.toFixed(1)}*b.z,d=distance(w.xz,b.xy),q=d/R;
    float fr=R*(1.0-exp(-tau/${FT.toFixed(1)}));
    float th=(1.0-smoothstep(0.2,0.62,q))*step(0.3,tau);
    float bl=step(d,fr)*(1.0-smoothstep(0.55,1.0,q));
    float wob=(sF(w.xz/1400.0+b.xy*0.001)-0.47)*0.5*R;      // the fire does not keep to a circle: it runs up gullies and stalls on rock
    float fR=R*(0.45+0.75*smoothstep(20.0,900.0,tau))+wob*smoothstep(0.0,60.0,tau),fire=1.0-smoothstep(-60.0,60.0,d-fR);
    float line=fire*(1.0-smoothstep(0.0,320.0,fR-d))*step(20.0,tau)*(1.0-smoothstep(780.0,1100.0,tau))*smoothstep(0.35,0.6,sF(w.xz/90.0+tau*0.01));
    r.x=max(r.x,max(bl*0.6,max(th,fire)));r.y=max(r.y,max(th,fire*0.9));r.z=max(r.z,line);}
  return r;}`;
