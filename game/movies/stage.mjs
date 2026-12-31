/// Runs a movie in Ruffle inside a headless browser. Import and use open().
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import { createRequire } from 'node:module'
const HERE = path.dirname(new URL(import.meta.url).pathname), DATA = (process.env.CINEMA_LENSES_DATA || process.env.HOME + '/.local/share/cinema-lenses') + '/movies'
const { chromium } = createRequire(DATA + '/node/')('playwright-core')
const OWN = HERE + '/../out/site', TYPES = { '.js': 'text/javascript', '.wasm': 'application/wasm', '.html': 'text/html' }
const BROWSERS = process.env.HOME + '/.cache/ms-playwright', EXE = `${BROWSERS}/${fs.readdirSync(BROWSERS).filter(n => /^chromium_headless_shell-/.test(n)).sort().at(-1)}/chrome-headless-shell-linux64/chrome-headless-shell`
/// The fonts are those the game takes for the language.
export async function open(movie, events, width = 1920, height = 1080, language = 'English') {
  const own = `/fonts/${language.toLowerCase()}.gfx`, font = fs.existsSync(OWN + own) ? own : '/fonts/default.gfx'
  const page_html = `<body style="margin:0;background:#4a5a48"><div id=c style="width:${width}px;height:${height}px"></div><script>
window.RufflePlayer={config:{publicPath:'/',allowScriptAccess:true,autoplay:'on',unmuteOverlay:'hidden',splashScreen:false,scale:'exactFit',letterbox:'off',wmode:'transparent',warnOnUnsupportedContent:false,logLevel:'warn',preferredRenderer:'canvas'}};
window.events=[];for(const n of ${JSON.stringify(events)})window[n]=(...a)=>{window.events.push([n,...a])};</script><script src=/ruffle.js></script><script>
onload=()=>{window.p=RufflePlayer.newest().createPlayer();p.style.width='${width}px';p.style.height='${height}px';c.appendChild(p);p.ruffle().load({url:'/${movie}'})}</script>`
  const server = http.createServer((q, r) => { const asked = q.url.split('?')[0], f = asked === '/gfxfontlib.gfx' ? font : asked; if (f === '/') { r.setHeader('content-type', 'text/html'); return r.end(page_html) }
    const at = [OWN, DATA + '/site'].map(d => d + path.normalize(f)).find(p => fs.existsSync(p)); if (!at) { r.statusCode = 404; return r.end() } r.setHeader('content-type', TYPES[path.extname(at)] || 'application/octet-stream'); r.end(fs.readFileSync(at)) }).listen(0, '127.0.0.1')
  await new Promise(ok => server.on('listening', ok))
  const browser = await chromium.launch({ executablePath: EXE, args: ['--use-gl=swiftshader'] }), page = await browser.newPage({ viewport: { width, height } })
  const log = []; page.on('console', m => { const t = m.text(); if (!/Welcome|New Ruffle/.test(t)) log.push(t.slice(0, 300)) }); page.on('pageerror', e => log.push('page error ' + e))
  await page.goto(`http://127.0.0.1:${server.address().port}/`)
  await page.waitForFunction(() => window.p && typeof window.p.callMovie === 'function', null, { timeout: 40000 }).catch(() => log.push('the movie offers no callMovie'))
  await page.waitForTimeout(500)
  return { page, log, call: (name, ...args) => page.evaluate(([n, a]) => p.callMovie(n, a), [name, args]), read: x => page.evaluate(x => p.readMovie(x), x),
    events: () => page.evaluate(() => window.events.splice(0)), close: async () => { await browser.close(); server.close() } }
}
