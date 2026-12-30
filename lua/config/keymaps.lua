-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "K", ":m '-2<CR>gv=gv", { desc = "Move selection up" })

vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
vim.api.nvim_create_user_command("Cheat", "vsplit ~/Notes/cheatsheet.md", {})
vim.cmd([[cnoreabbrev <expr> cheat getcmdtype() == ':' && getcmdline() == 'cheat' ? 'Cheat' : 'cheat']])
vim.keymap.set("n", "<leader>oh", "<cmd>Cheat<cr>", { desc = "Cheat sheet" })
