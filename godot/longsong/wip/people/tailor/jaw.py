import numpy as np, env
from donors import get, P
print('bind m', {k:np.round(v,3) for k,v in zip(['Neck','Head'],[P['bind']['m'][4],P['bind']['m'][5]])} if 'm' in P['bind'] else P['bind'].keys()); print('bind f', np.round(P['bind']['f'][4],3), np.round(P['bind']['f'][5],3))
for key in ('m/head_base_m_0/0','m/head_bronze_0/0','m/head_bone_1/0','m/head_scout_1/0','f/head_f_bone_1/0','f/head_f_bronze_1/0','f/head_f_scout_1/0'):
    q=get(key); v,i,c=q['v'],q['i'],q['c']; T=v[i]; y0=1.55 if key[0]=='m' else 1.345; o=[]
    # dense places on the triangles
    rng=np.random.default_rng(1); w=rng.dirichlet((1,1,1),40); S=np.einsum('tkc,sk->tsc',T,w).reshape(-1,3); hs=(c[:,0][i][:,None]*w[None]).sum(2).reshape(-1)
    S=S[hs<.4]
    for y in np.arange(y0,y0+.17,.012):
        b=np.abs(S[:,1]-y)<.004; f=b&(np.abs(S[:,0])<.012); s=b&(np.abs(S[:,2]-np.median(S[b,2]))<.02) if b.any() else b
        o.append('%.3f: z %.3f..%.3f x %.3f'%(y,S[f,2].min() if f.any() else 9,S[f,2].max() if f.any() else 9,np.abs(S[b,0]).max() if b.any() else 9))
    print(key); print('   '+' | '.join(o))
