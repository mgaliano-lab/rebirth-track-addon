local ADDON, ns = ...
ns = ns or {}

-- ── Banda (/rt banda) ────────────────────────────────────────────────────────────────────────
-- Lo de Method Raid Tools, a la manera de la casa:
--   Nota        nota por jefe (web o juego), tu parte resaltada; al empezar el jefe, cartel en pantalla.
--   Revisión    comida, frasco, elixires, buffs, encantamientos, durabilidad y listos de cada uno.
--   Enfriamientos  qué hechizos importantes se siguen y quién los tiene; barras flotantes.
--   Grupos      los 8 grupos, invitar (confirmados, titulares, por rango), ordenar, guardar y restaurar.
--   Asistencia  quién del evento está en la banda (la banca cuenta como presente).
-- Notas, disposiciones, hechizos seguidos y revisiones son datos compartidos (Shared.lua): viajan en
-- vivo por la guild y se federan a la web. Lo de la banda en el momento (mostrar la nota, pedir la
-- revisión, la cuenta del pull) va por el canal de la banda: "B;key", "C;", "R;…", "P;segundos".

local U = ns.ui
local C = U.C
local S = ns.shared
local COMM = "RTK1"

local TX = {
  es = {
    title = "Banda", tNote = "Nota", tCheck = "Revisión", tCds = "Enfriamientos", tGroups = "Grupos", tAtt = "Asistencia",
    nGeneral = "Nota general", secInst = "Para toda la instancia", secBosses = "Jefes", addBossBtn = "Agregar jefe", bossName = "Nombre del jefe",
    emptyBoss = "Este jefe todavía no tiene nota", emptyGen = "Todavía no hay nota general",
    emptyBody = "Escribí qué hace cada uno. Al empezar el jefe, cada jugador ve su parte resaltada arriba de la pantalla.",
    emptyRO = "Las notas las escriben el líder y los oficiales (en el juego o en la web).", writeNote = "Escribir nota", webShort = "En la web",
    hasNote = "con nota", noNoteL = "sin nota", whoEdits = "Editan el líder y los oficiales", marksShort = "Marcas",
    instTip = "Instancia: elegí de cuál ver las notas.", inParty = "%d en el grupo", solo = "sin grupo", youLead = "sos líder", youAssist = "sos ayudante",
    showTip = "Les muestra esta nota a todos en la banda: cada uno ve su parte resaltada.", showNeed = "Para mostrarla: tiene que haber nota, estar en grupo y ser líder u oficial.",
    marksTip = "Barra para poner marcas en los objetivos.",
    bosses = "Jefes", general = "General", noteOf = "Nota de %s", fromWeb = "de la web", editedBy = "editada por %s · %s",
    noNote = "Todavía no hay nota para este jefe.", yourPart = "Tu parte va resaltada. Al empezar el jefe aparece arriba de la pantalla.",
    showRaid = "Mostrar a la banda", edit = "Editar", save = "Guardar", cancel = "Cancelar", editWeb = "Editar en la web",
    onlyOfficers = "Solo el líder y los oficiales editan", addBoss = "Jefe nuevo…", overlay = "%s · tu parte", overlayAll = "%s · nota",
    webLink = "Las notas se editan en %s", ago = "hace %s", now = "recién",
    ready = "Listos", noFood = "Sin comida", noFlask = "Sin frasco", lowDur = "Durabilidad < 50%%", noAddon = "Sin addon",
    player = "Jugador", food = "Comida", flask = "Frasco", elix = "Elixires", buffs = "Buffs", ench = "Encant.", dur = "Durab.", rdy = "Listo",
    readyCheck = "Revisión de listos", checkNow = "Revisar ahora", warnMissing = "Avisar a los que les falta",
    yes = "sí", no = "no", wait = "espera", missingN = "%d falta", noAddonCell = "sin addon", checkedAgo = "revisado %s", buffsHidden = "El juego no deja ver los beneficios en este momento. Revisá de nuevo fuera de combate.",
    whisperMissing = "[Rebirth Track] Te falta: %s", missFood = "comida", missFlask = "frasco", missElix = "elixires", missBuffs = "buffs",
    missEnch = "encantamientos", missDur = "reparar (%d%%)", notInRaid = "No estás en una banda.",
    spell = "Hechizo", track = "Seguir", who = "Quién lo tiene", inRaid = "%d en la banda", showBars = "Barras flotantes", marks = "Barra de marcas",
    cdReady = "lista", cdUse = "en uso", cdsTitle = "Enfriamientos", clear = "Limpiar", pull = "Pull %d", readyBtn = "Listos",
    pullIn = "Pull en %d…", pullGo = "¡PULL!",
    event = "Evento", none = "No hay evento hoy.", counts = "%d confirmados, %d titulares, %d en la banca",
    group = "Grupo %d", empty = "— vacío —", bench = "Banca: %s",
    invConfirmed = "Invitar confirmados", invMain = "Invitar titulares", invRank = "Por rango: %s o más",
    sort = "Ordenar según el evento", saveLayout = "Guardar disposición", restore = "Restaurar: %s", noLayout = "Restaurar (no hay)",
    moveHint = "Clic en un nombre y después en otro (o en un lugar vacío) para moverlo · solo el líder y los ayudantes",
    notLeader = "Solo el líder o un ayudante mueve los grupos.", layoutSaved = "Disposición guardada para %s.",
    present = "presente", absent = "no está", benchP = "banca · presente", attCount = "%d de %d presentes", nEvents = "%d evento(s)", nPeople = "%d anotados",
    spot_k = "confirmado", spot_m = "titular", spot_b = "suplente", spot_a = "alternativa",
  },
  en = {
    title = "Raid", tNote = "Note", tCheck = "Check", tCds = "Cooldowns", tGroups = "Groups", tAtt = "Attendance",
    nGeneral = "General note", secInst = "For the whole instance", secBosses = "Bosses", addBossBtn = "Add boss", bossName = "Boss name",
    emptyBoss = "This boss has no note yet", emptyGen = "No general note yet",
    emptyBody = "Write what each one does. When the boss starts, every player sees their part highlighted on top of the screen.",
    emptyRO = "Notes are written by the leader and officers (in game or on the web).", writeNote = "Write note", webShort = "On the web",
    hasNote = "has note", noNoteL = "no note", whoEdits = "The leader and officers edit", marksShort = "Markers",
    instTip = "Instance: pick which one's notes to see.", inParty = "%d in the group", solo = "no group", youLead = "you lead", youAssist = "you assist",
    showTip = "Shows this note to everyone in the raid: each one sees their part highlighted.", showNeed = "To show it: there must be a note, you must be in a group and be the leader or an officer.",
    marksTip = "Bar to put markers on targets.",
    bosses = "Bosses", general = "General", noteOf = "%s note", fromWeb = "from the web", editedBy = "edited by %s · %s",
    noNote = "No note for this boss yet.", yourPart = "Your part is highlighted. When the boss starts it shows on top of the screen.",
    showRaid = "Show to the raid", edit = "Edit", save = "Save", cancel = "Cancel", editWeb = "Edit on the web",
    onlyOfficers = "Only the leader and officers edit", addBoss = "New boss…", overlay = "%s · your part", overlayAll = "%s · note",
    webLink = "Notes are edited at %s", ago = "%s ago", now = "just now",
    ready = "Ready", noFood = "No food", noFlask = "No flask", lowDur = "Durability < 50%%", noAddon = "No addon",
    player = "Player", food = "Food", flask = "Flask", elix = "Elixirs", buffs = "Buffs", ench = "Ench.", dur = "Dur.", rdy = "Ready",
    readyCheck = "Ready check", checkNow = "Check now", warnMissing = "Warn who's missing",
    yes = "yes", no = "no", wait = "waiting", missingN = "%d missing", noAddonCell = "no addon", checkedAgo = "checked %s", buffsHidden = "The game hides buffs right now. Check again out of combat.",
    whisperMissing = "[Rebirth Track] You're missing: %s", missFood = "food", missFlask = "flask", missElix = "elixirs", missBuffs = "buffs",
    missEnch = "enchants", missDur = "repair (%d%%)", notInRaid = "You're not in a raid.",
    spell = "Spell", track = "Track", who = "Who has it", inRaid = "%d in the raid", showBars = "Floating bars", marks = "Marker bar",
    cdReady = "ready", cdUse = "active", cdsTitle = "Cooldowns", clear = "Clear", pull = "Pull %d", readyBtn = "Ready",
    pullIn = "Pull in %d…", pullGo = "PULL!",
    event = "Event", none = "No event today.", counts = "%d confirmed, %d main, %d on the bench",
    group = "Group %d", empty = "— empty —", bench = "Bench: %s",
    invConfirmed = "Invite confirmed", invMain = "Invite main roster", invRank = "By rank: %s or higher",
    sort = "Sort by the event", saveLayout = "Save layout", restore = "Restore: %s", noLayout = "Restore (none)",
    moveHint = "Click a name and then another (or an empty slot) to move it · leader and assistants only",
    notLeader = "Only the leader or an assistant moves groups.", layoutSaved = "Layout saved for %s.",
    present = "present", absent = "missing", benchP = "bench · present", attCount = "%d of %d present", nEvents = "%d event(s)", nPeople = "%d signed up",
    spot_k = "confirmed", spot_m = "main", spot_b = "bench", spot_a = "alternate",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TX[l] or TX.es)[k] or TX.es[k] or k end
local function say(m) if ns.say then ns.say(m) else print(m) end end
local function hex(c, s) return ("|cff%s%s|r"):format(c, s) end
local WEB = "https://rebirthknights.fun/raids/notas"

local function db()
  local d = ns.db and ns.db() or {}
  d.raid = d.raid or {}
  d.raid.bosses = d.raid.bosses or {}
  return d.raid
end
local function call(fn, ...) if type(fn) == "function" then local ok, a, b, c = pcall(fn, ...); if ok then return a, b, c end end end
local function G(name) return rawget(_G, name) end
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end
local function first(n) return (short(n):match("^(%S+)") or short(n)) end
local function lower(s) return tostring(s or ""):lower() end
local function ago(at)
  local d = time() - (at or 0)
  if d < 60 then return T("now") end
  local s = d < 3600 and (math.floor(d / 60) .. " min") or d < 86400 and (math.floor(d / 3600) .. " h") or (math.floor(d / 86400) .. " d")
  return T("ago"):format(s)
end

-- ── Banda: quiénes ───────────────────────────────────────────────────────────────────────────
local function inRaid() return (call(G("IsInRaid")) and true) or false end
local function inGroup() return (call(G("IsInGroup")) and true) or false end
local function canLead()
  return (call(G("UnitIsGroupLeader"), "player") or call(G("UnitIsGroupAssistant"), "player")) and true or false
end
-- { name, unit, class, subgroup, index, online }
local function roster()
  local out = {}
  if inRaid() and G("GetRaidRosterInfo") then
    for i = 1, call(G("GetNumGroupMembers")) or 0 do
      local name, _, subgroup, _, _, class, _, online = GetRaidRosterInfo(i)
      if name then out[#out + 1] = { name = name, unit = "raid" .. i, class = class, subgroup = subgroup or 1, index = i, online = online } end
    end
  elseif inGroup() then
    local _, cls = UnitClass("player")
    out[1] = { name = UnitName("player"), unit = "player", class = cls, subgroup = 1, index = 0, online = true }
    for i = 1, 4 do
      local u = "party" .. i
      if call(G("UnitExists"), u) then local _, c = UnitClass(u); out[#out + 1] = { name = call(G("GetUnitName"), u, true) or UnitName(u), unit = u, class = c, subgroup = 1, index = 0, online = true } end
    end
  end
  return out
end
local function chan() return inRaid() and "RAID" or (inGroup() and "PARTY" or nil) end
-- Retail (12.0) y WoW Forever restringen a los addons: no pueden pedir el registro de combate
-- (registrarlo da ADDON_ACTION_FORBIDDEN) y no mandan mensajes de addon durante un jefe.
local RESTRICTED = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1) or WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18)
local function raidSend(msg)
  local c = chan()
  if not c then return end
  if RESTRICTED and IsEncounterInProgress and IsEncounterInProgress() then return end
  if C_ChatInfo and C_ChatInfo.SendAddonMessage then pcall(C_ChatInfo.SendAddonMessage, COMM, msg, c)
  elseif G("SendAddonMessage") then pcall(SendAddonMessage, COMM, msg, c) end
end

-- ── Instancia y jefes ────────────────────────────────────────────────────────────────────────
local function currentInstance()
  local name, kind = call(G("GetInstanceInfo"))
  if name and (kind == "raid" or kind == "party") then return name end
  return nil
end
local selInstance, selBoss
local function instances()
  local seen, out = {}, {}
  local function add(n) if n and n ~= "" and not seen[n] then seen[n] = true; out[#out + 1] = n end end
  add(currentInstance())
  for _, e in ipairs(ns._events and ns._events.events() or {}) do add(e.instance) end
  for _, r in ipairs(S.list("bn")) do add(r.key:match("^(.-)|")) end
  for n in pairs(db().bosses) do add(n) end
  return out
end
local function bossesOf(inst)
  local seen, out = { [""] = true }, { "" }
  for _, r in ipairs(S.list("bn", inst .. "|")) do local b = r.key:sub(#inst + 2); if not seen[b] then seen[b] = true; out[#out + 1] = b end end
  for _, b in ipairs(db().bosses[inst] or {}) do if not seen[b] then seen[b] = true; out[#out + 1] = b end end
  table.sort(out, function(a, b) if a == "" then return b ~= "" end if b == "" then return false end return a < b end)
  return out
end
local function rememberBoss(inst, boss)
  if not inst or not boss or boss == "" then return end
  local list = db().bosses[inst] or {}
  for _, b in ipairs(list) do if b == boss then return end end
  list[#list + 1] = boss; db().bosses[inst] = list
end
local function noteKey(inst, boss) return (inst or "") .. "|" .. (boss or "") end

-- Líneas de la nota que me tocan: las que me nombran (nombre de pila o completo).
local function myLines(text)
  local me, out = lower(first(UnitName("player"))), {}
  for line in (tostring(text or "") .. "\n"):gmatch("([^\n]*)\n") do
    if me ~= "" and lower(line):find(me, 1, true) then out[#out + 1] = line end
  end
  return out
end
local function highlight(text)
  local me, out = lower(first(UnitName("player"))), {}
  for line in (tostring(text or "") .. "\n"):gmatch("([^\n]*)\n") do
    local l = line:gsub("|", "||")
    if me ~= "" and lower(line):find(me, 1, true) then l = hex(U.HEX.gold, U.ICON.play .. " " .. l)
    elseif line:match("^%s*[%u%d][%u%d%s%(%)%–%-%%]+:?%s*$") or line:match("^#") then l = hex(U.HEX.muted, l) end
    out[#out + 1] = l
  end
  return table.concat(out, "\n")
end

-- ── Cartel en pantalla ───────────────────────────────────────────────────────────────────────
local overlay
local function createOverlay()
  local o = CreateFrame("Frame", "RebirthTrackNoteOverlay", UIParent)
  o:SetSize(340, 120); o:SetFrameStrata("HIGH")
  local p = db().overlayPos or { "TOP", 0, -120 }
  o:SetPoint(p[1], UIParent, p[1], p[2], p[3])
  o:SetMovable(true); o:EnableMouse(true); o:RegisterForDrag("LeftButton"); o:SetClampedToScreen(true)
  o:SetScript("OnDragStart", o.StartMoving)
  o:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local a, _, _, x, y = self:GetPoint(1); db().overlayPos = { a or "TOP", x or 0, y or 0 }
  end)
  U.fill(o, C.bg, 0.82); U.edge(o, C.border, 1)
  o.title = U.font(o, "GameFontNormal", C.gold, "LEFT"); o.title:SetPoint("TOPLEFT", 10, -8)
  o.close = U.iconButton(o, 18, "×", function() o:Hide() end); o.close:SetPoint("TOPRIGHT", -4, -4)
  o.text = U.font(o, "GameFontHighlight", C.text, "LEFT"); o.text:SetPoint("TOPLEFT", 10, -28); o.text:SetWidth(320)
  if o.text.SetJustifyV then o.text:SetJustifyV("TOP") end
  o:Hide()
  return o
end
local function showOverlay(title, lines)
  if #lines == 0 then return false end
  overlay = overlay or createOverlay()
  overlay.title:SetText(title)
  local shown = {}
  for i = 1, math.min(#lines, 10) do shown[i] = (lines[i]:gsub("|", "||")) end
  overlay.text:SetText(table.concat(shown, "\n"))
  overlay:SetHeight(40 + 14 * #shown)
  overlay:Show()
  return true
end
local function showNote(inst, boss, all)
  local r = S.get("bn", noteKey(inst, boss))
  if not r then return false end
  local lines = all and {} or myLines(r.data)
  if all then for line in (r.data .. "\n"):gmatch("([^\n]*)\n") do if line ~= "" then lines[#lines + 1] = line end end end
  local label = boss ~= "" and boss or inst
  return showOverlay((all and T("overlayAll") or T("overlay")):format(label), lines)
end

-- ── Revisión ─────────────────────────────────────────────────────────────────────────────────
local BUFF_GROUPS = {
  { "fortitude", "entereza" }, { "mark of the wild", "gift of the wild", "marca de lo salvaje", "don de lo salvaje" },
  { "arcane intellect", "arcane brilliance", "intelecto arcano", "luminosidad arcana" }, { "divine spirit", "prayer of spirit", "espíritu divino", "rezo de espíritu" },
  { "shadow protection", "protección contra las sombras" }, { "blessing of", "bendición" },
}
local FOOD = { "well fed", "bien alimentad", "alimentado" }
local FLASK = { "flask", "frasco" }
local ELIXIR = { "elixir", "spirit of zanza", "espíritu de zanza", "juju", "firewater", "agua de fuego", "rage of ages", "furia de los siglos", "scorpok", "mageblood", "sangre de mago", "troll" }
local ENCH_SLOTS = { 1, 3, 5, 7, 8, 9, 10, 15, 16 }
-- nil = no se pueden leer: en Forever y Retail, en combate los beneficios son «secretos» y pedirlos da error.
local function readAuras(unit)
  local out = {}
  for i = 1, 40 do
    local name
    if C_UnitAuras and C_UnitAuras.GetBuffDataByIndex then
      local a = C_UnitAuras.GetBuffDataByIndex(unit, i); name = a and a.name
    elseif G("UnitBuff") then name = UnitBuff(unit, i) end
    if U.secret(name) then return nil end
    if not name then break end
    out[#out + 1] = lower(name)
  end
  return out
end
local function auras(unit)
  local ok, out = pcall(readAuras, unit)
  return ok and out or nil
end
local function hasAny(list, words)
  local n = 0
  for _, a in ipairs(list) do for _, w in ipairs(words) do if a:find(w, 1, true) then n = n + 1; break end end end
  return n
end
-- Lo que se ve desde afuera (sirve también para los que no tienen el addon).
local function buffCheck(unit)
  local a = auras(unit)
  if not a then return { unknown = true } end
  local buffs = 0
  for _, grp in ipairs(BUFF_GROUPS) do if hasAny(a, grp) > 0 then buffs = buffs + 1 end end
  return { food = hasAny(a, FOOD) > 0, flask = hasAny(a, FLASK) > 0, elix = hasAny(a, ELIXIR), buffs = buffs }
end
local function selfCheck()
  local r = buffCheck("player")
  local missing = 0
  for _, slot in ipairs(ENCH_SLOTS) do
    local link = call(G("GetInventoryItemLink"), "player", slot)
    local ench = link and tostring(link):match("item:%d+:(%d*)")
    if link and (ench == nil or ench == "" or ench == "0") then missing = missing + 1 end
  end
  local lo = 100
  for slot = 1, 18 do
    local cur, max = call(G("GetInventoryItemDurability"), slot)
    if cur and max and max > 0 then lo = math.min(lo, math.floor(cur * 100 / max)) end
  end
  r.ench, r.dur = missing, lo
  return r
end
local function encode(r) return table.concat({ r.food and 1 or 0, r.flask and 1 or 0, r.elix or 0, r.buffs or 0, r.ench or 0, r.dur or 100, r.ready or "" }, ",") end
local function decode(s, hidden)
  local f = {}
  for v in (tostring(s or "") .. ","):gmatch("([^,]*),") do f[#f + 1] = v end
  if #f < 6 then return nil end
  if hidden then return { unknown = true, ench = tonumber(f[5]) or 0, dur = tonumber(f[6]) or 100, ready = f[7] ~= "" and f[7] or nil, addon = true } end
  return { food = f[1] == "1", flask = f[2] == "1", elix = tonumber(f[3]) or 0, buffs = tonumber(f[4]) or 0, ench = tonumber(f[5]) or 0, dur = tonumber(f[6]) or 100, ready = f[7] ~= "" and f[7] or nil, addon = true }
end
local checks, readyState, checkedAt = {}, {}, nil
local function today() return date("%Y%m%d") end
local savedCheck = 0
local function saveMyCheck(r)
  if r.unknown then return end
  if time() - savedCheck < 600 then return end
  savedCheck = time()
  S.put("rv", today() .. "|" .. S.myName(), table.concat({ r.food and 1 or 0, r.flask and 1 or 0, r.elix, r.buffs .. "/6", r.ench, r.dur, readyState[short(UnitName("player"))] or "" }, "\t"))
end
local refresh
local function answerCheck()
  local r = selfCheck()
  r.ready = readyState[short(UnitName("player"))]
  checks[short(UnitName("player"))] = r; r.addon = true
  raidSend((r.unknown and "N;" or "R;") .. encode(r)) -- N: no pudo leer sus beneficios (los addons viejos la ignoran)
  saveMyCheck(r)
end
local function requestCheck()
  checkedAt = time()
  for _, m in ipairs(roster()) do
    local k = short(m.name)
    if not (checks[k] and checks[k].addon) then local b = buffCheck(m.unit); b.addon = false; checks[k] = b end
  end
  raidSend("C;")
  answerCheck()
  if refresh then refresh() end
end
local function missingOf(r)
  local out = {}
  if not r then return out end
  if not r.unknown then
    if not r.food then out[#out + 1] = T("missFood") end
    if not r.flask then out[#out + 1] = T("missFlask") end
    if (r.elix or 0) < 1 then out[#out + 1] = T("missElix") end
    if (r.buffs or 0) < 4 then out[#out + 1] = T("missBuffs") end
  end
  if r.addon and (r.ench or 0) > 0 then out[#out + 1] = T("missEnch") end
  if r.addon and (r.dur or 100) < 50 then out[#out + 1] = T("missDur"):format(r.dur) end
  return out
end
local function warnMissing()
  for _, m in ipairs(roster()) do
    local miss = missingOf(checks[short(m.name)])
    if #miss > 0 and short(m.name) ~= short(UnitName("player")) then
      call(G("SendChatMessage"), T("whisperMissing"):format(table.concat(miss, ", ")), "WHISPER", nil, m.name)
    end
  end
end

-- ── Enfriamientos ────────────────────────────────────────────────────────────────────────────
local SPELLS = {
  { key = "rebirth", ids = { 20484, 20739, 20742, 20747, 20748 }, cd = 1800, class = "DRUID", es = "Resurrección en combate", en = "Battle res" },
  { key = "innervate", ids = { 29166 }, cd = 360, class = "DRUID", es = "Estimular", en = "Innervate" },
  { key = "bop", ids = { 1022, 5599, 10278 }, cd = 300, class = "PALADIN", es = "Bendición de protección", en = "Blessing of Protection" },
  { key = "loh", ids = { 633, 2800, 10310 }, cd = 3600, class = "PALADIN", es = "Imposición de manos", en = "Lay on Hands" },
  { key = "di", ids = { 19752 }, cd = 3600, class = "PALADIN", es = "Intervención divina", en = "Divine Intervention" },
  { key = "shieldwall", ids = { 871 }, cd = 1800, class = "WARRIOR", es = "Muro de escudo", en = "Shield Wall" },
  { key = "laststand", ids = { 12975 }, cd = 600, class = "WARRIOR", es = "Último recurso", en = "Last Stand" },
  { key = "chshout", ids = { 1161 }, cd = 600, class = "WARRIOR", es = "Grito desafiante", en = "Challenging Shout" },
  { key = "chroar", ids = { 5209 }, cd = 600, class = "DRUID", es = "Rugido desafiante", en = "Challenging Roar" },
  { key = "soulstone", ids = { 20707, 20762, 20763, 20764, 20765 }, cd = 1800, class = "WARLOCK", es = "Piedra de alma", en = "Soulstone" },
  { key = "pi", ids = { 10060 }, cd = 180, class = "PRIEST", es = "Infusión de poder", en = "Power Infusion" },
  { key = "fearward", ids = { 6346 }, cd = 30, class = "PRIEST", es = "Resguardo contra el miedo", en = "Fear Ward" },
  { key = "tranq", ids = { 740, 8918, 9862, 9863 }, cd = 300, class = "DRUID", es = "Tranquilidad", en = "Tranquility" },
  { key = "manatide", ids = { 16190 }, cd = 300, class = "SHAMAN", es = "Tótem de marea de maná", en = "Mana Tide Totem" },
  { key = "evocation", ids = { 12051 }, cd = 480, class = "MAGE", es = "Evocación", en = "Evocation" },
}
local DEFAULT_TRACK = { rebirth = true, innervate = true, bop = true, shieldwall = true, soulstone = true }
local spellByName, spellById = {}, {}
local function indexSpells()
  for _, s in ipairs(SPELLS) do
    for _, id in ipairs(s.ids) do
      spellById[id] = s
      local n = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (G("GetSpellInfo") and GetSpellInfo(id))
      if n then spellByName[lower(n)] = s end
    end
    spellByName[lower(s.en)] = spellByName[lower(s.en)] or s
    spellByName[lower(s.es)] = spellByName[lower(s.es)] or s
  end
end
local function spellLabel(s) return (ns.lang and ns.lang() == "en") and s.en or s.es end
local function tracked()
  local r = S.get("cs", "list")
  if not r then return DEFAULT_TRACK end
  local out = {}
  for k in r.data:gmatch("[^,]+") do out[k] = true end
  return out
end
local function setTracked(key, on)
  local t = {}
  for k in pairs(tracked()) do t[k] = true end
  t[key] = on or nil
  local list = {}
  for _, s in ipairs(SPELLS) do if t[s.key] then list[#list + 1] = s.key end end
  return S.put("cs", "list", table.concat(list, ","))
end
local cdUsed = {} -- [spellKey][nombre] = { at, dur }
local function onCast(srcName, spellId, spellName)
  local s = (spellId and spellById[spellId]) or spellByName[lower(spellName)]
  if not s or not srcName then return end
  cdUsed[s.key] = cdUsed[s.key] or {}
  cdUsed[s.key][short(srcName)] = time()
end
local function cdRows()
  local out, members = {}, roster()
  local tr = tracked()
  for _, s in ipairs(SPELLS) do
    if tr[s.key] then
      local who = {}
      for _, m in ipairs(members) do
        if m.class == s.class then
          local at = cdUsed[s.key] and cdUsed[s.key][short(m.name)]
          local left = at and (at + s.cd - time()) or 0
          who[#who + 1] = { name = m.name, class = m.class, left = left > 0 and left or 0 }
        end
      end
      table.sort(who, function(a, b) if a.left ~= b.left then return a.left < b.left end return a.name < b.name end)
      out[#out + 1] = { spell = s, who = who }
    end
  end
  return out
end
local function mmss(s) return ("%d:%02d"):format(math.floor(s / 60), s % 60) end

local bars
local function createBars()
  local b = U.window("RebirthTrackCooldowns", 230, 80, T("cdsTitle"), { point = db().barsPos or { "RIGHT", -60, 60 }, noEsc = true,
    onMoved = function(self) local a, _, _, x, y = self:GetPoint(1); db().barsPos = { a, x, y } end,
    onClose = function() db().barsShown = false end })
  b:SetFrameStrata("MEDIUM")
  b.lines = {}
  local acc = 0
  b:SetScript("OnUpdate", function(self, el) acc = acc + (el or 0); if acc >= 0.5 then acc = 0; self.Update() end end)
  function b.Update()
    local y, i = b.top - 6, 0
    for _, row in ipairs(cdRows()) do
      i = i + 1
      local h = b.lines[i] or U.font(b, "GameFontNormalSmall", C.muted, "LEFT"); b.lines[i] = h
      h:ClearAllPoints(); h:SetPoint("TOPLEFT", 8, y); h:SetText(U.upper(spellLabel(row.spell))); h:Show()
      y = y - 14
      for _, w in ipairs(row.who) do
        i = i + 1
        local fs = b.lines[i] or U.font(b, "GameFontHighlightSmall", C.text, "LEFT"); b.lines[i] = fs
        fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 14, y); fs:SetWidth(200)
        local cc = U.classColor(w.class)
        local state = w.left > 0 and hex(U.HEX.amber, mmss(w.left)) or hex(U.HEX.green, T("cdReady"))
        fs:SetText(("|cff%02x%02x%02x%s|r  %s"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), w.name, state)); fs:Show()
        y = y - 14
      end
      y = y - 4
    end
    for j = i + 1, #b.lines do b.lines[j]:Hide() end
    b:SetHeight(math.max(60, -y + 8))
  end
  return b
end
local function toggleBars(on)
  bars = bars or createBars()
  if on == nil then on = not bars:IsShown() end
  db().barsShown = on
  bars:SetShown(on)
  if on then bars.Update() end
end

-- ── Marcas y pull ────────────────────────────────────────────────────────────────────────────
local marks
local countdown
local function showCountdown(n)
  countdown = countdown or (function()
    local f = CreateFrame("Frame", nil, UIParent); f:SetSize(200, 80); f:SetPoint("CENTER", 0, 160)
    f.fs = U.font(f, "GameFontNormalHuge", C.gold, "CENTER"); f.fs:SetPoint("CENTER")
    f:Hide(); return f
  end)()
  local left = n
  countdown:Show()
  local function tick()
    countdown.fs:SetText(left > 0 and T("pullIn"):format(left) or T("pullGo"))
    if left < 0 then countdown:Hide(); return end
    left = left - 1
    C_Timer.After(1, tick)
  end
  tick()
end
local function pull(n)
  n = n or 10
  if C_PartyInfo and C_PartyInfo.DoCountdown then pcall(C_PartyInfo.DoCountdown, n) end
  raidSend("P;" .. n)
  showCountdown(n)
  if inRaid() and canLead() then
    call(G("SendChatMessage"), T("pullIn"):format(n), "RAID_WARNING")
    for _, at in ipairs({ 5, 3, 2, 1 }) do C_Timer.After(n - at, function() call(G("SendChatMessage"), T("pullIn"):format(at), "RAID_WARNING") end) end
  end
end
local function clearMarks()
  for _, m in ipairs(roster()) do if call(G("GetRaidTargetIndex"), m.unit) then call(G("SetRaidTarget"), m.unit, 0) end end
  if call(G("GetRaidTargetIndex"), "target") then call(G("SetRaidTarget"), "target", 0) end
end
local function createMarks()
  local f = CreateFrame("Frame", "RebirthTrackMarks", UIParent)
  f:SetSize(8 * 26 + 190, 34); f:SetFrameStrata("MEDIUM")
  local p = db().marksPos or { "TOP", 0, -60 }
  f:SetPoint(p[1], UIParent, p[1], p[2], p[3])
  f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetClampedToScreen(true)
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); local a, _, _, x, y = self:GetPoint(1); db().marksPos = { a, x, y } end)
  U.fill(f, C.bg, 0.9); U.edge(f, C.border, 1)
  for i = 1, 8 do
    local b = CreateFrame("Button", nil, f)
    b:SetSize(22, 22); b:SetPoint("LEFT", 6 + (i - 1) * 26, 0)
    local t = b:CreateTexture(nil, "ARTWORK"); t:SetAllPoints(b); t:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. i)
    if b.RegisterForClicks then b:RegisterForClicks("AnyUp") end
    b:SetScript("OnClick", function(_, btn) call(G("SetRaidTarget"), btn == "RightButton" and "mouseover" or "target", i) end)
  end
  local x = 6 + 8 * 26 + 4
  local clear = U.button(f, T("clear"), nil, clearMarks); clear:SetPoint("LEFT", x, 0); x = x + clear:GetWidth() + 4
  local pb = U.button(f, T("pull"):format(10), "pri", function() pull(10) end); pb:SetPoint("LEFT", x, 0); x = x + pb:GetWidth() + 4
  local rb = U.button(f, T("readyBtn"), nil, function() call(G("DoReadyCheck")) end); rb:SetPoint("LEFT", x, 0); x = x + rb:GetWidth() + 4
  local cl = U.iconButton(f, 20, "×", function() f:Hide(); db().marksShown = false end); cl:SetPoint("LEFT", x, 0)
  f:SetWidth(x + 26)
  return f
end
local function toggleMarks(on)
  marks = marks or createMarks()
  if on == nil then on = not marks:IsShown() end
  db().marksShown = on
  marks:SetShown(on)
end

-- ── Grupos ───────────────────────────────────────────────────────────────────────────────────
local function todayEvent()
  local now = time()
  local best
  for _, e in ipairs(ns._events and ns._events.events() or {}) do
    if math.abs(e.starts - now) < 18 * 3600 and (not best or math.abs(e.starts - now) < math.abs(best.starts - now)) then best = e end
  end
  return best
end
local function eventPeople(e)
  if not e then return {} end
  return (ns._events.withDecisions and ns._events.withDecisions(e)) or e.people or {}
end
-- Disposición deseada a partir del evento: tanques y sanadores repartidos, la banca al grupo 8.
local function layoutFromEvent(e, members)
  local want, byRole = {}, { TANK = {}, HEALING = {}, DPS = {} }
  local present = {}
  for _, m in ipairs(members) do present[lower(short(m.name))] = m end
  local bench = {}
  for _, p in ipairs(eventPeople(e)) do
    local m = present[lower(short(p.name))] or present[lower(first(p.name))]
    if m then
      if p.spot == "b" or p.spot == "a" then bench[#bench + 1] = m.name
      else table.insert(byRole[p.role] or byRole.DPS, m.name) end
      present[lower(short(p.name))], present[lower(first(p.name))] = nil, nil
    end
  end
  for _, m in pairs(present) do table.insert(byRole.DPS, m.name) end
  local total = #byRole.TANK + #byRole.HEALING + #byRole.DPS
  local ngroups = math.max(1, math.min(7, math.ceil(total / 5)))
  local fill = {}
  for g = 1, 8 do fill[g] = 0 end
  local function put(name, g) want[name] = g; fill[g] = fill[g] + 1 end
  local function spread(list)
    for i, name in ipairs(list) do
      local g = ((i - 1) % ngroups) + 1
      local tries = 0
      while fill[g] >= 5 and tries < 8 do g = (g % ngroups) + 1; tries = tries + 1 end
      if fill[g] >= 5 then g = 1; while fill[g] >= 5 and g < 7 do g = g + 1 end end
      put(name, g)
    end
  end
  spread(byRole.TANK); spread(byRole.HEALING)
  for _, name in ipairs(byRole.DPS) do
    local g = 1
    while fill[g] >= 5 and g < 7 do g = g + 1 end
    put(name, g)
  end
  for _, name in ipairs(bench) do put(name, 8) end
  return want
end
-- Aplica una disposición de a un movimiento (el juego actualiza la lista después de cada uno).
local applying
local function applyLayout(want)
  if not canLead() then say(T("notLeader")); return end
  applying = { want = want, steps = 0 }
  local function step()
    if not applying or applying.steps > 60 or (InCombatLockdown and InCombatLockdown()) then applying = nil; return end
    applying.steps = applying.steps + 1
    local members = roster()
    local count, byName = {}, {}
    for g = 1, 8 do count[g] = 0 end
    for _, m in ipairs(members) do count[m.subgroup] = count[m.subgroup] + 1; byName[short(m.name)] = m end
    for _, m in ipairs(members) do
      local g = applying.want[m.name] or applying.want[short(m.name)]
      if g and g ~= m.subgroup then
        if count[g] < 5 then call(G("SetRaidSubgroup"), m.index, g)
        else
          for _, o in ipairs(members) do
            local og = applying.want[o.name] or applying.want[short(o.name)]
            if o.subgroup == g and og ~= g then call(G("SwapRaidSubgroup"), m.index, o.index); break end
          end
        end
        C_Timer.After(0.25, step)
        return
      end
    end
    applying = nil
  end
  step()
end
local function layoutData(members)
  local groups = {}
  for g = 1, 8 do groups[g] = {} end
  for _, m in ipairs(members) do table.insert(groups[m.subgroup] or groups[8], m.name) end
  local out = {}
  for g = 1, 8 do out[g] = table.concat(groups[g], ",") end
  return table.concat(out, "\t")
end
local function layoutFromData(data)
  local want = {}
  local g = 0
  for grp in (tostring(data or "") .. "\t"):gmatch("([^\t]*)\t") do
    g = g + 1
    for name in grp:gmatch("[^,]+") do want[name] = g; want[short(name)] = g end
  end
  return want
end

-- Invitar por rango: los conectados de la guild con ese rango o más alto (índice menor).
local rankPick = 2
local function rankNames()
  local out = {}
  for r = 0, (call(G("GuildControlGetNumRanks")) or 6) - 1 do out[r] = call(G("GuildControlGetRankName"), r + 1) or tostring(r) end
  return out
end
local function inviteByRank(maxRank)
  local names = {}
  for i = 1, call(G("GetNumGuildMembers")) or 0 do
    local name, _, rank, level, _, _, _, _, online = GetGuildRosterInfo(i)
    local maxLevel = (G("GetMaxPlayerLevel") and GetMaxPlayerLevel()) or 60
    if name and online and rank <= maxRank and (level or 0) >= maxLevel then names[#names + 1] = name end
  end
  if ns._events and ns._events.invite then return ns._events.invite(names) end
  return 0
end

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────────
local W, H = 860, 640
local win, tab, editing = nil, "note", false
local pickMove
local function officer() return (ns.iAmOfficer and ns.iAmOfficer()) or canLead() end

local function clearPane(p) for _, c in ipairs(p.kids or {}) do c:Hide() end; p.kids = {} end
local function kid(p, k) p.kids = p.kids or {}; p.kids[#p.kids + 1] = k; k:Show(); return k end

local function build()
  win = U.window("RebirthTrackRaid", W, H, T("title"), { point = db().winPos or { "CENTER", 0, 40 },
    onMoved = function(self) local a, _, _, x, y = self:GetPoint(1); db().winPos = { a, x, y } end })
  ns.ui.scalable(win, "raid") -- se agranda/achica desde la esquina de abajo a la derecha
  win.tabs = U.tabs(win, win.top, { { "note", T("tNote") }, { "check", T("tCheck") }, { "cds", T("tCds") }, { "groups", T("tGroups") }, { "att", T("tAtt") } },
    function(k) tab = k; editing = false; refresh() end)
  win.pane = CreateFrame("Frame", nil, win)
  win.pane:SetPoint("TOPLEFT", 1, win.top - 31); win.pane:SetPoint("BOTTOMRIGHT", -1, 37)
  win.ft = U.footer(win, 36)
  win.ftKids = {}
  -- Nota (rediseño 0.19.11): la instancia es un selector en la cabecera (antes parecía un jefe más),
  -- los jefes van en una lista con secciones y el estado de su nota, sin nota el panel explica qué
  -- hacer, y el texto se desplaza con la rueda (sin la barra del juego, que parecían botones sueltos).
  local p = win.pane
  win.instBtn = U.button(win.header, "", nil, function()
    if win.instMenu:IsShown() then win.instMenu:Hide(); return end
    local list = instances()
    for _, b in ipairs(win.instItems) do b:Hide() end
    for i, n in ipairs(list) do
      local b = win.instItems[i] or U.button(win.instMenu, "", nil, nil, { w = 218 })
      win.instItems[i] = b
      b:SetLabel(n); b:SetKind(n == selInstance and "sel" or nil)
      b:SetScript("OnClick", function() selInstance = n; selBoss = ""; editing = false; win.instMenu:Hide(); refresh() end)
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 24); b:Show()
    end
    win.instMenu:SetHeight(12 + math.max(1, #list) * 24)
    win.instMenu:Show()
  end, { min = 120 })
  win.instBtn:SetPoint("LEFT", win.title, "RIGHT", 14, 0)
  win.instBtn.tip = T("instTip")
  win.instMenu = CreateFrame("Frame", nil, win)
  win.instMenu:SetSize(230, 40); win.instMenu:SetPoint("TOPLEFT", win.instBtn, "BOTTOMLEFT", 0, -2)
  if win.instMenu.SetFrameStrata then win.instMenu:SetFrameStrata("DIALOG") end
  U.fill(win.instMenu, C.sub, 1); U.edge(win.instMenu, C.gold, 1)
  win.instMenu:Hide()
  win.instItems = {}
  win.status = U.font(win.header, "GameFontHighlightSmall", C.muted, "LEFT")
  win.status:SetPoint("LEFT", win.instBtn, "RIGHT", 10, 0)

  win.noteList = CreateFrame("Frame", nil, p); win.noteList:SetPoint("TOPLEFT", 0, 0); win.noteList:SetPoint("BOTTOMLEFT", 0, 0); win.noteList:SetWidth(190)
  U.fill(win.noteList, C.sub, 1)
  win.capInst = U.font(win.noteList, "GameFontDisableSmall", C.muted, "LEFT"); win.capInst:SetPoint("TOPLEFT", 10, -10)
  win.capBoss = U.font(win.noteList, "GameFontDisableSmall", C.muted, "LEFT")
  win.legend = U.font(win.noteList, "GameFontDisableSmall", C.muted, "LEFT"); win.legend:SetPoint("BOTTOMLEFT", 10, 10)
  win.bossBtns = {}
  win.addBoss = U.button(win.noteList, "", "off", function()
    win.addBoss:Hide(); win.newBoss:Show(); win.newBoss:SetFocus()
  end, { w = 170 })
  win.newBoss = U.input(win.noteList, 170, 22, T("bossName"))
  win.newBoss:SetScript("OnEnterPressed", function(self)
    local b = (self:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if b ~= "" and selInstance then rememberBoss(selInstance, b); selBoss = b; editing = officer() end
    self:SetText(""); self:ClearFocus(); self:Hide(); refresh()
  end)
  win.newBoss:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus(); self:Hide(); refresh() end)
  win.newBoss:Hide()

  win.noteBody = CreateFrame("Frame", nil, p); win.noteBody:SetPoint("TOPLEFT", 191, 0); win.noteBody:SetPoint("BOTTOMRIGHT", 0, 0)
  win.noteHead = U.font(win.noteBody, "GameFontNormal", C.gold, "LEFT"); win.noteHead:SetPoint("TOPLEFT", 14, -12)
  win.noteSrc = U.font(win.noteBody, "GameFontHighlightSmall", C.muted, "LEFT"); win.noteSrc:SetPoint("TOPLEFT", 14, -30)
  win.noteScroll = CreateFrame("ScrollFrame", nil, win.noteBody)
  win.noteScroll:SetPoint("TOPLEFT", 14, -50); win.noteScroll:SetPoint("BOTTOMRIGHT", -14, 12)
  if win.noteScroll.EnableMouseWheel then win.noteScroll:EnableMouseWheel(true) end
  win.noteScroll:SetScript("OnMouseWheel", function(self, delta)
    local max = (self.GetVerticalScrollRange and self:GetVerticalScrollRange()) or 0
    local cur = (self.GetVerticalScroll and self:GetVerticalScroll()) or 0
    self:SetVerticalScroll(math.max(0, math.min(max, cur - (delta or 0) * 42)))
  end)
  win.noteText = CreateFrame("EditBox", nil, win.noteScroll)
  win.noteText:SetMultiLine(true); win.noteText:SetAutoFocus(false); win.noteText:SetWidth(W - 230)
  win.noteText:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  win.noteText:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  win.noteScroll:SetScrollChild(win.noteText)
  -- Sin nota: qué es y qué hacer.
  win.empty = CreateFrame("Frame", nil, win.noteBody)
  win.empty:SetPoint("TOPLEFT", 14, -50); win.empty:SetPoint("BOTTOMRIGHT", -14, 12)
  U.edge(win.empty, C.btnLine, 1)
  win.emptyTitle = U.font(win.empty, "GameFontHighlight", C.text, "CENTER"); win.emptyTitle:SetPoint("CENTER", 0, 34)
  win.emptyBody = U.font(win.empty, "GameFontHighlightSmall", C.muted, "CENTER"); win.emptyBody:SetPoint("TOP", win.emptyTitle, "BOTTOM", 0, -8)
  win.emptyBody:SetWidth(W - 280)
  if win.emptyBody.SetWordWrap then win.emptyBody:SetWordWrap(true) end
  win.emptyWrite = U.button(win.empty, "", nil, function() editing = true; refresh() end)
  win.emptyWeb = U.button(win.empty, "", nil, function() say(T("webLink"):format(WEB)) end)
  win.ftHint = U.font(win.ft, "GameFontDisableSmall", C.muted, "LEFT"); win.ftHint:SetPoint("LEFT", 12, 0)
  -- Paneles de tablas (Revisión, Enfriamientos, Asistencia) y de grupos.
  win.scroll, win.table = U.wheel(p, W - 2, 66); win.scroll:SetAllPoints(p)
  win.rows = {}
end

-- Pie: si los botones no entran en una fila, pasan a la siguiente y el pie crece (antes se salían
-- de la ventana, por ejemplo en Grupos).
local FT_ROW = 28
local function footerLayout(list, right)
  for _, b in ipairs(win.ftKids) do b:Hide() end
  win.ftKids = {}
  local ww = win.GetWidth and win:GetWidth()
  local avail = (type(ww) == "number" and ww > 0 and ww or W) - 20
  local btns, rows, x, row = {}, 1, 0, 1
  for _, it in ipairs(list) do
    local b = U.button(win.ft, it[1], it[2], it[3])
    if it[4] == false then b:SetEnabled(false) end
    b.tip = it[5]
    local w = b:GetWidth() or 0
    if x > 0 and x + w > avail then row, x = row + 1, 0 end
    btns[#btns + 1] = { b = b, x = x, row = row, w = w }
    x = x + w + 6
    rows = row
    win.ftKids[#win.ftKids + 1] = b
  end
  local h = 36 + (rows - 1) * FT_ROW
  win.ft:SetHeight(h)
  win.pane:ClearAllPoints(); win.pane:SetPoint("TOPLEFT", 1, win.top - 31); win.pane:SetPoint("BOTTOMRIGHT", -1, h + 1)
  -- Alineados a la derecha: cada fila termina en el borde (la acción principal, en la punta).
  local rowEnd = {}
  for _, e in ipairs(btns) do rowEnd[e.row] = e.x + e.w end
  for _, e in ipairs(btns) do
    local y = -7 - (e.row - 1) * FT_ROW
    if right then e.b:SetPoint("TOPRIGHT", win.ft, "TOPRIGHT", -10 - (rowEnd[e.row] - e.x - e.w), y)
    else e.b:SetPoint("TOPLEFT", win.ft, "TOPLEFT", 10 + e.x, y) end
  end
end
local function footerButtons(list) footerLayout(list, false) end
-- Botones del pie alineados a la derecha (el último, la acción principal, queda en la punta).
local function footerRight(list) footerLayout(list, true) end

local function rowAt(i, h)
  local r = win.rows[i]
  if not r then
    r = U.row(win.table, h or 22, i); r.cells = {}
    win.rows[i] = r
  end
  r:SetHeight(h or 22)
  -- Cada fila debajo de la anterior (no todas miden lo mismo).
  local prev = i > 1 and win.rows[i - 1]
  r.y = prev and (prev.y + prev.h) or 0; r.h = h or 22
  r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -r.y); r:SetPoint("TOPRIGHT", 0, -r.y)
  for _, c in pairs(r.cells) do c:SetText(""); c:Hide() end
  r:SetScript("OnClick", nil); r.onEnter = nil
  r:Show()
  return r
end
local function cell(r, k, x, w, text, justify)
  local fs = r.cells[k]
  if not fs then fs = U.font(r, "GameFontHighlightSmall", C.text, justify or "LEFT"); r.cells[k] = fs end
  fs:ClearAllPoints(); fs:SetPoint("LEFT", x, 0); fs:SetWidth(w); fs:SetText(text or ""); fs:Show()
  return fs
end
local function hideRows(from)
  for i = from, #win.rows do win.rows[i]:Hide() end
  local last = win.rows[from - 1]
  win.table:SetHeight(math.max(1, last and last.y + last.h or 1))
end
local function colored(name, class)
  local cc = U.classColor(class or U.classOf(name))
  return ("|cff%02x%02x%02x%s|r"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), U.fullName(name))
end
local dot = { [true] = U.ICON.dotOn, [false] = U.ICON.cross }

local function raidStatus()
  local n = #roster()
  local who = (call(G("UnitIsGroupLeader"), "player") and T("youLead")) or (call(G("UnitIsGroupAssistant"), "player") and T("youAssist")) or nil
  local s = inRaid() and T("inRaid"):format(n) or (inGroup() and T("inParty"):format(n) or T("solo"))
  return who and (s .. " · " .. who) or s
end

local function renderNote()
  win.noteList:Show(); win.noteBody:Show(); win.scroll:Hide()
  win.instBtn:Show(); win.status:Show(); win.ftHint:Show()
  local list = instances()
  if not selInstance or selInstance == "" then selInstance = list[1] end
  selBoss = selBoss or ""
  win.instBtn:SetLabel((selInstance or "—") .. " " .. U.ICON.down)
  win.status:SetText(raidStatus())
  win.capInst:SetText(T("secInst"))
  for _, b in ipairs(win.bossBtns) do b:Hide() end
  local function hasNote(boss) return selInstance and S.get("bn", noteKey(selInstance, boss)) ~= nil end
  local function place(i, boss, y)
    local b = win.bossBtns[i] or U.button(win.noteList, "", nil, nil, { w = 170 })
    win.bossBtns[i] = b
    local mark = hasNote(boss) and U.ICON.dotOn or U.ICON.dotOff
    b:SetLabel(mark .. "  " .. (boss == "" and T("nGeneral") or boss))
    b:SetKind(boss == selBoss and "sel" or nil)
    b:SetScript("OnClick", function() selBoss = boss; editing = false; refresh() end)
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", 10, y); b:Show()
  end
  local bosses = selInstance and bossesOf(selInstance) or {}
  place(1, "", -26)
  win.capBoss:ClearAllPoints(); win.capBoss:SetPoint("TOPLEFT", 10, -60); win.capBoss:SetText(T("secBosses"))
  local y, i = -76, 1
  for _, boss in ipairs(bosses) do
    if boss ~= "" then i = i + 1; place(i, boss, y); y = y - 25 end
  end
  local canAdd = officer() and selInstance ~= nil
  win.addBoss:SetLabel("+ " .. T("addBossBtn"))
  win.addBoss:ClearAllPoints(); win.addBoss:SetPoint("TOPLEFT", 10, y - 4)
  win.newBoss:ClearAllPoints(); win.newBoss:SetPoint("TOPLEFT", 10, y - 4)
  if not canAdd then win.newBoss:Hide() end
  win.addBoss:SetShown(canAdd and not win.newBoss:IsShown())
  win.legend:SetText(U.ICON.dotOn .. " " .. T("hasNote") .. "   " .. U.ICON.dotOff .. " " .. T("noNoteL"))

  local key = noteKey(selInstance, selBoss)
  local r = selInstance and S.get("bn", key)
  win.noteHead:SetText(selBoss ~= "" and selBoss or T("nGeneral"))
  win.noteSrc:SetText(r and (r.guid == "" and T("fromWeb") .. " · " .. ago(r.at) or T("editedBy"):format(r.name, ago(r.at))) or "")
  local showEmpty = not r and not editing
  win.empty:SetShown(showEmpty); win.noteScroll:SetShown(not showEmpty)
  if showEmpty then
    win.emptyTitle:SetText(selBoss ~= "" and T("emptyBoss") or T("emptyGen"))
    win.emptyBody:SetText(officer() and T("emptyBody") or T("emptyRO"))
    win.emptyWrite:SetLabel(T("writeNote")); win.emptyWeb:SetLabel(T("webShort"))
    win.emptyWrite:SetShown(officer() and selInstance ~= nil)
    win.emptyWrite:ClearAllPoints(); win.emptyWeb:ClearAllPoints()
    if win.emptyWrite:IsShown() then
      win.emptyWrite:SetPoint("TOPRIGHT", win.emptyBody, "BOTTOM", -3, -14); win.emptyWeb:SetPoint("TOPLEFT", win.emptyBody, "BOTTOM", 3, -14)
    else
      win.emptyWeb:SetPoint("TOP", win.emptyBody, "BOTTOM", 0, -14)
    end
  end
  win.noteText:EnableMouse(editing)
  if editing then
    win.noteText:SetText(r and r.data or "")
    win.noteText:SetFocus()
  else
    win.noteText:SetText(r and highlight(r.data) or "")
    win.noteText:ClearFocus()
  end
  win.noteText:SetHeight(math.max(200, 14 * select(2, (win.noteText:GetText() or ""):gsub("\n", "")) + 40))
  if win.noteScroll.SetVerticalScroll then win.noteScroll:SetVerticalScroll(0) end
  win.ftHint:SetText(officer() and T("yourPart") or T("whoEdits"))
  if editing then
    win.ftHint:SetText(T("yourPart"))
    footerRight({
      { T("cancel"), nil, function() editing = false; refresh() end },
      { T("save"), "pri", function()
        S.put("bn", key, (win.noteText:GetText() or ""):gsub("||", "|"))
        editing = false; refresh()
      end },
    })
  else
    local canShow = r ~= nil and officer() and inGroup()
    local btns = {}
    -- Editar solo si ya hay nota (sin nota, «Escribir nota» está en el medio del panel).
    if officer() and r then btns[#btns + 1] = { T("edit"), nil, function() editing = true; refresh() end } end
    btns[#btns + 1] = { T("marksShort"), nil, function() toggleMarks() end, nil, T("marksTip") }
    btns[#btns + 1] = { T("showRaid"), "pri", function() raidSend("B;" .. S.enc(key)); showNote(selInstance, selBoss, true) end, canShow, canShow and T("showTip") or T("showNeed") }
    footerRight(btns)
  end
end

local function renderCheck()
  win.noteList:Hide(); win.noteBody:Hide(); win.scroll:Show()
  win.instBtn:Hide(); win.status:Hide(); win.ftHint:Hide(); win.instMenu:Hide()
  local members = roster()
  local nReady, nFood, nFlask, nDur, nNo = 0, 0, 0, 0, 0
  for _, m in ipairs(members) do
    local c = checks[short(m.name)]
    if readyState[short(m.name)] == "y" then nReady = nReady + 1 end
    if c and not c.unknown and not c.food then nFood = nFood + 1 end
    if c and not c.unknown and not c.flask then nFlask = nFlask + 1 end
    if c and c.addon and (c.dur or 100) < 50 then nDur = nDur + 1 end
    if c and not c.addon then nNo = nNo + 1 end
  end
  local r = rowAt(1, 26)
  cell(r, "a", 10, 620, ("%s %s   %s %s   %s %s   %s %s   %s %s   %s"):format(
    T("ready"), hex(U.HEX.green, nReady .. "/" .. #members), T("noFood"), hex(U.HEX.amber, nFood), T("noFlask"), hex(U.HEX.amber, nFlask),
    T("lowDur"):gsub("%%%%", "%%"), hex(U.HEX.red, nDur), T("noAddon"), hex(U.HEX.muted, nNo), checkedAt and hex(U.HEX.muted, T("checkedAgo"):format(ago(checkedAt))) or ""))
  local h = rowAt(2, 22)
  local cols = { { "n", 10, 170, T("player") }, { "f", 185, 55, T("food") }, { "fl", 240, 55, T("flask") }, { "e", 295, 60, T("elix") }, { "b", 355, 55, T("buffs") },
    { "en", 410, 70, T("ench") }, { "d", 480, 55, T("dur") }, { "r", 535, 70, T("rdy") } }
  for _, c in ipairs(cols) do local fs = cell(h, c[1], c[2], c[3], U.upper(c[4])); if fs.SetTextColor then fs:SetTextColor(C.muted[1], C.muted[2], C.muted[3]) end end
  local i = 2
  for _, m in ipairs(members) do
    i = i + 1
    local row = rowAt(i, 22)
    local c = checks[short(m.name)]
    local q = hex(U.HEX.muted, "?")
    local seen = c and not c.unknown
    cell(row, "n", 10, 170, colored(m.name, m.class))
    cell(row, "f", 185, 55, seen and dot[c.food] or q)
    cell(row, "fl", 240, 55, seen and dot[c.flask] or q)
    cell(row, "e", 295, 60, seen and tostring(c.elix) or q)
    cell(row, "b", 355, 55, seen and (c.buffs .. "/6") or q)
    cell(row, "en", 410, 70, c and (c.addon and ((c.ench or 0) == 0 and dot[true] or hex(U.HEX.amber, T("missingN"):format(c.ench))) or hex(U.HEX.muted, T("noAddonCell"))) or q)
    cell(row, "d", 480, 55, c and c.addon and hex((c.dur or 100) < 50 and U.HEX.red or U.HEX.text, (c.dur or 100) .. "%") or q)
    local rs = readyState[short(m.name)]
    cell(row, "r", 535, 70, rs == "y" and hex(U.HEX.green, T("yes")) or rs == "n" and hex(U.HEX.red, T("no")) or rs == "w" and hex(U.HEX.amber, T("wait")) or q)
    row.onEnter = function(self)
      local miss = missingOf(c)
      if #miss == 0 and not (c and c.unknown) then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(m.name)
      if #miss > 0 then GameTooltip:AddLine(table.concat(miss, " · "), 1, 0.5, 0.5, true) end
      if c and c.unknown then GameTooltip:AddLine(T("buffsHidden"), 0.7, 0.7, 0.7, true) end
      GameTooltip:Show()
    end
    row:SetScript("OnClick", function()
      local miss = missingOf(c)
      if #miss > 0 then call(G("SendChatMessage"), T("whisperMissing"):format(table.concat(miss, ", ")), "WHISPER", nil, m.name) end
    end)
  end
  hideRows(i + 1)
  footerButtons({
    { T("readyCheck"), nil, function() call(G("DoReadyCheck")) end, canLead() },
    { T("checkNow"), "pri", requestCheck, inGroup() },
    { T("warnMissing"), nil, warnMissing, inGroup() },
  })
end

local function renderCds()
  win.noteList:Hide(); win.noteBody:Hide(); win.scroll:Show()
  win.instBtn:Hide(); win.status:Hide(); win.ftHint:Hide(); win.instMenu:Hide()
  local h = rowAt(1, 22)
  for _, c in ipairs({ { "s", 10, 260, T("spell") }, { "t", 280, 80, T("track") }, { "w", 370, 260, T("who") } }) do
    local fs = cell(h, c[1], c[2], c[3], U.upper(c[4])); if fs.SetTextColor then fs:SetTextColor(C.muted[1], C.muted[2], C.muted[3]) end
  end
  local tr, members = tracked(), roster()
  local i = 1
  for _, s in ipairs(SPELLS) do
    i = i + 1
    local row = rowAt(i, 22)
    local n = 0
    for _, m in ipairs(members) do if m.class == s.class then n = n + 1 end end
    cell(row, "s", 10, 260, spellLabel(s))
    cell(row, "t", 280, 80, tr[s.key] and hex(U.HEX.green, T("yes")) or hex(U.HEX.muted, T("no")))
    cell(row, "w", 370, 260, T("inRaid"):format(n))
    row:SetScript("OnClick", function() if officer() then setTracked(s.key, not tr[s.key]); refresh(); if bars and bars:IsShown() then bars.Update() end end end)
  end
  hideRows(i + 1)
  footerButtons({
    { T("showBars"), (bars and bars:IsShown()) and "on" or nil, function() toggleBars(); refresh() end },
    { T("marks"), (marks and marks:IsShown()) and "on" or nil, function() toggleMarks(); refresh() end },
    { T("pull"):format(10), "pri", function() pull(10) end, inGroup() },
  })
end

local function renderGroups()
  win.noteList:Hide(); win.noteBody:Hide(); win.scroll:Show()
  win.instBtn:Hide(); win.status:Hide(); win.ftHint:Hide(); win.instMenu:Hide()
  local e = todayEvent()
  local members = roster()
  local r = rowAt(1, 24)
  if e then
    local k, m, b = 0, 0, 0
    for _, p in ipairs(eventPeople(e)) do if p.spot == "k" then k = k + 1 elseif p.spot == "m" then m = m + 1 elseif p.spot == "b" then b = b + 1 end end
    cell(r, "a", 10, 630, ("%s: %s · %s"):format(T("event"), (e.instance ~= "" and e.instance or e.name), T("counts"):format(k, m, b)))
  else cell(r, "a", 10, 630, hex(U.HEX.muted, T("none"))) end
  -- 8 grupos en 2 filas de 4 (cada grupo: título + 5 lugares).
  win.slots = win.slots or {}
  local groups = {}
  for g = 1, 8 do groups[g] = {} end
  for _, m in ipairs(members) do table.insert(groups[m.subgroup] or groups[8], m) end
  local cw = (W - 20) / 4
  local idx = 0
  for g = 1, 8 do
    local col, line = (g - 1) % 4, math.floor((g - 1) / 4)
    local x0, y0 = 10 + col * cw, -30 - line * 140
    idx = idx + 1
    local t = win.slots[idx] or U.font(win.table, "GameFontNormalSmall", C.muted, "LEFT"); win.slots[idx] = t
    t:ClearAllPoints(); t:SetPoint("TOPLEFT", x0, y0); t:SetText(U.upper(T("group"):format(g))); t:Show()
    for s = 1, 5 do
      idx = idx + 1
      local m = groups[g][s]
      local b = win.slots[idx]
      if not b or not b.SetLabel then b = U.button(win.table, "", nil, nil, { w = cw - 8, h = 20 }); win.slots[idx] = b end
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", x0, y0 - 14 - (s - 1) * 22); b:Show()
      b:SetLabel(m and colored(m.name, m.class) or hex(U.HEX.muted, T("empty")))
      b:SetKind((pickMove and m and pickMove.name == m.name) and "on" or nil)
      b:SetScript("OnClick", function()
        if not canLead() then say(T("notLeader")); return end
        if not pickMove then if m then pickMove = m end
        elseif m and m.name ~= pickMove.name then call(G("SwapRaidSubgroup"), pickMove.index, m.index); pickMove = nil
        elseif not m then call(G("SetRaidSubgroup"), pickMove.index, g); pickMove = nil
        else pickMove = nil end
        C_Timer.After(0.3, refresh); refresh()
      end)
    end
  end
  hideRows(2)
  local ranks = rankNames()
  local key = noteKey(selInstance or currentInstance() or "", selBoss or "")
  local saved = S.get("gd", key)
  footerButtons({
    { T("invConfirmed"), "pri", function() if e then ns._events.invite(ns._events.inviteList(e, true)) end end, e ~= nil },
    { T("invMain"), nil, function() if e then ns._events.invite(ns._events.inviteList(e, false)) end end, e ~= nil },
    { T("invRank"):format(ranks[rankPick] or rankPick), nil, function(_, btn)
      if btn == "RightButton" then rankPick = (rankPick + 1) % math.max(1, #ranks + 1); refresh() else inviteByRank(rankPick) end
    end },
    { T("sort"), nil, function() applyLayout(layoutFromEvent(e, roster())) end, e ~= nil and inRaid() },
    { T("saveLayout"), nil, function() if S.put("gd", key, layoutData(roster())) then say(T("layoutSaved"):format(key:gsub("|$", ""):gsub("|", " · "))) end end, inRaid() and officer() },
    { saved and T("restore"):format(selBoss ~= "" and selBoss or (selInstance or "")) or T("noLayout"), nil, function() if saved then applyLayout(layoutFromData(saved.data)) end end, saved ~= nil and inRaid() },
  })
  for _, b in ipairs(win.ftKids) do if b.RegisterForClicks then b:RegisterForClicks("AnyUp") end end
end

-- Asistencia: los eventos agrupados por instancia; un clic en la instancia o en el evento abre
-- su lista de gente. La presencia («presente / no está») solo tiene sentido en el evento de hoy.
local attOpen, attTouched = {}, false
local function attGroups()
  local by, order = {}, {}
  for _, e in ipairs(ns._events and ns._events.events() or {}) do
    local inst = (e.instance ~= "" and e.instance) or e.name or "?"
    if not by[inst] then by[inst] = {}; order[#order + 1] = inst end
    table.insert(by[inst], e)
  end
  for _, inst in ipairs(order) do table.sort(by[inst], function(a, b) return a.starts < b.starts end) end
  local function first(inst) return by[inst][1].starts end
  table.sort(order, function(a, b) return first(a) < first(b) end)
  return order, by
end
local function attCount(e, isToday, here, seen)
  local n, total = 0, 0
  for _, p in ipairs(eventPeople(e)) do
    if p.spot ~= "a" then
      total = total + 1
      local ok = isToday and (here[lower(short(p.name))] or here[lower(first(p.name))] or seen[lower(first(p.name))])
      if ok or p.spot == "b" then n = n + 1 end
    end
  end
  return n, total
end
local function renderAtt()
  win.noteList:Hide(); win.noteBody:Hide(); win.scroll:Show()
  win.instBtn:Hide(); win.status:Hide(); win.ftHint:Hide(); win.instMenu:Hide()
  local cur = todayEvent()
  local here = {}
  for _, m in ipairs(roster()) do here[lower(short(m.name))] = true; here[lower(first(m.name))] = true end
  local seen = db().seen and db().seen[today()] or {}
  local order, by = attGroups()
  if not attTouched and cur then -- de entrada, abierto el evento de hoy
    attOpen["i:" .. ((cur.instance ~= "" and cur.instance) or cur.name or "?")] = true; attOpen["e:" .. tostring(cur.id)] = true
  end
  local i = 0
  local function toggle(k) return function() attTouched = true; attOpen[k] = not attOpen[k]; refresh() end end
  local function caret(open) return open and U.ICON.down or U.ICON.play end
  if #order == 0 then
    i = 1; cell(rowAt(1, 24), "a", 10, 630, hex(U.HEX.muted, T("none")))
  end
  for _, inst in ipairs(order) do
    local ik = "i:" .. inst
    i = i + 1
    local h = rowAt(i, 24)
    cell(h, "a", 10, 630, caret(attOpen[ik]) .. " " .. hex(U.HEX.gold, inst) .. hex(U.HEX.muted, "  ·  " .. T("nEvents"):format(#by[inst])))
    h:SetScript("OnClick", toggle(ik))
    if attOpen[ik] then
      for _, e in ipairs(by[inst]) do
        local ek = "e:" .. tostring(e.id)
        local isToday = cur ~= nil and e.id == cur.id
        local n, total = attCount(e, isToday, here, seen)
        i = i + 1
        local er = rowAt(i, 22)
        local label = date("%d/%m %H:%M", e.starts) .. "  " .. (e.name or "")
        local count = isToday and T("attCount"):format(n, total) or T("nPeople"):format(total)
        cell(er, "a", 28, 400, caret(attOpen[ek]) .. " " .. label)
        cell(er, "c", 430, 200, hex(isToday and U.HEX.green or U.HEX.muted, count), "RIGHT")
        er:SetScript("OnClick", toggle(ek))
        if attOpen[ek] then
          for _, p in ipairs(eventPeople(e)) do
            if p.spot ~= "a" then
              local ok = isToday and (here[lower(short(p.name))] or here[lower(first(p.name))] or seen[lower(first(p.name))])
              i = i + 1
              local row = rowAt(i, 22)
              cell(row, "n", 48, 220, colored(p.name))
              cell(row, "s", 280, 110, T("spot_" .. (p.spot or "m")))
              local st = (p.spot == "b") and hex(U.HEX.green, isToday and T("benchP") or T("spot_b"))
                or not isToday and hex(U.HEX.muted, "—")
                or ok and hex(U.HEX.green, T("present")) or hex(U.HEX.red, T("absent"))
              cell(row, "p", 400, 200, st)
            end
          end
        end
      end
    end
  end
  hideRows(i + 1)
  footerButtons({ { T("invConfirmed"), "pri", function() if cur then ns._events.invite(ns._events.inviteList(cur, true)) end end, cur ~= nil } })
end

function refresh()
  if not win or not win:IsShown() then return end
  win.tabs:Update(tab)
  if win.drawn ~= tab then win.drawn = tab; win.scroll:Top() end
  if win.slots then for _, s in ipairs(win.slots) do s:Hide() end end
  if tab == "note" then renderNote() elseif tab == "check" then renderCheck() elseif tab == "cds" then renderCds()
  elseif tab == "groups" then renderGroups() else renderAtt() end
end

local function open(which)
  if not win then build() end
  if which then tab = which end
  selInstance = selInstance or currentInstance()
  win:Show()
  refresh()
end
ns.openRaid = open
ns.toggleMarks = toggleMarks
ns.raidSend = raidSend

-- ── Eventos del juego ────────────────────────────────────────────────────────────────────────
local f = CreateFrame("Frame")
-- Enfriamientos: con el registro de combate donde se puede; donde no (Retail, Forever), con los
-- lanzamientos de hechizos de la banda (UNIT_SPELLCAST_SUCCEEDED).
for _, e in ipairs({ "PLAYER_LOGIN", "CHAT_MSG_ADDON", "ENCOUNTER_START", "ENCOUNTER_END", "READY_CHECK", "READY_CHECK_CONFIRM",
  "GROUP_ROSTER_UPDATE", RESTRICTED and "UNIT_SPELLCAST_SUCCEEDED" or "COMBAT_LOG_EVENT_UNFILTERED" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, event, ...)
  if event == "COMBAT_LOG_EVENT_UNFILTERED" then
    local info = { (CombatLogGetCurrentEventInfo and CombatLogGetCurrentEventInfo()) }
    if info[2] == "SPELL_CAST_SUCCESS" or info[2] == "SPELL_RESURRECT" then onCast(info[5], info[12], info[13]) end
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    local unit, _, spellId = ...
    -- Solo la banda (no target, placas…); en un raid también llegan party1…: onCast pisa la misma hora.
    if type(unit) ~= "string" or not (unit == "player" or unit:match("^raid%d+$") or unit:match("^party%d$")) then return end
    pcall(function() -- en 12.0 algunos valores de otros jugadores vienen «secretos»: si no se pueden usar, se saltea
      local name = GetUnitName and GetUnitName(unit, true) or UnitName(unit)
      local sname = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellId)) or (GetSpellInfo and GetSpellInfo(spellId))
      onCast(name, spellId, sname or "")
    end)
  elseif event == "CHAT_MSG_ADDON" then
    local prefix, msg, channel, sender = ...
    if prefix ~= COMM or (channel ~= "RAID" and channel ~= "PARTY" and channel ~= "INSTANCE_CHAT") or type(msg) ~= "string" then return end
    local kind, rest = msg:match("^(%a);(.*)$")
    local who = short(call(G("Ambiguate"), sender or "", "none") or sender)
    if who == short(UnitName("player")) then return end
    local lead = (call(G("UnitIsGroupLeader"), who) or call(G("UnitIsGroupAssistant"), who) or S.isOfficer(sender)) and true or false
    if kind == "B" and lead then
      local key = S.dec(rest)
      local inst, boss = key:match("^(.-)|(.*)$")
      if inst then showNote(inst, boss, true) end
    elseif kind == "J" and lead then if ns.bossFromRaid then ns.bossFromRaid(rest) end
    elseif kind == "C" then answerCheck()
    elseif kind == "R" or kind == "N" then local r = decode(rest, kind == "N"); if r then checks[who] = r; if r.ready then readyState[who] = r.ready end; refresh() end
    elseif kind == "P" and lead then local n = tonumber(rest); if n and n > 0 and n <= 60 then showCountdown(n) end end
  elseif event == "ENCOUNTER_START" then
    local _, name = ...
    local inst = currentInstance()
    if inst and name then rememberBoss(inst, name); showNote(inst, name, false) end
  elseif event == "ENCOUNTER_END" then
    C_Timer.After(5, function() if overlay then overlay:Hide() end end)
  elseif event == "READY_CHECK" then
    readyState = {}
    local who = ...
    if who then readyState[short(who)] = "y" end
    for _, m in ipairs(roster()) do if not readyState[short(m.name)] then readyState[short(m.name)] = "w" end end
    requestCheck()
  elseif event == "READY_CHECK_CONFIRM" then
    local unit, ok = ...
    local name = unit and (call(G("GetUnitName"), unit, true) or UnitName(unit))
    if name then readyState[short(name)] = ok and "y" or "n" end
    refresh()
  elseif event == "GROUP_ROSTER_UPDATE" then
    local d = db()
    d.seen = d.seen or {}
    local day = today()
    for k in pairs(d.seen) do if k ~= day then d.seen[k] = nil end end
    d.seen[day] = d.seen[day] or {}
    for _, m in ipairs(roster()) do d.seen[day][lower(first(m.name))] = true end
    refresh()
  elseif event == "PLAYER_LOGIN" then
    indexSpells()
    if db().barsShown then C_Timer.After(2, function() toggleBars(true) end) end
    if db().marksShown then C_Timer.After(2, function() toggleMarks(true) end) end
  end
end)
S.on("bn", function() refresh() end)
S.on("gd", function() refresh() end)
S.on("cs", function() refresh(); if bars and bars:IsShown() then bars.Update() end end)

-- Para las pruebas.
ns._raid = { myLines = myLines, highlight = highlight, buffCheck = buffCheck, selfCheck = selfCheck, encode = encode, decode = decode, missingOf = missingOf,
  layoutFromEvent = layoutFromEvent, layoutData = layoutData, layoutFromData = layoutFromData, tracked = tracked, setTracked = setTracked, onCast = onCast,
  cdRows = cdRows, showNote = showNote, open = open, refresh = function() return refresh() end, win = function() return win end, pull = pull,
  checks = function() return checks end, instances = instances, bossesOf = bossesOf, rememberBoss = rememberBoss, overlay = function() return overlay end,
  toggleBars = toggleBars, toggleMarks = toggleMarks, indexSpells = indexSpells }
