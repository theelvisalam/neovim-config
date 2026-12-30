-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

--------------------------------------------------------------------------
-- Core editor behavior
--------------------------------------------------------------------------

-- Use a blinking block cursor in all modes, including insert
vim.opt.guicursor =
  "n-v-c-sm:block-blinkwait175-blinkoff150-blinkon175,i-ci-ve:block-blinkwait175-blinkoff150-blinkon175,r-cr-o:block-blinkwait175-blinkoff150-blinkon175"

-- Disable the mouse entirely — force motions instead of clicking/scrolling
vim.o.mouse = ""

-- Give pending key sequences (leader chords, showcmd) more time on screen
-- before Neovim times out waiting for the next key
vim.opt.timeoutlen = 1000

-- Don't highlight the line the cursor is on
vim.opt.cursorline = false

-- Line wrap
vim.opt.wrap = true
vim.opt.linebreak = true

--------------------------------------------------------------------------
-- Diagnostics
--------------------------------------------------------------------------

-- Squiggly underline + inline message at the end of the line
vim.diagnostic.config({
  underline = true,
  virtual_text = {
    prefix = "●",
    spacing = 4,
  },
})

--------------------------------------------------------------------------
-- Theme overrides for kanagawa-dragon
--------------------------------------------------------------------------
-- Force a true black background across the editor, UI panels (Snacks
-- explorer/picker, floats, statusline), tone down error diagnostics, and
-- set up the colors used by the statusline mode indicator below.

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "kanagawa-dragon",
  callback = function()
    local black = "#000000"

    -- Core editor + UI backgrounds
    vim.api.nvim_set_hl(0, "Normal", { bg = black, fg = "#c5c9c5" }) -- dragonWhite
    vim.api.nvim_set_hl(0, "NormalNC", { bg = black })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = black })
    vim.api.nvim_set_hl(0, "SignColumn", { bg = black })
    vim.api.nvim_set_hl(0, "LineNr", { bg = black, fg = "#4E4E4E" })
    vim.api.nvim_set_hl(0, "CursorLineNr", { bg = black })
    vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = black })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = black, fg = black })
    vim.api.nvim_set_hl(0, "WinSeparator", { bg = black, fg = black })
    vim.api.nvim_set_hl(0, "StatusLine", { bg = black })
    vim.api.nvim_set_hl(0, "StatusLineNC", { bg = black })

    -- Snacks explorer/picker background
    vim.api.nvim_set_hl(0, "SnacksPickerList", { bg = black })
    vim.api.nvim_set_hl(0, "SnacksPickerListBorder", { bg = black, fg = black })
    vim.api.nvim_set_hl(0, "SnacksPickerNormal", { bg = black })

    -- Muted (less vibrant) error diagnostics
    vim.api.nvim_set_hl(0, "DiagnosticError", { fg = "#A85C5C" })
    vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { sp = "#A85C5C", underline = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#A85C5C", bg = "NONE" })

    -- Statusline mode-indicator colors (used by StatuslineMode() below)
    vim.api.nvim_set_hl(0, "StatuslineModeNormal", { fg = "#DCD7BA" })
    vim.api.nvim_set_hl(0, "StatuslineModeInsert", { fg = "#8ba4b0" })
    vim.api.nvim_set_hl(0, "StatuslineModeVisual", { fg = "#a292a3" })
    vim.api.nvim_set_hl(0, "StatuslineModeCommand", { fg = "#dca561" })
    vim.api.nvim_set_hl(0, "StatuslineModeReplace", { fg = "#c4746e" })

    vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = "#DCD7BA" })
    vim.api.nvim_set_hl(0, "SnacksDashboardKey", { fg = "#DCD7BA" })
    vim.api.nvim_set_hl(0, "SnacksDashboardDesc", { fg = "#DCD7BA" })
    vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { fg = "#DCD7BA" })
  end,
})

--------------------------------------------------------------------------
-- Native statusline (no plugin)
--------------------------------------------------------------------------

vim.opt.laststatus = 2 -- always show the statusline

-- Map each vim mode code to the highlight group that colors it in the
-- statusline. Normal mode intentionally uses the plain foreground color;
-- every other mode gets a distinct muted accent so it's easy to tell at a
-- glance which mode you're in.
local mode_groups = {
  n = "StatuslineModeNormal",
  i = "StatuslineModeInsert",
  v = "StatuslineModeVisual",
  V = "StatuslineModeVisual",
  ["\22"] = "StatuslineModeVisual", -- visual block (CTRL-V)
  c = "StatuslineModeCommand",
  R = "StatuslineModeReplace",
}

-- Renders "[N]" / "[I]" / "[V]" etc. in the statusline, colored per mode.
function _G.StatuslineMode()
  local mode = vim.fn.mode()
  local group = mode_groups[mode] or "StatuslineModeNormal"
  return "%#" .. group .. "#[" .. mode:upper() .. "]%*"
end

-- Repo name (current working directory's folder name) + git branch, shown
-- via gitsigns' buffer-local vim.b.gitsigns_head.
function _G.StatuslineRepo()
  local repo = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
  local branch = vim.b.gitsigns_head

  if branch and branch ~= "" then
    return repo .. " (" .. branch .. ")"
  end
  return repo
end

-- Layout: [mode] filename  repo (branch)  <pending keys>  ...  line/total-lines
vim.opt.statusline = "%{%v:lua.StatuslineMode()%} %f %{%v:lua.StatuslineRepo()%} %S %= %l/%L"

-- Show pending key presses (e.g. after <leader>) inside the statusline via
-- the %S field above, instead of which-key's popup (which is disabled).
vim.opt.showcmdloc = "statusline"

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    -- LazyVim sets cmdheight = 0 by default, which also hides showcmd;
    -- force both back on after startup so pending keys are visible.
    vim.opt.cmdheight = 1
    vim.opt.showcmd = true
  end,
})

-- Snacks' dashboard hides the statusline internally; force it back on.
vim.api.nvim_create_autocmd("User", {
  pattern = "SnacksDashboardOpened",
  callback = function()
    vim.opt.laststatus = 2
  end,
})
