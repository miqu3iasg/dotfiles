-- lua/modules/notes.lua

-- Flat Markdown note vault behind the `:Notes*` commands: drafts, typed
-- notes from templates, daily notes, task capture and search.
--
-- The vault is `$NOTES_DIR`, or `~/dev/notes` when unset. Only `.md`
-- files directly in its root are notes.
--
-- The search (`:NotesFiles`, `:NotesGrep`) runs on fzf-lua, which needs fzf
-- and ripgrep.
--
-- $ sudo pacman -S fzf ripgrep
--
-- See: doc/modules.md
-- See: lua/plugins/markdown.lua
-- See: lua/config/keymaps/files.lua
-- See: ~/dev/notes/README.md

local M = {}

local uv = vim.uv or vim.loop
local WARN, ERROR = vim.log.levels.WARN, vim.log.levels.ERROR

local DEFAULT_VAULT = "~/dev/notes"
local SLUG_MAX = 80
-- One UTF-8 character: a lead byte followed by its continuation bytes.
local UTF8_CHAR = "[%z\1-\127\194-\244][\128-\191]*"

---Provisional type: no template on disk, created with a built-in frontmatter
local DRAFT = "draft"

---Note types offered by `:NotesNew`, besides `draft`
---@type string[]
local TYPES = { "bug", "content", "doc", "idea", "script", "snippet" }

---Accented characters mapped to their ASCII fold, built from `base = "chars"` groups
---@type table<string, string>
local ACCENTS = {}
for base, chars in pairs({
	a = "áàâãäå",
	e = "éèêë",
	i = "íìîï",
	o = "óòôõö",
	u = "úùûü",
	c = "ç",
	n = "ñ",
	y = "ýÿ",
	ae = "æ",
	oe = "œ",
	ss = "ß",
}) do
	for ch in chars:gmatch(UTF8_CHAR) do
		ACCENTS[ch] = base
	end
end

---Show a message titled "Notes"
---@param msg string
---@param level? integer `vim.log.levels` value, INFO by default
local function notify(msg, level) vim.notify(msg, level or vim.log.levels.INFO, { title = "Notes" }) end

---Format a time with `os.date`, typed as a string
---@param fmt string `strftime` format
---@param t? integer time, now by default
---@return string formatted
local function date(fmt, t)
	return os.date(fmt, t) --[[@as string]]
end

---Return the current time as a file name stamp and as an ISO timestamp
---@return string ts `YYYYMMDD-HHmmss`
---@return string iso `YYYY-MM-DDTHH:MM:SS`, local time
local function now()
	local t = os.time()
	return date("%Y%m%d-%H%M%S", t), date("%Y-%m-%dT%H:%M:%S", t)
end

-- Vault

---Resolve the vault directory without checking that it exists
---@return string dir
local function vault_dir()
	local dir = vim.env.NOTES_DIR
	if not dir or dir == "" then
		dir = DEFAULT_VAULT
	end
	dir = vim.fs.normalize(dir)
	return uv.fs_realpath(dir) or dir
end

---Return the vault directory, or notify and return nil when it is missing
---@return string? dir
local function require_vault()
	local dir = vault_dir()
	local stat = uv.fs_stat(dir)
	if not (stat and stat.type == "directory") then
		notify("Vault not found: " .. dir, ERROR)
		return nil
	end
	return dir
end

---Return the vault directory
---@return string dir
function M.vault() return vault_dir() end

---Check whether a path is a note of the vault
---`README.md` and everything under `_templates/` or `attachments/` are not notes
---@param path? string
---@return boolean is_note
function M.is_note_path(path)
	if not path or path == "" or not path:match("%.md$") then
		return false
	end
	if vim.fs.basename(path) == "README.md" then
		return false
	end
	local dir = uv.fs_realpath(vim.fs.dirname(path))
	return dir ~= nil and dir == vault_dir()
end

-- Names

---Normalize a title into a lowercase ASCII slug
---@param title string
---@return string slug
function M.slugify(title)
	local s = vim.fn.tolower(title):gsub(UTF8_CHAR, ACCENTS)
	s = s:gsub("%s+", "-"):gsub("[^a-z0-9%-]", ""):gsub("%-+", "-"):gsub("^%-", ""):gsub("%-$", "")
	if #s > SLUG_MAX then
		s = s:sub(1, SLUG_MAX):gsub("%-+$", "")
	end
	return s
end

---@class notes.NameInfo
---@field type string note type, or `daily` and `draft`
---@field ts string timestamp `YYYYMMDD-HHmmss` taken from the file name

---Parse a note file name into its type and timestamp
---Return nil when the name breaks the convention
---@param name string file name, without directory
---@return notes.NameInfo? info
function M.parse_name(name)
	local daily = name:match("^daily%-(%d%d%d%d%d%d%d%d)%.md$")
	if daily then
		-- Midnight places the daily after the typed notes of its own day.
		return { type = "daily", ts = daily .. "-000000" }
	end
	local type_, ts = name:match("^(%a+)%-(%d%d%d%d%d%d%d%d%-%d%d%d%d%d%d)")
	if type_ and (type_ == DRAFT or vim.list_contains(TYPES, type_)) then
		return { type = type_, ts = ts }
	end
end

-- Files

---Read a whole file, nil when it cannot be opened
---@param path string
---@return string? content
local function read_file(path)
	local fh = io.open(path, "rb")
	if not fh then
		return nil
	end
	local data = fh:read("*a")
	fh:close()
	return data
end

---Create a file that must not exist yet, never touching an existing one
---@param path string
---@param content string
---@return boolean? ok
---@return string? err
local function write_new(path, content)
	local fd, err = uv.fs_open(path, "wx", 438)
	if not fd then
		return nil, err
	end
	uv.fs_write(fd, content, 0)
	uv.fs_close(fd)
	return true
end

---List the notes of the vault, newest first by the timestamp in the name
---Names that break the convention go last, and ties are broken by name
---@return string[] names
function M.notes()
	local names = {}
	for name, kind in vim.fs.dir(vault_dir()) do
		if kind == "file" and name:match("%.md$") and name ~= "README.md" then
			names[#names + 1] = name
		end
	end
	local key = {}
	for _, name in ipairs(names) do
		local info = M.parse_name(name)
		key[name] = info and info.ts or ""
	end
	table.sort(names, function(a, b)
		if key[a] ~= key[b] then
			return key[a] > key[b]
		end
		return a < b
	end)
	return names
end

-- Frontmatter: only the initial `---` block, handled line by line, no YAML parser.

---Find the closing `---` of the frontmatter, 0 when there is none
---@param lines string[] lines of the note
---@return integer index
local function fm_end(lines)
	if lines[1] ~= "---" then
		return 0
	end
	for i = 2, #lines do
		if lines[i] == "---" then
			return i
		end
	end
	return 0
end

---Read a frontmatter value, unquoted
---Return nil when the key is missing or empty
---@param lines string[] lines of the note
---@param key string plain key name, not a pattern
---@return string? value
local function fm_get(lines, key)
	for i = 2, fm_end(lines) - 1 do
		local v = lines[i]:match("^" .. key .. ":%s*(.-)%s*$")
		if v then
			v = v:match('^"(.*)"$') or v
			return v ~= "" and v or nil
		end
	end
end

-- Templates

---Build the content of a draft: a frontmatter and an empty body
---Drafts have no template on disk, so this is their only source
---@param iso string ISO timestamp for `date`
---@return string content
local function draft_content(iso) return ("---\ndescription:\naliases: []\ndate: %s\n---\n\n"):format(iso) end

---List the templates that can be inserted into a note
---Every `.md` file of `_templates/` counts, whether or not it is a note type,
---sorted by name, with `draft` last because it has no file on disk
---@return string[] names
local function template_names()
	local names = {}
	for name, kind in vim.fs.dir(vault_dir() .. "/_templates") do
		local base = name:match("^(.+)%.md$")
		if kind == "file" and base and base ~= DRAFT then
			names[#names + 1] = base
		end
	end
	table.sort(names)
	names[#names + 1] = DRAFT
	return names
end

---Read a template from `_templates/`, or build it for `draft`
---@param name string template name, without extension
---@return string? content
---@return string? err
local function read_template(name)
	if name == DRAFT then
		return draft_content("{{date}}")
	end
	local path = ("%s/_templates/%s.md"):format(vault_dir(), name)
	local content = read_file(path)
	if not content then
		return nil, "Template not found: " .. path
	end
	return content
end

---Format tokens of `{{date:FORMAT}}`, longest first so that `YYYY` wins over `YY`
---@type string[][]
local DATE_TOKENS = {
	{ "YYYY", "%Y" },
	{ "MMMM", "%B" },
	{ "dddd", "%A" },
	{ "MMM", "%b" },
	{ "ddd", "%a" },
	{ "YY", "%y" },
	{ "MM", "%m" },
	{ "DD", "%d" },
	{ "HH", "%H" },
	{ "mm", "%M" },
	{ "ss", "%S" },
}

---Format a time with a `YYYY-MM-DD` style pattern, other characters stay as they are
---@param fmt string pattern such as `DD/MM/YYYY`
---@param t integer time
---@return string formatted
local function format_date(fmt, t)
	local out, i = {}, 1
	while i <= #fmt do
		local matched = false
		for _, tok in ipairs(DATE_TOKENS) do
			if fmt:sub(i, i + #tok[1] - 1) == tok[1] then
				out[#out + 1] = date(tok[2], t)
				i = i + #tok[1]
				matched = true
				break
			end
		end
		if not matched then
			out[#out + 1] = fmt:sub(i, i)
			i = i + 1
		end
	end
	return table.concat(out)
end

---Substitute `{{date}}` and `{{date:FORMAT}}`, the only placeholders
---A quoted `"{{date}}"` is written bare, as a YAML timestamp
---`{{date:FORMAT}}` accepts `YYYY YY MMMM MMM MM DD dddd ddd HH mm ss`
---@param content string template text
---@param iso string ISO timestamp for `{{date}}`
---@param t? integer time for `{{date:FORMAT}}`, now by default
---@return string rendered
local function render(content, iso, t)
	t = t or os.time()
	content = content:gsub('"{{date}}"', function() return iso end)
	content = content:gsub("{{date}}", function() return iso end)
	return (content:gsub("{{date:([^}]+)}}", function(fmt) return format_date(fmt, t) end))
end

-- Creation

---Open a file in the current window
---@param path string
local function open(path) vim.cmd.edit(vim.fn.fnameescape(path)) end

---Open a draft with the cursor at the end, in insert mode
---@param path string
local function open_draft(path)
	open(path)
	vim.cmd("normal! G")
	vim.cmd.startinsert()
end

---Create a note from its template, or a draft from the built-in frontmatter
---Return nil and a message when the type is invalid, the template is missing or the file exists, writing nothing
---@param type_ string note type, one of `TYPES` or `draft`
---@param title? string used only for the file name
---@return string? path
---@return string? err
function M.create(type_, title)
	if type_ ~= DRAFT and not vim.list_contains(TYPES, type_) then
		return nil, "Invalid type: " .. tostring(type_)
	end

	local template, terr = read_template(type_)
	if not template then
		return nil, terr
	end

	local ts, iso = now()
	local slug = M.slugify(vim.trim(title or ""))
	local name = type_ .. "-" .. ts .. (slug ~= "" and "-" .. slug or "") .. ".md"
	local path = vault_dir() .. "/" .. name
	local ok, werr = write_new(path, render(template, iso))
	if not ok then
		return nil, "Could not create " .. path .. ": " .. tostring(werr)
	end
	return path
end

---Create and open a draft in insert mode
---Without a title there are no prompts, and the draft is left untitled
---@param title? string
function M.new_draft(title)
	if not require_vault() then
		return
	end
	local path, err = M.create(DRAFT, title)
	if not path then
		return notify(err --[[@as string]], ERROR)
	end
	open_draft(path)
end

---Return the time of the day `offset` days from today, at noon
---@param offset integer days from today, negative for the past
---@return integer time
local function daily_time(offset)
	-- `os.time` normalizes the day overflow, and noon keeps DST shifts from
	-- moving the day.
	local t = os.date("*t") --[[@as osdate]]
	return os.time({ year = t.year, month = t.month, day = t.day + offset, hour = 12 })
end

---Return the compact date of the day `offset` days from today
---@param offset integer days from today, negative for the past
---@return string compact `YYYYMMDD`
local function daily_date(offset) return date("%Y%m%d", daily_time(offset)) end

---Open the daily note of `offset` days from today
---Create it from the `daily` template when it does not exist
---@param offset? integer days from today, 0 by default
---@return string? path
function M.daily(offset)
	local dir = require_vault()
	if not dir then
		return
	end
	offset = offset or 0
	local path = ("%s/daily-%s.md"):format(dir, daily_date(offset))
	if not uv.fs_stat(path) then
		local template, err = read_template("daily")
		if not template then
			return notify(err --[[@as string]], ERROR)
		end
		-- `{{date:FORMAT}}` takes the day of the note, `{{date}}` the current time.
		local ok, werr = write_new(path, render(template, select(2, now()), daily_time(offset)))
		-- EEXIST: another session created it first, open theirs.
		if not ok and not tostring(werr):find("EEXIST", 1, true) then
			return notify("Could not create " .. path .. ": " .. tostring(werr), ERROR)
		end
	end
	open(path)
	return path
end

---Append a Markdown task to `TODO.md` in the vault root
---Create the file when missing, and ask for the text when `title` is omitted
---@param title? string
function M.capture(title)
	local dir = require_vault()
	if not dir then
		return
	end
	if not title or title == "" then
		return vim.ui.input({ prompt = "Task: " }, function(t)
			if t and t ~= "" then
				M.capture(t)
			end
		end)
	end
	local path = dir .. "/TODO.md"
	local fh, err = io.open(path, "a")
	if not fh then
		return notify("Could not append to " .. path .. ": " .. tostring(err), ERROR)
	end
	fh:write("- [ ] ", title, "\n")
	fh:close()
	vim.cmd.checktime() -- reload TODO.md if it is open
	notify("Captured: " .. title)
end

-- Templates in an existing note

---Apply a template to a note
---Replace the frontmatter by the template one and insert the template body below the cursor
---@param buf integer
---@param name string template name, without extension
local function insert_template(buf, name)
	local template, err = read_template(name)
	if not template then
		return notify(err --[[@as string]], ERROR)
	end

	local old = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	local old_end = fm_end(old) -- 0 when the note has no frontmatter

	-- The note keeps its own date, so applying a template never changes it.
	local rendered = render(template, fm_get(old, "date") or select(2, now()))
	local new = vim.split(rendered, "\n", { plain = true })
	local new_end = fm_end(new)

	-- A template without frontmatter leaves the note's own untouched.
	local fm = new_end > 0 and vim.list_slice(new, 1, new_end) or vim.list_slice(old, 1, old_end)
	if old_end == 0 and #fm > 0 then
		fm[#fm + 1] = ""
	end
	local body = vim.list_slice(new, new_end + 1)
	if body[#body] == "" then
		body[#body] = nil
	end

	-- Body first, so that the frontmatter replacement does not shift its row.
	-- It goes below the cursor, never inside the old frontmatter.
	if vim.trim(table.concat(body, "\n")) ~= "" then
		local row = math.max(vim.api.nvim_win_get_cursor(0)[1], old_end)
		vim.api.nvim_buf_set_lines(buf, row, row, false, body)
	end
	vim.api.nvim_buf_set_lines(buf, 0, old_end, false, fm)
end

-- Prompts

---Sentinel returned by `input()` when the prompt is cancelled
local CANCEL = "\1<cancel>"

---Candidates offered by the prompt that is currently open
---@type string[]
local complete_items = {}

---Completion function of the prompts, called by Vim through `v:lua`
---`customlist` does not filter, so the prefix match is done here
---@param lead string text typed so far
---@return string[] matches
function _G.NotesPromptComplete(lead)
	lead = lead:lower()
	return vim.tbl_filter(function(item) return vim.startswith(item:lower(), lead) end, complete_items)
end

---Read a line on the command line, with completion when `items` is given
---The prompt starts empty, and `<Tab>` opens the completion menu
---@param prompt string full prompt text
---@param items? string[] completion candidates
---@return string? answer nil when cancelled, `""` when left empty
local function ask(prompt, items)
	complete_items = items or {}
	local ok, result = pcall(vim.fn.input, {
		prompt = prompt,
		default = "",
		completion = items and "customlist,v:lua.NotesPromptComplete" or nil,
		cancelreturn = CANCEL,
	})
	vim.cmd("redraw")
	complete_items = {}

	if not ok or result == CANCEL then
		print("Quit")
		return nil
	end
	return result
end

---Ask for one of `items`, asking again on an unknown answer
---An unambiguous prefix is accepted, so `sn<CR>` picks `snippet`
---An empty answer picks `default` when there is one
---@param prompt string full prompt text
---@param items string[]
---@param default? string item picked by an empty answer
---@return string? item nil when cancelled
local function choose(prompt, items, default)
	while true do
		local answer = ask(prompt, items)
		if answer == nil then
			return nil
		end
		answer = vim.trim(answer)
		if answer == "" and default then
			return default
		end
		if vim.list_contains(items, answer) then
			return answer
		end
		local matches = vim.tbl_filter(function(item) return answer ~= "" and vim.startswith(item, answer) end, items)
		if #matches == 1 then
			return matches[1]
		end
		notify(("Unknown choice: %q"):format(answer), WARN)
	end
end

---Create a note, picking its type and asking for an optional title
---An empty type creates a draft, and an empty title leaves the slug out of the
---file name (`type-timestamp.md`); cancelling at any step creates nothing
function M.new_note()
	if not require_vault() then
		return
	end
	local types = vim.list_extend(vim.deepcopy(TYPES), { DRAFT })

	local type_ = choose("Note type (or leave empty to default): ", types, DRAFT)
	if not type_ then
		return
	end

	local title = ask("Note title (optional): ")
	if title == nil then
		return
	end

	local path, err = M.create(type_, title)
	if not path then
		return notify(err --[[@as string]], ERROR)
	end
	if type_ == DRAFT then
		open_draft(path)
	else
		open(path)
	end
end

---Pick a template and insert it into the current Markdown buffer
---The buffer needs a name but not a file on disk, so a new unsaved note works
function M.template()
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].buftype ~= "" or vim.bo[buf].filetype ~= "markdown" then
		return notify("Not a Markdown buffer (filetype: " .. vim.bo[buf].filetype .. ")", WARN)
	end
	if vim.api.nvim_buf_get_name(buf) == "" then
		return notify("Save the buffer first so it has a name", WARN)
	end

	local names = template_names()
	local name = choose(("Template (%s): "):format(table.concat(names, "/")), names)
	if name and vim.api.nvim_buf_is_valid(buf) then
		insert_template(buf, name)
	end
end

-- Search

---Load fzf-lua and return it, notifying when it is missing
---@return table? fzf
local function require_fzf()
	-- fzf-lua is lazy-loaded on Markdown buffers; force the load so the
	-- search commands work from any buffer.
	-- See: lua/plugins/markdown.lua
	pcall(function() require("lib.lazy").load("fzf-lua") end)
	local ok, fzf = pcall(require, "fzf-lua")
	if not ok then
		notify("fzf-lua is required for searching", ERROR)
		return nil
	end
	return fzf
end

---Search notes by file name with a preview
---Templates and attachments are not listed
function M.find_files()
	local dir = require_vault()
	local fzf = dir and require_fzf()
	if not (dir and fzf) then
		return
	end
	local names = M.notes()
	if #names == 0 then
		return notify("No notes found", WARN)
	end
	fzf.fzf_exec(names, {
		cwd = dir,
		prompt = "Find notes: ",
		previewer = "builtin",
		actions = fzf.defaults.actions.files,
		fzf_opts = { ["--tiebreak"] = "index" }, -- keep newest first on ties
	})
end

---Search the content of the notes with live ripgrep
---Only the `.md` files in the vault root are searched, `README.md` excluded
function M.grep()
	local dir = require_vault()
	local fzf = dir and require_fzf()
	if not (dir and fzf) then
		return
	end
	fzf.live_grep({
		cwd = dir,
		prompt = "Grep notes: ",
		-- `--max-depth=1` keeps `_templates/` and `attachments/` out of the results.
		rg_opts = "--column --line-number --no-heading --color=always --smart-case"
			.. " --max-columns=4096 --max-depth=1 -g '*.md' -g '!README.md' -e",
	})
end

-- Navigation

---Reopen the most recently used note other than the current one
---Look at the listed buffers first, then at `v:oldfiles`
function M.last()
	if not require_vault() then
		return
	end
	local here = vim.api.nvim_buf_get_name(0)
	local bufs = vim.fn.getbufinfo({ buflisted = 1 })
	table.sort(bufs, function(a, b) return a.lastused > b.lastused end)
	local candidates = vim.tbl_map(function(b) return b.name end, bufs)
	vim.list_extend(candidates, vim.v.oldfiles)
	for _, path in ipairs(candidates) do
		if path ~= here and M.is_note_path(path) and uv.fs_stat(path) then
			return open(path)
		end
	end
	notify("No note history yet", WARN)
end

---Open the vault folder in Neovim
function M.open_vault()
	local dir = require_vault()
	if dir then
		open(dir)
	end
end

-- Commands

---Install the `:Notes*` commands
function M.setup()
	local cmd = vim.api.nvim_create_user_command

	cmd("NotesNew", function() M.new_note() end, {
		desc = "Notes: new note, asks for the type (draft by default) and an optional title",
	})
	cmd("NotesTemplate", function() M.template() end, { desc = "Notes: insert a template into the note" })
	cmd("NotesDraft", function(o) M.new_draft(o.args) end, {
		nargs = "*",
		desc = "Notes: quick draft, optional title as argument, no prompts",
	})
	cmd("NotesFiles", M.find_files, { desc = "Notes: find notes by name" })
	cmd("NotesGrep", M.grep, { desc = "Notes: search note contents" })
	cmd("NotesLast", M.last, { desc = "Notes: reopen the last note" })
	cmd("NotesOpen", M.open_vault, { desc = "Notes: open the vault folder" })
	cmd("NotesCapture", function(o) M.capture(o.args) end, {
		nargs = "*",
		desc = "Notes: capture a task into TODO.md, asks for the text without one",
	})
	cmd("NotesDaily", function(o) M.daily(tonumber(o.args)) end, {
		nargs = "?",
		desc = "Notes: open a daily note, optional day offset (`:NotesDaily -1`)",
	})
end

return M
