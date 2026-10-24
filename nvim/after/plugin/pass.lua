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

    -- pass names the tempfile "<rand>-<entry-path-with-dashes>.txt"; env/*
    -- entries are KEY=value shells, so set sh highlighting without a
    -- modeline inside each entry. scheduled: builtin .txt detection runs
    -- after VimEnter and would overwrite an immediate set.
    vim.schedule(function()
      if vim.fn.expand("%:t"):match("%-env%-") then
        vim.bo.filetype = "sh"
      end
    end)
  end,
})
