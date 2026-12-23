-- Rebirth Track · Guía de jefes
-- Cada pelea vista desde arriba, animada y narrada paso a paso, con lo que hace cada rol. Los textos y las
-- animaciones son de Rebirth Knights; los enlaces de abajo llevan a guías de terceros.
-- Una pelea = fases; una fase = tres pasos (título, lo que se narra) y los objetos del dibujo con sus
-- recorridos: { tiempo 0–100, x, y, opacidad } sobre un plano de 706 × 280.
-- Onyxia está dibujada acá; las demás salen de BossGuides.lua, armadas con las escenas de BossScenes.lua.
local _, ns = ...
ns = ns or {}
local U, C

local TEXTS = {
  es = {
    title = "Guía de jefes", pause = "Pausa", play = "Seguir", again = "Repetir paso", tank = "Tanque", heal = "Sanador", dps = "DPS",
    note = "Nota de esta noche", show = "Mostrar a la banda", showTip = "Le abre esta fase a todos los que tengan el addon. Solo líder y ayudantes, fuera de combate.", shown = "la banda está viendo esta fase.",
    voice = "Narrar cada paso", noVoice = "Sin voz disponible", change = "Cambiar voz", quiet = "En combate se calla sola.", off = "Voz apagada",
    src = "Animación y texto: Rebirth Knights. Los enlaces a wowfguides.com y wowtbc.gg son de terceros.", video = "Video 3D narrado", loot = "Botín, wowtbc.gg", guild = "Botín, guild",
    none = "Todavía no hay guía de este jefe.", noneSub = "Podés dejarle una nota a la banda o mirar qué suelta.", drops = "Qué suelta", writeNote = "Escribir la nota",
    srcNone = "De este jefe tenemos el botín, copiado de wowtbc.gg el %s.", totem = "Tótem de tremor", checked = "Animación y texto: Rebirth Knights. Mecánicas según %s, al 22-12-2026. Enlaces a sitios de terceros.", both = "method.gg y mmonerds.com", by = "Lo pone %s.",
  },
  en = {
    title = "Boss guides", pause = "Pause", play = "Resume", again = "Repeat step", tank = "Tank", heal = "Healer", dps = "DPS",
    note = "Tonight's note", show = "Show to the raid", showTip = "Opens this phase for everyone running the addon. Leader and assistants only, out of combat.", shown = "the raid is now looking at this phase.",
    voice = "Read each step aloud", noVoice = "No voice available", change = "Change voice", quiet = "It goes silent in combat.", off = "Voice off",
    src = "Animation and text: Rebirth Knights. The wowfguides.com and wowtbc.gg links are third-party sites.", video = "Narrated 3D video", loot = "Loot, wowtbc.gg", guild = "Loot, guild",
    none = "There is no guide for this boss yet.", noneSub = "You can leave the raid a note or see what it drops.", drops = "What it drops", writeNote = "Write the note",
    srcNone = "For this boss we have the loot, copied from wowtbc.gg on %s.", totem = "Tremor Totem", checked = "Animation and text: Rebirth Knights. Mechanics per %s, as of 2026-12-22. Links go to third-party sites.", both = "method.gg and mmonerds.com", by = "%s drops it.",
  },
}
local function lang() return ns.lang and ns.lang() or "es" end
local function T(k) return (TEXTS[lang()] or TEXTS.es)[k] or TEXTS.es[k] or k end

-- ── Recorridos ───────────────────────────────────────────────────────────────────────────
-- Aparece en a, se va en z.
local function fade(a, z, o) return { { 0, 0 }, { a, 0 }, { a + 3, o or .85 }, { z, o or .85 }, { math.min(100, z + 3), 0 }, { 100, 0 } } end
-- Valores de una pista en el momento p (interpola entre los dos puntos vecinos).
local function at(track, p)
  local a = track[1]
  for i = 2, #track do
    local b = track[i]
    if p <= b[1] then
      local k = b[1] > a[1] and (p - a[1]) / (b[1] - a[1]) or 1
      local function mix(n) if a[n] == nil then return nil end; return a[n] + ((b[n] or a[n]) - a[n]) * k end
      return mix(2), mix(3), mix(4)
    end
    a = b
  end
  return a[2], a[3], a[4]
end

local FIRE, PURPLE = { 1, .42, .24 }, { .71, .55, .91 }
-- Objetos: tex (dibujo), x, y, w, h, color, move (corrimiento), show (opacidad), size (agranda); cls/rol = un jugador.
local function phase1()
  local o = {
    { tex = "cono-n", x = 353, y = 39, w = 166, h = 54, color = FIRE, show = fade(38, 58, .7) },
    { tex = "cono", x = 353, y = 223, w = 182, h = 90, color = FIRE, show = fade(70, 92, .7) },
    { tex = "dragon", x = 353, y = 128, w = 164, h = 164, move = { { 0, 0, 46 }, { 6, 0, 46 }, { 24, 0, 0 }, { 100, 0, 0 } } },
    { cls = "WARRIOR", rol = "T", x = 353, y = 38, tank = true, move = { { 0, 0, 50 }, { 6, 0, 50 }, { 22, 0, 0 }, { 100, 0, 0 } } },
  }
  for i, p in ipairs({ { "ROGUE", "D", 268, 120 }, { "WARRIOR", "D", 262, 150 }, { "ROGUE", "D", 440, 120 }, { "WARRIOR", "D", 446, 150 }, { "PRIEST", "S", 180, 110 },
    { "MAGE", "D", 160, 140 }, { "HUNTER", "D", 186, 170 }, { "DRUID", "S", 526, 110 }, { "WARLOCK", "D", 546, 140 }, { "SHAMAN", "S", 520, 170 } }) do
    local dx, dy = (353 - p[3]) * .55, 240 - p[4] + (i % 3) * 8
    o[#o + 1] = { cls = p[1], rol = p[2], x = p[3], y = p[4], move = { { 0, dx, dy }, { 14, dx, dy }, { 31, 0, 0 }, { 100, 0, 0 } } }
  end
  return o
end
local function phase2()
  local o = {
    { fill = true, x = 353, y = 140, w = 586, h = 84, color = FIRE, show = fade(12, 27, .6) },
    { tex = "punto", x = 66, y = 64, w = 38, h = 38, color = { .1, .08, .07 } }, { tex = "punto", x = 642, y = 216, w = 38, h = 38, color = { .1, .08, .07 } },
    { tex = "dragon-e", x = 118, y = 140, w = 148, h = 148, move = { { 0, 0, 0 }, { 20, 0, 0 }, { 31, 470, 0 }, { 94, 470, 0 }, { 100, 0, 0 } } },
  }
  for _, p in ipairs({ { "WARRIOR", "T", 240, 62 }, { "PRIEST", "S", 300, 52 }, { "MAGE", "D", 360, 60 }, { "HUNTER", "D", 420, 50 }, { "ROGUE", "D", 210, 224 },
    { "DRUID", "S", 290, 232 }, { "WARLOCK", "D", 350, 222 }, { "SHAMAN", "S", 410, 234 }, { "WARRIOR", "T", 470, 222 } }) do
    local dy = 140 - p[4]
    o[#o + 1] = { cls = p[1], rol = p[2], x = p[3], y = p[4], move = { { 0, 0, dy }, { 6, 0, dy }, { 12, 0, 0 }, { 94, 0, 0 }, { 100, 0, dy } } }
  end
  for i = 0, 9 do
    local x, y, a, z = 70, 66, 226 + i % 3 * 12, 80 + i * 5
    if i > 4 then x, y, a, z = 640, 214, 462 + i % 3 * 12, 196 + i % 5 * 5 end
    local s = 35 + i % 5
    o[#o + 1] = { tex = "cria", x = x, y = y, w = 15, h = 15, top = true, move = { { 0, 0, 0, 0 }, { s, 0, 0, 0 }, { s + 2, 0, 0, 1 }, { 54, a - x, z - y, 1 }, { 62, a - x, z - y, 1 }, { 65, a - x, z - y, 0 }, { 100, 0, 0, 0 } } }
  end
  for _, b in ipairs({ { 360, 60, 70 }, { 350, 222, 79 }, { 300, 52, 87 } }) do
    o[#o + 1] = { tex = "aro", x = b[1], y = b[2], w = 62, h = 62, color = FIRE, top = true, show = fade(b[3], b[3] + 6, 1) }
  end
  return o
end
local function phase3()
  local o = {
    { tex = "grietas", x = 360, y = 150, w = 440, h = 128, color = { 1, .48, .24 }, show = { { 0, 0 }, { 36, 0 }, { 40, .35 }, { 48, .35 }, { 50, .95 }, { 60, .95 }, { 64, 0 }, { 100, 0 } } },
    { tex = "aro", x = 353, y = 140, w = 272, h = 272, color = PURPLE, size = { { 0, .1 }, { 6, .1 }, { 16, .95 }, { 20, 1 }, { 100, 1 } }, show = { { 0, 0 }, { 6, .9 }, { 16, .9 }, { 20, 0 }, { 100, 0 } } },
    { tex = "dragon", x = 353, y = 128, w = 164, h = 164 },
    { cls = "WARRIOR", rol = "T", x = 353, y = 38, tank = true },
    { tex = "halo", x = 353, y = 38, w = 42, h = 42, color = { .95, .76, .31 }, top = true, show = fade(68, 95, 1) },
    { tex = "totem", x = 224, y = 210, w = 20, h = 32, text = "totem" },
  }
  for _, p in ipairs({ { "ROGUE", "D", 262, 118, -44, 10 }, { "WARRIOR", "D", 256, 148, -40, 34 }, { "ROGUE", "D", 446, 118, 46, -6 }, { "WARRIOR", "D", 450, 148, 38, 36 }, { "PRIEST", "S", 176, 116, -46, 20 },
    { "MAGE", "D", 160, 150, 20, 46 }, { "HUNTER", "D", 190, 182, -30, 28 }, { "DRUID", "S", 530, 116, 40, 18 }, { "WARLOCK", "D", 548, 150, -10, 48 } }) do
    local far = p[3] < 200 or p[3] > 500
    local e, a, z = (p[3] < 353 and 1 or -1) * (far and 40 or 20), p[5], p[6]
    o[#o + 1] = { cls = p[1], rol = p[2], x = p[3], y = p[4],
      move = { { 0, 0, 0 }, { 12, 0, 0 }, { 16, a, z }, { 21, a * .5, z * 1.2 }, { 30, 0, 0 }, { 40, 0, 0 }, { 47, e, 6 }, { 62, e, 6 }, { 68, 0, 0 }, { 100, 0, 0 } } }
  end
  return o
end

local FIGHTS = {
  { key = "onyxia", inst = "onyxia-s-lair", en = "Onyxia", video = "https://wowfguides.com/onyxias-lair/", scene = "cueva", phases = {
    { draw = phase1(), es = { "Fase 1 · del 100 al 65 %",
        { "Al muro norte", "El tanque la lleva al muro norte. La banda espera y después entra por los costados." }, { "Aliento", "El aliento sale por delante: ahí solo va el tanque." }, { "Cola", "La cola tira hacia las crías: nadie se para detrás." },
        tank = "De espaldas al muro, así el aletazo no te empuja. No la gires.", heal = "A los costados, a distancia. El daño fuerte va al tanque.", dps = "Pegá desde los costados. Cuidá la amenaza antes del 65 %." },
      en = { "Phase 1 · 100 to 65%",
        { "To the north wall", "The tank takes her to the north wall. The raid waits, then moves in from the sides." }, { "Breath", "The breath goes out in front: only the tank stands there." }, { "Tail", "The tail knocks you into the whelps: nobody stands behind." },
        tank = "Back against the wall so the wing buffet doesn't push you. Don't turn her.", heal = "Stay on the sides, at range. The heavy damage goes to the tank.", dps = "Hit from the sides. Watch your threat before 65%." } },
    { draw = phase2(), es = { "Fase 2 · del 65 al 40 %",
        { "Aliento profundo", "Aliento profundo: sale en línea recta por donde mira. Salí de esa franja." }, { "Crías", "Salen crías de las dos cuevas: los tanques las juntan y se matan en área." }, { "Bolas de fuego", "Bolas de fuego: separate para que el golpe no le pegue a otro." },
        tank = "Uno por cueva: juntá las crías y llevalas al centro de tu lado.", heal = "Separados entre los dos grupos. Curá a quien recibe la bola.", dps = "A distancia, al jefe en el aire. Cuerpo a cuerpo, a las crías." },
      en = { "Phase 2 · 65 to 40%",
        { "Deep Breath", "Deep Breath goes straight where she is facing. Get out of that lane." }, { "Whelps", "Whelps come out of both caves: tanks gather them and they die to area damage." }, { "Fireballs", "Fireballs: spread out so the splash doesn't hit anyone else." },
        tank = "One per cave: gather the whelps and bring them to the middle of your side.", heal = "Split between both groups. Heal whoever takes the fireball.", dps = "Ranged on the boss in the air. Melee on the whelps." } },
    { draw = phase3(), shaman = true, es = { "Fase 3 · del 40 % al final",
        { "Rugido", "Ruge y asusta a todos: el tótem de tremor corta el miedo." }, { "Grietas", "Después del rugido las grietas avisan y estallan: salí de encima." }, { "Amenaza", "Frená el daño hasta que el tanque la vuelva a tener." },
        tank = "Volvé al muro norte y agarrala apenas aterriza. Pedile al sacerdote la protección contra el miedo.", heal = "Tótem de tremor listo antes del 40 %.", dps = "Mirá el piso después de cada rugido. Volvé a pegar cuando el tanque la tenga." },
      en = { "Phase 3 · 40% to the end",
        { "Roar", "She roars and fears everyone: the Tremor Totem breaks the fear." }, { "Cracks", "After the roar the cracks glow and then erupt: get off them." }, { "Threat", "Hold your damage until the tank has her again." },
        tank = "Go back to the north wall and grab her as soon as she lands. Ask a priest for fear protection.", heal = "Tremor Totem ready before 40%.", dps = "Watch the floor after every roar. Hit again once the tank has her." } },
  } },
}
for _, f in ipairs(ns.bossGuides or {}) do FIGHTS[#FIGHTS + 1] = f end
local function fightOf(inst, boss) for _, f in ipairs(FIGHTS) do if f.inst == inst and f.en == boss then return f end end end

-- ── Quién es quién en la banda ───────────────────────────────────────────────────────────
local function raidName(test)
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  for i = 1, n do
    local u = (IsInRaid and IsInRaid()) and ("raid" .. i) or (i == n and "player" or "party" .. i)
    local ok, yes = pcall(test, u)
    if ok and yes then return (GetUnitName and GetUnitName(u, true)) or UnitName(u) end
  end
end
local function mainTank()
  return raidName(function(u) return GetPartyAssignment and GetPartyAssignment("MAINTANK", u) end)
    or raidName(function(u) return UnitGroupRolesAssigned and UnitGroupRolesAssigned(u) == "TANK" end)
end
local function shaman() return raidName(function(u) return select(2, UnitClass(u)) == "SHAMAN" end) end

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────
local W, H, LIST, SW = 860, 640, 164, 672
local SH = math.floor(280 * SW / 706)
local K = SW / 706
local win
local cur = { inst = "onyxia-s-lair", boss = "Onyxia", phase = 1 }
local clock = { step = 1, t = 0, dur = 5, paused = false }
local refresh, startStep
local MEDIA = "Interface\\AddOns\\RebirthTrack\\media\\"

local function fight() return fightOf(cur.inst, cur.boss) end
local function phase() local f = fight(); return f and f.phases[cur.phase] end
local function words() local p = phase(); return p and (p[lang()] or p.es) end

-- Un objeto del dibujo: siempre un marco, así se reusa entre fases y respeta quién va arriba.
local function actor(i)
  local a = win.actors[i]
  if a then return a end
  a = CreateFrame("Frame", nil, win.stage)
  a.tex = a:CreateTexture(nil, "ARTWORK"); a.tex:SetAllPoints(a)
  a.fs = U.font(a, "GameFontNormalSmall", { .04, .05, .07 }, "CENTER"); a.fs:SetPoint("CENTER", 0, 0)
  if a.fs.SetShadowOffset then a.fs:SetShadowOffset(0, 0) end
  a.tag = U.font(a, "GameFontHighlightSmall", C.text, "CENTER")
  win.actors[i] = a
  return a
end
local ROLE = { es = { T = "T", S = "S", D = "D" }, en = { T = "T", S = "H", D = "D" } }
local function setScene()
  local p = phase()
  local list = p and p.draw or {}
  local base = (win.stage:GetFrameLevel() or 1) + 1
  for i, o in ipairs(list) do
    local a = actor(i)
    a.o = o
    a:SetFrameLevel(base + i + (o.top and 40 or 0))
    a:SetSize((o.w or 24) * K, (o.h or 24) * K)
    if o.fill then a.tex:SetTexture("Interface\\Buttons\\WHITE8X8") else a.tex:SetTexture(MEDIA .. "boss\\" .. (o.tex or "punto")) end
    local c = o.cls and U.classColor(o.cls) or o.color or { 1, 1, 1 }
    a.tex:SetVertexColor(c[1], c[2], c[3], 1)
    a.fs:SetText(o.cls and (ROLE[lang()] or ROLE.es)[o.rol] or o.name or "")
    a.tag:ClearAllPoints()
    if o.tank then a.tag:SetPoint("LEFT", a, "RIGHT", 4, 0); a.tag:SetText(mainTank() or T("tank"))
    elseif o.text then a.tag:SetPoint("TOP", a, "BOTTOM", 0, -2); a.tag:SetText(type(o.text) == "table" and (o.text[lang()] or o.text.es) or type(o.text) == "string" and TEXTS.es[o.text] and T(o.text) or o.text)
    else a.tag:SetText("") end
    a:Show()
  end
  for i = #list + 1, #win.actors do win.actors[i]:Hide() end
end
local function draw()
  local p = (clock.step - 1 + math.min(1, clock.t / clock.dur)) * 100 / 3
  for _, a in ipairs(win.actors) do
    local o = a.o
    if a:IsShown() and o then
      local dx, dy, op = 0, 0, nil
      if o.move then dx, dy, op = at(o.move, p) end
      if o.show then op = at(o.show, p) end
      if o.size then local s = math.max(.02, (at(o.size, p))); a:SetSize(o.w * K * s, o.h * K * s) end
      a:ClearAllPoints(); a:SetPoint("CENTER", win.stage, "TOPLEFT", (o.x + dx) * K, -(o.y + dy) * K)
      a:SetAlpha(op or 1)
    end
  end
  local seg = (SW - 204) / 3
  win.head:ClearAllPoints(); win.head:SetPoint("TOPLEFT", win.steps[1], "TOPLEFT", (clock.step - 1 + math.min(1, clock.t / clock.dur)) * (seg + 2), 0)
end

function startStep(n, quiet)
  local w = words()
  if not w then return end
  clock.step, clock.t = n, 0
  local text, key = w[n + 1][2], ("%s-%d-%d"):format(fight().key, cur.phase, n)
  win.caption:SetText(text)
  local spoken = false
  if not quiet and ns.voice.cfg().boss ~= false then spoken = ns.voice.say(key, text) end
  -- Con voz, el paso dura lo que tarda en decirse.
  clock.dur = math.max(5, spoken and ns.voice.length(key, text) + 0.8 or 0)
  for i, b in ipairs(win.steps) do b:SetKind(i == n and "sel" or nil); b:SetLabel("|cff" .. U.HEX.gold .. i .. "|r  " .. w[i + 1][1]) end
  draw()
end
local function setPaused(on)
  clock.paused = on
  if on then ns.voice.stop() end
  win.pause:SetLabel(T(on and "play" or "pause"))
end

local function instances()
  local out, guided = {}, 0
  for _, x in ipairs(ns.LOOT_TABLES and ns.LOOT_TABLES.instances or {}) do
    if x.kind == "raid" then
      local has = fightOf(x.key, x.bosses[1] and x.bosses[1].en) ~= nil
      if has then guided = guided + 1 end
      table.insert(out, has and guided or #out + 1, x) -- primero las que tienen guía
    end
  end
  -- Sin las tablas (los otros clientes): las peleas que hay.
  if #out == 0 then for _, f in ipairs(FIGHTS) do if not f.sourced then out[#out + 1] = { key = f.inst, en = f.en, es = f.en, bosses = { { en = f.en, es = f.en } } } end end end
  return out
end
local function nameOf(x) return x[lang()] or x.en end

local function drawList()
  local i, h, y = 0, 0, -8
  for _, x in ipairs(instances()) do
    h = h + 1
    local t = win.heads[h] or U.font(win.child, "GameFontNormalSmall", C.gold, "LEFT"); win.heads[h] = t
    t:ClearAllPoints(); t:SetPoint("TOPLEFT", 10, y); t:SetWidth(LIST - 16); t:SetText(nameOf(x)); t:Show()
    if t.SetWordWrap then t:SetWordWrap(false) end
    y = y - 18
    for _, b in ipairs(x.bosses) do if b.en ~= "Trash" and b.en ~= "Unknown" then
      i = i + 1
      local r = win.items[i]
      if not r then
        r = CreateFrame("Button", nil, win.child); r:SetHeight(22); win.items[i] = r
        r.bgT = U.fill(r, C.hover, 1); r.line = U.tex(r, "ARTWORK", C.gold); r.line:SetWidth(2); r.line:SetPoint("TOPLEFT"); r.line:SetPoint("BOTTOMLEFT")
        r.fs = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.fs:SetPoint("LEFT", 10, 0); r.fs:SetPoint("RIGHT", -20, 0)
        if r.fs.SetWordWrap then r.fs:SetWordWrap(false) end
        r.ic = ns.shell.glyph(r, "share", 12, C.gold); r.ic:SetPoint("RIGHT", -5, 0)
        r:SetScript("OnClick", function(self) cur.inst, cur.boss, cur.phase = self.inst, self.boss, 1; setPaused(false); refresh(true) end)
      end
      r.inst, r.boss = x.key, b.en
      r.text = nameOf(b)
      local on = x.key == cur.inst and b.en == cur.boss
      local has = fightOf(x.key, b.en) ~= nil
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", 4, y); r:SetPoint("RIGHT", win.child, "RIGHT", -4, 0)
      r.fs:SetText((has or on) and nameOf(b) or ("|cff" .. U.HEX.muted .. nameOf(b) .. "|r")); r.ic:SetShown(has)
      r.bgT:SetAlpha(on and 1 or 0); r.line:SetShown(on); r:Show()
      y = y - 23
    end end
    y = y - 8
  end
  for k = i + 1, #win.items do win.items[k]:Hide() end
  for k = h + 1, #win.heads do win.heads[k]:Hide() end
  win.child:SetHeight(-y)
end

local function build()
  U, C = ns.ui, ns.ui.C
  win = U.window("RebirthTrackBossFrame", W, H, T("title"), {})
  win.actors, win.heads, win.items, win.steps, win.tabsB, win.cards = {}, {}, {}, {}, {}, {}
  local side = CreateFrame("Frame", nil, win); side:SetPoint("TOPLEFT", 1, win.top); side:SetPoint("BOTTOMLEFT", 1, 1); side:SetWidth(LIST)
  U.fill(side, C.sub, 1)
  local ln = U.tex(side, "ARTWORK", C.line); ln:SetWidth(1); ln:SetPoint("TOPRIGHT"); ln:SetPoint("BOTTOMRIGHT")
  local sc; sc, win.child = U.wheel(side, LIST - 2, 46)
  sc:SetPoint("TOPLEFT", 0, 0); sc:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -1, 116)
  -- Voz.
  U.hline(side, -(H + win.top - 116), 1)
  win.vLabel = U.font(side, "GameFontNormalSmall", C.text, "LEFT"); win.vLabel:SetPoint("BOTTOMLEFT", 10, 92)
  win.vSwitch = U.switch(side, function(on) ns.voice.cfg().boss = on; if on then startStep(clock.step) else ns.voice.stop() end; refresh() end)
  win.vSwitch:SetPoint("BOTTOMRIGHT", -8, 90)
  win.vName = U.font(side, "GameFontHighlightSmall", C.muted, "LEFT"); win.vName:SetPoint("BOTTOMLEFT", 10, 70); win.vName:SetWidth(LIST - 18)
  if win.vName.SetWordWrap then win.vName:SetWordWrap(false) end
  win.vChange = U.button(side, "", nil, function() if ns.openSettings then ns.openSettings() end end, { h = 20 }); win.vChange:SetPoint("BOTTOMLEFT", 10, 42)
  win.vQuiet = U.font(side, "GameFontHighlightSmall", C.muted, "LEFT"); win.vQuiet:SetPoint("BOTTOMLEFT", 10, 20); win.vQuiet:SetWidth(LIST - 16)

  local x = LIST + 12
  win.boss = U.font(win, "GameFontNormalLarge", C.gold, "LEFT"); win.boss:SetPoint("TOPLEFT", x, win.top - 10)
  win.raid = U.font(win, "GameFontHighlightSmall", C.muted, "LEFT"); win.raid:SetPoint("LEFT", win.boss, "RIGHT", 10, 0)
  win.showBtn = U.button(win, "", "pri", function()
    if ns.raidSend then ns.raidSend("J;" .. fight().key .. ";" .. cur.phase); (ns.say or print)(T("shown")) end
  end); win.showBtn:SetPoint("TOPRIGHT", -12, win.top - 6)
  win.noteBtn = U.button(win, "", nil, function() if ns.openRaid then ns.openRaid("note") end end); win.noteBtn:SetPoint("RIGHT", win.showBtn, "LEFT", -6, 0)

  -- Con guía: fases, dibujo, pasos y roles.
  local g = CreateFrame("Frame", nil, win); win.guide = g
  g:SetPoint("TOPLEFT", x, win.top - 36); g:SetSize(SW, H + win.top - 36 - 103)
  for i = 1, 3 do win.tabsB[i] = U.button(g, "", nil, function() cur.phase = i; setPaused(false); refresh(true) end, { h = 26 }) end
  win.stage = CreateFrame("Frame", nil, g); win.stage:SetPoint("TOPLEFT", 0, -32); win.stage:SetSize(SW, SH)
  if win.stage.SetClipsChildren then win.stage:SetClipsChildren(true) end
  win.scene = win.stage:CreateTexture(nil, "BACKGROUND"); win.scene:SetAllPoints(win.stage)
  U.edge(win.stage, C.line, 1)
  local cap = CreateFrame("Frame", nil, g); cap:SetPoint("TOPLEFT", win.stage, "BOTTOMLEFT", 0, -2); cap:SetSize(SW, 26); U.fill(cap, C.input, 1)
  win.caption = U.font(cap, "GameFontNormal", C.text, "CENTER"); win.caption:SetPoint("CENTER", 0, 0); win.caption:SetWidth(SW - 12)
  if win.caption.SetWordWrap then win.caption:SetWordWrap(false) end
  local cy = -32 - SH - 34
  win.pause = U.button(g, "", nil, function() setPaused(not clock.paused); if not clock.paused then startStep(clock.step) end end, { w = 74, h = 26 }); win.pause:SetPoint("TOPLEFT", 0, cy)
  win.again = U.button(g, "", nil, function() setPaused(false); startStep(clock.step) end, { w = 110, h = 26 }); win.again:SetPoint("LEFT", win.pause, "RIGHT", 6, 0)
  local seg = (SW - 204) / 3
  for i = 1, 3 do
    local b = U.button(g, "", nil, function() setPaused(false); startStep(i) end, { w = seg, h = 26 })
    b:SetPoint("TOPLEFT", 200 + (i - 1) * (seg + 2), cy); win.steps[i] = b
  end
  win.head = CreateFrame("Frame", nil, g); win.head:SetSize(2, 26); win.head:SetFrameLevel((g:GetFrameLevel() or 1) + 10); U.fill(win.head, C.gold, 1)
  local ry, cw = cy - 34, (SW - 12) / 3
  for i, r in ipairs({ { "tank", { .5, .71, 1 } }, { "heal", { .37, .83, .61 } }, { "dps", { 1, .54, .56 } } }) do
    local c = CreateFrame("Frame", nil, g); c:SetSize(cw, H + win.top - 36 - 103 + ry - 6); c:SetPoint("TOPLEFT", (i - 1) * (cw + 6), ry)
    U.fill(c, C.sub, 1); U.edge(c, C.line, 1)
    c.ic = ns.shell.glyph(c, r[1] == "heal" and "healer" or r[1], 16, r[2]); c.ic:SetPoint("TOPLEFT", 8, -6)
    c.name = U.font(c, "GameFontNormalSmall", r[2], "LEFT"); c.name:SetPoint("LEFT", c.ic, "RIGHT", 6, 0)
    c.text = U.font(c, "GameFontHighlightSmall", C.text, "LEFT"); c.text:SetPoint("TOPLEFT", 8, -26); c.text:SetWidth(cw - 16)
    if c.text.SetJustifyV then c.text:SetJustifyV("TOP") end
    c.key = r[1]; win.cards[i] = c
  end
  g:SetScript("OnUpdate", function(_, e)
    if clock.paused then return end
    clock.t = clock.t + (e or 0)
    clock.acc = (clock.acc or 0) + (e or 0)
    if clock.t >= clock.dur then startStep(clock.step % 3 + 1); return end
    if clock.acc > 0.03 then clock.acc = 0; draw() end
  end)
  if win.HookScript then win:HookScript("OnHide", function() ns.voice.stop() end) end

  -- Sin guía todavía.
  local e = CreateFrame("Frame", nil, win); win.empty = e
  e:SetPoint("TOPLEFT", x, win.top - 36); e:SetSize(SW, 300)
  e.t = U.font(e, "GameFontNormal", C.text, "CENTER"); e.t:SetPoint("TOP", 0, -110); e.t:SetWidth(SW)
  e.s = U.font(e, "GameFontHighlightSmall", C.muted, "CENTER"); e.s:SetPoint("TOP", 0, -134); e.s:SetWidth(SW)
  e.drops = U.button(e, "", "pri", function() if ns._tbc then ns._tbc.cur.inst = cur.inst end; ns.openTbc("botin") end); e.drops:SetPoint("TOPRIGHT", e, "TOP", -4, -160)
  e.note = U.button(e, "", nil, function() if ns.openRaid then ns.openRaid("note") end end); e.note:SetPoint("TOPLEFT", e, "TOP", 4, -160)

  local ft = CreateFrame("Frame", nil, win); ft:SetPoint("BOTTOMLEFT", LIST + 1, 1); ft:SetPoint("BOTTOMRIGHT", -1, 1); ft:SetHeight(U.sourceHeight(3))
  U.fill(ft, C.sub, 1)
  win.source = U.source(ft); win.source:SetPoint("TOPLEFT", 0, 0); win.source:SetPoint("BOTTOMRIGHT", 0, 0)
  win:Hide()
end

local function canShow()
  if InCombatLockdown and InCombatLockdown() then return false end
  return IsInGroup and IsInGroup() and ((UnitIsGroupLeader and UnitIsGroupLeader("player")) or (UnitIsGroupAssistant and UnitIsGroupAssistant("player"))) and true or false
end

function refresh(restart)
  if not win or not win:IsShown() then return end
  win.title:SetText(T("title"))
  drawList()
  local f, w = fight(), words()
  local inst, boss
  for _, x in ipairs(instances()) do if x.key == cur.inst then inst = x; for _, b in ipairs(x.bosses) do if b.en == cur.boss then boss = b end end end end
  win.boss:SetText(boss and nameOf(boss) or cur.boss); win.raid:SetText(inst and nameOf(inst) or "")
  win.noteBtn:SetLabel(T("note")); win.showBtn:SetLabel(T("show")); win.showBtn.tip = T("showTip")
  win.showBtn:SetEnabled(f ~= nil and canShow())
  win.guide:SetShown(f ~= nil); win.empty:SetShown(f == nil)
  -- Voz
  local v = ns.voice
  win.vLabel:SetText(T("voice")); win.vSwitch:SetChecked(v.cfg().boss ~= false and v.mode() ~= nil)
  win.vName:SetText(v.name() or T(v.cfg().mode == "off" and "off" or "noVoice")); win.vChange:SetLabel(T("change")); win.vQuiet:SetText(T("quiet"))
  -- Enlaces
  local spec = ns._bis and ns._bis.cur and ns._bis.cur.spec
  local links = {}
  if f then links[1] = { T("video"), f.video, U.SRC.web } end
  links[#links + 1] = { T("loot"), "https://wowtbc.gg/warcraftforever/loot-tables/raids/" .. cur.inst .. "/", U.SRC.web }
  links[#links + 1] = { T("guild"), "https://rebirthknights.fun/tbc/botin?" .. (spec and ("spec=" .. spec .. "&") or "") .. "i=" .. cur.inst, U.SRC.guild }
  win.source:Set(f and f.sourced and T("checked"):format(f.one and "method.gg" or T("both")) or f and T("src") or T("srcNone"):format(ns.tbcDate and ns.tbcDate(ns.LOOT_TABLES and ns.LOOT_TABLES.at) or ""), links)
  if not f then
    v.stop()
    win.empty.t:SetText(T("none")); win.empty.s:SetText(T("noneSub")); win.empty.drops:SetLabel(T("drops")); win.empty.note:SetLabel(T("writeNote"))
    return
  end
  win.scene:SetTexture(MEDIA .. "boss\\" .. f.scene)
  local tw = (SW - 4 * (#f.phases - 1)) / #f.phases
  for i, b in ipairs(win.tabsB) do b:SetShown(f.phases[i] ~= nil); if f.phases[i] then b:ClearAllPoints(); b:SetPoint("TOPLEFT", (i - 1) * (tw + 4), 0); b:SetLabel((f.phases[i][lang()] or f.phases[i].es)[1]); b:SetKind(i == cur.phase and "sel" or nil); b:SetWidth(tw) end end
  win.again:SetLabel(T("again")); win.pause:SetLabel(T(clock.paused and "play" or "pause"))
  local sh = f.phases[cur.phase].shaman and shaman()
  for _, c in ipairs(win.cards) do
    c.name:SetText(T(c.key)); c.text:SetText(w[c.key] .. (c.key == "heal" and sh and (" " .. T("by"):format(sh)) or ""))
  end
  setScene()
  if restart then startStep(1) else startStep(clock.step, true) end
end
function ns.refreshBosses() refresh() end

-- which: clave de la pelea («onyxia»); sin eso, sigue donde estaba.
function ns.openBosses(which, ph)
  if not win then build() end
  local was = win:IsShown()
  for _, f in ipairs(FIGHTS) do if f.key == which then cur.inst, cur.boss = f.inst, f.en; cur.phase = f.phases[ph or 1] and ph or 1 end end
  setPaused(false)
  win:Show()
  refresh(not was or which ~= nil)
end
-- Lo pidió el líder o un ayudante: se abre aparte, y nunca en combate.
function ns.bossFromRaid(rest)
  local key, ph = tostring(rest):match("^([%w%-]+);(%d)$")
  if not key or (InCombatLockdown and InCombatLockdown()) then return end
  for _, f in ipairs(FIGHTS) do if f.key == key then ns.shell.loose("boss", function() ns.openBosses(key, tonumber(ph)) end) end end
end

ns._bosses = { fights = FIGHTS, at = at, cur = cur, clock = clock, win = function() return win end, startStep = function(n) startStep(n) end, draw = function() draw() end }
