local icons = require("core.icons")
local platform = require("core.platform")

--- Strip the background from every highlight group whose name matches one of
--- `patterns`, so the terminal (and its blur) shows through. Runs after the
--- colorscheme so plugins that derive their own groups at load time are caught
--- too.
---@param patterns string[]
local function clear_backgrounds(patterns)
  for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
    for _, pattern in ipairs(patterns) do
      if name:match(pattern) and (def.bg ~= nil or def.ctermbg ~= nil) then
        def.bg, def.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, name, def)
        break
      end
    end
  end
end

--- Render plain text as a slimline component: the same padding slimline's own
--- `fg` style components use, highlighted like the primary part of `follow` so
--- custom components pick up the style recipe for free. Empty text renders
--- nothing so slimline drops the component entirely.
---@param text string
---@param follow string? name of a slimline component to borrow the highlight from
---@return string
local function slimline_text(text, follow)
  if text == nil or text == "" then
    return ""
  end
  local hls = require("slimline").highlights.hls
  local hl = hls.base
  local component = follow and hls.components[follow]
  if component and component.primary and component.primary.text then
    hl = component.primary.text
  end
  return string.format("%%#%s# %s ", hl, text)
end

--- Branch of the repo containing the cwd, read straight from `HEAD`. Slimline's
--- own `git` component takes the branch from gitsigns' buffer-local status, so it
--- goes blank whenever the current buffer is not a file (dashboard, empty
--- buffer, explorer...). Handles worktrees/submodules, where `.git` is a file.
---@return string
local function cwd_branch()
  -- `vim.fs.find` throws (EPERM) when an ancestor dir is unreadable, e.g. a
  -- macOS privacy-protected folder the terminal has no access to.
  local ok, found = pcall(vim.fs.find, ".git", { upward = true, path = vim.uv.cwd() })
  local git = ok and found[1]
  if not git then
    return ""
  end
  local stat = vim.uv.fs_stat(git)
  if not stat then
    return ""
  end
  if stat.type == "file" then
    local pointer = (vim.fn.readfile(git)[1] or ""):match("^gitdir:%s*(.+)$")
    if not pointer then
      return ""
    end
    git = vim.fs.normalize(vim.fn.fnamemodify(pointer, ":p"))
  end
  local head = vim.fn.readfile(git .. "/HEAD")[1] or ""
  return head:match("^ref: refs/heads/(.+)$") or head:sub(1, 7)
end

return {
  {
    "oskarnurm/koda.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("koda").setup({ transparent = true })

      local group = vim.api.nvim_create_augroup("koda_transparent", { clear = true })
      local function untint()
        clear_backgrounds({ "^BufferLine", "^Noice", "^TabLine", "^MsgArea", "^StatusLine" })
      end
      vim.api.nvim_create_autocmd("ColorScheme", { group = group, pattern = "koda-moss", callback = untint })
      vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", callback = untint })

      vim.cmd.colorscheme("koda-moss")
    end,
  },

  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    keys = {
      {
        "<leader><space>",
        function()
          Snacks.picker.files()
        end,
        desc = "Find files",
      },
      {
        "<leader>,",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>/",
        function()
          Snacks.picker.grep()
        end,
        desc = "Grep (project)",
      },
      {
        "<leader>:",
        function()
          Snacks.picker.command_history()
        end,
        desc = "Command history",
      },
      {
        "<leader>e",
        function()
          Snacks.explorer()
        end,
        desc = "Explorer (toggle)",
      },
      {
        "<leader>.",
        function()
          Snacks.scratch()
        end,
        desc = "Toggle scratch buffer",
      },
      {
        "<leader>S",
        function()
          Snacks.scratch.select()
        end,
        desc = "Select scratch buffer",
      },

      {
        "<leader>ff",
        function()
          Snacks.picker.files()
        end,
        desc = "Find files",
      },
      {
        "<leader>fr",
        function()
          Snacks.picker.recent()
        end,
        desc = "Recent files",
      },
      {
        "<leader>fc",
        function()
          Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
        end,
        desc = "Find config file",
      },
      {
        "<leader>fb",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Find buffer",
      },
      {
        "<leader>fp",
        function()
          Snacks.picker.projects()
        end,
        desc = "Find project",
      },

      {
        "<leader>sg",
        function()
          Snacks.picker.grep()
        end,
        desc = "Grep (project)",
      },
      {
        "<leader>sb",
        function()
          Snacks.picker.lines()
        end,
        desc = "Buffer lines",
      },
      {
        "<leader>sh",
        function()
          Snacks.picker.help()
        end,
        desc = "Help pages",
      },
      {
        "<leader>sk",
        function()
          Snacks.picker.keymaps()
        end,
        desc = "Keymaps",
      },
      {
        "<leader>sd",
        function()
          Snacks.picker.diagnostics()
        end,
        desc = "Diagnostics",
      },
      {
        "<leader>sm",
        function()
          Snacks.picker.marks()
        end,
        desc = "Marks",
      },
      {
        "<leader>sj",
        function()
          Snacks.picker.jumps()
        end,
        desc = "Jumps",
      },
      {
        "<leader>sR",
        function()
          Snacks.picker.resume()
        end,
        desc = "Resume last picker",
      },
      {
        "<leader>su",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo history",
      },
      {
        "<leader>sc",
        function()
          Snacks.picker.commands()
        end,
        desc = "Commands",
      },
      {
        "<leader>sC",
        function()
          Snacks.picker.colorschemes()
        end,
        desc = "Colorschemes",
      },
      {
        "<leader>sH",
        function()
          Snacks.picker.highlights()
        end,
        desc = "Highlight groups",
      },
      {
        "<leader>si",
        function()
          Snacks.picker.icons()
        end,
        desc = "Icons",
      },
      {
        "<leader>sM",
        function()
          Snacks.picker.man()
        end,
        desc = "Man pages",
      },

      {
        "<leader>un",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notification history",
      },

      {
        "<C-p>",
        function()
          Snacks.picker.files()
        end,
        desc = "Find files (VS Code)",
      },
      {
        "<C-S-p>",
        function()
          Snacks.picker.commands()
        end,
        desc = "Command palette (VS Code)",
      },
      {
        "<C-S-f>",
        function()
          Snacks.picker.grep()
        end,
        desc = "Find in files (VS Code)",
      },

      {
        "<leader>uf",
        function()
          Snacks.toggle({
            name = "Autoformat",
            get = function()
              return vim.g.autoformat
            end,
            set = function(state)
              vim.g.autoformat = state
            end,
          }):toggle()
        end,
        desc = "Toggle autoformat",
      },
      {
        "<leader>uF",
        function()
          Snacks.toggle({
            name = "Autoformat (buffer)",
            get = function()
              return vim.b.autoformat
            end,
            set = function(state)
              vim.b.autoformat = state
            end,
          }):toggle()
        end,
        desc = "Toggle autoformat (buffer)",
      },
      {
        "<leader>us",
        function()
          Snacks.toggle.option("spell", { name = "Spelling" }):toggle()
        end,
        desc = "Toggle spelling",
      },
      {
        "<leader>uw",
        function()
          Snacks.toggle.option("wrap", { name = "Wrap" }):toggle()
        end,
        desc = "Toggle wrap",
      },
      {
        "<leader>uL",
        function()
          Snacks.toggle.option("relativenumber", { name = "Relative number" }):toggle()
        end,
        desc = "Toggle relative number",
      },
      {
        "<leader>ud",
        function()
          Snacks.toggle.diagnostics():toggle()
        end,
        desc = "Toggle diagnostics",
      },
      {
        "<leader>ul",
        function()
          Snacks.toggle.option("number", { name = "Number" }):toggle()
        end,
        desc = "Toggle line number",
      },
      {
        "<leader>uc",
        function()
          Snacks.toggle.option("conceallevel", { off = 0, on = 2 }):toggle()
        end,
        desc = "Toggle conceal",
      },
      {
        "<leader>uT",
        function()
          Snacks.toggle.treesitter():toggle()
        end,
        desc = "Toggle treesitter highlight",
      },
      {
        "<leader>ub",
        function()
          Snacks.toggle.option("background", { off = "light", on = "dark" }):toggle()
        end,
        desc = "Toggle background",
      },
      {
        "<leader>ug",
        function()
          Snacks.toggle.indent():toggle()
        end,
        desc = "Toggle indent guides",
      },
      {
        "<leader>uh",
        function()
          Snacks.toggle.inlay_hints():toggle()
        end,
        desc = "Toggle inlay hints",
      },
      {
        "<leader>uD",
        function()
          Snacks.toggle.dim():toggle()
        end,
        desc = "Toggle dim (focus)",
      },
    },
    opts = {
      image = {
        enabled = not platform.is_win,
        resolve = function(path, src)
          local ok, api = pcall(require, "obsidian.api")
          if ok and api then
            local is_note_ok, is_note = pcall(api.path_is_note, path)
            if is_note_ok and is_note then
              local resolved_ok, resolved = pcall(api.resolve_attachment_path, src)
              if resolved_ok then
                return resolved
              end
            end
          end
          return nil
        end,
        doc = {
          enabled = true,
          inline = true,
          max_height_window_percentage = 50,
        },
      },

      picker = {
        enabled = true,
        sources = {
          -- Show dotfiles and git-ignored files in the sidebar explorer.
          explorer = { hidden = true, ignored = true },
        },
      },
      explorer = { enabled = true },

      statuscolumn = { enabled = true },

      notifier = { enabled = true },
      indent = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = true },
      words = { enabled = true },
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      input = { enabled = true },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer-local keymaps",
      },
    },
    config = function(_, opts)
      require("which-key").setup(opts)
      require("keymap-tree").setup()
    end,
  },

  {
    "sschleemilch/slimline.nvim",
    event = "VeryLazy",
    opts = {
      -- "pure" recipe: no backgrounds, bold primaries, semantic highlights.
      style = "fg",
      bold = true,
      components = {
        left = {
          "mode",
          "path",
          "git",
          -- Keep the branch visible when no file buffer feeds slimline's `git`.
          function()
            local status = vim.b.gitsigns_status_dict
            if status and status.head and status.head ~= "" then
              return ""
            end
            local branch = cwd_branch()
            if branch == "" then
              return ""
            end
            return slimline_text(icons.git.branch .. " " .. branch, "git")
          end,
        },
        center = {},
        right = {
          -- Ahead/behind counts against the upstream branch, on top of
          -- slimline's own `git` component.
          function()
            return slimline_text(require("util.git_sync").status(), "git")
          end,
          -- Active Python virtualenv.
          function()
            local venv = require("util.venv")
            if not venv.enabled() then
              return ""
            end
            return slimline_text("\u{e73c} " .. venv.name(), "filetype_lsp")
          end,
          "diagnostics",
          "filetype_lsp",
          "progress",
        },
      },
      configs = {
        path = {
          hl = { primary = "Label" },
        },
        git = {
          hl = { primary = "Function" },
          icons = {
            branch = icons.git.branch,
            added = icons.git.added,
            modified = icons.git.modified,
            removed = icons.git.removed,
          },
        },
        diagnostics = {
          icons = {
            ERROR = icons.diagnostics.Error,
            WARN = icons.diagnostics.Warn,
            INFO = icons.diagnostics.Info,
            HINT = icons.diagnostics.Hint,
          },
        },
        filetype_lsp = {
          hl = { primary = "String" },
        },
      },
    },
  },

  {
    -- Show breadcrumbs in the winbar (symbols from LSP, treesitter and the
    -- file path). You can click each part to open a menu.
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      {
        "<leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick symbol in winbar",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Start of current context",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Select next context",
      },
    },
    opts = {},
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin buffer" },
      { "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<cr>", desc = "Delete non-pinned buffers" },
      { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Delete buffers to the right" },
      { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Delete buffers to the left" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Delete other buffers" },
      { "<leader>bd", "<cmd>bdelete<cr>", desc = "Delete buffer" },
    },
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        always_show_bufferline = true,
        offsets = {
          {
            filetype = "snacks_layout_box",
            text = "\u{f07c} Explorer",
            highlight = "Directory",
            text_align = "left",
            separator = true,
          },
        },
      },
    },
  },

  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    -- <C-b> is herdr's prefix and never reaches nvim, so the usual <C-f>/<C-b>
    -- pair can't be used here. <C-d>/<C-u> scroll an open hover/signature
    -- float when there is one, and are the normal centred half-page scroll
    -- otherwise (same as core/keymaps.lua, which covers the moment before
    -- noice loads).
    keys = {
      {
        "<c-d>",
        function()
          if not require("noice.lsp").scroll(4) then
            return "<c-d>zz"
          end
        end,
        silent = true,
        expr = true,
        desc = "Half page down / scroll LSP doc",
      },
      {
        "<c-u>",
        function()
          if not require("noice.lsp").scroll(-4) then
            return "<c-u>zz"
          end
        end,
        silent = true,
        expr = true,
        desc = "Half page up / scroll LSP doc",
      },
    },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        signature = { enabled = true },
        -- fidget.nvim owns LSP progress: it groups per client and updates in
        -- place instead of stacking one mini message per progress token.
        progress = { enabled = false },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
    },
  },

  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = {
      progress = {
        suppress_on_insert = true, -- no flicker while typing
        ignore_done_already = true, -- skip tasks that finish before first render
        display = {
          done_ttl = 2, -- seconds a finished task lingers
          render_limit = 8, -- cap lines per client group
        },
      },
      notification = {
        override_vim_notify = false, -- snacks.notifier keeps handling vim.notify
        window = { winblend = 0, border = "none" },
      },
    },
  },

  {
    "nvim-mini/mini.icons",
    lazy = true,
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
    opts = {},
  },

  {
    "lukas-reineke/virt-column.nvim",
    event = "VeryLazy",
    opts = { char = "\u{2502}" },
  },
}
