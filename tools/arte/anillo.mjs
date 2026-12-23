// Dibuja media/ring.tga (el anillo de puntaje: 32 pasos en una hoja de 8 × 4) y media/fade.tga (degradé a la derecha).
// Blancos y con transparencia: el color lo pone el addon. Uso: node tools/arte/anillo.mjs
import { writeFileSync } from 'node:fs'
import { join } from 'node:path'
const out = join(import.meta.dirname, '../../RebirthTrack/media')
function tga(file, w, h, alpha) {
  const b = Buffer.alloc(18 + w * h * 4)
  b[2] = 2; b.writeUInt16LE(w, 12); b.writeUInt16LE(h, 14); b[16] = 32; b[17] = 8 // de abajo hacia arriba
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = 18 + ((h - 1 - y) * w + x) * 4
    b[i] = b[i + 1] = b[i + 2] = 255; b[i + 3] = Math.round(255 * Math.min(1, Math.max(0, alpha(x + 0.5, y + 0.5))))
  }
  writeFileSync(join(out, file), b)
}
const S = 128, R = 58, G = 8, N = 32 // celda, radio, grosor, pasos
tga('ring.tga', S * 8, S * 4, (x, y) => {
  const n = Math.floor(y / S) * 8 + Math.floor(x / S), dx = x % S - S / 2, dy = y % S - S / 2
  const r = Math.hypot(dx, dy), edge = Math.min(1, R - r + 0.5, r - (R - G) + 0.5)
  if (edge <= 0) return 0
  const frac = (n + 1) / N
  if (frac >= 1) return edge
  let a = Math.atan2(dx, -dy); if (a < 0) a += 2 * Math.PI // desde arriba, como el reloj
  return edge * Math.min(1, Math.max(0, (frac * 2 * Math.PI - a) * r + 0.5))
})
tga('fade.tga', 64, 8, x => 1 - x / 64)
