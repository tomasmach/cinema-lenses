"""site.py: the movies of this checkout in a form Ruffle plays, into game/out/site"""
import os,struct,sys,zlib
H=os.path.dirname(os.path.abspath(__file__)); L=os.path.dirname(os.path.dirname(H)); S=L+'/game/out/site'; os.makedirs(S,exist_ok=True)
sys.dont_write_bytecode=True; sys.path[:0]=[L+'/tools',H]
import panel,hands,place,swf
from PIL import Image
def bitmap(char,name,width,height):
    im=Image.open(f'{place.DATA}/movies/pictures/{name.split("/")[-1]}.png').convert('RGBA').resize((width,height),Image.LANCZOS); raw=b''.join(bytes([a,r*a//255,g*a//255,b*a//255]) for r,g,b,a in im.getdata())
    return panel.tag(36,struct.pack('<HBHH',char,5,width,height)+zlib.compress(raw))
driver=next(b for c,b in swf.read(H+'/driver.swf')[2] if c==12)
def put(name,data,script):
    at=data.rindex(panel.tag(12,script)); data=data[:at]+panel.tag(12,driver)+data[at:]; open(f'{S}/{name}.swf','wb').write(data[:4]+struct.pack('<I',len(data))+data[8:])
put('panel',panel.movie(panel.SCRIPT,bitmap),panel.SCRIPT); put('hands',hands.movie(hands.SCRIPT),hands.SCRIPT)
