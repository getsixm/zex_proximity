-- How far each player is heard. Only the server decides: the game of a player says "the second range", never metres.
Active = Config.Enabled

-- Only one voice script at a time. zex_proximity answers to the name pma-voice too (provide), and ZexM announces a start
-- under both names: only a resource that is really there with this name counts.
local function another(name)
  if name ~= 'pma-voice' and name ~= 'mumble-voip' then return false end
  for i = 0, GetNumResources() - 1 do
    if GetResourceByFindIndex(i) == name then return true end
  end
  return false
end
for _, name in ipairs({ 'pma-voice', 'mumble-voip' }) do
  if another(name) and (GetResourceState(name) == 'started' or GetResourceState(name) == 'starting') then
    Active = false
    print(('^3zex_proximity: %s is running too. Only one voice script at a time: zex_proximity stops. Remove one of the two from server.cfg.^7'):format(name))
    SetTimeout(500, function() StopResource(GetCurrentResourceName()) end)
    break
  end
end
AddEventHandler('onResourceStart', function(name)
  if Active and another(name) then
    print(('^3zex_proximity: %s has just started. Only one voice script at a time: zex_proximity stops.^7'):format(name))
    Active = false
    SetTimeout(100, function() StopResource(GetCurrentResourceName()) end)
  end
end)

if Active then
  local ok = ZexM.SetVoiceEnabled(true)
  if not ok then print('^3zex_proximity: the voice is off on this server. Write "set 6m_voix 1" in config.cfg to open it.^7')
  elseif Config.HornKey and GetConvar('6m_voiture_script', '0') ~= '1' then
    print('^3zex_proximity: N talks, so the horn has no key on the keyboard. Write "set 6m_voiture_script 1" in config.cfg: it goes to the key of Config.HornKey.^7')
  end
end

-- Player(id).state: always readable by the scripts of the server. The other players get it too when config.cfg says set 6m_etats_partages 1.
function SetState(src, name, value)
  Player(src).state:set(name, value, GetConvarInt('6m_etats_partages', 0) > 0)
end

local function give(src, i)
  local r = Config.Ranges[i]
  if not Active or not r then return end
  ZexM.SetPlayerVoiceRange(src, r.distance)
  SetState(src, 'proximity', { index = i, distance = r.distance, mode = r.name })
end

local start = math.max(1, math.min(#Config.Ranges, Config.StartRange))
RegisterNetEvent('zex_proximity:ready', function() give(source, start) end, { debit = 2 })
RegisterNetEvent('zex_proximity:range', function(i)
  if math.type(i) == 'integer' then give(source, i) end
end, { debit = 10 })   -- debit: at most this many per second and per player, kept by ZexM
AddEventHandler('playerJoining', function() give(source, start) end)
for _, id in ipairs(GetPlayers()) do give(tonumber(id), start) end
