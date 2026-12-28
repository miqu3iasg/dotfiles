-- lua/snippets/sql.lua

-- SQL snippets for comments and documentation.
--
-- See: doc/HAKING.rst
-- See: https://github.com/sql-formatter-org/sql-formatter

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
	-- Selects all columns from a table.
	s("sel", { t("SELECT * FROM "), i(1, "table"), t(";"), i(0) }),

	-- Single-line SQL comment.
	s("cm", { t("-- "), i(1, "comment"), i(0) }),

	-- Multi-line block comment.
	s("cmm", {
		t({ "/*", " * " }),
		i(1, "comment"),
		t({ "", " */" }),
		i(0),
	}),

	-- Migration or schema block, above the statements it describes, with
	-- the purpose, the notes and a reference to the ticket or design doc.
	s("docm", {
		t("-- Purpose: "),
		i(1, "what this change does."),
		t({ "", "-- Notes: " }),
		i(2, "constraints, rollback, consequences."),
		t({ "", "-- See: " }),
		i(3, "ticket or design document"),
		t({ "", "" }),
		i(0),
	}),
}
