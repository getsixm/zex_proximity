# zex_proximity

Talk to the players around you: whisper, talk or shout. The voice fades with the distance and comes from the side of the player who talks. The radio and the phone are ready for your other scripts. It needs no other resource, not even zexframework.

A resource for [ZexM](https://getzexm.com) servers. Version `1.0.8`, the one that comes with ZexM 0.4.6. It is public and you can modify it: see [the license](#license). What changed: [CHANGELOG](CHANGELOG.md).

> [!WARNING]
> The ZEX resources are still in beta. Names and settings can change between two versions.

| | |
|---|---|
| Needs | a ZexM server |
| Works better with | [`zex_hud`](https://github.com/getsixm/zex_hud) |
| Documentation | [getzexm.com/docs/scripting/voice](https://getzexm.com/docs/scripting/voice/) |

## Install

A server created with the ZexM launcher already has this resource. To add it to another server, or to take this version:

1. Stop the server. If it already has a folder `zex_proximity`, keep a copy: your changes would be lost.
2. Put this repository in the `resources` folder of the server. The folder must be named exactly `zex_proximity`: in the ZIP of GitHub, it is `zex_proximity-main`, rename it.
3. In `config.cfg` and `server.cfg`:

```cfg
# config.cfg
set 6m_voix 1

# server.cfg
ensure zex_proximity
```

4. Start the server.

## How it works

Without `set 6m_voix 1`, the voice is off for the whole server, and the console says so.

## For the players

| | |
|---|---|
| Hold **N** | talk |
| **P** | whisper (3 m), normal (8 m), shout (15 m) |
| Hold **B** | talk on the radio, once in a channel. The people around hear it too |
| `/radio 12` | enter channel 12. `/radio 0`: leave it |
| `/mute 5` | no longer hear player 5, and `/mute 5` to hear them again. Kept on their PC |

Each player can choose their own keys, kept on their PC. In the F8 console, `bind` lists them, `bind zex_talk F3` changes one, `bind zex_talk default` goes back to the key of the server. The commands are `zex_talk`, `zex_radio`, `zex_range` and `zex_horn`.

While the voice is on, **N** talks and no longer sounds the horn on the keyboard. The horn is then on **U** (`Config.HornKey`), for the driver, as long as it is held, and the game no longer sees that key: write `set 6m_voiture_script 1` in `config.cfg`. **H** stays the lights of the car. Nothing changes on a controller. The radio key is only taken while the player is in a channel. With `6m_voix 0`, no key is taken.

The microphone is only open while a key is held. It closes by itself when the player opens the pause menu, the chat, the console or a page, leaves the window, dies, or loses the server, and they press again to talk. No script can open it alone. Nothing is recorded, on their PC or on the server.

A headset is better than speakers: with speakers, the others hear themselves back.

## The microphone does not work

The player reads why, once: Windows blocks it (Settings > Privacy > Microphone, desktop apps), there is none, or it sends no sound. They still hear the others. The microphone used is the default one of Windows.

## In your scripts

```lua
-- Server: a radio item, a phone call
exports.zex_proximity:setPlayerRadio(source, 12)     -- 0: leaves. 100.5 works too
exports.zex_proximity:setPlayerCall(source, callId)  -- the same number for both players, 0 to hang up

-- Server: a channel kept for some players. It returns true or false
exports.zex_proximity:addChannelCheck(1, function(source) return isPolice(source) end)
```

The scripts made for `pma-voice` work with `exports['pma-voice']`, nothing to change:

| | |
|---|---|
| Client | `setRadioChannel` `addPlayerToRadio` `removePlayerFromRadio` `setCallChannel` `addPlayerToCall` `removePlayerFromCall` `setRadioVolume` `setCallVolume` (0 to 100) `setVoiceProperty` (`radioEnabled`) `toggleMutePlayer` |
| Server | `setPlayerRadio` `setPlayerCall` `addChannelCheck` `removeChannelCheck` `getPlayersInRadioChannel` |
| Events (client) | `pma-voice:radioActive` `pma-voice:setTalkingMode` `pma-voice:settingsCallback` |
| States | `Player(id).state.radioChannel`, `callChannel`, `proximity`. Other players read them only with `set 6m_etats_partages 1` |

With `pma-voice` itself on the server, zex_proximity says so and stops: only one voice script at a time.

`setRadioChannel` and `setCallChannel` are called by the client. Keep the radio channels that matter with `addChannelCheck`, on the server. `setPlayerRadio` and `setPlayerCall` return `false` when it was refused, for example before `playerJoining`. A call opened by the server with `setPlayerCall` is closed to everyone else; a call opened by players holds two people.

## On the screen

With `zex_hud`, its microphone next to the minimap. Without it, the same one is drawn here: a microphone, a radio or a phone, pink while the player talks, and one to three bars for the range. `Config.Indicator.show`: `'talking'`, `'always'` or `'never'`.

For your own HUD:

```lua
local v = exports.zex_proximity:GetVoice()
-- v.range (1 to 3), v.name, v.distance, v.talking, v.on ('near', 'radio', 'phone' or nil), v.radio, v.call, v.state
```

`SetRange(n)` changes the range from a script; `getRadioVolume()` and `getCallVolume()` read the volumes. All three are in the client.

## Settings

`config.lua`: the keys, the three distances, the volumes, the radio, the phone, the language. The words are in `texts.lua`, in 24 languages.

`config.cfg` has the last word on the distance: `set 6m_voix_portee_max 50`, in metres.

| `config.lua` | |
|---|---|
| `Enabled` | `false`: this resource does nothing |
| `Language` | without zexframework only (with it: its own, `Config.Language`). One language for all; `nil`: the one of each player |
| `TalkKey`, `RangeKey` | the keys at the start |
| `Ranges`, `StartRange` | the distances, and the one when a player arrives |
| `DeadCanTalk` | |
| `Volume` | the volume at the start; each player changes theirs in Settings > ZexM |
| `Radio`, `Phone` | `enabled`, `volume`; for the radio, its key and its command |
| `Indicator` | the microphone on the screen, see above |

## Your own voice script instead

Remove the line `ensure zex_proximity`: nothing else needs it. To show the microphone of `zex_hud`, send `zex_hud:onVoice` in the client, as in its README. For the scripts that call `exports['pma-voice']`, write `provide 'pma-voice'` in yours.

## Report a problem

Open an issue with the version of ZexM, what you did and what the console says. Issues are public: never paste your `server.cfg`, a password, an IP address or the license of a player.

## License

Public and modifiable: you may use this resource and change it for your own servers. You may not redistribute or sell it, even modified. The files that your server sends to the players who join it do not count as redistribution. The whole text: [LICENSE](LICENSE). The fonts have their own license, next to them.

The framework, `zexframework` and `zex_sql`, is under another license, MIT: [github.com/getsixm/zex](https://github.com/getsixm/zex).

ZexM is not affiliated with Rockstar Games or Take-Two Interactive.
