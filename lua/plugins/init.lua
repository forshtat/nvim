return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        -- LSP servers
        "gopls",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        -- Formatters
        "goimports",
        "prettier",
        "stylua",
      },
    },
  },

  -- Enable Solidity syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim", "lua", "vimdoc",
        "html", "css", "solidity", "json", "go", "gomod", "gosum"
      },
      highlight = { enable = true },
    },
  },

  {
   'mrcjkb/rustaceanvim',
   version = '^6', -- Recommended
   lazy = false, -- This plugin is already lazy
  },
  {
    "Yu-Leo/blame-column.nvim",
    opts = {}, -- for default options. Refer to the configuration section for custom setup.
    cmd = "BlameColumnToggle",
  },
  {
    'stevearc/overseer.nvim',
    cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen", "OverseerClose", "OverseerShell", "OverseerRestartLast", "OverseerStopLast" },
    opts = {
      task_list = {
        direction = "bottom",
        min_height = 12,
        max_height = 0.3,
      },
      component_aliases = {
        default = {
          "on_exit_set_status",
          "on_complete_notify",
          { "on_complete_dispose", statuses = { "SUCCESS" }, require_view = { "SUCCESS" } },
          { "open_output", on_start = "always", direction = "dock" },
        },
      },
    },
    config = function(_, opts)
      require('overseer').setup(opts)

      vim.api.nvim_create_user_command("OverseerRestartLast", function()
        local overseer = require("overseer")
        local tasks = overseer.list_tasks({
          sort = require("overseer.task_list").sort_newest_first,
        })
        if vim.tbl_isempty(tasks) then
          vim.notify("No recent tasks to restart", vim.log.levels.WARN)
        else
          overseer.run_action(tasks[1], "restart")
        end
      end, { desc = "Restart the most recent overseer task" })

      vim.api.nvim_create_user_command("OverseerStopLast", function()
        local overseer = require("overseer")
        local tasks = overseer.list_tasks({
          sort = require("overseer.task_list").sort_newest_first,
        })
        if vim.tbl_isempty(tasks) then
          vim.notify("No recent tasks to stop", vim.log.levels.WARN)
        else
          overseer.run_action(tasks[1], "stop")
        end
      end, { desc = "Stop the most recent overseer task" })
    end,
  },

{
  "git@github.com:pmizio/typescript-tools.nvim",
  ft = { "typescript", "tsx" },
  config = function()
    require("typescript-tools").setup({
      -- plugin options (see README)
    })
  end,
},
{
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    lazygit = { enabled = true },
    input = { enabled = true },
    picker = { enabled = true },
  },
  keys = {
    {
      "<leader>gg",
      function()
        Snacks.lazygit({ cwd = vim.loop.cwd() })
      end,
      desc = "Lazygit (cwd)",
    },
  },
},
{
  "yutkat/confirm-quit.nvim",
  event = "CmdlineEnter",
  opts = {},
},
{
    'ThePrimeagen/vim-be-good',
    lazy = false,
},

  {
    "mg979/vim-visual-multi",
    branch = "master",
    lazy = false,
    init = function()
      vim.g.VM_maps = {
        ["Find Under"] = "<C-g>",
        ["Find Subword Under"] = "<C-g>",
        ["Add Cursor Down"] = "<M-j>",
        ["Add Cursor Up"] = "<M-k>",
      }
    end,
  },
{
  "folke/flash.nvim",
  event = "VeryLazy",
  ---@type Flash.Config
  opts = {},
  -- stylua: ignore
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
    { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
    { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
    { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
  },
},

  -- Scrollbar with diagnostics / git / search marks
  {
    "lewis6991/satellite.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  -- {
  -- 	"nvim-treesitter/nvim-treesitter",
  -- 	opts = {
  -- 		ensure_installed = {
  -- 			"vim", "lua", "vimdoc",
  --      "html", "css"
  -- 		},
  -- 	},
  -- },
  {
    "nickjvandyke/opencode.nvim",
    lazy = false,
    dependencies = {
      { "folke/snacks.nvim", optional = true },
    },
    config = function()
      vim.o.autoread = true
      vim.g.opencode_opts = {
        server = {
          start = function() require("snacks.terminal").open("opencode", { win = { position = "right", enter = false } }) end,
        },
      }
      vim.keymap.set({ "n", "x" }, "<leader>o", function() require("opencode").ask("@this: ") end, { desc = "Ask opencode" })
      vim.keymap.set({ "n", "x" }, "<leader>O", function() require("opencode").select() end, { desc = "Select opencode action" })
      vim.keymap.set({ "n", "t" }, "<C-.>", function() require("snacks.terminal").toggle("opencode", { win = { position = "right", enter = false } }) end, { desc = "Toggle opencode" })
    end,
  },
}
