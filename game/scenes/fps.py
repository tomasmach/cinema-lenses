"""frame rate at one place: playing, photo mode without a lens and with Arcana 45, frozen by F3; then five lenses by candle light"""
from k import *
tag=sys.argv[1]; J=json.load(open(ROOT+'/mod/out/menu.json')); r={}
def fr(n,s=4):
    a=lua("FC={n=0,t=os.clock()} local id=FC local function f() if FC~=id then return end id.n=id.n+1 Script.SetTimer(0,f,{},true) end f()"); time.sleep(s); r.setdefault(n,[]).append(round(float(lua('out(FC.n/(os.clock()-FC.t)) FC=nil')[-1]),1))
def cvs(**o): lua(' '.join(f"System.SetCVar('{J['cvars'][k]}',{v})" for k,v in o.items()))
def look(yaw,pitch):
    for _ in range(12):
        y,p=t.ang(); dy=(yaw-y+180)%360-180; dp=pitch-p
        if abs(dy)<.15 and abs(dp)<.15: return
        mouse(-dy/.15,-dp/.15); time.sleep(.12)
cap={c:lua(f"out(tostring(System.GetCVar('{c}')))")[-1] for c in ('sys_MaxFPS','r_VSync')}; lua("System.SetCVar('sys_MaxFPS',0) System.SetCVar('r_VSync',0)"); print('limits of the game switched off:',cap,flush=True)
if photo(): out_()
leave_talk(); t.free(); lua("player:SetWorldPos({x=2907.05,y=2921.46,z=106.4}) Calendar.SetWorldTime((math.floor(Calendar.GetWorldTime()/86400)+1)*86400+11*3600)"); time.sleep(9); look(28.9,-7.6); time.sleep(1); pic('fps_'+tag)
if sys.argv[1]=='1': film_('still',3,lambda:None)
for _ in range(4):
    fr('playing'); into(); time.sleep(.6); cvs(lens=0); time.sleep(.6); fr('photo, no lens',3); cvs(lens=2,tstop=3,focal=0,flareOn=0,halation=0); time.sleep(.8); pic('day_'+tag); fr('photo, Arcana 45',3); cvs(flareOn=1,halation=100); time.sleep(.5); fr('photo, flares and halation',3); out_(); time.sleep(1)
    key('F3',.1); time.sleep(.8); lua("local l=CinemaLenses.last l.lens=2 l.flareOn=0 l.halation=0 l.tstop=3"); time.sleep(.6); fr('F3, Arcana 45',3); key('F3',.1); time.sleep(.8)
print(tag,r,flush=True)
if len(sys.argv)>2:
    lua("player:SetWorldPos({x=3113,y=583.2,z=56.4}) Calendar.SetWorldTime((math.floor(Calendar.GetWorldTime()/86400)+1)*86400+14*3600)"); time.sleep(8); look(35,3); into(); key('x',.1); time.sleep(.5)
    for l in (0,1,2,3,4,5): cvs(lens=l,tstop=3,focal=0,flareOn=1,halation=0,focus=len(J['distances'])+10); time.sleep(1); pic(f'lens_{l}'); 
    print('focus row',len(J['distances'])+10,info()); key('x',.1); time.sleep(.3); out_()
