"""package.py: the zip of the present version has the files a player reads in both languages, as they are in mod/package, and they open well in Windows and begin with that version."""
import os,re,sys,zipfile
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); version=re.search(r"VERSION='([\d.]+)'",open(f'{ROOT}/tools/buildgame.py',encoding='utf8').read())[1]
z=zipfile.ZipFile(f'{ROOT}/mod/out/CinemaLenses-{version}.zip'); names=set(z.namelist())
TEXTS={'CinemaLenses-README.txt':'en','CinemaLenses-CHANGELOG.txt':'en','CinemaLenses-NAVOD.txt':'cs','CinemaLenses-ZMENY.txt':'cs'}
def versions(name): return re.findall(r'^(\d+\.\d+\.\d+)\r$',z.read(name).decode('utf-8-sig'),re.M)
wrong=[]
for name,language in TEXTS.items():
    if name not in names: wrong.append(f'{name} is missing'); continue
    raw=z.read(name); text=raw.decode('utf-8-sig')
    if not raw.startswith(b'\xef\xbb\xbf') or re.search(rb'(?<!\r)\n',raw): wrong.append(f'{name} is not UTF-8 with a mark and Windows line ends')
    if text.replace('\r\n','\n')!=open(f'{ROOT}/mod/package/{name}',encoding='utf8').read(): wrong.append(f'{name} is older than mod/package, run tools/release_game.py')
    if re.search('[–—]',text): wrong.append(f'{name} has a long dash')
    if language=='en' and re.search('[ěščřžýáíéůúťďň]',text,re.I): wrong.append(f'{name} has Czech text')
    if language=='cs' and not re.search('[ěščřž]',text): wrong.append(f'{name} has no Czech text')
if not wrong:
    en,cs=versions('CinemaLenses-CHANGELOG.txt'),versions('CinemaLenses-ZMENY.txt')
    if en!=cs: wrong.append(f'the changelogs differ: {sorted(set(en)^set(cs))}')
    if en[:1]!=[version]: wrong.append(f'the changelog begins with {en[:1]}, the mod is {version}')
print('\n'.join(wrong) or f'package {version}: {len(TEXTS)} texts, {len(en)} versions in both languages'); sys.exit(bool(wrong))
