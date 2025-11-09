fx_version 'adamant'
lua54 'yes'
game 'gta5'

shared_scripts {
  '@es_extended/imports.lua',
  '@ox_lib/init.lua',
  'config.lua'
}

server_scripts {
  'server/*.lua',
  'config.lua'
}

client_scripts {
  'client/*.lua',
  'config.lua'
}

dependencies {
  'es_extended',
  'ox_lib',
  'ox_inventory',
  'ox_target'
}
