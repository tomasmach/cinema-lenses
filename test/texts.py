import re,zipfile,sys,os
from xml.sax.saxutils import unescape
H=os.path.dirname(os.path.abspath(__file__)); L=os.path.dirname(H); out=L+'/mod/out/cinema_lenses'
sys.dont_write_bytecode=True; sys.path[:0]=[L+'/tools']
open(H+'/menu.xml','wb').write(zipfile.ZipFile(out+'/Data/cinema_lenses.pak').read('Libs/Tables/Photomode/PhotomodeMenu.xml'))
open(H+'/keys.xml','wb').write(zipfile.ZipFile(out+'/Data/cinema_lenses.pak').read('Libs/Config/cinema_lenses_keys.xml'))
open(H+'/pad.xml','wb').write(zipfile.ZipFile(out+'/Data/cinema_lenses.pak').read('Libs/UI/UIActions/CinemaLensesPad.xml'))
open(H+'/profile.xml','w').write(__import__('place').from_game('Data/IPL_GameData.pak','Libs/Config/defaultProfile.xml'))
import hands,languages,panel,place; open(H+'/game_menu.xml','w').write(place.from_game('Data/IPL_GameData.pak','Libs/UI/UIElements/Menu.xml')); open(H+'/panel.xml','w').write(panel.XML); open(H+'/hands.xml','w').write(hands.XML)
used=set(re.findall(r'@(ui_\w+)',open(L+'/mod/out/cinema_lenses.lua').read()))|set(re.findall(r'Label="(ui_\w+)"',open(H+'/menu.xml').read()))
for lang in languages.ALL:
    texts={}
    for pak in (f'{place.GAME}/Localization/{lang}_xml.pak',f'{out}/Localization/{lang}_xml.pak'):
        z=zipfile.ZipFile(pak)
        for n in z.namelist():
            if 'text_ui' in n:
                for k,v in re.findall(r'<Row><Cell>(ui_\w+)</Cell><Cell>.*?</Cell><Cell>(.*?)</Cell>',z.read(n).decode('utf8','replace'),re.S): texts[k]=unescape(v)
    print(lang,'missing',sorted(k for k in used if k not in texts and not k.endswith(('_','_scene','_compare','_window'))),repr(texts.get('ui_lens_key_reset_all')),repr(texts.get('ui_lens_key_reset')))
    open(f'{H}/{lang}.lua','w').write('return {\n'+''.join(f'\t["@{k}"] = [==[{v}]==],\n' for k,v in texts.items() if k in used or k.startswith('ui_lens'))+'}\n')
