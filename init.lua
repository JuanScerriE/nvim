vim.loader.enable()

-- globals
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = false
vim.g.editorconfig = true

-- options
vim.o.number = true
vim.o.mouse = "a"
vim.o.showmode = true
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.o.inccommand = "split"
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.cole = 0
vim.o.foldmethod = "marker"
vim.o.colorcolumn = "80,90"
vim.o.makeprg = "./build.sh" -- this my expectation

-- set the list chars
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

-- diagnostics config
vim.diagnostic.config({
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	underline = { severity = { min = vim.diagnostic.severity.WARN } },
	virtual_text = true,
	virtual_lines = false,
	jump = {
		on_jump = function(_, bufnr)
			vim.diagnostic.open_float({
				bufnr = bufnr,
				scope = "cursor",
				focus = false,
			})
		end,
	},
})

-- default keymaps
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "JS:clear highlights on search" })

vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "JS:open local diagnostic quickfix list" })
vim.keymap.set("n", "<leader>Q", vim.diagnostic.setqflist, { desc = "JS:open diagnostic quickfix list" })
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "JS:display diagnostic" })
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "JS:exit terminal mode" })
vim.keymap.set("n", "<leader>w", "<C-w>", { desc = "JS:enter window mode <C-w>" })
vim.keymap.set("n", "<leader>O", "<cmd>set spell!<cr>", { desc = "JS:toggle orthographic checking" })

vim.keymap.set("n", "<left>", '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set("n", "<right>", '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set("n", "<up>", '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set("n", "<down>", '<cmd>echo "Use j to move!!"<CR>')

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("juan-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

-- plugins
local function run_build(name, cmd, cwd)
	local result = vim.system(cmd, { cwd = cwd }):wait()
	if result.code ~= 0 then
		local stderr = result.stderr or ""
		local stdout = result.stdout or ""
		local output = stderr ~= "" and stderr or stdout
		if output == "" then
			output = "No output from build command."
		end
		vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
	end
end

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name = ev.data.spec.name
		local kind = ev.data.kind

		if kind ~= "install" and kind ~= "update" then
			return
		end

		if name == "nvim-treesitter" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
			return
		end
	end,
})

local function gh(repo)
	return "https://github.com/" .. repo
end

vim.pack.add({ gh("tpope/vim-fugitive") })

vim.pack.add({ gh("folke/which-key.nvim") })
require("which-key").setup({
	delay = 250,
	icons = { mappings = vim.g.have_nerd_font },
})

vim.pack.add({ gh("windwp/nvim-autopairs") })
require("nvim-autopairs").setup({})

vim.pack.add({ gh("stevearc/oil.nvim") })
require("oil").setup()
vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "JS:open parent directory" })

-- fuzzy finder: fzf-lua needs the fzf binary, which is unavailable on Windows
-- machines, so use mini.pick (pure Lua) there instead
if vim.uv.os_uname().sysname ~= "Windows_NT" then
	vim.pack.add({ gh("ibhagwan/fzf-lua") })
	local fzf = require("fzf-lua")
	fzf.setup({})
	fzf.register_ui_select()

	vim.keymap.set("n", "<leader>fm", fzf.marks, { desc = "JS:find marks" })
	vim.keymap.set("n", "<leader>fh", fzf.helptags, { desc = "JS:find help" })
	vim.keymap.set("n", "<leader>fk", fzf.keymaps, { desc = "JS:find keymaps" })
	vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "JS:find files" })
	vim.keymap.set("n", "<leader>fs", fzf.builtin, { desc = "JS:find select picker" })
	vim.keymap.set("n", "<leader>fw", fzf.grep_cword, { desc = "JS:find current word" })
	vim.keymap.set("v", "<leader>fw", fzf.grep_visual, { desc = "JS:find selection" })
	vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "JS:find by grep" })
	vim.keymap.set("n", "<leader>fd", fzf.diagnostics_workspace, { desc = "JS:find diagnostics" })
	vim.keymap.set("n", "<leader>fr", fzf.resume, { desc = "JS:find resume" })
	vim.keymap.set("n", "<leader>f.", fzf.oldfiles, { desc = 'JS:find recent files ("." for repeat)' })
	vim.keymap.set("n", "<leader>fc", fzf.commands, { desc = "JS:find commands" })
	vim.keymap.set("n", "<leader><leader>", fzf.buffers, { desc = "JS:find existing buffers" })

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("fzf-lsp-attach", { clear = true }),
		callback = function(event)
			local buf = event.buf

			vim.keymap.set("n", "grr", fzf.lsp_references, { buffer = buf, desc = "JS:goto references" })
			vim.keymap.set("n", "gri", fzf.lsp_implementations, { buffer = buf, desc = "JS:goto implementation" })
			vim.keymap.set("n", "grd", fzf.lsp_definitions, { buffer = buf, desc = "JS:goto definition" }) -- <C-t> to go back
			vim.keymap.set("n", "gO", fzf.lsp_document_symbols, { buffer = buf, desc = "JS:open document symbols" })
			vim.keymap.set(
				"n",
				"gW",
				fzf.lsp_live_workspace_symbols,
				{ buffer = buf, desc = "JS:open workspace symbols" }
			)
			vim.keymap.set("n", "grt", fzf.lsp_typedefs, { buffer = buf, desc = "JS:goto type Definition" })
		end,
	})

	vim.keymap.set("n", "<leader>/", function()
		fzf.blines({
			previewer = false,
			winopts = { height = 0.4, width = 0.6, row = 0.4 },
		})
	end, { desc = "JS:fuzzily search in current buffer" })

	vim.keymap.set("n", "<leader>f/", fzf.lines, { desc = "JS:find in open buffers" })
else
	vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })
	local pick = require("mini.pick")
	local extra = require("mini.extra")
	pick.setup({})
	extra.setup({})
	vim.ui.select = pick.ui_select

	-- grep_live needs rg or git; otherwise fall back to a prompted grep
	local live_grep = function()
		if vim.fn.executable("rg") == 1 or vim.fn.executable("git") == 1 then
			pick.builtin.grep_live()
		else
			pick.builtin.grep()
		end
	end

	local grep_visual = function()
		local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
		vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
		pick.builtin.grep({ pattern = table.concat(lines, "\n"), method = "plain" })
	end

	vim.keymap.set("n", "<leader>fm", extra.pickers.marks, { desc = "JS:find marks" })
	vim.keymap.set("n", "<leader>fh", pick.builtin.help, { desc = "JS:find help" })
	vim.keymap.set("n", "<leader>fk", extra.pickers.keymaps, { desc = "JS:find keymaps" })
	vim.keymap.set("n", "<leader>ff", pick.builtin.files, { desc = "JS:find files" })
	vim.keymap.set("n", "<leader>fs", function()
		local names = vim.tbl_keys(pick.registry)
		table.sort(names)
		pick.start({
			source = {
				items = names,
				name = "Pickers",
				choose = function(name)
					vim.schedule(function()
						pick.registry[name]()
					end)
				end,
			},
		})
	end, { desc = "JS:find select picker" })
	vim.keymap.set("n", "<leader>fw", function()
		pick.builtin.grep({ pattern = vim.fn.expand("<cword>"), method = "plain" })
	end, { desc = "JS:find current word" })
	vim.keymap.set("v", "<leader>fw", grep_visual, { desc = "JS:find selection" })
	vim.keymap.set("n", "<leader>fg", live_grep, { desc = "JS:find by grep" })
	vim.keymap.set("n", "<leader>fd", extra.pickers.diagnostic, { desc = "JS:find diagnostics" })
	vim.keymap.set("n", "<leader>fr", pick.builtin.resume, { desc = "JS:find resume" })
	vim.keymap.set("n", "<leader>f.", extra.pickers.oldfiles, { desc = 'JS:find recent files ("." for repeat)' })
	vim.keymap.set("n", "<leader>fc", extra.pickers.commands, { desc = "JS:find commands" })
	vim.keymap.set("n", "<leader><leader>", pick.builtin.buffers, { desc = "JS:find existing buffers" })

	local lsp = function(scope)
		return function()
			extra.pickers.lsp({ scope = scope })
		end
	end

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("mini-pick-lsp-attach", { clear = true }),
		callback = function(event)
			local buf = event.buf

			vim.keymap.set("n", "grr", lsp("references"), { buffer = buf, desc = "JS:goto references" })
			vim.keymap.set("n", "gri", lsp("implementation"), { buffer = buf, desc = "JS:goto implementation" })
			vim.keymap.set("n", "grd", lsp("definition"), { buffer = buf, desc = "JS:goto definition" }) -- <C-t> to go back
			vim.keymap.set("n", "gO", lsp("document_symbol"), { buffer = buf, desc = "JS:open document symbols" })
			vim.keymap.set(
				"n",
				"gW",
				lsp("workspace_symbol_live"),
				{ buffer = buf, desc = "JS:open workspace symbols" }
			)
			vim.keymap.set("n", "grt", lsp("type_definition"), { buffer = buf, desc = "JS:goto type Definition" })
		end,
	})

	vim.keymap.set("n", "<leader>/", function()
		extra.pickers.buf_lines({ scope = "current" })
	end, { desc = "JS:fuzzily search in current buffer" })

	vim.keymap.set("n", "<leader>f/", extra.pickers.buf_lines, { desc = "JS:find in open buffers" })
end

vim.pack.add({ gh("j-hui/fidget.nvim") })
require("fidget").setup({})

-- TODO: figure out how to do lazy loading

-- vimtex setup (TODO: double check if this needs to be done before loading vimtex)
vim.g.vimtex_syntax_conceal_disable = 1

vim.g.vimtex_compiler_latexmk = {
	["aux_dir"] = ".tex-aux",
}

vim.g.vimtex_compiler_latexmk_engines = {
	["_"] = "-lualatex -shell-escape",
}

if vim.uv.os_uname().sysname == "Darwin" then
	vim.g.vimtex_view_method = "skim"
elseif vim.uv.os_uname().sysname == "Linux" then
	if vim.fn.executable("okular") == 1 then
		vim.g.vimtex_view_general_viewer = "okular"
		vim.g.vimtex_view_general_options = "--unique file:@pdf\\#src:@line@tex"
	else
		vim.g.vimtex_view_method = "zathura"
	end
end

vim.pack.add({ gh("lervag/vimtex") })

do -- lsp config
	-- picked up automatically by blink.cmp's snippets source
	vim.pack.add({ gh("rafamadriz/friendly-snippets") })

	vim.pack.add({ { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") } })
	require("blink.cmp").setup({
		keymap = {
			-- `:help blink-cmp-config-keymap`
			preset = "default",
		},
		appearance = {
			nerd_font_variant = "mono",
		},
		completion = {
			documentation = { auto_show = false, auto_show_delay_ms = 500 },
		},
		sources = {
			default = { "lsp", "path", "snippets" },
		},
		-- uses the built-in `vim.snippet`; custom snippets live in `snippets/<filetype>.json`
		snippets = { preset = "default" },

		-- see `:help blink-cmp-config-fuzzy` for more information
		fuzzy = { implementation = "prefer_rust_with_warning" },
		signature = { enabled = true },
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("juan-lsp-attach", { clear = true }),
		callback = function(event)
			local map = function(keys, func, desc, mode)
				vim.keymap.set(mode or "n", keys, func, { buffer = event.buf, desc = "JS:LSP: " .. desc })
			end

			-- WARN: this is not goto definition, this is goto declaration (e.g. c header file in the case of c).
			map("grD", vim.lsp.buf.declaration, "goto declaration")
			map("grn", vim.lsp.buf.rename, "rename")
			map("gra", vim.lsp.buf.code_action, "goto code action", { "n", "x" })

			local client = vim.lsp.get_client_by_id(event.data.client_id)

			if client and client:supports_method("textDocument/documentHighlight", event.buf) then
				local highlight_augroup = vim.api.nvim_create_augroup("juan-lsp-highlight", { clear = false })
				vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.document_highlight,
				})

				vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.clear_references,
				})

				vim.api.nvim_create_autocmd("LspDetach", {
					group = vim.api.nvim_create_augroup("juan-lsp-detach", { clear = true }),

					callback = function(event_)
						vim.lsp.buf.clear_references()
						vim.api.nvim_clear_autocmds({ group = "juan-lsp-highlight", buffer = event_.buf })
					end,
				})
			end

			if client and client:supports_method("textDocument/inlayHint", event.buf) then
				map("<leader>th", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
				end, "toggle inlay hints")
			end
		end,
	})
end

do -- treesitter
	vim.pack.add({
		gh("nvim-treesitter/nvim-treesitter"),
	})
	require("nvim-treesitter").setup({
		install_dir = vim.fn.stdpath("data") .. "/site",
		ensure_installed = {
			"rust",
			"c",
			"cpp",
			"html",
			"javascript",
			"typescript",
			"python",
			"go",
			"zig",
			"svelte",
			"wgsl",
		},
		auto_install = false,
	})
	require("nvim-treesitter.config")

	-- TODO: see if needs to be updated
	local function treesitter_try_attach(buf, language)
		-- Check if a parser exists and load it
		if not vim.treesitter.language.add(language) then
			return
		end
		-- vim.print(string.format("starting... %s", language))

		-- Enable syntax highlighting and other treesitter features
		vim.treesitter.start(buf, language)

		-- Enable treesitter based folds
		-- For more info on folds see `:help folds`
		-- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
		-- vim.wo.foldmethod = 'expr'

		-- Check if treesitter indentation is available for this language, and if so enable it
		-- in case there is no indent query, the indentexpr will fallback to the vim's built in one
		local has_indent_query = vim.treesitter.query.get(language, "indents") ~= nil

		-- Enable treesitter based indentation
		if has_indent_query then
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end

	local available_parsers = require("nvim-treesitter").get_available()
	vim.api.nvim_create_autocmd("FileType", {
		callback = function(args)
			local buf, filetype = args.buf, args.match
			-- TODO: to build a list of useful exclusions
			if filetype == "oil" then
				return
			end

			local language = vim.treesitter.language.get_lang(filetype)

			-- vim.print(string.format("treesitter autocmd tirggered... ft:%s, lang:%s", filetype, language))

			if not language then
				return
			end

			local installed_parsers = require("nvim-treesitter").get_installed("parsers")

			if vim.tbl_contains(installed_parsers, language) then
				-- Enable the parser if it is already installed
				treesitter_try_attach(buf, language)
			elseif vim.tbl_contains(available_parsers, language) then
				-- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
				local os_name = vim.loop.os_uname().sysname
				if os_name ~= "Windows_NT" then
					require("nvim-treesitter").install(language):await(function()
						treesitter_try_attach(buf, language)
					end)
				end
			else
				-- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
				treesitter_try_attach(buf, language)
			end
		end,
	})
end

-- markdown preview
vim.pack.add({
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/nvim-mini/mini.nvim", -- if you use the mini.nvim suite
	-- 'https://github.com/nvim-mini/mini.icons',        -- if you use standalone mini plugins
	-- 'https://github.com/nvim-tree/nvim-web-devicons', -- if you prefer nvim-web-devicons
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
})
require("render-markdown").setup({
	completions = { lsp = { enabled = true } },
})

-- image preview
vim.pack.add({ "https://github.com/3rd/image.nvim" })
require("image").setup({
	backend = "kitty", -- or "ueberzug"
	processor = "magick_cli", -- uses the ImageMagick CLI
	integrations = {
		markdown = {
			enabled = true,
			only_render_image_at_cursor = true,
		},
	},
})

-- mason.nvim
vim.pack.add({
	gh("mason-org/mason.nvim"),
	gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
	gh("mfussenegger/nvim-dap"),
	gh("jay-babu/mason-nvim-dap.nvim"),
})

require("mason").setup()

local ensure_installed = {}

-- formatters specific plugins + mason configuration

local my_formatters = {
	lua = { "stylua" },
	python = { "ruff" },
	tex = { "latexindent" },
	html = { "prettier" },
	json = { "prettier" },
	javascript = { "prettier" },
}

for _, formatter in pairs(my_formatters) do
	if not vim.list_contains(ensure_installed, unpack(formatter)) then
		vim.list_extend(ensure_installed, formatter)
	end
end

vim.pack.add({ gh("stevearc/conform.nvim") })

require("conform").setup({
	notify_on_error = true,
	formatters_by_ft = my_formatters,
	-- additional formatter config
	formatters = {
		latexindent = {
			prepend_args = { "-l" },
		},
	},
})
vim.keymap.set("n", "<leader>F", function()
	require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "JS:format current buffer" })

-- lsp specific plugins + mason configuration
vim.pack.add({
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason-lspconfig.nvim"),
})

require("mason-lspconfig").setup({
	automatic_enable = false, -- Change this to true if you want to automatically enable servers that are installed manually (e.g. via :Mason / :MasonInstall)
})

local servers = {
	pyright = {},
	clangd = {},
	wgsl_analyzer = {},
	rust_analyzer = {},
	lua_ls = {
		on_init = function(client)
			client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

			if client.workspace_folders then
				local path = client.workspace_folders[1].name
				if
					path ~= vim.fn.stdpath("config")
					and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
				then
					return
				end
			end

			local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
			client.config.settings.Lua = vim.tbl_deep_extend("force", current_settings.Lua, {
				runtime = {
					version = "LuaJIT",
					path = { "lua/?.lua", "lua/?/init.lua" },
				},
				workspace = {
					checkThirdParty = false,
					-- NOTE: this is a lot slower and will cause issues when working on your own configuration.
					--  See https://github.com/neovim/nvim-lspconfig/issues/3189
					library = vim.api.nvim_get_runtime_file("", true),
				},
			})
		end,
		---@type lspconfig.settings.lua_ls
		settings = {
			Lua = {
				format = { enable = false }, -- Disable formatting (formatting is done by stylua)
			},
		},
	},
	gopls = {},
	html = {},
	tsc = {},
	phpactor = {},
	svelte = {},
	zls = {},
	tailwindcss = {},
}

vim.list_extend(ensure_installed, vim.tbl_keys(servers or {}))

for name, server in pairs(servers) do
	vim.lsp.config(name, server)
	vim.lsp.enable(name)
end

-- debuggers specific plugins + mason configuration
vim.pack.add({
	gh("mfussenegger/nvim-dap"),
	gh("mfussenegger/nvim-dap-python"),
	gh("rcarriga/nvim-dap-ui"),
	gh("theHamsta/nvim-dap-virtual-text"),
	gh("nvim-neotest/nvim-nio"),
	gh("jay-babu/mason-nvim-dap.nvim"),
})

local mason_dap = require("mason-nvim-dap")
local dap = require("dap")
local dapui = require("dapui")
local dap_virtual_text = require("nvim-dap-virtual-text")

-- TODO(juan): figure out whether we are using debugpy correctly, becuase I do
-- not think that we are here probably, we are just downloading it for nothing
local debuggers = { "codelldb", "debugpy", "js-debug-adapter" }
mason_dap.setup({
	ensure_installed = debuggers,
	automatic_installation = false,
	handlers = {
		function(config)
			require("mason-nvim-dap").default_setup(config)
		end,
	},
})
dap_virtual_text.setup({})
dapui.setup()

-- python specific debugging
require("dap-python").setup("debugpy-adapter")

-- TODO(juan): add support for the js debug adapter (plus figure out how it is going to handle npm calls)

dap.configurations.cpp = {
	{
		name = "Launch file",
		type = "codelldb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build-dbg", "file")
		end,
		cwd = "${workspaceFolder}",
		stopAtEntry = true,
	},
	{
		name = "Attach to gdbserver :1234",
		type = "codelldb",
		request = "launch",
		MIMode = "gdb",
		miDebuggerServerAddress = "localhost:1234",
		miDebuggerPath = "/usr/bin/gdb",
		cwd = "${workspaceFolder}",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build-dbg", "file")
		end,
	},
}

dap.configurations.c = dap.configurations.cpp

vim.keymap.set("n", "<leader>du", function()
	dapui.toggle({})
end, { desc = "JS:toggle dap ui" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "JS:toggle breakpoint" })
vim.keymap.set("n", "<leader>gb", dap.run_to_cursor, { desc = "JS:run to cursor" })
vim.keymap.set("n", "<leader>?", function()
	dapui.eval(nil, { enter = true })
end, { desc = "JS:variable info" })

vim.keymap.set("n", "<F1>", dap.continue, { desc = "JS:continue" })
vim.keymap.set("n", "<F2>", dap.step_into, { desc = "JS:step into" })
vim.keymap.set("n", "<F3>", dap.step_over, { desc = "JS:step over" })
vim.keymap.set("n", "<F4>", dap.step_out, { desc = "JS:step out" })
vim.keymap.set("n", "<F5>", dap.step_back, { desc = "JS:step back" })
vim.keymap.set("n", "<F11>", dap.restart, { desc = "JS:restart" })
vim.keymap.set("n", "<F12>", dap.terminate, { desc = "JS:terminate" })

dap.listeners.before.attach.dapui_config = function()
	dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
	dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
	dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
	dapui.close()
end

vim.list_extend(ensure_installed, debuggers)

require("mason-tool-installer").setup({
	run_on_start = false,
	ensure_installed = ensure_installed,
})

-- vim.cmd.colorscheme("retrobox")

function BufferFileType()
	vim.print(string.format("buffer filetype: '%s'", vim.o.filetype))
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
