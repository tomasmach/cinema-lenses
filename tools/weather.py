"""Other weather for photo mode without touching the weather of the game. The game keeps a queue of weathers that points into a list of profiles, and that queue is
saved. Each file here is the whole list again, in the same order and with the same names and times, but every profile looks like one kind of weather. Loading it
changes the picture whatever the queue holds, and loading the list of the game brings back exactly what the queue asks for, a half done blend included."""
import os,re,zipfile
W=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
#: Key of the text and the profile of the game that shows it, in the order of the menu.
KINDS=[('clear','cloudless_sunny'),('partly','semicloudy_clear_B'),('cloudy','cloudy_no_rain_C'),('overcast','summer_overcast_C'),('fog','foggy_drizzly_B'),('rain','cloudy_frequent_showers_B'),('storm','foggy_storm')]
LEVELS=('trosecko','kutnohorsko','klaster')
FOLDER,GAME,ACTION='Levels/cinema_lenses','game','CinemaLensesWeather'
#: Without the time in its head the clock stays, and -1 makes the game take its present profile from the list again.
HEAD='<TimeOfDay m_ActiveProfile="-1">'

def definition(level):
    with zipfile.ZipFile(f'{W}/run/game/Data/Levels/{level}/level.pak') as z: name=next(n for n in z.namelist() if n.lower().endswith('mission_mission0.xml')); text=z.read(name).decode()
    return text[text.index('<TimeOfDay'):text.index('</TimeOfDay>')+12]

def split(text):
    """Variables of the list itself and its profiles as (head, variables, the rest)."""
    first=text.index('<Profile '); base=re.sub(r'^<TimeOfDay[^>]*>','',text[:first]); profiles=[]
    for head,body in re.findall(r'(<Profile [^>]*>)(.*?)</Profile>',text[first:],re.S):
        variables=''.join(re.findall(r'<Variable .*?</Variable>',body,re.S)); rest=''.join(re.findall(r'<PriorityOverride[^>]*/>',body))
        profiles.append((head,variables,rest))
    return ''.join(re.findall(r'<Variable .*?</Variable>',base,re.S)),profiles

def whole(base,profiles):
    text=HEAD+base+''.join(f'{head}{variables}{rest}</Profile>' for head,variables,rest in profiles)+'</TimeOfDay>\n'
    return re.sub(r'>\s+<','><',text)

def files(kinds=KINDS):
    texts={definition(level) for level in LEVELS}; assert len(texts)==1,'the levels have different weather'
    text=texts.pop(); base,profiles=split(text); by_name={re.search(r' Name="([^"]*)"',head)[1]:(head,variables) for head,variables,_ in profiles}
    lut=lambda head: re.search(r' ColorGradingLut="[^"]*"',head)[0]
    out={f'{FOLDER}/{GAME}.xml':HEAD+text.split('>',1)[1]}
    for key,name in kinds:
        look,variables=by_name[name]
        out[f'{FOLDER}/{key}.xml']=whole(variables,[(re.sub(r' ColorGradingLut="[^"]*"',lambda _: lut(look),head),variables,rest) for head,_,rest in profiles])
    return out

NODES=[('UI:Action:Start','UseAsState="0"'),('Time:TimeOfDayLoadDefinitionFile','FileName=""'),('UI:Action:End','UseAsState="0"')]
EDGES=[(1,'Args',2,'FileName'),(1,'StartAction',2,'Load'),(2,'Success',3,'EndAction')]
GRAPH={f'Libs/UI/UIActions/{ACTION}.xml':'<Graph>\n\t<Nodes>\n'
 +''.join(f'\t\t<Node Id="{i}" Class="{name}" pos="{i*250},0,0" flags="0">\n\t\t\t<Inputs {inputs} />\n\t\t</Node>\n' for i,(name,inputs) in enumerate(NODES,1))+'\t</Nodes>\n\t<Edges>\n'
 +''.join(f'\t\t<Edge nodeIn="{to}" nodeOut="{at}" portIn="{into}" portOut="{out}" enabled="1" />\n' for at,out,to,into in EDGES)+'\t</Edges>\n</Graph>\n'}
