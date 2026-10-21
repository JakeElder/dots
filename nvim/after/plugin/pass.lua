-- mirrors contrib/vim/redact_pass.vim from password-store: pass edit opens a
-- dedicated nvim on a plaintext tempfile; nothing may persist it to disk
local pattern = {
  "/dev/shm/pass.?*/?*.txt",
  (vim.env.TMPDIR or "/tmp") .. "/pass.?*/?*.txt",
  "/tmp/pass.?*/?*.txt",
  "/private/var/?*/pass.?*/?*.txt",
}

vim.api.nvim_create_autocmd("VimEnter", {
  pattern = pattern,
  callback = function()
    vim.opt.backup = false
    vim.opt.writebackup = false
    vim.opt.swapfile = false
    vim.opt.undofile = false
    vim.opt.shada = ""
    vim.notify("editing pass file: swap/undo/backup/shada disabled")
  end,
})
