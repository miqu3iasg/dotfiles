# zsh/.zshenv

# Sourced by every zsh instance, interactive or not: scripts, `git commit`
# editors, cron wrappers. It must stay small and free of anything interactive,
# so paying its cost is always justified.
#
# Everything else is read from $ZDOTDIR by zsh itself (.zprofile, .zshrc,
# .zlogin). See: man zsh (FILES)

export ZDOTDIR="$HOME/dotfiles/zsh"
[[ -d $ZDOTDIR ]] || unset ZDOTDIR

# Programming note taking vault.
export NOTES_DIR="$HOME/dev/notes"

# Path to the PR template used by the ghx script (see ~/dotfiles/scripts/ghx or run ghx --help).
export GHX_PR_TEMPLATE="$HOME/dev/resources/templates/pr.md"

# Rust toolchain: available to every shell, including non-interactive ones
# (e.g. building from scripts). See: conf.d/env.zsh for interactive PATHs.
export PATH="$HOME/.cargo/bin:$PATH"

export PATH="$HOME/.local/bin:$PATH"
