"""photo mode with the release: first opening, probe and back, keys; the page of the game when the panel is broken; then playing"""
from k import *
if not photo(): t.free()
V0=held(); json.dump(V0,open(H+'/raw/V0.json','w')); into(); time.sleep(.6); P('a1_first'); menu_on(); print([r[:4] for r in table()]); P('a1_menu')
lens_to(6); time.sleep(.6); P('a2_probe'); lens_to(2); time.sleep(.4); print('back to Arcana 45',[r[:4] for r in table()][:7]); P('a3_back'); F('F2',.4); F('F4',.4); print('F2 F4',info())
lens_to(6); menu_off(); mo=lambda: lua("out(System.GetCVar('i_mouse_sensitivity'))")[-1]; print('camera',mo()); lua("CinemaLenses.panel.isBroken=true"); key('m',.1); time.sleep(1.2); P('a4_page'); print('page of the game, mouse',mo(),lua("out(tostring(CinemaLenses.panel.hasPage))")[-1]); key('m',.1); time.sleep(.8); print('page closed, mouse',mo()); lua("CinemaLenses.panel.isBroken=false")
menu_on(); key('t',.06); time.sleep(.7); print('T',[r[:4] for r in table()][:7]); menu_off(); out_(); time.sleep(1.5); P('a5_play'); back('after photo mode',V0); print(err())
