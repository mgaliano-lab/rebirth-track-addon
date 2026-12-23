-- Rebirth Track · Escenas de la guía de jefes
-- Arma el dibujo animado de una fase a partir de lo que pasa en cada uno de sus tres pasos («cono», «separarse»,
-- «charcos»…), para no escribir a mano los recorridos de cada pelea. Devuelve los mismos objetos que usa
-- Bosses.lua: { tex, x, y, w, h, color, move, show, size } sobre un plano de 706 × 280.
local _, ns = ...
ns = ns or {}
local BX, BY = 353, 128
local COL = { fire = { 1, .42, .24 }, shadow = { .71, .55, .91 }, ice = { .5, .8, 1 }, nature = { .5, .85, .35 }, arcane = { .85, .5, 1 }, gold = { .95, .76, .31 }, blood = { .9, .25, .25 }, water = { .25, .5, .95 }, stone = { .72, .62, .5 }, light = { .9, .95, 1 } }

-- Diez jugadores alcanzan para mostrar la idea: dos tanques, tres cuerpo a cuerpo y cinco a distancia.
local BASE = {
  { "WARRIOR", "T", 353, 48 }, { "DRUID", "T", 276, 58 },
  { "ROGUE", "D", 296, 172 }, { "WARRIOR", "D", 353, 192 }, { "ROGUE", "D", 410, 172 },
  { "PRIEST", "S", 206, 140 }, { "MAGE", "D", 236, 212 }, { "HUNTER", "D", 470, 212 }, { "SHAMAN", "S", 500, 140 }, { "WARLOCK", "D", 353, 240 },
}
local WIDE = { [2] = { 226, 52 }, [3] = { 264, 152 }, [4] = { 353, 202 }, [5] = { 442, 152 }, [6] = { 130, 116 }, [7] = { 168, 214 }, [8] = { 538, 214 }, [9] = { 576, 116 }, [10] = { 353, 252 } }
local EDGE = { { 6, 104, 96 }, { 8, 600, 206 }, { 7, 116, 214 }, { 9, 602, 92 }, { 10, 270, 254 }, { 5, 470, 40 }, { 3, 190, 46 } }

local function tm(n, f) return (n - 1 + f) * 100 / 3 end
-- Visible solo entre a y z (partes del paso n).
local function during(n, a, z, o)
  local s, e = tm(n, a), tm(n, z)
  return { { 0, 0 }, { s, 0 }, { math.min(s + 2, e), o or .9 }, { math.max(e - 2, s + 2), o or .9 }, { math.min(100, e), 0 }, { 100, 0 } }
end
local function grow(n, a, z) return { { 0, .05 }, { tm(n, a), .05 }, { tm(n, z), 1 }, { 100, 1 } } end

local S = {}
S.__index = S
function S:add(o) self.objs[#self.objs + 1] = o; return o end
-- El jugador i va a (x, y) durante el paso n y vuelve a su lugar.
function S:go(i, n, x, y, a, b, c)
  local p, k = self.people[i], nil
  if not p or p.busy == n then return end
  p.busy = n
  k = p.move
  local dx, dy = x - p.x, y - p.y
  k[#k + 1] = { tm(n, a or .12), 0, 0 }; k[#k + 1] = { tm(n, b or .4), dx, dy }; k[#k + 1] = { tm(n, c or .86), dx, dy }; k[#k + 1] = { tm(n, .99), 0, 0 }
end
function S:ring(n, x, y, w, color, a, z) return self:add({ tex = "aro", x = x, y = y, w = w, h = w, color = color, show = during(n, a, z), top = true }) end
function S:halo(n, i, color, a, z)
  local p = self.people[i]
  if p then self:add({ tex = "halo", x = p.x, y = p.y, w = 38, h = 38, color = color, move = p.move, show = during(n, a, z, 1), top = true }) end
end
function S:puddle(n, x, y, color, a, w) self:add({ tex = "charco", x = x, y = y, w = w or 58, h = (w or 58) * .72, color = color, show = during(n, a, 1, .8) }) end

local M = {}
-- Golpe de frente: solo el tanque adelante.
function M.cone(s, n, a) s:add({ tex = "cono-n", x = s.bx, y = s.by - 60, w = 150, h = 84, color = COL[a.color or "fire"], show = during(n, .3, .75, .7) }) end
-- Relevo de tanques.
function M.swap(s, n, a)
  if a.cone ~= false then s:add({ tex = "cono-n", x = s.bx, y = s.by - 60, w = 150, h = 84, color = COL[a.color or "blood"], show = during(n, .1, .38, .7) }) end
  local t, o = s.people[1], s.people[2]
  s:go(1, n, o.x, o.y, .42, .6); s:go(2, n, t.x, t.y, .42, .6)
  s:halo(n, 2, COL.gold, .4, .95)
end
-- Todos separados.
function M.spread(s, n, a)
  for i, p in pairs(WIDE) do s:go(i, n, p[1], p[2]) end
  for k, i in ipairs({ 6, 8, 4 }) do s:ring(n, WIDE[i][1], WIDE[i][2], 66, COL[a.color or "stone"], .42 + k * .08, .72 + k * .05) end
end
-- Los marcados se van al borde; ahí explota o deja un charco.
function M.marked(s, n, a)
  for k = 1, a.who and #a.who or a.n or 3 do
    local e = a.who and a.who[k] or EDGE[k]
    s:go(e[1], n, e[2], e[3], .18, .5, .8); s:halo(n, e[1], COL[a.color or "gold"], .08, .68)
    if a.puddle then s:puddle(n, e[2], e[3], COL[a.color or "gold"], .68) else s:ring(n, e[2], e[3], 84, COL[a.color or "gold"], .64, .82) end
  end
end
-- Disipar rápido a los señalados, en su lugar.
function M.dispel(s, n, a)
  for k, i in ipairs({ 7, 5, 9, 10, 3, 8, 6 }) do if k <= (a.n or 4) then s:halo(n, i, COL[a.color or "nature"], .1, .4 + k * .07) end end
end
-- Esbirros que entran por los costados. to: «ot» (los junta el segundo tanque), «boss» (hay que frenarlos antes).
function M.adds(s, n, a)
  for k = 1, a.n or 6 do
    local left = k % 2 == 1
    if a.side then left = a.side == "left" end
    local x, y = left and 84 or 622, 76 + (k * 37) % 130
    local tx, ty = (s.ox or 276) - 28 + (k * 17) % 56, 82 + (k * 11) % 24
    if a.to == "boss" then tx, ty = s.bx + (x - s.bx) * .36, s.by + (y - s.by) * .6 end
    s:add({ tex = "bicho", x = x, y = y, w = a.w or 18, h = a.w or 18, color = COL[a.color or "nature"], top = true,
      move = { { 0, 0, 0 }, { tm(n, .12), 0, 0 }, { tm(n, .55), tx - x, ty - y }, { 100, tx - x, ty - y } }, show = during(n, .06, .7 + (k % 4) * .07, 1) })
  end
  if a.to == "boss" then for _, i in ipairs({ 6, 7 }) do s:halo(n, i, COL.gold, .4, .85) end end
end
-- Charcos bajo los pies: la banda se corre junta.
function M.pools(s, n, a)
  for _, p in ipairs({ { 206, 146 }, { 240, 214 }, { 300, 182 }, { 353, 236 } }) do s:puddle(n, p[1], p[2], COL[a.color or "nature"], .22) end
  for i, p in pairs({ [3] = { 410, 196 }, [4] = { 446, 172 }, [5] = { 456, 128 }, [6] = { 506, 104 }, [7] = { 500, 176 }, [8] = { 546, 200 }, [9] = { 560, 134 }, [10] = { 476, 222 } }) do s:go(i, n, p[1], p[2], .2, .46) end
end
-- Daño a toda la banda: onda que sale del jefe.
function M.wave(s, n, a)
  for k = 0, (a.n or 1) - 1 do
    local f = .15 + k * .22
    s:add({ tex = "aro", x = s.bx, y = s.by, w = 520, h = 520, color = COL[a.color or "shadow"], size = grow(n, f, f + .4), show = during(n, f, f + .42, .6) })
  end
  for _, i in ipairs({ 6, 9 }) do s:halo(n, i, COL.light, .3, .9) end
end
-- Zona de peligro alrededor del jefe: todos afuera.
function M.away(s, n, a)
  s:add({ tex = "aro", x = s.bx, y = s.by, w = 250, h = 250, color = COL[a.color or "ice"], show = during(n, .1, .84, .75) })
  for i, p in pairs({ [2] = { 170, 64 }, [3] = { 176, 168 }, [4] = { 214, 236 }, [5] = { 530, 168 }, [6] = { 118, 116 }, [7] = { 130, 206 }, [8] = { 578, 208 }, [9] = { 590, 116 }, [10] = { 492, 236 } }) do s:go(i, n, p[1], p[2], .12, .44) end
end
-- Uno corre en círculos con el enemigo detrás.
function M.kite(s, n, a)
  local i, turn = a.who or 8, function(k) local r = math.rad(30 + k * 40); return s.bx + 196 * math.cos(r), 142 + 98 * math.sin(r) end
  local p, prey = s.people[i], {}
  if p.busy == n then return end
  p.busy = n
  local x0, y0 = turn(1)
  local mob = { { 0, 0, 0 } }
  for k = 0, 7 do
    local x, y = turn(k + 1)
    p.move[#p.move + 1] = { tm(n, .1 + k * .1), x - p.x, y - p.y }
    x, y = turn(k)
    mob[#mob + 1] = { tm(n, .1 + k * .1), x - x0, y - y0 }
  end
  p.move[#p.move + 1] = { tm(n, .99), 0, 0 }
  s:add({ tex = "jefe", x = x0, y = y0, w = 40, h = 40, color = COL[a.color or "blood"], move = mob, show = during(n, .06, .92, 1), text = a.text, top = true })
  s:halo(n, i, COL.gold, .06, .92)
end
-- Franja que cruza la sala: despejarla.
function M.lane(s, n, a)
  s:add({ fill = true, x = 353, y = 206, w = 560, h = 64, color = COL[a.color or "nature"], show = during(n, .3, .8, .5) })
  for i, p in pairs({ [3] = { 262, 130 }, [4] = { 310, 58 }, [5] = { 444, 130 }, [6] = { 150, 110 }, [7] = { 196, 92 }, [8] = { 510, 92 }, [9] = { 556, 110 }, [10] = { 420, 62 } }) do s:go(i, n, p[1], p[2], .08, .32) end
end
-- El golpe se reparte: todos adentro.
function M.soak(s, n, a)
  s:add({ tex = "cono-n", x = s.bx, y = s.by - 60, w = 330, h = 100, color = COL[a.color or "fire"], show = during(n, .35, .8, .6) })
  for i, p in pairs({ [2] = { 236, 34 }, [3] = { 318, 72 }, [4] = { 284, 64 }, [5] = { 388, 72 }, [6] = { 274, 32 }, [7] = { 312, 32 }, [8] = { 470, 34 }, [9] = { 432, 32 }, [10] = { 394, 32 } }) do s:go(i, n, p[1], p[2], .08, .34) end
end
-- El suelo se prende debajo del jefe: el tanque lo corre.
function M.drag(s, n, a)
  s:puddle(n, s.bx, s.by, COL[a.color or "fire"], .2, 96)
  s.pull = s.pull or { { 0, 0, 0 } }
  local k = s.pull
  k[#k + 1] = { tm(n, .24), 0, 0 }; k[#k + 1] = { tm(n, .5), 96, 0 }; k[#k + 1] = { tm(n, .86), 96, 0 }; k[#k + 1] = { tm(n, .99), 0, 0 }
  for i, p in ipairs(s.people) do if i <= 5 then s:go(i, n, p.x + 96, p.y, .24, .5) end end
end
-- La zona aparece debajo de alguien: ese sale, el resto sigue.
function M.leave(s, n, a)
  for _, i in ipairs(a.who or { 7 }) do
    local p = s.people[i]
    s:puddle(n, p.x, p.y, COL[a.color or "fire"], .16, 64)
    s:go(i, n, p.x + (p.x < 353 and -66 or 66), p.y - (i == 5 and 0 or 16), .24, .46); s:halo(n, i, COL.gold, .1, .5)
  end
end
-- Disparo en abanico hacia uno: los que están en el medio se corren al costado.
function M.shot(s, n, a)
  s:add({ tex = "cono", x = s.bx, y = s.by + 84, w = 130, h = 116, color = COL[a.color or "fire"], show = during(n, .24, .8, .65) })
  s:go(10, n, 262, 250, .1, .36); s:go(4, n, 262, 188, .1, .36); s:go(5, n, 430, 160, .1, .36); s:go(3, n, 276, 156, .1, .36); s:halo(n, 10, COL.gold, .04, .5)
end
-- Sale hacia donde mira y vuelve: el tanque deja libre esa línea.
function M.boomerang(s, n, a)
  s:add({ tex = "aro", x = s.bx, y = s.by - 30, w = 54, h = 54, color = COL[a.color or "nature"], top = true, show = during(n, .2, .9, 1),
    move = { { 0, 0, 0 }, { tm(n, .22), 0, 0 }, { tm(n, .55), 0, -66 }, { tm(n, .88), 0, 0 }, { 100, 0, 0 } } })
  s:go(1, n, 440, 66, .06, .26)
end
-- Momento de pegar (o de curar) con todo.
function M.burn(s, n, a)
  s:add({ tex = "aro", x = s.bx, y = s.by, w = 150, h = 150, color = COL[a.color or "gold"], show = { { 0, 0 }, { tm(n, .1), 0 }, { tm(n, .25), .9 }, { tm(n, .4), .3 }, { tm(n, .55), .9 }, { tm(n, .7), .3 }, { tm(n, .85), .9 }, { tm(n, .97), 0 }, { 100, 0 } } })
  for _, i in ipairs(a.who or { 3, 4, 5, 7, 8, 10 }) do s:halo(n, i, COL[a.color or "gold"], .15, .92) end
end
-- Orbe que va al tanque; los que se cruzan le sacan fuerza.
function M.orb(s, n, a)
  local x, y = 612, 214
  local function on(f) return x + (353 - x) * f, y + (48 - y) * f end
  for k, i in ipairs({ 8, 9, 5, 10 }) do local px, py = on(.18 + k * .15); s:go(i, n, px, py, .04, .26) end
  s:add({ tex = "aro", x = x, y = y, w = 62, h = 62, color = COL[a.color or "arcane"], top = true, move = { { 0, 0, 0 }, { tm(n, .28), 0, 0 }, { tm(n, .84), 353 - x, 48 - y }, { 100, 353 - x, 48 - y } },
    size = { { 0, 1 }, { tm(n, .35), 1 }, { tm(n, .8), .4 }, { 100, .4 } }, show = during(n, .08, .86, 1) })
end
-- Hechizo que hay que cortar.
function M.kick(s, n, a)
  s:add({ tex = "aro", x = s.bx, y = s.by, w = 130, h = 130, color = COL[a.color or "shadow"], size = grow(n, .12, .5), show = during(n, .12, .54, .9), top = true })
  for _, i in ipairs(a.who or { 3, 5 }) do s:halo(n, i, COL.gold, .34, .7) end
end
-- Tótems u objetos a romper, en orden: el primero cae.
function M.objects(s, n, a)
  local spots = { { 180, 74 }, { 526, 74 }, { 160, 200 }, { 548, 200 } }
  for k = 1, #a - 1 do -- a[1] es el nombre de la escena
    local o, p = a[k + 1], spots[k]
    s:add({ tex = o.tex or "totem", x = p[1], y = p[2], w = o.w or 20, h = o.h or 32, text = o.text, color = o.color and COL[o.color], show = during(n, .05, k == 1 and not a.avoid and .72 or .98, 1) })
    if o.ring then s:ring(n, p[1], p[2], 92, COL[o.ring], .1, a.avoid and .95 or .7) end
  end
  if a.avoid then s:go(6, n, 262, 128); return end
  for i, d in pairs({ [3] = { 26, 30 }, [4] = { 44, 4 }, [5] = { 36, -24 }, [7] = { -28, 44 }, [10] = { 20, 60 } }) do s:go(i, n, spots[1][1] + d[1], spots[1][2] + d[2], .12, .4, .76) end
end
-- Jugador atrapado: hay que romper lo que lo encierra.
function M.trapped(s, n, a)
  for k, i in ipairs({ 7, 9, 10, 6, 8 }) do if k <= (a.n or 1) then
    local p = s.people[i]
    s:add({ tex = "aro", x = p.x, y = p.y, w = 48, h = 48, color = COL[a.color or "water"], show = during(n, .08, .7, 1), top = true, text = k == 1 and a.text or nil })
  end end
  s:go(3, n, 256, 188); s:go(4, n, 268, 218)
end
-- Atraído hacia el jefe: frenarlo antes de que llegue.
function M.charm(s, n, a)
  for k, i in ipairs({ 9, 6 }) do
    local p, m = s.people[i], s.mobs[k] or s.mobs[1]
    s:go(i, n, p.x + (m[2] - p.x) * .6, p.y + (m[3] - p.y) * .6, .1, .6, .66); s:halo(n, i, COL.arcane, .06, .66)
  end
end
-- Lo atrae a todos hacia el centro: correr hacia afuera.
function M.pull(s, n, a)
  s:add({ tex = "aro", x = s.bx, y = s.by, w = 300, h = 300, color = COL[a.color or "shadow"], size = { { 0, 1 }, { tm(n, .1), 1 }, { tm(n, .8), .3 }, { 100, .3 } }, show = during(n, .1, .85, .8) })
  for i, p in pairs(WIDE) do s:go(i, n, p[1], p[2]) end
end
-- Viento que empuja hacia un costado.
function M.wind(s, n, a)
  for k = 1, 5 do s:add({ fill = true, x = 90, y = 40 + k * 38, w = 90, h = 3, color = COL.ice, move = { { 0, 0, 0 }, { tm(n, .1), 0, 0 }, { tm(n, .8), 480, 0 }, { 100, 480, 0 } }, show = during(n, .1 + k * .02, .8, .7) }) end
  for i, p in ipairs(s.people) do if i > 2 then s:go(i, n, p.x - 46, p.y, .1, .3, .5) end end
end
-- Correr a una zona segura (agua, reparo).
function M.safe(s, n, a)
  s:add({ tex = "charco", x = 596, y = 150, w = 120, h = 104, color = COL[a.color or "water"], show = during(n, 0, 1, .7), text = a.text })
  s:go(9, n, 590, 128, .14, .42); s:go(8, n, 604, 168, .14, .42); s:go(5, n, 570, 154, .14, .46)
  for _, i in ipairs({ 9, 8, 5 }) do s:halo(n, i, COL.nature, .06, .5) end
end
-- El tanque lleva al jefe contra algo (pared, columna, borde). Solo marca el lugar.
function M.wall(s, n, a) s:add({ fill = true, x = 353, y = 20, w = 190, h = 7, color = COL[a.color or "stone"], show = during(n, 0, 1, 1) }); s:halo(n, 1, COL.gold, .2, .9) end
-- Solo golpea al tanque.
function M.tank(s, n, a) local t = s.people[1]; s:ring(n, t.x, t.y, 60, COL[a.color or "blood"], .3, .5); s:ring(n, t.x, t.y, 60, COL[a.color or "blood"], .6, .8); s:halo(n, 6, COL.light, .25, .9) end

-- opts: color del jefe; tanks = 1 si alcanza con uno; bosses = varios a la vez ({ nombre, x, y, color, tamaño });
-- mt, ot, at y roles corren de lugar o cambian de papel a los jugadores.
-- steps: tres pasos; cada uno es una lista de { "escena", opciones… }.
function ns.bossScene(opts, steps)
  local s = setmetatable({ objs = {}, people = {}, bx = BX, by = BY }, S)
  for i, b in ipairs(BASE) do
    local x, y = b[3], b[4]
    if opts.at and opts.at[i] then x, y = opts.at[i][1], opts.at[i][2] end
    if i == 1 and opts.mt then x, y = opts.mt[1], opts.mt[2] end
    if i == 2 and opts.ot then x, y = opts.ot[1], opts.ot[2]; s.ox = x end
    s.people[i] = { cls = b[1], rol = opts.roles and opts.roles[i] or i == 2 and opts.tanks == 1 and "D" or b[2], x = x, y = y, tank = i == 1 or nil, move = { { 0, 0, 0 } } }
  end
  s.mobs = opts.bosses or { { nil, BX, BY, opts.color } }
  local mobs = {}
  for _, b in ipairs(s.mobs) do
    local small = (b[5] or 88) < 70 -- en los chicos el nombre va debajo
    mobs[#mobs + 1] = { tex = "jefe", x = b[2], y = b[3], w = b[5] or 88, h = b[5] or 88, color = type(b[4]) == "string" and COL[b[4]] or b[4] or COL.shadow, name = not small and b[1] or nil, text = small and b[1] or nil }
  end
  if opts.bosses then s.bx, s.by = opts.bosses[1][2], opts.bosses[1][3] end
  for n, list in ipairs(steps) do for _, m in ipairs(list) do M[m[1]](s, n, m) end end
  if s.pull then s.pull[#s.pull + 1] = { 100, 0, 0 }; mobs[1].move = s.pull end
  -- El piso primero, después el jefe, los jugadores y lo que va por encima.
  local out = {}
  for _, o in ipairs(s.objs) do if not o.top then out[#out + 1] = o end end
  for _, o in ipairs(mobs) do out[#out + 1] = o end
  for _, p in ipairs(s.people) do p.busy = nil; p.move[#p.move + 1] = { 100, 0, 0 }; out[#out + 1] = p end
  for _, o in ipairs(s.objs) do if o.top then out[#out + 1] = o end end
  return out
end
ns._bossScenes = M
