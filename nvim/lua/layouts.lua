-- Component layout picker: replaces the current tab's windows with a 3-way
-- split (story | component | css module) driven by .projections.json.
-- <c-t> opens the trio in a new tab named after the component.
-- Entries with "type": "component" define the trio: the globbed file is the
-- component; its "alternate" paths ending in .stories. and .module.css are the
-- sides. Globs use vim semantics ("*" is single-level, not projectionist's "**/*");
-- "{}" expands to the glob captures joined by "/", same as projectionist.
local M = {}

local function read_projections(root)
  local path = root .. "/.projections.json"
  if vim.fn.filereadable(path) == 0 then
    return nil, "no .projections.json at " .. root
  end
  local ok, projections = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  if not ok or type(projections) ~= "table" then
    return nil, "could not parse " .. path
  end
  return projections
end

---@return table[]|nil items, string|nil err
function M.collect(root)
  local projections, err = read_projections(root)
  if not projections then
    return nil, err
  end

  local items = {}
  for glob, spec in pairs(projections) do
    if type(spec) == "table" and spec.type == "component" then
      local first = glob:find("%*")
      local last = glob:match("^.*()%*")
      if first and last then
        local prefix, suffix = glob:sub(1, first - 1), glob:sub(last + 1)
        local abs_prefix = root .. "/" .. prefix
        for _, file in ipairs(vim.fn.glob(abs_prefix .. glob:sub(first), false, true)) do
          -- story files match the glob too; they are alternates, not components
          if not file:match("%.stories%.tsx$") then
            local captures = file:sub(#abs_prefix + 1, #file - #suffix)
            local alternates = spec.alternate or {}
            if type(alternates) == "string" then
              alternates = { alternates }
            end
            local story, css
            for _, alt in ipairs(alternates) do
              local expanded = alt:gsub("{}", captures)
              if expanded:find("%.stories%.") then
                story = root .. "/" .. expanded
              elseif expanded:find("%.module%.css") then
                css = root .. "/" .. expanded
              end
            end
            table.insert(items, {
              text = file:match("([^/]+)%.tsx$"),
              group = (prefix:gsub("/$", ""):match("([^/]+)$")),
              file = file, -- snacks previews this
              component = file,
              story = story,
              css = css,
            })
          end
        end
      end
    end
  end
  table.sort(items, function(a, b)
    return a.text < b.text
  end)
  return items
end

function M.open_trio(item)
  vim.cmd("only") -- enforce exactly the trio: close other windows in this tab
  vim.cmd("edit " .. vim.fn.fnameescape(item.component))
  if item.story then
    vim.cmd("topleft vsplit " .. vim.fn.fnameescape(item.story))
  end
  if item.css then
    vim.cmd("botright vsplit " .. vim.fn.fnameescape(item.css))
  end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w)) == item.component then
      vim.api.nvim_set_current_win(w)
      break
    end
  end
  vim.cmd("wincmd =")
end

local function open_in_tab(picker, item)
  picker:close()
  if not item then
    return
  end
  vim.cmd("tabnew")
  M.open_trio(item)
  pcall(function()
    require("tabby.feature.tab_name").set(0, item.text)
  end)
end

function M.pick()
  local root = vim.fs.root(0, ".projections.json") or vim.fn.getcwd()
  local items, err = M.collect(root)
  if not items then
    vim.notify(err, vim.log.levels.WARN)
    return
  end
  Snacks.picker.pick({
    title = "Components",
    items = items,
    format = function(item)
      return { { item.group .. "/", "Comment" }, { item.text } }
    end,
    confirm = function(picker, item)
      picker:close()
      if item then
        M.open_trio(item)
      end
    end,
    actions = { open_in_tab = open_in_tab },
    win = {
      input = { keys = { ["<c-t>"] = { "open_in_tab", mode = { "n", "i" } } } },
      list = { keys = { ["<c-t>"] = { "open_in_tab", mode = { "n", "i" } } } },
    },
  })
end

return M
