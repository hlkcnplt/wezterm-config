require('events.status').setup()
require('events.tabs').setup()
require('events.bell').setup()
require('events.gui-startup').setup()

return require('config')
   :init()
   :append(require('config.appearance'))
   :append(require('config.bindings'))
   :append(require('config.fonts'))
   :append(require('config.general'))
   :append(require('config.launch')).options
