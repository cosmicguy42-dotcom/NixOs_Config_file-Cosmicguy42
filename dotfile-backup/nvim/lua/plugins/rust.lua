return {
  -- 1. Ensure Rust & RON Treesitter parsers are installed
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "rust",
        "ron",
      },
    },
  },

  -- 2. Use system/devshell rust-analyzer on NixOS (skip Mason binary download)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {
          mason = false,
        },
      },
    },
  },

  -- 3. Make Rust `let` and keywords blue in TokyoNight (and any other colorscheme)
  {
    "folke/tokyonight.nvim",
    opts = {
      on_highlights = function(hl, c)
        local blue = c.blue or "#7aa2f7"
        hl["@keyword.rust"] = { fg = blue, italic = true }
        hl["@keyword.storage.rust"] = { fg = blue, italic = true }
        hl["@lsp.type.keyword.rust"] = { fg = blue, italic = true }
        hl["rustKeyword"] = { fg = blue, italic = true }
        hl["rustStorage"] = { fg = blue }
      end,
    },
  },
}
