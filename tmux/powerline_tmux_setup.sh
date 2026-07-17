#!/bin/zsh
# Compute the machine-dependent powerline env and inject it into the tmux
# server, then run `powerline-config tmux setup` with it.
#
# tmux.conf runs this instead of calling `powerline-config tmux setup`
# directly: the tmux server is not always started from a shell that sourced
# env.zsh (dstack provisioning at boot, VS Code's cached remote env, ...), so
# the AWS/dstack POWERLINE_CONFIG_PATHS export cannot be inherited reliably.
source "$HOME/.dotfiles/system/env.zsh"

if [[ -n "$TMUX_POWERLINE_CONF" ]]; then
  tmux set-environment -g TMUX_POWERLINE_CONF "$TMUX_POWERLINE_CONF"
fi
if [[ -n "$POWERLINE_CONFIG_PATHS" ]]; then
  # The status-line #() jobs inherit the tmux global environment and pass it
  # to the powerline daemon per request, so this recolors dynamic segments.
  tmux set-environment -g POWERLINE_CONFIG_PATHS "$POWERLINE_CONFIG_PATHS"
fi

# Bakes the static colors (status-style, window formats) from the same env.
exec powerline-config tmux setup
