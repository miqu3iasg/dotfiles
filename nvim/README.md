<p align="center">
  <img src="./assets/cod.png" width="360" alt="Retrato pintado diante de uma tela azul do Windows">
</p>

<h1 align="center">My Nvim Config</h1>

<p align="center"><em>For those who are insane.</em></p>

<p align="center">
  Insanity is building it all by hand.<br>
  Simplicity is knowing why every piece is there.
</p>

---

No distro, no framework. Just `vim.pack`, the native LSP, a few plugins I chose on purpose, and a lot of small files that do one thing each.

It's mine. It fits my hands and it doesn't need to fit anyone else's.

## Waking it up

Neovim 0.12+, then `:checkhealth config`. The rest of the madness lives in [`doc/HAKING.rst`](./doc/HAKING.rst).

<details>
<summary>Fresh Arch install, for future me</summary>

```sh
sudo pacman -S git tmux fzf ripgrep fd nodejs npm \
  clang jdk21-openjdk tree-sitter-cli make \
  pandoc-cli texlive-xetex texlive-latex texlive-latexextra \
  texlive-latexrecommended texlive-fontsrecommended texlive-langportuguese \
  zathura zathura-pdf-mupdf zathura-djvu zathura-cb imv mpv xdg-utils \
  wl-clipboard
```

Notes live in `$NOTES_DIR`, or `~/dev/notes`.

</details>
