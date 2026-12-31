"""A gamepad for the test game: a virtual Xbox 360 controller of the kernel. The whole computer sees it while the script runs, so only with the consent of the owner."""
import atexit,fcntl,os,struct,time
EV_SYN,EV_KEY,EV_ABS=0,1,3
KEYS={'a':0x130,'b':0x131,'x':0x133,'y':0x134,'lb':0x136,'rb':0x137,'view':0x13a,'start':0x13b,'l3':0x13d,'r3':0x13e}
CROSS={'left':(0x10,-1),'right':(0x10,1),'up':(0x11,-1),'down':(0x11,1)}; TRIGGERS={'lt':2,'rt':5}
AXES={'movex':(0,1),'movey':(1,-1),'lookx':(3,1),'looky':(4,-1)}
class Pad:
    def __init__(self):
        self.f=os.open('/dev/uinput',os.O_WRONLY|os.O_NONBLOCK); atexit.register(self.close)
        for kind in (EV_KEY,EV_ABS): fcntl.ioctl(self.f,0x40045564,kind)
        for code in (*KEYS.values(),0x13c): fcntl.ioctl(self.f,0x40045565,code)
        high,low=[0]*64,[0]*64
        for axis,(bottom,top) in {**{a:(-32768,32767) for a in (0,1,3,4)},2:(0,255),5:(0,255),0x10:(-1,1),0x11:(-1,1)}.items(): fcntl.ioctl(self.f,0x40045567,axis); low[axis],high[axis]=bottom,top
        os.write(self.f,struct.pack('80s4HI64i64i64i64i',b'Microsoft X-Box 360 pad',3,0x045e,0x028e,0x0110,0,*high,*low,*[0]*128)); fcntl.ioctl(self.f,0x5501); time.sleep(4)
    def close(self):
        if self.f is None: return
        fcntl.ioctl(self.f,0x5502); os.close(self.f); self.f=None
    def send(self,kind,code,value):
        for k,c,v in ((kind,code,value),(EV_SYN,0,0)): os.write(self.f,struct.pack('llHHi',0,0,k,c,v))
    def set(self,name,down):
        if name in KEYS: self.send(EV_KEY,KEYS[name],int(down))
        elif name in CROSS: self.send(EV_ABS,CROSS[name][0],CROSS[name][1] if down else 0)
        else: self.send(EV_ABS,TRIGGERS[name],255 if down else 0)
    def tap(self,name,hold=.09,wait=.4): self.set(name,True); time.sleep(hold); self.set(name,False); time.sleep(wait)
    def push(self,axis,value,seconds=0):
        code,sign=AXES[axis]; self.send(EV_ABS,code,int(max(-32768,min(32767,sign*value*32767))))
        if seconds: time.sleep(seconds); self.push(axis,0)
