vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/OXY2DEV/markview.nvim",
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/tpope/vim-sleuth",
})

require("mini.basics").setup({ extra_ui = true })
require("mini.diff").setup({ view = { style = "sign" } })
require("mini.icons").setup({})
require("mini.statusline").setup({})
require("mini.tabline").setup({})

vim.schedule(function()
  vim.pack.add({
    {
      src = "https://github.com/saghen/blink.cmp",
      version = vim.version.range("1.*")
    },
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/j-hui/fidget.nvim",
    "https://github.com/folke/flash.nvim",
    "https://github.com/rafamadriz/friendly-snippets",
    "https://github.com/folke/lazydev.nvim",
    "https://github.com/windwp/nvim-autopairs",
    "https://github.com/kevinhwang91/nvim-bqf",
    "https://github.com/folke/which-key.nvim",
  })

  require("blink.cmp").setup({
    keymap = { preset = "super-tab" },
    signature = { enabled = true },
  })
  require("bqf").setup({ preview = { winblend = 0 } })
  require("conform").setup({
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
      python = { "ruff_fix", "ruff_format" },
    },
    format_on_save = function()
      if vim.g.disable_autoformat then return nil else return {} end
    end
  })
  require("fidget").setup({})
  require("flash").setup({
    modes = {
      search = { enabled = true },
      char = { enabled = false },
    },
  })
  require("lazydev").setup({
    library = {
      { path = "${3rd}/luv/library" },
    },
  })
  require("mini.ai").setup({})
  require("mini.bracketed").setup({})
  require("mini.extra").setup({})
  require("mini.files").setup({})
  require("mini.git").setup({})
  require("mini.misc").setup({})
  MiniMisc.setup_auto_root()
  MiniMisc.setup_restore_cursor()
  MiniMisc.setup_termbg_sync()
  require("mini.pick").setup({})
  require('mini.surround').setup({
    mappings = {
      add = 'ys',
      delete = 'ds',
      find = '',
      find_left = '',
      highlight = '',
      replace = 'cs',
    },
  })
  vim.keymap.del("x", "ys")
  vim.keymap.set("x", "S", [[:<C-u>lua MiniSurround.add("visual")<CR>]], { silent = true })
  vim.keymap.set("n", "yss", "ys_", { remap = true })
  require("mini.trailspace").setup({})
  require("nvim-autopairs").setup({ ignored_next_char = "%S", })
end)

--
-- LSP
--

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { disable = { "missing-fields" } },
    },
  },
})

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
    },
  },
})

vim.lsp.enable({
  "clangd",
  "lua_ls",
  "ruff",
  "rust_analyzer",
  "ty",
})

--
-- Tree-sitter
--

vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    if pcall(vim.treesitter.start) then
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo[0][0].foldmethod = "expr"
      vim.wo[0][0].foldtext = ""
      return
    end
  end
})

--
-- Key bindings
--

vim.g.maplocalleader = vim.g.mapleader

local map = vim.keymap.set

map("n", "<C-p>", "<Cmd>Pick files<CR>")

map("n", "<Leader>b", "<Cmd>Pick buffers<CR>", { desc = "Find buffer" })
map("n", "<Leader>c", "<Cmd>bdelete<CR>", { desc = "Close buffer" })
map("n", "<Leader>C", "<Cmd>edit $MYVIMRC<CR>", { desc = "Edit config" })
map("n", "<Leader>g", "<Cmd>Pick grep_live<CR>", { desc = "Grep" })

map("n", "\\f", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  print("autoformat " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
end, { desc = "Toggle autoformat" })

map("n", "\\i", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

map("n", "\\m", "<Cmd>Markview toggle<CR>", { desc = "Toggle markview" })

map("n", "\\o", function()
  MiniDiff.toggle_overlay(0)
end, { desc = "Toggle diff overlay" })

map("t", "<C-[><C-[>", "<C-\\><C-n>")

--
-- Miscellaneous
--

vim.o.cursorline = false
vim.o.foldlevelstart = 99

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4

-- Only highlight matches while searching
vim.o.hlsearch = false
vim.api.nvim_create_autocmd("CmdlineEnter", { pattern = "/,\\?", command = "set hlsearch" })
vim.api.nvim_create_autocmd("CmdlineLeave", { pattern = "/,\\?", command = "set nohlsearch" })

-- Persist colorscheme
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    pcall(vim.cmd.colorscheme, vim.g.COLORSCHEME)
  end
})
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function(args)
    vim.g.COLORSCHEME = args.match
  end
})
