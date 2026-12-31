"""A gamepad for the test game: a virtual Xbox controller of the kernel, held by a process of its own until the game ends. Start it when the game runs:
`setsid python3 game/lib/pad.py &`. The whole computer sees it, so only with the consent of the owner."""
import fcntl,os,struct,subprocess,time
DATA=os.environ.get('CINEMA_LENSES_DATA') or os.path.expanduser('~/.local/share/cinema-lenses'); PIPE=DATA+'/run/pad'
EV_SYN,EV_KEY,EV_ABS=0,1,3
KEYS={'a':0x130,'b':0x131,'x':0x133,'y':0x134,'lb':0x136,'rb':0x137,'view':0x13a,'start':0x13b,'l3':0x13d,'r3':0x13e}
CROSS={'left':(0x10,-1),'right':(0x10,1),'up':(0x11,-1),'down':(0x11,1)}; TRIGGERS={'lt':2,'rt':5}
AXES={'movex':(0,1),'movey':(1,-1),'lookx':(3,1),'looky':(4,-1)}
def fresh():
    """A number for each time the controller is plugged in. One that has been there before stays unnoticed by the game, also after a restart."""
    try: number=int(open(DATA+'/run/pad_number').read())+1
    except FileNotFoundError: number=1
    open(DATA+'/run/pad_number','w').write(str(number)); return number%0xefff
class Device:
    def __init__(self):
        self.f=os.open('/dev/uinput',os.O_WRONLY|os.O_NONBLOCK)
        for kind in (EV_KEY,EV_ABS): fcntl.ioctl(self.f,0x40045564,kind)
        for code in (*KEYS.values(),0x13c): fcntl.ioctl(self.f,0x40045565,code)
        high,low=[0]*64,[0]*64
        for axis,(bottom,top) in {**{a:(-32768,32767) for a in (0,1,3,4)},2:(0,255),5:(0,255),0x10:(-1,1),0x11:(-1,1)}.items(): fcntl.ioctl(self.f,0x40045567,axis); low[axis],high[axis]=bottom,top
        os.write(self.f,struct.pack('80s4HI64i64i64i64i',b'Microsoft X-Box One S pad',3,0x045e,0x1000+fresh(),0x0301,0,*high,*low,*[0]*128)); fcntl.ioctl(self.f,0x5501)
    def send(self,kind,code,value):
        for k,c,v in ((kind,code,value),(EV_SYN,0,0)): os.write(self.f,struct.pack('llHHi',0,0,k,c,v))
def serve():
    """Holds the controller until the test game has ended, or for three minutes without one."""
    if not os.path.exists(PIPE): os.mkfifo(PIPE)
    device=Device(); pipe=os.open(PIPE,os.O_RDWR|os.O_NONBLOCK); rest=b''; wait=time.time()+180; ran=False
    while (runs:=subprocess.run(['systemctl','--user','is-active','-q','kcd2test']).returncode==0) or not ran and time.time()<wait:
        ran=ran or runs
        end=time.time()+2
        while time.time()<end:
            try: rest+=os.read(pipe,4096)
            except BlockingIOError: time.sleep(.002)
            *lines,rest=rest.split(b'\n')
            for line in lines: device.send(*map(int,line.split()))
    os.unlink(PIPE)
class Pad:
    def __init__(self):
        if not os.path.exists(PIPE): raise SystemExit('plug the gamepad in first: setsid python3 game/lib/pad.py &')
        self.f=os.open(PIPE,os.O_WRONLY)
    def send(self,*event): os.write(self.f,('%d %d %d\n'%event).encode())
    def set(self,name,down):
        if name in KEYS: self.send(EV_KEY,KEYS[name],int(down))
        elif name in CROSS: self.send(EV_ABS,CROSS[name][0],CROSS[name][1] if down else 0)
        else: self.send(EV_ABS,TRIGGERS[name],255 if down else 0)
    def tap(self,name,hold=.09,wait=.4): self.set(name,True); time.sleep(hold); self.set(name,False); time.sleep(wait)
    def push(self,axis,value,seconds=0):
        code,sign=AXES[axis]; self.send(EV_ABS,code,int(max(-32768,min(32767,sign*value*32767))))
        if seconds: time.sleep(seconds); self.push(axis,0)
if __name__=='__main__': serve()
