# vimrc

My personal [Neovim](https://neovim.io/) configuration, written in Lua and
built mostly on Neovim's built-in features.

## Features

 * plugins managed by the built-in `vim.pack`
 * LSP via `vim.lsp.config`/`vim.lsp.enable` for any installed server (clangd,
   gopls, lua-language-server, pyright, rust-analyzer, texlab, …)
 * built-in completion with `'autocomplete'` and LSP completion
 * Treesitter highlighting, folding and indentation with
   [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
 * [gruvbox](https://github.com/ellisonleao/gruvbox.nvim) color scheme and
   [lualine](https://github.com/nvim-lualine/lualine.nvim) status line
 * [gitsigns](https://github.com/lewis6991/gitsigns.nvim) and
   [vim-fugitive](https://github.com/tpope/vim-fugitive) for Git
 * [easy-align](https://github.com/junegunn/vim-easy-align),
   [vim-surround](https://github.com/tpope/vim-surround),
   [nvim-autopairs](https://github.com/windwp/nvim-autopairs),
   [fzf-lua](https://github.com/ibhagwan/fzf-lua),
   [vim-pandoc](https://github.com/vim-pandoc/vim-pandoc) and more
 * [zen-mode](https://github.com/folke/zen-mode.nvim) for distraction-free editing

EditorConfig support is built into Neovim.

## Extras

It has syntax support for:

 * BNF and EBNF
 * Brainfuck
 * Genie and Vala
 * Nextflow (via the Groovy Treesitter parser)
 * OCL

![Preview](https://raw.githubusercontent.com/arteymix/vimrc/master/preview.png)

## Keybindings

The leader key is `<Space>`. `<leader>fk` searches all keybindings.

### General

| Key                                             | Action                                                      |
| ----------------------------------------------- | ----------------------------------------------------------- |
| `<leader>w` / `<leader>x` / `<leader>q`         | Write / write and quit / quit                               |
| `<leader>s` / `<leader>vs`                      | Horizontal / vertical split                                 |
| `<leader>h` `<leader>j` `<leader>k` `<leader>l` | Move to the split on the left / below / above / right       |
| `<leader>d`                                     | Delete the current buffer (`]b` / `[b` for next / previous) |
| `<leader>y{motion}` / `<leader>p`               | Yank to / paste from the system clipboard                   |
| `<leader>mm` / `<leader>mt` / `<leader>mc`      | `:make` / `:make test` / `:make clean`                      |
| `<leader>z`                                     | Toggle zen mode                                             |
| `<Enter>` (visual)                              | EasyAlign                                                   |
| `<Esc>` (terminal)                              | Leave terminal mode                                         |

### Find (fzf-lua)

| Key          | Action                         |
| ------------ | ------------------------------ |
| `<leader>ff` | Files                          |
| `<leader>fb` | Buffers                        |
| `<leader>fg` | Live grep                      |
| `<leader>fw` | Grep the word under the cursor |
| `<leader>fo` | Recent files                   |
| `<leader>fr` | Resume the last picker         |
| `<leader>fs` | LSP document symbols           |
| `<leader>fd` | Document diagnostics           |
| `<leader>fh` | Help tags                      |
| `<leader>fk` | Keymaps                        |

### LSP

Neovim's default `grn` (rename), `gra` (code action), `grr` (references),
`gri` (implementation), `grt` (type definition), `gO` (document symbols) and
`K` (hover) are available, plus:

| Key                  | Action                                                                  |
| -------------------- | ----------------------------------------------------------------------- |
| `gd` / `gD`          | Go to definition / declaration                                          |
| `<leader>=`          | Format the buffer or selection                                          |
| `=` / `==`           | Format a motion / line with LSP if the server supports range formatting |
| `<C-Space>` (insert) | Trigger LSP completion                                                  |

### Git (gitsigns)

| Key                         | Action                                         |
| --------------------------- | ---------------------------------------------- |
| `]c` / `[c`                 | Next / previous hunk                           |
| `<leader>gs` / `<leader>gr` | Stage / reset the hunk                         |
| `<leader>gp`                | Preview the hunk                               |
| `<leader>gb`                | Blame the current line                         |
| `ih`                        | Hunk text object (operator-pending and visual) |

### Pandoc (Markdown buffers)

| Key          | Action                                    |
| ------------ | ----------------------------------------- |
| `<leader>Pp` | Export to PDF                             |
| `<leader>Pt` | Export to LaTeX                           |
| `<leader>Pb` | Export to a Beamer presentation (XeLaTeX) |
| `<leader>Pl` | Export to PDF with the `letter` template  |

## Installation

Requires Neovim 0.12 or later.

1. Clone the repository directly as your new `~/.config/nvim` folder:

   ```bash
   git clone https://github.com/arteymix/vimrc.git ~/.config/nvim
   ```

2. Start `nvim`; missing plugins are installed automatically. Update them with
   `:lua vim.pack.update()`.

3. Pull often :)
