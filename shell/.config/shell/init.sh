# Aliases and functions for zsh on the Mac and bash on Linux (ser8, after Omarchy's own).
# ~/.zshrc and ~/.bashrc source this file.
for f in aliases functions system docker; do
	[ -r ~/.config/shell/$f.sh ] && . ~/.config/shell/$f.sh
done
unset f

# On a Linux host whose bash nobody else set up (not Omarchy's): zoxide, for cd, and an editor, for eff
if [ -n "$BASH_VERSION" ] && ! type z >/dev/null 2>&1 && command -v zoxide >/dev/null; then
	eval "$(zoxide init bash)"
fi
export EDITOR="${EDITOR:-nvim}"
