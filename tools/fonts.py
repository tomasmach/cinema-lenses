"""The fonts the game draws each language with, from its own font libraries: which characters they have and how wide a text is."""
import functools,os,re,struct,sys,zipfile,zlib
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import place
PAK='Data/IPL_GameData.pak'; FONT=75; ITALIC,BOLD,WIDE=2,1,8

def tags(data):
    body=zlib.decompress(data[8:]) if data[:1]==b'C' else data[8:]; at=(5+4*(body[0]>>3)+7)//8+4
    while at<len(body):
        head,=struct.unpack_from('<H',body,at); at+=2; length=head&63
        if length==63: length,=struct.unpack_from('<I',body,at); at+=4
        yield head>>6,body[at:at+length]; at+=length

@functools.cache
def configs():
    """Font config of the game: language to its library and its map from the names in the movies to a font and whether that is bold."""
    found={}
    for language,library,inner in re.findall(r'<config language="(\w+)" fontlib="([\w.]+)">(.*?)</config>',place.from_game(PAK,'Libs/UI/fontconfig.xml'),re.S):
        found[language]=(library,{source:(target,'bold' in rest) for source,target,rest in re.findall(r'<map source="(\w+)" target="([^"]+)"([^>]*)/>',inner)})
    return found

class Font:
    def __init__(self,body):
        self.body=body; flags,size=body[2],body[4]; self.name=body[5:5+size].rstrip(b'\0').decode(); at=5+size; count,=struct.unpack_from('<H',body,at); at+=2
        codes=at+struct.unpack_from('<I' if flags&WIDE else '<H',body,at+count*(4 if flags&WIDE else 2))[0]
        self.isBold,self.isItalic=bool(flags&BOLD),bool(flags&ITALIC); after=codes+2*count+6
        self.widths=dict(zip(struct.unpack_from(f'<{count}H',body,codes),struct.unpack_from(f'<{count}h',body,after)))
    def width(self,text,size): return sum(self.widths.get(ord(c),20480) for c in text)*size/20480
    def missing(self,text): return {c for c in text if ord(c) not in self.widths}

@functools.cache
def library(name): return [Font(b) for code,b in tags(zipfile.ZipFile(f'{place.GAME}/{PAK}').read('Libs/UI/'+name)) if code==FONT]
@functools.cache
def of(language,source='DefaultFont'):
    """The font behind a name in a movie of the mod."""
    library_name,names=configs().get(language.lower(),configs()['default']); target,isBold=names[source]
    return max((f for f in library(library_name) if f.name==target and f.isBold==isBold and not f.isItalic),key=lambda f:len(f.widths))
