vim.pack.add({
    {
        src = 'https://github.com/nvim-mini/mini.nvim',
        version = 'v0.17.0'
    },
    { 
        src = 'https://github.com/neovim/nvim-lspconfig',
        version = 'v2.8.0'
    },
    {
	src = "https://github.com/neanias/everforest-nvim",
	version = "d127f25b85a8ba2dab941d05bf60e619e2dee15b"
    }
})

require('mini.pick').setup()
require('mini.completion').setup()
require('mini.icons').setup()
require('mini.tabline').setup()
require('mini.bufremove').setup()
require('mini.files').setup()

require("everforest").setup({})
vim.cmd([[colorscheme everforest]])
