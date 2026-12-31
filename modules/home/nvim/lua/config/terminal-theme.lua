-- Carries the nvim theme over to Ghostty and tmux, using the colours of the loaded
-- scheme, so a new theme needs nothing here. Both read a generated file from
-- ~/.local/state/nvim when they start (ghostty.conf, tmux/default.nix), and push()
-- makes the running ones pick it up.
local M = {}

local state_dir = vim.fn.stdpath("state")
local ghostty_file = state_dir .. "/theme.ghostty"
local tmux_file = state_dir .. "/theme.tmux"

local function rgb(hex)
	return { tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16) }
end

-- `amount` of `b` over `a`.
local function blend(a, b, amount)
	local from, to = rgb(a), rgb(b)
	local mixed = {}
	for i = 1, 3 do
		mixed[i] = math.floor(from[i] + (to[i] - from[i]) * amount + 0.5)
	end
	return ("#%02x%02x%02x"):format(mixed[1], mixed[2], mixed[3])
end

-- WCAG contrast ratio, 1 to 21.
local function contrast(a, b)
	local function luminance(hex)
		local c = vim.tbl_map(function(v)
			v = v / 255
			return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
		end, rgb(hex))
		return 0.2126 * c[1] + 0.7152 * c[2] + 0.0722 * c[3]
	end
	local x, y = luminance(a), luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

-- Text colour for all of `backgrounds`, judged by the one it reads worst on: the
-- theme's own background or text colour if either will do, else black or white.
local function text_on(backgrounds, bg, fg)
	local best, best_contrast
	local function try(color)
		local worst = math.huge
		for _, background in ipairs(backgrounds) do
			worst = math.min(worst, contrast(color, background))
		end
		if not best or worst > best_contrast then
			best, best_contrast = color, worst
		end
	end
	try(bg)
	try(fg)
	if best_contrast < 4.5 then
		try("#000000")
		try("#ffffff")
	end
	return best
end

-- Colours of the loaded scheme. `bg` is passed in: transparent themes have none.
function M.colors(bg)
	local function hl(name, attribute)
		local value = vim.api.nvim_get_hl(0, { name = name, link = false })[attribute]
		return value and ("#%06x"):format(value)
	end
	local fg = hl("Normal", "fg")
	local palette = {}
	for i = 0, 15 do
		palette[i] = assert(vim.g["terminal_color_" .. i], "the theme sets no terminal_color_" .. i):lower()
	end
	local red, green, yellow, blue = palette[1], palette[2], palette[3], palette[4]

	-- The active tab is tinted blue, as strongly as its text stays readable.
	local bar, active = blend(bg, fg, 0.08), nil
	for amount = 0.5, 0.2, -0.05 do
		active = blend(bg, blue, amount)
		if contrast(active, fg) >= 4.5 then
			break
		end
	end

	return {
		bg = bg,
		fg = fg,
		palette = palette,
		cursor = hl("Cursor", "bg") or fg,
		selection = hl("Visual", "bg") or active,
		tmux = {
			fg = fg,
			bar = bar,
			active = active,
			session = green,
			prefix = yellow,
			info = blue,
			on_color = text_on({ green, yellow, blue }, bg, fg),
			alert = red,
			on_alert = text_on({ red }, bg, fg),
			alert_tint = blend(bg, red, 0.2),
		},
	}
end

local function ghostty_lines(c)
	local lines = {
		"background = " .. c.bg,
		"foreground = " .. c.fg,
		"cursor-color = " .. c.cursor,
		"cursor-text = " .. c.bg,
		"selection-background = " .. c.selection,
		"selection-foreground = " .. c.fg,
	}
	for i = 0, 15 do
		table.insert(lines, ("palette = %d=%s"):format(i, c.palette[i]))
	end
	return lines
end

local function tmux_lines(c)
	local lines = {}
	for name, color in vim.spairs(c.tmux) do
		table.insert(lines, ('set -g @theme_%s "%s"'):format(name, color))
	end
	return lines
end

-- Renamed into place, so nothing reads a half-written file.
function M.write(path, lines)
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	local tmp = ("%s.%d.tmp"):format(path, vim.fn.getpid())
	vim.fn.writefile(lines, tmp)
	assert(vim.uv.fs_rename(tmp, path))
end

function M.is_generated()
	return vim.uv.fs_stat(ghostty_file) ~= nil and vim.uv.fs_stat(tmux_file) ~= nil
end

-- Both commands just fail when the program is not running, which is fine.
local function run(cmd)
	if vim.fn.executable(cmd[1]) == 1 then
		vim.system(cmd)
	end
end

function M.push(bg)
	local colors = M.colors(bg)
	M.write(ghostty_file, ghostty_lines(colors))
	M.write(tmux_file, tmux_lines(colors))

	run({ "tmux", "source-file", tmux_file })
	-- SIGUSR2 makes Ghostty reload its config. macOS needs -a when Ghostty is an
	-- ancestor of nvim; NixOS runs it as .ghostty-wrapped, cut to 15 characters.
	if vim.fn.has("mac") == 1 then
		run({ "pkill", "-USR2", "-a", "-x", "ghostty" })
	else
		run({ "pkill", "-USR2", "-x", "ghostty|\\.ghostty-wrappe" })
	end
end

return M
