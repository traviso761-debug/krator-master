import sys,os
from PIL import Image
d=sys.argv[1]; n=sys.argv[3:]; out=sys.argv[2]
W,H=960,540
s=Image.new('RGB',(W*2,H*((len(n)+1)//2)))
for i,x in enumerate(n):
    f=os.path.join(d,x+'.png')
    if os.path.exists(f): s.paste(Image.open(f).convert('RGB').resize((W,H)),((i%2)*W,(i//2)*H))
s.save(os.path.join(d,out),quality=88)
