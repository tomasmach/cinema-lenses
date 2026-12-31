"""buildgame.py: builds the mod folder into mod/out/cinema_lenses. The packing code comes from shaders/out_game, so build the shaders first."""
import os,sys,re,shutil,zipfile,xml.dom.minidom
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from movie import FILES as MOVIES
from view import FILES as VIEWS
import hands,languages,pad,panel,panelrows,place,weather
W=place.ROOT
ID='cinema_lenses'; VERSION='1.8.1'; OUT=f'{W}/mod/out/{ID}'
T={ # key: (cs, en)
'head_lens':('Kamera a objektiv','Camera and lens'),'lens':('Objektiv','Lens'),'focal':('Ohnisko','Focal length'),'tstop':('Clona','Aperture'),'focus':('Ostření','Focus'),'trim':('Doostření (blíž / dál)','Focus trim (near / far)'),'boost':('Intenzita rozostření','Blur intensity'),
'head_bokeh':('Bokeh (střed = podle objektivu)','Bokeh (middle = from lens)'),'shape':('Tvar clony','Iris shape'),'squeeze':('Eliptičnost','Oval stretch'),'swirl':('Swirly bokeh','Swirly bokeh'),'edge':('Okraj (krém / bublina)','Disc edge (cream / bubble)'),
'head_optics':('Kresba (střed = podle objektivu)','Character (middle = from lens)'),'distortion':('Soudkové zkreslení','Barrel distortion'),'chroma':('Chromatická aberace','Chromatic aberration'),'vignette':('Viněta','Vignette'),
'head_flare':('Flares (100 = podle vzhledu)','Flares (100 = from look)'),'flareOn':('Flares','Flares'),'look':('Vzhled flares','Flare look'),'flareGain':('Intenzita','Intensity'),'flareColor':('Barva flares','Flare colour'),'sensitivity':('Citlivost na světla','Light sensitivity'),'flareX':('Posun flares vodorovně','Move flares left / right'),'flareY':('Posun flares svisle','Move flares up / down'),
'head_streaks':('Pruhy','Streaks'),'streak':('Hlavní pruh','Main streak'),'side':('Vedlejší pruhy','Secondary streaks'),'flareLength':('Délka pruhů','Streak length'),'streakSize':('Tloušťka pruhů','Streak thickness'),'softness':('Měkkost pruhů','Streak softness'),'streakTurn':('Natočení pruhů (°)','Streak angle (°)'),
'head_ghosts':('Odlesky (odrazy uvnitř objektivu)','Ghosts (reflections inside the lens)'),'ghosts':('Síla odlesků','Ghost strength'),'ghostSet':('Sada odlesků','Ghost set'),'variation':('Pestrost odlesků','Ghost variety'),'ghostSize':('Velikost odlesků','Ghost size'),'ghostSharp':('Ostrost obrysů odlesků','Ghost outline sharpness'),'ghostBlur':('Rozostření odlesků','Ghost blur'),
'head_glow':('Záře','Glow'),'glow':('Záře a závoj kolem světel','Glow and veil around lights'),'halation':('Halation','Halation'),
'head_torch':('Baterka mimo záběr','Flashlight off camera'),'torch':('Síla baterky','Flashlight strength'),'torchTint':('Barva baterky','Flashlight colour'),'torchX':('Baterka vodorovně (100 = kraj)','Flashlight left / right (100 = edge)'),'torchY':('Baterka svisle (100 = kraj)','Flashlight up / down (100 = edge)'),
'by_look':('Podle vzhledu','From look'),'look1':('Decentní Arcana','Gentle Arcana'),'look2':('Teplé svíčky','Warm candles'),'look3':('Staré sklo','Old glass'),'look4':('Star Trek','Star Trek'),'look5':('Sci-fi modrá','Sci-fi blue'),
'set1':('Čistá','Clean'),'set2':('Klasická','Classic'),'set3':('Srpky','Moons'),'set4':('Hvězdičky','Stars'),'set5':('Čárky','Lines'),'set6':('Shluk','Cluster'),'set7':('Staré sklo','Old glass'),'set8':('Střídmá','Few'),
'white':('Bílá','White'),'warm':('Teplá','Warm'),'candle':('Svíčka','Candle'),'cyan':('Azurová','Cyan'),'gold':('Zlatá','Gold'),
'highlight':('Světla v bokehu','Bokeh highlights'),
'head_grade':('Barevný profil','Colour profile'),'grade':('Barevný profil','Colour profile'),'gradeStrength':('Síla profilu','Profile strength'),'splitTone':('Split tone (vpravo teal & orange)','Split tone (right teal & orange)'),'panel_split':('Split tone','Split tone'),'grade_none':('Bez profilu','No profile'),
'head_window':('Okna (O = úprava myší)','Windows (O = edit by mouse)'),'window':('Okno','Window'),'window1':('Okno 1','Window 1'),'window2':('Okno 2','Window 2'),'window3':('Okno 3','Window 3'),'window4':('Okno 4','Window 4'),'window_all':('Všechna okna','All windows'),'window_on':('Zapnuto','On'),'window_shape':('Tvar','Shape'),'window_look':('Vzhled','Look'),'on':('Zapnuto','On'),'look_own':('Vlastní','Own'),'window_x':('Vlevo / vpravo','Left / right'),'window_y':('Dolů / nahoru','Down / up'),'window_width':('Šířka','Width'),'window_height':('Výška','Height'),'window_rotation':('Natočení','Rotation'),'window_feather':('Měkkost okraje','Feather'),'window_exposure':('Expozice okna','Window exposure'),'window_contrast':('Kontrast okna','Window contrast'),'window_saturation':('Sytost okna','Window saturation'),'window_temperature':('Teplota (studená / teplá)','Temperature (cool / warm)'),'window_tint':('Odstín (zelená / purpurová)','Tint (green / magenta)'),
'ellipse':('Elipsa','Ellipse'),'ellipse_out':('Mimo elipsu','Outside ellipse'),'rect':('Obdélník','Rectangle'),'rect_out':('Mimo obdélník','Outside rectangle'),'from_top':('Přechod shora','Gradient from top'),'from_bottom':('Přechod zdola','Gradient from bottom'),'look_face':('Světlo na obličej','Face light'),'look_back':('Tmavší pozadí','Darker background'),'look_lamp':('Teplá lampa','Warm lamp'),'look_sky':('Chladná obloha','Cool sky'),'look_spot':('Bodové světlo','Spot'),
'edit_exposure':('Expozice','Exposure'),'edit_feather':('Měkkost','Feather'),'edit_off':('vypnuto','off'),'edit_full':('Volné okno už není','No window is free'),'edit_all_off':('Všechna okna jsou vypnutá, H je zapne','All windows are off, H turns them on'),
'edit_place':('<Táhni myší>: uvnitř okna posun, okraj a body velikost, tenká čára měkkost, kroužek na tyčce natočení   <Klik> do jiného okna ho vybere, stejně jako <1-4>','<Drag>: inside the window moves it, the edge and the dots size it, the thin line is the feather, the ring on the stick turns it   <Click> another window to pick it, or press <1-4>'),
'edit_switch':('<Kolečko> velikost, <Shift> šířka, <Ctrl> výška, <F> měkkost   <Q E> natočení   <Nahoru dolů> expozice   <Mezerník> vypnout okno, <H> všechna   <C> kopie   <Delete> smazat   <O> hotovo','<Wheel> size, <Shift> width, <Ctrl> height, <F> feather   <Q E> turn   <Up Down> exposure   <Space> window off, <H> all   <C> copy   <Delete> remove   <O> done'),
'compare1':('Rozostření hry','Depth of field of the game'),'compare2':('Bez rozostření','No depth of field'),'compare0':('Obraz s objektivem','Picture with the lens'),'compare3':('Obraz s objektivem bez flares a halation','Picture with the lens, without flares and halation'),'head_scene':('Filmečky a rozhovory (F2, F4)','Cutscenes and dialogues (F2, F4)'),'scene':('Síla objektivu ve scénách','Lens strength in scenes'),'state0':('Úplně vypnuto','Completely off'),'state1':('Podle hry','As in the game'),'state2':('Arcana ultra jemně','Arcana ultra subtle'),'state3':('Arcana jemně','Arcana subtle'),'state4':('Arcana naplno','Arcana full'),'switched_off':('Vypnuto','Off'),'face':('Obličej / střed','Face, else centre'),
'cameraSpeed':('Rychlost kamery','Camera speed'),'tipLight':('Světlo na objektivu','Light on the lens'),'weather':('Počasí','Weather'),'weather_game':('Podle hry','From the game'),'weather_clear':('Jasno','Clear'),'weather_partly':('Polojasno','Partly cloudy'),'weather_cloudy':('Oblačno','Cloudy'),'weather_overcast':('Zataženo','Overcast'),'weather_fog':('Mlha','Fog'),'weather_rain':('Déšť','Rain'),'weather_storm':('Bouřka','Storm'),
'world_lights':('Louče a svíčky ve světě','Torches and candles'),'lamps':('Světla na postavu','Lights on the character'),'head_still':('Kamera','Camera'),'zoom':('Zoom','Zoom'),'texts':('Texty hry','Game texts'),'texts_on':('Zobrazené','Shown'),'texts_off':('Skryté','Hidden'),'still_keys':('Šipky vybírají a mění, kolečko mění. R výchozí, X skryje menu, O okna myší, F2 a F4 rozostření, F3 konec.','Arrows choose and change, the wheel changes. R resets, X hides the menu, O windows by mouse, F2 and F4 blur, F3 ends.'),
'panel_photo':('Nastavení fotomódu','Photo mode settings'),'panel_still':('Zastavená scéna','Frozen scene'),
'panel_length':('Délka','Length'),'panel_thickness':('Tloušťka','Thickness'),'panel_softness':('Měkkost','Softness'),'panel_turn':('Natočení','Angle'),'panel_strength':('Síla','Strength'),'panel_set':('Sada','Set'),'panel_variety':('Pestrost','Variety'),'panel_size':('Velikost','Size'),'panel_outline':('Ostrost obrysů','Outline sharpness'),'panel_blur':('Rozostření','Blur'),'panel_glow':('Záře a závoj','Glow and veil'),'panel_colour':('Barva','Colour'),'panel_across':('Vodorovně (100 = kraj)','Left / right (100 = edge)'),'panel_upright':('Svisle (100 = kraj)','Up / down (100 = edge)'),
'panel_exposure':('Expozice','Exposure'),'panel_contrast':('Kontrast','Contrast'),'panel_saturation':('Sytost','Saturation'),'panel_hue':('Odstín','Hue'),'panel_direction':('Směr','Direction'),
'tab_lens':('Objektiv','Lens'),'tab_drawing':('Kresba','Character'),'tab_flares':('Flares','Flares'),'tab_windows':('Okna','Windows'),'tab_picture':('Obraz','Picture'),'tab_light':('Světlo','Light'),'tab_format':('Formát','Format'),
'part_flare':('Nastavit','Adjust'),'part_streaks':('Pruhy','Streaks'),'part_ghosts':('Odlesky','Ghosts'),'part_glow':('Záři a posun','Glow and place'),'part_torch':('Baterku','Flashlight'),'part_window':('Nastavit','Adjust'),'part_colour':('Světlo a barvu','Light and colour'),'part_place':('Místo a velikost','Place and size'),'part_light':('Světlo','Light'),'part_key':('Hlavní','Key'),'part_fill':('Doplňkové','Fill'),'part_rim':('Okrajové','Rim'),
'key_tab':('záložka','tab'),'key_reset':('záložku zpět','reset tab'),'key_reset_all':('vše zpět','reset all'),'key_hold_reset_all':('podrž: vše zpět','hold: reset all'),'key_shoot':('vyfotit','take photo'),'key_hide':('skrýt','hide'),'key_mouse':('bez menu','no menu'),'cap_mouse':('Myš','Mouse'),'key_drag':('táhni v obraze','drag in picture'),'window_of':('ze','of'),'key_close':('zavřít','close'),'key_compare':('porovnat','compare'),'key_game':('hra / vypnuto','game / off'),'key_strength':('síla','strength'),'key_end':('konec','end'),
'no_shaders':('Cinema Lenses: objektivy se nenačetly. Vypni hru a zkopíruj ze zipu znovu složky Mods a Engine.','Cinema Lenses: the lenses are not loaded. Close the game and copy the folders Mods and Engine from the zip again.'),'old_shaders':('Cinema Lenses: objektivy jsou z jiné verze. Vypni hru, smaž v Engine soubory cinema_lenses a zkopíruj mod znovu.','Cinema Lenses: the lenses are from another version. Close the game, delete the cinema_lenses files in Engine and copy the mod again.'),
'off':('Bez objektivu','No lens'),'af0':('Střed','Centre'),'af1':('Nahoře','Top'),'af2':('Dole','Bottom'),'af3':('Vlevo','Left'),'af4':('Vpravo','Right'),'af5':('Vlevo nahoře','Top left'),'af6':('Vpravo nahoře','Top right'),'af7':('Vlevo dole','Bottom left'),'af8':('Vpravo dole','Bottom right'),'inf':('Nekonečno','Infinity'),'by_lens':('Podle objektivu','From lens'),'default':('Výchozí','Default'),
'round':('Kruh','Circle'),'b5':('5 lamel','5 blades'),'b6':('6 lamel','6 blades'),'b8':('8 lamel','8 blades'),'star':('Hvězda','Star'),'heart':('Srdce','Heart'),
'blue':('Modrá','Blue'),'amber':('Jantarová','Amber'),'source':('Podle světla','Source colour'),'red':('Červená','Red'),'orange':('Oranžová','Orange'),'green':('Zelená','Green'),'violet':('Fialová','Violet'),
}
#: Colour profiles by their name in the packing code, which holds the order of the shader.
GRADES={'teal':('Teal & Orange','Teal & Orange'),'print':('Teplý film','Warm film'),'gold':('Zlatá hodina','Golden hour'),'winter':('Studená zima','Cold winter'),'nordic':('Severská krimi','Nordic noir'),'bleach':('Bleach bypass','Bleach bypass'),'faded':('Vybledlý film','Faded film'),'candle':('Noc při svíčkách','Candlelit night'),'night':('Americká noc','Day for night'),'mono':('Černobílá','Black and white')}
T|={f'grade_{k}':v for k,v in GRADES.items()}
STOCK_CZECH={'ui_photomode_Frame':('Formát a mřížka','Frame'),'ui_photomode_CameraRoll':('Náklon kamery','Roll'),'ui_photomode_Display_Sharpening':('Digitální ostrost','Sharpening')}
#: English names of the rows of the game, the source of the better names in mod/texts.
STOCK_ENGLISH=dict(re.findall(r'<Row><Cell>(ui_photomode_\w+)</Cell><Cell>.*?</Cell><Cell>(.*?)</Cell>',place.from_game('Localization/English_xml.pak','text_ui_menus.xml')))
PACK=open(f'{W}/shaders/out_game/lens_pack.lua').read()
GRADE_IDS=re.findall(r'"(\w+)"',re.search(r'Lens\.colourLooks = \{(.*?)\}',PACK)[1]); assert set(GRADE_IDS)==set(GRADES)
NAMES={'arcana32':'DZO Arcana 32','arcana45':'DZO Arcana 45','arcana75':'DZO Arcana 75','helios44':'Helios 44-2 58','petzval85':'Petzval 85','xtract24':'DZO X-Tract 18-28'}
GLASS={'arcana32':32,'arcana45':45,'arcana75':75,'helios44':58,'petzval85':85,'xtract24':24}
IDS=re.findall(r'\{ id = "(\w+)"',PACK); LENSES=[NAMES[i] for i in IDS]
TSTOPS=['T1.3','T1.5','T1.8','T2.1','T2.4','T2.8','T3.4','T4','T4.8','T5.6','T8','T11','T16']; FOCALS=[8,12,15,18,21,25,28,32,35,40,45,50,65,75,85,100,135]; DISTANCES=['0.02','0.03','0.05','0.1','0.2','0.3','0.5','0.7','1','1.5','2','3','4','6','10','20']
for i,n in enumerate(LENSES): T[f'lens{i+1}']=(n,n)
#: States of the scenes: what the keys F2 and F4 write on the screen, put together by state_texts.
STATES={'scene0':('Rozostření: úplně vypnuto','Blur: completely off'),'scene1':('Rozostření ve scénách: podle hry','Blur in scenes: as in the game'),
'strength2':('ultra jemně','ultra subtle'),'strength3':('jemně','subtle'),'strength4':('naplno','full'),
'scene_lens':('Rozostření ve scénách: {lens} {strength}','Blur in scenes: {lens} {strength}'),'scene_no_lens':('Rozostření ve scénách: {strength}, ale bez objektivu rozostřuje hra','Blur in scenes: {strength}, but without a lens the game blurs'),
'scene_probe':('{text}. Zmrazený obraz řídí clona.','{text}. The aperture rules a frozen picture.'),'scene_wide':('{text}. Široký záběr zůstává ostrý.','{text}. A wide shot stays sharp.')}
def state_texts(t):
    """The messages of one language from its STATES. Those with the lens name the chosen one, and each has a form for a wide shot, which stays sharp."""
    said={k:t[k] for k in ('scene0','scene1')}
    for i in (2,3,4):
        said[f'scene{i}_0']=t['scene_no_lens'].format(strength=t[f'strength{i}'])
        for j,name in enumerate(LENSES,1):
            short='Arcana' if 'Arcana' in name else 'DZO X-Tract' if 'X-Tract' in name else name.split()[0]
            said[f'scene{i}_{j}']=t['scene_lens'].format(lens=short,strength=t[f'strength{i}'])
            if 'X-Tract' in name: said[f'scene{i}_probe']=t['scene_probe'].format(text=said[f'scene{i}_{j}'])
    return said|{f'{k}_wide':t['scene_wide'].format(text=v) for k,v in said.items() if k!='scene0' and not k.endswith('_probe')}
#: What a translation needs. Names of lenses and numbers with their units are the same everywhere.
TRANSLATED={k:en for k,(_,en) in (T|STATES).items() if not re.fullmatch(r'lens\d+',k)}
for i,n in enumerate(TSTOPS): T[f't{i}']=(n,n)
for n in DISTANCES: T['d'+n.replace('.','_')]=(n.replace('.',',')+' m',n+' m') if float(n)>=.5 else (f'{100*float(n):g} cm',)*2
for n in FOCALS: T[f'f{n}']=(f'{n} mm',f'{n} mm')
CV={'focus':'g_debug_fscommand','lens':'v_profileMovement','tstop':'v_dumpFriction','focal':'r_StereoFlipEyes','shape':'v_debugSounds','flareColor':'v_rockBoats',
'flareOn':'g_tk_punish_limit','look':'g_autoteambalance','sensitivity':'bt_energy_max','flareX':'g_friendlyfireratio','flareY':'g_roundtime','streak':'bt_energy_decay','side':'bt_energy_regen','streakSize':'tracer_max_scale','softness':'bt_pitch','streakTurn':'g_timelimit',
'ghosts':'dt_time','ghostSet':'g_minplayerlimit','variation':'tracer_max_distance','ghostSize':'watch_text_render_size','ghostSharp':'pl_netSerialiseMaxSpeed','ghostBlur':'pl_netAimLerpFactor','glow':'watch_text_render_lineSpacing','halation':'tracer_min_scale',
'torch':'watch_text_render_start_pos_y','torchTint':'g_minteamlimit','torchX':'watch_text_render_start_pos_x','torchY':'watch_text_render_fxscale'}
#: Default, lowest and highest value of the sliders of the flares, from the packing code.
SLIDERS={n:(float(d),float(a),float(b)) for n,a,b,d in re.findall(r'^  (\w+) = \{ min = (-?[\d.]+), max = (-?[\d.]+), levels = \d+, default = (-?[\d.]+) \},$',PACK[PACK.index('Lens.flareSliders'):PACK.index('Lens.looks')],re.M)}
FX={'trim':'Dof_User_FocusRange','boost':'Dof_User_FocusDistance','squeeze':'Dof_MaxCoC','swirl':'FilterBlurring_Type','edge':'Dof_User_BlurAmount','distortion':'FilterSharpening_Type','chroma':'Dof_BlendSpeed','vignette':'FilterRadialBlurring_ScreenPosX','flareGain':'FilterRadialBlurring_ScreenPosY','flareLength':'FilterRadialBlurring_Radius','highlight':'FilterKillCamera_Mode'}
WINDOW_COUNT=4
WINDOW={'window_all':('wh_pl_InventoryDummy',1),'window':('g_deathCam',0),'window_on':('g_hitDeathReactions_enable',0),'window_shape':('watch_enabled',0),'window_look':('wh_ui_ShowSequenceNotice',0),'window_exposure':('g_ledgeGrabClearHeight',1,-3,3),
'window_x':('g_vaultMinHeightDiff',0,-100,100),'window_y':('g_vaultMinAnimationSpeed',0,-100,100),'window_width':('designer_warning_level_resources',50,0,100),'window_height':('g_enableFriendlyFallAndPlay',60,0,100),'window_feather':('g_showBitmapUi',80,0,100),'window_rotation':('g_ledgeGrabMovingledgeExitVelocityMult',0,-90,90),
'window_temperature':('g_hitDeathReactions_disableRagdoll',0,-100,100),'window_saturation':('g_hitDeathReactions_disable_ai',0,-100,100),'window_contrast':('g_hitDeathReactions_usePrecaching',0,-100,100),'window_tint':('g_hitDeathReactions_useLuaDefaultFunctions',0,-100,100)}
#: Rows of the colour profile: variable, default, ends of a slider. They are left over from the multiplayer of the engine.
GRADE={'grade':('g_fraglimit',0),'gradeStrength':('g_roundlimit',100,0,100),'splitTone':('g_suddendeathtime',0,-100,100)}
CV|={k:v[0] for k,v in (WINDOW|GRADE).items()}
assert len(set(CV.values()))==len(CV) and set(SLIDERS)<=set(CV)
REPLACED={'wh_photomode_CameraFoV':None,'Dof_BlurAmount':0,'Dof_FocusDistance':10,'Dof_FocusRange':50,'r_ChromaticAberration':0,'wh_ui_photomodeVignetteIntensity':0,'wh_ui_photomodeVignetteRadius':0.3}
o=[0]
def nxt(): o[0]+=1; return o[0]
L=lambda k:f'ui_lens_{k}'
def head(k): return f'<PhotomodeSettingHeading UIOrder="{nxt()}" Label="{L(k)}" />'
def pick(k,opts,d=0): return f'<PhotomodeSettingChoice UIOrder="{nxt()}" Label="{L(k)}" ParameterType="CVar" ParameterId="{CV[k]}" Default="{d}" UseDefault="true">'+''.join(f'<PhotomodeSettingChoiceElement Label="{x if x.startswith("ui_") else L(x)}" />' for x in opts)+'</PhotomodeSettingChoice>'
def slide(k,d,a,b): return f'<PhotomodeSettingValue UIOrder="{nxt()}" Label="{L(k)}" ParameterType="{"CVar" if k in CV else "PostEffect"}" ParameterId="{CV.get(k) or FX[k]}" Default="{d}" Min="{a}" Max="{b}" UseDefault="true" />'
#: What a photo begins with and returns to where that is not the lens as it is. The scenes and the meaning of the sliders do not know these values.
PHOTO={'focal':FOCALS.index(21)+1,'flareOn':0,'halation':0}
def flare(k): d,a,b=SLIDERS[k]; return slide(k,f'{PHOTO.get(k,d):g}',f'{a:g}',f'{b:g}')
ours=lambda:[head('head_lens'),pick('lens',['off']+[f'lens{i+1}' for i in range(len(LENSES))],IDS.index('arcana45')+1),pick('focal',['default']+[f'f{n}' for n in FOCALS],PHOTO['focal']),pick('tstop',[f't{i}' for i in range(len(TSTOPS))],TSTOPS.index('T2.1')),pick('focus',[f'af{i}' for i in range(9)]+['d'+n.replace('.','_') for n in DISTANCES]+['inf','face'],9+len(DISTANCES)+1),slide('trim',0,-1,1),slide('boost',100,0,200),*game('CameraRoll'),
 head('head_bokeh'),pick('shape',['by_lens','round','b5','b6','b8','star','heart']),slide('squeeze',100,0,300),slide('swirl',100,0,300),slide('edge',0,-1,1),slide('highlight',50,0,100),
 head('head_optics'),slide('distortion',100,0,200),slide('chroma',100,0,200),slide('vignette',100,0,200),flare('halation'),
 head('head_flare'),pick('flareOn',['switched_off','on'],PHOTO['flareOn']),pick('look',['by_lens']+[f'look{i}' for i in range(1,6)]),slide('flareGain',100,0,200),pick('flareColor',['by_look','blue','amber','source','red','orange','green','violet','cyan','gold']),flare('sensitivity'),flare('flareX'),flare('flareY'),
 head('head_streaks'),flare('streak'),flare('side'),slide('flareLength',100,0,200),flare('streakSize'),flare('softness'),flare('streakTurn'),
 head('head_ghosts'),flare('ghosts'),pick('ghostSet',['by_look']+[f'set{i}' for i in range(1,9)]),flare('variation'),flare('ghostSize'),flare('ghostSharp'),flare('ghostBlur'),
 head('head_glow'),flare('glow'),
 head('head_torch'),flare('torch'),pick('torchTint',['by_look','white','warm','candle','blue','cyan','green','violet','red']),flare('torchX'),flare('torchY'),
 *game('Display','Display_WhiteBalance'),*game('ScreenEffects_Grain_Amount','ScreenEffects_Grain_Scale'),
 head('head_grade'),pick('grade',['grade_none']+[f'grade_{k}' for k in GRADE_IDS]),*(slide(k,*v[1:]) for k,v in GRADE.items() if len(v)>2),
 head('head_window'),pick('window_all',['switched_off','on'],1),pick('window',[f'window{i+1}' for i in range(WINDOW_COUNT)]),pick('window_on',['switched_off','on']),pick('window_shape',['ellipse','ellipse_out','rect','rect_out','from_top','from_bottom']),pick('window_look',['look_own','look_face','look_back','look_lamp','look_sky','look_spot']),*(slide(k,*v[1:]) for k,v in WINDOW.items() if len(v)>2),
 *game('TimeOfDay','3PL_Rim_Hue'),*game('Frame','Grid'),*game('Logos','Logos_Size')]
src=place.from_game('Data/Tables.pak','Libs/Tables/Photomode/PhotomodeMenu.xml')
body=re.search(r'<PhotomodeMenus version="1">(.*)</PhotomodeMenus>',src,re.S)[1]; body=re.sub(r'<!--.*?-->','',body,flags=re.S)
ent=re.findall(r'<PhotomodeSetting(?:Heading|Value|Hidden\w+)\b[^>]*/>|<PhotomodeSettingChoice .*?</PhotomodeSettingChoice>',body,re.S)
def without_grid(e):
    """Photo mode sets the grid at every opening to the default of its row, the one of the game is on."""
    return e.replace(' Default="1"',' Default="0"',1) if 'ParameterId="wh_ui_photomodeGrid"' in e else e
assert sum(without_grid(e)!=e for e in ent)==1,'the row of the grid has changed'
ent=[without_grid(e) for e in ent]
def game(first,last=None):
    """The rows of the game from one label to another, numbered for their new place."""
    labels=[(re.search(r' Label="(.*?)"',e) or ['',''])[1] for e in ent]; a=labels.index(f'ui_photomode_{first}'); b=len(labels)-1-labels[::-1].index(f'ui_photomode_{last or first}')
    return [re.sub(r'UIOrder="\d+"',f'UIOrder="{nxt()}"',e,count=1) for e in ent[a:b+1]]
out=ours()
STILL_CAMERA=[('ui_photomode_CameraRoll','roll',-20,20),(L('zoom'),'zoom',-100,100),(L('texts'),'texts',[L('texts_on'),L('texts_off')])]
#: Kinds of the weather, the one of the game first. They are no variables of the photo menu, so only the panel and the frozen scene have the row.
WEATHERS=[L('weather_game')]+[L(f'weather_{key}') for key,_ in weather.KINDS]
#: Rows of the camera itself, for photos and scenes. They are no variables of the photo menu, so only the panel and the frozen scene have them.
RIG=[(L('cameraSpeed'),'cameraSpeed',0,100),(L('tipLight'),'tipLight',0,100)]
STILL_SCENE=(L('scene'),'scene',[L(f'state{i}') for i in range(5)])
#: What drives a row of the game in a frozen scene where its variable of photo mode does not: a parameter of the renderer (fx, start is its neutral value, also a variable set to 0 with it) or the interface (overlay).
STILL_CARRIERS={'E3DPARAM_HDR_COLORGRADING_COLOR_SATURATION.X':'fx = "Global_User_Saturation", start = 1','E3DPARAM_COLORGRADING_FILTERS_GRAIN.X':'fx = "FilterGrain_Amount", start = 0, also = "r_HDRGrainAmount"',**{f'wh_ui_photomode{k}':'overlay = true' for k in ('ScreenShotFrameAspect','Grid','LogoType','LogoPosition','LogoSize')}}
STILL_STARTS={'wh_ui_photomodeLogoSize':1}
#: Rows of the game without a way into a frozen scene: the colours of the three-point light live in the 3D engine, which scripts do not reach, so their directions would turn lights that do not shine, and the crop only cuts the file that photo mode saves.
STILL_MISSING=re.compile(r'E3DPARAM_3PL_\w+_COLOR\.[HSV]|r_3PL\w+RotZ|wh_r_ScreenShotFrameAspectCrop')
def still_rows(entries):
    """Rows of the photo menu as Lua tables for the menu of a frozen scene, with the camera and the strength behind the first group. A row of the
    game has a carrier (cvar, fx or overlay) and as its key the variable of the photo menu, with the part of a colour behind a dot."""
    keys={v:k for k,v in (CV|FX).items()}; groups=[]; hdr={}
    label=lambda x: f'label = "@{x}"'
    slider=lambda x,k,a,b,more='': f'{{ {label(x)}, key = "{k}", min = {a}, max = {b}{more} }}'
    choice=lambda x,k,opts,more='': f'{{ {label(x)}, key = "{k}", options = {{ '+', '.join(f'"@{o}"' for o in opts)+f' }}{more} }}'
    rows=[(e,dict(re.findall(r'(\w+)="([^"]*)"',e.split('>')[0]))) for e in entries]
    for _,a in rows:
        if a.get('HDRVisibility')=='OnlyInHDR': hdr[a['Label']]=a
    for e,a in rows:
        name=a.get('ParameterId')
        if name is None:
            if a['Label']: groups.append([f'{{ {label(a["Label"])} }}'])
            continue
        key,more=keys.get(name),''
        if not key and a.get('HDRVisibility')!='OnlyInHDR':
            key=name+('.'+a['ConverterParameters'] if a['ParameterType']=='EngineParameter' else '')
            if STILL_MISSING.fullmatch(key): continue
            assert key in STILL_CARRIERS or a['ParameterType']=='CVar',f'{key} has no way into a frozen scene'
            carrier=STILL_CARRIERS.get(key) or f'cvar = "{name}"'
            if key in STILL_STARTS: carrier+=f', start = {STILL_STARTS[key]}'
            if a['Label'] in hdr: h=hdr[a['Label']]; carrier+=f', range = {{ {a["Min"]}, {a["Max"]} }}, hdr = "{h["ParameterId"]}", hdrRange = {{ {h["Min"]}, {h["Max"]} }}'
            more=f', carrier = {{ {carrier} }}'
        if key: groups[-1].append(slider(a['Label'],key,a['Min'],a['Max'],more) if 'Min' in a else choice(a['Label'],key,re.findall(r'Element Label="([^"]*)"',e),more))
    time=next(g for g in groups if any('key = "e_TimeOfDay"' in row for row in g)); time.insert(2,choice(L('weather'),'weather',WEATHERS))
    groups=[g for g in groups if len(g)>1]
    groups[0][2:2]=[slider(*row) for row in RIG]
    groups[1:1]=[[f'{{ {label(L("head_still"))} }}']+[slider(*row) if len(row)>3 else choice(*row) for row in STILL_CAMERA],
     [f'{{ {label(L("head_scene"))} }}',choice(*STILL_SCENE)]]
    return '{\n\t'+',\n\t'.join(row for g in groups for row in g)+',\n}'
STILL_ROWS=still_rows([e for e in out if 'ParameterId="wh_photomode_CameraRoll"' not in e])
PANEL_ROWS=panelrows.table(out,{v:k for k,v in (CV|FX).items()},STILL_CAMERA+[STILL_SCENE],re.findall(r'key = "([^"]+)".* carrier = ',STILL_ROWS),WEATHERS,RIG)
#: The game shows one of its two rows for the contrast, so they count as one.
SHOWN=[e for e in out if 'HDRVisibility="OnlyInHDR"' not in e]; MENU_SIZE=len(SHOWN)
MENU_PLACES='{ '+', '.join(f'{key} = {i}' for i,e in enumerate(SHOWN) for key,name in (CV|FX).items() if f'ParameterId="{name}"' in e)+' }'
#: Variables that photo mode sets besides its rows, so that the light and the picture follow a change while the time stands.
STILL_HELPERS='{ '+', '.join(f'{a["ParameterId"]} = {a["Value"]}' for a in (dict(re.findall(r'(\w+)="([^"]*)"',e)) for e in ent if e.startswith('<PhotomodeSettingHidden')) if a['ParameterType']=='CVar' and a['ParameterId'] not in ('wh_c_CameraShake','wh_ui_FPS'))+' }'
def still_text(x):
    """English text of a label for the plain menu; for a row of the game it is made from the name of the label."""
    return T[x[8:]][1] if x.startswith('ui_lens_') else STOCK_CZECH[x][1] if x in STOCK_CZECH else x.removeprefix('ui_photomode_').removeprefix('ui_').replace('_',' ')
STILL_TEXTS='{ '+', '.join(f'["@{x}"] = "{still_text(x)}"' for x in dict.fromkeys(re.findall(r'"@(\w+)"',STILL_ROWS)+[L('still_keys')]))+' }'
out+=[e for e in ent if e.startswith('<PhotomodeSettingHidden')]
ids=lambda rows: [re.search(r'ParameterId=".*',e)[0] for e in rows if 'ParameterId' in e]
assert all(ids(out).count(i)==(not any(f'ParameterId="{name}"' in i for name in REPLACED)) for i in ids(ent)), 'a row of the game is missing or there twice'
out.append('<PhotomodeSettingHiddenFloat UIOrder="1010" ParameterType="PostEffect" ParameterId="Dof_CenterWeight" Value="7" />')
out.append('<PhotomodeSettingHiddenFloat UIOrder="1012" ParameterType="PostEffect" ParameterId="VisualArtifacts_Interlacing" Value="0.02" />')
out+=[f'<PhotomodeSettingHiddenFloat UIOrder="{1013+i}" ParameterType="{"PostEffect" if name.startswith("Dof_") else "CVar"}" ParameterId="{name}" Value="{value}" />' for i,(name,value) in enumerate(REPLACED.items()) if value is not None]
menu=src[:src.index('<PhotomodeMenus')]+'<PhotomodeMenus version="1">\n'+'\n'.join('\t\t'+x for x in out)+'\n\t</PhotomodeMenus>\n</database>\n'
xml.dom.minidom.parseString(menu)
#: The keys of a frozen scene stand above the fades of the game, which take every key below them and never end while the time stands.
KEYS='<profile version="0">\n\t<actionmap name="cinema_lenses_f2" priority="cheats" exclusivity="0">\n\t\t<action name="cinema_lenses_toggle" onPress="1" noModifiers="1" keyboard="f2" />\n\t</actionmap>\n\t<actionmap name="cinema_lenses_f3" priority="cheats" exclusivity="0">\n\t\t<action name="cinema_lenses_still" onPress="1" noModifiers="1" keyboard="f3" />\n\t\t<action name="cinema_lenses_compare" onPress="1" noModifiers="1" keyboard="f4" />\n\t</actionmap>\n\t<actionmap name="cinema_lenses_still_move" priority="platform_interrupt" exclusivity="1">\n\t\t<action name="cinema_lenses_toggle" onPress="1" noModifiers="1" keyboard="f2" />\n\t\t<action name="cinema_lenses_still" onPress="1" noModifiers="1" keyboard="f3" />\n\t\t<action name="cinema_lenses_compare" onPress="1" noModifiers="1" keyboard="f4" />\n\t\t<action name="cinema_lenses_still_forward" onPress="1" onRelease="1" keyboard="w" /><action name="cinema_lenses_still_back" onPress="1" onRelease="1" keyboard="s" /><action name="cinema_lenses_still_left" onPress="1" onRelease="1" keyboard="a" /><action name="cinema_lenses_still_right" onPress="1" onRelease="1" keyboard="d" /><action name="cinema_lenses_still_up" onPress="1" onRelease="1" keyboard="space" /><action name="cinema_lenses_still_down" onPress="1" onRelease="1" keyboard="c" /><action name="cinema_lenses_still_fast" onPress="1" onRelease="1" keyboard="lshift" /><action name="cinema_lenses_still_further" onPress="1" keyboard="mwheel_up" /><action name="cinema_lenses_still_nearer" onPress="1" keyboard="mwheel_down" /><action name="cinema_lenses_still_menu" onPress="1" keyboard="f1" /><action name="cinema_lenses_still_hide" onPress="1" keyboard="x" /><action name="cinema_lenses_still_leave" onPress="1" keyboard="escape" /><action name="cinema_lenses_still_reset" onPress="1" keyboard="r" /><action name="cinema_lenses_still_reset_all" onPress="1" keyboard="t" /><action name="cinema_lenses_still_previous" onPress="1" onRelease="1" keyboard="up" /><action name="cinema_lenses_still_next" onPress="1" onRelease="1" keyboard="down" /><action name="cinema_lenses_still_less" onPress="1" onRelease="1" keyboard="left" /><action name="cinema_lenses_still_more" onPress="1" onRelease="1" keyboard="right" /><action name="cinema_lenses_still_tab_back" onPress="1" keyboard="q" /><action name="cinema_lenses_still_tab_on" onPress="1" keyboard="e" /><action name="cinema_lenses_still_yaw" keyboard="maxis_x" /><action name="cinema_lenses_still_pitch" keyboard="maxis_y" />'+pad.STILL_ACTIONS+'\n\t</actionmap>\n'+pad.SCENE_MAPS+'</profile>\n'
lua=open(f'{W}/mod/lenses.lua.in').read().replace('--@PANEL@',open(f'{W}/mod/panel.lua.in').read()).replace('--@HANDS@',open(f'{W}/mod/hands.lua.in').read()).replace('--@PAD@',open(f'{W}/mod/pad.lua.in').read()).replace('--@PANEL_TABS@',PANEL_ROWS)
carr='{ '+', '.join([f'{k} = {{ cvar = "{v}" }}' for k,v in CV.items()]+[f'{k} = {{ fx = "{v}" }}' for k,v in FX.items()])+' }'
lua=lua.replace('--@WEATHER_KINDS@','{ '+', '.join(f'"{key}"' for key,_ in weather.KINDS)+' }').replace('--@VERSION@',VERSION).replace('--@STILL_ROWS@',STILL_ROWS).replace('--@STILL_TEXTS@',STILL_TEXTS).replace('--@STILL_HELPERS@',STILL_HELPERS).replace('--@MENU_PLACES@',MENU_PLACES).replace('--@MENU_SIZE@',str(MENU_SIZE)).replace('--@LENS_PACK@',PACK).replace('--@CARRIERS@',carr).replace('--@PHOTO@','{ '+', '.join(f'{k} = {v}' for k,v in PHOTO.items())+' }').replace('--@TSTOPS@','{ '+', '.join(t[1:] for t in TSTOPS)+' }').replace('--@GLASS@','{ '+', '.join(str(GLASS[i]) for i in IDS)+' }').replace('--@FOCALS@','{ '+', '.join(map(str,FOCALS))+' }').replace('--@DEFAULTS@',f'{{ lens = {IDS.index("arcana45")+1}'+', focal = 0, tstop = 3, focus = '+str(9+len(DISTANCES)+1)+', shape = 0, flareColor = 0, flareOn = 1, look = 0, '+', '.join(f'{k} = {v[0]:g}' for k,v in SLIDERS.items())+', trim = 0, edge = 0, highlight = 50, '+', '.join(f'{k} = 100' for k in FX if k not in ('trim','edge','highlight'))+''.join(f', {k} = {v[1]}' for k,v in (WINDOW|GRADE).items())+' }').replace('--@DISTANCES@','{ '+', '.join(DISTANCES)+', 200 }')
shutil.rmtree(OUT,ignore_errors=True); os.makedirs(OUT+'/Data'); os.makedirs(OUT+'/Localization')
open(OUT+'/mod.manifest','w',encoding='utf-8').write(f'''<?xml version="1.0" encoding="utf-8"?>
<kcd_mod>
	<info>
		<name>Cinema Lenses</name>
		<modid>{ID}</modid>
		<description>Anamorphic and vintage lens simulation for photo mode</description>
		<author>Mach</author>
		<version>{VERSION}</version>
		<created_on>2026-12-22</created_on>
	</info>
	<supports>
		<version>1.5*</version>
	</supports>
</kcd_mod>
''')
with zipfile.ZipFile(f'{OUT}/Data/{ID}.pak','w',zipfile.ZIP_STORED) as z:
    z.writestr('Libs/Tables/Photomode/PhotomodeMenu.xml',menu); z.writestr(f'Scripts/Mods/{ID}.lua',lua); z.writestr('Libs/Config/cinema_lenses_keys.xml',KEYS)
    for name,data in (MOVIES|VIEWS|pad.FILES|weather.GRAPH|panel.files()|hands.files()).items(): z.writestr(name,data)
    for name,data in weather.files().items(): z.writestr(name,data,zipfile.ZIP_DEFLATED,9)
open(f'{W}/mod/out/{ID}.lua','w').write(lua)
from xml.sax.saxutils import escape
def texts_of(lang):
    """The texts of the mod in one language and those of the game that the panel names better, both as (key, English, text)."""
    column=1 if lang!='Czech' else 0; states={k:v[column] for k,v in STATES.items()}; own={k:v[column] for k,v in T.items()}; stock={k:cs for k,(cs,en) in STOCK_CZECH.items()} if lang=='Czech' else {}
    if lang in languages.TRANSLATIONS: found,stock=languages.read(lang,TRANSLATED); own|={k:v for k,v in found.items() if k in T}; states|={k:v for k,v in found.items() if k in STATES}
    english=[{k:v[1] for k,v in T.items()}|state_texts({k:v[1] for k,v in STATES.items()}),STOCK_ENGLISH]
    return [(L(k),english[0][k],text) for k,text in (own|state_texts(states)).items()]+[(k,english[1][k],text) for k,text in stock.items()]
#: In the help of the editor the names of keys stand in <> and get the yellow of the menu.
yellow=lambda text: escape(re.sub('<(.*?)>',r'<font color="#F6E890">\1</font>',text))
for lang in languages.ALL:
    rows=''.join(f'<Row><Cell>{k}</Cell><Cell>{yellow(en)}</Cell><Cell>{yellow(text)}</Cell></Row>\n' for k,en,text in texts_of(lang))
    with zipfile.ZipFile(f'{OUT}/Localization/{lang}_xml.pak','w',zipfile.ZIP_STORED) as z: z.writestr(f'text_ui_menus__{ID}.xml',f'<Table>\n{rows}</Table>')
import json
json.dump(TRANSLATED,open(f'{W}/mod/out/texts.json','w'),ensure_ascii=False,indent=0)
json.dump({'ids':IDS,'names':LENSES,'tstops':TSTOPS,'focals':FOCALS,'distances':DISTANCES,'cvars':CV,'fx':FX},open(f'{W}/mod/out/menu.json','w'))
print('built',OUT,'entries',len(out))
