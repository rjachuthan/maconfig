-- Rex configuration. Migrated from tmux, zellij, Herdr, Ghostty, kitty,
-- WezTerm, Alacritty and iTerm2.

---------------------------------------------------------------------------
-- tmux (~/.config/tmux/tmux.conf). Prefix ctrl+b.
---------------------------------------------------------------------------
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>r", "client.config.reload")
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("ctrl+b>alt+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/alt+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+b>alt+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/alt+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+b>alt+up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/alt+up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+b>alt+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/alt+down", "pane.resize", { amount = 5, direction = "down" })

---------------------------------------------------------------------------
-- zellij (~/.config/zellij/config.kdl). clear-defaults=true: only the
-- bindings of the file are migrated. ctrl+b stays the tmux prefix and
-- ctrl+h stays WezTerm's (user decisions), so the zellij modes "tmux" and
-- "move" have no entry key and are not made.
---------------------------------------------------------------------------
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

local function bind_in(modes, key, action, args)
  for _, m in ipairs(modes) do
    if m == "" then
      rex.bind(key, action, args)
    else
      rex.bind(m .. "/" .. key, action, args)
    end
  end
end

rex.mode("locked", { exclusive = true })
rex.mode("pane", { exclusive = true })
rex.mode("tab", { exclusive = true })
rex.mode("resize", { exclusive = true })
rex.mode("scroll", { exclusive = true })
rex.mode("session", { exclusive = true })

-- shared_except "locked": normal mode ("") and every other mode.
local not_locked = { "", "pane", "tab", "resize", "scroll", "session" }
bind_in(not_locked, "alt+left", "pane.focus", { direction = "left" })
bind_in(not_locked, "alt+down", "pane.focus", { direction = "down" })
bind_in(not_locked, "alt+up", "pane.focus", { direction = "up" })
bind_in(not_locked, "alt+right", "pane.focus", { direction = "right" })
bind_in(not_locked, "alt+h", "pane.focus", { direction = "left" })
bind_in(not_locked, "alt+j", "pane.focus", { direction = "down" })
bind_in(not_locked, "alt+k", "pane.focus", { direction = "up" })
bind_in(not_locked, "alt+l", "pane.focus", { direction = "right" })
bind_in(not_locked, "alt+i", "client.tab.move", { direction = "backward" })
bind_in(not_locked, "alt+o", "client.tab.move", { direction = "forward" })
bind_in(not_locked, "alt+n", "pane.split", { direction = "auto" })
bind_in(not_locked, "ctrl+g", "client.mode.enter", { name = "locked" })

-- Mode entry keys (shared_except "locked" "<mode>").
bind_in({ "", "pane", "tab", "resize", "scroll" }, "ctrl+o", "client.mode.enter", { name = "session" })
bind_in({ "", "pane", "tab", "resize", "session" }, "ctrl+s", "client.mode.enter", { name = "scroll" })
bind_in({ "", "pane", "resize", "scroll", "session" }, "ctrl+t", "client.mode.enter", { name = "tab" })
bind_in({ "", "tab", "resize", "scroll", "session" }, "ctrl+p", "client.mode.enter", { name = "pane" })
bind_in({ "", "pane", "tab", "scroll", "session" }, "ctrl+n", "client.mode.enter", { name = "resize" })

-- shared_except "normal" "locked" ...: enter and esc return to normal mode.
local modes = { "pane", "tab", "resize", "scroll", "session" }
bind_in(modes, "enter", "client.mode.exit_all")
bind_in(modes, "esc", "client.mode.exit_all")

-- locked
rex.bind("locked/ctrl+g", "client.mode.exit_all")

-- pane
rex.bind("pane/left", "pane.focus", { direction = "left" })
rex.bind("pane/down", "pane.focus", { direction = "down" })
rex.bind("pane/up", "pane.focus", { direction = "up" })
rex.bind("pane/right", "pane.focus", { direction = "right" })
rex.bind("pane/h", "pane.focus", { direction = "left" })
rex.bind("pane/j", "pane.focus", { direction = "down" })
rex.bind("pane/k", "pane.focus", { direction = "up" })
rex.bind("pane/l", "pane.focus", { direction = "right" })
rex.bind("pane/c", "then_normal", { action = "pane.rename" })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/p", "pane.focus_next")
rex.bind("pane/ctrl+p", "client.mode.exit_all")
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })

-- tab
rex.bind("tab/left", "client.tab.previous")
rex.bind("tab/down", "client.tab.next")
rex.bind("tab/up", "client.tab.previous")
rex.bind("tab/right", "client.tab.next")
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/l", "client.tab.next")
for i = 1, 9 do
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } })
end
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })
rex.bind("tab/ctrl+t", "client.mode.exit_all")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })

-- resize
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- scroll (shared_among "scroll" "search")
rex.bind("scroll/pagedown", "client.scroll.page_down")
rex.bind("scroll/pageup", "client.scroll.page_up")
rex.bind("scroll/left", "client.scroll.page_up")
rex.bind("scroll/down", "client.scroll.lines", { count = 1 })
rex.bind("scroll/up", "client.scroll.lines", { count = -1 })
rex.bind("scroll/right", "client.scroll.page_down")
rex.bind("scroll/ctrl+b", "client.scroll.page_up")
rex.bind("scroll/ctrl+c", "then_normal", { action = "client.scroll.bottom" })
rex.bind("scroll/d", "client.scroll.pages", { count = 0.5 })
rex.bind("scroll/ctrl+f", "client.scroll.page_down")
rex.bind("scroll/h", "client.scroll.page_up")
rex.bind("scroll/j", "client.scroll.lines", { count = 1 })
rex.bind("scroll/k", "client.scroll.lines", { count = -1 })
rex.bind("scroll/l", "client.scroll.page_down")
rex.bind("scroll/ctrl+s", "client.mode.exit_all")
rex.bind("scroll/u", "client.scroll.pages", { count = -0.5 })

-- session
rex.bind("session/ctrl+o", "client.mode.exit_all")

---------------------------------------------------------------------------
-- WezTerm (~/.config/wezterm/wezterm.lua)
---------------------------------------------------------------------------
rex.bind("ctrl+shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+shift+5", "pane.split", { direction = "right" })
-- ctrl+h/j/k/l: when Neovim runs in the pane, send the key to Neovim. Neovim
-- moves between its windows and runs "rex focus" at its edge. In all other
-- programs, move to the Rex pane in that direction.
local editors = { nvim = true, vim = true }
rex.action{
  name  = "smart_nav",
  title = "Move to Pane or Editor Window",
  args  = { direction = "string", key = "string" },
  run   = function(ctx, args)
    local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local fg = p and p.foreground
    if fg and (editors[fg.name] or editors[fg.argv0]) then
      rex.client.queue("pane.send_key", { key = args.key })
    else
      rex.client.queue("pane.focus", { direction = args.direction })
    end
  end,
}
rex.bind("ctrl+h", "smart_nav", { direction = "left", key = "ctrl+h" })
rex.bind("ctrl+j", "smart_nav", { direction = "down", key = "ctrl+j" })
rex.bind("ctrl+k", "smart_nav", { direction = "up", key = "ctrl+k" })
rex.bind("ctrl+l", "smart_nav", { direction = "right", key = "ctrl+l" })

---------------------------------------------------------------------------
-- Alacritty (~/.config/alacritty/alacritty.toml)
---------------------------------------------------------------------------
rex.bind("cmd+n", "client.window.new")
