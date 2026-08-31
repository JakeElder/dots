return {
  "kylechui/nvim-surround",
  event = { "BufReadPre", "BufNewFile" },
  version = "*",
  init = function()
    vim.g.nvim_surround_no_mappings = true
  end,
  keys = {
    { "gs", "<Plug>(nvim-surround-normal)", mode = "n", desc = "Surround add" },
    { "gss", "<Plug>(nvim-surround-normal-cur)", mode = "n", desc = "Surround add line" },
    { "gS", "<Plug>(nvim-surround-normal-line)", mode = "n", desc = "Surround add (new lines)" },
    { "gSS", "<Plug>(nvim-surround-normal-cur-line)", mode = "n", desc = "Surround add line (new lines)" },
    { "ds", "<Plug>(nvim-surround-delete)", mode = "n", desc = "Surround delete" },
    { "cs", "<Plug>(nvim-surround-change)", mode = "n", desc = "Surround change" },
    { "gs", "<Plug>(nvim-surround-visual)", mode = "x", desc = "Surround selection" },
    { "gS", "<Plug>(nvim-surround-visual-line)", mode = "x", desc = "Surround selection (new lines)" },
  },
}
