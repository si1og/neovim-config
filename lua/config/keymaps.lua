vim.g.mapleader = " "

-- Use Normal-mode commands and mappings without switching from Russian layout.
-- Insert mode is unaffected, so Russian text input continues to work normally.
vim.opt.langmap = table.concat({
  "йцукенгшщз;qwertyuiop",
  "фывапролд;asdfghjkl",
  "ячсмить;zxcvbnm",
  "ЙЦУКЕНГШЩЗ;QWERTYUIOP",
  "ФЫВАПРОЛД;ASDFGHJKL",
  "ЯЧСМИТЬ;ZXCVBNM",
  [=[ёхъжэбю;`[]\;'\,.]=],
  [=[ЁХЪЖЭБЮ;~{}:\"<>]=],
}, ",")

-- The Russian slash key sends a dot. Keep the standalone repeat command intact.
vim.keymap.set("n", "<leader>.", "<leader>/", { remap = true, desc = "Search project" })

local function quit_neovim(save_session)
  local persistence = require("persistence")
  if save_session then
    require("config.session_persistence").save()
  else
    persistence.stop()
  end

  local exited = pcall(vim.cmd, "confirm qall")
  if not save_session and not persistence.active() then
    persistence.start()
  end
  if not exited then
    vim.notify("Neovim exit was cancelled", vim.log.levels.INFO)
  end
end

vim.keymap.set("n", "<leader>q", function()
  quit_neovim(true)
end, { desc = "Quit and save session", nowait = true })
vim.keymap.set("n", "<leader>Q", function()
  quit_neovim(false)
end, { desc = "Quit without saving session", nowait = true })

vim.keymap.set("n", "<leader>E", vim.cmd.Ex, { desc = "Open netrw" })
vim.keymap.set("n", "<leader>ee", "<cmd>Neotree toggle<CR>", { desc = "Explorer" })
vim.keymap.set("n", "<leader>er", "<cmd>Neotree reveal<CR>", { desc = "Explorer: reveal current file" })

vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
vim.keymap.set("n", "gi", vim.lsp.buf.implementation, {})

vim.keymap.set({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, { desc = "LSP: code action" })
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "Show diagnostic" })
vim.keymap.set("n", "<leader>j", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>'", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })

-- Move selected line / block of text in visual mode
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move Lines Down" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move Lines Up" })

-- Keep search results centered
vim.keymap.set("n", "n", "nzzzv", { desc = "Next Match (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Prev Match (centered)" })
vim.keymap.set("n", "*", "*zzzv", { desc = "Search Word (centered)" })
vim.keymap.set("n", "#", "#zzzv", { desc = "Search Word Back (centered)" })
vim.keymap.set("n", "g*", "g*zz", { desc = "Search Partial (centered)" })
vim.keymap.set("n", "g#", "g#zz", { desc = "Search Partial Back (centered)" })

-- Clear search highlight
vim.keymap.set("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear Highlight", silent = true })

-- Format files
vim.keymap.set("n", "<leader>lf", vim.lsp.buf.format, { desc = "LSP: format buffer" })

-- Increment/decrement
vim.keymap.set("n", "-", "<C-x>")

-- Save without reaching for Enter or Command-S.
vim.keymap.set("n", "++", "<cmd>write<CR>", { desc = "Save file", silent = true })

-- Delete without overwriting the current register
vim.keymap.set({ "n", "v" }, "<leader>x", '"_d', { desc = "Delete without yanking" })

-- System clipboard
vim.keymap.set("v", "<leader>y", '"+y', { desc = "Copy selection to system clipboard" })
vim.keymap.set("n", "<leader>Y", '"+yy', { desc = "Copy line to system clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>v", '"+p', { desc = "Paste from system clipboard" })
vim.keymap.set("n", "<leader>V", '"+P', { desc = "Paste before from system clipboard" })

-- Close current buffer
local buffers = require("config.buffers")
vim.keymap.set("n", "<leader>c", buffers.close, {
  desc = "Close current buffer",
  nowait = true,
})
vim.keymap.set("n", "<leader>C", function()
  buffers.close(nil, true)
end, { desc = "Force close current buffer", nowait = true })

-- Tabs
vim.keymap.set({"v", "n"}, "<Tab>", ">gv", { silent = true })
vim.keymap.set({"v", "n"}, "<S-Tab>", "<gv", { silent = true })

-- Open buffers
local buffer_nav = "<Plug>(buffer-nav)"
vim.keymap.set("n", buffer_nav .. "[", "<cmd>bprevious<CR>" .. buffer_nav, { remap = true, silent = true })
vim.keymap.set("n", buffer_nav .. "]", "<cmd>bnext<CR>" .. buffer_nav, { remap = true, silent = true })
-- After the <Plug> prefix, repeated keys bypass langmap.
vim.keymap.set("n", buffer_nav .. "х", "<cmd>bprevious<CR>" .. buffer_nav, { remap = true, silent = true })
vim.keymap.set("n", buffer_nav .. "ъ", "<cmd>bnext<CR>" .. buffer_nav, { remap = true, silent = true })
vim.keymap.set("n", "<leader>[", "<cmd>bprevious<CR>" .. buffer_nav, {
  desc = "Previous buffer",
  remap = true,
})
vim.keymap.set("n", "<leader>]", "<cmd>bnext<CR>" .. buffer_nav, {
  desc = "Next buffer",
  remap = true,
})

-- Folds
vim.keymap.set("n", "<S-Space>[", "zc", { desc = "Close fold" })
vim.keymap.set("n", "<S-Space>]", "zo", { desc = "Open fold" })

-- Scroll the window while keeping the cursor on the same buffer line.
vim.keymap.set("n", "<M-j>", "<C-e>", { desc = "Scroll down without moving cursor" })
vim.keymap.set("n", "<M-k>", "<C-y>", { desc = "Scroll up without moving cursor" })

-- Some macOS terminals send the character composed by Option instead of Alt.
-- J produces ∆ in both layouts. K produces љ in Russian PC and ˚ in US.
vim.keymap.set("n", "∆", "<M-j>", { remap = true })
vim.keymap.set("n", "љ", "<M-k>", { remap = true })
vim.keymap.set("n", "˚", "<M-k>", { remap = true })

-- Splits navigation
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
local multicursor = vim.api.nvim_create_namespace("nvim.multicursor")
vim.keymap.set("n", "<C-l>", function()
  if #vim.api.nvim_buf_get_extmarks(0, multicursor, 0, -1, { limit = 1 }) > 0 then
    vim.api.nvim_buf_clear_namespace(0, multicursor, 0, -1)
    return
  end
  vim.cmd.wincmd({ args = { "l" }, count = vim.v.count1 })
end, { desc = "Clear multicursors or move to the right split" })

-- Add empty lines
vim.keymap.set("n", "<leader>o", "o<Esc>")

-- Zed-compatible terminal
vim.keymap.set("n", "<leader>t", "<cmd>botright 15split | terminal<CR>", {
  desc = "Open terminal",
  nowait = true,
})
