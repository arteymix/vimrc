if vim.fn.has('nvim-0.12') == 0 then
    vim.api.nvim_echo({ { 'This config requires Neovim 0.12 or later', 'ErrorMsg' } }, true, {})
    return
end

-- set leader before plugins load so their <leader> mappings use it
vim.g.mapleader = ' '

local gh = function(x) return 'https://github.com/' .. x end

local plugins = {
    gh('Chiel92/vim-autoformat'),
    gh('EinfachToll/DidYouMean'),
    gh('GrAndSE/genie-script-vim-syntax'),
    gh('airblade/vim-gitgutter'),
    gh('arrufat/vala.vim'),
    gh('arteymix/vim-ocl'),
    gh('ctrlpvim/ctrlp.vim'),
    gh('ellisonleao/gruvbox.nvim'),
    gh('junegunn/goyo.vim'),
    gh('junegunn/vim-easy-align'),
    gh('kchmck/vim-coffee-script'),
    gh('krisajenkins/vim-pipe'),
    gh('majutsushi/tagbar'),
    gh('mustache/vim-mustache-handlebars'),
    gh('nathanaelkane/vim-indent-guides'),
    gh('neovim/nvim-lspconfig'),
    gh('nvim-lualine/lualine.nvim'),
    gh('nvim-tree/nvim-web-devicons'),
    gh('nvim-treesitter/nvim-treesitter'),
    gh('tmsvg/pear-tree'),
    gh('tpope/vim-fugitive'),
    gh('tpope/vim-surround'),
    gh('vim-pandoc/vim-pandoc'),
    gh('vim-scripts/brainfuck-syntax'),
    gh('vim-scripts/loremipsum'),
}

vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('user_pack_hooks', { clear = true }),
    callback = function(ev)
        if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
            if not ev.data.active then
                vim.cmd.packadd('nvim-treesitter')
            end
            vim.cmd('TSUpdate')
        end
    end,
})

vim.pack.add(plugins)

-- treesitter
local ts_parsers = {
    'bash', 'c', 'cpp', 'css', 'groovy', 'html', 'java', 'javascript',
    'json', 'liquid', 'lua', 'markdown', 'markdown_inline', 'meson',
    'python', 'query', 'rust', 'twig', 'typescript', 'vala', 'vim',
    'vimdoc', 'yaml',
}
require('nvim-treesitter').install(ts_parsers)

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
    callback = function(ev)
        if pcall(vim.treesitter.start, ev.buf) then
            vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            vim.wo[0][0].foldmethod = 'expr'
        end
    end,
})

-- diagnostics & built-in LSP
vim.diagnostic.config({
    severity_sort = true,
    virtual_text = true,
    float = { border = 'rounded' },
})

vim.lsp.config('lua_ls', {
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
            },
        },
    },
})

local lsp_servers = {
    clangd = 'clangd',
    gopls = 'gopls',
    lua_ls = 'lua-language-server',
    marksman = 'marksman',
    pylsp = 'pylsp',
    pyright = 'pyright-langserver',
    rust_analyzer = 'rust-analyzer',
    texlab = 'texlab',
    ts_ls = 'typescript-language-server',
    vala_ls = 'vala-language-server',
}

for server, bin in pairs(lsp_servers) do
    -- prefer pyright over pylsp when both are available
    local superseded = server == 'pylsp' and vim.fn.executable(lsp_servers.pyright) == 1
    if vim.fn.executable(bin) == 1 and not superseded then
        vim.lsp.enable(server)
    end
end

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('user_lsp_attach', { clear = true }),
    callback = function(ev)
        local opts = { buffer = ev.buf }
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
        vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method('textDocument/completion') then
            -- the 'autocomplete' option triggers the menu instead
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
            vim.keymap.set('i', '<C-Space>', vim.lsp.completion.get, opts)
        end
    end,
})

-- completion
vim.opt.autocomplete = true
vim.opt.complete = { 'o^10', '.^5', 'w^5', 'b^5', 'u^5' }
vim.opt.completeopt = { 'menuone', 'noinsert', 'noselect', 'popup', 'fuzzy' }

-- coding
vim.opt.mouse=''
vim.opt.showmatch=true          -- highlight matching parenthesis, brace, ...
vim.opt.number=true             -- show line numbers
vim.opt.relativenumber=true
vim.opt.wrap=false              -- breaks long lines based on textwidth
vim.opt.cursorline=true         -- highlight current line
vim.opt.breakindent=true        -- preserve indentation when breaking long lines
vim.opt.list=true               -- show invisible characters
vim.opt.splitbelow=true
vim.opt.splitright=true
vim.opt.cinoptions:append("(0")
vim.opt.cinkeys:remove("0#")
-- vim.cmd("set smarttab")
vim.opt.spell=true
vim.opt.inccommand='nosplit'

-- style
vim.opt.termguicolors = true
vim.opt.background = 'dark'
require('gruvbox').setup({
    transparent_mode = true,
    italic = {
        strings = false,
        emphasis = false,
        comments = false,
        operators = false,
        folds = false,
    },
})
vim.cmd.colorscheme('gruvbox')
require('lualine').setup({
    tabline = {
        lualine_a = { 'buffers' },
        lualine_z = { 'tabs' },
    }
})

-- misc & performance
vim.opt.foldenable=false -- fold initially opened


-- splits navigation
vim.keymap.set("n", "<leader>s", ":split<return>")
vim.keymap.set("n", "<leader>vs", ":vsplit<return>")
vim.keymap.set("n", "<leader>h", "<C-W><C-H>")
vim.keymap.set("n", "<leader>j", "<C-W><C-J>")
vim.keymap.set("n", "<leader>k", "<C-W><C-K>")
vim.keymap.set("n", "<leader>l", "<C-W><C-L>")

vim.keymap.set("n", "<leader>b", ":b<space>")
vim.keymap.set("n", "<leader>bn", ":bnext<return>")
vim.keymap.set("n", "<leader>bp", ":bprevious<return>")
vim.keymap.set("n", "<leader>bd", ":bdelete<return>")

-- yank & paste from system clipboard
vim.keymap.set("n", "<leader>y", "\"+y")
vim.keymap.set("n", "<leader>p", "\"+p")

-- shortcuts
vim.keymap.set("n", "<leader>w",":w<return>")
vim.keymap.set("n", "<leader>wq",":wq<return>")
vim.keymap.set("n", "<leader>q",":q<return>")
vim.keymap.set("n", "<leader>m",":make<return>")
vim.keymap.set("n", "<leader>t",":make test<return>")
vim.keymap.set("n", "<leader>c",":make clean<return>")
vim.keymap.set("n", "<leader>pt", ":Pandoc tex<return>")
vim.keymap.set("n", "<leader>pb", ":Pandoc beamer --pdf-engine xelatex<return>")
vim.keymap.set("n", "<leader>pp", ":Pandoc pdf<return>")
vim.keymap.set("n", "<leader>pl", ":Pandoc --template=letter pdf<return>")

-- terminal mode
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>")

-- file detection
vim.cmd("autocmd BufNewFile,BufRead wscript* set filetype=python")
vim.cmd("autocmd BufNewFile,BufRead *.cl set filetype=c")

-- EasyAlign interactive mode
vim.keymap.set("v", "<Enter>", "<Plug>(EasyAlign)")

-- this plugin remaps a bunch of keys starting by '<leader>h' which interferes
-- with split navigation
vim.g['gitgutter_map_keys'] = false
vim.g['pandoc#syntax#codeblocks#embeds#langs'] = {'java', 'python', 'vala'}
vim.g['loaded_ruby_provider'] = 0
vim.g['loaded_node_provider'] = 0
vim.g['loaded_perl_provider'] = 0
