local ADDON, ns = ...
ns = ns or {}

-- ── Guild (/rt guild) ────────────────────────────────────────────────────────────────────────
-- Lo de Guild Roster Manager:
--   Miembros   la lista con alts juntos, cuándo entró, última conexión y asistencia; ficha de cada uno.
--   Registro   entradas, salidas, expulsiones, regresos, ascensos, notas y niveles.
--   Inactivos  los que no se conectan hace más de N días (los alts de alguien activo no cuentan).
--   Ascensos   sugerencias según las reglas que define el GM en la web (el juego no deja ascender
--              solo: alguien con permiso toca el botón, un paso por clic).
-- El registro lo anota cualquiera con el addon (comparando la lista de la guild y los avisos del
-- juego) como datos compartidos «gl» (Shared.lua): viajan en vivo y se juntan en la web. La nota del
-- GM de cada miembro es «gm»; las reglas, «pr» (vienen de la web). Lo que solo sabe el sitio
-- (principal de cada alt, asistencia, Discord, profesiones) llega en Plans.lua (RebirthTrackGuildWeb).

local U = ns.ui
local C = U.C
local S = ns.shared

local TX = {
  es = {
    title = "Guild", tMembers = "Miembros", tLog = "Registro", tInactive = "Inactivos", tPromo = "Ascensos",
    search = "Buscar nombre, alt o nota…", allRanks = "Todos los rangos", rankOnly = "Rango: %s", joinAlts = "Agrupar alts", offline = "Incluir desconectados", mergeAlts = "Juntar como alts (%d)", splitAlts = "Separar", clearSel = "Limpiar selección", pickMain = "¿Cuál es el principal?", merged = "%d alts juntados con %s", split = "%d personajes separados", isMain = "principal", att8 = "Asistencia a bandas, últimas 8 semanas",
    total = "%d · %d conectados", name = "Nombre", lvl = "Niv.", rank = "Rango", alts = "Alts", joined = "Entró", last = "Última vez", att = "Asist.",
    online = "conectado", ago = "hace %s", nAlts = "%d alts", hint = "Clic: ficha · clic derecho: susurrar, invitar, ascender, notas",
    whisper = "Susurrar", invite = "Invitar", promote = "Ascender", demote = "Descender", notes = "Notas", kick = "Expulsar", close = "Cerrar",
    since = "desde %s", inGuild = "En la guild", joinedOn = "Entró el %s", invitedBy = " · invitado por %s", returned = "Volvió %d vez/veces",
    altsOf = "Alts (misma cuenta en el sitio)", raids = "Bandas · 8 semanas", attLine = "%d de %d", ranks = "Rangos", pubNote = "Nota pública",
    offNote = "Nota de oficial", gmNote = "Nota del GM", profs = "Profesiones", discord = "Discord", none = "—", saveNote = "Guardar nota",
    t_j = "Entró", t_l = "Se fue", t_k = "Expulsado", t_p = "Ascendido", t_d = "Descendido", t_r = "Volvió", t_n = "Nota", t_v = "Nivel",
    f_in = "Entradas", f_out = "Salidas", f_rank = "Rangos", f_note = "Notas", f_lvl = "Niveles", by = "por %s",
    logHint = "Lo anota cualquiera con el addon y se junta en el sitio · 90 días", emptyLog = "Todavía no hay nada anotado.",
    moreThan = "Más de %d días", inactiveHint = "Los alts de alguien activo no cuentan como inactivos", days = "%d días",
    rules = "Reglas del GM", ruleLine = "%s → %s: %d días y %d%% de asistencia", noRules = "El GM todavía no definió reglas de ascenso en la web.",
    promoHint = "El addon solo sugiere: el que puede ascender toca el botón (el juego no deja hacerlo solo).",
    sugLine = "%d días · %s bandas", missTime = "falta tiempo", missAtt = "falta asistencia", ready = "listo para %s",
    noPerm = "No tenés permiso para eso en la guild.", kickConfirm = "¿Expulsar a %s de la guild?", altOf = "alt de %s",
    noteChanged = "nota de oficial cambiada", pubChanged = "nota pública cambiada", level = "nivel %d",
  },
  en = {
    title = "Guild", tMembers = "Members", tLog = "Log", tInactive = "Inactive", tPromo = "Promotions",
    search = "Search name, alt or note…", allRanks = "All ranks", rankOnly = "Rank: %s", joinAlts = "Group alts", offline = "Include offline", mergeAlts = "Join as alts (%d)", splitAlts = "Split", clearSel = "Clear selection", pickMain = "Which one is the main?", merged = "%d alts joined to %s", split = "%d characters split", isMain = "main", att8 = "Raid attendance, last 8 weeks",
    total = "%d · %d online", name = "Name", lvl = "Lvl", rank = "Rank", alts = "Alts", joined = "Joined", last = "Last seen", att = "Att.",
    online = "online", ago = "%s ago", nAlts = "%d alts", hint = "Click: card · right click: whisper, invite, promote, notes",
    whisper = "Whisper", invite = "Invite", promote = "Promote", demote = "Demote", notes = "Notes", kick = "Kick", close = "Close",
    since = "since %s", inGuild = "In the guild", joinedOn = "Joined on %s", invitedBy = " · invited by %s", returned = "Came back %d time(s)",
    altsOf = "Alts (same site account)", raids = "Raids · 8 weeks", attLine = "%d of %d", ranks = "Ranks", pubNote = "Public note",
    offNote = "Officer note", gmNote = "GM note", profs = "Professions", discord = "Discord", none = "—", saveNote = "Save note",
    t_j = "Joined", t_l = "Left", t_k = "Kicked", t_p = "Promoted", t_d = "Demoted", t_r = "Returned", t_n = "Note", t_v = "Level",
    f_in = "Joins", f_out = "Leaves", f_rank = "Ranks", f_note = "Notes", f_lvl = "Levels", by = "by %s",
    logHint = "Anyone with the addon records it and the site merges it · 90 days", emptyLog = "Nothing recorded yet.",
    moreThan = "More than %d days", inactiveHint = "Alts of an active player don't count as inactive", days = "%d days",
    rules = "GM rules", ruleLine = "%s → %s: %d days and %d%% attendance", noRules = "The GM hasn't set promotion rules on the web yet.",
    promoHint = "The addon only suggests: someone allowed to promote clicks the button (the game won't do it on its own).",
    sugLine = "%d days · %s raids", missTime = "needs time", missAtt = "needs attendance", ready = "ready for %s",
    noPerm = "You don't have permission for that in the guild.", kickConfirm = "Kick %s from the guild?", altOf = "alt of %s",
    noteChanged = "officer note changed", pubChanged = "public note changed", level = "level %d",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return U.arrows((TX[l] or TX.es)[k] or TX.es[k] or k) end
local function say(m) if ns.say then ns.say(m) else print(m) end end
local function hex(c, s) return ("|cff%s%s|r"):format(c, s) end
local function G(n) return rawget(_G, n) end
local function call(fn, ...) if type(fn) == "function" then local ok, a, b, c = pcall(fn, ...); if ok then return a, b, c end end end
local function lower(s) return tostring(s or ""):lower() end
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end
local function db()
  local d = ns.db and ns.db() or {}
  d.grm = d.grm or {}
  return d.grm
end
local function day(t) return date("%Y%m%d", t or time()) end
local function fmtDate(t) return t and date("%d/%m", t) or T("none") end
local function span(sec)
  sec = math.max(0, sec or 0)
  if sec < 3600 then return math.floor(sec / 60) .. " min" end
  if sec < 86400 then return math.floor(sec / 3600) .. " h" end
  return math.floor(sec / 86400) .. " d"
end

-- ── Lista de la guild ────────────────────────────────────────────────────────────────────────
local function lastOnline(i)
  local y, m, d, h = call(G("GetGuildRosterLastOnline"), i)
  return ((((y or 0) * 365 + (m or 0) * 30 + (d or 0)) * 24) + (h or 0)) * 3600
end
-- { full, rank, rankName, level, class, note, officerNote, online, last (seg), guid, index }
local function members()
  local out = {}
  for i = 1, call(G("GetNumGuildMembers")) or 0 do
    local full, rankName, rankIndex, level, _, _, note, officerNote, online, _, class, _, _, _, _, _, guid = GetGuildRosterInfo(i)
    if full then
      out[#out + 1] = { full = full, name = short(full), rank = rankIndex or 0, rankName = rankName or "", level = level or 0, class = class,
        note = note or "", officerNote = officerNote or "", online = online and true or false, last = online and 0 or lastOnline(i), guid = guid, index = i }
    end
  end
  return out
end
local function rankNames()
  local out = {}
  for r = 0, (call(G("GuildControlGetNumRanks")) or 0) - 1 do out[r] = call(G("GuildControlGetRankName"), r + 1) end
  if not next(out) then for _, m in ipairs(members()) do out[m.rank] = m.rankName end end
  return out
end

-- ── Lo que sabe el sitio ─────────────────────────────────────────────────────────────────────
local GAMES = { [1] = "retail", [2] = "era", [5] = "anniversary", [11] = "classic", [14] = "classic", [19] = "classic", [18] = "forever" }
local function webMembers()
  local src = rawget(_G, "RebirthTrackGuildWeb")
  local out = {}
  local list = type(src) == "table" and type(src.members) == "table" and src.members[GAMES[WOW_PROJECT_ID or 0] or ""] or {}
  for _, line in ipairs(type(list) == "table" and list or {}) do
    local f = {}
    for v in (tostring(line) .. ";"):gmatch("([^;]*);") do f[#f + 1] = v end
    if f[1] == "gw1" and (f[2] or "") ~= "" then
      out[lower(f[2])] = { main = f[3] ~= "" and f[3] or nil, attended = tonumber(f[4]), raids = tonumber(f[5]), discord = f[6] ~= "" and f[6] or nil, profs = f[7] ~= "" and f[7] or nil }
    end
  end
  return out
end
-- El principal de un personaje: el sitio (misma cuenta) o la nota «Alt de X».
-- Principal puesto a mano por un oficial (4º campo del gm, sincronizado por la red): «!» = no es alt.
local function manualMain(full)
  local g = S.get("gm", full)
  local v = g and S.fields(g.data)[4]
  if v and v ~= "" then return v end
end
local function mainOf(m, web)
  local man = manualMain(m.full)
  if man == "!" then return nil end
  if man and lower(man) ~= lower(m.full) then return man end
  local w = web[lower(m.full)]
  if w and w.main and lower(w.main) ~= lower(m.full) then return w.main end
  local n = (m.note or ""):match("^[Aa]lt de (.+)$") or (m.note or ""):match("^[Aa]lt of (.+)$")
  if n and lower(n) ~= lower(m.full) then return (n:gsub("%s+$", "")) end
  return nil
end

-- ── Registro (gl) ────────────────────────────────────────────────────────────────────────────
local function logPut(kind, name, detail, by, t)
  local key = kind .. "|" .. name .. "|" .. day(t)
  local cur = S.get("gl", key)
  if cur then
    local f = S.fields(cur.data)
    if (f[4] or "") ~= "" or (by or "") == "" then return cur end -- ya está (y con quién lo hizo, si se sabe)
  end
  return S.put("gl", key, table.concat({ kind, name, detail or "", by or "" }, "\t"))
end
local function logOf(name)
  local out = {}
  for _, r in ipairs(S.list("gl")) do
    local f = S.fields(r.data)
    if not name or lower(f[2]) == lower(name) then out[#out + 1] = { kind = f[1], name = f[2], detail = f[3] or "", by = f[4] or "", at = r.at } end
  end
  table.sort(out, function(a, b) return a.at > b.at end)
  return out
end
local function joinedOf(name)
  local g = S.get("gm", name)
  local f = g and S.fields(g.data)
  if f and tonumber(f[1]) then return tonumber(f[1]), f[2] ~= "" and f[2] or nil end
  local first, by
  for _, e in ipairs(logOf(name)) do if e.kind == "j" and (not first or e.at < first) then first, by = e.at, e.by ~= "" and e.by or nil end end
  return first, by
end

-- Diferencias entre dos fotos de la lista: entradas, salidas, rangos, niveles y notas.
local invited, kicked = {}, {}
local function snapshotKey(m) return table.concat({ m.rank, m.level, #m.note, (m.note:gsub("[^%w]", "")):sub(1, 30), #m.officerNote }, ";") end
local function diff(prev, list, names)
  local now = time()
  local seen = {}
  local maxLevel = (G("GetMaxPlayerLevel") and GetMaxPlayerLevel()) or 60
  for _, m in ipairs(list) do
    seen[m.full] = true
    local old = prev[m.full]
    if not old then
      local gone = false
      for _, e in ipairs(logOf(m.full)) do if e.kind == "l" or e.kind == "k" then gone = true; break end end
      logPut(gone and "r" or "j", m.full, "", invited[lower(short(m.full))] or "", now)
    else
      local f = {}
      for v in (old .. ";"):gmatch("([^;]*);") do f[#f + 1] = v end
      local orank, olevel = tonumber(f[1]), tonumber(f[2])
      if orank and orank ~= m.rank then
        logPut(m.rank < orank and "p" or "d", m.full, ((names[orank] or orank) .. " → " .. (names[m.rank] or m.rankName)), "", now)
      end
      if olevel and m.level > olevel and (m.level == maxLevel or m.level % 10 == 0) then logPut("v", m.full, tostring(m.level), "", now) end
      if f[3] ~= tostring(#m.note) or f[4] ~= (m.note:gsub("[^%w]", "")):sub(1, 30) then logPut("n", m.full, T("pubChanged"), "", now) end
      if f[5] and f[5] ~= tostring(#m.officerNote) and (#m.officerNote > 0 or tonumber(f[5]) > 0) then logPut("n", m.full, T("noteChanged"), "", now) end
    end
  end
  for full in pairs(prev) do
    if not seen[full] then
      local k = kicked[lower(short(full))]
      logPut(k and "k" or "l", full, "", k or "", now)
    end
  end
end
local snapAt = 0
local function snapshot(force)
  if not (IsInGuild and IsInGuild()) or (not force and time() - snapAt < 60) then return end
  local list = members()
  if #list == 0 then return end
  snapAt = time()
  local d = db()
  local guild = call(G("GetGuildInfo"), "player") or ""
  local names = rankNames()
  local cur = {}
  for _, m in ipairs(list) do cur[m.full] = snapshotKey(m) end
  if d.prev and d.prevGuild == guild then diff(d.prev, list, names) end
  d.prev, d.prevGuild = cur, guild
end

-- Avisos del juego: dicen quién ascendió, expulsó o invitó.
local function pattern(fmt)
  if type(fmt) ~= "string" then return nil end
  local order, n = {}, 0
  local p = fmt:gsub("%%(%d)%$s", function(i) order[#order + 1] = tonumber(i); return "\1" end)
  p = p:gsub("%%s", function() n = n + 1; order[#order + 1] = n; return "\1" end)
  p = p:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
  p = p:gsub("\1", "(.+)")
  return "^" .. p .. "$", order
end
local function match(msg, fmt)
  local p, order = pattern(fmt)
  if not p then return nil end
  local caps = { msg:match(p) }
  if #caps == 0 then return nil end
  local out = {}
  for i, pos in ipairs(order) do out[pos] = caps[i] end
  return out
end
local function onSystem(msg)
  if U.secret(msg) then return end -- en Forever, a veces (en instancias o combate) llega secreto
  local names = rankNames()
  local function rankIdx(rn) for i, n in pairs(names) do if n == rn then return i end end end
  local r = match(msg, G("ERR_GUILD_PROMOTE_SSS"))
  if r then
    local new = rankIdx(r[3])
    logPut("p", r[2], ((new and names[new + 1]) and (names[new + 1] .. " → ") or "") .. r[3], r[1]); return
  end
  r = match(msg, G("ERR_GUILD_DEMOTE_SSS"))
  if r then
    local new = rankIdx(r[3])
    logPut("d", r[2], ((new and names[new - 1]) and (names[new - 1] .. " → ") or "") .. r[3], r[1]); return
  end
  r = match(msg, G("ERR_GUILD_REMOVE_SS"))
  if r then kicked[lower(short(r[1]))] = r[2]; logPut("k", r[1], "", r[2]); return end
  r = match(msg, G("ERR_GUILD_INVITE_S"))
  if r then invited[lower(short(r[1]))] = S.myName(); return end
end

-- ── Reglas y sugerencias ─────────────────────────────────────────────────────────────────────
local function rules()
  local out = {}
  for _, r in ipairs(S.list("pr")) do
    if r.key ~= "inactive" then
      local f = S.fields(r.data)
      local from, to = tonumber(r.key), tonumber(f[1])
      if from and to then out[#out + 1] = { from = from, to = to, days = tonumber(f[2]) or 0, pct = tonumber(f[3]) or 0 } end
    end
  end
  table.sort(out, function(a, b) return a.from > b.from end)
  return out
end
local function inactiveDays()
  local r = S.get("pr", "inactive")
  return (r and tonumber(r.data)) or 14
end
local function suggestions(list, web)
  local out = {}
  local now = time()
  for _, rule in ipairs(rules()) do
    for _, m in ipairs(list) do
      if m.rank == rule.from and not mainOf(m, web) then
        local joined = joinedOf(m.full)
        local days = joined and math.floor((now - joined) / 86400) or nil
        local w = web[lower(m.full)] or {}
        local pct = (w.raids and w.raids > 0) and math.floor((w.attended or 0) * 100 / w.raids) or 0
        local okTime, okAtt = days and days >= rule.days, pct >= rule.pct
        out[#out + 1] = { m = m, rule = rule, days = days, pct = pct, att = w.raids and ((w.attended or 0) .. "/" .. w.raids) or "—", ok = okTime and okAtt, okTime = okTime, okAtt = okAtt }
      end
    end
  end
  table.sort(out, function(a, b) if a.ok ~= b.ok then return a.ok end return (a.days or 0) > (b.days or 0) end)
  return out
end
local function inactives(list, web)
  local limit = inactiveDays() * 86400
  local activeMain = {}
  for _, m in ipairs(list) do
    if m.last < limit then
      activeMain[lower(m.full)] = true
      local main = mainOf(m, web)
      if main then activeMain[lower(main)] = true end
    end
  end
  local out = {}
  for _, m in ipairs(list) do
    if m.last >= limit then
      local main = mainOf(m, web)
      if not (main and activeMain[lower(main)]) and not activeMain[lower(m.full)] then out[#out + 1] = { m = m, main = main } end
    end
  end
  table.sort(out, function(a, b) return a.m.last > b.m.last end)
  return out
end

-- ── Acciones ─────────────────────────────────────────────────────────────────────────────────
local function whisper(full)
  if ChatFrame_SendTell then ChatFrame_SendTell(full) elseif ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. full .. " ") end
end
local function inviteGroup(full)
  local f = (C_PartyInfo and C_PartyInfo.InviteUnit) or G("InviteUnit")
  call(f, full)
end
local function promote(full)
  if not call(G("CanGuildPromote")) then say(T("noPerm")); return end
  call(G("GuildPromote"), full)
end
local function demote(full)
  if not call(G("CanGuildDemote")) then say(T("noPerm")); return end
  call(G("GuildDemote"), full)
end
StaticPopupDialogs["REBIRTHTRACK_GUILD_KICK"] = {
  text = "%s", button1 = YES or "Sí", button2 = NO or "No", timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
  OnAccept = function(_, data) call(G("GuildUninvite"), data) end,
}
local function kick(full)
  if not call(G("CanGuildRemove")) then say(T("noPerm")); return end
  local d = call(G("StaticPopup_Show"), "REBIRTHTRACK_GUILD_KICK", T("kickConfirm"):format(full))
  if d then d.data = full end
end

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────────
local W, H, ROW = 860, 640, 22
local win, tab = nil, "members"
local filter, rankFilter, groupAlts, logFilter = "", nil, true, { j = true, r = true, l = true, k = true, p = true, d = true, n = true, v = true }
local selected
local refresh
local showOffline, picked, scroll = false, {}, 0
local VISIBLE = 14

local function rowAt(i, h)
  local r = win.rows[i]
  if not r then r = U.row(win.list, h or ROW, i); r.cells = {}; if r.RegisterForClicks then r:RegisterForClicks("AnyUp") end; win.rows[i] = r end
  r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -((win.rowTop or 0) + (i - 1) * (h or ROW))); r:SetPoint("RIGHT", win.list, "RIGHT", 0, 0); r:SetHeight(h or ROW)
  for _, c in pairs(r.cells) do c:Hide() end
  for _, b in ipairs(r.btns or {}) do b:Hide() end
  if r.chk then r.chk:Hide() end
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
local function rowButton(r, i, text, kind, onClick, x)
  r.btns = r.btns or {}
  local b = r.btns[i] or U.button(r, "", nil, nil, { h = 18 })
  r.btns[i] = b
  b:SetLabel(text); b:SetKind(kind); b:SetScript("OnClick", onClick)
  b:ClearAllPoints(); b:SetPoint("RIGHT", r, "RIGHT", x, 0); b:Show()
  return b
end
local function hideRows(from) for i = from, #win.rows do win.rows[i]:Hide() end end
local function colored(name, class)
  local cc = U.classColor(class or U.classOf(name))
  return ("|cff%02x%02x%02x%s|r"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), U.fullName(name))
end
local function lastText(m) return m.online and hex(U.HEX.green, T("online")) or T("ago"):format(span(m.last)) end

-- Menú de clic derecho (el mismo de Eventos: un marco propio, sin las funciones del juego).
local menu
local function showMenu(title, items, anchor)
  if not menu then
    menu = U.window("RebirthTrackGuildMenu", 150, 10, "", { noEsc = false })
    menu:SetFrameStrata("DIALOG"); menu.btns = {}
  end
  menu.title:SetText(title)
  for _, b in ipairs(menu.btns) do b:Hide() end
  for i, it in ipairs(items) do
    local b = menu.btns[i] or U.button(menu, "", nil, nil, { w = 134 }); menu.btns[i] = b
    b:SetLabel(it[1]); b:SetScript("OnClick", function() menu:Hide(); it[2]() end)
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", 8, menu.top - 6 - (i - 1) * 24); b:Show()
  end
  menu:SetHeight(-menu.top + 12 + #items * 24)
  menu:ClearAllPoints()
  if anchor then menu:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 4, 0) else menu:SetPoint("CENTER") end
  menu:Show()
end
local function openMenu(m, anchor)
  showMenu(m.full, {
    { T("whisper"), function() whisper(m.full) end }, { T("invite"), function() inviteGroup(m.full) end },
    { T("promote"), function() promote(m.full) end }, { T("demote"), function() demote(m.full) end },
    { T("notes"), function() selected = m.full; refresh() end }, { T("kick"), function() kick(m.full) end },
  }, anchor)
end

-- Juntar / separar alts a mano: se guarda en el 4º campo del gm (solo oficiales), viaja por la red de
-- addons al instante y llega a la web con el resto de los datos compartidos.
local function setMain(full, main)
  local g = S.get("gm", full)
  local f = g and S.fields(g.data) or {}
  return S.put("gm", full, table.concat({ f[1] or "", f[2] or "", f[3] or "", main or "" }, "\t"))
end
local function pickedList()
  local out = {}
  for full in pairs(picked) do out[#out + 1] = full end
  table.sort(out)
  return out
end
local function mergeInto(main)
  local n = 0
  for _, full in ipairs(pickedList()) do
    if full == main then setMain(full, "!") elseif setMain(full, main) then n = n + 1 end
  end
  picked = {}
  say(T("merged"):format(n, main))
  refresh()
end
local function splitPicked()
  local n = 0
  for _, full in ipairs(pickedList()) do if setMain(full, "!") then n = n + 1 end end
  picked = {}
  say(T("split"):format(n))
  refresh()
end

local function renderCard(m, web)
  local c = win.card
  c:Show()
  for _, x in ipairs(c.kids) do x:Hide() end
  c.kids = {}
  local y = -10
  local function line(text, font, color)
    local fs = U.font(c, font or "GameFontHighlightSmall", color or C.text, "LEFT")
    fs:SetPoint("TOPLEFT", 10, y); fs:SetWidth(230); fs:SetText(text)
    c.kids[#c.kids + 1] = fs
    y = y - math.max(14, (fs.GetStringHeight and fs:GetStringHeight() or 12) + 4)
    return fs
  end
  local function label(text) y = y - 4; line(ns.ui.upper(text), "GameFontNormalSmall", C.muted) end
  local w = web[lower(m.full)] or {}
  line(colored(m.full, m.class), "GameFontNormal")
  local since
  for _, e in ipairs(logOf(m.full)) do if e.kind == "p" or e.kind == "d" then since = e.at; break end end
  line(("%s %d · %s%s"):format(m.class and (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[m.class] or m.class) or "", m.level, m.rankName,
    since and (" " .. T("since"):format(fmtDate(since))) or ""), nil, C.muted)
  label(T("inGuild"))
  local joined, by = joinedOf(m.full)
  line(joined and (T("joinedOn"):format(date("%d/%m/%Y", joined)) .. (by and T("invitedBy"):format(by) or "")) or T("none"))
  local back = 0
  for _, e in ipairs(logOf(m.full)) do if e.kind == "r" then back = back + 1 end end
  if back > 0 then line(T("returned"):format(back), nil, C.muted) end
  local alts = {}
  for _, o in ipairs(members()) do if o.full ~= m.full and lower(mainOf(o, web) or "") == lower(m.full) then alts[#alts + 1] = colored(o.full, o.class) .. " " .. o.level end end
  if #alts > 0 then label(T("altsOf")); line(table.concat(alts, "\n")) end
  if w.raids then label(T("raids")); line(T("attLine"):format(w.attended or 0, w.raids)) end
  local hist = {}
  for _, e in ipairs(logOf(m.full)) do if e.kind == "p" or e.kind == "d" then hist[#hist + 1] = ("%s (%s%s)"):format(U.arrows(e.detail), fmtDate(e.at), e.by ~= "" and (", " .. T("by"):format(U.fullName(e.by))) or "") end end
  if #hist > 0 then label(T("ranks")); line(table.concat(hist, "\n")) end
  if m.note ~= "" then label(T("pubNote")); line(m.note) end
  if m.officerNote ~= "" then label(T("offNote")); line(m.officerNote) end
  if w.profs then label(T("profs")); line(w.profs) end
  if w.discord then label(T("discord")); line(w.discord) end
  label(T("gmNote"))
  local g = S.get("gm", m.full)
  local gf = g and S.fields(g.data) or {}
  c.note:ClearAllPoints(); c.note:SetPoint("TOPLEFT", 10, y); c.note:SetText(gf[3] or ""); c.note:Show()
  c.note:EnableMouse(ns.iAmOfficer and ns.iAmOfficer())
  c.saveNote:SetShown(ns.iAmOfficer and ns.iAmOfficer() or false)
  c.saveNote:SetScript("OnClick", function()
    local j, b = joinedOf(m.full)
    S.put("gm", m.full, table.concat({ j or "", b or "", ((c.note:GetText() or ""):gsub("[\t\n]", " ")), manualMain(m.full) or "" }, "\t"))
    c.note:ClearFocus(); refresh()
  end)
  c.btnW:SetScript("OnClick", function() whisper(m.full) end)
  c.btnI:SetScript("OnClick", function() inviteGroup(m.full) end)
  c.btnP:SetScript("OnClick", function() promote(m.full) end)
end

local function renderMembers()
  win.head:Show(); win.search:Show(); win.rankBtn:Show(); win.altsBtn:Show(); win.offChk:Show(); win.colHead:Show()
  win.rowTop = 20
  win.offChk:SetChecked(showOffline)
  local web = webMembers()
  local all = members()
  local online = 0
  for _, m in ipairs(all) do if m.online then online = online + 1 end end
  win.count:SetText(T("total"):format(#all, online))
  local names = rankNames()
  win.rankBtn:SetLabel(rankFilter and T("rankOnly"):format(names[rankFilter] or rankFilter) or T("allRanks"))
  win.altsBtn:SetKind(groupAlts and "on" or "off")
  local q = lower(filter)
  local altsOf = {}
  for _, m in ipairs(all) do local main = mainOf(m, web); if main then altsOf[lower(main)] = altsOf[lower(main)] or {}; table.insert(altsOf[lower(main)], m) end end
  local list = {}
  for _, m in ipairs(all) do
    local isAlt = mainOf(m, web) ~= nil
    local match = q == "" or lower(m.full):find(q, 1, true) or lower(m.note):find(q, 1, true)
    if not match and q ~= "" then for _, a in ipairs(altsOf[lower(m.full)] or {}) do if lower(a.full):find(q, 1, true) then match = true end end end
    local visible = showOffline or m.online or picked[m.full]
    if not visible and groupAlts then for _, a in ipairs(altsOf[lower(m.full)] or {}) do if a.online then visible = true end end end
    if match and visible and (not rankFilter or m.rank == rankFilter) and not (groupAlts and isAlt) then list[#list + 1] = m end
  end
  table.sort(list, function(a, b) if a.online ~= b.online then return a.online end if a.rank ~= b.rank then return a.rank < b.rank end return a.full < b.full end)
  scroll = math.max(0, math.min(scroll, #list - VISIBLE))
  win.maxScroll = math.max(0, #list - VISIBLE)
  local officer = ns.iAmOfficer and ns.iAmOfficer() or false
  local i = 0
  for idx = scroll + 1, math.min(#list, scroll + VISIBLE) do
    local m = list[idx]
    i = i + 1
    local r = rowAt(i)
    if officer then
      r.chk = r.chk or U.check(r, nil, nil, 12)
      r.chk:ClearAllPoints(); r.chk:SetPoint("LEFT", 8, 0); r.chk:Show()
      r.chk:SetChecked(picked[m.full])
      r.chk:SetScript("OnClick", function() picked[m.full] = (not picked[m.full]) or nil; refresh() end)
    end
    local w = web[lower(m.full)] or {}
    local alts = altsOf[lower(m.full)] or {}
    local joined = joinedOf(m.full)
    cell(r, "n", 28, 150, colored(m.full, m.class))
    cell(r, "l", 180, 30, tostring(m.level))
    cell(r, "r", 212, 80, m.rankName)
    cell(r, "a", 294, 110, #alts == 1 and colored(alts[1].full, alts[1].class) or (#alts > 1 and T("nAlts"):format(#alts) or (mainOf(m, web) and T("altOf"):format(mainOf(m, web)) or (manualMain(m.full) == "!" and hex(U.HEX.muted, T("isMain")) or T("none")))))
    cell(r, "j", 406, 50, fmtDate(joined))
    cell(r, "o", 458, 80, lastText(m))
    cell(r, "t", 540, 50, w.raids and w.raids > 0 and (math.floor((w.attended or 0) * 100 / w.raids) .. "%") or T("none"))
    r:SetScript("OnClick", function(self, btn)
      if btn == "RightButton" then openMenu(m, self) else selected = m.full; refresh() end
    end)
    if selected == m.full then r.bgT:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1) end
  end
  hideRows(i + 1)
  local nPick = 0
  for _ in pairs(picked) do nPick = nPick + 1 end
  win.footHint:SetText(nPick > 0 and "" or T("hint"))
  win.mergeBtn:SetLabel(T("mergeAlts"):format(nPick)); win.mergeBtn:SetShown(nPick >= 2)
  win.splitBtn:SetShown(nPick >= 1); win.clearBtn:SetShown(nPick >= 1)
  if selected then
    for _, m in ipairs(all) do if m.full == selected then renderCard(m, web) end end
  end
end

local function renderLog()
  local i = 0
  local f = win.filters
  for k, b in pairs(f) do b:Show(); b:SetKind(logFilter[b.kinds[1]] and "on" or "off") end
  for _, e in ipairs(logOf()) do
    if logFilter[e.kind] then
      i = i + 1
      if i > 16 then break end
      local r = rowAt(i)
      local when = day(e.at) == day() and date("%H:%M", e.at) or date("%d/%m %H:%M", e.at)
      cell(r, "w", 8, 90, hex(U.HEX.muted, when))
      local kc = (e.kind == "j" or e.kind == "r" or e.kind == "p") and U.HEX.green or (e.kind == "l" or e.kind == "k" or e.kind == "d") and U.HEX.red or U.HEX.amber
      cell(r, "k", 100, 80, hex(kc, T("t_" .. e.kind)))
      local detail = U.arrows(e.detail)
      if e.kind == "v" then detail = T("level"):format(tonumber(e.detail) or 0) end
      cell(r, "n", 182, 480, colored(e.name) .. (detail ~= "" and (" " .. hex(U.HEX.muted, detail)) or "") .. (e.by ~= "" and (" " .. hex(U.HEX.muted, T("by"):format(U.fullName(e.by)))) or ""))
    end
  end
  if i == 0 then local r = rowAt(1); cell(r, "n", 8, 600, hex(U.HEX.muted, T("emptyLog"))); i = 1 end
  hideRows(i + 1)
  win.footHint:SetText(T("logHint"))
end

local function renderInactive()
  local web = webMembers()
  win.count:SetText(T("moreThan"):format(inactiveDays()))
  local i = 0
  for _, x in ipairs(inactives(members(), web)) do
    i = i + 1
    if i > 16 then break end
    local r = rowAt(i)
    cell(r, "n", 8, 240, colored(x.m.full, x.m.class) .. (x.main and (" " .. hex(U.HEX.muted, T("altOf"):format(x.main))) or ""))
    cell(r, "r", 250, 160, hex(U.HEX.muted, x.m.rankName .. " · " .. x.m.level))
    cell(r, "d", 412, 80, hex(U.HEX.red, T("days"):format(math.floor(x.m.last / 86400))))
    rowButton(r, 1, T("kick"), "dng", function() kick(x.m.full) end, -6)
    rowButton(r, 2, T("notes"), nil, function() tab = "members"; selected = x.m.full; refresh() end, -70)
  end
  hideRows(i + 1)
  win.footHint:SetText(T("inactiveHint"))
end

local function renderPromo()
  local web = webMembers()
  local names = rankNames()
  local rs = rules()
  local i = 0
  for _, rule in ipairs(rs) do
    i = i + 1
    local r = rowAt(i)
    cell(r, "n", 8, 640, hex(U.HEX.gold, T("ruleLine"):format(names[rule.from] or rule.from, names[rule.to] or rule.to, rule.days, rule.pct)))
  end
  if #rs == 0 then i = i + 1; local r = rowAt(i); cell(r, "n", 8, 640, hex(U.HEX.muted, T("noRules"))) end
  for _, s in ipairs(suggestions(members(), web)) do
    i = i + 1
    if i > 16 then break end
    local r = rowAt(i)
    cell(r, "n", 8, 220, colored(s.m.full, s.m.class))
    cell(r, "d", 230, 200, hex(U.HEX.muted, T("sugLine"):format(s.days or 0, s.att)))
    cell(r, "s", 432, 140, s.ok and hex(U.HEX.green, T("ready"):format(names[s.rule.to] or s.rule.to)) or hex(U.HEX.amber, not s.okTime and T("missTime") or T("missAtt")))
    if s.ok then rowButton(r, 1, T("promote"), "pri", function() promote(s.m.full) end, -6) end
  end
  hideRows(i + 1)
  win.footHint:SetText(T("promoHint"))
end

function refresh()
  if not win or not win:IsShown() then return end
  local web = webMembers()
  local list = members()
  local nIn, nPro = #inactives(list, web), 0
  for _, s in ipairs(suggestions(list, web)) do if s.ok then nPro = nPro + 1 end end
  win.tabs:Update(tab, { inactive = nIn > 0 and nIn or nil, promo = nPro > 0 and nPro or nil, hot = "promo" })
  win.card:Hide(); win.search:Hide(); win.rankBtn:Hide(); win.altsBtn:Hide(); win.offChk:Hide(); win.colHead:Hide()
  win.mergeBtn:Hide(); win.splitBtn:Hide(); win.clearBtn:Hide()
  win.rowTop = 0
  for _, b in pairs(win.filters) do b:Hide() end
  win.count:SetText("")
  if tab == "members" then renderMembers() elseif tab == "log" then renderLog() elseif tab == "inactive" then renderInactive() else renderPromo() end
end

local function build()
  local guild = call(G("GetGuildInfo"), "player")
  win = U.window("RebirthTrackGuild", W, H, T("title") .. (guild and (" · " .. guild) or ""), { point = db().winPos or { "CENTER", 0, 40 },
    onMoved = function(self) local a, _, _, x, y = self:GetPoint(1); db().winPos = { a, x, y } end })
  win.tabs = U.tabs(win, win.top, { { "members", T("tMembers") }, { "log", T("tLog") }, { "inactive", T("tInactive") }, { "promo", T("tPromo") } },
    function(k) tab = k; refresh() end)
  local y = win.top - 31
  win.head = CreateFrame("Frame", nil, win); win.head:SetPoint("TOPLEFT", 1, y); win.head:SetPoint("TOPRIGHT", -1, y); win.head:SetHeight(34)
  win.search = U.input(win.head, 180, 22, T("search")); win.search:SetPoint("LEFT", 10, 0)
  win.search:SetScript("OnTextChanged", function(self) filter = self:GetText() or ""; if self.updatePlaceholder then self:updatePlaceholder() end; refresh() end)
  win.rankBtn = U.button(win.head, "", nil, function()
    local names = rankNames()
    local maxR = -1
    for r in pairs(names) do maxR = math.max(maxR, r) end
    if rankFilter == nil then rankFilter = 0 elseif rankFilter >= maxR then rankFilter = nil else rankFilter = rankFilter + 1 end
    refresh()
  end)
  win.rankBtn:SetPoint("LEFT", win.search, "RIGHT", 6, 0)
  win.altsBtn = U.button(win.head, T("joinAlts"), "on", function() groupAlts = not groupAlts; refresh() end)
  win.altsBtn:SetPoint("LEFT", win.rankBtn, "RIGHT", 6, 0)
  win.offChk = U.check(win.head, T("offline"), function(on) showOffline = on; scroll = 0; refresh() end)
  win.offChk:SetPoint("LEFT", win.altsBtn, "RIGHT", 10, 0)
  win.count = U.font(win.head, "GameFontHighlightSmall", C.muted, "RIGHT"); win.count:SetPoint("RIGHT", -10, 0)
  -- Filtros del registro (en el mismo lugar que la búsqueda).
  win.filters = {}
  local x = 10
  for _, f in ipairs({ { "f_in", { "j", "r" } }, { "f_out", { "l", "k" } }, { "f_rank", { "p", "d" } }, { "f_note", { "n" } }, { "f_lvl", { "v" } } }) do
    local b = U.button(win.head, T(f[1]), "on", function(self) local on = not logFilter[self.kinds[1]]; for _, k in ipairs(self.kinds) do logFilter[k] = on end; refresh() end)
    b.kinds = f[2]; b:SetPoint("LEFT", x, 0); x = x + b:GetWidth() + 6
    win.filters[f[1]] = b
  end
  win.list = CreateFrame("Frame", nil, win); win.list:SetPoint("TOPLEFT", 1, y - 34); win.list:SetPoint("BOTTOMRIGHT", -1, 37)
  win.rows = {}
  -- Títulos de las columnas de Miembros (mismas x que las celdas).
  win.colHead = CreateFrame("Frame", nil, win.list)
  win.colHead:SetPoint("TOPLEFT", 0, 0); win.colHead:SetPoint("TOPRIGHT", 0, 0); win.colHead:SetHeight(20)
  U.fill(win.colHead, C.sub, 1)
  for _, c in ipairs({ { 28, 150, "name" }, { 180, 30, "lvl" }, { 212, 80, "rank" }, { 294, 110, "alts" }, { 406, 50, "joined" }, { 458, 80, "last" }, { 540, 50, "att" } }) do
    local fs = U.font(win.colHead, "GameFontNormalSmall", C.muted, "LEFT")
    fs:SetPoint("LEFT", c[1], 0); fs:SetWidth(c[2]); fs:SetText(T(c[3]))
  end
  local attTip = CreateFrame("Frame", nil, win.colHead); attTip:SetPoint("LEFT", 540, 0); attTip:SetSize(50, 20)
  attTip:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("att8"), 1, 1, 1, true); GameTooltip:Show() end)
  attTip:SetScript("OnLeave", function() GameTooltip:Hide() end)
  if attTip.EnableMouse then attTip:EnableMouse(true) end
  win.list:EnableMouseWheel(true)
  win.list:SetScript("OnMouseWheel", function(_, d)
    if tab ~= "members" then return end
    scroll = math.max(0, math.min(win.maxScroll or 0, scroll - (d or 0) * 3)); refresh()
  end)
  -- Ficha a la derecha (tapa parte de la lista).
  win.card = CreateFrame("Frame", nil, win)
  win.card:SetPoint("TOPRIGHT", -1, y - 34); win.card:SetPoint("BOTTOMRIGHT", -1, 37); win.card:SetWidth(250)
  win.card:SetFrameLevel((win.list:GetFrameLevel() or 1) + 5)
  U.fill(win.card, C.strip, 1); U.edge(win.card, C.line, 1)
  win.card.kids = {}
  win.card.note = U.input(win.card, 230, 22, ""); win.card.saveNote = U.button(win.card, T("saveNote"), nil, nil)
  win.card.saveNote:SetPoint("BOTTOMLEFT", 10, 34)
  win.card.btnW = U.button(win.card, T("whisper"), nil, nil); win.card.btnW:SetPoint("BOTTOMLEFT", 10, 8)
  win.card.btnI = U.button(win.card, T("invite"), nil, nil); win.card.btnI:SetPoint("LEFT", win.card.btnW, "RIGHT", 4, 0)
  win.card.btnP = U.button(win.card, T("promote"), "pri", nil); win.card.btnP:SetPoint("LEFT", win.card.btnI, "RIGHT", 4, 0)
  local cl = U.iconButton(win.card, 18, "×", function() selected = nil; refresh() end); cl:SetPoint("TOPRIGHT", -4, -4)
  win.card:Hide()
  local ft = U.footer(win, 36)
  win.footHint = U.font(ft, "GameFontHighlightSmall", C.muted, "LEFT"); win.footHint:SetPoint("LEFT", 10, 0)
  win.mergeBtn = U.button(ft, T("mergeAlts"):format(0), "pri", function(self)
    local items = {}
    for _, full in ipairs(pickedList()) do items[#items + 1] = { (full:gsub("%-.*$", "")), function() mergeInto(full) end } end
    showMenu(T("pickMain"), items, nil)
  end)
  win.mergeBtn:SetPoint("LEFT", 10, 0)
  win.splitBtn = U.button(ft, T("splitAlts"), nil, splitPicked); win.splitBtn:SetPoint("LEFT", win.mergeBtn, "RIGHT", 6, 0)
  win.clearBtn = U.button(ft, T("clearSel"), nil, function() picked = {}; refresh() end); win.clearBtn:SetPoint("LEFT", win.splitBtn, "RIGHT", 6, 0)
  win.mergeBtn:Hide(); win.splitBtn:Hide(); win.clearBtn:Hide()
  -- Se agranda desde abajo a la derecha: entran más filas.
  local function fit(f) VISIBLE = math.max(5, math.floor(((f:GetHeight() or H) - 33 - 31 - 34 - 20 - 37) / ROW)) end
  U.resizable(win, "guild", W, 360, function(f) fit(f); if refresh then pcall(refresh) end end)
  fit(win)
end

local function open(which)
  if not win then build() end
  if which then tab = which end
  call(G("C_GuildInfo") and C_GuildInfo.GuildRoster or G("GuildRoster"))
  win:Show()
  refresh()
end
ns.openGuild = open

local f = CreateFrame("Frame")
for _, e in ipairs({ "GUILD_ROSTER_UPDATE", "CHAT_MSG_SYSTEM", "PLAYER_LOGIN" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, event, ...)
  if event == "GUILD_ROSTER_UPDATE" then snapshot(); refresh()
  elseif event == "CHAT_MSG_SYSTEM" then local msg = ...; if type(msg) == "string" then onSystem(msg); C_Timer.After(2, function() snapshot(true) end) end
  end
end)
S.on("gl", function() refresh() end)
S.on("gm", function() refresh() end)
S.on("pr", function() refresh() end)

ns._guild = { members = members, webMembers = webMembers, mainOf = mainOf, diff = diff, snapshot = snapshot, logOf = logOf, logPut = logPut, joinedOf = joinedOf,
  pattern = pattern, match = match, onSystem = onSystem, rules = rules, suggestions = suggestions, inactives = inactives, inactiveDays = inactiveDays,
  open = open, refresh = function() return refresh() end, win = function() return win end, select = function(n) selected = n end,
  manualMain = manualMain, setMain = setMain, pick = function(full, on) picked[full] = on or nil end, mergeInto = mergeInto, splitPicked = splitPicked,
  setOffline = function(v) showOffline = v end }
