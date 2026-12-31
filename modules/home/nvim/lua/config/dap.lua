-- Debugging: one set of keys for every language. Rust sessions start from
-- <leader>rd instead of <leader>dg (rustaceanvim, see lsp.lua). The debug
-- adapters themselves are in extraPackages (nvim.nix).
local dap_python = require("dap-python")

-- Only the debugger comes from nvim's PATH: the program runs with the project's
-- own venv, looked up in $VIRTUAL_ENV, the cwd, then the LSP root.
dap_python.setup("debugpy-adapter")
-- Otherwise it's unittest unless the project has a pytest config section, and
-- unittest can't run pytest-style tests (pytest runs both).
dap_python.test_runner = "pytest"

-- Panel with the variables, open while a session runs. The program's output
-- stays on screen afterwards, or the last lines printed would vanish with it.
local dap_view = require("dap-view")
dap_view.setup({
	auto_toggle = "keep_terminal",
	winbar = { default_section = "scopes" },
	virtual_text = { enabled = true, position = "eol" }, -- values next to the code
})

-- :DapViewToggle only looks at the panel, so once the session is over it would
-- reopen it rather than close the output that was left behind.
local function toggle_view()
	local visible = vim.iter(vim.api.nvim_tabpage_list_wins(0)):any(function(win)
		return vim.bo[vim.api.nvim_win_get_buf(win)].filetype:match("^dap%-") ~= nil
	end)
	if visible then
		dap_view.close(true)
	else
		dap_view.open()
	end
end

local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end
map("<leader>db", "<cmd>DapToggleBreakpoint<CR>", "toggle breakpoint")
map("<leader>dg", "<cmd>DapContinue<CR>", "start / continue")
map("<leader>dn", "<cmd>DapStepOver<CR>", "step over")
map("<leader>di", "<cmd>DapStepInto<CR>", "step into")
map("<leader>do", "<cmd>DapStepOut<CR>", "step out")
map("<leader>dv", toggle_view, "toggle panel")

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("PythonDebugMappings", { clear = true }),
	pattern = "python",
	callback = function(args)
		vim.keymap.set("n", "<leader>dt", function()
			dap_python.test_method()
		end, { buffer = args.buf, silent = true, desc = "debug nearest test" })
	end,
})
