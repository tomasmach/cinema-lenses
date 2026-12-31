/// The built mod on the model of the game, with its movies in Ruffle. play(language, width, height) gives the keys, the mouse and pictures.
import { open } from './stage.mjs'; import { spawn } from 'node:child_process'; import readline from 'node:readline'; import fs from 'node:fs'
const HERE = new URL('.', import.meta.url).pathname, REL = HERE + '../../test/'
export async function play({ language = 'Czech', width = 1920, height = 1080, hdr = '', photo = null, quiet = false } = {}) {
  const panel = await open('panel.swf', ['onPanel', 'onPointer'], width, height, language), hands = await open('hands.swf', [], width, height, language), menu = await open('menu.swf', ['onInteractiveValue', 'onInteractiveChoice', 'onBasicButton', 'onPlayAudio', 'onGamaButtonFocus', 'getButtonId', 'onStopAudio', 'onSetVolumeAudio'], 640, 360, language)
  if (photo) await panel.page.evaluate(b => { document.body.style.background = `url(data:image/png;base64,${b}) center/cover` }, fs.readFileSync(photo).toString('base64'))
  await panel.call('cry_onResize', width, height, width, height)
  const lua = spawn('luajit', [REL + 'host.lua', REL, language, hdr]), lines = readline.createInterface({ input: lua.stdout })[Symbol.asyncIterator](), log = []
  lua.stderr.on('data', d => { console.log('LUA', String(d)); log.push('ERROR ' + d) })
  let value, shown = false
  const cover = async on => { shown = on; await panel.page.evaluate(on => { c.style.visibility = on ? 'visible' : 'hidden' }, on) }
  await cover(false)
  async function run(...words) {
    lua.stdin.write(words.join('\t') + '\n')
    for (;;) { const { value: line, done } = await lines.next(); if (done) throw new Error('the script has ended'); const m = JSON.parse(line)
      if (m.kind === 'done') return value; if (m.kind === 'log') { log.push(m.name); if (!quiet || /ERROR/.test(m.name)) console.log('   ', m.name) } if (m.kind === 'value') value = m.args[0]
      if (m.kind === 'show') { await cover(m.args[0]); lua.stdin.write('ok\n') }
      if (m.kind === 'panel' || m.kind === 'menu' || m.kind === 'hands') { const r = await (m.kind === 'panel' ? panel : m.kind === 'hands' ? hands : menu).call(m.name, ...m.args); lua.stdin.write((r === undefined || r === null ? 'undefined' : r) + '\n') } }
  }
  const settle = async (n = 1) => { for (let i = 0; i < n; i++) { for (const [name, ...a] of await panel.events()) if (shown) await run('event', 'CinemaLensesPanel', name === 'onPointer' ? 'OnPointer' : 'OnPanel', ...a); for (const [name, ...a] of await menu.events()) if (/Interactive/.test(name)) await run('event', 'Menu', name[0].toUpperCase() + name.slice(1), ...a); await run('frame', 1) } }
  const key = async (k, n = 1) => { for (let i = 0; i < n; i++) { await run('down', k); await settle(2); await run('up', k); await settle(6); if (/^[a-z]$/.test(k)) await run('frame', 40) } }
  const hold = async (k, frames) => { await run('down', k); await settle(frames); await run('up', k); await settle(2) }
  const mouse = panel.page.mouse, at = (x, y) => { const s = Math.max(1, width / height / (16 / 9)), t = Math.min(1, width / height / (16 / 9)); const z = 0.7; return [(1920 - (984 - x) * z / s) * width / 1920, (62 + y) * z * t * height / 1080] }
  const move = async (x, y) => { await mouse.move(...at(x, y)); await panel.page.waitForTimeout(40); await settle(2) }
  return { run, settle, key, hold, move, panel, hands, mouse, log, lua: c => run('lua', c),
    press: async () => { await mouse.down(); await panel.page.waitForTimeout(40); await settle(2) }, release: async () => { await mouse.up(); await panel.page.waitForTimeout(40); await settle(2) }, wheel: async d => { await mouse.wheel(0, d); await panel.page.waitForTimeout(60); await settle(2) },
    shot: async p => { await panel.page.waitForTimeout(120); await panel.page.screenshot({ path: p }) }, isShown: () => shown, close: async () => { lua.stdin.end(); await panel.close(); await menu.close(); await hands.close() } }
}
