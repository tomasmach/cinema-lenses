"""The gamepad: names of its buttons for Xbox and PlayStation, the maps of the game that bring them to the script, and the graph that brings
them there in photo mode, where the game stands and its maps reach no script."""
from movie import KEYS
from view import graph
ACTION,STILL_MAP='CinemaLensesPad','cinema_lenses_still_move'
#: Button of the mod: its key on a controller of Xbox and of PlayStation.
BUTTONS={'up':('xi_dpad_up','pad_up'),'down':('xi_dpad_down','pad_down'),'left':('xi_dpad_left','pad_left'),'right':('xi_dpad_right','pad_right'),
 'a':('xi_a','pad_cross'),'b':('xi_b','pad_circle'),'x':('xi_x','pad_square'),'y':('xi_y','pad_triangle'),'lb':('xi_shoulderl','pad_l1'),'rb':('xi_shoulderr','pad_r1'),
 'lt':('xi_triggerl_btn','pad_l2'),'rt':('xi_triggerr_btn','pad_r2'),'l3':('xi_thumbl','pad_l3'),'start':('xi_start','pad_start'),'view':('xi_back','pad_touch')}
STICKS={'movex':('xi_thumblx','pad_sticklx'),'movey':('xi_thumbly','pad_stickly'),'lookx':('xi_thumbrx','pad_stickrx'),'looky':('xi_thumbry','pad_stickry')}
SCENE=('view','lb','rb'); STILL=tuple(BUTTONS); PHOTO=('up','down','left','right','a','b','x','y','lb','rb','start')

def button(name): xbox,playstation=BUTTONS[name]; return f'<action name="cinema_lenses_pad_{name}" onPress="1" onRelease="1" xboxpad="{xbox}" pspad="{playstation}" />'
def stick(name): xbox,playstation=STICKS[name]; return f'<action name="cinema_lenses_pad_{name}" retriggerable="1" xboxpad="{xbox}" pspad="{playstation}" />'
STILL_ACTIONS=''.join(map(button,STILL))+''.join(map(stick,STICKS))
#: A map for each kind of scene stands beside the one of the game, so everything the game opens above the scene takes the buttons.
SCENE_MAPS=''.join(f'\t<actionmap name="cinema_lenses_pad_{scene}" priority="{priority}" exclusivity="0">\n\t\t{"".join(map(button,SCENE))}\n\t</actionmap>\n' for scene,priority in (('talk','minigames'),('film','cutscenes')))

def nodes():
    """A listener knows the buttons of its action, whether the map of the action is on or not, and it begins to listen when the script starts the action."""
    found,edges=[('UI:Action:Start','UseAsState="0"')],[]
    for name in PHOTO:
        at=len(found)+1
        found+=[('Input:ActionMaps:ActionListener',f'Action="{STILL_MAP}:cinema_lenses_pad_{name}"')]+[(f'UI:Functions:{KEYS}:Pad',f'Button="{name}" IsDown="{isDown}"') for isDown in (1,0)]
        edges+=[(1,'StartAction',at,'Enable'),(at,'Pressed',at+1,'Call'),(at,'Released',at+2,'Call')]
    return found,edges
FILES={f'Libs/UI/UIActions/{ACTION}.xml':graph(*nodes())}
