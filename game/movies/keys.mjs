/// keys.mjs OUT LANGUAGE WIDTH HEIGHT: the key line of the panel in the three menus, tab Windows and tab Picture, and quick clicks as the game reports them
import { play } from './play.mjs'
const [, , out, language = 'Czech', W = 1920, H = 1080] = process.argv, g = await play({ language, width: +W, height: +H, quiet: true })
const tab = async name => { for (let i = 0; i < 9 && await g.lua('M.panel.tabName') !== name; i++) await g.key('e'); await g.settle(3) }
const shots = async name => { for (const t of ['windows', 'picture']) { await tab(t); await g.shot(`${out}/${name}_${t}_${language}_${H}.png`) } }
await g.run('enter'); await g.settle(4); await g.key('m'); await shots('photo'); await g.run('leave'); await g.settle(4)
await g.run('down', 'F3'); await g.settle(4); await g.run('down', 'F1'); await g.settle(20); await shots('still'); await g.run('down', 'F1'); await g.settle(20); await g.run('down', 'F3'); await g.settle(20)
await g.lua('(function() fx.Dof_User_Active = 1 fx.Dof_User_FocusDistance = 3 fx.Dof_User_FocusRange = 6 fx.Dof_User_BlurAmount = 1 player.actor.GetHeadPos = function() return { x = 9, y = 0, z = 0 } end end)()'); await g.settle(5)
await g.run('down', 'F3'); await g.settle(4); console.log('shot', await g.lua('tostring(M.still and M.still.shot)')); await g.run('down', 'F1'); await g.settle(20); await shots('scene')
console.log(g.log.filter(l => /ERROR/.test(l)).join('\n')); await g.close()
