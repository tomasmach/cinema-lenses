/// tabs.mjs OUT LANGUAGE WIDTH HEIGHT: every tab of the panel in photo mode and in a picture frozen by F3, as pictures
import { play } from './play.mjs'
const [, , out, language = 'Czech', W = 1920, H = 1080] = process.argv, g = await play({ language, width: +W, height: +H, quiet: true })
const all = async name => { for (let i = 0; i < 7; i++) { await g.settle(3); await g.shot(`${out}/${name}_${i + 1}_${await g.lua('M.panel.tabName')}_${language}_${H}.png`); await g.key('e') } }
await g.run('enter'); await g.settle(4); await g.key('m'); await all('photo'); await g.run('leave'); await g.settle(4)
await g.run('down', 'F3'); await g.settle(4); await g.run('down', 'F1'); await g.settle(20); await all('still')
console.log(g.log.filter(l => /ERROR/.test(l)).join('\n') || 'no errors'); await g.close()
