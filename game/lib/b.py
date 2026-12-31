"""What the movie of the windows was told, a place to begin (beside Kateřina, 11 in the morning)."""
from g import *
def shown(i=None):
    """what the movie was told last: chosen kind x y w h turn feather part turnX turnY"""
    r=lua(f"local M=CinemaLenses local s=M.hands.sent[{i or 'M.window'}] out(s and s~='' and s or 'none')")[-1]
    if r=='none': return None
    v=list(map(float,r.split())); return dict(zip(('chosen','kind','x','y','w','h','turn','f','part','tx','ty'),v))
def raw():
    v=lua("local M=CinemaLenses local w=M.windows[M.window] out(string.format('%d %.4f %.4f %.4f %.4f %.4f %.4f %.2f',M.window,w.x,w.y,w.width,w.height,w.feather,w.rotation,w.exposure))")[-1].split(); return dict(zip(('n','x','y','width','height','feather','rotation','exposure'),map(float,v)))
def reach(kind,deg): 
    c,s=abs(math.cos(math.radians(deg))),abs(math.sin(math.radians(deg))); return (c**8+s**8)**-.125 if kind==1 else 1.
def rim(q,deg,k=1.):
    r=reach(q['kind'],deg)*k; return math.cos(math.radians(deg))*r*q['w'],math.sin(math.radians(deg))*r*q['h']
def local(q,x,y): a=math.radians(q['turn']); dx,dy=x-q['x'],y-q['y']; return dx*math.cos(a)+dy*math.sin(a),dy*math.cos(a)-dx*math.sin(a)
def err(): return lua("out(tostring(CinemaLenses.lastError))")[-1]
def begin(place='ttro_katerina'):
    t.free(); lua(f"local e=System.GetEntityByName('{place}') local q=e:GetWorldPos() player:SetWorldPos({{x=q.x-3,y=q.y+3,z=q.z+.3}}) Calendar.SetWorldTime((math.floor(Calendar.GetWorldTime()/86400)+1)*86400+11*3600)"); time.sleep(7); t.near(place,1.8); print('aim',t.aim(place)); time.sleep(.4)
def menu():
    into(); time.sleep(1)
    if 'open True' not in panel().replace('true','True') or 'shown true' not in panel(): key('m',.1); time.sleep(1)
    tab('windows'); time.sleep(.4); print(panel(),hand())
