"""a cutscene of the game: recorded from playing into it, five states running and frozen, off, on, playing after"""
from k import *
SEQ='setkaniVRatbori_retinueLeave'
if photo(): menu_off(); out_()
leave_talk(); t.free(); want(2); time.sleep(2); V0=held(); P('film_before')
def act(): lua(f"Movie.PlaySequence('{SEQ}')"); time.sleep(5); lua(f"Movie.StopSequence('{SEQ}')")
film_('film_rec',7.5,act); time.sleep(1.5)
for s in (2,3,4,1,0):
    want(s); lua(f"Movie.PlaySequence('{SEQ}')"); time.sleep(2); a=P(f'film_{s}'); v=shotview(); F('F3',.8); b=P(f'film_{s}_f3'); F('F3',.25); c=P(f'film_{s}_on'); print(s,v,'run to F3',apart(a,b),'F3 to run',apart(b,c),flush=True); lua(f"Movie.StopSequence('{SEQ}')"); time.sleep(1.3)
want(2); time.sleep(2); P('film_after'); back('after the cutscenes',V0); print(err())
