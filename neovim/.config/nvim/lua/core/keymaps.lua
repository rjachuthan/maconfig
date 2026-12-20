local map = vim.keymap.set

map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

-- Replaced once noice loads by versions that scroll an open LSP hover first
-- (plugins/ui.lua); these cover the moment before that.
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up" })
map("n", "n", "nzzzv", { desc = "Next search result" })
map("n", "N", "Nzzzv", { desc = "Prev search result" })

-- Move to the window in a direction. In Rex, when no window is in that
-- direction, tell Rex to move to the next pane. Rex sends <C-hjkl> to Neovim
-- (see ~/.config/rex/init.lua, action "smart_nav"), so this gives the same
-- result as vim-tmux-navigator does in tmux.
local rex_dirs = { h = "left", j = "down", k = "up", l = "right" }
local function navigate(dir)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(dir)
    if vim.api.nvim_get_current_win() == win and vim.env.REX_BLOCK and vim.fn.executable("rex") == 1 then
      vim.system({ "rex", "focus", rex_dirs[dir] })
    end
  end
end

-- tmux: vim-tmux-navigator (plugins/tools.lua) sets these keys.
if vim.env.TMUX == nil then
  map({ "n", "t" }, "<C-h>", navigate("h"), { desc = "Window left" })
  -- Some terminal/multiplexer stacks (e.g. Warp inside herdr) deliver Ctrl-h as Ctrl+Backspace.
  map({ "n", "t" }, "<C-BS>", navigate("h"), { desc = "Window left" })
  map({ "n", "t" }, "<C-j>", navigate("j"), { desc = "Window down" })
  map({ "n", "t" }, "<C-k>", navigate("k"), { desc = "Window up" })
  map({ "n", "t" }, "<C-l>", navigate("l"), { desc = "Window right" })
else
  map("n", "<C-BS>", "<C-w>h", { desc = "Window left" })
end

map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Grow window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Shrink window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Shrink window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Grow window width" })

map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })

map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

map({ "i", "n" }, "<esc>", "<cmd>noh<cr><esc>", { desc = "Clear search highlight" })

map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Write file" })
map("n", "<leader>qc", "<cmd>q<cr>", { desc = "Quit window" })
map({ "n", "x" }, "<C-a>", "ggVG", { desc = "Select all" })

map("n", "[q", vim.cmd.cprev, { desc = "Prev quickfix" })
map("n", "]q", vim.cmd.cnext, { desc = "Next quickfix" })

---@param count number 1 = forward, -1 = backward
---@param severity string|nil "ERROR" / "WARN" / nil for any
local function diagnostic_goto(count, severity)
  return function()
    vim.diagnostic.jump({
      count = count,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end

map("n", "]d", diagnostic_goto(1), { desc = "Next diagnostic" })
map("n", "[d", diagnostic_goto(-1), { desc = "Prev diagnostic" })
map("n", "]e", diagnostic_goto(1, "ERROR"), { desc = "Next error" })
map("n", "[e", diagnostic_goto(-1, "ERROR"), { desc = "Prev error" })
map("n", "]w", diagnostic_goto(1, "WARN"), { desc = "Next warning" })
map("n", "[w", diagnostic_goto(-1, "WARN"), { desc = "Prev warning" })

map("t", "<esc><esc>", "<c-\\><c-n>", { desc = "Exit terminal mode" })
