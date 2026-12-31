"""The full-screen code changed for the game quality: builds of the untouched folder need the one of their own gen.py."""
import importlib.util, pathlib
import gen
R = pathlib.Path(__file__).resolve().parent.parent.parent / "optics_game/gen.py"
_s = importlib.util.spec_from_file_location("gen_reference", R); old = importlib.util.module_from_spec(_s); _s.loader.exec_module(old)
new = gen.screen_code
def screen_code_of(folder): return old.screen_code if "baseline" in str(folder) else new
