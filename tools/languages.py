"""Languages of the interface of the game and the translations of the texts in buildgame.py, one file for each in mod/texts.
A file holds for every key the English text it was made from and the translation, in `same` the keys whose translation is the English word on purpose, and in `game`
better names for rows of the game that its own translation gets wrong. test/languages.py checks them; a text without a translation is shown in English."""
import json,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import place
TEXTS=place.ROOT+'/mod/texts'
#: By the names of the files of the game. Czech and English are written in buildgame.py.
ALL=['Chineses','Chineset','Czech','English','French','German','Italian','Japanese','Korean','Polish','Portuguese','Russian','Spanish','Turkish','Ukrainian','Vietnamese']
TRANSLATIONS=[lang for lang in ALL if lang not in ('Czech','English')]

def load(lang): return json.load(open(f'{TEXTS}/{lang}.json',encoding='utf-8')) if os.path.exists(f'{TEXTS}/{lang}.json') else {'texts':{},'same':[],'game':{}}
def read(lang,english):
    """Translated texts by key, without those made from another English text, and the better names for rows of the game."""
    found=load(lang); texts={k:text for k,(source,text) in found['texts'].items() if english.get(k)==source}
    if len(texts)<len(english): print(f'{lang}: {len(english)-len(texts)} texts stay in English, see test/languages.py')
    return texts,found['game']
