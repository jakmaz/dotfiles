-- Keep Rex's native Command shortcuts; add the familiar home-row shortcuts.
for index, key in ipairs({ "n", "e", "i", "o" }) do
  rex.bind("alt+" .. key, "client.tab.goto", { index = index })
end

rex.bind("alt+b", "client.tab.next")
rex.bind("alt+p", "client.tab.previous")
rex.bind("alt+r", "client.tab.rename")
rex.bind("alt+shift+r", "client.config.reload")

require("sessions")

rex.bind("alt+s", "session_picker")
rex.bind("alt+y", "open_yazi")
