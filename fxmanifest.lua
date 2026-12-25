-- zex_proximity: talk to the players around you. Whisper, talk or shout; radio and phone for your other scripts.
-- It needs nothing else: not zexframework, not another ZEX script.
fx_version 'cerulean'
game 'gta6'
lua54 'yes'

name 'zex_proximity'
description 'Voice chat with the players around you, radio and phone'
version '1.0.7'

-- The scripts written for pma-voice find their functions here.
provide 'pma-voice'

shared_scripts { 'config.lua', 'texts.lua' }
client_scripts { 'client/voice.lua', 'client/horn.lua', 'client/minimap.lua', 'client/screen.lua', 'client/calls.lua' }
server_scripts { 'server/ranges.lua', 'server/channels.lua' }

ui_page 'page/index.html'
files { 'page/index.html', 'page/pose.css', 'page/pose.js', 'page/fonts/*' }
