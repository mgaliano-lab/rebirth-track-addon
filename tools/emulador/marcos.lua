-- Emulador visual: marcos, regiones, anclas, texto y eventos de WoW, dibujados en una lista plana.
-- Corre con LuaJIT (Lua 5.1, el mismo dialecto y los mismos límites que el juego).
local E = ...
local Region, Frame, Texture, FontString = {}, {}, {}, {}
local seq = 0
E.frames, E.events, E.updates, E.missing = {}, {}, {}, {}
E.W, E.H = E.W or 1600, E.H or 900
E.focus, E.hover, E.mx, E.my = nil, nil, 0, 0

local STRATA = { WORLD = 0, BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local LAYER = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4, HIGHLIGHT = 5 }
local POINT = {
  TOPLEFT = { 0, 0 }, TOP = { .5, 0 }, TOPRIGHT = { 1, 0 }, LEFT = { 0, .5 }, CENTER = { .5, .5 }, RIGHT = { 1, .5 },
  BOTTOMLEFT = { 0, 1 }, BOTTOM = { .5, 1 }, BOTTOMRIGHT = { 1, 1 },
}
local serial = 0 -- cambia con cada modificación de geometría: invalida los rectángulos calculados
local function dirty() serial = serial + 1 end

local function call(fn, ...)
  local ok, err = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback("", 2) end, ...)
  if not ok then E.error(err) end
  return ok
end
E.call = call
local function run(f, name, ...)
  local s = f._scripts and f._scripts[name]
  if s then call(s, f, ...) end
  for _, h in ipairs((f._hooks and f._hooks[name]) or {}) do call(h, f, ...) end
end
E.run = run

---------------------------------------------------------------- geometría
local function esc(r) -- escala efectiva
  local s = 1
  while r do s = s * (r._scale or 1); r = r._parent end
  return s
end
local rect
local measure
local function natural(r, w)
  if r._kind == "FontString" then return measure(r, w) end
  return r._w or 0, r._h or 0
end
-- Rectángulo absoluto {izquierda, arriba, ancho, alto} en píxeles de pantalla, con Y hacia abajo.
function rect(r)
  if r._rs == serial then return r._r end
  if r._busy then return { 0, 0, 0, 0 } end
  r._busy = true
  local s = esc(r)
  local out
  if r == UIParent then out = { 0, 0, E.W, E.H }
  elseif r._scrollOf then
    local p = rect(r._scrollOf); local w, h = (r._w or 0) * s, (r._h or 0) * s
    if h == 0 and r._kind == "EditBox" then h = select(2, measure(r, w / s)) * s end -- crece con lo escrito
    out = { p[1] - (r._scrollOf._sx or 0) * s, p[2] - (r._scrollOf._sy or 0) * s, w > 0 and w or p[3], h }
  else
    local xs, ys = {}, {}
    for _, p in ipairs(r._points) do
      local rel = p[2] and rect(p[2]) or { 0, 0, E.W, E.H }
      local a, b = POINT[p[1]] or POINT.CENTER, POINT[p[3]] or POINT.CENTER
      xs[#xs + 1] = { a[1], rel[1] + rel[3] * b[1] + p[4] * s }
      ys[#ys + 1] = { a[2], rel[2] + rel[4] * b[2] - p[5] * s }
    end
    local function span(list, size)
      local lo, hi, mid
      for _, v in ipairs(list) do if v[1] == 0 then lo = lo or v[2] elseif v[1] == 1 then hi = hi or v[2] else mid = mid or v[2] end end
      if lo and hi then return lo, math.max(0, hi - lo), true end
      -- Un borde y el centro (TOPLEFT + RIGHT) no estiran: el alto sigue siendo el del contenido.
      return lo, nil, false, hi, mid
    end
    local l, w, fixW, hiX, midX = span(xs, r._w and r._w > 0)
    local nw = natural(r); nw = nw * s
    if not fixW then
      w = nw
      l = l or (hiX and hiX - w) or (midX and midX - w / 2) or 0
    end
    local t, h, fixH, hiY, midY = span(ys, r._h and r._h > 0)
    if not fixH then
      local _, nh = natural(r, w / s); h = nh * s
      t = t or (hiY and hiY - h) or (midY and midY - h / 2) or 0
    end
    out = { l, t, w, h }
    out.none = #r._points == 0
  end
  r._busy = nil
  r._r, r._rs = out, serial
  return out
end
E.rect = rect

---------------------------------------------------------------- texto
local FONTS = {
  GameFontNormal = { 12, 1, .82, 0 }, GameFontNormalSmall = { 10, 1, .82, 0 }, GameFontNormalLarge = { 16, 1, .82, 0 },
  GameFontNormalHuge = { 20, 1, .82, 0 }, GameFontHighlight = { 12, 1, 1, 1 }, GameFontHighlightSmall = { 10, 1, 1, 1 },
  GameFontHighlightLarge = { 16, 1, 1, 1 }, GameFontDisable = { 12, .5, .5, .5 }, GameFontDisableSmall = { 10, .5, .5, .5 },
  NumberFontNormalSmall = { 11, 1, 1, 1 }, NumberFontNormal = { 13, 1, 1, 1 }, ChatFontNormal = { 13, 1, 1, 1 },
  GameTooltipText = { 12, 1, 1, 1 }, GameTooltipHeaderText = { 14, 1, 1, 1 }, SystemFont_Small = { 10, 1, 1, 1 },
}
for name, f in pairs(FONTS) do
  _G[name] = { _font = { "Fonts\\FRIZQT__.TTF", f[1], "" }, _rgb = { f[2], f[3], f[4], 1 }, GetFont = function(s) return unpack(s._font) end,
    SetFont = function(s, ...) s._font = { ... } end, GetTextColor = function(s) return unpack(s._rgb) end }
end
local function adv(font, size, cp)
  local m = E.metrics[(font or ""):gsub("/", "\\"):lower():match("([^\\]+)$") or ""] or E.metrics.default
  return (m[cp] or m[65] or .55) * size
end
local function codes(s)
  local out, i = {}, 1
  while i <= #s do
    local b = s:byte(i); local n = b < 0x80 and 1 or b < 0xE0 and 2 or b < 0xF0 and 3 or 4
    local cp = b
    if n > 1 then cp = n == 2 and b % 32 or n == 3 and b % 16 or b % 8; for k = 1, n - 1 do cp = cp * 64 + (s:byte(i + k) or 128) % 64 end end
    out[#out + 1] = { s:sub(i, i + n - 1), cp }; i = i + n
  end
  return out
end
-- Parte el texto con sus códigos (|c |r |T |t |H |h |n) en pedazos con color.
local function parse(text)
  local out, color, i, buf = {}, nil, 1, {}
  local function flush() if #buf > 0 then out[#out + 1] = { t = table.concat(buf), c = color }; buf = {} end end
  while i <= #text do
    local c = text:sub(i, i)
    if c == "|" then
      local k = text:sub(i + 1, i + 1)
      if k == "c" and text:sub(i + 2, i + 9):match("^%x%x%x%x%x%x%x%x$") then flush(); color = text:sub(i + 4, i + 9); i = i + 10
      elseif k == "c" and text:sub(i + 2):match("^n[%w_]+:") then local n = text:sub(i + 2):match("^n[%w_]+:"); flush(); color = "ffffff"; i = i + 2 + #n
      elseif k == "r" then flush(); color = nil; i = i + 2
      elseif k == "n" then flush(); out[#out + 1] = { nl = true }; i = i + 2
      elseif k == "T" then
        local stop = text:find("|t", i, true); flush()
        if not stop then break end
        local p = {}; for v in (text:sub(i + 2, stop - 1) .. ":"):gmatch("([^:]*):") do p[#p + 1] = v end
        local h = tonumber(p[2]) or 0; local w = tonumber(p[3]) or 0
        out[#out + 1] = { icon = p[1], h = h, w = w > 0 and w or h, ox = tonumber(p[4]) or 0, oy = tonumber(p[5]) or 0,
          tc = p[8] and { tonumber(p[8]) / tonumber(p[6]), tonumber(p[9]) / tonumber(p[6]), tonumber(p[10]) / tonumber(p[7]), tonumber(p[11]) / tonumber(p[7]) } or nil,
          rgb = p[12] and { tonumber(p[12]) / 255, tonumber(p[13]) / 255, tonumber(p[14]) / 255 } or nil }
        i = stop + 2
      elseif k == "A" then local stop = text:find("|a", i, true) or #text; flush(); out[#out + 1] = { icon = "atlas", h = 14, w = 14 }; i = stop + 2
      elseif k == "H" then local stop = text:find("|h", i, true); i = (stop or #text) + 2
      elseif k == "h" then i = i + 2
      elseif k == "|" then buf[#buf + 1] = "|"; i = i + 2
      else buf[#buf + 1] = "|"; i = i + 1 end
    elseif c == "\n" then flush(); out[#out + 1] = { nl = true }; i = i + 1
    else buf[#buf + 1] = c; i = i + 1 end
  end
  flush()
  return out
end
-- Arma los renglones. `maxw` nil = sin corte. Devuelve renglones {w, {pedazos}} y el alto de línea.
local function layoutText(fs, maxw)
  local font, size = fs._font[1], fs._font[2] or 12
  local wrap = maxw and fs._wrap ~= false
  local lines, cur = {}, { w = 0 }
  local word, wordw = {}, 0
  local function push() lines[#lines + 1] = cur; cur = { w = 0 } end
  local function putWord()
    if #word == 0 then return end
    if wrap and cur.w > 0 and cur.w + wordw > maxw + .5 then push() end
    for _, p in ipairs(word) do cur[#cur + 1] = p; cur.w = cur.w + p.w end
    word, wordw = {}, 0
  end
  for _, seg in ipairs(parse(fs._text or "")) do
    if seg.nl then putWord(); push()
    elseif seg.icon then
      local h = seg.h > 0 and seg.h or size; local w = seg.w > 0 and seg.w or h
      word[#word + 1] = { icon = seg.icon, w = w, h = h, ox = seg.ox, oy = seg.oy, tc = seg.tc, rgb = seg.rgb }; wordw = wordw + w; putWord()
    else
      local buf, bw = {}, 0
      local function chunk() if #buf > 0 then word[#word + 1] = { t = table.concat(buf), w = bw, c = seg.c }; wordw = wordw + bw; buf, bw = {}, 0 end end
      for _, ch in ipairs(codes(seg.t)) do
        local w = adv(font, size, ch[2])
        if ch[1] == " " then
          chunk(); putWord()
          if not (wrap and cur.w == 0 and #lines > 0) then cur[#cur + 1] = { t = " ", w = w }; cur.w = cur.w + w end
        else
          if wrap and wordw + bw + w > maxw and wordw + bw > 0 then chunk(); putWord(); if cur.w > 0 then push() end end
          buf[#buf + 1] = ch[1]; bw = bw + w
        end
      end
      chunk()
    end
  end
  putWord(); push()
  for _, l in ipairs(lines) do while #l > 1 and l[#l].t == " " do l.w = l.w - l[#l].w; l[#l] = nil end end -- el espacio final no ocupa
  local lh = size + (fs._spacing or 0) + 1
  local maxl = fs._maxLines and fs._maxLines > 0 and fs._maxLines
  if maxl and #lines > maxl then for i = #lines, maxl + 1, -1 do lines[i] = nil end; lines.cut = true end
  if fs._h and fs._h > 0 and wrap then
    local fit = math.max(1, math.floor((fs._h + 2) / lh))
    if #lines > fit then for i = #lines, fit + 1, -1 do lines[i] = nil end; lines.cut = true end
  end
  -- Sin corte de línea y más ancho que la caja: el juego recorta con «...»
  if maxw then
    for i, l in ipairs(lines) do
      if l.w > maxw + .5 or (lines.cut and i == #lines) then
        local dots = adv(font, size, 46) * 3
        while l.w + dots > maxw and #l > 0 do
          local p = l[#l]
          if p.t and #p.t > 1 then
            local cs = codes(p.t); local last = table.remove(cs); local w = adv(font, size, last[2])
            local t = {}; for k, v in ipairs(cs) do t[k] = v[1] end
            local np = { t = table.concat(t), w = p.w - w, c = p.c }; l[#l] = np; l.w = l.w - w
            if np.t == "" then l[#l] = nil end
          else l.w = l.w - p.w; l[#l] = nil end
        end
        l[#l + 1] = { t = "...", w = dots }; l.w = l.w + dots
        E.cuts = E.cuts or {}; E.cuts[(fs._text or ""):sub(1, 80)] = true
      end
    end
  end
  return lines, lh
end
function measure(fs, w)
  local fixed = fs._w and fs._w > 0 and fs._w
  local lines, lh = layoutText(fs, fixed or (w and w > 0 and w) or nil)
  local mw = 0
  for _, l in ipairs(lines) do mw = math.max(mw, l.w) end
  return fixed or mw, (fs._h and fs._h > 0 and fs._h) or ((fs._text or "") == "" and 0 or #lines * lh - (fs._spacing or 0))
end

---------------------------------------------------------------- Region (común)
function Region:SetPoint(point, a, b, c, d)
  local rel, rp, x, y
  if type(a) == "number" then rel, rp, x, y = self._parent, point, a, b
  elseif type(b) == "number" then rel, rp, x, y = a, point, b, c
  else rel, rp, x, y = a, b, c, d end
  if type(rel) == "string" then rel = _G[rel] end
  if a == nil and self._parent then rel = self._parent end
  if not POINT[point] then error("SetPoint: punto inválido " .. tostring(point), 2) end
  if rel == self then error("SetPoint: no se puede anclar a sí mismo", 2) end
  local p = { point, rel or self._parent or UIParent, rp or point, x or 0, y or 0 }
  for i, v in ipairs(self._points) do if v[1] == point then self._points[i] = p; dirty(); return end end
  self._points[#self._points + 1] = p; dirty()
end
function Region:ClearAllPoints() self._points = {}; dirty() end
function Region:SetAllPoints(o)
  o = type(o) == "table" and o or self._parent
  self._points = { { "TOPLEFT", o, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", o, "BOTTOMRIGHT", 0, 0 } }; dirty()
end
function Region:GetPoint(i) local p = self._points[i or 1]; if p then return p[1], p[2], p[3], p[4], p[5] end end
function Region:GetNumPoints() return #self._points end
local function resized(r) dirty(); if r._scripts and r._scripts.OnSizeChanged then local w, h = r:GetWidth(), r:GetHeight(); if w ~= r._lw or h ~= r._lh then r._lw, r._lh = w, h; run(r, "OnSizeChanged", w, h) end end end
function Region:SetSize(w, h) self._w, self._h = w, h or w; resized(self) end
function Region:SetWidth(w) self._w = w; resized(self) end
function Region:SetHeight(h) self._h = h; resized(self) end
function Region:GetWidth() return rect(self)[3] / esc(self) end
function Region:GetHeight() return rect(self)[4] / esc(self) end
function Region:GetSize() return self:GetWidth(), self:GetHeight() end
function Region:GetLeft() return rect(self)[1] / esc(self) end
function Region:GetRight() local r = rect(self); return (r[1] + r[3]) / esc(self) end
function Region:GetTop() return (E.H - rect(self)[2]) / esc(self) end
function Region:GetBottom() local r = rect(self); return (E.H - r[2] - r[4]) / esc(self) end
function Region:GetCenter() local r = rect(self); local s = esc(self); return (r[1] + r[3] / 2) / s, (E.H - r[2] - r[4] / 2) / s end
function Region:GetRect() return self:GetLeft(), self:GetBottom(), self:GetWidth(), self:GetHeight() end
function Region:Show() self:SetShown(true) end
function Region:Hide() self:SetShown(false) end
local function visible(r) while r do if not r._shown then return false end; r = r._parent end; return true end
local function notify(f, name) -- OnShow/OnHide también de los hijos que quedan visibles
  run(f, name)
  for _, c in ipairs({ unpack(f._children or {}) }) do if c._shown then notify(c, name) end end
end
function Region:SetShown(v)
  v = v and true or false
  if self._shown == v then return end
  local was = visible(self); self._shown = v; dirty()
  if self._children then
    local now = visible(self)
    if was ~= now then notify(self, now and "OnShow" or "OnHide") end
    if not v and E.focus and not visible(E.focus) then E.focus:ClearFocus() end
  end
end
function Region:IsShown() return self._shown end
function Region:IsVisible() return visible(self) end
function Region:GetParent() return self._parent end
function Region:SetAlpha(a) self._alpha = a end
function Region:GetAlpha() return self._alpha or 1 end
function Region:GetName() return self._name end
function Region:GetObjectType() return self._kind end
function Region:IsObjectType(k) return self._kind == k end
function Region:GetEffectiveScale() return esc(self) end
function Region:SetIgnoreParentAlpha() end
function Region:IsMouseOver() local r = rect(self); return E.mx >= r[1] and E.mx <= r[1] + r[3] and E.my >= r[2] and E.my <= r[2] + r[4] end
function Region:SetParent(p)
  if self._children and self._parent then for i, c in ipairs(self._parent._children) do if c == self then table.remove(self._parent._children, i) break end end end
  self._parent = p; if self._children and p then p._children[#p._children + 1] = self end; dirty()
end
function Region:CreateAnimationGroup()
  local g = { CreateAnimation = function() return setmetatable({}, { __index = function() return function() end end }) end, Play = function(s) s.on = true end, Stop = function(s) s.on = false end,
    IsPlaying = function(s) return s.on end, SetLooping = function() end, SetScript = function() end, SetToFinalAlpha = function() end }
  return g
end

---------------------------------------------------------------- Texture
function Texture:SetTexture(t) self._tex = t; self._solid = nil; return true end
function Texture:GetTexture() return self._tex end
function Texture:SetColorTexture(r, g, b, a) self._solid = { r, g, b, a or 1 }; self._tex = nil end
function Texture:SetVertexColor(r, g, b, a) self._vc = { r, g, b, a or 1 } end
function Texture:GetVertexColor() return unpack(self._vc or { 1, 1, 1, 1 }) end
function Texture:SetTexCoord(...)
  local a = { ... }
  if #a == 8 then a = { a[1], a[5], a[2], a[4] } end
  self._tc = a
end
function Texture:GetTexCoord() local t = self._tc or { 0, 1, 0, 1 }; return t[1], t[3], t[1], t[4], t[2], t[3], t[2], t[4] end
function Texture:SetAtlas(a) self._tex = "atlas:" .. tostring(a) end
function Texture:GetAtlas() return self._tex and tostring(self._tex):match("^atlas:(.+)") end
function Texture:SetDesaturated(v) self._gray = v and true or nil end
function Texture:SetBlendMode(m) self._blend = m end
function Texture:SetDrawLayer(l, s) self._layer, self._sub = l, s or 0 end
function Texture:SetGradient(o, a, b) self._grad = { o, a, b } end
function Texture:SetTextureSliceMargins(l, t, r, b) self._slice = { l, t, r, b } end
function Texture:SetTextureSliceMode() end
function Texture:SetRotation(a) self._rot = a end
function Texture:SetMask(m) self._mask = m end
function Texture:AddMaskTexture(m) self._mask = m._tex or "mask" end
function Texture:SetSnapToPixelGrid() end
function Texture:SetTexelSnappingBias() end
function Texture:SetHorizTile() end
function Texture:SetVertTile() end

---------------------------------------------------------------- FontString
function FontString:SetText(t) if type(t) == "table" then error("SetText: tabla", 2) end; self._text = t ~= nil and tostring(t) or ""; dirty() end
function FontString:SetFormattedText(f, ...) self:SetText(f:format(...)) end
function FontString:GetText() return self._text ~= "" and self._text or nil end
function FontString:SetFont(p, s, fl) self._font = { p, s, fl }; dirty(); return true end
function FontString:GetFont() return unpack(self._font) end
function FontString:SetFontObject(o) if type(o) == "string" then o = _G[o] end; if o then self._font = { unpack(o._font) }; self._rgb = { unpack(o._rgb) }; dirty() end end
function FontString:SetTextColor(r, g, b, a) self._rgb = { r, g, b, a or 1 } end
function FontString:GetTextColor() return unpack(self._rgb) end
FontString.SetVertexColor = FontString.SetTextColor
function FontString:SetJustifyH(j) self._jh = j end
function FontString:SetJustifyV(j) self._jv = j end
function FontString:SetWordWrap(v) self._wrap = v; dirty() end
function FontString:SetNonSpaceWrap() end
function FontString:SetMaxLines(n) self._maxLines = n; dirty() end
function FontString:SetSpacing(n) self._spacing = n; dirty() end
function FontString:SetShadowOffset() end
function FontString:SetShadowColor() end
function FontString:SetDrawLayer(l, s) self._layer, self._sub = l, s or 0 end
function FontString:GetStringWidth() local w = 0; for _, l in ipairs((layoutText({ _font = self._font, _text = self._text, _wrap = false }))) do w = math.max(w, l.w) end; return w end
FontString.GetUnboundedStringWidth = FontString.GetStringWidth
function FontString:GetStringHeight() local r = rect(self); local h = self._h; self._h = nil; local _, v = measure(self, r[3] / esc(self)); self._h = h; return v end
function FontString:GetNumLines() return #(layoutText(self, self:GetWidth())) end
function FontString:IsTruncated() return self:GetStringWidth() > self:GetWidth() + .5 end

---------------------------------------------------------------- Frame
local function newRegion(kind, parent, name)
  seq = seq + 1
  local o = { _kind = kind, _parent = parent, _shown = true, _points = {}, _seq = seq, _name = name }
  if name then _G[name] = o end
  return o
end
local NOPS = { "SetClampedToScreen", "SetClampRectInsets", "SetHitRectInsets", "SetUserPlaced", "SetDontSavePosition", "SetFlattensRenderLayers", "EnableGamePadButton", "SetHyperlinksEnabled",
  "SetBlinkSpeed", "SetIndentedWordWrap", "SetFading", "SetAttribute", "SetMouseClickEnabled", "SetMouseMotionEnabled", "SetPassThroughButtons", "SetUsingParentLevel", "SetFixedFrameStrata", "SetFixedFrameLevel" }
for _, n in ipairs(NOPS) do Frame[n] = function() end end
function Frame:SetClipsChildren(v) self._clip = v end
function Frame:CreateTexture(name, layer, tmpl, sub) local t = newRegion("Texture", self, name); t._layer, t._sub = layer or "ARTWORK", sub or 0; self._regions[#self._regions + 1] = t; return setmetatable(t, { __index = Texture }) end
Frame.CreateMaskTexture = Frame.CreateTexture
function Frame:CreateFontString(name, layer, tmpl)
  local t = newRegion("FontString", self, name); t._layer, t._sub, t._text = layer or "ARTWORK", 0, ""
  local o = _G[tmpl or ""] or GameFontNormal; if tmpl and not _G[tmpl] then E.miss("fuente " .. tmpl) end
  t._font, t._rgb = { unpack(o._font) }, { unpack(o._rgb) }
  self._regions[#self._regions + 1] = t; return setmetatable(t, { __index = FontString })
end
function Frame:GetRegions() return unpack(self._regions) end
function Frame:GetChildren() return unpack(self._children) end
function Frame:GetNumChildren() return #self._children end
function Frame:SetScript(n, fn) self._scripts[n] = fn; if n == "OnUpdate" then E.updates[self] = fn and true or nil end end
function Frame:GetScript(n) return self._scripts[n] end
function Frame:HasScript() return true end
function Frame:HookScript(n, fn) self._hooks[n] = self._hooks[n] or {}; table.insert(self._hooks[n], fn) end
function Frame:RegisterEvent(e) E.events[e] = E.events[e] or {}; E.events[e][self] = seq; seq = seq + 1; return true end
function Frame:RegisterUnitEvent(e) return self:RegisterEvent(e) end
function Frame:UnregisterEvent(e) if E.events[e] then E.events[e][self] = nil end end
function Frame:UnregisterAllEvents() for _, l in pairs(E.events) do l[self] = nil end end
function Frame:IsEventRegistered(e) return E.events[e] and E.events[e][self] and true or false end
function Frame:SetFrameStrata(s) self._strata = s end
function Frame:GetFrameStrata() local f = self; while f do if f._strata then return f._strata end; f = f._parent end; return "MEDIUM" end
function Frame:SetFrameLevel(n) self._level = math.max(0, n) end
function Frame:GetFrameLevel() if self._level then return self._level end; return self._parent and self._parent.GetFrameLevel and self._parent:GetFrameLevel() + 1 or 0 end
function Frame:Raise() E.top = (E.top or 0) + 1; self._raise = E.top end
function Frame:SetToplevel(v) self._toplevel = v; if v then self:Raise() end end
function Frame:Lower() self._raise = nil end
function Frame:SetScale(s) self._scale = s; dirty() end
function Frame:GetScale() return self._scale or 1 end
function Frame:EnableMouse(v) self._mouse = v and true or false end
function Frame:IsMouseEnabled() return self._mouse end
function Frame:EnableMouseWheel(v) self._wheel = v end
function Frame:EnableKeyboard(v) self._kbd = v end
function Frame:IsKeyboardEnabled() return self._kbd end
function Frame:SetPropagateKeyboardInput(v) self._prop = v end
function Frame:SetMovable(v) self._movable = v end
function Frame:IsMovable() return self._movable end
function Frame:SetResizable(v) self._resizable = v end
function Frame:SetResizeBounds(a, b, c, d) self._bounds = { a, b, c, d } end
Frame.SetMinResize = Frame.SetResizeBounds
function Frame:SetMaxResize() end
function Frame:RegisterForDrag(b) self._drag = b end
local function pin(f) local r = rect(f); local s = esc(f); f._points = { { "TOPLEFT", UIParent, "TOPLEFT", r[1] / s, -r[2] / s } }; dirty() end
function Frame:StartMoving() if not self._movable then error("StartMoving: el marco no es movible", 2) end; pin(self); E.moving = { self, E.mx, E.my } end
function Frame:StartSizing() local w, h = self:GetSize(); pin(self); self._w, self._h = w, h; E.sizing = { self, E.mx, E.my, w, h } end
function Frame:StopMovingOrSizing() E.moving, E.sizing = nil, nil end
function Frame:SetID(n) self._id = n end
function Frame:GetID() return self._id or 0 end
function Frame:GetAttribute() end
function Frame:SetBackdrop(b) self._bd = b end
function Frame:GetBackdrop() return self._bd end
function Frame:SetBackdropColor(r, g, b, a) self._bdc = { r, g, b, a or 1 } end
function Frame:SetBackdropBorderColor(r, g, b, a) self._bdb = { r, g, b, a or 1 } end
function Frame:GetBackdropColor() return unpack(self._bdc or { 1, 1, 1, 1 }) end
function Frame:IsForbidden() return false end
function Frame:IsProtected() return false end

local Button = {}
function Button:RegisterForClicks(...) self._clicks = { ... } end
function Button:Click(b) b = b or "LeftButton"; if self._disabled then return end; run(self, "PreClick", b); run(self, "OnClick", b, false); run(self, "PostClick", b) end
function Button:SetEnabled(v) self._disabled = not v; run(self, v and "OnEnable" or "OnDisable") end
function Button:Enable() self:SetEnabled(true) end
function Button:Disable() self:SetEnabled(false) end
function Button:IsEnabled() return not self._disabled end
function Button:GetFontString() return self._fs end
function Button:SetFontString(fs) self._fs = fs end
function Button:SetText(t) if not self._fs then self._fs = self:CreateFontString(nil, "OVERLAY", "GameFontNormal"); self._fs:SetPoint("CENTER") end; self._fs:SetText(t) end
function Button:GetText() return self._fs and self._fs:GetText() end
function Button:GetTextWidth() return self._fs and self._fs:GetStringWidth() or 0 end
function Button:SetNormalFontObject(o) self:SetText(self:GetText() or ""); self._fs:SetFontObject(o) end
function Button:SetHighlightFontObject() end
function Button:SetDisabledFontObject() end
local function stateTex(field, layer)
  return function(self, t)
    if type(t) == "table" then self[field] = t return end
    if not self[field] then self[field] = self:CreateTexture(nil, layer); self[field]:SetAllPoints(self) end
    self[field]:SetTexture(t)
  end, function(self) if not self[field] then self[field] = self:CreateTexture(nil, layer); self[field]:SetAllPoints(self) end; return self[field] end
end
Button.SetNormalTexture, Button.GetNormalTexture = stateTex("_nt", "ARTWORK")
Button.SetHighlightTexture, Button.GetHighlightTexture = stateTex("_ht", "HIGHLIGHT")
Button.SetPushedTexture, Button.GetPushedTexture = stateTex("_pt", "PUSHED")
Button.SetDisabledTexture, Button.GetDisabledTexture = stateTex("_dt", "PUSHED")
function Button:LockHighlight() self._lockh = true end
function Button:UnlockHighlight() self._lockh = nil end
function Button:SetButtonState() end
function Button:SetPushedTextOffset() end
function Button:SetMotionScriptsWhileDisabled() end
local Check = setmetatable({}, { __index = Button })
function Check:SetChecked(v) self._checked = v and true or false end
function Check:GetChecked() return self._checked or false end
Check.SetCheckedTexture, Check.GetCheckedTexture = stateTex("_ct", "CHECKED")

local Scroll = {}
function Scroll:SetScrollChild(c) self._child = c; c._scrollOf = self; if c._parent ~= self then c:SetParent(self) end; dirty() end
function Scroll:GetScrollChild() return self._child end
function Scroll:SetVerticalScroll(v) self._sy = v; dirty(); run(self, "OnVerticalScroll", v) end
function Scroll:GetVerticalScroll() return self._sy or 0 end
function Scroll:SetHorizontalScroll(v) self._sx = v; dirty() end
function Scroll:GetHorizontalScroll() return self._sx or 0 end
function Scroll:GetVerticalScrollRange() if not self._child then return 0 end; return math.max(0, self._child:GetHeight() - self:GetHeight()) end
function Scroll:GetHorizontalScrollRange() return 0 end
function Scroll:UpdateScrollChildRect() end

local Edit = {}
function Edit:SetText(t) self._text = tostring(t or ""); self._sel = nil; dirty(); run(self, "OnTextChanged", false) end
function Edit:GetText() return self._text or "" end
function Edit:Insert(t) self:SetText(self:GetText() .. t) end
function Edit:SetFocus() if E.focus == self then return end; if E.focus then E.focus:ClearFocus() end; E.focus = self; run(self, "OnEditFocusGained") end
function Edit:ClearFocus() if E.focus == self then E.focus = nil; run(self, "OnEditFocusLost") end end
function Edit:HasFocus() return E.focus == self end
function Edit:HighlightText(a, b) self._sel = not (a == 0 and b == 0) end
function Edit:SetMaxLetters(n) self._max = n end
function Edit:SetAutoFocus(v) end
function Edit:SetNumeric(v) self._numeric = v end
function Edit:SetMultiLine(v) self._multi = v end
function Edit:SetCursorPosition() end
function Edit:GetCursorPosition() return #self:GetText() end
function Edit:SetTextInsets(l, r, t, b) self._ins = { l, r, t, b } end
function Edit:GetNumber() return tonumber(self:GetText()) or 0 end
function Edit:SetNumber(n) self:SetText(n) end
function Edit:SetPassword() end
function Edit:SetEnabled(v) self._disabled = not v end
function Edit:SetAltArrowKeyMode() end
for _, k in ipairs({ "SetFont", "GetFont", "SetFontObject", "SetTextColor", "GetTextColor", "SetJustifyH", "SetJustifyV", "SetSpacing", "SetShadowOffset" }) do Edit[k] = FontString[k] end

local Slider = {}
function Slider:SetMinMaxValues(a, b) self._min, self._maxv = a, b end
function Slider:GetMinMaxValues() return self._min or 0, self._maxv or 1 end
function Slider:SetValue(v) v = math.min(self._maxv or v, math.max(self._min or v, v)); if self._step and self._step > 0 then v = math.floor((v - (self._min or 0)) / self._step + .5) * self._step + (self._min or 0) end; if v ~= self._val then self._val = v; run(self, "OnValueChanged", v, true) end end
function Slider:GetValue() return self._val or 0 end
function Slider:SetValueStep(v) self._step = v end
function Slider:SetObeyStepOnDrag() end
function Slider:SetOrientation(o) self._orient = o end
function Slider:SetThumbTexture(t) if type(t) == "table" then self._thumb = t else self._thumb = self:CreateTexture(nil, "OVERLAY"); self._thumb:SetTexture(t); self._thumb:SetSize(10, 18) end end
function Slider:GetThumbTexture() if not self._thumb then self:SetThumbTexture("Interface\\Buttons\\WHITE8X8") end; return self._thumb end
function Slider:SetStatusBarTexture(t) self._sbt = self._sbt or self:CreateTexture(nil, "ARTWORK"); if type(t) == "string" then self._sbt:SetTexture(t) end end
function Slider:GetStatusBarTexture() return self._sbt end
function Slider:SetStatusBarColor(...) self:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8"); self._sbt:SetVertexColor(...) end

local Model = {}
for _, n in ipairs({ "ClearModel", "SetUnit", "SetPosition", "SetFacing", "SetCamDistanceScale", "SetPortraitZoom", "SetRotation", "SetAnimation", "SetCamera", "SetModelScale", "RefreshCamera", "SetSequence", "SetPaused" }) do Model[n] = function() end end
function Model:SetCreature(id) self._creature = id end
function Model:SetDisplayInfo(id) self._creature = id end
function Model:GetModelFileID() return nil end

local Tip = {}
function Tip:SetOwner(o, anchor, x, y) self._owner, self._anchor, self._ox, self._oy = o, anchor, x or 0, y or 0; self._lines = {}; self._shown = false end
function Tip:GetOwner() return self._owner end
function Tip:IsOwned(o) return self._owner == o end
function Tip:ClearLines() self._lines = {} end
function Tip:SetText(t, r, g, b) self._lines = { { l = tostring(t), c = { r or 1, g or .82, b or 0 }, head = true } }; self:Show() end
function Tip:AddLine(t, r, g, b, wrap) self._lines[#self._lines + 1] = { l = tostring(t or " "), c = { r or 1, g or .82, b or 0 }, wrap = wrap, head = #self._lines == 0 } end
function Tip:AddDoubleLine(l, rr, a, b, c, d, e, f) self._lines[#self._lines + 1] = { l = tostring(l), r = tostring(rr), c = { a or 1, b or .82, c or 0 }, rc = { d or 1, e or .82, f or 0 }, head = #self._lines == 0 } end
function Tip:NumLines() return #self._lines end
function Tip:SetHyperlink(link) E.tipItem(self, link) end
function Tip:SetItemByID(id) E.tipItem(self, "item:" .. id) end
function Tip:SetSpellByID(id) E.tipSpell(self, id) end
function Tip:SetInventoryItem() end
function Tip:SetBagItem() end
function Tip:SetTalent() end
function Tip:SetUnit() end
function Tip:GetItem() return self._item and self._item[1], self._item and self._item[2] end
function Tip:GetUnit() end
function Tip:GetSpell() end
function Tip:SetMinimumWidth() end
function Tip:FadeOut() self:Hide() end

local CLASS = { Button = Button, CheckButton = Check, ScrollFrame = Scroll, EditBox = Edit, Slider = Slider, StatusBar = Slider, GameTooltip = Tip, PlayerModel = Model, Model = Model, DressUpModel = Model, Cooldown = {}, Frame = {}, SimpleHTML = {}, ScrollingMessageFrame = {} }
local function index(class) return function(_, k) return class[k] or Frame[k] or Region[k] end end
for k, v in pairs(Region) do Texture[k] = Texture[k] or v; FontString[k] = FontString[k] or v end
CLASS.Cooldown.SetCooldown = function() end
CLASS.ScrollingMessageFrame.AddMessage = function(_, t) E.say(t) end
local META = {}
for k, c in pairs(CLASS) do META[k] = { __index = index(c) } end

function CreateFrame(kind, name, parent, tmpl)
  if not META[kind] then E.miss("marco " .. tostring(kind)); kind = "Frame" end
  if type(parent) == "string" then parent = _G[parent] end
  local f = newRegion(kind, parent, name)
  f._regions, f._children, f._scripts, f._hooks = {}, {}, {}, {}
  setmetatable(f, META[kind])
  if parent then parent._children[#parent._children + 1] = f end
  E.frames[#E.frames + 1] = f
  if kind == "Button" or kind == "CheckButton" or kind == "EditBox" or kind == "Slider" then f._mouse = true end
  if kind == "EditBox" then f._font = { "Fonts\\FRIZQT__.TTF", 12, "" }; f._rgb = { 1, 1, 1, 1 }; f._text = "" end
  if kind == "GameTooltip" then f._lines = {}; f._shown = false; f._strata = "TOOLTIP" end
  tmpl = tmpl or ""
  if tmpl:find("UIPanelButtonTemplate") then f:SetBackdropColor(.45, .08, .06, 1); f:SetBackdropBorderColor(.6, .5, .2, 1); f._bd = {}; f:SetSize(90, 22); f:SetText("") end
  if tmpl:find("InputBox") then f:SetBackdropColor(0, 0, 0, .6); f:SetBackdropBorderColor(.5, .5, .5, 1); f._bd = {} end
  if tmpl:find("CloseButton") then f:SetSize(32, 32); f:SetText("|cffff6060×|r"); f:SetScript("OnClick", function(s) s:GetParent():Hide() end) end
  if tmpl:find("UICheckButton") or tmpl:find("InterfaceOptionsCheck") then f:SetSize(26, 26); f:SetBackdropColor(0, 0, 0, .6); f:SetBackdropBorderColor(.6, .5, .2, 1); f._bd = {}; f:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check"); f.Text = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); f.Text:SetPoint("LEFT", f, "RIGHT", 0, 1); f.text = f.Text end
  if tmpl:find("UIPanelScrollFrame") then
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(s, d) s:SetVerticalScroll(math.max(0, math.min(s:GetVerticalScrollRange(), s:GetVerticalScroll() - d * 40))) end)
    local b = CreateFrame("Slider", name and name .. "ScrollBar", f); b:SetPoint("TOPLEFT", f, "TOPRIGHT", 6, -16); b:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", 6, 16); b:SetWidth(8); b._auto = f; f.ScrollBar = b
  end
  return f
end

---------------------------------------------------------------- lista de dibujo
local function num(v) return math.floor(v * 100 + .5) / 100 end
local function inter(a, b)
  if not a then return b end
  local x, y = math.max(a[1], b[1]), math.max(a[2], b[2])
  return { x, y, math.max(0, math.min(a[1] + a[3], b[1] + b[3]) - x), math.max(0, math.min(a[2] + a[4], b[2] + b[4]) - y) }
end
local function order()
  local list = {}
  local function walk(f, strata, level, raise, clip, alpha)
    if not f._shown then return end
    strata = f._strata and (STRATA[f._strata] or 3) or strata
    level = f._level or level + 1
    raise = f._raise or raise
    alpha = alpha * (f._alpha or 1)
    list[#list + 1] = { f = f, s = strata, l = level, r = raise, q = f._seq, clip = clip, a = alpha }
    if f._kind == "ScrollFrame" or f._clip then clip = inter(clip, rect(f)) end
    for _, c in ipairs(f._children) do walk(c, strata, level, raise, clip, alpha) end
  end
  walk(UIParent, 3, -1, 0, nil, 1)
  for _, f in ipairs(E.frames) do if not f._parent and f ~= UIParent and f._kind ~= "GameTooltip" then walk(f, 3, 0, 0, nil, 1) end end
  table.sort(list, function(a, b)
    if a.s ~= b.s then return a.s < b.s end
    if a.r ~= b.r then return a.r < b.r end
    if a.l ~= b.l then return a.l < b.l end
    return a.q < b.q
  end)
  return list
end
local function textOps(out, fs, r, clip, alpha, sc)
  if (fs._text or "") == "" then return end
  local lines, lh = layoutText(fs, r[3] / sc > 0 and ((fs._w and fs._w > 0) or #(fs._points or {}) > 1 or fs._kind == "EditBox") and r[3] / sc + .01 or nil)
  local total = #lines * lh
  local jv = fs._jv or "MIDDLE"
  local y = r[2] + (jv == "TOP" and 0 or jv == "BOTTOM" and r[4] - total * sc or (r[4] - total * sc) / 2)
  for _, l in ipairs(lines) do
    local jh = fs._jh or "CENTER"
    local x = r[1] + (jh == "LEFT" and 0 or jh == "RIGHT" and r[3] - l.w * sc or (r[3] - l.w * sc) / 2)
    for _, p in ipairs(l) do
      if p.icon then out[#out + 1] = { k = "i", x = num(x + p.ox * sc), y = num(y + ((lh - p.h) / 2 - p.oy) * sc), w = num(p.w * sc), h = num(p.h * sc), t = p.icon, tc = p.tc, v = p.rgb, a = alpha, c = clip }
      elseif p.t ~= " " then
        local c = fs._rgb
        out[#out + 1] = { k = "t", x = num(x), y = num(y + lh * sc * .5), s = p.t, f = fs._font[1], z = num((fs._font[2] or 12) * sc), rgb = p.c or ("%02x%02x%02x"):format(math.min(255, c[1] * 255), math.min(255, c[2] * 255), math.min(255, c[3] * 255)), a = alpha * (c[4] or 1), c = clip, w = num(p.w * sc) }
      end
      x = x + p.w * sc
    end
    y = y + lh * sc
  end
end
function E.draw()
  local out = {}
  for _, e in ipairs(order()) do
    local f, clip = e.f, e.clip
    local r = rect(f); local sc = esc(f)
    local on = (E.hover == f or f._lockh) and not f._disabled
    if f._bd and not r.none then
      if f._bdc or f._bd.bgFile then out[#out + 1] = { k = "r", x = num(r[1]), y = num(r[2]), w = num(r[3]), h = num(r[4]), v = f._bdc or { 0, 0, 0, .7 }, a = e.a, c = clip } end
      if f._bdb or f._bd.edgeFile then out[#out + 1] = { k = "e", x = num(r[1]), y = num(r[2]), w = num(r[3]), h = num(r[4]), v = f._bdb or { 1, 1, 1, .5 }, a = e.a, c = clip } end
    end
    local regs = {}
    for i, g in ipairs(f._regions or {}) do if g._shown then regs[#regs + 1] = { g, LAYER[g._layer] or (g._layer == "CHECKED" and 5) or 0, g._sub or 0, i } end end
    table.sort(regs, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end; if a[3] ~= b[3] then return a[3] < b[3] end; return a[4] < b[4] end)
    for _, g in ipairs(regs) do
      g = g[1]
      local skip = g._layer == "PUSHED" or (g._layer == "HIGHLIGHT" and not on) or (g._layer == "CHECKED" and not f._checked)
      if not skip then
        local gr = rect(g); local a = e.a * (g._alpha or 1)
        if g._kind == "FontString" then if not gr.none then textOps(out, g, gr, clip, a, esc(g)) end
        elseif not gr.none and gr[3] > 0 and gr[4] > 0 and (g._tex or g._solid) then
          out[#out + 1] = { k = g._solid and "r" or "i", x = num(gr[1]), y = num(gr[2]), w = num(gr[3]), h = num(gr[4]), t = g._tex, tc = g._tc, v = g._solid or g._vc, g = g._gray, sl = g._slice, m = g._mask and true or nil, b = g._blend, a = a, c = clip }
        end
      end
    end
    if f._kind == "EditBox" then
      local ins = f._ins or { 0, 0, 0, 0 }
      local tr = { r[1] + ins[1] * sc, r[2] + ins[3] * sc, r[3] - (ins[1] + ins[2]) * sc, r[4] - (ins[3] + ins[4]) * sc }
      textOps(out, { _kind = "EditBox", _text = (f._text or "") .. (E.focus == f and "_" or ""), _font = f._font, _rgb = f._rgb, _jh = f._jh or "LEFT", _jv = f._multi and "TOP" or "MIDDLE", _wrap = f._multi or false }, tr, inter(clip, r), e.a, sc)
    elseif f._kind == "Slider" and f._auto then
      local range = f._auto:GetVerticalScrollRange()
      if range > 0 then local th = math.max(24, r[4] * f._auto:GetHeight() / (range + f._auto:GetHeight())); out[#out + 1] = { k = "r", x = num(r[1]), y = num(r[2] + (r[4] - th) * f._auto:GetVerticalScroll() / range), w = num(r[3]), h = num(th), v = { .5, .42, .2, 1 }, a = e.a, c = clip } end
    elseif f._kind == "Slider" and f._thumb then
      local lo, hi = f:GetMinMaxValues(); local fr = hi > lo and (f:GetValue() - lo) / (hi - lo) or 0
      out[#out + 1] = { k = "r", x = num(r[1] + (r[3] - 8 * sc) * fr), y = num(r[2]), w = num(8 * sc), h = num(r[4]), v = f._thumb._vc or { .8, .6, .2, 1 }, a = e.a, c = clip }
    elseif f._kind == "PlayerModel" and f._creature then out[#out + 1] = { k = "n", x = num(r[1]), y = num(r[2]), w = num(r[3]), h = num(r[4]), n = f._creature, a = e.a, c = clip } end
  end
  for _, f in ipairs({ GameTooltip, ItemRefTooltip }) do E.drawTip(out, f, layoutText) end
  return out
end
function E.drawTip(out, f, lt)
  if not f or not f._shown or #f._lines == 0 then return end
  local w, rows = 60, {}
  for _, l in ipairs(f._lines) do
    local fs = { _font = { "Fonts\\FRIZQT__.TTF", l.head and 14 or 12, "" }, _text = l.l, _rgb = { l.c[1], l.c[2], l.c[3], 1 }, _jh = "LEFT", _jv = "TOP" }
    local lines, lh = lt(fs, 320); local lw = 0; for _, x in ipairs(lines) do lw = math.max(lw, x.w) end
    local rf; if l.r then rf = { _font = fs._font, _text = l.r, _rgb = { l.rc[1], l.rc[2], l.rc[3], 1 }, _jh = "RIGHT", _jv = "TOP" }; lw = lw + 20 + lt(rf)[1].w end
    w = math.max(w, lw); rows[#rows + 1] = { fs, #lines * lh + 3, rf }
  end
  local h = 12; for _, r in ipairs(rows) do h = h + r[2] end
  local o = f._owner and f._owner._points and rect(f._owner) or { E.mx, E.my, 0, 0 }
  local a = f._anchor or "ANCHOR_RIGHT"
  local x, y = o[1] + o[3], o[2] - h
  if a:find("CURSOR") then x, y = E.mx + 14, E.my + 14 elseif a:find("BOTTOM") then x, y = o[1], o[2] + o[4] + 2 elseif a:find("LEFT") then x = o[1] - w - 16 elseif a:find("TOP") then x = o[1] end
  x = math.max(4, math.min(E.W - w - 20, x + f._ox)); y = math.max(4, math.min(E.H - h - 4, y - f._oy))
  out[#out + 1] = { k = "r", x = x, y = y, w = w + 16, h = h, v = { .04, .04, .08, .95 }, a = 1 }
  out[#out + 1] = { k = "e", x = x, y = y, w = w + 16, h = h, v = { .55, .55, .6, 1 }, a = 1 }
  local cy = y + 7
  for _, r in ipairs(rows) do
    r[1]._w = w; textOps(out, r[1], { x + 8, cy, w + 1, r[2] }, nil, 1, 1)
    if r[3] then r[3]._w = w; textOps(out, r[3], { x + 8, cy, w + 1, r[2] }, nil, 1, 1) end
    cy = cy + r[2]
  end
end

---------------------------------------------------------------- mouse y teclado
local function hit(x, y, test)
  local l = order()
  for i = #l, 1, -1 do
    local e = l[i]; local r = rect(e.f); local c = e.clip
    if not r.none and x >= r[1] and x < r[1] + r[3] and y >= r[2] and y < r[2] + r[4] and (not c or (x >= c[1] and x < c[1] + c[3] and y >= c[2] and y < c[2] + c[4])) and test(e.f) then return e.f end
  end
end
local function mouse(f) return f._mouse or (f._mouse == nil and (f._scripts.OnEnter or f._scripts.OnMouseDown or f._scripts.OnMouseUp)) end
E.hit = function(x, y) return hit(x, y, mouse) end
function E.move(x, y)
  E.mx, E.my = x, y
  if E.moving then
    local f, ox, oy = unpack(E.moving); local s = esc(f); local p = f._points[1]
    p[4] = p[4] + (x - ox) / s; p[5] = p[5] - (y - oy) / s; E.moving = { f, x, y }; dirty(); return
  end
  if E.sizing then
    local f, ox, oy, w, h = unpack(E.sizing); local s = esc(f); local b = f._bounds or {}
    f:SetSize(math.max(b[1] or 50, math.min(b[3] or 9999, w + (x - ox) / s)), math.max(b[2] or 50, math.min(b[4] or 9999, h + (y - oy) / s))); return
  end
  if E.sliding then local f = E.sliding; local r = rect(f); local lo, hi = f:GetMinMaxValues(); f:SetValue(lo + (hi - lo) * math.max(0, math.min(1, (x - r[1]) / r[3]))); return end
  if E.press and not E.dragged and E.press._drag and math.abs(x - E.px) + math.abs(y - E.py) > 4 then E.dragged = true; run(E.press, "OnDragStart", "LeftButton"); return end
  local f = E.hit(x, y)
  if f ~= E.hover then
    local old = E.hover; E.hover = f
    if old then run(old, "OnLeave") end
    if f then run(f, "OnEnter") end
  end
end
function E.down(x, y, b)
  E.move(x, y); local f = E.hit(x, y)
  if E.focus and f ~= E.focus then E.focus:ClearFocus() end
  E.press, E.dragged, E.px, E.py = f, false, x, y
  if not f then return end
  if f._kind == "EditBox" then f:SetFocus() end
  if f._kind == "Slider" then E.sliding = f; E.move(x, y) end
  run(f, "OnMouseDown", b)
end
function E.up(x, y, b)
  local f = E.press; E.press, E.sliding = nil, nil
  if E.dragged then E.dragged = false; run(f, "OnDragStop"); E.moving, E.sizing = nil, nil; return end
  E.moving, E.sizing = nil, nil
  if not f then return end
  run(f, "OnMouseUp", b)
  if E.hit(x, y) == f and (f._kind == "Button" or f._kind == "CheckButton") and not f._disabled then
    if b == "RightButton" then
      local ok = false; for _, c in ipairs(f._clicks or {}) do if c:find("Right") or c:find("Any") then ok = true end end
      if not ok then return end
    end
    if f._kind == "CheckButton" then f._checked = not f._checked end
    f:Click(b)
  end
  E.hover = nil; E.move(x, y)
end
function E.wheel(x, y, d) local f = hit(x, y, function(f) return f._wheel and f._scripts.OnMouseWheel end); if f then run(f, "OnMouseWheel", d) end; E.hover = nil; E.move(x, y) end
function E.key(k, ch)
  local f = E.focus
  if f then
    if k == "Escape" then if f._scripts.OnEscapePressed then run(f, "OnEscapePressed") else f:ClearFocus() end
    elseif k == "Enter" and not f._multi then run(f, "OnEnterPressed")
    elseif k == "Enter" then f:SetText(f:GetText() .. "\n")
    elseif k == "Tab" then run(f, "OnTabPressed")
    elseif k == "Backspace" then local t = f._sel and "" or f:GetText():gsub("[%z\1-\127\194-\244][\128-\191]*$", ""); f:SetText(t)
    elseif ch and #ch > 0 then
      local t = (f._sel and "" or f:GetText()) .. ch
      if not (f._numeric and not ch:match("^%d+$")) and not (f._max and f._max > 0 and #codes(t) > f._max) then f:SetText(t); run(f, "OnChar", ch) end
    end
    return
  end
  local l = order()
  for i = #l, 1, -1 do local w = l[i].f; if w._kbd and w._scripts.OnKeyDown then run(w, "OnKeyDown", k == "Escape" and "ESCAPE" or k:upper()); if not w._prop then return end end end
  if k == "Escape" then for _, n in ipairs(UISpecialFrames) do if _G[n] and _G[n]:IsShown() then _G[n]:Hide() end end end
end
function E.fire(ev, ...)
  local l = {}
  for f, q in pairs(E.events[ev] or {}) do l[#l + 1] = { f, q } end
  table.sort(l, function(a, b) return a[2] < b[2] end)
  for _, v in ipairs(l) do run(v[1], "OnEvent", ev, ...) end
end
UIParent = CreateFrame("Frame", "UIParent"); UIParent._w, UIParent._h = E.W, E.H; UIParent._level = 0
WorldFrame = CreateFrame("Frame", "WorldFrame")
for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }) do CreateFrame("GameTooltip", n, UIParent) end
Minimap = CreateFrame("Frame", "Minimap", UIParent); Minimap:SetSize(140, 140); Minimap:SetPoint("TOPRIGHT", -16, -16); Minimap._bd = {}; Minimap:SetBackdropColor(.08, .12, .08, 1); Minimap:SetBackdropBorderColor(.5, .42, .2, 1); Minimap.GetZoom = function() return 0 end; Minimap.SetZoom = function() end
