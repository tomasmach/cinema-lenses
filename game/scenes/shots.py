"""a3.py WHO SHOTS: the way into a dialogue recorded, then its shots running and frozen in the five states; leaves at the end"""
from k import *
who=sys.argv[1]; N=int(sys.argv[2]); tag=who.split('_')[-1][:6]
if photo(): menu_off(); out_(); time.sleep(1)
if not talking():
    begin(who); want(2); V0=held(); json.dump(V0,open(H+'/raw/V0.json','w')); P(f'a3_{tag}_before')
    def act():
        time.sleep(1); key('e',.15); t0=time.time()
        while time.time()-t0<9: time.sleep(1.5); key('e',.08)
    film_(f'a3_{tag}_in',11,act)
seen=[]; t0=time.time(); n=0
while n<N and time.time()-t0<14*N:
    if not talking(): print('talk over'); break
    c=cam_()
    if all(sum(abs(a-b) for a,b in zip(c,q))>.35 for q in seen):
        time.sleep(.2); c=cam_(); seen.append(c); k=f'a3_{tag}{n}'; f=faces(); a=P(k+'_run'); F('F3',.7); r={2:P(k+'_2')}; vw=shotview()
        for s in (4,1,0): want(s); time.sleep(.5); r[s]=P(f'{k}_{s}')
        print('==',k,vw,'| run to F3',apart(a,r[2])); print('   background',{s:edges(p) for s,p in r.items()},'run',edges(a))
        for q in f[:3]: print('   face',q[0],f'{q[3]:.2f} m to {q[5]:.2f}',{s:detail(p,q) for s,p in r.items()},flush=True)
        want(2); F('F3',.5); n+=1
    else: time.sleep(.2); key('e',.08); time.sleep(.3)
print('state',scene(),'error',err())
