-- One session per project. Cmd+K opens Rex's built-in session picker.
rex.bind("cmd+n", "session.new")
rex.bind("cmd+shift+r", "session.rename")

-- Keep tmux's Ctrl+B prefix. Fish handles unprefixed navigation at the prompt.
local function bind(key, action, args)
    rex.bind("ctrl+b>" .. key, action, args or {})
end

bind("v", "pane.split", { direction = "right" })
bind("s", "pane.split", { direction = "down" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    bind(key, "pane.focus", { direction = direction })
    -- Rex moves the divider by a percentage of the split.
    bind("shift+" .. key, "pane.resize", { direction = direction, amount = 15 })
end

bind("c", "client.tab.new")
bind(",", "client.tab.rename")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
for index = 1, 9 do
    bind(tostring(index), "client.tab.goto", { index = index })
end

bind("z", "pane.zoom")
bind("x", "pane.close")
bind("shift+x", "session.close")
bind("[", "pane.copy_mode.enter")
bind("shift+p", "pane.paste")
bind("]", "pane.paste")
bind("a", "client.host.add")
bind("r", "client.config.reload")
