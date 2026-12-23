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
--       después: intención por persona (y voy · l tarde · t tentativo · b banca), los que no van y el id de cada inscripción
--   es1;evento;GUID;nombre;reino;CLASE;rama;hora;estado;alt;intención     estado: a anotado · x se bajó · n no va. alt: 1 = alternativo
--   ed1;evento;inscripción;acción;hora;GUID;nombre     decisión del GM/oficial desde el juego: c confirmar · b banca ·
--       d rechazar · r restablecer · u subir · w bajar · x quitar. El sitio la aplica si el personaje es de alguien que organiza.
--
-- RebirthTrackEvents (Plans.lua, lo escribe la app): { at, discord = link al canal, lines = { [versión] = { "ev1;…" } } }
-- RebirthTrackDB.eventsData = { defs = { [id] = "ev1;…" }, gone = { [id] = cambiado }, signups = { ["evento:GUID"] = "es1;…" } }
--   (las inscripciones de otros se guardan con «@remitente;» adelante, como las tiradas reenviadas)
--
-- Por el canal:
--   "A;ev1;…"  un evento (lo manda quien lo tiene más nuevo: la app escribió Plans.lua, o lo recibió)
--   "S;es1;…"  una inscripción (propia o reenviada)
--   "O;ed1;…"  una decisión del organizador (propia o reenviada)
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
    legend = "%s confirmado · (B) banca · (A) alternativo · (?) tentativo · %s tarde · clic en un nombre: opciones",
    more = "+%d más", whisper = "Susurrar", invite = "Invitar", cancel = "Cancelar",
    act = { c = "Confirmar", b = "A la banca", r = "Restablecer", u = "Subir", w = "Bajar", d = "Rechazar", x = "Quitar" },
    inviteK = "Invitar confirmados", inviteM = "Invitar titulares", inviteTip = "Invita a la banda a los de la lista que no están en tu grupo (arma la banda sola si hace falta).",
    inviting = "invitando a %d (%d esperan a que se arme la banda).", nobodyInvite = "no hay a quién invitar: ya están todos en el grupo.",
    notOfficer = "solo el GM y los oficiales pueden organizar el evento.", noId = "el sitio todavía no mandó esa inscripción: probá en un rato.",
    decided = "%s: %s. Viaja por la guild hasta alguien con la app y se aplica en el sitio y en Discord.",
    pendingTip = "Cambio hecho en el juego que todavía no llegó al sitio.",
    tipSpot = "Lugar: %s", tipIntent = "Asistencia: %s", tipClick = "Clic: susurrar, invitar%s",
    tipOrg = " y organizar",
    cal = "Crear en el calendario", calTip = "Crea el evento de guild en el calendario del juego, listo: nombre, día y hora, instancia, cupos y dónde anotarse. Solo el GM, los oficiales y el Dungeon Master.",
    calDone = "listo: %s quedó en el calendario de la guild (%s, hora del reino).", calDup = "%s ya está en el calendario de la guild ese día.",
    calNo = "este WoW no deja crear eventos de guild desde un addon.", calPast = "ese evento ya empezó.",
    calDesc = "Rebirth Track · Tanques %d · Sanadores %d · DPS %d. Anotate en Discord (#calendario-raids) o en rebirthknights.fun/raids/%d",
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
    legend = "%s confirmed · (B) bench · (A) alternate · (?) tentative · %s late · click a name: options",
    more = "+%d more", whisper = "Whisper", invite = "Invite", cancel = "Cancel",
    act = { c = "Confirm", b = "To bench", r = "Reset", u = "Move up", w = "Move down", d = "Decline", x = "Remove" },
    inviteK = "Invite confirmed", inviteM = "Invite main roster", inviteTip = "Invites the people on the list who aren't in your group (turns it into a raid if needed).",
    inviting = "inviting %d (%d wait for the raid to form).", nobodyInvite = "nobody to invite: they're all in the group.",
    notOfficer = "only the GM and officers can organize the event.", noId = "the site hasn't sent that sign-up yet: try again in a bit.",
    decided = "%s: %s. It travels through the guild to someone with the app and applies on the site and Discord.",
    pendingTip = "Change made in-game that hasn't reached the site yet.",
    tipSpot = "Spot: %s", tipIntent = "Attendance: %s", tipClick = "Click: whisper, invite%s",
    tipOrg = " and organize",
    cal = "Add to calendar", calTip = "Creates the guild event in the in-game calendar, ready: name, date and time, instance, slots and where to sign up. Only the GM, officers and the Dungeon Master.",
    calDone = "done: %s is in the guild calendar (%s, realm time).", calDup = "%s is already in the guild calendar that day.",
    calNo = "this WoW doesn't let addons create guild events.", calPast = "that event already started.",
    calDesc = "Rebirth Track · Tanks %d · Healers %d · DPS %d. Sign up on Discord (#calendario-raids) or at rebirthknights.fun/raids/%d"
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
  d.decisions = d.decisions or {} -- ["evento:inscripción:acción:hora:GUID"] = "ed1;…" (decisiones del organizador)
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
  -- Campo 13 (sitio 0.9.76+): el id de cada inscripción, para que el organizador decida desde acá.
  local ids = {}
  for x in (f[13] or ""):gmatch("[^,]+") do ids[#ids + 1] = tonumber(x) or 0 end
  for p in (f[10] or ""):gmatch("[^,]+") do
    local name, role, spec, spot = p:match("^([^:]+):(%a):([%a%-]+):(%a)$")
    if name then
      local i = intents:sub(#people + 1, #people + 1)
      local sid = ids[#people + 1]
      people[#people + 1] = { name = (name:gsub("_", " ")), role = ROLE_OF_WIRE[role] or "DPS", spec = spec, spot = spot, intent = (i ~= "" and i) or "y", sid = (sid and sid > 0) and sid or nil }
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
  ns.eventsRev = (ns.eventsRev or 0) + 1 -- (el índice de reservas del tooltip, Loot.lua)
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

-- Decisiones del organizador (ed1).
local ACTS = { c = true, b = true, d = true, r = true, u = true, w = true, x = true }
local function parseEd(line)
  local rest = tostring(line or ""):gsub("^@[^;]+;", "")
  local f = split(rest)
  if f[1] ~= "ed1" or #f < 7 then return nil end
  local ev, sid, at = tonumber(f[2]), tonumber(f[3]), tonumber(f[5])
  if not ev or not sid or sid <= 0 or not at or not ACTS[f[4]] or not f[6]:match("^Player%-") then return nil end
  return { line = rest, ev = ev, sid = sid, act = f[4], at = at, guid = f[6], name = f[7] }
end
local function edKey(r) return r.ev .. ":" .. r.sid .. ":" .. r.act .. ":" .. r.at .. ":" .. r.guid end
local function acceptEd(line)
  local r = parseEd(line)
  if not r then return nil end
  local d = store()
  if d.decisions[edKey(r)] then return nil end
  d.decisions[edKey(r)] = r.line
  return r
end
-- Las decisiones de un evento que el sitio todavía no reflejó (más nuevas que su versión), por hora.
local function pendingDecisions(e)
  local out = {}
  for _, line in pairs(store().decisions) do
    local r = parseEd(line)
    if r and r.ev == e.id and r.at >= e.changed then out[#out + 1] = r end
  end
  table.sort(out, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.line < b.line end)
  return out
end
local function pruneDecisions()
  local d, old = store(), time() - 3 * 86400
  for k, line in pairs(d.decisions) do
    local r = parseEd(line)
    if not r or r.at < old or not d.defs[tostring(r.ev)] then d.decisions[k] = nil end
  end
end
-- La lista con lo decidido en el juego encima (mientras el sitio no lo refleje): así el organizador ve
-- el cambio en el momento. Las marcadas quedan con pending = true.
local function withDecisions(e)
  local people = {}
  for i, p in ipairs(e.people) do local c = {}; for k, v in pairs(p) do c[k] = v end; people[i] = c end
  for _, r in ipairs(pendingDecisions(e)) do
    for i, p in ipairs(people) do
      if p.sid == r.sid then
        if r.act == "c" then p.spot = "k"
        elseif r.act == "b" then p.spot = "b"
        elseif r.act == "r" then p.spot = (p.spot == "a") and "a" or "m"
        elseif r.act == "d" or r.act == "x" then table.remove(people, i)
        elseif r.act == "u" and i > 1 then people[i], people[i - 1] = people[i - 1], p
        elseif r.act == "w" and i < #people then people[i], people[i + 1] = people[i + 1], p end
        p.pending = true
        break
      end
    end
  end
  return people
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
  -- Por la cola de atrás y, cuando le toca, solo si nadie lo mandó mientras tanto.
  local function later(msg, k)
    if not ns.sendBulk then send(msg); return end
    ns.sendBulk(function() if not (heard[k] and heard[k] >= asked) then return { msg } end end)
  end
  C_Timer.After(1 + math.random() * 5, function()
    local n = 0
    for _, e in ipairs(events()) do
      if e.changed > since and not (heard["A" .. e.id] and heard["A" .. e.id] >= asked) then
        later("A;" .. e.line, "A" .. e.id); n = n + 1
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
        later("S;" .. r.line, key); m = m + 1
        if m >= MAX_REPLY_SIGNUPS then break end
      end
    end
    -- Las decisiones del organizador que el sitio todavía no reflejó.
    local k = 0
    for _, e in ipairs(events()) do
      for _, r in ipairs(pendingDecisions(e)) do
        if k < MAX_REPLY_SIGNUPS and not (heard[edKey(r)] and heard[edKey(r)] >= asked) then later("O;" .. r.line, edKey(r)); k = k + 1 end
      end
    end
  end)
end

ns.onComm = ns.onComm or {}
ns.onComm.A = function(rest) local e = acceptEv(rest); if e then heard["A" .. e.id] = nowT(); changed() end end
ns.onComm.S = function(rest, sender) local r = acceptSu(rest, sender); if r then heard[r.ev .. ":" .. r.guid] = nowT(); changed() end end
ns.onComm.O = function(rest) local r = acceptEd(rest); if r then heard[edKey(r)] = nowT(); changed() end end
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
    if not listed[id] and e and e.changed <= (tonumber(src.at) or 0) then d.defs[id] = nil; d.gone[id] = e.changed; ns.eventsRev = (ns.eventsRev or 0) + 1 end
  end
  pruneDecisions()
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

local function firstName(n) return ((n or ""):lower():match("^(%S+)")) or "" end

-- El organizador (GM/oficiales) decide sobre una inscripción: viaja como ed1 por la guild y la sube la
-- app; el sitio valida que el personaje sea de alguien que organiza. Acá se ve en el momento.
local function decide(ev, sid, act)
  if not (ns.iAmOfficer and ns.iAmOfficer()) then say(T("notOfficer")); return nil end
  if not sid then say(T("noId")); return nil end
  if not ACTS[act] then return nil end
  local e = store().defs[tostring(ev)] and parseEv(store().defs[tostring(ev)])
  if not e then return nil end
  local line = table.concat({ "ed1", ev, sid, act, math.max(time(), e.changed), UnitGUID("player") or "", tok(UnitName("player")) }, ";")
  local r = acceptEd(line)
  if r then
    send("O;" .. line)
    local who
    for _, p in ipairs(e.people) do if p.sid == sid then who = p.name end end
    say(T("decided"):format(who or ("#" .. sid), T("act")[act]))
  end
  changed()
  return r
end

-- Invitar a la banda: los que no están en el grupo. Sin grupo, los primeros 4 (arma el grupo); cuando
-- no entran en el grupo, lo pasa a banda y sigue con el resto al actualizarse el grupo.
local inviteQueue, inviteAt = {}, 0
local function charName(full) return (tostring(full or ""):match("^(%S+)")) or "" end
local function inGroup(n)
  return (UnitInRaid and UnitInRaid(n)) or (UnitInParty and UnitInParty(n)) or firstName(n) == firstName(UnitName("player"))
end
local function inviteOne(n)
  local f = (C_PartyInfo and C_PartyInfo.InviteUnit) or rawget(_G, "InviteUnit")
  if f then pcall(f, n) end
end
local function pumpInvites()
  if #inviteQueue == 0 then return 0 end
  if time() - inviteAt > 180 then inviteQueue = {}; return 0 end
  local raid = IsInRaid and IsInRaid()
  local grouped = IsInGroup and IsInGroup()
  local room
  if raid then room = 40 - (GetNumGroupMembers and GetNumGroupMembers() or 0)
  elseif grouped then
    room = 5 - (GetNumGroupMembers and GetNumGroupMembers() or 1)
    if #inviteQueue > room and UnitIsGroupLeader and UnitIsGroupLeader("player") then
      local cv = (C_PartyInfo and C_PartyInfo.ConvertToRaid) or rawget(_G, "ConvertToRaid")
      if cv then pcall(cv) end
    end
  else room = 4 end
  local n = 0
  while n < room and #inviteQueue > 0 do
    local who = table.remove(inviteQueue, 1)
    if not inGroup(who) then inviteOne(who); n = n + 1 end
  end
  return n
end
local function invite(names)
  inviteQueue, inviteAt = {}, time()
  for _, full in ipairs(names) do
    local n = charName(full)
    if n ~= "" and not inGroup(n) then inviteQueue[#inviteQueue + 1] = n end
  end
  if #inviteQueue == 0 then say(T("nobodyInvite")); return 0 end
  local n = pumpInvites()
  say(T("inviting"):format(n, #inviteQueue))
  return n
end
local function inviteList(e, onlyConfirmed)
  local out = {}
  for _, p in ipairs(withDecisions(e)) do
    if p.spot == "k" or (not onlyConfirmed and p.spot == "m" and p.intent ~= "t") then out[#out + 1] = p.name end
  end
  return out
end
local function whisper(full)
  local n = charName(full)
  if ChatFrame_SendTell then ChatFrame_SendTell(n) elseif ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. n .. " ") end
end

-- Dónde estoy en un evento, mirando todo lo que se sabe: la línea de este personaje (aunque todavía no
-- haya llegado al sitio), la lista del sitio (anotado por Discord o la web) y los otros personajes de
-- la cuenta. kind: here (este personaje, con p = la persona en la lista del sitio, si está), pending,
-- other (otro personaje de la cuenta: name, p), absent, nil.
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
local WIN_W, WIN_H, ROW_H = 860, 640, 52
-- Lista por columnas (tanques, sanadores, melee, rango): filas por columna y alto de cada nombre.
local COL_ROWS, NAME_H = 14, 15
local COL_W = math.floor((WIN_W - 24 - 3 * 8) / 4)
local GROUPS = { { "TANK", "tanks", 1 }, { "HEALING", "healers", 2 }, { "MELEE", "melee", 3 }, { "RANGED", "ranged", 3 } }
local WATCH = "|TInterface\\Icons\\INV_Misc_PocketWatch_01:12:12|t"
local refresh

local function spotLabel(p) return (p.intent == "t" and p.spot ~= "k") and T("intent").t or (T("spot")[p.spot] or p.spot) end
local function fmtWhen(t) local d = date or os.date; return d("%d/%m %H:%M", t) end

-- ── Calendario del juego ─────────────────────────────────────────────────────────────────────
-- Un botón en el detalle crea el evento de guild (con inscripción) en el calendario del juego, listo:
-- nombre, día y hora (del reino), instancia, cupos y dónde anotarse. Solo el GM, los oficiales y quien
-- tenga un rango «Dungeon Master»; el juego además pide el permiso de rango para eventos de guild.
local function myRankName()
  local _, rank = (GetGuildInfo or function() end)("player")
  return tostring(rank or "")
end
local function canCalendar()
  local C = rawget(_G, "C_Calendar")
  if not (C and C.CreateGuildSignUpEvent and C.AddEvent and C.EventSetTitle and C.EventSetDate and C.EventSetTime) then return false end
  if ns.iAmOfficer and ns.iAmOfficer() then return true end
  local r = myRankName():lower()
  return r:find("dungeon master", 1, true) ~= nil or r == "dm"
end
ns._canCalendar = canCalendar
-- La hora del reino de un instante: el calendario usa la hora del servidor, no la de tu PC.
local function realmTime(t)
  local now = time()
  local D = rawget(_G, "C_DateAndTime")
  local c = D and D.GetCurrentCalendarTime and D.GetCurrentCalendarTime()
  local delta = 0
  if c and c.year then delta = time({ year = c.year, month = c.month, day = c.monthDay, hour = c.hour, min = c.minute, sec = 0 }) - now end
  return (date or os.date)("*t", t + math.floor(delta / 60 + 0.5) * 60)
end
local function norm(s) return tostring(s or ""):lower():gsub("[^%w\128-\255]", "") end
local function calendarTitle(e) return (eventName(e):sub(1, 31)) end
local function alreadyThere(C, title, d)
  if not (C.SetAbsMonth and C.GetNumDayEvents and C.GetDayEvent) then return false end
  pcall(C.SetAbsMonth, d.month, d.year)
  local ok, n = pcall(C.GetNumDayEvents, 0, d.day)
  for i = 1, (ok and tonumber(n)) or 0 do
    local ok2, ev = pcall(C.GetDayEvent, 0, d.day, i)
    if ok2 and type(ev) == "table" and norm(ev.title) == norm(title) then return true end
  end
  return false
end
local function createCalendarEvent(e)
  local C = rawget(_G, "C_Calendar")
  if not canCalendar() then say(C and T("notOfficer") or T("calNo")); return false end
  if e.starts <= time() then say(T("calPast")); return false end
  local d, title = realmTime(e.starts), calendarTitle(e)
  if alreadyThere(C, title, d) then say(T("calDup"):format(title)); return false end
  C.CreateGuildSignUpEvent()
  C.EventSetTitle(title)
  if C.EventSetDescription then C.EventSetDescription((T("calDesc"):format(e.slots[1], e.slots[2], e.slots[3], e.id)):sub(1, 255)) end
  local E = rawget(_G, "Enum") and Enum.CalendarEventType
  if C.EventSetType then pcall(C.EventSetType, (E and E.Raid) or 0) end
  -- El ícono de la instancia, si el juego la conoce por nombre.
  if C.EventGetTextures and C.EventSetTextureID and e.instance ~= "" then
    local ok, list = pcall(C.EventGetTextures, (E and E.Raid) or 0)
    for i, tex in ipairs(ok and list or {}) do
      if type(tex) == "table" and norm(tex.title) == norm(e.instance) then pcall(C.EventSetTextureID, i); break end
    end
  end
  C.EventSetDate(d.month, d.day, d.year)
  C.EventSetTime(d.hour, d.min)
  C.AddEvent()
  store().calendar = store().calendar or {}
  store().calendar[tostring(e.id)] = time()
  say(T("calDone"):format(title, ("%02d/%02d %02d:%02d"):format(d.day, d.month, d.hour, d.min)))
  return true
end
ns._createCalendarEvent = createCalendarEvent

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
  ns.ui.scalable(win, "events") -- se agranda/achica desde la esquina de abajo a la derecha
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
  -- Anotados en cuatro columnas, como el anuncio de Discord. Cada nombre es un botón: tooltip y clic con
  -- las opciones (susurrar, invitar y, para GM/oficiales, confirmar, banca, ordenar, rechazar, quitar).
  win.cols = {}
  for c, grp in ipairs(GROUPS) do
    local x = 12 + (c - 1) * (COL_W + 8)
    local col = { grp = grp }
    col.head = U.font(win.det, "GameFontNormalSmall", U.C.gold, "LEFT"); col.head:SetPoint("TOPLEFT", x, -182); col.head:SetSize(COL_W, 14)
    col.bar = U.bar(win.det, COL_W, 3); col.bar:SetPoint("TOPLEFT", x, -198)
    col.rows = {}
    for i = 1, COL_ROWS do
      local b = CreateFrame("Button", nil, win.det)
      b:SetSize(COL_W, NAME_H); b:SetPoint("TOPLEFT", x, -204 - (i - 1) * NAME_H)
      b.hl = U.fill(b, U.C.hover or { 0.15, 0.17, 0.22 }, 0, "BACKGROUND")
      b.fs = U.font(b, "GameFontHighlightSmall", U.C.text, "LEFT"); b.fs:SetPoint("LEFT", 2, 0); b.fs:SetWidth(COL_W - 4)
      if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
      if b.RegisterForClicks then b:RegisterForClicks("AnyUp") end
      b:SetScript("OnClick", function(self) if self.p then ns._eventsMenu(self, self.p) end end)
      b:SetScript("OnEnter", function(self)
        if self.hl.SetVertexColor then self.hl:SetVertexColor(0.15, 0.17, 0.22, 1) end
        if self.tipFn then self.tipFn(self) end
      end)
      b:SetScript("OnLeave", function(self) if self.hl.SetVertexColor then self.hl:SetVertexColor(0, 0, 0, 0) end; GameTooltip:Hide() end)
      col.rows[i] = b
    end
    win.cols[c] = col
  end
  win.legend = U.font(win.det, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.legend:SetPoint("TOPLEFT", 12, -208 - COL_ROWS * NAME_H); win.legend:SetWidth(WIN_W - 24)
  win.list = U.font(win.det, "GameFontHighlightSmall", U.C.text, "LEFT"); win.list:SetPoint("TOPLEFT", 12, -226 - COL_ROWS * NAME_H); win.list:SetWidth(WIN_W - 24)
  if win.list.SetWordWrap then win.list:SetWordWrap(true) end
  if win.list.SetJustifyV then win.list:SetJustifyV("TOP") end
  -- El pie (con «Volver») solo existe en el detalle; en la lista no hay nada que poner ahí.
  local ft = U.footer(win, 36)
  win.foot = ft
  win.back = U.button(ft, "", nil, function() sel = nil; refresh() end)
  win.back:SetPoint("LEFT", 10, 0)
  win.cal = U.button(ft, "", nil, function()
    local e = sel and store().defs[tostring(sel)] and parseEv(store().defs[tostring(sel)])
    if e then createCalendarEvent(e) end
  end)
  win.cal:SetPoint("LEFT", win.back, "RIGHT", 6, 0)
  -- GM/oficiales: invitar a la banda a los confirmados o a todos los titulares.
  local function inviteBtn(onlyK)
    return function()
      local e = sel and store().defs[tostring(sel)] and parseEv(store().defs[tostring(sel)])
      if e then invite(inviteList(e, onlyK)) end
    end
  end
  win.invM = U.button(ft, "", nil, inviteBtn(false)); win.invM:SetPoint("RIGHT", -10, 0)
  win.invK = U.button(ft, "", "pri", inviteBtn(true)); win.invK:SetPoint("RIGHT", win.invM, "LEFT", -6, 0)
end

-- Menú de un nombre (frame propio: los menús del juego cambian entre versiones).
local menu
local function menuItems(p)
  local items = {
    { T("whisper"), nil, function() whisper(p.name) end },
    { T("invite"), nil, function() invite({ p.name }) end },
  }
  if ns.iAmOfficer and ns.iAmOfficer() and p.sid then
    for _, a in ipairs({ "c", "b", "r", "u", "w", "d", "x" }) do
      local kind = (a == "c" and "pri") or ((a == "d" or a == "x") and "dng") or nil
      items[#items + 1] = { T("act")[a], kind, function() decide(sel, p.sid, a) end }
    end
  end
  items[#items + 1] = { T("cancel"), "off", function() end }
  return items
end
local function openMenu(anchor, p)
  local U = ns.ui
  if not menu then
    menu = CreateFrame("Frame", "RebirthTrackEventsMenu", UIParent)
    menu:SetFrameStrata("DIALOG"); menu:SetWidth(150)
    if menu.SetClampedToScreen then menu:SetClampedToScreen(true) end
    if menu.EnableMouse then menu:EnableMouse(true) end
    U.fill(menu, { 0.06, 0.07, 0.09 }, 0.98); U.edge(menu, U.C.border or { 0.3, 0.3, 0.3 }, 1)
    menu.title = U.font(menu, "GameFontNormalSmall", U.C.gold, "LEFT"); menu.title:SetPoint("TOPLEFT", 8, -7); menu.title:SetWidth(134)
    if menu.title.SetWordWrap then menu.title:SetWordWrap(false) end
    menu.btns = {}
    U.escClose(menu)
  end
  local items = menuItems(p)
  for i, it in ipairs(items) do
    local b = menu.btns[i]
    if not b then
      b = U.button(menu, "", nil, function(self) menu:Hide(); if self.fn then self.fn() end end, { w = 134, h = 20 })
      b:SetPoint("TOPLEFT", 8, -24 - (i - 1) * 22)
      menu.btns[i] = b
    end
    b.fn = it[3]; b:SetKind(it[2]); b:SetLabel(it[1]); b:Show()
  end
  for i = #items + 1, #menu.btns do menu.btns[i]:Hide() end
  menu.title:SetText(p.name)
  menu:SetHeight(30 + #items * 22)
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 4, 0)
  menu.p = p
  menu:Show()
  if menu.Raise then menu:Raise() end
end
ns._eventsMenu = openMenu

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
  local org = (e and ns.iAmOfficer and ns.iAmOfficer()) and true or false
  win.invK:SetShown(org); win.invM:SetShown(org)
  win.cal:SetShown((e and e.state ~= "x" and e.starts > time() and canCalendar()) and true or false)
  win.cal:SetLabel(T("cal")); win.cal.tip = T("calTip")
  win.invK:SetLabel(T("inviteK")); win.invM:SetLabel(T("inviteM")); win.invK.tip = T("inviteTip"); win.invM.tip = T("inviteTip")
  if menu and not e then menu:Hide() end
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
  local spotOf = spotLabel
  if not st then win.dMe:SetText(T("notSigned"))
  elseif st.kind == "here" then win.dMe:SetText(T("you"):format(specLabel(cls, st.p.spec) .. " · " .. spotOf(st.p) .. (st.p.intent == "l" and (" · " .. T("late")) or "")))
  elseif st.kind == "pending" then win.dMe:SetText(T("youPending"):format(T("you"):format(specLabel(cls, st.mine.spec))))
  elseif st.kind == "absent" then win.dMe:SetText(T("youAbsent"))
  else win.dMe:SetText(T("other"):format(st.name, st.p and spotOf(st.p) or T("spot").m)) end
  win.dHow:SetText(ns.ui.upper(T("how")))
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
  -- Columnas: cada una con su cupo (barra verde llena, ámbar si falta) y los nombres en el orden de la
  -- cola, con el número de llegada. Las marcas: ✓ confirmado, (B) banca, (A) alternativo, (?) tentativo,
  -- reloj = llega tarde; en cursiva/ámbar lo decidido en el juego que todavía no llegó al sitio.
  local people = withDecisions(e)
  local org = ns.iAmOfficer and ns.iAmOfficer()
  local mainCount = { TANK = 0, HEALING = 0, DPS = 0 }
  for _, p in ipairs(people) do if (p.spot == "m" or p.spot == "k") and p.intent ~= "t" then mainCount[p.role] = (mainCount[p.role] or 0) + 1 end end
  local function mark(p)
    local m = ""
    if p.spot == "k" then m = U.ICON.check
    elseif p.spot == "b" then m = "|cff" .. U.HEX.muted .. "(B)|r "
    elseif p.spot == "a" then m = "|cff" .. U.HEX.muted .. "(A)|r "
    elseif p.intent == "t" then m = "|cff" .. U.HEX.muted .. "(?)|r " end
    if p.intent == "l" then m = m .. WATCH .. " " end
    return m
  end
  local function tipFn(self)
    local p = self.p
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(p.name, 1, 1, 1)
    local c = U.classOf(p.name)
    GameTooltip:AddLine((specLabel(c, p.spec)), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(T("tipSpot"):format(spotLabel(p)), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(T("tipIntent"):format(T("intent")[p.intent] or p.intent), 0.8, 0.8, 0.8)
    if p.pending then GameTooltip:AddLine(T("pendingTip"), 0.94, 0.71, 0.31, true) end
    GameTooltip:AddLine(T("tipClick"):format((org and p.sid) and T("tipOrg") or ""), 0.55, 0.57, 0.62)
    GameTooltip:Show()
  end
  for _, col in ipairs(win.cols) do
    local key, label, slot = col.grp[1], col.grp[2], col.grp[3]
    local list = {}
    for n, p in ipairs(people) do if groupOf(p) == key then list[#list + 1] = { n = n, p = p } end end
    local have, cap = mainCount[key == "MELEE" and "DPS" or key == "RANGED" and "DPS" or key], e.slots[slot]
    if key == "MELEE" or key == "RANGED" then
      local inCol = 0
      for _, x in ipairs(list) do if (x.p.spot == "m" or x.p.spot == "k") and x.p.intent ~= "t" then inCol = inCol + 1 end end
      col.head:SetText(T(label) .. " |cff" .. U.HEX.text .. inCol .. "|r")
    else
      col.head:SetText(T(label) .. " |cff" .. U.HEX.text .. have .. (cap > 0 and ("/" .. cap) or "") .. "|r")
    end
    -- La barra de DPS es la misma en melee y rango (el cupo es de DPS).
    if cap > 0 then col.bar:Show(); col.bar:SetValue(have / cap, have >= cap and U.C.green or U.C.amber) else col.bar:Hide() end
    for i, b in ipairs(col.rows) do
      local x = list[i]
      if i == COL_ROWS and #list > COL_ROWS then
        b.p, b.tipFn = nil, nil
        b.fs:SetText("|cff" .. U.HEX.muted .. T("more"):format(#list - COL_ROWS + 1) .. "|r"); b:Show()
      elseif x then
        local p = x.p
        local cc = U.classColor(U.classOf(p.name))
        local name = ("|cff%02x%02x%02x%s|r"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), U.fullName(p.name))
        if p.pending then name = name .. "|cff" .. U.HEX.amber .. "*|r" end
        b.fs:SetText(("|cff%s%d|r %s%s"):format(U.HEX.muted, x.n, mark(p), name))
        b.p, b.tipFn = p, tipFn
        b:Show()
      else
        b.p, b.tipFn = nil, nil
        b:Hide()
      end
    end
  end
  win.legend:SetText(T("legend"):format(U.ICON.check, WATCH))
  local lines = {}
  if #(e.absent or {}) > 0 then lines[#lines + 1] = "|cff" .. U.HEX.muted .. T("absentTitle") .. " (" .. #e.absent .. "): " .. table.concat(e.absent, ", ") .. "|r" end
  win.list:SetText(table.concat(lines, "\n"))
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
f:RegisterEvent("GROUP_ROSTER_UPDATE")
local greeted = false
f:SetScript("OnEvent", function(_, event)
  if event == "GROUP_ROSTER_UPDATE" then pcall(pumpInvites); return end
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
  decide = decide, parseEd = parseEd, acceptEd = acceptEd, withDecisions = withDecisions, invite = invite, inviteList = inviteList, pumpInvites = pumpInvites, menuItems = function(p) return menuItems(p) end,
  loadWeb = loadWeb, mySignup = mySignup, store = store, SPECS = SPECS, open = open, refresh = function() return refresh() end, win = function() return win end,
  -- Lo elegido en la ventana (para los tests): con argumentos lo fija, siempre lo devuelve.
  pick = function(ev, spec, alt) if ev ~= nil then sel, pickSpec, wantAlt = ev, spec, alt end return sel, pickSpec, wantAlt end }
