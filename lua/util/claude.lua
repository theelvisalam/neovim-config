-- Extras for Claude Code in Neovim: several Claudes at once, live reload,
-- "Claude is done" alerts, a prompt window and "fix these diagnostics".
-- Keymaps are in plugins/claude.lua.
local M = {}

local focused = true -- is the terminal window Neovim runs in focused?
local draft ---@type string[]? prompt closed without sending

local function terminal()
  return require("claudecode.terminal")
end

-- Several Claudes ---------------------------------------------------------
-- Claude 1 belongs to claudecode.nvim: it sees your selection and shows edits
-- as diffs. Claudes 2 to 9 are plain terminals, not connected to the plugin,
-- because it sends every @mention to all the Claudes connected to it. They
-- share one split on the right, one showing at a time.

local extras = {} ---@type table<integer, snacks.win>
local current = 1 -- the Claude used last

---@param id integer
---@return integer? buf
local function buf_of(id)
  if id == 1 then
    return terminal().get_active_terminal_bufnr()
  end
  local term = extras[id]
  if term and term:buf_valid() then
    return term.buf
  end
  extras[id] = nil
end

---@param buf integer
---@return integer? id
local function id_of(buf)
  for id = 1, 9 do
    if buf_of(id) == buf then
      return id
    end
  end
end

---@param keep? integer the Claude that stays on screen
local function hide_others(keep)
  for id = 1, 9 do
    local buf = id ~= keep and buf_of(id)
    for _, win in ipairs(buf and vim.fn.win_findbuf(buf) or {}) do
      if #vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(win)) > 1 then
        vim.api.nvim_win_close(win, true)
      end
    end
  end
end

--- Show a Claude and go to it. Claude 1 starts if it isn't running.
---@param id integer
function M.show(id)
  if id ~= 1 and not buf_of(id) then
    return vim.notify(
      ("There is no Claude %d. Space a n starts a new one."):format(id),
      vim.log.levels.WARN,
      { title = "Claude" }
    )
  end
  hide_others(id)
  current = id
  if id == 1 then
    terminal().open()
  else
    extras[id]:show():focus()
    vim.cmd.startinsert()
  end
end

--- Go to the Claude used last, or hide it when you are in it.
function M.toggle()
  if not buf_of(current) then
    current = 1
  end
  if current ~= 1 and vim.api.nvim_get_current_buf() == buf_of(current) then
    extras[current]:hide()
  elseif current ~= 1 then
    M.show(current)
  else
    vim.cmd("ClaudeCodeFocus")
  end
end

--- Start another Claude. With a name it works in its own copy of the repo (a
--- git worktree in .claude/worktrees), so two Claudes never edit the same files.
---@param worktree? string
function M.new(worktree)
  local id
  for i = 2, 9 do
    if not buf_of(i) then
      id = i
      break
    end
  end
  if not id then
    return vim.notify("Claudes 2 to 9 are all running", vim.log.levels.WARN, { title = "Claude" })
  end
  local cmd = { "claude", "--settings", vim.fs.normalize(vim.fn.stdpath("config")) .. "/claude-hooks.json" }
  if worktree then
    vim.list_extend(cmd, { "--worktree", worktree, "--name", worktree })
  end
  hide_others()
  current = id
  extras[id] = Snacks.terminal.open(cmd, {
    count = id,
    env = { CLAUDE_NVIM_ID = tostring(id) },
    win = {
      position = "right",
      width = 0.4,
      bo = { filetype = "claudecode" },
      keys = { nav_j = false, nav_k = false, nav_l = false },
    },
  })
end

--- Ask for a name, then start a Claude in its own worktree.
function M.new_worktree()
  vim.ui.input({ prompt = "Name for this work (letters, numbers, dashes): " }, function(name)
    name = name and vim.trim(name):gsub("%s+", "-") or ""
    if name == "" then
      return
    end
    if not name:find("^%w[%w_-]*$") then
      return vim.notify("Use only letters, numbers and dashes", vim.log.levels.WARN, { title = "Claude" })
    end
    M.new(name)
  end)
end

--- Pick from the running Claudes.
function M.pick()
  local ids = vim.tbl_filter(buf_of, { 1, 2, 3, 4, 5, 6, 7, 8, 9 })
  if #ids == 0 then
    return vim.notify("No Claude is running", vim.log.levels.INFO, { title = "Claude" })
  end
  vim.ui.select(ids, {
    prompt = "Claudes",
    format_item = function(id)
      return ("%d  %s"):format(id, vim.b[buf_of(id)].term_title or "")
    end,
  }, function(id)
    if id then
      M.show(id)
    end
  end)
end

-- Prompts -----------------------------------------------------------------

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

--- Paste a prompt, then press Enter a moment later. Sent together, Claude can
--- take the Enter as part of the paste and leave the prompt unsent.
---@param buf integer?
---@param text string
local function submit(buf, text)
  local chan = buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].channel or 0
  if chan == 0 then
    return vim.notify("Claude has closed, so the prompt wasn't sent", vim.log.levels.WARN, { title = "Claude" })
  end
  vim.fn.chansend(chan, "\27[200~" .. text .. "\27[201~")
  vim.defer_fn(function()
    pcall(vim.fn.chansend, chan, "\r")
  end, 150)
end

--- Send a prompt to the Claude used last, starting Claude 1 when none runs.
---@param text string
function M.send(text)
  if current ~= 1 and buf_of(current) then
    M.show(current)
    return submit(buf_of(current), text)
  end
  current = 1
  hide_others(1)
  if terminal().get_active_terminal_bufnr() then
    terminal().open()
    return submit(terminal().get_active_terminal_bufnr(), text)
  end
  terminal().open()
  local tries = 0
  local function try()
    tries = tries + 1
    if require("claudecode").is_claude_connected() then
      -- Connected; give the prompt box a moment to draw
      vim.defer_fn(function()
        submit(terminal().get_active_terminal_bufnr(), text)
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
---@param id integer which Claude
function M.on_hook(event, id)
  vim.schedule(function()
    if focused and id_of(vim.api.nvim_get_current_buf()) == id then
      return
    end
    if event == "attention" then
      vim.notify(("Claude %d needs your answer (Alt+%d)"):format(id, id), vim.log.levels.WARN, { title = "Claude" })
    else
      vim.notify(("Claude %d is done (Alt+%d)"):format(id, id), vim.log.levels.INFO, { title = "Claude" })
    end
    if not focused then
      vim.api.nvim_ui_send("\a")
    end
  end)
  return ""
end

function M.setup()
  local group = vim.api.nvim_create_augroup("claude_extras", { clear = true })

  -- Claude reads its themes from ~/.claude. Put ours there on a new computer.
  local themes = vim.fs.normalize("~/.claude/themes")
  if not vim.uv.fs_stat(themes .. "/kanagawa-dragon.json") then
    vim.fn.mkdir(themes, "p")
    vim.uv.fs_copyfile(vim.fn.stdpath("config") .. "/claude-theme.json", themes .. "/kanagawa-dragon.json")
  end
  vim.api.nvim_create_autocmd({ "FocusGained", "FocusLost" }, {
    group = group,
    callback = function(ev)
      focused = ev.event == "FocusGained"
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "claudecode",
    callback = function(ev)
      -- Leave the prompt to read, search and copy the conversation. Unlike a
      -- double Esc, this sends Claude nothing, so it can't interrupt it.
      vim.keymap.set("t", "<C-q>", "<C-\\><C-n>", { buffer = ev.buf, desc = "Read the conversation" })
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buftype == "terminal" then
          vim.bo[ev.buf].scrollback = 100000
        end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(ev)
      if vim.bo[ev.buf].filetype == "claudecode" then
        current = id_of(ev.buf) or current
      end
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
      local ok, running = pcall(function()
        return vim.iter({ 1, 2, 3, 4, 5, 6, 7, 8, 9 }):any(buf_of)
      end)
      if ok and running then
        vim.cmd("silent! checktime")
      end
    end)
  )
end

return M
