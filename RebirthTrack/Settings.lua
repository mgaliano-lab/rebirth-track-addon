-- Rebirth Track · Ajustes, dentro de la ventana única
-- Las opciones son las mismas del panel del juego (Esc › Opciones › AddOns), que sale de RebirthTrack.lua,
-- más la voz y los créditos.
local _, ns = ...
ns = ns or {}
local TEXTS = {
  es = {
    title = "Ajustes", log = "Registro y guild", ui = "Interfaz", voice = "Voz", credits = "Créditos", alpha = "Opacidad del fondo", lang = "Idioma del addon", scale = "Tamaño de la ventana", reset = "Volver todo a su lugar",
    resetTip = "Trae de vuelta las secciones que separaste y pone la ventana en el centro, a tamaño normal.",
    vPack = "Narrador", vTts = "Voz del juego", vOff = "Sin voz", vol = "Volumen", try = "Probar", trySay = "Así suena la guía de jefes.", next = "Otra voz",
    noPack = "El narrador es un paquete aparte, todavía sin instalar.", noTts = "Esta PC no tiene voces en castellano. En Windows se suman en Configuración › Hora e idioma › Voz.",
    using = "Suena: %s", quiet = "En combate se calla sola.", panel = "Abrir el panel del juego",
    app = "App de Windows: leyó %d encuentros", noApp = "App de Windows: sin encuentros todavía", reload = "Recargar datos", appTip = "Rebirth Track Uploader lee el registro de combate y deja acá el rendimiento. Lo nuevo se ve al recargar.",
    cr = "Íconos: Lorc, Delapouite, Sbed, Skoll y Zeromancer, de game-icons.net (CC BY 3.0), pasados a blanco.\nGuías de clase, equipo, profesiones y botín: wowtbc.gg. Mapas: HereBeDragons.\nAnimaciones y textos de los jefes: Rebirth Knights.",
  },
  en = {
    title = "Settings", log = "Logging and guild", ui = "Interface", voice = "Voice", credits = "Credits", alpha = "Background opacity", lang = "Addon language", scale = "Window size", reset = "Put everything back",
    resetTip = "Brings back the sections you detached and centers the window at its normal size.",
    vPack = "Narrator", vTts = "Game voice", vOff = "No voice", vol = "Volume", try = "Try it", trySay = "This is how the boss guide sounds.", next = "Another voice",
    noPack = "The narrator is a separate pack, not installed yet.", noTts = "This PC has no English voices. On Windows add them in Settings › Time & language › Speech.",
    using = "Playing: %s", quiet = "It goes silent in combat.", panel = "Open the game's panel",
    app = "Windows app: read %d encounters", noApp = "Windows app: no encounters yet", reload = "Reload data", appTip = "Rebirth Track Uploader reads the combat log and leaves performance here. New data shows after reloading.",
    cr = "Icons: Lorc, Delapouite, Sbed, Skoll and Zeromancer, from game-icons.net (CC BY 3.0), recolored to white.\nClass, gear, profession and loot guides: wowtbc.gg. Maps: HereBeDragons.\nBoss animations and texts: Rebirth Knights.",
  },
}
local function lang() return ns.lang and ns.lang() or "es" end
local function T(k) return (TEXTS[lang()] or TEXTS.es)[k] or TEXTS.es[k] or k end

local win
local refresh
local function step(v, d, lo, hi) return math.max(lo, math.min(hi, v + d)) end

local function build()
  local U, C = ns.ui, ns.ui.C
  win = U.window("RebirthTrackSettingsFrame", 860, 640, T("title"), {})
  win.heads, win.rows = {}, {}
  local CW = 410
  local function group(key, x, y, h)
    local t = U.font(win, "GameFontNormal", C.gold, "LEFT"); t:SetPoint("TOPLEFT", x, y); t.key = key; win.heads[#win.heads + 1] = t
    local p = CreateFrame("Frame", nil, win); p:SetSize(CW, h); p:SetPoint("TOPLEFT", x, y - 20)
    U.fill(p, C.sub, 1); U.edge(p, C.line, 1)
    p.y = 0
    return p
  end
  local function row(p, h)
    local r = CreateFrame("Frame", nil, p); r:SetHeight(h or 34); r:SetPoint("TOPLEFT", 0, p.y); r:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    if p.y < 0 then U.hline(p, p.y, 1) end
    p.y = p.y - (h or 34)
    r.fs = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.fs:SetPoint("LEFT", 12, 0); r.fs:SetWidth(CW - 80)
    if r.fs.SetWordWrap then r.fs:SetWordWrap(false) end
    return r
  end
  local function option(p, o)
    local r = row(p); r.o = o
    r.sw = U.switch(r, function(on) o.set(on); if ns.refreshOptions then ns.refreshOptions() end; refresh() end); r.sw:SetPoint("RIGHT", -12, 0)
    if r.EnableMouse then r:EnableMouse(true) end
    r:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(ns.optionText(o.tipKey), 1, 1, 1, true); GameTooltip:Show() end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    win.rows[#win.rows + 1] = r
  end
  -- Valor con − y +.
  local function amount(p, key, get, set)
    local r = row(p); r.key = key
    r.more = U.button(r, "+", nil, function() set(1); refresh() end, { w = 24, h = 22 }); r.more:SetPoint("RIGHT", -12, 0)
    r.val = U.font(r, "GameFontNormalSmall", C.gold, "CENTER"); r.val:SetWidth(52); r.val:SetPoint("RIGHT", r.more, "LEFT", -2, 0)
    r.less = U.button(r, "-", nil, function() set(-1); refresh() end, { w = 24, h = 22 }); r.less:SetPoint("RIGHT", r.val, "LEFT", -2, 0)
    r.get = get
    win.rows[#win.rows + 1] = r
    return r
  end

  local list = ns.optionList()
  local byKey = {}
  for _, o in ipairs(list) do byKey[o.key] = o end
  local x2 = 14 + CW + 12
  local a = group("log", 14, win.top - 12, 4 * 34)
  option(a, byKey.optDungeons); option(a, byKey.optPins); option(a, byKey.optRequests)
  win.app = row(a); win.app.fs:SetWidth(CW - 150)
  win.reload = U.button(win.app, "", nil, function()
    if InCombatLockdown and InCombatLockdown() then return end
    if C_UI and C_UI.Reload then C_UI.Reload() elseif ReloadUI then ReloadUI() end
  end); win.reload:SetPoint("RIGHT", -12, 0)
  local b = group("ui", x2, win.top - 12, 6 * 34)
  option(b, byKey.optMinimap); option(b, byKey.optBankCraft)
  amount(b, "alpha", function() return math.floor(U.alpha() * 100 + 0.5) .. " %" end, function(d)
    ns.db().settings.uiAlpha = step(math.floor(U.alpha() * 100 + 0.5), d * 2, 80, 100) / 100
    if U.refreshAlpha then U.refreshAlpha() end
  end)
  amount(b, "scale", function() return math.floor((ns.shell.scale() or 1) * 100 + 0.5) .. " %" end, function(d) ns.shell.scale(step(math.floor((ns.shell.scale() or 1) * 100 + 0.5), d * 5, 60, 150) / 100) end)
  local r = row(b); r.key = "lang"; win.rows[#win.rows + 1] = r
  win.lang = U.button(r, "", nil, function() SlashCmdList.REBIRTHTRACK(lang() == "es" and "idioma en" or "idioma es"); refresh() end); win.lang:SetPoint("RIGHT", -12, 0)
  r = row(b)
  win.reset = U.button(r, "", nil, function() ns.shell.reset(); refresh() end); win.reset:SetPoint("LEFT", 12, 0)
  win.panel = U.button(r, "", nil, function() ns.openOptions() end); win.panel:SetPoint("RIGHT", -12, 0)

  local v = group("voice", 14, win.top - 12 - 20 - 136 - 18, 3 * 34 + 44)
  r = row(v)
  win.modes = {}
  local prev
  for _, m in ipairs({ { "pack", "vPack" }, { "tts", "vTts" }, { "off", "vOff" } }) do
    local bt = U.button(r, "", nil, function() ns.voice.stop(); ns.voice.cfg().mode = m[1]; refresh() end); bt.m = m
    if prev then bt:SetPoint("LEFT", prev, "RIGHT", 6, 0) else bt:SetPoint("LEFT", 12, 0) end
    prev = bt; win.modes[#win.modes + 1] = bt
  end
  amount(v, "vol", function() return ns.voice.volume() .. " %" end, function(d) ns.voice.cfg().volume = step(ns.voice.volume(), d * 10, 10, 100) end)
  r = row(v)
  win.try = U.button(r, "", nil, function() ns.voice.say("prueba", T("trySay")) end); win.try:SetPoint("LEFT", 12, 0)
  win.next = U.button(r, "", nil, function()
    local l, c = ns.voice.ttsVoices(), ns.voice.cfg()
    local at = 0
    for i, x in ipairs(l) do if x[2] == ns.voice.name() then at = i end end
    if #l > 0 then c.tts = l[at % #l + 1][2]; ns.voice.say("prueba", T("trySay")) end
    refresh()
  end); win.next:SetPoint("LEFT", win.try, "RIGHT", 6, 0)
  r = row(v, 44)
  win.vInfo = r.fs; win.vInfo:SetWidth(CW - 24); if win.vInfo.SetWordWrap then win.vInfo:SetWordWrap(true) end

  local c = group("credits", 14, -444, 74); c:SetWidth(832)
  win.cr = U.font(c, "GameFontHighlightSmall", C.muted, "LEFT"); win.cr:SetPoint("TOPLEFT", 12, -10); win.cr:SetWidth(808)
  if win.cr.SetSpacing then win.cr:SetSpacing(4) end
  win:Hide()
end

function refresh()
  if not win or not win:IsShown() then return end
  win.title:SetText(T("title"))
  for _, h in ipairs(win.heads) do h:SetText(T(h.key)) end
  for _, r in ipairs(win.rows) do
    if r.o then r.fs:SetText(ns.optionText(r.o.key)); r.sw:SetChecked(r.o.get()) else r.fs:SetText(T(r.key)) end
    if r.get then r.val:SetText(r.get()) end
  end
  local n = #ns.perf.data().fights
  win.app.fs:SetText(n > 0 and T("app"):format(n) or T("noApp")); win.reload:SetLabel(T("reload")); win.reload.tip = T("appTip")
  win.lang:SetLabel(lang() == "es" and "Español » English" or "English » Español")
  win.reset:SetLabel(T("reset")); win.reset.tip = T("resetTip"); win.panel:SetLabel(T("panel"))
  local V = ns.voice
  local m = V.cfg().mode == "off" and "off" or V.mode()
  for _, b in ipairs(win.modes) do
    b:SetLabel(T(b.m[2])); b:SetKind(b.m[1] == m and "on" or nil); b:SetEnabled(b.m[1] == "off" or V.has(b.m[1]))
  end
  win.try:SetLabel(T("try")); win.try:SetEnabled(V.mode() ~= nil)
  win.next:SetLabel(T("next")); win.next:SetShown(m == "tts" and #V.ttsVoices() > 1)
  local info = {}
  if V.name() then info[1] = T("using"):format(V.name()) .. ". " .. T("quiet") elseif not V.has("tts") then info[1] = T("noTts") end
  if not V.has("pack") then info[#info + 1] = T("noPack") end
  win.vInfo:SetText(table.concat(info, " "))
  win.cr:SetText(T("cr"))
end
function ns.refreshSettings() refresh() end
function ns.openSettings()
  if not win then build() end
  win:Show(); refresh()
end
ns._settings = { win = function() return win end }
