MiniMisc.safely("later", function()
    local miniclue = require("mini.clue")
    miniclue.setup({
        triggers = {
            -- Leader triggers
            { mode = "n", keys = "<Leader>" },
            { mode = "x", keys = "<Leader>" },

            -- Built-in completion
            { mode = "i", keys = "<C-x>" },

            -- `g` key
            { mode = "n", keys = "g" },
            { mode = "x", keys = "g" },

            -- Marks
            { mode = "n", keys = "'" },
            { mode = "n", keys = "`" },
            { mode = "x", keys = "'" },
            { mode = "x", keys = "`" },

            -- Registers
            { mode = "n", keys = '"' },
            { mode = "x", keys = '"' },
            { mode = "i", keys = "<C-r>" },
            { mode = "c", keys = "<C-r>" },

            -- Window commands
            { mode = "n", keys = "<C-w>" },

            -- `z` key
            { mode = "n", keys = "z" },
            { mode = "x", keys = "z" },

            -- `s` key (mini.surround)
            { mode = "n", keys = "s" },
            { mode = "x", keys = "s" },

            -- Square brackets (Neovim 0.11+ built-in motions)
            { mode = "n", keys = "[" },
            { mode = "n", keys = "]" },
        },

        clues = {
            miniclue.gen_clues.builtin_completion(),
            miniclue.gen_clues.g(),
            miniclue.gen_clues.marks(),
            miniclue.gen_clues.registers(),
            miniclue.gen_clues.square_brackets(),
            miniclue.gen_clues.windows(),
            miniclue.gen_clues.z(),

            { mode = "n", keys = "<Leader>c", desc = "+Code / Copy" },
            { mode = "x", keys = "<Leader>c", desc = "+Code / Claude" },
            { mode = "n", keys = "<Leader>f", desc = "+Files" },
            { mode = "n", keys = "<Leader>g", desc = "+Git" },
            { mode = "n", keys = "<Leader>p", desc = "+Pick" },
            { mode = "n", keys = "<Leader>pg", desc = "+Git" },
            { mode = "n", keys = "<Leader>q", desc = "+Quit" },
            { mode = "n", keys = "<Leader>r", desc = "+Run" },
            { mode = "x", keys = "<Leader>r", desc = "+Run" },
            { mode = "n", keys = "<Leader>t", desc = "+Toggle" },
            { mode = "n", keys = "<Leader>T", desc = "+Treesitter" },
            { mode = "n", keys = "<Leader>v", desc = "+Vim pack" },
            { mode = "n", keys = "<Leader>w", desc = "+Write" },
        },

        window = {
            delay = 300,
            config = { anchor = "SE", width = "auto", row = "auto", col = "auto" },
        },
    })
end)
