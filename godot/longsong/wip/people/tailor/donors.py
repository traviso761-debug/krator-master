# what the palace's heads and arms are like at the neck and the elbow: rows of points, how high they reach, and how dark the picture is there
import json, zlib, numpy as np, env
from PIL import Image
F=env.S+'/ref/folk/'; P=json.load(open(F+'folk.json')); raw=open(F+'data/pieces.bin','rb').read(); sk=np.asarray(Image.open(F+'data/skins.jpg').convert('RGB')).astype(float)/255; print(sk.shape, P.get('faces'))
def get(k):
    o,z,r,n,m,net=P['pieces'][k][:6]; b=zlib.decompress(raw[o:o+z]); q=0; out={}
    for nm,c,t in (('v',3,'<f4'),('n',3,'<f4'),('uv',2,'<f4'),('sl',2,'<f4'),('c',4,'<f4'),('j',4,'u1'),('w',4,'u1')):
        s=n*c*np.dtype(t).itemsize; out[nm]=np.frombuffer(b[q:q+s],t).reshape(n,c); q+=s
    if net: q+=n*32
    out['i']=np.frombuffer(b[q:],'<i4').reshape(-1,3); return out
if __name__=='__main__':
    for k in sorted(P['pieces']):
        if k.split('/')[1].startswith(('head_','arms_')) and k.endswith('/0') and k[0] in 'mf':
            q=get(k); v=q['v']; s=q['sl'][:,0].astype(int)
            print(k, len(v), 'slots', {int(a):int((s==a).sum()) for a in np.unique(s)}, 'y %.3f..%.3f'%(v[:,1].min(),v[:,1].max()), '|x| %.3f..%.3f'%(np.abs(v[:,0]).min(),np.abs(v[:,0]).max()), 'joints', np.unique(q['j'][q['w']>40]))
