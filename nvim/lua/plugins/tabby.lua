local SEP_LEFT = "" -- U+E0BA
local SEP_RIGHT = "" -- U+E0BC
local ICON_HEAD = " " -- U+E7C5
-- local ICON_CLOSE = "" -- U+F00D
local ICON_ACTIVE = "󰄗" -- U+F192
local ICON_INACTIVE = "󰄱" -- U+F01A3

local theme = {
  fill = "TabLineFill",
  head = "TabLine",
  current_tab = "TabLineSel",
  tab = "TabLine",
}

local function head(line)
  return {
    { " " .. ICON_HEAD .. " ", hl = theme.head },
    line.sep(SEP_RIGHT, theme.head, theme.fill),
  }
end

local function tab_node(line, tab)
  local hl = tab.is_current() and theme.current_tab or theme.tab
  return {
    line.sep(SEP_LEFT, hl, theme.fill),
    tab.in_jump_mode() and tab.jump_key() or {
      tab.is_current() and ICON_ACTIVE or ICON_INACTIVE,
      tab.number(),
      margin = " ",
    },
    tab.name(),
    -- tab.close_btn(ICON_CLOSE),
    line.sep(SEP_RIGHT, hl, theme.fill),
    hl = hl,
    margin = " ",
  }
end

return {
  "nanozuki/tabby.nvim",
  event = "VeryLazy",
  keys = {
    {
      "<leader><leader>r",
      function()
        vim.ui.input({ prompt = "Tab name: " }, function(name)
          if name then
            require("tabby.feature.tab_name").set(0, name)
          end
        end)
      end,
      desc = "Rename tab",
    },
    { "<leader>t", "<cmd>tabe<cr>", desc = "Open tab" },
    { "<leader><leader>t", "<cmd>tabclose<cr>", desc = "Close tab" },
    { "<leader>h", "gT", desc = "Previous tab" },
    { "<leader>l", "gt", desc = "Next tab" },
    { "<leader>1", "<cmd>1tabnext<cr>", desc = "Go to tab 1" },
    { "<leader>2", "<cmd>2tabnext<cr>", desc = "Go to tab 2" },
    { "<leader>3", "<cmd>3tabnext<cr>", desc = "Go to tab 3" },
    { "<leader>4", "<cmd>4tabnext<cr>", desc = "Go to tab 4" },
    { "<leader>5", "<cmd>5tabnext<cr>", desc = "Go to tab 5" },
    { "<leader>6", "<cmd>6tabnext<cr>", desc = "Go to tab 6" },
    { "<leader>7", "<cmd>7tabnext<cr>", desc = "Go to tab 7" },
    { "<leader>8", "<cmd>8tabnext<cr>", desc = "Go to tab 8" },
    { "<leader>9", "<cmd>9tabnext<cr>", desc = "Go to tab 9" },
  },
  opts = {
    line = function(line)
      return {
        head(line),
        line.tabs().foreach(function(tab)
          return tab_node(line, tab)
        end),
        hl = theme.fill,
      }
    end,
  },
}
