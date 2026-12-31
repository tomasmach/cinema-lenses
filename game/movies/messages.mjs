/// messages.mjs OUT LANGUAGE WIDTH HEIGHT: the two lines of help and the state line of the window editor, and the longest messages of the keys, as pictures and with their widths. The lines have room for 1796
import { open } from './stage.mjs'; import fs from 'node:fs'
const [, , out, language = 'Czech', W = 1920, H = 1080] = process.argv, HERE = new URL('.', import.meta.url).pathname
const texts = Object.fromEntries([...fs.readFileSync(`${HERE}../../test/${language}.lua`, 'utf8').matchAll(/\["@ui_lens_(\w+)"\] = \[==\[(.*)\]==\]/g)].map(m => [m[1], m[2]]))
const longest = [...Object.keys(texts).filter(k => /^(scene\d|compare\d)/.test(k)).sort((a, b) => texts[b].length - texts[a].length).slice(0, 2), 'no_shaders', 'old_shaders']
const message = await open('message.swf', [], +W, +H, language); await message.call('cry_onResize', +W, +H, +W, +H); let bad = 0
const tell = (what, width) => { if (width > 1796) bad++; console.log(width > 1796 ? 'BAD' : 'ok ', language, what, Math.round(width)) }
for (const k of longest) { await message.call('fc_setText', texts[k]); await message.page.waitForTimeout(150); tell(k, +await message.read('_root.line.textWidth')); await message.page.screenshot({ path: `${out}/message_${k}_${language}_${H}.png` }) }
await message.close()
const editor = await open('windows.swf', [], +W, +H, language); await editor.call('cry_onResize', +W, +H, +W, +H)
const state = `${texts.window4}     ${texts.edit_exposure} +0.5     ${texts.edit_feather} 80     ${texts.edit_full}`
await editor.call('fc_setLines', state, texts.edit_place, texts.edit_switch); await editor.page.waitForTimeout(150)
for (const n of ['first', 'second', 'third']) tell('editor ' + n, +await editor.read(`_root.${n}.textWidth`))
await editor.page.screenshot({ path: `${out}/editor_${language}_${H}.png` }); await editor.close(); process.exitCode = bad ? 1 : 0
