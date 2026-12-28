-- lua/config/keymaps/inserts.lua

-- Date, time, filename and UUID insertion in insert and command-line mode.
--
-- All mappings start with <C-r>.
--
-- `uuidgen` comes with util-linux.
--
-- See: :help map.txt

-- The `!` mode applies to both insert and command-line mode.
local function map(keys, expr, desc) vim.keymap.set("!", "<C-r>" .. keys, "<C-r>=" .. expr .. "<CR>", { desc = desc }) end

-- Date
map("<C-d>i", "strftime('%F')", "Date: ISO (YYYY-MM-DD)")
map("<C-d>c", "strftime('%Y%m%d')", "Date: compact (YYYYMMDD)")
map("<C-d>b", "strftime('%d/%m/%Y')", "Date: Brazilian (DD/MM/YYYY)")

-- Time and timestamp (date + time)
map("<C-t>t", "strftime('%H:%M')", "Time (HH:MM)")
map("<C-t>i", "strftime('%Y-%m-%dT%H:%M')", "Timestamp: ISO (YYYY-MM-DDTHH:MM)")
map("<C-t>c", "strftime('%Y%m%d%H%M')", "Timestamp: compact (YYYYMMDDHHMM)")

-- Filename
map("<C-n>n", "expand('%:t:r')", "Filename: name only")
map("<C-n>e", "expand('%:t')", "Filename: with extension")

-- Current file's directory
map("<C-n>d", "expand('%:.:h')", "Filename: directory")

-- Last search pattern, without `<`, `>` and backslashes
map("?", "substitute(getreg('/'), '[<>\\\\]', '', 'g')", "Last search, plain")

-- UUID
map("<C-u>", "trim(system('uuidgen'))", "UUID")
