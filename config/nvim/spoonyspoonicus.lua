-- SpoonySpoonicus nvim look: no plugins needed
local o = vim.opt
o.number, o.relativenumber, o.cursorline, o.termguicolors = true, true, true, true
o.signcolumn, o.scrolloff, o.laststatus = "yes", 8, 3
o.expandtab, o.shiftwidth, o.tabstop = true, 2, 2
o.ignorecase, o.smartcase = true, true
o.winborder = vim.fn.has("nvim-0.11") == 1 and "rounded" or nil

-- accent follows the wallpaper (read when nvim starts)
local state = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/spoonyspoonicus/colors"
local ok, l = pcall(vim.fn.readfile, state)
local a = (ok and l[1] and l[1]:match("^#%x%x%x%x%x%x")) or "#f2b45a"

local function hi(g, v) vim.api.nvim_set_hl(0, g, v) end
vim.cmd.colorscheme("habamax")
for _, g in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer", "FloatBorder" }) do
  hi(g, { fg = g == "EndOfBuffer" and "#15121a" or "#eae4f0", bg = "NONE" })
end
hi("CursorLine", { bg = "#2a2533" })
hi("CursorLineNr", { fg = a, bold = true })
hi("LineNr", { fg = "#6b6478" })
hi("StatusLine", { fg = a, bg = "NONE", bold = true })
hi("Visual", { bg = "#4a3f5c" })
hi("Comment", { fg = "#8a8298", italic = true })
hi("Function", { fg = a })
o.statusline = "  %{toupper(mode())}  %f %m%=%y  %l:%c  "

vim.g.mapleader = " "
vim.keymap.set("n", "<leader>w", "<cmd>w<cr>")
vim.keymap.set("n", "<leader>q", "<cmd>q<cr>")
vim.keymap.set("n", "<leader>e", "<cmd>Explore<cr>")
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>")
vim.api.nvim_create_autocmd("TextYankPost", { callback = function() (vim.hl or vim.highlight).on_yank() end })
