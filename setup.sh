#!/bin/bash
set -e

# Array of names to stow
names=("bat" "btop" "git" "mc" "zsh" "shell" "oh-my-posh" "wallpapers" "ghostty" "tmux" "nvim" "yazi" "sesh" "skhd" "claude")

for name in "${names[@]}"; do
  echo "Running: stow --target $HOME $name"
  stow --target "$HOME" "$name"
  echo "Successfully stowed: $name"
done

echo "Enabling pstack and agent wiki reads in Claude Code"
settings="$HOME/.claude/settings.json"
[ -f "$settings" ] || echo '{}' > "$settings"
jq '.extraKnownMarketplaces["cursor-plugins"].source = {"source": "github", "repo": "cursor/plugins"}
    | .enabledPlugins["pstack@cursor-plugins"] = true
    | .permissions.allow = ((.permissions.allow // []) - $wiki + $wiki)' \
  --argjson wiki '["Read(~/projects/agent-wiki/**)", "Bash(git -C ~/projects/agent-wiki pull:*)"]' \
  "$settings" > "$settings.new" && mv "$settings.new" "$settings"
echo "Successfully enabled pstack (Claude Code installs it in its next session) and agent wiki reads"

echo "Rebuilding bat cache file"
bat cache --build
echo "Successfully rebuilt the bat cache"

echo "Install Tmux plugin manager"
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm || true

echo "Install catppuccin Tmux theme"
git clone -b v2.1.2 https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin/tmux

echo "Install catppuccin plugin for musikcube"
git clone git@github.com:EdenQwQ/musikcube.git /tmp/musikcube_catpppuccin
cp -f /tmp/musikcube_catpppuccin/themes $HOME/.config/musikcube

echo "Installing the wallpaper"
m wallpaper --set $HOME/.config/wallpapers/nice-blue-background.png
echo "Successfully installed the wallpaper"

echo "All commands completed successfully."
