-- after/ftplugin/csv.lua

-- See: https://github.com/chrisbra/csv.vim/blob/master/autoload/csv.vim
-- See: https://github.com/chrisbra/csv.vim/blob/master/syntax/csv.vim

vim.b.no_trim_whitespace = true

local map = require("lib.keys").bmap

-- Open the file in VisiData for heavy exploration (sort, filter, pivot).
map("n", "<leader>cd", function()
	vim.cmd("split | terminal vd " .. vim.fn.shellescape(vim.fn.expand("%:p")))
	vim.cmd("startinsert")
end, "CSV: open in visidata")

-- Heavy operations are better done with external filters, e.g.:
--
--   :%!qsv sort -s name        sort by column
--   :%!qsv search -s city SP   filter rows
