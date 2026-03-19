return {
  "samsze0/websocket.nvim",
  dependencies = {
    "samsze0/utils.nvim",
  },
  lazy = false,
  config = function()
    local websocket = require("websocket")
    local duck = require("duck")
    websocket.setup()

    local WebsocketClient = require("websocket.client").WebsocketClient
    local Snacks = require("snacks")

    local client = WebsocketClient.new({
      connect_addr = "ws://localhost:3001",
      on_message = function(self, message)
        local ok, evento = pcall(vim.json.decode, message)

        if ok and evento.eventType == "play" and evento.payload.uuid == "85025e24-48ee-4757-b443-a4c8b35fec29" then
          for i = 1, 10 do
            duck.hatch("🐈")
          end
        end
      end,
      on_connect = function(self)
        Snacks.notify("Conectado ao Bot da Twitch")
      end,
      on_disconnect = function(self)
        Snacks.notify("Desconectado do Bot da Twitch")
      end,
      on_error = function(self)
        Snacks.notify("Erro")
      end,
    })

    client:try_connect()
  end,
}
