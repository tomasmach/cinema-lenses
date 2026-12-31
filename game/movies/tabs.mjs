/// tabs.mjs OUT LANGUAGE WIDTH HEIGHT [PHOTO]: every tab of the panel with every part of it, in photo mode and in a picture frozen by F3, as pictures. PHOTO is a picture behind the panel
import { play } from './play.mjs'
const [, , out, language = 'Czech', W = 1920, H = 1080, photo = null] = process.argv, g = await play({ language, width: +W, height: +H, photo, quiet: true })
const parts = '(function() for _, row in ipairs(M.panel.rows) do if row.isPicker then return #row.options end end return 1 end)()'
const all = async name => { for (let i = 0; i < 7; i++) { await g.settle(3); const tab = await g.lua('M.panel.tabName'), count = +await g.lua(parts)
  for (let p = 0; p < count; p++) { if (p) { await g.lua(`(function() M.panel.part.${tab} = ${p} M.panel.Fill() return 1 end)()`); await g.settle(2) } await g.shot(`${out}/${name}_${i + 1}_${tab}${count > 1 ? '_' + (p + 1) : ''}_${language}_${H}.png`) }
  if (count > 1) await g.lua(`(function() M.panel.part.${tab} = 0 return 1 end)()`); await g.key('e') } }
await g.run('enter'); await g.settle(4); await g.key('m'); await all('photo'); await g.run('leave'); await g.settle(4)
await g.run('down', 'F3'); await g.settle(4); await g.run('down', 'F1'); await g.settle(20); await all('still')
console.log(g.log.filter(l => /ERROR/.test(l)).join('\n') || 'no errors'); await g.close()
