-- Claude Code inside Neovim. The base keymaps come from the LazyVim extra
-- "ai.claudecode" (enabled in lazyvim.json); this file only adjusts them.
return {
  {
    "coder/claudecode.nvim",
    -- Start with Neovim, so a `claude` in another terminal can connect with /ide
    event = "VeryLazy",
    opts = {
      -- The hooks tell this Neovim when Claude is done or needs an answer
      terminal_cmd = ('claude --settings "%s/claude-hooks.json"'):format(vim.fs.normalize(vim.fn.stdpath("config"))),
      -- After sending a selection or file, go to Claude to type the question
      focus_after_send = true,
      terminal = {
        provider = "snacks",
        split_side = "right",
        split_width_percentage = 0.4,
        snacks_win_opts = {
          keys = {
            -- LazyVim uses these to switch windows, but Claude needs them
            -- (Ctrl+J is a new line). Ctrl+H still goes back to the code.
            nav_j = false,
            nav_k = false,
            nav_l = false,
          },
        },
      },
      diff_opts = {
        -- Review each proposed edit at full width in its own tab
        open_in_new_tab = true,
        hide_terminal_in_new_tab = true,
        on_new_file_reject = "close_window",
      },
    },
    keys = function(_, keys)
      -- Alt+1 to Alt+9 go to that Claude, from anywhere
      for id = 1, 9 do
        keys[#keys + 1] = {
          ("<A-%d>"):format(id),
          function()
            require("util.claude").show(id)
          end,
          mode = { "n", "x", "t" },
          desc = "Go to Claude " .. id,
        }
      end
      return vim.list_extend(keys, {
        {
          "<A-c>",
          function()
            require("util.claude").toggle()
          end,
          mode = { "n", "x", "t" },
          desc = "Jump to/from Claude",
        },
        {
          "<leader>an",
          function()
            require("util.claude").new()
          end,
          desc = "New Claude, same files",
        },
        {
          "<leader>aw",
          function()
            require("util.claude").new_worktree()
          end,
          desc = "New Claude, own worktree",
        },
        {
          "<leader>al",
          function()
            require("util.claude").pick()
          end,
          desc = "List running Claudes",
        },
        {
          "<leader>ap",
          function()
            require("util.claude").compose()
          end,
          mode = { "n", "x" },
          desc = "Write a prompt for Claude",
        },
        {
          "<leader>ax",
          function()
            require("util.claude").fix_diagnostics()
          end,
          desc = "Ask Claude to fix diagnostics",
        },
        {
          "<leader>a?",
          function()
            Snacks.picker.keymaps({
              title = "Claude Keys",
              transform = function(item)
                local lhs = item.item.lhs
                return lhs:find("^<M%-[c1-9]>$") ~= nil or (lhs:find("^ a.") or lhs:find("^<Space>a.")) ~= nil
              end,
            })
          end,
          desc = "Show Claude keys",
        },
        { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
        {
          "<leader>as",
          "<cmd>ClaudeCodeTreeAdd<cr>",
          desc = "Add file to Claude",
          ft = { "minifiles", "snacks_picker_list" },
        },
      })
    end,
    init = function()
      -- Claude installs to ~/.local/bin, which some terminals (Git Bash) don't
      -- have on PATH. Add it for this Neovim only.
      local bin = vim.fs.normalize("~/.local/bin")
      if vim.fn.executable("claude") == 0 and vim.fn.executable(bin .. "/claude") == 1 then
        local win = vim.fn.has("win32") == 1
        vim.env.PATH = (win and bin:gsub("/", "\\") or bin) .. (win and ";" or ":") .. vim.env.PATH
      end

      require("util.claude").setup()
    end,
  },
}
