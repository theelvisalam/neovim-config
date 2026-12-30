-- Windows Smart App Control blocks some of the locally built syntax parsers.
-- Neovim then raises an error for every file of that type. Use the copy that
-- comes with Neovim when Windows allows it (Markdown, Lua, help); otherwise treat
-- the parser as not installed, so the file opens with the built-in highlighting.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      local add = vim.treesitter.language.add
      local blocked = {} ---@type table<string, string>
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.treesitter.language.add = function(lang, opts)
        if blocked[lang] then
          return nil, blocked[lang]
        end
        local ok, res, err = pcall(add, lang, opts)
        if ok then
          return res, err
        end
        if tostring(res):find("Application Control", 1, true) then
          for _, path in ipairs(vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", true)) do
            local loaded, found = pcall(add, lang, { path = path })
            if loaded and found then
              return found
            end
          end
          blocked[lang] = tostring(res)
          return nil, blocked[lang]
        end
        error(res, 0)
      end

      local have = LazyVim.treesitter.have
      ---@diagnostic disable-next-line: duplicate-set-field
      LazyVim.treesitter.have = function(what, query)
        local ft = type(what) == "string" and what or vim.bo[what or 0].filetype
        local lang = vim.treesitter.language.get_lang(ft)
        if lang then
          vim.treesitter.language.add(lang)
          if blocked[lang] then
            return false
          end
        end
        return have(what, query)
      end
    end,
  },
}
