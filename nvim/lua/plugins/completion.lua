return {
  "saghen/blink.cmp",
  version = "1.*",
  dependencies = { "L3MON4D3/LuaSnip" },
  event = "InsertEnter",
  opts = {
    keymap = {
      preset = "default",
      ["<C-n>"] = { "show", "select_next", "fallback" },
      ["<C-y>"] = {
        function(cmp)
          return cmp.select_and_accept({ force = true })
        end,
      },
      ["<Esc>"] = { "cancel", "fallback" },
      ["<Tab>"] = {
        "snippet_forward",
        function()
          if vim.fn.maparg("<Plug>(emmet-expand-abbr)", "i") ~= "" and vim.fn["emmet#isExpandable"]() == 1 then
            local keys = vim.api.nvim_replace_termcodes("<Plug>(emmet-expand-abbr)", true, true, true)
            vim.api.nvim_feedkeys(keys, "", true)
            return true
          end
          return false
        end,
        function(cmp)
          return cmp.accept({ force = true })
        end,
        "fallback",
      },
      ["<C-d>"] = { "scroll_documentation_down", "fallback" },
      ["<C-u>"] = { "scroll_documentation_up", "fallback" },
      ["<M-j>"] = { "scroll_documentation_down", "fallback" },
      ["<M-k>"] = { "scroll_documentation_up", "fallback" },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      providers = {
        path = {
          opts = { show_hidden_files_by_default = true },
        },
      },
    },
    snippets = { preset = "luasnip" },
    completion = {
      menu = {
        auto_show = false,
        draw = {
          columns = {
            { "kind_icon" },
            { "label", "label_description", gap = 1 },
            { "kind" },
            { "source_name" },
          },
        },
      },
      list = { selection = { preselect = true, auto_insert = true } },
    },
  },
}
