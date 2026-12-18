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

## Usage

| Keys | What it does |
|---|---|
| `gx` | Open the first openable thing on the current line |
| `{Visual}gx` | Open the first openable thing in the selection |
| `gX{motion}` | Open the first openable thing covered by a motion or text object, e.g. `gXi"`, `gXi(`, `gXiW` (repeatable with `.`) |
| `gXX` | Like `gx`, but takes a count: `3gXX` looks at three lines |

`gx` looks at the whole line, not just the text under the cursor. If it picks
the wrong thing, select exactly what you want and press `gx`, or use `gX` with
a text object.

### What can be opened

Checked in this order, most specific first, so a `#123` inside a URL opens the
URL rather than an issue:

| Kind | Example | Opens |
|---|---|---|
| URL | `https://example.com` | in your browser, via `:Open` |
| Markdown reference link | `[text][ref]` | the URL from the matching `[ref]: https://…` line |
| Email | `me@example.com` | a `mailto:` link |
| DOI | `10.21105/joss.03362` | via doi.org |
| GitHub issue/PR | `owner/repo#123` | on github.com |
| Issue/PR | `#123` | on the current repo's `origin` remote |
| File or directory | `doc/`, `~/notes.md` | with `:edit` (directories open in your file explorer) |
| Git commit | `d676b69c` | with fugitive's `:Gedit` if installed, otherwise `git show` in a split |

Files are only opened if they exist (relative paths are relative to `:pwd`),
and commits only if git recognises them.

### Custom handlers

Add your own kinds of targets with `g:smartgx_handlers`. They're checked before
the built-in ones, so they can override them too:

```vim
let g:smartgx_handlers = [
      \ {'name': 'ticket',
      \  'pattern': '\v<PROJ-\d+>',
      \  'resolve': {m -> 'Open https://jira.example.com/browse/' .. m}},
      \ ]
```

`resolve` gets the matched text and returns an Ex command to run, a Funcref to
call, or `v:false` to skip the match.

### Different keys

The defaults are only set if you haven't mapped the plugin's `<Plug>`
mappings yourself:

```vim
nmap <leader>o <Plug>Smartgx;
xmap <leader>o <Plug>SmartgxVisual;
nmap <leader>O <Plug>SmartgxOp;
```

See `:help smartgx` for the full documentation.
