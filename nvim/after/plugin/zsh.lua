-- zsh edit-command-line (^G) opens nvim on a /tmp/zsh* fragment buffer;
-- shfmt rewrites partial command lines, so format-on-save stays off
vim.api.nvim_create_autocmd("FileType", {
  pattern = "zsh",
  callback = function(args)
    if vim.api.nvim_buf_get_name(args.buf):match("^/tmp/zsh") then
      vim.b[args.buf].format_on_save_disabled = true
    end
  end,
})
