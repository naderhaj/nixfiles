vim.api.nvim_set_keymap("i", "<C-J>", 'copilot#Accept("<CR>")', { silent = true, expr = true })

vim.cmd([[ let g:copilot_no_tab_map = v:true ]])

-- run the language server bundled with the plugin (pinned by Nix) instead of
-- letting npx download the latest one on every start
vim.g.copilot_npx_command = false
