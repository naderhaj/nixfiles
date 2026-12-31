-- Set variable so other plugins can register mappings
local wk = require("which-key")

-- Set up which-key
wk.setup({ win = { border = "rounded" } })

-- LSP
wk.add({
	mode = "n",
	{ "<leader>l", group = "lsp" },
})

-- LSP subgroups
wk.add({ mode = "n", { "<leader>lc", group = "code action" } })
wk.add({ mode = "n", { "<leader>lg", group = "goto" } })
wk.add({ mode = "n", { "<leader>ls", group = "signature" } })
wk.add({ mode = "n", { "<leader>lt", group = "trouble" } })
wk.add({ mode = "n", { "<leader>lw", group = "workspace" } })

-- Trouble
wk.add({ mode = "n", { "<leader>x", group = "trouble" } })

-- b buffers
wk.add({ mode = "n", { "<leader>b", group = "buffers" } })


-- d debug
wk.add({ mode = "n", { "<leader>d", group = "debug" } })

-- f telescope
wk.add({ mode = "n", { "<leader>f", group = "telescope" } })

-- j json
wk.add({ mode = "n", { "<leader>j", group = "json" } })

-- n neoclip
wk.add({ mode = "n", { "<leader>n", group = "neoclip" } })

-- s substitute
wk.add({ mode = "n", { "<leader>s", group = "substitute" } })

-- t tree
wk.add({ mode = "n", { "<leader>t", group = "tree" } })

-- z spell
wk.add({ mode = "n", { "<leader>z", group = "spell" } })

-- o octo (GitHub PRs)
wk.add({ mode = "n", { "<leader>o", group = "octo" } })
