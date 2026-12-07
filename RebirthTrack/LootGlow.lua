local ADDON, ns = ...
ns = ns or {}

-- ── Brillo en las bolsas para quien lleva el consejo ─────────────────────────────────────────
-- Lo que lootea en una instancia (verde o mejor, lo detecta Collect.lua en el chat de botín) queda
-- marcado con un brillo en las bolsas mientras se pueda intercambiar (2 h) y hasta que lo suma al
-- consejo con Alt+clic. Es solo una ayuda: con Alt+clic se puede sumar cualquier ítem.
-- Las marcas van por id de ítem en RebirthTrackDB.lootGlow = { [id] = hora }.

local WINDOW = 7200 -- se puede intercambiar 2 h desde que se saqueó

local function marks()
  local d = ns.db and ns.db() or {}
  d.lootGlow = type(d.lootGlow) == "table" and d.lootGlow or {}
  local now = time()
  for id, at in pairs(d.lootGlow) do if type(at) ~= "number" or now - at > WINDOW then d.lootGlow[id] = nil end end
  return d.lootGlow
end

local function shown(id)
  if not id or not (ns.councilCanRun and ns.councilCanRun()) then return false end
  return marks()[id] ~= nil
end

local function itemIdAt(bag, slot)
  if C_Container and C_Container.GetContainerItemID then return C_Container.GetContainerItemID(bag, slot) end
  if GetContainerItemID then return GetContainerItemID(bag, slot) end
  return nil
end

-- El brillo: el borde dorado de los botones de acción, en modo aditivo y latiendo suave.
local function glowOf(btn)
  if btn.rtGlow then return btn.rtGlow end
  local g = btn:CreateTexture(nil, "OVERLAY")
  g:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
  if g.SetBlendMode then g:SetBlendMode("ADD") end
  g:SetVertexColor(1, 0.82, 0.25, 1)
  local w = (btn.GetWidth and btn:GetWidth()) or 37
  g:SetSize(w * 1.8, w * 1.8)
  g:SetPoint("CENTER", btn, "CENTER", 0, 0)
  if g.CreateAnimationGroup then
    local ag = g:CreateAnimationGroup()
    if ag.SetLooping then ag:SetLooping("BOUNCE") end
    local a = ag:CreateAnimation("Alpha")
    if a.SetFromAlpha then a:SetFromAlpha(1); a:SetToAlpha(0.35) end
    if a.SetDuration then a:SetDuration(0.9) end
    g.anim = ag
  end
  g:Hide()
  btn.rtGlow = g
  return g
end

local function decorate(btn, bag, slot)
  if not btn or bag == nil or slot == nil then return end
  local on = shown(itemIdAt(bag, slot))
  if not on and not btn.rtGlow then return end
  local g = glowOf(btn)
  g:SetShown(on)
  if g.anim then if on then g.anim:Play() else g.anim:Stop() end end
end

-- Recorre los botones de una bolsa (interfaz nueva: EnumerateValidItems; vieja: NombreItemN).
local function updateFrame(frame)
  if not frame then return end
  if frame.EnumerateValidItems then
    for _, b in frame:EnumerateValidItems() do
      local bag = (b.GetBagID and b:GetBagID()) or (b.GetParent and b:GetParent() and b:GetParent():GetID())
      pcall(decorate, b, bag, b:GetID())
    end
    return
  end
  local name = frame.GetName and frame:GetName()
  local bag = frame.GetID and frame:GetID()
  if not name or bag == nil then return end
  for i = 1, 40 do
    local b = _G[name .. "Item" .. i]
    if not b then break end
    pcall(decorate, b, bag, b:GetID())
  end
end

local function frames()
  local out = {}
  for i = 1, 13 do local f = _G["ContainerFrame" .. i]; if f then out[#out + 1] = f end end
  if _G.ContainerFrameCombinedBags then out[#out + 1] = _G.ContainerFrameCombinedBags end
  return out
end

local function refreshAll()
  for _, f in ipairs(frames()) do
    if f.IsShown and f:IsShown() then pcall(updateFrame, f) end
  end
end

local hooked = false
local function hook()
  if hooked or not hooksecurefunc then return end
  hooked = true
  if type(rawget(_G, "ContainerFrame_Update")) == "function" then pcall(hooksecurefunc, "ContainerFrame_Update", updateFrame) end
  for _, f in ipairs(frames()) do
    if f.UpdateItems then pcall(hooksecurefunc, f, "UpdateItems", updateFrame) end
  end
end

-- Lo saqueé yo en una instancia: marcar.
function ns.lootGlowAdd(id)
  if not id then return end
  marks()[id] = time()
  refreshAll()
end
-- Ya lo sumé al consejo: sin brillo.
function ns.lootGlowDone(id)
  if not id then return end
  marks()[id] = nil
  refreshAll()
end
ns._lootGlow = { marks = marks, shown = shown, decorate = decorate, updateFrame = updateFrame }

local f = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "BAG_UPDATE_DELAYED", "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED", "PARTY_LOOT_METHOD_CHANGED" }) do
  pcall(f.RegisterEvent, f, e)
end
f:SetScript("OnEvent", function(_, e)
  if e == "PLAYER_LOGIN" then hook() end
  refreshAll()
end)
