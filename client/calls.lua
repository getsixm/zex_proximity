-- The radio and the phone: the server puts the player in a channel (server/channels.lua). The names are those of pma-voice.
if not Config.Enabled then return end

local number = { radio = 0, call = 0 }   -- the numbers your scripts know; Voice.radio and Voice.call: those of the engine
local volume = { radio = Config.Radio.volume, call = Config.Phone.volume }

RegisterNetEvent('zex_proximity:channel', function(kind, n, engine)
  if kind ~= 'radio' and kind ~= 'call' then return end
  if kind == 'radio' and Voice.radio ~= engine then ExecuteCommand('-zex_radio') end
  number[kind], Voice[kind] = n, engine
  if engine ~= 0 then ZexM.SetVoiceChannelVolume(engine, volume[kind]) end
  LocalPlayer.state:set(kind .. 'Channel', n, false)
  BindKeys()
  RefreshVoice()
end)

local function ask(kind) return function(n) TriggerServerEvent('zex_proximity:join', kind, tonumber(n) or 0) end end
local function leave(kind) return function() TriggerServerEvent('zex_proximity:join', kind, 0) end end
exports('setRadioChannel', ask('radio'))
exports('addPlayerToRadio', ask('radio'))
exports('removePlayerFromRadio', leave('radio'))
exports('setCallChannel', ask('call'))
exports('addPlayerToCall', ask('call'))
exports('removePlayerFromCall', leave('call'))

-- 0 to 100, like pma-voice.
local function setVolume(kind)
  return function(v)
    v = tonumber(v)
    if not v then return end
    volume[kind] = math.max(0.0, math.min(2.0, v / 100))
    if Voice[kind] ~= 0 then ZexM.SetVoiceChannelVolume(Voice[kind], volume[kind]) end
  end
end
exports('setRadioVolume', setVolume('radio'))
exports('setCallVolume', setVolume('call'))
exports('getRadioVolume', function() return math.floor(volume.radio * 100 + 0.5) end)
exports('getCallVolume', function() return math.floor(volume.call * 100 + 0.5) end)

exports('setVoiceProperty', function(name, value)
  if name == 'radioEnabled' then
    Config.Radio.enabled = value == true or value == 'true'
    BindKeys()
    RefreshVoice()
  end   -- 'micClicks': there is no click here
end)
exports('toggleMutePlayer', function(id) ToggleMute(id) end)

if Config.Radio.enabled and Config.Radio.command then
  RegisterCommand(Config.Radio.command, function(_, args)
    local n = tonumber(args[1])
    if n or number.radio ~= 0 then TriggerServerEvent('zex_proximity:join', 'radio', n or 0) else Say(Text('radio_how', Config.Radio.command)) end
  end, false)
end
RegisterNetEvent('zex_proximity:radioAnswer', function(n, ok)
  if not ok then Say(Text('radio_no', n), 'error') elseif n == 0 then Say(Text('radio_off')) else Say(Text('radio_on', n)) end
end)
