vim.api.nvim_create_autocmd('PackChanged', { callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
        if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
        vim.cmd('TSUpdate')
    end
end })

require('nvim-treesitter').setup {
  -- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
  install_dir = vim.fn.stdpath('data') .. '/site'
}

require("nvim-treesitter").install {
	"python", "c", "cpp", "snakemake", "r", "rust", "lua", "typst"
}

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'python', "r", "snakemake", "cpp", "c", "cuda", "rust" , "lua"},
  callback = function() 
      vim.treesitter.start() 
  end
})

