"""The movie of the settings panel: its parts and its description for the game are put together here, its script is panel.as.
`python3 panel.py --compile` compiles the script with FFDec (folder in $FFDEC) into panel_script.txt; the build of the mod only reads that file."""
import base64,hashlib,os,struct,subprocess,sys,tempfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from movie import tag,bits,rect,text
from place import DATA
HERE=os.path.dirname(os.path.abspath(__file__)); SOURCE,COMPILED=HERE+'/panel.as',HERE+'/panel_script.txt'
PANEL='CinemaLensesPanel'; REGULAR,STRONG=2,3
SHADE_WIDTH,HEIGHT,ROW_WIDTH,RIBBON_HEIGHT,RIBBON_LEFT=1350,1080,900,58,48
#: The two pieces of the ribbon overlap, a smaller panel would show a seam between them.
RIBBON_OVERLAP=2
#: Textures of the menu of the game with the size its own movie gives them.
RIBBON={11:('Textures/menu_selector_small_fancy_left',77,94),12:('Textures/menu_selector_small_middle',72,94)}
#: Buttons in the line of keys: texture of the game, its size and the part of it that is drawn.
ICONS=['xi_shoulderl','xi_shoulderr','xi_a','xi_b','xi_x','xi_y','xi_back_btn','pad_l1','pad_r1','pad_cross','pad_circle','pad_square','pad_triangle','pad_touch']
ICON_SIZE,WIDE_ICONS=64,{'pad_touch':95}
TEXTS={'Title':(REGULAR,48,0,840),'TextLeft':(REGULAR,28,0,620),'TextRight':(REGULAR,28,1,420),'StrongLeft':(STRONG,28,0,620),'StrongRight':(STRONG,28,1,420),'KeyCap':(STRONG,21,2,120),'KeyText':(REGULAR,25,0,420)}

def number(v,bits_=16): return round(v*2**bits_)
def shape(char,width,height,fill):
    """A rectangle with one fill."""
    line=lambda dx,dy:((1,1),(1,1),(15,4),(1,1),(dx*20,17),(dy*20,17))
    edges=bits((1,4),(0,4),(0,1),(0b00010,5),(1,1),*line(0,height),*line(width,0),*line(0,-height),*line(-width,0),(0,6))
    return tag(32,struct.pack('<H',char)+rect(0,width,0,height)+b'\1'+fill+b'\0'+edges)
def matrix(sx,sy,x=0,y=0): return bits((1,1),(22,5),(number(sx),22),(number(sy),22),(0,1),(17,5),(round(x*20),17),(round(y*20),17))
def shade(char):
    """The dark ground of the panel, which begins softly from the left."""
    stops=[bytes([at,0,0,0,alpha]) for at,alpha in ((0,0),(35,90),(78,196),(140,224),(255,236))]
    return shape(char,SHADE_WIDTH,HEIGHT,b'\x10'+matrix(SHADE_WIDTH*20/32768,HEIGHT*20/32768,SHADE_WIDTH/2,HEIGHT/2)+bytes([len(stops)])+b''.join(stops))
def picture(char,name,width,height): return tag(1009,struct.pack('<IHHH',char,14,width,height)+bytes([len(name)])+name.encode()+bytes([len(name)+4])+name.encode()+b'.dds\0')
def place(depth,char,x=0,y=0,name=None): return tag(26,bytes([0x06|(0x20 if name else 0)])+struct.pack('<HH',depth,char)+bits((0,1),(0,1),(17,5),(x*20,17),(y*20,17))+(text(name) if name else b''))
def sprite(char,name,inner): return tag(39,struct.pack('<HH',char,1)+inner+tag(1)+tag(0))+tag(56,struct.pack('<HH',1,char)+text(name))
def field(char,font,size,align,width): return tag(37,struct.pack('<H',char)+rect(0,width,0,round(size*1.5))+b'\x8d\x31'+struct.pack('<HH',font,size*20)+b'\xff\xff\xff\xff'+bytes([align])+b'\0'*8+text('')+text('|'))
def font(char,name): return tag(71,text('gfxfontlib.gfx')+b'\1\0\1\0'+struct.pack('<H',char)+text(name))

def movie(script,picture=picture):
    """picture may be replaced for a player that has no textures of the game."""
    parts=font(REGULAR,'DefaultFont')+font(STRONG,'DefaultFontBold')+shade(8)+sprite(9,'Shade',place(1,8))+place(1,9,name='shade')
    for char,(name,width,height) in RIBBON.items(): parts+=picture(char,name,width,height)
    scale=20*RIBBON_HEIGHT/94
    parts+=shape(13,RIBBON_LEFT,RIBBON_HEIGHT,b'\x41'+struct.pack('<H',11)+matrix(20*RIBBON_LEFT/77,scale))
    parts+=shape(14,ROW_WIDTH-RIBBON_LEFT+RIBBON_OVERLAP,RIBBON_HEIGHT,b'\x40'+struct.pack('<H',12)+matrix(scale,scale))
    parts+=sprite(15,'Ribbon',place(1,13)+place(2,14,RIBBON_LEFT-RIBBON_OVERLAP))
    for i,(name,(face,size,align,width)) in enumerate(TEXTS.items()): parts+=field(20+2*i,face,size,align,width)+sprite(21+2*i,name,place(1,20+2*i,name='tf'))
    for i,name in enumerate(ICONS):
        char,width=40+3*i,WIDE_ICONS.get(name,ICON_SIZE)
        parts+=picture(char,'Textures/buttons/'+name,width,ICON_SIZE)+shape(char+1,width,ICON_SIZE,b'\x41'+struct.pack('<H',char)+matrix(20,20))+sprite(char+2,name,place(1,char+1))
    body=rect(0,1920,0,1080)+struct.pack('<HH',60<<8,1)+tag(69,b'\0'*4)+tag(9,b'\0\0\0')+parts+tag(12,script)+tag(1)+tag(0)
    return b'FWS\x08'+struct.pack('<I',8+len(body))+body

def game_movie():
    """The movie with the header and the note about its exporter that the movies of the game have."""
    data=movie(SCRIPT); at=data.index(tag(69,b'\0'*4)); note=tag(1000,struct.pack('<HIHBB',0x36f,0,14,0,len(PANEL))+PANEL.encode()+b'\0\0')
    return b'GFX\x08'+struct.pack('<I',len(data)+len(note))+data[8:at]+note+data[at:]
def digest(): return hashlib.sha256(open(SOURCE,'rb').read()).hexdigest()
def tags(data):
    at=8+(5+4*(data[8]>>3)+7)//8+4
    while at<len(data):
        head,=struct.unpack_from('<H',data,at); at+=2; length=head&63
        if length==63: length,=struct.unpack_from('<I',data,at); at+=4
        yield head>>6,data[at:at+length]; at+=length
def compile_script(source=SOURCE):
    ffdec=os.environ.get('FFDEC') or DATA+'/ffdec'
    with tempfile.TemporaryDirectory() as work:
        os.makedirs(work+'/in/scripts/frame_1'); open(work+'/in/scripts/frame_1/DoAction.as','w').write(open(source).read()); open(work+'/empty.swf','wb').write(movie(b'\0'))
        run=subprocess.run(['java','-Xmx500m','-jar',ffdec+'/app/ffdec-cli.jar','-importScript',work+'/empty.swf',work+'/full.swf',work+'/in'],capture_output=True,text=True,env=dict(os.environ,HOME=work),cwd=work)
        script=next(b for c,b in tags(open(work+'/full.swf','rb').read()) if c==12)
    assert len(script)>100,'the script was not compiled: '+run.stdout[-800:]+run.stderr[-800:]
    return script

if '--compile' in sys.argv and __name__=='__main__':
    script=compile_script(); lines=base64.b64encode(script).decode()
    open(COMPILED,'w').write(digest()+'\n'+'\n'.join(lines[i:i+120] for i in range(0,len(lines),120))+'\n'); print('compiled',len(script),'bytes')
if os.path.exists(COMPILED):
    first,*rest=open(COMPILED).read().split(); assert first==digest(),'panel.as has changed, run python3 tools/panel.py --compile'
    SCRIPT=base64.b64decode(''.join(rest))

def function(name,**params): return f'<function name="{name}" funcname="fc_{name[0].lower()+name[1:]}">'+''.join(f'<param name="{n}" type="{t}" />' for n,t in params.items())+'</function>'
FUNCTIONS=[function('Start',Title='string'),function('IsReady'),function('AddTab',Text='string'),function('ChooseTab',Index='int'),function('ClearKeys'),function('AddKey',Key='string',Text='string'),function('AddButtons',Icons='string',Text='string'),
 function('ClearRows'),function('AddRow',Kind='int',Text='string'),function('SetRow',Index='int',Text='string',Share='float',Mark='float',From='float'),function('AddPart',Text='string'),function('ChooseRow',Index='int')]
XML=f'''<UIElements name="{PANEL}">
	<UIElement name="{PANEL}" mouseevents="1" cursor="1">
		<GFx file="cinema_lenses_panel.gfx" layer="58"><Constraints><Align mode="fullscreen" scale="1" /></Constraints></GFx>
		<functions>{''.join(FUNCTIONS)}</functions>
		<events><event name="OnPanel" fscommand="onPanel"><param name="What" type="string" /><param name="Index" type="int" /><param name="Value" type="float" /></event><event name="OnPointer" fscommand="onPointer"><param name="What" type="string" /><param name="X" type="float" /><param name="Y" type="float" /><param name="IsOver" type="bool" /></event></events>
	</UIElement>
</UIElements>
'''
def files(): return {'Libs/UI/cinema_lenses_panel.gfx':game_movie(),f'Libs/UI/UIElements/{PANEL}.xml':XML}
