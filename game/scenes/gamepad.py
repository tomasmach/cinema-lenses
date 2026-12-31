"""the mod with a gamepad alone: photo mode, a dialogue, a cutscene and playing after each. Part of it: photo, talk, film, play"""
from k import *
import pad
WANTED=sys.argv[1:] or ['photo','talk','film','play']; G=pad.Pad(); tap=G.tap; bad=[]
def one(code): return lua(f'out(tostring({code}))')[-1]
def ok(right,what): print('ok ' if right else 'BAD',what,flush=True); right or bad.append(what)
def device(): return one("System.GetCVar('wh_ui_InputDevice')")
def tabname(): return one('CinemaLenses.panel.tabName')
def still(): return one('CinemaLenses.still~=nil')=='true'
def shots_saved(): d=f'{sc.DATA}/compat/pfx/drive_c/users/steamuser/Pictures/kingdomcome2'; return [os.path.join(r,f) for r,_,fs in os.walk(d) for f in fs]
def apart_(a,b): return math.dist(a,b)
def shown(): return one('CinemaLenses.panel.isOpen and CinemaLenses.panel.isShown')=='true'
def value(name): return float(one(f'CinemaLenses.{name}'))
lua("local M=CinemaLenses if not PADLOG then PADLOG={} local old=M.panel.OnPad M.panel.OnPad=function(s,e,i,ev,v) PADLOG[#PADLOG+1]=tostring(v[0])..(v[1] and '+' or '-') return old(s,e,i,ev,v) end end")
if photo(): out_()
leave_talk() or leave_talk(); t.free(); begin(); tap('l3'); V0=held(); print('device',device()); ok(device()=='2','the game sees a controller of Xbox')
if 'photo' in WANTED:
    G.set('view',1); time.sleep(.05); G.set('start',1); time.sleep(.12); G.set('start',0); G.set('view',0); time.sleep(2.5); ok(photo(),'View and Menu open photo mode'); P('g1_photo')
    tap('start',wait=1); ok(shown(),'Menu opens the settings'); P('g1_menu'); print('log',one("table.concat(PADLOG,' ')"))
    tap('rb'); ok(tabname()=='drawing','RB'); tap('lb'); ok(tabname()=='lens','LB')
    for _ in range(4): tap('down',wait=.2)
    a=value('last.tstop'); tap('right'); ok(value('last.tstop')==a+1,'the cross changes a row'); G.set('right',1); time.sleep(1); G.set('right',0); time.sleep(.3); b=value('last.tstop'); ok(b!=a+1,'held it repeats'); time.sleep(.7); ok(value('last.tstop')==b,'released it stops')
    row=one('CinemaLenses.panel.row'); G.push('movex',.8,.8); G.push('movey',-.8,.8); ok(one('CinemaLenses.panel.row')==row,'the cursor of the stick chooses nothing'); P('g1_stick')
    tap('y'); ok(value('last.tstop')==a,'Y resets the tab'); tap('rb'); tap('down'); tap('right'); tap('lb'); G.set('y',1); time.sleep(1.2); G.set('y',0); time.sleep(.4); P('g1_reset')
    tap('x',wait=1); ok(not shown(),'X hides'); P('g1_hidden'); tap('x',wait=1); ok(shown(),'X shows')
    before=set(shots_saved()); tap('a',wait=.3); P('g1_at_photo'); time.sleep(2.5); new=set(shots_saved())-before; ok(len(new)==1,f'A saves a photo {new}'); ok(shown(),'the menu is back after the photo')
    key('Down',.05); time.sleep(.4); ok(device()=='1','the keyboard is noticed'); P('g1_keyboard'); tap('up'); P('g1_pad_again')
    tap('b',wait=1); ok(photo() and not shown(),'B gives the camera'); c0=cam_(); G.push('movey',.8,.7); G.push('lookx',.6,.5); time.sleep(.3); ok(apart_(cam_(),c0)>.1,'the camera of the game flies'); P('g1_away')
    tap('start',wait=1); ok(shown(),'Menu brings it back'); tap('start',wait=1); ok(not shown(),'Menu closes it'); tap('b',wait=2.5); ok(not photo(),'B leaves photo mode'); back('after photo mode',V0)
def frozen(name):
    ok(still(),f'{name}: View freezes'); P(f'g_{name}_frozen'); a=cam_(); G.push('movex',.7,.6); time.sleep(.3); ok(apart_(cam_(),a)>.05,'the left stick flies'); a=cam_(); time.sleep(.5); ok(apart_(cam_(),a)<1e-3,'and stops')
    y=value('still.yaw'); G.push('lookx',.7,.4); time.sleep(.3); ok(value('still.yaw')<y,'the right stick turns right'); q=value('still.pitch'); G.push('looky',.7,.3); time.sleep(.3); ok(value('still.pitch')>q,'and looks up')
    z=value('still.p.z'); G.set('lt',1); time.sleep(.4); G.set('lt',0); time.sleep(.3); ok(value('still.p.z')>z,'LT rises'); f=value('last.focus'); tap('up'); ok(value('last.focus')!=f,'the cross focuses'); tap('down'); P(f'g_{name}_flown')
    tap('start',wait=1); ok(shown(),'Menu opens the menu'); row=one('CinemaLenses.panel.row'); G.push('movex',-.7,.5); ok(one('CinemaLenses.panel.row')==row,'the stick chooses no row'); tap('rb'); ok(tabname()!='lens','RB changes the tab'); P(f'g_{name}_menu'); tap('lb')
    tap('b',wait=.8); ok(still() and not shown(),'B closes only the menu')
if 'talk' in WANTED:
    begin(); key('e',.15); time.sleep(4); ok(talking(),'a dialogue runs'); ok(one('CinemaLenses.pad.isOn.talk')=='true','its buttons are on')
    for name,want_ in (('rb',3),('rb',4),('rb',2),('lb',1),('lb',0),('rb',2)): tap(name); ok(scene()==want_,f'{name} gives {scene()}'); P(f'g2_{want_}_{name}')
    tap('view',wait=1); frozen('talk'); tap('view',wait=1); ok(not still() and talking(),'View goes on and the dialogue lives'); P('g2_on'); tap('view',wait=.8); tap('b',wait=1); ok(not still() and talking(),'B goes on and skips nothing')
    for _ in range(6):
        if not talking(): break
        tap('up'); tap('a',wait=3)
    ok(not talking(),'the last answer ends the dialogue'); time.sleep(2); ok(one('CinemaLenses.pad.isOn.talk')=='false','its buttons are off'); back('after the dialogue',V0)
if 'film' in WANTED:
    SEQ='setkaniVRatbori_retinueLeave'; t.free(); lua(f"ActionMapManager.EnableActionMap('cutscene',true) Movie.PlaySequence('{SEQ}')"); time.sleep(1.5); print('film',one('CinemaLenses.pad.isOn.film')); tap('view',wait=1)
    if still(): frozen('film'); tap('view',wait=.6); ok(not still(),'the cutscene goes on')
    else: ok(False,'View freezes the cutscene')
    lua(f"Movie.StopSequence('{SEQ}') ActionMapManager.EnableActionMap('cutscene',false)"); time.sleep(2); ok('zaneprázdněná false' in t.st(),'nothing of the game has opened'); back('after the cutscene',V0)
if 'play' in WANTED:
    t.free(); tap('lb'); tap('rb'); ok(not still(),'playing takes no button'); key('F3',.1); time.sleep(1); frozen('play'); tap('rb'); P('g4_compare'); tap('view',wait=2); ok(not still(),'View ends the pause'); P('g4_play'); back('after a pause while playing',V0)
    for name in ('view','b'):
        key('F3',.1); time.sleep(1); tap(name,wait=1.5); ok(not still() and 'zaneprázdněná false' in t.st(),f'{name} ends a pause and opens nothing of the game')
    a=lua('local p=player:GetWorldPos() out(p.x) out(p.y)'); G.push('movey',.9,1); time.sleep(.5); b=lua('local p=player:GetWorldPos() out(p.x) out(p.y)'); ok(math.dist(list(map(float,a)),list(map(float,b)))>.3,'Henry walks with the stick'); P('g4_walk')
print('error',err(),'| wrong:',bad or 'nothing')
