-- devel (1.6)
-- https://github.com/makestatic/devel.nvim

local c = {
	black = "#000000",
	gray = "#808080",
	white = "#ffffff",
	red = "#bf4040",
	green = "#539a42",
	blue = "#4c75b3",
	magenta = "#b920df",
	cyan = "#20dfdf",
	brown = "#A0522D",
	crline = "#1f1f1f",

	-- UI surfaces
	panel = "#141414",
	thumb = "#545454",

	-- dark tints of the palette, for diffs
	add_bg = "#0f240c",
	change_bg = "#0e1726",
	delete_bg = "#260d0d",
	text_bg = "#1d3150",

	-- grays for bars and the active quickfix line
	bar = "#262626",
	qfline = "#303030",
}

-- 256-color fallback, used only with 'notermguicolors'
local cterm = {
	[c.black] = 16,
	[c.gray] = 244,
	[c.white] = 231,
	[c.red] = 131,
	[c.green] = 71,
	[c.blue] = 67,
	[c.magenta] = 128,
	[c.cyan] = 44,
	[c.brown] = 130,
	[c.crline] = 234,
	[c.panel] = 233,
	[c.thumb] = 240,
	[c.add_bg] = 22,
	[c.change_bg] = 17,
	[c.delete_bg] = 52,
	[c.text_bg] = 24,
	[c.bar] = 235,
	[c.qfline] = 236,
}

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
	vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.o.termguicolors = true
vim.g.colors_name = "devel"

local function set(group, opts)
	if not opts.link then
		opts = vim.tbl_extend("force", {}, opts)
		-- black backgrounds are left unset, so the terminal's background shows through
		if opts.bg == c.black then
			opts.bg = nil
		end
		opts.ctermfg = cterm[opts.fg]
		opts.ctermbg = cterm[opts.bg]
		local attrs = {}
		for _, a in ipairs({ "bold", "underline", "undercurl", "reverse", "strikethrough", "italic" }) do
			attrs[a] = opts[a]
		end
		opts.cterm = attrs
	end
	vim.api.nvim_set_hl(0, group, opts)
end

local groups = {
	-- editor
	Normal = { fg = c.white, bg = c.black },
	NormalNC = { link = "Normal" },
	Cursor = { fg = c.black, bg = c.white },
	lCursor = { link = "Cursor" },
	TermCursor = { link = "Cursor" },
	CursorLine = { bg = c.crline },
	CursorColumn = { bg = c.crline },
	ColorColumn = { bg = c.crline },
	LineNr = { fg = c.brown, bg = c.black },
	CursorLineNr = { fg = c.brown, bg = c.black },
	SignColumn = { bg = c.black },
	CursorLineSign = { link = "SignColumn" },
	FoldColumn = { fg = c.gray, bg = c.black },
	CursorLineFold = { link = "FoldColumn" },
	Folded = { fg = c.gray, bg = c.panel },
	EndOfBuffer = { fg = c.blue }, -- the "~" lines, same color as comments
	NonText = { fg = c.thumb },
	Whitespace = { link = "NonText" },
	SpecialKey = { fg = c.blue },
	Conceal = { fg = c.gray },
	Directory = { fg = c.blue },
	Title = { fg = c.white, bold = true },

	-- splits and bars
	VertSplit = { fg = c.gray, bg = c.black },
	WinSeparator = { fg = c.gray, bg = c.black },
	StatusLine = { fg = c.white },
	StatusLineNC = { fg = c.gray },
	StatusLineTerm = { link = "StatusLine" },
	StatusLineTermNC = { link = "StatusLineNC" },
	WinBar = { fg = c.white, bg = c.black },
	WinBarNC = { fg = c.gray, bg = c.black },
	TabLine = { fg = c.gray, bg = c.black },
	TabLineSel = { fg = c.black, bg = c.white },
	TabLineFill = { bg = c.black },

	-- selection and search
	Visual = { bg = c.gray },
	VisualNOS = { link = "Visual" },
	Search = { fg = c.black, bg = c.brown },
	IncSearch = { fg = c.black, bg = c.green },
	CurSearch = { link = "IncSearch" },
	Substitute = { link = "IncSearch" },
	MatchParen = { fg = c.black, bg = c.magenta, bold = true },
	-- quickfix and location lists
	QuickFixLine = { bg = c.qfline }, -- current entry
	qfFileName = { fg = c.blue },
	qfSeparator = { fg = c.gray },
	qfLineNr = { fg = c.brown },
	qfError = { fg = c.red },
	qfMatch = { link = "Search" }, -- the result itself

	-- popups and floats
	NormalFloat = { fg = c.white, bg = c.black },
	FloatBorder = { fg = c.gray, bg = c.black },
	FloatTitle = { fg = c.brown, bg = c.black },
	Pmenu = { fg = c.white, bg = c.black },
	PmenuSel = { fg = c.brown, bg = c.crline },
	PmenuKind = { link = "Pmenu" },
	PmenuKindSel = { link = "PmenuSel" },
	PmenuExtra = { fg = c.gray, bg = c.black },
	PmenuExtraSel = { fg = c.gray, bg = c.crline },
	PmenuMatch = { fg = c.green, bg = c.black },
	PmenuMatchSel = { fg = c.green, bg = c.crline },
	PmenuSbar = { bg = c.black },
	PmenuThumb = { bg = c.gray },
	WildMenu = { fg = c.black, bg = c.brown },

	-- messages
	ErrorMsg = { fg = c.red },
	WarningMsg = { fg = c.brown },
	MoreMsg = { fg = c.green },
	ModeMsg = { fg = c.white },
	Question = { fg = c.green },
	MsgSeparator = { link = "WinSeparator" },

	-- syntax
	Comment = { fg = c.blue },
	Keyword = { fg = c.brown },
	Statement = { fg = c.brown },
	Conditional = { fg = c.brown },
	Repeat = { fg = c.brown },
	Label = { fg = c.brown },
	Exception = { fg = c.brown },
	KeywordFunction = { fg = c.brown },
	StorageClass = { link = "Type" },
	Structure = { link = "Type" },
	Typedef = { link = "Type" },
	Type = { fg = c.green },
	TypeBuiltin = { fg = c.green },
	String = { fg = c.red },
	Character = { fg = c.red },
	Number = { fg = c.red },
	Float = { link = "Number" },
	Boolean = { fg = c.red },
	Constant = { fg = c.magenta },
	ConstantBuiltin = { fg = c.magenta },
	Identifier = { fg = c.white },
	IdentifierBuiltin = { fg = c.magenta },
	Function = { fg = c.white },
	FunctionBuiltin = { fg = c.magenta },
	Operator = { fg = c.white },
	SpecialChar = { fg = c.magenta },
	Special = { fg = c.white },
	Tag = { fg = c.brown },
	Debug = { link = "Special" },
	SpecialComment = { link = "Comment" },
	PreProc = { fg = c.magenta },
	PreCondit = { link = "PreProc" },
	Include = { fg = c.magenta },
	Define = { fg = c.magenta },
	Macro = { fg = c.magenta },
	Delimiter = { fg = c.white },
	Underlined = { underline = true },
	Ignore = { fg = c.black },
	Error = { fg = c.red, bg = c.delete_bg },
	Todo = { fg = c.magenta, bold = true },
	Bold = { bold = true },
	Italic = { italic = true },

	-- spelling
	SpellBad = { undercurl = true, sp = c.red },
	SpellCap = { undercurl = true, sp = c.blue },
	SpellRare = { undercurl = true, sp = c.magenta },
	SpellLocal = { undercurl = true, sp = c.cyan },

	-- diff
	DiffAdd = { bg = c.add_bg },
	DiffChange = { bg = c.change_bg },
	DiffDelete = { fg = c.red, bg = c.delete_bg },
	DiffText = { fg = c.white, bg = c.text_bg },
	Added = { fg = c.green },
	Changed = { fg = c.blue },
	Removed = { fg = c.red },
	diffAdded = { link = "Added" },
	diffChanged = { link = "Changed" },
	diffRemoved = { link = "Removed" },

	-- compile-mode.nvim
	CompileModeMessage = { underline = true },
	CompileModeMessageRow = { fg = c.white },
	CompileModeMessageCol = { fg = c.red },
	CompileModeError = { fg = c.red },
	CompileModeWarning = { fg = c.magenta },
	CompileModeInfo = { fg = c.blue },
	CompileModeCommandOutput = { fg = c.green },
	CompileModeDirectoryMessage = { fg = c.magenta },
	CompileModeOutputFile = { fg = c.green },
	CompileModeCheckResult = { fg = c.red, bold = true },
	CompileModeCheckTarget = { fg = c.green },
	CompileModeErrorLocus = { link = "Visual" },
}

-- diagnostics
for name, color in pairs({
	Error = c.red,
	Warn = c.brown,
	Info = c.blue,
	Hint = c.gray,
	Ok = c.green,
}) do
	groups["Diagnostic" .. name] = { fg = color }
	groups["DiagnosticVirtualText" .. name] = { fg = color }
	groups["DiagnosticFloating" .. name] = { fg = color }
	groups["DiagnosticSign" .. name] = { fg = color, bg = c.black }
	groups["DiagnosticUnderline" .. name] = { underline = true, sp = color }
end
groups.DiagnosticDeprecated = { strikethrough = true, sp = c.gray }
groups.DiagnosticUnnecessary = { fg = c.gray }

-- gitsigns.nvim and vim-gitgutter
for kind, spec in pairs({
	Add = { fg = c.green, line = "DiffAdd" },
	Change = { fg = c.blue, line = "DiffChange" },
	Delete = { fg = c.red, line = "DiffDelete" },
}) do
	local sign = { fg = spec.fg, bg = c.black }
	groups["GitSigns" .. kind] = sign
	groups["GitSigns" .. kind .. "Nr"] = sign
	groups["GitSigns" .. kind .. "Ln"] = { link = spec.line }
	groups["GitGutter" .. kind] = sign
	groups["GitGutter" .. kind .. "LineNr"] = sign
	groups["GitGutter" .. kind .. "Line"] = { link = spec.line }
end

-- LSP
groups.LspReferenceText = { bg = c.crline }
groups.LspReferenceRead = { bg = c.crline }
groups.LspReferenceWrite = { bg = c.crline, underline = true }
groups.LspSignatureActiveParameter = { fg = c.brown, underline = true }
groups.LspInlayHint = { fg = c.thumb }
groups.LspCodeLens = { fg = c.thumb }

for group, opts in pairs(groups) do
	set(group, opts)
end

-- treesitter link map
local ts = {
	["@keyword"] = "Keyword",
	["@keyword.return"] = "Keyword",
	["@keyword.function"] = "KeywordFunction",
	["@keyword.operator"] = "Keyword",
	["@keyword.exception"] = "Exception",
	["@keyword.repeat"] = "Repeat",
	["@keyword.conditional"] = "Conditional",
	["@keyword.import"] = "Include",
	["@keyword.directive"] = "PreProc",
	["@keyword.modifier"] = "Type",
	["@keyword.type"] = "Type",
	["@type"] = "Type",
	["@type.builtin"] = "TypeBuiltin",
	["@type.definition"] = "Type",
	["@type.qualifier"] = "Type",
	["@type.qualifier.c"] = "Type",
	["@constant"] = "Constant",
	["@constant.builtin"] = "ConstantBuiltin",
	["@constant.macro"] = "Macro",
	["@boolean"] = "Boolean",
	["@number"] = "Number",
	["@number.float"] = "Number",
	["@float"] = "Number",
	["@string"] = "String",
	["@string.escape"] = "SpecialChar",
	["@string.regexp"] = "String",
	["@string.special"] = "String",
	["@character"] = "Character",
	["@function"] = "Function",
	["@function.call"] = "Function",
	["@function.builtin"] = "FunctionBuiltin",
	["@function.method"] = "Function",
	["@method"] = "Function",
	["@constructor"] = "Function",
	["@module"] = "Identifier",
	["@namespace"] = "Identifier",
	["@property"] = "Identifier",
	["@field"] = "Identifier",
	["@parameter"] = "Identifier",
	["@variable"] = "Identifier",
	["@variable.builtin"] = "IdentifierBuiltin",
	["@variable.member"] = "Identifier",
	["@variable.parameter"] = "Identifier",
	["@operator"] = "Operator",
	["@punctuation.delimiter"] = "Delimiter",
	["@punctuation.bracket"] = "Delimiter",
	["@punctuation.special"] = "SpecialChar",
	["@tag"] = "Tag",
	["@tag.attribute"] = "Identifier",
	["@tag.delimiter"] = "Delimiter",
	["@preproc"] = "PreProc",
	["@include"] = "Include",
	["@define"] = "Define",
	["@macro"] = "Macro",
	["@comment"] = "Comment",
	["@comment.todo"] = "Todo",
	["@comment.note"] = "Todo",
	["@comment.warning"] = "Todo",
	["@comment.error"] = "Todo",
	["@text.todo"] = "Todo",
	["@markup.heading"] = "Title",
	["@markup.strong"] = "Bold",
	["@markup.italic"] = "Italic",
	["@markup.raw"] = "String",
	["@markup.link"] = "Underlined",
	["@markup.link.url"] = "Underlined",
	["@markup.list"] = "Keyword",
	["@markup.quote"] = "Comment",
	["@text.title"] = "Title",
	["@text.literal"] = "String",
	["@text.uri"] = "Underlined",
	["@diff.plus"] = "Added",
	["@diff.delta"] = "Changed",
	["@diff.minus"] = "Removed",

	-- LSP semantic tokens override treesitter, so they follow the same palette
	["@lsp.type.class"] = "Type",
	["@lsp.type.enum"] = "Type",
	["@lsp.type.interface"] = "Type",
	["@lsp.type.struct"] = "Type",
	["@lsp.type.type"] = "Type",
	["@lsp.type.typeParameter"] = "Type",
	["@lsp.type.enumMember"] = "Constant",
	["@lsp.type.function"] = "Function",
	["@lsp.type.method"] = "Function",
	["@lsp.type.macro"] = "Macro",
	["@lsp.type.decorator"] = "Macro",
	["@lsp.type.namespace"] = "Identifier",
	["@lsp.type.property"] = "Identifier",
	["@lsp.type.parameter"] = "Identifier",
	["@lsp.typemod.function.defaultLibrary"] = "FunctionBuiltin",
	["@lsp.typemod.variable.defaultLibrary"] = "IdentifierBuiltin",
}

for group, link in pairs(ts) do
	set(group, { link = link })
end

-- let treesitter keep coloring these (e.g. builtins, comment tags)
set("@lsp.type.variable", {})
set("@lsp.type.comment", {})

-- terminal colors
local terminal = {
	c.black,
	c.red,
	c.green,
	c.blue,
	c.blue,
	c.magenta,
	c.cyan,
	c.white,
	c.gray,
	c.red,
	c.green,
	c.blue,
	c.blue,
	c.magenta,
	c.cyan,
	c.white,
}
for i, color in ipairs(terminal) do
	vim.g["terminal_color_" .. (i - 1)] = color
end

-- highlight "TODO:", "FIXME:" etc. even without a treesitter parser
local function match_todo()
	if vim.g.colors_name == "devel" then
		if not vim.w.devel_todo then
			vim.w.devel_todo = vim.fn.matchadd("Todo", [[\C\<\%(TODO\|FIXME\|XXX\|HACK\|NOTE\|BUG\):]], -1)
		end
	elseif vim.w.devel_todo then
		pcall(vim.fn.matchdelete, vim.w.devel_todo)
		vim.w.devel_todo = nil
	end
end

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter", "ColorScheme" }, {
	group = vim.api.nvim_create_augroup("devel_todo", { clear = true }),
	callback = match_todo,
})
match_todo()

-- highlight the matched text of each result in quickfix and location lists
local qf_ns = vim.api.nvim_create_namespace("devel_qf")

-- byte range of the match inside item.text (0-based, end exclusive)
local function qf_range(item, title)
	-- :vimgrep and most LSP lists tell where the match ends
	if item.col > 0 and item.end_col > item.col then
		local last = item.end_lnum > item.lnum and #item.text or item.end_col - 1
		return item.col - 1, last
	end
	-- :grep does not, so look for its first non-flag argument, literally
	local pattern = title:match("^:%s*l?grep(.*)")
	if not pattern then
		return
	end
	for word in pattern:gmatch("%S+") do
		if word ~= "-n" and word:sub(1, 1) ~= "-" then
			word = word:gsub("^[\"']", ""):gsub("[\"']$", "")
			local from, to = item.text:find(word, math.max(item.col, 1), true)
			if from then
				return from - 1, to
			end
			return
		end
	end
end

local function highlight_qf(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	vim.api.nvim_buf_clear_namespace(buf, qf_ns, 0, -1)
	local win = vim.fn.bufwinid(buf)
	if vim.g.colors_name ~= "devel" or win == -1 then
		return
	end

	local what = { items = 0, title = 0 }
	local list = vim.fn.getwininfo(win)[1].loclist == 1 and vim.fn.getloclist(win, what) or vim.fn.getqflist(what)

	for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
		local item = list.items[row]
		if item then
			local from, to = qf_range(item, list.title)
			-- the list shows item.text without its indentation, after "file|position| "
			local text = item.text:gsub("^%s+", "")
			local indent = #item.text - #text
			local second_bar = line:find("|", (line:find("|", 1, true) or #line) + 1, true)
			local start = second_bar and line:find(text, second_bar + 1, true)
			if from and start then
				local first = start - 1 + math.max(from - indent, 0)
				local last = math.min(start - 1 + to - indent, #line)
				if last > first then
					vim.api.nvim_buf_set_extmark(buf, qf_ns, row - 1, first, { end_col = last, hl_group = "qfMatch" })
				end
			end
		end
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("devel_qf", { clear = true }),
	pattern = "qf",
	callback = function(args)
		vim.schedule(function() highlight_qf(args.buf) end)
	end,
})

-- a list that is already open when the colorscheme loads
for _, win in ipairs(vim.api.nvim_list_wins()) do
	local buf = vim.api.nvim_win_get_buf(win)
	if vim.bo[buf].buftype == "quickfix" then
		highlight_qf(buf)
	end
end
