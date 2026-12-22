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

# Linux: single managed install via pipx — run `script/install-powerline.sh` (idempotent).
#   Manual: python3 -m pip install --user pipx && pipx install powerline-status
#   then `pipx inject powerline-status <plugin>` for extras.
# macOS: still using the legacy `pip install --user powerline-status` layout.
if [[ $(uname -s) == 'Linux' ]]; then
  # (N) = unmatched globs expand to nothing instead of erroring; (nOn) = newest Python 3.x first,
  # since the version varies across machines (e.g., dstack VM images).
  # Canonical pipx venv first; legacy pip --user layouts kept as fallback for old machines.
  _powerline_conf=(
    "$HOME"/.local/share/pipx/venvs/powerline-status/lib/python*/site-packages/powerline/bindings/tmux/powerline.conf(NnOn)
    "$HOME"/.local/lib/python*/site-packages/powerline/bindings/tmux/powerline.conf(NnOn)
  )
  if (( ${#_powerline_conf} > 0 )); then
    export TMUX_POWERLINE_CONF="${_powerline_conf[1]}"
  else
    print -u2 "env.zsh: WARNING: no powerline conf found; run script/install-powerline.sh"
  fi
  unset _powerline_conf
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
