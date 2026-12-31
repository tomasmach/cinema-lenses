"""The way into the running test game: lua() runs a script in it and returns what it gives to out(), key(), mouse() and shot() work on its screen."""
import os,sys,time,re,math,subprocess,uuid
DATA=os.environ.get('CINEMA_LENSES_DATA') or os.path.expanduser('~/.local/share/cinema-lenses'); RUN=f'{DATA}/run'; LOG=f'{DATA}/game/kcd.log'
for l in open(f'{RUN}/env'):
    for m in re.finditer(r'(\w+)=(\S+)',l): os.environ[m[1]]=m[2]
def wr(p,t):
    open(p+'.tmp','w').write(t); os.replace(p+'.tmp',p)
def lua(code,timeout=8):
    i=uuid.uuid4().hex[:8]; pos=os.path.getsize(LOG)
    wr(f'{RUN}/cmd.lua',f'if SCOUT.id ~= "{i}" then SCOUT.id = "{i}" local out = SCOUT.out\nlocal ok, err = pcall(function() {code}\nend) if not ok then out("ERR " .. tostring(err)) end out("END") end\n')
    t=time.time()
    while time.time()-t<timeout:
        with open(LOG,'rb') as f:
            f.seek(pos); s=f.read().decode('utf8','replace')
        L=[l.split(f'[Scout] {i} ',1)[1] for l in s.splitlines() if f'[Scout] {i} ' in l]
        if 'END' in L: return L[:L.index('END')]
        time.sleep(.02)
    raise SystemExit('lua timeout')

from Xlib import X,XK,display
from Xlib.ext import xtest
D=display.Display(os.environ['KD'])
def ev(n,p): xtest.fake_input(D,X.KeyPress if p else X.KeyRelease,D.keysym_to_keycode(XK.string_to_keysym(n))); D.sync()
def key(n,h=.08,after=.12): ev(n,1); time.sleep(h); ev(n,0); time.sleep(after)
def mouse(x,y):
    x=int(round(x)); y=int(round(y))
    while x or y:
        a=max(-600,min(600,x)); b=max(-600,min(600,y)); xtest.fake_input(D,X.MotionNotify,detail=1,x=a,y=b); D.sync(); time.sleep(.05); x-=a; y-=b
def shot(p):
    e=dict(os.environ,DISPLAY=os.environ['KD'],GAMESCOPE_WAYLAND_DISPLAY=os.environ['GWD'])
    p=os.path.abspath(p)
    if os.path.exists(p): os.remove(p)
    subprocess.run(['gamescopectl','screenshot',p],env=e,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    n=-1
    for _ in range(50):
        time.sleep(.1); m=os.path.getsize(p) if os.path.exists(p) else 0
        if m and m==n: return p
        n=m
def cam():
    v=[float(x) for x in lua('SCOUT.cam()')[-1].split()[1:]]
    return v[:3],v[3:6],v[6]
def photo():
    r=lua('out(System.GetPostProcessFxParam("Dof_Active",0)) out(System.GetPostProcessFxParam("Dof_CenterWeight",0))'); return float(r[0])>.5 and abs(float(r[1])-7)<.01
MENU=dict(Dof_User_FocusDistance=100,Dof_MaxCoC=100,Dof_Tod_FocusRange=100,Dof_User_BlurAmount=0,Dof_Tod_BlurAmount=100,Dof_BlendSpeed=100,FilterRadialBlurring_ScreenPosX=100,FilterRadialBlurring_ScreenPosY=100,FilterRadialBlurring_Radius=100,FilterKillCamera_Mode=50)
def lens(n,t=0,f=0):
    """lens, aperture, focal; every other lens setting goes to its neutral value, the photo menu remembers old ones"""
    lua(' '.join(f"System.SetPostProcessFxParam('{a}',{b})" for a,b in MENU.items()))
    cv(v_profileMovement=n,v_dumpFriction=t,r_StereoFlipEyes=f,v_debugSounds=0,v_rockBoats=0,r_VrProjectionPreset=0); time.sleep(.3)
def lens_state(): return lua("local s=CinemaLenses.ReadMenu() out(s.lens..' '..s.tstop..' '..s.focal..' '..s.shape..' '..s.flareColor..' '..s.flareStyle)")[-1]
def cv(**k): lua(' '.join(f"System.SetCVar('{a}',{b})" for a,b in k.items()))
def clean():
    """the game's own depth of field values, so that a lens left over from the previous visit cannot leak in"""
    lua("local M,s=CinemaLenses,System.SetPostProcessFxParam M.stockRange,M.stockBlur=50,0 M.saved={Dof_FocusRange=0,Dof_BlurAmount=1,Dof_FocusMin=2,Dof_FocusMax=10,Dof_FocusLimit=100,FilterArtifacts_GrainTile=1} if not M.lensOn then s('Dof_FocusRange',50) s('Dof_BlurAmount',0) s('Dof_FocusMin',2) s('Dof_FocusMax',10) s('Dof_FocusLimit',100) end")
def enter():
    if photo(): return
    for _ in range(4):
        key('F1',.2)
        for _ in range(20):
            time.sleep(.15)
            if photo(): time.sleep(.5); key('x',.1); time.sleep(.3); lens(0,0,0); clean(); return
    raise SystemExit('photo mode did not open')
def leave():
    for _ in range(4):
        if not photo(): return
        key('Escape',.1)
        for _ in range(12):
            time.sleep(.15)
            if not photo(): time.sleep(.5); return
def ya(d): return math.degrees(math.atan2(d[1],d[0])),math.degrees(math.asin(max(-1,min(1,d[2]))))
def look(yaw,pitch):
    for _ in range(4):
        _,d,_=cam(); y,p=ya(d); dy=(yaw-y+180)%360-180; dp=pitch-p
        if abs(dy)<.12 and abs(dp)<.12: return
        mouse(-dy/.15,-dp/.15); time.sleep(.15)
def fly(P,tol=.03,yaw=None,pitch=None,T=20):
    """closed-loop flight to P: long legs along the view axis, then pulses on three axes"""
    t0=time.time(); last=None; stuck=0
    while time.time()-t0<T:
        p,d,_=cam(); v=[a-b for a,b in zip(P,p)]; L=math.dist(P,p)
        if L<tol: break
        sp=min(20,max(.3,L*1.2)); 
        if L>1.5:
            y,q=ya([x/L for x in v]); look(y,max(-80,min(80,q))); p,d,_=cam(); v=[a-b for a,b in zip(P,p)]
        elif yaw is not None and last!='fine': look(yaw,pitch); last='fine'; p,d,_=cam(); v=[a-b for a,b in zip(P,p)]
        h=math.hypot(d[0],d[1]); r=[d[1]/h,-d[0]/h,0]; u=[r[1]*d[2]-r[2]*d[1],r[2]*d[0]-r[0]*d[2],r[0]*d[1]-r[1]*d[0]]
        cv(wh_photomode_CameraBaseSpeed=round(sp,3))
        a=[sum(x*y for x,y in zip(v,b)) for b in (d,r,u)]
        ks=[('w','s'),('d','a'),('space','c')]; H=[]
        for x,(kp,kn) in zip(a,ks):
            if abs(x)>tol/2: H.append((kp if x>0 else kn,min(1.2,abs(x)/(sp*K))))
        for n,_ in H: ev(n,1)
        t=time.time()
        for n,s in sorted(H,key=lambda z:z[1]):
            time.sleep(max(0,s-(time.time()-t))); ev(n,0)
        time.sleep(.12); q,_,_=cam()
        if math.dist(q,p)<min(.02,L*.1): stuck+=1
        else: stuck=0
        if stuck>3: break
    p,_,_=cam(); return math.dist(P,p)
K=9.0
def leg(P,n=8):
    """exact camera placement while paused: the camera sphere (5 m) follows the player entity, the move is swept"""
    pr=1e9
    for i in range(n):
        c,_,_=cam(); L=math.dist(P,c)
        if L<.004 or L>pr-.003: break
        pr=L; u=[(a-b)/L for a,b in zip(P,c)]; q=[a+5*b for a,b in zip(P,u)]
        lua(f'player:SetWorldPos({{x={q[0]:.5f},y={q[1]:.5f},z={q[2]:.5f}}})'); time.sleep(.05)
    return math.dist(P,cam()[0])
def dolly(P,up=40):
    if leg(P)<.02: return leg(P)
    c=cam()[0]; h=max(c[2],P[2])+up
    leg([c[0],c[1],h]); leg([P[0],P[1],h]); leg(P); return math.dist(P,cam()[0])
def put(x,y,z,yaw=None):
    lua(f'player:SetWorldPos({{x={x},y={y},z={z}}})'+(f' player:SetWorldAngles({{x=0,y=0,z={math.radians(yaw)}}})' if yaw is not None else ''))
def ground(x,y,z,up=2,down=60):
    r=lua(f'local h={{}} local n=Physics.RayWorldIntersection({{x={x},y={y},z={z+up}}},{{x=0,y=0,z=-{down+up}}},1,ent_static+ent_terrain,player.id,nil,h) if n>0 then out(h[1].pos.z) else out(-1) end'); return float(r[-1])
def sheet(fs,out,cols=3,w=640):
    n=len(fs); a=[]; f=''
    for i,x in enumerate(fs): a+=['-i',x]; f+=f'[{i}]scale={w}:-1[v{i}];'
    h=w*9//16
    f+=''.join(f'[v{i}]' for i in range(n))
    f+=(f'xstack=inputs={n}:fill=black:layout='+'|'.join(f'{(i%cols)*w}_{(i//cols)*h}' for i in range(n))) if n>1 else 'copy'
    subprocess.run(['ffmpeg','-v','error','-y',*a,'-filter_complex',f,out])
if __name__=='__main__':
    print('\n'.join(lua(sys.argv[1])))
