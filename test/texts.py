import re,zipfile,sys,os
W=sys.argv[1]; H=W+'/lab_rel20/test'; out=W+'/lab_rel20/mod_game/out/cinema_lenses'
sys.dont_write_bytecode=True; sys.path[:0]=[W+'/lab_rel20/tools',W+'/lab_rel20/tools']
open(H+'/menu.xml','wb').write(zipfile.ZipFile(out+'/Data/cinema_lenses.pak').read('Libs/Tables/Photomode/PhotomodeMenu.xml'))
import panel; open(H+'/panel.xml','w').write(panel.XML)
used=set(re.findall(r'@(ui_\w+)',open(W+'/lab_rel20/mod_game/out/cinema_lenses.lua').read()))|set(re.findall(r'Label="(ui_\w+)"',open(H+'/menu.xml').read()))
for lang in ('Czech','English','German'):
    texts={}
    for pak in (f'{W}/run/game/Localization/{lang}_xml.pak',f'{out}/Localization/{lang}_xml.pak'):
        z=zipfile.ZipFile(pak)
        for n in z.namelist():
            if 'text_ui' in n:
                for k,v in re.findall(r'<Row><Cell>(ui_\w+)</Cell><Cell>.*?</Cell><Cell>(.*?)</Cell>',z.read(n).decode('utf8','replace'),re.S): texts[k]=v
    print(lang,'missing',sorted(k for k in used if k not in texts and not k.endswith('_')),repr(texts.get('ui_lens_key_reset_all')),repr(texts.get('ui_lens_key_reset')))
    open(f'{H}/{lang}.lua','w').write('return {\n'+''.join(f'\t["@{k}"] = [==[{v}]==],\n' for k,v in texts.items() if k in used or k.startswith('ui_lens'))+'}\n')
