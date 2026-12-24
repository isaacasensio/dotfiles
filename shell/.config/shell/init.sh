# Aliases and functions for zsh on the Mac and bash on Linux (ser8, after Omarchy's own).
# ~/.zshrc and ~/.bashrc source this file.
for f in aliases functions system docker; do
	[ -r ~/.config/shell/$f.sh ] && . ~/.config/shell/$f.sh
done
[ "$(uname -s)" = Darwin ] && [ -r ~/.config/shell/macos.sh ] && . ~/.config/shell/macos.sh
unset f
