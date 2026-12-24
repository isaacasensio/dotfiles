# Aliases for both systems. system.sh has the commands that differ by system, macos.sh the Mac-only ones.

# File system
alias ls='eza -lh --group-directories-first --icons=always'
alias lsa='ls -a'
alias ll='lsa'
alias lt='eza --tree --level=2 --long --icons --git'
alias lta='lt -a'
alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
# Edit a file picked with ff, as Omarchy's eff
eff() { local file; file=$(ff) && [ -n "$file" ] && $EDITOR "$file" "$@"; }

# cd as Omarchy's: a folder that exists, else zoxide's best match for the words
alias cd="zd"
zd() {
	if [ $# -eq 0 ]; then
		builtin cd ~ || return
	elif [ -d "$1" ]; then
		builtin cd "$1" || return
	else
		if ! z "$@"; then
			echo "Error: Directory not found"
			return 1
		fi
		printf "\U000F17A9 "
		pwd
	fi
}

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias dl="cd ~/Downloads"
alias p="cd ~/projects"

# Tools
# nvim, in . without arguments, as Omarchy's
n() { if [ "$#" -eq 0 ]; then command nvim . ; else command nvim "$@"; fi; }
alias vim='nvim'
alias g='git'
alias d='docker'
alias r='rails'
# Coding agents and multiplexers, as Omarchy's
alias c='opencode --auto'
alias cx='printf "\033[2J\033[3J\033[H" && claude --permission-mode auto'
alias t='tmux attach || tmux new -s Work'
alias h='herdr'
alias lzg='lazygit'
alias lzd='lazydocker'
alias top='btop'
alias htop='btop'
alias cat='bat'
alias mc="mc --nosubshell"

# Git
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

# Compression
compress() { tar -czf "${1%/}.tar.gz" "${1%/}"; }
alias decompress="tar -xzf"

# Always enable colored `grep` output
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Enable aliases to be sudo’ed
alias sudo='sudo '

# Public IP address
alias pubip="dig +short myip.opendns.com @resolver1.opendns.com"

# Recursively delete `.DS_Store` files (macOS makes them, and they end up on other machines too)
alias cleanup="find . -type f -name '*.DS_Store' -ls -delete"

# Canonical hex dump; some systems have this symlinked
command -v hd >/dev/null || alias hd="hexdump -C"
# macOS has no `md5sum` or `sha1sum`
command -v md5sum >/dev/null || alias md5sum="md5"
command -v sha1sum >/dev/null || alias sha1sum="shasum"

# Ring the terminal bell (useful when executing time-consuming commands)
alias badge="tput bel"

# Intuitive map function, for example: find . -name .gitattributes | map dirname
alias map="xargs -n1"
alias reload='exec $SHELL -l'
