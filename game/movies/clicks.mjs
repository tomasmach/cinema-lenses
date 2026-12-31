/// clicks.mjs: what the movie of the panel makes of clicks. The game reports the second press of a double click as a release, so a list of d and u is played as it comes
import { open } from './stage.mjs'
const p = await open('panel.swf', ['onPanel', 'onPointer'], 1920, 1080), m = p.page.mouse, wait = t => p.page.waitForTimeout(t)
await p.call('cry_onResize', 1920, 1080, 1920, 1080); let bad = 0
const start = async () => { await p.call('fc_start', 'x'); await p.call('fc_addTab', 'one'); await p.call('fc_chooseTab', 0); await p.call('fc_clearRows'); await p.call('fc_addRow', 2, 'switch'); await p.call('fc_addRow', 0, 'slider'); await p.call('fc_setRow', 0, '', 0, -1, 0); await p.call('fc_setRow', 1, '5', .5, -1, 0); await p.call('fc_chooseRow', 0) }
const at = (x, y) => [1920 - (984 - x) * .7, (62 + y) * .7]
async function play(name, list, y, wanted, gap = 60) {
  await start(); await m.move(...at(700, y)); await wait(80); await p.events()
  for (const k of list) { k === 'd' ? await m.down() : k === 'u' ? await m.up() : k === 'R' ? await m.up({ button: 'right' }) : await wait(700); await wait(gap) }
  const e = await p.events(), got = e.filter(x => x[0] === 'onPanel').map(x => x[1]).join(' ') + ' | ' + e.filter(x => x[0] === 'onPointer' && x[1] !== 'move').map(x => x[1]).join(' '), ok = got === wanted
  if (!ok) bad++; console.log(ok ? 'ok ' : 'BAD', name, ':', got, ok ? '' : ' wanted ' + wanted)
}
const SW = 146 + 27, SL = 146 + 81, many = (n, a, b) => Array(n).fill(a).join(' ') + ' | ' + Array(n).fill('down up').join(' ')
await play('one click', 'du', SW, many(1, 'step'))
await play('two clicks, every press reported', 'dudu', SW, many(2, 'step'))
await play('two quick clicks as the game reports them', 'duuu', SW, many(2, 'step'))
await play('six quick clicks as the game reports them', 'duuuduuuduuu', SW, many(6, 'step'))
await play('a release that comes twice later than a double click', 'du-u', SW, 'step | down up up')
await play('a release without a press', 'u', SW, ' | up')
await play('the slider, quick', 'duuu', SL, 'row place row place | down up down up')
console.log(bad ? bad + ' wrong' : 'all right', p.log.slice(0, 3).join(' ')); await p.close()
