# `yet-another-smart-gx.vim`
A simple and extensible smart `gx` plugin for Vim/Neovim.

## Installation

### vim-plug

```vim
Plug 'itzmetanjim/yet-another-smart-gx.vim'
```

### Vundle

```vim
Plugin 'itzmetanjim/yet-another-smart-gx.vim'
```
### lazy.nvim
```lua
{ 'itzmetanjim/yet-another-smart-gx.vim' }
```

### Manual

**Vim**
```sh
git clone https://github.com/itzmetanjim/yet-another-smart-gx.vim \
  ~/.vim/pack/plugins/start/yet-another-smart-gx.vim
```

**Neovim**
```sh
git clone https://github.com/itzmetanjim/yet-another-smart-gx.vim \
  ~/.local/share/nvim/site/pack/plugins/start/yet-another-smart-gx.vim
```

**On Windows:** use `~/vimfiles/pack/...` for Vim, or `~/AppData/Local/nvim-data/site/pack/...` for Neovim.

Then run `:helptags ALL` once inside Vim/Neovim to generate the help tags, so `:help smartgx` works.

To update, `git pull` in that folder.
