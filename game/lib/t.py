"""People: where they are, turning the player to one of them, back to playing."""
from x import *
from sc import lua,shot,key,mouse,photo
N=['Dof_Active','Dof_FocusRange','Dof_BlurAmount','Dof_FocusMin','Dof_FocusMax','Dof_FocusLimit','FilterArtifacts_GrainTile','Dof_User_Active']
def g(): return [round(float(x),3) for x in lua(' '.join(f"out(System.GetPostProcessFxParam('{n}',0))" for n in N))]
def st(): return lua("local M=CinemaLenses out('hraje '..tostring(M.playing~=nil)..' ostření '..tostring(M.playing and M.playing.metres)..' chyba '..tostring(M.lastError)..' zaneprázdněná '..tostring(M.IsGameBusy(os.clock())))")[-1]
def S(n): return shot(f'{H}/raw/{n}.png')
def fps(sec=3):
    lua('''FC={n=0,t=os.clock()} local id=FC local function f() if FC~=id then return end id.n=id.n+1 Script.SetTimer(0,f,{},true) end f()'''); time.sleep(sec); r=float(lua('out(FC.n/(os.clock()-FC.t)) FC=nil')[-1]); return round(r,1)
import math
CAL=None
def ang():
    v=[float(x) for x in lua("local d=System.GetViewCameraDir() out(d.x..' '..d.y..' '..d.z)")[-1].split()]; return math.degrees(math.atan2(v[1],v[0])),math.degrees(math.asin(v[2]))
def calib():
    """degrees of yaw and pitch for one mouse count"""
    global CAL
    for _ in range(3): mouse(0,900); time.sleep(.1)
    for _ in range(1): mouse(0,-600); time.sleep(.3)
    a=ang(); mouse(300,0); time.sleep(.4); b=ang(); mouse(0,-150); time.sleep(.4); c=ang(); CAL=((b[0]-a[0]+180)%360-180)/300,(c[1]-b[1])/-150; print('kalibrace',CAL,a,c); return CAL
def aim(name,bone='Head'):
    """turns the view to a person with the mouse"""
    gy,gp=CAL or calib()
    for _ in range(14):
        v=[float(x) for x in lua(f"local e=System.GetEntityByName('{name}') local q=e:GetBonePos('{bone}') or e:GetWorldPos() local p,d=System.GetViewCameraPos(),System.GetViewCameraDir() out((q.x-p.x)..' '..(q.y-p.y)..' '..(q.z-p.z)..' '..d.x..' '..d.y..' '..d.z)")[-1].split()]
        y=math.degrees(math.atan2(v[1],v[0])-math.atan2(v[4],v[3])); y=(y+180)%360-180; p=math.degrees(math.atan2(v[2],math.hypot(v[0],v[1]))-math.asin(max(-1,min(1,v[5]))))
        if abs(y)<1 and abs(p)<1: return round(math.hypot(v[0],v[1]),2)
        mouse(max(-900,min(900,y/gy*.8)),max(-500,min(500,p/gp*.8))); time.sleep(.15)
    return y,p
def near(name,d=1.5):
    """puts the player in front of a person"""
    lua(f"local e=System.GetEntityByName('{name}') local q,a=e:GetWorldPos(),e:GetDirectionVector(1) player:SetWorldPos({{x=q.x+a.x*{d},y=q.y+a.y*{d},z=q.z+.05}})"); time.sleep(.6)
def free():
    """closes whatever is open until the game is played"""
    for _ in range(5):
        if 'zaneprázdněná false' in st(): return True
        key('Escape'); time.sleep(1.6)
    raise SystemExit('hra se nedá uvolnit: '+st())
