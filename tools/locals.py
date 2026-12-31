"""locals.py SCRIPT: how many local variables of the main chunk live at once, limit 200, found by adding more at its beginning until the compiler refuses."""
import subprocess,sys,tempfile,os
s=open(sys.argv[1],encoding='utf8').read(); f=tempfile.NamedTemporaryFile('w',suffix='.lua',delete=False,encoding='utf8'); f.close(); free=0
for n in range(1,201):
    open(f.name,'w',encoding='utf8').write('local '+', '.join(f'free_{i}' for i in range(n))+'\n'+s)
    if subprocess.run(['luac5.1','-p',f.name],capture_output=True).returncode: break
    free=n
os.unlink(f.name); print('locals of the main chunk',200-free,'free',free)
