"""site.py: the movies of this checkout in a form Ruffle plays, into game/out/site"""
import io,os,struct,sys,zipfile,zlib
H=os.path.dirname(os.path.abspath(__file__)); L=os.path.dirname(os.path.dirname(H)); S=L+'/game/out/site'; os.makedirs(S,exist_ok=True)
sys.dont_write_bytecode=True; sys.path[:0]=[L+'/tools',H]
import fonts,panel,hands,movie,place,swf
from PIL import Image
def bitmap(char,name,width,height):
    known=f'{place.DATA}/movies/pictures/{name.split("/")[-1]}.png'
    if os.path.exists(known): im=Image.open(known).convert('RGBA').resize((width,height),Image.LANCZOS)
    else: im=Image.open(io.BytesIO(zipfile.ZipFile(f'{place.GAME}/Data/IPL_GameData.pak').read(f'Libs/UI/{name}.dds'))).convert('RGBA').resize((width,height),Image.LANCZOS)
    raw=b''.join(bytes([a,r*a//255,g*a//255,b*a//255]) for r,g,b,a in im.getdata())
    return panel.tag(36,struct.pack('<HBHH',char,5,width,height)+zlib.compress(raw))
driver=next(b for c,b in swf.read(H+'/driver.swf')[2] if c==12)
def put(name,data,script=None):
    """The driver goes in front of the script, or behind it where the movie has functions of its own that the driver calls at once."""
    at=data.rindex(panel.tag(12,script)) if script else data.rindex(panel.tag(1)+panel.tag(0)); data=data[:at]+panel.tag(12,driver)+data[at:]; open(f'{S}/{name}.swf','wb').write(data[:4]+struct.pack('<I',len(data))+data[8:])
put('panel',panel.movie(panel.SCRIPT,bitmap),panel.SCRIPT); put('hands',hands.movie(hands.SCRIPT),hands.SCRIPT)
put('message',movie.message); put('windows',movie.picture)
#: The fonts of every language as the game maps them, one library for each entry of its font config.
os.makedirs(S+'/fonts',exist_ok=True)
for language in fonts.configs():
    names=[('DefaultFont',1),('DefaultFontBold',2)]; head=panel.rect(0,20,0,20)+struct.pack('<HH',60<<8,1)
    swf.write(f'{S}/fonts/{language}.gfx',8,head,[(69,b'\0'*4),(9,b'\0\0\0')]+[t for name,char in names for t in ((75,struct.pack('<H',char)+fonts.of(language,name).body[2:]),(56,struct.pack('<HH',1,char)+panel.text(name)))]+[(1,b''),(0,b'')])
