"""release_game.py: builds mod/out/CinemaLenses-<version>.zip, laid out to be extracted into the folder of the game."""
import os,shutil,subprocess,sys,zipfile,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import place,sources
W=place.ROOT; S=f'{W}/shaders/out_game'
built=open(f'{S}/sources.txt').read().strip() if os.path.exists(f'{S}/sources.txt') else 'nothing'
assert built==sources.digest(),'the shaders have changed since the last build for the game, run shaders/build.sh game'
subprocess.run([sys.executable,'-I',f'{W}/tools/buildgame.py'],check=True)
M=f'{W}/mod/out/cinema_lenses'; v=re.search(r'<version>([\d.]+)</version>\s*<created',open(f'{M}/mod.manifest').read())[1]
lua=zipfile.ZipFile(f'{M}/Data/cinema_lenses.pak').read('Scripts/Mods/cinema_lenses.lua').decode()
assert '/home/' not in lua and 'loadfile' not in lua,'development loader in release'
out=f'{W}/mod/out/CinemaLenses-{v}.zip'
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for r,_,fs in os.walk(M):
        for f in fs: p=os.path.join(r,f); z.write(p,'Mods/cinema_lenses/'+os.path.relpath(p,M))
    pak=f'{W}/mod/out/cinema_lenses_shaders.pak'; shutil.copyfile(f'{S}/photomode_shaders.pak',pak)
    with zipfile.ZipFile(pak,'a',zipfile.ZIP_STORED) as p: p.writestr('cinema_lenses_version.txt',v)
    z.write(pak,'Engine/cinema_lenses_shaders.pak')
    rain=f'{W}/mod/out/cinema_lenses_rain.pak'; subprocess.run([sys.executable,f'{W}/tools/rain.py',pak,rain],check=True); z.write(rain,'Engine/cinema_lenses_rain.pak')
    for f in sorted(n for n in os.listdir(f'{W}/mod/package') if n.endswith(('.txt','.bat'))):
        b=open(f'{W}/mod/package/{f}','rb').read()
        if f.endswith('.txt'): b=b'\xef\xbb\xbf'+b.replace(b'\r\n',b'\n').replace(b'\n',b'\r\n')
        z.writestr(f,b)
print(out,os.path.getsize(out)); [print(i.file_size,i.filename) for i in zipfile.ZipFile(out).infolist()]
