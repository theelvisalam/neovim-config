-- Extras for Claude Code in Neovim: live reload, "Claude is done" alerts, a
-- prompt window and "fix these diagnostics". Keymaps are in plugins/claude.lua.
local M = {}

local focused = true -- is the terminal window Neovim runs in focused?
local draft ---@type string[]? prompt closed without sending

local function terminal()
  return require("claudecode.terminal")
end

--- How to name the current file to Claude: an @mention when it is inside the
--- working directory (where Claude runs), otherwise its full path.
---@param first? integer
---@param last? integer
local function file_ref(first, last)
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    return nil
  end
  if vim.bo.modified then
    vim.notify("Unsaved changes: Claude reads the saved file", vim.log.levels.WARN, { title = "Claude" })
  end
  path = vim.fs.normalize(path)
  local rel = vim.fs.relpath(vim.fn.getcwd(), path)
  if rel and not rel:find("%s") then
    local lines = first and ("#L%d"):format(first) or ""
    if first and last and last ~= first then
      lines = lines .. "-" .. last
    end
    return "@" .. rel .. lines
  end
  return path .. (first and (" lines %d-%d"):format(first, last or first) or "")
end

--- Send a prompt, starting Claude first when it isn't running.
---@param text string
function M.send(text)
  if terminal().get_active_terminal_bufnr() then
    terminal().open()
    return terminal().send_to_terminal(text)
  end
  terminal().open()
  local tries = 0
  local function try()
    tries = tries + 1
    if require("claudecode").is_claude_connected() then
      -- Connected; give the prompt box a moment to draw
      vim.defer_fn(function()
        terminal().send_to_terminal(text)
      end, 1000)
    elseif tries < 60 then
      vim.defer_fn(try, 250)
    else
      vim.fn.setreg("+", text)
      vim.notify("Claude did not connect. Your prompt is on the clipboard.", vim.log.levels.WARN, { title = "Claude" })
    end
  end
  try()
end

--- Write a prompt in a floating Neovim buffer. In visual mode it starts with a
--- reference to the selected lines. <C-s> sends; q closes and keeps the draft.
function M.compose()
  local ref
  if vim.fn.mode():find("^[vV\22]") then
    local a, b = vim.fn.line("v"), vim.fn.line(".")
    ref = file_ref(math.min(a, b), math.max(a, b))
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  end

  local lines = draft or { "" }
  draft = nil
  if ref then
    table.insert(lines, 1, ref)
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local width = math.min(100, vim.o.columns - 8)
  local height = math.min(15, vim.o.lines - 6)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2) - 1,
    border = "rounded",
    title = " Prompt for Claude ",
    footer = " Ctrl+S send   q close, keep draft ",
  })
  vim.bo[buf].filetype = "markdown"
  vim.wo[win].spell = false
  vim.wo[win].winhighlight = "FloatBorder:Comment"

  local function text()
    return vim.trim(table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n"))
  end
  vim.keymap.set({ "n", "i" }, "<C-s>", function()
    local prompt = text()
    vim.cmd.stopinsert()
    vim.api.nvim_win_close(win, true)
    draft = nil -- closing kept a draft; this one is being sent
    if prompt ~= "" then
      vim.schedule(function()
        M.send(prompt)
      end)
    end
  end, { buffer = buf, desc = "Send to Claude" })
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, desc = "Close, keep draft" })
  vim.api.nvim_create_autocmd("BufWinLeave", {
    buffer = buf,
    once = true,
    callback = function()
      draft = text() ~= "" and vim.api.nvim_buf_get_lines(buf, 0, -1, false) or nil
    end,
  })

  vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
  vim.cmd("startinsert!")
end

--- Ask Claude to fix the current file's errors and warnings.
function M.fix_diagnostics()
  local found = vim.diagnostic.get(0, { severity = { min = vim.diagnostic.severity.WARN } })
  if #found == 0 then
    return vim.notify("No errors or warnings in this file", vim.log.levels.INFO, { title = "Claude" })
  end
  local ref = file_ref()
  if not ref then
    return
  end
  table.sort(found, function(a, b)
    return a.lnum < b.lnum
  end)
  local out = { "Fix these diagnostics in " .. ref .. ":" }
  for i, d in ipairs(found) do
    if i > 30 then
      out[#out + 1] = ("- and %d more"):format(#found - 30)
      break
    end
    out[#out + 1] = ("- line %d: %s%s"):format(
      d.lnum + 1,
      d.message:gsub("%s+", " "),
      d.source and " (" .. d.source .. ")" or ""
    )
  end
  M.send(table.concat(out, "\n"))
end

--- Called by Claude's hooks (claude-hooks.json). Quiet when you are already
--- looking at Claude; rings the bell when Neovim itself is in the background.
---@param event "stop"|"attention"
function M.on_hook(event)
  vim.schedule(function()
    if focused and vim.bo.filetype == "claudecode" then
      return
    end
    if event == "attention" then
      vim.notify("Claude needs your answer (Alt+C)", vim.log.levels.WARN, { title = "Claude" })
    else
      vim.notify("Claude is done (Alt+C)", vim.log.levels.INFO, { title = "Claude" })
    end
    if not focused then
      vim.api.nvim_ui_send("\a")
    end
  end)
  return ""
end

function M.setup()
  local group = vim.api.nvim_create_augroup("claude_extras", { clear = true })
  vim.api.nvim_create_autocmd({ "FocusGained", "FocusLost" }, {
    group = group,
    callback = function(ev)
      focused = ev.event == "FocusGained"
    end,
  })

  -- Show Claude's edits as they happen, whichever window you are in. Only
  -- while Claude runs, and never while you type or use the command line.
  local timer = assert(vim.uv.new_timer())
  timer:start(
    2000,
    2000,
    vim.schedule_wrap(function()
      local mode = vim.api.nvim_get_mode().mode
      if not mode:find("^[nt]") or vim.fn.getcmdwintype() ~= "" then
        return
      end
      local ok, buf = pcall(function()
        return terminal().get_active_terminal_bufnr()
      end)
      if ok and buf then
        vim.cmd("silent! checktime")
      end
    end)
  )
end

return M
