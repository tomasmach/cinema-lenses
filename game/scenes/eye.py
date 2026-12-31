"""eye.py [front|behind]: a picture frozen while playing beside Kateřina, the probe lens flown to her eye (or head) with the real W, with and without the lamp"""
from k import *
where_=sys.argv[1] if len(sys.argv)>1 else 'front'; d=1.5 if where_=='front' else -1.4; t.free(); begin(); V0=held()
lua(f"local e=System.GetEntityByName('ttro_katerina') local q,a=e:GetWorldPos(),e:GetDirectionVector(1) player:SetWorldPos({{x=q.x+a.x*{d},y=q.y+a.y*{d},z=q.z+.05}})"); time.sleep(.7); t.aim('ttro_katerina'); F('F3',.9)
E=seen_eye() if where_=='front' else nums("local e=System.GetEntityByName('ttro_katerina') local a=e:GetBonePos('Head') out(string.format('%.5f %.5f %.5f',a.x,a.y,a.z+.06))")
print('aim',aim_still(E),'without the probe',fly(E,.3,most=5)); aim_still(E); F('F1',.9); lens_to(6); F('F1',.7); print('aim',aim_still(E,6)); print('W: centimetres, seconds',fly(E,.004,most=22),rig()); P('eye_'+where_)
F('F1',.9); turn('tipLight',4); F('F1',.7); P(f'eye_{where_}_lamp'); F('F1',.9); key('t',.06); time.sleep(.5); F('F1',.6); F('F3',1); back('after the flight',V0); print(err())
