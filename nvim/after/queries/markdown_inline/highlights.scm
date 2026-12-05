;; extends

; Neovim's bundled markdown_inline queries parse $math$ and $$math$$ (latex_block)
; but never highlight it. This gives it the capture colors/beast.lua styles.
; Harmless if nvim-treesitter's own queries already capture it.
(latex_block) @markup.math
