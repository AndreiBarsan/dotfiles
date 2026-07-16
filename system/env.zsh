# Sets up various environment variables

if [[ $(uname -s) == 'Linux' ]]; then
  export EDITOR='vim'
elif [[ $(uname -s) == 'Darwin' ]]; then
  # export EDITOR='reattach-to-user-namespace /Applications/MacVim.app/Contents/MacOS/Vim'
  # vim should already be aliased to the right thing...
  export EDITOR='vim'
else
  export EDITOR='vim'
fi

# 2024-08-25 macOS
export PATH="$HOME/Library/Python/3.12/bin/powerline:$PATH"

# Linux: install via pipx, then `pipx inject powerline-status <plugin>` for extras.
#   sudo apt install pipx && pipx install powerline-status
# macOS: still using the legacy `pip install --user powerline-status` layout.
if [[ $(uname -s) == 'Linux' ]]; then
  # Auto-detect the newest user-site install; the Python version varies across
  # machines (e.g., dstack VM images), so don't hardcode it. (Nn) = nullglob +
  # numeric sort, so the loop leaves the highest 3.x version exported.
  for _plconf in $HOME/.local/lib/python3*/site-packages/powerline/bindings/tmux/powerline.conf(Nn); do
    export TMUX_POWERLINE_CONF="$_plconf"
  done
  unset _plconf
# elif [[ $(hostname) == 'ps4fch6b9' ]]; then
  # export TMUX_POWERLINE_CONF="$HOME/.local/lib/python3.6/site-packages/ppowerline/bindings/tmux/powerline.conf"
  # Glob the python3.X dir so a future pipx reinstall on a new Python doesn't break us.
  #_powerline_conf=("$HOME"/.local/share/pipx/venvs/powerline-status/lib/python*/site-packages/powerline/bindings/tmux/powerline.conf)
  #export TMUX_POWERLINE_CONF="${_powerline_conf[1]}"
  #unset _powerline_conf
#>>>>>>> 4c780aeef2e64ebe00cc107847d033b57fcb8caf
elif [[ $(hostname) == 'andreib-C02Y71MJJGH6' ]]; then
  export TMUX_POWERLINE_CONF="/usr/local/lib/python3.7/site-packages/powerline/bindings/tmux/powerline.conf"
else
  #export TMUX_POWERLINE_CONF="$HOME/.local/lib/python3.10/site-packages/powerline/bindings/tmux/powerline.conf"
  export TMUX_POWERLINE_CONF="$HOME/Library/Python/3.12/lib/python/site-packages/powerline/bindings/tmux/powerline.conf"
fi

# Recolor the tmux powerline bar (amber/orange) when inside an AWS EC2 and/or
# dstack instance, so remote sessions are instantly distinguishable from local
# ones. NOTE: POWERLINE_CONFIG_PATHS *replaces* powerline's default search
# path, so the package's own config_files dir (derived from
# TMUX_POWERLINE_CONF) must be listed first; ours then merges on top of it.
if [[ -n "$DSTACK_JOB_ID" ]] || grep -qs 'Amazon EC2' /sys/class/dmi/id/sys_vendor; then
  export POWERLINE_CONFIG_PATHS="${TMUX_POWERLINE_CONF%/bindings/*}/config_files:$HOME/.dotfiles/powerline/aws"
fi
