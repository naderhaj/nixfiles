-- Theme picker (<leader>fc): previews on the current buffer as the selection
-- moves. <CR> keeps the theme, closing the picker any other way restores the
-- previous one. The choice is per machine: it lives in stdpath("state"), not git.
-- Keeping a theme also switches Ghostty, tmux (terminal-theme.lua) and every other
-- open nvim.
--
-- Themes are transparent so Ghostty's opacity and blur show through. `bg` is
-- the background the theme was designed for; it's given to the terminal instead.
local terminal_theme = require("config.terminal-theme")
local M = {}

-- Until a theme is picked. ghostty.conf and tmux/default.nix start with it too.
local default = "catppuccin-mocha"
local state_dir = vim.fn.stdpath("state")
local state_file = state_dir .. "/theme"

local function catppuccin()
	require("catppuccin").setup({ transparent_background = true, term_colors = true })
end

local function tokyonight()
	require("tokyonight").setup({
		transparent = true,
		styles = { sidebars = "transparent", floats = "transparent" },
	})
end

local function kanagawa()
	require("kanagawa").setup({
		transparent = true,
		colors = { theme = { all = { ui = { bg_gutter = "none" } } } },
	})
end

local function rose_pine()
	require("rose-pine").setup({ styles = { transparency = true } })
end

local function nightfox()
	require("nightfox").setup({ options = { transparent = true } })
end

local function gruvbox(contrast)
	return function()
		require("gruvbox").setup({ transparent_mode = true, contrast = contrast })
	end
end

local function onedark(style)
	return function()
		require("onedark").setup({ transparent = true, style = style })
	end
end

-- Tsoding's Emacs theme. The original has no italics in code, and is the reference
-- for the corrections here: https://github.com/rexim/gruber-darker-theme
local function gruber_darker()
	local color = require("gruber-darker.color")
	local palette = require("gruber-darker.palette")
	palette.fg = color.new(0xe4e4ef)
	palette.green = color.new(0x73c936)
	require("gruber-darker").setup({
		italic = { strings = false, comments = false, folds = false },
	})
end

local gruber_darker_terminal = {
	normal = "#282828 #f43841 #73c936 #ffdd33 #96a6c8 #9e95c7 #95a99f #e4e4ef",
	bright = "#565f73 #ff4f58 #73c936 #ffdd33 #96a6c8 #9e95c7 #95a99f #f5f5f5",
}

local function gruber_darker_after()
	local terminal = gruber_darker_terminal.normal .. " " .. gruber_darker_terminal.bright
	for i, color in ipairs(vim.split(terminal, " ")) do
		vim.g["terminal_color_" .. i - 1] = color
	end
	-- The port has no transparency option.
	for _, group in ipairs({ "Normal", "NormalNC", "Conceal" }) do
		vim.api.nvim_set_hl(0, group, { fg = "#e4e4ef" })
	end
	vim.api.nvim_set_hl(0, "Visual", { bg = "#484848" })
	vim.api.nvim_set_hl(0, "Search", { fg = "#f4f4ff", bg = "#565f73" })
	vim.api.nvim_set_hl(0, "MatchParen", { bg = "#52494e" })
	vim.api.nvim_set_hl(0, "PmenuSel", { fg = "#e4e4ef", bg = "#101010" })
	-- Popups: the editor's background, set apart by their border ('winborder').
	vim.api.nvim_set_hl(0, "NormalFloat", { fg = "#e4e4ef", bg = "#181818" })
	vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#52494e", bg = "#181818" })
	vim.api.nvim_set_hl(0, "TreesitterContext", { bg = "#282828" }) -- links to NormalFloat otherwise
	vim.api.nvim_set_hl(0, "RenderMarkdownCode", { bg = "#282828" }) -- links to ColorColumn otherwise
	-- Plain text in Emacs.
	for _, group in ipairs({
		"@module",
		"@function.call",
		"@function.method.call",
		"@constructor",
		"@punctuation.bracket",
	}) do
		vim.api.nvim_set_hl(0, group, { link = "Delimiter" })
	end
end

-- blink.cmp draws these in the text colour unless the theme sets them.
local function completion_borders()
	local fg = vim.api.nvim_get_hl(0, { name = "FloatBorder", link = false }).fg
	for border, window in pairs({
		BlinkCmpMenuBorder = "Pmenu",
		BlinkCmpDocBorder = "NormalFloat",
		BlinkCmpDocSeparator = "NormalFloat",
		BlinkCmpSignatureHelpBorder = "NormalFloat",
	}) do
		local hl = vim.api.nvim_get_hl(0, { name = border })
		if vim.tbl_isempty(hl) or hl.link == window then
			local bg = vim.api.nvim_get_hl(0, { name = window, link = false }).bg
			vim.api.nvim_set_hl(0, border, { fg = fg, bg = bg })
		end
	end
end

-- `scheme` is the :colorscheme name when it differs from `name`; `after` runs
-- once the scheme is loaded, for what its setup() can't do.
M.themes = {
	{ name = "catppuccin-mocha", bg = "#1e1e2e", setup = catppuccin },
	{ name = "catppuccin-macchiato", bg = "#24273a", setup = catppuccin },
	{ name = "catppuccin-frappe", bg = "#303446", setup = catppuccin },
	{ name = "catppuccin-latte", bg = "#eff1f5", setup = catppuccin, light = true },
	{ name = "tokyonight-night", bg = "#1a1b26", setup = tokyonight },
	{ name = "tokyonight-storm", bg = "#24283b", setup = tokyonight },
	{ name = "tokyonight-moon", bg = "#222436", setup = tokyonight },
	{ name = "tokyonight-day", bg = "#e1e2e7", setup = tokyonight, light = true },
	{ name = "kanagawa-wave", bg = "#1f1f28", setup = kanagawa },
	{ name = "kanagawa-dragon", bg = "#181616", setup = kanagawa },
	{ name = "kanagawa-lotus", bg = "#f2ecbc", setup = kanagawa, light = true },
	{ name = "rose-pine-main", bg = "#191724", setup = rose_pine },
	{ name = "rose-pine-moon", bg = "#232136", setup = rose_pine },
	{ name = "rose-pine-dawn", bg = "#faf4ed", setup = rose_pine, light = true },
	{ name = "gruvbox-dark", bg = "#282828", setup = gruvbox(""), scheme = "gruvbox" },
	{ name = "gruvbox-dark-hard", bg = "#1d2021", setup = gruvbox("hard"), scheme = "gruvbox" },
	{ name = "gruvbox-light", bg = "#fbf1c7", setup = gruvbox(""), scheme = "gruvbox", light = true },
	{ name = "nightfox", bg = "#192330", setup = nightfox },
	{ name = "duskfox", bg = "#232136", setup = nightfox },
	{ name = "nordfox", bg = "#2e3440", setup = nightfox },
	{ name = "terafox", bg = "#152528", setup = nightfox },
	{ name = "carbonfox", bg = "#161616", setup = nightfox },
	{ name = "dayfox", bg = "#f6f2ee", setup = nightfox, light = true },
	{ name = "dawnfox", bg = "#faf4ed", setup = nightfox, light = true },
	{ name = "onedark", bg = "#282c34", setup = onedark("dark") },
	{ name = "onedark-darker", bg = "#1f2329", setup = onedark("darker"), scheme = "onedark" },
	{ name = "onedark-cool", bg = "#242b38", setup = onedark("cool"), scheme = "onedark" },
	{ name = "onedark-deep", bg = "#1a212e", setup = onedark("deep"), scheme = "onedark" },
	{ name = "onedark-warm", bg = "#2c2d30", setup = onedark("warm"), scheme = "onedark" },
	{ name = "onedark-warmer", bg = "#232326", setup = onedark("warmer"), scheme = "onedark" },
	{ name = "onedark-light", bg = "#fafafa", setup = onedark("light"), scheme = "onedark", light = true },
	{ name = "gruber-darker", bg = "#181818", setup = gruber_darker, after = gruber_darker_after },
}

local by_name = {}
for _, theme in ipairs(M.themes) do
	by_name[theme.name] = theme
end

local current
local previewing = false

local function load_saved()
	local ok, lines = pcall(vim.fn.readfile, state_file)
	return ok and by_name[lines[1]] and lines[1] or default
end

-- OSC 11 sets the terminal's background, OSC 111 resets it to the configured one.
local function reset_terminal()
	vim.api.nvim_ui_send("\027]111\027\\")
end

-- The terminal has the saved theme's background already, except over SSH, where it
-- belongs to another machine. Its own background is the only one Ghostty makes
-- transparent inside tmux.
local function sync_terminal()
	if current == load_saved() and not vim.env.SSH_CONNECTION then
		reset_terminal()
	else
		vim.api.nvim_ui_send(("\027]11;%s\027\\"):format(by_name[current].bg))
	end
end

function M.apply(name)
	local theme = by_name[name]
	theme.setup()
	-- Schemes only define their own groups, so the old one's would show through.
	-- This also unsets g:colors_name, or setting 'background' would reload the old one.
	vim.cmd.highlight("clear")
	for i = 0, 15 do
		vim.g["terminal_color_" .. i] = nil
	end
	vim.o.background = theme.light and "light" or "dark"
	current = name
	vim.cmd.colorscheme(theme.scheme or name)
	sync_terminal()
end

local function save()
	terminal_theme.push(by_name[current].bg)
	terminal_theme.write(state_file, { current })
	-- Once Ghostty has reloaded, or its old background would flash.
	vim.defer_fn(sync_terminal, 300)
end

function M.pick()
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")

	local accepted = false
	previewing = true
	local names, index = {}, 1
	for i, theme in ipairs(M.themes) do
		names[i] = theme.name
		if theme.name == current then
			index = i
		end
	end

	-- Small and in a corner, so the buffer being recoloured stays visible.
	local opts = require("telescope.themes").get_dropdown({
		previewer = false,
		layout_config = { anchor = "NE", width = 32, height = 20 },
	})
	local picker = require("telescope.pickers").new(opts, {
		prompt_title = "Theme",
		default_selection_index = index,
		finder = require("telescope.finders").new_table({ results = names }),
		sorter = require("telescope.config").values.generic_sorter(opts),
		attach_mappings = function(prompt_bufnr)
			actions.select_default:replace(function()
				if action_state.get_selected_entry() then
					accepted = true
				end
				actions.close(prompt_bufnr)
			end)
			return true
		end,
	})

	-- Telescope has no "selection moved" hook; its own colorscheme picker wraps
	-- these two methods the same way.
	local set_selection = picker.set_selection
	picker.set_selection = function(self, row)
		set_selection(self, row)
		local entry = action_state.get_selected_entry()
		if entry and entry.value ~= current then
			M.apply(entry.value)
		end
	end
	local close_windows = picker.close_windows
	picker.close_windows = function(status)
		close_windows(status)
		previewing = false
		if accepted then
			save()
		elseif current ~= load_saved() then
			M.apply(load_saved())
		end
	end

	picker:find()
end

-- The TUI attaches after init.lua, so the first sync has to wait for UIEnter.
local group = vim.api.nvim_create_augroup("ThemeTerminalBackground", { clear = true })
vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = group, callback = sync_terminal })
vim.api.nvim_create_autocmd("UIEnter", {
	group = group,
	once = true,
	callback = function()
		-- Picked before Ghostty and tmux followed the theme.
		if vim.uv.fs_stat(state_file) and not terminal_theme.is_generated() then
			terminal_theme.push(by_name[current].bg)
		end
	end,
})
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = reset_terminal })

-- Registered before any plugin's ColorScheme autocmd, as those copy these colours.
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("ThemeFixes", { clear = true }),
	callback = function(args)
		local theme = by_name[current]
		if theme.after and args.match == (theme.scheme or theme.name) then
			theme.after()
		end
		completion_borders()
	end,
})

vim.keymap.set("n", "<leader>fc", M.pick, { desc = "Colour theme" })

M.apply(load_saved())

-- Follow a theme picked in another nvim.
vim.fn.mkdir(state_dir, "p")
M.watcher = assert(vim.uv.new_fs_event())
M.watcher:start(
	state_dir,
	{},
	vim.schedule_wrap(function(err, file)
		if not err and file == vim.fs.basename(state_file) and not previewing and current ~= load_saved() then
			M.apply(load_saved())
		end
	end)
)

return M
