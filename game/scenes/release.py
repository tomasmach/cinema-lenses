"""the installed release without the test channel (rig.sh install ZIP --clean): only keys and pictures"""
import time,os
from sc import key,ev,mouse,shot
P=lambda n: shot(f'out/raw/{n}.png')
P('r_play'); key('F1',.2); time.sleep(3); P('r_photo'); key('m',.1); time.sleep(1.5)
for _ in range(4): key('Right',.05); time.sleep(.3)
time.sleep(1); P('r_probe'); key('m',.1); time.sleep(1); key('Escape',.1); time.sleep(2); key('F3',.1); time.sleep(1.2); key('F1',.1); time.sleep(1.2); P('r_still'); key('F1',.1); time.sleep(.6); key('F3',.1); time.sleep(1.2); P('r_after')
