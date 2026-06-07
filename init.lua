-- Neovim config (init.lua)
-- Based on .vimrc settings

-- ============================================
-- 基本設定
-- ============================================
vim.opt.swapfile = false
vim.opt.autoread = true
vim.opt.hidden = true

-- 見た目系
vim.opt.number = true
vim.opt.ruler = true
vim.opt.cursorline = true
vim.opt.cursorcolumn = true
vim.opt.virtualedit = 'onemore'
vim.opt.smartindent = true
vim.opt.visualbell = true
vim.opt.showmatch = true
vim.opt.laststatus = 2
vim.opt.wildmode = 'list:longest'

-- シンタックスハイライト
vim.cmd 'syntax enable'
vim.cmd 'colorscheme murphy'

-- 折り返し時の移動
vim.keymap.set('n', 'j', 'gj', { noremap = true })
vim.keymap.set('n', 'k', 'gk', { noremap = true })

-- ============================================
-- Tab 設定
-- ============================================
vim.opt.list = true
vim.opt.listchars = { tab = '▸-', eol = '$' }
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.autoindent = true
vim.opt.expandtab = true

-- Makefile は noexpandtab
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'Makefile',
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

-- ============================================
-- 検索設定
-- ============================================
vim.opt.ignorecase = true
vim.opt.incsearch = true
vim.opt.wrapscan = true
vim.opt.hlsearch = true

-- ESC連打でハイライト解除
vim.keymap.set('n', '<Esc><Esc>', ':nohlsearch<CR><Esc>', { noremap = true })

-- ============================================
-- クリップボード
-- ============================================
vim.opt.clipboard:append 'unnamed'

-- ============================================
-- セキュリティ
-- ============================================
vim.opt.modeline = false
vim.opt.backup = false
vim.opt.writebackup = false

-- ============================================
-- プラグイン管理 (vim-plug)
-- ============================================
local plug_path = vim.fn.stdpath('data') .. '/site/autoload/plug.vim'
if not vim.loop.fs_stat(plug_path) then
  vim.fn.system {
    'curl',
    '-fLo',
    plug_path,
    '--create-dirs',
    'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim',
  }
end

vim.cmd [[
call plug#begin()
  Plug 'preservim/nerdtree'
  Plug 'mattn/emmet-vim'
  Plug 'iamcco/markdown-preview.nvim', { 'do': 'cd app && npx --yes yarn install' }

  " LSP & Completion
  Plug 'neovim/nvim-lspconfig'
  Plug 'hrsh7th/nvim-cmp'
  Plug 'hrsh7th/cmp-nvim-lsp'
  Plug 'hrsh7th/cmp-buffer'
  Plug 'hrsh7th/cmp-path'
  Plug 'L3MON4D3/LuaSnip'
  Plug 'saadparwaiz1/cmp_luasnip'

  " Telescope (Fuzzy finder)
  Plug 'nvim-telescope/telescope.nvim', { 'tag': '0.1.8' }
  Plug 'nvim-lua/plenary.nvim'
call plug#end()
]]

-- ============================================
-- NERDTree
-- ============================================
vim.keymap.set('n', '<C-b>', ':NERDTreeToggle<CR>', { noremap = true, silent = true })

-- ============================================
-- Telescope
-- ============================================
local telescope = require('telescope.builtin')
vim.keymap.set('n', '<C-p>', telescope.find_files, { noremap = true, silent = true })
vim.keymap.set('n', '<C-f>', telescope.live_grep, { noremap = true, silent = true })
vim.keymap.set('n', '<C-l>', telescope.buffers, { noremap = true, silent = true })

-- ============================================
-- LSP Setup
-- ============================================
local cmp = require('cmp')
local luasnip = require('luasnip')

-- Completion setup
cmp.setup {
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert {
    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<C-e>'] = cmp.mapping.abort(),
    ['<CR>'] = cmp.mapping.confirm { select = true },
    ['<Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { 'i', 's' }),
    ['<S-Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { 'i', 's' }),
  },
  sources = cmp.config.sources {
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
    { name = 'buffer' },
    { name = 'path' },
  },
}

-- LSP キーマップ設定
local function setup_lsp_keymaps(client, bufnr)
  local opts = { noremap = true, silent = true, buffer = bufnr }

  -- 定義へジャンプ
  vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)

  -- 垂直分割して定義へジャンプ
  vim.keymap.set('n', 'gD', function()
    vim.cmd('vsplit')
    vim.lsp.buf.definition()
  end, opts)

  -- 新規タブで定義へジャンプ
  vim.keymap.set('n', 'go', function()
    vim.cmd('tab split')
    vim.lsp.buf.definition()
  end, opts)

  -- その他の LSP コマンド
  vim.keymap.set('n', 'gy', vim.lsp.buf.type_definition, opts)
  vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
  vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
  vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
  vim.keymap.set('n', '<leader>f', vim.lsp.buf.format, opts)
  vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, opts)
  vim.keymap.set('n', ']d', vim.diagnostic.goto_next, opts)
end

-- TypeScript LSP
-- Suppress lspconfig deprecation warning
vim.cmd 'silent! lua vim.notify = function() end'
local lspconfig = require('lspconfig')
lspconfig.ts_ls.setup {
  on_attach = setup_lsp_keymaps,
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
  settings = {
    typescript = {
      inlayHints = {
        enabled = false,
      },
    },
  },
}

-- Markdown Preview
vim.g.mkdp_auto_start = 1
vim.g.mkdp_auto_close = 1
vim.g.mkdp_refresh_slow = 0

-- ============================================
-- ファイルパスをコピー
-- ============================================
vim.keymap.set('n', '<C-g>', function()
  local filepath = vim.fn.expand('%:p')
  vim.fn.setreg('+', filepath)
  vim.notify('Copied: ' .. filepath)
end)
