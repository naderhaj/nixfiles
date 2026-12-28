-- Theme picker (<leader>fc): previews on the current buffer as the selection
-- moves. <CR> keeps the theme, closing the picker any other way restores the
-- previous one. The choice is per machine: it lives in stdpath("state"), not git.
--
-- Themes are transparent so Ghostty's opacity and blur show through. `bg` is
-- the background the theme was designed for; it's sent to the terminal instead.
local M = {}

-- Ghostty uses this theme too (ghostty.conf), so it keeps the terminal's own background.
local default = "catppuccin-mocha"
local state_file = vim.fn.stdpath("state") .. "/theme"

local function catppuccin()
	require("catppuccin").setup({ transparent_background = true })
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

-- `scheme` is the :colorscheme name when it differs from `name`.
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
}

local by_name = {}
for _, theme in ipairs(M.themes) do
	by_name[theme.name] = theme
end

local current

-- OSC 11 sets the terminal's background, OSC 111 resets it to the configured one.
local function reset_terminal()
	vim.api.nvim_ui_send("\027]111\027\\")
end

local function sync_terminal()
	if current == default then
		reset_terminal()
	else
		vim.api.nvim_ui_send(("\027]11;%s\027\\"):format(by_name[current].bg))
	end
end

function M.apply(name)
	local theme = by_name[name]
	theme.setup()
	-- Setting 'background' reloads the scheme named in g:colors_name, i.e. the old one.
	vim.g.colors_name = nil
	vim.o.background = theme.light and "light" or "dark"
	vim.cmd.colorscheme(theme.scheme or name)
	current = name
	sync_terminal()
end

local function load_saved()
	local ok, lines = pcall(vim.fn.readfile, state_file)
	return ok and by_name[lines[1]] and lines[1] or default
end

local function save(name)
	vim.fn.mkdir(vim.fs.dirname(state_file), "p")
	vim.fn.writefile({ name }, state_file)
end

function M.pick()
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")

	local before = current
	local accepted = false
	local names, index = {}, 1
	for i, theme in ipairs(M.themes) do
		names[i] = theme.name
		if theme.name == before then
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
		if accepted then
			save(current)
		elseif current ~= before then
			M.apply(before)
		end
	end

	picker:find()
end

-- The TUI attaches after init.lua, so the first sync has to wait for UIEnter.
local group = vim.api.nvim_create_augroup("ThemeTerminalBackground", { clear = true })
vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = group, callback = sync_terminal })
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = reset_terminal })

vim.keymap.set("n", "<leader>fc", M.pick, { desc = "Colour theme" })

M.apply(load_saved())

return M
