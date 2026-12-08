-- lua/snippets/c.lua

-- C snippets for small programs, practice problems and kernel-doc comments.
-- Tabs and four spaces follow the convention of each template.
--
-- See: doc/snippets.md
-- See: https://docs.kernel.org/doc-guide/kernel-doc.html
-- See: https://www.kernel.org/doc/html/v4.10/process/coding-style.html

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local d = ls.dynamic_node
local h = require("snippets.headers")
local build_header = h.build_header
local headers = h.headers

---Function name extracted from a pasted signature like `int twoSum(int *nums) {`.
---@param args table
---@return string
local function function_name(args) return (args[1][1] or ""):match("([%w_]+)%s*%(") or "solve" end

return {
	-- Minimal C program with an int main(void) entry point.
	s("ivm", {
		t({
			"#include <stdio.h>",
			"",
			"int main(void) {",
			"    ",
		}),
		i(1),
		t({ "", "", "    return 0;", "}" }),
	}),

	-- Solution scaffold for practice problems (LeetCode, Kattis, etc.).
	s("sol", {
		d(1, build_header(headers.lhead), {}),
		t({
			"#ifdef LOCAL",
			'#include "algo/debug.h"',
			"#else",
			"#define debug(...) ((void)0)",
			"#define debug_arr(...) ((void)0)",
			"#endif",
			"",
			"",
		}),
		i(2, "int solve(int n) {"),
		t({ "", "\t" }),
		i(3, "// TODO: implement"),
		t({
			"",
			"}",
			"",
			"#ifdef LOCAL",
			"#include <stdio.h>",
			"",
			"int main(void) {",
			'\tprintf("%d\\n", ',
		}),
		f(function_name, { 2 }),
		t("("),
		i(4, "/* args */"),
		t({ "));", "\treturn 0;", "}", "#endif" }),
		i(0),
	}),

	-- Struct documentation, above the struct. The kernel-doc struct format
	-- names the struct, documents each member as an @member: line and ends
	-- with the longer description. Duplicate the @member lines as needed.
	s("doc", {
		t({ "/**", " * struct " }),
		i(1, "name"),
		t(" - "),
		i(2, "Short description."),
		t({ "", " *", " * @" }),
		i(3, "member"),
		t(": "),
		i(4, "Description."),
		t({ "", " * @" }),
		i(5, "member"),
		t(": "),
		i(6, "Description."),
		t({ "", " *", " * " }),
		i(7, "Longer description, if needed."),
		t({ "", " */", "" }),
		i(0),
	}),

	-- Function documentation, above the function. The kernel-doc function
	-- format differs from the struct one: the brief description follows the
	-- empty signature, parameters are @arg: lines and the block closes with
	-- the Context and Return sections.
	s("docfn", {
		t({ "/**", " * " }),
		i(1, "name"),
		t("() - "),
		i(2, "Brief description."),
		t({ "", " *", " * @" }),
		i(3, "arg"),
		t(": "),
		i(4, "Description."),
		t({ "", " * @" }),
		i(5, "arg"),
		t(": "),
		i(6, "Description."),
		t({ "", " *", " * " }),
		i(7, "Longer description of the behavior."),
		t({ "", " *", " * Context: " }),
		i(8, "Locking or borrowing context."),
		t({ "", " * Return: " }),
		i(9, "Description of the return value."),
		t({ "", " */", "" }),
		i(0),
	}),

	-- File overview, at the top of the file. The kernel-doc tool renders the
	-- DOC: section as the file's theory of operation, free from the syntax
	-- of the declarations below it.
	s("docm", {
		t({ "/**", " * DOC: " }),
		i(1, "Title"),
		t({ "", " *", " * " }),
		i(2, "Theory of operation."),
		t({ "", " */", "" }),
		i(0),
	}),

	-- One-line comment for fields, constants and small declarations.
	s("docf", {
		t("/* "),
		i(1, "Description."),
		t({ " */", "" }),
		i(0),
	}),
}
