"""The movie with the outlines and handles of the windows. It only draws what the script tells it, the mouse comes from the panel or the editor.
`python3 hands.py --compile` compiles hands.as with FFDec, as panel.py does with panel.as, into hands_script.txt; the build only reads that file."""
import base64,hashlib,os,struct,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import panel
from panel import tag,rect,function
HERE=os.path.dirname(os.path.abspath(__file__)); SOURCE,COMPILED=HERE+'/hands.as',HERE+'/hands_script.txt'; NAME='CinemaLensesHands'
def digest(): return hashlib.sha256(open(SOURCE,'rb').read()).hexdigest()
def movie(script):
    body=rect(0,1920,0,1080)+struct.pack('<HH',60<<8,1)+tag(69,b'\0'*4)+tag(9,b'\0\0\0')+tag(12,script)+tag(1)+tag(0)
    return b'FWS\x08'+struct.pack('<I',8+len(body))+body
if '--compile' in sys.argv and __name__=='__main__':
    script=panel.compile_script(SOURCE); lines=base64.b64encode(script).decode()
    open(COMPILED,'w').write(digest()+'\n'+'\n'.join(lines[i:i+120] for i in range(0,len(lines),120))+'\n'); print('compiled',len(script),'bytes')
if os.path.exists(COMPILED):
    first,*rest=open(COMPILED).read().split(); assert first==digest(),'hands.as has changed, run python3 tools/hands.py --compile'
    SCRIPT=base64.b64decode(''.join(rest))
FUNCTIONS=[function('IsReady'),function('SetPicture',Aspect='float'),function('ClearWindow',Slot='int'),
 function('SetWindow',Slot='int',IsChosen='bool',Kind='int',X='float',Y='float',Width='float',Height='float',Turn='float',Feather='float',Part='int',TurnX='float',TurnY='float')]
XML=f'''<UIElements name="{NAME}">
	<UIElement name="{NAME}" cursor="0">
		<GFx file="cinema_lenses_hands.gfx" layer="57"><Constraints><Align mode="fullscreen" scale="1" /></Constraints></GFx>
		<functions>{''.join(FUNCTIONS)}</functions>
	</UIElement>
</UIElements>
'''
def files(): return {'Libs/UI/cinema_lenses_hands.gfx':movie(SCRIPT),f'Libs/UI/UIElements/{NAME}.xml':XML}
