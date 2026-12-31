/// pad.mjs OUT LANGUAGE WIDTH HEIGHT: the menu as a player with a gamepad sees it, with buttons of Xbox and of PlayStation, and the keyboard again
import { play } from './play.mjs'
const [, , out, language = 'Czech', W = 1920, H = 1080] = process.argv, g = await play({ language, width: +W, height: +H, quiet: true })
const tap = async (button, device) => { await g.run('pad', button, 'true', device); await g.settle(3); await g.run('pad', button, 'false', device); await g.settle(5) }
const shot = name => g.shot(`${out}/pad_${name}_${language}_${H}.png`)
await g.run('enter'); await g.settle(4); await tap('start', 2); await g.settle(5); await tap('down', 2); await shot('photo_xbox'); await tap('down', 4); await shot('photo_playstation')
for (let i = 0; i < 3; i++) await tap('rb', 4); await shot('photo_windows'); await g.key('Down'); await shot('photo_keyboard')
await tap('start', 2); await tap('b', 2); await g.settle(4)
await g.run('down', 'F3'); await g.settle(4); await tap('start', 2); await g.settle(20); await shot('still_xbox'); await tap('down', 4); await shot('still_playstation')
console.log(g.log.filter(l => /ERROR/.test(l)).join('\n') || 'no errors'); await g.close()
