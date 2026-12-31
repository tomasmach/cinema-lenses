"""is everything of the mod really drawn after an installation: install TAG. Photo mode beside Katerina: no lens, a lens, the same with full vignette, a window, a profile."""
from k import *
tag=sys.argv[1]; log=open(sc.LOG,errors='replace').read()
print('paks',[m for m in re.findall(r"Pak '(engine\\[^']+)' is opened",log) if any(w in m.lower() for w in ('ipl','lens','rain'))],'warning',re.findall(r'\[CinemaLenses\] @ui\S+',log))
begin(); into(); time.sleep(.6); menu_on(); key('t',.06); time.sleep(.8); a=lambda n: P(f'i_{tag}_{n}')
lens_to(0); menu_off(); none=a('0_none'); menu_on(); lens_to(2); menu_off(); lens=a('1_arcana'); print('lens against none',apart(none,lens),'detail at the sides',edges(none),edges(lens))
lua("CinemaLenses.last.vignette=200 System.SetPostProcessFxParam('FilterRadialBlurring_ScreenPosX',200)"); time.sleep(.8); dark=a('2_vignette'); print('vignette',apart(lens,dark))
lua("CinemaLenses.last.vignette=100 System.SetPostProcessFxParam('FilterRadialBlurring_ScreenPosX',100)"); time.sleep(.6); before=a('3_before'); win(1,exposure=3,x=0,y=0); time.sleep(.6); lit=a('4_window'); print('window',apart(before,lit)); clear()
menu_on(); key('t',.06); time.sleep(.7); menu_off(); out_(); time.sleep(1); print(state(),err())
