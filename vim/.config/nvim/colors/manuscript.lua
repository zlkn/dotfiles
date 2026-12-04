vim.cmd("highlight clear")
-- if vim.fn.exists("syntax_on") then
if vim.g.syntax_on then
    vim.cmd("syntax reset")
end
vim.g.colors_name = "manuscript"

package.loaded.palette = nil
local palette = require("palette")
local M = {}

M.apply_highlight = function()
    for _, source in pairs(M.all_highlights) do
        for _, hl_group in pairs(source) do
            for hl, setting in pairs(hl_group) do
                vim.api.nvim_set_hl(0, hl, setting)
            end
        end
    end
end

M.all_highlights = {

    my = {
        vim = { MyGitBlame = { fg = palette.brights.black } },
    },

    flash = {
        vim = {
            FlashBackdrop = { link = "Comment" },
            FlashCurrent = { link = "IncSearch" },
            FlashCursor = { link = "Cursor" },
            FlashLabel = { fg = palette.ansi.black, bg = palette.ansi.green, bold = true },
            FlashMatch = { link = "Search" },
            FlashPrompt = { link = "MsgArea" },
            FlashPromptIcon = { link = "Special" },
        },
    },

    defaults = {
        vim = {
            Normal = { fg = palette.normal },
            NormalNC = { fg = palette.normal },
            NormalFloat = {},
            EndOfBuffer = { fg = palette.normal },
            NonText = { fg = palette.extra.gray2 },
            SpecialKey = { link = "NonText" },
            Whitespace = { fg = palette.ansi.black },
            Conceal = { fg = palette.normal },
            Ignore = { link = "Normal" },
            Directory = { fg = palette.normal },
            Title = { bold = true, fg = palette.normal },
            Underlined = { underline = true },
            RedrawDebugNormal = { reverse = true },
            ColorColumn = { bg = palette.extra.bg1 },
            SignColumn = { fg = palette.normal },
            FoldColumn = { fg = palette.normal },
            Folded = { fg = palette.normal, bg = palette.extra.bg1 },

            Cursor = { fg = palette.normal, bg = palette.cursor },
            CursorIM = { link = "Cursor" },
            lCursor = { link = "Cursor" },
            TermCursor = { reverse = true },
            CursorLine = { bg = palette.selection },
            CursorColumn = { link = "CursorLine" },
            CursorLineNr = { link = "CursorLine" },
            CursorLineSign = { link = "CursorLine" },
            CursorLineFold = { link = "FoldColumn" },
            LineNr = { fg = palette.brights.black },
            LineNrAbove = { link = "LineNr" },
            LineNrBelow = { link = "LineNr" },

            Visual = { bg = palette.extra.gray1 },
            VisualNOS = { link = "Visual" },
            Search = { fg = palette.normal, bg = palette.ansi.black },
            IncSearch = { fg = palette.normal, bg = palette.ansi.black },
            CurSearch = { link = "IncSearch" },
            Substitute = { fg = palette.normal, bg = palette.ansi.red },
            MatchParen = { bold = true, fg = palette.normal, bg = palette.extra.gray4 },
            QuickFixLine = { link = "CursorLine" },
            SnippetTabstop = { link = "Visual" },
            ComplMatchIns = {},

            StatusLine = { fg = palette.normal, bg = none },
            StatusLineNC = { underline = true, fg = palette.normal, bg = palette.extra.bg1, sp = palette.extra.bg1 },
            StatusLineTerm = { link = "StatusLine" },
            StatusLineTermNC = { link = "StatusLineNC" },
            WinBar = { bold = true, fg = palette.normal },
            WinBarNC = { bold = true, fg = palette.normal },
            WinSeparator = { fg = palette.normal },
            VertSplit = { fg = palette.normal },
            TabLine = { fg = palette.normal, bg = palette.extra.gray4 },
            TabLineSel = { fg = palette.normal, bg = palette.brights.black },
            TabLineFill = {},
            FloatBorder = { fg = palette.brights.black },
            FloatTitle = {},
            FloatFooter = { link = "FloatTitle" },

            MsgArea = {},
            MsgSeparator = { link = "StatusLine" },
            ModeMsg = { bold = true, fg = palette.normal },
            MoreMsg = { bold = true, fg = palette.normal },
            Question = { link = "MoreMsg" },
            WarningMsg = { fg = palette.ansi.yellow, bold = true },
            ErrorMsg = { fg = palette.ansi.red, bold = true },

            Pmenu = { fg = palette.normal, bg = palette.extra.gray1 },
            PmenuSel = { fg = palette.normal, bg = palette.extra.gray5 },
            PmenuMatch = { bold = true },
            PmenuMatchSel = { bold = true },
            PmenuKind = { link = "Pmenu" },
            PmenuKindSel = { link = "PmenuSel" },
            PmenuExtra = { link = "Pmenu" },
            PmenuExtraSel = { link = "PmenuSel" },
            PmenuSbar = { link = "Pmenu" },
            PmenuThumb = { bg = none },
            WildMenu = { link = "Pmenu" },

            Added = { fg = palette.ansi.green, bg = palette.extra.gray4 },
            Changed = { fg = palette.ansi.yellow, bg = palette.extra.gray1 },
            Removed = { fg = palette.ansi.red, bg = palette.extra.bg2 },
            DiffAdd = { link = "Added" },
            DiffChange = { link = "Changed" },
            DiffDelete = { link = "Removed" },
            DiffText = { fg = palette.normal, bg = palette.extra.gray5, bold = true },

            SpellBad = { undercurl = true, sp = palette.ansi.red },
            SpellCap = { undercurl = true, sp = palette.ansi.yellow },
            SpellLocal = { undercurl = true, sp = palette.ansi.blue },
            SpellRare = { undercurl = true, sp = palette.ansi.blue },

            Comment = { italic = true, nocombine = true, fg = palette.brights.black, bg = none },
            SpecialComment = { link = "Special" },
            Todo = { fg = palette.normal, bg = palette.ansi.cyan },
            Error = { fg = palette.normal },

            Constant = { bold = true, fg = palette.normal },
            String = { fg = palette.ansi.green },
            Character = { link = "String" },
            Number = { fg = palette.ansi.blue },
            Boolean = { fg = palette.ansi.blue, bold = true },
            Float = { link = "Number" },

            Identifier = { fg = palette.normal },
            Function = { fg = palette.ansi.yellow },

            Statement = { fg = palette.ansi.magenta },
            Conditional = { fg = palette.ansi.magenta },
            Repeat = { link = "Conditional" },
            Label = { link = "Conditional" },
            Operator = { fg = palette.normal },
            Keyword = { fg = palette.ansi.white, bold = true },
            Exception = { link = "Keyword" },

            PreProc = { fg = palette.ansi.white, bold = true },
            Include = { link = "PreProc" },
            Define = { link = "PreProc" },
            Macro = { link = "PreProc" },
            PreCondit = { link = "PreProc" },

            Type = { fg = palette.brights.white },
            StorageClass = { fg = palette.ansi.cyan },
            Structure = { link = "Type" },
            Typedef = { link = "Type" },

            -- Special = { fg = palette.normal },
            Special = { fg = palette.brights.black },
            SpecialChar = { link = "Special" },
            Tag = { fg = palette.normal },
            Delimiter = { link = "Special" },
            Debug = { link = "Special" },

            LspCodeLens = { fg = palette.normal },
            LspCodeLensSeparator = { fg = palette.normal },
            LspInlayHint = { fg = palette.normal, bg = palette.extra.gray2 },
            LspReferenceRead = { bg = palette.extra.gray4 },
            LspReferenceTarget = { link = "LspReferenceText" },
            LspReferenceText = { bg = palette.extra.gray4 },
            LspReferenceWrite = { bg = palette.extra.gray4 },
            LspSignatureActiveParameter = { fg = palette.normal },

            DiagnosticError = { fg = palette.ansi.red },
            DiagnosticWarn = { fg = palette.ansi.yellow },
            DiagnosticInfo = { fg = palette.ansi.blue },
            DiagnosticHint = { fg = palette.ansi.cyan },
            DiagnosticOk = { fg = palette.ansi.green },
            DiagnosticDeprecated = { strikethrough = true, sp = palette.ansi.red },
            DiagnosticUnnecessary = { link = "Comment" },

            DiagnosticFloatingError = { link = "DiagnosticError" },
            DiagnosticFloatingWarn = { link = "DiagnosticWarn" },
            DiagnosticFloatingInfo = { link = "DiagnosticInfo" },
            DiagnosticFloatingHint = { link = "DiagnosticHint" },
            DiagnosticFloatingOk = { link = "DiagnosticOk" },

            DiagnosticSignError = { link = "DiagnosticError" },
            DiagnosticSignWarn = { link = "DiagnosticWarn" },
            DiagnosticSignInfo = { link = "DiagnosticInfo" },
            DiagnosticSignHint = { link = "DiagnosticHint" },
            DiagnosticSignOk = { link = "DiagnosticOk" },

            DiagnosticUnderlineError = { undercurl = true, sp = palette.ansi.red },
            DiagnosticUnderlineWarn = { undercurl = true, sp = palette.ansi.yellow },
            DiagnosticUnderlineInfo = { undercurl = true, sp = palette.ansi.blue },
            DiagnosticUnderlineHint = { undercurl = true, sp = palette.ansi.cyan },
            DiagnosticUnderlineOk = { underline = true, sp = palette.ansi.green },

            DiagnosticVirtualTextError = { link = "DiagnosticError" },
            DiagnosticVirtualTextWarn = { link = "DiagnosticWarn" },
            DiagnosticVirtualTextInfo = { link = "DiagnosticInfo" },
            DiagnosticVirtualTextHint = { link = "DiagnosticHint" },
            DiagnosticVirtualTextOk = { link = "DiagnosticOk" },

            DiagnosticVirtualLinesError = { link = "DiagnosticError" },
            DiagnosticVirtualLinesWarn = { link = "DiagnosticWarn" },
            DiagnosticVirtualLinesInfo = { link = "DiagnosticInfo" },
            DiagnosticVirtualLinesHint = { link = "DiagnosticHint" },
            DiagnosticVirtualLinesOk = { link = "DiagnosticOk" },

            NvimInternalError = { fg = palette.normal, bg = "Red" },
            NvimSpacing = { link = "Normal" },

            NvimAssignment = { link = "Operator" },
            NvimPlainAssignment = { link = "NvimAssignment" },
            NvimAugmentedAssignment = { link = "NvimAssignment" },
            NvimAssignmentWithAddition = { link = "NvimAugmentedAssignment" },
            NvimAssignmentWithSubtraction = { link = "NvimAugmentedAssignment" },
            NvimAssignmentWithConcatenation = { link = "NvimAugmentedAssignment" },

            NvimOperator = { link = "Operator" },
            NvimUnaryOperator = { link = "NvimOperator" },
            NvimUnaryPlus = { link = "NvimUnaryOperator" },
            NvimUnaryMinus = { link = "NvimUnaryOperator" },
            NvimNot = { link = "NvimUnaryOperator" },
            NvimBinaryOperator = { link = "NvimOperator" },
            NvimComparison = { link = "NvimBinaryOperator" },
            NvimComparisonModifier = { link = "NvimComparison" },
            NvimBinaryPlus = { link = "NvimBinaryOperator" },
            NvimBinaryMinus = { link = "NvimBinaryOperator" },
            NvimConcat = { link = "NvimBinaryOperator" },
            NvimConcatOrSubscript = { link = "NvimConcat" },
            NvimOr = { link = "NvimBinaryOperator" },
            NvimAnd = { link = "NvimBinaryOperator" },
            NvimMultiplication = { link = "NvimBinaryOperator" },
            NvimDivision = { link = "NvimBinaryOperator" },
            NvimMod = { link = "NvimBinaryOperator" },
            NvimTernary = { link = "NvimOperator" },
            NvimTernaryColon = { link = "NvimTernary" },

            NvimParenthesis = { link = "Delimiter" },
            NvimLambda = { link = "NvimParenthesis" },
            NvimNestingParenthesis = { link = "NvimParenthesis" },
            NvimCallingParenthesis = { link = "NvimParenthesis" },
            NvimSubscript = { link = "NvimParenthesis" },
            NvimSubscriptBracket = { link = "NvimSubscript" },
            NvimSubscriptColon = { link = "NvimSubscript" },
            NvimCurly = { link = "NvimSubscript" },
            NvimContainer = { link = "NvimParenthesis" },
            NvimDict = { link = "NvimContainer" },
            NvimList = { link = "NvimContainer" },
            NvimColon = { link = "Delimiter" },
            NvimComma = { link = "Delimiter" },
            NvimArrow = { link = "Delimiter" },
            NvimFigureBrace = { link = "NvimInternalError" },

            NvimIdentifier = { link = "Identifier" },
            NvimIdentifierScope = { link = "NvimIdentifier" },
            NvimIdentifierScopeDelimiter = { link = "NvimIdentifier" },
            NvimIdentifierName = { link = "NvimIdentifier" },
            NvimIdentifierKey = { link = "NvimIdentifier" },
            NvimRegister = { link = "SpecialChar" },
            NvimOptionSigil = { link = "Type" },
            NvimOptionName = { link = "NvimIdentifier" },
            NvimOptionScope = { link = "NvimIdentifierScope" },
            NvimOptionScopeDelimiter = { link = "NvimIdentifierScopeDelimiter" },
            NvimEnvironmentSigil = { link = "NvimOptionSigil" },
            NvimEnvironmentName = { link = "NvimIdentifier" },

            NvimNumber = { link = "Number" },
            NvimFloat = { link = "NvimNumber" },
            NvimNumberPrefix = { link = "Type" },

            NvimString = { link = "String" },
            NvimStringBody = { link = "NvimString" },
            NvimStringQuote = { link = "NvimString" },
            NvimStringSpecial = { link = "SpecialChar" },
            NvimSingleQuote = { link = "NvimStringQuote" },
            NvimSingleQuotedBody = { link = "NvimStringBody" },
            NvimSingleQuotedQuote = { link = "NvimStringSpecial" },
            NvimSingleQuotedUnknownEscape = { link = "NvimInternalError" },
            NvimDoubleQuote = { link = "NvimStringQuote" },
            NvimDoubleQuotedBody = { link = "NvimStringBody" },
            NvimDoubleQuotedEscape = { link = "NvimStringSpecial" },
            NvimDoubleQuotedUnknownEscape = { link = "NvimInvalidValue" },

            NvimInvalid = { link = "Error" },
            NvimInvalidSpacing = { link = "ErrorMsg" },

            NvimInvalidAssignment = { link = "NvimInvalid" },
            NvimInvalidPlainAssignment = { link = "NvimInvalidAssignment" },
            NvimInvalidAugmentedAssignment = { link = "NvimInvalidAssignment" },
            NvimInvalidAssignmentWithAddition = { link = "NvimInvalidAugmentedAssignment" },
            NvimInvalidAssignmentWithSubtraction = { link = "NvimInvalidAugmentedAssignment" },
            NvimInvalidAssignmentWithConcatenation = { link = "NvimInvalidAugmentedAssignment" },

            NvimInvalidOperator = { link = "NvimInvalid" },
            NvimInvalidUnaryOperator = { link = "NvimInvalidOperator" },
            NvimInvalidUnaryPlus = { link = "NvimInvalidUnaryOperator" },
            NvimInvalidUnaryMinus = { link = "NvimInvalidUnaryOperator" },
            NvimInvalidNot = { link = "NvimInvalidUnaryOperator" },
            NvimInvalidBinaryOperator = { link = "NvimInvalidOperator" },
            NvimInvalidComparison = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidComparisonModifier = { link = "NvimInvalidComparison" },
            NvimInvalidBinaryPlus = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidBinaryMinus = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidConcat = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidConcatOrSubscript = { link = "NvimInvalidConcat" },
            NvimInvalidOr = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidAnd = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidMultiplication = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidDivision = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidMod = { link = "NvimInvalidBinaryOperator" },
            NvimInvalidTernary = { link = "NvimInvalidOperator" },
            NvimInvalidTernaryColon = { link = "NvimInvalidTernary" },

            NvimInvalidDelimiter = { link = "NvimInvalid" },
            NvimInvalidParenthesis = { link = "NvimInvalidDelimiter" },
            NvimInvalidLambda = { link = "NvimInvalidParenthesis" },
            NvimInvalidNestingParenthesis = { link = "NvimInvalidParenthesis" },
            NvimInvalidCallingParenthesis = { link = "NvimInvalidParenthesis" },
            NvimInvalidSubscript = { link = "NvimInvalidParenthesis" },
            NvimInvalidSubscriptBracket = { link = "NvimInvalidSubscript" },
            NvimInvalidSubscriptColon = { link = "NvimInvalidSubscript" },
            NvimInvalidCurly = { link = "NvimInvalidSubscript" },
            NvimInvalidContainer = { link = "NvimInvalidParenthesis" },
            NvimInvalidDict = { link = "NvimInvalidContainer" },
            NvimInvalidList = { link = "NvimInvalidContainer" },
            NvimInvalidColon = { link = "NvimInvalidDelimiter" },
            NvimInvalidComma = { link = "NvimInvalidDelimiter" },
            NvimInvalidArrow = { link = "NvimInvalidDelimiter" },
            NvimInvalidFigureBrace = { link = "NvimInvalidDelimiter" },

            NvimInvalidValue = { link = "NvimInvalid" },
            NvimInvalidIdentifier = { link = "NvimInvalidValue" },
            NvimInvalidIdentifierScope = { link = "NvimInvalidIdentifier" },
            NvimInvalidIdentifierScopeDelimiter = { link = "NvimInvalidIdentifier" },
            NvimInvalidIdentifierName = { link = "NvimInvalidIdentifier" },
            NvimInvalidIdentifierKey = { link = "NvimInvalidIdentifier" },
            NvimInvalidRegister = { link = "NvimInvalidValue" },
            NvimInvalidOptionSigil = { link = "NvimInvalidIdentifier" },
            NvimInvalidOptionName = { link = "NvimInvalidIdentifier" },
            NvimInvalidOptionScope = { link = "NvimInvalidIdentifierScope" },
            NvimInvalidOptionScopeDelimiter = { link = "NvimInvalidIdentifierScopeDelimiter" },
            NvimInvalidEnvironmentSigil = { link = "NvimInvalidOptionSigil" },
            NvimInvalidEnvironmentName = { link = "NvimInvalidIdentifier" },

            NvimInvalidNumber = { link = "NvimInvalidValue" },
            NvimInvalidFloat = { link = "NvimInvalidNumber" },
            NvimInvalidNumberPrefix = { link = "NvimInvalidNumber" },

            NvimInvalidString = { link = "NvimInvalidValue" },
            NvimInvalidStringBody = { link = "NvimStringBody" },
            NvimInvalidStringQuote = { link = "NvimInvalidString" },
            NvimInvalidStringSpecial = { link = "NvimStringSpecial" },
            NvimInvalidSingleQuote = { link = "NvimInvalidStringQuote" },
            NvimInvalidSingleQuotedBody = { link = "NvimInvalidStringBody" },
            NvimInvalidSingleQuotedQuote = { link = "NvimInvalidStringSpecial" },
            NvimInvalidSingleQuotedUnknownEscape = { link = "NvimInternalError" },
            NvimInvalidDoubleQuote = { link = "NvimInvalidStringQuote" },
            NvimInvalidDoubleQuotedBody = { link = "NvimInvalidStringBody" },
            NvimInvalidDoubleQuotedEscape = { link = "NvimInvalidStringSpecial" },
            NvimInvalidDoubleQuotedUnknownEscape = { link = "NvimInvalidValue" },
        },

        treesitter = {
            ["@attribute"] = { link = "Constant" },
            ["@attribute.builtin"] = { link = "Special" },

            ["@boolean"] = { link = "Boolean" },
            ["@number"] = { link = "Number" },
            ["@number.float"] = { link = "Float" },

            ["@character"] = { link = "Character" },
            ["@character.special"] = { link = "SpecialChar" },
            ["@string"] = { link = "String" },
            ["@string.escape"] = { link = "Normal" },
            ["@string.regexp"] = { link = "Normal" },
            ["@string.special"] = { link = "SpecialChar" },
            ["@string.special.url"] = { underline = true, italic = true, fg = palette.normal },

            ["@comment"] = { link = "Comment" },
            ["@comment.error"] = { fg = palette.normal, bg = palette.brights.red },
            ["@comment.note"] = { link = "DiagnosticInfo" },
            ["@comment.todo"] = { fg = palette.normal, bg = palette.extra.gray4 },
            ["@comment.warning"] = { fg = palette.normal, bg = palette.ansi.yellow },

            ["@constant"] = { link = "Constant" },
            ["@constant.builtin"] = { link = "Number" },

            ["@constructor"] = { link = "Normal" },
            ["@function"] = { link = "Function" },
            ["@function.builtin"] = { link = "Function" },

            ["@keyword"] = { link = "Keyword" },
            ["@keyword.modifier"] = { link = "StorageClass" },
            ["@keyword.type"] = { link = "StorageClass" },

            ["@label"] = { link = "@tag" },
            ["@tag"] = { link = "Tag" },

            ["@markup"] = { link = "Special" },
            ["@markup.heading"] = { link = "Title" },
            ["@markup.italic"] = { italic = true, fg = palette.normal },
            ["@markup.link"] = { underline = true, fg = palette.normal },
            ["@markup.strikethrough"] = { strikethrough = true, fg = palette.normal },
            ["@markup.strong"] = { bold = true, fg = palette.normal },
            ["@markup.underline"] = { link = "Underlined" },

            ["@module"] = { link = "Normal" },
            ["@module.builtin"] = { link = "@module" },

            ["@operator"] = { link = "Operator" },
            ["@punctuation"] = { link = "Delimiter" },
            ["@punctuation.bracket"] = { link = "Special" },
            ["@punctuation.special"] = { link = "Special" },

            ["@property"] = { link = "@variable.member" },
            ["@variable"] = { link = "Identifier" },
            ["@variable.builtin"] = { link = "Number" },
            ["@variable.parameter.builtin"] = { link = "@variable" },

            ["@type"] = { link = "Type" },
            ["@type.builtin"] = { link = "Type" },
        },

        lsp = {
            ["@lsp.type.class"]         = { link = "Normal" },
            ["@lsp.type.comment"]       = { link = "@comment" },
            ["@lsp.type.decorator"]     = { link = "@attribute" },
            ["@lsp.type.enum"]          = { link = "@type" },
            ["@lsp.type.enumMember"]    = { link = "@constant" },
            ["@lsp.type.event"]         = { link = "@type" },
            ["@lsp.type.function"]      = { link = "@function" },
            ["@lsp.type.interface"]     = { link = "@type" },
            ["@lsp.type.keyword"]       = { link = "@keyword" },
            ["@lsp.type.macro"]         = { link = "@constant.macro" },
            ["@lsp.type.method"]        = { link = "@function.method" },
            ["@lsp.type.modifier"]      = { link = "@type.qualifier" },
            ["@lsp.type.namespace"]     = { link = "@module" },
            ["@lsp.type.number"]        = { link = "@number" },
            ["@lsp.type.operator"]      = { link = "@operator" },
            ["@lsp.type.parameter"]     = { link = "@variable.parameter" },
            ["@lsp.type.property"]      = {},
            ["@lsp.type.regexp"]        = { link = "@string.regexp" },
            ["@lsp.type.string"]        = { link = "@string" },
            ["@lsp.type.struct"]        = { link = "@type" },
            ["@lsp.type.type"]          = { link = "@type" },
            ["@lsp.type.typeParameter"] = { link = "@type.definition" },
            ["@lsp.type.variable"]      = {},
        },
    },

    diff = {
        treesitter = {
            ["@diff"] = {},
            ["@diff.delta"] = { link = "Changed" },
            ["@diff.minus"] = { link = "Removed" },
            ["@diff.plus"] = { link = "Added" },
        },
    },

    mini = {
        vim = {
            MiniCompletionActiveParameter = { underline = true },
            MiniCompletionDeprecated = { strikethrough = true, fg = palette.normal },
            MiniCompletionInfoBorderOutdated = { fg = palette.normal },

            MiniAnimateCursor = { reverse = true, nocombine = true },
            MiniAnimateNormalFloat = { link = "NormalFloat" },
            MiniHipatternsFixme = { fg = palette.normal, bg = palette.extra.gray5 },
            MiniHipatternsHack = { fg = palette.normal, bg = palette.extra.gray1 },
            MiniHipatternsTodo = { fg = palette.normal, bg = palette.ansi.black },
            MiniHipatternsNote = { fg = palette.normal, bg = palette.extra.gray4 },

            MiniJump2dDim = { link = "Comment" },
            MiniJump2dSpot = { bold = true, fg = palette.normal, bg = palette.ansi.green },
            MiniJump2dSpotUnique = { bold = true, fg = palette.normal, bg = palette.ansi.cyan },
            MiniJump = { link = "SpellRare" },
            MiniJump2dSpotAhead = { nocombine = true, fg = palette.normal },

            MiniDiffSignAdd = { fg = palette.ansi.green, bold = true },
            MiniDiffSignDelete = { fg = palette.ansi.red, bold = true },
            MiniDiffSignChange = { fg = palette.ansi.yellow, bold = true },
            MiniDiffOverContext = { fg = palette.normal, bg = palette.ansi.black },
            MiniDiffOverChange = { link = "DiffChange" },
            MiniDiffOverDelete = { link = "DiffDelete" },
            MiniDiffOverAdd = { link = "DiffAdd" },

            MiniFilesCursorLine = { link = "CursorLine" },
            MiniFilesNormal = { fg = palette.normal },
            MiniFilesTitle = { link = "FloatTitle" },
            MiniFilesTitleFocused = { bold = true, fg = palette.normal },
            MiniFilesBorder = { link = "FloatBorder" },
            MiniFilesBorderModified = { link = "DiagnosticFloatingWarn" },
            MiniFilesDirectory = { link = "Directory" },
            MiniFilesFile = { fg = palette.normal },

            MiniIconsAzure = { fg = palette.ansi.blue },
            MiniIconsBlue = { fg = palette.ansi.blue },
            MiniIconsCyan = { fg = palette.ansi.cyan },
            MiniIconsGreen = { fg = palette.ansi.green },
            MiniIconsGrey = { fg = palette.brights.black },
            MiniIconsOrange = { fg = palette.brights.yellow },
            MiniIconsPurple = { fg = palette.ansi.magenta },
            MiniIconsRed = { fg = palette.ansi.red },
            MiniIconsYellow = { fg = palette.ansi.yellow },

            MiniNotifyBorder = { fg = palette.normal },
            MiniNotifyNormal = { link = "NormalFloat" },
            MiniNotifyLspProgress = { link = "MiniNotifyNormal" },
            MiniNotifyTitle = { fg = palette.normal },

            MiniPickHeader = { fg = palette.normal },
            MiniPickPreviewLine = { link = "CursorLine" },
            MiniPickPreviewRegion = { link = "IncSearch" },
            MiniPickMatchRanges = { link = "IncSearch" },
            MiniPickPromptCaret = { fg = palette.brights.black },
            MiniPickPromptPrefix = { fg = palette.brights.black },
            MiniPickPrompt = { fg = palette.normal },
            MiniPickBorder = { link = "FloatBorder" },
            MiniPickBorderBusy = { link = "DiagnosticFloatingWarn" },
            MiniPickBorderText = { link = "FloatTitle" },
            MiniPickIconDirectory = { link = "Directory" },
            MiniPickNormal = { link = "NormalFloat" },
            MiniPickIconFile = { link = "MiniPickNormal" },
            MiniPickMatchCurrent = { link = "CursorLine" },
            MiniPickMatchMarked = { link = "Visual" },
            MiniPickCursor = { nocombine = true, blend = 100 },

            MiniSurround = { link = "IncSearch" },

            MiniClueBorder = { link = "FloatBorder" },
            MiniClueDescGroup = { link = "DiagnosticFloatingWarn" },
            MiniClueDescSingle = { link = "NormalFloat" },
            MiniClueNextKey = { fg = palette.normal },
            MiniClueNextKeyWithPostkeys = { link = "DiagnosticFloatingError" },
            MiniClueSeparator = { fg = palette.normal },
            MiniClueTitle = { link = "FloatTitle" },

            MiniOperatorsExchangeFrom = { link = "IncSearch" },

            MiniIndentscopeSymbol = { fg = palette.extra.gray6 },
            MiniIndentscopePrefix = { nocombine = true },
        },
    },

    treesitter_context = {
        vim = {
            TreesitterContext = { link = "CursorLine" },
            TreesitterContextBottom = { link = "CursorLine" },
            TreesitterContextLineNumber = { link = "CursorLine" },
            TreesitterContextLineNumberBottom = { sp = palette.ansi.black },
            TreesitterContextSeparator = { link = "FloatBorder" },
        },
    },

    lsp = {
        lsp = {
            ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
            ["@lsp.typemod.method.defaultLibrary"] = { link = "@function.builtin" },

            ["@lsp.typemod.operator.injected"] = { link = "@operator" },
            ["@lsp.typemod.string.injected"] = { link = "@string" },
            ["@lsp.typemod.variable.injected"] = { link = "@variable" },
        },
    },

    treesitter = {
        treesitter = {
            ["@comment.hint"] = { link = "@comment.todo" },
            ["@comment.info"] = { link = "Todo" },

            ["@conceal"] = { link = "Conceal" },
            ["@none"] = {},

            ["@constant.macro"] = { link = "Macro" },

            ["@interface"] = {},
            ["@namespace"] = {},

            ["@keyword.exception"] = { link = "Keyword" },
            -- ["@keyword.function"] = { bold = true, fg = palette.brights.white },
            ["@keyword.operator"] = { link = "Keyword" },

            ["@markup.environment"] = { link = "Normal" },
            ["@markup.environment.name"] = { link = "Normal" },
            ["@markup.link.label"] = { link = "Special" },
            ["@markup.link.uri"] = { link = "@string.special.url" },
            ["@markup.list"] = { link = "Normal" },
            ["@markup.list.checked"] = { link = "@markup.list" },
            ["@markup.list.unchecked"] = { link = "@markup.list" },
            ["@markup.raw"] = { italic = true, fg = palette.normal },

            -- ["@punctuation.bracket"] = { fg = palette.brights.black },
            ["@string.special.symbol"] = { link = "@constant" },

            ["@tag.attribute"] = { link = "@variable.member" },
            ["@tag.delimiter"] = {},

            ["@type.qualifier"] = { link = "StorageClass" },

            ["@variable.member"] = { link = "@variable" },
            ["@variable.parameter"] = { link = "@variable" },
        },
    },

    ansible = {
        lsp = {
            -- ["@lsp.mod.definition.yaml.ansible"] = { fg = palette.ansi.yellow },
            ["@lsp.type.class.yaml.ansible"] = { link = "Function" },
            -- ["@lsp.type.keyword.yaml.ansible"] = { fg = palette.ansi.white, bold = true },
            ["@lsp.type.method.yaml.ansible"] = { link = "StorageClass" },
            -- ["@lsp.typemod.property.definition.yaml.ansible"] = { fg = palette.brights.white },
        },
    },

    bash = {
        treesitter = {
            ["@function.builtin.bash"] = { link = "Function" },
            ["@function.call.bash"] = { link = "Function" },
            ["@markup.list.bash"] = { link = "@punctuation.bash" },
            ["@number.bash"] = {},
            ["@operator.bash"] = { link = "Operator" },
            ["@punctuation.delimiter.bash"] = { link = "Normal" },
        },
    },

    c = {
        treesitter = {
            ["@constant.builtin.c"] = { link = "Boolean" },
            ["@function.call.c"] = { link = "Normal" },
            ["@keyword.conditional.ternary.c"] = { link = "Operator" },
        },
    },

    c_sharp = {
        treesitter = {
            ["@module.c_sharp"] = { link = "@module" },
        },
    },

    css = {
        treesitter = {
            ["@type.css"] = { link = "@tag" },
        },
    },

    elixir = {
        treesitter = {
            ["@module.elixir"] = { link = "@type" },
        },
    },

    gitignore = {
        treesitter = {
            ["@string.special.path.gitignore"] = { link = "Normal" },
        },
    },

    golang = {
        lsp = {
            ["@lsp.typemod.variable.readonly.go"] = { bold = true },
        },
        treesitter = {
            ["@module.go"] = {},
        },
    },

    html = {
        treesitter = {
            ["@constant.html"] = { link = "@tag" },
            ["@markup.heading.html"] = { link = "Normal" },
        },
    },

    javascript = {
        treesitter = {
            ["@tag.delimiter.javascript"] = { link = "@tag.attribute.javascript" },
            ["@tag.javascript"] = { link = "@type.javascript" },
        },
    },

    jinja = {
        treesitter = {
            ["@keyword.directive.jinja"] = { link = "PreProc" },
        },
    },

    json = {
        treesitter = {
            ["@property.json"] = { link = "@tag" },
        },
    },

    lua = {
        lsp = {
            ["@lsp.mod.global.lua"] = { bold = true, fg = palette.normal },
            ["@lsp.type.variable.lua"] = {},
        },
        treesitter = {
            ["@boolean.lua"] = { link = "Boolean" },
            ["@function.builtin.lua"] = { link = "Function" },
            ["@module.builtin.lua"] = { link = "@module.builtin" },
            ["@operator.lua"] = { link = "Operator" },
            ["@property.lua"] = { link = "@property" },
        },
    },

    luadoc = {
        treesitter = {
            ["@markup.list.luadoc"] = { link = "@markup.list" },
            ["@operator.luadoc"] = { link = "Operator" },
            ["@property.luadoc"] = { link = "@property.lua" },
            ["@variable.member.luadoc"] = { link = "@property.luadoc" },
        },
    },

    make = {
        treesitter = {
            ["@function.builtin.make"] = { link = "@constant" },
            ["@string.special.symbol.make"] = { link = "@function" },
        },
    },

    markdown = {
        treesitter = {
            ["@markup.quote.markdown"] = { link = "Normal" },
            ["@punctuation.delimiter.markdown"] = { link = "Normal" },
            ["@punctuation.delimiter.markdown_inline"] = { link = "Normal" },
        },
    },

    nix = {
        treesitter = {
            ["@string.special.path.nix"] = { link = "@string" },
            ["@variable.member.nix"] = { link = "@variable.member" },
            ["@variable.parameter.nix"] = { link = "@variable.parameter" },
        },
    },

    php = {
        treesitter = {
            ["@module.php"] = { link = "@constructor.php" },
        },
    },

    python = {
        lsp = {
            ["@lsp.type.class.python"] = { link = "@lsp.type.class" },
            ["@lsp.typemod.class.builtin.python"] = { italic = true, fg = palette.normal },
        },
        treesitter = {
            ["@module.python"] = {},
            ["@type.builtin.python"] = { link = "@constant" },
            ["@variable.member.python"] = { link = "@variable.member" },
        },
    },

    ruby = {
        treesitter = {
            ["@label.ruby"] = { link = "Normal" },
            ["@string.special.symbol.ruby"] = { link = "@constant" },
        },
    },

    rust = {
        treesitter = {
            ["@constant.builtin.rust"] = { link = "Number" },
            ["@keyword.directive.rust"] = { link = "PreProc" },
            ["@keyword.storage.lifetime.punctuation.rust"] = { link = "@markup.list.rust" },
            ["@keyword.storage.lifetime.rust"] = { link = "@tag.rust" },
            ["@module.rust"] = {},
        },
    },

    scss = {
        treesitter = {
            ["@property.scss"] = { link = "@constant" },
            ["@variable.scss"] = { link = "@variable.parameter" },
        },
    },

    sql = {
        treesitter = {
            ["@type.sql"] = { link = "@variable" },
            ["@variable.member.sql"] = { link = "@constant" },
            ["@variable.sql"] = { link = "@constant" },
        },
    },

    terraform = {
        lsp = {
            ["@lsp.mod.defaultLibrary.terraform"] = { fg = palette.normal, bold = true },
        },
    },

    tsx = {
        treesitter = {
            ["@tag.delimiter.tsx"] = { link = "@tag.attribute.tsx" },
            ["@tag.tsx"] = { link = "@type.tsx" },
        },
    },

    vimdoc = {
        treesitter = {
            ["@label.vimdoc"] = { link = "@keyword" },
            ["@variable.parameter.vimdoc"] = { link = "@variable.parameter" },
        },
    },

    yaml = {
        treesitter = {
            ["@boolean.yaml"] = { link = "Boolean" },
            ["@property.yaml"] = { link = "@tag" },
        },
    },
}

return M.apply_highlight()
