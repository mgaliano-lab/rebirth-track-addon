-- Rebirth Track · Eventos con inscripción (/rt eventos)
-- Los eventos que se arman en el sitio (rebirthknights.fun) o desde Discord, con sus anotados por rol.
-- Desde acá te anotás con el personaje conectado: elegís «¿Cómo vas?» (rol + rama de tu clase) y si es
-- un personaje alternativo. La inscripción viaja por el canal de addons de la guild (RTK1) hasta
-- alguien que tenga Rebirth Track Uploader, que la sube con el resto (así llega al sitio aunque vos no
-- tengas la app). El organizador confirma la lista en el sitio. Lo recomendado igual es anotarse por
-- Discord (#calendario-raids): ahí te llega el aviso cuando te confirman.
--
-- La tabla de ramas y los dos formatos son los de shared/eventSignup.ts del sitio: cambiar los dos juntos.
--   ev1;id;cambiado;empieza;estado;nombre;instancia;cupos t/h/d;anotados t/h/d;quién:rol:rama:lugar,…
--       estado: o abierta · c cerrada · x borrada. rol t/h/d. lugar: m titular · b suplente · a alternativa · k confirmado
--   es1;evento;GUID;nombre;reino;CLASE;rama;hora;estado;alt     estado: a anotado · x se bajó. alt: 1 = alternativo
--
-- RebirthTrackEvents (Plans.lua, lo escribe la app): { at, discord = link al canal, lines = { [versión] = { "ev1;…" } } }
-- RebirthTrackDB.eventsData = { defs = { [id] = "ev1;…" }, gone = { [id] = cambiado }, signups = { ["evento:GUID"] = "es1;…" } }
--   (las inscripciones de otros se guardan con «@remitente;» adelante, como las tiradas reenviadas)
--
-- Por el canal:
--   "A;ev1;…"  un evento (lo manda quien lo tiene más nuevo: la app escribió Plans.lua, o lo recibió)
--   "S;es1;…"  una inscripción (propia o reenviada)
--   "G;desde"  al entrar: «mandenme los eventos que cambiaron desde esta hora y las inscripciones abiertas»
local ADDON, ns = ...
ns = ns or {}

local MAX_REPLY_DEFS, MAX_REPLY_SIGNUPS, KEEP_AFTER = 10, 30, 6 * 3600
local DISCORD_URL = "https://discord.com/channels/1560770278701797547/1560771901943586826"

local TEXTS = {
  es = {
    title = "Eventos de la guild", none = "No hay eventos abiertos. Los arma el organizador en el sitio o en Discord.",
    discordTip = "Mejor anotate por Discord en |cffffffff#calendario-raids|r: te avisa cuando te confirman.",
    copy = "Copiar link", copyHint = "Ctrl+C para copiar · Esc para cerrar",
    signup = "Anotarme", change = "Cambiar", leave = "Bajarme", back = "‹ Volver", alt = "Alternativo", altTip = "Es un personaje alternativo: no ocupa lugar, el organizador puede usarlo en lugar de tu principal.",
    how = "¿Cómo vas?", people = "Anotados", tanks = "Tanques", healers = "Sanadores", dps = "DPS", melee = "DPS melee", ranged = "DPS a distancia", mr = "melee %d · rango %d",
    spot = { m = "titular", b = "suplente", a = "alternativo", k = "confirmado" },
    you = "Vos: %s", youPending = "%s (todavía no llegó al sitio)", notSigned = "No estás anotado con este personaje.",
    closed = "Cerrado: ya no se anota.", saved = "te anotaste a %s como %s. Viaja por la guild hasta alguien con la app; el organizador confirma en el sitio.",
    left = "te bajaste de %s.", noClass = "tu clase no tiene ramas para anotarse.", tile = "Eventos",
    tTile = "Eventos de la guild con inscripción: anotate con este personaje (o mejor, por Discord).",
    when = "%s · %s",
    intent = { y = "Voy", l = "Tarde", t = "Tentativo", b = "Banca" }, absent = "No voy", absentTitle = "No van", tentative = "Tentativos",
    late = "tarde", youAbsent = "Marcaste que no vas. Si cambiás de idea, anotate.", other = "Ya estás anotado con %s (%s).",
    intentTip = "Voy · Tarde (llegás después) · Tentativo (no ocupás lugar hasta volver a «Voy») · Banca (vas de suplente)",
    absentDone = "marcaste que no vas a %s.",
  },
  en = {
    title = "Guild events", none = "No open events. The organizer creates them on the site or on Discord.",
    discordTip = "Better sign up on Discord in |cffffffff#calendario-raids|r: it lets you know when you're confirmed.",
    copy = "Copy link", copyHint = "Ctrl+C to copy · Esc to close",
    signup = "Sign up", change = "Change", leave = "Leave", back = "‹ Back", alt = "Alternate", altTip = "It is an alternate character: takes no spot, the organizer can use it instead of your main one.",
    how = "How are you going?", people = "Signed up", tanks = "Tanks", healers = "Healers", dps = "DPS", melee = "Melee DPS", ranged = "Ranged DPS", mr = "melee %d · ranged %d",
    spot = { m = "main", b = "bench", a = "alternate", k = "confirmed" },
    you = "You: %s", youPending = "%s (not on the site yet)", notSigned = "You're not signed up with this character.",
    closed = "Closed: sign-ups are over.", saved = "you signed up for %s as %s. It travels through the guild to someone with the app; the organizer confirms on the site.",
    left = "you left %s.", noClass = "your class has no specs to sign up with.", tile = "Events",
    tTile = "Guild events with sign-up: sign up with this character (or better, on Discord).",
    when = "%s · %s",
    intent = { y = "Going", l = "Late", t = "Tentative", b = "Bench" }, absent = "Can't go", absentTitle = "Not coming", tentative = "Tentative",
    late = "late", youAbsent = "You said you can't go. Sign up if you change your mind.", other = "You're already signed up with %s (%s).",
    intentTip = "Going · Late (you arrive later) · Tentative (no spot until you switch back to Going) · Bench (you go as a backup)",
    absentDone = "you said you can't go to %s.",
  },
}
local function lang() return ns.lang and ns.lang() or "es" end
local function T(key) return (TEXTS[lang()] or TEXTS.es)[key] or TEXTS.es[key] end
local function say(msg) if ns.say then ns.say(msg) else print(msg) end end

-- «¿Cómo vas?» por clase (token del juego): clave, rol, texto.
local function s(key, role, es, en) return { key = key, role = role, es = es, en = en } end
local SPECS = {
  WARRIOR = { s("arms", "DPS", "DPS Armas", "DPS Arms"), s("fury", "DPS", "DPS Furia", "DPS Fury"), s("protection", "TANK", "Tanque Protección", "Tank Protection") },
  PALADIN = { s("holy", "HEALING", "Sanador Sagrado", "Healer Holy"), s("protection", "TANK", "Tanque Protección", "Tank Protection"), s("retribution", "DPS", "DPS Reprensión", "DPS Retribution") },
  HUNTER = { s("beastmastery", "DPS", "DPS Dominio de bestias", "DPS Beast Mastery"), s("marksmanship", "DPS", "DPS Puntería", "DPS Marksmanship"), s("survival", "DPS", "DPS Supervivencia", "DPS Survival") },
  ROGUE = { s("assassination", "DPS", "DPS Asesinato", "DPS Assassination"), s("combat", "DPS", "DPS Combate", "DPS Combat"), s("subtlety", "DPS", "DPS Sutileza", "DPS Subtlety") },
  PRIEST = { s("shadow", "DPS", "DPS Sombras", "DPS Shadow"), s("discipline-dps", "DPS", "DPS Disciplina", "DPS Discipline"), s("holy", "HEALING", "Sanador Sagrado", "Healer Holy"), s("discipline", "HEALING", "Sanador Disciplina", "Healer Discipline") },
  SHAMAN = { s("elemental", "DPS", "DPS Elemental", "DPS Elemental"), s("enhancement", "DPS", "DPS Mejora", "DPS Enhancement"), s("enhancement-tank", "TANK", "Tanque Mejora", "Tank Enhancement"), s("restoration", "HEALING", "Sanador Restauración", "Healer Restoration") },
  MAGE = { s("arcane", "DPS", "DPS Arcano", "DPS Arcane"), s("fire", "DPS", "DPS Fuego", "DPS Fire"), s("frost", "DPS", "DPS Escarcha", "DPS Frost") },
  WARLOCK = { s("affliction", "DPS", "DPS Aflicción", "DPS Affliction"), s("demonology", "DPS", "DPS Demonología", "DPS Demonology"), s("destruction", "DPS", "DPS Destrucción", "DPS Destruction") },
  DRUID = { s("balance", "DPS", "DPS Equilibrio", "DPS Balance"), s("feral", "DPS", "DPS Combate feral", "DPS Feral"), s("feral-tank", "TANK", "Tanque Combate feral", "Tank Feral"), s("restoration", "HEALING", "Sanador Restauración", "Healer Restoration") },
}
local ROLE_OF_WIRE = { t = "TANK", h = "HEALING", d = "DPS" }
-- Ramas de DPS cuerpo a cuerpo (las claves no se repiten entre clases): el resto de los DPS es a distancia.
-- Igual que MELEE_SPECS de shared/eventSignup.ts.
local MELEE = { arms = true, fury = true, retribution = true, assassination = true, combat = true, subtlety = true, enhancement = true, feral = true }
local function groupOf(p) if p.role ~= "DPS" then return p.role end return MELEE[p.spec] and "MELEE" or "RANGED" end
-- Ícono de la clase dentro del texto (el atlas de círculos del juego); nada si no se sabe la clase.
local function classTex(c)
  local tc = c and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[c]
  if not tc then return "" end
  return ("|TInterface\\TargetingFrame\\UI-Classes-Circles:14:14:0:0:256:256:%d:%d:%d:%d|t "):format(math.floor(tc[1] * 256 + 0.5), math.floor(tc[2] * 256 + 0.5), math.floor(tc[3] * 256 + 0.5), math.floor(tc[4] * 256 + 0.5))
end
local function specLabel(cls, key)
  for _, x in ipairs(SPECS[cls] or {}) do if x.key == key then return lang() == "en" and x.en or x.es, x.role end end
  return key, nil
end

local function split(str)
  local out = {}
  for part in (str .. ";"):gmatch("([^;]*);") do out[#out + 1] = part end
  return out
end
local function tok(v) return (tostring(v == nil and "" or v):gsub("[|;,=:@\n\r\"\\]", " ")) end

local function store()
  local db = ns.db and ns.db() or RebirthTrackDB
  db.eventsData = db.eventsData or {}
  local d = db.eventsData
  d.defs = d.defs or {}; d.gone = d.gone or {}; d.signups = d.signups or {}
  d.mine = d.mine or {} -- [GUID] = nombre: los personajes de esta cuenta (para saber si ya estás anotado con otro)
  return d
end

-- ── Líneas ───────────────────────────────────────────────────────────────────────────────
local function parseEv(line)
  local f = split(tostring(line or ""))
  if f[1] ~= "ev1" or #f < 10 then return nil end
  local id, changed, starts = tonumber(f[2]), tonumber(f[3]), tonumber(f[4])
  if not id or not changed or not starts or not ({ o = true, c = true, x = true })[f[5]] then return nil end
  local function three(v) local a, b, c = tostring(v):match("^(%d+)/(%d+)/(%d+)$"); return { tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0 } end
  local people = {}
  -- Campo 11 (sitio 0.9.75+): la intención de cada persona, una letra en el mismo orden; 12: los que no van.
  local intents = f[11] or ""
  for p in (f[10] or ""):gmatch("[^,]+") do
    local name, role, spec, spot = p:match("^([^:]+):(%a):([%a%-]+):(%a)$")
    if name then
      local i = intents:sub(#people + 1, #people + 1)
      people[#people + 1] = { name = name:gsub("_", " "), role = ROLE_OF_WIRE[role] or "DPS", spec = spec, spot = spot, intent = (i ~= "" and i) or "y" }
    end
  end
  local absent = {}
  for n in (f[12] or ""):gmatch("[^,]+") do absent[#absent + 1] = (n:gsub("_", " ")) end
  return { line = line, id = id, changed = changed, starts = starts, state = f[5], name = f[6], instance = f[7], slots = three(f[8]), counts = three(f[9]), people = people, absent = absent }
end

local function parseSu(line)
  local via, rest = tostring(line or ""):match("^@([^;]+);(es1;.*)$")
  local f = split(rest or line or "")
  if f[1] ~= "es1" or #f < 10 then return nil end
  local ev, at = tonumber(f[2]), tonumber(f[8])
  if not ev or not at or not f[3]:match("^Player%-") or (f[9] ~= "a" and f[9] ~= "x" and f[9] ~= "n") then return nil end
  local intent = (f[11] and f[11]:match("^[yltb]$")) or "y"
  return { line = rest or line, via = via, ev = ev, guid = f[3], name = f[4], realm = f[5], class = f[6], spec = f[7], at = at, state = f[9], alt = f[10] == "1", intent = intent }
end

local function buildSu(ev, spec, alt, state, intent)
  local _, cls = UnitClass("player")
  local name = UnitName("player")
  local realm = ns.selfRealm and ns.selfRealm() or (GetRealmName and GetRealmName()) or ""
  return table.concat({ "es1", ev, UnitGUID("player") or "", tok(name), tok(realm), cls or "", spec, time(), state, alt and "1" or "0", intent or "y" }, ";")
end

-- Un evento: entra si es más nuevo que el que hay (y no se borró después).
local function acceptEv(line)
  local e = parseEv(line)
  if not e then return nil end
  local d = store()
  local cur = d.defs[tostring(e.id)] and parseEv(d.defs[tostring(e.id)])
  if (cur and cur.changed >= e.changed) or (d.gone[tostring(e.id)] or 0) >= e.changed then return nil end
  if e.state == "x" then d.defs[tostring(e.id)] = nil; d.gone[tostring(e.id)] = e.changed; return e end
  d.defs[tostring(e.id)] = e.line
  return e
end

local function acceptSu(line, sender)
  local r = parseSu(line)
  if not r then return nil end
  local d, key = store(), r.ev .. ":" .. r.guid
  local cur = d.signups[key] and parseSu(d.signups[key])
  if cur and cur.at >= r.at then return nil end
  local mine = r.guid == (UnitGUID("player") or "")
  d.signups[key] = (mine or not sender) and r.line or ("@" .. tok(sender) .. ";" .. r.line)
  return r
end

-- Los eventos que se ven: los que no terminaron hace más de unas horas, por fecha.
local function events(now)
  now = now or time()
  local out = {}
  for _, line in pairs(store().defs) do
    local e = parseEv(line)
    if e and e.starts + KEEP_AFTER > now then out[#out + 1] = e end
  end
  table.sort(out, function(a, b) if a.starts ~= b.starts then return a.starts < b.starts end return a.id < b.id end)
  return out
end

local function mySignup(ev)
  local line = store().signups[ev .. ":" .. (UnitGUID("player") or "")]
  return line and parseSu(line)
end

-- ── Canal ────────────────────────────────────────────────────────────────────────────────
local function send(msg) if ns.send then ns.send(msg) end end
local heard = {}
local function nowT() return GetTime and GetTime() or time() end
local function newest() local n = 0; for _, e in ipairs(events(0)) do n = math.max(n, e.changed) end; return n end

local changed
local function reply(since)
  local asked = nowT()
  C_Timer.After(1 + math.random() * 5, function()
    local n = 0
    for _, e in ipairs(events()) do
      if e.changed > since and not (heard["A" .. e.id] and heard["A" .. e.id] >= asked) then
        send("A;" .. e.line); n = n + 1
        if n >= MAX_REPLY_DEFS then break end
      end
    end
    -- Las inscripciones a eventos abiertos (propias y de otros) hasta que el sitio las tenga: el sitio
    -- descarta las repetidas.
    local open, m = {}, 0
    for _, e in ipairs(events()) do if e.state == "o" then open[e.id] = true end end
    for key, line in pairs(store().signups) do
      local r = parseSu(line)
      if r and open[r.ev] and not (heard[key] and heard[key] >= asked) then
        send("S;" .. r.line); m = m + 1
        if m >= MAX_REPLY_SIGNUPS then break end
      end
    end
  end)
end

ns.onComm = ns.onComm or {}
ns.onComm.A = function(rest) local e = acceptEv(rest); if e then heard["A" .. e.id] = nowT(); changed() end end
ns.onComm.S = function(rest, sender) local r = acceptSu(rest, sender); if r then heard[r.ev .. ":" .. r.guid] = nowT(); changed() end end
ns.onComm.G = function(rest) local since = tonumber(rest); if since then reply(since) end end

-- Lo que escribió la app (Plans.lua): manda sobre lo que hay. Lo nuevo se reenvía a la guild; lo que
-- el sitio ya no lista, se saca.
local GAMES = { [1] = "retail", [2] = "era", [5] = "anniversary", [11] = "classic", [14] = "classic", [19] = "classic", [18] = "forever" }
local function loadWeb()
  local src = rawget(_G, "RebirthTrackEvents")
  if type(src) ~= "table" then return 0 end
  if type(src.discord) == "string" and src.discord:match("^https://discord%.com/channels/%d+/%d+$") then store().discord = src.discord end
  local list = type(src.lines) == "table" and src.lines[GAMES[WOW_PROJECT_ID or 0] or ""] or {}
  local listed, n = {}, 0
  for _, line in ipairs(list) do
    local e = parseEv(tostring(line))
    if e then listed[tostring(e.id)] = true end
    if acceptEv(tostring(line)) then n = n + 1; send("A;" .. tostring(line)) end
  end
  local d = store()
  for id, line in pairs(d.defs) do
    local e = parseEv(line)
    if not listed[id] and e and e.changed <= (tonumber(src.at) or 0) then d.defs[id] = nil; d.gone[id] = e.changed end
  end
  return n
end

-- ── Acciones ─────────────────────────────────────────────────────────────────────────────
-- El nombre del evento viene de Discord: markdown (**negrita**, __, ~~, `) y emojis que las fuentes del
-- juego dibujan como cuadrados. Se dejan solo letras y signos que se ven, y se corta a `max` caracteres.
local function cleanText(s, max)
  s = tostring(s or "")
  s = s:gsub("|", "")                                        -- secuencias de escape del juego
  s = s:gsub("[\240-\244][\128-\191][\128-\191][\128-\191]", " ") -- fuera del plano básico (emojis)
  s = s:gsub("\226[\152-\159][\128-\191]", " ")              -- símbolos y dingbats (U+2600–27BF)
  s = s:gsub("\226\172[\128-\191]", " ")                     -- flechas y estrellas (U+2B00–2B3F)
  s = s:gsub("\239\184[\128-\143]", ""):gsub("\226\128\141", "") -- selectores de variante y ZWJ
  s = s:gsub("[%*_~`]", " "):gsub("<a?:[%w_]+:%d+>", " ")    -- markdown y emojis propios de Discord
  s = s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
  s = s:gsub("^[%p ]+$", "")                                 -- si quedó solo puntuación, nada
  if max then
    local n, cut = 0, nil
    for pos in s:gmatch("()[^\128-\191]") do n = n + 1; if n > max then cut = pos; break end end
    if cut then s = s:sub(1, cut - 1):gsub(" $", "") .. "…" end
  end
  return s
end
local function eventName(e) return cleanText(e.instance ~= "" and e.instance or e.name, 40) end
local function subtitle(e)
  local n = cleanText(e.name, 40)
  return (n ~= "" and n:lower() ~= (e.instance or ""):lower()) and n or nil
end

-- Estado de la ventana (lo usa también leave() para olvidar lo elegido).
local win, sel, wantAlt, pickSpec, wantIntent = nil, nil, false, nil, "y"
local function forget() pickSpec = nil; wantAlt = false; wantIntent = "y" end

-- Si cae en el mismo segundo que la anterior, la línea nueva tiene que ganar igual (la hora sube uno).
local function newer(line, cur)
  if cur and tonumber(split(line)[8]) <= cur.at then line = line:gsub("^(es1;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;)%d+", "%1" .. (cur.at + 1)) end
  return line
end

local function remember()
  local g = UnitGUID and UnitGUID("player")
  if g then store().mine[g] = UnitName("player") end
end

local function signUp(ev, spec, alt, intent)
  local e = store().defs[tostring(ev)] and parseEv(store().defs[tostring(ev)])
  if not e or e.state ~= "o" then say(T("closed")); return nil end
  local _, cls = UnitClass("player")
  local label, role = specLabel(cls, spec)
  if not role then say(T("noClass")); return nil end
  remember()
  local line = newer(buildSu(ev, spec, alt, "a", intent), mySignup(ev))
  local r = acceptSu(line)
  if r then send("S;" .. line); say(T("saved"):format(eventName(e), label)) end
  changed()
  return r
end

local function leave(ev)
  local cur = mySignup(ev)
  if not cur then return nil end
  local e = store().defs[tostring(ev)] and parseEv(store().defs[tostring(ev)])
  local line = newer(buildSu(ev, cur.spec, cur.alt, "x", cur.intent), cur)
  local r = acceptSu(line)
  if r then send("S;" .. line); say(T("left"):format(e and eventName(e) or tostring(ev))) end
  -- Al volver a anotarse se pregunta todo de nuevo (siempre hay doble spec): nada de lo elegido antes.
  if r and sel == ev then forget() end
  changed()
  return r
end

-- «No voy» (como el botón Ausencia de Discord): baja a este personaje y lo anota como ausente.
local function absent(ev)
  local e = store().defs[tostring(ev)] and parseEv(store().defs[tostring(ev)])
  if not e or e.state ~= "o" then say(T("closed")); return nil end
  local cur = mySignup(ev)
  local _, cls = UnitClass("player")
  local spec = (cur and cur.spec) or ((SPECS[cls] or {})[1] or {}).key
  if not spec then say(T("noClass")); return nil end
  remember()
  local line = newer(buildSu(ev, spec, false, "n", "y"), cur)
  local r = acceptSu(line)
  if r then send("S;" .. line); say(T("absentDone"):format(eventName(e))) end
  if r and sel == ev then forget() end
  changed()
  return r
end

-- Dónde estoy en un evento, mirando todo lo que se sabe: la línea de este personaje (aunque todavía no
-- haya llegado al sitio), la lista del sitio (anotado por Discord o la web) y los otros personajes de
-- la cuenta. kind: here (este personaje, con p = la persona en la lista del sitio, si está), pending,
-- other (otro personaje de la cuenta: name, p), absent, nil.
local function firstName(n) return ((n or ""):lower():match("^(%S+)")) or "" end
local function myStatus(e)
  local mine = mySignup(e.id)
  local me = firstName(UnitName("player"))
  local here
  for _, p in ipairs(e.people) do if firstName(p.name) == me then here = p end end
  -- Lo más nuevo manda: si me bajé o dije «no voy» acá después de la última versión del sitio, eso;
  -- si el sitio cambió después (me anoté por Discord o la web), lo del sitio.
  local localNewer = mine and mine.at >= e.changed
  if mine and mine.state == "n" and (localNewer or not here) then return { kind = "absent" } end
  if here and not (mine and mine.state == "x" and localNewer) then return { kind = "here", p = here, mine = mine } end
  if mine and mine.state == "a" then return { kind = "pending", mine = mine } end
  for _, n in ipairs(e.absent or {}) do if firstName(n) == me then return { kind = "absent" } end end
  local guid = UnitGUID and UnitGUID("player") or ""
  for g, name in pairs(store().mine) do
    if g ~= guid then
      local o = store().signups[e.id .. ":" .. g]
      local os = o and parseSu(o:gsub("^@[^;]+;", ""))
      if os and os.state == "a" then return { kind = "other", name = name, spec = os.spec, class = os.class } end
      for _, p in ipairs(e.people) do if firstName(p.name) == firstName(name) then return { kind = "other", name = p.name, p = p } end end
    end
  end
  return nil
end

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────
local WIN_W, WIN_H, ROW_H = 440, 470, 52
local refresh

local function fmtWhen(t) local d = date or os.date; return d("%d/%m %H:%M", t) end

local function copyBox(text)
  local U = ns.ui
  if not win.copy then
    win.copy = U.input(win, WIN_W - 24, 22, "")
    win.copy:SetPoint("BOTTOMLEFT", 12, 44)
    win.copy:SetScript("OnEscapePressed", function(self) self:ClearFocus(); self:Hide() end)
  end
  win.copy:SetText(text); win.copy:Show()
  if win.copy.SetFocus then win.copy:SetFocus() end
  if win.copy.HighlightText then win.copy:HighlightText() end
  say(T("copyHint"))
end

local function create()
  local U = ns.ui
  win = U.window("RebirthTrackEventsFrame", WIN_W, WIN_H, "", { point = { "CENTER", 0, 40 } })
  win.tip = U.font(win, "GameFontHighlightSmall", U.C.muted, "LEFT")
  win.tip:SetPoint("TOPLEFT", 12, win.top - 6); win.tip:SetSize(WIN_W - 140, 36)
  if win.tip.SetWordWrap then win.tip:SetWordWrap(true) end
  if win.tip.SetJustifyV then win.tip:SetJustifyV("MIDDLE") end
  if win.tip.SetMaxLines then win.tip:SetMaxLines(2) end
  win.copyBtn = U.button(win, "", "pri", function() copyBox(store().discord or DISCORD_URL) end)
  win.copyBtn:SetPoint("TOPRIGHT", -12, win.top - 13)
  U.hline(win, win.top - 48, 0)
  win.rows = {}
  for i = 1, 6 do
    local r = U.row(win, ROW_H, i)
    r:SetPoint("TOPLEFT", 1, win.top - 50 - (i - 1) * ROW_H); r:SetPoint("TOPRIGHT", -1, win.top - 50 - (i - 1) * ROW_H)
    -- Una línea cada texto, cortada con «…» si no entra: así nunca se pisan.
    r.t1 = U.font(r, "GameFontNormal", U.C.gold, "LEFT"); r.t1:SetPoint("TOPLEFT", 12, -9); r.t1:SetSize(WIN_W - 130, 16)
    r.t2 = U.font(r, "GameFontHighlightSmall", U.C.muted, "LEFT"); r.t2:SetPoint("TOPLEFT", 12, -29); r.t2:SetSize(WIN_W - 130, 14)
    for _, fs in ipairs({ r.t1, r.t2 }) do
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      if fs.SetMaxLines then fs:SetMaxLines(1) end
    end
    r.btn = U.button(r, "", "pri", function(self) sel = self.ev; forget(); refresh() end)
    r.btn:SetPoint("RIGHT", -12, 0)
    win.rows[i] = r
  end
  win.empty = U.font(win, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.empty:SetPoint("TOPLEFT", 12, win.top - 62); win.empty:SetWidth(WIN_W - 24)
  -- Detalle de un evento: «¿Cómo vas?», alternativo, anotarse/bajarse y la lista por rol.
  win.det = CreateFrame("Frame", nil, win)
  win.det:SetPoint("TOPLEFT", 0, win.top - 50); win.det:SetPoint("BOTTOMRIGHT", 0, 40)
  win.dTitle = U.font(win.det, "GameFontNormal", U.C.gold, "LEFT"); win.dTitle:SetPoint("TOPLEFT", 12, -6); win.dTitle:SetSize(WIN_W - 24, 16)
  if win.dTitle.SetWordWrap then win.dTitle:SetWordWrap(false) end
  win.dMe = U.font(win.det, "GameFontHighlightSmall", U.C.text, "LEFT"); win.dMe:SetPoint("TOPLEFT", 12, -26); win.dMe:SetWidth(WIN_W - 24)
  win.dHow = U.label(win.det, ""); win.dHow:SetPoint("TOPLEFT", 12, -48)
  win.specBtns = {}
  for i = 1, 4 do
    local b = U.button(win.det, "", nil, function(self) pickSpec = self.key; refresh() end, { w = math.floor((WIN_W - 30) / 2) })
    b:SetPoint("TOPLEFT", 12 + ((i - 1) % 2) * (math.floor((WIN_W - 30) / 2) + 6), -64 - math.floor((i - 1) / 2) * 26)
    win.specBtns[i] = b
  end
  -- Asistencia (como Raid-Helper): si ya estás anotado, tocar una la cambia en el momento.
  win.intentBtns = {}
  local iw = math.floor((WIN_W - 24 - 4 * 6) / 5)
  for i, k in ipairs({ "y", "l", "t", "b" }) do
    local b = U.button(win.det, "", nil, function(self)
      wantIntent = self.key
      local m = sel and mySignup(sel)
      if m and m.state == "a" and m.intent ~= self.key then signUp(sel, m.spec, m.alt, self.key) else refresh() end
    end, { w = iw })
    b.key = k
    b:SetPoint("TOPLEFT", 12 + (i - 1) * (iw + 6), -120)
    win.intentBtns[i] = b
  end
  win.absentBtn = U.button(win.det, "", "dng", function() if sel then absent(sel) end end, { w = iw })
  win.absentBtn:SetPoint("TOPLEFT", 12 + 4 * (iw + 6), -120)
  win.altBtn = U.button(win.det, "", "off", function() wantAlt = not wantAlt; refresh() end)
  win.altBtn:SetPoint("TOPLEFT", 12, -148)
  win.go = U.button(win.det, "", "pri", function() if sel and pickSpec then signUp(sel, pickSpec, wantAlt, wantIntent) end end)
  win.go:SetPoint("LEFT", win.altBtn, "RIGHT", 6, 0)
  win.leave = U.button(win.det, "", "dng", function() if sel then leave(sel) end end)
  win.leave:SetPoint("LEFT", win.go, "RIGHT", 6, 0)
  win.list = U.font(win.det, "GameFontHighlightSmall", U.C.text, "LEFT"); win.list:SetPoint("TOPLEFT", 12, -180); win.list:SetWidth(WIN_W - 24)
  if win.list.SetWordWrap then win.list:SetWordWrap(true) end
  if win.list.SetJustifyV then win.list:SetJustifyV("TOP") end
  -- El pie (con «Volver») solo existe en el detalle; en la lista no hay nada que poner ahí.
  local ft = U.footer(win, 36)
  win.foot = ft
  win.back = U.button(ft, "", nil, function() sel = nil; refresh() end)
  win.back:SetPoint("LEFT", 10, 0)
end

local function counts(e)
  local m, r = 0, 0
  for _, p in ipairs(e.people) do if p.spot == "m" or p.spot == "k" then local g = groupOf(p); if g == "MELEE" then m = m + 1 elseif g == "RANGED" then r = r + 1 end end end
  return ("%s %d/%d · %s %d/%d · %s %d/%d (%s)"):format(T("tanks"), e.counts[1], e.slots[1], T("healers"), e.counts[2], e.slots[2], T("dps"), e.counts[3], e.slots[3], T("mr"):format(m, r))
end

function refresh()
  if not win or not win:IsShown() then return end
  local U = ns.ui
  win.title:SetText(T("title"))
  win.tip:SetText(T("discordTip"))
  win.copyBtn:SetLabel(T("copy"))
  win.back:SetLabel(T("back"))
  local list = events()
  local e = sel and store().defs[tostring(sel)] and parseEv(store().defs[tostring(sel)])
  if sel and not e then sel = nil end
  win.det:SetShown(e and true or false); win.back:SetShown(e and true or false); win.foot:SetShown(e and true or false)
  win.empty:SetShown(not e and #list == 0); win.empty:SetText(T("none"))
  for i, r in ipairs(win.rows) do
    local ev = not e and list[i]
    r:SetShown(ev and true or false)
    if ev then
      local st = myStatus(ev)
      local sub = subtitle(ev)
      r.t1:SetText(eventName(ev) .. (sub and ("|cff" .. U.HEX.muted .. " · " .. sub .. "|r") or ""))
      r.t2:SetText(T("when"):format(fmtWhen(ev.starts), counts(ev)) .. (ev.state ~= "o" and (" · " .. T("closed")) or ""))
      r.btn.ev = ev.id
      r.btn:SetLabel((st and st.kind ~= "absent") and T("change") or T("signup"))
      r.btn:SetEnabled(ev.state == "o" or (st and true or false))
    end
  end
  if not e then return end
  local _, cls = UnitClass("player")
  local mine = mySignup(e.id)
  local st = myStatus(e)
  local signed = st and (st.kind == "here" or st.kind == "pending")
  -- Ya anotado: arranca con lo que tiene (rama, alternativo, asistencia) para poder cambiarlo.
  if signed and not pickSpec then
    local cur = (mine and mine.state == "a" and mine) or st.p
    pickSpec = cur.spec; wantAlt = (mine and mine.state == "a" and mine.alt) or (st.p and st.p.spot == "a") or false; wantIntent = cur.intent or "y"
  end
  win.dTitle:SetText(eventName(e) .. " · " .. fmtWhen(e.starts))
  local function spotOf(p) return (p.intent == "t" and p.spot ~= "k") and T("intent").t or (T("spot")[p.spot] or p.spot) end
  if not st then win.dMe:SetText(T("notSigned"))
  elseif st.kind == "here" then win.dMe:SetText(T("you"):format(specLabel(cls, st.p.spec) .. " · " .. spotOf(st.p) .. (st.p.intent == "l" and (" · " .. T("late")) or "")))
  elseif st.kind == "pending" then win.dMe:SetText(T("youPending"):format(T("you"):format(specLabel(cls, st.mine.spec))))
  elseif st.kind == "absent" then win.dMe:SetText(T("youAbsent"))
  else win.dMe:SetText(T("other"):format(st.name, st.p and spotOf(st.p) or T("spot").m)) end
  win.dHow:SetText(T("how"):upper())
  local specs = SPECS[cls] or {}
  for i, b in ipairs(win.specBtns) do
    local sp = specs[i]
    b:SetShown(sp and true or false)
    if sp then
      b.key = sp.key
      b:SetLabel(lang() == "en" and sp.en or sp.es)
      b:SetKind(pickSpec == sp.key and "on" or nil)
    end
  end
  win.altBtn:SetLabel((wantAlt and U.ICON.check or "") .. T("alt")); win.altBtn.tip = T("altTip")
  win.altBtn:SetKind(wantAlt and "on" or "off")
  win.go:SetLabel((signed and T("change") or T("signup")) .. (pickSpec and (": " .. specLabel(cls, pickSpec)) or ""))
  win.go:SetEnabled(e.state == "o" and pickSpec ~= nil)
  win.leave:SetLabel(T("leave")); win.leave:SetShown((mine and mine.state == "a" and true) or false)
  for _, b in ipairs(win.intentBtns) do
    b:SetLabel(T("intent")[b.key]); b.tip = T("intentTip")
    b:SetKind(wantIntent == b.key and "on" or nil); b:SetEnabled(e.state == "o")
  end
  win.absentBtn:SetLabel(T("absent")); win.absentBtn:SetEnabled(e.state == "o" and not (st and st.kind == "absent"))
  local lines = {}
  local function who(n, p, noSpot)
    local c = U.classOf(p.name)
    local cc = U.classColor(c)
    local tail = noSpot and "" or (" |cff" .. U.HEX.muted .. "(" .. (T("spot")[p.spot] or p.spot) .. ")|r")
    if p.intent == "l" then tail = tail .. " |cffffd100" .. T("late") .. "|r" end
    return ("|cff%s%d.|r %s|cff%02x%02x%02x%s|r%s"):format(U.HEX.muted, n, classTex(c), math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), p.name, tail)
  end
  -- Como el anuncio de Discord: tanques, sanadores, DPS melee y DPS a distancia, cada uno con su número de
  -- orden de llegada (la lista viene en el orden de la cola) y el ícono de la clase.
  for _, grp in ipairs({ { "TANK", "tanks" }, { "HEALING", "healers" }, { "MELEE", "melee" }, { "RANGED", "ranged" } }) do
    local names = {}
    for n, p in ipairs(e.people) do
      if groupOf(p) == grp[1] and not (p.intent == "t" and p.spot ~= "k") then names[#names + 1] = who(n, p) end
    end
    lines[#lines + 1] = "|cff" .. U.HEX.gold .. T(grp[2]) .. " (" .. #names .. ")|r: " .. (#names > 0 and table.concat(names, ", ") or "—")
  end
  -- Tentativos (no ocupan lugar) y los que no van.
  local tent = {}
  for n, p in ipairs(e.people) do if p.intent == "t" and p.spot ~= "k" then tent[#tent + 1] = who(n, p, true) end end
  if #tent > 0 then lines[#lines + 1] = "|cff" .. U.HEX.gold .. T("tentative") .. " (" .. #tent .. ")|r: " .. table.concat(tent, ", ") end
  if #(e.absent or {}) > 0 then lines[#lines + 1] = "|cff" .. U.HEX.muted .. T("absentTitle") .. " (" .. #e.absent .. "): " .. table.concat(e.absent, ", ") .. "|r" end
  win.list:SetText(T("people"):upper() .. "\n" .. table.concat(lines, "\n"))
end

function changed()
  pcall(refresh)
  if ns.refreshMain then ns.refreshMain() end
end

local function open()
  if not win then create() end
  loadWeb()
  win:Show()
  refresh()
end
ns.openEvents = open
-- Para el mosaico de la ventana principal: eventos abiertos en los que no estoy anotado.
ns.eventsBadge = function()
  local n = 0
  for _, e in ipairs(events()) do if e.state == "o" and not myStatus(e) then n = n + 1 end end
  return n
end

-- Al entrar: lo del sitio (Plans.lua) y pedirle a la guild lo que cambió.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
local greeted = false
f:SetScript("OnEvent", function(_, event)
  if event ~= "PLAYER_LOGIN" or greeted then return end
  greeted = true
  pcall(remember)
  C_Timer.After(12, function()
    pcall(loadWeb)
    send("G;" .. newest())
  end)
end)

-- Para las pruebas (tests/run.lua).
ns._events = { cleanText = cleanText, subtitle = subtitle, parseEv = parseEv, parseSu = parseSu, acceptEv = acceptEv, acceptSu = acceptSu, events = events, signUp = signUp, leave = leave,
  absent = absent, myStatus = myStatus, remember = remember,
  loadWeb = loadWeb, mySignup = mySignup, store = store, SPECS = SPECS, open = open, refresh = function() return refresh() end, win = function() return win end,
  -- Lo elegido en la ventana (para los tests): con argumentos lo fija, siempre lo devuelve.
  pick = function(ev, spec, alt) if ev ~= nil then sel, pickSpec, wantAlt = ev, spec, alt end return sel, pickSpec, wantAlt end }
