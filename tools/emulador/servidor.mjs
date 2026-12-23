// Emulador visual del addon: levanta LuaJIT con el addon cargado y lo muestra en el navegador.
//   node tools/emulador/servidor.mjs [escenario.lua] [puerto]
import { spawn } from 'node:child_process'
import { createServer } from 'node:http'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { deflateSync } from 'node:zlib'
import { createInterface } from 'node:readline'

const DIR = dirname(fileURLToPath(import.meta.url))
const scen = resolve(process.argv[2] ?? join(DIR, 'escenarios/rebirth.lua'))
const port = Number(process.argv[3] ?? 8123)
const CACHE = join(DIR, '.cache'); mkdirSync(join(CACHE, 'iconos'), { recursive: true })
// Carpetas donde buscar «Interface\AddOns\<addon>\…»
const ADDONS = [resolve(DIR, '../..'), ...(process.env.EMU_ADDONS ?? '').split(':').filter(Boolean)]
// Friz Quadrata es de Blizzard y no se distribuye: se usa una fuente del sistema de ancho parecido.
const SYS = ['/System/Library/Fonts/Supplemental/Trebuchet MS.ttf', 'C:/Windows/Fonts/trebuc.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'].find(existsSync)

// ---- anchos de letra de un TTF (cmap formato 4/12 + hmtx)
function metrics(file) {
  const b = readFileSync(file); const T = {}
  for (let i = 0, n = b.readUInt16BE(4); i < n; i++) { const o = 12 + i * 16; T[b.toString('latin1', o, o + 4)] = b.readUInt32BE(o + 8) }
  const upm = b.readUInt16BE(T.head + 18); const nH = b.readUInt16BE(T.hhea + 34)
  const aw = g => b.readUInt16BE(T.hmtx + Math.min(g, nH - 1) * 4) / upm
  const out = {}; let sub = 0
  for (let i = 0, n = b.readUInt16BE(T.cmap + 2); i < n; i++) { const o = T.cmap + 4 + i * 8; const p = b.readUInt16BE(o); const e = b.readUInt16BE(o + 2); const at = T.cmap + b.readUInt32BE(o + 4); if ((p === 3 && e === 1) || (p === 0 && !sub)) if (b.readUInt16BE(at) === 4) sub = at }
  const sc = b.readUInt16BE(sub + 6) / 2
  for (let i = 0; i < sc; i++) {
    const end = b.readUInt16BE(sub + 14 + i * 2); const start = b.readUInt16BE(sub + 16 + sc * 2 + i * 2); const delta = b.readUInt16BE(sub + 16 + sc * 4 + i * 2); const ro = sub + 16 + sc * 6 + i * 2; const r = b.readUInt16BE(ro)
    for (let c = start; c <= end && c < 0xffff; c++) { let g = r ? b.readUInt16BE(ro + r + (c - start) * 2) : c; if (g || !r) g = (g + delta) & 0xffff; if (g) out[c] = +aw(g).toFixed(4) }
  }
  return out
}
const fonts = { default: SYS }
const { readdirSync } = await import('node:fs')
const walk = d => readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? (e.name === 'node_modules' || e.name.startsWith('.') ? [] : walk(join(d, e.name))) : /\.ttf$/i.test(e.name) ? [join(d, e.name)] : [])
for (const a of ADDONS) for (const f of walk(a)) fonts[f.split('/').pop().toLowerCase()] = f
writeFileSync(join(CACHE, 'metricas.lua'), 'return {\n' + Object.entries(fonts).map(([k, f]) => `[${JSON.stringify(k)}]={${Object.entries(metrics(f)).map(([c, w]) => `[${c}]=${w}`).join(',')}}`).join(',\n') + '\n}\n')

// ---- TGA (24/32 bits, con o sin RLE) → PNG
const crcT = Array.from({ length: 256 }, (_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c >>> 0 })
const crc = b => { let c = ~0; for (const x of b) c = crcT[(c ^ x) & 255] ^ (c >>> 8); return ~c >>> 0 }
const chunk = (t, d) => { const h = Buffer.alloc(8); h.writeUInt32BE(d.length); h.write(t, 4); const e = Buffer.alloc(4); e.writeUInt32BE(crc(Buffer.concat([h.subarray(4), d]))); return Buffer.concat([h, d, e]) }
function tga2png(b) {
  const type = b[2]; const w = b.readUInt16LE(12); const h = b.readUInt16LE(14); const bpp = b[16] / 8; const top = b[17] & 32
  let p = 18 + b[0]; const px = Buffer.alloc(w * h * bpp)
  if (type === 2 || type === 3) b.copy(px, 0, p, p + px.length)
  else for (let o = 0; o < px.length;) { const c = b[p++]; const n = ((c & 127) + 1) * bpp; if (c & 128) { for (let i = 0; i < n; i++) px[o + i] = b[p + i % bpp]; p += bpp } else { b.copy(px, o, p, p + n); p += n } o += n }
  const raw = Buffer.alloc(h * (w * 4 + 1))
  for (let y = 0; y < h; y++) { const sy = top ? y : h - 1 - y; for (let x = 0; x < w; x++) { const i = (sy * w + x) * bpp; const o = y * (w * 4 + 1) + 1 + x * 4; if (bpp === 1) { raw[o] = raw[o + 1] = raw[o + 2] = px[i]; raw[o + 3] = 255 } else { raw[o] = px[i + 2]; raw[o + 1] = px[i + 1]; raw[o + 2] = px[i]; raw[o + 3] = bpp === 4 ? px[i + 3] : 255 } } }
  const ih = Buffer.alloc(13); ih.writeUInt32BE(w); ih.writeUInt32BE(h, 4); ih[8] = 8; ih[9] = 6
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ih), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0))])
}

// ---- LuaJIT
let lua, queue = [], lastErr = []
function start() {
  queue = []; lastErr = []
  lua = spawn('luajit', [join(DIR, 'main.lua'), DIR, scen], { cwd: resolve(DIR, '../..'), env: process.env })
  createInterface({ input: lua.stdout }).on('line', l => queue.shift()?.(l))
  lua.stderr.on('data', d => { lastErr.push(String(d)); process.stderr.write(d) })
  const me = lua
  lua.on('exit', c => { if (me === lua) { const e = JSON.stringify({ w: 1600, h: 900, ops: [], log: ['LuaJIT terminó (' + c + ')', ...lastErr.slice(-3)] }); queue.splice(0).forEach(f => f(e)) } })
  lua.stdin.on('error', () => {})
}
const send = l => new Promise(r => { if (lua.exitCode !== null) return r(JSON.stringify({ w: 1600, h: 900, ops: [], log: lastErr.slice(-3) })); queue.push(r); lua.stdin.write(l.replace(/\n/g, '\\n') + '\n') })
start()

const mime = { png: 'image/png', jpg: 'image/jpeg', ttf: 'font/ttf', html: 'text/html; charset=utf-8' }
createServer(async (q, s) => {
  const u = new URL(q.url, 'http://x'); const reply = (c, t, b) => { s.writeHead(c, { 'content-type': t, 'cache-control': c === 200 && t.startsWith('image') ? 'max-age=3600' : 'no-store' }); s.end(b) }
  try {
    if (u.pathname === '/') return reply(200, mime.html, readFileSync(join(DIR, 'pagina.html')))
    if (u.pathname === '/fuentes') return reply(200, 'application/json', JSON.stringify(Object.keys(fonts)))
    if (u.pathname.startsWith('/fuente/')) { const f = fonts[decodeURIComponent(u.pathname.slice(8))]; return f ? reply(200, mime.ttf, readFileSync(f)) : reply(404, 'text/plain', '') }
    if (u.pathname === '/recargar') { lua.kill(); start(); return reply(200, 'text/plain', 'ok') }
    if (q.method === 'POST') {
      const body = []; for await (const c of q) body.push(c); const data = Buffer.concat(body)
      // Solo desde esta misma página: /cmd ejecuta Lua en el emulador.
      if (q.headers.origin && new URL(q.headers.origin).host !== q.headers.host) return reply(403, 'text/plain', '')
      if (u.pathname === '/cmd') { let out; for (const l of String(data).split('\n').filter(Boolean)) out = await send(l); return reply(200, 'application/json', out) }
      if (u.pathname === '/captura') { const n = (u.searchParams.get('n') ?? 'captura').replace(/[^\w.-]/g, '_'); const d = process.env.EMU_CAPTURAS ?? join(CACHE, 'capturas'); mkdirSync(d, { recursive: true }); writeFileSync(join(d, n + '.png'), Buffer.from(String(data).split(',')[1], 'base64')); return reply(200, 'text/plain', join(d, n + '.png')) }
    }
    if (u.pathname === '/tex') {
      const t = u.searchParams.get('t').replace(/\\/g, '/').replace(/\/+/g, '/')
      const m = t.match(/^Interface\/AddOns\/(.+)$/i)
      if (m && !m[1].includes('..')) for (const a of ADDONS) for (const e of ['', '.tga', '.png']) { const f = join(a, m[1] + e); if (existsSync(f) && /\.(tga|png)$/i.test(f)) { const b = readFileSync(f); return reply(200, mime.png, /tga$/i.test(f) ? tga2png(b) : b) } }
      const ic = t.match(/^Interface\/Icons\/([\w-]+)$/i)
      if (ic) { // íconos del juego: se bajan una vez de la CDN pública de Wowhead y quedan en .cache
        const n = ic[1].toLowerCase(); const f = join(CACHE, 'iconos', n + '.jpg')
        if (!existsSync(f)) { const r = await fetch(`https://wow.zamimg.com/images/wow/icons/large/${n}.jpg`); if (!r.ok) return reply(404, 'text/plain', ''); writeFileSync(f, Buffer.from(await r.arrayBuffer())) }
        return reply(200, mime.jpg, readFileSync(f))
      }
      return reply(404, 'text/plain', '')
    }
    reply(404, 'text/plain', '')
  } catch (e) { reply(500, 'text/plain', String(e)) }
}).listen(port, '127.0.0.1', () => console.log(`Emulador: http://localhost:${port}  ·  ${scen}`))
