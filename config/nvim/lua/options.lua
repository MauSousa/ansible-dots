vim.opt.clipboard = "unnamedplus"
vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.signcolumn = "yes"
vim.opt.undofile = true
vim.opt.autoread = true
vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.swapfile = false

vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.highlight.on_yank()
    end,
})
