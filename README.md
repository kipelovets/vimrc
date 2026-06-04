# .vimrc

This is a combination of my old VIM settings and newly created NeoVim config 

# neovim

`nvim` folder is supposed to be linked to `~/.config/nvim`

Requirements:

```
brew tap homebrew/cask-fonts
brew install --cask font-fira-code-nerd-font
```

## Windows

Config should be linked to `~/AppData/Local/nvim`


```
scoop bucket add nerd-fonts
scoop install neovim neovide ripgrep zig FiraCode-NF-Mono 
# for python
scoop install python
```

# Features

## Directories / Projects

| Plugin                 | Main mappings |
|------------------------|---------------|
| alpha                  |               |
| telescope-project      | <leader>fp    |
| telescope-file-browser | <leader>fd    |
| ?session               |               |
|                        |               |

## Navigation

| Plugin      | Main mappings          |
|-------------|------------------------|
| NvimTree    | <leader>t              |
| Telescope   | <d-p>, <d-f>           |
| marks       | m:, <leader>fm         |
| haunt       | <leader>ha, <leader>hl |
| highlighter | <cr>, [<cr>, f<del>    |
|             |                        |


## Language features

symbols-outline
refactoring

## Workflow

Neogit
Fugitive
Neorepl
Neotest

## UX

smartq

## Vim

Lazy
Mason

# Decision log

## PHP Language server

✅❌

| LSP                 | diagnostic | goto | symbols | refactoring | formatting | problems                         |
|---------------------|------------|------|---------|-------------|------------|----------------------------------|
| psalm               | ✅         | ✅   | ❌      | ❌          |            |                                  |
| intellephense       | ✅         | ✅   | ✅      | 💰          | ✅         | incorrect parent class detection |
| phpactor            | ✅         | ✅   | ✅      | ✅          | ❌         |                                  |
| php-language-server | ✅         | ✅   | ✅      | ❌          | ❌         | not supported since 2018         |
| serenata            | ✅         | ✅   | ✅      | ✅          | ❌         | not supported for 1 year         |
|                     |            |      |         |             |            |                                  |


# Colors

https://vimcolorschemes.com/
https://dotfyle.com/neovim/colorscheme/trending

# Colors evaluation

aura-soft-dark-soft-text - diff not visible in neogit
