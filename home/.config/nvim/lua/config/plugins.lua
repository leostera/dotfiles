return {
  -- Comments
  { "tpope/vim-commentary" },

  -- Ask an agent to change the code at the cursor (,,a)
  {
    dir = "~/Developer/github.com/leostera/agent-mode.nvim/main",
    name = "agent-mode.nvim",
    keys = {
      { "<leader><leader>a", "<Plug>(AgentMode)", mode = { "n", "x" }, desc = "Ask the agent" },
    },
    cmd = "AgentMode",
    -- Loaded after startup, so agents you attach can find this Neovim.
    event = "VeryLazy",
    opts = {
      -- Inside Axo, hand requests to the Session's pi; elsewhere spawn pi.
      agent = vim.env.AXO_SESSION_ID and "axo" or "pi",
      model = "claude-opus-5-5",
      thinking = "default",
      luamode = "allow",
    },
  },

  -- Fast file and content search
  {
    "dmtrKovalenko/fff",
    build = function()
      require("fff.download").download_or_build_binary()
    end,
    opts = {},
    lazy = false,
  },

  -- Status line
  -- Statusline; unlike lightline it leaves floating windows alone
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        theme = "auto",
        icons_enabled = false,
        section_separators = "",
        component_separators = "|",
      },
    },
  },

  -- Zen mode
  { "junegunn/goyo.vim" },

  -- Git integration
  { "tpope/vim-fugitive" },
  { "airblade/vim-gitgutter" },

  -- Editing enhancements
  { "tpope/vim-surround" },

  -- LSP Configuration
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      require("config.lsp")
    end,
  },

  -- Mason for LSP server management
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },

  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "rust_analyzer",
          "lua_ls",
          "elixirls",
          "denols",
          "vtsls",
          "zls",
        },
        automatic_installation = true,
        -- Only enable the servers explicitly configured in config.lsp.
        automatic_enable = false,
      })
    end,
  },



  -- Treesitter for syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      local languages = {
        "lua",
        "vim",
        "vimdoc",
        "rust",
        "elixir",
        "erlang",
        "ocaml",
        "typescript",
        "javascript",
        "html",
        "css",
        "json",
        "yaml",
        "toml",
        "markdown",
        "bash",
      }

      treesitter.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })
      treesitter.install(languages)

      vim.api.nvim_create_autocmd("FileType", {
        pattern = languages,
        callback = function(args)
          vim.treesitter.start(args.buf)
        end,
      })
    end,
  },

  -- Language support plugins
  { "vim-scripts/applescript.vim",     ft = "applescript" },
  { "ekalinin/Dockerfile.vim",         ft = "dockerfile" },
  { "keith/swift.vim",                 ft = "swift" },
  { "tpope/vim-markdown",              ft = "markdown" },
  { "wuelnerdotexe/vim-astro",         ft = "astro" },
  { "rust-lang/rust.vim",              ft = "rust" },
  { "qnighy/lalrpop.vim",              ft = "lalrpop" },
  { "wlangstroth/vim-racket",          ft = "racket" },
  { "fasiha/pollen.vim",               ft = "pollen" },
  { "mxw/vim-jsx",                     ft = { "javascript", "javascriptreact" } },
  { "pangloss/vim-javascript",         ft = "javascript" },
  { "leafgarland/typescript-vim",      ft = "typescript" },
  { "kchmck/vim-coffee-script",        ft = "coffee" },
  { "elixir-editors/vim-elixir",       ft = "elixir" },
  { "idris-hackers/idris-vim",         ft = "idris" },
  { "derekwyatt/vim-scala",            ft = "scala" },
  { "jparise/vim-graphql",             ft = "graphql" },
  { "cespare/vim-toml",                ft = "toml" },
  { "hwayne/tla.vim",                  ft = "tla" },
  { "rhysd/vim-wasm",                  ft = "wasm" },
  { "hashivim/vim-terraform",          ft = "terraform" },
  { "martinda/Jenkinsfile-vim-syntax", ft = "Jenkinsfile" },
  { "lervag/vimtex",                   ft = "tex" },
  { "vim-scripts/n3.vim",              ft = "n3" },
  { "whybin/alloy.vim",                ft = "alloy" },
  { "vim-scripts/ebnf.vim",            ft = "ebnf" },
  { "dart-lang/dart-vim-plugin",       ft = "dart" },
  { "thosakwe/vim-flutter",            ft = "dart" },
  { "chrisbra/csv.vim",                ft = "csv" },
  { "rvesse/vim-sparql",               ft = "sparql" },
  { "tikhomirov/vim-glsl",             ft = "glsl" },
  { "rescript-lang/vim-rescript",      ft = "rescript" },
  { "gleam-lang/gleam.vim",            ft = "gleam" },

  -- Colorschemes
  { "flazz/vim-colorschemes" },
  { "felixhummel/setcolors.vim" },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha", -- latte, frappe, macchiato, mocha
      })
      vim.cmd("colorscheme catppuccin")
    end,
  },
}
