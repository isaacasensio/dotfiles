# Aliases and functions for zsh on the Mac and bash on Linux (ser8, after Omarchy's own).
# ~/.zshrc and ~/.bashrc source this file.
for f in aliases functions system docker; do
	[ -r ~/.config/shell/$f.sh ] && . ~/.config/shell/$f.sh
done
unset f

# On a Linux host whose bash nobody else set up (no Omarchy): zoxide for cd, the Mac's prompt and colours
if [ -n "$BASH_VERSION" ] && [ "$(uname -s)" = Linux ] && [ -z "$OMARCHY_PATH" ]; then
	command -v zoxide >/dev/null && ! type z >/dev/null 2>&1 && eval "$(zoxide init bash)"
	# Ubuntu's dircolors: eza would use it instead of its own colours, which the Mac shows
	unset LS_COLORS
	# Rex's terminal draws 24-bit colour but its terminfo doesn't say so, and ssh doesn't pass COLORTERM on
	case "$TERM" in *rex*) export COLORTERM="${COLORTERM:-truecolor}" ;; esac
	if command -v oh-my-posh >/dev/null && [ -r ~/.config/oh-my-posh/catppuccin_mocha.omp.json ]; then
		eval "$(oh-my-posh init bash --config ~/.config/oh-my-posh/catppuccin_mocha.omp.json)"
	fi
fi
export EDITOR="${EDITOR:-nvim}"
