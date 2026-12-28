local platform = require("core.platform")

--- In these folders, formatting does not wrap long lines and the linter
--- does not warn about line length. All other formatting stays on.
local no_wrap_dirs = {
  "~/Documents/Sync/ObsidianVault",
}

---@param path string|nil
---@return string|nil root, the no-wrap folder that holds `path`
local function no_wrap_root(path)
  if not path or path == "" then
    return nil
  end
  local file = vim.fs.normalize(vim.uv.fs_realpath(path) or path)
  for _, dir in ipairs(no_wrap_dirs) do
    local root = vim.fs.normalize(vim.fn.expand(dir))
    root = vim.fs.normalize(vim.uv.fs_realpath(root) or root)
    if file:sub(1, #root + 1) == root .. "/" then
      return root
    end
  end
  return nil
end

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "md" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    keys = {
      {
        "<leader>um",
        function()
          require("render-markdown").toggle()
        end,
        desc = "Toggle markdown rendering",
        ft = { "markdown", "md" },
      },
    },
    opts = {},
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { marksman = {} } },
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "markdownlint-cli2" })
      return opts
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { markdown = { "prettier", "markdownlint-cli2" } },
      formatters = {
        prettier = {
          prepend_args = function(_, ctx)
            return { "--prose-wrap", no_wrap_root(ctx.filename) and "preserve" or "always" }
          end,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = { "markdownlint-cli2" }
      -- The linter reads the buffer from stdin, so markdownlint-cli2 finds a
      -- .markdownlint.json only in its working folder. For a no-wrap folder,
      -- run it from the folder root (so that folder's rules apply) and drop
      -- MD013 (line length) warnings, whatever that config says.
      local base = require("lint.linters.markdownlint-cli2")
      require("lint").linters["markdownlint-cli2"] = function()
        local root = no_wrap_root(vim.api.nvim_buf_get_name(0))
        if not root then
          return base
        end
        local parse = base.parser
        return vim.tbl_extend("force", base, {
          cwd = root,
          parser = function(output, bufnr, cwd)
            return vim.tbl_filter(function(d)
              return not tostring(d.message):find("MD013", 1, true)
            end, parse(output, bufnr, cwd))
          end,
        })
      end
      return opts
    end,
  },
  {
    "iamcco/markdown-preview.nvim",
    ft = "markdown",
    cond = platform.has("node"),
    build = function()
      vim.fn["mkdp#util#install"]()
    end,
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      local assets = vim.fn.stdpath("config") .. "/assets/markdown-preview/"
      vim.g.mkdp_markdown_css = vim.fs.normalize(assets .. "markdown.css")
      vim.g.mkdp_highlight_css = vim.fs.normalize(assets .. "highlight.css")
      vim.g.mkdp_page_title = "${name}"
    end,
    keys = {
      { "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown preview", ft = "markdown" },
    },
  },
}
