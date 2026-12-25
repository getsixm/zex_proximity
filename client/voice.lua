-- The keys, the range, and the microphone. The engine only opens the microphone while a key is held: it closes it by itself
-- when the player opens the pause menu, the chat, the console or a page, leaves the window, dies, or loses the server.
if not Config.Enabled then return end

Voice = { range = math.max(1, math.min(#Config.Ranges, Config.StartRange)), radio = 0, call = 0, talking = false }
local held = {}      -- 'talk' and 'radio': the keys held now
local open = {}      -- the channels asked to the engine (0: the people around)
local pressed = -math.huge
local told = {}

function Say(text, kind)
  if GetResourceState('zex_notify') == 'started' and exports.zex_notify:Notify(text, kind or 'info', 7) then return end
  TriggerEvent('chat:addMessage', { args = { text } })
end

local MICROPHONE = { denied = 'mic_denied', no_microphone = 'mic_none', no_sound = 'mic_silent' }
-- Once for each cause, and only to someone who tries to talk.
local function tellMicrophone(state)
  local name = MICROPHONE[state]
  if name and not told[state] and GetGameTimer() - pressed < 10000 then
    told[state] = true
    Say(Text(name), 'error')
  end
end
AddEventHandler('sixm:voiceState', tellMicrophone)

local function dead() return not Config.DeadCanTalk and IsEntityDead(PlayerPedId()) end

-- What the keys ask for: only the differences go to the engine.
function RefreshVoice()
  local want = {}
  local radio = held.radio and Config.Radio.enabled and Voice.radio ~= 0
  if (held.talk or radio) and not dead() then
    want[0] = true
    if radio then want[Voice.radio] = true end
    if held.talk and Voice.call ~= 0 then want[Voice.call] = true end
  end
  for channel in pairs(open) do
    if not want[channel] then SixM.SetVoiceTalking(false, channel) open[channel] = nil end
  end
  for channel in pairs(want) do
    if not open[channel] and SixM.SetVoiceTalking(true, channel) then open[channel] = true end
  end
end

local function key(name, down)
  held[name] = down or nil
  if down then
    pressed = GetGameTimer()
    -- The engine may have closed the microphone since: this press opens it again.
    open = {}
  end
  RefreshVoice()
  if not down then return end
  tellMicrophone(SixM.GetVoiceState())
  -- The engine only allows the microphone on the turn after the press: until it opens, ask again, for half a second.
  local press = pressed
  CreateThread(function()
    while held[name] and pressed == press and not next(open) and GetGameTimer() - press < 500 do
      Wait(0)
      if held[name] and pressed == press then RefreshVoice() end
    end
  end)
end

RegisterCommand('+zex_talk', function() key('talk', true) end, false)
RegisterCommand('-zex_talk', function() key('talk', false) end, false)

if Config.Radio.enabled then
  RegisterCommand('+zex_radio', function()
    if Voice.radio == 0 then return end
    key('radio', true)
    if held.radio then TriggerEvent('pma-voice:radioActive', true) end
  end, false)
  RegisterCommand('-zex_radio', function()
    if not held.radio then return end
    key('radio', false)
    TriggerEvent('pma-voice:radioActive', false)
  end, false)
end

-- The range: the server only hears its number, never metres.
function SetRange(i)
  if not Config.Ranges[i] or i == Voice.range then return false end
  Voice.range = i
  TriggerServerEvent('zex_proximity:range', i)
  LocalPlayer.state:set('proximity', { index = i, distance = Config.Ranges[i].distance, mode = Config.Ranges[i].name }, false)
  TriggerEvent('pma-voice:setTalkingMode', i)
  ShowRange()
  return true
end
RegisterCommand('zex_range', function() SetRange(Voice.range % #Config.Ranges + 1) end, false)

-- The keys of config.lua. The player can choose others: ZexM keeps them and uses them instead of these.
local KEYS = {
  talk = { command = '+zex_talk', text = 'key_talk', key = Config.TalkKey },
  radio = { command = '+zex_radio', text = 'key_radio', key = Config.Radio.key },
  range = { command = 'zex_range', text = 'key_range', key = Config.RangeKey },
  horn = Config.HornKey and { command = '+zex_horn', text = 'key_horn', key = Config.HornKey } or nil,
}
local bound = {}
-- Taken only when it is of use: the voice of the server is on, and for the radio, the player is in a channel.
-- An empty name gives the key back to the game. ZexM still knows it, so the player can choose it at any time.
function BindKeys()
  local on = SixM.GetVoiceState() ~= 'off'
  local horn = StartVehicleHorn and GetConvar('6m_voiture_script', '0') == '1'
  for name, k in pairs(KEYS) do
    local want = on and (name ~= 'radio' or Config.Radio.enabled and Voice.radio ~= 0) and (name ~= 'horn' or horn) or false
    if want ~= bound[name] and (want or name ~= 'horn' or bound[name]) then   -- the horn: not even shown while it cannot sound
      if bound[name] == nil and not want then RegisterKeyMapping(k.command, Text(k.text), 'keyboard', k.key) end
      bound[name] = want
      RegisterKeyMapping(k.command, Text(k.text), 'keyboard', want and k.key or '')
      -- vodka gives U a meaning of its own, half a trigger: hidden from the game, the horn never brakes.
      if name == 'horn' and SixM.SetKeyMappingHidden then SixM.SetKeyMappingHidden(k.command, want) end
    end
  end
end
AddEventHandler('sixm:voiceState', function() BindKeys() end)
if Config.HornKey then AddConvarChangeListener('6m_voiture_script', function() BindKeys() end) end
BindKeys()

-- /mute 12: no longer hear this player, and /mute 12 again. Kept on this PC, by the name of the player.
local KVP = 'muted'
local muted = json.decode(GetResourceKvpString(KVP) or '{}') or {}
local function nameOf(id)
  local p = GetPlayerFromServerId(id)
  return p and p ~= -1 and GetPlayerName(p) or nil
end
local function apply(id)
  local name = nameOf(id)
  if name and muted[name] then SixM.SetPlayerVoiceVolume(id, 0.0) end
end
function ToggleMute(id)
  id = math.tointeger(tonumber(id) or 0) or 0
  local name = id ~= GetPlayerServerId(PlayerId()) and nameOf(id)
  if not name then return Say(Text('mute_who'), 'error') end
  muted[name] = not muted[name] or nil
  SetResourceKvp(KVP, json.encode(next(muted) and muted or {}))
  if muted[name] then SixM.SetPlayerVoiceVolume(id, 0.0) else SixM.SetPlayerVoiceVolume(id, nil) end
  Say(Text(muted[name] and 'muted' or 'unmuted', name))
end
RegisterCommand('mute', function(_, args) ToggleMute(args[1]) end, false)

AddEventHandler('sixm:voiceTalking', function(id, on, channel)
  if id == GetPlayerServerId(PlayerId()) then
    Voice.talking = on and (channel == 0 and 'near' or channel == Voice.radio and 'radio' or 'phone') or false
    if not on then open = {} end
    ShowTalking()
  elseif on then
    apply(id)
  end
end)

-- One line in Settings > ZexM: each player makes the voices louder or softer. Kept on their PC. Only while the server has the voice.
local START = math.floor((tonumber(Config.Volume) or 1.0) * 100 + 0.5)
local offered = false
local function setVoices(percent) SixM.SetVoiceVolume((tonumber(percent) or START) / 100) end
local function offer()
  if offered or not SixM.AddSetting or SixM.GetVoiceState() == 'off' then return end
  offered = true
  setVoices(SixM.AddSetting('voice_volume', Text('volume'), { min = 0, max = 200, step = 5, default = START }))
end
setVoices(START)
offer()
AddEventHandler('sixm:voiceState', offer)
AddEventHandler('sixm:settingChanged', function(name, percent)
  if name == 'voice_volume' then setVoices(percent) end
end)

CreateThread(function()
  Wait(500)
  for _, p in ipairs(GetActivePlayers()) do apply(GetPlayerServerId(p)) end
  TriggerServerEvent('zex_proximity:ready')
  TriggerEvent('pma-voice:settingsCallback', { voiceModes = Config.Ranges, enableRadios = Config.Radio.enabled, enableCalls = Config.Phone.enabled })
end)
