-- The horn, on another key while the voice is on: the talk key has taken the one of the game (N). Only the driver, as long as the
-- key is held. The other players hear it like the horn of the game. Needs set 6m_voiture_script 1.
if not Config.Enabled then return end

local AGAIN = 29000   -- milliseconds: the engine stops a horn after 30 seconds
local LEAST = 150     -- milliseconds: pressed and let go within one image, it still sounds
local held, car, press = false, nil, 0

local function drives()
  local v = GetVehiclePedIsIn(PlayerPedId(), false)
  return v and v ~= 0 and GetPedInVehicleSeat(v, -1) == PlayerPedId() and not IsEntityDead(PlayerPedId()) and v or nil
end
local function quiet()
  if car and DoesEntityExist(car) then StartVehicleHorn(car, 0) end
  car = nil
end

RegisterCommand('+zex_horn', function()
  if held then return end
  held, press = true, press + 1
  local mine, began = press, GetGameTimer()
  CreateThread(function()
    local since = 0
    while press == mine and (held or GetGameTimer() - began < LEAST) do   -- pressed again at once: only the last one goes on
      local v = drives()
      if v ~= car then quiet() end
      if v and (v ~= car or GetGameTimer() - since > AGAIN) then
        car, since = v, GetGameTimer()
        StartVehicleHorn(v, 30000)
      end
      Wait(50)
    end
    if press == mine then quiet() end
  end)
end, false)
RegisterCommand('-zex_horn', function() held = false end, false)
AddEventHandler('onClientResourceStop', function(name) if name == GetCurrentResourceName() then held = false quiet() end end)
