"""The small Flash movies of the mod and their description for the game, put together without a Flash compiler. One passes keys and typed
characters to the script and shows nothing. The one of the window editor shows three lines at the bottom of the picture and passes the
mouse. The third one shows the message of a key. Unlike the actions and messages of the game, they work while the game is stopped."""
import struct
WIDTH,HEIGHT,BAND=1920,1080,190
KEYS,PICTURE,MESSAGE='CinemaLensesKeys','CinemaLensesWindows','CinemaLensesMessage'
WHITE,YELLOW=b'\xff\xff\xff\xff',b'\xf6\xe8\x90\xff'

def tag(code,body=b''): return struct.pack('<HI',code<<6|63,len(body))+body
def bits(*pairs):
    """Numbers and their widths in bits, padded to whole bytes."""
    s=''.join(format(v&((1<<n)-1),f'0{n}b') for v,n in pairs); s+='0'*(-len(s)%8)
    return int(s,2).to_bytes(len(s)//8,'big')
def rect(x0,x1,y0,y1): return bits((17,5),*((v*20,17) for v in (x0,x1,y0,y1)))
def text(s): return s.encode()+b'\0'

def op(code,body=b''): return bytes([code])+(struct.pack('<H',len(body))+body if code>=0x80 else b'')
def push(*values):
    kinds={bool:lambda v:b'\5'+bytes([v]),int:lambda v:b'\7'+struct.pack('<i',v),float:lambda v:b'\6'+struct.pack('<d',v)[4:]+struct.pack('<d',v)[:4],str:lambda v:b'\0'+text(v)}
    return op(0x96,b''.join(kinds[type(v)](v) for v in values))
def expr(v):
    """Byte code of a value: bytes are code already, '$a.b' is a variable, everything else is a constant."""
    if isinstance(v,bytes): return v
    if not (isinstance(v,str) and v.startswith('$')): return push(v)
    first,*rest=v[1:].split('.'); return push(first)+op(0x1C)+b''.join(push(r)+op(0x4E) for r in rest)
def call(path,*args):
    body=b''.join(expr(a) for a in reversed(args))+push(len(args)); owner,_,name=path.rpartition('.')
    return body+(expr('$'+owner)+push(name)+op(0x52) if owner else push(name)+op(0x3D))
def do(path,*args): return call(path,*args)+op(0x17)
def put(path,value):
    owner,_,name=path.rpartition('.')
    return (expr('$'+owner)+push(name)+expr(value)+op(0x4F)) if owner else push(name)+expr(value)+op(0x1D)
def math(code,a,b): return expr(a)+expr(b)+op(code)
add=lambda a,b: math(0x47,a,b); subtract=lambda a,b: math(0x0B,a,b); multiply=lambda a,b: math(0x0C,a,b); divide=lambda a,b: math(0x0D,a,b)
def unless_empty(value,*body):
    code=b''.join(body); return expr(value)+push('')+op(0x49)+op(0x9D,struct.pack('<h',len(code)))+code
def function(params,*body,name=''):
    """A named function, or without a name a value."""
    code=b''.join(body); return op(0x9B,text(name)+struct.pack('<H',len(params))+b''.join(map(text,params))+struct.pack('<H',len(code)))+code
def send(event,*args): return do('flash.external.ExternalInterface.call',event,*args)
def listen(owner,listener,**handlers):
    return [put(listener,call('Object')),*(put(f'{listener}.{name}',f) for name,f in handlers.items()),do(f'{owner}.addListener','$'+listener)]

def field(number,size,color,isTyped=False):
    """A centred line, or the invisible one that takes the typed characters."""
    return tag(37,struct.pack('<H',number)+rect(0,1800,0,50)+(b'\x85\x01' if isTyped else b'\x8d\x33')+struct.pack('<HH',2,size*20)+color+(b'' if isTyped else b'\2'+b'\0'*8)+text('')+(b'' if isTyped else text('<p align="center"></p>')))
def place(depth,number,x,y,name): return tag(26,bytes([0x26])+struct.pack('<HH',depth,number)+bits((0,1),(0,1),(17,5),(x*20,17),(y*20,17))+text(name))
def shade(number):
    """A band across the bottom that darkens the picture behind the lines, softly from its upper edge."""
    turn=bits((1,1),(18,5),(0,18),(0,18),(1,1),(18,5),(round(BAND*20/32768*65536),18),(round(-BAND*20/32768*65536),18),(17,5),(WIDTH*10,17),(BAND*10,17))
    fill=b'\x01\x10'+turn+b'\x03'+b'\x00\0\0\0\x00'+b'\x78\0\0\0\x78'+b'\xff\0\0\0\xb4'
    line=lambda dx,dy: ((1,1),(1,1),(15,4),(1,1),(dx,17),(dy,17))
    edges=bits((1,4),(0,4),(0,1),(0b00010,5),(1,1),*line(0,BAND*20),*line(WIDTH*20,0),*line(0,-BAND*20),*line(-WIDTH*20,0),(0,6))
    return tag(32,struct.pack('<H',number)+rect(0,WIDTH,0,BAND)+fill+b'\0'+edges)
def ground(number,width,height,alpha):
    """A dark rectangle as a clip, so that a script can fit it to a text."""
    line=lambda dx,dy: ((1,1),(1,1),(15,4),(1,1),(dx*20,17),(dy*20,17))
    edges=bits((1,4),(0,4),(0,1),(0b00010,5),(1,1),*line(0,height),*line(width,0),*line(0,-height),*line(-width,0),(0,6))
    drawn=tag(32,struct.pack('<H',number)+rect(0,width,0,height)+b'\x01\0'+bytes([0,0,0,alpha])+b'\0'+edges)
    return drawn+tag(39,struct.pack('<HH',number+1,1)+place(1,number,0,0,'shape')+tag(1)+tag(0))
def movie(parts,*script):
    body=rect(0,WIDTH,0,HEIGHT)+struct.pack('<HH',60<<8,1)+tag(69,b'\0'*4)+tag(9,b'\0\0\0')+tag(71,text('gfxfontlib.gfx')+b'\1\0\1\0'+struct.pack('<H',2)+text('DefaultFont'))+parts+tag(12,put('_global.gfxExtensions',True)+b''.join(script)+b'\0')+tag(1)+tag(0)
    return b'FWS\x08'+struct.pack('<I',8+len(body))+body

LINES={'first':(28,WHITE,898),'second':(20,WHITE,950),'third':(20,WHITE,988)}
keys=movie(field(3,20,WHITE,True)+place(1,3,60,-100,'typed'),
 *listen('Key','keys',onKeyDown=function([],send('onKey',call('Key.getCode'),True)),onKeyUp=function([],send('onKey',call('Key.getCode'),False))),
 function(['button','isDown'],send('onPad','$button','$isDown'),name='fc_pad'),
 put('_root.typed.onChanged',function([],unless_empty('$_root.typed.text',send('onText','$_root.typed.text'),put('_root.typed.text','')))),do('Selection.setFocus','_root.typed'))
picture=movie(shade(9)+place(1,9,0,HEIGHT-BAND,'shade')+b''.join(field(3+i,size,color)+place(2+i,3+i,60,y,name) for i,(name,(size,color,y)) in enumerate(LINES.items())),
 function(['a','b','c'],*(put(f'_root.{name}.htmlText',f'${p}') for name,p in zip(LINES,'abc')),name='fc_setLines'),
 function(['w','h'],put('narrow',divide(multiply('$h',1600),multiply('$w',9))),*(put(f'_root.{name}._xscale','$narrow')+put(f'_root.{name}._x',subtract(960,multiply('$narrow',9))) for name in LINES),name='cry_onResize'),
 *listen('Mouse','mouse',onMouseMove=function([],send('onMouse','$_root._xmouse','$_root._ymouse')),onMouseDown=function(['b'],send('onMouse','$_root._xmouse','$_root._ymouse'),send('onButton','$b',True)),onMouseUp=function(['b'],send('onButton','$b',False)),onMouseWheel=function(['d'],send('onWheel','$d'))))

#: The message: its upper edge and the room beside the text. A wide screen stretches the movie, so the text is narrowed again.
MESSAGE_TOP,MESSAGE_ROOM=790,70
message=movie(ground(5,100,50,150)+place(1,6,0,MESSAGE_TOP,'ground')+field(3,28,YELLOW)+place(2,3,60,MESSAGE_TOP+5,'line'),put('narrow',100),
 function([],put('_root.ground._width',divide(multiply(add('$_root.line.textWidth',MESSAGE_ROOM),'$narrow'),100)),put('_root.ground._x',subtract(960,divide('$_root.ground._width',2))),name='fit'),
 function(['a'],put('_root.line.htmlText','$a'),do('fit'),name='fc_setText'),
 function(['w','h'],put('narrow',divide(multiply('$h',1600),multiply('$w',9))),put('_root.line._xscale','$narrow'),put('_root.line._x',subtract(960,multiply('$narrow',9))),do('fit'),name='cry_onResize'))

def event(name,**params): return f'<event name="{name}" fscommand="{name[0].lower()+name[1:]}">'+''.join(f'<param name="{n}" type="{t}" />' for n,t in params.items())+'</event>'
def element(name,file,options,inner,layer=60): return f'\t<UIElement name="{name}" {options}>\n\t\t<GFx file="{file}" layer="{layer}"><Constraints><Align mode="fullscreen" scale="1" /></Constraints></GFx>\n\t\t{inner}\n\t</UIElement>\n'
#: Files of the movies by their place in the pak of the mod.
FILES={'Libs/UI/cinema_lenses_keys.gfx':keys,'Libs/UI/cinema_lenses_windows.gfx':picture,'Libs/UI/cinema_lenses_message.gfx':message,'Libs/UI/UIElements/CinemaLenses.xml':'<UIElements name="CinemaLenses">\n'
 +element(KEYS,'cinema_lenses_keys.gfx','keyevents="1" cursor="0"','<functions><function name="Pad" funcname="fc_pad"><param name="Button" type="string" /><param name="IsDown" type="bool" /></function></functions><events>'+event('OnKey',Code='int',IsDown='bool')+event('OnText',Text='string')+event('OnPad',Button='string',IsDown='bool')+'</events>')
 +element(PICTURE,'cinema_lenses_windows.gfx','mouseevents="1" cursor="1"','<functions><function name="SetLines" funcname="fc_setLines">'+''.join(f'<param name="{n}" type="string" />' for n in LINES)+'</function></functions><events>'+event('OnMouse',X='float',Y='float')+event('OnButton',Button='int',IsDown='bool')+event('OnWheel',Delta='float')+'</events>')
 +element(MESSAGE,'cinema_lenses_message.gfx','mouseevents="0" cursor="0"','<functions><function name="SetText" funcname="fc_setText"><param name="Text" type="string" /></function></functions>',59)
 +'</UIElements>\n'}
