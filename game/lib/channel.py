"""channel.py: puts a second small mod into the test game that only opens the way for sc.lua(), so that the files of the release stay as in the zip."""
import os,sys,zipfile
sys.path.insert(0,os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/tools'); import place
O=f'{place.GAME}/Mods/zz_check'; os.makedirs(O+'/Data',exist_ok=True)
open(O+'/mod.manifest','w').write('<?xml version="1.0" encoding="utf-8"?>\n<kcd_mod>\n\t<info>\n\t\t<name>Check channel</name>\n\t\t<modid>zz_check</modid>\n\t\t<description>test</description>\n\t\t<author>test</author>\n\t\t<version>1</version>\n\t\t<created_on>2026-12-31</created_on>\n\t</info>\n\t<supports>\n\t\t<version>1.5*</version>\n\t</supports>\n</kcd_mod>\n')
hook=open(os.path.dirname(os.path.abspath(__file__))+'/hook.lua').read().replace('@COMMAND@',f'Z:{place.DATA}/run/cmd.lua')
lua='CheckChannel = {}\nfunction CheckChannel:OnGameplayStarted()\n'+hook+'\nSCOUT.out("ready")\nend\nUIAction.RegisterEventSystemListener(CheckChannel, "System", "OnGameplayStarted", "OnGameplayStarted")\n'
with zipfile.ZipFile(O+'/Data/zz_check.pak','w',zipfile.ZIP_STORED) as z: z.writestr('Scripts/Mods/zz_check.lua',lua)
