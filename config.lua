-- Two switches: set 6m_voix 1 in config.cfg opens the voice of the server, and this resource uses it.
Config = {}

Config.Enabled = true
Config.Language = nil          -- without zexframework only (with it: its Config.Language). nil: the language of each player. Or 'en', 'fr'… (the names in texts.lua)

-- The keys at the start. Each player can choose their own, kept on their PC.
-- With 6m_voix 0, the game keeps them all.
Config.TalkKey = 'N'           -- hold it to talk
Config.RangeKey = 'P'          -- whisper, talk, shout, whisper…
Config.HornKey = 'U'           -- the horn while the voice is on: the game has it on N. H: the lights of the car. nil: no horn key

-- How far the voice carries, in metres. config.cfg has the last word: 6m_voix_portee_max.
Config.Ranges = {
  { name = 'whisper', distance = 3.0 },
  { name = 'normal',  distance = 8.0 },
  { name = 'shout',   distance = 15.0 },
}
Config.StartRange = 2          -- the one when a player arrives: its number in the list above

Config.DeadCanTalk = false
Config.Volume = 1.0            -- the volume at the start, 0.0 to 2.0; each player changes theirs in Settings > ZexM

-- The radio: your scripts put the players in a channel, or they type the command. The people around hear them too.
-- The key is only taken while the player is in a radio channel.
Config.Radio = { enabled = true, key = 'B', volume = 0.6, command = 'radio' }   -- command = nil: only your scripts

-- The phone: your phone script opens and closes the calls. The talk key is used, no other key.
Config.Phone = { enabled = true, volume = 0.8 }

-- The microphone on the screen. show: 'talking', 'always' or 'never'.
-- With zex_hud, it is its own microphone, next to the minimap. Without it, the same one: 'minimap' or 'bottom-center'.
Config.Indicator = { show = 'talking', position = 'minimap' }
