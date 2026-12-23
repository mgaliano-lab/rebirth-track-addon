-- Rebirth Track · Ventana única
-- Una sola ventana con la columna de secciones a la izquierda. Cada módulo sigue armando su ventana con
-- U.window y no sabe nada de esto: si su nombre está en WINDOWS, al mostrarse se aloja acá adentro (sin
-- marco propio, ocupando el lugar del contenido). Clic derecho en una sección la separa como ventana
-- suelta, y otro clic derecho la devuelve.
-- Lo que se abre solo en plena banda (tiradas, avisos del consejo) no pasa por acá: sigue flotando.
local _, ns = ...
ns = ns or {}
local S = {}
ns.shell = S

local TEXTS = {
  es = {
    gRaid = "Banda", gLoot = "Botín", gGuild = "Guild", gMe = "Personaje",
    home = "Inicio", raid = "Preparación", boss = "Guía de jefes", players = "Jugadores", encounters = "Encuentros", deliveries = "Entregas",
    council = "Mesa de botín", myloot = "Mi botín", members = "Consejo", rules = "Reglas de botín", rolls = "Tiradas", history = "Historial",
    guild = "Miembros", ranks = "Rangos", positions = "Posiciones", recruit = "Invitador", events = "Eventos", requests = "Pedidos", profs = "Profesiones",
    guide = "Plan y guías", bank = "Banco", link = "Vincular", help = "Ayuda", options = "Ajustes",
    roleMl = "Botín maestro", roleCouncil = "Consejo", roleView = "Vista",
    tFloat = "Clic derecho: abrir en una ventana aparte", tDock = "Está en una ventana aparte. Clic derecho: volver a ponerla acá",
    mine = "Tu plan", src = "Guías",
    p_summary = "Resumen", p_talents = "Talentos", p_prof = "Profesiones", p_legacy = "Legado",
    g_bis = "Equipo", g_talentos = "Talentos", g_rotacion = "Rotación", g_profesiones = "Profesiones", g_botin = "Tablas de botín",
    g_armado = "Armado de raid", g_ranking = "Ranking de specs", g_attune = "Acceso a Onyxia",
    tagPlan = "lo que armaste en el sitio", tagSrc = "de wowtbc.gg",
  },
  en = {
    gRaid = "Raid", gLoot = "Loot", gGuild = "Guild", gMe = "Character",
    home = "Home", raid = "Preparation", boss = "Boss guides", players = "Players", encounters = "Encounters", deliveries = "Deliveries",
    council = "Loot desk", myloot = "My loot", members = "Council", rules = "Loot rules", rolls = "Rolls", history = "History",
    guild = "Members", ranks = "Ranks", positions = "Positions", recruit = "Recruiter", events = "Events", requests = "Requests", profs = "Professions",
    guide = "Plan and guides", bank = "Bank", link = "Link", help = "Help", options = "Settings",
    roleMl = "Loot master", roleCouncil = "Council", roleView = "Viewer",
    tFloat = "Right-click: open in its own window", tDock = "It is in its own window. Right-click: bring it back here",
    mine = "Your plan", src = "Guides",
    p_summary = "Summary", p_talents = "Talents", p_prof = "Professions", p_legacy = "Legacy",
    g_bis = "Gear", g_talentos = "Talents", g_rotacion = "Rotation", g_profesiones = "Professions", g_botin = "Loot tables",
    g_armado = "Raid builder", g_ranking = "Spec ranking", g_attune = "Onyxia attunement",
    tagPlan = "what you built on the site", tagSrc = "from wowtbc.gg",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TEXTS[l] or TEXTS.es)[k] or TEXTS.es[k] or k end

-- Medidas. PAGE_W/H es el lugar del contenido: los módulos arman sus ventanas con ese tamaño.
local SIDE_W, PAGE_W, PAGE_H, LIST_W, ITEM_H, GROUP_H = 160, 860, 640, 160, 20, 20
S.PAGE_W, S.PAGE_H, S.GUIDE_W = PAGE_W, PAGE_H, PAGE_W - LIST_W

-- Ventana del módulo → sección del menú.
local WINDOWS = {
  RebirthTrackFrame = "home", RebirthTrackRaid = "raid", RebirthTrackBossFrame = "boss",
  RebirthTrackPlayersFrame = "players", RebirthTrackEncountersFrame = "encounters", RebirthTrackDeliveriesFrame = "deliveries",
  RebirthTrackCouncilFrame = "council", RebirthTrackMyLootFrame = "myloot", RebirthTrackCouncilMembersFrame = "members", RebirthTrackLootRulesFrame = "rules",
  RebirthTrackRollsFrame = "rolls", RebirthTrackLootHistoryWin = "history",
  RebirthTrackGuild = "guild", RebirthTrackRanksFrame = "ranks", RebirthTrackPositionsFrame = "positions", RebirthTrackRecruitFrame = "recruit",
  RebirthTrackEventsFrame = "events", RebirthTrackRequestsFrame = "requests", RebirthTrackProfessionsFrame = "profs",
  RebirthTrackPlanFrame = "guide", RebirthTrackBisFrame = "guide", RebirthTrackBankFrame = "bank", RebirthTrackSettingsFrame = "options",
}

local function runner() return ns.councilDecides and ns.councilDecides() or false end
local function slash(cmd) return function() SlashCmdList.REBIRTHTRACK(cmd) end end
local MENU = {
  { "home", "info", slash("mostrar") },
  { group = "gRaid" },
  { "raid", "mechanics", slash("banda"), },
  { "players", "raiders", function() ns.openPlayers() end },
  { "encounters", "encounters", function() ns.openEncounters() end },
  { "boss", "boss", slash("jefes") },
  { group = "gLoot" },
  { "council", "desk", function() if ns.openCouncilTool then ns.openCouncilTool() end end, badge = "councilBadge", show = runner },
  { "myloot", "desk", function() if ns.openMyLoot then ns.openMyLoot("tonight") end end, badge = "councilBadge", show = function() return not runner() end },
  { "deliveries", "raids", function() ns.openDeliveries() end, badge = "deliveriesBadge", show = function() return ns.deliveriesBadge and (runner() or ns.deliveriesBadge() > 0) end },
  { "members", "council", function() if ns.openCouncilMembers then ns.openCouncilMembers() end end, show = runner },
  { "rules", "rules", function() if ns.openLootRules then ns.openLootRules() end end, show = runner },
  { "rolls", "rolls", slash("tiradas") },
  { "history", "ledger", slash("historial") },
  { group = "gGuild" },
  { "guild", "attendance", slash("guild") },
  { "ranks", "medal", slash("rangos") },
  { "positions", "observe", slash("posiciones") },
  { "recruit", "horn", slash("invitar") },
  { "events", "calendar", slash("eventos"), badge = "eventsBadge" },
  { "requests", "swap", slash("pedidos"), badge = "requestsBadge" },
  { "profs", "test", slash("profesiones") },
  { group = "gMe" },
  { "guide", "log", function() S.openGuide() end },
  { "bank", "loot", slash("banco") },
  { "link", "restore", slash("vincular"), action = true, show = function() return not (ns.isLinked and ns.isLinked()) end },
  { group = "" },
  { "help", "question", slash("ayuda"), action = true },
  { "options", "settings", slash("ajustes") },
}

local shell, current, switching = nil, nil, false -- current = la ventana alojada a la vista
local looseKey, opening = nil, nil -- la que se está abriendo suelta / desde el menú
local frames = {}                                 -- sección → ventana(s) ya armadas
local function db() return (ns.db and ns.db()) or {} end
local function floating(key) local f = db().shellFloat; return f and f[key] and true or false end

function S.glyph(parent, name, size, c)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetSize(size, size)
  t:SetTexture("Interface\\AddOns\\RebirthTrack\\media\\" .. name)
  function t.SetColor(self, cc) if self.SetVertexColor then self:SetVertexColor(cc[1], cc[2], cc[3], 1) end end
  t:SetColor(c or ns.ui.C.muted)
  return t
end

-- ── Lista de «Plan y guías»: el plan propio y la guía, en una sola columna ───────────────
local PLAN_ITEMS = { { "summary", "log" }, { "talents", "build" }, { "prof", "test" }, { "legacy", "medal" } }
local GUIDE_ITEMS = { { "bis", "loot" }, { "talentos", "build" }, { "rotacion", "share" }, { "profesiones", "test" }, { "botin", "ledger" }, { "armado", "raiders" }, { "ranking", "score" }, { "attune", "raids" } }
local guideAt = "p:summary"
local function forever() return ns.bisAvailable and ns.bisAvailable() end
function S.openGuide(at)
  at = at or guideAt
  local kind, key = at:match("^(%a):(.+)$")
  if kind == "g" and forever() then ns.openTbc(key, true)
  elseif ns.openPlan then ns.openPlan(nil, kind == "p" and key or "summary") end
end
-- Los módulos avisan qué vista muestran (también al entrar por /rt talentos, por ejemplo).
function S.guideAt(at) guideAt = at; if shell then S.update() end end

local function listItem(parent, i)
  local U, C = ns.ui, ns.ui.C
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(28)
  b.bgT = U.fill(b, C.hover, 1); b.line = U.tex(b, "ARTWORK", C.gold); b.line:SetWidth(2); b.line:SetPoint("TOPLEFT"); b.line:SetPoint("BOTTOMLEFT")
  b.ic = S.glyph(b, "log", 16); b.ic:SetPoint("LEFT", 10, 0)
  b.fs = U.font(b, "GameFontHighlightSmall", C.text, "LEFT"); b.fs:SetPoint("LEFT", 34, 0); b.fs:SetPoint("RIGHT", -4, 0)
  if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
  b:SetScript("OnClick", function(self) S.openGuide(self.at) end)
  return b
end
local function buildList()
  local U, C = ns.ui, ns.ui.C
  local l = CreateFrame("Frame", nil, shell)
  l:SetPoint("TOPLEFT", SIDE_W, -1); l:SetPoint("BOTTOMLEFT", SIDE_W, 1); l:SetWidth(LIST_W)
  U.fill(l, C.sub, 1)
  local r = U.tex(l, "ARTWORK", C.line); r:SetWidth(1); r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT")
  l.items, l.heads = {}, {}
  local y = -10
  local function head(key, tag, c)
    local h = U.font(l, "GameFontNormal", C.gold, "LEFT"); h:SetPoint("TOPLEFT", 10, y); h.key = key
    local s = U.font(l, "GameFontHighlightSmall", c, "LEFT"); s:SetPoint("TOPLEFT", 10, y - 16); s.key = tag
    s:SetWidth(LIST_W - 16)
    l.heads[#l.heads + 1] = h; l.heads[#l.heads + 1] = s
    y = y - 36
  end
  local function add(prefix, it)
    local b = listItem(l)
    b.at, b.key = prefix .. ":" .. it[1], prefix .. "_" .. it[1]
    b.ic:SetTexture("Interface\\AddOns\\RebirthTrack\\media\\" .. it[2])
    b:SetPoint("TOPLEFT", 4, y); b:SetPoint("RIGHT", l, "RIGHT", -5, 0)
    y = y - 29
    l.items[#l.items + 1] = b
  end
  head("mine", "tagPlan", C.green)
  for _, it in ipairs(PLAN_ITEMS) do add("p", it) end
  if forever() then
    y = y - 12
    head("src", "tagSrc", { 0.45, 0.68, 0.95 })
    for _, it in ipairs(GUIDE_ITEMS) do add("g", it) end
  end
  return l
end

-- ── La ventana ───────────────────────────────────────────────────────────────────────────
local function U_fit() ns.ui.fitScreen(shell, "shell") end
local function build()
  if shell then return shell end
  local U, C = ns.ui, ns.ui.C
  local d = db()
  shell = U.window("RebirthTrackShell", SIDE_W + PAGE_W, PAGE_H, "", { noClose = true, point = d.shellPos or { "CENTER", 0, 20 },
    onMoved = function(self) local a, _, _, x, y = self:GetPoint(); db().shellPos = { a, x, y } end })
  shell.header:Hide()
  U.scalable(shell, "shell"); U.fitScreen(shell, "shell")
  shell:Hide() -- (en WoW un marco nuevo arranca visible)
  -- Al cerrarla (Esc, la cruz de la sección) se esconde también la sección: así «¿está abierta?» sigue
  -- significando lo mismo para cada módulo.
  if shell.HookScript then shell:HookScript("OnHide", function()
    if UIParent.IsShown and not UIParent:IsShown() then return end -- Alt+Z esconde todo: no es cerrar
    if ns.shellClosed then ns.shellClosed() end
    local w = current
    if w and not switching then current = nil; w.rtHide(w) end
  end) end
  local side = CreateFrame("Frame", nil, shell)
  side:SetPoint("TOPLEFT", 1, -1); side:SetPoint("BOTTOMLEFT", 1, 1); side:SetWidth(SIDE_W - 1)
  U.fill(side, { 0.035, 0.041, 0.055 }, 1)
  local r = U.tex(side, "ARTWORK", C.line); r:SetWidth(1); r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT")
  local logo = side:CreateTexture(nil, "ARTWORK"); logo:SetSize(26, 26); logo:SetPoint("TOPLEFT", 10, -8); logo:SetTexture("Interface\\AddOns\\RebirthTrack\\icon")
  local name = U.font(side, "GameFontNormal", C.text, "LEFT"); name:SetPoint("TOPLEFT", 44, -8); name:SetText("Rebirth Track")
  shell.role = U.font(side, "GameFontHighlightSmall", C.gold, "LEFT"); shell.role:SetPoint("TOPLEFT", 44, -23)
  shell.side, shell.items, shell.groups = side, {}, {}
  for _, m in ipairs(MENU) do
    if m.group then
      local g = U.font(side, "GameFontHighlightSmall", C.muted, "LEFT"); g.key = m.group
      shell.items[#shell.items + 1] = { head = g }
    else
      local b = CreateFrame("Button", nil, side)
      b:SetHeight(ITEM_H)
      b.m, b.key = m, m[1]
      b.bgT = U.fill(b, C.hover, 1)
      b.line = U.tex(b, "ARTWORK", C.gold); b.line:SetWidth(2); b.line:SetPoint("TOPLEFT"); b.line:SetPoint("BOTTOMLEFT")
      b.ic = S.glyph(b, m[2], 16); b.ic:SetPoint("LEFT", 8, 0)
      b.fs = U.font(b, "GameFontHighlightSmall", C.muted, "LEFT"); b.fs:SetPoint("LEFT", 32, 0); b.fs:SetPoint("RIGHT", -24, 0)
      if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
      b.bd = CreateFrame("Frame", nil, b); b.bd:SetSize(18, 14); b.bd:SetPoint("RIGHT", -4, 0); U.fill(b.bd, C.action, 1)
      b.bdT = U.font(b.bd, "GameFontHighlightSmall", { 0.09, 0.075, 0.04 }, "CENTER"); b.bdT:SetPoint("CENTER", 0, 0)
      if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
      b:SetScript("OnClick", function(self, button)
        if button == "RightButton" and not m.action then S.toggleFloat(self.key) end
        S.open(self.key)
      end)
      b:SetScript("OnEnter", function(self)
        self.over = true; S.paint(self)
        if m.action then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(T(self.key), 1, 1, 1)
        GameTooltip:AddLine(T(floating(self.key) and "tDock" or "tFloat"), C.muted[1], C.muted[2], C.muted[3], true); GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function(self) self.over = false; S.paint(self); GameTooltip:Hide() end)
      shell.items[#shell.items + 1] = b
    end
  end
  return shell
end

function S.paint(b)
  local C = ns.ui.C
  local on = current and current.rtSection == b.key or false
  b.bgT:SetAlpha(on and 1 or (b.over and 0.55 or 0)); b.line:SetShown(on)
  local c = on and C.gold or C.muted
  b.ic:SetColor(c)
  c = on and { 1, 1, 1 } or (floating(b.key) and C.border or C.text)
  if b.fs.SetTextColor then b.fs:SetTextColor(c[1], c[2], c[3]) end
end

-- Textos, contadores y qué secciones se ven según quién sos.
function S.update()
  if not shell then return end
  local y = -48
  for _, b in ipairs(shell.items) do
    if b.head then
      b.head:SetText(b.head.key ~= "" and T(b.head.key) or "")
      y = y - 5
      b.head:ClearAllPoints(); b.head:SetPoint("TOPLEFT", shell.side, "TOPLEFT", 10, y - 2)
      y = y - (b.head.key ~= "" and GROUP_H - 4 or 2)
    else
      local on = not b.m.show or b.m.show()
      b:SetShown(on and true or false)
      if on then
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", shell.side, "TOPLEFT", 4, y); b:SetPoint("RIGHT", shell.side, "RIGHT", -5, 0)
        y = y - ITEM_H
        b.fs:SetText(T(b.key)); b.text = T(b.key)
        local fn = b.m.badge and ns[b.m.badge]
        local ok, n = pcall(fn or function() return 0 end)
        n = ok and tonumber(n) or 0
        b.bd:SetShown(n > 0); b.bdT:SetText(n > 0 and tostring(n) or "")
        S.paint(b)
      end
    end
  end
  local isMl = ns.councilCanRun and ns.councilCanRun()
  shell.role:SetText(T(isMl and "roleMl" or (runner() and "roleCouncil" or "roleView")))
  local g = current and current.rtSection == "guide"
  if g and not shell.list then shell.list = buildList() end
  if shell.list then
    shell.list:SetShown(g and true or false)
    for _, h in ipairs(shell.list.heads) do h:SetText(T(h.key)) end
    for _, b in ipairs(shell.list.items) do
      local on = b.at == guideAt
      b.fs:SetText(T(b.key)); b.text = T(b.key)
      b.bgT:SetAlpha(on and 1 or 0); b.line:SetShown(on); b.ic:SetColor(on and ns.ui.C.gold or ns.ui.C.muted)
    end
  end
end

function S.open(key)
  for _, m in ipairs(MENU) do if m[1] == key then
    -- «Banco» y otras se cierran si ya estaban abiertas: desde el menú siempre se quedan.
    if current and current.rtSection == key and key ~= "guide" then return S.update() end
    for _, f in ipairs(frames[key] or {}) do if f ~= current and f.rtDocked and f:IsShown() then f.rtHide(f) end end
    opening = key; m[3](); opening = nil
    return S.update()
  end end
end

-- ── Alojar y separar ─────────────────────────────────────────────────────────────────────
local function dock(f)
  build()
  local side = SIDE_W + (f.rtSection == "guide" and LIST_W or 0)
  f:SetParent(shell)
  f:ClearAllPoints(); f:SetPoint("TOPLEFT", shell, "TOPLEFT", side, 0)
  if f.SetScale then f:SetScale(1) end
  f:SetSize(PAGE_W + SIDE_W - side, PAGE_H)
  f:SetFrameLevel((shell:GetFrameLevel() or 1) + 5)
  if f.SetToplevel then f:SetToplevel(false) end
  f.edge:SetColor(0, 0, 0, 0)
  f.bg:SetAlpha(0)
  if f.grip then f.grip:Hide() end
  f.rtDocked = true
end
local function undock(f)
  if not f.rtDocked then return end
  f.rtDocked = nil
  f:SetParent(UIParent)
  if f.SetFrameStrata then f:SetFrameStrata("HIGH") end
  if f.SetToplevel then f:SetToplevel(true) end
  local z = f.rtSizeKey and (db().winSizes or {})[f.rtSizeKey] or f.rtSize
  f:SetSize(z[1], z[2])
  local s = db().winScale and f.rtScaleKey and db().winScale[f.rtScaleKey]
  if f.SetScale then f:SetScale(s or 1) end
  f:ClearAllPoints(); f:SetPoint(f.rtPoint[1], UIParent, f.rtPoint[1], f.rtPoint[2] or 0, f.rtPoint[3] or 0)
  local C = ns.ui.C
  f.edge:SetColor(C.border[1], C.border[2], C.border[3], 1)
  f.bg:SetAlpha(1)
  if f.grip then f.grip:Show() end
end

-- La llama U.window con cada ventana nueva.
function S.adopt(f, name, w, h, opts)
  local key = WINDOWS[name]
  if not key then return end
  f.rtSection, f.rtSize, f.rtPoint = key, { w, h }, opts.point or { "CENTER", 0, 40 }
  frames[key] = frames[key] or {}
  table.insert(frames[key], f)
  local show, hide = f.Show, f.Hide
  f.rtShow, f.rtHide = show, hide
  f.Show = function(self)
    -- Suelta: la eligió así el jugador, se abrió sola, o ya estaba suelta y solo se refresca.
    if looseKey == key or floating(key) or (self.rtLoose and opening ~= key) then self.rtLoose = true; undock(self); show(self); return end
    self.rtLoose = nil
    if current == self and shell and shell:IsShown() then show(self); return end
    dock(self)
    local prev = current
    current = self
    if prev and prev ~= self then switching = true; prev.rtHide(prev); switching = false end
    shell:Show()
    show(self)
    S.update()
  end
  f.Hide = function(self)
    hide(self)
    self.rtLoose = nil
    if current == self then current = nil; if shell then shell:Hide() end end
  end
end

function S.toggleFloat(key)
  local d = db(); d.shellFloat = d.shellFloat or {}
  d.shellFloat[key] = not d.shellFloat[key] or nil
  for _, f in ipairs(frames[key] or {}) do
    if d.shellFloat[key] then
      if current == f then current = nil end -- la ventana única sigue abierta, en Inicio
      f.rtHide(f)
    else f.rtHide(f) end
  end
  if d.shellFloat[key] and key ~= "home" and shell and shell:IsShown() and not current then S.open("home") end
end

-- Abre esa ventana suelta por esta vez, sin tocar lo que eligió el jugador (tiradas que se abren solas).
function S.loose(key, fn)
  if current and current.rtSection == key and S.isOpen() then return pcall(fn) end -- ya la está mirando
  looseKey = key
  local ok, err = pcall(fn)
  looseKey = nil
  return ok, err
end

-- Tamaño de la ventana (sin valor, lo devuelve).
function S.scale(v)
  if not shell or not shell.GetScale then return 1 end
  if v then local d = db(); d.winScale = d.winScale or {}; d.winScale.shell = v; shell:SetScale(v) end
  return shell:GetScale()
end
-- Todo a su lugar: las secciones separadas vuelven, y la ventana al centro.
function S.reset()
  local d = db()
  d.shellFloat, d.shellPos = nil, nil
  if d.winScale then d.winScale.shell = nil end
  for _, l in pairs(frames) do for _, f in ipairs(l) do if f ~= current and f.rtLoose then f.rtHide(f); f.rtLoose = nil end end end
  if not shell then return end
  if shell.SetScale then shell:SetScale(1) end
  shell:ClearAllPoints(); shell:SetPoint("CENTER", UIParent, "CENTER", 0, 20); U_fit()
  S.update()
end

function S.isOpen() return shell and shell:IsShown() and true or false end
function S.current() return current and current.rtSection end
function S.frame() return shell end
function S.close() if shell then shell:Hide() end end
S.MENU = MENU
