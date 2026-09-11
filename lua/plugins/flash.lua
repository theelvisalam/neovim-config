return {
  {
    "folke/flash.nvim",
    opts = {},
    config = function(_, opts)
      require("flash").setup(opts)
      vim.api.nvim_set_hl(0, "FlashLabel", { fg = "#282828", bg = "#8ec07c", bold = true })
    end,
  },
}
