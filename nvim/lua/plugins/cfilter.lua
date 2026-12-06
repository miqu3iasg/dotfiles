-- lua/plugins/cfilter.lua

-- Filtering of the quickfix and location lists through the cfilter plugin
-- bundled with Neovim, which is optional and loaded on demand with
-- `:packadd`.
--
-- It adds the commands below, and a trailing `!` inverts the match.
--
-- :Cfilter /pattern/    Keep the quickfix entries that match
-- :Cfilter! /pattern/   Drop the quickfix entries that match
-- :Lfilter /pattern/    Same as `:Cfilter`, for the location list
--
-- See: :help cfilter

vim.cmd.packadd("cfilter")
