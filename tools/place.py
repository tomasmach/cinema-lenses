"""Where things are: this checkout and the data all checkouts share (copy of the game, compilers, captures). CINEMA_LENSES_DATA moves the data."""
import os,re,zipfile
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA=os.environ.get('CINEMA_LENSES_DATA') or os.path.expanduser('~/.local/share/cinema-lenses')
GAME=f'{DATA}/game'
def from_game(pak,name):
    """A text file out of a pak of the test copy of the game."""
    return zipfile.ZipFile(f'{GAME}/{pak}').read(name).decode('utf8').replace('\r\n','\n')
