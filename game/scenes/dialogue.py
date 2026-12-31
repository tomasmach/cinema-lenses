"""a frozen dialogue with the release: focus of an earlier shot, F2, F4, menu, flight, lamp and zoom, going on, playing after it"""
from k import *
t.free(); V0=json.load(open(H+'/raw/V0.json')); begin(); key('e',.15); time.sleep(4); print('talking',talking())
def foc(): return lua("local M=CinemaLenses out('lens '..M.last.lens..' focus '..M.last.focus..' usual '..M.sceneUsual.focus)")[-1]
F('F3',1); P('b1_frozen'); F('F1',1); tab('lens'); turn('focus',3); print('shot 1 chosen',foc()); lens_to(6); print('probe',foc()); P('b2_probe'); F('F1',.7); F('F3',.6)
last=cam_(); c0=time.time()
while time.time()-c0<20:
    key('e',.06); time.sleep(.5)
    if sum(abs(a-b) for a,b in zip(cam_(),last))>.35: break
time.sleep(.6); F('F3',1); print('shot 2 opens',foc()); F('F1',1); lens_to(2); print('Arcana in shot 2',foc()); P('b3_shot2'); F('F1',.8)
for k in ('F4','F4','F4','F2','F2','F4'): F(k,.3); print(k,'state',scene()); P(f'b4_{k}_{scene()}')
F('F3',.8); P('b5_goes_on'); neutral('running'); print('left',leave_talk(),'talking',talking()); time.sleep(2); P('b6_play'); neutral('playing'); back('after the dialogue',V0); print(err())
