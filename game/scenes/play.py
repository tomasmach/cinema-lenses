"""while playing: every key and its message, off with menus, leaving in the middle of things"""
from k import *
if photo(): menu_off(); out_()
leave_talk(); begin(); want(2); V0=held(); P('p0')
for i,k in enumerate(('F2','F2','F2','F4','F4','F4','F4')): key(k,.08); time.sleep(.25); P(f'p1_{i}_{k}')
want(0); F('Escape',1.5); P('p2_menu_off'); F('Escape',1.5); F('i',2); P('p2_inv_off'); F('Escape',1.8); want(2); back('after the menus',V0)
# leaving in the middle: photo mode with a held window, W held, F3 with the menu open and a held slider
into(); menu_on(); lens_to(6); tab('windows'); turn('window_on',1); q=g(); to(q['x'],q['y']); button(1); glide(q['x']-80,q['y'],6,.02); key('Escape',.1); time.sleep(.6); key('Escape',.1); time.sleep(.3); button(0); time.sleep(1.5); print('photo',photo(),opened()); out_(); time.sleep(1.5); P('p3_after'); back('photo mode left with a held window and the probe',V0)
F('F3',1); F('F1',1); lens_to(6); ev('Right',1); time.sleep(.3); key('F3',.1); time.sleep(.3); P('p4_at_once'); ev('Right',0); time.sleep(1.2); P('p4_after'); back('F3 with a held row',V0)
F('F3',.8); ev('w',1); time.sleep(.6); key('F3',.1); time.sleep(.5); ev('w',0); time.sleep(1); back('F3 with W held',V0)
def act():
    for _ in range(4): time.sleep(1); key('F3',.1); time.sleep(.5); key('F3',.1)
film_('p5_f3',8,act); F('F3',1); F('F1',1); key('t',.06); time.sleep(.6); F('F1',.6); F('F3',1); into(); menu_on(); key('t',.06); time.sleep(.7); menu_off(); out_(); time.sleep(1); back('end',V0); print(err())
