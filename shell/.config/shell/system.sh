# Commands that do the same job on the Mac and on Linux, each the way its system does it.

_is_mac() { [ "$(uname -s)" = Darwin ]; }

# Update the system: macOS and Homebrew; Omarchy; else apt
update() {
	if _is_mac; then
		sudo softwareupdate -i -a; brew upgrade; brew cleanup
	elif command -v omarchy-update >/dev/null; then
		omarchy-update "$@"
	else
		sudo apt update && sudo apt full-upgrade
	fi
}

# This machine's LAN IP
localip() {
	if _is_mac; then
		ipconfig getifaddr en0
	else
		ip route get 1.1.1.1 | awk '{ for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1) }'
	fi
}

# Every IP address of this machine
ips() {
	if _is_mac; then
		ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' |
			awk '{ sub(/inet6? (addr:)? ?/, ""); print }'
	else
		ip -o addr | awk '{ split($4, a, "/"); print a[1] }'
	fi
}

# Flush the DNS cache
flush() {
	if _is_mac; then
		sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder
	else
		resolvectl flush-caches
	fi
}

# Empty the Trash. On the Mac also Apple's system logs and the download quarantine history
# (https://mths.be/bum)
emptytrash() {
	if _is_mac; then
		sudo rm -rfv /Volumes/*/.Trashes; sudo rm -rfv ~/.Trash; sudo rm -rfv /private/var/log/asl/*.asl
		sqlite3 ~/Library/Preferences/com.apple.LaunchServices.QuarantineEventsV* 'delete from LSQuarantineEvent'
	else
		gio trash --empty
	fi
}

# Lock the screen
afk() {
	if _is_mac; then
		osascript -e 'tell application "System Events" to keystroke "q" using {control down, command down}'
	elif command -v omarchy-system-lock >/dev/null; then
		omarchy-system-lock
	else
		loginctl lock-session
	fi
}
