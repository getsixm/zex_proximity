-- The microphone on the screen. Nothing moves while the player talks: it appears, it goes away.
if not Config.Enabled then return end

local show = Config.Indicator.show
local ready, untilTime, shown = false, 0, nil

RegisterNUICallback('ready', function(_, answer)
  answer({ position = Config.Indicator.position, lang = Config.Language or SixM.GetLanguage and SixM.GetLanguage() or 'en' })
  ready, shown = true, nil
  MinimapPlace(true)   -- a page that has just loaded knows no place yet
  Refresh()
end)

local function word()
  if Voice.talking == 'radio' then return Text('radio') end
  if Voice.talking == 'phone' then return Text('phone') end
  return Text(Config.Ranges[Voice.range].name)
end

-- The page follows the minimap while our microphone is there.
local onScreen, following = false, false
local function follow()
  if following or Config.Indicator.position ~= 'minimap' then return end
  following = true
  CreateThread(function()
    while onScreen do
      local map = MinimapPlace()
      if map then SendNUIMessage(map) end
      Wait(250)
    end
    following = false
  end)
end

function Refresh()
  local on = show ~= 'never' and (show == 'always' or Voice.talking or GetGameTimer() < untilTime) and true or false
  local hud = GetResourceState('zex_hud') == 'started'
  local now = json.encode({ on, hud, on and word() or '', Voice.talking or false, Voice.range })
  if now == shown then return end
  shown = now
  -- Three bars: the range in three parts, whatever the length of the list. The icon: the radio, the phone, or the microphone.
  local bars = math.ceil(Voice.range / #Config.Ranges * 3)
  if hud then
    TriggerEvent('zex_hud:onVoice', on and { range = bars, talking = Voice.talking ~= false, icon = Voice.talking and Voice.talking ~= 'near' and Voice.talking or nil } or nil)
  end
  if ready then
    onScreen = on and not hud
    if onScreen then follow() end
    SendNUIMessage(on and not hud and { action = 'show', text = word(), talking = Voice.talking ~= false, icon = Voice.talking or 'near', range = bars } or { action = 'hide' })
  end
end
ShowTalking = Refresh

function ShowRange()
  untilTime = GetGameTimer() + 2000
  Refresh()
  SetTimeout(2050, Refresh)
end

-- Another HUD can draw it: exports.zex_proximity:GetVoice()
exports('GetVoice', function()
  local r = Config.Ranges[Voice.range]
  return { range = Voice.range, name = r.name, distance = r.distance, talking = Voice.talking ~= false, on = Voice.talking or nil, radio = Voice.radio ~= 0, call = Voice.call ~= 0, state = SixM.GetVoiceState() }
end)
exports('SetRange', function(i) return SetRange(math.tointeger(tonumber(i) or 0) or 0) end)
AddEventHandler('onClientResourceStart', function(name) if name == 'zex_hud' then shown = nil SetTimeout(1000, Refresh) end end)
AddEventHandler('onClientResourceStop', function(name)
  if name == GetCurrentResourceName() then TriggerEvent('zex_hud:onVoice') elseif name == 'zex_hud' then shown = nil end
end)
if show == 'always' then SetTimeout(1000, Refresh) end
