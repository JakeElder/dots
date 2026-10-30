return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  dependencies = {
    { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
  },
  config = function()
    vim.treesitter.language.register("bash", "zsh")
    vim.treesitter.language.register("markdown", "mdx")
    vim.filetype.add({ extension = { mdx = "mdx" } })
    vim.filetype.add({
      extension = {
        j2 = function(path, _buf)
          return vim.filetype.match({ filename = path:gsub("%.j2$", "") })
        end,
      },
    })

    require("nvim-treesitter").setup()

    require("nvim-treesitter").install({
      "lua",
      "javascript",
      "typescript",
      "tsx",
      "html",
      "css",
      "json",
      "yaml",
      "markdown",
      "markdown_inline",
      "bash",
      "git_config",
      "helm",
      "gotmpl",
      "terraform",
      "hcl",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        if pcall(vim.treesitter.start) then
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })

    -- textobjects
    require("nvim-treesitter-textobjects").setup({
      select = {
        lookahead = true,
        selection_modes = {
          ["@import.outer"] = "V",
          ["@export.outer"] = "V",
        },
      },
      move = {
        set_jumps = true,
      },
    })

    local ts_select = require("nvim-treesitter-textobjects.select")
    local function sel(lhs, query, desc, fallback)
      vim.keymap.set({ "x", "o" }, lhs, function()
        local queries = type(query) == "table" and query or { query }
        local lang = vim.treesitter.language.get_lang(vim.bo.filetype) or vim.bo.filetype
        local tq = vim.treesitter.query.get(lang, "textobjects")
        for _, q in ipairs(queries) do
          if tq and vim.list_contains(tq.captures, q:sub(2)) then
            return ts_select.select_textobject(q, "textobjects")
          end
        end
        if fallback then
          fallback()
        end
      end, { desc = desc })
    end

    sel("aa", "@assignment.outer", "Assignment")
    sel("ia", "@assignment.inner", "Assignment (inner)")
    sel("ag", "@argument.outer", "Argument")
    sel("iv", "@assignment.rhs", "Assignment value")
    sel("ik", "@assignment.lhs", "Assignment key")
    sel("ad", { "@type.outer", "@rule.outer" }, "Definition/Rule")
    sel("af", "@function.outer", "Function")
    sel("if", "@function.inner", "Function body")
    sel("ar", "@return.outer", "Return statement")
    sel("ir", "@return.inner", "Return value")
    sel("ac", "@call.outer", "Call")
    sel("ic", "@call.inner", "Call arguments")
    sel("a/", "@comment.outer", "Comment")
    sel("i/", "@comment.inner", "Comment content")
    sel("ah", "@heading.outer", "Heading")
    sel("a.", "@element.outer", "Element")
    sel("ax", "@regex.outer", "Regex")
    sel("ix", "@regex.inner", "Regex pattern")
    sel("al", "@loop.outer", "Loop")
    sel("il", "@loop.inner", "Loop body")
    sel("aq", "@string.outer", "Around string", function()
      require("various-textobjs").anyQuote("outer")
    end)
    sel("iq", "@string.inner", "Inside string", function()
      require("various-textobjs").anyQuote("inner")
    end)
    sel("in", "@number.inner", "Number")

    local ts_move = require("nvim-treesitter-textobjects.move")
    local function move_next(lhs, query, desc)
      vim.keymap.set({ "n", "x", "o" }, lhs, function()
        ts_move.goto_next_start(query, "textobjects")
      end, { desc = desc })
    end
    local function move_prev(lhs, query, desc)
      vim.keymap.set({ "n", "x", "o" }, lhs, function()
        ts_move.goto_previous_start(query, "textobjects")
      end, { desc = desc })
    end

    -- function
    move_next("]f", "@function.outer", "Next function")
    move_prev("[f", "@function.outer", "Previous function")

    -- assignment
    move_next("]a", "@assignment.outer", "Next assignment")
    move_prev("[a", "@assignment.outer", "Previous assignment")

    -- argument
    move_next("]g", "@argument.outer", "Next argument")
    move_prev("[g", "@argument.outer", "Previous argument")

    -- assignment key (lhs)
    move_next("]k", "@assignment.lhs", "Next key")
    move_prev("[k", "@assignment.lhs", "Previous key")

    -- assignment value (rhs)
    move_next("]v", "@assignment.rhs", "Next value")
    move_prev("[v", "@assignment.rhs", "Previous value")

    -- type definition / css rule
    move_next("]d", { "@type.outer", "@rule.outer" }, "Next definition")
    move_prev("[d", { "@type.outer", "@rule.outer" }, "Previous definition")

    -- return statement
    move_next("]r", "@return.outer", "Next return")
    move_prev("[r", "@return.outer", "Previous return")

    -- function call
    move_next("]c", "@call.outer", "Next call")
    move_prev("[c", "@call.outer", "Previous call")

    -- comment
    move_next("]/", "@comment.outer", "Next comment")
    move_prev("[/", "@comment.outer", "Previous comment")

    -- import
    move_next("]i", "@import.outer", "Next import")
    move_prev("[i", "@import.outer", "Previous import")

    -- export
    move_next("]e", "@export.outer", "Next export")
    move_prev("[e", "@export.outer", "Previous export")

    -- heading (markdown)
    move_next("]h", "@heading.outer", "Next heading")
    move_prev("[h", "@heading.outer", "Previous heading")

    -- element (yaml/json)
    move_next("].", "@element.outer", "Next element")
    move_prev("[.", "@element.outer", "Previous element")

    -- loop
    move_next("]l", "@loop.outer", "Next loop")
    move_prev("[l", "@loop.outer", "Previous loop")

    -- conditional (b for branch)
    move_next("]b", "@conditional.outer", "Next conditional")
    move_prev("[b", "@conditional.outer", "Previous conditional")

    -- string
    move_next("]q", "@string.outer", "Next string")
    move_prev("[q", "@string.outer", "Previous string")

    -- regex
    move_next("]x", "@regex.outer", "Next regex")
    move_prev("[x", "@regex.outer", "Previous regex")

    -- tag (html/xml)
    move_next("]t", "@tag", "Next tag")
    move_prev("[t", "@tag", "Previous tag")

    -- parameter
    move_next("]p", "@parameter.outer", "Next parameter")
    move_prev("[p", "@parameter.outer", "Previous parameter")
    -- number
    move_next("]n", "@number.inner", "Next number")
    move_prev("[n", "@number.inner", "Previous number")

    local ts_repeat = require("nvim-treesitter-textobjects.repeatable_move")
    vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat.repeat_last_move)
    vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat.repeat_last_move_opposite)
    vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat.builtin_f_expr, { expr = true })
    vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat.builtin_F_expr, { expr = true })
    vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat.builtin_t_expr, { expr = true })
    vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat.builtin_T_expr, { expr = true })

    local next_non_ascii = ts_repeat.make_repeatable_move(function()
      vim.fn.search("[^\\x00-\\x7F]", "W")
    end)
    local prev_non_ascii = ts_repeat.make_repeatable_move(function()
      vim.fn.search("[^\\x00-\\x7F]", "bW")
    end)

    -- unicode chars
    vim.keymap.set({ "n", "x", "o" }, "]u", next_non_ascii, { desc = "Next non-ASCII", silent = true })
    vim.keymap.set({ "n", "x", "o" }, "[u", prev_non_ascii, { desc = "Prev non-ASCII", silent = true })
  end,
}
