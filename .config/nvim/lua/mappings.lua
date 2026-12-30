require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Find functions/symbols in the current file
local builtin = require('telescope.builtin')
map("n", "<leader>fs", function() builtin.lsp_document_symbols({}) end, { desc = "Find Document Symbols" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
