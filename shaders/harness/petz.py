import numpy as np
from PIL import Image
import engine_run as er, gen, real
real.GL['petzval85']=85
O = er.ROOT / "renders/petzval"; O.mkdir(parents=True, exist_ok=True); V = er.Device(); E = er.Engine(V, er.OWN, "petz")
R=[]
for n,m in (("A11_depth",2.8),("B08_flowers",1.2),("B12_candle",1.3)):
    z,*_=real.depth(n); S,D=V.upload(real.scene(n)),V.upload(np.repeat(z[...,None],4,-1),er.F32); row=[]
    for l,t in (("helios44",2.1),("petzval85",2.4)):
        f=real.GL[l]/1000; p=gen.IDS.index(l)+1; fo=dict(metres=m,stop=t); f0,f1=er.photo(p,{},f*f/(t*.024),fo,16/9); f1=(float(gen.screen_code(p,{},fo)),*f1[1:]); row.append((np.clip(V.read(E.dof(S,D,f0,f1))[...,:3],0,1)*255+.5).astype(np.uint8)[::2,::2])
    R.append(np.hstack(row))
Image.fromarray(np.vstack(R)).save(O/"sheet.png")
