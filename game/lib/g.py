"""Windows by mouse: the pointer in a closed loop, a window as it is drawn."""
from x import *
import t; from Xlib import X as XX; from Xlib.ext import xtest
S=H+'/raw'; PW,PH=3440,1440; UW=1080*PW/PH
def pic(n): return shot(f'{S}/{n}.png')
def button(down,b=1): xtest.fake_input(sc.D,XX.ButtonPress if down else XX.ButtonRelease,b); sc.D.sync(); time.sleep(.08)
def cursor():
    r=lua("local c=CinemaLenses.hands.cursor out(c and string.format('%.2f %.2f',c.x,c.y) or 'none')")[-1]; return None if r=='none' else tuple(map(float,r.split()))
SCALE=[1.,1.]
def to(x,y,tol=.8,n=14):
    """closed loop to a place of the picture"""
    for _ in range(n):
        c=cursor()
        if c is None: mouse(3,3); time.sleep(.08); mouse(-3,-3); time.sleep(.08); c=cursor()
        if c is None: mouse(-300,0); time.sleep(.1); continue
        dx,dy=(x-c[0])*PH/1080,(y-c[1])*PH/1080
        if abs(dx)<tol*1.34 and abs(dy)<tol*1.34: return c
        mouse(dx/SCALE[0] if abs(dx)>=1 else 0,dy/SCALE[1] if abs(dy)>=1 else 0); time.sleep(.09); d=cursor()
        for i,want in ((0,dx),(1,dy)):
            if d and abs(want)>60: got=(d[i]-c[i])*PH/1080; SCALE[i]=max(.3,min(3,SCALE[i]*got/want)) if abs(got)>10 else SCALE[i]
    return cursor()
def glide(x,y,steps=20,wait=.02):
    c=cursor(); 
    for i in range(1,steps+1): 
        q=cursor() if i%5==0 else None
        mouse((x-c[0])*PH/1080/steps/SCALE[0],(y-c[1])*PH/1080/steps/SCALE[1]); time.sleep(wait)
    return to(x,y)
def win(n,**k):
    """sets a window as the rows would"""
    w=dict(on=1,shape=0,look=0,exposure=1,x=-30,y=0,width=50,height=45,feather=40,rotation=0,temperature=0,saturation=0,contrast=0,tint=0)|k
    lua(f"local M=CinemaLenses M.window={n} local w=M.windows[{n}] "+' '.join(f'w.{a}={b}' for a,b in w.items())+" w.isUsed=true M.allWindows=1 M.ShowWindow(M.last)"); time.sleep(.25)
def g():
    """the edited window as it is drawn"""
    v=lua("local M=CinemaLenses local g=M.hands.Shape(M.windows[M.window]) out(string.format('%f %f %f %f %f %f %d',g.x,g.y,g.width,g.height,g.turn,g.feather,g.kind))")[-1].split(); return dict(zip(('x','y','w','h','turn','f','kind'),map(float,v)))
def at(q,x,y): a=math.radians(q['turn']); return q['x']+x*math.cos(a)-y*math.sin(a),q['y']+x*math.sin(a)+y*math.cos(a)
def hand(): return lua("local H=CinemaLenses.hands out('shown '..tostring(H.isShown)..' part '..tostring(H.part)..' grab '..tostring(H.grab and H.grab.part)..' window '..CinemaLenses.window..' broken '..tostring(H.isBroken)..' err '..tostring(CinemaLenses.lastError))")[-1]
def clear(): lua("CinemaLenses.ClearWindows() CinemaLenses.hands.side={} CinemaLenses.ShowWindow(CinemaLenses.last)"); time.sleep(.2)
def view(): return [round(v,5) for v in sc.cam()[1]]
