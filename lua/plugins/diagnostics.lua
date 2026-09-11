return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        underline = true,
        virtual_text = {
          spacing = 4,
          prefix = "●",
        },
      },
    },
  },
}
