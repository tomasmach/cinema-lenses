"""a picture frozen while playing beside Katerina: F4 compares, F2 nothing; lamp and zoom filmed; F3 on and off filmed with a lens"""
from k import *
lens=int(sys.argv[1]); tag=sys.argv[2]; full=len(sys.argv)>3; t.free()
lua("local e=System.GetEntityByName('ttro_katerina') local q=e:GetWorldPos() player:SetWorldPos({x=q.x-3,y=q.y+3,z=q.z+.3}) Calendar.SetWorldTime((math.floor(Calendar.GetWorldTime()/86400)+1)*86400+11*3600)"); time.sleep(6); t.near('ttro_katerina',1.5); print('aim',t.aim('ttro_katerina')); time.sleep(.5)
if True:
    F('F3',1); F('F1',1); lens_to(lens)
    if full:
        F('F1',.7); P(f'c1_{tag}')
        for i,k in enumerate(('F4','F4','F4','F2')): F(k,.3); P(f'c2_{i}_{k}')
        ev('w',1); time.sleep(.9); ev('w',0); time.sleep(.8); F('F1',1); tab('lens'); turn('tipLight',12); F('F1',.8); P('c3_lamp')
        def act():
            for z in (20,0,20,0): time.sleep(.6); lua(f"local M=CinemaLenses M.still.camera.zoom={z}"); time.sleep(1.1)
        film_('c4_lamp_zoom',8,act); P('c4_after'); F('F1',1); turn('tipLight',12,'Left'); F('F1',.7); F('F3',1); F('F3',1); F('F1',1)
    F('F1',.7); F('F3',1)
def act():
    for _ in range(5): time.sleep(.7); key('F3',.1); time.sleep(.5); key('F3',.1)
film_(f'c5_f3_{tag}',8,act); time.sleep(.5); P(f'c6_{tag}'); print(info(),err())
