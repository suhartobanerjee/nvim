# Neovim Config

This is my personal Neovim configuration. The plugins are installed using the latest vim.pack, making the setup as lean as possible. The installed plugins are:

1. _Fzf_ fuzzy search.
2. _Treesitter_.
3. _Fugitive_ Git Wrapper.
4. _Nvim-R_ to make (Neo)Vim an R IDE!
5. _Lualine_ to have a light and efficient tabline
    5.1 _Web devicons_.
6. _Vim slime_ to send chunk to python interactive session.
7. _Catpuccin_ for a nice cozy colorscheme.

For cluster use, I download the latest binaries from nvim github releases and put them in a bin folder in work. Make sure this folder is in your path!

It has all my remaps within the `./lua/remaps/` folder within lua folder, one file for each of the plugin and a global editor one. Same goes for options, contained in `./lua/opts/` folder. LSP settings are within `./lua/lsp/` folder, that are configured with the default lsp client of nvim, with no added plugins.
