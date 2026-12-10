" plugin loading and settings with vim-plug
" to set up, run: `dotrc/install/vim.sh`

call plug#begin('~/.vim/plugged')
Plug 'AndrewRadev/sideways.vim', { 'tag': 'v0.4.0' }
Plug 'editorconfig/editorconfig-vim', { 'tag': 'v1.2.0' }
Plug 'junegunn/fzf.vim', { 'commit': '87b60bb' }
Plug 'tpope/vim-commentary', { 'tag': 'v1.3' }
Plug 'tpope/vim-fugitive', { 'tag': 'v3.7' }
Plug 'tpope/vim-surround', { 'tag': 'v2.2' }
Plug 'tpope/vim-repeat', { 'tag': 'v1.2' }
Plug 'vimwiki/vimwiki', { 'tag': 'v2.5' }
if has("nvim-0.10")
	Plug 'nvim-tree/nvim-tree.lua', { 'tag': 'v1.19.0' }
	Plug '3rd/image.nvim', { 'tag': 'v1.5.1' }
	Plug 'nvim-treesitter/nvim-treesitter', { 'tag': 'v0.9.3', 'do': ':TSUpdate' }
	Plug 'nvim-treesitter/nvim-treesitter-context', { 'tag': 'v1.0.0' }
	Plug 'windwp/nvim-ts-autotag', { 'commit': 'c4ca798ab9' }
	Plug 'windwp/nvim-autopairs', { 'tag': '0.10.0' }
	Plug 'stevearc/aerial.nvim', { 'tag': 'v2.5.0' }
	Plug 'neovim/nvim-lspconfig', { 'tag': 'v1.7.0' }
	Plug 'folke/which-key.nvim', { 'tag': '3.17.0' }
	Plug 'RRethy/vim-illuminate', { 'commit': '0d1e93684d' }
	Plug 'petertriho/nvim-scrollbar', { 'commit': 'f8e87b96cd' }
	Plug 'catgoose/nvim-colorizer.lua', { 'commit': '81e676d320' }
	" avoid blocking startup on unavailable desktop portal
	let g:lumen_startup_overwrite = 0
	Plug 'vimpostor/vim-lumen', { 'tag': 'v1.0' }
else
	Plug 'preservim/nerdtree', { 'tag': '7.1.2' }
endif
call plug#end()

delc PlugUpgrade	" don't accidentally upgrade vim-plug


" editorconfig: exclude fzf
let g:EditorConfig_exclude_patterns = ['term://.*']


" FZF

let g:fzf_colors = {
	\ 'fg':      ['fg', 'Normal'],
	\ 'bg':      ['bg', 'Normal'],
	\ 'query':   ['fg', 'Normal'],
	\ 'hl':      ['fg', 'Type'],
	\ 'fg+':     ['fg', 'StatusLine'],
	\ 'bg+':     ['bg', 'StatusLine'],
	\ 'hl+':     ['fg', 'Special'],
	\ 'info':    ['fg', 'PreProc'],
	\ 'border':  ['fg', 'Comment'],
	\ 'prompt':  ['fg', 'String'],
	\ 'pointer': ['fg', 'String'],
	\ 'marker':  ['fg', 'Todo'],
	\ 'spinner': ['fg', 'String'],
	\ 'header':  ['fg', 'Todo'],
	\ }

if filereadable("/usr/share/doc/fzf/examples/plugin/fzf.vim")
	source /usr/share/doc/fzf/examples/plugin/fzf.vim
endif

" rip grep
function! FzfRg(query, extra_flags, bang)
  let l:cmd = "rg --column --line-number --no-heading --color=always --ignore --smart-case " . a:extra_flags . " -- "
  call fzf#vim#grep2(l:cmd, a:query, 1, fzf#vim#with_preview(), a:bang)
endfunction

nmap <Leader><Enter> :GFiles<CR>
nmap <Leader>. :call fzf#vim#files('', {'source': $FZF_ALL_COMMAND})<CR>
nmap <Leader>r :call FzfRg('', '', 0)<CR>
nmap <Leader>g :call FzfRg('', '--hidden', 0)<CR>
nmap <Leader>/ :call FzfRg(expand('<cword>'), '--hidden', 0)<CR>

" path completion
function! FF(fd_args)
	let line_prefix = strpart(getline('.'), 0, col('.') - 1)
	let path = matchstr(line_prefix, '\f*$')
	let search_path = empty(path) ? '.' : path
	let expanded_path = expand(search_path)
	return 'cd ' . shellescape(expanded_path) . ' && fd . ' . a:fd_args
endfunction
inoremap <expr> <C-f> fzf#vim#complete(FF('--max-depth=4'))
inoremap <expr> <C-g> fzf#vim#complete(FF('--max-depth=4 --hidden'))


" file tree
if has("nvim-0.10")
lua << EOF
require'nvim-tree'.setup {
	filters = { git_ignored = false },
	renderer = {
		group_empty = true,
		icons = { git_placement = "signcolumn" },
	},
	on_attach = function(bufnr)
		local api = require'nvim-tree.api'
		api.config.mappings.default_on_attach(bufnr)
		local opts = { buffer = bufnr, noremap = true, silent = true, nowait = true }
		vim.keymap.set('n', 'I', api.tree.toggle_hidden_filter, opts)
		vim.keymap.set('n', 'gi', api.tree.toggle_gitignore_filter, opts)
		vim.keymap.set('n', 'C', api.tree.change_root_to_node, opts)
		vim.keymap.set('n', 'u', api.tree.change_root_to_parent, opts)
		vim.keymap.set('n', 'p', api.node.navigate.parent, opts)
		vim.keymap.set('n', 'P', function() vim.cmd('normal! gg') end, opts)
		vim.keymap.set('n', 'i', api.node.open.horizontal, opts)
		vim.keymap.set('n', 's', api.node.open.vertical, opts)
		vim.keymap.set('n', 't', api.node.open.tab, opts)
		local saved_width
		vim.keymap.set('n', 'A', function()
			if saved_width then
				vim.api.nvim_win_set_width(0, saved_width)
				saved_width = nil
			else
				saved_width = vim.api.nvim_win_get_width(0)
				vim.cmd('vertical resize ' .. vim.o.columns)
			end
		end, opts)
		vim.keymap.set('n', '<C-j>', api.node.navigate.sibling.next, opts)
		vim.keymap.set('n', '<C-k>', api.node.navigate.sibling.prev, opts)
	end,
}
EOF
	map <F5> :NvimTreeToggle<CR>
	map <Leader>n :NvimTreeToggle<CR>
	map <Leader>f :NvimTreeFindFile<CR>
else
	map <F5> :NERDTreeToggle<CR>
	map <Leader>n :NERDTreeToggle<CR>
	map <Leader>f :NERDTreeFind<CR>
	let g:NERDTreeChDirMode = 0 " do not change pwd everrr
endif

" Fugitive
map <Leader>b :Git blame<CR>
augroup FugitiveMappings
  autocmd!
  autocmd FileType fugitive nmap <buffer> <Tab> =
augroup END

" Commentary
nnoremap <C-/> :Commentary<CR>
vnoremap <C-/> :Commentary<CR>
nnoremap <C-_> :Commentary<CR>
vnoremap <C-_> :Commentary<CR>

" Sideways
nnoremap <Leader>h :SidewaysLeft<cr>
nnoremap <Leader>l :SidewaysRight<cr>

" vimwiki
let g:vimwiki_list = [{'path': '~/data/prog/vitwiki', 'syntax': 'markdown', 'ext': '.md'}]
let g:vimwiki_key_mappings = {'lists': 0} " don't hijack gh/gl
let g:vimwiki_conceallevel = 0 " do not hide markup

" treesitter goodness only nvim 0.5 and up
if has("nvim-0.5")
lua << EOF
require'colorizer'.setup {
	user_default_options = { names = false }
}

require'nvim-treesitter.configs'.setup {
	ensure_installed = {
		"comment", "regex", -- the utils
		"bash", "vim", "lua", -- the system
		"elm", "haskell", "scala", "gleam", -- the good
		"php", "python", "ruby", -- the bad
		"html", "css", "javascript", "typescript", -- the ugly
		"c", "cpp", -- the old skool
		"xml", -- the others
	},

	sync_install = false,
	auto_install = false,

	highlight = { enable = true },
	indent = { enable = true },
	incremental_selection = {
		enable = true,
		keymaps = {
			init_selection = "<C-space>",
			node_incremental = "<C-space>",
			scope_incremental = false,
			node_decremental = "<bs>",
		},
	},
}
vim.treesitter.language.register('markdown', 'vimwiki')

require'aerial'.setup {
	filter_kind = {
		"Class",
		"Constructor",
		"Enum",
		"EnumMember",
		"Function",
		"Interface",
		"Module",
		"Method",
		"Struct",
	},
	on_attach = function(bufnr)
		vim.api.nvim_buf_set_keymap(bufnr, 'n', '<F6>', '<cmd>AerialToggle!<CR>', {})
		vim.api.nvim_buf_set_keymap(bufnr, 'n', '[[', '<cmd>AerialPrev<CR>', {})
		vim.api.nvim_buf_set_keymap(bufnr, 'n', ']]', '<cmd>AerialNext<CR>', {})
	end
}
EOF
endif

" lsp only nvim 0.10 and up
" https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
if has("nvim-0.10")
lua << EOF
vim.keymap.set('n', '<leader>a', function()
	local accepted_actions = {
		'Add inferred annotation', -- Elm
		'Add type annotation', -- Gleam
	}
	vim.lsp.buf.code_action({
		filter = function(action)
			return vim.tbl_contains(accepted_actions, action.title)
		end,
		apply = true
	})
end)
vim.keymap.set('n', '<leader>c', vim.lsp.buf.code_action, { noremap = true, silent = true })
vim.keymap.set('n', 'gd', function() vim.cmd('vsplit | wincmd l') vim.lsp.buf.definition() end, { noremap = true, silent = true })
vim.keymap.set('n', 'gt', vim.lsp.buf.hover, { noremap = true, silent = true })
vim.keymap.set('n', 'gr', vim.lsp.buf.references, { noremap = true, silent = true })
vim.keymap.set('i', '<C-k>', vim.lsp.buf.signature_help, { noremap = true, silent = true })
vim.keymap.set('n', '<F2>', vim.lsp.buf.rename, { noremap = true, silent = true })
vim.keymap.set('n', 'gm', vim.diagnostic.open_float, { noremap = true, silent = true })

require'lspconfig'.elmls.setup {}
require'lspconfig'.gleam.setup {}

require'image'.setup {
	max_height_window_percentage = 100,
}

require'treesitter-context'.setup { enable = true }
require'nvim-ts-autotag'.setup {
	aliases = {
		["svg"] = "xml",
	}
}
require'nvim-autopairs'.setup { check_ts = true }

require("scrollbar").setup({})

EOF
endif
