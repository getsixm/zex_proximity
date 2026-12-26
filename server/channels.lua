-- The radio and the calls. A channel of yours (a number, 100.5 too) gets one of the 65,535 channels of ZexM while someone is in it.
if not Active then return end

local KINDS = {
  radio = { on = Config.Radio.enabled, effect = 'radio' },
  call = { on = Config.Phone.enabled, effect = 'phone' },
}
local rooms = { radio = {}, call = {} }    -- [number] = { engine = 12, members = { [player] = true } }
local where = { radio = {}, call = {} }    -- [player] = number
local used, last = {}, 0
local checks = {}                          -- [radio channel] = function(player) that says who may enter

local function free()
  for _ = 1, 65535 do
    last = last % 65535 + 1
    if not used[last] then used[last] = true return last end
  end
end

-- 0: leaves. Returns false when it is refused.
local function put(src, kind, n)
  local k = KINDS[kind]
  src = tonumber(src)
  if not src or not GetPlayerName(src) or n < 0 or n ~= n or n == math.huge then return false end
  if n ~= 0 and not k.on then return false end
  local before = where[kind][src] or 0
  if before == n then return true end
  local old = rooms[kind][before]
  if old then
    SixM.SetPlayerVoiceChannel(src, old.engine, nil)
    old.members[src] = nil
    if not next(old.members) then
      SixM.SetVoiceChannelEffect(old.engine, 'none')
      used[old.engine], rooms[kind][before] = nil, nil
    end
  end
  where[kind][src] = nil
  local engine = 0
  if n ~= 0 then
    local room = rooms[kind][n]
    if not room then
      room = { engine = free(), members = {} }
      if not room.engine then return false end
      rooms[kind][n] = room
      SixM.SetVoiceChannelEffect(room.engine, k.effect)
    end
    engine = room.engine
    -- Too early, before playerJoining: the engine does not know the voice of this player yet. The script reads false and asks again.
    if not SixM.SetPlayerVoiceChannel(src, engine, 'both') then
      if not next(room.members) then
        SixM.SetVoiceChannelEffect(engine, 'none')
        used[engine], rooms[kind][n] = nil, nil
      end
      SetState(src, kind .. 'Channel', 0)
      TriggerClientEvent('zex_proximity:channel', src, kind, 0, 0)
      return false
    end
    room.members[src], where[kind][src] = true, n
  end
  SetState(src, kind .. 'Channel', n)
  TriggerClientEvent('zex_proximity:channel', src, kind, n, engine)
  return true
end

local function allowed(src, n)
  local check = checks[n]
  if not check then return true end
  local ok, yes = pcall(check, src)
  if not ok then print(('^1zex_proximity: the check of the radio channel %s made an error, nobody enters: %s^7'):format(n, yes)) end
  return ok and yes and true or false
end

-- A call belongs to two people. Opened by your server scripts, no player enters it alone; opened by players, it holds two.
local function callOpen(src, n)
  local room = rooms.call[n]
  if n == 0 or not room or room.members[src] then return true end
  local count = 0
  for _ in pairs(room.members) do count = count + 1 end
  return not room.server and count < 2
end

-- A player asks. A protected radio channel answers through its check.
RegisterNetEvent('zex_proximity:join', function(kind, n)
  local src = source
  if (kind ~= 'radio' and kind ~= 'call') or type(n) ~= 'number' then return end
  local may = kind == 'call' and callOpen(src, n) or kind == 'radio' and (n == 0 or allowed(src, n))
  local ok = may and put(src, kind, n)
  if kind == 'radio' then TriggerClientEvent('zex_proximity:radioAnswer', src, n, ok and true or false) end
end, { debit = 10 })

-- For your scripts, with the names of pma-voice.
exports('setPlayerRadio', function(src, n) return put(src, 'radio', tonumber(n) or 0) end)
exports('setPlayerCall', function(src, n)
  n = tonumber(n) or 0
  -- Your server scripts open this call: a player who was already waiting in it, alone, would hear everything.
  local room = rooms.call[n]
  if room and not room.server then
    local others = {}
    for id in pairs(room.members) do if id ~= tonumber(src) then others[#others + 1] = id end end
    for _, id in ipairs(others) do put(id, 'call', 0) end
  end
  local ok = put(src, 'call', n)
  if ok and rooms.call[n] then rooms.call[n].server = true end
  return ok
end)
exports('addChannelCheck', function(n, f)
  n = tonumber(n)
  if not n or type(f) ~= 'function' and type(f) ~= 'table' then return false end
  checks[n] = f
  return true
end)
exports('removeChannelCheck', function(n) checks[tonumber(n) or 0] = nil end)
-- { [player] = true }
exports('getPlayersInRadioChannel', function(n)
  local out, room = {}, rooms.radio[tonumber(n) or 0]
  for id in pairs(room and room.members or {}) do out[id] = true end
  return out
end)

AddEventHandler('playerDropped', function()
  local src = tonumber(source)
  for kind in pairs(KINDS) do
    local n = where[kind][src]
    local room = n and rooms[kind][n]
    if room then
      room.members[src] = nil
      if not next(room.members) then
        SixM.SetVoiceChannelEffect(room.engine, 'none')
        used[room.engine], rooms[kind][n] = nil, nil
      end
    end
    where[kind][src] = nil
  end
end)
