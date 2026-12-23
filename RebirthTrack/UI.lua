-- Rebirth Track · Kit visual «Obsidiana»
-- Todas las ventanas del addon se arman con estas piezas: fondo casi opaco (lo elige el jugador en
-- Opciones, 80–100 %, por defecto 96 %), franja de título, pestañas planas con contador, botones que
-- se miden con su texto (nunca se sale), filas de tabla alternadas, íconos de ítem con el borde de su
-- calidad, etiquetas de estado y barras. Solo texturas planas (WHITE8x8): se ve igual en todas las
-- versiones del juego y no depende de BackdropTemplate.
local ADDON, ns = ...
-- En WoW Forever (y Retail 12.0) no existe la global GetItemInfo: solo C_Item.GetItemInfo.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
ns = ns or {}

local U = {}
ns.ui = U

local WHITE = "Interface\\Buttons\\WHITE8x8"
local C = {
  bg = { 0.051, 0.059, 0.078 }, strip = { 0.086, 0.102, 0.133 }, sub = { 0.071, 0.082, 0.110 },
  line = { 0.165, 0.184, 0.227 }, border = { 0.42, 0.333, 0.153 }, rowAlt = { 0.067, 0.078, 0.106 },
  hover = { 0.106, 0.125, 0.188 }, btn = { 0.110, 0.125, 0.161 }, btnLine = { 0.227, 0.251, 0.302 },
  gold = { 0.949, 0.757, 0.306 }, action = { 0.788, 0.588, 0.180 }, text = { 0.902, 0.910, 0.925 },
  muted = { 0.541, 0.565, 0.616 }, green = { 0.373, 0.831, 0.608 }, amber = { 0.941, 0.714, 0.310 },
  red = { 1, 0.478, 0.494 }, input = { 0.039, 0.047, 0.063 },
}
U.C = C
-- Símbolos como texturas: la fuente del juego (Friz Quadrata) no trae ✓ ▲ ▼ ★ ▶ y salen como cuadraditos.
local function glyph(path, size, r, g, b)
  size = size or 14
  if r then return ("|T%s:%d:%d:0:0:16:16:0:16:0:16:%d:%d:%d|t"):format(path, size, size, r, g, b) end
  return ("|T%s:%d:%d:0:0|t"):format(path, size, size)
end
U.glyph = glyph
U.ICON = {
  check = glyph("Interface\\Buttons\\UI-CheckBox-Check", 16),
  up = glyph("Interface\\Buttons\\Arrow-Up-Up", 14),
  down = glyph("Interface\\Buttons\\Arrow-Down-Up", 14),
  star = glyph("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1", 12),
  play = glyph("Interface\\ChatFrame\\ChatFrameExpandArrow", 12),
  -- ● y ✕ tampoco están: puntos de estado (verde/gris/rojo) y cruz de «no».
  dotOn = glyph("Interface\\COMMON\\Indicator-Green", 12),
  dotOff = glyph("Interface\\COMMON\\Indicator-Gray", 12),
  dotRed = glyph("Interface\\COMMON\\Indicator-Red", 12),
  cross = glyph("Interface\\RaidFrame\\ReadyCheck-NotReady", 12),
}
-- «→» tampoco está en la fuente: los textos lo escriben y se cambia por esta flecha al mostrarlo.
U.ICON.arrow = U.ICON.play
function U.arrows(s) return (tostring(s or ""):gsub(" ?→ ?", " " .. U.ICON.arrow .. " ")) end
-- Esc cierra la ventana. No se usa UISpecialFrames: en Forever y Retail 12.0, agregarle algo desde
-- un addon contamina el menú del juego (Esc → SpellStopCasting da ADDON_ACTION_FORBIDDEN y, al abrir
-- el libro de profesiones, sus cooldowns salen «secretos»). La ventana toma el Esc ella misma y deja
-- pasar el resto de las teclas; en combate no se puede cambiar eso, así que ahí Esc sigue al juego.
-- SetPropagateKeyboardInput está bloqueada en combate (ADDON_ACTION_BLOCKED aunque vaya en pcall): si
-- la ventana se arma peleando (el consejo se abre al morir el jefe), el Esc se prepara al salir de combate.
local escPending, escWatch = {}, nil
local function inCombat() return InCombatLockdown and InCombatLockdown() end
function U.escClose(f)
  if not (f.EnableKeyboard and f.SetPropagateKeyboardInput) then return end
  if inCombat() then
    escPending[f] = true
    if not escWatch and CreateFrame then
      escWatch = CreateFrame("Frame")
      escWatch:RegisterEvent("PLAYER_REGEN_ENABLED")
      escWatch:SetScript("OnEvent", function()
        local list = escPending; escPending = {}
        for w in pairs(list) do U.escClose(w) end
      end)
    end
    return
  end
  f:EnableKeyboard(true)
  pcall(f.SetPropagateKeyboardInput, f, true)
  f:SetScript("OnKeyDown", function(self, key)
    if InCombatLockdown and InCombatLockdown() then return end
    if key == "ESCAPE" then
      pcall(self.SetPropagateKeyboardInput, self, false)
      self:Hide()
      C_Timer.After(0, function() if not (InCombatLockdown and InCombatLockdown()) then pcall(self.SetPropagateKeyboardInput, self, true) end end)
    else
      pcall(self.SetPropagateKeyboardInput, self, true)
    end
  end)
end
-- Valores «secretos» (Forever, Retail 12.0): no se pueden leer ni comparar desde un addon.
function U.secret(v) return issecretvalue and issecretvalue(v) and true or false end
U.HEX = { gold = "f2c14e", muted = "8a909d", green = "5fd49b", amber = "f0b64f", red = "ff7a7e", text = "e6e8ec" }

-- Opacidad del fondo elegida en Opciones (0.8–1).
function U.alpha()
  local d = ns.db and ns.db()
  local a = d and d.settings and tonumber(d.settings.uiAlpha)
  return math.min(1, math.max(0.8, a or 0.96))
end

local function tex(frame, layer, c, a)
  local t = frame:CreateTexture(nil, layer or "BACKGROUND")
  t:SetTexture(WHITE)
  if t.SetVertexColor then t:SetVertexColor(c[1], c[2], c[3], a or 1) end
  return t
end
U.tex = tex

-- Mayúsculas con acentos (string.upper solo conoce el ASCII: «ELABORACIóN»).
local ACCENTS = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ü"] = "Ü", ["ñ"] = "Ñ" }
function U.upper(s) return (tostring(s or ""):upper():gsub("\195[\128-\191]", ACCENTS)) end

-- Sin acentos (el sitio guarda así los apellidos).
local PLAIN = {}
for base, list in pairs({ a = "áàâäãå", e = "éèêë", i = "íìîï", o = "óòôöõ", u = "úùûü", n = "ñ", c = "ç", A = "ÁÀÂÄÃÅ", E = "ÉÈÊË", I = "ÍÌÎÏ", O = "ÓÒÔÖÕ", U = "ÚÙÛÜ", N = "Ñ", C = "Ç" }) do
  for ch in list:gmatch("\195[\128-\191]") do PLAIN[ch] = base end
end
function U.fold(s) return (tostring(s or ""):gsub("\195[\128-\191]", PLAIN)) end

-- Fondo liso en todo el frame.
function U.fill(frame, c, a, layer)
  local t = tex(frame, layer or "BACKGROUND", c, a)
  t:SetAllPoints(frame)
  return t
end

-- Borde de 1 px (cuatro texturas). Devuelve una tabla con :SetColor(r, g, b, a).
function U.edge(frame, c, a, layer)
  local e = {}
  for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
    local t = tex(frame, layer or "BORDER", c, a)
    if side == "TOP" or side == "BOTTOM" then
      t:SetPoint(side .. "LEFT", frame, side .. "LEFT", 0, 0); t:SetPoint(side .. "RIGHT", frame, side .. "RIGHT", 0, 0); t:SetHeight(1)
    else
      t:SetPoint("TOP" .. side, frame, "TOP" .. side, 0, 0); t:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, 0, 0); t:SetWidth(1)
    end
    e[#e + 1] = t
  end
  function e.SetColor(_, r, g, b, al) for _, t in ipairs(e) do if t.SetVertexColor then t:SetVertexColor(r, g, b, al or 1) end end end
  return e
end

-- Línea horizontal de separación debajo de `y` (negativo) dentro de `frame`.
function U.hline(frame, y, inset)
  local t = tex(frame, "ARTWORK", C.line)
  t:SetHeight(1)
  t:SetPoint("TOPLEFT", inset or 0, y); t:SetPoint("TOPRIGHT", -(inset or 0), y)
  return t
end

function U.font(parent, template, c, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
  if c and fs.SetTextColor then fs:SetTextColor(c[1], c[2], c[3]) end
  if justify and fs.SetJustifyH then fs:SetJustifyH(justify) end
  return fs
end

-- Etiqueta de sección en mayúsculas chiquitas.
function U.label(parent, text)
  local fs = U.font(parent, "GameFontNormalSmall", C.muted, "LEFT")
  fs:SetText(U.upper(text))
  return fs
end

local function textWidth(fs) return (fs and fs.GetStringWidth and fs:GetStringWidth()) or 0 end
U.textWidth = textWidth

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────
-- U.window("RebirthTrackXFrame", w, h, título, { point, noClose, onClose })
-- Deja .header (franja de 32 px), .title, .close y .top = -33 (donde empieza el contenido).
local HEADER = 32
U.HEADER = HEADER
function U.window(name, w, h, title, opts)
  opts = opts or {}
  local f = CreateFrame("Frame", name, UIParent)
  f:SetSize(w, h)
  -- Todas las ventanas del addon en la misma capa y «de primer nivel»: la que tocás (o abrís) pasa
  -- adelante entera, con todo lo de adentro, y las otras quedan detrás sin mezclarse.
  f:SetFrameStrata("HIGH")
  if f.SetToplevel then f:SetToplevel(true) end
  f:SetClampedToScreen(true)
  f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
  -- (alojada en la ventana única, arrastrarla mueve la ventana entera)
  f:SetScript("OnDragStart", function(self)
    local t = self.rtDocked and ns.shell.frame() or self
    if t.Raise then t:Raise() end; t:StartMoving()
  end)
  f:SetScript("OnMouseDown", function(self) if self.Raise then self:Raise() end end)
  if f.HookScript then f:HookScript("OnShow", function(self) if self.Raise then self:Raise() end end) end
  f:SetScript("OnDragStop", function(self)
    if self.rtDocked then local t = ns.shell.frame(); t:StopMovingOrSizing(); t.moved(t); return end
    self:StopMovingOrSizing(); if opts.onMoved then opts.onMoved(self) end
  end)
  f.moved = opts.onMoved or function() end
  local p = opts.point or { "CENTER", 0, 40 }
  f:SetPoint(p[1], UIParent, p[1], p[2] or 0, p[3] or 0)
  f.bg = U.fill(f, C.bg, U.alpha())
  f.edge = U.edge(f, C.border, 1)
  f.header = CreateFrame("Frame", nil, f)
  f.header:SetPoint("TOPLEFT", 1, -1); f.header:SetPoint("TOPRIGHT", -1, -1); f.header:SetHeight(HEADER)
  U.fill(f.header, C.strip, 1)
  local hl = tex(f.header, "ARTWORK", C.line); hl:SetHeight(1)
  hl:SetPoint("BOTTOMLEFT", 0, 0); hl:SetPoint("BOTTOMRIGHT", 0, 0)
  f.title = U.font(f.header, "GameFontNormal", C.gold, "LEFT")
  f.title:SetPoint("LEFT", 12, 0)
  f.title:SetText(title or "")
  if not opts.noClose then
    f.close = U.iconButton(f.header, 22, "×", function() f:Hide(); if opts.onClose then opts.onClose() end end)
    f.close:SetPoint("RIGHT", -6, 0)
  end
  f.top = -(HEADER + 1)
  if not opts.noEsc then U.escClose(f) end
  -- La opacidad se puede cambiar en Opciones con la ventana abierta.
  function f.applyAlpha() if f.bg.SetVertexColor then f.bg:SetVertexColor(C.bg[1], C.bg[2], C.bg[3], U.alpha()) end end
  U.windows = U.windows or {}
  U.windows[#U.windows + 1] = f
  if ns.shell then ns.shell.adopt(f, name, w, h, opts) end
  return f
end

function U.refreshAlpha() for _, w in ipairs(U.windows or {}) do pcall(w.applyAlpha) end end

-- Barra de abajo (para paginado y acciones). Devuelve el frame; el contenido se ancla a él.
function U.footer(win, h)
  local ft = CreateFrame("Frame", nil, win)
  ft:SetPoint("BOTTOMLEFT", 1, 1); ft:SetPoint("BOTTOMRIGHT", -1, 1); ft:SetHeight(h or 36)
  U.fill(ft, C.sub, 1)
  local t = tex(ft, "ARTWORK", C.line); t:SetHeight(1); t:SetPoint("TOPLEFT"); t:SetPoint("TOPRIGHT")
  return ft
end

-- ── Botones ──────────────────────────────────────────────────────────────────────────────
-- kind: nil (secundario), "pri" (acción dorada), "dng" (rojo), "on"/"off" (interruptor tipo chip).
-- El ancho sale del texto (+20 px), con `min` como mínimo, salvo que se fije con :SetWidth.
local KIND = {
  pri = { bg = C.action, line = { 0.878, 0.690, 0.290 }, text = { 0.09, 0.075, 0.04 } },
  dng = { bg = { 0.118, 0.078, 0.086 }, line = { 0.353, 0.165, 0.176 }, text = C.red },
  on = { bg = { 0.10, 0.20, 0.16 }, line = { 0.18, 0.42, 0.29 }, text = C.green },
  off = { bg = C.strip, line = C.btnLine, text = C.muted },
  sel = { bg = { 0.17, 0.20, 0.27 }, line = C.gold, text = { 1, 1, 1 } }, -- elegido en una lista (no es «activado»)
}
function U.button(parent, text, kind, onClick, opts)
  opts = opts or {}
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(opts.h or 22)
  b.bgT = U.fill(b, C.btn, 1)
  b.edgeT = U.edge(b, C.btnLine, 1)
  b.fs = U.font(b, opts.font or "GameFontHighlightSmall", C.text, "CENTER")
  b.fs:SetPoint("CENTER", 0, 0)
  b.min, b.fixed = opts.min or 0, opts.w
  function b.SetKind(self, k)
    self.kind = k
    local s = KIND[k] or { bg = C.btn, line = C.btnLine, text = C.text }
    if self.bgT.SetVertexColor then self.bgT:SetVertexColor(s.bg[1], s.bg[2], s.bg[3], 1) end
    self.edgeT:SetColor(s.line[1], s.line[2], s.line[3], 1)
    if self.fs.SetTextColor then self.fs:SetTextColor(s.text[1], s.text[2], s.text[3]) end
  end
  function b.SetLabel(self, t)
    self.fs:SetText(t or "")
    self.text = t or "" -- (para las pruebas: el texto del botón)
    if self.fixed then self:SetWidth(self.fixed)
    else self:SetWidth(math.max(self.min, math.ceil(textWidth(self.fs)) + 20)) end
  end
  b.SetText = b.SetLabel
  b.GetText = function(self) return self.fs:GetText() end
  b:SetScript("OnEnter", function(self)
    if self.edgeT then self.edgeT:SetColor(C.gold[1], C.gold[2], C.gold[3], 1) end
    if self.tip then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(self.tip, 1, 1, 1, true); GameTooltip:Show() end
  end)
  b:SetScript("OnLeave", function(self) self:SetKind(self.kind); if self.tip then GameTooltip:Hide() end end)
  if onClick then b:SetScript("OnClick", onClick) end
  b:SetKind(kind)
  b:SetLabel(text)
  local enable = b.SetEnabled
  function b.SetEnabled(self, on)
    if enable then enable(self, on) end
    self:SetAlpha(on and 1 or 0.4)
  end
  return b
end

-- Botón cuadrado con un símbolo (‹ › × …).
function U.iconButton(parent, size, glyph, onClick)
  local b = U.button(parent, glyph, nil, onClick, { w = size, h = size, font = "GameFontNormal" })
  return b
end

-- Botón de ícono (textura del juego) con tooltip: título y, abajo, qué hace.
function U.imgButton(parent, size, texture, title, desc, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(size, size)
  b.img = b:CreateTexture(nil, "ARTWORK"); b.img:SetAllPoints(b); b.img:SetTexture(texture)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(b); b.hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
  if b.hl.SetBlendMode then b.hl:SetBlendMode("ADD") end
  b.tipTitle, b.tip = title, desc
  b.text = title -- (para las pruebas)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(self.tipTitle or "", 1, 1, 1)
    if self.tip then GameTooltip:AddLine(self.tip, C.muted[1], C.muted[2], C.muted[3], true) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  if onClick then b:SetScript("OnClick", onClick) end
  function b.SetEnabledLook(self, on)
    if self.SetEnabled then self:SetEnabled(on) end
    if self.img.SetDesaturated then self.img:SetDesaturated(not on) end
    self:SetAlpha(on and 1 or 0.4)
  end
  return b
end
U.TEX = {
  need = "Interface\\Icons\\Ability_DualWield",               -- Necesidad: espadas (no dados)
  greed = "Interface\\Buttons\\UI-GroupLoot-Coin-Up",          -- Codicia: moneda
  pass = "Interface\\Buttons\\UI-GroupLoot-Pass-Up",           -- Paso: cruz
  roll = "Interface\\Buttons\\UI-GroupLoot-Dice-Up",           -- Tirar (/roll): dados
}

-- Ventana que se agranda o achica entera (escala) desde la esquina de abajo a la derecha: para las de
-- diseño fijo. La esquina de arriba a la izquierda queda quieta y la escala queda guardada.
function U.scalable(f, key)
  local d = ns.db and ns.db() or {}
  d.winScale = d.winScale or {}
  f.rtScaleKey = key
  if d.winScale[key] and f.SetScale then f:SetScale(d.winScale[key]) end
  local g = CreateFrame("Button", nil, f)
  g:SetSize(12, 12); g:SetPoint("BOTTOMRIGHT", -1, 1) -- chica: casi no pisa los botones del pie
  g:SetFrameLevel((f:GetFrameLevel() or 1) + 20)
  g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  local start
  g:SetScript("OnMouseDown", function()
    local left, top = f:GetLeft(), f:GetTop()
    local sc = (f.GetScale and f:GetScale()) or 1
    if not left or not top or not GetCursorPosition then return end
    -- Anclar arriba a la izquierda para que crezca hacia abajo y a la derecha.
    f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
    local cx = GetCursorPosition()
    start = { cx = cx, scale = sc, w = f:GetWidth() or 1, ui = (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1, left = left * sc, top = top * sc }
    g:SetScript("OnUpdate", function()
      local x = GetCursorPosition()
      local px = start.w * start.scale + (x - start.cx) / start.ui
      local ns_ = math.max(0.6, math.min(1.8, px / start.w))
      f:SetScale(ns_)
      f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", start.left / ns_, start.top / ns_)
    end)
  end)
  g:SetScript("OnMouseUp", function()
    g:SetScript("OnUpdate", nil)
    if start then d.winScale[key] = math.floor(((f.GetScale and f:GetScale()) or 1) * 100 + 0.5) / 100 end
    start = nil
    -- De vuelta anclada al centro (como la guardan las ventanas que recuerdan su posición).
    local cx, cy = f:GetCenter()
    local ux, uy = UIParent:GetCenter()
    local sc = (f.GetScale and f:GetScale()) or 1
    if cx and ux then f:ClearAllPoints(); f:SetPoint("CENTER", UIParent, "CENTER", cx - ux / sc, cy - uy / sc) end
  end)
  -- Doble clic: tamaño original.
  g:SetScript("OnDoubleClick", function() f:SetScale(1); d.winScale[key] = nil end)
  f.grip = g
  return g
end

-- Si la ventana (de diseño fijo) todavía no tiene una escala guardada, la achica lo justo para que
-- entre en la pantalla. Así abre con un tamaño acorde aunque la interfaz esté muy agrandada.
function U.fitScreen(f, key)
  local d = ns.db and ns.db() or {}
  if (d.winScale or {})[key] or not f.SetScale then return end
  local sw = UIParent.GetWidth and UIParent:GetWidth()
  local sh = UIParent.GetHeight and UIParent:GetHeight()
  local w, h = f:GetWidth(), f:GetHeight()
  if not (type(sw) == "number" and type(sh) == "number" and type(w) == "number" and type(h) == "number") or w <= 0 or h <= 0 then return end
  local sc = math.min(1, sw * 0.95 / w, sh * 0.9 / h)
  if sc < 1 then f:SetScale(math.max(0.6, sc)) end
end

-- Ventana que se agranda desde la esquina de abajo a la derecha; el tamaño queda guardado.
-- onResize(f) se llama al cambiar el tamaño (para reacomodar filas).
function U.resizable(f, key, minW, minH, onResize)
  local d = ns.db and ns.db() or {}
  d.winSizes = d.winSizes or {}
  f.rtSizeKey = key
  local saved = d.winSizes[key]
  if saved and saved[1] and saved[2] then f:SetSize(math.max(minW, saved[1]), math.max(minH, saved[2])) end
  if f.SetResizable then f:SetResizable(true) end
  if f.SetResizeBounds then f:SetResizeBounds(minW, minH, 1600, 1200) elseif f.SetMinResize then f:SetMinResize(minW, minH) end
  local g = CreateFrame("Button", nil, f)
  g:SetSize(12, 12); g:SetPoint("BOTTOMRIGHT", -1, 1) -- chica: casi no pisa los botones del pie
  g:SetFrameLevel((f:GetFrameLevel() or 1) + 20)
  g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  g:SetScript("OnMouseDown", function() if f.StartSizing then f:StartSizing("BOTTOMRIGHT") end end)
  g:SetScript("OnMouseUp", function()
    f:StopMovingOrSizing()
    local w, h = f:GetWidth(), f:GetHeight()
    if w and h then d.winSizes[key] = { math.floor(w + 0.5), math.floor(h + 0.5) } end
    if onResize then onResize(f) end
  end)
  f:SetScript("OnSizeChanged", function(self) if onResize then onResize(self) end end)
  f.grip = g
  return g
end

-- ── Pestañas ─────────────────────────────────────────────────────────────────────────────
-- U.tabs(win, y, { { key, label }, … }, onSelect): planas, con subrayado dorado y contador.
function U.tabs(parent, y, list, onSelect)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetPoint("TOPLEFT", 1, y); bar:SetPoint("TOPRIGHT", -1, y); bar:SetHeight(30)
  U.fill(bar, C.sub, 1)
  local t = tex(bar, "ARTWORK", C.line); t:SetHeight(1); t:SetPoint("BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT")
  bar.items, bar.byKey = {}, {}
  for _, it in ipairs(list) do
    local b = CreateFrame("Button", nil, bar)
    b:SetHeight(30)
    b.key = it[1]
    b.fs = U.font(b, "GameFontHighlightSmall", C.muted, "LEFT"); b.fs:SetPoint("LEFT", 10, 0)
    b.n = U.font(b, "GameFontHighlightSmall", C.muted, "LEFT"); b.n:SetPoint("LEFT", b.fs, "RIGHT", 6, 0)
    b.line = tex(b, "ARTWORK", C.gold); b.line:SetHeight(2); b.line:SetPoint("BOTTOMLEFT", 4, 0); b.line:SetPoint("BOTTOMRIGHT", -4, 0)
    b:SetScript("OnClick", function(self) if self.enabled ~= false then onSelect(self.key) end end)
    bar.items[#bar.items + 1] = b; bar.byKey[it[1]] = b
    b.label = it[2]
  end
  function bar.Update(_, active, counts, enabled, labels)
    local x = 6
    for _, b in ipairs(bar.items) do
      b.enabled = not enabled or enabled[b.key] ~= false
      b.fs:SetText((labels and labels[b.key]) or b.label or b.key)
      local n = counts and counts[b.key]
      b.n:SetText(n and tostring(n) or "")
      local on = b.key == active
      local c = on and C.gold or (b.enabled and C.text or C.line)
      if b.fs.SetTextColor then b.fs:SetTextColor(c[1], c[2], c[3]) end
      local hot = counts and counts.hot == b.key and (n or 0) > 0
      local nc = hot and C.amber or C.muted
      if b.n.SetTextColor then b.n:SetTextColor(nc[1], nc[2], nc[3]) end
      b.line:SetShown(on)
      local w = math.ceil(textWidth(b.fs) + (n and (textWidth(b.n) + 6) or 0)) + 20
      b:SetWidth(w)
      b:ClearAllPoints(); b:SetPoint("LEFT", bar, "LEFT", x, 0)
      x = x + w + 2
    end
  end
  return bar
end

-- ── Tabla ────────────────────────────────────────────────────────────────────────────────
-- cols = { { key, w, label, justify } } (w = 0: lo que sobra). U.columns(row o header, cols, width)
-- calcula las x de cada columna.
function U.columns(cols, width)
  local fixed, flex = 0, 0
  for _, c in ipairs(cols) do if (c[2] or 0) > 0 then fixed = fixed + c[2] else flex = flex + 1 end end
  local rest = math.max(40, (width - fixed) / math.max(1, flex))
  local x, out = 0, {}
  for _, c in ipairs(cols) do
    local w = (c[2] or 0) > 0 and c[2] or rest
    out[c[1]] = { x = x, w = w, justify = c[4] or "LEFT" }
    x = x + w
  end
  return out
end

function U.tableHeader(parent, cols, width, y)
  local h = CreateFrame("Frame", nil, parent)
  h:SetPoint("TOPLEFT", 1, y); h:SetPoint("TOPRIGHT", -1, y); h:SetHeight(22)
  U.fill(h, C.sub, 1)
  local t = tex(h, "ARTWORK", C.line); t:SetHeight(1); t:SetPoint("BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT")
  local pos = U.columns(cols, width)
  h.cells = {}
  for _, c in ipairs(cols) do
    local fs = U.font(h, "GameFontNormalSmall", C.muted, c[4] or "LEFT")
    local p = pos[c[1]]
    fs:SetPoint("LEFT", 8 + p.x, 0); fs:SetWidth(p.w - 8)
    fs:SetText(U.upper(c[3]))
    h.cells[c[1]] = fs
  end
  h.pos = pos
  return h
end

-- Casilla de verificación propia (la del juego trae plantillas): caja + tilde + etiqueta opcional.
function U.check(parent, label, onChange, size)
  size = size or 14
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(size, size)
  local box = CreateFrame("Frame", nil, b); box:SetSize(size, size); box:SetPoint("LEFT", 0, 0)
  U.fill(box, C.input, 1); b.edgeT = U.edge(box, C.btnLine, 1)
  b.tick = box:CreateTexture(nil, "OVERLAY")
  b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); b.tick:SetSize(size + 4, size + 4); b.tick:SetPoint("CENTER", 0, 0); b.tick:Hide()
  if label and label ~= "" then
    b.fs = U.font(b, "GameFontHighlightSmall", C.text, "LEFT"); b.fs:SetPoint("LEFT", box, "RIGHT", 6, 0); b.fs:SetText(label)
    b.text = label
    b:SetWidth(size + 10 + math.ceil(textWidth(b.fs)))
  end
  function b.SetChecked(self, v) self.checked = v and true or false; if v then self.tick:Show() else self.tick:Hide() end end
  function b.GetChecked(self) return self.checked or false end
  b:SetScript("OnClick", function(self) self:SetChecked(not self.checked); if onChange then onChange(self.checked, self) end end)
  b:SetScript("OnEnter", function(self) self.edgeT:SetColor(C.gold[1], C.gold[2], C.gold[3], 1) end)
  b:SetScript("OnLeave", function(self) self.edgeT:SetColor(C.btnLine[1], C.btnLine[2], C.btnLine[3], 1) end)
  b:SetChecked(false)
  return b
end

-- Fila: fondo alternado y resaltado con el mouse. `i` decide el alternado.
function U.row(parent, h, i)
  local r = CreateFrame("Button", nil, parent)
  r:SetHeight(h)
  r.bgT = U.fill(r, C.rowAlt, (i % 2 == 0) and 1 or 0)
  r.alt = (i % 2 == 0)
  local t = tex(r, "ARTWORK", { 0.102, 0.118, 0.153 }); t:SetHeight(1); t:SetPoint("BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT")
  r:SetScript("OnEnter", function(self) if self.bgT.SetVertexColor then self.bgT:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1) end; if self.onEnter then self.onEnter(self) end end)
  r:SetScript("OnLeave", function(self) if self.bgT.SetVertexColor then self.bgT:SetVertexColor(C.rowAlt[1], C.rowAlt[2], C.rowAlt[3], self.alt and 1 or 0) end; GameTooltip:Hide() end)
  return r
end

-- ── Piezas visuales ──────────────────────────────────────────────────────────────────────
local QUALITY = { [0] = { 0.62, 0.62, 0.62 }, { 0.9, 0.9, 0.9 }, { 0.12, 1, 0 }, { 0.18, 0.56, 0.91 }, { 0.71, 0.34, 1 }, { 1, 0.5, 0 }, { 0.9, 0.8, 0.5 } }
U.QUALITY = QUALITY

local function itemIcon(id)
  if C_Item and C_Item.GetItemIconByID then local i = C_Item.GetItemIconByID(id); if i then return i end end
  if GetItemIcon then return GetItemIcon(id) end
  return nil
end
local function itemQuality(id)
  if C_Item and C_Item.GetItemQualityByID then local q = C_Item.GetItemQualityByID(id); if q then return q end end
  if GetItemInfo then local _, _, q = GetItemInfo(id); return q end
  return nil
end
U.itemIcon, U.itemQuality = itemIcon, itemQuality

-- Mayús+clic (el clic de «enlazar en el chat» del juego): el enlace de un ítem, hechizo o misión al chat,
-- como en las ventanas del juego. kind = "item" | "spell" | "quest". El nombre del enlace lo pone el
-- cliente (el servidor descarta enlaces con otro nombre); `name` solo se usa en misiones que el cliente no
-- conoce todavía. Devuelve true si era un clic para enlazar (aunque el ítem todavía no esté en caché).
local function insertLink(l)
  if not l then return end
  if ChatEdit_InsertLink and ChatEdit_InsertLink(l) then return end
  if ChatFrame_OpenChat then ChatFrame_OpenChat(l) end
end
function U.linkOf(kind, id, name, level)
  id = tonumber(id)
  if not id then return nil end
  if kind == "item" then
    local gi = (C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo")
    if not gi then return nil end
    local _, l = gi(id)
    return l
  elseif kind == "spell" then
    return (C_Spell and C_Spell.GetSpellLink and C_Spell.GetSpellLink(id)) or (GetSpellLink and GetSpellLink(id)) or nil
  elseif kind == "quest" then
    local title = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(id)
    title = (type(title) == "string" and title ~= "") and title or name
    return title and ("|cffffff00|Hquest:%d:%d|h[%s]|h|r"):format(id, level or -1, title) or nil
  end
end
function U.wantsLink()
  if IsModifiedClick then return IsModifiedClick("CHATLINK") and true or false end
  return IsShiftKeyDown and IsShiftKeyDown() and true or false
end
function U.share(kind, id, name, level)
  if not id or not U.wantsLink() then return false end
  local l = U.linkOf(kind, id, name, level)
  if l then insertLink(l); return true end
  -- Un ítem que el cliente todavía no cargó: se pide y se enlaza cuando llega.
  if kind == "item" and Item and Item.CreateFromItemID then
    local it = Item:CreateFromItemID(tonumber(id))
    if it and it.ContinueOnItemLoad then it:ContinueOnItemLoad(function() insertLink(U.linkOf("item", id)) end) end
  end
  return true
end

-- Ícono de ítem con el borde de su calidad y la cantidad en la esquina; tooltip del ítem.
function U.icon(parent, size)
  local f = CreateFrame("Button", nil, parent)
  f:SetSize(size, size)
  U.fill(f, { 0.102, 0.114, 0.141 }, 1)
  f.tex = f:CreateTexture(nil, "ARTWORK")
  f.tex:SetPoint("TOPLEFT", 1, -1); f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
  if f.tex.SetTexCoord then f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  f.edgeT = U.edge(f, QUALITY[1], 1, "OVERLAY")
  f.count = f:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
  f.count:SetPoint("BOTTOMRIGHT", -1, 1)
  function f.SetItem(self, id, n, texture)
    self.id = id
    self.tex:SetTexture(texture or (id and itemIcon(id)) or "Interface\\Icons\\INV_Misc_QuestionMark")
    local q = QUALITY[(id and itemQuality(id)) or 1] or QUALITY[1]
    self.edgeT:SetColor(q[1], q[2], q[3], 1)
    self.count:SetText((n and n > 1) and tostring(n) or "")
  end
  f:SetScript("OnEnter", function(self)
    if not self.id then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) else GameTooltip:SetHyperlink("item:" .. self.id) end
    if self.extra then GameTooltip:AddLine(self.extra, 0.88, 0.69, 0.29, true) end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f:SetScript("OnClick", function(self) U.share("item", self.id) end)
  return f
end

-- Etiqueta de estado: kind = "pend", "guild", "closed", "exp", "ok".
local PILL = {
  pend = { { 0.88, 0.64, 0.23 }, C.amber }, guild = { { 0.30, 0.76, 0.54 }, C.green }, ok = { { 0.30, 0.76, 0.54 }, C.green },
  src = { { 0.30, 0.52, 0.85 }, { 0.45, 0.68, 0.95 } },
  closed = { { 0.24, 0.26, 0.30 }, C.muted }, exp = { { 0.9, 0.28, 0.30 }, C.red },
}
function U.pill(parent)
  local p = CreateFrame("Frame", nil, parent)
  p:SetHeight(16)
  p.bgT = U.fill(p, C.line, 0.2)
  p.fs = U.font(p, "GameFontHighlightSmall", C.text, "CENTER"); p.fs:SetPoint("CENTER", 0, 0)
  function p.Set(self, text, kind)
    local s = PILL[kind] or PILL.closed
    if self.bgT.SetVertexColor then self.bgT:SetVertexColor(s[1][1], s[1][2], s[1][3], 0.18) end
    if self.fs.SetTextColor then self.fs:SetTextColor(s[2][1], s[2][2], s[2][3]) end
    self.fs:SetText(text or "")
    self:SetWidth(math.ceil(textWidth(self.fs)) + 14)
  end
  return p
end

-- Barra de progreso.
function U.bar(parent, w, h)
  local b = CreateFrame("Frame", nil, parent)
  b:SetSize(w, h or 6)
  U.fill(b, { 0.137, 0.157, 0.204 }, 1)
  b.fillT = tex(b, "ARTWORK", C.green)
  b.fillT:SetPoint("TOPLEFT"); b.fillT:SetPoint("BOTTOMLEFT")
  function b.SetValue(self, frac, c)
    frac = math.max(0, math.min(1, frac or 0))
    self.fillT:SetWidth(math.max(0.001, (self:GetWidth() or w) * frac))
    self.fillT:SetShown(frac > 0)
    c = c or C.green
    if self.fillT.SetVertexColor then self.fillT:SetVertexColor(c[1], c[2], c[3], 1) end
  end
  return b
end

-- ── Estadísticas ─────────────────────────────────────────────────────────────────────────
local MEDIA = "Interface\\AddOns\\RebirthTrack\\media\\"
-- Medallón: el ícono de la clase o uno del addon, en un cuadro con borde del color que se pida.
function U.medal(parent, size)
  local m = CreateFrame("Frame", nil, parent); m:SetSize(size, size)
  U.fill(m, C.input, 1); m.edgeT = U.edge(m, C.btnLine, 1)
  m.tex = m:CreateTexture(nil, "ARTWORK"); m.tex:SetPoint("CENTER", 0, 0)
  function m.Set(self, cls, icon, c)
    local uv = cls and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cls]
    c = c or (cls and U.classColor(cls)) or C.muted
    if uv then
      self.tex:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"); self.tex:SetTexCoord(uv[1], uv[2], uv[3], uv[4])
      self.tex:SetVertexColor(1, 1, 1, 1); self.tex:SetSize(size - 4, size - 4)
    else
      self.tex:SetTexture(MEDIA .. (icon or "raiders")); self.tex:SetTexCoord(0, 1, 0, 1)
      self.tex:SetVertexColor(c[1], c[2], c[3], 1); self.tex:SetSize(size * 0.62, size * 0.62)
    end
    self.edgeT:SetColor(c[1], c[2], c[3], 0.55)
  end
  return m
end
-- Anillo de puntaje (0–100) con el número adentro y una palabra debajo.
function U.gauge(parent, size)
  local g = CreateFrame("Frame", nil, parent); g:SetSize(size, size)
  g.track = tex(g, "ARTWORK", C.line); g.track:SetTexture(MEDIA .. "ring"); g.track:SetTexCoord(7 / 8, 1, 3 / 4, 1); g.track:SetAllPoints(g)
  g.arc = tex(g, "OVERLAY", C.gold); g.arc:SetTexture(MEDIA .. "ring"); g.arc:SetAllPoints(g)
  g.n = U.font(g, "GameFontNormalHuge", C.text, "CENTER"); g.n:SetPoint("CENTER", 0, 6)
  g.l = U.font(g, "GameFontHighlightSmall", C.muted, "CENTER"); g.l:SetPoint("CENTER", 0, -13)
  function g.Set(self, v, c, label)
    c = v and c or C.muted
    local i = v and math.max(0, math.min(31, math.floor(v / 100 * 32 + 0.5) - 1)) or 0
    self.arc:SetShown(v ~= nil and v > 0)
    self.arc:SetTexCoord(i % 8 / 8, (i % 8 + 1) / 8, math.floor(i / 8) / 4, (math.floor(i / 8) + 1) / 4)
    self.arc:SetVertexColor(c[1], c[2], c[3], 1)
    self.n:SetText(v and tostring(math.floor(v + 0.5)) or "—"); self.n:SetTextColor(c[1], c[2], c[3])
    self.l:SetText(label or "")
  end
  return g
end
-- Mancha de color que se apaga hacia la derecha (fondo de los encabezados).
function U.wash(frame, w)
  local t = tex(frame, "BORDER", C.gold, 0.16); t:SetTexture(MEDIA .. "fade")
  t:SetPoint("TOPLEFT", 1, -1); t:SetPoint("BOTTOMLEFT", 1, 1); t:SetWidth(w)
  return t
end

-- WoW Forever: a cada personaje se lo muestra siempre como «Nombre Apellido». Hay datos que traen solo el nombre
-- (las tiradas del chat, las bandas anotadas antes de la 0.34.0): el apellido sale del grupo, la guild, las bandas
-- guardadas y lo que trae la app. Si dos se llaman igual manda el del grupo; si no se sabe cuál es, queda como vino.
local people, peopleAt
local function readPeople()
  local p = { full = {}, first = {}, group = {}, guid = {} }
  local function add(n, guid, group)
    n = tostring(n or ""):gsub("%-[^%s]*$", "")
    local f = n:match("^(%S+) %S")
    if not f then return end
    local k, l = n:lower(), f:lower()
    p.full[k] = p.full[k] or n
    if guid then p.guid[guid] = n end
    for _, t in ipairs(group and { p.first, p.group } or { p.first }) do
      if t[l] == nil then t[l] = k elseif t[l] ~= k then t[l] = false end
    end
  end
  local function unit(u) if UnitExists and UnitExists(u) then add(GetUnitName(u, true), UnitGUID(u), true) end end
  add(GetUnitName("player", true), UnitGUID("player"), true)
  local raid = IsInRaid and IsInRaid()
  for i = 1, GetNumGroupMembers and GetNumGroupMembers() or 0 do unit((raid and "raid" or "party") .. i) end
  for i = 1, GetNumGuildMembers and GetGuildRosterInfo and GetNumGuildMembers() or 0 do
    add((GetGuildRosterInfo(i)), (select(17, GetGuildRosterInfo(i))))
  end
  for _, s in ipairs((ns.db and ns.db() or {}).sessions or {}) do for g, m in pairs(s.roster or {}) do add(m.full, g) end end
  if ns.perf then for _, x in ipairs(ns.perf.data().players) do add(x.name) end end
  if ns._loot then for _, x in ipairs(ns._loot.webHistory()) do add(x.name) end end
  return p
end
function U.fullName(name, guid)
  local own = GetUnitName and GetUnitName("player", true)
  if not name or name == "" or type(own) ~= "string" or not own:find(" ", 1, true) then return name end -- solo en Forever
  local now = GetTime and GetTime() or 0
  if not people or now - peopleAt > 15 or now < peopleAt then people, peopleAt = readPeople(), now end
  local k = tostring(name):gsub("%-[^%s]*$", ""):lower()
  if k:find(" ", 1, true) then return people.full[k] or name end
  local hit = guid and people.guid[guid] or people.full[people.first[k] or people.group[k] or ""]
  return hit or name
end
local classCache, classAt = {}, -1e9
function U.forgetNames() people = nil; classAt = -1e9 end

-- Clase de un personaje (por nombre, con o sin reino): el de la guild, el del grupo o el de una banda guardada.
function U.classOf(name)
  if not name or name == "" then return nil end
  local now = GetTime and GetTime() or 0
  if now - classAt > 30 and GetNumGuildMembers and GetGuildRosterInfo then
    classAt = now
    classCache = {}
    for i = 1, GetNumGuildMembers() or 0 do
      local n, _, _, _, _, _, _, _, _, _, cls = GetGuildRosterInfo(i)
      if n and cls then classCache[n:lower()] = cls; classCache[(n:gsub("%-.*$", "")):lower()] = cls end
    end
    local function more(n, cls)
      n = n and cls and tostring(n):gsub("%-.*$", ""):lower()
      if n and not classCache[n] then classCache[n] = cls end
    end
    local raid = IsInRaid and IsInRaid()
    for i = 1, GetNumGroupMembers and GetNumGroupMembers() or 0 do
      local u = (raid and "raid" or "party") .. i
      if UnitExists and UnitExists(u) then more((GetUnitName and GetUnitName(u, true)) or UnitName(u), select(2, UnitClass(u))) end
    end
    for _, s in ipairs((ns.db and ns.db() or {}).sessions or {}) do for _, m in pairs(s.roster or {}) do more(m.full or m.name, m.class) end end
  end
  local hit = classCache[name:lower()] or classCache[(name:gsub("%-.*$", "")):lower()]
  if hit or name:find(" ", 1, true) then return hit end
  return classCache[tostring(U.fullName(name)):lower()]
end
function U.classColor(cls)
  local c = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
  if c then return { c.r, c.g, c.b } end
  return C.text
end

-- La clase en el idioma del addon (el juego la da en el suyo).
local CLASS = {
  es = { WARRIOR = "Guerrero", PALADIN = "Paladín", HUNTER = "Cazador", ROGUE = "Pícaro", PRIEST = "Sacerdote", SHAMAN = "Chamán", MAGE = "Mago", WARLOCK = "Brujo", DRUID = "Druida" },
  en = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest", SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" },
}
function U.className(cls)
  if not cls then return "" end
  return (CLASS[ns.lang and ns.lang() or "es"] or CLASS.es)[cls] or LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls] or cls
end

-- Punto de color (clase, en vivo). Redondo con la máscara del retrato si el cliente la tiene.
function U.dot(parent, size, c)
  local t = parent:CreateTexture(nil, "OVERLAY")
  t:SetSize(size, size)
  t:SetTexture(WHITE)
  if t.SetMask then pcall(t.SetMask, t, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
  if c and t.SetVertexColor then t:SetVertexColor(c[1], c[2], c[3], 1) end
  function t.SetColor(self, cc) if self.SetVertexColor then self:SetVertexColor(cc[1], cc[2], cc[3], 1) end end
  return t
end

-- Campo de texto con el estilo de la casa.
function U.input(parent, w, h, placeholder)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(w, h or 22)
  e:SetAutoFocus(false)
  e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  if e.SetTextInsets then e:SetTextInsets(8, 8, 0, 0) end
  U.fill(e, C.input, 1)
  e.edgeT = U.edge(e, C.btnLine, 1)
  e.ph = U.font(e, "GameFontHighlightSmall", C.muted, "LEFT"); e.ph:SetPoint("LEFT", 8, 0); e.ph:SetText(placeholder or "")
  local function upd(self) self.ph:SetShown((self:GetText() or "") == "" and not (self.HasFocus and self:HasFocus())) end
  e:SetScript("OnEditFocusGained", function(self) self.edgeT:SetColor(C.gold[1], C.gold[2], C.gold[3], 1); upd(self) end)
  e:SetScript("OnEditFocusLost", function(self) self.edgeT:SetColor(C.btnLine[1], C.btnLine[2], C.btnLine[3], 1); upd(self) end)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e.updatePlaceholder = upd
  if e.HookScript then e:HookScript("OnTextChanged", upd) end
  return e
end

-- De dónde sale lo que se ve: una nota y los enlaces, cada uno con su «Copiar». Un addon no puede abrir el
-- navegador ni escribir en el portapapeles: «Copiar» deja el enlace seleccionado para apretar Ctrl+C.
-- links = { { nombre, enlace, color }, … }. El pie que lo contiene mide U.sourceHeight(cuántos).
local SOURCE_ROW = 25
function U.sourceHeight(n) return 28 + n * SOURCE_ROW end
function U.source(parent)
  local s = CreateFrame("Frame", nil, parent)
  s.note = U.font(s, "GameFontHighlightSmall", C.muted, "LEFT"); s.note:SetPoint("TOPLEFT", 12, -7); s.note:SetPoint("RIGHT", -12, 0)
  if s.note.SetWordWrap then s.note:SetWordWrap(false) end
  s.rows = {}
  local function row(i)
    local r = CreateFrame("Frame", nil, s); r:SetHeight(SOURCE_ROW)
    r:SetPoint("TOPLEFT", 0, -23 - (i - 1) * SOURCE_ROW); r:SetPoint("RIGHT", s, "RIGHT", 0, 0)
    r.label = U.font(r, "GameFontNormalSmall", C.text, "LEFT"); r.label:SetPoint("LEFT", 12, 0); r.label:SetWidth(108)
    r.copy = U.button(r, "", nil, function() r.url:SetFocus(); if r.url.HighlightText then r.url:HighlightText() end; r.copy:SetLabel("Ctrl+C") end, { min = 70, h = 21 })
    r.copy:SetPoint("RIGHT", -12, 0)
    r.url = U.input(r, 300, 21); r.url:SetPoint("LEFT", 122, 0); r.url:SetPoint("RIGHT", r.copy, "LEFT", -6, 0)
    r.url:SetScript("OnEditFocusGained", function(self) if self.HighlightText then self:HighlightText() end end)
    r.url:SetScript("OnEditFocusLost", function(self) if self.HighlightText then self:HighlightText(0, 0) end; r.copy:SetLabel(s.copyText) end)
    r.url:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.keep or "") end end) -- no se edita
    r.url:SetScript("OnEnter", function(self) if not self.tip then return end; GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(self.tip, 1, 1, 1, true); GameTooltip:Show() end)
    r.url:SetScript("OnLeave", function() GameTooltip:Hide() end)
    s.rows[i] = r
    return r
  end
  function s.Set(self, note, links)
    self.copyText = ns.lang and ns.lang() == "en" and "Copy" or "Copiar"
    self.note:SetText(note or "")
    for i, l in ipairs(links) do
      local r = self.rows[i] or row(i)
      r.label:SetText(l[1]); r.copy:SetLabel(self.copyText)
      if r.url.keep ~= l[2] then
        r.url.keep = l[2]; r.url:SetText(l[2]); if r.url.SetCursorPosition then r.url:SetCursorPosition(0) end
      end
      local c = l[3] or C.text
      if r.url.SetTextColor then r.url:SetTextColor(c[1], c[2], c[3]) end
      r:Show()
    end
    for i = #links + 1, #self.rows do self.rows[i]:Hide() end
  end
  return s
end
U.SRC = { web = { 0.45, 0.68, 0.95 }, guild = C.gold }

-- Interruptor (prendido/apagado) para las listas de opciones.
function U.switch(parent, onChange)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(34, 16)
  b.bgT = U.fill(b, C.input, 1); b.edgeT = U.edge(b, C.btnLine, 1)
  b.knob = tex(b, "ARTWORK", C.muted); b.knob:SetSize(14, 12)
  function b.SetChecked(self, on)
    self.checked = on and true or false
    self.knob:ClearAllPoints(); self.knob:SetPoint(on and "RIGHT" or "LEFT", on and -2 or 2, 0)
    local c = on and C.gold or C.muted
    if self.knob.SetVertexColor then self.knob:SetVertexColor(c[1], c[2], c[3], 1) end
    self.edgeT:SetColor(on and C.border[1] or C.btnLine[1], on and C.border[2] or C.btnLine[2], on and C.border[3] or C.btnLine[3], 1)
  end
  function b.GetChecked(self) return self.checked or false end
  b:SetScript("OnClick", function(self) self:SetChecked(not self.checked); if onChange then onChange(self.checked) end end)
  b:SetChecked(false)
  return b
end

-- Cómo se escribe un personaje: en WoW Forever con apellido; en los demás clientes, con el reino.
function U.nameHint()
  local en, forever = ns.lang and ns.lang() == "en", WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18)
  if forever then return en and "First Last" or "Nombre Apellido" end
  return en and "Name-Realm" or "Nombre-Reino"
end

-- Marco que se desplaza con la rueda; devuelve el marco y su contenido. Al cambiar lo de adentro hay que
-- darle alto al contenido (child:SetHeight) para que se sepa hasta dónde llega.
function U.wheel(parent, w, step)
  local s = CreateFrame("ScrollFrame", nil, parent)
  s.child = CreateFrame("Frame", nil, s); s.child:SetSize(w, 1)
  s:SetScrollChild(s.child)
  if s.EnableMouseWheel then s:EnableMouseWheel(true) end
  s:SetScript("OnMouseWheel", function(self, delta)
    local max = (self.GetVerticalScrollRange and self:GetVerticalScrollRange()) or 0
    local now = (self.GetVerticalScroll and self:GetVerticalScroll()) or 0
    self:SetVerticalScroll(math.max(0, math.min(max, now - (delta or 0) * (step or 44))))
  end)
  function s.Top(self) if self.SetVerticalScroll then self:SetVerticalScroll(0) end end
  return s, s.child
end
