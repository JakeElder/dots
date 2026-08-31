return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    picker = {
      enabled = true,
      layout = { preset = "telescope" },
      actions = {
        yank_path = function(picker, item)
          local path = item and (item.file or item.text)
          if not path then
            return
          end
          picker:close()
          vim.fn.setreg("+", path)
          vim.notify("Copied: " .. path)
        end,
      },
      win = {
        input = {
          keys = {
            ["<C-y>"] = { "yank_path", mode = { "i", "n" } },
          },
        },
      },
      sources = {
        files = { hidden = true },
        grep = { hidden = true },
        buffers = {
          win = {
            input = {
              keys = {
                ["<C-d>"] = { "bufdelete", mode = { "i", "n" } },
              },
            },
          },
        },
      },
    },
  },
  keys = {
    {
      "<CR>",
      function()
        if vim.bo.buftype ~= "" then
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, false, true), "n", false)
        else
          Snacks.picker.files()
        end
      end,
      desc = "Find files",
    },
    {
      "<leader>g",
      function()
        Snacks.picker.grep()
      end,
      desc = "Live grep",
    },
    {
      "<leader>b",
      function()
        Snacks.picker.buffers()
      end,
      desc = "Buffers",
    },
    {
      "<leader>K",
      function()
        Snacks.picker.keymaps()
      end,
      desc = "Keymaps",
    },
    {
      "<leader>s",
      function()
        Snacks.picker.lsp_symbols({ filter = { default = true } })
      end,
      desc = "Document symbols",
    },
    {
      "<leader>m",
      function()
        require("layouts").pick()
      end,
      desc = "Module layout (story|tsx|css)",
    },
    {
      "<leader>S",
      function()
        Snacks.picker.lsp_workspace_symbols()
      end,
      desc = "Workspace symbols",
    },
    {
      "<leader>:",
      function()
        Snacks.picker.command_history()
      end,
      desc = "Command history",
    },
  },
}
