vim.opt.rtp:prepend(".")

local failures = 0
local function eq(got, want, label)
	if not vim.deep_equal(got, want) then
		failures = failures + 1
		io.stderr:write(("FAIL %s: got %s\n"):format(label, vim.inspect(got)))
	end
end

local notes = require("modules.notes")
eq(notes.slugify("Olá, Mundo!"), "ola-mundo", "slugify")
eq(notes.parse_name("draft-20251208-101500-hello.md").type, "draft", "parse_name draft")
eq(notes.parse_name("daily-20251208.md").type, "daily", "parse_name daily")

eq(require("lib.substitute").escape_pattern("a.b", true), [[\<a\.b\>]], "escape_pattern")

vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one", "two" })
local lists = require("lib.markdown_lists")
lists.toggle(1, 2, "n", "bullet")
eq(vim.api.nvim_buf_get_lines(0, 0, 2, false), { "- one", "- two" }, "toggle bullet")

vim.api.nvim_buf_set_lines(0, 0, -1, false, { "1. one", "1. two" })
lists.renumber(1, 2)
eq(vim.api.nvim_buf_get_lines(0, 0, 2, false), { "1. one", "2. two" }, "renumber")

if failures > 0 then
	os.exit(1)
end
print("ok")
