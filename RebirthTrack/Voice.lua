-- Rebirth Track · Voz
-- Una sola cola para todo lo que se narra. Dos orígenes:
--   1. Un paquete de grabaciones (addon aparte y opcional, para no engordar este), que se anota con
--      RebirthTrack_AddVoice({ id, lang = "es", name, path = "Interface\\AddOns\\…\\", clips = { [clave] = segundos } })
--      Cada clip es <path><clave>.ogg.
--   2. La voz del juego (texto a voz), que usa las voces instaladas en la PC. Si no hay una en el idioma del
--      addon no se usa: leer castellano con una voz inglesa no se entiende.
-- En combate se calla y no arranca nada.
local _, ns = ...
ns = ns or {}
local V = {}
ns.voice = V

local packs, queue, now, handle = {}, {}, nil, nil
local function lang() return ns.lang and ns.lang() or "es" end
local function cfg()
  local s = (ns.db and ns.db() or {}).settings or {}
  s.voice = s.voice or {}
  return s.voice
end
V.cfg = cfg
local function inCombat() return (InCombatLockdown and InCombatLockdown()) and true or false end

function RebirthTrack_AddVoice(p)
  if type(p) ~= "table" or type(p.path) ~= "string" or type(p.clips) ~= "table" then return false end
  packs[#packs + 1] = p
  return true
end
local function pack() for _, p in ipairs(packs) do if p.lang == lang() then return p end end end

-- Voces del juego en el idioma del addon: { { id, nombre }, … }.
local WORDS = { es = { "spanish", "español", "espanol", "es-", "mexico", "españa" }, en = { "english", "en-" } }
function V.ttsVoices()
  local out = {}
  if not (C_VoiceChat and C_VoiceChat.GetTtsVoices) then return out end
  local ok, list = pcall(C_VoiceChat.GetTtsVoices)
  for _, v in ipairs(ok and type(list) == "table" and list or {}) do
    local n = tostring(v.name or ""):lower()
    for _, w in ipairs(WORDS[lang()] or WORDS.en) do
      if n:find(w, 1, true) then out[#out + 1] = { v.voiceID, v.name }; break end
    end
  end
  return out
end
local function ttsVoice()
  local l = V.ttsVoices()
  for _, v in ipairs(l) do if v[2] == cfg().tts then return v end end
  return l[1]
end

-- «pack» (narrador), «tts» (voz del juego) o nil si no se puede o el jugador la apagó.
-- cfg().mode: nil = la mejor que haya, «pack», «tts» u «off».
function V.mode()
  local m = cfg().mode
  if m == "off" then return nil end
  if m ~= "tts" and pack() then return "pack" end
  if m ~= "pack" and ttsVoice() then return "tts" end
  return nil
end
function V.has(kind) if kind == "pack" then return pack() ~= nil end; return ttsVoice() ~= nil end
function V.name()
  local m = V.mode()
  if m == "pack" then return pack().name or pack().id end
  return m == "tts" and ttsVoice()[2] or nil
end
function V.volume() return cfg().volume or 80 end
-- Cuánto dura decirlo, para acompasar la animación (14 letras por segundo es un ritmo de lectura tranquilo).
function V.length(key, text)
  local p = V.mode() == "pack" and pack()
  local s = p and tonumber(p.clips[key])
  if s then return s end
  local _, more = tostring(text):gsub("[\128-\191]", "") -- (los acentos ocupan dos bytes)
  return (#text - more) / 14
end

local function speak(text)
  local v = ttsVoice()
  if not v then return false end
  -- Los clientes viejos piden además por dónde suena; los nuevos lo sacaron.
  if Enum and Enum.VoiceTtsDestination then
    return pcall(C_VoiceChat.SpeakText, v[1], text, Enum.VoiceTtsDestination.LocalPlayback, 0, V.volume())
  end
  return pcall(C_VoiceChat.SpeakText, v[1], text, 0, V.volume())
end
local function hush()
  if handle and StopSound then pcall(StopSound, handle) end
  handle = nil
  if now and now.mode == "tts" and C_VoiceChat and C_VoiceChat.StopSpeakingText then pcall(C_VoiceChat.StopSpeakingText) end
end

local advance
local function start(it)
  local m = V.mode()
  if not m or inCombat() then queue = {}; now = nil; return false end
  it.mode = m
  now = it
  local ok
  if m == "pack" and pack().clips[it.key] then
    local will, h = PlaySoundFile(pack().path .. it.key .. ".ogg", "Dialog")
    ok, handle = will, h
  elseif m == "tts" or ttsVoice() then it.mode = "tts"; ok = speak(it.text) end -- (el paquete no trae esta frase)
  if not ok then now = nil; return false end
  C_Timer.After(V.length(it.key, it.text) + 0.3, function() if now == it then now = nil; handle = nil; advance() end end)
  return true
end
function advance() local it = table.remove(queue, 1); if it then start(it) end end

-- Dice una frase. Corta lo que estaba sonando, salvo que se pida después (after = true).
function V.say(key, text, after)
  if after and now then queue[#queue + 1] = { key = key, text = text }; return true end
  V.stop()
  return start({ key = key, text = text })
end
function V.stop() queue = {}; hush(); now = nil end
function V.speaking() return now and now.key end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:SetScript("OnEvent", function() V.stop() end)
