require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", "<leader>a", function() require("actions").open() end, { desc = "Search actions" })

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>", { desc = "Escape" })

-- § acts as an extra Escape (for keyboards without a physical Esc key)
-- remap = true so it also triggers any existing <Esc> mappings (e.g. NvChad's :noh)
map({ "n", "i", "v", "s", "o" }, "§", "<Esc>", { remap = true, desc = "Escape" })
map("c", "§", "<C-c>", { desc = "Cancel command line" })
map("t", "§", "<C-\\><C-n>", { desc = "Exit terminal mode" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

vim.keymap.set("n", "<leader>i", function()
  vim.lsp.buf.code_action({
    apply = true
  })
end, { desc = "Code Action" })
vim.keymap.set("v", "<leader>i", function()
  vim.lsp.buf.code_action({
    apply = false
  })
end, { desc = "Code Action" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Run (overseer) — mirrors IntelliJ Run tool window
map("n", "<leader>rr", "<cmd>OverseerRun<CR>",         { desc = "Run: pick config" })
map("n", "<leader>rl", "<cmd>OverseerRestartLast<CR>", { desc = "Run: rerun last" })
map("n", "<leader>rs", "<cmd>OverseerStopLast<CR>",    { desc = "Run: stop last" })
map("n", "<leader>ro", "<cmd>OverseerToggle<CR>",      { desc = "Run: open panel" })
map("n", "<leader>rq", "<cmd>OverseerClose<CR>",       { desc = "Run: close panel" })
map("n", "<leader>rx", "<cmd>OverseerShell<CR>",       { desc = "Run: shell command" })

-- Undo history with diffs
map("n", "<leader>u", function() Snacks.picker.undo() end, { desc = "Undo history" })

-- Git blame column (IntelliJ "Annotate with Git Blame")
map("n", "<leader>gb", "<cmd>BlameColumnToggle<CR>", { desc = "Git: toggle blame column" })

local ok, wk = pcall(require, "which-key")
if ok then wk.add({ { "<leader>r", group = "Run" } }) end
