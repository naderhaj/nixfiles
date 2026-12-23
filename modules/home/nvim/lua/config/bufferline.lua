vim.api.nvim_set_keymap("n", "<leader>bn", ":BufferLineCycleNext<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>bp", ":BufferLineCyclePrev<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>bc", ":BufferLinePick<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>bse", ":BufferLineSortByExtension<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>bsd", ":BufferLineSortByDirectory<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap(
	"n",
	"<leader>bsi",
	":lua require'bufferline'.sort_buffers_by(function (buf_a, buf_b) return buf_a.id < buf_b.id end)<CR>",
	{
		noremap = true,
		silent = true,
	}
)

vim.api.nvim_set_keymap("n", "<leader>bmn", ":BufferLineMoveNext<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>bmp", ":BufferLineMovePrev<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b1", "<Cmd>BufferLineGoToBuffer 1<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b2", "<Cmd>BufferLineGoToBuffer 2<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b3", "<Cmd>BufferLineGoToBuffer 3<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b4", "<Cmd>BufferLineGoToBuffer 4<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b5", "<Cmd>BufferLineGoToBuffer 5<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b6", "<Cmd>BufferLineGoToBuffer 6<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b7", "<Cmd>BufferLineGoToBuffer 7<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b8", "<Cmd>BufferLineGoToBuffer 8<CR>", {
	noremap = true,
	silent = true,
})

vim.api.nvim_set_keymap("n", "<leader>b9", "<Cmd>BufferLineGoToBuffer 9<CR>", {
	noremap = true,
	silent = true,
})

vim.diagnostic.config({
	update_in_insert = true,
	virtual_text = true, -- off by default since Neovim 0.11
})

-- Colours are links, resolved again on every :colorscheme, so any theme works.
local accent = { attribute = "fg", highlight = "Function" }
local muted = { attribute = "fg", highlight = "Comment" }
local active_bg = { attribute = "bg", highlight = "Visual" }

local highlights = {
	fill = { bg = "NONE" },
	background = { fg = muted, bg = "NONE" },
	buffer_visible = { fg = muted, bg = "NONE" },
	buffer_selected = { fg = accent, bg = active_bg, bold = true, italic = false },
	numbers = { fg = muted, bg = "NONE" },
	numbers_visible = { fg = muted, bg = "NONE" },
	numbers_selected = { fg = accent, bg = active_bg, bold = true, italic = false },
	modified = { bg = "NONE" },
	modified_visible = { bg = "NONE" },
	modified_selected = { bg = active_bg },
	duplicate = { fg = muted, bg = "NONE", italic = true },
	duplicate_visible = { fg = muted, bg = "NONE", italic = true },
	duplicate_selected = { fg = muted, bg = active_bg, italic = true },
	separator = { bg = "NONE" },
	separator_visible = { bg = "NONE" },
	separator_selected = { bg = active_bg },
}
for _, level in ipairs({ "error", "warning", "info", "hint" }) do
	for _, group in ipairs({ level, level .. "_diagnostic" }) do
		highlights[group] = { bg = "NONE" }
		highlights[group .. "_visible"] = { bg = "NONE" }
		highlights[group .. "_selected"] = { bg = active_bg, bold = true, italic = false }
	end
end

require("bufferline").setup({
	options = {
		close_command = function(bufnum)
			-- closes the buffer but keeps the window layout
			require("mini.bufremove").delete(bufnum, false)
		end,
		right_mouse_command = "vertical sbuffer %d",
		numbers = "ordinal", -- the N in <leader>bN
		indicator = { style = "none" },
		separator_style = { "", "" },
		show_buffer_close_icons = false,
		show_close_icon = false,
		modified_icon = "●",
		max_name_length = 24,
		tab_size = 0, -- fit the name
		-- Not "extension": its order isn't stable, so the numbers drift from the
		-- positions <leader>bN uses.
		sort_by = "insert_at_end",
		offsets = {
			{
				filetype = "NvimTree",
				text = "Files",
				text_align = "center",
				highlight = "Directory",
				separator = true,
			},
		},
		diagnostics = "nvim_lsp",
		diagnostics_indicator = function(_, _, counts)
			local errors = counts.error and " \u{f057} " .. counts.error or ""
			local warnings = counts.warning and " \u{f071} " .. counts.warning or ""
			return errors .. warnings
		end,
	},
	highlights = highlights,
})
