if vim.fn.has('nvim-0.12') == 0 then
    vim.api.nvim_echo({ { 'This config requires Neovim 0.12 or later', 'ErrorMsg' } }, true, {})
    return
end

-- set leader before plugins load so their <leader> mappings use it
vim.g.mapleader = ' '

local gh = function(x) return 'https://github.com/' .. x end

local plugins = {
    gh('GrAndSE/genie-script-vim-syntax'),
    gh('arrufat/vala.vim'),
    gh('arteymix/vim-ocl'),
    gh('ellisonleao/gruvbox.nvim'),
    gh('folke/zen-mode.nvim'),
    gh('ibhagwan/fzf-lua'),
    gh('junegunn/vim-easy-align'),
    gh('lewis6991/gitsigns.nvim'),
    gh('neovim/nvim-lspconfig'),
    gh('nvim-lualine/lualine.nvim'),
    gh('nvim-tree/nvim-web-devicons'),
    gh('nvim-treesitter/nvim-treesitter'),
    gh('tpope/vim-fugitive'),
    gh('tpope/vim-surround'),
    gh('vim-pandoc/vim-pandoc'),
    gh('vim-scripts/brainfuck-syntax'),
    gh('windwp/nvim-autopairs'),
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
    'bash', 'c', 'cpp', 'css', 'diff', 'dockerfile', 'git_config',
    'git_rebase', 'gitcommit', 'gitignore', 'go', 'gomod', 'gosum', 'gowork',
    'groovy', 'html', 'java', 'javadoc', 'javascript', 'jsdoc', 'json',
    'latex', 'liquid', 'lua', 'make', 'markdown', 'markdown_inline', 'meson',
    'printf', 'properties', 'python', 'query', 'regex', 'requirements',
    'rust', 'toml', 'tsx', 'twig', 'typescript', 'vala', 'vim', 'vimdoc',
    'xml', 'yaml',
}
require('nvim-treesitter').install(ts_parsers)

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
    callback = function(ev)
        if pcall(vim.treesitter.start, ev.buf) then
            vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            vim.wo[0][0].foldmethod = 'expr'
            -- keep the filetype's own indentexpr when there are no indent queries (e.g. vala)
            local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
            if vim.treesitter.query.get(lang, 'indents') then
                vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end
    end,
})

-- diagnostics & built-in LSP
vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { current_line = false },
    virtual_lines = { current_line = true },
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
        vim.keymap.set({ 'n', 'x' }, '<leader>=', vim.lsp.buf.format, opts)

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method('textDocument/completion') then
            -- the 'autocomplete' option triggers the menu instead
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
            vim.keymap.set('i', '<C-Space>', vim.lsp.completion.get, opts)
        end
        if client and client:supports_method('textDocument/rangeFormatting') then
            -- Neovim points 'formatexpr' at the server here, so make '=' format
            -- like 'gq' instead of only re-indenting
            vim.keymap.set({ 'n', 'x' }, '=', 'gq', opts)
            vim.keymap.set('n', '==', 'gqq', opts)
        end
        if client and client:supports_method('textDocument/inlayHint') then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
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
vim.opt.signcolumn='yes'      -- avoid text shifting when signs appear
vim.opt.undofile=true          -- persistent undo history
vim.opt.ignorecase=true
vim.opt.smartcase=true         -- case-sensitive search if it contains uppercase
vim.opt.updatetime=250
vim.opt.list=true               -- show invisible characters
vim.opt.listchars = { tab = '│ ', trail = '-', nbsp = '+' }

-- indent guides: one '│' per indentation level, sized by 'shiftwidth'
local function update_indent_guides()
    local width = vim.fn.shiftwidth()
    vim.opt_local.listchars:append({ leadmultispace = '│' .. string.rep(' ', width - 1) })
end
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
    group = vim.api.nvim_create_augroup('user_indent_guides', { clear = true }),
    callback = update_indent_guides,
})
vim.api.nvim_create_autocmd('OptionSet', {
    group = 'user_indent_guides',
    pattern = { 'shiftwidth', 'tabstop' },
    callback = update_indent_guides,
})
vim.opt.splitbelow=true
vim.opt.splitright=true
vim.opt.cinoptions:append("(0")
vim.opt.cinkeys:remove("0#")
vim.opt.spell=true

-- style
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

-- experimental message & cmdline UI
local ui2_ok, ui2 = pcall(require, 'vim._core.ui2')
if not ui2_ok then
    ui2_ok, ui2 = pcall(require, 'vim._extui') -- Neovim 0.12
end
if ui2_ok then
    ui2.enable({})
end

-- misc & performance
vim.opt.foldlevelstart=99 -- files open unfolded, but zc/za work immediately
vim.cmd.packadd('nvim.undotree') -- :Undotree

-- splits navigation
vim.keymap.set("n", "<leader>s", "<Cmd>split<CR>")
vim.keymap.set("n", "<leader>vs", "<Cmd>vsplit<CR>")
vim.keymap.set("n", "<leader>h", "<C-W><C-H>")
vim.keymap.set("n", "<leader>j", "<C-W><C-J>")
vim.keymap.set("n", "<leader>k", "<C-W><C-K>")
vim.keymap.set("n", "<leader>l", "<C-W><C-L>")

-- buffers (use the built-in ]b and [b for next/previous, <leader>fb to pick)
vim.keymap.set("n", "<leader>d", "<Cmd>bdelete<CR>")

-- yank & paste from system clipboard
vim.keymap.set("n", "<leader>y", "\"+y")
vim.keymap.set("n", "<leader>p", "\"+p")

-- shortcuts
vim.keymap.set("n", "<leader>w", "<Cmd>w<CR>")
vim.keymap.set("n", "<leader>x", "<Cmd>x<CR>")
vim.keymap.set("n", "<leader>q", "<Cmd>q<CR>")
vim.keymap.set("n", "<leader>mm", "<Cmd>make<CR>")
vim.keymap.set("n", "<leader>mt", "<Cmd>make test<CR>")
vim.keymap.set("n", "<leader>mc", "<Cmd>make clean<CR>")
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('user_pandoc', { clear = true }),
    pattern = { 'pandoc', 'markdown' },
    callback = function(ev)
        local opts = { buffer = ev.buf }
        vim.keymap.set("n", "<leader>Pt", "<Cmd>Pandoc tex<CR>", opts)
        vim.keymap.set("n", "<leader>Pb", "<Cmd>Pandoc beamer --pdf-engine xelatex<CR>", opts)
        vim.keymap.set("n", "<leader>Pp", "<Cmd>Pandoc pdf<CR>", opts)
        vim.keymap.set("n", "<leader>Pl", "<Cmd>Pandoc --template=letter pdf<CR>", opts)
    end,
})

-- fuzzy finder (requires the fzf executable)
require('fzf-lua').setup({})
require('fzf-lua').register_ui_select()
-- <leader>f "find" group
for key, picker in pairs({
    b = 'buffers',
    d = 'diagnostics_document',
    f = 'files',
    g = 'live_grep',
    h = 'helptags',
    k = 'keymaps',
    o = 'oldfiles',
    r = 'resume',
    s = 'lsp_document_symbols',
    w = 'grep_cword',
}) do
    vim.keymap.set('n', '<leader>f' .. key, '<Cmd>FzfLua ' .. picker .. '<CR>', { desc = 'fzf-lua ' .. picker })
end

-- git signs & hunks (<leader>g* to avoid clashing with <leader>h split navigation)
require('gitsigns').setup({
    on_attach = function(bufnr)
        local gs = require('gitsigns')
        local opts = { buffer = bufnr }
        vim.keymap.set('n', ']c', function()
            if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gs.nav_hunk('next') end
        end, opts)
        vim.keymap.set('n', '[c', function()
            if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gs.nav_hunk('prev') end
        end, opts)
        vim.keymap.set('n', '<leader>gs', gs.stage_hunk, opts)
        vim.keymap.set('n', '<leader>gr', gs.reset_hunk, opts)
        vim.keymap.set('n', '<leader>gp', gs.preview_hunk, opts)
        vim.keymap.set('n', '<leader>gb', gs.blame_line, opts)
        vim.keymap.set({ 'o', 'x' }, 'ih', gs.select_hunk, opts)
    end,
})

-- distraction-free editing
require('zen-mode').setup({
    window = {
        width = 80,
        options = {
            number = false,
            relativenumber = false,
            signcolumn = 'no',
            cursorline = false,
            list = false,
        },
    },
    plugins = {
        options = { laststatus = 0, showtabline = 0 },
        gitsigns = { enabled = false },
        twilight = { enabled = false },
    },
})
vim.keymap.set('n', '<leader>z', '<Cmd>ZenMode<CR>', { desc = 'Toggle zen mode' })

-- auto-close brackets and quotes
require('nvim-autopairs').setup({})

-- terminal mode
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>")

-- file detection
vim.filetype.add({
    extension = { bf = 'brainfuck', bnf = 'bnf', cl = 'c', ebnf = 'ebnf', gs = 'genie', nf = 'nextflow' },
    filename = { ['nextflow.config'] = 'nextflow' },
    pattern = { ['wscript.*'] = 'python' },
})
-- no Nextflow parser exists; its syntax is close enough to Groovy
vim.treesitter.language.register('groovy', 'nextflow')

-- EasyAlign interactive mode
vim.keymap.set("x", "<Enter>", "<Plug>(EasyAlign)")

vim.g['loaded_ruby_provider'] = 0
vim.g['loaded_node_provider'] = 0
vim.g['loaded_perl_provider'] = 0
