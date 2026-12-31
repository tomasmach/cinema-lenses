"""Table of the settings panel for the script, made from the entries of the photo menu. A new row appears in the tab of its heading by itself.
What needs a word here: a new heading (TABS), the unit of its number (UNITS) and, when a tab grows over LONGEST rows, its division (PARTS)."""
import re
LONGEST=12
#: Name of a tab and the headings whose rows it holds. A heading without a text continues the one before.
TABS=[('lens',['ui_lens_head_lens']),('drawing',['ui_lens_head_bokeh','ui_lens_head_optics']),('flares',['ui_lens_head_flare','ui_lens_head_streaks','ui_lens_head_ghosts','ui_lens_head_glow','ui_lens_head_torch']),('windows',['ui_lens_head_window']),
 ('picture',['ui_photomode_Display','ui_photomode_ScreenEffects','ui_lens_head_grade']),('light',['ui_photomode_TimeOfDay','ui_photomode_3PointLight']),('format',['ui_photomode_Frame','ui_photomode_Logos'])]
#: Tabs that show one part of their rows at a time once they are longer than LONGEST: text of the row that picks the part, then each part with a pattern for the keys of its rows. The other rows stay above.
PARTS={'flares':('part_flare',[('part_streaks','streak.*|flareLength|side|softness'),('part_ghosts','ghost.*|variation'),('part_glow','glow|flareX|flareY'),('part_torch','torch.*')]),
 'windows':('part_window',[('part_colour','window_(exposure|contrast|saturation|temperature|tint)'),('part_place','window_(x|y|width|height|rotation|feather)')]),
 'light':('part_light',[('part_key','.*3PL_?key.*'),('part_fill','.*3PL_?fill.*'),('part_rim','.*3PL_?rim.*')])}
#: Unit of a number and the step of the arrows, by the key of a row or by the variable of the game with its part.
UNITS={'trim':('trim',.05),'boost':('boost',5),'zoom':('zoom',5),'cameraSpeed':('speed',5),'tipLight':('plain',5),'roll':('degrees',1),'edge':('signed',.05,100),'highlight':('plain',5),'softness':('plain',5),'sensitivity':('plain',5),
 'ghostSharp':('plain',12.5),'ghostBlur':('plain',12.5),'flareX':('signed',5),'flareY':('signed',5),'torchX':('signed',5),'torchY':('signed',5),'streakTurn':('degrees',5),
 'gradeStrength':('percent',5),'splitTone':('signed',5),'window_exposure':('stops',.1),'window_rotation':('degrees',2),'window_x':('signed',2),'window_y':('signed',2),'window_width':('plain',2),'window_height':('plain',2),'window_feather':('plain',5),
 **{f'window_{k}':('signed',5) for k in ('contrast','saturation','temperature','tint')},**{k:('percent',5) for k in ('squeeze','swirl','distortion','chroma','vignette')},**{k:('percent',10) for k in ('flareGain','flareLength','streak','side','ghosts','glow','halation','torch')},**{k:('percent',25) for k in ('streakSize','variation','ghostSize')},
 'wh_photomode_CameraRoll':('degrees',1),'wh_r_ExposureBias':('stops',.1),'r_Contrast':('percent',.05,100),'E3DPARAM_HDR_COLORGRADING_COLOR_SATURATION.X':('percent',.05,100),'r_Sharpening':('tenths',.1),'wh_r_WhiteBalance':('signed',.05,100),
 'e_TimeOfDay':('clock',1/6),'wh_e_SunLatitudeOffset':('degrees',5),'wh_e_SunLongitudeOffset':('degrees',5),'E3DPARAM_COLORGRADING_FILTERS_GRAIN.X':('tenths',.2),'wh_r_FilmGrainScale':('percent',.05,100),
 **{f'r_3PL{k}RotZ':('degrees',5) for k in ('Key','Fill','Rim')},**{f'E3DPARAM_3PL_{k}_COLOR.{p}':u for k in ('KEY','FILL','RIM') for p,u in (('V',('tenths',1)),('S',('percent',.05,100)),('H',('hue',1/36)))}}
#: Rows in an order for a photographer. Rows that are not named here follow in the order of the photo menu.
ORDER={'lens':['lens','cameraSpeed','tipLight'],'light':['e_TimeOfDay','weather'],'picture':['wh_r_ExposureBias','wh_r_WhiteBalance'],'flares':['flareOn','look','flareGain','flareColor','sensitivity','glow'],'windows':['window_all','window','window_on','window_shape','window_look','window_exposure','window_contrast','window_saturation','window_temperature']}
#: Shorter names than in the photo menu, by a pattern for the key: the tab or the part above already says what they belong to.
NAMES=[('r_DeferredShadingLights','world_lights'),('look','window_look'),('flareColor','panel_colour'),('flareLength','panel_length'),('streakSize','panel_thickness'),('softness','panel_softness'),('streakTurn','panel_turn'),('ghosts|torch','panel_strength'),('ghostSet','panel_set'),('variation','panel_variety'),('ghostSize','panel_size'),('ghostSharp','panel_outline'),('ghostBlur','panel_blur'),('glow','panel_glow'),('torchTint','panel_colour'),('torchX','panel_across'),('torchY','panel_upright'),
 ('splitTone','panel_split'),('window_exposure','panel_exposure'),('window_contrast','panel_contrast'),('window_saturation|.*3PL.*COLOR.S','panel_saturation'),('.*3PL.*COLOR.V','flareGain'),('.*3PL.*COLOR.H','panel_hue'),('.*3PL.*RotZ','panel_direction')]
#: Choices of the frozen scene that do not begin with their first option.
STILL_DEFAULTS={'scene':2}
SWITCHES=({'ui_lens_switched_off','ui_lens_on'},{'ui_No','ui_Yes'})
ATTRIBUTE=re.compile(r'(\w+)="([^"]*)"')

def quote(s): return f'"@{s}"'
def unit(key,low,high):
    """Unit fields of a slider. One without an entry in UNITS gets as many decimals as its range needs."""
    span=high-low; name,step,*scale=UNITS.get(key) or (('plain',max(1,round(span/40))) if span>=50 else ('tenths',.1) if span>=5 else ('hundredths',.05))
    return f'unit = "{name}", step = {step:.10g}'+(f', scale = {scale[0]}' if scale else '')
def slider(label,where,key,low,high,default,more=''): return f'{{ label = {quote(label)}, {where}, min = {low}, max = {high}, {unit(key,float(low),float(high))}'+(f', default = {default}' if default is not None else '')+more+' }'
def choice(label,where,options,default,more=''):
    isSwitch=set(options) in SWITCHES
    return f'{{ label = {quote(label)}, {where}, options = {{ '+', '.join(map(quote,options))+' }'+(', isSwitch = true' if isSwitch else '')+(f', default = {default}' if default is not None else '')+more+' }'

def name_of(key,label): return next((f'ui_lens_{short}' for pattern,short in NAMES if re.fullmatch(pattern,key)),label)

def table(entries,carriers,still,frozen=(),weathers=(),rig=()):
    """entries: rows of the photo menu in their order. carriers: variable to key of the rows the script knows by key. still: rows of the frozen scene without a place
    in the photo menu, as (label, key, low, high) or (label, key, options). frozen: rows of the game that also work in a frozen scene; they get their key there as still.
    rig: rows of the camera itself, as still, in photo mode too."""
    tab_of={h:name for name,heads in TABS for h in heads}; rows={name:[] for name,_ in TABS}; now=None; number=0
    for e in entries:
        a=dict(ATTRIBUTE.findall(e.split('>')[0]))
        if a.get('HDRVisibility')=='OnlyInHDR':
            key,line=rows[now][-1]; rows[now][-1]=(key,line[:-2]+f', hdr = {{ cvar = "{a["ParameterId"]}", min = {a["Min"]}, max = {a["Max"]}, place = {number-1} }} }}'); continue
        place=number; number+=1
        if 'ParameterId' not in a:
            assert not a['Label'] or a['Label'] in tab_of or a['Label'] in ('ui_photomode_3PointLight',),f'heading {a["Label"]} has no tab in panelrows.TABS'
            now=tab_of.get(a['Label'],now); continue
        name=a['ParameterId']; key=carriers.get(name); kind=a['ParameterType']; part=name+('.'+a['ConverterParameters'] if kind=='EngineParameter' else '')
        where={'CVar':f'cvar = "{name}"','PostEffect':f'fx = "{name}"','EngineParameter':f'place = {place}'}[kind]+(f', key = "{key}"' if key else f', still = "{part}"' if part in frozen else ''); default=a.get('Default')
        rows[now].append((key or part,slider(name_of(key or part,a['Label']),where,key or part,a['Min'],a['Max'],default) if 'Min' in a else choice(name_of(key or part,a['Label']),where,re.findall(r'Element Label="([^"]*)"',e),default)))
    rows['light']=[(key,line[:-2]+', isLamp = true }' if re.fullmatch('.*3PL.*COLOR.V',key) else line) for key,line in rows['light']]
    rows['light'].append(('weather',choice('ui_lens_weather','isWeather = true, key = "weather"',weathers,0)))
    rows['light'].append(('lamps',choice('ui_lens_lamps','isRig = true',['ui_No','ui_Yes'],None)))
    for label,key,low,high in rig: rows['lens'].append((key,slider(label,f'key = "{key}"',key,low,high,0)))
    for label,key,*rest in still:
        rows['lens'].append((key,slider(label,f'key = "{key}"',key,*rest,0,', isStill = true') if len(rest)>1 else choice(label,f'key = "{key}"',rest[0],STILL_DEFAULTS.get(key,0),', isStill = true')))
    out=[]
    for name,_ in TABS:
        picker,parts=PARTS.get(name,(None,[])) if len(rows[name])>LONGEST else (None,[]); lines,counts=[],[0]*(len(parts)+1)
        order=ORDER.get(name,[])
        for key,line in sorted(rows[name],key=lambda row:order.index(row[0]) if row[0] in order else len(order)):
            index=next((i for i,(_,pattern) in enumerate(parts,1) if re.fullmatch(pattern,key,re.I)),0)
            counts[index]+=1; lines.append((index,line[:-2]+(f', part = {index} }}' if index else ' }')))
        longest=counts[0]+(1+max(counts[1:]) if parts else 0); assert longest<=LONGEST or name=='lens' and longest-len(still)<=LONGEST,f'tab {name} has {longest} rows, divide it in panelrows.PARTS'
        lines=[l for i,l in lines if i==0]+[l for i,l in lines if i]
        out.append(f'{{ name = "{name}", label = "@ui_lens_tab_{name}", '+(f'picker = {{ label = "@ui_lens_{picker}", options = {{ '+', '.join(f'"@ui_lens_{t}"' for t,_ in parts)+' } }, ' if parts else '')+'rows = {\n\t\t'+',\n\t\t'.join(lines)+',\n\t} }')
    return '{\n\t'+',\n\t'.join(out)+',\n}'
