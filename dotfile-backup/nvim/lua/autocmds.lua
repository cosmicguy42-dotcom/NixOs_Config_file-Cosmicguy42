require "nvchad.autocmds"

-- NvChad schedules colorify setup after initial BufEnter, so attach it to
-- buffers that were already opened on startup.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.schedule(function()
      local ok, colorify = pcall(require, "nvchad.colorify")
      if not ok then
        return
      end
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].buflisted then
          vim.api.nvim_win_call(win, function()
            colorify.attach(buf, "BufEnter")
          end)
        end
      end
    end)
  end,
})
