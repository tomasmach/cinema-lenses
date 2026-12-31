"""languages.py [LANGUAGE ...]: every text of the built mod in every language of the game: nothing missing, left in English or made from an older English text, keys, numbers
and names as in English, every character in the font of the game and every text within its place in the panel, in the lines of the editor and in the messages.
WIDE=1 also lists the texts that are narrowed."""
import collections,json,os,re,sys,zipfile
H=os.path.dirname(os.path.abspath(__file__)); L=os.path.dirname(H); OUT=L+'/mod/out/cinema_lenses'
sys.dont_write_bytecode=True; sys.path[:0]=[L+'/tools']
import fonts,languages,place
ENGLISH=json.load(open(L+'/mod/out/texts.json')); LUA=open(L+'/mod/out/cinema_lenses.lua').read()
#: Names that stay as they are, and Latin words a text in another script may hold besides them.
NAMES=['cinema_lenses','Mods','Engine','Cinema Lenses','DZO','Arcana','X-Tract','Helios','Petzval','Star Trek']
LATIN={'MOD','Esc','Shift','Ctrl','Delete','Space','zip','Teal','Orange','teal','orange','Split','tone','Bleach','bypass','Sci','fi','SF','Bokeh','bokeh','Swirly','swirly','Flares','flares','EV'}
CYRILLIC,EASTERN={'Russian','Ukrainian'},{'Chineses','Chineset','Japanese','Korean'}
#: Letters that are keys in the texts. Others stand alone as words, as the article does in English.
KEYS='QERTXHCFO'
LETTER='A-Za-zÀ-ɏḀ-ỿЀ-ӿ0-9'
#: Places of tools/panel.as and tools/movie.py. A label or a tab may be narrowed to this share of its width, more would be hard to read.
ROOM,LEFT,RIGHT,LABEL,SLIDER_LABEL,NARROWEST,TITLE,LINE=840,60,876,430,420,.84,836,1700

def rows_of(path):
    """Texts by key as the game reads them."""
    found={}
    for name in (n for n in zipfile.ZipFile(path).namelist() if re.search(r'text_ui_menus',n)):
        for k,en,text in re.findall(r'<Row><Cell>(ui_\w+)</Cell><Cell>(.*?)</Cell><Cell>(.*?)</Cell></Row>',zipfile.ZipFile(path).read(name).decode('utf8'),re.S):
            found[k]=re.sub('<.*?>','',text.replace('&lt;','<').replace('&gt;','>').replace('&quot;','"').replace('&amp;','&'))
    return found

def marks(text):
    """What a translation takes over unchanged: placeholders, numbers, function keys, letters that are keys, names of keys and of lenses."""
    keys=re.findall(rf'(?<![{LETTER}.])(?:F\d\d?|[{KEYS}])(?![{LETTER}])',re.sub(r'\{\w+\}|°',' ',text))
    return collections.Counter(re.findall(r'\{\w+\}',text)+re.findall(r'\d+',re.sub(r'F\d','',text))+keys+re.findall(r'Shift|Ctrl|Delete',text)+[n for n in NAMES for _ in range(text.count(n))]+['<>']*len(re.findall(r'<[^<>]+>',text)))

def check_words(lang):
    file=languages.load(lang); texts,same=file['texts'],set(file['same'])
    for k,en in ENGLISH.items():
        if k not in texts: yield f'{k}: no translation of "{en}"'; continue
        source,text=texts[k]
        if source!=en: yield f'{k}: made from "{source}", the English text is now "{en}"'
        if (text==en)!=(k in same): yield f'{k}: "{text}" is '+('still English, translate it or put the key into same' if text==en else 'translated, take the key out of same')
        lost,added=marks(en)-marks(text),{m:n for m,n in (marks(text)-marks(en)).items() if m not in KEYS}
        if lost or added: yield f'{k}: keys, numbers or names differ, {dict(lost)} missing, {added} too many: "{text}"'
        if text!=text.strip() or '\n' in text or not text: yield f'{k}: spaces at an end, a line break or nothing'
        bare=re.sub(r'\{\w+\}','',text)
        for n in NAMES: bare=bare.replace(n,'')
        if lang in CYRILLIC|EASTERN and k not in same:
            left=[w for w in re.findall(r'[A-Za-z]{2,}',bare) if w not in LATIN]
            if left: yield f'{k}: English words left: {left}'
        if lang not in CYRILLIC and re.search('[Ѐ-ӿ]',text) or lang not in EASTERN and re.search('[⺀-鿿가-힯]',text) or lang!='Japanese' and re.search('[぀-ヿ]',text) or lang!='Korean' and re.search('[가-힯]',text): yield f'{k}: letters of another language: "{text}"'
    for k in texts.keys()-ENGLISH.keys(): yield f'{k}: the mod has no such text any more'
    for k in same-ENGLISH.keys(): yield f'{k}: in same, but the mod has no such text'

def panel():
    """The tabs of the panel from the script: name, texts of the picker and rows as (label, options, kind, part)."""
    table=LUA[LUA.index('local TABS = {'):]; table=table[:table.index('\n}')]
    for name,tab,picker,rows in re.findall(r'\{ name = "(\w+)", label = "@(\w+)", (picker = .*? \} \}, )?rows = \{\n(.*?)\n\t\}',table+'\n\t}',re.S):
        lines=[(re.search(r'label = "@(\w+)"',r)[1],re.findall(r'@(\w+)',(re.search(r'options = \{(.*?)\}',r) or [0,''])[1]),'switch' if 'isSwitch' in r else 'choice' if 'options' in r else 'slider',re.search(r'key = "(\w+)"',r)) for r in rows.split('\n') if 'label' in r]
        yield name,tab,re.findall(r'@(\w+)',picker),lines

def check_places(lang,texts,found):
    regular,strong=fonts.of(lang),fonts.of(lang,'DefaultFontBold'); wide=lambda k,size=28,font=strong: font.width(texts[k],size)
    def narrowed(what,share,limit=NARROWEST):
        if share<limit: yield f'{what}: too long, narrowed to {share:.0%}'
        elif share<1: found.append(f'{what} {share:.0%}')
    tabs=list(panel()); assert len(tabs)==7,'the table of the panel was not understood'
    for k in ('ui_lens_panel_photo','ui_lens_panel_still'):
        if wide(k,48,regular)>TITLE: yield f'{k}: the title does not fit'
    total=sum(wide(tab,28,regular) for _,tab,_,_ in tabs); yield from narrowed('all tabs together',(ROOM-14*(len(tabs)-1))/total,.9)
    for name,_,picker,rows in tabs:
        if picker:
            room=RIGHT-LEFT-30-wide(picker[0]); need=sum(wide(k,28,regular) for k in picker[1:])+30*(len(picker)-2)
            if need>room: yield f'{name}, {picker[0]}: the parts need {need:.0f} of {room:.0f}'
        for label,options,kind,key in rows:
            limit=SLIDER_LABEL if kind=='slider' else LABEL; yield from narrowed(f'{name}, {label} "{texts[label]}"',limit/wide(label))
            if kind!='choice': continue
            shown=[(k,texts[k]) for k in options]
            if key and key[1]=='focal': shown.append(('ui_lens_by_lens',texts['ui_lens_by_lens']+' 135 mm'))
            if key and key[1]=='window': shown=[('ui_lens_window_of','4 '+texts['ui_lens_window_of']+' 4')]
            for k,text in shown:
                need=strong.width(text,28)+min(limit,wide(label))
                if need>RIGHT-LEFT-40: yield f'{name}, {label} with {k}: "{texts[label]}" and "{text}" meet, {need:.0f} of {RIGHT-LEFT-40}'
    cap=lambda s: strong.width(s,21)+22+14
    keys={'photo':[('Q / E','key_tab'),('R','key_reset'),('T','key_reset_all'),('X','key_hide'),('Esc','key_close')]}
    keys['scene']=keys['photo'][:-1]+[('F2','key_game'),('F4','key_strength'),('F3','key_end')]; keys['still']=keys['photo'][:-1]+[('F4','key_compare'),('F3','key_end')]
    for mode in list(keys): keys[mode+' windows']=keys[mode][:3]+[(texts['ui_lens_cap_mouse'],'key_drag'),('O','key_mouse')]+keys[mode][3:]
    for mode,line in keys.items():
        sizes=[cap(c)+regular.width(texts['ui_lens_'+k],25) for c,k in line]; row=lambda part: sum(part)+30*(len(part)-1)
        widest=row(sizes)
        if ROOM<widest*.8: widest=min(max(row(sizes[:i]),row(sizes[i:])) for i in range(1,len(sizes)))
        yield from narrowed(f'keys, {mode}',ROOM/widest,.8)
    buttons=[(2,'key_tab'),(1,'key_reset'),(1,'key_hold_reset_all'),(1,'key_hide')]
    for mode,last in (('photo',[(1,'key_shoot'),(1,'key_close')]),('still',[(1.5,'key_end')])):
        sizes=[42*n+10+regular.width(texts['ui_lens_'+k],25) for n,k in buttons+last]; row=lambda part: sum(part)+30*(len(part)-1)
        widest=row(sizes)
        if ROOM<widest*.8: widest=min(max(row(sizes[:i]),row(sizes[i:])) for i in range(1,len(sizes)))
        yield from narrowed(f'buttons, {mode}',ROOM/widest,.8)
    lines=[('ui_lens_edit_place',20,''),('ui_lens_edit_switch',20,''),('ui_lens_edit_all_off',28,'')]+[(k,28,'') for k in texts if re.match(r'ui_lens_(scene\d|compare\d|no_shaders|old_shaders)',k)]
    for k,size,_ in lines:
        if regular.width(texts[k],size)>LINE: yield f'{k}: {regular.width(texts[k],size):.0f} of {LINE} wide'
    state=f"{texts['ui_lens_window4']}     {texts['ui_lens_edit_exposure']} +0.0     {texts['ui_lens_edit_feather']} 100     {texts['ui_lens_edit_full']}"
    if regular.width(state,28)>LINE: yield 'the state line of the editor is too long'

def check(lang):
    game,ours=(rows_of(f'{folder}/Localization/{lang}_xml.pak') for folder in (place.GAME,OUT)); texts,narrow=game|ours,[]
    problems=list(check_words(lang)) if lang in languages.TRANSLATIONS else []
    file=languages.load(lang); written={'ui_lens_'+k:re.sub('<(.*?)>',r'\1',text) for k,(_,text) in file['texts'].items()}|file['game']
    old=[k for k,text in written.items() if k in ours and ours[k]!=text]
    if old: problems.append(f'the built mod is older than mod/texts, run tools/release_game.py: {old[:5]}')
    font=fonts.of(lang); lacking={k:font.missing(v) for k,v in ours.items()}|{k+' (bold)':fonts.of(lang,'DefaultFontBold').missing(v) for k,v in ours.items()}
    problems+=[f'{k}: the font of the game has no {"".join(sorted(c))}' for k,c in lacking.items() if c]+list(check_places(lang,texts,narrow))
    if os.environ.get('WIDE'): print(*(f'  {lang} narrowed: {n}' for n in narrow),sep='\n')
    return problems

if __name__=='__main__':
    files=sorted(n[:-8] for n in os.listdir(place.GAME+'/Localization') if n.endswith('_xml.pak')); built=sorted(n[:-8] for n in os.listdir(OUT+'/Localization')); bad=0
    if not files==built==languages.ALL: bad+=1; print('languages: the game has',files,'the mod',built)
    for lang in sys.argv[1:] or languages.ALL:
        problems=check(lang); bad+=len(problems); print(f'{lang}: {len(problems) or "no"} problems',*problems[:int(os.environ.get("MOST",40))],sep='\n  ')
    print('languages:',f'{bad} problems' if bad else 'every text is in every language and fits'); sys.exit(bad>0)
